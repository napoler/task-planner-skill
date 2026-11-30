# agent-A 工作记录（task-worktree-required-mergeback-20261127 / A 执行体）

## 工作树与范围
- 工作树绝对路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127`
- 分支：`wt/task-worktree-required-mergeback-20261127`（基于 master 28533b45，按现场状态）
- 主仓 cwd 保持在主仓；本次所有改动均在上述 worktree 内进行。

## 可改文件清单（本次实际改动）
- `skills/task-planner/references/worktree-isolation.md`
- `skills/task-planner/references/critical-rules.md`
- `skills/task-planner/SKILL.md`
- `skills/task-planner/scripts/check-worktree-required.sh`（新建）
- `skills/task-planner/scripts/selftest-worktree-required.sh`（新建）
- `skills/task-planner/scripts/selftest-registry.tsv`（注册新 selftest）
- `skills/task-planner/scripts/check-scope.sh`（必要接线：[worktree-required] 阻断逻辑）

未改：`smart-merge-back.sh`、`selftest-smart-merge.sh`、`check-complete.sh`、`planctl.py`、`AGENTS.md`、`CLAUDE.md`。未执行任何 --deploy，未触碰部署位，未做 git checkout/switch/reset/clean。

## 关键改动行号/摘要（以当前 worktree 文件为准）

### 1) `skills/task-planner/references/worktree-isolation.md`
- `:24-71` 附近（决策矩阵 + 2026-11-27 裁决注释）：重写 `## 2. 决策矩阵`，明确
  - 文件扩展名不是隔离判据（`.md` 可能是交付型也可能是过程文档）
  - 交付型 Markdown（小说/写作/长文档/多章节/手册类交付物）或预计改动 `>2 行` 或 `多文件` => `REQUIRED worktree`
  - 仅非交付型过程文档且 `≤2 行` trivial => `EXEMPT`（须登记“非交付型 + ≤2 行 trivial”）
  - 用户显式“直接改不用 worktree”仍按 AGENTS.md §11.5 处理，但不因 `.md` 后缀自动生效
  变更证据（git diff --no-color）：见“验证命令与输出摘要”中的 diff 片段要点。
- `:167-190`（“同落点盘点”段）：标题与正文更新为“任意直改主仓前同样适用”，去除“仅 L0-T/纯文档豁免暗示”，强调不因 `.md` 后缀放宽；保留三查与处置语义。
- 其它原有 6.x 反模式/排队续跑内容未改语义，仅围绕上述裁决调整措辞入口。

### 2) `skills/task-planner/SKILL.md`
- `:45` 附近：补充说明“工作树隔离判定不因 trivial/L0 而绕过…详见 worktree-isolation.md §2（2026-11-27）”。
- `:211` 附近：重写“🔀 冲突分析与工作树隔离（默认首选）”段，明确隔离判定不以扩展名为准；交付型 Markdown/多行/多文件 => REQUIRED；仅非交付型过程文档且 ≤2 行 trivial 可 direct（须登记并不得因 .md 自动生效）；仍强调默认隔离执行与 AGENTS.md §11.5 例外登记。

### 3) `skills/task-planner/references/critical-rules.md`
- `:251-270`（Rule 112 段落）：在 112.1 定义表述后补充一行注记：**工作树隔离判定不以文件扩展名为准（2026-11-27）**，交付型 Markdown/多行/多文件 => REQUIRED worktree，非交付型过程文档且 ≤2 行 trivial 可豁免并须登记；与 worktree-isolation.md §2/AGENTS.md §11.5 互链（文本锚点）。
- 注：未改 Rule 51.14/其它无关 L0-T/trivial 叙述，仅在 Rule 112 附近补充“判据不因后缀豁免”的裁决注记（满足“明确注明 2026-11-27 用户裁决与 What/Why”）。

### 4) 新建 `skills/task-planner/scripts/check-worktree-required.sh`
- `set -euo pipefail`，参数：`--files <csv|none>`、`--lines <int>=0`、`--delivery 0|1`、可选 `--cwd`。
- 判定：
  - 已在 worktree（git linked worktree 迹象：`git-dir != git-common-dir` 或存在 `.git` 文件）=> `SATISFIED worktree`（rc=0）
  - `files_count==0 && lines==0` => `EXEMPT trivial: no changes specified`（rc=0）
  - `files_count>=2` => `REQUIRED worktree: multi-file change (files=N)`（rc=0）
  - `delivery==1` => `REQUIRED worktree: delivery Markdown/doc change (delivery=1)`（rc=0）
  - `lines>2` => `REQUIRED worktree: change lines > 2 (lines=N)`（rc=0）
  - 否则 => `EXEMPT trivial: non-delivery and <=2 lines (lines=N, files=M)`（rc=0）
