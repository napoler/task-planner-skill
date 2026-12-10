# Critical Rules — 验证全链路域（Verification Gate 卫星）

> 本文件 = task-planner 第 12 卫星 verification-gate 规则全集，管**任务验证全链路**：计划期 VC 可执行化设计（Rule 84.1/84.3）→ 执行期 V-N 逐项校验与子代理产出复核（Rule 84.4）→ 终验 VC 逐条复验（Rule 84.5）。
>
> **迁移注记（task-v173 验证技能独立化）**：VC 规则由主技能 `references/goal-gate.md` 迁移为本文件 Rule 84.3；子代理验证协议由主技能 `references/completion-gate.md` 迁移为 Rule 84.4。迁移后主技能 `goal-gate.md`/`completion-gate.md` 改为指针（指向本文件），避免双份正文漂移（Rule 82 禁镜像副本）。
>
> **边界（Rule 82 分层）**：本卫星收编「验证机制规则」（VC 设计/可执行性/子代理验证/终验复验 SOP）；核心执行面规则保留原位——Rule 26（质量门控惩罚映射）、Rule 51（需求覆盖与完成声称）、Rule 66（goal 单元逐 goal 验证）全文仍在核心 `../../task-planner/references/critical-rules.md`，本文件以指针引用其验证面，不复制正文。
## S92 切分索引（S92 单文件 ≤30,000B 硬门，2026-12-10 task-skillfix-p0-20261210）

> 本文件按 S92 切分：本文件保留 Rule 84/108/26 原文，Rule 51 与 Rule 109/133 逐字迁至下列分卷，零删改；原路径保留避免 S64 死引用。

- `references/critical-rules-verification-part01.md`（15864B）— 简介：Rule 51 需求覆盖与完成声称门控（task-v129）。触发：判定需求是否逐条覆盖、能否声称任务完成时；关键词：critical-rules-verification-part01 Rule51 需求覆盖 完成声称
- `references/critical-rules-verification-part02.md`（21427B）— 简介：Rule 109 独立审计门（audit-before-delivery，含 109.9 透镜）、Rule 133 起效证明门（Effectiveness Gate）。触发：方案/计划稿呈用户前审计、判定 APPROVED/REJECTED、审计无进展刹车、判定交付是否真实起效时；关键词：critical-rules-verification-part02 Rule109 Rule133 独立审计 起效证明 audit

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
