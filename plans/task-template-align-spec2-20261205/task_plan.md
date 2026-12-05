<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-template-align-spec2-20261205

- task_id: `task-template-align-spec2-20261205`
- 时间: created_at=2026-12-05T15:33:13Z / updated_at=2026-12-05T17:33:31Z
template_type: general
template_ref: /home/terry/.zcode/skills/task-planner/templates/json/task_plan.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ✅ 终态 COMPLETE；可结束回合


## 🎯 用户需求原文
- **R1（目标）** 对当前项目的就是模板，嗯，对齐到最新的模板规范上，因为最新的模板规范做了更新逻辑升级。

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
| R1 | 目标 | 对当前项目的就是模板，嗯，对齐到最新的模板规范上，因为最新的模板规范做了更新逻辑升级。 | VC-1, VC-2, VC-3, VC-4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 模板规范三缺口清零：W1 article-batch 数据样例迁出受管 templates/json（TJ-01a/TJ-02a 回绿）；W2 .zcode/plan-templates/rule-clause-cascade-type.md 补 spec_version=2 lineage 头+调研两块（对齐 kit spec v2）；W3 selftest-template-retrofit TR-06 target 动态化（current+1）；守卫+selftest 全绿 | scan rc=0 OUTDATED:0 + selftest-template-json/retrofit 全绿 + lineage/调研两块 grep 证据 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 模板规范三缺口清零：W1 article-batch 数据样例迁出受管 templates/json（TJ-01a/TJ-02a 回绿）；W2 .zcode/plan-templates/rule-clause-cascade-type.md 补 spec_version=2 lineage 头+调研两块（对齐 kit spec v2）；W3 selftest-template-retrofit TR-06 target 动态化（current+1）；守卫+selftest 全绿 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| Phase 1 | complete |  |  | 模板规范对齐三缺口修复（W1 迁移/W2 补齐/W3 动态化）+守卫复验 | 2026-12-05T15:59:35Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2, VC-3, VC-4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | SPEC-2（SOP 守卫复验口径）：scan-template-spec.sh 无参 rc=0 且 OUTDATED: 0；selftest-template-json TJ-01a=35 份 PASS、TJ-02a 顶层键白名单 PASS（article-batch 迁出后） | bash skills/plan-template-kit/scripts/scan-template-spec.sh && bash skills/task-planner/scripts/selftest-template-json.sh |  |
| VC-2 | selftest-template-retrofit Total:8 PASS=8 FAIL=0（TR-06 以 target=current+1 动态模拟 PASS） | bash skills/task-planner/scripts/selftest-template-retrofit.sh |  |
| VC-3 | SPEC-1+SPEC-3（kit v2 生成规范+lineage 契约）：.zcode/plan-templates/rule-clause-cascade-type.md 含 template-lineage 头且 spec_version=2；含「🔍 本地调研」「🌐 网络调研」两块且带执行载体三要素标注 | grep -c template-lineage .zcode/plan-templates/rule-clause-cascade-type.md && grep -c 本地调研 .zcode/plan-templates/rule-clause-cascade-type.md && grep -c 网络调研 .zcode/plan-templates/rule-clause-cascade-type.md |  |
| VC-4 | SPEC-4（AGENTS.md 源码位置/worktree/示例实物条款）：引用面更新 plan-workflow-part04.md 指向 examples/ 新路径且旧路径零残留；6 模板 selftest+research-first 全绿；bash -n rc=0 | bash skills/task-planner/scripts/selftest-template-retrofit.sh && for t in template-json template-lifecycle template-principles template-sense spec-baseline format-contract; do bash skills/task-planner/scripts/selftest-$t.sh >/dev/null ｜｜ exit 1; done && bash skills/task-planner/scripts/selftest-research-first.sh >/dev/null && bash -n skills/task-planner/scripts/selftest-template-retrofit.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| EX-1 | W1 迁移后治理面自检输出 | selftest 文本 | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX-2 | W2 rule-clause-cascade-type.md 头部+调研两块 | markdown 片段 | VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX-3 | W3 TR-06 动态化后断言输出 | selftest 文本 | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 EX-1 · W1 迁移后治理面自检输出
- **格式**：selftest 文本
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

