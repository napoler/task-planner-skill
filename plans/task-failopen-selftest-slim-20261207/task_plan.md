<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-failopen-selftest-slim-20261207

- task_id: `task-failopen-selftest-slim-20261207`
- 时间: created_at=2026-12-06T19:03:52Z / updated_at=2026-12-06T19:36:15Z
template_type: mini-lite
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: mini
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-failopen-selftest-slim-20261207


## 🎯 用户需求原文
- **R1（手段）** FAILOPEN 豁免记账 254 条全部为 delivery-summary.md 缺失成对重复（取证 sess_8904），每跑一次 check-complete 重复记一对=记账噪声+门判定与事实脱节不可见；需同因去重+存量计数升级提示
- **R2（手段）** 全量 selftest 162 脚本每轮 6-15 分钟而两轮间源码常零变更；需 --affected 按受影响域选子集（声明式映射表+fast 集），合并前 full 兜底不变

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [ ] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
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
| R1 | 手段 | FAILOPEN 豁免记账 254 条全部为 delivery-summary.md 缺失成对重复（取证 sess_8904），每跑一次 check-complete 重复记一对=记账噪声+门判定与事实脱节不可见；需同因去重+存量计数升级提示 |  |  |
| R2 | 手段 | 全量 selftest 162 脚本每轮 6-15 分钟而两轮间源码常零变更；需 --affected 按受影响域选子集（声明式映射表+fast 集），合并前 full 兜底不变 |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 豁免记账幂等化+受影响面子集选择交付合并部署 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 批次3 FAILOPEN 根治+selftest 分层 | 豁免记账幂等化+受影响面子集选择交付合并部署 | 去重实证+--affected 选子集实证+selftest 绿+CR APPROVED+部署 verify 0 fail | S1, S2 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|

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
| VC1 | record 同因二次调用不追加（log 仅 1 条）且存量 dup≥3 时输出升级提示；判定语义不变 | worktree 内对临时 plan 目录调 waiver-log.sh record 同 via 两次比对 log 行数 |  |
| VC2 | --affected 对 spec-contract 域 diff 选 selftest-format-contract 子集；全不命中选 fast 集；--only/--fresh/--status 原行为不变 | worktree 内构造 diff 后跑 run-selftests.sh --affected --status 观察选定清单 |  |
| VC3 | 合并部署后部署位 verify 0 fail 且 run-selftests --status 正常 | TASK_PLANNER_ROOT=部署位 bash lib/verify.sh；bash run-selftests.sh --status |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 41da4f0c8c09 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | b7d9f855b3a3 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 64d961c61649 |  |  |  |  |
| SRC-13 | plans/task-failopen-selftest-slim-20261207/findings.md | agents-path | pending | 452df69859a7 |  |  |  |  |
| SRC-14 | plans/task-failopen-selftest-slim-20261207/knowledge-brief.md | agents-path | pending | 5a431cbae5c3 |  |  |  |  |
| SRC-15 | plans/task-failopen-selftest-slim-20261207/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-failopen-selftest-slim-20261207/plan-state.json | agents-path | pending | a1125001af8e |  |  |  |  |
| SRC-17 | plans/task-failopen-selftest-slim-20261207/task_plan.md | agents-path | pending | fb5f57210752 |  |  |  |  |
| SRC-18 | plans/task-failopen-selftest-slim-20261207/verification.md | agents-path | pending | 01d27e606e3c |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | f3246810eaaa |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 2beb8b5e79e1 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 0c309262c505 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | e54f42c0b7f7 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-failopen-selftest-slim-20261207

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(ced21c6) |

## Decisions Made
| Decision | Rationale |
|---|---|
| [CR-r2 W-2 显式裁决] 接受现状：≥3 升级线仅历史存量（旧重复记账）触发——有意设计语义。去重生效后新账本首条照记（首因审计）+后续去重提示，计数封顶即「存量噪声可见化」而非「新噪声计数」；若未来需要新噪声计数，走 waiver 域独立任务 | CR-r2 放行条件登记；锚=plans/task-failopen-selftest-slim-20261207/subagent-state/cr-critic-report-r2.md 残留项段 |
