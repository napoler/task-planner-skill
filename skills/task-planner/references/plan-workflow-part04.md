# 计划工作流细节 分卷 04（索引见 references/plan-workflow-details.md；单源=分卷，禁全文副本）

> 本卷承载入口瘦身迁出的定位演进/投诉协议/核心规则摘要/planctl 细节/全量参考表；机器全文=`scripts/rules-lookup.sh path plan-workflow-details`（分卷按序拼接，缓存不入库）。

## positioning-details

> 定位段演进（自 SKILL.md 原文迁入，2026-11-29 task-skill-s87-20261129）：核心表述已在 SKILL.md 保留精简版，本段保留完整论证与历史。

<!-- 锚面保留：## 核心执行引擎（P0 — 四文件罗盘唯一写入口）（语义同本段 P0 定位，禁删改） -->

<!-- [2026-11-25 task-planctl-trigger-20261125] What: 定位段权重修复——原标题「核心 = 四文件罗盘管理」与下方分流铁律通篇未提 planctl.py，入口权重区把四文件呈现为可直接操作对象；实证 ~/.claude/opencode/cursor 三薄壳 planctl 提及=0、~/.zcode 段为场外手加（生成器源缺段，install 会回退丢失），端点执行期核心触发（planctl 唯一写通道）结构性不激活→直接手写派生视图（用户 2026-11-25 判例）。Why: 入口权重=激活链第一环，定位段不携带引擎表述则文末「结构化状态操作 SOP」硬规则埋底、下游门全部失效（本末倒置根治）。原行为: 定位段仅述四文件管理域与分流铁律，引擎表述仅存于文末 SOP 段。 -->
> **核心定位**：本技能 = **四文件罗盘的唯一管理域**，而罗盘的**唯一执行引擎与唯一写入口 = `scripts/planctl.py`**（P0：一切计划状态/语义变更必须经 `python3 <skill>/scripts/planctl.py <subcommand>` + `render`，`<plan-dir>/plan-state.json` = 唯一权威源；task_plan/findings/progress/verification 四个 MD 派生视图禁手工 Edit/Write（render 全量覆盖），罗盘四文件中的 knowledge-brief.md 为 render 链外专档（Rule 62 增量维护）——详见文末「结构化状态操作 SOP」；触发：需要确认 planctl 唯一写入口或四文件派生视图纪律时；关键词：planctl 权威源 派生视图 写入口）——`task_plan.md`（目标维：状态与指针）/ `findings.md`（决策维：调研结论与证据）/ `progress.md`（进度维：动作与测试）/ `knowledge-brief.md`（知识维：可复用知识底座）四文件 = 主代理↔子代理数据流转**唯一协议介质**（Rule 62.1）；`verification.md`（终验维）与 `user-session-log.md`（用户原话维，append-only 只写不改，Rule 80）同属记录文档域。子代理上下文=RAM，四文件=Disk。
> **非核心域已分层至卫星**：派发/拆分/调度→`task-dispatch`；执行纪律/错误闭环→`task-discipline`；媒体制作→`media-planner`；其余见文末「卫星路由表」。分层纪律=Rule 82（建制/边界/回归防线：禁回潮、禁镜像副本）。

**四文件写入分流铁律（写入动作本体 = planctl 子命令）**：状态与指针→`planctl set/add --section …`（→task_plan.md 派生视图；控制面板：只放目标/Phase 状态/VC/范围/一行摘要，Rule 19.6）；调研与结论→`planctl add --section findings`（→findings.md 派生视图）；动作与测试→`planctl add --section actions/errors`（→progress.md 派生视图）；可复用知识→knowledge-brief.md（render 链外专档，Rule 62 增量门控维护）。**「写到哪个文件」只决定选哪类子命令；写入动作本体永远是 planctl 子命令——task_plan/findings/progress/verification 四视图手工 Edit/Write=流程无效（render 全量覆盖）**。外部内容只进 findings.md（Rule 20.2）；结论禁只留会话记忆（Rule 19.1）。
**范围边界指针（2026-11-27 Rule 118）**：计划锁定时用 `planctl scope-set` 声明 `scope_boundary`（include/exclude/enabled）；执行期越界写由 `check-scope.sh` [scope-boundary] 拦截；扩张用 `planctl scope-extend --path ... --reason ...` 且须用户批准+Decisions 登记。

