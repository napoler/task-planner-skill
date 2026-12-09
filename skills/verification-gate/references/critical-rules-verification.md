# Critical Rules — 验证全链路域（Verification Gate 卫星）

> 本文件 = task-planner 第 12 卫星 verification-gate 规则全集，管**任务验证全链路**：计划期 VC 可执行化设计（Rule 84.1/84.3）→ 执行期 V-N 逐项校验与子代理产出复核（Rule 84.4）→ 终验 VC 逐条复验（Rule 84.5）。
>
> **迁移注记（task-v173 验证技能独立化）**：VC 规则由主技能 `references/goal-gate.md` 迁移为本文件 Rule 84.3；子代理验证协议由主技能 `references/completion-gate.md` 迁移为 Rule 84.4。迁移后主技能 `goal-gate.md`/`completion-gate.md` 改为指针（指向本文件），避免双份正文漂移（Rule 82 禁镜像副本）。
>
> **边界（Rule 82 分层）**：本卫星收编「验证机制规则」（VC 设计/可执行性/子代理验证/终验复验 SOP）；核心执行面规则保留原位——Rule 26（质量门控惩罚映射）、Rule 51（需求覆盖与完成声称）、Rule 66（goal 单元逐 goal 验证）全文仍在核心 `../../task-planner/references/critical-rules.md`，本文件以指针引用其验证面，不复制正文。

## 规则

### 84 验证技能独立化与 VC 可执行性纪律（P0 — task-v173，目标：把任务验证全链路从主技能罗盘管理解耦为独立卫星 verification-gate，VC 从描述性占位升级为可执行验证命令，确保「创建任务时即写好验证规则与脚本、所有产出及执行都有机器验证、执行稳定可复现」；判定面=计划期 VC 可执行性门（attest-plan.sh 拒锁）+ 执行期 V-N 校验 + 终验 VC 复验 SOP + selftest 静态守护，零新 config 键；衔接 Rule 20.1（attest）/26（质量门控）/51（完成声称）/66.3（goal 验证）/82（分层纪律），既有条款原文零改动）

**建制（为什么有这条）**：task-planner 此前把验证能力散落在主技能三处——`references/goal-gate.md`（VC 规则）、`references/completion-gate.md`（子代理验证）、`templates/verification.md`（VC 模板），三者都在核心罗盘管理域内，导致「验证」没有独立权威、VC 长期停留在描述性占位（`[What to check / test command / file to inspect]`，无强制可执行性）。用户 2026-10-14 裁决（R1-R4）：创建任务时必须把验证规则和脚本写到位，验证须独立于主技能之外并在执行步骤中引用，所有产出与执行都要有验证。本条把验证域建制为独立卫星并强制 VC 可执行化。

84.1 **VC 可执行性纪律（no-descriptive-only VC，P0）**：每条 VC（Verification Contract 条目）必须含**可运行验证命令**，三选一必具其一（Rule 66.1 同范式）——① 可运行的 bash 命令（如 `bash scripts/check-complete.sh <plan-dir>`、`grep -c 'Rule 84' file.md`）；② 文件路径+关键行（如 `../SKILL.md:5` 含 "Verification Gate"）；③ diff/输出形态判据。**禁止**「检查没问题」「验证通过」类无据表述。计划期 attest-plan.sh 的 VC 可执行性门（84.6 机制）对 standard/full 档硬校验：VC 条目缺可执行命令字段 = 拒锁回炉（fail-closed，与 66.5/59.1 同档）。mini/L0 档豁免（VC 条数降为 ≥2/≥1，但每条仍须有可执行命令）。

84.2 **验证域权威唯一性（satellite ownership）**：verification-gate 卫星 = 任务验证全链路唯一权威（VC 设计规则 84.3 + 子代理验证 84.4 + 终验复验 84.5）；主技能 task-planner 只管四文件罗盘管理，verification.md 契约的设计规则与终验 SOP 全文在本卫星，主技能 SKILL.md 只留指针（计划期/执行期/终验三处步骤引用 `Skill("verification-gate")`）。双份正文=漂移源（Rule 82），迁移后主技能 `goal-gate.md`/`completion-gate.md` 改为本文件指针，原正文删除。

84.3 **VC 规则（migrated from goal-gate.md）**：每个 `task_plan.md` 必须含 Verification Contract（VC 表），五条规则：
- ① **≥5 条 VC**（standard/full 档；mini ≥2；L0 ≥1）：客观、可测试、可追溯，且每条满足 84.1 可执行性
- ② **每 Phase ≥2 条 V-N**：映射到 VC 编号（Phase Gates 的 V-N 项）
- ③ **phase 间门控**：V-N 未全 PASS → 不进下一 Phase
- ④ **终验必做**：全 Phase complete ≠ 目标完成；必须逐条 VC 复验（84.5）
- ⑤ **升级阈值**：同一 V-N 重试 3 次 FAIL → AskUserQuestion（escalation_threshold）；goal 语境不 AskUser，按 28.9⑧ 终点覆盖（task-discipline Rule 28.9）
- **VC 分级语义（Rule 50，指针）**：内容任务可按原子验收条目表做分级/加权评级（PASS/PARTIAL/FAIL 逐条 + 加权总分），作为二元三态之上的细化形态；不改变上述三态语义与五条规则（Rule 50 全文在核心 critical-rules.md）

84.4 **子代理验证协议（migrated from completion-gate.md）**：subagent 返回 "done" ≠ 完成，必须 Read 实际验证（Rule 5/26 Q4 互补）：
- ① **等通知** — 不轮询，等系统 notification
- ② **Read 实际文件** — 验证声称的变更确实存在（路径+行号+内容）
- ③ **标记 complete** — 仅验证通过后 Edit plan checkbox `- [ ]` → `- [x]`
- ④ **验证失败** — 不标记 complete，派 subagent 修复
- **证据要求**：Claims of "done" without evidence = FAILED。必须有文件路径+行号、验证输出（命令结果/文件内容）、Before/after 对比（适用时）
- **多任务同步（按 21.4 调度）**：未声明组=串行（S-unit 1 → 验证 complete → S-unit 2）；声明并行组（[P:Gn]）=组内成员可并行（独立性四问任一 yes=转串行），任一失败按 Rule 22.3 兜底（拆细先于升档）。Rule 21.4 全文在 task-dispatch 卫星

84.5 **终验复验 SOP（verification recheck SOP）**：全 Phase complete 后、交付前，按以下 SOP 执行终验（主技能「终验交付」步骤入口）：
- ① Read verification.md 的 Goal Gate 段
- ② 逐条 VC 执行 84.1 的可运行命令，对照判据出 PASS/FAIL
- ③ 可用统一入口 `run-verification.sh <plan-dir>`（本卫星 scripts/）解析 VC 命令自动执行并汇总
- ④ 质量门控统计（Rule 26 面）+ 委派统计（Rule 25.4 面）按模板段核查
- ⑤ 出 outcome：全 VC PASS → COMPLETE；VC PASS 但有已知遗留 → PARTIAL（列出+建议）；≥1 VC 失败且 3 次重试无效 → BLOCKED 升级用户；goal 语境 BLOCKED 的消费=按 28.9②④ 登记待授权清单/判据上限并固定点应答，不升级提问（task-discipline Rule 28.9）。**语义保证型判据拆分（2026-11-24 task-goal-unattended-protocol-20261124）**：VC/Goal 含「确保/保证/根治/不再/杜绝/所有」等机器不可证明的语义保证时，计划期（attest 锁定前）必须拆为「机器可验拆分项（逐项命令）+ 残余风险清单」并登记 Decisions；执行期不新增判据行，以计划期登记者为准——拆分项全 PASS 且残余风险清单已登记 ⇒ PARTIAL（不得判 COMPLETE）；拆分项未全 PASS 或计划期未拆分 ⇒ BLOCKED
- ⑥ 终验前跑 `check-complete.sh`（21 门总门）exit 0 才可交付
- **验证独立性（Rule 33.3，指针）**：终验核查动作（回归/抽查/对齐审查）由全新独立子代理执行，主进程仅编排与簿记——禁止以主进程既有上下文自测替代验收（Rule 33 全文在 task-discipline 卫星）

