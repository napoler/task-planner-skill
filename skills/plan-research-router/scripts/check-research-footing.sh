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
#      - 工程面任务要求 resources[] 至少 1 条且 locator 可解析（http(s):// 或 path:line 文件存在且行号在界）；否则 FAIL F1。
#      - 非工程面任务 → SKIP（打印一行）。
#      - 分类优先级（显式声明 > 关键词）：RESEARCH_FOOTING_CLASS=engineering|non-engineering
#        或 tags 含 engineering/non-engineering → 直接定类；否则由 is_engineering_task() 关键词判定。
#   F2 重复失败必须先调研:
#      - errors[] 分别按 trigger 与 root_cause 归一化分组（各自独立统计），任一组 >=2 次 →
#        要求 research[] 至少 1 条 source 含可解析锚（http(s):// 或有效 path:line）；否则 FAIL F2。
#        命中信息打印是 trigger 还是 root_cause 分组。
#
# 兼容与 rc:
#   created_at < 2026-12-01 → 整门 SKIP；RESEARCH_FOOTING_FORCE_PLANS=1 可强制解除 legacy 截止
#   RESEARCH_FOOTING_SKIP=1 → SKIP
#   F7 另设独立 legacy 截止 F7_SINCE=2026-12-06（上线日）：created_at < F7_SINCE 的计划 F7 SKIP（不追溯存量，Rule 130.2）
#   rc: 0=PASS/SKIP；1=有 FAIL；2=输入/环境错误（plan-state 不可读、根非 object、
#       requirements/goals/phases/resources/research/errors 类型非法）
#
# Usage: check-research-footing.sh <plan-dir> [--warn|--enforce] [--only F1|F2|F4|F5|F6|F7]
# Exit:  0=PASS/SKIP；1=FAIL；2=输入/环境错误
# 依赖: bash + python3
# [2026-12-03 task-gate-fix-20261203-a/A-1] --only 可出现在参数任意位置；不带该参数时原参数解析与输出逐字节不变。
# [2026-12-05 task-research-first-20261205] F4 第三出口 PASS(in-repo-sufficient)（Rule 130.3：decisions [in-repo-sufficient]+理由 ∧ 内仓锚可解析）
#                                            + F7 wheel-check（Rule 130.2：工程面须有现成方案检索记录，note 前缀 [wheel-check]+decision=reuse|adapt|build+锚）
set -uo pipefail

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# [2026-12-03 task-gate-fix-20261203-a/A-1] --only 预扫描：从参数流摘出 --only <code>，
# 剩余参数交还下方原有解析逻辑；这样缺省路径的 TARGET/MODE 取值、错误文案与输出顺序完全沿用旧实现。
# --only 出现时把位置参数规整到 mode 标志之前（支持 --only 出现在任意位置）；缺省时保持原顺序。
ONLY=""
_has_only=0
_filtered=()
_targets=()
_modes=()
_need_only=0
for _arg in "$@"; do
  if [ "$_need_only" -eq 1 ]; then
    case "$_arg" in
      F1|F2|F4|F5|F6|F7) ONLY="$_arg" ;;
      *) printf '[research-gate] ERROR --only 取值非法: %s（可用 F1|F2|F4|F5|F6|F7）\n' "$_arg" >&2; exit 2 ;;
    esac
    _need_only=0
    continue
  fi
  case "$_arg" in
    --only) _has_only=1; _need_only=1 ;;
    --warn|--enforce) _modes+=("$_arg") ;;
    *) _targets+=("$_arg") ;;
  esac
  _filtered+=("$_arg")
done
if [ "$_need_only" -eq 1 ]; then
  printf '[research-gate] ERROR --only 缺少取值（可用 F1|F2|F4|F5|F6|F7）\n' >&2
  exit 2
fi
_args=()
if [ "$_has_only" -eq 1 ]; then
  if [ "${#_targets[@]}" -gt 0 ]; then _args+=("${_targets[@]}"); fi
  if [ "${#_modes[@]}" -gt 0 ]; then _args+=("${_modes[@]}"); fi
elif [ "${#_filtered[@]}" -gt 0 ]; then
  _args+=("${_filtered[@]}")
fi
if [ "${#_args[@]}" -gt 0 ]; then set -- "${_args[@]}"; else set --; fi

TARGET="${1:-}"
MODE="enforce"
case "${2:-}" in
  ""|--enforce) MODE="enforce" ;;
  --warn) MODE="warn" ;;
  *) printf '[research-gate] ERROR 未知参数: %s（可用 --warn|--enforce）\n' "${2:-}" >&2; exit 2 ;;
