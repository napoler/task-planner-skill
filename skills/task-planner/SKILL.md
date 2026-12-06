---
name: task-planner
agent: executor
description: Use when planning, decomposing, or organizing multi-step projects or research tasks expected to require more than 5 tool calls. Also use when resuming work after /clear.
allowed-tools: "Read, Write, Edit, Bash, Glob, Grep, Agent, Skill, TodoWrite, TaskCreate, TaskUpdate, TaskList, TaskGet, AskUserQuestion, WebSearch, WebFetch"
user-invocable: true
# hooks: TOOL-ADAPTED — per-tool stubs register hooks; see ~/.zcode/skills/task-planner/SKILL.md
model: opus
---

**[P0]** 禁止跨项目污染 · 禁止虚构 · 修改前必须 Read 并展示 diff · 技能文件修改需逐项授权。发现缺失=STOP 报告，禁止补全。

<!-- SPEC-INLINE:BEGIN v=3 sha=8d88ec generated=spec-contract.py -->
### 加载期固定格式契约（P0 — 与机器门同源；写计划前必读）

| 契约 | 格式要求 | 正例 | 反例（写出即 attest 拒锁返工） |
|---|---|---|---|
| task_plan.md 派发型 Phase S-unit 表数据行 | 行首必须为 \| S<纯数字> \|（S 后紧跟纯数字，禁字母前缀/后缀/连字符） | `\| S1 \| 实施 \| code-assistant(haiku-1) \| a.py \| PASS \| 10min \| 1f/60l/10min \| 9列含粒度三值 \| pending \|` | `\| SU1 \|` `\| S-1 \|` `\| S1a \|` |
| S-unit 表头行 | 表头行以 \| ID \| 开头且整行含「执行体」字样，缺任一不计为有效表头 | `\| ID \| 目标 \| 输入 \| 执行体 \| 验收 \| 时长 \| 粒度 \| 风险 \| 状态 \|` | `\| ID \| 目标 \| 输入 \| （整行无执行体字样） \|` |
| S-unit 数据行执行体列（第 4 列） | 执行体列非空且不能写 -（继承或具体类型） | `code-assistant(haiku-1)` | `（空）` `-` |
| S-unit 数据行粒度三值列（第 8 列） | JSON 原生计划必填实值 Nf/Nl/Nmin，且 ≤2f/≤100l/≤15min；超限须行内「例外登记」放行 | `1f/60l/10min` | `（空，JSON 原生计划=拒锁）` `2h（格式不可解析）` `3f/60l/10min（超 2f 上限无例外登记）` |
| task_plan.md 🎯 Goal 单元表区块 | standard/full 档必须有 🎯 Goal 单元表区块；表头行含 goal-id 且六列关键词齐（goal-id/任务名/目标/完整验证方式/对应 S-unit/状态） | `## 🎯 Goal 单元表\n\| goal-id \| 任务名 \| 目标 \| 完整验证方式 \| 对应 S-unit \| 状态 \|` | `（standard 档缺整个区块）` `表头缺「完整验证方式」列关键词` |
| Goal 单元表数据行 goal-id 列 | goal-id 匹配 ^G([0-9]+)$ 且从 G1 起连续，禁 GU1/G-1/G1a | `G1` | `GU1` `G-1` `G2（跳号）` |
| Goal 单元表「完整验证方式」列（第 5 列） | 非空/非 - / 非 <占位符> / 禁含「检查没问题」类无据表述 | `bash scripts/check-spec-contract.sh → rc=0 且输出 4/4` | `（空）` `<TBD>` `检查没问题` |
| 子代理回执块（subagent-state 回执） | 回执块必须包含 8 字段（status/acceptance/files/evidence/checkpoint/findings_written/blockers/confidence），行首锚定 ^[[:space:]]*<field>:；缺字段/契约外字段/块尾附加/值域越界均违规 | `status: done
acceptance: 1/1 pass
files: none
evidence: bash -n ok
checkpoint: /p/subagent-state/1.md
findings_written: none
blockers: none
confidence: HIGH` | `缺 status 行（8 字段不全）` `status 与 acceptance 之间插入 summary: 契约外字段` |
| Subagent Handoff 登记表 failed/timeout 行（task_plan.md） | Handoff 登记表中状态含 failed 或 timeout 的行必须回填 checkpoint 路径且对应检查点文件存在，并填写 rescue 挽救档位留痕；enforce 档违规 exit 1 | `\| 1 \| executor \| failed \| /abs/subagent-state/1-executor.md \| ①改派:done \|` | `failed 行 checkpoint 列为空或 -（无检查点续跑证据）` `failed 行 rescue 列空（无挽救档位留痕）` |
| sync-cleanup changes 处置登记（action 字段） | 命中已声明旧方案关键词后，changes 段必须登记处置：resolved: 后证据剥空格非空，或 keep: 清单与命中路径有前缀/子串交集；enforce 档未处置 exit 1 | `resolved: 已删除旧符号引用并通过 grep 复核` | `unresolved:...（仅子串含 resolved: 但非段首标记，不算处置）` `resolved:   （证据为空壳）` |
| plan-template-kit 模板谱系头（template-lineage spec_version） | 模板文件必须携带 template-lineage: 头且 spec_version=N 与当前 kit spec_version 一致；OUTDATED/MISSING 判为失败（exit 1） | `<!-- template-lineage: plan-template-kit@x.y.z spec_version=3 ... -->` | `缺 template-lineage: 头（MISSING）` `spec_version=1 但当前 spec_version=3（OUTDATED）` |
| verification.md 终验结论行（outcome） | verification 文本必须包含真实 outcome 行（跳过含 ` / ` 的模板示例行）；取最后一个真实 outcome；BLOCKED 必须紧邻 confirmed:true，否则 rc1 | `outcome: COMPLETE` | `缺 outcome 行（无真实结论）` `outcome: BLOCKED 但无 confirmed:true（未获用户确认）` |
| verification.md VC 条目与 Verify command 成对绑定 | 每个 VC-N 条目必须存在成对的 **Verify command**: 行且命令文本非真空（可判定）；缺命令/真空命令为违规 | `- [x] VC-1 ...
  - **Verify command**: `bash scripts/check-x.sh`` | `VC-1 条目存在但无 **Verify command**: 行` `**Verify command**: （空/真空命令）` |
