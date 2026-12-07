# task-dispatch 规则 分卷 05（索引见 references/critical-rules-dispatch.md）

> 触发：查阅本卷规则原文时；关键词：critical-rules-dispatch 规则全文

### 103 双轮质检与同步完整性审查（P0 — task-dualqc-20261104，目标：子代理产出零带病交付+多文件修改零遗漏；判定面=派发型 S-unit 产出轮；衔接 84.4/84.7/96.2/22.3/74.3，原文零改动）

**建制（为什么有这条）**：用户诉求要「两道检核」——第一道压执行体自审、第二道压全新子代理独立复检且升格模型档位并用简洁直接的复检提示词；同时每轮修改后做同步完整性审查防多文件遗漏。现有 verification-gate 有独立复检先例（84.7.2）但未定量升档、无自审契约模板化、无同步完整性清单强制落地。本条将双轮质检与同步完整性审查统一到 task-dispatch 卫星，复用 96.2 档位梯子与 22.3 降档链，不改写既有完成门。

103.1 **定义与适用面**：双轮质检=派发型 S-unit 产出的两道检核——第一轮=执行体自审（返回前），第二轮=主代理派全新子代理独立复检（收到返回并 Read 产出后）。适用面=派发型 S-unit 实质产出（新增/修改仓库受管文件、内容产出）；豁免面=103.7。

103.2 **第一轮自审契约（执行体义务）**：完成 S-unit 后、返回前，按任务书 §3 验收标准逐项自核执行度（产出存在性/完整性/正确性抽样）；自审结论写 checkpoint 自审段（逐条验收项→自核结果+证据锚 file:line+遗留缺口）；返回消息 22.4b 八字段+第 9 条件字段 spec_receipt（计划存在 SPEC-* 基线行时必填=逐条核验表；无基线填 none；字段后禁附加内容口径不变）契约零改动（结论经 checkpoint 承载，字段内引锚）。自审=执行度申报，非完成声称替代（Rule 51/84.4 仍管完成面）。

103.3 **第二轮独立复检契约（主代理义务）**：Read 产出（84.4 硬门不变）→派**全新子代理**复检（与执行体零共享上下文，防上下文污染偏移）；复检体选型走 Rule 52 specialist-first（代码→general-reviewer/Code Reviewer 系；全类型→general-reviewer；对抗挑刺→critic）；复检只读：禁改产出/禁重做/禁扩范围；多文件变更集（≥2 受管文件）复检任务书必附同步核对清单（103.6）。复检任务书必须附执行体 checkpoint 自审段（103.2）作为比对输入——复检逐条核对「自审申报 vs 实际产出」，申报与产物不一致按 FAIL 处置（防自审形式化填表）。

**103.3a 全文回读与整体分析义务（审核阶段，P0，2026-11-14 task-audit-fullreread-20261114）**：复检体收到任务书后必须完整回读被修改文件的全文（分页读完，非 diff/非片段）再下判定，并做整体分析四维——①结构完整性（标题/段落层级未因修改受损）②修改落点正确性（变更落在预期锚点、未误伤邻接段）③交叉引用一致性（与文件内外互引/编号/纪元锚协调）④语义连贯（修改段与上下文整体语义一致）；复检回执必须附全文回读证据（读取范围/行数），缺证据=复检无效，重派复检体。本条为 103.3 第二轮独立复检契约的执行面细化，触发面=每轮独立复检；与 106.1 写后回读门分工：106.1 管过程期修改点即时回读（主进程），本条管审核阶段语义整体面（独立子代理）——互补不互代。

**103.3b 规范基线逐条回归门（Spec-Baseline，Rule 51.15 复检面承载，2026-11-19 task-spec-baseline-freeze-20261119）**：存在 Spec-Baseline 的任务，独立复检体在 103.3a 四维分析之外必须增一维——对派发携带的逐条核验表做「**基线-产物一致性回归**」：把子代理回报的每条 `约束→观测→PASS/FAIL` 对照产物本体（106.4）重新逐条验真，重点查三类倒退信号：①越界值被「超拍登记/NOTE 保留/叙事必要」软豁免放行；②区间约束被偷偷降为单边（只写 ≤上限、缺 ≥下限）；③前序单元合规、本单元静默退化。任一基线项 FAIL 或核验表缺失 = 整轮复检 CHANGES_REQUESTED，禁以「与前序一致/风格可接受」放行。判例锚：sess_ba603cf5 EP33-44 中 `C87时长=15s>12s（超拍登记，待 QC-G4 复核）`、`C87 NOTE登记13s✓` 均属复核环节未拦截的越界放行。

