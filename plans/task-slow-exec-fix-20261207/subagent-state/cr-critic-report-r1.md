# CR Critic Report — worktree-gate 批次1 修复（bb27154e + 3e4c84c3）

- 审查对象: `wt/task-slow-exec-fix-20261207` @ `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-slow-exec-fix-20261207`
- 交付 commit: `bb27154e`（主修复）+ `3e4c84c3`（chore 台账）
- 改动文件: `skills/task-planner/scripts/check-worktree-required.sh`、`skills/task-planner/scripts/check-worktree-gate.sh`
- 审查维度: a 语义等价 / b 缓存正确性 / c 拒绝建树 / d 回归风险 / e 通用性 / f 其他
- 方法: 只读审查 + 实测重放（旧版 `git show bb27154e^` 对照、缺 sha1sum 模拟、git-ignore 状态翻转、VC1/VC2/VC3 重放、两 selftest + hook-latency）
- 总计: 8 条发现（MAJOR 1 / MINOR 4 / NIT 3），0 BLOCKER
- **最终裁决: REJECTED**（1 条 MAJOR 未解决：缺 `sha1sum` 平台上判定器 `set -e` 早退 → gate 静默 fail-open，全门失效）

---

## 逐维度结论

### a) 判定语义零变化验证 — PASS（Linux 上）
把改前版 `git show bb27154e^:...required.sh` 与改后版做成等价矩阵（每例清 TMPDIR 强制重算），12 例全部 SAME：

