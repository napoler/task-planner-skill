#!/usr/bin/env bash
# selftest-subagent-activation.sh — task-subagent-boost-20261023 S6: Rule 96 子代理激活默认档与并行推进强化静态守护
# 守护定位（Rule 96 为 LLM 行为面条款+零新机器门, 本脚本=防条款误删/半截落地/纪元级联残留的静态锚, 断言对象=技能源文件, 只读零副作用）:
#   SA-01 critical-rules-dispatch.md 含 Rule 96 段标题（^### 96 子代理激活默认档与并行推进强化）
#   SA-02 含 96.1 激活默认档矩阵（双键判定防半截落地）
#   SA-03 96.1 七类触发类别锚 ≥6 命中（制定计划/调研分析/多文件搜索/大文件/验证/审查/批量既定步骤/独立创作单元; 容忍 1 类措辞演进）
#   SA-04 96.1 主进程例外窄白名单三锚（单行命令/单事实查询/一句话理由）
#   SA-05 含 96.2 模型分档（中档 sonnet-1 锚; 轻档 haiku-1 为 21.3 既有不重锚）
#   SA-06 含 96.3 计划期并行硬标注（未声明且未按 68.2 论证=计划缺陷）
#   SA-07 含 96.4 执行期同消息并发（同一消息+并发）
#   SA-08 含 96.5 指标留痕（最大并行宽度）
#   SA-09 含 96.6 管辖边界（执行强化层）
#   SA-10 核心 critical-rules.md 卫星路由行枚举扩员（…,52,59,68,96）
#   SA-11 SKILL.md 纪元字面 1-101 ≥3 处（宽容正则 1-101([^0-9]|$); 基线 0 见 draft-rule96 E23, 级联后=frontmatter/正文全集索引/References 表三处；[2026-11-02 task-lazy-escalation-20261102 纪元 1-96→1-97 随动][2026-11-03 task-ctxcorrect-20261103 纪元 1-97→1-98 随动][2026-11-04 task-crossprojauth-20261104 纪元 1-98→1-99 随动][2026-11-04 task-crossprojauth-20261104-R2 纪元 1-99→1-100 随动][2026-11-04 task-crossprojauth-20261104-R3 纪元 1-100→1-101 随动][2026-11-04 task-crossprojauth-20261104-R5 纪元 1-101→1-102 随动, 顶锚放宽 10x/8x 宽容窗][2026-11-04 task-dualqc-20261104 纪元 1-102→1-103 随动（Rule 103 质检域）]）
#   SA-12 SKILL.md 卫星枚举 ,96 ≥2 处（frontmatter 卫星行+正文路由表 task-dispatch 行）∧ 其余 84 条 ≥2 处（79→80：2026-11-02 随动 task-lazy-escalation-20261102；78→79：2026-10-24 并集解，task-nopause-execfirst-20261023；80→81：2026-11-03 task-ctxcorrect-20261103 级联随动；81→82：2026-11-04 task-crossprojauth-20261104 Rule 99 并入纪律域；82→83：2026-11-04 task-crossprojauth-20261104-R2 Rule 100 并入纪律域；83→84：2026-11-04 task-crossprojauth-20261104-R3 Rule 101 并入纪律域；2026-11-04 task-crossprojauth-20261104-R5 84→85，Rule 102 并入纪律域）
#   SA-13 模板承载: task_plan.md（96.3 并行硬标注注释+96.5 并行宽度指标行）∧ subagent_dispatch.md（96.4 同一消息并发句）
#   SA-14 [负] 防改写/回删+旧纪元残留: 21.4「未声明者默认串行」≥1 ∧ 96.2 约束复述「超档拆细不升档」≥1 ∧ 59.4 原文「先拆细再派」≥1 ∧ SKILL.md「Rules 1-94」=0
#         （[S6 实现注] 设计稿 SA-14 把「超档拆细不升档」记为 59.4 在位锚; 实测 59.4 原文措辞=「先拆细再派，禁止派出去等失败再兜底」
#          （dispatch.md 59.4 段）, 四字串实际随 96.2「约束不变」句落地, 故补 59.4 真实原文锚「先拆细再派」——断言条数不变、守卫增强）
#   SA-15 [负] 防越界+登记闭环: dispatch.md 无 ^96\.[8-9] 越界子条（96.7 全局预算门为 task-skill-loop-guard-20261118 合法新增,P0 见该计划）∧ selftest-registry.tsv 已登记本脚本（selftest-registry.sh T02 双向配对兜底）
# 15 断言全 PASS exit 0; 任一 FAIL exit 1。只读, 不修改任何文件。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"  # [2026-11-29 task-skill-step-followup-20261129] 纪元/键数单一数值源
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DISPATCH="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-dispatch)"
CRIT_C="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
SKILLMD="$SKILL_ROOT/SKILL.md"
TPL_PLAN="$SKILL_ROOT/templates/task_plan.md"
TPL_DISPATCH="$SKILL_ROOT/templates/subagent_dispatch.md"
REGISTRY="$SCRIPT_DIR/selftest-registry.tsv"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'SA-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'SA-%s FAIL %s\n' "$1" "$2"; }
cnt()  { grep -cF "$1" "$2" 2>/dev/null || true; }
cntE() { grep -cE "$1" "$2" 2>/dev/null || true; }

