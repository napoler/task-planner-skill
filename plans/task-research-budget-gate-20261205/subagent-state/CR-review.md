# CR-review — f86edb55 主进程调研隔离四层封堵（Rule 130）独立代码审查

- 审查类型：Rule 42.7 终验前置 / 只读审查（唯一写=本检查点）
- 审查对象：merge commit f86edb55（16 文件 / +998 -13），基线 713b45ca
- 审查维度：①正确性 ②安全性(fail-open/绕过) ③一致性(Rule 130/spec/既有门范式) ④可维护性 ⑤回归风险
- 审查时间：2026-12-05；判定：**REJECTED**（2 BLOCKER / 3 MAJOR / 2 MINOR / 3 INFO；MINOR-8 经核验降为正向记录，不计缺陷；编号 8 保留不改序以便引用）
- 说明：派发"已验证事实"（18/18 selftest、五门回归全绿、hook Grep 第4次 rc=2）属实，但 selftest 用例均未覆盖下述绕过面，故全绿不构成对下列缺陷的反证。

---

## BLOCKER-1｜matcher 纳入 Read 后，主进程 Read 计划派生 MD 被 check-scope"禁止直接写入"门误伤 exit 2

**位置**：`skills/task-planner/config/hooks.zcode.json:26`、`skills/task-planner/scripts/zcode-pretooluse.sh:67-71`、`:192`、`skills/task-planner/scripts/check-scope.sh:103-108`

**原文摘录**：
- hooks.zcode.json:26 `"matcher": "Write|Edit|Bash|Agent|...|Read|Grep|Glob|WebSearch|WebFetch"`
- zcode-pretooluse.sh:68-70 `Grep|Glob|WebSearch|WebFetch|Read) printf ... | ... check-research-budget.sh pretool; [ $? -eq 2 ] && exit 2 ;;`（无 exit 0，继续下走）
- check-scope.sh:103-108 `abs_path="$(realpath -m -- "$FILE_PATH" ...)"` … `*/plans/*/findings.md|... ) ... exit 1`

**问题**：白名单文件（task_plan.md/findings.md/progress.md/verification.md）按 Rule 130.2 与 analysis-delegation §10.2 应"读写不计数、放行"；research 门确实经 `is_read_whitelisted` 放行。但 matcher 扩展后，Read 调用继续走到 zcode-pretooluse.sh:192 的 `check-scope.sh "$tool" "$file"`，而 check-scope 的"派生 MD 禁止直接写入"门**不区分 tool 参数**（TOOL 变量在该段之前未被消费），凡 `*/plans/*/{task_plan,findings,progress,verification}.md` 一律 exit 1 → hook exit 2。后果：审查/验证/收尾环节**必须** Read 这四份派生文件，现在全部被阻断，属本次 commit 引入的功能回归。

**实测证据**：
- `check-scope.sh Read <plan>/findings.md` → rc=1，输出 `[scope] BLOCKED 派生 MD 禁止直接写入`
- 全链 `printf '{"tool_name":"Read","tool_input":{"file_path":".../findings.md"},...}' | zcode-pretooluse.sh`（research 门 off 隔离）→ rc=2 + 哨兵阻断文案

**建议修法**：zcode-pretooluse.sh 在 research 门对 `Read|Grep|Glob|WebSearch|WebFetch` 放行后显式 `exit 0`（这些只读工具本不应进入 check-scope/worktree/委派写门链）；或 check-scope.sh 节②前置 `case "$TOOL" in Write|Edit|ApplyPatch|MultiEdit) ;; *) exit 0;; esac`。并补一条 selftest：hook 链 Read findings.md 恒 rc=0。

---

## BLOCKER-2｜`.exempt` 空文件即可单独豁免，违背 Rule 130.3"两者缺一即不豁免"

**位置**：`check-research-budget.sh:180-183`、`:264-267`、`:370`；`critical-rules-part05.md` Rule 130.3；`analysis-delegation.md` §10.3

**原文摘录**：
- 脚本:180 `if [ -f "$RB_SIDE_DIR/$sid.exempt" ]; then printf '[research-budget] exempted\n'; return 0; fi`
- 脚本:265-267 `local exempts=("$pd"/.research-budget-side/*.exempt) ... if [ "${#exempts[@]}" -gt 0 ]; then return 0; fi`
- 脚本:370 `if [ -f "${f%.json}.exempt" ]; then continue; fi`
- Rule 130.3 `/analysis-delegation.md:10.3`："须写豁免标志（含理由 ≥10 字）**并**在 findings 登记 `[research-budget:N/A]` + 理由，**两者缺一即不豁免**"

