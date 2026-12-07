<!-- template_type: deployment -->
<!-- template_meta: {"type": "deployment", "name": "部署配置", "summary": "部署/CI/CD/Docker/k8s/nginx/cron/基础设施配置，达成健康、可访问、可回滚状态。", "scenarios": ["CI/CD 配置", "Docker 镜像构建", "k8s 部署", "nginx 配置", "基础设施即代码变更"], "features": ["Verification Contract", "执行范围限制", "Phases", "运行中基础设施强制 worktree 隔离", "Goal 单元表"]} -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/deployment.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- 适用场景: CI/CD 配置、Docker 镜像、k8s 部署、nginx 配置、cron 任务、环境变量、基础设施即代码 -->
<!-- 触发关键词: 部署/CI/CD/Docker/k8s/nginx/cron/基础设施/terraform/ansible -->
<!-- 隔离: 涉及运行中基础设施 = §十一 P0 必 worktree(路径=<project-root>/tmp/worktrees/<task-id>, Rule 100 临时目录统一;tmp/ 入 .gitignore) -->
<!-- 推荐 subagent: executor (sonnet-1) + code-runner-agent;无专门 devops agent 时 general-purpose -->

# Task Plan: [部署任务名称]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,DriftLog,委派统计,SubagentHandoff登记表,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话:部署/配置什么(应用版本/服务/中间件/配置),达成什么状态(健康/可访问/可回滚)]

## ✅ Verification Contract

| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 部署前 staging 验证通过 | staging 端点 200 + 关键流程冒烟 | staging URL 输出 |
| VC-2 | 健康检查端点 200 | `curl /health` 或 `kubectl get pods` | `tmp/health-check.txt` |
| VC-3 | 回滚预案就绪(蓝绿/版本回退) | 回滚脚本 + 上一版本镜像 tag 保留 | `tmp/rollback-plan.md` |
| VC-4 | 配置变更可审计(diff 落盘) | `git diff` config 文件 + 提交记录 | `git log --stat` |
| VC-5 | 部署后无告警(日志/metric 正常) | 监控面板 + 错误率 ≤基线 | 监控截图 / alert 日志 |

**终验规则**:
- 全部 VC 通过 → COMPLETE
- VC-2 失败 = 部署未生效 = BLOCKED 升级用户
- VC-3 缺失 = 无回滚能力 = PARTIAL(高风险)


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
| 配置 | [如 Dockerfile / k8s/*.yaml / nginx.conf] | 其他无关配置 |
| 脚本 | [如 deploy.sh / rollback.sh] | 其他脚本 |
| CI/CD | [如 .github/workflows/*.yml / .gitlab-ci.yml] | 其他 |
| 文档 | [如 RUNBOOK.md / DEPLOY.md] | 其他 |

**强制约束**:
- 部署脚本必须先在 staging 验证,禁止直接上生产
- 回滚脚本必须与部署脚本成对存在
- 配置变更必须经 git commit 落盘,禁止直接 SSH 改线上

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）

> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。

| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|------|-----------|--------------------------------|---------|--------|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 运维 runbook/配置规范 | 部署环境基线与回滚规范 | 内部路径/URL | 必读 | ☐ |

**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。

- **调研需求三态判定（Rule 75.1/75.3）**：本模板任务默认`必需`（NET-RESEARCH）——部署/配置类任务必须先查官方文档（Docker/k8s/nginx/CI 官方示例）与社区成熟方案,禁凭记忆直接写配置;检索关键词+渠道+预期产出登记到计划「🔍 调研需求与检索计划」区块

## Current Phase
Phase 1

## Phases

### Phase 1: 环境清单 + staging 准备
- [ ] 派 `Agent(subagent_type: executor)` 列环境清单(staging/prod/区域/网络/密钥)
- [ ] staging 环境预演脚本就绪
- [ ] 输出环境清单到 `tmp/env-inventory.md`
- [ ] 知识储备必读项已确认可获取(勾选「必要知识储备」表"已确认"列)
- **Status:** pending
- **Executor:** executor（sonnet-1）

### Phase 2: 配置变更(infra as code)
- [ ] 派 `code-assistant` 或 `executor` 改 Dockerfile / k8s yaml / nginx conf
- [ ] 配置文件全部 git 落盘(禁止 SSH 直改)
- [ ] 镜像/包版本号清晰可追溯(git tag 或 registry tag)
- **Status:** pending
- **Executor:** executor（sonnet-1）

### Phase 3: staging 验证
- [ ] 部署到 staging
- [ ] 派 `code-runner-agent` 跑冒烟测试 + 健康检查
- [ ] staging 通过 → 进入生产;否则修复配置直到通过
- **Status:** pending
- **Executor:** code-runner-agent（mini）

### Phase 4: 生产部署(蓝绿/灰度)
- [ ] 备份当前生产版本(镜像 tag / 配置快照)
- [ ] 灰度发布(按比例切流 1% → 10% → 100%)
- [ ] 写 rollback.sh 脚本(回退到上一版本)
- **Status:** pending
- **Executor:** executor（sonnet-1）

### Phase 5: 部署后监控 + 收尾
- [ ] 监控告警阈值检查(错误率/延迟/资源)
- [ ] CI/CD 流水线更新(GitHub Actions / GitLab CI)
- [ ] RUNBOOK.md 更新(部署步骤/回滚步骤/常见问题)
- [ ] 派发 `drift-checker` 子代理偏移检查（Rule 61 载体）终验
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
| deploy-config.yaml | YAML | 见下方示例代码块 | 见下方模板代码块 | VC-2, VC-3 |

**完整示例（可直接查看、可比对）**：

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: demo-service
spec:
  replicas: 2
  image: registry.example.com/demo-service:1.4.0
  containerPort: 8080
  healthCheck: /health
  rollbackTag: 1.3.9
```

**可复用模板（占位符版，供执行期复制）**：

```yaml
apiVersion: <PLACEHOLDER>
kind: <PLACEHOLDER>
metadata:
  name: <PLACEHOLDER>
spec:
  replicas: <PLACEHOLDER>
  image: <PLACEHOLDER>
  containerPort: <PLACEHOLDER>
  healthCheck: <PLACEHOLDER>
  rollbackTag: <PLACEHOLDER>
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
