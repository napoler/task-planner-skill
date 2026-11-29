# Critical Rules 分卷 04（Rule 索引见 references/critical-rules.md）

> 触发：需要查阅本卷覆盖的规则原文时；关键词：critical-rules 规则全文

### Rule 109 独立审计门（audit-before-delivery）— task-planaudit-20261116（P0；目标：不将未经审计的产出交给用户；判定面=一切交用户可见的需审核产出；衔接 Rule 51/70/74/80/103/84/108/69）

> 原则总则：任何需要审核的产出（计划/报告/总结/分析/上抛呈报/裁决材料等），在交付用户之前必须经过独立审计——由独立上下文（全新子代理或独立检查体）对照需求锚与证据复核其完整性、合理性与可靠性；主进程不得自判达标后跳过审计直接交付。本条=原则总则+计划面强制门+覆盖面映射；已识别覆盖面非穷尽，未列面按 109.5 判定规则默认适用。

109.1 **总则（audit-before-delivery）**：独立审计三要素——①审计体独立（与产出者不同上下文，禁止自我复核冒充独立审计）②对照权威锚（用户逐字原话 Rule 80/需求锚 Rule 51.1，原话面>转译面）③裁决可登记（结论+问题清单+修复对照落盘 progress.md/verification.md）。已识别覆盖面（非穷尽，映射见 109.4）：计划面（109.2 强制门）、执行产物面、终验面、报告/总结面、上抛裁决面。未列面按 109.5 判定规则默认适用简版独立复核，禁止以「枚举面未含」为由跳过。

109.2 **计划面强制门（D1 前审计）**：L1+ 计划在展示/D1 授权前必须交独立子代理（首选 critic）审计；插入点=计划产出盘上复核+智能子动作（冲突分析/隔离决策/Spec 判定）完成后、计划确认展示前；B/C/D/E 类任何计划（再）展示/确认前同样过门（修订重审简版=仅审变更增量+上轮问题闭环）。审计输入材料包=task_plan+user-session-log 逐字锚+knowledge-brief+上轮问题清单。裁决映射（由审计体出具，主进程只登记）：`0 CRITICAL 且 0 IMPORTANT ⇒ APPROVED，否则 REJECTED`（新发现=新增 CRITICAL/IMPORTANT；WARNING/QUESTION/NIT 留档不阻断）；达标=0C/0I 且连续一轮零新发现。REJECTED→打回修正（主进程驱动 Plan Writer 重派，22.4a/62.2 单写者不变）→再次审计，轮次不设上限；连续 ≥3 轮无实质进展→呈报用户裁决（goal 语境：不 AskUser，独立仲裁一次后按 28.9②④ 登记待授权清单/判据上限，续推按 28.9⑤ 固定点应答）（2026-11-21 机器口径=最近 3 个连续 REJECTED 轮中 `severity∈{C,I}` 且 `state∈{open,new}` 的显式 issue key 集完全相同——无清零、无新增；无 issues 字段的轮视为无信号跳过；末轮 APPROVED 视为真实收敛，一律不命中）。命中后**禁止继续自动派发同类修复**，改走 decision-arbiter→AskUser 上报用户裁决（机器面 reason=`NO_PROGRESS_STREAK_3`，见 109.8）；简版再审输入包=仅变更增量+上轮问题清单，禁整包重审放大重复发现。每轮固定留痕 progress.md `[plan-audit-R<N>]`（轮次/审计体/结论/问题清单/修复对照）。阻断语义：未经 APPROVED（或豁免登记）禁展示/禁 D1 yes/禁 attest/禁清哨兵；本门不适用 Rule 44.3 超时自动通过。审计体降级链=critic→重试 1 次→decision-arbiter→general-purpose→AskUser（逐级留痕）。[2026-11-24 task-perf-default-mini] 脚本刹车：累计 2 轮 REJECTED 且无 APPROVED → planctl 写入时打印 [audit-cap]，PreToolUse 对 Agent 派发 exit 2 拦截（decision-arbiter 例外），直到登记 [audit-converge] 收口行；「轮次不设上限」仅指有实质进展的迭代（每轮 issues 在收敛），无进展轮数由本刹车约束。

