#!/usr/bin/env bash
# ledger-append.sh — progress-tracker 账本（JSONL）唯一写入入口
#
# What:
#   用法: ledger-append.sh <topic> --target <T> --action <A> [选项]
#     --status  done|in_progress|blocked|reverted   默认 done
#     --effect  <文本>        预期效果/验证信号
#     --changed <c1,c2,...>   受影响文件/资源（逗号分隔，内部转 JSON 数组）
#     --note    <文本>        补充说明
#     --ledger-dir <dir>      直接指定账本根（用户级回退用；缺省按项目根解析）
#     --project-root <root>   显式项目根（缺省 git rev-parse --show-toplevel，再退回 pwd）
#     --dry-run               只打印将要追加的行，不写盘
#   输出: `[progress-tracker] 已追加: <file> (status=<s>)` + 该文件当前行数
#   退出码: 0=成功 / 1=用户输入错误 / 2=环境错误（缺 jq 等）
#
# Why:
#   S85 脚本优先：账本=结构化状态真值，不允许 SOP 教裸 `echo >>`/`jq >>` 手拼
#   （手拼在 target/action 含双引号时产出非法 JSON，且无并发保护）。
#   本脚本把「平台目录解析 + 字段校验 + JSON 构造 + 加锁追加 + 落盘复核」收敛为单一入口。
#   与 task-planner/scripts/ledger-append.sh 同范式（单行 JSON + flock），但面向
#   项目级主题账本 <project>/<.zcode|.claude>/ledger/<topic>/<topic>.jsonl。

set -euo pipefail

usage() {
  sed -n '3,14p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
}

die_user() { printf 'ERROR: %s\n' "$1" >&2; echo "（用法见 $0 --help）" >&2; exit 1; }
die_env()  { printf 'ENV-ERROR: %s\n' "$1" >&2; exit 2; }

[ $# -ge 1 ] || usage
case "${1:-}" in
  -h|--help) usage ;;
  --self-test)
    # 自检：在临时项目根上跑 3 例（合法追加 / 非法 status 拒收 / dry-run 不写盘）
    command -v jq >/dev/null 2>&1 || die_env "缺少 jq"
    _t="$(mktemp -d "${TMPDIR:-/tmp}/ledger-selftest.XXXXXX")"
    trap 'rm -rf "$_t"' EXIT
    mkdir -p "$_t/.zcode"
    _ok=0; _fail=0
    _pass() { _ok=$((_ok+1)); printf 'TC-%s PASS %s\n' "$1" "$2"; }
    _bad()  { _fail=$((_fail+1)); printf 'TC-%s FAIL %s\n' "$1" "$2"; }
    bash "$0" selftest-topic --target 't"q' --action 'a' --changed 'a.html,b.html' --project-root "$_t" >/dev/null 2>&1 \
      && jq -e . "$_t/.zcode/ledger/selftest-topic/selftest-topic.jsonl" >/dev/null 2>&1 \
      && _pass 1 "合法追加且 JSON 可解析（含双引号 target）" || _bad 1 "合法追加失败"
    _rc=0
    bash "$0" selftest-topic --target t --action a --status bogus --project-root "$_t" >/dev/null 2>&1 || _rc=$?
    if [ "$_rc" -eq 1 ]; then _pass 2 "非法 status 返回 rc=1"; else _bad 2 "非法 status 未返回 rc=1（rc=$_rc）"; fi
    _before="$(grep -c '' "$_t/.zcode/ledger/selftest-topic/selftest-topic.jsonl" 2>/dev/null || echo 0)"
    bash "$0" selftest-topic --target t2 --action a --dry-run --project-root "$_t" >/dev/null 2>&1 || true
    _after="$(grep -c '' "$_t/.zcode/ledger/selftest-topic/selftest-topic.jsonl" 2>/dev/null || echo 0)"
    if [ "$_before" = "$_after" ]; then _pass 3 "dry-run 未写盘"; else _bad 3 "dry-run 写盘了（$_before→$_after）"; fi
    printf '=== TOTAL: PASS=%s FAIL=%s ===\n' "$_ok" "$_fail"
    [ "$_fail" -eq 0 ] || exit 1
    exit 0
    ;;
esac

TOPIC="$1"; shift

