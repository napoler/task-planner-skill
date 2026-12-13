# alignment-review 回执与主进程复核 — task-merge-back-safety-20261213

- 日期：2026-12-13
- 审查方式：隔离 `general-reviewer` 子代理 + `alignment-review` 技能；主进程未内联自审。
- 机械面：`alignment-task.py` 输出 `open_count=0`、`pending_count=1`（报告：`alignment-report.json` / `alignment-report.md`）。
- 独立审查结论：**CHANGES_REQUESTED**（无 P0；7 个 P1；4 个 P2）。
- 合并/部署事实：merge `34e98651594c7b2036ddf034f82999bde19c0daa`，受审树 `4abcba96ec7e9040c355ac429ab0c8f3f1822396` 合并后校验一致；计划证据提交 `7a85eb43aada82d6214e9c3cbb86d2b54765fa19`；六部署位 cmp ALL3_SAME，`verify.sh` 47 pass / 0 fail；VC-1..VC-9 全 pass。

## 审查 P1 清单（子代理原始结论）

1. `skills/task-planner/scripts/selftest-registry.tsv:123` — 审查称删除 `selftest-tier-consistency.sh` 登记行是误删，要求恢复。
2. `skills/task-planner/references/worktree-isolation.md:107` 及 `plan-workflow-part02.md:16`、`plan-workflow-part03.md:7`、`task-discipline/references/critical-rules-discipline-part11.md:12`、`part13.md:43` — 退出码仍写 2-8 / bare 用法，未同步 M 门 9-14、`--rationale-file`、`--accept-risk`、enforce/warn/off。
3. `CHANGELOG.md:8` — [Unreleased] 未登记合并前缺陷分析门、退出码 9-14、新 selftest/lib。
4. `plan-state.json` goals[1].evidence / progress 同名行 — “deploy 失败时 worktree/分支保留且输出回滚命令”的测试声称过强；SM-06 只断言 slot/swap-fail，未断言 worktree/分支；deploy swap 失败路径未打印 `git revert -m 1`。
5. `plan-state.json` goals[2].evidence — “损坏 plan-state / 哈希不一致均有 selftest 固定 token”过强；`PLAN_STATE_UNPARSEABLE` / `HASH_MISMATCH` 实现分支存在，但新/旧 selftest 无触发断言；VC-8 只覆盖 selfcheck 正路径。
6. `alignment-report.json` changed_files[5]/issues[0] — 机械面用工作树 diff，把范围外未提交脏改 `skills/alignment-task/scripts/alignment-task.py` 计入；O1（`.continue` 缺 alignment-task 脚本）是基线/其他任务状态，非本合并门引入。
7. `findings.md` / plan-state FND-1..FND-6、FND-8 的 source 仍指已删除 worktree 绝对路径，合并后行号失真；与 `[sync-cleanup]` 无残留旧引用表述存在张力。

P2：`protected-paths.sh` 末尾缺换行；`smart-merge-back.sh:630` 附近 JSON 解析 `|| echo 0` 可能掩错；source 恢复选项未用保存/恢复写法；`plans/INDEX.md` 未刷新（已声明范围外延后）。

## 主进程第一手复核（2026-12-13）

### P1-1：审查“恢复 registry 行”与 T03 孤儿门冲突，暂不恢复

命令与输出：

- `git show ff089a65:skills/task-planner/scripts/selftest-registry.tsv | grep -n tier-consistency`
  - 基线第 123 行：`selftest-tier-consistency.sh ... ../../workflow-model-tiers/scripts/selftest-tier-consistency.sh;...`
- 当前 `skills/task-planner/scripts/selftest-registry.tsv` 无 `tier-consistency` 行。
- `ls skills/workflow-model-tiers/scripts/selftest-tier-consistency.sh` 存在（卫星技能内）。
- `skills/task-planner/scripts/selftest-registry.sh` 头注释：`T03 无孤儿: 每个 registry 行指向存在的脚本(改名/删除残留旧行→FAIL)`。
- 实跑：`T01 PASS / T02 PASS / T03 PASS / T04 PASS / T05 PASS`，`registry rows=122, actual selftest=122`。

