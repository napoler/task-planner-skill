# S4 selftest: selftest-solution-card.sh + registry

## 做了什么
- 在 worktree `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-solution-card-gate-20261206` 内新增 `skills/task-planner/scripts/selftest-solution-card.sh`（已 `chmod +x`）。
- 在同一 worktree 内追加 `skills/task-planner/scripts/selftest-registry.tsv` 一行（登记 selftest-solution-card.sh）。
- 未修改 S2/S3 已存在的其他改动文件；未触碰主仓与其它 worktree 源码。

## selftest 覆盖（T1-T10，对齐设计稿 §5）
- T1 正例：判例回放卡（设计稿 §3 形态：候选1@约束/真源层 改动面=1文件/2行 根因=消除；候选2@产物/实现层 改动面=全稿重写(1文件/316行)+新增规则 根因=压制；verdict 含 uslog:#8）→ `rc=0` 且 `RESULT PASS events=1 paired=1`。
- T2 负例：有 `[correct:c9]` 无配对卡 → `rc=1` 且含 `missing-solution-card`、`id=c9`。
- T3 负例：单候选卡 → `rc=1` 且含 `candidate-count`。
- T4 负例：两候选同层面 → `rc=1` 且含 `layer-count`。
- T5 负例：`改动面=小`（黑名单无度量）→ `rc=1` 且含 `blacklist-metric`。
- T6 负例：跨层（约束/真源层+产物/实现层）verdict 无 uslog 锚 → `rc=1` 且含 `cross-layer-missing-uslog-anchor`。
- T7 负例：缺 verdict 行 → `rc=1` 且含 `missing-verdict`。
- T8 正例：零纠正计划（无 `[correct:*]`）→ `rc=0` 且 `zero-correction PASS events=0`。
- T9 负例：findings.md 缺失 → `rc=2` 且含 `findings.md not found`。
- T10 契约：`--help` → `rc=0` 且输出 `Usage:`。

夹具：`mktemp -d` 沙箱，trap EXIT 清理；每例独立 plan-dir（仅写 `findings.md`，T9 故意不创建）。断言计数 `SC-xx PASS/FAIL`，末尾 `Total: N PASS=x FAIL=y`，FAIL>0 exit 1。

## 验证证据（实测）
- a) `bash -n skills/task-planner/scripts/selftest-solution-card.sh` → `RC=0`
- b) `bash skills/task-planner/scripts/selftest-solution-card.sh` →
  - `SC-01..SC-10 PASS`（10/10）
  - `Total: 10 PASS=10 FAIL=0`
  - exit `RC=0`
- c) `bash skills/task-planner/scripts/run-selftests.sh --only solution-card` →
  - `[run]    selftest-solution-card (rc=0 PASS=10 FAIL=0)`
  - `Total: 1 PASS=1 FAIL=0 (run=1 reused=0)`
  - exit `RC=0`
- d) `grep -c 'selftest-solution-card' skills/task-planner/scripts/selftest-registry.tsv` = `1`；行内容为：
  `selftest-solution-card.sh<TAB>solution-card/Rule 132 方案对比卡<TAB>check-solution-card.sh 或 Rule 132 条款或 gate-schedule 接线改动<TAB>check-solution-card.sh;references/critical-rules-part05.md;config/gate-schedule.tsv;SKILL.md`
- e) `git status --short`（worktree）显示本步新增/修改目标 2 文件：`M skills/task-planner/scripts/selftest-registry.tsv`、`?? skills/task-planner/scripts/selftest-solution-card.sh`。其余 `M/??` 为 S2/S3 既有改动（AGENTS.md/CLAUDE.md/plans/.rule-reservations.jsonl/SKILL.md/config/gate-schedule.tsv/critical-rules*.md/methodology.md/lib/cc-main-gates.sh/check-solution-card.sh），本步未触碰。

## 结论
acceptance: 5/5 pass (a-e)。blockers: none。
