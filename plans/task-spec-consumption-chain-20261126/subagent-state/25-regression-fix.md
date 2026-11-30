# 25-regression-fix — 规范基线门成片回归修复（Test Engineer / 宿主降级 general-purpose 承载）

- 时间：2026-11-26
- WT：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`（分支 `wt/task-spec-consumption-chain-20261126`，HEAD 86f805bd）
- PLAN：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126`
- 规范携带：SPEC-2 纯 bash（无 python/jq 引入到门本体）；既有检查语义不弱化（夹具只增不删断言、门链只补零 SPEC 跳过）；禁碰 git（全程只做只读 `git status`/`git diff`/`git numstat`，无 add/commit/merge/switch/reset/clean）；改动限于 `selftest-*.sh` 夹具/断言、`check-spec-baseline.sh` A 段一处语义修复、A 段配套 `sync-todos.sh` 一行阈值适配。
- 基线证据：主进程+Verifier 双源全量 fresh 111 脚本 `Total 111 PASS=97 FAIL=14`（master 0 FAIL），原始输出 `/mnt/data/dev/task-planner-skill/tmp/spec-chain-final-regression.out`（本单元收尾已覆盖为最终结果）。

## 一、A 段语义修复（F 一处）

- 文件：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh`
- 改动位置：`MODE=final` 分支入口、`extract_final_rows`/F1..F4 之前，唯一一处新增分支（What/Why + 2026-11-26 + task-spec-consumption-chain 回归修复 A 段注释齐备）：
  - 先数 `task_plan.md` 基线表中 `SPEC-*` 行数；为 0 时打印 `[spec-baseline] ✓ 终验跳过（计划无 SPEC-* 行，无可验基线）`，写 `{"status":"PASS","spec":0,"pass":0,"at":...}` 到 `.spec-final.json`，rc=0 返回，不再跑 F1..F4。
  - Why：零 SPEC legacy 计划无可逐条验真的基线，原 fail-closed 因 verification.md 无核验表误报 F1 并连锁阻断 8 个下游 selftest；计划期 C1 硬门已保证新计划必有基线，终验门只对登记 SPEC 的计划生效。
- 配套适配（按任务授权「若 sync-todos.sh 需一行适配则改，需改则注明」）：`sync-todos.sh` 的 `baseline_b19_receipt()` 计数门槛由 `>0` 改为 `>=0`（含 What/Why + 日期 + 任务号注释），兼容 `spec-scan=0(must:0/ref:0) baseline=PASS(spec:0) final=PASS(0/0)` 形态；三侧车齐备、字段非空与 status=PASS 守卫不变（注意：若 legacy 计划本身无 `.spec-scan.json`/`.spec-baseline.json`，B19 仍按原逻辑空串，不制造假证据）。

## 二、B 段 selftest 追加

- 文件：`.../scripts/selftest-spec-baseline.sh`
- 新增 SB-21（零 SPEC 夹具 `--final` rc=0 且 stdout 含指定跳过提示）与 SB-22（`.spec-final.json` status=PASS / spec=0），头注释同步登记 SB-21..22；夹具 `fixture-zero-spec` 在 TMPBASE 内由 trap 回收。
- 实测：`Total: 22 PASS=22 FAIL=0`，rc=0（原 20 条）。

## 三、C 段 14 个 FAIL 逐个分类与处置（13 非 git-baseline + git-baseline）

| # | 原 FAIL 脚本（原计数） | 根因分类（第一手实跑） | 处置（仅夹具/断言 + A 段） | 复跑结果 |
|---|---|---|---|---|
| 1 | selftest-active-plan（1，T11） | 夹具缺基线（bb 为 attest 锁定对象，仅四锚，被 C1/C2/C3 拒锁） | 升级 bb 夹具：`spec_fixture_scaffold`（9 列基线表+真实 sha 来源锚+零 must 收据+同构 state+核验表+正文点名）；side 指针语义断言零改动 | 29/29 rc=0 |
| 2 | selftest-doc-script-paths（1，T03） | 断言解析口径旧（新门脚本在 task-planner/scripts，verification-gate SKILL.md 用 `<skill>/scripts/check-spec-baseline.sh` 被解析为卫星自身路径） | 解析器补一条规范化跨技能解析锚（Rule 82 机械层落点）；仍要求文件真实存在，存在性断言不弱化 | 3/3 rc=0 |
| 3 | selftest-evidence-anchor（2，EA-16/19） | 夹具缺基线 → check-complete `[spec-gate] FAILED` 掩盖原断言 | A 段零 SPEC SKIP 自动放行（spec=0 侧车）；selftest 零改动 | 29/29 rc=0 |
| 4 | selftest-evidence-goal-gate（2，EG-22/23） | 同上（spec-gate 阻断） | A 段修复；selftest 零改动 | 23/23 rc=0 |
| 5 | selftest-execution-stability（2，T11a/b） | 夹具缺基线 → 基线 attest 与 posttooluse 重锁均被 spec-gate 拒 | 两处夹具补规范基线契约；h1/h2 仍在补完后计算，哈希链路/归属护栏断言零改动 | 19/19 rc=0 |
| 6 | selftest-final-gate-hash（rc=2，零用例） | 夹具缺基线 → setup_sandbox 的 attest 失败返回 1；补夹具后又遇 git-baseline 门与 state_sha256 权威源变化 | 夹具补契约；selftest 进程 `TASK_PLANNER_GIT_BASELINE_ENFORCE=off`（既有先例）；①②篡改同时覆盖 plan 与 plan-state.json 并同步还原，适配 verify 以 state_sha256 为权威的新契约；六夹具 SKIP-BY-HASH 断言零改动 | 22/22 rc=0 |
| 7 | selftest-gate-injection（3，GI-02/04/11） | spec-gate 阻断正例 | A 段修复；零改动 | 11/11 rc=0 |
| 8 | selftest-git-baseline（4，T5e/f/h/i） | spec-gate 阻断 check-complete 的正例/warn/off 档 | A 段修复；零改动 | 53/53 rc=0 |
| 9 | selftest-mechanism-profile（3，MP-17/18/19） | spec-gate 阻断三档行为 | A 段修复；零改动 | 19/19 rc=0 |
| 10 | selftest-plan-audit-gate（6，PAG-14..19/15/16） | 夹具缺基线拒锁 + 新 state 触发 planctl audit JSON 权威源（progress.md 正则判定被取代） | 仅 attest 用例夹具补契约；`ag_audit_set` 在 state.audits 中同步表达 APPROVED/REJECTED（14 首轮 APPROVED、二轮 REJECTED，16 APPROVED，15/17/19 无留痕）；审计门断言本体与门脚本零改动 | 24/24 rc=0 |
| 11 | selftest-requirement-coverage（2，RC-19/20） | spec-gate 阻断负/正例 | A 段修复；零改动 | 28/28 rc=0 |
| 12 | selftest-session-log（2，SL-11a/b） | spec-gate 阻断 enforce 档 | A 段修复；零改动 | 31/31 rc=0 |
| 13 | selftest-summary-readability（1，SRV-12） | spec-gate 阻断级联脚本之一 | A 段修复；零改动 | 13/13 rc=0 |
| 14 | selftest-vc-gate（6，T01..T04/07/08） | spec-gate 阻断正例与 off 档 | A 段修复；零改动 | 11/11 rc=0 |

- 分类汇总：14 个脚本中 10 个由 A 段一处语义修复直接转绿；4 个为夹具/断言升级（active-plan、doc-script-paths、execution-stability、final-gate-hash）+1 个夹具与审计权威源同步（plan-audit-gate）。
- BLOCKER 判定：无。任何脚本均未在分类中发现「必须改门本体才能绿」的情形，`attest-plan.sh`/`check-complete.sh`/`check-spec-baseline.sh` 除 A 段外零 diff，故未触发 STOP。

## 四、验收证据

- ① 全量 fresh（最终）：`bash skills/task-planner/scripts/run-selftests.sh --fresh`，输出文件 `/mnt/data/dev/task-planner-skill/tmp/spec-chain-final-regression.out` 末三行：
  - `Total: 111 PASS=111 FAIL=0 (run=111 reused=0)`
  - `Failed:` 行不存在（0 FAIL）
  - `exit=0`
  - 过程说明：首轮 fresh 曾出现 `selftest-dispatch` T10 FAIL（rc=2，`[96.7] 会话累计派发已超 40 次且未登记 [dispatch-checkpoint]`）。第一手定位为共享 `/tmp/task-planner-agent-count-t` 被多轮 selftest 累加至 45（mtime 04:42，环境残留，非本任务代码回归）；`rm -f` 该单文件后单独重跑 `Total: 31 PASS=31 FAIL=0`，再跑最终全量 111/111。
- ② 门脚本 diff 审计（只读 git 命令）：
  - `attest-plan.sh` mtime 02:47:46、`check-complete.sh` mtime 02:55:22，均早于本单元 04:10 起的编辑；`git diff --numstat` 分别 49/2、46/0，与本单元开始前检查点 21/22/24 记录的基线逐字一致 → **零 diff**。
  - `check-spec-baseline.sh` 为本任务新增未跟踪文件，本单元仅一次 Edit：在 `MODE=final` 入口插入零 SPEC 分支（含 What/Why 注释），F1..F4、C1..C9 与抽取器零删除/零改写。
  - `sync-todos.sh` 本单元仅改 B19 计数阈值一行 + 配套注释（任务 A 段明确授权）。
  - `git status --short` 本单元前后差异集合 = 新增 5 个被修改的 `selftest-*.sh`（active-plan/doc-script-paths/execution-stability/final-gate-hash/plan-audit-gate）；其余 31 个既有修改文件集合零变化。
- ③ 四组 pin（逐条实跑）：spec-baseline `Total: 22 PASS=22 FAIL=0`（rc=0，≥21）｜plan-tier `32/32`（rc=0）｜plan-dispatch `12/12`（rc=0）｜git-baseline `53/53`（rc=0）。
- ④ 夹具清理：`/tmp/spec-baseline-selftest.*` = 0、`/tmp/fg-hash-selftest.*` = 0（脚本 trap 回收）；本单元自建探针 `/tmp/probe-scaffold.ufTKsa`、`/tmp/probe-scaffold-path`、`/tmp/spec-scaffold-lib.sh` 已定向清理；派发计数残留 `/tmp/task-planner-agent-count-t` 已清理（最终全量后回落到 4，属正常单轮计数）。历史 `/tmp/selftest-plan-tier.*`（S23/S24 已披露的 105 个）非本单元产物，未越权批量删除。

## 五、八字段返回

- **status**：done（A/B/C 三段完成；全量 fresh 111/111、四组 pin 全过、门本体零 diff）
- **acceptance**：① 全量 `Total: 111 PASS=111 FAIL=0 (run=111 reused=0)` + `exit=0` 记入 `/mnt/data/dev/task-planner-skill/tmp/spec-chain-final-regression.out`；② attest/check-complete 零 diff（mtime + numstat 对照），check-spec-baseline 仅 A 段一处新增；③ spec-baseline 22 / plan-tier 32 / plan-dispatch 12 / git-baseline 53 全过；④ 夹具与探针清理完成
- **files**：`.../scripts/check-spec-baseline.sh`（A 段）｜`.../scripts/selftest-spec-baseline.sh`（SB-21/22）｜`.../scripts/sync-todos.sh`（B19 一行适配）｜`.../scripts/selftest-{active-plan,doc-script-paths,execution-stability,final-gate-hash,plan-audit-gate}.sh`（夹具/断言升级）｜本检查点（绝对路径见上）
- **evidence**：最终全量回归输出文件；`/tmp/dispatch-clean.out`（31/31）；四组 pin 实跑输出；`/tmp/sf2-*.out`（14 脚本初次复跑 8 绿）、`/tmp/sf3-*.out`（5 脚本夹具升级后）、`/tmp/sf5-final-gate-hash.out`（22/22）；只读 git diff/numstat + mtime 对照
- **checkpoint**：本文件 `/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/subagent-state/25-regression-fix.md`（含 14 个 FAIL 逐个分类与处置行）
- **findings_written**：none — `task_plan.md`/`findings.md`/`progress.md` 为 `plan-state.json` 派生视图（项目 AGENTS.md §5 禁手工 Edit），证据全部落本检查点，交主进程按需 render 回填
- **blockers**：none（首轮 dispatch 环境残留已按上表清理并复验；无门本体改动需求）
- **confidence**：high（每段结论均来自本单元第一手实跑输出 + 只读 diff 审计；全量 fresh 与四组 pin 均为最终态）
