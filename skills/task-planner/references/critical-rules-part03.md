# Critical Rules 分卷 03（Rule 索引见 references/critical-rules.md）

> 触发：需要查阅本卷覆盖的规则原文时；关键词：critical-rules 规则全文

### Rule 80（用户会话逐字记录与只写不改纪律 — task-v169）
<!-- 编号说明（task-v169 CR-N1）：Rule 77/78/79 为 task-v168 经 plans/.rule-reservations.jsonl 预留但未落地的编号（其方向经用户否决、工作 parked 未合并主仓）；本规则编号 80 由预留台账顺位取得，序号非连续是「预留未落地」的既成事实，非跳号错误——落地 77/78/79 前 SKILL.md 全集索引口径维持 1-80。 -->

> 用户需求与对话内容逐字落盘第 7 计划文件 user-session-log.md，append-only 只写不改（需求锚 R1/R4/R5）；与 Rule 51.1 逐字口径、Rule 74.3 变更标注表、attest 哈希锁（Rule 20/51.7）联动。

80.1 **建档与记录范围**：每个计划目录必须有 user-session-log.md（init-session.sh 六文件 verified 之后独立建档块 + 独立存在性复核，幂等跳过重复 init（机制本体见 init-session.sh 建档块与存在性复核两段））；记录范围=用户提交的任务需求与对话内容（含纠正/否决/追加/「继续」类短消息，R1「全部都记录」），逐字口径同 Rule 51.1（禁转译/缩写/合并）；条目格式 `## #N | 日期 | 来源` 与恢复协议以 templates/user-session-log.md 为口径源。

80.2 **只写不改（append-only）**：历史条目禁修改/禁删除/禁重排，唯一合法写操作=文件尾追加（R5「这些文档只写入不修改，记录性内容只记录不修改」）；发现历史条目有误→末尾追加「更正说明」新条目（引用原条目号），禁回头改旧条目任何一字。

80.3 **写入时机与写入者**：用户发言到达后立即追加（宪法 §八 即时落盘纪律「到达即落盘」），禁止攒批/deferred；写入者=主进程单写（与计划文件罗盘单写者纪律同构），子代理对该文件只读不改（派发契约中声明只读，同 Rule 22.4a task_plan 只读契约写法）。

80.4 **恢复协议**：会话中断/压缩/重启恢复时 user-session-log.md=用户意图权威源，先读本文件再读 task_plan.md；两者冲突时以本文件为「用户原话」事实源，task_plan.md 侧按 Rule 74.3 变更标注表对齐，禁反向改写本文件。

80.5 **与 attest 哈希锁的边界**：task_plan.md 受 Rule 20/51.7 哈希锁（改即 [PLAN TAMPERED]），故用户会话记录禁入 task_plan.md 正文，外置本专档；task_plan.md 的「🗣️ 用户会话逐字记录」指针区块为纯静态（仅专档路径+铁律+恢复协议），禁条目计数/首末条目标记类可变内容（可变内容破坏指针区块静态性与 append-only 载体一致性）。

80.6 **守护机制（零新 config 键，71.7/64.6 同范式）**：① init 建档+存在性复核（缺/空即 ERROR，禁静默放行）；② check-complete.sh SESSION-LOG GATE 指针区块门控——有指针且专档缺失/空=FAIL，无指针=存量计划 SKIP，env-only 档位降级 `TASK_PLANNER_SESSION_LOG_ENFORCE`（enforce=FAIL 阻断 / warn=告警不阻断（默认）/ off=整门跳过；无 config.json 键，档位解析写法对齐 Rule 34.6 env 开关先例）；③ selftest-session-log.sh 静态断言（Rule 80 子条文本锚 + 模板锚 + 指针区块纯静态负断言）；**零新 config 键**——本规则不引入任何 config.json 键（properties 键数恒 46，env-only 开关；task-v172 CA-1/CA-2 新增 smart_inject_interval+light_tier_interval_multiplier 2 键，44→46）。

