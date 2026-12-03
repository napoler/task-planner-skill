#!/usr/bin/env bash
# selftest-root-resolution.sh — task-v131 S4: Rule 53 根源解决与决策管辖静态守护（53.5 机制定稿指定的守卫脚本）
#
# ① What（做什么）: 静态断言 task-v131 全链落点在位——
#    · critical-rules.md: Rule 53 五子条（53.1-53.5）逐条字面锚 + 53.3 收口锚「唯一权威边界」
#      + 53.4 量化锚「三元组」+ 53.5 触发面锚「Q7 惰性推诿/无根治判据」+ 51.1a 载体子句锚；
#    · SKILL.md: Rule 53 摘要 bullet + 合规清单 C36 行（含「根源覆盖表」消费词）+ 全集声明 1-54 演进（负断言 1-51 残留=0）；
#    · 模板面: task_plan.md「🎯 用户需求原文/🧮 根源覆盖表」双区块 + rule-enhancement 变体区块 + subagent_dispatch.md 派发需求锚；
#    · 脚本面: init-session.sh inject_requirement_block（定义+调用）+ 根源覆盖表注入 + attest-plan.sh 第 4 锚锁定门。
#    共 RR-01..RR-17 十七个编号用例，逐条 grep 字面锚 + 期望命中数比对。
#    [2026-10-05 task-v136] 全集声明 1-53→1-54（Rule 54 落地），主断言宽容化 1-5[3-9]
# ② Why（为什么）: 53.2 根治判据的「守卫」载体落地——Rule 53 若后续被裁剪/误删/锚漂移，机器校验先行报警
#    （条款死文 51.1 计划侧零载体判例的反向清账）；RR-09 负断言锁全集 1-51→1-5[3-9]（现状 1-54）演进不回退（锚级联第 3 次教训 §4）；
#    RR-15 负断言钉死 critic P0 修复：「或无客观判据的真实偏好二选」旧并行判别面已从 53.3 收口为 41.2 四门槛唯一权威边界，
#    旧字面复现 = 判别面被偷改回并行体系（防自设出口的回归探测）。
# ③ When（何时跑）: 任何改动下列文件时由 selftest-registry.sh 分域触发——
#    critical-rules.md 53.x/51.1a 段、SKILL.md Rule 53 bullet/C36 行/全集声明行、
#    templates/task_plan.md、templates/variant/rule-enhancement-type.md、templates/subagent_dispatch.md、
#    scripts/init-session.sh、scripts/attest-plan.sh；另全 selftest 批跑（check-complete）覆盖。
# ④ How（如何判）: PASS/FAIL 计数 + 末行 `Total: N PASS=x FAIL=y`（供 Total 行求和消费，格式与
#    selftest-requirement-coverage.sh / selftest-agent-coverage.sh 同构）；全 PASS exit 0，任一 FAIL exit 1。
#    断言口径：一律 `grep -cF` 固定字符串计数（禁用正则——锚内 `**` 为字面星号；`|| true` 兜 grep -c 零命中
#    exit 1 在 set -u/严格环境下的误传播）；计数锚=1（唯一落点，重复落点会破坏 grep -c 口径故锁死 =1），
#    区间锚用 ≥n（多落点合法）。负断言命中必须 =0。
# 依赖：bash + grep（零 jq 依赖，零 config 面——53.5 零新 config 键范式）；只读，零写入。
# 备注：本单元 scope 仅新建本脚本 1 文件（禁触碰其他文件）；selftest-registry.tsv 登记行由后续
#      S-unit 追加（registry T02 双向核对：新增未登记脚本→FAIL，故登记必须紧跟落地，勿悬挂）。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"  # [2026-11-29 task-skill-step-followup-20261129] 纪元/键数单一数值源
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
# [task-v171 纪律域搬迁 2026-10-12] Rule 53（根源解决与决策管辖）属纪律域，原文已迁至
#   skills/task-discipline/critical-rules-discipline.full.md（核心 critical-rules.md 只剩 11 条核心规则）；
#   RR-01..RR-05/RR-15/RR-17 的 CRIT 断言改指 CRIT_D；RR-06 的 51.1a 属核心域（Rule 51 在核心保留），
#   仍指 CRIT（跨 home 按断言 target 拆多锚）。断言语义零改动。
CRIT_D="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
SKILLMD="$SKILL_ROOT/SKILL.md"
TPL="$SKILL_ROOT/templates/task_plan.md"
VAR="$SKILL_ROOT/templates/variant/rule-enhancement-type.md"
DISP="$SKILL_ROOT/templates/subagent_dispatch.md"
INIT="$SKILL_ROOT/scripts/init-session.sh"
ATTEST="$SKILL_ROOT/scripts/attest-plan.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'RR-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'RR-%s FAIL %s\n' "$1" "$2"; }

