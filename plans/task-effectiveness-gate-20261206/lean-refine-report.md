# Lean Refine Report — task-effectiveness-gate-20261206（Rule 124，审读登记模式）

- 日期：2026-12-06
- 模式：**审读 + 登记（只读代码 / 只写本报告）**。按派发约束「禁改代码、可删项只登记建议、主进程裁决」，本轮**未执行任何删除或合并**。故 E1/E2 的「改动前后 diff」不适用（after = before = 现状快照）；SOP 的等价证据按「无改动降级」提供可复现基线命令，并标 `UNVERIFIED`（无实际精简动作可验）。
- 审读对象（4 产物，均在 worktree `wt/task-effectiveness-gate-20261206`；审读中途该 worktree 被主进程合并回 master `784cb51a` 并清理，已逐项核对 master 同名文件内容一致，详见 §6）：
  1. `skills/task-planner/scripts/check-effectiveness.sh`（门本体，实测 448 行）
  2. `skills/task-planner/scripts/check-complete.sh` 的 EFFECTIVENESS GATE 接线段（`:197-222`，仅审新段）
  3. `skills/task-planner/scripts/selftest-effectiveness.sh`（141 行）
  4. `examples/effectiveness/review.md`（91 行）

## 核心结论（先行）

四产物**无功能面冗余**：CLI/env/文件契约/断言强度/错误曝光路径均有消费点，无 SAFE-DELETE 项。发现 **2 处文档双源漂移 + 1 处路径失效**，均只登记、不执行：
- **D5-1（高置信，最有价值）**：`--only` rc 的「已知边界/缺陷」在 selftest 头注与 review.md §5 仍称「rc 仍汇总另一子检查 FAIL」，但门本体 `:419-430` 的 S6 修已改为「rc 只由所指定子检查决定」，实测 17/17 PASS 证明修复生效 → 注释过期。
- **D5-2（高置信文本不一致）**：SKIP tier 集合，条款 `{mini, l0-lite}` ≠ 门 `^(mini|l0|l0-lite)$`（多 `l0`）；仓库 tier 定义中无独立 `l0`。
- **E3-1（路径失效）**：review.md 硬编码的 `$WT` worktree 绝对路径在合并清理后不可达（环境变化，非产物缺陷）。

## 1. 摘要（规模基线，before=after，未改动）

| 指标 | before | after | 变化 |
|---|---|---|---|
| 审读文件数 | 4 | 4 | 0（未改） |
| check-effectiveness.sh 行数 | 448 | 448 | 0 |
| check-complete 新段行数 | 26（`:197-222`；git numstat 27 增 / 0 删） | 同 | 0 |
| selftest-effectiveness.sh 行数 | 141 | 141 | 0 |
| review.md 行数 | 91 | 91 | 0 |
| 重复实现副本（D1） | 0 可安全合并 | 0 | 0 |
| 零引用符号（D2） | 0 | 0 | 0 |
| 文档漂移声明（D5） | 2 | 2（登记未改） | 0 |
| 行为输出差异 | — | — | 无（未改动，等价性不适用） |

## 2. E1 — 行为/输出（每产物可否更简单的行为等价形态）

判定口径：只答「是否存在行为等价的更简形态」；凡命中功能面（公开输出格式、rc、断言强度、错误曝光）→ `DEFER` 不删。

