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

# [2026-12-03 task-gate-fix-20261203-e 条15] planctl 机械拆分 1/3：
# What: 将门/校验函数组抽至 lib/planctl_gates.py，共享基元抽至 lib/planctl_common.py。
# Why: planctl.py 单文件 5k+ 行，按功能拆文件降低维护面；命令行用法不变、行为等价。
# 约束：显式名单 import（不用 from planctl_gates import *），函数体逐字节保留。
_LIB_DIR = Path(__file__).resolve().parent / "lib"
if str(_LIB_DIR) not in sys.path:
    sys.path.insert(0, str(_LIB_DIR))

from planctl_common import (  # noqa: E402
    ARRAY_SECTIONS,
    BOOL_FIELD,
    HISTORY_DIR,
    HISTORY_LIMIT,
    INT_FIELD,
    OPTIONAL_TOP_LEVEL_KEYS,
    PlanctlError,
    REQUIRED_TOP_LEVEL_KEYS,
    REPO_ROOT,
    SCHEMA_PATH,
    SCRIPT_DIR,
    SKILL_DIR,
    STATE_NAME,
    STR_FIELD,
    STR_LIST_FIELD,
    STR_LIST_NONEMPTY_FIELD,
    TOP_LEVEL_KEYS,
    _arr,
    _cell,
    _obj,
    atomic_write,
    backup_state,
    check_plan_dir,
    json_bytes,
    list_backups,
    now_iso,
    prune_history,
    read_state,
    state_path,
)
from planctl_entry_check import check_entry  # noqa: E402
from planctl_gates import (  # noqa: E402
    AUDIT_ARTIFACT_REQUIRED,
    AUDIT_CAP_MESSAGE,
    AUDIT_CONCLUSION_RE,
    CHECKS,
    COMPLETE_GATE_TIMEOUT,
    ISO_IN_FILE_RE,
    ISSUE_KEY_RE,
    ISSUE_SEVERITIES,
    ISSUE_STATES,
    OBJECT_FIELD_SPECS,
    OPEN_CI_SEVERITIES,
    OPEN_CI_STATES,
    VACUOUS_HEADS,
    _ISO_RE,
    _TIER_RANK,
    _blocking_unconfirmed_ids,
    _completion_gate,
    _git_commit_gate_check,
    _git_commit_gate_scope_files,
    _is_iso8601,
    _record_force_waiver,
    _record_tier_downgrade,
    _research_footing_gate,
    _tier_downgrade_reason,
    _valid_issue,
    _valid_vc_verified,
    _validate_entry,
    _validate_template_doc,
    audit_cap,
    audit_no_progress,
    check_audit,
    check_evidence,
    check_rvc,
    check_vc_nonvacuous,
    cmd_check,
    is_vacuous_command,
    open_ci_keys,
    parse_issues_json,
    record_semantic_drift,
    require_valid,
    resolve_audit_artifact,
    semantic_projection_hash,
    validate_state,
)
from planctl_render import (  # noqa: E402
    BUILTIN_STEP_IDS,
    GENERATED_HEADER,
    SUNIT_HEADERS,
    VIEW_NAMES,
    _EMPTY,
    _append_template_sections,
    _bullets,
    _kv_table,
    _md_table,
    _phase_match,
    _phase_no,
    _render_builtin_steps,
    _render_findings,
    _render_progress,
    _render_self_via_subprocess,
    _render_task_plan,
    _render_template_block,
    _render_verification,
    _table,
    _template_check_index,
    cmd_render,
)
from planctl_recovery import (  # noqa: E402
    BUILTIN_STEPS_PATH,
    NEXT_STEP_ASK_PREFIX,
    NEXT_STEP_CONTINUE_PREFIX,
    NEXT_STEP_TERMINAL_PREFIX,
    _BUILTIN_CMDS_CACHE,
    _SPEC_ASSET_PATTERNS,
    _SPEC_CAPS,
    _SPEC_CONVENTION_DIRS,
    _SPEC_DIM_HEAD_CHARS,
    _SPEC_RECEIPT_ID,
    _SPEC_SEED_REGISTRY,
    _SPEC_SKILL_GLOBS,
    _SPEC_TEMPLATE_DIRS,
    _SPEC_TOKEN_RE,
    _builtin_check_state,
    _builtin_commands,
    _builtin_evidence_status,
    _builtin_step_checks,
    _dedup,
    _fill_builtin_cmd,
    _first_bad_step,
    _infer_dims,
    _inject_builtin_steps,
    _load_builtin_steps,
    _recover_action_lines,
    _recover_flat,
    _recover_git_baseline_lines,
    _recover_phase_lines,
    _recover_skill_text,
    _spec_add,
    _spec_head_text,
    _spec_infer_project_root,
    _spec_rel,
    _spec_scan_candidates,
    _spec_sha12,
    _spec_suggested,
    _spec_tokens,
    cmd_disposition,
    cmd_recover,
    cmd_recover_skill,
    cmd_spec_brief,
    cmd_spec_scan,
    derive_next_step,
)

