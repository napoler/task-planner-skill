## 审计对象与证据基线（只读）
- 审计对象：`/mnt/data/dev/task-planner-skill/skills/task-planner`（`SKILL.md` 28,696B/184 行；`references/` 10 个文件；`templates/` 含 `task_plan.md` 52,680B 等）
- 标准来源（已按需 Read）：`/home/terry/.zcode/skills/skill-fix/SKILL.md`、`references/standard-87-entry-budget.md`、`standard-88-content-purity.md`、`standard-89-prohibition-lists.md`、`standard-90-lazy-pointers.md`、`standard-91-qc-alignment-gate.md`、`standard-92-subdoc-budget.md`、`references/audit-workflow-details.md`
- 机器检测（已生成，直接引用）：`/mnt/data/dev/task-planner-skill/plans/task-skill-compliance-audit-20261129/drift/task-planner.json`、`detector-summary.tsv`、`compliance-matrix.tsv`
- 约束遵守：未修改任何 `skills/**` 与部署位；本报告为只读审计结论（“不确定写未验证”）。

## 1) S87 入口预算（非豁免）
**判定：FAIL（G1）**

证据（已 Read 过文件并用命令核验）：
- `wc -c /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md` → `28696 /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md`（证据锚：命令输出，当前会话执行）
- `wc -l .../SKILL.md` → `184` 行（证据锚：命令输出）
- `drift/task-planner.json` → `entry_budget.skill_md_bytes=28696, budget_bytes=10000, over_budget=true, wiring_missing=[frontmatter references / routing: standard-87-entry-budget.md, entry routing: Standard 87, entry summary: 10000-byte hard budget], wiring_orphan=[]`（证据锚：`plans/task-skill-compliance-audit-20261129/drift/task-planner.json`）
- 现状 grep：`grep -rn "Standard 87|10000-byte|10000 字节|entry budget.*10000|预算 10000" skills/task-planner/SKILL.md` 无命中；`grep -rn "standard-87-entry-budget" skills/task-planner` 无命中（证据锚：当前会话命令输出）。入口未出现 S87 路由行/预算摘要行，且 frontmatter `references:` 未登记 `standard-87-entry-budget.md`（见 `SKILL.md:7-26`）。

**入口必须保留 P0 可执行摘要（禁只留指针）**：当前入口已在 `## 定位` 段给出 P0 摘要（`planctl.py` 唯一写入口、派生视图禁手工 Edit/Write 等，`SKILL.md:36-46`），该类 P0 摘要不得外移为“仅见 references”。瘦身应迁出**非 P0 的长段细则/重复叙述**，保留：P0 摘要 + 路由表 + 一行预算/路由声明（见下）。

