#!/usr/bin/env bash
# selftest-requirement-coverage.sh — task-v129 S5: Rule 51 需求覆盖与完成声称门控静态守护
# 范式对齐 selftest-lane-advancement.sh（SCRIPT_DIR/SKILL_ROOT 定位、ok()/bad() 结构、Total 行、FAIL>0 exit 1 全同构），task-v129 S5 产出。
# 用途：静态断言 Rule 51 十三子条（51.1-51.13，critical-rules.md）+ SKILL.md 摘要 bullet/C35 合规行 + delivery-summary.md 需求覆盖核对区块 [2026-10-05 task-v133] 51.8 新增, 七→八子条（51.1-51.8；51.8 未测试就声称完成禁令，级联 43.5/43.6+53.5-Q9+SKILL C37）
#      全部落点在位且既有主锚未破坏（36.5 纯增量守护），并确认零新 config 键（properties=42，[2026-10-08 task-v144 合并级联] 40→42，v145 合法新增 2 键，与 43.4/44.4/47.4 口径同步）。
# 输入：task-planner/critical-rules.full.md、task-planner/SKILL.md、task-planner/templates/delivery-summary.md、task-planner/config.json
#      （只读，grep/jq，零写入）。
# 输出：RC-01..RC-28 逐行 PASS/FAIL + 末行 Total；全 PASS exit 0，任一 FAIL exit 1（jq 缺失时 RC-13 打 SKIPPED 不 FAIL，
#      与 selftest-lane-advancement.sh LA-14 / reliability-institution R-12 先例一致）。
# 依赖：bash + grep + awk；registry 自登记校验 RC-14；config.json 键数校验需 jq（缺失降级 SKIPPED，fail-open 非静默——打印提示行）。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"  # [2026-11-29 task-skill-step-followup-20261129] 纪元/键数单一数值源
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
SKILLMD="$SKILL_ROOT/SKILL.md"
TDEL="$SKILL_ROOT/templates/delivery-summary.md"
CONFIG="$SKILL_ROOT/config.json"
REG="$SKILL_ROOT/scripts/selftest-registry.tsv"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'RC-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'RC-%s FAIL %s\n' "$1" "$2"; }

# RC-01 Rule 51 十三子条（51.1-51.13）锚 `grep -c '^51\.'` ≥7
# What：断言 51.1-51.13 十三条子条主体行（行首 '51.N'）在位。
# Why：锁 Rule 51 条款本体未被裁剪/重排——十三子条（51.1-51.13；task-v132 增补 51.7 纠正=回锚重译；task-v133 增补 51.8 未测试就声称完成禁令；本次事故判例 videop1 beka-trailer 增补 51.9-51.13 可计数交付物全 R 化/计数型交付禁 0 产出/留口逐字让步锚/媒体计数条目/机制）
#      是需求原文锚定/覆盖判据/核对表/自缩水禁令/前置盘点的唯一文本落点，
#      缺任一子条 = 需求覆盖门控条款失守（防后续任务改写 critical-rules.md 时误删 51.x 段）。
# [2026-10-05 task-v132/Phase4 P2] 口径 6→7: 51.7 增量后「六子条」枚举过期（P2-ALIGN-3），
#      断言阈值同步升 -ge 7 锁死新口径（实测 critical-rules.md 行首 51. 锚计数=8: 51.1/51.1a/51.2-51.7）。
n="$(grep -cE '^[[:space:]]*51\.' "$CRIT" || true)"
if [ "$n" -ge 7 ]; then ok 01 "critical-rules.md Rule 51 子条锚 $n ≥7"; else bad 01 "critical-rules.md Rule 51 子条数 $n（应 ≥7）"; fi

# RC-02 Rule 51 标题锚 `grep -q '^### 51 '`
# What：断言 '### 51 ' 章节标题行在位。
# Why：标题行是 44/45/46/47/49 范式（章节标题+子条）的识别锚——丢了标题，Rule 51 会退化为无主条款（防章节误删/标题降级为普通段落）。
# [2026-11-28 FIX-2 R1 重指向/归一适配] 核心规则标题归一为 `### Rule N ...`（DEF-06），断言接受新旧格式。
if grep -qE '^### (Rule )?51 ' "$CRIT"; then
  ok 02 "critical-rules.md Rule 51 标题锚在位"
else
  bad 02 "critical-rules.md Rule 51 标题锚缺失（### 51 未命中）"
fi

# RC-03 需求原文锚定语义锚 `grep -q '需求原文锚定'`
# What：断言「需求原文锚定」核心语义在 critical-rules.md 在位。
# Why：需求原文锚定是 Rule 51 的第一原则（完成声称必须回到用户原始指令逐条核对）——语义锚缺失 = 门控失去判据源（防 51.x 降格为无锚泛文）。
if grep -q '需求原文锚定' "$CRIT"; then
  ok 03 "critical-rules.md「需求原文锚定」语义锚在位"
else
  bad 03 "critical-rules.md「需求原文锚定」缺失（Rule 51 核心判据失守）"
fi

# RC-04 覆盖判据语义锚 `grep -q '覆盖判据'`
# What：断言「覆盖判据」判定语义在 critical-rules.md 在位。
# Why：覆盖判据是 51.x 的判定标准（每条需求必须有可观察证据才算覆盖）——缺失 = 门控失去量化判据（防判定标准被裁剪成纯声明）。
if grep -q '覆盖判据' "$CRIT"; then
  ok 04 "critical-rules.md「覆盖判据」语义锚在位"
else
  bad 04 "critical-rules.md「覆盖判据」缺失（51.x 判定标准失守）"
fi

# RC-05 需求覆盖核对表语义锚 `grep -q '需求覆盖核对表'`
# What：断言「需求覆盖核对表」登记面语义在 critical-rules.md 在位。
# Why：核对表是完成声称的强制登记产物（delivery-summary.md 是其模板载体）——条款内未声明核对表 = 登记行为失去权威源锚定（防 51.x 登记语义被裁剪）。
if grep -q '需求覆盖核对表' "$CRIT"; then
  ok 05 "critical-rules.md「需求覆盖核对表」语义锚在位"
else
  bad 05 "critical-rules.md「需求覆盖核对表」缺失（完成声称登记面失守）"
fi

# RC-06 自缩水禁令语义锚 `grep -q '自缩水禁令'`
# What：断言「自缩水禁令」边界条款在 critical-rules.md 在位。
# Why：自缩水禁令是 Rule 51 相对既有规则（§四 防漂移）的独有增量语义（执行中禁止把需求范围越缩越小）——缺失 = 门控失去负向约束（防 51.x 被裁剪成正向声明）。
if grep -q '自缩水禁令' "$CRIT"; then
  ok 06 "critical-rules.md「自缩水禁令」语义锚在位"
else
  bad 06 "critical-rules.md「自缩水禁令」缺失（51.x 负向约束失守）"
fi

# RC-07 前置盘点语义锚 `grep -q '前置盘点'`
# What：断言「前置盘点」条款语义在 critical-rules.md 在位。
# Why：前置盘点是 Rule 51 的执行前置动作（动手前盘点需求全集与既有落点）——缺失 = 门控只查终态不查起点（防 51.x 前置段被裁剪）。
if grep -q '前置盘点' "$CRIT"; then
  ok 07 "critical-rules.md「前置盘点」语义锚在位"
else
  bad 07 "critical-rules.md「前置盘点」缺失（51.x 前置动作失守）"
fi