esac
[ -n "$TARGET" ] || { printf '[research-gate] ERROR 用法: check-research-footing.sh <plan-dir|plan-state.json> [--warn|--enforce]\n' >&2; exit 2; }

# [2026-12-03 task-gate-fix-20261203-a/A-7] SKIP 分支记一行豁免账本；账本库缺失或调用失败均不阻断本门。
[ "${RESEARCH_FOOTING_SKIP:-0}" = "1" ] && {
  printf '[research-gate] SKIP RESEARCH_FOOTING_SKIP=1（须在 decisions 登记理由）\n'
  printf '[research-gate] WARN SKIP RESEARCH_FOOTING_SKIP=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）\n'
  _skip_dir="$TARGET"
  [ -f "$_skip_dir" ] && _skip_dir="$(cd "$(dirname "$_skip_dir")" && pwd)"
  if [ -f "$CORE_SCRIPTS/lib/waiver-log.sh" ]; then
    bash "$CORE_SCRIPTS/lib/waiver-log.sh" record --plan-dir "$_skip_dir" --gate check-research-footing.sh \
      --kind SKIP --via "RESEARCH_FOOTING_SKIP=1" >/dev/null 2>&1 \
      || printf '[research-gate] WARN 豁免账本记录失败（SKIP/RESEARCH_FOOTING_SKIP=1）\n' >&2
  fi
  exit 0
}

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

python3 - "$PLAN_DIR" "$STATE_PATH" "$MODE" "$ONLY" "$SCRIPT_DIR" <<'PY'
import json, os, re, subprocess, sys

plan_dir, state_path, mode = sys.argv[1], sys.argv[2], sys.argv[3]
# [2026-12-03 task-gate-fix-20261203-a/A-1] --only 只在 Python 侧做输出与 FAIL 过滤；
# 缺省时保持原样直接 print，保证逐字节向后兼容。
only = sys.argv[4] if len(sys.argv) > 4 else ""
script_dir = sys.argv[5] if len(sys.argv) > 5 else ""
_real_print = print
_out_lines = []
_last_code = None
_ONLY_CODE_RE = re.compile(r'^\[research-gate\] (?:PASS|FAIL|SKIP|WARN) (F[1-7])\b')


def print(*args, **kwargs):  # noqa: A001 -- 仅 --only 模式聚合 stdout；stderr 永远直通
    """--only 模式下暂存门输出供按项过滤；其它模式原样打印，保持旧行为。"""
    if kwargs.get("file") is sys.stderr:
        _real_print(*args, **kwargs)
        return
    line = " ".join(str(a) for a in args)
    if only:
        _out_lines.append(line)
    else:
        _real_print(*args, **kwargs)


def flush_only():
    """--only 模式下按 code 过滤并放出暂存输出；缺省模式为 no-op。"""
    global _last_code
    if not only:
        return
    _last_code = None
    for line in _out_lines:
        m = _ONLY_CODE_RE.match(line)
        if m:
            _last_code = m.group(1)
            if _last_code == only:
                _real_print(line)
            continue
        if line.startswith(("[research-gate] PASS: ", "[research-gate] WARN 档：")):
            continue  # 汇总行由成功路径单独输出；warn 档汇总不属于任何单项
        if _last_code is None or _last_code == only:
            _real_print(line)  # 整门级提示（legacy/FORCE）或归属当前项的裸 WARN


def waiver_record(kind, via, note=""):
    """按 A-7 契约调用豁免账本 CLI；账本缺失时跳过，失败时仅 WARN，不阻断门判定。"""
    ledger = os.path.join(script_dir, "lib", "waiver-log.sh")
    if not os.path.isfile(ledger):
        return  # A-7: 账本库由轨道 C 提供，未部署时静默跳过
    cmd = ["bash", ledger, "record", "--plan-dir", plan_dir,
           "--gate", "check-research-footing.sh", "--kind", kind, "--via", via]
    if note:
        cmd.extend(["--note", note])
    try:
        proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    except OSError as exc:
        _real_print(f"[research-gate] WARN 豁免账本调用失败（{kind}/{via}: {exc}）", file=sys.stderr)
        return
    if proc.returncode != 0:
        _real_print(f"[research-gate] WARN 豁免账本记录失败（{kind}/{via} rc={proc.returncode}: {proc.stderr.strip()}）", file=sys.stderr)