| 用例 | old | new | 结论 |
|---|---|---|---|
| plans 账本 / tmp 账本 / authority | EXEMPT | EXEMPT | SAME |
| skills/** · AGENTS.md · settings.json | REQUIRED protected | 同 | SAME |
| 未知扩展名 | REQUIRED unclassified | 同 | SAME |
| 过程文档 1 行 / 交付文档多行 / 多文件 | EXEMPT / REQUIRED delivery / REQUIRED multi-file | 同 | SAME |
| worktree 内 relative / 绝对 skills 路径 | SATISFIED | SATISFIED | SAME |
| `.planning/x/task_plan.md`（3 行） | REQUIRED delivery | **EXEMPT** | 预期内的唯一差异（修复目标） |

- `_judge` 内 5 处 `exit 0`→`return 0` 后，主流程 `exit "$_judge_rc"` 等价原 `exit 0`（`_judge_rc` 恒 0）。
- **caveat**：等价仅在「平台有 `sha1sum`/`cut`」时成立；缺 `sha1sum` 时整段判定不产出（见 [M-1]，属 b/f 维度）。

### b) 缓存正确性 — 大体正确，2 处缺陷
- 键稳定性：同参数二次调用命中（实测 110ms→50ms，同输出）。
- 失效正确性：`touch` 目标 → mtime 变 → 重算；`--lines` 变化 → 新键重算；`$0` mtime 进键，脚本升级失效。均实测符合。
- 原子写 tmp+mv、TTL 300s、目录不可写时跳过缓存：符合。
- **缺陷 1（MAJOR, [M-1]）**：键计算 `| sha1sum | cut` 在 `set -euo pipefail` 下，`sha1sum` 缺失会令整个脚本 rc=127 早退（空输出），**不是**「缓存跳过」而是「判定丢失」——违反缓存层宣称的 fail-open「不影响判定语义」。
- **缺陷 2（MINOR, [m-1]）**：键不含 git 状态（`check-ignore` / linked-worktree 归属），TTL 内判定可陈旧。实测：目标文件先被 gitignore（EXEMPT 入缓存）→ 取消 ignore（应 REQUIRED）→ TTL 内仍返回缓存 EXEMPT（清缓存后才 REQUIRED）。方向属 fail-open（放行），窗口 300s。
- **缺陷 3（NIT, [n-1]）**：`_judge_out="$(_judge)"; _judge_rc=$?` —— 若 `_judge` 或其内命令在 `set -e` 下非零，第二句永不执行，捕获 rc 的意图失效（当前无害，因 `_judge` 恒 return 0，但构造脆弱）。

### c) 拒绝建树 + 两条正路 — PASS（VC2 实测全过）
夹具=git 仓、含 `plans/`、未注册 sid `sessdeadbeef9999`：
- 无 `--plan-dir`：**rc=2，worktree 数量 1→1 不变**，stderr 含「拒绝按 mtime/时间戳推测任务建树（先 init 计划或显式指定 --plan-dir）」+ 真实仓库路径的 `git -C <repo> worktree add ...` 命令。
- 显式 `--plan-dir`：rc=2 + 自动建树（worktree 1→2，含 `已自动补全 worktree`）。正路完好。
- 已注册 `active_plan`（`deadbeef.active_plan`→`task-reg`）：解析成功、命中该树。正路完好。
- `_prompt_fallback` 第 4 参=repo 非空 → 文案进入「已解析好真实路径」分支，行为正确。`return` 在 `_prompt_fallback` 内 `exit 2` 之后不可达但无害。

### d) 回归风险 — 基本无回归，测试覆盖有缺口
- `check-scope.sh` 委托 gate（`--cwd "$ROOT" --sid "${TASK_PLANNER_SID:-}"`，不传 `--plan-dir`，走 pointer）——与新版一致；`check-scope.sh` 内无 `ls -t` 回退（与 gate 注释声明一致）。
- `zcode-pretooluse.sh:184-190` 传 `--sid`，不传 `--plan-dir`——依赖 active_plan 指针，符合新版。
- **保留并行 mtime 启发式（NIT, [n-2]）**：`zcode-pretooluse.sh:451` 仍有 `ls -t "$CWD"/plans/*/task_plan.md`（用途=Rule 23 并发冲突提示，非 gate 归属），本次删 gate mtime 回退后，该「mtime 最新=当前任务」假设在别处仍存续，是口径一致性的残留面（非本次回归）。
- **测试覆盖缺口（MINOR, [m-2]）**：`selftest-worktree-required.sh` 无 `.planning/` 豁免用例；`selftest-worktree-gate.sh` 无「未注册 sid + 无 --plan-dir → rc=2 不建树」用例（即 VC2 核心行为）。两处正是本次修复的行为，却无守护断言，未来易被静默回退。
- 两 selftest + hook-latency 实测全绿（14/0、18/0、9/0）。

### e) 通用性 — 可接受，但有两点可议
- `.planning/` 是字面目录名，与既有 `plans/` 字面约定同构；非「本判例 task-id 特化」，可推广到任意项目使用 planning-with-files 的工作记忆目录。不构成 Rule 2.6 意义上的单一案例特化。
- **[m-3] `.planning` 豁免不分扩展名**：LEDGER 判定在 IMPL 之前短路，故 `.planning/foo.sh`/`.planning/x.py` 也会 EXEMPT，而判例问题只涉及 `.md` 工作记忆。豁免面比修复理由（仅 .md）宽。与 `plans/` 既有行为一致，故列 MINOR/QUESTION 而非 MAJOR。

### f) 其他
- **[m-4] VC1 验收命令自相矛盾（MINOR）**：计划 VC1 写「`--paths /tmp/fake-doc.md 输出含 REQUIRED`」，但 `/tmp/*` 在脚本内是 LEDGER→EXEMPT。实测该字面命令输出 `EXEMPT`，**按 VC1 原文无法通过**。非 /.planning 的回归对照须改用非 `/tmp`、非项目 tmp 的普通目录（如 `<repo>/docs/fake-doc.md`，实测 REQUIRED）。这是验收证据缺陷，需修正 VC1 命令。
- **[m-5] chore commit 污染无关任务台账（MINOR）**：`3e4c84c3` 把 2 行 `ledger-worktree.jsonl` 写入 `plans/task-wtg-autoprovision-20261204/`（**另一个旧任务**），事件 `sid=sess89046d41...`、`path=/mnt/data/dev/fake-delivery-doc.md`，ts=`2026-12-06T17:05:39Z` 早于修复 commit（17:09:32Z）——即这是**修复前旧代码（mtime 回退）**的误归属产物被提交进旧任务台账。既污染他人台账，也不构成修复有效性的证据（跑的是旧逻辑）。建议移出/不提交运行时台账。
- **[n-3] 无变化提示文案误导（NIT）**：LEDGER 类（`plans/`、`.planning/`、`/tmp`）最终落到 `echo "EXEMPT trivial: process doc <=2 lines (lines=${LINES})"`，例如 `.planning` 3 行会打印「<=2 lines (lines=3)」自相矛盾。分类 EXEMPT 正确，文案误导（修复前既有，`.planning` 使其更易显形）。
- **[n-4] 缓存目录可预测（NIT）**：`${TMPDIR:-/tmp}/task-planner-required-cache` 为共享可预测路径、无 per-user 子目录；多用户 `/tmp` 场景存在预先占位投毒面（读到伪造 `.out/.rc` 可强指定判定）。`mkdir` 默认 umask 后非全局可写，风险低，列 NIT。

---

## 发现清单（按严重度）

### MAJOR
**[M-1] MAJOR — 缺 `sha1sum` 平台判定器 `set -e` 早退，gate 静默 fail-open（全门失效）**
- 位置: `skills/task-planner/scripts/check-worktree-required.sh:185`
- 原文: `_rc_key="$({ printf '%s' "v1|$PATHS_CSV|..." ; } | sha1sum 2>/dev/null | cut -d' ' -f1)"`
- 原因: `set -euo pipefail` 下该 `$()` 管道失败即整脚本退出；`sha1sum` 在 macOS/BSD 缺失（仓库多处已用 `shasum`/`cksum` 兜底，如 `probe-channel.sh:278`、`cite-source.sh:136`，证明 macOS 属目标平台），脚本返回 rc=127 且**零输出**；gate 侧 `_out="$(bash "$REQUIRED_CHECK" ... || true)"` 得空串 → `case` 落 `*) continue` → 放行。等于在 macOS 上 worktree 全门静默放行。
- 实测: PATH 去掉 `sha1sum` 后 `bash check-worktree-required.sh --paths ...` → `rc=127` 空输出；端到端 gate（protect skills 写）WITH sha1sum→`rc=2` BLOCK，WITHOUT sha1sum→`rc=0` 放行。
- 修法建议: 键计算包 `|| true` 且空键即视为「无缓存」继续正常 `_judge`；或按 shasum/cksum 回退（对齐 `probe-channel.sh` 既有范式）。核心：缓存层任何失败必须回落到正常判定，绝不可让判定本身消失。
- 附带违反: 与 commit 声明的「缓存读写失败一律静默跳过…不影响判定语义」及全局 R6（禁止静默降级）矛盾。
- 置信度: HIGH

### MINOR
**[m-1] MINOR — 缓存键不含 git 状态，TTL 内判定可陈旧（fail-open 方向）**
- 位置: `check-worktree-required.sh:185`（键组成）+ `:131`（check-ignore）
- 原文: `_rc_key="$({ printf '%s' "v1|$PATHS_CSV|$DELIVERY|$LINES|$ROOT|${CWD:-}|${_rc_targets_state}|..."`
- 原因: 判定依赖 `git check-ignore` 与 linked-worktree 归属，二者不入键、目标 mtime/size 不随 `.gitignore` 变化 → 300s 内可返回陈旧 EXEMPT。
- 实测: 目标先被 gitignore（EXEMPT 入缓存）→ 取消 ignore（应 REQUIRED）→ 立即调用仍 `EXEMPT`；清缓存后 `REQUIRED`。方向=放行。
- 置信度: HIGH

**[m-2] MINOR — 缺少 `.planning` 豁免与 VC2 拒绝建树的行为回归用例**
- 位置: `skills/task-planner/scripts/selftest-worktree-required.sh:103-140`（W-P 段无 `.planning` 例）、`skills/task-planner/scripts/selftest-worktree-gate.sh:125-179`（N 段无「未注册 sid 不建树」例）
- 原文: `out="$(bash "$CHECK" --paths "$FIX_ROOT/plans/task-x/progress.md" ...`（仅覆盖 plans，无 .planning）
- 原因: 本次两项核心行为无 selftest 守护，未来改动可静默回退而不 FAIL。
- 置信度: HIGH

**[m-3] MINOR — `.planning` 豁免不分扩展名，面比修复理由宽**
- 位置: `check-worktree-required.sh:124`
- 原文: `*/plans/*|*/authority/*|*/.planning/*) printf 'LEDGER %s\n' "$abs"; return 0 ;;`
- 原因: LEDGER 在 IMPL 判定前短路，`.planning/*.sh|*.py` 亦 EXEMPT；判例问题仅 `.md` 工作记忆。与 `plans/` 既有约定同构，属可接受的一致性取舍，但超出「仅 .md」的表述。
- 置信度: MEDIUM

**[m-4] MINOR — 计划 VC1 验收命令自相矛盾，按原文无法通过**
- 位置: `plans/task-slow-exec-fix-20261207/task_plan.md:92`
- 原文: `--paths /tmp/fake-doc.md 输出含 REQUIRED`
- 原因: `/tmp/*` 在判定器内为 LEDGER→EXEMPT（`:127`）。实测该字面命令输出 EXEMPT。回归对照须换非 `/tmp` 路径（实测 `<repo>/docs/fake-doc.md`+lines 3 → REQUIRED）。
- 置信度: HIGH

**[m-5] MINOR — chore commit 将修复前旧逻辑的误归属台账提交进无关旧任务**
- 位置: `plans/task-wtg-autoprovision-20261204/ledger-worktree.jsonl`（`3e4c84c3` 新增 2 行）
- 原文: `{"ts":"2026-12-06T17:05:39Z","event":"blocked",...,"class":"delivery doc path /mnt/data/dev/fake-delivery-doc.md",...,"sid":"sess89046d41b1a94e2683118c63024bb51a"}`
- 原因: ts 早于修复 commit；该 sid 指针当时已指向 task-slow-exec-fix，记录却落到 task-wtg-autoprovision-20261204 → 只能是旧代码 mtime 回退所致。属污染他人台账、且非修复有效性证据。建议移出/不提交运行时台账。
- 置信度: MEDIUM

### NIT
**[n-1] NIT — `_judge_out=$(...); _judge_rc=$?` 在 set -e 下捕获意图脆弱**
- 位置: `check-worktree-required.sh:252`
- 原文: `_judge_out="$(_judge)"; _judge_rc=$?`
- 原因: 若 `_judge` 非零，`set -e` 使第二句不执行，rc 捕获失效（当前 `_judge` 恒 return 0，无害）。置信度 MEDIUM。

**[n-2] NIT — 并行 mtime 启发式残留在 pretooluse（非本次回归）**
- 位置: `skills/task-planner/scripts/zcode-pretooluse.sh:451`
- 原文: `plan="$(ls -t "$CWD"/plans/*/task_plan.md 2>/dev/null | head -1)"`
- 原因: gate 已删 mtime 回退，但 Rule 23 冲突探测仍用「mtime 最新=当前任务」假设；口径一致性残留（用途不同，未破坏本次修复）。置信度 MEDIUM。

