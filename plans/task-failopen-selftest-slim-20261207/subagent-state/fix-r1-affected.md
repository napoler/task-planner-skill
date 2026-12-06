# CR-r1 修复 checkpoint — task-failopen-selftest-slim-20261207

- status: done
- acceptance: CR-r1 四项（MAJOR diff 采集、W-1 注释、W-3 check-complete 域映射、usage 文档钉死）全部落地；bash -n、staged/untracked 捕获实证、5 项回归、--only/裸 --status 原行为验证全通过；结束时 worktree 仅 run-selftests.sh 相对 HEAD 有修改，无 staged/untracked 残留。
- files:
  - `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-failopen-selftest-slim-20261207/skills/task-planner/scripts/run-selftests.sh`（唯一源码文件，6 增 5 删）
  - 本 checkpoint：`/mnt/data/dev/task-planner-skill/plans/task-failopen-selftest-slim-20261207/subagent-state/fix-r1-affected.md`
- evidence:
  1. 语法：`bash -n skills/task-planner/scripts/run-selftests.sh` rc=0（编辑后与收尾各复验一次）。
  2. MAJOR 修复实证：diff 采集改为 `diff BASE...HEAD --name-only` + `diff HEAD --name-only` + `ls-files --others --exclude-standard`，`|| _aff_diff=""` 保留。
  3. staged 捕获实证：对 `knowledge/entries/guard-attest-completion-gates.md`（路径含 attest，不在基线 diff 域内）追加 1 行并 `git add` → 默认 `--affected --status` 子集从基线 4 项扩为含 `selftest-plan-audit-gate|selftest-vc-gate|selftest-locked-decisions`；`--base HEAD` 隔离对比同样命中。测后 `git reset -q` + `git restore` 还原。
  4. untracked 捕获实证：新建（不 add）`skills/task-planner/scripts/waiver-log-probe.md` → 默认 base 与 `--base HEAD` 均命中 `selftest-waiver-log`；`--base HEAD` 无该文件时基线仅 3 个 run-selftests 域脚本，证明命中增量来自 untracked。测后 `rm` 删除。
  5. W-3 映射补漏：`check-complete`/`cc-main-gates`/`cc-final-gates` 三行名单各补 `selftest-waiver-log`（保持空格分隔）。任务示例以 `|` 串接三域模式，但解析为 `IFS='|' read -r _pat _tests` 只切两列，故按既有三行同名单格式实现，避免破坏 cc-* 模式命中（不改解析逻辑）。
  6. 回归全绿：`selftest-waiver-log.sh` PASS=6 FAIL=0；`selftest-hook-latency.sh`（带 TASK_PLANNER_ROOT）PASS=9 FAIL=0；`selftest-gate-schedule.sh` PASS=30 FAIL=0；`selftest-gate-degraded.sh` PASS=16 FAIL=0；`selftest-softonly-gate.sh` PASS=3 FAIL=0；均 rc=0。
  7. 原行为不变：`--only worktree-required --status` 与裸 `--status` 均仅输出 fingerprint 行、rc=0；`--only worktree-required` 实跑 `Total: 1 PASS=1 FAIL=0` rc=0。
  8. 收尾状态：`git status --short` 仅 ` M skills/task-planner/scripts/run-selftests.sh`；`git diff --cached --name-only` 与 `git ls-files --others --exclude-standard` 均空。
- checkpoint: /mnt/data/dev/task-planner-skill/plans/task-failopen-selftest-slim-20261207/subagent-state/fix-r1-affected.md
- findings_written: 本文件即 findings 落点；未另写报告/分析文档，未改其它文件，未部署、未合并。
- blockers: 无
- confidence: HIGH
