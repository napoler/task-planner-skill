# 计划工作流细节 分卷 01（索引见 references/plan-workflow-details.md）

> 触发：查阅本卷工作流细节时；关键词：plan-workflow 细节



## 计划制作循环（完整细节，自 SKILL.md 迁入，2026-11-28 task-skill-fix-defs-20261128）

<!-- [2026-11-28 task-skill-fix-defs-20261128] What: 自 SKILL.md 逐字迁入计划制作循环完整细节；Why: SKILL.md 瘦身门控；主干保留于 SKILL.md，本节作按需加载细节。 -->

## 计划制作循环

> **[P0] 两段式修复拆分判定（D1' 分级全覆盖 + D5 阶段二启动，强制）**：收到实现/修复/优化类请求时先做拆分判定，**禁止跳过**。
> - **分级全覆盖（D1'）**：修复类请求（报错/改错/bug/回归/异常）= 阶段一快修表层 + 产出完整根因线索包 + 阶段二从底层根治；非修复类请求 = 阶段一产出可用结果并尽早**合并回 master**、**不阻塞**下游 + 阶段二独立同族风险/隐患排雷（无风险以 `N/A`+证据收口）。
> - **升档铁律**：修复类请求命中 L0/mini/trivial/L0-E，**一律先升 L1 standard 复核，再走两段式**；不得以轻量档豁免跳过拆分判定（本判定优先于 :98-107 豁免块）。
> - **阶段一**：快刀修表层、快速产出；VC 复验通过后**立即合并回 master**，让依赖该成果的下游任务不被阻塞。
> - **阶段二**：独立 task-id（建议 `<A-id>-rc`），新 worktree 从底层排查根因、全面排雷，确保不再犯同类错误；与阶段一解耦，阶段二失败不影响阶段一结果。
> - **双向 tag 登记**：阶段一计划登记 `rootcause-followup:<B-id>`；阶段二计划登记 `followup-of:<A-id>`（INDEX 与计划元数据同步）。**根因线索包机器标记契约**：阶段一须用 `python3 <skill>/scripts/planctl.py add --section findings` 把线索包登记为 `[rootcause-followup:PASS] 线索包已落盘` 字面标记（非修复类无风险用 `[rootcause-followup:N/A]` + 理由），`python3 <skill>/scripts/planctl.py render` 后自动写入 findings.md 供 rootcause 消费门校验；禁只登记 tag 不写标记（门读 findings 正文，不读索引 key）。
> - **阶段二启动四要素（D5）**：执行者=阶段一主进程；触发时点=阶段一合并回 master 完成且 VC 复验通过后同轮；命令=`git worktree add <项目根>/tmp/worktrees/<A-id>-rc -b wt/<A-id>-rc master`（`--base master`）；失败口径=派发失败/会话结束仅在 INDEX 与 tag 登记 `pending`（`followup-of:<A-id>`），**不改阶段一 outcome、不回滚**。

