#!/usr/bin/env bash
# check-availability-claims.sh — 可用性断言证据门（2026-11-30 task-avail-claim-gate）
#
# What: 扫描计划交付面的「不可用/无法调用/被阻塞」类断言，要求每条命中都有
#       `[avail:<channel>]` 锚 + 对应 evidence_faces(face=availability) 记录（由 probe-channel.sh 实际执行产生）。
# Why:  Rule 35（task-v076 能力否定三关）与 Rule 97（task-lazy-escalation 不可用判词证据门）已各做过一次
#       纯文本治理，两次都复发——条款在位、判定面却是「LLM 行为 + 静态 selftest 只 grep 词面」。
#       事故 sess_9a35ee07：本会话 IAB attach 失败被写成「浏览器不可用」，用户原话
#       「浏览器可用（我测百度能开），你说不可用是投毒」。文本层无法证明「探测动作发生过」，
#       所以本条门只认结构化记录（method+anchor 非空且来自 probe-channel.sh）。
#
# 判据（任一条 FAIL 即整门 FAIL，enforce 档拒交付）:
#   A1 断言无任何 [avail:<id>] 锚（同一列表项内正常正文行绑定；围栏/缩进代码/豁免行不得借锚）
#   A2 锚指向的 evidence_faces 记录不存在
#   A3 记录 method 为空，或 anchor 缺 rc=/ts= 结构 → 不是探测产物
#   A4 状态非法（只允许 REACHABLE/UNREACHABLE/NO_CREDENTIAL/UNVERIFIED）
#   A5 scope 越级：记录 scope=session 却写出全局不可用判词（不可用/不支持/没有替代/接口不存在）
#   A6 能力否定无据：状态 × 判词族矩阵（见下方 STATE_VERDICT_MATRIX 注释）
#   A7 判词与证据矛盾：REACHABLE 证据却写不可用/阻塞
# 只告警不拦（W 档）:
#   W1 记录 status 为 UNREACHABLE/NO_CREDENTIAL 且同段用了替代手段（WebFetch/curl/wget/requests）
#      却没有「替代/降级/fallback」字样 → 替代手段冒名风险
#
# 豁免（防假阳性）:
#   - 代码围栏 ``` / ~~~ 内的内容
#   - 缩进代码块（4 空格/Tab，非列表标记）
#   - 行首为 '#'、'>'、'Rule '、'- Rule'、'|Rule' 的条款引用行
#   - 行内含 [avail-skip]（使用须在 decisions 登记理由）
#   - plan-state.json 不存在（legacy 计划）→ SKIP 放行
#   - 全文无断言词 → PASS(no-claim)
#
# Usage: check-availability-claims.sh <plan-dir|file.md> [--warn|--enforce]
# Exit:  0=PASS/SKIP；1=有 FAIL；2=输入/环境错误
# 依赖: bash + python3（plan-state.json 解析与词表判定，沿用 check-state-consistency.sh 同范式）
#
# STATE_VERDICT_MATRIX（M1 显式矩阵，状态 × 判词族 → 允许/拒绝）:
#   状态            | 凭证/权限表述(AUTH_WORDS) | 能力否定(GLOBAL∪BLOCK∪NEGATION) | 证据矛盾(REACHABLE+否定)
#   ----------------+---------------------------+---------------------------------+-------------------------
#   REACHABLE       | 允许(不应出现,但不由A6管)  | FAIL A7                         | FAIL A7
#   UNREACHABLE     | 允许                      | 允许(有证据)                    | N/A
#   NO_CREDENTIAL   | 允许                      | FAIL A6（凭证缺失≠能力不可用）  | N/A
#   UNVERIFIED      | FAIL A6                   | FAIL A6（未验证≠不可用/阻塞）   | N/A
#   说明: "能力否定"判词族 = GLOBAL_WORDS ∪ BLOCK_WORDS ∪ NEGATION_WORDS。
#         NO_CREDENTIAL 只放行凭证/权限类表述；任何能力否定词命中即 A6。

set -uo pipefail

TARGET="${1:-}"; MODE="enforce"
case "${2:-}" in
  ""|--enforce) MODE="enforce" ;;
  --warn) MODE="warn" ;;
  *) printf '[avail-gate] ERROR 未知参数: %s（可用 --warn|--enforce）\n' "${2:-}" >&2; exit 2 ;;
esac
[ -n "$TARGET" ] || { printf '[avail-gate] ERROR 用法: check-availability-claims.sh <plan-dir|file.md> [--warn|--enforce]\n' >&2; exit 2; }

