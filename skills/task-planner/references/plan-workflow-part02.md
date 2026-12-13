# 计划工作流细节 分卷 02（索引见 references/plan-workflow-details.md）

> 触发：查阅本卷工作流细节时；关键词：plan-workflow 细节

  4. [M] **回写计划**：Phase→`complete`+勾选+证据路径；**⚠️ 3-File 回填门控（19.2）**：翻转前 progress Phase 段已回填（Actions/Files/Test Results）+ findings 本 Phase 有实质增量，`bash <skill>/scripts/check-3file-gate.sh <plan-dir>` exit 0 才可翻转（信号优先级 ledger 语义证据 > mtime；纯实施 Phase 一行 `[implementation-only]` 声明计增量）；**V-N 校验（Rule 84.3/84.4）**：翻转前逐项执行 verification.md 当前 Phase 段的 V-N 验证命令（SOP→卫星 `verification-gate` Step 2），V-N 未全 PASS→禁止翻转；**多文件变更集（≥2 受管文件）翻转前先过 103.6 同步核对清单（清单全绿才可翻转，Rule 103.6）**；**Git 差异门（2026-11-24 task-session-regression-20261124）**：Phase 翻转前由 check-3file-gate 第 8 条件自动跑 Git 差异分析，unresolved>0 拒翻
  - **对齐必选步骤**：修改完成后强制对齐——任何受管文件修改完成后、Phase 翻转 complete 前必须执行对齐核查，逐项核对关联面四族+部署位+引用面（字面/引用/部署镜像/断言面）同步完整性，清单全绿才可翻转，杜绝部分改部分丢弃（机器门=check-complete.sh ALIGN-ANCHOR GATE；mini 档豁免）
  4.5 [M] **提交工作产物（Rule 27 / git-rework-guard）**：实现类 Phase 翻转 complete 前用 `bash <skill>/scripts/plan-commit.sh <plan-dir> --label <phase-N|S-unit>` 提交本 Phase 产物——该命令先 `python3 <skill>/scripts/planctl.py render` 再产生**真实 git 提交**（`wip(<task-id>): <label>`）并打 tag `task/<task-id>/<NNN>-<label>`（禁跨 Phase 攒批、禁 `git add -A` 盲扫；scope=计划目录+scope_files+显式 `--path`）；**单个 S-unit/大改动完成即 commit（不等整 Phase），让每个可回退点进版本历史**；**phase-done 提交门**：scope 内仍有未提交改动时 `planctl.py phase-done` 拒绝翻转（env `TASK_PLANNER_GIT_COMMIT_GATE`（enforce/warn/off，默认 enforce））；非 git 记行跳过；deferred/用户显式豁免须写入计划。**返工第一动作=Git 找回**：QC FAIL/方向错/需回退 → 先 `git log --oneline` 定位正确 commit + `git checkout <commit> -- <file>` 精确找回，禁凭记忆重做；方向彻底错→丢弃 wt/<task-id> 分支（不污染 master）；细则→`references/worktree-isolation.md` §4.5+§4.6；**方向根本错误且阈值命中（96.7/103.8b）→走 §4.6 弃旧开新**：评估归因+用户确认→提取有效数据(salvage-manifest)→从基线牵新 wt/<task-id>-rN→新计划 restarted_from 登记，旧计划 outcome=RESTARTED(非 CANCELLED)（细则→§4.6）；**检查点（2026-11-24 task-session-regression-20261124）**：单个 S-unit/Phase 产物提交后执行 `bash <skill>/scripts/git-baseline.sh checkpoint <plan-dir> --label <S-unit 或 Phase id>`
  5. [M] **同步 Todo+索引（S2/S4）**：todo→completed；`bash scripts/sync-todos.sh --index` 刷新 INDEX.md
  6. [A] **[DRIFT CHECK]** 派发 `drift-checker` 偏移检查（载体 Rule 61/64，详见卫星 `task-drift-guard`）；触发：Phase complete 后或连续调用/切模块前需做偏移检查时；关键词：漂移检查 drift-checker ALIGNED BLOCKED。✅ALIGNED→继续；⚠️DRIFT→记 progress 警觉继续（「警觉 vs 返工」拿不准→decision-arbiter 裁决）；🔴BLOCKED→STOP 报告用户等决策。触发时机=Phase complete 后立即/连续 ≥3 次工具调用/切换文件模块前/用户新指令时（先过「用户新指令处理」判定）；留痕三件套（检查点+`ledger-append.sh drift_check`+Drift Log 行）缺一=未执行
     drift-checker=执行偏移/目标漂移的安全网（Rule 61/64），**非意图切换发起器**——用户新指令的意图变更走上方快速判定卡判定归属，偏移检查只在判定归属当前计划后才派发。
  → Drift Check 执行选项细则（按需加载）→ 详见 references/plan-workflow-details.md §drift-check-options；触发：Phase complete 后派发 drift-checker、处理 ALIGNED/DRIFT/BLOCKED 结论时；关键词：drift-checker 偏移 ALIGNED BLOCKED 留痕