# RR-01 53.1 子条锚 `grep -cF '53.1 **结果级需求全链工序审计'` =1
# 口径：53.1 行首标题字面（子条范式对齐 51/52，行首编号+加粗标题）；=1 锁唯一落点防段落复制漂移。
n="$(grep -cF '53.1 **结果级需求全链工序审计' "$CRIT_D" || true)"
if [ "$n" -eq 1 ]; then ok 01 "critical-rules.md 53.1「结果级需求全链工序审计」=1"; else bad 01 "critical-rules.md 53.1 锚命中=$n（应 =1）"; fi

# RR-02 53.2 子条锚 `grep -cF '53.2 **根治判据'` =1
# 口径：53.2 行首标题字面；根治判据=机制/守卫/载体三选一是本脚本自身存在的依据条款，锚丢=守卫自引用断裂。
n="$(grep -cF '53.2 **根治判据' "$CRIT_D" || true)"
if [ "$n" -eq 1 ]; then ok 02 "critical-rules.md 53.2「根治判据」=1"; else bad 02 "critical-rules.md 53.2 锚命中=$n（应 =1）"; fi

# RR-03 53.3 子条锚 =1 且 收口锚「唯一权威边界」=1
# 口径：「唯一权威边界」是 critic P0 修复的 41.2 四门槛收口字面（原并行判别体系被废除）——53.3 标题在位但收口锚丢
# = 决策管辖二分退回旧并行面（惰性推诿出口），必须同时锁死。
n="$(grep -cF '53.3 **决策管辖二分' "$CRIT_D" || true)"
m="$(grep -cF '唯一权威边界' "$CRIT_D" || true)"
if [ "$n" -eq 1 ] && [ "$m" -eq 1 ]; then ok 03 "critical-rules.md 53.3「决策管辖二分」=1 且「唯一权威边界」=1"; else bad 03 "critical-rules.md 53.3 锚=$n（应 1）或「唯一权威边界」=$m（应 1）"; fi

# RR-04 53.4 子条锚 =1 且 量化锚「三元组」=1
# 口径：「三元组」（彻底路径增量成本/浅路径返工概率及依据/返工成本）是 53.4 返工核算的量化口径字面——
# 丢三元组 = 返工核算退化为「凭感觉选浅路径」，53.4 失去可陈述判据。
n="$(grep -cF '53.4 **返工成本核算' "$CRIT_D" || true)"
m="$(grep -cF '三元组' "$CRIT_D" || true)"
if [ "$n" -eq 1 ] && [ "$m" -eq 1 ]; then ok 04 "critical-rules.md 53.4「返工成本核算」=1 且「三元组」=1"; else bad 04 "critical-rules.md 53.4 锚=$n（应 1）或「三元组」=$m（应 1）"; fi

# RR-05 53.5 子条锚 =1 且 触发面锚「Q7 惰性推诿」≥1 且「Q8 无根治判据」≥1
# 口径：Q7/Q8 是 53.3/53.2 触发面在 26.3 惩罚映射的消费登记字面（登记于 53.5；不扩 26.1 既有 Q1-Q6 枚举）——
# ≥1 而非 =1：Q7/Q8 在 53.3/53.4/53.5 多处合法复现（触发面引用），锁存在性不锁唯一性（防多落点口径误报）。
n="$(grep -cF '53.5 **机制' "$CRIT_D" || true)"
m="$(grep -cF 'Q7 惰性推诿' "$CRIT_D" || true)"
p="$(grep -cF 'Q8 无根治判据' "$CRIT_D" || true)"
if [ "$n" -eq 1 ] && [ "$m" -ge 1 ] && [ "$p" -ge 1 ]; then ok 05 "critical-rules.md 53.5「机制」=1 且 Q7 惰性推诿=$m≥1 且 Q8 无根治判据=$p≥1"; else bad 05 "critical-rules.md 53.5 锚=$n（应 1）或 Q7=$m（应 ≥1）或 Q8=$p（应 ≥1）"; fi

