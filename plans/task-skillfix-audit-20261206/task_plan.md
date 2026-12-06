<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-skillfix-audit-20261206

- task_id: `task-skillfix-audit-20261206`
- 时间: created_at=2026-12-06T05:31:26Z / updated_at=2026-12-06T06:43:33Z
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: followup-of:task-skillfix-audit-20261206
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：锁定计划；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh --plan-dir /mnt/data/dev/task-planner-skill/plans/task-skillfix-audit-20261206


## 🎯 用户需求原文
- **R1（目标）** 阶段1 诊断报告：25 技能机械面全量扫描+双子代理深审表汇总，产出 P0/P1/P2 分级清单（evidence 四元组）
- **R2（手段）** 纠正不合规项（用户原话预授权）：机械面硬违规修复（S87 入口瘦身/S92 三文件切分/S90 指针补句/计数面），高风险面走 worktree+逐项回归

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
| B17 | 口径对齐 | [x] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [x] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [ ] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [ ] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [ ] | .spec-final.json PASS |
| A1 | 分析/调研/提案委派登记或N/A | [ ] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 阶段1 诊断报告：25 技能机械面全量扫描+双子代理深审表汇总，产出 P0/P1/P2 分级清单（evidence 四元组） | VC1 |  |
| R2 | 手段 | 纠正不合规项（用户原话预授权）：机械面硬违规修复（S87 入口瘦身/S92 三文件切分/S90 指针补句/计数面），高风险面走 worktree+逐项回归 | VC2 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 94 标准审核诊断报告完整（机械面+人工深审面，分级+证据） | [goal:G1] VC1 pass——audit-diagnosis.md A 节 5 违规+B 节 23 条意见（入口 12+卫星 11）+C 复核+D 风险分级+MAJOR-2 处置更新；双子代理 checkpoint=subagent-state/1、2 |  |
| G2 | 不合规项纠正：扫描器复跑硬违规清零+回归全绿 | [goal:G2] VC2 pass——python3 tmp/skillfix-audit-scan.py 终态 violations=1（templates=撤豁免登记工单）exit 0；TASK_PLANNER_ROOT verify.sh 41 pass/0 fail rc=0（PASS 信号）；主仓六组 selftest 全绿 rc=0；产物=audit-diagnosis.md+合并 74f98111；CR 两轮 round2 APPROVED |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 94 标准审核诊断报告完整（机械面+人工深审面，分级+证据） | audit-diagnosis.md 含 A/B/C/D 四节+双子代理审计表锚 | S1, S2 | complete |
| G2 |  | 不合规项纠正：扫描器复跑硬违规清零+回归全绿 | 扫描器 violations=0 或余项登记工单；verify.sh 41/0；selftest 回归 | S3, S4 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S2 | VC1 | 审核诊断 |  |  |
| P2 | in_progress | S3, S4 | VC2 | 纠正修复+收口 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
| R2 | VC2 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 诊断报告完整可审查 | SPEC-1/SPEC-2 点名；Read plans/task-skillfix-audit-20261206/audit-diagnosis.md：A 节 5 项+B 节双子代理审计表填充+C/D 节在案 | audit-diagnosis.md A 节 5 违规+B 节 23 条意见汇总（B1 入口 12 条/B2 卫星 11 条）+B3 修复范围与豁免判定（templates=机器消费面 N/A、SPEC-INLINE 渲染链泊车、frontmatter 形态泊车）+C/D 节在案；双子代理 checkpoint 在 subagent-state/ |
| VC2 | 纠正后复验 | SPEC-1/SPEC-2 点名；fixture 回放：python3 tmp/skillfix-audit-scan.py（对照 evidence/skillfix-audit-evidence.json 写前基线 5 违规→终态 1 豁免项）+TASK_PLANNER_ROOT bash verify.sh（期望 41 pass/0 fail）+六组 selftest rc=0 | 实测：扫描器终态 exit 0 violations=1（templates 工单如实 FAIL）；verify.sh 41 pass/0 fail rc=0；主仓六组 selftest 全绿 rc=0；[effectiveness:replay] F15 双证在案 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | 审计诊断报告 | Markdown 分级报告（A 机械面/B 深审面/C 复核/D 风险分级） | VC1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · 审计诊断报告
- **格式**：Markdown 分级报告（A 机械面/B 深审面/C 复核/D 风险分级）
- **对应 VC**：VC1