# jsonschema 为可选增强：不强行依赖；手写 validator 始终是权威判定面（环境缺包时行为一致）。
try:  # pragma: no cover - 取决于运行环境
    import jsonschema as _jsonschema  # type: ignore
except ImportError:  # pragma: no cover
    _jsonschema = None

TEMPLATE_PATH = SKILL_DIR / "templates" / "plan-state.json"
# [2026-11-25 task-json-template P1] 仓库根（scripts → task-planner → skills → repo），用于 template_ref 相对化。

TAGS_INDEX_NAME = ".tags-index.json"  # 位于 <plan-dir>/../ ，跨计划共享倒排索引
# [2026-12-03 S42] GENERATED_HEADER / VIEW_NAMES / BUILTIN_STEP_IDS 已随 render 层迁至
# lib/planctl_render.py（仅 render 使用）；主文件通过显式 import 接线。BUILTIN_GATE_* 留主文件
#（builtin 证据/门逻辑语义常量，非渲染专用）。
# [2026-12-03 S43] BUILTIN_STEPS_PATH 已迁至 lib/planctl_recovery.py（常量归属搬移）。
BUILTIN_GATE_LOCK = {"S0","B6","B8","B9","B12","B13","B14","B19"}
BUILTIN_GATE_PHASE = {"R1","B1","B10","B11"}
BUILTIN_GATE_FINAL = {"B3","B4","B7","B17","B18","B5","B16","B19F","A1"}
# [2026-12-03 task-gate-fix-20261203-a/A-4] What: 收尾检查子进程的有界超时（秒）。
# Why: 终验门链可能调用多个子门；无上限会把「写完成」永久挂住，900s 与用户任务书契约一致。

# [2026-12-03 S43] builtin/next-step 派生组（_load_builtin_steps..derive_next_step, 326行）已迁至 lib/planctl_recovery.py。
# 保留逐字节函数体；主文件通过显式 import 接线。见 planctl_recovery.py。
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
    # [2026-12-06 task-gate-schema-consistency-20261206] What: research 默认面追加 note 空串（与 schema
    #   research_item/planctl_gates 三面同步）；Why: F7 wheel-check 门引导落 research[].note，原默认面无
    #   note 导致 normalize 补默认+校验拒收逼台账直写；空串默认=存量条目行为不变。
    "research": {"claim": "", "source": "", "note": ""},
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
    # [2026-12-07 task-satellite-migration-20261207] What: activations（模板声明激活卫星）默认面。
    # Why: 身份键=skill_id（schema 无 id，与 evidence_binding 同款无 id 段）；四字段覆盖 schema required，
    #      缺省空串保证 normalize 后可直接过 schema；存量计划无 activations 段=合法空态（向后兼容）。
    "activations": {"skill_id": "", "reason": "", "phases": "", "trigger": ""},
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