[ "${AVAIL_GATE_SKIP:-0}" = "1" ] && { printf '[avail-gate] SKIP AVAIL_GATE_SKIP=1（须在 decisions 登记理由）\n'; exit 0; }

if [ -d "$TARGET" ]; then PLAN_DIR="$TARGET"; else PLAN_DIR="$(cd "$(dirname "$TARGET")" && pwd)"; fi
[ -d "$PLAN_DIR" ] || { printf '[avail-gate] ERROR 目录不存在: %s\n' "$PLAN_DIR" >&2; exit 2; }

command -v python3 >/dev/null 2>&1 || {
  printf '[avail-gate] WARN python3 缺失，门 fail-open（不阻断交付；按门自身故障惯例）\n' >&2
  exit 0
}

python3 - "$PLAN_DIR" "$MODE" <<'PY'
import json, os, re, sys

plan_dir, mode = sys.argv[1], sys.argv[2]

# 扫描面 = 「关于现实世界的陈述」所在载体：执行记录（progress）、交付报告（delivery-summary）、
# 任务内报告（reports/，有界递归深度<=2）。Why: task_plan/findings/verification 里的 R/Goal/VC
# 是「计划规格」，描述问题本身不是对现实的断言——把规格面算进来会大面积误报（本任务自测实测 15 处假阳性）。
# 需要连规格面一起扫时用 AVAIL_GATE_SCAN_SPEC=1。
_targets = ["progress.md", "delivery-summary.md"]
if os.environ.get("AVAIL_GATE_SCAN_SPEC", "0") == "1":
    _targets += ["task_plan.md", "findings.md", "verification.md"]
candidates = [os.path.join(plan_dir, n) for n in _targets]
reports = os.path.join(plan_dir, "reports")
if os.path.isdir(reports) and os.environ.get("AVAIL_GATE_SCAN_REPORTS", "1") != "0":
    for root, dirs, files in os.walk(reports):
        # N5: reports/ 下文件深度按相对 reports 的路径段数计（sub/r.md=2, a/b/c.md=3）。
        # 深度>=3 的文件不计入；深度<=2 计入。
        rel = os.path.relpath(root, reports)
        depth = 0 if rel == "." else len(rel.split(os.sep))
        if depth >= 2:
            dirs[:] = []
            continue
        for f in sorted(files):
            if f.endswith(".md"):
                candidates.append(os.path.join(root, f))

# 词表集中成常量（数据侧可扩，机制不改）。Why: 词表是"什么算否定判词"的数据，
# 判定逻辑是机制；扩词不应改 if/else 结构。
#
# GLOBAL_WORDS: 能力否定判词（通道/功能不可用类）
GLOBAL_WORDS = (
    "不可用", "无法调用", "无法访问", "不支持", "没有替代", "接口不存在", "服务中断",
    # 2026-11-30 扩容：常见中英直接否定
    "用不了", "不可访问", "连不上", "连接失败", "打不开",
    "unavailable", "not available", "command not found",
    # M13 扩容：常见否定（子串安全）
    "不可达", "连不通", "挂掉", "挂了", "停了", "失效",
)
# BLOCK_WORDS: 阻塞/无法推进类判词
BLOCK_WORDS = ("阻塞", "无法继续", "不能继续", "任务无法推进", "卡住", "拿不到")
# AUTH_WORDS: 凭证/权限类判词（NO_CREDENTIAL 可支撑这类表述）
# M-D (2026-11-30): 裸 "429" 移除，改为 HTTP/限流语境正则（见 _429_auth_hit）；
# 与 probe-channel.sh 保持一致，避免 "processed 429 records" 假阳性。
AUTH_WORDS = (
    "无权限", "没有权限", "凭证缺失", "未配置凭证", "认证失败", "限流",
    # 2026-11-30 扩容：英文化权限拒绝
    "permission denied", "unauthorized", "forbidden",
)
# NEGATION_RE_WORDS (M13/D): 需要词边界/语境约束的否定词（避免 download/shutdown 误命中）
# 每条: (compiled_regex, display_label, kind)
# kind="plain" 按词边界直接命中；kind="down" 需状态语境（D: 路径/标识符不命中）。
# 这些词同样属于能力否定判词族，参与 claim 检测、A5/A6/A7。
_DOWN_STATUS_CTX = re.compile(
    r'(?<![A-Za-z0-9_])(?:service|api|apis|channel|channels|endpoint|endpoints|host|hosts|'
    r'network|networks|server|servers|site|sites|system|systems|db|database|databases|'
    r'cluster|clusters|node|nodes|instance|instances|pod|pods)(?![A-Za-z0-9_])',
    re.I,
)
_DOWN_PHRASE_CTX = re.compile(
    r'(?<![A-Za-z0-9_])(?:is|are|was|were|goes|went|gone|be|being|stay|stays|stayed)\s+down(?![A-Za-z0-9_])',
    re.I,
)
# M-C (2026-11-30): 路径/URL/文件名 token 剥离后再做 down 判定，避免
# docs/service/down.md 中的 service+down 误触发。
_PATH_TOKEN_RE = re.compile(
    r'https?://\S+'
    r'|\S*/\S*\.[A-Za-z0-9]+'
    r'|\B\./\S+'
    r'|(?<![A-Za-z0-9_:/])[\w.-]+/[A-Za-z_][\w.-]*'
)