- [ ] [M] **初始化（哨兵机制）— 机械子动作**：跑脚本建目录/设 env/校验在位/清哨兵
  > `[2026-09-10 task-planrequired-race]` 哨兵会话私有化：SessionStart 写会话私有哨兵 `plans/.plan_required_side/<sidkey>.plan_required`（sidkey=uuid core）；legacy `<root>/.plan-required` 仅兼容读取
  <!-- [task-perf-default-mini 2026-11-24] What: 分级缺省=mini，去掉 trivial/纯文档主观闸门；Why: 用户裁决默认简单 SOP、升级依据=客观运行时间而非主观判断 -->
  - 运行 `node --experimental-strip-types scripts/session-catchup.ts` 检测中断恢复点；创建 `plans/{task-id}/`，运行 `bash scripts/init-session.sh "<任务名>"`（任务名=$1，渲染进产物；**分级缺省=mini**（task-perf-default-mini 2026-11-24：默认简单 SOP、不做主观判断；④排除 `TASK_TIER_EXCLUDE=1` 或显式 `TASK_PLAN_TIER=standard` / `TASK_AUTO_TIER=0` 才落 standard）；升档双判据（软阈值默认 15min，`TASK_PLANNER_TIER_UPGRADE_MINUTES` 可调，须联合步骤门：phase complete / findings/research 落盘 / delegations 非空；无信号时硬兜底默认 45min，`TASK_PLANNER_TIER_UPGRADE_HARD_MINUTES` 可调；至少完成调研后升档才有参考价值，2026-11-24/25 用户裁决）由 posttooluse hook 自动升级 standard 检查面）
  - **无 hook 工具位升档自查（task-tier-deadzone-fix-20261125）**：claude/cursor/opencode 位无 zcode 的 posttooluse tier hook（其 PostToolUse 挂 check-doc-sync.sh 零 tier 逻辑）——主进程在三时机自查升档：①Phase 翻转后 ②每 10 次工具调用（S3 节奏）③收尾回读前；判据同 hook 双判据（时长>15min ∧ 步骤门[phase complete ∨ findings/research 落盘 ∨ delegations 非空] ∨ >45min 硬兜底），命中即 `python3 <skill>/scripts/planctl.py set --field plan_tier --value standard` + render + Decisions 登记 +（mini 骨架先补 R/VC 区块）重 attest；`tier-upgrade-check.sh` 已随技能部署可手动跑（plain text 输出，幂等 per-plan）。本条款=hook 不可用时的文本兜底，非 hook 位升级责任在主进程，禁以「无 hook」为由永不升档
  - **模板检索前置**：init 前先 `bash scripts/template-catalog.sh list --json --scope all` 取清单再选 `template_type`；细则见 references/plan-workflow-details.md §命令速查与脚本索引。
  - **脚本侧渲染（tplrender）**：init 自动替机械占位符（6 变量+8 旧形态映射）；模型禁手修机械占位，仅填语义占位；细则见 references/plan-workflow-details.md §命令速查与脚本索引。
  - **auto-tier env 变量**：`TASK_AUTO_TIER=1`+体量 env（`TASK_EST_MINUTES/TASK_SCOPE_FILES/TASK_SCOPE_MODULES/TASK_SCOPE_FILE_LIST/TASK_EST_LINES/TASK_TIER_EXCLUDE`）；细则见 references/plan-workflow-details.md §命令速查与脚本索引。
  - **会话隔离指针**：活跃计划经 `resolve-plan-dir.sh [root] [sid]` 双参解析（side 指针优先于全局 fallback；残留由 `set-active-plan.sh gc` 清扫）；**上下文压缩恢复（2026-11-24 task-session-regression-20261124 / task-compact-skill-always）**：压缩后 SessionStart hook 注入 `[compact-recovery]`——技能正文 SKILL.md 全文**无条件注入**（`planctl.py recover-skill`，无在途计划也注入，因压缩会冲掉整个技能体系）；有在途计划时再附加任务核心状态（权威源 `plan-state.json` 经 `planctl.py recover`），以包内字段为准续做，禁仅凭摘要续做
  - **模板优先级**（init-session.sh 自动处理，三层）：**项目级 → 用户级 → 内置**；当前 Agent=ZCode 时优先项目 `<项目>/.zcode/plan-templates/` 与用户 `~/.zcode/plan-templates/`（`.claude/plan-templates/` 仅兼容探测）→ 兜底 `<platform-home>/skills/task-planner/templates/`。选型先分析任务再按该顺序扫描匹配；模板生成/派生须经调研前置并获用户明确审核授权后方可落盘（禁 silent 自动落盘；选型/生命周期权威源=卫星 `plan-template-kit`，Rule 16/34）
  → 模板检索与选型细则（按需加载）→ 详见 references/plan-workflow-details.md §template-catalog；触发：制作/审计计划需要模板选型细则、template-catalog 操作或 JSON 模板 SOP 时；关键词：模板选型 template-catalog 变体 render JSON
  - **验证**：7 文件在位（task_plan/findings/progress/notepad-learnings/verification/knowledge-brief/user-session-log，Rule 80）
  - **S1 同步**：`bash scripts/sync-todos.sh --json` → 每 Phase 一条原生 Todo；**禁止只建计划不建 Todo**
  - **进度产出基线登记（Rule 111）**：计划期登记 `📦 进度产出基线`，禁倒退清单随计划 attest 锁定（交付/合并/返工均不得就地删降替）
  - **检索排除清单纪律（Rule 112）**：任何检索前先读项目根 `RETRIEVAL_EXCLUDE.md` 并按「可排除/必须纳入」条件排除（跨调研/执行/回找多域，L0-T 文本锚；详见 `../../task-discipline/references/critical-rules-discipline-part13.md` Rule 112）；触发：执行检索前需确认排除清单或判定可排除/必须纳入边界时；关键词：检索排除 RETRIEVAL_EXCLUDE Rule112
  - **清除哨兵**：`node scripts/plan-created.cjs`（双清除 side+legacy）；哨兵存在期间 PreToolUse hook 拦截非 plans/ 路径 Write/Edit（exit 2）

  → 初始化委派细则（按需加载）→ 详见 references/plan-workflow-details.md §init-delegation；触发：计划初始化需委派 plan-writer、收窄主代理职责或处理计划期单写者边界时；关键词：初始化 委派 plan-writer 收据 单写者
  - **可选前置（历史经验）**：L1+ 新任务主题涉同类改造/既有机制扩展/曾犯错领域时，建议先 Skill("plan-history-recall") 产出 history-brief 再定方案；不强制，L0-T/mini 跳过