**问题**：三道门（pretool/B1/B3）对 `.exempt` 均只做**存在性判定**，既不校验标志内理由 ≥10 字，也不校验 findings 登记是否存在；三个豁免通道被实现为 **OR**（任一命中即放行），而规范要求 **AND**。主进程只需 `touch <plan>/.research-budget-side/<sid>.exempt` 一个空文件即可完全绕过四层封堵中的三层——这是 Rule 130 的核心逃逸口，与"反作弊/防口述冒领"的建制目的直接冲突。

**实测证据**：空 `.exempt`（0 字节）+ 无 findings 登记 + 计划含"主进程/盘点"调研 S-unit → `check-research-budget.sh plan <pf>` 返回 **rc=0**（应 FAIL）。

**建议修法**：抽取统一 `exemption_valid(plan_dir, sid)`：`.exempt` 内容去空白 ≥10 字 **且** `findings_exemption_valid(findings.md)` 为真才放行；三处共用该函数；selftest 增加"空 exempt FAIL / 仅 exempt 无 findings FAIL / 双锚齐备 PASS"三负例。

---

## MAJOR-3｜`findings_exemption_valid` 把 marker 下一行任意正文当作"理由"，空壳 marker 可被普通文本满足

**位置**：`check-research-budget.sh:226-246`（pending 分支 `:229-233`）

**原文摘录**：`:229-232` `if [ "$pending" -eq 1 ]; then compact="${line//[[:space:]]/}"; [ "${#compact}" -ge 10 ] && ok=1; pending=0; fi`

**问题**：注释明定"marker 同行剩余文本或紧邻下一行须含 ≥10 个非空白字符"，但判定只数字符数，不校验该行是否确为豁免理由。findings.md 中任何空壳 `[research-budget:N/A]` 后紧跟一段 ≥10 字的普通正文（标题/表格/叙述）即被判为有效豁免。selftest RB-09（脚本 :164-174）只测"孤立空壳 marker 无下一行 → FAIL"，未覆盖"空壳 marker + 下一行正文 → 应 FAIL 却 PASS"。

**实测证据**：`findings.md` = `[research-budget:N/A]\n这是下一行的正常正文内容描述超过十个字` + 主进程调研 S-unit → B1 **rc=0**。

**建议修法**：要求理由与 marker 同行，或紧邻下一行为结构化理由行（如以 `-`/`理由:` 起头且语义含"单点/路径已知/文件"等），并对齐 §10.3  Registration 格式；补 selftest 负例。

---

## MAJOR-4｜off 档在 `receipt` 子命令未实现，违背头部"off 全程放行"契约

**位置**：`check-research-budget.sh:16-23`（契约）、`:133-134`、`:249-250`（pretool/plan 有 off 短路）、`:313-383`（receipt 无 off 判定）

**原文摘录**：`:18` `off=静默放行(0)`；cmd_receipt 全段无 `get_mode` 调用。

**问题**：`TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=off` 时 pretool/B1 放行，但 receipt 仍按 enforce 判 B3。check-complete.sh:165-178 调用 receipt 时继承该 env，导致 off 档下终验被 B3 意外 exit 1 阻断（或与"全程放行"语义不一致的三套口径）。

**实测证据**：`TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=off check-research-budget.sh receipt <dir>` 且 scan=9 → `✗ B3 超预算未豁免` **rc=1**（V2）；enforce 同构造 rc=1（V3）。

**建议修法**：cmd_receipt 入口加 `mode="$(get_mode)"; [ "$mode" = off ] && { printf ...; return 0; }`，并在 warn 档明确 B3 仅告警不 FAIL（当前 warn 档 receipt 仍 rc=1，同样不一致）；selftest 增 off/warn receipt 用例（TC10 只测了 off 档 hook）。

---

## MAJOR-5｜attest 缓存键缺 `TASK_PLANNER_RESEARCH_BUDGET_ENFORCE` 分量，off 档锁定的缓存可在 enforce 档复用绕过 B1

**位置**：`attest-plan.sh:243`（缓存键 13 分量）、`:262-266`（命中即回放放行）、`:1006-1017`（B1 门）

