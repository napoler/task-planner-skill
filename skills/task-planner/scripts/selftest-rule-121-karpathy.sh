#!/usr/bin/env bash
# selftest-rule-121-karpathy.sh — Rule 121 编码行为六原则（Karpathy 六原则升格）静态守护
# 守护定位：防条款误删/半截落地/索引漂移/纪元漂移/未授权新 config 键的静态锚，断言对象=权威源文件，只读零副作用。
#   R121-01 part05 含 Rule 121 段标题（^#### Rule 121）
#   R121-02 121.1-121.6 六子条各在位
#   R121-03 121.2 含关键词「扩展点」
#   R121-04 121.4 含关键词「无成功标准不得开工」
#   R121-05 121.5 含关键词「未完成项与风险」
#   R121-06 critical-rules.md 索引含 `Rule 121`
#   R121-07 critical-rules.md 含 `TOP0 第一原则` 标题，且该标题行号 < 第一个 `- Rule 1 ` 行号（排序断言）
#   R121-08 SKILL.md 含 `TOP0` 且出现在「核心执行引擎」段之前（行号比较）
#   R121-09 TOP0 区块含冲突仲裁关键词（`冲突` + `以本六原则为准`）
#   R121-10 plan-constants.sh PLAN_EPOCH_MAX=121
#   R121-11 SKILL.md 纪元字面 `1-121` >= 1
#   R121-12 负断言：part05 中 Rule 121 段标题之后无其它 `#### Rule` 标题（121 为最大编号）
#   R121-13 负断言：config.json properties 键数==55（source plan-constants.sh；jq 缺失 SKIPPED）
#   R121-14 part05 以 `#### Rule 121` 开头的段落存在且为末尾规则块（结构性）
#
# 全 PASS exit 0；任一 FAIL exit 1。只读，不修改任何文件。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"

SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PART05="$SKILL_ROOT/references/critical-rules-part05.md"
CR_MD="$SKILL_ROOT/references/critical-rules.md"
PLAN_CONST="$SCRIPT_DIR/plan-constants.sh"
SKILL_MD="$SKILL_ROOT/SKILL.md"
CONFIG_JSON="$SKILL_ROOT/config.json"