- [ ] [A] **Code Review Gate**（仅 `code_review: required`）：全部 Phase complete 后、终验交付前触发；轻 diff（代码 ≤3 文件且合计 ≤50 行）单轮轻量审查，重 diff 全量多轮；`Skill("code-quality-review")` 输出 APPROVED 才可进入终验交付；CHANGES_REQUESTED→追加 fix-phase 回执行循环；CR 分歧（Rule 69.1 T6）→decision-arbiter

- [ ] [M] **终验交付 — 机械子动作**：跑终验门脚本/合并回/提交核验/Read 产出/归档
  - **3-File Gate（19.5）/GIT-BASELINE GATE（2026-11-24 task-session-regression-20261124）**：check-complete.sh 内置校验 findings/progress 非 stub（缺失/stub→exit 1→STOP 回填禁交付），终验自动跑全量 Git 差异分析并核 sidecar（B9/B10 缺证或 B11 unresolved>0→exit 1→STOP 禁出 outcome）
  - **隔离任务合并回**：worktree 内全 VC 复验且无未提交变更→`bash <skill>/scripts/smart-merge-back.sh <worktree-path> [--deploy]`（M 合并前预演分析门默认 enforce：退出码 9-14 与 `--analyze-only`/`--rationale-file`/`--accept-risk`/`--test-cmd`、env `TASK_PLANNER_MERGE_ANALYSIS_ENFORCE` 见脚本头注释）→清理 worktree/分支→主仓 Read 复验（合约见 `references/worktree-isolation.md`）；触发：worktree 任务终验合并回主仓、清理分支或复验合并结果时；关键词：合并回 worktree merge 清理 复验
  → 终验机械子动作细则（按需加载）→ 详见 references/plan-workflow-details.md §final-verification-mechanical；触发：终验交付跑门脚本、合并回、归档或防倒退终检时；关键词：终验 机械门 合并 归档 防倒退
  - **防倒退终检（Rule 111/106.8）**：交付/合并前执行 `🛡 防倒退终检`，对照 `📦 进度产出基线` 逐项判定净效果≥0，禁拆东墙补西墙
  - **检索排除清单（Rule 112）**：检索前先读 `RETRIEVAL_EXCLUDE.md` 按条件排除，避免临时/资料文件淹没会话
  - **计划归档（Rule 81.1）**：check-complete exit 0 后运行 `bash scripts/archive-plan.sh <task-id>` 将完成任务目录移入 plans/archive/——target 已存在=幂等报 `ALREADY_ARCHIVED` 视为通过；守卫拒绝（active 指针 / .session-owner 活跃 / Status 未全 complete，fail-closed）→ 保持原位并登记拒绝理由，禁止强移。Why：「在途在根、历史在 archive/」是 plans/ 存量唯一健康形态，防无限堆积致索引失真（task-v170；详见 `../../plan-resume/references/critical-rules-resume.md` Rule 81）；触发：终验交付后归档完成计划或处理归档守卫拒绝时；关键词：归档 archive Rule81 守卫 plans

