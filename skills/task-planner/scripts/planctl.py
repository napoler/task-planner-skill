#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""planctl.py — task-planner 结构化状态（plan-state.json）的唯一写入者与只读视图生成器。

WHAT（2026-11-21 task-json-state-20261121 P1/P2/P5）：
  子命令分四族：① 原子 CRUD（init/get/set/add/update/delete/status/validate）；
  ② 状态流转（phase-done/vc-pass/vc-fail/audit-add）；③ 倒排标签（tag-add/tag-search）；
  ④ 可恢复与机器门（backup/restore/history/render/check）。
WHY（用户裁决）：旧 SOP 用 grep/awk 正则从半结构化 Markdown 抽 VC/审计/任务状态，格式一变就
  假绿、误伤、漏匹配，critic 反复打回。改为「JSON 权威源 + 固定脚本 CRUD + MD 派生视图」，
  Agent 不再直接编辑状态文件；机器门消费稳定 JSON 而非正则匹配文本。

写入安全契约（强制）：任何写操作 = 校验新文档 → 旧版 copy 到 <plan-dir>/.history/（保留最近
  20 版）→ 同目录临时文件 + fsync + os.replace 原子替换 → 回读再校验 → 失败用备份回滚。
输出契约：get/status/tag-search/其余管理命令输出 JSON 到 stdout；check 输出单行
  `PLANCTL CHECK <name>: PASS|FAIL <reason>`（rc 0=PASS / 1=FAIL / 2=输入异常）；
  所有错误信息到 stderr。依赖：Python 3 标准库；jsonschema 若可用则叠加校验，缺失不影响功能。
