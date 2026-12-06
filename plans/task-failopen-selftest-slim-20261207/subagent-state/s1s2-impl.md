# S1/S2 实施 checkpoint — task-failopen-selftest-slim-20261207

- status: PASS
- acceptance: S1/S2 范围内两文件改完且全部验证通过；未触碰其它文件、未部署、未合并
- files:
  - `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-failopen-selftest-slim-20261207/skills/task-planner/scripts/lib/waiver-log.sh`（S1，21 行新增 + 契约注释 2 行）
  - `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-failopen-selftest-slim-20261207/skills/task-planner/scripts/run-selftests.sh`（S2，usage/参数/变量/受影响面计算 + grep -qE 配套）
  - 本 checkpoint：`/mnt/data/dev/task-planner-skill/plans/task-failopen-selftest-slim-20261207/subagent-state/s1s2-impl.md`
- evidence:
  1. 语法：`bash -n scripts/lib/waiver-log.sh` rc=0；`bash -n scripts/run-selftests.sh` rc=0
  2. S1 去重实证（/tmp/wtest-N1qnq6）：首记 1 行；同因再记仍 1 行且 stderr 出现「既有同因豁免在案（gate=check-complete.sh via=测试同因去重…，在案 1 条，去重不重复记账）」；换 via 后 2 行（不同因不误伤）
  3. S1 升级提示实证：手工追加 3 条同因行后 record 同因 → 行数未增（5），stderr 出现「同因豁免在案已达 3 条（≥3 升级线）」+ 产出/声明可选的人工裁决指引
  4. S2 选子集实证：`--affected --status` → `[affected] 命中域映射 → 子集模式: selftest-assertion-guard|selftest-registry|selftest-todo-plan-integration|selftest-waiver-log`；`--base=c0c8719e~1 --affected --status` → 额外命中 `selftest-format-contract|selftest-locked-decisions|selftest-plan-audit-gate|selftest-vc-gate`，证明 format-contract/plan 域映射可用；`--only worktree-required --status` 与裸 `--status` 输出不变；备选模式实跑 `--only 'selftest-waiver-log|selftest-hook-latency'` → Total: 2 PASS=2 FAIL=0（证明 grep -qE 使 | 备选真正生效）
  5. 回归：`selftest-waiver-log.sh` Total: PASS=6 FAIL=0 rc=0；`selftest-hook-latency.sh` Total: PASS=9 FAIL=0 rc=0；`selftest-tier-consistency.sh` Total: PASS=9 FAIL=0 rc=0（含 --only 缓存双跑一致 TC-09）。`selftest-run-selftests.sh` 在 worktree 中不存在，按指令改跑 hook-latency 抽样
- checkpoint: findings_written
- blockers: 无。说明两点事实偏差（非阻塞）：①本 worktree 分支 HEAD 与 master 同点，`master...HEAD` 为空、未提交 diff 仅两目标文件，故默认 `--affected` 未命中 format-contract 域；用 `--base=c0c8719e~1` 可复现该域命中。②依据用户「修正方案」将映射表名单列改为空格分隔；因 `IFS='|' read` 只切两列，域模式改为单条 grep -E 表达式、一个域多个模式各占一行（开放清单可增补）；并把两处 `grep -q "$ONLY"` 改为 `grep -qE -- "$ONLY"`，否则 `a|b|c` 在 BRE 下被当字面量会选中空集。另将 waiver-log.sh 头部「重复出现仍逐次追加」契约注释同步为去重新契约。
- confidence: HIGH
