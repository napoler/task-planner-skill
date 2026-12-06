# Critical Rules 核心域索引（Rules 1-130）

> 触发：需要定位核心规则全文时；关键词：critical-rules 规则索引
> 本文件为索引（S92 拆分）；机器读取见 `scripts/rules-lookup.sh path critical-rules` 与 `references/critical-rules-part*.md` 分卷集合。

## 🥇 TOP0 第一原则（Rule 121 编码行为六原则 — 排序优先于一切其它规则）
动手前先思考（有无文档/接口可查、有无更简单方案）· 简洁优先 · 精准改动 · 先定可验证成功标准再推进 · 交付必答做了什么/如何验证/未完成与风险。
> 冲突仲裁：本六原则与任何其它规则冲突时，**以本六原则为准**；唯一例外=用户当前显式指令（P0-1）与安全红线（§五）。规则编号 121 只作索引锚，排序以本区块为准。

## critical-rules-part01.md（14540B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule Rule Rule Rule

- Rule 1 先规划，再执行
- Rule 2 PreToolUse 强制阻断
- Rule 3 双操作后立即保存
- Rule 5 Phase 完成后更新
- Rule 19 3-File 落盘强制（P0）— Context Window 是 RAM,Filesystem 是 Disk
- Rule 20 计划注入与防篡改（P0）— turn-start 复诵 + SHA-256 锁定 + 数据边界
- Rule 26 质量优先于速度门控（P0）— 验证步骤不可压缩,降质行为必触发可判定惩罚

## critical-rules-part02.md（26305B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule

- Rule 51 需求覆盖与完成声称门控（task-v129）
- Rule 62 四文件罗盘数据流转与调研知识沉淀纪律（P0 — task-v145，目标：task_plan/findings/progress/knowledge-brief 四文件 = 主代理↔子代理数据流转唯一协议介质，调研产出双落盘、派发契约不可收窄、知识增量门控；判定面=LLM 行为+check-dispatch.sh/check-3file-gate.sh 机器扩展，零新 config 键；衔接 Rule 19/22.4a/22.5/22.8/55，既有 Rules 原文零改动）
- Rule 66 goal 单元固化与 /goal 驱动推进纪律（P0, 2026-10-09 task-v151，目标：规划获批后任务自动分解固化为 goal 单元（任务名+目标+完整验证方式），执行按 goal 逐个调度推进并与 ZCode 内置 /goal 目标模式对齐供料，确保后期执行可靠性；判定面=计划期区块+执行期门控，机器面=check-plan-dispatch/check-complete/selftest-goal-unit-goal-mode.sh，零新 config 键；Rule 40.3 /goal 既有口径不动）

## critical-rules-part03.md（17450B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule Rule

- Rule 80（用户会话逐字记录与只写不改纪律 — task-v169）
- Rule 81 计划完成后归档纪律（task-v170，目标：把「计划完成后必须归档」从自觉约定制度化为 fail-closed 可机器守卫的纪律——完成即归档、在途保护、存量有序清退、引用面不失真；判定面=archive-plan.sh 守卫（脚本内机器判）+ selftest-archive-plan.sh 静态守护 + check-complete.sh [ARCHIVE-GATE] warn + 合规清单 C57，零新 config 键；衔接 Rule 18（批量四步与批门）/Rule 27（git 管理强制，归档=git mv 可 revert 数据面变更）/plan-created.cjs archive 跳过先例，既有条款原文零改动）
- Rule 82 技能专业化分层纪律（P0 — task-v171，目标：核心技能唯一性制度化——核心只管四文件罗盘域（计划制作+记录文档管理），非核心域规则/脚本/目录分层归属卫星，删除与落盘原子配对，分层架构防回潮；判定面=LLM 行为+selftest 静态守护、零新 config 键；衔接 Rule 36.5（保守化）/20.6（编号预留），既有条款原文零改动）
- Rule 83 通道不可用快速失败（P0 — task-v172 CA-6，目标：/workflow 等通道请求在环境工具面缺失时快速失败并给替代选项，禁 ≥2 次同法重试；判定面=LLM 行为+selftest 静态守护、零新 config 键；衔接 Rule 22.3（问题解决灵活性）/38.7（执行通道分级），既有条款原文零改动）

## critical-rules-part04.md（26601B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule Rule

