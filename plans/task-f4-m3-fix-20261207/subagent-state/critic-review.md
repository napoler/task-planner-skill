# Critic Review — task-f4-m3-fix-20261207 (F4 + m-3, 方案 A 保守全修)

VERDICT: APPROVED

## Scope
- Read-only审查（grep/read + 1 次 selftest），未改代码/计划文件。
- 目标：`planctl.py` cmd_update 入口校验接线；`format-contracts.json` 两条 s_unit advisory 契约 retype；`selftest-contract-writer-split.sh` 组4b/4c。

## Findings

1. [PASS] `skills/task-planner/scripts/planctl.py:1001-1017` — `cmd_update` 在 `normalize_entry`（:1001）后、`doc[section][hit[0]] = entry` 赋值（:1023）前调用 `check_entry`（:1014）；`_supplied` 仅取 `payload` 显式键并做 `FIELD_ALIASES` 归一（:1011-1013），与 add 同口径（默认补空串不参与）；拒收时 stderr 输出并 `return 1`（:1015-1017），发生在赋值/commit 前，无半成品落盘。phases complete 闸仍在赋值前（:1019-1022）；research footing gate 在赋值后/commit 前（:1024-1030），失败返回不 commit，属既有模式非本次引入。
2. [PASS] `skills/task-planner/spec/format-contracts.json:196-232` — `s-unit-input-files`（:196-213）`writer:"data"`, `tier:"advisory"`, `pattern:"^[^,\\s]+(?:\\s+[^,\\s]+)*$"`（可编译）, `entry_check` 挂 `s_units.files`，message/good 完整。`s-unit-steps-count`（:214-232）`writer:"data"`, `tier:"advisory"`, `pattern:"^[^\\r\\n]+$"`, `entry_check` 挂 `s_units.actions`。两条均符合“retype data+entry_check、tier 保持 advisory（方案 A）”。
3. [PASS] `skills/task-planner/spec/format-contracts.json:233-250` — `mini-tier-conditions` 仍为 `writer:"render"`, `tier:"advisory"`，无 `entry_check`，未被误动。
4. [PASS] `skills/task-planner/scripts/selftest-contract-writer-split.sh:170-229` — 组4b CW-14/15/16 覆盖 update bad 值拒收+契约id/good、拒收不落盘、合法 update 正向；组4c CW-17/18/19 覆盖 files 逗号分隔 advisory WARN、actions 含换行 advisory WARN、合法值无 WARN 正向。断言与 F4/m-3 目标一致。

## Command Evidence
- `cd /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207 && bash skills/task-planner/scripts/selftest-contract-writer-split.sh` → rc=0，`Total: 19 PASS=19 FAIL=0`（CW-01..CW-19 全 PASS，含 CW-14/15/16/17/18/19）。

## Risks / Notes (non-blocking)
- `cmd_update` 中 research footing gate 位于 in-memory 赋值后、commit 前（:1023-1030）；失败路径不落盘但会短暂污染进程内 doc 对象。与 add 既有结构一致，本次未引入；若后续重构可考虑统一为“校验/门全通过后再赋值”。
