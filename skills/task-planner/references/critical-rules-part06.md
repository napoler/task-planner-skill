# Critical Rules 分卷 06（Rule 索引见 references/critical-rules.md）

> 触发：需要查阅本卷覆盖的规则原文时；关键词：critical-rules 规则全文


#### Rule 121 编码行为六原则（Karpathy 六原则升格，P0，2026-11-30 用户裁决；治理目标：根治「拍脑袋动手/过度设计/顺手改无关处/无成功标准就推进/交付不交代风险」五类编码期失误）

**建制（为什么有这条）**：用户原话「卡帕西的这个思索方案就是规范，希望融入到当前项目的核心理念当中，设置为强制规则（P0）」。上游权威=用户宪法 §十三 编码行为准则（六原则）；本条把其六原则在**本仓**升格为 P0 强制，并补齐与既有条款的消费边界。

- **121.1 编码前先思考（P0）**：动手前先想「有没有相关文档/接口说明可查、有没有更简单稳妥的方案」；不擅自假设；存在多种理解时列选项交用户裁决（86.4 三件套）；上下文不足先指出缺口请求澄清，禁把模糊目标当已定义目标硬扛。
- **121.2 简洁优先（P0）**：用能解决问题的最少代码；不实现需求外功能；不为一次性代码抽象框架；不添加未被要求的扩展点/可配置性；真实可能发生的错误仍须曝光（禁 `except: pass`）；200 行可缩成 50 行就重写。
- **121.3 精准改动（P0）**：每一行 diff 都可追溯到用户请求；不顺手「改进」相邻代码/注释/格式；匹配项目既有风格；孤儿代码双规则=自己改动导致未使用的删、改动前已存在的只报告；禁删除自己没有充分理解的代码。
- **121.4 目标驱动执行（P0，本仓 uplift）**：先定可验证成功标准（VC/判定式/验收命令）再推进；**无成功标准不得开工**（与 attest VC 可执行性门、Rule 113 输出示例契约联动）。
- **121.5 完成输出（P0）**：交付必答三问——做了什么 / 如何验证（命令+输出）/ 未完成项与风险；禁「应该没问题」。
- **121.6 与既有条款关系**：宪法 §十三=上游权威（本仓不复制其全文，只做升格与消费接线）；与 35（结论纪律）/41（自主消解）/63（检索优先）/71（无源不写）/87（精准极简）/120（交付前 5 步）互补不重叠；**冲突优先**：本六原则作为整体优先于其它规则（TOP0）；唯一例外=用户当前显式指令（P0-1）与安全红线（§五）。其中 121.1（先思考）、121.4（先定成功标准）在冲突时优先于 121.2（简洁）与 121.3（精准）。既有无改动。
- **121.7 机制**：静态守护 `../../task-planner/scripts/selftest-rule-121-karpathy.sh`（121.1-121.6 六子条文本锚 + SKILL 登记行 + 纪元 1-121 + 零新 config 键负断言）+ registry 登记；行为面消费=计划期 VC 先行（attest）+ 交付三问（Rule 51/84）；零新 config 键。

#### Rule 122 既定项不可篡改链（P0，2026-12-01 task-canon-lock-option-legality-20261201；治理目标：既定项在建议/计划/执行/派发/汇总/交付任一环节被增删改拆省或降级，均可被检测并按 PLAN TAMPERED 级处置——判例锚=sess_7e45e660 D1「大本营+分队营地」被重包成「共用主营 vs 各队独立营」假二选一）

**建制（为什么有这条）**：用户原话「核心是避免投毒 既然建议可能投毒 那么执行全程都可能出现投毒……随时都可能将已经定下的方案给恶意篡改」。判例：代理把已裁决的营地模型拆成 A/B 两案要求用户重选，两个选项都丢掉既定要素；根因不是单次疏忽，而是**既定项没有身份、没有对账面、没有唯一变更通道**——建议层只是最先暴露的环节。

