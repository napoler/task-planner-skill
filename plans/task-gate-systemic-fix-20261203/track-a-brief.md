# 轨道 A 任务书 — 状态机必经点（条 1、条 2、I8、I12）

## 工作边界
- 工作树：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-gate-fix-20261203-a`（分支 `wt/task-gate-fix-20261203-a`，自 master `1ae39c59` 分叉）。只在此目录内读写。
- 禁止：任何 git 写操作（commit / reset / checkout / stash / switch / restore / clean）；触碰主仓 `/mnt/data/dev/task-planner-skill` 本体或其它工作树；改白名单外的文件。
- 可改文件（白名单，相对工作树根）：
  - `skills/task-planner/scripts/planctl.py`
  - `skills/task-planner/scripts/check-research-footing.sh`
  - `skills/task-planner/scripts/attest-plan.sh`
  - `skills/task-planner/scripts/selftest-planctl-chokepoints.sh`（新建）
  - `skills/task-planner/scripts/selftest-registry.tsv`（只在文件末尾追加登记行）
  - 其它 `skills/task-planner/scripts/selftest-*.sh`：仅当你的改动使其失败时，修其夹具（见"回归"）
  - `skills/task-discipline/references/critical-rules-discipline-part10.md`（仅 Rule 97.9.3 一条的接线说明）

## 为什么改
`planctl.py` 是计划的唯一写入口，它的状态迁移里：`phase-done` 有五道硬门（:2828-2914，正确范式）；`phase-start`（:2917-2936）、`vc-pass`（:2939-2954）、写 `outcome`（普通顶层字段，:560）都没有任何门。调研门 `check-research-footing.sh` 只在收尾总检查里被调用一次（`check-complete.sh:522`），查不过时补一条来源就能过。用户裁决：调研检查放在"写方案前 + 开工前"。收尾总检查在 ZCode 上不会自动触发，所以"写完成状态"必须和"跑过收尾检查"绑定。

## 任务

### A-1 `check-research-footing.sh` 新增 `--only`
- 新增参数 `--only <F1|F2|F4|F5|F6>`：只运行指定的一项，其它项不判定、不输出 FAIL。参数可出现在任意位置；不带该参数时行为与现在逐字节一致（向后兼容）。
- `--only F1` 时：F1 PASS/SKIP → rc=0；F1 FAIL → rc=1；输入错误 → rc=2。输出行保持现有 `[research-gate]` 前缀格式。

### A-2 `planctl.py`：调研门接到"写阶段拆分"和"开工"
- 新增内部函数（建议名 `_research_footing_gate(plan, doc, where)`）：以子进程运行 `bash <本脚本同目录>/check-research-footing.sh <plan_dir> --enforce --only F1`，stdin 置空，捕获输出。rc=1 → 把门的输出原样打到 stderr，再打一行 `[next]` 修法提示（先调研，再用 planctl add --section resources 写入至少一条可解析来源：http(s):// 或"绝对路径:行号"），返回 3。rc=0 → 返回 0。rc=2 → stderr 一行 WARN（门自身异常，放行），返回 0。
- 调用点（四处）：
  1. `cmd_add`：`args.section == "phases"` 时，在 `commit_state` 之前调用；返回 3 则不写入。
  2. `cmd_update`：`args.section == "phases"` 时同上。
  3. `cmd_set`：写入顶层字段 `phases`（整个数组）时同上。
  4. `cmd_phase_start`：若当前没有任何 phase 处于 `in_progress` 或 `complete`（即这是首次开工），调用同上；返回 3 则不翻状态。
- 门的工程面判定依赖 requirements/goals/phases 的文本；第 1–3 处要用"写入之后"的 doc 来判定（把待写条目先并入内存 doc 再调用）。
- 不新增任何环境变量开关；不给 mini/l0-lite 档加豁免（门自身的 legacy 截止 `created_at<2026-12-01` 保持不变）。

### A-3 `attest-plan.sh`：锁前调研门 + 跳过参数留痕
- 在写 `.plan-attestation` 之前、现有门链之后，调用 `check-research-footing.sh <plan_dir> --enforce --only F1`；rc=1 → 打印门输出并拒绝上锁（exit 1）。门脚本缺失 → WARN 放行（与同文件既有子门缺失的处理口径一致）。
- 八个 `--skip-*`（:51-58）任一被使用时，按第 A-7 节契约各记一行豁免账本（kind=SKIP，via=参数名）。`TASK_PLANNER_*_ENFORCE=off` 在本脚本内被读取并生效的分支，同样记一行（kind=DOWNGRADE，via=变量名=值）。

### A-4 `planctl.py`：写"完成"必须先过收尾检查
- `cmd_set` 写顶层字段 `outcome` 且新值 `result == "COMPLETE"` 时，在 `commit_state` 之前以子进程运行 `bash <本脚本同目录>/check-complete.sh <plan_dir>`（stdin 置空，捕获输出，模块常量超时 900 秒）。
  - rc=0 → 允许写入，并在同一次写入里把 `outcome.verified` 置为 `{"gate":"check-complete.sh","rc":0,"at":<ISO8601>,"state_sha256":<写入前 plan-state.json 的 sha256>}`。
  - rc≠0 → 把收尾检查输出的最后 40 行打到 stderr，再打 `[next]` 提示，返回 3，不写入。
- `set` 子命令新增可选参数 `--force-unverified`（默认 False）：带上它时 rc≠0 也允许写入，但 `outcome.verified` 置为 `{"gate":"check-complete.sh","rc":<rc>,"forced":true,"at":<ISO8601>}`，并按 A-7 契约记一行账本（kind=FORCE，via=`--force-unverified`）。
- `outcome` 的 schema（约 :560）需增加可选子字段 `verified`（对象），保证 `planctl validate` 通过；render（约 :3782-3787 输出 outcome 处）在 `verified.rc != 0` 或 `forced` 为真时追加一行 `verified: 未经终验（forced）`，在 rc=0 时追加 `verified: check-complete rc=0 @<at>`。
- 先确认 `check-complete.sh` 能以计划目录位置参数、非交互（stdin 空）方式运行，并且它在 `outcome` 未写时可 rc=0；若发现它必须先有 `outcome: COMPLETE` 才能通过（循环依赖），停下并在回报里说明原文依据，不要自行绕过。
- 不处理 BLOCKED / PARTIAL。

### A-5 I8：F4 适用性跟随 F1 的关键词判定
- 现状（:469-490）：`_f4_applicable = is_engineering or (f1_status == "FAIL") or (not _noneng_explicit)`——任务被关键词判为非工程面（未显式声明）时 F1 跳过，但 F4 仍按工程面网络配额判。
- 改为：F1 因关键词判非工程面而 SKIP 时，F4 也 SKIP，并打一行可见 WARN（`[research-gate] WARN F4 SKIP: 关键词判非工程面（未显式声明）`），同时按 A-7 记一行账本（kind=SKIP，via=`F4:keyword-non-engineering`）。显式声明工程面、或 F1 为 FAIL 时的行为不变。
- 受影响的既有自测（`selftest-research-sufficiency.sh` 等）按新口径更新断言，并在回报里列出改了哪些断言。

### A-6 I12：render 输出"全量终验"专用块
- 先读 `check-complete.sh:2857-2888`，弄清它接受的等价摘要（`plan-state goal_verdict.evidence/outcome`，含 `Total:` 且 FAIL=0）。
- 让 render 在 `goal_verdict` 非空时，在收尾段输出一个标题明确的块，逐字段输出 `goal_verdict` 的内容（让作者不必知道隐式格式）。只加不改既有渲染行。

### A-7 豁免账本调用契约（由轨道 C 实现账本库；你只调用）
```
# CLI（Python 调用方用 subprocess；账本库可能尚不存在——不存在时跳过且不得报错）
bash <scripts>/lib/waiver-log.sh record --plan-dir <计划目录> --gate <门脚本名> \
     --kind <SKIP|FORCE|DOWNGRADE|FAILOPEN|LEGACY> --via <触发方式> [--note <说明>]