109.3 **分档豁免（比例原则，对齐 Rule 38.7）**：mini/L0/trivial=轻量复核（主进程盘上复核+基线自查）或登记豁免（一行留痕 `[plan-audit-skip]`+理由）；L0-E 天然豁免；禁止把本门实施为一刀切仪式膨胀。

109.4 **已识别覆盖面映射（引用不改写卫星语义）**：执行产物面=Rule 103 双轮质检（task-dispatch 卫星）+Rule 84.4 盘上复核+Rule 106 修改后复检（task-discipline 卫星）；终验面=Rule 33.3 独立复验+Rule 84.5 终验 SOP+Rule 84.7 内容型独立审查+Rule 108 交叉验证（verification-gate 卫星）；上抛裁决面=Rule 69 decision-arbiter 四态裁决+Rule 70 呈报四要素（task-discipline 卫星）；报告/总结面=交付总结/分析报告交付用户前按 109.1 三要素过独立审计（内容型走 84.7，其余简版复核并留痕）；计划面=109.2。主进程直做/白名单/103.7 豁免产出的交付前审计由本条兜底。

109.5 **未列面判定规则**：产出满足任一即需独立审计——①交付后用户可见且含判断/结论性内容（非纯机械回执）②错误传导代价高（被用户据以决策）③产出者与结论利益相关（自证倾向）。命中→简版独立复核（全新上下文第二读对照权威锚+一行留痕 `[audit-before-delivery]`）；三问全否→留一行不适用理由即可。

109.6 **留痕与登记**：审计轮次/结论/问题清单/修复对照按载体落盘（计划面=`[plan-audit-R<N>]`；豁免=`[plan-audit-skip]`；其余面=`[audit-before-delivery]`）；终验时审计留痕作为完成声称证据链组成部分（Rule 51.14 档位自证）。

109.7 **文本优先与机器面边界**：本条为文本条款承载；selftest 断言/attest 接线/门控脚本属机器面范围扩张，未经用户显式授权禁实施（宪法 §十 文本优先铁律；候选清单=plans/task-planaudit-20261116 CA-6）。

109.8 **机器强门（已授权范围，2026-11-16 用户授权「1 授权 2 测试」；task-auditgate-machine-20261116 落地）**：计划审计门的机器面由三件套承载——`scripts/check-plan-audit-gate.sh`（独立判定器）+ `attest-plan.sh` `[audit-gate]` 接线（window-lint 后/hash 前）+ `scripts/selftest-plan-audit-gate.sh`（自测）：① lane 判定=task_plan.md 行首 `plan_tier:`/`execution_lane:` 声明（L1/L2 必审、mini×L1 并存按最严、standard/full 必审、无声明输出 `[audit-gate] SKIP legacy-no-decl` 放行并登记存量迁移）；② `[plan-audit-skip]`（行首声明行）仅轻量档放行，L1+ 拒锁——L1+ 唯一逃生=attest `--skip-audit-check`（WARN+交付披露）；③ APPROVED 末段聚合边界止下一个 H2 `## ` 行+结论行 ERE 行首锚定（`- 轮次: R<N> | 审计体: <体> | 结论: **APPROVED**`）+最小形态三 token（`审计体:`/`轮次:` 段内子串、`问题清单` 容忍括注后接冒号）；④ rc 契约 0=放行/1=拒锁/2=输入异常 fail-open+WARN（progress.md 缺失/不可读=rc2、存在但空=无留痕 rc1；**attest enforce 档下 checker rc2 同拒锁——审计证据缺失不得借 IO 异常旁路写锁，CR W-1；warn 档维持 fail-open**）；⑤ enforce 阶梯 env-only `TASK_PLANNER_AUDIT_GATE_ENFORCE`（enforce/warn/off，**默认 warn 首版起步**——存量不重锁；零新增 config 键）；⑥ `skip_audit`/`AUDIT_GATE_ENFORCE`/`sha256(progress.md)` 三项必入 attest `_attest_cksum` 缓存键。⑦ 无进展止损（2026-11-21 task-audit-rework-cap-20261121，授权范围=根治 R1→R9 反复打回）：`planctl.py check audit` 在末段判定前取最近 3 个连续 REJECTED 轮比较 `issues[]` 开放 C/I key 集，完全相同 → stdout `NO_PROGRESS_STREAK_3 ESCALATE_USER_DECISION_REQUIRED <details: 各轮 key 集合>` rc 1，`status.no_progress_streak` 供观测；`check-plan-audit-gate.sh` JSON shim 全文透传该 reason，MD fallback 从 `[plan-audit-RN]` 段问题清单行保守解析显式 `C-\d+`/`I-\d+`（剥「残留/已修/修复中」尾缀），解析不到任何 key 仅 `WARN NO_ISSUE_KEYS legacy` 不硬升级；末轮 APPROVED 无条件 PASS（收敛不误伤）；rc 0/1/2 与 `[audit-gate]` 前缀外契约不变。本条仅登记上述已授权机器面，不扩其他机器面（109.7 继续适用）。[2026-11-24 task-perf-default-mini] 脚本刹车：累计 2 轮 REJECTED 且无 APPROVED → planctl 写入时打印 [audit-cap]，PreToolUse 对 Agent 派发 exit 2 拦截（decision-arbiter 例外），直到登记 [audit-converge] 收口行；「轮次不设上限」仅指有实质进展的迭代（每轮 issues 在收敛），无进展轮数由本刹车约束。

