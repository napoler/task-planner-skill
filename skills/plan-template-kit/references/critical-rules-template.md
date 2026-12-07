# Critical Rules — plan-template-kit（模板生命周期与难度分级）

> 域=模板生命周期与难度分级。
> 本文件为 plan-template-kit 卫星技能规则全文，从核心 task-planner 规则语料逐字迁移（标题统一为 `### N 标题`，正文一字未改）；规则语料的可解析锚=`bash ../../task-planner/scripts/rules-lookup.sh path critical-rules`（输出各卫星 references/critical-rules-*.md 分卷按序拼接后的全文缓存路径，rc=0 可解析；原核心单卷与分卷原文已于 2026-12-07 task-satellite-migration 按域迁出/删除，不再存在）；源行区间以 `plans/task-v171-skill-specialization/design-architecture.md` §1 plan-template-kit 表为准。
> 本批次（task-v171 S25）落盘 4 条：Rule 16（源行区间 76-79）、Rule 34（源行区间 351-362）、Rule 37（源行区间 386-397）、Rule 38（源行区间 398-410）。
> 迁移出的分卷原文可经合成源解析：`bash ../../task-planner/scripts/rules-lookup.sh path critical-rules` 输出全文缓存路径（由现存分卷自动重建，源变更自动刷新）。
### 16 任务开启期选模板（P0）
禁止用通用 `task_plan.md` 套用所有任务。任务开启期**先分析任务再选模板**：明确任务目标/领域/约束后，按当前 Agent 对应目录扫描匹配（ZCode：项目 `.zcode/plan-templates/` → 用户 `~/.zcode/plan-templates/` → 内置 `variant/`，同名项目优先；`.claude` 仅兼容不作 ZCode 默认），将选定类型写入 task_plan.md frontmatter `template_type`。模板类型覆盖内置 variant 与项目/用户自定义 `*-type.md`（门控白名单与 init 发现一致，Rule 34.1）；`plan-writer`/主进程按决策树选型，决策树见 `template-mapping.md`（模板分流单一权威源）。选模板时同步填写「📚 必要知识储备」章节（白名单模板标配（38.3 豁免类不计入）,验收:`grep -rl --include='*.md' "## 📚 必要知识储备" ../../task-planner/templates/ | wc -l` = 35/46 且 scope 区块提取非空,46=../../task-planner/templates/ 现行全量 .md 模板数,35/46=含知识储备区块的模板数,例外 11 类（variant/mini-lite-type/variant/l0-lite-type/variant/longform-continuity-type/knowledge-brief/shared-tracker/delivery-summary/deprecated/session-handoff/user-session-log/decision-point/dirty-worktree,38.3 白名单或共享载体,不计入标配口径）,见 template-guide.md §2.4）：必读知识源开工前确认可获取,缺失 → STOP。**涉及新建/派生模板时**须先执行 Rule 34.4 研究前置（任务分析→相似模板扫描→网络调研记录依据→候选）并获用户明确审核授权后方可落盘持久库（禁拍脑袋、禁无调研依据生成、禁 silent 自动落盘）。【示例优先（2026-11-25）】凡「升级/转换/新增/适配模板」请求，先打开可审查实物 `../../../examples/json-template-upgrade/review.md`（产出模板长什么样 + 8 条审查命令），再按 34.10 归纳条款；禁无实物直接给方案。
> [2026-10-05 task-v131]（历史口径，已失效；此处 35/39 为当时分母，现行验收见上文 35/46） 修改原因：「全部模板标配」措辞与实况不符——../../task-planner/templates/ 现行 39 文件中仅 35 含「📚 必要知识储备」区块（豁免 4 类：delivery-summary.md/knowledge-brief.md/shared-tracker.md/variant/mini-lite-type.md,38.3 白名单或共享载体）；时间：2026-10-05；原行为：写「全部模板标配...= 35」隐含 35/35 全标配口径,与 39 全量分母矛盾（findings L-2）；修法：措辞改「白名单模板标配（38.3 豁免 4 类不计入）」,验收口径补 35/39 如实分母。

### 34 模板生命周期：选取门控 + 沉淀入库（task-v074，目标：模板矩阵选取有机器门控、代表性任务可沉淀新类型模板复用）

模板矩阵已有 variant（v074 时点 13, 现行 31）但选取纯靠自觉（Rule 16 无机器校验），代表性任务的做法沉淀无入库通道。本条把「选取→校验→沉淀→复用」闭环机制化。