# SA-01 Rule 96 段标题
if grep -q '^### 96 子代理激活默认档与并行推进强化' "$DISPATCH"; then ok 01 "Rule 96 段标题在位"; else bad 01 "Rule 96 段标题缺失"; fi
# SA-02 96.1 激活默认档矩阵（双键）
if grep -q '96\.1' "$DISPATCH" && grep -qF '激活默认档矩阵' "$DISPATCH"; then ok 02 "96.1 激活默认档矩阵"; else bad 02 "96.1/激活默认档矩阵 缺失或半截落地"; fi
# SA-03 七类触发类别锚 ≥6（容忍 1 类措辞演进）
sa03=0
for kw in '制定计划' '调研分析' '多文件搜索' '大文件' '验证/审查' '批量既定步骤' '独立创作单元'; do
  grep -qF "$kw" "$DISPATCH" && sa03=$((sa03+1))
done
if [ "$sa03" -ge 6 ]; then ok 03 "七类触发类别锚命中 $sa03/7（≥6）"; else bad 03 "触发类别锚仅 $sa03/7（需 ≥6）"; fi
# SA-04 主进程例外窄白名单
if grep -qF '单行命令' "$DISPATCH" && grep -qF '单事实查询' "$DISPATCH" && grep -qF '一句话理由' "$DISPATCH"; then ok 04 "主进程窄白名单三锚（例外须登记一句话理由）"; else bad 04 "窄白名单锚缺失（单行命令/单事实查询/一句话理由）"; fi
# SA-05 96.2 模型分档
if grep -q '96\.2' "$DISPATCH" && grep -qF '模型分档' "$DISPATCH" && grep -qF 'sonnet-1' "$DISPATCH"; then ok 05 "96.2 模型分档（中档 sonnet-1 锚在位）"; else bad 05 "96.2/模型分档/sonnet-1 缺失"; fi
# SA-06 96.3 并行硬标注
if grep -q '96\.3' "$DISPATCH" && grep -qF '计划缺陷' "$DISPATCH"; then ok 06 "96.3 并行硬标注（未声明且未论证=计划缺陷）"; else bad 06 "96.3/计划缺陷 缺失"; fi
# SA-07 96.4 同消息并发
if grep -q '96\.4' "$DISPATCH" && grep -qF '同一消息' "$DISPATCH" && grep -qF '并发' "$DISPATCH"; then ok 07 "96.4 同一消息并发派发"; else bad 07 "96.4/同一消息/并发 缺失"; fi
# SA-08 96.5 指标留痕
if grep -q '96\.5' "$DISPATCH" && grep -qF '并行宽度' "$DISPATCH"; then ok 08 "96.5 指标留痕（最大并行宽度）"; else bad 08 "96.5/并行宽度 缺失"; fi
# SA-09 96.6 管辖边界
if grep -q '96\.6' "$DISPATCH" && grep -qF '执行强化层' "$DISPATCH"; then ok 09 "96.6 管辖边界（执行强化层）"; else bad 09 "96.6/执行强化层 缺失"; fi
# SA-10 核心卫星路由行枚举扩员
if grep -qF '52,59,68,96' "$CRIT_C"; then ok 10 "核心 critical-rules.md 卫星枚举扩员至 96"; else bad 10 "核心卫星枚举缺 96（task-dispatch 路由行）"; fi
# SA-11 SKILL.md 纪元窗 1-(8x|9x|10x|12x) ≥3
# [task-skill-step-baseline-20261129] 纪元/键数级联：规则纪元 1-117→1-121，上界扩 12[0-9]
sa11="$(cntE "$(plan_epoch_regex)([^0-9]|$)" "$SKILLMD")"
if [ "${sa11:-0}" -ge 3 ]; then ok 11 "SKILL.md 纪元窗 1-(8x|9x|10x|12x)=${sa11:-0} 处（≥3）"; else bad 11 "SKILL.md 纪元窗 1-(8x|9x|10x|12x) 仅 ${sa11:-0} 处（需 ≥3: frontmatter/正文/References）"; fi
# SA-12 卫星枚举 ,96 + 其余 84 条（各 ≥2）[2026-11-02 task-lazy-escalation-20261102 纪元级联随动：79→80，Rule 97 并入纪律域后全集计数上移；2026-11-03 task-ctxcorrect-20261103 80→81；2026-11-04 task-crossprojauth-20261104 81→82，Rule 99 并入纪律域；2026-11-04 task-crossprojauth-20261104-R2 82→83，Rule 100 并入纪律域；2026-11-04 task-crossprojauth-20261104-R3 83→84，Rule 101 并入纪律域]
sa12a="$(cnt '52,59,68,96' "$SKILLMD")"; sa12b="$(cntE '其余 [89][0-9] 条' "$SKILLMD")"
if [ "${sa12a:-0}" -ge 2 ] && [ "${sa12b:-0}" -ge 2 ]; then ok 12 "SKILL.md 卫星枚举 ,96=${sa12a:-0} ∧ 其余 8x 条=${sa12b:-0}（各 ≥2）"; else bad 12 "SKILL.md 级联随动缺失（,96=${sa12a:-0}/其余 8x 条=${sa12b:-0}, 各需 ≥2）"; fi
# SA-13 两模板承载锚
if grep -q '96\.3' "$TPL_PLAN" && grep -qF '并行组' "$TPL_PLAN" && grep -qF '并行宽度' "$TPL_PLAN" \
   && grep -q '96\.4' "$TPL_DISPATCH" && grep -qF '同一消息' "$TPL_DISPATCH"; then
  ok 13 "模板承载（task_plan 96.3/并行组/并行宽度 + subagent_dispatch 96.4/同一消息）"