「**前置步骤（84.14，task-finalrecall-20261105）**：Step ⑤ outcome 判定前必须先过 84.14 收尾回读梳理迭代（全文档体系回读+五维互洽+偏移迭代，收敛出口=连续一轮零新发现），梳理记录落 task_plan「收尾回读梳理记录」区块+progress `[recall-final]` 行。」

84.6 **机制（零新 config 键）**：`run-verification.sh`（本卫星 scripts/，统一验证执行入口：解析 verification.md 的 VC 命令字段→逐条 bash 执行→输出 PASS/FAIL 汇总+未通过项清单）；`attest-plan.sh` 新增 **VC 可执行性门**（计划锁定前校验 standard/full 档 VC 条目每条含可执行命令字段，缺失拒锁，与 66.5/59.1 硬门同档，`--skip-vc-check` 逃生口对齐 `--skip-goal-check` 惯例，登记 Decisions）；`selftest-verification-gate.sh`（task-planner/scripts/，机械层留守主技能）静态守护（84.1-84.6 子条文本锚 + 模板"验证命令"字段锚 + 主技能路由表/三处引用锚 + run-verification.sh/attest VC 门存在性 + 零新键负断言）；合规清单（主技能 SKILL.md 消费侧）。零新 config.json 键（properties 键数不变，env-only 开关 `TASK_PLANNER_VC_ENFORCE` 控 VC 可执行性门档位，对齐 64.6/80.6 env 开关先例）。

84.7 **内容审查门（task-v184，2026-10-17，R3 载体；P0）**：既有机器检查（84.6 机制面）止于格式/计数/存在性/词法/路径层，「语义级产出质量」零检查——文件真实但内容与声明无关、数字张冠李戴均无任何门拦截。84.7 在验证链路加一道独立内容审查门，管机器判不了的语义面：【2026-11-26】内容类四维（命名一致/节奏指标/语言句法/参考对应）应作为语义审查固定维度清单核验；仅计数型判据（文件数/字数/哈希）不得单独充当规范覆盖
- 84.7.1 **触发面**：VC 证据或交付物含非脚本产出（文档/报告/数据/配置/内容类）的计划 = 内容型交付；终验翻 COMPLETE 前必须完成一次独立内容审查（非内容型纯脚本交付不触发）
- 84.7.2 **独立性**：审查由独立子代理执行（Verifier/critic 档，全新上下文），主进程既有上下文自检不算（对齐 Rule 33.3 验证独立性的延伸——内容审查同受「主进程禁自测替代验收」约束）
- 84.7.3 **审查输入与维度**：输入 = 交付物全文 + VC 表 + 用户需求原文 R 行；维度 = ① 内容与声明一致性（防张冠李戴：交付物内容须与 VC 声明/plan 声称相符）② 数字/事实抽查（计数、路径、结论可复现，抽查命令留痕）③ 需求覆盖完整性（R 逐条对账，无遗漏无擅自扩面）④ 错误残留扫描（幻觉文件/幻觉事件/幻觉结论——声称存在的路径与结果逐一 Read 核证）
- 84.7.4 **结论落盘**：审查结论 = APPROVED / CHANGES_REQUESTED（+逐条意见）必须写入 findings.md 并带 file:line 证据；未落盘 = 禁止翻 COMPLETE；CHANGES_REQUESTED 未清 = 按 Rule 84.4 处置（不标记 complete，派子代理修复后重审）
- 84.7.5 **与机器层分工（互补不互代）**：CLAIM_MATCH（`check-evidence-anchor.sh` 内容层，task-v184 S6）管可判面（声明串 ↔ 证据文件内容核对）；本门管语义面（相关性/正确性/完整性）。机器层 PASS 不豁免本门，本门通过亦不替代机器层——两面须同时通过才可翻 COMPLETE
52	- **Why**：审计 report §7.3（severity high：全部机器检查止于格式/计数/存在性/词法/路径层，语义级产出质量零门拦截）+ 用户 2026-10-17 裁决原话「对内容的错误及时审查出来，确保可以及时纠偏。所有出现的错误都可以审查出来。提高内容错误的审查能力才是最核心的」——内容错误审查能力为本任务 R3 核心诉求，84.7 是其规则层载体。
53	- **衔接（Rule 103，task-dualqc-20261104）**：双轮质检与同步完整性审查细则（103.2 执行体自审/103.3 全新子代理独立复检升档/103.5 复检任务书简洁五要素/103.6 同步核对清单）→ task-dispatch 卫星 Rule 103；本条 84.7.2 为其先例面，复检档位与五要素以 103 为准。
- **分工边界（↔Rule 106）**：84.x 管验证链全周期（计划期 VC 可执行化 / 执行期 V-N 逐项校验 84.3 / 产出复核 84.4 / 终验复验 84.5-84.14）；Rule 106 管受管文档修改后的跨字段回读复检（过程期行为纪律，task-discipline 卫星）——交集=84.4 产出复核，禁互吞。

84.14 **收尾回读梳理与迭代（final recall & iterate，task-finalrecall-20261105，用户原话「在完成任务之后……增加一个步骤，就是回读这些文档……发现本轮执行是否有偏移……回去进行迭代……引入这个迭代体系，不要怕浪费资源」）**：全部 Phase complete 之后、outcome 判定之前（每次交付必过，含 PARTIAL），主进程必须执行**全文档收尾回读梳理**——① **全量回读六文档体系**：用户需求专档 user-session-log.md（#1→最新全量，非尾部）＋task_plan.md（Goal/R 条目/VC 表/Phase 终态）＋findings.md（全部结论与证据）＋knowledge-brief.md（全部沉淀——终验期知识消费点）＋progress.md（动作线与测试结果）＋verification.md（V-N 验收记录）；② **五维互洽检查**（每维问「有无偏移/遗漏/未利用」）：用户需求↔计划目标↔执行动作↔验证结果↔知识沉淀；③ **偏移发现即迭代**：发现偏移/遗漏/未利用知识→登记发现（task_plan「收尾回读梳理记录」区块+progress `[recall-final]` 行）→修复（文档对齐/目标侧复核/补执行/知识消费）→**再梳理**；④ **收敛出口**：连续一轮零新发现才可进入 outcome 判定——迭代轮次不设上限（用户裁决「不要怕浪费资源，没有解决问题才是对资源最大的浪费」），每轮留痕防死循环。**分工声明（五面互斥，防重复建设）**：84.7=交付物语义审查（子代理视角）；103.6=翻转期文件同步漏改；本条=交付前文档体系×用户需求全量互洽（主进程编排）；80.8=决策点尾部读档；check-complete GATE=机器格式面。**机制（文本优先 L0-T，对齐 84.7/80.8 范式）**：判定面=LLM 行为+本子条文本锚+templates/task_plan.md「收尾回读梳理记录」区块锚；机器面=selftest 静态锚断言；零新 check-complete GATE 零新 config 键。