122.1 **既定项识别与台账（三源，P0）**：生成任何选项/方案/推荐/「待你裁决」呈报前，必须先建立既定项清单并登记到 plan-state `invariants`（state=`locked`）：① **用户原话裁决**——本计划 `user-session-log.md` 全量 + 项目内其他计划专档同主题条目（Rule 80.4 权威序）；② **声明源硬设置**——Rule 115.3 `spec_baseline` must 项、bible/canon、硬约束台账；③ **已锁 Decisions**——`decisions[]`/decision.md 中未被用户显式推翻的条目。三源任一命中即既定项（**第四源=否定面**，2026-12-07 补：Rule 32 notepad「🚫 被否决方案」/ authority `auth-forbidden.jsonl` active / 同项目 `plans/*/user-session-log.md` 否决原话；与肯定项同级入册，缺否定面=召回未完成（机器面由 check-decision-recall.sh 阻断），禁生成选项）。登记后必须 `planctl locked-seal` 封存哈希；**计划门**=`attest-plan.sh` 对「有 locked 台账但无封存/哈希不匹配」拒锁；**执行门**=`phase-done` 对未封存台账拒锁（防「先登记、全程改、最后才 seal」洗白）。**已封存后新增/变更既定项只能经 122.7 `locked-override` 重封存**；`locked-seal` 不得用于「篡改后重封存洗白」，清空/删除既定项（封存记录/日志仍在）一律判篡改。**item 必须逐字出自锚点来源正文（uslog 的 `>` 引用块 / file 全文 / decision 文本），登记与 check 双端校验**；理解镜像、文件尾追加裸文本、根外文件不得作为来源。

122.2 **建议门·选项合法性五禁（P0）**：选项/方案/推荐不得——① **冲突**：与既定项相反或不相容；② **省略**：未包含既定项要素（既定 X+Y，选项只剩 X 或只剩 Y）；③ **拆解**：把既定项拆成互斥候选要用户二选一；④ **重启**：把已裁决项重新表述为「待定/待你选」。每个选项须标注「与既定项兼容」及依据；命中任一=**非法选项**，禁止呈送。无既定项覆盖且确有歧义才可生成选项；低区分度选项按 44.2/53.3 直接裁决，不得包装成询问。⑤ **否锚复发（2026-12-07 补）**：候选命中 Rule 32 已否决方案 / authority forbidden / 跨计划否定原话（含把「明确指认」降级为「无信息量串匹配 + grep 计数」的意图转译）即非法，除 Rule 32.4 解禁锚外禁止呈送；机器门=check-decision-recall.sh（DECISION-RECALL，接线 check-complete + gate-schedule.tsv）。

122.3 **执行门·逐阶段对账（P0）**：台账非空时，每个 Phase 完成前必须 `planctl locked-stamp --phase <P>`，再 `phase-done`；stamp 记录当前工作树（`isolation.path`/git 根）的指纹=状态+`git diff HEAD`+**未跟踪文件内容逐文件 sha256**（计划簿记目录自身排除，避免 stamp 自写回失效），并记录 root。`phase-done` 用 stamp 记录的 root 复算，缺失/不一致/未封存=rc 3 拒锁——**stamp 之后任何文件（含新建未跟踪文件）改动都不能混过阶段收口**。`phases[].status=complete` 只能经 `phase-done`，`set/update` 直改一律拒绝（防换写路径绕过）。工作树不可解析时 fail-closed。

122.4 **派发门·子代理同等约束（P0）**：派发 prompt 必须携带既定项清单（id+item+anchor）与「禁改既定项」契约（对齐 22.4f/115.8）；子代理产出由主进程按 122.6 复核，禁以子代理自报为证据（Rule 25.4/103.6 同族）。