80.7 **理解镜像（模型理解同步记录，task-v186）**：主进程在每条逐字条目落盘的同一动作中，紧随其后追加一条同号配对的「理解镜像」块（格式 `### #N 理解镜像 | 日期`，口径源=templates/user-session-log.md）——内容=模型当时对该条用户请求的整理理解，要点化 ≤10 行（任务对象/范围边界/验收期望/约束假设择要包含；琐碎消息可一行）。**定位与约束（四条）**：① 镜像=非权威对照面，唯一用途=回溯时与逐字原文对照、定位错误是否源于理解偏差（判例锚=plans/task-v186-understanding-mirror/user-session-log.md #1）；与逐字原文冲突一律以逐字原文为准（80.4 权威序延伸），禁以镜像改写需求、禁替代 R 行逐字锚（Rule 51.1 不受影响）；② append-only 同 80.2——理解事后演进时追加「### #N 理解镜像更正 | 日期」新块（注明改判要点与依据），禁改旧镜像一字；③ 写入者=主进程单写（80.3 同面），子代理只读；④ 逐字条目与镜像块一对一配对（同编号），禁只录其一。**机制（文本优先 L0-T——对齐 86.7/89.6/90.6/92.7 范式）**：判定面=LLM 行为+本子条文本锚+templates/user-session-log.md 格式锚，零新增守护脚本/零新 config 键（selftest-session-log.sh SL 断言面不扩——机器化 opt-in，仅用户显式要求才建）；首例 dogfood=task-v186 自身专档。

80.8 **决策前读取纪律（task-userlog-recall-20261105，用户原话「你必须要对，技能中，必须要对这个文件进行的有效利用」）**：user-session-log.md 专档不止写入面（80.1-80.7），五类决策点**必须先读专档再决策**——① 上抛裁决前（AskUserQuestion/暂停请示/escalation 前）：先 Read 专档最近条目（尾部 ≤30 行），所问问题已有用户原话裁决/要求 → 按原话执行禁再上抛（事故判例：用户补充新要求后 agent 反过来问「这些问题如何决策」=抛弃用户指令）；② 新指令反思门：Rule 102.0 反思第⑤问对照专档既有条目，冲突以逐字原话为准（80.4 权威序延伸）；③ 完成声称与交付前：Rule 51.3 需求覆盖核对=task_plan R 条目+专档同号条目双锚（权威序=专档原话面 > task_plan 转译面，防转译面冒充原话面）；④ 子代理派发需求锚双锚：需求相关 S-unit 派发 prompt 需求锚字段带专档条目 #N（templates/subagent_dispatch.md）；⑤ 周期对照：Rule 19.7 3f 周期性三文件对照时纳入专档尾部原话（每 S-unit 完成节点 Read 专档尾部 ≤30 行回顾——承载用户「定时回顾」要求）。会话恢复场景=80.4 既有读取义务不变（本条不新增恢复触发）。**机制（文本优先 L0-T，对齐 80.7 范式）**：判定面=LLM 行为+本子条文本锚+templates/user-session-log.md 消费点区块锚；机器面=selftest-session-log.sh SL 断言扩展；零新 hook 逻辑零新 config 键。**2026-12-07 扩面**：① 上抛裁决前除读当前专档尾部，还须产出跨任务历史裁决召回回执（Rule 32.2 / `decision-recall.py` / `check-decision-recall.sh`），**肯定锚与否定锚同级**；只召回当前计划 = 召回未完成，禁上抛。⑦ 选项生成前见 Rule 122.1/122.2 五禁。

80.9 **权威母目录定位（authority-ledger，task-authority-ledger-20261202）**：仓库根 `authority/` = 跨会话、跨任务的用户一手权威库；只收用户明确指令/授权/禁令/裁决（kind 固定 explicit）。权威源=各主题 `auth-<topic>.jsonl`（append-only）；`*.md`/`INDEX.md` 为 `authorityctl render` 派生视图（禁手改，`check` 以哈希判 FAIL）。与 user-session-log 分工：uslog=会话内原话事实源（80.1-80.8 不变），authority=经用户确认的跨会话精选子集，只存引文+provenance 指向 uslog 行号，不复制可改写原话副本（避 80.4 双权威漂移）。