# ─────────────────────────────────────────────────────────────────────────────
# 备份 / 恢复 / 历史
# ─────────────────────────────────────────────────────────────────────────────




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
    # S37: 漂移账本；失败只 WARN 不回滚（状态已成功提交）。
    try:
        record_semantic_drift(plan_dir, after)
    except OSError as exc:
        print(f"planctl: WARN plan-drift.jsonl 写入失败（状态已提交，不回滚）: {exc}", file=sys.stderr)
    return src


# ─────────────────────────────────────────────────────────────────────────────
# 调研门（写阶段拆分 / 首次开工的必经点）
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
    # [2026-12-07 task-satellite-migration-20261207] activations 无 id，skill_id 作定位键（通用 find/update/delete 的 --id 接口兼容）。
    if section == "activations":
        return str(entry.get("skill_id", "")) == str(ident)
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
    elif section == "activations":
        # [2026-12-07 task-satellite-migration-20261207] What: 无 id 段以 skill_id 为身份键。
        # Why: schema additionalProperties:false 且无 id；缺 skill_id 显式报错（不注入 id），
        #      update 时 --id 须与 skill_id 一致，避免错位覆盖。
        if not isinstance(entry.get("skill_id"), str) or not entry["skill_id"]:
            raise PlanctlError("activations: --json 需含非空 skill_id（本段无 id，以 skill_id 定位）")
        if ident and str(entry["skill_id"]) != str(ident):
            raise PlanctlError(f"activations: --json 的 skill_id={entry['skill_id']!r} 与 --id={ident!r} 不一致")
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


