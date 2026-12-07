# Task Plan: [音频配音对齐任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,执行范围限制,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/audio-voice.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: audio-voice -->
<!-- template_meta: {"type": "audio-voice", "name": "音频配音对齐", "summary": "声音工序：音色声明核对→语言锁核对→TTS 声线表→对齐核查→登记；纯文本层零生成调用。", "scenarios": ["配音制作", "音色核对", "TTS 声线表建立", "对白对齐核查", "角色换声"], "features": ["声线参数表", "语言锁与音色逐字合规检", "对白对齐核查单", "Verification Contract", "五原子步骤 Phases"]} -->
<!-- 声音工序：音色声明核对→语言锁核对→TTS 声线表→对齐核查→登记。边界：纯文本/配置层零生成调用（Agnes 视频 API 无音色/对白通道——成片音轨=模型自渲染环境音，对白与音色由后期 TTS 兑现）；台词文本层入 script-dev-type。触发词：配音/音色/TTS/声线/对齐 -->
<!-- 五要素：①编号原子步骤+显式状态定义（声线参数表+对齐核查单）+合规检（语言锁三层+音色逐字）+静默迭代（对齐 FAIL 回改环）+验收判据（VC 表）；交互：默认 interaction_mode: silent——核查回改环静默；唯一合法打断=音色基线冲突（改声=换声纪律须用户确认）与 Rule 28 D6 -->
<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：为哪集/哪批台词建立声线参数表并完成对白对齐核查，达成标准（逐角色声线锁定+逐条对齐核查过+登记）]

## 任务分型（三选一）
| 型 | 场景 | 差异 |
|----|------|------|
| A 新集建表 | 新一集台词配音准备 | 全角色声线表 |
| B 换声 | 角色声线变更 | P1 并入变更登记+在途任务通知 |
| C 对齐核查 | 成片口型/字幕核对 | P1 直入 P4 |
## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 原子闭环：五相顺序；声线表未锁定禁启动配音合成（未锁定=STOP） | Phase 链+锁定行 | task_plan |
| VC-2 | 显式状态定义：声线参数表逐角色（角色×声线定值×英文音色子句[逐字抄角色卡]×TTS 参数位）；角色语言表逐角色 | 声线表 grep 逐角色 | progress.md/登记件 |
| VC-3 | 合规检：语言锁三层优先级（行级标签＞角色语言表＞系列默认中文）逐条核对；音色子句与角色卡逐字一致（临场改写=FAIL）；说话描述镜必带语言+音色子句 | 核对行（镜×台词×语言×音色） | progress.md |
| VC-4 | 静默迭代：对齐 FAIL（口型语言观感/字幕错位）回改环静默；换声须用户确认（合法打断）后走变更登记+通知在途 | 回改环计数+变更登记 | progress.md |
| VC-5 | 验收判据：逐条台词对齐核查（台词行×配音段×时码×口型语言观感结论）；默认中文达成（非中文角色按表豁免并登记） | 核查单逐条 | 核查单 |
| VC-6 | 登记收口：声线表/语言表归档登记；换声变更记录（角色卡变更记录+在途任务通知行）；判例入 docs/experience/ | 登记行 | 角色卡+docs/experience/ |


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

### Phase 1: ① 音色声明核对
- [ ] 剧本音色声明块逐角色核对（与角色卡声线字段逐字一致）；缺块/漂移=回 script-dev 域补正（STOP 路由）；产出=音色核对行（状态：待建表）
- **V-N:** VC-2, VC-3
- **Status:** pending
- **Executor:** 判定执行体（子代理核对）+主进程复核

### Phase 2: ② 语言锁三层核对
- [ ] 逐条台词语言判定（行级标签＞角色语言表＞默认中文）；非中文角色按表豁免登记；产出=语言核对行（状态：待建表）
- **V-N:** VC-3, VC-5
- **Status:** pending
- **Executor:** 判定执行体

### Phase 3: ③ 声线参数表锁定
- [ ] 逐角色声线定值+英文音色子句+TTS 参数位回填；全角色锁定登记行（未锁定禁合成）；产出=声线表（状态：locked）
- **V-N:** VC-2, VC-1
- **Status:** pending
- **Executor:** 主进程

### Phase 4: ④ 对齐核查
- [ ] 逐条台词核查（配音段×时码×口型语言观感×字幕一致性——字幕/界面文本=后期叠层零生成核对）；FAIL 回改环（静默）；换声冲突=STOP 用户确认（合法打断）
- **V-N:** VC-5, VC-4
- **Status:** pending
- **Executor:** 核查执行体+主进程复核

### Phase 5: ⑤ 登记收尾
- [ ] 声线表/语言表归档登记；换声变更记录+在途通知；单份收尾报告（逐角色+逐条核查结论）
- **V-N:** VC-6, VC-5
- **Status:** pending
- **Executor:** 主进程

## 🔗 隔离与静默纪律
- 核对执行体独立于写词执行体；主进程复核=仲裁
- 静默环：对齐回改不呈送中间态；用户可见=换声确认、批次末收尾报告
- 换声纪律：角色卡变更记录+在途任务通知，双落登记

## 📚 必要知识储备（均仓相对路径或技能名）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 音色规范 | 音色一致性锁（字段/子句/TTS 兑现边界） | AGENTS.md 约束 12；docs/CHARACTER.md §3/§5 条款 7 | 必读 | ☐ |
| 语言锁 | 三层优先级+语言子句 | AGENTS.md 约束 11；script-craft V8 | 必读 | ☐ |
| 剧本源 | 音色声明块+台词行 | docs/series/<id>/epNN-script | 必读 | ☐ |
| 角色卡 | 声线字段逐字源 | assets/<series>/cards/characters/ | 必读 | ☐ |
| 后期 | 直播框/字幕/弹幕=后期叠层纪律 | 系列内 live-ui 规范；outline 界面条款 | 参考 | ☐ |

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
| voice-params.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2 |

**完整示例（可直接查看、可比对）**：

```json
{
  "episode": "ep01",
  "voices": [
    {"character": "示例角色", "voice": "清亮少年音", "voice_clause_en": "bright youthful voice", "tts": {"rate": 1.0, "pitch": 0}}
  ],
  "language_default": "中文",
  "status": "locked"
}
```

**可复用模板（占位符版，供执行期复制）**：

```json
{
  "episode": "<PLACEHOLDER>",
  "voices": [
    {"character": "<PLACEHOLDER>", "voice": "<PLACEHOLDER>", "voice_clause_en": "<PLACEHOLDER>", "tts": {"rate": "<PLACEHOLDER>", "pitch": "<PLACEHOLDER>"}}
  ],
  "language_default": "<PLACEHOLDER>",
  "status": "<PLACEHOLDER>"
}
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
