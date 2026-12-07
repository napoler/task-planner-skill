#!/usr/bin/env bash
# selftest-decision-arbiter.sh — task-v154 S7: Rule 69 判断裁决子代理化与驳回打回纪律载体锚静态守护
# What: 守护 Rule 69 判断/裁决子代理化的载体锚（decision-arbiter.md agent 定义：四态裁决+驳回单五要素+
#       T1-T6 六触发点+管辖二分 / critical-rules.md Rule 69 六子条+[arbiter-reject] 留痕 / SKILL.md 路由表
#       「判断/裁决」行+触发点标记+C47 合规行 / agent-coverage.md 28 行判断裁决行 / registry 自登记 / 零新 config 键负断言）。
# Why: 防未来把判断类问题改回主进程硬决（R4 需求：判断裁决成为可被派发消费的正式执行体），
#      防四态/驳回单/触发点措辞漂移致裁决消费协议失效（驳回打回闭环断裂），task-v154 成果锁住。
# 17 断言全 PASS exit 0; 任一 FAIL exit 1。只读, 不修改任何文件。（2026-11-24 D-22 新增 DA-02b 后由 16 改为 17）
# 演进史注记位: 后续 Rule 69 载体演进（触发点增减/四态改名/上界联动）在此追加注记。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ARBITER="$SKILL_ROOT/companion/agents/decision-arbiter.md"
# [task-v171 回归修复 2026-10-12 规则分层搬迁] 现象: DA-09/10/16 FAIL(Rule 69 六子条/[arbiter-reject]/69 段在核心已不存在)｜
# 根因: P7 核心瘦身后 Rule 69 归属 task-discipline, 断言锚仍指核心 critical-rules.md｜
# 修法: CRIT 改指 CRIT_D(task-discipline/critical-rules-discipline.full.md); DA-11/12/13 的 SKILL.md
#   面锚(路由表行/触发点标记/C47 合规行)随 S33 瘦身移除, 分别改指新载体(References 入口/69.1 段六触发点/69.6 登记)
CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
SKILLMD="$SKILL_ROOT/SKILL.md"
# [task-v171 回归修复 2026-10-12 派发域搬迁] 现象: DA-14 FAIL(覆盖矩阵判断裁决行缺失)｜
# 根因: agent-coverage.md 随派发域迁至 skills/task-dispatch/references, 旧路径 $SKILL_ROOT/references 为空｜
# 修法: 改锚 $SKILL_ROOT/../task-dispatch/references/agent-coverage.md
AGENT_COV="$SKILL_ROOT/../task-dispatch/references/agent-coverage.md"
REGISTRY="$SKILL_ROOT/scripts/selftest-registry.tsv"
CONFIG="$SKILL_ROOT/config.json"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'DA-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'DA-%s FAIL %s\n' "$1" "$2"; }

# DA-01 agent 文件存在
# What: companion/agents/decision-arbiter.md 非空在位。
# Why: agent 文件是 Rule 69 执行体唯一载体——被删=判断裁决退回主进程硬决（R4 需求回归）。
if [ -s "$ARBITER" ]; then ok 01 "decision-arbiter.md 在位"; else bad 01 "decision-arbiter.md 缺失/空"; fi

# DA-02 frontmatter model 逐字锚
# What: frontmatter model 值逐字 = account:zai-individual-coding-plan/GLM-5.4（grep -F 固定串）。
# [2026-11-24 task-goal-unattended-protocol-20261124] 原行为=钉 GLM-5.3；该配置在当前宿主派发必败（Reasoning level unsupported），
# 用户裁决对齐宿主可用配置 GLM-5.4 + max；本断言仅把 model 锚随 frontmatter 锁步（仍为逐字锚，强度不变），thoughtLevel 未设断言（范围=零新 selftest，是否补断言待用户裁决）。
# [2026-11-24 D-22 用户裁决] 上述「未设断言」已由 DA-02b 补上；原注记逐字保留作决策演进证据链，不回改历史。
# Why: 69.5 声明强模型档 frontmatter 为 truth source、禁降档改判——档位漂移=判断质量承诺失效。
if grep -qF 'account:zai-individual-coding-plan/GLM-5.4' "$ARBITER"; then ok 02 "model 逐字=GLM-5.4 强档(max)"; else bad 02 "model 非 GLM-5.4 强档(max)"; fi

# DA-02b thoughtLevel 合法档位断言（[2026-11-24 D-22 用户授权] 新增，不删既有断言）
# What: ARBITER 的每一行 frontmatter thoughtLevel 均须命中 GLM 合法档正则 low|high|max，且至少 1 行命中。
# 档位有多个合法选项 low/high/max，不钉死 max，但禁无效档 enabled（用户 2026-11-24 裁决；enabled 是 ccr 系列档位、非 GLM 档位）。
# Why: GLM 系列仅支持 low/high/max，enabled/空值/其他档在宿主派发必败（Reasoning level unsupported）；
#       只约束合法集合不钉唯一值，避免把「可选档位」误写成「只能 max」（用户同日指出的措辞问题）。
tl_all="$(grep -cE '^thoughtLevel:' "$ARBITER" 2>/dev/null)"
tl_ok="$(grep -cE '^thoughtLevel:[[:space:]]*(low|high|max)[[:space:]]*$' "$ARBITER" 2>/dev/null)"
if [ "$tl_ok" -ge 1 ] && [ "$tl_all" = "$tl_ok" ]; then ok 02b "thoughtLevel 合法档(low|high|max)，enabled/空值/其他档拒绝"; else bad 02b "thoughtLevel 非法(enabled/空值/其他档)或非唯一行"; fi

