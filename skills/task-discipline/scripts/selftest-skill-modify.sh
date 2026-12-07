#!/usr/bin/env bash
# selftest-skill-modify.sh — task-v079: Rule 36 技能修改保守化与功能删除防护静态守护
# 守护（selftest-veto.sh 范式，门控+指针+接线锚，只读不修改任何文件）:
#   SM-01 critical-rules.md 含 '### 36 技能修改保守化与功能删除防护' 标题
#   SM-02 七子条 36.1-36.7 锚齐全（grep -cE '^36\.[1-7] ' = 7）
#   SM-03 36.2 行含 31.3 衔接 + 36.4 行含 D6（合并一条断言）
#   SM-04 config.json skill_modify_enforce: 默认 warn 且 enum 三档（python3 json 校验）
#   SM-05 scripts/check-skill-modify.sh 存在、可执行、bash -n 语法通过
#   SM-06 zcode-pretooluse.sh 含 check-skill-modify 接线调用（grep ≥1）
#   SM-07 check-complete.sh 含 SKILL-MODIFY GATE 锚注释 与 resolve_skill_modify_tier（grep ≥1 各一）
#   SM-08 SKILL.md 联动锚（Rule 36 行 / '| C24 |'）——两段策略（KQ2 裁定）:
#          P4 联动前「存在则校验非空计入 PASS、不存在则打印 SKIP 不计 PASS/FAIL」；
#          P4 完成联动后本断言自动转为实体断言（无需改脚本）
# 7 断言 + SM-08 两子项（SKIP 态不计入统计）; FAIL=0 exit 0, 任一 FAIL exit 1。
# 统计输出 Total/PASS/FAIL，只读，不修改任何文件。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
# [task-v171 纪律域搬迁 2026-10-12] Rule 36（技能修改保守化与功能删除防护）属纪律域，原文已迁至
#   skills/task-discipline/critical-rules-discipline.full.md（核心 critical-rules.md 只剩 11 条核心规则），
#   SM-01..SM-03 的 CRIT 断言改指 CRIT_D；CRIT 保留指向核心。断言语义零改动。
CRIT_D="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
SKILLMD="$CORE_ROOT/SKILL.md"
CONFIG="$CORE_ROOT/config.json"
GUARD="$SKILL_ROOT/scripts/check-skill-modify.sh"
PRETOOL="$SKILL_ROOT/scripts/zcode-pretooluse.sh"
COMPLETE="$CORE_SCRIPTS/check-complete.sh"