**[n-3] NIT — 最终 EXEMPT 文案对 LEDGER 路径误导**
- 位置: `check-worktree-required.sh:248`
- 原文: `echo "EXEMPT trivial: process doc <=2 lines (lines=${LINES})"`
- 原因: `.planning`/`plans`/`/tmp` 的 3 行文件会打印「<=2 lines (lines=3)」自相矛盾；分类正确、文案误导。置信度 HIGH。

**[n-4] NIT — 缓存目录可预测，多用户 /tmp 存在占位投毒面**
- 位置: `check-worktree-required.sh:172`
- 原文: `_rc_dir="${TMPDIR:-/tmp}/task-planner-required-cache"`
- 原因: 共享可预测路径、无 per-user 子目录；预占可强指定读到伪造判定。风险低。置信度 LOW。

---

## 负结果 / 已排除
- 语义等价矩阵 12 例中，除 `.planning`（预期）外 11 例 old==new，**未发现**非预期语义漂移。
- `_judge` 五处 `return 0`→主流程 `exit $_judge_rc`：逐条核对，等价原 `exit 0`，**未发现**退出码差异。
- VC2：拒绝建树（rc=2 且不建树）、显式 `--plan-dir`、已注册 active_plan 两正路，**均通过**，未发现破坏。
- 调用方 `check-scope.sh`（无独立 `ls -t`）、`zcode-pretooluse.sh`（传 sid 不传 plan-dir）**未发现**依赖已删 mtime 回退而失效。
- 原子写、TTL 边界、缓存目录不可写：核查/实测**未发现**问题。
- 不计入发现（已排除为测试假象）：`$HOME/.cache` 下夹具在 `--root $HOME` 时被 `.cache/*` LEDGER 豁免而误判放行——属夹具选址问题，非脚本缺陷。