Why：主上下文分析偏差可直达用户（RCA：计划产出→D1 之间无独立复核环节；本机制首个实跑判例=task-planaudit-20261116 计划自身 R1 REJECTED 18 发现→迭代 R3 APPROVED，端到端实证缺口真实、机制有效）；独立上下文审计=消除生产者自证偏差的最小机制；分档豁免防仪式膨胀（比例原则）。

## 卫星路由索引（12 卫星 — 非核心域规则全文按需 Read；路径相对仓根）

- **task-dispatch**（域=子代理派发与拆分调度）：规则全文见 `../../task-dispatch/references/critical-rules-dispatch.md`（Rule 12,13,14,21,22,23,25,46,52,59,68,96,103,104）；调用条件=涉及子代理拆分/派发/并行调度/粒度校验/执行体选型/冲突隔离/使用点标注时。
- **task-discipline**（域=执行纪律与工作产物维护）：规则全文见 `../../task-discipline/references/critical-rules-discipline.md`（Rule 4,6,7,8,9,10,18,27,28,29,31,32,33,35,36,41,42,43,44,45,48,53,54,55,56,57,60,65,67,69,70,71,72,73,74,76,85,86,87,88,89,90,92,93,94,95,97,98,99,100,101,102,105,106,107,114）；调用条件=执行期纪律/错误闭环/证据面/调研/模板/反思/可靠性/能力沉淀/卫生/交互/超时/注释/来源锚/变更吸收/工作产物/惰性上抛/不可用判词证据面/否定矛盾触发上下文记录整理/跨项目跨目录操作授权/临时目录统一与工作树内放/git 使用加强/预算声明与执行动作自动批准（28.6）/长耗时任务停等止损（28.7）/对齐类任务的规范外新增资产保留与差异三分型（114）相关时，新请求计划同步反思/取消撤销文档同步/打断接续顺序执行相关时。
- **media-planner**（域=媒体制作任务派发）：规则全文见 `../../media-planner/references/critical-rules-media.md`（Rule 47,49,50）；调用条件=视频生成/图片生成/剧集创作类任务的媒体轴拆分与执行体路由/生成产物物理常识缺陷强制抽检（47.6）时。
- **plan-research-router**（域=调研分析与证据纪律）：规则全文见 `../../plan-research-router/references/critical-rules-research.md`（Rule 58,63,75）；调用条件=调研/分析/评估/归因类任务的证据面覆盖与反推诿时、用户明示参考网络诉求触发（75.9）/调研通道降级链推进（75.10）/无证据禁脑补核验（75.11）时。
- **plan-template-kit**（域=模板生命周期与难度分级）：规则全文见 `../../plan-template-kit/references/critical-rules-template.md`（Rule 16,34,37,38）；调用条件=模板选取/沉淀入库/难度分级/轻量档判定时。
- **plan-template-advisor**（域=项目模板适配与沉淀生产）：规则全文见 `../../plan-template-advisor/SKILL.md`（规则随 SKILL 内联）；调用条件=项目模板适配分析/沉淀评估/缺口映射（Rule 34.8/34.9 消费面）时。
- **plan-collab-router**（域=技能协同与工具面选择）：规则全文见 `../../plan-collab-router/references/critical-rules-collab.md`（Rule 39,40,91）；调用条件=动态工作流编排/harness 工具面主动选择时。
- **plan-cost-guard**（域=成本控制）：规则全文见 `../../plan-cost-guard/references/critical-rules-cost.md`（Rule 17）；调用条件=opus 调用频次/嵌套成本/成本门控相关时。
- **plan-resume**（域=计划续推）：规则全文见 `../../plan-resume/references/critical-rules-resume.md`（Rule 24）；调用条件=交付终态/会话恢复触发点的计划扫描与自主续推时。
- **progress-tracker**（域=共享内容认领）：规则全文见 `../../progress-tracker/references/critical-rules-progress.md`（Rule 30）；调用条件=跨任务共享内容认领追踪/进度复用时。
- **task-drift-guard**（域=漂移检测与偏移留痕）：规则全文见 `../../task-drift-guard/references/critical-rules-drift.md`（Rule 11,15,61,64）；调用条件=漂移检测/偏移检查子代理化/周期回顾节奏触发时。
- **verification-gate**（域=任务验证全链路）：规则全文见 `../../verification-gate/references/critical-rules-verification.md`（Rule 84）；调用条件=VC 可执行化设计/执行期 V-N 校验/终验 VC 复验/子代理验证/统一验证入口触发时（2026-10-14 task-v173 建制，VC 规则由主技能 goal-gate.md + 子代理验证由 completion-gate.md 迁入）。

