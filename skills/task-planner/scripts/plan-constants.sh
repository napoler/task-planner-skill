#!/usr/bin/env bash
# plan-constants.sh — 规则纪元上界与 config 授权键数的唯一数值源
#
# What: 暴露 PLAN_EPOCH_MAX / PLAN_CONFIG_KEY_COUNT 常量与
#       plan_epoch_window / plan_epoch_regex / plan_config_key_count 函数，
#       供 selftest 脚本 source 后引用，替代各处硬编码的纪元窗口正则与键数。
# Why:  纪元 +1 或授权新 config 键时只改本文件，避免脚本内再写死导致漂移。
#       [2026-11-29 task-skill-step-followup-20261129]
#
# 用法: source "$(dirname "$0")/plan-constants.sh"  (或绝对路径)
# 兼容: bash 3.2+；纯函数无副作用，无 stdout 副作用（仅函数显式输出）。
# 注意: 仅 set -u，不 set -e —— 本文件被 source 时不得改变调用方 errexit 策略。

set -u

# 单一数值源：纪元+1 或授权新键只改这里，禁止脚本内再写死。
# [2026-12-03 task-analysis-delegation-20261203] What: 纪元上限 125→126；Why: Rule 126 落地，
#   依赖方 source 本文件自动取得新上界，避免 selftest/正则窗口内硬编码旧纪元造成漂移。
# [2026-12-05 task-research-first-20261205] What: 纪元上限 126→130；Why: Rule 130(调研先行与来源等价)落地；历史遗留：127-129 未递增
# [2026-12-05 task-research-budget-gate-20261205] What: 纪元上限 130→131；Why: Rule 131(主进程调研隔离与双阈值预算；原编号 130 并行冲突消解让位 research-first 线,重编号 130→131)落地,并补齐 127-129 演进漏级联欠账——CP-07 全集串=0 主仓/部署位同 FAIL 存量欠账实证还清
# [2026-12-06 task-solution-card-gate-20261206] What: 纪元上限 131→132；Why: Rule 132(最小改动面方案优选门/方案对比卡)落地；判例=sess_94d61a7d 口粮链 bug 绕路重写
# [2026-12-06 task-solution-card-gate-20261206] What: 纪元上限 132→133；Why: 并行任务 Rule 133(起效证明门)已先落地 master,合并后 part05 最大 Rule=133,纪元单一数值源对账(动态守卫 R121-12/LR-11 抓到脱同步,机制自证)
PLAN_EPOCH_MAX=133
# [2026-12-03 task-stop-causes-20261203] 纪元随 Rule 125 顺延
PLAN_CONFIG_KEY_COUNT=55

# plan_epoch_window — 输出不含前导 `1-` 的正则备选体，覆盖 80..PLAN_EPOCH_MAX。
# 构造规则：由 80 起按十位生成窗口；末位在完整十位用 [0-9]，在 EPOCH_MAX 所在
# 的末尾十位按实际上界收窄，确保不匹配 > PLAN_EPOCH_MAX。例：120 ->
# 8[0-9]|9[0-9]|1[01][0-9]|120  (或等价的 12[0])。
plan_epoch_window() {
  local max="${PLAN_EPOCH_MAX}"
  local d ten hundred
  local max_decade=$(( (max / 10) * 10 ))
  local max_unit=$(( max % 10 ))
  local out="" sep=""

  # 80-99：按单十位前缀发出
  d=80
  while [ "$d" -le "$max" ] && [ "$d" -lt 100 ]; do
    ten=$((d / 10))
    if [ "$d" -eq "$max_decade" ]; then
      out="${out}${sep}$(plan__emit_decade "$d" "$max_unit")"
    else
      out="${out}${sep}${ten}[0-9]"
    fi
    sep="|"
    d=$((d + 10))
  done

  # 100+：按百位分组，同百位内完整十位合并；max_decade 按实际上界收窄。
  local cur_hundred=-1 tens_buf=""
  d=100
  while [ "$d" -le "$max_decade" ]; do
    hundred=$((d / 100))
    ten=$(((d / 10) % 10))
    if [ "$d" -eq "$max_decade" ]; then
      # flush 当前百位缓冲（不含 max_decade）
      if [ "$cur_hundred" -ne -1 ] && [ -n "$tens_buf" ]; then
        out="${out}${sep}$(plan__emit_hundred_group "$cur_hundred" "$tens_buf")"
        sep="|"
        tens_buf=""
        cur_hundred=-1
      fi
      out="${out}${sep}$(plan__emit_decade "$d" "$max_unit")"
      sep="|"
      cur_hundred=-1
      tens_buf=""
      d=$((d + 10))
      continue
    fi

    if [ "$cur_hundred" -eq "$hundred" ]; then
      tens_buf="${tens_buf}${ten}"
    else
      if [ "$cur_hundred" -ne -1 ] && [ -n "$tens_buf" ]; then
        out="${out}${sep}$(plan__emit_hundred_group "$cur_hundred" "$tens_buf")"
        sep="|"
      fi
      cur_hundred="$hundred"
      tens_buf="$ten"
    fi
    d=$((d + 10))
  done
  if [ "$cur_hundred" -ne -1 ] && [ -n "$tens_buf" ]; then
    out="${out}${sep}$(plan__emit_hundred_group "$cur_hundred" "$tens_buf")"
  fi

  printf '%s' "$out"
}

# plan__emit_hundred_group — 内部辅助：将同百位连续完整十位渲染为正则片段。
# $1=百位数字，$2=十位数字串（如 "01" 或 "2"）。
plan__emit_hundred_group() {
  local h="$1" tens="$2"
  local len=${#tens}
  if [ "$len" -eq 1 ]; then
    printf '%s%s[0-9]' "$h" "$tens"
  else
    printf '%s[%s][0-9]' "$h" "$tens"
  fi
}

# plan__emit_decade — 渲染一个十位窗口，末位按实际上界收窄。
# $1=十位起点（如 120），$2=该十位内允许的最大个位（0-9）。
plan__emit_decade() {
  local decade_start="$1" max_unit="$2"
  local hundred=$((decade_start / 100))
  local ten=$(((decade_start / 10) % 10))
  local unit_pat

  if [ "$max_unit" -ge 9 ]; then
    unit_pat='[0-9]'
  elif [ "$max_unit" -le 0 ]; then
    unit_pat='0'
  else
    unit_pat="[0-${max_unit}]"
  fi

  if [ "$decade_start" -lt 100 ]; then
    printf '%s%s' "$ten" "$unit_pat"
  else
    printf '%s%s%s' "$hundred" "$ten" "$unit_pat"
  fi
}

# plan_epoch_regex — 输出带 `1-` 前缀的完整纪元窗口正则。
plan_epoch_regex() {
  printf '1-(%s)' "$(plan_epoch_window)"
}

# plan_config_key_count — 输出 config 授权键数。
plan_config_key_count() {
  printf '%s' "$PLAN_CONFIG_KEY_COUNT"
}