PASS=0; FAIL=0; SKIP=0
ok()  { PASS=$((PASS+1)); printf 'SM-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'SM-%s FAIL %s\n' "$1" "$2"; }
skip(){ SKIP=$((SKIP+1)); printf 'SM-%s SKIP %s\n' "$1" "$2"; }

# SM-01
if grep -q '^### 36 ' "$CRIT_D" && grep '^### 36 ' "$CRIT_D" | grep -q '技能修改保守化与功能删除防护'; then ok 01 "36 标题"; else bad 01 "36 标题缺失"; fi
# SM-02
N=$(grep -cE '^36\.[1-7] ' "$CRIT_D"); if [ "$N" -eq 7 ]; then ok 02 "36.1-36.7 七子条锚齐全"; else bad 02 "子条锚计数=$N (期望 7)"; fi
# SM-03
if grep '^36\.2 ' "$CRIT_D" | grep -q '31.3' && grep '^36\.4 ' "$CRIT_D" | grep -q 'D6'; then ok 03 "36.2 衔接 31.3 + 36.4 引 D6"; else bad 03 "36.2/36.4 衔接锚缺失"; fi
# SM-04
if grep -q '"skill_modify_enforce"' "$CONFIG" && python3 -c "
import json,sys
d=json.load(open('$CONFIG'))
k=d['properties']['skill_modify_enforce']
sys.exit(0 if k.get('default')=='warn' and k.get('enum')==['enforce','warn','off'] else 1)" 2>/dev/null; then
  ok 04 "config.json skill_modify_enforce（warn 默认+三档）"
else
  bad 04 "config.json skill_modify_enforce 缺失/默认非 warn"
fi
# SM-05
if [ -f "$GUARD" ] && [ -x "$GUARD" ] && bash -n "$GUARD" 2>/dev/null; then ok 05 "check-skill-modify.sh 存在+可执行+语法"; else bad 05 "check-skill-modify.sh 缺失/不可执行/语法错"; fi
# SM-06
if grep -qc 'check-skill-modify' "$PRETOOL"; then ok 06 "zcode-pretooluse.sh 接线"; else bad 06 "pretooluse 缺 check-skill-modify 接线"; fi
# SM-07
# [2026-12-04 task-gate-fix-20261203-f R2-7] S38-P2 拆分后 SKILL-MODIFY GATE / resolve_skill_modify_tier
#   实现在 lib/cc-main-gates.sh，主文件仅保留 source 接线。锚聚合 check-complete.sh+lib/cc-*.sh，语义不变。
_sm07_src="$(cat "$COMPLETE" "$CORE_SCRIPTS/lib/cc-"*.sh 2>/dev/null)"
if printf '%s' "$_sm07_src" | grep -qc 'SKILL-MODIFY GATE' >/dev/null \
   && printf '%s' "$_sm07_src" | grep -qc 'resolve_skill_modify_tier' >/dev/null; then
  ok 07 "check-complete.sh/lib GATE 锚+tier 函数"
else
  bad 07 "check-complete.sh/lib GATE 锚/tier 函数缺失"
fi
# SM-08 两段策略: 存在则校验非空(计入 PASS)，不存在则 SKIP（不计 FAIL/PASS；P4 联动后自动转实断言）
A=$(grep -c 'Rule 36' "$SKILLMD"); B=$(grep -c '| C24 |' "$SKILLMD")
if [ "$A" -gt 0 ]; then ok 08 "SKILL.md Rule 36 行（P4 联动已实，A=$A B=$B）"; else skip 08 "SKILL.md Rule 36 行缺失（SKIP: P4 联动后自动转实断言, B=$B）"; fi
if [ "$B" -gt 0 ]; then ok 08 "SKILL.md C24 检查项（P4 联动已实, A=$A B=$B）"; else skip 08 "SKILL.md C24 检查项缺失（SKIP: P4 联动后自动转实断言, A=$A）"; fi

# SM-09..SM-12 行为夹具（2026-12-03 task-read-delegation-20261203-rc）
# What: 用临时计划目录经 TASK_PLANNER_SKILL_MODIFY_PLAN_DIR 注入，实跑授权判定。
# Why:  旧实现只认 render 视图反引号 token → 授权恒空，静态断言查不出来；必须行为验证。
TMPD="$(mktemp -d 2>/dev/null)" || TMPD=""
if [ -n "$TMPD" ]; then
  trap 'rm -rf "$TMPD"' EXIT
  mkdir -p "$TMPD/a" "$TMPD/b" "$TMPD/c" "$TMPD/d"
  printf '%s' '{"scope_boundary":{"enabled":true,"include":["skills/task-planner/templates/**"]}}' > "$TMPD/a/plan-state.json"
  printf '%s' '{"scope_boundary":{"enabled":true,"include":["skills/other/**"]}}' > "$TMPD/b/plan-state.json"
  printf '%s\n' '## ⚠️ 执行范围限制' '| true | `skills/task-planner/templates/**` | x | plan+user | t |' > "$TMPD/c/task_plan.md"
  printf '%s' '{"scope_boundary":{"enabled":true,"include":[]}}' > "$TMPD/d/plan-state.json"
  TGT="$CORE_ROOT/templates/task_plan.md"

  TASK_PLANNER_SKILL_MODIFY_PLAN_DIR="$TMPD/a" TASK_PLANNER_SKILL_MODIFY_ENFORCE=enforce \
    bash "$GUARD" pretool "$TGT" >/dev/null 2>&1
  [ "$?" -eq 0 ] && ok 09 "plan-state include glob 命中 → 放行(exit 0)" || bad 09 "plan-state 授权未生效（enforce 应放行）"

  TASK_PLANNER_SKILL_MODIFY_PLAN_DIR="$TMPD/b" TASK_PLANNER_SKILL_MODIFY_ENFORCE=enforce \
    bash "$GUARD" pretool "$TGT" >/dev/null 2>&1
  [ "$?" -eq 2 ] && ok 10 "scope 外目标 → enforce 阻断(exit 2)" || bad 10 "scope 外未阻断（应 exit 2）"

  TASK_PLANNER_SKILL_MODIFY_PLAN_DIR="$TMPD/c" TASK_PLANNER_SKILL_MODIFY_ENFORCE=enforce \
    bash "$GUARD" pretool "$TGT" >/dev/null 2>&1
  [ "$?" -eq 0 ] && ok 11 "legacy 反引号回退仍生效 → 放行(exit 0)" || bad 11 "legacy 回退失效（旧计划会全拦）"

  TASK_PLANNER_SKILL_MODIFY_PLAN_DIR="$TMPD/d" TASK_PLANNER_SKILL_MODIFY_ENFORCE=enforce \
    bash "$GUARD" pretool "$TGT" >/dev/null 2>&1
  [ "$?" -eq 2 ] && ok 12 "空 include 不得过授权 → exit 2" || bad 12 "空 include 被误放行"
else
  bad 09 "mktemp 失败，无法建立行为夹具"
fi

printf 'Total: %d PASS=%d FAIL=%d (SKIP=%d)\n' "$((PASS+FAIL+SKIP))" "$PASS" "$FAIL" "$SKIP"
exit $((FAIL > 0))
