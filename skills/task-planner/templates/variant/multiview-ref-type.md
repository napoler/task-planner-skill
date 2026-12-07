# Task Plan: [多视角参考图生成任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/multiview-ref.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: multiview-ref -->
<!-- template_meta: {"type": "multiview-ref", "name": "多视角参考图生成", "summary": "既有定稿根锚的派生补制工序：视角清单→i2i 派生→QC→合版定稿→归档替换。", "scenarios": ["multiview 补制", "多视角/三视角图", "sheet 合版", "装备变体", "既有根锚派生补制"], "features": ["视角清单", "i2i 派生", "双硬错误 QC", "合版定稿", "归档替换"]} -->
<!-- 既有定稿根锚的派生补制工序：视角清单→i2i 派生→QC→合版定稿→归档替换。边界：新角色全包入 character-design-type；镜头图入 storyboard-type；视频修正入 video-fix-type。触发词：multiview/多视角/三视角/sheet/装备变体/补制 -->
<!-- 五要素：①编号原子步骤+显式状态定义（视角清单逐行+合版构成）+合规检（双硬错误+根锚溯源）+静默迭代（修词重抽环）+验收判据（VC 表） -->
<!-- 交互：默认 interaction_mode: silent——全程 0 用户打断（本工序无约束级人工门）；唯一合法打断=预算冻结 STOP（≤20 抽/件）与 Rule 28 D6；批次末单份收尾报告（逐件+审查地址清单） -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：为哪些既有锚件补制 multiview/sheet/装备变体合版，达成标准（合版定稿入役+旧件归档替换+收尾报告）]

## 任务分型（三选一）
| 型 | 场景 | 差异 |
|----|------|------|
| A 角色多视角 | 缺 multiview 的已定稿角色 | i2i 锚定定妆根图 |
| B 道具/载具 sheet | 道具多视角或装备变体 | 锚定道具定稿根图；变体走装备登记表 |
| C 场景包派生 | 场景根锚派生多视角件 | 锚定根锚按派生链 |

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 原子闭环：五相顺序；根锚先行——一切派生 i2i 锚定已定稿根图，禁跳根直出 | 根锚登记行+Phase 链 | task_plan |
| VC-2 | 显式状态定义：视角清单逐行（视角×格位×内容）；合版构成登记（行列/格数）；每件状态（候选/合版/现役/归档） | 视角清单+状态字段 | progress.md |
| VC-3 | 合规检：逐图双硬错误 QC（事实逻辑+解剖）+一致性（派生件与根锚逐字溯源，无法溯源=编造=FAIL）+白名单偏离登记（换装/加装） | 逐图 QC 行+溯源对照 | progress.md+tmp/qc |
| VC-4 | 静默迭代：缺陷唯一路径=修词重抽（正向子句+负向基线），账本 ≤20 抽/件；落选件当日归档 | 账本对账 | tmp/_gen-budget/ledger.json |
| VC-5 | 验收判据：multiview 合版=唯一入生产参考组件（单视角/三视角定稿件归档禁入参考组）；主进程 Read 亲检记录；收尾报告附审查地址清单（tmp 绝对路径×公网 URL） | 亲检记录+报告 | progress.md+收尾报告 |
| VC-6 | 登记收口：登记册/upload-map/产出台账更新；被替换件 -superseded 当日归档+归档登记簿一行+引用同步 grep 0 残留 | 登记行+grep | assets 台账+归档登记 |
- 审查地址清单规格（Rule 70 四要素）：逐件清单须逐件附编号+一句话简介（①）与看点（看什么：主体一致性/构图缺陷）（③）与动作（选定/重抽+默认项）（④）；仅有地址缺①③④=未送审——用户面列表格式与审查清单表格化见 Rule 76（待审文件给专门表格：文件名/路径/简单描述）
- 基础质检硬门（Rule 72.4）：物理常识错误（肢体数量/文字乱码/构图破损/比例失调）必须由执行体 QC 完成+留证据；不合格禁上抛代审，回炉重生成或修复后重检。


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


## Phases（五原子步骤）

### Phase 1: 根锚确认
- [ ] 目标件现役根锚核验（定稿态/登记态）；缺根锚=STOP 转 character-design-type 补制（本模板不产根图）；产出=根锚清单（件×根锚×状态）
- **V-N:** VC-1, VC-2
- **Status:** pending
- **Executor:** 主进程（登记层判断）

### Phase 2: i2i 派生生成
- [ ] 视角清单逐格派生（锚定根图+视角子句+负向基线）；装备变体同步登记；账本闸门生效；产出=候选格（状态：待 QC）
- **V-N:** VC-2, VC-4
- **Status:** pending
- **Executor:** 子代理 A（生成执行体）

### Phase 3: 质量审查与归因
- [ ] 机检（≤4 图/批）+主进程 Read 亲检；缺陷四维归因（提示词/随机/参考带入/规格）；FAIL 回 P2 修词重抽环（静默）
- **V-N:** VC-3, VC-4
- **Status:** pending
- **Executor:** QC 执行体+主进程亲检

### Phase 4: 合版定稿
- [ ] 合图（columns 护栏，件数>3 必带；宽高比 ≤2.5）+命名归属标注（label 逐件）；合版亲检（格位×视角对照）；状态=待登记
- **V-N:** VC-5, VC-2
- **Status:** pending
- **Executor:** 子代理 B（合图）+主进程亲检

