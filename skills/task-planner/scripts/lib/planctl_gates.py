# -*- coding: utf-8 -*-
"""planctl_gates.py — planctl 门/校验函数组（机械拆分 1/3）。

What: 从 planctl.py 迁出的门控、校验、审计判定与 machine-check 相关函数/常量。
Why: 2026-12-03 task-gate-fix-20261203-e 条15（按功能拆文件，命令行用法不变，以全量自测为准）。
     本模块只承载“门与校验”职责；共享基元从 planctl_common 取用，避免循环 import。
"""

from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any, Callable

from planctl_common import (
    ARRAY_SECTIONS,
    BOOL_FIELD,
    INT_FIELD,
    PlanctlError,
    REQUIRED_TOP_LEVEL_KEYS,
    SCHEMA_PATH,
    SCRIPT_DIR,
    SKILL_DIR,
    STR_FIELD,
    STR_LIST_FIELD,
    STR_LIST_NONEMPTY_FIELD,
    TOP_LEVEL_KEYS,
    check_plan_dir,
    json_bytes,
    now_iso,
    read_state,
    state_path,
)

try:  # pragma: no cover - 取决于运行环境
    import jsonschema as _jsonschema  # type: ignore
except ImportError:  # pragma: no cover
    _jsonschema = None

COMPLETE_GATE_TIMEOUT = 900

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

# [2026-12-03 S36/条9] What: audit-add 与 check audit 共用的审计产物绑定判定面：写入时校验
#   文件存在/非空/含结论词并落 (绝对路径, 内容 sha256)，检查时复读同一路径与哈希。
# Why: 修复缺陷9：审计检查查的是模型自己写的 APPROVED 记录，无法保证真的做过独立审计。
#   绑定子代理实际产出文件后"做过审计"才有外部凭证；哈希保证登记后内容未被替换。
AUDIT_CONCLUSION_RE = re.compile(r"APPROVED|REJECTED|VERDICT|结论", re.IGNORECASE)
AUDIT_ARTIFACT_REQUIRED = "审计记录必须绑定子代理实际产出文件（--artifact）"


def resolve_audit_artifact(raw: str | None, plan_dir: Path) -> tuple[str, str]:
    """把 --artifact 校验并解析为 (绝对路径, 内容 sha256)；任何失败抛 PlanctlError（rc=1）。

    What: 相对路径先按 cwd、再按 plan-dir 定位；文件须存在、非空且含审计结论词之一
          （APPROVED|REJECTED|VERDICT|结论，大小写不敏感）。
    Why: 绑定的是子代理实际产出文件，不是模型自报的 verdict 字符串；缺路径/空文件/无结论词
         一律在写入前拒绝，不把自报写进权威源再靠 check 兜底（修缺陷9的必经点）。
    """
    value = (raw or "").strip()
    if not value:
        raise PlanctlError(f"{AUDIT_ARTIFACT_REQUIRED} 缺失：不得仅凭模型自报 verdict 登记审计")
    given = Path(value).expanduser()
    candidates = [given] if given.is_absolute() else [Path.cwd() / given, plan_dir / given]
    path = next((p for p in candidates if p.is_file()), None)
    if path is None:
        raise PlanctlError(f"{AUDIT_ARTIFACT_REQUIRED} 文件不存在: {value}")
    try:
        data = path.read_bytes()
    except OSError as exc:
        raise PlanctlError(f"{AUDIT_ARTIFACT_REQUIRED} 文件不可读: {value}（{exc}）") from exc
    if not data:
        raise PlanctlError(f"{AUDIT_ARTIFACT_REQUIRED} 文件为空: {value}")
    if AUDIT_CONCLUSION_RE.search(data.decode("utf-8", errors="replace")) is None:
        raise PlanctlError(
            f"{AUDIT_ARTIFACT_REQUIRED} 文件缺审计结论词（APPROVED|REJECTED|VERDICT|结论）: {value}")
    return str(path.resolve()), hashlib.sha256(data).hexdigest()


