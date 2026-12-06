# 起效门（Rule 133）：产出实物与审查清单

> 产物性质：**S5 实施实物**（先有可审查样例，再落条款/接线）；判据源=`skills/task-planner/references/critical-rules-part05.md` Rule 133，设计=`plans/task-effectiveness-gate-20261206/design/design-comparison.md` §0 样例 C / §4。
> 证据采集：2026-12-06，worktree `wt/task-effectiveness-gate-20261206`（基点 master；已并入 master 并清理 worktree，本节路径为合并后主仓口径）。
> 以下 `$WT` = 主仓 `/mnt/data/dev/task-planner-skill`（合并后实物面；原 worktree 路径为历史注释），`$P` = 主仓活跃计划 `/mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206`（只读引用，禁写）。门/脚本命令均在主仓 `skills/task-planner/scripts/` 执行；判例侧文件只读。
> 纪律：样例只作判别载体，机制零内容域写死（AGENTS.md §2.6）；机制改动不得特化为「StoryLab / basic-logic-gate」单案例补丁。

## 1. 实物清单（可直接打开看）

| 文件 | 作用 | 来源 |
|---|---|---|
| `$WT/skills/task-planner/scripts/check-effectiveness.sh` | 门本体：E1 replay 锚可解析 / E2 回放命令强弱 / 豁免双锚 / 档位 / 通用面扫描（S4 已落地） | 本任务 worktree，S4 提交 |
| `$WT/skills/task-planner/scripts/check-complete.sh:197+` | S5 接线段 `EFFECTIVENESS GATE（Rule 133）`：rc=1 阻断 complete，rc=2/门缺失 WARN 放行，无活跃计划 SKIP | 本任务 worktree，S5 新增（既有门段零改动） |
| `$WT/skills/task-planner/scripts/selftest-effectiveness.sh` | 17 条行为断言（判例/合规/豁免/mini/legacy/档位/--only/接线静态锚），自建 mktemp 夹具并自清理 | 本任务 worktree，S5 新建 |
| `$WT/skills/task-planner/scripts/selftest-registry.tsv` | 新增一行注册 `selftest-effectiveness.sh`，使 `--only effectiveness` 可发现 | 本任务 worktree，S5 追加 1 行 |
| `$WT/skills/task-planner/config/gate-schedule.tsv:12` | `check-effectiveness.sh--E1E2` 门调度声明（outcome=COMPLETE;attest;phase-start(first)，档位 enforce） | 本任务 S5 新增行；[2026-12-06 CR 修 N3] 补充实际路径（派发材料所写 `examples/effectiveness/config/gate-schedule.tsv` 不存在） |
| `$WT/skills/task-planner/scripts/selftest-registry.tsv:159` | `selftest-effectiveness.sh` 注册行（effectiveness-gate 类目，绑定门/接线/条款/注册表） | 本任务 S5 新增行；[2026-12-06 CR 修 N3] 补精确行号 |
| `review.md` | 本文件：实物清单 + C1–C5 审查命令 + 实测输出 | 本次采集 |
| 判例侧（只读锚） | `.../task-basic-logic-gate-001/verification.md:17-22`：VC-1~6 全 pass，VC-2=`rg -l` 计数、VC-4=「回放记录写入 verification.md」、VC-5=「不破坏现有链路 exit 0」 | `/home/terry/.zcode/worktrees/c3d4/StoryLab/plans/task-basic-logic-gate-001/verification.md` |
| 判例侧（只读锚） | `.../task-basic-logic-gate-001/gate-waivers.jsonl:1-30`：30 条 `check-complete.sh` `FAILOPEN`、`authorized:false`、22:33→22:51 | 同上目录（只读，禁写） |
| 判例侧（只读锚） | 消费面：`chain_integrity_check.py:547` 仅函数定义、`:628` 才是调用点；二次令 `c4d00fb` 后才补挂 | `/mnt/data/dev/StoryLab/.zcode/skills/creation-sop/scripts/chain_integrity_check.py` |
| 活体 FAIL 形态（只读锚） | 本计划当前即 FAIL：`created_at=2026-12-05T23:17:01Z`（本地折算 2026-12-06，非 legacy）、E1 标记存在但锚不可解析、E2 强回放命令=0 | `$P/plan-state.json`、`$P/findings.md`（禁写） |

## 2. 门输出形态（设计 §0 样例 C 的落地实况）

