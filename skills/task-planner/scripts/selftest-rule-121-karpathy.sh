#!/usr/bin/env bash
# selftest-rule-121-karpathy.sh — Rule 121 编码行为六原则（Karpathy 六原则升格）静态守护
#
# [2026-12-07 task-satellite-migration-20261207 收尾修复]
# What: 断言对象从**已删除的核心规则卷**（references/critical-rules.md + critical-rules-part05..08.md）改为
#   ① 核心保留的方法论面 `SKILL.md`（TOP0 编码行为六原则）② 卫星规则卷 union
#   （`rules-lookup.sh path critical-rules`，即全库 skills/*/references/critical-rules-*.md 拼接视图；
#   Rule 121 正文已迁 skills/task-discipline/references/critical-rules-discipline-part13.md）。
# Why: 核心规则卷按域删除后旧硬编码路径恒报「No such file or directory」并产生 14 条假 FAIL；语义守护面
#   不变（六原则条款在位 + SKILL TOP0 仲裁 + 纪元同步 + mutation 负控制），只把读取入口换成迁移后的真实载体。
#   编号 R121-01..17 保留，兼容既有调用/报告口径；06/07/09/10/11/12/14/16 的断言对象随迁（逐条注释说明）。
#
#   R121-01 卫星规则卷 union 含 `#### Rule 121` 段标题
#   R121-02 121.1-121.7 七子条各在位
#   R121-03 121.2 含关键词「扩展点」
#   R121-04 121.4 含关键词「无成功标准不得开工」
#   R121-05 121.5 含关键词「未完成项与风险」
#   R121-06 Rule 121 有明确归属卷（task-discipline Part13 存在）且在 union 可检索
#   R121-07 SKILL.md 排序：TOP0 标题行 <「方法论引导」标题行（TOP0 优先于方法论细节）
#   R121-08 SKILL.md 同时满足 ①含 TOP0 ②含 `唯一执行引擎` ③含 `planctl.py`；TOP0 行号 < 唯一执行引擎 行号
#   R121-09 SKILL.md TOP0 区块（从含 TOP0 的标题行到下一个 ^## 前，≤12 行）含 `冲突` 与 `以本六原则为准`
#   R121-10 plan-constants.sh PLAN_EPOCH_MAX == union 最大 Rule 编号（动态，消除写死漂移）
#   R121-11 核心 references/ 已无 critical-rules*.md 卷（迁移边界负断言，防核心镜像回潮）
#   R121-12 卫星规则卷最大规则编号 == PLAN_EPOCH_MAX（无越界编号）
#   R121-13 config.json properties 键数==55（source plan-constants.sh；jq 缺失 SKIPPED）
#   R121-14 Rule 121 与后继编号 122 均可在卫星规则卷检索（编号连续性）
#   R121-15 mutation 负控制：SKILL.md 副本 `唯一执行引擎`→`唯一执行_变异` 后 R121-08 必须 FAIL
#   R121-16 一致性断言：121.6 含 `六原则作为整体优先` + `唯一例外`；SKILL TOP0 区块含 `以本六原则为准` + `唯一例外`
#   R121-17 mutation 负控制：121.6 副本 `六原则作为整体优先`→`部分优先` 后 R121-16 逻辑必须 FAIL
#
# 全 PASS exit 0；任一 FAIL exit 1。只读，不修改任何文件。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"

SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# [2026-12-07] What: 规则正文读取入口=卫星规则卷 union（core rules-lookup.sh 兼容壳转发至 task-discipline）；
#   Why: 核心 references/critical-rules*.md 已按域删除，union 是迁移后唯一的全规则视图。
RULES_UNION="$(bash "$SCRIPT_DIR/rules-lookup.sh" path critical-rules)"
# [2026-12-07] What: Rule 121 归属卷（task-discipline Part13）；Why: R121-06 需验证规则有明确归宿，而非仅 union 命中。
DISC_VOL="$SKILL_ROOT/../task-discipline/references/critical-rules-discipline-part13.md"
PLAN_CONST="$SCRIPT_DIR/plan-constants.sh"
SKILL_MD="$SKILL_ROOT/SKILL.md"
CONFIG_JSON="$SKILL_ROOT/config.json"

