# Critical Rules — authority-ledger（用户一手授权/裁决 域）

> 触发：定位 Rule 80（用户会话逐字记录与只写不改）及 Rule 122（既定项不可篡改链）全文时；关键词：critical-rules-authority 授权 裁决 既定项 篡改


---
<!-- ===================================================================
  迁移批次：task-satellite-migration-20261207（2026-12-07）
  来源：task-planner/references/critical-rules-part01..08.md 核心规则条文
  说明：以下 Rule 条文逐字搬迁，未改写；每块前注释标注来源分卷。
  =================================================================== -->

<!-- migrated from task-planner/references/critical-rules-part03.md -->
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

<!-- migrated from task-planner/references/critical-rules-part06.md -->

#### Rule 122 既定项不可篡改链（P0，2026-12-01 task-canon-lock-option-legality-20261201；治理目标：既定项在建议/计划/执行/派发/汇总/交付任一环节被增删改拆省或降级，均可被检测并按 PLAN TAMPERED 级处置——判例锚=sess_7e45e660 D1「大本营+分队营地」被重包成「共用主营 vs 各队独立营」假二选一）

**建制（为什么有这条）**：用户原话「核心是避免投毒 既然建议可能投毒 那么执行全程都可能出现投毒……随时都可能将已经定下的方案给恶意篡改」。判例：代理把已裁决的营地模型拆成 A/B 两案要求用户重选，两个选项都丢掉既定要素；根因不是单次疏忽，而是**既定项没有身份、没有对账面、没有唯一变更通道**——建议层只是最先暴露的环节。

122.1 **既定项识别与台账（三源，P0）**：生成任何选项/方案/推荐/「待你裁决」呈报前，必须先建立既定项清单并登记到 plan-state `invariants`（state=`locked`）：① **用户原话裁决**——本计划 `user-session-log.md` 全量 + 项目内其他计划专档同主题条目（Rule 80.4 权威序）；② **声明源硬设置**——Rule 115.3 `spec_baseline` must 项、bible/canon、硬约束台账；③ **已锁 Decisions**——`decisions[]`/decision.md 中未被用户显式推翻的条目。三源任一命中即既定项（**第四源=否定面**，2026-12-07 补：Rule 32 notepad「🚫 被否决方案」/ authority `auth-forbidden.jsonl` active / 同项目 `plans/*/user-session-log.md` 否决原话；与肯定项同级入册，缺否定面=召回未完成（机器面由 check-decision-recall.sh 阻断），禁生成选项）。登记后必须 `python3 <skill>/scripts/planctl.py locked-seal` 封存哈希；**计划门**=`attest-plan.sh` 对「有 locked 台账但无封存/哈希不匹配」拒锁；**执行门**=`phase-done` 对未封存台账拒锁（防「先登记、全程改、最后才 seal」洗白）。**已封存后新增/变更既定项只能经 122.7 `locked-override` 重封存**；`locked-seal` 不得用于「篡改后重封存洗白」，清空/删除既定项（封存记录/日志仍在）一律判篡改。**item 必须逐字出自锚点来源正文（uslog 的 `>` 引用块 / file 全文 / decision 文本），登记与 check 双端校验**；理解镜像、文件尾追加裸文本、根外文件不得作为来源。

122.2 **建议门·选项合法性五禁（P0）**：选项/方案/推荐不得——① **冲突**：与既定项相反或不相容；② **省略**：未包含既定项要素（既定 X+Y，选项只剩 X 或只剩 Y）；③ **拆解**：把既定项拆成互斥候选要用户二选一；④ **重启**：把已裁决项重新表述为「待定/待你选」。每个选项须标注「与既定项兼容」及依据；命中任一=**非法选项**，禁止呈送。无既定项覆盖且确有歧义才可生成选项；低区分度选项按 44.2/53.3 直接裁决，不得包装成询问。⑤ **否锚复发（2026-12-07 补）**：候选命中 Rule 32 已否决方案 / authority forbidden / 跨计划否定原话（含把「明确指认」降级为「无信息量串匹配 + grep 计数」的意图转译）即非法，除 Rule 32.4 解禁锚外禁止呈送；机器门=check-decision-recall.sh（DECISION-RECALL，接线 check-complete + gate-schedule.tsv）。