- Rule 109 独立审计门（audit-before-delivery）— task-planaudit-20261116（P0；目标：不将未经审计的产出交给用户；判定面=一切交用户可见的需审核产出；衔接 Rule 51/70/74/80/103/84/108/69）
- Rule 111 进度产出基线防倒退（Progress-Output Baseline，P0，2026-11-20 task-antiregress-tplgov-20261120；治理目标：禁止拆东墙补西墙式进度倒退）
- Rule 112 检索排除清单纪律（Retrieval-Exclude List，P0，2026-11-23 task-retrieval-exclude-20261123；目标：检索前先读项目根排除清单并按条件排除，根治无用临时/资料文件淹没会话致执行拖慢）
- Rule 113 输出示例契约（Output Example Contract，P0，2026-11-25 task-output-example-contract-20261125；目标：根治「计划表面专业但执行产出完全相背」——格式已声明却无示例，执行体只能脑补）

## critical-rules-part05.md（21042B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule Rule Rule Rule

- Rule 115 声明源通用消费与本地调研通道（2026-11-26 task-research-channels-20261126 增）
- Rule 116 惰性文件引入规范（Lazy Reference Loading Contract，P0，2026-11-26 task-lazyref-trigger-20261126；治理目标：根治「惰性文件该加载时没加载」——D1 有指针无触发/D2 常载面零指针不可达）
- Rule 117 跨任务共用未解决问题登记（Shared Backlog Contract，P0，2026-11-26 task-shared-todo-20261126；治理目标：根治「任务半途搁置后问题只留会话、后期遗忘、无法统计已解决与未解决」）
- Rule 118 范围边界契约（P0, 2026-11-27 task-boundary-advance-20261127）
- Rule 119 两段式推进机器门（P0, 2026-11-27 task-boundary-advance-20261127）
- Rule 120 技能交付前必要步骤基线（P0, 2026-11-29 task-skill-step-baseline-20261129）

## critical-rules-part06.md（27001B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule Rule Rule Rule

- Rule 121 编码行为六原则（Karpathy 六原则升格，P0，2026-11-30）
- Rule 122 既定项不可篡改链（P0，2026-12-01 task-canon-lock-option-legality-20261201；治理目标：既定项在建议/计划/执行/派发/汇总/交付任一环节被增删改拆省或降级均可检测并按 PLAN TAMPERED 级处置）
- Rule 123 工作树隔离强制门（P0, 2026-12-01 task-worktree-gate-hardening-20261201；目标：判定改为路径类别优先、Bash 写操作同等受门、仓外部署位纳入、豁免只认 worktree 或用户令牌；机制=check-worktree-required.sh --paths + check-worktree-gate.sh + check-complete WORKTREE-CLOSE 扩展 + 双 selftest；零新 config 键；响应=主动补全，2026-12-04 task-wtg-autoprovision-20261204：REQUIRED→自动 git worktree add+切树指引，非 git/失败→提示词降级，判定零改动）
- Rule 124 收尾降复杂度精简（Lean Refine，P0, 2026-12-02 task-lean-refine-20261202；目标：任务完成后/提交前消除重复·死代码·过度抽象·双源真相·文档冗余，功能等价三证据 E1-E3；SKIP 须登记；机制=lean-refine 技能 + SKILL.md 交付前步骤 + 收尾清理表「精简」行 + selftest）
- Rule 125 回合收尾纪律（P0, 2026-12-03 task-stop-causes-20261203；目标：回合不得以"接下来/下一步/我将…"文字收尾，未达终态必须在本回合执行 task_plan.md 顶部 `▶ 现在做` 命令，计划模式完成计划必须调用 ExitPlanMode；机制=planctl derive_next_step 三态派生 + render 置顶/recover 带出 + 四门失败 [next] 出口 + 三自愈命令 + 薄壳 DELIVERY_BLOCK 第 5 条 + selftest 三件套）
- Rule 126 思考型工作委派与子代理技能调用（P0, 2026-12-03 task-analysis-delegation-20261203；目标：根因/方案/调研/提案/审查默认派子代理，主进程只收 ≤10 行摘要+≥1 证据锚；Read-escort 伴飞为默认、Skill() 仅实测确认时允许；brainstorming headless 契约=方法学生效但交互动作跳过、审批上移父进程；[analysis-delegation:PASS|N/A]+analysis-delegation.json 登记；机制=references/analysis-delegation.md 类别→技能注册表 + Rule 59.2/59.3/21.6.5 互认，零新 config 键）
- Rule 127 收尾同步清理（Sync Cleanup，P0, 2026-12-04 task-posttask-cleanup-20261204；目标：方案切换残留执行期当轮处置+收尾期兜底复验，任务垃圾盘点清单可审查；机制=skills/sync-cleanup 四件套 + changes 段 type=switch 声明 + check-complete SYNC-CLEANUP GATE + 模板「同步」行 + 双 selftest；判废只 mv trash/，零新 config 键；mini/L0-lite warn 照跑）