TJ-01a PASS templates/json 共 35 份 *.template.json（含2辅助过程模板）
TJ-02a PASS 顶层仅 schema_version/meta/sections（35 份）
$ grep -rn templates/json/article-batch → 0 命中（引用面已改 examples/article-batch-data/）

**可复用模板（占位符版）**：

TJ-01a {PASS|FAIL} templates/json 共 {N} 份 *.template.json（含{M}辅助过程模板）
TJ-02a {PASS|FAIL} 顶层仅 schema_version/meta/sections（{N} 份）

### 示例 EX-2 · W2 rule-clause-cascade-type.md 头部+调研两块
- **格式**：markdown 片段
- **对应 VC**：VC-3

**完整示例（可直接查看）**：

<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="" pruned_reason="" -->
## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）
> **规格**：Rule 115（五层通道）· **执行体**：Skill(research-channels)+project-inventory.sh/research-sweep.sh · **产出落点**：findings.md
## 🌐 网络调研（本地穷尽后 — 外部事实/最新方案）

**可复用模板（占位符版）**：

<!-- template-lineage: level={base|derived} parent={path} base={path} spec_version={N} pruned="{清单}" pruned_reason="{依据}" -->
## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）
> **规格**：{Rule 锚} · **执行体**：{工具命令+skill} · **产出落点**：{落点+轮子检查}
## 🌐 网络调研（本地穷尽后 — 外部事实/最新方案）

### 示例 EX-3 · W3 TR-06 动态化后断言输出
- **格式**：selftest 文本
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

TR-06: scan --target-spec 3（CURRENT 2+1 动态解析）rc=1 且 OUTDATED: 46（升级模拟清单）
Total: 8 PASS=8 FAIL=0

**可复用模板（占位符版）**：

