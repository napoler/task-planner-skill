#!/usr/bin/env bash
# selftest-sync-cleanup.sh — check-sync-cleanup.sh 行为级回归（task-posttask-cleanup-20261204）
# What: T1 无声明 PASS / T2 未处置 FAIL / T3 登记后 PASS / T4 warn 降级 / T5 豁免目录 / T6 off+usage / T7 正扫描面。
# Why:  门①护的是「旧方案残留被 Agent 误用」；只做存在性 grep 无法挡住误报/漏报，必须真实夹具跑门。
# 风格: 沿用 selftest-temp-hygiene.sh（mktemp -d + T# 断言 + PASS/FAIL 汇总），纯 shell。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$SCRIPT_DIR/../../sync-cleanup/scripts/check-sync-cleanup.sh"
T="$(mktemp -d /tmp/selftest-sync-cleanup.XXXXXX)" || exit 2
trap 'rm -rf -- "$T"' EXIT
PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); echo "[PASS] $1"; }
bad() { FAIL=$((FAIL + 1)); echo "[FAIL] $1"; [ -n "${OUT:-}" ] && printf '%s\n' "$OUT" | sed 's/^/  | /'; }
run() { OUT="$("$@" 2>&1)"; RC=$?; }

# mk <name> <action-json>：自包含临时 git 仓（扫描根=仓根），plan-dir 与一处真实残留。
mk() {
  local name="$1"
  local action="${2:-}"
  local b="$T/$name"
  mkdir -p "$b/repo/plans/p1" "$b/repo/docs"
  git init -q "$b/repo"
  printf '{"schema_version":1,"task_id":"T","changes":[{"id":"CHG-1","object":"旧方案X","type":"switch","basis":"new-plan","quote":"切换","action":"%s"}]}\n' "$action" > "$b/repo/plans/p1/plan-state.json"
  printf '旧方案X 仍在此\n' > "$b/repo/docs/guide.md"
  printf '%s' "$b"
}
run_gate() { run env -u SYNC_CLEANUP_ENFORCE bash "$CHECK" --plan-dir "$1/plans/p1"; }

# T1：无 changes 声明 → PASS（无声明），即使存在关键词残留也不误报。
{
  B="$(mk t1)"
  printf '{"schema_version":1,"task_id":"T","changes":[]}\n' > "$B/repo/plans/p1/plan-state.json"
  run_gate "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -qF 'PASS（无声明）'; then
    ok "T1 无声明 → PASS（无声明）不误报"
  else
    bad "T1 无声明应 PASS (rc=$RC)"
  fi
}

# T2：有声明、action 未登记 → FAIL 且列命中文件:行。
{
  B="$(mk t2)"
  run_gate "$B/repo"
  if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -qF '[sync-cleanup] FAIL' \
     && printf '%s\n' "$OUT" | grep -qF 'docs/guide.md:1'; then
    ok "T2 未处置残留 → FAIL 并列 docs/guide.md:1"
  else
    bad "T2 未处置应 FAIL (rc=$RC)"
  fi
}

# T3：action=resolved / keep 登记后 → PASS 且列「已处置登记命中」。
{
  B="$(mk t3)"
  printf '{"schema_version":1,"task_id":"T","changes":[{"id":"CHG-1","object":"旧方案X","type":"switch","basis":"new-plan","quote":"切换","action":"resolved:[sync-cleanup] 已处置"}]}\n' > "$B/repo/plans/p1/plan-state.json"
  run_gate "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -qF '已处置登记命中'; then
    printf '{"schema_version":1,"task_id":"T","changes":[{"id":"CHG-1","object":"旧方案X","type":"switch","basis":"new-plan","quote":"切换","action":"keep:docs/guide.md:1"}]}\n' > "$B/repo/plans/p1/plan-state.json"
    run_gate "$B/repo"
    if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -qF '已处置登记命中'; then
      ok "T3 resolved/keep 登记 → PASS 且列出处置命中"
    else
      bad "T3 keep 登记后应 PASS (rc=$RC)"
    fi
  else
    bad "T3 resolved 登记后应 PASS (rc=$RC)"
  fi
}

# T4：warn 档 FAIL 降级 exit 0（照跑不阻断）。
{
  B="$(mk t4)"
  run env SYNC_CLEANUP_ENFORCE=warn bash "$CHECK" --plan-dir "$B/repo/plans/p1"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -qF 'warn-downgraded'; then
    ok "T4 warn 档 FAIL 降级 exit 0"
  else
    bad "T4 warn 档应 rc=0 (rc=$RC)"
  fi
}

# T5：豁免目录 tmp/trash/plans/examples/.git/node_modules 命中不进扫描面。
{
  B="$(mk t5)"
  printf '{"schema_version":1,"task_id":"T","changes":[]}\n' > "$B/repo/plans/p1/plan-state.json"
  rm -f "$B/repo/docs/guide.md"
  for d in tmp trash plans examples node_modules .git; do
    mkdir -p "$B/repo/$d"
    printf '旧方案X 豁免\n' > "$B/repo/$d/fixture.md"
  done
  printf '{"schema_version":1,"task_id":"T","changes":[{"id":"CHG-1","object":"旧方案X","type":"switch","action":""}]}\n' > "$B/repo/plans/p1/plan-state.json"
  run_gate "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -qF '[sync-cleanup] PASS'; then
    ok "T5 豁免目录命中不误报"
  else
    bad "T5 豁免目录应 PASS (rc=$RC)"
  fi
}

# T6：off 显式 SKIP；缺少 --plan-dir 用法错误 rc=3。
{
  B="$(mk t6)"
  run env SYNC_CLEANUP_ENFORCE=off bash "$CHECK" --plan-dir "$B/repo/plans/p1"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -qF 'SKIP (SYNC_CLEANUP_ENFORCE=off)'; then
    run bash "$CHECK"
    if [ "$RC" -eq 3 ]; then ok "T6 off=SKIP；缺参数 rc=3"; else bad "T6 缺参数应 rc=3 (rc=$RC)"; fi
  else
    bad "T6 off 应 SKIP (rc=$RC)"
  fi
}

# T7：skills/*/references 正扫描面命中仍检出（防豁免过宽）。
{
  B="$(mk t7)"
  printf '{"schema_version":1,"task_id":"T","changes":[]}\n' > "$B/repo/plans/p1/plan-state.json"
  mkdir -p "$B/repo/skills/demo/references"
  printf '旧方案X 仍在 references\n' > "$B/repo/skills/demo/references/old.md"
  printf '{"schema_version":1,"task_id":"T","changes":[{"id":"CHG-1","object":"旧方案X","type":"switch","action":""}]}\n' > "$B/repo/plans/p1/plan-state.json"
  run_gate "$B/repo"
  if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -qF 'skills/demo/references/old.md:1'; then
    ok "T7 references 正扫描面命中 → FAIL"
  else
    bad "T7 references 命中应 FAIL (rc=$RC)"
  fi
}

printf 'Total: %s PASS=%s FAIL=%s\n' "$((PASS + FAIL))" "$PASS" "$FAIL"
printf 'selftest-sync-cleanup: %s pass / %s fail\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
exit 0