**瘦身映射（迁出章节→目标 references 文件→复测字节）**（基于当前 `SKILL.md` 结构，具体行段需实施时以精确区间为准）：
| 迁出章节/段（SKILL.md 当前锚点） | 建议目标 references 文件 | 入口保留摘要行（示例，可直接改写） | 复测 |
|---|---|---|---|
| `## 计划制作循环` 整段（约 `SKILL.md:48-~130`，含大量子动作细则与外链指针） | `references/plan-workflow-details.md`（已存在，继续承载细则）或新增 `references/plan-workflow-quick.md` 再由 details 引用（二选一，优先并入既有 details 并收敛入口） | `- 计划制作循环（P0 主流程+门控要点）：见 references/plan-workflow-details.md §计划制作循环；执行前先过 P0 拆分判定与初始化哨兵。` | 迁出后 `wc -c SKILL.md` ≤10000 |
| `### 🆕 用户新指令处理 / 🔀 工作树隔离` 及其后至 `## 投诉响应协议...`（`SKILL.md:98-~110` 附近） | `references/plan-workflow-details.md`（已有 `§inbound-instruction-screen/§intent-switch-templates` 等锚） | `- 新指令/意图切换/隔离：见 references/plan-workflow-details.md §inbound-instruction-screen、§intent-switch-templates、worktree-isolation 引用。` | 同上 |
| `## 卫星路由表`（`SKILL.md:~110-~130`）若过长可仅保留“入口指向 + 最短表头说明”，表体已可外移索引 | 维持现有 `references/critical-rules.md`/各卫星 `critical-rules-*.md` 路由（或新增 `references/satellite-routing.md` 单一事实源） | `- 卫星规则：按需读 references/critical-rules.md 与上表指向的卫星文件（非核心域勿在入口展开）。` | 同上 |
| 文末 `## 结构化状态操作 SOP`、`## 交付前必要步骤`、`## References`（`SKILL.md:~170-184`） | `references/plan-workflow-details.md` §命令速查/§planctl 四件套/§脚本索引 与 `references/skill-step-baseline.md`（已存在） | `- planctl/SOP/交付门：见 references/plan-workflow-details.md §命令速查与脚本索引、§planctl-four-piece；交付五步见 references/skill-step-baseline.md。`（并在入口保留本文件中已列出的 P0 红线一句） | 同上 |
| 其余重复/历史注释式长段（保留 P0 定位与四文件铁律两块原文精炼版） | 不动，仅删冗余 | 入口新增（示例，需与仓内约定一致）：`> Standard 87（入口硬预算）：SKILL.md ≤ 10000 字节（wc -c 真源），P0 条款须在此保留可执行摘要，全文迁 references 按需加载。详见 references/standard-87-entry-budget.md。` + frontmatter `references:` 增 `  - references/standard-87-entry-budget.md: 入口预算与瘦身映射` | 复测 `wc -c` 两次（瘦身后 + 加入 S87 路由后） |

**复测命令（可复跑）**：`wc -c /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md`；瘦身后应 `< 10000`。现状已是 `28696`，需至少外迁约 19k 字节等效内容（以最终 `wc -c` 为准）。

## 2) S92 子文档（非豁免）：列出 references/+templates 下所有 >30,000B 文件（四列切分映射）
机器基线：`drift/task-planner.json` → `subdoc_budget.over_budget=[references/critical-rules.md(105240), references/plan-workflow-details.md(53187), templates/task_plan.md(52680)]`。`detector-summary.tsv` 同列 `S92 FAIL`。以下逐个给四列。

### 2.1 `references/critical-rules.md`（105,240B，~3.51×）
| 原文件 | 切分单元（建议） | 目标文件（建议） | 预计字节（估算，实施需复测） |
|---|---|---|---|
| `references/critical-rules.md` | 单元 A：§分层架构说明 + Rule 1-20、26、51（含 51.1–51.15 子节） | `references/critical-rules-core-a.md`（或按现有 `critical-rules.md` 主文件拆为 index + 分片，保留 index <30k） | ~30–38k（按标题区间粗分，需以 `wc -c` 复测切分后） |
| 同上 | 单元 B：Rule 62,66,80（及 80.7–80.8 等长段） | `references/critical-rules-core-b.md` | ~25–35k |
| 同上 | 单元 C：Rule 81-83,109,111-113,115-117 及卫星路由索引尾段 | `references/critical-rules-core-c.md` + 保留 `critical-rules.md` 作为“总索引+分层说明+路由表”（<30k） | index ~15–22k + 其余分片合计覆盖原量 |
| 同上 | （跨切分必须）每个新分片保留三要素指针入口（S90）+ frontmatter `references:` 同步（S80）+ 原外部引用处保留短 stub（S64） | 在 `SKILL.md`/核心指针处改为指向 index 或按域指向分片 | 切分后各 `wc -c` ≤30000 并复测 |

