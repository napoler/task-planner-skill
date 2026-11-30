<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-spec-consumption-chain-20261126

- task_id: `task-spec-consumption-chain-20261126`
- 时间: created_at=2026-11-25T17:15:08Z / updated_at=2026-11-25T21:32:19Z

## Requirements
- 【双锚 user-session-log.md #1｜逐字】整个任务执行混乱 比如 sess_8ef5b202-3ff3-4946-b97e-40236e36bbd7 会话中 是一个混乱无比 比如 执行了任务小说创作完全不符合规范  一直乱执行  命名混乱 句子节奏混乱 完全抛弃了短剧的节奏  还有就是  之前提供给的母图参考对应关系完全不使用 ,也就是完全是混乱 没有任何可用性  说明当前的skill 执行任务完全不考虑规范skill已经其他已有的资源基本判别为乱改一通产出内容基本处于垃圾,我需要的是从技能层面 彻底解决这点  记住我要的是一个可以直接给出可用产出 而不是垃圾
- 【双锚 user-session-log.md #2｜逐字】StoryLab 配套接线：「只做技能层，StoryLab 不动」；验收重放：「不用，只做机制级验证」
- 【双锚 user-session-log.md #3｜逐字】（ExitPlanMode 结果）User has approved your plan.——按已批准方案（规范消费驱动链）执行，不重新设计；验收只做机制级。

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-01 | 十项根因缺口均有盘上证据；关键断链=规范基线不在 attest 四锚硬门内、创作模板无该锚、check-dispatch/check-complete 对 spec_baseline 零引用、B 组无规范消费 todo、粒度未填可 SKIPPED 绕过。 | plan-brief.md:21-34 |  |
| F-02 | 原话 #1 要求技能层彻底解决规范不消费并产出可用结果；#2 收窄为只做技能层/StoryLab 不动、只做机制级验证；#3 ExitPlanMode 批准。R 行逐条双锚 #N，禁止重设计。 | user-session-log.md:42-68 |  |
| F-03 | 冲突扫描 rc=1：11 个未提交文件均为他计划目录、3 个额外 worktree、4 个遗留 wt/*、36 个未完成任务；目标 worktree 干净且基点 86f805bd，判读=risk→隔离 worktree（主进程复核）。 | bash skills/task-planner/scripts/check-conflicts.sh（2026-11-25T17:25Z 实跑） |  |
| F-04 | 机器事实：planctl check 必须带具名检查项 vc-nonvacuous/rvc/audit/evidence；裸 check --plan-dir 会报 usage（rc2），已按四个具名门逐条实跑，见检查点证据行。 | planctl.py:2761（check 子命令 name 为必填 choices） |  |
| F-05 | 产出示例权威实物：§1 实物清单、§2 字段级对照、§4 C1-C8 审查命令与真实输出（C6 手改 MD 勾选必须 FAIL）；本计划 5 条 output_examples 按同形态登记，先实物后条款。 | examples/json-template-upgrade/review.md:1-73 |  |
| F-06 | 复核修复：check-spec-baseline.sh 在 mktemp/trap 后预创建 6 个空工作 TSV；现场负例早失败后 while done < TSV 不再吐 No such file or directory 噪声；bash -n PASS，空夹具 rc=1 且 stderr 仅 4 行规范行 | tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh:60-62（2026-11-26 实跑） |  |
| F-SPEC-SCAN | [spec-scan] n=30 must=5 ref=25 at=2026-11-25T19:37:06Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 规范基线必须与需求原文同级一等公民：init 注入+扫描→CLI 登记→attest 拒锁→B19→spec-brief 派发→终验逐条核验 — plan-brief.md:3,39-46（ExitPlanMode 批准原文要点）
- P3 中段结论：S5 init 锚C注入（非mini档前后零diff，MK4守住）/档位单一化（显式模板不被轻量档吞）；S6 tier反向错配硬错+项目级模板白名单（general恒合法，MK3守住）；S7 粒度门 JSON原生计划违规化（legacy逐字保留，真计划零扰动） — subagent-state/07-init-s5.md;08-tiers-s6.md;09-granularity-s7.md
- P4 关键取舍：SPEC 段放 recover() 必保清单 printf 区 Git基线行之后（mustkeep TSV 面不动，保 git-baseline mk_collect 与 selftest T14a/T15b 契约）；SPEC-GATE 无 warn 档=84.15 文本机器化；B19 mini 不裁剪 — subagent-state/13-wiring-s11.md;14-wiring-s11b.md;15-b19-s12.md;16-recovery-s13.md
- Verifier 反证坐实回归面：selftest-git-baseline T5e/f/h/i 被 [spec-gate] FAILED 阻断=新 fail-closed 门对 legacy 无 verification.md 夹具的兼容缺口；全量 fresh 111 脚本 FAIL=14 同根因族（legacy 夹具被新门拦+pin 断言旧门链文本）。修复定向=zero-SPEC --final SKIP 语义+夹具/断言升级，禁弱化门本体 — tmp/spec-chain-final-regression.out + subagent-state/24-verifier.md
- 十项根因缺口均有盘上证据；关键断链=规范基线不在 attest 四锚硬门内、创作模板无该锚、check-dispatch/check-complete 对 spec_baseline 零引用、B 组无规范消费 todo、粒度未填可 SKIPPED 绕过。 — plan-brief.md:21-34
- 原话 #1 要求技能层彻底解决规范不消费并产出可用结果；#2 收窄为只做技能层/StoryLab 不动、只做机制级验证；#3 ExitPlanMode 批准。R 行逐条双锚 #N，禁止重设计。 — user-session-log.md:42-68
- 冲突扫描 rc=1：11 个未提交文件均为他计划目录、3 个额外 worktree、4 个遗留 wt/*、36 个未完成任务；目标 worktree 干净且基点 86f805bd，判读=risk→隔离 worktree（主进程复核）。 — bash skills/task-planner/scripts/check-conflicts.sh（2026-11-25T17:25Z 实跑）
- 机器事实：planctl check 必须带具名检查项 vc-nonvacuous/rvc/audit/evidence；裸 check --plan-dir 会报 usage（rc2），已按四个具名门逐条实跑，见检查点证据行。 — planctl.py:2761（check 子命令 name 为必填 choices）
- 产出示例权威实物：§1 实物清单、§2 字段级对照、§4 C1-C8 审查命令与真实输出（C6 手改 MD 勾选必须 FAIL）；本计划 5 条 output_examples 按同形态登记，先实物后条款。 — examples/json-template-upgrade/review.md:1-73
- 复核修复：check-spec-baseline.sh 在 mktemp/trap 后预创建 6 个空工作 TSV；现场负例早失败后 while done < TSV 不再吐 No such file or directory 噪声；bash -n PASS，空夹具 rc=1 且 stderr 仅 4 行规范行 — tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh:60-62（2026-11-26 实跑）
- [spec-scan] n=30 must=5 ref=25 at=2026-11-25T19:37:06Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| [intent-switch] 旧=task-tier-deadzone-fix-20261125（他会话所有，4/4 Phase complete）新=task-spec-consumption-chain-20261126 触发=原话#1 判定=D 确认=ExitPlanMode批准 时间=2026-11-25T17:25:37Z | user-session-log.md #1/#3；旧任务已完成且属另一会话，本任务按新意图独立立项，不继承其执行态 |
| enforce 为默认；--skip-spec-gate 须交付披露 | 对齐 --skip-goal-check/--skip-template-check 先例；逃生口不得静默使用（plan-brief.md §3 组3） |
| plan-writer 仅改 prompt 正文，不动 model/frontmatter | frontmatter 为模型路由 truth source；宪法 §六保护区要求显式授权（plan-brief.md §3 组6） |
| 模板只改 5 个 JSON（mini-lite/longform-continuity/writing/script-dev/storyboard），31 个 MD variant 不动 | render 自动出块；MD variant 为教学视图，避免双源漂移（plan-brief.md §3 组2） |
| 不做派发前拦截、不新增 hook、不改 cli/config.json | 用户 2026-11-23 裁决（user-session-log.md:49 + plan-brief.md §3 约束） |
| 验收只做机制级验证，不做 StoryLab 剧集重放 | user-session-log.md:56 原话裁决；StoryLab 仅只读 dry-run 取证（plan-brief.md §3 验证 5） |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- /mnt/data/dev/task-planner-skill/examples/json-template-upgrade/review.md（产出示例权威实物）；skills/task-planner/scripts/planctl.py:2679-2762（CLI 写入面）

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
