#!/usr/bin/env bash
# check-doc-sync.sh — Detect task_plan.md staleness and force-sync if needed
#
# Usage:
#   check-doc-sync.sh [task_plan_path] [max_age_minutes]
#
# Exit codes:
#   0 = plan is fresh (mtime within threshold)
#   1 = plan is STALE — caller MUST planctl add --section actions + render to append progress entry (derived view)
#   2 = no task_plan.md found — skip (no active planning session)
#
# Falls back to config.json#plan_update_interval_minutes if max_age_minutes not given.
# [2026-10-08 task-v149 D13] 注释原引用 sync_interval_calls（不存在）；实际代码用 plan_update_interval_minutes。
# git log -S '"sync_interval_calls"' 全历史零命中（该独立键从未存在）；2337ce0 为目录搬迁 refactor 非键改名；本脚本实际读取键=plan_update_interval_minutes（与代码一致）。
# 但本脚本实际引用的是 plan_update_interval_minutes（时间间隔阈值），与 todo_sync 调用次数阈值语义不同。
# 修正注释使其与实际代码一致。

set -euo pipefail

PLAN_FILE="${1:-task_plan.md}"
MAX_AGE_MINUTES="${2:-}"

# Resolve absolute path
if [[ ! "$PLAN_FILE" = /* ]]; then
    PLAN_FILE="$(pwd)/$PLAN_FILE"
fi

if [[ ! -f "$PLAN_FILE" ]]; then
    echo "[doc-sync] SKIP: no task_plan.md at $PLAN_FILE"
    exit 2
fi

# ─── 读阈值：优先 CLI 参数，否则 config.json#plan_update_interval_minutes ────
# [2026-08-29] canonical：canonical source ($HOME/dev/task-planner) 优先；再尝试
# OPENCODE_SKILL_ROOT / zcode / claude stub 副本；均缺失时兜底 10 分钟。
CONFIG_FILE=""
for _c in "${TASK_PLANNER_ROOT:-$HOME/dev/task-planner}/config.json" \
          "${OPENCODE_SKILL_ROOT:-}/config.json" \
          "$HOME/.zcode/skills/task-planner/config.json" \
          "$HOME/.claude/skills/task-planner/config.json"; do
    if [ -n "$_c" ] && [ -f "$_c" ]; then CONFIG_FILE="$_c"; break; fi
done
CFG_MIN=""
if [ -n "$CONFIG_FILE" ]; then
    CFG_MIN="$(jq -r '.properties.plan_update_interval_minutes.default // 10' "$CONFIG_FILE" 2>/dev/null || true)"
fi
case "$CFG_MIN" in ''|*[!0-9]*) CFG_MIN=10 ;; esac
MAX_AGE_MINUTES="${MAX_AGE_MINUTES:-$CFG_MIN}"

# Calculate threshold in seconds
THRESHOLD_SEC=$(( MAX_AGE_MINUTES * 60 ))

# ─── [2026-11-30 task-avail-claim-gate] 可用性断言执行期提醒（warn 档，不改本脚本退出码）───
# What: 计划目录内出现「不可用/被阻塞」断言但无探测证据时，就地打印缺口行。
# Why:  事故发生在执行期报告里而非终验——若只在终验拦，方向早已按错误结论跑偏。
#       此处置 warn：只提示，不拦写、不改本脚本 rc（终验 fail-closed 在 check-complete.sh）。
_acg="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-availability-claims.sh"
if [ -f "$_acg" ]; then
    _acg_out="$(bash "$_acg" "$(dirname "$PLAN_FILE")" --warn 2>&1 || true)"
    printf '%s\n' "$_acg_out" | grep -E 'FAIL |WARN ' || true
fi

# Get file mtime in epoch seconds
FILE_MTIME=$(stat -c %Y "$PLAN_FILE" 2>/dev/null || stat -f %m "$PLAN_FILE" 2>/dev/null || echo "0")
NOW=$(date +%s)
AGE_SEC=$(( NOW - FILE_MTIME ))

if [[ "$AGE_SEC" -gt "$THRESHOLD_SEC" ]]; then
    AGE_MIN=$(( AGE_SEC / 60 ))
    echo "[doc-sync] STALE: last update ${AGE_MIN}min ago (threshold: ${MAX_AGE_MINUTES}min)"
    echo "[doc-sync] ACTION: Edit $PLAN_FILE to append progress entry"
    echo "[doc-sync] MTIME: $(date -d "@$FILE_MTIME" '+%Y-%m-%d %H:%M' 2>/dev/null || python3 -c "from datetime import datetime; print(datetime.fromtimestamp($FILE_MTIME).strftime('%Y-%m-%d %H:%M'))")"
    exit 1
else
    AGE_MIN=$(( AGE_SEC / 60 ))
    echo "[doc-sync] FRESH: last update ${AGE_MIN}min ago"
    exit 0
fi
