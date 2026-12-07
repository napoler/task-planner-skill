#!/usr/bin/env bash
# selftest-interaction.sh — task-v062 Phase5/S1: resolve-interaction-mode.sh 解析优先级自测
# 守护 Rule 28.1 交互模式解析优先级 + fail-safe 兜底 (与 resolve 脚本 93 行接口严格对齐):
#   TI-01 默认链 (无env+无参数+无config) → ④ 兜底 ask
#   TI-02 env 合法覆盖 silent → silent (①层最高优先, 无参数)
#   TI-03 env 非法降级 (banana → 计划配置表 silent 行) → silent (非法值忽略, 降级 ②)
#   TI-04 计划配置表层生效 (无env+plan silent行, 传目录) → silent
#   TI-05 计划行非法值降级 (plan banana行 + 临时skill config default=ask) → ask
#   TI-06 临时config层生效 (无env+空plan参数无行+config default=silent) → silent
#   TI-07 fail-safe 兜底 (无env+无参数+无config) → ask, exit=0
#   TI-08 传文件路径直接 (非目录, 等价TI-04) → silent
#   TI-09 值列带注解写法 `silent`（用户…）→ 取首 token silent
#   TI-10 config.json 顶层 {"interaction_mode":"silent"} (非 .properties 嵌套) → silent
#   TI-11 (task-v070) 静态守护: critical-rules.md 含 28.2.1「思路复述」条款
#          (ask 模式 D1 批准前置,防未来误删)
#   TI-12 (task-crossprojauth R7 2026-11-04) 静态守护: critical-rules-discipline.md 28.6 预算自动批准线锚在位
#   TI-13 (task-crossprojauth R7 2026-11-04) 静态守护: critical-rules-discipline.md 28.7 停等止损锚在位
#   TI-14 (task-intent-iter-20261117) 静态守护: 28.2.2 指令理解迭代草稿+歧义门控锚在位(discipline+SKILL+core/config 接线)
# hermetic: mktemp 夹具 + trap 清理, 不触真实 plans/ 与真实 config.json;
# 各 config 层用例独立 <root> 目录 (resolve 读 <script_dir>/../config.json,
# 故 config.json 必须放 <root>/config.json 且 resolve copy 到 <root>/scripts/)。
# 14 用例全 PASS exit 0; 任一 FAIL exit 1。幂等: 连跑两遍结果一致。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESOLVE="$SCRIPT_DIR/resolve-interaction-mode.sh"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

PASS=0; FAIL=0

# run_case <ti_num> <env_action: clear|silent|banana> <resolve_bin> <args...>
# 存 OUT/RC; clear = 清空 TASK_PLANNER_INTERACTION_MODE
run_case() {
  local num="$1" env_action="$2" bin="$3"; shift 3
  case "$env_action" in
    clear)
      OUT="$( (unset TASK_PLANNER_INTERACTION_MODE; bash "$bin" "$@" ) 2>/dev/null )"
      RC=$?
      ;;
    silent)
      OUT="$( TASK_PLANNER_INTERACTION_MODE=silent bash "$bin" "$@" 2>/dev/null )"
      RC=$?
      ;;
    banana)
      OUT="$( TASK_PLANNER_INTERACTION_MODE=banana bash "$bin" "$@" 2>/dev/null )"
      RC=$?
      ;;
  esac
  OUT="$(printf '%s' "$OUT" | tr -d '\n')"
}

assert_mode() {
  local num="$1" expected="$2"
  if [ "$OUT" = "$expected" ] && [ "$RC" -eq 0 ]; then
    PASS=$((PASS+1)); printf 'TI-%s PASS %s (out=%s rc=%s)\n' "$num" "$num" "$OUT" "$RC"
  else
    FAIL=$((FAIL+1)); printf 'TI-%s FAIL %s (out=%s exp=%s rc=%s)\n' "$num" "$num" "$OUT" "$expected" "$RC"
  fi
}

# 夹具: 临时计划目录 + task_plan.md 配置表
# resolve ②层解析格式: 行以 `| interaction_mode` 开头(允许反引号), awk -F'|' 取第3字段
# 即 `| `interaction_mode` | <val> |` 中 <val> 列
PLAN="$TMP/plans/task-t"
mkdir -p "$PLAN/subagent-state"
printf '计划A\n' > "$PLAN/task_plan.md"
printf '| `interaction_mode` | `silent` |\n' >> "$PLAN/task_plan.md"

# 计划行非法值夹具 (TI-05): task_plan5.md 行值 = banana
PLAN5="$TMP/plans/task-t5"
mkdir -p "$PLAN5"
printf '| `interaction_mode` | `banana` |\n' > "$PLAN5/task_plan.md"