84.15 **规范基线终验门（Spec-Baseline final gate，Rule 51.15 终验面承载，P0，2026-11-19 task-spec-baseline-freeze-20261119）**：存在 Spec-Baseline 的任务，在 84.5 终验复验与 84.7 内容审查之前必须先过本门——从已 attest 锁定的 `task_plan.md`「🔒 规范基线」区块抽取全部基线项，对交付物本体（106.4）逐条执行「双向判定式」验真（区间型必须同时核上下界，如 `4s≤单镜≤12s`），产出「基线-产物逐条核验表」落 verification.md；任一基线项 FAIL、被软豁免放行、核验表缺失或 sha256 漂移（基线来源片段被改）= 不得判 COMPLETE，只可 PARTIAL/BLOCKED 并按 Rule 31 归因。**禁止**以「流程门全绿/前序单元合规/条款文本在位」代替基线-产物逐条验真（流程合规 ≠ 规范合规）。判例锚：sess_ba603cf5 的 EP33-44 在 QC 全流程绿灯下仍产出 59 个越界镜——终验缺此门。【2026-11-26 机器面】终验门机器化=check-complete SPEC-GATE（shell-out check-spec-baseline.sh --final，fail-closed 无 warn 档，l0-lite 豁免）；核验表由 python3 <skill>/scripts/planctl.py render 从 spec_baseline 自动生成，观测/证据锚/结论由终验执行者经 python3 <skill>/scripts/planctl.py set 填写后 render 刷新

### 108 交叉验证纪律（隔离上下文多角度识别执行错误与虚构；2026-11-15 task-crossvalidate-20261115）

108.1 **定义与触发面**：交叉验证=对同一验证对象由 ≥2 个上下文隔离、视角互异的验证路径独立产出结论并交叉比对的方法论。触发面任一命中即强制：① 交付终验含 L2+ 档位完成声称（51.14 口径）② 多文件变更集（≥2 受管文件）终验 ③ 子代理验证类产出（Verifier/复检体/critic 结论）被采信前 ④ 用户明确要求。mini/L0 档豁免。与既有面分工：84.4/84.7/Rule 103 为构成路径，本条提供交叉比对与分歧处置总框架（互补不复写）。

108.2 **独立重推导（反虚构第一原则）**：验证路径禁以被验证方自我声称/回报文本作证据，只可作定位索引；结论必须从盘上产物/命令重跑/diff 实测独立推导；验证者材料包须剥离或标注执行者完成声称段为 untrusted（判例=subagent-verifier-fabricated-output-20261103 判例：verifier 未执行命令即拼写「原始输出」，claimed 行号/字段与盘上全不符）。

108.3 **双视角交叉**：两路径视角互异且信息源不共用——机械面=可执行命令/脚本/计数重跑（run-verification.sh/selftest/grep 计数）；语义面=对抗性挑刺（critic）或全新复检体全文回读（103.3a）。两路径独立执行禁串阅对方结论（并行派发或材料隔离）；单路径结论禁标「已交叉验证」。交叉验证的识别力来自隔离上下文与视角互异，不要求更高模型档位。

108.4 **分歧升级协议**：两路结论不一致→禁合并平均/择优采信→第三方裁决=decision-arbiter 派发或主进程盘上实测第三方重推导；裁决留痕（Decisions Made/checkpoint/progress）。一致→PASS 且双锚记录（两路径证据路径均记）。

108.5 **伪造识别信号与全量复核**：回报的行号/字段/计数/路径与盘上实测不符=造假第一信号→立即判该产出不可信→抽样转全量盘上复核→记 findings 判例；伪造证据零豁免（对齐 Rule 26）。


---
<!-- ===================================================================
  迁移批次：task-satellite-migration-20261207（2026-12-07）
  来源：task-planner/references/critical-rules-part01..08.md 核心规则条文
  说明：以下 Rule 条文逐字搬迁，未改写；每块前注释标注来源分卷。
  =================================================================== -->

<!-- migrated from task-planner/references/critical-rules-part01.md -->

### Rule 26 质量优先于速度门控（P0）— 验证步骤不可压缩,降质行为必触发可判定惩罚

Rule 18 管批量质量、19.2 管回填存在性、25 管委派率,但单/非批量场景"为赶速度压缩验证、伪造证据、复验走形式"无门控。本规则把「质量 > 速度」做成可判定门控:每种降质行为对应可观察判定式 + 确定性惩罚。执行者自评的速度收益不得作为跳过/压缩验证的理由。

26.1 **触发条件(可观察判定式)**:
- **Q1 跳过 VC 复验**:task_plan.md 中 `**Status:** complete` 的 Phase,其在 verification.md 对应段的 V-N 项存在未勾选 `- [ ]` 或 Evidence 字段为空(grep + Read 可判)
- **Q2 压缩验证步骤(非批量)**:progress.md 该 Phase 段「Test Results」字段缺失/为空/仅写"跳过",且无 26.4 豁免登记
- **Q3 证据不实(伪造/篡改)**:抽查 ≥3 条 Evidence(VC 总数 <3 时全查),任一条路径 Read 失败、或重跑命令输出与声称结论矛盾、或引用内容在指定 file:line 处不存在
- **Q4 未 Read 子代理产出**:Handoff 登记表该 Phase 行 `verify_done` 未勾或 progress.md 无 Read 复核记录,而该 Phase 已标记 complete
- **Q5 委派率 < `config.json#delegation_rate_floor`(默认 0.7)或直做含白名单外理由**:判定与处置引用 Rule 25.4,此处不重复定义
- **Q6 批量违规未处置**:Batch Report 八字段缺项(Rule 18.6)或 failure_rate >5% 未执行 STOP(Rule 18.3)

26.2 **判定时机(双检查点)**:① 执行期——Phase 标记 complete 前核查 Q1/Q2/Q4(单 Phase 粒度);② 终验期——Goal Gate 判定 outcome 前核查 Q3(抽查)+ Q5/Q6(汇总),结果写入 verification.md「质量门控统计」段。

26.3 **惩罚映射(确定性,无自由裁量)**:

| 触发 | 处置 |
|------|------|
| Q1/Q2/Q4 首次、单 Phase | 强制回炉:撤销 complete → 补做验证/Read 复核 → 重走 Rule 19.2 回填 |
| Q1/Q2/Q4 会话内累计 ≥2 Phase | outcome 最高 PARTIAL |
| Q3 证据不实 | 最高档:不得自判 COMPLETE/PARTIAL,以 BLOCKED 上报 + STOP 等用户裁决;禁止以"补做验证"恢复 |
| Q5 | outcome 最高 PARTIAL(Rule 25.4 原处置) |
| Q6 | 按 Rule 18.3 STOP/熔断;若 Phase 已 complete 而未处置 → outcome 最高 PARTIAL |

26.4 **例外与豁免**:仅用户**显式文字**豁免有效——写入计划(VC 表/Executor 字段)或会话明确答复(如"跳过 V-3"),且登记进 verification.md「质量门控统计」段豁免行(项号/范围/理由/日期);口头含糊表态(「尽快」「先这样」)不构成豁免;执行期不得以速度压力自我豁免;**Q3 无事前豁免**——事后处置权在用户,不在执行者。

26.5 **与相关 Rule 关系**:18 管批量门控本体、19.2 管回填存在性、22.5 管 Handoff Read、25 管委派率——各自管检测,26 统一管「违规 → 惩罚」映射,并补齐非批量场景的验证压缩门控;检测点不重复,惩罚不双计(同一行为由其属主条款处置一次)。

26.6 **失败联动**:违规即以 `[quality-violation]` 标签写 progress.md Error Log + task_plan.md Errors 表(复用 Rule 6/19.4 通道);终验 outcome 判定前,质量门控统计段存在未处置违规 → 禁止 COMPLETE;C15 未勾 → 禁止进入终验交付。