TARGET=""; ACTION=""; STATUS="done"; EFFECT=""; CHANGED=""; NOTE=""
LEDGER_ROOT=""; PROJECT_ROOT=""; DRY_RUN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --target)       TARGET="${2:-}"; shift 2 ;;
    --action)       ACTION="${2:-}"; shift 2 ;;
    --status)       STATUS="${2:-}"; shift 2 ;;
    --effect)       EFFECT="${2:-}"; shift 2 ;;
    --changed)      CHANGED="${2:-}"; shift 2 ;;
    --note)         NOTE="${2:-}"; shift 2 ;;
    --ledger-dir)   LEDGER_ROOT="${2:-}"; shift 2 ;;
    --project-root) PROJECT_ROOT="${2:-}"; shift 2 ;;
    --dry-run)      DRY_RUN=1; shift ;;
    *) die_user "未知参数: $1" ;;
  esac
done

command -v jq >/dev/null 2>&1 || die_env "缺少 jq（账本写入必需；apt/brew 安装后重跑）"

# --- 输入校验（可判定，失败即 rc=1） ---
case "$TOPIC" in
  ''|*[!a-z0-9-]*) die_user "topic 必须是 kebab-case（仅小写字母/数字/连字符）: '$TOPIC'" ;;
esac
[ -n "$TARGET" ] || die_user "缺少 --target（操作对象：URL/文件路径/模块名）"
[ -n "$ACTION" ] || die_user "缺少 --action（做了什么，一句话，动词开头）"
case "$STATUS" in
  done|in_progress|blocked|reverted) : ;;
  *) die_user "status 只能是 done|in_progress|blocked|reverted，收到: '$STATUS'" ;;
esac
case "$TARGET" in *$'\n'*) die_user "--target 不得含换行" ;; esac
case "$ACTION" in *$'\n'*) die_user "--action 不得含换行" ;; esac

# --- 平台配置目录解析（跟随既有 .zcode/ 或 .claude/；皆无默认 .zcode/） ---
if [ -z "$LEDGER_ROOT" ]; then
  if [ -z "$PROJECT_ROOT" ]; then
    PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
  fi
  [ -d "$PROJECT_ROOT" ] || die_env "项目根不存在: $PROJECT_ROOT"
  if [ -d "$PROJECT_ROOT/.zcode" ]; then
    LEDGER_ROOT="$PROJECT_ROOT/.zcode/ledger"
  elif [ -d "$PROJECT_ROOT/.claude" ]; then
    LEDGER_ROOT="$PROJECT_ROOT/.claude/ledger"
  else
    LEDGER_ROOT="$PROJECT_ROOT/.zcode/ledger"
  fi
fi

LEDGER_FILE="$LEDGER_ROOT/$TOPIC/$TOPIC.jsonl"

# --- JSON 构造（全部走 jq --arg，禁字符串拼接） ---
CHANGED_JSON=""
if [ -n "$CHANGED" ]; then
  CHANGED_JSON="$(printf '%s' "$CHANGED" | jq -R -c 'split(",") | map(select(length>0))')" \
    || die_user "--changed 解析失败: '$CHANGED'"
fi

LINE="$(jq -cn \
  --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --arg topic "$TOPIC" \
  --arg target "$TARGET" \
  --arg action "$ACTION" \
  --arg status "$STATUS" \
  --arg effect "$EFFECT" \
  --arg note "$NOTE" \
  --arg changed "$CHANGED_JSON" \
  '({ts:$ts, topic:$topic, target:$target, action:$action, status:$status}
    + (if $effect != "" then {effect:$effect} else {} end)
    + (if $changed != "" then {changed:($changed|fromjson)} else {} end)
    + (if $note   != "" then {note:$note} else {} end))')"

printf '%s\n' "$LINE" | jq -e . >/dev/null || die_user "内部错误：构造出的行不是合法 JSON"

if [ "$DRY_RUN" = "1" ]; then
  printf '[progress-tracker] DRY-RUN 目标文件: %s\n%s\n' "$LEDGER_FILE" "$LINE"
  exit 0
fi

mkdir -p "$LEDGER_ROOT/$TOPIC"

# --- 加锁追加（有 flock 用 flock；无则退回单写，保持可移植） ---
if command -v flock >/dev/null 2>&1; then
  (
    flock -x 9
    printf '%s\n' "$LINE" >> "$LEDGER_FILE"
  ) 9>>"$LEDGER_FILE.lock"
  rm -f "$LEDGER_FILE.lock" 2>/dev/null || true
else
  printf '%s\n' "$LINE" >> "$LEDGER_FILE"
fi

# --- 落盘复核（行数 + 末行可解析） ---
LINES="$(grep -c '' "$LEDGER_FILE" 2>/dev/null || echo 0)"
tail -n 1 "$LEDGER_FILE" | jq -e . >/dev/null || die_env "写入后末行非合法 JSON: $LEDGER_FILE"

printf '[progress-tracker] 已追加: %s (status=%s, 共 %s 行)\n' "$LEDGER_FILE" "$STATUS" "$LINES"