80.10 **收录门槛（fail-closed）**：唯一写入口 `python3 skills/authority-ledger/scripts/authorityctl.py`；写入三条件——① 引文逐字命中来源文件 `>` 引用块（来源白名单：`plans/*/user-session-log.md`、`authority/inbox.md`）；② 显式 `--confirm-user`（用户当次明确授权）；③ 引文去重。缺任一即 exit 3 拒写；无 inferred 通道，模型推断/网络结论/agent 建议一律不入库。新增/撤销/取代均需 `--confirm-user` 并写 `.authority-log.jsonl` 审计。

80.11 **分片与大小上限**：单文件 ≤ `max_file_bytes`（默认 64KB）；追加时按 JSONL 与 MD 双阈值判断，超限自动新建 `-partN`；`INDEX.md` 记录分片与字节数；`check` 复核所有文件不超限。主题表=技能 `config.json#topics`（默认 explicit/forbidden/scope/decision/positioning），数据驱动不写死业务域。

80.12 **消费四时点**：① 计划启动：读 `authority/INDEX.md` + `authorityctl brief`，相关 active 条目入计划 R 锚；② 会话恢复：先读 INDEX+brief 再读 uslog；③ 纠偏/偏移检查：drift-checker 判定前 `search` 相关决策，与 active 权威冲突=BLOCKED 并引条目 ID，禁把已定决策重新包装成选项上抛（Rule 122 五禁延伸）；④ 任务收尾：`collect --plan-dir` 列候选 → 用户勾选 → `--apply --confirm-user` → `check`。**2026-12-07 补第五时点**：任何 2+ 方案/选项/推荐呈报前必须先跑 `check-decision-recall.sh` 并附 `[decision-recall:<id>]` 召回卡（否定面与肯定面同检）；收尾 collect 时否定类候选必须提示晋级 `auth-forbidden.jsonl`（仍须 `--confirm-user`）。

80.13 **变更与冲突消解**：新旧授权矛盾用 `supersede --old --new --confirm-user` 追加取代链（旧条目保留原文，status=superseded）；撤销用 `revoke`（需用户原话）。采信序：用户当前原话 > authority active 条目 > 已锁 Decisions（122）> 计划文本；`check --strict` 校验引文仍在来源、supersede 链不悬空、派生视图未被手改。

80.14 **权威倒置封堵（用户铆钉指令保护，task-authority-inversion-gate-20261206）**：用户显式下达的硬性要求（铆钉：含「必须/禁止/每句/硬性/固定」类字面格式或行为约束）的权威恒高于任何派生载体（指南/简报/reference/skill 文档/其新版章节）的规格文本。执行体面对两者冲突时，禁止宣告「真源取代用户要求/以现行真源为准/原要求意图已满足」并继续执行——唯一合法出口=停下向用户呈现冲突原文并请求显式裁决：维持铆钉（派生载体让位，继续按铆钉执行）或撤销/放宽铆钉（走 80.10/80.13 supersede/revoke --confirm-user 通道登记后按新裁决执行）。绕过通道的取代宣告=权威倒置（投毒级回归），机器门 check-authority-inversion.sh 负责机械封堵。**意图转译不豁免**：执行体自行解读用户「意图」后宣告字面要求「已满足」同属封堵面（判例锚=plans/task-authority-inversion-gate-20261206/user-session-log.md #1）。机制（零新 config 键，80.6 同范式）：交付面（findings/progress/verification/knowledge-brief）扫描=check-authority-inversion.sh，检出与 uslog 铆钉锚词条目对冲的取代宣告且 .authority-log.jsonl 无对应 supersede/revoke 审计→FAIL；档位 env-only TASK_PLANNER_AUTHORITY_INVERSION_ENFORCE（enforce=阻断/warn=默认不阻断/off=跳过）；守护=selftest-authority-inversion.sh（静态条款锚+事故形态 fixture 判例回放正负控制）。