def semantic_projection_hash(doc: dict[str, Any]) -> str:
    """S37: 语义投影 sha256；与 attest-plan.sh 同口径（sort_keys + 紧凑 JSON）。"""
    keys = ("goals", "requirements", "vcs", "phases", "scope_limits", "spec_baseline")
    proj = {k: doc.get(k) for k in keys}
    raw = json.dumps(proj, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
    return hashlib.sha256(raw.encode("utf-8")).hexdigest()


def record_semantic_drift(plan_dir: Path, doc: dict[str, Any]) -> None:
    """修复缺陷10：锁整文件哈希导致正常簿记必破锁（P1 活体判例），改锁语义投影。
    写入后从 .plan-attestation 只读 semantic_sha256 行；语义漂移追加一行
    {"at","field_hint","from","to"} 到 plan-drift.jsonl，使重锁抹不掉审计线索。
    未锁/旧锁无该字段 → 零副作用；IO 异常由调用方 WARN 曝光（不静默吞错）。"""
    att = plan_dir / ".plan-attestation"
    if not att.is_file():
        return
    locked = next((ln.split("=", 1)[1].strip() for ln in att.read_text(encoding="utf-8").splitlines()
                   if ln.startswith("semantic_sha256=")), "")
    if not locked:
        return
    current = semantic_projection_hash(doc)
    if current == locked:
        return
    entry = {"at": now_iso(), "field_hint": "goals,requirements,vcs,phases,scope_limits,spec_baseline",
             "from": locked, "to": current}
    with (plan_dir / "plan-drift.jsonl").open("a", encoding="utf-8") as fh:
        fh.write(json.dumps(entry, ensure_ascii=False) + "\n")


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


# ─────────────────────────────────────────────────────────────────────────────
# plan_tier 降档门（写 plan_tier 的必经点）
# ─────────────────────────────────────────────────────────────────────────────
# [2026-12-03 S34/P5-7] What: 修复缺陷7：档位可自己降（standard 改 mini 即可少过检查且收尾不复核）
#   档位顺序 standard > mini > l0-lite；cmd_set 写 plan_tier 前比对新旧值，降档须显式
#   --downgrade --reason <文字>，理由折叠空白并截 120 字作为账本 via 摘要。
# Why:  档位决定过门数量，自降档等于绕过门控且不留痕；把门放在唯一写入口（而非事后核对），
#       使「少过检查」必须先付显式声明+账本代价；摘要截断防长文本淹没账本行。
_TIER_RANK: dict[str, int] = {"standard": 2, "mini": 1, "l0-lite": 0}


def _tier_downgrade_reason(args: argparse.Namespace, old: str, new: str) -> str | None:
    """校验 plan_tier 降档声明；非降档返回 None，降档缺 --downgrade/--reason 则抛错（rc=1）。

    What: 仅在已知档位且新档位序值低于旧档位时触发；理由经空白折叠后作账本摘要。
    Why: 用 getattr 取 CLI 新增开关，兼容直接构造 Namespace 的包装层调用（缺属性不当作已声明）。
    """
    if old not in _TIER_RANK or new not in _TIER_RANK or _TIER_RANK[new] >= _TIER_RANK[old]:
        return None
    declared = bool(getattr(args, "downgrade", False))
    reason = " ".join(str(getattr(args, "reason", "") or "").split())[:120]
    if not declared or not reason:
        raise PlanctlError(
            f"降档 plan_tier {old}→{new} 必须显式 --downgrade --reason <文字>"
            "（档位自降会绕过门控，理由须留痕）")
    return reason


def _record_tier_downgrade(plan: Path, old: str, new: str, reason: str) -> None:
    """按豁免账本契约记一行 kind=DOWNGRADE，via=plan_tier 旧→新 reason=摘要。

    What: 子进程调用 <SCRIPT_DIR>/lib/waiver-log.sh record --gate planctl.py --kind DOWNGRADE --via。
    Why: 与 _record_force_waiver 同口径——账本 CLI rc 恒 0 不阻断调用方；账本缺失/失败只 WARN 曝光，
      不回滚已授权写入（R6 禁静默吞错），使降档在收尾汇总中可见可审计。
    """
    ledger = SCRIPT_DIR / "lib" / "waiver-log.sh"
    via = f"plan_tier {old}→{new} reason={reason}"
    if not ledger.is_file():
        print(f"planctl: [tier-downgrade] WARN 豁免账本缺失（{ledger}），降档未留痕: {via}",
              file=sys.stderr)
        return
    cmd = ["bash", str(ledger), "record", "--plan-dir", str(plan), "--gate", "planctl.py",
           "--kind", "DOWNGRADE", "--via", via]
    try:
        proc = subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True,
                              timeout=60)
    except (OSError, subprocess.TimeoutExpired) as exc:
        print(f"planctl: [tier-downgrade] WARN 豁免账本记录失败（{exc}）；降档写入仍继续: {via}",
              file=sys.stderr)
        return
    if proc.returncode != 0:
        detail = ((proc.stderr or proc.stdout or "").strip().splitlines() or [""])[0]
        print(f"planctl: [tier-downgrade] WARN 豁免账本 rc={proc.returncode}，未留痕：{detail}",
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


# [2026-12-03 S35/条8] What: 修复缺陷8：验证通过是自报的（vc-pass 只改状态不执行命令）——
#   vcs[].verified 是 --run 实跑凭证（at/sha256/rc），形状固定、缺一或变形即拒。
# Why: 只有完整凭证才能把「真跑过」与「手写 status=pass」区分开；收尾复核段消费同一形状，
#       若只判 isinstance(dict)，手写 `verified: {}` 也能冒充凭证让终验误报 PASS。
def _valid_vc_verified(value: Any) -> bool:
    """校验 vcs[].verified：at 为 ISO8601、sha256 为 64 位小写 hex、rc 必须为整数 0。"""
    return (
        isinstance(value, dict)
        and set(value) == {"at", "sha256", "rc"}
        and _is_iso8601(value.get("at"), allow_empty=False)
        and isinstance(value.get("sha256"), str)
        and re.fullmatch(r"[0-9a-f]{64}", value["sha256"]) is not None
        and INT_FIELD(value.get("rc")) and value["rc"] == 0
    )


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


# [2026-11-22 task-jsonderive-deploy-20261122] 顶层对象字段规格：field → (required 集, 字段谓词, 是否允许额外键)。
# What: 为 set --field 写入的对象段提供与 schema 等价的手写校验；Why: jsonschema 缺失时行为仍需一致，
#       且 config 是自由扩展对象（原行为无该字段），显式放行额外键避免误拒未来配置项。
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
        "include": STR_LIST_FIELD,
        "exclude": STR_LIST_FIELD,
        "declared_by": STR_FIELD,
        "updated_at": STR_FIELD,
    }, False),
}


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
                      "evidence": lambda v: isinstance(v, str),
                      # [2026-12-03 S35/条8] 可选 verified：存量条目无此字段继续合法；
                      # 一旦出现按实跑凭证形状校验（与 schema 叠加层同口径），禁手写空对象冒充。
                      "verified": _valid_vc_verified})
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
            # [2026-12-03 S36/条9] What: 可选产物绑定字段，出现即按绝对路径 + 64 位 sha256 校验，
            #   且两字段必须成对；Why: 修复缺陷9：审计检查查的是模型自己写的 APPROVED 记录，
            #   无法保证真的做过独立审计。存量条目两字段全无仍合法（见 required 未变）。
            "artifact": lambda v: isinstance(v, str) and bool(v.strip()) and Path(v).is_absolute(),
            "artifact_sha256": lambda v: isinstance(v, str) and re.fullmatch(r"[0-9a-f]{64}", v) is not None,
        }
        if ("artifact" in entry) != ("artifact_sha256" in entry):
            errs.append(f"{where}: artifact 与 artifact_sha256 必须同时出现（存量无绑定条目不受影响）")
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
        # [2026-12-06 task-gate-schema-consistency-20261206] What: 追加可选 note（与 schema research_item
        #   同步）；Why: check-research-footing.sh F7 wheel-check 读 research[].note 判定，原 schema
        #   additionalProperties:false 拒收该字段（rc=1 未知字段），门引导字段与校验面矛盾逼台账直写。
        #   required 不变（id/claim/source），存量无 note 条目继续合法。
        known.update({"claim": STR_FIELD, "source": STR_FIELD, "note": STR_FIELD})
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
    elif section == "activations":
        # [2026-12-07 task-satellite-migration-20261207] What: 手写校验与 schema activation_item 等价：
        #   required=skill_id/reason/phases/trigger，skill_id 非空；known 全量替换以对齐
        #   additionalProperties:false。
        # Why: 本段无 id，落入默认分支会被误报「缺 id + 未知字段」而拒写，激活机制不可用。
        known = {
            "skill_id": lambda v: isinstance(v, str) and v != "",
            "reason": STR_FIELD,
            "phases": STR_FIELD,
            "trigger": STR_FIELD,
        }
        required = {"skill_id", "reason", "phases", "trigger"}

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
            # [2026-12-03 S35/条8] What: 内存补齐 schema 的 vcs[].verified 实跑凭证对象。
            # Why: 本单元白名单只含 planctl.py，磁盘 schema 未同步；jsonschema 叠加层会以
            #       additionalProperties:false 拒绝 --run 写出的 verified，令状态迁移回滚。
            #       形状与手写校验一致（at/sha256/rc=0），仅改内存副本，其他字段语义不变。
            _vc_def = _defs.get("vc") if isinstance(_defs, dict) else None
            _vc_props = _vc_def.get("properties") if isinstance(_vc_def, dict) else None
            if isinstance(_vc_props, dict) and "verified" not in _vc_props:
                _vc_props["verified"] = {
                    "type": "object",
                    "required": ["at", "sha256", "rc"],
                    "additionalProperties": False,
                    "properties": {
                        "at": {"type": "string"},
                        "sha256": {"type": "string", "pattern": "^[0-9a-f]{64}$"},
                        "rc": {"type": "integer", "enum": [0]},
                    },
                }
            # [2026-12-03 S36/条9] What: 内存补齐 schema 的 audits[].artifact / artifact_sha256
            #   （可选字段，出现即校验形状），与手写校验同口径。
            # Why: 修复缺陷9：审计检查查的是模型自己写的 APPROVED 记录，无法保证真的做过独立审计；
            #   本单元白名单只含 planctl.py，磁盘 schema 未同步，叠加层 additionalProperties:false
            #   会拒绝新字段并回滚写入。仅改内存副本，存量条目两字段全无继续合法。
            _audit_def = _defs.get("audit") if isinstance(_defs, dict) else None
            _audit_props = _audit_def.get("properties") if isinstance(_audit_def, dict) else None
            if isinstance(_audit_props, dict):
                _audit_props.setdefault("artifact", {"type": "string", "minLength": 1})
                _audit_props.setdefault("artifact_sha256",
                                        {"type": "string", "pattern": "^[0-9a-f]{64}$"})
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



