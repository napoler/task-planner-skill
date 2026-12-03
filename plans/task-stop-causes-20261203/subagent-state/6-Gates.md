status: done

# [sub:6-Gates] checkpoint

## T0 目标
给三个门脚本失败出口追加 `[next] <可执行下一步>`，消灭形态 B（失败说明即收尾）。关联 VC2。

## T5 最终结论（8 字段块）
status: done
acceptance: 4/4 - [1:PASS bash -n×3 全部 rc=0; 2:PASS grep 计数 _tp_attest_next=2 / _tp_tier_next=2 / _st_next=2; 3:PASS sync-todos --check final rc=1 且输出 1 条以 [next] 开头的行; 4:PASS --check lock rc=0 且 [next] 行=0]
files: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/attest-plan.sh(+12/-0); /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/check-tier-consistency.sh(+11/-0); /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/sync-todos.sh(+24/-0); /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/findings.md(+6/-0); /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/progress.md(+1/-0)
evidence: bash -n ×3 → 三文件均 rc=0; grep -c ×3 → 2/2/2; `bash sync-todos.sh --check final --plan-dir <plan>` → rc=1，输出 `[next] ▶ 现在做（未执行不得结束回合）：锁定计划；命令：bash .../attest-plan.sh --plan-dir ...`，[next] 行=1; `bash sync-todos.sh --check lock --plan-dir <plan>` → rc=0，[next] 行=0; 附带 `attest-plan.sh --verify <task_plan.md>` → rc=2 + [next] 行=1; `check-tier-consistency.sh <plan>` → rc=1 + [next] 行=1
checkpoint: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/subagent-state/6-Gates.md (status: done)
findings_written: #### [sub:6-Gates] 三处门脚本失败出口追加 [next]（含 set -e 兜底陷阱）
blockers: none
confidence: HIGH
spec_receipt: none

## 偏差登记（不影响验收，已实测）
- 材料包三处插入均逐字落地、既有行零改动。但 sync-todos.sh 顶部 `set -euo pipefail`（:14）使 Python heredoc rc=1 在到达规定的 PYCHK 后插入块之前就终止脚本（初跑 A3 [next] 行=0），该块在 FAIL 路径不可达。为满足验收与用户 R1「没真正解决就停」的真实目标，额外插入一个只读 EXIT trap（`_tp_sync_next`，仅 `--check` 且 rc≠0 时补发 [next]，PASS 零输出，fail-open 不改原 rc）；未修改任何既有行。
