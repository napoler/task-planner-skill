# Task Plan: [诊断任务名称]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/diagnostic.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: diagnostic -->
<!-- template_meta: {"type": "diagnostic", "name": "诊断分析", "summary": "诊断型模板，适用于 skill 审计、bug 排查与代码审查。", "scenarios": ["skill 审计", "bug 排查", "代码审查", "问题诊断定位"], "features": ["Code Review 配置", "Verification Contract", "执行范围限制", "工具选择与编排", "Phases"]} -->
<!-- 诊断型模板 — 适用于 skill 审计/bug 排查/代码审查 -->

<!-- plan_tier: standard -->
<!-- execution_lane: L1 -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话描述诊断目标]

## 🔍 Code Review 配置（Rule 37 代码组默认）
| 字段 | 值 |
|------|-----|
| `code_review` | `n/a`/`required` |
| `对齐审查` | `[登记]` Rule 42.6;mini 豁免 |
| `超时/质量审查` | `[登记]` Rule 42/44;mini 豁免 |

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 前置 Read 门完成（S59） | 所有相关文件已 Read | 工具调用记录 |
| VC-2 | 引用路径存在性验证（S64） | python3 tools/path_existence_validator.py | tmp/validator-output.json |
| VC-3 | 诊断报告含 evidence | path/size/mtime/sha256 | 诊断报告.md |
| VC-4 | 修复计划获用户授权 | 用户显式 "yes" | 对话记录 |
| VC-5 | 修改后验证通过 | Read 确认/测试通过 | 验证输出 |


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
| 目标 skill | {target-skill}/* | 其他 skill 文件 |
| 诊断报告 | tmp/diagnostic-* | 根目录临时文件 |
| 计划文件 | plans/task-{id}/* | 其他 plan 目录 |
| 测试副本 | tmp/{skill}.test-backup/* | 真实文件直接修改 |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors。

| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|------|-----------|--------------------------------|---------|--------|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 审计基线/历史 issue | 既有结论与已知问题清单 | 内部路径/URL | 参考 | ☐ |

**填写规则**：① `定位` 可唯一定位（绝对路径/URL+版本）；② `必读` 缺失 → 停止执行并登记 Errors；③ 引用格式对齐 SKILL.md 调研类强制引用格式。

- **调研需求三态（Rule 75.1）**：诊断型任务默认 **可选**——审计/bug 排查通常依赖项目内部证据，若涉及未知框架/外部缺陷则需网络调研；调研 Phase 须登记检索关键词+渠道+预期产出。

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
| Phase | 命中工具面 | 选择理由 |
|-------|----------|---------|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## Phases
### Phase 1: 诊断前置 Read 门（Standard 59）
- [ ] Read 目标 skill 全部相关文件（SKILL.md + references/*.md + config/*.json）
- [ ] **门控**：未 Read 全部文件 → 禁止进入诊断
- [ ] 知识储备必读项已确认可获取(勾选「必要知识储备」表"已确认"列)
- **Status:** pending
- **Executor:** debugger（sonnet-1）
### Phase 1.5: 引用路径存在性验证（Standard 64）
- [ ] 运行 `python3 tools/path_existence_validator.py <skill-dir> --scope all`
- [ ] 记录 P0 缺失和 P1 歧义
- [ ] **门控**：有 P0 缺失 → 阶段 2 必须包含修复计划
- **Status:** pending
- **Executor:** debugger（sonnet-1）
### Phase 2: 诊断报告
- [ ] R1-R8 调研 → C1-C5 证据完整性
- [ ] 56 标准审计 + Standard 39 Skill() 调用扫描
- [ ] 根因分析 → 产出诊断报告
- [ ] **门控**：诊断报告无 evidence → 回退重跑
- **Status:** pending
- **Executor:** debugger（sonnet-1）
### Phase 3: 修复实施
- [ ] 按优先级修复（P0 → P1 → P2）
- [ ] 完整性反思 Q1-Q9 + 参数同步 Q7-Q9
- [ ] Standard 54 Loop 决策 + 57 模板适配
- **Status:** pending
- **Executor:** code-assistant（haiku-1）
### Phase 4: 验证 + 总结
- [ ] 逐条复验 56 标准 + Standard 58 中文总结块
- [ ] Wait 完成强制核查（W1-W5）
- [ ] 交付结论：COMPLETE/PARTIAL/BLOCKED
- **Status:** pending
- **Executor:** code-runner-agent（mini）

## 🚨 Drift Log
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|
|      |          |        |      |
## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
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
| 诊断报告.md | Markdown 表格 | 见下方示例代码块 | 见下方模板代码块 | VC-1, VC-3 |

**完整示例（可直接查看、可比对）**：

```markdown
| 文件 | 现象 | 根因 | 证据(path/size/mtime/sha256) | VC |
|---|---|---|---|---|
| SKILL.md | 规则号与索引行不一致 | 上次改动漏同步索引 | skills/demo/SKILL.md / 412B / 2026-11-24T09:12:00Z / a1b2c3d4 | VC-1 |
```

**可复用模板（占位符版，供执行期复制）**：

```markdown
| 文件 | 现象 | 根因 | 证据(path/size/mtime/sha256) | VC |
|---|---|---|---|---|
| <FILE_PATH> | <SYMPTOM> | <ROOT_CAUSE> | <PATH> / <SIZE_B> / <MTIME_ISO8601> / <SHA256_PREFIX> | <VC_REF> |
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
