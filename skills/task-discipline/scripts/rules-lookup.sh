#!/usr/bin/env bash
# rules-lookup.sh — 规则分卷的唯一读取入口（S92 单源：分卷为权威，无全文副本）
# 用法: rules-lookup.sh path <critical-rules|critical-rules-dispatch|critical-rules-discipline|plan-workflow-details>
# 输出: 该域全文的临时缓存路径（由 references/<name>-part*.md 按序拼接；源变更自动重建）
# 说明: 缓存不属版本库（TMPDIR），仅用于兼容既有 grep/cmp 消费；权威源=分卷+索引。
set -euo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
name="${2:-}"
[ -n "$name" ] || { echo "usage: $0 path <name>" >&2; exit 2; }
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
parts=""
case "$name" in
  critical-rules)
    # [2026-12-07 task-satellite-migration-20261207] 核心 references/critical-rules*.md 已按域删除；
    # 本域改为「全库卫星规则语料」= 各卫星 references/critical-rules-*.md（含分卷与卫星全文），
    # 排除两份纯索引 TOC（critical-rules-discipline.md / critical-rules-dispatch.md，内容=各自 part 拼接）。
    # Why: 既有 ~48 个核心 selftest 以 `rules-lookup.sh path critical-rules` 断言规则原文，
    #      须解析到真实卫星文件而非已删核心路径；合并为「全规则视图」保持既有 grep 断言语义。
    _skills_root="$(cd "$SKILL_DIR/.." && pwd)"
    parts=$(ls "$_skills_root"/*/references/critical-rules-*.md 2>/dev/null \
      | grep -vE '/(critical-rules-discipline|critical-rules-dispatch)\.md$' | sort || true)
    [ -n "$parts" ] || { echo "missing satellite rule files for $name under $_skills_root" >&2; exit 2; }
    ;;
  plan-workflow-details)
    # plan-workflow-part*.md 仍在 task-planner 核心 references（非卫星资源）
    REFDIR="$CORE_ROOT/references"; part_prefix="plan-workflow" ;;
  critical-rules-dispatch) REFDIR="$SKILL_DIR/../task-dispatch/references"; part_prefix="$name" ;;
  critical-rules-discipline) REFDIR="$SKILL_DIR/../task-discipline/references"; part_prefix="$name" ;;
  *) echo "unknown rules domain: $name" >&2; exit 2 ;;
esac
if [ -z "$parts" ]; then
  parts=$(ls "$REFDIR/$part_prefix-part"*.md 2>/dev/null | sort || true)
  [ -n "$parts" ] || { echo "missing parts for $name under $REFDIR" >&2; exit 2; }
fi
cache="${TMPDIR:-/tmp}/task-planner-rules-$(id -u)"
mkdir -p "$cache"
out="$cache/$name.md"
newest=$(ls -t $parts | head -1)
if [ ! -f "$out" ] || [ "$newest" -nt "$out" ]; then
  tmp="$out.tmp.$$"
  cat $parts > "$tmp" && mv "$tmp" "$out"
fi
printf '%s' "$out"
