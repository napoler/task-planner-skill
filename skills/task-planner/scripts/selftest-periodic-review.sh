#!/usr/bin/env bash
# selftest-periodic-review.sh — Rule 65 周期性回顾与前后对照静态守护
# task-v142 P3-S1
# 2026-10-08 task-v149 重编号 57→65（Rule 45 注释纪律；v141 撞号合并致条款文本静默丢失，依 :676 先例恢复）
# 断言 ID：PR-01 到 PR-10
# 全 PASS exit 0; 任一 FAIL exit 1
# 只读，不修改任何文件

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
# [task-v171 纪律域搬迁 2026-10-12] Rule 65（周期性回顾与前后对照）属纪律域，原文已迁至
#   skills/task-discipline/critical-rules-discipline.full.md（核心 critical-rules.md 只剩 11 条核心规则），
#   PR-01..PR-05 的 CRIT 断言改指 CRIT_D；CRIT 保留指向核心。断言语义零改动。
CRIT_D="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
CONFIG="$SKILL_ROOT/config.json"
REGISTRY="$SCRIPT_DIR/selftest-registry.tsv"
SKILL_MD="$SKILL_ROOT/SKILL.md"
PERIODIC_REVIEW="$SCRIPT_DIR/periodic-review.sh"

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

# PR-01: Rule 65 条款存在
if grep -q '^### 65 ' "$CRIT_D"; then
  ok "PR-01" "Rule 65 条款存在"
else
  bad "PR-01" "Rule 65 条款缺失"
fi

# PR-02: Rule 65 含触发时机
if grep -q '触发时机' "$CRIT_D"; then
  ok "PR-02" "Rule 65 含触发时机"
else
  bad "PR-02" "Rule 65 触发时机缺失"
fi

# PR-03: Rule 65 含前后对照检查维度
if grep -q '前后对照' "$CRIT_D"; then
  ok "PR-03" "Rule 65 含前后对照检查维度"
else
  bad "PR-03" "Rule 65 前后对照检查维度缺失"
fi

# PR-04: Rule 65 含自动纠正机制
if grep -q '自动纠正' "$CRIT_D"; then
  ok "PR-04" "Rule 65 含自动纠正机制"
else
  bad "PR-04" "Rule 65 自动纠正机制缺失"
fi

# PR-05: Rule 65 含开关键
if grep -q 'periodic_review_enforce' "$CRIT_D"; then
  ok "PR-05" "Rule 65 含开关键"
else
  bad "PR-05" "Rule 65 开关键缺失"
fi

# PR-06: periodic-review.sh 存在且可执行
if [ -x "$PERIODIC_REVIEW" ]; then
  ok "PR-06" "periodic-review.sh 存在且可执行"
else
  bad "PR-06" "periodic-review.sh 缺失或不可执行"
fi

# PR-07: config.json 有 periodic_review_enforce 键
if jq -e '.properties.periodic_review_enforce' "$CONFIG" >/dev/null 2>&1; then
  ok "PR-07" "config.json 有 periodic_review_enforce 键"
else
  bad "PR-07" "config.json periodic_review_enforce 键缺失"
fi

# PR-08: config.json 有 periodic_review_interval_calls 键
if jq -e '.properties.periodic_review_interval_calls' "$CONFIG" >/dev/null 2>&1; then
  ok "PR-08" "config.json 有 periodic_review_interval_calls 键"
else
  bad "PR-08" "config.json periodic_review_interval_calls 键缺失"
fi

# PR-09: selftest-registry.tsv 有注册
if grep -q 'selftest-periodic-review.sh' "$REGISTRY"; then
  ok "PR-09" "selftest-registry.tsv 有注册"
else
  bad "PR-09" "selftest-registry.tsv 注册缺失"
fi

# PR-10 [task-v171 核心瘦身] SKILL.md Rule 65 消费面：C39 合规行随瘦身移除 → 3f 周期性三文件对照行 Rule 65.4 锚
#   现象：SKILL.md 瘦身后合规清单 C39 行（Rule 65 周期性回顾合规项）随清单表退役，'C39' 命中=0，PR-10 恒 FAIL。
#   根因：Rule 65 属纪律域；瘦身后 SKILL 侧消费点=Phase 执行循环 3f「周期性三文件对照」行（含 Rule 65.4 corrected 回错误步引措）。
#   修法：改断言 SKILL.md 含 'Rule 65' ≥1（3f 行为锚），合规面语义由该执行循环行承载。
# [2026-11-28 FIX-2 R1 重指向（SKILL 瘦身迁移）] 3f 行随 SKILL.md 瘦身迁至 plan-workflow-details.md，断言改指该文件。
PWD_REF="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path plan-workflow-details)"
if grep -q 'Rule 65' "$PWD_REF"; then
  ok "PR-10" "plan-workflow-details.md 含 Rule 65 消费面（3f 周期性三文件对照行；C39 合规行瘦身后由 plan-workflow-details 承载）"
else
  bad "PR-10" "plan-workflow-details.md Rule 65 消费面缺失"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS + FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