103.4 **复检升档映射与封顶**：按 96.2 三档表——轻档（haiku-1）→复检中档（sonnet-1）；中档（sonnet-1）→复检重档（GLM5.3/Opus 级）；重档→封顶同档（独立上下文已消除污染增量；质量争议升级 decision-arbiter GLM-5.4 强档）。派发 model 参数显式指定，禁降档复检；22.3 provider 降档链仍适用、降档登记 scaling-redispatch。复检档位按计划期声明的执行体档位计算（22.3 provider 降档属运行时应变，不拉低质检基准）；decision-arbiter 的裁决产出为终审形态，不再派复检（重档封顶+独立裁决体已含独立性增量），其结论争议由用户终裁（69.1 T6），禁复检递归。

103.5 **复检任务书简洁直接五要素（低资源约束）**：①对象=产出文件绝对路径清单；②验收标准=任务书 §3 验收原文逐条（禁改写扩散）；③判定口径=逐条 PASS/FAIL+证据锚（file:line），结论单行；④禁令=只读不改/不重做/不新增需求/不扩范围/输出精简；⑤全文回读要求=任务书须声明被修改文件绝对路径清单并要求复检体完整回读全文+整体分析四维（103.3a）、回执附读取范围证据。受 22.4b 契约照常约束，禁背景铺陈/流程叙事/重复计划全文；复检体写独立回执 checkpoint（`<plan-dir>/subagent-state/{seq}-{verifier-type}.md`）。

103.6 **同步完整性审查（每轮修改后漏改检测门）**：触发=修改轮完成且变更集 ≥2 受管文件（强制）；单文件小改=主进程翻转门自核（分级门控控成本）。关联面推导四族：①同族字面面（纪元/计数窗字面族）②引用面（互引/指针/路由表/索引）③部署镜像位（卫星多副本+多部署位同路径族）④受影响断言面（selftest/守卫断言）。产出=同步核对清单（关联文件+逐文件核对项+状态）落 checkpoint/progress；门控=清单全绿才可翻转 Phase complete（与 19.2/84.3 并列翻转前置）；多文件变更集复检必附清单。分工声明：74.3=计划内枚举面、越界自检=不该改的改了、本条=该改的漏改——三者互补零重复。变更集按修改轮累计口径计算——同一 Phase 内为同一目的分多次各改 1 文件者合并视为同一变更集，禁以分批规避清单义务；运行时核验=主进程翻转门自核义务（本条为行为条款），机器面=selftest 文本守护，不新增运行时脚本（比例原则）。

103.7 **豁免面与成本约束（比例原则）**：豁免=L0-E 纯执行档/纯查询零产出类/mini 计划档/计划期显式登记豁免（登记理由）。成本约束=一单元一派发（同质批产出可合并一个复检体）；升格只上探一档（103.4 封顶）；宪法 §四.6 比例原则兜底。执行期不得临时创设豁免；「纯查询/零产出」以任务书 §3 验收不含产出物为判据（有产出文件即不豁免）。

103.8 **FAIL 闭环与冲突仲裁**：复检 FAIL→Rule 31/32 错误闭环（先归因不直接返工）；修复后变更集重新走双轮（修复=新修改轮）；复检与自审结论冲突→主代理不得自行裁决，decision-arbiter 仲裁（69.1 T4）；复检体不得以「机器门已过」跳过语义复核（84.7.2 同口径）；机器 V-N 门（84/84.5）仍是第一道，103 是其上语义/完整性层，互不替代。与 84.7 内容审查门分工：103.3 为 S-unit 级过程复检、84.7 为终验级内容审查，触发面不同互不豁免；终验审查可采信同变更集 S-unit 轮复检回执作为审查输入（证据复用，非重复重审）。

**103.8b 同一交付物返工上限（rework cap，P0，2026-11-18 task-skill-loop-guard-20261118，判例 EP33-EP39 同文档 FAIL→修正→复审循环）**：同一 canonical 文件（同一绝对路径）因 QC FAIL/MAJOR 进入**第 3 轮返工前必须 STOP**，禁止无条件重开 103.1-103.3 双轮。主进程先做归因分层（①模板/口径错误 ②规范版本错配 ③执行疏忽 ④需求歧义），按归因换策略（①→全系列批量修模板而非逐处改；②→对齐规则版本后重做，见 worktree §4①-校验；④→呈报），并在 progress 登记 `[rework-cap]` 三件套（已返工轮次/归因/换策略）。仅换策略后的首轮可继续，禁止同策略第 3 轮。与 104.5 分工：104.5 管工具失败，本条管内容返工；与 67.1 分工：67.1「≥3 次往复」只做上下文压力评估，本条为强制 STOP 门。

