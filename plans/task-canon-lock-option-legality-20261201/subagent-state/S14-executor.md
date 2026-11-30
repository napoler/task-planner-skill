# S14 Executor 摘要

## 改动文件
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-canon-lock-option-legality-20261201-r2/skills/task-planner/scripts/planctl.py` (+187/-14, 约；实测 git diff 见下)
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-canon-lock-option-legality-20261201-r2/skills/task-planner/scripts/selftest-locked-decisions.sh` (+209/-14, 约)
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-canon-lock-option-legality-20261201-r2/skills/task-planner/references/critical-rules-part05.md` (+2/-2, 约)

`git -C <r2> diff --stat` 显示 worktree 共 15 文件有变更；其中本轮仅编辑上述 3 个目标文件，其余为该 r2 worktree 既有改动（AGENTS.md、SKILL.md、critical-rules-part03.md、critical-rules.md、plan-workflow-part04.md、attest-plan.sh、check-complete.sh、plan-constants.sh、selftest-enumerate-first.sh、selftest-registry.tsv、selftest-rule-121-karpathy.sh、subagent_dispatch.md、user-session-log.md），本轮未触碰。

## 命令与结果
| 命令 | rc | 关键输出 |
|---|---:|---|
| `python3 -m py_compile <r2>/skills/task-planner/scripts/planctl.py` | 0 | `PY_COMPILE_OK` |
| `bash -n <r2>/skills/task-planner/scripts/selftest-locked-decisions.sh` | 0 | `BASH_N_OK` / `BASH_N_OK2` |
| `bash <r2>/skills/task-planner/scripts/selftest-locked-decisions.sh` | 0 | `Total: 38  PASS=38  FAIL=0` |
| `run-selftests.sh --only locked-decisions` | 0 | `selftest-locked-decisions (rc=0 PASS=38 FAIL=0) Total: 1 PASS=1 FAIL=0` |
| `run-selftests.sh --only session-log` | 0 | `selftest-session-log (rc=0 PASS=31 FAIL=0) Total: 1 PASS=1 FAIL=0` |
| `run-selftests.sh --only rule-121-karpathy` | 0 | `selftest-rule-121-karpathy (rc=0 PASS=17 FAIL=0) Total: 1 PASS=1 FAIL=0` |
| `run-selftests.sh --only self-resolution` | 0 | `selftest-self-resolution (rc=0 PASS=13 FAIL=0) Total: 1 PASS=1 FAIL=0` |
| `timeout 240 run-selftests.sh --fresh` (r2 worktree) | 未完成 | 120s 工具超时后仍在后台运行（ps 可见 pid 1387159），stdout log 为空；本轮未拿到 130/130 总结行 |

## N1-N7/P1-P3 闭合情况
- **N1**: `locked-add` 登记时 `_locked_item_provenance(..., allow_free=True)` 校验 item 出自 anchor 来源正文；uslog:#N 要求 item 在条目正文逐字出现（空白归一）。非 free 严格校验，free 仅要求非空。**闭合**（T20 覆盖伪造登记拒绝）。
- **N2**: `locked-override --new-item` 同样走 `_locked_item_provenance(..., allow_free=False)`，以新项 anchor 来源正文核验 item；N4 约束 file/decision 同样适用。**闭合**（代码路径覆盖；T08a 夹具已调整为满足来源正文）。
- **N3**: `locked-check` 对每条 state=="locked" 项复验 `_locked_item_provenance`（通过 `_check_anchor`）；直改 plan-state.json 注入伪造 item 后 seal→check FAIL。**闭合**（T21）。
- **N4**: `file:<path>#<needle>` 与 `decision:<ID>` 登记与 check 都要求 item 出现在来源正文；file 无 needle 拒绝；free 登记只要求 item 非空；“全部项都是 free”只在 locked-check 对 state=="locked" 判 FAIL，overridden 不参与掩护。**闭合**（T17/T22）。
- **N5**: 同 N4，全部 locked 均 free → FAIL，overridden 不掩护。**闭合**（T22）。
- **N6**: `cmd_add` 中 `section=="phases" and status=="complete"` 拒绝，提示走 phase-done。**闭合**（T23）。
- **N7**: `locked-ledger.log` 改哈希链 `[locked-seal] sha=<sha> prev=<prev_h> h=<sha256(prev_h|sha|ts)>`；封存行 `version` 内嵌 `locked-v1:chain=<h>`；`locked-check` 校验链连续、末行 sha==seal、链头==seal.version chain；链断裂/删中间行/改末行/重算h未改封存行/整日志降级legacy/seal降级但日志为链 均 FAIL；legacy（无 chain 旧封存+无 h 日志）按旧末行 sha 比对兼容。**闭合**（T24a-f）。
- **P1**: 原 28 条断言意图保留并通过（T01-T19/T08a-c/T09/T10/T11/T13-T18 全绿）；T02 夹具按 D12 改为 `## #1` 承载 “大本营+分队营地”，LK1 anchor 改 `uslog:#1`；T04 仍覆盖条目缺失。**闭合**（selftest 38/38 PASS）。
- **P2**: `critical-rules-part05.md` 122.8 改为实测口径“单点改写必失配；台账、封存行、日志链全量协同重写仍可通过，属诚实边界内残留，靠 git 历史与 attest 复核兜底”；断言数改为 38。**闭合**。
- **P3**: 补负例并入同一 selftest：伪造 item+首封存拒绝(T20)、直改JSON注入+seal→check FAIL(T21)、overridden 非 free 掩护全 free→FAIL(T22)、add phase complete 拒绝(T23)、日志链篡改改末行/删中间/重算h未改封存行/降级legacy/seal降级legacy但日志为链→FAIL(T24b-f)。selftest 总计 38 PASS。**闭合**（≥32/32）。