122.5 **交付门·终验对账（P0）**：`check-complete.sh` 终验必跑 `locked-check --final`：封存哈希一致 + 每条 `locked` 锚点仍存（overridden 项只留哈希审计，不校验锚点存活）+ 已完成 Phase 均有 stamp + 最新 stamp 后不得仍有未提交改动 + 无未授权改写；任一不符=FAIL（PLAN TAMPERED 级：停止、报告、等用户）。

122.6 **冲突消解（真源矛盾时，P0）**：多真源口径不一致→输出冲突消解表（冲突原文 `file:line`/专档条目 #N + 用户裁决锚 + 拟采信口径与理由），**不得并列重启设定**。采信序=用户原话 > 已锁 Decisions > canon（同层取最新确认）。改设只能由用户显式原话触发（122.7）。

122.7 **唯一变更通道（override，P0）**：既定项只能由用户逐字原话变更：`planctl locked-override --id <LK> --user-ref uslog:#N --user-quote "<原话>" [--new-item ...]`；脚本校验 ① #N 条目存在；② **quote 必须逐字出现在该条目正文**（空白归一后子串，禁拿别的条目+伪造 quote 过门）；③ quote 含改设语义词（改设定/换方案/这条不要了/作废/改成/取消该设定）；任一不满足即拒绝。**同义改写、拆分、合并、降级为可选、挪进注释/附录、把 must 降 na 均按篡改处理**；代理不得以「统一表述/优化/更准确」为由改写。

122.8 **机制（文本优先；零新 config 键）**：消费点=`templates/user-session-log.md` 新增「⑦ 选项生成前」「⑧ 阶段/交付对账」；机器面=`planctl locked-*` 子命令 + `check-locked-decisions.sh` + `phase-done`/`attest-plan`/`check-complete` 接线 + **append-only 封存日志 `locked-ledger.log`** + `selftest-locked-decisions.sh`（断言数以脚本实际为准；覆盖首封存门/未跟踪文件漂移/set 直改绕过/overridden 锚点/free: 无来源/日志哈希链/镜像与尾追加不作为用户正文/phase-done 复验/legacy 前缀续链/旧裁决回放等判别，禁只做存在性 grep）。**诚实边界**：单点改写必失配；台账、封存行、日志链全量协同重写仍可通过，属诚实边界内残留，靠 git 历史与 attest 复核兜底——机制目标是**默认拒绝 + 改写留痕 + 须用户逐字原话授权**，不是绝对防入侵。通用面三问：换项目/换域成立（三源+anchor 四型为通用约定）；与 44/53.3/80.8/106.7/115 及 attest 哈希锁（20/51.7）互认；部署位形态实测（断言只锚源文件文本，合并后两位实测）。

#### Rule 123 工作树隔离强制门（P0, 2026-12-01 task-worktree-gate-hardening-20261201；治理目标：根治「判定按自报体积、shell 换通道绕过、仓外部署位零门禁」三缺陷）

**建制（为什么有这条）**：判例 `sess_c451b1bb-479c-4e3a-b745-31a90daf72a9`（/mnt/data/dev/StoryLab）：Write/Edit 被 hook 拦下后改用 shell 落盘，在 `main` 主工作树直改 `AGENTS.md` 与 `.zcode/skills/**`（8 改 2 新），全程未建 worktree；原判定只看文件数/行数/delivery 且三者自报，门又埋在 `check-scope.sh` 早退链末端，有计划的新会话天然绕过。