**原文摘录**：`:243` 缓存键含 `TASK_PLANNER_TEMPLATE_GATE_ENFORCE|...` 等多个 ENFORCE 变量，新增第 13 分量仅 `${skip_research_budget:-}`，**未含** `${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-}`；`:262` 注释"门结果缓存命中（跳过完整门链，回放缓存结果；键含门控配置防 enforce 漂移）"。

**问题**：既有门范式是"每个 ENFORCE 档位进缓存键防漂移"。新门只把逃生口 flag 进键、未把档位进键：先以 `off` 档锁定一份**含违规调研 S-unit** 的计划（B1 跳过→写缓存 OK），再切回 `enforce` 档锁同一计划，缓存键相同→命中缓存→B1 未运行→违规计划被锁定。属 fail-open 逃生口经缓存污染扩散。

**说明**：此项为基于缓存键构造的确定性逻辑缺陷（键集合缺档位变量），未另跑完整 attest 双锁实测；建议修复时补"off 锁定→enforce 复锁应 FAIL"回归。

**建议修法**：缓存键第 13 分量改为 `${skip_research_budget:-}|${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-}`，与既有门逐字对齐。

---

## MINOR-6｜审计 WARN 阈值（>=）与事中门/规范阈值（>）口径不一致

**位置**：`audit-context-bloat.sh:5`、`:118`；`check-research-budget.sh:32-33`、`:187`；selftest `:203-214`(RB-12)/`:239-256`(RB-15)

**原文摘录**：audit:118 `if (( scan >= 3 || nread >= 10 )); then verdict=WARN`；脚本:187 `if [ "$n" -gt "$limit" ]`（第 4/11 次才拦）。

**问题**：Rule 130.2 口径为 scan≤3、Read≤10 即合规；审计却在 scan=3（合规上限）判 WARN，selftest 把 `scan=3 → WARN` 固化为期望。出现"合规行为被事后审计误报告警"，与 Rule 130.2 及 §10.1 表冲突。若属有意更早预警，文档应显式声明差异口径。

**建议修法**：audit 改为 `>`（与事中门一致），或文档/Rule 明确"审计预警阈值=合规上限，早一档告警"并同步 selftest 期望。

---

## MINOR-7｜子代理 sid 判定口径缺乏真实 hook 载荷证据，存在误拦/漏判双向风险

**位置**：`check-research-budget.sh:155-158`；`audit-context-bloat.sh:113`；selftest `:95`

**原文摘录**：`:157` `*subagent*|agent_*) return 0 ;;   # 子代理不受限`；selftest `H_SID='sess_subagent_agent_x'`（人工构造，含 subagent 字样）。

**问题**：判定依赖 session_id 字符串含 `subagent`/前缀 `agent_`。selftest 用人工构造值，未用真实子代理 hook 载荷；zcode-pretooluse.sh:333-335 已记录"Agent 工具 hook 的 session_id 常落不到主会话侧（命名空间分裂）"，说明 subagent 与主会话 sid 形态不稳。若真实子代理 sid 不含这些字样，其 Grep/Read 会被计入甚至阻断，与"鼓励派发"相反；反之可被主进程用伪造 session_id 绕过。此项为**风险披露**（非确定性 bug），需真实子代理 hook 载荷实证。

**建议修法**：改用与 check-dispatch.sh 一致的 sid≠owner / `.active_plan_side` 口径；selftest 增加真实子代理 sid 回放。

---

## MINOR-8｜`--skip-research-budget` 缓存重放行文案与实跑文案一致，但 skip 分支未进入 B1 门链的 fail-closed 校验

**位置**：`attest-plan.sh:262-266`、`:1005-1008`

**原文摘录**：`:1006` `if [ -n "$skip_research_budget" ]; then echo "[attest] WARN: ..."; fi`（无后续门调用，直接落到 hash/锁定）。

**问题**：文案一致性已由 diff 处理（+262/265 两处逐字一致），符合披露要求；但作为"披露型逃生口"与其它 skip 先例同构，无误。列此项仅为**确认无缺陷**：缓存键已含 skip 分量、文案逐字一致、锁定时披露——符合 spec。无需修复。

（故本项实际不计缺陷，仅作正向核验记录；下方统计已按 3 MINOR 计：MINOR-6/7 + 提交卫生 MINOR-11。）

---

## INFO-9｜审计脚本硬编码用户主目录绝对路径，通用性/可移植性受限

**位置**：`audit-context-bloat.sh:10-11`、`:46`、`:97`

