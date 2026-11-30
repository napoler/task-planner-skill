#!/usr/bin/env bash
# check-research-footing.sh — 调研权重门（Research Footing Gate）
#
# What: 工程面任务执行/下结论前必须有可解析权威来源清单；同一失败重复≥2次必须先有带锚调研记录。
# Why:  用户裁决根因——“加载技能后、执行任务或下结论前，应先想一下有没有相关文档/接口说明可查；
#       工具/开发类问题，查接口查文档是最简单高效的方案，但当前技能执行过程中没做——这是核心任务错误频发的最核心原因。
#       出问题后不想着检索资料学习，只想着乱七八糟地测试。一定要提高调研与查询的权重。”
#       本门把“先查文档再动手、重复失败先调研再重试”从提示语提升为机器可判门控。
#
# 判据:
#   F1 计划期权威来源清单:
#      - 工程面任务（requirements/goals/phases 文本命中工程关键词）要求 resources[] 至少 1 条
#        且 locator 可解析（http(s):// 或 path:line 文件存在且行号在界）；否则 FAIL F1。
#      - 非工程面任务 → SKIP（打印一行）。
#   F2 重复失败必须先调研:
#      - errors[] 按 trigger(非空) 或 root_cause(非空) 归一化分组，同组 >=2 次 →
#        要求 research[] 至少 1 条 source 含可解析锚（http(s):// 或有效 path:line）；否则 FAIL F2。
#
# 兼容与 rc:
#   created_at < 2026-12-01 → 整门 SKIP
#   RESEARCH_FOOTING_SKIP=1 → SKIP
#   rc: 0=PASS/SKIP；1=有 FAIL；2=输入/环境错误（plan-state 不可读、根非 object、
#       requirements/goals/phases/resources/research/errors 类型非法）
#
# Usage: check-research-footing.sh <plan-dir|plan-state.json> [--warn|--enforce]
# Exit:  0=PASS/SKIP；1=FAIL；2=输入/环境错误
# 依赖: bash + python3
set -uo pipefail

TARGET="${1:-}"
MODE="enforce"
case "${2:-}" in
  ""|--enforce) MODE="enforce" ;;
  --warn) MODE="warn" ;;
  *) printf '[research-gate] ERROR 未知参数: %s（可用 --warn|--enforce）\n' "${2:-}" >&2; exit 2 ;;
esac
[ -n "$TARGET" ] || { printf '[research-gate] ERROR 用法: check-research-footing.sh <plan-dir|plan-state.json> [--warn|--enforce]\n' >&2; exit 2; }

[ "${RESEARCH_FOOTING_SKIP:-0}" = "1" ] && { printf '[research-gate] SKIP RESEARCH_FOOTING_SKIP=1（须在 decisions 登记理由）\n'; exit 0; }

if [ -d "$TARGET" ]; then
  PLAN_DIR="$TARGET"
  STATE_PATH="$PLAN_DIR/plan-state.json"
elif [ -f "$TARGET" ]; then
  case "$TARGET" in
    *.json) STATE_PATH="$TARGET"; PLAN_DIR="$(cd "$(dirname "$TARGET")" && pwd)" ;;
    *) PLAN_DIR="$(cd "$(dirname "$TARGET")" && pwd)"; STATE_PATH="$PLAN_DIR/plan-state.json" ;;
  esac
else
  printf '[research-gate] ERROR 路径不存在: %s\n' "$TARGET" >&2; exit 2
fi

[ -f "$STATE_PATH" ] || { printf '[research-gate] ERROR plan-state.json 不存在: %s\n' "$STATE_PATH" >&2; exit 2; }

command -v python3 >/dev/null 2>&1 || { printf '[research-gate] ERROR python3 缺失，无法解析 plan-state.json\n' >&2; exit 2; }

python3 - "$PLAN_DIR" "$STATE_PATH" "$MODE" <<'PY'
import json, os, re, sys

plan_dir, state_path, mode = sys.argv[1], sys.argv[2], sys.argv[3]

ENGINEERING_KEYWORDS = (
    "接口", "api", "sdk", "依赖", "库", "服务", "端口", "协议", "schema",
    "endpoint", "cli", "webhook", "oauth", "鉴权", "认证",
)