```
[effectiveness-gate] FAIL E1: replay 标记存在（x1）但锚不可解析（示例 <无 path:line>：文件不存在或行号越界）；133.3⑤ 函数定义无调用点不构成起效证据
[effectiveness-gate] WARN 133.3 ①指针计数: VC-2 vcs[].criterion 命中不充分证据类：机器门 rc 行为四向：…
[effectiveness-gate] FAIL E2: 命中 VC 的 vcs[].command 仅由指针计数/纸面回放写入文档/不破坏 exit 0 类构成，无 --fixture/回放/调用点双命中形态的可执行回放命令（VC=5，强回放命令=0）
[effectiveness-gate] WARN 档：FAIL 未阻断（mode=warn，档位由 CLI 或 TASK_PLANNER_EFFECTIVENESS_ENFORCE 指定）
```

合规侧（selftest T2 实测）：`[effectiveness-gate] PASS: E1=PASS E2=PASS`，锚 `consumer.sh:2` 文件存在且行号在界、`vcs[].command` 含 `--fixture` 回放。

## 3. 审查命令与判据（C1–C5 照设计稿 §0；C6–C7 为 S5 接线与守护补充，全部实跑）

| # | 命令 | 预期 | 实测输出（关键行） |
|---|---|---|---|
| C1 | `rg -nF 'scan_basic_logic' /mnt/data/dev/StoryLab/.zcode/skills/creation-sop/scripts/chain_integrity_check.py` | 命中 `:547` 定义 **且** `:628` 调用点（仅定义=正面反例） | `547:def scan_basic_logic(...)` + `628:"basic_logic": scan_basic_logic(root, items, a.basic_logic_fixture),`；rc=0 |
| C2 | `python3 -m json.tool $P/plan-state.json >/dev/null && python3 -I -c 'import json,sys;d=json.load(open(sys.argv[1]));print([v["id"] for v in d["vcs"]])' $P/plan-state.json` | 扫描面 `vcs[].criterion/command`、`goals[].verify` 可读 | `['VC-1', 'VC-2', 'VC-3', 'VC-4', 'VC-5']`；rc=0 |
| C3 | `bash $WT/skills/task-planner/scripts/check-effectiveness.sh $P --only E1` | 判例形态 rc=1；补齐 replay 锚后 rc=0 | `FAIL E1: replay 标记存在（x1）但锚不可解析…133.3⑤`；rc=1 |
| C4 | `TASK_PLANNER_EFFECTIVENESS_ENFORCE=warn bash $WT/skills/task-planner/scripts/check-effectiveness.sh $P` | FAIL 不阻断只 WARN | E1 FAIL + 4× `WARN 133.3 …` + `FAIL E2 …` + `WARN 档：FAIL 未阻断`；rc=0 |
| C5 | `rg -nF '[effectiveness:N/A]' $P/findings.md` | 豁免登记与 `.exempt` 标志双锚 | `9:- 机器门 …findings [effectiveness:N/A]）+档位 env …`；rc=0——**该行为散文引用不是行首登记**，故本计划不获豁免 |
| C6 | `grep -n 'EFFECTIVENESS GATE' $WT/skills/task-planner/scripts/check-complete.sh` | 命中新段且位于尾部汇合点前 | `197:# [2026-12-06 task-effectiveness-gate-20261206 S5] EFFECTIVENESS GATE（Rule 133）`；rc=0 |
| C7 | `bash $WT/skills/task-planner/scripts/run-selftests.sh --fresh --only effectiveness` | 可发现且 0 fail | `[run] selftest-effectiveness (rc=0 PASS=17 FAIL=0)`；`Total: 1 PASS=1 FAIL=0 (run=1 reused=0)`；rc=0 |

**PASS 标准**：C1/C2 读出真实消费面与扫描面；C3 rc=1（活体 FAIL 形态）；C4 rc=0 且含 WARN 档行；C5 只见散文引用（不构成豁免）；C6 命中接线段；C7 全绿。C3/C4/C5 的输出快照随活跃计划 `$P` 更新而变，比对时以**判据形态**（FAIL/WARN 行 + rc）为准，不逐字比对长文本。

## 4. 原始实测输出（C1–C7，本次真实执行，未虚构）