**原文摘录**：`:46` `model_io=${TASK_PLANNER_MODEL_IO:-/home/terry/.zcode/cli/rollout/model-io-${sid}.jsonl}`；`:97` `artifact_dir="/home/terry/.zcode/cli/artifacts/$sid"`。

**问题**：model-io 有 env 覆盖，但 artifacts 路径无 env 覆盖且写死 `/home/terry/...`，与 §2.6"机制零写死单一项目/环境路径"及 hooks.zcode.json"仓库内禁止固化部署位绝对路径"的精神相悖。换用户/部署位即失效（恒 SKIPPED 或 big=0）。影响仅审计可观测性，定 INFO。

**建议修法**：artifacts 目录同样支持 env（如 `TASK_PLANNER_ARTIFACTS_DIR`），默认相对 `$HOME` 展开。

---

## INFO-10｜`RESEARCH_WORDS` 内置词表与 §10.4 权威词表一致性核验：通过

**位置**：`check-research-budget.sh:35`；`analysis-delegation.md` §10.4。逐词比对 14 词完全一致（含 research/sweep/investigate），脚本注释声明权威源在 §10.4。符合"机制零写死词表/单一事实源"。无缺陷。

---

## INFO-11｜提交混入无关存量计划的运行态计数文件

**位置**：`plans/task-agent-failure-ledger-20261123/.research-budget-side/default.json`（+4，`{"scan":0,"read":3}`）

**问题**：该文件属另一历史任务的运行态产物，非本次 Rule 130 机制的源码/模板/测试，随 merge 入库属提交卫生噪声；且该文件位于别的 plan 目录，不影响本任务 receipt（只扫自身 pd）。定 INFO，建议移出提交或确认属机制示例数据。

---

## 附：正向核验（无缺陷）

- `attest-plan.sh` 缓存键第 13 分量、skip WARN 文案两处逐字一致、B1 rc≠0 一律拒锁（含 rc=2）—— fail-closed 处理正确。
- `check-complete.sh` RESEARCH-BUDGET RECEIPT GATE 与 CTX-AUDIT WARN 插入点（既有门之后、`cc-final-gates.sh` 之前）符合体例；rc 分支（0 放行/1 阻断/其他 SKIPPED）语义清晰。
- `hooks.zcode.json` `$comment` 已记载 matcher 扩展目的；verify 对账形态一致（派发事实 verify 41/0）。
- `plan-constants.sh` PLAN_EPOCH_MAX 126→130 及 AGENTS/CLAUDE/SKILL/critical-rules 纪元级联 130 一致；注释记录 127-129 欠账补齐，合理。
- `bump_count` jq 原子替换 + 损坏状态重置留痕、subshell NUL 分隔字段解析、`get_mode` 非法值按 enforce（禁静默降级）—— 实现规范。
- `audit-context-bloat.sh` 单行坏 JSON 计数留痕、`--json` 机器行、退出码契约（0/2）—— 规范。

## 总评

1. 四层封堵整体设计（事中/计划侧/对账/审计 + 三档 env + 零 config 键）方向正确，注释 What/Why 与退出码契约完备，达 Code Complete/Clean Code 的可维护性基线。
2. 但存在两处**可确定性复现的核心绕过/回归**：BLOCKER-1（白名单 Read 派生文件被 hook 阻断，破坏审查/验证基本工作流）与 BLOCKER-2（空 `.exempt` 即可绕过三道门，架空 Rule 130.3）；均未被 18/18 selftest 覆盖。
3. 结论 **REJECTED**：须修完 2 BLOCKER 与 4 MAJOR 并重跑五门 + 补针对性 selftest 后复审。

---
---

# 复审段（2026-12-05，修复树 9d86830 / 分支 wt/…-crfix）

- 复审对象：修复树 commit `9d868309`（相对 f86edb55 改 4 生产脚本 + selftest + 计划登记；生产脚本 diff：check-research-budget.sh +116、zcode-pretooluse.sh +10、attest-plan.sh +5、selftest +91）。
- 复审方式：原报告 5 项（2 BLOCKER + 3 MAJOR）**逐条重放原探针命令**（修复树脚本），并自跑语法/selftest/相邻门回归；不采信主进程抽查结论作为唯一依据。
- **复审判定：APPROVED**（5/5 项修复正确且无新回归；2 MINOR/3 INFO 为初审非阻断观察，未在本次修复单范围，不影响放行）。

## 逐条复验（原探针 → 修复树实测）

