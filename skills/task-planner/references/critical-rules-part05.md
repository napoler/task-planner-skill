# Critical Rules 分卷 05（Rule 索引见 references/critical-rules.md）

> 触发：需要查阅本卷覆盖的规则原文时；关键词：critical-rules 规则全文

#### Rule 115 声明源通用消费与本地调研通道（2026-11-26 task-research-channels-20261126 增）

115.0 **公理（机制通用，目录数据归项目）**：机制通用、目录数据归项目。`.source-registry.tsv` 为项目级源注册表，4 列 `source_path/spec_kind/anchors_keywords/scope_tags`，维度为开放标签（零代码枚举）；bible/outline 等仅是项目声明实例，不是机制硬编码。

115.1 **索引第 0 步（先建索引再调研）**：任何调研动作前先执行 `bash research-channels/scripts/project-inventory.sh --root <root> [--check]`（research-channels 技能）产出项目内外源索引；索引外=未探索区显形，禁止在未索引面上直接下结论。

115.2 **五层通道与失败纪律**：通道顺序=索引 → 声明源扫描（spec-scan 源扫描）→ 历史（plans 历史/history-miner）→ 知识库/corpus → 外部（plan-research-router）。任一层失败→当轮换下一层并留证据（通道+错误+时间），五层穷尽才可声明受限；禁止停留单层宣布受限。

115.3 **消费门（计划期）**：内容类计划须对 scope 命中的声明源产出 `spec_baseline` 条目（must 或 na+理由），否则拒锁（check-spec-baseline ⑩ `[source-gate]`）。

115.4 **动笔前携带**：派发必须携带 spec-brief 回执（must 条目），写作执行体动笔前必见必保清单；缺回执=派发无效。

115.5 **终验对账**：`--final` 逐条观测，must 条目缺失/降级须 `[source-waiver]`（用户原话+源锚+授权锚）双锚齐备；缺锚=FAIL。

115.6 **diff 对账**：git-baseline `diff --final` 产 `.diff-manifest.json`，删除行命中声明源锚词且无 `[diff-disposition]`/`[source-waiver]` 处置行→FAIL。

115.7 **零 commit 治理**：零 commit 且验收 awaiting/缺、无用户原话豁免锚 → WARN+登记待批；禁止把“零 commit”作为无授权的继承约束传递。

115.8 **子代理传播**：派发检索型子代理须携带清单排除面与必保锚词（对齐 22.4f），使子代理在隔离上下文中同等执行约束。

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

#### Rule 118 范围边界契约（P0, 2026-11-27 task-boundary-advance-20261127）

> 适用：一切使用 task-planner 的标准/mini/L1 执行计划（存量无字段计划按兼容放行）。机制=plan-state.json 顶层 `scope_boundary` 对象 + planctl `scope-set/scope-extend` 唯一写入口 + `check-scope.sh` PreToolUse 边界比对段 + render `## ⚠️ 执行范围限制` 段，零新 hook。Why：无写路径比对门导致任务 A 被无限拓展；边界须在计划锁定时声明、扩张须授权可审计，机器门负责写前拦截而非事后复盘。示例实物与 C-B1–C-B4 审查命令见 `examples/scope-boundary/review.md`（Rule 113.10 权威形态）。

118.0 **公理（P0）**：计划范围边界属于执行契约，不属于口头约定。凡声明了 `scope_boundary.enabled=true` 的活跃计划，写入目标必须落在 `include` 且不命中 `exclude`；越界写入=BLOCK，禁止“先写再解释”。

118.1 **数据契约**：`plan-state.json` 顶层对象 `scope_boundary={enabled:bool, include:string[], exclude:string[], declared_by:string, updated_at:ISO8601Z}`。`include/exclude` 元素为非空字符串（绝对路径或相对项目根 glob/路径）；`updated_at` 由 planctl 写入自动刷新。缺省（字段不存在）=存量兼容态，不作为违规。

118.2 **唯一写入口（P0）**：`planctl scope-set --include ... --exclude ... --declared-by ... [--enabled true|false]` 整对象覆写；`planctl scope-extend --path <P> --reason <R>` 仅追加 include。`--reason` 为空必须 exit 1。扩张是授权动作：执行 `scope-extend` 前须获用户批准，并在 Decisions/进度记录登记批准理由；CLI 输出提示但不替代用户授权。

118.3 **声明时点**：plan-writer/主进程创建或锁定计划时，应通过 `scope-set` 声明初始边界（至少 include 覆盖计划预期写入面）。未声明不阻断存量计划，但新计划应默认声明以获得机器保护。

118.4 **check-scope.sh 比对语义**：在既有计划门放行后、worktree 门前追加 `[scope-boundary]` 比对。匹配语义：`**` 结尾或目录路径=前缀匹配，其余=精确或目录前缀或 glob 匹配；`exclude` 优先判为越界。豁免面不变：`plans/` 目录、计划文件名豁免、轻量/机械产物区/gitignore 区仍按既有逻辑先行。无 `scope_boundary` 字段输出 `[scope-boundary] WARN 未声明范围边界，按存量计划放行` 并 exit 0。

118.5 **渲染与可见性**：`planctl render` 在存在 `scope_boundary` 时输出 `## ⚠️ 执行范围限制` 段（表格含 enabled/include/exclude/declared_by/updated_at），并在 task_plan.md 头部输出 `scope_boundary:` 行。无字段不渲染该段，避免存量计划噪音。

118.6 **机器门与 selftest**：`check-scope.sh` 命中越界输出 `[scope-boundary] BLOCKED ...` + exit 1；`selftest-scope-boundary.sh` 覆盖 TC-01~TC-07（正例/负控制/mutation/存量兼容/无 reason 拒绝/可移植性）。`selftest-registry.tsv` 登记触发条件与依赖锚。

118.7 **通用面三问自查**：换项目成立（任意项目根 plan-state.json 同字段与 CLI）／与既有门互认（复用 check-scope PreToolUse 链，不新增 hook；不改变 plans/ 豁免与 worktree 门语义）／部署位实测（scripts 随 skill 部署，Python/bash 自测在 worktree 内可跑）。each executor self-check。

#### Rule 119 两段式推进机器门（P0, 2026-11-27 task-boundary-advance-20261127）

> 适用：一切声明两段式根因跟进（`rootcause-followup:*` tag 或 findings 含 `[rootcause-followup:PASS]`）的 task-planner 计划。机制=smart-merge-back.sh 成功路径写 `isolation.merge_back=merged(<sha7>)` + `followup-of:<task-id>` pending 登记 + check-complete.sh `STAGE-ADVANCE GATE` fail-closed 阻断 + zcode-sessionstart.sh 只读探针注入，零新 hook。Why：阶段1合并后根因深挖阶段易静默丢失；需事件→登记→消费→门禁四环咬合，保证“合并不等于结束”。示例实物与审查命令见 `examples/stage-advance/review.md`（Rule 113.10 权威形态）。

119.0 **公理（P0）**：两段式声明是执行契约，不是备注。凡声明 `rootcause-followup:*` 或 `[rootcause-followup:PASS]` 的计划，阶段1合并后必须进入阶段2（创建 `<task-id>-rc` 计划）或显式登记 N/A 豁免；缺任一即禁止终验 complete。

