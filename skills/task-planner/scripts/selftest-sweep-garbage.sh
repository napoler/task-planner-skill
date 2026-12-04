#!/usr/bin/env bash
# selftest-sweep-garbage.sh — sweep-garbage.sh 行为级回归（task-posttask-cleanup-20261204）
# What: T1 dry-run 不动文件+合法报告 / T2 受管判废 mv trash 且内容保留 / T3 tmp 超龄 rm 非超龄保留
#       / T4 会话 sidecar 残留与活跃 sid 判别 / T5 wt 分支仅 hint 不入 items / T6 summary 与 items 一致
#       / T7 tmp/worktrees/** 扫描 prune 不入 items（dogfooding 判例 task-posttask-cleanup-20261204）
#       / T8 .active_plan_side basename 活跃 sid 受保护、死 sid 移 trash（dogfooding 判例②）
#       / T9 连字符 UUID sid 与无连字符 sidecar basename 归一化匹配（dogfooding 判例③ ERR-SIDNORM，共 9 件）。
# Why:  门②一旦误删受管文件或把提示当判废即造成不可逆损害；必须用真实夹具锁死处置边界。
# 风格: 沿用 selftest-temp-hygiene.sh（mktemp -d + T# 断言 + PASS/FAIL 汇总），纯 shell。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$SCRIPT_DIR/../../sync-cleanup/scripts/sweep-garbage.sh"
T="$(mktemp -d /tmp/selftest-sweep-garbage.XXXXXX)" || exit 2
trap 'rm -rf -- "$T"' EXIT
PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); echo "[PASS] $1"; }
bad() { FAIL=$((FAIL + 1)); echo "[FAIL] $1"; [ -n "${OUT:-}" ] && printf '%s\n' "$OUT" | sed 's/^/  | /'; }
run() { OUT="$("$@" 2>&1)"; RC=$?; }

# 纯 shell JSON 合法性：花括号配平 + 必备键在位（报告由本门固定结构写出，不用 python）。
json_ok() {
  local f="$1"
  awk '{d+=gsub(/\{/,"{"); d-=gsub(/\}/,"}"); if(d<0) bad=1} END{exit (d==0 && !bad)?0:1}' "$f" 2>/dev/null || return 1
  grep -qF '"summary"' "$f" && grep -qF '"items"' "$f" && grep -qF '"disposition"' "$f"
}
mk() {
  local name="$1"
  local b="$T/$name"
  mkdir -p "$b/repo/plans/p1"
  git init -q "$b/repo"
  git -C "$b/repo" config user.name selftest
  git -C "$b/repo" config user.email selftest@localhost
  printf '/tmp/\n' > "$b/repo/.gitignore"
  git -C "$b/repo" add -A
  git -C "$b/repo" commit --allow-empty -qm init
  printf '{"schema_version":1,"task_id":"T","changes":[]}\n' > "$b/repo/plans/p1/plan-state.json"
  printf '%s' "$b"
}
run_sweep() { run env -u SYNC_CLEANUP_ENFORCE bash "$CHECK" --plan-dir "$1/plans/p1" ${2:-}; }

# T1：dry-run 不改文件、产出合法 JSON 报告（含 mode=dry-run）。
{
  B="$(mk t1)"
  mkdir -p "$B/repo/tmp"
  printf 'old artifact\n' > "$B/repo/tmp/old.tmp"
  touch -d '10 days ago' "$B/repo/tmp/old.tmp"
  run_sweep "$B/repo"
  R="$B/repo/plans/p1/sweep-report.json"
  if [ "$RC" -eq 0 ] && json_ok "$R" && grep -qF '"mode": "dry-run"' "$R" \
     && [ -f "$B/repo/tmp/old.tmp" ] && grep -qF 'tmp_task_artifact' "$R"; then
    ok "T1 dry-run 不动文件且产出合法 JSON"
  else
    bad "T1 dry-run 应 rc=0 且报告合法 (rc=$RC)"
  fi
}

# T2：受管临时后缀判废 → mv trash/ 且内容保留（不物理删、不动 git）。
{
  B="$(mk t2)"
  printf 'managed temp payload\n' > "$B/repo/a.tmp"
  git -C "$B/repo" add -f a.tmp >/dev/null 2>&1
  run_sweep "$B/repo" "--execute"
  R="$B/repo/plans/p1/sweep-report.json"
  if [ "$RC" -eq 0 ] && [ ! -e "$B/repo/a.tmp" ] && [ -f "$B/repo/trash/a.tmp" ] \
     && grep -qF 'managed temp payload' "$B/repo/trash/a.tmp" \
     && grep -qF '"executed": true' "$R" && grep -qF '"moved_to_trash"' "$R"; then
    ok "T2 受管判废 mv trash/ 且内容保留"
  else
    bad "T2 受管判废应 mv trash/ (rc=$RC)"
  fi
}