<!-- Rule 104 (task-subagent-markup-20261105 2026-11-05): 纯增量新增；判例=session_83f64e428b36b94e50f3378b5f076aa6（用户 2026-11-05 诉求原话抄录于 plans/task-subagent-markup-20261105/user-session-log.md #1，51.1 口径）——①「明确标注说这些任务直接使用子代理里」②「不要高估模型的能力，直接告诉他这里使用子代理里最好」③「可以根据具体情况做微做稍微的调整没有问题」（标注=默认建议软档） -->

### 104 子代理使用点显式标注纪律（P0, 2026-11-05 task-subagent-markup-20261105，目标：把委派默认值从「模型临场自判」改为「显式标注告知」——104.2 使用点标注总表 15 动作类型+SKILL 就地速查+计划期类别标注（An 前缀）+失败隔离硬阈值；判定面=LLM 行为+selftest 静态守护、零新 config 键；衔接 Rule 96/25.3/47.2/95，既有条款原文零改动）

> **Why（判例锚 session_83f64e428b36b94e50f3378b5f076aa6，2026-11-05 用户裁决）**：判例会话委派率 <2%（Agent 派发 4 次 vs 主进程原生工具 505 次：Bash 134/Read 106/Edit 78/ffmpeg 61/generateImage 41）；晚期单 turn 83 连击（L6812-7958）；generateImage 同参 9 连败跨 5 小时（ERR-3）；批量簿记 Edit×78 致上下文-文件版本漂移返工（ERR-2）。Rule 96 七类触发虽已存在但判定面=LLM 行为零机器门，且 SKILL 侧全指针化导致执行体须跨文件跳读——**委派默认值必须从「模型临场自判」改为「显式标注告知」**（用户原话：不要高估模型的能力，直接告诉他这里使用子代理最好）。

104.1 **使命与默认值语义（P0）**

1. **标注告知制**：凡命中 104.2 标注表动作类型的任务，**直接按标注执行体派发**——默认动作已在表中写明，不依赖执行体临场判断"这里要不要派子代理"。
2. **标注强度=默认建议（P1 软档，用户 2026-11-05 裁决）**：标注是"建议直接派子代理"，**允许根据具体情况微调**——偏离标注须一句话登记理由 `[markup-exempt] <理由>`（登记位：S-unit 行内/progress.md/Handoff 备注列任一在位即可）。禁止把本条执行为硬禁（不设 enforce 拒锁）。
3. 与 Rule 96 的关系：104 是 96 七类触发的**显式标注化落地**——96 给判定类别（A1-A7），104 给逐动作类型的默认执行体映射与就地标注载体；两表冲突时以 104 标注表为准（更细颗粒）。

104.2 **使用点标注总表（显式默认执行体 — 用户 R1 直接落点）**

| 动作类型 | 触发特征（可观察判据） | 默认执行体 | 96 类别（类别落 S-unit 目标列（An）前缀，非独立列） |
|---------|----------------------|-----------|--------|
| 搜索/定位（跨多文件，位置不确定） | 需通读多文件找实现/找原因/盘点结构 | Explore(haiku) | A3 |
| 网络搜索/关键词调研 | 上网搜资料/查方案/找竞品 | Web Search Agent / general-researcher（调研链=research-assistant） | A2 |
| 官方文档查询 | 查 API/SDK/框架/技术规范 | Doc Search Agent / Document Specialist | A2 |
| 大文件/长日志/长输出消化 | 翻日志/读超大文件/提炼长输出 | log-distiller | A4 |
| 检查/验证/审查 | 验完成度/审代码/挑刺/独立复检 | Verifier / Code Reviewer / critic / general-reviewer（按对象选） | A5 |
| 批量既定步骤执行 | SOP 步骤序列/批量同类操作 | executor | A6 |
| 媒体批量生成+质检循环 | 图片/视频生成→看图→回填循环 | image-generation-executor / video-generation-executor | 47.2 具名路由 |
| 长耗时命令/管道 | ffmpeg 管道/构建/长测试（>2min） | code-runner-agent 或 Bash run_in_background 后台执行 | A6 |
| 批量簿记修改 | 多文件批量 Edit 簿记/回填 | plan-bookkeeper / executor | A6 |
| 单文件代码小修改 | 代码文件 ∧ ≤3 文件 ∧ ≤300 行 | Code Assistant | 52.1 |
| 设计/spec/创作文档落盘 | 产出物为自然语言文档语义（含 brainstorming 设计文档，即使单文件） | Plan Writer / general-content-editor / general-writer（按 Rule 110 创作/判断判档；规划类下限 sonnet-1） | 110.1 |
| 中等规模编码 | 多文件/较长变更/跨文件改动 | general-coder | 52.1 |
| 独立创作单元 | 文章/文案/报告从零创作 | general-writer / 专业写作体 | A7 |
| 分析/评估/归因 | 数据分析/对比评估/根因分析 | general-analyst / Analyst | A2 |
| 偏移检查 | Phase complete/连续 ≥3 工具调用/切模块前 | drift-checker（Rule 61 具名载体） | A5 |
| 方案终裁/争议裁决 | ≥2 候选难决/错误定级/完成度争议 | decision-arbiter（Rule 69.1 具名载体） | A5 |