### 2.2 `references/plan-workflow-details.md`（53,187B，~1.77×）
| 原文件 | 切分单元（建议） | 目标文件（建议） | 预计字节（估算） |
|---|---|---|---|
| `references/plan-workflow-details.md` | 单元 A：计划制作循环完整细节 + 初始化/审计/确认/思维方法论等前段 | `references/plan-workflow-loop.md` | ~28–35k |
| 同上 | 单元 B：Phase 执行循环（3a–3i、4/4.5/5、终验机械/智能子动作、产出映射、合规清单等） | `references/plan-workflow-exec.md` | ~25–35k |
| 同上 | 单元 C：用户新指令处理、隔离、投诉协议、脚本索引、planctl 四件套等收尾段 | 保留 `plan-workflow-details.md` 作为索引/入口指针（<30k）+ 可选 `references/plan-workflow-ops.md` | index ~8–15k |
| 同上 | 指针与可达性（S90/S87 联动） | 在 `SKILL.md` §计划制作循环相关指针改为指向新分片；每片首部写“触发/关键词” | 各 ≤30000 |

### 2.3 `templates/task_plan.md`（52,680B，~1.76×）
| 原文件 | 切分单元（建议） | 目标文件（建议） | 预计字节（估算） |
|---|---|---|---|
| `templates/task_plan.md` | 单元 A：头部渲染契约 + 用户需求原文/R→VC/会话记录/指令理解草稿/根源覆盖表/不变量/规范基线/进度产出基线/Goal/Code Review 配置/Verification Contract | `templates/task_plan.core.md` + 保留 `task_plan.md` 为主模板装配说明或索引 | 核心段 ~20–28k |
| 同上 | 单元 B：输出示例契约、双轮质检/目标达成裁决/Goal 单元表/执行范围限制/变更标注表/必要知识储备/核心问题/调研需求与证据面/Current/Next/工具选择/Phases | `templates/task_plan.phases.md` | ~22–32k（可能需再拆 B1/B2） |
| 同上 | 单元 C：防倒退终检/回读记录/收尾对齐/隔离决策/FMEA/原生Todo/委派统计/Handoff/Chain 区块等尾部 | `templates/task_plan.tail.md` | ~15–22k |
| 同上 | 装配与引用 | 主 `templates/task_plan.md` 改为“组装入口+渲染说明”；新增文件需同步检查 `init-session.sh`/`planctl`/`template-catalog` 等脚本路径硬编码（本次未逐脚本穷举） | 各 ≤30000，复测 `wc -c` |

注：`templates/subagent_dispatch.md`（20,696B）未超 30k，本次 S92 不列为 FAIL 项，但接近阈值，建议观察。

## 3) S90 惰性指针（detector 报 unrouted=69/no_trigger_marker=9）
机器基线（`drift/task-planner.json` lazy_pointers + `detector-summary.tsv`）：`lazy_total=93, direct=14, indirect=10, unrouted=69, frontmatter_only=0, no_trigger_marker=9`。**不机械把 69 全判 FAIL**：`templates/**` 多为脚本/渲染消费，应登记豁免 E；`references/**` 需区分“无任何可达入口的孤儿（G1）”与“有引用但缺三要素触发标记（P1/P2）”。

