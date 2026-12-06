# CR 代码审查回执 — Rule 133 起效证明门全套

> 审查日期 2026-12-06 ｜ 只读审查（未修改任何被审查产物）｜ 判据源=critical-rules-part05.md Rule 133.1-133.6 + design-comparison.md §2/§4/§5
> 方法：通读全部审查对象 → 静态一致性比对 → /tmp 沙箱判别性回放（对抗夹具，不改被审查产物）→ 分级。
> 说明：派发材料所列 `examples/effectiveness/config/gate-schedule.tsv` 路径不存在；实际新增行在 `skills/task-planner/config/gate-schedule.tsv:12`（已核对，非漂移，仅路径笔误）。

## 0. 八字段回执（派发 §7）

| 字段 | 值 |
|---|---|
| status | completed |
| acceptance | 门本体/接线/selftest/条款/示例全部通读；四问逐项核查；6 组对抗夹具 + 17 断言 + 6 条判据命令实测 |
| files | check-effectiveness.sh（448 行）、check-complete.sh:197-222、selftest-effectiveness.sh（141 行/17 断言）、critical-rules-part05.md:271-280、examples/effectiveness/review.md、skills/task-planner/config/gate-schedule.tsv:12、selftest-registry.tsv:159、critical-rules.md:65、.rule-reservations.jsonl:125、夹具 paper/wired-gate |
| evidence | selftest 实跑 17/17 PASS rc=0；run-selftests --only effectiveness rc=0；paper 夹具 rc=1（点名 133.3①）、wired 夹具 rc=0；对抗夹具 A-H 见 §2；判据命令 133.1-133.6 全命中 |
| checkpoint | /mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206/subagent-state/7-cr-review.md |
| findings_written | 9 条（BLOCKER 2 / MAJOR 4 / MINOR 3） |
| blockers | 2（B1 E1 锚语义空转、B2 E2 字面凑数冲销六类） |
| confidence | 高（关键结论均有实跑 rc/输出锚；legacy/fail-open 缺口为可复现夹具） |

## 1. [REVIEW] 结论

**CHANGES_REQUIRED（不通过）**：门框架与接线骨架正确、判据命令齐备、selftest 17/17 全绿，但存在 2 个可复现 BLOCKER——E1 锚只验「文件存在+行号在界」不验锚行语义（自指锚即 PASS 并谎称「消费面调用点在位」）、E2 `strong_command` 字面匹配可被「六类不充分证据 + --fixture 字面」组合冲销（同一条 command 命中 ①③④⑤⑥ 仍整体 PASS）。两项叠加使判例形态（30× 未授权 FAILOPEN + 指针计数）可构造绕门。另有 4 项 MAJOR（legacy 自报 created_at 可伪造、rc=2 fail-open、selftest 六类仅①被断言、DECL=0 静默 SKIP）。

总评：骨架合格、判别性不足。建议修 B1/B2 后重跑 C1-C7 + selftest 再报 complete；M1/M2 属判例直接命中的绕门通道，强烈建议同批修。

## 2. 实测证据表