122.3 **执行门·逐阶段对账（P0）**：台账非空时，每个 Phase 完成前必须 `python3 <skill>/scripts/planctl.py locked-stamp --phase <P>`，再 `phase-done`；stamp 记录当前工作树（`isolation.path`/git 根）的指纹=状态+`git diff HEAD`+**未跟踪文件内容逐文件 sha256**（计划簿记目录自身排除，避免 stamp 自写回失效），并记录 root。`phase-done` 用 stamp 记录的 root 复算，缺失/不一致/未封存=rc 3 拒锁——**stamp 之后任何文件（含新建未跟踪文件）改动都不能混过阶段收口**。`phases[].status=complete` 只能经 `phase-done`，`set/update` 直改一律拒绝（防换写路径绕过）。工作树不可解析时 fail-closed。

122.4 **派发门·子代理同等约束（P0）**：派发 prompt 必须携带既定项清单（id+item+anchor）与「禁改既定项」契约（对齐 22.4f/115.8）；子代理产出由主进程按 122.6 复核，禁以子代理自报为证据（Rule 25.4/103.6 同族）。

122.5 **交付门·终验对账（P0）**：`check-complete.sh` 终验必跑 `locked-check --final`：封存哈希一致 + 每条 `locked` 锚点仍存（overridden 项只留哈希审计，不校验锚点存活）+ 已完成 Phase 均有 stamp + 最新 stamp 后不得仍有未提交改动 + 无未授权改写；任一不符=FAIL（PLAN TAMPERED 级：停止、报告、等用户）。

122.6 **冲突消解（真源矛盾时，P0）**：多真源口径不一致→输出冲突消解表（冲突原文 `file:line`/专档条目 #N + 用户裁决锚 + 拟采信口径与理由），**不得并列重启设定**。采信序=用户原话 > 已锁 Decisions > canon（同层取最新确认）。改设只能由用户显式原话触发（122.7）。

122.7 **唯一变更通道（override，P0）**：既定项只能由用户逐字原话变更：`python3 <skill>/scripts/planctl.py locked-override --id <LK> --user-ref uslog:#N --user-quote "<原话>" [--new-item ...]`；脚本校验 ① #N 条目存在；② **quote 必须逐字出现在该条目正文**（空白归一后子串，禁拿别的条目+伪造 quote 过门）；③ quote 含改设语义词（改设定/换方案/这条不要了/作废/改成/取消该设定）；任一不满足即拒绝。**同义改写、拆分、合并、降级为可选、挪进注释/附录、把 must 降 na 均按篡改处理**；代理不得以「统一表述/优化/更准确」为由改写。

122.8 **机制（文本优先；零新 config 键）**：消费点=`templates/user-session-log.md` 新增「⑦ 选项生成前」「⑧ 阶段/交付对账」；机器面=`planctl locked-*` 子命令 + `check-locked-decisions.sh` + `phase-done`/`attest-plan`/`check-complete` 接线 + **append-only 封存日志 `locked-ledger.log`** + `selftest-locked-decisions.sh`（断言数以脚本实际为准；覆盖首封存门/未跟踪文件漂移/set 直改绕过/overridden 锚点/free: 无来源/日志哈希链/镜像与尾追加不作为用户正文/phase-done 复验/legacy 前缀续链/旧裁决回放等判别，禁只做存在性 grep）。**诚实边界**：单点改写必失配；台账、封存行、日志链全量协同重写仍可通过，属诚实边界内残留，靠 git 历史与 attest 复核兜底——机制目标是**默认拒绝 + 改写留痕 + 须用户逐字原话授权**，不是绝对防入侵。通用面三问：换项目/换域成立（三源+anchor 四型为通用约定）；与 44/53.3/80.8/106.7/115 及 attest 哈希锁（20/51.7）互认；部署位形态实测（断言只锚源文件文本，合并后两位实测）。