# 语义：rc 恒为 0；永不阻断调用方。
# bash 调用方：
[ -f "$SCRIPT_DIR/lib/waiver-log.sh" ] && bash "$SCRIPT_DIR/lib/waiver-log.sh" record --plan-dir "$plan_dir" --gate check-research-footing.sh --kind SKIP --via "RESEARCH_FOOTING_SKIP=1" || true
```
- `check-research-footing.sh` 内需要记行的分支：`RESEARCH_FOOTING_SKIP=1`（:41）、`RESEARCH_FOOTING_FORCE_PLANS=1`（kind=FORCE）、legacy 截止 SKIP（kind=LEGACY）、A-5 的 F4 关键词 SKIP。

### A-8 自测 `selftest-planctl-chokepoints.sh`
行为级（真跑命令、断言 rc），夹具用临时目录里的最小 plan-state：
1. 工程面计划（requirements 文本含"接口"等关键词）、无 resources → `planctl add --section phases` rc=3，stderr 含 `[research-gate] FAIL F1`。
2. 同一计划先写入一条可解析 resource（`path:line` 指向夹具自身文件）→ 同命令 rc=0。
3. 无 resources 的工程面计划 → `phase-start` rc=3；有 resources → rc=0。
4. `check-research-footing.sh <dir> --only F1`：无 resources rc=1，有 resources rc=0；不带 `--only` 时输出与改动前一致（可用 master 版本的输出作对照，或断言关键行）。
5. `set --field outcome` 写 COMPLETE：把 `planctl.py` 复制到临时 scripts 目录，旁边放一个 rc=1 的桩 `check-complete.sh` → rc=3 且 outcome 未写；换 rc=0 的桩 → rc=0 且 `outcome.verified.rc == 0`。
6. 同 5，但带 `--force-unverified`、桩 rc=1 → rc=0 且 `outcome.verified.forced == true`。
7. `attest-plan.sh`：构造能通过其余门链的最小夹具有困难时，至少断言"脚本内存在对 `check-research-footing.sh ... --only F1` 的调用且位于写 `.plan-attestation` 之前"（静态断言），并在回报里如实标注该项为静态。

### 回归
- 动手前先在工作树里跑一遍与改动相关的自测取基线：`grep -l "planctl.py\|attest-plan.sh\|check-research-footing.sh" skills/task-planner/scripts/selftest-*.sh` 列出的全部脚本，逐个运行并记录 PASS/FAIL。
- 改完后再跑一遍；新增失败必须修到与基线一致。预计会有一批夹具（工程面关键词 + 走 attest 或 phase-start）因新门被拒：修法是给夹具补一条可解析 resource，或把夹具的 `created_at` 设为 2026-12-01 之前；禁止用新增环境变量绕过。
- `bash -n` 改过的 .sh；`python3 -m py_compile planctl.py`。

## 回报格式
- 每个任务（A-1…A-8）：改了哪些文件的哪些函数/分支，一行说明。
- 自测：`selftest-planctl-chokepoints.sh` 各断言的实际 rc；相关自测基线与改后对比（逐脚本）。
- 未能完成或发现规格有误的项：停下并写明原文依据（path:line + 原文），不要自行变通。
- `git -C <工作树> status --short` 与 `git -C <工作树> diff --stat` 的输出。