# RC-08 零新 config 键承诺锚 `grep -q '零新 config 键'`
# What：断言「零新 config 键」机制承诺文本在 critical-rules.md 在位。
# Why：Rule 51 判定面纯 LLM 行为 + 静态守护（与 43.4/44.4/47.4 同范式）——承诺文本缺失 = 机制层约束无据可依（防后续任务给 51 加机器触发键）。
if grep -q '零新 config 键' "$CRIT"; then
  ok 08 "critical-rules.md「零新 config 键」承诺锚在位"
else
  bad 08 "critical-rules.md「零新 config 键」缺失（机制承诺失守）"
fi

# RC-09 [task-v171 核心瘦身] SKILL.md 摘要 bullet 锚（措辞演进：「Rule 51（需求覆盖与完成声称门控」→「Rule 51 需求覆盖与完成声称」指针 bullet）
#   现象：SKILL.md 瘦身后 Critical Rules 指针段 bullet 去全角括号措辞（'**Rule 51 需求覆盖与完成声称**：需求原文逐字锚+R→VC 映射；
#     自缩水禁令；未测试禁声称完成'），旧字面零命中，RC-09 恒 FAIL。Rule 51 属核心在位规则（SKILL 侧 bullet 保留）。
#   修法：锚随现措辞演进为 'Rule 51 需求覆盖与完成声称'（≥1），入口索引语义不变。
if grep -q 'Rule 51 需求覆盖与完成声称' "$SKILLMD"; then
  ok 09 "SKILL.md Rule 51 指针 bullet 在位（措辞演进后锚）"
else
  bad 09 "SKILL.md Rule 51 指针 bullet 缺失（Critical Rules 列表未联动）"
fi

# RC-10 [task-v171 核心瘦身] 合规清单 C35 行 → 终验交付段「逐条复验 VC」行（Rule 51 完成声称核对消费面现存载体）
#   现象：合规清单 C35 行随清单表退役（表→G1-G8 核心域表，G 表未单列需求覆盖行），命中=0，RC-10 恒 FAIL。
#   根因：Rule 51 完成声称核对在瘦身后由终验交付段「Read verification.md，逐条复验 VC（每条带证据路径）」承载。
#   修法：改断言终验交付段含 '逐条复验 VC' ≥1（消费点语义由终验行承接）。
if grep -q '逐条复验 VC' "$SKILLMD"; then
  ok 10 "SKILL.md 终验交付段含逐条复验 VC 行（C35 合规面瘦身后由终验行承载）"
else
  bad 10 "SKILL.md Rule 51 消费点未联动（逐条复验 VC 行缺失）"
fi

# RC-11 SKILL.md 主锚守护 `grep -c 'Critical Rules 1-65'` ≥1 且 `grep -c '1-39'` = 0
# What：断言 SKILL.md 内 `Critical Rules 1-65` 字面命中数 ≥1（新主 label），且旧 `1-39` 变体命中数为 0（关键负断言）。
# Why：主锚字面是 selftest-self-resolution.sh SR-07 的断言对象——SKILL.md L273 References 行 label 已由前序级联单元演进为
#      「Critical Rules 1-65」（含 Rule 40-65 全集），旧 'Rules 1-39'=2 锚对象已不存在（实测命中 0）；
#      演进为 TS-05/SR-07 范式（≥1 新 label + 旧变体负断言），与 selftest-lane-advancement.sh LA-12 同口径。
# [2026-10-08 task-v144 合并级联] 'Rules 1-39'=2 + '1-40'=0 → 'Critical Rules 1-62'≥1 + '1-39'=0：SKILL.md L273 锚已演进为 Critical Rules 1-62（SR-07/TS-05 同批演进），本锚同步
# [2026-10-08 task-v147 合并级联] '1-62'→'1-63'：Rule 63 已由 task-v147 合法落地（63.1-63.6 实测六子条），锚同步演进
# [2026-10-08 task-v147 第二代级联] '1-63'→'1-64'：Rule 64 已由 task-v148 落地（64.1-64.6），锚同步演进
# 2026-10-08 task-v149 Rule 65 落地演进（1-64→1-65）：Rule 65 已由 task-v149 落地（65.1-65.8），锚同步演进
# [2026-10-09 task-v151 S4 钉值级联] '1-65'→'1-66'：Rule 66 已由 task-v151 落地（66.1-66.6），SKILL.md 三处 1-65 计数级联为 1-66，锚同步演进
# [2026-10-09 task-v152 Rule 67 落地] '1-65'→'1-67'：Rule 67 已由 task-v152 落地，四索引文档锚同步演进
# [2026-10-09 task-v153 级联单元] '1-66'→'1-68'：Rule 68 已由 task-v153 落地（68.1-68.7 计划期并行调度），SKILL.md 计数锚级联 1-68，锚同步演进
# [2026-10-10 task-v154 合并并集演进] '1-68'→'1-71'：task-v153 Rule 68 与 task-v154 Rule 69 合流落地，SKILL 章节引言行最终态 1-71
# [2026-10-10 task-v160 新纪元宽容演进] 钉值 '1-69' → 宽容形态 'Critical Rules 1-(6[0-9]|7[0-2])'：
#   task-v160 Rule 70/72 落地后 SKILL.md 主锚演进为 'Critical Rules 1-72'（:9/:295/:380 三处），旧钉值 '1-69' 命中 0 → 误报漂移；
#   改为覆盖 1-69/1-72 的宽容 regex（保留「1-39 变体=0」负向检查不动），与 selftest-lane-advancement.sh LA-12 同口径。
# [2026-10-10 task-v162 合并并集演进] '1-71'→'1-7[4-9]'：task-v162 Rule 74（变更吸收三判）合流落地，字面锚同步（A 类机械替换）
# [2026-10-11 task-v166 纪元再扩] 旧钉值→'1-7[4-9]'：Rule 76 落地，SKILL.md 主锚演进为 'Critical Rules 1-76'，宽容 regex 覆盖 74-79
# [2026-10-11 task-v169 Rule 80 落地纪元扩展] '1-7[4-9]'→'1-[7-8][0-9]'：Rule 80 已由 task-v169 落地，SKILL.md 全集索引演进至 1-80，宽容锚覆盖 1-7X..1-8X 纪元（判据 ≥1 不变，负断言 1-39=0 保留）
# [2026-10-10 task-v160 合并并集: 取 v160 宽容锚，Rule 72 落地 1-72 纪元]
# [2026-10-10 task-v163 级联: SKILL 计数演进 1-72→1-75（Rule 75 落地）, 主锚宽容正则扩 7[0-5] 纪元，判据 ≥1 不减]
# [2026-10-10 task-v162 合并并集演进] '1-71'→'1-74'：task-v162 Rule 74（变更吸收三判）合流落地，字面锚同步（A 类机械替换）——v163 主断言演进为宽容正则后保留本注释（AD-12 _pin_lit 'Critical Rules 1-74' 历史字面在位）
# [2026-10-12 task-v171 分层口径切换] SKILL.md 瘦身后全集声明演进为「Rules 1-80 全集索引」（核心 12 条+10 卫星），
#   旧主锚 'Critical Rules 1-[7-8][0-9]'（区间字面）零命中；随动演进为 '1-8[0134]' 全集口径锚（SR-07/TS-05/LA-12 同批切换；task-v170 并集 max 口径覆盖 1-81，
#   grep -cE 口径与四脚本统一——AD-12 pinning 机制钉 live 锚形态，防部分演进漂移），1-39 负断言保留。
# [2026-11-04 task-crossprojauth-20261104 R2/R3: 纪元 1-101 四位顶字面, 顶锚放宽 10[0-9] 窗口 [2026-11-04 task-crossprojauth-20261104-R8: 11x 预放宽] 主锚旧字面→plan_epoch_regex() 窗口（1-39 负断言不动）
# [task-skill-step-baseline-20261129] 纪元/键数级联：追加 12x 窗口覆盖 Rules 1-121；[task-skill-step-followup-20261129] 改读 plan_epoch_regex() 单一数值源
n="$(grep -cE "$(plan_epoch_regex)" "$SKILLMD" || true)"
if [ "$n" -ge 1 ] && [ "$(grep -c '1-39' "$SKILLMD" || true)" -eq 0 ]; then
  ok 11 "SKILL.md 主锚 '$(plan_epoch_regex)' 全集口径 ≥1（纪元窗由 plan_epoch_regex() 派生）且 '1-39' 变体 0（SR-07 同步演进）"
