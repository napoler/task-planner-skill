# Task Plan: [视频创作任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/video.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: video -->
<!-- template_meta: {"type": "video", "name": "视频创作", "summary": "Agnes API 链路：母图/资产生成、分镜提示词、镜头/整集视频生产、修正重生成、成片质检与台账登记。", "scenarios": ["视频生成", "母图/资产生成", "分镜与提示词", "整集视频生产", "成片质检"], "features": ["母图/资产生成", "分镜提示词", "镜头/整集视频生产", "成片质检", "台账登记"]} -->
<!-- 视频创作任务（Agnes API 链路：母图/资产生成、分镜提示词、镜头/整集视频生产、修正重生成、成片质检、台账登记）；触发词：视频生成/母图/定妆/分镜/提示词/重生成/成片质检/视频资产/整集生产 -->
<!-- 人工门：草稿（关键帧/参考稿）未过 AGENTS.md 关键约束 14 用户定稿，任何 video 调用 STOP（判例 videop1 lineart-storyboard 段一 7 段作废；Rule 32.2 禁令：无第一人工确认就发起 video） -->
<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：本视频任务产出什么（N 段视频/一批资产/修正重出），达成标准（QC 全 PASS + 台账登记 + 草稿经人工门放行）]

## 🔍 Code Review 配置
| 字段 | 值 |
|------|-----|
| `code_review` | `n/a` / `required` |
| `对齐审查` | `[登记]` | Rule 42.6 消费：完成前跑 alignment-review;变更记录随交付落盘;mini 豁免 |
| `自动超时默认项` | `[询问点: 默认选项/超时值]` | Rule 44 消费：默认项+超时 5 分钟;低区分度 44.2 直接裁决;mini 豁免 |
| `质量审查工具` | `[检测结论]` | Rule 42 消费：42.2 四级检测登记;执行期用登记工具;mini 豁免 |

