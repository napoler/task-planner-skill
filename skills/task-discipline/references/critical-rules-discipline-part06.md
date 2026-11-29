# task-discipline 规则 分卷 06（索引见 references/critical-rules-discipline.md）

> 触发：查阅本卷规则原文时；关键词：critical-rules-discipline 规则全文

### 57 迭代测试轮次落盘纪律（P0 — task-v141，目标：每轮测试/迭代结果必须即时落盘到 progress.md，根除「多轮迭代未落盘→上下文分散→错误累积」缺陷；判定面=LLM 行为+selftest 静态守护、零新 config 键；衔接 Rule 19/33/43.5/51.8/54.5，既有 Rules 原文零改动）

本条源于用户 2026-10-06 反馈：执行过程中（尤其是迭代测试/迭代更新）没有落盘数据，导致多轮测试后错误累积——每轮结果只留会话记忆，下一轮基于被污染的上下文继续，偏差越滚越大。落盘是 Rule 19「Context Window=RAM（易失）、Filesystem=Disk（持久）」在迭代场景的强制落地。

57.1 **每轮结果必落盘（per-round persistence）**：每一次测试/迭代轮次（含回归测试、迭代更新、复测、重跑）结束后，必须**当次**把本轮结果写入 progress.md 对应 Phase 段，禁止攒批、禁止留待 Phase 末、禁止只留会话记忆；未落盘即进入下一轮 = 违规（Rule 19 落盘义务在迭代场景的具体化）。与 Rule 33「解决→反思→验证」微循环并行不替代：33 管问题解决后的反思/验证两行，57 管每轮测试结果的落盘行。

57.2 **落盘四要素（round record schema）**：每轮落盘行必须齐备四要素——① 轮次编号（Round N，Phase 内自增）；② 测试命令（可复现完整命令，Rule 48 可定位性）；③ 测试结果（PASS/FAIL 显式标注）；④ 关键输出摘要（FAIL 必含错误原文/堆栈关键行，PASS 含断言计数或产物路径）。四要素缺一视为未落盘。

57.3 **即时落盘防上下文分散（timely persistence）**：迭代更新（代码/配置/提示词/参数修改后重跑）时数据必须及时落盘，防止多轮迭代间上下文分散导致错误累积——每轮结束立即落盘再进入下一轮，使下一轮基于文件事实（而非会话记忆）判断；Rule 19.7 [plan-compass] 陈旧提醒链路对迭代场景同样适用（迭代密集期须逐轮触发落盘）。落盘数据是 Rule 54.5 决策依据可审计的前置条件——决策/汇报引用迭代数据必须走 progress.md 落盘锚，禁引用仅存于会话记忆的轮次数据。

57.4 **机制（零新 config 键 — 与 43.4/54.6/55.6/56.5 同范式）**：判定面=LLM 行为（每轮结束自我审查是否已落盘，非机器触发，无需开关键）；机器面=`../../task-planner/scripts/selftest-iteration-persistence.sh` 静态守护（57.1-57.4 子条文本锚 + progress.md 落盘四要素/轮次编号锚 + 零新键声明；只断言新增锚、不触碰既有脚本断言，防锚级联）；消费侧=SKILL.md 执行循环「迭代落盘检查点（Rule 57）」+ 合规清单 C40。与 Rule 43.5（生成参数修改必须实测）衔接：43.5 要求实测，57 要求实测/迭代结果落盘；与 Rule 51.8（未测试就声称完成禁令）衔接：57 为每轮实测提供证据链。

<!-- Rule 58 (task-v143 2026-10-07): 纯增量新增；判例=用户 2026-10-07 调研任务反馈（无对标归因下结论+未解决即停，plans/task-v143/task_plan.md R1-R5） -->

<!-- [2026-10-07 task-v143 合并编号仲裁] 本条款原编号 58（task-v142 a7c01a8 落地），但 Rule 58 已由 task-v143 于 2026-10-07 经 rule-reserve.sh 合法预留（账本登记在先）且 v142 未走预留制（其 Rule 57 撞 task-v141 为同模式二犯）；59 号已被 task-v144 预留。依 Rule 20.6 预留制语义，task-v143 保留 58，本条款重编号 58→60，子条与自引用同步改号，条款内容零改动。 -->
<!-- Rule 60 (task-v142 2026-10-07): 纯增量新增；判例=web_search 额度耗尽后 agent 直接停止，拥有 agent-browser/Browser Use/WebFetch 等现成替代工具却不用 -->

