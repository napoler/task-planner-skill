# Drift Check 2026-12-05 (Rule 61)

- time: 2026-12-05
- trigger: 用户发出新指令（复核本轮 F4 调研根基补齐 + 证据路径改写 + 主仓脏改归属）
- plan: /mnt/data/dev/task-planner-skill/plans/task-posttask-cleanup-20261204/task_plan.md
- anchors: user-session-log.md:5,7,9(R1-R3 原话) + plan-state.json requirements/goals(G1) + progress.md 尾部 ACT-13~20 + scope_boundary(task_plan.md:11)

## Verdict: ALIGNED（证据不足项已标注）

## 逐锚证据
- R1(清理流程，log:5): covered。门② sweep-garbage.sh 存在(`skills/sync-cleanup/scripts/sweep-garbage.sh`, 10009B)；progress.md:94 记 [sweep] 37 项入 trash/、2 活跃误移已恢复；sweep-report.json 存在(12370B)；delivery-summary.md:18/26/59 引用同证据。
- R2(方案切换同步清理=核心，log:7): covered。门① check-sync-cleanup.sh 存在(7286B)；模板同步行 `skills/task-planner/templates/task_plan.md:482`；GATE 接线 `skills/task-planner/scripts/lib/cc-main-gates.sh:1761,1775`；Rule 127 条款（plan/progress 记录）+ SPEC-2 对齐；review.md 存在(6799B) 含 C1-C8/C2负控；progress.md:93/96/98 记 [sync-cleanup] PASS 与 CR 修复。
- R3(对齐机制未起效，log:9): covered。SPEC-1/SPEC-2 PASS 记于 verification.md:55-58（锚 AGENTS.md:75 / CLAUDE.md:35）；AGENTS.md:75,114 与 CLAUDE.md:35 实际含 “Rules 1-127” 锚；progress.md:98/96 记根因修复+CR 三发现闭环。
- G1(四件套+接线+Rule127+selftest+实物+部署): 证据存在于 SKILL.md/protocol(目录)、双脚本、templates/gates/part05 接线（按 plan/verify 记录）、examples/sync-cleanup-demo/review.md、verify 41/0(P4)记录(progress.md:81)。本轮未改机制代码。

## 本轮变更核查（F4 补齐）
- DEC-8(plan-state.json decisions) + RES-N1~N5(plan-state.json research, 5/10=50%)：内容为官方 skills 文档/仓库/README/overview/template URL+claim，服务“调研根基 F4 门”合规与设计支撑（DEC-8 rationale 指向 check-research-footing.sh:595）。未引入新机制/范围扩张。
- 证据不足：DEC-8 声称“WebFetch 实测 2026-12-05”，但本检查点无可复核的 WebFetch 执行日志/抓取产物文件；仅见 plan-state 入账记录。判定=记录存在、过程不可独立复核（不构成 DRIFT，属证据薄弱）。
- progress.md 尾部( ACT-13~20, 2026-12-04)无本轮 RES-N/DEC-8 动作行；delivery-summary.md/lean-refine-report.md 为计划目录内新增文档，属于交付收口材料，未见超出 R1-R3 的新目标。

## 脏工作树归属
- `git status --short` 显示大量 D/M/??：.zcode/plans 旧快照删除、其他 plans/*（gate-systemic-fix/read-delegation/wtg-autoprovision/stopfix/INDEX 等）修改、少量无关 ??。这些路径均不在 delivery-summary.md “产出文件清单/审查清单”所列本任务产出，且 findings.md:65 明确将 hook 漂移标注“非本任务 scope”。结论：存在范围外脏改，但**未被本任务产出误认领**；仍建议提交前按任务边界分拣，避免误入同一提交。

## 建议（非修正）
- 若要声称 F4 外部调研已实测，补可复核抓取凭证（命令/响应摘要落盘）或在 delivery-summary 标注“来源 URL 人工/工具可达性待复核”。
- 收口前处理 next_step/B7 未勾选与 plan-state outcome 未显式 COMPLETE 的簿记一致性（progress 已有 [judge][align]，属状态同步问题）。