# [2026-12-03 task-analysis-delegation-20261203 S2 合并移植] 通用投影：避免模型手写 python -c/heredoc 解析 plan-state。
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
        # [2026-11-22 task-jsonderive-deploy-20261122] What: 支持 get --section <顶层对象/标量字段>。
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
# [2026-12-03 S43] recover 组（RECOVER_* 常量 + _recover_* + cmd_recover/cmd_recover_skill, 275行）已迁至 lib/planctl_recovery.py。
# 保留逐字节函数体；主文件通过显式 import 接线。见 planctl_recovery.py。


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
            # [2026-12-03 S36/条9] What: schema 内省面同步暴露两个可选产物绑定字段；
            # Why: 修复缺陷9：审计检查查的是模型自己写的 APPROVED 记录，无法保证真的做过独立审计；
            #      不进字段表则 Agent 按 schema 提示仍只会写自报 verdict。不改 ENTRY_DEFAULTS，
            #      避免存量条目经通用 update 被补上空 artifact 而误判无效。
            for _field in ("artifact", "artifact_sha256"):
                if _field not in fields:
                    fields.append(_field)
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
        # [2026-12-03 S34/P5-7] What: 修复缺陷7：档位可自己降（standard 改 mini 即可少过检查且收尾不复核）
        #   写 plan_tier 前过降档门：未带 --downgrade --reason 直接拒写（rc=1），带则记 DOWNGRADE 账本。
        # Why: 与 phases/outcome 的门同构图——检查挂在「不经过它就无法完成写入」的位置，
        #   失败时 doc 尚未 commit，不放过任何一条绕过口；成功后再留痕，拒写不留假账。
        _tier_old = str(doc.get("plan_tier") or "") if args.field == "plan_tier" else ""
        _downgrade_reason = None
        if args.field == "plan_tier":
            _downgrade_reason = _tier_downgrade_reason(args, _tier_old, str(value))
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
        if _downgrade_reason is not None:
            _record_tier_downgrade(plan, _tier_old, str(value), _downgrade_reason)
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
    # [2026-12-07 task-contract-writer-split S2] What: set 与 add 同口径——写条目字段前对 data 型
    #   契约值跑入口校验。Why: add 校验后若 set 不校验，换一条写路径（改值）就能绕过入口，
    #   口径必须一致；拒收发生在 hit[1] 被赋值之前，doc 未被改动，不落半成品。字段无契约即 no-op。
    _reject = check_entry(args.section, {args.field: value}, {args.field})
    if _reject:
        print(_reject, file=sys.stderr)
        return 1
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
    # [2026-12-07 task-contract-writer-split S2] What: data 型格式契约入口校验下沉到 add 写入前。
    # Why: 用户裁决 R2——坏值（SU1 判例）在入口即拒收并内嵌 good 示例，格式教学从加载期整表
    #      正反例下沉到报错点（原行为 planctl 入口零格式校验，坏值到 attest 才爆，形成返工环）。
    #      只校「本次显式供值」的字段（payload 键，含别名归一后的规范名）；默认补出的空串
    #      不参与，否则最小 id add 的历史用法被向后不兼容地拒掉。拒收时 doc 尚未改动，无副作用。
    _supplied = set(payload)
    _supplied |= {right for wrong, right in FIELD_ALIASES.get(args.section, {}).items()
                  if wrong in _supplied}
    _reject = check_entry(args.section, entry, _supplied)
    if _reject:
        # 直接打印 OE-2 格式单行（不经 PlanctlError，避免 main 再拼 "planctl: " 前缀成双前缀）。
        print(_reject, file=sys.stderr)
        return 1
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
    elif args.section == "activations":
        # [2026-12-07 task-satellite-migration-20261207] activations 无 id，skill_id 作去重身份键。
        ident = str(entry.get("skill_id", ""))
        hit = find_entry(doc, args.section, ident)
    else:
        ident = str(entry["id"])
        hit = find_entry(doc, args.section, ident)
    if hit is not None:
        # [2026-11-28 task-skill-fix-defs-20261128] What: args.id -> getattr(args,"id",None)/entry.get("id")；Why: add 子命令无 --id 属性，f-string 访问 args.id 在重复 id 报错路径触发 AttributeError（审计 DEF）；原行为=重复 id 本应报 PlanctlError「已存在」，实为 AttributeError。
        dup_id = getattr(args, "id", None) or entry.get("id") or entry.get("path") or entry.get("skill_id")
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
    # [2026-12-07 task-f4-m3-fix-20261207 S1/F4] What: update 与 add/set 同口径——整对象替换
    #   写盘前对本次显式供值的 data 型契约字段跑入口校验，字段别名归一后参与判定。
    # Why: 原行为 update（981-1006）只有 phases 闸、无 check_entry，坏值经整对象替换绕过
    #   add/set 入口校验入库（披露 F4 [entry-check-bypass:disclosed]）；拒收发生在 doc 赋值前，
    #   无半成品落盘。fields 只取 payload 键（含别名归一）与 add 同语义：默认补出的空串不参与，
    #   保持最小条目整对象替换的向后兼容。字段无契约即 no-op。
    _supplied = set(payload)
    _supplied |= {right for wrong, right in FIELD_ALIASES.get(args.section, {}).items()
                  if wrong in _supplied}
    _reject = check_entry(args.section, entry, _supplied)
    if _reject:
        print(_reject, file=sys.stderr)
        return 1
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
    """vc-pass / vc-fail 共用实现：设置 status 并刷新 updated_at。

    [2026-12-03 S35/条8] What: 修复缺陷8：验证通过是自报的（vc-pass 只改状态不执行命令）。
      --run 时实跑该 VC 条目的 command（bash -c，cwd=plan 目录上级，timeout=300s）：rc=0 才写
      pass + verified={at,sha256,rc:0}；rc≠0 保持原 status 不变，输出末 30 行 + [next] 提示，返回 3。
    Why: 状态翻转与验证执行必须在同一次动作绑定，否则 Agent 只改 status 即可把未验证项报成 pass，
      收尾门无法区分「真跑过」与「自报通过」；不带 --run 保留原行为但打一行 WARN 留痕（存量兼容）。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    hit = find_entry(doc, "vcs", args.id)
    if hit is None:
        raise PlanctlError(f"vcs 中未找到 id={args.id!r}")
    entry = hit[1]
    verified: dict[str, Any] | None = None
    if status == "pass":
        if getattr(args, "run", False):
            command = str(entry.get("command", ""))
            if not command.strip():
                print(f"[vc-pass] ✗ VC {args.id} 无可执行的 command"
                      f"（status 保持 {entry.get('status')!r}，未写 pass）", file=sys.stderr)
                print("[next] 先给该 VC 条目写真实可执行的验证命令（planctl update --section vcs）"
                      "再重跑 vc-pass --run；禁止无实跑标 pass", file=sys.stderr)
                return 3
            try:
                proc = subprocess.run(["bash", "-c", command], cwd=str(plan.parent),
                                      capture_output=True, text=True, errors="replace", timeout=300)
                rc, out, err = proc.returncode, proc.stdout or "", proc.stderr or ""
            except subprocess.TimeoutExpired as exc:
                # 超时按 GNU timeout 约定 rc=124 处理：有输出也曝光，但绝不写 pass。
                rc = 124
                out = exc.stdout.decode("utf-8", "replace") if isinstance(exc.stdout, bytes) else (exc.stdout or "")
                err = exc.stderr.decode("utf-8", "replace") if isinstance(exc.stderr, bytes) else (exc.stderr or "")
                err += "\n[vc-pass] 验证命令超时（>300s）\n"
            except OSError as exc:
                # bash 缺失/无法启动属环境问题，显式失败，不用默认值掩盖（R6）。
                print(f"[vc-pass] ✗ VC {args.id} 无法启动验证命令: {exc}"
                      f"（status 保持 {entry.get('status')!r}，未写 pass）", file=sys.stderr)
                print("[next] 修环境或改 VC 条目的 command 后重跑 vc-pass --run；禁止无实跑标 pass",
                      file=sys.stderr)
                return 3
            if rc != 0:
                tail = "\n".join((out + err).splitlines()[-30:])
                print(f"[vc-pass] ✗ VC {args.id} 实跑失败 rc={rc}"
                      f"（status 保持 {entry.get('status')!r}，未写 pass）", file=sys.stderr)
                if tail:
                    print(tail, file=sys.stderr)
                print("[next] 修该 VC 的 command 或修被验证对象后重跑 vc-pass --run；禁止无实跑标 pass",
                      file=sys.stderr)
                return 3
            verified = {"at": now_iso(),
                        "sha256": hashlib.sha256((out + err).encode("utf-8")).hexdigest(),
                        "rc": 0}
            entry["verified"] = verified
        else:
            print("[vc-pass] WARN 不带 --run 的 pass 无实跑凭证（建议 vc-pass --run）",
                  file=sys.stderr)
    entry["status"] = status
    commit_state(plan, doc)
    result: dict[str, Any] = {"id": args.id, "status": status, "updated_at": doc["updated_at"]}
    if verified is not None:
        result["verified"] = verified
    emit(result)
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
    [2026-12-03 S36/条9] What: 新写入必须带 --artifact（真实审计产出文件），落绝对路径与内容 sha256。
    Why: 修复缺陷9：审计检查查的是模型自己写的 APPROVED 记录，无法保证真的做过独立审计。
         把校验挂在写入口——不经绑定就无法完成 audit-add；缺文件/空文件/无结论词一律 rc=1，
         拒绝理由写 stderr，不留「自报即通过」的旁路。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    if find_entry(doc, "audits", str(args.round)) is not None:
        raise PlanctlError(f"audits 轮次已存在: round={args.round}")
    artifact, artifact_sha256 = resolve_audit_artifact(getattr(args, "artifact", None), plan)
    issues = parse_issues_json(getattr(args, "issues_json", None))
    payload: dict[str, Any] = {
        "round": args.round, "verdict": args.verdict, "by": args.by,
        "counts": {"C": args.c, "I": args.i, "W": args.w}, "at": now_iso(), "tags": [],
        "artifact": artifact, "artifact_sha256": artifact_sha256,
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


# [2026-12-03 S42] render 层已抽至 lib/planctl_render.py（机械拆分 2/3）。
# What: _md_table/_arr-like helpers/_render_*/cmd_render/_render_self_via_subprocess 迁出。
# Why: 条15 按功能拆文件；函数体逐字节保留，主文件通过显式 import 接线。
# 见回报「分组表」与 lib/planctl_render.py 头部约束说明。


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

# [2026-12-03 S43] spec_brief/spec infra/disposition 组（428行）已迁至 lib/planctl_recovery.py。
# 保留逐字节函数体；主文件通过显式 import 接线。见 planctl_recovery.py。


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


# [2026-12-03 S43] spec_scan 组（207行）已迁至 lib/planctl_recovery.py。
# 保留逐字节函数体；主文件通过显式 import 接线。见 planctl_recovery.py。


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
  python3 planctl.py audit-add --plan-dir <计划目录> --round 1 --verdict APPROVED --by reviewer --c 0 --i 0 --w 0 --artifact <子代理审计产出文件>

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
    # [2026-12-02 task-planctl-query-coverage-20261202 合并移植] 通用投影：避免模型手写 python -c/heredoc 解析 plan-state。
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
    # [2026-12-03 S34/P5-7] What: set 子命令新增降档声明开关与理由；默认关闭/空，行为不变。
    # Why: 降档必须显式付出声明成本才能写入；理由进账本 via 摘要，供收尾汇总审计。
    p.add_argument("--downgrade", action="store_true", default=False,
                   help="显式声明 plan_tier 降档（须同时 --reason，记 DOWNGRADE 豁免账本）")
    p.add_argument("--reason", default="",
                   help="plan_tier 降档理由（降档时必填，写入豁免账本 via 摘要）")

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
        # [2026-12-03 S35/条8] --run 只给 vc-pass：修复「验证通过是自报的」，实跑 command，
        # rc=0 才写 pass 并记凭证；缺省仍走原行为（仅 WARN），vc-fail 参数面零变化。
        if name == "vc-pass":
            p.add_argument("--run", action="store_true",
                           help="实跑该 VC 的 command，rc=0 才写 pass 并记 verified 凭证")

    p = add_cmd("audit-add", "追加审计轮次", cmd_audit_add)
    # [2026-11-22 S3] 补 help 示例减少试错（仅文案，不改参数定义）。
    # [2026-12-03 S36/条9] 示例同步带 --artifact；不写 argparse required=True（那会 rc=2），
    #   由 cmd_audit_add 抛 PlanctlError 保证缺参 rc=1 与 stderr 说明。
    p.epilog = (
        "示例（可照抄，先把 <计划目录> 换成真实目录）：\n"
        "  python3 planctl.py audit-add --plan-dir <计划目录> --round 1 --verdict APPROVED --by reviewer --c 0 --i 0 --w 0 --artifact <子代理审计产出文件>\n"
        "  python3 planctl.py audit-add --plan-dir <计划目录> --round 2 --verdict REJECTED --by reviewer --artifact <子代理审计产出文件> --issues-json '[{\"key\":\"C-1\",\"severity\":\"C\",\"state\":\"open\"}]'"
    )
    # [2026-12-03 S36/条9] What: 新写入的必填绑定参数（运行期强制，rc=1）。
    # Why: 修复缺陷9：审计检查查的是模型自己写的 APPROVED 记录，无法保证真的做过独立审计。
    p.add_argument("--artifact", default=None,
                   help="必填（新写入）：子代理实际审计产出文件路径（存在/非空且含 APPROVED|REJECTED|VERDICT|结论）")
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