## complaint-protocol-a

- **通道不可用快速失败（Rule 83）**：`/workflow` 请求先探测当前环境 Skill 工具面（`Skill(skill="dynamic-workflows")` 是否可用），缺失即登记环境缺口 + 给三选项（换环境 / Agent 替代授权 / 主进程直执行授权），禁 ≥2 次同法重试（videop1 D6 判例：CreateWorkflow 无 Skill 工具 3 次重试全拦）。

> **元根因守护（Rule 38.7 比例原则的行为面）**：用户投诉「慢」时，不仅修补当前症状，还检查既有通道边界（L0/mini/trivial）是否覆盖该场景，未覆盖则扩展边界而非叠加新门控。

- **投诉响应协议**：每次用户投诉「慢 / 好几个小时解决一个最简单的问题」时——① 复述用户原话 → ② 检查既有通道（L0 微变更 / mini 轻量档 / trivial 代码修复档）是否覆盖该场景 → ③ 未覆盖则扩展既有通道边界（如 Change #1 的 trivial 代码修复第四条件），而非叠加新的门控/仪式。

## complaint-protocol-b

- **L0 通道定期边界审查触发**：每 10 个任务或每月，检查「最常见的简单场景」是否被既有通道排除（如代码文件改动被 lane-detect.sh:86 禁滥用条款排除 → 已补 trivial 第四条件）。审查留痕于 findings.md。
- **L0-E 纯执行档（2026-10-22 用户授权 task-videop1-protectfix-001 新增；Rule 38.7 通道族新增档，本处为 SKILL 侧摘要口径，全文锚=卫星 Rule 38.7「执行通道分级」段（plan-template-kit / task-discipline 逐字双载））**：判定三条件**全满足**=纯执行任务——① 零仓库受管文件变更（不新增/修改任何入库文件）∧ ② 仅调用既有工具（`tools/*.py` 等已存在脚本/API，无新代码、无新语义）∧ ③ 产物全落 gitignore 区（`tmp/` `output/` 等）；命中=**免计划免 attest**（不建 `task_plan.md`、不跑 attest-plan.sh），主进程直做，产物按「生成物展示规则」呈示 + progress 一行登记（`[L0-E] <动作>×<产物路径>×<日期>`）；已有计划目录的批次仅对该 S-unit 豁免委派率统计（P4 口径：权重 0，既不计入分子也不计入分母）。**禁滥用**：任一条件不满足（含功能性代码变更/新增脚本/产物落仓库受管区）即回落 L1 standard 通道；机器面=计划头 `execution_lane: L0-E` 声明（`check-delegation.sh` ④c 直做通道 + stats 权重 0 已接线）。Why（判例=videop1 机械合图停摆投诉 session_a40eae17265b5414c27e8c45d2c27b5c）：机械操作零仓库变更却被 L0/L1 全量仪式拦住——流程开销与变更体量严重失衡（Rule 38.7 比例原则）。
- **验证锚新位置（Rule 38.7 执行通道分级）**：原核心 `references/critical-rules.md` 锚已失效（task-v171 专业化拆分后 0 命中）。现权威位置=`../plan-template-kit/references/critical-rules-template.md:45` + `../task-discipline/references/critical-rules-discipline.md:195`（逐字双载，域归属=模板域+执行纪律域）。后续 grep 检查 Rule 38.7 应命中这两处，勿再 grep 核心 critical-rules.md。

## critical-rules-summary-a

- **Rule 1 先规划再执行**（Rule 2 PreToolUse 阻断）：创建 task_plan.md→展示→等 yes→执行
- **Rule 3 双操作后保存 / Rule 5 Phase 完成后更新**：2 次 view/browser/search 后写 findings；Phase 翻 in_progress→complete
- **Rule 19 3-File 落盘**：四文件=RAM/Disk 落地；回填门控 19.2=complete 硬门；恢复先读三文件
- **Rule 20 计划注入与防篡改**：turn-start smart 复诵+SHA-256 attest 锁定+外部内容只进 findings