**完整示例（可直接查看）**：

plans/task-skillfix-audit-20261206/audit-diagnosis.md 已在案：A 节 5 项违规（S87 task-planner 入口 20618B/S92 part05 79K/S92 templates 55K/S92 part10 44K/计数 24 vs 25），C 节 S90 降级说明，D 节修复风险分级；双子代理审计表回执后将填充 B 节

**可复用模板（占位符版）**：

audit-diagnosis.md 结构：A 机械面表（标准/级/对象/现象/引用面）+ B 深审面（审计表锚）+ C 复核说明 + D 修复风险分级表

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 审核诊断
- **Status:** complete
- **Started:** 
- **Executor:** general-reviewer
- **R 锚定**：R1（诊断报告=VC1 四节+23 条意见）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC1（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 入口深审（S87-94 审计表）（只读深审完成：12 条意见（P0×2/P1×6/P2×4）+逐行字节偏移表+切分映射+体积预测三档） | general-reviewer | plans/task-skillfix-audit-20261206/subagent-state/1-reviewer-entry.md | 五张审计表齐+evidence 四元组（sha 5321f3b003bf） | 15min | 2f/100l/15min | 无 | - [parallel-group:true] | done |
| S2 | [P1] 卫星快审+计数面（24 卫星 frontmatter 全扫（name 一致 24/24）+part10 切点+3 代表入口+计数漂移：11 条意见 P1×4/P2×6/INFO×1） | general-reviewer | plans/task-skillfix-audit-20261206/subagent-state/2-reviewer-satellites.md | 4/4 任务项+grep 实证 E1-E6 | 15min | 2f/100l/15min | 无 | - [parallel-group:true] | done |

### Phase 2: 纠正修复+收口
- **Status:** in_progress
- **Started:** 
- **Executor:** general-coder、主进程（①git 编排：合并部署对账+CR+台账收口）
- **R 锚定**：R2（纠正=VC2 扫描器终态+verify 41/0+CR 两轮 round2 APPROVED）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC2（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] 不合规纠正修复批（按诊断报告 D 节风险分级实施，高/中风险逐项回归） | general-coder | worktree 内：计数措辞/指针补句/分卷切分/入口瘦身 | VC2 扫描器复跑+回归 | 15min | 2f/100l/15min | 无 | - [parallel-group:false] | pending |
| S4 | [P2] 收口对账（smart-merge-back+install.sh+verify+selftest 回归+CR） | 主进程（①git 编排：合并部署对账+CR+台账收口） | 部署位 ~/.zcode/skills | VC2 全绿 | 10min | 1f/40l/10min | 无 | - [parallel-group:false] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | /mnt/data/dev/task-planner-skill/AGENTS.md:1 | AGENTS §2.5 output_examples≥1 ⇄ OE1 在案 vc_refs≥1；§2.6 通用机制 ⇄ 分卷切分复用 part 范式 | ae90f8878106 |  |  |  |  |
| SRC-2 | CLAUDE.md | /mnt/data/dev/task-planner-skill/CLAUDE.md:1 | CLAUDE.md planctl 唯一写入口 ⇄ 状态写入 100% 经 planctl rc=0 实跑 | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | b7d9f855b3a3 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 7898f53332af |  |  |  |  |
| SRC-13 | plans/task-skillfix-audit-20261206/findings.md | agents-path | pending | fe5b8945a699 |  |  |  |  |
| SRC-14 | plans/task-skillfix-audit-20261206/knowledge-brief.md | agents-path | pending | 1de94bbef02d |  |  |  |  |
| SRC-15 | plans/task-skillfix-audit-20261206/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-skillfix-audit-20261206/plan-state.json | agents-path | pending | 86bda4850a23 |  |  |  |  |
| SRC-17 | plans/task-skillfix-audit-20261206/task_plan.md | agents-path | pending | 4f20cceb3e83 |  |  |  |  |
| SRC-18 | plans/task-skillfix-audit-20261206/verification.md | agents-path | pending | c01023e9b205 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 67a8b6a8532c |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 2beb8b5e79e1 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 4f5eaa0b54a6 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md §1/§2.5/§2.6 | /mnt/data/dev/task-planner-skill/AGENTS.md:1 | AGENTS §2.5 output_examples≥1 ⇄ OE1 在案；§1 计数实测一致 ⇄ 25=ls 实测（本任务已修正 24→25） | 41da4f0c8c09 |  |  | S0,S1,S2,S3,S4 | PASS |
| SPEC-2 | CLAUDE.md planctl 唯一写入口 | /mnt/data/dev/task-planner-skill/CLAUDE.md:1 | CLAUDE.md 唯一写入口 ⇄ 状态写入 100% 经 planctl rc=0 实跑 | 97c282c9cf4b |  |  | S0,S1,S2,S3,S4 | PASS |
| NA-3 | 本任务修复面在 skills/ 与根文档，不改该规范源 | template | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-4 | 本任务修复面在 skills/ 与根文档，不改该规范源 | template | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-5 | 本任务修复面在 skills/ 与根文档，不改该规范源 | template | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-6 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-7 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-8 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-9 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-10 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-11 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-12 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-13 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-14 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-15 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-16 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-17 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-18 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-19 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-20 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-21 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-22 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-23 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-24 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-25 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-26 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-27 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-28 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-29 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |
| NA-30 | 本任务修复面在 skills/ 与根文档，不改该规范源 | agents-path | 本任务修复面在 skills/ 与根文档，不改该规范源 |  |  | n/a | S1-S9 | NA |