<!-- migrated from task-planner/references/critical-rules-part02.md -->
### Rule 51 需求覆盖与完成声称门控（task-v129）
> 判例源：videop1 mvlock 虚假执行（2026-10-04）——声称"停线完成"但核心需求仅 2/18+自挂起+17 次零需求生成；用户定性「流程失控/缺失，非能力问题」。

51.1 需求原文锚定（目标先行）：计划创建与重规划时必须设「🎯 用户需求原文」区块，逐条编号抄录用户原话（R1..Rn；禁转译/缩写/合并——转译即漂移入口）；每条核心需求映射 ≥1 条 VC（R→VC 映射）。缺该区块或核心需求零 VC 映射=计划无效，先回炉再 attest（判例：videop1 S15 被改写为"无替代件不归档，挂起"后全链绿灯；判例：一个月→72小时两次改写、四环绿灯，2026-10-05（取证与修复全程见 plans/incident-reports/2026-10-05-72h-instruction-mutation.md；本判例锚=task-v132 G4））。
51.1a **载体双机制（task-v131 清账）**: 区块载体=① scripts/init-session.sh 生成时注入（无载体模板自动插脚手架；mini 档豁免；fail-open）② scripts/attest-plan.sh 锁定四锚门（标题「🎯 用户需求原文」/ R 需求行 / R→VC 映射标题行 / 第 4 锚「🧮 根源覆盖表」（Rule 53.1 载体，task-v132 引入）缺一拒锁；fail-closed；（2026-10-15 task-v176 D7 更正：原为「锁定三锚门（标题/R 行/R→VC 映射缺一拒锁）」，attest-plan.sh 实际为四锚——第 4 锚「🧮 根源覆盖表」为 critic P1-3 对称性修复引入，与三锚同 fail-closed 门控））③ 模板可见区块（主模板+variant 随维护逐个补齐）。**派发侧锚**=templates/subagent_dispatch.md 需求锚字段：需求相关 S-unit 的派发 prompt 必须逐字引用治理 R 条目（禁转译；判例：用户「一个月」被两次改写为「前 72 小时」）。

51.2 验证机制先行：每条核心需求在计划期预登记「覆盖判据」——covered 的可观察证据形态（计数=0/文件在位+绝对路径/命令输出形态）；VC 验证方式必须引用判据。先设计验证后执行，禁止"先做完再想怎么算完成"。
51.3 完成声称对照门：交付终态逐需求条目出「需求覆盖核对表」（covered/partial/uncovered+证据路径）；任一用户显式核心需求 uncovered/partial 且无用户显式让步（Decisions Made 登记）→ 终态禁 COMPLETE，只可 PARTIAL 并显式列未覆盖项与原因；交付总结按 templates/delivery-summary.md「需求覆盖核对」区块输出（缺区块=交付不完整）。**双锚升级（task-userlog-recall-20261105，Rule 80.8③）**：需求覆盖核对须同时对照专档 user-session-log.md 同号条目逐字原话（双锚），权威序=专档原话面 > task_plan R 条目转译面；交付总结（delivery-summary）核对表须含「专档条目#」列。
51.4 自缩水禁令：对用户已明确需求做「挂起/搁置/收口/暂不/降级/有条件不执行」类缩水处置=Rule 41 G4 语义级目标分叉，必须 AskUser/STOP+Decisions Made 登记获确认后才可写入计划；禁止仅把缩水措辞写进计划/进度即视为已处置，禁止按缩水版计划自报完成。（silent 模式对本款不适用：G4 缩水项必须显式等待用户答复，不得按推荐项自走。）
51.5 生成动作前置盘点（媒体/内容族）：任何生成/补制/重建/重制类消耗性动作前，必须先盘点库存（在库/在用同类资产清单落 findings.md）；盘点结论=资产已在库或在用→零生成（触发制口径）；无盘点记录的生成=Rule 26 降质面（资源浪费），回炉+Error Log（判例：17 次生成调用零产出）。
51.6 机制：零新 config 键；selftest-requirement-coverage.sh 静态守护（八子条（51.1-51.8）锚+SKILL/模板联动锚+负断言）；消费点=SKILL 合规清单 C35+delivery-summary 模板区块；check-complete 深化解析（自动核对覆盖表）已落地（task-v132 G1 R-COVERAGE 门），不弱化既有终验门控（3-File Gate/19.5 语义不变）。
51.7 **纠正=回锚重译，非设计增量（task-v132，事故判例）**: 用户纠正/补充指令时，纠正原话追加为「🎯 用户需求原文」区块**新 R 行**（禁改写/合并既有 R 行——改写旧行=销毁锚点=事故直接成因）；受影响 VC 同步改写并在 Decisions Made 登记纠正编号与时间；执行体已在途的，重建派发前重过 attest/dispatch 门（含窗口口径 lint）。
51.8 **未测试就声称完成禁令（no untested completion）**：覆盖判据属「实际生成/实际测试」形态（43.5 范围）的需求条目，禁止——① 无实测证据（生成回执 + 产物质检取证，43.5 三件套）时声称 covered/完成，缺任一件 = 该条目按 51.3 口径判 uncovered；② 将未测试的结果作为优点宣传（43.6 同面语义）；③ 以成本/额度类统计（如「消耗 0 次生成」）充当覆盖证据——统计 ≠ 验证（51.5 盘点口径的「零生成」指盘点结论=资产已在库故不生成，属需求项本身 0 生成量；本款针对「产物=参数/提示词修改」的条目，此类条目必附真实测试证据，两平面由产物性质区分而非成本数据区分）。违规 = 该条目 uncovered + Rule 26.3 惩罚映射语义（Q9 触发面，登记于 53.5），终态禁 COMPLETE，只可 PARTIAL 并显式列未验证项（51.3 原处置）。判例锚：task-v133（提示词修改未测试 + 零消耗宣传，用户 R2/R3/R5 原话见 plans/task-v133/task_plan.md）。

51.9 **可计数交付物全 R 化（countable-deliverable R-row completeness，事故判例 videop1 beka-trailer 0 母图即 COMPLETE）**：用户需求原文中识别出的**可计数交付物类别**（用户原话含产出动词「设计/生成/出图/做一张/画一个/补充图/母图/道具图」等，且交付物可枚举件数 N≥1）必须各落为**数字编号 R 行**（R1..Rn，51.1 逐字锚口径），禁以 `R0（参考图）`/`R-scope`/`〔手段〕`/`（用户裁决）` 等**非数字锚**承载交付类别——非数字锚行不计入 R→VC 覆盖判定（check-rvc-coverage.sh 的 R 行抽取锚 `^R[0-9]+$` 会静默丢弃带注释/后缀的 R 项，媒体交付类别一旦被塞进非数字锚即对全部下游机器门天然不可见）。媒体/母图类交付与「设定/文案/文本卡」类**分开独立编号**，禁合并进文本类 R 行。

51.10 **计数型交付禁「0 产出」为 covered 判据（no-zero-count coverage）**：某 R 行要求产出 **N 件可计数交付物（N≥1）**时，其覆盖判据（51.2）必须是「**N 件交付物文件在位**（绝对路径可 Read，在位件数 ≥ N）」；**禁止**把「计数=0」「无产出」「No such file」「未生成」「本批零生成」写成该 R 行的 covered/PASS 判据。51.2 的「计数=0」形态**仅适用**于 51.5 盘点口径（盘点结论=资产已在库故不生成，属需求项本身 0 生成量），**不适用**于用户显式要求的交付物——用户要求 1 张母图，「0 张」不是 covered，是 uncovered。VC 期望 `No such file`/计数=0 的「0 母图=PASS 型 VC」即本条封堵的结构性 0 产出入口。若用户对该交付类别显式挂起（51.11），该 R 行按 51.3 判 uncovered/partial（非 covered）并显式列未交付项，终态只可 PARTIAL。

