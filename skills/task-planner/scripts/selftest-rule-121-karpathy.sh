#!/usr/bin/env bash
# selftest-rule-121-karpathy.sh — Rule 121 编码行为六原则（Karpathy 六原则升格）静态守护
# 守护定位：防条款误删/半截落地/索引漂移/纪元漂移/未授权新 config 键的静态锚，断言对象=权威源文件，只读零副作用。
#   R121-01 part06 含 Rule 121 段标题（^#### Rule 121）
#   R121-02 121.1-121.7 七子条各在位
#   R121-03 121.2 含关键词「扩展点」
#   R121-04 121.4 含关键词「无成功标准不得开工」
#   R121-05 121.5 含关键词「未完成项与风险」
#   R121-06 critical-rules.md 索引含 `Rule 121`
#   R121-07 critical-rules.md 含 `TOP0 第一原则` 标题，且该标题行号 < 第一个 `- Rule 1 ` 行号（排序断言）
#   R121-08 SKILL.md 同时满足 ①含 TOP0 ②含 `唯一执行引擎` ③含 `planctl.py`；任一缺失→FAIL；TOP0 行号 < `唯一执行引擎` 行号
#   R121-09 TOP0 区块（从含 TOP0 的标题行到下一个 ^## 前的最小闭合区间，≤12行）内同时含 `冲突` 与 `以本六原则为准`
#   R121-10 plan-constants.sh PLAN_EPOCH_MAX=126（纪元随 Rule 126 顺延）
#   R121-11 SKILL.md 纪元字面 `1-${PLAN_EPOCH_MAX}` >= 1（动态读取，消除写死漂移）
#   R121-12 负断言：四卷分卷集合(part05-08)中最大 #### Rule 编号 == PLAN_EPOCH_MAX（动态读取，当前 126）
#   R121-13 负断言：config.json properties 键数==55（source plan-constants.sh；jq 缺失 SKIPPED）
#   R121-14 part06 以 `#### Rule 121` 开头的段落存在，其后仅允许顺延规则（122+）
#   R121-15 mutation 负控制：SKILL.md 副本将 `唯一执行引擎`→`唯一执行_变异` 后 R121-08 断言必须 FAIL；原文件必须 PASS（负控制真实翻转）
#   R121-16 一致性断言：121.6 含 `六原则作为整体优先` 与 `唯一例外`；TOP0 区块含 `以本六原则为准` 与 `唯一例外`；两者同时成立才 PASS
#   R121-17 mutation 负控制：121.6 副本中 `六原则作为整体优先`→`部分优先` 后 R121-16 逻辑必须 FAIL；原文件必须 PASS（/tmp 副本，不改原文件）
#
# 全 PASS exit 0；任一 FAIL exit 1。只读，不修改任何文件。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"

SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PART05="$SKILL_ROOT/references/critical-rules-part05.md"
# [2026-12-06 skill-fix-audit] What: Rule 121 迁 part06，纪元最大值须扫四卷全集；Why: 原单卷假设在 S92 切分后失效。
PART06="$SKILL_ROOT/references/critical-rules-part06.md"
ALL_PARTS="$PART05 $PART06 $SKILL_ROOT/references/critical-rules-part07.md $SKILL_ROOT/references/critical-rules-part08.md"
CR_MD="$SKILL_ROOT/references/critical-rules.md"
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

# TOP0 区块断言：区块存在、行数<=12、含 冲突 + 以本六原则为准
check_top0_block() {
  local src="$1"
  local tmpblk lc ok_flag
  tmpblk="$(mktemp)"
  extract_top0_block "$src" "$tmpblk"
  lc="$(wc -l < "$tmpblk" | tr -d ' ')"
  ok_flag=1
  if [ "${lc:-0}" -eq 0 ] || [ "${lc:-0}" -gt 12 ]; then
    ok_flag=0
  fi
  if ! grep -q '冲突' "$tmpblk"; then
    ok_flag=0
  fi
  if ! grep -q '以本六原则为准' "$tmpblk"; then
    ok_flag=0
  fi
  rm -f "$tmpblk"
  [ "$ok_flag" -eq 1 ]
}

# R121-01
if grep -qE '^#### Rule 121 ' "$PART06"; then
  ok 01 "part06 含 Rule 121 段标题"
else
  bad 01 "part06 缺少 Rule 121 段标题"
fi

# R121-02
missing_sub=()
for n in 1 2 3 4 5 6 7; do
  if ! grep -qE "^- \\*\\*121\\.${n} " "$PART06"; then
    missing_sub+=("121.${n}")
  fi
done
if [ "${#missing_sub[@]}" -eq 0 ]; then
  ok 02 "121.1-121.7 七子条各在位"
else
  bad 02 "缺失子条: ${missing_sub[*]}"
fi

# R121-03
if awk '/^- \*\*121\.2 /{print; exit}' "$PART06" | grep -q '扩展点'; then
  ok 03 "121.2 含关键词「扩展点」"
else
  bad 03 "121.2 行缺少关键词「扩展点」"
fi