- [ ] [A] **初始化（哨兵机制）— 智能子动作**：体量分级判定与隔离决策
  - **冲突分析**：`bash scripts/check-conflicts.sh` → 结果+隔离决策写入 task_plan.md「🔀 隔离决策」（实现类默认首选 worktree；首动作委派子代理已起草时=复核/校正，不重写）
  → 冲突分析与隔离决策细则（按需加载）→ 详见 references/plan-workflow-details.md §conflict-isolation-options；触发：初始化判定 worktree 隔离或 Spec 模式路由、需要隔离选项思路时；关键词：隔离 worktree 冲突 Spec 路由

- [ ] [A] **计划独立审计门（D1 前强制 — audit-before-delivery，Rule 109）**：L1+ 计划在展示/授权前必须经独立子代理审计迭代达标，未经审计的产出禁交用户
  - **触发**：计划产出（主进程盘上复核 Rule 84.4 完成后）且智能子动作（冲突分析+隔离决策复核+Spec 判定）完成之后、本区块「[A] 计划确认」展示之前；B/C/D/E 类任何计划（再）展示/确认前同样过门，修订重审可用简版（仅审变更增量+上轮问题清单闭环）
  - **分档豁免（Rule 38.7 比例原则）**：L1+ 强制；mini/L0/trivial 类档位下仍需按实际改动类型判断——其中 **L0-E（零仓库受管变更且仅机械产物区/gitignore 区操作）** 可豁免审计门等轻量流程，但 **工作树隔离判定不因“trivial/L0”而绕过**：交付型 Markdown（小说/写作/长文档/多章节）或预计改动 >2 行/多文件 → 仍 **REQUIRED worktree**（详见 `references/worktree-isolation.md` §2，2026-11-27 用户裁决）；仅非交付型过程文档且 ≤2 行 trivial 可豁免。
  <!-- [task-perf-default-mini 2026-11-24] What: 审计收敛依据改挂脚本锚；Why: 与 critical-rules/plan-workflow-details 口径对齐，避免「不设上限」被误读为无刹车 -->
  - **审计体（独立上下文，只读）**：首选 critic（「审查计划/review 文档」触发在位）；不可用降级链=critic 失败→重试 1 次→decision-arbiter→general-purpose→AskUser（逐级留痕）；审计分歧→decision-arbiter（Rule 69.1）；修正执行=主进程驱动 Plan Writer 重派（22.4a/62.2 计划期单写者不变）；**审计轮次脚本刹车（2026-11-24 task-perf-default-mini）**：累计 2 轮 REJECTED 且无 APPROVED → planctl 写入打印 [audit-cap]，Agent 派发被 PreToolUse 拦截（decision-arbiter 例外），直到登记 [audit-converge]；「轮次不设上限」仅指有实质进展的迭代。96.7/109 门不变。
  → 计划独立审计门细则（按需加载）→ 详见 references/plan-workflow-details.md §audit-gate-details；触发：L1+ 计划进入 D1 前审计、判定 APPROVED/REJECTED 或处理审计无进展刹车时；关键词：审计 audit APPROVED REJECTED 刹车

