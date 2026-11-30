#!/bin/bash
# P5 五部署位只读对账：5 槽 × 33 技能 = 165 行
# 列: slot skill kind exists entry_bytes sha_match rule120_anchor status
set -uo pipefail
ROOT="/mnt/data/dev/task-planner-skill"
PD="$ROOT/plans/task-skill-compliance-audit-20261129"
OUT="$PD/deploy-reconciliation.tsv"

SLOTS=(
  "/home/terry/.zcode/skills"
  "/home/terry/.claude/skills"
  "/home/terry/.config/opencode/skills"
  "/home/terry/.cursor/skills"
  "/home/terry/.agents/skills"
)

printf 'slot\tskill\tkind\texists\tentry_bytes\tsha_match\trule120_anchor\tstatus\n' > "$OUT"

check_skill() {
  local slot="$1" name="$2" rel="$3" kind="$4"
  local src="$ROOT/skills/$rel/SKILL.md"
  local dst="$slot/$name/SKILL.md"
  local exists=N entry_bytes=0 sha_match=N r120=N status

  if [ -d "$slot/$name" ]; then exists=Y; fi
  if [ -f "$dst" ]; then
    entry_bytes=$(wc -c < "$dst" | tr -d ' ')
    local a b
    a=$(sha256sum "$src" 2>/dev/null | cut -d' ' -f1)
    b=$(sha256sum "$dst" 2>/dev/null | cut -d' ' -f1)
    [ -n "$a" ] && [ "$a" = "$b" ] && sha_match=Y
    grep -q '交付前必要步骤' "$dst" && r120=Y
  fi

  if [ "$exists" = N ]; then
    status=MISSING
  elif [ "$sha_match" = Y ]; then
    status=IDENTICAL
  elif [ "$entry_bytes" -eq 0 ]; then
    status=NO_ENTRY
  else
    status=DIFFERS
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$(basename "$(dirname "$slot")")/$(basename "$slot")" "$name" "$kind" "$exists" "$entry_bytes" "$sha_match" "$r120" "$status" >> "$OUT"
}

for slot in "${SLOTS[@]}"; do
  for d in "$ROOT"/skills/*/; do
    n=$(basename "$d")
    if [ "$n" = "task-planner" ]; then
      check_skill "$slot" task-planner task-planner core
    else
      check_skill "$slot" "$n" "$n" core
    fi
  done
  for d in "$ROOT"/skills/task-planner/review-library/*/; do
    n=$(basename "$d")
    check_skill "$slot" "$n" "task-planner/review-library/$n" review
  done
done

echo "rows=$(tail -n +2 "$OUT" | grep -c .)"
awk -F'\t' 'NR>1 && $8!="IDENTICAL"{c[$8]++} END{for(k in c) print k"="c[k]}' "$OUT"
