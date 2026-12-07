<!-- subagent_dispatch.md — Agent() 派发 prompt 模板(Rule 22.4)
使用方式:主进程读本模板填九字段作 Agent() prompt | 已填示例与主进程参考段(例/Resume/STOP)外置 ${TASK_PLANNER_ROOT:-$HOME/.zcode/skills/task-planner}/../task-dispatch/references/dispatch-examples.md（按需加载）；触发：需要派发示例、Resume/STOP 参考段或填写 dispatch 模板时；关键词：派发示例 dispatch-examples Resume STOP [2026-09-27 task-v091 B-1] | 禁止:省略任何必填字段;字段值使用占位符 {placeholder} 形式,调用方替换 -->
<!-- 填写指引 Why（task-v115 线C 补强，Rule 45.2/45.4）:
  ① 何时用: 每次 Agent() 派发子代理前，主进程以本模板为 prompt 骨架逐项替换占位符；
     子代理无会话记忆，prompt 必须自包含（22.4a 自包含原则）——缺字段=子代理无据判断。
  ② 为何九字段: 字段=「子代理决策最小信息集」——目标(§1)/输入(§2)/验收(§3)/禁改(§4)/
     路径(§5)/预算(§6)/返回格式(§7)/checkpoint(§8)/上下文预算(§9)；缺验收=子代理无从
     自证完成，缺禁改面=踩踏其他并行任务，缺 §7/§8=产出无法回收（无机器可解析返回/
     无落盘检查点，返回消息丢失即全丢）。
  ③ 为何 §7 固定 8 字段且字段后仅允许可选第 9 行 spec_receipt: 去口供化（Rule 25.4 stats 机器消费）
     + 防子代理返回后附口供稀释结论；spec_receipt 是规范基线逐条核验回执（计划存在 SPEC-* 行时必填，
     无基线计划填 none），校验器 check-subagent-return.sh 只接受 confidence 之后最多一行非空该字段，
     其余块尾内容一律违规；备注一律进 blockers 或 checkpoint「最终结论」段。
     [2026-11-26 task-spec-consumption-chain C1：原「8 字段之后不得有任何内容」与新第 9 行冲突，已按脚本口径收紧表述] -->

# Subagent Dispatch Prompt

## 1. 目标
{goal_one_sentence}
> 本会话只执行本 S-unit：完成后交回主进程验收，再由主进程派发下一个 S-unit（Rule 46.1）；禁止本会话内领取多个 S-unit 或批次追加

- **需求锚（Rule 51.1a，task-v131）**: {requirement_anchor} — 需求相关 S-unit 必填；格式=治理 R 条目逐字引用 `R<n>:「<用户原话>」`；禁转译/缩写/换算（判例：用户「一个月」被两次改写为「前 72 小时」）；需求无关的纯机械 S-unit 可写「不适用（纯机械单元）」**双锚升级（Rule 80.8④）**：需求锚须同时带专档（user-session-log.md）同号条目 #N 逐字原话——子代理在隔离上下文中感知的是原话面而非仅 task_plan 转译面；两锚并存，冲突以专档原话为准。
<!-- 2026-10-05 task-v131: 派发侧锚（Rule 51.1a 追加子句 / 53.5 载体清单）——子代理无会话记忆，转述后的目标易被上游改写漂移（判例见上字段行）；逐字引用 task_plan.md「🎯 用户需求原文」区块的 R 条目作本 S-unit 目标锚，让子代理对齐用户原话而非转译版；纯机械单元（记账/搬运类）写「不适用（纯机械单元）」即可，不强行挂 R -->