- [ ] [A] **终验交付 — 智能子动作**：VC 复验判定、质量门控与委派率核查、outcome 判定
  - **终验强制对齐**：终验交付判定前必须执行对齐核查，核对本任务全部修改的关联面四族+部署位+引用面同步完整性，零丢弃才可判定 COMPLETE；机器门=check-complete.sh ALIGN-ANCHOR GATE enforce 缺锚阻断
  - **按卫星 `verification-gate` 终验 SOP 执行（Rule 84.5 Step 3）**：Read `verification.md`，逐条复验 VC（每条带证据路径+可执行命令）；统一入口 `bash <verification-gate>/scripts/run-verification.sh <plan-dir>` 自动执行 VC 命令并汇总 PASS/FAIL；触发：终验逐条复验 VC 或运行 verification-gate 统一入口时；关键词：终验 VC复验 verification-gate run-verification
  - **全文档收尾回读梳理（Rule 84.14，P0 迭代门）**：全部 Phase complete 后、outcome 判定前，主进程全量回读六文档体系（用户需求专档 #1→最新/task_plan Goal+R+VC/findings 全结论/knowledge-brief 沉淀/progress 动作线/verification 验收记录）做五维互洽检查（需求↔目标↔执行↔验证↔知识，每维问「有无偏移/遗漏/未利用」）；**mini/纯文档轻量档收窄（2026-11-24 task-perf-tiers）**：plan_tier=mini 或 L0 档的收尾回读只做 task_plan.md Goal+R+VC 与 verification.md VC 记录两文档，其余四文档按需 Read（有偏离迹象才读）；触发：收尾回读按需补读其余四文档时；关键词：收尾回读 按需Read 六文档。五维互洽中"知识"维仅在本 Phase 有 research 采集时核对。标准档/涉及代码/多模块任务仍全量六文档，不变。**「知识」维新增逐条核对（task-resource-utilization-20261123）**：Read progress.md「📚 必要知识储备使用记录」表，本 Phase 每条 research/findings 采集结论应有 knowledge_use 行且 purpose 非空；缺失/空 purpose=补录消费点或在 findings 标注「未消费 因__」后重回读，禁采集后无声丢弃；发现偏移→登记（task_plan「收尾回读梳理记录」区块+progress `[recall-final]` 行）→修复→再梳理；**收敛出口=连续一轮零新发现才可出 outcome**，迭代轮次不设上限（用户裁决「不要怕浪费资源」）；触发：outcome 判定前执行全文档收尾回读与五维互洽时；关键词：收尾回读 五维互洽 Rule84.14 outcome
  - **收尾对齐与清理**：交付前按 task_plan 模板「🧹 收尾对齐与清理」板块执行——①对齐口径 ②清理本任务新增无价值注释（保留契约注，判例归档 forensics）；**清理范围仅限会被 Agent 读进上下文的 Skill 说明 Markdown（SKILL.md/references/templates），代码文件（.py/.sh/.ts 等）里的注释属保护对象、禁止清理**（不进 Agent 上下文、便于后期理解）；执行在 outcome 判定与合并回之前；证据落 progress `[align-final]`/`[cleanup-final]` 行；mini/L0-lite 档豁免。
  - **双轮质检与同步完整性终验衔接（Rule 103）**：终验前核对本计划各多文件变更集的同步核对清单全绿记录（103.6）；双轮质检细则→task-dispatch 卫星 Rule 103。
  - **质量门控统计（Rule 26）**：核查 Q1-Q6 触发与豁免登记；抽查 ≥3 条 Evidence（路径可 Read、结论可复现）；未处置违规按 Rule 26.3 降级 outcome，Q3→BLOCKED+STOP
  - **委派率统计（Rule 25，细则→task-dispatch）**：子代理执行 Phase 占比 < `config.json#delegation_rate_floor`（默认 0.7）或直做含白名单外理由→check-complete exit 1 回炉；**纯执行 S-unit 权重 0（P4，2026-10-22 用户授权）**：命中 L0-E 档（零仓库受管变更 ∧ 仅调用既有工具 ∧ 产物落 gitignore 区）的 S-unit **既不计入分子也不计入分母**——若计入分母会拉低委派率，方向与「机械操作免强制派子代理/免终验回炉」的豁免意图相反（审计判例 F9）；机器面=计划 Executor 行标 `L0-E`（或括注含「纯执行」）即识别，`check-delegation.sh stats` 已按此口径实现（分母扣减 + 该单元不判 violation + 整批皆纯执行时 rate=1.000 视为达标）
  - 交付结论 COMPLETE/PARTIAL/BLOCKED；**交付总结五要素**（Rule 48：全体指针绝对路径/可执行命令）按 `templates/delivery-summary.md` 输出
  - 交付总结模板：`templates/delivery-summary.md`（按需加载）→ 触发：终验交付生成交付总结时；关键词：delivery-summary 交付总结 五要素。  <!-- [2026-11-28 FIX-2 R2 补迁] -->
  - **挂起计划回切检查（intent-switch 回切）**：outcome 判定后、归档前，检查本计划 progress.md/Decisions 的 [intent-switch] 登记链（旧=<id>）与 plans/INDEX.md 待处理区——存在挂起计划则会话面输出【计划回切通告】询问是否切回：用户 yes=释放活跃指针→完成本计划归档/收尾提交→路由 Skill("plan-resume") 定向恢复该计划续推；no=登记保持挂起（[intent-switch] 追加 回切状态=no|保持挂起）。不自动切——切回也是目标变更，须用户显式确认，本回切门优先于 plan-resume 触发点③自主续推（本场景定向恢复须用户显式 yes）。多条挂起链按登记最近一条优先、逐条确认。（本检查须先于 [M] 机械子动作块的归档动作执行；归档置后）
  - 决策分级（Rule 72）/呈报四要素（Rule 70）/变更吸收三判（Rule 74）/编号列表规范（Rule 76）按卫星 `task-discipline` 全文执行
  → 终验智能子动作细则（按需加载）→ 详见 references/plan-workflow-details.md §final-verification-options；触发：终验做 VC 复验判定、质量门控、委派率核查或 outcome 判定时；关键词：终验 VC复验 质量门控 委派率 outcome