| 产物 | 候选形态 | 判定 | 依据（锚） |
|---|---|---|---|
| check-effectiveness.sh | 压缩 `:1-36` 的 36 行 What/Why/判据/Usage 头注 | **KEEP** | 解释「为什么」的注释，lean-refine 铁律 4 默认保留；Rule 45 完整注释要求 |
| check-effectiveness.sh | 合并 `emit/flush/BUF`（`:118-133`）到直接 printf | **DEFER（功能面）** | `--only` 输出选择性契约（Rule 133.4），`:126` 注释记录实测 bug「printf 单格式配多参数丢前缀」；简化会破坏输出形态 |
| check-effectiveness.sh | 合并 `fail_E1/fail_E2/global_fail`（`:134-145`）+ `_only_fail` 汇总（`:419-430`） | **DEFER（功能面）** | warn/off 档 + `--only` rc 契约；S6 修正是为对齐 Usage，删则回归 |
| check-effectiveness.sh | 合并 `NA_CLAIM/EXEMPT_CLAIM` 外层扫描（`:256-281`）与 `exemption_valid`（`:244-254`）内层校验 | **DEFER（语义不同）** | 外层判「是否主张豁免」、内层判「双锚是否有效」，属 D1 反例的不同失败语义；合并易引入冒领误判 |
| check-effectiveness.sh | 删 `strong_command`/`weak_classes`（`:353-388`）六类正则，改单一弱判据 | **DEFER（功能面）** | 六类逐行点名是 Rule 133.3 判据与 E2 PASS/FAIL 的来源；删断言强度=改验收 |
| check-effectiveness.sh | 删 `resolve_pathline`（`:296-312`）内联实现 | **KEEP** | bash 门不可跨语言调 python 版；复用的是判据而非代码，无更简等价形态 |
| check-effectiveness.sh | 删 `waiver_record`（`:147-155`） | **KEEP** | SKIP/豁免审计留痕面（Rule 133.4「留痕」），缺失不阻断是设计而非死代码 |
| check-complete 接线段 | 与上方 RESEARCH-BUDGET RECEIPT GATE（`:160-179`）同构，抽公共 helper | **KEEP（跨边界重复）** | 两门不同前缀/rc/触发条件，属 D1 反例「不同失败语义」；抽公共层引入耦合且改既有门段 |
| selftest-effectiveness.sh | 合并 `run`/`run_absent`（`:21-48`） | **DEFER（断言诊断面）** | 两者失败诊断输出不同（present vs present+absent），合并改测试可读性与诊断 |
| selftest-effectiveness.sh | 精简 `mkfix` 的 11 个 fixture kind（`:60-97`） | **KEEP** | 每 kind 对应一条判别面（判例/合规/豁免三态/mini/legacy/档位/--only），删即降断言覆盖 |
| selftest-effectiveness.sh | 删 T12-T15 `--only` 四断言 | **KEEP** | 实测 17/17 PASS；断言按修复后可实现语义成立，删则丢失选择性守护 |
| review.md | 合并 §2 输出形态（`:22-31`）与 §4 原始输出块（`:47-77`） | **KEEP** | §2 是样例形态（Rule 113 实物）、§4 是 C1–C7 实测留痕，读者目的不同 |
| review.md | 删/改 §5「已知边界」的 `--only` 段（`:83`） | **建议（DEFER，主进程裁决）** | 文档漂移 D5-1，见 §4 |
| review.md | 删 §5 其余 4 条边界（`:81,82,84,85`） | **KEEP** | 均为防误判的审查须知（截断、`--only`、registry 存量漂移、部署位未实测） |

结论：13 项候选中 **0 项可行为等价精简并安全执行**；仅 1 项文档改写建议（D5-1）+ 1 处路径失效（E3-1）登记待裁决。

## 3. E2 — 接口面（CLI / env / 文件契约有无冗余面）

| 面 | 清单（锚） | 消费点 | 判定 |
|---|---|---|---|
| CLI 位置参数 | `<plan-dir|plan-state.json>`（`:29,49,98-116`） | 门入口，Rule 133.4 契约 | 无冗余 |
| CLI 选项 | `--only E1|E2`、`--warn|--enforce`、`-h|--help`（`:79-88`） | `--only`→缓冲/汇总；`--warn|--enforce`→MODE 覆盖 env（`:96`）；T9-T15 实测 | 无冗余（CLI 覆盖 env 是 Rule 133.4 明定契约，非重复通道） |
| env | `TASK_PLANNER_EFFECTIVENESS_ENFORCE`（`:90`）、`_TERMS`（`:193`）、`TASK_PLANNER_ROOT`（`:304`） | 档位/扩展词表/锚解析路径，均有读取点 | 无冗余；零新 config.json 键（Rule 133.4 明定） |
| plan-state 契约 | `goals[].verify`/`requirements[].text`/`vcs[].criterion,command,evidence`/`scope_limits[category=生效声明词表].allow`/`created_at`/`plan_tier`（`:170-193`） | 五列扫描 + 词表 + SKIP 判定 | 无冗余 |
| 证据/豁免文件契约 | `findings.md`/`progress.md` 的 `[effectiveness:replay]`、`[effectiveness:N/A]`；`.research-budget-side/*.exempt`（`:226-281,318-333`） | E1 锚解析 + 豁免双锚 | 无冗余 |
| 外部门依赖 | `scripts/lib/waiver-log.sh`（`:148`）、`check-complete.sh → check-effectiveness.sh`（`:214`） | 均存在（实测 `ls`/`grep`） | 无冗余 |
| 调度/注册 | `config/gate-schedule.tsv:12`、`selftest-registry.tsv:159` | 各 1 行，无重复行 | 无冗余 |