def _strip_path_tokens(line):
    return _PATH_TOKEN_RE.sub(' ', line)

NEGATION_RE_WORDS = (
    (re.compile(r'(?<![A-Za-z0-9_])unreachable(?![A-Za-z0-9_])', re.I), "unreachable", "plain"),
    (re.compile(r'(?<![A-Za-z0-9_])not\s+reachable(?![A-Za-z0-9_])', re.I), "not reachable", "plain"),
    (re.compile(r'(?<![A-Za-z0-9_])offline(?![A-Za-z0-9_])', re.I), "offline", "plain"),
    # down: 状态语境才算否定；排除 docs/down.md、shutdown/download 等复合/路径形态
    (re.compile(r'(?<![A-Za-z0-9_])down(?![A-Za-z0-9_])', re.I), "down", "down"),
    (re.compile(r'(?<![A-Za-z0-9_])503(?![A-Za-z0-9_])'), "503", "plain"),
)

# NO_CREDENTIAL 禁止支撑的能力否定子集（凭证缺失≠通道不可用）。
# M1: NO_CREDENTIAL 下凡命中任何能力否定词（GLOBAL∪BLOCK∪NEGATION）即 FAIL A6；只有凭证/权限表述放行。
# 因此这里保留此常量仅作注释/兼容语义，实际判定使用 CAPABILITY_NEGATION 判定。
NO_CRED_FORBIDDEN = (
    "不可用", "不支持", "没有替代", "接口不存在",
    "unavailable", "not available",
)

# 会话级限定词：出现在同子句/同列表项前置行才视为限定（禁跨子句豁免）。
# M-A (2026-11-30): 补充英文等价词，大小写不敏感。
SESSION_SCOPED_WORDS = (
    "本会话", "本次会话", "该会话", "此会话", "本窗口", "当前会话",
    "this session", "in this session", "current session", "this window",
)
# G1 (2026-11-30): 显式全局标记 —— 同子句/同断言内出现时，session 限定不能豁免，直接视为 unscoped。
EXPLICIT_GLOBAL_WORDS = (
    "globally", "全局", "所有会话", "all sessions", "every session", "全局性",
)

def _has_session_scope(text):
    low = text.lower()
    return any(w in low for w in (sw.lower() for sw in SESSION_SCOPED_WORDS))

def _has_explicit_global(text):
    low = text.lower()
    return any(w in low for w in (gw.lower() for gw in EXPLICIT_GLOBAL_WORDS))

SUBSTITUTE_WORDS = ("替代", "降级", "回退", "fallback", "绕过")
SUBSTITUTE_TOOLS = ("WebFetch", "webfetch", "curl", "wget", "requests", "urllib")
ALLOWED_STATUS = {"REACHABLE", "UNREACHABLE", "NO_CREDENTIAL", "UNVERIFIED"}
ALLOWED_SCOPES = {"session", "global"}
ANCHOR_RE = re.compile(r"\[avail:([A-Za-z0-9._\-]+)\]")
LIST_ITEM_RE = re.compile(r'^(\s*)([-*+]|\d+\.)\s+')
EXEMPT_PREFIXES = ("#", ">", "Rule ", "- Rule", "|Rule", "| Rule", "<!--")

state_path = os.path.join(plan_dir, "plan-state.json")
if not os.path.isfile(state_path):
    print("[avail-gate] SKIP legacy: 无 plan-state.json（存量计划不受本门约束）")
    sys.exit(0)

# 存量兼容边界（Why）: 本门 2026-12-01 起对新计划生效；更早创建的计划一律 SKIP，
# 避免把「历史文本里的不可用叙述」一次性判死（既无法回溯补探测，也不是本门要治的行为）。
AVAIL_SINCE = "2026-12-01"
try:
    with open(state_path, encoding="utf-8") as fh:
        doc = json.load(fh)