# ASCII 词表：词边界匹配，避免 "capital" 命中 "api" 等裸子串误判。
# What: 仅在 token 前后非 [a-z0-9] 时命中（大小写不敏感）；允许词内常见扩展
#       (s/es/2/3/file/ignore/compose/js/py)，以覆盖 APIs/Dockerfile/OAuth2/HTTP2/gitignore。
# Why:  裸子串 "api" 会误伤 capital；纯词边界又漏掉复数/复合词工程 token。
#       扩展后缀白名单保持保守：扩展后仍要求右侧非 [a-z0-9]，故 "capital" 不命中。
ASCII_ENGINEERING_TOKENS = (
    "api", "sdk", "cli", "endpoint", "webhook", "oauth", "graphql",
    "http", "https", "json", "yaml", "sql", "docker", "k8s", "git",
    "npm", "pip", "ssh", "tcp", "udp",
    "dockerfile", "docker-compose", "kubernetes", "gitignore", "oauth2", "http2",
    "grpc", "protobuf", "websocket",
)
_ASCII_TOKEN_EXT = r"(?:s|es|2|3|file|ignore|compose|js|py)?"
ASCII_ENGINEERING_RES = [
    re.compile(r"(?<![a-z0-9])" + re.escape(t) + _ASCII_TOKEN_EXT + r"(?![a-z0-9])", re.I)
    for t in ASCII_ENGINEERING_TOKENS
]

# 中文/复合词表：去掉裸 "库"/"服务"，改为复合词，避免 "社区养老服务" 误判。
# Why: 裸 "库"/"服务" 在通用中文语境高频误命中；复合词保留工程语义。
CJK_ENGINEERING_KEYWORDS = (
    "接口", "依赖", "端口", "协议", "鉴权", "认证", "脚本", "部署",
    "构建", "编译", "代码", "函数", "模块", "数据库", "微服务",
    "服务端", "服务器", "环境变量", "日志", "配置文件", "依赖库",
    "类型系统", "单元测试", "集成测试",
)

URL_RE = re.compile(r'https?://[^\s<>"\'`)\]}>,;]+', re.I)
# path:line anchor: capture path and line/range. Accept file.ext:123 or file.ext:123-456
PATHLINE_RE = re.compile(
    r'(?<![A-Za-z0-9_:/])'                       # not inside URL scheme-ish or identifier tail
    r'([A-Za-z0-9_./~@+\-][A-Za-z0-9_./~@+\- ]*\.[A-Za-z0-9]{1,12})'  # path with extension
    r':(\d+)(?:-(\d+))?'                          # :line or :line-line
)

SINCE = "2026-12-01"
# [2026-12-05 task-research-first-20261205] F7 独立 legacy 截止（上线日）：不追溯存量计划（Rule 130.2 增补时点划分）
F7_SINCE = "2026-12-06"


def err(msg):
    print(f"[research-gate] ERROR {msg}", file=sys.stderr)
    flush_only()  # [2026-12-03 A-1] 输入错误前放出已暂存的整门级提示，避免丢输出
    sys.exit(2)


def fail(code, msg):
    # [2026-12-03 A-1] --only 只判定被选中项：其它项的失败不进入 fails，因而不影响 rc。
    if only and only != code:
        return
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
    if os.environ.get("RESEARCH_FOOTING_FORCE_PLANS", "0") == "1":
        print(f"[research-gate] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at={created[:10]}），判定照常执行")
        # [2026-12-03 task-gate-fix-20261203-a/A-7] FORCE 分支留痕（kind=FORCE）。
        waiver_record("FORCE", "RESEARCH_FOOTING_FORCE_PLANS=1")
    else:
        # [2026-12-03 task-gate-fix-20261203-a/A-7] legacy 截止 SKIP 留痕（kind=LEGACY）。
        print(f"[research-gate] SKIP legacy(created_at={created[:10]} < {SINCE})")
        waiver_record("LEGACY", "created_at<2026-12-01")
        flush_only()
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
tags = ensure_list_field("tags")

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
for i, it in enumerate(tags):
    if not isinstance(it, (str, dict)):
        err(f"tags[{i}] 类型非法: 期望 str/object，实际为 {type(it).__name__}")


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
    # What: 两端去常见标点，内部折叠空白；使 "registry timeout" 与 "registry timeout." 同组。
    # Why:  F2 同因归组不能被尾标点打散，否则重复失败漏判。
    t = str(s or "").strip().lower()
    t = re.sub(r'\s+', ' ', t)
    t = t.strip(" \t\r\n.,;:!?。；，、()（）[]【】")
    return t


def _tag_texts(tag_items):
    out = []
    for it in tag_items:
        if isinstance(it, str):
            out.append(it)
        elif isinstance(it, dict):
            # common shapes: {"name":"engineering"} / {"tag":"engineering"} / {"value":"..."}
            for k in ("name", "tag", "value", "label", "id"):
                v = it.get(k)
                if isinstance(v, str) and v.strip():
                    out.append(v)
    return out