# ─────────────────────────────────────────────────────────────────────────────
# 决策门 / Git 提交门
# ─────────────────────────────────────────────────────────────────────────────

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
    [2026-12-03 S36/条9] What: 逐条复读 artifact 文件并重算 sha256；绑定失效即该条审计无效，
    以 AUDIT_ARTIFACT_INVALID + 轮次/原因显式 FAIL；两字段全无的存量条目照旧判定。
    Why: 修复缺陷9：审计检查查的是模型自己写的 APPROVED 记录，无法保证真的做过独立审计。
         文件被删/被改=外部凭证失效，静默按自报放行会重演缺陷；FAIL 文案透传到
         check-plan-audit-gate.sh 的 `[audit-gate] FAIL: JSON 权威源审计未通过:` 行。
    """
    audits = doc["audits"]
    if not audits:
        return False, "无 audit 记录（末轮审计缺失）"
    invalid: list[str] = []
    for audit in audits:
        if "artifact" not in audit and "artifact_sha256" not in audit:
            continue  # 存量条目无绑定字段：保持原判定（兼容）
        rnd = audit.get("round", "?")
        artifact = audit.get("artifact")
        expected = audit.get("artifact_sha256")
        if not isinstance(artifact, str) or not artifact.strip():
            invalid.append(f"R{rnd} artifact 缺失")
            continue
        if not isinstance(expected, str) or re.fullmatch(r"[0-9a-f]{64}", expected) is None:
            invalid.append(f"R{rnd} artifact_sha256 缺失/格式非法")
            continue
        path = Path(artifact)
        if not path.is_absolute():
            path = plan_dir / path
        if not path.is_file():
            invalid.append(f"R{rnd} 审计产物文件不存在: {artifact}")
            continue
        try:
            actual = hashlib.sha256(path.read_bytes()).hexdigest()
        except OSError as exc:
            invalid.append(f"R{rnd} 审计产物不可读: {artifact}（{exc}）")
            continue
        if actual != expected:
            invalid.append(f"R{rnd} 审计产物 sha256 不符（登记={expected} 实测={actual}）")
    if invalid:
        return False, ("AUDIT_ARTIFACT_INVALID 审计产物绑定失效（该条审计无效）: "
                       + "; ".join(invalid[:8])
                       + "（文件缺失/哈希不符/字段不齐=独立审计凭证不可核实，禁止按自报 APPROVED 放行）")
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


