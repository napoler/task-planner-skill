<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-lean-refine-20261202

- task_id: `task-lean-refine-20261202`
- 时间: created_at=2026-12-01T16:41:00Z / updated_at=2026-12-01T18:59:24Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted
- scope_boundary: enabled include=skills/lean-refine/**,skills/lean-refine/SKILL.md,skills/task-planner/SKILL.md,skills/task-planner/references/**,skills/task-planner/references/critical-rules.md,skills/task-planner/templates/**,skills/task-planner/templates/task_plan.md,skills/task-planner/scripts/**,skills/task-planner/scripts/selftest-lean-refine.sh,skills/plan-template-kit/**,skills/task-dispatch/**,examples/lean-refine-demo/**,examples/lean-refine-demo/reduction-report.md,examples/lean-refine-demo/before/run.sh,examples/lean-refine-demo/after/run.sh,plans/task-lean-refine-20261202/**,tmp/worktrees/task-lean-refine-20261202/** exclude=skills/task-planner/review-library/**

## 🎯 用户需求原文
- **R1（目标）** 新建一个专门 skill：在「不降低任何已有实现」前提下精简结果、消除多余冗余，降低屎山代码产出风险
- **R2（目标）** 把该步骤接入 task-planner 执行流程：任务大体完成/创作完成后、提交前做质量审查，清理垃圾代码与低质产出
- **R3（手段）** 精细实现：分类学完整、功能等价证据链、产出可审查报告实物

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 新建一个专门 skill：在「不降低任何已有实现」前提下精简结果、消除多余冗余，降低屎山代码产出风险 | VC1, VC2 |  |
| R2 | 目标 | 把该步骤接入 task-planner 执行流程：任务大体完成/创作完成后、提交前做质量审查，清理垃圾代码与低质产出 | VC4, VC5, VC6 |  |
| R3 | 手段 | 精细实现：分类学完整、功能等价证据链、产出可审查报告实物 | VC2, VC3 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 新技能 skills/lean-refine/（SKILL.md + references 分类学/协议/报告模板） | bash skills/task-planner/scripts/selftest-lean-refine.sh → PASS 12/12；产物 skills/lean-refine/SKILL.md |  |
| G2 | task-planner 接线：Rule + SKILL.md 收尾步骤 + 模板收口检查点 | bash skills/task-planner/scripts/selftest-lean-refine.sh → PASS 12/12；产物 skills/task-planner/SKILL.md |  |
| G3 | 可审查产出实物 examples/lean-refine-demo（before/after + reduction-report） | bash examples/lean-refine-demo/before/run.sh 与 bash examples/lean-refine-demo/after/run.sh 输出 diff → exit 0；产物 examples/lean-refine-demo/reduction-report.md |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 新技能 lean-refine | 新技能 skills/lean-refine/（SKILL.md + references 分类学/协议/报告模板） | VC1/VC2 | - | complete |
| G2 | task-planner 接线 | task-planner 接线：Rule + SKILL.md 收尾步骤 + 模板收口检查点 | VC4/VC5 | - | complete |
| G3 | 可审查实物 | 可审查产出实物 examples/lean-refine-demo（before/after + reduction-report） | VC3 | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P0 | complete |  |  | 侦查与设计定稿（含产出物实物） |  |  |
| P1 | complete |  |  | 新技能 lean-refine 内容落地 |  |  |
| P2 | complete |  |  | task-planner 接线（Rule/SKILL/模板） |  |  |
| P3 | complete |  |  | 回归、审查与收尾 | 2026-12-01T17:17:29Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC2 |
| R2 | VC4, VC5, VC6 |
| R3 | VC2, VC3 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 新技能入口存在且 frontmatter name=lean-refine | test -f skills/lean-refine/SKILL.md && grep -q "^name: lean-refine" skills/lean-refine/SKILL.md |  |
| VC2 | D1-D8 八类冗余逐类有判定条件+证据要求 | grep -c "^### D[1-8]" skills/lean-refine/references/candidate-taxonomy.md |  |
| VC3 | 示例实物可审查：before/after 差异明确、报告含 before/after 指标与等价证据 | test -f examples/lean-refine-demo/reduction-report.md && grep -q "等价证据" examples/lean-refine-demo/reduction-report.md |  |
| VC4 | 新 Rule 编号连续且被 SKILL.md 与模板交叉引用 | grep -n "Lean Refine\｜降复杂度精简" skills/task-planner/SKILL.md |  |
| VC5 | 收尾步骤定位在质量审查后、提交前，含跳过条件与证据要求 | grep -n "收尾\｜提交前" skills/task-planner/SKILL.md ｜ grep -i "lean\｜精简" |  |
| VC6 | 回归 FAIL 数不高于改动前基线 | bash skills/task-planner/scripts/run-selftests.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 0: 侦查与设计定稿（含产出物实物）
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R1/R3（新技能与可审查实物）→ VC1/VC2/VC3
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P0] 重叠技能/接线点侦查（两路只读侦查） | executor | skills/（只读） | 结论落 findings | 15min | 2f/60l/15min | brainstorming | - [parallel-group:yes] | pending |
| S2 | [P0] demo before 前半（构造重复/死代码夹具） | executor | examples/lean-refine-demo/before/common.sh,report_status.sh | bash -n | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S3 | [P0] demo before 后半（构造包装/文档漂移夹具） | executor | examples/lean-refine-demo/before/summary.sh,README.md | bash -n | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S4 | [P0] demo 入口与报告（行为快照入口+报告） | executor | examples/lean-refine-demo/before/run.sh,reduction-report.md | diff 前后输出为空 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S5 | [P0] demo after 前半（合并实现+内联） | executor | examples/lean-refine-demo/after/common.sh,report_status.sh | diff=0 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S6 | [P0] demo after 后半（复用实现+文档单一源） | executor | examples/lean-refine-demo/after/summary.sh,README.md | diff=0 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S7 | [P0] demo after 入口（保持入口不变） | executor | examples/lean-refine-demo/after/run.sh | diff=0 | 15min | 1f/20l/15min | 无 | - [parallel-group:no] | pending |

### Phase 1: 新技能 lean-refine 内容落地
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R1/R3（技能本体与分类学）→ VC1/VC2/VC3
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S8 | [P1] 技能入口（定位/触发/铁律/工作流） | executor | skills/lean-refine/SKILL.md | LR-01/02/07 | 15min | 1f/90l/15min | lean-refine | - [parallel-group:no] | pending |
| S9 | [P1] 分类学与协议（D1-D8 + S0-S5） | executor | skills/lean-refine/references/candidate-taxonomy.md,protocol.md | LR-03/04 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S10 | [P1] 报告模板（报告骨架） | executor | skills/lean-refine/references/report-template.md | LR-05 | 15min | 1f/90l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: task-planner 接线（Rule/SKILL/模板）
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R2（接入 task-planner 完成后/提交前）→ VC4/VC5
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S11 | [P2] Rule 124 与索引（追加 Rule + 索引行） | executor | skills/task-planner/references/critical-rules-part05.md,critical-rules.md | LR-06 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S12 | [P2] 纪元常量与 EN 断言（123→124） | executor | skills/task-planner/scripts/plan-constants.sh,selftest-enumerate-first.sh | selftest-enumerate-first PASS | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S13 | [P2] R121 断言与注册表（纪元断言同步+登记） | executor | skills/task-planner/scripts/selftest-rule-121-karpathy.sh,selftest-registry.tsv | selftest-rule-121/registry PASS | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S14 | [P2] 交付前步骤与渲染表（步骤指针+收尾表精简行） | executor | skills/task-planner/SKILL.md,skills/task-planner/scripts/planctl.py | LR-07/08 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S15 | [P2] 模板与计数（收尾表行+技能计数） | executor | skills/task-planner/templates/task_plan.md,AGENTS.md | LR-09 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S16 | [P2] 模板映射（refactor 路由登记） | executor | skills/plan-template-kit/references/template-mapping.md,template-mapping-mechanism.md | LR-12 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S17 | [P2] 执行体覆盖与守护（覆盖矩阵+12 断言） | executor | skills/task-dispatch/references/agent-coverage.md,skills/task-planner/scripts/selftest-lean-refine.sh | selftest-lean-refine 12/12 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |

### Phase 3: 回归、审查与收尾
- **Status:** complete
- **Started:** 2026-12-01T17:17:29Z
- **Executor:** executor
- **R 锚定**：R2（回归不退化）→ VC6
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S18 | [P3] 全量回归（合并 master 后全量 selftest） | executor | plans/task-lean-refine-20261202/ | 136/136 PASS | 15min | 1f/20l/15min | verification-gate | - [parallel-group:no] | pending |
| S19 | [P3] 合并与收尾（merge+清理+归档） | executor | plans/task-lean-refine-20261202/ | WORKTREE-CLOSE OK | 15min | 1f/20l/15min | 无 | - [parallel-group:no] | pending |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/lean-refine/**, skills/lean-refine/SKILL.md, skills/task-planner/SKILL.md, skills/task-planner/references/**, skills/task-planner/references/critical-rules.md, skills/task-planner/templates/**, skills/task-planner/templates/task_plan.md, skills/task-planner/scripts/**, skills/task-planner/scripts/selftest-lean-refine.sh, skills/plan-template-kit/**, skills/task-dispatch/**, examples/lean-refine-demo/**, examples/lean-refine-demo/reduction-report.md, examples/lean-refine-demo/before/run.sh, examples/lean-refine-demo/after/run.sh, plans/task-lean-refine-20261202/**, tmp/worktrees/task-lean-refine-20261202/** | skills/task-planner/review-library/** | plan+user | 2026-12-01T18:56:06Z |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 写入范围 | skills/**, examples/**, plans/**, tmp/worktrees/** | ~/.zcode/skills/**, ~/.agents/skills/** |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| conflict_scan | safe |
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-lean-refine-20261202 |
| branch | wt/task-lean-refine-20261202 |
| merge_back | merged(4183c788) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 新步骤只写散文无消费点，执行时被跳过 | 8 | 5 | 4 | 160 | 三处交叉引用+收尾证据行；必要时加轻量检查脚本 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 技能定位=执行型收尾精简，功能等价三证据（E1 行为输出/E2 接口面/E3 引用完整性）；分类学 D1-D8 | 与 code-quality-review（只审查）差异化；用证据防止借精简删功能（skills/lean-refine/references/candidate-taxonomy.md:16） |
| 接线三处：Rule 124 + SKILL.md 交付前步骤 + planctl/模板收尾清理表「精简」行；并新增静态 selftest 守护 | 散文条款需消费点与静态守护，否则执行时被跳过；采用文本+静态守护实现，对存量计划影响最小（skills/task-planner/SKILL.md:82） |
| 纪元 123→124，同步 SKILL.md 三处、索引、plan-constants 与两处 selftest 字面 | Rule 124 连续编号；R121-12 负断言要求 part05 最大编号=PLAN_EPOCH_MAX（skills/task-planner/scripts/plan-constants.sh:17） |
| 本仓库 verify.sh 的 6 项 FAIL 归因：5 项为源码领先部署位的预期 drift + 1 项为 worktree 内陈旧计划 mtime；非本次改动缺陷 | 基线工作树 verify 40/0；部署后应恢复 40/0，部署需用户授权（plans/task-lean-refine-20261202/lean-refine-report.md:1） |
| 归档暂缓：archive-plan.sh 以 live-owner 守卫拒绝（本会话仍在途），按 Rule 81 不强移，会话结束后重跑归档 | 守卫在途保护；计划已完成且 check-complete rc=0（plans/task-lean-refine-20261202/verification.md） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 新增 selftest-lean-refine.sh 未登记 selftest-registry.tsv，导致 registry/self-resolution/summary-readability 三测 FAIL | 1 | 追加 registry 行（含 dep_anchors），三测复跑全 PASS | 新增 selftest 的验收清单加入 registry 登记 |

## Goal: [一句话: 落地 Rule NN <规则名>（NN.1-NN.M 条款 + config 三档键 + 消费侧门控 + selftest 守护 + SKILL 联动），全量 selftest 0 FAIL 后合并回 master 并部署 3 实体位]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析;Executor 字段=委派门控机器事实源;mini 豁免）
| Phase | 命中工具面 | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## 📚 必要知识储备
| 类别 | 名称 | 定位 | 必读 |
|---|---|---|---|
| 项目内部 | 最近两轮规则块范式 / selftest 写法范式 / 三档键范式 | references/critical-rules.md 末尾; scripts/selftest-veto.sh; config.json 最新三档键 | ☑ |
| 项目内部 | 台账供料简报（Rule 编号账本+审计台账路径等） | `<plan-dir>/knowledge-brief.md` §2/§3/§5（台账路径锚供料，禁 prompt 内联基线） | ☑ |
- **调研需求三态（Rule 75.1）**：本模板任务默认 **可选**——规则增强主要操作仓库内部文件（条款/config/脚本/SKILL.md），通常无需网络调研；涉及新机制引入或外部标准参照时按 Rule 75.1 逐个判定调研触点
- [x] 项目内部 · 必读
- [x] 项目内部 · 必读

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理/主进程 Phase 数 | / |
| 主进程直做 Phase 清单 + 委派率 | （含例外理由; < delegation_rate_floor 默认 0.7 或白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|---|---|
| `total` | n/a（<一句理由>） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:无共享写 / Q3:能 |
| `rollback_point` | <worktree 分支，合并前可弃> |

## 🧩 输出示例与格式契约（Rule 113）
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `planctl add --section output_examples` 写入），由 `planctl render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| 规则条款.md | Markdown | 见下方示例代码块 | 见下方模板代码块 | VC-1, VC-2 |
**完整示例（可直接查看、可比对）**：
```markdown
### Rule 113 输出示例契约
113.1 凡声明输出格式的交付物必须登记完整示例。
113.2 示例须附同字段集的可复用模板。
113.3 机制：配置键 `output_example_enforce`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
**可复用模板（占位符版，供执行期复制）**：
```markdown
### Rule <NN> <规则名>
<NN>.1 <子条动词短语：触发条件与必填项>。
<NN>.2 <子条动词短语：示例与模板同构要求>。
<NN>.3 机制：配置键 `<CONFIG_KEY>`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