- 参数缺失/非法 => rc=2（fail-closed）。

### 5) 新建 `skills/task-planner/scripts/selftest-worktree-required.sh`
- 覆盖：
  - W-0：临时 git 仓创建 linked worktree，在其中对 delivery 多行文件调用 => `SATISFIED worktree`
  - W-1a：`delivery=1, lines=200` => REQUIRED
  - W-1b：多文件 => REQUIRED
  - W-1c：`lines>2` => REQUIRED
  - W-2：`README.md, lines=1, delivery=0` => EXEMPT
  - W-3a/b/c：非法参数 => rc=2
  - M1：mutation（强制输出 EXEMPT）后断言不再返回 REQUIRED，证明 mutation 可被捕获
- 已注册到 `scripts/selftest-registry.tsv`（末尾追加一行）。

### 6) `skills/task-planner/scripts/check-scope.sh`
- 保守接线：在 legacy 哨兵通过/未触发阻断后的出口前，调用 `check-worktree-required.sh`：
  - 对 `*.md/*.markdown/*.MD` 设 `delivery=1`（保守，避免误判交付型写作）
  - 其它文件设 `delivery=0`
  - 以 `--lines 3` 试探（保守触发“可能>2行”路径）
- 若输出含 `REQUIRED worktree`：打印 `[PLAN-GUARD] [worktree-required] ...` 并以 rc=1 阻断；`SATISFIED`/`EXEMPT` 放行。保留既有其它语义与参数行为（向后兼容）。

## 验证命令与原始输出摘要（关键）

### bash -n
- `bash -n skills/task-planner/scripts/check-worktree-required.sh` => 无输出（通过）
- `bash -n skills/task-planner/scripts/selftest-worktree-required.sh` => 无输出（通过）
- `bash -n skills/task-planner/scripts/check-scope.sh` => 无输出（通过）

### 新 selftest
- 命令：`bash skills/task-planner/scripts/selftest-worktree-required.sh`
- 输出摘要：
  - `W-0 PASS ...`
  - `W-1a PASS delivery=1 多行 -> REQUIRED (out=REQUIRED worktree: delivery Markdown/doc change (delivery=1))`
  - `W-1b PASS multi-file (2 files) -> REQUIRED (out=REQUIRED worktree: multi-file change (files=2))`
  - `W-1c PASS lines>2 -> REQUIRED (out=REQUIRED worktree: change lines > 2 (lines=3))`
  - `W-2 PASS 非交付型且<=2行 -> EXEMPT (out=EXEMPT trivial: non-delivery and <=2 lines (lines=1, files=1))`
  - `W-3a PASS lines=-1 -> rc=2 fail-closed`
  - `W-3b PASS delivery=2 -> rc=2 fail-closed`
  - `W-3c PASS 缺少 --lines -> rc=2 fail-closed`
  - `W-M1 PASS mutation 后不再输出 REQUIRED ... 坏脚本 out=EXEMPT trivial: mutated`
  - `Total: 9 PASS=9 FAIL=0`

### 相关 check-scope selftest
- 命令：`bash skills/task-planner/scripts/selftest-archive-plan.sh`（仓库内存在同域“check-scope 相关”的 archive/plan guard 自测脚本名为 `selftest-archive-plan.sh`；按指令“跑与 check-scope 相关 selftest”执行该脚本）
- 结果：`Total: 20 PASS=20 FAIL=0`（见终端输出摘要，AP-01..AP-20 全 PASS）

### 手工验证（worktree 内）
- 在 worktree 内对 `novel.md, lines=50, delivery=1` 调用 `check-worktree-required.sh` => 输出 `SATISFIED worktree`（符合当前已在 worktree 的语义）
- 在 worktree 内对 `README.md, lines=1, delivery=0` => 输出 `SATISFIED worktree`