- **123.1 路径类别优先**：`PROTECTED`（任一路径含 `skills/` 段；`AGENTS.md`/`CLAUDE.md`；`$HOME` 下 `.zcode|.agents|.claude|.cursor|.config/opencode` 的 `skills/|agents/|commands/`；`settings*.json`、`cli/config.json`、`.mcp.json`）与 `IMPL`（`.sh/.py/.ts/.cjs/.js/.json/.yaml/.yml/.toml/.ini/.conf`）**无条件 REQUIRED**，与行数、文件数、后缀无关；`LEDGER`（`plans/` 段、`.planning/` 段〔计划工作记忆载体，2026-12-07 task-slow-exec-fix-20261207 增：sess_89046d41 判例 ≥3 行 .md 被误判 DOCDELIVERY 每写必拦〕、`tmp/`、`output/`、`.cache/`、gitignore）与 ≤2 行非交付 `DOC` 为 EXEMPT；`UNKNOWN` → REQUIRED（fail-closed）。
- **123.2 输入不得自报**：判定取自真实目标路径；调用方传入的 `--lines/--delivery/--files` 只作加重信号，永不作为豁免依据；分类不明一律按需隔离。
- **123.3 通道全覆盖**：`Write/Edit/ApplyPatch` 与 `Bash` 写操作（重定向、`tee`、`sed -i`、`cp/mv/install` 目的位、`dd of=`、`truncate`、`ln`、`git apply`、`patch`）同等受 `check-worktree-gate.sh` 门控；**换工具不改变判定**。
- **123.4 豁免唯一通道**：① 目标路径位于其所属仓的 linked worktree 内；② 用户终端执行 `allow-direct.sh on --confirm-user-requested` 生成的 30 分钟令牌（`<plan>/.allow-direct`，ledger 留痕）。agent 不得自助生成令牌；项目自有写入通道（`install.sh`/`smart-merge-back.sh`/`planctl.py`/`todoctl.py` 等）由门白名单放行。
- **123.5 绕过即投毒事件**：以 shell/cp/sed 等通道规避本门完成的写入，按投毒事件处置——`progress.md` 登记 `[worktree-violation]`，`check-complete.sh` 的 WORKTREE-CLOSE 门阻断 `COMPLETE`，直至补建 worktree 并合并，或 `isolation.merge_back=EXEMPT:<理由>` / ledger 留 `allow_direct` 记录。
- **123.6 门链脚本不可豁免**：`check-worktree-required.sh`、`check-worktree-gate.sh`、`zcode-pretooluse.sh`、`check-scope.sh`、`check-complete.sh` 自身的修改同样 REQUIRED，禁止列入 `check-scope.sh` 的 basename 豁免表。
- **123.7 机制与判别性验证**：判定器 `scripts/check-worktree-required.sh --paths`；执行门 `scripts/check-worktree-gate.sh`（独立 PreToolUse 执行点，不进 check-scope 早退链）；终验 `check-complete.sh` WORKTREE-CLOSE 扩展；selftest `selftest-worktree-required.sh`（含 PROTECTED/UNKNOWN/mutation）+ `selftest-worktree-gate.sh`（Write/Edit、`sed -i`、heredoc、白名单、令牌、worktree 六通道判别）。零新 config 键；部署位生效须部署 + `lib/verify.sh` 对账（Rule 120.7）。判定器含 mtime/size 键判定缓存（2026-12-07 task-slow-exec-fix-20261207：可选性能层、fail-open、TTL 300s，键含脚本自身 mtime 升级即失效；实测命中省 ~18ms/次；语义零变化由 selftest-worktree-required 全量断言+W-M1 mutation 判别兜底）。
- **123.8 响应形态=主动补全（2026-12-04 task-wtg-autoprovision-20261204；2026-12-07 task-slow-exec-fix-20261207 修订 task-id 解析）**：命中 REQUIRED 时门主动 `git worktree add <主仓根>/tmp/worktrees/<task-id> -b wt/<task-id> HEAD`（task-id=活跃计划目录名，**2026-12-07 修订：删除「无计划回退 `auto-wt-<时间戳>`」与 `_resolve_plan_dir` 的 `ls -t` mtime 回退——mtime 最新≠当前 session 任务，sess_89046d41 判例曾把自动建树建到不相干旧任务名下；PLAN_DIR 缺失时拒绝建树，走提示词降级并指引先 init 计划或显式 `--plan-dir`，拦截语义（rc=2）不变**；已注册同名树直接复用；冲突加 `-2` 后缀重试一次；全程零删除/零清理动作，失败 fail-open 降级），文案=「已自动补全+切树指引」，ledger 记 `auto_provisioned`；非 git 目标或建树失败 → 提示词降级（解析好真实路径的完整命令，allow-direct 兜底保留），ledger 记 `provision_failed`。判定面 123.1-123.4 语义零改动；判别面=selftest-worktree-gate N-01..N-04（建树/复用/降级/mutation 四态）。

