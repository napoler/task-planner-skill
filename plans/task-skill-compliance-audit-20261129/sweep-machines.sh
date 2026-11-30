#!/bin/bash
# P3 机器门全扫：33 技能（22 核心 + 11 review-library）→ compliance-matrix.tsv
# 12 列：skill kind entry_bytes S87 ref_max_bytes S92 frontmatter config_ext hardpath_hits refs_unmentioned rule120 purity
set -uo pipefail
ROOT="/mnt/data/dev/task-planner-skill"
PD="$ROOT/plans/task-skill-compliance-audit-20261129"
OUT="$PD/compliance-matrix.tsv"

printf 'skill\tkind\tentry_bytes\tS87\tref_max_bytes\tS92\tfrontmatter\tconfig_ext\thardpath_hits\trefs_unmentioned\trule120\tpurity\n' > "$OUT"

emit_row() {
  local rel="$1" kind="$2"
  local dir="$ROOT/skills/$rel"
  local entry="$dir/SKILL.md"
  local base; base=$(basename "$rel")
  local eb S87 refmax S92 fm cfg hp unmentioned r120 purity

  eb=$(wc -c < "$entry" 2>/dev/null | tr -d ' ')
  [ -n "$eb" ] || eb=0
  if [ "$eb" -le 10000 ]; then S87=PASS; else S87=FAIL; fi

  # S92 按需加载面 = references + templates（skill-fix standard-92 口径）
  refmax=$(find "$dir/references" "$dir/templates" -maxdepth 2 -name '*.md' -printf '%s\n' 2>/dev/null | sort -n | tail -1)
  [ -n "$refmax" ] || refmax=0
  if [ "$refmax" -le 30000 ]; then S92=PASS; else S92=FAIL; fi

  # frontmatter：name 与目录名一致 + description 非空
  local n d
  n=$(sed -n '1,20p' "$entry" | grep -m1 '^name:' | sed 's/^name:[[:space:]]*//' | tr -d '"')
  d=$(sed -n '1,20p' "$entry" | grep -m1 '^description:' | sed 's/^description:[[:space:]]*//')
  if [ "$n" = "$base" ] && [ -n "$d" ]; then fm=PASS; else fm=FAIL; fi

  # 配置外置：存在 config.json 或入口引用 @config
  if [ -f "$dir/config.json" ] || grep -q '@config\|config\.json' "$entry"; then cfg=PASS; else cfg=N-A; fi

  # 硬编码本机绝对路径
  hp=$(grep -c '/home/terry' "$entry" 2>/dev/null); [ -n "$hp" ] || hp=0

  # references 文件名未在入口出现
  unmentioned=0
  if [ -d "$dir/references" ]; then
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      grep -qF "$(basename "$f")" "$entry" || unmentioned=$((unmentioned+1))
    done < <(find "$dir/references" -maxdepth 1 -name '*.md' | sort)
  fi

  if grep -q '交付前必要步骤' "$entry"; then r120=PASS; else r120=FAIL; fi

  # 内容纯净度：.backup/.git/install.log/__pycache__ 等运行时残留
  purity=$(find "$dir" \( -name '.backup' -o -name '.git' -o -name 'install.log' -o -name '__pycache__' -o -name '*.bak' \) 2>/dev/null | wc -l | tr -d ' ')
  [ "$purity" -eq 0 ] && purity=PASS || purity="FAIL($purity)"

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$rel" "$kind" "$eb" "$S87" "$refmax" "$S92" "$fm" "$cfg" "$hp" "$unmentioned" "$r120" "$purity" >> "$OUT"
}

for d in "$ROOT"/skills/*/; do
  name=$(basename "$d")
  [ "$name" = "task-planner" ] || emit_row "$name" core
done
emit_row "task-planner" core
for d in "$ROOT"/skills/task-planner/review-library/*/; do
  emit_row "task-planner/review-library/$(basename "$d")" review
done

echo "rows=$(tail -n +2 "$OUT" | grep -c .)"
