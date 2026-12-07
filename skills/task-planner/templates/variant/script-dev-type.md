# Task Plan: [剧本开发与合规审查任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/script-dev.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: script-dev -->
<!-- template_meta: {"type": "script-dev", "name": "剧本开发", "summary": "剧本工序：M0 大纲→M1 展开→M2 审查→M3 静默修正，止于定稿剧本与登记，零生成调用。", "scenarios": ["写剧本", "大纲创作", "台词修正", "剧本审查", "合规审查"], "features": ["M0 大纲放行门", "M1 展开与 M2 审查", "M3 静默修正", "八红线自检", "Verification Contract"]} -->
<!-- 剧本工序专用（M0 大纲→M1 展开→M2 审查→M3 静默修正；判定层=script-craft 全集）。边界：本模板止于定稿剧本与登记，零生成调用；全流程视频生产入 video-type。触发词：写剧本/大纲/台词修正/剧本审查/合规审查。连续性/系列剧情：须加载 skills/longform-continuity/SKILL.md，遵循 Rule 107（项目级 outline/setting-bible/knowledge-base/structure-map+continuity 台账先行、动笔前全局检索、冲突禁静默覆盖）。 -->
<!-- 交互：默认 interaction_mode: silent——M1→M2→M3 修订环静默跑；唯一合法人工停点=M0 大纲放行门（大纲先行门，约束级）与 Rule 28 D6；放行/否决登记双落 progress+Decisions -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：产出哪一集/哪个剧本件（M0 大纲或 M1 定稿本），达成标准（M2 判定层 PASS 或 PASS_WITH_NOTES+八红线自检齐+登记收口）]

## 任务分型（三选一）
- A 新集: 新一集从零创作, 全六相（M0 放行门在 P2）
- B 存量重写: 既有集推倒重写, P1 并入旧件归因复盘；旧件当日归档
- C 局部修正: 台词/结构修正, P1 核验→P4 快审→P5 M3 闭环→P6

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 原子闭环：六相逐相过门，未过相禁进下一相；M0 未放行=禁 M1（大纲先行门），静默变更=blocker | Phase Status 链+放行登记行 grep | task_plan+progress.md |
| VC-2 | 显式状态定义：每 Phase 产出物形态明确（大纲件/剧本件/审查报告/修正日志）；剧本头部五声明块齐（戏剧结构登记/出场角色表/语言声明/音色声明/腔调口癖） | 剧本头部五块 grep | 剧本件 |
| VC-3 | 合规检硬门：V16 平台合规八红线逐条自检（缺条=总评无效）+V8 语言锁三层优先级+V34 大纲一致性核对 | M2 报告 verdict+自检行 | 审查报告 |
| VC-4 | 静默迭代：M3 修正环（findings 逐条修→复检）0 用户打断；修正确认只落修正日志；新 blocker=STOP 合法停点 | 修正日志环计数 | 修正日志 |
| VC-5 | 验收判据：判定层全集（P1-P10/V1-V38/E0-E7）逐维结论，blocker 未处置=不得定稿；终态=PASS 或 PASS_WITH_NOTES | M2 报告 verdict 行 | 审查报告 |
| VC-6 | 登记收口：定稿件落 docs/series/<id>/；outline/continuity 与受影响项目级资产（outline/setting-bible/knowledge-base/structure-map）联动更新并回写；冲突显式裁决无静默覆盖；废弃版本当日归档；资产缺口扫描结果移交资产任务 | 登记行+归档登记+资产回写记录 | series docs + 项目级资产 |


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


## Phases（六原子步骤）

### Phase 1: ① 锚点核验（铆钉前置门）
- [ ] 加载 `skills/longform-continuity/SKILL.md`（系列/连续剧情必做）；核验项目级连续性资产（`outline/setting-bible/knowledge-base/structure-map` + continuity 台账）与本集对应大纲段/接口；完成**全局检索**（含相关更早集与设定节点，非仅紧邻）后再进入 M0/M1
- [ ] style token/角色卡+母图锚点/场景卡/道具卡/bible 绑定表/continuity/outline 七类逐项核验；产出=核验清单（✅/缺口登记行）；M0 门口径=N2-N4 缺件降为资产缺口登记不 STOP，其余缺=blocked
- **V-N:** VC-2, VC-6
- **Status:** pending
- **Executor:** 主进程/executor（需 bible/continuity 上下文）

### Phase 2: ② M0 集级大纲（唯一人工停点）
- [ ] 十节大纲（冲突/段子清单/反转/情绪弧线/传播位）+反平淡自检 10 问；完成态=STOP 呈用户放行；放行/否决逐字登记（progress+Decisions 双落）
- **V-N:** VC-1, VC-3
- **Status:** pending
- **Executor:** script-writer（M0 模式）→用户放行

### Phase 3: ③ M1 剧本展开
- [ ] 铆定放行大纲展开（禁临场发明段子/冲突）；头部五声明块齐；台词密度/段子密度/情绪弧线按 outline 节奏参数；产出=epNN-script 件（五块+三表+时间轴）
- **V-N:** VC-2, VC-3
- **Status:** pending
- **Executor:** script-writer（M1 模式）

### Phase 4: ④ M2 全量审查（判定层全集，只读）
- [ ] 判定维全集逐维结论；出场角色表双向对账/八红线自检/大纲核对/E 维完整性——缺任一=总评强制 FAIL；产出=审查报告（verdict+逐条 findings）
- **V-N:** VC-3, VC-5
- **Status:** pending
- **Executor:** script-auditor（M2 只读，与 P3/P5 不同执行体）