### 📄 产出落盘映射（3-File Pattern）

> 原则：**Context Window = RAM（易失），Filesystem = Disk（持久）**；恢复读序：task_plan（在哪/去哪）→ progress（做过什么）→ findings（已知什么）→ knowledge-brief（可复用什么）。

  → 产出落盘映射表细则（按需加载）→ 详见 references/plan-workflow-details.md §output-mapping-table；触发：需要确认某类产出应落盘到哪个计划文件或恢复读序时；关键词：落盘映射 产出 task_plan findings progress
| 调研蒸馏知识（可复用事实/锚点/易错点） | `knowledge-brief.md` §2/§3/§4（主进程单写者蒸馏，Rule 62.3 双落盘） | 22.5 复核时，Handoff 记双锚 `findings锚\|kb:§N` |

  → 读写矩阵细则（按需加载）→ 详见 references/plan-workflow-details.md §read-write-matrix；触发：确认主进程/子代理对计划四文件的读写权限边界时；关键词：读写矩阵 权限 主进程 子代理 四文件
### 合规检查清单（核心域，每 Phase 开始前逐项确认）

| # | 检查项 | 状态 |
|---|--------|------|
  → 合规检查清单 A 细则（按需加载）→ 详见 references/plan-workflow-details.md §compliance-table-a；触发：Phase 开始前逐项核对核心合规检查项 G1-G12 时；关键词：合规检查 清单 G1-G12 Phase 开始
