# task-discipline 规则 分卷 15（索引见 references/critical-rules-discipline.md）

> 本文件由 S92 切分拆出（S92 单文件 ≤30,000B 硬门，2026-12-10 task-skillfix-p0-20261210）；条文逐字搬运，零删改；原路径保留索引/stub。
> 简介：Rule 111/112/117/118/120/121/124（进度基线防倒退、检索排除清单、共享 backlog、范围边界、交付步骤基线、Karpathy 六原则、收尾降复杂度）。
> 触发：查阅上述规则原文、判定检索排除/进度倒退/范围边界/编码行为/收尾精简时；关键词：discipline part15 Rule111 Rule112 Rule117 Rule121 Rule124

### Rule 111 进度产出基线防倒退（Progress-Output Baseline，P0，2026-11-20 task-antiregress-tplgov-20261120；治理目标：禁止拆东墙补西墙式进度倒退）
> 适用：存在项目级进度/产出基线候选的计划（模板/规则/脚本/守卫/流程/部署位等可枚举关键产出与能力面）。机制=L0-T 文本锚+复用现有 attest/check 门，零新脚本零新 config 键。Why：在无基线对照时，「改 A 坏 B」「用新实现替代旧实现时顺手移除」「为让 A 过验收而削弱 B」等拆东墙补西墙不可检；判例=本仓部署/级联面多次"修一处破一处"漂移。

111.1 **计划期登记义务（P0）**：存在项目级进度/产出基线候选时，计划期必须在 `task_plan.md`「📦 进度产出基线（Rule 111 进度产出防倒退）」区块逐条登记：`基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态`；来源=对项目关键产出/能力面盘点（如模板数与结构、规则编号面、selftest 基线、部署位状态、核心流程可用性）。确认无候选须显式填写 `none-justified`（附一句理由），禁静默遗漏（登记遗漏=未受管）。

111.2 **attest 锁**：该区块随计划纳入 Rule 20.1 SHA-256 attestation 锁定面（同 51.15 口径，零新脚本）；执行期修改/放宽/删除任一已登记基线项或禁倒退清单=等同改判据，唯一合法路径=STOP→用户显式授权→Decisions Made 登记→更新基线→重跑 attest 重锁；未走此流程的降级视同计划篡改处置。

111.3 **拆东墙补西墙机器化判定（净效果门，P0）**：执行期对既有产出的任何删除/降级/替换（含"用新实现替代旧实现""重构时顺手移除""为让 A 过验收而削弱 B"），落地前须登记**消费方影响评估**（谁在消费该产出、替代面是否等价或更优）且**净效果≥0**；净效果<0 或影响未登记=禁止落地，违规=`[PROGRESS-REGRESSION]`（P0，PLAN TAMPERED 同族），唯一合法路径=STOP→用户显式授权→Decisions Made 登记→更新基线→重跑 attest 重锁。

111.4 **交付/合并前终检**：交付/合并前必须对照 `task_plan.md`「🛡 防倒退终检（交付/合并前强制）」区块逐项判定（既有能力未削弱/模板解析兼容/净效果≥0 逐项对照/selftest 同集零增量/部署位无漂移），净效果判据以本条 111.3 为准；任一项 FAIL=BLOCK，禁带病交付/合并。

111.5 **分工互锁（显式，三门互补）**：Rule 74.7=一切修改的通用前置合规门（依据面，合规四元组+无依据放宽禁止）；Rule 51.15=已登记规范阈值冻结（参数/阈值面）；**本条（Rule 111）=项目进度产出面（能力/进度/产出清单不许净倒退）**。执行顺序=先过 74.7，再判是否叠加 51.15 与/或本条；三门互补，禁以「未登记」为由绕过 74.7，禁以「非阈值参数」为由绕过本条。

111.6 **四环绑定**：派发必带（dispatch Rule 22.4f，携带基线清单与禁倒退清单+判定式）、返工/续写/合并回归（discipline Rule 106.8 全量逐条对照）、终检（🛡 区块+Rule 84 终验面）、verification 收尾对照；缺一即视为进度产出未受管。

