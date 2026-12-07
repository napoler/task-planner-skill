# Task Plan: [视频生成提示词转换任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,执行范围限制,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/video-prompt.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: video-prompt -->
<!-- template_meta: {"type": "video-prompt", "name": "视频提示词转换", "summary": "图→视频转换写词：镜头行→视频提示词映射、参考组配置、机械门与 spec 登记，零视频调用。", "scenarios": ["视频提示词", "图→视频转换", "reference 配置", "epNN-prompts", "镜头行映射"], "features": ["逐镜转换卡", "参考组配置", "机械门", "spec 登记", "Verification Contract"]} -->
<!-- 图→视频转换写词工序：镜头行→视频提示词映射、参考组配置、机械门、spec 登记。边界：纯写词+spec 层零视频调用（发视频入 video-type）；图像提示词入 prompt-struct-type；缺陷重出入 video-fix-type。触发词：视频提示词/转换/reference 配置/epNN-prompts -->
<!-- 五要素：①编号原子步骤+显式状态定义（逐镜转换卡+槽位配置）+合规检（机械门+语言音色子句）+静默迭代（机械门 FAIL 回改环）+验收判据（VC 表） -->
<!-- 交互：默认 interaction_mode: silent——全程零视频调用零秒数消耗；唯一合法打断=Rule 28 D6；批次末单份收尾报告 -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：把哪一集的哪些镜头行转换为可投生成的视频提示词与 spec，达成标准（机械门全过+逐镜转换卡齐+spec 登记）]

## 任务分型（三选一）
| 型 | 场景 | 差异 |
|----|------|------|
| A 全集转换 | 定稿剧本整集转词 | 按镜序逐镜 |
| B 局部重转 | 修正件/替换段转词 | P1 并入缺陷归因；同镜同槽位复用核对 |
| C 试水镜 | 单镜先行验证 | 天然 ≤1 件，机械门照过 |

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 原子闭环：五相顺序；上游镜头行必须来自已放行剧本（无放行=STOP）；转换卡未过机械门禁入 spec | Phase 链+放行指针 | task_plan |
| VC-2 | 显式状态定义：逐镜转换卡（镜号×说话描述×语言子句×音色子句×参考组槽位×负向集）；reference 配置 ≤5 张逐张点名（槽 1 风格锚/关键帧九宫格/角色 multiview/道具） | 转换卡 grep 逐镜 | prompts/ 提示词档案 |
| VC-3 | 合规检：语言锁（说话描述必带语言限定子句，三层优先级）+音色子句逐字抄角色卡+行驶镜强化负向+生成层零文字（弹幕/框=后期叠层零提及）+安全子句 | 逐镜合规核对行 | progress.md |
| VC-4 | 静默迭代：机械门 FAIL→回 P2/P3 修正环（静默）；同型 FAIL ≥2=子句固化 | 回改环计数 | progress.md |
| VC-5 | 验收判据（机械门）：参考图宽高比 0.4-2.5+disposition_ref 合规+关键帧模式仅用户点名锁首帧时启用且首帧 16:9+seed 可复现任务必传并登记 | 机械门校验输出（gen.py 前置校验口径） | 校验记录 |
| VC-6 | 登记收口：spec 落 tmp/<任务>/specs/+逐镜 URL/seed 台账位预留；废弃版归档 | spec 文件+登记行 | specs/+output 台账 |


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

### Phase 1: ① 镜头行映射
- [ ] 已放行剧本镜头行逐镜提取（画面行/说话描述/装备状态/出场角色）；产出=镜序清单（状态：待转换）
- **V-N:** VC-2, VC-1
- **Status:** pending
- **Executor:** 主进程（需剧本上下文）

### Phase 2: ② 逐镜转换卡组装
- [ ] 画面行→英文视频提示词（七要素保留）；语言子句按三层优先级取词；音色子句逐字抄角色卡；产出=转换卡草案（状态：待配参考）
- **V-N:** VC-2, VC-3
- **Status:** pending
- **Executor:** 写词执行体（子代理）

### Phase 3: ③ 参考组配置
- [ ] 逐镜 reference ≤5 张配置（按槽位规范逐张点名：风格锚/关键帧九宫格/角色 multiview 唯一件/道具 sheet）；关键帧模式仅在用户点名锁首帧时配置；产出=完整转换卡（状态：待机检）
- **V-N:** VC-2, VC-5
- **Status:** pending
- **Executor:** 写词执行体/主进程复核

### Phase 4: ④ 机械门校验
- [ ] 逐镜机械门（比例 0.4-2.5/disposition_ref/首帧比例/seed）；FAIL 回 P2/P3 环（静默）；产出=全过卡池（状态：待登记）
- **V-N:** VC-5, VC-4
- **Status:** pending
- **Executor:** 主进程机械校验（白名单③，校验命令只读）

### Phase 5: ⑤ spec 登记收尾
- [ ] 逐镜 jobs 写入 spec（gen.py 规格：镜号×卡×refs×参数×seed）；台账位预留；单份收尾报告（逐镜清单+机械门结论+下游发批前置提示：本 spec 投产前须过 video-type 人工门）
- **V-N:** VC-6, VC-5
- **Status:** pending
- **Executor:** 主进程

## 🔗 隔离与静默纪律
- 组词（P2/P3）与机械门（P4）分离；本模板全链零视频调用——spec 投产属 video-type 域，其人工门不在本模板内
- 静默环：机械门 FAIL 回改不呈送中间态；用户可见=批次末收尾报告
- 同型 FAIL ≥2 → 子句固化进 prompts/ 模板件（当日）

## 📚 必要知识储备（均仓相对路径或技能名）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 转换基线 | 元素优先协议（reference 混交/关键帧模式边界/行驶强化负向） | AGENTS.md 约束 9；prompts/structured-shot-template.md | 必读 | ☐ |
| 槽位 | 参考槽位规范 v2.3 | prompts/reference-slots-v2.md | 必读 | ☐ |
| 机械门 | gen.py 比例 0.4-2.5/disposition_ref/规格 | tools/README.md | 必读 | ☐ |
| 语言音色 | 语言锁三层+音色子句（逐字抄卡） | AGENTS.md 约束 11/12；assets/<series>/cards/characters/ | 必读 | ☐ |
| 判定层 | review-refgroup/review-prompt 技能 | 仓库技能层 .zcode/skills/videop1-review-*/ | 参考 | ☐ |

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
| ep01-prompts.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2 |

**完整示例（可直接查看、可比对）**：

```json
{
  "shot_id": "S01",
  "prompt_en": "A character walks through a sample scene at dusk, medium tracking shot",
  "language_clause": "对白使用中文",
  "voice_clause": "清亮少年音",
  "reference_slots": ["style-anchor.png", "keyframe-01.png", "character-a-multiview.png"],
  "negative": ["文字", "水印", "多余肢体"],
  "status": "待机检"
}
```

**可复用模板（占位符版，供执行期复制）**：

```json
{
  "shot_id": "<PLACEHOLDER>",
  "prompt_en": "<PLACEHOLDER>",
  "language_clause": "<PLACEHOLDER>",
  "voice_clause": "<PLACEHOLDER>",
  "reference_slots": ["<PLACEHOLDER>"],
  "negative": ["<PLACEHOLDER>"],
  "status": "<PLACEHOLDER>"
}
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
