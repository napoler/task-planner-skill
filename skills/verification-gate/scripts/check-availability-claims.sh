#!/usr/bin/env bash
# check-availability-claims.sh — 可用性断言证据门（2026-11-30 task-avail-claim-gate，2026-11-30 结构化声明重构）
#
# What: 扫描计划交付面的「不可用/无法调用/被阻塞」类断言，要求每条命中都有
#       `[avail:<id>]` 或 `[avail:<id>|session]` 锚 + 对应 evidence_faces(face=availability)
#       记录（由 probe-channel.sh 实际执行产生）。
# Why:  Rule 35（task-v076 能力否定三关）与 Rule 97（task-lazy-escalation 不可用判词证据门）已各做过一次
#       纯文本治理，两次都复发——条款在位、判定面却是「LLM 行为 + 静态 selftest 只 grep 词面」。
#       事故 sess_9a35ee07：本会话 IAB attach 失败被写成「浏览器不可用」，用户原话
#       「浏览器可用（我测百度能开），你说不可用是投毒」。文本层无法证明「探测动作发生过」，
#       所以本门只认结构化记录（method+anchor 非空且来自 probe-channel.sh）。
#
# 为什么放弃散文推断（2026-11-30 重构）:
#   澄清式"从自然语言推断作用域"被六轮审查证明不可闭合（globally/全局/整体上/对所有通道/
#   systemwide/all channels… 无限枚举，子句/段落继承与全局标记否决互相缠绕）。
#   改为结构化声明：作用域由锚自身声明，不再读散文。作者必须显式写 [avail:x|session]，
#   机器只做结构校验，不猜意图。
#
# 锚语法:
#   [avail:<record-id>]           → 全局断言（默认）
#   [avail:<channel-target>]      → 全局断言（默认，target 兼容）
#   [avail:<id>|session]          → 会话级断言（显式限定）
#
# 判据（任一条 FAIL 即整门 FAIL，enforce 档拒交付）:
#   A1 断言无任何 [avail:<id>] 锚（同一列表项/同段落内正常正文行绑定；围栏/缩进代码/豁免行不得借锚）
#   A2 锚指向的 evidence_faces 记录不存在
#   A3 记录 method 为空，或 anchor 缺 rc=/ts=/scope=/out_sha= 结构 → 不是探测产物
#   A4 状态非法（只允许 REACHABLE/UNREACHABLE/NO_CREDENTIAL/UNVERIFIED）
#   A5 scope 越级（唯一规则，纯结构判定，无散文推断）:
#      - 全局断言 [avail:x]        + 记录 scope=session → FAIL（修法：改 [avail:x|session] 或补 global 探针）
#      - 全局断言 [avail:x]        + 记录 scope=global  → 允许
#      - 会话断言 [avail:x|session]+ 记录 scope=session → 允许
#      - 会话断言 [avail:x|session]+ 记录 scope=global  → 允许（全局探针可支撑会话级陈述）
#   A6 能力否定无据：状态 × 判词族矩阵（见下方 STATE_VERDICT_MATRIX 注释）
#   A7 判词与证据矛盾：REACHABLE 证据却写能力否定判词
#   A8 能力否定（接口不存在/不支持/未实现等）须有权威来源证据：同 target 至少一条
#      class=doc|spec 且 verified=1 的 evidence_faces 记录；否则 FAIL。运行时 probe 不足以证明能力不存在。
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
#   说明: "能力否定"判词族 = GLOBAL_WORDS ∪ BLOCK_WORDS ∪ NEGATION_RE_WORDS 命中。
#         NO_CREDENTIAL 只放行凭证/权限类表述；任何能力否定词命中即 A6。
#   A8（独立于状态矩阵）: 命中 CAPABILITY_NEGATION_WORDS 的断言，须另有同 target 的
#         class=doc|spec 且 verified=1 证据；probe-only 不足。
#   A9（2026-12-01 task-research-sweep）: 路径当前缺失 + 中止判词 → 须持 class=history 且
#         verified=1 证据（target=path:<p>）。Why: 97.8.7 豁免裸「文件不存在」不触发 A8（A8 管
#         能力否定），但「文件不存在 → 无法调研/任务不可达」是推诿高发形态；git 历史完全可查
#         （git log --all --full-history / --diff-filter=D / git show <sha>:<path>）。
#         结构化判定：①路径 token 且当前文件系统不存在（机器判定）②同窗口出现中止判词。
#         豁免：代码围栏/缩进代码/条款引用行/含 [hist-skip]。取证工具：git-history-probe.sh。

