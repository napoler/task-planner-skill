#!/usr/bin/env bash
# check-decision-evidence.sh — 决策证据门（2026-11-30 task-decision-evidence）
#
# What: 扫描 plan-state.json decisions[]，要求每个选择可追溯（有依据+可解析锚）；
#       方向性决策还必须引用第一手证据（[ev:<id>] face=availability 或 [err:<id>]）。
# Why:  决策缺锚/缺证据会让“为什么这么选”不可审计；方向变更仅凭 file:line 不能证明
#       当时探测/失败事实，易复发“凭感觉改方向”。本门将决策证据结构化为机器可判定契约。
#
# 判据:
#   D1 rationale 为空或去空白后 < 8 字符 → FAIL（无依据）
#   D2 rationale 不含任何可解析锚 → FAIL（锚不可解析）
#      可解析锚形态：
#        - file:line  path/to/file.ext:123（相对 repo 根或绝对路径），文件存在且行号 ≤ 实际行数
#        - [ev:<record-id>]  指向 evidence_faces[] 中 id 匹配记录，且 method 与 anchor 均非空
#        - [err:<error-id>] 指向 errors[] 中 id 匹配条目，且 error 非空
#   D3 方向性决策（decision+rationale 命中关键词）仅 file:line、不含有效 [ev:](face=availability)/[err:] → FAIL
#      关键词：改方向|换方向|改方案|换方案|放弃|降级|替代|回退|改用|切换|pivot|fallback|alternative|workaround
#
# 豁免:
#   - decision.id 以 CORR- 开头，且 decision/rationale 含 `[correction#` 标记，且 rationale 去空白非空 → 豁免（自动纠正登记，非选择）
#     判例：`{"id":"CORR-99","decision":"改用备用方案","rationale":""}` 无 correction# 且空 rationale → 不豁免，走 D1。
#   - created_at < 2026-12-01 → 整门 SKIP（存量兼容）；DECISION_GATE_FORCE_PLANS=1 可强制解除 legacy 截止
#   - DECISION_GATE_SKIP=1 → 整门 SKIP
#
# rc 契约:
#   0 = PASS / SKIP
#   1 = 有 FAIL（enforce 档拒交付）
#   2 = 输入/环境错误（plan-state 不可读、根非 object、decisions 非 list、某条非 object）
#
# 用法:
#   check-decision-evidence.sh <plan-dir> [--enforce|--warn]
#   默认 --enforce。plan-dir 下读取 plan-state.json。

set -uo pipefail

# [2026-12-03 S21/C-2] 留痕库定位（不参与任何判定）
# What: 只用于定位 lib/waiver-log.sh，供下方各放行分支 source 或经子进程调用。
# Why: 门脚本可从任意 cwd 被调用，脚本目录必须从 BASH_SOURCE 推导（沿用仓库其它脚本口径）。
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PLAN_DIR="${1:-}"
MODE="${2:---enforce}"

if [ -z "$PLAN_DIR" ]; then
  echo "[decision-gate] FAIL 输入错误：缺少 <plan-dir>" >&2
  exit 2
fi
if [ "$MODE" != "--enforce" ] && [ "$MODE" != "--warn" ]; then
  echo "[decision-gate] FAIL 输入错误：mode 仅支持 --enforce|--warn，实际=$MODE" >&2
  exit 2
fi

if [ "${DECISION_GATE_SKIP:-0}" = "1" ]; then
  echo "[decision-gate] SKIP: DECISION_GATE_SKIP=1"
  echo "[decision-gate] WARN SKIP DECISION_GATE_SKIP=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）"
  # [2026-12-03 S21/C-2] 豁免留痕（永不阻断）
  # What: SKIP=1 整门绕过前追加 SKIP 记录，计划目录取脚本既有参数 PLAN_DIR。
  # Why: 跳过必须可见可审计（brief §1 根因）；账本库缺失或写入失败均不得改变 rc=0。
  waiver_dir="$PLAN_DIR"
  [ -f "$CORE_SCRIPTS/lib/waiver-log.sh" ] && . "$CORE_SCRIPTS/lib/waiver-log.sh" && waiver_record --plan-dir "$waiver_dir" --gate check-decision-evidence.sh --kind SKIP --via "DECISION_GATE_SKIP=1" || true
  exit 0
fi

STATE_FILE="$PLAN_DIR/plan-state.json"
if [ ! -f "$STATE_FILE" ]; then
  echo "[decision-gate] SKIP: legacy plan（无 plan-state.json）"
  exit 0
fi