34.1 **选取门控与扫描优先级（task-tplsys-upgrade 2026-11-17）**：执行/选型前先分析任务，再按**当前 Agent 对应目录**扫描匹配模板，发现顺序与同名覆盖优先级统一为 **项目级 → 用户级 → 内置**。当前环境 ZCode：项目级=`<项目>/.zcode/plan-templates/`（优先，`.claude/plan-templates/`仅作兼容探测，不作为 ZCode 默认错配路径），用户级=`~/.zcode/plan-templates/`，内置=`skills/task-planner/templates/variant/`。`task_plan.md` 的 `template_type` 必填且 ∈ 白名单；白名单由 `init-session.sh` 与 `check-template-type.sh` 动态合并：`general` + 内置 `variant/*-type.md` + 项目级 `*-type.md` + 用户级 `*-type.md`（禁第三处硬编码副本，门控与选型/发现一致）。`check-template-type.sh <task_plan.md>` 在 attest-plan.sh 锁定前校验，缺失/非法按 34.6 档位处置（enforce=拒绝锁定，warn=告警放行）；`--skip-template-check` 逃生（对齐 --skip-dispatch-check 先例，逃生须在交付报告披露）。
34.2 **同步纪律**：新增/沉淀模板类型时四点同步——template-mapping.md 决策树与清单、companion/agents/plan-writer.md 映射表、SKILL.md 模板节、template-guide.md 变体表与计数；init-session.sh/check-template-type.sh 白名单已动态派生免同步（但扫描层与优先级规则变更须同步两脚本与文档）；`../../task-planner/scripts/selftest-template-lifecycle.sh` 守护一致性。
34.3 **沉淀触发（终验时判定，任一命中即启动沉淀评估）**：①同类任务第 2 次出现（plans/INDEX.md 与 ledger 可查）；②任务类型不在既有类型覆盖内且做法可泛化；③用户点名「这类任务以后还有」。
34.4 **研究前置与生成/沉淀流程（P0，禁止拍脑袋）**：模板生成/制作/派生**必须**先调研后创建，隐患初期排除——①**任务与领域分析**：明确任务/领域目标、受众与质量标准；②**相似模板扫描**：按 34.1 顺序扫描项目→用户→内置，查重并识别可派生基底（`ls` variant 与项目/用户目录）；③**网络调研（强制步骤）**：检索该领域有效做法、步骤结构、常见坑与质量要点，记录来源与可追溯摘要/依据（写入候选模板「调研依据」区块或随候选附带的调研记录）；**无调研依据不得生成/产出候选**；④**基于调研创建/派生候选**：从零创建或从相似基底派生（须标注基底与差异）→ 产出候选模板（须含 Goal/VC 表/Phase 骨架/执行范围限制/必要知识储备最小结构，≤100 行，机读头 `<!-- template_type: x -->`，并含调研依据）；⑤**审查与授权后落盘**：候选先落计划目录 `template-candidate/` 供审查与展示，按 34.8 门禁与 34.5 双闸门审查；任何写入持久模板库（项目级/用户级/官方 `templates/variant/`）的动作须**先向用户展示候选并询问是否永久保存、保存到何处，获用户明确审核授权后才落盘**（禁绕过审批自动持久化）；⑥ 落盘后完成 34.2 四点登记（如入官方库）与 manifest/计数同步；沉淀动作登记计划 Decisions Made 表。
34.5 **防滥用**：已有类型禁重复沉淀（先查重项目/用户/内置）；一次性任务、泛化性不足的禁沉淀；沉淀模板质量对齐既有 variant（含 frontmatter 字段说明与类型适用边界）；主动创建/派生的低质候选不得落库。
34.6 **机制**：开关键 `../../task-planner/config.json#template_gate_enforce`（默认 warn：选取门控失败在 attest 输出告警不阻断；enforce=拒绝锁定；off=门控关闭）；档位解析 env `TASK_PLANNER_TEMPLATE_GATE_ENFORCE` > config > warn；`../../task-planner/scripts/check-template-type.sh` + `../../task-planner/scripts/selftest-template-lifecycle.sh` 静态守护。
34.7 **模板感知（template-sense，task-v096，2026-11-17 修订）**：三时点激活网+**研究前置/审后落盘**合约——【激活时点】①计划创建期：init-session.sh 类型空缺（general 兜底）或未知类型时 emit `[template-sense]` 并在生成的 task_plan.md 末尾追加「🔁 模板感知」区块（34.3② 预登记），已知类型零触发；②计划期：主进程/plan-writer 创建计划时对照 variant/项目/用户清单评估类型覆盖，空缺即预登记终验沉淀评估；③终验期：check-complete.sh 对含「🔁 模板感知」区块且未登记沉淀/不沉淀理由的计划输出 warn 兜底。【生成与落盘合约】终验 outcome=COMPLETE 且命中 34.3 任一条件 → 按 34.4 执行：先网络调研并记录依据，再生成/派生候选至 `template-candidate/`（可派执行体 plan-writer/code-assistant 产出候选，但**不得**直接写入持久模板库）；候选须过 34.5 双闸门与 34.8 对应门禁；**必须向用户展示候选并询问是否保存/保存位置，获用户明确审核授权后才可落盘**到项目级/用户级/官方库（禁 silent 自动落盘、禁不经 AskUserQuestion/明确授权的持久化）。一次性/不可泛化任务 → 登记「不沉淀理由」收场。
34.8 **执行期沉淀与审查门（执行路径模板候选）**：①**执行期沉淀触点**：Phase 收尾/规范召回/收尾回读时点识别可复用执行路径（新任务类型/验证过的 Phase 结构/来之不易的 Verify command）→ 在 `findings.md` 或 `notepad-learnings.md` 登记一行 `[template-candidate] <类型>｜<一句依据>`（登记不停等不打断执行，Rule 95 兼容）。②**候选暂存**：候选模板落计划目录 `template-candidate/`；未过门或未获用户授权前**禁写入**持久模板库（官方/项目/用户）。③**两级严格审查门**：官方入库级 G1-G4——G1 结构 lint（34.4 最小结构：Goal/VC 表/Phase 骨架/执行范围限制/必要知识储备+调研依据，≤100 行，机读头 `<!-- template_type: x -->`，`check-template-type.sh` 过门）；G2 render 冒烟（`render_template` 渲染无 `{{}}` 残留，且 `init-session.sh` 于 tmp 隔离 sid 实跑选中该类型成功）；G3 独立审查派发（critic/agent-quality-auditor 对照 34.5 泛化性双闸门与调研依据充分性逐项核对）；G4 官方级联（34.2 四点同步+计数串同改+selftest 全绿）。项目级/用户级 G1-G3（免 G4，因不动官方库）。④**未过门/未授权处置**：候选留暂存并登记理由，禁静默丢弃、禁静默落盘。与 34.7 分工：34.7 触发生成的候选同样须过对应门禁且获用户授权方可写入持久库（34.5 双闸门=G3 输入）。判例=task-tpl-sediment-20261115。
34.9 **项目级/用户级模板沉淀位（按需生产）**：沉淀位=当前 Agent 对应目录（ZCode：项目 `<项目>/.zcode/plan-templates/`、用户 `~/.zcode/plan-templates/`；`.claude/plan-templates/` 仅兼容发现）。只写 `*-type.md`，禁覆盖核心 7 计划文件模板；命名必须 `*-type.md` 后缀。该目录须维护 manifest（README/INDEX）：模板名/适用类型/来源任务/基底与调研来源/审查与授权日期。生产者=`plan-template-advisor` 技能（激活后分析项目与任务→预测问题→缺口与基底映射→**网络调研**→派生/产出候选→审查→**用户授权**→登记）。与 34.7 分工：34.7=终验触发的候选生成链路；34.9=项目/用户级按需生产（均须 34.4 调研前置与 34.7/34.8 授权前置）。判例=task-tpl-sediment-20261115，task-tplsys-upgrade-20261117。
34.10 **JSON 原生优先（升级/转换/新增/适配，2026-11-25；示例优先）**：产出形态一律 JSON 权威源 `templates/json/<type>.template.json`（或项目级同名位）+ MD 教学视图 `*-type.md`，MD 不再作为「整份读入 JSON 再吐出」的数据源；同名时一切语义（勾选/scenarios/features/lineage）以 JSON 为准，勾选唯一权威=`plan-state.json.template_checks[]`（`python3 <skill>/scripts/planctl.py set --field checked` + `render` 往返，手改 MD 无效）。任何升级方案必须先展示**产出实物并按 `../../../examples/json-template-upgrade/review.md` 的 C1–C8 审过**（C6 负控制必须 FAIL），禁以 MD 叠加层或新建 `*-type.md` 作为默认推荐；项目级 JSON 由 `init-session.sh` 发现并入白名单后消费。判例=sess_11371d87（升级模板推荐漏 JSON，用户纠正后才改 JSON-first）。