# RR-06 51.1a 载体子句锚 `grep -cF '51.1a **载体双机制'` =1
# 口径：51.1a（task-v131 清账）是本链的计划侧载体条款——生成面注入/锁定四锚门/派发侧需求锚三挂点的权威源，
# 锚丢=整条生成-锁定-派发链失去条款依据（51.1 计划侧零载体判例再犯探测）。
n="$(grep -cF '51.1a **载体双机制' "$CRIT" || true)"
if [ "$n" -eq 1 ]; then ok 06 "critical-rules.md 51.1a「载体双机制」=1"; else bad 06 "critical-rules.md 51.1a 锚命中=$n（应 =1）"; fi

# RR-07 [task-v171 核心瘦身] SKILL.md Rule 53 摘要 bullet → 卫星路由表 task-discipline 行（Rule 53 消费面瘦身后载体）
#   现象：SKILL.md 瘦身后 Critical Rules 摘要 bullet（'Rule 53（根源解决与决策管辖'）移除（Rule 53 属纪律域），命中=0，RR-07 恒 FAIL。
#   根因：非核心域规则摘要 bullet 随瘦身退役；SKILL 侧入口索引=卫星路由表 discipline 行（Rule 53 以区间 53-57 形态覆盖）。
#   修法：改断言路由表 discipline 行 =1（入口索引语义由路由表承载）；Rule 53 条文本体锚由 CRIT_D 侧（RR-20 等）守护。
n="$(grep -cE '^\| task-discipline \|' "$SKILLMD" || true)"
if [ "$n" -eq 1 ]; then ok 07 "SKILL.md 卫星路由表 task-discipline 行 =1（Rule 53 摘要 bullet 瘦身后由路由表承载）"; else bad 07 "SKILL.md 路由表 discipline 行命中=$n（应 =1）"; fi

# RR-08 [task-v171 核心瘦身] 合规清单 C36 行 → 计划模板「根源覆盖表」区块（53.1 载体）+ 卫星路由表 discipline 行
#   现象：C36 合规行随清单表退役，'C36' 命中=0，RR-08 恒 FAIL。
#   根因：Rule 53 消费点（根源覆盖表）的权威载体=templates/task_plan.md「🧮 根源覆盖表」区块（53.1 计划侧载体，
#     task-v131 落地后每计划强制携带）；合规清单表已退役为 G1-G8 核心域表。
#   修法：改断言 templates/task_plan.md 含「根源覆盖表」≥1（载体在位）∧ SKILL.md 路由表 discipline 行 =1（消费面路由）。
n="$(grep -cF '根源覆盖表' "$SKILL_ROOT/templates/task_plan.md" || true)"
r="$(grep -cE '^\| task-discipline \|' "$SKILLMD" || true)"
if [ "$n" -ge 1 ] && [ "$r" -eq 1 ]; then
  ok 08 "计划模板「根源覆盖表」区块=$n ∧ SKILL.md 路由表 discipline 行=$r（C36 消费点瘦身后由模板载体+路由表承载）"
else
  bad 08 "计划模板根源覆盖表=$n（应 ≥1）或路由表 discipline 行=$r（应 =1）（消费点脱钩）"
fi