## 2. 输入(计划四文件必传,绝对路径 — Rule 22.4a 读写契约)
- task_plan: {plan_dir}/task_plan.md — 只读(状态由主进程翻转,禁止修改)
- findings:  {plan_dir}/findings.md — 可读;可写=仅追加 `#### [sub:{seq}-{type}] <标题>` 到 `## Research Findings` 段末(`## Technical Decisions` 前),禁改既有内容
- progress:  {plan_dir}/progress.md — 可读;可写=仅在当前 Phase 段「Actions taken」下追加 `  - [sub:{seq}] <摘要>`,禁改 Status/Started
- knowledge-brief: {plan_dir}/knowledge-brief.md — 只读(知识底座,主进程单写者;调研类 S-unit 的材料包摘要必须引用其 §1-§5 节锚点,Rule 62.4;[2026-10-08 task-v145] 四文件契约第 4 文件,Rule 62.2 不可收窄)
- 检索优先契约（Rule 63，task-v147）：任务中遇到不知道/不清楚的事实、报错、API 用法 → 第一反应检索资料（①本地 ②--help/man ③官方文档/网络搜索 ④社区），检索结论必须附来源锚；**穷尽检索前禁止以「不知道/无法确定」作答**；查证后仍无法解决 → 如实写 blockers 并附已检索清单，**禁止编造检索结果**（编造=Rule 26 Q3 最高档违规）
- **反死磕触点（Rule 75.2）**：执行中遇阻（不知道/不确定/报错/选型）第一动作=评估网络检索，同一思路连续尝试 ≥2 次无外部输入→必须转入检索，禁以本地死磕为默认路径
- 材料包绝对路径/来源:取自 task_plan.md 该 Phase S-unit 表「输入」列(计划期预写):{path_1} {path_2}(此处只填路径,总量受 §9 预算约束)
- **项目级连续性资产与前序产出（序列/长文连续任务必附，Rule 107.2/22.4d，2026-11-17 longform-continuity 增强）**：{项目级资产：outline+本单元大纲段, setting-bible/设定库, knowledge-base, structure-map/脑图路径} {continuity 台账绝对路径} {紧邻前序单元/章节产出绝对路径} {相关更早单元/章节或设定节点路径（按台账/大纲定位）}——执行体首动作=加载 `skills/longform-continuity/SKILL.md` 并按其方法论**全局检索与回读**（总纲对应段+相关设定/知识+台账+前序及相关历史），完成一致性检查后再动笔；未检索/回读禁动笔，禁止摘要替代、禁止静默覆盖既有设定；非序列/长文连续任务填 none
- **用户输入一致性约束（Rule 85，P0）**：当用户上传图片/文件/数据时，输入路径必须明确记录在本段。子代理必须使用这些路径，禁止替换为无关内容。路径不存在时必须报告错误，不得自行替换。输出必须与输入有合理的关联性。
- findings.md 相关摘要(≤10 行):{findings_excerpt}
- 上下文依赖:{context_dependencies}
- 工具面提示（Rule 40）: 若该 S-unit 执行工具面非 Agent 子代理（如 workflow 编排/机械脚本/卫星技能）,须在本节注明所用工具与选择理由;「🧰 工具选择与编排」区块（计划内）是上游分析记录,本任务书按其结论派发。
- 并行组声明（Rule 21.4，10-02）: 若该 S-unit 属并行组,须注明组名——计划 frontmatter `parallel_groups:` 组名清单 + S-unit 行/本任务书标记 `[parallel-group:<组名>]`;独立性四问（①文件集②资源③输入④验收依赖,任一 yes=不同组转串行）见 Rule 21.4;只读类预置组沿承 `[readonly-parallel]`;未声明组=串行槽。并行组成员由主进程在同一消息内并发派发（Rule 96.4）,本任务书被并发派发属正常形态,验收仍逐成员独立三证据（Rule 21.4）。

