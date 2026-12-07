#!/usr/bin/env bash
# selftest-context-pressure.sh — Rule 67 上下文压力主动评估与会话交接纪律静态守护
# task-v152 P3-S5
# 2026-10-09 task-v152 新建（design-draft.md §1 67.6 断言面 + §4#7 registry 行范式）
# 断言 ID：CP-01 到 CP-09
# 全 PASS exit 0; 任一 FAIL exit 1
# 只读，不修改任何文件

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"  # [2026-11-29 task-skill-step-followup-20261129] 纪元/键数单一数值源
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
# [task-v171 纪律域搬迁 2026-10-12] Rule 67（上下文压力主动评估与会话交接纪律）属纪律域，原文已迁至
#   skills/task-discipline/critical-rules-discipline.full.md（核心 critical-rules.md 只剩 11 条核心规则），
#   CP-01/02/03/04 的 CRIT 断言改指 CRIT_D；CRIT 保留指向核心。断言语义零改动。
CRIT_D="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
# [2026-12-07 task-satellite-migration-20261207] Rule 80 按 rule-migration-manifest.tsv 迁 authority-ledger；
#   CP-07 的 Rule 80 触点锚改指该卫星规则卷（入口不再承载规则正文）。
CRIT_AUTH="$SKILL_ROOT/../authority-ledger/references/critical-rules-authority.md"
CONFIG="$SKILL_ROOT/config.json"
REGISTRY="$SCRIPT_DIR/selftest-registry.tsv"
SKILL_MD="$SKILL_ROOT/SKILL.md"
HANDOFF="$SKILL_ROOT/templates/session-handoff.md"
POSTTOOLUSE="$SCRIPT_DIR/zcode-posttooluse.sh"

PASS=0
FAIL=0

ok() {
  echo "$1 PASS $2"
  PASS=$((PASS + 1))
}

bad() {
  echo "$1 FAIL $2"
  FAIL=$((FAIL + 1))
}

# CP-01: 六子条锚 critical-rules ^67.[1-6] =6
count=$(grep -cE '^67\.[1-6] ' "$CRIT_D")
if [ "$count" -eq 6 ]; then
  ok "CP-01" "六子条锚=6"
else
  bad "CP-01" "六子条锚=$count≠6"
fi

# CP-02: 主动评估>=2 ∧ 主动优化>=1 于 critical-rules
c1=$(grep -c '主动评估' "$CRIT_D")
c2=$(grep -c '主动优化' "$CRIT_D")
if [ "$c1" -ge 2 ] && [ "$c2" -ge 1 ]; then
  ok "CP-02" "主动评估=$c1≥2 ∧ 主动优化=$c2≥1"
else
  bad "CP-02" "主动评估=$c1 主动优化=$c2"
fi

# CP-03: HEALTHY/PRESSURE/CONFUSED 各>=1 于 critical-rules ∧ hook 文件交叉断言>=1
c1=$(grep -c 'HEALTHY' "$CRIT_D")
c2=$(grep -c 'PRESSURE' "$CRIT_D")
c3=$(grep -c 'CONFUSED' "$CRIT_D")
c4=$(grep -cE 'HEALTHY|PRESSURE|CONFUSED' "$POSTTOOLUSE")
if [ "$c1" -ge 1 ] && [ "$c2" -ge 1 ] && [ "$c3" -ge 1 ] && [ "$c4" -ge 1 ]; then
  ok "CP-03" "HEALTHY=$c1 PRESSURE=$c2 CONFUSED=$c3 hook=$c4≥1"
else
  bad "CP-03" "HEALTHY=$c1 PRESSURE=$c2 CONFUSED=$c3 hook=$c4"
fi

# CP-04: 「不等 Phase complete」语义锚 ∈ critical-rules
if grep -q '不等 Phase complete' "$CRIT_D"; then
  ok "CP-04" "「不等 Phase complete」语义锚存在"
else
  bad "CP-04" "「不等 Phase complete」语义锚缺失"
fi

# CP-05: session-handoff.md 五段标题各=1 ∧ session-catchup>=1 ∧ plan-resume>=1 ∧ 62.1>=1
c1=$(grep -c '^## 1\. 目标锚' "$HANDOFF")
c2=$(grep -c '^## 2\. 已完成与证据' "$HANDOFF")
c3=$(grep -c '^## 3\. 当前断点' "$HANDOFF")
c4=$(grep -c '^## 4\. 未决问题' "$HANDOFF")
c5=$(grep -c '^## 5\. 新会话恢复指令' "$HANDOFF")
c6=$(grep -c 'session-catchup' "$HANDOFF")
c7=$(grep -c 'plan-resume' "$HANDOFF")
c8=$(grep -c '62\.1' "$HANDOFF")
if [ "$c1" -eq 1 ] && [ "$c2" -eq 1 ] && [ "$c3" -eq 1 ] && [ "$c4" -eq 1 ] && [ "$c5" -eq 1 ] && [ "$c6" -ge 1 ] && [ "$c7" -ge 1 ] && [ "$c8" -ge 1 ]; then
  ok "CP-05" "五段各=1 ∧ session-catchup=$c6 ∧ plan-resume=$c7 ∧ 62.1=$c8"
else
  bad "CP-05" "五段=$c1/$c2/$c3/$c4/$c5 catchup=$c6 resume=$c7 62.1=$c8"