"""

from __future__ import annotations

import argparse
import contextlib
import copy
import datetime as dt
import fnmatch
import hashlib
import io
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any, Callable

# jsonschema 为可选增强：不强行依赖；手写 validator 始终是权威判定面（环境缺包时行为一致）。
try:  # pragma: no cover - 取决于运行环境
    import jsonschema as _jsonschema  # type: ignore
except ImportError:  # pragma: no cover
    _jsonschema = None

SCRIPT_DIR = Path(__file__).resolve().parent
SKILL_DIR = SCRIPT_DIR.parent
SCHEMA_PATH = SKILL_DIR / "schemas" / "plan-state.schema.json"
TEMPLATE_PATH = SKILL_DIR / "templates" / "plan-state.json"
# [2026-11-25 task-json-template P1] 仓库根（scripts → task-planner → skills → repo），用于 template_ref 相对化。
REPO_ROOT = SCRIPT_DIR.parents[2]

STATE_NAME = "plan-state.json"
HISTORY_DIR = ".history"
TAGS_INDEX_NAME = ".tags-index.json"  # 位于 <plan-dir>/../ ，跨计划共享倒排索引
HISTORY_LIMIT = 20
GENERATED_HEADER = "<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->"
VIEW_NAMES = ("task_plan.md", "progress.md", "verification.md", "findings.md")
BUILTIN_STEPS_PATH = SKILL_DIR / "config" / "builtin-steps.tsv"
# [2026-12-03 task-analysis-delegation-20261203 S2] What: 内置 ID 白名单与终验 gate 集合纳入 A1（分析/调研/提案委派登记或N/A）。
# Why: config/builtin-steps.tsv 已新增 A1；硬编码集合不同步会让 A1 在 task_plan.md 渲染与终验消费链中被静默丢弃。lock/phase 分组不变。
BUILTIN_STEP_IDS = {"S0","B6","B8","B9","B12","B13","B14","B19","R1","B1","B10","B11","B3","B4","B7","B17","B18","B5","B16","B19F","A1"}
BUILTIN_GATE_LOCK = {"S0","B6","B8","B9","B12","B13","B14","B19"}
BUILTIN_GATE_PHASE = {"R1","B1","B10","B11"}
BUILTIN_GATE_FINAL = {"B3","B4","B7","B17","B18","B5","B16","B19F","A1"}
# [2026-12-03 task-gate-fix-20261203-a/A-4] What: 收尾检查子进程的有界超时（秒）。
# Why: 终验门链可能调用多个子门；无上限会把「写完成」永久挂住，900s 与用户任务书契约一致。
COMPLETE_GATE_TIMEOUT = 900

def _load_builtin_steps() -> list[dict[str, str]]:
    """Load builtin step definitions from config/builtin-steps.tsv.
    Returns list of dicts with keys: id,gate,group,title,evidence_kind,command_tmpl,note.
    """
    path = BUILTIN_STEPS_PATH
    if not path.is_file():
        return []
    rows: list[dict[str, str]] = []
    for raw in path.read_text(encoding='utf-8').splitlines():
        line = raw.strip()
        if not line or line.startswith('#'):
            continue
        parts = line.split('	')
        if len(parts) < 6:
            continue
        rows.append({
            "id": parts[0].strip(),
            "gate": parts[1].strip(),
            "group": parts[2].strip(),
            "title": parts[3].strip(),
            "evidence_kind": parts[4].strip(),
            "command_tmpl": parts[5].strip(),
            "note": parts[6].strip() if len(parts) > 6 else "",
        })
    return rows

def _builtin_step_checks(doc: dict[str, Any]) -> list[dict[str, Any]]:
    """Build template_checks entries for builtin steps, preserving existing checked state."""
    existing = {str(c.get('id')): c for c in _arr(doc, 'template_checks') if isinstance(c, dict)}
    out: list[dict[str, Any]] = []
    for step in _load_builtin_steps():
        sid = step['id']
        old = existing.get(sid, {})
        out.append({
            "id": sid,
            "section": "builtin_steps",
            "block": step["gate"],
            "text": step["title"],
            "checked": bool(old.get("checked", False)),
            "note": step.get("note", ""),
            "tags": ["builtin", f"gate:{step['gate']}", f"group:{step['group']}"]
        })
    return out

def _inject_builtin_steps(doc: dict[str, Any]) -> None:
    """Ensure builtin steps exist in template_checks. Merge without overwriting checked=true."""
    builtins = _builtin_step_checks(doc)
    if not builtins:
        return
    checks = _arr(doc, 'template_checks')
    by_id = {str(c.get('id')): i for i, c in enumerate(checks) if isinstance(c, dict)}
    for b in builtins:
        bid = b['id']
        if bid in by_id:
            cur = checks[by_id[bid]]
            # preserve checked/note if user set, but refresh text/tags/block/section
            if isinstance(cur, dict):
                cur['section'] = b['section']
                cur['block'] = b['block']
                cur['text'] = b['text']
                cur['tags'] = b['tags']
                if not cur.get('note'):
                    cur['note'] = b['note']
        else:
            checks.append(b)
    doc['template_checks'] = checks

def _builtin_check_state(doc: dict[str, Any]) -> dict[str, bool]:
    return {str(c.get('id')): bool(c.get('checked', False)) for c in _arr(doc, 'template_checks') if isinstance(c, dict)}

def _builtin_evidence_status(doc: dict[str, Any], plan_dir: Path, phase_id: str | None = None) -> dict[str, tuple[bool, str]]:
    """Return id -> (ok, detail/command_hint). Best-effort, file-based evidence."""
    state = _builtin_check_state(doc)
    status: dict[str, tuple[bool, str]] = {}
    def ok(i, msg='ok'): status[i]=(True,msg)
    def bad(i, msg): status[i]=(False,msg)
    # template checks
    for sid in ('S0','B4'):
        (ok if state.get(sid) else bad)(sid, f'template_check {sid} checked={state.get(sid, False)}')
    # [2026-12-02 task-tpi-b6b12-activate] B6/B12 收紧：真实激活证据，不接受“仅探测/仅N/A”。
    # What: B6 要求 actions/decisions/findings 合并文本中出现实际 SP/OS 激活标记，且带非空 artifact。
    # Why: 真实会话只做引擎检测/探针可达就过门，未实际调用 brainstorming/writing-plans/openspec-* 等具体步骤。
    findings_txt = ''
    for fn in ('findings.md', 'progress.md'):
        fp = plan_dir / fn
        if fp.exists():
            findings_txt += '\n' + fp.read_text(encoding='utf-8', errors='ignore')
    _act_dec_find_txt = '\n'.join([
        json.dumps(_arr(doc, 'actions'), ensure_ascii=False),
        json.dumps(_arr(doc, 'decisions'), ensure_ascii=False),
        json.dumps(_arr(doc, 'findings'), ensure_ascii=False),
        findings_txt,
    ])
    _sp_os_steps = 'brainstorming|writing-plans|openspec-propose|openspec-explore|openspec-new-change|openspec-ff-change'
    _activate_re = re.compile(
        r'\[(?:sp|os)-activate:(?:' + _sp_os_steps + r')\]'
        r'\s*(?:artifact|产物|输出)\s*=\s*(\S[^\]\n\r]*)',
        re.I,
    )
    _b6_ok = False
    _b6_detail = ''
    for _m in _activate_re.finditer(_act_dec_find_txt):
        # 兼容 JSON/Markdown 包裹：剥掉尾随引号/逗号/括号/反引号等噪音后，artifact 必须仍是非空路径或产物名。
        _art = str(_m.group(1)).strip().strip('`"\'')
        _art = re.sub(r'[\s,}\]]+$', '', _art)
        if _art and _art.lower() not in {'n/a', 'na', 'none', 'null', '-'} and not set(_art) <= set('"\',}])` '):
            _b6_ok = True
            _b6_detail = _m.group(0)[:120]
            break
    if _b6_ok:
        ok('B6', f'激活标记已登记: {_b6_detail}')
    else:
        bad('B6', '缺少实际 SP/OS 激活标记；先调用具体步骤并登记，例如：'
                  'python3 <skill>/scripts/planctl.py add --section decisions '
                  '--item \'{"id":"D-ENG","text":"[sp-activate:brainstorming] artifact=docs/superpowers/specs/<name>.md"}\' '
                  '--plan-dir <plan-dir>（或 [os-activate:openspec-propose] artifact=openspec/changes/<name>/proposal.md）')
    # worktree/isolation
    iso = _obj(doc, 'isolation')
    merge_back = str(iso.get('merge_back', '') or doc.get('isolation', {}).get('merge_back', '') if isinstance(doc.get('isolation'), dict) else '')
    has_wt = bool(str(iso.get('path', '')).strip() or str(iso.get('branch', '')).strip() or merge_back == 'EXEMPT' or (plan_dir / '.git-baseline.json').exists())
    (ok if has_wt else bad)('B8', '缺少 isolation/worktree 证据或 EXEMPT')
    sidecar = plan_dir / '.git-baseline.json'
    b9 = b10 = b11 = False; b11u = None
    if sidecar.exists():
        try:
            sd = json.loads(sidecar.read_text(encoding='utf-8'))
            b9 = bool(sd.get('baseline_sha') or sd.get('baseline_ref'))
            cps = sd.get('checkpoints') if isinstance(sd.get('checkpoints'), list) else []
            b10 = len(cps) > 0
            ld = sd.get('last_diff') if isinstance(sd.get('last_diff'), dict) else {}
            if ld.get('at'):
                b11u = ld.get('unresolved')
                b11 = (str(b11u) == '0')
        except Exception:
            pass
    (ok if b9 else bad)('B9', '缺少 .git-baseline.json baseline')
    (ok if b10 else bad)('B10', '缺少 checkpoint')
    (ok if b11 else bad)('B11', f'last_diff.unresolved={b11u}')
    # findings markers / route receipts
    # B12: 只接受“技能 -> 产物”形态的 [sp-os-receipt]；不接受裸探针可达/SP/OS:N/A。
    _b12_re = re.compile(r'\[sp-os-receipt\][^\n\r]*?(?:->|→)[^\n\r]*?\S', re.I)
    _b12_m = _b12_re.search(findings_txt)
    if _b12_m:
        ok('B12', f'收据已登记: {_b12_m.group(0)[:120]}')
    else:
        bad('B12', '缺少 [sp-os-receipt] 技能->产物 收据（不接受裸探针/N/A）；登记例如：'
                   'echo "[sp-os-receipt] brainstorming -> docs/superpowers/specs/<name>.md" >> <plan-dir>/findings.md')
    rr = plan_dir / 'route-receipts.jsonl'
    (ok if rr.exists() and rr.stat().st_size > 0 else bad)('B13', '缺少 route-receipts.jsonl 终判收据')
    # [2026-12-02 task-tpi-p0-fixes] 修正 raw string 双反斜杠过度转义；原正则把 \[ 当字面反斜杠+[，永不匹配真实标记。
    (ok if re.search(r'\[rootcause-followup:(PASS|N/A)\]', findings_txt) else bad)('B14', '缺少 [rootcause-followup:PASS|N/A]')
    # spec sidecars
    has_scan = (plan_dir/'.spec-scan.json').exists() or (plan_dir/'.spec-baseline.json').exists()
    (ok if has_scan else bad)('B19','缺少 spec-scan/.spec-baseline 侧车')
    has_final = (plan_dir/'.spec-final.json').exists()
    (ok if has_final else bad)('B19F','缺少 .spec-final.json')
    # phase action markers
    actions = _arr(doc,'actions')
    pid = str(phase_id or '')
    def has_phase_action(prefix):
        for a in actions:
            if not isinstance(a, dict): continue
            if pid and str(a.get('phase','')) != pid: continue
            if str(a.get('text','')).startswith(prefix): return True
        return False
    (ok if has_phase_action('开工前回顾') else bad)('R1', f'phase {pid} 缺少开工前回顾 action')
    prog = (plan_dir/'progress.md').read_text(encoding='utf-8', errors='ignore') if (plan_dir/'progress.md').exists() else ''
    (ok if '[recheck' in prog else bad)('B1','progress 缺少 [recheck] 留痕')
    # final markers
    (ok if all(str(v.get('status'))=='pass' for v in _arr(doc,'vcs') if isinstance(v,dict)) and _arr(doc,'vcs') else bad)('B3','存在未pass VC或无VC')
    (ok if '[recall-final' in prog else bad)('B4','progress 缺少 [recall-final]')
    (ok if '[align-final' in prog or '[align-final' in findings_txt else bad)('B17','缺少 [align-final]')
    (ok if '[cleanup-final' in prog or '[cleanup-final' in findings_txt else bad)('B18','缺少 [cleanup-final]')
    idx = plan_dir.parent / 'INDEX.md'
    (ok if idx.exists() and plan_dir.name in idx.read_text(encoding='utf-8', errors='ignore') else bad)('B5','INDEX.md 未列出本计划')
    mb = str(_obj(doc,'isolation').get('merge_back',''))
    (ok if ('merged(' in mb or mb.startswith('EXEMPT')) else bad)('B16','isolation.merge_back 未含 merged(/EXEMPT')
    # B7 align-anchor 在此给出文件层近似：存在最近对齐记录即可；check-complete 仍做强校验
    (ok if ('[align-final' in prog or '[align-anchor' in prog or 'ALIGN-ANCHOR' in prog) else bad)('B7','缺少对齐核查留痕（[align-final]/ALIGN-ANCHOR）')
    return status


# ══════════════════════════════════════════════════════════════════════════
# [2026-12-03 task-stop-causes-20261203] next_step 自动派生（可执行下一步）
# What: 从 plan-state + 内置步骤证据实时派生“下一步”，写成可执行命令而不是散文；
#       render 置顶、recover 带出、各门失败信息复用同一值。
# Why: 判例 sess_9c5898ff——回合最后一条是“接下来我在 worktree 里直接实现……”，
#      没有工具调用；计划里的 Next Step 以散文形式诱导模型把“宣布下一步”当成回合交付物。
#      原行为=next_step 仅能手工 set，经常为空/过期；现改为派生，保证任何时刻都有命令。
# ══════════════════════════════════════════════════════════════════════════

NEXT_STEP_CONTINUE_PREFIX = "▶ 现在做（未执行不得结束回合）"
NEXT_STEP_TERMINAL_PREFIX = "✅ 终态"
NEXT_STEP_ASK_PREFIX = "❓ 等待用户决策（[ask-user]）"

_BUILTIN_CMDS_CACHE: dict[str, str] | None = None


def _builtin_commands() -> dict[str, str]:
    """读取 config/builtin-steps.tsv 的 id → command_tmpl（缺失/损坏时返回空表，派生退化为文字提示）。"""
    global _BUILTIN_CMDS_CACHE
    if _BUILTIN_CMDS_CACHE is not None:
        return _BUILTIN_CMDS_CACHE
    cmds: dict[str, str] = {}
    tsv = Path(__file__).resolve().parent.parent / "config" / "builtin-steps.tsv"
    try:
        for raw in tsv.read_text(encoding="utf-8").splitlines():
            if not raw.strip() or raw.lstrip().startswith("#"):
                continue
            cols = raw.split("\t")
            if len(cols) >= 6 and cols[0].strip():
                cmds[cols[0].strip()] = cols[5].strip()
    except OSError:
        cmds = {}
    _BUILTIN_CMDS_CACHE = cmds
    return cmds


def _fill_builtin_cmd(tmpl: str, plan_dir: Path, phase_id: str = "") -> str:
    """把内置步骤命令模板里的占位符替换为当前计划可执行形态；注释型模板返回空串。"""
    if not tmpl or tmpl.lstrip().startswith("#"):
        return ""
    repo_root = plan_dir.parent.parent if plan_dir.parent.name == "plans" else plan_dir.parent
    # 注意：TSV 模板里写的是 `<skill>/scripts/planctl.py`，故 <skill> 必须解析到技能根目录
    # （scripts/ 的上一级），否则会拼出 scripts/scripts/ 双层路径（首跑实测踩中）。
    cmd = tmpl.replace("<skill>", str(Path(__file__).resolve().parent.parent))
    cmd = cmd.replace("<plan-dir>", str(plan_dir))
    cmd = cmd.replace("<repo-root>", str(repo_root))
    cmd = cmd.replace("<S-unit或Phase>", phase_id or "当前Phase")
    cmd = cmd.replace("<P>", phase_id or "当前Phase")
    return cmd.strip()


def _first_bad_step(doc: dict[str, Any], plan_dir: Path, ids: list[str],
                    phase_id: str = "") -> tuple[str, str, str] | None:
    """返回 (id, text, cmd) —— ids 中第一个证据缺失的步骤；全 ok 返回 None。"""
    status = _builtin_evidence_status(doc, plan_dir, phase_id or None)
    checks = {str(c.get("id")): c for c in _arr(doc, "template_checks") if isinstance(c, dict)}
    cmds = _builtin_commands()
    for sid in ids:
        ok, _detail = status.get(sid, (False, ""))
        if ok:
            continue
        text = str((checks.get(sid) or {}).get("text") or sid)
        cmd = _fill_builtin_cmd(cmds.get(sid, ""), plan_dir, phase_id)
        return sid, text, cmd
    return None


def derive_next_step(doc: dict[str, Any], plan_dir: Path) -> str:
    """派生可执行下一步（唯一语义源）。返回完整展示串（含 ▶/✅/❓ 前缀）。

    顺序：终态 → 等用户决策 → lock 内置步骤 → attest → 当前 Phase 步骤 → phase-done
          → 下一 Phase → 终验步骤 → check-complete。
    """
    outcome = _obj(doc, "outcome")
    result = str(outcome.get("result") or "").strip().upper()
    if result in {"COMPLETE", "PARTIAL", "BLOCKED"}:
        reason = str(outcome.get("blocked_reason") or outcome.get("reason") or "").strip()
        tail = f"：{reason}" if reason else ""
        return f"{NEXT_STEP_TERMINAL_PREFIX} {result}{tail}；可结束回合"

    for d in _arr(doc, "decisions"):
        if isinstance(d, dict) and d.get("blocking") and not d.get("confirmed"):
            return (f"{NEXT_STEP_ASK_PREFIX}：{d.get('decision', '')}；"
                    "其余步骤已完成，等你确认")

    phases = _arr(doc, "phases")
    active = next((p for p in phases if isinstance(p, dict) and p.get("status") == "in_progress"), None)
    pending = next((p for p in phases if isinstance(p, dict) and p.get("status") == "pending"), None)
    skill = Path(__file__).resolve().parent

    # ① attest 前的 lock 步骤（有计划但尚未 attest）
    lock_ids = ["S0", "B6", "B8", "B9", "B12", "B13", "B14", "B19"]
    bad = _first_bad_step(doc, plan_dir, lock_ids)
    if bad:
        sid, text, cmd = bad
        if cmd:
            return f"{NEXT_STEP_CONTINUE_PREFIX}：补齐 {sid}「{text}」；命令：{cmd}"
        return f"{NEXT_STEP_CONTINUE_PREFIX}：补齐 {sid}「{text}」（按计划内 note 留痕）"
    attestation = plan_dir / ".plan-attestation"
    if not attestation.exists():
        return (f"{NEXT_STEP_CONTINUE_PREFIX}：锁定计划；命令：bash "
                f"{skill / 'attest-plan.sh'} --plan-dir {plan_dir}")

    # ② 当前 Phase（无 in_progress 且有 pending → 先 phase-start）
    if active is None and pending is not None:
        pid = str(pending.get("id"))
        return (f"{NEXT_STEP_CONTINUE_PREFIX}：启动 {pid}；命令：python3 {skill / 'planctl.py'} "
                f"phase-start --plan-dir {plan_dir} --id {pid}")
    if active is not None:
        pid = str(active.get("id"))
        bad = _first_bad_step(doc, plan_dir, ["R1", "B1", "B10", "B11"], pid)
        if bad:
            sid, text, cmd = bad
            if cmd:
                return f"{NEXT_STEP_CONTINUE_PREFIX}：补齐 {pid}/{sid}「{text}」；命令：{cmd}"
            return f"{NEXT_STEP_CONTINUE_PREFIX}：补齐 {pid}/{sid}「{text}」（按计划内 note 留痕）"
        return (f"{NEXT_STEP_CONTINUE_PREFIX}：完成 {pid}；命令：python3 {skill / 'planctl.py'} "
                f"phase-done --plan-dir {plan_dir} --id {pid}")

    # ③ 全部 Phase complete → 终验步骤
    # [2026-12-03 task-analysis-delegation-20261203 S2] What: 终验步骤派生链纳入 A1。
    # Why: 缺少 A1 时 next_step 不会提示补齐委派登记锚，规则条款与可执行提示脱节；存量计划无 A1 条目天然不命中。
    final_ids = ["B3", "B4", "B7", "B17", "B18", "B5", "B16", "B19F", "A1"]
    bad = _first_bad_step(doc, plan_dir, final_ids)
    if bad:
        sid, text, cmd = bad
        if cmd:
            return f"{NEXT_STEP_CONTINUE_PREFIX}：补齐终验 {sid}「{text}」；命令：{cmd}"
        return f"{NEXT_STEP_CONTINUE_PREFIX}：补齐终验 {sid}「{text}」（按计划内 note 留痕）"

    if not phases:
        return (f"{NEXT_STEP_CONTINUE_PREFIX}：补计划 phases；命令：python3 {skill / 'planctl.py'} "
                f"add --plan-dir {plan_dir} --section phases --json '<PHASE_JSON>'")
    return (f"{NEXT_STEP_CONTINUE_PREFIX}：终验；命令：bash "
            f"{skill / 'check-complete.sh'} {plan_dir}")



# ══════════════════════════════════════════════════════════════════════════
# Rule 122 既定项不可篡改链（Locked-Decision Integrity Chain）
# [2026-12-01 task-canon-lock-option-legality-20261201]
# WHAT: 以现有 invariants（台账）/evidence_binding（封存哈希+阶段闸）/decisions（override 审计）
#       三段承载既定项，避免 schema additionalProperties:false 的结构扩张。
# WHY: 用户判例 sess_7e45e660 把既定「大本营+分队营地」重包成「共用主营 vs 各队独立营」互斥选项；
#      原机制只保格式与对上游忠实，既定项在执行/派发/交付任一环节被改写都无对账面。
# ══════════════════════════════════════════════════════════════════════════
LOCKED_LEDGER_KEY = ".locked-ledger"
LOCKED_STAMP_PREFIX = ".locked-stamp/"
LOCKED_LEDGER_VERSION = "locked-v1"
LOCKED_STAMP_VERSION = "locked-stamp-v1"
# [critic I-6] 封存审计轨迹：append-only 日志，降低「台账+封存行同时删光即 SKIP」的洗白空间。
LOCKED_LOG_NAME = "locked-ledger.log"
LOCKED_STATES = ("locked", "overridden")
# 用户逐字原话中必须出现其一，才承认 override 授权（Rule 122.7）。
LOCKED_OVERRIDE_MARKERS = ("改设定", "换方案", "这条不要了", "作废", "改成",
                           "取消该设定", "修改设定", "修改该设定")

ARRAY_SECTIONS = (
    "evidence_binding",
    "requirements", "goals", "vcs", "phases", "findings", "audits", "delegations",
    # [2026-11-22 task-jsonderive-deploy-20261122] What: 追加 29 个语义段数组 section。
    # Why: 原行为只覆盖 7 段，MD 语义段（Actions/Error Log/S-unit/Phase Gates 等）只能直接 Edit MD；
    #       纳入后 add/get/update/delete/tag-add 的 --section choices 由元组自动生效，不新增子命令。
    "actions", "files", "test_results", "errors", "reboot5q", "knowledge_use",
    "research", "decisions", "issues", "resources", "visual",
    "root_causes", "invariants", "spec_baseline", "progress_baseline", "scope_limits",
    "changes", "knowledge", "research_status", "evidence_faces", "tool_use", "s_units",
    "anti_regress", "fmea", "todo_sync", "key_questions",
    "phase_gates", "knowledge_compliance", "cross_checks",
    # [2026-11-25 task-json-template P1] What: template_checks 纳入通用数组段（set/get/update/delete/tag-add 自动可用）。
    # Why: 勾选需唯一权威入口，复用现有 CRUD 引擎而非另造编辑面；template_doc/template_ref 是顶层对象/字符串。
    "template_checks",
    # [2026-11-25 task-output-example-contract] What: Rule 113 输出示例契约段（完整示例+可复用模板的结构化承载位）。
    # Why: 原计划只有 criterion/command/evidence 的「可验证」契约，缺「可模仿」的产出形态；
    #      用户投诉「说输出 JSON 却不给 JSON 实例」即由此漏检。
    "output_examples",
)

# [2026-11-22 task-jsonderive-deploy-20261122] What: 把原 TOP_LEVEL_KEYS 的双重语义拆开。
# Why: 原行为中 TOP_LEVEL_KEYS 既当 required 又当 allowed；新字段全部可选，若直接并入会让
#       存量 plan-state.json（StoryLab 空壳）validate FAIL，故 required 保持原 14 键不变。
REQUIRED_TOP_LEVEL_KEYS = (
    "schema_version", "task_id", "plan_tier", "execution_lane", "created_at", "updated_at",
    "requirements", "goals", "vcs", "phases", "findings", "audits", "delegations", "tags",
)
OPTIONAL_TOP_LEVEL_KEYS = (
    # 新增数组段（与 ARRAY_SECTIONS 尾部一致，供顶层 allowed/写入校验使用）
    "actions", "files", "test_results", "errors", "reboot5q", "knowledge_use",
    "research", "decisions", "issues", "resources", "visual",
    "root_causes", "invariants", "spec_baseline", "progress_baseline", "scope_limits",
    "changes", "knowledge", "research_status", "evidence_faces", "tool_use", "s_units",
    "anti_regress", "fmea", "todo_sync", "key_questions",
    "phase_gates", "knowledge_compliance", "cross_checks", "output_examples",
    "evidence_binding",
    # 新增对象/标量段（progress / findings / task_plan / verification 的非数组语义）
    "resume_report", "understanding", "config", "dual_qc", "goal_verdict", "core_question",
    "isolation", "batch", "delegation_stats", "chain", "quality_gates", "outcome",
    "template_type", "template_ref", "template_doc", "template_checks", "template_body", "next_step",
    # [2026-11-26 task-source-registry] 顶层验收对象（可选）
    "acceptance",
    # [2026-11-27 task-boundary-advance-20261127] 范围边界机器门（可选，存量计划缺省放行）
    "scope_boundary",
)
TOP_LEVEL_KEYS = REQUIRED_TOP_LEVEL_KEYS + OPTIONAL_TOP_LEVEL_KEYS

# 新增条目时补齐的合法默认面（Why：避免 Agent 手写半条目导致 schema 校验失败；
# 身份字段 id/round 仍强制，缺失即报错，不静默造 id）。
ENTRY_DEFAULTS: dict[str, dict[str, Any]] = {
    "requirements": {"text": "", "type": "手段", "vc": [], "tags": []},
    # [2026-11-27 task-comet-trust-evidence-binding 修复] What: evidence_binding 默认面覆盖 schema required 四项，且不含 id。
    # Why: 本段已入 ARRAY_SECTIONS 却缺默认面，normalize_entry 在 legal_keys 处 KeyError；schema
    #       additionalProperties:false 且无 id，禁止伪造身份，条目以 path 定位。
    "evidence_binding": {"path": "", "sha256": "", "version": "", "recorded_at": ""},
    "goals": {"text": "", "tags": [],
              # [2026-11-22 task-jsonderive-deploy-20261122] What: goal 证据默认空串; Why: 有值时 render 输出 [goal:G<n>] 证据行（evidence-anchor 门消费面）。
              "evidence": ""},
    "vcs": {"criterion": "", "command": "", "status": "pending", "evidence": "", "tags": []},
    "phases": {"status": "pending", "s_units": [], "v_checks": [], "tags": [],
               # [2026-11-22 task-jsonderive-deploy-20261122] What: Phase 显示名/起始时间默认空; Why: Started 供 3file-gate mtime 锚点，name 供 `### Phase <id>: <name>` 标题。
               "name": "", "started": ""},
    "findings": {"text": "", "source": "", "tags": []},
    "audits": {"verdict": "REJECTED", "by": "", "counts": {"C": 0, "I": 0, "W": 0}, "at": "", "tags": []},
    "delegations": {"agent": "", "scope": "", "status": "pending", "tags": []},
    # [2026-11-22 task-jsonderive-deploy-20261122] 新 section 默认面：覆盖 schema required 字段
    # （除 id），Why: 通用 `add --section X --json '{"id":"..."}'` 也能一次落库成功，
    # 原行为缺字段即被 validate 拒绝；自由文本留空串，数组留空表，计数留 0。
    "actions": {"phase": "", "text": "", "at": ""},
    "files": {"phase": "", "path": "", "change": ""},
    "test_results": {"phase": "", "test": "", "input": "", "expected": "", "actual": "", "status": "pending"},
    "errors": {"timestamp": "", "error": "", "attempt": 0, "resolution": "",
               "root_cause": "", "prevention": "", "trigger": ""},
    "reboot5q": {"question": "", "answer": ""},
    "knowledge_use": {"phase": "", "source": "", "purpose": ""},
    "research": {"claim": "", "source": ""},
    "decisions": {"decision": "", "rationale": ""},
    "issues": {"issue": "", "resolution": ""},
    "resources": {"locator": ""},
    "visual": {"finding": "", "source": ""},
    "root_causes": {"process": "", "defect": "", "fix": "", "vc": ""},
    "invariants": {"state": "", "item": "", "anchor": ""},
    # [2026-11-26 task-source-registry] spec_baseline 扩展新字段（dimension/disposition/fallback_reason/tags），默认宽松保持向后兼容。
    "spec_baseline": {"verbatim": "", "anchor": "", "rule": "", "sha": "",
                      "dimension": "", "disposition": "pending", "fallback_reason": "", "tags": []},
    "progress_baseline": {"item": "", "snapshot": "", "metric": "", "ban": "", "status": ""},
    "scope_limits": {"category": "", "allow": [], "deny": []},
    "changes": {"object": "", "type": "", "absorb": "", "quote": "", "basis": "", "action": ""},
    "knowledge": {"category": "", "name": "", "loc": "", "level": "", "confirmed": "",
                  # [2026-11-22 task-jsonderive-deploy-20261122] What: 知识消费态/落点默认空; Why: findings.md 知识对齐表 4 列需从 JSON 派生（consumed/landing）。
                  "consumed": "", "landing": ""},
    "research_status": {"unit": "", "state": "", "keywords": "", "channels": "", "output": "", "net": ""},
    "evidence_faces": {"face": "", "target": "", "method": "", "anchor": "", "status": ""},
    "tool_use": {"phase": "", "tools": "", "why": ""},
    # [2026-11-24 task-sp-driven-invocation H5] What: s_units 默认键增 escort_skills（字符串数组）。
    # Why: 伴飞技能 .md 路径原本无专用编码载体，parallel 占「伴飞技能」列致 Rule 59.2 路径无法入库；
    #      类型与 s_units 其他数组字段一致（审计 N-I-3/NIT，非单一字符串）。
    "s_units": {"phase": "", "name": "", "executor": "", "files": "", "actions": "",
                "verify": "", "duration": "", "granularity": "", "parallel": "",
                "escort_skills": []},
    "anti_regress": {"item": "", "method": "", "anchor": "", "result": ""},
    "fmea": {"phase": "", "mode": "", "severity": 0, "occurrence": 0,
             "detection": 0, "rpn": 0, "fallback": ""},
    "todo_sync": {"trigger": "", "action": ""},
    "key_questions": {"question": "", "answer": ""},
    "phase_gates": {"goal": "", "depends": [], "done_when": "", "checks": [], "status": ""},
    "knowledge_compliance": {"item": "", "status": ""},
    "cross_checks": {"item": "", "method": "", "result": ""},
    # [2026-11-25 task-json-template P1] What: 结构化勾选条目默认面；checked 为 bool（非字符串），
    # Why: normalize_entry 经通用 add/update 补默认后须直接通过 _validate_entry/schema 校验。
    "template_checks": {"section": "", "block": "", "text": "", "checked": False,
                        "note": "", "tags": []},
    # [2026-11-25 task-output-example-contract] Rule 113 条目默认面：身份 id 强制，其余按 schema required 补齐。
    # Why: 默认面让字段名齐全；vc_refs 仍须显式给 ≥1 个 VC（Rule 113.4），空引用由 _validate_entry 拒绝。
    "output_examples": {"deliverable": "", "format": "", "example": "", "template": "", "vc_refs": [], "tags": []},
}

# [2026-11-23 task-planner-lean 修1] 字段别名归一表：section -> {常见误写字段: 合法字段}。
# What: Agent 凭直觉写 research.question / decisions.source / errors.time 等近义字段，旧行为
#       _validate_entry 以"未知字段 X"硬拒且不给合法字段名，逼出 6-7 次盲试（sess_093593a1 实测）。
# Why: 修脚本容错面而非降校验强度——只在"合法字段未出现"时把误写字段搬过去，绝不覆盖显式正确值；
#       真类型错误（如 attempt="1"）仍由 _validate_entry 原样硬拒（selftest-planctl.py:405 依赖此行为）。
FIELD_ALIASES: dict[str, dict[str, str]] = {
    "research": {"question": "claim", "conclusion": "source", "desc": "claim"},
    "decisions": {"source": "rationale", "reason": "rationale", "desc": "decision"},
    "errors": {"time": "timestamp", "when": "timestamp", "msg": "error"},
    "actions": {"desc": "text", "when": "at"},
    "test_results": {"desc": "test", "result": "status"},
    "findings": {"desc": "text"},
    "issues": {"desc": "issue"},
    "resources": {"desc": "locator", "url": "locator"},
}
# 可自动补的时间字段（仅缺失时补；不补 id 以保留"缺 id 报错"契约；不动类型校验）。
AUTO_STAMP: dict[str, str] = {"errors": "timestamp", "audits": "at", "actions": "at"}

# [2026-11-22 task-jsonderive-deploy-20261122] 顶层对象字段规格：field → (required 集, 字段谓词, 是否允许额外键)。
# What: 为 set --field 写入的对象段提供与 schema 等价的手写校验；Why: jsonschema 缺失时行为仍需一致，
#       且 config 是自由扩展对象（原行为无该字段），显式放行额外键避免误拒未来配置项。
STR_FIELD = lambda v: isinstance(v, str)
INT_FIELD = lambda v: isinstance(v, int) and not isinstance(v, bool)
BOOL_FIELD = lambda v: isinstance(v, bool)
STR_LIST_FIELD = lambda v: isinstance(v, list) and all(isinstance(x, str) for x in v)
STR_LIST_NONEMPTY_FIELD = lambda v: isinstance(v, list) and all(isinstance(x, str) and x != "" for x in v)
OBJECT_FIELD_SPECS: dict[str, tuple[set[str], dict[str, Callable[[Any], bool]], bool]] = {
    "resume_report": ({"path"}, {"path": STR_FIELD, "last": STR_FIELD}, False),
    "understanding": (set(), {k: STR_FIELD for k in ("original", "model", "options", "direction")}, False),
    "config": (set(), {"code_review": STR_FIELD, "session_id": STR_FIELD,
                       "worktree_path": STR_FIELD, "scope_files": STR_LIST_FIELD}, True),
    "dual_qc": (set(), {k: STR_FIELD for k in ("scope", "exempt", "multi_file")}, False),
    "goal_verdict": ({"goal", "verdict"},
                     {k: STR_FIELD for k in ("goal", "verdict", "evidence", "unresolved", "excluded", "next")}, False),
    "core_question": ({"text"}, {k: STR_FIELD for k in ("text", "checks", "verdict")}, False),
    "isolation": (set(), {k: STR_FIELD for k in ("conflict", "path", "branch", "merge_back")}, False),
    "batch": (set(), {"total": INT_FIELD, "success": INT_FIELD, "failed": INT_FIELD, "rate": STR_FIELD,
                      "sampled_pass": INT_FIELD, "sampled_fail": INT_FIELD,
                      "pre_check": STR_FIELD, "rollback": STR_FIELD}, True),
    "delegation_stats": (set(), {k: INT_FIELD for k in ("total", "subagent", "parallel_width", "verified")}, True),
    "chain": (set(), {k: STR_FIELD for k in ("mode", "blocks", "handoffs")}, False),
    "quality_gates": (set(), {"delegation_reverify": STR_FIELD, "quality_control": STR_FIELD}, False),
    # [2026-12-03 task-gate-fix-20261203-a/A-4] What: outcome 增加可选子对象 verified（终验回执）。
    # Why: 写 COMPLETE 必须同时落「哪个门、什么 rc、何时、写前 state 摘要」；不扩规格会把门回执
    #      误判为未知字段，逼 Agent 绕过 planctl 直接改 JSON。对象内键由门写入，允许额外键以兼容
    #      后续门补充的证据字段（与 config/batch 同口径）。
    "outcome": ({"result"}, {"result": STR_FIELD, "blocked_reason": STR_FIELD,
                             "verified": lambda v: isinstance(v, dict)}, False),
    # [2026-11-25 task-json-template P1] What: template_doc 顶层对象最小校验（深校验见 _validate_template_doc）。
    # Why: jsonschema 是可选依赖，手写校验必须独立拦住坏 meta/sections；其余字段允许扩展。
    "template_doc": ({"schema_version", "meta", "sections"},
                     {"schema_version": lambda v: isinstance(v, int) and not isinstance(v, bool) and v == 1,
                      "meta": lambda v: isinstance(v, dict),
                      "sections": lambda v: isinstance(v, list)}, True),
    # [2026-11-26 task-source-registry] acceptance object
    "acceptance": ({"status"}, {"status": lambda v: v in ("awaiting", "accepted", "rejected") or v == "",
                                "date": STR_FIELD, "anchor": STR_FIELD}, True),
    # [2026-11-27 task-boundary-advance-20261127] scope_boundary: 范围边界机器门权威字段。
    # Why: 无写路径比对门导致任务A无限拓展；对象字段由 planctl scope-set/scope-extend 唯一写入口维护。
    "scope_boundary": (set(), {
        "enabled": BOOL_FIELD,
        "include": STR_LIST_NONEMPTY_FIELD,
        "exclude": STR_LIST_NONEMPTY_FIELD,
        "declared_by": STR_FIELD,
        "updated_at": STR_FIELD,
    }, False),
}


class PlanctlError(Exception):
    """planctl 业务异常：统一由 main() 转 stderr + rc 1，禁止静默吞错。"""


# ── 审计问题 issue 与无进展判定（2026-11-21 task-audit-rework-cap-20261121）──────
# What: issue.key 是跨轮无进展判定的唯一机器信号；开放 C/I = severity∈{C,I} 且 state∈{open,new}。
# Why: 旧机器门只校验末段 APPROVED 形态，R1→R9 可反复以「I-5 残留」重现而一路 PASS；
#       文本口径「连续≥3轮无进展→呈报用户」无机器判定。本组函数把该口径落为可测的 check 判定。
ISSUE_KEY_RE = re.compile(r"^(C|I|W|N|Q)-[A-Za-z0-9_\u4e00-\u9fff-]{1,48}$")
ISSUE_SEVERITIES = frozenset(("C", "I", "W", "N", "Q"))
ISSUE_STATES = frozenset(("open", "fixed", "accepted", "new", "deferred"))
OPEN_CI_SEVERITIES = frozenset(("C", "I"))
OPEN_CI_STATES = frozenset(("open", "new"))


def _valid_issue(value: Any) -> bool:
    """校验单个 issue 条目；字段集与 schema definitions.audit_issue 一一对应。"""
    if not isinstance(value, dict):
        return False
    if not set(value).issubset({"key", "severity", "state", "title"}):
        return False
    if not {"key", "severity", "state"}.issubset(value):
        return False
    key = value.get("key")
    return (isinstance(key, str) and bool(ISSUE_KEY_RE.match(key))
            and value.get("severity") in ISSUE_SEVERITIES
            and value.get("state") in ISSUE_STATES
            and ("title" not in value or isinstance(value["title"], str)))


def parse_issues_json(raw: str | None) -> list[dict[str, Any]] | None:
    """解析 audit-add --issues-json；未提供时返回 None（旧行为不变），非法输入显式报错。"""
    if raw is None or not raw.strip():
        return None
    try:
        parsed = json.loads(raw)
    except json.JSONDecodeError as exc:
        raise PlanctlError(f"--issues-json 非法 JSON: {exc}") from exc
    if not isinstance(parsed, list):
        raise PlanctlError("--issues-json 必须是 JSON 数组")
    bad = [x for x in parsed if not _valid_issue(x)]
    if bad:
        raise PlanctlError("--issues-json 条目非法（key 须 C|I|W|N|Q-<1..48 字符>，"
                           f"severity/state 须属枚举，必填 key/severity/state）: {bad[:3]!r}")
    return parsed


def open_ci_keys(audit: dict[str, Any]) -> set[str]:
    """返回该审计轮尚未关闭的 C/I issue key 集合；无 issues 字段=无信号（空集）。"""
    issues = audit.get("issues")
    if not isinstance(issues, list):
        return set()
    return {str(x["key"]) for x in issues
            if isinstance(x, dict) and x.get("severity") in OPEN_CI_SEVERITIES
            and x.get("state") in OPEN_CI_STATES and isinstance(x.get("key"), str)}


def audit_no_progress(audits: list[dict[str, Any]]) -> tuple[bool, str, str]:
    """判定审计是否无进展，并返回区分两种止损的触发 token。

    [2026-11-23 task-planner-lean 修3] What: 在原有「最近 3 连续 REJECTED 且开放 C/I key 集
          完全相同」之外新增第二触发「累计 REJECTED≥4 且末轮非 APPROVED」。
    Why: 原判定只认 key 集一字不差；sess_093593a1 真实审计 2C/12I→1C/6I→0C/3I→0C/1I→0C/0I
         每轮换 key，判定永不命中，5 轮烧 4-5 小时仍不上抛。同一计划反复打回≥4 轮本身即真无
         进展，应强制走 decision-arbiter/AskUser，禁止继续自动派发同类修复。
    返回 (是否命中, 各轮 key 集合详情, 触发 token)：token ∈ {NO_PROGRESS_STREAK_3,
    CUMULATIVE_REJECTED_4, ""}。末轮 APPROVED 一律跳过（收敛不误伤，真实样本 R4 APPROVED
    不再误判）；streak 判定跳过无 issues 字段的轮（无信号），累计判定则计入（反复打回即信号）。
    """
    if not audits:
        return False, "", ""
    last = max(audits, key=lambda a: a.get("round", 0))
    if last.get("verdict") == "APPROVED":
        return False, "末轮 APPROVED 已收敛，跳过无进展判定", ""
    rejected = sorted((a for a in audits if a.get("verdict") == "REJECTED"),
                      key=lambda a: a.get("round", 0))
    signaled = [(a.get("round"), open_ci_keys(a)) for a in rejected if "issues" in a]
    details = ", ".join(f"R{r}={{{', '.join(sorted(k)) or '∅'}}}" for r, k in signaled[-3:])
    if len(signaled) >= 3:
        tail = signaled[-3:]
        rounds = [r for r, _ in tail]
        consecutive = all(rounds[j + 1] - rounds[j] == 1 for j in (0, 1))
        sets = [k for _, k in tail]
        # 判定口径=「key 集完全相同」而非「末轮 ⊆ 前轮」：后者会把真实清零误判为无进展。
        if consecutive and sets[0] and sets[0] == sets[1] == sets[2]:
            return True, details, "NO_PROGRESS_STREAK_3"
    # 第二触发：累计 REJECTED≥4（末轮非 APPROVED 已在顶部短路，无需重复判）。
    if len(rejected) >= 4:
        return True, details, "CUMULATIVE_REJECTED_4"
    return False, details, ""


def audit_cap(audits: list[dict[str, Any]]) -> tuple[bool, str]:
    """[task-perf-default-mini 2026-11-24] 审计轮数硬刹车：累计 REJECTED≥2 且无 APPROVED 即命中。

    What: 只看轮数与 APPROVED 存在性，不看 issue key、不看审计体名——轮数是唯一客观信号。
    Why: 既有 NO_PROGRESS_STREAK_3/CUMULATIVE_REJECTED_4 都依赖 issues 字段比对 key 集或
         累计 4 轮，真实任务审计条目从不带 issues → 永不命中（判例 5 轮审计烧 1h）。
         原行为=审计循环体内无任何脚本被调用，止损只挂默认 warn 的 attest 上；本层为新增
         独立刹车，不改 109/96.7 既有判定语义。
    返回 (命中bool, 触发token)；token="AUDIT_CAP_2" 或 ""。任一 APPROVED（含末轮）视为真实
    收敛，不命中。
    """
    rejected = [a for a in audits if a.get("verdict") == "REJECTED"]
    any_approved = any(a.get("verdict") == "APPROVED" for a in audits)
    if len(rejected) >= 2 and not any_approved:
        return True, "AUDIT_CAP_2"
    return False, ""


# [2026-11-24 task-perf-default-mini] 审计刹车文案：planctl 写入回显与 PreToolUse 拦截共用同一口径。
AUDIT_CAP_MESSAGE = (
    "[audit-cap] ⛔ 本计划审计已累计 2 轮 REJECTED（AUDIT_CAP_2）："
    "禁止再派任何第 3 轮审计体（换 critic key/换审计体名不构成合法理由）。"
    "唯一出口：派一次 decision-arbiter 终裁，按裁决由主进程收口并在计划登记 "
    "[audit-converge] 行 + 遗留风险清单。"
)


# ─────────────────────────────────────────────────────────────────────────────
# 时间与 JSON I/O
# ─────────────────────────────────────────────────────────────────────────────

def now_iso() -> str:
    """返回 UTC 的 ISO8601 时间戳（秒精度，Z 后缀），作为 updated_at/at 的权威时钟。"""
    return dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z")


def state_path(plan_dir: Path) -> Path:
    """返回该 plan-dir 下权威源文件的绝对路径。"""
    return plan_dir.resolve() / STATE_NAME


def check_plan_dir(plan_dir: str | Path) -> Path:
    """校验 plan-dir 必须是已存在目录，否则报错（避免默默创建到错误位置）。"""
    p = Path(plan_dir).resolve()
    if not p.is_dir():
        raise PlanctlError(f"plan-dir 缺失或非目录: {p}")
    return p


def read_state(plan_dir: Path) -> dict[str, Any]:
    """读取并 JSON 解析权威源；文件缺失/非法 JSON/顶层非 object 均显式报错。"""
    p = state_path(plan_dir)
    if not p.exists():
        raise PlanctlError(f"plan-state.json 不存在: {p}（先运行 planctl init）")
    try:
        doc = json.loads(p.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        raise PlanctlError(f"plan-state.json 非法 JSON: {p}:{exc.lineno}:{exc.colno} {exc.msg}") from exc
    if not isinstance(doc, dict):
        raise PlanctlError(f"plan-state.json 顶层必须是 object: {p}")
    return doc


def json_bytes(obj: Any) -> bytes:
    """稳定序列化：保留中文、缩进 2、末尾换行，供人直接 diff 也可读。"""
    return (json.dumps(obj, ensure_ascii=False, indent=2) + "\n").encode("utf-8")


def atomic_write(path: Path, data: bytes | str) -> Path:
    """同目录临时文件 → 写满并 fsync → os.replace 原子替换；异常清理临时文件后重抛。

    WHY：禁止直接 open(path,'w')——进程中断会留下半文件，下游 validate 读到的既非旧版也非新版。
    """
    if isinstance(data, str):
        data = data.encode("utf-8")
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(prefix=f".{path.name}-", suffix=".tmp", dir=str(path.parent))
    tmp = Path(tmp_name)
    try:
        with os.fdopen(fd, "wb") as fh:
            fh.write(data)
            fh.flush()
            os.fsync(fh.fileno())
        os.replace(str(tmp), str(path))
    except BaseException:
        try:
            tmp.unlink()
        except OSError:
            pass
        raise
    return path


# ─────────────────────────────────────────────────────────────────────────────
# 备份 / 恢复 / 历史
# ─────────────────────────────────────────────────────────────────────────────

def list_backups(plan_dir: Path) -> list[Path]:
    """按文件名（时间戳+序号，字典序即时间序）返回全部历史备份， newest first。"""
    hist = plan_dir / HISTORY_DIR
    if not hist.is_dir():
        return []
    pattern = re.compile(r"^plan-state-\d{8}T\d{6}-\d+\.json$")
    files = [p for p in hist.glob("plan-state-*.json") if pattern.match(p.name)]
    return sorted(files, reverse=True)


def prune_history(plan_dir: Path) -> None:
    """仅保留最近 HISTORY_LIMIT 版；超出的按时间序删最旧（不改用户其它文件）。"""
    for old in list_backups(plan_dir)[HISTORY_LIMIT:]:
        old.unlink()


def backup_state(plan_dir: Path) -> Path | None:
    """把当前权威源复制为 .history/plan-state-<YYYYmmddTHHMMSS>-<seq>.json；无源则 None。"""
    src = state_path(plan_dir)
    if not src.exists():
        return None
    hist = plan_dir / HISTORY_DIR
    hist.mkdir(parents=True, exist_ok=True)
    stamp = dt.datetime.now().strftime("%Y%m%dT%H%M%S")
    seq = 1
    while True:
        dest = hist / f"plan-state-{stamp}-{seq:02d}.json"
        if not dest.exists():
            break
        seq += 1
    atomic_write(dest, src.read_bytes())  # 备份本身也走原子写，防止备份半文件
    prune_history(plan_dir)
    return dest


def commit_state(plan_dir: Path, doc: dict[str, Any], *, backup: bool = True,
                 touch: bool = True) -> Path:
    """写前校验 → 备份 → 原子写 → 回读校验；任何失败都用备份回滚旧版。

    WHY：这是所有写命令的唯一出口。校验失败必须在触碰磁盘前发生；回读校验兜住序列化/编码层
    的意外（如不可序列化对象），失败时旧版必须原样保留，绝不留半文件。
    """
    new_doc = copy.deepcopy(doc)
    if touch:
        new_doc["updated_at"] = now_iso()
    # [2026-12-03 task-stop-causes-20261203] next_step 是派生视图，不靠手工维护：
    # 任何状态变更都重算为可执行下一步，保证 render/recover/门失败信息拿到的是命令而非散文。
    new_doc["next_step"] = derive_next_step(new_doc, plan_dir)
    errors = validate_state(new_doc)
    if errors:
        raise PlanctlError("写前 schema 校验失败，拒绝写入: " + " | ".join(errors[:6]))

    src = state_path(plan_dir)
    bak = backup_state(plan_dir) if backup and src.exists() else None
    try:
        atomic_write(src, json_bytes(new_doc))
        after = read_state(plan_dir)
        after_errors = validate_state(after)
        if after_errors:
            raise PlanctlError("写后 schema 校验失败: " + " | ".join(after_errors[:6]))
    except BaseException:
        if bak is not None and bak.exists():
            atomic_write(src, bak.read_bytes())  # 回滚同样原子，避免恢复过程再产生半文件
        raise
    return src


# ─────────────────────────────────────────────────────────────────────────────
# 调研门（写阶段拆分 / 首次开工的必经点）
# ─────────────────────────────────────────────────────────────────────────────

def _research_footing_gate(plan: Path, doc: dict[str, Any], where: str) -> int:
    """在「写阶段拆分」与「首次开工」前跑调研门 F1 判定；返回 0 放行 / 3 阻断。

    What（2026-12-03 task-gate-fix-20261203-a/A-2，修复缺陷1：调研门只在收尾运行
      （check-complete.sh:522 唯一调用点），本改动把它接到写阶段拆分与开工必经点）：
      以子进程运行同目录 check-research-footing.sh <plan_dir> --enforce --only F1，只判
      F1（工程面任务至少一条可解析权威来源）。子进程 stdin 置空、捕获输出。
    Why：调研门原先只在收尾总检查触发，而收尾检查在部分运行时不自动触发，导致「先写方案/
      先开工、后补一条来源」即可绕过。把门放到状态机真正必经的写入口，让「不调研就无法
      推进阶段」成为结构性约束；FAIL 文本原样透传，使跳过/降级可见可审计。
    判定口径（与任务书 A-2 一致）：
      rc=1 → 门输出原样到 stderr + 一行 [next] 修法提示，返回 3（调用方不得写入/翻状态）；
      rc=0 → 返回 0；
      rc=2 或门脚本缺失/无法执行 → stderr 一行 WARN 放行，返回 0（保持既有 fail-open 口径，
      关键门缺失改失败由 C 轨道统一处理，此处不抢先）。
    """
    gate = SCRIPT_DIR / "check-research-footing.sh"
    if not gate.is_file():
        print(f"planctl: [research-gate] WARN 门脚本缺失（{gate}），{where} 放行（fail-open）",
              file=sys.stderr)
        return 0
    # 门的工程面/来源判定读的是磁盘 plan-state.json；为让门看到「写入之后」的 doc（新增
    # phases 的名称参与关键词判定），把待写 doc 暂存为同计划目录内的临时 state 文件再传给门。
    # 放在 plan 目录内是为了让 path:line 相对定位与 sidecar（research-volume.json 等）解析
    # 与正式运行时一致；finally 清理，不污染计划目录。
    staged: Path | None = None
    try:
        fd, tmp_name = tempfile.mkstemp(prefix=".plan-state-gate-", suffix=".json", dir=str(plan))
        staged = Path(tmp_name)
        with os.fdopen(fd, "wb") as fh:
            fh.write(json_bytes(doc))
        cmd = ["bash", str(gate), str(staged), "--enforce", "--only", "F1"]
        try:
            proc = subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True)
        except OSError as exc:
            print(f"planctl: [research-gate] WARN F1 门无法执行（{where}: {exc}），放行（fail-open）",
                  file=sys.stderr)
            return 0
        if proc.returncode == 1:
            # 门输出原样透传到 stderr（不改写、不合并），保证 [research-gate] FAIL F1 可见。
            for stream in (proc.stdout, proc.stderr):
                if stream:
                    for line in stream.splitlines():
                        print(line, file=sys.stderr)
            print("[next] 先调研，再用 planctl add --section resources --json "
                  "'{\"id\":\"R1\",\"locator\":\"https://...\"}' 写入至少一条可解析来源"
                  "（http(s):// 或 \"绝对路径:行号\"），然后重试当前命令", file=sys.stderr)
            return 3
        if proc.returncode == 2:
            detail = ((proc.stderr or proc.stdout or "").strip().splitlines() or [""])[0]
            print(f"planctl: [research-gate] WARN F1 门自身异常 rc=2（{where}），放行；"
                  f"{detail}", file=sys.stderr)
        return 0
    finally:
        if staged is not None:
            try:
                staged.unlink()
            except OSError as exc:
                # 清理失败也要可见（临时 state 残留会影响下一次判定），但不改变门判定结果。
                print(f"planctl: [research-gate] WARN 临时 state 清理失败（{staged}: {exc}）",
                      file=sys.stderr)


# ─────────────────────────────────────────────────────────────────────────────
# 完成态终验门（写 outcome=COMPLETE 的必经点）
# ─────────────────────────────────────────────────────────────────────────────

def _record_force_waiver(plan: Path) -> None:
    """强制写 COMPLETE 时记一行豁免账本；账本库不存在按 A-7 契约跳过。

    What（2026-12-03 task-gate-fix-20261203-a/A-4 + A-7）：以子进程调用
      <SCRIPT_DIR>/lib/waiver-log.sh record --gate planctl.py --kind FORCE
      --via --force-unverified。
    Why: 强制放行必须是可审计的例外而不是静默后门；账本 CLI 契约 rc 恒 0、永不阻断调用方，
      故本函数即使 rc!=0 / 超时也只把失败暴露到 stderr，不回滚已授权的完成态。
    """
    ledger = SCRIPT_DIR / "lib" / "waiver-log.sh"
    if not ledger.is_file():
        return
    cmd = ["bash", str(ledger), "record", "--plan-dir", str(plan), "--gate", "planctl.py",
           "--kind", "FORCE", "--via", "--force-unverified"]
    try:
        proc = subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True,
                              timeout=60)
    except (OSError, subprocess.TimeoutExpired) as exc:
        print(f"planctl: [waiver] WARN 豁免账本记录失败（{exc}）；强制写入仍继续", file=sys.stderr)
        return
    if proc.returncode != 0:
        detail = ((proc.stderr or proc.stdout or "").strip().splitlines() or [""])[0]
        print(f"planctl: [waiver] WARN 豁免账本 rc={proc.returncode}，未留痕：{detail}",
              file=sys.stderr)


def _completion_gate(plan: Path, outcome: dict[str, Any], *, force: bool) -> int:
    """写 COMPLETE 前同步跑收尾检查；rc=0 填回执返回 0，rc!=0 返回 3（强制时填回执返回 0）。

    What: 修复缺陷2：收尾总检查在 ZCode 上无自动扳机（config 无 Stop），故把完成声明绑定终验。
      [2026-12-03 主进程裁决] 子进程运行 <SCRIPT_DIR>/check-complete.sh
      <plan_dir>/task_plan.md：$1 的语义是 plan 文件（check-complete.sh:5,17-18），传目录会
      命中 :455-458「No task_plan.md found」早退 rc=0，形成静默放行。stdin=DEVNULL，捕获
      stdout+stderr，超时 COMPLETE_GATE_TIMEOUT；rc=0 时给 outcome 写 verified
      {gate, rc, at, state_sha256}，state_sha256 取写入前 plan-state.json 的 sha256。
      task_plan.md 缺失时按既有早退口径 rc=0 放行，但 stderr 打 WARN 明示终验未运行。
    Why: 旧口径允许不跑终验就写完成，收尾检查只在别的运行时被 Stop hook 触发，ZCode 上等于
      没有扳机。把门放进唯一写入口 commit_state 之前，失败时不触碰状态文件，强制时必须
      留 verified.forced 与豁免账本，避免"口头完成"和"审计不到例外"两种假绿。目录早退路径
      必须可见，否则「没有计划」与「终验通过」在审计面上不可区分。
    """
    gate = SCRIPT_DIR / "check-complete.sh"
    if not gate.is_file():
        raise PlanctlError(f"收尾检查门脚本缺失（{gate}）：拒绝无终验的 COMPLETE")
    plan_file = plan / "task_plan.md"
    if not plan_file.is_file():
        print(f"planctl: [completion-gate] WARN {plan_file} 不存在；check-complete.sh 按既有口径"
              "早退 rc=0，本次终验未运行", file=sys.stderr)
    try:
        before = state_path(plan).read_bytes()
    except OSError as exc:
        raise PlanctlError(f"读取写入前 plan-state.json 失败（无法计算 state_sha256）: {exc}") from exc
    state_sha = hashlib.sha256(before).hexdigest()
    try:
        proc = subprocess.run(["bash", str(gate), str(plan_file)], stdin=subprocess.DEVNULL,
                              capture_output=True, text=True, timeout=COMPLETE_GATE_TIMEOUT)
    except subprocess.TimeoutExpired as exc:
        raise PlanctlError(f"收尾检查超过 {COMPLETE_GATE_TIMEOUT}s，拒绝写入 COMPLETE: {exc}") from exc
    except OSError as exc:
        raise PlanctlError(f"收尾检查无法执行（{gate}: {exc}），拒绝写入 COMPLETE") from exc

    rc = proc.returncode
    if rc == 0:
        outcome["verified"] = {"gate": gate.name, "rc": 0, "at": now_iso(),
                               "state_sha256": state_sha}
        return 0

    # 门输出原样透传到 stderr（只截最后 40 行，避免终验长日志淹没 [next] 提示）。
    lines = [ln for stream in (proc.stdout, proc.stderr) if stream for ln in stream.splitlines()]
    for line in lines[-40:]:
        print(line, file=sys.stderr)
    if not force:
        print("[next] 按上方收尾检查失败项修正后重试；确需先记录完成态时用 "
              "--force-unverified（强制会记豁免账本，不代表终验通过）", file=sys.stderr)
        return 3
    outcome["verified"] = {"gate": gate.name, "rc": rc, "forced": True, "at": now_iso()}
    print(f"planctl: [completion-gate] WARN 收尾检查 rc={rc}，--force-unverified 强制写入 COMPLETE"
          "（已请求豁免账本记录）", file=sys.stderr)
    _record_force_waiver(plan)
    return 0


# ─────────────────────────────────────────────────────────────────────────────
# Schema 等价校验（手写权威 + 可选 jsonschema 叠加）
# ─────────────────────────────────────────────────────────────────────────────

_ISO_RE = re.compile(r"^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2}:\d{2}(\.\d+)?(Z|[+-]\d{2}:\d{2})?)?$")


def _is_iso8601(value: Any, *, allow_empty: bool = True) -> bool:
    """空串是模板未设置态（init 会填）；其余按 ISO8601 date/datetime 形态校验。"""
    if not isinstance(value, str):
        return False
    if value == "":
        return allow_empty
    return bool(_ISO_RE.match(value))


def _validate_template_doc(value: Any, where: str, errs: list[str]) -> None:
    """深校验 template_doc 的 sections/blocks/checklist items（与 schema 定义等价的手写判定面）。

    [2026-11-25 task-json-template P1] What: 校验 section.id/anchor/kind、block.kind 与
      checklist item.id/checked 的类型；其余字段一律放行（契约「其余字段允许」）。
    Why: jsonschema 是可选依赖且 schema 对 block 采用宽松 additionalProperties，坏模板若不在
      init/set 时被拦住，会在 render 阶段才炸或渲染出错位勾选项；fail-loud 前置到写入口。
    """
    if not isinstance(value, dict):
        errs.append(f"{where}: 必须是 object")
        return
    sections = value.get("sections")
    if not isinstance(sections, list):
        errs.append(f"{where}.sections: 必须是 array")
        return
    for si, section in enumerate(sections):
        sp = f"{where}.sections[{si}]"
        if not isinstance(section, dict):
            errs.append(f"{sp}: 必须是 object")
            continue
        for key in ("id", "anchor"):
            if not STR_FIELD(section.get(key)) or not section[key]:
                errs.append(f"{sp}.{key}: 值非法（{section.get(key)!r}）")
        if section.get("kind") not in ("ref", "blocks"):
            errs.append(f"{sp}.kind: 值非法（{section.get('kind')!r}，须 ref|blocks）")
        blocks = section.get("blocks", [])
        if not isinstance(blocks, list):
            errs.append(f"{sp}.blocks: 必须是 array")
            continue
        for bi, block in enumerate(blocks):
            bp = f"{sp}.blocks[{bi}]"
            if not isinstance(block, dict):
                errs.append(f"{bp}: 必须是 object")
                continue
            kind = block.get("kind")
            if kind not in ("markdown", "checklist", "table", "raw"):
                errs.append(f"{bp}.kind: 值非法（{kind!r}，须 markdown|checklist|table|raw）")
                continue
            if kind != "checklist":
                continue
            items = block.get("items", [])
            if not isinstance(items, list):
                errs.append(f"{bp}.items: 必须是 array")
                continue
            for ii, item in enumerate(items):
                ip = f"{bp}.items[{ii}]"
                if not isinstance(item, dict):
                    errs.append(f"{ip}: 必须是 object")
                    continue
                if not STR_FIELD(item.get("id")) or not item["id"]:
                    errs.append(f"{ip}.id: 必须是非空字符串")
                # 与 schema 的 required [id, checked] 对齐：缺 checked 也拒，避免到 commit 才失败。
                if "checked" not in item or not isinstance(item["checked"], bool):
                    errs.append(f"{ip}.checked: 必须是 bool（{item.get('checked')!r}）")


def _validate_entry(section: str, entry: Any, where: str, errs: list[str]) -> None:
    """对单个数组条目做与 plan-state.schema.json 等价的类型/枚举/必填校验。"""
    if not isinstance(entry, dict):
        errs.append(f"{where}: 必须是 object")
        return
    known: dict[str, Callable[[Any], bool]] = {
        "id": lambda v: isinstance(v, str) and v != "",
        "tags": lambda v: isinstance(v, list) and all(isinstance(t, str) for t in v),
    }
    required = {"id"}
    if section == "evidence_binding":
        # [2026-11-27 task-comet-trust-evidence-binding 修复] What: 手写校验与 schema evidence_binding 定义等价：
        #   required=path/sha256/version/recorded_at，sha256 严格 64 位小写 hex，recorded_at 走 ISO8601 形态判定。
        # Why: 原行为本段落到默认 {id,tags} 分支，合法四项被误报"缺 id + 未知字段"，commit_state 拒写；
        #       known 用全量替换（非 update）以对齐 schema additionalProperties:false，杜绝 id/tags 混入。
        known = {
            "path": lambda v: isinstance(v, str) and v != "",
            "sha256": lambda v: isinstance(v, str) and re.fullmatch(r"[0-9a-f]{64}", v) is not None,
            "version": lambda v: isinstance(v, str) and v != "",
            "recorded_at": lambda v: _is_iso8601(v, allow_empty=False),
        }
        required = {"path", "sha256", "version", "recorded_at"}
    elif section == "requirements":
        known.update({"text": lambda v: isinstance(v, str),
                      "type": lambda v: v in ("目标", "手段"),
                      "vc": lambda v: isinstance(v, list) and all(isinstance(x, str) for x in v)})
        required = {"id", "text", "type", "vc"}
    elif section == "goals":
        # [2026-11-22 task-jsonderive-deploy-20261122] What: 允许可选 evidence 字段; Why: 与 schema goal.properties 对齐，render 据此产出 [goal:G<n>] 证据行。
        # [2026-11-22 task-planctl-exec-surface-20261122] What: 追加可选 name/verify/s_units/status;
        # Why: render「🎯 Goal 单元表」（Rule 66.5 六列锚，attest 拒锁门）需要逐 goal 任务名/完整验证方式/对应 S-unit/状态。
        known.update({"text": lambda v: isinstance(v, str), "evidence": STR_FIELD,
                      "name": STR_FIELD, "verify": STR_FIELD, "status": STR_FIELD,
                      "s_units": lambda v: isinstance(v, list) and all(isinstance(x, str) for x in v)})
        required = {"id", "text"}
    elif section == "vcs":
        known.update({"criterion": lambda v: isinstance(v, str),
                      "command": lambda v: isinstance(v, str),
                      "status": lambda v: v in ("pending", "pass", "fail"),
                      "evidence": lambda v: isinstance(v, str)})
        required = {"id", "criterion", "command", "status", "evidence"}
    elif section == "phases":
        known.update({"status": lambda v: v in ("pending", "in_progress", "complete"),
                      "s_units": lambda v: isinstance(v, list) and all(isinstance(x, str) for x in v),
                      "v_checks": lambda v: isinstance(v, list) and all(isinstance(x, str) for x in v),
                      # [2026-11-22 task-jsonderive-deploy-20261122] What: 可选 name/started; Why: 与 schema 对齐且 phase-start 写入 Started 锚点不被判未知字段。
                      "name": STR_FIELD, "started": STR_FIELD,
                      # [2026-12-01 task-git-version-control] progress.md 每 Phase 段的
                      # `- **R 锚定**：` 行（goal-gate v168 逻辑层要求逐段在案）；由 render 派生。
                      "r_anchor": STR_FIELD})
        required = {"id", "status", "s_units", "v_checks"}
    elif section == "findings":
        known.update({"text": lambda v: isinstance(v, str), "source": lambda v: isinstance(v, str)})
        required = {"id", "text", "source"}
    elif section == "audits":
        known = {
            "round": lambda v: isinstance(v, int) and not isinstance(v, bool) and v >= 1,
            "verdict": lambda v: v in ("APPROVED", "REJECTED"),
            "by": lambda v: isinstance(v, str),
            "at": lambda v: _is_iso8601(v),
            "tags": known["tags"],
            # [2026-11-21] issues 为可选字段（向后兼容旧条目）；一旦出现即逐项按 schema 校验。
            "issues": lambda v: isinstance(v, list) and all(_valid_issue(x) for x in v),
            "counts": lambda v: (
                isinstance(v, dict) and set(v) == {"C", "I", "W"}
                and all(isinstance(v[k], int) and not isinstance(v[k], bool) and v[k] >= 0
                        for k in ("C", "I", "W"))
            ),
        }
        required = {"round", "verdict", "by", "counts", "at"}
    elif section == "delegations":
        known.update({"agent": lambda v: isinstance(v, str), "scope": lambda v: isinstance(v, str),
                      "status": lambda v: v in ("pending", "running", "done", "fail")})
        required = {"id", "agent", "scope", "status"}
    # [2026-11-22 task-jsonderive-deploy-20261122] 新 section 校验分支（What）：required 与
    #   schema definitions 一一对应，字段集与 properties 对齐；原行为这些段根本不在 ARRAY_SECTIONS，
    #   校验器直接报「未知字段」。Why: 通用 add --section 必须写出合法条目，错误在写前暴露。
    #   free_text（含 markdown 原文）只校验类型，不限制内容。
    elif section == "actions":
        known.update({k: STR_FIELD for k in ("phase", "text", "at")})
        required = {"id", "phase", "text"}
    elif section == "files":
        known.update({k: STR_FIELD for k in ("phase", "path", "change")})
        required = {"id", "path", "change"}
    elif section == "test_results":
        known.update({k: STR_FIELD for k in ("phase", "test", "input", "expected", "actual", "status")})
        required = {"id", "test", "status"}
    elif section == "errors":
        known.update({"timestamp": STR_FIELD, "error": STR_FIELD, "attempt": INT_FIELD,
                      "resolution": STR_FIELD, "root_cause": STR_FIELD,
                      "prevention": STR_FIELD, "trigger": STR_FIELD})
        required = {"id", "timestamp", "error"}
    elif section == "reboot5q":
        known.update({"question": STR_FIELD, "answer": STR_FIELD})
        required = {"id", "question", "answer"}
    elif section == "knowledge_use":
        known.update({k: STR_FIELD for k in ("phase", "source", "purpose")})
        required = {"id", "source", "purpose"}
    elif section == "research":
        known.update({"claim": STR_FIELD, "source": STR_FIELD})
        required = {"id", "claim", "source"}
    elif section == "decisions":
        # [2026-11-27 Task 6] What: decisions 条目可选 blocking/confirmed，类型严格 boolean，required 仍仅 id/decision。
        # Why: schema decision_item 已注册这两个字段；手写校验必须与 schema 同步，否则重演 Task 1
        #       「schema 已加、planctl 仍拒」的注册缺陷。存量条目无这两个字段继续合法。
        known.update({"decision": STR_FIELD, "rationale": STR_FIELD,
                      "blocking": BOOL_FIELD, "confirmed": BOOL_FIELD})
        required = {"id", "decision"}
    elif section == "issues":
        known.update({"issue": STR_FIELD, "resolution": STR_FIELD})
        required = {"id", "issue"}
    elif section == "resources":
        known.update({"locator": STR_FIELD})
        required = {"id", "locator"}
    elif section == "visual":
        known.update({"finding": STR_FIELD, "source": STR_FIELD})
        required = {"id", "finding", "source"}
    elif section == "root_causes":
        known.update({k: STR_FIELD for k in ("process", "defect", "fix", "vc")})
        required = {"id", "process", "defect", "fix"}
    elif section == "invariants":
        known.update({k: STR_FIELD for k in ("state", "item", "anchor")})
        required = {"id", "state", "item", "anchor"}
    elif section == "spec_baseline":
        # [2026-11-26 task-spec-consumption-chain S3] What: 基线条目 id 前缀扩展到
        #   MK*/SPEC-*/NA-*/SRC-*；新增 12 个可选 STR_FIELD 字段（kind 槽位 / check 判定式 /
        #   applies 适用单元 / src 对应 SRC / result 结论 / observed 观测 / cls 类别 / origin 来源），
        #   required 仍为 {id,verbatim,anchor}。
        # Why: spec-scan 与 spec-brief 需在同一权威源中登记规范、待处置候选与不适用项；
        #   旧字段与 MK 前缀逐字节保留，SB* 与哨兵 none-justified 属存量兼容，不得因新前缀判定而拒写。
        # [2026-11-26 task-source-registry] 扩展：dimension(=spec_kind)、disposition(pending|must|na)、fallback_reason、tags（向后兼容宽松）
        known.update({k: STR_FIELD for k in ("verbatim", "anchor", "rule", "sha", "kind",
                                             "check", "applies", "src", "result", "observed",
                                             "cls", "origin", "dimension", "fallback_reason")})
        known["disposition"] = lambda v: v in ("pending", "must", "na") or v == ""  # allow empty for legacy
        known["tags"] = lambda v: isinstance(v, list) and all(isinstance(t, str) for t in v)
        required = {"id", "verbatim", "anchor"}
        _spec_id = str(entry.get("id") or "")
        if not _spec_id.startswith(("MK", "SPEC-", "NA-", "SRC-", "SB", "none-justified")):
            errs.append(f"{where}.id: 前缀必须是 MK*/SPEC-*/NA-*/SRC-*（存量 SB*/none-justified 兼容）")
        # [2026-11-26 task-source-registry] na 时 fallback_reason 必填
        disp = entry.get("disposition")
        if disp == "na":
            fr = entry.get("fallback_reason")
            if not isinstance(fr, str) or not fr.strip():
                errs.append(f"{where}.fallback_reason: disposition=na 时必须为非空字符串")
    elif section == "progress_baseline":
        known.update({k: STR_FIELD for k in ("item", "snapshot", "metric", "ban", "status")})
        required = {"id", "item", "snapshot"}
    elif section == "scope_limits":
        known.update({"category": STR_FIELD, "allow": STR_LIST_FIELD, "deny": STR_LIST_FIELD})
        required = {"id", "category"}
    elif section == "changes":
        known.update({k: STR_FIELD for k in ("object", "type", "absorb", "quote", "basis", "action")})
        required = {"id", "object", "type"}
    elif section == "knowledge":
        # [2026-11-22 task-jsonderive-deploy-20261122] What: 追加 consumed/landing 字段谓词; Why: findings 知识对齐表 4 列需经通用 add/set 写入，缺则被判未知字段。
        known.update({k: STR_FIELD for k in ("category", "name", "loc", "level", "confirmed",
                                             "consumed", "landing")})
        required = {"id", "category", "name"}
    elif section == "research_status":
        known.update({k: STR_FIELD for k in ("unit", "state", "keywords", "channels", "output", "net")})
        required = {"id", "unit", "state"}
    elif section == "evidence_faces":
        known.update({k: STR_FIELD for k in ("face", "target", "method", "anchor", "status")})
        required = {"id", "face", "target"}
    elif section == "tool_use":
        known.update({k: STR_FIELD for k in ("phase", "tools", "why")})
        required = {"id", "phase", "tools"}
    elif section == "s_units":
        # [2026-11-24 task-sp-driven-invocation H5] What: known 键增 escort_skills → STR_LIST_FIELD。
        # Why: 缺省时通用 add/set 写入 escort_skills 会被下方「未知字段」分支拒绝（审计 N-I-3），
        #      导致默认键虽存在却无法经权威写入接口落库。
        known.update({k: STR_FIELD for k in ("phase", "name", "executor", "files", "actions",
                                              "verify", "duration", "granularity", "parallel")})
        known["escort_skills"] = STR_LIST_FIELD
        # [2026-11-25 task-json-template P1] What: s_units 可选 status 纳入写入面。
        # Why: render 第 10 列状态改由本字段派生，若不登记则 set --field status 被当作未知字段拒绝。
        known["status"] = STR_FIELD
        required = {"id", "phase", "name"}
    elif section == "anti_regress":
        known.update({k: STR_FIELD for k in ("item", "method", "anchor", "result")})
        required = {"id", "item", "method"}
    elif section == "fmea":
        known.update({"phase": STR_FIELD, "mode": STR_FIELD,
                      "severity": INT_FIELD, "occurrence": INT_FIELD,
                      "detection": INT_FIELD, "rpn": INT_FIELD, "fallback": STR_FIELD})
        required = {"id", "phase", "mode"}
    elif section == "todo_sync":
        known.update({"trigger": STR_FIELD, "action": STR_FIELD})
        required = {"id", "trigger", "action"}
    elif section == "key_questions":
        known.update({"question": STR_FIELD, "answer": STR_FIELD})
        required = {"id", "question", "answer"}
    elif section == "phase_gates":
        known.update({"goal": STR_FIELD, "depends": STR_LIST_FIELD, "done_when": STR_FIELD,
                      "checks": STR_LIST_FIELD, "status": STR_FIELD})
        required = {"id", "goal", "done_when"}
    elif section == "knowledge_compliance":
        known.update({"item": STR_FIELD, "status": STR_FIELD})
        required = {"id", "item", "status"}
    elif section == "cross_checks":
        known.update({"item": STR_FIELD, "method": STR_FIELD, "result": STR_FIELD})
        required = {"id", "item", "method"}
    elif section == "template_checks":
        # [2026-11-25 task-json-template P1] What: 勾选条目 checked 严格 bool（字符串 "true" 拒收）。
        # Why: CLI --value true 经 coerce_value 已转 bool；若放字符串会让 render 把 "false" 判成真。
        known.update({"section": STR_FIELD, "block": STR_FIELD, "text": STR_FIELD,
                      "note": STR_FIELD, "tags": STR_LIST_FIELD,
                      "checked": lambda v: isinstance(v, bool)})
        required = {"id", "checked"}
    elif section == "output_examples":
        # [2026-11-25 task-output-example-contract] Rule 113 条目校验（与 schema definitions.output_example_item 等价）。
        # Why: 原行为本段不在手工字段表，通用 add 写出 example/template/vc_refs 被误判「未知字段」而拒绝。
        known.update({"deliverable": STR_FIELD, "format": STR_FIELD,
                      "example": STR_FIELD, "template": STR_FIELD,
                      # Rule 113.4：示例必须映射至少 1 个已存在 VC，空引用不算合规。
                      "vc_refs": lambda v: isinstance(v, list) and len(v) >= 1
                                 and all(isinstance(x, str) for x in v)})
        required = {"id", "deliverable", "format", "example", "template", "vc_refs"}

    for key in required:
        if key not in entry:
            errs.append(f"{where}: 缺字段 {key}")
    for key, value in entry.items():
        if key not in known:
            # [2026-11-23 task-planner-lean 修1] What: 未知字段报错附合法字段清单。
            # Why: 原行为只报"未知字段 X"，Agent 无从得知正确字段名，只能 6-7 次盲试。
            errs.append(f"{where}: 未知字段 {key}（合法字段: {', '.join(sorted(known))}）")
        elif not known[key](value):
            errs.append(f"{where}.{key}: 值非法（{value!r}）")


def validate_state(doc: Any) -> list[str]:
    """返回全部校验错误（空列表=通过）；手写规则与 schema 一一对应，jsonschema 仅作叠加。"""
    errs: list[str] = []
    if not isinstance(doc, dict):
        return ["$: 顶层必须是 object"]
    # [2026-11-22 task-jsonderive-deploy-20261122] What: 缺字段检查仍只用原 14 个 required 键。
    # Why: 原行为 TOP_LEVEL_KEYS 兼作 required，新增可选字段若并入会导致存量 JSON 校验失败。
    for key in REQUIRED_TOP_LEVEL_KEYS:
        if key not in doc:
            errs.append(f"$: 缺字段 {key}")
    for key in doc:
        if key not in TOP_LEVEL_KEYS:
            errs.append(f"$: 未知字段 {key}")

    simple: dict[str, Callable[[Any], bool]] = {
        "schema_version": lambda v: isinstance(v, int) and not isinstance(v, bool) and v == 1,
        "task_id": lambda v: isinstance(v, str) and v != "",
        # [2026-12-02 task-tpi-p0-fixes] l0-lite 是独立一等档位，不再被静默映射为 standard/mini。
        "plan_tier": lambda v: v in ("standard", "mini", "l0-lite"),
        "execution_lane": lambda v: v in ("L0", "L0-T", "L0-E", "L1", "L2"),
        "created_at": lambda v: _is_iso8601(v),
        "updated_at": lambda v: _is_iso8601(v),
        "tags": lambda v: isinstance(v, list) and all(isinstance(t, str) for t in v),
        # [2026-11-22 task-jsonderive-deploy-20261122] 新标量：原行为无此字段，按自由文本校验。
        "template_type": STR_FIELD,
        # [2026-11-25 task-json-template P1] JSON 模板路径=自由文本；template_body 降级 deprecated 但保留兼容。
        "template_ref": STR_FIELD,
        "template_body": STR_FIELD,
        "next_step": STR_FIELD,
    }
    for key, pred in simple.items():
        if key in doc and not pred(doc[key]):
            errs.append(f"$.{key}: 值非法（{doc[key]!r}）")

    # [2026-11-22 task-jsonderive-deploy-20261122] 顶层对象字段（resume_report/config/outcome 等）：
    # What: 校验 required 子字段存在、类型合法、未知键（config/batch/delegation_stats 例外）。
    # Why: set --field 可直接写整对象，必须在 commit 前用与 schema 一致的规则拦截坏数据。
    for field, (obj_required, obj_props, allow_extra) in OBJECT_FIELD_SPECS.items():
        if field not in doc:
            continue
        value = doc[field]
        if not isinstance(value, dict):
            errs.append(f"$.{field}: 必须是 object")
            continue
        for key in obj_required:
            if key not in value:
                errs.append(f"$.{field}: 缺字段 {key}")
        # 遍历规格表（谓词在键上），不是遍历 value.items()——后者会把字段值误当函数调用。
        for key, pred in obj_props.items():
            if key in value and not pred(value[key]):
                errs.append(f"$.{field}.{key}: 值非法（{value[key]!r}）")
        if not allow_extra:
            for key in value:
                if key not in obj_props:
                    errs.append(f"$.{field}: 未知字段 {key}")

    # [2026-11-25 task-json-template P1] template_doc 深校验只在此处做一次，写入/回读共用同一判定面。
    if "template_doc" in doc:
        _validate_template_doc(doc["template_doc"], "$.template_doc", errs)

    for section in ARRAY_SECTIONS:
        if section in doc:
            arr = doc[section]
            if not isinstance(arr, list):
                errs.append(f"$.{section}: 必须是 array")
                continue
            for i, entry in enumerate(arr):
                _validate_entry(section, entry, f"$.{section}[{i}]", errs)

    if _jsonschema is not None:
        try:
            schema = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))
            # [2026-12-02 task-tpi-p0-fixes] 运行时补齐 schema 的 plan_tier 枚举，允许 l0-lite 一等轻量档。
            # Why: 本任务约束只改 planctl.py；schema 文件若未同步会导致 jsonschema overlay 拒绝合法 l0-lite。
            #      仅做最小内存补丁，不改变其他字段校验语义；schema 文件仍应单独同步。
            try:
                _pt = schema.get("properties", {}).get("plan_tier", {}).get("enum")
                if isinstance(_pt, list) and "l0-lite" not in _pt:
                    _pt.append("l0-lite")
            except Exception:
                pass
            # [2026-12-03 task-gate-fix-20261203-a/A-4] What: 内存补齐 schema 的 outcome.verified
            #   （对象、允许额外键），使终验回执通过 jsonschema 叠加校验。
            # Why: 本次白名单只含 planctl.py，schema 文件未同步；若不在同一判定面补齐，
            #       手写校验放行的 verified 会被叠加层以 additionalProperties 拒绝，写操作回滚。
            #       仅改内存副本，不改变磁盘 schema 文件或其他字段语义。
            _defs = schema.get("definitions")
            _outcome_def = _defs.get("outcome") if isinstance(_defs, dict) else None
            _outcome_props = _outcome_def.get("properties") if isinstance(_outcome_def, dict) else None
            if isinstance(_outcome_props, dict) and "verified" not in _outcome_props:
                _outcome_props["verified"] = {"type": "object"}
            for err in _jsonschema.Draft7Validator(schema).iter_errors(doc):
                errs.append("jsonschema: " + err.message)
        except Exception as exc:  # schema 文件本身损坏必须暴露，不算通过
            errs.append(f"jsonschema: 无法加载模式文件（{exc}）")
    return errs


def require_valid(doc: dict[str, Any]) -> None:
    """校验失败即抛错（供 check 等只读命令复用同一判定面）。"""
    errs = validate_state(doc)
    if errs:
        raise PlanctlError("schema 校验失败: " + " | ".join(errs[:8]))


# ─────────────────────────────────────────────────────────────────────────────
# 条目定位 / 默认填充
# ─────────────────────────────────────────────────────────────────────────────

def _entry_matches(entry: dict[str, Any], section: str, ident: str) -> bool:
    """audits 无 id 字段：接受 round 数字串与 'R<round>' 两种引用形态；evidence_binding 以 path 定位。"""
    if section == "audits":
        rnd = entry.get("round")
        return ident in {str(rnd), f"R{rnd}"}
    # [2026-11-27 task-comet-trust-evidence-binding 修复] evidence_binding 无 id，path 作定位键。
    # [2026-11-27 Task2 终审修复] 这里保留 path-only 读侧身份（通用 find/update/remove 的 --id 接口兼容）；
    # add 侧去重已改为 (path, version) 复合键以支持「单当前 + 审计追加」，当前版本由门控按时间戳选出。
    if section == "evidence_binding":
        return str(entry.get("path", "")) == str(ident)
    return str(entry.get("id", "")) == str(ident)


def find_entry(doc: dict[str, Any], section: str, ident: str) -> tuple[int, dict[str, Any]] | None:
    """按 section/ident 定位条目，返回 (index, entry)；未命中返回 None。"""
    arr = doc.get(section)
    if not isinstance(arr, list):
        raise PlanctlError(f"未知或非法 section: {section}")
    for i, entry in enumerate(arr):
        if isinstance(entry, dict) and _entry_matches(entry, section, ident):
            return i, entry
    return None


def normalize_entry(section: str, payload: Any, ident: str | None = None) -> dict[str, Any]:
    """补齐条目默认字段并核对身份；身份缺失/与路径 id 不一致时显式报错。

    [2026-11-23 task-planner-lean 修1] What: 写库前做字段别名归一 + 自动补时间戳。
    Why: 原行为 Agent 用 research.question / decisions.source 等近义字段被"未知字段"硬拒且
         无提示，逼出 6-7 次 schema 盲试（sess_093593a1）。别名只在合法字段未出现时搬运，
         不覆盖显式正确值；id 仍强制（保留缺 id 报错契约），类型错误仍由 validate 原样拒。
    """
    if section not in ARRAY_SECTIONS:
        raise PlanctlError(f"未知 section: {section}（可用: {', '.join(ARRAY_SECTIONS)}）")
    if not isinstance(payload, dict):
        raise PlanctlError(f"{section}: --json 必须是 object")
    entry = copy.deepcopy(payload)
    # 别名归一必须在补默认之前：默认空串会让"合法字段未出现"判断失效。
    legal_keys = set(ENTRY_DEFAULTS[section]) | {"id"}
    for wrong, right in FIELD_ALIASES.get(section, {}).items():
        if wrong in entry and right not in entry and right in legal_keys:
            entry[right] = entry.pop(wrong)
    for key, value in ENTRY_DEFAULTS[section].items():
        entry.setdefault(key, copy.deepcopy(value))
    # 自动补时间戳：仅该字段确实缺省时补（不影响 attempt 等类型校验）。
    stamp_key = AUTO_STAMP.get(section)
    if stamp_key and not entry.get(stamp_key):
        entry[stamp_key] = now_iso()

    if section == "audits":
        if "round" not in entry:
            raise PlanctlError("audits: --json 缺 round")
    elif section == "evidence_binding":
        # [2026-11-27 task-comet-trust-evidence-binding 修复] What: 无 id 段以 path 为定位键；缺 path 显式报错，不注入 id。
        # Why: schema 无 id 且禁额外字段；沿用通用 id 分支会让 add/update 在未写库前必然失败。
        if not isinstance(entry.get("path"), str) or not entry["path"]:
            raise PlanctlError("evidence_binding: --json 需含非空 path（本段无 id，以 path 定位）")
    else:
        if not entry.get("id") and ident:
            entry["id"] = ident
        if not entry.get("id"):
            raise PlanctlError(f"{section}: 缺 id（--json 需含 id 或传 --id）")
        if ident and str(entry["id"]) != str(ident):
            raise PlanctlError(f"{section}: --json 的 id={entry['id']!r} 与 --id={ident!r} 不一致")
    return entry


def coerce_value(raw: str) -> Any:
    """CLI --value 默认字符串；能解析成 list/dict/int/bool/null 时按 JSON 类型落库。"""
    try:
        parsed = json.loads(raw)
    except (json.JSONDecodeError, TypeError):
        return raw
    if isinstance(parsed, str):
        return parsed if raw.strip().startswith('"') else raw  # 裸词保留原样（如 pass/APPROVED）
    return parsed


def emit(obj: Any) -> None:
    """统一 stdout JSON 输出（ensure_ascii=False 保留中文，机器可 json.load）。"""
    print(json.dumps(obj, ensure_ascii=False, indent=2))


# ─────────────────────────────────────────────────────────────────────────────
# 倒排标签索引
# ─────────────────────────────────────────────────────────────────────────────

def tag_index_path(plan_dir: Path) -> Path:
    """索引位于 plan-dir 的上一级：<plan-dir>/../.tags-index.json。"""
    return plan_dir.resolve().parent / TAGS_INDEX_NAME


def read_tag_index(plan_dir: Path) -> dict[str, list[str]]:
    """读倒排索引；文件不存在=空索引，存在但结构损坏=报错（ fail loud，不重建以免掩盖问题）。"""
    p = tag_index_path(plan_dir)
    if not p.exists():
        return {}
    try:
        idx = json.loads(p.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        raise PlanctlError(f"tags 索引非法 JSON: {p}: {exc}") from exc
    if not isinstance(idx, dict) or any(not isinstance(v, list) for v in idx.values()):
        raise PlanctlError(f"tags 索引结构非法（应为 {{tag: [ref,...]}}）: {p}")
    return idx


# ─────────────────────────────────────────────────────────────────────────────
# 子命令实现
# ─────────────────────────────────────────────────────────────────────────────

# [2026-11-25 task-json-template P1] JSON 原生模板加载：只读、fail-loud、不改模板源文件。
# What: template_ref 用仓库内相对路径（跨仓/仓外保留传入原路径）；template_doc 只取 meta+sections；
#       template_checks 由所有 checklist blocks 扁平化，id 重复即拒绝。
# Why: 勾选只能有一处权威源（JSON），MD 勾选是渲染派生；init 若静默跳过重复 id 会让后续 set/get
#       定位歧义，故此处显式报错而不是"最后一条覆盖"。
def _template_ref_for(path: str) -> str:
    """把模板路径转成相对仓库根的路径；不在仓库内则原样返回传入路径。"""
    p = Path(path)
    absolute = p if p.is_absolute() else Path.cwd() / p
    try:
        return str(absolute.resolve().relative_to(REPO_ROOT))
    except ValueError:
        return path


def _flatten_template_checks(sections: list[Any]) -> list[dict[str, Any]]:
    """从 template_doc.sections 的所有 checklist blocks 扁平化为 template_checks 条目。"""
    checks: list[dict[str, Any]] = []
    seen: set[str] = set()
    for section in sections:
        if not isinstance(section, dict):
            raise PlanctlError("模板 sections 条目必须是 object")
        sec_id = str(section.get("id", ""))
        blocks = section.get("blocks", [])
        if not isinstance(blocks, list):
            raise PlanctlError(f"模板 section {sec_id!r} 的 blocks 必须是 array")
        for block in blocks:
            if not isinstance(block, dict):
                raise PlanctlError(f"模板 section {sec_id!r} 的 block 必须是 object")
            if block.get("kind") != "checklist":
                continue
            block_id = str(block.get("id", ""))
            items = block.get("items", [])
            if not isinstance(items, list):
                raise PlanctlError(f"模板 checklist {sec_id}/{block_id} 的 items 必须是 array")
            for item in items:
                if not isinstance(item, dict) or not STR_FIELD(item.get("id")) or not item["id"]:
                    raise PlanctlError(f"模板 checklist {sec_id}/{block_id} 的 item 缺合法 id: {item!r}")
                cid = str(item["id"])
                if cid in seen:
                    raise PlanctlError(f"--template-json checklist id 重复: {cid}（section={sec_id}, block={block_id}）")
                seen.add(cid)
                checked = item.get("checked", False)
                if not isinstance(checked, bool):
                    raise PlanctlError(f"模板 checklist item {cid} 的 checked 必须是 bool（{checked!r}）")
                tags = item.get("tags", [])
                if not isinstance(tags, list) or not all(isinstance(t, str) for t in tags):
                    raise PlanctlError(f"模板 checklist item {cid} 的 tags 必须是字符串数组")
                checks.append({"id": cid, "section": sec_id, "block": block_id,
                               "text": str(item.get("text", "")), "checked": checked,
                               "note": str(item.get("note", "")), "tags": copy.deepcopy(tags)})
    return checks


def _load_template_json(path: str) -> tuple[dict[str, Any], list[dict[str, Any]]]:
    """读取 JSON 模板，返回 (template_doc 载荷, template_checks)；任何结构错误都抛 PlanctlError。"""
    p = Path(path)
    if not p.is_file():
        raise PlanctlError(f"--template-json 指向的文件不存在: {path}")
    try:
        tpl = json.loads(p.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise PlanctlError(f"--template-json 读取/解析失败: {path}: {exc}") from exc
    if not isinstance(tpl, dict):
        raise PlanctlError("--template-json 顶层必须是 object")
    version = tpl.get("schema_version", 1)
    if not isinstance(version, int) or isinstance(version, bool) or version != 1:
        raise PlanctlError(f"--template-json schema_version 必须为 1（实际 {version!r}）")
    meta = tpl.get("meta")
    sections = tpl.get("sections")
    if not isinstance(meta, dict) or not isinstance(sections, list):
        raise PlanctlError("--template-json 必须含 object meta 与 array sections")
    template_doc = {"schema_version": version, "meta": copy.deepcopy(meta),
                    "sections": copy.deepcopy(sections)}
    errs: list[str] = []
    _validate_template_doc(template_doc, "$.template_doc", errs)
    if errs:
        raise PlanctlError("--template-json 结构非法: " + " | ".join(errs[:8]))
    return template_doc, _flatten_template_checks(sections)


def cmd_init(args: argparse.Namespace) -> int:
    """从模板生成权威源；task_id/tier/lane 覆盖模板占位，时间戳填当前 UTC。"""
    plan = check_plan_dir(args.plan_dir)
    dest = state_path(plan)
    if dest.exists() and not getattr(args, "force", False):
        raise PlanctlError(f"plan-state.json 已存在，拒绝覆盖（先 backup 或加 --force）: {dest}")
    if not TEMPLATE_PATH.exists():
        raise PlanctlError(f"模板缺失: {TEMPLATE_PATH}")
    doc = json.loads(TEMPLATE_PATH.read_text(encoding="utf-8"))
    doc["task_id"] = args.task_id
    if args.tier:
        doc["plan_tier"] = args.tier
    if args.lane:
        doc["execution_lane"] = args.lane
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 一等档默认组合：lane=L0、template_type/ref 指向 l0-lite，除非显式指定 lane/template-json。
    if doc.get("plan_tier") == "l0-lite":
        if not args.lane:
            doc["execution_lane"] = "L0"
        if not str(doc.get("template_type") or "").strip() or str(doc.get("template_type")) in ("general", "standard"):
            doc["template_type"] = "l0-lite"
        if not str(doc.get("template_ref") or "").strip() or "l0-lite" not in str(doc.get("template_ref", "")):
            doc["template_ref"] = "templates/json/l0-lite.template.json"
    doc["created_at"] = now_iso()
    doc["updated_at"] = doc["created_at"]
    # [2026-11-25 task-json-template P1] JSON 原生模板：init 落 template_ref/template_doc/template_checks，
    #   render 从 JSON 派生领域段与勾选；不再写 template_body，避免勾选双源。
    # [2026-11-22 task-template-json-compat-20261122] 旧 --template-body-from 保留给存量流程（deprecated）。
    tj_from = getattr(args, "template_json", None)
    tb_from = getattr(args, "template_body_from", None)
    if tj_from and tb_from:
        raise PlanctlError("不得同时传 --template-json 与已废弃的 --template-body-from（避免勾选双源）")
    if tj_from:
        template_doc, checks = _load_template_json(tj_from)
        doc["template_ref"] = _template_ref_for(tj_from)
        doc["template_doc"] = template_doc
        doc["template_checks"] = checks
        # [2026-12-02 task-tpi-p0-fixes] template_type 是派生视图的模板身份锚；init --template-json
        #   若未显式提供 template_type，从 template_doc.meta.template_type 派生，显式值优先不覆盖。
        if not str(doc.get("template_type") or "").strip():
            _tpl_meta = template_doc.get("meta") if isinstance(template_doc, dict) else None
            _tpl_tt = _tpl_meta.get("template_type") if isinstance(_tpl_meta, dict) else None
            if isinstance(_tpl_tt, str) and _tpl_tt.strip():
                doc["template_type"] = _tpl_tt.strip()
    elif tb_from:
        _tb = Path(tb_from)
        if not _tb.is_file():
            raise PlanctlError(f"--template-body-from 指向的文件不存在: {tb_from}")
        # DEPRECATED（2026-11-25 P1）：仅供无 JSON 模板的旧流程，新计划请传 --template-json。
        doc["template_body"] = _tb.read_text(encoding="utf-8")
    # [2026-12-02 task-todo-plan-integration] 注入内置必选步骤（B1-B19+回顾），全模板全档位含 mini。
    _inject_builtin_steps(doc)
    commit_state(plan, doc, backup=False, touch=False)
    emit({"state": str(dest), "task_id": doc["task_id"], "plan_tier": doc["plan_tier"],
          "execution_lane": doc["execution_lane"]})
    return 0


def _project_fields(obj: Any, fields: list[str], *, context: str) -> Any:
    """按字段列表投影单个对象/标量。缺失字段返回 null（稳定输出，便于脚本消费）。"""
    if isinstance(obj, dict):
        return {f: obj.get(f) for f in fields}
    # 标量或 list：仅允许单字段投影，返回 {"value": ...} 会破坏预期；直接报错更诚实。
    if len(fields) == 1:
        return {fields[0]: obj}
    raise PlanctlError(f"{context} 不是对象，无法按多字段投影: {fields!r}")


def _emit_projected(out: Any, fields: list[str], fmt: str, *, context: str) -> None:
    """输出投影结果。默认 json 保持机器可读；lines/tsv 供快速 CLI 查询。"""
    # 规范化为行列表：数组段 -> 每条一行；单对象/标量 -> 单行。
    if isinstance(out, list):
        rows = [_project_fields(item, fields, context=context) for item in out]
    else:
        rows = [_project_fields(out, fields, context=context)]

    if fmt == "json":
        # 单对象查询（--id）保持单对象语义；数组段保持数组语义。
        if isinstance(out, list):
            emit(rows)
        else:
            emit(rows[0] if rows else {})
        return

    def cell(v: Any) -> str:
        if v is None:
            return ""
        if isinstance(v, (str, int, float, bool)):
            return str(v)
        return json.dumps(v, ensure_ascii=False, separators=(",", ":"))

    if fmt == "tsv":
        print("\t".join(fields))
        for row in rows:
            print("\t".join(cell(row.get(f)) for f in fields))
        return

    # lines: 单字段输出裸值（一行一值，用户最常用）；多字段输出 tab-joined 行。
    for row in rows:
        if len(fields) == 1:
            print(cell(row.get(fields[0])))
        else:
            print("\t".join(cell(row.get(f)) for f in fields))


def cmd_get(args: argparse.Namespace) -> int:
    """输出整份状态 / 某段 / 某条目 JSON，供脚本直接消费。"""
    doc = read_state(check_plan_dir(args.plan_dir))
    fields = [f.strip() for f in (getattr(args, "fields", "") or "").split(",") if f.strip()]
    fmt = getattr(args, "format", "json") or "json"
    if not args.section:
        out: Any = doc
        if fields:
            _emit_projected(out, fields, fmt, context="state")
            return 0
    elif args.section in ("tags", *ARRAY_SECTIONS):
        # [2026-11-25 task-json-template P4] What: 可选数组段（template_checks）缺省时输出 []，
        #   而非 KeyError traceback（cmd_get 数组分支先于 TOP_LEVEL_KEYS 分支命中）。
        # Why: P4 门控统一用 `get --section template_checks` 判定「有无结构化勾选」；存量计划
        #   无该段是合法状态（OPTIONAL_TOP_LEVEL_KEYS），必须给稳定空标记才能走 MD 回退，
        #   不得靠异常/2>/dev/null 掩盖。必填数组段（vcs 等）在合法 state 中恒存在，零行为变化。
        out = doc.get(args.section, [])
        if args.id:
            if args.section == "tags":
                out = next((t for t in out if t == args.id), None)
            else:
                hit = find_entry(doc, args.section, args.id)
                out = hit[1] if hit else None
            if out is None:
                raise PlanctlError(f"{args.section} 中未找到 id={args.id!r}")
        if fields:
            _emit_projected(out, fields, fmt, context=args.section)
            return 0
    elif args.section in TOP_LEVEL_KEYS:
        # [2026-11-22 task-jsonderive-deploy-20221122] What: 支持 get --section <顶层对象/标量字段>。
        # Why: 原行为只认 tags 与原 7 个数组；新语义段可缺省，必须区分「未设置」与空值。
        if args.id:
            raise PlanctlError(f"顶层字段 {args.section} 不支持 --id")
        if args.section not in doc:
            raise PlanctlError(f"{args.section} 未设置（该顶层字段可选）")
        out = doc[args.section]
        if fields:
            _emit_projected(out, fields, fmt, context=args.section)
            return 0
    else:
        raise PlanctlError(f"未知 section: {args.section}")
    if fmt != "json":
        # 无 --fields 的非 json 格式没有稳定语义：避免静默错形。保留 json 为默认。
        raise PlanctlError("--format lines/tsv 需配合 --fields 使用（避免对复杂对象输出不稳定文本）")
    emit(out)
    return 0


# ── 压缩恢复：核心状态获取能力收口到 planctl（唯一权威源读取者）────────────────
# [2026-11-25 task-planctl-recover] What: 新增 recover 子命令，压缩后由 hook 直接调用，
#   从 plan-state.json（权威源）读「代表当前任务最核心」的字段，产出注入恢复包。
# Why: 原方案把「恢复时能拿到什么」写死在 lib/plan-recovery.sh 的 jq 拼接里，hook/selftest
#   各自引用旁路，升级数据面要改多处；且原 recover 只读 goals、漏了 requirements[].text
#   （用户原话=任务目标权威源）。收口到 planctl 后：升级只改这一处，数据源唯一、无 jq 依赖。
# [2026-11-25 task-compact-recover-inline] What: 恢复包由「列路径叫模型自己 Read」改为「直接内联内容」：
#   ① skill_contract 内联技能正文（canonical SKILL.md 全文）；② 删除 core_files 字段；
#   ③ phase 增补进度全貌、新增 recent_actions（做过什么）；④ 限幅只作用于任务状态块。
# Why: 用户裁决——压缩后要的是「让模型直接知道」；只给路径依赖模型自觉去读，既浪费模型资源也不可靠。
#   依据项目自身设计：plan-state.json 是唯一权威源、4 个 MD 是 render 派生视图（禁手工 Edit），
#   故进度只从权威源读、不再列派生视图路径（同一内容给两遍=画蛇添足）；SKILL.md 是技能入口
#   （工作流+硬条款，非派生视图），压缩后被整体冲掉=技能体系崩塌，故全文内联且不受限幅；
#   references/config 由 SKILL.md 内指针按需加载，不预列（用户裁决：不要一次性铺开整个技能包）。
RECOVER_DEFAULT_FIELDS = (
    "skill_contract", "requirements", "goal", "phase", "recent_actions",
    "next_step", "decisions", "mustkeep", "git_baseline",
)
RECOVER_SKILL_BEGIN = "【技能正文·开始】"
RECOVER_SKILL_END = "【技能正文·结束】"   # 未见此标记=技能正文被平台截断，消费端须 Read 补全
RECOVER_ACTION_TAIL = 8     # 「做过什么」取最近 N 条动作（更早的属已翻篇阶段，按需查 progress 视图）
RECOVER_ACTION_CHARS = 200  # 单条动作注入限幅；超出截断并标 …（只限幅不改写，不编造）


def _recover_flat(value: Any, fallback: str = "-") -> str:
    """把 plan-state 字段扁平化为单行文本；空值/缺失写 fallback，不编造。"""
    if value is None:
        return fallback
    if isinstance(value, str):
        return value if value else fallback
    if isinstance(value, list):
        parts: list[str] = []
        for item in value:
            if isinstance(item, dict):
                parts.append(str(item.get("text") or item.get("goal") or item.get("name")
                                  or item.get("decision") or item.get("id") or ""))
            else:
                parts.append(str(item))
        joined = " / ".join(p for p in parts if p)
        return joined if joined else fallback
    if isinstance(value, dict):
        for key in ("text", "goal", "decision", "name", "id"):
            if value.get(key):
                return str(value[key])
        return fallback
    return str(value)


def _recover_skill_text() -> tuple[Path, str]:
    """读取技能正文 SKILL.md 全文，返回 (实际读取的路径, 全文)；读不到返回 (路径, "")。

    Why 要做 canonical 解析：部署位（~/.zcode/skills/task-planner 等）的 SKILL.md 是宿主薄壳
    （只有 hook frontmatter + 指向 canonical 的资源路径表，见 lib/install-stub.sh 的
    generate_stub_skill_md），技能正文在 canonical 源仓；薄壳正文含
    「Canonical source: `${TASK_PLANNER_ROOT:-<绝对路径>}`」行，据此取到正文。
    环境变量 TASK_PLANNER_ROOT 与薄壳同语义，优先级最高；都取不到则用脚本自身上级目录的
    SKILL.md（源仓内运行时它本身就是完整版）。
    """
    skill_md = SKILL_DIR / "SKILL.md"
    try:
        own = skill_md.read_text(encoding="utf-8")
    except OSError:
        own = ""
    candidates: list[Path] = []
    env_root = os.environ.get("TASK_PLANNER_ROOT")
    if env_root:
        candidates.append(Path(env_root) / "SKILL.md")
    m = re.search(r"Canonical source:\s*`\$\{TASK_PLANNER_ROOT:-([^}]+)\}`", own)
    if m:
        candidates.append(Path(m.group(1)) / "SKILL.md")
    for cand in candidates:
        try:
            text = cand.read_text(encoding="utf-8")
        except OSError:
            continue
        if text:
            return cand, text
    return skill_md, own


def _recover_phase_lines(phases: Any) -> list[str]:
    """Phase 进度全貌（一行）+ 当前 Phase 名。✓=complete ▶=in_progress ○=pending（schema 枚举三态）。"""
    marks = {"complete": "✓", "in_progress": "▶", "pending": "○"}
    overview: list[str] = []
    cur = "-"
    found_cur = False
    if isinstance(phases, list):
        for p in phases:
            if not isinstance(p, dict):
                continue
            pid = str(p.get("id") or "-")
            status = str(p.get("status") or "-")
            overview.append(f"{pid}{marks.get(status, '?')}")
            if status == "in_progress" and not found_cur:
                cur = str(p.get("name") or p.get("phase") or p.get("id") or p.get("title") or "-")
                found_cur = True
    return [f"Phase 进度: {' '.join(overview) if overview else '-'}（✓完成 ▶进行中 ○待办）",
            f"Current Phase: {cur}"]


def _recover_action_lines(actions: Any) -> list[str]:
    """最近动作（做过什么）：按 at 时间升序取尾部 RECOVER_ACTION_TAIL 条；无 at 的排最前。"""
    if not isinstance(actions, list) or not actions:
        return ["最近动作: -"]

    def _at(item: dict[str, Any]) -> str:
        return str(item.get("at") or "")

    items = [a for a in actions if isinstance(a, dict)]
    items.sort(key=_at)
    out = [f"最近动作（做过什么，最近 {RECOVER_ACTION_TAIL} 条）:"]
    for a in items[-RECOVER_ACTION_TAIL:]:
        text = _recover_flat(a.get("text"), "")
        if len(text) > RECOVER_ACTION_CHARS:
            text = text[:RECOVER_ACTION_CHARS] + "…"
        out.append(f"[{a.get('id') or '-'} {_at(a) or '-'}] {text or '-'}")
    return out


def _recover_git_baseline_lines(plan_dir: Path) -> list[str]:
    """Git 基线行：读 .git-baseline.json sidecar（缺失/不可读写指引，不编造）。"""
    sidecar = plan_dir / ".git-baseline.json"
    script_dir = SCRIPT_DIR
    if not sidecar.is_file():
        return [f"Git基线: 缺失 → 先执行 B9（任务开始前备份，未做不得写受管文件）: bash {script_dir}/git-baseline.sh snapshot {plan_dir}"]
    try:
        g = json.loads(sidecar.read_text(encoding="utf-8"))
        sha = str(g.get("baseline_sha") or "-")[:8]
        cps = g.get("checkpoints")
        cps_n = len(cps) if isinstance(cps, list) else 0
        last = g.get("last_diff") if isinstance(g.get("last_diff"), dict) else {}

        def _n(v: Any) -> str:
            return str(v) if isinstance(v, (int, str)) and v != "" else "0"

        return [
            f"Git基线: {sha} 检查点={cps_n} 未处置={_n(last.get('unresolved'))} "
            f"必保丢失={_n(last.get('mustkeep_lost'))}（最近分析 {last.get('at') or '-'}；"
            f"续做前先跑 B11: bash {script_dir}/git-baseline.sh diff {plan_dir}）"
        ]
    except (OSError, ValueError, TypeError):
        return [f"Git基线: 证据文件不可读 → 重跑 bash {script_dir}/git-baseline.sh status {plan_dir}"]


def cmd_recover(args: argparse.Namespace) -> int:
    """压缩恢复包：任务核心状态（权威源）+ 技能正文全文 → 直接注入，并全文落盘 .compact-recovery.md。

    --fields 逗号分隔指定要注入的字段（默认 RECOVER_DEFAULT_FIELDS）；字段缺失一律写 `-`，不编造。
    --max-lines 只限「任务状态」块（默认 150）；技能正文不参与限幅（规则残缺比多占上下文更糟）。
    输出顺序：恢复纪律 → 任务状态（固定核心行在前、长列表在后可截断）→ 技能正文。
    落盘文件只存任务状态全文（供截断后追读）；技能正文磁盘上本就是 SKILL.md，不重复落盘。
    """
    plan_dir = check_plan_dir(args.plan_dir)
    task_id = plan_dir.name
    fields_raw = getattr(args, "fields", None) or ",".join(RECOVER_DEFAULT_FIELDS)
    fields = [f.strip() for f in fields_raw.split(",") if f.strip()]
    max_lines_raw = getattr(args, "max_lines", 150)
    max_lines = max_lines_raw if isinstance(max_lines_raw, int) and max_lines_raw >= 2 else 150

    doc = read_state(plan_dir)
    # [2026-12-03 task-stop-causes-20261203] 恢复包里的下一步必须是最新派生值：
    # 压缩/恢复后模型先看到的就是这一行，不能是过期散文。
    _derived_next = derive_next_step(doc, plan_dir)

    # ① 恢复纪律（固定头，不参与限幅）。保留旧版首行 [compact-recovery] 标记（hook/selftest 断言锚）。
    head = [
        f"[compact-recovery] 上下文恢复包（检测到在途计划 {task_id}；数据来自 planctl 读权威源 plan-state.json，非会话记忆。摘要可能丢细节，以下列字段为准）",
        "⚠️ 恢复纪律（先于任何其它工具调用）: ①压缩摘要不可信，任务目标/进度以下方「任务状态」为准，读完前不得推进任务、不得删改任何既有设定/事实；"
        "②下方已内联技能正文全文，无需再 Read SKILL.md，按其工作流与硬条款继续执行，references/配置按其中指针按需加载；"
        f"③若未见「{RECOVER_SKILL_END}」标记=技能正文被平台截断，须 Read 补全后再执行。",
    ]

    # ② 任务状态·固定核心行（短，任何限幅下都保全）
    core: list[str] = []
    if "goal" in fields:
        core.append(f"Goal: {_recover_flat(doc.get('goal', doc.get('goals')))}")
    if "phase" in fields:
        core.extend(_recover_phase_lines(doc.get("phases")))
    if "next_step" in fields:
        core.append(f"Next Step: {_derived_next}")
    if "git_baseline" in fields:
        core.extend(_recover_git_baseline_lines(plan_dir))

    # ③ 任务状态·长列表（超限幅时从尾部截断；按「丢了最致命」排序：用户原话 > 必保 > 裁决 > 动作）
    longs: list[str] = []
    if "requirements" in fields:
        reqs = doc.get("requirements") or []
        longs.append("Requirements（用户原话/任务目标，逐字）:")
        if isinstance(reqs, list) and reqs:
            for r in reqs[:100]:
                if isinstance(r, dict):
                    longs.append(f"[{r.get('id') or '-'}] {_recover_flat(r.get('text'))}")
                else:
                    longs.append(_recover_flat(r))
        else:
            longs.append("-")
    if "mustkeep" in fields:
        sb = doc.get("spec_baseline") or []
        longs.append("必保清单:")
        mk_count = 0
        if isinstance(sb, list):
            for item in sb:
                if not isinstance(item, dict):
                    continue
                mid = str(item.get("id") or "")
                if not mid.startswith("MK"):
                    continue
                verbatim = _recover_flat(item.get("verbatim"))
                rule = str(item.get("rule") or "")
                target = rule.split("target=", 1)[1].split("|", 1)[0] if "target=" in rule else "?"
                anchor = _recover_flat(item.get("anchor"))
                longs.append(f"{mid} | {verbatim} | target={target} | 真源={anchor}")
                mk_count += 1
        if mk_count == 0:
            longs.append("必保清单=缺失（存量计划，非阻断提示）")
    if "decisions" in fields:
        decs = doc.get("decisions", doc.get("decisions_made")) or []
        longs.append("Decisions（全部，一行一条）:")
        if isinstance(decs, list) and decs:
            for d in decs[:100]:
                longs.append(_recover_flat(d))
        elif isinstance(decs, dict) or isinstance(decs, str):
            longs.append(_recover_flat(decs))
        else:
            longs.append("-")
    if "recent_actions" in fields:
        longs.extend(_recover_action_lines(doc.get("actions")))

    # ④ 限幅：只作用于任务状态块（core 必保全，longs 让位），-1 给截断提示行留位
    state = core + longs
    if len(head) + len(state) > max_lines:
        keep = max(max_lines - len(head) - len(core) - 1, 0)
        state = core + longs[:keep]
        state.append(f"…任务状态已截断（上限 {max_lines} 行）；完整内容见 {plan_dir}/.compact-recovery.md")

    lines = head + state

    # ⑤ 技能正文全文内联（不参与限幅）
    if "skill_contract" in fields:
        skill_path, skill_text = _recover_skill_text()
        body = skill_text.rstrip("\n")
        if body:
            lines.append(f"{RECOVER_SKILL_BEGIN} {skill_path}（技能入口全文 {len(body.splitlines())} 行，已内联，无需再 Read）")
            lines.extend(body.splitlines())
            lines.append(RECOVER_SKILL_END)
        else:
            lines.append(f"{RECOVER_SKILL_BEGIN} 技能正文不可读（{skill_path}）→ 须手动 Read 该文件 {RECOVER_SKILL_END}")

    # 全文落盘供截断后追读（只落任务状态；技能正文磁盘上本就是 SKILL.md，不重复落盘）；
    # 写入失败 fail-open，不影响注入
    try:
        (plan_dir / ".compact-recovery.md").write_text("\n".join(head + core + longs) + "\n", encoding="utf-8")
    except OSError:
        pass

    print("\n".join(lines))
    return 0


def cmd_recover_skill(args: argparse.Namespace) -> int:
    """无在途计划也要无条件续命的技能契约注入包：只出恢复纪律 + 技能正文全文。

    2026-11-24 压缩恢复实测缺陷根治：原 recover 必须带 --plan-dir 且 hook 只在 inflight
    命中时才调用，导致无 side 指针（首次会话/测试会话）或空壳计划（指针存在但无
    task_plan.md）时技能正文完全不注入——压缩把 SKILL.md 语义冲掉后技能体系即崩。
    用户核心诉求=「每次压缩后必须重新注入当前技能」。本命令与 cmd_recover 共享
    _recover_skill_text()（单一读取口径），但不读权威源、不需要计划目录、不落盘，
    只负责技能正文这一无条件部分；任务核心状态仍由 cmd_recover 在有在途计划时附加。
    fail-closed 边界：技能正文不可读时注入明确指引（不静默出空包伪装成功）。
    """
    head = [
        "[compact-recovery] 上下文恢复包（未检测到在途计划：仅无条件注入技能契约；数据来自技能入口 SKILL.md，非会话记忆）",
        "⚠️ 恢复纪律（先于任何其它工具调用）: ①压缩摘要不可信，任务目标/进度以下方技能契约与会话内既有事实为准，"
        "读完前不得删改任何既有设定/事实；②下方已内联技能正文全文，无需再 Read SKILL.md，"
        "按其工作流与硬条款继续执行，references/配置按其中指针按需加载；"
        f"③若未见「{RECOVER_SKILL_END}」标记=技能正文被平台截断，须 Read 补全后再执行。",
    ]
    skill_path, skill_text = _recover_skill_text()
    body = skill_text.rstrip("\n")
    if body:
        head.append(f"{RECOVER_SKILL_BEGIN} {skill_path}（技能入口全文 {len(body.splitlines())} 行，已内联，无需再 Read）")
        head.extend(body.splitlines())
        head.append(RECOVER_SKILL_END)
    else:
        head.append(f"{RECOVER_SKILL_BEGIN} 技能正文不可读（{skill_path}）→ 须手动 Read 该文件 {RECOVER_SKILL_END}")
    print("\n".join(head))
    return 0


def cmd_status(args: argparse.Namespace) -> int:
    """输出 Phase/VC/审计状态摘要 JSON（机器可读，非人读表格）。"""
    doc = read_state(check_plan_dir(args.plan_dir))
    phases = doc["phases"]
    vcs = doc["vcs"]

    def tally(items: list[dict[str, Any]], field: str) -> dict[str, int]:
        counts: dict[str, int] = {}
        for item in items:
            key = str(item.get(field, "unknown"))
            counts[key] = counts.get(key, 0) + 1
        return counts

    audits = doc["audits"]
    last_audit = max(audits, key=lambda a: a.get("round", 0)) if audits else None
    # [2026-11-21] no_progress_streak 供外部观测无进展止损命中态（与 check audit 同一判定面）。
    # [2026-11-23 task-planner-lean 修3] 返回值扩为三元组（新增触发 token），观测态只需bool。
    no_progress, _, _ = audit_no_progress(audits)
    emit({
        "task_id": doc["task_id"],
        "plan_tier": doc["plan_tier"],
        "execution_lane": doc["execution_lane"],
        "created_at": doc["created_at"],
        "updated_at": doc["updated_at"],
        "phase_counts": tally(phases, "status"),
        "vc_counts": tally(vcs, "status"),
        "phases": [{"id": p.get("id"), "status": p.get("status")} for p in phases],
        "vcs": [{"id": v.get("id"), "status": v.get("status")} for v in vcs],
        "last_audit": last_audit,
        "no_progress_streak": no_progress,
        "tag_count": len(doc["tags"]),
    })
    return 0


def cmd_validate(args: argparse.Namespace) -> int:
    """schema 校验；rc 0 通过 / 1 失败（错误逐条打印到 stderr）。"""
    doc = read_state(check_plan_dir(args.plan_dir))
    errs = validate_state(doc)
    if errs:
        for err in errs:
            print(f"VALIDATE FAIL {err}", file=sys.stderr)
        return 1
    print("VALIDATE PASS")
    return 0


def cmd_schema(args: argparse.Namespace) -> int:
    """输出 plan-state 各 section 合法字段表（JSON）。"""
    # [2026-11-28 task-skill-fix-defs-20261128] What: 新增 schema 子命令，从 ENTRY_DEFAULTS 深拷贝派生 section->fields；Why: 审计 DEF planctl 上手性，提供机器可读字段表，避免盲试字段名；原行为=无 schema 子命令。
    import copy
    defaults = copy.deepcopy(ENTRY_DEFAULTS)
    sections: dict[str, list[str]] = {}
    for name in ARRAY_SECTIONS:
        fields = list(defaults.get(name, {}).keys())
        # identity field: audits use round, evidence_binding uses path identity, others use id
        if name == "audits":
            if "round" not in fields:
                fields.insert(0, "round")
        elif name == "evidence_binding":
            pass  # schema has no id
        else:
            if "id" not in fields:
                fields.insert(0, "id")
        sections[name] = fields
    section_filter = getattr(args, "section", None)
    if section_filter:
        if section_filter not in sections:
            raise PlanctlError(f"未知 section: {section_filter}（可用: {', '.join(ARRAY_SECTIONS)}）")
        sections = {section_filter: sections[section_filter]}
    emit({"sections": sections})
    return 0


def cmd_set(args: argparse.Namespace) -> int:
    """修改条目字段（--section/--id）或顶层字段（仅 --field/--value）；值经 coerce_value 提升类型。

    [2026-11-22 task-jsonderive-deploy-20261122] What: 新增无 --section 的顶层写入分支。
    Why: 原行为 --section/--id 均 required，只能改数组条目；新语义段中 template_type/next_step/
         outcome/config 等是顶层对象或标量，必须可写才能替代直接 Edit MD。
         coerce_value 对 '{"a":1}' 返回 dict、对 '裸词' 返回 str，已兼容对象/字符串，无需改造。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    value = coerce_value(args.value)
    # [2026-12-03 task-gate-fix-20261203-a/A-2] What: 兼容写 phases 整数组的两种入口形态——
    #   ①顶层 --field phases --value '[…]'（当前 CLI）；②--section phases + --json/--item（包装层
    #   直接构造 Namespace 的形态，CLI 目前不暴露）。Why: 两种形态都绕过 add/update，必须同样
    #   过调研门，否则「换一条写路径即可跳过检查」。
    _phases_payload: Any = None
    if args.section == "phases":
        for _key in ("json", "item"):
            _raw = getattr(args, _key, None)
            if _raw is None:
                continue
            try:
                _candidate = json.loads(_raw) if isinstance(_raw, str) else _raw
            except (json.JSONDecodeError, TypeError):
                continue
            if isinstance(_candidate, list):
                _phases_payload = _candidate
                break
    if not args.section:
        if args.id is not None:
            raise PlanctlError("写顶层字段时不得传 --id（要改条目请补 --section）")
        if args.field not in TOP_LEVEL_KEYS:
            raise PlanctlError(f"未知顶层字段: {args.field}")
        doc[args.field] = value
        if args.field == "phases":
            # 门须看到写入后的整个 phases 数组（名称参与工程面关键词判定）。
            _rc = _research_footing_gate(plan, doc, "set --field phases")
            if _rc != 0:
                return _rc
        # [2026-12-03 task-gate-fix-20261203-a/A-4] What: 写顶层 outcome 且 result=COMPLETE 时，
        #   先跑收尾检查；放行则在同一次写入里填 verified 回执，失败则 rc=3 不写入。
        # Why: 完成态是状态机的终点，绕过它的任何写入都会让下游把"未终验"误读为"已完成"。
        #   getattr 兼容包装层直接构造 Namespace（无 force_unverified 属性）的旧调用。
        if args.field == "outcome" and isinstance(value, dict) and \
                str(value.get("result") or "").strip().upper() == "COMPLETE":
            _rc = _completion_gate(plan, value, force=bool(getattr(args, "force_unverified", False)))
            if _rc != 0:
                return _rc
        commit_state(plan, doc)
        emit({"field": args.field, "value": value, "scope": "top_level"})
        return 0
    if args.id is None:
        raise PlanctlError("写条目字段必须同时传 --id")
    if _phases_payload is not None:
        _gate_doc = copy.deepcopy(doc)
        _gate_doc["phases"] = _phases_payload
        _rc = _research_footing_gate(plan, _gate_doc, "set --section phases --json/--item")
        if _rc != 0:
            return _rc
    hit = find_entry(doc, args.section, args.id)
    if hit is None:
        raise PlanctlError(f"{args.section} 中未找到 id={args.id!r}")
    # [critic I-1] phases 完成必须经 phase-done（含 locked-stamp 门）；禁 set 直改绕过。
    if args.section == "phases" and args.field == "status" and str(value) == "complete" \
            and str(hit[1].get("status", "")) != "complete":
        raise PlanctlError("phases[].status=complete 必须经 phase-done（Rule 122.3 阶段闸），禁 set 直改")
    hit[1][args.field] = value
    commit_state(plan, doc)
    emit({"section": args.section, "id": args.id, "field": args.field,
          "value": hit[1][args.field]})
    return 0