### 伴飞技能（Rule 59.2，任务书派发侧载体）
- 取值规则: 计划 S-unit 表「伴飞技能」列值非「无」时本节必填,列值为「无」写「无（纯机械单元）」。
- 注入格式: 伴飞技能 SKILL.md 绝对路径:{escort_skill_path}；子代理首动作：Read 该路径对齐方法论后再执行本任务。
- 重型技能规则: 若该技能 SKILL.md 全文 >300 行（或含多 variant 文档）,本节另附主进程提炼的 ≤20 行要点 + 全文路径供子代理按需回读,禁止要求子代理通读全文——防上下文叠加（Rule 59.2 / R3）。

## 📚 必要知识储备
<!-- WHAT: 派发时必须注入的知识源(随 prompt 注入 — prompt 自包含);全文摘录或路径引用,保证子代理无会话记忆也能对齐知识库 -->
<!-- Why 台账供料纪律(2026-10-05 task-v137 S2, 收窄提案落点 2): 基线定数(行数/Rule 编号/实体清单/selftest 基线)已由台账承载;prompt 逐项内联重建(v116 A2 变体)无时效戳,锚漂移后即成谣言源——一律经 brief §2/§3 台账路径锚供料(21.2.1 台账供料优先),禁既贴台账原文又给路径(22.4 §9 既有纪律) -->
| 知识源 | 定位 | 注入方式 |
|--------|------|---------|
| {knowledge_brief}(`<plan-dir>/knowledge-brief.md`,任务知识简略要点) | §1-§5 五段:速览/已验证事实/文件锚点/易错点/S-unit 材料包索引 | 材料包段引用对应节锚点;brief 存在时必读其索引节(§5) |
| {spec_baseline}规范基线(Rule 51.15/22.4e；必填) | 由 python3 <skill>/scripts/planctl.py spec-brief 输出原样粘贴，禁手写/转译；从已 attest 锁定的 task_plan「🔒 规范基线」区块逐条原样抽取：`spec_id + 约束原文(verbatim) + 双向判定式(区间上下界齐全) + 来源锚 + sha256`；无基线任务填 `spec_baseline:none(经 spec-scan 确认)` | 派发 prompt 逐条携带，禁转译/放宽/只传单边；子代理 checkpoint 强制段=逐条核验表 `约束→观测→PASS/FAIL`；基线项缺边界或未携带=派发无效 |
| {locked_decisions}既定项台账(Rule 122；有台账必填) | `python3 <skill>/scripts/planctl.py locked-list` 输出原样粘贴：每条 `id + item + anchor`；无台账填 `locked_decisions:none(python3 <skill>/scripts/planctl.py locked-list 确认)` | 派发 prompt 逐条携带；子代理**禁改既定项**（不得重写/拆解/省略/降级为可选）；产出与既定项冲突=非法，须在 blockers 回报而非自行修正；主进程按 122.6 复核，禁以自报为证据 |
| {baseline_injection}基线定数(行数定数/Rule 编号/实体清单/selftest 基线) | 台账路径锚(`plans/.rule-reservations.jsonl` 等既有台账产物;缺口维度如实回填 brief §2 原文锚) | 一律经 `<plan-dir>/knowledge-brief.md` §2/§3 台账路径锚供料;派发 prompt 禁止内联重建基线定数(收口 v116 A2 变体;21.2.1 台账供料优先) |

## 3. 验收标准(2-5 条可观察证据)
- [ ] {acceptance_1} / {acceptance_2} / {acceptance_3} / {acceptance_4}(可选)
- **No-Placeholder 契约（Rule 21.6.4）**: 任务书禁 TBD/待定/占位符描述；执行者（低档模型）拿到任务书必须无需追问即知做什么（§1 目标一句）+怎么做（§2 方案/步骤）+做到什么程度（§3 验收可观察）；材料必须实指绝对路径+摘要，禁「参考相关文件」类模糊指代
  - 双明确: 目标明确（§1 一句话说清做什么）+ 方案明确（§2 绝对路径+摘要，禁模糊指代）
  - 验收可观察: §3 每条验收必须可机器验证（grep/文件存在/命令输出），禁「确保质量」等不可测描述