# RR-09 全集声明演进锚 `grep -cE 'Critical Rules 全集 1-[0-9]+(\+[0-9]+)?'` =1（负断言：'1-51' 残留 =0）
# 口径：SKILL.md 顶部全集声明由 1-51 演进为 1-53（task-v131 新增 53 段）→ 1-54（task-v136 新增 54 段）——
# 正断言锁新字面在位，负断言锁旧字面零残留（残留 = 级联更新漏改，与 knowledge-brief §4「锚级联第 3 次教训」同判例；
# 注意 grep -F 固定匹配不误伤 1-52/1-53 子串，因 '1-51' 为独立字面）。
# [2026-10-05 task-v136 CR P1] 主断言宽容化 1-5[3-9]（对齐 R-09/SR-08/RR-16 宽容正则先例，防下次 1-5x 扩张再钉死）；
# [2026-10-05 task-v138 合并级联] 现状描述（:9 frontmatter 全集声明）随 Rule 54（v136）+Rule 55（v138）并集落地改为 1-55；
# 主断言保持宽容正则 1-5[3-9]（覆盖 1-53/54/55 各纪元，v136「宽容正则优先」先例；v138 侧 1-55 固定锚在合并面让位于宽容锚）；
# 负断言随并集纪元并入 1-53（v138 侧演进：1-53→1-55 演进后旧纪元清单={51,53}，强度不减弱，先例 v127 RC-15 ^50→^52）。
# [2026-10-08 task-v144 合并级联: SKILL References/索引锚演进 1-62（58/59/60/62 落地）,宽容正则扩 6x 纪元]
# 主断言 1-5[3-9]→1-(5[3-9]|6[0-9])（同 SR-08 范式；覆盖 1-53/54/55/58/59/60/62 各纪元）；
# 负断言旧纪元清单并入 1-55（55 系 v138 已替换纪元，强度不减弱）；现状=1-62。
# [2026-10-10 task-v160 合并级联: SKILL 全集声明演进 1-72（Rule 70/72 落地）, 宽容正则追加 7[0-2] 形态（覆盖 1-70/72 各纪元）]
# [2026-10-10 task-v162 合并并集演进: 实态=「Critical Rules 全集 1-7[4-9]」, 主断言宽容正则扩 7x 纪元 1-(5[3-9]|6[0-9]|7[0-4])（B 类宽容锚演进，覆盖 74）；负断言清单 {51,53,55} 强度不变]
# [2026-10-10 task-v156 CR/M 级联] 锚随 SKILL 计数「1-71+73」插入形态宽容化:DCS-11/R-09/RF-07/RR-09/P-05 正则加 `(\+[0-9]+)?` 族（K9）,负断言保留
# [2026-10-10 task-v163 级联: SKILL 全集声明演进 1-75（Rule 75 落地）, 宽容正则 7[0-2]→7[0-5]（覆盖 1-70/72/75 各纪元），判据 =1 不减]
# [2026-10-12 task-v171 分层口径切换] SKILL.md 瘦身后全集声明演进为「Rules 1-80 全集索引」（核心 12 条+10 卫星），
#   旧形态 'Critical Rules 全集 1-NN(+N)' 失配=0；主断言随动演进为 'Rules 1-80 全集索引：' 唯一声明行（=1 语义保持），
#   旧纪元负断言 {51,53,55} 清单保留（宽容正则优先范式延续，演进史注释保留如上）。
# [2026-11-04 task-crossprojauth-20261104 R2/R3: 纪元 1-101 四位顶字面, 顶锚放宽 10[0-9] 窗口 [2026-11-04 task-crossprojauth-20261104-R8: 11x 预放宽] 全集索引锚 Rules 1-[89][0-9]→Rules 1-(8[0-9]|9[0-9]|10[0-9]|11[0-9])（=1 语义保持；负断言 {51,53,55} 不动）
# [task-skill-step-baseline-20261129] 纪元/键数级联：追加 12x 窗口覆盖 Rules 1-121
n="$(grep -cE "Rules $(plan_epoch_regex) 全集索引：" "$SKILLMD" || true)"
m="$(grep -cE '(全集|Rules) 1-(51|53|55)' "$SKILLMD" || true)"  # [2026-10-05 task-v132] 裸 '1-51' 固定匹配被 SKILL:304「51.1-51.7」子串误触（级联第 5 变体：负断言须语境锚定防子串误伤）; [2026-10-05 task-v138] 负断言并入 53（1-53→1-55 演进后旧纪元清单={51,53}，强度不减弱，先例 v127 RC-15 ^50→^52）; [2026-10-08 task-v144] 负断言再并入 55（1-55→1-62 演进后旧纪元清单={51,53,55}，强度不减弱）
if [ "$n" -eq 1 ] && [ "$m" -eq 0 ]; then
  ok 09 "SKILL.md 全集声明「Rules 1-(8x|9x|10x|12x) 全集索引：」=1（1-80..120 宽窗，v171 分层口径）且旧「1-51/53/55」残留=0"