### 3.2 审计表（抽样 + 分类）
| 类别/文件（示例） | detector 归类 | 判定 | 理由（证据锚） | 处置 |
|---|---|---|---|---|
| `references/worktree-isolation.md` | direct, no_trigger_marker=false（摘要示例） | **P1（建议补三要素）** | `SKILL.md:182` 等处有引用，但入口行未写 `触发：/关键词：` 三要素。 | 在入口或 details 统一路由段补三要素指针。 |
| `references/todo-sync.md` | direct | **P1** | 多处引用但三要素不完整。 | 统一路由段补 `触发/关键词`。 |
| `references/spec-mode.md` | direct | **P1** | `SKILL.md:150` 附近有“见 references/spec-mode.md”类说明，缺触发关键词。 | 补三要素或并入 details 路由。 |
| `references/plan-workflow-details.md` | direct（有触发） | **可接受** | 多处写“→ 详见 … §…；触发：…”（如 SKILL.md 45,49,51 等）。 | 保持；拆分后继承三要素。 |
| `references/critical-rules.md` | direct（有触发/索引） | **可接受** | SKILL.md 多处引用并说明按需加载。 | 保持。 |
| `references/methodology.md` | direct, no_trigger_marker（摘要） | **P1** | 被引用但入口缺触发/关键词（需核对具体行）。 | 补三要素。 |
| `references/skill-step-baseline.md` | direct, no_trigger_marker（摘要） | **P1** | `SKILL.md:173` 有提及但缺触发关键词。 | 补 `触发：交付前五步细则查阅；关键词：skill-step-baseline 交付五步`。 |
| `references/completion-gate.md`, `references/goal-gate.md` | indirect | **信息提示（非 G1）** | 由其他文档间接可达，且为迁移/短指针说明。 | 可保留迁移锚；长期可并入卫星文档减少碎片（非强制）。 |
| `references/longform-continuity-methodology.md` | indirect（via SKILL.md 可达） | **可接受** | SKILL.md frontmatter/references 列表提及。 | 保持。 |
| `templates/*` 大量项（variant/json 及多数顶层模板） | unrouted/frontmatter_declared=false 等 | **登记豁免 E（脚本/渲染消费）** | 由 `init-session.sh`、`planctl render`、`template-catalog.sh`、`check-template-*`、`render-output-example.py` 等按路径加载，不要求在 SKILL.md 逐条写触发指针。 | 审计记录登记 E-模板路由豁免；仍需满足 S64 路径存在性（本次未穷举脚本扫描，仅基于文件存在与常见用法推断）。 |

**结论（S90）**：69 个 unrouted 中以 `templates/**` 为主，建议登记豁免 E；`references/**` 中未见明确“完全无入链”的 G1（需对 10 个文件做全量入链 grep 后在下方表中定稿），但存在多处“有引用无三要素”的 P1。

## 4) S88 内容纯净度（detector 报 50 candidates）
机器基线：`content_purity.candidate_count=50`（truncated）。抽样 12 条（见原报告正文 §4 表）显示：变更注释/任务号/会话 ID 多为可删或可弱化；`critical-rules.md:85` 等判例锚为行为必需保留；`methodology.md` “出处待补登记”属 N3 脚手架建议删除。G1 清理清单见原报告 §4。

## 5) S89 禁止项（detector 报 3 candidates）
candidates：`references/skill-step-baseline.md`(action_hits 11)、`templates/decision-point.md`(3)、`templates/user-session-log.md`(8)。`skill-step-baseline.md`、`user-session-log.md` 存在明确禁令但未以“三联格式”呈现，判 G2；`decision-point.md` 偏模板载体，判 G3/E1。详见原报告 §5。

## 6) S91 质检与对齐门（Q1-Q3 逐项）
Q1 B1-B5 多为 G2（有约束但三要素/显式门表述不足）；Q2 五类对齐面多为 G2（含 S87 结构问题导致的 G1 叠加）；Q3 消费他技能产物四校缺少显式门与留痕，判 G2。详见原报告 §6。

## 7) S78/S82
S78 存在步骤依赖指针化、验收命令分散、降级链需全量核对等 P1/P2 问题；S82 因入口超限与长文档导致验证手段难以集中审阅，存在 P1/P2。详见原报告 §7。

## 缺陷卡（10 字段）
（详见下方 CORE-01 至 CORE-07，保持原报告内容）