### 37 任务类型机制画像（mechanism profile — 按 template_type 裁剪机制适用性）

机制配置（Code Review Gate、执行体路由、修改后验证等）长期按「代码任务默认」写死在 SKILL 路由表与计划模板中，内容类任务（writing/research/publish）被迫套用不相关的代码组机制，计划内容失真、门控空转。本条建立机制画像：按 template_type 裁剪**类型组机制**的适用性，通用守卫不变。

37.1 **画像表权威源**：机制适用性的单一权威源 = `template-mapping.md` §九「机制适用性矩阵」（32 行：31 variant + general × 列=类型/默认适用机制/不适用机制/执行体路由组）。本条只放判定规则与指针，**禁止在本卫星规则文件复制矩阵内容**（防双源漂移）；新增任务类型时只改矩阵，本条不改。
37.2 **判定时点**：计划创建期按 template-mapping.md §一决策树选定 template_type 后，**立即**按 §九 对应行套用机制画像：计划内容（Code Review 配置节取值、各 Phase Executor 字段建议）须与画像一致；通用兜底模板（general）的 Code Review 配置默认按画像自动判定，不再留空要求人工补。
37.3 **三类机制组**（示例性分组，矩阵为准）：① **代码组**（code-edit/refactor/bugfix/migration/schema-migration/test-writing/deployment/performance-tuning/rule-enhancement/diagnostic）= Code Review Gate + code-assistant/debugger/code-reviewer 路由 + 修改后验证流程；② **内容组**（writing/research/publish）= content_quality 门控 + article-writer 等内容类执行体路由，**不适用 Code Review Gate 与 code-assistant/debugger/code-reviewer 路由**；③ **通用组**（general 及全类型兜底）= 画像未覆盖的机制按通用守卫执行。
37.4 **消费侧**：① Phase 执行循环步骤 2.5 委派检查点**先查画像再定执行体**——Executor 字段须与画像路由组一致，例外须在计划登记理由；② Code Review Gate 仅当 template_type ∈ 代码组 **或** 计划显式 `code_review: required` 时触发；③ 内容组任务终验走 content_quality 门控（既有 v063 条款），不走 Code Review Gate。
37.5 **机制**：开关键 `../../task-planner/config.json#mechanism_profile_enforce`（默认 warn，三档语义同 template_gate_enforce：档位解析 env > config > warn）；终验画像抽查由 check-complete.sh 末段消费（计划 template_type 对应行 vs Code Review 配置/Executor 字段一致性抽查）；守护 `../../task-planner/scripts/selftest-mechanism-profile.sh`（静态断言：37.x 条款锚 + 矩阵 §九 存在 + config 键 + C 清单联动）。

**边界明示（FMEA R1 兜底）**：画像仅裁剪类型组机制——3-File 落盘（Rule 19）、委派率门控（Rule 25）、漂移检测（Rule 15）、错误学习闭环（Rule 31）等通用守卫对全部任务类型不变；「不适用」仅指 37.3 所列代码组机制在内容组中不触发，不构成对通用守卫的豁免。

### 38 任务难度分级与轻量档（P0 — task-v086，目标：轻量任务可用 mini-lite 精简模板并豁免仪式区块，消除"轻任务跑全套重仪式"的慢源；未声明档位的既有计划零影响）

