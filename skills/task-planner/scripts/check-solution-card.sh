#!/usr/bin/env bash
# check-solution-card.sh — 最小改动面方案优选门（SOLUTION-CARD，Rule 132）
# What:  扫描 <plan-dir>/findings.md 中 [correct:<id>] 纠正/缺陷事件；每个事件必须配对
#        [solution-card:<id>] 方案对比卡，且卡片满足：候选≥2、层面≥2、改动面带度量（非小/简单/轻微）、
#        verdict 行在位；跨「约束/真源层 + 产物/实现层」候选时 verdict 必须含 uslog:#<数字> 裁决锚。
# Why:   纠正协议只覆盖“理解纠正+归因”不覆盖“解法怎么选”，导致执行体绕路重写而非选最小改动面（判例
#        sess_94d61a7d v5 全稿回炉 vs 初期物资一处修改）；本门把方案对比从 advisory 提升为机器可判前置。
# Usage: bash check-solution-card.sh <plan-dir>
# 退出码: 0=PASS（含零纠正计划） / 1=FAIL（缺卡/卡不合格） / 2=用法或环境错误（参数/目录/findings 缺失）
set -euo pipefail

usage() {
  printf 'Usage: check-solution-card.sh <plan-dir>\n' >&2
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

if [ $# -lt 1 ] || [ -z "${1:-}" ]; then
  printf '[SOLUTION-CARD] ERROR: missing <plan-dir>\n' >&2
  usage
  exit 2
fi

PLAN_DIR="$1"
if [ ! -d "$PLAN_DIR" ]; then
  printf '[SOLUTION-CARD] ERROR: plan-dir is not a directory: %s\n' "$PLAN_DIR" >&2
  exit 2
fi

FINDINGS="$PLAN_DIR/findings.md"
if [ ! -f "$FINDINGS" ]; then
  printf '[SOLUTION-CARD] ERROR: findings.md not found (fail-loud): %s\n' "$FINDINGS" >&2
  exit 2
fi

# 收集纠正/缺陷事件 id（去重，保持出现顺序）
EVENT_IDS=()
while IFS= read -r _id; do
  [ -n "$_id" ] || continue
  _seen=0
  for _e in "${EVENT_IDS[@]+"${EVENT_IDS[@]}"}"; do
    if [ "$_e" = "$_id" ]; then _seen=1; break; fi
  done
  [ "$_seen" -eq 1 ] || EVENT_IDS+=("$_id")
done < <(grep -oE '\[correct:[A-Za-z0-9_-]+\]' "$FINDINGS" 2>/dev/null | sed -E 's/^\[correct://; s/\]$//' || true)

EVENT_COUNT=${#EVENT_IDS[@]}
if [ "$EVENT_COUNT" -eq 0 ]; then
  printf '[SOLUTION-CARD] zero-correction PASS events=0 paired=0\n'
  exit 0
fi

FAILS=0
PAIRED=0

for cid in "${EVENT_IDS[@]}"; do
  # 定位配对卡片块：从 [solution-card:<id>] 行开始，到下一条同级 [correct: 或 [solution-card: 或 Markdown 标题 或 EOF
  card_block="$(awk -v id="$cid" '
    BEGIN{inblk=0}
    {
      line=$0
      # [2026-12-06 task-solution-card-gate-20261206] 跳过 Markdown 表格行：findings.md 双形态渲染会把
      # 多行卡折叠进单行表格且 | 转义为全角｜，卡解析只认 bullet 形态（自举判例 F-CORRECT-GATE）
      if (line ~ /^[[:space:]]*\|/) next
      if (inblk==0) {
        if (line ~ "\\[solution-card:" id "\\]") { inblk=1; print line; next }
      } else {
        # 结束条件：下一条事件/卡片标记 或 一级/二级标题
        if (line ~ "^[[:space:]]*- \\[(correct|solution-card):" ) exit
        if (line ~ "^#{1,3} " ) exit
        print line
      }
    }
  ' "$FINDINGS")"

  if [ -z "$card_block" ]; then
    printf '[SOLUTION-CARD] FAIL id=%s reason=missing-solution-card\n' "$cid"
    FAILS=$((FAILS + 1))
    continue
  fi

  PAIRED=$((PAIRED + 1))

  # 候选行：- 候选N@<层面>
  candidate_lines="$(printf '%s\n' "$card_block" | grep -E '^[[:space:]]*- 候选[0-9]+@[^[:space:]].*' || true)"
  candidate_count="$(printf '%s\n' "$candidate_lines" | sed '/^$/d' | wc -l | tr -d '[:space:]')"

  # 层面提取与去重
  layer_count="$(printf '%s\n' "$candidate_lines" | sed -nE 's/^[[:space:]]*- 候选[0-9]+@([^ |]+).*/\1/p' | sed '/^$/d' | sort -u | wc -l | tr -d '[:space:]')"
  layers_csv="$(printf '%s\n' "$candidate_lines" | sed -nE 's/^[[:space:]]*- 候选[0-9]+@([^ |]+).*/\1/p' | sed '/^$/d' | sort -u | tr '\n' ',' | sed 's/,$//')"

  # 改动面度量检查：每个候选必须含 改动面= 且值非空且不在黑名单{小,简单,轻微}
  bad_metric=0
  bad_metric_detail=""
  while IFS= read -r cline; do
    [ -n "$cline" ] || continue
    # 提取 改动面= 后的值（到 | 或行尾）
    metric_val="$(printf '%s\n' "$cline" | sed -nE 's/.*改动面=([^|]*).*/\1/p' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
    if [ -z "$metric_val" ]; then
      bad_metric=1
      bad_metric_detail="missing-metric"
      break
    fi
    case "$metric_val" in
      小|简单|轻微)
        bad_metric=1
        bad_metric_detail="blacklist-metric:${metric_val}"
        break
        ;;
    esac
  done < <(printf '%s\n' "$candidate_lines" | sed '/^$/d')

  # verdict 行
  verdict_line="$(printf '%s\n' "$card_block" | grep -E '^[[:space:]]*- verdict:' | head -n 1 || true)"
  has_verdict=0
  if [ -n "$verdict_line" ]; then has_verdict=1; fi

  # 跨层判定：同时含 约束/真源层 与 产物/实现层
  cross_layer=0
  has_constraint=0
  has_impl=0
  printf '%s\n' "$candidate_lines" | sed -nE 's/^[[:space:]]*- 候选[0-9]+@([^ |]+).*/\1/p' | while IFS= read -r l; do printf '%s\n' "$l"; done | grep -Fxq '约束/真源层' && has_constraint=1 || true
  printf '%s\n' "$candidate_lines" | sed -nE 's/^[[:space:]]*- 候选[0-9]+@([^ |]+).*/\1/p' | while IFS= read -r l; do printf '%s\n' "$l"; done | grep -Fxq '产物/实现层' && has_impl=1 || true
  if [ "$has_constraint" -eq 1 ] && [ "$has_impl" -eq 1 ]; then
    cross_layer=1
  fi

  # 逐卡判定
  card_fail=0
  reasons=""

  if [ "${candidate_count:-0}" -lt 2 ]; then
    card_fail=1
    reasons="${reasons}${reasons:+,}candidate-count=${candidate_count}(need>=2)"
  fi
  if [ "${layer_count:-0}" -lt 2 ]; then
    card_fail=1
    reasons="${reasons}${reasons:+,}layer-count=${layer_count}(need>=2)"
  fi
  if [ "$bad_metric" -eq 1 ]; then
    card_fail=1
    reasons="${reasons}${reasons:+,}${bad_metric_detail}"
  fi
  if [ "$has_verdict" -ne 1 ]; then
    card_fail=1
    reasons="${reasons}${reasons:+,}missing-verdict"
  fi
  if [ "$cross_layer" -eq 1 ]; then
    if ! printf '%s\n' "$verdict_line" | grep -qE 'uslog:#[0-9]+'; then
      card_fail=1
      reasons="${reasons}${reasons:+,}cross-layer-missing-uslog-anchor"
    fi
  fi

  if [ "$card_fail" -eq 0 ]; then
    printf '[SOLUTION-CARD] OK id=%s candidates=%s layers=%s cross_layer=%s\n' "$cid" "$candidate_count" "$layers_csv" "$cross_layer"
  else
    printf '[SOLUTION-CARD] FAIL id=%s candidates=%s layers=%s cross_layer=%s reasons=%s\n' "$cid" "$candidate_count" "$layers_csv" "$cross_layer" "$reasons"
    FAILS=$((FAILS + 1))
  fi
done

if [ "$FAILS" -gt 0 ]; then
  printf '[SOLUTION-CARD] RESULT FAIL events=%s paired=%s fails=%s\n' "$EVENT_COUNT" "$PAIRED" "$FAILS"
  exit 1
fi

printf '[SOLUTION-CARD] RESULT PASS events=%s paired=%s\n' "$EVENT_COUNT" "$PAIRED"
exit 0