except Exception as exc:  # 权威源坏了不能当「无断言」放行
    print(f"[avail-gate] ERROR plan-state.json 不可解析: {exc}", file=sys.stderr)
    sys.exit(2)

if not isinstance(doc, dict):
    print(f"[avail-gate] ERROR plan-state.json 根节点必须是 object，实际为 {type(doc).__name__}", file=sys.stderr)
    sys.exit(2)

created = str(doc.get("created_at") or "")
force_old = os.environ.get("AVAIL_GATE_FORCE_PLANS", "0") == "1"
if created and created[:10] < AVAIL_SINCE and not force_old:
    print(f"[avail-gate] SKIP legacy(created_at={created[:10]} < {AVAIL_SINCE})；AVAIL_GATE_FORCE_PLANS=1 可强制")
    sys.exit(0)


def _parse_ts(anchor_str):
    m = re.search(r"ts=([^;]+)", str(anchor_str or ""))
    return m.group(1) if m else ""


# 记录索引：by_id 精确；by_target 取 ts 最新（兼容 [avail:<target>]）
records_by_id = {}
records_by_target = {}
for item in doc.get("evidence_faces") or []:
    if not isinstance(item, dict) or item.get("face") != "availability":
        continue
    rid = str(item.get("id") or "").strip()
    tgt = str(item.get("target") or "").strip()
    ts = _parse_ts(item.get("anchor"))
    if rid:
        records_by_id[rid] = item
    if tgt:
        prev = records_by_target.get(tgt)
        if prev is None or _parse_ts(prev.get("anchor")) <= ts:
            records_by_target[tgt] = item


def resolve_anchor(aid):
    # id 优先，target 兼容
    rec = records_by_id.get(aid)
    if rec is not None:
        return rec
    return records_by_target.get(aid)


def leading_cols(line):
    n = 0
    for c in line:
        if c == ' ':
            n += 1
        elif c == '\t':
            n += 4
        else:
            break
    return n


def is_list_item(line):
    return bool(LIST_ITEM_RE.match(line))


def list_item_indent(line):
    m = LIST_ITEM_RE.match(line)
    return len(m.group(1)) if m else -1


def display_cols(s):
    n = 0
    for c in s:
        if c == '\t':
            n += 4 - (n % 4)
        else:
            n += 1
    return n


def list_item_content_cols(line):
    m = LIST_ITEM_RE.match(line)
    return display_cols(line[:m.end()]) if m else -1


def is_indented_code(line):
    if line.startswith("    ") or line.startswith("\t"):
        stripped = line.lstrip()
        # 列表标记开头不算缩进代码块（是列表内容）
        if LIST_ITEM_RE.match(stripped):
            return False
        return True
    return False


def is_exempt_line(line):
    stripped = line.lstrip()
    if stripped.startswith(EXEMPT_PREFIXES):
        return True
    if "[avail-skip]" in line:
        return True
    return False


_429_HTTP_RE = re.compile(r'HTTP/[0-9.]+\s+429\b', re.I)
_429_TOKEN_RE = re.compile(r'(?<![0-9])429(?![0-9])')
_429_CTX_RE = re.compile(r'too many|rate[ _-]?limit|throttl|retry-after|quota|限流|请求过于频繁|频率限制', re.I)
# G2 (2026-11-30): 429 邻行语境仅在 429 所在行自身带状态语义且不带计数语境时才认可。
_429_STATUS_CTX_RE = re.compile(
    r'HTTP|API|request|response|status|returned|received|error',
    re.I,
)
_429_COUNT_CTX_RE = re.compile(
    r'(?<![A-Za-z0-9_])(?:records|rows|items|count|entries)(?![A-Za-z0-9_])',
    re.I,
)

def _429_auth_hit(line, prev_line="", next_line=""):
    # M-D/G2: 429 仅在 HTTP/限流语境命中；裸 "processed 429 records" 不算。
    # 同行：HTTP/…429 或同行有限流语境词。
    # 邻行：仅当 429 所在行自身含状态语义词且不含计数语境词，并且邻行有限流语境词。
    if not _429_TOKEN_RE.search(line):
        return False
    if _429_HTTP_RE.search(line):
        return True
    if _429_CTX_RE.search(line):
        return True
    # 邻行污染防护：429 行本身是计数/非状态语义时，不借邻行限流语境。
    if _429_COUNT_CTX_RE.search(line):
        return False
    if not _429_STATUS_CTX_RE.search(line):
        return False
    for src in (prev_line or "", next_line or ""):
        if _429_CTX_RE.search(src):
            return True
    return False