计划与门控长期按"统一全量模板 + 全量仪式区块"执行，≤2 文件的轻量任务也被迫走 418 行模板、VC≥5、FMEA 段、知识储备表、委派统计全量门控，慢源主要在仪式而非内容。本条建立难度分级：**档位判定=计划 frontmatter 声明 `plan_tier: mini`**；未声明=standard 全量，非 mini 路径逐字节零改动（Rule 36.5 纯增量）。

38.1 **判定（三条件机器可测 + MISMATCH 提示）**：mini 档成立 ⇔ ① 计划 frontmatter 声明 `plan_tier: mini` ∧ ② 执行范围表 scope_files 文件数 ≤2 ∧ ③ 预估时长 ≤15min（写 Goal 行）∧ ④ 单模块（无跨模块改动）。三处脚本统一 `grep -m1 'plan_tier: mini' task_plan.md` 消费 frontmatter 标记而非模板文件名（防手搓计划绕过）。声明 `plan_tier: mini` 但任一机器条件不满足 → check-plan-dispatch 打 `[plan-tier] MISMATCH` 提示（默认 warn 不阻断，提示用户改回 standard；档位语义见 38.5）。未声明 plan_tier 的既有计划 → 全部按 standard 执行，零影响。
38.2 **档位矩阵（mini / standard / full 三档）**：① **mini（新增）**=模板 `../../task-planner/templates/variant/mini-lite-type.md`（frontmatter `plan_tier: mini`），≤80 行，VC≥2 条无 V-N 映射表，2 个 Phase（实施+验收），跳 FMEA/知识储备表/委派统计/Batch 区块，中/重任务禁用 mini 模板；② **standard（中档，现有）**=现有 31 个 variant（历史 task-v115 videop1 回流 17→29，后续 +l0-lite/+longform-continuity 递增至 31），VC≥5 全量仪式，缺省即 standard（未声明零改动）；③ **full（重档，现有）**=general 全量模板不变。中/重任务误用 mini 模板 = 范畴违规（34.1 白名单校验仍生效；非机器阻断，指导层——误配 MISMATCH 条件时由 38.1 MISMATCH 提示兜底）。
38.3 **轻量模板契约（mini-lite-type 区块白名单）**：mini-lite-type.md 仅允许以下区块，禁增其他仪式区块：① Goal（含预估时长 ≤15min 一行）② Verification Contract（VC≥2 条，无 V-N 映射表）③ 2 个 Phase（实施+验收，每 Phase 仪式降为 Phase 级一次 3-File 回填）④ 执行范围限制表（scope_files ≤2 行）⑤ Subagent Handoff 登记表。超出白名单区块 = 模板违约，selftest-plan-tier.sh 断言。；**单 Phase 化（[task-v094 T-B2]）**：mini-lite 模板 2 Phase→固定 1 Phase（实施+验收合一），3-File 双条件在唯一 Phase 照常一次；【2026-11-26 task-spec-consumption-chain】mini-lite 白名单增补：🔒 规范基线（sec-spec-baseline）区块为白名单内合法区块（全档位必填铁律的模板承载，l0-lite 除外）；Rule 51.15 全档位必填优先于本条白名单排除语义
38.4 **门控豁免清单（锚表 5 点，非 mini 路径零影响铁律）**：mini 计划（`grep -q 'plan_tier: mini'` 命中）豁免/降档五处——① attest-plan.sh FMEA 段：FMEA 段缺失直接 OK + 打一行 `[fmea-gate] MINI-TIER SKIP`；② check-complete.sh VC-GATE：VC 最低要求 5→2、无实质 V-N 映射行的 Phase 不阻断（mini 等效阈值 0）；有映射行时仍须全部映射到已定义 VC 编号；③ check-complete.sh 委派统计段：floor 0.7→0.0 且 main_direct 全部理由视白名单（WHITELIST-EXEMPT 直通），仅 violations 仍计（口径注释 [2026-09-27 task-v091 S24 A-2，纯增注释零语义变更]：本锚仅免委派率统计的格式要求——脚本实现即 floor→0.0 使 rate 恒 ≥floor，25.4a 白名单比对分支（rate<floor 才进入）在 mini 下不可达，「视白名单直通」为效果等价表述而非独立机制，白名单放行本体在 25.4a；无 Executor 行的 Phase 按派发型从严（check-plan-dispatch 头注），其 mini 豁免落点是 ④ 的 MINI_EXEMPT 活分支——settle_phase 首分支须「有 Executor 行且=主进程」才免表，无 Executor 行 Phase 非 mini 将计违规，故 ③④ 作用对象不同、并存非冗余，禁以「死代码」定性误删）；④ check-plan-dispatch.sh S-unit 表：Executor 字段全为「主进程」的 Phase 视为非派发型豁免 S-unit 表要求，仍声明子代理 Executor 的 Phase 不豁免；⑤ knowledge-brief：brief 降为可选单段「速览」（流程层，SKILL 指针行注明降档）。**非 mini 零影响铁律**：每处豁免均 if 前置 plan_tier 命中才走降档分支，未命中路径行为与 task-v086 前逐字节一致。
38.5 **机制**：开关键 `../../task-planner/config.json#plan_tier_enforce`（enum [enforce, warn, off]，默认 warn；档位解析 env `TASK_PLANNER_PLAN_TIER_ENFORCE` > config > warn）——off=mini 声明也走全量门控（豁免全关闭）；warn=豁免生效 + MISMATCH 提示不阻断（默认）；enforce=豁免生效 + MISMATCH 阻断锁定。消费侧挂 38.4 锚表 5 点脚本 + init-session.sh tier 分流；守护 `../../task-planner/scripts/selftest-plan-tier.sh`（静态断言：38.x 条款锚 + config 键 json 校验 + SKILL 联动索引行/C26/摘要行 + mini 判定机器可测）；SKILL 联动 = 索引行 Rules 1-38 + 合规清单 C26 + Critical Rules 摘要行（净增 ≤10 行）。
38.6 **自动降档路由（auto-tier，task-v091 S22，纯增子条——原提案编号 38.5 因已届位顺延为 38.6，38.1-38.5 编号与语义零改动）**：第 3 位置参/env TASK_PLAN_TIER 均缺省且主进程以 `env TASK_AUTO_TIER=1` 提交任务体量事实时，init-session.sh 机器判定四条件——① 预估 ≤15min（`TASK_EST_MINUTES`）∧ ② scope_files ≤2（`TASK_SCOPE_FILES`，≥1）∧ ③ 单模块（`TASK_SCOPE_MODULES`=1）∧ ④ 排除条件未命中（`TASK_TIER_EXCLUDE`≠1；④=目标命中保护区（§六：skills/agents/commands/AGENTS.md）、Rule 36 技能修改类、D6 高危类（schema/基础设施/破坏性操作），三体量条件与④同为派发前主进程判定提交、脚本侧机器闸门复核）；四条件全过 → 自动以 mini 档初始化并在产物 frontmatter `plan_tier: mini` 行后增一行 `auto_tier: mini` 标记（终验 AUTO-TIER 复核段消费锚：复核 scope_files 实数与 38.1 条件，不符→WARNING 计入质量统计——误判闭环止于 warn 的补强）；任一不过/输入缺失或非法 → 保持缺省档（fail-safe）。显式优先铁律：第 3 位置参 > env TASK_PLAN_TIER > 自动判定——显式声明任何档位时自动判定不参与、`auto_tier` 不打标不覆盖显式值；命中④排除 → 禁止自动降 mini（显式指定 mini 仍可）；variant template_type 定制优先于 auto-tier（38.2 正交语义不变）。无 `TASK_AUTO_TIER=1` 输入的调用路径与 task-v091 前逐字节一致（38.4 非 mini 零影响铁律延伸）。【2026-11-26 task-spec-consumption-chain】内容/创作类任务（命中创作模板 longform-continuity/writing/script-dev/storyboard/character-design/prompt-struct/video-prompt/image/video/video-fix 或项目级创作模板）不适用自动降档——档位与模板同源（档位单一化）；轻量档不得覆盖显式 template_type/项目级模板选择
38.7 **执行通道分级（proportionality principle 比例原则，task-v114；用户裁决 2026-10-02「好几个小时解决一个最简单的问题」流程膨胀投诉的规范回应）**：流程开销必须与变更体量成比例——计划创建期按变更体量定级执行通道，分级：
- **L0 微变更通道**（触发：≤3 文件 ∧ ≤20 行净变更 ∧ 变更性质∈{纯文档/注释/定数级联/规范括注/口径句}，三条件机器可测）：单 Phase 执行；主进程直做（Rule 25.3 ⑥ 扩展口径——L0 规范文本与守卫定数修订含级联，worktree 隔离不变）；验证=相关 selftest 子集（变更面直接关联者）+交付前单波 fresh 全量终验（省略 worktree 预回归/推演自证/多波对齐——对齐审查由交付后抽样替代）；簿记精简（单 commit+薄 verification：VC 表+抽查表+Goal Gate 三段）；交付总结按 delivery-summary 五要素但每要素精简。Why:task-v107-v113 实证——15 行规范变更跑全套六段流程约 1 小时，流程开销为变更本体的数十倍；仪式过重同时诱发簿记机械错误（状态漏翻/工具误用），轻量化同时降低错误率。
- **L1 standard**：现行默认全流程（v107-v113 既有模式不变）。
- **L2 重大**：全仓审查/跨系统/多任务编排——在 L1 基础上加宽验证面。
- **L0-T 纯文本档（2026-10-15 用户新增裁决「文本优先」，task-v177——升级链三次投诉后的结构性修法）**：规则/限制/偏好类诉求与规范条款增改（含**新增 Rule 条款**及其索引/计数级联）落 .md 指令/规则/模板文本即告完成——触发=变更面全部为 .md ∧ 零新增脚本/零 config 键/零 hook（文件数不设硬上限，cap ≤12 防变相基建；既有脚本仅限文本变更逼出的锚常量维护并逐处登记）；验证=目标文本存在性 grep+相关既有 selftest 子集（只跑不新增）+交付前单波 fresh 全量；簿记=单 commit+薄 verification；**守护机器化 opt-in**：新 Rule 默认零新增 selftest/registry，仅当规则机器可判且用户显式要求才建。【落地口径（2026-11-03 task-l0lite-exempt 接线）】写 l0-lite 极简 stub（`templates/variant/l0-lite-type.md`，≤12 行、含 `plan_tier: mini`）→ check-scope D10 mtime 仲裁 + check-delegation ④b mini 通道双门放行受管文件 ≤30 行，零新脚本零 attest；stub 本身经 plans/ 双门白名单放行。
- **L0-E 纯执行档（2026-10-22 用户授权 task-videop1-protectfix-001 新增）：纯执行任务**（触发=三条件全满足：① 零仓库受管文件变更（不新增/修改任何入库文件）∧ ② 仅调用既有工具（`tools/*.py` 等已存在脚本/API，无新代码、无新语义）∧ ③ 产物全落 gitignore 区（`tmp/` `output/` 等））：免计划免 attest（不建 `task_plan.md`、不跑 attest-plan.sh），主进程直做；产物按「生成物展示规则」呈示 + progress 一行登记（`[L0-E] <动作>×<产物路径>×<日期>`）；已有计划目录的批次仅对该 S-unit 豁免委派率统计（权重 0——既不计入分子也不计入分母；计入分母会拉低委派率，与豁免意图相反）；**禁滥用**：任一条件不满足（含功能性代码变更/新增脚本/产物落仓库受管区）即回落 L1 standard 通道。机器面=计划头 `execution_lane: L0-E` 声明（`../../task-planner/scripts/check-delegation.sh` ④c 直做通道 + stats 权重 0 已接线）。Why:判例=videop1 机械合图停摆投诉 session_a40eae17265b5414c27e8c45d2c27b5c——机械操作零仓库变更却被 L0/L1 全量仪式拦住，流程开销与变更体量严重失衡（比例原则）。
- 定级时点=计划创建期主进程判定并在计划头标注通道（`execution_lane: L0|L1|L2`，L0-T 记 L0 并括注，L0-E 纯执行档记 L0-E）；**禁止 L0/L0-T/L0-E 滥用**：功能性代码变更/新增脚本或 hook/非索引类跨文件语义级联不适用轻量通道——滥用绕过验证=Rule 26 降质。机器判定=`../../task-planner/scripts/lane-detect.sh`（L0-T 自动判定 lane-detect 仍 opt-in 待接线；但 L0-T 落地已由 l0-lite 极简 stub 兑现——写 ≤12 行 stub 含 `plan_tier: mini` 即经 check-scope D10 + check-delegation ④b 双门放行，零新脚本零 attest）；消费面=`check-complete.sh` LANE-L0 门组+`init-session.sh` 计划头 execution_lane 标注（task-v167 接线闭环）。

