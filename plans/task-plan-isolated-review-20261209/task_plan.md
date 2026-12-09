<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-plan-isolated-review-20261209

- task_id: `task-plan-isolated-review-20261209`
- 时间: created_at=2026-12-09T17:43:39Z / updated_at=2026-12-09T18:37:04Z
template_type: l0-lite
template_ref: templates/json/l0-lite.template.json
plan_tier: l0-lite
execution_lane: L0
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 B19「规范基线扫描」；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-spec-baseline.sh --scan /mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209


## 🎯 用户需求原文
- **R1（目标）** 为当前项目的 计划做隔离审查 也就是当产出计划方案后不要急着让用户审查正确的方案是 产出初始方案后放在子代理中做一个审查 比如第一性等原理理论引入来审查方案 比如当前的 review-library 下面放入skill 这种做法可用 但是完全违背了设计简单化 无端的引入了一个目录 给后期维护 安装都引入不必要的负担 因为如果和其他skill放入一样目录可以确保 完全复用之前的所有步骤 还有就是根本没有任何收益 其他就是 计划的审查也可以发现其他弊端来避免初期引入错误 导致无效工作或者引入错误 总之就是单独子代理审核计划可以减少错误的出现率
- **R2（目标）** 所有方案都不是跳过审核的缘由 必须要求走审核
- **R3（手段）** 我只是让完成对产出计划的子代理审核你你做这么多有必要吗 是否已经完全偏移了工作（范围纠正：只做子代理审核计划，不扩大）

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | 设计通道实际激活（SP/OS/plan-mode） | [ ] | 必须实际走任一已登记设计通道并记录激活标记 + 非空 artifact：[sp-activate:<brainstorming｜writing-plans>] / [os-activate:<openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] / [plan-mode] 或 [plan-mode:<步骤>]（含 approved/ExitPlanMode）/ [plan-activate:plan-mode]；唯一事实源=scripts/lib/design_channels.py；仅探测/N/A 不通过 |
| B8 | worktree核验或EXEMPT声明 | [ ] | 实现类需worktree；明确豁免写EXEMPT |
| B9 | Git基线快照（首次写入前） | [ ] | B9证据读.git-baseline.json |
| B12 | SP/OS 技能承接收据（技能->产物） | [ ] | 必须实际调用 SP/OS 具体步骤并记录 [sp-os-receipt] <skill> -> <artifact>（含 -> 或 →，产物非空）；裸探针可达/SP/OS:N/A 不通过 |
| B13 | Spec路由命中终判 | [ ] | 命中路由须有route-receipts.jsonl末行 |
| B14 | 根因/风险线索包或N/A | [ ] | 修复类PASS+后续任务；非修复类N/A+理由 |
| B19 | 规范基线扫描 | [ ] | spec-scan/.spec-baseline侧车 |

### 每个 Phase（开工→翻转）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| R1 | 开工前回顾本Phase服务哪条原话 | [ ] | 重读user-session-log最新条目；偏离先纠正再开工 |
| B1 | 修改后验证留痕 | [ ] | 无改动写[recheck:N/A] |
| B10 | Git修改后备份（S-unit/Phase） | [ ] | 侧车有checkpoint |
| B11 | Git差异分析与处置（unresolved=0） | [ ] | last_diff.unresolved=0 |

