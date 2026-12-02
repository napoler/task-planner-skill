# S22-S25 派发材料包：selftest 三件套 + registry 登记（逐字采用）

## 1. 目标与需求锚
为"next_step 派生 / 门失败 [next] / 收尾纪律运行时锚"提供可执行 selftest（VC1/VC3/VC4/VC5 的机器验收）。
R1:「频繁在没有真正解决问题前就停止…总是停在没有完成时候」；双锚=专档 #1。

## 2. 计划四文件契约
- task_plan: /mnt/data/dev/worktree 路径见 §7；task_plan.md/findings.md/progress.md 均在 <worktree>/plans/task-stop-causes-20261203/ — 契约同族：task_plan 只读；findings 可追加 `#### [sub:11-ST] <标题>`；progress 可追加 `  - [sub:11] <摘要>`
- 唯一可改文件: <worktree>=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203 下 skills/task-planner/scripts/ 的 selftest-next-step.sh（新建）、selftest-selfheal.sh（新建）、selftest-stop-behavior.sh（新建）、selftest-registry.tsv（追加 3 行）

## 3. 规格一：selftest-next-step.sh（新建，bash，set -uo pipefail，风格对齐 selftest-*.sh 既有夹具模式：TMPDIR 建夹具计划）
夹具：planctl init 一个 standard 计划（填 1 条 requirement/goal/vc/phase）到 $TMPDIR/tp-next-fixture。
断言（每条输出 `PASS <name>` / `FAIL <name>`，结尾输出 `Total: N pass / 0 fail` 风格汇总并据 rc 退出）：
- A1 未 attest 前过门：`planctl recover --fields next_step` 输出含 `▶ 现在做` 且含 planctl 命令
- A2 终态：向夹具 plan-state.json 写 outcome.result=COMPLETE（用 planctl set --field outcome? 若不支持则 python3 - 改 JSON 后 planctl render）→ next_step 含 `✅ 终态 COMPLETE`
- A3 等用户：add --section decisions --json '{"id":"D-X","decision":"测试等待","blocking":true}' → next_step 含 `❓ 等待用户决策`
- A4 置顶：render 后 fixture/task_plan.md 第 14 行内含 `▶ 现在做`
- A5 recover 带出：recover 输出含 `Next Step: ` 且含 `▶`
- A6 计划模式占位：无
- A7 刷新：set S0 checked 后 next_step 变化（不再含 S0）
## 4. 规格二：selftest-selfheal.sh（新建，同风格）
夹具：两个夹具计划：legacy（planctl init 后用 python3 从 plan-state.json 删除 template_checks 段模拟存量）与 tier（planctl init --tier l0-lite 后 set plan_tier=standard 模拟半升级错配）。
断言：
- B1 legacy: `migrate-builtin` 第1遍 migrated 非空；第2遍 migrated=[]（幂等）
- B2 legacy: migrate 后 `sync-todos.sh --check lock` 对该夹具 FAIL 项减少且无 S0 缺项（不要求全 PASS）
- B3 tier: `repair-tier` 第1遍 repaired 非空（template_type 对齐）；第2遍 noop
- B4 tier: repair 后 `check-tier-consistency.sh <fixture>` rc=0
- B5 auto-sidecar: `planctl phase-done --auto-sidecar` --help 显示该 flag；夹具 phase-done 缺 B10/B11 时带 flag 不再拒锁（若实现仅部分场景，则断言 --help + 单场景）
## 5. 规格三：selftest-stop-behavior.sh（新建，同风格）
- C1 planctl.py 含 NEXT_STEP_CONTINUE_PREFIX/TERMINAL/ASK 三前缀常量（grep）
- C2 四个门脚本（attest/tier/sync-todos/check-complete）均含 [next] 出口锚（grep _tp_attest_next/_tp_tier_next/_st_next/_rsp_next）
- C3 薄壳生成器含「回合收尾纪律（Rule 125）」行（grep install-stub.sh）
- C4 zcode-sessionstart.sh 不含「未经用户确认勿自动执行」（grep=0）
- C5 run-selftests 注册表含三个新 selftest（registry 行存在）

## 6. Scope
- 范围=新建 3 个 selftest + registry 追加 3 行；禁改其他文件；禁 git add/commit/checkout/reset
## 7. 工作路径 / 时长
- worktree: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203；30 分钟
## 8. 返回格式(严格 8+1 字段)
```
status: done | partial | failed | timeout
acceptance: <n>/<total> - [逐项 PASS 行]
files: <绝对路径>(+N/-M); ...
evidence: <命令→关键输出行>; ...
checkpoint: <绝对路径> (status: done|failed)
findings_written: #### [sub:11-ST] | none
blockers: none | <一句话>
confidence: HIGH | MED | LOW
spec_receipt: none
```
## 9. checkpoint 落盘路径(强制)
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/subagent-state/11-ST.md