def explicit_task_class(env_val, tag_items):
    """Return 'engineering'|'non-engineering'|None from explicit declaration.

    What: env RESEARCH_FOOTING_CLASS 优先；其次 tags 含 engineering/non-engineering。
    Why:  关键词启发式存在误判/漏判（capital/api 子串、"社区养老服务"、"修复部署脚本..."），
          显式声明提供数据驱动逃生口，优先于关键词。
    """
    v = str(env_val or "").strip().lower()
    if v in ("engineering", "eng"):
        return "engineering"
    if v in ("non-engineering", "non_engineering", "nonengineering", "writing", "doc", "non-eng"):
        return "non-engineering"
    tag_norm = {norm_group_key(t) for t in _tag_texts(tag_items)}
    has_eng = "engineering" in tag_norm
    has_non = "non-engineering" in tag_norm or "non_engineering" in tag_norm or "nonengineering" in tag_norm
    if has_non and not has_eng:
        return "non-engineering"
    if has_eng and not has_non:
        return "engineering"
    # ambiguous both present -> no forced override, fall back to keyword heuristic
    return None


def is_engineering_task(text):
    """Keyword heuristic for engineering-surface task classification.

    What: ASCII token 用词边界正则匹配；中文用复合词子串匹配（已移除裸 "库"/"服务"）。
    Why:  误判判例——"capital" 含 "api" 子串曾误判为工程；"社区养老服务" 含裸 "服务" 误判；
          漏判判例——"修复部署脚本的退出码错误并补测试" 应判工程。词边界 + 复合词修正两类偏差。
    """
    s = str(text or "")
    lower = s.lower()
    for rx in ASCII_ENGINEERING_RES:
        if rx.search(lower):
            return True
    for k in CJK_ENGINEERING_KEYWORDS:
        if k in s:
            return True
    return False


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

explicit_class = explicit_task_class(os.environ.get("RESEARCH_FOOTING_CLASS"), tags)
if explicit_class == "engineering":
    is_engineering = True
    class_reason = "explicit"
elif explicit_class == "non-engineering":
    is_engineering = False
    class_reason = "explicit-non-engineering"
else:
    is_engineering = is_engineering_task(task_text)
    class_reason = "keyword"

def _has_noneng_rationale(decisions_list):
    for d in decisions_list:
        if not isinstance(d, dict):
            continue
        blob = f"{d.get('decision','')}\n{d.get('rationale','')}".lower()
        if "non-engineering" in blob or "非工程" in blob:
            return True
    return False

decisions = ensure_list_field("decisions")
for i, it in enumerate(decisions):
    if not isinstance(it, dict):
        err(f"decisions[{i}] 类型非法: 期望 object，实际为 {type(it).__name__}")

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
        print(f"[research-gate] PASS F1: 工程面任务存在可解析权威来源（resources checked={checked}, class={class_reason}）")
else:
    if class_reason == "explicit-non-engineering":
        if _has_noneng_rationale(decisions):
            print("[research-gate] SKIP F1: 非工程面任务，不强制权威来源清单（显式声明non-engineering，已登记理由）")
            print("[research-gate] WARN 显式声明 non-engineering（已登记理由）")
        else:
            fail("F1", "显式声明 non-engineering 但 decisions[] 未登记理由（须 add --section decisions 写明为何非工程面）")
            f1_status = "FAIL"
    else:
        print("[research-gate] SKIP F1: 非工程面任务，不强制权威来源清单（关键词未命中工程面）")

# F2: repeated failure requires anchored research
# What: 分别按 trigger 与 root_cause 归组计数，任一组 >=2 即触发 F2。
# Why:  旧实现用 `key = trigger if trigger else root`（root 仅兜底），当同 root_cause 以不同
#       trigger 复现时漏判；分别归组可覆盖「同根因不同触发面」的重复失败模式。
trigger_groups = {}
root_groups = {}
for i, e in enumerate(errors):
    trigger = str(e.get("trigger") or "").strip()
    root = str(e.get("root_cause") or "").strip()
    tkey = norm_group_key(trigger)
    rkey = norm_group_key(root)
    if tkey:
        g = trigger_groups.setdefault(tkey, {"count": 0, "label": trigger, "indices": []})
        g["count"] += 1
        g["indices"].append(i)
    if rkey:
        g = root_groups.setdefault(rkey, {"count": 0, "label": root, "indices": []})
        g["count"] += 1
        g["indices"].append(i)

f2_triggered = False