def cmd_add(args: argparse.Namespace) -> int:
    """新增条目；id/round 重复即拒绝（避免同名条目让下游定位产生歧义）。"""
    plan = check_plan_dir(args.plan_dir)
    try:
        payload = json.loads(args.json)
    except json.JSONDecodeError as exc:
        raise PlanctlError(f"--json 非法 JSON: {exc}") from exc
    doc = read_state(plan)
    entry = normalize_entry(args.section, payload)
    # [2026-11-22 task-jsonderive-deploy-20261122] What: 可选 section 首次写入时懒初始化为 []。
    # Why: 原行为 7 个数组由 init 模板保证存在；新段缺省于存量 JSON，直接 find/append 会误报
    #       「未知或非法 section」，使通用 add 对存量计划不可用。
    doc.setdefault(args.section, [])
    # [N6/Rule 122.3] phases 状态完成必须经 phase-done（含 locked-stamp 门）；add 直写 complete 绕过闸门。
    if args.section == "phases" and str(entry.get("status", "")) == "complete":
        raise PlanctlError("phases[].status=complete 必须经 phase-done（Rule 122.3 阶段闸），禁 add 直写 complete")
    # [2026-11-27 task-comet-trust-evidence-binding 修复] 身份按段选择：audits=round、evidence_binding=path（schema 无 id）、其余=id。
    # [2026-11-27 Task2 终审修复] What: evidence_binding 采用「单当前 + 审计追加」语义：同 path 可追加
    # 不同 version 的新条目（append 绝不覆盖旧条目），旧 hash 仅供审计，当前版本由 check-evidence-binding.sh
    # 按 recorded_at/version 选出；重复判定因此改为 (path, version) 复合身份。
    # Why: 原 path-only 唯一性使同产物的 v2 绑定无法落盘（第二条被拒），而门控侧已按当前版本判定，
    # 二者口径不一致。选型理由：不改 _entry_matches/find_entry 的 path-only 身份，是为了保持通用
    # find/update/remove 的 --id 接口向后兼容（它们仍可按 path 定位）；复合键只用在 add 的去重上。
    hit = None
    if args.section == "evidence_binding":
        ident = str(entry.get("path", ""))
        version = str(entry.get("version", ""))
        for x in doc[args.section]:
            if isinstance(x, dict) and str(x.get("path", "")) == ident and str(x.get("version", "")) == version:
                hit = x
                break
    elif args.section == "audits":
        ident = str(entry.get("round"))
        hit = find_entry(doc, args.section, ident)
    else:
        ident = str(entry["id"])
        hit = find_entry(doc, args.section, ident)
    if hit is not None:
        # [2026-11-28 task-skill-fix-defs-20261128] What: args.id -> getattr(args,"id",None)/entry.get("id")；Why: add 子命令无 --id 属性，f-string 访问 args.id 在重复 id 报错路径触发 AttributeError（审计 DEF）；原行为=重复 id 本应报 PlanctlError「已存在」，实为 AttributeError。
        dup_id = getattr(args, "id", None) or entry.get("id") or entry.get("path")
        raise PlanctlError(f"{args.section} 条目已存在: {dup_id}")
    doc[args.section].append(entry)
    if args.section == "phases":
        # [2026-12-03 task-gate-fix-20261203-a/A-2] 写入前调研门：doc 已含待写条目，
        # 门按「写入后的 phases 文本」判工程面与来源充分性；rc=3 时本函数直接返回，不落盘。
        _rc = _research_footing_gate(plan, doc, "add --section phases")
        if _rc != 0:
            return _rc
    commit_state(plan, doc)
    result: dict[str, Any] = {"section": args.section, "added": entry}
    # [2026-11-24 task-perf-default-mini 包3] What: audits 写入落盘后重读权威源跑 audit_cap，
    #   命中则把强制指令块随本次 add 的 stdout JSON 回显（不阻断写入）。
    # Why: 第 2 轮 REJECTED 本身必须能落盘（否则审计证据丢失）；刹车对象是之后的第 3 轮派发。
    #   文案放进 emit 的 JSON 字段而非另打裸文本，保住「planctl stdout 可 json.load」既有契约，
    #   PreToolUse Agent 分支用同一 token/口径做硬拦截。
    if args.section == "audits":
        cap_hit, cap_token = audit_cap(read_state(plan).get("audits", []))
        if cap_hit:
            result["audit_cap"] = AUDIT_CAP_MESSAGE
            result["audit_cap_token"] = cap_token
    emit(result)
    return 0