TR-06: scan --target-spec {CURRENT+1}（动态解析）rc=1 且 OUTDATED: {N}（升级模拟清单）
Total: {T} PASS={P} FAIL=0

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase Phase 1: 模板规范对齐三缺口修复（W1 迁移/W2 补齐/W3 动态化）+守卫复验
- **Status:** complete
- **Started:** 2026-12-05T15:59:35Z
- **Executor:** main-direct
- **R 锚定**：R1
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [Phase 1] W1 article-batch 迁出受管目录+引用面更新（git mv→examples/article-batch-data/→part04:199 引用改新路径→grep 旧路径零残留） | main-direct | skills/task-planner/templates/json/article-batch.template.json→examples/article-batch-data/,skills/task-planner/references/plan-workflow-part04.md | TJ-01a 35 份 PASS+TJ-02a PASS+旧路径 grep 0 命中 | 10min | 2f/60l/10min | 无 | - [parallel-group:no] | pending |
| S2 | [Phase 1] W2 rule-clause-cascade-type.md 补 lineage 头+调研两块（读 JSON meta.lineage→insert-template-lineage 头(spec_version=2)→按 rule-enhancement-type.md:34 形态插本地调研/网络调研两块） | main-direct | .zcode/plan-templates/rule-clause-cascade-type.md | VC-3 三 grep 命中(头+两块) | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |
| S3 | [Phase 1] W3 selftest-template-retrofit TR-06 动态化（TR-06 硬编码 --target-spec 2 改 target=解析 CURRENT_SPEC+1，OUTDATED 期望改为动态自洽计数(模拟输出逐模板 OUTDATED 行数)） | main-direct | skills/task-planner/scripts/selftest-template-retrofit.sh | TR-06 PASS 且 selftest 8/8 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |
| S4 | [Phase 1] 守卫复验+簿记合并收尾（scan+selftest 全家+research-first+bash -n→planctl vc-pass 回填→lean-refine 核查→commit→merge --no-ff→worktree 清理→INDEX 同步） | main-direct | plans/task-template-align-spec2-20261205/ | VC-1..VC-4 全 pass+主仓合并后 git log 复验+wt 分支已删 | 10min | 0f/30l/10min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 671770c246f7 |  |  | S0,S1,S2,S3,S4 |  |
| SRC-2 | CLAUDE.md | agents | pending | 80dbd09b41f7 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  | S2 |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | a73221fcbc7a |  |  |  |  |
| SRC-13 | plans/task-template-align-spec2-20261205/findings.md | agents-path | pending | cbe3be1faac2 |  |  |  |  |
| SRC-14 | plans/task-template-align-spec2-20261205/knowledge-brief.md | agents-path | pending | 7678ce719df4 |  |  |  |  |
| SRC-15 | plans/task-template-align-spec2-20261205/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-template-align-spec2-20261205/plan-state.json | agents-path | pending | 3b399ddfd772 |  |  |  |  |
| SRC-17 | plans/task-template-align-spec2-20261205/task_plan.md | agents-path | pending | 316cecb4b841 |  |  |  |  |
| SRC-18 | plans/task-template-align-spec2-20261205/verification.md | agents-path | pending | 87b25db68488 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 67a8b6a8532c |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 76a3b663c6da |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 4ad4ff2ff086 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | 新模板/派生模板必须含「🔍 本地调研」「🌐 网络调研」两块区块（sec-research-local/sec-research-net），区块头 note 标注执行载体三要素（规格/执行体/产出落点+轮子检查+不可用兜底）；行可 na+理由，区块本身不豁免。守卫=scan-template-spec.sh 检查项 | skills/plan-template-kit/SKILL.md:31 | grep 本地调研/网络调研 命中且含三要素标注 | c3b5f456d98a |  |  | S2 | PASS |
| SPEC-2 | 当前规范版本权威源：skills/plan-template-kit/SKILL.md 的 spec_version=<N> 声明。流程：scan --target-spec 收集 OUTDATED 清单（rc=1 预期）→逐模板改造（优先复用 inject-template-lineage.sh）→守卫复验 OUTDATED: 0 且 rc=0→版本历史登记 | skills/plan-template-kit/references/retrofit-sop.md:3,9,11 | scan-template-spec.sh rc=0 且 OUTDATED: 0 | 8aeb7b40fa01 |  |  | S2,S3 | PASS |
| SPEC-3 | 模板文件必须携带 template-lineage: 头且 spec_version=N 与当前 kit spec_version 一致；OUTDATED/MISSING 判为失败（exit 1） | skills/task-planner/spec/format-contracts.json:281 | grep template-lineage 命中且 spec_version=2 | c00597589c8e |  |  | S2 | PASS |
| SPEC-4 | 用户说「修改本项目的 Skill」→ 一律编辑本仓库 skills/<name>/；实现类改动在 tmp/worktrees/<task-id> 的 worktree 中进行（wt/<task-id> 分支），完成后合并回 master 并清理；计划创建第一动作=向用户展示可审查的产出示例实物 | AGENTS.md:2,4,6 | grep -cF 'templates/json/article-batch' ==0 且 grep -cF 'examples/article-batch-data' ≥1 且 git worktree list 无 wt/task-template-align-spec2 残留 | 671770c246f7 |  |  | S0,S1,S4 | PASS |
| NA-1 | SRC-1 AGENTS.md 候选处置=na：仓库 AGENTS.md 的源码位置/worktree/示例实物条款已由 SPEC-4 verbatim 承接绑定，候选行本身非本任务硬约束 |  |  |  |  |  |  |  |
| NA-2 | SRC-2 CLAUDE.md 候选处置=na：非本任务硬约束源（模板对齐三缺口无涉） |  |  |  |  |  |  |  |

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
| isolation/worktree_path | tmp/worktrees/task-template-align-spec2-20261205 |
| branch | wt/task-template-align-spec2-20261205 |
| merge_back | merged(661ba789)+fix(696c1946) 主仓 master;两 worktree 均已 remove+分支已删;合并后回归全绿 |