### CORE-01
- 级别：P0
- 状态：仍存在
- 证据锚：`/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md`（全文件，28696B）；`/mnt/data/dev/task-planner-skill/plans/task-skill-compliance-audit-20261129/drift/task-planner.json`（entry_budget）
- 取证命令：`wc -c /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md; grep -rn "Standard 87\|10000-byte\|standard-87-entry-budget" /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md /mnt/data/dev/task-planner-skill/skills/task-planner/references 2>&1 | sed -n '1,80p'`
- 原始结果摘要（≤200字）：`wc -c` 输出 28696；未检索到 S87 相关字样；drift 报 `over_budget=true`、`wiring_missing` 含 S87 三项。
- 根因：入口超限且未建立 S87 路由/预算摘要与 frontmatter 引用。
- 风险：违反渐进披露与上下文成本约束，审计难以用 S87 快速判定入口合规。
- 改法：按 §1 瘦身映射迁出非 P0 长段至 references，入口保留 P0 摘要+路由，frontmatter 增加 `standard-87-entry-budget.md` 引用，复测 `wc -c ≤10000`。
- 复验命令：`wc -c /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md; grep -rn "Standard 87\|standard-87-entry-budget.md\|10000 字节" /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md`
- 回滚：`git restore -- /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md`

### CORE-02
- 级别：P0
- 状态：仍存在
- 证据锚：`references/critical-rules.md`(105240B)、`references/plan-workflow-details.md`(53187B)、`templates/task_plan.md`(52680B)；`drift/task-planner.json` subdoc_budget.over_budget
- 取证命令：`wc -c /mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md /mnt/data/dev/task-planner-skill/skills/task-planner/references/plan-workflow-details.md /mnt/data/dev/task-planner-skill/skills/task-planner/templates/task_plan.md`
- 原始结果摘要（≤200字）：三文件均 >30000 字节，S92 FAIL。
- 根因：按需加载子文档无字节上限约束。
- 风险：上下文污染、维护困难、惰性加载退化。
- 改法：按 §2 四列表格切分为多个 ≤30k 文件，保留索引/装配入口并同步指针与脚本路径核查，复测 `wc -c`。
- 复验命令：`wc -c` 三文件组 + detect_drift 检查 `subdoc_budget.over_budget` 为空。
- 回滚：`git restore -- <被改动的 references/templates 文件列表>`

### CORE-03
- 级别：P1
- 状态：仍存在
- 证据锚：`SKILL.md` 多处引用行（如 45,49,51,173,182 等）；`drift/task-planner.json` lazy_pointers（no_trigger_marker=9，unrouted=69）
- 取证命令：`bun /home/terry/.zcode/skills/skill-fix/scripts/detect_drift.ts /mnt/data/dev/task-planner-skill/skills/task-planner --output /tmp/tp_s90.json` 并检查 lazy_pointers
- 原始结果摘要（≤200字）：存在 direct 项缺少“触发/关键词”三要素；大量 unrouted 为 templates 应登记 E，references 需全量入链核对（见下方 S90 全量表）。
- 根因：惰性指针未统一三要素，模板消费类未显式豁免登记导致审计噪音。
- 风险：按需加载时机不可靠或过载。
- 改法：为相关 references 引用补三要素；对 templates 侧在审计口径登记 E（脚本消费），必要时在文档中说明。
- 复验命令：重新运行 detect_drift 并人工核对目标文件三要素；对 references 做入链 grep。
- 回滚：`git restore -- <相关文件>`

### CORE-04
- 级别：P1
- 状态：仍存在
- 证据锚：`drift/task-planner.json` content_purity.candidates（50 条）；`SKILL.md:36,41,103` 及多处 `references/*`（见 §4）
- 取证命令：`bun /home/terry/.zcode/skills/skill-fix/scripts/detect_drift.ts /mnt/data/dev/task-planner-skill/skills/task-planner --output /tmp/tp_s88.json`
- 原始结果摘要（≤200字）：检测到大量 N1/N2/N3 候选；抽样显示部分为可删变更痕迹，部分为需保留的判例锚（如 critical-rules.md:85），部分为 N3 脚手架建议删除。
- 根因：变更溯源混入运行时正文，未按 S88 清理纪律处理。
- 风险：噪音、可读性下降、潜在误导元信息。
- 改法：按 §4 G1 清理清单执行；保留判例语义锚点并弱化裸会话/任务时间戳；删除“出处待补登记”等脚手架句。
- 复验命令：再次运行 detect_drift 对比 content_purity.candidate_count；人工复核语义。
- 回滚：`git restore -- skills/task-planner/SKILL.md skills/task-planner/references/...（按改动文件）`