### 60 主动解决问题（泛化行为原则，P0 — task-v142，目标：遇到任何障碍时禁止直接停止，必须主动枚举替代方案并按质量损失排序执行；判定面=LLM 行为，零新 config 键；衔接 Rule 7/22.3/22.3.0b，既有 Rules 原文零改动）

本条源于用户 2026-10-07 反馈：agent 在 web_search 额度耗尽后直接停止工作，即使拥有 agent-browser、Browser Use、WebFetch 等现成替代工具且不会降低质量，也不主动寻找替代方案——这是"恶意偷懒"而非"无法解决"。

60.1 **禁止直接停止（no-stop-first）**：遇到任何障碍（工具失败、方法不可行、资源不足、能力受限等）时，禁止直接报告"无法完成"或放弃任务。停止是最后手段，不是第一反应。

60.2 **主动枚举替代方案（enumerate alternatives）**：遇到障碍后，必须列出所有可行的替代路径。枚举范围包括但不限于：
- 同功能不同工具（如 web_search 失败 → WebFetch / agent-browser / Browser Use）
- 同目标不同方法（如 API 不可用 → 直接文件操作 / CLI 工具）
- 同任务不同资源（如额度耗尽 → 其他免费额度 / 缓存数据）
- 同问题不同角度（如整体不可行 → 拆分为多个子问题逐个击破）

60.3 **按质量损失排序选择（quality-loss prioritization）**：枚举替代方案后，按质量损失从小到大排序执行：
- **优先**：不降低质量的替代方案（如 web_search 失败 → WebFetch / agent-browser，功能等价）
- **其次**：中等质量降级（如大模型 → 中等模型，能力下降但任务仍可完成）
- **尽量避免**：大质量降级（如中等模型 → 小模型，可能无法完成任务）
- **禁止**：无质量损失方案存在时选择有质量降级的方案

60.4 **穷尽后才允许停止（exhaustion before stop）**：只有尝试所有替代方案后仍无法解决，才允许停止并报告。停止时必须附 60.5 最小报告集。

60.5 **停止上报最小集（stop report minimum）**：因穷尽替代方案而停止时，上报必须含 5 字段——① 遇到的障碍（具体错误/限制）② 已尝试的替代方案清单（含结果）③ 剩余未尝试方案或不适用原因 ④ 建议下一步（所需资源/权限/决策）⑤ 证据 file:line 或命令输出；缺任一字段 = 摆烂上报（违反 Rule 6）。

60.6 **适用范围（universal scope）**：本规则适用于所有障碍场景，包括但不限于：
- 工具失败（web_search、WebFetch、API、CLI 工具等）
- 方法不可行（当前方法无法解决问题）
- 资源不足（额度用完、配额限制、权限不足等）
- 能力受限（模型能力不足、上下文不足、时间不足等）

60.7 **与现有规则的关系（complementary）**：
- 本规则是**元规则**（meta-rule），适用于所有场景
- Rule 22.3 系列规则是**具体规则**，处理特定场景（provider 失败、协同技能接管等）
- Rule 7（永不重复失败）管"不重复同法"，本规则管"主动找替代"
- 本规则与 22.3 系列规则**互补**，不冲突

60.8 **机制（零新 config 键）**：判定面=LLM 行为（遇到障碍时自我审查是否已枚举替代方案）；机器面=无（本规则为纯行为约束，无脚本守护）；消费侧=SKILL.md 合规清单（后续补充 C 条目）。

<!-- [2026-10-08 task-v149 编号仲裁恢复] 本条款原编号 57（task-v142 1a92ef3 落地），Rule 57 已被 task-v141 迭代测试轮次落盘占用（撞号合并中本条款文本静默丢失，仅存脚本/config 键/selftest）；依 :676 先例重编号 57→65 恢复，子条与自引用同步改号，条款内容零改动。 -->

### 65 周期性回顾与前后对照（P0 — task-v142，目标：长任务执行中周期性回顾文件体系与结论一致性，发现前面步骤的错误结论并自动纠正，防止错误累积导致后续全部偏离；判定面=LLM 行为+selftest 静态守护；衔接 Rule 11/15/33，既有 Rules 原文零改动）