# T3：tmp 超龄 rm；非超龄保留。
{
  B="$(mk t3)"
  mkdir -p "$B/repo/tmp"
  printf 'old\n' > "$B/repo/tmp/old.tmp"; touch -d '10 days ago' "$B/repo/tmp/old.tmp"
  printf 'fresh\n' > "$B/repo/tmp/fresh.tmp"
  run_sweep "$B/repo" "--execute"
  if [ "$RC" -eq 0 ] && [ ! -e "$B/repo/tmp/old.tmp" ] && [ -f "$B/repo/tmp/fresh.tmp" ] \
     && grep -qF '"removed"' "$B/repo/plans/p1/sweep-report.json"; then
    ok "T3 tmp 超龄 rm、非超龄保留"
  else
    bad "T3 tmp 超龄应 rm (rc=$RC)"
  fi
}

# T4：会话状态残留（非活跃 sid 检出，活跃 sid 不列入 items）。
{
  B="$(mk t4)"
  mkdir -p "$B/repo/plans/.content-drift" "$B/repo/plans/.plan_required_side"
  printf 'stale\n' > "$B/repo/plans/.content-drift/sessSTALE.state"
  printf 'live\n' > "$B/repo/plans/.content-drift/sessLIVE.state"
  # 2026-12-04 task-posttask-cleanup-20261204：活跃判定改为 marker basename=sid，夹具同步（旧内容编码不再生效）。
  : > "$B/repo/plans/.plan_required_side/sessLIVE.plan_required"
  run_sweep "$B/repo"
  R="$B/repo/plans/p1/sweep-report.json"
  if [ "$RC" -eq 0 ] && grep -qF 'session_state_residue' "$R" \
     && grep -qF 'sessSTALE.state' "$R" && ! grep -qF 'sessLIVE.state' "$R"; then
    ok "T4 非活跃 sid 检出、活跃 sid 不列入"
  else
    bad "T4 会话 sidecar 判别失败 (rc=$RC)"
  fi
}

# T5：wt/* 分支只进 hints，不进 items。
{
  B="$(mk t5)"
  git -C "$B/repo" branch wt/leftover-demo >/dev/null 2>&1
  run_sweep "$B/repo"
  R="$B/repo/plans/p1/sweep-report.json"
  if [ "$RC" -eq 0 ] && grep -qF 'worktree_residue' "$R" && grep -qF 'wt/leftover-demo' "$R" \
     && ! awk '/"items"/,/"hints"/' "$R" | grep -qF 'wt/leftover-demo'; then
    ok "T5 wt/* 遗留仅提示不入 items"
  else
    bad "T5 wt 分支应仅 hint (rc=$RC)"
  fi
}

# T6：summary.garbage_total / hint_only 与 items / hints 计数一致。
{
  B="$(mk t6)"
  mkdir -p "$B/repo/tmp" "$B/repo/plans/.content-drift"
  printf 'old\n' > "$B/repo/tmp/old.tmp"; touch -d '10 days ago' "$B/repo/tmp/old.tmp"
  printf 'stale\n' > "$B/repo/plans/.content-drift/sessSTALE.state"
  git -C "$B/repo" branch wt/leftover-demo >/dev/null 2>&1
  run_sweep "$B/repo"
  R="$B/repo/plans/p1/sweep-report.json"
  total="$(grep -o '"garbage_total": [0-9]*' "$R" | awk '{print $2}')"
  hints="$(grep -o '"hint_only": [0-9]*' "$R" | awk '{print $2}')"
  paths="$(grep -c '"path":' "$R" || true)"
  htypes="$(grep -c '"type":' "$R" || true)"
  if [ "$RC" -eq 0 ] && [ "${total:-x}" = "${paths:-y}" ] && [ "${hints:-x}" = "${htypes:-y}" ]; then
    ok "T6 summary 与 items/hints 计数一致 (items=$total, hints=$hints)"
  else
    OUT="total=$total paths=$paths hints=$hints htypes=$htypes"
    bad "T6 summary 计数应一致 (rc=$RC)"
  fi
}

# T7：① tmp 扫描 prune 排除 tmp/worktrees/**；dry-run 两文件均保留（dogfooding 判例）。
# 2026-12-04 task-posttask-cleanup-20261204：防止 --execute 误删在途任务工作树（Rule 123/§十一）。
{
  B="$(mk t7)"
  # What: 夹具补 wt/fixture 分支；Why: 无 wt 分支时 sweep 既有 HINTS 构造式会 set -e 提前退出（与本 prune 判例无关，本轮零改动）。
  git -C "$B/repo" branch wt/fixture >/dev/null 2>&1
  mkdir -p "$B/repo/tmp/worktrees/wt-fixture"
  printf 'in-flight worktree payload\n' > "$B/repo/tmp/worktrees/wt-fixture/file.old"
  printf 'garbage payload\n' > "$B/repo/tmp/normal.old"
  touch -d '10 days ago' "$B/repo/tmp/worktrees/wt-fixture/file.old" "$B/repo/tmp/normal.old"
  run_sweep "$B/repo"
  R="$B/repo/plans/p1/sweep-report.json"
  items="$(awk '/"items"/,/"hints"/' "$R" 2>/dev/null || true)"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$items" | grep -qF 'tmp/normal.old' \
     && ! printf '%s\n' "$items" | grep -qF 'tmp/worktrees/wt-fixture' \
     && [ -f "$B/repo/tmp/worktrees/wt-fixture/file.old" ] && [ -f "$B/repo/tmp/normal.old" ]; then
    ok "T7 tmp/worktrees/** 不入 items，dry-run 两文件均保留"
  else
    OUT="$items"
    bad "T7 worktree 内产物应 prune 且 dry-run 不动文件 (rc=$RC)"
  fi
}