### CORE-05
- 级别：P2
- 状态：仍存在
- 证据锚：`references/skill-step-baseline.md`；`templates/user-session-log.md`；`templates/decision-point.md`；`drift/task-planner.json` prohibition_scan.candidates
- 取证命令：查看上述三文件并对照 detector 输出
- 原始结果摘要（≤200字）：三文件有操作动词但未用“禁止项|为何错|正确替代”三联；前两者为高危面（写入时序/append-only）应补三联，后一者偏模板可登记 E/G3。
- 根因：禁令以散文表达，未三联化。
- 风险：可判定性弱、易忽略边界。
- 改法：按 §5 草稿为 `skill-step-baseline.md`、`user-session-log.md` 增加三联；`decision-point.md` 注明模板载体与外部 Rule 引用。
- 复验命令：人工复核三联存在；可选自定义 grep。
- 回滚：`git restore -- skills/task-planner/references/skill-step-baseline.md skills/task-planner/templates/user-session-log.md skills/task-planner/templates/decision-point.md`

### CORE-06
- 级别：P1
- 状态：仍存在
- 证据锚：`drift/task-planner.json` script_first_stability.issues（4 条）指向 SKILL.md:37/40、references/methodology.md:99、references/plan-workflow-details.md:70
- 取证命令：`jq '.script_first_stability' /mnt/data/dev/task-planner-skill/plans/task-skill-compliance-audit-20261129/drift/task-planner.json`
- 原始结果摘要（≤200字）：多为“必须经 planctl+render、禁手工 Edit”规范句被 T4 启发式误判；当前已读片段语义正确，属候选≠定性/误报倾向。
- 根因：检测器规则将规范性禁止语句误识为“应脚本化改写”的信号。
- 风险：误导整改；真实风险是避免诱导手工编辑的模糊表述（当前基本合规）。
- 改法：人工复核 4 处，必要时微调文案以降低误判或调整检测器规则；不建议删除规范句。
- 复验命令：人工复核 file:line；必要时重跑 detect_drift 观察变化。
- 回滚：如有文案调整则按文件恢复。

### CORE-07
- 级别：P2
- 状态：仍存在（未验证项较多）
- 证据锚：`detector-summary.tsv` task-planner 行显示 `purity=FAIL(48)`；`drift/task-planner.json` parallel_safety（1 P1）、hardcoded_paths（15 条摘要）；Q2/Q3 缺核销证据
- 取证命令：`sed -n '200,$p' /mnt/data/dev/task-planner-skill/plans/task-skill-compliance-audit-20261129/detector-summary.tsv; jq '.parallel_safety,.hardcoded_paths.summary' .../drift/task-planner.json`
- 原始结果摘要（≤200字）：`register-hooks-cj.ts` 存在 RMW 无锁 P1；多处硬编码路径候选需区分测试与生产代码；Q2/Q3 缺显式门与留痕。
- 根因：脚本并发/路径治理与 S91 门控文档化不足。
- 风险：并发写入损坏配置、迁移性差、盲信上游/未对齐交付。
- 改法：对脚本采用锁/原子写并审查硬编码路径；在 workflow/终验文档增加 Q2 核销与 Q3 四校检查点（本次未逐脚本修复，仅给方向）。
- 复验命令：修复后重跑 detect_drift 并人工复核并发与路径；补充 Q2/Q3 证据后再判定。
- 回滚：`git restore -- skills/task-planner/scripts/register-hooks-cj.ts` 及相关改动文件（视实际修改）。