def cmd_update(args: argparse.Namespace) -> int:
    """整条目替换（保留位置），不是字段合并；身份必须与 --id 一致。"""
    plan = check_plan_dir(args.plan_dir)
    try:
        payload = json.loads(args.json)
    except json.JSONDecodeError as exc:
        raise PlanctlError(f"--json 非法 JSON: {exc}") from exc
    doc = read_state(plan)
    hit = find_entry(doc, args.section, args.id)
    if hit is None:
        raise PlanctlError(f"{args.section} 中未找到 id={args.id!r}")
    entry = normalize_entry(args.section, payload, ident=args.id)
    # [critic I-1] 整条替换同样可把 phases.status 置 complete；与 set 同口径拦截。
    if args.section == "phases" and str(entry.get("status", "")) == "complete" \
            and str(hit[1].get("status", "")) != "complete":
        raise PlanctlError("phases[].status=complete 必须经 phase-done（Rule 122.3 阶段闸），禁 update 直改")
    doc[args.section][hit[0]] = entry
    if args.section == "phases":
        # [2026-12-03 task-gate-fix-20261203-a/A-2] 与 add 同口径：整条目替换后、落盘前过 F1；
        # doc 已是替换后状态（改名可能改变关键词判定），rc=3 则放弃本次替换。
        _rc = _research_footing_gate(plan, doc, "update --section phases")
        if _rc != 0:
            return _rc
    commit_state(plan, doc)
    emit({"section": args.section, "id": args.id, "updated": entry})
    return 0


def cmd_delete(args: argparse.Namespace) -> int:
    """删除条目；未命中即报错，不做静默 no-op。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    hit = find_entry(doc, args.section, args.id)
    if hit is None:
        raise PlanctlError(f"{args.section} 中未找到 id={args.id!r}")
    doc[args.section].pop(hit[0])
    commit_state(plan, doc)
    emit({"section": args.section, "id": args.id, "deleted": True})
    return 0


def _blocking_unconfirmed_ids(doc: dict[str, Any]) -> list[str]:
    """返回 decisions 中 blocking:true 且未 confirmed:true 的条目 id（用户门未决账本）。

    What: 只读权威源 decisions；两种缺省语义不同：blocking 缺省 = 非 blocking 项（存量条目兼容）；
          confirmed 缺省 = 已 blocking 但未确认 = 未决（可选布尔缺省 false，不得静默放行）。
          结构异常（decisions 非 array / 行非 object / blocking、confirmed 非 bool）显式报
          PlanctlError（planctl 错误模型 rc=1），与 check-complete.sh 的 rc2 fail-closed 同向，
          不再把损坏的权威源静默当作「无未决项」。
    Why: 终验/phase-done 不得把等待用户裁决的决定当已完成；与 check-complete.sh 的用户门同语义，
         但在此处给状态流转子命令 rc=3 的硬拒锁（区别于普通用户错误 rc=1）。
    """
    rows = doc.get("decisions", [])
    if not isinstance(rows, list):
        raise PlanctlError(f"decisions 必须是 array（实际 {type(rows).__name__}）")
    pending: list[str] = []
    for row in rows:
        if not isinstance(row, dict):
            raise PlanctlError(f"decisions[] 元素必须是 object（实际 {type(row).__name__}）")
        for key in ("blocking", "confirmed"):
            if key in row and not isinstance(row[key], bool):
                raise PlanctlError(f"decisions[].{key} 必须是 boolean（实际 {row[key]!r}）")
        if row.get("blocking") is True and row.get("confirmed") is not True:
            pending.append(str(row.get("id") or ""))
    return pending


def _git_commit_gate_scope_files(doc: dict) -> list:
    """[2026-12-01 task-git-version-control] 解析 scope_files：支持数组或逗号/空格分隔字符串。"""
    raw = (doc.get("config") or {}).get("scope_files")
    if raw is None:
        return []
    items = []
    if isinstance(raw, list):
        for x in raw:
            if isinstance(x, str):
                items.append(x)
    elif isinstance(raw, str):
        # 逗号/空白分隔
        for part in re.split(r"[,\s]+", raw):
            part = part.strip()
            if part:
                items.append(part)
    return items


def _git_commit_gate_check(plan: Path, doc: dict, phase_id: str) -> int:
    """[2026-12-01 task-git-version-control] phase-done 真实提交门。

    What: phase-done 前检查 scope 内是否有未提交改动；enforce 阻断，warn 放行。
    Why: 用户反馈改完不提交/git log 不可见/无法回滚；门控把“先真实提交”变成强制动作。
    Returns: 0=通过/跳过, 1=阻断。
    """
    # 档位：env TASK_PLANNER_GIT_COMMIT_GATE（enforce/warn/off，默认 enforce）。
    # [2026-12-01 CR P2 修正] 不再新增 config.json 键（该文件有 5 处 selftest 固化
    # 「零新 config 键」断言；新增属性会把 55 键断言全部打红），档位只走 env。
    mode = os.environ.get("TASK_PLANNER_GIT_COMMIT_GATE", "").strip().lower()
    if mode not in ("enforce", "warn", "off"):
        mode = "enforce"
    if mode == "off":
        return 0

    # 解析仓库根：worktree_path（目录）优先，否则 git toplevel from plan-dir
    repo = None
    wt = (doc.get("config") or {}).get("worktree_path")
    if isinstance(wt, str) and wt.strip():
        wt_path = Path(wt.strip())
        if wt_path.is_dir():
            try:
                r = subprocess.run(
                    ["git", "-C", str(wt_path), "rev-parse", "--show-toplevel"],
                    stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
                )
                if r.returncode == 0 and r.stdout.strip():
                    repo = Path(r.stdout.strip())
            except Exception as e:
                # [2026-12-01 CR P2] 不静默吞错：降级必须说明原因（宪法 §五 错误必须曝光）
                print(f"planctl: [git-commit-gate] WARN: worktree_path 探测失败: {e}", file=sys.stderr)
                repo = None
    if repo is None:
        try:
            r = subprocess.run(
                ["git", "-C", str(plan), "rev-parse", "--show-toplevel"],
                stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
            )
            if r.returncode == 0 and r.stdout.strip():
                repo = Path(r.stdout.strip())
        except Exception as e:
            print(f"planctl: [git-commit-gate] WARN: git toplevel 探测失败: {e}", file=sys.stderr)
            repo = None
    if repo is None:
        print("planctl: [git-commit-gate] SKIP: 无法解析 git 仓库根，跳过提交门检查", file=sys.stderr)
        return 0

    # scope：plan-dir 本身 + scope_files
    scopes = []
    seen = set()

    def _add_scope(p):
        if p is None:
            return
        s = str(p)
        if not s or s in seen:
            return
        seen.add(s)
        scopes.append(s)

    # plan-dir：若在 repo 内用相对路径，否则用绝对路径（git -C repo 能处理 repo 内绝对路径）
    try:
        plan_resolved = plan.resolve()
        repo_resolved = repo.resolve()
        try:
            rel = plan_resolved.relative_to(repo_resolved)
            # [2026-12-01 CR P1] plan-dir==repo 根时 rel="."，会把整仓都算 scope；
            # 此处跳过，只由 scope_files 决定检查面（与 git-baseline commit 同口径）。
            if str(rel) != ".":
                _add_scope(str(rel))
        except ValueError:
            # plan-dir 不在 repo 内：不加入 scope（避免误检）
            pass
    except Exception as e:
        print(f"planctl: [git-commit-gate] WARN: plan-dir 相对化失败: {e}", file=sys.stderr)

    for item in _git_commit_gate_scope_files(doc):
        item = item.strip()
        if not item:
            continue
        p = Path(item)
        if p.is_absolute():
            try:
                p_resolved = p.resolve()
                p_resolved.relative_to(repo.resolve())
                _add_scope(str(p_resolved))
            except Exception:
                # 绝对路径不在 repo 内，忽略
                continue
        else:
            # [2026-12-01 CR 复审 P2] 与 git-baseline commit 同口径：scope_files 里的 "." 跳过，
            # 否则门会判整仓脏、而门提示的 plan-commit 因拒 "." 返回 NOCHANGE（自锁）。
            if item in (".", "./"):
                print("planctl: [git-commit-gate] WARN: scope_files 含 '.'，已按提交口径跳过（不检查整仓）", file=sys.stderr)
                continue
            _add_scope(item)

    if not scopes:
        # 无可检查 scope，跳过
        print("planctl: [git-commit-gate] SKIP: scope 为空，跳过提交门检查", file=sys.stderr)
        return 0

    try:
        r = subprocess.run(
            ["git", "-C", str(repo), "status", "--porcelain", "-uall", "--"] + scopes,
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
        )
    except Exception as e:
        print(f"planctl: [git-commit-gate] SKIP: git status 执行失败: {e}", file=sys.stderr)
        return 0
    if r.returncode != 0:
        print(f"planctl: [git-commit-gate] SKIP: git status rc={r.returncode}", file=sys.stderr)
        return 0

    def _is_machine_artifact(ln: str) -> bool:
        """[2026-12-01] 与 git-baseline.sh commit 的排除口径一致：
        planctl .history 自动备份 / attest 缓存 / 基线报告 / diff manifest 属机器自产物，
        plan-commit 不会提交它们；若门把它们计入，会造成「提交后仍判脏」的死锁。"""
        p = ln[3:] if len(ln) > 3 else ln
        if " -> " in p:
            p = p.split(" -> ", 1)[1]
        return (
            "/.history/" in p or p.startswith(".history/")
            or "/.attest-cache/" in p or p.startswith(".attest-cache/")
            or p.endswith("/.git-baseline.json") or p.endswith("/.git-baseline-report.md")
            or p.endswith("/.diff-manifest.json")
        )

    dirty_lines = [
        ln for ln in r.stdout.splitlines()
        if ln.strip() and not _is_machine_artifact(ln)
    ]
    if not dirty_lines:
        return 0

    n = len(dirty_lines)
    script = SKILL_DIR / "scripts" / "plan-commit.sh"
    msg = (
        f"planctl: [git-commit-gate] {'FAIL' if mode == 'enforce' else 'WARN'} "
        f"phase-done 拒绝：scope 内仍有未提交改动（{n} 个）。"
        f"先运行：bash {script} {plan} --label {phase_id} --repo {repo}"
    )
    print(msg, file=sys.stderr)
    if mode == "enforce":
        return 1
def _locked_items(doc: dict[str, Any]) -> list[dict[str, Any]]:
    """返回既定项台账条目（state=locked/overridden）。"""
    return [x for x in _arr(doc, "invariants")
            if isinstance(x, dict) and str(x.get("state", "")) in LOCKED_STATES]


def _locked_canonical(items: list[dict[str, Any]]) -> str:
    """台账规范化 JSON（id 排序、字段固定、分隔符固定）——哈希唯一输入面。"""
    payload = [{"id": str(x.get("id", "")), "state": str(x.get("state", "")),
                "item": str(x.get("item", "")), "anchor": str(x.get("anchor", ""))}
               for x in sorted(items, key=lambda y: str(y.get("id", "")))]
    return json.dumps(payload, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def _locked_hash(items: list[dict[str, Any]]) -> str:
    return hashlib.sha256(_locked_canonical(items).encode("utf-8")).hexdigest()


def _find_evidence(doc: dict[str, Any], path: str) -> dict[str, Any] | None:
    for row in _arr(doc, "evidence_binding"):
        if isinstance(row, dict) and row.get("path") == path:
            return row
    return None


def _upsert_evidence(doc: dict[str, Any], path: str, sha: str, version: str) -> dict[str, Any]:
    row = _find_evidence(doc, path)
    if row is None:
        row = {"path": path, "sha256": sha, "version": version, "recorded_at": now_iso()}
        doc.setdefault("evidence_binding", []).append(row)
    else:
        row.update({"sha256": sha, "version": version, "recorded_at": now_iso()})
    return row


def _locked_chain_head_from_version(version: str) -> str | None:
    m = re.search(r"(?:^|:)chain=([0-9a-f]{64})", str(version or ""))
    return m.group(1) if m else None


def _locked_log_parse(plan_dir: Path) -> list[dict[str, str]]:
    """解析封存日志行；只返回含 [locked-seal] 且有 sha= 的行。"""
    f = plan_dir / LOCKED_LOG_NAME
    if not f.exists():
        return []
    rows: list[dict[str, str]] = []
    for raw in f.read_text(encoding="utf-8", errors="replace").splitlines():
        m_sha = re.search(r"\[locked-seal\]\s+sha=([0-9a-f]{64})", raw)
        if not m_sha:
            continue
        row: dict[str, str] = {"raw": raw, "sha": m_sha.group(1)}
        m_prev = re.search(r"\bprev=([0-9a-f]{64})\b", raw)
        m_h = re.search(r"\bh=([0-9a-f]{64})\b", raw)
        m_at = re.search(r"\bat=(\S+)", raw)
        if m_prev:
            row["prev"] = m_prev.group(1)
        if m_h:
            row["h"] = m_h.group(1)
        if m_at:
            row["at"] = m_at.group(1)
        rows.append(row)
    return rows


def _locked_log_last(plan_dir: Path) -> str | None:
    """读取 append-only 封存日志的最后一条 sha；无日志返回 None。"""
    rows = _locked_log_parse(plan_dir)
    return rows[-1]["sha"] if rows else None


def _locked_log_is_legacy(rows: list[dict[str, str]]) -> bool:
    """legacy：所有封存日志行均无 h= 字段（旧格式）。"""
    return bool(rows) and all("h" not in r for r in rows)


def _locked_log_append(plan_dir: Path, sha: str) -> str:
    """追加一条哈希链封存日志，返回链头 h。"""
    rows = _locked_log_parse(plan_dir)
    prev_h = "0" * 64
    if rows:
        last = rows[-1]
        if "h" in last:
            prev_h = last["h"]
        else:
            # legacy 日志续写：以旧末行 sha 的确定性占位作为 prev_h，显式进入链模式。
            prev_h = hashlib.sha256(f"legacy|{last['sha']}".encode("utf-8")).hexdigest()
    ts = now_iso()
    h = hashlib.sha256(f"{prev_h}|{sha}|{ts}".encode("utf-8")).hexdigest()
    with (plan_dir / LOCKED_LOG_NAME).open("a", encoding="utf-8") as fh:
        fh.write(f"[locked-seal] sha={sha} prev={prev_h} h={h} at={ts}\n")
    return h


def _locked_verify_log_chain(plan_dir: Path, seal: dict[str, Any] | None) -> list[str]:
    """校验封存日志哈希链。返回问题列表（空=通过）。

    [2026-12-01 R3] 允许 legacy 前缀 + 链尾：旧日志行（无 h）不参与链校验，首个链行
    prev 必须等于 sha256("legacy|" + 前一 legacy 行 sha)（无 legacy 则 0*64），链头仍须
    等于封存行 version 内嵌 chain。这样合法 override 在 legacy 存量上续写不会误伤。
    """
    rows = _locked_log_parse(plan_dir)
    if not rows:
        return ["封存日志缺失（locked-ledger.log 无有效封存行）"] if seal is not None else []
    seal_sha = str((seal or {}).get("sha256", ""))
    seal_ver = str((seal or {}).get("version", ""))
    chain_head = _locked_chain_head_from_version(seal_ver)
    first_chain = next((i for i, r in enumerate(rows) if "h" in r), None)
    if first_chain is None:
        # 全 legacy：封存行不得带 chain 头；末行 sha 须等于封存行 sha。
        if chain_head is not None:
            return ["封存行带 chain 头但日志无链行（疑似日志被降级）"]
        if seal is not None and rows[-1]["sha"] != seal_sha:
            return ["封存日志与封存行不一致（疑似删改台账/封存记录）"]
        return []
    # 链模式（允许 legacy 前缀）；链段必须每行都有 prev/h。
    if any("h" not in r or "prev" not in r for r in rows[first_chain:]):
        return ["封存日志哈希链不完整（链段缺 prev/h）"]
    prev_h = "0" * 64
    if first_chain > 0:
        prev_h = hashlib.sha256(f"legacy|{rows[first_chain - 1]['sha']}".encode("utf-8")).hexdigest()
    for i in range(first_chain, len(rows)):
        r = rows[i]
        if r.get("prev") != prev_h:
            return [f"封存日志哈希链断裂（第 {i+1} 行 prev 不匹配）"]
        at = r.get("at", "")
        expect_h = hashlib.sha256(f"{prev_h}|{r['sha']}|{at}".encode("utf-8")).hexdigest()
        if r.get("h") != expect_h:
            return [f"封存日志哈希链断裂（第 {i+1} 行 h 校验失败）"]
        prev_h = r["h"]
    if seal is None:
        return ["封存行缺失但日志已有链"]
    if chain_head is None:
        return ["封存行缺 chain 头但日志已是哈希链格式（禁降级 legacy）"]
    if rows[-1]["sha"] != seal_sha:
        return ["封存日志末行 sha 与封存行不一致（疑似篡改/重封存未同步）"]
    if rows[-1]["h"] != chain_head:
        return ["封存日志链头与封存行 chain 不一致（疑似改日志未改封存行）"]
    return []


def _locked_integrity_problems(doc: dict[str, Any], plan_dir: Path) -> list[str]:
    """既定项完整性统一判定（封存哈希+日志链+逐条出处+全 free）。

    [2026-12-01 R2] 原 phase-done 只查 stamp；直改 plan-state 注入伪造项后即使重封存也能过
    阶段闸。抽出本 helper 供 locked-check / phase-done / 终验共用，保证同一口径。
    """
    problems: list[str] = []
    items = _locked_items(doc)
    seal = _find_evidence(doc, LOCKED_LEDGER_KEY)
    if seal is None:
        problems.append("台账未封存（缺 locked-seal）")
    else:
        if str(seal.get("sha256", "")) != _locked_hash(items):
            problems.append("封存哈希不匹配（台账被改写；须 locked-override 后重封存）")
        problems.extend(_locked_verify_log_chain(plan_dir, seal))
    locked_active = [x for x in items if str(x.get("state", "")) == "locked"]
    for item in locked_active:
        ok, msg = _check_anchor(doc, plan_dir, item)
        if not ok:
            problems.append(msg)
    if locked_active and all(str(x.get("anchor", "")).startswith("free:") for x in locked_active):
        problems.append("全部既定项均为 free: 锚点，无可核验来源（须至少一条 uslog:/file:/decision:）")
    return problems


def _seal_ledger(doc: dict[str, Any], plan_dir: Path, sha: str) -> None:
    """封存台账：evidence_binding 哈希 + append-only 哈希链日志双写。"""
    h = _locked_log_append(plan_dir, sha)
    _upsert_evidence(doc, LOCKED_LEDGER_KEY, sha, f"{LOCKED_LEDGER_VERSION}:chain={h}")


def _locked_root(doc: dict[str, Any], plan_dir: Path, explicit: str = "") -> Path:
    """既定项对账根：显式 --root > isolation.path > git 仓库根 > 计划目录上两级。"""
    if explicit:
        return Path(explicit).expanduser().resolve()
    iso_path = str(_obj(doc, "isolation").get("path", "") or "").strip()
    if iso_path:
        cand = Path(iso_path)
        if not cand.is_absolute():
            cand = plan_dir.parent.parent / cand
        if cand.exists():
            return cand.resolve()
    # [critic W-6] 原固定「上两级=项目根」在 .zcode/plans/<task> 下会错位；先问 git 根。
    try:
        top = subprocess.run(["git", "-C", str(plan_dir), "rev-parse", "--show-toplevel"],
                             capture_output=True, text=True, timeout=15)
        if top.returncode == 0 and top.stdout.strip():
            return Path(top.stdout.strip()).resolve()
    except (OSError, subprocess.SubprocessError):
        pass
    return plan_dir.parent.parent.resolve()


def _git_worktree_hash(root: Path, plan_dir: Path | None = None) -> str | None:
    """工作树完整性指纹 = sha256(状态 + diff HEAD + 未跟踪文件内容)；非 git 仓返回 None。

    [critic C-2] 原实现只看 `git diff HEAD` + `status --porcelain`（未跟踪文件只给 `?? path`），
    新建交付物在 stamp 后改写内容不会被发现。现把 `git ls-files -o` 的每个文件路径+内容 sha256
    并入摘要，确保「stamp 后任何文件改动」都可检测。
    [stamp 自写回排除] plan_dir 内的计划簿记（plan-state/.history/attest-cache/locked-ledger.log）
    由 locked-* 自身写入；若不排除，stamp 写入即令哈希失效。实现内容面才计入指纹。
    """
    rel_plan = ""
    if plan_dir is not None:
        try:
            rel_plan = str(plan_dir.resolve().relative_to(root.resolve()))
        except ValueError:
            rel_plan = ""
    excludes = ["**/.history/**", "**/.attest-cache/**"]
    if rel_plan and rel_plan != ".":
        excludes = [f"{rel_plan}/**", f"{rel_plan}"] + excludes

    def _excluded(rel: str) -> bool:
        rel = rel.strip().strip('"')
        if " -> " in rel:
            rel = rel.split(" -> ", 1)[1].strip().strip('"')
        if rel_plan and rel_plan != "." and (rel == rel_plan or rel.startswith(rel_plan + "/")):
            return True
        return "/.history/" in rel or "/.attest-cache/" in rel or rel.startswith(".history/")

    try:
        st = subprocess.run(["git", "-C", str(root), "status", "--porcelain"],
                            capture_output=True, text=True, timeout=30)
        diff_args = ["git", "-C", str(root), "diff", "HEAD", "--no-color", "--", "."]
        for p in excludes:
            diff_args.append(f":(exclude){p}")
        df = subprocess.run(diff_args, capture_output=True, text=True, timeout=60)
        uo = subprocess.run(["git", "-C", str(root), "ls-files", "-o", "--exclude-standard", "-z"],
                            capture_output=True, timeout=30)
    except (OSError, subprocess.SubprocessError):
        return None
    if st.returncode != 0 or df.returncode != 0 or uo.returncode != 0:
        return None
    st_lines = [ln for ln in st.stdout.splitlines() if ln.strip() and not _excluded(ln[3:])]
    h = hashlib.sha256()
    h.update("\n".join(st_lines).encode("utf-8"))
    h.update(b"\n--DIFF--\n")
    h.update(df.stdout.encode("utf-8"))
    untracked = sorted(p for p in uo.stdout.decode("utf-8", errors="replace").split("\0")
                       if p and not _excluded(p))
    for rel in untracked:
        h.update(b"\n--UNTRACKED--\n")
        h.update(rel.encode("utf-8"))
        try:
            data = (root / rel).read_bytes()
        except OSError:
            data = b"<missing>"
        h.update(hashlib.sha256(data).digest())
    return h.hexdigest()


def _norm_ws(s: str) -> str:
    """逐字比对用归一：去所有空白（含换行/全角空格），保留标点与文字。"""
    return re.sub(r"\s+", "", str(s or "").replace("\u3000", ""))


def _uslog_entry_text(plan_dir: Path, ref: str) -> str | None:
    """返回 uslog:#N 条目的 `>` 引用块正文（只含用户原文）；无引用块/格式非法返回 None。

    [2026-12-01 R1 修复] 原实现取「标题到下一个 `## #N` 之间」的全部文本，会把
    `### #N 理解镜像` 段落与文件尾追加的裸文本一并算成用户正文，据此可伪造
    quote/source 通过 N1/N2/Rule 122.7 校验。现仅收集该条目的 Markdown 引用块：
    从标题后逐行扫描，遇 `##`/`###` 标题或第一个非空且不以 `>` 开头的行即停，
    每条去掉一个前导 `>`（含其后一个空格）。无内容视为「条目无用户正文」返回
    None（fail-closed：空正文不能作为任何 item/quote 的来源）。
    """
    m = re.fullmatch(r"uslog:#(\d+)", str(ref).strip())
    if not m:
        return None
    f = plan_dir / "user-session-log.md"
    if not f.exists():
        return None
    txt = f.read_text(encoding="utf-8", errors="replace")
    pat = re.compile(rf"^## #{int(m.group(1))}\s*\|.*$", re.MULTILINE)
    hit = pat.search(txt)
    if hit is None:
        return None
    body: list[str] = []
    for raw in txt[hit.end():].splitlines():
        stripped = raw.strip()
        if not stripped:
            # 空行不终止引用块（Markdown 引用块内可含空行），也不计入正文。
            continue
        if re.match(r"^\s*#{2,3}(\s|$)", raw):
            # 下一条目标题 / `### #N 理解镜像` 等子标题：条目正文结束。
            break
        if not raw.lstrip().startswith(">"):
            # 第一个非空且不以 `>` 开头的行：引用块结束（文件尾裸文本不得计入）。
            break
        quoted = raw.lstrip()[1:]
        if quoted.startswith(" "):
            quoted = quoted[1:]
        body.append(quoted)
    return "\n".join(body) if body else None


def _uslog_entry_exists(plan_dir: Path, ref: str) -> bool | None:
    """uslog:#N 引用存在性；格式非法返回 None。"""
    m = re.fullmatch(r"uslog:#(\d+)", str(ref).strip())
    if not m:
        return None
    return _uslog_entry_text(plan_dir, ref) is not None