# T8：.active_plan_side/<sid>.active_plan 的 basename 即活跃 sid；死 sid 判废移 trash，活跃 sid 原地保留。
# 2026-12-04 task-posttask-cleanup-20261204（dogfooding 判例②）：旧逻辑 [ -f ] 跳过目录 + grep 空文件内容，
# 并行活跃会话状态被误列为死残留并在 --execute 时误移，故用真实空指针夹具锁死活跃保护与处置边界。
{
  B="$(mk t8)"
  mkdir -p "$B/repo/plans/.content-drift" "$B/repo/plans/.active_plan_side"
  printf 'dead\n' > "$B/repo/plans/.content-drift/sessDEAD1.state"
  printf 'live\n' > "$B/repo/plans/.content-drift/sessLIVE1.state"
  touch -d '10 days ago' "$B/repo/plans/.content-drift/sessDEAD1.state"
  : > "$B/repo/plans/.active_plan_side/sessLIVE1.active_plan"
  run_sweep "$B/repo"
  R="$B/repo/plans/p1/sweep-report.json"
  items="$(awk '/"items"/,/"hints"/' "$R" 2>/dev/null || true)"
  dry_rc="$RC"
  run_sweep "$B/repo" "--execute"
  if [ "$dry_rc" -eq 0 ] && [ "$RC" -eq 0 ] \
     && printf '%s\n' "$items" | grep -qF 'sessDEAD1.state' \
     && ! printf '%s\n' "$items" | grep -qF 'sessLIVE1.state' \
     && [ -f "$B/repo/trash/sessDEAD1.state" ] \
     && [ ! -e "$B/repo/plans/.content-drift/sessDEAD1.state" ] \
     && [ -f "$B/repo/plans/.content-drift/sessLIVE1.state" ] \
     && [ ! -e "$B/repo/trash/sessLIVE1.state" ]; then
    ok "T8 活跃 sid 受保护、死 sid 移 trash（dry-run+execute）"
  else
    OUT="$items"
    bad "T8 basename 活跃判定应保护 sessLIVE1 并移 sessDEAD1 (rc=$dry_rc/$RC)"
  fi
}

# T9：.state 文件名带连字符 UUID、sidecar basename 无连字符 → sid 归一化后活跃 sid 不误判、死 sid 入 items（dogfooding 判例③）。
# 2026-12-04 task-posttask-cleanup-20261204：旧逻辑按原样 sid 比对，不归一化则活跃会话被误列死残留（ERR-SIDNORM 实损 2 文件后恢复）。
{
  B="$(mk t9)"
  mkdir -p "$B/repo/plans/.content-drift" "$B/repo/plans/.active_plan_side"
  # What: 两侧 sid 均保留 sess 前缀，唯一差异=连字符（.state 的 strip 逻辑只去 plan-sess_ 前缀，不去 sess）。
  # Why:  若 sidecar 不带 sess，差异升级为前缀不一致，测不到判例③的连字符归一化本身。
  printf 'live\n' > "$B/repo/plans/.content-drift/sessaaaabbbb-cccc-dddd-eeee-ffff00001111.state"
  printf 'dead\n' > "$B/repo/plans/.content-drift/sessdead-beef-0000-0000-0000-000000000000.state"
  : > "$B/repo/plans/.active_plan_side/sessaaaabbbbccccddddeeeeffff00001111.active_plan"
  run_sweep "$B/repo"
  R="$B/repo/plans/p1/sweep-report.json"
  items="$(awk '/"items"/,/"hints"/' "$R" 2>/dev/null || true)"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$items" | grep -qF 'sessdead-beef-0000-0000-0000-000000000000.state' \
     && ! printf '%s\n' "$items" | grep -qF 'sessaaaabbbb-cccc-dddd-eeee-ffff00001111.state'; then
    ok "T9 连字符 sid 归一化后活跃受保护、死 sid 入 items（dry-run）"
  else
    OUT="$items"
    bad "T9 归一化应保护 sessaaaabbbb-... 并列出 sessdead-beef-... (rc=$RC)"
  fi
}

printf 'Total: %s PASS=%s FAIL=%s\n' "$((PASS + FAIL))" "$PASS" "$FAIL"
printf 'selftest-sweep-garbage: %s pass / %s fail\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
exit 0