本条源于用户 2026-10-06 反馈：长任务执行几小时后容易跑偏——不知道前面做了什么、不知道后面做什么、不知道下一步该做什么。现有 Rule 11/15 是事件驱动（Phase/todo 完成才触发），缺少周期性强制回顾；且缺少前后结论一致性检查（第 5 步发现第 2 步结论错误时无法反向纠正）。本条补齐周期性回顾 + 前后对照 + 反向纠正机制。

**核心原则**：将线性执行转变为迭代执行——每 N 次工具调用强制回顾，前后对照发现矛盾，自动纠正错误步骤并报告用户。

65.1 **触发时机**：每 N 次工具调用（默认 8，`../../task-planner/config.json#periodic_review_interval_calls`）触发一次回顾。与 Rule 15（每 2-3 个 todo）互补——Rule 15 是 todo 级漂移检测，Rule 65 是步骤级前后对照。

65.2 **执行步骤**：
1. 重读 `task_plan.md` 的 Goal/VC/Scope Guard
2. 重读 `findings.md` 的结论条目（带编号）
3. 重读 `progress.md` 的最近 Action 结论
4. 前后对照：检查当前结论与前面结论是否矛盾
5. 发现矛盾 → 自动纠正 + 报告用户；命中 Rule 98 触发判据（98.1 用户显式 ∨ 98.2 自主矛盾）→ 调用 `Skill("context-corrector")` 整理记录面（本步=其最小纠正动作，完整六步 SOP 见 98.3）

65.3 **前后对照检查维度**：
- **结论一致性**：当前结论是否与前面结论矛盾（如第 2 步说 A，第 5 步说非 A）
- **假设一致性**：当前假设是否与前面假设矛盾（未声明的假设变化）

65.4 **自动纠正机制**：
1. 在 `progress.md` 标记 `[corrected]` 条目（原结论 + 新结论 + 原因）
2. 自动回到错误步骤，重新执行
3. 报告用户（纠正了什么 + 为什么）

65.5 **机器守护**：`../../task-planner/scripts/periodic-review.sh` 检测结论一致性，输出结构化报告（JSON）；`../../task-planner/scripts/selftest-periodic-review.sh` 静态守护 65.1-65.5 子条文本锚 + 脚本存在性 + config 开关键 + 注册表注册。

65.6 **开关键**：`../../task-planner/config.json#periodic_review_enforce`（默认 warn；enforce=发现矛盾立即阻断；warn=注入警告并计数；off=关闭）；`../../task-planner/config.json#periodic_review_interval_calls`（默认 8，最小 1）。

65.7 **与现有 Rule 的关系**：Rule 11（Phase 级漂移检测）= 粗粒度兜底；Rule 15（todo 级高频漂移纠正）= 细粒度主控；Rule 65（步骤级前后对照）= 周期性回顾 + 反向纠正。三者并存，形成完整的漂移检测体系。

65.8 **反模式**：❌ 只在 Phase 完成时才回顾（问题累积数小时才暴露）；❌ 发现矛盾不纠正（错误结论继续影响后续）；❌ 自动纠正不报告用户（用户不知道发生了什么）；❌ 回顾时不重读关键文件（凭记忆回顾 = 不可靠）。

### 67 上下文压力主动评估与会话交接纪律（P0, 2026-10-09 task-v152，目标：执行期上下文过长/混乱从「被动等事件触发」升级为「主动三档评估→三态裁决→即压缩或交接」，根除长任务上下文膨胀与混乱累积；判定面=LLM 行为留痕+posttooluse 节奏提醒+selftest 静态守护、零新 config 键；衔接 Rule 19/22/24/29/61/62/64.3/65/66，既有条款原文零改动）

