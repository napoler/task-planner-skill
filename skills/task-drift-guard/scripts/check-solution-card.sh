#!/usr/bin/env bash
# check-solution-card.sh — 最小改动面方案优选门（SOLUTION-CARD，Rule 132，v2 task-solution-card-gate-20261206 CR R2）
# What:  扫描 <plan-dir>/findings.md 中 [correct:<id>] 纠正/缺陷事件；每个事件必须配对
#        [solution-card:<id>] 方案对比卡，且卡片满足：有效候选(含改动面/根因/终态三字段)≥2、层面≥2、
#        改动面带度量（非小/简单/轻微子串）、候选编号互异、verdict 在位且选最小改动面候选；
#        跨「约束/真源层 + 产物/实现层」候选时 verdict 必须含 uslog:#<数字> 裁决锚。
# Why:   纠正协议只覆盖“理解纠正+归因”不覆盖“解法怎么选”，导致执行体绕路重写而非选最小改动面（判例
#        sess_94d61a7d v5 全稿回炉 vs 初期物资一处修改）；v2 修复 critic 终审 C-1/C-2/b1/b2/b4/b6/b7 绕过面。
# Usage: bash check-solution-card.sh <plan-dir>
# 退出码: 0=PASS（含零纠正计划） / 1=FAIL（缺卡/卡不合格） / 2=用法或环境错误（参数/目录/findings 缺失）
set -euo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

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