set -uo pipefail

# [2026-12-03 S21/C-2] 留痕库定位（不参与任何判定）
# What: 只用于定位 lib/waiver-log.sh，供下方各放行分支 source 或经子进程调用。
# Why: 门脚本可从任意 cwd 被调用，脚本目录必须从 BASH_SOURCE 推导（沿用仓库其它脚本口径）。
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET="${1:-}"; MODE="enforce"
case "${2:-}" in
  ""|--enforce) MODE="enforce" ;;
  --warn) MODE="warn" ;;
  *) printf '[avail-gate] ERROR 未知参数: %s（可用 --warn|--enforce）\n' "${2:-}" >&2; exit 2 ;;
esac
[ -n "$TARGET" ] || { printf '[avail-gate] ERROR 用法: check-availability-claims.sh <plan-dir|file.md> [--warn|--enforce]\n' >&2; exit 2; }

[ "${AVAIL_GATE_SKIP:-0}" = "1" ] && {
  printf '[avail-gate] SKIP AVAIL_GATE_SKIP=1（须在 decisions 登记理由）\n'
  printf '[avail-gate] WARN SKIP AVAIL_GATE_SKIP=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）\n'
  # [2026-12-03 S21/C-2] 豁免留痕（永不阻断）
  # What: SKIP=1 整门绕过前追加 SKIP 记录；此分支尚未推导 PLAN_DIR，计划目录由入参 TARGET 推导。
  # Why: 跳过必须可见可审计（brief §1 根因）；推不出目录或账本缺失时仍保持 rc=0。
  waiver_dir="$TARGET"
  [ -d "$waiver_dir" ] || waiver_dir="$(cd "$(dirname "$TARGET")" && pwd 2>/dev/null || true)"
  [ -f "$CORE_SCRIPTS/lib/waiver-log.sh" ] && . "$CORE_SCRIPTS/lib/waiver-log.sh" && waiver_record --plan-dir "$waiver_dir" --gate check-availability-claims.sh --kind SKIP --via "AVAIL_GATE_SKIP=1" || true
  exit 0; }

if [ -d "$TARGET" ]; then PLAN_DIR="$TARGET"; else PLAN_DIR="$(cd "$(dirname "$TARGET")" && pwd)"; fi
[ -d "$PLAN_DIR" ] || { printf '[avail-gate] ERROR 目录不存在: %s\n' "$PLAN_DIR" >&2; exit 2; }

command -v python3 >/dev/null 2>&1 || {
  printf '[avail-gate] WARN python3 缺失，门 fail-open（不阻断交付；按门自身故障惯例）\n' >&2
  exit 0
}

python3 - "$PLAN_DIR" "$MODE" "$SCRIPT_DIR" <<'PY'
import json, os, re, sys

plan_dir, mode = sys.argv[1], sys.argv[2]