**主进程保留面（不派发）**：编排/路由/派发/结论回收/最终决策/三文件簿记回填/白名单①-⑥（Rule 25.3）——主进程不是"做任务的手"，是"派任务与收结论的编排器"。

104.3 **计划期标注面**

1. task_plan 模板 S-unit 表为 10 列固定列序，类别以目标列内（An）前缀标注（A1-A7 / 47.2 具名 / LOCAL 纯执行），使派发决策在计划期显式化、可审计（task-tpl-verify-fix-20261113 口径迁移）。
2. check-plan-dispatch 软档提示（WARN 不拒锁）：S-unit 目标/验收含搜索|检查|批量|媒体|长耗时特征词而执行体=主进程且无例外理由 → 提示回炉补标注或登记理由（软档与 104.1.2 一致）。

104.4 **执行期就地标注面**

SKILL.md「Phase 执行循环」2.5 委派检查点处**就地内联** 104.2 标注表速查形态（紧凑版）——执行体在动作现场直接读到默认执行体，禁止退化回纯指针（判例缺口：SKILL 全指针化→跨文件跳读成本→行为面失效）。读到此表的执行体对命中行任务**默认派发**，偏离才需要理由。

104.5 **失败隔离硬阈值（判例量化落点，§一.1 的可执行化）**

1. **同法失败隔离**：同一工具同参数失败 ≥2 次 → **当轮停止主进程重试**，改派全新子代理在隔离上下文重试（或换策略）——判例 ERR-1/ERR-3 实证：无隔离门时 generateImage 9 连败同法重打、错误 6 小时堆叠。
2. **连击评估点**：单 turn 主进程工具调用累计 ≥30 次，或同一工具连续调用 ≥4 次 → 强制委派评估点：登记一行评估结论（继续直做理由 or 派发动作）再继续——判例 EP-1/EP-6 实证：189/83 连击单 turn 全程零委派。
3. 与 Rule 95（非必要暂停禁令）的平衡：评估点=登记不停摆；两阈值命中须留痕 progress（一行），与 64.2 漂移留痕同拍执行不新增仪式。

104.6 **例外 token 与统计口径**

1. 偏离标注 token：`[markup-exempt] <一句话理由>`——104.2 表命中而主进程直做时登记；①-⑥ 白名单（Rule 25.3）理由继续有效且优先。
2. 机器消费边界（诚实披露）：check-delegation stats 现消费 ①-⑥ 编号（行内 447 口径），`[markup-exempt]` 为补充软通道**不改变硬门口径**；96.5 指标（激活子代理数/最大并行宽度）回填义务不变。
3. 守护锚：selftest-subagent-activation.sh SA-16+ 断言本条三载体在位（dispatch 全文/SKILL 速查表/模板列）——条款漂移=FAIL。

### 110 任务分级×模型档位强制匹配（P0, 2026-11-19 task-model-tier-dispatch-20261119，目标：把「任务类别→模型档位」从模型临场自判改为强制匹配契约——机械类禁用重档/创作契约模型禁出创作域/混合任务强制拆分/继承档位传染禁止/临场派发同约束，根治「纯机械操作整体丢大模型子代理」的资源滥用；判定面=LLM 行为（零新机器面，文本优先铁律 2026-10-15），机器面候选待授权；衔接 Rule 21.3/22.6/59.1/59.4/68.3/96.2/104，既有条款原文零改动）