### Phase 5: 登记替换与收尾
- [ ] 现役替换登记；被替换件当日归档+引用同步（grep 旧路径 0 残留）；单份收尾报告（逐件验收行+归档清单+账本对账+审查地址清单）
- **V-N:** VC-6, VC-5
- **Status:** pending
- **Executor:** 主进程（验收+登记）

## 🔗 隔离与静默纪律
- 生成（P2）/QC（P3）/合图（P4）分属不同执行体；主进程 Read 亲检=验收前置，机判=参考项
- 静默环：重抽不呈送中间态；用户可见=批次末单份收尾报告
- 根锚换代=派生件连锁重派生（登记链）；冻结 STOP 期间禁对冻结件任何续抽

## ⚠️ 执行范围限制

| 类别 | 允许的文件 | 禁止 |
|------|------------|------|
| 根锚/登记 | assets/registry.md、assets/upload-map.md | 其他资产台账 |
| 计划文件 | plans/task-{id}/* | 其他 plan 目录 |
| 临时文件 | tmp/qc/*、tmp/_gen-budget/ledger.json | 根目录临时文件 |
| 知识文档 | docs/CHARACTER.md、docs/style.md、prompts/reference-slots-v2.md、tools/README.md | 其他无关文档 |
| 技能文件 | 仅 .zcode/skills/videop1-master-asset/ | 其他 skill/agent 文件 |

**强制约束**:
- 缺根锚 → STOP 转 character-design-type 补制；本模板不产根图，禁跳根直出
- multiview 合版=唯一入生产参考组件；单视角/三视角定稿件归档禁入参考组
- 被替换件 -superseded 当日归档+引用同步 grep 0 残留

## 📚 必要知识储备（均仓相对路径或技能名）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 派生链 | 根锚派生规则/场景包派生 | docs/CHARACTER.md §4/§8 | 必读 | ☐ |
| 产线 | master-asset 技能（multiview SOP/预算纪律/择优放行） | 仓库技能层 .zcode/skills/videop1-master-asset/ | 必读 | ☐ |
| 参考组 | 参考槽位规范（multiview 唯一件硬锁） | prompts/reference-slots-v2.md | 必读 | ☐ |
| 工具 | compose.py 合版（columns/label）/gen.py 账本 | tools/README.md | 必读 | ☐ |
| 风格 | style.md §2 token+§4 负向基线 | docs/style.md | 必读 | ☐ |

## 🚨 Drift Log
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|
|      |          |        |      |

## 📊 委派统计（Rule 25.4 — 终验前必填）
<!-- 
  WHAT: 本计划子代理 vs 主进程的执行分布统计。
  WHY: 子代理占比需要可见反馈闭环;委派率 < config.json#delegation_rate_floor(默认 0.7)或含白名单外理由 → outcome 最高 PARTIAL(白名单见 critical-rules.md Rule 25.3)。
  WHEN: 每个 Phase complete 后更新;终验交付前必须完整。
-->
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
<!--
  WHEN: 每次 Agent() 派发前填一行;子代理返回 30s 内主进程必须 Read 实际产出 + 紧邻 Edit findings.md 回填结论(「findings 落点」列记段落锚点),两动作完成才在「备注」列勾 verify_done;failed/timeout 行必须回填 checkpoint 路径列(Rule 22.8.4)
  WHY: 子代理规模限制 + 交接文件保障(Rule 22);findings 回填绑定(Rule 19.1/22.5)防止结论只留会话记忆
  状态枚举: queued/pending/running/done/partial/timeout/failed/blocked/scaling-redispatch(22.3.1 provider 失败改派)
  列说明: 备注列 = 低频列折叠单列(rescue 换档挽救记录 档位/结果/时间,failed|timeout 行必填,Rule 22.7;retry_count = 22.3 retry_limit 计数,初值 0,每次重试 +1;verify_done☐ = Read 产出 + findings 复核/回填双条件,Rule 22.5)——字段内容不删,仅列位折叠;verify_done 无机器消费(grep 实证 scripts/*.sh 除 selftest 零命中),为人工义务,不声称机器门
  派发 prompt 八字段模板: templates/subagent_dispatch.md
  # [2026-09-27 task-v091 B-2] 单写者澄清+Handoff 低频列折叠（verify_done 无机器消费如实披露）
-->

| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|------|--------------|----------------|------|--------------|---------------|--------------|----------------|------------------------|
| 1 | | | | queued | | | | | - / 0 / ☐ |
| 2 | | | | | | | | | - / 0 / ☐ |
| 3 | | | | | | | | | - / 0 / ☐ |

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
| view-list.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2 |

**完整示例（可直接查看、可比对）**：

```json
{
  "anchor_id": "char-a-root",
  "anchor_path": "assets/demo/root/char-a.png",
  "views": [
    {"view": "正面", "panel": 1, "content": "全身定妆"},
    {"view": "侧面", "panel": 2, "content": "侧面轮廓"}
  ],
  "layout": "2列2格",
  "status": "候选"
}
```

**可复用模板（占位符版，供执行期复制）**：

```json
{
  "anchor_id": "<PLACEHOLDER>",
  "anchor_path": "<PLACEHOLDER>",
  "views": [
    {"view": "<PLACEHOLDER>", "panel": "<PLACEHOLDER>", "content": "<PLACEHOLDER>"}
  ],
  "layout": "<PLACEHOLDER>",
  "status": "<PLACEHOLDER>"
}
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
