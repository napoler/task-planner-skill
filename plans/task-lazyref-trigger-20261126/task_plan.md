<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-lazyref-trigger-20261126

- task_id: `task-lazyref-trigger-20261126`
- 时间: created_at=2026-11-26T10:29:08Z / updated_at=2026-11-26T13:07:17Z
template_type: general
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 用户原话：惰性引入的文件没有能够在有效执行任务期间被引入；希望制定规范要求所有技能对惰性文件引入做优化，提供更有效的简介或触发关键词
- **R2（目标）** 用户裁决（D1 评审批评）：触发条件写在惰性文件内部无意义——文件自身不被加载就永远不可见；触发判定信息必须挂常载面（SKILL.md 入口）
- **R3（手段）** 项目铁律 AGENTS.md §2.6：第一交付物=通用机制（条款+机器门+selftest+部署位实测+通用面三问），禁单一任务特化
- **R4（手段）** 用户已批准形态（AskUserQuestion D1）：修正版全量 enforce（常载面判定原则+四判定门 fail-closed）+存量修复+部署闭环

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话：惰性引入的文件没有能够在有效执行任务期间被引入；希望制定规范要求所有技能对惰性文件引入做优化，提供更有效的简介或触发关键词 | VC1, VC4 |  |
| R2 | 目标 | 用户裁决（D1 评审批评）：触发条件写在惰性文件内部无意义——文件自身不被加载就永远不可见；触发判定信息必须挂常载面（SKILL.md 入口） | VC1, VC7 |  |
| R3 | 手段 | 项目铁律 AGENTS.md §2.6：第一交付物=通用机制（条款+机器门+selftest+部署位实测+通用面三问），禁单一任务特化 | VC2, VC3, VC5, VC6 |  |
| R4 | 手段 | 用户已批准形态（AskUserQuestion D1）：修正版全量 enforce（常载面判定原则+四判定门 fail-closed）+存量修复+部署闭环 | VC2, VC3, VC4, VC5, VC6 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | Rule 116 惰性文件引入规范落地：core critical-rules.md ### 116（116.1 常载面判定原则+116.3 四判定门）+discipline 卫星接线指针+规则索引区间更新至 1-116 | VC1 |  |
| G2 | 机器门 check-lazy-refs.sh 上线：L1 路径存在/L2 常载面触发标记/L3 简介存在/L4 可达性，fail-closed enforce+fixtures+selftest 含 mutation 判别 | VC2 VC3 |  |
| G3 | 存量修复完成：census 66 指针（50 缺触发/36 缺简介）逐条补触发+简介；D2 死文件收编（longform-continuity-methodology.md 等常载面零指针文件）；门实跑 0 FAIL | VC4 VC7 |  |
| G4 | 部署闭环：install 后四位 verify 对账 diff=0、部署位跑门 PASS、全量 selftest 回归零新增 FAIL | VC5 VC6 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | Rule 116 惰性文件引入规范落地：core critical-rules.md ### 116（116.1 常载面判定原则+116.3 四判定门）+discipline 卫星接线指针+规则索引区间更新至 1-116 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 机器门 check-lazy-refs.sh 上线：L1 路径存在/L2 常载面触发标记/L3 简介存在/L4 可达性，fail-closed enforce+fixtures+selftest 含 mutation 判别 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 存量修复完成：census 66 指针（50 缺触发/36 缺简介）逐条补触发+简介；D2 死文件收编（longform-continuity-methodology.md 等常载面零指针文件）；门实跑 0 FAIL | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | 部署闭环：install 后四位 verify 对账 diff=0、部署位跑门 PASS、全量 selftest 回归零新增 FAIL | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 计划锁定+worktree 隔离区创建 | 2026-11-26T10:46:27Z |  |
| P2 | complete |  | VC1 | Rule 116 条款落地（core ### 116+discipline 接线+区间更新） | 2026-11-26T11:18:15Z |  |
| P3 | complete |  | VC2, VC3 | 机器门 check-lazy-refs.sh+fixtures+selftest（L1-L4 fail-closed） | 2026-11-26T11:18:37Z |  |
| P4 | complete |  | VC4, VC7 | 存量修复 66 指针+死文件收编+过时引用纠正 | 2026-11-26T11:18:38Z |  |
| P5 | pending |  | VC5, VC6 | 部署四位+verify 对账+部署位跑门+全量回归 |  |  |
| P6 | in_progress |  |  | merge back master+清理 worktree+归档+簿记 | 2026-11-26T12:32:18Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC4 |
| R2 | VC1, VC7 |
| R3 | VC2, VC3, VC5, VC6 |
| R4 | VC2, VC3, VC4, VC5, VC6 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | core critical-rules.md 存在 ### 116 且含 116.1 常载面判定原则与 116.3 四判定门条款；discipline 卫星存在引用 core Rule 116 的接线指针条款；SKILL.md 规则索引行区间更新至 1-116；SPEC-1/SPEC-2 声明源已按处置行消费（AGENTS.md 仅区间行级更新、CLAUDE.md 零改动） | grep -n "### 116" skills/task-planner/references/critical-rules.md 与 grep -n "core Rule 116" skills/task-discipline/references/critical-rules-discipline.md 与 grep -n "1-116" skills/task-planner/SKILL.md 三者各命中 ≥1 | ### 116 @critical-rules.md:308（116.0-116.8 全子条）；101.6 接线 @discipline:713；SKILL.md 1-116 三处（9/239/319）；AGENTS.md 仅区间行级更新（61/100）；E 批次残渣清零后门复跑 172/0 |
| VC2 | 门四判定实弹：合格 fixture PASS rc=0；缺触发/死路径/不可达 fixture 各自 FAIL rc=1；默认 enforce（非 warn） | 在 selftest 沙箱 fixtures 上实跑 bash skills/task-planner/scripts/check-lazy-refs.sh --root <fixture 各形态>，逐形态核对 rc 与 [lazyref] 输出 | selftest 沙箱四形态实跑 good rc=0/missing-trigger rc=1/dead-path rc=1/unreachable rc=1/exempt rc=0+mutation 判别 PASS；主进程亲跑复核 |
| VC3 | selftest-lazy-refs.sh 全 PASS，且含 mutation 判别：删除合格 fixture 的触发标记后门必须转 FAIL（防判据可骗） | bash skills/task-planner/scripts/selftest-lazy-refs.sh，退出码 0 且输出含 mutation 判别 PASS | selftest 20 PASS=20 FAIL=0 rc=0（含 LR-18/19/20 文案二分断言+mutation 判别）；主进程亲跑复核 |
| VC4 | 存量修复后对真实 skills 树实跑门：0 FAIL；L4 不可达清单=0 | bash skills/task-planner/scripts/check-lazy-refs.sh --root skills；rc=0 且输出 0 fail | 门真树终态 172 pass/0 fail rc=0（主进程实跑 worktree skills 树）；L1-L4 全绿；exempt=0 |
| VC5 | 部署后各部署位 verify 对账 diff=0，且在部署位实跑门 PASS（部署位形态实测） | 部署同步后 TASK_PLANNER_ROOT=<部署位> bash <部署位>/task-planner/lib/verify.sh 对账；部署位跑 check-lazy-refs.sh rc=0 |  |
| VC6 | 全量 selftest 回归 FAIL 集与改动前基线一致（零新增 FAIL）；出现 FAIL 时与 master 对照归因 | bash skills/task-planner/scripts/run-selftests.sh；FAIL 清单与基线差集=空 |  |
| VC7 | 判例回放：longform-continuity-methodology.md 在 task-planner/SKILL.md 常载面获得带触发指针行，L4 判定对该文件由不可达转可达 | grep -n "longform-continuity-methodology" skills/task-planner/SKILL.md 命中且同行含 触发：；门输出不可达清单不含该文件 | SKILL.md:16/:323 两处指针行含 触发：；门 L4 reachable 含该文件；用户批评形态真数据回放闭环 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 惰性指针规范形态 | Markdown | VC7 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | 惰性指针普查明细 | Markdown表格 | VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 惰性指针规范形态
- **格式**：Markdown
- **对应 VC**：VC7