### Phase 5: ⑤ M3 静默修正闭环
- [ ] findings 逐条修（blocker/major→全清）→复检环；0 用户打断；≤3 轮收敛，超轮升级呈报（附已尝试清单）；修正日志逐条留痕
- **V-N:** VC-4, VC-5
- **Status:** pending
- **Executor:** script-writer（M3 模式）

### Phase 6: ⑥ 定稿与登记收口
- [ ] verdict 达标才定稿；prompts 联动缺口登记；更新 continuity 台账并回写受影响项目级资产（outline/setting-bible/knowledge-base/structure-map），冲突显式裁决禁静默覆盖；废弃版本当日归档（-superseded+登记簿一行）；资产缺口扫描移交
- **V-N:** VC-5, VC-6
- **Status:** pending
- **Executor:** 主进程（验收+登记）

## 🔗 隔离与静默纪律
- M2 审查(script-auditor,只读)与 M1/M3 落刀(script-writer)分属不同执行体,防自我背书;静默环:M3 不呈送中间态,用户可见态仅 M0 大纲+定稿本
- `[gate-skip]` 仅限用户显式原话逐字登记且双落 progress+Decisions;范围外批次另行授权

## ⚠️ 执行范围限制

| 类别 | 允许的文件 | 禁止 |
|-------|------------|------|
| 剧本件 | docs/series/<id>/（epNN-script.md） | 视频/音频/图像生成调用 |
| 审查报告 | docs/series/<id>/（review-report.md） | 无关文件 |

**强制约束**: 止于定稿剧本与登记,零生成调用;全流程视频生产入 video-type

## 📚 必要知识储备（开工前必填，均仓相对路径或技能名）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 工作流 | script-craft 技能（M0-M3 模板/判定清单/verdict 模板） | 仓库技能层 .zcode/skills/script-craft/ | 必读 | ☐ |
| 系列设定 | 项目级 outline/setting-bible/knowledge-base/structure-map（优先）+ bible 绑定表/节奏参数/continuity 台账 | docs/series/<id>/ 或 docs/<项目>/ | 必读 | ☐ |
| 连续性方法论 | `skills/longform-continuity/SKILL.md` + `skills/task-planner/references/longform-continuity-methodology.md` | 技能与 reference 路径 | 必读（系列/连续剧情） | ☐ |
| 角色 | 角色卡（含音色/声线）+MCD | assets/<series>/cards/characters/；docs/CHARACTER.md §4.8 | 必读 | ☐ |
| 风格 | style.md token 块+语言锁基线 | docs/style.md | 必读 | ☐ |
| 对话基线 | 对话守则+分剧语料路由 | 系列内 dialogue-rules 件；docs/corpus-styles/index.md | 参考 | ☐ |

## 🚨 Drift Log
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|

## 📊 委派统计（Rule 25.4 — 终验前必填）
<!-- WHAT: 子代理 vs 主进程执行分布统计。WHY: 委派率 < floor(0.7) → outcome 最高 PARTIAL(Rule 25.3)。WHEN: Phase complete 后更新,终验前完整。 -->
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
<!-- WHEN: 每次 Agent() 派发前填一行,返回 30s 内 Read 产出+回填 findings(Rule 22.5)。状态: queued/done/partial/timeout/failed/blocked。八字段模板: ${TASK_PLANNER_ROOT:-$HOME/.zcode/skills/task-planner}/templates/subagent_dispatch.md -->

| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|------|--------------|----------------|------|--------------|---------------|--------------|----------------|------------------------|
| 1 | | | | queued | | | | | - / 0 / ☐ |

## 🎯 Goal 单元表（Rule 66.1 — attest 获批后填写）
| goal-id | 任务名 | 目标（≤1 句） | 完整验证方式（可复现） | 对应 S-unit/Phase | 状态 |
|---------|--------|--------------|------------------------|------------------|------|
| G1 |  |  |  |  | pending |

## Phases 派发表骨架（S-unit 10 列固定列序——check-plan-dispatch.sh $4/$5/$7/$8 定位，禁增列/禁单元格管道转义；类别=目标列内（An）前缀）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|----|------------|------------------------|-------------|---------|------|------|------|------|------|
| S1 | （A6） | 继承 |  |  | 10min | 1f/10l/10min | 无 | - | pending |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|------|-----|
| `total` | n/a（<一句理由>） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:无共享写 / Q3:能 |
| `rollback_point` | <worktree 分支，合并前可弃> |

## 🧩 输出示例与格式契约（Rule 113）
> **展示义务（Rule 113.10 · 项目级强制）**：先向用户展示至少一个完整产出示例实物（真实路径/可读代码块 + 同结构占位模板 + 审查命令与预期输出），再写条款；权威形态=`examples/json-template-upgrade/review.md`；禁仅标题 token。
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入），由 `python3 <skill>/scripts/planctl.py render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。

| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| review-report.md | Markdown 表格 | 见下方示例代码块 | 见下方模板代码块 | VC-3, VC-5 |

**完整示例（可直接查看、可比对）**：

```markdown
| 判定维 | 结论 | 证据 | 处置 |
|--------|------|------|------|
| P3 戏剧结构 | PASS | M0 大纲十节齐，三幕完整 | 无 |
| V16 八红线自检 | PASS | 八条逐条勾选，无缺项 | 无 |
| V34 大纲一致性 | FAIL | 第 2 幕新增大纲外段子 1 处 | M3 删除该段子并复检 |
| 总评 verdict | PASS_WITH_NOTES | blocker 0 / major 0 / minor 1 已登记 | 定稿收口 |
```

**可复用模板（占位符版，供执行期复制）**：

```markdown
| 判定维 | 结论 | 证据 | 处置 |
|--------|------|------|------|
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
