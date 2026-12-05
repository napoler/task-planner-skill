<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-deploy-latest-20261205

- task_id: `task-deploy-latest-20261205`
- 时间: created_at=2026-12-05T00:50:07Z / updated_at=2026-12-05T01:05:38Z
template_type: mini-lite
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: l0-lite
execution_lane: L0
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：锁定计划；命令：bash /home/terry/.zcode/skills/task-planner/scripts/attest-plan.sh --plan-dir /mnt/data/dev/task-planner-skill/plans/task-deploy-latest-20261205


## 🎯 用户需求原文
- **R1（手段）** 用户指令「完成部署最新版本」：把 master HEAD 95880849 的 skills/ 源码部署到全部部署位（5 工具位核心+8 卫星+companion），含 zcode-posttooluse.sh 内容级陈旧修复
- **R2（手段）** 部署后对账通过：lib/verify.sh 输出 N pass / 0 fail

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

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 手段 | 用户指令「完成部署最新版本」：把 master HEAD 95880849 的 skills/ 源码部署到全部部署位（5 工具位核心+8 卫星+companion），含 zcode-posttooluse.sh 内容级陈旧修复 |  |  |
| R2 | 手段 | 部署后对账通过：lib/verify.sh 输出 N pass / 0 fail |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | master HEAD 95880849 部署至 5 工具位+卫星+companion 并对账通过 | install.log 08:51-08:52 + 独立 verify 双跑 41/0 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 部署最新版本 | master HEAD 95880849 部署至 5 工具位+卫星+companion 并对账通过 | TASK_PLANNER_ROOT=…/skills/task-planner bash …/lib/verify.sh → 41 pass / 0 fail（VC1 verified rc=0） | S1 | done |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| deploy | in_progress |  |  | 部署实施 | 2026-12-05T01:02:07Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 |  |
| R2 |  |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | verify.sh summary 为 N pass / 0 fail；且 5 位核心 checksum 内容级漂移=0 | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase deploy: 部署实施
- **Status:** in_progress
- **Started:** 2026-12-05T01:02:07Z
- **Executor:** 主进程(planctl 直跑)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [deploy] 实装部署 install.sh 并对账 | 主进程(planctl 直跑) | 无源码文件（写入面=部署位） | verify.sh 41 pass/0 fail 且内容级漂移=0 | 15min | 0f/0l/15min | 无 | - | done |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | f521adfdaeac |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | aa75c12ec0d5 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 492470d1f98b |  |  |  |  |
| SRC-13 | plans/task-deploy-latest-20261205/findings.md | agents-path | pending | 3f8582009cbe |  |  |  |  |
| SRC-14 | plans/task-deploy-latest-20261205/knowledge-brief.md | agents-path | pending | e32cc1f8185b |  |  |  |  |
| SRC-15 | plans/task-deploy-latest-20261205/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-deploy-latest-20261205/plan-state.json | agents-path | pending | b1afdd450500 |  |  |  |  |
| SRC-17 | plans/task-deploy-latest-20261205/task_plan.md | agents-path | pending | 2e06e997823c |  |  |  |  |
| SRC-18 | plans/task-deploy-latest-20261205/verification.md | agents-path | pending | f1120f829c81 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 887507e65c9f |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 76a3b663c6da |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 931d2968dd0b |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 范围 | install.sh 部署 5 位+8 卫星+companion；verify.sh 对账 | 改 skills/ 源码, 处理 plans/ 既有无关变更, hook 重注册（契约已一致 0 不符） |

## Current Phase
Phase deploy

## Next Step
▶ 现在做（未执行不得结束回合）：锁定计划；命令：bash /home/terry/.zcode/skills/task-planner/scripts/attest-plan.sh --plan-dir /mnt/data/dev/task-planner-skill/plans/task-deploy-latest-20261205

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | EXEMPT |

## Decisions Made
| Decision | Rationale |
|---|---|
| [plan-mode:N/A] 未使用设计通道；承接物 artifact=plans/task-deploy-latest-20261205/task_plan.md（install.sh --dry-run 预览先行呈示） | 部署为机械执行既定标准闭环（AGENTS.md:97-115 §4：install.sh→verify.sh），无方案设计裁决点 |
