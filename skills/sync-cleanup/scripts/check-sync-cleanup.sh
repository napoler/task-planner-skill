#!/usr/bin/env bash
# check-sync-cleanup.sh — 方案切换残留扫描门（task-posttask-cleanup-20261204）
# What:  读 plan-state.json changes 段 type=switch 声明，扫 Agent 可读面的旧方案关键词残留。
# Why:   用户 2026-12-04 指出方案已切换但旧口径仍散落在说明文档、会被 Agent 选用；
#        残留必须机器检出且由 changes.action 登记处置，禁口头「已同步」冒领完成。
# Usage: check-sync-cleanup.sh --plan-dir <目录>
# Env:   SYNC_CLEANUP_ENFORCE=enforce|warn|off (default enforce)
# Rc:    0=PASS/SKIP/warn 降级, 1=FAIL(enforce), 2=环境错误, 3=用法错误
# 依赖: bash + awk/grep/find（纯 shell，无 python/node）；协议见 ../references/protocol.md。
set -euo pipefail

PLAN_DIR=""
while [ $# -gt 0 ]; do
  case "$1" in
    --plan-dir) [ $# -ge 2 ] || { printf '[sync-cleanup] usage: --plan-dir <目录>\n' >&2; exit 3; }; PLAN_DIR="$2"; shift 2 ;;
    --plan-dir=*) PLAN_DIR="${1#*=}"; shift ;;
    -h|--help) printf '[sync-cleanup] usage: check-sync-cleanup.sh --plan-dir <目录>\n'; exit 0 ;;
    *) printf '[sync-cleanup] unknown arg: %s\n' "$1" >&2; exit 3 ;;
  esac
done
[ -n "$PLAN_DIR" ] || { printf '[sync-cleanup] usage: --plan-dir <目录>\n' >&2; exit 3; }

ENFORCE="${SYNC_CLEANUP_ENFORCE:-enforce}"
case "$ENFORCE" in enforce|warn|off) ;; *) ENFORCE="enforce" ;; esac
if [ "$ENFORCE" = "off" ]; then
  printf '[sync-cleanup] SKIP (SYNC_CLEANUP_ENFORCE=off)\n'
  exit 0
fi
if [ ! -d "$PLAN_DIR" ]; then
  printf '[sync-cleanup] SKIP plan-dir-not-found: %s\n' "$PLAN_DIR"
  exit 0
fi
PLAN_DIR="$(cd "$PLAN_DIR" && pwd -P)"
STATE="$PLAN_DIR/plan-state.json"
if [ ! -f "$STATE" ]; then
  printf '[sync-cleanup] PASS（无声明）\n'
  exit 0
fi
if [ ! -r "$STATE" ]; then
  printf '[sync-cleanup] ENV-ERROR: plan-state.json 不可读: %s\n' "$STATE" >&2
  exit 2
fi

# 扫描根=计划所属 git 仓根（fixture/测试用临时 git 仓即可自包含）；非 git 回退上两级。
ROOT=""
if git -C "$PLAN_DIR" rev-parse --show-toplevel >/dev/null 2>&1; then
  ROOT="$(git -C "$PLAN_DIR" rev-parse --show-toplevel 2>/dev/null || printf '')"
fi
[ -n "$ROOT" ] || ROOT="$(cd "$PLAN_DIR/../.." 2>/dev/null && pwd -P || printf '%s' "$PLAN_DIR")"