else
  bad 11 "SKILL.md 主锚漂移（纪元锚=$n 应 ≥1 / 1-39 变体非 0，SR-07 主锚被改动）"
fi

# RC-12 delivery-summary.md 需求覆盖区块锚 `grep -q '需求覆盖核对'` 且 `^## [1-5].` 区块数 =5
# What：断言 delivery-summary.md 含「需求覆盖核对」区块，且既有 5 个编号区块（^## N.）未被新增/删除。
# Why：delivery-summary.md 是 51.x 核对表模板载体——区块缺失 = 模板与条款脱钩；区块数 ≠5 说明模板被重构增删区块（防模板面漂移）。
n="$(grep -cE '^## [1-5]\.' "$TDEL" || true)"
if grep -q '^## 需求覆盖核对（Rule 51.3' "$TDEL" && [ "$n" -eq 5 ]; then
  ok 12 "delivery-summary.md「需求覆盖核对」区块在位且编号区块数 =5"
else
  bad 12 "delivery-summary.md「需求覆盖核对」缺失或编号区块数=$n（应 =5）"
fi

# RC-13 零新 config 键——properties 键数 = 42（[2026-10-08 task-v144 合并级联] 40→42：v145 已合法新增 2 键，基线键数同步；同 43.4/44.4/47.4/TS-12 口径；jq 缺失打 SKIPPED 不 FAIL）
# What：断言 config.json .properties 顶层键数保持 plan_config_key_count()（Rule 51 判定面纯 LLM 行为 + 静态守护，零机器触发面，故 Rule 51 自身不得新增 config 键；基线含 v145 合法新增的 2 键）。
# Why：51.x 承诺"零新 config 键"——键数偏离基线 = 有人给需求覆盖门控加了机器门控键，突破既定零新键范式，属机制漂移（需走 36 条款流程）。
#      jq 缺失 fail-open 打 SKIPPED（沿用 LA-14/R-12 先例：无 jq 属环境降级非内容漂移，不误报 FAIL；打印提示行非静默）。
# [task-skill-step-baseline-20261129] 纪元/键数级联：合法新增 step_baseline_enforce 1 键 54→55；[task-skill-step-followup-20261129] 改读 plan_config_key_count() 单一数值源
_KC="$(plan_config_key_count)"
if command -v jq >/dev/null 2>&1; then
  keys="$(jq '.properties | length' "$CONFIG" 2>/dev/null || true)"
  if [ "$keys" = "$_KC" ]; then ok 13 "config.json properties 键数 $_KC（基线含 v145 2 键 + task-v172 合法新增 2 键；P-01 合法新增 evidence_anchor_enforce 1 键 46→47；step_baseline_enforce 54→55）"; else bad 13 "config.json properties 键数=$keys（应 $_KC，未授权新键）"; fi # [task-align-mandatory-step-20261123] 合法新增 align_anchor_enforce 1 键 53→54; [task-skill-step-baseline-20261129] step_baseline_enforce 54→55
else
  printf 'RC-13 SKIPPED jq 缺失，无法校验 config.json 键数（安装 jq 后重跑）\n'
fi

# RC-14 registry 自登记锚：selftest-registry.tsv 第 1 字段含本脚本名
# What：断言 selftest-registry.tsv 数据行（NR>1）第 1 列含 'selftest-requirement-coverage.sh'。
# Why：本脚本自身必须在 registry 登记（selftest-registry.sh 会校验"未登记脚本"与"孤儿登记"双向一致）——
#      自引用断言 = 防止 registry 行被误删而 selftest-registry.sh 尚未覆盖本脚本期间的盲区（防登记面漏项）。
if awk -F'\t' 'NR>1{print $1}' "$REG" | grep -q 'selftest-requirement-coverage.sh'; then
  ok 14 "registry.tsv 已登记 selftest-requirement-coverage.sh"
else
  bad 14 "registry.tsv 未登记 selftest-requirement-coverage.sh（registry 漏项）"
fi

# RC-15 负断言 `grep -c '^66\.'` =0（[2026-10-08 task-v144 合并级联] 防线前移 '^56.'→'^63.'：Rule 56 已被 task-v140 合法落地 56.1-56.5（实测 5 子条），
#      且 57/58/59/60/62 号均已落地、61 预留未落地（SKILL.md L9 括注明示），负断言对象演进为下一个未用编号 '66.'，=0 保持负断言语义：防顺手创建未登记新号）
# What：断言 critical-rules.md 内行首 '66.' 子条命中数为 0（66 号未被误占）。
# Why：56-62 号均已合法落地（56 用户指令优先/57 迭代测试轮次/58 调研证据纪律/59 拆分粒度硬门/60 主动解决问题/62 四文件罗盘，61 预留）——
#      若 '66.' 出现说明他任务并行插入了 Rule 66，本任务的编号假设被破坏，需重新对齐条款号（防编号冲突/并行任务踩踏）。
# [task-v125 S5 演进重锚] '^52.'→'^53.'（Rule 52 被 task-v125 S2 合法落地 52.1-52.4，负断言改锁后继号 53，语义不反转，先例同 v127 ^50→^52，2026-10-04）
# [task-v131 演进重锚] '^53.'→'^54.'：Rule 53 已落地（53.1-53.5），防线前移至 54（先例 v125 S5），2026-10-05
# [2026-10-05 task-v136 S2 级联] '^54.'→'^55.'：Rule 54 被本任务 S1 合法落地（54.0-54.6），防线前移至 55（先例 v125 S5/v131 重锚）
# [2026-10-05 task-v138 合并级联] '^55.'→'^56.'：Rule 55 被 task-v138 合法落地（55.1-55.6），防线前移至 56（先例 v125 S5/v131 重锚）
# [2026-10-08 task-v144 合并级联] '^56.'→'^63.'：Rule 56 被 task-v140 合法落地（56.1-56.5）且 57/58/59/60/62 已落地、61 预留，防线前移至 63（先例 v125 S5/v131/v136/v138 重锚）
# [2026-10-08 task-v147 合并级联] '^63.'→'^64.'：Rule 63 已由 task-v147 合法落地（63.1-63.6 实测六子条），防线前移至 64（先例 v125 S5/v131/v136/v138/v144 重锚）
# [2026-10-08 task-v147 第二代级联] '^64.'→'^65.'：Rule 64 已由 task-v148 落地（64.1-64.6），防线前移至 65
# 2026-10-08 task-v149 Rule 65 落地演进（1-64→1-65）：Rule 65 已由 task-v149 落地（65.1-65.8），防线前移至 66
# [2026-10-09 task-v151 S4 钉值级联] '^66.' =0 → =6：Rule 66 已由 task-v151 合法落地（66.1-66.6 六子条），
#   本负断言原为「防顺手创建下一未用号」，Rule 66 落地后该假设失效；按 D2 同法改为全文件面 ^66. 计数 =6
#   （与 selftest-goal-unit-goal-mode.sh G-02 同口径），保持「66 号已合法登记」正向锚定。
n="$(grep -c '^66\.' "$CRIT" || true)"
if [ "$n" -eq 6 ]; then ok 15 "critical-rules.md '66.' 子条命中 6（Rule 66 已合法落地 66.1-66.6，task-v151 钉值级联重锚）"; else bad 15 "critical-rules.md '66.' 子条命中=$n（应 =6，Rule 66 落地或条款被裁）"; fi