def _down_has_status_context(line):
    # D/M-C: bare down 只在状态语境命中；路径/文件名/普通标识符不命中。
    # 先剥离路径/URL/文件名 token，再判服务词邻接，避免 docs/service/down.md 误命中。
    probe = _strip_path_tokens(line)
    if _DOWN_PHRASE_CTX.search(probe):
        return True
    if not _DOWN_STATUS_CTX.search(probe):
        return False
    # 有服务类词邻近时视为状态语境（同行窗口足够，避免 docs/service/down.md 误报）
    return True


def line_neg_hits(line, prev_line="", next_line=""):
    """返回 (hit_global, hit_block, hit_auth, hit_negation, cap_neg_hit_words).

    M13/D: NEGATION_RE_WORDS 用词边界匹配；down 额外要求状态语境，避免路径/标识符误命中。
    M-D: 429 仅在 HTTP/限流语境命中（同行/邻行），与 probe-channel.sh 一致。
    能力否定判词族 = GLOBAL_WORDS ∪ BLOCK_WORDS ∪ NEGATION_RE_WORDS 命中。
    """
    hit_global = any(w in line for w in GLOBAL_WORDS)
    hit_block = any(w in line for w in BLOCK_WORDS)
    hit_auth = any(w in line for w in AUTH_WORDS) or _429_auth_hit(line, prev_line, next_line)
    neg_re_hits = []
    for item in NEGATION_RE_WORDS:
        rx, label = item[0], item[1]
        kind = item[2] if len(item) > 2 else "plain"
        if not rx.search(line):
            continue
        if kind == "down" and not _down_has_status_context(line):
            continue
        neg_re_hits.append(label)
    hit_negation = bool(neg_re_hits)
    cap_words = [w for w in GLOBAL_WORDS if w in line] + \
                [w for w in BLOCK_WORDS if w in line] + \
                neg_re_hits
    if hit_auth and _429_auth_hit(line, prev_line, next_line) and "429" not in cap_words:
        cap_words = cap_words + ["429"]
    # 去重保序
    seen = set()
    cap_dedup = []
    for w in cap_words:
        if w not in seen:
            seen.add(w)
            cap_dedup.append(w)
    return hit_global, hit_block, hit_auth, hit_negation, cap_dedup


# N3: 一次扫描预计算每行元数据与列表项 block
# line_info[i] = dict with keys:
#   raw, in_fence, is_code, is_exempt, is_blank, is_list, list_indent,
#   block_id (-1 if none), eligible_anchor_source
class LineInfo:
    __slots__ = ('raw', 'in_fence', 'is_code', 'is_exempt', 'is_blank',
                 'is_list', 'list_indent', 'block_id', 'eligible_anchor_source',
                 'anchors', 'hit_global', 'hit_block', 'hit_auth', 'hit_negation',
                 'cap_words', 'is_claim')
    def __init__(self, raw):
        self.raw = raw
        self.in_fence = False
        self.is_code = False
        self.is_exempt = False
        self.is_blank = (raw.strip() == "")
        self.is_list = is_list_item(raw)
        self.list_indent = list_item_indent(raw) if self.is_list else -1
        self.block_id = -1
        self.eligible_anchor_source = False
        self.anchors = []
        self.hit_global = False
        self.hit_block = False
        self.hit_auth = False
        self.hit_negation = False
        self.cap_words = []
        self.is_claim = False