# repo root：优先 git top-level；失败则回退 plan-dir
REPO_ROOT="$(git -C "$PLAN_DIR" rev-parse --show-toplevel 2>/dev/null || true)"
if [ -z "$REPO_ROOT" ]; then
  REPO_ROOT="$(cd "$PLAN_DIR" && pwd)"
fi

python3 - "$STATE_FILE" "$MODE" "$REPO_ROOT" "$CORE_SCRIPTS" <<'PY'
import json, os, re, sys

state_file, mode, repo_root = sys.argv[1], sys.argv[2], sys.argv[3]

# D3 方向性关键词：带方向语境的短语集，避免 "替代配色方案" 误伤。
# What: 只命中明确方向变更/降级/回退语境；裸 "替代/切换/降级/放弃" 不再单独触发。
# Why:  判例——"替代配色方案" 含裸"替代"但非方向变更，应 PASS；"改用备用通道" 应触发 D3。
DIRECTIONAL_RE = re.compile(
    r"改方向|换方向|改变方向|改方案|换方案|放弃方案|放弃该方案|放弃原方案|"
    r"降级为|降级到|降级通道|改用|切换为|切换到|换用|回退到|回退为|替换为|替代方案|换个思路|"
    r"(?:改|换|切|替|调)(?:为|成|到|用)[^。；\n]{0,12}(?:方案|通道|路径|实现|策略|工具|接口|库|框架|服务|端点)|"
    r"pivot|fallback|workaround|alternative plan",
    re.IGNORECASE,
)
EV_RE = re.compile(r"\[ev:([^\]\s]+)\]")
ERR_RE = re.compile(r"\[err:([^\]\s]+)\]")
# file:line: capture path-like token ending with extension followed by :digits
# Allow absolute or relative paths, common filename chars, slashes, dots, hyphens, underscores.
FILELINE_RE = re.compile(
    r"(?<![A-Za-z0-9_\[\]])"
    r"((?:/)?(?:[A-Za-z0-9_.\-]+/)*[A-Za-z0-9_.\-]+\.[A-Za-z0-9][A-Za-z0-9_.\-]*):(\d+)"
)


def load_json(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f), None
    except Exception as e:
        return None, str(e)


def is_nonempty_str(v):
    return isinstance(v, str) and v.strip() != ""


doc, err = load_json(state_file)
if err is not None:
    print(f"[decision-gate] FAIL 输入错误：plan-state.json 不可读（{err}）")
    sys.exit(2)
if not isinstance(doc, dict):
    print("[decision-gate] FAIL 输入错误：plan-state.json 根必须是 object")
    sys.exit(2)

created_at = doc.get("created_at")
if isinstance(created_at, str) and created_at.strip() < "2026-12-01":
    if os.environ.get("DECISION_GATE_FORCE_PLANS", "0") == "1":
        print(f"[decision-gate] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at={created_at.strip()}），判定照常执行")
        # [2026-12-03 S21/C-2] 豁免留痕（永不阻断）
        # What: FORCE_PLANS=1 解除 legacy 截止属显式降级，追加 FORCE 记录。
        # Why: 降级必须可审计（brief §1 根因）；用独立 bash 进程调账本 CLI，失败只 WARN，不参与本门判定。
        import subprocess
        waiver_lib = os.path.join(sys.argv[4], "lib", "waiver-log.sh")
        if not os.path.isfile(waiver_lib):
            print("[decision-gate] WARN 豁免账本库缺失，FORCE_PLANS 留痕跳过", file=sys.stderr)
        else:
            try:
                subprocess.run(["bash", waiver_lib, "record", "--plan-dir", os.path.dirname(state_file),
                                "--gate", "check-decision-evidence.sh", "--kind", "FORCE",
                                "--via", "DECISION_GATE_FORCE_PLANS=1"], check=False)
            except Exception as exc:
                print(f"[decision-gate] WARN 豁免留痕失败：{exc}", file=sys.stderr)
    else:
        print(f"[decision-gate] SKIP: legacy plan（created_at={created_at.strip()} < 2026-12-01）")
        # [2026-12-03 S21/C-2] 豁免留痕（永不阻断）
        # What: legacy 截止 SKIP 是存量兼容放行，追加 LEGACY 记录。
        # Why: 静默放行不可审计（brief §1 根因）；留痕失败只 WARN，仍保持原 rc=0 语义。
        import subprocess
        waiver_lib = os.path.join(sys.argv[4], "lib", "waiver-log.sh")
        if not os.path.isfile(waiver_lib):
            print("[decision-gate] WARN 豁免账本库缺失，legacy 留痕跳过", file=sys.stderr)
        else:
            try:
                subprocess.run(["bash", waiver_lib, "record", "--plan-dir", os.path.dirname(state_file),
                                "--gate", "check-decision-evidence.sh", "--kind", "LEGACY",
                                "--via", "legacy created_at<2026-12-01"], check=False)
            except Exception as exc:
                print(f"[decision-gate] WARN 豁免留痕失败：{exc}", file=sys.stderr)
        sys.exit(0)