## Decisions Made
| Decision | Rationale |
|---|---|
| [plan-mode:approved] artifact=plans/task-template-align-spec2-20261205/task_plan.md 设计通道=plan-mode 计划审批流 | 示例实物 EX-1/2/3 已随 AskUserQuestion 向用户展示；未获答复按推荐项执行并登记假设；设计产物=docs/superpowers/specs/2026-12-05-template-align-spec2-design.md:1（brainstorming 实调产出）；证据链 evidence/VC-1..4.out [ev:VC-4] |
| [repair-tier] 档位身份对齐: template_type mini-lite→general；template_ref 迁移至仓内相对路径 skills/task-planner/templates/json/task_plan.template.json | repair-tier 按真实体量重列：计划 500+ 行/4 VC/4 S-unit 超 mini 阈值（skills/task-planner/scripts/check-tier-consistency.sh:203 mini 四条件，行数阈值 150），判定 standard/L1；本计划实态与之相符故随判 |
| [tier-upgrade] 半升级自愈：补登记 TU-1（上轮升级链中断续接） | task-tier-deadzone-fix-20261125/task-tpi-p0-fixes-20261202: state-first upgrade; anchor=/home/terry/.zcode/skills/task-planner/scripts/lib/tier-upgrade-lib.sh:1 |
| [template-select] 选 standard 通用计划档，不选项目级 rule-clause-cascade 模板 | 本任务=通用模板规范对齐（kit v2 lineage/调研两块/selftest 期望动态化），非规则或条款级联修订场景；豁免判据=check-tier-consistency.sh:166（general/mini-lite 需登记 template-select 理由）；项目模板定位见 .zcode/plan-templates/README.md:1 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| worktree 首次建到 plans/<task>/tmp/worktrees/（计划目录内），违反 11.2 路径约定 | 1 | git worktree remove --force 错位目录→复用 wt 分支于仓库根绝对路径重建；后续 checkpoint/merge 均用绝对路径 | git worktree add 一律写绝对路径或先显式 cd 仓库根；会话内 cd 后创建路径前先 pwd 核对 |

## 🧭 指令理解迭代草稿（Rule 28.2.2 — 执行前方向对齐｜粗稿非定稿）
- **① 原始指令复述（锚）**：<逐字/等价复述，冲突以 user-session-log 原话为准>
- **② 模型理解（理解1）**：目标/对象/范围/约束/验收期望；**不做什么**：<排除项>
- **③ 思路与候选（思路2）**：推导与可选路径；**歧义门控**：`明确-按默认路径` / `歧义-待确认`（列 2-4 选项+推荐+理由）
- **④ 大体执行方向（思路3/4）**：阶段/步骤预判与验收口径（草稿，非计划外承诺；后续以计划/VC 为准）

## 🔒 不变量声明区（Rule 73.3 — 声明后改动须走 73.2 对齐三问）
| 三态 | 条目 | 来源锚 |
|---|---|---|
| 🔒 不变量 | <Goal/VC 表/用户需求原文 R 条目/风格与质量约束，逐条列> | <task_plan.md 对应章节锚> |
| 🔀 可变量 | <执行细节/工序排期/工具选型/S-unit 拆分> | - |
| 📈 学得量 | <执行期新事实/教训/锚点→findings.md/notepad-learnings.md；禁反向改写不变量> | findings.md |

## 🔒 规范基线（Spec-Baseline，Rule 51.15 — 含已确立硬约束时必填）
> 维度=开放标签，经 `.source-registry.tsv` 声明，机制零枚举（Rule 114.0）。
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <如 SPEC-DUR-01> | <如 单镜头时长 4-12s> | <弧规格:5 / skill:53> | <4s≤单镜≤12s；越界即FAIL，禁NOTE豁免> | <sha256 或 n/a(文本片段)> |
2026-11-24 task-session-regression-20261124：修改既有文件的任务，把必保事实以 `MK<n>` 登记在本表——四列对应：目标文件（`spec_id` 列写 `MK<n>` + 目标文件路径）/ 字面片段（`约束原文(verbatim)` 列写必保事实词原文）/ 真源锚（`来源锚(path:line)` 列写派发材料包或事实源出处）/ sha（`来源 sha256` 列写片段摘要或 n/a）；`双向判定式` 列写固定串查证式（如 `grep -cF` ≥1）。
确无可保事实时登记 `MK-NA` 并写明理由，格式：`MK-NA | 无既有事实需保（理由…） | n/a | none(固定串查证不适用) | n/a`；禁止留空。
MK 与 `MK-NA` 均在计划期登记并随 attest 锁定（Rule 51.15 基线锁定口径）。