#### Rule 124 收尾降复杂度精简（Lean Refine，P0, 2026-12-02 task-lean-refine-20261202；治理目标：根治「任务完成后产出膨胀、重复实现/死代码/双源真相/文档冗余无人收敛，交付即屎山」）

**建制（为什么有这条）**：任务大体完成时，为赶进度常留下重复实现、单调用包装、零引用死代码与漂移文档副本；单靠「审查」只能发现不能清理，靠「重构」又容易扩大为行为变更。本规则把「精简」限定为**功能等价的收尾动作**，并用三项证据防止借精简删功能。

- **124.1 触发与执行时点**：任务大体完成、`check-complete.sh` 终验前、提交/合并前执行。命中任一触发：本轮改动/新增 ≥5 个受管文件；同一任务迭代 ≥3 轮且产出持续膨胀；审查/自检发现重复实现、死代码、双源真相、文档重复；用户显式要求精简。纯文档改动、单行修复或本轮无新增冗余迹象 → 可 `SKIP:<理由>` 并在计划账本登记，禁口头跳过。
- **124.2 功能等价硬约束（STOP 面）**：禁止以精简为名删除或改变功能面——公开接口/命令/参数/配置键、规则条款语义、模板契约、测试断言强度、错误曝光路径与保守失败兜底、用户可见文案与输出格式。命中即登记 `DEFER` 交用户裁决；未获裁决擅自处置按 Rule 122（既定项篡改）同级处置。
- **124.3 基线先行**：改动前必须采集测试/门结果、接口面快照、引用面清单、规模指标（同口径前后可比）；基线缺失禁止开始精简。
- **124.4 三项等价证据（缺一=UNVERIFIED）**：E1 行为输出（固定输入前后 diff 为空或仅白名单）；E2 接口面（导出/CLI/参数/配置键/规则锚 diff 为空，允许纯新增）；E3 引用完整性（悬空引用=0、语法/构建通过）。无自动测试时用固定输入对照替代 E1，并在报告标 `UNVERIFIED` + 残余风险；`UNVERIFIED` 不得作为 COMPLETE 依据。
- **124.5 产出物与登记**：报告落 `<plan-dir>/lean-refine-report.md`，必备章节=摘要（前/后指标）/候选清单（D 类别·处置·证据·理由）/等价证据 E1-E3/保留项/回滚方式/DEFER 清单；计划账本 decisions/actions 登记。报告缺章节=该步骤未完成。
- **124.6 禁用形态**：借精简改名/搬文件制造大 diff；删测试断言；吞异常/改默认值制造「更简洁」；合并语义不同的相似分支；以「统一表述/优化」改写规则条款（Rule 122.7）。单批默认 ≤20 文件 / ≤400 行，超限拆批并逐批验证。
- **124.7 与既有门的关系**：本规则不替代 `code-quality-review`（只审查）与 verification-gate（VC 判定）；审查发现→精简执行→复审移交。与 Rule 111 防倒退互认：规模下降不得以功能删减换取，删除项须登记消费方影响且净效果≥0。
- **124.8 机制与通用性**：执行载体=`skills/lean-refine/`（分类学 D1-D8 + 协议 + 报告模板 + 可审查实物 `examples/lean-refine-demo/`）；消费点=task-planner SKILL.md「交付前必要步骤」+ `planctl.py` 收尾清理表「精简」行 + 模板同表；静态守护=`selftest-lean-refine.sh`。零新 config 键；机制不绑定语言/项目，候选来源与阈值可由项目侧声明覆盖。

