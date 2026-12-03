# 轨道 B 任务书 — hook 减重、触发配置入库、部署位入口（条 3、4、5、11）

## 工作边界
- 工作树：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-gate-fix-20261203-b`（分支 `wt/task-gate-fix-20261203-b`，自 master `1ae39c59` 分叉）。只在此目录内读写。
- 禁止：任何 git 写操作；触碰主仓本体或其它工作树；改白名单外文件；**读写 `/home/terry/.zcode/cli/config.json` 以外的任何用户级配置，且该文件只许读不许写**（线上 hook 注册由主进程在合并后用你实现的命令写入）。
- 可改文件（白名单，相对工作树根）：
  - `skills/task-planner/scripts/zcode-pretooluse.sh`、`zcode-posttooluse.sh`、`zcode-sessionstart.sh`、`zcode-userpromptsubmit.sh`
  - `skills/task-planner/scripts/check-scope.sh`、`check-worktree-gate.sh`、`check-worktree-required.sh`、`check-delegation.sh`、`check-dispatch.sh`、`resolve-plan-dir.sh`（仅性能改动，判定语义不变）
  - `skills/task-planner/config/hooks.zcode.json`（新建）
  - `skills/task-planner/install.sh`
  - `skills/task-planner/lib/verify.sh`、`skills/task-planner/lib/install-stub.sh`
  - `skills/task-planner/scripts/selftest-hook-latency.sh`、`selftest-hook-contract.sh`、`selftest-deployed-form.sh`（新建）
  - `skills/task-planner/scripts/selftest-registry.tsv`（只在末尾追加登记行）
  - 其它 `skills/task-planner/scripts/selftest-*.sh`：仅当你的改动使其失败时修其夹具/断言，并在回报里列出
  - `skills/task-planner/INSTALL.md`（补充新命令说明，仅在需要时）

## 已坐实的事实（主进程亲自读过）
- ZCode 的 hook 只内联执行，超时即被放弃且**放行**。近三天日志：360 次 hook 失败、303 次超时（PostToolUse 275、UserPromptSubmit 33、SessionStart 22、PreToolUse 30）；一次 Write 的 PreToolUse 实测 4035ms。
- 线上注册（`/home/terry/.zcode/cli/config.json`，`hooks.events`）只有四类事件：SessionStart（两条：`zcode-sessionstart.sh` timeout 10、`zcode-sp-inject.sh` timeout 8）、PreToolUse（matcher `Write|Edit|Agent|CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet` → `zcode-pretooluse.sh` timeout 8）、PostToolUse（`zcode-posttooluse.sh` timeout 8）、UserPromptSubmit（`zcode-userpromptsubmit.sh` timeout 8）。command 均为 `bash /home/terry/.zcode/skills/task-planner/scripts/<脚本>` 的部署位绝对路径。
- 平台只认两种 hook 来源：`~/.zcode/cli/config.json`（或工作区配置）与插件 `hooks/hooks.json`。技能目录 SKILL.md 的 frontmatter **不是** hook 来源。
- `install.sh:193,218-220` 明文不改 ZCode hook 配置；`lib/verify.sh:301-303` 对 Stop 缺失只打一行提示。
- `zcode-pretooluse.sh:38-44` 有 Bash 分支，但 matcher 不含 Bash，该分支永远执行不到。
- 用户裁决：**不注册 Stop**（不做 Stop 阻断）；**把 Bash 加入 PreToolUse matcher**，前提是延迟达标。
- `check-complete.sh:2570` 对部署位入口文件精确 grep 四个字面串：`交付前必要步骤`、`一致性/对齐核查`、`验证实跑`、`收口登记`；当前部署位薄壳里写的是 `一致性对齐核查`（无斜杠），所以这道门在部署形态下必失败（已知缺陷 I10）。薄壳由 `lib/install-stub.sh` 生成（ZCode 薄壳段约 :129 一带的模板与 frontmatter `hooks:` 块）。

## 任务

### B-1 先量后改（必须最先做，量测结果写进回报）
- 在 `/tmp` 下准备四类夹具 stdin JSON（Write 带 file_path、Edit、Bash 带 command（一条无写入模式的命令如 `ls`）、Agent），以及 PostToolUse / SessionStart / UserPromptSubmit 的最小合法 stdin。
- 对四个 hook 脚本各跑 20 次，记录 p50/p95/max；再对 `zcode-pretooluse.sh` 内部逐段计时（`check-worktree-gate.sh`、`check-scope.sh`、`check-delegation.sh`、临时文件提醒、mdedit 计数），找出最耗时的段。
- 用例两种：无活跃计划、无哨兵；有活跃计划（用临时 plans 目录造一个）。

### B-2 减重（语义不变）
- `zcode-pretooluse.sh`：stdin 只解析一次（一次 `jq` 输出多字段，替代现在 6 次以上独立 `jq` 进程）；无哨兵且无活跃计划时走快路径；Bash 路径先用纯模式匹配判断命令是否含写入形态（重定向、`sed -i`、`tee`、`cp`、`mv`、`dd`、`git checkout/restore/stash` 等，与 `check-worktree-gate.sh` 现有判据同口径），不含则立即放行，不调用 git。
- `zcode-posttooluse.sh`：先做 O(1) 的会话级活跃指针检查（`plans/.active_plan_side/<sid>.active_plan`），没有指针就退出，不再对每次工具调用 `ls -t` 全部计划目录、不再每次调用 `resolve-plan-dir.sh`。原有的"按 mtime 取最新计划"回退只保留给显式存在全局指针的情形。
- `zcode-sessionstart.sh`、`zcode-userpromptsubmit.sh`：按 B-1 的量测结果清理重操作（重复 git 调用、全目录扫描、多次 python 启动等）。
- 被调子脚本（`check-scope.sh`、`check-worktree-gate.sh`、`check-delegation.sh` 等）只做性能改动：例如同一输入内重复的 `git rev-parse` 合并、空路径早退前置。任何判定分支的语义不得改变。

### B-3 延迟自测 `selftest-hook-latency.sh`
- 固定夹具，每个 hook 跑 20 次，断言：pretooluse（Write/Edit/Bash 无写入）p95 ≤ 300ms 且 max ≤ 1000ms；posttooluse（无活跃计划）p95 ≤ 300ms；userpromptsubmit p95 ≤ 300ms；sessionstart p95 ≤ 1000ms。
- 阈值可用环境变量 `HOOK_LATENCY_P95_MS` / `HOOK_LATENCY_MAX_MS` 整体缩放（仅供慢机器调试），默认值即上述。
- 输出每个 hook 的 p50/p95/max 实测值。

### B-4 触发配置契约 `skills/task-planner/config/hooks.zcode.json`（新建，唯一事实源）
- 内容 = 线上四类事件的期望形态，PreToolUse 的 matcher 改为 `Write|Edit|Bash|Agent|CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet`；**不含 Stop**（在文件内的 `$comment` 写明：用户 2026-12-03 裁决不做 Stop 阻断）。
- command 里的部署位绝对路径一律写成占位 `${TASK_PLANNER_ROOT}`（写入与对账时替换为部署位根，即 `scripts/` 的上级目录）。timeout 与线上一致（SessionStart 10/8，其余 8）。保留线上的 `statusMessage` 文本。
- 去掉占位后的结构必须与线上一致，便于对账。

### B-5 `install.sh` 新增 `--register-hooks zcode [--dry-run]`
- 默认行为不变（不传该参数时对 `~/.zcode/cli/config.json` 零改动）。
- 传入时按契约合并写入 `~/.zcode/cli/config.json` 的 `hooks.events`：对每个事件，找到 matcher 相同的条目，在其中删除 command 含 `/task-planner/scripts/` 的旧 hook、追加契约里的 hook；找不到同 matcher 条目则新建一条；其它插件与用户自有条目一律保留。写入前把原文件备份为 `config.json.bak.<时间戳>`，临时文件 + rename 原子替换。
- `--dry-run` 只打印将要写入的 diff，不落盘。
- 目标文件不存在、不是合法 JSON、或 `hooks` 节结构异常时：中止并报错，不得覆盖。
- 实现遵循 install.sh 既有风格与依赖约束（shell 脚本不得依赖 Python/Node；hook 体系本身依赖 `jq`，可用）。

### B-6 `lib/verify.sh`
- 读取契约，把 `${TASK_PLANNER_ROOT}` 替换为本技能部署位根，与线上 `~/.zcode/cli/config.json` 逐条比对（事件存在、matcher 相等、command 相等、timeout 相等）。任一不符 → 计入 fail（不再是提示）。
- 删除 :301-303 对"Stop 缺失仅提示"的处理；可保留一行 INFO 说明 Stop 按裁决不注册。
- 线上文件不存在时按既有口径处理（视为未安装/跳过），但要打印明确原因。

### B-7 薄壳模板（`lib/install-stub.sh` 的 ZCode 薄壳段）
- 删除生成物 frontmatter 里的 `hooks:` 块（它不是 ZCode 的 hook 来源，且声明的 Stop 从未生效），在正文开头加一行：`> ZCode 的 hook 注册以 config/hooks.zcode.json 为唯一事实源（install.sh --register-hooks zcode 写入；SKILL frontmatter 不是 ZCode 的 hook 来源）。`
- 生成物正文必须逐字包含 `check-complete.sh:2570` 那四个字面串（把现有的 `一致性对齐核查` 改为 `一致性/对齐核查`，并确认其余三个已存在）。
- 只改 ZCode 薄壳；其它工具位的模板不动。查一下有没有 selftest 断言薄壳含 hooks 块，有则同步更新。

### B-8 `selftest-hook-contract.sh` 与 `selftest-deployed-form.sh`
- `selftest-hook-contract.sh`：① 契约是合法 JSON、只含四类事件、PreToolUse matcher 含 Bash、不含 Stop；② `install.sh --register-hooks zcode --dry-run` 在一个伪造 HOME（含第三方 hook 的 config.json）上的输出 = 期望结果（第三方条目保留、旧 task-planner 条目被替换）；③ `lib/verify.sh` 对"一致的线上配置"判 pass、对"matcher 缺 Bash"与"缺一类事件"两种变体判 fail。
- `selftest-deployed-form.sh`：在临时目录伪造一个部署位（用真实的 `lib/install-stub.sh` 生成薄壳），断言：① 生成物逐字包含四个锚（锚清单从 `check-complete.sh` 里解析取得，避免与门漂移）；② 生成物 frontmatter 不含 `hooks:`；③ 生成物含指向契约文件的那一行。

### 回归
- 动手前先跑与改动相关的自测取基线：`grep -l "zcode-\|check-scope.sh\|check-worktree\|check-delegation.sh\|check-dispatch.sh\|resolve-plan-dir\|verify.sh\|install-stub\|install.sh" skills/task-planner/scripts/selftest-*.sh` 列出的全部脚本。
- 改完后再跑，新增失败必须修到与基线一致。
- `bash -n` 所有改过的 .sh。

## 回报格式
- B-1 量测表（改前：各 hook p50/p95/max；最慢的三段及各自耗时）与 B-2 之后的同一张表。
- 每个任务（B-2…B-8）：改了哪些文件的哪些函数/分支，一行说明。
- 三个新自测各断言的实际结果；相关自测基线与改后对比（逐脚本）。
- 未能完成或发现规格有误的项：停下并写明原文依据（path:line + 原文），不要自行变通。
- `git -C <工作树> status --short` 与 `git -C <工作树> diff --stat` 的输出。
