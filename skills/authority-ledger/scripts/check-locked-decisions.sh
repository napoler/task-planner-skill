#!/usr/bin/env bash
# check-locked-decisions.sh — Rule 122 既定项不可篡改链的薄壳入口
# [2026-12-01 task-canon-lock-option-legality-20261201]
# WHAT: 把 planctl locked-check 包装成门脚本形态，供 check-complete / 人工 / 外部门直接调用。
# WHY: 规则要求默认拒绝；薄壳只做参数归一，判定逻辑唯一权威源在 planctl.py（避免双实现漂移）。
# Usage:
#   bash check-locked-decisions.sh <plan_dir> [--phase P<n>] [--final] [--root <worktree>]
# Exit: 0=PASS/SKIP(无台账)  1=FAIL(篡改/锚点缺失/stamp 失配)  2=输入或环境错误
set -euo pipefail

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PLAN_DIR="${1:-}"
if [ -z "$PLAN_DIR" ] || [ "${PLAN_DIR#--}" != "$PLAN_DIR" ]; then
    echo "usage: $0 <plan_dir> [--phase P<n>] [--final] [--root <worktree>]" >&2
    exit 2
fi
shift

exec python3 "$CORE_SCRIPTS/planctl.py" locked-check --plan-dir "$PLAN_DIR" "$@"
