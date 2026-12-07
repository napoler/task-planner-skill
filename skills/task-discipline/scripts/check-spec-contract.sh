#!/usr/bin/env bash
# check-spec-contract.sh — Rule 格式契约三方一致性门（spec/format-contracts.json 权威源）
# [2026-12-05 task-format-contract-spec-20261205]
# WHAT: 把 spec-contract.py check 包装成门脚本形态，供人工 / selftest / check-complete 直接调用。
# WHY: 格式契约（S-unit/Goal 等）唯一权威源=spec/format-contracts.json；本门校验
#   JSON 自洽 + SKILL.md 嵌入段 + install-stub.sh SPEC_BLOCK+3 拼装 + enforced_by 门锚在位，
#   防契约/门锚/加载面三方漂移（SU1 拒锁判例，2026-12-05 用户裁决）。
# Usage:
#   bash check-spec-contract.sh [--root <skill-root>] [--tier hard|all]
# Exit: 0=5/5 一致  1=FAIL(不一致)  2=用法/输入错误（python3 缺失等由底层报）
set -euo pipefail

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec python3 "$CORE_SCRIPTS/spec-contract.py" check "$@"