# RC-16..20 共用的被测对象定位（task-v132 G1/G2 产出脚本，均为 worktree 内本目录文件）
CC_SCRIPT="$SCRIPT_DIR/check-complete.sh"      # RC-18/19/20：worktree 版 check-complete.sh（R-COVERAGE 门载体）
LINT="$SCRIPT_DIR/check-window-consistency.sh" # RC-17：窗口口径 lint（G2 机制化产物）

# RC-16 51.7 文本锚（task-v132 R2 锚：纠正=回锚重译 + 72h 事故判例 + 报告路径）
# What：断言三锚各恰好命中 1 次——① '51.7 **纠正=回锚重译'（51.7 子条标题行，=1 防重复插入/误删）；
#      ② '一个月→72小时两次改写'（72h 事故判例锚，防判例被裁剪——判例是 51.7 的行为证据）；
#      ③ 'incident-reports/-72h-instruction-mutation.md'（事故报告路径锚，防取证链断链——判例须可溯回事故报告）。
# Why：R 锚「51.7 文本锚」= 51.7 条款本体的最小文本守护（=1 口径同 RC-02 标题锚精确单点；
#      判例/报告路径成对守护防"条款在但证据没了"的脱锚）。
# [2026-12-11 S88 语义锚] 报告路径锚原含日期前缀 '2026-10-05-72h-instruction-mutation.md'，该日期已随 S88 出处锚清理移除，
#   路径现为 'plans/incident-reports/-72h-instruction-mutation.md'；改锚目录+文件名 'incident-reports/-72h-instruction-mutation.md'
#   ——取证链语义（事故报告真实路径）不变，=1 判据不降。
_rc16_a="$(grep -c '51\.7 \*\*纠正=回锚重译' "$CRIT" || true)"
_rc16_b="$(grep -c '一个月→72小时两次改写' "$CRIT" || true)"
_rc16_c="$(grep -c 'incident-reports/-72h-instruction-mutation\.md' "$CRIT" || true)"
if [ "$_rc16_a" -eq 1 ] && [ "$_rc16_b" -eq 1 ] && [ "$_rc16_c" -eq 1 ]; then
  ok 16 "critical-rules.md 51.7「纠正=回锚重译」=1 且判例锚「一个月→72小时两次改写」=1 且事故报告路径 =1"
else
  bad 16 "critical-rules.md 51.7 三锚计数异常: 标题=$_rc16_a 判例=$_rc16_b 报告路径=$_rc16_c（应各 =1）"
fi

# RC-17 窗口口径 lint 正/负例（task-v132 R2 锚：check-window-consistency.sh 行为守护）
# What：三断——① 脚本在位且可执行（-f + -x，G2 机制载体不得被删/去执行位）；
#      ② 正例：mktemp 夹具（锚 R 行=「一个月」月族；载荷含「30天」=同族异值）→ exit 0（同族转写差不警报）；
#      ③ 负例：同锚夹具，载荷换成「7 天」（周族跨族词）且行内无豁免语境词（判例/事故/incident-reports）
#      → exit 1（⚠ 跨族冲突警报）。夹具全部脚本内自建（mktemp 子目录），跑毕删除，零外部依赖。
# Why：R 锚「lint 正/负例」= lint 判定语义的行为级守护（防词表/判定被改写后正负例漂移）；
#      正例锁「同族异值不 exit 1」（warn 级起步口径=FMEA F2 兜底），负例锁「跨族+无豁免必警报」
#      （72h 事故主形态：锚=一个月、载荷被改写 7 天 → 必须拦）。
LINT_POS="$(mktemp -d "${TMPDIR:-/tmp}/wlint-selftest.XXXXXX")"
LINT_NEG="$(mktemp -d "${TMPDIR:-/tmp}/wlint-selftest.XXXXXX")"
for _d in "$LINT_POS" "$LINT_NEG"; do
  mkdir -p "$_d/subagent-state"
  printf '%s\n' \
    '# 窗口 lint 夹具 task_plan' \
    '' \
    '## 🎯 用户需求原文（Rule 51.1 锚定）' \
    '' \
    '- **R1**: 「交付周期以一个月为窗口口径（锚=月族）。」' \
    '' \
    '## Phases' \
    '' \
    '### Phase 1: 执行' \
    '- **Status:** complete' \
    > "$_d/task_plan.md"
done
# 正例载荷：锚族内异值「30天」（同族纠正候选=advisory，不 exit 1）；载荷面=subagent-state/*.md
# （lint 载荷扫描区，check-window-consistency.sh 只扫该目录+计划全文，载荷须落此才计数）
printf '%s\n' \
  '# 载荷（正例）：计量窗口=30天（月族异值，非跨族）' \
  '- [x] 跑批完成，窗口口径按 30天 归并登记。' \
  > "$LINT_POS/subagent-state/01-executor.md"
# 负例载荷：跨族词「7 天」无豁免语境（72h 事故改写形态的窗口词版）
printf '%s\n' \
  '# 载荷（负例）：计量窗口被改写' \
  '- [x] 跑批完成，窗口口径按 7 天 归并登记。' \
  > "$LINT_NEG/subagent-state/01-executor.md"
_lint_pos_rc=0; _lint_pos_out="$(bash "$LINT" "$LINT_POS" 2>&1)" || _lint_pos_rc=$?
_lint_neg_rc=0; _lint_neg_out="$(bash "$LINT" "$LINT_NEG" 2>&1)" || _lint_neg_rc=$?
rm -rf "$LINT_POS" "$LINT_NEG"
if [ -f "$LINT" ] && [ -x "$LINT" ] && [ "$_lint_pos_rc" -eq 0 ] && [ "$_lint_neg_rc" -eq 1 ] \
   && ! printf '%s\n' "$_lint_pos_out" | grep -q '⚠' \
   && printf '%s\n' "$_lint_neg_out" | grep -q '⚠'; then
  ok 17 "check-window-consistency.sh 在位可执行; 正例(锚=一个月 载荷=30天 同族) exit=0 无⚠; 负例(载荷=7天 无豁免) exit=1 有⚠"
else
  bad 17 "窗口 lint 守护异常: 在位=$([ -f "$LINT" ] && [ -x "$LINT" ] && echo yes || echo no) 正例exit=$_lint_pos_rc(应0) 负例exit=$_lint_neg_rc(应1)"
fi

# RC-18 R-COVERAGE 门锚（task-v132 G1：check-complete.sh 内 rcov-gate 段在位）
# What：断言 check-complete.sh 含 'R-COVERAGE' 字面 ≥1（门段注释/文案锚）且含 'rcov-gate' 字面 ≥1
#      （门输出统一前缀锚=门行为存在的可 grep 证据）。
# Why：R 锚「R-COVERAGE 门锚」= 终验门控落点的静态守护（防后续任务重构 check-complete.sh 时
#      误删 R-COVERAGE 段——门没了=缺行/裸 uncovered 负例重新全链绿灯，72h 事故形态回归）；
#      双字面（语义名+输出前缀）对齐 03-executor 实测「锚字面量 rcov-gate 计数=5 行」口径的最低断言面。
# [2026-12-04 task-gate-fix-20261203-f R2-5] S38-P2 拆分后 R-COVERAGE/rcov-gate 实现在 lib/cc-main-gates.sh，
#   主文件仅保留 source 接线。锚聚合 check-complete.sh+lib/cc-*.sh，语义不变。
_rc18_src="$(cat "$CC_SCRIPT" "$SCRIPT_DIR/lib/cc-"*.sh 2>/dev/null)"
_rc18_a="$(printf '%s' "$_rc18_src" | grep -c 'R-COVERAGE' || true)"
_rc18_b="$(printf '%s' "$_rc18_src" | grep -c 'rcov-gate' || true)"
if [ "$_rc18_a" -ge 1 ] && [ "$_rc18_b" -ge 1 ]; then
  ok 18 "check-complete.sh/lib R-COVERAGE 门锚在位（R-COVERAGE=$_rc18_a rcov-gate=$_rc18_b，均 ≥1）"