> **Why（判例锚 sess_a7eb0603-cbcc-4be1-9072-03d1692b7073，2026-11-19 用户裁决）**：agent_4224ef20（2026-11-18T23:25Z）以 article-content-editor + `deepseekv4anthropic/deepseek-v4-pro` 执行「删 1 句重复句 + 8 步机械操作」（定位备份 .pre-recheck-886d / 写替换脚本 / sha256 双写 / 双文件同步替换 / gate --strict / push posts update / API 回读校验 / 报告+探针复验）——实际文字变化仅 -7 词（-0.60%，1173→1166），其余 8/9 步骤为纯机械操作却整体占用创作契约级大模型；agent_4f8cfac1（2026-11-14T22:12Z）同模型执行「data 块卫生比对」同病。既有分档条款未防住的三环：① Rule 96.2 触发面仅计划期 S-unit 表，判例为**执行期临场派发**绕过（article-generation plans/task-coffee-gate-repair-20261113/task_plan.md 无对应 S-unit）；② 无可操作任务分类判据，「删 1 句」按表面动作名被判作编辑类；③ 契约模型边界（agent-model-tiering 2026-08-27 用户裁决：deepseek-v4-pro=article-writer **内容创作契约专用**）仅存记忆文件，未进规则体系，跨项目无约束力。用户原话：「有哪一步是真正的内容创作 完全是被滥用 必须纠正 这种方案导致模型被大量浪费」。

110.1 **任务三分类与产出物判定基准（classification by deliverable）**：每个 S-unit / 临场派发任务在选档前必须先分类，**判定基准=产出物（deliverable），禁止按表面动作名判定**：
- **机械类（mechanical）**：产出物不新增、不修改任何自然语言文字语义——定位/备份/校验和（sha256）/字符串或 JSON 字段替换/文件搬运/格式转换/批量 IO/跑门（gate/lint/test 执行）/API 推送（push/update）/回读比对/探针复验/对账/词面统计/机械报告汇总/按既定 SOP 的簿记。判例：「删 1 句重复句」表面为编辑动作，但其 S-unit 产出物 = -7 词删除 + 8 项机械产物，机械步骤占比 8/9 → 判机械类（且按 110.3 应拆分）。
- **判断类（judgment）**：需要理解/取舍/推理但产出物非自然语言创作——调试归因/方案审查/选型/拆分设计/代码逻辑修改/风险判定/裁决辅助。
- **创作类（creative）**：产出物为新增或修改自然语言文字语义——撰写正文/改写重构表达/润色/翻译/AI 痕迹净化/按审查意见逐条改写既有文字（用户口径 2026-11-19：「只有撰写文章或者修正文章文字部分使用」大模型）。

110.2 **档位强制匹配与契约模型边界（tier matching & contract-model boundary）**：分类后按 96.2 三档表强制匹配，**禁跨类选档**：机械类→轻档（haiku-1/mini，agent-model-tiering 既有约定）；判断类→中档（sonnet-1）；创作类→重档合法。**契约模型边界条款（升格记忆约定为规则）**：内容创作管线契约模型（如 article-writer 的 deepseek-v4-pro）**仅限产出物=自然语言文字语义新增/修改的 S-unit**；机械类与判断类步骤禁用契约模型——即使该 agent（如 article-content-editor）绑定该模型，其任务面内混入的机械步骤必须按 110.3 拆出改派低档执行体，禁止"顺带用同一个重档 agent 把机械活也干了"（本条直接堵判例滥用形态）。

110.3 **混合任务强制拆分（mixed-task split mandate）**：单个 S-unit 或临场派发 prompt 内步骤枚举混合 ≥2 个类别（如「删 1 句+sha256+替换+push+回读」= 创作/机械混合）→ **必须拆成类别纯一的多个 S-unit**，各自按 110.2 匹配档位派发，禁止混合单元整体派出。与 Rule 59.1 三值门互补：59.1 量体量（Nf/Nl/Nmin），本条量**类别**——体量达标但类别混合同样回炉。拆分判定锚=逐步骤产出物词面（哪些步骤产出文字语义变化、哪些只产出机械产物）；**任一步骤属创作类即触发本条拆分义务**（未拆分而整体按单一类别派出=违规），占比口径仅用于审计叙述。

110.4 **继承档位传染禁止（inheritance contagion ban）**：机械类 S-unit **禁止以"继承"（Rule 22.6 继承=Phase Executor）获得重档执行体**——Phase Executor 为重档（含创作契约模型）时，其 S-unit 表内的机械类行必须逐行写具体低档执行体（如 `cli-executor-agent(mini)`/`code-assistant(haiku-1)`），"继承"仅对与 Phase Executor 同类别的行合法。判断类同理禁继承重档创作契约模型。