else
  bad 09 "SKILL.md 全集 'Rules 1-121 全集索引：' 命中=$n（应 =1）或旧 1-51 残留=$m（应 =0，级联漏改）"
fi

# RR-10 主模板双区块锚 `grep -cF '🎯 用户需求原文'` =1 且 `grep -cF '🧮 根源覆盖表'` =1
# 口径：task_plan.md 内 51.1 需求原文区块（R 行=53.1 需求锚源）与 53.1 根源覆盖表区块各唯一落点——
# 模板是 51.1a 载体双机制的「模板可见区块」挂点，丢任一区块 = 计划侧载体失守（计划侧零载体判例回归探测）。
n="$(grep -cF '🎯 用户需求原文' "$TPL" || true)"
m="$(grep -cF '🧮 根源覆盖表' "$TPL" || true)"
if [ "$n" -eq 1 ] && [ "$m" -eq 1 ]; then ok 10 "task_plan.md「🎯 用户需求原文」=1 且「🧮 根源覆盖表」=1"; else bad 10 "task_plan.md 🎯 区块=$n（应 1）或 🧮 区块=$m（应 1）"; fi

# RR-11 rule-enhancement 变体区块锚 `grep -cF '🎯 用户需求原文'` =1
# 口径：规则增强类任务 100% 含需求覆盖核对面（变体模板白名单标配）——本任务自身即 rule-enhancement 型，
# 变体丢区块 = 该类计划绕过 51.1 载体（「随维护逐个补齐」的已补齐项被回退探测）。
n="$(grep -cF '🎯 用户需求原文' "$VAR" || true)"
if [ "$n" -eq 1 ]; then ok 11 "rule-enhancement-type.md「🎯 用户需求原文」=1"; else bad 11 "rule-enhancement-type.md 🎯 区块命中=$n（应 =1）"; fi

# RR-12 派发侧需求锚 `grep -cF '需求锚（Rule 51.1a'` =1
# 口径：subagent_dispatch.md 需求锚字段是 51.1a「派发侧锚」的模板挂点（需求相关 S-unit 派发 prompt 必须
# 逐字引用治理 R 条目，禁转译——判例：用户「一个月」被两次改写为「前 72 小时」）；锚丢=派发转译漂移入口重开。
n="$(grep -cF '需求锚（Rule 51.1a' "$DISP" || true)"
if [ "$n" -eq 1 ]; then ok 12 "subagent_dispatch.md「需求锚（Rule 51.1a」=1"; else bad 12 "subagent_dispatch.md 需求锚命中=$n（应 =1）"; fi

# RR-13 生成面注入锚 `grep -cF 'inject_requirement_block'` ≥2（定义+调用）且「根源覆盖表」≥1
# 口径：init-session.sh 的 51.1a 生成面挂点——函数定义（function 行）+ 调用（init 主流程）各 ≥1，
# 合计 ≥2 防「函数写好但零调用」的死代码回归；「根源覆盖表」≥1 锁 critic P1-3 对称性修复（🧮 区块同步注入脚手架，
# 不只有 🎯 单区块）。≥1 口径：多行复现合法（注释/echo），锁存在不锁唯一。
# [2026-12-04 task-gate-fix-20261203-f R2-6] S44 拆分后 inject_requirement_block 定义搬迁至
#   lib/is-render-inject.sh，init-session.sh 仅保留调用。锚聚合 init-session.sh+lib/is-*.sh，语义不变。
_rr13_src="$(cat "$INIT" "$SCRIPT_DIR/lib/is-"*.sh 2>/dev/null)"
n="$(printf '%s' "$_rr13_src" | grep -cF 'inject_requirement_block' || true)"
m="$(printf '%s' "$_rr13_src" | grep -cF '根源覆盖表' || true)"
if [ "$n" -ge 2 ] && [ "$m" -ge 1 ]; then ok 13 "init-session.sh/lib inject_requirement_block=$n≥2（定义+调用）且「根源覆盖表」=$m≥1"; else bad 13 "init-session.sh/lib inject_requirement_block=$n（应 ≥2）或「根源覆盖表」=$m（应 ≥1）"; fi