本条源于用户 2026-10-09 反馈原话（逐字抄录于 plans/task-v152-proactive-context/task_plan.md「🎯 用户需求原文」，51.1 口径）：R1「在遇到上下文过长，或者说出现就是出现混乱的时候，我希望可以进行主动地进行压缩，或者说是整理优化」；R2「如果实在是解决不了，也可以撰写交接文档，要求在新的会话中开启」；R3「核心就是主动评估、主动优化」。归因（实证，findings.md Research Findings A/B/C/G）：Rule 29.1 触发仅三档事件驱动（Phase complete/会话恢复/用户显式）且 check-context-hygiene.sh 4 项全为行数代理指标——「上下文过长/混乱/重复失败」无任何信号触发；Rule 29.5 自述 hook 未接读取、Rule 65 周期回顾亦未接 hook——主动性能靠纯 LLM 自律不可靠；全仓无会话级交接文档模板/机制（grep 会话交接/交接文档零命中）——「解决不了转新会话」无载体。本条补齐「主动评估→主动优化→交接兜底」链路。

67.1 **主动评估触发（三档，proactive triggers）**：① **节奏档**：`zcode-posttooluse.sh` 既有 drift-rhythm 节奏（64.3，每满 N=10 次工具调用）注入点同行追加评估提醒（67.5 承载，不新增计数器）；② **事件档**：同一子任务连续失败 ≥2 次（22.7 强制换档时点）、drift-checker 判 DRIFT、harness 上下文压缩（compaction）发生后的恢复点（19.3/62.1 四文件读序完成时）；③ **高危信号档**：periodic-review 判 CONTRADICTION（65.5 输出）、同一文件 ≥3 次往复修改、Todo 与计划状态失同步（S2 检出）。What=评估不依赖模型记忆，三档信号任一命中即当次评估；Why=Rule 29.1/65.1 事件驱动覆盖不到「长会话静默膨胀」，0% 执行率类缺陷（v148 判例）根因即触发靠自觉。

67.2 **三态裁决（assessment contract）**：按四信号自评——① 距上次回顾的工具调用轮数；② 计划三文件行数与陈旧度（复用 `check-context-hygiene.sh` exit 码语义：0=clean / 1=建议 / 2=严重）；③ 同一目标重复失败次数（progress Error Log 计数）；④ 结论矛盾计数（periodic-review.sh 输出）——裁决三态：**HEALTHY**=继续执行，零动作；**PRESSURE**=上下文膨胀但方向清晰（信号② 严重档或信号① 超窗）→ 触发 67.3；**CONFUSED**=方向丢失（信号③ ≥2 或信号④ 非零且连续 2 次评估未收敛）→ 触发 67.4。**裁决必须留痕**：progress.md 当次记一行 `[assess] <verdict> — <一句话依据>`，无痕迹=未评估（64.1 同族：无证据链=未执行）。What=判定有输入、有输出、有痕迹；Why=可复核防幻觉式 HEALTHY（64.4 反空转判定同款约束）。

67.3 **PRESSURE 主动压缩整理（compress-now，命中即执行）**：裁决 PRESSURE 后**不等 Phase complete**（29.1 事件驱动通道原文不变，本条为「主动」增量通道）当次执行——a) 跑 29.2 退场 SOP 三类动作（superseded 标记/≥5 条同主题折叠入 `## 压缩归档`/progress 已完成 Phase 段折叠）；b) 跑 29.3 压缩 SOP（findings >500 行强制压缩）；c) 增补蒸馏动作：本 Phase 高频结论按 62.3 蒸馏入 knowledge-brief §2/§4（已在 kb 的更新证据锚，不在 findings 重复展开）；d) 执行后 progress 记一行 `[compress] <动作> <三文件行数变化>`。原则沿用 29.2：被验证无关紧要的才退场，拿不准保留标「待复核」。What=主动、即时、可追溯的压缩；Why=R1「主动进行压缩/整理优化」的直接落地——既有 29.2 能力在，缺的只是「不等事件、命中就做」的触发语义。