51.11 **留口/挂起须有用户逐字让步锚（parked-deliverable concession anchor，扩展 51.4）**：任何把交付类别**移出本任务范围或降为 0 产出**的处置（「母图留口」「B 型任务移交」「设定先行」「后续再补」「本次不做」），必须同时满足：① `user-session-log.md` 存在**同号逐字条目**（`## #N`）承载用户对该缩水的**显式同意/让步原话**；② task_plan.md「Decisions Made」登记该条目号 + 逐字摘录（51.4 自缩水禁令登记面）；③ 该 R 行覆盖判据按 51.10 记 uncovered/partial，并在 delivery-summary「需求覆盖核对」区块显式列未交付项（51.3）。**仅出现在理解镜像（80.7 非权威对照面）或计划正文的「用户裁决」字样不构成让步锚**——理解镜像不可替代逐字原文（80.4 权威序）；`user-session-log.md` 无同号逐字条目且 Decisions 无 R 编号让步登记 = 该缩水处置 = 51.4 自缩水违规，终态禁 COMPLETE。

51.12 **媒体类交付计数条目（pointer Rule 50.1）**：媒体/母图类 R 行（51.9）在计划期原子验收条目表（Rule 50.1）中必须落为**数量型条目**（类型 C：期望件数 N，判定刻度=在位件数 ≥ N；N 由该 R 行导出），**禁只落存在性 P 条目**（50.1 的 P=有/无二值，无法承载「N 件」语义——0 产出即 PASS 的结构性入口）。Rule 50 全文在 media-planner 卫星（`../../media-planner/references/critical-rules-media.md`）；本条只立「可计数交付必须可计数」的不变量，媒体轴拆分仍走 Rule 47。

51.13 **机制（零新 config 键 — 与 43.4/47.4/50.6 同范式，L0-T 文本优先）**：判定面=LLM 行为（计划期交付类别识别/计数判据/留口让步锚，非机器触发）；机器面=`scripts/selftest-requirement-coverage.sh` 扩展静态守护（51.9-51.13 子条文本锚 + 事故判例锚「0 母图即 COMPLETE」+ SKILL.md 51 bullet 联动 + media-planner Rule 50 计数指针 + 零新键负断言）；既有 51.1-51.8 与 Rule 47/50/66/84 原文零改动（Rule 36.5 纯增量）。
- **51.14 完成声称操作类型与物理可行性门（claim-type honesty — task-drift-fakeqc-20261115 判例）**：完成/交付类声称必须三要素齐备，缺一禁用「完成」措辞（豁免面见文末适用面——trivial 一行式免 ③ 实测耗时项）：① **操作类型档位（实词自证）**：按语义档位自证——L1 机械/统计级 ＜ L2 抽样级 ＜ L3 逐件语义处理级 ＜ L4 创作/改写级；措辞档位不得高于实际档位。域映射示例（列举可扩展）：内容 L1 正则/机械扫描/L2 抽样审读/L3 逐篇语义审读/L4 文字改写/优化；代码 L1 lint·grep/L2 抽样 review/L3 逐行审读/L4 重构修复；媒体 L1 参数校验/L2 抽帧目检/L3 逐帧审看/L4 剪辑重制。禁止用语义上位词包装低语义工作（机械扫描级工作只可称「机械扫描/取证完成」，禁称「审核完成/审读完成/优化完成」）；② **覆盖范围实数**：N/总数（未覆盖面单列）；③ **实测耗时**：产物时间戳或执行记录锚。**物理可行性对照**：若 ① 所指操作类型存在近期实测单件成本（如语义审读 2-4.5 分钟/篇），声称耗时 < 件数×单件成本下限÷K 时禁以该操作类型「完成」声称，只能按 ① 的真实低档类型+真实覆盖数呈报（K=并发执行体数，缺省 3，须在声称中写明 K 的依据：单执行体/派发 N 子代理/批量接口）。**适用面**：对外交付/终态完成/阶段成果上报；单文件 ≤3 行 trivial 修改的自述可一行式（操作类型+覆盖 1/1），免耗时项。**与 51.3/51.8 分工**：51.3 管「做了用户要的事没有」（覆盖对照），51.8 管「没测试就声称」，本条管「做了的没做够档的事怎么称呼」（措辞不得高于实际操作类型）。机制=L0-T 文本锚。判例锚：224 篇 ≈5 分钟正则扫描被表述为「完成 published 内容审核」（零改写零语义审读自认于取证报告 E4-03/E4-05；语义审读实测见判例会话 progress「逐篇语义审核首批示范」条目）（判例=task-drift-fakeqc-20261115 判例）。

51.15 **规范基线冻结与防倒退（Spec-Baseline Freeze，P0，2026-11-19 task-spec-baseline-freeze-20261119；判例 sess_ba603cf5 分镜 4-12s 硬约束被静默降级为 3s/15s）**：任务中凡「已确立且影响验收的业务硬约束」（下称规范基线 Spec-Baseline，例：视频/分镜单镜时长 4-12s、画面元素数量上限、禁用项、格式/字段定数、字数区间等），计划期必须在 `task_plan.md`「🔒 规范基线（Spec-Baseline）」区块逐条登记：`spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | sha256(来源片段)`。**双向显式铁律**：区间型硬约束必须同时登记上下界（如 `4s≤单镜≤12s`），禁只写单边（如仅 `≤12s`）——单边口径等于无下限，是 3s 类违规过审的机制根因（判例：C87 只写 `≤12s` 缺 ≥4s）。该区块随 `task_plan.md` 纳入 Rule 20.1 SHA-256 attestation 锁定面，无需新增脚本；执行期修改/放宽/删除任一基线项、或以「超拍登记/NOTE 保留/叙事必要」类软豁免放行越界值 = 等同改判据，唯一合法路径=STOP→用户显式授权→Decisions Made 登记→更新基线→重跑 attest 重锁；未走此流程的降级 = `[SPEC-BASELINE TAMPERED]`（PLAN TAMPERED 同族 P0，交付作废）。**执行链四环绑定**：派发必带（22.4e）、复检逐条核验（103.3b）、返工/续写全量回归（106.7）、终验基线门（verification-gate 84.15），缺一即视为规范未受管。**登记前置强化**：计划期须对用户/项目/SOP/技能中「已确立硬约束」做来源扫描，候选约束逐条登记进基线区块；确认无基线候选须显式写 `none-justified`，禁静默遗漏（登记遗漏=未受管）。**通用修改合规门跨域指针**：本条管已登记基线的冻结与四环消费；对「未登记规范/执行期就地放宽/单边口径」的全部修改，须先过纪律域 Rule 74.7 通用修改合规门（合规四元组 + 无依据放宽 P0 禁止），先过 74.7 再判是否叠加本条——两门互补，禁以「未登记」为由绕过合规论证。机制=L0-T 文本锚 + 复用现有 attest/check 门，零新脚本零新 config 键。 **全档位必填与四环机器化（2026-11-26 task-spec-consumption-chain）**：全档位必填（l0-lite 零 attest 除外）；内容类计划四槽（命名/节奏/语言/参考对应）缺槽须 NA+理由；计划期 spec-scan 六源扫描留 [spec-scan] 收据；attest 锁定前 shell-out check-spec-baseline.sh 不过不锁（逃生口 --skip-spec-gate 须交付披露）；todo 基线组 B19 全档位必带；派发携带块由 spec-brief CLI 生成原样携带；终验 SPEC-GATE（check-complete shell-out --final）未逐条验真不得判 COMPLETE；计数型判据不得单独充当规范覆盖 [2026-11-26 task-spec-registry-generalization] What: 维度注册表化——内容类必覆盖集由种子注册表 skills/task-planner/config/spec-registry.tsv（4 槽种子 scope=content-all + logic/continuity/format/safety opt-in 种子）∪ 项目级 <repo-root>/.spec-registry.tsv 声明维度（scope=project 即强制）∪ spec-scan 归纳命中维度（suggest_dims，NA 豁免可用）三层合并；Why: 四槽硬编码对新场景（新维度/新项目类型）静默失效，注册表化后新场景零代码接入。机器面=check-spec-baseline.sh C7 维度覆盖检查读注册表与 .spec-scan.tsv；禁改种子四槽的 content-all 适用域（向后兼容锚）

