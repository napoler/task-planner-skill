# CR-fix — task-research-budget-gate-20261205 审查缺陷修复检查点

- 修复时间：2026-12-05
- 依据：`subagent-state/CR-review.md`（REJECTED：2 BLOCKER / 3 MAJOR / 2 MINOR / 3 INFO）
- 修复范围：**仅 2 BLOCKER + 3 MAJOR**（MINOR/INFO 按派发单「不强制」处理，见遗留风险）
- 修复树：`<repo>/tmp/worktrees/task-research-budget-gate-20261205-crfix`（分支 `wt/task-research-budget-gate-20261205-crfix`，基线 c9d2495d）
- 计划三文件（`task_plan.md` / `findings.md` / `verification.md` / `progress.md`）**未改**；本检查点为唯一 plans/ 写入
- verdict: **FIXED**

---

## BLOCKER-1｜Read 派生 MD 被 check-scope 写保护误拦 → 已修

- 现象/根因（CR :11-26）：matcher 纳入 Read 后，research 门放行但继续走 `zcode-pretooluse.sh:192` 的 check-scope；后者节②派生 MD 保护段不区分 TOOL，`Read plans/<task>/findings.md` 全链 rc=2。
- 修法：`skills/task-planner/scripts/zcode-pretooluse.sh:67-80`，只读调研工具（Read/Grep/Glob/WebSearch/WebFetch）在 research 门完成计数与 rc=2 阻断后**显式 exit 0**，不再进入 write-only 的 check-scope / worktree / delegation 链。Write/Edit/Bash/Agent 原链完全不变。
- 注释锚：`zcode-pretooluse.sh:72` `[cr-fix 2026-12-05 BLOCKER-1]`（现象+根因+修法三行）。
- 修复前探针（基线，rc=2）：
  ```
  printf '{"tool_name":"Read",...,"tool_input":{"file_path":"<W>/plans/task-fx/findings.md"}}' | (cd $W && bash zcode-pretooluse.sh)
  [scope] BLOCKED 派生 MD 禁止直接写入（只能经 planctl render）: .../findings.md
  rc=2
  ```
- 修复后证据（rc=0）：同一命令 → 无输出，`rc=0`；Write 同路径仍 `[scope] BLOCKED ...` + `rc=2`（写保护未放开）。
- 回归：`selftest-research-budget.sh` RB-19 `PASS hook 全链 Read plans/<task>/findings.md → rc=0（无 scope 误拦）`。

## BLOCKER-2｜空 `.exempt` 单独豁免三道门 → 已修（AND 双锚）

- 现象/根因（CR :30-45）：pretool/plan/receipt 三处只做 `.exempt` 存在性判定（OR 语义），空文件即可绕过 Rule 130.3「理由 ≥10 字 + findings 登记双锚，缺一不豁免」。
- 修法：`skills/task-planner/scripts/check-research-budget.sh`
  - `:250-274` 新增统一 `exempt_reason_valid()`（去空白 ≥10 字）+ `exemption_valid()`（exempt 理由 **AND** findings 行级登记）+ `plan_dir_from_side()`（/tmp 兜底无计划→fail-closed）。
  - `:182` pretool 三锚判定改走 `exemption_valid()`；`:286` plan 合并两个 OR 通道为 AND；`:424` receipt B3 按 sid 走双锚 AND，缺锚输出 `B3 .exempt 豁免缺理由(≥10字)`。
- 注释锚：`:19`、`:182`、`:250`、`:286`、`:376`、`:424` 均含 `[cr-fix ... BLOCKER-2]`。
- 修复前探针：空 `.exempt`（0 字节）+ 无 findings 登记 + 调研类主进程 S-unit → `plan` `rc=0`（应 FAIL）。
- 修复后证据：同构造 →
  ```
  [research-budget] ✗ B1 S1: 主进程执行调研类 S-unit「盘点既有实现」（Rule 130 应派低档子代理）
  rc=1
  ```
- 回归：RB-04/RB-09/RB-18 存量用例补双锚 fixture 后 PASS；RB-20 `PASS 空 .exempt 三道门均不豁免: pretool rc2 / plan rc1 / receipt rc1`。

## MAJOR-3｜空壳 marker + 普通正文被当作理由 → 已修（行级锚定）

- 现象/根因（CR :48-59）：`findings_exemption_valid()` 的 `pending` 分支只数紧邻下一行非空白字符数，不校验该行是否为登记行。
- 修法：`check-research-budget.sh:226-247` 删除 `pending` 分支；仅「行首（允许 `-`/`*` 列表符与 `**` 包裹）+ marker + 同行理由去空白 ≥10 字符」计为有效登记行，正文偶含 marker 串不计。
- 注释锚：`:227` `[cr-fix 2026-12-05 MAJOR-3]`（现象+根因+修法）。
- 修复前探针：`[research-budget:N/A]\n这是下一行的正常正文内容描述超过十个字` → `plan rc=0`。
- 修复后证据：同构造 →
  ```
  [research-budget] ✗ B1 findings 豁免缺理由(≥10字): .../findings.md
  rc=1
  ```
- 回归：RB-21 `PASS marker 行级锚定: 空壳+正文/正文偶含 marker → plan rc1`。

## MAJOR-4｜receipt 未实现 off/warn 档 → 已修

