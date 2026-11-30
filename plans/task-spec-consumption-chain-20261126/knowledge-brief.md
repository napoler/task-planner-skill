# Knowledge Brief — task-spec-consumption-chain-20261126（任务知识简略要点）

> 定位：执行期小模型的稳定知识底座——只读本文件即可获得本任务全部已对齐知识；计划期由计划期单写者按实际 Read 过的源产出，执行期持续回填。
> 纪律：§2 只登记已验证事实（带证据锚），未验证推测禁入；§3 按路径定位，禁凭记忆改文件；§5 与 task_plan.md S-unit 表输入列互链。

## §1 任务速览与核心概念

- 任务一句话：在工作树内把「规范基线」做成与「用户需求原文」同级的一等公民（init 注入+扫描→CLI 登记→attest 拒锁→B19→spec-brief 派发→终验逐条核验），使技能执行直接产出可用结果；standard 档 VC-1..VC-7 全过后合并回 master 并完成部署对账。
- 背景/动机：用户原话 #1 指出执行小说/短剧创作时不消费规范与母图参考、产出不可用；#2 收窄为只做技能层、StoryLab 不动、只做机制级验证；#3 已批准方案必须原样落地。

| 概念/术语 | 一句话解释 |
|-----------|-----------|
| 规范基线（Spec-Baseline） | plan-state.json 的 `spec_baseline[]`，与 requirements 同级的一等公民；MK 行=必保事实，SPEC 行=规范约束，SRC/NA 行=扫描候选与处置 |
| 驱动链 | init 注入+spec-scan → planctl 登记 → attest 前置门拒锁 → sync-todos B19 每轮在场 → spec-brief 生成派发块 → 终验核验表逐条核验 |
| 四槽 | 内容类计划必须齐备的命名/节奏/语言/参考对应；缺槽须显式 NA+理由 |
| 三值粒度 | S-unit 表的 `Nf/Nl/Nmin`，上限 2 文件/100 行/15 分钟（config.json step_max_*，本计划全部实填） |
| sidecar | `.spec-scan.json`/`.spec-baseline.json`/`.spec-final.json`，计划目录内证据文件；缺失按 fail-closed 处理 |
| worktree | 宪法 §十一要求的隔离开发区；本任务路径 `tmp/worktrees/task-spec-consumption-chain-20261126`，分支 `wt/task-spec-consumption-chain-20261126` |

## §2 已验证关键事实