PASS=0
FAIL=0
ok()  { PASS=$((PASS+1)); printf 'R121-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'R121-%s FAIL %s\n' "$1" "$2"; }

# 提取 TOP0 区块：从含 TOP0 的 ## 标题行到下一个 ^## 标题行之前（不含下一标题）
extract_top0_block() {
  local src="$1" dst="$2"
  awk '
    /^## .*TOP0/ && !found { found=1; print; next }
    found && /^## / { exit }
    found { print }
  ' "$src" > "$dst"
}

# 提取「规则定义标题」编号：### Rule N / ### N / #### Rule N 三形态（卫星现有形态）
rule_numbers() {
  grep -hoE '^#{2,4}[[:space:]]+(Rule[[:space:]]+)?[0-9]+' "$1" 2>/dev/null \
    | grep -oE '[0-9]+$'
}

# R121-01
if [ -f "$RULES_UNION" ] && grep -qE '^#### Rule 121 ' "$RULES_UNION"; then
  ok 01 "卫星规则卷 union 含 Rule 121 段标题"
else
  bad 01 "卫星规则卷 union 缺少 Rule 121 段标题"
fi

# R121-02
missing_sub=()
for n in 1 2 3 4 5 6 7; do
  if ! grep -qE "^- \\*\\*121\\.${n} " "$RULES_UNION" 2>/dev/null; then
    missing_sub+=("121.${n}")
  fi
done
if [ "${#missing_sub[@]}" -eq 0 ]; then
  ok 02 "121.1-121.7 七子条各在位"
else
  bad 02 "缺失子条: ${missing_sub[*]}"
fi

# R121-03
if awk '/^- \*\*121\.2 /{print; exit}' "$RULES_UNION" 2>/dev/null | grep -q '扩展点'; then
  ok 03 "121.2 含关键词「扩展点」"
else
  bad 03 "121.2 行缺少关键词「扩展点」"
fi

# R121-04
if awk '/^- \*\*121\.4 /{print; exit}' "$RULES_UNION" 2>/dev/null | grep -q '无成功标准不得开工'; then
  ok 04 "121.4 含关键词「无成功标准不得开工」"
else
  bad 04 "121.4 行缺少关键词「无成功标准不得开工」"
fi

# R121-05
if awk '/^- \*\*121\.5 /{print; exit}' "$RULES_UNION" 2>/dev/null | grep -q '未完成项与风险'; then
  ok 05 "121.5 含关键词「未完成项与风险」"
else
  bad 05 "121.5 行缺少关键词「未完成项与风险」"
fi

# R121-06（原：核心 critical-rules.md 索引含 Rule 121）
# [2026-12-07] What: 改为「归属卷存在 + union 可检索」双条件；Why: 核心索引已删，规则归宿由卫星卷承担，
#   仅 union 命中可能来自任何卷，须同时确认归属卷在案，守住「规则有家」语义。
if [ -f "$DISC_VOL" ] && grep -q 'Rule 121' "$RULES_UNION" 2>/dev/null; then
  ok 06 "Rule 121 归属卷在案且 union 可检索"
else
  bad 06 "Rule 121 归属卷缺失或 union 不可检索（$DISC_VOL）"
fi

# R121-07（原：TOP0 标题行 < 第一个 `- Rule 1 ` 行）
# [2026-12-07] What: 改为 SKILL.md 内 TOP0 标题行 <「方法论引导」标题行；Why: 编号规则索引已从核心退役，
#   「TOP0 排序优先」的可验证载体=TOP0 标题先于方法论细节出现（原排序意图保留，锚点换成仍存在的方法论面）。
top0_ln7="$(grep -n '^## .*TOP0' "$SKILL_MD" 2>/dev/null | head -1 | cut -d: -f1 || true)"
meth_ln7="$(grep -n '^## 方法论引导' "$SKILL_MD" 2>/dev/null | head -1 | cut -d: -f1 || true)"
if [ -n "$top0_ln7" ] && [ -n "$meth_ln7" ]; then
  if [ "$top0_ln7" -lt "$meth_ln7" ]; then
    ok 07 "SKILL.md TOP0 行号($top0_ln7) < 方法论引导 行号($meth_ln7)（排序断言）"
  else
    bad 07 "SKILL.md TOP0 行号($top0_ln7) 不小于 方法论引导 行号($meth_ln7)"
  fi
else
  bad 07 "无法定位 SKILL.md TOP0 或 方法论引导 标题（top0=${top0_ln7:-none}, meth=${meth_ln7:-none}）"
fi

# R121-08: SKILL.md 同时满足 ①含 TOP0 ②含 `唯一执行引擎` ③含 `planctl.py`；任一缺失→FAIL
check_r121_08() {
  local src="$1"
  local top0_ln2 eng_ln
  top0_ln2="$(grep -n 'TOP0' "$src" | head -1 | cut -d: -f1 || true)"
  eng_ln="$(grep -n '唯一执行引擎' "$src" | head -1 | cut -d: -f1 || true)"
  [ -n "$top0_ln2" ] || return 1
  [ -n "$eng_ln" ] || return 1
  grep -q 'planctl\.py' "$src" || return 1
  [ "$top0_ln2" -lt "$eng_ln" ] || return 1
  return 0
}

if [ -f "$SKILL_MD" ]; then
  top0_ln2="$(grep -n 'TOP0' "$SKILL_MD" | head -1 | cut -d: -f1 || true)"
  eng_ln="$(grep -n '唯一执行引擎' "$SKILL_MD" | head -1 | cut -d: -f1 || true)"
  has_planctl=0
  grep -q 'planctl\.py' "$SKILL_MD" && has_planctl=1
  if [ -z "$top0_ln2" ]; then
    bad 08 "SKILL.md 未找到 TOP0"
  elif [ -z "$eng_ln" ]; then
    bad 08 "SKILL.md 缺少「唯一执行引擎」字样"
  elif [ "$has_planctl" -ne 1 ]; then
    bad 08 "SKILL.md 缺少「planctl.py」字样"
  elif [ "$top0_ln2" -lt "$eng_ln" ]; then
    ok 08 "SKILL.md TOP0 行号($top0_ln2) < 唯一执行引擎 行号($eng_ln)，且含 planctl.py"
  else
    bad 08 "SKILL.md TOP0 行号($top0_ln2) 不小于 唯一执行引擎 行号($eng_ln)"
  fi
else
  bad 08 "SKILL.md 不存在"
fi

# R121-09（原：从核心 critical-rules.md 提取 TOP0 区块）
# [2026-12-07] What: 改为从 SKILL.md 提取；Why: TOP0 区块的权威落点已收敛到 SKILL.md（核心规则卷删除后
#   不再有第二份 TOP0 区块），断言语义（区块存在 / ≤12 行 / 含冲突仲裁关键词）零改动。
if [ -f "$SKILL_MD" ]; then
  tmpblk9="$(mktemp)"
  extract_top0_block "$SKILL_MD" "$tmpblk9"
  lc9="$(wc -l < "$tmpblk9" | tr -d ' ')"
  if [ "${lc9:-0}" -eq 0 ]; then
    rm -f "$tmpblk9"
    bad 09 "未能从 SKILL.md 提取 TOP0 区块"
  elif [ "${lc9:-0}" -gt 12 ]; then
    rm -f "$tmpblk9"
    bad 09 "TOP0 区块行数=${lc9} > 12（疑似提取过宽）"
  elif grep -q '冲突' "$tmpblk9" && grep -q '以本六原则为准' "$tmpblk9"; then
    rm -f "$tmpblk9"
    ok 09 "TOP0 区块(${lc9}行) 含冲突仲裁关键词（冲突 + 以本六原则为准）"
  else
    rm -f "$tmpblk9"
    bad 09 "TOP0 区块缺少冲突仲裁关键词（需同时包含「冲突」与「以本六原则为准」）"
  fi
else
  bad 09 "SKILL.md 不存在，无法检查冲突仲裁关键词"
fi

# R121-10（原：扫描核心 part05-08 四卷）
# [2026-12-07] What: 改为扫描卫星规则卷 union 的最大 Rule 编号；Why: 纪元同步判据不变（纪元值必须等于现存
#   最大规则编号），只是最大值来源换成迁移后的全库规则语料。
_epoch_val="$(grep -E '^PLAN_EPOCH_MAX=' "$PLAN_CONST" | head -1 | cut -d= -f2)"
_max_rule="$(rule_numbers "$RULES_UNION" | sort -n | tail -1)"
if [ -n "$_epoch_val" ] && [ -n "$_max_rule" ] && [ "$_epoch_val" = "$_max_rule" ]; then
  ok 10 "plan-constants.sh PLAN_EPOCH_MAX($_epoch_val) 与卫星规则卷最大 Rule($_max_rule) 同步"
else
  bad 10 "plan-constants.sh PLAN_EPOCH_MAX($_epoch_val) 与卫星规则卷最大 Rule($_max_rule) 脱同步"
fi

# R121-11（原：SKILL.md 含纪元字面 1-${PLAN_EPOCH_MAX}）
# [2026-12-07] What: 改为「核心 references/ 零 critical-rules*.md 卷」负断言；Why: 核心 SKILL.md 已无编号规则
#   （纪元字面随索引退役，原断言失去对象），而迁移边界本身需要机器守护——防核心规则卷/镜像副本回潮（Rule 82）。
_core_vols="$(ls "$SKILL_ROOT"/references/critical-rules*.md 2>/dev/null | wc -l | tr -d ' ')"
if [ "${_core_vols:-0}" -eq 0 ]; then
  ok 11 "核心 references/ 已无 critical-rules*.md 卷（迁移边界成立）"
else
  bad 11 "核心 references/ 仍存在 ${_core_vols} 个 critical-rules*.md 卷（迁移边界被破坏/镜像回潮）"
fi

# R121-12（原：核心分卷集合末尾 Rule 编号 == PLAN_EPOCH_MAX）
# [2026-12-07] What: 改为「全部卫星规则卷最大编号 == PLAN_EPOCH_MAX」；Why: 等价的纪元越界断言，覆盖面从核心
#   四卷扩到全库卫星卷（任一卫星写入超纪元编号即 FAIL）。
_all_max="$(for f in "$SKILL_ROOT"/../*/references/critical-rules-*.md; do [ -f "$f" ] && rule_numbers "$f"; done | sort -n | tail -1)"
if [ -n "$_all_max" ] && [ "$_all_max" = "$PLAN_EPOCH_MAX" ]; then
  ok 12 "卫星规则卷最大编号为 ${_all_max}（=PLAN_EPOCH_MAX，无越界编号）"
else
  bad 12 "卫星规则卷最大编号为 ${_all_max:-unknown}，非 PLAN_EPOCH_MAX=${PLAN_EPOCH_MAX}"
fi

# R121-13: config.json keys == 55
if command -v jq >/dev/null 2>&1; then
  keys="$(jq '.properties | length' "$CONFIG_JSON" 2>/dev/null || true)"
  if [ "$keys" = "55" ]; then
    ok 13 "config.json properties 键数为 55（与 plan-constants.sh 一致）"
  else
    bad 13 "config.json properties 键数=$keys（期望 55）"
  fi
else
  printf 'R121-13 SKIPPED jq 缺失，无法校验 config.json 键数\n'
fi

# R121-14（原：part06 内 Rule 121 之后仅允许顺延 122+）
# [2026-12-07] What: 改为「121 与其后继编号 122 均可在卫星规则卷检索」；Why: union 按文件拼接而非按编号排序，
#   原「物理行序顺延」假设在 union 上不成立；保留的语义=编号连续性（121 的下一号 122 未丢），不依赖行序。
if grep -qE '^#### Rule 121 ' "$RULES_UNION" 2>/dev/null && grep -q 'Rule 122' "$RULES_UNION" 2>/dev/null; then
  ok 14 "编号连续性：Rule 121 与后继 Rule 122 均在卫星规则卷可检索"
else
  bad 14 "编号连续性：Rule 121 或后继 Rule 122 在卫星规则卷缺失"
fi

# R121-15: mutation 负控制 — SKILL.md 副本将 `唯一执行引擎`→`唯一执行_变异` 后 R121-08 必须 FAIL；原文件必须 PASS
if [ -f "$SKILL_MD" ]; then
  mut_skill="$(mktemp)"
  sed 's/唯一执行引擎/唯一执行_变异/g' "$SKILL_MD" > "$mut_skill"
  if check_r121_08 "$mut_skill"; then
    rm -f "$mut_skill"
    bad 15 "mutation 负控制失败：唯一执行引擎→唯一执行_变异 后 check_r121_08 仍 PASS（断言不敏感）"
  else
    rm -f "$mut_skill"
    if check_r121_08 "$SKILL_MD"; then
      ok 15 "mutation 负控制通过：唯一执行引擎→唯一执行_变异 后 FAIL，原文件 PASS（负控制真实翻转）"
    else
      bad 15 "mutation 负控制异常：原文件 check_r121_08 未通过 PASS"
    fi
  fi
else
  bad 15 "SKILL.md 不存在，无法执行 mutation 负控制"
fi

# R121-16: 一致性断言 — 121.6 含 `六原则作为整体优先` 与 `唯一例外`；TOP0 区块含 `以本六原则为准` 与 `唯一例外`
# [2026-12-07] 第二参由核心 critical-rules.md 改为 SKILL.md（TOP0 区块唯一落点）。
check_r121_16() {
  local rules_src="$1" skill_src="$2"
  local rule_1216_line
  rule_1216_line="$(awk '/^- \*\*121\.6 /{print; exit}' "$rules_src")"
  [ -n "$rule_1216_line" ] || return 1
  printf '%s\n' "$rule_1216_line" | grep -q '六原则作为整体优先' || return 1
  printf '%s\n' "$rule_1216_line" | grep -q '唯一例外' || return 1
  local tmpblk16
  tmpblk16="$(mktemp)"
  extract_top0_block "$skill_src" "$tmpblk16"
  local ok16=1
  if [ ! -s "$tmpblk16" ]; then ok16=0; fi
  if ! grep -q '以本六原则为准' "$tmpblk16"; then ok16=0; fi
  if ! grep -q '唯一例外' "$tmpblk16"; then ok16=0; fi
  rm -f "$tmpblk16"
  [ "$ok16" -eq 1 ]
}

if [ -f "$RULES_UNION" ] && [ -f "$SKILL_MD" ]; then
  if check_r121_16 "$RULES_UNION" "$SKILL_MD"; then
    ok 16 "121.6 与 TOP0 仲裁口径一致（六原则作为整体优先+唯一例外 / 以本六原则为准+唯一例外）"
  else
    bad 16 "121.6 与 TOP0 仲裁口径不一致或缺关键字"
  fi
else
  bad 16 "卫星规则卷 union 或 SKILL.md 不存在，无法检查一致性"
fi

# R121-17: mutation 负控制 — 121.6 副本中 `六原则作为整体优先`→`部分优先` 后 R121-16 逻辑必须 FAIL（/tmp 副本，不改原文件）
if [ -f "$RULES_UNION" ] && [ -f "$SKILL_MD" ]; then
  mut_union="$(mktemp /tmp/r121-union-mut.XXXXXX.md)"
  sed 's/六原则作为整体优先/部分优先/g' "$RULES_UNION" > "$mut_union"
  if check_r121_16 "$mut_union" "$SKILL_MD"; then
    rm -f "$mut_union"
    bad 17 "mutation 负控制失败：六原则作为整体优先→部分优先 后 R121-16 仍 PASS（断言不敏感）"
  else
    rm -f "$mut_union"
    if check_r121_16 "$RULES_UNION" "$SKILL_MD"; then
      ok 17 "mutation 负控制通过：六原则作为整体优先→部分优先 后 FAIL，原文件 PASS"
    else
      bad 17 "mutation 负控制异常：原文件 R121-16 未通过 PASS"
    fi
  fi
else
  bad 17 "卫星规则卷 union 或 SKILL.md 不存在，无法执行 mutation 负控制"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