# R121-04
if awk '/^- \*\*121\.4 /{print; exit}' "$PART06" | grep -q '无成功标准不得开工'; then
  ok 04 "121.4 含关键词「无成功标准不得开工」"
else
  bad 04 "121.4 行缺少关键词「无成功标准不得开工」"
fi

# R121-05
if awk '/^- \*\*121\.5 /{print; exit}' "$PART06" | grep -q '未完成项与风险'; then
  ok 05 "121.5 含关键词「未完成项与风险」"
else
  bad 05 "121.5 行缺少关键词「未完成项与风险」"
fi

# R121-06
if grep -qE 'Rule 121' "$CR_MD"; then
  ok 06 "critical-rules.md 索引含 Rule 121"
else
  bad 06 "critical-rules.md 索引缺少 Rule 121"
fi

# R121-07: TOP0 第一原则 标题行号 < 第一个 "- Rule 1 " 行号
if [ -f "$CR_MD" ]; then
  top0_ln="$(grep -n 'TOP0 第一原则' "$CR_MD" | head -1 | cut -d: -f1 || true)"
  rule1_ln="$(grep -n '^- Rule 1 ' "$CR_MD" | head -1 | cut -d: -f1 || true)"
  if [ -n "$top0_ln" ] && [ -n "$rule1_ln" ]; then
    if [ "$top0_ln" -lt "$rule1_ln" ]; then
      ok 07 "TOP0 行号($top0_ln) < Rule 1 行号($rule1_ln)（排序断言）"
    else
      bad 07 "TOP0 行号($top0_ln) 不小于 Rule 1 行号($rule1_ln)"
    fi
  else
    bad 07 "无法定位 TOP0 或 Rule 1 行号（top0=${top0_ln:-none}, rule1=${rule1_ln:-none}）"
  fi
else
  bad 07 "critical-rules.md 不存在"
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

# R121-09: TOP0 区块（最小闭合区间，≤12行）内含 冲突 + 以本六原则为准
if [ -f "$CR_MD" ]; then
  tmpblk9="$(mktemp)"
  extract_top0_block "$CR_MD" "$tmpblk9"
  lc9="$(wc -l < "$tmpblk9" | tr -d ' ')"
  if [ "${lc9:-0}" -eq 0 ]; then
    rm -f "$tmpblk9"
    bad 09 "未能从 critical-rules.md 提取 TOP0 区块"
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
  bad 09 "critical-rules.md 不存在，无法检查冲突仲裁关键词"
fi

# R121-10
# [2026-12-06 task-solution-card-gate-20261206] What: 期望值从写死 126 改为动态同步判（PLAN_EPOCH_MAX ==
#   四卷分卷集合(part05-08)最大 #### Rule 号，与 R121-12 同款）；Why: 127-131 五次落地均未回填本断言（欠账轨迹 125→126 后停更）
#   造成长期误报，动态化后随纪元自动顺延，漂移类根除，越界/脱同步值仍 FAIL。
_epoch_val="$(grep -E '^PLAN_EPOCH_MAX=' "$PLAN_CONST" | head -1 | cut -d= -f2)"
_max_rule="$(grep -hoE '^#### Rule [0-9]+' $ALL_PARTS | grep -oE '[0-9]+$' | sort -n | tail -1)"
if [ -n "$_epoch_val" ] && [ -n "$_max_rule" ] && [ "$_epoch_val" = "$_max_rule" ] ; then
  ok 10 "plan-constants.sh PLAN_EPOCH_MAX($_epoch_val) 与 分卷集合最大 Rule($_max_rule) 同步"
else
  bad 10 "plan-constants.sh PLAN_EPOCH_MAX($_epoch_val) 与 分卷集合最大 Rule($_max_rule) 脱同步"
fi

# R121-11
# [2026-12-03 task-analysis-delegation-20261203] What: 纪元字面检查从写死 1-125 改为动态读取 1-${PLAN_EPOCH_MAX}；
#   Why: Rule 126 落地后写死旧字面导致 SKILL.md 已同步仍 FAIL（假阴性）；动态化后随 plan-constants.sh 顺延，
#   旧纪元残留（如仅 1-125）不等于当前纪元，仍 FAIL（保留漂移检出力）。
if [ -f "$SKILL_MD" ]; then
  epoch_literal="1-${PLAN_EPOCH_MAX}"
  cnt_epoch="$(grep -oF "$epoch_literal" "$SKILL_MD" | wc -l | tr -d ' ')"
  if [ "${cnt_epoch:-0}" -ge 1 ]; then
    ok 11 "SKILL.md 含纪元字面 ${epoch_literal}（出现 ${cnt_epoch} 次，>=1）"
  else
    bad 11 "SKILL.md 未发现纪元字面 ${epoch_literal}（PLAN_EPOCH_MAX=${PLAN_EPOCH_MAX}）"
  fi
else
  bad 11 "SKILL.md 不存在"
fi