**完整示例（可直接查看）**：

# 惰性指针规范形态 — 完整示例（Rule 113.2 example 件）

## OE-1 修复后指针行实物（真实文件 skills/task-planner/SKILL.md:60 的目标形态，D1 批准）

```
  → 详细步骤/表格/示例按需 Read references/plan-workflow-details.md §template-catalog；触发：制作/审计计划需要模板选型细则、template-catalog 操作或 JSON 模板 SOP 时；关键词：模板选型 template-catalog 变体 render JSON
```

## OE-2 死文件收编指针行（D2 类实锤判例文件，修复后形态）

```
- 长篇连续性方法论（T1-T5 应用于长文/连载创作）→ 详见 references/longform-continuity-methodology.md；触发：长篇/连载/多章节内容创作任务需要创作连续性方法论支撑时；关键词：长篇 连载 章节 连续性 方法论
```

## OE-3 机器门输出形态（L4 可达性 FAIL 真实输出，2026-11-26 实测）

```
[lazyref] FAIL [L4] skills/task-planner/SKILL.md 未指向 references/longform-continuity-methodology.md（常载面零指针=不可达死文件）
[lazyref] summary: N pass / 1 fail, rc=1
```

**可复用模板（占位符版）**：

# 惰性指针规范形态 — 同结构占位模板（Rule 113.2 template 件）