## critical-rules-part07.md（18059B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule Rule Rule Rule

- Rule 128 格式契约权威源与加载面内联（Format Contract Spec，P0, 2026-12-05 task-format-contract-spec-20261205；目标：根治「门强制格式契约只在门正则里、模型加载技能时不可见→写出 SU1 变体被拒锁返工」；机制=spec/format-contracts.json 唯一权威源 + spec-contract.py sync/check（SKILL.md 源+install-stub.sh 薄壳两处 SPEC-INLINE 区段渲染嵌入，sha 锚防漂移）+ check-spec-contract.sh 挂链 + selftest-format-contract.sh SU1 负例回放；tier hard/advisory 分层，零改既有门 fail-closed 语义）
- Rule 129 git-baseline 簿记出口与 monotonic 权威源判定（Ledger Dispose，P0, 2026-12-05 task-gitbaseline-ledger-20261205；目标：根治「dispose 四态对执行期合法登记无出口——plan-state.json 权威源簿记与 .compact-recovery.md hook 快照在 diff --final 持续 unresolved，mini 档多轮登记后收尾形式不可达 PASS」（F9 判例）；机制=.compact-recovery.md 纳入 render 派生自动豁免 + plan-state.json monotonic 自动判定（jq 差集空=纯增改放行）+ dispose 新态 ledger（删除须点名真删过，双向校验防伪/漏点名）；mustkeep/diff --final 语义零削弱；守护=selftest-gitbaseline-ledger.sh）
- Rule 130 调研先行与来源等价（Research-First & Source Equivalence，P0, 2026-12-05 task-research-first-20261205；目标：网络调研从「占比审计」升级为「复用决策驱动」——先查现成方案避免造轮子；网络不可用/不适用时以可锚参考等价，禁因门缺陷误拒纯内仓任务；模板=执行引导器（区块标注规格/工具/skill 三要素，加载即引导）；机制=全模板「本地调研/网络调研」两块+三要素标注（130.1/130.1a 守卫检查项）+ F7 wheel-check enforce（130.2）+ F4 第三出口 PASS(in-repo-sufficient)（130.3）+ 参考等价 [unverified-reference]（130.4）；开放标签零内容写死；守护=selftest-research-footing-130.sh + scan-template-spec 检查项）
- Rule 131 主进程调研隔离与双阈值预算（P0, 2026-12-05 task-research-budget-gate-20261205；目标：调研/盘点/扫描类工作默认派低档模型子代理（general-researcher/web-search-agent），"简单调研"不豁免——主进程=大模型档，直做调研=数倍成本浪费+大输出直灌致上下文爆炸；主进程直做唯一豁免=单点查询：路径已知≤3文件单轮，须写豁免标志+findings 登记 [research-budget:N/A]+理由；双阈值口径 scan（Grep/Glob/WebSearch/WebFetch）≤3、非白名单 Read≤10，同任务累计判，禁拆分规避；机制=PreToolUse 阻断门+check-research-budget.sh（pretool/plan/receipt）+audit-context-bloat.sh（事后审计 warn）；判例锚 sess_2dddfbb0（2026-12-05，主进程直做简单调研，101 次 GLM-5.4 请求 6.4MB 上下文）；零新 config 键；与 Rule 126 互认，与 [context-pressure] 节拍提示正交分工）

## critical-rules-part08.md（13944B）
触发：本卷规则编号命中时；关键词：Rule Rule Rule Rule Rule Rule

- Rule 132 最小改动面方案优选门（方案对比卡）：纠正/缺陷修复路径强制多候选+最小改动面优选+跨层歧义报用户拍板；条款=part08 Rule 132，门=check-solution-card.sh，守护=selftest-solution-card.sh
- Rule 133 起效证明门（Effectiveness Gate，P0, 2026-12-06 task-effectiveness-gate-20261206；目标：根治「交付文档/指针齐全、VC 全 pass 即称完成，但真实执行链零消费、零起效」的虚假实现；机制=开放生效声明词表（起效|生效|消费|调用点|主动面|加载链|被.*消费|[eE]ffectiveness|replay，项目侧 scope_limits allow 追加）+ 三要件（生效声明/可回放命令/[effectiveness:replay] 时点证据）+ 六类不充分证据 + 独立门 check-effectiveness.sh（E1/E2、env 档位 enforce|warn|off、rc 0/1/2）+ 守护 selftest-effectiveness.sh；判例锚=sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04；与 Rule 113/115/132/131 及 check-vc-nonvacuous/84.x 互认，零双口径）