else
  bad 13 "模板锚缺失（task_plan 或 subagent_dispatch）"
fi
# SA-14 [负] 防改写/回删 + 旧纪元残留
sa14a="$(cnt '未声明者默认串行' "$DISPATCH")"; sa14b="$(cnt '超档拆细不升档' "$DISPATCH")"
sa14c="$(cnt '先拆细再派' "$DISPATCH")"; sa14d="$(cnt 'Rules 1-94' "$SKILLMD")"
if [ "${sa14a:-0}" -ge 1 ] && [ "${sa14b:-0}" -ge 1 ] && [ "${sa14c:-0}" -ge 1 ] && [ "${sa14d:-0}" -eq 0 ]; then
  ok 14 "21.4/59.4 原文在位 ∧ 96.2 约束复述在位 ∧ 旧纪元 Rules 1-94 残留=0"
else
  bad 14 "防回删锚缺失或旧纪元残留（串行=${sa14a:-0}/超档复述=${sa14b:-0}/先拆细再派=${sa14c:-0}/Rules 1-94=${sa14d:-0} 应 0）"
fi
# SA-15 [负] 子条越界 + registry 登记（96.7=task-skill-loop-guard-20261118 合法新增预算门；96.8+ 视为越界）
sa15a="$(cntE '^96\.[8-9]' "$DISPATCH")"; sa15b="$(cnt 'selftest-subagent-activation.sh' "$REGISTRY")"
if [ "${sa15a:-0}" -eq 0 ] && [ "${sa15b:-0}" -ge 1 ]; then ok 15 "无 96.8+ 越界子条（96.7 预算门为已登记新增）∧ registry 已登记本脚本"; else bad 15 "越界或漏登记（96.8+=${sa15a:-0} 应 0 / registry 行=${sa15b:-0} 应 ≥1）"; fi
# SA-16 Rule 104 新形态（三级标题）+旧二级标题零残留
sa16a="$(cntE '^### 104 ' "$DISPATCH")"; sa16b="$(cntE '^## Rule 104' "$DISPATCH")"
if [ "${sa16a:-0}" -eq 1 ] && [ "${sa16b:-0}" -eq 0 ]; then ok 16 "104 新形态三级标题在位（### 104）且旧二级标题（## Rule 104）零残留"; else bad 16 "104 标题形态不符（三级=${sa16a:-0} 应 1 / 二级=${sa16b:-0} 应 0）"; fi
# SA-17 104.2 使用点标注总表 + 媒体批量生成锚
sa17a="$(cntE '^104\.2 \*\*使用点标注总表' "$DISPATCH")"; sa17b="$(cnt '媒体批量生成' "$DISPATCH")"
if [ "${sa17a:-0}" -ge 1 ] && [ "${sa17b:-0}" -ge 1 ]; then ok 17 "104.2 使用点标注总表在位且含 媒体批量生成 锚"; else bad 17 "104.2/媒体批量生成 缺失（104.2=${sa17a:-0} 应 ≥1 / 媒体批量生成=${sa17b:-0} 应 ≥1）"; fi
# SA-18 SKILL.md 就地速查
sa18="$(cnt '使用点标注速查' "$SKILLMD")"
if [ "${sa18:-0}" -ge 1 ]; then ok 18 "SKILL.md 使用点标注速查在位"; else bad 18 "SKILL.md 缺失 使用点标注速查"; fi
# SA-19 模板类别（An）前缀口径
sa19a="$(cnt '(A' "$TPL_PLAN")"; sa19b="$(cnt '96 类别' "$TPL_PLAN")"
if [ "${sa19a:-0}" -ge 1 ] && [ "${sa19b:-0}" -eq 0 ]; then ok 19 "task_plan.md 含类别（An）前缀示范且 96 类别 字面=0（(A=${sa19a:-0}/96 类别=${sa19b:-0}）"; else bad 19 "模板类别前缀口径不符（(A=${sa19a:-0} 应 ≥1 / 96 类别=${sa19b:-0} 应 0）"; fi
# SA-20 markup-exempt 三处以上
sa20="$(cnt 'markup-exempt' "$DISPATCH")"
if [ "${sa20:-0}" -ge 3 ]; then ok 20 "dispatch 中 markup-exempt ≥3 处（104.1.2/104.6.1 等）"; else bad 20 "dispatch 中 markup-exempt 仅 ${sa20:-0} 处（需 ≥3）"; fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
