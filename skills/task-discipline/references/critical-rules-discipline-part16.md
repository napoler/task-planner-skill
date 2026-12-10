# task-discipline 规则 分卷 16（索引见 references/critical-rules-discipline.md）

> 本文件由 S92 切分拆出（S92 单文件 ≤30,000B 硬门，2026-12-10 task-skillfix-p0-20261210）；条文逐字搬运，零删改；原路径保留索引/stub。
> 简介：Rule 125/127/129/132/133（回合收尾纪律、收尾同步清理、git-baseline 簿记出口、最小改动面方案优选、skill 平铺顶层）。
> 触发：查阅上述规则原文、判定回合收尾/同步清理/簿记出口/方案对比卡/skill 目录平铺时；关键词：discipline part16 Rule125 Rule127 Rule129 Rule132 Rule133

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

<!-- migrated from task-planner/references/critical-rules-part06.md -->

#### Rule 125 回合收尾纪律（P0, 2026-12-03 task-stop-causes-20261203；治理目标：根治「回合以“接下来/下一步”文字收尾——宣布下一步被当成回合交付物」）

**建制**：回合边界=一条不带工具调用的助手消息（平台机制）；Next Step 以散文渲染 + 每步“留痕→汇报”要求不断制造合法收尾点（判例 sess_9c5898ff：回合最后一条为「接下来我在 worktree 里直接实现……」，无工具调用，用户追问“为什么没有完成任务就停止了呢？”）。

- **125.1 收尾三合法**：回合最后一条消息只能是 ①工具调用 ②终态（COMPLETE/PARTIAL/BLOCKED）③真 G1-G4 提问（[ask-user]）；禁止以“接下来/下一步/我将……”文字收尾。
- **125.2 执行载体**：task_plan.md 顶部 `▶ 现在做（未执行不得结束回合）` 行（render 自动生成）是收尾前必执行项；未达终态而收尾=违规。
- **125.3 计划模式例外**：计划模式下需写入而未获批时，唯一合法收尾=调用 ExitPlanMode（附计划摘要）；禁止文字宣布“接下来我会实现”。
- **125.4 机器锚**：薄壳 SKILL.md DELIVERY_BLOCK 第 5 条 + `selftest-next-step.sh` 断言部署位薄壳含字面锚「回合收尾纪律」。

<!-- migrated from task-planner/references/critical-rules-part06.md -->

#### Rule 127 收尾同步清理（Sync Cleanup，P0, 2026-12-04 task-posttask-cleanup-20261204；治理目标：根治「方案切换后旧口径残留仍在 Agent 可读面，任务垃圾无人盘点，口头对齐冒领完成」）

**建制（为什么有这条）**：用户 2026-12-04 指出方向已全面转向 Python+JSON，但旧方案文档残留仍被执行期选用，且此前要求的对齐未生效；同时要求每次任务结束清理非可用内容、确保产出纯粹。Rule 124 只收敛冗余、Rule 100.6 只管 trash，缺「声明旧方案关键词→机器扫描→处置登记→收尾复验」的闭环。本条把执行期当轮处置与收尾期兜底复验制度化，判废只 mv trash/、不物理删受管文件、不动 git。

