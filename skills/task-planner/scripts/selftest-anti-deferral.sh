#!/usr/bin/env bash
# selftest-anti-deferral.sh — task-lazy-escalation-20261102: Rule 97 惰性上抛禁令与不可用判词证据门静态守护
# 守护定位（Rule 97 为 LLM 行为面条款+38.7 L0-T opt-in 静态守护，本脚本=防条款误删/半截落地/纪元级联残留/未授权新 config 键的静态锚，断言对象=技能源文件，只读零副作用）:
#   AD-01 critical-rules-discipline.md 含 Rule 97 段标题（^### 97 惰性上抛禁令）
#   AD-02 97.1 可执行验证问题+先自主试错取证 锚（行域=含 97.1 的行）
#   AD-03 97.2 不可用+已试清单+各自输出+Rule 26 Q3 判词证据链 锚（行域=含 97.2 的行）
#   AD-04 97.3 ≥3 种不同策略 穷尽锚+41.4 清单项策略源 锚（行域=含 97.3 的行）
#   AD-05 97.4 推荐项置顶+依据+验证方式 三件套锚（行域=含 97.4 的行）
#   AD-06 97.5 四类合法门四词齐（偏好/不可逆/预算/合规）+穷尽门不吞并 锚（行域=含 97.5 的行）
#   AD-07 97.6 三仲裁锚各 grep ≥1：『41.4 优先于 D3』『83 是 60 的特例』『资料先行档替代路径』
#         （『22.3.0 替代路径』非连续串不作单锚，已弃）
#   AD-08 SKILL.md task-discipline 路由枚举扩员 '94,95,97' ≥1（frontmatter 卫星行+正文路由表两行）
#   AD-09 SKILL.md 纪元字面 '1-101' ≥3（line9 指针行/line210 全集索引/line253 References 表）[2026-11-04 task-crossprojauth-20261104-R5: 纪元 1-102, 顶锚放宽 10x/8x 窗][2026-11-04 task-dualqc-20261104: 纪元 1-103（Rule 103 落 task-dispatch 质检域），顶锚 11x 窗已覆盖零级联]
#   AD-10 SKILL.md '其余 84 条' ≥2（line9+line210；79→80 计数级联随动，Rule 97 并入后全集计数上移；80→81：2026-11-03 task-ctxcorrect-20261103 Rule 98 并入纪律域；81→82：2026-11-04 task-crossprojauth-20261104 Rule 99 并入纪律域；82→83：2026-11-04 task-crossprojauth-20261104-R2 Rule 100 并入纪律域；83→84：2026-11-04 task-crossprojauth-20261104-R3 Rule 101 并入纪律域）[2026-11-04 task-crossprojauth-20261104-R5: 纪元 1-102, 顶锚放宽 10x/8x 窗][2026-11-04 task-dualqc-20261104: 计数 86 条（Rule 103 并入质检域；85 为 Rule 102 落地计数，链注漏记不回填）]
#   AD-11 [负] config.json properties 键数=53（同 selftest-lane-advancement.sh LA-14 line148 口径；jq 缺失打 SKIPPED 不 FAIL——无 jq 属环境降级非内容漂移，沿用 LA-14 先例）
# AD-12 [正] 子条边界+登记闭环: 规则文件 ^97.8 子条=1（97.8 可用性断言三态门，task-avail-claim-gate-20261130 增补）∧ selftest-registry.tsv 已登记本脚本
# AD-13 [正] 97.8 子条锚: 四态词(REACHABLE/UNREACHABLE/NO_CREDENTIAL/UNVERIFIED)+scope=session+判据器名 check-availability-claims.sh 各 ≥1
# 全 PASS exit 0; 任一 FAIL exit 1。只读，不修改任何文件。
# 输入: 无参数（断言对象路径自推导，范式同 selftest-subagent-activation.sh）
# 输出: stdout AD-NN PASS/FAIL 逐行 + 末行 Total；AD-11 缺 jq 时打 AD-11 SKIPPED 行（不计 FAIL）
# 依赖: bash+coreutils(grep/awk)；AD-11 需 jq（缺失降级 SKIPPED）

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"  # [2026-11-29 task-skill-step-followup-20261129] 纪元/键数单一数值源
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RULE="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
SKILLMD="$SKILL_ROOT/SKILL.md"
CONFIG="$SKILL_ROOT/config.json"
REGISTRY="$SCRIPT_DIR/selftest-registry.tsv"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'AD-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'AD-%s FAIL %s\n' "$1" "$2"; }
cnt()  { grep -cF "$1" "$2" 2>/dev/null || true; }
cntE() { grep -cE "$1" "$2" 2>/dev/null || true; }
# 行域 grep（What=在含子条编号的行内找锚词; Why=防其他规则行锚词误命中/防锚词漂出 97.x 子条行）
linekw() { grep -F "$1" "$RULE" 2>/dev/null | grep -cF -- "$2" || true; }