# helper: 从改动面值提取最大连续数字；无数字返回 999999
metric_number() {
  local mval="$1"
  local maxn="" n
  while IFS= read -r n; do
    [ -n "$n" ] || continue
    if [ -z "$maxn" ] || [ "$n" -gt "$maxn" ] 2>/dev/null; then
      maxn="$n"
    fi
  done < <(printf '%s\n' "$mval" | grep -oE '[0-9]+' || true)
  if [ -z "$maxn" ]; then
    printf '999999\n'
  else
    printf '%s\n' "$maxn"
  fi
}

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

  # F1: 候选行形态为 `- 候选N@...`，但仅“有效候选”（同时含 改动面=/根因=/终态=）计入。
  raw_candidate_lines="$(printf '%s\n' "$card_block" | grep -E '^[[:space:]]*- 候选[0-9]+@[^[:space:]].*' || true)"

  candidate_count=0
  layer_count=0
  layers_csv=""
  bad_metric=0
  bad_metric_detail=""
  dup_number=0
  dup_number_detail=""

  # 记录有效候选的并行数组（按出现顺序）
  C_NUMS=()
  C_METRICS=()
  C_ROOT_ELIM=()   # 1=根因=消除 0=otherwise
  C_LAYERS=()

  seen_nums=" "
  has_constraint=0
  has_impl=0

  while IFS= read -r cline; do
    [ -n "$cline" ] || continue
    # F1: 必须同时含 改动面=/根因=/终态= 三字段才算有效候选（缺任一不计入，防 b4 吞并）
    has_metric=0; has_root=0; has_end=0
    printf '%s\n' "$cline" | grep -q '改动面=' && has_metric=1 || true
    printf '%s\n' "$cline" | grep -q '根因=' && has_root=1 || true
    printf '%s\n' "$cline" | grep -q '终态=' && has_end=1 || true
    if [ "$has_metric" -ne 1 ] || [ "$has_root" -ne 1 ] || [ "$has_end" -ne 1 ]; then
      continue
    fi

    # 提取候选编号
    cnum="$(printf '%s\n' "$cline" | sed -nE 's/^[[:space:]]*- 候选([0-9]+)@.*/\1/p' | head -n 1)"
    if [ -z "$cnum" ]; then
      continue
    fi

    # F1: 编号必须互异
    if printf '%s' "$seen_nums" | grep -q " $cnum "; then
      dup_number=1
      dup_number_detail="dup-candidate-number:${cnum}"
    fi
    seen_nums="${seen_nums}${cnum} "

    # 提取层面名（@ 到首个空格或 |）
    layer_name="$(printf '%s\n' "$cline" | sed -nE 's/^[[:space:]]*- 候选[0-9]+@([^ |]+).*/\1/p' | head -n 1)"

    # 提取改动面值（到 | 或行尾）
    metric_val="$(printf '%s\n' "$cline" | sed -nE 's/.*改动面=([^|]*).*/\1/p' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"

    # 提取根因值（到 | 或行尾）
    root_val="$(printf '%s\n' "$cline" | sed -nE 's/.*根因=([^|]*).*/\1/p' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"

    # F4: 黑名单变体（contains）— 小/简单/轻微 任一子串即 FAIL
    if [ -n "$metric_val" ]; then
      case "$metric_val" in
        *小*|*简单*|*轻微*)
          bad_metric=1
          bad_metric_detail="blacklist-metric:${metric_val}"
          ;;
      esac
    else
      bad_metric=1
      bad_metric_detail="missing-metric"
    fi

    # F3: metric number（最大连续数字；无数字 999999）
    mnum="$(metric_number "$metric_val")"

    # F3: 根因是否“消除”
    is_elim=0
    if printf '%s\n' "$root_val" | grep -q '消除'; then
      is_elim=1
    fi

    # F2: 层族匹配（包含关键词）
    if [ -n "$layer_name" ]; then
      if printf '%s\n' "$layer_name" | grep -qE '约束|真源'; then
        has_constraint=1
      fi
      if printf '%s\n' "$layer_name" | grep -qE '产物|实现'; then
        has_impl=1
      fi
    fi

    C_NUMS+=("$cnum")
    C_METRICS+=("$mnum")
    C_ROOT_ELIM+=("$is_elim")
    C_LAYERS+=("$layer_name")
    candidate_count=$((candidate_count + 1))
  done < <(printf '%s\n' "$raw_candidate_lines")

  # 层面去重计数
  if [ "${#C_LAYERS[@]}" -gt 0 ]; then
    layers_csv="$(printf '%s\n' "${C_LAYERS[@]}" | sed '/^$/d' | sort -u | tr '\n' ',' | sed 's/,$//')"
    layer_count="$(printf '%s\n' "${C_LAYERS[@]}" | sed '/^$/d' | sort -u | wc -l | tr -d '[:space:]')"
  else
    layers_csv=""
    layer_count=0
  fi

  # F2: 跨层判定（族）
  cross_layer=0
  if [ "$has_constraint" -eq 1 ] && [ "$has_impl" -eq 1 ]; then
    cross_layer=1
  fi

  # verdict 行
  verdict_line="$(printf '%s\n' "$card_block" | grep -E '^[[:space:]]*- verdict:' | head -n 1 || true)"
  has_verdict=0
  if [ -n "$verdict_line" ]; then has_verdict=1; fi

  # F3: 计算应选候选（首个消除；多个消除取改动面最小；无消除取改动面最小）
  expected_num=""
  # 先找消除候选中的最小改动面
  best_elim_num=""; best_elim_metric=""
  best_any_num=""; best_any_metric=""
  i=0
  while [ "$i" -lt "${#C_NUMS[@]}" ]; do
    cn="${C_NUMS[$i]}"
    cm="${C_METRICS[$i]}"
    ce="${C_ROOT_ELIM[$i]}"
    # overall min
    if [ -z "$best_any_metric" ] || [ "$cm" -lt "$best_any_metric" ] 2>/dev/null; then
      best_any_metric="$cm"
      best_any_num="$cn"
    fi
    # eliminate min
    if [ "$ce" -eq 1 ]; then
      if [ -z "$best_elim_metric" ] || [ "$cm" -lt "$best_elim_metric" ] 2>/dev/null; then
        best_elim_metric="$cm"
        best_elim_num="$cn"
      fi
    fi
    i=$((i + 1))
  done
  if [ -n "$best_elim_num" ]; then
    expected_num="$best_elim_num"
  else
    expected_num="$best_any_num"
  fi

  # 逐卡判定
  card_fail=0
  reasons=""

  if [ "$dup_number" -eq 1 ]; then
    card_fail=1
    reasons="${reasons}${reasons:+,}${dup_number_detail}"
  fi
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

  # F3: verdict 选优校验（仅当 verdict 存在且能计算 expected 时）
  # 规则：verdict 应包含 候选<expected_num>；若点名非最小候选，则必须同时含 uslog:#<数字>（用户裁决放行）
  if [ "$has_verdict" -eq 1 ] && [ -n "$expected_num" ]; then
    verdict_has_expected=0
    if printf '%s\n' "$verdict_line" | grep -qE "候选${expected_num}([^0-9]|$)"; then
      verdict_has_expected=1
    fi

    other_named=0
    for cn in "${C_NUMS[@]+"${C_NUMS[@]}"}"; do
      [ "$cn" = "$expected_num" ] && continue
      if printf '%s\n' "$verdict_line" | grep -qE "候选${cn}([^0-9]|$)"; then
        other_named=1
        break
      fi
    done

    if [ "$verdict_has_expected" -eq 0 ]; then
      # 未选最小候选：仅当显式点名其它候选且带 uslog:#N 裁决锚时放行
      if [ "$other_named" -eq 1 ] && printf '%s\n' "$verdict_line" | grep -qE 'uslog:#[0-9]+'; then
        : # user override with anchor
      else
        card_fail=1
        reasons="${reasons}${reasons:+,}verdict-not-minimal(expected=候选${expected_num})"
      fi
    elif [ "$other_named" -eq 1 ]; then
      # 同时点名最小与非最小：非最小侧仍需 uslog 锚（防“名义选1实操选2”）
      if ! printf '%s\n' "$verdict_line" | grep -qE 'uslog:#[0-9]+'; then
        card_fail=1
        reasons="${reasons}${reasons:+,}verdict-not-minimal(non-minimal-mentioned-without-uslog)"
      fi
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