<!-- migrated from task-planner/references/critical-rules-part04.md -->

### Rule 112 检索排除清单纪律（Retrieval-Exclude List，P0，2026-11-23 task-retrieval-exclude-20261123；目标：检索前先读项目根排除清单并按条件排除，根治无用临时/资料文件淹没会话致执行拖慢）
> 适用：一切检索动作（Explore/Grep/Glob/ls 目录扫描/Read 目录列举/素材选型/数据回找）。机制=L0-T 文本锚（对齐 100.5/111），判定面=LLM 行为+本条款文本锚，零新脚本零新 config 键零 hook。Why：用户 2026-11-23 反馈「检索没做排除、临时文件过多、改几个提示词执行十几小时」——根因=检索把 tmp/.history/落选稿等无意义文件读进会话；既有 Rule 100.6 仅对 trash/ 硬编码排除，缺通用可维护载体。本条为 100.6③「检索排除 trash/」的通用化文档载体，100.6 原文不动（Rule 36.5 纯增量）。

112.1 **清单载体（定义）**：每个项目根维护一份 `RETRIEVAL_EXCLUDE.md`（约定文件名，便于统一检索）；表格列 = `路径/模式 | 说明 | ✅ 可排除场景 | ❌ 必须纳入场景 | 依据`；每条排除项必须同时写明两种场景 + 依据，禁只写「排除 X」不带条件（无条件的排除=潜在误删关键信息）。项目可按实况增删条目——本条定义机制与格式，不固化具体清单内容（内容归项目维护）。

112.2 **检索前读清单（P0 触发）**：任一检索动作（112 适用范围内）之前，先确认本会话已读取当前项目根的 `RETRIEVAL_EXCLUDE.md`（每会话首次检索读一次即可，后续复用该次读取结果）；清单不存在 = 无额外排除，按常规检索处理，无需新建。禁在同会话内反复重读同一清单（避免本条自身成为冗余来源，对齐 62.4b 公共上下文一次读取）。

112.3 **条件排除判定（P0）**：对清单每条逐条比对当前检索目的——命中「可排除场景」→ 将该路径加入排除参数（grep `--exclude-dir` / Glob ignore / Explore prompt 注明排除 / ls 过滤）；命中「必须纳入场景」→ 不排除、正常读取（例外优先）；两者都不命中 → **默认不排除**（保守原则：宁可多读不可漏关键）。多条目叠加取并集，但「必须纳入」的例外单条覆盖并集（例外优先于排除）。

112.4 **子代理传播**：派发 Explore/general-researcher 等检索型子代理时，prompt 须携带清单的当前排除路径列表与其排除约束（对齐 dispatch Rule 22.4f 派发携带契约），使子代理在隔离上下文中同等执行排除，不因上下文隔离而丢失排除面。

112.5 **与既有规则关系（分工互斥）**：本条是 Rule 100.6③「检索排除 trash/」的通用化文档载体（trash/ 为清单首个条目，100.6 原文不改）；Rule 105.1「枚举面排除 trash/」与本条并列（105 管可枚举小集合的枚举方式，本条管跨检索动作的排除清单）；Rule 62.4b「公共上下文一次读取+引用传递」被本条 112.2 复用（清单一次读取复用，禁反复重读）。四者互补不重叠。

112.6 **机制（L0-T 文本优先）**：判定面=LLM 行为（检索前读清单 + 条件比对 + 排除参数注入 + 子代理传播）+ 本条款文本锚；机器面=零新增（无新脚本/无新 config 键/无 hook），selftest 机器化属 opt-in（Rule 38.7 L0-T 档），仅当用户显式要求才建。「确保后期执行」的既有承载 = 本条款文本锚 + 清单文档载体，不构成建机器门的授权（宪法 §二文本优先铁律）。

<!-- migrated from task-planner/references/critical-rules-part05.md -->

### Rule 117 跨任务共用未解决问题登记（Shared Backlog Contract，P0，2026-11-26 task-shared-todo-20261126；治理目标：根治「任务半途搁置后问题只留会话、后期遗忘、无法统计已解决与未解决」）