**边界明示（与 Rule 37 关系）**：38 裁的是**任务体量档**（文件数/时长/模块数 → 仪式区块量级），37 裁的是**任务类型画像**（template_type → 机制适用性），两维正交——mini 档计划仍按 37 机制画像路由执行体；38 豁免仅 38.4 锚表 5 点所列仪式门控，3-File 落盘（Rule 19，降为 Phase 级一次）、漂移检测（Rule 15）、错误学习闭环（Rule 31）等通用守卫在 mini 档内不变。



---
<!-- ===================================================================
  迁移批次：task-satellite-migration-20261207（2026-12-07）
  来源：task-planner 规则语料（可解析锚 `bash ../../task-planner/scripts/rules-lookup.sh path critical-rules`；原核心规则分卷已按域迁出/删除）核心规则条文
  说明：以下 Rule 条文逐字搬迁，未改写；每块前注释标注来源分卷。
  =================================================================== -->

<!-- migrated from task-planner 规则语料（rules-lookup.sh path critical-rules）part04 卷 -->

### Rule 113 输出示例契约（Output Example Contract，P0，2026-11-25 task-output-example-contract-20261125；目标：根治「计划表面专业但执行产出完全相背」——格式已声明却无示例，执行体只能脑补）
> 适用：一切由 task-planner 产出的计划任务（含 standard / mini / L0-lite 全档，含主模板与 31 个 variant）。机制=规则文本 + 模板必选区块 + `plan-state.json.output_examples` 结构化承载 + `python3 <skill>/scripts/planctl.py render` 派生视图 + 既有守卫。Why：用户 2026-11-25 原话「表面看着很繁荣、很专业，但实际上是一塌糊涂……说输出 JSON 格式，JSON 的格式实例完全不提供……没有一个可以让用户直接看到的结果、示例」；根因=既有 VC 契约只覆盖「可验证」（criterion/command/evidence），不覆盖「可模仿」（预期产出形态），格式声明与示例缺失不违规。