# AD-01 Rule 97 段标题
if grep -q '^### 97 惰性上抛禁令' "$RULE"; then ok 01 "Rule 97 段标题在位"; else bad 01 "Rule 97 段标题缺失"; fi
# AD-02 97.1 可执行验证问题+先自主试错取证
if [ "$(linekw '97.1' '可执行验证问题')" -ge 1 ] && [ "$(linekw '97.1' '先自主试错取证')" -ge 1 ]; then
  ok 02 "97.1 可执行验证问题自主试错取证门"
else
  bad 02 "97.1 锚缺失（可执行验证问题/先自主试错取证，行域=含 97.1 的行）"
fi
# AD-03 97.2 不可用+已试清单+各自输出+Rule 26 Q3
ad03a="$(linekw '97.2' '不可用')"; ad03b="$(linekw '97.2' '已试清单')"; ad03c="$(linekw '97.2' '各自输出')"; ad03d="$(linekw '97.2' 'Rule 26 Q3')"
if [ "${ad03a:-0}" -ge 1 ] && [ "${ad03b:-0}" -ge 1 ] && [ "${ad03c:-0}" -ge 1 ] && [ "${ad03d:-0}" -ge 1 ]; then
  ok 03 "97.2 不可用判词证据门（已试清单+各自输出+Rule 26 Q3 判定口径）"
else
  bad 03 "97.2 证据链锚缺失（不可用=${ad03a:-0}/已试清单=${ad03b:-0}/各自输出=${ad03c:-0}/Rule 26 Q3=${ad03d:-0}，均须 ≥1）"
fi
# AD-04 97.3 ≥3 种不同策略+41.4 策略源
ad04a="$(linekw '97.3' '≥3 种不同策略')"; ad04b="$(linekw '97.3' '41.4')"
if [ "${ad04a:-0}" -ge 1 ] && [ "${ad04b:-0}" -ge 1 ]; then
  ok 04 "97.3 ≥3 种不同策略穷尽门（41.4 清单项入策略源）"
else
  bad 04 "97.3 穷尽锚缺失（≥3 种不同策略=${ad04a:-0}/41.4=${ad04b:-0}，均须 ≥1）"
fi
# AD-05 97.4 推荐项置顶三件套
ad05a="$(linekw '97.4' '推荐项置顶')"; ad05b="$(linekw '97.4' '依据')"; ad05c="$(linekw '97.4' '验证方式')"
if [ "${ad05a:-0}" -ge 1 ] && [ "${ad05b:-0}" -ge 1 ] && [ "${ad05c:-0}" -ge 1 ]; then
  ok 05 "97.4 推荐项置顶三件套（推荐项置顶+依据+验证方式）"
else
  bad 05 "97.4 三件套锚缺失（推荐项置顶=${ad05a:-0}/依据=${ad05b:-0}/验证方式=${ad05c:-0}，均须 ≥1）"
fi
# AD-06 97.5 四类合法门四词齐+穷尽门不吞并
ad06a="$(linekw '97.5' '偏好')"; ad06b="$(linekw '97.5' '不可逆')"; ad06c="$(linekw '97.5' '预算')"; ad06d="$(linekw '97.5' '合规')"; ad06e="$(linekw '97.5' '穷尽门不吞并')"
if [ "${ad06a:-0}" -ge 1 ] && [ "${ad06b:-0}" -ge 1 ] && [ "${ad06c:-0}" -ge 1 ] && [ "${ad06d:-0}" -ge 1 ] && [ "${ad06e:-0}" -ge 1 ]; then
  ok 06 "97.5 四类合法用户门保留（偏好/不可逆/预算/合规 四词齐+穷尽门不吞并）"
else
  bad 06 "97.5 锚缺失（偏好=${ad06a:-0}/不可逆=${ad06b:-0}/预算=${ad06c:-0}/合规=${ad06d:-0}/穷尽门不吞并=${ad06e:-0}，均须 ≥1）"
