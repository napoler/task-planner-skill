<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-read-delegation-20261203

- task_id: `task-read-delegation-20261203`
- 时间: created_at=2026-12-02T20:23:11Z / updated_at=2026-12-02T23:00:46Z
template_type: general
template_ref: /home/terry/.zcode/skills/task-planner/templates/json/task_plan.template.json
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-dispatch/**,skills/plan-cost-guard/**,skills/plan-resume/SKILL.md,skills/task-planner/scripts/selftest-read-delegation.sh,skills/task-planner/scripts/selftest-registry.tsv,plans/task-read-delegation-20261203/**,docs/superpowers/specs/** exclude=AGENTS.md,CLAUDE.md,README_zh.md,~/.zcode/**,其他 skills/**
> ▶ 现在做（未执行不得结束回合）：锁定计划；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh --plan-dir /mnt/data/dev/task-planner-skill/plans/task-read-delegation-20261203


## 🎯 用户需求原文
- **R1（目标）** 用户原话：我发现当前项目存在问题 比如下面这个明明就是一个文件内容读取竟然连续拆分为多次
- **R2（目标）** 用户原话：你这里最大的问题是将这个文件的读取放在了主进程中执行，因为主进程执行你来回读，读毫无意义的上下文堆积，导致整个任务偏移的非常严重。如果说你将该尤其你上面提到的一个大文件的读取，为什么不放在子代理中处理？这样的话就不会出现这种堆积上下文的问题，也可以使用相对较小的模型来降低负担。
- **R3（目标）** 用户裁决：三项一起治成一族；仅 skill 条款；静态锚 selftest；先只改源码部署另议；主进程直读上限=200 行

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
| B4 | 收尾回读对账 | [x] | 全量回读专档#1→最新 |
| B7 | 对齐核查 | [ ] | 复用ALIGN-ANCHOR门 |
| B17 | 口径对齐 | [ ] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [ ] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [ ] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [ ] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [ ] | .spec-final.json PASS |

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话：我发现当前项目存在问题 比如下面这个明明就是一个文件内容读取竟然连续拆分为多次 | VC-1 | 判例 |
| R2 | 目标 | 用户原话：你这里最大的问题是将这个文件的读取放在了主进程中执行，因为主进程执行你来回读，读毫无意义的上下文堆积，导致整个任务偏移的非常严重。如果说你将该尤其你上面提到的一个大文件的读取，为什么不放在子代理中处理？这样的话就不会出现这种堆积上下文的问题，也可以使用相对较小的模型来降低负担。 | VC-1, VC-3, VC-4 | 根因 |
| R3 | 目标 | 用户裁决：三项一起治成一族；仅 skill 条款；静态锚 selftest；先只改源码部署另议；主进程直读上限=200 行 | VC-2, VC-5, VC-6 | 裁决 |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 主进程禁止直读 >200 行文件正文（无论后续是否改动），必须派子代理只回收结论+锚点（Rule 13.1-13.3） | PASS verification.md（VC-1 行：新 selftest 23/23） | deliverable |
| G2 | 补齐悬空指针：task-dispatch/SKILL.md 真实存在 §子代理路由与模型分级（阈值单一数值源+模型档位+回执形态） | PASS findings.md（F1/F2 指针悬空定性） | deliverable |
| G3 | 消除 500 行双源（plan-cost-guard 两处 + dispatch-part04 A4 行），统一引 Rule 13.1 | PASS verification.md（VC-6 行：8 文件改动面） | deliverable |
| G4 | 读取后行为边界（零命中不扩范围）+ 禁一次性内联脚本，纳入 13.5/13.7 | PASS findings.md（F2 根因链与 13.5/13.7） | deliverable |
| G5 | 静态锚机器门守护上述全部：防指针再悬空、防旧文案回潮 | PASS lean-refine-report.md（E1/E2/E3） | deliverable |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 主进程禁止直读 >200 行文件正文（无论后续是否改动），必须派子代理只回收结论+锚点（Rule 13.1-13.3） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 补齐悬空指针：task-dispatch/SKILL.md 真实存在 §子代理路由与模型分级（阈值单一数值源+模型档位+回执形态） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 消除 500 行双源（plan-cost-guard 两处 + dispatch-part04 A4 行），统一引 Rule 13.1 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | 读取后行为边界（零命中不扩范围）+ 禁一次性内联脚本，纳入 13.5/13.7 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G5 |  | 静态锚机器门守护上述全部：防指针再悬空、防旧文案回潮 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1 | 重写 Rule 13.1-13.7 | 2026-12-02T20:40:38Z |  |
| P2 | complete | S2a, S2b, S2c | VC-1, VC-6 | 补章节+修反向指令+消双源 | 2026-12-02T20:40:39Z |  |
| P3 | complete | S3 | VC-1, VC-2 | 新增 selftest + registry 登记 | 2026-12-02T20:40:41Z |  |
| P4 | complete | S4a, S4b | VC-3, VC-4, VC-5 | 验证与收口 | 2026-12-02T20:40:42Z |  |
| P5 | complete | S5 | VC-1, VC-4 | CR 复审修复与合并 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1 |
| R2 | VC-1, VC-3, VC-4 |
| R3 | VC-2, VC-5, VC-6 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | bash -n 通过且 --only read-delegation 全 PASS | bash skills/task-planner/scripts/run-selftests.sh --only read-delegation |  |
| VC-2 | selftest-registry 一致性 T01-T05 全 PASS | bash skills/task-planner/scripts/selftest-registry.sh |  |
| VC-3 | dispatch 域既有门零回归 | bash skills/task-planner/scripts/selftest-dispatch.sh |  |
| VC-4 | 全量 selftest FAIL 集与 master 基线对照零新增 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC-5 | 纪元未动：PLAN_EPOCH_MAX=124 保持 | grep -n PLAN_EPOCH_MAX=124 skills/task-planner/scripts/plan-constants.sh |  |
| VC-6 | 改动面仅限 8 个目标文件（7 个主改动 + plan-resume 阈值一致性对齐） | git diff --stat |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 重写 Rule 13.1-13.7
- **Status:** complete
- **Started:** 2026-12-02T20:40:38Z
- **Executor:** 主进程（mini 直做，25.3⑥）
- **R 锚定**：R2
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC-1（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 重写 Rule 13 为 13.1-13.7（读旧条款锚 → 写入 13.1-13.7 判定式 → grep 复核锚句） | 主进程（mini 直做，25.3⑥） | skills/task-dispatch/references/critical-rules-dispatch-part01.md | VC-1 | 10min | 1f/19l/10min | 无 | - | pending |

### Phase 2: 补章节+修反向指令+消双源
- **Status:** complete
- **Started:** 2026-12-02T20:40:39Z
- **Executor:** 主进程（mini 直做，25.3⑥）
- **R 锚定**：R2
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
- [x] V-2.2: VC-6（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2a | [P2] SKILL 补路由章节并修反向指令（插入 §子代理路由与模型分级 → 改交付步骤 1/2 → 高危禁令加一条） | 主进程（mini 直做，25.3⑥） | skills/task-dispatch/SKILL.md | VC-1 | 8min | 1f/20l/8min | 无 | - | pending |
| S2b | [P2] plan-cost-guard 两处阈值改引用（17.6 去 500 行数字 → 引 Rule 13.1） | 主进程（mini 直做，25.3⑥） | skills/plan-cost-guard/references/critical-rules-cost.md;skills/plan-cost-guard/references/cost-control.md | VC-6 | 4min | 2f/4l/4min | 无 | - | pending |
| S2c | [P2] dispatch-part04 与 plan-resume 阈值对齐（A4 行与 plan-resume 提取阈值改引用 Rule 13.1） | 主进程（mini 直做，25.3⑥） | skills/task-dispatch/references/critical-rules-dispatch-part04.md;skills/plan-resume/SKILL.md | VC-6 | 4min | 2f/2l/4min | 无 | - | pending |

### Phase 3: 新增 selftest + registry 登记
- **Status:** complete
- **Started:** 2026-12-02T20:40:41Z
- **Executor:** 主进程（mini 直做，25.3⑥）
- **R 锚定**：R3
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC-1（Phase 3 验证契约映射）
- [x] V-3.2: VC-2（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P3] 新增静态锚 selftest + registry 登记（写 21 断言脚本 → 登记 registry → 跑本用例与 registry 门） | 主进程（mini 直做，25.3⑥） | skills/task-planner/scripts/selftest-read-delegation.sh;skills/task-planner/scripts/selftest-registry.tsv | VC-1,VC-2 | 10min | 2f/80l/10min | 无 | - | pending |

### Phase 4: 验证与收口
- **Status:** complete
- **Started:** 2026-12-02T20:40:42Z
- **Executor:** 主进程（mini 直做，25.3⑥）
- **R 锚定**：R3
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-4.1: VC-3（Phase 4 验证契约映射）
- [x] V-4.2: VC-4（Phase 4 验证契约映射）
- [x] V-4.3: VC-5（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4a | [P4] 全量回归与基线对照（worktree 与 master 各跑一次 --fresh → 逐项对照 FAIL 集） | 主进程（mini 直做，25.3⑥） | plans/task-read-delegation-20261203/verification.md | VC-4 | 15min | 1f/0l/15min | 无 | - | pending |
| S4b | [P4] 合并回 master 并清理（merge --no-ff → worktree remove + branch -d → sync-todos --index） | 主进程（mini 直做，25.3⑥） | plans/task-read-delegation-20261203/progress.md | VC-3,VC-5 | 5min | 1f/0l/5min | 无 | - | pending |

### Phase 5: CR 复审修复与合并
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（mini 直做，25.3⑥）
- **R 锚定**：R2
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-5.1: VC-1（Phase 5 验证契约映射）
- [x] V-5.2: VC-4（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P5] 按 CR P1/P2 修复并复验（13.3 口径对齐 13.6 → 放宽 13.6⑤ 标签 → 单一源表述改写 → 负断言加上下文 → 新增 RD-12/13） | 主进程（mini 直做，25.3⑥） | skills/task-dispatch/references/critical-rules-dispatch-part01.md;skills/task-dispatch/SKILL.md | VC-1 | 10min | 2f/8l/10min | 无 | - | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 23db5f523c97 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 98fa7516b74c |  |  |  |  |
| SRC-3 | skills/task-planner/scripts/selftest-registry.sh | asset | pending | 7dfd08ff8776 |  |  |  |  |
| SRC-4 | skills/task-planner/scripts/selftest-registry.tsv | asset | pending | a9dd6f3a261d |  |  |  |  |
| SRC-5 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-6 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-7 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-8 | CHANGELOG.md | agents-path | pending | 6551520472a6 |  |  |  |  |
| SRC-9 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-10 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-11 | README_zh.md | agents-path | pending | 599db169aeeb |  |  |  |  |
| SRC-12 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-13 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-14 | plans/INDEX.md | agents-path | pending | 6b4e505aa3f7 |  |  |  |  |
| SRC-15 | plans/task-read-delegation-20261203/findings.md | agents-path | pending | 2a4206678c62 |  |  |  |  |
| SRC-16 | plans/task-read-delegation-20261203/knowledge-brief.md | agents-path | pending | c4de348673f0 |  |  |  |  |
| SRC-17 | plans/task-read-delegation-20261203/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-18 | plans/task-read-delegation-20261203/plan-state.json | agents-path | pending | ea8fecea5729 |  |  |  |  |
| SRC-19 | plans/task-read-delegation-20261203/task_plan.md | agents-path | pending | 043d5fbb52da |  |  |  |  |
| SRC-20 | plans/task-read-delegation-20261203/verification.md | agents-path | pending | b32ba53b0ba6 |  |  |  |  |
| SRC-21 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-22 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-23 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-24 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 887507e65c9f |  |  |  |  |
| SRC-25 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-26 | skills/task-planner/install.sh | agents-path | pending | e35ac779d743 |  |  |  |  |
| SRC-27 | skills/task-planner/lib/verify.sh | agents-path | pending | 1cf2056e15d0 |  |  |  |  |
| SRC-28 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | bf662f3ac660 |  |  |  |  |
| SRC-29 | skills/task-planner/references/critical-rules.md | agents-path | pending | 5da330bdbbed |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-31 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-32 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-dispatch/**, skills/plan-cost-guard/**, skills/plan-resume/SKILL.md, skills/task-planner/scripts/selftest-read-delegation.sh, skills/task-planner/scripts/selftest-registry.tsv, plans/task-read-delegation-20261203/**, docs/superpowers/specs/** | AGENTS.md, CLAUDE.md, README_zh.md, ~/.zcode/**, 其他 skills/** | plan+user | 2026-12-02T22:51:03Z |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 源码/规则载体（本任务唯一写入面） | skills/task-dispatch/references/critical-rules-dispatch-part01.md, skills/task-dispatch/references/critical-rules-dispatch-part04.md, skills/task-dispatch/SKILL.md, skills/plan-cost-guard/references/critical-rules-cost.md, skills/plan-cost-guard/references/cost-control.md, skills/task-planner/scripts/selftest-read-delegation.sh, skills/task-planner/scripts/selftest-registry.tsv | 其他 skills/**, 仓库 AGENTS.md, CLAUDE.md, README_zh.md |
| 计划目录（全期） | plans/task-read-delegation-20261203/** | 其他 plans/** |
| 部署位（本任务不写） |  | ~/.zcode/skills/**, ~/.claude/skills/**, ~/.agents/skills/**, ~/.config/opencode/skills/** |

## Next Step
▶ 现在做（未执行不得结束回合）：锁定计划；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh --plan-dir /mnt/data/dev/task-planner-skill/plans/task-read-delegation-20261203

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
| conflict_scan | risk（实现类改 skills/ 受管规则面，worktree 隔离） |
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-read-delegation-20261203 |
| branch | wt/task-read-delegation-20261203 |
| merge_back | merged(3de1db6a) |

## Decisions Made
| Decision | Rationale |
|---|---|
| 落点选 task-dispatch Rule 13 而非新增 Rule 125 | Rule 13 本就是子代理隔离强制域；新增编号会牵动纪元与十余处 Rules 1-124 断言，锚=skills/task-planner/scripts/plan-constants.sh:17 |
| 主进程直读上限取 200 行（用户裁决） | 覆盖本次 420 行案例且严于 Rule 21.1/92.2 的 300 行档，避免中间尺寸文件留在主上下文；锚=skills/task-dispatch/references/critical-rules-dispatch-part01.md:12 |
| 不新增 hook/config 键，静态锚 selftest 承载（用户裁决） | PreToolUse 不覆盖 Read，且按用户既往禁重型门裁决；静态锚防回潮，锚=skills/task-planner/scripts/selftest-read-delegation.sh:1 |
| 终验仅剩 stage-advance 未过，交用户裁决（二选一：建 -rc 第二段计划 / 登记 N/A 豁免） | 本任务根因已在 F1/F2 定案并落地机制+守护，深挖与修复同段完成；后续项（AC-05 他任务回归、Rule 36 授权门缺陷）属独立任务，锚=plans/task-read-delegation-20261203/findings.md:16 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| Rule 36 skill-modify warn 持续触发：check-skill-modify.sh 从 render 视图提取反引号 token，而 renderer 输出的 include 单元格无反引号 | 1 | warn 档不阻断；已登记 scope_boundary+scope_limits，门本身未改 | 单独任务修 check-skill-modify.sh 或 renderer 输出 |
| master 存在非本任务引入的红灯：selftest-agent-coverage.sh AC-05「C 表行数=40（应 41）」，由并发任务 5b680350（merge c3dfaf1f）改 agent-coverage.md 引入 | 1 | 不在本任务范围，未擅自修改他任务产物；已上报用户，建议由该任务或后续独立任务补回缺失行 | 跨任务改共享矩阵类文件须同跑 selftest-agent-coverage.sh |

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
Phase 1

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