def _check_f2_groups(groups, kind):
    global f2_triggered
    for _k, g in groups.items():
        if g["count"] < 2:
            continue
        f2_triggered = True
        has_research_anchor = any(source_has_anchor(r.get("source")) for r in research)
        if not has_research_anchor:
            label = g["label"]
            fail("F2", f"同一失败已重复 {g['count']} 次（按 {kind} 分组: {label}）但仍无带锚调研记录：先查文档/资料再试，禁继续换法子乱试")
        else:
            print(f"[research-gate] PASS F2: 重复失败组（按 {kind} 分组: {g['label']}, count={g['count']}）已有带锚调研记录")

_check_f2_groups(trigger_groups, "trigger")
_check_f2_groups(root_groups, "root_cause")

if not f2_triggered:
    print("[research-gate] SKIP F2: 无重复失败组（trigger/root_cause 各自分组均 < 2）")

# ─── F4 网络调研配额（97.9.4，2026-12-01；2026-12-02 优化：数据量硬门+时间校验）─────
# 口径（用户裁决 2026-12-02）：时间自报可造假，故**数据量（字节）为硬门**——
# 由 research-sweep.sh 的 research-volume.json 机器实测（与 META 同源，不可自报）；
# 时间占比仅作一致性校验：与数据量占比偏差 >20pp → WARN（提示"看了很多但没产出"/"刷短结果"）。
# sidecar 缺失时回退到 research[] 条目计数（向后兼容历史计划）。
NET_RATIO_MIN = 0.5
VOL_DRIFT_MAX = 0.20


def _is_net_source(s):
    s = str(s or "").strip().lower()
    return s.startswith("http://") or s.startswith("https://") or s.startswith("net:")


sourced = [r for r in research if str(r.get("source") or "").strip()]
net_n = sum(1 for r in sourced if _is_net_source(r.get("source")))

_vol = {}
_vpath = os.path.join(plan_dir, "research-volume.json")
if os.path.isfile(_vpath):
    try:
        _vol = json.load(open(_vpath, encoding="utf-8"))
    except Exception as exc:
        print(f"[research-gate] WARN F4: research-volume.json 解析失败（{exc}），回退条目计数")


def _v(layer, key):
    try:
        return float((_vol.get(layer) or {}).get(key) or 0)
    except Exception:
        return 0.0


_layers = ("local", "history", "network", "corpus")
data_total = sum(_v(l, "bytes") for l in _layers)
data_net = _v("network", "bytes")
time_total = sum(_v(l, "ms") for l in _layers)
time_net = _v("network", "ms")
ratio_data = (data_net / data_total) if data_total > 0 else None
ratio_time = (time_net / time_total) if time_total > 0 else None
ratio_entries = (net_n / len(sourced)) if sourced else None


def _offline_evidenced():
    # 离线豁免须是"真探针证据"：不只 target/status，还要有 A3 同级最小形状
    # （face=availability + method + anchor 的 rc/ts/scope/out_sha），防空壳伪造。
    def _probe_shaped(x):
        if not isinstance(x, dict) or x.get("face") != "availability":
            return False
        if str(x.get("target") or "") != "network" or str(x.get("status") or "") != "UNREACHABLE":
            return False
        if not str(x.get("method") or "").strip():
            return False
        a = str(x.get("anchor") or "")
        return all(k in a for k in ("rc=", "ts=", "scope=", "out_sha="))
    return [x for x in (doc.get("evidence_faces") or []) if _probe_shaped(x)]


# [2026-12-05 task-research-first-20261205] F4 第三出口（Rule 130.3）：内仓来源充分声明。
# 判据（双闸防滥用）：
#   ① decisions[] 任一条 decision/rationale 含字面 [in-repo-sufficient] 且理由非空（去空白 ≥8 字符，
#      对齐 97.10.1 D1 rationale 判据）
#   ② research[] ≥1 条内仓锚可解析：local:/history:/corpus: 前缀直接认可；path:line 须文件存在+行号在界
def _inrepo_sufficient_declared():
    for d in decisions:
        if not isinstance(d, dict):
            continue
        blob = f"{d.get('decision','')}\n{d.get('rationale','')}"
        m = re.search(r"\[in-repo-sufficient\]([^\n]*)", blob)
        if m and len(m.group(1).strip()) >= 8:
            break
    else:
        return False
    for r in sourced:
        s = str(r.get("source") or "").strip()
        low = s.lower()
        if low.startswith(("local:", "history:", "corpus:")):
            return True
        pm = PATHLINE_RE.search(s)
        if pm:
            p = pm.group(1).strip()
            if os.path.isfile(p):
                try:
                    n_lines = sum(1 for _ in open(p, encoding="utf-8", errors="ignore"))
                except OSError:
                    continue
                ln = int(pm.group(2))
                if 1 <= ln <= n_lines:
                    return True
    return False