URL_RE = re.compile(r'https?://[^\s<>"\'`)\]}>,;]+', re.I)
# path:line anchor: capture path and line/range. Accept file.ext:123 or file.ext:123-456
PATHLINE_RE = re.compile(
    r'(?<![A-Za-z0-9_:/])'                       # not inside URL scheme-ish or identifier tail
    r'([A-Za-z0-9_./~@+\-][A-Za-z0-9_./~@+\- ]*\.[A-Za-z0-9]{1,12})'  # path with extension
    r':(\d+)(?:-(\d+))?'                          # :line or :line-line
)

SINCE = "2026-12-01"


def err(msg):
    print(f"[research-gate] ERROR {msg}", file=sys.stderr)
    sys.exit(2)


def fail(code, msg):
    fails.append((code, msg))


try:
    with open(state_path, encoding="utf-8") as fh:
        doc = json.load(fh)
except Exception as exc:
    err(f"plan-state.json 不可读: {exc}")

if not isinstance(doc, dict):
    err(f"plan-state.json 根非 object，实际为 {type(doc).__name__}")

created = str(doc.get("created_at") or "")
if created and created[:10] < SINCE:
    print(f"[research-gate] SKIP legacy(created_at={created[:10]} < {SINCE})")
    sys.exit(0)


def ensure_list_field(name):
    if name not in doc:
        return []
    v = doc.get(name)
    if v is None:
        return []
    if not isinstance(v, list):
        err(f"{name} 类型非法: 期望 list/null/缺省，实际为 {type(v).__name__}")
    return v


requirements = ensure_list_field("requirements")
goals = ensure_list_field("goals")
phases = ensure_list_field("phases")
resources = ensure_list_field("resources")
research = ensure_list_field("research")
errors = ensure_list_field("errors")

# Type-check elements for fields we inspect deeply: they must be objects where accessed.
for i, it in enumerate(requirements):
    if not isinstance(it, dict):
        err(f"requirements[{i}] 类型非法: 期望 object，实际为 {type(it).__name__}")
for i, it in enumerate(goals):
    if not isinstance(it, dict):
        err(f"goals[{i}] 类型非法: 期望 object，实际为 {type(it).__name__}")
for i, it in enumerate(phases):
    if not isinstance(it, dict):
        err(f"phases[{i}] 类型非法: 期望 object，实际为 {type(it).__name__}")
for i, it in enumerate(resources):
    if not isinstance(it, dict):
        err(f"resources[{i}] 类型非法: 期望 object，实际为 {type(it).__name__}")
for i, it in enumerate(research):
    if not isinstance(it, dict):
        err(f"research[{i}] 类型非法: 期望 object，实际为 {type(it).__name__}")
for i, it in enumerate(errors):
    if not isinstance(it, dict):
        err(f"errors[{i}] 类型非法: 期望 object，实际为 {type(it).__name__}")


def has_http_url(text):
    return bool(URL_RE.search(str(text or "")))


def resolve_pathline(text):
    """Return (ok, detail) for a path:line anchor in text. ok if file exists and line in range."""
    s = str(text or "")
    # Try each path:line match
    for m in PATHLINE_RE.finditer(s):
        raw_path = m.group(1).strip()
        line_s = m.group(2)
        end_s = m.group(3)
        try:
            line_n = int(line_s)
        except Exception:
            continue
        if line_n <= 0:
            continue
        # Resolve candidate path
        candidates = []
        if os.path.isabs(raw_path):
            candidates.append(raw_path)
        else:
            candidates.append(os.path.normpath(os.path.join(plan_dir, raw_path)))
            candidates.append(os.path.normpath(os.path.join(os.getcwd(), raw_path)))
        found = None
        for c in candidates:
            if os.path.isfile(c):
                found = c
                break
        if not found:
            continue
        # Check line range
        try:
            with open(found, encoding="utf-8", errors="replace") as fh:
                nlines = sum(1 for _ in fh)
        except Exception:
            continue
        end_n = int(end_s) if end_s else line_n
        if end_n < line_n:
            end_n = line_n
        if line_n <= nlines and end_n <= nlines:
            return True, f"{raw_path}:{line_s}" + (f"-{end_s}" if end_s else "")
    return False, ""


