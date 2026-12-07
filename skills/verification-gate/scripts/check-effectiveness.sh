#!/usr/bin/env bash
# check-effectiveness.sh — 起效证明门（Effectiveness Gate, Rule 133）
#
# What: 命中「机制/判据/门/技能/规范/生效/起效/消费/调用点/加载链」等生效声明词的计划，
#       完成声称前必须同时有①可解析的 [effectiveness:replay] 时点证据锚（E1）
#       ②指向消费面而非指针计数/纸面写入的可执行回放命令（E2）。
# Why:  2026-12-06 用户裁决（判例 sess_3f28ea3b）：VC 全 pass、27 处 md 指针齐全、
#       30× 未授权 FAILOPEN，但完成时点 chain_integrity_check.py:628 调用点不存在
#       （仅 :547 定义，c4d00fb 二次令后才补挂）。既有门只拦真空命令与调研权重，
#       拦不住「真命令但判错对象（计数/写文档/不破坏 exit 0）」，故独立成门。
# 判据锚: skills/verification-gate/references/critical-rules-verification.md Rule 133.1-133.4
#         （P0，2026-12-06 task-effectiveness-gate-20261206）；
#         plans/task-effectiveness-gate-20261206/design/design-comparison.md §0 样例 C（输出形态）
#         与 §4（扫描面/词表/replay 锚/豁免双锚/档位/mini-l0 SKIP）。
# 判据:
#   E1 生效声明词命中（默认词表 + scope_limits[category=生效声明词表].allow + env 扩展）
#      且 findings.md/progress.md 的 [effectiveness:replay] 锚可解析（path:line 文件存在且行号在界）
#      且锚行同行含双向结果（判例形态 FAIL / 合规形态 PASS）且锚不指向计划自身文件
#      → PASS；无标记/锚不可解析/缺双向结果/自指锚 → FAIL。
#      [2026-12-06 CR 修 B1] 原实现只验「文件存在+行号在界」即输出未经验证的消费面断言，
#      自指锚（plan-state.json:1/findings.md:1）可绕门且文案造假；改为验双向结果+拒自指，
#      文案收敛为「行号在界+双向结果齐」，不声称未验证的消费面调用点。
#   E2 声明命中计划的 vcs[].command 全部为指针计数/纸面回放写入文档等不充分形态，
#      无 --fixture / 回放 / 调用点双命中形态的可执行回放命令 → FAIL；
#      命中 133.3 六类不充分证据逐行点名（①指针计数 ②纸面回放写入文档
#      ③不破坏 exit 0 ④未授权 FAILOPEN ⑤函数定义无调用点 ⑥事后补挂时序）。
#      [2026-12-06 CR 修 B2] ④⑤⑥ 类对结论有否决力（不被同句 --fixture 字面冲销）；
#      --fixture/fixtures/ 夹具路径须真实存在，否则不算强命令。
#   豁免：仅纯文档/一次性数据交付；须 .research-budget-side/<sid>.exempt（理由≥10字）
#      + findings [effectiveness:N/A] 行级登记（理由≥10字）双锚，缺一即 FAIL。
#   SKIP：TASK_PLANNER_EFFECTIVENESS_ENFORCE=off；created_at < 2026-12-06（存量不追溯，
#      但若 .plan-attestation attested_at 已在上线日及之后 = 自报日期矛盾 → FAIL 不 SKIP，
#      [2026-12-06 CR 修 M1] 防编辑 created_at 一行即整门逃逸）；
#      plan_tier ∈ {mini,l0,l0-lite} 且无机制交付声明（含声明不 SKIP，防降档绕过）。
# 档位/rc: TASK_PLANNER_EFFECTIVENESS_ENFORCE=enforce|warn|off（默认 enforce）；
#      CLI --warn/--enforce 覆盖 env；rc 0=PASS/SKIP、1=FAIL、2=输入/环境错误。
# Usage: bash check-effectiveness.sh <plan-dir|plan-state.json> [--only E1|E2] [--warn|--enforce]
# Examples:
#   bash skills/task-planner/scripts/check-effectiveness.sh plans/task-effectiveness-gate-20261206
#   bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir> --only E1
#   TASK_PLANNER_EFFECTIVENESS_ENFORCE=warn bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir>
#   TASK_PLANNER_EFFECTIVENESS_TERMS='流水线|pipeline' bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir>
# 依赖: bash + jq（plan-state 读取与结构校验）；SKIP/豁免调用 scripts/lib/waiver-log.sh 留痕（缺失不阻断）。
# [2026-12-06 task-effectiveness-gate-20261206 S4] 新建门本体；不接线 check-complete.sh（S5 负责）。
# [2026-12-06 CR 修 B1/B2/M1/M4/N2] 判据源=plans/task-effectiveness-gate-20261206/subagent-state/7-cr-review.md §3。
set -euo pipefail

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
PREFIX='[effectiveness-gate]'
SKIP_SINCE='2026-12-06'
# [2026-12-06 CR 修 M4（部分采纳）] 补入 133.1 首组中的确定性词「门禁真源|判据文档|挂接」；
# 裸「门/机制/规范/判据」太泛（纯文档计划常含这些词）易误伤，未采纳 CR 全量加词建议。
# 取舍 = 精确词优先 + 保留项目侧 scope_limits/env 扩展口，避免词表放宽成事实上的全命中。
EFF_TERMS='起效|生效|消费|调用点|主动面|加载链|被.*消费|[eE]ffectiveness|replay|门禁真源|判据文档|挂接'
# 与 check-research-footing.sh:206-210 同构的 path:line 锚（去 lookbehind，ERE 兼容）
PATHLINE_ERE='[[:alnum:]_./~@+-][[:alnum:]_./~@+ -]*\.[[:alnum:]]{1,12}:[0-9]+(-[0-9]+)?'