| 编号 | 命令/夹具 | 实测输出关键行 | rc | 结论 |
|---|---|---|---|---|
| T-set | `bash selftest-effectiveness.sh` | `Total: 17 PASS=17 FAIL=0` | 0 | 17 断言全绿 |
| T-run | `run-selftests.sh --only effectiveness` | `[run] selftest-effectiveness (rc=0 PASS=17 FAIL=0)` | 0 | 登记链通 |
| C-paper | 门 `tmp/.../paper-gate` | `FAIL E1 ...无 [effectiveness:replay] 锚` + `WARN 133.3 ①指针计数`（×2）+ `FAIL E2 ...强回放命令=0` | 1 | 判例形态被拦 |
| C-wired | 门 `tmp/.../wired-gate` | `PASS E1 ...锚可解析` + `WARN 133.3 ①指针计数` + `PASS E2 ...1/1` | 0 | 合规形态放行 |
| A | `--fixture` 字面凑数 + 自指锚 `plan-state.json:1` | `PASS E1 ...（plan-state.json:1；文件存在且行号在界，消费面调用点在位）` + `PASS E2 ...1/1` | 0 | **B1+B2 绕门**：锚指向 plan-state 自身第 1 行被判「消费面调用点在位」 |
| B | 自指锚 `findings.md:1` + 双向结果齐 | `PASS E1 ...（findings.md:1 ...消费面调用点在位）` | 0 | **B1**：锚指向 findings 自身第 1 行（非消费面）仍 PASS |
| C | 合法锚 + 无双向结果文本（`plan-state.json:2` 越界） | `FAIL E1 ...锚不可解析` | 1 | 越界被拦（但参见 H：合法行号 + 无双向文本仍 PASS） |
| D | created_at 改 `2020-01-01` | `SKIP legacy 计划...不追溯存量` | 0 | **M1**：legacy 自报日期可任意伪造绕门 |
| E | plan-state `goals` 为字符串（非法 schema） | `ERROR goals 类型非法: 期望 list/null/缺省` | 2 | **M2**：接线段 rc=2 → fail-open 放行 |
| F | 单条 command 命中 ①③④⑤⑥ + `--fixture` | `WARN 133.3 ③...④...⑤...⑥...` + `PASS E2 ...1/1` + `PASS: E1=PASS E2=PASS` | 0 | **B2**：六类不充分证据被字面强命令冲销 |
| G | standard 计划、DECL 不命中（「机制/门/判据/规范」词） | `SKIP 未命中生效声明词表` | 0 | **M4**：含机制交付意图但词表外措辞静默 SKIP |
| H | 合法锚 `plan-state.json:1` + 无双向结果文本 | `PASS E1 ...消费面调用点在位` + `PASS E2` | 0 | **B1**：133.2③ 双向结果要件未被实现校验 |

判据命令实测（条款↔实现一致性）：
- 133.1：`grep -nE '起效|...'` 命中 7 行含 133 段；`grep -nF '"scope_limits"' planctl.py` → :264 ✓
- 133.2：`grep -nF '[effectiveness:replay]'` 命中 part05 ✓；`run-selftests.sh --only effectiveness` rc=0 ✓
- 133.3：`grep -nF '不充分证据类'` → :277 六类同段 ✓；selftest rc=0 ✓（但六类仅①被断言，见 M3）
- 133.4：`grep -nF 'TASK_PLANNER_EFFECTIVENESS_ENFORCE'` 命中 ✓；selftest rc=0 ✓
- 133.5：`grep -c 'sess_3f28ea3b-...'` = 2；`grep -c '通用面'` = 11 ✓
- 133.6：`grep -cE '^#### Rule 133'` = 1 ✓；selftest rc=0 ✓

## 3. Findings（BLOCKER > MAJOR > MINOR）

### BLOCKER

**B1 — E1 锚「可解析」不等于「消费面调用点在位」，双向结果要件未实现**
- 位置：`skills/task-planner/scripts/check-effectiveness.sh:296-312`（resolve_pathline 只 `awk END NR` 校界）、`:340`（输出文案「消费面调用点在位」）、`:323`（只 case 匹配 `*[effectiveness:replay]*`，无双向结果校验）。
- 证据：夹具 A/B/H 实跑——锚 `plan-state.json:1`、`findings.md:1` 均 PASS E1 并输出「消费面调用点在位」；H 无「判例形态 FAIL / 合规形态 PASS」仍 PASS。
- 漂移：Rule 133.2③ / 133.4（`critical-rules-part05.md:276,278`）明确要求锚含**消费面 path:line 与双向结果**，设计稿 `design-comparison.md:130` 同样要求「双向命令结果」；实现退化为纯存在性判定，且输出文案作出未被验证的断言（R1 造假面）。
- 修法建议：resolve 后追加锚行语义校验——锚行须含 `判例形态.*FAIL` 与 `合规形态.*PASS` 双向结果，且 path:line 目标行须命中消费面形态（调用点/`--fixture` 命令所在行），拒绝指向 plan-state.json / findings.md 自身的自指锚；输出文案改为「锚可解析（path:line 行号在界）」，删除未经证实的「消费面调用点在位」。