- [ ] [A] **计划确认**
  - 展示 `task_plan.md`（Phase 列表+VC 表）给用户，附计划文件绝对路径+待审项清单+看点+动作（Rule 70 四要素）；**VC 每项须含可执行验证命令（Rule 84.1）**——验证域规则与 SOP 详见卫星 `verification-gate`（`Skill("verification-gate")`）；触发：计划确认前需核对 VC 可执行命令或查验验证域 SOP 时；关键词：计划确认 VC 验证门 verification-gate
  - **指令理解对齐（Rule 28.2.2）**：计划确认前须已完成/呈示 3-4 轮理解迭代草稿（原始指令→理解→思路与候选+歧义门控→大体方向，粗稿非定稿）以暴露方向供纠偏。**goal/目标迭代（28.8）优先覆盖**：明确或歧义/多候选均**禁止**向用户提问/列选项请求确认/等待回复，按推荐项或可逆安全默认静默自决并留痕后直接继续推进（歧义仅内收敛+登记假设）；同问禁复发；预算外硬门（28.9②）不停表——登记待授权清单后继续，收到续推指令按 28.9③-⑤ 幂等处理。**非 goal**：明确任务不因本模块新增停等确认（无歧义时提示可纠偏后继续），仅歧义/多候选(典型3-4)或关键范围不明时按选项确认（28.3）；silent/44.3 自动通过/mini 缺省 silent 场景按 28.2.2 降级留痕与推荐项自决，不做多轮阻塞。
  → 计划确认与指令对齐细则（按需加载）→ 详见 references/plan-workflow-details.md §plan-confirm-alignment；触发：计划确认前做指令理解对齐、交互模式判定或 goal 静默自治决策时；关键词：计划确认 对齐 交互模式 goal 自治
  - **交互模式（Rule 28）**：ask 模式在计划全文后口头复述大体执行思路（≤5 行，28.2.1）并登记 Decisions Made；silent 模式自动通过+交付附静默决策清单；解析优先级 env > 计划配置表 > config.json > 默认 ask；**goal/目标迭代语境强制自治（28.8）**：/goal 续推下选择/确认全静默按推荐项自治并留痕，禁止询问阻塞与同问重复，预算外硬门不停表——按 28.9② 登记待授权清单后继续；宿主 goal verifier 续推指令一律按 28.9③-⑤（差异归因一次→固定点应答），用户授权消息到达按 28.9⑦ 立即执行预案（D6 类项须逐项显式确认）（见 critical-rules-discipline 28.8/28.9/44.3/44.5）
  - **规则编号预留（Rule 20.6）**：新增 Rule 编号在计划声明 `new_rule: <NN>`；attest 自动查重登记（账本 `plans/.rule-reservations.jsonl`）
  <!-- [task-output-example-contract-20261125] What: 计划确认前核对 output_examples；Why: 防「声明输出格式却无样例」的表面专业实质不可用（Rule 113） -->
  - **输出示例契约核对（Rule 113/113.10）**：**第一动作=先向用户展示产出示例实物**（真实路径/可读代码块 + 同结构占位模板 + 审查命令与预期输出），再写条款/方案；权威形态见 `examples/json-template-upgrade/review.md`。产出计划前核对 `output_examples`——凡交付物声明输出格式（JSON/Markdown/表格/API 等）必须已有完整示例 + 同结构可复用模板，禁只写格式不给样例、禁仅标题 token；示例经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入并由 `python3 <skill>/scripts/planctl.py render` 派生到 task_plan.md 同名区块（模板见 `templates/variant/` 同名区块；mini/L0 极简档至少 1 条）；新计划锁定经 `attest-plan.sh [example-gate]` 拒缺/空/占位

- [ ] [M] **Poka-Yoke 前置检查**（`references/methodology.md` §R1/R2）：依赖文件存在/上 Phase 产物非空/必要配置在位；高风险 Phase（FMEA RPN>100）须登记预设兜底动作；不满足先修前置

  - **用户否决与禁令追踪（Rule 32）**：用户否决方案登记 notepad「🚫 被否决方案」段；复用前先查否决记录，禁静默改回。  <!-- [2026-11-28 FIX-2 R2 补迁] -->
  - **专业技能协同路由**：协同路由权威源=`plan-collab-router/references/skill-collaboration.md`；触发：任务涉及 comet/OpenSpec/superpowers/dynamic-workflows 协同路由时；关键词：skill-collaboration 协同路由。  <!-- [2026-11-28 FIX-2 R2 补迁（SKILL 瘦身迁移）] -->
  → 拆分模式库（按需加载）→ 详见 `../task-dispatch/references/split-pattern-library.md`；触发：计划期拆分 S-unit、选拆分模式或查粒度判据时；关键词：split-pattern-library 拆分模式 粒度 P1-P13  <!-- [2026-11-28 FIX-2 R2 补迁（SKILL 瘦身迁移）] -->
