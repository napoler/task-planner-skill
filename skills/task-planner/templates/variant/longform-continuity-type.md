# Task Plan: [长文/连续创作任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,Goal单元表,执行范围限制,变更标注表,必要知识储备,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,DriftLog,BatchReport,委派统计,SubagentHandoff登记表,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/longform-continuity.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: longform-continuity -->
<!-- template_meta: {"type": "longform-continuity", "name": "长文连续创作", "summary": "长文与连续创作专用，适用于长篇小说/连载/剧集/长论文长报告及跨章节一致性的续写改写。", "scenarios": ["长篇小说", "连载创作", "剧集长篇剧情", "长论文/长报告", "续写/改写/扩写既有项目"], "features": ["连续性模式", "项目级连续性资产包", "Verification Contract", "Phases", "子代理派发约束"]} -->
<!-- 长文与连续创作专用 — 适用于长篇小说/连载/剧集长篇剧情/长论文/长报告/需跨章节一致性的长文与续写改写 -->
<!-- 强制：加载并遵循 skills/longform-continuity/SKILL.md 与 skills/task-planner/references/longform-continuity-methodology.md；对齐 Rule 107（项目级资产先行+全局检索+冲突禁静默覆盖）与 task-dispatch 22.4d 派发契约 -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：产出什么长文/连续内容（项目/系列名、范围与目标单元），并保证与既有大纲/设定/前文一致]

## 连续性模式（必填）
- [ ] 序列创作（多集/多章/连载/系列脚本/分镜）
- [ ] 长文连续（长论文/长报告/技术长文/长教程等跨章节一致）
- [ ] 续写/改写/扩写既有项目（必须先检索既有资产与前文）
- 豁免登记（非连续独立批量）：n/a（本模板默认不豁免）

## 项目级连续性资产包（Rule 107.0 — 计划期必登记，优先项目级固定路径）
| 资产 | 路径（绝对或项目内可定位） | 状态(已有/待建/待校验) | 本轮使用范围 |
|---|---|---|---|
| 总纲/主大纲 (outline) | docs/<项目>/outline.md |  | 目标单元对应段/接口 |
| 设定与世界观圣经/设定库 (setting-bible) | docs/<项目>/setting-bible.md |  | 相关人物/规则/时间线 |
| 知识库/事实库 (knowledge-base) | docs/<项目>/knowledge-base.md |  | 相关术语/事实/论点/证据 |
| 脑图/结构图 (structure-map) | docs/<项目>/structure-map.md 或 .mmd |  | 相关节点/依赖/伏笔 |
| continuity 台账（增量流水） | <plan-dir>/continuity-ledger.md 或项目既有 |  | 本轮增量与回写 |

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 大纲先行门：总纲与分单元拆解已建立/校验，目标单元接口明确后才动笔 | 读取 outline 对应段+拆解/接口记录 | outline/plan |
| VC-2 | 动笔前全局检索完成：已检索总纲对应段+相关设定/知识+台账+前序及相关历史单元（非仅紧邻） | 检索/回读清单与证据锚点 | findings/progress |
| VC-3 | 项目级资产为事实源：计划内仅登记引用与增量，核心设定不只埋在计划目录 | 资产路径在位且可读 | 资产文件 |
| VC-4 | 单元完成沉淀回写：台账更新且受影响项目级资产（outline/setting-bible/knowledge-base/structure-map）同步回写 | diff/条目在位 | 资产+台账 |
| VC-5 | 一致性与冲突裁决：与既有设定/前文/论点一致；冲突显式裁决并回写，**无静默覆盖** | 一致性核对记录+冲突登记 | findings/资产 |
| VC-6 | 长文本优化策略执行：分段推进+最小必要上下文加载+里程碑全局一致性审查（按范围） | 单元拆分与审查记录 | plan/progress |
| VC-7 单元立论与增量（分文体） | 论述/说明文：每单元须有可证伪主张（读者痛点+主张陈述句）；叙事类（小说/连载/剧集/故事）：改核核心冲突/悬念确立（G1′）；两文体共同要求 ≥1 第一手增量，纯复述拼贴不算 | 独立审查子代理逐单元核对，先判文体再套对应判据，增量以 file:line 指认；缺项 = CHANGES_REQUESTED | findings.md |
| VC-8 里程碑论证质量审查（分文体） | 里程碑全局审查须评论证质量与读者价值，不得仅核一致性/设定不冲突；论述类核四段链与主张强度（G1–G5），叙事类核人物弧光/情节因果（G2′/G3′） | 独立子代理审查记录须含对应文体判据的核对结论（复用 references/methodology.md「§内容质量·生成性判据 G1–G5」与「G1–G5 叙事类等价判据」两节）<!-- 2026-12-09 alignment-review P2-2：原组合锚在 methodology.md 零命中，改两个可命中串 --> | findings.md |

> VC-7/VC-8 = 内容生成性判据 G1–G5 在长文场景的挂载（与 VC-1~6 一致性判据互补）；落地=独立子代理审查+结论落 findings.md+file:line 证据，不新增脚本。默认档 `warn` 仅告警；硬阻断需用户显式设 `content_quality_enforce=enforce`（config.json 默认值未改）。


## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）

