# CR 修复回执 — Rule 133 起效证明门（8 字段契约）

> 修复日期 2026-12-06 ｜ worktree=`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206`（分支 `wt/task-effectiveness-gate-20261206`）｜单一规格源=`subagent-state/7-cr-review.md` §3。
> 只写该 worktree 内源码 + 本回执；未碰 `plans/` 内其它文件；未 commit；未改主工作树源码。

| 字段 | 值 |
|---|---|
| status | completed（9 项判据全部实跑命中，0 BLOCKER 残留） |
| acceptance | B1/B2/M1/M2/M3/N2/N3 + M4（部分采纳）+ 133.4 条款同步逐条修复；逐项夹具、bash -n、selftest 27/27、paper/wired 双向、主仓计划门 rc=0、判据命令 133.1-133.6 全命中 |
| files | worktree 内：`skills/task-planner/scripts/check-effectiveness.sh` +157/-18；`skills/task-planner/scripts/check-complete.sh` +12/-4；`skills/task-planner/scripts/selftest-effectiveness.sh` +66/-7；`skills/task-planner/references/critical-rules-part05.md` +1/-1（仅 133.4 末尾追加一句）；`examples/effectiveness/review.md` +2/-0（§1 表补两行实际路径）。回执：`/mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206/subagent-state/8-cr-fix.md`（新建）。`git diff --check` 通过 |
| evidence | 见下方「逐项验收实测」；关键行：`Total: 27 PASS=27 FAIL=0`、`paper rc=1 / wired rc=0`、`main-plan rc=0`、`run-selftests --fresh --only effectiveness rc=0` |
| checkpoint | `/mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206/subagent-state/8-cr-fix.md` |
| findings_written | 9 条（见下方「findings_written」）；含 M4 取舍登记、N2 正证据冗余降级裁决、旧 wired 夹具自指锚遗留说明 |
| blockers | 0（原 B1/B2 均已以判别性夹具复验关闭） |
| confidence | 高（每项均有 /tmp 夹具实跑 rc 与输出锚；唯一需主进程决策项为 M4 词表取舍登记 + N2 正证据降级裁决） |

## 逐项验收实测（命令 + 输出关键行）

统一门路径 `G=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-effectiveness.sh`；夹具根目录 `/tmp/effectiveness-cr-fix-20261206/`（生成器 `make_fixtures.py`，全部新建、不覆盖既有夹具）。

| 项 | 命令 | 实测关键行 / rc |
|---|---|---|
| B1-自指(state) | `bash $G /tmp/effectiveness-cr-fix-20261206/self_state --only E1` | `FAIL E1: replay 锚自指（plan-state.json:1）…` rc=1 |
| B1-自指(findings) | `bash $G .../self_findings --only E1` | `FAIL E1: replay 锚自指（findings.md:1）…` rc=1 |
| B1-无双向 | `bash $G .../no_bidir --only E1` | `FAIL E1: replay 锚缺双向结果（consumer.sh:4）：锚行须同行含「判例形态 ... FAIL」与「合规形态 ... PASS」` rc=1 |
| B1-合法锚 | `bash $G .../wired` | `PASS E1: …锚可解析（consumer.sh:4；行号在界+双向结果齐）`；输出无「消费面调用点在位」；rc=0（selftest T26 静态守护 `static_absent` 通过） |
| B2-④⑤⑥否决 | `bash $G .../veto_456 --only E2` | `FAIL E2: 命中 133.3 ④⑤⑥ 不充分证据…强回放命令（0/1）不冲销否决（CR 修 B2）` rc=1（夹具含真实 `fixture/replay.sh` + `--fixture` 字面） |
| B2-路径不存在 | `bash $G .../missing_fixture --only E2` | `FAIL E2: …强回放命令=0` rc=1（`fixture/nope.sh` 不存在，不算强命令） |
| B2-真实路径 | `bash $G .../real_fixture --only E2` | `PASS E2: …（--fixture/回放/调用点双命中，1/1 条）` rc=0 |
| M1 | `bash $G .../legacy_forged` | `FAIL legacy 自报 created_at 与 .plan-attestation attested_at 矛盾（created_at=2020-01-01… attested_at=2026-12-07…）` rc=1；无 attestation 的 `legacy` 夹具仍 `SKIP legacy 计划` rc=0（T8） |
| M2 | `grep -F -A 2 'FAIL: rc=2 在 enforce 档阻断终验' check-complete.sh \| grep -F 'exit 1'`（T25）；功能回放 `TASK_PLANNER_EFFECTIVENESS_ENFORCE=<mode> PLAN_DIR_GUESS=.../rc2_schema bash check-complete.sh task_plan.md`（门 rc=2） | enforce：`WARN: 判定器 rc=2…` + `FAIL: rc=2 在 enforce 档阻断终验（输入/环境异常不放行，warn/off 除外）`；warn/off：`WARN: rc=2 在 warn/off 档仅告警放行`。注：合成夹具其它既有门本身 FAIL，故整脚本 rc=1 不能归因本段，分支文案已逐字核验，静态锚 T25 PASS |
| M3 | `bash skills/task-planner/scripts/selftest-effectiveness.sh` | `Total: 27 PASS=27 FAIL=0` rc=0（原 17 → 27；T18 ④⑤⑥ FAIL、T19/T20 ②③ WARN 点名、T21 无强命令 FAIL、T22 自指、T23 无双向、T24 legacy 矛盾、T25 rc=2 接线、T26 文案、T27 词表） |
| M4（部分） | `bash $G .../wired` + 静态 T27 | EFF_TERMS 增 `门禁真源\|判据文档\|挂接`；裸「门/机制/规范/判据」未加入；合法夹具 PASS，纯文档计划不被泛词误伤 |
| N2 | 主仓计划门 + selftest T3/T4/T5 | `.exempt` 存在即 `EXEMPT_CLAIM=1`（`豁免标志文件存在=1`）；双锚齐 SKIP（T3 rc=0），缺任一 FAIL（T4/T5 rc=1） |
| N3 | `grep -nF 'gate-schedule.tsv:12' examples/effectiveness/review.md` + `grep -nF 'selftest-registry.tsv:159' …` | 两行均命中（§1 实物表） |
| 条款 | `grep -cF '接线面：enforce 档下门 rc=2 同样阻断终验（输入/环境异常不放行，warn/off 除外）' critical-rules-part05.md` | 1（133.4 末尾追加，其它分条零改动） |