### Rule 111 进度产出基线防倒退（Progress-Output Baseline，P0，2026-11-20 task-antiregress-tplgov-20261120；治理目标：禁止拆东墙补西墙式进度倒退）
> 适用：存在项目级进度/产出基线候选的计划（模板/规则/脚本/守卫/流程/部署位等可枚举关键产出与能力面）。机制=L0-T 文本锚+复用现有 attest/check 门，零新脚本零新 config 键。Why：在无基线对照时，「改 A 坏 B」「用新实现替代旧实现时顺手移除」「为让 A 过验收而削弱 B」等拆东墙补西墙不可检；判例=本仓部署/级联面多次"修一处破一处"漂移。

111.1 **计划期登记义务（P0）**：存在项目级进度/产出基线候选时，计划期必须在 `task_plan.md`「📦 进度产出基线（Rule 111 进度产出防倒退）」区块逐条登记：`基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态`；来源=对项目关键产出/能力面盘点（如模板数与结构、规则编号面、selftest 基线、部署位状态、核心流程可用性）。确认无候选须显式填写 `none-justified`（附一句理由），禁静默遗漏（登记遗漏=未受管）。

111.2 **attest 锁**：该区块随计划纳入 Rule 20.1 SHA-256 attestation 锁定面（同 51.15 口径，零新脚本）；执行期修改/放宽/删除任一已登记基线项或禁倒退清单=等同改判据，唯一合法路径=STOP→用户显式授权→Decisions Made 登记→更新基线→重跑 attest 重锁；未走此流程的降级视同计划篡改处置。