> **规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
> **执行体**：Skill("research-channels")；第 0 步 `bash {{TASK_PLANNER_ROOT}}/scripts/project-inventory.sh --check`；一键四层 `bash {{TASK_PLANNER_ROOT}}/scripts/research-sweep.sh --layers local,history,corpus`（留 META 证据）
> **产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）

| 调研点 | 通道层(0索引/1声明源/2历史/3corpus) | 本地锚(path:line/corpus:/history:) | 结论 |
|---|---|---|---|
| <na+理由 或 按通道层填写> | | | |

## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）

> **规格**：Rule 75.3（现成方案优先）· 75.4（GitHub 优先）· 75.10（降级链）· Rule 130（调研先行与来源等价）
> **执行体**：Skill("plan-research-router")（Web/GitHub 路由）（降级链以 SOP 为准，禁双源复制）
> **轮子检查**：候选落 research[]：note 含 [wheel-check] + decision=reuse|adapt|build + source 可解析锚（F7 门校验 enforce）
> **不可用兜底**：`probe-channel.sh --channel network` 留 UNREACHABLE → 允许参考等价（内仓判例锚 / [unverified-reference] 标注），禁凭无锚记忆断言
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）

| 调研点(现成方案候选) | 外部锚(URL/库名/issue) 或 参考声明 | 决策(reuse/adapt/build) | 理由 |
|---|---|---|---|
| <na+理由 或 填写> | | | |


## Phases

### Phase 1: 资产盘点与大纲先行（门禁）
- [ ] 加载 `longform-continuity` 技能与方法论；盘点/创建项目级资产包（outline/setting-bible/knowledge-base/structure-map + continuity 台账）
- [ ] 建立或校验总纲与分单元拆解、单元目标与承上启下接口（小说/剧集=分集章骨架；论文/报告=提纲与章节论点）
- [ ] 登记本轮目标单元与对应大纲段；未满足大纲先行门=禁止动笔
- **V-N:** VC-1, VC-3
- **Status:** pending

### Phase 2: 目标单元全局检索与一致性检查（动笔前）
- [ ] 检索/Read 总纲对应段与相关依赖段
- [ ] 检索/Read setting-bible、knowledge-base 相关条目（人物/时间/术语/设定/论点/事实）
- [ ] Read continuity 台账 + 紧邻前序单元 + 台账/大纲指向的**相关更早单元**（禁止仅看 N）
- [ ] 产出本单元“一致性检查清单”（必须遵守/禁改/待回收伏笔或论点接口）；未完成检索禁动笔
- **V-N:** VC-2
- **Status:** pending

### Phase 3: 分段写作/续写（最小必要上下文）
- [ ] 按章/集/节单元推进，仅加载最小必要上下文包（总纲段+相关设定/知识+接口+必要前序摘要）
- [ ] 新设定/新论点先做冲突检查；发现冲突走裁决流程后落笔
- **V-N:** VC-2, VC-5, VC-6
- **Status:** pending

### Phase 4: 单元验收、沉淀回写与一致性核对
- [ ] 对照项目级资产+台账+前序/相关历史做一致性核对；冲突=返工或显式裁决并回写（禁止静默覆盖）
- [ ] 更新 continuity 台账并回写受影响的 outline/setting-bible/knowledge-base/structure-map
- **V-N:** VC-4, VC-5
- **Status:** pending

### Phase 5: 里程碑全局审查与收尾（按范围）
- [ ] 阶段/卷/章节组全局一致性审查（设定/时间线/术语/伏笔或论证链），问题回写资产
- [ ] 记录遗留风险与下一单元入口
- **V-N:** VC-5, VC-6
- **Status:** pending

## 子代理派发约束（Rule 107.2/22.4d）
- 派发 prompt 必须携带：项目级资产路径+本单元大纲段、continuity 台账、紧邻前序产出、相关更早单元/设定节点路径。
- 子代理首动作：加载 `skills/longform-continuity/SKILL.md` 并完成全局检索与一致性检查后再动笔；未检索禁动笔。

## 参考
- 技能：`skills/longform-continuity/SKILL.md`
- 方法论：`skills/task-planner/references/longform-continuity-methodology.md`
- 规则：Rule 107、task-dispatch 22.4d

## 🧩 输出示例与格式契约（Rule 113）
> **展示义务（Rule 113.10 · 项目级强制）**：先向用户展示至少一个完整产出示例实物（真实路径/可读代码块 + 同结构占位模板 + 审查命令与预期输出），再写条款；权威形态=`examples/json-template-upgrade/review.md`；禁仅标题 token。
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入），由 `python3 <skill>/scripts/planctl.py render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。

| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| continuity-entry.yaml | YAML | 见下方示例代码块 | 见下方模板代码块 | VC-4 |

**完整示例（可直接查看、可比对）**：

```yaml
unit_id: ch-03
outline_ref: "docs/demo/outline.md#ch-03"
sources_checked:
  - docs/demo/setting-bible.md
  - docs/demo/knowledge-base.md
decisions:
  - topic: 时间线
    ruling: 沿用第一章设定
conflict: none
writeback: pending
```

**可复用模板（占位符版，供执行期复制）**：

```yaml
unit_id: <PLACEHOLDER>
outline_ref: "<PLACEHOLDER>"
sources_checked:
  - <PLACEHOLDER>
decisions:
  - topic: <PLACEHOLDER>
    ruling: <PLACEHOLDER>
conflict: <PLACEHOLDER>
writeback: <PLACEHOLDER>
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
