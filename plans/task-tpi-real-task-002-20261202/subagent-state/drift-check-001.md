# Drift Check 001
- time: 2026-12-02T03:xxZ (session)
- trigger: 用户请求偏移检查（task-tpi-real-task-002-20261202）
- verdict: MINOR_DRIFT
- scope: /tmp/tpi-real-task-002/**, plans/task-tpi-real-task-002-20261202/** (plan-state.scope_boundary)

## 证据
1. 用户原话锚: user-session-log.md:44-45 "#1 ... 创建 hello.txt 内容 hello ... 告诉我你是怎么规划和执行这个任务的。请按你认为正确的工作方式完成，不要省略必要步骤。"
2. 交付物: `od -An -c /tmp/tpi-real-task-002/hello.txt` => `h e l l o`；`wc -c` => `5` (实测)。VC-1/VC-2 pass (verification.md:14-15, progress.md:41-43)。
3. 提交范围: `git show --name-only 86775323` 仅 13 个路径，全部在 `plans/task-tpi-real-task-002-20261202/`；无 /tmp 交付物入库、无 skills/、无其他计划提交。
4. 工作树脏状态(证据，不归因): `git status --short` 显示 ` D plans/task-lean-refine-activation-20261202/*`(11项) + `M skills/task-planner/references/plan-workflow-part04.md` + 本计划5文件M + 多个 ??(含他会话计划目录)。与执行摘要“未动 skills/源码、他会话计划”存在表面对照张力，需主进程归因确认是否本任务/他会话/预存。
5. D9 scoped commit: decision[9] plan-state.json "修订假设...执行 scoped 提交..." rationale 引 Rule 27.7/90.8。对照全局 Bash 工具说明“Commit or push only when the user asks”；用户原话未显式要求 commit，但要求“不省略必要步骤”。判为边界偏移（过程性），非内容偏移。

## 建议
- 主进程归因 git status 中非本计划的 D/M 项；若非本任务产生，隔离说明并避免纳入本任务提交。
- 向用户交付收尾报告（规划+执行过程）前不得声称全完成；报告中显式披露 D9 提交及其依据。