- **127.1 执行期触发（P0）**：方案切换决策落盘当轮 `python3 <skill>/scripts/planctl.py add changes` 登记 `type=switch`（`object`=旧方案关键词、`basis`=新方案指针、`quote`=切换原话/理由、`action`=处置登记），当轮跑门①并处置；What=决策落盘与残留扫描同轮；Why=隔轮才扫会让旧口径继续被选用。
- **127.2 收尾期门链（P0）**：`check-complete.sh` 的 `cc-main-gates.sh` 在 TEMP-HYGIENE GATE 后接 SYNC-CLEANUP GATE（`check-sync-cleanup.sh --plan-dir`）；标准档 enforce，mini/L0-lite 轻量档 warn（DEC-4 豁免收窄：照跑不阻断）；`SYNC_CLEANUP_ENFORCE=off` 显式跳过，脚本缺失 fail-open 留痕。What=终验必经+档位收窄；Why=兜底防止执行期漏登记，轻量档不再整板块豁免。
- **127.3 判定面（P0）**：门①扫描 Agent 可读面=`skills/*/SKILL.md`、`skills/*/references/**`、`skills/*/templates/**`、根 `README*`/`AGENTS.md`/`CONTRIBUTING*`/`CLAUDE.md`、`docs/**`；豁免 `trash/`/`tmp/`/`plans/`/`examples/`/`.git/`/`node_modules/`。`action` 含 `resolved:`/`keep:` 即已处置——命中只列「已处置登记命中」不 FAIL；未登记命中即 FAIL 并给 `[next]`。What=面收窄+处置登记即放行；Why=避误报并保证「为何保留」可复核。
- **127.4 垃圾盘点（P0）**：门② `sweep-garbage.sh --plan-dir <目录> [--execute]` 默认 dry-run，产出 `<plan-dir>/sweep-report.json`；类目=tmp 超龄（env `SWEEP_MAX_AGE_DAYS` 默认 7）、受管临时后缀（复用 check-temp-hygiene 污染面）、会话状态残留（非活跃 sid 或超龄）、worktree 遗留（仅提示）、trash 审计（只报告）。What=五类盘点+结构化报告；Why=清单先可审查再处置，阈值由项目侧/env 声明。
- **127.5 处置边界（P0）**：受管判废 `mkdir -p trash/` + `mv`（重名 `.N`），tmp 内超龄 `--execute` 才 `rm`；不物理删受管文件、不动 git、不清空 trash、不改 `plan-state.json`。What=可逆处置；Why=判废须可回取（Rule 100.6）且不会误伤版本控制。
- **127.6 证据登记（P0）**：progress 写 `[sync-cleanup]`/`[sweep]` 行（PASS/FAIL/清单路径）；纯文档或只读任务登记 `SKIP:<理由>`，禁口头跳过。What=证据行+SKIP 显式；Why=「做了没有」须可机器对账（Rule 54/80）。
- **127.7 衔接与通用性（P0）**：复用既有 changes 七字段（零 schema 变更）、收尾清理表「同步」行、check-complete 门链与 Rule 100.6 trash；机制载体=`skills/sync-cleanup/`（SKILL.md + references/protocol.md + 双门脚本 + `examples/sync-cleanup-demo/review.md`），守护=`selftest-sync-cleanup.sh` + `selftest-sweep-garbage.sh`。换项目成立（关键词/阈值/路径皆项目侧声明）；零新 config 键。
- **127.8 增补记录**：2026-12-04 task-posttask-cleanup-20261204（DEC-1~5 用户裁决：卫星 skill 形态 / changes 显式声明 / 判废 mv trash / 豁免收窄 / 命名 sync-cleanup）；判别性验证=本仓真实旧口径残留回放（门①真实命中→登记 keep 后 PASS）+ C1–C8 审查命令。

<!-- migrated from task-planner/references/critical-rules-part07.md -->

#### Rule 129 git-baseline 簿记出口与 monotonic 权威源判定（Ledger Dispose，P0, 2026-12-05 task-gitbaseline-ledger-20261205；治理目标：根治「dispose 四态对执行期合法登记无出口——planctl 权威源簿记与 hook 快照在 diff --final 恒 unresolved，mini 档多轮登记后收尾形式不可达 PASS」；F9 判例=task-format-contract-spec-20261205 活体）

**建制**：F9 判例暴露 dispose 四态（retained/authorized/restored/fixed+volatile 窄口）对两类机器产物无出口：①planctl 权威源 `plan-state.json` 执行期登记（add/set 后的条目追加/字段更新）②hook 快照 `.compact-recovery.md`。retained 双条件死锁（evidence 须同时命中当前文件且含被删原文——被替换行不可能两全）、authorized 需 anchor-auth 固化双段证据、volatile 白名单不含权威源。本条=对称补齐 S29/I9 四视图豁免的残留面，防倒退语义零削弱。