def _item_in_text(item: str, text: str) -> bool:
    return bool(_norm_ws(item)) and _norm_ws(item) in _norm_ws(text)


def _anchor_source_text(doc: dict[str, Any], plan_dir: Path, anchor: str) -> tuple[bool, str, str]:
    """返回 (ok, source_text, err)。ok=True 时 source_text 为可核验正文。"""
    anchor = str(anchor or "").strip()
    if anchor.startswith("uslog:"):
        txt = _uslog_entry_text(plan_dir, anchor)
        if txt is None:
            return False, "", f"user-session-log 条目缺失/非法引用 {anchor}"
        return True, txt, ""
    if anchor.startswith("file:"):
        body = anchor[5:]
        rel, _, needle = body.partition("#")
        if not needle:
            return False, "", f"file 锚点缺 needle（须 file:<path>#<needle>）: {anchor!r}"
        root = _locked_root(doc, plan_dir)
        f = Path(rel) if Path(rel).is_absolute() else root / rel
        if not f.exists():
            return False, "", f"锚点文件缺失 {rel}"
        # [R5] file 锚点必须在项目根内：根外绝对路径（/tmp 下代理自建文件）不得当出处。
        try:
            f.resolve().relative_to(root.resolve())
        except ValueError:
            return False, "", f"file 锚点越界（必须在项目根内）: {rel}"
        txt = f.resolve().read_text(encoding="utf-8", errors="replace")
        if needle not in txt:
            return False, "", f"锚点子串缺失 {needle!r} in {rel}"
        return True, txt, ""
    if anchor.startswith("decision:"):
        did = anchor.split(":", 1)[1].strip()
        for row in _arr(doc, "decisions"):
            if isinstance(row, dict) and str(row.get("id", "")) == did:
                src = "\n".join([str(row.get("decision", "")), str(row.get("rationale", ""))])
                return True, src, ""
        return False, "", f"决策条目缺失 decision:{did}"
    if anchor.startswith("free:"):
        return True, "", ""
    return False, "", f"未知 anchor 格式 {anchor!r}（须 uslog:/file:/decision:/free:）"


def _locked_item_provenance(doc: dict[str, Any], plan_dir: Path, item: dict[str, Any],
                            allow_free: bool = True) -> tuple[bool, str]:
    """N1-N5：登记/复验时校验 item 真出自来源正文。"""
    anchor = str(item.get("anchor", "") or "").strip()
    iid = str(item.get("id", ""))
    itext = str(item.get("item", "") or "")
    if anchor.startswith("free:"):
        if not allow_free:
            return False, f"{iid}: free: 锚点在此场景不可用"
        if not _norm_ws(itext):
            return False, f"{iid}: free: 锚点 item 不能为空"
        return True, ""
    ok, src, err = _anchor_source_text(doc, plan_dir, anchor)
    if not ok:
        return False, f"{iid}: {err}"
    if not _item_in_text(itext, src):
        return False, f"{iid}: item 未在来源正文中逐字出现（anchor={anchor}）"
    return True, ""


def _check_anchor(doc: dict[str, Any], plan_dir: Path, item: dict[str, Any]) -> tuple[bool, str]:
    """按 anchor 四型核验锚点存在且 item 出自来源正文（N3/N4）。"""
    return _locked_item_provenance(doc, plan_dir, item, allow_free=True)


def cmd_locked_add(args: argparse.Namespace) -> int:
    """登记一条既定项（invariants state=locked）；登记后须 locked-seal 封存。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    data = json.loads(args.json)
    if not isinstance(data, dict):
        raise PlanctlError("locked-add --json 必须是 object")
    iid = str(data.get("id", "")).strip()
    if not iid:
        raise PlanctlError("locked-add 需要非空 id")
    # 存量计划可能没有 invariants 数组（init 模板不含该段）——先懒初始化再查重。
    doc.setdefault("invariants", [])
    # [Rule 122.7 硬化] 已封存后新增既定项 = 变更既定项，必须走 locked-override --new-item；
    # 否则「locked-add + locked-seal」可绕过授权通道。
    if _find_evidence(doc, LOCKED_LEDGER_KEY) is not None:
        raise PlanctlError("台账已封存：新增既定项须走 locked-override --new-item（Rule 122.7），禁绕过授权通道")
    if find_entry(doc, "invariants", iid) is not None:
        raise PlanctlError(f"invariants 已存在 id={iid!r}（变更须走 locked-override）")
    item = {"id": iid, "state": "locked",
            "item": str(data.get("item", "")), "anchor": str(data.get("anchor", ""))}
    if not item["anchor"]:
        raise PlanctlError("locked-add 需要 anchor（uslog:#N / file:<path>#<子串> / decision:<ID> / free:<说明>）")
    ok, err = _locked_item_provenance(doc, plan, item, allow_free=True)
    if not ok:
        raise PlanctlError(f"locked-add 拒绝：{err}（N1/N4：item 必须出自来源正文；free: 仅要求 item 非空）")
    doc.setdefault("invariants", []).append(item)
    commit_state(plan, doc)
    emit({"added": item, "sealed": False, "next": "planctl locked-seal --plan-dir <dir>"})
    return 0


def cmd_locked_list(args: argparse.Namespace) -> int:
    """只读输出台账 + 封存记录 + 阶段闸。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    seal = _find_evidence(doc, LOCKED_LEDGER_KEY)
    stamps = [r for r in _arr(doc, "evidence_binding")
              if isinstance(r, dict) and str(r.get("path", "")).startswith(LOCKED_STAMP_PREFIX)]
    emit({"items": _locked_items(doc), "seal": seal, "stamps": stamps,
          "ledger_sha256": _locked_hash(_locked_items(doc))})
    return 0


def cmd_locked_seal(args: argparse.Namespace) -> int:
    """封存台账哈希（写入 evidence_binding .locked-ledger）；已封存后变化必须走 override。

    [Rule 122.7 硬化] 原行为=每次 seal 都按当前台账重算哈希，篡改后重封存可洗白；
    现行为=首次封存自由，已有封存且哈希不同 → rc 3 拒绝，必须 locked-override 变更并重封存。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    items = _locked_items(doc)
    if not items:
        print("planctl: [locked-seal] SKIP 无既定项（未登记不封存）", file=sys.stderr)
        emit({"sealed": False, "items": 0})
        return 0
    sha = _locked_hash(items)
    existing = _find_evidence(doc, LOCKED_LEDGER_KEY)
    if existing is not None and str(existing.get("sha256", "")) != sha:
        print("planctl: [locked-seal] FAIL 台账已封存且内容已变化；改既定项必须走 "
              "locked-override（Rule 122.7），禁直接用 seal 重封存洗白（rc=3）", file=sys.stderr)
        return 3
    _seal_ledger(doc, plan, sha)
    commit_state(plan, doc)
    emit({"sealed": True, "items": len(items), "sha256": sha})
    return 0


def cmd_locked_override(args: argparse.Namespace) -> int:
    """用户授权变更既定项：必须带 user-session-log #N 逐字原话且含改设语义词。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    doc.setdefault("invariants", [])
    hit = find_entry(doc, "invariants", args.id)
    if hit is None:
        raise PlanctlError(f"invariants 中未找到 id={args.id!r}")
    item = hit[1]
    if str(item.get("state", "")) not in LOCKED_STATES:
        raise PlanctlError(f"id={args.id!r} 不是既定项（state={item.get('state')!r}）")
    quote = str(args.user_quote or "").strip()
    if not quote:
        raise PlanctlError("locked-override 必须提供 --user-quote（用户逐字原话）")
    if not any(m in quote for m in LOCKED_OVERRIDE_MARKERS):
        raise PlanctlError("--user-quote 不含改设语义词（改设定/换方案/这条不要了/作废/改成/取消该设定），拒绝覆盖既定项")
    ref = str(args.user_ref or "").strip()
    if not ref.startswith("uslog:#"):
        raise PlanctlError("--user-ref 必须形如 uslog:#N（引用 user-session-log 条目）")
    entry_text = _uslog_entry_text(plan, ref)
    if entry_text is None:
        raise PlanctlError(f"--user-ref {ref} 在 user-session-log.md 中不存在，拒绝 override")
    # [Rule 122.7 硬化] 原行为只校验条目存在+语义词，任意条目+伪造 quote 可通过；
    # 现行为要求 quote 必须逐字出现在所引用条目正文（空白归一后子串），否则拒绝。
    if _norm_ws(quote) not in _norm_ws(entry_text):
        raise PlanctlError(f"--user-quote 未在 {ref} 条目中逐字出现（禁拼接/改写用户原话），拒绝 override")
    # [R6] 旧裁决回放防护：user-ref 条目号必须大于既往 override 用过的最大条目号。
    _mref = re.fullmatch(r"uslog:#(\d+)", ref)
    _cur_n = int(_mref.group(1)) if _mref else 0
    _prev_ns: list[int] = []
    for _d in _arr(doc, "decisions"):
        if isinstance(_d, dict) and str(_d.get("id", "")).startswith("LOCK-OVR-"):
            _mm = re.search(r"user_ref=uslog:#(\d+)", str(_d.get("rationale", "")))
            if _mm:
                _prev_ns.append(int(_mm.group(1)))
    if _prev_ns and _cur_n <= max(_prev_ns):
        raise PlanctlError(
            f"--user-ref {ref} 早于/等于既往 override 条目 uslog:#{max(_prev_ns)}，禁旧裁决回放")
    item["state"] = "overridden"
    new_item = None
    if args.new_item:
        data = json.loads(args.new_item)
        if not isinstance(data, dict):
            raise PlanctlError("--new-item 必须是 object")
        nid = str(data.get("id", "")).strip()
        if not nid or find_entry(doc, "invariants", nid) is not None:
            raise PlanctlError("--new-item 需要新的非空 id")
        anchor = str(data.get("anchor", "")).strip()
        if not anchor:
            raise PlanctlError("--new-item 需要 anchor")
        new_item = {"id": nid, "state": "locked",
                    "item": str(data.get("item", "")), "anchor": anchor}
        ok, err = _locked_item_provenance(doc, plan, new_item, allow_free=False)
        if not ok:
            raise PlanctlError(f"locked-override --new-item 拒绝：{err}（N2/N4：item 必须出自来源正文）")
        # N2 收紧：--new-item 的 item 必须出现在 --user-ref 指向的条目正文中（空白归一子串），
        # 防止用旧锚点正文承载“非本次裁决”的 item 绕过。
        if not _item_in_text(str(new_item.get("item", "")), entry_text):
            raise PlanctlError(
                f"locked-override --new-item 拒绝：item 未在 {ref} 条目正文中逐字出现（N2：以 --user-ref 指向条目为准）")
        doc.setdefault("invariants", []).append(new_item)
    n = len([d for d in _arr(doc, "decisions")
             if isinstance(d, dict) and str(d.get("id", "")).startswith("LOCK-OVR-")]) + 1
    doc.setdefault("decisions", []).append({
        "id": f"LOCK-OVR-{n}",
        "decision": f"[locked-override] {args.id} → {new_item['id'] if new_item else '（作废）'}：{quote}",
        "rationale": f"user_ref={ref}；用户逐字原话（Rule 122.7；禁止代理自行改写既定项）",
    })
    sha = _locked_hash(_locked_items(doc))
    _seal_ledger(doc, plan, sha)
    commit_state(plan, doc)
    emit({"overridden": args.id, "new_item": new_item, "sealed": True,
          "sha256": sha, "decision_id": f"LOCK-OVR-{n}"})
    return 0


def _stamp_version(root: Path) -> str:
    """stamp 的 version 内嵌 root：phase-done/locked-check 无 --root 时仍能对同一棵树复算。"""
    return f"{LOCKED_STAMP_VERSION}:root={root}"


def _stamp_root(stamp: dict[str, Any], doc: dict[str, Any], plan_dir: Path,
                explicit: str = "") -> Path:
    if explicit:
        return Path(explicit).expanduser().resolve()
    ver = str(stamp.get("version", "") or "")
    m = re.search(r"(?:^|:)root=(.+)$", ver)
    if m:
        return Path(m.group(1)).expanduser().resolve()
    return _locked_root(doc, plan_dir)


def _worktree_dirty(root: Path) -> bool | None:
    """工作树是否有未提交改动（含未跟踪）；非 git 返回 None。"""
    try:
        st = subprocess.run(["git", "-C", str(root), "status", "--porcelain"],
                            capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.SubprocessError):
        return None
    if st.returncode != 0:
        return None
    return bool(st.stdout.strip())


def cmd_locked_stamp(args: argparse.Namespace) -> int:
    """记录当前工作树 diff 哈希为阶段闸（phase-done 前必须执行）。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    items = _locked_items(doc)
    if not items:
        # [Rule 122.7 硬化] 封存记录/日志仍在但台账被清空 = 篡改；禁以「无台账」跳过阶段闸。
        if _find_evidence(doc, LOCKED_LEDGER_KEY) is not None or _locked_log_last(plan) is not None:
            print("planctl: [locked-stamp] FAIL 封存记录/日志仍在但既定项台账被清空（禁止删除既定项；"
                  "变更须 locked-override）（rc=3）", file=sys.stderr)
            return 3
        emit({"stamped": False, "reason": "no-locked-items"})
        return 0
    root = _locked_root(doc, plan, getattr(args, "root", "") or "")
    sha = _git_worktree_hash(root, plan)
    if sha is None:
        print(f"planctl: [locked-stamp] FAIL 无法计算工作树哈希（root={root}；非 git 或 git 不可用），"
              "既定项台账存在时拒绝 SKIP", file=sys.stderr)
        return 2
    _upsert_evidence(doc, LOCKED_STAMP_PREFIX + args.phase, sha, _stamp_version(root))
    commit_state(plan, doc)
    emit({"stamped": True, "phase": args.phase, "root": str(root), "sha256": sha})
    return 0


def cmd_locked_check(args: argparse.Namespace) -> int:
    """对账：封存哈希 + 每条锚点 + 可选阶段闸。输出单行 LOCKED CHECK。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    items = _locked_items(doc)
    seal = _find_evidence(doc, LOCKED_LEDGER_KEY)
    log_sha = _locked_log_last(plan)
    if not items:
        # [Rule 122.7 硬化] 封存记录/日志仍在但台账被清空 = 篡改（B2/I-6 绕过）；不再 SKIP 放行。
        if seal is not None or log_sha is not None:
            print("LOCKED CHECK FAIL: 封存记录/日志仍在但既定项台账被清空（禁止删除既定项；变更须 locked-override）")
            return 1
        print("LOCKED CHECK SKIP: 无既定项台账（存量兼容）")
        return 0
    problems: list[str] = _locked_integrity_problems(doc, plan)
    sha_now = _locked_hash(items)
    if getattr(args, "phase", ""):
        stamp = _find_evidence(doc, LOCKED_STAMP_PREFIX + args.phase)
        if stamp is None:
            problems.append(f"phase {args.phase} 缺 locked-stamp")
        else:
            root = _stamp_root(stamp, doc, plan, getattr(args, "root", "") or "")
            cur = _git_worktree_hash(root, plan)
            if cur is None:
                problems.append(f"无法计算工作树哈希（root={root}）")
            elif str(stamp.get("sha256", "")) != cur:
                problems.append(f"phase {args.phase} stamp 与当前工作树不一致（stamp 后有改动）")
    # [critic W-1] --final 不再是空操作：已完成 Phase 必须有 stamp；最新 stamp 后不得仍有未提交改动。
    if getattr(args, "final", False):
        missing = [str(p.get("id")) for p in _arr(doc, "phases")
                   if isinstance(p, dict) and p.get("status") == "complete"
                   and _find_evidence(doc, LOCKED_STAMP_PREFIX + str(p.get("id"))) is None]
        if missing:
            problems.append("final: 已完成 Phase 缺 locked-stamp: " + ",".join(missing))
        stamps = [e for e in _arr(doc, "evidence_binding")
                  if isinstance(e, dict) and str(e.get("path", "")).startswith(LOCKED_STAMP_PREFIX)]
        if stamps:
            latest = max(stamps, key=lambda e: str(e.get("recorded_at", "")))
            root = _stamp_root(latest, doc, plan, getattr(args, "root", "") or "")
            dirty = _worktree_dirty(root)
            if dirty is None:
                problems.append(f"final: 无法读取工作树状态（root={root}）")
            elif dirty:
                cur = _git_worktree_hash(root, plan)
                if cur is None or str(latest.get("sha256", "")) != cur:
                    problems.append("final: 最新 stamp 后工作树仍有未提交改动（先复核并重新 stamp）")
    if problems:
        print("LOCKED CHECK FAIL: " + "; ".join(problems))
        return 1
    print(f"LOCKED CHECK PASS items={len(items)} seal={sha_now[:12]}")
    return 0


def cmd_phase_done(args: argparse.Namespace) -> int:
    """Phase 状态流转 → complete，自动刷新 updated_at；用户门未决时 rc=3 拒锁。

    Rule 122.3 执行门：台账非空时，本 Phase 必须有 locked-stamp 且与当前工作树 diff 哈希一致，
    否则拒锁——防止 stamp 之后的改动混过阶段收口。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    pending = _blocking_unconfirmed_ids(doc)
    if pending:
        print(f"planctl: [user-gate] FAIL phase-done 被未确认用户决定拒锁: {', '.join(pending)} "
              "（先取得用户确认并把 decisions[].confirmed 置 true 后重试；rc=3）", file=sys.stderr)
        return 3
    # [Rule 122.7 硬化] 封存记录/日志仍在但台账被清空 = 篡改；不得以「无台账」跳过阶段闸。
    _ledger_seal = _find_evidence(doc, LOCKED_LEDGER_KEY)
    if (_ledger_seal is not None or _locked_log_last(plan) is not None) and not _locked_items(doc):
        print(f"planctl: [locked-gate] FAIL 封存记录/日志仍在但既定项台账被清空（禁止删除既定项；"
              f"变更须 locked-override）（rc=3）", file=sys.stderr)
        return 3
    if _locked_items(doc):
        # [critic R2] phase-done 必须复验封存/日志链/逐条出处，不能只查 stamp；
        # 否则直改 plan-state 注入伪造项（即使协同重封存）也能过阶段闸。
        _integrity = _locked_integrity_problems(doc, plan)
        if _integrity:
            print(f"planctl: [locked-gate] FAIL 既定项完整性: {'; '.join(_integrity)}（rc=3）", file=sys.stderr)
            return 3
        stamp = _find_evidence(doc, LOCKED_STAMP_PREFIX + args.id)
        if stamp is None:
            print(f"planctl: [locked-gate] FAIL phase {args.id} 缺 locked-stamp；"
                  f"先运行 planctl locked-stamp --phase {args.id}（Rule 122.3；rc=3）", file=sys.stderr)
            return 3
        root = _stamp_root(stamp, doc, plan)
        cur = _git_worktree_hash(root, plan)
        if cur is None:
            print(f"planctl: [locked-gate] FAIL 无法计算工作树哈希（root={root}）；"
                  "请设 isolation.path 或用 locked-stamp --root 指定工作树（rc=3）", file=sys.stderr)
            return 3
        if str(stamp.get("sha256", "")) != cur:
            print(f"planctl: [locked-gate] FAIL phase {args.id} stamp 后工作树有改动；"
                  "复核改动并重新 locked-stamp 后再 phase-done（Rule 122.3；rc=3）", file=sys.stderr)
            return 3
    # [2026-12-03 task-stop-causes-20261203/S19] --auto-sidecar: 缺 B10/B11 侧车时幂等补齐
    # 证据（git-baseline checkpoint/diff），避免“格式打转”死路。失败只打 stderr，不静默吞错，
    # 随后仍走原 gate 校验（不改既有校验语义）。
    if getattr(args, "auto_sidecar", False):
        _gb_script = str(Path(__file__).resolve().parent / "git-baseline.sh")
        _repo_root = str(plan.parent.parent if plan.parent.name == "plans" else plan.parent)
        _phase_label = f"auto-sidecar-{args.id}"
        for _gb_cmd in (
            ["bash", _gb_script, "checkpoint", str(plan), "--label", _phase_label, "--repo", _repo_root],
            ["bash", _gb_script, "diff", str(plan), "--repo", _repo_root],
        ):
            try:
                _gb_r = subprocess.run(_gb_cmd, capture_output=True, text=True)
                if _gb_r.returncode != 0:
                    print(
                        f"planctl: [auto-sidecar] WARN {' '.join(_gb_cmd)} rc={_gb_r.returncode}\n"
                        f"{(_gb_r.stderr or _gb_r.stdout or '').strip()}",
                        file=sys.stderr,
                    )
                elif _gb_r.stdout.strip():
                    print(f"planctl: [auto-sidecar] {_gb_r.stdout.strip()}")
            except Exception as _gb_exc:
                print(f"planctl: [auto-sidecar] WARN {' '.join(_gb_cmd)} exc={_gb_exc}", file=sys.stderr)
    # [2026-12-02 task-todo-plan-integration] Phase 翻转前核对内置必选步骤（R1/B1/B10/B11）。
    _bstat = _builtin_evidence_status(doc, plan, args.id)
    _missing = []
    for _bid in ("R1","B1","B10","B11"):
        _ok, _detail = _bstat.get(_bid, (False,'未评估'))
        if not _ok:
            _missing.append((_bid, _detail))
    if _missing:
        print(f"planctl: [builtin-step-gate] FAIL phase {args.id} 缺内置步骤证据（rc=3）", file=sys.stderr)
        for _bid, _detail in _missing:
            print(f"  - {_bid}: {_detail}", file=sys.stderr)
        print("  修法：补齐 actions [recheck]/开工前回顾，或运行 git-baseline checkpoint/diff；证据以 plan-state/侧车/标记为准", file=sys.stderr)
        return 3
    hit = find_entry(doc, "phases", args.id)
    if hit is None:
        raise PlanctlError(f"phases 中未找到 id={args.id!r}")
    gate_rc = _git_commit_gate_check(plan, doc, str(args.id))
    if gate_rc != 0:
        return gate_rc
    hit[1]["status"] = "complete"
    commit_state(plan, doc)
    emit({"id": args.id, "status": "complete", "updated_at": doc["updated_at"]})
    return 0


def cmd_phase_start(args: argparse.Namespace) -> int:
    """[2026-11-22 task-jsonderive-deploy-20261122] Phase → in_progress 并写 started=now。

    WHAT: 找到 phase 后设 status=in_progress、started=now_iso()，刷新 updated_at，原子提交。
    WHY: check-3file-gate.sh 从 progress.md 的 `- **Started:**` 行取 mtime 锚点；原状态无 started
         字段，render 只能输出空 Started，门控退化为 stale 阈值模式。phase-start 让 Started 有
         真实 ISO 时间源（与 vc-pass/phase-done 同构的状态流转，不引入新依赖）。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    hit = find_entry(doc, "phases", args.id)
    if hit is None:
        raise PlanctlError(f"phases 中未找到 id={args.id!r}")
    # [2026-12-03 task-gate-fix-20261203-a/A-2] 首次开工（没有任何 phase 处于 in_progress/
    # complete）必经调研门；中途接手已开工计划不重复拦。Why: 开工是「开始执行」的结构性入口，
    # 过了这一步才会产生执行证据，门必须在这里而不是收尾检查里生效；rc=3 则不翻状态。
    _has_started = any(
        isinstance(p, dict) and str(p.get("status", "")) in ("in_progress", "complete")
        for p in _arr(doc, "phases")
    )
    if not _has_started:
        _rc = _research_footing_gate(plan, doc, "phase-start 首次开工")
        if _rc != 0:
            return _rc
    started = now_iso()
    hit[1]["status"] = "in_progress"
    hit[1]["started"] = started
    commit_state(plan, doc)
    emit({"id": args.id, "status": "in_progress", "started": started,
          "updated_at": doc["updated_at"]})
    return 0


def _vc_transition(args: argparse.Namespace, status: str) -> int:
    """vc-pass / vc-fail 共用实现：设置 status 并刷新 updated_at。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    hit = find_entry(doc, "vcs", args.id)
    if hit is None:
        raise PlanctlError(f"vcs 中未找到 id={args.id!r}")
    hit[1]["status"] = status
    commit_state(plan, doc)
    emit({"id": args.id, "status": status, "updated_at": doc["updated_at"]})
    return 0


def cmd_vc_pass(args: argparse.Namespace) -> int:
    """VC 判定通过 → status=pass。"""
    return _vc_transition(args, "pass")


def cmd_vc_fail(args: argparse.Namespace) -> int:
    """VC 判定失败 → status=fail。"""
    return _vc_transition(args, "fail")


def cmd_audit_add(args: argparse.Namespace) -> int:
    """追加一轮独立审计；round 重复拒绝，at 自动填 ISO8601。

    [2026-11-21] 可选 --issues-json 落 issues[]；未提供时保持旧行为（条目无 issues 字段）。
    Why: issues 是跨轮无进展判定的唯一信号源，必须在写入时就按 schema 校验，不能留到 check 才暴露。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    if find_entry(doc, "audits", str(args.round)) is not None:
        raise PlanctlError(f"audits 轮次已存在: round={args.round}")
    issues = parse_issues_json(getattr(args, "issues_json", None))
    payload: dict[str, Any] = {
        "round": args.round, "verdict": args.verdict, "by": args.by,
        "counts": {"C": args.c, "I": args.i, "W": args.w}, "at": now_iso(), "tags": [],
    }
    if issues is not None:
        payload["issues"] = issues
    entry = normalize_entry("audits", payload)
    doc["audits"].append(entry)
    commit_state(plan, doc)
    emit({"added": entry})
    return 0