fi

# CP-06: bash -n zcode-posttooluse.sh 通过 ∧ TASK_PLANNER_CONTEXT_PRESSURE>=2 ∧ [context-pressure]>=1 ∧ emit 计数=常量基线
# [task-tier-deadzone-fix-20261125] What: emit 基线 13→14（tier 升级 emit 迁入共享库 lib/tier-upgrade-lib.sh）；Why: 断言随单一事实源迁移同步（a865074b 先例）
# hook emit 总数基线=14（原 13 + task-tier-deadzone-fix-20261125：tier_emit() 宿主适配行 + lib source 后 emit 计数净增 1）；变更须同步此常量与注释
emit_expect=14
bash -n "$POSTTOOLUSE" 2>/dev/null
bn_ok=$?
c1=$(grep -c 'TASK_PLANNER_CONTEXT_PRESSURE' "$POSTTOOLUSE")
c2=$(grep -c '\[context-pressure\]' "$POSTTOOLUSE")
emit_now=$(grep -c 'emit ' "$POSTTOOLUSE")
if [ "$bn_ok" -eq 0 ] && [ "$c1" -ge 2 ] && [ "$c2" -ge 1 ] && [ "$emit_now" -eq "$emit_expect" ]; then
  ok "CP-06" "bash -n OK ∧ env=$c1≥2 ∧ [context-pressure]=$c2 ∧ emit=$emit_now==$emit_expect"
else
  bad "CP-06" "bn=$bn_ok env=$c1 cp=$c2 emit=$emit_now/expect=$emit_expect"
fi

# CP-07 [2026-12-07 task-satellite-migration-20261207] 现象: SKILL.md 编号全集串/规则触点随规则正文迁卫星归零
#   （全集锚=0 全集串=0 R69=0 R80=0），CP-07 恒 FAIL｜根因: 入口改为「卫星激活目录」，规则触点分散到卫星卷｜
#   修法: c1=卫星激活目录行数 ≥13（全集覆盖新载体）；c2=「卫星激活目录」节标题 ≥1（全集声明新形态）；
#   c3 纪律行不变；c4 Rule 69 条款锚改指 CRIT_D '### 69'；c5 Rule 80 改指 authority-ledger 规则卷（manifest 80→authority）。
#   断言语义=入口全集载体在位 ∧ Rule 69/80 触点仍可定位，强度不降。
c1=$(grep -cE '^\| [a-z][a-z-]+ \|' "$SKILL_MD")
c2=$(grep -cF '卫星激活目录' "$SKILL_MD")
c3=$(grep -cE '^\| task-discipline \|' "$SKILL_MD")
c4=$(grep -c '^### 69 ' "$CRIT_D")
c5=$(grep -c '^### Rule 80' "$CRIT_AUTH")  # authority 卷标题形态为「### Rule 80（...）」
if [ "$c1" -ge 13 ] && [ "$c2" -ge 1 ] && [ "$c3" -ge 1 ] && [ "$c4" -ge 1 ] && [ "$c5" -ge 1 ]; then
  ok "CP-07" "卫星激活目录=$c1≥13 ∧ 目录节标题=$c2≥1 ∧ 路由表 discipline 行=$c3≥1 ∧ CRIT_D Rule 69=$c4≥1 ∧ CRIT_AUTH Rule 80=$c5≥1"
else
  bad "CP-07" "卫星目录行=$c1(应≥13) 目录标题=$c2 路由行=$c3 CRIT_D-69=$c4 CRIT_AUTH-80=$c5"
fi

# CP-08: registry 含 selftest-context-pressure（并集口径）∧ TAB 4 列
# [2026-10-10 task-v152 合并并集适配] 末行口径→含口径：并行合并后 registry 尾行为其他 selftest 行，
# 末行假设被跨任务打破；修法=含数据行同义断言（grep -q 全表匹配），与 G-07 演进同构。
if grep -q 'selftest-context-pressure' "$REGISTRY"; then
  cols=$(grep 'selftest-context-pressure' "$REGISTRY" | awk -F'\t' '{print NF}' | head -1)
  if [ "$cols" -eq 4 ]; then
    ok "CP-08" "registry 含 selftest-context-pressure ∧ 4 列"
  else
    bad "CP-08" "registry selftest-context-pressure 行列数=$cols≠4"
  fi
else
  bad "CP-08" "registry 不含 selftest-context-pressure"
fi

# CP-09: jq '.properties|length' config.json =$(plan_config_key_count)（P-01 新增 evidence_anchor_enforce 46→47；[task-v184-S2b] 键数 47→53（S1 引号形态级联漏网补齐））
props=$(jq '.properties|length' "$CONFIG" 2>/dev/null)
expect_keys="$(plan_config_key_count)"
if [ "$props" -eq "$expect_keys" ]; then  # [task-v184-S2b] 键数 47→53（S1 引号形态级联漏网补齐）; [task-align-mandatory-step-20261123] 合法新增 align_anchor_enforce 1 键 53→54; [task-skill-step-baseline-20261129] 合法新增 step_baseline_enforce 1 键 54→55
    ok "CP-09" "config properties=$props=$expect_keys"
else
    bad "CP-09" "config properties=$props≠$expect_keys"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS + FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
