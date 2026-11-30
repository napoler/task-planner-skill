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