#### Rule 125 回合收尾纪律（P0, 2026-12-03 task-stop-causes-20261203；治理目标：根治「回合以“接下来/下一步”文字收尾——宣布下一步被当成回合交付物」）

**建制**：回合边界=一条不带工具调用的助手消息（平台机制）；Next Step 以散文渲染 + 每步“留痕→汇报”要求不断制造合法收尾点（判例 sess_9c5898ff：回合最后一条为「接下来我在 worktree 里直接实现……」，无工具调用，用户追问“为什么没有完成任务就停止了呢？”）。

- **125.1 收尾三合法**：回合最后一条消息只能是 ①工具调用 ②终态（COMPLETE/PARTIAL/BLOCKED）③真 G1-G4 提问（[ask-user]）；禁止以“接下来/下一步/我将……”文字收尾。
- **125.2 执行载体**：task_plan.md 顶部 `▶ 现在做（未执行不得结束回合）` 行（render 自动生成）是收尾前必执行项；未达终态而收尾=违规。
- **125.3 计划模式例外**：计划模式下需写入而未获批时，唯一合法收尾=调用 ExitPlanMode（附计划摘要）；禁止文字宣布“接下来我会实现”。
- **125.4 机器锚**：薄壳 SKILL.md DELIVERY_BLOCK 第 5 条 + `selftest-next-step.sh` 断言部署位薄壳含字面锚「回合收尾纪律」。

#### Rule 126 思考型工作委派与子代理技能调用（P0, 2026-12-03 task-analysis-delegation-20261203）

**建制（为什么有这条）**：用户裁决「把分析/调研/提案派入子代理，并用 brainstorming 做结构化分析」，批准方案 B=Rule 126 + A1 内置步骤 + 可部署伴生体。实测证据：子代理内 `Skill("brainstorming")` 返回 `Skill name is ambiguous for subagent`（名称解析失败）；父进程在任务书给 SKILL.md **绝对路径** + 子代理**首动作 Read** 该路径可行（Rule 59.2 伴飞先例）；`~/.zcode/skills/brainstorming/SKILL.md:11/14/29` 要求逐问用户、逐段等批准、写完 spec 再复核，交互式流程在隔离子代理内会挂起。本条把五类思考型工作默认派发、Read-escort 默认注入、headless 契约与反作弊判据制度化：避免主进程亲自展开分析链挤占上下文（宪法 §一），也避免「假委派」冒领 PASS。