| 项 | 原缺陷 | 原探针 / 修复树实测结果 | 修复机制（代码锚） | 判定 |
|----|--------|--------------------------|--------------------|------|
| BLOCKER-1 | matcher 纳 Read 后全链 Read findings.md→rc2 | 全链 Read findings.md：`off 档 rc=0（原 2）`；`enforce 档 rc=0` | zcode-pretooluse.sh:68-75 research 门后 `_rb_rc==2` 仍透传阻断，其余只读工具 `exit 0` 不进写门链 | ✅ 修复 |
| BLOCKER-2 | 空 `.exempt` 三道门全放行 | 空 exempt + 主进程调研 S-unit：`plan rc=1（原 0）`；附 `B1 豁免双锚不全` | check-research-budget.sh `exemption_valid()`(BLOCKER-2 段)+`exempt_reason_valid()`+`plan_dir_from_side()`，pretool/plan/receipt 三处共用双锚 AND | ✅ 修复 |
| MAJOR-3 | 空壳 marker+下一行正文→rc0 | 空壳 marker+正文：`plan rc=1（原 0）`，附 `findings 豁免缺理由(≥10字)` | `findings_exemption_valid()` 改行级锚定 `^…([\-\*] )?(\*\*)?\[research-budget:N/A\]`，理由必须同行，正文偶含 marker 不算登记 | ✅ 修复 |
| MAJOR-4 | off 档 receipt 仍 rc1 | `off rc=0（原 1）` + SKIP 行；`warn rc=0`+降级告警；`enforce rc=1` | cmd_receipt 入口 `get_mode`，off 短路 SKIP，warn 末尾把 FAIL 降级 rc0，enforce 维持 rc1 | ✅ 修复 |
| MAJOR-5 | 缓存键缺档位→off 锁可复用 | 缓存键 grep 命中 `${skip_research_budget:-}|${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-}` | attest-plan.sh:243 第 13 分量追加档位 env，键变即重跑门链 | ✅ 修复 |

## 自验证据（本复审独立执行，非采信报告）

- `bash -n` 四脚本（check-research-budget / zcode-pretooluse / attest-plan / selftest-research-budget）：全 OK。
- `selftest-research-budget.sh`：`PASS=23 FAIL=0`（RB-19..23 五项针对性回归全部 PASS）。
- 相邻门回归：`selftest-dispatch.sh` 31 PASS/31 FAIL=0（zcode-pretooluse Agent 分支未被 `exit 0` 误伤）；`selftest-context-pressure.sh` 9 PASS/9 FAIL=0。
- 补充边界探针（本复审设计）：双锚齐备→plan rc=0；findings 有理由但 exempt 空→rc=1；exempt 有理由但 findings 空壳→rc=1；均符合 Rule 130.3 双锚 AND。

## 批判性检查（防"改测试迁就代码"）

- selftest 对存量 RB-04/09/18 的修改系**因双锚语义变更补齐 exempt 理由锚**（fixture 加分号后 emit 理由），未削弱断言强度；判定阈值/退出码期望保持原样。
- BLOCKER-1 的 `exit 0` 仅作用于 `Grep|Glob|WebSearch|WebFetch|Read` 五个只读工具 case；Write/Edit/Bash/Agent 等写/派发工具仍走完整门链（dispatch 门 31/31 佐证 rc=2 透传未丢）。research 门 rc=2 阻断在上游原样保留，阈值零变化。

## 遗留观察（不阻断，未纳入本次修复单）

- 初审 MINOR-6：audit 阈值 `>=` 与事中门 `>` 口径差一档（合规上限 scan=3 即 WARN）——设计取舍，若需统一另行处理。
- 初审 MINOR-7：子代理 sid 靠字符串 `subagent|agent_` 判定，缺真实 hook 载荷证据——风险披露，待实证。
- 初审 INFO-9：audit artifacts 路径硬编码 `/home/terry/...`、无 env 覆盖——可移植性建议。

## 复审总评

1. 修复单对 5 项逐条落地，`[cr-fix]` 注释完整记录现象/根因/修法，符合 §9 代码注释 What+Why 双层要求。
2. 双锚 AND 统一判定、行级 marker 锚定、只读工具早退、缓存键档位分量四处修复均命中根因，非表面补丁；selftest 由 18 增至 23 并新增五类针对性回归。
3. 复审 **APPROVED**：2 BLOCKER + 3 MAJOR 全部关闭，无新增回归，可进入终验。