def locator_resolvable(locator):
    s = str(locator or "")
    if has_http_url(s):
        return True, "url"
    ok, _ = resolve_pathline(s)
    if ok:
        return True, "pathline"
    return False, ""


def source_has_anchor(source):
    s = str(source or "")
    if has_http_url(s):
        return True
    ok, _ = resolve_pathline(s)
    return ok


def norm_group_key(s):
    # normalize: lowercase, strip, collapse whitespace, strip punctuation-ish edges
    t = str(s or "").strip().lower()
    t = re.sub(r'\s+', ' ', t)
    return t


fails = []

# F1: engineering-surface task requires resolvable authority resources
task_chunks = []
for r in requirements:
    task_chunks.append(str(r.get("text") or ""))
for g in goals:
    task_chunks.append(str(g.get("text") or ""))
    task_chunks.append(str(g.get("name") or ""))
for p in phases:
    task_chunks.append(str(p.get("name") or ""))
task_text = "\n".join(task_chunks)
task_text_lower = task_text.lower()

is_engineering = any(k.lower() in task_text_lower for k in ENGINEERING_KEYWORDS)

f1_status = "SKIP"
if is_engineering:
    resolvable_any = False
    checked = 0
    for r in resources:
        checked += 1
        loc = r.get("locator")
        ok, _kind = locator_resolvable(loc)
        if ok:
            resolvable_any = True
            break
    if not resolvable_any:
        if checked == 0:
            fail("F1", "工程面任务缺权威来源清单：执行/下结论前先查官方文档或接口说明，并登记 resources[].locator（URL 或 file:line）")
        else:
            fail("F1", "工程面任务 resources[].locator 全部不可解析：执行/下结论前先查官方文档或接口说明，并登记可解析 locator（URL 或 file:line，file:line 须文件存在且行号在界）")
        f1_status = "FAIL"
    else:
        f1_status = "PASS"
        print(f"[research-gate] PASS F1: 工程面任务存在可解析权威来源（resources checked={checked}）")
else:
    print("[research-gate] SKIP F1: 非工程面任务，不强制权威来源清单")

# F2: repeated failure requires anchored research
# Group errors by trigger(non-empty) or root_cause(non-empty)
groups = {}
for i, e in enumerate(errors):
    trigger = str(e.get("trigger") or "").strip()
    root = str(e.get("root_cause") or "").strip()
    key_raw = trigger if trigger else root
    key = norm_group_key(key_raw)
    if not key:
        continue
    g = groups.setdefault(key, {"count": 0, "label": key_raw, "indices": []})
    g["count"] += 1
    g["indices"].append(i)

f2_triggered = False
for key, g in groups.items():
    if g["count"] < 2:
        continue
    f2_triggered = True
    # require at least one research entry with resolvable anchor in source
    has_research_anchor = False
    for r in research:
        src = r.get("source")
        if source_has_anchor(src):
            has_research_anchor = True
            break
    if not has_research_anchor:
        label = g["label"]
        fail("F2", f"同一失败已重复 {g['count']} 次（trigger/root_cause={label}）但仍无带锚调研记录：先查文档/资料再试，禁继续换法子乱试")
    else:
        print(f"[research-gate] PASS F2: 重复失败组（{g['label']}, count={g['count']}）已有带锚调研记录")

if not f2_triggered:
    print("[research-gate] SKIP F2: 无重复失败组（同 trigger/root_cause < 2）")

if fails:
    for code, msg in fails:
        print(f"[research-gate] FAIL {code}: {msg}")
    if mode == "warn":
        print(f"[research-gate] WARN 档：{len(fails)} 项 FAIL 未阻断（mode=warn）")
        sys.exit(0)
    sys.exit(1)

# Overall PASS (possible that F1 skipped, F2 skipped - that's still rc=0)
parts = []
parts.append(f"F1={f1_status}")
parts.append("F2=TRIGGERED" if f2_triggered else "F2=SKIP")
print(f"[research-gate] PASS: {' '.join(parts)}")
sys.exit(0)
PY