> 适用：一切使用 task-planner 的项目（不限任务类型/内容域）。机制=项目根 `todo.json`（JSON 权威源）+ 唯一写入口 `scripts/todoctl.py` + 文本登记义务，零新 hook、零 plan-state 字段。Why：既有 `plans/INDEX.md` 是脚本派生的 MD 任务索引，`todo-sync.md`/`todo-skill` 只管单次任务内 Todo，均非跨任务 JSON 权威源；任务被搁置时问题随会话消失，用户无法整体计划性处理。示例实物与 C1–C6 审查命令见 `examples/shared-todo/review.md`（Rule 113.10 权威形态）。

117.0 **公理（P0）**：未解决问题属于项目级共有资产，不属于任何单次任务或 task-plan。凡执行、修 bug、扫描、审查中发现但**未在此刻解决**的问题，必须登记到项目根 `todo.json`；任务是否被搁置不改变登记义务。

117.1 **数据契约**：顶层 `{schema_version:1, updated_at:ISO8601Z, items:[]}`；条目必含 `id/status/priority/title/detail/source/tags/created_at/updated_at/resolved_at/resolution`。`status ∈ {open,in_progress,done,cancelled}`；终态必须有 `resolved_at`，未结必须为 `null`。已解决项**保留不删**（status=done + 处置说明），这是统计「已解决 vs 未解决」的基础。

117.2 **唯一写入口（P0）**：`python3 <skill>/scripts/todoctl.py <subcommand> [--root <project-root>]`；`init/add/list/get/resolve/reopen/set/stats/check/next/review/retire`。`todo.json` 禁手工 Edit/Write（手改会破坏原子写/备份/回读校验链，且 `check` 可判定为 FAIL）。`add` 对未结项同标题幂等，避免重复登记；`list` 默认只列未结项，`stats` 给四态计数。

117.3 **登记时机**：① 修 bug 或执行中发现的新缺陷/半成品；② 扫描/门禁/审计发现且本轮未修的问题；③ 用户明确提出的遗留事项。登记时 `source.type`/`source.ref` 记录来源锚（开放标签，如 `task`/`scan`/`review`，不枚举、不写死任务类型）；`detail` 写现象+复现+判定标准，保证后期可独立接手。

117.4 **与既有消费链的边界**：`findings.md`（单任务派生视图）记本任务结论与证据；`todo.json` 记**跨任务未结问题**——二者互不替代、互不镜像。不修改 `plans/INDEX.md`、`todo-sync.md`、`todo-skill`、`plan-state.json`、`progress-tracker`，避免形成两套口径。worktree 并行时各自副本按普通文件参与 merge-back，收口后在主仓复跑 `stats` 确认条目汇合。

117.5 **通用性（零写死）**：`source.type` 与 `tags` 均为开放标签，机制不因项目/任务类型变化而失效；CLI 的 `--root` 支持任意项目根，不硬编码本仓路径。新增场景零代码扩展（对齐 115.0/112.1 注册表化先例）。

117.6 **机器门与 selftest**：`todoctl.py check` 输出单行 `TODOCTL CHECK schema: PASS|FAIL <reason>`（rc 0/1/2）；`selftest-todoctl.sh` 以 fixture 覆盖 C1–C10、幂等 add、mutation（删 status → check FAIL）、开放标签负控制、next 排序/终态排除、review 陈旧阈值、retire dry-run 零移动与终态关联 mutation。全量回归入口 `run-selftests.sh`。

117.7 **通用面三问自查**：换项目成立（任意项目根 `todo.json` 同机制）／与既有门互认（`check` 单行判定接统一 rc 契约，不拦截既有门）／部署位实测（scripts 随 rsync 自动进部署位，Python 免 chmod，在部署位实跑 `stats`）。each executor self-check.

117.8 **主动消费触发（P0）**：用户原话「检查一下还有什么任务没有解决 / 帮我推进 / 还有什么没做完的 / 清理已完成计划 / 更新跟进状态」→ 先跑 `todoctl.py review` 与 `todoctl.py next`（问题级 backlog 优先）。`next` 只做确定性选择与报告，不自动建计划、不改状态；选中后按 task-planner 常规流程建计划/worktree 推进，完成后 `resolve` 并按需 `retire`。