# [2026-12-02 task-tpi-p0-fixes] 显式声明非工程面时 F4 豁免，避免空壳证据伪造 SKIP。
# [2026-12-03 task-gate-fix-20261203-a/A-5/I8] 关键词判非工程面致 F1 SKIP 时 F4 同样 SKIP，
# 但必须打可见 WARN 并记行豁免账本（kind=SKIP, via=F4:keyword-non-engineering）——
# 与「显式声明」路径分开留痕，便于审计区分自动判定与人工声明。
_noneng_explicit = (explicit_class == "non-engineering") or _has_noneng_rationale(decisions)
# 注意：decisions 里的非工程理由属「显式声明」，沿用旧 SKIP F4 文案，避免把人工声明误判为关键词豁免。
_keyword_noneng = (class_reason == "keyword") and (not is_engineering) and (f1_status == "SKIP") and (not _noneng_explicit)
_f4_applicable = is_engineering or (f1_status == "FAIL") or (not _noneng_explicit)
if _keyword_noneng:
    _f4_applicable = False
if not _f4_applicable:
    if _keyword_noneng:
        f4_status = "SKIP(keyword-non-engineering)"
        print("[research-gate] WARN F4 SKIP: 关键词判非工程面（未显式声明）")
        if not only or only == "F4":
            waiver_record("SKIP", "F4:keyword-non-engineering", note="F1 关键词判非工程面 SKIP，F4 跟随豁免")
    else:
        f4_status = "SKIP(non-engineering)"
        print("[research-gate] SKIP F4: 已显式声明非工程面，本任务不按工程面网络配比硬判；"
              "如实际为工程面，请补 resources[].locator(官方文档/接口 path:line) 或显式 RESEARCH_FOOTING_CLASS=engineering 并登记 decisions 理由后重跑")
elif ratio_data is not None:
    if ratio_data >= NET_RATIO_MIN:
        f4_status = f"PASS(data {data_net:.0f}/{data_total:.0f}B)"
        print(f"[research-gate] PASS F4: 网络数据量 {data_net:.0f}/{data_total:.0f} 字节 ≥50%")
    elif _offline_evidenced():
        f4_status = "PASS(offline-evidenced)"
        print("[research-gate] PASS F4: 网络不可达已持 probe 证据（UNREACHABLE），豁免网络配比")
    elif _inrepo_sufficient_declared():
        f4_status = "PASS(in-repo-sufficient)"
        print("[research-gate] PASS F4: 内仓来源充分声明在案（Rule 130.3：调研对象=本仓语义，无外部依赖面），豁免网络配比")
    else:
        f4_status = f"FAIL(data {ratio_data:.0%})"
        fail("F4", f"网络数据量不足：{data_net:.0f}/{data_total:.0f} 字节 < 50%；"
                   "网络允许时应至少一半调研来自网络；确属离线请先跑 probe-channel.sh --channel network 留 UNREACHABLE 证据；"
                   "确属纯内仓任务（调研对象=本仓语义，无外部依赖面）请在 decisions 登记 [in-repo-sufficient]+理由（Rule 130.3），"
                   "或显式 RESEARCH_FOOTING_CLASS=non-engineering 并在 decisions 登记理由。")
elif len(sourced) < 3:
    print(f"[research-gate] SKIP F4: 无 volume sidecar 且调研条目仅 {len(sourced)} 条（<3），不判网络配比")
    f4_status = "SKIP"
elif ratio_entries >= NET_RATIO_MIN:
    f4_status = f"PASS(entries {net_n}/{len(sourced)}（无 volume，回退条目计数）"
    print(f"[research-gate] PASS F4: 网络来源 {net_n}/{len(sourced)} ≥50%（无 volume，回退条目计数）")
elif _offline_evidenced():
    f4_status = "PASS(offline-evidenced)"
    print("[research-gate] PASS F4: 网络不可达已持 probe 证据（UNREACHABLE），豁免网络配比")
elif _inrepo_sufficient_declared():
    f4_status = "PASS(in-repo-sufficient)"
    print("[research-gate] PASS F4: 内仓来源充分声明在案（Rule 130.3），豁免网络配比")
else:
    f4_status = f"FAIL(entries {net_n}/{len(sourced)})"
    fail("F4", f"网络调研不足：research[] 中网络来源 {net_n}/{len(sourced)} < 50%；"
               "网络允许时应至少一半走网络；确属离线请先跑 probe-channel.sh --channel network 留 UNREACHABLE 证据；"
               "确属纯内仓任务请在 decisions 登记 [in-repo-sufficient]+理由（Rule 130.3）。")