结论：**E2 接口面 diff = 0，无冗余面可精简**。

## 4. E3 — 引用完整性（逐条 path:line 可达性扫描）

全部命令实测（在 master 合并后执行；合并前 worktree 同内容已读）。`OK` = 锚可达。

| # | 引用（源 → 目标） | 实测 | 判定 |
|---|---|---|---|
| 1 | 门头 `:11` → `critical-rules-part05.md` Rule 133.1-133.4 | `:265-268` 命中 133.1/133.2/133.3/133.4 | OK |
| 2 | 门头/条款 → `design/design-comparison.md` §0 样例 C / §4 | `:33` 样例 C、`:124` §4 | OK |
| 3 | 门 `:44,296` → `check-research-footing.sh:206-210`（path:line 锚） | `:205-210` PATHLINE_RE 定义 | OK |
| 4 | 门 `:296` → `check-research-footing.sh:300-339`（resolve_pathline 判据） | `:300` def resolve_pathline | OK |
| 5 | 门 `:224` → `check-research-budget.sh:226-266`（行级锚定判据） | `:227-266` 行级 marker + ≥10 字校验 | OK |
| 6 | 门 `:148` → `scripts/lib/waiver-log.sh` | 文件存在（9631 B） | OK |
| 7 | Rule 133.4 → `config/gate-schedule.tsv` | `:12` `check-effectiveness.sh--E1E2` 行 | OK（但见 D5-2 tier 文本） |
| 8 | Rule 133.4 → `selftest-effectiveness.sh` | 文件存在；registry `:159` 注册 | OK |
| 9 | check-complete `:197` 新段 → `:224` `cc-final-gates.sh` 汇合点 | 段位于既有门段后、汇合点前；git numstat `27 0`（零删既有段） | OK |
| 10 | selftest `:17-18` GATE/WIRE → 两脚本 | 实测 `bash selftest-effectiveness.sh` → 17 PASS=17 FAIL=0 rc=0 | OK |
| 11 | selftest `:136-137` T16/T17 → 接线静态锚 | `grep 'EFFECTIVENESS GATE'`→`:197`；`"$SCRIPT_DIR/check-effectiveness.sh"`→`:214` | OK |
| 12 | review.md `:17` → `verification.md:17-22`（判例 VC 全 pass） | VC-1~VC-6 在 `:17-22`，VC-2 计数/VC-4 纸面/VC-5 不破坏 exit 0 | OK |
| 13 | review.md `:18` → `gate-waivers.jsonl:1-30`（30× FAILOPEN） | 文件 30 行，`authorized:false`、22:33→22:51 | OK |
| 14 | review.md `:19` → `chain_integrity_check.py:547/:628` | `:547` 定义、`:628` 调用点均命中 | OK |
| 15 | review.md `:41` C5 → `findings.md:9` 散文引用 | `:9` 命中 `[effectiveness:N/A]`（非行首，不构成豁免） | OK |
| 16 | review.md `:43` C7 → `--only effectiveness` 可发现 | registry `:159` 一行；5-coder-wiring 回执记录 run-selftests 全绿 | OK |
| 17 | selftest fixture `[effectiveness:replay] consumer.sh:2` | fixture 内 consumer.sh 存在且含 `scan_basic_logic`，`:2` 在界 | OK |

**E3 发现的问题（非悬空引用，而是文本/路径失效）：**