<!-- migrated from task-planner/references/critical-rules-part04.md -->
### Rule 109 独立审计门（audit-before-delivery）— task-planaudit-20261116（P0；目标：不将未经审计的产出交给用户；判定面=一切交用户可见的需审核产出；衔接 Rule 51/70/74/80/103/84/108/69）

> 原则总则：任何需要审核的产出（计划/报告/总结/分析/上抛呈报/裁决材料等），在交付用户之前必须经过独立审计——由独立上下文（全新子代理或独立检查体）对照需求锚与证据复核其完整性、合理性与可靠性；主进程不得自判达标后跳过审计直接交付。本条=原则总则+计划面强制门+覆盖面映射；已识别覆盖面非穷尽，未列面按 109.5 判定规则默认适用。

109.1 **总则（audit-before-delivery）**：独立审计三要素——①审计体独立（与产出者不同上下文，禁止自我复核冒充独立审计）②对照权威锚（用户逐字原话 Rule 80/需求锚 Rule 51.1，原话面>转译面）③裁决可登记（结论+问题清单+修复对照落盘 progress.md/verification.md）。已识别覆盖面（非穷尽，映射见 109.4）：计划面（109.2 强制门）、执行产物面、终验面、报告/总结面、上抛裁决面。未列面按 109.5 判定规则默认适用简版独立复核，禁止以「枚举面未含」为由跳过。

109.2 **计划面强制门（D1 前审计）**：任何计划或方案稿（任何档位、任何版本）在展示/D1 授权前必须交独立子代理（首选 critic）审计；插入点=①初稿首次呈用户前（含 plan mode 计划稿）；②计划产出盘上复核+智能子动作（冲突分析/隔离决策/Spec 判定）完成后、计划确认展示前；B/C/D/E 类任何计划（再）展示/确认前同样过门（修订重审简版=仅审变更增量+上轮问题闭环）。审计输入材料包=task_plan+user-session-log 逐字锚+knowledge-brief+上轮问题清单；初稿阶段（计划目录还没建）输入包=方案稿全文+用户逐字原话。裁决映射（由审计体出具，主进程只登记）：`0 CRITICAL 且 0 IMPORTANT ⇒ APPROVED，否则 REJECTED`（新发现=新增 CRITICAL/IMPORTANT；WARNING/QUESTION/NIT 留档不阻断）；达标=0C/0I 且连续一轮零新发现。REJECTED→打回修正（主进程驱动 Plan Writer 重派，22.4a/62.2 单写者不变）→再次审计，轮次不设上限；连续 ≥3 轮无实质进展→呈报用户裁决（goal 语境：不 AskUser，独立仲裁一次后按 28.9②④ 登记待授权清单/判据上限，续推按 28.9⑤ 固定点应答）（2026-11-21 机器口径=最近 3 个连续 REJECTED 轮中 `severity∈{C,I}` 且 `state∈{open,new}` 的显式 issue key 集完全相同——无清零、无新增；无 issues 字段的轮视为无信号跳过；末轮 APPROVED 视为真实收敛，一律不命中）。命中后**禁止继续自动派发同类修复**，改走 decision-arbiter→AskUser 上报用户裁决（机器面 reason=`NO_PROGRESS_STREAK_3`，见 109.8）；简版再审输入包=仅变更增量+上轮问题清单，禁整包重审放大重复发现。每轮固定留痕 progress.md `[plan-audit-R<N>]`（轮次/审计体/结论/问题清单/修复对照）。阻断语义：未经 APPROVED 禁展示/禁 D1 yes/禁 attest/禁清哨兵；本门不适用 Rule 44.3 超时自动通过。审计体降级链=critic→重试 1 次→decision-arbiter→general-purpose→AskUser（逐级留痕）。[2026-11-24 task-perf-default-mini] 脚本刹车：累计 2 轮 REJECTED 且无 APPROVED → planctl 写入时打印 [audit-cap]，PreToolUse 对 Agent 派发 exit 2 拦截（decision-arbiter 例外），直到登记 [audit-converge] 收口行；「轮次不设上限」仅指有实质进展的迭代（每轮 issues 在收敛），无进展轮数由本刹车约束。【2026-12-10 task-drift-recall 迭代侧约束】审查/修订循环每满 2 轮执行入口「迭代对齐回顾」（critical-rules-drift.md §64.8）：调 task-drift-guard，锚=user-session-log 逐字原话（uslog 未建补建回填；plan mode/初稿引会话原话逐字、建目录后回填）；判 ⚠️/🔴 或有原话字面外新项=暂停循环逐条请示；0C/0I 只构成展示准入，完成判据=uslog 原话逐字对照。

109.3 **无豁免**：任何方案或计划稿，任何档位、任何版本，呈用户前必须先过独立子代理审查。[2026-12-10 task-plan-isolated-review] 用户裁决「所有方案都不是跳过审核的缘由 必须要求走审核」，原「分档豁免」与 `[plan-audit-skip]` 登记作废。

109.4 **已识别覆盖面映射（引用不改写卫星语义）**：执行产物面=Rule 103 双轮质检（task-dispatch 卫星）+Rule 84.4 盘上复核+Rule 106 修改后复检（task-discipline 卫星）；终验面=Rule 33.3 独立复验+Rule 84.5 终验 SOP+Rule 84.7 内容型独立审查+Rule 108 交叉验证（verification-gate 卫星）；上抛裁决面=Rule 69 decision-arbiter 四态裁决+Rule 70 呈报四要素（task-discipline 卫星）；报告/总结面=交付总结/分析报告交付用户前按 109.1 三要素过独立审计（内容型走 84.7，其余简版复核并留痕）；计划面=109.2。主进程直做/白名单/103.7 豁免产出的交付前审计由本条兜底。

109.5 **未列面判定规则**：产出满足任一即需独立审计——①交付后用户可见且含判断/结论性内容（非纯机械回执）②错误传导代价高（被用户据以决策）③产出者与结论利益相关（自证倾向）。命中→简版独立复核（全新上下文第二读对照权威锚+一行留痕 `[audit-before-delivery]`）；三问全否→留一行不适用理由即可。

109.6 **留痕与登记**：审计轮次/结论/问题清单/修复对照按载体落盘（计划面=`[plan-audit-R<N>]`；其余面=`[audit-before-delivery]`；无豁免留痕，见 109.3）；终验时审计留痕作为完成声称证据链组成部分（Rule 51.14 档位自证）。

109.7 **文本优先与机器面边界**：本条为文本条款承载；selftest 断言/attest 接线/门控脚本属机器面范围扩张，未经用户显式授权禁实施（宪法 §十 文本优先铁律；候选清单=plans/task-planaudit-20261116 CA-6）。