### 收尾期（outcome 前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| B3 | 终验VC全部通过 | [ ] | 全部VC pass |
| B4 | 收尾回读对账 | [x] | 全量回读专档#1→最新 |
| B7 | 对齐核查 | [ ] | 复用ALIGN-ANCHOR门 |
| B17 | 口径对齐 | [ ] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [ ] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [ ] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [ ] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [ ] | .spec-final.json PASS |
| A1 | 分析/调研/提案委派登记或N/A | [ ] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Skill Activations
- (none): 无额外卫星激活

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 为当前项目的 计划做隔离审查 也就是当产出计划方案后不要急着让用户审查正确的方案是 产出初始方案后放在子代理中做一个审查 比如第一性等原理理论引入来审查方案 比如当前的 review-library 下面放入skill 这种做法可用 但是完全违背了设计简单化 无端的引入了一个目录 给后期维护 安装都引入不必要的负担 因为如果和其他skill放入一样目录可以确保 完全复用之前的所有步骤 还有就是根本没有任何收益 其他就是 计划的审查也可以发现其他弊端来避免初期引入错误 导致无效工作或者引入错误 总之就是单独子代理审核计划可以减少错误的出现率 | VC1, VC5 |  |
| R2 | 目标 | 所有方案都不是跳过审核的缘由 必须要求走审核 | VC5 |  |
| R3 | 手段 | 我只是让完成对产出计划的子代理审核你你做这么多有必要吗 是否已经完全偏移了工作（范围纠正：只做子代理审核计划，不扩大） | VC2, VC3, VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 只改文档与入口文本：Rule 109 去豁免并加第一性透镜；入口加三步核心步骤并同步生成器；工作流两处改为必审；CHANGELOG 一行 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 计划初稿先过子代理隔离审查（最小改动） | 只改文档与入口文本：Rule 109 去豁免并加第一性透镜；入口加三步核心步骤并同步生成器；工作流两处改为必审；CHANGELOG 一行 | VC1 至 VC5 逐条实跑为 pass，证据见 verification.md | S1, S2, S3, S4, S5 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 实施与验证 | 2026-12-09T17:47:18Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC5 |
| R2 | VC5 |
| R3 | VC2, VC3, VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 判例回放：v100 原计划节选单独交审查体、只用五问透镜，结论为 REJECTED 且含存放位置问题 | test -s /mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209/audit/replay-v100.md && grep -q REJECTED /mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209/audit/replay-v100.md |  |
| VC2 | 入口文件不超过 20000 字节 | test $(wc -c < /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md) -le 20000 |  |
| VC3 | 生成器语法正确且文本常量与三处注入点齐全 | bash -n /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh && test $(grep -c AUDIT_CORE_BLOCK /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh) -ge 4 |  |
| VC4 | 工作流两处不再出现免审计口径 | grep -q 仍须过计划独立审计体 /mnt/data/dev/task-planner-skill/skills/task-planner/references/plan-workflow-part02.md && ! grep -q 免计划独立审计体 /mnt/data/dev/task-planner-skill/skills/task-planner/references/plan-workflow-part02.md |  |
| VC5 | Rule 109 无豁免且 109.9 第一性透镜在位 | test $(grep -c "^109\.3 \*\*无豁免\*\*" /mnt/data/dev/task-planner-skill/skills/verification-gate/references/critical-rules-verification.md) -eq 1 && test $(grep -c "^109\.9 \*\*第一性透镜" /mnt/data/dev/task-planner-skill/skills/verification-gate/references/critical-rules-verification.md) -eq 1 && ! grep -q "^109\.3 \*\*分档豁免" /mnt/data/dev/task-planner-skill/skills/verification-gate/references/critical-rules-verification.md |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 实施与验证
- **Status:** complete
- **Started:** 2026-12-09T17:47:18Z
- **Executor:** executor-subagent、main-process
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] Rule 109：去豁免与第一性透镜（109.2 改为任何计划或方案稿并加初稿插入点与初稿输入包；109.3 改为无豁免；109.6 去掉豁免留痕；新增 109.9 五问透镜；Why 段同步） | executor-subagent | skills/verification-gate/references/critical-rules-verification.md | VC5 | 10min | 1f/20l/10min | 无 | - [parallel-group:否] | pending |
| S2 | [P1] 入口三步核心步骤与生成器同步（SKILL.md 模板执行链之后注入三步区块；install-stub.sh 新增文本常量并在三处注入点注入，不改脚本逻辑） | executor-subagent | skills/task-planner/SKILL.md skills/task-planner/lib/install-stub.sh | VC2 与 VC3 | 10min | 2f/30l/10min | 无 | - [parallel-group:否] | pending |
| S3 | [P1] 工作流两处改为必审（part01.md:45-50 与 part02.md:63 把分档豁免、mini 免审计体改为必审） | executor-subagent | skills/task-planner/references/plan-workflow-part01.md skills/task-planner/references/plan-workflow-part02.md | VC4 | 5min | 2f/12l/5min | 无 | - [parallel-group:否] | pending |
| S4 | [P1] CHANGELOG 加一行（按文件既有格式在顶部加一行） | executor-subagent | CHANGELOG.md | git diff 仅新增一行 | 2min | 1f/2l/2min | 无 | - [parallel-group:否] | pending |
| S5 | [P1] 验证：判例回放与各验证条目实跑（v100 原计划节选单独交审查体只用五问透镜；VC1 至 VC5 逐条实跑） | main-process | plans/task-plan-isolated-review-20261209/audit/replay-v100.md | VC1 至 VC5 全部 pass | 8min | 1f/20l/8min | 无 | - [parallel-group:否] | pending |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 B19「规范基线扫描」；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-spec-baseline.sh --scan /mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(d701f1b) |

## Decisions Made
| Decision | Rationale |
|---|---|
| [plan-mode:approved] artifact=/mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209/approved-plan.md | 本任务的设计通道=plan mode，计划经用户 2026-12-10 批准；未使用 Superpowers / OpenSpec 技能。证据锚 /mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209/approved-plan.md:3 |
| [lane-L0] 单 commit 惯例外声明：本任务非单单提交。主体改动 94d721cc（合并 d701f1b7）；对齐检查发现 plan-workflow-part01.md 首句残留 L1+ 口径，另有一次修复提交 3fb114de（合并 69b0814d）；另有计划台账提交。 | 非单单提交的机理由：给执行体的改动清单只点了子条、漏了同一步骤的首句，属清单遗漏，由收尾对齐检查发现后补修。证据锚 skills/task-planner/references/plan-workflow-part01.md:45 |
