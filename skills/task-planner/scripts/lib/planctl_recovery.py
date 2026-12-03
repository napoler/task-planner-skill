# -*- coding: utf-8 -*-
"""planctl_recovery.py — planctl recover/spec/builtin 功能组（机械拆分 3/3）。

What: 从 planctl.py 迁出的 builtin 步骤/next-step 派生、recover 恢复包、spec-brief/spec-scan/disposition 功能块。
Why: 2026-12-03 task-gate-fix-20261203-e 条15（按功能拆文件，命令行用法不变，以全量自测为准）。
     本模块承载“恢复/spec/内置步骤”职责；共享基元从 planctl_common 取用，避免循环 import。

约束：
- 函数体逐字节保留；仅做 import 接线与模块边界必要改动。
- 禁止循环 import：本模块不在顶层 import planctl.py；对 main 侧符号用懒绑定。
"""

from __future__ import annotations

import argparse
import contextlib
import copy
import fnmatch
import hashlib
import io
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

from planctl_common import (
    REPO_ROOT,
    SCRIPT_DIR,
    SKILL_DIR,
    PlanctlError,
    _arr,
    _cell,
    _obj,
    atomic_write,
    check_plan_dir,
    json_bytes,
    now_iso,
    read_state,
    state_path,
)

# ── main 侧懒绑定（避免 planctl_recovery -> planctl 循环 import） ───────────
# What: 被抽函数需要 commit_state/read_tag_index/emit/normalize_entry/require_valid/cmd_add/_render_self_via_subprocess。
# Why: 主文件从本模块 import 功能函数（单向）；反向依赖用懒绑定，兼容 `python planctl.py` 与模块导入。


def _main_mod():
    for name in ("planctl", "__main__"):
        m = sys.modules.get(name)
        if m is not None and hasattr(m, "commit_state"):
            return m
    import importlib
    return importlib.import_module("planctl")


def commit_state(*args, **kwargs):
    return _main_mod().commit_state(*args, **kwargs)


def read_tag_index(*args, **kwargs):
    return _main_mod().read_tag_index(*args, **kwargs)


def emit(*args, **kwargs):
    return _main_mod().emit(*args, **kwargs)


def normalize_entry(*args, **kwargs):
    return _main_mod().normalize_entry(*args, **kwargs)


def require_valid(*args, **kwargs):
    return _main_mod().require_valid(*args, **kwargs)


def cmd_add(*args, **kwargs):
    return _main_mod().cmd_add(*args, **kwargs)


def _render_self_via_subprocess(*args, **kwargs):
    return _main_mod()._render_self_via_subprocess(*args, **kwargs)


# [2026-12-03 S43] 常量归属：BUILTIN_STEPS_PATH 仅被本模块 _load_builtin_steps 使用，随迁。
# BUILTIN_GATE_LOCK/PHASE/FINAL 留主文件（S42 注释：builtin 证据/门逻辑语义常量，非渲染专用；本模块不引用）。
BUILTIN_STEPS_PATH = SKILL_DIR / "config" / "builtin-steps.tsv"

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
    tsv = SKILL_DIR / "config" / "builtin-steps.tsv"  # [S43 wiring] __file__适配迁移后用 SKILL_DIR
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
    # [S43 wiring] 迁移到 lib/ 后 __file__.parent.parent 是 scripts/，需再上一层到技能根；
    # 使用 SKILL_DIR 常量（planctl_common 定义，指向技能根）保持与原 scripts/ 位置语义一致。
    cmd = tmpl.replace("<skill>", str(SKILL_DIR))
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
    skill = SCRIPT_DIR  # [S43 wiring] __file__适配迁移后用 SCRIPT_DIR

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
    # Why: 缺少 A1 时 next_step 提示与终验消费链脱节；存量计划无 A1 条目天然不命中。
    # [2026-12-04 task-gate-fix-20261203-e 合并移植] 原 planctl.py:367，随 S43 拆分迁至本模块。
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
# [2026-12-03 S42] _render_self_via_subprocess 已随 render 层迁至 lib/planctl_render.py，
#       主文件通过显式 import 接线，调用点不变。
# ══════════════════════════════════════════════════════════════════════════