# 空计划夹具 (TI-06): 传目录但无 interaction_mode 行 → 降级 ③
PLANEMPTY="$TMP/plans/task-t6"
mkdir -p "$PLANEMPTY"
printf '无配置表的计划\n' > "$PLANEMPTY/task_plan.md"

# 值列带注解夹具 (TI-09): 真实写法 `| `interaction_mode` | `silent`（用户直接下令可静默执行） |`
PLAN9="$TMP/plans/task-t9"
mkdir -p "$PLAN9"
printf '| `interaction_mode` | `silent`（用户直接下令可静默执行） |\n' > "$PLAN9/task_plan.md"

# --- config 层独立根目录 (resolve 读 <script_dir>/../config.json) ---
# case05: config default=ask
C05="$TMP/case05"; mkdir -p "$C05/scripts"; cp "$RESOLVE" "$C05/scripts/"
printf '{"properties":{"interaction_mode":{"default":"ask"}}}' > "$C05/config.json"
# case06: config default=silent
C06="$TMP/case06"; mkdir -p "$C06/scripts"; cp "$RESOLVE" "$C06/scripts/"
printf '{"properties":{"interaction_mode":{"default":"silent"}}}' > "$C06/config.json"
# case07: 无 config.json
C07="$TMP/case07"; mkdir -p "$C07/scripts"; cp "$RESOLVE" "$C07/scripts/"
# case10: config.json 顶层 .interaction_mode = silent (非 .properties 嵌套)
C10="$TMP/case10"; mkdir -p "$C10/scripts"; cp "$RESOLVE" "$C10/scripts/"
printf '{"interaction_mode":"silent"}' > "$C10/config.json"

# TI-01: 默认链 (无env+无参数+无config) → ④ 兜底 ask
run_case 01 clear "$C07/scripts/resolve-interaction-mode.sh"
assert_mode 01 ask

# TI-02: env 合法覆盖 silent → ① 层 silent
run_case 02 silent "$C07/scripts/resolve-interaction-mode.sh"
assert_mode 02 silent

# TI-03: env 非法降级 (banana 忽略 → ② 计划表 silent) → silent
run_case 03 banana "$RESOLVE" "$PLAN"
assert_mode 03 silent

# TI-04: 计划配置表层生效 (无env + 传 plan 目录) → silent
run_case 04 clear "$RESOLVE" "$PLAN"
assert_mode 04 silent

# TI-05: 计划行非法值降级 (banana 行 → ③ config default=ask) → ask
run_case 05 clear "$C05/scripts/resolve-interaction-mode.sh" "$PLAN5"
assert_mode 05 ask

# TI-06: 临时config层生效 (无env + 空plan目录无行 → ③ config default=silent) → silent
run_case 06 clear "$C06/scripts/resolve-interaction-mode.sh" "$PLANEMPTY"
assert_mode 06 silent

# TI-07: fail-safe 兜底 (无env + 无参数 + 无config) → ask, exit=0
run_case 07 clear "$C07/scripts/resolve-interaction-mode.sh"
assert_mode 07 ask

# TI-08: 传文件路径直接 (非目录, 等价TI-04) → silent
run_case 08 clear "$RESOLVE" "$PLAN/task_plan.md"
assert_mode 08 silent

# TI-09: 值列带注解写法 `silent`（用户…）→ 首 token silent
run_case 09 clear "$RESOLVE" "$PLAN9"
assert_mode 09 silent

# TI-10: config.json 顶层 interaction_mode=silent (非 .properties 嵌套, 空 plan 无行 → ③ 层) → silent
run_case 10 clear "$C10/scripts/resolve-interaction-mode.sh" "$PLANEMPTY"
assert_mode 10 silent

# TI-11 (task-v070): 28.2.1 静态守护 — critical-rules.md 含 28.2.1 条款且带「思路复述」语义
# (复述是 LLM 行为,无脚本可测行为面;守护=条款存在性 + 关键语义锚点, 防未来误删/改写丢失语义)
# [task-v171 纪律域搬迁 2026-10-12] Rule 28（交互模式与询问门控）属纪律域，28.2.1 原文已迁至
#   skills/task-discipline/critical-rules-discipline.full.md，RULES 部分改指 CRIT_D；SKILL.md 联动锚不变。
# [2026-11-28 FIX-2 R1 重指向（SKILL 瘦身迁移）] SKILL.md 瘦身后 28.2.1 字面锚迁至 plan-workflow-details.md，
#   断言改指 PWD（plan-workflow-details.md），CRIT_D 守护不变。
CRIT_D="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
PWD_REF="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path plan-workflow-details)"
if grep -q "28\.2\.1" "$CRIT_D" && grep -q "思路复述" "$CRIT_D" && grep -q "28\.2\.1" "$PWD_REF"; then
  PASS=$((PASS+1)); printf 'TI-11 PASS 28.2.1 static guard (critical-rules-discipline.md + plan-workflow-details.md 均含 28.2.1/思路复述)\n'
