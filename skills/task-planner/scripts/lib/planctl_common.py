# -*- coding: utf-8 -*-
"""planctl_common.py — planctl 拆分共享基元（常量/异常/基础 I/O）。

What: 被 planctl.py 与 lib/planctl_gates.py 共同 import 的最小共享面，避免循环 import。
Why: 2026-12-03 task-gate-fix-20261203-e 条15 机械拆分 1/3；门/校验函数迁往 planctl_gates.py，
     共享常量与基础 I/O 下沉此处，主文件与 gates 模块均从此处取用，禁止重定义。
"""

from __future__ import annotations

import datetime as dt
import json
import os
import re
import tempfile
from pathlib import Path
from typing import Any

# 路径常量：lib/ 下模块用 parents[1] 回到 scripts/，与主文件 SCRIPT_DIR 语义等价。
SCRIPT_DIR = Path(__file__).resolve().parents[1]
SKILL_DIR = SCRIPT_DIR.parent
SCHEMA_PATH = SKILL_DIR / "schemas" / "plan-state.schema.json"
REPO_ROOT = SCRIPT_DIR.parents[2]

STATE_NAME = "plan-state.json"
HISTORY_DIR = ".history"
HISTORY_LIMIT = 20

# 校验字段谓词（供 OBJECT_FIELD_SPECS / _validate_entry 共享）
STR_FIELD = lambda v: isinstance(v, str)
INT_FIELD = lambda v: isinstance(v, int) and not isinstance(v, bool)
BOOL_FIELD = lambda v: isinstance(v, bool)
STR_LIST_FIELD = lambda v: isinstance(v, list) and all(isinstance(x, str) for x in v)
STR_LIST_NONEMPTY_FIELD = lambda v: isinstance(v, list) and all(isinstance(x, str) and x != "" for x in v)

# 顶层 key 集合（validate_state 与主文件 cmd_get/cmd_set 共用）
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
    # [2026-12-07 task-satellite-migration-20261207] What: 模板声明激活卫星段（通用激活机制）。
    # Why: 核心 SKILL.md 去规则编号后，卫星按需激活；activations 缺省空表=向后兼容存量计划。
    "activations",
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
    # [2026-12-07 task-satellite-migration-20261207] What: 模板声明激活卫星段纳入通用数组段。
    # Why: add/get/update/delete 与 schema 校验复用现有 CRUD 引擎；身份键=skill_id（无 id 字段）。
    "activations",
)


class PlanctlError(Exception):
    """planctl 业务异常：统一由 main() 转 stderr + rc 1，禁止静默吞错。"""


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


# ── [2026-12-03 S42] 渲染共享基元（从 planctl.py 下沉，main + planctl_render 共用） ──
# What: _arr/_obj/_cell 是 plan-state 读写与 MD 渲染的最小通用存取器；下沉到 common 避免
#       planctl_render <-> planctl 主模块循环 import，同时保持主文件其余段的既有调用不变。
# Why: S42 机械拆分 2/3 抽 render 层；这些函数在主文件非 render 段也有广泛引用（_arr 45+处），
#      留在主文件会迫使 render 模块反向依赖主文件，故作为共享基元下沉。

def _arr(doc: dict[str, Any], key: str) -> list[dict[str, Any]]:
    """取可选数组段；缺字段或非数组时返回空表（fail-loud 由 validate 负责，render 只读）。"""
    value = doc.get(key)
    return value if isinstance(value, list) else []


def _obj(doc: dict[str, Any], key: str) -> dict[str, Any]:
    """取可选对象段；缺字段或非对象时返回空字典。"""
    value = doc.get(key)
    return value if isinstance(value, dict) else {}


def _cell(v: Any) -> str:
    """把数组/None 转成可读单元格文本（_md_table 亦做此处理，便于段内自由文本拼接）。"""
    if isinstance(v, list):
        return ", ".join(str(x) for x in v)
    return "" if v is None else str(v)