- **129.1 hook 快照自动豁免（P0）**：`.compact-recovery.md` 纳入 `is_render_derived_auto_exempt` basename 白名单（hook 每 PreToolUse 更新=机器自动产物，与 render 四视图同性质；路径归属/scope 判别逻辑全复用）。判据命令：`grep -n '.compact-recovery.md' skills/task-planner/scripts/git-baseline.sh` 命中 auto_exempt case。
- **129.2 权威源 monotonic 自动判定（P0）**：`disposal_valid_for` 对 plan-state.json 特判——baseline blob vs 当前 jq 差集（递归收集带 id 对象+顶层键，`ledger_deleted_ids`）为空（纯新增/字段更新）→ 自动放行免 dispose；检测到删除 → 落入 dispose 重放，须**新态 `ledger`**（`--state ledger --evidence "id1,id2"`）双向校验：①点名 id 须真在差集内（防伪点名）②差集须被全覆盖（防漏点名绕过）；ledger 仅适用 plan-state.json，其余文件用既有四态。判据命令：`grep -n 'ledger_deleted_ids\|state_arg in retained|.*ledger' skills/task-planner/scripts/git-baseline.sh`。
- **129.3 防倒退语义零削弱（P0）**：diff --final 恒对 baseline 比对不变；mustkeep/越界文件/存量锚机制不变；scope 内文件不豁免；mustkeep_lost 时 ledger 点名不豁免 mustkeep 约束。通用面：换项目成立（任何 planctl 型 JSON 权威源的簿记防倒退通用规则=「条目只增不改 id 不删；删除须点名真删过」）。
- **129.4 判例回放（P0）**：守护=`scripts/selftest-gitbaseline-ledger.sh`（monotonic 自动放行正例/ledger 正例/伪点名/漏点名/域外文件/空 dispose 六负例+`.compact-recovery.md` 豁免锚+jq -r raw 输出锚）；判例数据=task-format-contract-spec-20261205 真实 plan-state.json（+542/-17 纯增改场景）。
- **129.5 增补记录**：2026-12-05 task-gitbaseline-ledger-20261205（用户裁决「1,2」确认 F9 修复+卫星契约扩展两线推进）；判别性验证=真实判例回放（unresolved 2→0，除任务自身交付面）+ 六负例自证 + 既有 selftest-git-baseline 回归。

<!-- migrated from task-planner/references/critical-rules-part08.md -->
#### Rule 132 最小改动面方案优选门（方案对比卡，task-solution-card-gate-20261206）

- 132.1 **触发条件（P0）**：出现需要产出修复方案的决策点——用户纠正/缺陷报告/合理性质疑/逻辑漏洞等「存在问题」类事件登记（Rule 51.7 纠正回锚、task-discipline Rule 31 错误学习闭环、Rule 98 context-corrector 整理完成）之后、派发修复执行或改动任何产物/真源之前，必须先产出**方案对比卡**并以 findings 条目登记（`[correct:<id>]` 事件登记 + `[solution-card:<id>]` 卡片，id 对应）。无卡片禁动手修复。**生产者绑定**：Rule 51.7 纠正 R 行登记的同一轮次内必须同步登记 `[correct:<id>]`/`[solution-card:<id>]` findings 条目——纠正事件与卡片同源同批，禁只回锚 R 行不落卡（防门空转；CR R1 C-2）。
- 132.2 **卡片必填字段**：①≥2 个候选方案且至少分属两个不同层面（层面分类基准：约束/真源层=设定·规则·契约·配置；产物/实现层=稿件·代码·派生视图；流程/机制层=门·脚本·流程步骤；项目可按域扩展自声明，机制零内容写死）；②每候选一行 `- 候选N@<层面> | <方案> | 改动面=<度量> | 根因=<消除|压制> | 终态=<直达|偏离|持平> | 授权=<需用户|否>`，改动面必须带度量（文件数/行数/重写范围，禁「小/简单/轻微」类无度量词）；③`- verdict:` 选优裁决行——必须点名「根因=消除 × 改动面最小」的候选编号（如「选候选1」）；点名非最小候选时必须同时含用户裁决锚（uslog:#N）与可证伪理由（verdict 选优校验=机器门强制项，CR R1 C-1）。改动面度量取行内最大数字（文件/行数），跨层判定按族关键词包含匹配（层名含「约束/真源」=约束族、含「产物/实现」=产物族，不依赖精确层名字面——自声明兼容）。
- 132.3 **跨层歧义门**：候选跨「约束/真源层 vs 产物/实现层」且方向互斥、最优层候选涉用户裁决域（真源/设定/规范/保护区）时，必须呈报用户拍板并在 verdict 落 uslog 裁决锚（uslog:#N）后执行；用户已在原话给出方向裁决的，按裁决执行并在 verdict 标注裁决锚。禁自主选层。
- 132.4 **自我约束降级禁令**：目标卡「不做清单」或执行体自加的约束（如「不改 canon」「不改规范」）非用户一手裁决时，不得作为静默放弃某层面候选的理由——该层面候选仍必须入卡并标注「授权=需用户」。自我约束导致唯一候选=重写式大改动面方案而排除小改动面候选=本条违规（判例锚：sess_94d61a7d v5 全稿回炉 vs 初期物资一处修改）。
- 132.5 **流程机械不替代方案质量**：纠正协议机械步骤（偏差报告/版本 bump/旧产物作废头标/实测清单）照常执行，但不得视为方案对比的替代物；先走 132.1-132.4 定方案，再走流程机械。
- 132.6 **机器门**：`bash skills/task-planner/scripts/check-solution-card.sh <plan-dir>`——扫描 findings 中 `[correct:*]` 纠正/缺陷事件登记；存在事件时每个 id 必须有配套 `[solution-card:<id>]` 卡片：有效候选≥2（编号互异+改动面/根因/终态三字段齐备；授权=字段的机器面与全字段名目随 132.4 下一轮补齐——CR R2 复核边界）、层面≥2、改动面度量在（黑名单词子串拒绝）、verdict 行在且点名最小改动面×根因消除候选（选非最小须 uslog:#N 锚）；跨层（约束族×产物族）候选的 verdict 必须含 uslog:#N 裁决锚。违反=exit 1（FAIL）；findings 缺失=exit 2，接线按 fail-closed 处置。接线 check-complete 主门（SOLUTION-CARD）+ config/gate-schedule.tsv 声明；selftest-solution-card.sh 正负控制守护（T1-T15 含判例回放与 CR R1 全部探针负例）。
- 132.7 **通用性**：层面分类与改动面度量按项目自声明（数据驱动），本条不绑定任何内容域；sess_94d61a7d 判例仅作判别性验证载体（selftest fixture），禁把案例细节写进机制。