111.3 **拆东墙补西墙机器化判定（净效果门，P0）**：执行期对既有产出的任何删除/降级/替换（含"用新实现替代旧实现""重构时顺手移除""为让 A 过验收而削弱 B"），落地前须登记**消费方影响评估**（谁在消费该产出、替代面是否等价或更优）且**净效果≥0**；净效果<0 或影响未登记=禁止落地，违规=`[PROGRESS-REGRESSION]`（P0，PLAN TAMPERED 同族），唯一合法路径=STOP→用户显式授权→Decisions Made 登记→更新基线→重跑 attest 重锁。

111.4 **交付/合并前终检**：交付/合并前必须对照 `task_plan.md`「🛡 防倒退终检（交付/合并前强制）」区块逐项判定（既有能力未削弱/模板解析兼容/净效果≥0 逐项对照/selftest 同集零增量/部署位无漂移），净效果判据以本条 111.3 为准；任一项 FAIL=BLOCK，禁带病交付/合并。

111.5 **分工互锁（显式，三门互补）**：Rule 74.7=一切修改的通用前置合规门（依据面，合规四元组+无依据放宽禁止）；Rule 51.15=已登记规范阈值冻结（参数/阈值面）；**本条（Rule 111）=项目进度产出面（能力/进度/产出清单不许净倒退）**。执行顺序=先过 74.7，再判是否叠加 51.15 与/或本条；三门互补，禁以「未登记」为由绕过 74.7，禁以「非阈值参数」为由绕过本条。

111.6 **四环绑定**：派发必带（dispatch Rule 22.4f，携带基线清单与禁倒退清单+判定式）、返工/续写/合并回归（discipline Rule 106.8 全量逐条对照）、终检（🛡 区块+Rule 84 终验面）、verification 收尾对照；缺一即视为进度产出未受管。

### Rule 112 检索排除清单纪律（Retrieval-Exclude List，P0，2026-11-23 task-retrieval-exclude-20261123；目标：检索前先读项目根排除清单并按条件排除，根治无用临时/资料文件淹没会话致执行拖慢）
> 适用：一切检索动作（Explore/Grep/Glob/ls 目录扫描/Read 目录列举/素材选型/数据回找）。机制=L0-T 文本锚（对齐 100.5/111），判定面=LLM 行为+本条款文本锚，零新脚本零新 config 键零 hook。Why：用户 2026-11-23 反馈「检索没做排除、临时文件过多、改几个提示词执行十几小时」——根因=检索把 tmp/.history/落选稿等无意义文件读进会话；既有 Rule 100.6 仅对 trash/ 硬编码排除，缺通用可维护载体。本条为 100.6③「检索排除 trash/」的通用化文档载体，100.6 原文不动（Rule 36.5 纯增量）。

112.1 **清单载体（定义）**：每个项目根维护一份 `RETRIEVAL_EXCLUDE.md`（约定文件名，便于统一检索）；表格列 = `路径/模式 | 说明 | ✅ 可排除场景 | ❌ 必须纳入场景 | 依据`；每条排除项必须同时写明两种场景 + 依据，禁只写「排除 X」不带条件（无条件的排除=潜在误删关键信息）。项目可按实况增删条目——本条定义机制与格式，不固化具体清单内容（内容归项目维护）。

112.2 **检索前读清单（P0 触发）**：任一检索动作（112 适用范围内）之前，先确认本会话已读取当前项目根的 `RETRIEVAL_EXCLUDE.md`（每会话首次检索读一次即可，后续复用该次读取结果）；清单不存在 = 无额外排除，按常规检索处理，无需新建。禁在同会话内反复重读同一清单（避免本条自身成为冗余来源，对齐 62.4b 公共上下文一次读取）。

112.3 **条件排除判定（P0）**：对清单每条逐条比对当前检索目的——命中「可排除场景」→ 将该路径加入排除参数（grep `--exclude-dir` / Glob ignore / Explore prompt 注明排除 / ls 过滤）；命中「必须纳入场景」→ 不排除、正常读取（例外优先）；两者都不命中 → **默认不排除**（保守原则：宁可多读不可漏关键）。多条目叠加取并集，但「必须纳入」的例外单条覆盖并集（例外优先于排除）。

