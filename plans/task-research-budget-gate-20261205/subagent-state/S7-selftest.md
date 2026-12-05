# S7 检查点 — selftest-research-budget.sh（2026-12-05）

- status: complete
- S-unit: S7(task-research-budget-gate-20261205) / 执行体 general-coder(sonnet-1)
- worktree: /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205（分支 wt/task-research-budget-gate-20261205）
- 改动文件（仅 2 个，均在 worktree）：
  1. `skills/task-planner/scripts/selftest-research-budget.sh`（新建，311 行）— 18 条行为断言（含续单 TC06b）。
  2. `skills/task-planner/scripts/check-research-budget.sh`（在 S4 产物上 +44/-9）— 授权补修 plan 子命令 + 续单 receipt B3 findings 空壳豁免。
- 未触碰计划三文件、门脚本 audit-context-bloat.sh / zcode-pretooluse.sh / attest-plan.sh 及其他并行 S-unit 产物。

## 1. 交付内容

### selftest-research-budget.sh（新建）
- 体例照 `selftest-research-footing.sh:20-29`：`set -uo pipefail`（不设 -e，失败继续）、`ok`/`bad` 助手、`mktemp -d` + trap 清理、唯一 `SID=selftest-$$`。
- hermetic：18 条用例各自独立 WORK 子目录，避免计数串扰；trap 额外清理 `/tmp/task-planner-research-budget-*` 兜底状态残留（实跑后 `ls` = NONE）。
- 输出格式 `RB-NN PASS/FAIL <说明>`，末尾 `PASS=N FAIL=M`；FAIL>0 → exit 1，全过 exit 0。
- 用例映射：RB-01..05 = TH01-05；RB-06..15 = TC01-10；RB-16 = 附加 TH06；RB-17 = attest `--help` 静态断言（不跑完整 attest）；RB-18 = 续单 TC06b（B3 三态）。
- 被测面：`check-research-budget.sh`(pretool/plan/receipt)、`audit-context-bloat.sh`、`zcode-pretooluse.sh`(L0 挂点)、`attest-plan.sh --help`。
- fixture 注意点：S-unit 表头 `| ID | 名称 | 执行体 | 备注 |` + 数据行第 4 列=执行体（否则判 legacy 放行）；TC04 的 findings.md 与 task_plan.md 同目录；白名单 Read 使用 `plans/task-fx/notes.md`（`findings.md` 会被既有 scope 门的派生 MD 写保护提前拦，属无关门，故改用同为 `/plans/` 白名单的非派生文件名）。

### check-research-budget.sh 授权补修（coordinator 2026-12-05 消息授权）
- 根因：`cmd_plan` 原判定只 `grep -F '[research-budget:N/A]'`，空壳 marker 也 rc=0 = 假豁免，违背 Rule 130.3 / analysis-delegation.md §10.3「理由 ≥10 字」。
- 修法：新增 `findings_exemption_valid()`——marker 同行剩余文本或紧邻下一行须含 ≥10 个非空白字符（UTF-8 locale 下 `${#s}` 按字符计，避免中文理由按字节误判）；空壳输出 `[research-budget] ✗ B1 findings 豁免缺理由(≥10字)` 并置 bad→rc=1（warn 档仍按既有语义放行）。
- 同时调整无表 legacy 分支：findings 空壳违规不再被 `rows` 为空提前 return 0 掩盖。
- TC04 断言恢复严格口径：有 marker+理由→rc0；空壳 marker→rc1 + 缺理由判据。

### 续单（2026-12-05 coordinator 授权）：receipt B3 同口径补修
- 根因：B3 原分支 `grep -qF marker → continue`，空壳 marker 即可免除超预算 FAIL，与已修的 plan B1 形成双口径。
- 修法：`cmd_receipt` 复用 `findings_exemption_valid()`，若 marker 存在但无 ≥10 字理由，输出 `[research-budget] ✗ B3 豁免缺理由(≥10字)` 并计入 bad→rc=1；`.exempt` 文件存在仍按原语义优先放行。
- 新增 RB-18 / TC06b 三态断言：超预算 scan=5 + 空壳 marker → rc1 + B3 缺理由；同态补 `.exempt` → rc0；删 exempt 且 findings 补理由 → rc0 + `receipt OK`。

## 2. 自测证据（完整输出，原样粘贴）

命令：
```
cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205
bash -n skills/task-planner/scripts/selftest-research-budget.sh skills/task-planner/scripts/check-research-budget.sh
# SYNTAX_RC=0
bash skills/task-planner/scripts/selftest-research-budget.sh
```
输出（续单后全量重跑，`SELFTEST_RC=0`）：
```
RB-01 PASS hook 全链阻断: scan 第4次 rc=2 + 超预算判据
RB-02 PASS 白名单 Read×12 rc=0（不误伤计划罗盘）
RB-03 PASS 子代理 sid Grep×6 rc=0（跳过计数）
RB-04 PASS 豁免标志第4次 rc=0 + exempted + 计数照记(scan=4)
RB-05 PASS read 阈值: 前10次 rc=0，第11次 rc=2
RB-06 PASS plan 违规: 调研类主进程 → rc=1 + ✗ B1
RB-07 PASS plan 子代理执行体 → rc=0
RB-08 PASS plan 预算声明行 → rc=0
RB-09 PASS plan findings 有理由→rc0；空壳 marker→rc1+缺理由判据
RB-10 PASS 无调研词行不误伤 → rc=0
RB-11 PASS receipt B2: 假 result_ref→rc1 FAIL B2；真实回执+检查点→rc0
RB-12 PASS audit: scan=3+read=1+agent=1→WARN；全白名单→OK（均 rc0）
RB-13 PASS audit sid 不存在 → SKIPPED rc=0
RB-14 PASS 判例回放三层命中: hook rc2 + audit WARN + plan B1 rc1
RB-15 PASS 边界: scan=3→rc0/4→rc2；off 档→rc0；audit scan=3→WARN
RB-16 PASS Bash 不触发调研门 → rc=0 且无 research-budget 输出
RB-17 PASS attest --help 含 --skip-research-budget（披露型逃生口在位）
RB-18 PASS receipt B3: 空壳 marker→rc1+缺理由；exempt→rc0；补理由→rc0
PASS=18 FAIL=0
```
- 语法检查：`bash -n` 两脚本 → rc=0。
- 残留检查：`ls /tmp/task-planner-research-budget-*` → NONE。
- 自测首跑曾 14 PASS/3 FAIL（RB-09/11/14）：根因为 selftest 助手 `run_plan`/`run_receipt`/`run_audit` 末句 `RC=$?` 赋值自身 rc=0，吞掉门 rc=1；已加显式 `return "$RC"` 修复；初版复跑 17/17 PASS，续单后全量 18/18 PASS。

## 3. findings_written
- 未写 `plans/.../findings.md`（planctl 派生视图，禁手工 Edit）；本检查点即 S7 回执载体，请主进程按 Rule 8.6 登记。

## 4. 遗留风险（不在本 S-unit 范围）
1. plan/B3 的理由判据只查 `findings.md` 中 marker 同行或紧邻下一行；`.exempt` 文件的理由长度仍按续单授权「在地即放行」，无机器面字数校验。
2. 本 selftest 只做 `attest-plan.sh --help` 静态断言，不跑完整 attest 门链（按派发约束）。
3. 白名单 Read 用例用 `notes.md` 而非 `findings.md`：既有 scope 门对派生 MD 的写保护会先于调研门拦截；判据仍覆盖 `/plans/` 白名单分支。