117.9 **选取与跟进判据**：`next` 候选=`open|in_progress`，排序=priority 降序→created_at 升序→id 升序，输出 reason；`review --older-than-days N`（默认 7，仅 CLI 参数，零新 config 键）报四态计数、stale 未结项与 retire_candidates。跟进=对 stale 项确认推进/降级/取消；状态变更必须经 `todoctl.py`，禁手改 JSON。

117.10 **主动退场边界**：`retire` 默认 dry-run 零移动；候选仅来自终态 todo 的 `source.plan_id` 且计划目录存在；`--execute` 前必须经 `archive-plan.sh --batch --dry-run` 权威守卫过滤，只归档通过守卫的 id；active 指针 / 24h 内 `.session-owner` / Status 未全 complete 一律 SKIP，禁强移、禁删指针、禁碰 worktree；归档成功后联动 `sync-todos.sh --index`（Rule 81.4）。

117.11 **与既有消费链边界**：`todo.json`=问题级 backlog（跨任务未结问题）；`plans/`=执行计划，由 plan-resume 扫描续推。用户问「还有什么任务没解决」先扫 todo.json，问「看看计划/恢复计划」走 plan-resume；二者互不镜像、互不替代。

117.12 **通用面三问自查**：换项目成立（任意 `--root` 同机制）／与既有门互认（复用 archive-plan 守卫与 sync-index，不新增机器门、不新增 hook）／部署位实测（scripts 随 rsync 进部署位、Python 免 chmod、CLI 在部署位实跑 next/review/retire --dry-run）。each executor self-check.

<!-- migrated from task-planner/references/critical-rules-part05.md -->

#### Rule 118 范围边界契约（P0, 2026-11-27 task-boundary-advance-20261127）

> 适用：一切使用 task-planner 的标准/mini/L1 执行计划（存量无字段计划按兼容放行）。机制=plan-state.json 顶层 `scope_boundary` 对象 + planctl `scope-set/scope-extend` 唯一写入口 + `check-scope.sh` PreToolUse 边界比对段 + render `## ⚠️ 执行范围限制` 段，零新 hook。Why：无写路径比对门导致任务 A 被无限拓展；边界须在计划锁定时声明、扩张须授权可审计，机器门负责写前拦截而非事后复盘。示例实物与 C-B1–C-B4 审查命令见 `examples/scope-boundary/review.md`（Rule 113.10 权威形态）。

118.0 **公理（P0）**：计划范围边界属于执行契约，不属于口头约定。凡声明了 `scope_boundary.enabled=true` 的活跃计划，写入目标必须落在 `include` 且不命中 `exclude`；越界写入=BLOCK，禁止“先写再解释”。

118.1 **数据契约**：`plan-state.json` 顶层对象 `scope_boundary={enabled:bool, include:string[], exclude:string[], declared_by:string, updated_at:ISO8601Z}`。`include/exclude` 元素为非空字符串（绝对路径或相对项目根 glob/路径）；`updated_at` 由 planctl 写入自动刷新。缺省（字段不存在）=存量兼容态，不作为违规。

118.2 **唯一写入口（P0）**：`python3 <skill>/scripts/planctl.py scope-set --include ... --exclude ... --declared-by ... [--enabled true|false]` 整对象覆写；`python3 <skill>/scripts/planctl.py scope-extend --path <P> --reason <R>` 仅追加 include。`--reason` 为空必须 exit 1。扩张是授权动作：执行 `scope-extend` 前须获用户批准，并在 Decisions/进度记录登记批准理由；CLI 输出提示但不替代用户授权。

118.3 **声明时点**：plan-writer/主进程创建或锁定计划时，应通过 `scope-set` 声明初始边界（至少 include 覆盖计划预期写入面）。未声明不阻断存量计划，但新计划应默认声明以获得机器保护。