- **输出示例契约（Rule 113）**: S-unit 产出若声明输出格式/结构（JSON/Markdown 表格/YAML/文件树/API payload 等），任务书须携带 `task_plan.md`「🧩 输出示例与格式契约」区块对应条目路径锚 + 内联示例摘要（≤10 行）；子代理返回产物须与 `example` 形态一致方可判验收通过。禁只写「输出 JSON」而不给样例（用户 2026-11-25 投诉根因）。

### 3b. 双轮质检与同步完整性（Rule 103 — task-dualqc-20261104）
本任务书默认承载 Rule 103 双轮质检，执行体与主代理各有义务：
- **第一轮·自审（执行体义务，103.2）**：完成本任务后、返回消息发出前，按 §3 验收标准逐项自核执行度（产出存在性/完整性/正确性抽样）；自审结论写入 §8 checkpoint「自审段」（逐条验收项→自核结果+证据锚 file:line+遗留缺口），返回消息 8 字段契约零改动（字段内引 checkpoint 锚）；自审不得只报 PASS，有遗留缺口必须如实列出。「自审段」为 §8 checkpoint 内子段，非返回消息新增字段（8 字段顶层契约不变）。
- **第二轮·独立复检（主代理派发，103.3-103.5）**：主代理 Read 产出后派全新子代理复检（与执行体零共享上下文），复检任务书只含五要素：①对象=产出文件绝对路径清单 ②标准=本任务书 §3 验收原文逐条（禁改写扩散）③判定口径=逐条 PASS/FAIL+证据锚（file:line），结论单行 ④禁令=只读不改/不重做/不新增需求/不扩范围/输出精简；复检体档位=执行体档位升一档（轻→中→重封顶，103.4），只读审查。
- **第二轮·全文回读要素（103.3a，2026-11-14 task-audit-fullreread-20261114）**：复检任务书须声明被修改文件绝对路径清单，并要求复检体完整回读全文（分页读完，非 diff/非片段）+整体分析四维（结构完整性/落点正确性/交叉引用一致性/语义连贯）+回执附读取范围证据；缺证据=复检无效。
- **同步核对清单（103.6）**：本任务变更集 ≥2 个仓库受管文件时，主代理派发复检前必须产出同步核对清单（关联面推导四族：同族字面面/引用面/部署镜像位/受影响断言面 → 逐文件核对项+状态），作为复检任务书验收输入；清单全绿才可翻转 Phase complete。
- **豁免**：L0-E 纯执行档/纯查询零产出类/mini 计划档/计划期显式登记豁免（103.7）——豁免在计划 S-unit 表登记，不在本任务书临时豁免。

## 4. Scope 禁改清单
- 禁止修改:{forbidden_path_1}, {forbidden_path_2} | 禁止操作:{forbidden_op_1}, {forbidden_op_2};默认禁止 git 写操作(add/commit/checkout/reset),只读 git diff/status/log 允许

### 4b. 变更类型约束（Rule 74 三判门，P0）
派发时明确告知子代理本次任务的变更类型，子代理必须严格遵守：
- **增量（默认且优先）**：只追加、既有条目逐字保留不动；禁以"整合/去重/顺手重构/格式化"名义回写既有条目
- **替代（禁默认，四条件全满足才可）**：① 既有内容被新证据或回归测试证伪，或已被用户明示否决/作废；② 替代范围完整覆盖旧场景；③ 替代前已 Read 旧内容全文；④ 替代后既有守护/selftest 全绿。缺任一 → 回落增量
- **删除（最高门槛）**：必须取得用户逐项授权；未授权只可停用/标记，禁物理删除
- **判据**：先问是补充还是替代——补充是常态，替代是例外，删除是特许；未做三判即写入 = P0 违规
- **执行要求**：子代理在执行前必须判定变更类型，并在返回结果中明确说明变更类型（增量/替代/删除）及依据