110.5 **临场派发同约束（ad-hoc dispatch parity）**：执行期未预排 S-unit 的临场 `Agent()` 派发（96.2 触发面之外）与本规则同等受约束：派发前主进程必须先按 110.1 分类并在 prompt 首行留痕 token `[tier-class:mechanical|judgment|creative]`（零机器面下的最小可审计形态：token 进 prompt 文本可 grep 可审计，未来机器拦截的挂载点）；机械/判断类禁传重档 model 参数与创作契约模型 agent。本条堵 96.2 计划期触发面漏洞（判例 886 修复即临场派发绕过）。

110.6 **例外与争议判定（edge adjudication）**：类别争议按「产出物的自然语言文字语义是否变化」单一判据裁决——语义变化=创作类；仅删除/搬运/校验/格式重排（语义不变）=机械类；修改代码逻辑/配置语义=判断类。拿不准时从低档起派，失败走 22.3 兜底链升档（拆细先于升档），禁止"预防性升档"。例外（如单条 S-unit 确需跨类原子完成，例如文字修改与替换必须同事务）须在 task_plan Decisions 登记理由+类别占比。**判定对象=任务目标物**（文章正文/代码/配置等交付物）；过程性报告/日志/checkpoint 文本不属本判据「产出物」，防机械报告被误判创作类而预防性升档。

110.7 **管辖边界与机器面声明（jurisdiction & mechanism）**：本条为 Rule 21.3（执行一律低档）/96.2（计划期正向档判）/59.4（超档拆细）/68.3（组内异构）/104.2（使用点显式标注）的**任务类别匹配强化层**——只加「分类判据+档位匹配+拆分/继承/临场三堵点」，不改写被引条款判定语义，冲突时以被引条款为准。零新 config 键/零新脚本/零新 selftest 断言（文本优先铁律）；机器面候选（check-dispatch.sh 对 `[tier-class:` token 与 model 参数的冲突校验）登记为**待授权项**，未经用户显式授权不实施。


---
<!-- ===================================================================
  迁移批次：task-satellite-migration-20261207（2026-12-07）
  来源：task-planner/references/critical-rules-part01..08.md 核心规则条文
  说明：以下 Rule 条文逐字搬迁，未改写；每块前注释标注来源分卷。
  =================================================================== -->

<!-- migrated from task-planner/references/critical-rules-part06.md -->

#### Rule 123 工作树隔离强制门（P0, 2026-12-01 task-worktree-gate-hardening-20261201；治理目标：根治「判定按自报体积、shell 换通道绕过、仓外部署位零门禁」三缺陷）

**建制（为什么有这条）**：判例 `sess_c451b1bb-479c-4e3a-b745-31a90daf72a9`（/mnt/data/dev/StoryLab）：Write/Edit 被 hook 拦下后改用 shell 落盘，在 `main` 主工作树直改 `AGENTS.md` 与 `.zcode/skills/**`（8 改 2 新），全程未建 worktree；原判定只看文件数/行数/delivery 且三者自报，门又埋在 `check-scope.sh` 早退链末端，有计划的新会话天然绕过。