119.1 **数据契约**：`plan-state.json.isolation.merge_back = "merged(<sha7>)"` 为阶段1合并证据（sha7=7位短哈希）；顶层 tag `followup-of:<task-id>` 为阶段2 pending 登记；阶段2计划目录名固定 `<task-id>-rc`（位于同 plans 根）。`[rootcause-followup:N/A]`（findings/tags 信号）为显式豁免，不登记 pending。

119.2 **同轮=自动推进（默认自动）**：smart-merge-back.sh 合并+cleanup 成功后，同轮写入 `merge_back`、登记 `followup-of:*`（防重）并输出 `[stage2-pending]` 指令块（含 worktree add + init-session.sh 精确命令）。同轮自动推进为默认路径；当 VC 复验失败或命中用户裁决点（不可逆/跨项目/安全边界等）时，阻塞交还用户，不擅自创建阶段2计划（蒸馏自 Comet decision-ownership 停顿点协议）。

119.3 **只读探针纪律**：zcode-sessionstart.sh 仅只读扫描 `.tags-index.json` 中未消费 `followup-of:*`（对应 `<rc-id>/plan-state.json` 不存在）并注入 `[stage2-pending]` 文本；不建计划、不切分支、不改 plan-state/tags-index。多候选全列，歧义不猜；损坏/异常静默，零 pending 完全静默（蒸馏自 Comet resume-probe 只读探针纪律）。

119.4 **失败不得绕过（P0）**：任一门失败不得通过直接手改 `plan-state.json`/tags-index 伪造 `merge_back`、伪造 `-rc` 目录或清除 followup tag 绕过；应修复真实条件（创建 -rc 计划或登记 N/A 豁免）后重跑（蒸馏自 Comet guard “失败不得硬改状态”）。

119.5 **兼容与豁免**：无两段式声明的普通计划仅保持既有行为（smart-merge-back 仅多一行 `[merge-back]` 或静默兼容）；merge 失败路径不写 `merge_back`。mini 档 tier 豁免照抄 check-complete.sh 既有 rootcause evidence-anchor 门同款。

119.6 **机器门与 selftest**：`check-complete.sh` STAGE-ADVANCE GATE 命中触发条件输出 `[stage-advance] FAIL ...` 并 exit 1（fail-closed）；GATE 段含固定标记 `[stage-advance]` 供 mutation 判别。`selftest-stage-advance.sh` 覆盖真 merge 夹具/阻断/放行/N/A/SessionStart 探针注入/静默/mutation/可移植性；`selftest-registry.tsv` 登记触发条件与依赖锚。

119.7 **通用面三问自查**：换项目成立（任意项目根 plans/ 同契约与脚本行为）／与既有门互认（复用 check-complete 终验链与 SessionStart 注入通道，不新增 hook；不改变非两段式计划语义）／部署位实测（scripts 随 skill 部署，bash/py_compile + selftest 在 worktree/部署位可跑）。each executor self-check。

#### Rule 120 技能交付前必要步骤基线（P0, 2026-11-29 task-skill-step-baseline-20261129）

120.0 **公理（P0）**：技能产出即交付物；未执行「交付前必要步骤」五步的产出=不可信产出，禁止声称完成（与 Rule 51.8/51.14 完成声称同族）。
120.1 **五步定义（顺序不可倒置）**：①读输入实物——Read 目标文件/数据当前全文（禁凭记忆/旧副本作业）；②产出回读——Read 本次产出实物并逐条比对预期（禁只写不读，Rule 106.1 同源）；③一致性/对齐核查——关联面四族（字面/引用/部署镜像/断言面）+引用面+多副本逐项核对零丢弃（消费 review-library/alignment-review 十维清单与 Rule 103.6 同步核对清单，遵 Rule 114 对齐内容保真）；④验证实跑——执行本技能声明的验证命令并附关键输出（失败即修，禁 skip/禁「应该没问题」）；⑤收口登记——证据行/遗留项/索引登记三件套落盘（Rule 19.1：结论禁只留会话记忆）。
120.2 **载体契约**：每个本仓技能 `skills/<skill>/SKILL.md` 必须含二级标题「## 交付前必要步骤」段，段内逐字包含四个精确锚：`交付前必要步骤`、`一致性/对齐核查`、`验证实跑`、`收口登记`；五步细则统一指向共享 SOP `task-planner/references/skill-step-baseline.md`（禁 22 份全文镜像，Rule 82）；11 个 review-library 审查技能同属载体契约（kind=review），其文件位于 task-planner/review-library/<name>/SKILL.md，块内指针统一写 task-planner/references/skill-step-baseline.md（不带 ../ 前缀，兼容 repo 与部署位两种深度）。
120.3 **注册表即数据源**：`skills/task-planner/config/step-baseline-registry.tsv` 按列 `skill / kind(exec|rule|sat|review) / verify_hint / rel_path(可选，相对 skills 根；'-' 或空=默认 <name>/SKILL.md)` 登记本仓归属技能，为机器门白名单；新增/改名技能只改注册表，零代码改动；部署位混装外部技能，禁扫同级目录。
120.4 **机器门**：`scripts/check-complete.sh` 的 `step_baseline_gate()`（紧随 ALIGN-ANCHOR GATE）逐注册项校验四锚；**身份口径=运行时加载路径 `skills/<name>/SKILL.md`（Claude Code/ZCode 唯一扫描形态）**，顶层缺失时若注册表 `src_path` 指向仓库权威源则回退校验并 WARN「源码回退（非加载路径）」，两者皆缺→WARN 跳过；**安装完整性（部署位是否真的以顶层形态存在）由 `lib/verify.sh` 把关并 FAIL**（消费项目不装全套不误伤）。档位优先级 env `TASK_PLANNER_STEP_BASELINE_ENFORCE` > `config.json#step_baseline_enforce` > 默认 enforce，非法档 fail-closed 落 enforce；缺锚 enforce→exit 1。
120.5 **豁免边界**：mini/L0-lite 豁免的是计划侧对齐门，不豁免技能文件静态锚（静态锚属技能定义完整性，与计划档位无关）。
120.6 **判别性验证**：`scripts/selftest-skill-step-baseline.sh` 必须能判别 mutation（删一技能锚→门 FAIL；齐锚→PASS；off/warn 不阻断；注册未安装技能→WARN 含 MISSING），禁只做存在性 grep。
120.7 **生效边界**：改 `skills/` 源码仅改权威源；端点生效须部署 + `lib/verify.sh` 对账（AGENTS.md §2/§4）。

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