109.8 **机器强门（已授权范围，2026-11-16 用户授权「1 授权 2 测试」；task-auditgate-machine-20261116 落地）**：计划审计门的机器面由三件套承载——`scripts/check-plan-audit-gate.sh`（独立判定器）+ `attest-plan.sh` `[audit-gate]` 接线（window-lint 后/hash 前）+ `scripts/selftest-plan-audit-gate.sh`（自测）：① lane 判定=task_plan.md 行首 `plan_tier:`/`execution_lane:` 声明（L1/L2 必审、mini×L1 并存按最严、standard/full 必审、无声明输出 `[audit-gate] SKIP legacy-no-decl` 放行并登记存量迁移）；② `[plan-audit-skip]`（行首声明行）仅轻量档放行，L1+ 拒锁——L1+ 唯一逃生=attest `--skip-audit-check`（WARN+交付披露）；③ APPROVED 末段聚合边界止下一个 H2 `## ` 行+结论行 ERE 行首锚定（`- 轮次: R<N> | 审计体: <体> | 结论: **APPROVED**`）+最小形态三 token（`审计体:`/`轮次:` 段内子串、`问题清单` 容忍括注后接冒号）；④ rc 契约 0=放行/1=拒锁/2=输入异常 fail-open+WARN（progress.md 缺失/不可读=rc2、存在但空=无留痕 rc1；**attest enforce 档下 checker rc2 同拒锁——审计证据缺失不得借 IO 异常旁路写锁，CR W-1；warn 档维持 fail-open**）；⑤ enforce 阶梯 env-only `TASK_PLANNER_AUDIT_GATE_ENFORCE`（enforce/warn/off，**默认 warn 首版起步**——存量不重锁；零新增 config 键）；⑥ `skip_audit`/`AUDIT_GATE_ENFORCE`/`sha256(progress.md)` 三项必入 attest `_attest_cksum` 缓存键。⑦ 无进展止损（2026-11-21 task-audit-rework-cap-20261121，授权范围=根治 R1→R9 反复打回）：`planctl.py check audit` 在末段判定前取最近 3 个连续 REJECTED 轮比较 `issues[]` 开放 C/I key 集，完全相同 → stdout `NO_PROGRESS_STREAK_3 ESCALATE_USER_DECISION_REQUIRED <details: 各轮 key 集合>` rc 1，`status.no_progress_streak` 供观测；`check-plan-audit-gate.sh` JSON shim 全文透传该 reason，MD fallback 从 `[plan-audit-RN]` 段问题清单行保守解析显式 `C-\d+`/`I-\d+`（剥「残留/已修/修复中」尾缀），解析不到任何 key 仅 `WARN NO_ISSUE_KEYS legacy` 不硬升级；末轮 APPROVED 无条件 PASS（收敛不误伤）；rc 0/1/2 与 `[audit-gate]` 前缀外契约不变。本条仅登记上述已授权机器面，不扩其他机器面（109.7 继续适用）。[2026-11-24 task-perf-default-mini] 脚本刹车：累计 2 轮 REJECTED 且无 APPROVED → planctl 写入时打印 [audit-cap]，PreToolUse 对 Agent 派发 exit 2 拦截（decision-arbiter 例外），直到登记 [audit-converge] 收口行；「轮次不设上限」仅指有实质进展的迭代（每轮 issues 在收敛），无进展轮数由本刹车约束。

109.9 **第一性透镜（审查体必答；[2026-12-10 task-plan-isolated-review]）**：审查体须对方案稿逐项作答，每问给结论+证据锚（方案内引用或仓库 file:line），不得跳项：① 终态与必要性（第一性原理·终态先行）：用户要的可观察结果是什么（引原话）？方案引入的每个新增物（目录/文件/脚本/步骤/条款/配置键/依赖）各服务于哪个终态——去掉它会损失什么？答不出损失=非必要。② 同构复用：同类既有物放在哪、怎么安装/验证/部署？新增物是否与它们同位置、走同一条既有链路？凡需专属分支、二级位置或另一套口径才能工作的，写出「与既有物同位置同链路」的替代形态并对比收益。③ 更简方案与自选决策：至少说出一个更简单的替代方案及其被否理由；方案中未经用户裁决的自选位置/形态/范围逐条列出并评估长期代价（维护/安装/认知）。④ 忠实度：对照用户逐字原话——多做了什么、漏了什么、是否把手段当目标。⑤ 预演失败（反演）：按此方案执行完，最可能在哪里返工或变成摆设（装不上/没人执行/两套口径）？最早的可观察失败信号是什么，方案里的验证步骤能否抓到？记法：①非必要新增物、②专属分支/二级位置且替代形态收益更高、③自选决策造成长期负担或更简方案被无声排除、④多做/遗漏、⑤验证抓不到所述失败信号——均记 IMPORTANT 及以上；五问全过才可 APPROVED。判例：task-v100 review-library（存放位置为自选决策，批准前零审查）。机制零内容域写死。

Why：主上下文分析偏差可直达用户（RCA：计划产出→D1 之间无独立复核环节；本机制首个实跑判例=task-planaudit-20261116 计划自身 R1 REJECTED 18 发现→迭代 R3 APPROVED，端到端实证缺口真实、机制有效）；独立上下文审计=消除生产者自证偏差的最小机制；分档豁免已于 2026-12-10 由用户裁决废除（见 109.3）。

<!-- migrated from task-planner/references/critical-rules-part08.md -->

#### Rule 133 起效证明门（Effectiveness Gate，P0, 2026-12-06 task-effectiveness-gate-20261206；治理目标：根治「交付文档/指针齐全、VC 全 pass 即称完成，但真实执行链零消费、零起效」的虚假实现）

**建制（为什么有这条）**：用户 2026-12-06 #1 原话（判例会话 sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04 的 user-session-log.md）——「生成了一堆所谓的文档 实际 不在真正的创作过程起效…这种 虚假实现的情况…必须纠正」。该判例完成时点 VC 全 pass，但 `chain_integrity_check.py:628` 调用点不存在（`:547` 只有函数定义；`c4d00fb`/`be27ae5` 在 `3a539bb` 验收 accepted 之后才补挂）。本条把「交付物被真实执行链消费/起效」制度化为计划期判据 + 终验门；判例只作判别载体，机制零内容域写死（对齐 Rule 128–131 体例 `critical-rules-part05.md:217-259`：建制/分条/判据命令/通用面三问/增补记录）。