67.4 **CONFUSED 会话交接兜底（session handoff，解决不了→新会话）**：触发条件（任一）——① 22.3 五档兜底（改派/拆细/升档/接管/AskUser）穷尽后同一问题仍失败 ≥2 轮；② 连续 2 次评估裁决 CONFUSED。动作：按 `../../task-planner/templates/session-handoff.md` 五段模板写 `<plan-dir>/session-handoff.md`（**目标锚 / 已完成与证据 / 当前断点 / 未决问题 / 新会话恢复指令**）→ Decisions Made 登记交接行 + progress 记 `[handoff] <文档路径>+<触发原因>` → 深水区执行动作停止（轻量簿记/只读验证可继续），向用户呈报文档路径与新会话启动指令。新会话恢复链（模板第 5 段固化）：`session-catchup.ts` 中断点检测 → 四文件读序（62.1：task_plan→progress→findings→knowledge-brief）→ `Skill("plan-resume")` 自主续推 Top 1（24.5）→ 从「当前断点」续做，**禁止重复已完成步骤**。What=结构化交接产物+可复制启动指令；Why=R2 落地载体；交接≠任务终止，是把易失上下文换新（RAM→Disk→新 RAM）。

67.5 **hook 节奏承载（rhythm nudge 接线）**：`../../task-planner/scripts/zcode-posttooluse.sh` 在 64.3 drift-rhythm 注入点（grep 锚=注入文案 `[drift-rhythm]`，实施日重验行号）经同一 additionalContext 通道追加单行：`[context-pressure] 主动评估（Rule 67.2）：四信号自评 → HEALTHY 继续 / PRESSURE 即压缩(67.3) / CONFUSED 写会话交接文档(67.4)`——前置判定 env `TASK_PLANNER_CONTEXT_PRESSURE != off` 才注入；**既有 drift-rhythm 三键计数（count/last_inject/due）与注入文案零改动**（64.3 性能约束同款：O(1) 三键读写，禁止全仓扫描）。注入=软提醒不拦截（PostToolUse 平台事实，64.3 同款），拦截力由 67.2 留痕与 Phase complete 门控承载。只改技能侧脚本，**不动 `~/.zcode/cli/config.json`**（hooks.events 挂载表零改动）。

67.6 **机制守护（mechanism guard）**：零新 config 键（64.6 同范式，键膨胀=配置面失控面）——开关与调参全走 env：`TASK_PLANNER_CONTEXT_PRESSURE`（on/off，默认 on）/ `TASK_PLANNER_CONTEXT_PRESSURE_N`（提醒间隔倍数，默认 1=随 64.3 每次同触发；≥2 隔次注入降频）。静态守卫 `../../task-planner/scripts/selftest-context-pressure.sh` 断言面：六子条文本锚（`^67\.[1-6] `=6）/ 三态 verdict 词（HEALTHY|PRESSURE|CONFUSED ≥3）/「主动评估」「主动优化」关键词 /「不等 Phase complete」语义锚 / 交接模板五段在位与恢复链锚 / hook env 锚与 drift-rhythm 零改动负锚 / SKILL「Critical Rules 1-76」三处（v150 期 1-65 → v151 期 1-66 → 本任务 1-67 → 并行合流 v153 期 1-68 → v154 期 1-69，锚演进并集终态；[2026-10-10 task-v162/v158 合并演进] 全集再演进 1-71→1-74，CP-07 锚族扩为 1-(69|71|74)；[2026-10-11 task-v166 级联演进] 全集 1-74→1-76，CP-07 锚族扩为 1-(69|71|7[4-9])）/ C49 在位 / registry 新行——并入 `selftest-registry.tsv`（4 列表头+N 行，SR-12 动态行数断言自动跟随）。SKILL.md 接线三处：Rule 67 摘要 bullet、「Critical Rules 1-74」计数三处级联、合规清单 C49（v151 占 C45=goal、v153 占 C46、v154 占 C47、v155 占 C48=用户呈报可审批性，五方合流后本任务行避让至 C49）。关系：Rule 29.1/29.2/29.3/29.5、Rule 65.1 触发时机与全部既有条款**原文零改动**——67 只追加「主动」通道与交接兜底，29 管「多→退场」SOP 本体，65 管结论一致性，66 管 goal 单元推进，61/64 管漂移，分工正交。

### 69 判断裁决子代理化与驳回打回纪律（P0 — task-v154，目标：主进程遇判断类问题（方案终裁/失败定级/验收争议/DRIFT 处置/CR 分歧）时以强模型独立裁决出口取代硬决，并以驳回打回闭环保证裁决被执行；判定面=LLM 行为+selftest 静态守护，零新 config 键；衔接 Rule 15/22.3/22.4/22.5/41/42/61，既有 Rules 原文零改动）