fi
# AD-07 97.6 三仲裁锚（各 grep ≥1；『22.3.0 替代路径』非连续串弃用）
ad07a="$(linekw '97.6' '41.4 优先于 D3')"; ad07b="$(linekw '97.6' '83 是 60 的特例')"; ad07c="$(linekw '97.6' '资料先行档替代路径')"
if [ "${ad07a:-0}" -ge 1 ] && [ "${ad07b:-0}" -ge 1 ] && [ "${ad07c:-0}" -ge 1 ]; then
  ok 07 "97.6 升级优先级仲裁（41.4 优先于 D3 / 83 是 60 的特例 / 资料先行档替代路径 三锚齐）"
else
  bad 07 "97.6 仲裁锚缺失（41.4 优先于 D3=${ad07a:-0}/83 是 60 的特例=${ad07b:-0}/资料先行档替代路径=${ad07c:-0}，均须 ≥1）"
fi
# [2026-12-07 task-satellite-migration-20261207] AD-08/09/10 现象: SKILL.md 编号路由枚举/纪元窗/计数级联随规则正文
# 迁卫星归零，三项恒 FAIL｜根因: 入口改为「卫星激活目录」（无 Rule 编号与纪元串）｜
# 修法（语义不降，双面）: AD-08 改卫星激活目录 task-discipline 行 + CRIT_D Rule 97 三规则标题在位；
# AD-09 改入口三载体齐备（卫星激活目录节标题 / activations 激活机制 / References 表）；
# AD-10 改卫星激活目录行数 ≥13（全集覆盖新载体）。
# AD-08
ad08a="$(grep -cE '^\| task-discipline \|' "$SKILLMD" || true)"
ad08b=0
for r in 94 95 97; do grep -q "^### $r " "$RULE" && ad08b=$((ad08b+1)); done
if [ "${ad08a:-0}" -ge 1 ] && [ "$ad08b" -eq 3 ]; then ok 08 "卫星激活目录 discipline 行 + CRIT_D Rule 94/95/97 三标题在位"; else bad 08 "路由面锚缺失（discipline 行=${ad08a:-0}，CRIT_D 94/95/97 命中=$ad08b/3）"; fi
# AD-09
ad09a="$(cnt '卫星激活目录' "$SKILLMD")"; ad09b="$(cnt 'activations' "$SKILLMD")"; ad09c="$(cnt '## References' "$SKILLMD")"
if [ "${ad09a:-0}" -ge 1 ] && [ "${ad09b:-0}" -ge 1 ] && [ "${ad09c:-0}" -ge 1 ]; then ok 09 "入口三载体齐备（卫星激活目录节=$ad09a ∧ activations=$ad09b ∧ References 表=$ad09c）"; else bad 09 "入口载体缺失（卫星激活目录=$ad09a activations=$ad09b References=$ad09c，各须 ≥1）"; fi
# AD-10
ad10="$(grep -cE '^\| [a-z][a-z-]+ \|' "$SKILLMD" || true)"
if [ "${ad10:-0}" -ge 13 ]; then ok 10 "卫星激活目录行=$ad10 ≥13（全集覆盖新载体）"; else bad 10 "卫星激活目录行=${ad10:-0}（需 ≥13）"; fi
# AD-11 [负] config.json properties 键数=53（LA-14 同口径；jq 缺失 SKIPPED 不 FAIL）
if command -v jq >/dev/null 2>&1; then
  keys="$(jq '.properties | length' "$CONFIG" 2>/dev/null || true)"
  if [ "$keys" = "$(plan_config_key_count)" ]; then
    ok 11 "config.json properties 键数 $(plan_config_key_count)（零新 config 键语境下仅放行已授权新增：align_anchor_enforce 53→54、step_baseline_enforce 54→55，Rule 120）"
  else
    bad 11 "config.json properties 键数=$keys（应 $(plan_config_key_count)，未授权新键）"
  fi
  # [task-align-mandatory-step-20261123] 合法新增 align_anchor_enforce 1 键 53→54; [task-skill-step-baseline-20261129] 合法新增 step_baseline_enforce 54→55
else
  printf 'AD-11 SKIPPED jq 缺失，无法校验 config.json 键数（安装 jq 后重跑）\n'
