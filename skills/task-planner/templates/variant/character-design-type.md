# Task Plan: [角色设计与一致性锁定任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/character-design.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: character-design -->
<!-- template_meta: {"type": "character-design", "name": "角色设计与一致性锁定", "summary": "角色资产工序：设定卡→根图→QC→G1 定稿→multiview→MCD+四登记→一致性锁传播。", "scenarios": ["新角色设计", "定妆", "角色卡制作", "角色母图生成", "角色一致性锁定"], "features": ["定妆根图与设定卡", "G1 定稿与双硬 QC", "multiview 合版", "角色一致性锁定", "评级契约"]} -->
<!-- 角色资产工序专用：设定卡→根图→QC→G1 定稿→multiview→MCD+四登记→一致性锁传播。边界：新角色/角色包；既有根锚派生补制入 multiview-ref-type；场景/道具件入 image-type。触发词：新角色/定妆/角色卡/母图/一致性锁定 -->
<!-- 交互：默认 interaction_mode: silent——生成/QC/重抽环静默；唯一合法人工停点=G1 定妆终审（现役锚定门）与预算冻结 STOP（≤20 抽/件）、Rule 28 D6 -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：N 个角色资产包（定妆根图+multiview 合版+角色卡含音色）定稿入库，达成标准（G1 放行+双硬 QC 全过+四登记齐）]

## 任务分型（三选一：A 常驻新角色=全六相+五件包全量；B 一次性角色=简化包产线、有台词/特写默认升 multiview；C 存量升级=P1 直入根锚确认、P4 重补制）

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 原子闭环：六相顺序过门；根图未定稿禁派生（根图先行），禁跳根直出派生件 | Phase Status 链+根锚登记行 | task_plan |
| VC-2 | 显式状态定义：角色卡全字段（含音色/声线/服装变体登记表/变更记录）；定妆态声明入卡；一次性/常驻标注 | 角色卡字段 grep | assets/<series>/cards/characters/ |
| VC-3 | 合规检硬门：中式/东亚审美基线（禁西化五官+点缀特征 1-2 项具体位置）+逐图双硬错误 QC（事实逻辑+解剖）+安全基线 | QC 逐图行（图×结论×日期） | progress.md+tmp/qc |
| VC-4 | 静默迭代：缺陷唯一路径=修词重抽（正向显式子句+负向基线），账本 ≤20 抽/件，禁 PIL 修补/同词重发；落选件当日归档 | 账本对账行 | tmp/_gen-budget/ledger.json |
| VC-5 | 验收判据：multiview 合版=唯一现役件（三视角≠多视角判例）+主进程 Read 亲检记录+G1 放行登记行 | 亲检记录+放行登记 | progress.md |
| VC-6 | 登记收口：四登记齐（bible 绑定表/登记册/upload-map/产出台账）+MCD 逐字定稿+废弃件归档登记 | 四登记 grep | docs+assets 台账 |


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


## 📐 评级契约（Rule 50）

计划期把复合内容需求拆为**原子验收条目**表（机读四列 + 判定刻度）：

| 条目 | 类型 | 层级 | 权重 | 判定刻度 |
|------|------|------|------|---------|
| <需求原子化条目，逐条列出> | P（存在性）/ E（程度） | H（硬约束）/ S（评分项） | H=必过 / S=1-5×权重 | PASS/PARTIAL/FAIL 刻度 |

- 程度约束词（不注意看不到/不明显/轻微/小/淡/低调/含蓄）必须显式落为 E 类条目，禁止并入存在性条目；未标层级默认 H。
- **逐条评级**（PASS/PARTIAL/FAIL）：每条按判定刻度评级；**程度条目双向判**——过显眼（超上限）→ FAIL，过小到不可见（低于下限）→ 亦 FAIL（同时违反存在性条目），落在目标区间 → PASS。
- 加权判定：全 H 过 + S 加权总分 ≥ 阈值 = 整体 PASS；H 类任一 FAIL = 整体 FAIL，不受 S 加权补偿。

## Phases（六原子步骤）

### Phase 1: ① 设定卡（文字层定稿）
- [ ] 人设字段全定义（中式审美+点缀特征具体位置+音色/声线初值+用途定位+分型标注）；产出=设定卡（状态：待生成）
- **V-N:** VC-2, VC-3
- **Status:** pending
- **Executor:** 主进程（设定层判断需 bible 上下文）
### Phase 2: ② 根图生成（t2i 多抽择优）
- [ ] 风格 token 块+负向基线+全身构图词；批量多抽 N 候选；机器 QC（双硬错误）后主进程 Read 亲检择优；账本闸门全程生效；产出=根图候选（状态：待 G1）
- **V-N:** VC-3, VC-4
- **Status:** pending
- **Executor:** 子代理 A（生成+机检）→主进程亲检
### Phase 3: ③ G1 定妆终审（唯一人工停点）
- [ ] 择优件 tmp/ 下载 Read 呈示+审查地址清单+对照行（角色×特征×服装×状态）；放行=根锚确立（登记行）；否决=归档回 P2 改词
- **V-N:** VC-5, VC-1
- **Status:** pending
- **Executor:** 用户裁决（主进程 STOP 呈示）
### Phase 4: ④ multiview 补制
- [ ] i2i 锚定根图派生多视角（正/侧/背+细节格，视角清单逐行）；禁跳根；逐格双硬 QC；缺陷回修词重抽环；产出=multiview 合版候选（状态：待合版）
- **V-N:** VC-1, VC-3
- **Status:** pending
- **Executor:** 子代理 B（与子代理 A 分派）
### Phase 5: ⑤ MCD 定稿+四登记
- [ ] MCD 精准描述逐字段定稿；角色卡全字段回填；登记册/upload-map/产出台账四登记；状态=现役
- **V-N:** VC-2, VC-6
- **Status:** pending
- **Executor:** 主进程
### Phase 6: ⑥ 一致性锁传播
- [ ] 下游引用纪律登记（提示词逐字抄 MCD/换装走变体登记表/改声=换声通知在途任务）；基线更新（绑定表/大纲常驻名单）
- **V-N:** VC-6, VC-2
- **Status:** pending
- **Executor:** 主进程

