#!/usr/bin/env bash
# plan-commit.sh — Phase 翻转前的真实 git 提交入口（task-planner git-commit gate 配套）
#
# [2026-12-01 task-git-version-control] What: 先 render 刷新 MD 派生视图，再调用 git-baseline.sh commit
#   生成真实 git commit + tag，使 git log 可见、可回滚。
# Why: 用户反馈“Git 版本控制失效：改完不提交、git log 看不到、无法回滚”；原 git-baseline 只有影子提交
#   (commit-tree/update-ref)，无法满足真实提交与恢复诉求。本脚本作为 phase-done gate 的标准修复动作。
#
# Usage:
#   plan-commit.sh <plan-dir> --label <id> [--path <p>]... [--repo <path>]
#
# Exit: 透传 git-baseline.sh commit 的退出码；render 失败仅警告不阻断。

set -euo pipefail

usage() {
  printf '%s\n' \
    'usage: plan-commit.sh <plan-dir> --label <id> [--path <p>]... [--repo <path>]' >&2
  exit 1
}

[ $# -ge 1 ] || usage
case "${1:-}" in -h|--help) usage ;; esac

plan_dir="$1"
shift

[ -d "$plan_dir" ] || { printf '[plan-commit] ERROR: plan-dir not a directory: %s\n' "$plan_dir" >&2; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

# 先 render 刷新派生视图；失败不阻断提交门修复路径
if ! python3 "$SCRIPT_DIR/planctl.py" render --plan-dir "$plan_dir" >/dev/null 2>&1; then
  printf '[plan-commit] WARN: planctl render failed, continuing to commit\n' >&2
fi

exec bash "$SCRIPT_DIR/git-baseline.sh" commit "$plan_dir" "$@"