118.4 **check-scope.sh 比对语义**：在既有计划门放行后、worktree 门前追加 `[scope-boundary]` 比对。匹配语义：`**` 结尾或目录路径=前缀匹配，其余=精确或目录前缀或 glob 匹配；`exclude` 优先判为越界。豁免面不变：`plans/` 目录、计划文件名豁免、轻量/机械产物区/gitignore 区仍按既有逻辑先行。无 `scope_boundary` 字段输出 `[scope-boundary] WARN 未声明范围边界，按存量计划放行` 并 exit 0。

118.5 **渲染与可见性**：`python3 <skill>/scripts/planctl.py render` 在存在 `scope_boundary` 时输出 `## ⚠️ 执行范围限制` 段（表格含 enabled/include/exclude/declared_by/updated_at），并在 task_plan.md 头部输出 `scope_boundary:` 行。无字段不渲染该段，避免存量计划噪音。

118.6 **机器门与 selftest**：`check-scope.sh` 命中越界输出 `[scope-boundary] BLOCKED ...` + exit 1；`selftest-scope-boundary.sh` 覆盖 TC-01~TC-07（正例/负控制/mutation/存量兼容/无 reason 拒绝/可移植性）。`selftest-registry.tsv` 登记触发条件与依赖锚。

118.7 **通用面三问自查**：换项目成立（任意项目根 plan-state.json 同字段与 CLI）／与既有门互认（复用 check-scope PreToolUse 链，不新增 hook；不改变 plans/ 豁免与 worktree 门语义）／部署位实测（scripts 随 skill 部署，Python/bash 自测在 worktree 内可跑）。each executor self-check。

<!-- migrated from task-planner/references/critical-rules-part05.md -->

#### Rule 120 技能交付前必要步骤基线（P0, 2026-11-29 task-skill-step-baseline-20261129）

120.0 **公理（P0）**：技能产出即交付物；未执行「交付前必要步骤」五步的产出=不可信产出，禁止声称完成（与 Rule 51.8/51.14 完成声称同族）。
120.1 **五步定义（顺序不可倒置）**：①读输入实物——Read 目标文件/数据当前全文（禁凭记忆/旧副本作业）；②产出回读——Read 本次产出实物并逐条比对预期（禁只写不读，Rule 106.1 同源）；③一致性/对齐核查——关联面四族（字面/引用/部署镜像/断言面）+引用面+多副本逐项核对零丢弃（消费顶层 alignment-review 十维清单与 Rule 103.6 同步核对清单，遵 Rule 114 对齐内容保真）；④验证实跑——执行本技能声明的验证命令并附关键输出（失败即修，禁 skip/禁「应该没问题」）；⑤收口登记——证据行/遗留项/索引登记三件套落盘（Rule 19.1：结论禁只留会话记忆）。
120.2 **载体契约**：每个本仓技能 `skills/<skill>/SKILL.md` 必须含二级标题「## 交付前必要步骤」段，段内逐字包含四个精确锚：`交付前必要步骤`、`一致性/对齐核查`、`验证实跑`、`收口登记`；五步细则统一指向共享 SOP `task-planner/references/skill-step-baseline.md`（禁 22 份全文镜像，Rule 82）；11 个通用质量审核审查技能同属载体契约（kind=review），其文件平铺于 skills/<name>/SKILL.md（2026-12-09 skill-layout 统一：原二级 review-library/ 已消除），块内指针统一写 task-planner/references/skill-step-baseline.md（不带 ../ 前缀，兼容 repo 与部署位两种深度）。
120.3 **注册表即数据源**：`skills/task-planner/config/step-baseline-registry.tsv` 按列 `skill / kind(exec|rule|sat|review) / verify_hint / rel_path(可选，相对 skills 根；'-' 或空=默认 <name>/SKILL.md)` 登记本仓归属技能，为机器门白名单；新增/改名技能只改注册表，零代码改动；部署位混装外部技能，禁扫同级目录。
120.4 **机器门**：`scripts/check-complete.sh` 的 `step_baseline_gate()`（紧随 ALIGN-ANCHOR GATE）逐注册项校验四锚；**身份口径=运行时加载路径 `skills/<name>/SKILL.md`（Claude Code/ZCode 唯一扫描形态）**，顶层缺失时若注册表 `src_path` 指向仓库权威源则回退校验并 WARN「源码回退（非加载路径）」，两者皆缺→WARN 跳过；**安装完整性（部署位是否真的以顶层形态存在）由 `lib/verify.sh` 把关并 FAIL**（消费项目不装全套不误伤）。档位优先级 env `TASK_PLANNER_STEP_BASELINE_ENFORCE` > `config.json#step_baseline_enforce` > 默认 enforce，非法档 fail-closed 落 enforce；缺锚 enforce→exit 1。
120.5 **豁免边界**：mini/L0-lite 豁免的是计划侧对齐门，不豁免技能文件静态锚（静态锚属技能定义完整性，与计划档位无关）。
120.6 **判别性验证**：`scripts/selftest-skill-step-baseline.sh` 必须能判别 mutation（删一技能锚→门 FAIL；齐锚→PASS；off/warn 不阻断；注册未安装技能→WARN 含 MISSING），禁只做存在性 grep。
120.7 **生效边界**：改 `skills/` 源码仅改权威源；端点生效须部署 + `lib/verify.sh` 对账（AGENTS.md §2/§4）。