112.4 **子代理传播**：派发 Explore/general-researcher 等检索型子代理时，prompt 须携带清单的当前排除路径列表与其排除约束（对齐 dispatch Rule 22.4f 派发携带契约），使子代理在隔离上下文中同等执行排除，不因上下文隔离而丢失排除面。

112.5 **与既有规则关系（分工互斥）**：本条是 Rule 100.6③「检索排除 trash/」的通用化文档载体（trash/ 为清单首个条目，100.6 原文不改）；Rule 105.1「枚举面排除 trash/」与本条并列（105 管可枚举小集合的枚举方式，本条管跨检索动作的排除清单）；Rule 62.4b「公共上下文一次读取+引用传递」被本条 112.2 复用（清单一次读取复用，禁反复重读）。四者互补不重叠。

112.6 **机制（L0-T 文本优先）**：判定面=LLM 行为（检索前读清单 + 条件比对 + 排除参数注入 + 子代理传播）+ 本条款文本锚；机器面=零新增（无新脚本/无新 config 键/无 hook），selftest 机器化属 opt-in（Rule 38.7 L0-T 档），仅当用户显式要求才建。「确保后期执行」的既有承载 = 本条款文本锚 + 清单文档载体，不构成建机器门的授权（宪法 §二文本优先铁律）。

### Rule 113 输出示例契约（Output Example Contract，P0，2026-11-25 task-output-example-contract-20261125；目标：根治「计划表面专业但执行产出完全相背」——格式已声明却无示例，执行体只能脑补）
> 适用：一切由 task-planner 产出的计划任务（含 standard / mini / L0-lite 全档，含主模板与 31 个 variant）。机制=规则文本 + 模板必选区块 + `plan-state.json.output_examples` 结构化承载 + `planctl render` 派生视图 + 既有守卫。Why：用户 2026-11-25 原话「表面看着很繁荣、很专业，但实际上是一塌糊涂……说输出 JSON 格式，JSON 的格式实例完全不提供……没有一个可以让用户直接看到的结果、示例」；根因=既有 VC 契约只覆盖「可验证」（criterion/command/evidence），不覆盖「可模仿」（预期产出形态），格式声明与示例缺失不违规。

113.1 **强制示例义务（P0）**：计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown / CSV / 表格 / API payload / 文件树 / 配置片段 / 代码签名等），必须在同一计划的 `output_examples` 段登记至少 1 条完整示例；禁止只写「输出为 JSON 格式」「按 Markdown 输出」等无样例声明。判定式：计划含格式声明词但无对应 `output_examples` 条目 = FAIL。

113.2 **示例双件套（完整示例 + 可复用模板）**：每条 `output_examples` 必须同时给出 `example`（完整、可直接查看的真实形态，fenced code block 或 Markdown 表格，禁「略/同上/TBD/示例略」）与 `template`（同结构占位符版，供执行期直接复制填写）；二者字段结构必须一致。mini / L0-lite 档不豁免，但允许极简版（1 示例 + 1 模板，各 ≥1 行）。

113.3 **结构化承载与派生（P0）**：示例一律经 `planctl add --section output_examples --json '...'` 写入 `plan-state.json`，由 `planctl render` 派生到 `task_plan.md`「## 🧩 输出示例与格式契约（Rule 113）」区块；禁止只写 MD（下次 render 全量覆盖）。字段：`id | deliverable | format | example | template | vc_refs | tags`。

113.4 **VC 对齐**：每条示例的 `vc_refs` 至少引用 1 个已存在的 VC id；VC 的 `criterion`/`command` 判据须能在 `example` 中找到对应形态（命令输出类示例须含真实可比对的输出片段）。引用不存在的 VC = FAIL。

113.5 **传播面全覆盖（模板族）**：`templates/task_plan.md` 主模板 + `templates/variant/*.md` 全部 31 个变体 + `templates/verification.md` + `templates/subagent_dispatch.md` 必须包含本区块的填写指引；新增 variant 时同步补区块（Rule 34.2 四点同步扩展）。原则注册表 `principle-template-registry.md` 纳入 enforce token `🧩 输出示例与格式契约`，由既有 `check-template-principles.sh` 守护，防「主模板改了变体漏了」。