- [ ] [A] **思维方法论解构**（`references/methodology.md` T1-T5，指针）：计划期已按问题先行三问+5 Whys+结论先行附推导链完成解构，答案落 task_plan「核心问题定义」+findings.md；方案终裁（Rule 69.1 T1）≥2 候选难决→委派 decision-arbiter，不硬决不直接 AskUser
  → 思维方法论 T1-T5 细则（按需加载）→ 详见 references/plan-workflow-details.md §methodology-t1-t5；触发：计划期做问题解构、5 Whys、结论先行或方案终裁需要方法论支撑时；关键词：方法论 T1-T5 5Whys 解构 终裁

- [ ] [M] **共享内容追踪检查点（Rule 30）— 机械子动作**：命中则 `Skill("progress-tracker")` 建/用项目级账本（`.zcode/ledger/`），逐 target 认领登记+收尾 Todo；未命中 → Decisions Made 记不适用理由
- [ ] [A] **共享内容追踪检查点（Rule 30）— 智能子动作**：判定是否命中 30.1 识别条件（可枚举共享资源只认领一部分 / 同类任务 ≥3 次）
  → 共享内容追踪检查点细则（按需加载）→ 详见 references/plan-workflow-details.md §shared-tracker-options；触发：判定是否命中共享追踪条件、需要建立项目级账本或认领登记时；关键词：共享追踪 账本 progress-tracker 认领

