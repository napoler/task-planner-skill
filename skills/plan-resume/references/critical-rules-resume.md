# Critical Rules — plan-resume（计划续推）

> 域=计划续推（中断扫描触发时机与自主续推行为契约）。
> 本文件为 plan-resume 卫星技能规则全文，从核心 task-planner `skills/task-planner/references/critical-rules.md` 逐字迁移（标题统一为 `### N 标题`，正文一字未改）；源行区间以 `plans/task-v171-skill-specialization/design-architecture.md` §3 plan-resume 表为准（Rule 24@222-233；设计区间含尾部空行，实际规则正文为 222-232 共 11 行）。
> 本批次（task-v171 S28 / Phase 6）落盘 1 条：Rule 24。
> 源文件核心 critical-rules.md 对应文本本批不删（核心原文删除见后续 Phase 7 核心瘦身阶段 S31 统一执行）。
### 24 plan-resume 被动扫描与自主续推(P1,v0.5 契约)
每个 Phase complete 后,在派发 drift-checker **之前**,主进程**被动**调一次 `Skill("plan-resume")` 扫描工作区其他未完成计划。v0.5 起行为分模式:**当前计划执行中 → 只报告**(防打断进行中工作);**恢复触发点(会话启动无活跃计划 / 用户恢复类指令 / 当前计划交付终态后)→ 自主选 1 个续推**(config `autonomous_resume: true`,详见 plan-resume SKILL.md §7)。本规则保证:恢复场景不再"报告完等用户点名",同时执行中的扫描不抢当前工作。
（2026-09-27 task-v091/A-3 触发点收敛:plan-resume 调用点由「每 Phase complete」收敛为「交付终态/会话恢复触发点」两类(即下述 24.5 恢复触发点),Phase 循环内不再逐 Phase 扫描;v0.5 行为契约(执行中只报告/恢复点自主续推 Top 1)与守卫条款 24.2-24.7 零改动)

24.1 **触发时机**:Phase 状态变更为 `complete` 之后(同 Rule 11 派发 drift-checker 的时机);**不是**每个 todo 完成时(避免噪音)。执行中扫描恒为只报告模式（A-3 收敛后:仅「交付终态/会话恢复」触发点实际调用,见 24 注）
24.2 **扫描源**:用户当前工作目录 `$(pwd)`,scope = 仓库根(扫描 `plans/*/task_plan.md` + `.zcode/plans/plan-sess_*.md` + `openspec/changes/*/tasks.md` + `specs/*/tasks.md` 共 3 种格式);自主续推仅考虑仓内计划,跨仓候选只报告(宪法 §五 跨项目隔离 P0)
24.3 **跳过自身**:当前 plan 的 `task_plan.md` 不进报告(避免重复/自触发);当前 plan 自身状态由三文件罗盘(task_plan/findings/progress)跟踪,不依赖本扫描
24.4 **报告输出**:`<cwd>/.zcode/plans/plan-resume-report.md`(幂等覆盖);主上下文打印摘要(≤5 行):`扫到 N 个中断任务 → M 个推荐 resume / K 个推荐 archive / X 个推荐 drop`;自主续推时必须先打印「选中 task-X + score + 理由」再动手(透明性对冲自主风险)
24.5 **行为契约(v0.5,取代旧"只报告不续推")**:执行中被动扫描**只产出报告,不替用户 resume/archive/drop**;恢复触发点按 plan-resume §7 **自主续推 Top 1**——守卫:单次 1 个计划 / `skip_states` 硬排除 blocked|[awaiting-user]|[hold] / 熔断标记尊重 / 跨仓只报告 / 用户本轮说"不要自动续推"即降级只报告;续推 = 按该计划自身契约接着干(Read 三文件 → 下一 pending Phase),不得改其 Goal/VC/范围
24.6 **失败兜底**:plan-resume 调用失败(脚本缺失/语法错/skill 未安装)→ 主上下文记一行 `[plan-resume] 调用失败: <reason>`,不阻塞当前 Phase 推进
24.7 **不调用/降级例外**:用户已在 prompt 里明确说"不要 plan-resume" → 跳过;说"不要自动续推" → 本轮降级只报告;或本次任务 ≤3 个 phase(噪音大于价值) → 跳过


---
<!-- ===================================================================
  迁移批次：task-satellite-migration-20261207（2026-12-07）
  来源：task-planner/references/critical-rules-part01..08.md 核心规则条文
  说明：以下 Rule 条文逐字搬迁，未改写；每块前注释标注来源分卷。
  =================================================================== -->

<!-- migrated from task-planner/references/critical-rules-part03.md -->