113.1 **强制示例义务（P0）**：计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown / CSV / 表格 / API payload / 文件树 / 配置片段 / 代码签名等），必须在同一计划的 `output_examples` 段登记至少 1 条完整示例；禁止只写「输出为 JSON 格式」「按 Markdown 输出」等无样例声明。判定式：计划含格式声明词但无对应 `output_examples` 条目 = FAIL。

113.2 **示例双件套（完整示例 + 可复用模板）**：每条 `output_examples` 必须同时给出 `example`（完整、可直接查看的真实形态，fenced code block 或 Markdown 表格，禁「略/同上/TBD/示例略」）与 `template`（同结构占位符版，供执行期直接复制填写）；二者字段结构必须一致。mini / L0-lite 档不豁免，但允许极简版（1 示例 + 1 模板，各 ≥1 行）。

113.3 **结构化承载与派生（P0）**：示例一律经 `python3 <skill>/scripts/planctl.py add --section output_examples --json '...'` 写入 `plan-state.json`，由 `python3 <skill>/scripts/planctl.py render` 派生到 `task_plan.md`「## 🧩 输出示例与格式契约（Rule 113）」区块；禁止只写 MD（下次 render 全量覆盖）。字段：`id | deliverable | format | example | template | vc_refs | tags`。

113.4 **VC 对齐**：每条示例的 `vc_refs` 至少引用 1 个已存在的 VC id；VC 的 `criterion`/`command` 判据须能在 `example` 中找到对应形态（命令输出类示例须含真实可比对的输出片段）。引用不存在的 VC = FAIL。

113.5 **传播面全覆盖（模板族）**：`templates/task_plan.md` 主模板 + `templates/variant/*.md` 全部 31 个变体 + `templates/verification.md` + `templates/subagent_dispatch.md` 必须包含本区块的填写指引；新增 variant 时同步补区块（Rule 34.2 四点同步扩展）。原则注册表 `principle-template-registry.md` 纳入 enforce token `🧩 输出示例与格式契约`，由既有 `check-template-principles.sh` 守护，防「主模板改了变体漏了」。