**B2 — `strong_command` 字面凑数冲销 133.3 六类反例，判例形态可绕门**
- 位置：`check-effectiveness.sh:359`（`case "$low" in *--fixture*|*fixture/*|*fixture-*|*fixtures/*) return 0`）、`:363-365`（「回放」+ bash/python 即 return 0，仅排除写入 .md）、`:398`（只按 vcs[].command 计 STRONG）、`:409-415`（STRONG≥1 即 E2 PASS）。
- 证据：夹具 F 实跑——同一条 command「未授权 FAILOPEN 定义 scan_basic_logic 无调用点 事后补挂 晚于完成 `bash --fixture fixture/x.sh` 回放」命中 `WARN 133.3 ④⑤⑥`（criterion 另命中①③），仍 `PASS E2 ...1/1`、`PASS: E1=PASS E2=PASS` rc=0。夹具 A 中 `fixture/replay.sh` 实际不存在仍判强。
- 漂移：Rule 133.3（`critical-rules-part05.md:277`）「命中任一类且无 133.2 三要件 = FAIL」——实现把六类降为 WARN（`:403`），强命令字面一旦命中即整体 PASS，六类对结论零否决力；判例 `sess_3f28ea3b` 的 30× FAILOPEN + 无调用点正是 ④⑤⑥ 形态。
- 修法建议：①`weak_classes` 命中④⑤（FAILOPEN/定义无调用点）时设 E2 FAIL（不因 STRONG 冲销）；②`strong_command` 校验 fixture 路径真实存在（resolve_pathline 同款）与「调用点双命中」须同时含定义与调用两个不同行号；③E2 PASS 条件改为「STRONG≥1 且无 ④⑤⑥ 命中」。

### MAJOR

**M1 — legacy 截止依赖计划自报 created_at，可任意伪造绕门**
- 位置：`check-effectiveness.sh:42`（SKIP_SINCE）、`:182`（`CREATED="$(jq -r '.created_at // ""')"`）、`:209-222`（本地日折算 + `< $SKIP_SINCE` 即 SKIP）。
- 证据：夹具 D 将 `created_at` 改为 `2020-01-01T00:00:00Z` → `SKIP legacy 计划...` rc=0。
- 风险：判例治理目标「完成声称前必须证明消费」，任何计划编辑 plan-state.json 一行即整门 SKIP；`:210-211` 已意识到 UTC/本地日折算问题并修正，但信任根仍是自报字段。
- 修法建议：legacy 判定改用不可自报锚（git 首次提交时间 / plan-state 签名 / attest 记录），或至少校验 created_at 与 `plans/.rule-reservations.jsonl`、attest 时间一致，矛盾即 FAIL 而非 SKIP。

**M2 — 接线段 rc=2 走 fail-open 放行，与「P0 硬门」定位冲突且可被滥用**
- 位置：`check-complete.sh:208-222`，`:220`（`*) ... SKIPPED ... fail-open，不改终验退出码`）；门本体 `:62`（err → exit 2）、`:168-177`（输入/环境错误 → rc=2）。
- 证据：夹具 E（plan-state schema 非法）→ 门 rc=2 → 接线段按注释放行；selftest T9-T11 只覆盖 warn/off 的 rc=0，无 rc=2 接线断言。
- 风险：构造一个能让门 rc=2 的 plan-state（字段类型非法、词表正则非法 `:202`、jq 缺失等）即可使终验跳过 Rule 133；条款 133.4 把 rc=2 定义为「输入错误」而非「放行」，设计稿 `:134` 亦未授权 rc=2 放行。注释 `:205` 仅以「照 RESEARCH-BUDGET GATE 口径」为据，属类推而非本条判据。
- 修法建议：接线段对 rc=2 改为「一行 WARN 但阻断终验 exit 1」或至少要求与门同档（enforce 下 rc=2 阻断），并补 T18 断言；若坚持 fail-open，须在条款 133.4 明文授权并留 decisions/waiver 账。