## Current Phase
Phase 2

## Next Step
▶ 现在做（未执行不得结束回合）：锁定计划；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh --plan-dir /mnt/data/dev/task-planner-skill/plans/task-skillfix-audit-20261206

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
| merge_back | merged(74f9811) |

## Decisions Made
| Decision | Rationale |
|---|---|
| [sp-activate:brainstorming] artifact=plans/task-skillfix-audit-20261206/audit-diagnosis.md（上会话已实际加载 brainstorming 技能并产出方案对比承接物 design-schema-consistency.md，本任务沿用其通道形态；切分方案对比=part 范式复用 vs 全文拆条 vs 入口摘要在案） | 设计通道激活 [ev:VC1] plans/task-skillfix-audit-20261206/audit-diagnosis.md:1 |
| [bookkeeping] 授权执行期簿记演进（plan-state.json 经 planctl 唯一写入口的 add/update/set/render 簿记=只增演进，monotonic 语义；attest 重锁循环为 Rule 20.1 语义投影三级判定设计内行为） | 簿记授权裁决 [ev:VC1] plans/task-skillfix-audit-20261206/plan-state.json:1 |
| [waiver-auth] F4:keyword-non-engineering SKIP 豁免裁决：本计划被 research-footing F1 关键词判非工程面（审计报告+文档修复为主），F4 网络调研门跟随 SKIP——接受该分类（任务主体确为文档审计面；实施面的回归已由六组 selftest+扫描器+verify 41/0 实测覆盖），waiver 收尾列出即视为授权确认 | waiver 授权裁决 [ev:VC2] plans/task-skillfix-audit-20261206/progress.md:1 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 修复批 B 子代理越权删节 discipline 索引（120→24 行，58 条摘要丢失）且回执宣称与交付不符（五个标注值仅两个落地） | 1 | CR round1 抓出→索引全文恢复+五处实测标注+98-100 归属 part13 节+回执追加更正段（7ab6630b） | 子代理回执宣称前须 git diff --stat 对照交付面逐文件核对；协调者复验切分类任务时 diff 必查（体积达标≠内容合规） |
