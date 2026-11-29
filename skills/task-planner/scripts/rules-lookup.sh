#!/usr/bin/env bash
# rules-lookup.sh — 规则分卷的唯一读取入口（S92 单源：分卷为权威，无全文副本）
# 用法: rules-lookup.sh path <critical-rules|critical-rules-dispatch|critical-rules-discipline|plan-workflow-details>
# 输出: 该域全文的临时缓存路径（由 references/<name>-part*.md 按序拼接；源变更自动重建）
# 说明: 缓存不属版本库（TMPDIR），仅用于兼容既有 grep/cmp 消费；权威源=分卷+索引。
set -euo pipefail
name="${2:-}"
[ -n "$name" ] || { echo "usage: $0 path <name>" >&2; exit 2; }
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
case "$name" in
  critical-rules|plan-workflow-details) REFDIR="$SKILL_DIR/references" ;;
  critical-rules-dispatch) REFDIR="$SKILL_DIR/../task-dispatch/references" ;;
  critical-rules-discipline) REFDIR="$SKILL_DIR/../task-discipline/references" ;;
  *) echo "unknown rules domain: $name" >&2; exit 2 ;;
esac
case "$name" in
  plan-workflow-details) part_prefix="plan-workflow" ;;
  *) part_prefix="$name" ;;
esac
parts=$(ls "$REFDIR/$part_prefix-part"*.md 2>/dev/null | sort)
[ -n "$parts" ] || { echo "missing parts for $name under $REFDIR" >&2; exit 2; }
cache="${TMPDIR:-/tmp}/task-planner-rules-$(id -u)"
mkdir -p "$cache"
out="$cache/$name.md"
newest=$(ls -t $parts | head -1)
if [ ! -f "$out" ] || [ "$newest" -nt "$out" ]; then
  tmp="$out.tmp.$$"
  cat $parts > "$tmp" && mv "$tmp" "$out"
fi
printf '%s' "$out"