122.1 **既定项识别与台账（三源，P0）**：生成任何选项/方案/推荐/「待你裁决」呈报前，必须先建立既定项清单并登记到 plan-state `invariants`（state=`locked`）：① **用户原话裁决**——本计划 `user-session-log.md` 全量 + 项目内其他计划专档同主题条目（Rule 80.4 权威序）；② **声明源硬设置**——Rule 115.3 `spec_baseline` must 项、bible/canon、硬约束台账；③ **已锁 Decisions**——`decisions[]`/decision.md 中未被用户显式推翻的条目。三源任一命中即既定项。登记后必须 `planctl locked-seal` 封存哈希；**计划门**=`attest-plan.sh` 对「有 locked 台账但无封存/哈希不匹配」拒锁；**执行门**=`phase-done` 对未封存台账拒锁（防「先登记、全程改、最后才 seal」洗白）。**已封存后新增/变更既定项只能经 122.7 `locked-override` 重封存**；`locked-seal` 不得用于「篡改后重封存洗白」，清空/删除既定项（封存记录/日志仍在）一律判篡改。**item 必须逐字出自锚点来源正文（uslog 的 `>` 引用块 / file 全文 / decision 文本），登记与 check 双端校验**；理解镜像、文件尾追加裸文本、根外文件不得作为来源。

122.2 **建议门·选项合法性四禁（P0）**：选项/方案/推荐不得——① **冲突**：与既定项相反或不相容；② **省略**：未包含既定项要素（既定 X+Y，选项只剩 X 或只剩 Y）；③ **拆解**：把既定项拆成互斥候选要用户二选一；④ **重启**：把已裁决项重新表述为「待定/待你选」。每个选项须标注「与既定项兼容」及依据；命中任一=**非法选项**，禁止呈送。无既定项覆盖且确有歧义才可生成选项；低区分度选项按 44.2/53.3 直接裁决，不得包装成询问。

122.3 **执行门·逐阶段对账（P0）**：台账非空时，每个 Phase 完成前必须 `planctl locked-stamp --phase <P>`，再 `phase-done`；stamp 记录当前工作树（`isolation.path`/git 根）的指纹=状态+`git diff HEAD`+**未跟踪文件内容逐文件 sha256**（计划簿记目录自身排除，避免 stamp 自写回失效），并记录 root。`phase-done` 用 stamp 记录的 root 复算，缺失/不一致/未封存=rc 3 拒锁——**stamp 之后任何文件（含新建未跟踪文件）改动都不能混过阶段收口**。`phases[].status=complete` 只能经 `phase-done`，`set/update` 直改一律拒绝（防换写路径绕过）。工作树不可解析时 fail-closed。

122.4 **派发门·子代理同等约束（P0）**：派发 prompt 必须携带既定项清单（id+item+anchor）与「禁改既定项」契约（对齐 22.4f/115.8）；子代理产出由主进程按 122.6 复核，禁以子代理自报为证据（Rule 25.4/103.6 同族）。

122.5 **交付门·终验对账（P0）**：`check-complete.sh` 终验必跑 `locked-check --final`：封存哈希一致 + 每条 `locked` 锚点仍存（overridden 项只留哈希审计，不校验锚点存活）+ 已完成 Phase 均有 stamp + 最新 stamp 后不得仍有未提交改动 + 无未授权改写；任一不符=FAIL（PLAN TAMPERED 级：停止、报告、等用户）。

122.6 **冲突消解（真源矛盾时，P0）**：多真源口径不一致→输出冲突消解表（冲突原文 `file:line`/专档条目 #N + 用户裁决锚 + 拟采信口径与理由），**不得并列重启设定**。采信序=用户原话 > 已锁 Decisions > canon（同层取最新确认）。改设只能由用户显式原话触发（122.7）。

122.7 **唯一变更通道（override，P0）**：既定项只能由用户逐字原话变更：`planctl locked-override --id <LK> --user-ref uslog:#N --user-quote "<原话>" [--new-item ...]`；脚本校验 ① #N 条目存在；② **quote 必须逐字出现在该条目正文**（空白归一后子串，禁拿别的条目+伪造 quote 过门）；③ quote 含改设语义词（改设定/换方案/这条不要了/作废/改成/取消该设定）；任一不满足即拒绝。**同义改写、拆分、合并、降级为可选、挪进注释/附录、把 must 降 na 均按篡改处理**；代理不得以「统一表述/优化/更准确」为由改写。

122.8 **机制（文本优先；零新 config 键）**：消费点=`templates/user-session-log.md` 新增「⑦ 选项生成前」「⑧ 阶段/交付对账」；机器面=`planctl locked-*` 子命令 + `check-locked-decisions.sh` + `phase-done`/`attest-plan`/`check-complete` 接线 + **append-only 封存日志 `locked-ledger.log`** + `selftest-locked-decisions.sh`（断言数以脚本实际为准；覆盖首封存门/未跟踪文件漂移/set 直改绕过/overridden 锚点/free: 无来源/日志哈希链/镜像与尾追加不作为用户正文/phase-done 复验/legacy 前缀续链/旧裁决回放等判别，禁只做存在性 grep）。**诚实边界**：单点改写必失配；台账、封存行、日志链全量协同重写仍可通过，属诚实边界内残留，靠 git 历史与 attest 复核兜底——机制目标是**默认拒绝 + 改写留痕 + 须用户逐字原话授权**，不是绝对防入侵。通用面三问：换项目/换域成立（三源+anchor 四型为通用约定）；与 44/53.3/80.8/106.7/115 及 attest 哈希锁（20/51.7）互认；部署位形态实测（断言只锚源文件文本，合并后两位实测）。

#### Rule 123 工作树隔离强制门（P0, 2026-12-01 task-worktree-gate-hardening-20261201；治理目标：根治「判定按自报体积、shell 换通道绕过、仓外部署位零门禁」三缺陷）

**建制（为什么有这条）**：判例 `sess_c451b1bb-479c-4e3a-b745-31a90daf72a9`（/mnt/data/dev/StoryLab）：Write/Edit 被 hook 拦下后改用 shell 落盘，在 `main` 主工作树直改 `AGENTS.md` 与 `.zcode/skills/**`（8 改 2 新），全程未建 worktree；原判定只看文件数/行数/delivery 且三者自报，门又埋在 `check-scope.sh` 早退链末端，有计划的新会话天然绕过。