113.6 **派发与验收消费**：S-unit 有格式要求时，dispatch 契约须携带示例路径或内联示例摘要（≤10 行）；执行体返回产物须与 `example` 形态一致方可判 VC pass。验收对照中「示例与实际产出不一致」视同 VC 未通过。

113.7 **与既有规则分工**：Rule 21.6.4 No-Placeholder 管「禁 TBD 占位」，本条管「格式声明必须有可模仿的完整样例」（占位模板合法但须配完整示例）；Rule 51 管 R→VC 覆盖，本条管 VC 判据的产出形态可执行化；Rule 111 管产出不倒退，本条管产出可预期。四者互补，禁以「已有 VC/已无占位符」为由绕过本条。

113.8 **机制（文本优先 + 必要承载）**：本条以规则文本 + 模板区块 + JSON/schema 承载位 + render 派生为落地载体；机器面=复用既有 `python3 <skill>/scripts/planctl.py validate`（schema `additionalProperties:false` + 条目必填校验）与既有 `check-template-principles` 守卫，零新增机器门脚本、零新 config 键、零新 hook（对齐宪法 §二文本优先铁律，新增 selftest/机器门属 opt-in 须用户显式授权）。

113.9 **脚本化产出（2026-11-25 用户追加显式授权）**：`output_examples` 条目 JSON 一律经 `scripts/render-output-example.py` 从 `templates/output-example.template.json`（`{{KEY}}` 占位符）以 CLI 参数生成，禁手写 JSON（防转义/结构错误）。可照抄：`python3 <skill>/scripts/render-output-example.py --set id=OE-1 --set deliverable=article.json --set format=JSON --example-file <完整示例文件> --template-file <占位符模板文件> --vc-ref VC-1 --out <oe-1.json> [--plan-dir <计划目录>] [--dry-run]`。生成器强制：必填字段/未知字段/`vc_refs` 非空/Rule 113.2 禁占位文本/占位符 fail-closed/VC 参照存在（有 `--plan-dir` 时）；产物可被 `python3 <skill>/scripts/planctl.py add --section output_examples --json` 消费并由 `python3 <skill>/scripts/planctl.py render` 派生到计划。本条是用户明确要求的脚本化增量，不推翻 113.8 口径——后者仅约束未授权场景的基建扩张。

113.10 **展示义务与项目级强制（2026-11-25 晚用户裁决；先实物后条款）**：本条把「必须展示示例」从「计划内有条目」升级为**项目级强制、所有计划的必选项**。①**顺序铁律**：计划创建/审核第一动作=向用户展示至少一个完整、可直接查看的**产出示例实物**（真实文件路径或 fenced 代码块/表格 + 同结构占位模板 + 审查命令与预期输出），再写条款/方案；禁止脑补、禁止只写「见 output_examples」或仅放标题 token。②**实物形态**：交付物为模板/配置/结构化数据时，`example` 必须是可读的 pretty-print 源 + MD 教学视图 + 逐字段对照 + 审查命令真实输出；权威示例=`examples/json-template-upgrade/review.md`（C1–C8，其中 C6 手改 MD 勾选必须 FAIL）。③**FAIL 判定**：`output_examples` 缺失/空、示例为空或含「略/TBD/...」占位、只有标题 token 无真实内容、未向用户展示实物——任一命中即不合格。④**机器门落点（复用既有、零新脚本）**：新计划在 `attest-plan.sh` 锁定时经 `[example-gate]` 校验（缺/空/占位拒锁）；模板侧由 `check-template-principles.sh` 校验示例段**内容**（极简档允许行内 code 真实实例，不误伤 mini/L0-lite）。⑤**存量兼容**：`planctl.py validate_state` 被 `commit_state` 在每次写入时调用，仓库 22/22 存量 plan-state 无本字段，故**不在此处加无条件 FAIL**（会瘫痪存量读写）；强制仅在「新计划锁定」时点生效，既有计划零改动。⑥与 113.8 关系：本次为用户显式要求的强制升级，复用既有门与既有 selftest，不新增脚本/hook/config 键。

<!-- migrated from task-planner 规则语料（rules-lookup.sh path critical-rules）part05 卷 -->

### Rule 116 惰性文件引入规范（Lazy Reference Loading Contract，P0，2026-11-26 task-lazyref-trigger-20261126；治理目标：根治「惰性文件该加载时没加载」——D1 有指针无触发/D2 常载面零指针不可达）

116.0 **公理（P0）**：触发判定信息必须可见于执行期必经面（常载面=各技能 SKILL.md 入口）；写在惰性文件内部的自述不作首载依据，仅作二级导航（用户裁决 2026-11-26）。

116.1 **定义与三要素**：惰性指针=任何「按需加载/按需 Read/语义词 详见/需要时读/需要时加载」语义的文件引用行；合格三要素=①一句话简介（是什么/解决什么）②触发条件（何时必须加载，场景条件句）③触发关键词（3-6 个可 grep 词）；机器判定锚=指针行内 `触发：` token（全角/半角冒号均认）。

116.2 **形态**：行内形态 `<原语义>（按需加载）→ 详见 <路径>；触发：<场景句>；关键词：w1 w2 w3`；表格形态加列 `| 路径 | 一句话简介 | 触发条件+关键词 |`。参考形态先例：本仓库文档已有「…（按需加载）→ 详见 …；触发：…」先例（115.1/115.2 先例形态）；本条款自身就是按规范形态书写的合规自例。