| 事实 | 证据 file:line / URL | 影响（对本任务执行意味着什么） |
|------|---------------------|-------------------------------|
| 用户原话 #1 要求技能层彻底解决规范不消费、产出必须可用 | `plans/task-spec-consumption-chain-20261126/user-session-log.md:42-51` | R1 必须逐字双锚 #1，不可转译缩写成「提升质量」 |
| 用户原话 #2 裁决只做技能层、StoryLab 不动、只做机制级验证 | `user-session-log.md:53-60` | R2/R3 双锚；VC-6 检查 StoryLab git status 零变化，不做剧集重放 |
| ExitPlanMode 已批准（#3），不得重新设计 | `user-session-log.md:62-68`、`plan-brief.md:3,36-47` | 计划只落成合规文件；与盘上事实冲突写 open_questions |
| attest 目前只硬锁四锚（需求原文/R 行/R→VC/根源覆盖表），规范基线不在硬门内 | `plan-brief.md:23`（源 `skills/task-planner/scripts/attest-plan.sh:311-331`） | 组 3 在四锚后 shell-out 新门；MK1 登记四锚逻辑必须保留 |
| 创作模板普遍缺规范基线锚；派生模板缺锚仅 warn | `plan-brief.md:24`（源 `scripts/check-template-principles.sh:193,229`） | 只改 5 个 JSON 模板，31 个 MD variant 不动 |
| 默认 mini 档与 `init-session.sh` 的模板改写会产出错配计划 | `plan-brief.md:25-27`（源 `skills/task-planner/SKILL.md:52-53`、`scripts/init-session.sh:826-851,1216-1221`） | 组 2 档位单一化 + 反向错配硬错；内容类不自动降档 |
| check-dispatch/check-complete 对 spec_baseline 零引用，机制只认 MK 前缀 | `plan-brief.md:29`（源 `scripts/planctl.py:126,638-640,1274,1957`） | 新门必须纯文本可解析、MK 行为不变；不改 check-dispatch.sh |
| B1–B18 无规范消费 todo；粒度三值未填可 SKIPPED 绕过 | `plan-brief.md:30-31`（源 `scripts/sync-todos.sh:373-430,579`、`scripts/check-plan-dispatch.sh:301-303`） | 组 4 增 B19；本计划 27 条 S-unit 三值全实填作为正面样板 |
| 产出示例权威实物含 C1–C8 审查命令，C6 手改 MD 勾选必须 FAIL | `examples/json-template-upgrade/review.md:1-73`、`critical-rules.md:268-286`（Rule 113/113.10） | output_examples 5 条经 generator 生成；先展示实物后写条款 |
| 粒度上限=2 文件/100 行/15 分钟；deploy 需要 verify.sh 对账 | `skills/task-planner/config.json:510-513`、`AGENTS.md:86-90` | 拆 S-unit 时按上限；部署后 `TASK_PLANNER_ROOT=... lib/verify.sh` |
| 实现类任务必须 worktree 隔离并合并回 master | `/home/terry/.zcode/AGENTS.md §十一`、`AGENTS.md:95` | 目标 worktree 已建于 86f805bd；主仓受管文件禁写 |
| 冲突扫描实跑 rc=1（11 未提交文件属他计划、3 额外 worktree、4 遗留 wt/*、36 未完成任务），目标 worktree clean | `bash skills/task-planner/scripts/check-conflicts.sh /mnt/data/dev/task-planner-skill`（2026-11-25T17:25Z）；`git worktree list` | 判读 risk→隔离，主进程复核；不在主仓/其他 worktree 写入 |
| planctl check 的 name 是必填 choices（vc-nonvacuous/rvc/audit/evidence） | `skills/task-planner/scripts/planctl.py:2753-2762` | 裸 `check --plan-dir` 报 usage rc2；四个具名门逐条实跑留证据 |

## §3 关键文件锚点表

| 路径 | 行号 | ≤10 行摘要（该区段做什么） |
|------|------|---------------------------|
| `plans/task-spec-consumption-chain-20261126/plan-brief.md` | :21-34 | 十项根因缺口与盘上证据锚（唯一口径） |
| 同上 | :47-99 | 已批准方案的逐文件改动清单与验证/部署/不在范围 |
| 同上 | :101-141 | 实现规格 §4：数据模型/MD 视图/sidecar/门规格/CLI 规格/工程约束 |
| 同上 | :143-161 | Plan Writer 落盘要求 R1–R12 与边界 |
| `user-session-log.md` | :42-68 | #1 原话+#2 裁决+#3 批准，R 行双锚源 |
| `skills/task-planner/scripts/attest-plan.sh` | :311-331 | 四锚硬门现状；组 3 在其后接 SPEC 门 |
| `skills/task-planner/scripts/planctl.py` | :126,638-640,1957 | spec_baseline 现有字段/渲染表（门只读 MK） |
| 同上 | :2679-2762 | add/set/render/check 的 CLI 参数与检查项 choices |
| `skills/task-planner/scripts/init-session.sh` | :826-851,1216-1221 | JSON 模板注入与轻量档改写点 |
| `skills/task-planner/scripts/check-template-type.sh` | :20-40 | 白名单判定；general 恒合法 |
| `skills/task-planner/scripts/check-plan-dispatch.sh` | :280-303 | S-unit 时长/输入/三值门与 SKIPPED 绕过点 |
| `skills/task-planner/scripts/sync-todos.sh` | :373-430,579 | B1–B18 与裁剪表；B19 增量落点 |
| `skills/task-planner/templates/subagent_dispatch.md` | :106-117 | `{spec_baseline}` 派发块现状 |
| `skills/task-planner/references/critical-rules.md` | :268-286 | Rule 113 示例契约与 113.10 展示义务 |
| `examples/json-template-upgrade/review.md` | :1-73 | 产出示例实物与 C1–C8 审查命令 |
| `skills/task-planner/config.json` | :510-513 | step_max_files/lines/minutes 默认上限 |
| `AGENTS.md`（仓库根） | :86-90,95 | JSON 权威源、脚本规范、CLI 兼容、worktree 约定 |

## §4 易错点与禁止假设清单

1. 禁止改 StoryLab 任何文件；只允许只读 `spec-scan --dry-run` 与 `git status` 取证（user-session-log.md:55、plan-brief.md:99）。
2. 禁止手工 Edit/Write `task_plan.md`/`findings.md`/`progress.md`/`verification.md`；一律 planctl add/set 后 render（AGENTS.md:86）。
3. 禁止把「规范基线」只写成条款文本；必须有 CLI 登记、门控、B19、派发块、核验表五个消费点（plan-brief.md:39）。
4. 禁止复用 `check-dispatch.sh` 做派发前拦截、禁止新 hook、禁止改 `~/.zcode/cli/config.json`（plan-brief.md:46、AGENTS.md §六）。
5. 禁止留空粒度三值/时长；本计划 27 条 S-unit 均填 `Nf/Nl/Nmin` 与 `NNmin`，且不超 2f/100l/15min（config.json:510-513）。
6. 禁止自报 VC 总数或凭退出码放行格式声明；须对照 `output_examples` 逐条核验（Rule 113.4/113.6）。
7. 禁止在主仓或其他 worktree 写受管文件；合并前须目标 worktree 干净且主仓无重叠未提交变更（宪法 §十一）。
8. 事故会话 `sess_8ef5b202` 仍在运行，禁止触碰（plan-brief.md:99）。
- FMEA RPN>100 兜底指针：→ task_plan.md「📊 FMEA 预演」表 F1（门过严误伤存量计划，RPN=140）、F3（部署位与源仓不一致，RPN=120）。

## §5 S-unit 材料包索引

| S-unit ID | 应读本 brief 哪节 | 额外材料路径 |
|-----------|------------------|-------------|
| S1 | §2（冲突扫描/基线）+ §3（worktree 锚） | `/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/plan-brief.md`（§0/§3） |
| S2–S4 | §2（planctl/sidecar 事实）+ §3（CLI/JSON 模板锚） | `plan-brief.md`（§4.1-§4.5）+ `/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md` |
| S5–S10 | §2（默认档错配/模板缺锚）+ §3（init/type/dispatch 锚） | `plan-brief.md`（§2 缺口 3-6、§3 组2）+ `skills/task-planner/templates/json/` |
| S11–S13 | §2（四锚/无引用/B 组）+ §3（attest/sync-todos 锚） | `plan-brief.md`（§3 组3/组4、§4.3/§4.4/§4.7） |
| S14–S21 | §2（示例实物/产出契约）+ §3（dispatch/Rule 113 锚） | `examples/json-template-upgrade/review.md` + `plan-brief.md`（§3 组5/组6） |
| S22–S26 | §2（事故现场/粒度/示例）+ §3（config/review 锚） | `plan-brief.md`（§3 验证 1-6、§4.4/§4.8）+ `examples/json-template-upgrade/review.md` |
| S27 | §2（worktree 强制/冲突扫描）+ §3（AGENTS 锚） | `plan-brief.md`（§0/§3 部署）+ `/home/terry/.zcode/AGENTS.md` §十一 |

## §6 可用强化技能清单（Rule 59.3 — 执行前技能扫描）

| 技能名 | SKILL.md 绝对路径 | 匹配点 | 激活方式 |
|--------|------------------|--------|---------|
| task-planner | `/home/terry/.zcode/skills/task-planner/SKILL.md` | 本任务就是该技能的机制增强 | 子代理 prompt 挂载 / 主进程 Skill 调用 |
| verification-gate | `/home/terry/.zcode/skills/verification-gate/SKILL.md` | 终验核验表与 84.15/84.7 同步 | 子代理 prompt 挂载 / 主进程 Skill 调用 |
| task-discipline | `/home/terry/.zcode/skills/task-discipline/SKILL.md` | 106.7 条款同步与范围纪律 | 子代理 prompt 挂载 / 主进程 Skill 调用 |

## §7 项目知识库回链（终验后入库触发）

- 触发点：check-complete.sh exit 0 后。
- 入库命令：`bash scripts/kb-sync-from-plan.sh plans/task-spec-consumption-chain-20261126`。
- 精炼与索引按 `knowledge/README.md` 与 `knowledge/entry-template.md` 执行（本计划期不预建条目）。