else
  bad 18 "check-complete.sh/lib R-COVERAGE 门锚缺失: R-COVERAGE=$_rc18_a rcov-gate=$_rc18_b（门段被删？）"
fi

# RC-19 R-COVERAGE 负例（task-v132 G1 机器守护）：夹具计划 R1 行+summary 缺行 → enforce 档 exit≠0
# What：mktemp 自建最小夹具（脚本内零外部依赖）——task_plan.md 含 🎯 区块 R1..R2 行+R→VC 映射表（VC 行 ≥5）
#      +1 Phase（Status complete+V-N 映射 2 条）+Decisions Made，delivery-summary.md 核对表缺 R2 行
#      （=R 锚「缺行」形态）；对 worktree 版 check-complete.sh 跑 TASK_PLANNER_VC_GATE_ENFORCE=enforce，
#      断言 exit≠0 且 stderr 含 [rcov-gate] 拒 COMPLETE 行。
# Why：R-COVERAGE 门（check-complete.sh :783-915）落地后的负例守护——缺行/裸 uncovered 无让步在 enforce 档
#      必须阻断 COMPLETE（72h 事故修复=完成声称机器化的直接收益）；夹具自建=防对 /tmp 既有实测夹具的隐式依赖。
#      构造法参考 plans/task-v132/subagent-state/03-executor.md 实测节 plan-b，最小化到单 R 缺行。
#      门控执行序实测（探针 /tmp/probe19）：VC-GATE 在 R-COVERAGE 前且 enforce 档违规即 exit 1（rcov-gate 永不
#      到达）——故夹具须让 VC-GATE PASS（VC 表 ≥5 行+每 Phase ≥2 条 V-N 映射），其余门逐门放行：
#      3-File Gate findings/progress 各 3 实质行（worktree 模板行剔除口径）；委派门 main_direct 白名单②豁免；
#      FMEA 门无「FMEA 预演」段→打行放行；Rescue 门无 failed/timeout 行→放行；SKILL-MODIFY 计划不含
#      'skills/task-planner/' 字样→SKIPPED；RefLECT 未声明 reflect_verify→SKIPPED；Learning Gate progress
#      无 Error Log 列→静默。故本次 exit 只能由 [rcov-gate] 贡献（与 03-executor 实测 plan-b 逐门同构）。
# RC-19 夹具（mktemp 自建，跑毕即删，零外部依赖）
RCOV_FIX="$(mktemp -d "${TMPDIR:-/tmp}/rcov-selftest.XXXXXX")"
{
  printf '%s\n' \
    '# Task Plan: RC-19 selftest fixture（R-COVERAGE 负例：summary 缺 R2 行）' \
    '' \
    '## 🎯 用户需求原文（Rule 51.1 锚定）' \
    '' \
    '- **R1**: 「需求一：修复自测守护（covered，证据见 delivery-summary 核对表）。」' \
    '- **R2**: 「需求二：本用例中被核对表缺行（缺行负例=不得 COMPLETE）。」' \
    '' \
    '## VC 表' \
    '| VC | 验证判据 |' \
    '|----|----------|' \
    '| VC-1 | 核对表缺行负例被 rcov-gate 拦截 |' \
    '| VC-2 | PARTIAL 放行语义实测 |' \
    '| VC-3 | 证据区口径（非空且非 无/—/N/A） |' \
    '| VC-4 | Decisions 让步登记判定 |' \
    '| VC-5 | 3-File Gate 非 stub 判定 |' \
    '' \
    '## Phases' \
    '' \
    '### Phase 1: 夹具执行' \
    '- **Status:** complete' \
    '- **Executor:** 主进程（白名单②计划系统文件）' \
    '- [x] V-1.1: VC-1（证据=rcov-gate 输出）' \
    '- [x] V-1.2: VC-2（证据=rcov-gate 输出）' \
    '' \
    '## Decisions Made' \
    '| 时间 | 决策 | 依据 |' \
    '|------|------|------|' \
    '| selftest | 无额外决策 | 本夹具 |' 
} > "$RCOV_FIX/task_plan.md"
{
  printf '%s\n' \
    '# delivery-summary（RC-19 负例：核对表缺 R2 行）' \
    '' \
    '## 需求覆盖核对（Rule 51.3）' \
    '| R | 覆盖 | 证据 |' \
    '|---|------|------|' \
    '| R1 | covered | selftest-requirement-coverage.sh RC-19 夹具（证据区=非空且非 无/—/N/A，口径见 03-executor issues 1） |' 
} > "$RCOV_FIX/delivery-summary.md"
{
  printf '%s\n' \
    '# findings（RC-19 fixture）' \
    '' \
    '- 夹具 R1 covered 证据=核对表 R1 行证据路径非空（证据区口径=非空且非无/—/N/A）' \
    '- 夹具 R2 缺行=本负例设计目标（enforce 档 rcov-gate 须 exit≠0）' \
    '- 跑批留痕：bash check-complete.sh 输出归档于本 selftest 夹具目录' 
} > "$RCOV_FIX/findings.md"
{
  printf '%s\n' \
    '# progress（RC-19 fixture）' \
    '' \
    '### Phase 1: 夹具执行' \
    '- [x] 完成：核对表缺行负例构造与终验跑批（证据=rcov.err 含 [rcov-gate] FAILED 行）' 
} > "$RCOV_FIX/progress.md"
# 跑 enforce 档终验（env 覆盖档位，零新 config 键承诺不变；R 锚「缺行→不得 COMPLETE」）。
# env VAR=x bash 写法：env 前置于命令=单命令原子传参，重定向顺序无歧义（stderr 落夹具内 rcov.err 留证）。
env TASK_PLANNER_VC_GATE_ENFORCE=enforce TASK_PLANNER_RVC_COVERAGE_ENFORCE=off bash "$CC_SCRIPT" "$RCOV_FIX/task_plan.md" \
  < /dev/null > "$RCOV_FIX/rcov.out" 2> "$RCOV_FIX/rcov.err"  # [task-v184-S2b] RVC 单元隔离：本 selftest 测自身门，RVC 交互面由 check-rvc-coverage 注入夹具覆盖
RCOV_RC=$?
_rcov_err="$RCOV_FIX/rcov.err"
if [ "$RCOV_RC" -ne 0 ] && grep -q 'rcov-gate' "$_rcov_err" && grep -q '拒 COMPLETE 只可 PARTIAL' "$_rcov_err"; then
  ok 19 "R-COVERAGE 负例（summary 缺行）enforce 档 exit=$RCOV_RC≠0 且 stderr 含 rcov-gate 拒 COMPLETE 文案"
else
  bad 19 "R-COVERAGE 缺行负例未拦截: exit=$RCOV_RC stderr 缺 rcov-gate 拒 COMPLETE（03-executor 实测 plan-b 应 FAILED exit=1）"
fi
rm -rf "$RCOV_FIX"