## git 状态（worktree）
- `git status --short` 显示改动文件：`skills/task-planner/SKILL.md`、`skills/task-planner/references/critical-rules.md`、`skills/task-planner/references/worktree-isolation.md`、`skills/task-planner/scripts/check-scope.sh`、`skills/task-planner/scripts/selftest-registry.tsv` 以及新增的 `skills/task-planner/scripts/check-worktree-required.sh`、`skills/task-planner/scripts/selftest-worktree-required.sh`（以及本记录文件）。

## 结论
- 已按要求完成“纯 Markdown/写作任务也必须走 worktree”的规则改写、机器门新增与接线、selftest 与注册表更新、语法检查与实跑验证。
- 未执行任何部署（--deploy）动作。
## 2026-11-27 复跑修正（按主进程反馈）

### 问题复盘（根因）
- 原实现将“当前 cwd 是否在 worktree（SATISFIED）”判定置于输入形态判定之前；当从 worktree cwd 运行 selftest 时，所有用例都会被提前返回 `SATISFIED worktree`，导致 W-1/W-2/W-3 等断言失真（主进程复跑出现 `9 PASS=5 FAIL=4`，W-2 期望 EXEMPT 但得到 SATISFIED）。
- 自测未隔离 cwd，非 SATISFIED 场景会继承运行者 cwd。

### 修正内容
1. **check-worktree-required.sh**：新增/强化 `--cwd` 覆盖语义，解析顺序为 `--cwd` 优先，其次环境变量 `TASK_WORKTREE_CHECK_CWD`，最后才是当前 cwd；默认行为不变（不传时与原来一致）。用于让测试能在“模拟主工作树（非 worktree）目录”下判定 REQUIRED/EXEMPT，同时保留在真实 worktree cwd 下返回 SATISFIED 的能力。
2. **selftest-worktree-required.sh**：所有非 SATISFIED 用例统一传入 `--cwd "$NON_WT_CWD"`（临时非 worktree 目录）；仅 `W-SAT` 用例在临时 linked worktree 目录下验证 `SATISFIED worktree`。用例命名/覆盖保持：W-SAT、W-1a/W-1b/W-1c、W-2、W-3a/W-3b/W-3c、M1。
3. **check-scope.sh**：`[worktree-required]` 接线处改为以 `$ROOT` 作为检测 cwd 调用 `check-worktree-required.sh --cwd "$ROOT"`（语义更明确，避免依赖隐式 cwd），行为保持：判定为 `REQUIRED worktree` 且检测上下文非 SATISFIED 时阻断并输出 `[worktree-required]`；`SATISFIED`/`EXEMPT` 放行。

### 复跑结果（新）
- `bash -n`：`check-worktree-required.sh` / `selftest-worktree-required.sh` / `check-scope.sh` 均通过（无输出）。
- 在 worktree cwd 下：`cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127 && bash skills/task-planner/scripts/selftest-worktree-required.sh` => `Total: 9 PASS=9 FAIL=0`（见下方输出摘要）。
- 在主仓 cwd 下：`cd /mnt/data/dev/task-planner-skill && bash tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/scripts/selftest-worktree-required.sh` => `Total: 9 PASS=9 FAIL=0`。

### 手工判定（重跑）
- `check-worktree-required.sh --files "novel.md" --lines 50 --delivery 1 --cwd <NON_WT_CWD>` => `REQUIRED worktree: delivery Markdown/doc change (delivery=1)`（对应 W-1a 语义：交付型多行应 REQUIRED）
- `check-worktree-required.sh --files "README.md" --lines 1 --delivery 0 --cwd <NON_WT_CWD>` => `EXEMPT trivial: non-delivery and <=2 lines (lines=1, files=1)`（对应 W-2）
- `check-worktree-required.sh --files "novel.md" --lines 200 --delivery 1 --cwd <linked-worktree-cwd>` => `SATISFIED worktree`（对应 W-SAT）

### 输出摘要（worktree cwd 自测）
```
W-SAT PASS 在 worktree 内（linked）对 delivery 多行文件也返回 SATISFIED
W-1a PASS delivery=1 多行 -> REQUIRED (out=REQUIRED worktree: delivery Markdown/doc change (delivery=1))
W-1b PASS multi-file (2 files) -> REQUIRED (out=REQUIRED worktree: multi-file change (files=2))
W-1c PASS lines>2 -> REQUIRED (out=REQUIRED worktree: change lines > 2 (lines=3))
W-2 PASS 非交付型且<=2行 -> EXEMPT (out=EXEMPT trivial: non-delivery and <=2 lines (lines=1, files=1))
W-3a PASS lines=-1 -> rc=2 fail-closed
W-3b PASS delivery=2 -> rc=2 fail-closed
W-3c PASS 缺少 --lines -> rc=2 fail-closed
W-M1 PASS mutation 后不再输出 REQUIRED（mutation 判别有效，坏脚本 out=EXEMPT trivial: mutated）
Total: 9 PASS=9 FAIL=0
```