# 时间/数据量一致性（不阻断；偏差过大提示"耗时不产出"或"短结果刷量"）
if ratio_data is not None and ratio_time is not None and abs(ratio_time - ratio_data) > VOL_DRIFT_MAX:
    print(f"[research-gate] WARN F4: 时间占比 {ratio_time:.0%} 与数据量占比 {ratio_data:.0%} 偏差 >20pp；"
          "请在 decisions 说明（如网络多为短事实/长文阅读耗时）")

# ─── F5 本地语料消费（97.9.5）────────────────────────────────────────────
# 声明面 = 项目根 .source-registry.tsv（Rule 115，开放标签，机制零写死目录）。
# 消费面 = research[].source 以 corpus: 开头的条目数 ≥ max(10, ceil(5%*声明数))。
# Why: 115.3 source-gate 只要求 must|na+理由，无数量下限，「500 本只引 1 本」可过关。
def _project_root():
    env_root = os.environ.get("RESEARCH_FOOTING_ROOT", "").strip()
    if env_root and os.path.isdir(env_root):
        return env_root
    d = os.path.abspath(plan_dir)
    for _ in range(12):
        if os.path.isdir(os.path.join(d, ".git")) or os.path.isfile(os.path.join(d, ".source-registry.tsv")):
            return d
        nd = os.path.dirname(d)
        if nd == d:
            break
        d = nd
    return ""


_proj = _project_root()
_reg = os.path.join(_proj, ".source-registry.tsv") if _proj else ""
# 去重覆盖率（2026-12-02 优化）：统计"被引用的不同语料文件数"，
# 反复引同一本不再凑数（旧口径=条目计数，10 条同书即可过关）。
_corpus_set = set()
for r in sourced:
    src = str(r.get("source") or "").strip()
    if src.lower().startswith("corpus:"):
        path = src[len("corpus:"):].strip()
        # 去掉行号后缀 :N / :N:M，保留文件路径
        path = re.sub(r":\d+(?::\d+)?$", "", path)
        if path:
            _corpus_set.add(path)
corpus_distinct = len(_corpus_set)
if not _reg or not os.path.isfile(_reg):
    print("[research-gate] SKIP F5: 无 .source-registry.tsv（未声明本地参考语料）")
    f5_status = "SKIP"