# DA-03..06 四态字面各 1 断言（裁决消费协议 69.3 与 agent 文件字面一致）
# What: agent 文件含 APPROVE/REJECT-REWORK/ESCALATE-USER/INSUFFICIENT-EVIDENCE 四态各 ≥1。
# Why: 四态=裁决消费协议（69.3）唯一枚举面，缺态=主进程收到该态无对应消费动作（驳回打回闭环断裂）。
if grep -qF 'APPROVE' "$ARBITER"; then ok 03 "四态含 APPROVE"; else bad 03 "四态缺 APPROVE"; fi
if grep -qF 'REJECT-REWORK' "$ARBITER"; then ok 04 "四态含 REJECT-REWORK"; else bad 04 "四态缺 REJECT-REWORK"; fi
if grep -qF 'ESCALATE-USER' "$ARBITER"; then ok 05 "四态含 ESCALATE-USER"; else bad 05 "四态缺 ESCALATE-USER"; fi
if grep -qF 'INSUFFICIENT-EVIDENCE' "$ARBITER"; then ok 06 "四态含 INSUFFICIENT-EVIDENCE"; else bad 06 "四态缺 INSUFFICIENT-EVIDENCE"; fi

# DA-07 驳回单五要素段 + T1-T6 六触发点
# What: agent 文件含「驳回单五要素」段锚且 T1-T6 六触发点标记计数 ≥6。
# Why: 五要素=REJECT-REWORK 返工可定位性（69.4）；六触发点=管辖入口矩阵（69.1）——缺一即判断类问题漏出口。
if grep -q '驳回单五要素' "$ARBITER" && [ "$(grep -c 'T[1-6] ' "$ARBITER")" -ge 6 ]; then ok 07 "驳回单五要素段+T1-T6 触发点 ≥6"; else bad 07 "驳回单五要素段或 T1-T6 触发点缺失"; fi

# DA-08 管辖二分四邻
# What: agent 文件含 drift-checker/critic/meta-corrector/complex-planner 四邻词。
# Why: 69.1 管辖二分=防双跑与越权（偏移检测/产物挑刺/自我纠偏/规划升级各归其体）——缺邻=管辖边界模糊。
if grep -q 'drift-checker' "$ARBITER" && grep -q 'critic' "$ARBITER" && grep -q 'meta-corrector' "$ARBITER" && grep -q 'complex-planner' "$ARBITER"; then ok 08 "管辖二分四邻齐全"; else bad 08 "管辖二分四邻缺失"; fi

# DA-09 critical-rules-discipline.md Rule 69 六子条锚（[task-v171 2026-10-12] Rule 69 归属 task-discipline）
# What: critical-rules-discipline.md 含 **69.1..**69.6 六个子条锚各 ≥1。
# Why: 六子条=条款语义本体（触发/契约/消费/五要素/强档/机制），缺子条=条款部分语义缺失。
if grep -q '\*\*69\.1' "$CRIT" && grep -q '\*\*69\.2' "$CRIT" && grep -q '\*\*69\.3' "$CRIT" && grep -q '\*\*69\.4' "$CRIT" && grep -q '\*\*69\.5' "$CRIT" && grep -q '\*\*69\.6' "$CRIT"; then ok 09 "Rule 69 六子条齐全"; else bad 09 "Rule 69 子条缺失"; fi

# DA-10 [arbiter-reject] 留痕协议字面
# What: critical-rules-discipline.md 含 [arbiter-reject] 留痕串。
# Why: 69.3 REJECT-REWORK 强制返工靠 [arbiter-reject] 行留痕——串丢=静默继续原方向无机器面证据。
if grep -qF '[arbiter-reject]' "$CRIT"; then ok 10 "[arbiter-reject] 留痕协议在位"; else bad 10 "[arbiter-reject] 留痕协议缺失"; fi

# [2026-12-07 task-satellite-migration-20261207] 现象: SKILL.md References 外部 agent 行「decision-arbiter`（Rule 69）」
#   随入口重写退役，DA-11 恒 FAIL｜根因: 入口 References 表不再列执行体+规则号｜
#   修法: 改锚入口工作流「终裁 → `decision-arbiter`」路由行（执行体入口仍在入口可发现）+ CRIT_D 69.1 触发点标记
#   （Rule 69 条款本体锚由 DA-12 已锁），断言语义=判断类问题找得到执行体，强度不降。
if grep -qF '终裁 → `decision-arbiter`' "$SKILLMD" && grep -q '69\.1' "$CRIT"; then ok 11 "入口终裁路由行 + Rule 69.1 条款本体在位"; else bad 11 "SKILL.md decision-arbiter 入口缺失"; fi