- 现象/根因（CR :62-72）：`cmd_receipt()` 从未调用 `get_mode`，off/warn 档 B3 仍 rc=1，与头部「off 全程放行」及 pretool/plan 口径冲突。
- 修法：`check-research-budget.sh:356-365` 入口 off 短路打印 SKIP 并 rc0；`:437-445` 末尾 warn 将 FAIL 降级为 WARN 且 rc0；enforce 维持 rc1。
- 注释锚：`:19`、`:356`、`:437` `[cr-fix ... MAJOR-4]`。
- 修复前探针：`ENFORCE=off receipt <scan=5目录>` → `[research-budget] ✗ B3 超预算未豁免` `rc=1`。
- 修复后证据：
  ```
  ENFORCE=off  → [research-budget] SKIP: off 档全程放行（B2/B3 不判定）        rc=0
  ENFORCE=warn → [research-budget] ✗ B3 超预算未豁免 ... + WARN: warn 档 B2/B3 FAIL 降级告警 rc=0
  ENFORCE=enforce → rc=1（原样）
  ```
- 回归：RB-22 `PASS receipt 档位: off=SKIP rc0 / warn=告警 rc0 / enforce=rc1`。

## MAJOR-5｜attest 缓存键缺档位分量 → 已修

- 现象/根因（CR :76-87）：缓存键第 13 分量只含 `--skip-research-budget` flag，未含 `TASK_PLANNER_RESEARCH_BUDGET_ENFORCE`；off 锁定缓存可在 enforce 档复用跳过 B1。
- 修法：`skills/task-planner/scripts/attest-plan.sh:246` 第 13 分量改为 `${skip_research_budget:-}|${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-}`，与其它 ENFORCE 变量进门键范式逐字对齐。
- 注释锚：`:246` `[cr-fix 2026-12-05 MAJOR-5]`（现象+根因+修法）。
- 修复前探针：`grep -n '_attest_cksum=' attest-plan.sh | grep -c RESEARCH_BUDGET_ENFORCE` → `0`。
- 修复后证据：同一 grep 计数 → `1`；RB-23 `PASS attest 缓存键含 TASK_PLANNER_RESEARCH_BUDGET_ENFORCE 分量`。
- 说明：按派发单允许方式采用 cksum 串 grep；未跑完整 off-lock→enforce-relock（会写计划 attestation，selftest 刻意不触碰计划锁）。

---

## 自测汇总（全部在修复树内执行）

| 命令 | 关键输出 | rc |
|---|---|---|
| `bash -n <4 个改动脚本>` | `SYNTAX_OK` | 0 |
| `bash skills/task-planner/scripts/selftest-research-budget.sh` | `PASS=23 FAIL=0`（RB-01..23 全 PASS） | 0 |
| `bash .../selftest-context-pressure.sh` | `Total: 9 PASS=9 FAIL=0` | 0 |
| `bash .../selftest-plan-dispatch.sh` | `Total: 12 PASS=12 FAIL=0` | 0 |
| `bash .../selftest-dispatch.sh` | `Total: 31 PASS=31 FAIL=0` | 0 |
| `bash .../selftest-spec-baseline.sh` | `Total: 36 PASS=36 FAIL=0` | 0 |
| `bash .../selftest-research-budget.sh`（五门回归复跑） | `PASS=23 FAIL=0` | 0 |

补充（非验收项）：额外尝试 `run-selftests.sh --fresh` 全量，运行 >10 分钟后在 42 个脚本处主动停止；期间 4 个失败脚本（`selftest-agent-coverage` / `selftest-anti-deferral` / `selftest-availability-claims` / `selftest-conclusion-discipline`）经单独复跑确认为与本次 4 文件无关的既有基线问题（分别断言 SKILL.md 表行数/级联锚、纠正注入登记），本修复未触碰这些载体，不作为本次验收依据。

## 变更文件清单（相对修复树根）

- `skills/task-planner/scripts/zcode-pretooluse.sh` +9 / -1
- `skills/task-planner/scripts/check-research-budget.sh` +90 / -26
- `skills/task-planner/scripts/attest-plan.sh` +4 / -1
- `skills/task-planner/scripts/selftest-research-budget.sh` +85 / -6
- 合计 +188 / -34（4 文件）；无新增依赖、无新 config 键、无计划三文件改动。

## 遗留风险（不超过 3 条）

1. 双锚收紧后，仅完成 findings `[research-budget:N/A]` 登记但缺 `.exempt` 理由文件的存量计划会被 B1/receipt 判 FAIL——这是 Rule 130.3 的正确语义，但主进程后续 attest 前需补齐双锚（不得用 `--skip-research-budget` 掩盖）。
2. MAJOR-5 回归为缓存键静态断言（派发单允许的 cksum grep）；「off 锁定→enforce 复锁应 FAIL」端到端未实测，因该操作会写计划 attestation，selftest 刻意隔离。
3. CR 报告 MINOR-6（审计 WARN 阈值 `>=` 与事中门 `>` 口径差异）、MINOR-7（子代理 sid 判定缺真实 hook 载荷）、INFO-9（硬编码 artifacts 路径）、INFO-11（无关运行态计数文件混入历史提交）按派发单「不强制」未修；INFO-11 文件属历史 merge，不在本次修复树改动范围。