```text
===== C1 =====
547:def scan_basic_logic(root: Path, items: list, fixture: str | None = None) -> dict:
628:        "basic_logic": scan_basic_logic(root, items, a.basic_logic_fixture),
rc=0
===== C2 =====
['VC-1', 'VC-2', 'VC-3', 'VC-4', 'VC-5']
rc=0
===== C3 =====
[effectiveness-gate] FAIL E1: replay 标记存在（x1）但锚不可解析（示例 <无 path:line>：文件不存在或行号越界）；133.3⑤ 函数定义无调用点不构成起效证据
rc=1
===== C4 =====
[effectiveness-gate] FAIL E1: replay 标记存在（x1）但锚不可解析（示例 <无 path:line>：文件不存在或行号越界）；133.3⑤ 函数定义无调用点不构成起效证据
[effectiveness-gate] WARN 133.3 ①指针计数: VC-1 vcs[].command 命中不充分证据类：test "$(grep -cE '^#### Rule 133' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261
[effectiveness-gate] WARN 133.3 ①指针计数: VC-2 vcs[].criterion 命中不充分证据类：机器门 rc 行为四向：判例形态夹具（指针计数判据+纸面回放）rc=1 且输出点名不充分证据类；合规形态夹具 rc=0；豁免双锚齐 rc=0 缺一 rc=1；warn/off 档位 rc=0；SPEC-2 独立门不挂 F
[effectiveness-gate] FAIL E2: 命中 VC 的 vcs[].command 仅由指针计数/纸面回放写入文档/不破坏 exit 0 类构成，无 --fixture/回放/调用点双命中形态的可执行回放命令（VC=5，强回放命令=0）
[effectiveness-gate] WARN 档：FAIL 未阻断（mode=warn，档位由 CLI 或 TASK_PLANNER_EFFECTIVENESS_ENFORCE 指定）
rc=0
===== C5 =====
9:- 机器门 scripts/check-effectiveness.sh：扫描 plan-state 声明生效面（goals.verify/requirements.text/vcs.criterion+command+evidence 五列），三要件判据（生效声明/可回放命令/时点证据锚 [effectiveness:replay]）+不充分证据类检测（指针计数/文档结构完备/纸面推演/无破坏即生效 显式 FAIL）+生效声明开放词表（默认+项目侧可扩展）+豁免通道（双锚=标志文件+findings [effectiveness:N/A]）+档位 env TASK_PLANNER_EFFECTIVENESS_ENFORCE 默认 enforce
rc=0
===== C6 =====
197:# [2026-12-06 task-effectiveness-gate-20261206 S5] EFFECTIVENESS GATE（Rule 133）
rc=0
===== C7 =====
[run]    selftest-effectiveness (rc=0 PASS=17 FAIL=0)
Total: 1 PASS=1 FAIL=0 (run=1 reused=0)
rc=0
```

## 5. 已知边界（审查时必须知道，避免误判）

- **C4 的长行被门本体按 `${_text:0:110}` 截断**，上表/上块保留截断实况，属门输出设计非采集缺失；判据是 `133.3 <类名>` 前缀与 rc，不依赖完整文本。
- **本计划是活体 FAIL 形态**：`findings.md:9` 虽含 `[effectiveness:replay]` / `[effectiveness:N/A]` 字面，但一是无 `path:line` 可解析锚、二是散文引用不在行首，故 E1 FAIL 且不获豁免。补齐时点证据须落**行首** `[effectiveness:replay] <消费面 path:line>; 判例形态 FAIL / 合规形态 PASS; <命令>`，与 `.research-budget-side/<sid>.exempt`（理由≥10字）双锚互补。
- **`--only` 现状**：已修复（2026-12-06 S6 修）——门 rc 现只由 --only 所指定子检查决定，与 Usage「另一子检查的 FAIL 不影响 rc」契约一致；T12–T15 判别夹具实测 rc 隔离（原 S4 缺陷已在 selftest 头注与门 ：419 段留修注）。
- **`selftest-registry.sh` 存量漂移**：T02 报 `selftest-format-contract.sh` / `selftest-gitbaseline-ledger.sh` 未登记（S1/S2 遗留，非本任务范围）；本任务新增行已登记，T03/T04/T05 PASS。`--only effectiveness` 发现与全绿不受该存量漂移影响。
- **部署位形态未在本目录实测**：本目录只做源码侧审查；薄壳/全量部署位抽跑属实现期后续项（设计 §6③），禁据本文件声称部署位已验证。

## 6. 后期审查流程（固定动作）

1. 按 §1 逐项打开实物，确认接线段位于既有门段之后、`cc-final-gates.sh` 之前，且既有门段零改动（`git diff` 只增不删）。
2. 跑 §3 C1–C7，逐条比对判据形态与 rc；C3 必须 rc=1、C4 必须 rc=0 且含 WARN 档、C7 必须 0 fail。
3. 任何 Rule 133 条款/门/接线/守护改动后，重跑 C1–C7 + `bash skills/task-planner/scripts/selftest-effectiveness.sh`；判例形态 FAIL 若翻 PASS（或合规形态 PASS 翻 FAIL）即视为回归。