# RR-14 锁定面门锚：`grep -cF '第 4 锚'` ≥1 且 `grep -cF '[requirement-gate]'` ≥2
# 口径（如实披露）：「第 4 锚」是 critic P1-3 对称性修复的锁定门字面（attest 51.1 三锚 + 53.1 根源覆盖表第 4 锚，
# 非 mini 缺一拒锁 fail-closed）。历史契约漂移记录：原契约要求 attest-plan.sh 含字面函数名
# `check_requirement_block`（≥2，定义+调用），但 Phase 2 S-unit 落盘将锁定门实现为
# [requirement-gate] 内联门（字面 [requirement-gate]×2，无函数名封装，全 skill 目录 grep 零命中——已核）。
# 断言修正为行为锚 [requirement-gate] ≥2：锁「锁定门存在且双命中（mini 豁免行 + OK 行）」这一行为面，
# 不锁内部实现结构（函数封装与否）。
n="$(grep -cF '第 4 锚' "$ATTEST" || true)"
m="$(grep -cF '[requirement-gate]' "$ATTEST" || true)"
if [ "$n" -ge 1 ] && [ "$m" -ge 2 ]; then ok 14 "attest-plan.sh「第 4 锚」=$n≥1 且 [requirement-gate]=$m≥2"; else bad 14 "attest-plan.sh「第 4 锚」=$n（应 ≥1）或 [requirement-gate]=$m（应 ≥2）"; fi
# 注：2026-10-05 主进程裁定：断言测行为锚非内部结构（Phase 2 实现为内联门）

# RR-15 负断言 `grep -cF '或无客观判据的真实偏好二选'` =0（critic P0 修复钉住）
# 口径：53.3 定稿已将决策管辖判别面从「代理可判四项 OR 无客观判据的真实偏好二选」收口为
# 41.2 G1-G4 四门槛唯一权威边界（真实偏好二选归 G4 语义级目标分叉，不再作并行出口）——
# 旧字面复现 = 判别面被偷改回并行体系（防自设出口的回归探测，命中即 P0 漂移 FAIL）。
n="$(grep -cF '或无客观判据的真实偏好二选' "$CRIT_D" || true)"
if [ "$n" -eq 0 ]; then ok 15 "critical-rules.md 旧判别面字面「或无客观判据的真实偏好二选」=0（critic P0 收口钉住）"; else bad 15 "critical-rules.md 旧判别面字面命中=$n（应 =0，53.3 唯一权威边界被破——P0 漂移）"; fi