def cmd_tag_add(args: argparse.Namespace) -> int:
    """给条目打 tag 并同步 <plan-dir>/../.tags-index.json 倒排索引（O(1) 检索面）。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    if args.section not in ARRAY_SECTIONS:
        raise PlanctlError(f"tag-add 不支持 section={args.section!r}")
    hit = find_entry(doc, args.section, args.id)
    if hit is None:
        raise PlanctlError(f"{args.section} 中未找到 id={args.id!r}")
    tags = hit[1].setdefault("tags", [])
    if not isinstance(tags, list):
        raise PlanctlError(f"{args.section}/{args.id} 的 tags 不是 array")
    if args.tag not in tags:
        tags.append(args.tag)
        tags.sort()
    ident = str(hit[1].get("round")) if args.section == "audits" else str(hit[1]["id"])
    commit_state(plan, doc)

    ref = f"{doc['task_id']}#{args.section}/{ident}"
    idx = read_tag_index(plan)
    refs = idx.setdefault(args.tag, [])
    if ref not in refs:
        refs.append(ref)
        refs.sort()
    atomic_write(tag_index_path(plan), json_bytes(idx))
    emit({"tag": args.tag, "ref": ref, "index": str(tag_index_path(plan))})
    return 0


def cmd_tag_search(args: argparse.Namespace) -> int:
    """按 tag 从倒排索引 O(1) 取条目引用列表（不扫描所有 plan-state.json）。"""
    plan = check_plan_dir(args.plan_dir)
    idx = read_tag_index(plan)
    emit({"tag": args.tag, "refs": idx.get(args.tag, [])})
    return 0


def _md_table(headers: list[str], rows: list[list[Any]]) -> str:
    """生成 Markdown 表格；单元格内半角竖线转全角「｜」，避免破坏列边界。"""
    # [2026-11-26 task-spec-consumption-chain gate-fix3] What: 单元格里的半角 | 替换为全角 ｜（原为反斜杠转义 \|）。
    # Why: \| 仍保留半角 |，下游按 | split 时列数错位（含管道符的判定式会把 9 列撑成更多列）；全角字符不再是分隔符。
    # 所有表（_table/_kv_table/直接 _md_table 调用）统一经此单元格函数；无管道符的既有计划 replace 无命中，render 输出逐字节不变。
    def cell(v: Any) -> str:
        s = ", ".join(str(x) for x in v) if isinstance(v, list) else ("" if v is None else str(v))
        return s.replace("|", "｜").replace("\n", " ")
    out = ["| " + " | ".join(headers) + " |",
           "|" + "|".join(["---"] * len(headers)) + "|"]
    out.extend("| " + " | ".join(cell(c) for c in row) + " |" for row in rows)
    return "\n".join(out)


# ── [2026-11-22 task-jsonderive-deploy-20261122] MD 视图派生辅助 ────────────────
# What: 为 4 个 MD 视图提供统一的「可选段安全读取 + 显式空占位 + Phase 号归一」原语。
# Why: 原 cmd_render 只输出 7 段简表，模板全部语义段（Error Log/5Q/Research/Gate 等）无法从
#       JSON 派生；新语义段对存量空壳是可选的，缺字段/类型异常必须退化为「无数据」而非崩溃。


def _arr(doc: dict[str, Any], key: str) -> list[dict[str, Any]]:
    """取可选数组段；缺字段或非数组时返回空表（fail-loud 由 validate 负责，render 只读）。"""
    value = doc.get(key)
    return value if isinstance(value, list) else []


def _obj(doc: dict[str, Any], key: str) -> dict[str, Any]:
    """取可选对象段；缺字段或非对象时返回空字典。"""
    value = doc.get(key)
    return value if isinstance(value, dict) else {}


def _phase_no(ident: Any) -> str:
    """把 phase id（P1/1/p2）归一为模板 `### Phase N:` 的纯数字 N。

    check-3file-gate.sh 以 `^#+ Phase [0-9]+:` 定位 Phase 段，若输出 `### Phase P1:` 则
    永远匹配不到 —— 这是 Started mtime 锚点失效的直接成因，故此处统一剥掉 P 前缀。
    """
    m = re.match(r"^[Pp]?(\d+)$", str(ident))
    return m.group(1) if m else str(ident)


def _phase_match(value: Any, ident: Any) -> bool:
    """按 phase 关联 actions/files/test_results 等条目；兼容 P1 / 1 / 1 三种写法。"""
    no = _phase_no(ident)
    return str(value) in {str(ident), no, f"P{no}"}


def _cell(v: Any) -> str:
    """把数组/None 转成可读单元格文本（_md_table 亦做此处理，便于段内自由文本拼接）。"""
    if isinstance(v, list):
        return ", ".join(str(x) for x in v)
    return "" if v is None else str(v)


def _table(headers: list[str], rows: list[list[Any]], empty: str) -> str:
    """空数据补一行显式占位（Rule 71 / check-complete 3-File stub 判定的共同要求）。"""
    return _md_table(headers, rows if rows else [[empty] + [""] * (len(headers) - 1)])


def _bullets(items: list[str], empty: str, indent: str = "") -> list[str]:
    """bullet 列表；无条目时输出显式占位行，不用空段。"""
    return [f"{indent}- {x}" for x in items] if items else [f"{indent}- {empty}"]


def _kv_table(obj: dict[str, Any], keys: tuple[str, ...], labels: tuple[str, ...] | None = None,
              empty: str = "（本任务暂无记录）") -> str:
    """把对象字段渲染为「字段|值」2 列表；无任何非空字段时输出占位行。"""
    labels = labels or keys
    rows = [[label, _cell(obj.get(k, ""))] for k, label in zip(keys, labels) if obj.get(k, "") not in (None, "", [], {})]
    return _table(["字段", "值"], rows, empty)


# S-unit 表 10 列固定列序（与 templates/task_plan.md:362 逐字一致）：
# check-plan-dispatch.sh 用 awk -F'|' 的 $4/$5/$7/$8 定位执行体/输入/时长/粒度，列序不可改。
SUNIT_HEADERS = ["ID", "目标(≤1 句)", "执行体(subagent_type(model))",
                 "输入(路径 + ≤10 行摘要)", "验收(可观察)", "预估时长",
                 "粒度(三值)", "伴飞技能", "前置依赖", "状态"]

# 空段占位统一前缀（Rule 71：显式占位合法，禁推测填充）
_EMPTY = "（本任务暂无%s）"


# [2026-11-25 task-json-template P1] JSON 原生模板派生渲染：核心段仍由既有代码生成，
# 模板 kind=blocks 的锚段在核心段之后按序追加。勾选只读 template_checks（MD 勾选不回读），
# 彻底消除「MD 手改勾选」与 JSON 双源漂移。
def _template_check_index(doc: dict[str, Any]) -> tuple[dict[tuple[str, str, str], dict[str, Any]],
                                                        dict[str, dict[str, Any]]]:
    """构造 (section, block, id) → 勾选条目 索引，以及 id → 条目 的单键兜底索引。"""
    by_key: dict[tuple[str, str, str], dict[str, Any]] = {}
    by_id: dict[str, dict[str, Any]] = {}
    for check in _arr(doc, "template_checks"):
        if not isinstance(check, dict):
            continue
        cid = str(check.get("id", ""))
        if not cid:
            continue
        by_key[(str(check.get("section", "")), str(check.get("block", "")), cid)] = check
        by_id.setdefault(cid, check)
    return by_key, by_id


def _render_template_block(section: dict[str, Any], block: dict[str, Any],
                           by_key: dict[tuple[str, str, str], dict[str, Any]],
                           by_id: dict[str, dict[str, Any]]) -> list[str]:
    """把单个模板块渲染为 MD 行；checklist 的 checked 从 JSON 索引取（不读 MD 勾选）。"""
    kind = block.get("kind")
    if kind in ("markdown", "raw"):
        return str(block.get("text", "")).splitlines()
    if kind == "table":
        # [2026-11-25 task-json-template] header=columns 兼容：to-json 转换器从 MD 表头
        # 产出 header 字段，渲染器原仅认 columns，导致领域表被渲染成空段。
        columns = block.get("columns") or block.get("header")
        rows = block.get("rows")
        if not isinstance(columns, list) or not isinstance(rows, list):
            return [str(block.get("text", ""))]
        names = [str(c) for c in columns]
        normalized = [[_cell(r.get(c, "")) for c in names] if isinstance(r, dict)
                      else [_cell(c) for c in r] for r in rows]
        return [_md_table(names, normalized)]
    if kind == "checklist":
        sec_id, block_id = str(section.get("id", "")), str(block.get("id", ""))
        out: list[str] = []
        items = block.get("items")
        if not isinstance(items, list):
            return out
        for item in items:
            if not isinstance(item, dict):
                continue
            cid = str(item.get("id", ""))
            check = by_key.get((sec_id, block_id, cid)) or by_id.get(cid)
            # 缺登记时退回模板项自身的初始 checked（init 时与 JSON 一致）；绝不解析 MD 勾选。
            source = check if check is not None else item
            mark = "x" if source.get("checked") is True else " "
            text = _cell(source.get("text", item.get("text", "")))
            note = _cell(source.get("note", item.get("note", "")))
            out.append(f"- [{mark}] {text}" + (f"（{note}）" if note else ""))
        return out
    return []


def _append_template_sections(doc: dict[str, Any], lines: list[str]) -> None:
    """在核心段之后按 template_doc.sections 顺序追加 kind=blocks 的锚段；mini/l0-lite 轻量档豁免。"""
    tpl = _obj(doc, "template_doc")
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不追加复杂模板域段，保持派生视图精简。
    if not tpl or doc.get("plan_tier") in ("mini", "l0-lite"):
        return
    sections = tpl.get("sections")
    if not isinstance(sections, list):
        return
    by_key, by_id = _template_check_index(doc)
    for section in sections:
        if not isinstance(section, dict) or section.get("kind") != "blocks":
            continue
        anchor = str(section.get("anchor", "")).strip().lstrip("#").strip()
        lines += ["", f"## {anchor or section.get('id', '')}"]
        blocks = section.get("blocks")
        if not isinstance(blocks, list):
            continue
        for block in blocks:
            if isinstance(block, dict):
                lines.extend(_render_template_block(section, block, by_key, by_id))


def _render_builtin_steps(doc: dict[str, Any]) -> list[str]:
    """Render builtin steps (B1-B19+S0/R1) into task_plan.md as fixed sections."""
    checks = [c for c in _arr(doc, 'template_checks') if isinstance(c, dict) and str(c.get('id','')) in BUILTIN_STEP_IDS]
    if not checks:
        return []
    by_id = {str(c.get('id')): c for c in checks}
    def row(ids: list[str]) -> list[list[str]]:
        out = []
        for sid in ids:
            c = by_id.get(sid)
            if not c:
                continue
            mark = 'x' if c.get('checked') is True else ' '
            out.append([sid, c.get('text',''), f"[{mark}]", c.get('note','')])
        return out
    lock = ["S0","B6","B8","B9","B12","B13","B14","B19"]
    phase = ["R1","B1","B10","B11"]
    # [2026-12-03 task-analysis-delegation-20261203 S2] What: task_plan.md 收尾期渲染分组纳入 A1。
    # Why: A1 已是内置必选步骤，仅注入 plan-state 而不渲染会让计划文档与门控口径不一致；lock/phase 分组保持原样。
    final = ["B3","B4","B7","B17","B18","B5","B16","B19F","A1"]
    lines = ["", "## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）",
             "> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。",
             "", "### 计划期（写计划→锁定前）",
             _md_table(["步骤","内容","状态","证据/说明"], row(lock)),
             "", "### 每个 Phase（开工→翻转）",
             _md_table(["步骤","内容","状态","证据/说明"], row(phase)),
             "", "### 收尾期（outcome 前）",
             _md_table(["步骤","内容","状态","证据/说明"], row(final))]
    return lines

def _render_task_plan(doc: dict[str, Any], tid: str, stamp: str, meta: str,
                      top_tags: str, idx: dict[str, list[str]]) -> str:
    """重建 task_plan.md：恒输出 Requirements/Goals/Phases/R→VC/VC，其余段按数据在位追加。

    What: 原视图仅 4 张简表；本函数把 JSON 中 20+ 个语义段映射为模板同构段落。
    Why: 「MD 全派生」要求模板语义段可从 JSON 重建；空段不输出以保持视图精简（与验收条款一致）。
    """
    acc = _obj(doc, "acceptance")
    acc_badge = f"验收: {acc.get('status','awaiting')}" if acc and acc.get("status") else "验收: awaiting"
    scope_boundary = _obj(doc, "scope_boundary")
    scope_line = ""
    if scope_boundary:
        sb_enabled = bool(scope_boundary.get("enabled", False))
        sb_inc = scope_boundary.get("include", [])
        sb_exc = scope_boundary.get("exclude", [])
        inc_txt = ",".join(str(x) for x in sb_inc) if isinstance(sb_inc, list) else str(sb_inc)
        exc_txt = ",".join(str(x) for x in sb_exc) if isinstance(sb_exc, list) else str(sb_exc)
        if sb_enabled:
            scope_line = f"- scope_boundary: enabled include={inc_txt or '-'} exclude={exc_txt or '-'}"
        else:
            scope_line = f"- scope_boundary: disabled include={inc_txt or '-'} exclude={exc_txt or '-'}"
    header_lines = [
        GENERATED_HEADER, f"# Task Plan: {tid}", "", stamp.rstrip(), meta.rstrip(),
        f"- 顶层 tags: {top_tags}", f"- {acc_badge}",
    ]
    if scope_line:
        header_lines.append(scope_line)
    # [2026-12-03 task-stop-causes-20261203] 下一步置顶：模型读计划第一屏就看到可执行命令，
    # 而不是把“Next Step 散文”复述成回合最后一条消息（判例 sess_9c5898ff）。
    _next_step = str(doc.get("next_step") or "").strip()
    if _next_step:
        header_lines += [f"> {_next_step}", ""]
    header_lines.append("")
    lines: list[str] = header_lines + [
        # [2026-11-22 task-planctl-exec-surface-20261122] What: 补「🎯 用户需求原文」+R 行区块。
        # Why: attest Rule 51.1 硬门四锚（fail-closed 无 --skip 逃生口）按标题行 + R 需求行
        #   正则 ^[[:space:]]*[-*][[:space:]]+\*\*R[0-9] 校验；原 render 缺失 → 纯 CLI 流
        #   过不了 51.1（F4 闭环断裂同类）。数据源=requirements 逐条派生。
        "## 🎯 用户需求原文",
        *[f"- **{r.get('id', '')}（{r.get('type', '')}）** {r.get('text', '')}"
          for r in _arr(doc, "requirements")],
        *_render_builtin_steps(doc),
        "",
        "## Requirements（用户需求）",
        _md_table(["id", "type", "text", "vc", "tags"],
                  [[r.get("id"), r.get("type"), r.get("text"), r.get("vc", []), r.get("tags", [])]
                   for r in _arr(doc, "requirements")]),
        "", "## Goals（目标单元）",
        _md_table(["id", "text", "evidence", "tags"],
                  [[g.get("id"), g.get("text"), g.get("evidence", ""), g.get("tags", [])]
                   for g in _arr(doc, "goals")]),
        # [2026-11-22 task-planctl-exec-surface-20261122] What: 补「🎯 Goal 单元表」六列锚区块。
        # Why: check-plan-dispatch.sh Rule 66.5（attest 拒锁门）按本区块表头六列关键词+G<n> 连续数据行
        #   校验；原 render 缺失 → 纯 CLI 流（add→render→attest）结构性过不了 attest（F4 闭环断裂）。
        #   字段：goal 新增可选 name/verify/s_units/status；存量 goal 无 verify 时回退指向 VC 全集
        #   （诚实描述、非占位符，避免 66.5「完整验证方式列为空/占位」误伤存量数据）。
        "", "## 🎯 Goal 单元表",
        _md_table(["goal-id", "任务名", "目标", "完整验证方式", "对应 S-unit", "状态"],
                  [[g.get("id"), g.get("name", ""), g.get("text"),
                    g.get("verify", "") or "见下方 ✅ Verification Contract 区块（VC 全集）",
                    ", ".join(g.get("s_units", [])) or "-", g.get("status", "pending")]
                   for g in _arr(doc, "goals")]),
        "", "## Phases（阶段状态）",
        _md_table(["id", "status", "s_units", "v_checks", "name", "started", "tags"],
                  [[p.get("id"), p.get("status"), p.get("s_units", []), p.get("v_checks", []),
                    p.get("name", ""), p.get("started", ""), p.get("tags", [])]
                   for p in _arr(doc, "phases")]),
        "", "## R→VC 映射",
        # [2026-11-22 task-planctl-exec-surface-20261122] What: 标题去空格（原「R → VC 映射」不命中
        # attest 51.1 第 3 锚 ^#{2,3}.*R→VC 映射）；并在其后补「🧮 根源覆盖表」（第 4 锚 ^##[^#].*根源覆盖表，
        # 数据源=root_causes 五列；未登记时输出补登指引行，禁静默空表）。
        _md_table(["requirement", "vcs"],
                  [[r.get("id"), r.get("vc", [])] for r in _arr(doc, "requirements")]),
        "## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）",
        _md_table(["工序", "缺陷面", "修复点", "VC"],
                  [[rc.get("process"), rc.get("defect"), rc.get("fix"), rc.get("vc", "-")]
                   for rc in _arr(doc, "root_causes")] or
                  [["（root_causes 未登记）",
                    "结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由",
                    "-", "-"]]),
        "", "## ✅ Verification Contract（VC 状态与判据）",
        _md_table(["#", "判定标准", "验证方式", "证据路径/命令"],
                  [[v.get("id"), v.get("criterion"), v.get("command"), v.get("evidence")]
                   for v in _arr(doc, "vcs")]),
    ]
    # [2026-11-25 task-output-example-contract] What: 渲染 Rule 113「🧩 输出示例与格式契约」区块。
    # Why: task_plan.md 由本函数全量重建，模板 MD 中的示例区块会被抹掉；必须在此从 JSON 派生，
    #      否则用户「看不到可直接查看的示例」= 改造无效。mini/L0-lite 不豁免（Rule 113.2）。
    out_examples = _arr(doc, "output_examples")
    lines += ["", "## 🧩 输出示例与格式契约（Rule 113）"]
    if out_examples:
        lines += [_md_table(["id", "交付物", "格式", "对应 VC", "完整示例", "可复用模板"],
                           [[_cell(ex.get("id", "")), _cell(ex.get("deliverable", "")),
                             _cell(ex.get("format", "")),
                             ", ".join(str(x) for x in ex.get("vc_refs", [])) or "-",
                             "见下方「完整示例」代码块", "见下方「可复用模板」代码块"]
                            for ex in out_examples])]
        for ex in out_examples:
            lines += ["", f"### 示例 {_cell(ex.get('id', ''))} · {_cell(ex.get('deliverable', ''))}",
                      f"- **格式**：{_cell(ex.get('format', ''))}",
                      f"- **对应 VC**：{', '.join(str(x) for x in ex.get('vc_refs', [])) or '-'}",
                      "", "**完整示例（可直接查看）**：", "",
                      str(ex.get("example", "")).rstrip() or "（未填写 example —— Rule 113.2 违规）",
                      "", "**可复用模板（占位符版）**：", "",
                      str(ex.get("template", "")).rstrip() or "（未填写 template —— Rule 113.2 违规）"]
    else:
        lines += ["（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，"
                  "经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）"]
    # [2026-11-22 task-planctl-exec-surface-20261122] What: 补「🔍 调研需求与检索计划」区块（Rule 75.1）。
    # Why: check-plan-dispatch 75.1 advisory 按区块字面存在检测；数据源=research_status 对象。
    #   mini/l0-lite 轻量档豁免不输出；无数据时输出显式 LOCAL-ONLY 声明行（诚实非空段，非占位符）。
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不强制调研区块，避免轻任务噪音。
    if doc.get("plan_tier") not in ("mini", "l0-lite"):
        rs = _obj(doc, "research_status")
        if rs and (rs.get("unit") or rs.get("state")):
            rs_rows = [[rs.get("unit", "全局"), rs.get("state", "LOCAL-ONLY"),
                        rs.get("keywords", "") or "（无 NET-* 检索项）",
                        rs.get("channels", "") or "-", rs.get("output", "") or "-"]]
        else:
            rs_rows = [["全局", "LOCAL-ONLY",
                        "（无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登）", "-", "-"]]
        lines += ["", "## 🔍 调研需求与检索计划",
                  _md_table(["unit", "三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT)",
                             "检索关键词", "渠道", "预期产出形态"], rs_rows)]
    phases = _arr(doc, "phases")
    # [2026-11-22 task-jsonderive-deploy-20261122] What: 逐 Phase 输出 ### 标题 + Status/Started 行。
    # Why: check-3file-gate.sh 从 task_plan.md 取 in_progress Phase、从 progress.md取 Started 锚点；
    #       简表无法提供 `### Phase N:` 标题，门控会静默退化为「无活动 Phase」。
    # [C-1 修复] What: 每 Phase 块内追加 `- **Executor:**` 行 + 该 Phase 的 S-unit 表（10 列锁序）。
    # Why: check-plan-dispatch.sh:59 以全文级 `^- \*\*Executor:\*\*` 判现代计划，:47/:51 以 `## ` 收段
    #       ——S-unit 表必须在 ### Phase 块内（下一个 ## 之前）才落解析面；独立顶层段被跳过（CR-1）。
    s_units_all = _arr(doc, "s_units")
    if phases:
        lines += ["", "## Phase 锚点明细（3file-gate/plan-dispatch 解析面）"]
        for p in phases:
            pid = _cell(p.get("id", ""))
            ph_sus = [s for s in s_units_all if s.get("phase") == pid]
            executors = "、".join(dict.fromkeys(
                str(s.get("executor", "")).strip() for s in ph_sus if str(s.get("executor", "")).strip()
            )) or "-"
            su_rows = []
            for s in ph_sus:
                name = _cell(s.get("name", ""))
                actions = _cell(s.get("actions", ""))
                goal = f"[{_cell(pid)}] {name}" + (f"（{actions}）" if actions else "")
                # [2026-11-24 task-sp-driven-invocation H5] What: 第8列「伴飞技能」改渲染 escort_skills 的 .md
                #   路径（空→「无」）；parallel 组标识从第8列移出，落第9列「前置依赖」行内注解。
                # Why: 原第8列填 parallel 使 Rule 59.2「路径+首动作 Read」无承载列；前置依赖列原恒渲 "-"
                #   恰好可复用，零列变更、不动 SUNIT_HEADERS/31 个 variant。注解用 [parallel-group:<值>]
                #   中性 token：check-plan-dispatch.sh 的 rule68_expand_deps 对非 ID token 原样输出，
                #   H4 只查 ID→组映射，不会把注解误判为非法 S-unit ID（审计 H3 风险规避）。
                _escort = _cell(s.get("escort_skills", "")).strip() or "无"
                _parallel = _cell(s.get("parallel", "")).strip()
                _deps = f"- [parallel-group:{_parallel}]" if _parallel else "-"
                # [2026-11-25 task-json-template P1] What: S-unit 第 10 列状态由 s_units[].status 派生，
                # Why: 原恒写 pending 使 JSON 中 pass/in_progress 状态在视图里永远不可见；缺省仍 pending。
                _su_status = _cell(s.get("status") or "pending")
                su_rows.append([_cell(s.get("id", "")), goal, _cell(s.get("executor", "")),
                                _cell(s.get("files", "")), _cell(s.get("verify", "")),
                                _cell(s.get("duration", "")), _cell(s.get("granularity", "")),
                                _escort, _deps, _su_status])
            _pno = _phase_no(p.get("id"))
            lines += ["", f"### Phase {_pno}: {_cell(p.get('name', ''))}".rstrip(),
                      f"- **Status:** {_cell(p.get('status', 'pending'))}",
                      f"- **Started:** {_cell(p.get('started', ''))}",
                      f"- **Executor:** {executors}"]
            # [2026-12-01 task-git-version-control] goal-gate v168 逻辑层：每个 Phase 段须有
            # `- **R 锚定**：` 行（逐段在案、计数对齐）。数据源=phases[].r_anchor（可选）。
            if str(p.get("r_anchor") or "").strip():
                lines.append(f"- **R 锚定**：{_cell(p.get('r_anchor'))}")
            # [2026-12-02 task-todo-plan-integration] 每个 Phase 固定提示回顾与必选步骤。
            lines.append(f"- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。")
            # [2026-11-22 task-template-json-compat-20261122] R-1：V-N 映射行（check-complete
            #   VC-GATE 按 `^- \[[ xX]\] V-<P号>.<N>\s*[:：]` 计数且校验 VC-x ∈ VC 定义集）；
            #   数据源=phases[].v_checks（JSON 已有）。无 v_checks 时不输出（门按缺映射判缺口，
            #   与旧行为一致，不开逃生口）。P 号必须与 Phase 标题一致，否则门 Skipped。
            # [2026-11-25 task-json-template P1] What: V-N 映射 checkbox 由对应 vcs[].status 派生
            #   （pass→[x]；pending/fail→[ ]）；找不到对应 VC 时保持旧 [x] 兼容存量计划。
            # Why: 原恒写 [x] 使未验证 VC 在 task_plan.md 显示为已通过，check-complete 的 VC-GATE
            #   只数映射行不验真实状态，形成假绿；勾选唯一权威源是 JSON 的 vcs[].status。
            _vc_by_id = {str(v.get("id")): v for v in _arr(doc, "vcs") if isinstance(v, dict)}
            for _vni, _vcid in enumerate(p.get("v_checks", []) or [], 1):
                _vc_entry = _vc_by_id.get(str(_vcid))
                _vc_mark = "x" if _vc_entry is None or _vc_entry.get("status") == "pass" else " "
                lines.append(f"- [{_vc_mark}] V-{_pno}.{_vni}: {_cell(_vcid)}（Phase {_pno} 验证契约映射）")
            if su_rows:
                lines += [_md_table(SUNIT_HEADERS, su_rows)]

    understanding = _obj(doc, "understanding")
    if understanding:
        lines += ["", "## 🧭 指令理解迭代草稿",
                  _kv_table(understanding, ("original", "model", "options", "direction"),
                            ("① 原始指令复述", "② 模型理解", "③ 思路与候选", "④ 大体执行方向"))]

    root_causes = _arr(doc, "root_causes")
    if root_causes:
        lines += ["", "## 🧮 根源覆盖表",
                  _table(["工序", "缺陷面", "修复点", "VC"],
                         [[x.get("process"), x.get("defect"), x.get("fix"), x.get("vc")]
                          for x in root_causes], _EMPTY % "根源记录")]

    invariants = _arr(doc, "invariants")
    if invariants:
        lines += ["", "## 🔒 不变量声明区",
                  _table(["三态", "条目", "来源锚"],
                         [[x.get("state"), x.get("item"), x.get("anchor")] for x in invariants],
                         _EMPTY % "不变量")]

    spec_baseline = _arr(doc, "spec_baseline")
    if spec_baseline:
        # [2026-11-26 task-spec-consumption-chain S3] What: 既有 5 列顺序原样保留，右侧追加
        #   槽/校验命令/适用S-unit/结果 4 列（取 S3 新增 STR_FIELD，空值渲染空单元格）。
        # Why: check-spec-baseline.sh 与人工复核需在同一表内看到判定式、验证命令与最终结论，
        #   前 5 列是历史门控消费面，改序会破坏存量计划；追加列对旧行保持空值兼容。
        lines += ["", "## 🔒 规范基线（Spec-Baseline）",
                  _table(["spec_id", "约束原文(verbatim)", "来源锚(path:line)", "双向判定式", "来源 sha256",
                          "槽", "校验命令", "适用S-unit", "结果"],
                         [[x.get("id"), x.get("verbatim"), x.get("anchor"), x.get("rule"), x.get("sha"),
                           x.get("kind"), x.get("check"), x.get("applies"), x.get("result")]
                          for x in spec_baseline], _EMPTY % "规范基线")]

    progress_baseline = _arr(doc, "progress_baseline")
    if progress_baseline:
        lines += ["", "## 📦 进度产出基线",
                  _table(["基线项", "动工前快照", "关键产出/指标", "禁倒退清单", "状态"],
                         [[x.get("item"), x.get("snapshot"), x.get("metric"), x.get("ban"), x.get("status")]
                          for x in progress_baseline], _EMPTY % "进度基线")]

    scope_boundary = _obj(doc, "scope_boundary")
    if scope_boundary:
        sb_enabled = bool(scope_boundary.get("enabled", False))
        sb_include = scope_boundary.get("include", [])
        sb_exclude = scope_boundary.get("exclude", [])
        sb_by = _cell(scope_boundary.get("declared_by", ""))
        sb_at = _cell(scope_boundary.get("updated_at", ""))
        lines += ["", "## ⚠️ 执行范围限制",
                  _table(["enabled", "include", "exclude", "declared_by", "updated_at"],
                         [["true" if sb_enabled else "false",
                           ", ".join(str(x) for x in sb_include) if isinstance(sb_include, list) else _cell(sb_include),
                           ", ".join(str(x) for x in sb_exclude) if isinstance(sb_exclude, list) else _cell(sb_exclude),
                           sb_by, sb_at]],
                         _EMPTY % "范围限制")]
    scope_limits = _arr(doc, "scope_limits")
    if scope_limits:
        lines += ["", "## scope_limits 明细（兼容旧表）",
                  _table(["类别", "允许的文件", "禁止"],
                         [[x.get("category"), x.get("allow", []), x.get("deny", [])]
                          for x in scope_limits], _EMPTY % "范围限制")]

    changes = _arr(doc, "changes")
    if changes:
        lines += ["", "## 📋 变更标注表",
                  _table(["编号", "对象（文件+锚点）", "类型", "吸收判定", "用户原话（逐字）", "依据（证据）", "执行动作"],
                         [[x.get("id"), x.get("object"), x.get("type"), x.get("absorb"),
                           x.get("quote"), x.get("basis"), x.get("action")] for x in changes],
                         _EMPTY % "变更标注")]

    knowledge = _arr(doc, "knowledge")
    if knowledge:
        lines += ["", "## 📚 必要知识储备（任务知识库对齐）",
                  _table(["类别", "名称/主题", "定位（路径/URL/版本/commit SHA）", "必读级别", "已确认"],
                         [[x.get("category"), x.get("name"), x.get("loc"), x.get("level"),
                           x.get("confirmed")] for x in knowledge], _EMPTY % "知识储备")]

    core_question = _obj(doc, "core_question")
    if core_question:
        lines += ["", "## ⚠️ 核心问题定义",
                  _kv_table(core_question, ("text", "checks", "verdict"),
                            ("核心问题", "核心问题判断", "裁决"))]

    evidence_faces = _arr(doc, "evidence_faces")
    if evidence_faces:
        lines += ["", "## 🔍 证据面清单",
                  _table(["证据面", "取证对象（可指名）", "取证方式", "落盘锚", "状态"],
                         [[x.get("face"), x.get("target"), x.get("method"), x.get("anchor"),
                           x.get("status")] for x in evidence_faces], _EMPTY % "证据面")]

    active_phase = next((p for p in phases if p.get("status") == "in_progress"), None)
    if active_phase:
        lines += ["", "## Current Phase", f"Phase {_phase_no(active_phase.get('id'))}"]
    if doc.get("next_step"):
        lines += ["", "## Next Step", _cell(doc["next_step"])]

    tool_use = _arr(doc, "tool_use")
    if tool_use:
        lines += ["", "## 🧰 工具选择与编排",
                  _table(["Phase", "命中工具面（40.1 六类）", "选择理由"],
                         [[x.get("phase"), x.get("tools"), x.get("why")] for x in tool_use],
                         _EMPTY % "工具选择")]


    anti_regress = _arr(doc, "anti_regress")
    if anti_regress:
        lines += ["", "## 🛡 防倒退终检",
                  _table(["检查项", "判定方法（机器/可复核）", "证据锚", "结果"],
                         [[x.get("item"), x.get("method"), x.get("anchor"), x.get("result")]
                          for x in anti_regress], _EMPTY % "防倒退终检")]

    # 收尾对齐与清理板块：在 outcome 判定与合并回前核对口径并清理 Skill 说明 Markdown 中的新增痕迹旁注，证据落 progress。
    # 边界：代码文件注释属保护对象（不进 Agent 上下文、便于后期理解），禁止列入清理。
    _lane = str(doc.get("execution_lane", "L1"))
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不追加收尾对齐板块，保持轻任务收敛面最小。
    if doc.get("plan_tier") not in ("mini", "l0-lite") and _lane not in ("L0", "L0-T", "L0-E"):
        lines += ["", "## 🧹 收尾对齐与清理（交付前必填）",
                  _table(["类别", "检查项", "判据", "证据"],
                         [["对齐", "口径计数 / 冲突条款 / 行数快照", "冲突锚 grep 无本任务新增命中", "progress `[align-final]` 行"],
                          ["清理", "Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护", "本任务新增痕迹注为 0（代码注释不计入）", "progress `[cleanup-final]` 行"],
                          ["精简", "新增重复/死代码/双源真相（D1-D8，Rule 124）", "零新增或已登记 KEEP/DEFER；报告含 E1-E3", "`lean-refine-report.md` + progress `[lean-refine]` 行"]],
                         _EMPTY % "收尾对齐与清理"),
                  "", "范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。"]

    isolation = _obj(doc, "isolation")
    if isolation:
        lines += ["", "## 🔀 隔离决策",
                  _kv_table(isolation, ("conflict", "path", "branch", "merge_back"),
                            ("conflict_scan", "isolation/worktree_path", "branch", "merge_back"))]

    fmea = _arr(doc, "fmea")
    if fmea:
        lines += ["", "## 📊 FMEA 预演",
                  _table(["Phase", "失败模式", "S(1-10)", "O(1-10)", "D(1-10)", "RPN=S×O×D", "预设兜底动作"],
                         [[x.get("phase"), x.get("mode"), x.get("severity"), x.get("occurrence"),
                           x.get("detection"), x.get("rpn"), x.get("fallback")] for x in fmea],
                         _EMPTY % "FMEA")]

    todo_sync = _arr(doc, "todo_sync")
    if todo_sync:
        lines += ["", "## 🔁 原生 Todo 同步",
                  _table(["Phase/触发", "Todo 已建/动作", "最近同步时间", "备注"],
                         [[x.get("trigger"), x.get("action"), "", ""] for x in todo_sync],
                         _EMPTY % "Todo 同步")]

    key_questions = _arr(doc, "key_questions")
    if key_questions:
        lines += ["", "## Key Questions"]
        lines += _bullets([f"{x.get('question', '')} — {x.get('answer', '')}" for x in key_questions],
                          _EMPTY % "关键问题")

    decisions = _arr(doc, "decisions")
    if decisions:
        lines += ["", "## Decisions Made",
                  _table(["Decision", "Rationale"],
                         [[x.get("decision"), x.get("rationale")] for x in decisions],
                         _EMPTY % "决策记录")]

    errors = _arr(doc, "errors")
    if errors:
        lines += ["", "## Errors Encountered",
                  _table(["Error", "Attempt", "Resolution", "Prevention（Rule 31 指针）"],
                         [[x.get("error"), x.get("attempt"), x.get("resolution"), x.get("prevention")]
                          for x in errors], _EMPTY % "错误记录")]

    batch = _obj(doc, "batch")
    if batch:
        lines += ["", "## 📦 Batch Report",
                  _kv_table(batch, ("total", "success", "failed", "rate", "sampled_pass",
                                    "sampled_fail", "pre_check", "rollback"),
                            ("total", "success", "failed", "failure_rate", "sampled_pass",
                             "sampled_fail", "pre_check", "rollback_point"))]

    delegation_stats = _obj(doc, "delegation_stats")
    if delegation_stats:
        lines += ["", "## 📊 委派统计",
                  _kv_table(delegation_stats, ("total", "subagent", "parallel_width", "verified"),
                            ("总单元数", "子代理执行数", "最大并行宽度", "复验通过数"))]

    chain = _obj(doc, "chain")
    if chain:
        lines += ["", "## 🔗 Chain 区块交接配置",
                  _kv_table(chain, ("mode", "blocks", "handoffs"), ("chain_mode", "blocks", "handoffs"))]

    # [2026-11-25 task-json-template P1] 核心段之后按序追加 JSON 模板 blocks 段（勾选派生自
    #   template_checks）；有 template_doc 即新计划，不再吐旧 template_body 附录，避免双源。
    _append_template_sections(doc, lines)

    # [2026-11-22 task-template-json-compat-20261122] 兼容兜底：仅无 template_doc 的旧计划
    #   才把 template_body 原文以附录吐出（标题降级 `^(#+ )`→`> \1` 避免与权威 51.1/66.5 锚竞争）。
    # [2026-11-25 P1] 加 `not template_doc` 门：新计划禁用该附录，mini/l0-lite 轻量档仍豁免复杂段。
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不追加 template_body 附录，避免派生视图膨胀。
    if not _obj(doc, "template_doc") and doc.get("template_body") and doc.get("plan_tier") not in ("mini", "l0-lite"):
        _tb_lines = []
        for _ln in str(doc["template_body"]).splitlines():
            _tb_lines.append(re.sub(r"^(#+ )", r"> \1", _ln) if re.match(r"^#+ ", _ln) else _ln)
        lines += ["", "## 📎 领域模板原文附录（仅供参考；权威判据以 JSON 结构化段+机器门为准）",
                  *(_tb_lines or ["（template_body 为空）"])]

    return "\n".join(lines) + "\n"


def _render_progress(doc: dict[str, Any], tid: str, stamp: str) -> str:
    """重建 progress.md：保留 Phase 状态/审计/Delegations 表，补逐 Phase 明细与全部日志段。

    What: Phase 段含 Status/Started/Actions/Files/Test Results；另含 Goals 证据行、Error Log、
          知识储备使用记录、5Q、resume 检查点表。
    Why: check-3file-gate.sh 解析 `### Phase N:` + `**Started:**`（mtime 锚），check-evidence-anchor
         解析 `[goal:G<n>]` 整行，check-context-hygiene 统计 Phase 段行数——锚格式必须逐字保留。
    """
    phases = _arr(doc, "phases")
    lines: list[str] = [
        GENERATED_HEADER, f"# Progress: {tid}", "", stamp.rstrip(), "",
        "## Phase 状态",
        _md_table(["id", "status", "tags"],
                  [[p.get("id"), p.get("status"), p.get("tags", [])] for p in phases]),
        "", "## Goals（证据锚）",
    ]
    goal_lines = [f"[goal:{g.get('id')}] {_cell(g.get('evidence', ''))}"
                  for g in _arr(doc, "goals") if g.get("evidence")]
    # [2026-11-22 task-jsonderive-deploy-20261122] What: 仅 evidence 非空的 goal 输出证据行。
    # Why: check-evidence-anchor.sh:300 按 `[goal:G<digits>]` 取整行；无 evidence 的 goal 不应产生空锚。
    lines += _bullets(goal_lines, _EMPTY % "goal 证据记录")
    lines += [
        "", "## 审计轮次",
        _md_table(["round", "verdict", "by", "C", "I", "W", "at", "tags"],
                  [[a.get("round"), a.get("verdict"), a.get("by"),
                    a.get("counts", {}).get("C"), a.get("counts", {}).get("I"),
                    a.get("counts", {}).get("W"), a.get("at"), a.get("tags", [])]
                   for a in _arr(doc, "audits")]),
        "", "## Delegations（派发登记）",
        _md_table(["id", "agent", "scope", "status", "tags"],
                  [[d.get("id"), d.get("agent"), d.get("scope"), d.get("status"), d.get("tags", [])]
                   for d in _arr(doc, "delegations")]),
        "", "## Phase 执行明细",
    ]
    for p in phases:
        pid = p.get("id")
        lines += [f"### Phase {_phase_no(pid)}: {_cell(p.get('name', ''))}".rstrip(),
                  f"- **Status:** {_cell(p.get('status', 'pending'))}",
                  f"- **Started:** {_cell(p.get('started', ''))}"]
        # [2026-12-01 task-git-version-control] goal-gate v168：progress 每个 Phase 段
        # 必须有 `- **R 锚定**：` 行，数据源=phases[].r_anchor（可选；无则保持旧输出）。
        if str(p.get("r_anchor") or "").strip():
            lines.append(f"- **R 锚定**：{_cell(p.get('r_anchor'))}")
        lines += ["- Actions taken:"]
        actions = [_cell(a.get("text", "")) for a in _arr(doc, "actions")
                   if _phase_match(a.get("phase", ""), pid)]
        lines += _bullets(actions, _EMPTY % "动作记录", indent="  ")
        lines += ["- Files created/modified:"]
        files = [f"{_cell(f.get('path', ''))} — {_cell(f.get('change', ''))}".strip(" —")
                 for f in _arr(doc, "files") if _phase_match(f.get("phase", ""), pid)]
        lines += _bullets(files, _EMPTY % "文件记录", indent="  ")
        lines += ["- Test Results:"]
        tests = [t for t in _arr(doc, "test_results") if _phase_match(t.get("phase", ""), pid)]
        lines += [_table(["Test", "Input", "Expected", "Actual", "Status"],
                         [[t.get("test"), t.get("input"), t.get("expected"), t.get("actual"),
                           t.get("status")] for t in tests], _EMPTY % "测试结果"), ""]

    resume = _obj(doc, "resume_report")
    resume_rows = [[resume.get("path"), resume.get("last")]] if resume else []
    lines += [
        "## 📚 必要知识储备使用记录",
        _table(["Phase", "引用知识源", "用途(决策/实现/验证)"],
               [[k.get("phase"), k.get("source"), k.get("purpose")]
                for k in _arr(doc, "knowledge_use")], _EMPTY % "知识使用记录"),
        "", "## Error Log",
        # [2026-11-22 task-jsonderive-deploy-20261122] 7 列锁序与 templates/progress.md 对齐：
        # check-complete.sh 按表头名 "Root Cause" 动态定位列号，表尾「触发命令/工具」增量增列不改列序。
        _table(["Timestamp", "Error", "Attempt", "Resolution", "Root Cause", "Prevention", "触发命令/工具"],
               [[e.get("timestamp"), e.get("error"), e.get("attempt"), e.get("resolution"),
                 e.get("root_cause"), e.get("prevention"), e.get("trigger")]
                for e in _arr(doc, "errors")], _EMPTY % "错误记录"),
        "", "## 5-Question Reboot Check",
        _table(["Question", "Answer"],
               [[q.get("question"), q.get("answer")] for q in _arr(doc, "reboot5q")],
               _EMPTY % "5Q 记录"),
        "", "---", "## plan-resume 报告检查点",
        _table(["plan-resume 报告路径", "上次更新"], resume_rows, _EMPTY % "plan-resume 检查点"),
    ]
    return "\n".join(lines) + "\n"


def _render_findings(doc: dict[str, Any], tid: str, stamp: str,
                     idx: dict[str, list[str]]) -> str:
    """重建 findings.md：保留 Findings 表 + tag 倒排，补 Requirements/知识对齐/Research 等段。

    What: Research Findings 由 research[] 与 findings[] 合并展示（各自带 source）。
    Why: 模板锚 `## Research Findings` / `## Technical Decisions` / `## Issues Encountered` 是子代理
          回填与终验引用面；空段用显式占位，避免 stub 判定且禁止推测填充（Rule 71）。
    """
    local_refs = sorted({ref for refs in idx.values() for ref in refs if ref.startswith(tid + "#")})
    lines: list[str] = [
        GENERATED_HEADER, f"# Findings: {tid}", "", stamp.rstrip(), "",
        "## Requirements",
    ]
    lines += _bullets([_cell(r.get("text", "")) for r in _arr(doc, "requirements")],
                      _EMPTY % "需求记录")
    lines += [
        "", "## Findings",
        _md_table(["id", "text", "source", "tags"],
                  [[f.get("id"), f.get("text"), f.get("source"), f.get("tags", [])]
                   for f in _arr(doc, "findings")]),
        "", "## 📚 必要知识储备对齐记录（Knowledge Base Alignment）",
        _table(["知识源", "定位(路径/URL)", "是否已消费", "结论落点(本文件段落)"],
               [[k.get("name"), k.get("loc"), k.get("consumed"), k.get("landing")]
                for k in _arr(doc, "knowledge")], _EMPTY % "知识对齐记录"),
        "", "## Research Findings",
    ]
    research_lines = [f"{_cell(x.get('claim', ''))} — {_cell(x.get('source', ''))}".rstrip(" —")
                      for x in _arr(doc, "research")]
    research_lines += [f"{_cell(x.get('text', ''))} — {_cell(x.get('source', ''))}".rstrip(" —")
                       for x in _arr(doc, "findings")]
    lines += _bullets(research_lines, _EMPTY % "调研发现")
    lines += [
        "", "## Technical Decisions",
        _table(["Decision", "Rationale"],
               [[d.get("decision"), d.get("rationale")] for d in _arr(doc, "decisions")],
               _EMPTY % "技术决策"),
        "", "## Issues Encountered",
        _table(["Issue", "Resolution"],
               [[i.get("issue"), i.get("resolution")] for i in _arr(doc, "issues")],
               _EMPTY % "问题记录"),
        "", "## Resources",
    ]
    lines += _bullets([_cell(r.get("locator", "")) for r in _arr(doc, "resources")],
                      _EMPTY % "资源引用")
    lines += ["", "## Visual/Browser Findings"]
    lines += _bullets([f"{_cell(v.get('finding', ''))} — {_cell(v.get('source', ''))}".rstrip(" —")
                       for v in _arr(doc, "visual")],
                      _EMPTY % "多模态发现——未产生截图/PDF/网页证据")
    lines += ["", "---", "## 本任务 tag 倒排引用",
              "\n".join(f"- {ref}" for ref in local_refs) or f"- {_EMPTY % 'tag 引用'}", ""]
    return "\n".join(lines)


def _render_verification(doc: dict[str, Any], tid: str, stamp: str) -> str:
    """重建 verification.md：保留 VC 表，补 Goal/Phase Gates/知识符合/质量门控/Goal Gate/交叉验证/5Q。

    What: 对象段（goal_verdict/quality_gates/outcome）为空时不输出对应明细，仅给显式占位。
    Why: 「终验全派生」要求这些判定面可机读；模板锚 `## Goal Gate` / `## Phase Gates` /
          `## 5-Question Reboot Check` 必须逐字保留，供终验脚本与人工恢复消费。
    """
    lines: list[str] = [
        GENERATED_HEADER, f"# Verification: {tid}", "", stamp.rstrip(), "",
        "## Goal (1 sentence)",
    ]
    lines += _bullets([_cell(g.get("text", "")) for g in _arr(doc, "goals")], _EMPTY % "Goal 语句")
    verdict = _obj(doc, "goal_verdict")
    if verdict:
        lines += ["", _kv_table(verdict, ("goal", "verdict", "evidence", "unresolved", "excluded", "next"))]
        # [2026-12-03 task-gate-fix-20261203-a/A-6] What: 修复缺陷12/I12：LANE-L0 全量终验摘要在 JSON render 下无专用字段：
        #   逐字段渲染 goal_verdict（含 result/summary/detail/message/outcome 等 _kv_table 未列字段），
        #   并补一行行首 `Total:` 判定锚；evidence 自身含 Total: 时字段行原样保留其文本。
        # Why: check-complete.sh LANE-L0 ① 只认 verification.md 的「全量终验」+行首 `Total:`+`FAIL=N`；
        #   原 render 仅把 evidence 塞进表格单元格（行首不锚、无 FAIL=N），JSON 作者必须知道隐式门控暗号
        #   才能让派生视图过门；新增专块让一次 JSON 写入即产出门可消费的终验摘要。
        #   无 Total 证据时不伪造统计锚（避免误放行/误拦既有有效 Total 行），改输出显式缺失说明；
        #   空 goal_verdict 不进入本分支，存量计划派生视图逐字节不变。
        lines += ["", "## 全量终验摘要（Goal Verdict）"]
        # 所有字段（含 result/verdict 等门侧等价摘要未覆盖者）都参与锚行提取，逐字段渲染不遗漏。
        _gv_blob = "\n".join(_cell(_v) for _v in verdict.values())
        _gv_total = re.search(r"Total\s*:\s*([^\r\n]+)", _gv_blob)
        _gv_fail = re.search(r"FAIL\s*=\s*(\d+)", _gv_blob) or re.search(r"(\d+)\s*FAIL\b", _gv_blob, re.I)
        if _gv_total:
            # 锚行置于字段行之前：即使 evidence 多行内含 Total:，门取的 head -1 仍是本行。
            _gv_seg = _gv_total.group(1).strip()
            if _gv_fail and not re.search(r"FAIL\s*=\s*\d+", _gv_seg):
                _gv_seg += f" / FAIL={_gv_fail.group(1)}"
            lines += [f"Total: {_gv_seg}"]
        elif _gv_fail and int(_gv_fail.group(1)) > 0:
            lines += [f"Total: 未提供统计明细 / FAIL={_gv_fail.group(1)}"]
        else:
            lines += ["- 未提供全量终验统计明细（goal_verdict 无 Total 证据；须补 fresh-run 摘要）"]
        lines += [f"- {_k}: {_cell(_v)}" for _k, _v in verdict.items()]
    lines += [
        "", "---", "## Verification Contract（VC 状态与判据）",
        _md_table(["id", "status", "criterion", "command", "evidence", "tags"],
                  [[v.get("id"), v.get("status"), v.get("criterion"), v.get("command"),
                    v.get("evidence"), v.get("tags", [])] for v in _arr(doc, "vcs")]),
        # [2026-11-25 task-output-example-contract] What: verification 视图附 Rule 113 示例对照指引 + 已登记示例索引。
        # Why: VC 只判「可验证」，用户投诉的是「看不到产出长什么样」；验收时须能直接对照示例，禁仅凭退出码放行。
        "", "> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。",
        "", "**本计划已登记输出示例**：" + (", ".join(
            f"{ex.get('id')}（{ex.get('deliverable')} / {ex.get('format')} → {', '.join(str(x) for x in ex.get('vc_refs', []))}）"
            for ex in _arr(doc, "output_examples")
        ) if _arr(doc, "output_examples") else "（无 —— 若无格式交付物请写 none-justified 理由）"),
        "", "## Phase Gates",
        _table(["Goal", "Depends on", "Done when", "Checks", "Status"],
               [[pg.get("goal"), pg.get("depends", []), pg.get("done_when"),
                 pg.get("checks", []), pg.get("status")] for pg in _arr(doc, "phase_gates")],
               _EMPTY % "Phase Gates 记录"),
        "", "## 📚 必要知识储备符合性核验（终验项）",
        _table(["必读知识源", "核验方式(交付物对照点)", "结论(符合/偏离+说明)"],
               [[kc.get("item"), "-", kc.get("status")] for kc in _arr(doc, "knowledge_compliance")],
               _EMPTY % "知识符合性记录"),
    ]
    quality = _obj(doc, "quality_gates")
    lines += ["", "## 委派统计复验（Rule 25.4）"]
    lines += _bullets([f"**机器统计复验:** {_cell(quality['delegation_reverify'])}"]
                      if quality.get("delegation_reverify") else [], _EMPTY % "委派复验记录")
    lines += ["", "## 质量门控统计（Rule 26）"]
    lines += _bullets([f"**质量门控:** {_cell(quality['quality_control'])}"]
                      if quality.get("quality_control") else [], _EMPTY % "质量门控记录")
    outcome = _obj(doc, "outcome")
    lines += ["", "## Goal Gate (终验，所有 phase complete 后执行)"]
    if outcome:
        lines += [f"outcome: {_cell(outcome.get('result', ''))}"]
        if outcome.get("blocked_reason"):
            lines += [f"blocked_reason: {_cell(outcome['blocked_reason'])}"]
        # [2026-12-03 task-gate-fix-20261203-a/A-4] What: Goal Gate 段追加一行终验回执摘要：
        #   rc=0 显示门名/时间，rc!=0 或 forced 显示"未经终验（forced）"。
        # Why: 状态 JSON 有 verified 但派生视图不显示时，读 task_plan/verification 的人仍会把
        #   强制写入当成正常完成；回执必须在人读的终验面上同样可见。
        verified = outcome.get("verified")
        if isinstance(verified, dict):
            if verified.get("rc") == 0:
                lines += [f"verified: check-complete rc=0 @{_cell(verified.get('at', ''))}"]
            else:
                lines += ["verified: 未经终验（forced）"]
    else:
        lines += [f"- {_EMPTY % 'Goal Gate 记录'}"]
    lines += [
        "", "---", "## 交叉验证记录（Rule 108）",
        _table(["验证对象", "机械面路径（命令+结果）", "语义面路径（复检体+结论）", "判定（一致/分歧→108.4 处置）"],
               [[cc.get("item"), cc.get("method"), cc.get("result"), "-"]
                for cc in _arr(doc, "cross_checks")], _EMPTY % "交叉验证记录"),
        "", "## 5-Question Reboot Check",
        _table(["#", "Question", "Answer (fill on resume)"],
               [[i, q.get("question"), q.get("answer")]
                for i, q in enumerate(_arr(doc, "reboot5q"), 1)], _EMPTY % "5Q 记录"),
    ]
    # [2026-11-26 task-spec-consumption-chain S3] What: verification.md 尾部追加
    #   「基线-产物逐条核验表（Rule 84.15）」：仅存在 SPEC-* 行时生成；观测取 observed、
    #   结论取 result，空值显式写「待终验」，证据锚取基线 anchor。
    # Why: 规范不消费的根因是「判定式只写在计划里、派发与终验均无逐条回执」；
    #   该表把每条 SPEC 的判定式、校验命令、观测与结论落在终验视图，供 Rule 84.15 逐条核验。
    _spec_rows = [x for x in _arr(doc, "spec_baseline")
                  if isinstance(x, dict) and str(x.get("id") or "").startswith("SPEC-")]
    if _spec_rows:
        lines += ["", "## 基线-产物逐条核验表（Rule 84.15）",
                  _table(["spec_id", "双向判定式", "校验命令", "观测", "证据锚(path:line 或回执)", "结论"],
                         [[x.get("id"), x.get("rule"), x.get("check"),
                           _cell(x.get("observed")).strip() or "待终验",
                           x.get("anchor"),
                           _cell(x.get("result")).strip() or "待终验"]
                          for x in _spec_rows], _EMPTY % "基线核验记录")]
    return "\n".join(lines) + "\n"


def cmd_render(args: argparse.Namespace) -> int:
    """从权威源生成 4 个 MD 视图（保留既有文件名以兼容 hook），全部原子写。

    [2026-11-22 task-jsonderive-deploy-20261122] What: 4 视图全量重建模板语义段（原仅 4 张简表）。
    Why: 视图只读派生，Agent/人不得直接编辑；每次 render 全量覆盖，杜绝 JSON 与 MD 漂移，
         同时让 evidence-anchor / 3file-gate / context-hygiene / plan-dispatch 等机器门可消费稳定锚。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    try:
        idx = read_tag_index(plan)
    except PlanctlError:
        idx = {}  # 索引损坏不影响视图生成（状态文件仍是权威源），但不吞掉写入错误
    tid = doc["task_id"]
    stamp = f"- task_id: `{tid}`\n- 时间: created_at={doc.get('created_at','')} / updated_at={doc.get('updated_at','')}\n"
    # [2026-11-22 task-jsonderive-deploy-20261122 C-2 修复] What: meta 行改行首裸格式（无反引号）。
    # Why: check-3file-gate/check-complete/check-plan-dispatch/check-tier-consistency 等门以
    #       `plan_tier: mini`/`execution_lane: L0` 裸子串或行首锚 grep；反引号包裹使匹配全部落空
    #       → L0/mini 门控静默失效（CR-1 C-2）。原行为=反引号列表行，删除。
    # [2026-12-02 task-tpi-p0-fixes] 模板身份必须进派生视图；门控不再靠散文猜 l0-lite。
    _tt = doc.get("template_type")
    _tr = doc.get("template_ref")
    meta_lines = [f"plan_tier: {doc['plan_tier']}",
                  f"execution_lane: {doc['execution_lane']}",
                  "schema_version: " + str(doc["schema_version"])]
    if _tr:
        meta_lines.insert(0, f"template_ref: {_tr}")
    if _tt:
        meta_lines.insert(0, f"template_type: {_tt}")
    meta = "\n".join(meta_lines) + "\n"
    top_tags = ", ".join(doc.get("tags") or []) or "（无）"

    views: dict[str, str] = {
        "task_plan.md": _render_task_plan(doc, tid, stamp, meta, top_tags, idx),
        "progress.md": _render_progress(doc, tid, stamp),
        "verification.md": _render_verification(doc, tid, stamp),
        "findings.md": _render_findings(doc, tid, stamp, idx),
    }

    written = []
    for name in VIEW_NAMES:
        atomic_write(plan / name, views[name])
        written.append(str(plan / name))
    # [2026-12-03 task-stop-causes-20261203] 视图落盘后证据面才完整（progress.md 里的
    # [recheck]/[recall-final] 等标记刚可见）。此时重算 next_step，若变化则回写权威源并重渲染
    # task_plan.md，避免“下一步”滞后一轮、指回已完成的步骤。
    _fresh_next = derive_next_step(doc, plan)
    if _fresh_next != str(doc.get("next_step") or ""):
        doc["next_step"] = _fresh_next
        atomic_write(plan / "task_plan.md", _render_task_plan(doc, tid, stamp, meta, top_tags, idx))
        try:
            commit_state(plan, doc, backup=False, touch=False)
        except PlanctlError as _e:
            print(f"[render] WARN next_step 回写跳过（写前校验未过）: {_e}", file=sys.stderr)
    emit({"rendered": written, "updated_at": doc.get("updated_at", "")})
    return 0


