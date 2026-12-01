<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-lean-refine-activation-20261202

- task_id: `task-lean-refine-activation-20261202`
- 时间: created_at=2026-12-01T19:27:11Z / updated_at=2026-12-01T20:23:44Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted
- scope_boundary: enabled include=skills/task-planner/install.sh,skills/task-planner/lib/install-stub.sh,skills/task-planner/scripts/check-complete.sh,skills/task-planner/scripts/check-lean-refine.sh,skills/task-planner/scripts/selftest-lean-refine.sh,skills/task-planner/scripts/selftest-registry.tsv,skills/task-planner/SKILL.md,plans/task-lean-refine-activation-20261202/**,tmp/worktrees/task-lean-refine-activation-20261202/**,/home/terry/.zcode/skills/task-planner/SKILL.md,/home/terry/.zcode/skills/task-planner/scripts/check-lean-refine.sh exclude=skills/task-planner/review-library/**

## 🎯 用户需求原文
- **R1（目标）** 四个工具薄壳 SKILL.md（运行时加载面）必须包含 Rule 124 交付前精简步骤，端点不依赖碰巧读 references
- **R2（目标）** 增加运行期检查门：计划含代码改动且无 lean-refine 报告/SKIP 记录时可见（默认 warn，可 enforce 阻断）
- **R3（目标）** 重新部署并对账，实测部署位生效（薄壳/planctl/门/verify）

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 四个工具薄壳 SKILL.md（运行时加载面）必须包含 Rule 124 交付前精简步骤，端点不依赖碰巧读 references | VC1 |  |
| R2 | 目标 | 增加运行期检查门：计划含代码改动且无 lean-refine 报告/SKIP 记录时可见（默认 warn，可 enforce 阻断） | VC3 |  |
| R3 | 目标 | 重新部署并对账，实测部署位生效（薄壳/planctl/门/verify） | VC2, VC4, VC5 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 薄壳生成器注入 DELIVERY_BLOCK 并重生成四薄壳 | bash skills/task-planner/scripts/selftest-lean-refine.sh → PASS 20/20；产物 skills/task-planner/lib/install-stub.sh |  |
| G2 | 新增 check-lean-refine.sh 并接入 check-complete（warn 默认） | bash skills/task-planner/scripts/selftest-lean-refine.sh → PASS 20/20；产物 skills/task-planner/scripts/check-lean-refine.sh |  |
| G3 | 部署四位并实测：薄壳含 Rule 124、planctl 渲染精简行、门 fixture 生效、verify 40/0 | bash skills/task-planner/install.sh → verify 40 pass / 0 fail；产物 /home/terry/.zcode/skills/task-planner/SKILL.md |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 薄壳注入 | 薄壳生成器注入 DELIVERY_BLOCK 并重生成四薄壳 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |
| G2 | 运行期门 | 新增 check-lean-refine.sh 并接入 check-complete（warn 默认） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |
| G3 | 部署实测 | 部署四位并实测：薄壳含 Rule 124、planctl 渲染精简行、门 fixture 生效、verify 40/0 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 薄壳注入 Rule 124 |  |  |
| P2 | complete |  |  | 运行期检查门 |  |  |
| P3 | complete |  |  | 部署与对账实测 | 2026-12-01T19:31:49Z |  |
| P0 | complete |  |  | 诊断薄壳激活链 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
| R2 | VC3 |
| R3 | VC2, VC4, VC5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 四工具部署位 SKILL.md 均含 Rule 124 交付前步骤 | grep -l "Rule 124" /home/terry/.zcode/skills/task-planner/SKILL.md /home/terry/.claude/skills/task-planner/SKILL.md /home/terry/.agents/skills/task-planner/SKILL.md /home/terry/.config/opencode/skills/task-planner/SKILL.md |  |
| VC2 | 部署位 planctl 渲染收尾表含精简行 | grep -c "精简" /home/terry/.zcode/skills/task-planner/scripts/planctl.py |  |
| VC3 | 门 fixture：无报告可见/有报告 PASS/enforce 可阻断 | bash skills/task-planner/scripts/selftest-lean-refine.sh |  |
| VC4 | 全量 selftest FAIL 不高于基线 0 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC5 | 部署后 verify 40/0 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 薄壳注入 Rule 124
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R1 → VC1
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P1] 薄壳注入（DELIVERY_BLOCK 三模板） | executor | skills/task-planner/lib/install-stub.sh | 生成 shell 含交付前步骤 | 15min | 1f/90l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: 运行期检查门
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R2 → VC3
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] 运行期门与接线（新增门+接线） | executor | skills/task-planner/scripts/check-lean-refine.sh,skills/task-planner/scripts/check-complete.sh | LR-13..LR-19 | 15min | 2f/90l/15min | 无 | - [parallel-group:no] | pending |
| S4 | [P2] 门 selftest（20 断言） | executor | skills/task-planner/scripts/selftest-lean-refine.sh | 20/20 | 15min | 1f/90l/15min | 无 | - [parallel-group:no] | pending |

### Phase 3: 部署与对账实测
- **Status:** complete
- **Started:** 2026-12-01T19:31:49Z
- **Executor:** executor
- **R 锚定**：R3 → VC2/VC4/VC5
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] 部署与对账（install+四态实测） | executor | plans/task-lean-refine-activation-20261202/ | verify 40/0 | 15min | 1f/20l/15min | 无 | - [parallel-group:no] | pending |

### Phase 0: 诊断薄壳激活链
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R1/R2 → VC1/VC3
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P0] 诊断薄壳激活链（部署位取证） | executor | plans/task-lean-refine-activation-20261202/ | grep Rule 124 | 15min | 1f/20l/15min | 无 | - [parallel-group:no] | pending |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/install.sh, skills/task-planner/lib/install-stub.sh, skills/task-planner/scripts/check-complete.sh, skills/task-planner/scripts/check-lean-refine.sh, skills/task-planner/scripts/selftest-lean-refine.sh, skills/task-planner/scripts/selftest-registry.tsv, skills/task-planner/SKILL.md, plans/task-lean-refine-activation-20261202/**, tmp/worktrees/task-lean-refine-activation-20261202/**, /home/terry/.zcode/skills/task-planner/SKILL.md, /home/terry/.zcode/skills/task-planner/scripts/check-lean-refine.sh | skills/task-planner/review-library/** | plan+user | 2026-12-01T20:21:05Z |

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
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-lean-refine-activation-20261202 |
| branch | wt/task-lean-refine-activation-20261202 |
| merge_back | merged(60242725) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 新门误伤存量计划或 fail-closed 阻断 | 8 | 5 | 4 | 160 | 默认 warn；enforce 仅 env 开启；fixture 正负例 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 薄壳生成器注入 DELIVERY_BLOCK（三模板），不再依赖端点碰巧读 references | 部署位薄壳是运行时加载面（skills/task-planner/lib/install-stub.sh:68） |
| 新增运行期门 check-lean-refine.sh，接入 check-complete，默认 warn、env 可 enforce | 规则必须有机器消费点；warn 默认避免误伤存量计划（skills/task-planner/scripts/check-complete.sh:660） |
| 按 CR blocker 收紧方括号 SKIP 分支（同样要求冒号），env 档位非法回退 warn；仓库专属断言按形态计 SKIP | 审查实证可误放行（skills/task-planner/scripts/check-lean-refine.sh:81） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 门代码面正则带 $ 锚，多路径 include 漏判，本计划被误判纯文档 | 1 | 改词边界匹配；加 LR-15 多路径断言 | 范围类多值字段一律逐 token 匹配；fixture 覆盖多路径 |
| SKIP 判定正则过宽，日志文本 [lean-refine] … SKIP 无冒号被当成已登记（CR blocker） | 1 | 两分支均要求 SKIP 后冒号；LR-19 fixture 用原 blocker 形态 | 判定形态与文档登记格式一一对应；负例用真实误报形态 |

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