| task_plan.md R/VC 映射表与 VC 段解析行格式 | R/VC 覆盖核对依赖可解析的 R 行、映射表行、VC 行；行格式须匹配解析正则，否则 R→VC 双向覆盖无法机械判定 | `- **R1**: ...
\| R1 \| VC-1, VC-2 \|
- [ ] VC-1 ...` | `R 行不符合 - **R<n>**: 格式（解析漏检）` `映射表行 R 列不可解析或 VC 列为空` |
| evidence/*.out 机器落盘痕迹头（VC 编号 + ISO8601 时间戳） | evidence/*.out 机器落盘痕迹必须在头 3 行内包含 VC 编号与 ISO8601 时间戳；缺任一则判定不可辨识（degraded） | `# VC-1
# 2026-12-05T10:00:00Z
<command output>` | `头部缺 VC-N（无法绑定到具体 VC）` `头部缺 ISO8601 时间戳（无法判定新鲜度/时序）` |

反例即门拒锁判例（如 SU1 不被门正则识别→数据行 0→拒锁）；提示级（不阻断）契约用 `python3 scripts/spec-contract.py list` 查看。权威源 `spec/format-contracts.json`，本区块由其渲染（sync 写入），禁手工编辑本区段。
<!-- SPEC-INLINE:END -->
**完成总结（S58）**：交付前输出四字段中文总结——已完成事项 / 产出文件清单 / 遗留问题 / 下一步建议（≥2 条）；字段名逐字使用，禁用「应该没问题/已成功」等模糊语。

## TOP0 编码行为六原则（排序优先于一切其它规则）
动手前先思考→简洁优先→精准改动→先定可验证成功标准再推进→交付必答（做了什么/如何验证/未完成与风险）。冲突仲裁：与任意其它规则冲突以本六原则为准；唯一例外=用户当前显式指令（P0-1）与安全红线（§五）。详见 `references/critical-rules.md` 顶部「TOP0 第一原则」区块。

## 方法论引导（加载即生效，遇事先过再动手）
- **第一性原理·终态先行**：先写"解决后的可观察结果"；写文档/过指标/加门都是手段，不是终态。
- **根因+核心冲突（5 Whys/TOC）**：只认一个主断点，连问为什么到不可再分；其余归副作用，禁到处撒网改。
- **TRIZ 矛盾分离**：两难（保内容 vs 达指标、加载链 vs 新文档）先找分离原理，禁取舍式删除。
- 反演/预演失败、可证伪验证与判例 → `methodology.md` §加载面引导（触发：需展开某方法时）
- **第一性原理落地闸（Rule 132 方案对比卡）**：修复方案动手前必须先登记方案对比卡（findings 登记 [correct:<id>] + [solution-card:<id>] 配对，门=scripts/check-solution-card.sh），根因消除×最小改动面优先，跨层歧义报用户拍板；条款=critical-rules-part08.md Rule 132，守护=selftest-solution-card.sh

**Goal**：产出结构化 `task_plan.md`（含 Phases/VC/V-N），按 phase 推进，全 phase complete 后逐条复验 VC，交付 COMPLETE/PARTIAL/BLOCKED。**每轮锚定**：每次回答前先复述当前任务 Goal 与 Requirements 首条用户原话（≤2 行）；锚不明先读 plan-state.json，禁凭摘要继续。恢复/纠偏/接手前先读 `authority/INDEX.md` + `authorityctl brief`；active 权威与当前方向冲突 → 按 Rule 80.12 停止并引条目 ID。

## 定位：planctl.py 驱动的四文件罗盘（P0）
> **核心定位**：本技能 = 四文件罗盘的唯一管理域；唯一执行引擎与唯一写入口 = `scripts/planctl.py`（状态/语义变更必须经 `planctl.py <subcommand>` + `render`；`plan-state.json` = 唯一权威源；四视图禁手工 Edit/Write（render 覆盖）；knowledge-brief.md 链外专档（Rule 62））。四文件 = 主代理↔子代理唯一协议介质（Rule 62.1）。定位演进 → §positioning-details；触发：确认写入口时
> **非核心域分层**：派发→task-dispatch；纪律→task-discipline；媒体→media-planner（Rule 47,49,50）；Rule 82 禁回潮禁镜像。
**分流铁律**：状态→`planctl set/add`（Rule 19.6）；调研→findings；动作/测试→actions/errors；知识→knowledge-brief.md（Rule 62 门控）；写入本体=planctl 子命令；外部内容只进 findings.md（Rule 20.2）；结论禁只留会话记忆（Rule 19.1）。**范围边界（Rule 118）**：`scope-set` 声明，`check-scope.sh` 拦截越界，`scope-extend` 须批准+登记。
- **执行期数据操作默认（JSON+Python）**：执行中遇结构化数据的创建/存储/读取/修改/校验/批量生成/未来重跑（文章字段、检查清单、抽取结果、临时任务数据、技能改造数据资产等）→优先 **JSON 承载数据（固定字段、可校验、可 diff）+ Python 脚本承载操作**（`argparse` CLI，按需 `init/add/get/update/list/check/render`，`--dry-run`，校验失败 rc!=0，原子写 tmp+fsync+`os.replace`）；一次写脚本，后续填数据/传参复跑。Markdown 仅叙事/人读说明；禁 `python3 -c`/heredoc 手拼改 JSON。task-planner 自身 `scripts/*.py` 仍 stdlib-only（`jsonschema` 仅 optional warn/degrade）；任务脚本可按需复用高频包（先确认环境、最小安装）。详见 `references/plan-workflow-details.md` §python-json-exec（触发：重复/结构化数据操作、批量文章 JSON、固定检查脚本时；关键词：JSON Python 脚本 原子写 高频包）。

## 工作流（计划制作与终验细则 → 详见 `references/plan-workflow-details.md`；触发：执行计划/Phase/终验任一环节时）
- 计划制作：初始化（45min 硬兜底；进度产出基线登记（Rule 111））/隔离/审计门（Rule 109）/确认（VC 可执行 Rule 84.1；Rule 70）/共享内容追踪检查点（Rule 30）/Phase 循环/终验步骤 → §计划制作循环
- 思维方法论解构（T1-T5；Poka-Yoke §R1/R2；`references/methodology.md`）→ §methodology-t1-t5
- 新指令统一收口序列：①逐字落盘 user-session-log.md+理解镜像 ②D/A/B/C/E 判定 ③指令理解迭代（28.2.2） ④文档同步 ⑤Todo S5 ⑥Rule 103.6 衔接 ⑦用户明确授权/禁令/裁决 → authority-ledger 收录（Rule 80.9-80.13，逐字引文+--confirm-user，缺引文不收） → §inbound-instruction-screen
- Phase 锚面：Rule 25 委派检查点（使用点标注速查；task-dispatch 兜底）；变更类型判定（Rule 74 三判门）；上下文卫生（Rule 29）；3h 双轮质检（Rule 103）（103.6 同步核对清单；回写再核 103.6 同步核对清单）；[DRIFT CHECK] 派发 drift-checker（Rule 61/64，留痕三件套）；Code Review Gate（轻 diff 单轮·重 diff 多轮）；防倒退终检（Rule 111/106.8）；全文档收尾回读梳理（Rule 84.14）；收尾降复杂度精简（Rule 124 / lean-refine）；思考型工作委派（Rule 126：根因/方案/调研/提案/审查默认派子代理、Read-escort 伴飞；详见 references/analysis-delegation.md，触发：分析/调研/提案委派与子代理技能伴飞时；关键词：分析委派 Read-escort brainstorming）
- 终裁 T1-T5→`decision-arbiter`（Rule 69）；实现类默认 worktree → 详见 `references/worktree-isolation.md`；主进程一律 `Agent()` 派发（Rule 25,52,59,68,96；`check-delegation.sh` 拦截白名单外）；触发：隔离决策
- Rule 123 工作树强制门：判定按**路径类别**（PROTECTED/IMPL/UNKNOWN→REQUIRED，LEDGER/过程文档→EXEMPT），不看体积；Write/Edit 与 Bash 写通道同门（`check-worktree-gate.sh`）；豁免只认 linked worktree 或用户终端 `allow-direct.sh` 令牌；终验 `check-complete.sh` WORKTREE-CLOSE 阻断“未声明隔离”逃逸。触发：改 skills/**、AGENTS.md、agents/*.md、hook 配置或任何 shell 落盘时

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
<!-- 纪元锚 1-133 宽容；Rule 133 落地后纪元字面同步 -->
Rules 1-133 全集索引：核心 32 条（全文见 `references/critical-rules-partNN.md`（八卷全文见 `references/critical-rules-part01.md`…`critical-rules-part08.md`）；`critical-rules.md` 为索引）；其余 101 条已按域迁至上表 12 卫星（133-32=101；含 Rule 103 双轮索引核查与同步完整性域、Rule 108 交叉验证等）——非核心域勿展开（Rule 82）。摘要 → §critical-rules-summary-a <!-- 2026-12-06 task-solution-card-gate-20261206 对齐实态：纪元 131→132→133（Rule 132 落地+并行 Rule 133 已先落地,合并纪元对账 133,核心 30→32 含 132/133 双落地），卫星 101 不变 --> <!-- 历史：2026-12-05 task-research-budget-gate-20261205 对齐实态：纪元 129→130（Rule 130 调研先行与来源等价落地,task-research-first-20261205）→131（Rule 131 主进程调研隔离与双阈值预算落地,原编号 130 并行冲突消解让位并重编号 130→131,task-research-budget-gate-20261205），其余 99→101（131-30） --> <!-- 历史：2026-12-05 task-gitbaseline-ledger-20261205 纪元 128→129（Rule 129 落地），其余 98→99（129-30） -->
- **Rule 26 质量优先于速度**：6 类降质可观察触发+确定性惩罚（回炉→PARTIAL→BLOCKED），伪造证据无豁免
- **Rule 51 需求覆盖与完成声称**：逐字锚+R→VC；未测试禁声称完成；51.14 档位自证
- **Rule 62 四文件罗盘数据流转**：读写契约不可收窄+调研双落盘+kb 门控
- **Rule 66、Rule 80/81/82**：Goal 单元表六列；user-session-log append-only+决策前读取纪律（80.8）；archive-plan；禁回潮禁镜像

## Scope / Goal Gate / Completion Gate
- Scope：`check-scope.sh Write "<file>" task_plan.md`；越界出口=Rule 74 变更标注。Goal Gate：VC 表+可执行命令（Rule 84.1/84.3）。Completion Gate：子代理 "done" 后 Read 验证（Rule 84.4）。

## I/O 契约与协同路由
- 输入=任务/CWD/plan；输出=草稿+plan/错误/[x]+验证。`chain_mode` 默认 `single`（`reference.md` §Chain Handoff Contract）；协同=`../plan-collab-router/references/skill-collaboration.md`

## 结构化状态操作 SOP（JSON 权威源）
- 机器门 `check vc-nonvacuous|rvc|audit|evidence` → `PLANCTL CHECK`（权威源与派生关系见 §定位）。
- 命令表/示例/索引/备份 → 详见 `references/plan-workflow-details.md`；触发：查 planctl 细节时

修改完成后强制对齐：核对关联面四族+部署位+引用面，终验强制对齐留痕（对齐核查）。

## 交付前必要步骤（P0，Rule 120；细则见 `references/skill-step-baseline.md`）
1. [M] 读输入实物：初始化与 Phase 3 前 Read 现状（Rule 19.1）。
2. [M] 产出回读：子代理返回后 Read 实际文件（Rule 84.4；3h 双轮质检 103.2）。
2.5 [M] **收尾同步清理（Rule 127）**：方案切换残留扫描（check-sync-cleanup.sh）+ 垃圾盘点（sweep-garbage.sh，dry-run 默认）；证据行 progress [sync-cleanup]/[sweep] 行；纯文档/只读任务登记 SKIP:<理由>，禁口头跳过。
3. [M] 一致性/对齐核查：步骤 4「对齐必选步骤」+「终验强制对齐」，关联面四族+部署位+引用面零丢弃（Rule 103.6 同步核对清单/114）。
4. [M] 验证实跑：`bash scripts/check-complete.sh` + VC 逐条复验（Rule 84.1/84.5），失败即修禁 skip。
5. [M] 收口登记：progress 证据行 + 遗留项 + `sync-todos.sh --index`（S4）。
6. [M] 权威收录：收尾跑 `python3 ../authority-ledger/scripts/authorityctl.py collect --plan-dir <plan-dir>`，用户确认后 `--apply --select ... --confirm-user` 入库并 `check`；无新增用户授权登记 `SKIP:无新增用户授权`。

> **Rule 124 收尾精简**：[M] 任务大体完成后、步骤 4 验证实跑前执行 `lean-refine`（降复杂度/去冗余/清死代码），产出 `<plan-dir>/lean-refine-report.md` + 三项等价证据（E1 行为输出/E2 接口面/E3 引用完整性）；纯文档/单行修复登记 `SKIP:<理由>`，禁口头跳过。

## References

| 文档 | 触发 |
|------|------|
| `references/critical-rules.md`（Critical Rules 核心域——Rules 1-133 全集索引；其余 101 条归 12 卫星） | 触发：查规则时 |
<!-- 2026-12-05 task-research-first-20261205 演进段：纪元 129→130（Rule 130 调研先行与来源等价落地） -->
| `references/plan-workflow-details.md`（分卷索引；机器全文=`scripts/rules-lookup.sh path plan-workflow-details`） | 触发：查工作流 |
| `completion-gate.md`、`goal-gate.md`、`todo-sync.md`、`worktree-isolation.md`、`spec-mode.md` | 触发：done/VC/Todo/Spec 时 |
| `methodology.md`、`review-prohibitions.md`、`review-report-template.md`、`skill-step-baseline.md` | 触发：解构/审查/报告时 |
| `longform-continuity-methodology.md` | 触发：长篇连续性时 |
| `references/critical-rules-part01.md`…`critical-rules-part08.md`（实际覆盖：part01 1,2,3,5,19,20,26；part02 51,62,66；part03 80-83；part04 109,111-113；part05 115-120；part06 121-127；part07 128-131；part08 132-133；权威索引见 `critical-rules.md`） | 触发：查规则分卷时 |
| `references/plan-workflow-part01.md`、`plan-workflow-part02.md`、`plan-workflow-part03.md`、`plan-workflow-part04.md` | 触发：查工作流分卷时 |
| `references/plan-workflow-part04.md` §python-json-exec（执行期 JSON+Python 默认） | 触发：重复/结构化数据操作、批量文章 JSON、固定检查脚本、高频包选型时 |