## 📦 进度产出基线（Rule 111 进度产出防倒退）
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| <如 B-01 模板数量与结构> | <动工前可复核快照/证据锚> | <关键产出与指标> | <禁止删除/降级/替换项；净效果<0 禁止> | <已登记/已回填/none-justified> |
> 无候选时：在上表填一行 `none-justified | <理由> | n/a | n/a | 已登记`（禁止留空/静默省略）。

## 🧩 输出示例与格式契约（Rule 113 — 凡声明输出格式必给可直接查看的完整示例）
> **强制**：本计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown 表格 / CSV / 文件树 / API payload 等），必须在此给出至少 1 个完整可读示例 + 1 个同结构可复用模板，并映射至少 1 个已存在 VC。无格式交付物写 `none-justified（理由）`，禁留空。
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | article.json | JSON | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
### 示例 OE-1 · article.json
- **格式**：JSON
- **对应 VC**：VC-1
**完整示例（可直接查看；字段/层级/类型必须是真实交付物形态，禁省略号与 TBD）**：
```json
{
  "title": "示例标题",
  "count": 3,
  "tags": ["示例标签"]
}
```
**可复用模板（与示例同字段集、同层级，值用占位符；供执行期直接复制填写）**：
```json
{
  "title": "<TITLE>",
  "count": <INT>,
  "tags": ["<TAG_1>", "<TAG_2>"]
}
```
**示例模板（新任务从这里复制）**：上方 `json` 围栏可替换为 `yaml` / `markdown` / `text`；表格类交付物用 Markdown 表格并保留表头 + ≥1 行数据；文件树类用 `text` 围栏给出完整目录层级。填写纪律见 Rule 113.2 / 113.4。

## 🛡 双轮质检与同步完整性声明（Rule 103 — 计划期设计位，standard/full 必填，mini 豁免）
| 登记项 | 值 |
|---|---|
| 双轮质检适用面 | （派发型实质产出 S-unit 清单或「默认全适用」） |
| 豁免登记 | （逐 S-unit+豁免理由；无则写 none） |
| 多文件变更集预判 | （预判触发 103.6 核对清单的 Phase/S-unit；无则写 none） |

## 🎯 核心目标达成裁决（Rule 58.5 — 含目标型需求([目标]标注)的任务终验必填）
| 字段 | 值 |
|---|---|
| **目标型需求** | （R 行编号，如 R1/R3） |
| **裁决** | `solved` / `partial` / `not-solved`（三选一必填） |
| **解决证据锚** | （file#锚点/取证记录行；solved 必填） |
| **未解决面+原因** | （partial/not-solved 必填） |
| **已排除路径** | （not-solved 必填：试过什么+为何不行） |
| **下一步建议** | （not-solved 必填：可执行的下一步）（按 Rule 70：对象路径+看点+动作） |
> 纯手段型任务（用户只要动作/产物，无问题待解）可填 `n/a（纯手段型任务）`——须与需求区标注一致，禁裸豁免。

## 📋 变更标注表（Rule 74.3 — 修订方案必填，无表=无效方案）
任何对既有文件/条目的变更，制定方案时在此逐条登记；本表兼任验收清单（执行后逐行勾核，新增而产物缺失/增量而旧内容被改=FAIL）。用户新指令到达时先转标注行再动任何文件——先标注后执行。
| 编号 | 对象（文件+锚点） | 类型（新增·修改·删除·更新） | 吸收判定（增量·替代·删除） | 用户原话（逐字） | 依据（证据） | 执行动作 |
|---|---|---|---|---|---|---|
| CA-1 | <示例: 文件:锚点> | 新增 | 增量 | <用户原话> | <证据> | <执行动作> |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- [ ] 规范/标准 · 已确认
- [ ] 官方文档 · 已确认
- [ ] 项目内部文档/知识库 · 已确认
- [ ] 文献/论文 · 已确认
- [ ] 图书/教程 · 已确认