- **123.1 路径类别优先**：`PROTECTED`（任一路径含 `skills/` 段；`AGENTS.md`/`CLAUDE.md`；`$HOME` 下 `.zcode|.agents|.claude|.cursor|.config/opencode` 的 `skills/|agents/|commands/`；`settings*.json`、`cli/config.json`、`.mcp.json`）与 `IMPL`（`.sh/.py/.ts/.cjs/.js/.json/.yaml/.yml/.toml/.ini/.conf`）**无条件 REQUIRED**，与行数、文件数、后缀无关；`LEDGER`（`plans/` 段、`tmp/`、`output/`、`.cache/`、gitignore）与 ≤2 行非交付 `DOC` 为 EXEMPT；`UNKNOWN` → REQUIRED（fail-closed）。
- **123.2 输入不得自报**：判定取自真实目标路径；调用方传入的 `--lines/--delivery/--files` 只作加重信号，永不作为豁免依据；分类不明一律按需隔离。
- **123.3 通道全覆盖**：`Write/Edit/ApplyPatch` 与 `Bash` 写操作（重定向、`tee`、`sed -i`、`cp/mv/install` 目的位、`dd of=`、`truncate`、`ln`、`git apply`、`patch`）同等受 `check-worktree-gate.sh` 门控；**换工具不改变判定**。
- **123.4 豁免唯一通道**：① 目标路径位于其所属仓的 linked worktree 内；② 用户终端执行 `allow-direct.sh on --confirm-user-requested` 生成的 30 分钟令牌（`<plan>/.allow-direct`，ledger 留痕）。agent 不得自助生成令牌；项目自有写入通道（`install.sh`/`smart-merge-back.sh`/`planctl.py`/`todoctl.py` 等）由门白名单放行。
- **123.5 绕过即投毒事件**：以 shell/cp/sed 等通道规避本门完成的写入，按投毒事件处置——`progress.md` 登记 `[worktree-violation]`，`check-complete.sh` 的 WORKTREE-CLOSE 门阻断 `COMPLETE`，直至补建 worktree 并合并，或 `isolation.merge_back=EXEMPT:<理由>` / ledger 留 `allow_direct` 记录。
- **123.6 门链脚本不可豁免**：`check-worktree-required.sh`、`check-worktree-gate.sh`、`zcode-pretooluse.sh`、`check-scope.sh`、`check-complete.sh` 自身的修改同样 REQUIRED，禁止列入 `check-scope.sh` 的 basename 豁免表。
- **123.7 机制与判别性验证**：判定器 `scripts/check-worktree-required.sh --paths`；执行门 `scripts/check-worktree-gate.sh`（独立 PreToolUse 执行点，不进 check-scope 早退链）；终验 `check-complete.sh` WORKTREE-CLOSE 扩展；selftest `selftest-worktree-required.sh`（含 PROTECTED/UNKNOWN/mutation）+ `selftest-worktree-gate.sh`（Write/Edit、`sed -i`、heredoc、白名单、令牌、worktree 六通道判别）。零新 config 键；部署位生效须部署 + `lib/verify.sh` 对账（Rule 120.7）。
- **123.8 响应形态=主动补全（2026-12-04 task-wtg-autoprovision-20261204）**：命中 REQUIRED 时门主动 `git worktree add <主仓根>/tmp/worktrees/<task-id> -b wt/<task-id> HEAD`（task-id 优先活跃计划目录名，无计划回退 `auto-wt-<时间戳>`；已注册同名树直接复用；冲突加 `-2` 后缀重试一次；全程零删除/零清理动作，失败 fail-open 降级），文案=「已自动补全+切树指引」，ledger 记 `auto_provisioned`；非 git 目标或建树失败 → 提示词降级（解析好真实路径的完整命令，allow-direct 兜底保留），ledger 记 `provision_failed`。判定面 123.1-123.4 语义零改动；判别面=selftest-worktree-gate N-01..N-04（建树/复用/降级/mutation 四态）。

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

#### Rule 128 格式契约权威源与加载面内联（Format Contract Spec，P0, 2026-12-05 task-format-contract-spec-20261205；治理目标：根治「机器门强制格式契约只存在于门脚本正则与维护注记，模型加载技能时不可见→凭直觉写出变体（如 SU1）→被门拒锁返工一轮」）

**建制（为什么有这条）**：用户 2026-12-05 判例（S-unit 行写 SU1 被门拒，改 S1 才过）指出三缺陷——①最基本的 ID 契约混乱不可见（只在 bash/awk 正则与 selftest 注记里）②契约数据未按 py+json 承载 ③核心规范未在 skill 加载初期引入（references 全惰性加载且此类内容无触发时机）。本条把「门强制的格式契约」制度化为：JSON 唯一权威源 + 加载面内联渲染 + 三方 sha 锚同源门 + selftest 四点同步。

- **128.1 权威源（P0）**：`spec/format-contracts.json` = 格式契约唯一权威源；条目字段 id / tier(hard|advisory) / scope / id_format / requirement / pattern / pattern_probe / good / bad / enforced_by（"path:line#probe" 形态，# 后=该锚行字面量证据）/ rule_anchor / lesson；新增格式契约 = JSON 登记+门消费+加载面内联+selftest 四点同步，缺一即未完成。判据命令：`python3 -m json.tool skills/task-planner/spec/format-contracts.json >/dev/null` + `python3 skills/task-planner/scripts/spec-contract.py list` 输出契约条目。
- **128.2 加载面内联（P0）**：源 `SKILL.md` 与 `lib/install-stub.sh` SPEC_BLOCK（薄壳生成模板，3 处 heredoc 拼装引用）由 `scripts/spec-contract.py sync` 从 JSON 渲染写入 `<!-- SPEC-INLINE:BEGIN/END -->` 区段，位于正文最前部（加载初期可见，SKILL.md 内 ≤60 行处）；禁手工编辑嵌入区段，改动只走「改 JSON → sync → check 全绿」链。判据命令：`grep -n 'SPEC-INLINE:BEGIN' skills/task-planner/SKILL.md`（行号 ≤60）+ `grep -c '^\${SPEC_BLOCK}$' skills/task-planner/lib/install-stub.sh` = 3。
- **128.3 一致性门（P0）**：`scripts/spec-contract.py check` 四项（JSON 自洽 / SKILL.md 嵌入段 sha 锚 / install-stub.sh SPEC_BLOCK sha 锚+3 拼装引用 / enforced_by 逐锚 probe 在位）；bash 薄封装 `scripts/check-spec-contract.sh` 挂 attest/check-complete 链；守护=`scripts/selftest-format-contract.sh`（含 SU1 负例回放与 tamper 自证）。判据命令：`bash skills/task-planner/scripts/check-spec-contract.sh` rc=0 输出 4/4 + selftest 全 PASS。
- **128.4 tier 分层（P1）**：tier=hard（拒锁级，渲染进加载面区块）/ advisory（提示级，`spec-contract.py list` 查看）；加载面只渲染 hard 档（保加载预算），advisory 契约同样须 JSON 登记与门锚。
- **128.5 通用性（P0）**：契约条目=开放清单，条目按项目侧门脚本与条款锚声明（机制零写死单一契约，换项目/换技能成立）；JSON 只登记既有门行为、不改任何门 fail-closed 语义；部署位形态实测（薄壳/全量三态中至少薄壳实测）。判据命令：`grep -c '"tier"' skills/task-planner/spec/format-contracts.json` ≥11 且 hard/advisory 两档齐。
- **128.6 增补记录**：2026-12-05 task-format-contract-spec-20261205（用户裁决三诉求：ID 统一 / py+json / 加载初期内联）；判别性验证=SU1 负例回放（`| SU1 |` 行不被门正则识别→违规、`| S1 |` 识别全部触发）+ tamper 嵌入段 check FAIL 自证 + sync 幂等回放。

#### Rule 129 git-baseline 簿记出口与 monotonic 权威源判定（Ledger Dispose，P0, 2026-12-05 task-gitbaseline-ledger-20261205；治理目标：根治「dispose 四态对执行期合法登记无出口——planctl 权威源簿记与 hook 快照在 diff --final 恒 unresolved，mini 档多轮登记后收尾形式不可达 PASS」；F9 判例=task-format-contract-spec-20261205 活体）

**建制**：F9 判例暴露 dispose 四态（retained/authorized/restored/fixed+volatile 窄口）对两类机器产物无出口：①planctl 权威源 `plan-state.json` 执行期登记（add/set 后的条目追加/字段更新）②hook 快照 `.compact-recovery.md`。retained 双条件死锁（evidence 须同时命中当前文件且含被删原文——被替换行不可能两全）、authorized 需 anchor-auth 固化双段证据、volatile 白名单不含权威源。本条=对称补齐 S29/I9 四视图豁免的残留面，防倒退语义零削弱。

