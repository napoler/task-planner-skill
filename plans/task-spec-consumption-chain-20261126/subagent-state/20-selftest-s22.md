# S22 checkpoint — 规范基线门 selftest（selftest-spec-baseline.sh + registry 登记）

## 2026-11-26 执行记录
- 执行体: Test Engineer（宿主降级通道 = general-purpose 承载）
- WT: `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`
- PLAN: `/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126`
- 范围: 仅派发指定的 F（新增）与 REG（追加一行）；检查点落本文件；未触碰主仓其它文件与其它 worktree。
- 规范携带: SPEC-2 shell 规范（`set -u` + mktemp 夹具 + trap 清理 + ok/bad 断言仿既有 selftest，纯 bash/grep/sed/awk/sha256sum，零 Python/Node/jq）；SPEC-3 worktree 隔离禁碰 git（全程未执行 add/commit/merge/switch/reset 等写操作，仅只读 `git status`）。

## 落盘改动（逐文件，绝对路径）
1. `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-spec-baseline.sh`（新增，行为级 selftest）
   - 四组断言共 20 条：SB-01..04 正例（9 列基线表 + SPEC×4 kind 四槽 + applies 绑定全部非主进程 S-unit + VC 正文点名 + `.spec-scan.json` 两条 must 全处置 + 核验表 4×PASS → 计划期 rc=0/`.spec-baseline.json`、终验 rc=0/`.spec-final.json`）；SB-05..09 事故形态负例（mini-lite 骨架 rc=1 + stderr C1/C2；mini-lite `template_ref` + `plan_tier: standard` 档位门 rc=1 + 「反向错配」）；SB-10..13 绑定/覆盖负例（漏绑 S2 → C8；删 VC-4 点名行 → C9）；SB-14..19 终验负例（缺行 F2 / 观测 TBD F3 / 结论 FAIL F4，均含 rc=1 与编号）；SB-20 注册表自登记（T02 口径首列恰 1 行）。
   - 夹具设计：mktemp 目录 + `trap 'rm -rf "$TMPBASE"' EXIT`；来源锚为夹具内真实文件，sha 用当次 `sha256sum` 前 12 位替换占位符，避免跨环境漂移；变体用 `clone_fixture` 只复制正例文件再定点 sed，保证正负例仅差一个判定面。
2. `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-registry.tsv`（末尾追加 1 行，真实 tab 四列）
   - `selftest-spec-baseline.sh` / `规范基线计划期九项/终验四项机器门(正向/事故形态/绑定/终验负例)` / `check-spec-baseline.sh 或 planctl spec-scan/spec-brief 或 attest SPEC 接线改动` / `../task-planner/scripts/check-spec-baseline.sh;../task-planner/scripts/planctl.py;../task-planner/scripts/attest-plan.sh`（按派发原文逐字追加，未改既有 111 行）。

## 验收证据（四项全过）
- ① 直接跑 `bash <WT>/skills/task-planner/scripts/selftest-spec-baseline.sh`：`Total: 20  PASS=20  FAIL=0`，exit=0（≥10 的要求满足）。
- ② `bash <WT>/skills/task-planner/scripts/selftest-registry.sh`：T01..T05 全 PASS，`Total: 5 PASS=5 FAIL=0 (registry rows=111, actual selftest=111)`，exit=0（T02 无缺失、T03 无孤儿）。
- ③ `bash <WT>/skills/task-planner/scripts/run-selftests.sh --only spec-baseline`：`[run] selftest-spec-baseline (rc=0 PASS=20 FAIL=0)`、`Total: 1 PASS=1 FAIL=0 (run=1 reused=0)`，exit=0。
- ④ 夹具删除：`bash -n` 语法 OK；`ls -d /tmp/spec-baseline-selftest.*` → 无残留（trap 生效）；注册行 awk 核对 `NF=4` 且四列内容对齐既有行格式。

## 发现 / 过程说明（非 blocker）
- 首轮实测两处脚本自身缺陷并已修复：`printf 'SB-%02d'` 把编号 08/09 当非法八进制输出成 SB-00（改字面 `%s`）；`check-tier-consistency.sh` 的失败行走 stdout 而非 stderr（该断言改捕获合并输出）。修复后 20/20 全过。
- 负例断言口径：spec-baseline 门 `fail()` 双写 stdout/stderr，C*/F* 编号断言按要求从 stderr 单独捕获；档位门按实际输出面取合并流，语义不变。
- `task_plan.md` / `findings.md` / `progress.md` / `verification.md` 为 `plan-state.json` 派生视图（项目 AGENTS.md §5 禁手工 Edit），本单元未写；证据全部落本检查点，交主进程按需 render 回填。

## done
- status: done（验收 ①②③④ 全通过）。
- 返回八字段: status=done / acceptance=4/4 pass（①直接跑 PASS=20 FAIL=0 ②registry T01-T05 全过无孤儿 ③--only spec-baseline rc=0 ④夹具零残留） / files=上述两个绝对路径（F 新增、REG 末尾 +1 行） / evidence=20 条逐条 PASS 明细 + registry 5/5 + run-selftests 1/1 + bash -n OK + /tmp 夹具无残留 / checkpoint=本文件 (status: done) / findings_written=none（派生视图禁手改，证据落本检查点） / blockers=none / confidence=HIGH。