> 定位（Rule 69）：判断类问题的强模型独立裁决出口 + 驳回打回闭环——主进程「拿不准」时委派 decision-arbiter（GLM-5.4 强档 max）出唯一裁决，REJECT-REWORK 态按驳回单强制返工，禁止静默继续原方向。

- **69.1 触发场景与管辖二分**：六触发点矩阵（T1 计划期方案终裁=43.3 候选对比 ≥2 候选方案难决；T2 兜底链换道裁决=Rule 22.3 五档兜底（改派/拆细/降档/接管）选择拿不准；T3 子代理失败复核定级=failed/FAIL 是真缺陷还是误报、严重度与返工路径；T4 验收完成度争议=22.5 三证据与子代理自报 done 冲突时独立仲裁；T5 DRIFT 处置裁决=drift-checker 判 DRIFT 后「警觉继续 vs 立即返工」拿不准，不替代检测本体；T6 CR 分歧与终验边界=CHANGES_REQUESTED 意见接受度/PARTIAL-COMPLETE 边界拿不准）。豁免清单（防滥用）：trivial 机械判断（41.3 主进程直做）/偏移检测本体（61 载体 drift-checker）/代码审查本体（42 族）/G1-G4 直接升级场景（41.2）。管辖二分：判断类裁决出口唯一=decision-arbiter；偏移检测=drift-checker；产物挑刺=critic；自我纠偏=meta-corrector；规划升级=complex-planner。四类场景主进程拿不准时**应委派** arbiter 独立裁决，禁止硬决或直接 AskUser——AskUser 是 G 门槛与 arbiter 裁决之后的出口。
- **69.2 委派契约**：按 Rule 22.4 九字段模板派发，增补 arbiter 专用字段=争议点一句+双方声称摘要（≤5 行）+证据材料包（路径清单）+引用判据提示（VC 条目/规则锚/用户目标原话）；prompt ≤3000 字符（21.1b 沿用）；检查点=`<plan-dir>/subagent-state/{seq}-decision-arbiter.md`（22.8 命名沿用）；执行体=decision-arbiter 伴随 agent（GLM-5.4 强档 max，../../task-planner/companion/agents/decision-arbiter.md）；SKILL.md 路由表「判断/裁决」行同步（接线在 task-v154 S5 落地）。单次独立派发：每争议一次裁决，同题重裁须附新证据。
- **69.3 裁决消费协议（驳回打回闭环）**：四态=APPROVE/REJECT-REWORK/ESCALATE-USER/INSUFFICIENT-EVIDENCE（与 agent 文件字面一致）。**REJECT-REWORK 强制返工**：主进程收到该裁决必须在 progress.md 登记 `[arbiter-reject]` 行（含裁决指针+严重度）并按驳回单五要素执行返工，禁止静默继续原方向（违者按 Rule 26 降质处置）。ESCALATE-USER 消费=主进程转 AskUserQuestion/STOP（不自行代答）——goal 语境下 ESCALATE-USER 的消费=按 28.9②④ 登记待授权清单/判据上限并固定点应答，不 AskUser；INSUFFICIENT-EVIDENCE 消费=按补充取证清单补证后重新派发；APPROVE 附带放行条件时条件须逐条验证后才可继续。消费动作留痕：progress.md 每次裁决消费记一行（裁决态/驳回单指针/返工结果）。
- **69.4 驳回单五要素（REJECT-REWORK 态必附）**：①问题定位（file:line 级精确锚）/②违反判据（VC 条目编号或规则锚或用户目标原话引用）/③第一手证据（命令输出关键行或文件行摘录，禁转述）/④严重度（BLOCKER=阻断交付/MAJOR=须返工/MINOR=可登记后续）/⑤建议返工路径（可执行动作+验收判据）——五要素齐备主代理方可直接执行返工（可定位性对齐 Rule 48 精神）；缺任一要素=裁决无效，主进程按 INSUFFICIENT-EVIDENCE 处理并要求补全
- **69.5 强模型档与经济性边界**：执行体固定=decision-arbiter 伴随 agent（`../../task-planner/companion/agents/decision-arbiter.md`，model=`account:zai-individual-coding-plan/GLM-5.4`，thoughtLevel max——判断质量依赖推理深度；原值 GLM-5.3 + enabled（对齐 complex-planner 强档先例）在当前宿主派发必败（Reasoning level unsupported），2026-11-24 用户裁决改为现值，禁降档改判，frontmatter 为 truth source）；经济性边界=低频重推理定位——每争议单次独立派发、禁驻留循环裁决、同题重裁须附新证据；高频轻量判定（对齐性检查等）不适用本 Rule（走 Rule 61 drift-checker haiku 档），防止强模型预算被机械判定挤占（Rule 17 成本纪律衔接）
- **69.6 机制**：零新 config 键（沿用 25.4/43.4 零新键纪律）；机器面=../../task-planner/scripts/selftest-decision-arbiter.sh 静态守护（agent 文件锚/Rule 69 六子条锚/SKILL 路由表与触发点锚/覆盖矩阵行/registry 登记行/零新键负断言）+selftest-registry.tsv 登记；合规清单 C47（SKILL.md 合规检查清单同步增行；C46 由并行任务 task-v153 先行占用，本任务避让改号，cite=SKILL.md:224）；触发点标记消费面=SKILL.md 执行流程六处（T1-T6 对应位置「→ 委派 decision-arbiter 裁决（Rule 69）」式标记，S5 落地）