## ⚠️ 核心问题定义（强制 - 任务开始前必须回答）
**核心问题**: [解决这个问题后，结果能交付吗？]
**核心问题判断**:
**如果无法回答核心问题，禁止开始任务！**
- [ ] 核心问题解决后，产品/结果能交付吗？
- [ ] 核心问题不解决，其他工作都白费吗？
- [ ] 核心问题的解决方法是清晰的、可执行的？

## 🔍 调研需求与检索计划（Rule 75.1 — 计划期调研需求三态分析）
| S-unit/子目标 | 三态 | 检索关键词（≥2） | 检索渠道（63.2 四步链） | 预期产出形态 | 网络解难评估（R5） |
|---|---|---|---|---|---|
| <S-unit id> | LOCAL-ONLY / NET-RESEARCH / NET-DATA-DEPENDENT | <关键词1>、<关键词2> | WebSearch / Doc Search Agent / research-assistant / GitHub CLI / Forum Search Agent | <findings 小节 / 现成实现 / 媒体参考> | <是/否/不适用> |
> 三态判定：LOCAL-ONLY=本地数据可完全解决（纯机械/簿记/既定步骤）；NET-RESEARCH=需网络调研补充知识/方案/报错解法；NET-DATA-DEPENDENT=必须接入网络数据（实时信息/外部 API/媒体参考/现成实现）。无 NET-* 条目且无豁免声明=计划不完整（check-plan-dispatch 机器校验）。
| 通道层 | 入口/命令 | 失败纪律 | 证据锚 |
|---|---|---|---|
| 0 索引 | `bash <skill>/scripts/project-inventory.sh --root <root> [--check]` | 索引缺失/失败→记录后进声明源扫描 | `[inventory]` |
| 1 声明源扫描 | spec-scan / `.source-registry.tsv` 命中源 | 未命中/失败→进历史层 | `[source-scan]` |
| 2 历史 | plans 历史 / history-miner | 未命中/失败→进知识库层 | `[history]` |
| 3 知识库/corpus | 项目知识库/corpus 检索 | 未命中/失败→进外部层 | `[corpus]` |
| 4 外部 | plan-research-router / WebSearch 降级链 | 失败→换下一外部通道；五层穷尽才可声明受限 | `[external]` |
> Rule 115 通道接线（2026-11-26 task-research-channels-20261126）：调研第 0 步=project-inventory 索引；五层通道失败纪律=当轮换层+留证据，五层穷尽才可声明受限。

## 🔍 证据面清单（Rule 58.1 — 调研/分析/评估/归因类任务计划期必填）
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚（54.5 格式） | 状态 |
|---|---|---|---|---|
| ① 自身样本 | （自身内容/产品/数据） |  |  | ☐ |
| ② 对标样本（58.2 强制） | （竞品/同类成功案例/历史基线，≥1 个可指名） |  |  | ☐ |
| ③ 外部约束 | （平台规则/市场环境/算法机制） |  |  | ☐ |
> 归因类结论（为什么没流量/为什么不如人）在 ② 未完成第一手取证前禁止产出（58.2 无对标取证=无据结论）。
- [ ] ① 自身样本 · 状态
- [ ] ② 对标样本（58.2 强制） · 状态
- [ ] ③ 外部约束 · 状态

## Current Phase
none（Phase 1 complete；outcome COMPLETE）

## Next Step
[一句话下一步动作]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
| Phase | 命中工具面（40.1 六类） | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |
**workflow 编排判定（Rule 40.4）**: [命中 39.8 激活条件（独立并行 ≥3 S-unit 可 fan-out / 长链编排型 / 用户点名）→ 登记『CreateWorkflow 路由（39.8 条件命中）』并执行期按 39.8 三件套主动创建；未命中 → Rule 21.4 独立性守门调度（并行默认+声明制）]
**/goal 对齐（Rule 40.3）**: [本计划 Goal+VC 即 session goal 的证据源;如用户已用 /goal 锚定本任务,在执行范围或 Goal 段注明映射;/goal 为用户侧 harness 命令,技能层不可代调]