结论：旧行第一列仍是 task-planner 本地脚本名，实际文件已迁至 `workflow-model-tiers`；T03 按本地名判孤儿。删除该行是为消除 T03 孤儿红；直接恢复会重新引入 T03 FAIL。正确通用修法应是让 registry/T03 支持卫星路径或把登记迁到 workflow-model-tiers 自己的 registry，属独立机制改造，不在本次 warn 一次性授权内。该项以 T03 机器门 + 提交 `53ef3343` + registry 5/5 作为豁免证据，提交隔离审查代理复核；不自行恢复。

### P1-4：部分成立

- 新套件有 `EXIT-14-tree-mismatch`：断言 rc=14、`MERGE_TREE_MISMATCH`、`revert -m 1`；也有 `PHASE-ANALYZE-ONLY` 对 worktree/分支保留的断言。
- 但 `selftest-smart-merge.sh` SM-06（约 :252-259）只跑 `--deploy` 失败夹具并断言 `SWAP-FAIL/STAGE-FAIL`、s1 slot 存活/marker 不变；未断言 worktree/分支保留，也未断言 deploy 失败路径输出 revert。
- `smart-merge-back.sh` deploy 失败出口：:1847 staging、:1870/:1881/:1890 swap、:1899 DEPLOY_DRIFT、:1994 post-verify、:2036 汇总、:2049 deploy-all；这些路径保留 backup/现场并 exit 6/1，但没有统一 merge-sha revert 提示。revert 锚目前明确在 exit14 / report rollback 字段。
- 因此 goals[1].evidence “SM 用例断言 deploy 失败时 worktree/分支仍存在且输出回滚命令”是过称；应据实改写，或另开 follow-up 补 deploy 失败回滚锚与 SM-06 断言。

### P1-5：成立

- `grep -nE 'UNPARSEABLE|HASH_MISMATCH' selftest-smart-merge-analysis.sh selftest-smart-merge.sh` 无触发用例。
- 实现 token：`lib/protected-paths.sh:38 HASH_MISMATCH`、`lib/cc-main-gates.sh:2620 PLAN_STATE_UNPARSEABLE`。
- 现有覆盖主要是 `protected-paths.sh --selfcheck` 正路径、缺 lib fail-closed、ENFORCE=off 旧夹具；损坏 JSON / 篡改哈希的变异断言缺失。goals[2].evidence “均硬失败并输出固定 token”缺少测试证据，需补变异测试或据实降级 evidence，并把测试加固另立 follow-up。

### P1-6：成立但属范围外污染

- `git log ff089a65..34e98651 -- skills/alignment-task/scripts/alignment-task.py` 为空；工作树该文件是其他任务未提交 +3 行脏改。
- 机械面 `alignment-task.py` 用工作树 diff + untracked，导致 changed_files=15（实际提交源文件 14）与 O1 pending。O1 的 `.continue/skills/alignment-task/scripts/alignment-task.py` 缺失是既有部署/其他任务状态，不是本合并门改动造成。
- 不应在本任务中修改/提交/还原 `skills/alignment-task/scripts/alignment-task.py`。

### P1-7：成立（历史锚）

- FND-1..FND-6、FND-8 source 仍为 `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/...`；worktree 已由 `[CLEANUP-DONE]` 删除。
- 这些是合并前历史证据锚；合并后 canonical 文件在主仓 `skills/...`，行号可能随最终提交变化。后续应批量标注“合并前 worktree 锚，权威树=34e98651 / 受审树=4abcba96”，或重定位主仓 file:line；不得手改 render 派生 findings.md，须经 planctl findings source/text 更新后 render。

## 主进程处置边界

- 已完成并授权的一次性 warn 合并仅覆盖 `task-merge-back-safety-20261213` 当次合并与 HR-harness/HR3 基线红留痕；不延伸到新的 follow-up 分支二次 warn 合并。
- P1-2/P1-3/P1-4 代码增强/P1-5 变异测试/P1-7 计划锚批量更正，若改 `skills/**` 或脚本，按 R7/§11.1 需新 worktree；合并会再次触发 M 门 HR3 基线红（deployed-form、lazy-refs、vc-gate），需用户明确二次授权 warn 或先修基线红。主进程不自行授权、不直接在 master 改保护区。
- 本文件只落审查与复核证据；未改任何技能/脚本/部署位。