- **123.1 路径类别优先**：`PROTECTED`（任一路径含 `skills/` 段；`AGENTS.md`/`CLAUDE.md`；`$HOME` 下 `.zcode|.agents|.claude|.cursor|.config/opencode` 的 `skills/|agents/|commands/`；`settings*.json`、`cli/config.json`、`.mcp.json`）与 `IMPL`（`.sh/.py/.ts/.cjs/.js/.json/.yaml/.yml/.toml/.ini/.conf`）**无条件 REQUIRED**，与行数、文件数、后缀无关；`LEDGER`（`plans/` 段、`.planning/` 段〔计划工作记忆载体，2026-12-07 task-slow-exec-fix-20261207 增：sess_89046d41 判例 ≥3 行 .md 被误判 DOCDELIVERY 每写必拦〕、`tmp/`、`output/`、`.cache/`、gitignore）与 ≤2 行非交付 `DOC` 为 EXEMPT；`UNKNOWN` → REQUIRED（fail-closed）。
- **123.2 输入不得自报**：判定取自真实目标路径；调用方传入的 `--lines/--delivery/--files` 只作加重信号，永不作为豁免依据；分类不明一律按需隔离。
- **123.3 通道全覆盖**：`Write/Edit/ApplyPatch` 与 `Bash` 写操作（重定向、`tee`、`sed -i`、`cp/mv/install` 目的位、`dd of=`、`truncate`、`ln`、`git apply`、`patch`）同等受 `check-worktree-gate.sh` 门控；**换工具不改变判定**。
- **123.4 豁免唯一通道**：① 目标路径位于其所属仓的 linked worktree 内；② 用户终端执行 `allow-direct.sh on --confirm-user-requested` 生成的 30 分钟令牌（`<plan>/.allow-direct`，ledger 留痕）。agent 不得自助生成令牌；项目自有写入通道（`install.sh`/`smart-merge-back.sh`/`planctl.py`/`todoctl.py` 等）由门白名单放行。
- **123.5 绕过即投毒事件**：以 shell/cp/sed 等通道规避本门完成的写入，按投毒事件处置——`progress.md` 登记 `[worktree-violation]`，`check-complete.sh` 的 WORKTREE-CLOSE 门阻断 `COMPLETE`，直至补建 worktree 并合并，或 `isolation.merge_back=EXEMPT:<理由>` / ledger 留 `allow_direct` 记录。
- **123.6 门链脚本不可豁免**：`check-worktree-required.sh`、`check-worktree-gate.sh`、`zcode-pretooluse.sh`、`check-scope.sh`、`check-complete.sh` 自身的修改同样 REQUIRED，禁止列入 `check-scope.sh` 的 basename 豁免表。
- **123.7 机制与判别性验证**：判定器 `scripts/check-worktree-required.sh --paths`；执行门 `scripts/check-worktree-gate.sh`（独立 PreToolUse 执行点，不进 check-scope 早退链）；终验 `check-complete.sh` WORKTREE-CLOSE 扩展；selftest `selftest-worktree-required.sh`（含 PROTECTED/UNKNOWN/mutation）+ `selftest-worktree-gate.sh`（Write/Edit、`sed -i`、heredoc、白名单、令牌、worktree 六通道判别）。零新 config 键；部署位生效须部署 + `lib/verify.sh` 对账（Rule 120.7）。判定器含 mtime/size 键判定缓存（2026-12-07 task-slow-exec-fix-20261207：可选性能层、fail-open、TTL 300s，键含脚本自身 mtime 升级即失效；实测命中省 ~18ms/次；语义零变化由 selftest-worktree-required 全量断言+W-M1 mutation 判别兜底）。
- **123.8 响应形态=主动补全（2026-12-04 task-wtg-autoprovision-20261204；2026-12-07 task-slow-exec-fix-20261207 修订 task-id 解析）**：命中 REQUIRED 时门主动 `git worktree add <主仓根>/tmp/worktrees/<task-id> -b wt/<task-id> HEAD`（task-id=活跃计划目录名，**2026-12-07 修订：删除「无计划回退 `auto-wt-<时间戳>`」与 `_resolve_plan_dir` 的 `ls -t` mtime 回退——mtime 最新≠当前 session 任务，sess_89046d41 判例曾把自动建树建到不相干旧任务名下；PLAN_DIR 缺失时拒绝建树，走提示词降级并指引先 init 计划或显式 `--plan-dir`，拦截语义（rc=2）不变**；已注册同名树直接复用；冲突加 `-2` 后缀重试一次；全程零删除/零清理动作，失败 fail-open 降级），文案=「已自动补全+切树指引」，ledger 记 `auto_provisioned`；非 git 目标或建树失败 → 提示词降级（解析好真实路径的完整命令，allow-direct 兜底保留），ledger 记 `provision_failed`。判定面 123.1-123.4 语义零改动；判别面=selftest-worktree-gate N-01..N-04（建树/复用/降级/mutation 四态）。

<!-- migrated from task-planner/references/critical-rules-part06.md -->

#### Rule 126 思考型工作委派与子代理技能调用（P0, 2026-12-03 task-analysis-delegation-20261203）

**建制（为什么有这条）**：用户裁决「把分析/调研/提案派入子代理，并用 brainstorming 做结构化分析」，批准方案 B=Rule 126 + A1 内置步骤 + 可部署伴生体。实测证据：子代理内 `Skill("brainstorming")` 返回 `Skill name is ambiguous for subagent`（名称解析失败）；父进程在任务书给 SKILL.md **绝对路径** + 子代理**首动作 Read** 该路径可行（Rule 59.2 伴飞先例）；`~/.zcode/skills/brainstorming/SKILL.md:11/14/29` 要求逐问用户、逐段等批准、写完 spec 再复核，交互式流程在隔离子代理内会挂起。本条把五类思考型工作默认派发、Read-escort 默认注入、headless 契约与反作弊判据制度化：避免主进程亲自展开分析链挤占上下文（宪法 §一），也避免「假委派」冒领 PASS。

