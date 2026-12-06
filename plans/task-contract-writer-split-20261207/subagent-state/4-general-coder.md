# S4 checkpoint — task-contract-writer-split-20261207（general-coder）

status: done
acceptance: PASS — R4/VC4 三断言组落地，selftest-contract-writer-split.sh 8/8 PASS（exit 0，无 FAIL 行）
files:
  - /mnt/data/dev/task-planner-skill/tmp/worktrees/task-contract-writer-split-20261207/skills/task-planner/scripts/selftest-contract-writer-split.sh (新增, 125 行)
  - /mnt/data/dev/task-planner-skill/tmp/worktrees/task-contract-writer-split-20261207/skills/task-planner/scripts/selftest-registry.tsv (+1 行)
evidence:
  - `bash skills/task-planner/scripts/selftest-contract-writer-split.sh` → rc=0；CW-01..CW-08 全 PASS；Total: 8 PASS=8 FAIL=0
  - `bash skills/task-planner/scripts/selftest-registry.sh` → rc=0；T01-T05 全 PASS（registry rows=163, actual selftest=163）
  - `bash skills/task-planner/scripts/selftest-assertion-guard.sh <script> <out>` → rc=0；[assertion-guard] OK: Total: 8 PASS=8 FAIL=0
  - `bash skills/task-planner/scripts/run-selftests.sh --fresh --only contract-writer-split` → rc=0；1 PASS=1 FAIL=0（run=1 reused=0）
  - `bash skills/task-planner/scripts/run-selftests.sh --fresh --only format-contract` → rc=0；1 PASS=1 FAIL=0（既有格式契约守护未被瘦身破坏）
  - `bash -n skills/task-planner/scripts/selftest-contract-writer-split.sh` → rc=0
  - 断言实测关键行：CW-01 rc=3「缺 writer」；CW-03 实际 1992B ≤2000；CW-04 命中 0；CW-06 SU1 rc=1 报错含 s-unit-row/S1/正确形态示例；CW-07 SU1 未落盘；CW-08 S1 rc=0
checkpoint: /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/4-general-coder.md
findings_written: 本 checkpoint（未另改 findings.md；阶段性结论以本文件为交付证据）
blockers: 无（S1/S2/S3 依赖实测全就绪，无 SKIP 分支）
confidence: high

## 变更边界核对
- 仅新增 selftest 脚本 + registry 登记 1 行；未改 spec-contract.py / planctl.py / format-contracts.json / SKILL.md / 既有 selftest（worktree `git status` 中其余 M 项均为 S1-S3 交付面，非本单元改动）。
- 无网络访问；未触碰主仓受管路径/其他 worktree/部署位。