- **D5-1（高置信）`--only` rc 已知边界过期**：
  - 证据 A：`check-effectiveness.sh:419-430`（S6 修）明确「`--only` E1|E2 时 rc 只由所指定子检查决定」，`:425-426` `_only_fail="$fail_E1"/"$fail_E2"`。
  - 证据 B：实测 T12–T15 全 PASS（17/17），T14 `--only E1` 命中 E1 FAIL 且 rc=1、T15 `--only E2` 命中 E2 FAIL 且 rc=1，符合 Usage「另一子检查 FAIL 不影响 rc」。
  - 证据 C：`selftest-effectiveness.sh:8-10`、`:127-129` 与 `review.md:83` 仍称「门 Usage 写…但实跑 rc 仍汇总另一子检查 FAIL…S4 门与文档不一致已在 S5 回执登记」。
  - 推导链：S4 时门确实有该缺陷（见 3-coder-gate.md risks、5-coder-wiring.md F1）→ S6 已修（master `119728a7`）→ selftest/review 头注未同步 → 文档陈述与现码矛盾。**建议**：将 selftest `:8-10`、`:127-129` 与 review.md `:83` 更新为「S6 已修：`--only` rc 只由所指定子检查决定，T12–T15 守护该契约」。**本轮不执行**（改代码文件需授权）。
  - 反例/不确定性：门 Usage 文本（`:50`）现与实现一致，无需改；仅守护/审查侧注释过期。

- **D5-2（高置信文本不一致）SKIP tier 集合**：
  - 条款 `critical-rules-part05.md:268`：`plan_tier ∈ {mini, l0-lite}`；门 `:26` 注释与 `:284` 代码：`^(mini|l0|l0-lite)$`（多 `l0`）。
  - 仓库 tier 字面量统计（templates/json + planctl.py）：`standard/full/mini/l0-lite/trivial`，**无独立 `l0`**。
  - 推导：门多出的 `l0` 在仓库定义中无对应值 → 死分支（无行为差异，非功能面缺陷）；但条款↔门文本不一致，属 D4 双源漂移。**建议**：统一为 `{mini, l0, l0-lite}`（条款补 `l0`，兼顾潜在外部值）或门去掉 `l0`（若确认无外部消费）；由主进程裁决。**中置信**部分：未全量扫描所有存量 `plan-state.json` 是否有 `plan_tier=l0`，不排除外部/历史值，故不判「确定死分支」。

- **E3-1（路径失效）review.md `$WT` 硬编码**：
  - `review.md:4-5,12-20` 定义 `$WT=/mnt/data/dev/.../tmp/worktrees/task-effectiveness-gate-20261206`；该 worktree 在本轮审读中被合并清理，路径实测不存在（`ls: No such file`）。
  - 性质：环境变化（合并后清理）导致，非产物逻辑缺陷；作为「采集时点快照」记录本身合理。
  - **建议**：主进程裁决是否在 review.md 顶部加一行「$WT 为采集时点 worktree，合并后已清理；当前权威源 = 仓库 master 同名路径」，或批量替换为 master 路径。本轮不执行。

## 5. 精简裁决（可删项 = 建议登记；必留项 = 逐项一行）

### 5.1 可删/可改项（**只登记，禁执行**，交主进程裁决）

| ID | 位置 | 建议 | 类型 | 不执行原因 |
|---|---|---|---|---|
| C1 | `selftest-effectiveness.sh:8-10`、`:127-129` + `review.md:83` | 删/改过期的「`--only` rc 仍汇总」已知边界文字，改为「S6 已修，T12–T15 守护该契约」 | D5 文档漂移 | 涉代码文件注释，改代码需授权；本轮只读 |
| C2 | `critical-rules-part05.md:268` vs `check-effectiveness.sh:26,284` tier 集合 | 统一 `{mini,l0-lite}` 与 `^(mini\|l0\|l0-lite)$`（二选一） | D5 双源文本不一致 | 条款语义属功能面；且需确认外部 l0 消费，证据不足 |
| C3 | `review.md:4-5,12-20` `$WT` 路径 | 加「采集时点快照，合并后已清理」注记或替换为 master 路径 | E3 路径失效 | 环境变化产物，主进程决定是否值得改 |

### 5.2 必留项（每项一行理由）