## 5. 工作路径
- worktree 绝对路径(若在 worktree 中):{worktree_abs_path} | 否则 cwd:{cwd}(不切换 CWD,用绝对路径操作文件)

## 6. 时长预算
- 任务类型:{type} → 超时阈值:{timeout_minutes} 分钟;超过阈值:立即返回 partial,报告未完成部分

## 7. 返回格式(严格 — Rule 22.4b:8+1 字段（spec_receipt 为条件字段：计划存在 SPEC-* 基线行时必填，无基线填 none）,逐字段填写,字段名与顺序不得改、不得增删、无内容填 none;**8 字段之后仅允许可选第 9 行非空 `spec_receipt:`，其后除收尾 ``` 围栏外不得有任何内容**,备注一律写 blockers 或检查点；口径与 check-subagent-return.sh 判据二/三一致)
```
status: done | partial | failed | timeout
acceptance: <n>/<total> pass — [1:PASS 2:PASS ...]
   统计/测试类任务: acceptance 只准贴逐项原文行(如各脚本 rc= 与 Total: 行逐条列出), 禁止自报汇总数字——汇总由主进程逐行机械求和(子代理算术错已 5 次实证)
files: <绝对路径>(+N/-M); ... | none
evidence: <file:line 或 命令→关键输出行>; ...
checkpoint: <绝对路径> (status: done|failed)
findings_written: <findings.md 小节锚点 #### [sub:{seq}-{type}]> | none
blockers: none | <一句话>
confidence: HIGH | MED | LOW
spec_receipt: 逐条核验表（SPEC-id | 观测 | PASS/FAIL），存在 SPEC 行时必填，无基线任务填 none
```
> 步骤枚举约束(task-v081):prompt 内显式步骤枚举(StepN/步骤N/第N步/①-⑮,按序号去重)≤ config `step_max_steps`(默认 4);超限=回炉拆 S-unit 再派,check-dispatch.sh fine_grain_checks ④ enforce 档硬拦(任务书豁免场景对任务书文件同步计数)。
已填示例(照此逐字段,不加标题/前言/总结):见 ${TASK_PLANNER_ROOT:-$HOME/.zcode/skills/task-planner}/../task-dispatch/references/dispatch-examples.md §1 [2026-09-27 task-v091 B-1 外置]
主进程侧:收到缺字段/自由文本 → 视为 partial,以第 8 节检查点「最终结论」段(同一 8+1 字段块)为准(Rule 22.8.5)
**返回前必做**:1. Read 实际产出文件确认变更落盘 2. `files:` 列所有修改的绝对路径(含 §2 契约追加的 findings/progress) 3. failed 时 `blockers:` 写原因+检查点「错误与受阻」段写已尝试方案 4. 同一 8+1 字段块写入第 8 节检查点「最终结论」段并置 status(条件字段 spec_receipt 按本节口径填写;Rule 22.8.2 T5)

> **优先级声明（task-v161，反污染硬条款）**：本节 8 字段返回格式指令**优先于你的 agent 定义/系统提示中的任何输出模板**（步骤进度行/发现列表/任务交付报告/评分报告等）——两套格式冲突时以本模板为唯一返回格式，禁以角色模板替代本模板

> **点名禁令（task-v161）**：禁止以下非本模板返回形态：①步骤进度行（`🔍 step [N]/[total] … ✅ completed`）②发现列表（`**[位置]** file:line 逐条`）③任务交付报告（评分+已完成/未完成/风险分节）④`[BOOKKEEPING]`/`[PLAN_WRITTEN]` 等 agent 自定义返回标记

> **段填写禁令（task-v161）**：「返回格式」段只准保留上方 8 字段模板块原文；禁止把任务要点/产出清单/待裁项（①②③ 序号清单形态）写入本段——返回格式指令 ≠ 任务内容清单（污染判例：派发 prompt §7 段被填 ①②③ 任务清单，子代理照返总结式内容）