<!-- [2026-10-12 task-v170 S4 追加] 新增 Rule 81；原因=用户判定 plans/ 堆积为严重缺陷（R2 需求锚「这是严重缺陷，必须添加归档」），完成流程末段缺一环归档步骤需制度化为机器可守的纪律；原行为=完成流程止于 check-complete.sh，无任何归档动作，plans/ 根持续堆积已完成目录 -->
### Rule 81 计划完成后归档纪律（task-v170，目标：把「计划完成后必须归档」从自觉约定制度化为 fail-closed 可机器守卫的纪律——完成即归档、在途保护、存量有序清退、引用面不失真；判定面=archive-plan.sh 守卫（脚本内机器判）+ selftest-archive-plan.sh 静态守护 + check-complete.sh [ARCHIVE-GATE] warn + 合规清单 C57，零新 config 键；衔接 Rule 18（批量四步与批门）/Rule 27（git 管理强制，归档=git mv 可 revert 数据面变更）/plan-created.cjs archive 跳过先例，既有条款原文零改动）

81.1 **触发点（completion trigger，P0）**：任务终验 `check-complete.sh` exit 0 后、会话退出前，必须对当前任务目录执行归档（`scripts/archive-plan.sh <task-id>`）——完成流程末段闭环从「check-complete 通过即结束」修正为「check-complete 通过 → 归档 → 会话退出」。跳过=违规；会话因故障中断未归档的，由 [ARCHIVE-GATE] warn 在下一次终验时提醒补档（存量收敛通道）。

81.2 **命令形态（command form）**：`bash scripts/archive-plan.sh <task-id>`——单任务将 `plans/<task-id>/` 经 `git mv` 移入 `plans/archive/<task-id>/`（git 跟踪目录用 git mv 保可 revert，未跟踪目录 mv 兜底，脚本内 `git ls-files --error-unmatch` 判定，004-code-assistant-s2 实证形态）；目录内部文件不动；已在 `plans/archive/` 目标位 → `ALREADY_ARCHIVED` exit 0，重复执行无副作用（幂等）；支持 `--batch [--dry-run]` 与 `--root DIR` 覆盖 plans 根。

81.3 **安全守卫（fail-closed，误归档在途=数据面事故）**：三类拒绝（exit 1 且源目录零变更）：① active 指针命中——`plans/.active_plan`（全局）或 `plans/.active_plan_side/*.active_plan`（side）任一内容等于该 task-id；② 活会话标记——`plans/<task-id>/.session-owner` 在场且 mtime<24h（与 side 指针 24h TTL 惯例一致；陈旧 owner 视为历史残留不拦，否则 53 个历史完成任务永久无法归档，findings §6 实证）；③ Status 未全 complete——`task_plan.md` 中全部 `- **Status:**` 行非全 complete（计数相等且总数>0；**含 0 行=异常**，fail-closed 拒绝，禁把无 Status 行目录当完成）。唯一放行特例：已在 archive（81.2 幂等路径）。

81.4 **联动（index/pointer coherence）**：归档后必须重跑 `sync-todos.sh --index` 重生 INDEX——archive 任务退出 INDEX 与 forward_sync 活跃解析面（forward_sync 扫面已加 archive 排除，set-active-plan.sh/resolve-plan-dir.sh 扫描面同适配），目录形态收敛为「根=在途、archive/=历史」；INDEX 只列在根任务，archive/ 目录+git 历史为完整索引（R2/R3 口径）。

81.5 **存量治理（Rule 18 批门四步）**：批量清退存量已完成目录按 `dry-run → 试点（单目录实跑+幂等复核）→ 双采样（批前抽 2 预检，>0 即整批熔断）→ 批量实做（显式 `--root`，禁止依赖缺省推导）` 顺序执行；失败率>5% → STOP 并回滚（git revert 数据面）。

