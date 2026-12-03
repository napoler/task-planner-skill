#!/usr/bin/env bash
# [2026-12-03 task-gate-systemic-fix S13] selftest-hook-latency.sh
# What: 对 PreToolUse(Write/Edit/Bash 非写入/Agent)、PostToolUse(无 plans/)、SessionStart(有/无计划)、
#       UserPromptSubmit(有/无计划) 各跑 20 次，bash EPOCHREALTIME 计时，算 p50/p95/max(最近秩)并断言。
# Why: 守护 S9-S12 减重成果，防 hook 再胖回去后超时即放行（缺陷5）；本测试只测延迟，不替代行为回归。
# 边界: 夹具全在 /tmp 独立目录，绝不污染仓库/真实计划；env 整体缩放阈值；rc 0=全过 / 1=超限 / 2=环境错。
set -euo pipefail

P95_LIMIT="${HOOK_LATENCY_P95_MS:-300}"
MAX_LIMIT="${HOOK_LATENCY_MAX_MS:-1000}"
REPS=20
SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/hook-latency.XXXXXX")"
cleanup() {
  # 仅删本脚本刚建的 mktemp 目录；路径形状硬校验，绝不触碰其他路径。
  case "$FIX" in "${TMPDIR:-/tmp}"/hook-latency.*) rm -rf -- "$FIX" ;; esac
}
trap cleanup EXIT
case "$P95_LIMIT$MAX_LIMIT" in *[!0-9]*|'')
  printf '[latency] ERROR: 阈值须为非负整数\n' >&2; exit 2 ;;
esac
(( P95_LIMIT > 0 && MAX_LIMIT > 0 )) || {
  printf '[latency] ERROR: 阈值须为正整数\n' >&2; exit 2; }

SID='latencyfixturesid00000000000000000001'
PLAN_ID='task-latency-fixture'
p50=0 p95=0 max=0 fails=0 total=0

mk_plan_dir() {
  # 造出 resolver/inflight 可命中的在途计划，令 SessionStart/UPS 走真实重路径而非空目录快路径。
  local d="$FIX/$1"
  mkdir -p "$d/plans/$PLAN_ID" "$d/plans/.active_plan_side"
  printf 'Status: in_progress\n' > "$d/plans/$PLAN_ID/task_plan.md"
  printf '%s\n' "$PLAN_ID" > "$d/plans/.active_plan_side/${SID}.active_plan"
  printf '{"schema_version":1,"task_id":"latency-fixture","plan_tier":"standard","execution_lane":"L1","created_at":"","updated_at":"","requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[]}\n' > "$d/plans/$PLAN_ID/plan-state.json"
}
mk_input() {
  # What: 为每组夹具写独立 stdin JSON；Why: 避免组间状态串味影响延迟分布。
  local out="$1" dir="$2" tool="$3" input="$4"
  printf '{"session_id":"%s","cwd":"%s","tool_name":"%s","tool_input":%s,"prompt":"latency probe"}\n' \
    "$SID" "$dir" "$tool" "$input" > "$out"
}
bench() {
  # hook 自身退出码不参与判定（fail-open 是既有契约），此处只测墙钟延迟。
  local hook="$1" dir="$2" input="$3" i t0 t1
  local -a samples=() sorted=()
  for ((i = 0; i < REPS; i++)); do
    t0="${EPOCHREALTIME/./}"
    ( cd "$dir" && "$hook" < "$input" > /dev/null 2>&1 ) || true
    t1="${EPOCHREALTIME/./}"
    samples+=($(( (t1 - t0) / 1000 )))
  done
  mapfile -t sorted < <(printf '%s\n' "${samples[@]}" | sort -n)
  p50="${sorted[$(( (50 * REPS + 99) / 100 - 1 ))]}"
  p95="${sorted[$(( (95 * REPS + 99) / 100 - 1 ))]}"
  max="${sorted[$((REPS - 1))]}"
  printf '%s %s %s\n' "$p50" "$p95" "$max"
}
run_case() {
  # What: 输出单组实测值并累计超限数；Why: 超限时须留下具体数值供定位，不静默吞错。
  local label="$1" hook="$2" dir="$3" input="$4" plim="$5" mlim="$6" checks
  read -r p50 p95 max < <(bench "$hook" "$dir" "$input")
  checks="p95<=$plim"
  (( mlim > 0 )) && checks+=",max<=$mlim"
  if (( p95 > plim )) || (( mlim > 0 && max > mlim )); then
    fails=$((fails + 1)); checks+=" FAIL"
  else
    checks+=" PASS"
  fi
  printf '[latency] %-10s %-24s p50=%4dms p95=%4dms max=%4dms  %s\n' \
    "$label" "${dir##*/}" "$p50" "$p95" "$max" "$checks"
}

