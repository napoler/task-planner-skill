# 派发材料包 14：三个 selftest 的 Total 输出对齐 runner 契约（1 行 × 3 文件，逐字采用）

## 背景一句
run-selftests.sh 记账解析只认 `PASS=[0-9]+`/`FAIL=[0-9]+`（run-selftests.sh:132-133）；三个新 selftest
输出的 `Total: %d pass / %d fail` 会被记成 PASS=0（11-27 Task3 修过的"非标准 Total 格式"债务类）。

## 改动（三个文件各改 1 行，old/new 逐字如下）
文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/selftest-next-step.sh
old: printf 'Total: %d pass / %d fail\n' "$PASS" "$FAIL"
new: printf 'Total: %d PASS=%d FAIL=%d\n' "$PASS" "$FAIL"
（文件尾的 exit 判定行不变）

文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/selftest-selfheal.sh
old: printf 'Total: %d pass / %d fail\n' "$PASS" "$FAIL"
old2: [[ $FAIL -eq 0 ]] && exit 0 || exit 1
new: printf 'Total: %d PASS=%d FAIL=%d\n' "$PASS" "$FAIL"
（exit 行不变）

文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/selftest-stop-behavior.sh
old: printf 'Total: %d pass / %d fail\n' :（同上同款行）
new: 同上同款新行

注：三文件该行完全同形 `printf 'Total: %d pass / %d fail\n' "$PASS" "$FAIL"`，逐字替换即可。

## 验收（全过才算 done）
1. bash -n 三脚本 rc=0
2. 三脚本直跑各自 Total 行形如 `Total: 22 PASS=22 FAIL=0`（PASS/FAIL 大写等号）；rc=0
3. runner 集成实测：cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203 &&
   TASK_PLANNER_SELFTEST_CACHE_DIR=$(mktemp -d) bash skills/task-planner/scripts/run-selftests.sh --fresh --only 'next-step|selfheal|stop-behavior'
   输出含三行 `[run]    selftest-next-step (rc=0 PASS=22 FAIL=0)` 同款（PASS= 后为非零数字），
   无 ASSERTION-GUARD-FAIL，Total 行 FAIL=0，rc=0
4. git status 无 .tmp/.swp/~ 残留