def cmd_backup(args: argparse.Namespace) -> int:
    """手动备份当前权威源（不改变状态内容）。"""
    plan = check_plan_dir(args.plan_dir)
    read_state(plan)  # 确认源可读
    bak = backup_state(plan)
    if bak is None:
        raise PlanctlError("无 plan-state.json 可备份")
    emit({"backup": str(bak), "history_count": len(list_backups(plan))})
    return 0


def cmd_restore(args: argparse.Namespace) -> int:
    """从 .history 恢复；--version N 为 history 的 1-based 序号（默认 1=最近一次）。"""
    plan = check_plan_dir(args.plan_dir)
    backups = list_backups(plan)
    if not backups:
        raise PlanctlError(".history/ 无可用备份")
    version = args.version if args.version is not None else 1
    if version < 1 or version > len(backups):
        raise PlanctlError(f"--version {version} 越界（可用 1..{len(backups)}）")
    chosen = backups[version - 1]
    payload = chosen.read_bytes()
    try:
        restored = json.loads(payload.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise PlanctlError(f"备份文件非法 JSON，拒绝恢复: {chosen}: {exc}") from exc
    errors = validate_state(restored)
    if errors:
        raise PlanctlError("备份内容校验失败，拒绝恢复: " + " | ".join(errors[:6]))
    # 恢复自身也可回滚：先把当前（可能已损坏的）状态做一次备份，再原子替换。
    backup_state(plan)
    atomic_write(state_path(plan), payload)
    emit({"restored_from": str(chosen), "task_id": restored.get("task_id")})
    return 0


def cmd_history(args: argparse.Namespace) -> int:
    """列出可用备份版本（newest first，index 供 restore --version 使用）。"""
    plan = check_plan_dir(args.plan_dir)
    versions = []
    for i, p in enumerate(list_backups(plan), start=1):
        st = p.stat()
        versions.append({"index": i, "file": p.name, "path": str(p),
                         "size": st.st_size,
                         "mtime": dt.datetime.fromtimestamp(st.st_mtime, dt.timezone.utc)
                         .isoformat(timespec="seconds")})
    emit({"count": len(versions), "versions": versions})
    return 0


# ─────────────────────────────────────────────────────────────────────────────
# 机器门 check
# ─────────────────────────────────────────────────────────────────────────────

VACUOUS_HEADS = {"true", ":", "echo", "printf", "cat", "ok", "0"}
ISO_IN_FILE_RE = re.compile(r"\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}")


def is_vacuous_command(command: str) -> bool:
    """静态判 VC 命令是否真空，移植 check-vc-nonvacuous.sh 的字面集口径（读 JSON 而非正则扫 MD）。

    WHY：管道尾段决定退出码（`echo x | grep -q y f` 有判定力），语句边界 ;/& 逐句独立；
    剥变量赋值与 env 前缀后取 head 的 basename。任一语句尾段有真实命令 → 整链非真空。
    不可判定形态（wrapper/命令替换）一律放行 fail-open，避免误伤合法命令。
    """
    cmd = command.replace("`", "").strip()
    if not cmd:
        return True
    for statement in re.split(r"[;&]", cmd):
        statement = statement.strip()
        if not statement:
            continue
        segments = statement.split("|")
        last = segments[-1].strip()
        if not last:
            continue
        words = last.split()
        i = 0
        while i < len(words) and "=" in words[i] and not words[i].startswith("="):
            i += 1
        if i == len(words):
            continue  # 纯赋值段
        head = words[i].rsplit("/", 1)[-1]
        if head == "env":
            i += 1
            while i < len(words) and "=" in words[i] and not words[i].startswith("="):
                i += 1
            if i == len(words):
                continue
            head = words[i].rsplit("/", 1)[-1]
        if head == "cat":
            # cat 仅当无参数或全部参数为 /dev/null 时真空
            if all(w == "/dev/null" for w in words[i + 1:]):
                continue
            return False
        if head not in VACUOUS_HEADS:
            return False  # grep/test/diff 等真实判定命令
    return True


def check_vc_nonvacuous(doc: dict[str, Any], plan_dir: Path) -> tuple[bool, str]:
    """vc-nonvacuous：所有 vcs[].command 均须有静态判定力。"""
    vcs = doc["vcs"]
    if not vcs:
        return True, "无 vcs 条目（SKIP 无判定面）"
    bad = [v.get("id", "?") for v in vcs if is_vacuous_command(str(v.get("command", "")))]
    if bad:
        return False, f"{len(bad)}/{len(vcs)} 条 VC 命令真空: {', '.join(map(str, bad))}"
    return True, f"{len(vcs)} 条 VC 命令均有判定力"


def check_rvc(doc: dict[str, Any], plan_dir: Path) -> tuple[bool, str]:
    """rvc：每条 R 至少 1 个 VC，每个 VC 被某 R.vc 或某 phase.v_checks 引用。"""
    vcs = doc["vcs"]
    reqs = doc["requirements"]
    if not reqs and not vcs:
        return True, "无 requirements/vcs 条目（SKIP 无判定面）"
    vids = {str(v.get("id")) for v in vcs}
    problems: list[str] = []
    referenced: set[str] = set()
    for r in reqs:
        refs = [str(x) for x in r.get("vc", [])]
        if not refs:
            problems.append(f"{r.get('id')} 无 VC 映射")
        for ref in refs:
            if ref not in vids:
                problems.append(f"{r.get('id')} 引用不存在的 VC: {ref}")
            else:
                referenced.add(ref)
    for p in doc["phases"]:
        for ref in p.get("v_checks", []):
            if str(ref) in vids:
                referenced.add(str(ref))
    for vid in sorted(vids - referenced):
        problems.append(f"VC:{vid} 无 R/phase 引用")
    if problems:
        return False, f"覆盖缺口 {len(problems)} 项: " + "; ".join(problems[:8])
    return True, f"R={len(reqs)} VC={len(vcs)} 双向覆盖完整"


def check_audit(doc: dict[str, Any], plan_dir: Path) -> tuple[bool, str]:
    """audit：先做无进展止损（两种触发→FAIL 并上报），再判末段形态。

    [2026-11-21 task-audit-rework-cap-20261121] 原行为=仅校验末轮 APPROVED 且 0C/0I；
    新增 no_progress 判定置于其后、原末段判定之前，且末轮 APPROVED 一律跳过（收敛不误伤）。
    [2026-11-23 task-planner-lean 修3] 第二触发=累计 REJECTED≥4（key 逐轮换但反复打回），
    与 NO_PROGRESS_STREAK_3 并列上报，各自独立 token 便于机器门与日志区分。
    """
    audits = doc["audits"]
    if not audits:
        return False, "无 audit 记录（末轮审计缺失）"
    no_progress, details, trigger = audit_no_progress(audits)
    if no_progress:
        if trigger == "CUMULATIVE_REJECTED_4":
            return (False, "CUMULATIVE_REJECTED_4 ESCALATE_USER_DECISION_REQUIRED "
                           f"<details: {details}>（累计 4+ 轮 REJECTED 且末轮未 APPROVED，"
                           "同一计划反复打回=真无进展，禁止继续自动派发同类修复，"
                           "改走 decision-arbiter/AskUser 上报）")
        return (False, "NO_PROGRESS_STREAK_3 ESCALATE_USER_DECISION_REQUIRED "
                       f"<details: {details}>（连续 3 轮 REJECTED 开放 C/I key 集完全相同，"
                       "禁止继续自动派发同类修复，改走 decision-arbiter/AskUser 上报）")
    last = max(audits, key=lambda a: a.get("round", 0))
    rnd = last.get("round")
    if last.get("verdict") != "APPROVED":
        return False, f"末轮 R{rnd} verdict={last.get('verdict')}（须 APPROVED）"
    counts = last.get("counts", {})
    c, i = counts.get("C"), counts.get("I")
    if c != 0 or i != 0:
        return False, f"末轮 R{rnd} counts C={c} I={i}（须 0C/0I）"
    return True, f"末轮 R{rnd} APPROVED 0C/0I"


def check_evidence(doc: dict[str, Any], plan_dir: Path) -> tuple[bool, str]:
    """evidence：evidence 路径存在且文件头含 VC 编号 + ISO8601；空 evidence 记 SKIP 不计 FAIL。"""
    problems: list[str] = []
    checked = skipped = 0
    for v in doc["vcs"]:
        evidence = str(v.get("evidence", "")).strip()
        if not evidence:
            skipped += 1
            continue
        checked += 1
        vc_id = str(v.get("id", ""))
        path = Path(evidence)
        if not path.is_absolute():
            path = plan_dir / path
        if not path.is_file():
            problems.append(f"{vc_id} evidence 文件不存在: {path}")
            continue
        try:
            head = path.read_text(encoding="utf-8", errors="replace")[:4096]
        except OSError as exc:
            problems.append(f"{vc_id} evidence 不可读: {exc}")
            continue
        if vc_id and vc_id not in head:
            problems.append(f"{vc_id} evidence 文件头缺 VC 编号")
        if not ISO_IN_FILE_RE.search(head):
            problems.append(f"{vc_id} evidence 文件头缺 ISO8601 时间戳")
    if problems:
        return False, f"证据缺口 {len(problems)} 项: " + "; ".join(problems[:8])
    return True, f"{checked} 条证据合格 / {skipped} 条空证据 SKIP"


CHECKS: dict[str, Callable[[dict[str, Any], Path], tuple[bool, str]]] = {
    "vc-nonvacuous": check_vc_nonvacuous,
    "rvc": check_rvc,
    "audit": check_audit,
    "evidence": check_evidence,
}


def cmd_check(args: argparse.Namespace) -> int:
    """机器门统一入口：stdout 单行 PLANCTL CHECK <name>: PASS|FAIL <reason>。"""
    name = args.name
    try:
        plan = check_plan_dir(args.plan_dir)
        doc = read_state(plan)
        require_valid(doc)
    except PlanctlError as exc:
        print(f"PLANCTL CHECK {name}: FAIL 输入异常: {exc}")
        print(f"planctl: {exc}", file=sys.stderr)
        return 2
    ok, reason = CHECKS[name](doc, plan)
    print(f"PLANCTL CHECK {name}: {'PASS' if ok else 'FAIL'} {reason}")
    return 0 if ok else 1


def cmd_spec_brief(args: argparse.Namespace) -> int:
    """输出可原样塞进派发 prompt 的「规范携带块」（Rule 22.4e）。

    [2026-11-26 task-spec-consumption-chain S3] What: 按 --sunit 过滤 spec_baseline 中的
      SPEC-* 行，打印固定头/逐行判定式+锚+sha 前 8 位/固定回执尾；无适用行打印显式 none。
    Why: 规范携带块必须逐字注入执行体且禁改写，若靠 Agent 手抄会丢判定式；
      由 CLI 从唯一权威源生成并固定文案，才能堵住「计划里有规范、执行体没看到」的断点。
      空 applies 视为不限定单元（存量行无该字段，丢规范比多带一条更危险）。
    [2026-11-26 task-source-registry] 也输出 disposition=must 的源条目（按 dimension 分组）。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    require_valid(doc)
    sunit = str(args.sunit or "all").strip() or "all"
    # [2026-11-26 task-source-registry] must 源条目分组输出
    must_items = []
    for item in _arr(doc, "spec_baseline"):
        disp = item.get("disposition", "pending")
        if disp != "must":
            continue
        # include if applies matches sunit or no applies
        applies = str(item.get("applies") or "").strip()
        if sunit.lower() != "all":
            tokens = {t.strip() for t in applies.split(",") if t.strip()}
            if tokens and not (tokens & {"all", "*", sunit}):
                continue
        must_items.append(item)
    rows: list[str] = []
    for item in _arr(doc, "spec_baseline"):
        sid = str(item.get("id") or "")
        if not sid.startswith("SPEC-"):
            continue
        if sunit.lower() != "all":
            tokens = {t.strip() for t in str(item.get("applies") or "").split(",") if t.strip()}
            if tokens and not (tokens & {"all", "*", sunit}):
                continue
        rule = _cell(item.get("rule")).replace("\n", " ")
        anchor = _cell(item.get("anchor"))
        sha8 = _cell(item.get("sha"))[:8]
        rows.append(f"{sid} {rule} ｜源 {anchor} sha:{sha8}")
    print("【规范携带块｜Rule 22.4e｜CLI 生成，禁改写/转译】")
    if rows:
        for row in rows:
            print(row)
    else:
        print("spec_baseline:none(经 spec-scan 确认)")
    if must_items:
        # group by dimension/spec_kind
        groups: dict[str, list[dict[str, Any]]] = {}
        for it in must_items:
            dim = str(it.get("dimension") or it.get("kind") or "unknown")
            groups.setdefault(dim, []).append(it)
        print("\n【必须保留的源基线条目（disposition=must）】")
        for dim in sorted(groups.keys()):
            print(f"## dimension={dim}")
            for it in groups[dim]:
                aid = str(it.get("id") or "")
                anc = _cell(it.get("anchor"))
                verb = _cell(it.get("verbatim"))
                print(f"- {aid} | anchor={anc} | {verb}")
    print("回执必须含逐条核验表：`SPEC-<nn> | 观测:… | PASS`；缺表=本单元不成立。")
    return 0


# ── spec-scan：规范候选扫描（2026-11-26 task-spec-consumption-chain S4）────────
# What: 从项目指令正文、约定规范目录、计划模板、项目技能、需求文本、产物资产六个来源
#       收集「实际存在的规范文件」，输出稳定排序候选；--write 时把候选登记为 spec_baseline
#       的 SRC-* 行、sidecar 与 findings 收据（先删后写，保证幂等）。
# Why: 规范散落在仓库多个位置，Agent 手抄会漏；把发现逻辑收口到 CLI + 权威源，
#       spec-brief/机器门才能消费同一份稳定事实（Rule 22.4e）。

_SPEC_TOKEN_RE = re.compile(r"(?<![A-Za-z0-9_./-])(?:\./)?(?:[A-Za-z0-9_.@-]+/)*[A-Za-z0-9_.@-]+\.[A-Za-z0-9]{1,8}")
_SPEC_CONVENTION_DIRS = ("docs/standards", ".zcode/specs", "openspec/specs", "standards")
_SPEC_TEMPLATE_DIRS = (".zcode/plan-templates", ".claude/plan-templates")
_SPEC_SKILL_GLOBS = (".zcode/skills/*/SKILL.md", ".claude/skills/*/SKILL.md")
_SPEC_ASSET_PATTERNS = ("bible*", "canon*", "continuity*", "*-map.*", "*registry*")
_SPEC_CAPS = {"agents-path": 20, "skill": 30, "requirement": 20, "asset": 20}
_SPEC_RECEIPT_ID = "F-SPEC-SCAN"


def _spec_infer_project_root(plan_dir: Path) -> Path:
    """向上走查含 AGENTS.md / CLAUDE.md / .git 的祖先作为项目根；兜底 plan-dir 父目录。"""
    for p in (plan_dir, *plan_dir.parents):
        if any((p / marker).exists() for marker in ("AGENTS.md", "CLAUDE.md", ".git")):
            return p
    return plan_dir.parent


def _spec_rel(path: Path, project_root: Path) -> str:
    """路径相对项目根的统一 POSIX 表示；根外路径保留原样，避免丢可追溯性。"""
    try:
        rel = os.path.relpath(str(path), str(project_root))
    except ValueError:  # 跨盘符（Windows）等不可相对化场景
        return str(path)
    if rel == ".." or rel.startswith(".." + os.sep):
        return str(path)
    return Path(rel).as_posix()


def _spec_sha12(path: Path) -> str:
    """文件 sha256 前 12 位；分块读避免大文件一次性入内存，读失败返回空串（显式可见）。"""
    digest = hashlib.sha256()
    try:
        with path.open("rb") as fh:
            for chunk in iter(lambda: fh.read(65536), b""):
                digest.update(chunk)
    except OSError:
        return ""
    return digest.hexdigest()[:12]


def _dedup(seq: list[str]) -> list[str]:
    """按首次出现去重（保序），用于路径 token 上限裁剪前的稳定归一。"""
    seen: set[str] = set()
    out: list[str] = []
    for item in seq:
        if item not in seen:
            seen.add(item)
            out.append(item)
    return out


def _spec_tokens(text: str, project_root: Path, plan_dir: Path) -> list[str]:
    """从正文抽「带扩展名的路径 token」并只保留实际存在者；URL 与不存在路径一律不算。"""
    out: list[str] = []
    for match in _SPEC_TOKEN_RE.finditer(text or ""):
        token = match.group(0).rstrip(".,;:")
        if not token or "://" in token:
            continue
        raw = Path(token)
        probe = raw if raw.is_absolute() else project_root / token
        if not probe.exists():
            alt = plan_dir / token
            if not alt.exists():
                continue
            probe = alt
        out.append(_spec_rel(probe.resolve(), project_root))
    return _dedup(out)


def _spec_add(found: dict[str, dict[str, Any]], rel: str, cls: str, origin: str,
              project_root: Path, source: Path) -> None:
    """按路径去重写入候选；同路径 must 覆盖 ref，同级先到先得（配合源顺序保证确定性）。"""
    if not rel:
        return
    rank = 0 if cls == "must" else 1
    prev = found.get(rel)
    if prev is not None and rank >= (0 if prev["cls"] == "must" else 1):
        return
    found[rel] = {"path": rel, "cls": cls, "origin": origin, "sha": _spec_sha12(source)}


def _spec_scan_candidates(project_root: Path, plan: Path, doc: dict[str, Any],
                          scope_raw: str) -> list[dict[str, Any]]:
    """六源收集；源①先于②③...，最终统一按 (must 前 ref 后, 路径字典序) 排序编号。"""
    found: dict[str, dict[str, Any]] = {}
    # ① 项目指令文件（must）+ 正文中存在的路径 token（ref）
    for name in ("AGENTS.md", "CLAUDE.md"):
        p = project_root / name
        if not p.is_file():
            continue
        _spec_add(found, name, "must", "agents", project_root, p)
        for rel in _spec_tokens(p.read_text(encoding="utf-8", errors="replace"),
                                project_root, plan)[:_SPEC_CAPS["agents-path"]]:
            probe = project_root / rel
            _spec_add(found, rel, "ref", "agents-path", project_root,
                      probe if probe.is_file() else plan / rel)
    # ② 约定规范目录：目录存在才扫其顶层 *.md（must）
    for d in _SPEC_CONVENTION_DIRS:
        base = project_root / d
        if base.is_dir():
            for p in sorted(base.glob("*.md")):
                _spec_add(found, _spec_rel(p, project_root), "must", "convention", project_root, p)
    # ③ 项目级计划模板目录（ref）
    for d in _SPEC_TEMPLATE_DIRS:
        base = project_root / d
        if base.is_dir():
            for p in sorted(list(base.glob("*.md")) + list(base.glob("*.template.json"))):
                _spec_add(found, _spec_rel(p, project_root), "ref", "template", project_root, p)
    # ④ 项目级技能（ref，上限 30）
    skills: list[Path] = []
    for pattern in _SPEC_SKILL_GLOBS:
        skills.extend(project_root.glob(pattern))
    for p in sorted(set(skills), key=lambda x: _spec_rel(x, project_root))[:_SPEC_CAPS["skill"]]:
        _spec_add(found, _spec_rel(p, project_root), "ref", "skill", project_root, p)
    # ⑤ 需求行文本中存在的路径 token（must，上限 20）
    req_tokens: list[str] = []
    for item in _arr(doc, "requirements"):
        req_tokens.extend(_spec_tokens(str(item.get("text") or ""), project_root, plan))
    for rel in _dedup(req_tokens)[:_SPEC_CAPS["requirement"]]:
        probe = project_root / rel
        _spec_add(found, rel, "must", "requirement", project_root,
                  probe if probe.is_file() else plan / rel)
    # ⑥ --scope（及 scope_limits）路径向上祖先 ≤3 层的设定资产（must，上限 20）
    scopes = [s.strip() for s in str(scope_raw or "").split(",") if s.strip()]
    for item in _arr(doc, "scope_limits"):
        for key in ("allow", "deny"):
            vals = item.get(key)
            if isinstance(vals, list):
                scopes.extend(str(v).strip() for v in vals if str(v).strip())
    assets: list[Path] = []
    for raw in scopes:
        rp = Path(raw)
        if rp.is_absolute():
            base = rp
        elif (project_root / raw).exists() or not (plan / raw).exists():
            base = project_root / raw
        else:
            base = plan / raw
        if base.is_file():
            base = base.parent
        for d in (base, base.parent, base.parent.parent):
            if not d.is_dir():
                continue
            for child in d.iterdir():
                if child.is_file() and any(fnmatch.fnmatch(child.name, pat)
                                           for pat in _SPEC_ASSET_PATTERNS):
                    assets.append(child)
                elif child.is_dir() and child.name == "cards":
                    assets.extend(p for p in child.iterdir() if p.is_file())
    for p in sorted(set(assets), key=lambda x: _spec_rel(x, project_root))[:_SPEC_CAPS["asset"]]:
        _spec_add(found, _spec_rel(p, project_root), "must", "asset", project_root, p)
    ordered = sorted(found.values(), key=lambda c: (0 if c["cls"] == "must" else 1, c["path"]))
    for i, cand in enumerate(ordered, 1):
        cand["id"] = f"SRC-{i}"
    return ordered


# ── spec-scan 维度归纳（2026-11-26 task-spec-registry-generalization S4）──────────
# What: 从种子注册表 <skill>/config/spec-registry.tsv 与项目级 <project-root>/.spec-registry.tsv
#       的 dimension 行「别名关键词」列对候选 path/basename/内容头做子串匹配，标注 suggest_dims。
# Why: 维度词表已外置注册表，scan 与门必须同源；只报候选不提示维度仍需 Agent 手工对照词表，
#       归纳命中把可审查的候选维度输入送到计划期 SPEC 覆盖，避免把维度重新封闭编码进 CLI。
# 实现边界：标准库按 TAB 切 5 列（与 check-spec-baseline.sh 的 load_spec_registry 同口径）；
#       缺文件/坏行只跳过归纳，不改变候选扫描与既有回执语义。

_SPEC_DIM_HEAD_CHARS = 2000
_SPEC_SEED_REGISTRY = SKILL_DIR / "config" / "spec-registry.tsv"


def _spec_head_text(path: Path) -> str:
    """候选内容前 2000 字符；二进制（NUL/非 UTF-8）与读失败一律空串，避免噪声误命中。

    UTF-8 单字最多 4 字节，先按 4 倍字节读取再截字符，避免中文文档在第 667 字左右被截断；
    读取窗口末端可能切断多字节序列，回退最多 3 字节再失败才判为非文本。
    """
    try:
        with path.open("rb") as fh:
            raw = fh.read(_SPEC_DIM_HEAD_CHARS * 4)
    except OSError:
        return ""
    if b"\x00" in raw:
        return ""
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        for trim in range(1, 4):
            try:
                text = raw[:-trim].decode("utf-8")
                break
            except UnicodeDecodeError:
                continue
        else:
            return ""
    return text[:_SPEC_DIM_HEAD_CHARS]


def _infer_dims(path: str, content_head: str, project_root: Path | None = None) -> list[str]:
    """注册表 dimension 行别名归纳候选维度 id；先种子后项目级，按首次命中去重保序。

    project_root 缺省用模块 REPO_ROOT（与直接调用两参签名兼容）；扫描时由 cmd_spec_scan
    传入实际 --project-root，保证项目级声明随被扫项目走而非随工具安装位置走。
    """
    haystack = f"{path}\n{os.path.basename(str(path))}\n{content_head}".casefold()
    sources = (_SPEC_SEED_REGISTRY, (project_root or REPO_ROOT) / ".spec-registry.tsv")
    dims: list[str] = []
    seen: set[str] = set()
    for src in sources:
        try:
            lines = src.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue
        for line in lines:
            if not line or line.lstrip().startswith("#"):
                continue
            cols = line.split("\t")
            if len(cols) != 5 or cols[0] != "dimension":
                continue
            dim_id = cols[1].strip()
            if not dim_id or dim_id in seen:
                continue
            aliases = [a.strip().casefold() for a in cols[3].split("|") if a.strip()]
            if any(alias in haystack for alias in aliases):
                seen.add(dim_id)
                dims.append(dim_id)
    return dims


def _spec_suggested(entry: dict[str, Any]) -> list[str]:
    """兼容旧 sidecar：无 suggest_dims（或类型异常）=归纳集为空，不报错、不猜值。"""
    raw = entry.get("suggest_dims")
    if not isinstance(raw, list):
        return []
    return _dedup([str(x) for x in raw if str(x)])




def cmd_disposition(args: argparse.Namespace) -> int:
    """设置 spec_baseline 条目的 disposition（must|na）。

    [2026-11-26 task-source-registry] What: 按 anchor/id 精确定位 spec_baseline 条目，
      写 disposition=must 或 disposition=na+fallback_reason。
    Why: 源注册表扫描出的候选默认 pending，必须有显式处置动作才能通过 source-gate。
    [2026-11-26 task-research-channels-20261126 P6 收口修复] What: disposition 同时生成/替换
      C4/C5/C8 消费的约定处置行（must→SPEC-n, na→NA-n），携带 src/rule/applies/result/cls 等字段；
      同一 src 原位替换防重复；emit 回传 marker_id。
    Why: cmd_disposition 原仅写 disposition/fallback_reason，spec-baseline 门实际消费 SPEC-<n>/NA-<n>
      行字段，导致处置后 C4/C5/C8 仍不满足（集成缺口）。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    require_valid(doc)
    target = str(args.anchor or "").strip()
    disposition = str(args.disposition or "").strip().lower()
    if disposition not in ("must", "na"):
        raise PlanctlError(f"disposition 非法: {disposition}（须为 must|na）")
    reason = str(getattr(args, "reason", "") or "").strip()
    rule = str(getattr(args, "rule", "") or "").strip()
    applies = str(getattr(args, "applies", "") or "").strip() or "S1-S9"
    if disposition == "na" and not reason:
        raise PlanctlError("disposition=na 时必须提供 --reason")
    if disposition == "must" and not rule:
        raise PlanctlError("disposition=must 时必须提供 --rule（双向判定式，C5 消费）")
    sb = _arr(doc, "spec_baseline")
    hit = None
    for item in sb:
        if not isinstance(item, dict):
            continue
        if str(item.get("anchor") or "") == target or str(item.get("id") or "") == target:
            hit = item
            break
    if hit is None:
        raise PlanctlError(f"未找到 spec_baseline 条目: {target}")
    hit["disposition"] = disposition
    if disposition == "na":
        hit["fallback_reason"] = reason
    elif reason:
        hit["fallback_reason"] = reason

    # [2026-11-26 task-research-channels-20261126 P6 收口修复]
    # 生成/替换 C4/C5/C8 消费的约定处置行：must->SPEC-n, na->NA-n。
    # [2026-11-26 task-research-channels-20261126 P6 口径收敛] C4 按 src==候选ID(SRC-n) 匹配
    # (check-spec-baseline.sh C4: awk $3==c, c 来自 must.txt 候选 id)。anchor 调用时 target!=SRC-n
    # 会导致 C4 永不匹配；故 src 规范化为 hit.id(SRC-n) 优先、否则 target，且查重与写入用同一 src_value。
    src_value = str(hit.get("id") or "").strip() if str(hit.get("id") or "").startswith("SRC-") else target
    # next_n: 从 1 起找空号（最大号+1 语义等价于无空洞时；显式扫空号更稳健）。
    prefix = "SPEC-" if disposition == "must" else "NA-"
    used_nums: set[int] = set()
    for item in sb:
        if not isinstance(item, dict):
            continue
        iid = str(item.get("id") or "")
        if iid.startswith("SPEC-") or iid.startswith("NA-"):
            suffix = iid.split("-", 1)[1]
            if suffix.isdigit():
                used_nums.add(int(suffix))
    next_n = 1
    while next_n in used_nums:
        next_n += 1

    # 替换语义：同一 src==src_value 且 id 以 SPEC-/NA- 开头的行原位替换，防重复。
    replace_idx = None
    for idx, item in enumerate(sb):
        if not isinstance(item, dict):
            continue
        iid = str(item.get("id") or "")
        if str(item.get("src") or "") == src_value and (iid.startswith("SPEC-") or iid.startswith("NA-")):
            replace_idx = idx
            # 复用既有 marker id 的编号槽位，避免替换时 id 漏洞增长。
            if iid.startswith(prefix):
                suffix = iid.split("-", 1)[1]
                if suffix.isdigit():
                    next_n = int(suffix)
            break

    hit_kind = str(hit.get("dimension") or hit.get("kind") or "")
    if disposition == "must":
        marker = {
            "id": f"SPEC-{next_n}",
            "src": src_value,
            "verbatim": str(hit.get("verbatim") or ""),
            "anchor": str(hit.get("anchor") or ""),
            "rule": rule,
            "sha": str(hit.get("sha") or ""),
            "kind": hit_kind,
            "check": "",
            "applies": applies,
            "result": "",
            "cls": "must",
            "disposition": "must",
            "fallback_reason": str(hit.get("fallback_reason") or ""),
        }
    else:
        marker = {
            "id": f"NA-{next_n}",
            "src": src_value,
            "verbatim": reason,
            "anchor": str(hit.get("anchor") or ""),
            "rule": reason,
            "sha": "",
            "kind": hit_kind,
            "check": "n/a",
            "applies": applies,
            "result": "NA",
            "cls": "na",
            "disposition": "na",
            "fallback_reason": reason,
        }

    if replace_idx is not None:
        sb[replace_idx] = marker
    else:
        sb.append(marker)

    commit_state(plan, doc)
    emit({"anchor": target, "disposition": disposition, "fallback_reason": hit.get("fallback_reason", ""), "marker_id": marker["id"], "src_normalized": src_value})
    return 0
def _parse_scope_paths(raw: str) -> list[str]:
    """解析逗号分隔路径清单：去空白、去空串、保序去重。"""
    if raw is None:
        return []
    out: list[str] = []
    seen: set[str] = set()
    for part in str(raw).split(","):
        item = part.strip()
        if not item or item in seen:
            continue
        seen.add(item)
        out.append(item)
    return out


def _ensure_scope_boundary(doc: dict[str, Any]) -> dict[str, Any]:
    """确保 scope_boundary 对象存在并具备完整字段。"""
    sb = doc.get("scope_boundary")
    if not isinstance(sb, dict):
        sb = {}
    sb.setdefault("enabled", True)
    sb.setdefault("include", [])
    sb.setdefault("exclude", [])
    sb.setdefault("declared_by", "")
    sb.setdefault("updated_at", "")
    doc["scope_boundary"] = sb
    return sb


def cmd_scope_set(args: argparse.Namespace) -> int:
    """整对象覆写 scope_boundary（唯一写入口之一）。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    include = _parse_scope_paths(getattr(args, "include", "") or "")
    exclude = _parse_scope_paths(getattr(args, "exclude", "") or "")
    enabled_raw = str(getattr(args, "enabled", "true") or "true").strip().lower()
    if enabled_raw in ("1", "true", "yes", "on"):
        enabled = True
    elif enabled_raw in ("0", "false", "no", "off"):
        enabled = False
    else:
        raise PlanctlError(f"--enabled 非法: {getattr(args, 'enabled', '')!r}（须为 true/false）")
    sb = {
        "enabled": enabled,
        "include": include,
        "exclude": exclude,
        "declared_by": str(getattr(args, "declared_by", "") or "").strip(),
        "updated_at": now_iso(),
    }
    doc["scope_boundary"] = sb
    commit_state(plan, doc)
    emit({"scope_boundary": sb, "action": "scope-set"})
    return 0


def cmd_scope_extend(args: argparse.Namespace) -> int:
    """追加单个路径到 include；--reason 为空拒绝（扩张须可审计）。"""
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    path = str(getattr(args, "path", "") or "").strip()
    reason = str(getattr(args, "reason", "") or "").strip()
    if not path:
        raise PlanctlError("--path 不能为空")
    if not reason:
        raise PlanctlError("--reason 不能为空（范围扩张须用户批准+Decisions 登记）")
    sb = _ensure_scope_boundary(doc)
    include = sb.get("include")
    if not isinstance(include, list):
        include = []
    if path not in include:
        include.append(path)
    sb["include"] = include
    sb["updated_at"] = now_iso()
    commit_state(plan, doc)
    emit({
        "scope_boundary": sb,
        "action": "scope-extend",
        "path": path,
        "reason": reason,
        "notice": "扩张须用户批准+Decisions 登记",
    })
    return 0


def cmd_acceptance(args: argparse.Namespace) -> int:
    """写入/读取 plan-state 顶层 acceptance 对象。

    - 无 --status: 只读输出当前值（或 {"status":"awaiting"} 默认态）。
    - 有 --status: 写入 {"status", "date"(ISO8601 UTC), "anchor"(可选)}。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    if not getattr(args, "status", None):
        acc = doc.get("acceptance")
        if not isinstance(acc, dict):
            emit({"status": "awaiting", "date": "", "anchor": ""})
        else:
            emit({
                "status": acc.get("status", "awaiting"),
                "date": acc.get("date", ""),
                "anchor": acc.get("anchor", ""),
            })
        return 0
    status = args.status
    if status not in ("awaiting", "accepted", "rejected"):
        raise PlanctlError(f"--status 非法: {status}（须为 awaiting|accepted|rejected）")
    acc: dict[str, Any] = {"status": status, "date": now_iso()}
    anchor = getattr(args, "anchor", None)
    if anchor:
        acc["anchor"] = str(anchor)
    else:
        acc["anchor"] = ""
    doc["acceptance"] = acc
    commit_state(plan, doc)
    emit({"acceptance": acc})
    return 0


def cmd_spec_scan(args: argparse.Namespace) -> int:
    """扫描规范候选；缺省 dry-run 只打印，--write 才落盘三件（baseline/sidecar/findings）。"""
    plan = Path(args.plan_dir).resolve()
    if not state_path(plan).is_file():
        print(f"planctl: spec-scan: plan-state.json 不存在: {state_path(plan)}", file=sys.stderr)
        return 2  # 与 check 的输入异常口径一致；无权威源禁止扫描落盘
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    project_root = (Path(args.project_root).resolve() if args.project_root
                    else _spec_infer_project_root(plan))
    if not project_root.is_dir():
        raise PlanctlError(f"--project-root 缺失或非目录: {project_root}")
    candidates = _spec_scan_candidates(project_root, plan, doc, str(args.scope or ""))
    # 归纳只做只读标注：候选内容头取文件前 2000 字符（二进制/读失败为空串）；
    # 命中才写 suggest_dims 字段，未命中候选保持旧结构，避免下游严格键集断言漂移。
    for c in candidates:
        probe = project_root / c["path"]
        if not probe.is_file():
            probe = plan / c["path"]
        dims = _infer_dims(c["path"], _spec_head_text(probe), project_root)
        if dims:
            c["suggest_dims"] = dims
    at = now_iso()
    must = sum(1 for c in candidates if c["cls"] == "must")
    ref = len(candidates) - must
    receipt = f"[spec-scan] n={len(candidates)} must={must} ref={ref} at={at}"

    def _print_candidates() -> None:
        """既有候选行原样输出，命中候选补一行可核对的维度归纳回执。"""
        for c in candidates:
            print(f"id={c['id']} cls={c['cls']} origin={c['origin']} path={c['path']}")
            dims = _spec_suggested(c)
            if dims:
                print(f"[spec-scan] suggest_dims: {c['path']} → {'|'.join(dims)}")

    write = bool(getattr(args, "write", False)) and not bool(getattr(args, "dry_run", False))

    # [2026-11-26 task-source-registry] 源注册表扫描（.source-registry.tsv）
    source_reg_path = project_root / ".source-registry.tsv"
    source_entries_added: list[tuple[str, int, str]] = []  # (source_path, count, spec_kind)
    if source_reg_path.is_file():
        try:
            text = source_reg_path.read_text(encoding="utf-8", errors="replace")
        except OSError as exc:
            raise PlanctlError(f".source-registry.tsv 读取失败: {source_reg_path}: {exc}")
        for line_no, raw_line in enumerate(text.splitlines(), start=1):
            if not raw_line.strip() or raw_line.lstrip().startswith("#"):
                continue
            parts = raw_line.split("\t")
            if len(parts) < 4:
                # try spaces as fallback? spec says TAB; be strict but lenient on missing cols
                parts = [p.strip() for p in raw_line.split("\t")]
            if len(parts) < 4:
                # try 4-space or multiple spaces? stick to TAB as specified
                continue
            src_path_pat = parts[0].strip()
            spec_kind = parts[1].strip() if len(parts) > 1 else ""
            anchors_kw = parts[2].strip() if len(parts) > 2 else ""
            scope_tags_str = parts[3].strip() if len(parts) > 3 else "-"
            if not src_path_pat or not spec_kind or not anchors_kw:
                continue
            keywords = [k.strip() for k in anchors_kw.split("|") if k.strip()]
            if not keywords:
                continue
            # glob expand
            matches = sorted(project_root.glob(src_path_pat))
            if not matches:
                # also try relative to plan dir? no, spec says relative to repo-root
                print(f"[source-scan] {src_path_pat}: 0 candidates (kind={spec_kind}) (no matches)")
                source_entries_added.append((src_path_pat, 0, spec_kind))
                continue
            seen_anchors: set[str] = set()
            count = 0
            for mf in matches:
                if not mf.is_file():
                    continue
                try:
                    lines = mf.read_text(encoding="utf-8", errors="replace").splitlines()
                except OSError:
                    continue
                for lineno_f, fline in enumerate(lines, start=1):
                    if count >= 10:
                        break
                    # grep any keyword
                    matched_kw = None
                    for kw in keywords:
                        if kw in fline:
                            matched_kw = kw
                            break
                    if not matched_kw:
                        continue
                    anchor = f"{_spec_rel(mf, project_root)}:{lineno_f}"
                    if anchor in seen_anchors:
                        continue
                    seen_anchors.add(anchor)
                    verbatim = fline.strip()
                    if len(verbatim) > 120:
                        verbatim = verbatim[:120]
                    file_sha = _spec_sha12(mf)
                    sha12 = file_sha[:12] if file_sha else ""
                    src_entry = {
                        "id": f"SRC-{anchor.replace('/', '_').replace(':', '_').replace('.', '_')[:60]}",
                        "verbatim": verbatim,
                        "anchor": anchor,
                        "rule": "",
                        "sha": sha12,
                        "dimension": spec_kind,
                        "disposition": "pending",
                        "fallback_reason": "",
                        "tags": [t.strip() for t in scope_tags_str.split(",") if t.strip()] if scope_tags_str != "-" else [],
                        "kind": spec_kind,
                        "origin": "source-registry",
                    }
                    # merge into doc baseline later if write
                    candidates.append({
                        "id": src_entry["id"],
                        "cls": "source",
                        "origin": "source-registry",
                        "path": _spec_rel(mf, project_root),
                        "sha": sha12,
                        "_src_spec": src_entry,
                    })
                    count += 1
                if count >= 10:
                    break
            if count >= 10:
                print(f"[source-scan] warning: {src_path_pat} truncated to 10 candidates per source", file=sys.stderr)
            print(f"[source-scan] {src_path_pat}: {count} candidates (kind={spec_kind})")
            source_entries_added.append((src_path_pat, count, spec_kind))
    else:
        print("[source-scan] no .source-registry.tsv — skip")

    if not write:
        _print_candidates()
        print(receipt + " (dry-run 未落盘)")
        return 0
    # ① spec_baseline：先删全部旧 SRC-* 再写新行 → 重复执行结果恒定
    baseline = [x for x in _arr(doc, "spec_baseline")
                if not str(x.get("id") or "").startswith("SRC-")]
    # add existing candidates (from scan)
    for c in candidates:
        if c.get("_src_spec"):
            # from source registry
            continue
        baseline.append(normalize_entry("spec_baseline", {
            "id": c["id"], "verbatim": c["path"], "anchor": c["origin"],
            "rule": "pending", "cls": c["cls"], "origin": c["origin"], "sha": c["sha"],
        }))
    # add source-registry entries (merge by anchor)
    existing_anchors = {str(x.get("anchor") or "") for x in baseline}
    for c in candidates:
        if not c.get("_src_spec"):
            continue
        se = c["_src_spec"]
        if se["anchor"] in existing_anchors:
            continue  # dedupe: anchor same => no duplicate
        baseline.append(normalize_entry("spec_baseline", se))
        existing_anchors.add(se["anchor"])
    doc["spec_baseline"] = baseline
    commit_state(plan, doc)
    # ② sidecar：扫描快照（机器门 B19 消费面）；旧文件缺 suggest_dims 按空集兼容
    sidecar_candidates: list[dict[str, Any]] = []
    for c in candidates:
        if c.get("_src_spec"):
            sidecar_candidates.append({"id": c["id"], "path": c["path"], "cls": "source", "origin": "source-registry", "sha": c.get("sha", "")})
        else:
            item: dict[str, Any] = {"id": c["id"], "path": c["path"], "cls": c["cls"],
                                    "origin": c["origin"], "sha": c["sha"]}
            dims = _spec_suggested(c)
            if dims:
                item["suggest_dims"] = dims
            sidecar_candidates.append(item)
    atomic_write(plan / ".spec-scan.json", json_bytes({
        "at": at, "project_root": str(project_root), "must": must, "ref": ref,
        "candidates": sidecar_candidates,
    }))
    # ②b 归纳副本：两列 path<TAB>dims(|分隔)，仅命中候选；无命中不写并清旧副本，保证幂等。
    tsv_path = plan / ".spec-scan.tsv"
    hit_rows = [(c["path"], _spec_suggested(c)) for c in candidates if not c.get("_src_spec")]
    hit_rows = [(p, dims) for p, dims in hit_rows if dims]
    if hit_rows:
        atomic_write(tsv_path, "".join(f"{p}\t{'|'.join(dims)}\n" for p, dims in hit_rows))
    elif tsv_path.exists():
        tsv_path.unlink()
    # ③ findings 收据：复用既有 add 通道；先移除旧收据保证幂等
    fresh = read_state(plan)
    fresh["findings"] = [f for f in _arr(fresh, "findings")
                         if f.get("id") != _SPEC_RECEIPT_ID and f.get("source") != "spec-scan"]
    commit_state(plan, fresh)
    with contextlib.redirect_stdout(io.StringIO()):
        cmd_add(argparse.Namespace(plan_dir=str(plan), section="findings",
                                   json=json.dumps({"id": _SPEC_RECEIPT_ID, "text": receipt,
                                                    "source": "spec-scan"}, ensure_ascii=False)))
    _print_candidates()
    print(receipt + " (--write 已落盘)")
    return 0


# ══════════════════════════════════════════════════════════════════════════
# [2026-12-03 task-stop-causes-20261203 VC5] 存量计划幂等自愈子命令
# What: migrate-builtin 补种缺失内置步骤；repair-tier 对齐 tier 身份（template_type/ref）。
# Why: 判例专档 #1 — 存量计划缺 builtin_steps / tier 反向错配导致门失败后代理无可执行下一步而停摆；
#      迁移而非 SKIP（D3），幂等可重入，修复后 commit+render 使派生视图与门证据一致。
# ══════════════════════════════════════════════════════════════════════════

def _render_self_via_subprocess(plan_dir: Path) -> None:
    """子进程调自身 render --plan-dir，使派生视图与刚提交的权威源一致。

    What: 用 sys.executable + 当前脚本路径调用 render，check=False 捕获输出避免污染 stdout。
    Why: spec 要求 commit_state 后调 render（子进程调自身），复用 render 的完整派生逻辑而非内联复制。
    """
    subprocess.run(
        [sys.executable, str(Path(__file__).resolve()), "render", "--plan-dir", str(plan_dir)],
        check=False,
        capture_output=True,
        text=True,
    )


def cmd_migrate_builtin(args: argparse.Namespace) -> int:
    """补种存量计划缺失的 builtin_steps template_checks（幂等）。

    What: 读取 plan-state，按 tier 选择应有内置步骤，缺失则追加 checked=false 条目并登记 decision。
    Why: 旧计划在 builtin_steps 机制落地前创建，缺检查项导致门失败；迁移补种后可继续推进（D3）。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)

    # 1. 收集既有 builtin_steps id 集合。
    existing_ids = {
        str(c.get("id"))
        for c in _arr(doc, "template_checks")
        if isinstance(c, dict) and c.get("section") == "builtin_steps"
    }

    # 2. 解析 builtin-steps.tsv（跳过 # 行，制表符分列）。
    steps = _load_builtin_steps()

    # 3. tier 映射：standard/full→全部；mini→仅 lock/final；l0-lite/trivial→noop。
    tier = str(doc.get("plan_tier") or "").strip().lower()
    if tier in {"l0-lite", "trivial"}:
        emit({"migrated": [], "noop": "l0-lite/trivial 零 attest 通道，无需迁移"})
        return 0
    if tier == "mini":
        steps = [s for s in steps if s.get("gate") in {"lock", "final"}]
    # standard/full/其他未识别档位：全部行（保守，宁多不少）。

    # 4. 缺失 id → 追加检查项。
    missing = [s for s in steps if str(s.get("id")) not in existing_ids]
    if not missing:
        emit({"migrated": [], "noop": True})
        return 0

    checks = _arr(doc, "template_checks")
    migrated_ids: list[str] = []
    for s in missing:
        sid = str(s.get("id", "")).strip()
        gate = str(s.get("gate", "")).strip()
        group = str(s.get("group", "")).strip()
        checks.append({
            "id": sid,
            "section": "builtin_steps",
            "block": gate,
            "text": str(s.get("title", "")).strip(),
            "checked": False,
            "note": str(s.get("note", "")).strip(),
            "tags": ["builtin", f"gate:{gate}", f"group:{group}"],
        })
        migrated_ids.append(sid)
    doc["template_checks"] = checks

    # 5. 有补种 → 追加 decision；commit_state 后调 render；emit。
    decisions = _arr(doc, "decisions")
    decisions.append(normalize_entry("decisions", {
        "id": "D-BUILTIN-MIGRATE",
        "decision": f"[builtin-migrate] 已补种缺失内置步骤: {', '.join(migrated_ids)}",
        "rationale": "存量计划迁移（迁移而非 SKIP，D3）",
    }))
    doc["decisions"] = decisions
    commit_state(plan, doc)
    _render_self_via_subprocess(plan)
    emit({"migrated": migrated_ids})
    return 0


def cmd_repair_tier(args: argparse.Namespace) -> int:
    """对齐 plan_tier 与 template_type/template_ref（幂等），消除半升级态。

    What: 按 tier→身份映射比对并修正 template_type/template_ref；有旧 attestation 则清除并提示重锁。
    Why: tier 反向错配会让门控走错分支或阻塞推进；修复后需重跑 attest 重锁保证身份一致。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)

    # 1. tier→身份映射。
    tier = str(doc.get("plan_tier") or "").strip().lower()
    mapping = {
        "l0-lite": ("templates/json/l0-lite.template.json", "l0-lite"),
        "mini": ("templates/json/mini-lite.template.json", "mini-lite"),
        "standard": ("templates/json/task_plan.template.json", "general"),
        "full": ("templates/json/task_plan.template.json", "general"),
    }
    target = mapping.get(tier)
    if target is None:
        emit({"repaired": None, "noop": True, "reason": f"unknown plan_tier={tier!r}"})
        return 0
    tpl_file, target_type = target
    target_ref = f"skills/task-planner/{tpl_file}"

    # 2. 比对；仅不一致才改。
    old_type = doc.get("template_type")
    old_ref = doc.get("template_ref")
    changed = (old_type != target_type) or (old_ref != target_ref)
    if not changed:
        emit({"repaired": None, "noop": True})
        return 0

    doc["template_type"] = target_type
    doc["template_ref"] = target_ref

    # 3. 若存在 .plan-attestation → unlink 并注明。
    attestation = plan / ".plan-attestation"
    attestation_cleared = False
    if attestation.exists():
        attestation.unlink()
        attestation_cleared = True

    # 4. 有改动 → 追加 decision；commit+render+emit。
    decisions = _arr(doc, "decisions")
    old_label = f"template_type={old_type!r}, template_ref={old_ref!r}"
    new_label = f"template_type={target_type!r}, template_ref={target_ref!r}"
    rationale = "消除半升级态"
    if attestation_cleared:
        rationale += "；已清旧 attestation，须重跑 attest 重锁"
    decisions.append(normalize_entry("decisions", {
        "id": "D-REPAIR-TIER",
        "decision": f"[repair-tier] 档位身份对齐: {old_label}→{new_label}",
        "rationale": rationale,
    }))
    doc["decisions"] = decisions
    commit_state(plan, doc)
    _render_self_via_subprocess(plan)
    emit({
        "repaired": {
            "plan_tier": tier,
            "template_type": {"old": old_type, "new": target_type},
            "template_ref": {"old": old_ref, "new": target_ref},
            "attestation_cleared": attestation_cleared,
        }
    })
    return 0