# RC-20 R-COVERAGE 负例/正例双断（裸 uncovered 无让步 vs uncovered+让步行）
# What：两个 mktemp 夹具（同 RC-19 最小化构造法，脚本内自建）：
#   (a) 负例：summary R1 状态=uncovered 且证据区=「无」（非否定值白名单口径下仍不计证据），
#       计划 Decisions Made 无 R1 让步登记 → enforce 档 exit≠0 且拒 COMPLETE 文案含「只可 PARTIAL」；
#   (b) 正例：summary R1=uncovered+Decisions Made 含 R1 让步行 → enforce 档 exit=0（放行语义=不阻断，
#       只打 PARTIAL 语义提示行「完成状态只可 PARTIAL」）。
# Why：R 锚「裸 uncovered 无让步→不得 COMPLETE」的机器对偶——(a) 锁违规必阻断；(b) 锁显式已登记让步
#      不阻断（PARTIAL 语义放行=不惩罚已合规声明的缩水，防门控误伤登记面）。证据区判定口径=非空且非
#      「无/—/N/A」（03-executor issues 1 放宽口径），(a) 用「无」占位=口径内仍判证据缺失。
#      夹具同 RC-19 须让 VC-GATE PASS（VC 表 ≥5 行+每 Phase ≥2 条 V-N 映射）——否则门控序上 VC-GATE
#      enforce 先 exit 1，rcov-gate 永不到达（执行序实测探针见 RC-19 注释）。
#      [踩坑 2026-10-05] 让步判定函数在「Decisions Made」区块内 grep 同含 R 编号+让步关键词的行——
#      负例 (a) 的 Decisions 行文案若出现 R1 字面或 让步/uncovered/partial 关键词且同行双命中即被误判
#      为已登记让步（exit 0 误放行），故负例行文案刻意全避开；正例 (b) 行则须同时含 R1+让步关键词
#      （=已登记语义，放行前提）。
_RC20_FIX="$(mktemp -d "${TMPDIR:-/tmp}/rcov20-selftest.XXXXXX")"
_RC20_POS="$(mktemp -d "${TMPDIR:-/tmp}/rcov20-selftest.XXXXXX")"
# 两夹具共用：VC 表 5 行 + Phase 段（V-N 映射 2 条，VC-GATE PASS 前提）
_RC20_VC_BLOCK='## VC 表
| VC | 验证判据 |
|----|----------|
| VC-1 | rcov-gate 拦截语义实测 |
| VC-2 | PARTIAL 放行语义实测 |
| VC-3 | 证据区口径（非空且非 无/—/N/A） |
| VC-4 | Decisions 让步登记判定 |
| VC-5 | 3-File Gate 非 stub 判定 |
'
_RC20_PHASE_BLOCK='## Phases

### Phase 1: 夹具执行
- **Status:** complete
- **Executor:** 主进程（白名单②计划系统文件）
- [x] V-1.1: VC-1（证据=rcov-gate 输出）
- [x] V-1.2: VC-2（证据=rcov-gate 输出）
'
# (a) 负例夹具：R1 裸 uncovered 无让步
printf '%s\n' \
  '# Task Plan: RC-20 fixture (a) 裸 uncovered 无让步' \
  '' \
  '## 🎯 用户需求原文（Rule 51.1 锚定）' \
  '' \
  '- **R1**: 「需求一：本用例中未覆盖且无让步登记（裸 uncovered=拒 COMPLETE）。」' \
  '' \
  "$_RC20_VC_BLOCK" \
  '' \
  "$_RC20_PHASE_BLOCK" \
  '## Decisions Made' \
  '| 时间 | 决策 | 依据 |' \
  '|------|------|------|' \
  '| selftest | 本负例夹具无额外决策（本区块不设需求相关登记行=负例前提；本行文案刻意不嵌入需求编号字面与三个登记关键词——同行双命中会被让步判定函数误读为已登记而误放行，见上方踩坑注） | 本夹具 |' \
  > "$_RC20_FIX/task_plan.md"
{
  printf '%s\n' \
    '# delivery-summary（RC-20 负例：R1 裸 uncovered 无让步）' \
    '' \
    '## 需求覆盖核对（Rule 51.3）' \
    '| R | 覆盖 | 证据 |' \
    '|---|------|------|' \
    '| R1 | uncovered | 无 |' 
} > "$_RC20_FIX/delivery-summary.md"
# (b) 正例夹具：R1 uncovered+Decisions 让步行
printf '%s\n' \
  '# Task Plan: RC-20 fixture (b) uncovered+Decisions 让步行' \
  '' \
  '## 🎯 用户需求原文（Rule 51.1 锚定）' \
  '' \
  '- **R1**: 「需求一：本用例中未覆盖但已在 Decisions 登记显式让步（PARTIAL 放行）。」' \
  '' \
  "$_RC20_VC_BLOCK" \
  '' \
  "$_RC20_PHASE_BLOCK" \
  '## Decisions Made' \
  '| 时间 | 决策 | 依据 |' \
  '|------|------|------|' \
  '| selftest | R1 显式让步（uncovered 登记） | 用户确认降范围，本用例放行前提 |' \
  > "$_RC20_POS/task_plan.md"
{
  printf '%s\n' \
    '# delivery-summary（RC-20 正例：R1 uncovered+让步已登记）' \
    '' \
    '## 需求覆盖核对（Rule 51.3）' \
    '| R | 覆盖 | 证据 |' \
    '|---|------|------|' \
    '| R1 | uncovered | 无 |' 
} > "$_RC20_POS/delivery-summary.md"
# 3-File Gate 最小非 stub findings/progress 两夹具共用（3 实质行，经 worktree 模板行剔除口径）
for _d in "$_RC20_FIX" "$_RC20_POS"; do
  {
    printf '%s\n' \
      '# findings（RC-20 fixture）' \
      '' \
      '- 夹具 R1 uncovered 证据区=「无」（否定值白名单口径下不计证据）' \
      '- 负例 (a) Decisions 无 R1 让步→enforce 须拦截；正例 (b) 有让步行→PARTIAL 放行' \
      '- 跑批留痕：check-complete 输出归档于 selftest 夹具目录' 
  } > "$_d/findings.md"
  {
    printf '%s\n' \
      '# progress（RC-20 fixture）' \
      '' \
      '### Phase 1: 夹具执行' \
      '- [x] 完成：uncovered 双态构造与终验跑批（证据=rcov-gate PARTIAL/FAILED 行）' 
  } > "$_d/progress.md"
done
# 负例/正例双跑（env 前置传 enforce 档位，同 RC-19 口径；stderr 落各夹具 rcov.err 留证）
env TASK_PLANNER_VC_GATE_ENFORCE=enforce TASK_PLANNER_RVC_COVERAGE_ENFORCE=off bash "$CC_SCRIPT" "$_RC20_FIX/task_plan.md" \
  < /dev/null > "$_RC20_FIX/rcov.out" 2> "$_RC20_FIX/rcov.err"  # [task-v184-S2b] RVC 单元隔离：本 selftest 测自身门，RVC 交互面由 check-rvc-coverage 注入夹具覆盖
rc20_neg_rc=$?
env TASK_PLANNER_VC_GATE_ENFORCE=enforce TASK_PLANNER_RVC_COVERAGE_ENFORCE=off bash "$CC_SCRIPT" "$_RC20_POS/task_plan.md" \
  < /dev/null > "$_RC20_POS/rcov.out" 2> "$_RC20_POS/rcov.err"  # [task-v184-S2b] RVC 单元隔离：本 selftest 测自身门，RVC 交互面由 check-rvc-coverage 注入夹具覆盖