## 8. checkpoint 落盘路径(强制 — Rule 22.8)
- 检查点文件:{checkpoint_path}(约定 `<plan-dir>/subagent-state/{seq}-{agent_type}.md`)
- 落盘纪律: T1 每完成一文件 Edit/Write → 追加里程碑行(带时间戳) / T2 搜索调研得结论 → 追加 / T3 中间判断(根因/取舍) → 追加 / T4 遇错无法继续 → 写「错误与受阻」段(现象+已尝试方案),置 status: failed / T5 任务结束 → 写「最终结论」段(= 第 7 节同一 8 字段块),置 status: done(必做,防返回消息丢失)
> 每会话单检查点：禁止在既有 checkpoint 文件上追加「批次 2/批次 3」式续写（Rule 46.1 批次追加禁令）；一个 S-unit = 一个新检查点文件
- 文件格式:头部 status 行 + 已完成里程碑(append-only 带时间戳) + 进行中 + 产出文件清单 + 错误与受阻 + 最终结论;纯 markdown,无 frontmatter

## 9. 上下文预算(强制 — Rule 22.4 第 ⑨ 字段,小模型短上下文友好)
- 本 prompt 总长 ≤ `config.json#subagent.prompt_max_chars`(默认 3000 字符);超出=材料没在计划期拆好,回 S-unit 表把输入拆成"路径 + ≤10 行摘要"再派 | 超限补救(Rule 35.3):拆细后仍超 → 大内容写入 <plan-dir>/subagent-state/{seq}-prompt.md 或材料包文件,prompt 只放「绝对路径+第一步 Read 该文件」指令,禁止失败收场/静默截断
- 只注入本 S-unit 所需材料(路径 + 摘要),**禁止**贴 task_plan.md / findings.md 全文或大段源码 | 子代理侧:只 Read 本节列出的路径/区段,不做计划外探索;疑问按第 4 节 Scope 处理,不扩读
## 10. 防幻觉契约（Rule 71.5 — 派发默认段，禁删）

【防幻觉契约】你的全部事实性输出必须带来源锚（file:line / 命令原文 / URL / 已读区段行号）四者之一；禁止无来源的具体化（包括把推测写成事实、替调用方补细节、填模板空段）；信息缺失一律显式写「未验证」或「暂无」并说明缺什么；结论区必须「事实+锚点」成对，无锚点行=违规退回；禁止以「合理推断」为由省略锚点。
> 写入前五问（Rule 71.2）：①每个具体事实有第一手来源吗 ②是否在填模板空段 ③读者能按锚点复核吗 ④中断重启后能从磁盘证据重建吗 ⑤写的是「我记得/我读到过」还是「我觉得应该有」——任一不过=改写为显式占位再写入。

<!-- resume_from / STOP 上报模板(主进程专用,Rule 22.8.4 / 22.7.1)已外置 ${TASK_PLANNER_ROOT:-$HOME/.zcode/skills/task-planner}/../task-dispatch/references/dispatch-examples.md §2/§3 [2026-09-27 task-v091 B-1] -->

## 定稿可行性判别模式（Rule 74.4 — 计划定稿后/重大修订后/合并回前派发）
派发独立子代理（上下文与主会话隔离，材料包=计划全文+涉及规则/模板原文完整传入，禁只传摘要）；判别三维：可执行性（每 Phase/S-unit 有明确输入/验收/边界，无空段占位）/相容性（与既有规则/模板/守护无冲突，引用锚真实存在）/风险性（爆炸半径=触及文件数×运行中基础设施权重；回滚路径存在）；三态结论：PASS（放行）/PASS-WITH-RISKS（登记风险项+缓解后放行）/FAIL（禁执行，回炉修订后重判）；结果 30 秒内落盘 findings.md+progress.md；档位按 Rule 43.2 min 档即可；豁免=mini 档或单文件 ≤3 行 trivial（登记一行理由）。