### 133 skill 平铺顶层与禁止二级分类目录纪律（P0 — 2026-12-09 skill-layout，目标：根治「同类 skill 被人为分成顶层与二级分类目录两处，身份判定/路径计算/安装链路都得为这层区分买单」——用户原话「同样是 skill 完全没有区分，区分只会引入错误，也对后期安装带来错误」）

- 133.1 **平铺铁律**：本仓一切 skill 一律平铺于 `skills/<name>/SKILL.md`（一级），禁止在 `skills/` 下新建任何"二级 skill 分类目录"（如原 `task-planner/review-library/`）。新增 skill 直接建 `skills/<name>/`；分类需求（如 review 类）用 frontmatter name/description/kind 表达，不靠目录层级。
- 133.2 **Why（区分的代价，实证）**：①部署形态错位——源码在二级、部署位在顶层，5 宿主位曾需 55 个回指软链弥合；②连串补丁——身份规则每次变动都要级联改 N 份 SKILL.md + registry + 门（判例 4c722b53/348c5c5f/c802d8a3）；③路径脆弱——二级相对路径 `../../references/` 平铺即失效。取消区分本身，而非继续打补丁。
- 133.3 **判定式**：`find skills -mindepth 3 -name SKILL.md` 必须零命中（task-planner 自身 `references/`、`scripts/` 等非 skill 子目录不含 SKILL.md）；`config/step-baseline-registry.tsv` 的 `src_path` 列恒为 `-`（默认 `<name>/SKILL.md` 即权威）；`lib/install-companion.sh` 与 `scripts/smart-merge-back.sh` 不得含池分发/软链特例。
- 133.4 **功能语义保留**：原"Rule 42.2 第④层通用质量审核兜底"是质量门机制（11 类顶层审查 skill），与目录位置无关，平铺后照常消费；本条只消除目录区分，不删审查语义。
- 133.5 **机器门（复用现有载体，不新建脚本）**：`scripts/selftest-review-library.sh` 改写为平铺守护（保留文件名与 selftest-registry.tsv 登记行）；`config/step-baseline-registry.tsv` 为白名单数据源；新增 skill 的位置违规由该门拦截。
- 133.6 **衔接**：Rule 42.2（四级检测第④层，功能语义不变）/120.2（载体契约路径改为 `skills/<name>/SKILL.md`）/41（自主消解）/99（跨项目授权）——既有条款原文除路径指向外零改动（Rule 36.5 纯增量）。
