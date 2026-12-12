---
name: task-planner
agent: executor
description: Use when planning, decomposing, or organizing multi-step projects or research tasks expected to require more than 5 tool calls. Also use when resuming work after /clear.
user-invocable: true
# hooks: TOOL-ADAPTED — per-tool stubs register hooks; see /<skills-root>/task-planner/SKILL.md
model: opus
---
<!-- S87 入口预算: 本文件 ≤50000B 硬门; 超限先压缩表述再外迁 references（外迁块留自足核心；核心规范不得因预算外置，S93 J5 优先） -->
> Standard 87 细则: ~/.zcode/skills/skill-fix/references/standard-87-entry-budget.md（部署位可达；源码侧 skills/skill-fix 不存在；触发: 入口超限/追加条款前）

**[P0]** 禁跨项目写入→违安全底线→只动当前项目，跨项目先获授权；禁虚构→无执行/产出/验证三证据不称完成；禁未 Read 就改→盲写覆写风险→先 Read 再 Edit+diff 展示；禁补全缺失→掩盖真实缺口→STOP 报告；技能文件修改需逐项授权。

## 🔴 铁律（违反即终止）
### 铁律 1：无三证据不称完成
- **未取得"执行证据 + 产出证据 + 验证证据"三者，禁输出"已完成/已修复/已通过"任何措辞**；缺证据只能报进行中或 BLOCKED。
- **禁把"应该没问题/差不多/已验证"当证据**——含此类措辞的完成声明一律视为未验证。
### 铁律 2：跨项目与保护区写入必须先授权
- **写入目标不在当前项目根内，或命中 skills/ 目录下任何文件 / AGENTS.md / agents/*.md / hook 配置，未获用户逐项授权即停手**；`tmp/`、`output/` 机械写属已豁免范围，不在此列。
- **禁以"顺手统一/效率高"为由扩大范围**——范围外的每一行改动都算越权。
### 铁律 3：唯一写入口不绕过
- **四文件（task_plan/progress/verification/findings）只经 `python3 <skill>/scripts/planctl.py` 写入，禁 Edit/Write/sed/echo 直接落盘**；派生视图一经手改即判违规。
### 铁律 4：不静默降级
- **任何校验、命令、子代理失败必须显式报错并保留现场**；`|| true`、`2>/dev/null` 吞错、默认值掩错均判违规，须按失败分支 STOP 或按降级链换道并登记。

**红旗（出现即 STOP 自查）**：「应该没问题」「先跑通再说」「只改一点点不算越界」「这个文件顺手也改一下」「失败了但不影响交付」——命中任一=违规征兆，停手报告。


<!-- SPEC-INLINE:BEGIN v=3 sha=29b843 generated=spec-contract.py -->
### 加载期格式契约（P0 — 与机器门同源；格式=CLI 产出，模型零手写）
- **禁令**：四文件格式全由 python3 scripts/planctl.py render 产出，**禁手写** md；值违规在同入口 add/set 即拒收（报错内嵌正例），按示例修值重发，禁手改派生视图。
- **供值速查（data 型值级；同入口 entry_check 校验）**：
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
- **render 型契约**（s-unit-table-header、goal-table-block-header、rescue-chain-handoff、template-lineage-version、verdict-outcome-line、rvc-mapping-lines）：格式由 render/门保证，不陈列行级正反例；完整契约见 `references/format-contracts-full.md`。
<!-- SPEC-INLINE:END -->
**完成总结（S58）**：交付前输出四字段中文总结——已完成事项 / 产出文件清单 / 遗留问题 / 下一步建议（≥2 条）；字段名逐字使用，禁用「应该没问题/已成功」等模糊语。

## TOP0 编码行为六原则（排序优先于一切其它规则）
动手前先思考→简洁优先→精准改动→先定可验证成功标准再推进→交付必答（做了什么/如何验证/未完成与风险）。冲突仲裁：与任意其它规则冲突以本六原则为准；唯一例外=用户当前显式指令与安全红线。

## 方法论引导（加载即生效，遇事先过再动手）
- **第一性原理·终态先行**：先写"解决后的可观察结果"；写文档/过指标/加门都是手段，不是终态。
- **根因+核心冲突（5 Whys/TOC）**：只认一个主断点，连问为什么到不可再分；其余归副作用，禁到处撒网改。
- **TRIZ 矛盾分离**：两难（保内容 vs 达指标、加载链 vs 新文档）先找分离原理，禁取舍式删除。
- **反演/预演失败**：动手前预演失败路径与可证伪验证点，把不确定性前移；展开方法见 `references/methodology.md`；触发：动手前做失败预演或需 FMEA/Poka-Yoke 模板时。
- **第一性原理落地闸**：动手前登记方案对比卡，优先选最小改动面方案（改哪些、为什么、风险点），禁未对比直接大改。
- **否定召回闸**：任何方案/选项呈报前先回顾既有否定项与用户禁令，生成肯定/否定双锚召回，否锚复发即停；触发：纠正、2+ 方案、上抛裁决。
- **3-strike**：同一方法失败 2 次即换道/升级，禁死磕；**双轮质检**：交付前两轮独立核对；**DRIFT**：阶段切换/收到纠正/压缩恢复后重读目标卡自查漂移。

## 核心执行链：Superpowers/OpenSpec 入口（P0 — 每任务必走）
> 用户裁决「核心步骤文本化+架构移交」；Why=此前唯一路由行在「卫星按需激活」表，部署薄壳三词命中 0，端点加载面不可见；原话=两族作为推进引擎从未被有效激活，须深层修正。
1. [M] **技能入口先行**：收到任务的第一个动作 = `Skill(skill="using-superpowers")`；扫描技能面，命中即经 `Skill()` 实际调用，禁只在文本中提及。
2. [M] **专业内容移交**：设计/头脑风暴/方案选型 → `Skill(skill="brainstorming")`，承接物=选项/设计文档；需求规格/变更/规格化管理 → 先 CLI 探针再 `Skill(skill="openspec-explore")` / `Skill(skill="openspec-propose")` 等，承接物=change 目录/spec 产物。task-planner 只做忠实记录者与调度者，禁把两族内容复制进本仓。
3. [M] **协同评估**：计划期经 `Skill(skill="plan-collab-router")` 按复杂度与三族判定矩阵择一或叠加；嵌入与移交互斥，CLI 缺失标「不可接管」并登记。
4. [M] **承接物登记**：上述调用产物经 `planctl add` 登记到 actions/findings（或链外专档 user-session-log.md），无承接物=未执行本步；禁手改 render 派生视图。
> 本段为强制核心步骤，不是「卫星按需激活」路由行；未激活任何卫星也必须执行。细则：`../plan-collab-router/references/skill-collaboration.md`。

## 模板执行链（P0 — 计划初始化必走）
> 用户原话「模板调用步骤基本没出现、看不到模板使用、搁置风险」；历史锚 task-template-catalog-20261122:27 要求把脚本用法+示例写入 SKILL.md、task-tplsys-upgrade-20261117:12 要求先扫项目/用户模板再匹配执行。Why=源仓模板只有卫星表 2 行+引用表，部署薄壳只有路径行，机械入口从未进加载面。
1. [M] **模板清单发现**：动笔前先跑 `bash scripts/template-catalog.sh list --json --scope all --include-installs`（轻量清单可用 `bash scripts/init-session.sh --list`），拿到项目级→用户级→内置模板的名称/简介/适配场景/功能；禁凭记忆或目录直觉选类型。
2. [M] **选型调用**：`Skill(skill="plan-template-kit")`，按 `../plan-template-kit/references/template-mapping.md` §一决策树匹配 template_type；同名 JSON（source=json、preferred=true）优先于 legacy MD，项目级覆盖内置。
3. [M] **落计划**：在 `plans/<task-id>/` 内执行 `bash <skill>/scripts/init-session.sh <project> <template_type> <tier>`；有 JSON 权威模板时用 `python3 <skill>/scripts/planctl.py init --plan-dir <plan-dir> --task-id <id> --tier <tier> --template-json <path>` 写 template_ref/template_doc/template_checks（勾选唯一权威源，禁手改派生 MD）。
4. [M] **门控与承接物**：`bash <skill>/scripts/check-template-type.sh <plan-dir>/task_plan.md` 必须 rc=0；`plan-state.json` 的 template_type/template_ref/template_checks 即承接物，缺失=未执行本步；禁手改 render 派生视图。
5. [M] **沉淀按需**：仅当清单无适配类型时才 `Skill(skill="plan-template-advisor")` 产出候选，用户审核授权后才落盘；禁 silent 新建造成双源漂移。
> 本段为强制调用步骤，不是「卫星按需激活」路径表；未激活任何卫星也必须执行。细则：`../plan-template-kit/references/template-guide.md`。

## 方案隔离审查链（P0 — 方案/计划呈用户前必走）
> 用户原话「放在子代理中做一个审查」「所有方案都不是跳过审核的缘由 必须要求走审核」。
1. [M] **初稿不直呈**：任何方案/计划稿（含 plan mode 稿）未经独立审查，禁呈用户或请求批准（含 ExitPlanMode）。
2. [M] **派发独立审查**：`Agent(subagent_type="critic")`（降级链 109.2）独立上下文只读；prompt 带 Rule 109（`${TASK_PLANNER_ROOT}/../verification-gate/references/critical-rules-verification.md`，首动作 Read，含透镜 109.9）+ 初稿全文 + 用户逐字原话。
3. [M] **零跳过、改必复审**：全 tier 必审，无任何跳过理由；修改后必复审达 0C/0I，再呈用户。
> 强制核心步骤，非按需路由行。细则：Rule 109 与 `${TASK_PLANNER_ROOT}/references/plan-workflow-part01.md`。

## 迭代对齐回顾（P0）

1. [M] 每轮首行记「做什么+服务原话哪句」，答不出=不做
2. [M] 满2轮调task-drift-guard:锚=user-session-log逐字原话（未建补建；plan mode引原文回填），结论呈用户
3. [M] ⚠️/🔴或字面外新项=暂停逐条请示；完成=原话逐字对照，0C/0I/门绿仅准入。细则=task-drift-guard §64.8

**Goal**：产出结构化 `task_plan.md`（含 Phases/VC/V-N），按 phase 推进，全 phase complete 后逐条复验 VC，交付 COMPLETE/PARTIAL/BLOCKED。
**每轮锚定**：每次回答前先复述当前任务 Goal 与 Requirements 首条用户原话（≤2 行）；锚不明先读 plan-state.json，禁凭摘要继续。
**决策前回顾**：修改方向/上抛裁决前先读 `authority/INDEX.md`（+ 用户会话逐字专档）；active 权威与当前方向冲突 → 停止并引条目 ID，禁带着冲突继续。

## 定位：planctl.py 驱动的四文件罗盘（P0）
> **核心定位**：本技能 = 四文件罗盘的唯一管理域；唯一执行引擎与唯一写入口 = `scripts/planctl.py`（状态/语义变更必须经 `planctl.py <subcommand>` + `render`；`plan-state.json` = 唯一权威源；四视图禁手工 Edit/Write（render 覆盖）；knowledge-brief.md 为链外专档）。四文件 = 主代理↔子代理唯一协议介质。定位演进 → 详见 `references/plan-workflow-part04.md` §positioning-details；触发：确认写入口时
> **非核心域分层**：派发→task-dispatch；纪律→task-discipline；媒体→media-planner；禁回潮禁镜像。
**分流铁律**：状态→`python3 <skill>/scripts/planctl.py set/add`；调研→findings；动作/测试→actions/errors；知识→knowledge-brief.md；写入本体=planctl 子命令；外部内容只进 findings.md；结论禁只留会话记忆。**范围边界**：`scope-set` 显式声明范围，越界写入须被拦截；`scope-extend` 须批准+登记。
- **执行期数据操作默认（JSON+Python）**：结构化数据→JSON 承载+Python 脚本；Markdown 仅叙事；禁 `python3 -c`/heredoc 手拼 JSON。（触发：结构化数据操作/批量 JSON/检查脚本/高频包选型时读 `references/plan-workflow-details.md` §python-json-exec）

## 工作流（计划制作与终验细则 → 详见 `references/plan-workflow-details.md`；触发：执行计划/Phase/终验任一环节时）
- 计划制作：初始化（45min 硬兜底；进度产出基线登记）/隔离/审计门/确认（VC 可执行）/共享内容追踪检查点/Phase 循环/终验步骤 → 详见 `references/plan-workflow-part01.md` §计划制作循环
- 思维方法论解构（T1-T5；Poka-Yoke 防错；`references/methodology.md`）→ 详见 `references/plan-workflow-details.md` §methodology-t1-t5
- Phase 锚面：委派/变更/上下文/双轮质检/DRIFT/Code Review/防倒退/回读/收尾精简/思考型工作委派（触发：读 `references/plan-workflow-part02.md`；委派 `references/analysis-delegation.md`；隔离 `references/worktree-isolation.md`）
- 终裁 → `decision-arbiter`；实现类默认 worktree 隔离 → 详见 `references/worktree-isolation.md`；主进程一律 `Agent()` 派发（白名单外派发被拦截）；触发：隔离决策
- 工作树强制门：判定按**路径类别**（保护区/实现类/未知→须隔离，台账/过程文档→豁免），不看体积；Write/Edit 与 Bash 写通道同门；豁免只认 linked worktree 或用户终端显式令牌；终验阻断"未声明隔离"逃逸。触发：改 skills/**、AGENTS.md、agents/*.md、hook 配置或任何 shell 落盘时

## 新指令收口（收到新指令第一动作）
⓪**技能入口先行**：按 §核心执行链调用 `Skill(skill="using-superpowers")` 并扫描技能面，命中即实际调用+承接物，禁只在文本中提及；①**逐字落盘**：写进 user-session-log.md（append-only，只追加不改写）；②**理解镜像**：复述用户原话+我的理解；③**D/A/B/C/E 判定**：A 无影响 / B 扩展 / C 矛盾 / D 新任务边界 / E 取消撤销；④**理解迭代**：理解有偏即重解方向再动；⑤**文档同步**：task_plan/Phase/VC/范围随判定同步；⑥**Todo 落盘**；⑦**授权入账**：用户授权/禁令/裁决→authority-ledger（缺逐字引文不收）。B/C/D/E 一律先落盘后执行；口头接受不落盘=违规。

## 卫星激活目录（按需激活；触发：定位某项能力归属卫星时）

| 卫星 id | 一句话职责 | 触发条件 |
|---------|-----------|---------|
| task-dispatch | 派发/拆分/粒度校验/代码编辑隔离/使用点标注 | 需派发子代理或拆分任务单元时 |
| task-discipline | 执行纪律/错误闭环/证据/git 安全 | 涉及纪律约束、错误复盘、证据链或 git 操作时 |
| media-planner | 媒体制作任务的媒体轴拆分与执行体路由 | 视频/图片/剧集等媒体创作任务 |
| plan-template-advisor | 模板适配与沉淀评估 | 需选模板或判断是否沉淀新模板时 |
| plan-research-router | 调研路由与反推诿 | 需外部调研/事实核查时 |
| plan-template-kit | 模板选取/沉淀入库/难度分级 | 模板生命周期与难度分级时 |
| plan-collab-router | comet/OpenSpec/superpowers 协同路由 | 每任务按 §核心执行链强制评估；细则按需查（非仅「需…时」） |
| plan-cost-guard | 成本控制 | 预算敏感或大规模执行时 |
| plan-resume | 计划续推 | 恢复中断计划时 |
| progress-tracker | 共享内容认领追踪 | 多主体共享内容需追踪时 |
| task-drift-guard | 漂移检测与偏移检查子代理化 | 阶段切换/收到纠正后 |
| verification-gate | 验证全链路 | 声明完成或终验时 |
| authority-ledger | 用户一手授权/禁令/裁决收录与检索 | 收到用户授权/禁令/裁决时 |

> 激活机制：模板/计划通过 `activations` 声明本轮激活哪些卫星（`- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`）；hook 只注入已激活卫星的一句话职责与触发面，未激活卫星零注入。机制零内容域写死，项目侧可追加。

## Scope / Goal Gate / Completion Gate
- Scope：显式声明可写范围，越界写入被拦截，越界出口=变更标注。
- Goal Gate：VC 表 + 可执行命令（判据可跑、可证伪）。Completion Gate：子代理 "done" 后必须 Read 实际产出验证。

## I/O 契约与协同路由
- 输入=任务/CWD/plan；输出=草稿+plan/错误/[x]+验证。`chain_mode` 默认 `single`（技能根 `reference.md` §Chain Handoff Contract）；协同=`../plan-collab-router/references/skill-collaboration.md`；**强制入口与承接物登记 = §核心执行链（P0）**

## 结构化状态操作 SOP（JSON 权威源）
- 机器门 `check vc-nonvacuous|rvc|audit|evidence` → `PLANCTL CHECK`（权威源与派生关系见 §定位）。
- 命令表/示例/索引/备份 → 详见 `references/plan-workflow-details.md`；触发：查 planctl 细节时

修改完成后强制对齐：核对关联面四族+部署位+引用面，终验强制对齐留痕（对齐核查）。

## 交付前必要步骤（P0；细则见 `references/skill-step-baseline.md`）
1. [M] 读输入实物：初始化与 Phase 3 前 Read 现状。
2. [M] 产出回读：子代理返回后 Read 实际文件；交付前双轮质检。
2.5 [M] **收尾同步清理**：方案切换残留扫描 + 垃圾盘点（dry-run 默认）+ 同步清理（证据行 progress `[sync-cleanup]`/`[sweep]` 行）；纯文档/只读任务登记 `SKIP:<理由>`，禁口头跳过。
3. [M] 一致性/对齐核查：**先调用 `Skill("alignment-task")` 执行独立对齐任务**——从本次变更集推导四族，产出 `<plan-dir>/alignment-report.json`（结构化 `open_count`）+ 人读报告，并调 `Skill("alignment-review")` 审查；`open_count==0` 才允许出 outcome，有 open 缺项先修再重跑。关联面四族+部署位+引用面零丢弃。
4. [M] 验证实跑：终验门 + VC 逐条复验，失败即修禁 skip。
5. [M] 收口登记：progress 证据行 + 遗留项 + `sync-todos.sh --index`。
6. [M] 权威收录：收尾跑 `authorityctl.py collect`，用户确认后 `--apply --select ... --confirm-user` 入库并 `check`；无新增用户授权登记 `SKIP:无新增用户授权`。
7. [M] **回合收尾纪律（Rule 125）**：回合不得以“接下来/下一步/我将……”文字收尾；任务未达终态时必须在本回合执行 task_plan.md 顶部 `▶ 现在做` 的命令后再收尾；计划模式完成计划必须调用 ExitPlanMode。

> **收尾精简**：[M] 任务大体完成后、验证实跑前执行 `lean-refine`（降复杂度/去冗余/清死代码），产出 `<plan-dir>/lean-refine-report.md` + 三项等价证据（E1 行为输出/E2 接口面/E3 引用完整性）；纯文档/单行修复登记 `SKIP:<理由>`，禁口头跳过。

## 文件体系与 knowledge
- 计划目录权威源 `plan-state.json` + 派生视图 `task_plan.md`/`progress.md`/`verification.md`/`findings.md` + 逐字专档 `user-session-log.md`（append-only，决策前必读）。
- knowledge-brief.md = 链外知识专档（任务知识库对齐与沉淀），不入四文件派生链；外部内容只进 findings.md，防注入放大。
- 跨会话中间产物用 session-kv；结论落计划账本与文件，禁只留会话记忆。

## 交互 hook（ZCode UserPromptSubmit）
- 活跃计划存在时注入结构感知复诵块（Goal / Next Step / Current Phase / 已激活卫星职责与触发面 / Spec 基线），按计划文件 mtime 变更 + 轮次兜底节流；只注入**已激活卫星**，未激活卫星零注入，不注入任何规则条款正文。
- 纠正/取消指令自动登记 user-session-log（append-only，只追加不改写），注入块提示先确认差异再执行；计划锁定后仅追加 user-session-log，不回写 plan-state。

## References

| 文档 | 触发 |
|------|------|
| `references/plan-workflow-details.md`（分卷索引；机器全文=`../task-discipline/scripts/rules-lookup.sh path plan-workflow-details`） | 触发：查工作流 |
| `../verification-gate/references/critical-rules-verification.md` Rule 84.3/84.4/84.5（VC 规则 / 子代理验证 / 终验复验权威全文） | 触发：声明 done 需复核产出、设计 VC 或终验复验时 |
| `references/completion-gate.md`、`goal-gate.md`（指针文件，正文在上一行卫星） | 触发：仅需确认迁移去向时 |
| `references/todo-sync.md`、`worktree-isolation.md`、`spec-mode.md` | 触发：Todo 同步/隔离决策/Spec 模式时 |
| `references/methodology.md`、`review-prohibitions.md`、`review-report-template.md`、`skill-step-baseline.md` | 触发：解构/审查/报告时 |
| `references/longform-continuity-methodology.md` | 触发：长篇连续性时 |
| `references/plan-workflow-part01.md`、`plan-workflow-part02.md`、`plan-workflow-part03.md`、`plan-workflow-part04.md` | 触发：查工作流分卷时 |
| `references/plan-workflow-details.md` §python-json-exec（执行期 JSON+Python 默认） | 触发：重复/结构化数据操作、批量文章 JSON、固定检查脚本、高频包选型时 |

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