## 验证摘要
总发现 8（MAJOR 1 / MINOR 4 / NIT 3）；已用实测复现 M-1、m-1、m-4、n-3，用 git 证据确认 m-5，用 diff/Read 确认 m-2、m-3、n-1、n-2、n-4；通过率 8/8（100%）。M-1 以「缺 sha1sum → rc=127 空输出 + 端到端 gate rc=0」双重实测锚定。

## 证据命令（实际执行）
- `bash -n` 两脚本 → rc=0
- `bash skills/task-planner/scripts/selftest-worktree-required.sh` → Total 14 PASS=14 FAIL=0
- `bash skills/task-planner/scripts/selftest-worktree-gate.sh` → Total 18 PASS=18 FAIL=0
- `bash skills/task-planner/scripts/selftest-hook-latency.sh` → PASS=9 FAIL=0
- old(`git show bb27154e^`) vs new 等价矩阵 12 例 → 11 SAME + `.planning` 预期 DIFF
- 缓存：110ms→50ms 命中；touch→重算；lines 变→重算
- git-ignore 翻转：TTL 内仍 EXEMPT（陈旧），清缓存→REQUIRED
- 缺 sha1sum：required rc=127 空输出；gate protect 写 rc=0（应 2）
- VC2：未注册 sid rc=2 且 worktree 1→1；--plan-dir rc=2 建树 1→2；active_plan rc=2 命中 task-reg