rc20_pos_rc=$?
_rc20_neg_err="$_RC20_FIX/rcov.err"
_rc20_pos_err="$_RC20_POS/rcov.err"
if [ "$rc20_neg_rc" -ne 0 ] && grep -q 'rcov-gate' "$_rc20_neg_err" && grep -q '只可 PARTIAL' "$_rc20_neg_err" \
   && [ "$rc20_pos_rc" -eq 0 ] && grep -q 'rcov-gate' "$_rc20_pos_err"; then
  ok 20 "R-COVERAGE 双断: 裸 uncovered 无让步 enforce exit=$rc20_neg_rc≠0 拒 COMPLETE 含「只可 PARTIAL」; uncovered+让步行 exit=$rc20_pos_rc=0 PARTIAL 放行（rcov-gate 提示行在位）"
else
  bad 20 "R-COVERAGE 双断失败: 负例 exit=$rc20_neg_rc（应≠0 且含「只可 PARTIAL」拒 COMPLETE）/ 正例 exit=$rc20_pos_rc（应=0 PARTIAL 放行且 rcov-gate 提示行在位）"
fi
rm -rf "$_RC20_FIX" "$_RC20_POS"

# RC-21/22 共用被测对象：G3 三脚本均为 worktree 内本目录文件
UPS_HOOK="$SCRIPT_DIR/zcode-userpromptsubmit.sh" # RC-21：[PLAN TAMPERED] 处置文案载体（G3 重锁收紧）
INIT_SH="$SCRIPT_DIR/init-session.sh"            # RC-22：silent 路径 attestation 即时落盘载体（G3）

# RC-21 hook 文案锚（task-v132 G3 R3：无 Decisions 登记的重锁视为篡改信号）
# What：断言 zcode-userpromptsubmit.sh 的 TAMPERED 处置句双锚各恰好命中 1 次——
#      ① '无登记的重锁视为篡改信号'（重锁前置登记语义锚，=1 防重复插入/误删）；
#      ② 'Rule 51.7'（条款引用锚，文案须回溯到 critical-rules 51.7 纠正=回锚重译条款）。
# Why：G3 收紧的机器守护——72h 事故同形态的「重规划→无登记重锁」逃生门须在 hook 文案层
#      有可 grep 证据；双锚成对=防"语义锚在但条款引用丢失"的脱锚（与 RC-16 三锚范式同构）。
_rc21_a="$(grep -c '无登记的重锁视为篡改信号' "$UPS_HOOK" || true)"
_rc21_b="$(grep -c 'Rule 51\.7' "$UPS_HOOK" || true)"
if [ "$_rc21_a" -eq 1 ] && [ "$_rc21_b" -eq 1 ]; then
  ok 21 "zcode-userpromptsubmit.sh TAMPERED 文案锚「无登记的重锁视为篡改信号」=1 且 Rule 51.7 引用 =1（G3 重锁前置收紧在位）"
else
  bad 21 "zcode-userpromptsubmit.sh TAMPERED 文案锚异常: 篡改信号锚=$_rc21_a Rule51.7引用=$_rc21_b（应各 =1，G3 收紧被回退？）"
fi

# RC-22 init 静态锚（task-v132 G3 R3：silent 路径 .plan-attestation 即时落盘 INFO 锚）
# What：断言 init-session.sh 含 G3 silent 落盘 INFO 锚双行各恰好 1 次（=1 口径：防重复
#      插入/误删；两级锁定策略 2026-10-05 实测后主锁+兜底锁各 1 行 INFO，双锚独立断言
#      避免并集计数误读）——
#      ① 'silent 路径已即时落盘 .plan-attestation'（主锁成功行，grep -c =1）；
#      ② 'silent 路径兜底锁已落盘 .plan-attestation'（dispatch/fmea 逃生锁成功行，grep -c =1；
#      51.1 需求四锚硬门仍 fail-closed 在位，--skip 仅限可跳过门）。
# Why：G3「防窗口期篡改」行为落点的静态守护——INFO 行是 silent 档 attest 即时锁定的可观察
#      证据面（实测节跑 silent init 时双行之一须出现）；双锚缺任一 = silent 路径落盘逻辑
#      被删（窗口期重新敞开）。
# [2026-12-04 task-gate-fix-20261203-f R2-5] S44 拆分后 silent attestation INFO 锚搬迁至 lib/is-finalize.sh，
#   init-session.sh 仅 source 该 lib。锚聚合 init-session.sh+lib/is-*.sh，语义不变。
_rc22_src="$(cat "$INIT_SH" "$SCRIPT_DIR/lib/is-"*.sh 2>/dev/null)"
_rc22_a="$(printf '%s' "$_rc22_src" | grep -c 'silent 路径已即时落盘 .plan-attestation' || true)"
_rc22_b="$(printf '%s' "$_rc22_src" | grep -c 'silent 路径兜底锁已落盘 .plan-attestation' || true)"
if [ "$_rc22_a" -eq 1 ] && [ "$_rc22_b" -eq 1 ]; then
  ok 22 "init-session.sh/lib silent 路径 INFO 锚双行各 =1（主锁+兜底锁，G3 即时落盘在位）"
else
  bad 22 "init-session.sh/lib silent 路径 INFO 锚异常: 主锁=$_rc22_a 兜底锁=$_rc22_b（应各 =1，G3 即时落盘逻辑被删/重复插入？）"
fi

# RC-23 51.8 行锚 + SKILL.md 51.8 联动锚（task-v133：未测试就声称完成禁令）
# What：断言 ① '^51.8 ' 行在位且含语义锚「未测试就声称完成」② SKILL.md 内 '51.8' 命中 ≥1（摘要 bullet M5.4 或 C37 行任一）。
# Why：51.8 是 VC-1 的条款本体（覆盖判据属实测形态的需求条目无实测证据=uncovered，51.3 口径）——
#      行锚=1 防重复插入/误删（RC-16 三锚范式）；SKILL 联动锚=防「条款扩到 51.8 但 SKILL 停摆 51.7」级联断链（RC-09 语义）。
#      RC-01（≥7）与 RC-15（'^66.'=0，[2026-10-08 task-v149 Rule 65 落地演进] 前移，原 '^65.'=0 task-v147 第二代级联）不受 51.8 影响（51.8 不产生 54/55/56 号、≥7 阈值向下兼容 9 计数）。
_rc23_a="$(grep -c '^51\.8 ' "$CRIT" || true)"
_rc23_b="$(grep '^51\.8 ' "$CRIT" | grep -c '未测试就声称完成' || true)"
# [task-v171 核心瘦身] SKILL 联动锚：'51.8' 字面（旧摘要 bullet M5.4/C37 行）随瘦身移除 → 指针段 51 bullet 的
#   「未测试禁声称完成」语义措辞（51.8 在 SKILL 侧的现存承载，SKILL.md L165）
_rc23_c="$(grep -c '未测试禁声称完成' "$SKILLMD" || true)"
if [ "$_rc23_a" -eq 1 ] && [ "$_rc23_b" -eq 1 ] && [ "$_rc23_c" -ge 1 ]; then
  ok 23 "critical-rules.md 51.8 行锚=1 且语义锚「未测试就声称完成」在位 且 SKILL.md「未测试禁声称完成」联动 $_rc23_c ≥1"
else
  bad 23 "51.8 守护异常: 行锚=$_rc23_a(应1) 语义锚=$_rc23_b(应1) SKILL联动=$_rc23_c(应≥1)"
fi

