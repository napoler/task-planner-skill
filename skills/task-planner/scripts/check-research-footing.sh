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

[ "${RESEARCH_FOOTING_SKIP:-0}" = "1" ] && { printf '[research-gate] SKIP RESEARCH_FOOTING_SKIP=1（须在 decisions 登记理由）\n'; printf '[research-gate] WARN SKIP RESEARCH_FOOTING_SKIP=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）\n'; exit 0; }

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
    if os.environ.get("RESEARCH_FOOTING_FORCE_PLANS", "0") == "1":
        print(f"[research-gate] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at={created[:10]}），判定照常执行")
    else:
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


# [2026-12-02 task-tpi-p0-fixes] F1 判非工程面 SKIP 时，F4 不应再按工程面网络配比硬 FAIL；
# 但只有「显式声明非工程面（RESEARCH_FOOTING_CLASS=non-engineering 或 decisions 非工程理由）」
# 才豁免——关键词启发式误判为工程面外不得静默绕过 F4，避免空壳证据伪造 SKIP（回归保护）。
_noneng_explicit = (explicit_class == "non-engineering") or _has_noneng_rationale(decisions)
_f4_applicable = is_engineering or (f1_status == "FAIL") or (not _noneng_explicit)
if not _f4_applicable:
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
    else:
        f4_status = f"FAIL(data {ratio_data:.0%})"
        fail("F4", f"网络数据量不足：{data_net:.0f}/{data_total:.0f} 字节 < 50%；"
                   "网络允许时应至少一半调研来自网络；确属离线请先跑 probe-channel.sh --channel network 留 UNREACHABLE 证据。"
                   "若本任务非工程面，请显式 RESEARCH_FOOTING_CLASS=non-engineering 并在 decisions 登记理由。")
elif len(sourced) < 3:
    print(f"[research-gate] SKIP F4: 无 volume sidecar 且调研条目仅 {len(sourced)} 条（<3），不判网络配比")
    f4_status = "SKIP"
elif ratio_entries >= NET_RATIO_MIN:
    f4_status = f"PASS(entries {net_n}/{len(sourced)})"
    print(f"[research-gate] PASS F4: 网络来源 {net_n}/{len(sourced)} ≥50%（无 volume，回退条目计数）")
elif _offline_evidenced():
    f4_status = "PASS(offline-evidenced)"
    print("[research-gate] PASS F4: 网络不可达已持 probe 证据（UNREACHABLE），豁免网络配比")
else:
    f4_status = f"FAIL(entries {net_n}/{len(sourced)})"
    fail("F4", f"网络调研不足：research[] 中网络来源 {net_n}/{len(sourced)} < 50%；"
               "网络允许时应至少一半走网络；确属离线请先跑 probe-channel.sh --channel network 留 UNREACHABLE 证据。"
               "若本任务非工程面，请显式 RESEARCH_FOOTING_CLASS=non-engineering 并在 decisions 登记理由。")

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
parts.append(f"F4={f4_status}")
parts.append(f"F5={f5_status}")
parts.append(f"F6={f6_status}")
print(f"[research-gate] PASS: {' '.join(parts)}")
sys.exit(0)
PY
