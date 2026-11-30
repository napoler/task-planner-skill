# 修复后判定式与负例输出（用户裁决修正版：暂存/备份在 ~/.cache）

```
slot   = ~/.zcode/skills/task-planner                    → OK
slot   = ~/.zcode/skills                                 → REJECTED [slot-identity]: basename≠task-planner
stage  = ~/.cache/task-planner-deploy/stage.<pid>        （skills 扫描根外）
backup = ~/.cache/task-planner-deploy/backup.<pid>       （skills 扫描根外）
swap前: mv <slot> → <backup>   # 旧技能立即退出扫描根
swap后: mv <stage> → <slot> → post-verify PASS → rm <backup>
失败: mv <backup> → <slot>    # 回位，备份保留
TEST-ACC-01 parent_slot_rejected → rc=1 REJECTED
TEST-ACC-02 backup_swap_reversible → PASS（旧目录回位，且回位期间不在 skills 扫描根）
TEST-ACC-03 postverify_identity → IDENTITY-MISMATCH（非假绿）
TEST-ACC-04 cache_root_outside_git_and_scan → PASS（~/.cache 非 git 仓且非 skills 子路径）
```