**M3 — selftest 六类不充分证据仅①被断言，②③④⑤⑥ 无守护**
- 位置：`selftest-effectiveness.sh:101-103`（fixture 种类仅 paper/wired/...，无针对 ②③④⑤⑥ 的夹具）、`:106`（T1 pattern `'133.3'` 只验任一 133.3 出现，paper 夹具实际只触发①）、`:74-95`（mkfix 文本只造①指针计数 + ②写入的纸面描述）。
- 证据：paper 夹具实跑只输出 `WARN 133.3 ①指针计数`（×2）；夹具 F（手工构造）才触发 ③④⑤⑥，但 selftest 无此夹具。条款 133.3（`critical-rules-part05.md:277`）判据命令声称「六类负例全命中 FAIL，rc=0」，与 selftest 实态不符。
- 修法建议：mkfix 增 `six_classes` 夹具（各 vcs 字段分别植入 ②写入 verification.md、③不破坏 exit 0、④未授权 FAILOPEN、⑤定义无调用点、⑥事后补挂），加 ≥5 条断言逐类校验 WARN 文本；并随 B2 修复把 ④⑤⑥ 的 FAIL 断言纳入。

**M4 — DECL 未命中即静默 SKIP，机制交付措辞稍变即逃门**
- 位置：`check-effectiveness.sh:206-207`（DECL 靠 EFF_TERMS 词表命中）、`:291-294`（`skip_gate NODECL`）。
- 证据：夹具 G（standard 计划，verify/text 写「机制/判据/门/规范/挂接」但不含 133.1 词表）→ `SKIP 未命中生效声明词表` rc=0。
- 漂移：Rule 133.1（`critical-rules-part05.md:275`）适用词表除「生效/起效/消费/调用点/主动面/加载链/effectiveness/replay」外还列有「机制/判据/门/技能/规范/门禁/门禁真源/挂接/判据文档」组合词；实现 EFF_TERMS（`:43`）未含这些首组触发词，导致同一机制交付换措辞即不命中。`:292` WARN 承认「机制交付须声明消费面」但仍 SKIP，无强制。
- 修法建议：EFF_TERMS 补入 133.1 首组词（机制|判据|门|规范|门禁|挂接|判据文档），或 NODECL 分支改为「非豁免必须提供 N/A 双锚，否则 FAIL」；selftest 增 T 断言覆盖 133.1 首组措辞。

### MINOR

**N1 — `--only` PASS 分支输出选择性与 verdict 文案的确定性**
- 位置：`check-effectiveness.sh:442-446`。`--only E1` PASS 时 emit `PASS: E1=$E1_STATUS`（E1_STATUS=PASS），T13 用 absent `PASS: E2` 通过；逻辑正确。仅建议：`:445` 汇总行在 `--only` 下不输出，避免未来扩展时误报双门结论。（无实证缺陷，仅供参考）

**N2 — 豁免通道 EXEMPT_CLAIM 的 grep 与 findings N/A 双锚语义不对称**
- 位置：`check-effectiveness.sh:259-281`。`:272` 用 `grep -Eqi 'effectiveness|起效|生效|消费'` 判断 `.exempt` 是否「显式声明」，但 `:238-243` exempt_reason_valid 只校字数 ≥10；一个 ≥10 字但未含四个词的理由（如「纯写一份报告无需执行链」）不会触发 EXEMPT_CLAIM，双锚齐备也 SKIP 不了，反被 `:291` NODECL 静默放行——绕过豁免对账但不 FAIL。建议 EXEMPT_CLAIM 判断与 exemption_valid 的字段要求统一，或将 NODECL 与豁免缺口并案处理（见 M4）。

**N3 — 示例 review.md 判据命令路径与实际不符 + C5 散文引用说明易误读**
- 位置：`examples/effectiveness/review.md:3,12-20`（样例路径用 `$WT`/`$P` 变量、派发材料另给 `examples/effectiveness/config/gate-schedule.tsv`，实际在 `skills/task-planner/config/gate-schedule.tsv:12`）；`:41,82`（C5 散文引用不构成豁免的说明正确，但与 gate-schedule 一致）。建议示例 §1 表格补一行 gate-schedule.tsv:12 与 registry:159 的实际路径，避免后续审查按错误路径取证。

## 4. 审查四问逐项回答