## 任务分型（三选一，决定 Phase 序列）
| 型 | 场景 | Phase 骨架 |
|----|------|-----------|
| A 整集 | epNN 全片镜头生产（剧本→草稿→视频→成片 QC） | P1 基线核验 → P2 草稿产出（**子代理 A**）→ **P3 G1 人工门（STOP 等用户）** → P4 视频生成（**子代理 B**）→ P5 成片 QC+台账 |
| B 资产 | 母图/场景/道具/UI 生成与登记 | P1 需求+风格/角色卡核验 → P2 生成+机器 QC → **P3 G1 人工门（定妆终审签核）** → P4 台账/角色卡登记 |
| C 修正 | 既有镜头/资产修正重生成 | P1 归因（提示词缺陷/模型随机/参考带入）→ P2 改词重出草稿 → **P3 G1 人工门（重出件不豁免，r2 亦须过）** → P4 重发视频 → P5 成片 QC |

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | QC 闭环+台账：所有图片产物（母图/关键帧/成片帧）先 analyze 机器质检过，未 QC 不得 complete、不得入台账；生成物 URL/seed/参数落 output/ 台账，可复现任务记 seed | analyze_image/analyze_video 报告 + 台账行 grep URL | tmp/qc-*.json + output/*.md |
| VC-2 | 风格+角色一致：提示词携带 style.md §2 token 块 + §4 负向基线（行驶镜强化负向）；出场角色逐字抄角色卡，登记角色禁纯文生视频（须带母图走 reference/keyframe） | grep 提示词 token 块 + 角色串=角色卡原文 | epNN-prompts.md / 角色卡对照 |
| VC-3 | 安全合规：骑行全员头盔（含后座）/水域救生装备/无危险驾驶动作——发起 video 前逐镜头自检过 | 自检清单（镜位×装备×结论） | progress.md 自检行 |
| VC-4 | 成本警示：video 调用前已向用户提示配额/计费；逐 case 测试走 smoke-test 不裸调 video | progress.md 警示行 | progress.md |
| VC-5 | **草稿人工审查门（AGENTS.md 关键约束 14）**：任一 video 调用前，草稿图已 tmp/ 呈示+用户定稿放行；放行/跳过/否决三登记齐全（镜位×草稿版本×判定×日期）；跳过仅当用户显式指令且 `[gate-skip]` 逐字登记 progress.md+Decisions；无登记=违规，产出按"未经门"作废重走门 | grep progress.md 放行/gate-skip 行 | progress.md + task_plan Decisions |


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


## ⚠️ 执行范围限制
| 类别 | 允许的文件 | 禁止 |
|-------|------------|------|
| 分镜/提示词 | plans/{task-id}/ 下 epNN-prompts.md、分镜/配图稿 | 其他 ep 计划目录 |
| 素材产物 | output/<series>/（母图/关键帧/视频 URL/seed/参数） | 仓内无关目录 |
| 临时文件 | tmp/（草稿呈示、QC 报告） | 根目录散落文件 |
| 计划文件 | plans/{task-id}/* | 其他 plan 目录 |
| 代码/配置 | plans/{task-id}/ 下一次性生成脚本 | 改仓内既有代码/配置 |

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
逐 Phase 登记工具面与理由;Executor 字段仍是委派门控机器事实源;mini 豁免
| Phase | 命中工具面 | 选择理由 |
|-------|----------|---------|

## Phases（A 型示例；B/C 型按上表骨架裁剪）

### Phase 1: 基线核验（铆钉前置门）
- [ ] 剧本三表（出场角色/骑行装备/道具状态）逐行取现役锚点，缺锚点=STOP 先走 B 型补资产；风格/角色卡/场景卡/绑定表/continuity 核验（N1-N7 铆钉）
- **Status:** pending
- **Executor:** 主进程/executor

### Phase 2: 草稿产出 + 机器 QC（子代理 A 任务——完成态=STOP，不衔接视频）
- [ ] 元素清单+合图（PIL 等比禁裁剪，人物格大道具格小；合图仅辅助参考，分离图仍单独进 reference）；关键帧 i2i（多图官方模板逐张点名）/线稿定稿页
- [ ] analyze_image 逐图机器 QC（事实性/解剖双硬错误；不过=回改重出，不送审）；草稿全部下载到 tmp/ 供呈示
- **Status:** pending
- **Executor:** 子代理 A（executor 或对应生成 agent；**草稿任务内禁止任何 video 调用**）

### Phase 3: G1 人工审查门（STOP 等用户裁决）
- [ ] 草稿逐张 Read 呈示+对照行（镜位×出场角色×头盔×座驾×道具状态×时段）；用户逐张/逐段定稿放行（或否决/或显式跳过）；三登记入 progress.md（镜位×草稿版本×判定×日期），跳过须 `[gate-skip]` 逐字录用户原话+task_plan Decisions，否决镜草稿当日判废移入 trash/（Rule 100.6 判废即移，禁原地 -failed/-superseded 重命名堆放）；**门控语义：complete=放行登记行可 grep，未获放行=停留 in_progress 呈用户，禁止进入 Phase 4**
- **Status:** pending
- **Executor:** 用户裁决（主进程 STOP 呈示，子代理无权代放行）

### Phase 4: 视频生成（子代理 B 任务——与 Phase 2 分派不同子代理）
- [ ] 启动前置：Phase 3 放行登记行 grep 可查（缺=STOP 回 G1）；reference 模式混交 4-5 张（关键帧+角色母图+道具+场景）发起 video，批次级成本警示（VC-4）已在前置完成
- [ ] 轮询完成、逐段 analyze_video 机器质检
- **Status:** pending
- **Executor:** 子代理 B（与子代理 A 独立任务；派发 prompt 含 Rule 32.2 禁令行）

### Phase 5: 成片 QC + 台账 + 归档
- [ ] FAIL 段：回 Phase 2 重出草稿重走 ③④（修正型 C 的 r2 不豁免人工门）；全 PASS：URL/seed/参数入 output/ 台账、成片 tmp/ 下载后 Read 呈示（批量逐条）、否决/废弃件当日判废移入 trash/（Rule 100.6 判废即移，禁原地 -failed/-superseded 重命名堆放）
- **Status:** pending
- **Executor:** 子代理 B → 主进程验收

## 🔗 子代理隔离铁律（AGENTS.md 约束 15 执行序）
- ③ 草稿产出+④ 机器 QC = **子代理 A**；⑥ 视频生成 = **子代理 B**；同任务/同 Phase 自动衔接=违规；A 的任务 prompt 必含「止于草稿+机器 QC+呈示，完成态=STOP，禁止调用 AGNES_API video」；派发 B 的 prompt 必含「前置=Phase 3 放行登记存在（progress.md grep 可查，缺=STOP 不得发起 video）」+ Rule 32.2 禁令原文；子代理只能产出草稿与机器 QC 结论，**人工放行判定只有用户能做**

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 风格+角色 | style.md token 块+负向基线；出场角色全字段（含音色/声线） | docs/style.md §2/§4 + assets/<series>/cards/characters/ | 必读 | ☐ |
| 项目指令+台账 | AGENTS.md 关键约束 4/8/9/13/14/15 + SOP 七阶段；output/ 台账格式+tmp/ 命名 | AGENTS.md | 必读 | ☐ |
- **调研需求三态（Rule 75.1）**：本模板任务默认 **可选**——视频创作主要依赖项目内部规范（style.md/角色卡/AGENTS.md），若遇 Agnes API 新参数/报错或工具链用法不确定则按 Rule 75.1 启用网络调研，调研 Phase 登记检索关键词+渠道+预期产出

## 🚨 Drift Log
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
每次 Agent() 派发前填一行;子代理返回后 Read 产出+findings 回填双条件才勾 verify_done(Rule 22.5)
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|------|--------------|----------------|------|---------------|---------------|--------------|----------------|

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
| shot-list.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2 |

**完整示例（可直接查看、可比对）**：

```json
{
  "episode": "ep01",
  "shots": [
    {"shot_id": "S01", "duration_s": 6, "scene": "示例场景", "characters": ["角色A"], "references": ["keyframe-01.png", "character-a.png"], "gate_status": "pending"}
  ]
}
```

**可复用模板（占位符版，供执行期复制）**：

```json
{
  "episode": "<PLACEHOLDER>",
  "shots": [
    {"shot_id": "<PLACEHOLDER>", "duration_s": "<PLACEHOLDER>", "scene": "<PLACEHOLDER>", "characters": ["<PLACEHOLDER>"], "references": ["<PLACEHOLDER>"], "gate_status": "<PLACEHOLDER>"}
  ]
}
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