# RC-24 51.9 行锚 + 语义锚（事故判例 videop1 beka-trailer 0 母图即 COMPLETE：可计数交付物全 R 化）
# What：断言 ① '^51\.9 ' 行锚恰好 1；② 该行含「可计数交付物」「非数字锚」语义锚；③ 事故判例锚「0 母图即 COMPLETE」在 51.9 行在位。
# Why：51.9 = 可计数交付物全 R 化条款本体（堵非数字锚盲区）——行锚 scoped 到 51.9 行（非全局 grep，防他处同词空转）；
#      判例锚成对守护防"条款在但事故证据没了"的脱锚（与 RC-16 三锚范式同构）。
_rc24_line="$(grep -c '^51\.9 ' "$CRIT" || true)"
_rc24_a="$(grep '^51\.9 ' "$CRIT" | grep -c '可计数交付物' || true)"
_rc24_b="$(grep '^51\.9 ' "$CRIT" | grep -c '非数字锚' || true)"
_rc24_c="$(grep '^51\.9 ' "$CRIT" | grep -c '0 母图即 COMPLETE' || true)"
if [ "$_rc24_line" -eq 1 ] && [ "$_rc24_a" -eq 1 ] && [ "$_rc24_b" -eq 1 ] && [ "$_rc24_c" -eq 1 ]; then
  ok 24 "critical-rules.md 51.9 行锚=1 且行内语义锚「可计数交付物」「非数字锚」+ 事故判例锚「0 母图即 COMPLETE」在位"
else
  bad 24 "51.9 守护异常: 行锚=$_rc24_line(应1) 可计数交付物=$_rc24_a 非数字锚=$_rc24_b 事故判例锚=$_rc24_c（应各 =1）"
fi

# RC-25 51.10 行锚 + 语义锚（计数型交付禁 0 产出为 covered 判据）
# What：断言 ① '^51\.10 ' 行锚恰好 1；② 该行含「计数型交付禁」「0 产出」语义锚。
# Why：51.10 = 计数型交付禁 0 产出 covered 条款本体（堵 51.2 计数=0 入口，事故 0 母图即 COMPLETE 的结构性堵口）。
_rc25_line="$(grep -c '^51\.10 ' "$CRIT" || true)"
_rc25_a="$(grep '^51\.10 ' "$CRIT" | grep -c '计数型交付禁' || true)"
_rc25_b="$(grep '^51\.10 ' "$CRIT" | grep -c '0 产出' || true)"
if [ "$_rc25_line" -eq 1 ] && [ "$_rc25_a" -eq 1 ] && [ "$_rc25_b" -eq 1 ]; then
  ok 25 "critical-rules.md 51.10 行锚=1 且行内语义锚「计数型交付禁」「0 产出」在位"
else
  bad 25 "51.10 守护异常: 行锚=$_rc25_line(应1) 计数型交付禁=$_rc25_a 0产出=$_rc25_b（应各 =1）"
fi

# RC-26 51.11 行锚 + 语义锚（留口/挂起须有用户逐字让步锚；理解镜像 80.7 非权威负向锚）
# What：断言 ① '^51\.11 ' 行锚恰好 1；② 该行含「逐字让步锚」「理解镜像」语义锚。
# Why：51.11 = 留口/挂起逐字让步锚条款本体（堵 51.4 假确认——「用户裁决」字样只在理解镜像 80.7 非权威对照面不构成让步锚，
#      理解镜像不可替代逐字原文 80.4 权威序）；行锚 scoped 到 51.11 行，「理解镜像」锚锁定本条款语义（非全局空转）。
_rc26_line="$(grep -c '^51\.11 ' "$CRIT" || true)"
_rc26_a="$(grep '^51\.11 ' "$CRIT" | grep -c '逐字让步锚' || true)"
_rc26_b="$(grep '^51\.11 ' "$CRIT" | grep -c '理解镜像' || true)"
if [ "$_rc26_line" -eq 1 ] && [ "$_rc26_a" -eq 1 ] && [ "$_rc26_b" -eq 1 ]; then
  ok 26 "critical-rules.md 51.11 行锚=1 且行内语义锚「逐字让步锚」「理解镜像」在位"
else
  bad 26 "51.11 守护异常: 行锚=$_rc26_line(应1) 逐字让步锚=$_rc26_a 理解镜像=$_rc26_b（应各 =1）"
fi

# RC-27 51.12 行锚 + 语义锚（媒体类交付计数条目；media-planner Rule 50 计数指针）
# What：断言 ① '^51\.12 ' 行锚恰好 1；② 该行含「数量型条目」「media-planner」语义锚。
# Why：51.12 = 媒体类交付计数条目不变量条款本体（可计数交付必须可计数，媒体轴拆分仍走 Rule 47/50；
#      计数指针指向 media-planner 卫星 Rule 50.1，本条只立不变量，不越界改 media-planner）。
_rc27_line="$(grep -c '^51\.12 ' "$CRIT" || true)"
_rc27_a="$(grep '^51\.12 ' "$CRIT" | grep -c '数量型条目' || true)"
_rc27_b="$(grep '^51\.12 ' "$CRIT" | grep -c 'media-planner' || true)"
if [ "$_rc27_line" -eq 1 ] && [ "$_rc27_a" -eq 1 ] && [ "$_rc27_b" -eq 1 ]; then
  ok 27 "critical-rules.md 51.12 行锚=1 且行内语义锚「数量型条目」「media-planner」（Rule 50 计数指针）在位"
else
  bad 27 "51.12 守护异常: 行锚=$_rc27_line(应1) 数量型条目=$_rc27_a media-planner=$_rc27_b（应各 =1）"
fi

# RC-28 51.13 行锚 + 语义锚（机制段：零新 config 键 L0-T 范式；CR L-3 遗留——51.13 原无 selftest 守护）
# What：断言 ① '^51\.13 ' 行锚恰好 1（实测 2026-10-23 critical-rules.md :106，行首 '51.13 ' 单点）；
#      ② 该段 3 个语义锚 scoped 到 51.13 行（非全局 grep，同 RC-24..27 口径）：
#        a. '51.9-51.13 子条文本锚'（机器面自描述锚=机制段自我声明的守护面，防机制描述被裁剪）；
#        b. '0 母图即 COMPLETE'（事故判例锚；全局 critical-rules.md 命中 2（:98 51.9 标题 + :106 本段），
#           故必须 scoped 到 51.13 行断言 =1，与 RC-24 判例锚成对——条款在但事故证据没了=脱锚）；
#        c. '零新 config 键'（机制承诺锚，与 RC-08 全局锚同词但 scoped 到 51.13 机制段=零新键范式本段落点）。
# Why：L-3=Rule 51.13 无 selftest 守护（RC-24..RC-27 仅覆盖 51.9-51.12）——51.13 是 51.9-51.13 事故修复族的
#      机制收口条款（声明机器面=本脚本静态守护），其被裁剪/改写（如擅自加 config 键、删事故判例锚）
#      将无任何守护报警；本锚补齐 L-3 缺口，锚范式与 RC-24..27 逐同构（行锚=1 + 行内语义锚=1）。
_rc28_line="$(grep -c '^51\.13 ' "$CRIT" || true)"
_rc28_a="$(grep '^51\.13 ' "$CRIT" | grep -c '51\.9-51\.13 子条文本锚' || true)"
_rc28_b="$(grep '^51\.13 ' "$CRIT" | grep -c '0 母图即 COMPLETE' || true)"
_rc28_c="$(grep '^51\.13 ' "$CRIT" | grep -c '零新 config 键' || true)"
if [ "$_rc28_line" -eq 1 ] && [ "$_rc28_a" -eq 1 ] && [ "$_rc28_b" -eq 1 ] && [ "$_rc28_c" -eq 1 ]; then
  ok 28 "critical-rules.md 51.13 行锚=1 且行内语义锚「51.9-51.13 子条文本锚」「0 母图即 COMPLETE」「零新 config 键」在位（机制段 L0-T 零新键范式）"
else
  bad 28 "51.13 守护异常: 行锚=$_rc28_line(应1) 子条文本锚=$_rc28_a 事故判例锚=$_rc28_b 零新键锚=$_rc28_c（应各 =1）"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
