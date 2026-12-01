# 变更日志

所有值得注意的变更都将记录在此文件中。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)，
本项目遵循 [语义化版本 2.0.0](https://semver.org/lang/zh-CN/)。

## [Unreleased]

### 变更
- **2026-12-02 task-authority-ledger-20261202**：新增 `authority-ledger` 技能与仓库根 `authority/` 权威目录——只收用户一手明确指令（逐字引文+provenance，缺引文拒写），CLI 唯一写入口（init/add/collect/search/brief/supersede/render/check），单文件 ≤64KB 按主题分片滚动；task-planner 四时点与 task-drift-guard 接线（Rule 80.9-80.13），用于跨会话防定位漂移（判例：web3.0 存储项目被问“是否将钱包上链”）。

## [2026-11-26] 规范维度注册表化（task-spec-registry-generalization-20261126）
- 内容类判定与必覆盖维度从硬编码词表迁移到注册表：种子 skills/task-planner/config/spec-registry.tsv + 项目级 <repo-root>/.spec-registry.tsv + spec-scan 归纳 suggest_dims 三层合并
- C7 从固定四槽改维度覆盖检查（NA 豁免可用）；错误信息含注册表路径
- 门脚本内置 fallback=旧词表（注册表缺失回现状行为，向后兼容）
- 新增 .spec-scan.tsv sidecar 副本（归纳维度 TSV 通道，门禁 python/jq 约束下的纯 bash 可读面）

- **2026-11-26 task-spec-consumption-chain**：规范基线一等公民化——spec-scan/spec-brief CLI、check-spec-baseline.sh 九项/四项门、attest 锁门与 check-complete SPEC-GATE 接线、B19 全档位必带、5 个 JSON 模板与 mini-lite 白名单增补、档位单一化与反向错配门、粒度门 JSON 原生计划违规化、恢复包/回放块规范行、51.15 四环机器化

- **活跃计划全局指针瞬态化（task-v164）** — 2026-10-10/11：`plans/.active_plan` 由 git 跟踪文件改为工作树内瞬态状态文件（`git rm --cached`+仓根 `.gitignore:15`，与 `.active_plan_side/`/`.plan_required_side/`/`.drift-rhythm/` 同族归一）——指针路径本就随 `$PWD` 工作树本地化（set-active-plan.sh:41,109/resolve-plan-dir.sh 实证），瞬态化后跨树零共享、合并零冲突、历史 8 次 chore 移交噪音止息；正常路径=side 会话私有指针（2026-10-07 后权威层），全局层降级为 sid-less/cron fallback；28 文件引用面措辞级联（退役"移交/legacy"旧语义，全域 grep 零残留）+selftest PL-07 断言锁步（指针移交→指针清理）+critical-rules 新增「瞬态状态文件合并规则」登记段；check-complete 终验提醒文案「完成后请移交」→「完成后无需移交、请清理」；merge a849947 回 master，三部署位 IDENTICAL，合并后态 selftest 75/75 rc=0

### 新增

- **Spec 模式路由（Superpowers × OpenSpec 显性集成）** — 2026-11-15：新增 `skills/task-planner/references/spec-mode.md`（路由表/安装引导/反模式/记录者调度者职责）；`SKILL.md` 三点纯增量插入（初始化 Spec 模式触发判定/计划确认 Spec 前置/协同路由 Spec 模式路由行）；BP-08 行数钉 285→292（随 SKILL.md 实值演进，先例同）；task-id=task-specmode-integration-20261115
- **task-v163** — Rule 75 网络调研主动激活与外部数据依赖纪律（计划期调研需求三态分析/执行期反死磕主动检索/GitHub 与浏览器等外部工具强制/模板层调研触点定制；selftest-proactive-research.sh 守护；SKILL 计数级联 1-72→1-75；零新 config 键）
- **Rule 67 上下文压力主动评估与会话交接纪律（task-v152）** — 2026-10-09/10：67.1 三档主动评估触发（posttooluse drift-rhythm 同行 `[context-pressure]` 注入；事件档=连续失败≥2/DRIFT/compaction 恢复点；高危信号档=periodic-review CONTRADICTION 等）/67.2 三态裁决 HEALTHY/PRESSURE/CONFUSED+`[assess]` 留痕（无痕迹=未评估）/67.3 PRESSURE 即压缩（复用 29.2/29.3 SOP，不等 Phase complete）/67.4 CONFUSED 会话交接兜底（新模板 templates/session-handoff.md 五段+session-catchup→四文件读序→plan-resume 恢复链）/67.5 hook 单 emit 双行承载（F9 单轮单 JSON 约束下 `${_cp}` 后缀拼接，三键与 F10 零改动）/67.6 零新 config 键（env `TASK_PLANNER_CONTEXT_PRESSURE` on/off + `_N` 降频）+守卫 scripts/selftest-context-pressure.sh（CP-01..09）并登记 registry；SKILL.md 计数 1-65→1-67 三处+Rule 67 摘要 bullet+合规清单 C46（v151 已占 C45=goal 自查，避让重编号）+skill-split 钉 510→518；与并行已落地 v151 Rule 66 的合并并集解（critical-rules 文尾 66→67 顺序、SKILL C45(goal)+C46(压力) 并存、8 守卫标签演进并集取 1-67、RC-15 `^66=6` 正钉保留、goal-unit selftest G-07「末行假设」→并集全表口径）；交付事实=基线 63→65 脚本全绿+hook 冒烟双态 PASS+CR round1(3 MAJOR)→fix-wave 六修→round2 APPROVED
- **Rule 71 无源不写·空段占位·写必带锚纪律（task-v158）** — 2026-10-10 落地用户指令「按以下方向修正 skill」（无来源虚构内容专项，素材=v153 事故修复提示词组 fix-prompts A/B/C 制度化）：`references/critical-rules.md` 末尾纯追加 Rule 71 七子条（71.1 事实单元三态判定=有源四来源[file:line/URL/命令输出原文/工具调用记录]/无源含事实=违规/显式占位=合法+不确定从严 / 71.2 写入前五问自检+口诀「无源不写，空段占位，写必带锚」 / 71.3 模板空段显式占位合法化[反 v153 空段补位事故根因] / 71.4 溯源审计 SOP=只读不改写·五列审计表·违规删或降级占位·补源禁令 / 71.5 派发防幻觉契约行=事实+锚点成对·无锚点行违规退回 / 71.6 与宪法 §三 及 Rule 26/43.1/51/54/63 的总纲→禁令→细则三层关系 / 71.7 机制=零新 config 键+selftest 守护+机器边界如实披露[三态语义不可机检]）；`templates/subagent_dispatch.md` 新增 §10 防幻觉契约段（派发默认段禁删，Rule 63.6 同款先例）；`templates/findings.md`+`progress.md` 头注与空段占位注释（Visual/Browser Findings 空段显式占位判例入注）；`SKILL.md` 登记四处（详见行 1-69→1-71+Rule 71 bullet+C48 合规行+References 行 1-66→1-71 实锚纠偏）；计数级联=4 selftest ×15 处 1-69→1-71+仓根 CLAUDE.md:33/README_zh.md:136,229 三处 1-68→1-71；新增 `scripts/selftest-source-anchor-discipline.sh`（SA-01..12 静态守护 12/12）+registry 登记闭环；**宽容锚 7x 纪元扩展**（B 类扩展 S15a-g 七批并行：14 文件五类形态，全集首入 7x 纪元，v144「宽容扩 6x」判例同范式）；全量回归 67/67 FAIL=0。fix-prompts.md 素材保留为 71.4 引用锚（活文档）。

- **Rule 69 判断裁决子代理化与驳回打回纪律（task-v154）** — 2026-10-10 落地用户目标「主进程遇判断类问题（方案终裁/失败定级/验收争议/DRIFT 处置/CR 分歧）时以强模型独立裁决出口取代硬决，并以驳回打回闭环保证裁决被执行」：新增 `companion/agents/decision-arbiter.md`（GLM-5.3 强档执行体=四态裁决 APPROVE/REJECT-REWORK/ESCALATE-USER/INSUFFICIENT-EVIDENCE + 驳回单五要素 + T1-T6 六触发点矩阵 + drift-checker/critic/meta-corrector/complex-planner 四邻管辖二分）；`references/critical-rules.md` 末尾纯追加 Rule 69 六子条（69.1 触发场景与管辖二分 / 69.2 委派契约 / 69.3 裁决消费协议·驳回打回闭环+[arbiter-reject] 留痕 / 69.4 驳回单五要素 / 69.5 强模型档与经济性边界 / 69.6 机制=selftest+零新键）；`SKILL.md` 判断/裁决路由行 + 合规清单 C46 + 执行流程 T1-T6 触发点标记 6 处 + 计数 1-66→1-69 修正；`references/agent-coverage.md` 判断/裁决 28 行 + 计数同步；`references/template-mapping.md` §九§十登记；新增 `scripts/selftest-decision-arbiter.sh`（DA-01..16 静态守护，registry 登记闭环）+ `selftest-agent-coverage.sh` AC-09 上界 129→130 演进；零新 config 键。触发点=计划期终裁·兜底换道·失败定级·验收争议·DRIFT 处置·CR 分歧六场景。

- **Rule 68 计划期依赖分析、并行分组、组内异构分摊与组域写一致性纪律（task-v153）** — 2026-10-09 落地用户目标「规划初期就分析依赖分组并行加速、依赖者串行、组内更新防错乱、纠正 workflow 单模型缺陷」：`references/critical-rules.md` 末尾纯追加 Rule 68 七子条（68.1 计划期强制依赖分析=独立性四问静态版+S-unit 表「前置依赖」列显式化空白回炉 / 68.2 并行分组推导=组由依赖分析推导·依赖-被依赖禁同组·组间拓扑串行不变 / 68.3 组内异构分摊=同组 subagent_type 或 model 档位至少一项不同·整组「继承」禁止·最小可承载档位优先（依据=dynamic-workflows run 级 subagent_model 无 per-task 覆盖的单模型缺陷 schema 级实证）/ 68.4 组域写隔离=成员只写检查点/findings 追加小节/scope 文件·计划三文件由主进程按组串行回写·组批验收统一翻状态 / 68.5 借鉴 workflow 三要点=先收窄 fan-out·唯一 join·结果即落盘 / 68.6 守卫两档=hard（组标记存在性/依赖-同组矛盾/前置依赖列逐行非空）拒锁+advisory（组内全同/全继承）WARN / 68.7 机制=零新 config 键+selftest 守护）；`templates/task_plan.md` S-unit 表加「前置依赖」列；`SKILL.md` 四处计数 1-66→1-68 级联+Rule 68 摘要 bullet+合规清单 C46+计划期强制步骤行；`scripts/check-plan-dispatch.sh` 新增 Rule 68 校验段（H1-H4 hard/W1-W2 advisory，档位口径对齐 66.5 三分支）；新增 `scripts/selftest-parallel-scheduling.sh`（P-01..09 静态守护，registry 65/65 登记闭环）；`references/split-pattern-library.md` P12 依赖分批并行模式+`references/dispatch-examples.md` §4 同批不同 agent/模型派发示例；另修 `selftest-goal-unit-goal-mode.sh` G-07 断言健壮化（末行口径→含口径，registry 跨任务追加行不再打破）。本任务自身为新机制首个消费者（p3-core/p3-guard/p3-docs 三组并行+组内异构混派+组域写隔离协议）。

- **Rule 65 周期性回顾与前后对照恢复+技能全载体对齐（task-v149）** — 2026-10-08/09 系统性审计修复：①恢复 v142 被 v141 撞号合并静默丢失的「周期性回顾与前后对照」条款为 Rule 65（依 :676 仲裁先例内容零改动重编号，periodic-review 脚本/config 键/C39 合规项随之合法化，selftest-periodic-review 10 断言重接——基线 4 FAIL 清零）；②SKILL.md 对齐（frontmatter「61 预留未落地」错误括注修正+摘要列表补 Rule 45/46/48/56/60/65+全集 1-65）；③守卫锚级联 11 脚本（1-64→1-65+负断言 ^65→^66+MA-08 计数 6→7+CD-19 宽锚）+行号锚批（registry/init-session/plan-dispatch）+registry DCE 行与 properties=42 口径；④仓级文档批（README_zh/CLAUDE/INSTALL_zh/ARCHITECTURE/examples/full-workflow/MIGRATION/skill README+INSTALL：Rule 集合 1-65/计数 62/106 条目=104+2 子目录/42 键/7 companion/templates 10+29/smoke 17/路径 5 处/在役位口径五位候选三在役）；⑤机制修复（DCS-20 扫描根收窄根治环境敏感伪失败+归因更正、install-companion/sync-companion COMPAANION 拼写 8 处+备份根移出扫描路径+cp 对齐、agent-coverage video-fix-executor 登记改实态、INDEX 八行幽灵状态行修正）；INDEX 八行幽灵修正；全量 62 selftest 回归与部署位对账见 plans/task-v149-skill-alignment-audit/。
- **Rule 21.6 拆分模式库与定性判据（task-v150）** — `references/split-pattern-library.md` 新增（P1-P11 拆分模式库+伴飞映射表）+critical-rules.md Rule 21.6 六子条（模式库强制消费/边界三判据/步内 bite-sized/No-Placeholder 与双明确/伴飞映射表联动/术语锚定与反幻觉）+dispatch No-Placeholder 契约（templates/subagent_dispatch.md §3）+selftest-split-pattern-library.sh 守卫（SP-01..13 静态断言：库在位/模式锚/伴飞表行数/低档模型贡献行=11）

- **Rule 63 检索优先与反推诿纪律（task-v147）** — 目标公理（解决问题=唯一不变目标，推诿/不作为=违规，63.1）+ 检索优先（不知道第一反应四步检索链：本地→帮助面→官方文档/网络→社区；联网检索=首要信息源，网络权限→信息面基本无限制，用户私人数据除外，63.2）+ 反推诿禁令（「不知道」穷尽检索链并附证据前禁止作答，63.3）+ 有理有据边界（结论附来源锚、禁编造、查证无解按 58.5 三态诚实收场，63.4）；SKILL.md 三处计数 1-62→1-63+摘要 bullet+合规清单 C44；templates/subagent_dispatch.md §2 检索优先契约行（子代理侧传播）；selftest-four-file-dataflow.sh FF-16 负断言宽容化 `^63\.`→`^64\.`（锚演进，v121/v146 先例）；新增 scripts/selftest-research-first.sh 守护；零新 config 键；并入 master（task-v148 Rule 64）后完成第二世代演进：SKILL 计数 1-63→1-64+全集 40-64+Rule 64 摘要 bullet，六守卫 1-63→1-64，四尾部负断言 `^64\.`→`^65\.`，RF 守护同步（全量回归 ΣFAIL=4=基线）
- **Rule 64 偏移检查留痕强制与节奏化触发纪律（task-v148）** — 2026-10-08: 64.1 留痕三件套（检查点+ledger drift_check+Drift Log）/64.2 Phase complete 第三条件硬门控（drift_exempt 豁免+env 降档）/64.3 posttooluse [drift-rhythm] 节奏提醒/64.4 判定输入三锚契约/64.5-64.6 机制守护与零新键；判例=25 Phase 执行率 0% 实证，载体 Rule 61 语义零改动

- **Rule 61 偏移检查子代理化（task-v146）** — 新增 drift-checker 伴随 agent，Rule 15/11 等全部触发点载体从 Skill("task-drift-guard") 切换为子代理派发（SKILL 十二处/卫星双载体节/hook/10 模板/6 联动文档），selftest-drift-check-subagent.sh 20 断言守护+6 守卫锚宽容化 40-61

- **动态激活边界锚定 + 守卫观察面扩展（task-v090）** — 落地用户确认的选项 1+2：`references/critical-rules.md` 纯追加 **39.7 动态激活边界与禁自建副本**（39.7.1 /workflow 自动激活=ZCode harness 系统内置链路（命令正文强制加载 dynamic-workflows 官方 bundled skill + 四工具拒跑门控），技能侧零补建/禁越层建用户级 command/副本 / 39.7.2 禁自建 dynamic-workflows 副本 P0 锚（用户级目录优先于 bundled=永久遮蔽漂移；发现→报告+Rule 36.4 逐项确认删除）/ 39.7.3 matcher 观察扩展=唯一允许操作面：ZCode 运行位 cli config.json matcher 扩至 `Write|Edit|Agent|CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet`，zcode-pretooluse.sh 39.7.3 观察分支仅注入一行 [workflow-observe] 提醒（39.4 并行豁免登记指引），exit 0 恒放行零阻断；register-hooks-cj.ts（Claude 运行位）matcher 同步扩围但 command 保持 check-scope.sh（workflow 四工具无 file_path→空路径 exit 0 天然放行）——39.5 机器校验边界原文维持，观察面扩展≠守卫面扩展；39.5 尾追加观察面注记。`scripts/selftest-workflow-orchestration.sh` 追加 WF-13..16（39.7 三子条锚 / 用户级两 skills 目录无 dynamic-workflows 负断言 / pretooluse 观察分支在位且分支内无 exit 2 / register-hooks matcher 锚），Total 12→16。零新 config 键（39.6 范式延续）。harness 侧 `~/.zcode/cli/config.json` PreToolUse matcher 扩围为运行态变更（P0 基础设施，用户 09-25 显式授权）。

- **动态工作流编排接入（task-v088）** — 落地用户指令「task-planner 接入 /workflow（动态工作流编排）」：`references/critical-rules.md` 末尾纯追加 **Rule 39 动态工作流编排**（39.1 触发纪律=用户显式点名 /workflow 才路由 dynamic-workflows（CreateWorkflow 编排），未点名保持 21.4 串行派发零改动，复刻官方 "explicit request is binding" / 39.2 skill 加载前置门槛（Create/Amend/Save/EvalSnippet 未加载 dynamic-workflows 时拒绝，saved: 唯一豁免）/ 39.3 四机制映射表（失败→AmendWorkflow cache / 断点→ResumeWorkflowRun / 人工升级→ResolveWorkflowQuestion(dwfq) / 模板沉淀→SaveWorkflow；每 Phase 验收→phase()+report()+world.run）/ 39.4 21.4 串行铁律在 workflow run 内部豁免（显式调用期登记制，非改写 21.4 原文；用户要求串行传 max_concurrency=1）/ 39.5 机器校验边界如实披露（官方文档未提及 check-dispatch 覆盖 workflow 内部，机器校验归 harness 侧）/ 39.6 机制=零新 config 键，与 v087 同范式）。SKILL 5 处联动（协同路由矩阵 dynamic-workflows 行 + Rule 39 摘要行 + C27 检查项 + 「Rules 1-38」→「1-39」索引级联 2 处 + 协同路由行内注记，555→558 行净增 3 行）；4 索引文档（SKILL.md/CLAUDE.md/README_zh.md/skills/task-planner/README.md）「Rules 1-38」→「1-39」级联 6 处；4 既有 selftest 行数上限锚 555→558（batch-pilot/execution-stability/knowledge-brief/skill-collab）。守护：`scripts/selftest-workflow-orchestration.sh`（新，WF-01..12 静态断言：Rule 39 条款锚 + SKILL 联动 + 索引级联双向钉 + config 键数 40 零新增）。本仓全量 27 selftest 预期 0 FAIL。部署：三位实体位 IDENTICAL + push 远端。

- **新任务边界判定（task-v087）** — 落地用户指令「自动分析是否属于新任务；如是则开新 task_plan.md，避免不相干内容混在一起」：`references/critical-rules.md` Rule 8 族**纯追加 8.1 新任务边界判定（D 类）**（判定=新指令对照当前 task_plan.md 三要素 `## Goal` + `scope_files`/执行范围 + 交付物，均无主题/范围/交付物关联→D 类新任务；处置=开新计划目录 `plans/{new-task-id}/`（init-session 全流程）+ 旧计划原样保留（不标 superseded，区别于 C 类矛盾）+ notepad 一行判定登记；判定顺序 **D 先于 A/B/C**（有关联回退 A 类；无活跃计划时 D 类 N/A）；Rule 8 原文零改动，纯追加避 v082 插入级联教训）；`SKILL.md` 四处纯增量（用户新指令表加 D 行 + 判定顺序行 / 特判段「新增任务边界判定（Rule 8.1 — task-v087）」/ C12 检查项扩为 D/A/B/C / 高频漂移触发时机行兼容保留，551→555 行）；`scripts/zcode-userpromptsubmit.sh` [plan-note] 文案加 D 类判定指引（Rule 8.1 锚 + 不相干内容禁止混入提示，fail-open 语义不变）；`references/todo-sync.md` S5 hook 说明加 D 类分支（开新计划目录 + 旧计划 Todo 映射原样保留）。守护：`scripts/selftest-task-boundary.sh`（新，TB-01..11 静态锚：8.1 在位+语义锚 / Rule 8 原文未改 / SKILL D 行+特判段+C12 / hook note+职责注释 / todo-sync D 分支）+ 4 个既有 selftest 行数断言 552→555 对齐。本仓全量 26 selftest **441 PASS / 0 FAIL**（基线 430+11 新断言）。零新 config 键（判定为 LLM 行为面，机器只守护条款在位，Rule 35 同范式）。

- **难度分级轻量档+项目多模板（task-v086）** — 落地用户指令「执行太慢，是否统一模板导致；可按难度提供不同级别模板；一个项目支持多个模板每次只加载 1 个」：`references/critical-rules.md` 末尾纯追加 **Rule 38 任务难度分级与轻量档**（38.1 判定三条件机器可测=计划 frontmatter `plan_tier: mini` ∧ scope ≤2 文件 ∧ ≤15min ∧ 单模块+MISMATCH 提示 / 38.2 mini·standard·full 三档矩阵（mini=新建 `templates/variant/mini-lite-type.md` 49 行 2 Phase VC≥2 跳 FMEA/知识储备/委派统计/Batch/Chain/Drift 六仪式区块；standard=现有 13 variant；full=general）/ 38.3 mini-lite 区块白名单 5 项 / 38.4 门控豁免锚表 5 点（attest FMEA RC=2 SKIP + check-complete VC 5→2·V-N 等效阈值 0·委派 floor 0.7→0.0 + check-plan-dispatch S-unit 豁免+MISMATCH 三档 + knowledge-brief 流程层降档；非 mini 路径零影响铁律，master 三方对照逐字节实证）/ 38.5 机制键 `plan_tier_enforce`）；`config.json` 新增 `plan_tier_enforce`（enforce/warn/off 默认 warn，env `TASK_PLANNER_PLAN_TIER_ENFORCE` 覆盖）；`scripts/init-session.sh` tier 分流（第 3 参/env `TASK_PLAN_TIER=mini`，variant 定制优先提示）+ **S6 项目多模板极简支持**（`--list` 列全部可用模板不建文件 / 项目 plan-templates 目录 `*-type.md` 自动并入合法类型 / `default` 指针文件 > env `TASK_TEMPLATE_DEFAULT` > general 回落 / 自造模板复制后头部插 frontmatter 标识——每次任务只加载 1 个模板，零注册表零新目录）；`scripts/check-template-type.sh` 提取链补**第三形态** `<!-- template_type: X -->` 注释 form（CR 首轮 BLOCKER：写入侧注释形态与读取侧提取链契约未对齐，mini 主路径 enforce 档拒锁，S7 修复+PT-28 钉住双端闭环）；14 既有模板 +1 行 `plan_tier: standard` 纯注释标记。SKILL 联动 1-37→1-38 索引级联（3 处）+C26+摘要行（549→551 行）。守护：`scripts/selftest-plan-tier.sh`（新，PT-01~28）；9 个既有 selftest 锚修复（4 处 SKILL 行数断言 549→552 + 宽容锚 1-3[5-7]→1-3[5-8] 等）。本仓全量 25 selftest **430 PASS / 0 FAIL**（基线 402+28 新断言）。CR 两轮（首轮 CHANGES_REQUESTED 4 发现 → S7 修复 → 二轮 APPROVED）。deferred：D1 项目自造模板名不入 34.1 白名单（enforce 档拒锁，既有设计边界，留独立任务）；D2 簿记措辞更正。

- **任务类型机制画像（task-v085）** — 落地用户指令「区分任务，不是所有任务都需要全部机制——文章撰写任务完全不需要 Code Reviewer 这类代码机制」：`references/critical-rules.md` 末尾纯追加 **Rule 37 任务类型机制画像**（37.1 画像表权威源指针/37.2 判定时点=计划创建期选定 template_type 后立即套用/37.3 三类机制组（代码组=Code Review Gate+code-assistant 路由；内容组=content_quality 门控+article-writer 路由，不适用代码组机制；通用组=全量守卫）/37.4 消费侧（委派检查点先查画像、Code Review Gate 触发条件收窄）/37.5 机制键，边界明示「仅裁剪类型组机制，通用守卫全类型不变」）；`references/template-mapping.md` 新增 **§九 机制适用性矩阵**（14 行=13 variant+general，writing/research/publish 三行明确「不适用：Code Review Gate、code-assistant/debugger/code-reviewer 路由」，§一决策树尾指针注记）；`config.json` 新增 `mechanism_profile_enforce`（三档默认 warn）；`scripts/check-complete.sh` 末段画像抽查（内容组计划声明 code_review: required → warn 档仅提示不改 exit / enforce 档 exit 1）；`SKILL.md` 三处纯增量（路由表类型适配注记+C25 检查项+Rule 37 列表行，索引 1-36→1-37 级联）；通用 `templates/task_plan.md` Code Review 节画像判定注记+Executor 示例注记；`references/template-guide.md` 矩阵指针行。守护：`scripts/selftest-mechanism-profile.sh`（新，MP-01..19 静态 16+行为级 3，fake plan 双档实测）+ `selftest-template-lifecycle.sh` TL-18（17→18）；4 处 SKILL 行数断言基线 548→549（batch-pilot/execution-stability/knowledge-brief/skill-collab）。本仓全量 24 selftest **402 PASS / 0 FAIL**。

- **思维方法论（task-v084）** — 落地用户思维纪律「解决问题前先思考问题：问题是什么→本质是什么（5 Whys ≥5 层）→解决方案是什么→执行方案是什么；金字塔原理；一步步推导剖析，不走弯路事半功倍」：`references/methodology.md` 新增 §思维方法论五条（五字段范式，纯增量零新键）——**T1 问题先行**（三问自检禁直接动手，Polya《How to Solve It》）、**T2 问题解构四问**（与 Rule 31.2/R4 同法不同时：问题侧动手前 vs 错误侧失败后）、**T3 金字塔原理**（结论先行/以上统下/归类分组/逻辑递进，Minto 1987；惩罚映射显式登记为 Rule 26.3 例外——风格类无客观判据不进硬门）、**T4 逐步推导剖析**（推导链显式化落 findings，跳步=未验证假设，伪链=Q3 最高档）、**T5 消费点**（T0 规划先行/计划创建核心问题定义/方案候选与 D2/Phase 执行前 Poka-Yoke/失败纠偏 31.2，全挂既有节点零新检测点）。联动：`SKILL.md` 三处（Poka-Yoke 行内指针扩 §思维方法论+计划确认后新增解构 bullet 净增 1 行+Methodology 指针行行内补 5 条，终态 545≤548）+ `companion/agents/plan-writer.md` 产出契约表新增四问契约行 + 定位声明「9 条→14 条」机械联动。守护：`selftest-methodology.sh` M-12..16（11→16：T 锚≥5/章标题+同法不同时钉/14 条双向钉/SKILL bullet+Poka-Yoke 指针/契约行）。纯增量；零新 config 键、零新 Rule、不改 critical-rules 一行。

- **批量试点先行硬门（task-v083）** — 补齐 Rule 18 批量质量门控的启动前置维度（用户 2026-09-18 训诫「单个处理都做不好还恶意批量处理=投毒；无十足把握禁批量；宁慢勿错」）：`references/critical-rules.md` Rule 18 族末尾纯追加 **18.9 试点先行硬门**（批量启动前必须对 1 个代表性样本完成单件「处理→端到端验证」且证据落 progress.md；十足把握=试点通过+首批小步 ≤5 单元+批间抽检+可回滚四构成）、**18.10 单件失败禁批量**（投毒红线：根因未定位/未修复复验即启动或继续批量=P0 违规，立即中止+盘点已写对象+Rule 31 归因）、**18.11 宁慢勿错**（「为了快」一律无效理由）；`references/batch-quality-gate.md` v2.2→v2.3（§二表 3 行+「八条款」→「十一条款」两处联动+新增 §八试点先行详解：批量定义/试点四步/与 Q3·18.2·18.3 分层关系/投毒红线处置链）；`SKILL.md` Rule 18 摘要行行内联动（净增 0 行，≤548 断言未触）。守护：`scripts/selftest-batch-pilot.sh`（新，BP-01..10：三条款锚+编号连续性 18.1-18.11+SKILL 行联动+详解段+行数回归钉+CD-19 子串保护+CHANGELOG 锚）。纯增量（Rule 36.3 删除基线=分支点 c10e8f2，diff 实证零语义删除）；零新 config 键、零新 Rule 编号。

- **最小探针原则（task-v082）** — Rule 35 族增补「验证动作最小化」（用户 09-18 指令：测试 bash 是否可用只需一条 `echo ok` 类最简输出测试，完全没必要搞复杂化）：`references/critical-rules.md` 新增 35.6 最小探针原则（验证/查证类动作默认单条最小输出探针——`echo ok`/`--version`/一次最小调用，以实际输出为准；禁止为一次性判断写复杂测试脚本/搭完整验证环境/多层间接验证；探针失败且有具体怀疑点（版本/参数/边界）才逐级加码，每步升级对准该怀疑点；与 35.2 三关衔接——「充分」指覆盖面、「最小」指单步代价），原 35.6 机制重编号 35.7（内容零改动）。联动：`SKILL.md` C23 行+Rule 35 摘要行两处行内并入（行数恒 543，≤548 断言未触）；`selftest-conclusion-discipline.sh` CD-07 改双锚（`^35.6 **最小探针原则`+`^35.7 **机制**`）+ 新增 CD-24 最小探针在位断言（23→24）。纯增量+编号级联机械联动（Rule 36.1/36.5，删除基线=4 文件快照，diff 实证零语义删除）；零新 config 键、不新增 Rule。

- **步骤枚举门控（task-v081）** — 拆分子代理粒度防线补「步骤枚举数」维度（用户 09-17 实证单子代理打包 13 步仍放行）：`config.json` 新增 `subagent.properties.step_max_steps`（默认 4，schema+defaults 双落位）；`scripts/check-dispatch.sh` fine_grain_checks 增第④项——`count_step_markers()`（新）对派发 prompt 计 distinct 步骤枚举序号（StepN/步骤N/第N步/①-⑮，按序号值去重；行首 markdown 编号列表与汉字数字不入口径防误伤），超限计入 hits 挂既有 `dispatch_contract_enforce` 档位（本仓默认 enforce=exit 2 硬阻断），② 的任务书双条件豁免场景对被引用任务书文件同步计数取最大（防 13 步躲进落盘任务书绕门），jq 缺键回退默认 4 + SKIPPED 显式化；`scripts/check-plan-dispatch.sh` 增第三 advisory 维（S-unit 目标列枚举计数，SKIPPED 提示不阻断，同键消费，双层 properties 正确路径）。条款联动：`references/critical-rules.md` 21.1b/22.4/22.6 行内增量、`SKILL.md` 两处并入（行数恒 543，≤548 断言未触）、`templates/subagent_dispatch.md` §7 约束行。守护：`scripts/selftest-fine-grain-steps.sh`（新，SG-01..11 行为级：13 步 enforce exit2 / 4 步静默放行 / warn 落盘 / 任务书绕门拦截 / 缺键回退 / 计划侧 advisory 双向 / 双脚本口径一致性钉）。纯增量（Rule 36.3 删除基线=9 文件快照，diff 实证零语义删除）；1 新 config 键、零新 Rule。

- **网络调研/网页访问工具路由明确化（task-v080）** — SKILL.md 调研链（L458）注记显式化：④splash / Browser Use 点名 browser-use 插件（control-browser / mcp__node_repl__js，动态页/登录态/交互页），⑤research-assistant 定位「网络调研主通道」；其后新增「平台适配优先（ZCode 环境事实）」声明行（网络调研优先 research-assistant 技能、网页访问优先 Browser Use 等本平台实存工具，禁假设 playwright/context7 等不存在的 MCP）；子代理路由表新增「网页访问（JS 渲染/登录态/交互页）→ Browser Automation」行；`references/skill-collaboration.md` §二触发矩阵新增 research-assistant（嵌入，网络调研触发）与 browser-use（嵌入，网页访问触发）两行（含降级链与探针前置）。守护：`selftest-skill-collab.sh` 新增 T11a-d/T12a-b 六断言（19→25）；`selftest-knowledge-brief.sh` T2b 行数断言 545→548（三处行数断言对齐）。纯增量（功能文本净增 4 行，Rule 36.3 删除基线=空）；零新 config 键、不新增 Rule。全量 21 脚本 355 PASS / 0 FAIL。

- **Rule 36 技能修改保守化与功能删除防护（task-v079）** — `references/critical-rules.md` 新增 Rule 36 七子条：归因前置门（36.2 执行期失败禁拿「改技能」当第一补救，必须按 31.2 四维归因且指向技能本体才可提案，与 31.3「本体修改走后续任务」衔接）+ 修改前删除基线（36.3 git diff/基线副本产「删除性行为清单」）+ 删除=高危确认门（36.4 功能性删除/语义改写逐项用户确认，属 D6 级硬停点 silent 亦不可跳过）+ 纯增量纪律（36.5，禁「重构/顺手整理」名义越界）+ 回归验证（36.6）。机制三件：`config.json#skill_modify_enforce`（三档默认 warn）+ `scripts/check-skill-modify.sh`（新，92 行）挂 `zcode-pretooluse.sh` Write/Edit 分支——技能文件写入未在活跃计划执行范围登记即 warn 提醒/enforce exit 2 阻断，主进程与子代理一致生效（补 check-delegation 对子代理 exit 0 的空档；realpath 归一兼容 worktree/部署位；计划定位=root 链+sid 归属，scope token 子串匹配授权）+ `check-complete.sh` 追加 SKILL-MODIFY GATE（终验校验删除清单登记/无删除声明，resolve tier 范式）+ `scripts/selftest-skill-modify.sh`（新，SM-01..09）。联动：SKILL.md 四件（Rule 36 列表行/C24/用户新指令处理特判段/frontmatter+索引 1-35→1-36，538→541 净增 3 行）；README.md 与 batch-quality-gate.md 级联；CD/RV/VT/EL 四 selftest 版本锚宽容化（`1-3[56]`/`1-3[1-6]` 两阶段自洽）；execution-stability/skill-collab 行数上限断言 538→548（净增纪律余量保持）。全量 21 脚本：任务分支 346 PASS/0 FAIL，合并 master 349/0（主进程修正 awk 按'='分列求和），Code Review Gate APPROVED，三实体位部署 diff -r=0。
- **守卫误报双修复（task-v078）** — ① `zcode-posttooluse.sh` 提醒链 outcome 豁免补 `verification.md` 兜底分支：既有豁免只查 `task_plan.md`（L100），而本仓 outcome 落盘在 `verification.md` → 已交付计划被陈旧提醒反复误报；兜底后（同目录、同正则）命中 `COMPLETE|BLOCKED` 即静默退出。② `check-dispatch.sh` 打包检测新增「任务书」+ `subagent-state/` 双条件豁免：Rule 35.3 落盘任务书范式命中时打包检测出 SKIPPED 提示、不阻断，warn/enforce 分档一致；单条件 `subagent-state/` 豁免被否决——所有合规派发检查点路径都在其下，会废掉打包门。守护：`selftest-dispatch.sh` 新增 FG-05（22→23）+ `selftest-execution-stability.sh` 新增 T13a/T13b（17→19，sid 每次运行唯一化保证密闭）；全量 20 脚本 340 PASS / 0 FAIL（主进程 awk 机械求和）。
- **smart-merge-back 部署源修复 + deferred 清账（task-v077）** — ①`scripts/smart-merge-back.sh` 部署源/对账基准由 SKILL_ROOT（脚本运行处）改为主仓 `$MAIN_REPO/skills/task-planner`（DEPLOY_SRC 变量，cp/diff 两处换源）：修复 v076 实证假 IDENTICAL——从部署位运行时以陈旧副本自 copy 再自 diff 恒真假绿；源缺失 fail-closed 显式 DRIFT exit 6 禁回退 SKILL_ROOT；自位 REJECTED 提示追加处置指引；`selftest-smart-merge.sh` fixture 预置主仓 SKILL_MARKER + 新增 SM-14 陈旧副本回归钉子（14→15 用例）。②两处滞后描述 `Rules 1-27`→`Rules 1-35`（README.md/batch-quality-gate.md）。③S-unit ID=纯数字 契约落位（companion/agents/plan-writer.md 契约表 s_unit_id 行 + templates/task_plan.md S-unit 注释 ④）。④统计类禁自报汇总契约落位（templates/subagent_dispatch.md §7 acceptance 行后 + references/critical-rules.md 22.4b 行内子句）——子代理自报总数算术错 5 次实证后立约。守护：selftest-conclusion-discipline.sh 扩展 CD-18..23 六断言（17→23）。全量 20 脚本 337 PASS / 0 FAIL（主进程 awk 机械求和）。
- **Rule 35 执行结论纪律（task-v076）** — `references/critical-rules.md` 新增 Rule 35 六子条：能力否定三关（35.2 通读完整接口面 / CRUD 一致性推断 / 替代路径 ≥1 条，禁止把「我没找到」写成「不存在」并以此收场）+ 大输入落盘引用补救（35.3 prompt 超限 → 内容写文件、prompt 只放绝对路径与 Read 指令，禁止失败收场/静默截断）+ 22.7 兜底映射 35.3 先于拆细升档（35.5）。联动：`SKILL.md` 四点同步（Rule 35 列表行/C23 检查项/Rules 1-35 三处/五档兜底引用注，535→538 行）；`templates/subagent_dispatch.md` §9 补超限补救行；`scripts/check-dispatch.sh` prompt 超限提示附 35.3 指引（原提示字面不动）；`scripts/selftest-conclusion-discipline.sh`（新，17 断言）+ 既有 4 selftest 版本锚一次修齐（1-34→1-35 / 行数上限 ≤545）；无新 config 键；全量 20 脚本 330 PASS / 0 FAIL。
- **S-unit 数值门控（task-v075 A1）** — `scripts/check-plan-dispatch.sh` attest 锁定时逐行校验 S-unit 表：预估时长列须为 `NNmin` 格式且 ≤`config.json#subagent.step_max_minutes`（默认 15）；输入列文件路径 token 计数 ≤`step_max_files`（默认 2，路径样 token=后缀锚定口径），超限 → 违规行拒绝锁定；时长列为空/不可解析 → 打印 `[plan-dispatch] SKIPPED` 显式化行（fail-open 先例同 v074 P10 attest 段），不阻断；legacy 计划（无 Executor 行）保持 fail-open。`selftest-plan-dispatch.sh` 新增 T09-T12 共 4 断言（8→12，只增不减）。
- **check-dispatch.sh 三项增量（task-v075 A2）** — ① prompt 总长 `wc -m` vs `config.json#subagent.prompt_max_chars`（默认 3000）；② 单 prompt 打包 ≥2 个不同 S-unit ID 检测；③ 计划含 knowledge-brief 但 prompt 未引用对应节锚点 → warn 提示；三项挂既有 `dispatch_contract_enforce` 分档（enforce=阻断 / warn=告警计数 / off=跳过），既有七项缺项判定与 fail-open 路径语义不变；`selftest-dispatch.sh` 新增 FG-01..04 共 4 断言（18→22）。本仓 `config.json` 实测 `dispatch_contract_enforce.default = enforce`——部署后三项增量即硬阻断（>3000 字符 / 打包多 S-unit 拒绝派发）。
- **fmea_enforce 双点消费兑现（task-v075 B1）** — `config.json#fmea_enforce`（v063 起「预留」键）首次被运行时消费：`scripts/attest-plan.sh` 新增 FMEA 门控段（三档 warn/enforce/off，档位链 env `TASK_PLANNER_FMEA_ENFORCE` > config > warn 回退；校验 FMEA 段存在 + RPN 表数据行 ≥1 + RPN>100 行兜底登记列非空；warn=打印 `⚠` 继续锁定 / enforce=拒绝 / off=无输出；逃生 `--skip-fmea-check` 须披露；legacy 计划无 FMEA 段 fail-open 沿用 attest 既有先例）+ `scripts/check-complete.sh` 终验同逻辑接入（终验无逃生口，临时降级用 env 覆盖）；`selftest-methodology.sh` 新增 M-08..M-11 共 4 断言（7→11）守护三档分化。
- **v063 遗留清理（task-v075 B3）** — `lib/verify.sh` §9 selftest 遍历循环补入 `selftest-methodology.sh`（实核该循环=verify.sh 唯一 selftest 遍历处，全量 26 pass / 0 fail 含该脚本行）；`references/methodology.md` 两处不可核出处（原 Google DeepMind 2023 / Anthropic 2024 内部规范）改泛化表述「业界通行实践/公开报道综合，原始出处待补，不瞎编」并保留文末待补登记。
- **模板/条款同步（task-v075 P6/P7）** — `templates/task_plan.md` S-unit 表注释补 NNmin 时长机器契约；`templates/variant/rule-enhancement-type.md` 补 7 列 S-unit 表示范行；`SKILL.md`（4 处）与 `references/critical-rules.md`（5 处，21.1b/21.4/22.4/22.6/25.1）对应条款行内标注「机器校验已生效」，SKILL.md 保持 535 行（T2b ≤540 未触）。各 selftest 只增不减，全量回归总数以 P9 实跑为准。
- **Rule 33 解决→反思→验证迭代循环（task-v074）** — 问题解决动作后强制「反思四问→独立验证」微循环：progress.md `- [reflect] 反思:/验证:` 两行落盘、≤3 轮迭代边界、notepad 沉淀联动；`config.json#reflect_verify_enforce`（默认 warn）+ `check-complete.sh` REFLECT-GATE（声明 `reflect_verify: required` 的计划终验校验反思行）+ `selftest-reflect-verify.sh`（12 断言）。
- **Rule 34 模板生命周期：选取门控 + 沉淀入库（task-v074）** — `scripts/check-template-type.sh`（新）在 attest 锁定前校验 template_type ∈ 白名单（白名单自 `templates/variant/` 目录动态派生+general，消双权威源），enforce 档拒绝锁定、`--skip-template-check` 逃生；沉淀触发三条件/防滥用（34.3-34.5）；`config.json#template_gate_enforce` + `selftest-template-lifecycle.sh`（16 断言）。首批沉淀 `templates/variant/rule-enhancement-type.md`（技能规则增强类，源自 v071-v074 同类轮次）。
- **init-session.sh 模板路由增强（task-v074）** — 支持 `TASK_TEMPLATE_TYPE` 环境变量（兜第 2 位置参数）；VALID_TYPES 白名单改为 variant/ 目录动态派生（新增变体免改脚本）。
- **check-complete.sh REFLECT-GATE / VC-GATE 紧凑格式兼容（task-v074 P8）** — VC-GATE 计数器并集 `- **V-N:** VC-x` 紧凑映射行（v065 起现行计划格式，原计数恒 0 致门控形同虚设）；映射目标 ∈ 已定义 VC 校验保留。
- **check-scope.sh D10'' attestation 仲裁（task-v074 P8）** — 本会话 side 指针指向的计划存在有效 `.plan-attestation`（SHA-256 匹配）时放行哨兵，修复恢复会话因 SessionStart 重写哨兵 epoch 被误拦（fail-closed：无指针新会话/篡改 attestation 仍拦截）。
- **sid 兜底链统一：哨兵探测 fallback（task-v074 P10）** — 根因：env `CLAUDE_CODE_SESSION_ID` 与 hook stdin `.session_id` 是两套命名空间（SessionStart 哨兵用 hook sid 写、init/plan-created 用 env sid 清 → P1-2 指针/哨兵错位实锤）。
  - `scripts/init-session.sh`：env sid 无对应 side 哨兵时，取 `plans/.plan_required_side/` 下 mtime 最新哨兵文件名 stem 为 sidkey（SessionStart 刚写入=本会话真实 sid 的落地物），据此写 side 指针；env sid 有对应哨兵时行为完全不变（语义红线）。多会话并发局限：最新 mtime 启动会话优先，已知取舍。
  - `scripts/init-session.sh` PLAN_ROOT 解析修正：原 `cd .. && pwd` 假设 CWD=`plans/<task-id>/`（`<root>` 级指针），与 canonical 侧 `<root>/plans/.active_plan{,_side}`（task-plan-init.cjs :76 / resolve-plan-dir.sh :33 / set-active-plan）错位——指针写进 resolve 侧查不到的位置。现 CWD=`plans/` → 指针/哨兵落 `<root>/plans/`；CWD=`plans/<task-id>/`（既有标准运行方式）行为不变；非标准目录维持旧 `cd ..`（零破坏降级）。副作用登记：`plans/<task-id>` 运行时 legacy/side 指针落点从 `<root>/.active_plan{,_side}` 迁移至 `<root>/plans/.active_plan{,_side}`（与 set-active-plan / resolve-plan-dir / attest 口径对齐）。
  - `scripts/plan-created.cjs` 同侧 fallback：sidkey（env 链）无对应 side 哨兵时取 `plans/.plan_required_side/` 下 mtime 最新哨兵 stem，双清除逻辑不变、仅命中口径对齐；无 sid 兜底行为不回归。
  - `scripts/selftest-active-plan.sh` 新增 T12a-d 行为级断言（init 哨兵 stem 指针 / env sid 命中不变 / 无 sid legacy 回归 / plan-created 哨兵被清）。
- **fail-open 显式化（task-v074 P10，CR P2a 收口）** — `scripts/attest-plan.sh` 两处「脚本不存在/不可执行 → 静默跳过」分支各加一行 stderr（行为零变化，仍放行）：`[template-gate] SKIPPED (check-template-type.sh 不可执行)` 与 `[plan-dispatch] SKIPPED (check-plan-dispatch.sh 不可执行)`，消除静默放行不可见。
- **文档悬空清理（task-v074 P10）** — `README_zh.md` :88 安装指引改指 `INSTALL_zh.md`；目录树补 `companion/agents/`（3 agent）/`templates/knowledge-brief.md`/`templates/variant/`（13 变体一行概括）；「英文文档」段如实改为无独立英文文档、指向 `CONTRIBUTING.md` 及 INSTALL_zh/README_zh 内英文术语；本文件历史条目 `docs/ARCHITECTURE.md §4.5.2` 章节号修正为 §2.6（文件实际存在）。

### 变更

- SKILL.md 联动扩至 Rules 1-34：合规清单新增 C21（Rule 33 反思验证）/C22（Rule 34 模板门控与沉淀）；config.json 37 键（新增 2 三档键，并根除 3 键历史重复定义）；SKILL.md 535 行。
- 文档对齐：template-guide/template-mapping/critical-rules 变体计数 12→13（rule-enhancement 登记）；README_zh/CLAUDE 的 "Rules 1-10" → 1-34；本清单补 v071-v073 缺漏条目同批补记（见下）。

- **多计划 `.active_plan` 指针机制（移植上游 resolve-plan-dir/set-active-plan,task-active-plan）** — 消除 hook 按 mtime 猜活跃计划的歧义(多计划并行时可能注入非预期计划):
  - `scripts/resolve-plan-dir.sh`(新,移植裁剪) — 解析链:指针→mtime 最新→legacy 根;slug 校验防路径穿越;恒 exit 0。
  - `scripts/set-active-plan.sh`(新) — `<task-id>` 设置 / `--show` 查看 / `--clear` 清除回退。
  - `init-session.sh` — 创建计划后自动写指针(最新创建=默认活跃;失败仅警告)。
  - `zcode-userpromptsubmit.sh`/`zcode-posttooluse.sh` — 计划探测改指针优先,resolver 缺失兜底旧逻辑。
  - `plan-doctor.sh` — 第 2 段显示解析来源(指针/mtime)与切换指引。
- **复用上游 planning-with-files v3 实现（ledger 工作账本/plan-doctor/gate 信号升级,Rule 19.2/19.8）** — 按用户指令复用 [OthmanAdi/planning-with-files](https://github.com/OthmanAdi/planning-with-files) 已验证实现,替换自研弱信号:
  - `scripts/ledger-append.sh`(新,移植) — 追加式 JSONL 工作账本:`{"tick","ts","agent","phase","event","summary","files"}`,事件枚举 progress/phase_complete/error/gate_block/attest/note;保留上游已验证的 tick 全局单调/flock 并发/UTF-8 截断修复;plan-dir 改显式传参适配本仓惯例。ledger = 机器层工作信号,md 三文件 = 人读层(上游架构 C3)。
  - `scripts/check-3file-gate.sh` **信号升级** — 主信号从 mtime 改为 ledger 语义证据(锚点后 ledger-*.jsonl 有新增行 = 真实工作流);mtime 降为无 ledger 存量计划的 fallback。依据上游 G5 设计注记:"mtime moves on any file touch and is thus unreliable"。
  - `scripts/plan-doctor.sh`(新,移植适配) — 六段一键自检:canonicalizer/计划解析/hook 面 4 事件位+注入实跑/attestation/安装面漂移核对/延迟;恒 exit 0,诊断"静默失效"。
  - 契约同步:SKILL.md 执行循环 3c/3-File 门控加 ledger 调用点与信号优先级;critical-rules.md 19.2 重写信号优先级+新增 19.8 工作账本条款。
  - **宿主能力边界落盘**:ZCode hooks 仅 4 事件无 Stop,上游五守卫完成门(gate-stop.sh)Tier1 硬阻断在本宿主不可用,不移植;执行中强制 = posttooluse 提醒/升级链 + 契约自跑门控(plan-doctor 第 6 段注明)。
- **三文件执行中硬门控（Rule 19.2 强化）** — 治理「启动填一次后 findings/progress 停更、绕过模板末尾追加」的执行缺口(上条 Rule 19.5-19.7 只在终验查非 stub,启动填一次即永久通过):
  - `scripts/check-3file-gate.sh`(新) — Phase complete 翻转前硬校验:① progress.md 对应 Phase 段已回填 ② findings.md 本 Phase 期间有增量。mtime 判定,锚点 = progress.md Phase 段 Started 时间戳,缺失退化用 stale 阈值;exit 1 禁止翻转。设计取向「宁可误报逼一次回填,不可漏报」。
  - `zcode-posttooluse.sh` `[plan-compass]` **升级机制(Rule 19.7)** — 同一文件连续 `config.json#compass_escalate_after`(默认 2)次提醒仍无回填(mtime 早于上次提醒)→ 升级警告(违反 Rule 19.7,按 Rule 26.3 处置:登记 Error Log,终验 outcome 最高 PARTIAL);state 扩展 9 字段向后兼容。
  - **子代理回填流程绑定(Rule 19.1/22.5)** — Handoff 登记表新增「findings 落点」列;verify_done = Read 实际产出 ✓ + findings.md 回填 ✓ 双条件,SKILL.md 执行循环 3a/Rule 19 摘要/C16(收紧为可验证条款)/critical-rules.md 19.1/19.2/19.7/22.5 同步;`templates/task_plan.md` Handoff 表加列。
  - **模板低摩擦瘦身** — `templates/findings.md` 107→43 行、`templates/progress.md` 132→61 行:注释压缩、EXAMPLE 删除、Test Results 并入 Phase 段(与 19.2 三件套对齐)、Started 字段标注为门控锚点;段落锚名不变(产出落盘映射表按锚名路由)。已知局限:历史计划(旧模板生成)若重跑终验,旧注释续行会被误算实质行(方向=变松,历史计划已终结影响≈0)。
- **三文件罗盘强制（Rule 19.5/19.6/19.7）** — 补齐 findings.md/progress.md「存在但无人管」的执行缺口:
  - `scripts/check-complete.sh` 新增 **3-File Gate（Rule 19.5）**:plan 目录缺 findings.md/progress.md → exit 1;存在但为模板 stub(扣除模板行集合后实质行 <3) → exit 1;task_plan.md >500 行 → Rule 19.6 瘦身 WARNING(不阻断)。头注释同步修正(原 "Always exits 0" 与实际不符)。
  - `scripts/zcode-posttooluse.sh` 新增 **`[plan-compass]` 及时性提醒(Rule 19.7)**:findings.md/progress.md 陈旧(阈值 `config.json#findings_stale_minutes` 默认 20 / `#progress_stale_minutes` 默认 25)→ 提醒回填,独立冷却;state 扩展 5 字段向后兼容;原 plan 陈旧提醒文案改为三文件分流(状态→task_plan / 结论→findings / 动作→progress),治理"一切塞 task_plan"。
  - `scripts/init-session.sh` 新增 5 文件存在性复核:缺失/空 → `[init] ERROR` + exit 1;全通过 → `5/5 planning files verified`。
  - `SKILL.md` 新增合规项 C16 + 终验 3-File Gate 步骤 + 3d hook 响应分流;`references/critical-rules.md` 新增 19.5/19.6/19.7 条款。
- **模板标准章节「📚 必要知识储备」（20/20 模板全覆盖）** — 任务知识库对齐:计划创建时列出本任务依赖的规范/官方文档/内部知识库/文献/图书,Phase 1 开工前逐项确认「必读」项可获取,缺失 → STOP 禁止凭记忆硬写。task_plan 系(主模板+12 variant)为五类知识源表+类型示例行+Phase 1 确认 checkbox;7 个非 task_plan 模板(4 核心+3 辅助)按用途轻量适配(对齐记录/使用记录/符合性核验/知识依据/计费知识依据/储备备注/知识上下文包)。章节统一标题 `## 📚 必要知识储备` 可 grep 验收。配套:SKILL.md Rule 16 强制约束、critical-rules.md Rule 16、template-guide.md §2.4、template-mapping.md §七 同步更新;修正 template-guide 模板计数漂移(实测 5 核心+3 辅助+12 variant=20)。
- **`companion/skills/plan-resume/`** — 中断/过期计划扫描技能。与 task-planner 协同:扫描 `plans/*/task_plan.md` 等 3 处存储位置,通过「时间衰减 / 代码环境失效 / 目标已被取代」三维判定过期项,产出报告让用户决策(不替用户 resume/archive/drop)。参考 `companion/skills/plan-resume/SKILL.md`。
- **`plan-resume` v0.4 智能推进(补记,2026-09-04 随 `dcfa55b` 收编但当时未记本档)** — `scripts/score-plans.py` 综合加权打分(out_degree 50% + git_keyword_hits 30% + 失败反比 20%)与 `scripts/select-and-resume.sh` 智能推进编排(SKILL.md §7 smart-resume);当时为 cron 显式 `--auto-push` opt-in,默认 dry-run。
- **`plan-resume` v0.5 任务恢复自主化(2026-09-05)** — 用户指令"模型自主根据分析选择需要推进的任务进行完成,而不是等待用户抉择"落地:
  - **双模式契约**:恢复触发点(会话启动无活跃计划 / 用户恢复类指令 / 当前计划交付终态后)默认**自主打分选 Top 1 并续推至交付或用户决策点**;当前计划执行中的被动扫描保持只报告(防打断)。
  - **`config.json`(新增)**:`autonomous_resume`(默认 true)总开关 + 守卫阈值(`max_auto_plans_per_trigger=1` / `skip_states=[blocked,awaiting-user,hold]` / `cross_project_auto_resume=false` 恒禁 / `fresh_threshold_days=7` / `max_failure_count=3`)。
  - **`select-and-resume.sh`**:config 纯 grep/sed 加载(缺文件/缺键默认值兜底)、模式解析(flag > config)、`skip_states` 硬排除、auto 模式仓内范围守卫(outside-repo 排除)、标记 payload `mode=auto-resume`(token `[auto-pushed-by-cron]` 沿用防旧过滤失效);`--dry-run`/`--auto-push` 显式覆盖保留。
  - **SKILL.md §7 重写**(7.1 触发与授权 / 7.2 配置 / 7.3 打分 / 7.4 过滤 / 7.5 推进纪律 / 7.6 报告 / 7.7 兼容性 / 7.8 风险 / 7.9 决策记录):守卫底线(跨仓只报告、BLOCKED/[awaiting-user]/[hold] 跳过、单次 1 个、用户"不要自动续推"会话级逃生)成文;续推=按该计划自身契约接着干,不得改 Goal/VC/范围。
- **`scripts/sync-companion.sh` + `lib/install-companion.sh` 同步器改用 `find -maxdepth 2`** — 修复 companion skills 只扫顶层文件的限制,支持子目录(`scripts/`)。向后兼容 `companion/skills/task-drift-guard/`(只含顶层 3 文件)。详见 `skills/task-planner/docs/ARCHITECTURE.md` §2.6（Companion 同步器设计决策；2026-09-16 task-v074 P10 修正原悬空章节号 §4.5.2）。

### 变更

- **`lib/verify.sh` 适配软链部署模型（项目体检产出）** — 部署位为指向 canonical 的软链时,"薄壳体积 <15KB / 脚本无硬编码路径"检查不再适用(全量内容与回退默认值均为预期状态),改为校验软链指向 canonical 且经链可读;ZCode hooks 校验从 SKILL.md frontmatter 改为实际注册机制 `~/.zcode/cli/config.json`;opencode/cursor 薄壳保持 frontmatter 检查。修复后实跑 18 pass / 0 fail(此前 5 fail)。
- **清理被 git 运踪的运行时备份产物** — 移除仓根 `.backup/`(2026-08-29 旧薄壳备份,内容保留于 git 历史),新增 `.gitignore`(`.backup/`、`__pycache__/`)防止运行时产物再次入库;`.backup/` 仍是 `lib/backup.sh` 的设计备份位,仅不再追踪。
- **布局统一:外围 skill 全部迁移至仓库顶层 `skills/`** — `companion/skills/{task-drift-guard,plan-resume}` → 顶层(与 task-planner 同级),companion/ 仅留 agents/;`install-companion.sh`/`sync-companion.sh` 安装与回同步源改为顶层 skills/(自动发现含 SKILL.md 的目录,排除 task-planner 本体;新增仓根 CHANGELOG.md 校验,防止从已部署副本运行时误将部署目录当源);`todo-skill` 纳入分发范围;task-drift-guard 顶层陈旧副本以 companion 版归一(含批量漂移判定 + model 行,与线上部署逐字节一致)。`~/.agents/skills/plan-resume` 软链重指顶层新路径。
- **`plan-resume` v0.3 多格式扫描**: `scan-plans.sh` 新增 openspec(`openspec/changes/*/tasks.md`)与 spec-kit(`specs/*/tasks.md` + `specs/*/spec.md`)两个扫描位置(共 3 种存储格式:task-planner / openspec / spec-kit)。openspec 默认跳过 `archive/`(加 `--include-archived` 可开启)。
- **`extract-meta.sh` 三后端**:新增 `format=openspec` / `format=spec-kit` 分派,openspec 后端读 `.openspec.yaml` goal + tasks.md 完成度,spec-kit 后端读 spec.md 的 `**Status**` 字段与 tasks.md 完成度;原 `format=task-planner` 后端完全保留。
- **SKILL.md 报告模板**:在推荐清单表格里新增 `Format` 列 + 混合格式展示示例;报告元信息加 `格式覆盖` 行;§1 计划位置补 openspec / spec-kit 两条;§1.1 用户参数映射加 `--include-archived`;§2.1 提取字段表扩展为 7 字段 + 格式判定表。
- **`tests/smoke.sh` 5 项新测试**: openspec format / task_id;spec-kit format / 完成度 / spec.md Status 字段;加上 `--help` 检查。
- **task-planner 与 plan-resume 集成**: `references/critical-rules.md` 新增 Rule 24 — Phase complete 后**被动**调 `Skill("plan-resume")` 扫描工作区其他中断任务(不替用户续推,只产报告)。`SKILL.md` frontmatter 加 plan-resume 引用,Phase 执行循环 step 5(DRIFT CHECK 后)加 plan-resume 调用节点,Chain handoff 加 step 5。合规检查清单加 C13。`templates/progress.md` 加 plan-resume 报告检查点表。
- **task-planner 侧契约同步 plan-resume v0.5**: `references/critical-rules.md` Rule 24 全节重写为"被动扫描与自主续推"(执行中只报告 / 恢复触发点自主 Top 1 / 守卫五条 / 24.7 增"不要自动续推"降级例外);清除 24.3 编辑事故句(CHANGELOG 术语"phase_status_map 已在 [Unreleased] 段跟踪"混入规则正文);SKILL.md frontmatter references 行、Phase 执行循环被动扫描段、C13 合规项、Rule 索引四处同步,扫描时机表述统一为"DRIFT CHECK 之前"(原 SKILL.md/Rule 24/CHANGELOG 三处不一)。
- **`tests/smoke.sh` 翻修并补 v0.5 覆盖**: 新增 v0.5 用例(config 加载与缺省兜底 / skip_states 硬排除 / 默认自主选 Top1 写 `mode=auto-resume` 标记 / outside-repo 守卫 / `--dry-run` 显式覆盖);另修正 8 条自 v0.4 起即失败的陈旧断言(`extract-meta.sh` 已移除 `format=`/`task_completion_pct` 输出、`scan-plans.sh` 不再扫 openspec/spec-kit 的 tasks.md、`--help` 无 `--include-archived`,均以 git archive 对照 HEAD 证实改前即红),逐条替换为等数量当前真实行为断言,用例数不减。

### 修复

- **`plan-resume/select-and-resume.sh` python 内联段转义 SyntaxError**:打分调用内联 python 的 f-string 中 `d[\"k\"]` 反斜杠转义在 python3.12 下直接 SyntaxError,且被 `2>/dev/null` 掩盖、pipefail 放大为 EXIT=1 报告截断;改为先赋局部变量再进 f-string(v0.5 改造中发现,顺带修复)。

### 删除

- **仓根 `README.md` / `INSTALL.md` 英文版删除,移入 `skills/task-planner/{README,INSTALL}.md`**（2026-10-02 task-v117 回填 D6-19,commit 2337ce0）— 英文版文档随 skill 包归入 skill 目录,仓根不再保留独立英文 README/INSTALL;中文版 `README_zh.md` / `INSTALL_zh.md` 维持仓根不动。


## [2.0.0] — 2026-08-08

### 新增
- **`scripts/install.sh`** —— 一键安装器，支持 `--target`、`--dry-run`、`--force`、`--source`、`--no-validate`、`--uninstall`。默认安装到 `~/.claude/skills/task-planner/`
- **`scripts/validate.sh`** —— 安装后完整性检查：`.sh`/`.py`/`.ts` 语法检查、JSON 验证、frontmatter 检查、模板存在性、可执行权限
- **`scripts/uninstall.sh`** —— 安全卸载，支持 `--dry-run`、`--force`、`--target`。操作父目录前会询问确认
- **`README.md`** —— 项目概览、功能特性表、快速上手、项目结构、验证契约说明、多任务并行模式、文档索引、配置参考、许可、贡献链接
- **`README_zh.md`** —— 中文版本 README
- **`INSTALL.md`** —— LLM 自动安装代码块 + Linux/macOS/WSL/Windows 手动安装说明
- **`INSTALL_zh.md`** —— 中文版本安装说明
- **`CHANGELOG.md`** —— 本文档
- **`CONTRIBUTING.md`** —— 开发流程、脚本规范、PR 检查清单
- **`CONTRIBUTING_zh.md`** —— 中文版本贡献指南
- **`examples/full-workflow.md`** —— 端到端演示：从请求到规划到执行到验证到交付
- **`CLAUDE.md`** —— 仓库级 Claude Code 指南（目录结构、开发工作流、常用命令）
- **`scripts/check-complete.ps1`** —— `check-complete.sh` 的 PowerShell 镜像（原生 Windows 支持）
- **`scripts/init-session.ps1`** —— `init-session.sh` 的 PowerShell 镜像（原生 Windows 支持）

### 变更
- `README.md` 由 1 句话扩展为完整项目文档
- 任务计划模板注释更新为中英双语标题
- `validate.sh` 中 TypeScript 严格类型检查降级为警告（`sync-ide-folders.ts` 依赖的 `@types/node` 非 Skill 硬依赖）

### 修复
- `init-session.ps1`：硬编码路径 `skills\plan\templates\` 修正为 `skills\task-planner\templates\`
- `init-session.ps1`：补全缺失的 `verification.md` 模板复制（之前只复制 4 个文件，Shell 版复制 5 个）
- `sync-todos.sh`：`stat -c %y` 是 GNU 专属，现增加 macOS BSD stat（`stat -f '%Sm'`）兼容
- `CONTRIBUTING.md`：Python 脚本路径 `scripts/session-catchup.py` 修正为 `skills/task-planner/scripts/session-catchup.py`
- 全部 `<owner>` / `<you>` 占位符替换为实际 GitHub 用户名 `napoler`
- `INSTALL.md`：修复残留中文文本（第 26 行）

### 删除
- 无。所有现有 Skill 文件均保留（详见提交记录中 `skills/task-planner/` 的无操作 diff）。

---

## [1.0.0] — 2026-08-01（初始提交）

- 裸 Skill 包 —— 从内部开发环境复制的 `task-planner` Skill 文件
- 无分发表面（无 README、无安装脚本、无文档）
- 内容：`SKILL.md`、`config.json`、`reference.md`、`examples.md`、`scripts/`、`templates/`、`references/`