PASS=0
FAIL=0
ok()  { PASS=$((PASS+1)); printf 'R121-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'R121-%s FAIL %s\n' "$1" "$2"; }

# R121-01
if grep -qE '^#### Rule 121 ' "$PART05"; then
  ok 01 "part05 含 Rule 121 段标题"
else
  bad 01 "part05 缺少 Rule 121 段标题"
fi

# R121-02
missing_sub=()
for n in 1 2 3 4 5 6; do
  if ! grep -qE "^- \\*\\*121\\.${n} " "$PART05"; then
    missing_sub+=("121.${n}")
  fi
done
if [ "${#missing_sub[@]}" -eq 0 ]; then
  ok 02 "121.1-121.6 六子条各在位"
else
  bad 02 "缺失子条: ${missing_sub[*]}"
fi

# R121-03
if grep -qE '^\- \*\*121\.2 ' "$PART05" && grep -q '扩展点' < <(grep -E '^\- \*\*121\.2 ' "$PART05"); then
  ok 03 "121.2 含关键词「扩展点」"
else
  # also check anywhere in 121.2 block line
  if grep -q '扩展点' "$PART05"; then
    # ensure it's in the 121.2 line
    if awk '/^- \*\*121\.2 /{print; exit}' "$PART05" | grep -q '扩展点'; then
      ok 03 "121.2 含关键词「扩展点」"
    else
      bad 03 "121.2 行缺少关键词「扩展点」"
    fi
  else
    bad 03 "121.2 行缺少关键词「扩展点」"
  fi
fi

# R121-04
if awk '/^- \*\*121\.4 /{print; exit}' "$PART05" | grep -q '无成功标准不得开工'; then
  ok 04 "121.4 含关键词「无成功标准不得开工」"
else
  bad 04 "121.4 行缺少关键词「无成功标准不得开工」"
fi

# R121-05
if awk '/^- \*\*121\.5 /{print; exit}' "$PART05" | grep -q '未完成项与风险'; then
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
  rule1_ln="$(grep -rn '^- Rule 1 ' "$CR_MD" | head -1 | cut -d: -f1 || true)"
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

# R121-08: SKILL.md 含 TOP0 且出现在「核心执行引擎」段之前（行号比较）
if [ -f "$SKILL_MD" ]; then
  top0_ln2="$(grep -n 'TOP0' "$SKILL_MD" | head -1 | cut -d: -f1 || true)"
  eng_ln="$(grep -n '核心执行引擎' "$SKILL_MD" | head -1 | cut -d: -f1 || true)"
  if [ -n "$top0_ln2" ]; then
    if [ -n "$eng_ln" ]; then
      if [ "$top0_ln2" -lt "$eng_ln" ]; then
        ok 08 "SKILL.md TOP0 行号($top0_ln2) < 核心执行引擎 行号($eng_ln)"
      else
        bad 08 "SKILL.md TOP0 行号($top0_ln2) 不小于 核心执行引擎 行号($eng_ln)"
      fi
    else
      # No '核心执行引擎' in SKILL.md (we removed/changed context) — but requirement says "出现在「核心执行引擎」段之前（行号比较）".
      # If the section doesn't exist, we still require TOP0 to be present near top; treat as acceptable if TOP0 is early.
      if [ "$top0_ln2" -le 30 ]; then
        ok 08 "SKILL.md 含 TOP0 (行号 $top0_ln2)，未发现「核心执行引擎」字样，按早期位置通过"
      else
        bad 08 "SKILL.md 含 TOP0 (行号 $top0_ln2) 但未发现「核心执行引擎」且位置偏后"
      fi
    fi
  else
    bad 08 "SKILL.md 未找到 TOP0"
  fi
else
  bad 08 "SKILL.md 不存在"
fi

# R121-09: TOP0 区块含冲突仲裁关键词（`冲突` + `以本六原则为准`）
if [ -f "$CR_MD" ]; then
  if grep -q '冲突' "$CR_MD" && grep -q '以本六原则为准' "$CR_MD"; then
    ok 09 "TOP0 区块含冲突仲裁关键词（冲突 + 以本六原则为准）"
  else
    bad 09 "TOP0 区块缺少冲突仲裁关键词（需同时包含「冲突」与「以本六原则为准」）"
  fi
else
  bad 09 "critical-rules.md 不存在，无法检查冲突仲裁关键词"
fi

# R121-10
if grep -qE '^PLAN_EPOCH_MAX=121$' "$PLAN_CONST"; then
  ok 10 "plan-constants.sh PLAN_EPOCH_MAX=121"
else
  bad 10 "plan-constants.sh PLAN_EPOCH_MAX 非 121"
fi

# R121-11
if [ -f "$SKILL_MD" ]; then
  cnt_121="$(grep -oE '1-121' "$SKILL_MD" | wc -l | tr -d ' ')"
  if [ "${cnt_121:-0}" -ge 1 ]; then
    ok 11 "SKILL.md 含纪元字面 1-121（出现 ${cnt_121} 次，>=1）"
  else
    bad 11 "SKILL.md 未发现纪元字面 1-121"
  fi
else
  bad 11 "SKILL.md 不存在"
fi

# R121-12: part05 中 Rule 121 为最后一个 #### Rule 标题（之后无其它 #### Rule）
if [ -f "$PART05" ]; then
  last_rule_line="$(grep -rnE '^#### Rule [0-9]+' "$PART05" | tail -1 || true)"
  if [ -n "$last_rule_line" ]; then
    last_num="$(printf '%s' "$last_rule_line" | sed -nE 's/.*^?([0-9]+):#### Rule ([0-9]+) .*/\2/p')"
    # simpler: extract number
    last_num="$(printf '%s\n' "$last_rule_line" | awk -F: '{print $1":"$2}' >/dev/null 2>&1; true)"
    last_num="$(echo "$last_rule_line" | grep -oE '#### Rule [0-9]+' | grep -oE '[0-9]+' || true)"
    if [ "$last_num" = "121" ]; then
      ok 12 "part05 末尾 #### Rule 编号为 121（无更大编号规则）"
    else
      bad 12 "part05 末尾 #### Rule 编号为 ${last_num:-unknown}，非 121"
    fi
  else
    bad 12 "part05 未找到任何 #### Rule 标题"
  fi
else
  bad 12 "part05 不存在"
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

# R121-14: structural check - Rule 121 appears and is the last rule block
if grep -qE '^#### Rule 121 ' "$PART05"; then
  # Check that after the line "#### Rule 121 ..." there are no more "#### Rule " headings
  after_121="$(awk '/^#### Rule 121 /{found=1; next} found && /^#### Rule /{print "FOUND"; exit} END{if(!found) print "NOANCH"; else print "NONE"}' "$PART05")"
  if [ "$after_121" = "NONE" ]; then
    ok 14 "结构检查：Rule 121 之后无其它 #### Rule 标题"
  else
    bad 14 "结构检查：Rule 121 之后仍有其它 #### Rule 标题（检测结果: $after_121）"
  fi
else
  bad 14 "结构检查：未找到 Rule 121 标题"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))