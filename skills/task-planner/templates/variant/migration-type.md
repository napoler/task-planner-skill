<!-- template_type: migration -->
<!-- template_meta: {"type": "migration", "name": "迁移升级", "summary": "Python→TS/Bun 迁移、框架升级、CLI 重写、Shebang 切换、API 协议迁移，达成行为等价。", "scenarios": ["Python→TS/Bun 迁移", "框架升级", "CLI 重写", "单语言→多语言切换", "API 协议迁移"], "features": ["Verification Contract", "执行范围限制", "Phases", "Goal 单元表", "行为等价验证"]} -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/migration.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- 适用场景: Python→TS/Bun 迁移、框架升级、CLI 重写、单语言→多语言、Shebang 切换、API 协议迁移 -->
<!-- 触发关键词: 迁移/升级/重写/切换/转换/兼容 -->
<!-- 推荐 subagent: executor (sonnet-1,跨步骤协调) + code-assistant -->
<!-- execution_lane: L1（默认 standard 全流程；迁移=功能性代码变更+跨文件级联，Rule 38.7 禁 L0；跨系统级大迁移由 init-session.sh/lane-detect.sh 机器升 L2） -->

# Task Plan: [迁移任务名称]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,DriftLog,委派统计,SubagentHandoff登记表,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话:从哪种实现迁移到哪种实现,达成什么效果(行为等价/性能提升)]

## ✅ Verification Contract

| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|----------|
| VC-1 | 旧实现已备份/锁定 | git tag 基线 tag + 归档路径 | `git tag --list "migration-baseline-*"` + 归档目录 |
| VC-2 | 新实现功能等价 | diff 行为对照表(≥90% 用例等价) | `tmp/migration-parity.md` |
| VC-3 | 双跑回归一致 | 新旧并行跑,输出 diff ≤5% | `tmp/dual-run-diff.txt` |
| VC-4 | 旧入口已下线/路由切换 | deprecation warning 或删除 | `grep -r "deprecated" 旧路径` |
| VC-5 | 文档已更新 | README/INSTALL 指向新入口 | git diff 文档 |

**终验规则**:
- 全部 VC 通过 → COMPLETE
- VC-2/VC-3 失败 → 行为漂移 = BLOCKED 升级用户
- VC-4 失败 = 旧入口未下线 = PARTIAL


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
| 旧实现 | [明确列出,如 src/legacy.py] | 其他无关文件 |
| 新实现 | [明确列出,如 src/new.ts] | 其他 |
| 路由/入口 | [如 package.json shebang / cli.sh] | 其他 |
| 文档 | [如 README.md / INSTALL.md / MIGRATION.md] | 其他 |

**强制约束**:
- 旧实现归档后才能进入切流阶段
- 旧入口下线必须含 deprecation 过渡期(除非用户显式说直接删除)

## 📚 必要知识储备

> 目的：对齐任务知识库。Phase 1 开工前逐项确认；`必读` 项无法获取 → STOP 记入 Errors。

| 类别 | 名称/主题 | 定位（路径/URL/版本） | 必读级别 | 已确认 |
|------|-----------|----------------------|---------|--------|
| 官方迁移指南 | 框架/语言官方升级文档 | URL + 版本号 | 必读 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |

**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并登记 Errors。

- **调研需求三态（Rule 75.1）**：本模板任务默认 NET-RESEARCH——涉及框架/语言迁移，需检索官方迁移指南与现成方案；调研策略 Phase 必须登记检索关键词+渠道+预期产出到计划「🔍 调研需求与检索计划」区块
- **现成方案优先（Rule 75.3）**：迁移动手前必须先检索现成迁移方案（官方文档/GitHub 同类迁移）——评估适配后落地，禁重复造轮子

## Current Phase
Phase 1

## Phases

### Phase 1: 旧实现基线锁定
- [ ] 派 `Agent(subagent_type: executor)` 扫描旧实现范围 + 依赖
- [ ] 创建 `git tag migration-baseline-<commit>`
- [ ] 旧代码归档到 `archive/legacy-<date>/`
- [ ] 记录基线行为快照(测试输出/接口签名)到 `tmp/baseline-snapshot.json`
- [ ] 知识储备必读项已确认(勾选「必要知识储备」表"已确认"列)
- **Status:** pending
- **Executor:** executor（sonnet-1）

### Phase 2: 新实现开发 + 双跑回归
- [ ] 派 `Agent(subagent_type: code-assistant)` 单文件改写
- [ ] 每步保持基线行为不漂移(对照 snapshot)
- [ ] 写双跑脚本 `tmp/dual-run.sh` 并行执行新旧实现
- [ ] diff ≤5% → 进入切流;否则修复新实现直到等价
- [ ] 记录新实现决策到 Decisions Made
- **Status:** pending
- **Executor:** executor（sonnet-1）

### Phase 3: 切流/路由切换
- [ ] 新实现主路径生效(默认调用新入口)
- [ ] 旧入口加 deprecation warning(过渡期)
- [ ] 检查 CLI 入口(若 CLI 迁移)
- **Status:** pending
- **Executor:** executor（sonnet-1）

### Phase 4: 文档更新 + 旧入口归档
- [ ] 更新 README.md / INSTALL.md / MIGRATION.md
- [ ] 记录迁移决策 + commit 引用
- [ ] 派 `drift-checker` 子代理偏移检查（Rule 61 载体）终验
- **Status:** pending
- **Executor:** executor（sonnet-1）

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
| migration-parity.md | Markdown 表格 | 见下方示例代码块 | 见下方模板代码块 | VC-2, VC-3 |

**完整示例（可直接查看、可比对）**：

```markdown
| 用例 | 旧实现输出 | 新实现输出 | 等价 | 证据 |
|------|-----------|-----------|------|------|
| --help | exit 0 + usage 文本 | exit 0 + usage 文本 | PASS | tmp/dual-run-diff.txt 行 3 |
| parse 空输入 | exit 1 + empty input | exit 1 + empty input | PASS | tmp/dual-run-diff.txt 行 9 |
| parse 合法 JSON | exit 0 + 对象 | exit 0 + 对象 | PASS | tmp/dual-run-diff.txt 行 14 |
```

**可复用模板（占位符版，供执行期复制）**：

```markdown
| 用例 | 旧实现输出 | 新实现输出 | 等价 | 证据 |
|------|-----------|-----------|------|------|
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