# 扫描面 = 「关于现实世界的陈述」所在载体：执行记录（progress）、交付报告（delivery-summary）、
# 调研发现（findings.md）、任务内报告（reports/，有界递归深度<=2）。
# Why: findings.md 记录调研结论，也可能写出未锚定的“不可用”断言；默认纳入扫描面。
# task_plan/verification 仍是规格面，默认不扫；需要连规格面一起扫时用 AVAIL_GATE_SCAN_SPEC=1。
_targets = ["progress.md", "delivery-summary.md", "findings.md"]
if os.environ.get("AVAIL_GATE_SCAN_SPEC", "0") == "1":
    _targets += ["task_plan.md", "verification.md"]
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
# 2026-11-30 结构化重构：移除 "429" 与 "限流" —— 它们是状态码/流控现象，不是能力否定；
# 若正文写「接口不可用」等能力否定，由 GLOBAL/BLOCK/NEGATION 词族命中并走 A5/A6/A7。
AUTH_WORDS = (
    "无权限", "没有权限", "凭证缺失", "未配置凭证", "认证失败",
    # 2026-11-30 扩容：英文化权限拒绝
    "permission denied", "unauthorized", "forbidden",
)
# CAPABILITY_NEGATION（A8，2026-11-30）：能力否定判词——声称"接口/能力不存在或不支持"。
# 这类断言不能仅凭一次运行时 probe 失败得出结论；必须有权威文档/规范证据（class=doc|spec, verified=1）。
# 与"运行时不可用/超时/被阻塞"不同，后者继续只需 probe。集中常量，可扩展。
#
# 2026-11-30 修 3：拆分强/弱否定，降低“普通事实不存在”误伤。
# - 强否定短语：无条件算能力否定（本身已带能力语义或明确否定能力）。
# - 弱否定词：仅当与能力名词在同一列表项/段正文同现时才算能力否定。
#   能力名词表限正文证据，不得用 target 名称（如 publish-api 含 api）充当证据。
CAPABILITY_NEGATION_STRONG = (
    "未实现",
    "无此接口",
    "没有此接口",
    "没有该接口",
    "无此能力",
    "未提供该接口",
    "not supported",
    "not implemented",
    "no such endpoint",
    "does not exist",
)
CAPABILITY_NEGATION_WEAK = (
    "不存在",
    "不支持",
)
CAPABILITY_NOUN_RE = re.compile(
    r"接口|API|api|能力|endpoint|方法|功能|命令|参数|端点|SDK|协议",
)

def _capability_negation_hits(line):
    """Return (hits, weak_without_noun). weak hits only count when co-occurring with capability noun in same text."""
    text = str(line or "")
    lower = text.lower()
    hits = []
    seen = set()
    for w in CAPABILITY_NEGATION_STRONG:
        lw = w.lower()
        if lw in lower and lw not in seen:
            seen.add(lw)
            hits.append(w)
    has_cap_noun = bool(CAPABILITY_NOUN_RE.search(text))
    for w in CAPABILITY_NEGATION_WEAK:
        lw = w.lower()
        if lw in lower and has_cap_noun and lw not in seen:
            seen.add(lw)
            hits.append(w)
    return hits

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

SUBSTITUTE_WORDS = ("替代", "降级", "回退", "fallback", "绕过")
SUBSTITUTE_TOOLS = ("WebFetch", "webfetch", "curl", "wget", "requests", "urllib")
ALLOWED_STATUS = {"REACHABLE", "UNREACHABLE", "NO_CREDENTIAL", "UNVERIFIED"}
ALLOWED_SCOPES = {"session", "global"}
# 锚语法：[avail:<id>]（全局断言，默认）或 [avail:<id>|session]（会话级断言）。
# 作用域由锚声明，不从散文推断。|session 是结构化限定，不与 evidence 多片段语法冲突（dispose 侧）。
ANCHOR_RE = re.compile(r"\[avail:([A-Za-z0-9._\-]+)(?:\|(session))?\]")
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
is_legacy = bool(created and created[:10] < AVAIL_SINCE)
if is_legacy and not force_old:
    print(f"[avail-gate] SKIP legacy(created_at={created[:10]} < {AVAIL_SINCE})；AVAIL_GATE_FORCE_PLANS=1 可强制")
    # [2026-12-03 S21/C-2] 豁免留痕（永不阻断）
    # What: legacy 截止 SKIP 是存量兼容放行，追加 LEGACY 记录。
    # Why: 静默放行不可审计（brief §1 根因）；留痕失败只 WARN，仍保持原 rc=0 语义。
    import subprocess
    waiver_lib = os.path.join(sys.argv[3], "lib", "waiver-log.sh")
    if not os.path.isfile(waiver_lib):
        print("[avail-gate] WARN 豁免账本库缺失，legacy 留痕跳过", file=sys.stderr)
    else:
        try:
            subprocess.run(["bash", waiver_lib, "record", "--plan-dir", plan_dir,
                            "--gate", "check-availability-claims.sh", "--kind", "LEGACY",
                            "--via", "legacy created_at<2026-12-01"], check=False)
        except Exception as exc:
            print(f"[avail-gate] WARN 豁免留痕失败：{exc}", file=sys.stderr)
    sys.exit(0)