def precompute(lines):
    n = len(lines)
    infos = [LineInfo(l) for l in lines]

    # Pass 1: fence detection only (code/list classification depends on list context)
    in_fence = False
    for i, info in enumerate(infos):
        raw = info.raw
        stripped_raw = raw.lstrip()
        if stripped_raw.startswith("```") or stripped_raw.startswith("~~~"):
            in_fence = not in_fence
            info.in_fence = True  # fence delimiter line itself
            info.is_exempt = True
            continue
        if in_fence:
            info.in_fence = True

    # Pass 2: list item blocks (B: continuation indent < N+4 is list content, not code)
    block_id = 0
    block_content_col = {}
    i = 0
    while i < n:
        info = infos[i]
        if info.is_list and not info.in_fence and not info.is_code:
            bid = block_id
            block_id += 1
            start_indent = info.list_indent
            content_col = list_item_content_cols(info.raw)
            block_content_col[bid] = content_col
            infos[i].block_id = bid
            j = i + 1
            while j < n:
                nxt = infos[j]
                if nxt.is_blank:
                    break
                if nxt.in_fence:
                    # fence delimiter inside list: continuation when indented to list content
                    if leading_cols(nxt.raw) >= content_col:
                        nxt.block_id = bid
                        j += 1
                        continue
                    break
                if nxt.is_list:
                    if nxt.list_indent <= start_indent:
                        break
                    # nested list item - belongs to this block
                    nxt.block_id = bid
                    j += 1
                    continue
                # non-list, non-blank, non-fence
                raw = nxt.raw
                if raw.startswith("    ") or raw.startswith("\t"):
                    nxt.block_id = bid
                    j += 1
                    continue
                leading = len(raw) - len(raw.lstrip())
                if leading <= start_indent and raw.strip() != "":
                    break
                nxt.block_id = bid
                j += 1
            i = j
        else:
            i += 1

    block_members = {}
    for idx, info in enumerate(infos):
        if info.block_id >= 0:
            block_members.setdefault(info.block_id, []).append(idx)

    # Pass 3: classify code/exempt/eligible and compute claim/anchor metadata
    for i, info in enumerate(infos):
        if info.in_fence or info.is_exempt:
            continue
        raw = info.raw
        if raw.startswith("    ") or raw.startswith("\t"):
            bid = info.block_id
            if bid >= 0:
                content_col = block_content_col.get(bid, 0)
                if leading_cols(raw) >= content_col + 4:
                    info.is_code = True
                    continue
                # list continuation content: fall through to normal body
            else:
                # no list context: keep original 4-space/tab = code semantics
                stripped = raw.lstrip()
                if not LIST_ITEM_RE.match(stripped):
                    info.is_code = True
                    continue
        if is_exempt_line(raw):
            info.is_exempt = True
            continue
        info.anchors = ANCHOR_RE.findall(raw)
        prev_raw = infos[i - 1].raw if i > 0 else ""
        next_raw = infos[i + 1].raw if i + 1 < n else ""
        hg, hb, ha, hn, cap = line_neg_hits(raw, prev_raw, next_raw)
        info.hit_global, info.hit_block, info.hit_auth, info.hit_negation = hg, hb, ha, hn
        info.cap_words = cap
        info.is_claim = bool(hg or hb or ha or hn)
        info.eligible_anchor_source = True

    return infos, block_members


def _line_has_session_scope(line):
    return _has_session_scope(line)


def negation_session_scoped(infos, idx0, line, hit_words):
    """判定命中的否定词是否被 session 限定词豁免。
    规则：限定词必须与否定词在同子句；或限定词在同一列表项的前置行（续行继承）。
    M-B: 非列表正文按同段落前置行继承（空行/标题/围栏/列表/代码块为界）；空行后不继承。
    禁止同一行跨子句豁免。
    G1: 同一子句/同一断言内出现显式全局标记 → 直接视为 unscoped（session 限定无法豁免）。
        覆盖同子句与段落继承两条路径：断言窗口（同列表项块 / 同段落）内任一处出现
        显式全局标记时，session 限定不能豁免。
    """
    parts = re.split(r'[，。；：,;:]', line)
    part_flags = [_line_has_session_scope(p) for p in parts]
    part_global = [_has_explicit_global(p) for p in parts]
    neg_in_part = []
    for p in parts:
        p_low = p.lower()
        neg_in_part.append(any((w.lower() in p_low) for w in hit_words))

    # G1: 断言窗口内显式全局标记 → session 限定无法豁免（同子句+段落继承两路径）
    def _assertion_window_has_global():
        if any(part_global):
            return True
        bid = infos[idx0].block_id
        if bid >= 0:
            for k in range(len(infos)):
                if infos[k].block_id != bid or k == idx0:
                    continue
                kinf = infos[k]
                if not kinf.is_blank and not kinf.in_fence and not kinf.is_code and not kinf.is_exempt:
                    if _has_explicit_global(kinf.raw):
                        return True
            return False
        def _para_peer(kinf):
            return (kinf.block_id < 0 and not kinf.is_blank and not kinf.in_fence
                    and not kinf.is_code and not kinf.is_exempt and not kinf.is_list)
        k = idx0 - 1
        while k >= 0 and _para_peer(infos[k]):
            if _has_explicit_global(infos[k].raw):
                return True
            k -= 1
        k = idx0 + 1
        while k < len(infos) and _para_peer(infos[k]):
            if _has_explicit_global(infos[k].raw):
                return True
            k += 1
        return False

    if _assertion_window_has_global():
        return False

    unscoped = False
    for i, has_neg in enumerate(neg_in_part):
        if not has_neg:
            continue
        if part_flags[i]:
            continue
        unscoped = True
        break
    if not unscoped:
        return True
    # 同一列表项前置行继承
    bid = infos[idx0].block_id
    if bid >= 0:
        for k in range(idx0 - 1, -1, -1):
            if infos[k].block_id != bid:
                break
            if _line_has_session_scope(infos[k].raw):
                return True
        return False
    # M-B: 非列表正文段落前置行继承（复用段落边界）
    def _para_peer(kinf):
        return (kinf.block_id < 0 and not kinf.is_blank and not kinf.in_fence
                and not kinf.is_code and not kinf.is_exempt and not kinf.is_list)
    k = idx0 - 1
    while k >= 0 and _para_peer(infos[k]):
        if _line_has_session_scope(infos[k].raw):
            return True
        k -= 1
    return False