fi
# AD-12 [正] 子条边界 + registry 登记（97.8 为 task-avail-claim-gate-20261130 增补的可用性断言三态门）
ad12a="$(cntE '^[-[:space:]]*\*\*97\.8 ' "$RULE")"; ad12b="$(cnt 'selftest-anti-deferral.sh' "$REGISTRY")"
if [ "${ad12a:-0}" -eq 1 ] && [ "${ad12b:-0}" -ge 1 ]; then
  ok 12 "97.8 子条在位（1 条）∧ registry 已登记本脚本"
else
  bad 12 "子条或登记异常（97.8=${ad12a:-0} 应 1 / registry 行=${ad12b:-0} 应 ≥1）"
fi
# AD-13 [正] 97.8 子条锚（四态 + scope 限定 + 判据器名）
ad13=0
for kw in REACHABLE UNREACHABLE NO_CREDENTIAL UNVERIFIED 'scope=session' 'check-availability-claims.sh'; do
  [ "$(linekw '97.8' "$kw")" -ge 1 ] || ad13=$((ad13+1))
done
if [ "$ad13" -eq 0 ]; then
  ok 13 "97.8 四态/scope/判据器锚齐"
else
  bad 13 "97.8 锚缺失 ${ad13} 项（四态词/scope=session/check-availability-claims.sh）"
fi

# AD-14 [正] 97.8.8 子条锚（2026-12-01 task-research-sweep）：class=history / [hist: / git-history-probe.sh 三锚齐
ad14=0
for kw in 'class=history' '[hist:' 'git-history-probe.sh'; do
  [ "$(linekw '97.8.8' "$kw")" -ge 1 ] || ad14=$((ad14+1))
done
if [ "$ad14" -eq 0 ]; then
  ok 14 "97.8.8 路径缺失历史取证三锚齐"
else
  bad 14 "97.8.8 锚缺失 ${ad14} 项（class=history/[hist:/git-history-probe.sh）"
fi
# AD-15 [正] A9 判据实现锚在位（check-availability-claims.sh）
# [2026-12-07 task-satellite-migration-20261207] AD-15 现象: check-availability-claims.sh 随验证域迁 verification-gate，
# 核心路径缺失致 A9 判据实现锚三项全丢｜修法: AVAIL 改指 verification-gate/scripts 卫星实现，断言语义零改动。
AVAIL="$SKILL_ROOT/../verification-gate/scripts/check-availability-claims.sh"
if [ -f "$AVAIL" ] && grep -qF 'A9_ABORT_WORDS' "$AVAIL" && grep -qF 'A9 路径缺失推诿' "$AVAIL" && grep -qF 'HIST_ANCHOR_RE' "$AVAIL"; then
  ok 15 "A9 判据实现锚在位（词族/报错行/锚正则）"
else
  bad 15 "A9 判据实现锚缺失（A9_ABORT_WORDS/A9 路径缺失推诿/HIST_ANCHOR_RE）"
fi
# AD-16 [正] 双源一致性（防漂移）：research-channels SKILL.md 与纪律条款同含 L4.5 与 git 取证锚
RC_SKILL="$(cd "$SKILL_ROOT/../research-channels" 2>/dev/null && pwd)/SKILL.md"
ad16=0
if [ -f "$RC_SKILL" ]; then
  for pair in 'L4.5' '--diff-filter=D' 'git show <sha>:<path>'; do
    grep -qF -- "$pair" "$RC_SKILL" || ad16=$((ad16+1))
    grep -qF -- "$pair" "$RULE" || ad16=$((ad16+1))
  done
else
  ad16=99
fi
if [ "$ad16" -eq 0 ]; then
  ok 16 "research-channels 与纪律条款历史层锚一致（L4.5/diff-filter/D/git show）"
else
  bad 16 "双源漂移：缺失 ${ad16} 处（RC_SKILL=$RC_SKILL）"
fi

# AD-17 [正] 子代理执行形态：SKILL 含执行形态节 + --brief/--out；条款含执行形态/子代理/--brief
ad17=0
for kw in '执行形态' '--brief' '--out'; do grep -qF -- "$kw" "$RC_SKILL" || ad17=$((ad17+1)); done
for kw in '执行形态' '子代理' '--brief'; do grep -qF -- "$kw" "$RULE" || ad17=$((ad17+1)); done
if [ "$ad17" -eq 0 ]; then
  ok 17 "子代理执行形态（SKILL 节 + 条款）锚齐"
else
  bad 17 "子代理执行形态锚缺失 ${ad17} 处"
fi


printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