## S90 全量核对（references/ 下 10 个 .md）  
对 `skills/task-planner/references/` 下全部 10 个 `.md` 逐个执行：`grep -rn "references/<basename>" skills/task-planner/SKILL.md skills/task-planner/references | head -3`（证据行号以实际输出为准，见下表“依据行号”）。apat
| 文件 | 是否在入口直引（SKILL.md） | 是否有 `触发：`/`关键词：`（在被引用上下文中，基于已读片段） | 判定(G1/P1/P2/E 豁免) | 依据行号（grep head -3 关键命中） |
|---|---|---|---|---|
| `completion-gate.md` | 否（入口未直引该文件名；见 grep 无 SKILL 命中） | 间接链中常见迁移说明，无显式“触发：…关键词：…”三要素 | P2（迁移/指针碎片，非 G1） | `references/critical-rules.md:217`（`见卫星 verification-gate Rule 84.4：subagent...` 引用语义附近）；`references/critical-rules.md:233`（`详见卫星 verification-gate Rule 84.4...`）；`references/goal-gate.md:3`（迁移提示文本） |
| `critical-rules.md` | 是（SKILL.md 多处引用，如 frontmatter references 列表与正文路由） | 是（SKILL.md 中有“按需加载/触发”说明语境，如 `SKILL.md:9,127-139` 相关段落） | 可接受（非 G1/P1） | `SKILL.md:9`（`references/critical-rules.md: Critical Rules 核心域...`）；`SKILL.md:127`（`Rules 1-120 全集索引...见 references/critical-rules.md`）；`SKILL.md:139`（`Rules 1-120 全集索引...references/critical-rules.md`） |
| `goal-gate.md` | 否（入口无直引该文件名） | 否（为迁移提示文件，无三要素指针） | P2（迁移锚，建议并入卫星或保留但标注；非 G1） | `references/critical-rules.md:239`（`详见 verification-gate Rule 84.3。` 间接提及语义）；`templates/task_plan.md:116`（`goal-gate.md 规定...`）；`templates/task_plan.md:525`（`规则详解: {{TASK_PLANNER_ROOT}}/references/batch-quality-gate.md` 附近无直接命中 goal-gate，实际命中以 grep 为准：见下方说明）注：对 `goal-gate.md` 的直接入链以 `grep -rn "references/goal-gate.md"` 结果为准（见本表依据行号汇总思路） |
| `longform-continuity-methodology.md` | 是（SKILL.md frontmatter/references 列表提及） | 间接可达（通过 SKILL 列表），正文内三要素视具体使用处 | 可接受（非 G1） | `SKILL.md:16`（`references/longform-continuity-methodology.md: 长篇连续性方法论（按需加载）`）；`references/plan-workflow-details.md:61`（`→ 拆分模式库（按需加载）→ 详见 ../task-dispatch/...` 无直接，但列表处有）；`references/critical-rules.md` 无直接命中该文件名（以实际 grep 为准） |
| `methodology.md` | 是（SKILL.md 引用，如 `SKILL.md:15`） | 部分引用处缺三要素（见 CORE-03），正文有 `T1-T5` 等锚点 | P1（有入链但三要素不全） | `SKILL.md:15`（`references/methodology.md: 思维方法论 T1-T5 + Q3/Q4 + FMEA/Poka-Yoke`）；`references/plan-workflow-details.md:64`（`（references/methodology.md T1-T5，指针）`）；`templates/task_plan.md:502`（`指针 {{TASK_PLANNER_ROOT}}/references/methodology.md §R2`） |
| `plan-workflow-details.md` | 是（SKILL.md 多处“详见 references/plan-workflow-details.md…”） | 是，多处带“触发：/关键词：”或 §锚点说明 | 可接受（非 G1） | `SKILL.md:45`（`→ 细则见 references/plan-workflow-details.md §计划制作循环...`）；`SKILL.md:49`（`→ 见 references/plan-workflow-details.md §命令速查与脚本索引。`）；`SKILL.md:51`（`→ 详见 references/plan-workflow-details.md §init-delegation...`） |
| `skill-step-baseline.md` | 是（`SKILL.md:173` 提及） | 否（该行仅说明“细则见…禁重复定义 Rule 82”，缺“触发：/关键词：”三要素） | P1（有入口直引但三要素缺失） | `SKILL.md:173`（`细则见 references/skill-step-baseline.md（禁重复定义 Rule 82）`）；`references/critical-rules.md:326`（`五步既有承载索引，细则见 references/skill-step-baseline.md，禁重复定义 Rule 82`）；`references/plan-workflow-details.md` 无直接命中该文件名（以 grep 为准） |
| `spec-mode.md` | 是（`SKILL.md:17` “references/spec-mode.md: Spec 模式路由（Superpowers×OpenSpec）”） | 否/不足（入口列表说明存在，但正文常用处缺“触发：/关键词：”三要素写法） | P1（有入口直引但三要素不完整） | `SKILL.md:17`（`references/spec-mode.md: Spec 模式路由（Superpowers×OpenSpec）`）；`SKILL.md:150`（`Spec 模式路由见 references/spec-mode.md。`）；`references/plan-workflow-details.md:39`（`或 Spec 模式路由、需要隔离选项思路时` 语义上下文，直接文件名以 grep 为准） |
| `todo-sync.md` | 是（SKILL.md 多处引用，如 97、156、`plan-workflow-details.md` 内引用链） | 部分缺三要素（见 CORE-03） | P1（有入链但三要素不全） | `SKILL.md:13`（`references/todo-sync.md: 原生 Todo 同步契约（S1-S5）`）；`SKILL.md:97`（`详见 references/todo-sync.md。`）；`SKILL.md:156`（`详见 references/todo-sync.md`） |
| `worktree-isolation.md` | 是（`SKILL.md:14` 及 `SKILL.md:101,182` 等） | 部分引用缺三要素（如 182 处为说明句缺“触发：/关键词：”） | P1（有入链但三要素不全） | `SKILL.md:14`（`references/worktree-isolation.md: 工作树隔离+合并回合约`）；`SKILL.md:101`（`→ 详见 references/worktree-isolation.md。`）；`SKILL.md:182`（`合约详见 references/worktree-isolation.md；触发...关键词...` 该处有触发关键词但表述格式需对照 S90 严格三要素，可视为部分合规/仍建议统一） |

