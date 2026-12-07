#!/usr/bin/env bash
# [2026-12-07 task-satellite-migration-20261207] 兼容转发壳（核心侧无判定逻辑）。
# What: check-gate-schema-consistency.sh 的实现已迁至 skills/task-discipline/scripts/check-gate-schema-consistency.sh；本壳仅供核心内既有调用点
#       （attest-plan.sh / planctl*.py / lib/cc-*.sh / 钩子等，非本次迁移范围）继续解析。
# Why: 规则门归卫星技能，核心只留流程/格式校验；新调用方应直接走卫星路径。
# 迁移完整性: 卫星实现缺失时显式 exit 2 报错，不静默放过。
set -u
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_target="$_here/../../task-discipline/scripts/check-gate-schema-consistency.sh"
if [ ! -f "$_target" ]; then
    printf '[gate-moved] 卫星实现缺失: %s\n' "$_target" >&2
    exit 2
fi
exec bash "$_target" "$@"
