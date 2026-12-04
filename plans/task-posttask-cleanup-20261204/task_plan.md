<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-posttask-cleanup-20261204

- task_id: `task-posttask-cleanup-20261204`
- 时间: created_at=2026-12-04T02:50:40Z / updated_at=2026-12-04T03:39:26Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/sync-cleanup/**,skills/task-planner/templates/task_plan.md,skills/task-planner/SKILL.md,skills/task-planner/scripts/lib/cc-main-gates.sh,skills/task-planner/references/critical-rules-part05.md,skills/task-planner/references/critical-rules.md,skills/task-planner/scripts/selftest-registry.tsv,plans/task-posttask-cleanup-20261204/**,examples/sync-cleanup-demo/** exclude=-
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-posttask-cleanup-20261204


## 🎯 用户需求原文
- **R1（目标）** 用户原话①：「我希望可以创建一个就是用于清理这些垃圾的流程。也就是说，每次执行完任务之后，对所产生的非可用内容，也就是垃圾内容进行清理。确保产出内容的纯粹性，或者说是干净……将那些乱七八糟的无用的东西清理掉」（任务收尾垃圾清理流程）
- **R2（目标）** 用户原话②（核心）：「问题不出在只出在工作处新产生的内容上，而出在就是说修改后，其他相关的内容可能没有同步对齐，这个问题才是最大的问题。就比如上面这个问题，现在已经全部转向了Python加JSON的方案执行，但是还遗留大量的Markdown的方案。那么这就是遗留的垃圾，导致执行过程中会去选用Markdown执行，这就是最大的问题。这些需要在执行任务的时候一起同步清理掉，这才是解快解决问题最大的」（方案切换后旧内容未同步对齐清理=最大痛点）
- **R3（目标）** 用户原话③：「之前我记得做要求做过对齐之类的文档，对齐同步之类的好像没有起效，那也就是出现问题的地地方之一」（既有对齐机制未起效，需查明失效原因并修复）

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [ ] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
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
| R2 | 目标 | 用户原话②（核心）：「问题不出在只出在工作处新产生的内容上，而出在就是说修改后，其他相关的内容可能没有同步对齐，这个问题才是最大的问题。就比如上面这个问题，现在已经全部转向了Python加JSON的方案执行，但是还遗留大量的Markdown的方案。那么这就是遗留的垃圾，导致执行过程中会去选用Markdown执行，这就是最大的问题。这些需要在执行任务的时候一起同步清理掉，这才是解快解决问题最大的」（方案切换后旧内容未同步对齐清理=最大痛点） | VC2 |  |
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
| P3 | complete |  |  | 验证：selftest 两件+registry 登记+C1-C8 实跑+判别性回放 |  |  |
| P4 | in_progress |  |  | 部署闭环：install.sh+verify.sh+部署位形态实测 | 2026-12-04T03:39:24Z |  |
| P5 | pending |  |  | 合并回主仓+worktree 清理+簿记收口 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
| R2 | VC2 |
| R3 | VC3 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | selftest-sync-cleanup.sh 与 selftest-sweep-garbage.sh 全 PASS 且 run-selftests 接入成功 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC2 | examples/sync-cleanup-demo C1-C8 审查命令实跑全 PASS（C2 负控制必须真实 FAIL） | 见 examples/sync-cleanup-demo/review.md 输出对照表 |  |
| VC3 | 部署闭环：install.sh --no-backup 后实位 verify.sh N pass/0 fail，部署位形态实测 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |
| VC4 | 判别性回放：门①检出本仓真实 Markdown→Python+JSON 面残留≥1、处置后 PASS；门② dry-run 命中真实会话状态残留≥1 类 | 见 plans/task-posttask-cleanup-20261204/design-brief.md §7 |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 计划与设计承接（design-brief+条款+scope+基线）
- **Status:** complete
- **Started:** 2026-12-04T03:19:36Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 2: worktree 内实现 skills/sync-cleanup/ 四件套+核心消费点接线+Rule 127
- **Status:** complete
- **Started:** 2026-12-04T03:19:37Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 3: 验证：selftest 两件+registry 登记+C1-C8 实跑+判别性回放
- **Status:** complete
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 4: 部署闭环：install.sh+verify.sh+部署位形态实测
- **Status:** in_progress
- **Started:** 2026-12-04T03:39:24Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 5: 合并回主仓+worktree 清理+簿记收口
- **Status:** pending
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/sync-cleanup/**, skills/task-planner/templates/task_plan.md, skills/task-planner/SKILL.md, skills/task-planner/scripts/lib/cc-main-gates.sh, skills/task-planner/references/critical-rules-part05.md, skills/task-planner/references/critical-rules.md, skills/task-planner/scripts/selftest-registry.tsv, plans/task-posttask-cleanup-20261204/**, examples/sync-cleanup-demo/** |  | plan+user | 2026-12-04T03:19:23Z |

## Current Phase
Phase 4

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-posttask-cleanup-20261204

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| 机制载体=新建卫星 skill（完整 lean-refine 模式：SKILL.md+references 协议+scripts+selftest+可审查实物），非仅条款+表行 | 用户 AskUserQuestion 裁决 2026-12-04，否决轻量方案；卫星 skill 保证机制自包含可演进（Rule 82 分层：非核心域归卫星） |
| 方案切换残留检测源=计划显式声明 from→to：任务做方案切换时在 plan-state changes 段登记（from 关键词/to 方案/处置），机器门按声明关键词扫 Agent 可读面 | 用户裁决采纳推荐项；通用零写死（§2.6），检测源机器可判 |
| 垃圾处置=盘点门 fail-closed 出清单 + Rule 100.6 判废 mv 入 trash/（不物理删）+ --execute 显式才动 | 用户裁决采纳推荐项；R5 安全 + trash 可回取 |
| 豁免收窄：mini/L0-lite 也必跑同步清理门（轻量模式=方案切换残留关键词+垃圾盘点）；仅纯文档/只读任务可 SKIP 登记 | 用户裁决采纳推荐项；小任务是垃圾累积源头，豁免面宽=继续漏 |
| 卫星 skill 命名=sync-cleanup（目录 skills/sync-cleanup/） | 用户 AskUserQuestion 裁决 2026-12-04 |