1. **门本体逻辑正确性**：词表命中（DECL/G 分支）、豁免双锚（T3-T5 通过）、档位（T9-T11 通过）、SKIP 分支、rc 语义（T12-T15 --only 隔离已修）骨架正确。**但有绕门路径**：findings 散文含词无锚 → paper 夹具 E1 FAIL（此路已堵）；fixture 字面凑数（B2 未堵）；legacy 伪造 created_at（M1 未堵）；自指锚（B1 未堵）；rc=2 fail-open（M2 未堵）。
2. **条款↔实现漂移**：六分条判据命令全部实测命中（见 §2）；但 133.2② 三要件②（可回放命令）被字面化、③（双向结果）未实现（B1/B2）；133.3 六类对 rc 零否决力（B2/M3）；133.1 首组触发词缺失（M4）；133.4 rc=2 放行未授权（M2）。
3. **selftest 覆盖缺口**：六类只断言了①（M3）；三要件缺一负 selftest 头注声称有但 T 列表无（`:3-4` 声称「三要件缺一负例」而 17 断言无对应项）；rc=2 接线无断言（M2）；legacy 伪造负例无断言（M1）；部署位薄壳实测 selftest 未覆盖（design §6③ 列为待办，符合当前范围，不计 finding）。
4. **接线安全性**：rc=1 阻断正确（`check-complete.sh:217-219` exit 1）；rc=0 透传正确；门缺失 SKIP（`:211-212`）属既定 fail-open 体例但无留痕断言；rc=2 fail-open（M2）为最可滥用点；接线段位于既有门之后、`cc-final-gates.sh` 之前（`:224`），未改既有门语义（`git diff` 视角仅新增段），脚本相对 `SCRIPT_DIR` 调用（`:208,214`）保证部署位薄壳可用（T17 静态锚通过）。

---

## 5. 复验终裁（2026-12-06，HEAD 99142c4a）

**终裁 = APPROVED（通过）**。§3 全部 9 条 finding 已在 master 当前实物复验；2 BLOCKER + M1/M2/M3/N2/N3 全修，M4 按 D7 部分采纳（附理由，审查接受）。selftest 27/27 PASS rc=0；run-selftests --only effectiveness rc=0。

| 条目 | 复验夹具/锚 | 当前 rc | 判定 |
|---|---|---|---|
| B1 自指锚 | A `plan-state.json:1`、B `findings.md:1`、H（自指+无双向） | 1（`FAIL E1: 锚自指` / `锚缺双向结果`） | FIXED |
| B1 双向结果 | C、H、A（无双向结果） | 1（`锚缺双向结果 ... 133.2③`） | FIXED |
| B2 ④⑤⑥+--fixture | F（fixture 不存在）、补测（fixture 真实存在） | 1（`FAIL E2: ... ④⑤⑥ ... 强回放命令不冲销否决`） | FIXED |
| B2 fixture 不存在 | A/F（`fixture/replay.sh` 缺失） | 1（`强回放命令=0` / 否决） | FIXED |
| M1 legacy 矛盾 | D2（created_at=2020 + attest=2026-12-07） | 1（`FAIL legacy 自报 created_at 与 .plan-attestation 矛盾`）；D 无 attest 维持 SKIP=M1 明示边界 | FIXED |
| M2 rc=2 接线 | E_bad_schema 门 rc=2 + check-complete.sh:221-225 enforce `exit 1`（T25 静态锚） | 门 2 / 接线 enforce 阻断 | FIXED |
| M3 六类覆盖 | selftest T18-T24（④⑤⑥否决/②③ WARN/自指/双向/legacy 矛盾） | 27/27 PASS | FIXED |
| M4 部分采纳 | G（含"挂接"）→ rc=1 FAIL；G2（纯裸词）→ rc=0 SKIP（D7 明示不采纳，理由=组合词判据防纯文档误伤 + scope_limits/env 扩展口） | G 1 / G2 0 | D7-ACCEPTED |
| N2 双 PASS 降 WARN | N2_exempt_no_proof（无正证据）→ rc=1 FAIL；N2_dual_pass（E1/E2 双 PASS）→ rc=0 WARN | 1 / 0（正证据双 PASS 才降 WARN，与 D7 一致） | FIXED |
| N3 示例路径 | review.md:16-17 补 `skills/task-planner/config/gate-schedule.tsv:12` 与 registry:159 | 命中 | FIXED |

复验方法：/tmp 沙箱逐字复刻 §2 原始夹具 A-H + D2/G2/N2 补例；只读取证，未改被审查产物；本终裁一行按 append-only 追加。