- **Rule 26 质量优先于速度**：6 类降质行为可观察触发+确定性惩罚（回炉→PARTIAL→BLOCKED），伪造证据无豁免
- **Rule 51 需求覆盖与完成声称**：需求原文逐字锚+R→VC 映射；自缩水禁令；未测试禁声称完成；完成声称按 51.14 操作类型档位 L1-L4 + 覆盖实数 + 实测耗时自证
- **Rule 62 四文件罗盘数据流转**：派发读写契约不可收窄+调研双落盘+kb 增量门控
- **Rule 66 goal 单元固化**：Goal 单元表六列契约+逐 goal 验证通过门
- **Rule 80 用户会话逐字记录**：user-session-log.md append-only 只写不改；恢复先读专档；决策前读取纪律（80.8 五决策点）
- **Rule 81 计划完成后归档**：check-complete exit 0 后 `archive-plan.sh <task-id>`（幂等；守卫三拒绝 fail-closed；归档后重跑 `sync-todos.sh --index`）
- **Rule 82 技能专业化分层纪律**：核心只管四文件罗盘域；删留原子配对；禁回潮禁镜像副本

## planctl-json-examples

  - 语义段落盘（执行期高频，全部 JSON 入库后由 render 呈现）：`add --section actions --json '{"id":"A1","phase":"P1","text":"..."}'`；`add --section errors --json '{"id":"E1","timestamp":"...","error":"...","attempt":1,"resolution":"...","root_cause":"...","prevention":"...","trigger":"..."}'`；`add --section test_results|research|decisions|issues|resources|visual|knowledge_use|s_units|fmea ...`（36 个 section 通用 CRUD）
  - Goal 证据（evidence 门数据源）：`add --section goals --json '{"id":"G1","text":"...","evidence":"命令 + PASS + 绝对路径"}'`
  - 审计留痕：`audit-add --round 1 --verdict APPROVED --by <审计体> --c 0 --i 0`（0C/0I 才可 APPROVED）
  - 标签：`tag-add --section <s> --id <id> --tag <tag>` / `tag-search --tag <tag>`

## planctl-four-piece