- **129.1 hook 快照自动豁免（P0）**：`.compact-recovery.md` 纳入 `is_render_derived_auto_exempt` basename 白名单（hook 每 PreToolUse 更新=机器自动产物，与 render 四视图同性质；路径归属/scope 判别逻辑全复用）。判据命令：`grep -n '.compact-recovery.md' skills/task-planner/scripts/git-baseline.sh` 命中 auto_exempt case。
- **129.2 权威源 monotonic 自动判定（P0）**：`disposal_valid_for` 对 plan-state.json 特判——baseline blob vs 当前 jq 差集（递归收集带 id 对象+顶层键，`ledger_deleted_ids`）为空（纯新增/字段更新）→ 自动放行免 dispose；检测到删除 → 落入 dispose 重放，须**新态 `ledger`**（`--state ledger --evidence "id1,id2"`）双向校验：①点名 id 须真在差集内（防伪点名）②差集须被全覆盖（防漏点名绕过）；ledger 仅适用 plan-state.json，其余文件用既有四态。判据命令：`grep -n 'ledger_deleted_ids\|state_arg in retained|.*ledger' skills/task-planner/scripts/git-baseline.sh`。
- **129.3 防倒退语义零削弱（P0）**：diff --final 恒对 baseline 比对不变；mustkeep/越界文件/存量锚机制不变；scope 内文件不豁免；mustkeep_lost 时 ledger 点名不豁免 mustkeep 约束。通用面：换项目成立（任何 planctl 型 JSON 权威源的簿记防倒退通用规则=「条目只增不改 id 不删；删除须点名真删过」）。
- **129.4 判例回放（P0）**：守护=`scripts/selftest-gitbaseline-ledger.sh`（monotonic 自动放行正例/ledger 正例/伪点名/漏点名/域外文件/空 dispose 六负例+`.compact-recovery.md` 豁免锚+jq -r raw 输出锚）；判例数据=task-format-contract-spec-20261205 真实 plan-state.json（+542/-17 纯增改场景）。
- **129.5 增补记录**：2026-12-05 task-gitbaseline-ledger-20261205（用户裁决「1,2」确认 F9 修复+卫星契约扩展两线推进）；判别性验证=真实判例回放（unresolved 2→0，除任务自身交付面）+ 六负例自证 + 既有 selftest-git-baseline 回归。

#### Rule 130 调研先行与来源等价（Research-First & Source Equivalence，P0, 2026-12-05 task-research-first-20261205；治理目标：网络调研从「占比审计」升级为「复用决策驱动」——先查现成方案避免造轮子；网络不可用/不适用时以可锚参考等价，禁因门缺陷误拒纯内仓任务；模板=执行引导器，区块标注规格/工具/skill 三要素使加载即引导）

**建制（为什么有这条）**：ISSUE-F4-INREPO 活体判例——纯内仓机制修复任务被 F4 网络占比≥50% 判据拒收口（0/4<50%），门只有 non-engineering 标注（不实）与离线 probe（网络实际可用）两出口，缺「内仓来源充分」通道；同时 Rule 75.3「现成方案优先」只是行为纪律无机器门（"先查轮子"靠自觉），模板调研区块只有需求登记无执行引导。用户 2026-12-05 裁决「网络上有的没有必要重复造轮子，即便不可用参考也可以」→ 调研的目的=复用，网络是手段不是配额；「模板必须标注该步骤用什么规格、什么工具、什么 skill——模板被加载就可以在固定区块引导执行」。

