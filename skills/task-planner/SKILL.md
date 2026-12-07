---
name: task-planner
agent: executor
description: Use when planning, decomposing, or organizing multi-step projects or research tasks expected to require more than 5 tool calls. Also use when resuming work after /clear.
allowed-tools: "Read, Write, Edit, Bash, Glob, Grep, Agent, Skill, TodoWrite, TaskCreate, TaskUpdate, TaskList, TaskGet, AskUserQuestion, WebSearch, WebFetch"
user-invocable: true
# hooks: TOOL-ADAPTED — per-tool stubs register hooks; see ~/.zcode/skills/task-planner/SKILL.md
model: opus
---
<!-- S87 入口预算: 本文件 ≤20000B 硬门; 超限先压缩表述再外迁 references（外迁块留自足核心） -->
> Standard 87 细则: /home/terry/.zcode/skills/skill-fix/references/standard-87-entry-budget.md（触发: 入口超限/追加条款前）

**[P0]** 禁跨项目写入→违 R5 安全底线→只动当前项目，跨项目先获授权；禁虚构→违 R1→无执行/产出/验证三证据不称完成；禁未 Read 就改→盲写覆写风险→先 Read 再 Edit+diff 展示；禁补全缺失→掩盖真实缺口→STOP 报告；技能文件修改需逐项授权。

<!-- SPEC-INLINE:BEGIN v=3 sha=5b7f36 generated=spec-contract.py -->
### 加载期格式契约（P0 — 与机器门同源；格式=CLI 产出，模型零手写）
- **禁令**：四文件格式全由 planctl render 产出，**禁手写** md；值违规在 planctl add/set 入口即拒收（报错内嵌正例），按示例修值重发，禁手改派生视图。
- **供值速查（data 型，值级；planctl add/set 入口 entry_check 校验）**：
  - s_units.id 须形如 S1（S 后紧跟纯数字）
  - s_units.executor 非空且不能写 -（禁 - 或空），例 code-assistant(haiku-1)
  - s_units.granularity 须为 Nf/Nl/Nmin 三值且 ≤2f/≤100l/≤15min，例 1f/60l/10min
  - goals.id 须为 G<纯数字> 从 G1 连续
  - goals.verify 非空、禁 <占位符>、禁「检查没问题」类无据表述，示例: bash scripts/check-x.sh 且 rc=0
  - vcs.command 必须非空可执行命令，示例: bash scripts/check-x.sh