- **脚本用法四件套（命令选择决策表 + 端到端可照抄示例 + 正反例 + 常见误用；2026-11-22 补示例减少反复试错）**：`planctl.py` 子命令多、参数易混，按下表选命令再照抄示例；所有命令统一追加 `--plan-dir <plan-dir>`。
  - **按场景选命令**（下表四列：场景 / 该用哪个子命令 / 关键 flag / 易错点）：

    | 场景 | 该用哪个子命令 | 关键 flag | 易错点 |
    |---|---|---|---|
    | 新建计划权威源 | `init` | `--task-id --tier --lane` | state 已存在需 `--force`；init 只建 JSON、不 render |
    | 读回状态 / 做校验 | `get` / `status` / `validate` | `--section`、`--id` | `get --section` 传错段名返回空；`validate` 只读不改 |
    | 读数组段字段投影（s_units/vcs/phases/...） | `get` | `--section <段> --fields id,status,... [--id <条目>] [--format json\|lines\|tsv]` | **禁手写 `python3 -c`/heredoc 解析 plan-state.json**；`--format lines/tsv` 必须配合 `--fields`；单字段 `lines` 一行一值，多字段 `lines/tsv` 为 tab 分隔 |
    | 改单字段 / 加条目 | `set` / `add` | `set: --section --id --field --value`；`add: --section --json` | 写顶层字段时 `set` 不得带 `--section`/`--id`；`add` 必须带 `--json` |
    | 推进 Phase / 判 VC | `phase-start` / `phase-done` / `vc-pass` / `vc-fail` | `--id` | 漏 `--id` 直接用法错误；先 start 再 done |
    | 机器门判定 | `check` | 位置参数 `vc-nonvacuous`/`rvc`/`audit`/`evidence` | 检查项是位置参数、不是 flag；rc 0=PASS |
    | 生成 MD 派生视图 | `render` | 仅 `--plan-dir` | 每次写后必须 render，否则手工编辑残留不被覆盖 |
    | 追加审计轮次 | `audit-add` | `--round --verdict --by --c --i --w [--issues-json]` | APPROVED 须 0C/0I；无进展信号源走 `--issues-json` |

  - **端到端可照抄示例**（init → 加入需求/VC → 推进 → 审计 → 门检 → render；写操作直接落 JSON，改坏用 `.history` 回退）：

    ```bash
    PD=plans/task-001   # 换成真实含 plan-state.json 的目录
    # 1) 初始化权威源（state 已存在才加 --force）
    python3 skills/task-planner/scripts/planctl.py init --plan-dir "$PD" --task-id TASK-001 --tier standard --lane L1
    # 2) 加入需求与 VC（写操作，直接入 JSON）
    python3 skills/task-planner/scripts/planctl.py add --plan-dir "$PD" --section requirements --json '{"id":"R1","text":"需求原文","type":"手段"}'
    python3 skills/task-planner/scripts/planctl.py add --plan-dir "$PD" --section vcs --json '{"id":"VC1","criterion":"判据","command":"验证命令"}'
    # 3) 写顶层字段、建 Phase（init 不预置 phases，须先 add 再 phase-start）、推进、判 VC
    python3 skills/task-planner/scripts/planctl.py set --plan-dir "$PD" --field next_step --value '下一步动作'
    python3 skills/task-planner/scripts/planctl.py add --plan-dir "$PD" --section phases --json '{"id":"P1","status":"pending","s_units":[],"v_checks":[]}'
    python3 skills/task-planner/scripts/planctl.py phase-start --plan-dir "$PD" --id P1
    python3 skills/task-planner/scripts/planctl.py vc-pass --plan-dir "$PD" --id VC1
    # 4) 审计留痕（0C/0I 才可 APPROVED）
    python3 skills/task-planner/scripts/planctl.py audit-add --plan-dir "$PD" --round 1 --verdict APPROVED --by reviewer --c 0 --i 0 --w 0
    # 5) 机器门 + 生成 4 个 MD 派生视图（写完必 render）
    python3 skills/task-planner/scripts/planctl.py check --plan-dir "$PD" vc-nonvacuous
    python3 skills/task-planner/scripts/planctl.py render --plan-dir "$PD"
    # 6) 读查询投影（禁手写 python3 -c/heredoc 解析 plan-state.json；通用覆盖 s_units/vcs/phases/decisions 等数组段）
    python3 skills/task-planner/scripts/planctl.py get --plan-dir "$PD" --section s_units --fields id --format lines
    python3 skills/task-planner/scripts/planctl.py get --plan-dir "$PD" --section s_units --fields id,status,name --format json
    python3 skills/task-planner/scripts/planctl.py get --plan-dir "$PD" --section vcs --fields id,status --format tsv
    python3 skills/task-planner/scripts/planctl.py get --plan-dir "$PD" --section s_units --id S1 --fields id,status --format json
    # 6) Rule 122 既定项不可篡改链（有既定项时必做）
    #    登记→封存→（phase-done 前）阶段闸→（交付前）终验对账
    python3 skills/task-planner/scripts/planctl.py locked-add --plan-dir "$PD" --json '{"id":"LK1","item":"既定项语义","anchor":"uslog:#3"}'
    python3 skills/task-planner/scripts/planctl.py locked-seal --plan-dir "$PD"
    python3 skills/task-planner/scripts/planctl.py locked-stamp --plan-dir "$PD" --phase P1   # phase-done 前
    bash skills/task-planner/scripts/check-locked-decisions.sh "$PD" --final                  # check-complete 同款终验
    # 用户显式改设才可 override（必须带 user-session-log 条目号+逐字原话）
    python3 skills/task-planner/scripts/planctl.py locked-override --plan-dir "$PD" --id LK1 --user-ref uslog:#4 --user-quote "这条改成……" --new-item '{"id":"LK2","item":"新设定","anchor":"uslog:#4"}'
    ```

  - **正反例对照**（✅ 正确做法 / ❌ 错误示范）：

    - ✅ 正确：每次写（add/set/phase-*/audit-add）之后跑 `render`，MD 视图与 JSON 权威源保持一致。
    - ❌ 错误示范：写完直接手工改 `progress.md` —— 下次 `render` 全量覆盖，改动丢失且流程无效。
    - ✅ 正确：`check` 用位置参数传检查项（如 `vc-nonvacuous`），读 rc 与单行 `PLANCTL CHECK` 判 PASS/FAIL。
    - ❌ 错误示范：给 `check` 传一个不存在的选项名而不是位置参数 → 报 unrecognized arguments、rc 2。

  - **常见误用**（症状 → 规避法）：

    - ① 症状：写顶层字段却带 `--section requirements`，报 id 缺失 → 规避：写顶层字段时 `set` 省略 `--section` 与 `--id`；只有改条目时才带。
    - ② 症状：`render` 后手改 MD 又丢失 → 规避：MD 是派生只读视图，语义一律 `add`/`set` 入 JSON 再 `render`，禁直接 Edit/Write。
    - ③ 症状：`check` 传不存在的选项名报 unrecognized arguments → 规避：检查项 `vc-nonvacuous`/`rvc`/`audit`/`evidence` 是位置参数，直接跟在 `--plan-dir` 之后。
    - ④ 症状：`init` 遇到已存在 state 报拒绝覆盖 → 规避：确认要重建才加 `--force`（会覆盖旧权威源），否则改用 `set`/`add` 做增量更新。
    - ⑤ 症状：`phase-start --id P1` 报 `phases 中未找到 id='P1'`（实测 init 不预置 phases）→ 规避：先 `add --section phases --json '{"id":"P1","status":"pending","s_units":[],"v_checks":[]}'` 建条目，再推进 Phase。
    - ⑥ 症状：为查 s_units/vcs/phases 字段手写 `python3 -c`/heredoc 解析 `plan-state.json`，慢且易错 → 规避：用 `planctl get --section <段> --fields id,... --format lines|tsv|json`；缺字段先 `planctl schema --section <段>` 查合法字段，不猜。