<!-- [task-perf-default-mini 2026-11-24] What: G4 补 mini 档豁免口径；Why: 与 G9-G11 同款措辞，缺省 mini 后 drift-checker 派发豁免需可查 -->
| G4 | DRIFT CHECK 已派+留痕三件套齐（检查点/ledger drift_check/Drift Log 行；机器面=selftest-drift-check-subagent.sh + check-drift.sh，人工核查；mini 档豁免） | ☐ |
| G5 | 子代理结论已落 findings（含多模态转文字）；ledger 关键动作已追加 | ☐ |
| G6 | complete 前 `check-3file-gate.sh` exit 0（progress 回填+findings 增量，19.2）；Handoff verify_done 已勾（Read+回填双条件） | ☐ |
| G7 | 本 Phase 无未处置质量违规（Rule 26 Q1-Q6 或已豁免登记）；产物已 commit（Rule 27） | ☐ |
| G8 | 原生 Todo 已同步（S2）；用户新指令已过 D/A/B/C 判定（如有） | ☐ |
| G9 | 用户会话逐字记录自查（Rule 80，原 C56 并集承载）：每次用户发言已逐字落盘 user-session-log.md（80.1）；写入=append-only 历史条目零改写零删除零重排（80.2）；会话恢复先读专档再读 task_plan.md（80.4）；理解镜像已同号配对（80.7）；**决策前读取已过（80.8 五决策点：上抛裁决/反思门/交付双锚/派发双锚/周期对照，各读取动作有留痕或执行证据）**；（机器面=selftest-session-log.sh+check-complete SESSION-LOG GATE，记录内容人工核查；mini 档豁免） | ☐ |
| G10 | 计划完成后归档自查（Rule 81，原 C57 并集承载）：check-complete exit 0 后已执行 `bash scripts/archive-plan.sh <task-id>`（81.1，guard/ALREADY_ARCHIVED 幂等路径走通）；守卫拒绝（active 指针/活会话标记/Status 未全 complete，81.3）时保持原位不归档并登记拒绝理由，禁强移；归档后已重跑 `sync-todos.sh --index`（81.4）（机器面=selftest-archive-plan.sh+check-complete [ARCHIVE-GATE] warn，归档动作与拒绝登记人工核查；mini 档豁免） | ☐ |
| G11 | 修改完成后对齐核查：所有任务修改完成后已执行对齐核查——关联面四族（字面/引用/部署镜像/断言面）+部署位+引用面同步完整性逐项核对零丢弃，机器门=check-complete.sh ALIGN-ANCHOR GATE（enforce=缺锚阻断，mini 档豁免）；人工面=核对清单全绿 | ☐ |
<!-- [task-output-example-contract-20261125] What: 合规表增 G12 Rule 113 检查项；Why: 为 output_examples 契约提供每 Phase 可勾核的人机双验锚 -->
| G12 | 输出示例契约核对（Rule 113/113.10）：**先展示产出示例实物**（真实路径/可读代码块+占位模板+审查命令），再写条款；凡交付物声明输出格式（JSON/Markdown/表格/API 等）必须已有完整示例 + 同结构可复用模板，禁只写格式/仅标题 token；示例经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入并由 `python3 <skill>/scripts/planctl.py render` 派生；新计划锁定经 `[example-gate]` 校验（mini/L0 极简档至少 1 条） | ☐ |
> 非核心域合规项（派发/纪律/媒体/模板/调研/协同族）随规则迁至各卫星 `critical-rules-*.md` 全文（按需加载）→ 详见上方卫星路由表对应 `references/critical-rules-*.md`；触发：需查非核心域规则全文或判定规则归属卫星时；关键词：卫星规则 critical-rules 按需Read 归属

<!-- [task-perf-default-mini 2026-11-24] What: 汇总散落 mini 豁免为单一常置指针表；Why: 缺省 mini 后逐处翻规则成本高，冲突裁决以各门脚本为准 -->
> **mini 缺省档最小流程（2026-11-24 缺省 mini 后的常置口径）**：init 产物即 mini → 仍须过计划独立审计体（Rule 109.3 无豁免，2026-12-10）、免双轮质检复检体（103.7 豁免面）、免 drift-checker 派发（G4）、免归档（G10）、收尾回读两文档（Rule 84.14，L141）、基线 todo 裁 6 条（B2/B6/B7/B8/B15/B16，sync-todos）；运行 >15min 且命中步骤门（phase complete / findings/research 落盘 / delegations 非空任一），或无信号运行 >45min 硬兜底，由 hook 自动升级 standard（[tier-upgrade] 注入；两阈值 env 可调），升级后以上全部恢复标准档。无 hook 的工具位主进程按三时机自查升档（Phase 翻转/每 10 次工具调用/收尾回读，判据同 hook 双判据，命中即 set standard+render+登记+重 attest；tier-upgrade-check.sh 已随技能部署可手动跑）。散落豁免以此表为索引，冲突以各门脚本为准。

