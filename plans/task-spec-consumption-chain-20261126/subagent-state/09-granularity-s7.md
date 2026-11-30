# S7 checkpoint — check-plan-dispatch.sh 粒度三值 fail-open 收窄（JSON 原生计划）

## 2026-11-26T02:34:00+08:00 start
- 执行体: Code Assistant（宿主降级通道 general-purpose）
- 范围: 仅 `$WT/skills/task-planner/scripts/check-plan-dispatch.sh`（WT=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126）
- 规范携带 22.4e: 不加派发前拦截 / 不新增 hook / 不改 cli/config.json；既有退出码与语义不破坏；worktree 隔离，禁 git 写操作
- 已读: 目标文件头注释+粒度段（L109-312）+输出段（L668-679）；真计划 `task_plan.md` 头部/S-unit 表头与 `plan-state.json:324` 的 `template_ref`（真值 `skills/task-planner/templates/json/rule-enhancement.template.json`）；`init-session.sh:1051-1052` 的 TEMP VIEW 标记范式；08-tiers-s6.md 检查点范式
- 计划: ①纯 grep 判 JSON 原生（plan-state.json template_ref 含 `.template.json` 或 task_plan.md 含 `TEMP VIEW: task-json-template`）②两分支分流至既有 add_violation ③bash -n + A/B/C 夹具 + 真计划回归 ④删夹具并落 checkpoint

## 2026-11-26T02:35:30+08:00 progress
- 改动落盘（仅目标文件，diff --stat: 30 insertions / 2 deletions）:
  - 新增 `JSON_NATIVE_PLAN` 判定块（legacy Executor 早退之后、mini 判定之前）：`grep -o '"template_ref"[[:space:]]*:[[:space:]]*"[^"]*"'` 读同目录 plan-state.json 再 `grep -q '\.template\.json'`；或 `grep -qm1 -F 'TEMP VIEW: task-json-template'`。无 jq/python、无新 config 键，注释含 What/Why/范围边界。
  - L300-304 两分支分流：`col8` 非空但格式不可解析、`col8` 空 → JSON 原生走 `add_violation`（文案含 `Rule 59.1: JSON 原生计划须实填 Nf/Nl/Nmin`）；legacy 保持原 SKIPPED 文案逐字不变。
  - 例外登记分支（`例外登记` + 超限 → SKIPPED）与三值超限分支（add_violation）一字未改。
- 语法门: `bash -n` → SYNTAX_OK（rc=0）；`git diff --check` 目标文件 → DIFF_CHECK_OK（rc=0）。

## 2026-11-26T02:36:10+08:00 evidence（夹具 /tmp/s7-fixtures-20261126，已删除）
- ① 夹具 A（同目录 plan-state.json 的 template_ref 含 `.template.json`；S1 粒度空 / S2 `2f/3l` 不可解析 / S3 `99f/99l/99min` + 验收列「例外登记在案」）→ rc=1；命中 2 条 `✗ Phase 1: 行 S1/S2 ... JSON 原生计划须实填 Nf/Nl/Nmin`；S3 仍输出 `SKIPPED ... 超限但行内例外登记在案`，无 S3 违规。
- ② 夹具 B（无 plan-state.json、无 TEMP VIEW 标记，同样三行）→ rc=0；S1/S2 保持原 SKIPPED 文案（`粒度三值未填报（Rule 59.1 强制）— 旧格式计划兼容 fail-open` / `粒度三值格式不可解析(2f/3l)`），S3 例外 SKIPPED，无 `✗`。
- ③ 夹具 C（无 plan-state.json，但有 `<!-- TEMP VIEW: task-json-template ... -->` 标记，S1 粒度空）→ rc=1，命中 `✗ ... JSON 原生计划须实填 Nf/Nl/Nmin`，覆盖第二条判定路径。
- ④ 真计划回归: `plans/task-spec-consumption-chain-20261126/task_plan.md`（JSON 原生、粒度实填）改前 rc=0 / 输出 `[plan-dispatch] ✓ 5 个派发型 Phase 均有带执行体的 S-unit 表`；改后同 rc=0、`diff -u` 完全一致（DIFF_EMPTY），无新增违规输出。
- ⑤ 相关 selftest 检索: 无 selftest 引用原粒度 SKIPPED 文案（grep 零命中），未发现需同步的断言。
- ⑥ 夹具与临时输出已于 2026-11-26T02:36:28+08:00 实测删除（FIXTURES_REMOVED）。

## 2026-11-26T02:36:28+08:00 done
- status: success；acceptance ①②③④ 全部通过；confidence: high（三夹具 + 真计划差分 + 语法/diff 检查均有实测证据）。
- findings_written: no — `findings.md` 为 plan-state.json 的 render 派生视图（项目 AGENTS.md §5 禁手工 Edit），本单元证据全部落本检查点，交主进程统一 render 回填。
- blockers: 无。
- 约束核对: 未加派发前拦截 / 未加 hook / 未改 cli 或 config.json / 无 git 写操作（仅只读 `git diff --check|stat`）/ 未触碰其他 worktree；未合并、未提交。