113.6 **派发与验收消费**：S-unit 有格式要求时，dispatch 契约须携带示例路径或内联示例摘要（≤10 行）；执行体返回产物须与 `example` 形态一致方可判 VC pass。验收对照中「示例与实际产出不一致」视同 VC 未通过。

113.7 **与既有规则分工**：Rule 21.6.4 No-Placeholder 管「禁 TBD 占位」，本条管「格式声明必须有可模仿的完整样例」（占位模板合法但须配完整示例）；Rule 51 管 R→VC 覆盖，本条管 VC 判据的产出形态可执行化；Rule 111 管产出不倒退，本条管产出可预期。四者互补，禁以「已有 VC/已无占位符」为由绕过本条。

113.8 **机制（文本优先 + 必要承载）**：本条以规则文本 + 模板区块 + JSON/schema 承载位 + render 派生为落地载体；机器面=复用既有 `planctl validate`（schema `additionalProperties:false` + 条目必填校验）与既有 `check-template-principles` 守卫，零新增机器门脚本、零新 config 键、零新 hook（对齐宪法 §二文本优先铁律，新增 selftest/机器门属 opt-in 须用户显式授权）。

113.9 **脚本化产出（2026-11-25 用户追加显式授权）**：`output_examples` 条目 JSON 一律经 `scripts/render-output-example.py` 从 `templates/output-example.template.json`（`{{KEY}}` 占位符）以 CLI 参数生成，禁手写 JSON（防转义/结构错误）。可照抄：`python3 <skill>/scripts/render-output-example.py --set id=OE-1 --set deliverable=article.json --set format=JSON --example-file <完整示例文件> --template-file <占位符模板文件> --vc-ref VC-1 --out <oe-1.json> [--plan-dir <计划目录>] [--dry-run]`。生成器强制：必填字段/未知字段/`vc_refs` 非空/Rule 113.2 禁占位文本/占位符 fail-closed/VC 参照存在（有 `--plan-dir` 时）；产物可被 `planctl add --section output_examples --json` 消费并由 `planctl render` 派生到计划。本条是用户明确要求的脚本化增量，不推翻 113.8 口径——后者仅约束未授权场景的基建扩张。

113.10 **展示义务与项目级强制（2026-11-25 晚用户裁决；先实物后条款）**：本条把「必须展示示例」从「计划内有条目」升级为**项目级强制、所有计划的必选项**。①**顺序铁律**：计划创建/审核第一动作=向用户展示至少一个完整、可直接查看的**产出示例实物**（真实文件路径或 fenced 代码块/表格 + 同结构占位模板 + 审查命令与预期输出），再写条款/方案；禁止脑补、禁止只写「见 output_examples」或仅放标题 token。②**实物形态**：交付物为模板/配置/结构化数据时，`example` 必须是可读的 pretty-print 源 + MD 教学视图 + 逐字段对照 + 审查命令真实输出；权威示例=`examples/json-template-upgrade/review.md`（C1–C8，其中 C6 手改 MD 勾选必须 FAIL）。③**FAIL 判定**：`output_examples` 缺失/空、示例为空或含「略/TBD/...」占位、只有标题 token 无真实内容、未向用户展示实物——任一命中即不合格。④**机器门落点（复用既有、零新脚本）**：新计划在 `attest-plan.sh` 锁定时经 `[example-gate]` 校验（缺/空/占位拒锁）；模板侧由 `check-template-principles.sh` 校验示例段**内容**（极简档允许行内 code 真实实例，不误伤 mini/L0-lite）。⑤**存量兼容**：`planctl.py validate_state` 被 `commit_state` 在每次写入时调用，仓库 22/22 存量 plan-state 无本字段，故**不在此处加无条件 FAIL**（会瘫痪存量读写）；强制仅在「新计划锁定」时点生效，既有计划零改动。⑥与 113.8 关系：本次为用户显式要求的强制升级，复用既有门与既有 selftest，不新增脚本/hook/config 键。