116.3 **机器门 check-lazy-refs.sh 四判定（fail-closed）**：L1 路径存在（多基解析：相对技能根/文件目录/门脚本所在仓根）；L2 常载面触发标记（SKILL 指针行含 `触发：` token，全角/半角冒号均认）；L3 简介存在（剥离路径与触发段后实质描述≥6 字符）；L4 可达性：每技能 `references/**/*.md` 须有来自同技能 SKILL.md 的带触发指针；无=不可达死文件 FAIL；判定面=`skills/*/references/**`；`templates/scripts/config` 为机器路由豁免；行内含 `lazyref-exempt` token 行豁免（附理由）。

116.4 **深层互引**：路径存在+简介强制，触发标记推荐不强制（二级导航）。

116.5 **存量修复**：census 66 指针（50 缺触发/36 缺简介）本次全部修复；discipline:711「core Rule 114」纠正为 core Rule 115。

116.6 **selftest**：`selftest-lazy-refs.sh`（正/负/死路径/不可达+mutation 判别：删触发标记→门转 FAIL）。

116.7 **卫星接线**：discipline 卫星在 101.5 旁新增接线条款（引用 core Rule 116 权威语义，对齐 101.5 形态先例）。

116.8 **通用面三问自查**：换技能成立（条款对任意技能文档面成立）／与既有门互认（独立 fail-closed 门，接统一收口序列）／部署位实测（VC5 部署位跑门）。each executor self-check.

<!-- migrated from task-planner 规则语料（rules-lookup.sh path critical-rules）part07 卷 -->
#### Rule 128 格式契约权威源与加载面内联（Format Contract Spec，P0, 2026-12-05 task-format-contract-spec-20261205；治理目标：根治「机器门强制格式契约只存在于门脚本正则与维护注记，模型加载技能时不可见→凭直觉写出变体（如 SU1）→被门拒锁返工一轮」）

**建制（为什么有这条）**：用户 2026-12-05 判例（S-unit 行写 SU1 被门拒，改 S1 才过）指出三缺陷——①最基本的 ID 契约混乱不可见（只在 bash/awk 正则与 selftest 注记里）②契约数据未按 py+json 承载 ③核心规范未在 skill 加载初期引入（references 全惰性加载且此类内容无触发时机）。本条把「门强制的格式契约」制度化为：JSON 唯一权威源 + 加载面内联渲染 + 三方 sha 锚同源门 + selftest 四点同步。

- **128.1 权威源（P0）**：`spec/format-contracts.json` = 格式契约唯一权威源；条目字段 id / tier(hard|advisory) / scope / id_format / requirement / pattern / pattern_probe / good / bad / enforced_by（"path:line#probe" 形态，# 后=该锚行字面量证据）/ rule_anchor / lesson；新增格式契约 = JSON 登记+门消费+加载面内联+selftest 四点同步，缺一即未完成。判据命令：`python3 -m json.tool skills/task-planner/spec/format-contracts.json >/dev/null` + `python3 skills/task-planner/scripts/spec-contract.py list` 输出契约条目。
- **128.2 加载面内联（P0）**：源 `SKILL.md` 与 `lib/install-stub.sh` SPEC_BLOCK（薄壳生成模板，3 处 heredoc 拼装引用）由 `scripts/spec-contract.py sync` 从 JSON 渲染写入 `<!-- SPEC-INLINE:BEGIN/END -->` 区段，位于正文最前部（加载初期可见，SKILL.md 内 ≤60 行处）〔2026-12-07 task-inject-slim-20261207 渲染分层：加载面嵌 digest 三条+全表指针，全表另写 `references/format-contracts-full.md`，sync 共三处产物〕；禁手工编辑嵌入区段，改动只走「改 JSON → sync → check 全绿」链。判据命令：`grep -n 'SPEC-INLINE:BEGIN' skills/task-planner/SKILL.md`（行号 ≤60）+ `grep -c '^\${SPEC_BLOCK}$' skills/task-planner/lib/install-stub.sh` = 3。
- **128.3 一致性门（P0）**：`scripts/spec-contract.py check` 五项（JSON 自洽 / SKILL.md digest 嵌入段 sha 锚 / install-stub.sh SPEC_BLOCK digest sha 锚+3 拼装引用 / enforced_by 逐锚 probe 在位 / references 全表精确比对）〔2026-12-07 渲染分层〕；bash 薄封装 `scripts/check-spec-contract.sh` 挂 attest/check-complete 链；守护=`scripts/selftest-format-contract.sh`（含 SU1 负例回放与 tamper 自证）。判据命令：`bash skills/task-planner/scripts/check-spec-contract.sh` rc=0 输出 5/5 + selftest 全 PASS。
- **128.4 tier 分层（P1）**：tier=hard（拒锁级，渲染进加载面区块）/ advisory（提示级，`spec-contract.py list` 查看）；加载面只渲染 hard 档（保加载预算），advisory 契约同样须 JSON 登记与门锚。
- **128.5 通用性（P0）**：契约条目=开放清单，条目按项目侧门脚本与条款锚声明（机制零写死单一契约，换项目/换技能成立）；JSON 只登记既有门行为、不改任何门 fail-closed 语义；部署位形态实测（薄壳/全量三态中至少薄壳实测）。判据命令：`grep -c '"tier"' skills/task-planner/spec/format-contracts.json` ≥11 且 hard/advisory 两档齐。
- **128.6 增补记录**：2026-12-05 task-format-contract-spec-20261205（用户裁决三诉求：ID 统一 / py+json / 加载初期内联）；判别性验证=SU1 负例回放（`| SU1 |` 行不被门正则识别→违规、`| S1 |` 识别全部触发）+ tamper 嵌入段 check FAIL 自证 + sync 幂等回放。