## 遗留风险
1. **全量 `run-selftests.sh --fresh` 未完成**：在 r2 worktree 启动后 120s+ 仍在运行，stdout log 为空，未取得 130/130 总结证据。已跑的 targeted 四项全部 PASS。
2. **r2 worktree 预存 12 个非目标文件改动**：本轮未修改，但 `git diff --stat` 会包含它们；合并/审计时需区分。
3. **N2 语义实现取“item 出自 anchor 来源正文”**：对 override `--new-item`，当前校验 item 在 new_item.anchor 指向的来源正文中逐字出现（且 allow_free=False）。规格文字“N2 ... 以 --user-ref 指向的条目为准”若意指必须同时出现在 user-ref 条目正文，则需追加交叉校验；当前实现满足“item 真出自来源”的核心 C-1 防线，并由 T20/T21/T08a 覆盖。
4. **datetime.utcnow() deprecation warning**：T22 辅助注入使用了 `datetime.utcnow()`，仅测试夹具警告，不影响断言结果。

## 未跟踪文件
本轮未创建未跟踪源码文件；本摘要写入 `plans/task-canon-lock-option-legality-20261201/subagent-state/S14-executor.md`（主仓 plans 目录，非 r2 worktree 目标代码）。

## N2 收紧（追加）
- `planctl.py` `cmd_locked_override --new-item` 分支：在现有 anchor provenance 校验后，追加 `if not _item_in_text(str(new_item.get("item","")), entry_text): raise PlanctlError(...N2...)`；file/decision/free 既有规则不变。
- `selftest-locked-decisions.sh`：新增 T25（负例：user-ref=#3“营地设定改成各队独立营”，new_item item=“大本营+分队营地” anchor=uslog:#1 → 拒绝，rc!=0 含 N2）与 T26（正例：new_item item=“各队独立营” anchor=uslog:#3 → 通过，rc=0 含 overridden LK1）。
- 同步修 PD7 夹具：#2 改为“这条不要了，改成 CAMP”，quote 同步，使 N2 收紧后 override 仍合法，T24c “删首行”断言恢复有效。
- 验证：`python3 -m py_compile .../planctl.py` rc=0；`bash .../selftest-locked-decisions.sh` rc=0 `Total: 40  PASS=40  FAIL=0`；T24c PASS；T25 PASS；T26 PASS。