decisions = doc.get("decisions")
if decisions is None:
    print("[decision-gate] PASS: decisions 为空（无决策条目）")
    sys.exit(0)
if not isinstance(decisions, list):
    print("[decision-gate] FAIL 输入错误：decisions 必须是 list")
    sys.exit(2)

evidence_faces = doc.get("evidence_faces")
if evidence_faces is None:
    evidence_faces = []
if not isinstance(evidence_faces, list):
    print("[decision-gate] FAIL 输入错误：evidence_faces 必须是 list")
    sys.exit(2)

errors = doc.get("errors")
if errors is None:
    errors = []
if not isinstance(errors, list):
    print("[decision-gate] FAIL 输入错误：errors 必须是 list")
    sys.exit(2)

ev_by_id = {}
for item in evidence_faces:
    if isinstance(item, dict):
        eid = item.get("id")
        if isinstance(eid, str) and eid.strip():
            ev_by_id[eid.strip()] = item

err_by_id = {}
for item in errors:
    if isinstance(item, dict):
        eid = item.get("id")
        if isinstance(eid, str) and eid.strip():
            err_by_id[eid.strip()] = item


def resolve_fileline(path_str, line_no):
    # absolute or relative to repo root
    candidates = []
    if os.path.isabs(path_str):
        candidates.append(path_str)
    else:
        candidates.append(os.path.join(repo_root, path_str))
    for p in candidates:
        if os.path.isfile(p):
            try:
                with open(p, "r", encoding="utf-8", errors="replace") as f:
                    # count lines efficiently
                    n = 0
                    for n, _ in enumerate(f, 1):
                        pass
                return True, n, p
            except Exception:
                return False, 0, p
    return False, 0, candidates[0] if candidates else path_str


def has_valid_ev_anchor(rationale, require_availability=False):
    valid = []
    for m in EV_RE.finditer(rationale):
        rid = m.group(1).strip()
        rec = ev_by_id.get(rid)
        if rec is None:
            continue
        if not is_nonempty_str(rec.get("method")) or not is_nonempty_str(rec.get("anchor")):
            continue
        if require_availability and str(rec.get("face", "")).strip() != "availability":
            continue
        valid.append(rid)
    return valid


def has_valid_err_anchor(rationale):
    valid = []
    for m in ERR_RE.finditer(rationale):
        rid = m.group(1).strip()
        rec = err_by_id.get(rid)
        if rec is None:
            continue
        if not is_nonempty_str(rec.get("error")):
            continue
        valid.append(rid)
    return valid


def collect_anchor_status(rationale):
    """Return (valid_any, any_anchor_token_present, invalid_messages)."""
    invalid = []
    valid_any = False
    any_token = False

    for m in EV_RE.finditer(rationale):
        any_token = True
        rid = m.group(1).strip()
        rec = ev_by_id.get(rid)
        if rec is None:
            invalid.append(f"[ev:{rid}] 记录不存在于 evidence_faces[]")
            continue
        if not is_nonempty_str(rec.get("method")) or not is_nonempty_str(rec.get("anchor")):
            invalid.append(f"[ev:{rid}] evidence_faces 记录 method/anchor 为空")
            continue
        valid_any = True

    for m in ERR_RE.finditer(rationale):
        any_token = True
        rid = m.group(1).strip()
        rec = err_by_id.get(rid)
        if rec is None:
            invalid.append(f"[err:{rid}] 记录不存在于 errors[]")
            continue
        if not is_nonempty_str(rec.get("error")):
            invalid.append(f"[err:{rid}] errors 记录 error 为空")
            continue
        valid_any = True

    for m in FILELINE_RE.finditer(rationale):
        any_token = True
        path_str, ln_str = m.group(1), m.group(2)
        try:
            ln = int(ln_str)
        except Exception:
            invalid.append(f"{path_str}:{ln_str} 行号不可解析")
            continue
        if ln <= 0:
            invalid.append(f"{path_str}:{ln_str} 行号必须 >= 1")
            continue
        exists, actual, resolved = resolve_fileline(path_str, ln)
        if not exists:
            invalid.append(f"{path_str}:{ln} 文件不存在（解析为 {resolved}）")
            continue
        if ln > actual:
            invalid.append(f"{path_str}:{ln} 行号越界（文件实际 {actual} 行）")
            continue
        valid_any = True

    return valid_any, any_token, invalid