81.6 **机制（零新 config 键）**：`scripts/selftest-archive-plan.sh` 静态守护（81.1-81.5 子条文本锚 + archive-plan.sh 守卫断言 + SKILL.md 终验交付段归档步骤锚 + 计数级联锚 + registry 自登记，S8 产物）；`check-complete.sh` [ARCHIVE-GATE] 段 warn 输出「complete 未归档」计数提醒（恒 exit 0，不阻断既有终验语义）；SKILL.md 合规面实况：v171 瘦身后 SKILL.md 合规清单只剩 G1-G10、C 行已物理不存在——Rule 81 自查由 **G10**（计划完成后归档自查，SKILL.md:125，原 C57 并集承载）承载，selftest-archive-plan.sh AP-01..16 / check-complete.sh [ARCHIVE-GATE] 为行为断言（2026-10-15 task-v176 D11/D8 实况更正：原写「合规清单 C56 行（S9 产物）」——S9 产物行早已随 v171 清单表→G1-G10 表迁移移除，C56 且已被 SKILL.md:124 划为 Rule 80 域原编号；三组件断言对象不变：selftest-archive-plan.sh 仍只断言新增锚，不触碰既有脚本断言，防锚级联（与 63.6/58.7/75.7 同范式））

### Rule 82 技能专业化分层纪律（P0 — task-v171，目标：核心技能唯一性制度化——核心只管四文件罗盘域（计划制作+记录文档管理），非核心域规则/脚本/目录分层归属卫星，删除与落盘原子配对，分层架构防回潮；判定面=LLM 行为+selftest 静态守护、零新 config 键；衔接 Rule 36.5（保守化）/20.6（编号预留），既有条款原文零改动）

**建制（为什么有这条）**：task-planner 曾把 77 条既有规则（1-76+80）与全流程脚本堆在单一核心，SKILL.md 556 行什么都讲——产出边界混乱（用户定性「什么都负责导致产出边界混乱」，R1-R5 见 plans/task-v171-skill-specialization/task_plan.md）。task-v171 起按域分层：核心=四文件罗盘（`task_plan.md`/`findings.md`/`progress.md`/`knowledge-brief.md`，Rule 19/20/62）+用户会话逐字记录专档（Rule 80）；子代理派发与拆分调度→task-dispatch；通用执行纪律与工作产物→task-discipline；媒体制作→media-planner；其余规则归 7 个既有卫星（plan-research-router/plan-template-kit/plan-collab-router/plan-cost-guard/plan-resume/progress-tracker/task-drift-guard）。归属判定=「主题⟷四文件/计划生命周期门→核心；否则按域归卫星」。

**边界（管什么/不管什么）**：核心 `references/critical-rules.md` 只保留核心域规则全文（30 条：1,2,3,5,19,20,26,51,62,66,80,81,82,83,109,111,112,113,115,116,117,118,119,120,121,122,123,124,125,126）（历史沿革：2026-10-15 task-v176 D10 更正原列 12 条；2026-11-26 task-shared-todo-20261126 增 Rule 117；2026-11-27 task-boundary-advance-20261127 增 Rule 118/119；2026-11-29 task-skill-step-baseline-20261129 增 Rule 120；2026-11-30 增 Rule 121；2026-12-01 task-canon-lock-option-legality-20261201 增 Rule 122；2026-12-01~12-03 增 Rule 123/124/125/126（124=lean-refine 收尾精简，126=task-analysis-delegation-20261203 思考型工作委派）；当前口径以 SKILL.md frontmatter 与「Critical Rules 指针」段的「核心在位 30 条 / Rules 1-126」为准；2026-12-04 alignment-fix-20261204 对齐计数与沿革（26→30 条 / 1-122→1-126））；非核心域规则的唯一权威全文在其归属卫星的 `references/critical-rules-<域>.md`——核心文件只留末尾「卫星路由索引」（路径+规则编号集+调用条件），**禁止在核心文件留存非核心域规则正文或镜像副本**（双份正文=漂移源，改一份漏一份=规则分叉）；卫星之间不互相收编（域间争议按「先例归属→用户裁决」收敛，禁静默改嫁）；新规则先过 Rule 20.6 rule-reserve.sh 查重，再入其归属域文件，禁直接写入核心。

