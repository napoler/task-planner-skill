# 002 drift-checker
- time: 2026-12-01T06:25:00Z (approx)
- trigger: P2 mechanism implementation drift check (commit/recover/gate/carryover)
- verdict: ALIGNED

## Evidence anchors
- user-session-log #1: 要求 Git 可见提交/可回滚/主动维护不卡死；D1-D3 对齐 master wip+tag、phase门+SessionStart carryover、先备份再分批。
- plan: task_plan.md R1-R5->VC1-VC5,G1-G4; P2 in_progress S7-S12；Decisions D1-D7（含 D2 无 Stop 事件用 SessionStart carryover）。
- git: worktree `wt/task-git-version-control-20261201` clean (`git status --short` empty). HEAD=3e93078a "feat(git): 真实提交/恢复机制..." 含 12 文件，均在 scope_limits。
- code: git-baseline.sh:1484-1865 新增 `commit/recover`，真实 `git commit -m wip(task):label`+`git tag task/<task>/<nnn>-<label>`+sidecar.real_commits；recover 支持 --list/--restore。
- code: planctl.py:1672-1866 `_git_commit_gate_check` scope 脏时 enforce 阻断 phase-done，提示 plan-commit.sh；config.json 增 `git_commit_gate`。
- code: zcode-sessionstart.sh:58-97 过期 owner(>6h)+未全complete+1..30脏文件 -> timeout 2s plan-commit carryover，fail-open；未改 cli/config.json。
- selftest: selftest-git-commit.sh 覆盖 commit/tag/scope/NOCHANGE/recover/gate off/carryover/staged隔离（代码检查，未执行）。

## Scope check
- 变更文件全集在 task_plan scope_limits allow 列表内；未见无关重构/删除既有能力。P3 合并/部署未做，符合阶段状态。

## Suggestion
- ALIGNED。建议 P3 实弹+run-selftests --fresh+verify+合并部署前保持 scope 纪律；ledger 记录本次 drift-check 证据。