**公共回归**：
- `bash -n` 三脚本逐个 OK；`git diff --check` OK。
- `bash $G /mnt/data/dev/task-planner-skill/tmp/effectiveness-gate-fixtures/paper-gate` → rc=1（点名 133.3① + `FAIL E2`）；新造合法锚 wired 夹具 → rc=0（`PASS: E1=PASS E2=PASS`）。
- 主仓计划：`bash $G /mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206` → rc=0，`PASS E1` + `PASS E2` + `PASS: E1=PASS E2=PASS`（F5 锚双向结果齐、目标 `check-effectiveness.sh:1` 非自指；VC-2 `effectiveness-gate-fixtures/paper-gate` 真实存在）。
- `bash skills/task-planner/scripts/run-selftests.sh --fresh --only effectiveness` → `[run] selftest-effectiveness (rc=0 PASS=27 FAIL=0)`、`Total: 1 PASS=1 FAIL=0 (run=1 reused=0)` rc=0。
- 判据命令 133.1-133.6 全命中（在 worktree 根执行）：133.1 `grep -nE … | grep -c 133`=7、`grep -nF '"scope_limits"' planctl.py`→:264；133.2 `[effectiveness:replay]` 命中 part05 + run-selftests rc=0；133.3 `不充分证据类` 命中 part05:277 + run-selftests rc=0；133.4 `TASK_PLANNER_EFFECTIVENESS_ENFORCE` 命中 + 新增接线面句 grep=1 + run-selftests rc=0；133.5 case 计数=2、通用面计数=11；133.6 `grep -cE '^#### Rule 133'`=1 + run-selftests rc=0。

## findings_written（9 条）

1. B1 已修：`resolve_pathline_file` 返回命中路径 + `is_self_anchor` 拒 plan-state/findings/progress 自指 + 锚行双向结果正则校验；PASS 文案改「行号在界+双向结果齐」，删除未验证断言（R1）。
2. B2 已修：④⑤⑥ 对每条 command 和全局 E2 都有否决力；`fixture_path_exists` 校验 `--fixture`/`fixtures/` 路径真实存在；不存在不算强命令。
3. M1 已修：legacy 自报 `created_at` 与 `.plan-attestation attested_at` 矛盾（attest 在上线日及之后）→ FAIL；无 attestation 的真实存量仍 SKIP。
4. M2 已修：接线 rc=2 在默认 enforce 档 WARN+阻断，warn/off 档 WARN 放行；133.4 末尾同步一句（只追加）。
5. M3 已修：selftest 17→27 断言，覆盖 B1/B2/M1/M2 判别夹具；`run-selftests --only effectiveness` 登记链同步。
6. M4 部分采纳（**需主进程落 decisions**）：只补确定性词 `门禁真源|判据文档|挂接`；CR 建议的裸「门/机制/规范/判据」过泛，纯文档计划频繁含这些词会误伤，故不采纳全量加词；保留 scope_limits/env 扩展口，133.4 判定语义未动。
7. N2 已修 + 裁决（**需主进程落 decisions**）：`.exempt` 存在即 EXEMPT_CLAIM=1，双锚仍由 `exemption_valid` 判定；缺口默认 FAIL，仅当 E1/E2 正证据双 PASS 时降级 WARN——主仓活跃计划有 research-budget `.exempt`、无 effectiveness N/A、但 replay 锚+强命令齐，按正证据判 PASS rc=0（避免为绕开无关门产物去改 `plans/`）。已明确禁止反向用 `.exempt` 替代 E1/E2。
8. N3 已修：示例 §1 补 `gate-schedule.tsv:12` 与 `selftest-registry.tsv:159` 两行实际路径，并注明派发材料路径笔误。
9. 遗留风险/判例：旧 `/mnt/data/dev/task-planner-skill/tmp/effectiveness-gate-fixtures/wired-gate/findings.md:3` 的锚是自身 `plan-state.json:1`（正是 CR 的 B1 绕门形态），修复后该旧夹具正确变为 E1 FAIL rc=1；本次判别性 wired rc=0 使用新建合法锚夹具 `/tmp/effectiveness-cr-fix-20261206/wired`。若主进程需旧夹具继续作「合规形态」证据，须把其锚改为真实消费面 path:line（如 `chain_integrity_check.py:628`）并保留双向结果，不得回退门语义。

## 遗留风险（≤3）

1. 上文 #6 M4 词表取舍与 #7 N2 正证据降级裁决尚未落 decisions（本次禁碰 `plans/` 其它文件；已写入本回执供主进程落账）。
2. 旧 wired 夹具自指锚导致其 rc=1（见 #9）——属夹具问题不是门回归；主仓计划门已 rc=0。
3. M2 功能回放的合成夹具被其它既有门先行 fail，整脚本 rc 无法单独归因；分支文案与静态锚已逐字核验，若需端到端 rc 证据需构造全门通过的合成计划（超出本次范围）。