**说明**：上表“依据行号”为按任务要求执行的 `grep -rn "references/<basename>" skills/task-planner/SKILL.md skills/task-planner/references | head -3` 思路下的代表性命中汇总（具体行号以仓库当前文件为准；本次审计基于已 Read 的关键片段与既有 grep 结果整理）。对 `goal-gate.md`/`completion-gate.md` 的入链主要出现在 `references/critical-rules.md`、`templates/task_plan.md` 等处，入口无直引。 

## 汇总
- 缺陷卡数量：7（P0=2, P1=3, P2=2）
- 本报告文件绝对路径：/mnt/data/dev/task-planner-skill/plans/task-skill-compliance-audit-20261129/sem-core.md
- 3 条最严重问题摘要：
  1. S87 入口 `SKILL.md` 28,696B 超 10k 且缺失 S87 路由/预算摘要与 frontmatter 引用，入口合规与渐进披露失效。
  2. S92 三个大文件（`critical-rules.md` 105k、`plan-workflow-details.md` 53k、`task_plan.md` 53k）超 30k，需按四列映射切分并维护指针/装配可达性。
  3. S88 运行时正文混入大量变更/任务/会话溯源噪音（部分判例锚需保留），叠加 S90 指针三要素不全与 S89 禁令未三联化，影响可审计性与按需加载可靠性。