## 🛡 防倒退终检（交付/合并前强制）
| 检查项 | 判定方法（机器/可复核） | 证据锚 | 结果 |
|---|---|---|---|
| 既有能力未削弱 | 对照 📦 基线逐项：无未登记删除/降级/替换 | <grep/diff/路径锚> | <PASS/FAIL> |
| 模板解析兼容 | 模板/守卫解析与既有触点兼容（按任务触点验证） | <命令/输出锚> | <PASS/FAIL> |
| 净效果≥0 逐项对照 | 变更涉及既有产出时：消费方影响已登记且净效果≥0（对照 Rule 111.3） | <登记/证据锚> | <PASS/FAIL/不适用> |
| selftest 同集零增量 | 与动工前基线 FAIL 集对比无新增 FAIL | <baseline/final diff> | <PASS/FAIL> |
| 部署位无漂移 | 部署位与产物逐位对照无漂移（按任务部署机制实测） | <diff=0 清单/锚> | <PASS/FAIL/不适用> |
> 净效果判据（Rule 111）：既有产出的删除/降级/替换须登记消费方影响评估且**净效果≥0**，否则 `BLOCK`（禁止拆东墙补西墙，`[PROGRESS-REGRESSION]`）。

## 🔁 收尾回读梳理记录（Rule 84.14 — 迭代环留痕，交付前必填）
| 轮次 | 发现（偏移/遗漏/未利用知识） | 处置（修复动作+证据） |
|---|---|---|
| 1 |  |  |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown（SKILL.md/references/templates）中的历史旁注 / 过期注 / 残留物；**代码文件注释不在清理范围、受保护** | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释不进 Agent 上下文、便于后期理解，属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策（冲突分析 — 实现类默认首选 worktree）
| 字段 | 值 |
|---|---|
| `conflict_scan` | `safe` / `risk`（信号①-⑤ 摘要） |
| `isolation` | `worktree`（实现类默认首选） / `direct`（纯文档/调研或用户否决） |
| `worktree_path` | `<project-root>/tmp/worktrees/{{TASK_ID}}` 或 n/a(Rule 100:tmp/ 入 .gitignore) |
| `branch` | `wt/{{TASK_ID}}` 或 n/a |
| `merge_back` | `pending` / `merged(<commit>)` / n/a |
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/worktree-isolation.md`（决策矩阵/生命周期/合并回合约/反模式）。

## 📊 FMEA 预演（规划期 — v063 方法论引入，指针 {{TASK_PLANNER_ROOT}}/references/methodology.md §R2）
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作（RPN>100 必填，对齐 22.3 ①-⑤） |
|---|---|---|---|---|---|---|
| Phase 1 | （示例）依赖配置缺失 |  |  |  |  |  |
**填写规则**：RPN>100 的 Phase → 兜底动作列必填（写清走 22.3 哪一档：改派/拆细/降档/主进程接管/AskUserQuestion）；RPN≤100 可留空。本表是规划期预演，执行期实际失败仍走 Rule 22.3 完整兜底链，两者不互相替代。（AskUser/呈报按 Rule 70 四要素）

## 🔁 原生 Todo 同步（S1–S5 强制）
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|---|---|---|---|
| Phase 1 | ☐ |  |  |
| Phase 2 | ☐ |  |  |
| Phase 3 | ☐ |  |  |
| Phase 4 | ☐ |  |  |
| Phase 5 | ☐ |  |  |
**基线组 B1-B11（S1 建组必含，B1-B5 逐字保留；B6-B8 不动；2026-11-24 task-session-regression-20261124）**：
B1 修改后验证 / B2 Phase翻转校验 / B3 终验VC复验 / B4 收尾回读 / B5 Todo终态 / B6 引擎检测（OpenSpec/Superpowers）/ B7 对齐核查 / B8 worktree核验 / B9 任务开始前备份 / B10 修改后备份 / B11 Git差异分析与处置。
B9 基线快照：`bash <skill>/scripts/git-baseline.sh snapshot <plan-dir>`；B10 检查点：`bash <skill>/scripts/git-baseline.sh checkpoint <plan-dir> --label <id>`；B11 差异分析：`bash <skill>/scripts/git-baseline.sh diff <plan-dir>`。B9-B11 完成判据=sidecar 证据 `<plan-dir>/.git-baseline.json`，非 todo 勾选。
门禁：B6 未留痕不得声称按引擎推进；B8 未勾实现类不得直接改主树；B9 无基线证据=受管写入未完成；B10 无检查点=Phase 禁 complete；B11 unresolved>0=Phase 禁 complete 且禁出 outcome；缺失（含 B9-B11）=S3 当次重建。
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/todo-sync.md`（映射规则/工具选择/hook 响应协议/反模式）。
- [ ] Phase 1 · Todo 已建
- [ ] Phase 2 · Todo 已建
- [ ] Phase 3 · Todo 已建
- [ ] Phase 4 · Todo 已建
- [ ] Phase 5 · Todo 已建