### 🔁 原生 Todo 同步（强制）

计划文档=唯一事实源，原生 Todo（`TodoWrite`/Task）=执行视图。五个强制同步时机：**S1** 计划创建后建映射→**S2** Phase 状态变更后紧邻同步→**S3** `[plan-sync]` hook 提醒立即回写→**S4** 会话结束前终态同步+`--index`→**S5** 用户新指令影响计划后先改计划再重映射。映射规则与响应协议详见 `references/todo-sync.md`；触发：执行 Todo 同步 S1-S5、处理 [plan-sync] 提醒或核对映射规则时；关键词：Todo同步 S1-S5 plan-sync 映射。S1 两组结构（任务组+基线组 B1-B18，Rule 106.5）详见 references/todo-sync.md；触发：创建/核对基线 Todo B1-B18 结构时；关键词：基线Todo B1-B18 结构；B9-B11 的完成以 `git-baseline.sh` 写入的 sidecar 证据为准，非 todo 勾选（2026-11-24 task-session-regression-20261124）；B14 = 根因/风险线索包已落盘 + 后续任务已登记（非修复类标 N/A + 证据）；B12/B13 归方案A/H3（SP/OS 技能到达 + Spec 路由命中），两组语义不重叠。B16 = 合并回主分支+合并后回归核验（merge --no-ff/worktree 清理/selftest 不增 FAIL），合并证据读 plan-state.json 的 isolation.merge_back。B17 = 口径对齐（交付前拉平触及的过期计数与冲突条款，冲突锚 grep 无新增命中，证据 `[align-final]`）；B18 = 垃圾清理（Skill 说明 Markdown 历史旁注清理；代码注释保护不清理，证据 `[cleanup-final]`）[2026-11-25 task-skill-deploy-fix A7]।

### 🆕 用户新指令处理（计划影响判定 — 强制）

> **两段式拆分判定（同「计划制作循环」P0 条款，单一口径）**：新指令进入实现/修复/优化路径时，在 ② 判定前先过两段式拆分判定。修复类（报错/改错/bug/回归/异常）与非修复类均分两阶段（D1' 分级全覆盖）：阶段一快修表层/产出可用结果→VC 复验通过后立即**合并回 master**、**不阻塞**下游；阶段二独立 task-id（`<A-id>-rc`）新 worktree 从底层根治/同族排雷，双向 tag `rootcause-followup:<B-id>` / `followup-of:<A-id>`。**修复类命中 L0/mini/trivial/L0-E 一律先升 L1 standard 复核再走两段式**。阶段二启动四要素（D5）：执行者=阶段一主进程；触发=阶段一合并回 master 完成且 VC 复验通过后同轮；命令=`git worktree add <项目根>/tmp/worktrees/<A-id>-rc -b wt/<A-id>-rc master`（`--base master`）；失败=仅 INDEX/tag 登记 `pending`（`followup-of:<A-id>`），不改阶段一 outcome、不回滚。

