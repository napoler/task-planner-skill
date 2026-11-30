# Drift Check (Rule 15/61) - late update
- time: 2026-11-27 (复核) | trigger: 主进程声明已修阻塞项 | verdict: ALIGNED
- anchors: /mnt/data/dev/task-planner-skill/plans/task-worktree-required-mergeback-20261127/user-session-log.md #1; /mnt/data/dev/task-planner-skill/plans/task-worktree-required-mergeback-20261127/plan-state.json

## Evidence
1. check-scope 弯引号已修复（ASCII 双引号）
   - /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/scripts/check-scope.sh:368-389
   - 实读: `_wt_check_script="$SCRIPT_DIR/check-worktree-required.sh"`、`_wt_out="$(bash "$_wt_check_script" --files "$abs_path" --lines 3 --delivery "$_wt_delivery" --cwd "$ROOT" 2>&1 || true)"`、`grep -q '^REQUIRED worktree'`；原 Unicode 弯引号不在该段。
2. worktree-close gate 失败信息使用动态 task id（非硬编码其他任务）
   - /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/scripts/check-complete.sh:2415
   - 实读: `printf '[worktree-close] ✗ WORKTREE-CLOSE GATE FAILED (%s, R2): 隔离任务未闭环 —%s\n' "$_wtc_task_id" "$_wtc_msgs" >&2`。
3. 主进程声明的验证（本轮未复跑，采信其报告）
   - "bash -n 六脚本全 OK"
   - "check-scope.sh Write <main/skills/.../SKILL.md> cwd=主仓 rc=1 [worktree-required] REQUIRED；cwd=worktree 对 wt 内 SKILL.md rc=0"
   - "[worktree-close] 独立 harness：负例 rc=1 FAILED merge_commit_missing/worktree_still_exists；正例独立 git 夹具 rc=0 OK"
4. 仍未收口的计划/仓库实况（本轮实读）
   - `python3 plan-state.json` => `isolation=null`; P1-P2 complete, P3 in_progress, P4 pending; VC1-VC4 pending。
   - `git -C /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127 status --short` => 7 modified + 2 untracked（实现文件未提交）。
   - `git -C /mnt/data/dev/task-planner-skill status --short`（main）=> 仅两条 .compact-recovery.md M + untracked plans/.zcode/.inventory；无 skills/ 生产变更。

## Conclusion
- 解除先前“不建议合并”的**代码阻塞原因**：已知 check-scope 弯引号接线 bug 已修复；worktree-close 失败信息硬编码已修正；主进程已给出 bash -n/门行为/harness 证据。
- **仍不建议此刻执行合并收口命令**，因收尾闭环未完成（非代码方向偏移，而是合并前提未满足）：worktree 实现未提交；plan-state isolation/VC/P3-P4/merge_back 簿记未反映为完成态（实读仍 null/pending）；render+attest 未完成；未执行 merge --no-ff、worktree remove、branch -d；VC4 要求的真实端到端合并闭环与 AGENTS.md/CLAUDE.md 零改动终验未闭合。