- **126.1 类别默认派发（P0）**：根因/方案/调研/提案/审查五类思考型工作默认派子代理；主进程只收 ≤10 行摘要 + ≥1 证据锚（`file:line`／命令→关键输出／探针原文），禁主进程亲自展开分析链。What=五类默认派发 + 回执上限；Why=主上下文稀缺（宪法 §一），长链分析挤占规划与门控带宽。判据命令：`grep -nF '126.1' skills/task-planner/references/critical-rules-part05.md` 命中；抽查回执摘要 ≤10 行且含 ≥1 锚。
- **126.2 Read-escort 为默认（P0）**：派发任务书必须给技能 SKILL.md **绝对路径**并规定子代理**首动作 Read** 该路径（沿用 Rule 59.2 伴飞注入、21.6.5 映射表）；`Skill()` 调用仅在本会话**实测确认可用**时允许，禁把单点成功泛化为通用特例。What=路径+首动作 Read 的伴飞注入；Why=子代理 Skill 名称解析实测失败（`Skill name is ambiguous for subagent`），Read 是唯一全 agent 可泛化通道。判据命令：`grep -nF 'skill_read_path' skills/task-planner/references/analysis-delegation.md` 命中；任务书 §2 含绝对路径与「首动作 Read」字面。
- **126.3 brainstorming headless 契约（P0）**：方法论生效（探索上下文 → 2-3 方案+权衡 → 推荐+反例 → 可证伪验证），跳过该技能「逐问用户/逐段等批准/写 spec 后等复核/自动转 writing-plans」四个交互动作；回执 ≤10 行含方案/权衡/推荐/反例，**审批上移父进程**，未由父进程转呈用户获批前禁落实现。What=headless 结构化分析 + 审批上移；Why=交互式技能在隔离子代理内无法等待用户输入，实现动作须由父进程按 Rule 25/59 门控。判据命令：`grep -nF 'headless' skills/task-planner/references/analysis-delegation.md` 命中，回执四要素齐且无 `writing-plans` 调用。
- **126.4 A1 登记（P0）**：分析委派完成须写 `[analysis-delegation:PASS]` 或 `[analysis-delegation:N/A]`（附理由）到 findings/tags，并落 `analysis-delegation.json`（JSON 数组，每条字段以计划 `output_examples` 的 EX-A 为单一事实源：`class`/`executor`/`skill`/`skill_read_path`/`first_action`/`mode`/`result_ref`/`status`；`skill_read_path` = 任务书给出的 SKILL.md 绝对路径，`first_action` = `Read(skill_read_path)`）；存量计划无该锚 fail-open 放行，不追溯判违规。What=EX-A 字段 JSON 登记 + 双态标签 + 存量兼容；Why=「派没派、读了哪个技能、产出在哪」须可机器对账，禁靠口述；**与计划 output_examples EX-A 单一事实源对齐（2026-12-03 task-analysis-delegation-20261203）**，消除第二套字段口径。判据命令：`grep -nF '[analysis-delegation:' findings.md` + `python3 -m json.tool analysis-delegation.json >/dev/null` + `python3 -c 'import json;d=json.load(open("analysis-delegation.json"));assert all(all(x.get(k) for k in ("skill_read_path","first_action","result_ref")) for x in d)'`（三字段非空）。
- **126.5 通用性与互认（P0）**：类别→技能注册表放 `references/analysis-delegation.md`（开放表，机制零写死类别/技能名，项目侧只声明清单）；与 Rule 59.2 伴飞注入、59.3 执行前技能扫描、21.6.5 伴飞映射表互认——复用既有派发/伴飞消费链，零新机器门、零新 config 键。What=注册表外置 + 既有链复用；Why=禁把 brainstorming 写死为唯一技能，禁形成第二套口径。判据命令：`test -f skills/task-planner/references/analysis-delegation.md && grep -nE '59\.2|59\.3|21\.6\.5' skills/task-planner/references/analysis-delegation.md` + 通用面三问自检表在位。
- **126.6 反作弊（P0）**：无回执路径（`<plan-dir>/subagent-state/<seq>-<agent>.md` 或等价回执锚缺失）、无「首动作 Read」证据（任务书与回执均无 `skill_read_path` 与 Read 输出引用）→ 记 `[analysis-delegation:FAIL]`，等同未委派；禁主进程代写回执/补路径，禁以子代理自报为证据（Rule 25.4/103.6）。What=双锚缺失即 FAIL；Why=防「假委派」冒领 PASS。判据命令：`grep -nF '[analysis-delegation:FAIL]' findings.md` 命中即拒收；`test -f <回执路径>` + `grep -nF 'skill_read_path' <回执路径>` 双验。

#### Rule 127 收尾同步清理（Sync Cleanup，P0, 2026-12-04 task-posttask-cleanup-20261204；治理目标：根治「方案切换后旧口径残留仍在 Agent 可读面，任务垃圾无人盘点，口头对齐冒领完成」）

**建制（为什么有这条）**：用户 2026-12-04 指出方向已全面转向 Python+JSON，但旧方案文档残留仍被执行期选用，且此前要求的对齐未生效；同时要求每次任务结束清理非可用内容、确保产出纯粹。Rule 124 只收敛冗余、Rule 100.6 只管 trash，缺「声明旧方案关键词→机器扫描→处置登记→收尾复验」的闭环。本条把执行期当轮处置与收尾期兜底复验制度化，判废只 mv trash/、不物理删受管文件、不动 git。