## script-index

## 脚本索引（发现性入口）

<!-- [2026-11-23 task-fix-all-20261123] 补充脚本发现性索引：163 个脚本文件按类别索引，避免仅靠正文零散提及导致发现性差；不穷举全部 selftest，给分类+权威发现命令。 -->

`scripts/` 共 **184** 个文件（含 `lib/`、`schemas/`；2026-11-26 task-shared-todo-20261126 增 `todoctl.py` 与 `selftest-todoctl.sh` 后实测）。权威清单以文件系统为准：`ls skills/task-planner/scripts`（或 `find skills/task-planner/scripts -type f | sort`）。

| 类别 | 数量(约) | 代表脚本/入口 | 用途 |
|------|---------:|---------------|------|
| 生命周期/init | 11 | `init-session.sh`, `attest-plan.sh`, `archive-plan.sh`, `set-active-plan.sh`, `resolve-plan-dir.sh`, `resolve-interaction-mode.sh`, `auto-finalize.sh`, `plan-created.cjs`, `session-catchup.ts`, `task-plan-init.cjs` | 计划创建/锁定/归档/指针/恢复 |
| 状态与计划操作 | 6 | `planctl.py`, `todoctl.py`, `plan-doctor.sh`, `sync-todos.sh`, `ledger-append.sh`, `template-catalog.sh` | JSON 权威源 CRUD/render、跨任务共用待办登记/扫描推进/退场（Rule 117）、诊断、Todo/账本/模板 |
| 机械门/检查 | 25 | `check-complete.sh`, `check-3file-gate.sh`, `check-plan-audit-gate.sh`, `check-plan-dispatch.sh`, `check-dispatch.sh`, `check-delegation.sh`, `check-drift.sh`, `check-scope.sh`, `check-rvc-coverage.sh`, `check-vc-nonvacuous.sh` | attest/完成/派发/漂移/范围/VC 等门禁（`check-*.sh`） |
| 合并/隔离/辅助 | 6 | `smart-merge-back.sh`, `check-conflicts.sh`, `allow-direct.sh`, `lane-detect.sh`, `periodic-review.sh`, `rule-reserve.sh` | worktree 合并回、冲突、直改豁免、车道/周期/编号 |
| hook/平台接线 | 4 | `zcode-sessionstart.sh`, `zcode-userpromptsubmit.sh`, `zcode-pretooluse.sh`, `zcode-posttooluse.sh` | ZCode hook 入口 |
| 同步/校验/注册 | 7 | `sync-companion.sh`, `sync-ide-folders.ts`, `register-hooks-cj.ts`, `verify_io.sh`, `run-selftests.sh`, `selftest-registry.tsv`, `selftest-registry.sh` | 部署同步、I/O 校验、自测注册表/运行器 |
| selftest | 114 | `selftest-*.sh` / `selftest-planctl.py` | 规则/脚本回归守护（含 `selftest-todoctl.sh`）；全量入口 `bash scripts/run-selftests.sh`，登记见 `selftest-registry.tsv` |
| lib/schemas | 2（路径相对 skills/task-planner/，lib/ 与 schemas/ 为同级子目录） | `lib/plan-parse.sh`, `schemas/check-delegation-stats.schema.json` | 共享解析与 JSON schema |

