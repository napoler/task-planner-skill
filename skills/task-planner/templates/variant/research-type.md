# Task Plan: [调研任务名称]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/research.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: research -->
<!-- template_meta: {"type": "research", "name": "调研分析", "summary": "调研型模板，适用于关键词调研、SERP 分析与竞品研究。", "scenarios": ["关键词调研", "SERP 分析", "竞品研究", "资料检索调研"], "features": ["Code Review 配置", "Verification Contract", "工具选择与编排", "Phases", "Drift Log"]} -->
<!-- 调研型模板 — 适用于关键词调研/SERP分析/竞品研究 -->
<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话描述调研目标]
## 🔍 Code Review 配置
| 字段 | 值 |
|------|-----|
| `code_review` | `n/a` / `required` |
| `对齐审查` | `[登记]` | Rule 42.6 消费：完成前跑 alignment-review;变更记录随交付落盘;mini 豁免 |
| `自动超时默认项` | `[询问点: 默认选项/超时值]` | Rule 44 消费：默认项+超时 5 分钟;低区分度 44.2 直接裁决;mini 豁免 |
| `质量审查工具` | `[检测结论]` | Rule 42 消费：42.2 四级检测登记;执行期用登记工具;mini 豁免 |
## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 调研策略 ≥3 种 | grep `_channel_attempts[]` findings.md | findings.md |
| VC-2 | 至少 2 个独立数据源 | ls research/ | research/ |
| VC-3 | 数据完整性检查通过 | jq '.data | length' research_data.json | research_data.json |
| VC-4 | 关键词覆盖率 ≥80% | python3 scripts/keyword_coverage.py | tmp/coverage-report.json |
| VC-5 | 无重复/冲突数据 | diff <(sort data1) <(sort data2) | tmp/diff-output.txt |
**终验规则**：
- 全部 VC 通过 → COMPLETE
- VC 通过但有已知遗漏 → PARTIAL
- ≥1 VC 失败且重试 3 次无效 → BLOCKED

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
| 研究数据 | data/{site}/{id}/research/* | 其他站点数据 |
| 临时文件 | tmp/research-* | 根目录临时文件 |
| 计划文件 | plans/{task-id}/* | 其他 plan 目录 |
## 📚 必要知识储备（任务知识库对齐 — 开工前必填）

> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。

| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|------|-----------|--------------------------------|---------|--------|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
| 领域权威文献 | 综述/白皮书/竞品公开资料 | URL/书目 | 参考 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- **调研需求三态（Rule 75.1）**：本模板任务默认 NET-RESEARCH——调研策略制定 Phase 必须登记检索关键词+渠道（63.2 四步链）+预期产出形态到计划「🔍 调研需求与检索计划」区块
- **现成方案/资料优先（Rule 75.3）**：调研动手前必须先检索现成资料/类似研究（官方文档/GitHub/竞品公开资料）——评估借鉴/适配后落地，禁重复造轮子，未检索就自研=违规
## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
逐 Phase 登记工具面与理由;Executor 字段仍是委派门控机器事实源;mini 豁免
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |
## Phases
### Phase 1: 调研策略制定
- [ ] 确定 ≥3 种搜索策略（关键词/Bing/文档）
- [ ] 记录 `_channel_attempts[]` 到 findings.md
- [ ] 确认数据源列表
- [ ] 知识储备必读项已确认可获取(勾选「必要知识储备」表"已确认"列)
- **Status:** pending
- **Executor:** research-assistant（sonnet-1）
### Phase 2: 数据收集
- [ ] 执行策略 1：{strategy-1}
- [ ] 执行策略 2：{strategy-2}
- [ ] 执行策略 3：{strategy-3}
- [ ] 验证数据来源完整性
- **Status:** pending
- **Executor:** research-assistant（sonnet-1）
### Phase 3: 数据清洗与验证
- [ ] 去重检查
- [ ] 冲突检测
- [ ] 覆盖率计算
- **Status:** pending
- **Executor:** code-runner-agent（mini）（例外理由:数据清洗/验证为脚本执行型工序,非调研路由组执行体;路由组权威见 template-mapping.md:268）
### Phase 4: 结果整合
- [ ] 合并调研结果
- [ ] 生成 summary.md
- [ ] 标注关键发现
- **Status:** pending
- **Executor:** research-assistant（sonnet-1）
### Phase 5: 交付验证
- [ ] 逐条复验 VC
- [ ] 输出调研报告
- **Status:** pending
- **Executor:** 主进程（例外理由:编排与交付属主进程白名单）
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
每次 Agent() 派发前填一行;子代理返回后 Read 产出+findings 回填双条件才勾 verify_done(Rule 22.5)
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|------|--------------|----------------|------|---------------|---------------|--------------|----------------|
| 1 |  |  |  | queued |  |  |  |  |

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
| research_data.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2, VC-3, VC-4 |

**完整示例（可直接查看、可比对）**：

```json
{
  "topic": "示例主题",
  "data": [
    {"keyword": "示例关键词A", "volume": 1200, "source": "官方文档"},
    {"keyword": "示例关键词B", "volume": 800, "source": "竞品公开资料"}
  ],
  "coverage": 0.86
}
```

**可复用模板（占位符版，供执行期复制）**：

```json
{
  "topic": "<TOPIC>",
  "data": [
    {"keyword": "<KEYWORD_1>", "volume": "<VOLUME_INT_1>", "source": "<SOURCE_1>"},
    {"keyword": "<KEYWORD_2>", "volume": "<VOLUME_INT_2>", "source": "<SOURCE_2>"}
  ],
  "coverage": "<COVERAGE_FLOAT_0_TO_1>"
}
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