- **126.1 类别默认派发（P0）**：根因/方案/调研/提案/审查五类思考型工作默认派子代理；主进程只收 ≤10 行摘要 + ≥1 证据锚（`file:line`／命令→关键输出／探针原文），禁主进程亲自展开分析链。What=五类默认派发 + 回执上限；Why=主上下文稀缺（宪法 §一），长链分析挤占规划与门控带宽。判据命令：`grep -nF '126.1' skills/task-planner/references/critical-rules-part05.md` 命中；抽查回执摘要 ≤10 行且含 ≥1 锚。
- **126.2 Read-escort 为默认（P0）**：派发任务书必须给技能 SKILL.md **绝对路径**并规定子代理**首动作 Read** 该路径（沿用 Rule 59.2 伴飞注入、21.6.5 映射表）；`Skill()` 调用仅在本会话**实测确认可用**时允许，禁把单点成功泛化为通用特例。What=路径+首动作 Read 的伴飞注入；Why=子代理 Skill 名称解析实测失败（`Skill name is ambiguous for subagent`），Read 是唯一全 agent 可泛化通道。判据命令：`grep -nF 'skill_read_path' skills/task-planner/references/analysis-delegation.md` 命中；任务书 §2 含绝对路径与「首动作 Read」字面。
- **126.3 brainstorming headless 契约（P0）**：方法论生效（探索上下文 → 2-3 方案+权衡 → 推荐+反例 → 可证伪验证），跳过该技能「逐问用户/逐段等批准/写 spec 后等复核/自动转 writing-plans」四个交互动作；回执 ≤10 行含方案/权衡/推荐/反例，**审批上移父进程**，未由父进程转呈用户获批前禁落实现。What=headless 结构化分析 + 审批上移；Why=交互式技能在隔离子代理内无法等待用户输入，实现动作须由父进程按 Rule 25/59 门控。判据命令：`grep -nF 'headless' skills/task-planner/references/analysis-delegation.md` 命中，回执四要素齐且无 `writing-plans` 调用。
- **126.4 A1 登记（P0）**：分析委派完成须写 `[analysis-delegation:PASS]` 或 `[analysis-delegation:N/A]`（附理由）到 findings/tags，并落 `analysis-delegation.json`（JSON 数组，每条字段以计划 `output_examples` 的 EX-A 为单一事实源：`class`/`executor`/`skill`/`skill_read_path`/`first_action`/`mode`/`result_ref`/`status`；`skill_read_path` = 任务书给出的 SKILL.md 绝对路径，`first_action` = `Read(skill_read_path)`）；存量计划无该锚 fail-open 放行，不追溯判违规。What=EX-A 字段 JSON 登记 + 双态标签 + 存量兼容；Why=「派没派、读了哪个技能、产出在哪」须可机器对账，禁靠口述；**与计划 output_examples EX-A 单一事实源对齐（2026-12-03 task-analysis-delegation-20261203）**，消除第二套字段口径。判据命令：`grep -nF '[analysis-delegation:' findings.md` + `python3 -m json.tool analysis-delegation.json >/dev/null` + `python3 -c 'import json;d=json.load(open("analysis-delegation.json"));assert all(all(x.get(k) for k in ("skill_read_path","first_action","result_ref")) for x in d)'`（三字段非空）。
- **126.5 通用性与互认（P0）**：类别→技能注册表放 `references/analysis-delegation.md`（开放表，机制零写死类别/技能名，项目侧只声明清单）；与 Rule 59.2 伴飞注入、59.3 执行前技能扫描、21.6.5 伴飞映射表互认——复用既有派发/伴飞消费链，零新机器门、零新 config 键。What=注册表外置 + 既有链复用；Why=禁把 brainstorming 写死为唯一技能，禁形成第二套口径。判据命令：`test -f skills/task-planner/references/analysis-delegation.md && grep -nE '59\.2|59\.3|21\.6\.5' skills/task-planner/references/analysis-delegation.md` + 通用面三问自检表在位。
- **126.6 反作弊（P0）**：无回执路径（`<plan-dir>/subagent-state/<seq>-<agent>.md` 或等价回执锚缺失）、无「首动作 Read」证据（任务书与回执均无 `skill_read_path` 与 Read 输出引用）→ 记 `[analysis-delegation:FAIL]`，等同未委派；禁主进程代写回执/补路径，禁以子代理自报为证据（Rule 25.4/103.6）。What=双锚缺失即 FAIL；Why=防「假委派」冒领 PASS。判据命令：`grep -nF '[analysis-delegation:FAIL]' findings.md` 命中即拒收；`test -f <回执路径>` + `grep -nF 'skill_read_path' <回执路径>` 双验。