- [ ] **Phase 执行循环（每 Phase 独立闭环）**
  1. [M] **开启 Phase**：`python3 <skill>/scripts/planctl.py phase-start --id P<n>` 后 `render`（task_plan.md=派生视图，禁手工 Edit）；**R 锚定复诵**（v168）：Read「🎯 用户需求原文」→ 经 `python3 <skill>/scripts/planctl.py add --section actions` 落盘 `- **R 锚定**：本 Phase 服务 R<n>「<一句话复述>」`（随 render 入 progress 视图）；与 Goal 或当前动作不符=先修计划再开工
  2. [M] **同步 Todo（S2）**：对应 todo→in_progress；步骤 1/2 必须紧邻执行
  2.5 [A] **委派检查点（Rule 25）**：Phase Executor≠主进程 → 立即按九字段模板逐 S-unit 派发子代理（路由表/粒度门/伴飞/返回校验/兜底详见卫星 `task-dispatch`）；触发：Phase Executor 非主进程需派发子代理或查派发路由/兜底时；关键词：委派 子代理 派发 路由 兜底。主进程只保留派发/回填三文件/验收 Read；无 Executor 字段=计划无效先回炉；禁止"先自己干再派"
     **使用点标注速查（Rule 104.2 就地版 — 默认执行体，偏离须 `[markup-exempt] 理由`）**：
  → 执行体使用点标注速查（按需加载）→ 详见 references/plan-workflow-details.md §execution-agent-quickref；触发：派发 Phase 前确认默认执行体、伴飞标注或 markup-exempt 豁免时；关键词：执行体 派发 标注 executor 豁免
  2.5b [A] **技能激活确认**（v168）：派发前 Read knowledge-brief.md §6 可用强化技能清单 → 择优伴飞激活并登记 Handoff（用户触发型技能仅提示不代激活）；**资料消费锚（task-resource-utilization-20261123）**：本节命中并复用 kb/findings 既有条目时，同轮 `python3 <skill>/scripts/planctl.py add --section knowledge_use --json '{"id":"KU<n>","phase":"<P>","source":"<kb:§N|findings锚>","purpose":"<消费点>"}'`（复用既有 section，零新字段/新门；未命中无需记）
  2.5c [A] **动作相关性三问**（v168）：新文件/新命令/新 S-unit 动手前过三问——① 服务本 Phase R 锚定？② 在 scope_files 内？③ 用户原话要求过？任一 No→记录不执行
  2.5d [A] **变更类型判定（Rule 74 三判门，P0）**：对既有文件/条目的每处变更，执行前必须判定变更类型（增量/替代/删除），答案登记 task_plan.md「📋 变更标注表」：
     - **增量（默认且优先）**：用户措辞含"补充/再加/还有/另外/同时"或语义为新增条目 → 只追加、既有条目逐字保留不动；"补充一些条目"类指令永远走本档，禁以"整合/去重/顺手重构/格式化"名义回写既有条目
     - **替代（禁默认，四条件全满足才可）**：① 既有内容被新证据或回归测试证伪，或已被用户明示否决/作废；② 替代范围完整覆盖旧场景；③ 替代前已 Read 旧内容全文；④ 替代后既有守护/selftest 全绿。缺任一 → 回落增量
     - **删除（最高门槛）**：必须取得用户逐项授权；未授权只可停用/标记，禁物理删除
  → 变更类型判定与合规门细则（按需加载）→ 详见 references/plan-workflow-details.md §change-type-compliance-gate；触发：对既有文件做增量/替代/删除判定或填写变更标注表合规四元组时；关键词：变更类型 增量 替代 删除 合规门
  2.5e [M] **Agent 失败会话级留痕（task-agent-failure-ledger-20261123，用户裁决）**：主进程每次 `Agent()` 调用**返回失败**（provider 限流/超时/UNKNOWN_ERROR/输出不可信被驳回等任何非成功返回）时，**紧邻一次** `bash <skill>/scripts/agent-failure-ledger.sh append <plan-dir> <sid> <agentType> "<失败原因>"`，把 `{ts, agentType, reason}` 追加到本任务 `.agent-failures/<sid>.jsonl`。
  → Agent 失败会话级留痕细则（按需加载）→ 详见 references/plan-workflow-details.md §agent-failure-ledger-details；触发：Agent 调用返回失败需要 append 留痕或交付时汇总失败台账时；关键词：Agent失败 留痕 ledger 失败台账
  3. [M] **执行 Phase 工作**（内嵌 3-File 落盘，Rule 19）：
     - **3a 子代理产出回填（19.1）**：每次子代理/调研 Skill 返回后**紧邻一次 `python3 <skill>/scripts/planctl.py add --section research`（结论摘要+证据路径）+ `render`**；回填完成才勾 Handoff `verify_done`（Read 产出+findings 双条件）；验收争议（Rule 69.1 T4）→ decision-arbiter 仲裁。**采集→消费闭环（task-resource-utilization-20261123）**：每条采集结论回填 research 时同轮补一条 `python3 <skill>/scripts/planctl.py add --section knowledge_use --json '{"id":"KU<n>","phase":"<P>","source":"<research锚>","purpose":"<下游消费点;未消费写「未消费 因__」>"}'`——把「查了却悄悄丢掉」变为「回填时显式声明去向」；purpose 留空或缺失视为该采集未闭环，收尾回读门（84.14）逐条核对。复用既有 section/schema/render（planctl.py knowledge_use），零新增脚本/门/hook。
     - **3b 2-Action Rule（Rule 3）**：每 config.json#max_view_browser_before_save（默认 2）次 view/browser/search 后写 findings.md；多模态内容立即转文字落盘
     - **3c 动作留痕**：关键动作随做随记 progress.md；错误**立即**写 Error Log（19.4）并同轮完成四步（v168：记错误原文→Rule 31.2 四问根因→纠正→复验回填，未完禁下一动作）；关键动作同步 `bash <skill>/scripts/ledger-append.sh <plan-dir> <event> <summary> [--phase N]`
     - **3d hook 响应**：`[plan-sync]`→按 `references/todo-sync.md` §4 协议回写；`[plan-compass]`（findings/progress 陈旧，Rule 19.7）→立即回填再继续
     - **3e 上下文卫生（Rule 29，细则→task-discipline）**：每 2 个 Phase 跑 `bash scripts/check-context-hygiene.sh`；工作文件整理在会话恢复/用户指令时运行
     - **3f 周期性三文件对照**（v168/R3）：每完成一个 S-unit（或每 10 次工具调用），Read task_plan Goal+Phase 状态与 progress 尾部对照；不符按 Rule 65.4 标 `[corrected]` 回错误步并一句话记 progress
  → Phase 上下文回想细则（按需加载）→ 详见 references/plan-workflow-details.md §phase-context-recall；触发：Phase 执行中做周期性三文件对照、回想目标或纠偏漂移时；关键词：上下文回想 三文件 对照 漂移 纠偏
  - **3h 双轮质检（Rule 103）**：子代理返回→核 checkpoint 自审段（103.2）→Read 产出（84.4）→派全新复检体（103.3，升档 103.4/简洁五要素 103.5）→复检回执落 checkpoint；多文件变更集附同步核对清单（103.6）。复检体全文回读被改文件并整体分析（103.3a 义务，2026-11-14 task-audit-fullreread-20261114）。
  - **3i 修改后复检（Rule 106）**：受管文档每次修改后回读校验跨字段不变量（106.1-106.4）；同文件 ≥2 次修改后全量回归（106.3）——细则→task-discipline Rule 106；结构文件插段另守 106.1a
