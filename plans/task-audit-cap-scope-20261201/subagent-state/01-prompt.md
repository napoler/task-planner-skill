# S1 任务书 — audit-cap 收窄到审计体清单（executor）

> 派发序号 01；计划目录 /mnt/data/dev/task-planner-skill/plans/task-audit-cap-scope-20261201；需求锚=user-session-log.md #1（用户裁决「先修 hook 再继续」）。

## 任务
把 task-planner 的 PreToolUse hook 里 `[audit-cap]`（AUDIT_CAP_2）从「拦一切非 decision-arbiter 派发」收窄为「只拦审计体清单」，并补判别性 selftest。
背景：原实现对 `subagent_type != decision-arbiter` 一律拦（executor/code-assistant 同拦），与文案「禁第 3 轮审计体」意图不符，导致审计≥2 轮 REJECTED 的计划修复通道全关（executor 被拦、主进程直改又被 delegation-block 拦）。

## 工作范围（P0，越界=投毒）
只在 worktree 内改；禁 commit/checkout/reset/stash/merge/push/deploy；禁改部署位（~/.zcode、~/.agents 等）；禁派子代理。
- WT=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-audit-cap-scope-20261201（分支 wt/task-audit-cap-scope-20261201，基于 master 8138ef9e，初始干净）

允许改的文件（相对 WT）：
- a) `skills/task-planner/scripts/zcode-pretooluse.sh`
- b) `skills/task-planner/scripts/selftest-audit-cap-scope.sh`（新建）
- c) `skills/task-planner/scripts/selftest-registry.tsv`（追加 1 行）
- d) `skills/task-planner/scripts/planctl.py`（仅 AUDIT_CAP_MESSAGE 文案对齐）

## 步骤

1. **改 hook（文件 a）**。先 Read L118-170（audit-cap 段）；只改 L159-165 的拦截条件，其余不动：保留 `_cap_subagent` 解析行；加中文注释（标签 `[2026-12-01 task-audit-cap-scope-20261201]`，What+Why：原行为=一切非 arbiter 派发同拦…；判例=审计≥2 轮 REJECTED 的计划派 executor 被拦、主进程直改又被 delegation-block 拦=修复通道全关）；然后把 `if [ "$_cap_subagent" != "decision-arbiter" ]` 分支替换为：
   ```bash
   _audit_bodies="${TASK_PLANNER_AUDIT_BODIES:-critic|verifier|auditor|reviewer|drift-checker|quality-check|linter}"
   if [ -z "$_cap_subagent" ] || printf '%s' "$_cap_subagent" | grep -qiE -- "$_audit_bodies"; then
     printf '%s\n' "[audit-cap] ⛔ 本计划审计已累计 2 轮 REJECTED（AUDIT_CAP_2）：禁止再派审计体（${_cap_subagent}；换 critic key/换审计体名不构成合法理由）；执行体（executor/code-assistant 等）不受本门限制。唯一出口：派一次 decision-arbiter 终裁，按裁决由主进程收口并在计划登记 [audit-converge] 行 + 遗留风险清单。" >&2
     exit 2
   fi
   ```
   稳定锚必须保留：`[audit-cap] ⛔` / `AUDIT_CAP_2` / `decision-arbiter` / `[audit-converge]` / `exit 2`。