- **agent-text 契约（真手写，正反例保留）**：
  - `subagent-return-block`（子代理回执块）：正例 `字段 status/acceptance/files/evidence/checkpoint/findings_written/blockers/confidence（如 status: done）`；反例 `缺 status 行（8 字段不全）`
  - `sync-cleanup-action`（sync-cleanup changes 处置登记）：正例 `resolved: 已删除旧符号引用并通过 grep 复核`；反例 `unresolved:...（仅子串含 resolved: 但非段首标记，不算处置）`
  - `evidence-head-format`（evidence/*.out 机器落盘痕迹头）：正例 `# VC-1 / # 2026-12-05T10:00:00Z / <command output>`；反例 `头部缺 VC-N（无法绑定到具体 VC）`
- **render 型契约**（s-unit-table-header、goal-table-block-header、rescue-chain-handoff、template-lineage-version、verdict-outcome-line、rvc-mapping-lines）：格式由 render/门保证，不陈列行级正反例；完整契约见 `${TASK_PLANNER_ROOT}/references/format-contracts-full.md`。
<!-- SPEC-INLINE:END -->
**完成总结（S58）**：交付前输出四字段中文总结——已完成事项 / 产出文件清单 / 遗留问题 / 下一步建议（≥2 条）；字段名逐字使用，禁用「应该没问题/已成功」等模糊语。

## TOP0 编码行为六原则（排序优先于一切其它规则）
动手前先思考→简洁优先→精准改动→先定可验证成功标准再推进→交付必答（做了什么/如何验证/未完成与风险）。冲突仲裁：与任意其它规则冲突以本六原则为准；唯一例外=用户当前显式指令（P0-1）与安全红线（§五）。详见 `references/critical-rules.md` 顶部「TOP0 第一原则」区块。

## 方法论引导（加载即生效，遇事先过再动手）
- **第一性原理·终态先行**：先写"解决后的可观察结果"；写文档/过指标/加门都是手段，不是终态。
- **根因+核心冲突（5 Whys/TOC）**：只认一个主断点，连问为什么到不可再分；其余归副作用，禁到处撒网改。
- **TRIZ 矛盾分离**：两难（保内容 vs 达指标、加载链 vs 新文档）先找分离原理，禁取舍式删除。
- 反演/预演失败、可证伪验证与判例 → `references/methodology.md` §加载面引导（触发：需展开某方法时）
- **第一性原理落地闸（Rule 132）**：动手前登记方案对比卡（门=`scripts/check-solution-card.sh`，Rule 132）；细则见 `references/critical-rules-part08.md`（触发：修复方案动手前）。
- **否定召回闸（Rule 32.2 / 122.2）**：任何方案/选项呈报前先跑 `scripts/decision-recall.py --plan-dir <dir>` 生成肯定/否定双锚召回卡，门=`scripts/check-decision-recall.sh`（跨任务 uslog + authority forbidden 全覆盖，否锚复发即 FAIL）；细则见 `../task-discipline/references/critical-rules-discipline-part03.md` Rule 32.2（触发：纠正、2+ 方案、上抛裁决）。

**Goal**：产出结构化 `task_plan.md`（含 Phases/VC/V-N），按 phase 推进，全 phase complete 后逐条复验 VC，交付 COMPLETE/PARTIAL/BLOCKED。**每轮锚定**：每次回答前先复述当前任务 Goal 与 Requirements 首条用户原话（≤2 行）；锚不明先读 plan-state.json，禁凭摘要继续。恢复/纠偏/接手前先读 `authority/INDEX.md` + `authorityctl brief`；active 权威与当前方向冲突 → 按 Rule 80.12 停止并引条目 ID。

## 定位：planctl.py 驱动的四文件罗盘（P0）
> **核心定位**：本技能 = 四文件罗盘的唯一管理域；唯一执行引擎与唯一写入口 = `scripts/planctl.py`（状态/语义变更必须经 `planctl.py <subcommand>` + `render`；`plan-state.json` = 唯一权威源；四视图禁手工 Edit/Write（render 覆盖）；knowledge-brief.md 链外专档（Rule 62））。四文件 = 主代理↔子代理唯一协议介质（Rule 62.1）。定位演进 → §positioning-details；触发：确认写入口时
> **非核心域分层**：派发→task-dispatch；纪律→task-discipline；媒体→media-planner（Rule 47,49,50）；Rule 82 禁回潮禁镜像。
**分流铁律**：状态→`planctl set/add`（Rule 19.6）；调研→findings；动作/测试→actions/errors；知识→knowledge-brief.md（Rule 62 门控）；写入本体=planctl 子命令；外部内容只进 findings.md（Rule 20.2）；结论禁只留会话记忆（Rule 19.1）。**范围边界（Rule 118）**：`scope-set` 声明，`check-scope.sh` 拦截越界，`scope-extend` 须批准+登记。
- **执行期数据操作默认（JSON+Python）**：结构化数据→JSON 承载+Python 脚本；Markdown 仅叙事；禁 `python3 -c`/heredoc 手拼 JSON。（触发：结构化数据操作/批量 JSON/检查脚本/高频包选型时读 `references/plan-workflow-details.md` §python-json-exec）

## 工作流（计划制作与终验细则 → 详见 `references/plan-workflow-details.md`；触发：执行计划/Phase/终验任一环节时）
- 计划制作：初始化（45min 硬兜底；进度产出基线登记（Rule 111））/隔离/审计门（Rule 109）/确认（VC 可执行 Rule 84.1；Rule 70）/共享内容追踪检查点（Rule 30）/Phase 循环/终验步骤 → §计划制作循环
- 思维方法论解构（T1-T5；Poka-Yoke §R1/R2；`references/methodology.md`）→ §methodology-t1-t5
- 新指令收口：①逐字落盘+理解镜像 ②D/A/B/C/E 判定 ③理解迭代（Rule 28.2.2） ④文档同步 ⑤Todo S5 ⑥Rule 103.6 ⑦授权/禁令/裁决→authority-ledger（Rule 80.9-80.13，缺引文不收）（触发：收到新指令读 `references/plan-workflow-part02.md` §inbound-instruction-screen）
- Phase 锚面：委派（25）/变更（74）/上下文（29）/双轮质检（103/103.6）/DRIFT（61/64）/Code Review/防倒退（111/106.8）/回读（84.14）/精简（124）/思考型工作委派（Rule 126）（触发：读 `references/plan-workflow-part02.md`；委派 `references/analysis-delegation.md`；隔离 `references/worktree-isolation.md`）
- 终裁 T1-T5→`decision-arbiter`（Rule 69）；实现类默认 worktree → 详见 `references/worktree-isolation.md`；主进程一律 `Agent()` 派发（Rule 25,52,59,68,96；`check-delegation.sh` 拦截白名单外）；触发：隔离决策
- Rule 123 工作树强制门：判定按**路径类别**（PROTECTED/IMPL/UNKNOWN→REQUIRED，LEDGER/过程文档→EXEMPT），不看体积；Write/Edit 与 Bash 写通道同门（`scripts/check-worktree-gate.sh`）；豁免只认 linked worktree 或用户终端 `scripts/allow-direct.sh` 令牌；终验 `scripts/check-complete.sh` WORKTREE-CLOSE 阻断“未声明隔离”逃逸。触发：改 skills/**、AGENTS.md、agents/*.md、hook 配置或任何 shell 落盘时

## 卫星路由表（13 卫星；触发：定位规则归属卫星时）

| 卫星 | 调用条件（域 + Rule 编号） | 规则全文路径 |
|------|--------------------------|------------|
| task-dispatch | 派发/拆分/粒度校验/代码编辑隔离/使用点标注（Rule 12,13,14,21,22,23,25,46,52,59,68,96,103,104） | `../task-dispatch/references/critical-rules-dispatch.md` |
| task-discipline | 执行纪律/错误闭环/证据/git（Rule 4,6,7,8,9,10,18,27,28,29,31,32,33,35,36,41,42,43,44,45,48,53,54,55,56,57,60,65,67,69,70,71,72,73,74,76,85,86,87,88,89,90,92,93,94,95,97,98,99,100,101,102,105,106,107,114） | `../task-discipline/references/critical-rules-discipline.md` |
| media-planner | 媒体制作任务派发：视频/图片/剧集创作媒体轴拆分与执行体路由（Rule 47,49,50） | `../media-planner/references/critical-rules-media.md` |
| plan-template-advisor | 模板适配/沉淀评估 | `../plan-template-advisor/SKILL.md` |
| plan-research-router | 调研/反推诿（Rule 58,63,75） | `../plan-research-router/references/critical-rules-research.md` |
| plan-template-kit | 模板选取/沉淀入库/难度分级（Rule 16,34,37,38） | `../plan-template-kit/references/critical-rules-template.md` |
| plan-collab-router | comet/OpenSpec/superpowers/dynamic-workflows 路由（Rule 39,40,91） | `../plan-collab-router/references/critical-rules-collab.md` |
| plan-cost-guard | 成本控制（Rule 17） | `../plan-cost-guard/references/critical-rules-cost.md` |
| plan-resume | 计划续推（Rule 24） | `../plan-resume/references/critical-rules-resume.md` |
| progress-tracker | 共享内容认领追踪（Rule 30） | `../progress-tracker/references/critical-rules-progress.md` |
| task-drift-guard | 漂移检测/偏移检查子代理化（Rule 11,15,61,64） | `../task-drift-guard/references/critical-rules-drift.md` |
| verification-gate | 卫星技能 verification-gate：验证全链路（Rule 84,108） | `../verification-gate/references/critical-rules-verification.md` |
| authority-ledger | 用户一手授权/禁令/裁决收录与检索（Rule 80.9-80.13） | `../authority-ledger/SKILL.md` |

## Critical Rules 指针（核心域）
Rules 1-133 全集索引：核心 32 条（八卷全文见 `references/critical-rules-part01.md`…`critical-rules-part08.md`；`critical-rules.md` 为索引）；其余 101 条已按域迁至上表 12 卫星（133-32=101）——非核心域勿展开（Rule 82）。摘要 → §critical-rules-summary-a
- **Rule 26 质量优先于速度**：6 类降质可观察触发+确定性惩罚（回炉→PARTIAL→BLOCKED），伪造证据无豁免
- **Rule 51 需求覆盖与完成声称**：逐字锚+R→VC；未测试禁声称完成；51.14 档位自证
- **Rule 62 四文件罗盘数据流转**：读写契约不可收窄+调研双落盘+kb 门控
- **Rule 66、Rule 80/81/82**：Goal 单元表六列；user-session-log append-only+决策前读取纪律（80.8）；archive-plan；禁回潮禁镜像

## Scope / Goal Gate / Completion Gate
- Scope：`check-scope.sh Write "<file>" task_plan.md`；越界出口=Rule 74 变更标注。Goal Gate：VC 表+可执行命令（Rule 84.1/84.3）。Completion Gate：子代理 "done" 后 Read 验证（Rule 84.4）。

## I/O 契约与协同路由
- 输入=任务/CWD/plan；输出=草稿+plan/错误/[x]+验证。`chain_mode` 默认 `single`（技能根 `reference.md` §Chain Handoff Contract）；协同=`../plan-collab-router/references/skill-collaboration.md`

## 结构化状态操作 SOP（JSON 权威源）
- 机器门 `check vc-nonvacuous|rvc|audit|evidence` → `PLANCTL CHECK`（权威源与派生关系见 §定位）。
- 命令表/示例/索引/备份 → 详见 `references/plan-workflow-details.md`；触发：查 planctl 细节时

修改完成后强制对齐：核对关联面四族+部署位+引用面，终验强制对齐留痕（对齐核查）。

## 交付前必要步骤（P0，Rule 120；细则见 `references/skill-step-baseline.md`）
1. [M] 读输入实物：初始化与 Phase 3 前 Read 现状（Rule 19.1）。
2. [M] 产出回读：子代理返回后 Read 实际文件（Rule 84.4；3h 双轮质检 103.2）。
2.5 [M] **收尾同步清理（Rule 127）**：方案切换残留扫描（`../sync-cleanup/scripts/check-sync-cleanup.sh`）+ 垃圾盘点（`../sync-cleanup/scripts/sweep-garbage.sh`，dry-run 默认）；证据行 progress [sync-cleanup]/[sweep] 行；纯文档/只读任务登记 SKIP:<理由>，禁口头跳过。
3. [M] 一致性/对齐核查：步骤 4「对齐必选步骤」+「终验强制对齐」，关联面四族+部署位+引用面零丢弃（Rule 103.6 同步核对清单/114）。
4. [M] 验证实跑：`bash scripts/check-complete.sh` + VC 逐条复验（Rule 84.1/84.5），失败即修禁 skip。
5. [M] 收口登记：progress 证据行 + 遗留项 + `sync-todos.sh --index`（S4）。
6. [M] 权威收录：收尾跑 `python3 ../authority-ledger/scripts/authorityctl.py collect --plan-dir <plan-dir>`，用户确认后 `--apply --select ... --confirm-user` 入库并 `check`；无新增用户授权登记 `SKIP:无新增用户授权`。

> **Rule 124 收尾精简**：[M] 任务大体完成后、步骤 4 验证实跑前执行 `lean-refine`（降复杂度/去冗余/清死代码），产出 `<plan-dir>/lean-refine-report.md` + 三项等价证据（E1 行为输出/E2 接口面/E3 引用完整性）；纯文档/单行修复登记 `SKIP:<理由>`，禁口头跳过。

## References

| 文档 | 触发 |
|------|------|
| `references/critical-rules.md`（Critical Rules 核心域——Rules 1-133 全集索引；其余 101 条归 12 卫星） | 触发：查规则时 |
| `references/plan-workflow-details.md`（分卷索引；机器全文=`scripts/rules-lookup.sh path plan-workflow-details`） | 触发：查工作流 |
| `references/completion-gate.md`、`goal-gate.md`、`todo-sync.md`、`worktree-isolation.md`、`spec-mode.md` | 触发：done/VC/Todo/Spec 时 |
| `references/methodology.md`、`review-prohibitions.md`、`review-report-template.md`、`skill-step-baseline.md` | 触发：解构/审查/报告时 |
| `references/longform-continuity-methodology.md` | 触发：长篇连续性时 |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part01.md` | 触发：命中 Rule 1,2,3,5,19,20,26 时按需读取（L2） |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part02.md` | 触发：命中 Rule 51,62,66 时按需读取（L2） |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part03.md` | 触发：命中 Rule 80-83 时按需读取（L2） |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part04.md` | 触发：命中 Rule 109,111-113 时按需读取（L2） |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part05.md` | 触发：命中 Rule 115-120 时按需读取（L2） |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part06.md` | 触发：命中 Rule 121-127 时按需读取（L2） |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part07.md` | 触发：命中 Rule 128-131 时按需读取（L2） |
| `${TASK_PLANNER_ROOT}/references/critical-rules-part08.md` | 触发：命中 Rule 132-133 时按需读取（L2） |
| `references/plan-workflow-part01.md`、`plan-workflow-part02.md`、`plan-workflow-part03.md`、`plan-workflow-part04.md` | 触发：查工作流分卷时 |
| `references/plan-workflow-details.md` §python-json-exec（执行期 JSON+Python 默认） | 触发：重复/结构化数据操作、批量文章 JSON、固定检查脚本、高频包选型时 |