if is_legacy and force_old:
    print(f"[avail-gate] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at={created[:10]}），判定照常执行")
    # [2026-12-03 S21/C-2] 豁免留痕（永不阻断）
    # What: FORCE_PLANS=1 解除 legacy 截止属显式降级，追加 FORCE 记录。
    # Why: 降级必须可审计（brief §1 根因）；用独立 bash 进程调账本 CLI，失败只 WARN，不参与本门判定。
    import subprocess
    waiver_lib = os.path.join(sys.argv[3], "lib", "waiver-log.sh")
    if not os.path.isfile(waiver_lib):
        print("[avail-gate] WARN 豁免账本库缺失，FORCE_PLANS 留痕跳过", file=sys.stderr)
    else:
        try:
            subprocess.run(["bash", waiver_lib, "record", "--plan-dir", plan_dir,
                            "--gate", "check-availability-claims.sh", "--kind", "FORCE",
                            "--via", "AVAIL_GATE_FORCE_PLANS=1"], check=False)
        except Exception as exc:
            print(f"[avail-gate] WARN 豁免留痕失败：{exc}", file=sys.stderr)


def _parse_ts(anchor_str):
    m = re.search(r"ts=([^;]+)", str(anchor_str or ""))
    return m.group(1) if m else ""


def _parse_class(anchor_str):
    m = re.search(r"(?:^|;)class=([^;]*)", str(anchor_str or ""))
    return m.group(1).strip().lower() if m else ""


def _parse_verified(anchor_str):
    """Parse verified field from anchor.

    What: only accepts literal '1' as verified=True; '0'/other/absent as not verified.
    Why:  A8 要求权威来源证据必须明确 verified=1；接受 true/yes 会弱化证据契约，
          让未按 cite-source 规范写入的记录混入。
    """
    m = re.search(r"(?:^|;)verified=([^;]*)", str(anchor_str or ""))
    if not m:
        return None
    v = m.group(1).strip().lower()
    if v == "1":
        return True
    if v in ("0", "false", "no", "true", "yes"):
        return False
    return None