# RR-16 SKILL.md 索引行全集括注锚（防级联漏改，CR P1-2）
# 口径：:266 索引行「详见 critical-rules.full.md（Rules 1-39…）」为 LLM 读取入口的全集声明行——
# 历史级联漏改判例（锚级联第 3 次教训 §4 + task-v131 CR P1-2：Rule 50/52/53 新增后括注停摆于逐号
# 「Rule 40/41/…/51」漏 50/52/53）已改简洁括注「含 Rule 40-53 全集」。断言：索引行（'（Rules 1-39' =1 定位）
# 须同时含「Rule 40-5[3-9]」（或至少含 50 与 53 两个号=逐号式括注的兜底判定）——防下次全集扩张时索引行再次脱钩。
# [2026-10-05 task-v136 S2 级联: 括注演进「40-54 全集」, 主断言宽容化 40-5[3-9]（宽容正则优先）, 兜底判定保留]
# [2026-10-05 task-v138 合并级联: 括注演进「40-55 全集」（Rule 55 落地），宽容正则 40-5[3-9] 仍覆盖 40-55，主断言保持宽容（v136 先例；v138 侧 40-55 固定锚在合并面让位于宽容锚，兜底判定不变）]
# [2026-10-08 task-v144 合并级联: SKILL References/索引锚演进 1-62（58/59/60/62 落地）,宽容正则扩 6x 纪元]
# [2026-10-10 task-v158 source-anchor-discipline: SKILL.md:288 实态=「含 Rule 40-71 全集」, 宽容正则扩 7x 纪元 5[3-9]|6[0-9]|7[0-1]（同 SR-08 范式）]
# [2026-10-10 task-v162 合并并集演进: 实态=「含 Rule 40-74 全集」, 7x 纪元上界 7[0-1]→7[0-4]（B 类宽容锚演进，覆盖 74；兜底判定保留）]  # [2026-10-11 task-v166 纪元演进] 7x 上界 7[0-4]→7[0-6]（覆盖 40-53..40-76）
# [2026-10-11 task-v169 纪元演进] 全集 1-80 纪元（Rule 80 落地）：主断言 ERE 并列集 40-(5[3-9]|6[0-9]|7[0-6]) 末尾追加成员 80 → 40-(5[3-9]|6[0-9]|7[0-6]|80)（兜底判定「同时含 50 与 53」保留不变）
# 定位面同步：:273 索引行括注已演进「含 Rule 40-62 全集」（'（Rules 1-39' 定位失配→'详见 `critical-rules.full.md`' 定位，=1）；
# 主断言 40-5[3-9]→40-(5[3-9]|6[0-9]|7[0-6])（同 SR-08/RR-09 范式，覆盖 40-53/54/55/62/71/74 各纪元）；兜底判定保留。
# [2026-10-12 task-v171 核心瘦身] 索引行锚重定向：References 表 critical-rules.md 行措辞演进——
#   旧「详见 `critical-rules.full.md`（Critical Rules …（含 Rule 40-NN 全集）」随瘦身重写退役；
#   现存载体=References 表行「| `critical-rules.full.md` | Critical Rules 核心域 1-80 全集索引（12 条核心全文+分层架构说明+卫星路由索引） |」。
#   修法：idxn 锚改 'critical-rules.md` | Critical Rules 核心域'（=1）+ 行内含 '1-8[0134]'（全集括注演进口径，防级联漏改语义保持）。
# [2026-11-04 task-crossprojauth-20261104 R2/R3: 纪元 1-101 四位顶字面, 顶锚放宽 10[0-9] 窗口 [2026-11-04 task-crossprojauth-20261104-R8: 11x 预放宽] 行内全集括注 1-[89][0-9]→1-(8[0-9]|9[0-9]|10[0-9]|11[0-9])
# [2026-11-28 FIX-2 R1 重指向（SKILL 瘦身迁移）] SKILL.md References 从表格行改为 bullet 行，锚同时接受两种形态。
# [task-skill-step-baseline-20261129] 纪元/键数级联：追加 12x 窗口覆盖 Rules 1-121
idxn="$(grep -cE 'critical-rules.md[` :].*Critical Rules 核心域' "$SKILLMD" || true)"
idxline="$(grep -E 'critical-rules.md[` :].*Critical Rules 核心域' "$SKILLMD" | head -1 || true)"
if [ "$idxn" -ge 1 ] && printf '%s' "$idxline" | grep -qE "$(plan_epoch_regex)"; then
  ok 16 "SKILL.md critical-rules.md 核心域行>=$idxn 且含「1-(8x|9x|10x|12x)」全集括注（1-80..120 宽窗，FIX-2 兼容表格/bullet）"
else
  bad 16 "SKILL.md critical-rules.md 核心域行命中=$idxn（应 >=1）或行内未含 1-8x/9x/10x/12x 全集括注（级联漏改）"
fi

# RR-17 critical-rules.md 侧 Rule 53 区块锚 `grep -c '^### 53 '` =1
# 口径：条款侧区块标题锚（与 RR-07 SKILL 侧摘要 bullet 对称）——SKILL 索引行声明「Rule 40-54 全集」但条款侧
# 无 53 区块 = 索引指向虚空（挂空锚）；=1 锁唯一落点（与 RR-01..05 子条锚同口径，防 53 段复制漂移）。
n="$(grep -c '^### 53 ' "$CRIT_D" || true)"
if [ "$n" -eq 1 ]; then ok 17 "critical-rules.md 区块锚「^### 53 」=1（索引行 40-54 全集的条款侧落点在位）"; else bad 17 "critical-rules.md 区块锚「^### 53 」命中=$n（应 =1，索引行挂空锚/条款侧缺失）"; fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
