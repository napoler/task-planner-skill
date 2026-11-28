#!/usr/bin/env bash
# lib/backup.sh — Backup existing task-planner install (canonical + stubs)
#
# Usage:
#   backup_existing_install
#
# Side effects:
#   - Creates ${TASK_PLANNER_BACKUP_ROOT:-~/.task-planner-backups/task-planner}/<tool>-stub-<timestamp>/ with:
#     - Full snapshot of the tool stub (excluding .backup/ and .git/)
#   - Logs to stdout
#
# Idempotent: skips already-backed-up stubs (existing <backup root>/<tool>-stub-<ts>/ dirs).
# Returns 0 on success/skip; returns 1 if tar backup fails.
#
# [2026-11-29 task-skill-compliance-fix-20261129 PKG-01] What: 备份根由技能树内
#   $TASK_PLANNER_ROOT/.backup 迁至 ~/.task-planner-backups/task-planner（可用
#   TASK_PLANNER_BACKUP_ROOT 覆盖）。Why: 树内备份会被 install-stub rsync 复制进四个部署位
#   （audit AUD-A-1/C-5 实测五槽各 138MB），且旧版规则副本污染审计 grep。改法对齐
#   lib/install-companion.sh:75 的既有先例（备份根移出技能扫描路径）。

set -u
set -o pipefail

# Stub for callers; populated by source
: "${TASK_PLANNER_ROOT:?TASK_PLANNER_ROOT must be set}"

BACKUP_TIMESTAMP="${BACKUP_TIMESTAMP:-$(date +%Y%m%d-%H%M%S)}"
# 备份根：默认 ~/.task-planner-backups/task-planner（技能树外）；env 可覆盖以兼容旧调用。
BACKUP_ROOT="${TASK_PLANNER_BACKUP_ROOT:-${HOME:-/tmp}/.task-planner-backups/task-planner}"

backup_stub() {
  local tool_name="$1"
  local stub_dir="$2"
  local dest="${BACKUP_ROOT}/${tool_name}-stub-${BACKUP_TIMESTAMP}"

  if [ ! -d "$stub_dir" ]; then
    return 0
  fi

  # Idempotent: check if already backed up under this timestamp
  if [ -d "$dest" ]; then
    echo "[backup] $tool_name stub already backed up at $dest — skip"
    return 0
  fi

  mkdir -p "$dest"
  tar --exclude='./.backup' --exclude='./.git' -cf - -C "$stub_dir" . | tar -xf - -C "$dest"
  local tar_rc=${PIPESTATUS[0]:-0} untar_rc=${PIPESTATUS[1]:-0}
  if [ "$tar_rc" -ne 0 ] || [ "$untar_rc" -ne 0 ]; then
    echo "[backup] ERROR: $tool_name stub backup failed (tar=$tar_rc untar=$untar_rc) → $dest" >&2
    return 1
  fi
  echo "[backup] $tool_name stub backed up → $dest (excluded .backup/.git; existing .backup requires manual cleanup, this script only prevents new recursion)"
}

backup_existing_install() {
  local backup_root="$BACKUP_ROOT"
  mkdir -p "$backup_root"

  # Source detection to know which stubs exist
  # shellcheck disable=SC1091
  source "${TASK_PLANNER_ROOT}/lib/detect-tools.sh"

  for tool in "${TOOLS_DETECTED[@]}"; do
    backup_stub "$tool" "${TOOL_STUB_ROOT[$tool]}"
  done
}