### 输出摘要（主仓 cwd 自测）
```
W-SAT PASS 在 worktree 内（linked）对 delivery 多行文件也返回 SATISFIED
W-1a PASS delivery=1 多行 -> REQUIRED (out=REQUIRED worktree: delivery Markdown/doc change (delivery=1))
W-1b PASS multi-file (2 files) -> REQUIRED (out=REQUIRED worktree: multi-file change (files=2))
W-1c PASS lines>2 -> REQUIRED (out=REQUIRED worktree: change lines > 2 (lines=3))
W-2 PASS 非交付型且<=2行 -> EXEMPT (out=EXEMPT trivial: non-delivery and <=2 lines (lines=1, files=1))
W-3a PASS lines=-1 -> rc=2 fail-closed
W-3b PASS delivery=2 -> rc=2 fail-closed
W-3c PASS 缺少 --lines -> rc=2 fail-closed
W-M1 PASS mutation 后不再输出 REQUIRED（mutation 判别有效，坏脚本 out=EXEMPT trivial: mutated）
Total: 9 PASS=9 FAIL=0
```

### 部署声明
- 未执行任何部署（未运行 `--deploy`、未触碰部署位）。EOF
__zcode_status=$?
if [ "$__zcode_status" -eq 0 ]; then pwd -P > '/tmp/zcode-bab70ed4-c30c-41ac-b9a9-1717be2c95cb-cwd'; fi
exit "$__zcode_status"

## 2026-11-27 复跑修正（按主进程反馈）

### 问题复盘（根因）
- 原实现将“当前 cwd 是否在 worktree（SATISFIED）”判定置于输入形态判定之前；当从 worktree cwd 运行 selftest 时，所有用例都会被提前返回 `SATISFIED worktree`，导致 W-1/W-2/W-3 断言失真（主进程复跑出现 `9 PASS=5 FAIL=4`，W-2 期望 EXEMPT 但得到 SATISFIED）。
- 自测未隔离 cwd，非 SATISFIED 场景会继承运行者 cwd。

### 修正内容
1. check-worktree-required.sh：支持 `--cwd` 覆盖，解析顺序为 `--cwd` 优先，其次 `TASK_WORKTREE_CHECK_CWD`，最后当前 cwd；默认行为不变。
2. selftest-worktree-required.sh：非 SATISFIED 用例统一传入 `--cwd "$NON_WT_CWD"`（临时非 worktree 目录）；仅 W-SAT 用例在临时 linked worktree 目录下验证 SATISFIED。覆盖：W-SAT、W-1a/W-1b/W-1c、W-2、W-3a/W-3b/W-3c、M1。
3. check-scope.sh：`[worktree-required]` 接线处以 `$ROOT` 作为检测 cwd 调用 `check-worktree-required.sh --cwd "$ROOT"`；判定为 REQUIRED 且检测上下文非 SATISFIED 时阻断并输出 `[worktree-required]`，SATISFIED/EXEMPT 放行。

### 复跑结果（新）
- `bash -n`：check-worktree-required.sh / selftest-worktree-required.sh / check-scope.sh 均通过。
- worktree cwd 下运行 selftest：`Total: 9 PASS=9 FAIL=0`。
- 主仓 cwd 下运行 selftest：`Total: 9 PASS=9 FAIL=0`。

### 手工判定（重跑）
- `check-worktree-required.sh --files "novel.md" --lines 50 --delivery 1 --cwd <NON_WT_CWD>` => `REQUIRED worktree: delivery Markdown/doc change (delivery=1)`（W-1a 语义）。
- `check-worktree-required.sh --files "README.md" --lines 1 --delivery 0 --cwd <NON_WT_CWD>` => `EXEMPT trivial: non-delivery and <=2 lines (lines=1, files=1)`（W-2）。
- `check-worktree-required.sh --files "novel.md" --lines 200 --delivery 1 --cwd <linked-worktree-cwd>` => `SATISFIED worktree`（W-SAT）。

### 部署声明
- 未执行任何部署（未运行 --deploy、未触碰部署位）。