- **133.1 适用判据（开放词表，项目侧可扩展，P0）**：命中即适用——「机制/判据/门/技能/规范/门禁/门禁真源/挂接/判据文档」+「生效/起效/消费/调用点/主动面/被动面/加载链」组合词；生效声明词表 = `起效|生效|消费|调用点|主动面|加载链|被.*消费|[eE]ffectiveness|replay`。词表项目侧声明（对齐 Rule 131.1 开放词表），扩展载体 = `plan-state.json` 的 `scope_limits` 中 `category=生效声明词表` 的 `allow` 列表追加（结构见 `planctl.py:264` 的 `{"category": "", "allow": [], "deny": []}`）；机制零写死「basic-logic-gate/钓鱼/资源/创作」等内容词。非机制交付（纯一次性文档/数据）不适用，登记 `[effectiveness:N/A]` + 理由。What=开放词表判适用 + 项目侧 allow 扩展；Why=避免以内容域特化替代机制判定，同时给新场景留可审计扩展口。判据命令：`grep -nE '起效|生效|消费|调用点|主动面|加载链|被.*消费|[eE]ffectiveness|replay' skills/task-planner/references/critical-rules-part05.md` + `grep -nF '"scope_limits"' skills/task-planner/scripts/planctl.py`。
- **133.2 三要件（P0）**：凡 133.1 命中的交付，完成声称前须同时满足——①生效声明：`requirements[].text`/`goals[].verify`/`vcs[].criterion` 声明「交付由哪条执行链消费」（行为动词 + 消费面 path，禁「挂接 15 处」式纯指针）；②可回放命令：`vcs[].command` 含指向消费面的可执行命令（函数定义 + 调用点双命中，或 `--fixture` 回放），非仅 `rg -l` 计数/文档写入；③时点证据：`[effectiveness:replay]` 锚在 COMPLETE 前落盘（findings/progress），锚含消费面 `path:line` 与双向结果（判例形态 FAIL / 合规形态 PASS），锚须可解析（文件存在且行号在界，复用 `check-research-footing.sh:300-339` resolve_pathline 判据）。任一缺 = 不得翻 COMPLETE（把 `check-vc-nonvacuous.sh:14-22` 的「无检查力真空」升级为「有检查力但判错对象」）。What=声明/命令/时点三闸同时成立；Why=只有三件齐备才证明「被消费」，单指针或单回放记录均可由判例原样伪造通过。判据命令：`grep -nF '[effectiveness:replay]' skills/task-planner/references/critical-rules-part05.md` + `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（rc=0）。
- **133.3 不充分证据类（P0）**：以下六类**不构成**起效证据——①指针计数（判例 VC-2 式 `rg -l` 命中 N 文件，`verification.md:18`）；②纸面回放写入文档（VC-4 式「回放记录写入 verification.md」，`:20`）；③「不破坏现有链路 exit 0」（VC-5，`:21`）；④未授权 FAILOPEN（`gate-waivers.jsonl:1-30`，`authorized:false`）；⑤函数定义存在但无调用点（仅 `chain_integrity_check.py:547` 而无 `:628`）；⑥事后补挂（git 时序显示调用点晚于完成声称，`git log -6` 的 `c4d00fb`/`be27ae5` 在 `3a539bb` 之后）。命中任一类且无 133.2 三要件 = FAIL。What=六类反例显式枚举为判据；Why=这些形态在既有门下都是「真命令 + 全绿」，不点名即会被当作起效证据重演。判据命令：`grep -nF '不充分证据类' skills/task-planner/references/critical-rules-part05.md`（六类①②③④⑤⑥同段命中）+ `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（六类负例全命中 FAIL，rc=0）。
- **133.4 机器门判据命令形态（P0）**：门=`bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir> [--only E1|E2] [--warn|--enforce]`，扫描面=`goals[].verify`/`requirements[].text`/`vcs[].criterion`/`vcs[].command`/`vcs[].evidence` 五列（不扫纯计数列）；证据锚 `[effectiveness:replay] <消费面 path:line>; 判例形态 FAIL / 合规形态 PASS; <命令>`；豁免唯一通道=纯文档/一次性数据交付，须 `<plan-dir>/.research-budget-side/<sid>.exempt`（理由 ≥10 字）+ findings `[effectiveness:N/A]` 双锚，缺一即不豁免、禁拆大交付规避（对齐 Rule 131.3 累计判）。四层=①计划期生效声明 ②完成前 E1/E2 硬门 ③findings/progress 登记对账 ④收尾审计恒 warn；接线 `check-complete.sh` + `config/gate-schedule.tsv`（对齐 Rule 131.4 四层）。档位 env `TASK_PLANNER_EFFECTIVENESS_ENFORCE=enforce|warn|off` 默认 **enforce**（enforce=FAIL 阻断 COMPLETE、warn=FAIL 只告警、off=整门 SKIP 且 decisions 登记理由）；rc 0=PASS/SKIP、1=FAIL、2=输入错误（对齐 `check-research-footing.sh:28-30`）。`plan_tier ∈ {mini, l0-lite}` 或 `created_at < 2026-12-06`（上线日）整门 SKIP 并留痕，但含 133.1 机制交付声明的不 SKIP（防降档绕过）；零新 config.json 键。守护 `scripts/selftest-effectiveness.sh`（正负控制 + 判例回放）。What=门名/扫描面/豁免/档位/rc/守护全定；Why=条款必须能在 COMPLETE 前硬拦，档位与 SKIP 留可审计口但不默认放宽。判据命令：`grep -nF 'TASK_PLANNER_EFFECTIVENESS_ENFORCE' skills/task-planner/references/critical-rules-part05.md` + `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（rc=0）。接线面：enforce 档下门 rc=2 同样阻断终验（输入/环境异常不放行，warn/off 除外）。
- **133.5 判例锚与通用面三问（P0）**：判例锚 = 会话 `sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04`（StoryLab：27 处 md 挂接 + VC 全 pass + 30× FAILOPEN，完成时点 `chain_integrity_check.py:628` 零消费，二次令 `c4d00fb` 才补挂）——只作判别载体，机制零内容域写死。互认边界（对齐设计 §5 口径）：Rule 113 管格式面「产出形态与示例一致」、本条管「产出被执行链消费」，文档指针可 113 PASS 而 133 FAIL；Rule 115 管声明源→消费链的通用性登记，本条管交付物→真实执行链的起效证据，词表互认不重造；Rule 132 管纠正前方案优选，本条管改完是否真起效，不重复其门、不改其文件；`check-vc-nonvacuous.sh` 拦真空命令字面集（fail-open 边界不变），本条拦「有检查力但判错对象」，两门互补不互吞；Rule 84.3/84.5 正文不改，本条为其附加判据维度，133 FAIL 时即使全绿也不得翻 COMPLETE；Rule 131 只复用四层/豁免双锚/env 档位体例，不挂 F 通道（否决语义错配的复用）。通用面三问：①换项目/源类型成立（开放词表 + 通用 plan-state 列 + `path:line` 可解析锚，判例在 StoryLab、门落 task-planner 即跨项目实证；代码项目消费面=函数调用点、数据项目=pipeline step，三要件形态不变）②与既有消费链互认、零双口径（接 check-complete + gate-schedule，113/115/132/nonvacuous/84.x/131 分工如上）③部署位形态实测=实现期 VC（薄壳/全量三态至少薄壳抽跑，对齐 Rule 128.5），本条条款落地不代实测。What=判例回归 + 三问自检；Why=防点状补丁把技能改造成只能解决单一问题（项目级铁律 §2.6），并保证与既有门并行不冲突。判据命令：`grep -c 'sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04' skills/task-planner/references/critical-rules-part05.md` ≥1 + `grep -c '通用面' skills/task-planner/references/critical-rules-part05.md` ≥1。
- **133.6 增补记录**：2026-12-06 task-effectiveness-gate-20261206（用户 #1 原话「生成了一堆所谓的文档 实际 不在真正的创作过程起效…虚假实现…必须纠正」）；判别性验证=判例形态回放（VC-2 `rg -l` 计数 + 30× 未授权 FAILOPEN + 无 `:628` 调用点 → 门 FAIL）+ 合规形态（`:628` 调用点在位 + `[effectiveness:replay]` 锚可解析 → PASS）+ 三要件缺一负例（缺声明/缺回放/缺时点各一）+ 实现期部署位薄壳实测；配套 = 方案 B 层 VC「消费判据」文本增量，不作为实现主干；已否决 = 只写规则指针不加机器门（判例原样重演）、把起效判据塞进 `check-vc-nonvacuous.sh` 字面集（越其 fail-open 边界）、把起效门挂成调研门 F8（语义错配）。What=记录裁决与判别性验证；Why=使后续回归有可复现的正反例与已否决路径，避免重复提出。判据命令：`grep -nF '判别性验证' skills/task-planner/references/critical-rules-part05.md` + `grep -cE '^#### Rule 133' skills/task-planner/references/critical-rules-part05.md` = 1 + `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（rc=0）。