usage() {
  printf '%s\n' \
    'Usage: bash check-effectiveness.sh <plan-dir|plan-state.json> [--only E1|E2] [--warn|--enforce]' \
    '  --only E1|E2        只判并只输出指定子检查（另一个子检查的 FAIL 不影响 rc）' \
    '  --warn|--enforce    覆盖 env TASK_PLANNER_EFFECTIVENESS_ENFORCE' \
    '  env TASK_PLANNER_EFFECTIVENESS_ENFORCE=enforce|warn|off（默认 enforce；off=整门 SKIP，须 decisions 登记）' \
    '  env TASK_PLANNER_EFFECTIVENESS_TERMS=<正则片段>  追加生效声明词表（项目侧也可写 plan-state scope_limits）' \
    'Examples:' \
    '  bash skills/task-planner/scripts/check-effectiveness.sh plans/task-effectiveness-gate-20261206' \
    '  bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir> --only E2 --warn' \
    '  TASK_PLANNER_EFFECTIVENESS_ENFORCE=warn bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir>'
}

err() {
  printf '%s ERROR %s\n' "$PREFIX" "$*" >&2
  exit 2
}

# --only 预扫描：允许出现在参数任意位置；仅选择性缓冲 stdout，stderr 直通（对齐模板:38-74）。
ONLY=''
TARGETS=()
MODES=()
_need_only=0
for _arg in "$@"; do
  if [ "$_need_only" -eq 1 ]; then
    case "$_arg" in
      E1|E2) ONLY="$_arg" ;;
      *) err "--only 取值非法: $_arg（可用 E1|E2）" ;;
    esac
    _need_only=0
    continue
  fi
  case "$_arg" in
    --only) _need_only=1 ;;
    --warn|--enforce) MODES+=("$_arg") ;;
    -h|--help) usage; exit 0 ;;
    *) TARGETS+=("$_arg") ;;
  esac
done
[ "$_need_only" -eq 0 ] || err '--only 缺少取值（可用 E1|E2）'
[ "${#TARGETS[@]}" -eq 1 ] || { usage >&2; err '须且仅须一个 <plan-dir|plan-state.json>'; }
[ "${#MODES[@]}" -le 1 ] || err '至多一个 --warn/--enforce'

ENV_MODE="${TASK_PLANNER_EFFECTIVENESS_ENFORCE:-enforce}"
case "$ENV_MODE" in
  enforce|warn|off) ;;
  *) err "TASK_PLANNER_EFFECTIVENESS_ENFORCE 取值非法: $ENV_MODE（可用 enforce|warn|off）" ;;
esac
MODE="$ENV_MODE"
if [ "${#MODES[@]}" -eq 1 ]; then MODE="${MODES[0]#--}"; fi

TARGET="${TARGETS[0]}"
if [ -d "$TARGET" ]; then
  PLAN_DIR="$(cd "$TARGET" 2>/dev/null && pwd)" || err "无法进入计划目录: $TARGET"
  STATE_PATH="$PLAN_DIR/plan-state.json"
elif [ -f "$TARGET" ]; then
  case "$TARGET" in
    *.json)
      STATE_PATH="$TARGET"
      PLAN_DIR="$(cd "$(dirname "$TARGET")" 2>/dev/null && pwd)" || err "无法解析计划目录: $TARGET"
      ;;
    *)
      PLAN_DIR="$(cd "$(dirname "$TARGET")" 2>/dev/null && pwd)" || err "无法解析计划目录: $TARGET"
      STATE_PATH="$PLAN_DIR/plan-state.json"
      ;;
  esac
else
  err "路径不存在: $TARGET"