for c in pre-write pre-edit pre-bash-read pre-agent post-nop ss-empty ups-empty; do mkdir -p "$FIX/$c"; done
mk_plan_dir ss-planned
mk_plan_dir ups-planned
mk_input "$FIX/pre-write.json" "$FIX/pre-write" Write "{\"file_path\":\"$FIX/pre-write/src/out.txt\",\"content\":\"x\"}"
mk_input "$FIX/pre-edit.json" "$FIX/pre-edit" Edit "{\"file_path\":\"$FIX/pre-edit/src/out.txt\",\"old_string\":\"a\",\"new_string\":\"b\"}"
mk_input "$FIX/pre-bash-read.json" "$FIX/pre-bash-read" Bash '{"command":"echo latency-probe"}'
mk_input "$FIX/pre-agent.json" "$FIX/pre-agent" Agent '{"subagent_type":"general-purpose","prompt":"latency probe"}'
mk_input "$FIX/post-nop.json" "$FIX/post-nop" Bash '{"command":"echo latency-probe"}'
mk_input "$FIX/ss-planned.json" "$FIX/ss-planned" SessionStart '{}'
mk_input "$FIX/ss-empty.json" "$FIX/ss-empty" SessionStart '{}'
mk_input "$FIX/ups-planned.json" "$FIX/ups-planned" UserPromptSubmit '{}'
mk_input "$FIX/ups-empty.json" "$FIX/ups-empty" UserPromptSubmit '{}'

while IFS='|' read -r label hook dir input plim mlim; do
  total=$((total + 1))
  run_case "$label" "$hook" "$dir" "$input" "$plim" "$mlim"
done <<EOF
PreToolUse/Write|$SCRIPTS/zcode-pretooluse.sh|$FIX/pre-write|$FIX/pre-write.json|$P95_LIMIT|$MAX_LIMIT
PreToolUse/Edit|$SCRIPTS/zcode-pretooluse.sh|$FIX/pre-edit|$FIX/pre-edit.json|$P95_LIMIT|$MAX_LIMIT
PreToolUse/BashRead|$SCRIPTS/zcode-pretooluse.sh|$FIX/pre-bash-read|$FIX/pre-bash-read.json|$P95_LIMIT|$MAX_LIMIT
PreToolUse/Agent|$SCRIPTS/zcode-pretooluse.sh|$FIX/pre-agent|$FIX/pre-agent.json|$P95_LIMIT|$MAX_LIMIT
PostToolUse/nop|$SCRIPTS/zcode-posttooluse.sh|$FIX/post-nop|$FIX/post-nop.json|$P95_LIMIT|0
SessionStart/plan|$SCRIPTS/zcode-sessionstart.sh|$FIX/ss-planned|$FIX/ss-planned.json|$MAX_LIMIT|0
SessionStart/none|$SCRIPTS/zcode-sessionstart.sh|$FIX/ss-empty|$FIX/ss-empty.json|$MAX_LIMIT|0
UserPrompt/plan|$SCRIPTS/zcode-userpromptsubmit.sh|$FIX/ups-planned|$FIX/ups-planned.json|$P95_LIMIT|0
UserPrompt/none|$SCRIPTS/zcode-userpromptsubmit.sh|$FIX/ups-empty|$FIX/ups-empty.json|$P95_LIMIT|0
EOF

if (( fails > 0 )); then
  printf '[latency] FAIL: %d/%d 组合超限（详见上方实测值；p95基准=%dms max基准=%dms reps=%d）\n' \
    "$fails" "$total" "$P95_LIMIT" "$MAX_LIMIT" "$REPS"
  exit 1
fi
printf '[latency] PASS: %d/%d 组合在阈值内（p95基准=%dms max基准=%dms reps=%d）\n' \
  "$total" "$total" "$P95_LIMIT" "$MAX_LIMIT" "$REPS"
printf '[latency] Total: PASS=%d FAIL=%d\n' "$total" 0