# DA-12 Rule 69.1 段六触发点标记 ≥5（[task-v171 2026-10-12] 权威=Rule 69.1 段本体）
# What: critical-rules-discipline.md 69.1 段「T[1-6]」唯一标记计数 ≥5。
# Why: 触发点=六触发点矩阵的本体落点（69.1 管辖入口）——S33 后 SKILL.md 执行流程标记精简为 3 处
#      （保留 T1/T4/T6 三主消费点），六触发点全集权威=69.1 段；<5=触发点矩阵被裁剪。
t12="$(awk '/69\.1 触发场景与管辖二分/{f=1} f&&/69\.6 机制/{exit} f' "$CRIT" 2>/dev/null | grep -oE 'T[1-6] ' | sort -u | wc -l | tr -d ' ')"
if [ "$t12" -ge 5 ]; then ok 12 "69.1 段六触发点标记=$t12 ≥5"; else bad 12 "69.1 段触发点标记=$t12 <5"; fi

# DA-13 69.6 合规清单 C47 登记（[task-v171 2026-10-12] SKILL.md 合规清单整表随 S33 移除）
# What: critical-rules-discipline.md 69.6 段含「合规清单 C47」登记字面。
# Why: C47=判断裁决委派自查清单项（69.6）——S33 后 C 编号检查清单不再在 SKILL.md 展开，
#      契约登记面=69.6 机制段的 C47 字面；登记丢=合规检查面缺判断裁决自查。
if grep -qF '合规清单 C47' "$CRIT"; then ok 13 "69.6 合规清单 C47 登记在位"; else bad 13 "合规清单 C47 登记缺失"; fi

# DA-14 agent-coverage.md 28 行判断裁决行
# What: agent-coverage.md 含「判断/裁决 | decision-arbiter」行（编号 28）。
# Why: 覆盖矩阵行=Rule 52 选型事实源登记面，行丢=判断裁决体退回未登记态。
if grep -q '判断/裁决 | decision-arbiter' "$AGENT_COV"; then ok 14 "覆盖矩阵 28 行判断裁决行在位"; else bad 14 "覆盖矩阵判断裁决行缺失"; fi

# DA-15 registry 自登记（自指断言）
# What: selftest-registry.tsv 含本脚本登记行。
# Why: 登记面机器守护（Rule 52/69.6）——未登记=registry T02 一致性断言失败，selftest 不可被调度发现。
if grep -q 'selftest-decision-arbiter.sh' "$REGISTRY"; then ok 15 "registry 自登记行在位"; else bad 15 "registry 未登记本脚本"; fi

# DA-16 零新 config 键负断言
# What: config.json 无 arbiter 键字面 (=0) 且新增面（decision-arbiter.md + Rule 69 段）无 _enforce 新键声明 (=0)。
# Why: 69.6 承诺零新 config 键（判定面=LLM 行为+静态守护）——键字面出现=有人给判断裁决加机器门控键（机制漂移）。
# [2026-10-10 task-v154 CR fix] P1 可移植性：原写法 grep -cE '[a-z_]+_enforce' 的 `+` 量词在非 GNU/ugrep 的 POSIX grep 下当字面量，_enforce 计数恒 0（负断言假阴性、守护失效）；修法=两处均改 POSIX BRE/ERE 通吃的 [a-z_][a-z_]*_enforce（去掉 + 量词依赖）。
# [2026-10-10 task-v154 CR fix] P2-1 awk 范围：原写法 awk '/^### 69 /,0' 的 `,0` 结束模式是 GNU awk 扩展（POSIX awk 要求范围结束为 pattern）；修法=显式锚范围 /^### 69 /,/^### 7[0-9] /（69 为末节、下一规则号锚当前不存在→等价至 EOF，未来加 70+ 段自动收口）。
# [2026-10-10 task-v154 CR fix] P2-2 stderr 噪音：文件缺失时 grep 报 No such file 且 [ "" -eq 0 ] 触发 integer expression 报错；修法=文件读取加 2>/dev/null 静默 + 计数比较改字符串 = "0"（判定不变：在位正常计数、缺失则空串≠"0"→FAIL）。
if [ "$(grep -cE 'arbiter' "$CONFIG" 2>/dev/null)" = "0" ] && [ "$(grep -cE '[a-z_][a-z_]*_enforce' "$ARBITER" 2>/dev/null)" = "0" ] && [ "$(awk '/^### 69 /,/^### 7[0-9] /' "$CRIT" 2>/dev/null | grep -cE '[a-z_][a-z_]*_enforce')" = "0" ]; then ok 16 "零新 config 键：arbiter=0 且新增面无 _enforce 键"; else bad 16 "零新 config 键被破（arbiter 键或新增面 _enforce 键）"; fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