fi
[ -f "$STATE_PATH" ] || err "plan-state.json 不存在: $STATE_PATH"

BUF=()
emit() {
  local code="$1"; shift
  if [ -z "$ONLY" ]; then printf '%s %s\n' "$PREFIX" "$*"; return 0; fi
  case "$code" in "$ONLY"|G) BUF+=("$*") ;; esac
  return 0
}
flush() {
  # [2026-12-06 S4] 逐行补前缀：printf 单格式配多参数会让第二行起丢前缀（实测 --only E1 暴露）。
  local _line
  if [ -n "$ONLY" ]; then
    for _line in "${BUF[@]+"${BUF[@]}"}"; do printf '%s %s\n' "$PREFIX" "$_line"; done
  fi
  return 0
}

fail_E1=0
fail_E2=0
global_fail=0
fail() {
  local code="$1"; shift
  case "$code" in
    E1) fail_E1=1 ;;
    E2) fail_E2=1 ;;
    *) global_fail=1 ;;
  esac
  emit "$code" "FAIL $code: $*"
}

waiver_record() {
  local kind="$1" via="$2" ledger="$CORE_SCRIPTS/lib/waiver-log.sh"
  [ -f "$ledger" ] || return 0
  if ! bash "$ledger" record --plan-dir "$PLAN_DIR" --gate check-effectiveness.sh \
      --kind "$kind" --via "$via" >/dev/null 2>&1; then
    printf '%s WARN 豁免账本记录失败（%s/%s）\n' "$PREFIX" "$kind" "$via" >&2
  fi
  return 0
}

skip_gate() {
  local kind="$1"; shift
  emit G "SKIP $*"
  waiver_record "$kind" "$*"
  flush
  exit 0
}

# env off 整门关闭（对齐 Rule 133.4；理由须 decisions 登记，机器不校验）。
[ "$MODE" != off ] || skip_gate OFF 'TASK_PLANNER_EFFECTIVENESS_ENFORCE=off（整门关闭，须在 decisions 登记理由）'

command -v jq >/dev/null 2>&1 || err 'jq 缺失，无法读取 plan-state.json'
jq -e 'type == "object"' "$STATE_PATH" >/dev/null 2>&1 || err 'plan-state.json 根非 object'
for _f in goals requirements vcs scope_limits; do
  jq -e --arg f "$_f" '.[$f] == null or (.[$f] | type == "array")' "$STATE_PATH" >/dev/null 2>&1 \
    || err "$_f 类型非法: 期望 list/null/缺省"
done
for _f in goals requirements vcs; do
  jq -e --arg f "$_f" '((.[$f] // []) | all(type == "object"))' "$STATE_PATH" >/dev/null 2>&1 \
    || err "$_f 元素类型非法: 期望 object"
done

TMP_D="$(mktemp -d "${TMPDIR:-/tmp}/effectiveness-gate.XXXXXX")" || err 'mktemp 失败'
trap 'rm -rf -- "$TMP_D"' EXIT