else:
    try:
        _rows = [ln for ln in open(_reg, encoding="utf-8").read().splitlines()
                 if ln.strip() and not ln.lstrip().startswith("#")]
    except Exception:
        _rows = []
    n_decl = len(_rows)
    if n_decl == 0:
        print("[research-gate] SKIP F5: .source-registry.tsv 零声明")
        f5_status = "SKIP"
    else:
        min_refs = int(os.environ.get("RESEARCH_CORPUS_MIN_REFS", "0") or 0)
        if min_refs <= 0:
            # 覆盖率下限：max(10, 5%)，且不得超过声明总数（小语料可满足）
            min_refs = max(1, min(n_decl, max(10, (n_decl * 5 + 99) // 100)))
        if corpus_distinct >= min_refs:
            f5_status = f"PASS(distinct {corpus_distinct}/{n_decl})"
            print(f"[research-gate] PASS F5: 语料去重覆盖 {corpus_distinct} 种 ≥ 阈值 {min_refs}（声明 {n_decl} 条）")
            _ledger = False
            for _fn in ("progress.md", "findings.md", "delivery-summary.md"):
                _fp = os.path.join(plan_dir, _fn)
                if os.path.isfile(_fp):
                    try:
                        if "语料消费台账" in open(_fp, encoding="utf-8").read():
                            _ledger = True
                            break
                    except Exception:
                        pass
            if not _ledger:
                print("[research-gate] WARN F5: 未见「语料消费台账」节（建议记引用清单与未用理由）")
        else:
            f5_status = f"FAIL(distinct {corpus_distinct}/{n_decl})"
            fail("F5", f"本地语料覆盖不足：声明 {n_decl} 种，去重后被引用仅 {corpus_distinct} 种（阈值 {min_refs}）；"
                       "同一语料重复引用不计，参考语料必须实际覆盖")

# ─── F6 通道多样性（WARN，不阻断）────────────────────────────────────────
def _src_kind(s):
    s = str(s or "").strip().lower()
    if s.startswith("http://") or s.startswith("https://") or s.startswith("net:"):
        return "net"
    for p in ("local:", "history:", "corpus:"):
        if s.startswith(p):
            return p[:-1]
    # 未识别前缀保留其名字（避免 foo:/bar: 折叠成同一个 other 低估多样性）
    if ":" in s:
        return s.split(":", 1)[0][:16] or "other"
    return "other"


_kinds = {_src_kind(r.get("source")) for r in sourced}
if len(sourced) >= 3 and len(_kinds) < 2:
    f6_status = "WARN"
    print(f"[research-gate] WARN F6: 调研通道单一（仅 {','.join(sorted(_kinds))}）；"
          "建议历史/网络/本地至少两路交叉验证")
else:
    f6_status = "SKIP" if len(sourced) < 3 else f"PASS({len(_kinds)})"

# ─── F7 现成方案检索（wheel-check，Rule 130.2）──
# What: 工程面计划（created_at >= F7_SINCE）须有 ≥1 条 wheel-check 条目：
#       note 含 [wheel-check] 标记 + decision=reuse|adapt|build + source 可解析锚
#       （http(s):// 或 net: 或 local:/history:/corpus: 前缀，或可解析 path:line）。
#       网络不可用等价：source 为内仓锚且 note 含参考声明（[unverified-reference] 或
#       evidence_faces 有 network UNREACHABLE probe）也算满足（Rule 130.4 参考等价）。
# Why:  "先查现成方案避免造轮子"从提示语提升为机器门（用户 2026-12-05 裁决 enforce）。
f7_status = "SKIP"
_f7_applicable = is_engineering and created[:10] >= F7_SINCE
if not _f7_applicable:
    if is_engineering and created[:10] < F7_SINCE:
        print(f"[research-gate] SKIP F7: legacy 计划（created_at={created[:10]} < {F7_SINCE}），不追溯存量（Rule 130.2）")
    else:
        print("[research-gate] SKIP F7: 非工程面，不适用轮子检查")
else:
    _wc_total = 0
    for r in sourced:
        _note = str(r.get("note") or "")
        if "[wheel-check]" not in _note:
            continue
        _wc_total += 1
        _s = str(r.get("source") or "").strip()
        _low = _s.lower()
        _anchor_ok = (_low.startswith(("http://", "https://", "net:", "local:", "history:", "corpus:"))
                      or bool(PATHLINE_RE.search(_s)))
        _dec_ok = bool(re.search(r"decision=(reuse|adapt|build)", _note))
        _ref_ok = ("[unverified-reference]" in _note
                   or bool(_offline_evidenced()))
        _is_net = _low.startswith(("http://", "https://", "net:"))
        if _anchor_ok and _dec_ok and (_is_net or _ref_ok):
            f7_status = f"PASS(wheel-check x{_wc_total})"
            print(f"[research-gate] PASS F7: wheel-check 条目在案（{_s[:60]}，decision 已登记）")
            break
    if f7_status == "SKIP":
        if _wc_total == 0:
            fail("F7", "工程面计划无现成方案检索记录（wheel-check）：核心实现点开工前应先检索本地已有实现与外部现成方案"
                       "（Rule 75.3/130.2），候选+决策落 research[]（note 含 [wheel-check] 与 decision=reuse|adapt|build，source 可解析锚）；"
                       "网络不可用时可走参考等价（内仓判例锚或 [unverified-reference] 标注）。")
        else:
            fail("F7", f"wheel-check 条目 {_wc_total} 条但要件不全：须 note 含 [wheel-check] + decision=reuse|adapt|build"
                       " + source 可解析锚；网络不可用等价须内仓锚+参考声明（[unverified-reference] 或 UNREACHABLE probe 在案）。")

if fails:
    for code, msg in fails:
        print(f"[research-gate] FAIL {code}: {msg}")
    if mode == "warn":
        print(f"[research-gate] WARN 档：{len(fails)} 项 FAIL 未阻断（mode=warn）")
        flush_only()
        sys.exit(0)
    flush_only()
    sys.exit(1)

# Overall PASS (possible that F1 skipped, F2 skipped - that's still rc=0)
parts = []
parts.append(f"F1={f1_status}")
parts.append("F2=TRIGGERED" if f2_triggered else "F2=SKIP")
parts.append(f"F4={f4_status}")
parts.append(f"F5={f5_status}")
parts.append(f"F6={f6_status}")
parts.append(f"F7={f7_status}")
print(f"[research-gate] PASS: {' '.join(parts)}")
flush_only()
if only:
    # [2026-12-03 A-1] --only 汇总只展示被选中项，避免把未判定项的状态呈现给用户。
    status_map = {"F1": f1_status, "F2": "TRIGGERED" if f2_triggered else "SKIP",
                  "F4": f4_status, "F5": f5_status, "F6": f6_status, "F7": f7_status}
    _real_print(f"[research-gate] PASS: {only}={status_map.get(only, '?')}")
sys.exit(0)
PY
