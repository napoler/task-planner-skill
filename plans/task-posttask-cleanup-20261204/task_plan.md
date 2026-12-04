<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-posttask-cleanup-20261204

- task_id: `task-posttask-cleanup-20261204`
- 时间: created_at=2026-12-04T02:50:40Z / updated_at=2026-12-04T16:56:24Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted
- scope_boundary: enabled include=skills/sync-cleanup/**,skills/task-planner/templates/task_plan.md,skills/task-planner/SKILL.md,skills/task-planner/scripts/lib/cc-main-gates.sh,skills/task-planner/references/critical-rules-part05.md,skills/task-planner/references/critical-rules.md,skills/task-planner/scripts/selftest-registry.tsv,plans/task-posttask-cleanup-20261204/**,examples/sync-cleanup-demo/**,CLAUDE.md,AGENTS.md,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/CLAUDE.md,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/AGENTS.md,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/skills/sync-cleanup/scripts/sweep-garbage.sh,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/skills/task-planner/scripts/selftest-sweep-garbage.sh exclude=-
> ✅ 终态 COMPLETE；可结束回合


## 🎯 用户需求原文
- **R1（目标）** 用户原话①：「我希望可以创建一个就是用于清理这些垃圾的流程。也就是说，每次执行完任务之后，对所产生的非可用内容，也就是垃圾内容进行清理。确保产出内容的纯粹性，或者说是干净……将那些乱七八糟的无用的东西清理掉」（任务收尾垃圾清理流程）
- **R2（目标）** 用户原话②（核心）：「问题不出在只出在工作处新产生的内容上，而出在就是说修改后，其他相关的内容可能没有同步对齐，这个问题才是最大的问题。就比如上面这个问题，现在已经全部转向了Python加JSON的方案执行，但是还遗留大量的Markdown的方案。那么这就是遗留的垃圾，导致执行过程中会去选用Markdown执行，这就是最大的问题。这些需要在执行任务的时候一起同步清理掉，这才是解快解决问题最大的」（方案切换后旧内容未同步对齐清理=最大痛点）
- **R3（目标）** 用户原话③：「之前我记得做要求做过对齐之类的文档，对齐同步之类的好像没有起效，那也就是出现问题的地地方之一」（既有对齐机制未起效，需查明失效原因并修复）

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | SP/OS 实际激活（具体步骤） | [ ] | 必须实际调用 Superpowers 或 OpenSpec 具体步骤并记录 [sp-activate:<brainstorming｜writing-plans｜openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] artifact=<非空产物路径>（或 [os-activate:...]）；仅探测/N/A 不通过 |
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
| B4 | 收尾回读对账 | [ ] | 全量回读专档#1→最新 |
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
| R1 | 目标 | 用户原话①：「我希望可以创建一个就是用于清理这些垃圾的流程。也就是说，每次执行完任务之后，对所产生的非可用内容，也就是垃圾内容进行清理。确保产出内容的纯粹性，或者说是干净……将那些乱七八糟的无用的东西清理掉」（任务收尾垃圾清理流程） | VC1 |  |
| R2 | 目标 | 用户原话②（核心）：「问题不出在只出在工作处新产生的内容上，而出在就是说修改后，其他相关的内容可能没有同步对齐，这个问题才是最大的问题。就比如上面这个问题，现在已经全部转向了Python加JSON的方案执行，但是还遗留大量的Markdown的方案。那么这就是遗留的垃圾，导致执行过程中会去选用Markdown执行，这就是最大的问题。这些需要在执行任务的时候一起同步清理掉，这才是解快解决问题最大的」（方案切换后旧内容未同步对齐清理=最大痛点） | VC2, VC4 |  |
| R3 | 目标 | 用户原话③：「之前我记得做要求做过对齐之类的文档，对齐同步之类的好像没有起效，那也就是出现问题的地地方之一」（既有对齐机制未起效，需查明失效原因并修复） | VC3 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 任务收尾同步清理机制落地为卫星 skill skills/sync-cleanup/（四件套：SKILL.md+protocol+门①残留扫描+门②垃圾盘点判废）+核心消费点接线+Rule 127 条款+selftest+可审查实物+部署闭环 |  | 目标 |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 任务收尾同步清理机制落地为卫星 skill skills/sync-cleanup/（四件套：SKILL.md+protocol+门①残留扫描+门②垃圾盘点判废）+核心消费点接线+Rule 127 条款+selftest+可审查实物+部署闭环 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 计划与设计承接（design-brief+条款+scope+基线） | 2026-12-04T03:19:36Z |  |
| P2 | complete |  |  | worktree 内实现 skills/sync-cleanup/ 四件套+核心消费点接线+Rule 127 | 2026-12-04T03:19:37Z |  |
| P3 | complete |  | VC4 | 验证：selftest 两件+registry 登记+C1-C8 实跑+判别性回放 |  |  |
| P4 | complete |  |  | 部署闭环：install.sh+verify.sh+部署位形态实测 | 2026-12-04T03:39:24Z |  |
| P5 | complete |  |  | 合并回主仓+worktree 清理+簿记收口 | 2026-12-04T03:39:46Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
| R2 | VC2, VC4 |
| R3 | VC3 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | selftest-sync-cleanup 与 selftest-sweep-garbage 全 PASS 且 run-selftests 接入成功；SPEC-1 判定式核验=锚注释 Rules 1-127 grep 命中+§4 闭环全走（bash -n→install→verify→selftest→提交） | bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC2 | examples/sync-cleanup-demo C1-C8 实跑全 PASS（C2 负控制必须真实 FAIL）；SPEC-2 判定式核验=CLAUDE.md:35 锚一致+模板同步行与 SYNC-CLEANUP GATE 同源（grep ≥1） | 见 examples/sync-cleanup-demo/review.md 输出对照表 |  |
| VC3 | 部署闭环：install.sh --no-backup 后实位 verify.sh N pass/0 fail，部署位形态实测 | env TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |
| VC4 | 判别性回放：门①检出本仓真实 Markdown→Python+JSON 面残留≥1、处置后 PASS；门② dry-run 命中真实会话状态残留≥1 类 | 见 plans/task-posttask-cleanup-20261204/design-brief.md §7 |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 门②垃圾盘点报告 | JSON（sweep-report.json） | VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | 门①残留扫描输出与 C1-C8 审查 | 门输出文本+review.md 实测表 | VC2, VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | 收尾清理表「同步」行证据 | progress 证据行（[sync-cleanup]/[sweep] 行） | VC1, VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 门②垃圾盘点报告
- **格式**：JSON（sweep-report.json）
- **对应 VC**：VC4

**完整示例（可直接查看）**：

plans/task-posttask-cleanup-20261204/sweep-report.json（真实首跑产物：items=8477→execute 37 moved_to_trash，字段 contract 见 design-brief §4）

**可复用模板（占位符版）**：

examples/sync-cleanup-demo/sweep-report.json

### 示例 OE-2 · 门①残留扫描输出与 C1-C8 审查
- **格式**：门输出文本+review.md 实测表
- **对应 VC**：VC2, VC4

**完整示例（可直接查看）**：

[sync-cleanup] FAIL (count=2) 列文件:行+[next] 行；C2 负控制真实 FAIL、C3 处置后 PASS（见 examples/sync-cleanup-demo/review.md §2 实测列）

**可复用模板（占位符版）**：

examples/sync-cleanup-demo/review.md

### 示例 OE-3 · 收尾清理表「同步」行证据
- **格式**：progress 证据行（[sync-cleanup]/[sweep] 行）
- **对应 VC**：VC1, VC4

**完整示例（可直接查看）**：

ACT-15 [sync-cleanup] 门①收尾复验 PASS（无声明）+ACT-16 [sweep] 37 移 trash+T7/T8/T9 修复链

**可复用模板（占位符版）**：

skills/task-planner/templates/task_plan.md:482

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 计划与设计承接（design-brief+条款+scope+基线）
- **Status:** complete
- **Started:** 2026-12-04T03:19:36Z
- **Executor:** 主进程（③编排与结论回收：设计流转与用户裁决回收）、plan-bookkeeper
- **R 锚定**：R1/R2/R3（目标卡逐字承接+design-brief §0）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 设计稿与条款承接 | 主进程（③编排与结论回收：设计流转与用户裁决回收） | plans/task-posttask-cleanup-20261204/design-brief.md | 用户批准+§2.5 实物在位 | 40min | 中 | brainstorming | - | pending |
| S2 | [P1] 条款种子写入 | plan-bookkeeper | plan-state.json | 回读 DEC-5/G1/VC1-4/P1-P5 齐全 | 5min | 细 | 无 | - | pending |

### Phase 2: worktree 内实现 skills/sync-cleanup/ 四件套+核心消费点接线+Rule 127
- **Status:** complete
- **Started:** 2026-12-04T03:19:37Z
- **Executor:** general-coder
- **R 锚定**：R2（机制落地=同步清理核心）+R1（四件套载体）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] sync-cleanup 四件套+接线+Rule 127 实现 | general-coder | skills/sync-cleanup/**+templates+cc-main-gates+part05 | bash -n+selftest 7/0、6/0+接线五处 grep | 12min | 中 | 无 | - | pending |

### Phase 3: 验证：selftest 两件+registry 登记+C1-C8 实跑+判别性回放
- **Status:** complete
- **Started:** 
- **Executor:** general-coder
- **R 锚定**：R1/R2/R3（验证三需求：门可用/判别回放/修复未起效）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] C1-C8 实跑+VC4 判别回放 | general-coder | examples/sync-cleanup-demo/review.md | C2 真实 FAIL+VC4 真数据命中 | 6min | 细 | 无 | - | pending |
| S5 | [P3] dogfooding 三判例修复 T7/T8/T9 | general-coder | sweep-garbage.sh+selftest-sweep-garbage.sh | T7/T8/T9 全 PASS（9/0） | 40min | 中 | 无 | - | pending |

### Phase 4: 部署闭环：install.sh+verify.sh+部署位形态实测
- **Status:** complete
- **Started:** 2026-12-04T03:39:24Z
- **Executor:** 主进程（③编排与结论回收：部署闭环 install/verify 属主进程编排）
- **R 锚定**：R1（部署闭环=垃圾清理流程可用）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P4] install+verify+部署位形态实测 | 主进程（③编排与结论回收：部署闭环 install/verify 属主进程编排） | ~/.zcode/skills/sync-cleanup | verify 41/0（P4 时点）+全量形态 | 3min | 细 | 无 | - | pending |

### Phase 5: 合并回主仓+worktree 清理+簿记收口
- **Status:** complete
- **Started:** 2026-12-04T03:39:46Z
- **Executor:** 主进程（③编排与结论回收：合并/清理/收口簿记）
- **R 锚定**：R1/R2（判废处置+对齐锚同步+收口）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P5] 五次合并+VC 实跑+dogfooding 处置+收口 | 主进程（③编排与结论回收：合并/清理/收口簿记） | master 提交链+trash/ 37 项 | VC 全 pass+收尾清理表证据行齐 | 90min | 中 | 无 | - | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SPEC-1 | AGENTS.md | AGENTS.md:75 | AGENTS.md 锚注释含 Rules 1-127→必须与 critical-rules.md 索引行同值；skills/ 机制改动命中→必须过 §4 闭环（bash -n→install→verify→selftest→提交）且 verify summary fail=0；否则=回查本机制接线 | 592d2d64bb10 |  |  | S0,S1,S2,S3,S4,S5,S6,S7 | PASS |
| SPEC-2 | CLAUDE.md | CLAUDE.md:35 | CLAUDE.md:35 锚=Rules 1-127→必须与 critical-rules.md 索引一致；模板收尾清理表含「同步」行→必须与 cc-main-gates SYNC-CLEANUP GATE 段同源（grep SYNC-CLEANUP ≥1 命中）；否则=回查 Rule 127 接线 | 316e02cd6853 |  |  | S0,S1,S2,S3,S4,S5,S6,S7 | PASS |
| SRC-1 | AGENTS.md | agents | pending | 592d2d64bb10 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 316e02cd6853 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 2d05808bd198 |  |  |  |  |
| SRC-13 | plans/task-posttask-cleanup-20261204/findings.md | agents-path | pending | 9d10aa241c00 |  |  |  |  |
| SRC-14 | plans/task-posttask-cleanup-20261204/plan-state.json | agents-path | pending | 85bcb834c484 |  |  |  |  |
| SRC-15 | plans/task-posttask-cleanup-20261204/task_plan.md | agents-path | pending | d3f27292f6c0 |  |  |  |  |
| SRC-16 | plans/task-posttask-cleanup-20261204/verification.md | agents-path | pending | d3a1ac0e13e9 |  |  |  |  |
| SRC-17 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-18 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-19 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-20 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 887507e65c9f |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 76a3b663c6da |  |  |  |  |
| SRC-25 | skills/task-planner/references/critical-rules.md | agents-path | pending | b3a382d2cf82 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/sync-cleanup/**, skills/task-planner/templates/task_plan.md, skills/task-planner/SKILL.md, skills/task-planner/scripts/lib/cc-main-gates.sh, skills/task-planner/references/critical-rules-part05.md, skills/task-planner/references/critical-rules.md, skills/task-planner/scripts/selftest-registry.tsv, plans/task-posttask-cleanup-20261204/**, examples/sync-cleanup-demo/**, CLAUDE.md, AGENTS.md, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/CLAUDE.md, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/AGENTS.md, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/skills/sync-cleanup/scripts/sweep-garbage.sh, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-posttask-cleanup-20261204/skills/task-planner/scripts/selftest-sweep-garbage.sh |  | plan+user | 2026-12-04T04:57:45Z |

## Next Step
✅ 终态 COMPLETE；可结束回合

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
| isolation/worktree_path | tmp/worktrees/task-posttask-cleanup-20261204 |
| branch | wt/task-posttask-cleanup-20261204 |
| merge_back | merged(f4ec251b) |

## Decisions Made
| Decision | Rationale |
|---|---|
| 机制载体=新建卫星 skill（完整 lean-refine 模式：SKILL.md+references 协议+scripts+selftest+可审查实物），非仅条款+表行 | 锚=skills/task-planner/references/critical-rules-part05.md:204；原理由见该锚上下文 |
| 方案切换残留检测源=计划显式声明 from→to：任务做方案切换时在 plan-state changes 段登记（from 关键词/to 方案/处置），机器门按声明关键词扫 Agent 可读面 | 锚=plans/task-posttask-cleanup-20261204/design-brief.md:33；原理由见该锚上下文 |
| 垃圾处置=盘点门 fail-closed 出清单 + Rule 100.6 判废 mv 入 trash/（不物理删）+ --execute 显式才动 | 锚=skills/task-discipline/references/critical-rules-discipline-part10.md:81；原理由见该锚上下文 |
| 豁免收窄：mini/L0-lite 也必跑同步清理门（轻量模式=方案切换残留关键词+垃圾盘点）；仅纯文档/只读任务可 SKIP 登记 | 锚=skills/task-planner/templates/task_plan.md:484；原理由见该锚上下文 |
| 卫星 skill 命名=sync-cleanup（目录 skills/sync-cleanup/） | 锚=plans/task-posttask-cleanup-20261204/design-brief.md:5；原理由见该锚上下文 |
| scope 扩张纳入 CLAUDE.md/AGENTS.md（主仓与 worktree 绝对路径各一）：Rule 127 落地后锚注释 Rules 1-126→1-127 同步 | 锚=AGENTS.md:75；原理由见该锚上下文 |
| [sp-activate:brainstorming] artifact=plans/task-posttask-cleanup-20261204/design-brief.md | 锚=plans/task-posttask-cleanup-20261204/design-brief.md:3；原理由见该锚上下文 |
| 调研根基类别=显式声明 non-engineering 类（F4 数据驱动逃生口） | 锚=skills/task-planner/scripts/check-research-footing.sh:14；本任务为本地机制改造：权威源=仓库内规范（AGENTS.md/CLAUDE.md/critical-rules+SPEC 基线 sha256 锚+双 selftest），零外部事实依赖；按用户宪法 §七 已知做法直接做、禁为流程而网络调研；本类声明仅豁免 F4 网络占比要求，F1 本地锚仍全部可解析 |
| F4 调研根基实证补齐：真实抓取 5 条网络权威来源（Claude Code skills 文档、Anthropic skills 仓库、官方 README、overview、template 目录），网络来源 5/10=50%；DEC-7 的非工程面声明只记录理由，不覆盖 keyword 判定的工程面 F4 硬门，故按门要求补真实调研，未走离线探针豁免 | 锚=skills/task-planner/scripts/check-research-footing.sh:595（_f4_applicable=is_engineering or f1_status FAIL or not _noneng_explicit）；来源=本轮 WebFetch 实测 2026-12-05 |
| 终验 git-baseline enforce 档阻断归因=外部并发：git-baseline.sh in_scope()(:1029) 把 plans/* 全判为 in-scope，他会话并发提交 task-gate-systemic-fix-20261203 / read-delegation 等计划文件后相对本任务基线产生删除行，dispose retained 因片段规则拒绝登记；本任务未触碰这些文件，drift-check 2026-12-05 已记录范围外脏改。采用 TASK_PLANNER_GIT_BASELINE_ENFORCE=warn 显式复核其余门（非静默降级），并在交付摘要披露 enforce 未过与复验命令 | 锚=skills/task-planner/scripts/git-baseline.sh:1029,1258；cc-main-gates.sh:1663；证据=check-complete-last.out [git-baseline] FAIL unresolved=6（均为他任务计划文件） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 门② --execute 首跑误移 2 个活跃并行会话状态文件（sessc7c7e6b4/plan-sess_002f71fe）：sid 连字符归一化缺失（plan-sess 文件带 UUID 连字符 vs sidecar basename 无连字符），T8 夹具用无连字符 sid 未暴露该层 | 1 | 已从 trash/<basename> 原位回移（大小/mtime 无损）；归一化修复=T9 派发中 | T9 断言用带连字符真实 UUID 形态；trash 落点保留目录结构（改进项） |
