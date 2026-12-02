# 派发材料包 18：critical-rules.md 索引补 Rule 125 条目（1 行）

文件: skills/task-planner/references/critical-rules.md
插入位置: 紧接行 56（Rule 124 条目）之后、作为列表新行。

插入内容（逐字，单行）:
- Rule 125 回合收尾纪律（P0, 2026-12-03 task-stop-causes-20261203；目标：回合不得以"接下来/下一步/我将…"文字收尾，未达终态必须在本回合执行 task_plan.md 顶部 `▶ 现在做` 命令，计划模式完成计划必须调用 ExitPlanMode；机制=planctl derive_next_step 三态派生 + render 置顶/recover 带出 + 四门失败 [next] 出口 + 三自愈命令 + 薄壳 DELIVERY_BLOCK 第 5 条 + selftest 三件套）

## 验收
1. grep -c '^> Rule 125' 或 grep -n 'Rule 125' 该文件 → 2 处（标题行 1-125 + 新条目行）
2. 该文件其余内容零改动（git diff 仅 +1 行）
3. bash skills/task-planner/scripts/selftest-rule-121-karpathy.sh rc=0
边界: 禁碰其他文件/plans/；禁 git 操作。