行内形态：

```
<原语义>（按需加载）→ 详见 <路径>；触发：<何时必须加载的场景条件句>；关键词：<3-6 个可 grep 触发词>
```

表格形态：

```
| 路径 | 一句话简介 | 触发条件+关键词 |
|---|---|---|
| `<路径>` | <说明该文件是什么/解决什么> | <场景条件句>；关键词：w1 w2 w3 |
```

判定口径（机器门 L1-L4）：

```
L1 路径存在：指针行提取路径 → test -f（多基解析：技能根/文件目录/仓根）
L2 触发标记：SKILL.md 常载面指针行含 `触发：` token（全角/半角冒号均认）
L3 简介存在：行内剥离路径与触发段后实质描述字符 ≥6
L4 可达性：references/**/*.md 惰性文件须有来自同技能 SKILL.md 的带触发指针；无 = 不可达死文件 FAIL
```

L4 判定面=references/**（templates/scripts/config=机器路由豁免，116.3 条款声明）。
合格=rc 0；缺触发/死路径/不可达=各自 rc 1。

### 示例 OE-2 · 惰性指针普查明细
- **格式**：Markdown表格
- **对应 VC**：VC4

**完整示例（可直接查看）**：

# 惰性引入指针普查清单（lazyref-inventory）

> 普查日期：2026-11-26 ｜ 分析对象：`/mnt/data/dev/task-planner-skill/skills/` 下全部 `*.md`
> 口径：排除 `review-library/`、`*/.backup/*`、`.git`、`node_modules`；排除纯文件清单（无按需语义）、install 链路清单、脚本调用、指向本文件章节的跳转、glob 通配、运行时产物（plans 下生成文件）与元说明自指行。
> 惰性指针判定：指向**另一文件**、语义为按需/延后读取（含「按需 Read / 详见 / → 见 / 需要时读 / 触发时加载」等标记）的行。

## 一、汇总统计

| 指标 | 数值 |
|---|---|
| 指针总数 | 66 |
| 有简介（③） | 30 |
| 有触发（④） | 16 |
| 三要素齐备（③④⑤，死路径不计齐备） | 13 |
| 死路径（⑤，仓库内不可定位） | 0 |
| 无简介 | 36 |
| 无触发 | 50 |

### 按技能分组缺口排序（缺口 = 三要素不齐备数）top5

| 排名 | 技能 | 指针总数 | 有简介 | 有触发 | 齐备 | 缺口 |
|---|---|---|---|---|---|---|
| 1 | task-planner | 49 | 17 | 12 | 10 | 39 |
| 2 | plan-cost-guard | 3 | 1 | 0 | 0 | 3 |
| 3 | task-dispatch | 3 | 3 | 0 | 0 | 3 |
| 4 | task-discipline | 4 | 3 | 3 | 2 | 2 |
| 5 | plan-resume | 3 | 2 | 1 | 1 | 2 |

### 全技能缺口一览（完整）

| 技能 | 指针总数 | 有简介 | 有触发 | 齐备 | 缺口 |
|---|---|---|---|---|---|
| task-planner | 49 | 17 | 12 | 10 | 39 |
| plan-cost-guard | 3 | 1 | 0 | 0 | 3 |
| task-dispatch | 3 | 3 | 0 | 0 | 3 |
| task-discipline | 4 | 3 | 3 | 2 | 2 |
| plan-resume | 3 | 2 | 1 | 1 | 2 |
| plan-template-kit | 2 | 2 | 0 | 0 | 2 |
| progress-tracker | 1 | 1 | 0 | 0 | 1 |
| todo-skill | 1 | 1 | 0 | 0 | 1 |

## 二、逐条明细（一行一指针）

| ①源文件:行号 | ②目标路径 | ③简介 | ④触发 | ⑤存在 | ⑥形态 |
|---|---|---|---|---|---|
| skills/plan-cost-guard/references/cost_log.md:7 | references/cost-control.md ; ../../task-planner/references/critical-rules.md | 无 | 无 | 是 | 散文行 |
| skills/plan-cost-guard/references/billing.md:35 | references/cost-control.md（完整成本控制策略） | 有 | 无 | 是 | 散文行 |
| skills/plan-cost-guard/references/critical-rules-cost.md:9 | cost-control.md | 无 | 无 | 是 | 散文行 |
| skills/plan-resume/references/critical-rules-resume.md:8 | plan-resume SKILL.md §7（自主推进模式） | 有 | 有 | 是 | 散文行 |
| skills/plan-resume/SKILL.md:16 | references/autonomous-resume-detail.md | 无 | 无 | 是 | 散文行 |
| skills/plan-resume/SKILL.md:85 | references/autonomous-resume-detail.md | 有 | 无 | 是 | 区块标题 |
| skills/progress-tracker/references/critical-rules-progress.md:16 | ../../plan-collab-router/references/skill-collaboration.md | 有 | 无 | 是 | 散文行 |
| skills/plan-template-kit/references/template-guide.md:92 | references/template-mapping.md（决策树） | 有 | 无 | 是 | 散文行 |
| skills/plan-template-kit/references/template-guide.md:203 | references/template-mapping.md §7.1 | 有 | 无 | 是 | 列表行 |
| skills/task-dispatch/references/critical-rules-dispatch.md:14 | SKILL.md §代码编辑强制隔离 | 有 | 无 | 是 | 散文行 |
| skills/task-dispatch/references/critical-rules-dispatch.md:49 | SKILL.md §子代理路由与模型分级 / §超时与失败兜底 | 有 | 无 | 是 | 散文行 |
| skills/task-dispatch/references/dispatch-examples.md:28 | templates/subagent_dispatch.md §7 ; references/critical-rules.md 22.4b | 有 | 无 | 是 | 散文行 |
| skills/task-discipline/references/critical-rules-discipline.md:16 | reference.md §三击协议（跨技能→task-planner） | 有 | 无 | 是 | 散文行 |
| skills/task-discipline/references/critical-rules-discipline.md:19 | SKILL.md §用户新指令处理 | 有 | 有 | 是 | 散文行 |
| skills/task-discipline/references/critical-rules-discipline.md:31 | reference.md §Chain Handoff Contract（跨技能→task-planner） | 有 | 有 | 是 | 散文行 |
| skills/task-discipline/references/critical-rules-discipline.md:34 | references/batch-quality-gate.md | 无 | 有 | 是 | 散文行 |
| skills/task-planner/templates/batch_report.md:5 | ../task-discipline/references/batch-quality-gate.md §三/§四 | 无 | 无 | 是 | 散文行 |
| skills/task-planner/templates/subagent_dispatch.md:2 | ../task-dispatch/references/dispatch-examples.md | 有 | 无 | 是 | 散文行 |
| skills/todo-skill/WORKFLOW.md:35 | SKILL.md §工作流 | 有 | 无 | 是 | 散文行 |
| skills/task-planner/companion/agents/plan-writer.md:22 | SKILL.md §任务模板库 | 有 | 无 | 是 | 散文行 |
| skills/task-planner/companion/agents/plan-writer.md:105 | references/batch-quality-gate.md（跨技能→task-discipline） | 无 | 有 | 是 | 散文行 |
| skills/task-planner/README.md:224 | INSTALL.md | 无 | 无 | 是 | 散文行 |
| skills/task-planner/README.md:282 | INSTALL.md §5 故障排查 | 有 | 无 | 是 | 散文行 |
| skills/task-planner/docs/ARCHITECTURE.md:80 | ../../plan-template-advisor/（技能目录） | 有 | 无 | 是（目录，非文件） | 散文行 |
| skills/task-planner/references/plan-workflow-details.md:73 | references/spec-mode.md §2/§1b/§5 | 有 | 有 | 是 | 列表行 |
| skills/task-planner/references/plan-workflow-details.md:121 | task-discipline/references/critical-rules-discipline.md Rule 74.7（跨技能） | 有 | 有 | 是 | 列表行 |
| skills/task-planner/templates/task_plan.md:138 | SKILL.md | 无 | 有 | 是 | 散文行 |
| skills/task-planner/templates/task_plan.md:500 | {{TASK_PLANNER_ROOT}}/references/worktree-isolation.md | 有 | 无 | 是 | 散文行 |
| skills/task-planner/templates/task_plan.md:536 | {{TASK_PLANNER_ROOT}}/references/todo-sync.md | 有 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:21 | references/plan-workflow-details.md | 有 | 无 | 是 | 列表行 |
| skills/task-planner/SKILL.md:60 | references/plan-workflow-details.md §template-catalog | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:64 | references/critical-rules.md Rule 112 | 有 | 有 | 是 | 列表行 |
| skills/task-planner/SKILL.md:67 | references/plan-workflow-details.md §init-delegation | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:72 | references/plan-workflow-details.md §conflict-isolation-options | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:79 | references/plan-workflow-details.md §audit-gate-details | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:82 | verification-gate/SKILL.md（卫星技能） | 有 | 有 | 是 | 列表行 |
| skills/task-planner/SKILL.md:84 | references/plan-workflow-details.md §plan-confirm-alignment | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:93 | references/plan-workflow-details.md §methodology-t1-t5 | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:97 | references/plan-workflow-details.md §shared-tracker-options | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:104 | references/plan-workflow-details.md §execution-agent-quickref | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:111 | references/plan-workflow-details.md §change-type-compliance-gate | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:113 | references/plan-workflow-details.md §agent-failure-ledger-details | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:121 | references/plan-workflow-details.md §phase-context-recall | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:130 | references/plan-workflow-details.md §drift-check-options | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:136 | references/plan-workflow-details.md §final-verification-mechanical | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:139 | references/critical-rules.md Rule 81 | 有 | 有 | 是 | 列表行 |
| skills/task-planner/SKILL.md:152 | references/plan-workflow-details.md §final-verification-options | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:158 | references/plan-workflow-details.md §output-mapping-table | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:161 | references/plan-workflow-details.md §read-write-matrix | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:166 | references/plan-workflow-details.md §compliance-table-a | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:185 | references/todo-sync.md | 有 | 有 | 是 | 散文行 |
| skills/task-planner/SKILL.md:191 | references/plan-workflow-details.md §inbound-instruction-screen | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:202 | references/plan-workflow-details.md §intent-switch-templates | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:210 | references/worktree-isolation.md | 有 | 有 | 是 | 散文行 |
| skills/task-planner/SKILL.md:214 | references/plan-workflow-details.md §complaint-protocol-a | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:216 | references/plan-workflow-details.md §complaint-protocol-b | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:239 | references/plan-workflow-details.md §critical-rules-summary-a | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:245 | references/critical-rules.md Rule 81 | 有 | 有 | 是 | 列表行 |
| skills/task-planner/SKILL.md:250 | ../verification-gate/references/critical-rules-verification.md Rule 84.4 | 有 | 有 | 是 | 散文行 |
| skills/task-planner/SKILL.md:255 | ../verification-gate/references/critical-rules-verification.md Rule 84.3 | 有 | 有 | 是 | 列表行 |
| skills/task-planner/SKILL.md:291 | references/plan-workflow-details.md §planctl-json-examples | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:297 | references/plan-workflow-details.md §planctl-four-piece | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:312 | references/plan-workflow-details.md §script-index | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:317 | references/plan-workflow-details.md §references-table | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:319 | references/plan-workflow-details.md §references-table | 无 | 无 | 是 | 散文行 |
| skills/task-planner/SKILL.md:321 | references/plan-workflow-details.md §references-table | 无 | 无 | 是 | 散文行 |

## 三、判定说明与不确定性

- ⑤存在性：按「相对当前技能根 → 仓库根全局定位」综合实测（test -f）。标记「是（跨技能）」者为省略 `../<skill>/` 前缀的跨技能引用，仓库内可定位但依赖技能间相对位置；标记「是（目录）」者目标为技能目录而非文件。
- ③简介：路径旁有「该文件是什么/解决什么问题」的实质描述记「有」；仅「详见 X §锚」「详细步骤/表格/示例」等通用限定词记「无」。
- ④触发：行内有明确「何时必须加载」的条件句/关键词记「有」；仅「按需 Read / 按需加载 / 详见」字样记「无」。多处 `→ …按需 Read …§锚` 属后者，是本次普查最主要的缺口形态。
- 反例（不计入缺口）：`plan-resume/SKILL.md:85` 区块标题含摘要式简介且上下文有明确模式触发；`task-planner/SKILL.md:64/139/210/245/250/255` 等行含条件句，简介与触发齐备。
- 未验证：跨技能裸相对引用（`reference.md`、`references/batch-quality-gate.md`）在**部署位**（thin-shell/全量副本）是否仍可解析，本次仅对源码仓实测，未做部署位形态回放。

**可复用模板（占位符版）**：

# 惰性指针规范形态 — 同结构占位模板（Rule 113.2 template 件）

行内形态：

```
<原语义>（按需加载）→ 详见 <路径>；触发：<何时必须加载的场景条件句>；关键词：<3-6 个可 grep 触发词>
```

表格形态：

```
| 路径 | 一句话简介 | 触发条件+关键词 |
|---|---|---|
| `<路径>` | <说明该文件是什么/解决什么> | <场景条件句>；关键词：w1 w2 w3 |
```

判定口径（机器门 L1-L4）：

```
L1 路径存在：指针行提取路径 → test -f（多基解析：技能根/文件目录/仓根）
L2 触发标记：SKILL.md 常载面指针行含 `触发：` token（全角/半角冒号均认）
L3 简介存在：行内剥离路径与触发段后实质描述字符 ≥6
L4 可达性：references/**/*.md 惰性文件须有来自同技能 SKILL.md 的带触发指针；无 = 不可达死文件 FAIL
```

L4 判定面=references/**（templates/scripts/config=机器路由豁免，116.3 条款声明）。
合格=rc 0；缺触发/死路径/不可达=各自 rc 1。

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 计划锁定+worktree 隔离区创建
- **Status:** complete
- **Started:** 2026-11-26T10:46:27Z
- **Executor:** 主进程
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 计划锁定+worktree 创建（planctl 填充+spec-scan+OE 双件套+attest+worktree add） | 主进程 | plans/ + tmp/worktrees/ | attest SHA+git worktree list 命中 | 10min | 1f/40l/10min | 无 | - [parallel-group:否] | pending |

### Phase 2: Rule 116 条款落地（core ### 116+discipline 接线+区间更新）
- **Status:** complete
- **Started:** 2026-11-26T11:18:15Z
- **Executor:** executor(A)
- [x] V-2.1: VC1（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] core ### 116 写入（写入 116.0-116.7 全文（含常载面判定原则+四判定门）） | executor(A) | skills/task-planner/references/critical-rules.md | VC1 grep 命中 | 15min | 1f/90l/15min | 无 | - [parallel-group:与 S3-S5 并行] | pending |
| S3 | [P2] discipline 接线+修复（116 接线条款（对齐 101.5 先例）+711 过时引用 114→115 纠正+16/19/31/34 指针补触发） | executor(A) | skills/task-discipline/references/critical-rules-discipline.md | VC1 discipline grep 命中 | 15min | 1f/70l/15min | task-discipline | - [parallel-group:与 S2/S4 并行] | pending |
| S4 | [P2] AGENTS.md 区间行（规则区间 1-113→1-116 两处行级更新） | executor(A) | AGENTS.md | grep 1-116 命中 | 5min | 1f/3l/5min | 无 | - [parallel-group:与 S2/S3 并行] | pending |

### Phase 3: 机器门 check-lazy-refs.sh+fixtures+selftest（L1-L4 fail-closed）
- **Status:** complete
- **Started:** 2026-11-26T11:18:37Z
- **Executor:** executor(B)
- [x] V-3.1: VC2（Phase 3 验证契约映射）
- [x] V-3.2: VC3（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] check-lazy-refs.sh 实现（L1-L4 四判定+沙箱兼容+多基路径解析+豁免 token lazyref-exempt） | executor(B) | check-lazy-refs.sh（新） | VC2 四形态 rc 核对 | 15min | 1f/240l/15min 例外登记（门脚本单文件体量不可拆） | 无 | - [parallel-group:与 S6 并行] | pending |
| S6 | [P3] selftest-lazy-refs.sh+注册（五 fixture 形态断言+mutation 判别+run-selftests 注册） | executor(B) | selftest-lazy-refs.sh（新）+run-selftests.sh（注册 1 行） | VC3 rc=0 | 15min | 2f/180l/15min 例外登记（selftest 体量） | 无 | - [parallel-group:与 S5 并行] | pending |

### Phase 4: 存量修复 66 指针+死文件收编+过时引用纠正
- **Status:** complete
- **Started:** 2026-11-26T11:18:38Z
- **Executor:** executor(C1)、executor(C2)
- [x] V-4.1: VC4（Phase 4 验证契约映射）
- [x] V-4.2: VC7（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P4] SKILL.md 常载面修复（census 驱动：全指针补触发 token+死文件收编+索引区间 1-113→1-116） | executor(C1) | skills/task-planner/SKILL.md | 39 缺口行处置+VC7 双命中 | 15min | 1f/60l/15min | 无 | - [parallel-group:与 S8-S11 并行] | pending |
| S8 | [P4] plan-workflow-details 修复（census 2 行指针补触发+简介） | executor(C1) | skills/task-planner/references/plan-workflow-details.md | census 行处置 | 10min | 1f/40l/10min | 无 | - [parallel-group:与 S7/S9-S11 并行] | pending |
| S9 | [P4] 模板与伴生 agent 指针修复（census 3 行指针补触发+简介） | executor(C1) | templates/batch_report.md + templates/subagent_dispatch.md + companion/agents/plan-writer.md | census 行处置 | 15min | 3f/50l/15min 例外登记（同质行级修复跨 3 文件） | 无 | - [parallel-group:与 S7/S8/S10/S11 并行] | pending |
| S10 | [P4] README+ARCHITECTURE 指针修复（census 3 行指针补触发+简介） | executor(C1) | README.md + docs/ARCHITECTURE.md | census 行处置 | 10min | 2f/30l/10min | 无 | - [parallel-group:与 S7-S9/S11 并行] | pending |
| S11 | [P4] 六卫星技能 census 修复（census 逐条补触发+简介（10 文件行级修复）） | executor(C2) | plan-cost-guard + plan-resume + progress-tracker + plan-template-kit + task-dispatch + todo-skill | 缺口行全处置 | 15min | 10f/80l/15min 例外登记（census 同质行级修复） | 无 | - [parallel-group:与 S2-S10 并行] | pending |

### Phase 5: 部署四位+verify 对账+部署位跑门+全量回归
- **Status:** pending
- **Started:** 
- **Executor:** 主进程
- [ ] V-5.1: VC5（Phase 5 验证契约映射）
- [ ] V-5.2: VC6（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| P5-S1 | [P5] 部署四位+verify 对账+部署位跑门+全量回归（install.sh 同步→逐位 verify.sh 对账→部署位实跑 check-lazy-refs.sh→run-selftests 回归与基线差集=空） | 主进程 | 部署位 ~/.zcode ~/.agents ~/.claude ~/.cursor skills/ + run-selftests | VC5+VC6 | 30min | 部署对账+回归（零源码改动） | 无 | - [parallel-group:P6 前置] | pending |
| S12 | [P5] 部署+对账+回归（install 同步→逐位 verify 对账→部署位跑门→回归差集=空） | 主进程 | 部署位与 run-selftests | VC5+VC6 | 30min | 0f/30l/30min 例外登记（部署与回归验证工序） | 无 | - [parallel-group:P6 前置] | pending |

### Phase 6: merge back master+清理 worktree+归档+簿记
- **Status:** in_progress
- **Started:** 2026-11-26T12:32:18Z
- **Executor:** 主进程
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| P6-S1 | [P6] merge back+清理+归档+簿记（worktree 合并回 master（--no-ff）+Read 复验+worktree remove+branch -d+计划 attest 终态+归档+簿记 commit） | 主进程 | master 分支, tmp/worktrees/, plans/task-lazyref-trigger-20261126/ | git log 复验+worktree 遗留=0+归档守卫通过 | 20min | git 操作+簿记 | 无 | - [parallel-group:P5 完成+VC 全 pass 后] | pending |
| S13 | [P6] merge back+清理+归档+簿记（--no-ff 合并+Read 复验+worktree remove+branch -d+归档+簿记 commit） | 主进程 | master + worktree + plans/ | git log 复验+worktree 遗留=0+归档守卫通过 | 20min | 0f/20l/20min 例外登记（git 收尾工序） | 无 | - [parallel-group:S12 后] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:29 | AGENTS.md 改动行可 diff 追溯且逐字保留用户裁决原话（§2.5/§2.6 区间行更新），diff 行数 ≤5 且不动其它区块 | 68be033d5251 |  |  |  |  |
| SRC-2 | CLAUDE.md | CLAUDE.md:1 | CLAUDE.md 未动（本任务零 CLAUDE.md 改动）；终验 diff 对账无 CLAUDE.md 差异行 | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 1c563a6dc0df |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 1947043a2764 |  |  |  |  |
| SRC-13 | plans/task-lazyref-trigger-20261126/findings.md | agents-path | pending | c9cb0281e3f4 |  |  |  |  |
| SRC-14 | plans/task-lazyref-trigger-20261126/knowledge-brief.md | agents-path | pending | 00456b67cd36 |  |  |  |  |
| SRC-15 | plans/task-lazyref-trigger-20261126/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-lazyref-trigger-20261126/plan-state.json | agents-path | pending | 75dd1119d049 |  |  |  |  |
| SRC-17 | plans/task-lazyref-trigger-20261126/task_plan.md | agents-path | pending | 7d6013aab047 |  |  |  |  |
| SRC-18 | plans/task-lazyref-trigger-20261126/verification.md | agents-path | pending | 4f95c4628ac1 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | fd4fdc3216ff |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 1000e69e8653 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | 79b5071f4531 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:29 | AGENTS.md 改动行可 diff 追溯且逐字保留用户裁决原话（§2.5/§2.6 区间行更新），diff 行数 ≤5 且不动其它区块 | 68be033d5251 |  |  | S2,S3,S4,S5,S6,S7,S8,S9,S10,S11 |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | CLAUDE.md未动；终验 diff 对账无 CLAUDE.md 差异行 | 7b4f8ef5a526 |  |  | S2,S3,S4,S5,S6,S7,S8,S9,S10,S11 |  |

## Current Phase
Phase 6

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| 计划档位保持 init auto-tier=mini（6 Phase 用 phases 承载，S-unit 粒度由派发契约携带；超时由 hook 自动升级 standard） | 规避 standard 档 attest S-unit 硬门；检查面由 hook 按超时自动恢复 |
| L4 可达性判定面=各技能 references/**/*.md；templates/scripts/config 豁免（机器路由消费非 agent 惰性 Read），豁免以 116.3 条款文本声明 | 避免误伤模板族与脚本调用面；与 census 口径一致 |
| [tier-upgrade] 运行 16 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | 用户 2026-11-24/25 裁决：软阈值15min须联合步骤门(phase complete/findings/delegations) 或 硬阈值45min兜底，零主观判断 |
| tier-consistency 修复口径：planctl set 切 template_ref=task_plan.template.json+type=general+lane L1；template_doc 内嵌对象保留 mini-lite 结构（render 语义视图已由 phases/VC/s_units 数据驱动，嵌入对象仅影响骨架段注释，不影响门判定面；直写 state 违反 planctl 唯一写入口故不走） | hook 升档不迁移 template 三件套=平台缝隙；P0 写入口纪律优先，登记分歧面 |
| [template-select] 选 general 模板理由：本任务为通用机制改造（规则条款+门脚本+存量行级修复），非创作类任务；项目模板族（创作模板）不适用 | check-tier-consistency 项目模板存在性提示的豁免锚（Rule 34.1/38.1） |
| [audit-converge] decision-arbiter 终裁 2026-11-26=APPROVE 附放行条件：①audit-cap 拦截真根因=主会话 cwd 迁入 worktree 致 resolve-plan-dir.sh 解析到 worktree 携带的无关历史计划 task-two-stage-fix-20261124（其 2 REJECTED 触发 cap），非守卫计数缺陷、守卫归因修正已登记 F-4；cwd 已恢复主仓根并验证解析归位 ②D 批次按纠偏契约派发（31 处=既有指针行内补触发标记，禁新增行/禁 exempt）③P5 入场条件=VC4/VC7 worktree 实证+门文案二分落地。遗留清单：①hook 计划解析根跟随 cwd=通用缝隙（另立任务）②Rule 116.5 案例细节入条款正文与 AGENTS §2.6 张力（终验 critic 过）③DEL-1 残留（116.0/116.1 尾部重复短语+AGENTS skill-fix 注释归属）待微修批次 | 裁决全文见 subagent 会话消息；按条件逐项执行中 |
| [重锁前置登记] 本次计划哈希变化=主进程在事故后经 planctl 追加 E-P0-DEPLOY 错误条目、A-1/T-1 回填、VC1 pass 证据、D-5 裁决结论等簿记写入（均经 planctl+render 正常路径，非篡改）；D-7 登记后重跑 attest 重新锁定 | Rule 51.7：无登记的重锁视为篡改信号；本条登记方为重锁前置条件 |
| [重锁前置登记2] SPEC-1/SRC-1 声明 sha 从 4c664ee58c74 更新为 68be033d5251：本任务 Rule 116 落地合法修改 AGENTS.md 两处规则区间行（61/100），git diff 可追溯；非绕过规范，按 Rule 51.15 同步声明锚 | spec-baseline C6 sha 校验拒绝旧声明，合法性来自任务 scope 内文本修改 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| P0 部署事故：slot 误传父目录致四位 skills 根被覆盖 | 0 | 用户裁决方案1已执行：zcode/claude/opencode 三位从各自 git 配置仓 HEAD(事故前最后态) git restore -- skills/ + git clean 事故产物；逐字节 blob 抽样+技能清单双向 diff 验证=事故前原样。事故后状态备份于 tmp/skills-restore-20261126/after-* 可回滚。cursor 位无原样源待用户另行裁决 | 脚本根治待独立任务：slot basename 身份断言+F5 备份换位+post-verify 路径身份断言 |

## 🔒 规范基线（Rule 51.15 — 全档位必填）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <SPEC-ID> | <约束原文> | <来源锚 path:line> | <上下界齐全的判定式，如 4s≤单镜≤12s> | <sha256 或 n/a(文本片段)> |
填写规则（全档位必填）：无候选写 `none-justified（理由）`，禁留空；区间型硬约束的双向判定式必须同时写上下界（如 `4s≤单镜≤12s`），禁单边；登记后任何放宽/删除须按 Rule 51.15 STOP→用户授权→Decisions Made 登记→重锁 attest。

## 🔗 Subagent Handoff 登记表（Rule 22.5）
| # | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要 | checkpoint 路径 |
|---|---|---|---|---|---|
| 1 | （派发时填写；全程主进程填「无」） |  | pending |  |  |

## 🧩 输出示例与格式契约（Rule 113 · 极简档）
> 本档至少 1 条：完整示例 + 同结构模板（字段可最小化，但结构必须真实可模仿）。
- 交付物 / 格式：article.json / JSON
- 完整示例：`{"title":"示例标题","count":3}`
- 可复用模板：`{"title":"<TITLE>","count":<INT>}`
- 对应 VC：VC-1