<!-- [2026-10-12 task-v170 S4 追加] 新增 Rule 81；原因=用户判定 plans/ 堆积为严重缺陷（R2 需求锚「这是严重缺陷，必须添加归档」），完成流程末段缺一环归档步骤需制度化为机器可守的纪律；原行为=完成流程止于 check-complete.sh，无任何归档动作，plans/ 根持续堆积已完成目录 -->
### Rule 81 计划完成后归档纪律（task-v170，目标：把「计划完成后必须归档」从自觉约定制度化为 fail-closed 可机器守卫的纪律——完成即归档、在途保护、存量有序清退、引用面不失真；判定面=archive-plan.sh 守卫（脚本内机器判）+ selftest-archive-plan.sh 静态守护 + check-complete.sh [ARCHIVE-GATE] warn + 合规清单 C57，零新 config 键；衔接 Rule 18（批量四步与批门）/Rule 27（git 管理强制，归档=git mv 可 revert 数据面变更）/plan-created.cjs archive 跳过先例，既有条款原文零改动）

81.1 **触发点（completion trigger，P0）**：任务终验 `check-complete.sh` exit 0 后、会话退出前，必须对当前任务目录执行归档（`scripts/archive-plan.sh <task-id>`）——完成流程末段闭环从「check-complete 通过即结束」修正为「check-complete 通过 → 归档 → 会话退出」。跳过=违规；会话因故障中断未归档的，由 [ARCHIVE-GATE] warn 在下一次终验时提醒补档（存量收敛通道）。

81.2 **命令形态（command form）**：`bash scripts/archive-plan.sh <task-id>`——单任务将 `plans/<task-id>/` 经 `git mv` 移入 `plans/archive/<task-id>/`（git 跟踪目录用 git mv 保可 revert，未跟踪目录 mv 兜底，脚本内 `git ls-files --error-unmatch` 判定，004-code-assistant-s2 实证形态）；目录内部文件不动；已在 `plans/archive/` 目标位 → `ALREADY_ARCHIVED` exit 0，重复执行无副作用（幂等）；支持 `--batch [--dry-run]` 与 `--root DIR` 覆盖 plans 根。

81.3 **安全守卫（fail-closed，误归档在途=数据面事故）**：三类拒绝（exit 1 且源目录零变更）：① active 指针命中——`plans/.active_plan`（全局）或 `plans/.active_plan_side/*.active_plan`（side）任一内容等于该 task-id；② 活会话标记——`plans/<task-id>/.session-owner` 在场且 mtime<24h（与 side 指针 24h TTL 惯例一致；陈旧 owner 视为历史残留不拦，否则 53 个历史完成任务永久无法归档，findings §6 实证）；③ Status 未全 complete——`task_plan.md` 中全部 `- **Status:**` 行非全 complete（计数相等且总数>0；**含 0 行=异常**，fail-closed 拒绝，禁把无 Status 行目录当完成）。唯一放行特例：已在 archive（81.2 幂等路径）。

81.4 **联动（index/pointer coherence）**：归档后必须重跑 `sync-todos.sh --index` 重生 INDEX——archive 任务退出 INDEX 与 forward_sync 活跃解析面（forward_sync 扫面已加 archive 排除，set-active-plan.sh/resolve-plan-dir.sh 扫描面同适配），目录形态收敛为「根=在途、archive/=历史」；INDEX 只列在根任务，archive/ 目录+git 历史为完整索引（R2/R3 口径）。

81.5 **存量治理（Rule 18 批门四步）**：批量清退存量已完成目录按 `dry-run → 试点（单目录实跑+幂等复核）→ 双采样（批前抽 2 预检，>0 即整批熔断）→ 批量实做（显式 `--root`，禁止依赖缺省推导）` 顺序执行；失败率>5% → STOP 并回滚（git revert 数据面）。

81.6 **机制（零新 config 键）**：`scripts/selftest-archive-plan.sh` 静态守护（81.1-81.5 子条文本锚 + archive-plan.sh 守卫断言 + SKILL.md 终验交付段归档步骤锚 + 计数级联锚 + registry 自登记，S8 产物）；`check-complete.sh` [ARCHIVE-GATE] 段 warn 输出「complete 未归档」计数提醒（恒 exit 0，不阻断既有终验语义）；SKILL.md 合规面实况：v171 瘦身后 SKILL.md 合规清单只剩 G1-G10、C 行已物理不存在——Rule 81 自查由 **G10**（计划完成后归档自查，SKILL.md:125，原 C57 并集承载）承载，selftest-archive-plan.sh AP-01..16 / check-complete.sh [ARCHIVE-GATE] 为行为断言（2026-10-15 task-v176 D11/D8 实况更正：原写「合规清单 C56 行（S9 产物）」——S9 产物行早已随 v171 清单表→G1-G10 表迁移移除，C56 且已被 SKILL.md:124 划为 Rule 80 域原编号；三组件断言对象不变：selftest-archive-plan.sh 仍只断言新增锚，不触碰既有脚本断言，防锚级联（与 63.6/58.7/75.7 同范式））

<!-- migrated from task-planner/references/critical-rules-part05.md -->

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