- **127.1 执行期触发（P0）**：方案切换决策落盘当轮 `planctl add changes` 登记 `type=switch`（`object`=旧方案关键词、`basis`=新方案指针、`quote`=切换原话/理由、`action`=处置登记），当轮跑门①并处置；What=决策落盘与残留扫描同轮；Why=隔轮才扫会让旧口径继续被选用。
- **127.2 收尾期门链（P0）**：`check-complete.sh` 的 `cc-main-gates.sh` 在 TEMP-HYGIENE GATE 后接 SYNC-CLEANUP GATE（`check-sync-cleanup.sh --plan-dir`）；标准档 enforce，mini/L0-lite 轻量档 warn（DEC-4 豁免收窄：照跑不阻断）；`SYNC_CLEANUP_ENFORCE=off` 显式跳过，脚本缺失 fail-open 留痕。What=终验必经+档位收窄；Why=兜底防止执行期漏登记，轻量档不再整板块豁免。
- **127.3 判定面（P0）**：门①扫描 Agent 可读面=`skills/*/SKILL.md`、`skills/*/references/**`、`skills/*/templates/**`、根 `README*`/`AGENTS.md`/`CONTRIBUTING*`/`CLAUDE.md`、`docs/**`；豁免 `trash/`/`tmp/`/`plans/`/`examples/`/`.git/`/`node_modules/`。`action` 含 `resolved:`/`keep:` 即已处置——命中只列「已处置登记命中」不 FAIL；未登记命中即 FAIL 并给 `[next]`。What=面收窄+处置登记即放行；Why=避误报并保证「为何保留」可复核。
- **127.4 垃圾盘点（P0）**：门② `sweep-garbage.sh --plan-dir <目录> [--execute]` 默认 dry-run，产出 `<plan-dir>/sweep-report.json`；类目=tmp 超龄（env `SWEEP_MAX_AGE_DAYS` 默认 7）、受管临时后缀（复用 check-temp-hygiene 污染面）、会话状态残留（非活跃 sid 或超龄）、worktree 遗留（仅提示）、trash 审计（只报告）。What=五类盘点+结构化报告；Why=清单先可审查再处置，阈值由项目侧/env 声明。
- **127.5 处置边界（P0）**：受管判废 `mkdir -p trash/` + `mv`（重名 `.N`），tmp 内超龄 `--execute` 才 `rm`；不物理删受管文件、不动 git、不清空 trash、不改 `plan-state.json`。What=可逆处置；Why=判废须可回取（Rule 100.6）且不会误伤版本控制。
- **127.6 证据登记（P0）**：progress 写 `[sync-cleanup]`/`[sweep]` 行（PASS/FAIL/清单路径）；纯文档或只读任务登记 `SKIP:<理由>`，禁口头跳过。What=证据行+SKIP 显式；Why=「做了没有」须可机器对账（Rule 54/80）。
- **127.7 衔接与通用性（P0）**：复用既有 changes 七字段（零 schema 变更）、收尾清理表「同步」行、check-complete 门链与 Rule 100.6 trash；机制载体=`skills/sync-cleanup/`（SKILL.md + references/protocol.md + 双门脚本 + `examples/sync-cleanup-demo/review.md`），守护=`selftest-sync-cleanup.sh` + `selftest-sweep-garbage.sh`。换项目成立（关键词/阈值/路径皆项目侧声明）；零新 config 键。
- **127.8 增补记录**：2026-12-04 task-posttask-cleanup-20261204（DEC-1~5 用户裁决：卫星 skill 形态 / changes 显式声明 / 判废 mv trash / 豁免收窄 / 命名 sync-cleanup）；判别性验证=本仓真实旧口径残留回放（门①真实命中→登记 keep 后 PASS）+ C1–C8 审查命令。