<!-- migrated from task-planner/references/critical-rules-part06.md -->
#### Rule 121 编码行为六原则（Karpathy 六原则升格，P0，2026-11-30 用户裁决；治理目标：根治「拍脑袋动手/过度设计/顺手改无关处/无成功标准就推进/交付不交代风险」五类编码期失误）

**建制（为什么有这条）**：用户原话「卡帕西的这个思索方案就是规范，希望融入到当前项目的核心理念当中，设置为强制规则（P0）」。上游权威=用户宪法 §十三 编码行为准则（六原则）；本条把其六原则在**本仓**升格为 P0 强制，并补齐与既有条款的消费边界。

- **121.1 编码前先思考（P0）**：动手前先想「有没有相关文档/接口说明可查、有没有更简单稳妥的方案」；不擅自假设；存在多种理解时列选项交用户裁决（86.4 三件套）；上下文不足先指出缺口请求澄清，禁把模糊目标当已定义目标硬扛。
- **121.2 简洁优先（P0）**：用能解决问题的最少代码；不实现需求外功能；不为一次性代码抽象框架；不添加未被要求的扩展点/可配置性；真实可能发生的错误仍须曝光（禁 `except: pass`）；200 行可缩成 50 行就重写。
- **121.3 精准改动（P0）**：每一行 diff 都可追溯到用户请求；不顺手「改进」相邻代码/注释/格式；匹配项目既有风格；孤儿代码双规则=自己改动导致未使用的删、改动前已存在的只报告；禁删除自己没有充分理解的代码。
- **121.4 目标驱动执行（P0，本仓 uplift）**：先定可验证成功标准（VC/判定式/验收命令）再推进；**无成功标准不得开工**（与 attest VC 可执行性门、Rule 113 输出示例契约联动）。
- **121.5 完成输出（P0）**：交付必答三问——做了什么 / 如何验证（命令+输出）/ 未完成项与风险；禁「应该没问题」。
- **121.6 与既有条款关系**：宪法 §十三=上游权威（本仓不复制其全文，只做升格与消费接线）；与 35（结论纪律）/41（自主消解）/63（检索优先）/71（无源不写）/87（精准极简）/120（交付前 5 步）互补不重叠；**冲突优先**：本六原则作为整体优先于其它规则（TOP0）；唯一例外=用户当前显式指令（P0-1）与安全红线（§五）。其中 121.1（先思考）、121.4（先定成功标准）在冲突时优先于 121.2（简洁）与 121.3（精准）。既有无改动。
- **121.7 机制**：静态守护 `../../task-planner/scripts/selftest-rule-121-karpathy.sh`（121.1-121.6 六子条文本锚 + SKILL 登记行 + 纪元 1-121 + 零新 config 键负断言）+ registry 登记；行为面消费=计划期 VC 先行（attest）+ 交付三问（Rule 51/84）；零新 config 键。

<!-- migrated from task-planner/references/critical-rules-part06.md -->