## Key Questions
1. [Question to answer]
2. [Question to answer]

## Decisions Made
| Decision | Rationale |
|---|---|
|  |  |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
|  | 1 |  | → progress.md Error Log |

## Notes
- Update phase status as you progress: pending → in_progress → complete
- Re-read this plan before major decisions (attention manipulation)
- Log ALL errors - they help avoid repetition

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
|  |  |  |  |

## 📦 Batch Report（批量处理质量门控 — Rule 18.6,批量任务必填）
| 字段 | 值 |
|---|---|
| `total` | n/a（非批量任务或填写实际数量） |
| `success` | n/a（非批量任务或填写实际数量） |
| `failed` | n/a（非批量任务或填写实际数量） |
| `failure_rate` | n/a（非批量任务；批量时填实际比率，>5% → STOP;>20% → 熔断回滚） |
| `sampled_pass` | n/a（非批量任务；批量时填运行后抽 10% 结果） |
| `sampled_fail` | n/a（非批量任务；批量时填运行前抽 2 结果，>0 → 整批熔断） |
| `pre_check` | n/a（非批量任务；批量时填 Q1:否/Q2:有/Q3:能） |
| `rollback_point` | n/a（非批量任务；批量时填回滚点，为空 → 禁止批量） |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理执行 Phase 数 / 总 Phase 数 | / |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |
| 激活子代理数（Rule 96.5） | （Agent() 派发总次数） |
| 最大并行宽度（Rule 96.5） | （并行组数 / 最宽组宽,如 2 组 / 最宽 3） |
| 串行化例外理由（Rule 96.4） | （逐组一句话;无则写 none） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  | - / 0 / ☐ |
| 2 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
| 3 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
- [ ] 1 · 备注(rescue/retry/verify_done)
- [ ] 2 · 备注(rescue/retry/verify_done)
- [ ] 3 · 备注(rescue/retry/verify_done)

## 🔗 Chain 区块交接配置（可选）
### Chain 模式
| 字段 | 值 |
|---|---|
| **chain_mode** | `single` / `linked`（串行接力）/ `fan-out`（一对多派发） |
| **current_block** | Block 1 |
| **handoff_on_complete** | ✅ 是 / ❌ 否 |
### Block 1: [本块名称]（当前块）
| 字段 | 值 |
|---|---|
| **goal** | [本 block 独立目标] |
| **depends_on** | none |
| **passes_to** | Block 2: `[交接产物路径]` |
| **status** | in_progress / pending / complete |
### Block 2: [下游块名称]
| 字段 | 值 |
|---|---|
| **goal** | [下游 block 目标] |
| **depends_on** | Block 1 → `[交接产物路径]` |
| **passes_to** | Block 3: `[...]` |
| **status** | pending |
### 🔗 Handoff 追踪表
| Block | 状态 | 交接产物路径 | 验证命令 | 实际完成时间 |
|---|---|---|---|---|
| Block 1 | - | - | - | - |
| Block 2 | - | - | - | - |
---