else
  FAIL=$((FAIL+1)); printf 'TI-11 FAIL 28.2.1 static guard (discipline/plan-workflow-details 缺 28.2.1 或 思路复述 锚点)\n'
fi

# TI-12 (task-crossprojauth R7 2026-11-04): 28.6 预算自动批准线静态守护 — 行首 '^28.6 ' 锚在位
# [R7 2026-11-04] 修改原因:28.6 为 LLM 行为判定面(预算声明内消耗动作禁询),机器面=条款行存在性锚防误删;原行为:脚本止于 TI-11。
n="$(grep -c '^28\.6 ' "$CRIT_D" || true)"
if [ "$n" -ge 1 ]; then
  PASS=$((PASS+1)); printf 'TI-12 PASS 28.6 static guard (critical-rules-discipline.md 行首 28.6 锚 $n ≥1)\n'
else
  FAIL=$((FAIL+1)); printf 'TI-12 FAIL 28.6 static guard (critical-rules-discipline.md 行首 28.6 锚缺失)\n'
fi

# TI-13 (task-crossprojauth R7 2026-11-04): 28.7 停等止损静态守护 — 行首 '^28.7 ' 锚在位
# [R7 2026-11-04] 修改原因:28.7 为 LLM 行为判定面(批量执行期非 A 级门禁等待),机器面=条款行存在性锚防误删;原行为:无此断言。
n="$(grep -c '^28\.7 ' "$CRIT_D" || true)"
if [ "$n" -ge 1 ]; then
  PASS=$((PASS+1)); printf 'TI-13 PASS 28.7 static guard (critical-rules-discipline.md 行首 28.7 锚 $n ≥1)\n'
else
  FAIL=$((FAIL+1)); printf 'TI-13 FAIL 28.7 static guard (critical-rules-discipline.md 行首 28.7 锚缺失)\n'
fi

# TI-14 (task-intent-iter-20261117): 28.2.2 指令理解迭代草稿+歧义门控静态守护
# 目的:防条款/接线回退导致“无迭代理解暴露方向+无歧义门控仍无价值确认”。行为面不可脚本测,守护锚点与关键语义词。
# [2026-11-28 FIX-2 R1 重指向（SKILL 瘦身迁移）] SKILL.md 瘦身后“歧义/多候选”字面迁至 plan-workflow-details.md，
#   28.2.2 仍在 SKILL.md；歧义/多候选锚改指 PWD_REF。
# [2026-12-07 task-satellite-migration-20261207 迁移回归修复] 核心 SKILL.md 改为卫星激活目录（无编号规则），
#   '28.2.2' 字面退役；SKILL 侧方法论消费入口=「新指令收口 ④理解迭代」行（理解有偏即重解方向再动），
#   条款文本仍在 CRIT_D/CRIT_CORE。断言强度保持（条款 + SKILL 入口 + 歧义门控 + config 接线）。
CRIT_CORE="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
CFG="$SCRIPT_DIR/../config.json"
PWD_REF="${PWD_REF:-$(bash "$SCRIPT_DIR/rules-lookup.sh" path plan-workflow-details)}"
ok14=1
grep -q '^28\.2\.2 ' "$CRIT_D" || ok14=0
grep -q '歧义门控' "$CRIT_D" || ok14=0
grep -q '3-4 轮' "$CRIT_D" || ok14=0
grep -q '理解迭代' "$SCRIPT_DIR/../SKILL.md" || ok14=0
grep -q '歧义/多候选' "$PWD_REF" || ok14=0
grep -q '28\.2\.2' "$CRIT_CORE" || ok14=0
grep -q '28\.2\.2' "$CFG" || ok14=0
if [ "$ok14" -eq 1 ]; then
  PASS=$((PASS+1)); printf 'TI-14 PASS 28.2.2 static guard (discipline+SKILL+plan-workflow-details+core+config 理解迭代/歧义门控锚)\n'
else
  FAIL=$((FAIL+1)); printf 'TI-14 FAIL 28.2.2 static guard (缺 28.2.2/歧义门控/3-4 轮/接线锚)\n'
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