**新指令统一收口序列（强制，单入口定序）**：① 逐字落盘 user-session-log.md（80.1，含理解镜像 80.7）→ ①a 入站字面/语义筛查（同音错字/专有名词/语义合理性，逐字对照追加登记，唯一合理修正自主执行不问用户；歧义影响目标/范围才确认）→ 入站指令筛查细则（按需加载）→ 详见 references/plan-workflow-details.md §inbound-instruction-screen；触发：收到用户新指令需做字面/语义筛查或疑似误发预检时；关键词：入站筛查 误发 语义 预检 → ② D/A/B/C/E 判定（判定前先过 8.1.2 入站预检：疑似误发/项目定位明显错位 → 先分析偏移点并询问是否纠正，再判定；下表；A 类无影响=走 ①② 后登记一行即完成，③-⑤ 仅 B/C/D/E 适用；E 类目标切换先过确认门、用户 yes 后按 D 处置再进序列）→ ③ **指令理解迭代（Rule 28.2.2，执行前方向对齐）**：完成 3-4 轮理解迭代草稿（原始指令复述→模型理解[目标/范围/约束/不做什么]→模型思路与候选+歧义门控→大体执行方向，粗稿非定稿）并按模式处理。**goal/目标迭代（28.8）优先覆盖**：无论明确或歧义/多候选，**禁止**向用户提问/列选项请求确认/等待回复，直接按推荐项或可逆安全默认静默自决并留痕后继续（歧义仅内收敛+登记假设），同问禁复发（预算外硬门按 28.9② 登记待授权清单后继续，不停表；续推与授权到达按 28.9③-⑦）。**非 goal**：ask 模式展示供早纠偏，无实质歧义时不因本模块新增阻塞确认（提示可纠偏后继续），有歧义/多候选(典型3-4)时才按选项确认（28.3）；silent/44.3 自动通过/mini 缺省 silent 下不阻塞等待，收敛并留痕且歧义按推荐项与可逆安全默认自决→ ④ 计划文档同步（task_plan/progress/需求锚）→ ⑤ Todo S5 重映射 → ⑥ 触发修改轮时衔接 Rule 103.6 同步完整性审查 → ⑦ 用户明确授权/禁令/裁决 → authority-ledger 收录（Rule 80.9-80.13，逐字引文+--confirm-user，缺引文不收）。两义务一体执行、顺序不可倒置（记录先于转译，防转译覆盖原话）；禁拆散单做（漏序=缺口）。

**意图切换快速判定卡（新指令首动作，先于 A/B/C 细分）**：⓪ 前置预检（8.1.2）：指令任务类型/交付物与项目定位、当前任务域、最近原话三源比对——明显错位或疑似误发 → 先输出≤5 行分析（意图+偏移点）并询问是否纠正（澄清优先，86.4 三件套），确认后回落下方判定；无错位 → 直接进判定（[align-scan] 留痕）。提取新指令的「Goal/范围/交付物」三要素，与当前活跃计划 Goal 行及 user-session-log.md 最新原话比对——三要素均无交集 → 立即判 **D 类新任务边界**，按下方「意图切换执行清单」处置（禁吸收进当前计划）；含可判定换目标信号（新站点/域名/新对象词/宾语变更）→ **E 类**先确认再切换；有交集 → 回落 A/B/C 常规判定。

| 类 | 判定 | 强制动作 |
|----|------|----------|
| D 新任务边界 | 与当前计划 Goal/范围/交付物均无关联（Rule 8.1） | **开新计划** `plans/{new-task-id}/`（init 全流程）；旧计划原样保留（不标 superseded）；判定落 notepad+Decisions；禁混入当前计划 |
| A 无影响 | 闲聊/追问/与当前计划无关 | 正常执行，不改计划 |
| B 扩展 | 新需求/加范围/改交付物 | 先重规划（Rule 74 三判门+变更标注表）→ S5 同步 Todo→复述变更→再执行 |
| C 矛盾 | 与已确认计划/VC/用户先前决策冲突 | 停止写入：更新计划中被推翻部分（标 superseded）→同步 Todo→展示新旧对比获确认后执行；记录面按 Rule 98 触发面整理（`Skill("context-corrector")`，98.3 组织先于继续） |

  → 意图切换模板细则（按需加载）→ 详见 references/plan-workflow-details.md §intent-switch-templates；触发：判定 D/E 类意图切换、需要切换通告模板或回切检查时；关键词：意图切换 D类 E类 模板 回切

**判定顺序**：先 D 再 A/B/C（指令与目标有关联哪怕小→回退 A/B/C）；仅存在活跃计划时 D 类适用。B/C 变更前过 Rule 73.2 对齐三问+[align] 行，处理完再派 drift-checker。**稳定性铁律**：禁止"口头接受新指令、计划与 Todo 不动"。用户指出错误（Rule 31）→先 STOP 走 31.2 四维归因再修（完整闭环见 task-discipline Rule 31/32/33/74）。命中 Rule 98 触发面（用户否定 ∨ 自主前后文矛盾）→ 调用 `Skill("context-corrector")` 整理上下文与历史文档（记录面专职 SOP，98.3 组织先于继续）。