fails = []
checked = 0
exempted = 0

for idx, item in enumerate(decisions):
    if not isinstance(item, dict):
        print(f"[decision-gate] FAIL 输入错误：decisions[{idx}] 必须是 object")
        sys.exit(2)
    did = item.get("id")
    did_str = str(did).strip() if isinstance(did, str) else f"<index:{idx}>"
    decision_text = str(item.get("decision") or "")
    rationale_raw = item.get("rationale")
    rationale = rationale_raw if isinstance(rationale_raw, str) else ""
    rationale_stripped = rationale.strip()

    # CORR-* 豁免收紧：必须是结构化纠正来源（含 [correction# 标记）且 rationale 非空。
    # What: 防止用 CORR-* 前缀整门绕过；真实自动纠正登记应携带 correction 标记与理由。
    # Why:  判例——CORR-99 空 rationale 无 correction 标记曾被豁免 PASS，这是证据门失效。
    if isinstance(did, str) and did.strip().startswith("CORR-"):
        combined_corr = f"{decision_text}\n{rationale_stripped}"
        has_corr_marker = "[correction#" in combined_corr
        if has_corr_marker and rationale_stripped:
            exempted += 1
            continue
        # 不满足结构化来源条件：照常走 D1/D2/D3

    # [2026-12-02 task-tpi-p0-fixes] TU-* / tier-upgrade 自动决策豁免：
    # What: TU-1 等 tier-upgrade 自动决策由 tier-upgrade 机制修锚，check-complete 侧不重复误判。
    # Why:  协调器实证——tier-upgrade 自动注入决策携带 file:line/系统锚，不应被 D2/D3 误伤。
    combined_tu = f"{did_str}\n{decision_text}\n{rationale_stripped}"
    if (isinstance(did, str) and re.match(r'^TU-\d+', did.strip(), re.I)) or '[tier-upgrade]' in combined_tu.lower() or '[tier-upgrade]' in combined_tu:
        if rationale_stripped:
            exempted += 1
            continue

    checked += 1

    # D1: rationale 为空或去空白后 < 8 字符
    if len(rationale_stripped) < 8:
        fails.append(
            f"[decision-gate] FAIL {did_str} D1 无依据：rationale 为空或去空白后 < 8 字符；"
            f"修法：补充 >=8 字符的依据，并附可解析锚（file:line / [ev:<id>] / [err:<id>]）"
        )
        continue

    valid_any, any_token, invalid_msgs = collect_anchor_status(rationale_stripped)

    # D2: 无锚或锚不可解析
    if not valid_any:
        if any_token:
            detail = "；".join(invalid_msgs[:4])
            fails.append(
                f"[decision-gate] FAIL {did_str} D2 锚不可解析：{detail}；"
                f"修法：使用存在文件的 file:line，或指向 evidence_faces/errors 的有效 [ev:<id>]/[err:<id>]"
            )
        else:
            fails.append(
                f"[decision-gate] FAIL {did_str} D2 锚不可解析：rationale 未包含任何锚（file:line / [ev:<id>] / [err:<id>]）；"
                f"修法：追加至少一个可解析锚"
            )
        continue

    # D3: 方向性决策需第一手证据
    combined = f"{decision_text}\n{rationale_stripped}"
    if DIRECTIONAL_RE.search(combined):
        has_ev_avail = bool(has_valid_ev_anchor(rationale_stripped, require_availability=True))
        has_err = bool(has_valid_err_anchor(rationale_stripped))
        if not (has_ev_avail or has_err):
            fails.append(
                f"[decision-gate] FAIL {did_str} D3 方向变更无第一手证据：命中方向性关键词，但仅 file:line 或无有效 [ev:<id>(face=availability)]/[err:<id>]；"
                f"修法：补充 [ev:<id>]（face=availability, method/anchor 非空）或 [err:<id>]（error 非空）"
            )

if fails:
    for f in fails:
        print(f)
    if mode == "--warn":
        print(f"[decision-gate] WARN 档：{len(fails)} 项缺口未阻断（终验将 fail-closed）")
        sys.exit(0)
    print(f"[decision-gate] 共 {len(fails)} 项 FAIL：补齐决策依据与可解析锚后重跑")
    sys.exit(1)

print(f"[decision-gate] PASS: checked={checked} exempted={exempted} fails=0")
sys.exit(0)
PY