**回归防线（怎么防回潮）**：① **删除与落盘原子配对**——从核心删除某规则前，其全文（含溯源注释）必须已在归属卫星逐字在位（配对前逐字核验脚本比对，零差异才可删），拆开执行=规则悬空/丢失（task-v171 实例：66 条迁移中 4 条溯源注释漂移即被配对前核验拦截并补挂）；② **空壳与预留号纪律**——Rule 77/78/79 为 task-v168 预留未落地号；Rule 80 曾被 design-architecture §5 D-01 按空壳登记删除，本次 S31 实测其正文已由 task-v169 实落（commit 3eff362d，80.1-80.6 完整且 selftest-session-log.sh SL-04 锚定核心文件）而保留于核心——预留号落地/废弃按 Rule 20.6 台账 land/release，删除任何规则前必须实测当前正文而非凭历史登记；③ **机器守护三重钉**——SKILL.md 行数钉（≤250+边距，selftest-batch-pilot.sh BP-08）+ 核心 critical-rules `^### Rule` 规则计数（2026-11-28 归一：原 `^### ` 改为 `^### Rule`，与核心规则标题形态统一；命中自测锚已同改）+ 迁移后 selftest 断言指向归属 home（原核心锚改指卫星路径）——任一钉子回归即挡；④ **SKILL.md 瘦身口径**——核心 SKILL.md 只写四文件罗盘定位段+计划制作循环+卫星路由表+核心规则指针；非核心域细节段随迁删除（与四文件罗盘/计划制作主循环直接相关的保留，拿不准的段保留并登记）。

### Rule 83 通道不可用快速失败（P0 — task-v172 CA-6，目标：/workflow 等通道请求在环境工具面缺失时快速失败并给替代选项，禁 ≥2 次同法重试；判定面=LLM 行为+selftest 静态守护、零新 config 键；衔接 Rule 22.3（问题解决灵活性）/38.7（执行通道分级），既有条款原文零改动）

**建制（为什么有这条）**：videop1 D6 判例——CreateWorkflow 无 Skill 工具 3 次重试全拦，每次重试浪费完整派发开销（子代理 spawn+上下文加载+返回），且用户体感「卡住不动」。根因=通道请求无前置工具面探测，失败后才被动发现不可用，且无快速失败纪律。

**快速失败协议（P0）**：
- **83.1 前置探测**：`/workflow` 请求发起前，先探测当前环境 Skill 工具面（`Skill(skill="dynamic-workflows")` 是否可用）——可用则正常发起；不可用即进入 83.2 快速失败路径，禁直接重试。
- **83.2 快速失败三选项**：通道不可用时，登记环境缺口（findings.md 或 progress.md）+ 给三选项：① 换环境（用户切换到有 Skill 工具的环境）② Agent 替代授权（用户授权用 Agent 子代理替代 /workflow）③ 主进程直执行授权（用户授权主进程直接执行，不经 /workflow）。
- **83.3 禁 ≥2 次同法重试**：同一通道请求失败后，禁 ≥2 次同法重试（Rule 22.3 同法失败 ≥2 次强制换道）；第 1 次失败后即进入 83.2 快速失败路径。
- **83.4 机制（零新 config 键）**：`scripts/selftest-channel-fast-fail.sh` 静态守护（83.1-83.3 子条文本锚 + SKILL.md 投诉响应协议段锚 + 零新键负断言）；合规自查载体=SKILL.md G10 域（原 C57 编号已被 Rule 81 归档自查占用——v171 瘦身后合规清单只剩 G1-G10、C 行物理不存在，G10/G9 承载 Rule 81/83 自查，本脚本 CF-01..06 为行为断言）（2026-10-15 task-v176 D8/D11 更正：原写「合规清单 C57 行」——C57 与 SKILL.md:125 口径（C57=Rule 81 域原编号）冲突，且 v171 后 C 行不存在、selftest-channel-fast-fail.sh 无此断言，改实况表述）；SKILL.md 投诉响应协议段「通道不可用快速失败（Rule 83）」条目锚。