# 记录索引：by_id 精确；by_target 取 ts 最新（兼容 [avail:<target>]）
records_by_id = {}
records_by_target = {}
records_by_target_all = {}  # target -> [records]，用于 A8（同 target 可能有 probe + doc 多条记录）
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
        records_by_target_all.setdefault(tgt, []).append(item)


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
    能力否定判词族 = GLOBAL_WORDS ∪ BLOCK_WORDS ∪ NEGATION_RE_WORDS 命中。
    2026-11-30 结构化重构：移除 429/限流 语境正则与 AUTH_WORDS 中的限流类词——
    状态码/流控现象不是能力否定；写「不可用」才由否定词族命中。
    """
    hit_global = any(w in line for w in GLOBAL_WORDS)
    hit_block = any(w in line for w in BLOCK_WORDS)
    hit_auth = any(w in line for w in AUTH_WORDS)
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
    # 去重保序
    seen = set()
    cap_dedup = []
    for w in cap_words:
        if w not in seen:
            seen.add(w)
            cap_dedup.append(w)
    cap_neg_dedup = _capability_negation_hits(line)
    return hit_global, hit_block, hit_auth, hit_negation, cap_dedup, cap_neg_dedup


# N3: 一次扫描预计算每行元数据与列表项 block
# line_info[i] = dict with keys:
#   raw, in_fence, is_code, is_exempt, is_blank, is_list, list_indent,
#   block_id (-1 if none), eligible_anchor_source
class LineInfo:
    __slots__ = ('raw', 'in_fence', 'is_code', 'is_exempt', 'is_blank',
                 'is_list', 'list_indent', 'block_id', 'eligible_anchor_source',
                 'anchors', 'hit_global', 'hit_block', 'hit_auth', 'hit_negation',
                 'cap_words', 'cap_neg_words', 'is_claim')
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
        self.cap_neg_words = []
        self.is_claim = False


# 规格面小节豁免（2026-12-01 task-research-sweep）：findings.md 由 planctl render 时会把
# Requirements/Goals 原样带出，它们是「契约/目标」而非「对现实世界的断言」，不参与 A1/A9。
# 与既有「task_plan/verification 是规格面默认不扫」同口径，避免规则文案自触发。
SPEC_HEADINGS = ("## Requirements", "## Goals", "## 需求", "## 目标")

# [2026-12-03 S28/C-5-I6] 缺陷登记面豁免（只收窄扫描面，不动 A1..A9 判定规则）
# What: 形如 `- **I6 ...` / `- [issue I7] ...` / `缺陷：` / `问题：` / `bug：` 的行，以及
#       `## Error Log` 段落（到下一个同级或更高级标题为止）内的行，一律不作为 availability claim。
# Why:  这些是「登记他处已观测到的失败」而非「本通道不可用」的能力断言；判例
#       plans/task-tpi-real-task-002-20261202/findings.md I6 正是描述缺陷时命中词表被误拦，
#       要求为缺陷登记补 probe-channel 记录在语义上无解。不改变真断言的判定（差异对照见 selftest）。
# 边界: `<!-- ` 注释行已由 EXEMPT_PREFIXES 覆盖；这里不豁免普通正文里的能力否定措辞。
_DEFECT_LINE_RE = re.compile(
    r'^(?:[-*+]\s+)?(?:\*\*I\d+\b|\[issue\b|(?:缺陷|问题|bug)[：:])', re.I
)
_ERROR_LOG_HEADING_RE = re.compile(r'^#{1,6}\s+Error Log\s*$', re.I)


def defect_registration_mask(infos):
    """标记缺陷登记行与 Error Log 段落行（供 precompute 统一置 is_exempt）。

    What: 行级匹配登记前缀；段级从 Error Log 标题起，到下一个级别<=起始级别的标题结束，
          段内子标题仍属该段。
    Why: 错误登记是事实记录，不是对工具/通道能力的否定断言；用结构（前缀+段落）判定，
          不做散文推断，避免误放真正的能力否定断言。
    """
    mask = [False] * len(infos)
    cur_level = 0
    for i, info in enumerate(infos):
        s = info.raw.strip()
        hm = re.match(r'^(#{1,6})\s+\S', s)
        if hm:
            level = len(hm.group(1))
            if _ERROR_LOG_HEADING_RE.match(s):
                cur_level = level
                mask[i] = True
                continue
            if cur_level and level <= cur_level:
                cur_level = 0
        if cur_level or _DEFECT_LINE_RE.match(info.raw.lstrip()):
            mask[i] = True
    return mask


def spec_mask(infos):
    mask = [False] * len(infos)
    cur = False
    for i, info in enumerate(infos):
        s = info.raw.strip()
        if s.startswith("## "):
            cur = any(s.startswith(h) for h in SPEC_HEADINGS)
        mask[i] = cur
    return mask


def precompute(lines):
    n = len(lines)
    infos = [LineInfo(l) for l in lines]
    _defect = defect_registration_mask(infos)  # [2026-12-03 S28/C-5-I6] 缺陷登记面先标记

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
        if _defect[i]:
            # [2026-12-03 S28/C-5-I6] 缺陷登记段不参与 claim/锚收集，A1..A9 与 A9 段扫描均跳过
            info.is_exempt = True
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
        hg, hb, ha, hn, cap, cap_neg = line_neg_hits(raw, prev_raw, next_raw)
        info.hit_global, info.hit_block, info.hit_auth, info.hit_negation = hg, hb, ha, hn
        info.cap_words = cap
        info.cap_neg_words = cap_neg
        info.is_claim = bool(hg or hb or ha or hn or cap_neg)
        info.eligible_anchor_source = True

    return infos, block_members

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
    _spec = spec_mask(infos)

    for idx0, info in enumerate(infos):
        if _spec[idx0] or not info.is_claim:
            continue
        claims += 1
        where = f"{os.path.basename(path)}:{idx0 + 1}"
        line = info.raw

        # M3: 锚只能来自与断言同一列表项的正常正文行；围栏/缩进代码块/豁免行不得充当锚来源。
        # 绑定范围：同一行 ∪ 同一列表项块内的正常正文行；非列表正文按段落（C）绑定。
        # 2026-11-30 结构化重构：锚元组 (aid, scope_decl)；scope_decl=None → 全局断言，"session" → 会话断言。
        # 去重键=(aid,scope_decl)；同一 aid 若同时出现 global 与 session 声明 → 冲突 A5 FAIL（顺序无关）。
        anchors = []
        seen_pairs = set()       # (aid, scope_decl)
        seen_by_aid = {}         # aid -> set(scope_decl)
        conflict_aids = set()

        def _collect_anchor(a, sdecl):
            norm = "session" if sdecl == "session" else "global"
            prev = seen_by_aid.setdefault(a, set())
            prev.add(norm)
            if len(prev) > 1:
                conflict_aids.add(a)
            pair = (a, "session" if norm == "session" else None)
            if pair not in seen_pairs:
                seen_pairs.add(pair)
                anchors.append(pair)

        # same line anchors (line itself is eligible since is_claim implies eligible)
        for a, sdecl in info.anchors:
            _collect_anchor(a, sdecl)
        bid = info.block_id
        if bid >= 0:
            for k in block_members.get(bid, []):
                if k == idx0:
                    continue
                kinf = infos[k]
                if not kinf.eligible_anchor_source:
                    continue
                for a, sdecl in kinf.anchors:
                    _collect_anchor(a, sdecl)
        else:
            # C: non-list body - bind anchors within same paragraph (no blank/fence/exempt/list/code break)
            def _para_peer(kinf):
                return (kinf.block_id < 0 and not kinf.is_blank and not kinf.in_fence
                        and not kinf.is_code and not kinf.is_exempt and not kinf.is_list)
            k = idx0 - 1
            while k >= 0 and _para_peer(infos[k]):
                kinf = infos[k]
                if kinf.eligible_anchor_source:
                    for a, sdecl in kinf.anchors:
                        _collect_anchor(a, sdecl)
                k -= 1
            k = idx0 + 1
            while k < len(infos) and _para_peer(infos[k]):
                kinf = infos[k]
                if kinf.eligible_anchor_source:
                    for a, sdecl in kinf.anchors:
                        _collect_anchor(a, sdecl)
                k += 1

        if not anchors:
            # [2026-12-02 task-tpi-p0-fixes] 带 file:line + rc/观测事实 的缺陷陈述不按“通道不可用断言”处理；
            # 只拦截真正无证据的能力否定。Why: 真实会话缺陷报告常含“脚本 path:line rc=1 观测到…”，
            # 这类是有第一手观测锚的缺陷陈述，不等于“通道不可用”全局断言。
            _a1_fl = re.search(r'(?<![A-Za-z0-9_\[\]])(?:[A-Za-z0-9_./~@+\-]+/[A-Za-z0-9_./~@+\-]*\.[A-Za-z0-9]{1,12}|\b[A-Za-z0-9_.\-]+\.(?:sh|py|js|ts|md|json|ya?ml|toml)\b):\d+', line)
            _a1_obs = re.search(r'\brc\s*[=!]=?\s*\d+\b|\bexit(?:\s+code)?\s*[=!:=]?\s*\d+\b|观测事实|观测到|实测|返回码|observed|stderr|stdout', line, re.I)
            if _a1_fl and _a1_obs:
                # 有观测锚的缺陷陈述：不作为 availability claim 拦截
                continue
            fails.append(f"{where} A1 断言无证据锚 [avail:<channel>]：「{line.strip()[:60]}」")
            continue

        if conflict_aids:
            for aid in sorted(conflict_aids):
                fails.append(
                    f"{where} A5 冲突声明：同一锚 [avail:{aid}] 在同一绑定窗口同时声明了全局与会话级作用域"
                    f"（既有 [avail:{aid}] 又有 [avail:{aid}|session]），无法判定；请只保留一种"
                )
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

        for aid, scope_decl in anchors:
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

            rec_scope = scope_val
            rec_target = str(rec.get("target") or "").strip()
            hit_global = info.hit_global
            hit_block = info.hit_block
            hit_auth = info.hit_auth
            hit_negation = info.hit_negation
            cap_neg = bool(hit_global or hit_block or hit_negation)
            cap_neg_claim = info.cap_neg_words  # A8: 能力否定词命中（强否定无条件；弱否定需同文能力名词）

            # A8: 能力否定（接口不存在/不支持/未实现等）须有权威来源证据。
            # 同 target 至少一条 class=doc|spec 且 verified=1 的 evidence_faces 记录；
            # 且 method 非空并含 "doc:" 前缀（cite-source 写入形态 method=doc:<src>）。
            # 运行时 probe-only 不足以证明能力不存在。运行时不可用类（不可用/失败/超时/被阻塞）不受 A8 约束。
            # 弱否定词（不存在/不支持）仅在同文出现能力名词时才触发；target 名称不计为能力名词证据。
            if cap_neg_claim:
                tgt_records = records_by_target_all.get(rec_target, [])
                has_authoritative = False
                for tr in tgt_records:
                    tr_anchor = str(tr.get("anchor") or "")
                    tr_class = _parse_class(tr_anchor)
                    tr_verified = _parse_verified(tr_anchor)
                    tr_method = str(tr.get("method") or "").strip()
                    method_ok = bool(tr_method) and tr_method.startswith("doc:")
                    if tr_class in ("doc", "spec") and tr_verified is True and method_ok:
                        has_authoritative = True
                        break
                if not has_authoritative:
                    fails.append(
                        f"{where} A8 能力否定须持权威来源（官方文档/接口规范）证据；"
                        f"一次运行时失败不足以证明能力不存在。"
                        f"修法：cite-source.sh --class doc --src <文档:行|URL> "
                        f"(target={rec_target}, hit={','.join(cap_neg_claim[:4])}, requires verified=1+method=doc:<src>)"
                    )

            # A5: scope 越级（结构化唯一规则，无散文推断）
            #   全局断言 [avail:x]         + record scope=session → FAIL
            #   全局断言 [avail:x]         + record scope=global  → OK
            #   会话断言 [avail:x|session] + record scope=session → OK
            #   会话断言 [avail:x|session] + record scope=global  → OK
            if cap_neg and scope_decl != "session" and rec_scope == "session":
                a5_hit_words = info.cap_words if info.cap_words else list(GLOBAL_WORDS)
                anchor_disp = f"[avail:{aid}|session]" if scope_decl == "session" else f"[avail:{aid}]"
                fails.append(
                    f"{where} A5 scope 越级：全局断言 {anchor_disp} 绑定 session 证据（scope=session），"
                    f"却写出能力否定判词「{line.strip()[:50]}」(hit={','.join(a5_hit_words[:4])})——"
                    f"本会话失败 ≠ 通道不可用；修法：改写为 [avail:{aid}|session] 或补 global 探针"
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
            # A8 doc/spec 引用记录的 REACHABLE 表示"文档可取证"，不表示"通道可用"，
            # 因此不与能力否定判词冲突（doc 反而可能支撑"接口不存在"）。
            rec_class = _parse_class(anchor)
            if status == "REACHABLE" and rec_class not in ("doc", "spec") and (hit_global or hit_block or hit_negation):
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

# ─── A9: 路径当前缺失 + 中止判词 → 必须持 class=history 且 verified=1 证据 ───
# What: 「某文件/产出物当前不存在」不能直接推出「不可调研/任务不可达」。
# Why:  判例(2026-12-01)=调研任务中目标文件当前被删除，执行方以「不存在」为由中止调研；
#       而 git 历史完全可查。97.8.7 豁免裸「文件不存在」不触发 A8，本判据补上该口子。
# 结构化触发（不做散文推断）: ①路径 token 且该路径当前不存在（机器判定）
#                             ②同一列表项/段落出现中止判词。
A9_ABORT_WORDS = (
    "不可调研", "无法调研", "中止调研", "放弃调研", "停止调研", "无法取证",
    "无法继续", "不能继续", "无法推进", "任务不可达", "调研不可达",
)
A9_PATH_TOKEN_RE = re.compile(
    r'(?<![\w:/])(?:[\w.-]+/)+[\w.-]+'
    r'|(?<![\w:])(?:/[\w.-]+)+'                              # 绝对路径（/a/b.md）
    r'|(?<![\w./-])(?:[\w-]+\.)+(?:md|txt|json|ya?ml|py|sh|ts|js|csv|png|jpe?g|pdf|docx?|xlsx?)(?![\w./-])'
)
HIST_ANCHOR_RE = re.compile(r'\[hist:([^\]|]+)(?:\|[^\]]*)?\]')


def _a9_repo_root():
    d = os.path.abspath(plan_dir)
    for _ in range(12):
        if os.path.isdir(os.path.join(d, ".git")):
            return d
        nd = os.path.dirname(d)
        if nd == d:
            break
        d = nd
    return ""


def _a9_path_missing(tok):
    tok = tok.strip().strip("`'\"()[]{}<>,;")
    if not tok or tok.startswith("http") or tok.startswith("-"):
        return False
    cands = []
    if _A9_REPO:
        cands.append(os.path.join(_A9_REPO, tok))
    cands.extend([os.path.join(plan_dir, tok), tok])
    for c in cands:
        if c and os.path.exists(c):
            return False
    return True


_A9_REPO = _a9_repo_root()
a9_hits = 0
_seen_blocks = set()
for path in candidates:
    if not os.path.isfile(path):
        continue
    try:
        lines = open(path, encoding="utf-8").read().splitlines()
    except Exception:
        continue
    infos, block_members = precompute(lines)
    _spec = spec_mask(infos)
    for idx0, info in enumerate(infos):
        if _spec[idx0] or info.in_fence or info.is_code or info.is_exempt:
            continue
        # 同一列表项/段落只判一次（规则口径=窗口级，非单行）
        if info.block_id >= 0:
            if info.block_id in _seen_blocks:
                continue
            _seen_blocks.add(info.block_id)
            win_idx = list(block_members.get(info.block_id, []))
        else:
            win_idx = [idx0]
            k = idx0 - 1
            while k >= 0 and not infos[k].is_blank and not infos[k].in_fence and not infos[k].is_exempt and not infos[k].is_list:
                win_idx.append(k); k -= 1
            k = idx0 + 1
            while k < len(infos) and not infos[k].is_blank and not infos[k].in_fence and not infos[k].is_exempt and not infos[k].is_list:
                win_idx.append(k); k += 1
            win_idx.sort()
        window = "\n".join(infos[k].raw for k in win_idx)
        if "[hist-skip]" in window:
            continue
        if not any(w in window for w in A9_ABORT_WORDS):
            continue
        # 缺失路径 token 全窗口收集（跳过代码/围栏行），去重保序
        toks = []
        for k in win_idx:
            if infos[k].in_fence or infos[k].is_code:
                continue
            for m in A9_PATH_TOKEN_RE.finditer(infos[k].raw):
                t = m.group(0)
                if _a9_path_missing(t) and t not in toks:
                    toks.append(t)
        if not toks:
            continue
        a9_hits += 1
        where = f"{os.path.basename(path)}:{idx0 + 1}"
        # 逐 token 覆盖：每个缺失路径都必须有对应 history 记录，禁「一证多放行」
        covered = set()
        for m in HIST_ANCHOR_RE.finditer(window):
            rec = resolve_anchor(m.group(1).strip())
            if rec is None:
                continue
            anchor = str(rec.get("anchor") or "")
            if _parse_class(anchor) != "history" or not _parse_verified(anchor):
                continue
            tgt = str(rec.get("target") or "")
            for t in toks:
                if t in tgt or t in anchor:
                    covered.add(t)
        missing_cov = [t for t in toks if t not in covered]
        if missing_cov:
            fails.append(
                f"{where} A9 路径缺失推诿：{'/'.join(missing_cov[:2])} 当前不存在，正文以中止判词收尾；"
                f"须先跑 git-history-probe.sh（或 research-sweep.sh）取证并挂 [hist:<id>] 锚"
            )

if claims == 0 and a9_hits == 0:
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

print(f"[avail-gate] PASS: {claims} 条可用性断言 + {a9_hits} 条路径缺失断言均有证据（mode={mode}）")
sys.exit(0)
PY