CREATED="$(jq -r '.created_at // ""' "$STATE_PATH")"
TIER="$(jq -r '.plan_tier // ""' "$STATE_PATH" | tr '[:upper:]' '[:lower:]')"
# 扫描五列（不扫纯计数列）：goals[].verify / requirements[].text /
# vcs[].criterion / vcs[].command / vcs[].evidence（Rule 133.4、设计 §4）。
jq -r '[ ((.goals // [])[] | (.verify // "")), ((.requirements // [])[] | (.text // "")),
         ((.vcs // [])[] | ((.criterion // ""), (.command // ""), (.evidence // ""))) ] | join("\n")' \
  "$STATE_PATH" > "$TMP_D/scan.txt"
jq -r '((.vcs // [])[] | [(.id // ""), (.criterion // ""), (.command // ""), (.evidence // "")] | @tsv)' \
  "$STATE_PATH" > "$TMP_D/vcs.tsv"
EXT_TERMS="$(jq -r '[ ((.scope_limits // [])[] | select(.category == "生效声明词表") | ((.allow // [])[] | tostring)) ] | join("|")' "$STATE_PATH")"
[ -z "$EXT_TERMS" ] || EFF_TERMS="$EFF_TERMS|$EXT_TERMS"
[ -z "${TASK_PLANNER_EFFECTIVENESS_TERMS:-}" ] || EFF_TERMS="$EFF_TERMS|$TASK_PLANNER_EFFECTIVENESS_TERMS"

# grep -E 非法正则返回 2，不能静默当「未命中」；空输入下合法正则恒返回 1。
_validate_terms() {
  local rc
  set +e
  printf '' | grep -E -q -- "$EFF_TERMS" 2>/dev/null
  rc=$?
  set -e
  [ "$rc" -ne 2 ] || err "生效声明词表正则非法: $EFF_TERMS"
}
_validate_terms

DECL=0
if grep -E -q -- "$EFF_TERMS" "$TMP_D/scan.txt"; then DECL=1; fi

# legacy 截止（上线日不追溯存量，对齐模板 F7_SINCE 与 Rule 133.4）。
# [2026-12-06 S4] created_at 是 UTC Z 时间戳而 SKIP_SINCE 是本地上线日；按本地日历日折算，
# 避免上线当日 00:00-08:00 CST（UTC 前一日）的计划被误判为存量而绕过本门。
CREATED_DAY="${CREATED:0:10}"
if [ -n "$CREATED" ]; then
  if _converted="$(date -d "$CREATED" '+%F' 2>/dev/null)"; then
    CREATED_DAY="$_converted"
  else
    emit G 'WARN created_at 日期折算失败，回退原始 UTC 日期（可能导致上线当日计划误判 legacy）'
  fi
fi
# [2026-12-06 CR 修 M1] What: legacy 自报 created_at 若与 .plan-attestation 的 attested_at 矛盾 → FAIL 不 SKIP。
# Why: 原实现信任计划可自行编辑的 created_at，改一行即可整门 SKIP；attest 记录是完成时的独立时点锚。
# 边界: 无 .plan-attestation 的真实存量计划维持 SKIP（不追溯）；attested_at 折算失败只 WARN 不臆断。
ATTEST_AT=''
if [ -f "$PLAN_DIR/.plan-attestation" ]; then
  ATTEST_AT="$( (grep -E '^attested_at=' "$PLAN_DIR/.plan-attestation" 2>/dev/null || true) | head -n 1 | cut -d= -f2- | tr -d '\r')"
fi
_attest_day=''
legacy_contradiction=0
if [[ -n "$CREATED" && "$CREATED_DAY" < "$SKIP_SINCE" && -n "$ATTEST_AT" ]]; then
  if _converted="$(date -d "$ATTEST_AT" '+%F' 2>/dev/null)"; then
    _attest_day="$_converted"
    if [[ "$_attest_day" > "$SKIP_SINCE" || "$_attest_day" == "$SKIP_SINCE" ]]; then legacy_contradiction=1; fi
  else
    emit G "WARN .plan-attestation attested_at 日期折算失败（$ATTEST_AT）：legacy 判定仅依自报 created_at"
  fi
fi
if [ "$legacy_contradiction" -eq 1 ]; then
  global_fail=1
  emit G "FAIL legacy 自报 created_at 与 .plan-attestation attested_at 矛盾（created_at=$CREATED → $CREATED_DAY < $SKIP_SINCE；attested_at=$ATTEST_AT → $_attest_day >= $SKIP_SINCE）：伪造嫌疑，按生效计划判，不 SKIP"
fi
if [[ -n "$CREATED" && "$CREATED_DAY" < "$SKIP_SINCE" ]] && [ "$legacy_contradiction" -eq 0 ]; then
  skip_gate LEGACY "legacy 计划（created_at=$CREATED → 本地日期 $CREATED_DAY < $SKIP_SINCE），不追溯存量"
fi

# 豁免双锚（复用 check-research-budget.sh:226-266 行级锚定判据：marker 行首 + 同行理由≥10字；
# .exempt 去空白≥10字；两者 AND，缺一不豁免）。
findings_na_valid() {
  local f="$1" line reason compact has_marker=0 ok=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in *'[effectiveness:N/A]'*) has_marker=1 ;; esac
    if [[ "$line" =~ ^[[:space:]]*([\-\*][[:space:]]+)?(\*\*)?\[effectiveness:N/A\] ]]; then
      reason="${line#*\[effectiveness:N/A\]}"
      compact="${reason//[[:space:]]/}"
      [ "${#compact}" -ge 10 ] && ok=1
    fi
  done < "$f"
  [ "$has_marker" -eq 1 ] && [ "$ok" -eq 1 ]
}
exempt_reason_valid() {
  local f="$1" compact
  [ -f "$f" ] || return 1
  compact="$(tr -d '[:space:]' < "$f" 2>/dev/null)" || return 1
  [ "${#compact}" -ge 10 ]
}
exemption_valid() {
  local pd="$1" e
  [ -f "$pd/findings.md" ] || return 1
  findings_na_valid "$pd/findings.md" || return 1
  shopt -s nullglob
  for e in "$pd"/.research-budget-side/*.exempt; do
    if exempt_reason_valid "$e"; then shopt -u nullglob; return 0; fi
  done
  shopt -u nullglob
  return 1
}

# [2026-12-06 S4] 只把「行级 N/A 登记」当成豁免主张；
# 设计稿/条款正文里引用 [effectiveness:N/A] 的散文不算登记（实测本计划 findings:9 即此类）。
# [2026-12-06 CR 修 N2] 存在 .exempt 即算豁免主张（去关键词门槛）：理由措辞不含 effectiveness
# 四词但已提交标志文件的计划也必须进入双锚对账；成立与否仍由 exemption_valid 双锚判定，缺口=FAIL。
NA_CLAIM=0
EXEMPT_GAP=0
if [ -f "$PLAN_DIR/findings.md" ]; then
  while IFS= read -r _na_line || [ -n "$_na_line" ]; do
    if [[ "$_na_line" =~ ^[[:space:]]*([\-\*][[:space:]]+)?(\*\*)?\[effectiveness:N/A\] ]]; then
      NA_CLAIM=1
      break
    fi
  done < "$PLAN_DIR/findings.md"
fi
EXEMPT_FILE=0
EXEMPT_CLAIM=0
shopt -s nullglob
for _e in "$PLAN_DIR"/.research-budget-side/*.exempt; do
  EXEMPT_FILE=1
  EXEMPT_CLAIM=1
done
shopt -u nullglob
EXEMPT_GAP_MSG="豁免双锚不全（findings 行级 N/A 登记=$NA_CLAIM，豁免标志文件存在=$EXEMPT_CLAIM，side 目录 .exempt 总数=$EXEMPT_FILE）：须同时有 .research-budget-side/<sid>.exempt 理由≥10字 与 findings 行首 [effectiveness:N/A] 同行理由≥10字；口述冒领不豁免"
if [ "$NA_CLAIM" -eq 1 ] || [ "$EXEMPT_CLAIM" -eq 1 ]; then
  if exemption_valid "$PLAN_DIR"; then
    skip_gate EXEMPT '纯文档/一次性数据交付：豁免双锚齐备（.exempt 理由≥10字 + findings [effectiveness:N/A] 行级登记≥10字）'
  fi
  EXEMPT_GAP=1
  # DECL=0 的缺口不能被下面的 NODECL SKIP 吞掉；DECL=1 的缺口留到 E1/E2 后判定（正证据可使其冗余）。
  if [ "$DECL" -eq 0 ]; then
    global_fail=1
    emit G "FAIL $EXEMPT_GAP_MSG"
  fi
fi

# mini/l0 无声明 SKIP；含机制交付声明不 SKIP（防降档绕过）。
if [[ "$TIER" =~ ^(mini|l0-lite)$ ]]; then
  if [ "$DECL" -eq 0 ]; then
    skip_gate TIER "plan_tier=$TIER 且未命中生效声明词表（含声明不 SKIP，防降档绕过）"
  fi
  emit G "WARN plan_tier=$TIER 命中机制交付声明，按 Rule 133.4 不 SKIP"
fi

if [ "$DECL" -eq 0 ] && [ "$EXEMPT_GAP" -eq 0 ]; then
  emit G 'WARN 未命中生效声明词表且无豁免双锚：非机制交付须登记 [effectiveness:N/A] + .exempt；机制交付须声明消费面并落 replay 锚'
  skip_gate NODECL '未命中生效声明词表（非机制交付；建议补 N/A 双锚登记）'
fi

# resolve_pathline（复用 check-research-footing.sh:300-339 判据）：文件存在且行号在界。
# [2026-12-06 CR 修 B1] 返回实际命中的文件路径供自指判定；原布尔版只校界，无法区分消费面与计划自身。
resolve_pathline_file() {
  local p="$1" n="$2" cand total
  local -a cands=()
  if [[ "$p" = /* ]]; then
    cands=("$p")
  else
    cands=("$PLAN_DIR/$p" "$PWD/$p" "$REPO_ROOT/$p")
    [ -z "${TASK_PLANNER_ROOT:-}" ] || cands+=("${TASK_PLANNER_ROOT%/}/$p")
  fi
  for cand in "${cands[@]}"; do
    [ -f "$cand" ] || continue
    total="$(awk 'END {print NR+0}' "$cand" 2>/dev/null)" || continue
    if [ "$n" -ge 1 ] && [ "$n" -le "$total" ]; then printf '%s\n' "$cand"; return 0; fi
  done
  return 1
}
resolve_pathline() {
  local hit
  hit="$(resolve_pathline_file "$1" "$2")" || return 1
  [ -n "$hit" ]
}
# 自指锚 = 指向计划自身的 plan-state.json / findings.md / progress.md（含相对路径归一化后等价）。
is_self_anchor() {
  local resolved="$1" d b
  d="$(cd "$(dirname "$resolved")" 2>/dev/null && pwd)" || return 1
  b="$(basename "$resolved")"
  case "$d/$b" in
    "$PLAN_DIR/plan-state.json"|"$PLAN_DIR/findings.md"|"$PLAN_DIR/progress.md") return 0 ;;
  esac
  return 1
}

REPLAY_MARKER=0
REPLAY_OK=0
REPLAY_SAMPLE=''
REPLAY_ANCHOR=''
REPLAY_SELF=0
REPLAY_NO_BIDIR=0
for _doc in findings.md progress.md; do
  [ "$REPLAY_OK" -eq 1 ] && break
  [ -f "$PLAN_DIR/$_doc" ] || continue
  while IFS= read -r _line || [ -n "$_line" ]; do
    [ "$REPLAY_OK" -eq 1 ] && break
    case "$_line" in *'[effectiveness:replay]'*) REPLAY_MARKER=$((REPLAY_MARKER + 1)) ;; *) continue ;; esac
    # 133.2③ 双向结果要件：锚行须同时含「判例形态 ... FAIL」与「合规形态 ... PASS」。
    _bidir=0
    if printf '%s\n' "$_line" | grep -Eq '判例形态.*FAIL' \
       && printf '%s\n' "$_line" | grep -Eq '合规形态.*PASS'; then
      _bidir=1
    else
      REPLAY_NO_BIDIR=$((REPLAY_NO_BIDIR + 1))
    fi
    while IFS= read -r _m; do
      [ "$REPLAY_OK" -eq 1 ] && break
      _p="${_m%:*}"
      _n="${_m##*:}"
      _n="${_n%%-*}"
      [ -n "$REPLAY_SAMPLE" ] || REPLAY_SAMPLE="$_m"
      [ "$_bidir" -eq 1 ] || continue
      _resolved="$(resolve_pathline_file "$_p" "$_n")" || continue
      if is_self_anchor "$_resolved"; then REPLAY_SELF=$((REPLAY_SELF + 1)); continue; fi
      REPLAY_OK=1; REPLAY_ANCHOR="$_m"
    done < <(printf '%s\n' "$_line" | grep -oE "$PATHLINE_ERE" || true)
  done < "$PLAN_DIR/$_doc"
done

# E1：生效声明命中 → 必须有可解析、双向结果齐、非自指的 replay 锚。
E1_STATUS='SKIP'
if [ "$DECL" -eq 1 ]; then
  if [ "$REPLAY_OK" -eq 1 ]; then
    E1_STATUS='PASS'
    emit E1 "PASS E1: [effectiveness:replay] 锚可解析（$REPLAY_ANCHOR；行号在界+双向结果齐）"
  elif [ "$REPLAY_MARKER" -eq 0 ]; then
    E1_STATUS='FAIL'
    fail E1 '目标含「生效声明」词（goals[].verify/requirements[].text/vcs[].criterion/command/evidence），但 findings.md/progress.md 无 [effectiveness:replay] 证据锚；须指向消费面调用点 path:line 或 --fixture 回放命令，并登记双向结果（判例形态 FAIL / 合规形态 PASS）'
  elif [ "$REPLAY_SELF" -gt 0 ]; then
    E1_STATUS='FAIL'
    fail E1 "replay 锚自指（${REPLAY_SAMPLE:-<无 path:line>}）：path:line 指向 plan-state.json/findings.md/progress.md 自身，不构成消费面证据；须指向消费面且同行双向结果齐（133.2③）"
  elif [ "$REPLAY_NO_BIDIR" -gt 0 ]; then
    E1_STATUS='FAIL'
    fail E1 "replay 锚缺双向结果（${REPLAY_SAMPLE:-<无 path:line>}）：锚行须同行含「判例形态 ... FAIL」与「合规形态 ... PASS」（133.2③）"
  else
    E1_STATUS='FAIL'
    fail E1 "replay 标记存在（x$REPLAY_MARKER）但锚不可解析（示例 ${REPLAY_SAMPLE:-<无 path:line>}：文件不存在或行号越界）；133.3⑤ 函数定义无调用点不构成起效证据"
  fi
else
  emit E1 'SKIP E1: 未命中生效声明词表'
fi

# E2：弱命令形态判据（指针计数 / 纸面写入文档 / 不破坏 exit 0 / FAILOPEN / 定义无调用点 / 事后补挂）。
# [2026-12-06 CR 修 B2] What: ④⑤⑥ 类对本条命令有一票否决；--fixture/fixtures/ 路径必须真实存在。
# Why: 原实现只要字面命中 --fixture 即 return 0，判例形态「未授权 FAILOPEN + 定义无调用点
#       + 事后补挂 + --fixture fixture/x.sh（路径不存在）」仍整体 PASS，六类对结论零否决力。
fixture_path_exists() {
  local p="$1" cand
  case "$p" in
    /*) [ -e "$p" ] && return 0 ;;
  esac
  for cand in "$PLAN_DIR/$p" "$PWD/$p" "$REPO_ROOT/$p"; do
    [ -e "$cand" ] && return 0
  done
  [ -z "${TASK_PLANNER_ROOT:-}" ] || { [ -e "${TASK_PLANNER_ROOT%/}/$p" ] && return 0; }
  return 1
}
strong_command() {
  local c="$1" cls
  local -a words=()
  local i=0 w path fixture_ok=0
  # ④⑤⑥ 对结论有否决力：同句 --fixture 字面不得冲销（CR 判例夹具 F）。
  cls="$(weak_classes "$c")"
  case "$cls" in *④*|*⑤*|*⑥*) return 1 ;; esac
  # [2026-12-06 S4] --fixture / fixture 夹具路径 / 调用点双命中 / 命令式回放才算强证据；
  # 「grep findings.md 命中回放记录」是 133.3② 纸面回放，不能靠「回放+bash」误判为强证据。
  # [2026-12-06 S6 修] 复数夹具目录（fixtures/）同为夹具证据，原模式漏匹配（E2 实跑暴露）。
  if printf '%s\n' "$c" | grep -Eqi -- '--fixture|fixtures?/|fixtures?-'; then
    read -ra words <<< "$c"
    for (( i=0; i<${#words[@]}; i++ )); do
      w="${words[i]}"
      case "$w" in
        --fixture)
          path="${words[i+1]:-}"
          [ -n "$path" ] && { fixture_path_exists "$path" && fixture_ok=1; }
          ;;
        --fixture=*)
          path="${w#--fixture=}"
          fixture_path_exists "$path" && fixture_ok=1
          ;;
        *fixture/*|*fixtures/*|fixtures?-*)
          path="$w"
          fixture_path_exists "$path" && fixture_ok=1
          ;;
      esac
    done
    # 夹具字面在但路径解析不到真实文件/目录 → 不算强命令（禁字面凑数）。
    [ "$fixture_ok" -eq 1 ] || return 1
    return 0
  fi
  if printf '%s\n' "$c" | grep -Eq '调用点' \
     && printf '%s\n' "$c" | grep -Eq '定义|双命中|grep -nF|rg -n|grep -n' \
     && printf '%s\n' "$c" | grep -Eq '(bash|python3|node|rg|grep|awk|\.sh|\.py|执行|回放)'; then return 0; fi
  if printf '%s\n' "$c" | grep -Eq '回放' \
     && printf '%s\n' "$c" | grep -Eq '(bash|python3|node|执行|运行)' \
     && ! printf '%s\n' "$c" | grep -Eq '命中回放记录|回放记录写入|写入[[:space:]]*[^[:space:]]+\.md|>>?[[:space:]]*[^[:space:]]+\.md'; then return 0; fi
  return 1
}
weak_classes() {
  local t="$1" out=''
  if printf '%s\n' "$t" | grep -Eq '(rg|grep)[[:space:]]+-[lc]|wc -l|命中数|计数|文件数|指针计数|命中.{0,8}文件'; then
    out="$out ①指针计数"
  fi
  if printf '%s\n' "$t" | grep -Eq '写入[[:space:]]*(verification|findings|progress)\.md|回放记录写入|命中回放记录|回放.{0,12}(findings|verification|progress)\.md|>>?[[:space:]]*[^[:space:]]+\.md|tee[[:space:]]+.*\.md'; then
    out="$out ②纸面回放写入文档"
  fi
  if printf '%s\n' "$t" | grep -Eq '不破坏.{0,20}exit 0|exit 0.{0,20}不破坏|不破坏现有链路'; then
    out="$out ③不破坏 exit 0"
  fi
  if printf '%s\n' "$t" | grep -Eqi 'failop|fail-open|fail_open|未授权'; then
    out="$out ④未授权 FAILOPEN"
  fi
  # [2026-12-06 CR 修 B2] 「定义无调用点」整词本身即⑤，不能因含「调用点」字面被反判为有调用。
  if printf '%s\n' "$t" | grep -Eq '定义无调用点|定义存在但无调用点|仅有定义' \
     || { printf '%s\n' "$t" | grep -Eq '定义' && ! printf '%s\n' "$t" | grep -Eq '调用点'; }; then
    out="$out ⑤函数定义无调用点"
  fi
  if printf '%s\n' "$t" | grep -Eq '事后补挂|补挂|晚于.{0,12}完成|二次令后'; then
    out="$out ⑥事后补挂时序"
  fi
  printf '%s' "$out"
}

E2_STATUS='SKIP'
if [ "$DECL" -eq 1 ]; then
  VC_TOTAL=0
  STRONG=0
  VETO456=0
  while IFS=$'\t' read -r _vid _vcrit _vcmd _vev; do
    [ -n "$_vid" ] || continue
    VC_TOTAL=$((VC_TOTAL + 1))
    if strong_command "$_vcmd"; then STRONG=$((STRONG + 1)); fi
    for _slot in "criterion:$_vcrit" "command:$_vcmd" "evidence:$_vev"; do
      _field="${_slot%%:*}"
      _text="${_slot#*:}"
      _classes="$(weak_classes "$_text")"
      [ -z "$_classes" ] || emit E2 "WARN 133.3$_classes: $_vid vcs[].$_field 命中不充分证据类：${_text:0:110}"
      # [2026-12-06 CR 修 B2] ④⑤⑥ 命中即否决整门 E2，强命令字面不得冲销。
      case "$_classes" in
        *④*|*⑤*|*⑥*) VETO456=1 ;;
      esac
    done
  done < "$TMP_D/vcs.tsv"
  if [ "$VC_TOTAL" -eq 0 ]; then
    E2_STATUS='FAIL'
    fail E2 '生效声明命中但 vcs[] 为空：无可回放命令声明（133.2②）'
  elif [ "$VETO456" -eq 1 ]; then
    E2_STATUS='FAIL'
    fail E2 "命中 133.3 ④⑤⑥ 不充分证据（未授权 FAILOPEN/定义无调用点/事后补挂）：强回放命令（$STRONG/$VC_TOTAL）不冲销否决（CR 修 B2）"
  elif [ "$STRONG" -eq 0 ]; then
    E2_STATUS='FAIL'
    fail E2 "命中 VC 的 vcs[].command 仅由指针计数/纸面回放写入文档/不破坏 exit 0 类构成，无 --fixture/回放/调用点双命中形态的可执行回放命令（VC=$VC_TOTAL，强回放命令=0）"
  else
    E2_STATUS='PASS'
    emit E2 "PASS E2: 命中 VC 的 vcs[].command 含可执行回放命令形态（--fixture/回放/调用点双命中，$STRONG/$VC_TOTAL 条）"
  fi
else
  emit E2 'SKIP E2: 未命中生效声明词表'
fi

# [2026-12-06 CR 修 N2] DECL=1 的豁免缺口在这里收口：默认 FAIL；仅当 E1/E2 正证据双 PASS
# 时降级为 WARN——此时 .exempt 属其它门（如 research-budget）的遗留产物，豁免主张冗余，
# 主仓活跃计划即此形态（有 research-budget .exempt、无 effectiveness N/A、但 replay 锚+强命令齐）。
# 禁止反过来用「有 .exempt」替代 E1/E2 正证据：双锚缺一且正证据不全仍 FAIL。
if [ "$EXEMPT_GAP" -eq 1 ] && [ "$DECL" -eq 1 ]; then
  if [ "$E1_STATUS" = PASS ] && [ "$E2_STATUS" = PASS ]; then
    emit G "WARN $EXEMPT_GAP_MSG；但 E1/E2 正证据齐备，按生效计划判（.exempt 视为其它门产物）"
  else
    global_fail=1
    emit G "FAIL $EXEMPT_GAP_MSG"
  fi
fi

# [2026-12-06 task-effectiveness-gate-20261206 S6 修] What: --only E1|E2 时 rc 只由所指定子检查决定。
# Why: 原实现把 fail_E1/fail_E2/global_fail 一并汇入 rc，--only E1 会被另一子检查的 FAIL 连坐成 rc=1，
#      与 Usage「只判并只输出指定子检查（另一个子检查的 FAIL 不影响 rc）」契约不符（S5 回执遗留风险①）。
if [ -n "$ONLY" ]; then
  case "$ONLY" in
    E1) _only_fail="$fail_E1" ;;
    E2) _only_fail="$fail_E2" ;;
  esac
else
  _only_fail="$(( global_fail + fail_E1 + fail_E2 ))"
  [ "$_only_fail" -gt 0 ] && _only_fail=1
fi
if [ "$_only_fail" -ne 0 ]; then
  if [ "$MODE" = warn ]; then
    emit G 'WARN 档：FAIL 未阻断（mode=warn，档位由 CLI 或 TASK_PLANNER_EFFECTIVENESS_ENFORCE 指定）'
    flush
    exit 0
  fi
  flush
  exit 1
fi

if [ -n "$ONLY" ]; then
  if [ "$ONLY" = E1 ]; then emit G "PASS: E1=$E1_STATUS"; else emit G "PASS: E2=$E2_STATUS"; fi
else
  emit G "PASS: E1=$E1_STATUS E2=$E2_STATUS"
fi
flush
exit 0