| 产物 | 必留项 | 理由（一行） |
|---|---|---|
| check-effectiveness.sh | 头注 `:1-36`（What/Why/判据/Usage/Examples） | 解释「为什么」且 Rule 45 要求完整注释，铁律 4 默认保留 |
| check-effectiveness.sh | `emit/flush/BUF`（`:118-133`） | 兑现 `--only` 输出选择性契约，`:126` 注释记录实测丢前缀 bug |
| check-effectiveness.sh | `fail_*` 三变量 + `_only_fail`（`:134-145,419-430`） | warn/off 档与 `--only` rc 语义，删除即回归 |
| check-effectiveness.sh | `skip_gate`/`waiver_record`/`skip_*`（`:147-222`） | SKIP/豁免审计留痕面，缺失不阻断是设计而非死码 |
| check-effectiveness.sh | `findings_na_valid`/`exemption_valid`（`:226-254`） | 行级 N/A + ≥10 字双锚判据，防口述冒领 |
| check-effectiveness.sh | E1 `resolve_pathline`（`:296-333`） | 锚可解析判据（文件存在+行号在界），E1 PASS/FAIL 的唯一来源 |
| check-effectiveness.sh | E2 `strong_command`/`weak_classes`（`:353-414`） | 强回放命令形态 + 133.3 六类逐行点名，E2 判据与断言强度 |
| check-complete 新段 | `:197-222` 全段（rc 1→exit 1 / rc 2→SKIPPED / 无计划 SKIP / SCRIPT_DIR 相对调用） | 终验消费性硬门，fail-open 口径与薄壳形态均不可删 |
| selftest | `run`/`run_absent`/`static`（`:21-57`） | 17 断言的 PASS/FAIL 与诊断输出依赖三者分工 |
| selftest | `mkfix` 11 kind（`:60-103`） | 每 kind 一条判别面，删即降覆盖 |
| selftest | T1–T17（`:105-137`） | 判例/合规/豁免/mini/legacy/档位/--only/接线全覆盖，删断言=改验收 |
| review.md | §1 实物清单 + §3 C1–C7 + §4 原始输出 + §5 边界（全文） | 产出示例实物（Rule 113）+ 可复现审查命令，面向审查读者的独立完整性 |

## 6. 取证说明与残余风险

- **worktree 合并事件**：审读前 4 产物位于 `.../tmp/worktrees/task-effectiveness-gate-20261206/`；审读中途主进程执行合并（`784cb51a merge(...)`）并清理 worktree。已逐项在 master 复核关键锚（`:419-430` S6 修、`:284` tier、`:8-10` selftest 头注、`:83` review 边界、`:197` 接线段、17/17 断言），内容一致；本报告结论对合并前后均成立。§4 第 12–16 项的判例侧只读锚在合并后仍可达。
- **等价验证状态**：因派发禁止改码，本轮无实际精简动作，E1/E2 的「before/after diff」标 `UNVERIFIED`（语义为 after=before，无需验证）；E3 为实测扫描（17 条锚 + 3 条问题），已验证部分置信高。
- **未验证项**：外部/历史 `plan-state.json` 是否存在 `plan_tier=l0`（影响 C2 裁决）；部署位薄壳/全量形态抽跑（设计 §6③，非本轮范围）。
- **边界**：未跑全链 `check-complete.sh`（避免触发终验全链）；只重跑 `selftest-effectiveness.sh`（mktemp 自清理）与静态 grep。

## 7. 回滚方式

无需回滚：本轮零代码改动，仅新增本报告 1 文件 + 回执 1 文件。若主进程采纳 C1–C3 建议，按常规 `git restore <file>` 逐文件回滚即可；C1/C2 涉及功能面注释与条款，改前须先裁决。

## 8. 建议（≤3 条，交主进程）

1. **优先处理 D5-1**：同步 selftest 头注与 review.md §5 的 `--only` 已知边界为「S6 已修」，消除文档与现码矛盾（纯文档，风险最低、收益最高）。
2. **裁决 D5-2 tier 集合**：统一条款与门的 `{mini, l0-lite}` / `l0` 文本；确认无外部 `l0` 消费后可去掉门内死分支 `l0`。
3. **处置 E3-1**：为 review.md 的 `$WT` 路径加「采集时点快照」注记，避免合并后读者按失效路径核查。