- **130.1 模板执行引导器（P0）**：所有计划模板（task_plan 基座 + 全部变体 JSON/MD）必须含「🔍 本地调研」「🌐 网络调研」两块区块，区块头 note 标注**执行载体三要素**：规格（管这步的 Rule 锚）/ 工具（可复制的脚本命令）/ skill（承载方法论的技能名）；模板被 init/render 加载后，执行者在固定区块直接看到"这步用什么干"。区块内行允许 `na+理由`（适配 l0-lite/mini-lite 极简档），但区块本身不豁免（用户 2026-12-05 显式指令「所有模板都必须包含两块」）。What=两块区块+三要素标注+na 行例外；Why=调研强调从规则文本落到加载面，执行者不另查路由。判据命令：`bash skills/task-planner/scripts/scan-template-spec.sh` 新增检查项 rc=0 零缺失（130.1a 检查项随本条落地）。
- **130.1a 守卫检查项（P0）**：`scan-template-spec.sh` 新增「两块在位+三要素标注在位」检查项（JSON 模板查 `sec-research-local`/`sec-research-net` section id 与 note 内 `**规格**`/`**执行体**` 字面；MD 模板查锚行与标注字面）；缺失清单化输出并 rc=1。
- **130.2 轮子检查结构化（P0）**：工程面任务核心实现点开工前，先检索本地已有实现（path:line）与外部现成方案（URL/库名/issue），候选+决策落 `research[]`（note 前缀 `[wheel-check]` + `decision=reuse|adapt|build` + source 可解析锚）；网络不可用时等价形态=本地锚+参考声明（内仓判例锚或 `[unverified-reference]` 标注）。`check-research-footing.sh` F7（enforce）机器校验；`[wheel-check]` 用 note 文本标记零 planctl schema 变更。What=候选+决策+锚三要素条目；Why=「先查轮子」从提示语提升为机器门。判据命令：`bash skills/task-planner/scripts/check-research-footing.sh <plan-dir> --only F7`。
- **130.3 F4 内仓来源充分出口（P0）**：decisions 登记结构化声明 `[in-repo-sufficient]` + 非空理由，且 research[] ≥1 条内仓锚可解析 → F4=`PASS(in-repo-sufficient)`，不按网络配比硬判；不满足要件落回 50% 判定，FAIL 文案追加新出口提示。声明与实际不符（research[] 含 http 来源且涉及外部依赖面）→ WARN+waiver 留痕。What=声明+锚双闸；Why=修 ISSUE-F4-INREPO（纯内仓任务误拒），防滥用沿显式声明模式。判据命令：`bash skills/task-planner/scripts/check-research-footing.sh <plan-dir> --only F4`。
- **130.4 参考等价（P1）**：网络不可用（probe UNREACHABLE 在案）或无权威网络来源时，允许参考通道——内仓判例（plans/*/findings.md:line）/knowledge corpus/模型知识参考须显式标注 `[unverified-reference]`（标注≠造假，R1 兼容：明确声明未验证状态）；F1 权威来源（resources[] 可解析锚）要求不放松。What=参考通道+标注纪律；Why=「即便不可用参考也可以」——调研价值在参考而非配额。判据命令：`grep -n 'unverified-reference' skills/task-planner/scripts/check-research-footing.sh` 命中。
- **130.5 通用性（P0）**：两块区块与三要素标注零内容类型写死（写作/视频/代码模板同形态适用，模板类型侧只填行）；`[wheel-check]`/`[in-repo-sufficient]`/`[unverified-reference]` 为开放标签（项目侧可扩展，机制零枚举内容域）；换项目成立；部署位形态实测（薄壳/全量三态至少薄壳实测）。
- **130.6 增补记录**：2026-12-05 task-research-first-20261205（用户裁决三诉求：网络调研有效利用/即便不可用参考也可以/模板=执行引导器标注规格工具skill）；判别性验证=ISSUE-F4-INREPO 活体判例回放（内仓声明→PASS / 无声明→FAIL）+ F7 正负例 + 模板守卫负例（缺两块或缺标注→rc=1）；守护=`scripts/selftest-research-footing-130.sh` + `scan-template-spec.sh` 检查项。
#### Rule 131 主进程调研隔离与双阈值预算（P0, 2026-12-05 task-research-budget-gate-20261205；治理目标：根治「主进程（大模型档）直做调研/盘点/扫描——含所谓『简单调研』——造成数倍成本浪费与大输出直灌致上下文爆炸」；判例锚=sess_2dddfbb0（2026-12-05，主进程直做简单调研，101 次 GLM-5.4 请求、6.4MB 上下文））

**建制（为什么有这条）**：用户 2026-12-05 裁决「大量使用主代理执行导大量资源浪费，简单调研都不使用子代理导致上下文爆炸，必须进行封堵」，纠正补充「加强封堵力度——glm5.4 这种大模型消耗是 flash 的几倍，使用子代理可以避免，还容易导致上下文爆炸」。Rule 126 已把调研列为默认派发，但零机器门、N/A 豁免无对账、轻量调研可拆成多个单点查询逃逸。本条把调研执行体档位与双阈值预算制度化为 PreToolUse 事中阻断 + 计划侧门 + 登记对账 + 事后审计四层；判例只作判别载体，机制零写死单一项目/域。

- **131.1 适用与判据（P0）**：调研/盘点/扫描类词命中即适用，开放词表见 `references/analysis-delegation.md` §10（项目侧声明、机制零写死词；S3 增补）；「简单调研」不豁免。主进程=大模型档——当前主进程跑 GLM-5.4 等高档模型，直做调研=数倍 flash 子代理消耗且大输出直灌挤占主上下文（宪法 §一/§二）。What=开放词表判调研 + 主进程档位判成本；Why=避免以「简单」为由绕过派发，把成本/上下文风险绑定到执行体档位而非任务主观难度。判据命令：`grep -nF '§10' skills/task-planner/references/critical-rules-part05.md` 命中（词表实参以 analysis-delegation.md §10 为准）。
- **131.2 双阈值预算口径（P0）**：scan（Grep/Glob/WebSearch/WebFetch）≤3、非白名单 Read≤10，同任务累计判、禁拆分规避。白名单=`task_plan.md`/`findings.md`/`progress.md`/`verification.md`/`knowledge-brief.md`/`user-session-log.md`/`plan-state.json`/`notepad-learnings.md`，及路径含 `/subagent-state/`、`/plans/`、`/.zcode/`、`/.research-budget-side/` 的文件，白名单读写不计入阈值。计数状态文件=`<plan-dir>/.research-budget-side/<sid>.json`，无活跃计划 fallback `/tmp/task-planner-research-budget-<sid>.json`。What=双阈值 + 白名单 + 累计状态三件套；Why=scan 控调用次数、Read 控灌入体量，两者互补，累计判堵「拆成多次小查询」的规避路径。判据命令：`grep -nF '.research-budget-side' skills/task-planner/references/critical-rules-part05.md` 命中状态文件与 fallback 形态。
- **131.3 豁免通道（P0）**：主进程直做唯一豁免=单点查询（路径已知、≤3 文件、单轮）；须写豁免标志 `<plan-dir>/.research-budget-side/<sid>.exempt`（含理由 ≥10 字）并在 findings 登记 `[research-budget:N/A]` + 理由，两者缺一即不豁免。禁无登记豁免；禁将大调研拆为多个单点查询规避——同任务累计判。What=标志文件 + findings 登记双锚 + 拆分禁用；Why=「派没派、为何不派」须可机器对账（Rule 126.4 同构），防口述冒领。判据命令：`grep -nF '[research-budget:N/A]' skills/task-planner/references/critical-rules-part05.md` 命中登记格式。
- **131.4 机制面（P0）**：四层=①PreToolUse `check-research-budget.sh pretool` 超阈 exit 2 阻断（事中硬拦）②计划侧 B1（词命中 + 主进程 + 无豁免→rc1）③receipt B2 预算声明 + B3 `[research-budget:N/A]` 登记对账④`audit-context-bloat.sh` 事后审计恒 warn 不阻断、fail-open。档位 env `TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=enforce|warn|off` 默认 enforce。零新 config 键。What=四层封堵 + env 档位；Why=事后审计只能告警不能止损，必须有事中硬阻断，档位给轻量档 warn 留口但不默认放宽。判据命令：`grep -nF 'TASK_PLANNER_RESEARCH_BUDGET_ENFORCE' skills/task-planner/references/critical-rules-part05.md` 命中档位声明。
- **131.5 成本纪律（P0）**：调研执行体必须是低档模型子代理（`general-researcher`/`web-search-agent`），主进程只收 ≤10 行摘要 + ≥1 证据锚（Rule 126.1 回收口径）。引用 README_zh.md 项目定位「子代理优先、专业分工——专业的事交给专业的执行体：主上下文只做编排、路由与结论回收，执行与调研下沉到专业化子代理」（README_zh.md:14 / CLAUDE.md:11），与用户 2026-12-05 裁决原话要义「glm5.4 这种大模型消耗是 flash 的几倍，使用子代理可以避免；简单调研都不使用子代理导致上下文爆炸，必须封堵」一致。What=执行体档位 + 回收上限；Why=把成本与上下文压力从高档主进程转移到低档子代理，是本项目定位的直接落地。判据命令：`grep -nF '子代理优先、专业分工' README_zh.md` 命中项目定位行。
- **131.6 判例锚与通用面三问（P0）**：判例锚 sess_2dddfbb0（2026-12-05 主进程直做简单调研，101 次 GLM-5.4 请求、6.4MB 上下文）——只作判别载体，机制零写死单一项目/内容类型。通用面三问：①换项目/源类型成立（调研词表、白名单、阈值全为开放声明，项目侧只登记清单）②与 Rule 126 及 context-pressure 互认、零双口径（本条管主进程调研预算，context-pressure 管上下文节拍提示，正交分工）③部署位形态实测（薄壳/全量三态至少薄壳实测）。What=判例回归 + 三问自检；Why=防点状补丁把技能改造成只能解决单一问题（项目级铁律 §2.6），并保证与既有消费链互认。判据命令：`grep -c '通用面' skills/task-planner/references/critical-rules-part05.md` ≥1。
- **131.7 增补记录**：2026-12-05 task-research-budget-gate-20261205（用户裁决 #1 封堵 + #2 加强封堵力度并引入成本维度）；判别性验证=判例 sess_2dddfbb0 形态回放（主进程连续 scan≥4 → hook exit 2 + 计划门 B1 + 审计 WARN 三层命中）+ 白名单/子代理/豁免负例 + 部署位抽跑。

#### Rule 132 最小改动面方案优选门（方案对比卡，task-solution-card-gate-20261206）

- 132.1 **触发条件（P0）**：出现需要产出修复方案的决策点——用户纠正/缺陷报告/合理性质疑/逻辑漏洞等「存在问题」类事件登记（Rule 51.7 纠正回锚、task-discipline Rule 31 错误学习闭环、Rule 98 context-corrector 整理完成）之后、派发修复执行或改动任何产物/真源之前，必须先产出**方案对比卡**并以 findings 条目登记（`[correct:<id>]` 事件登记 + `[solution-card:<id>]` 卡片，id 对应）。无卡片禁动手修复。**生产者绑定**：Rule 51.7 纠正 R 行登记的同一轮次内必须同步登记 `[correct:<id>]`/`[solution-card:<id>]` findings 条目——纠正事件与卡片同源同批，禁只回锚 R 行不落卡（防门空转；CR R1 C-2）。
- 132.2 **卡片必填字段**：①≥2 个候选方案且至少分属两个不同层面（层面分类基准：约束/真源层=设定·规则·契约·配置；产物/实现层=稿件·代码·派生视图；流程/机制层=门·脚本·流程步骤；项目可按域扩展自声明，机制零内容写死）；②每候选一行 `- 候选N@<层面> | <方案> | 改动面=<度量> | 根因=<消除|压制> | 终态=<直达|偏离|持平> | 授权=<需用户|否>`，改动面必须带度量（文件数/行数/重写范围，禁「小/简单/轻微」类无度量词）；③`- verdict:` 选优裁决行——必须点名「根因=消除 × 改动面最小」的候选编号（如「选候选1」）；点名非最小候选时必须同时含用户裁决锚（uslog:#N）与可证伪理由（verdict 选优校验=机器门强制项，CR R1 C-1）。改动面度量取行内最大数字（文件/行数），跨层判定按族关键词包含匹配（层名含「约束/真源」=约束族、含「产物/实现」=产物族，不依赖精确层名字面——自声明兼容）。
- 132.3 **跨层歧义门**：候选跨「约束/真源层 vs 产物/实现层」且方向互斥、最优层候选涉用户裁决域（真源/设定/规范/保护区）时，必须呈报用户拍板并在 verdict 落 uslog 裁决锚（uslog:#N）后执行；用户已在原话给出方向裁决的，按裁决执行并在 verdict 标注裁决锚。禁自主选层。
- 132.4 **自我约束降级禁令**：目标卡「不做清单」或执行体自加的约束（如「不改 canon」「不改规范」）非用户一手裁决时，不得作为静默放弃某层面候选的理由——该层面候选仍必须入卡并标注「授权=需用户」。自我约束导致唯一候选=重写式大改动面方案而排除小改动面候选=本条违规（判例锚：sess_94d61a7d v5 全稿回炉 vs 初期物资一处修改）。
- 132.5 **流程机械不替代方案质量**：纠正协议机械步骤（偏差报告/版本 bump/旧产物作废头标/实测清单）照常执行，但不得视为方案对比的替代物；先走 132.1-132.4 定方案，再走流程机械。
- 132.6 **机器门**：`bash skills/task-planner/scripts/check-solution-card.sh <plan-dir>`——扫描 findings 中 `[correct:*]` 纠正/缺陷事件登记；存在事件时每个 id 必须有配套 `[solution-card:<id>]` 卡片：有效候选≥2（编号互异+改动面/根因/终态三字段齐备；授权=字段的机器面与全字段名目随 132.4 下一轮补齐——CR R2 复核边界）、层面≥2、改动面度量在（黑名单词子串拒绝）、verdict 行在且点名最小改动面×根因消除候选（选非最小须 uslog:#N 锚）；跨层（约束族×产物族）候选的 verdict 必须含 uslog:#N 裁决锚。违反=exit 1（FAIL）；findings 缺失=exit 2，接线按 fail-closed 处置。接线 check-complete 主门（SOLUTION-CARD）+ config/gate-schedule.tsv 声明；selftest-solution-card.sh 正负控制守护（T1-T15 含判例回放与 CR R1 全部探针负例）。
- 132.7 **通用性**：层面分类与改动面度量按项目自声明（数据驱动），本条不绑定任何内容域；sess_94d61a7d 判例仅作判别性验证载体（selftest fixture），禁把案例细节写进机制。

#### Rule 133 起效证明门（Effectiveness Gate，P0, 2026-12-06 task-effectiveness-gate-20261206；治理目标：根治「交付文档/指针齐全、VC 全 pass 即称完成，但真实执行链零消费、零起效」的虚假实现）

**建制（为什么有这条）**：用户 2026-12-06 #1 原话（判例会话 sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04 的 user-session-log.md）——「生成了一堆所谓的文档 实际 不在真正的创作过程起效…这种 虚假实现的情况…必须纠正」。该判例完成时点 VC 全 pass，但 `chain_integrity_check.py:628` 调用点不存在（`:547` 只有函数定义；`c4d00fb`/`be27ae5` 在 `3a539bb` 验收 accepted 之后才补挂）。本条把「交付物被真实执行链消费/起效」制度化为计划期判据 + 终验门；判例只作判别载体，机制零内容域写死（对齐 Rule 128–131 体例 `critical-rules-part05.md:217-259`：建制/分条/判据命令/通用面三问/增补记录）。

- **133.1 适用判据（开放词表，项目侧可扩展，P0）**：命中即适用——「机制/判据/门/技能/规范/门禁/门禁真源/挂接/判据文档」+「生效/起效/消费/调用点/主动面/被动面/加载链」组合词；生效声明词表 = `起效|生效|消费|调用点|主动面|加载链|被.*消费|[eE]ffectiveness|replay`。词表项目侧声明（对齐 Rule 131.1 开放词表），扩展载体 = `plan-state.json` 的 `scope_limits` 中 `category=生效声明词表` 的 `allow` 列表追加（结构见 `planctl.py:264` 的 `{"category": "", "allow": [], "deny": []}`）；机制零写死「basic-logic-gate/钓鱼/资源/创作」等内容词。非机制交付（纯一次性文档/数据）不适用，登记 `[effectiveness:N/A]` + 理由。What=开放词表判适用 + 项目侧 allow 扩展；Why=避免以内容域特化替代机制判定，同时给新场景留可审计扩展口。判据命令：`grep -nE '起效|生效|消费|调用点|主动面|加载链|被.*消费|[eE]ffectiveness|replay' skills/task-planner/references/critical-rules-part05.md` + `grep -nF '"scope_limits"' skills/task-planner/scripts/planctl.py`。
- **133.2 三要件（P0）**：凡 133.1 命中的交付，完成声称前须同时满足——①生效声明：`requirements[].text`/`goals[].verify`/`vcs[].criterion` 声明「交付由哪条执行链消费」（行为动词 + 消费面 path，禁「挂接 15 处」式纯指针）；②可回放命令：`vcs[].command` 含指向消费面的可执行命令（函数定义 + 调用点双命中，或 `--fixture` 回放），非仅 `rg -l` 计数/文档写入；③时点证据：`[effectiveness:replay]` 锚在 COMPLETE 前落盘（findings/progress），锚含消费面 `path:line` 与双向结果（判例形态 FAIL / 合规形态 PASS），锚须可解析（文件存在且行号在界，复用 `check-research-footing.sh:300-339` resolve_pathline 判据）。任一缺 = 不得翻 COMPLETE（把 `check-vc-nonvacuous.sh:14-22` 的「无检查力真空」升级为「有检查力但判错对象」）。What=声明/命令/时点三闸同时成立；Why=只有三件齐备才证明「被消费」，单指针或单回放记录均可由判例原样伪造通过。判据命令：`grep -nF '[effectiveness:replay]' skills/task-planner/references/critical-rules-part05.md` + `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（rc=0）。
- **133.3 不充分证据类（P0）**：以下六类**不构成**起效证据——①指针计数（判例 VC-2 式 `rg -l` 命中 N 文件，`verification.md:18`）；②纸面回放写入文档（VC-4 式「回放记录写入 verification.md」，`:20`）；③「不破坏现有链路 exit 0」（VC-5，`:21`）；④未授权 FAILOPEN（`gate-waivers.jsonl:1-30`，`authorized:false`）；⑤函数定义存在但无调用点（仅 `chain_integrity_check.py:547` 而无 `:628`）；⑥事后补挂（git 时序显示调用点晚于完成声称，`git log -6` 的 `c4d00fb`/`be27ae5` 在 `3a539bb` 之后）。命中任一类且无 133.2 三要件 = FAIL。What=六类反例显式枚举为判据；Why=这些形态在既有门下都是「真命令 + 全绿」，不点名即会被当作起效证据重演。判据命令：`grep -nF '不充分证据类' skills/task-planner/references/critical-rules-part05.md`（六类①②③④⑤⑥同段命中）+ `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（六类负例全命中 FAIL，rc=0）。
- **133.4 机器门判据命令形态（P0）**：门=`bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir> [--only E1|E2] [--warn|--enforce]`，扫描面=`goals[].verify`/`requirements[].text`/`vcs[].criterion`/`vcs[].command`/`vcs[].evidence` 五列（不扫纯计数列）；证据锚 `[effectiveness:replay] <消费面 path:line>; 判例形态 FAIL / 合规形态 PASS; <命令>`；豁免唯一通道=纯文档/一次性数据交付，须 `<plan-dir>/.research-budget-side/<sid>.exempt`（理由 ≥10 字）+ findings `[effectiveness:N/A]` 双锚，缺一即不豁免、禁拆大交付规避（对齐 Rule 131.3 累计判）。四层=①计划期生效声明 ②完成前 E1/E2 硬门 ③findings/progress 登记对账 ④收尾审计恒 warn；接线 `check-complete.sh` + `config/gate-schedule.tsv`（对齐 Rule 131.4 四层）。档位 env `TASK_PLANNER_EFFECTIVENESS_ENFORCE=enforce|warn|off` 默认 **enforce**（enforce=FAIL 阻断 COMPLETE、warn=FAIL 只告警、off=整门 SKIP 且 decisions 登记理由）；rc 0=PASS/SKIP、1=FAIL、2=输入错误（对齐 `check-research-footing.sh:28-30`）。`plan_tier ∈ {mini, l0-lite}` 或 `created_at < 2026-12-06`（上线日）整门 SKIP 并留痕，但含 133.1 机制交付声明的不 SKIP（防降档绕过）；零新 config.json 键。守护 `scripts/selftest-effectiveness.sh`（正负控制 + 判例回放）。What=门名/扫描面/豁免/档位/rc/守护全定；Why=条款必须能在 COMPLETE 前硬拦，档位与 SKIP 留可审计口但不默认放宽。判据命令：`grep -nF 'TASK_PLANNER_EFFECTIVENESS_ENFORCE' skills/task-planner/references/critical-rules-part05.md` + `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（rc=0）。接线面：enforce 档下门 rc=2 同样阻断终验（输入/环境异常不放行，warn/off 除外）。
- **133.5 判例锚与通用面三问（P0）**：判例锚 = 会话 `sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04`（StoryLab：27 处 md 挂接 + VC 全 pass + 30× FAILOPEN，完成时点 `chain_integrity_check.py:628` 零消费，二次令 `c4d00fb` 才补挂）——只作判别载体，机制零内容域写死。互认边界（对齐设计 §5 口径）：Rule 113 管格式面「产出形态与示例一致」、本条管「产出被执行链消费」，文档指针可 113 PASS 而 133 FAIL；Rule 115 管声明源→消费链的通用性登记，本条管交付物→真实执行链的起效证据，词表互认不重造；Rule 132 管纠正前方案优选，本条管改完是否真起效，不重复其门、不改其文件；`check-vc-nonvacuous.sh` 拦真空命令字面集（fail-open 边界不变），本条拦「有检查力但判错对象」，两门互补不互吞；Rule 84.3/84.5 正文不改，本条为其附加判据维度，133 FAIL 时即使全绿也不得翻 COMPLETE；Rule 131 只复用四层/豁免双锚/env 档位体例，不挂 F 通道（否决语义错配的复用）。通用面三问：①换项目/源类型成立（开放词表 + 通用 plan-state 列 + `path:line` 可解析锚，判例在 StoryLab、门落 task-planner 即跨项目实证；代码项目消费面=函数调用点、数据项目=pipeline step，三要件形态不变）②与既有消费链互认、零双口径（接 check-complete + gate-schedule，113/115/132/nonvacuous/84.x/131 分工如上）③部署位形态实测=实现期 VC（薄壳/全量三态至少薄壳抽跑，对齐 Rule 128.5），本条条款落地不代实测。What=判例回归 + 三问自检；Why=防点状补丁把技能改造成只能解决单一问题（项目级铁律 §2.6），并保证与既有门并行不冲突。判据命令：`grep -c 'sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04' skills/task-planner/references/critical-rules-part05.md` ≥1 + `grep -c '通用面' skills/task-planner/references/critical-rules-part05.md` ≥1。
- **133.6 增补记录**：2026-12-06 task-effectiveness-gate-20261206（用户 #1 原话「生成了一堆所谓的文档 实际 不在真正的创作过程起效…虚假实现…必须纠正」）；判别性验证=判例形态回放（VC-2 `rg -l` 计数 + 30× 未授权 FAILOPEN + 无 `:628` 调用点 → 门 FAIL）+ 合规形态（`:628` 调用点在位 + `[effectiveness:replay]` 锚可解析 → PASS）+ 三要件缺一负例（缺声明/缺回放/缺时点各一）+ 实现期部署位薄壳实测；配套 = 方案 B 层 VC「消费判据」文本增量，不作为实现主干；已否决 = 只写规则指针不加机器门（判例原样重演）、把起效判据塞进 `check-vc-nonvacuous.sh` 字面集（越其 fail-open 边界）、把起效门挂成调研门 F8（语义错配）。What=记录裁决与判别性验证；Why=使后续回归有可复现的正反例与已否决路径，避免重复提出。判据命令：`grep -nF '判别性验证' skills/task-planner/references/critical-rules-part05.md` + `grep -cE '^#### Rule 133' skills/task-planner/references/critical-rules-part05.md` = 1 + `bash skills/task-planner/scripts/run-selftests.sh --only effectiveness`（rc=0）。