# 纯 shell 解析 changes: 归一化为单行 → 括号计数截数组 → 按 "},{" 切条目 → awk 抽 object/action。
# 边界: planctl 输出为紧凑 JSON 且字符串内不含方括号/转义引号；越界时 fail-open 输出无声明。
DECLS="$(tr '\n\r\t' '   ' < "$STATE" | awk '
function field(s, k,   pat, v) {
  pat = "\"" k "\"[[:space:]]*:[[:space:]]*\"[^\"]*\""
  if (match(s, pat)) {
    v = substr(s, RSTART, RLENGTH)
    sub(/^[^:]*:[[:space:]]*"/, "", v)
    sub(/"$/, "", v)
    return v
  }
  return ""
}
{
  p = index($0, "\"changes\"")
  if (!p) exit
  rest = substr($0, p)
  b = index(rest, "[")
  if (!b) exit
  rest = substr(rest, b)
  depth = 0; arr = ""; n = length(rest)
  for (i = 1; i <= n; i++) {
    c = substr(rest, i, 1)
    if (c == "[") depth++
    else if (c == "]") { depth--; if (depth == 0) { arr = substr(rest, 1, i); break } }
  }
  if (depth != 0) exit
  gsub(/\}[[:space:]]*,[[:space:]]*\{/, "}\n{", arr)
  cnt = split(arr, rows, "\n")
  for (j = 1; j <= cnt; j++) {
    if (rows[j] !~ /"type"[[:space:]]*:[[:space:]]*"switch"/) continue
    obj = field(rows[j], "object")
    act = field(rows[j], "action")
    if (obj == "") continue
    printf "%s\t%s\n", obj, act
  }
}')"

if [ -z "$DECLS" ]; then
  # [2026-12-12 task-skill-fix-audit] What: 区分「已声明无切换」与「从未登记」两态。
  # Why: 原实现两条路径都输出 PASS（无声明），从未执行 protocol ① 登记的执行者拿到假绿（门空转=假 PASS）。
  #   口径=已声明：plan-state.json 存在 changes 键（含空数组，planctl 登记过）或 progress.md 已写 `[sync-cleanup] SKIP:<理由>`（protocol ⑦）。
  #   两者皆无 = 未登记 → 无声明可判，enforce 档 FAIL；warn 档降级放行但输出 warn-downgraded。
  PROGRESS="$PLAN_DIR/progress.md"
  if grep -q '"changes"[[:space:]]*:' "$STATE" \
     || { [ -f "$PROGRESS" ] && grep -qE '\[sync-cleanup\][[:space:]]+SKIP:[[:space:]]*[^[:space:]]' "$PROGRESS"; }; then
    printf '[sync-cleanup] PASS（无声明）\n'
    exit 0
  fi
  if [ "$ENFORCE" = "warn" ]; then
    printf '[sync-cleanup] FAIL (warn-downgraded, cause=no-declaration)\n'
    printf '[next] 本计划既无 changes 登记也无 SKIP 声明：发生过方案切换 → planctl add changes --type switch 登记；确无切换 → progress 写 `[sync-cleanup] SKIP:<理由>` 后重跑\n'
    exit 0
  fi
  printf '[sync-cleanup] FAIL (cause=no-declaration count=1)\n'
  printf '[sync-cleanup]   - plan-state.json 无 changes 段且 progress 无 `[sync-cleanup] SKIP:<理由>`：门①无声明可判（未登记空转），不得视为无残留\n'
  printf '[next] 发生过方案切换 → planctl add changes --type switch 登记；确无切换 → progress 写 `[sync-cleanup] SKIP:<理由>` 后重跑\n'
  exit 1
fi

# 扫描面清单（排除 tmp/trash/plans/examples/.git/node_modules），assoc 去重。
declare -A seen=()
files=()
add_file() {
  local f="$1" rel
  [ -f "$f" ] || return 0
  rel="${f#$ROOT/}"
  case "/$rel/" in
    */tmp/*|*/trash/*|*/plans/*|*/examples/*|*/.git/*|*/node_modules/*) return 0 ;;
  esac
  [ -n "${seen[$rel]+x}" ] && return 0
  seen[$rel]=1
  files+=("$f")
}
for f in "$ROOT"/skills/*/SKILL.md "$ROOT"/README*.md "$ROOT"/AGENTS.md "$ROOT"/CONTRIBUTING*.md "$ROOT"/CLAUDE.md; do
  add_file "$f"
done
while IFS= read -r -d '' f; do add_file "$f"; done < <(find "$ROOT/skills" -type f \( -path '*/references/*' -o -path '*/templates/*' \) -print0 2>/dev/null || true)
while IFS= read -r -d '' f; do add_file "$f"; done < <(find "$ROOT/docs" -type f -print0 2>/dev/null || true)

fail_count=0
declare -a failures=()
disposed_hits=0
# [2026-12-04 task-posttask-cleanup-20261204 CR 修复] What: 逐命中判读 action 的 resolved:/keep: 段（; 分隔、证据非空、keep 路径须与命中交集）。
# Why: 原子串匹配会把 "unresolved:" 误判为已处置，"resolved:" 空壳与无关 keep 清单同样冒领处置，门被静默放行。
hit_disposed() {
  local action="$1" rel="$2" seg ev kl
  action="${action#"${action%%[![:space:]]*}"}"
  case ";$action;" in
    *";resolved:"*|*";keep:"*) ;;  # 分隔符锚定：仅段首标记算处置，unresolved: 之类子串不算
    *) return 1 ;;
  esac
  while IFS=';' read -r seg || [ -n "$seg" ]; do
    seg="${seg#"${seg%%[![:space:]]*}"}"
    case "$seg" in
      resolved:*)
        ev="${seg#resolved:}"
        ev="${ev#"${ev%%[![:space:]]*}"}"
        ev="${ev%"${ev##*[![:space:]]}"}"
        if [ -n "$ev" ]; then return 0; fi  # 证据剥空格后非空才算已处置
        ;;
      keep:*)
        kl="${seg#keep:}"
        kl="${kl#"${kl%%[![:space:]]*}"}"
        kl="${kl%"${kl##*[![:space:]]}"}"
        [ -n "$kl" ] || continue
        case "$kl" in *"$rel"*) return 0 ;; esac  # keep 清单须与本次命中路径有前缀/子串交集
        ;;
    esac
  done <<< "$action"
  return 1
}
while IFS=$'\t' read -r kw action; do
  [ -n "$kw" ] || continue
  for f in "${files[@]+"${files[@]}"}"; do
    rel="${f#$ROOT/}"
    while IFS= read -r hit || [ -n "$hit" ]; do
      [ -n "$hit" ] || continue
      ln="${hit%%:*}"
      text="${hit#*:}"
      text="${text:0:120}"
      if hit_disposed "$action" "$rel"; then
        disposed_hits=$((disposed_hits + 1))
        printf '[sync-cleanup]   - 已处置登记命中: %s:%s 命中「%s」（action=%s）\n' "$rel" "$ln" "$kw" "${action:0:60}"
      else
        fail_count=$((fail_count + 1))
        if [ "$fail_count" -le 20 ]; then
          failures+=("$rel:$ln 命中已声明旧方案关键词「$kw」，changes 段无处置登记：$text")
        fi
      fi
    done < <(grep -nF -- "$kw" "$f" 2>/dev/null || true)
  done
done <<< "$DECLS"

if [ "$fail_count" -gt 0 ]; then
  if [ "$ENFORCE" = "warn" ]; then
    printf '[sync-cleanup] FAIL (warn-downgraded, count=%s)\n' "$fail_count"
  else
    printf '[sync-cleanup] FAIL (count=%s)\n' "$fail_count"
  fi
  for m in "${failures[@]+"${failures[@]}"}"; do printf '[sync-cleanup]   - %s\n' "$m"; done
  [ "$fail_count" -gt 20 ] && printf '[sync-cleanup]   ... and %s more\n' "$((fail_count - 20))"
  printf '[next] planctl add changes --field action --value "resolved:<证据行>" 或 "keep:<命中路径清单>" 登记处置；重跑 bash <skill>/scripts/check-sync-cleanup.sh --plan-dir <计划目录>（<skill>=本技能目录，仓库 skills/sync-cleanup/，部署位 ~/.zcode/skills/sync-cleanup/）\n'
  [ "$ENFORCE" = "warn" ] && exit 0
  exit 1
fi

printf '[sync-cleanup] PASS'
[ "$disposed_hits" -gt 0 ] && printf '（已处置登记命中=%s）' "$disposed_hits"
printf '\n'
exit 0