### 70 用户呈报可审批性纪律 — task-v155

> **呈报** = 工作流中一切请求用户审批/审查/确认/复核或向用户知情通报的输出点。本条全工作流适用；交付总结（最重呈报形态）契约仍以 Rule 48 + ../../task-planner/templates/delivery-summary.md 为权威源，本条不重复定义。

### 70.1 适用范围（呈报触点族）
以下场景一律属呈报触点，受 70.2 最小信息集约束：D1 计划批准展示 / D2-D6 选项呈报（28.3）/ B-C 类变更确认 / drift BLOCKED 与子代理失败升级呈报 / worktree 冲突与合并回 STOP / 批量熔断与跳过率呈报（Rule 18）/ 否定结论上报（35.4）/ 代码审查与对齐审查结果面向用户呈报 / 媒体送审清单 / 静默决策清单呈现 / 非选项类阻塞点展示（44.5）/ 周期回顾矛盾报告（65.4）/ 技能修改 diff 逐项确认（36.4）/ 交付总结（Rule 48）。

### 70.2 呈报最小信息集（四要素，缺一即违规）
1. **待审项清单**：编号 + 逐项一句话简介；禁止裸「请审批/请审查」——用户无从知道审什么（R1 缺陷本体）。
2. **可定位地址**：逐项给绝对路径 / 完整 URL / 可执行命令；禁止裸文件名、模糊指代（「相关文件」「见上文」）、未解析占位符（口径同 Rule 48.2）。
3. **看点**：逐项写明看什么/判什么（锚点、段落、判据）——读者未读上下文也能开审。
4. **动作**：逐项写明用户做什么（批准/驳回/修改/无需动作）+ 默认项排首位标「推荐」（联动 44.1；超时自动裁决按 44.3）。

### 70.3 强度分级
- **重呈报**（需用户拍板：D1/D2-D6/合并回确认/送审/熔断处置/危险操作确认）：四要素全量；危险操作（D6 级）另附影响面与回滚方式。
- **轻呈报**（知情类：drift 警告/阻塞点展示/静默清单/进度通报）：≥要素②③（地址+看点）；无动作须写「无需动作，观察判据 X」。

### 70.4 单一权威源
呈报契约唯一权威源=本条；各触点条款只引用不复制全文（禁自造弱化版规格）；交付总结口径以 Rule 48 为准，冲突时交付总结以 Rule 48 裁决。

### 70.5 与既有规则关系
41.5 打包呈报补四要素；44.1 默认项=要素④消费口径；48.2 可定位性=要素②同口径延伸到全部触点；36.4 展示 diff 满足要素①形态（逐项清单+路径）；28.3 选项呈现=重呈报形态。

### 70.6 机制
零新 config 键。机器面 = ../../task-planner/scripts/selftest-report-reviewability.sh（RRV 断言：条款锚+触点锚静态守护）+ check-complete.sh report-lint（fail-open warn，不改 exit 语义）。呈报违规按 Rule 26 降质处置：回炉补齐四要素后方可呈报。

——用户面列表格式与审查清单表格化见 Rule 76