# R121-12: part05 中最大 #### Rule 编号 = 当前纪元（PLAN_EPOCH_MAX；Rule 122 起不再固定 121）
# [2026-12-03 task-analysis-delegation-20261203] What: 移除过期的 ${PLAN_EPOCH_MAX:-125} 回退，直接比较 source 进来的 $PLAN_EPOCH_MAX；
#   Why: Rule 126 落地后旧回退值 125 会误导判据；仍逐字比对末尾编号，越界编号继续 FAIL；set -u 下常量缺失即报错，不静默放行。
if [ -f "$PART06" ]; then
  last_rule_line="$(grep -hE '^#### Rule [0-9]+ ' $ALL_PARTS | tail -1 || true)"
  if [ -n "$last_rule_line" ]; then
    last_num="$(printf '%s\n' "$last_rule_line" | grep -oE '#### Rule [0-9]+' | grep -oE '[0-9]+' | tail -1 || true)"
    if [ "$last_num" = "$PLAN_EPOCH_MAX" ]; then
      # [2026-12-03 task-stop-causes-20261203] 纪元随 Rule 125 顺延
      ok 12 "分卷集合末尾 #### Rule 编号为 ${last_num}（=PLAN_EPOCH_MAX，无更大编号规则）"
    else
      bad 12 "分卷集合末尾 #### Rule 编号为 ${last_num:-unknown}，非 PLAN_EPOCH_MAX=${PLAN_EPOCH_MAX}"
    fi
  else
    bad 12 "分卷集合未找到任何 #### Rule 标题"
  fi
else
  bad 12 "分卷集合不存在"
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

# R121-14: structural check - Rule 121 存在；其后仅允许顺延纪元规则（Rule 122+），不得回退或跳号
if grep -qE '^#### Rule 121 ' "$PART06"; then
  after_121="$(awk '/^#### Rule 121 /{found=1; next} found && /^#### Rule /{print $3; exit}' "$PART06")"
  if [ -z "$after_121" ] || [ "$after_121" = "122" ]; then
    ok 14 "结构检查：Rule 121 之后仅顺延规则（${after_121:-无}），无回退/跳号"
  else
    bad 14 "结构检查：Rule 121 之后出现非顺延 #### Rule ${after_121}"
  fi
else
  bad 14 "结构检查：未找到 Rule 121 标题"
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

# R121-16: 一致性断言 — 121.6 含 `六原则作为整体优先` 与 `唯一例外`；TOP0 区块含 `以本六原则为准` 与 `唯一例外`；两者同时成立才 PASS
check_r121_16() {
  local part06="$1" cr_md="$2"
  local rule_1216_line
  rule_1216_line="$(awk '/^- \*\*121\.6 /{print; exit}' "$part06")"
  [ -n "$rule_1216_line" ] || return 1
  printf '%s\n' "$rule_1216_line" | grep -q '六原则作为整体优先' || return 1
  printf '%s\n' "$rule_1216_line" | grep -q '唯一例外' || return 1
  local tmpblk16
  tmpblk16="$(mktemp)"
  extract_top0_block "$cr_md" "$tmpblk16"
  local ok16=1
  if [ ! -s "$tmpblk16" ]; then ok16=0; fi
  if ! grep -q '以本六原则为准' "$tmpblk16"; then ok16=0; fi
  if ! grep -q '唯一例外' "$tmpblk16"; then ok16=0; fi
  rm -f "$tmpblk16"
  [ "$ok16" -eq 1 ]
}

if [ -f "$PART06" ] && [ -f "$CR_MD" ]; then
  if check_r121_16 "$PART06" "$CR_MD"; then
    ok 16 "121.6 与 TOP0 仲裁口径一致（六原则作为整体优先+唯一例外 / 以本六原则为准+唯一例外）"
  else
    bad 16 "121.6 与 TOP0 仲裁口径不一致或缺关键字"
  fi
else
  bad 16 "part06 或 critical-rules.md 不存在，无法检查一致性"
fi

# R121-17: mutation 负控制 — 121.6 副本中 `六原则作为整体优先`→`部分优先` 后 R121-16 逻辑必须 FAIL；原文件必须 PASS（/tmp 副本，不改原文件）
if [ -f "$PART06" ] && [ -f "$CR_MD" ]; then
  mut_part05="$(mktemp /tmp/r121-part06-mut.XXXXXX.md)"
  sed 's/六原则作为整体优先/部分优先/g' "$PART06" > "$mut_part05"
  if check_r121_16 "$mut_part05" "$CR_MD"; then
    rm -f "$mut_part05"
    bad 17 "mutation 负控制失败：六原则作为整体优先→部分优先 后 R121-16 仍 PASS（断言不敏感）"
  else
    rm -f "$mut_part05"
    if check_r121_16 "$PART06" "$CR_MD"; then
      ok 17 "mutation 负控制通过：六原则作为整体优先→部分优先 后 FAIL，原文件 PASS"
    else
      bad 17 "mutation 负控制异常：原文件 R121-16 未通过 PASS"
    fi
  fi
else
  bad 17 "part06 或 critical-rules.md 不存在，无法执行 mutation 负控制"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