## 🔗 隔离与静默纪律
- 生成（P2/P4）与 QC 分属不同执行体；主进程 Read 亲检=择优呈审前置；子代理无权代 G1
- 静默环：P2/P4 重抽不呈送中间态；用户可见态=G1 呈审包、入库收尾报告（逐件+审查地址清单）
- 预算冻结（≤20 抽/件耗尽）=STOP 呈用户，冻结期禁对该件任何续抽

## ⚠️ 执行范围限制

| 类别 | 允许的文件 | 禁止 |
|-------|-----------|------|
| 角色资产 | assets/<series>/{cards,root,multiview}/* | 其他角色/非本系列资产 |
| 登记台账 | docs/bible*.md + 登记册 + upload-map.md + 产出台账 | 未列入台账的其他 docs 改动 |
| 临时产物 | tmp/_gen-budget/ledger.json + tmp/qc/ + tmp/ 落选归档 | 根目录散落临时文件 |
| 计划文件 | plans/<task-id>/* | 其他 plan 目录 |
**强制约束**：根图未 G1 定稿禁派生（根图先行）；multiview 合版定稿前禁下游引用（一致性锁）；落选件当日归档、禁残留 tmp/

## 📚 必要知识储备（均仓相对路径或技能名）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 角色规范 | 字段表/MCD 机制/审美基线/条款集 | docs/CHARACTER.md | 必读 | ☐ |
| 风格 | style.md §2 token+§4 负向基线 | docs/style.md | 必读 | ☐ |
| 产线 | master-asset 技能（五件包 SOP/简化包产线/预算纪律） | 仓库技能层 .zcode/skills/videop1-master-asset/ | 必读 | ☐ |
| 项目指令 | AGENTS.md 约束 7/8/9/19 | AGENTS.md | 必读 | ☐ |
| 工具 | gen.py 预算账本/compose.py 合版 | tools/README.md | 必读 | ☐ |

- **调研需求三态（Rule 75.1/75.6）**：本模板任务默认 NET-NONE（不需要）——角色设计为仓内资产工序，知识源=角色规范/风格 token/master-asset 产线 SOP（仓内已固化），逐图 QC 与 G1 终审替代网络调研；例外：新角色需外部参考（竞品人设/公开角色库）→ 升 NET-OPTIONAL，动手前先检索现成资料（Rule 75.3）

## 🚨 Drift Log
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|

## 📊 委派统计（Rule 25.4 — 终验前必填）
<!-- 子代理 vs 主进程执行分布统计;委派率 < delegation_rate_floor(默认 0.7)或含白名单外理由 → outcome 最高 PARTIAL(白名单见 critical-rules.md Rule 25.3);每个 Phase complete 后更新,终验交付前必须完整 -->
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
<!-- 每次 Agent() 派发前填一行;子代理返回 30s 内主进程必须 Read 产出+findings 回填双条件才勾 verify_done(Rule 22.5);failed/timeout 行必填 checkpoint 路径(Rule 22.8.4);状态枚举 queued/pending/running/done/partial/timeout/failed/blocked/scaling-redispatch;备注列=低频折叠列(rescue/retry_count/verify_done,Rule 22.7);派发 prompt 八字段模板: ${TASK_PLANNER_ROOT:-$HOME/.zcode/skills/task-planner}/templates/subagent_dispatch.md -->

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
| character-card.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2 |

**完整示例（可直接查看、可比对）**：

```json
{
  "character_id": "char-a",
  "name": "示例角色",
  "appearance": "东亚面孔，眉间浅痣",
  "voice": "清亮少年音",
  "language": "中文",
  "costume_variants": ["日常装", "雨衣"],
  "mcd": "示例角色，东亚面孔，眉间浅痣，日常装",
  "status": "现役"
}
```

**可复用模板（占位符版，供执行期复制）**：

```json
{
  "character_id": "<PLACEHOLDER>",
  "name": "<PLACEHOLDER>",
  "appearance": "<PLACEHOLDER>",
  "voice": "<PLACEHOLDER>",
  "language": "<PLACEHOLDER>",
  "costume_variants": ["<PLACEHOLDER>"],
  "mcd": "<PLACEHOLDER>",
  "status": "<PLACEHOLDER>"
}
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
