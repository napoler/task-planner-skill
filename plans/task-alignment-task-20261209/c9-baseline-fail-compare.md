# C9 全量 selftest FAIL 集合对比

- master 基线日志: `tmp/worktrees/baseline-master-77e065e7/tmp/baseline-selftest.log`
- 任务分支日志: `tmp/worktrees/task-alignment-task-20261209/tmp/rework-selftest.log`
- 基线总计: (119, 93, 26) / 任务分支总计: (119, 92, 27)
- 基线失败脚本数: 26 / 任务分支失败脚本数: 27

## 新增 FAIL（任务分支有、基线无）
- selftest-hook-latency -> rc=1 FAIL=0

## 消失 FAIL（基线有、任务分支无）
- 无

## 基线失败集合（逐项）
- selftest-absorption-discipline rc=1 FAIL=0
- selftest-agent-coverage rc=1 FAIL=1
- selftest-alignment-preserve rc=1 FAIL=0
- selftest-antiregress rc=1 FAIL=2
- selftest-conclusion-discipline rc=1 FAIL=4
- selftest-cross-validation rc=1 FAIL=1
- selftest-decision-grading rc=1 FAIL=1
- selftest-doc-script-paths rc=1 FAIL=1
- selftest-dual-qc rc=1 FAIL=3
- selftest-enumerate-first rc=1 FAIL=1
- selftest-error-loop rc=1 FAIL=2
- selftest-evidence-goal-gate rc=1 FAIL=1
- selftest-execution-stability rc=1 FAIL=3
- selftest-mechanism-profile rc=1 FAIL=2
- selftest-media-agents rc=1 FAIL=1
- selftest-planctl-chokepoints rc=1 FAIL=2
- selftest-reflect-verify rc=1 FAIL=1
- selftest-requirement-coverage rc=1 FAIL=3
- selftest-review-library rc=1 FAIL=1
- selftest-scope-boundary rc=1 FAIL=2
- selftest-skill-split rc=1 FAIL=7
- selftest-subagent-activation rc=1 FAIL=4
- selftest-summary-readability rc=1 FAIL=2
- selftest-tier-b rc=1 FAIL=4
- selftest-tool-selection rc=1 FAIL=4
- selftest-veto rc=1 FAIL=1

## 机器初判: FAIL（26 → 27，唯一差异 `selftest-hook-latency`）

## 复核与裁定（2026-12-09）

原始对比不改写；对唯一差异项做两端单独复跑（脱离两轮并行负载）：

| 侧 | 复跑 1 | 复跑 2 | 复跑 3 |
|---|---|---|---|
| 任务分支（worktree `task-alignment-task-20261209`） | rc=1 | **rc=0** | rc=1 |
| master 基线（worktree `baseline-master-77e065e7`） | rc=1 | rc=1 | — |

日志：`tmp/hook-latency-isolated-{1,2,3}.log`（各侧 worktree 内 tmp/）。

裁定依据：
1. 该项 rc=1 时 `FAIL=0`——无断言失败，仅 `p95<=300ms / max<=1000ms` 时限超限（9 组合中 1–3 项）。
2. **master 基线单独复跑同样 2/2 rc=1**，任务分支还出现 1 次 rc=0；两端均不稳定，差异方向与"任务引入回归"相反。
3. 与既有判例同型：`plans/task-content-quality-contract-20261209/findings.md` F-impl-2 已记录 93/26 → 92/27 且唯一差异同为 `selftest-hook-latency`，定性为环境性波动。

## 最终判定: PASS（零新增真实回归；`selftest-hook-latency` 附环境限定，不作无条件声称）