2. **补测试与登记（文件 b/c/d）**。
   - 新建 b) `selftest-audit-cap-scope.sh`：仿 `skills/task-planner/scripts/selftest-dispatch.sh` 的 stdin 喂法（JSON：`session_id` / `cwd` / `tool_name`="Agent" / `tool_input.subagent_type` / `tool_input.prompt`）。夹具=`$T/plans/p1/{task_plan.md,findings.md,progress.md,plan-state.json}`；plan-state.json 的 `audits` 含 2 条 `verdict`="REJECTED"（其它必需字段参照 planctl 的 audits 口径，缺则用最小合法值）。合规 prompt 须含三文件绝对路径 + `status:` / `acceptance:` / `checkpoint:` 标记 + `subagent-state/` 检查点路径（过 check-dispatch）。用例：
     - T01 `critic` → rc=2 且 stderr 含 `[audit-cap]`
     - T02 `Verifier` → rc=2（清单大小写不敏感）
     - T03 `agent-quality-auditor` → rc=2
     - T04 `executor` → rc=0 且输出无 `[audit-cap]`
     - T05 `decision-arbiter` → rc=0 且输出无 `[audit-cap]`
     - T06 缺 `subagent_type` → rc=2 含 `[audit-cap]`（保守，同原行为）
     - T07 对照：audits 仅 1 轮 REJECTED → `critic` rc=0 无 `[audit-cap]`
     - T08 对照：progress.md 含 `[audit-converge]` → `critic` 放行
     - T09 env `TASK_PLANNER_AUDIT_BODIES=foo-body` → `critic` 放行且 `foo-body` rc=2
     - T10a 静态锚：hook 源含 `_audit_bodies` 与 `critic|verifier|auditor|reviewer`
     - T10b registry 含 `selftest-audit-cap-scope.sh` 行

     头部 `set -u`、ok/bad 计数、末行 `echo "Total: N  PASS=…  FAIL=…"`，FAIL=0 时 exit 0 否则 1；夹具全在 `mktemp -d` 下，兼容 TMPDIR。
   - c) 追加 1 行（TAB 分隔，列数与其它行一致）：`selftest-audit-cap-scope.sh` / `audit-cap-scope` / `AUDIT_CAP_2 只拦审计体清单、执行体放行（critic/Verifier/auditor 拦；executor/arbiter 放行；缺 subagent_type 保守拦；正负例判别）` / `scripts/zcode-pretooluse.sh;scripts/selftest-audit-cap-scope.sh`
   - d) planctl.py 的 `AUDIT_CAP_MESSAGE`（约 L350）：把「禁止再派任何第 3 轮审计体」改为「禁止再派审计体（执行体 executor/code-assistant 等不受限）」，其余 token 不动；先 grep selftest 对 `AUDIT_CAP_MESSAGE` / 「禁止再派」的 pin，有则保留被 pin 的 token。

3. **验证并落证据**（全部实跑，原始输出落盘到 `/mnt/data/dev/task-planner-skill/tmp/evidence/task-audit-cap-scope-20261201/`）：
   ```bash
   cd "$WT" && bash -n skills/task-planner/scripts/zcode-pretooluse.sh && bash -n skills/task-planner/scripts/selftest-audit-cap-scope.sh && python3 -m py_compile skills/task-planner/scripts/planctl.py; echo rc=$?
   TMPDIR=/tmp bash skills/task-planner/scripts/selftest-audit-cap-scope.sh > <证据目录>/S1-selftest-audit-cap-scope.log 2>&1; echo rc=$?
   TMPDIR=/tmp bash skills/task-planner/scripts/selftest-dispatch.sh > <证据目录>/S1-selftest-dispatch.log 2>&1; echo rc=$?
   TMPDIR=/tmp bash skills/task-planner/scripts/selftest-registry.sh > <证据目录>/S1-selftest-registry.log 2>&1; echo rc=$?
   git -C "$WT" status --short
   ```
   不要跑 run-selftests 全量（主进程跑）。有 FAIL 就修到 FAIL=0（最多 3 轮），仍不过则如实报告。

4. **写检查点并返回**。检查点（你只写这一个计划文件）：`/mnt/data/dev/task-planner-skill/plans/task-audit-cap-scope-20261201/subagent-state/S1-checkpoint.md`，内容=步骤进度/已改文件/测试 rc/遗留 + 「自审段」（逐条验收→自核结果+证据锚 file:line+遗留缺口）。然后按下面的 8 key 返回。

## 计划文件（只读；进度由主进程回填）
- /mnt/data/dev/task-planner-skill/plans/task-audit-cap-scope-20261201/task_plan.md
- /mnt/data/dev/task-planner-skill/plans/task-audit-cap-scope-20261201/findings.md
- /mnt/data/dev/task-planner-skill/plans/task-audit-cap-scope-20261201/progress.md

## 返回（必须含这 8 个 key，各一行）
- status: done | blocked | partial
- summary: 一句
- files_changed: 绝对路径清单
- evidence: 各命令 rc + Total 行原文（禁转述）
- acceptance: T01–T10b 逐条 PASS/FAIL
- issues: 偏差/风险
- next_step: 建议
- checkpoint: 检查点路径