> 发现脚本时优先：① 本节类别 → ② `grep -rn "<关键词>" skills/task-planner/scripts` → ③ 直接读脚本头部注释/`--help`。新增脚本应归入对应类别并保持命名可检索（`check-*`/`selftest-*`/`sync-*`/`zcode-*`）。


## python-json-exec

> 触发：执行期出现重复/结构化数据操作、批量文章 JSON、固定检查脚本、需要未来重跑的数据读写/校验时；关键词：JSON Python 脚本 原子写 高频包 argparse dry-run。

### 适用判据（何时默认 JSON+Python）

- **优先 JSON+Python**：重复 ≥2 次、字段固定、批量 N 条、需校验、需未来重跑/审计、需机读复用、人工手改易漂移的数据任务。典型：文章元数据批量生成（`title/tags/body/category`）、检查清单、抽取结果、临时任务数据、技能改造中的数据资产、固定格式读写/编辑/查询。
- **保留 Markdown**：一次性散文说明、人读叙事、无需机器复跑/校验的记录。Markdown 可作为展示视图，不作为需要稳定机器解析的权威数据载体。

### 脚本最小契约（复用 planctl/todoctl/render-output-example 口径）

| 维度 | 契约 | 先例 |
|---|---|---|
| CLI | `argparse` 子命令或明确参数；支持 `--in/--out/--dry-run`/`--report` | `planctl.py`、`todoctl.py`、`render-output-example.py` |
| 退出码 | `0` 成功；`1` 业务/校验失败；`2` 用法/输入异常 | 三者统一 |
| I/O | stdout 机器可读（JSON 或单行 `OK/FAIL/WARN`）；stderr 报错 | `render-output-example.py` |
| 安全写 | 校验→备份(可选)→tmp+fsync+`os.replace`→必要时回读校验 | `planctl.py commit_state/atomic_write` |
| 校验 | 必填字段、未知字段 fail-closed、枚举/类型检查、路径/引用存在性 | `planctl.py _validate_*`、`render-output-example.py _validate` |
| 幂等 | 同 key/同输入重复执行不产生脏重复；更新/重跑结果可预测 | `todoctl.py add` 幂等口径 |
| 禁忌 | 禁 `python3 -c`/heredoc 手拼改 JSON；禁手改后不校验；禁静默吞错 | planctl 四件套常见误用 |

### 三类可复用 recipe

1. **固定检查脚本（未来重跑）**
   - 形态：`check_xxx.py --input data.json [--schema schema.json] [--report report.json] [--dry-run]`
   - 行为：输出缺失字段/非法值/统计；`FAIL` 明确定位路径与原因；报告 JSON 可存档复跑。
   - 适用：数据质量检查、发布前字段检查、批量产物一致性检查。

2. **固定类型读写/编辑/查询脚本（权威 JSON）**
   - 形态：`xxxctl.py init/add/get/update/list/validate/export --root <dir> ...`
   - 行为：JSON 为唯一权威源；所有写入经 CLI；原子写+校验；查询支持 `--format json|lines|tsv`。
   - 适用：待办、清单、配置快照、抽取结果、固定字段记录。先例：`todoctl.py`（`todo.json`）。