**目标切换判定（E 类，P0 铁律）**：用户指令命中以下任一**可判定**条件 = 目标切换 = **scope 扩张动作** → **禁止自行归类为 D/A/B/C 并执行**，必须先复述解读 + 等用户显式 yes（D1 门控）：① 指令含**新站点/域名/平台名词**，与当前活跃计划 Goal 的站点/域名词**零交集**（实体提取：Goal 行 + 指令中的域名/站点名/产品名）；② 指令含**指示词**（「其他」「另外」「换个」「别的」「新的」）+ **新对象词**，且该新对象词与当前计划 Goal **零交集**；③ 指令的**宾语**从当前计划 Goal 的宾语变为另一宾语（Goal 宾语 = 站点/产品/项目名）。处置：复述「我理解您的指令是 X（切换到 Y），对吗？」→ 等用户 yes → 才可按 D 类开新计划或 B 类扩范围。**禁止**在用户确认前新建计划目录、写 task_plan.md、清哨兵。**确认切换后的处置（Rule 94，2026-10-23）**：确认目标切换后按 Rule 94 任务专注性与计划隔离纪律处置——94.3 询问门可与本类确认合并为一次询问（新开计划隔离执行（推荐）/并入当前计划重规划/暂挂当前计划），同意拆分则按 94.4 隔离（旧计划封存待 plan-resume、新目标独立 init、跨计划禁交叉写入）；封存=挂起登记+删除旧计划 `.session-owner` 释放会话占用（回切 attest 口径同 D 类①），禁把新目标就地吸收进当前计划。Why: RCA 缺失环节 1——D5 歧义条款与 D/A/B/C 判定均为 LLM 行为门，机器不可判，含糊指令被宽泛归类后 agent 直接执行；本条给出**可判定的触发条件**（换站点/换目标域/新目标实体词），把「目标切换」从模糊判定中抽出为独立可判类别，在「新建计划」前强制停下确认。与宪法 §四 P0-1（用户说 A 做 A）和 §二（规划先行）绑定。

## inbound-instruction-screen（入口外迁细节）

<!-- What: 新指令收口序列与 Phase 锚面长表原文（从入口外迁）；Why: 入口只留步骤名+Rule 号+触发谓词，细则按需加载。 -->
> 触发：收到新指令需收口 / 进入 Phase 锚面时按需读取；关键词：新指令收口 Phase 锚面 Rule。

### 新指令统一收口序列（入口 L71 原文）

- 新指令统一收口序列：①逐字落盘 user-session-log.md+理解镜像 ②D/A/B/C/E 判定 ③指令理解迭代（28.2.2） ④文档同步 ⑤Todo S5 ⑥Rule 103.6 衔接 ⑦用户明确授权/禁令/裁决 → authority-ledger 收录（Rule 80.9-80.13，逐字引文+--confirm-user，缺引文不收） → §inbound-instruction-screen

### Phase 锚面（入口 L72 原文）

- Phase 锚面：Rule 25 委派检查点（使用点标注速查；task-dispatch 兜底）；变更类型判定（Rule 74 三判门）；上下文卫生（Rule 29）；3h 双轮质检（Rule 103）（103.6 同步核对清单；回写再核 103.6 同步核对清单）；[DRIFT CHECK] 派发 drift-checker（Rule 61/64，留痕三件套）；Code Review Gate（轻 diff 单轮·重 diff 多轮）；防倒退终检（Rule 111/106.8）；全文档收尾回读梳理（Rule 84.14）；收尾降复杂度精简（Rule 124 / lean-refine）；思考型工作委派（Rule 126：根因/方案/调研/提案/审查默认派子代理、Read-escort 伴飞；详见 references/analysis-delegation.md，触发：分析/调研/提案委派与子代理技能伴飞时；关键词：分析委派 Read-escort brainstorming）