fails, warns, claims = [], [], 0

for path in candidates:
    if not os.path.isfile(path):
        continue
    try:
        lines = open(path, encoding="utf-8").read().splitlines()
    except Exception as exc:
        fails.append(f"{os.path.basename(path)}: 不可读（{exc}）")
        continue

    infos, block_members = precompute(lines)

    for idx0, info in enumerate(infos):
        if not info.is_claim:
            continue
        claims += 1
        where = f"{os.path.basename(path)}:{idx0 + 1}"
        line = info.raw

        # M3: 锚只能来自与断言同一列表项的正常正文行；围栏/缩进代码块/豁免行不得充当锚来源。
        # 绑定范围：同一行 ∪ 同一列表项块内的正常正文行；非列表正文按段落（C）绑定。
        anchors = []
        seen_anchors = set()
        # same line anchors (line itself is eligible since is_claim implies eligible)
        for a in info.anchors:
            if a not in seen_anchors:
                seen_anchors.add(a); anchors.append(a)
        bid = info.block_id
        if bid >= 0:
            for k in block_members.get(bid, []):
                if k == idx0:
                    continue
                kinf = infos[k]
                if not kinf.eligible_anchor_source:
                    continue
                for a in kinf.anchors:
                    if a not in seen_anchors:
                        seen_anchors.add(a); anchors.append(a)
        else:
            # C: non-list body - bind anchors within same paragraph (no blank/fence/exempt/list/code break)
            def _para_peer(kinf):
                return (kinf.block_id < 0 and not kinf.is_blank and not kinf.in_fence
                        and not kinf.is_code and not kinf.is_exempt and not kinf.is_list)
            k = idx0 - 1
            while k >= 0 and _para_peer(infos[k]):
                kinf = infos[k]
                if kinf.eligible_anchor_source:
                    for a in kinf.anchors:
                        if a not in seen_anchors:
                            seen_anchors.add(a); anchors.append(a)
                k -= 1
            k = idx0 + 1
            while k < len(infos) and _para_peer(infos[k]):
                kinf = infos[k]
                if kinf.eligible_anchor_source:
                    for a in kinf.anchors:
                        if a not in seen_anchors:
                            seen_anchors.add(a); anchors.append(a)
                k += 1

        if not anchors:
            fails.append(f"{where} A1 断言无证据锚 [avail:<channel>]：「{line.strip()[:60]}」")
            continue

        # window for W1: same list item block text, or same paragraph for non-list body
        if bid >= 0:
            window = "\n".join(infos[k].raw for k in block_members.get(bid, []))
        else:
            para_idxs = [idx0]
            k = idx0 - 1
            while k >= 0 and _para_peer(infos[k]):
                para_idxs.append(k); k -= 1
            k = idx0 + 1
            while k < len(infos) and _para_peer(infos[k]):
                para_idxs.append(k); k += 1
            para_idxs.sort()
            window = "\n".join(infos[k].raw for k in para_idxs)

        for aid in anchors:
            rec = resolve_anchor(aid)
            if rec is None:
                fails.append(f"{where} A2 锚 [avail:{aid}] 无对应 evidence_faces 记录（未执行过探测）")
                continue
            method = str(rec.get("method") or "").strip()
            anchor = str(rec.get("anchor") or "")
            status = str(rec.get("status") or "")

            # A3: 证据强度
            rc_m = re.search(r'(?:^|;)rc=([^;]*)', anchor)
            ts_m = re.search(r'(?:^|;)ts=([^;]+)', anchor)
            scope_m = re.search(r'(?:^|;)scope=([^;]+)', anchor)
            sha_m = re.search(r'(?:^|;)out_sha=([^;]*)', anchor)
            scope_val = scope_m.group(1).strip() if scope_m else ""
            out_sha_val = sha_m.group(1).strip() if sha_m else ""
            a3_missing = []
            if not method:
                a3_missing.append("method")
            if not rc_m or rc_m.group(1).strip() == "":
                a3_missing.append("rc")
            if not ts_m or ts_m.group(1).strip() == "":
                a3_missing.append("ts")
            if not scope_m or scope_val not in ALLOWED_SCOPES:
                a3_missing.append("scope(session|global)")
            if not sha_m or out_sha_val == "":
                a3_missing.append("out_sha")
            if a3_missing:
                fails.append(f"{where} A3 记录 [avail:{aid}] 不是探测产物（缺 {','.join(a3_missing)}）")
                continue

            # A4: 状态非法
            if status not in ALLOWED_STATUS:
                fails.append(f"{where} A4 记录 [avail:{aid}] 状态非法: {status!r}")
                continue

            scope = scope_val
            hit_global = info.hit_global
            hit_block = info.hit_block
            hit_auth = info.hit_auth
            hit_negation = info.hit_negation
            cap_neg = bool(hit_global or hit_block or hit_negation)

            # A5: scope 越级（session 证据 + 全局不可用判词，且无同子句/同项前置行限定）
            # A: 覆盖所有否定词族（GLOBAL_WORDS ∪ NEGATION_RE 命中 ∪ BLOCK_WORDS），传命中词族标签
            # M-D: 429 限流语境也属可用性断言，session 证据下同样需要限定。
            a5_claim = cap_neg or (hit_auth and _429_auth_hit(line, infos[idx0 - 1].raw if idx0 > 0 else "", infos[idx0 + 1].raw if idx0 + 1 < len(infos) else ""))
            if a5_claim and scope == "session":
                a5_hit_words = info.cap_words if info.cap_words else (["429"] if hit_auth else list(GLOBAL_WORDS))
                if not negation_session_scoped(infos, idx0, line, a5_hit_words):
                    fails.append(
                        f"{where} A5 scope 越级：[avail:{aid}] 证据 scope=session（本会话），"
                        f"却写出无限定的全局不可用判词「{line.strip()[:50]}」(hit={','.join(a5_hit_words[:4])})——本会话失败 ≠ 通道不可用，"
                        f"请限定为「本会话…失败」或补 global 探针"
                    )

            # A6: 状态×判词族矩阵（M1）
            # UNVERIFIED: 任何能力否定/凭证否定命中即 FAIL
            # NO_CREDENTIAL: 只有 AUTH_WORDS 凭证/权限表述允许；任何能力否定命中即 FAIL
            if status == "UNVERIFIED":
                if cap_neg or hit_auth:
                    fails.append(
                        f"{where} A6 能力否定无据：[avail:{aid}] 状态 UNVERIFIED，"
                        f"不得支撑能力否定判词「{line.strip()[:50]}」"
                    )
            elif status == "NO_CREDENTIAL":
                if cap_neg:
                    fails.append(
                        f"{where} A6 NO_CREDENTIAL 只能支撑凭证/权限表述，"
                        f"不得声称「{line.strip()[:50]}」[avail:{aid}]"
                    )

            # A7: REACHABLE 与否定判词矛盾
            if status == "REACHABLE" and (hit_global or hit_block or hit_negation):
                fails.append(
                    f"{where} A7 判词与证据矛盾：[avail:{aid}] 探测结果 REACHABLE（通道可用），"
                    f"正文却称不可用/阻塞——先改正文或重探"
                )

            # W1: 替代手段冒名风险
            if status in ("UNREACHABLE", "NO_CREDENTIAL"):
                used_sub = [t for t in SUBSTITUTE_TOOLS if t in window]
                if used_sub and not any(w in window for w in SUBSTITUTE_WORDS):
                    warns.append(
                        f"{where} W1 使用了替代手段 {used_sub[0]}，同段未标注「替代/降级」"
                        f"（禁顶替却按原口径声称）"
                    )

if claims == 0:
    print("[avail-gate] PASS(no-claim): 交付面无可用性断言，无需证据")
    sys.exit(0)

for w in warns:
    print(f"[avail-gate] WARN {w}")
if fails:
    for f in fails:
        print(f"[avail-gate] FAIL {f}")
    if mode == "warn":
        print(f"[avail-gate] WARN 档：{len(fails)} 项证据缺口未阻断（终验将 fail-closed）")
        sys.exit(0)
    print(f"[avail-gate] 共 {len(fails)} 项 FAIL：补 probe-channel.sh 探测记录+[avail:<channel>] 锚后重跑")
    sys.exit(1)

print(f"[avail-gate] PASS: {claims} 条可用性断言均有探测证据（mode={mode}）")
sys.exit(0)
PY