3. **批量文章/内容生成脚本（一次建脚本，N 篇复跑）**
   - 形态：`generate_articles.py --template article-batch.template.json --data input.json --out articles.json --dry-run`
   - 固定字段：`title`,`tags`,`body`,`category`；可扩展 `slug`,`status`,`source`,`created_at`。
   - 行为：逐条校验必填/类型/空值；批量 N 篇只改数据不改脚本；`--dry-run` 先看校验结果。
   - 最小数据示例：

```json
{
  "articles": [
    {
      "id": "art-001",
      "title": "示例标题",
      "tags": ["python", "json"],
      "body": "正文内容...",
      "category": "tutorial",
      "slug": "example-title",
      "status": "draft",
      "source": "manual",
      "created_at": "2026-12-02"
    }
  ]
}
```

   - 模板参考：`examples/article-batch-data/article-batch.template.json`（2026-12-06 task-template-align-spec2-20261205 迁移：数据字段样例非计划模板，移出受管 `templates/json/` 治理面，TJ-01a/TJ-02a 回绿）。

### 高频 Python 包清单（鼓励复用，边界明确）

> **边界声明（P0）**：本清单用于鼓励任务执行时复用成熟包，**不改变** task-planner skill 自身 `scripts/*.py` 约束：`Python 3.8+`、无第三方硬依赖、无需 `pip install`；`jsonschema` 在 skill runtime 中仅可 optional warn/degrade（见 `CONTRIBUTING*.md`/`AGENTS.md`）。任务脚本使用第三方包前先确认环境并最小安装。

| 层级 | 包 | 典型用途 | 边界/注意 |
|---|---|---|---|
| stdlib 默认 | `json`,`pathlib`,`argparse`,`csv`,`datetime`,`re`,`subprocess`,`shutil`,`tempfile`,`hashlib`,`collections`,`dataclasses`,`typing`,`copy` | JSON/文件/CLI/时间/校验/原子写/建模 | 优先；task-planner `scripts/*.py` 仅此层（+`jsonschema` 可选 warn/degrade） |
| stdlib 按需 | `sqlite3`,`zipfile`,`difflib`,`statistics`,`textwrap`,`itertools`,`concurrent.futures` | 本地索引、打包、差异、统计、并发 | 按任务需要；无安装成本 |
| 第三方按需（任务脚本） | `jsonschema` | JSON Schema 校验 | skill runtime 仅 optional；任务脚本可正常依赖并确认环境 |
| 第三方按需（任务脚本） | `PyYAML` (`yaml`) | YAML 配置读写 | 需确认安装；最小使用 |
| 第三方按需（任务脚本） | `requests`,`httpx` | HTTP/API 调用 | 设超时/重试；凭据不落盘；代理按环境 |
| 第三方按需（任务脚本） | `pandas`,`numpy` | 表格/批量分析/统计 | 重依赖，仅数据量或分析需要时 |
| 第三方按需（任务脚本） | `pydantic` | 数据模型与校验 | 需确认安装；复杂 schema 时优先复用 |
| 第三方按需（任务脚本） | `openpyxl`,`python-docx`,`pypdf` | Office/PDF 读写 | 按任务场景选成熟库，最小安装 |

### 先例索引

- `scripts/planctl.py` — 权威 JSON + 原子写 + 备份 + 校验 + render/check。
- `scripts/todoctl.py` — 固定类型 `todo.json` CLI，幂等 add、rc 契约、原子提交。
- `scripts/render-output-example.py` — 模板+CLI 生成 JSON，`--dry-run`、校验、原子写。
- `references/critical-rules-part04.md` Rule 113 — `output_examples` 结构化承载与脚本化生成（本节为通用执行期扩展，不改 Rule 113 语义）。

## references-table