# ─────────────────────────────────────────────────────────────────────────────
# CLI
# ─────────────────────────────────────────────────────────────────────────────

def build_parser() -> argparse.ArgumentParser:
    """构造 argparse；所有子命令均要求 --plan-dir，check 额外要求 name 位置参数。"""
    parser = argparse.ArgumentParser(
        prog="planctl.py",
        description="task-planner 结构化状态工具：JSON 权威源 CRUD / MD 视图 / 倒排标签 / 机器门",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        # [2026-11-22 S3] 补 help 可照抄示例以减少试错：epilog 扩为多行原文块，
        # 内容复用模块 docstring 已有的输出/写入安全/退出码事实，不引入任何运行时行为。
        epilog="""示例（可照抄；先把 <计划目录> 换成含 plan-state.json 的真实目录，按顺序执行）：
  python3 planctl.py init      --plan-dir <计划目录> --task-id TASK-001 --tier standard --lane L0
  python3 planctl.py add       --plan-dir <计划目录> --section requirements --json '{\"id\":\"R1\",\"text\":\"需求原文\",\"type\":\"手段\"}'
  python3 planctl.py set       --plan-dir <计划目录> --section requirements --id R1 --field text --value '需求原文'
  python3 planctl.py set       --plan-dir <计划目录> --field next_step --value '下一步动作'
  # Rule 113 输出示例契约：凡声明 JSON/Markdown 表格等格式，必须写完整示例+同结构模板+VC 引用；完整可照抄实例见 templates/task_plan.md「🧩 输出示例与格式契约」区块
  python3 planctl.py check     --plan-dir <计划目录> vc-nonvacuous
  python3 planctl.py render    --plan-dir <计划目录>
  python3 planctl.py audit-add --plan-dir <计划目录> --round 1 --verdict APPROVED --by reviewer --c 3 --i 0 --w 0

输出约定：管理命令=JSON stdout；check=单行 PLANCTL CHECK <name>: PASS|FAIL <reason>；错误=stderr。
写入安全：写操作先校验新文档→旧版备份到 <计划目录>/.history/（保留最近 20 版）→临时文件+fsync+os.replace 原子替换→回读校验，失败回滚。
退出码：0=成功、非0=失败；业务/IO/JSON 错误 stderr + rc 1；check 自报 0=PASS / 1=FAIL / 2=输入异常；validate 0=通过 / 1=失败。
各子命令专属可照抄示例见 python3 planctl.py <子命令> --help 的『示例』段。""",
    )
    sub = parser.add_subparsers(dest="command", required=True, title="subcommands")

    def add_cmd(name: str, help_text: str, handler: Callable[..., int]) -> argparse.ArgumentParser:
        # [2026-11-22 S3] 补 help 示例减少试错：透传 RawDescriptionHelpFormatter 保留
        # epilog 中的多行原文块；只改 parser 构造参数，参数定义与 handler 绑定保持原样。
        p = sub.add_parser(
            name, help=help_text,
            formatter_class=argparse.RawDescriptionHelpFormatter,
            epilog=("示例（通用调用格式；把 <计划目录> 换成含 plan-state.json 的真实目录，"
                    "必填参数见上方 options，专属可照抄示例见该命令 --help 的『示例』段）：\n"
                    f"  python3 planctl.py {name} --plan-dir <计划目录> [必填参数]"),
        )
        p.add_argument("--plan-dir", required=True, help="计划目录（含 plan-state.json）")
        p.set_defaults(handler=handler)
        return p

    p = add_cmd("init", "从模板生成 plan-state.json（原子写）", cmd_init)
    # [2026-11-22 S3] 补 help 示例减少试错（仅文案，不改参数定义）。
    p.epilog = (
        "示例（可照抄，先把 <计划目录> 换成真实目录）：\n"
        "  python3 planctl.py init --plan-dir <计划目录> --task-id TASK-001 --tier standard --lane L0\n"
        "  python3 planctl.py init --plan-dir <计划目录> --task-id TASK-001 --force"
    )
    p.add_argument("--task-id", required=True)
    p.add_argument("--tier", choices=("standard", "mini", "l0-lite"))
    p.add_argument("--lane", choices=("L0", "L0-T", "L0-E", "L1", "L2"))
    p.add_argument("--force", action="store_true", help="允许覆盖已有状态（谨慎）")
    # [2026-11-25 task-json-template P1] 新入口：结构化 JSON 模板（唯一勾选源）；旧参数保留但 deprecated。
    p.add_argument("--template-json", metavar="FILE",
                   help="可选：读取 JSON 原生模板，写 template_ref/template_doc/template_checks（推荐；勾选唯一权威源）")
    p.add_argument("--template-body-from", metavar="FILE",
                   help="DEPRECATED：读取该文件全文写入 template_body（仅供旧计划兼容，勿与 --template-json 同传）")

    p = add_cmd("get", "输出整份/某段/某条目 JSON（支持 --fields 投影 + --format lines/tsv 快速查询）", cmd_get)
    # [2026-11-22 task-jsonderive-deploy-20261122] choices 扩到顶层全集，使新对象/标量字段可读。
    p.add_argument("--section", choices=("tags", *TOP_LEVEL_KEYS))
    p.add_argument("--id")
    # [2026-12-02 task-planctl-query-coverage-20261202] 通用投影：避免模型手写 python -c/heredoc 解析 plan-state。
    p.add_argument("--fields", help="逗号分隔字段名投影（数组段按条目投影；缺失字段输出 null/空串）")
    p.add_argument("--format", choices=("json","lines","tsv"), default="json", help="输出格式：json(默认,兼容)/lines(单字段一行一值;多字段tab)/tsv(表头+tab)")

    # [2026-11-25 task-planctl-recover] 压缩恢复专用命令：核心数据获取能力收口到 planctl；
    #   升级「恢复时能拿到什么」只改 cmd_recover 一处，hook 与 selftest 不再各自引用旁路实现。
    p = add_cmd("recover", "压缩恢复：权威源核心状态 + 技能正文全文直接内联，产出注入包（参数指定字段集）", cmd_recover)
    p.epilog = (
        "示例（可照抄）：\n"
        "  python3 planctl.py recover --plan-dir <计划目录>\n"
        "  python3 planctl.py recover --plan-dir <计划目录> --fields requirements,goal,mustkeep\n"
        "  python3 planctl.py recover --plan-dir <计划目录> --fields requirements,goal --max-lines 40"
    )
    p.add_argument("--fields", help="逗号分隔核心字段（默认 skill_contract,requirements,goal,phase,recent_actions,next_step,decisions,mustkeep,git_baseline）")
    p.add_argument("--max-lines", type=int, default=150, help="任务状态块注入行数上限（默认 150；技能正文不受限，落盘全文不受限）")

    # [2026-11-24 task-compact-skill-always] 无在途计划也须无条件注入技能契约：独立子命令，
    #   绕过 add_cmd 的 --plan-dir required=True（本命令不读权威源，不需要计划目录）。
    #   直接 sub.add_parser + set_defaults，与 add_cmd 的 handler 绑定方式一致。
    p_skill = sub.add_parser(
        "recover-skill",
        help="无条件注入技能正文 SKILL.md 全文（无在途计划时压缩恢复用，不读权威源）",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    p_skill.set_defaults(handler=cmd_recover_skill)

    add_cmd("status", "输出 Phase/VC/审计状态摘要 JSON", cmd_status)
    add_cmd("validate", "schema 校验（rc 0 通过 / 1 失败）", cmd_validate)

    p = add_cmd("set", "修改条目字段或顶层字段", cmd_set)
    # [2026-11-22 S3] 补 help 示例减少试错（仅文案，不改参数定义）。
    p.epilog = (
        "示例（可照抄，先把 <计划目录> 换成真实目录）：\n"
        "  python3 planctl.py set --plan-dir <计划目录> --section requirements --id R1 --field text --value '需求原文'\n"
        "  python3 planctl.py set --plan-dir <计划目录> --field next_step --value '下一步动作'"
    )
    # [2026-11-22 task-jsonderive-deploy-20261122] 原行为 --section/--id required；现改为可选，
    # 省略即写顶层字段，条目写入仍须成对提供（cmd_set 内显式校验，不放宽成静默 no-op）。
    p.add_argument("--section", choices=ARRAY_SECTIONS, help="条目段；省略则写顶层 --field")
    p.add_argument("--id", help="条目 id；写顶层字段时不得传")
    p.add_argument("--field", required=True)
    p.add_argument("--value", required=True)
    # [2026-12-03 task-gate-fix-20261203-a/A-4] What: 收尾检查未过仍写 COMPLETE 的显式豁免开关。
    # Why: 例外必须显式且默认关闭，才能保持"写完成=已终验"的默认语义；强制写入另记豁免账本。
    p.add_argument("--force-unverified", action="store_true", default=False,
                   help="收尾检查未通过时仍写 outcome COMPLETE（强制，另记豁免账本）")

    p = add_cmd("add", "新增条目", cmd_add)
    # [2026-11-22 S3] 补 help 示例减少试错（仅文案，不改参数定义）。
    p.epilog = (
        "示例（可照抄，先把 <计划目录> 换成真实目录）：\n"
        "  python3 planctl.py add --plan-dir <计划目录> --section requirements --json '{\"id\":\"R1\",\"text\":\"需求原文\",\"type\":\"手段\"}'\n"
        "  python3 planctl.py add --plan-dir <计划目录> --section vcs --json '{\"id\":\"VC1\",\"criterion\":\"判据\",\"command\":\"验证命令\"}'"
    )
    p.add_argument("--section", required=True, choices=ARRAY_SECTIONS)
    p.add_argument("--json", required=True, help="条目 JSON 对象字符串")

    p = add_cmd("update", "整条目替换", cmd_update)
    p.add_argument("--section", required=True, choices=ARRAY_SECTIONS)
    p.add_argument("--id", required=True)
    p.add_argument("--json", required=True)

    p = add_cmd("delete", "删除条目", cmd_delete)
    p.add_argument("--section", required=True, choices=ARRAY_SECTIONS)
    p.add_argument("--id", required=True)

    p = add_cmd("phase-done", "Phase → complete（Rule 122.3 台账非空时校验 locked-stamp）", cmd_phase_done)
    p.add_argument("--id", required=True)
    p.add_argument("--auto-sidecar", action="store_true",
                   help="缺 B10/B11 侧车时自动跑 git-baseline checkpoint/diff（幂等）")

    # ── Rule 122 既定项不可篡改链（task-canon-lock-option-legality-20261201）──
    p = add_cmd("locked-add", "登记既定项（invariants state=locked）", cmd_locked_add)
    p.add_argument("--json", required=True,
                   help='条目 JSON：{"id":"LK1","item":"既定项语义","anchor":"uslog:#3|file:<path>#<子串>|decision:<ID>|free:<说明>"}')
    p = add_cmd("locked-list", "输出既定项台账/封存记录/阶段闸", cmd_locked_list)
    p = add_cmd("locked-seal", "封存既定项台账哈希（登记后必须执行）", cmd_locked_seal)
    p = add_cmd("locked-override", "用户授权变更既定项（须 uslog 逐字原话）", cmd_locked_override)
    p.add_argument("--id", required=True)
    p.add_argument("--user-ref", required=True, help="uslog:#N（user-session-log 条目号）")
    p.add_argument("--user-quote", required=True, help="用户逐字原话（含改设语义词）")
    p.add_argument("--new-item", default="", help='可选：替换后的新条目 JSON（含 id/item/anchor）')
    p = add_cmd("locked-stamp", "记录工作树 diff 哈希为阶段闸（phase-done 前）", cmd_locked_stamp)
    p.add_argument("--phase", required=True)
    p.add_argument("--root", default="", help="工作树根（缺省 isolation.path > 项目根）")
    p = add_cmd("locked-check", "对账台账/锚点/阶段闸（终验门调用）", cmd_locked_check)
    p.add_argument("--phase", default="", help="附加校验指定 Phase 的 stamp 与当前工作树一致")
    p.add_argument("--final", action="store_true", help="终验模式（语义标记；封存+锚点始终校验）")
    p.add_argument("--root", default="", help="工作树根（缺省 isolation.path > 项目根）")

    # [2026-11-22 task-jsonderive-deploy-20261122] What: 新增 phase-start 子命令; Why: 为 3file-gate 的 Started 锚点提供可写入口（status=in_progress + started=now）。
    p = add_cmd("phase-start", "Phase → in_progress 并记 started=now", cmd_phase_start)
    p.add_argument("--id", required=True)

    for name, help_text, handler in (("vc-pass", "VC → pass", cmd_vc_pass),
                                     ("vc-fail", "VC → fail", cmd_vc_fail)):
        p = add_cmd(name, help_text, handler)
        p.add_argument("--id", required=True)

    p = add_cmd("audit-add", "追加审计轮次", cmd_audit_add)
    # [2026-11-22 S3] 补 help 示例减少试错（仅文案，不改参数定义）。
    p.epilog = (
        "示例（可照抄，先把 <计划目录> 换成真实目录）：\n"
        "  python3 planctl.py audit-add --plan-dir <计划目录> --round 1 --verdict APPROVED --by reviewer --c 3 --i 0 --w 0\n"
        "  python3 planctl.py audit-add --plan-dir <计划目录> --round 2 --verdict REJECTED --by reviewer --issues-json '[{\"key\":\"C-1\",\"severity\":\"C\",\"state\":\"open\"}]'"
    )
    p.add_argument("--round", type=int, required=True)
    p.add_argument("--verdict", choices=("APPROVED", "REJECTED"), required=True)
    p.add_argument("--by", required=True)
    p.add_argument("--c", type=int, default=0)
    p.add_argument("--i", type=int, default=0)
    p.add_argument("--w", type=int, default=0)
    p.add_argument("--issues-json", dest="issues_json",
                   help="可选：issue JSON 数组（每项含 key/severity/state，title 可选）；无进展判定信号源")

    p = add_cmd("tag-add", "打标签并更新倒排索引", cmd_tag_add)
    p.add_argument("--section", required=True, choices=ARRAY_SECTIONS)
    p.add_argument("--id", required=True)
    p.add_argument("--tag", required=True)

    p = add_cmd("tag-search", "按 tag 从倒排索引 O(1) 检索", cmd_tag_search)
    p.add_argument("--tag", required=True)

    # [2026-11-22 S3] 补 help 示例减少试错（仅文案，不改参数定义）。
    p = add_cmd("render", "生成 4 个 MD 派生视图", cmd_render)
    p.epilog = (
        "示例（可照抄，先把 <计划目录> 换成真实目录）：\n"
        "  python3 planctl.py render --plan-dir <计划目录>\n"
        "产出 4 个 MD 派生视图：task_plan.md / progress.md / verification.md / findings.md。"
    )
    add_cmd("backup", "手动备份权威源", cmd_backup)

    p = add_cmd("restore", "从 .history 恢复（默认最近一次）", cmd_restore)
    p.add_argument("--version", type=int, help="history 中的 1-based 序号")

    add_cmd("history", "列出可用备份版本", cmd_history)

    # [2026-11-28 FIX-1] schema 子命令：全局内省，无需 plan-dir（兼容旧用法可带但不必需）。
    p = sub.add_parser(
        "schema",
        help="输出各 section 合法字段表（JSON，含 sections 键）",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "示例（全局内省，无需 plan-dir）：\n"
            "  python3 planctl.py schema\n"
            "  python3 planctl.py schema --section phases\n"
            "  python3 planctl.py schema --plan-dir <可选旧参数，当前忽略>\n"
        ),
    )
    p.add_argument("--plan-dir", required=False, help="(可选，兼容旧调用，schema 不读 plan-state)")
    p.add_argument("--section", choices=ARRAY_SECTIONS, help="仅输出指定 section")
    p.set_defaults(handler=cmd_schema)

    p = add_cmd("check", "机器门判定（stdout 单行 PLANCTL CHECK）", cmd_check)
    # [2026-11-22 S3] 补 help 示例减少试错（仅文案，不改参数定义）。
    p.epilog = (
        "示例（可照抄，先把 <计划目录> 换成真实目录）：\n"
        "  python3 planctl.py check --plan-dir <计划目录> vc-nonvacuous\n"
        "  python3 planctl.py check --plan-dir <计划目录> audit\n"
        "输出：stdout 单行 PLANCTL CHECK <name>: PASS|FAIL <reason>；rc 0=PASS / 1=FAIL / 2=输入异常。"
    )
    p.add_argument("name", choices=tuple(CHECKS), help="检查项")

    # [2026-11-26 task-spec-consumption-chain S3] Rule 22.4e 规范携带块 CLI 生成入口。
    # Why: 派发 prompt 中的规范块必须来自 plan-state.json 单一权威源（禁 Agent 手抄/改写），
    #      --sunit 缺省 all 保持兼容：无筛选时输出全部 SPEC 行。
    p = add_cmd("spec-brief", "生成规范携带块（Rule 22.4e，stdout 纯文本）", cmd_spec_brief)
    p.epilog = (
        "示例（可照抄）：\n"
        "  python3 planctl.py spec-brief --plan-dir <计划目录>\n"
        "  python3 planctl.py spec-brief --plan-dir <计划目录> --sunit S3\n"
    )
    p.add_argument("--sunit", default="all", help="S-unit id（如 S3）；缺省 all=全部 SPEC 行")

    # [2026-11-26 task-spec-consumption-chain S4] 规范候选扫描入口。
    # Why: 缺省 --write=false（dry-run 只打印不落盘）；所有新参数带默认值，旧调用行为不变。
    p = add_cmd("spec-scan", "扫描规范候选（六源；缺省 dry-run，--write 才落盘）", cmd_spec_scan)
    p.epilog = (
        "示例（可照抄）：\n"
        "  python3 planctl.py spec-scan --plan-dir <计划目录>\n"
        "  python3 planctl.py spec-scan --plan-dir <计划目录> --project-root <项目根> \\\n"
        "      --scope outputs/a/bible.md,outputs/a/story-map.md --write\n"
    )
    p.add_argument("--project-root", default="",
                   help="项目根（缺省=从 plan-dir 向上找到含 AGENTS.md/CLAUDE.md/.git 的目录，兜底 plan-dir 父目录）")
    p.add_argument("--scope", default="", help="逗号分隔产物路径（来源⑥资产祖先扫描）")
    p.add_argument("--write", action="store_true", default=False,
                   help="落盘 spec_baseline SRC-* / .spec-scan.json / findings 收据；缺省 dry-run")
    p.add_argument("--dry-run", action="store_true", default=False,
                   help="显式 dry-run（与 plan-brief 契约兼容；与 --write 同传时以 dry-run 为准）")

    # [2026-11-26 task-source-registry] disposition：设置 spec_baseline 条目处置态
    p = add_cmd("disposition", "设置 spec_baseline 条目 disposition（must|na）", cmd_disposition)
    p.add_argument("anchor", help="spec_baseline 条目的 anchor 或 id")
    p.add_argument("disposition", choices=("must", "na"), help="处置态")
    p.add_argument("--reason", default="", help="disposition=na 时必填的理由")
    # [2026-11-26 task-research-channels-20261126 P6 收口修复] C5/C8 消费字段
    p.add_argument("--rule", default="", help="disposition=must 时必填：双向判定式（C5 消费）")
    p.add_argument("--applies", default="S1-S9", help="处置行 applies 字段（默认 S1-S9）")

    # [2026-11-26 task-source-registry] acceptance：顶层验收状态
    p = add_cmd("acceptance", "读写 plan-state 顶层 acceptance 对象", cmd_acceptance)
    p.add_argument("--status", choices=("awaiting", "accepted", "rejected"), default=None,
                   help="写入状态；缺省只读")
    p.add_argument("--anchor", default="", help="可选锚点/原文引用")

    # [2026-11-27 task-boundary-advance-20261127] scope-boundary: 范围边界机器门唯一写入口。
    p = add_cmd("scope-set", "覆写 scope_boundary（范围边界唯一写入口）", cmd_scope_set)
    p.epilog = (
        "示例（可照抄）：\n"
        "  python3 planctl.py scope-set --plan-dir <计划目录> --include 'skills/task-planner/**,plans/**' --exclude 'tmp/**' --declared-by plan+user\n"
    )
    p.add_argument("--include", default="", help="逗号分隔的 include glob 清单")
    p.add_argument("--exclude", default="", help="逗号分隔的 exclude glob 清单")
    p.add_argument("--declared-by", dest="declared_by", default="", help="声明来源（plan+user 等）")
    p.add_argument("--enabled", default="true", help="true/false（默认 true）")

    p = add_cmd("scope-extend", "追加 include 路径（扩张须 --reason，可审计）", cmd_scope_extend)
    p.epilog = (
        "示例（可照抄）：\n"
        "  python3 planctl.py scope-extend --plan-dir <计划目录> --path skills/task-planner/scripts/check-scope.sh --reason '用户批准扩张范围'\n"
    )
    p.add_argument("--path", required=True, help="要追加到 include 的路径/glob")
    p.add_argument("--reason", required=True, help="扩张理由（空则拒绝；须用户批准+Decisions 登记）")

    # [2026-12-03 task-stop-causes-20261203 VC5] 存量计划幂等自愈子命令注册。
    # What: migrate-builtin 补种缺失内置步骤；repair-tier 对齐 tier 身份。
    # Why: 迁移而非 SKIP（D3），让门失败后有可执行自愈命令，减少无完成即停止。
    add_cmd("migrate-builtin", "补种存量计划缺失的内置步骤（幂等）", cmd_migrate_builtin)
    add_cmd("repair-tier", "对齐 plan_tier 与 template_type/template_ref（幂等）", cmd_repair_tier)
    return parser


def main(argv: list[str] | None = None) -> int:
    """统一异常出口：业务/IO/JSON 错误一律 stderr + rc 1，check 自报 rc 2。"""
    args = build_parser().parse_args(argv)
    try:
        return int(args.handler(args))
    except PlanctlError as exc:
        print(f"planctl: {exc}", file=sys.stderr)
        return 1
    except (OSError, ValueError, TypeError) as exc:
        print(f"planctl: {type(exc).__name__}: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