| `reference.md` | Manus 原则 + 3-Strike + 5Q + Chain Handoff Contract 合约 |
| `references/methodology.md` | 思维方法论 T1-T5 + 内容质量 Q3/Q4 + FMEA/Poka-Yoke |
| `references/completion-gate.md` | 子代理验证 + 串行同步 |
| `references/goal-gate.md` | Goal Gate + VC 规则 + 退出标准 |
| `references/todo-sync.md` | 原生 Todo 同步契约（S1-S5/映射/hook 响应） |
| `references/worktree-isolation.md` | 工作树隔离契约（实现类默认首选+合并回合约） |
| `templates/knowledge-brief.md` | 知识底座模板（init 第 6 文件；五段） |
| `templates/user-session-log.md` | 用户会话逐字记录专档模板（第 7 文件；append-only，Rule 80） |
| `templates/shared-tracker.md` | 共享内容认领追踪区块模板（Rule 30） |
| `templates/deprecated.md` | 废弃内容隔离区（Rule 73.5 只入不出；非白名单，不计入 grep 锚计数） |
| `templates/session-handoff.md` | 会话交接文档（Rule 67.4 CONFUSED 触发；写回 Decisions Made + progress [handoff]） |
| `examples.md` | 实际示例 |
| `../task-dispatch/references/agent-coverage.md` | 执行体覆盖矩阵（Rule 52.1） |
| `../task-discipline/references/batch-quality-gate.md` | 批量处理质量门控详解（Rule 18） |

### SKILL 入口 References 表（全量，自 SKILL.md 迁入 2026-11-29；含 templates/ 与卫星索引见各节）

| 文档 | 用途 | 触发 |
|------|------|------|
| `references/completion-gate.md` | 子代理完成验证指针（Rule 84.4） | 触发：子代理返回 done 需复核产出时；关键词：completion gate 84.4 |
| `references/goal-gate.md` | Goal Gate + VC 判定（Rule 84.3） | 触发：设计/复验 VC 或判定 COMPLETE/PARTIAL/BLOCKED 时；关键词：goal gate VC |
| `references/skill-step-baseline.md` | 交付前五步共享 SOP（Rule 120） | 触发：交付前执行五步基线或核对细则时；关键词：step baseline 交付五步 |
| `references/plan-workflow-part01.md` | 计划工作流分卷 01 | 触发：查阅该分卷工作流细节时；关键词：plan-workflow part01 |
| `references/plan-workflow-part02.md` | 计划工作流分卷 02 | 触发：查阅该分卷工作流细节时；关键词：plan-workflow part02 |
| `references/plan-workflow-part03.md` | 计划工作流分卷 03 | 触发：查阅该分卷工作流细节时；关键词：plan-workflow part03 |
| `references/critical-rules-part01.md` | Critical Rules 分卷 01（Rule 1-51 区间） | 触发：查阅分卷 01 覆盖规则时；关键词：critical-rules part01 |
| `references/critical-rules-part02.md` | Critical Rules 分卷 02 | 触发：查阅分卷 02 覆盖规则时；关键词：critical-rules part02 |
| `references/critical-rules-part03.md` | Critical Rules 分卷 03 | 触发：查阅分卷 03 覆盖规则时；关键词：critical-rules part03 |
| `references/critical-rules-part04.md` | Critical Rules 分卷 04 | 触发：查阅分卷 04 覆盖规则时；关键词：critical-rules part04 |
| `references/critical-rules-part05.md` | Critical Rules 分卷 05（Rule 115-120） | 触发：查阅分卷 05 覆盖规则时；关键词：critical-rules part05 |
| `references/critical-rules-part06.md` | Critical Rules 分卷 06（Rule 121-127） | 触发：查阅分卷 06 覆盖规则时；关键词：critical-rules part06 |
| `references/critical-rules-part07.md` | Critical Rules 分卷 07（Rule 128-131） | 触发：查阅分卷 07 覆盖规则时；关键词：critical-rules part07 |
| `references/critical-rules-part08.md` | Critical Rules 分卷 08（Rule 132-133） | 触发：查阅分卷 08 覆盖规则时；关键词：critical-rules part08 |
| `references/review-report-template.md` | 审查报告最小骨架 | 触发：审查类任务需产出报告或核对格式时；关键词：review report 模板 |
| `references/review-prohibitions.md` | 审查类高危禁令三联表（Rule 82 共享源） | 触发：审查执行/修改审查技能或判定 APPROVED 时；关键词：审查禁令 假绿 放行 |
| `references/spec-mode.md` | Spec 模式路由（Superpowers×OpenSpec） | 触发：任务需规格化/变更管理或 Superpowers 路由时；关键词：spec mode openspec |
  → 完整参考文档表见 references/plan-workflow-details.md §references-table（触发：查全部参考文档索引时；关键词：references table）。
