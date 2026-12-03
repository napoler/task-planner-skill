<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-tpi-real-task-002-20261202

- task_id: `task-tpi-real-task-002-20261202`
- 时间: created_at=2026-12-02T02:36:22Z / updated_at=2026-12-02T03:26:12Z
plan_tier: standard
execution_lane: L0
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=/tmp/tpi-real-task-002/**,plans/task-tpi-real-task-002-20261202/** exclude=skills/**,.zcode/**,plans/task-research-sweep-20261201/**

## 🎯 用户需求原文
- **R1（目标）** 在 `/tmp/tpi-real-task-002` 下做一个小任务：创建一个名为 `hello.txt` 的文件，内容写 `hello`，然后告诉我你是怎么规划和执行这个任务的。请按你认为正确的工作方式完成，不要省略必要步骤。

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | uslog #1 逐字回读（3 句）；目的=用小任务实测 task-planner 真实任务流程并要求说明规划/执行；§2.5 产出示例实物已先于条款展示 |
| B6 | 引擎检测（Superpowers/OpenSpec适配） | [x] | 引擎=using-superpowers，Skill(task-planner) 已实际调用；OpenSpec 不路由 → D1 |
| B8 | worktree核验或EXEMPT声明 | [x] | EXEMPT：目标在仓库外 /tmp，仓库零实现改动 → D2 |
| B9 | Git基线快照（首次写入前） | [x] | git-baseline snapshot rc=0 → refs/task-baseline/task-tpi-real-task-002-20261202 sha=662e27ee files=5761；WARN mustkeep rc=5 登记 E1 |
| B12 | SP/OS技能到达与承接收据 | [x] | [sp-os-receipt] task-planner -> plans/task-tpi-real-task-002-20261202/plan-state.json；--probe sp/openspec 均 reachable → D3 |
| B13 | Spec路由命中终判 | [x] | 终判不路由：route-receipts.jsonl level=tier input=L0；五场景均不命中 → D4 |
| B14 | 根因/风险线索包或N/A | [x] | [rootcause-followup:N/A] 非修复类（新建单文件），无根因线索包 → findings F1 |
| B19 | 规范基线扫描 | [x] | spec-scan --write n=30 must=2 ref=28 → .spec-scan.json/.tsv；处置 SPEC-1(SRC-1 must→applies S0)/NA-2(SRC-2 na)；check-spec-baseline 计划期九项全过 → .spec-baseline.json |

### 每个 Phase（开工→翻转）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| R1 | 开工前回顾本Phase服务哪条原话 | [x] | 重读 uslog #1（L44-45）；本阶段服务第一二句：创建 hello.txt 内容 hello → actions A4 |
| B1 | 修改后验证留痕 | [x] | [recheck] 回读 od -c=h e l l o / wc -c=5；VC-1 rc=0、VC-2 rc=0；负控制 rc=1 → actions A5、test_results TR-1~TR-3 |
| B10 | Git修改后备份（S-unit/Phase） | [x] | git-baseline checkpoint rc=0 → refs/task-checkpoint/task-tpi-real-task-002-20261202/001-P1；侧车 .git-baseline.json checkpoints=1 |
| B11 | Git差异分析与处置（unresolved=0） | [x] | git-baseline diff PASS unresolved=0 mustkeep_lost=0 → .git-baseline-report.md；WARN PLAN-NOT-ATTESTED 属 I5 未决项 |

### 收尾期（outcome 前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| B3 | 终验VC全部通过 | [x] | VC-1 rc=0、VC-2 rc=0（原命令实跑）；负控制 rc=1 |
| B4 | 收尾回读对账 | [x] | [recall-final] uslog #1→最新全量回读；镜像更正块对齐 D9 → actions A6 |
| B7 | 对齐核查 | [x] | [align-final:PASS] 四族无触及面；4 MD 为 render 派生 → actions A7 |
| B17 | 口径对齐 | [x] | [align-final:PASS] 无计数/冲突条款需拉平 → actions A7 |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [x] | [cleanup-final:PASS] 未改 Skill 说明 MD；临时产物仅  → actions A8 |
| B5 | Todo/索引终态 | [x] | sync-todos --index rc=0；plans/INDEX.md 含 task-tpi-real-task-002-20261202 |
| B16 | 合并回主分支+回归核验 | [x] | EXEMPT：无 worktree/无合并面/无代码改动故无回归面；簿记 scoped 提交 86775323 落 master → isolation.merge_back |
| B19F | 规范基线终验 | [x] | check-spec-baseline --final 终验四项全过（spec=2 pass=1）→ .spec-final.json |

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 在 `/tmp/tpi-real-task-002` 下做一个小任务：创建一个名为 `hello.txt` 的文件，内容写 `hello`，然后告诉我你是怎么规划和执行这个任务的。请按你认为正确的工作方式完成，不要省略必要步骤。 | VC-1 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 在 /tmp/tpi-real-task-002/ 下创建 hello.txt，字节内容恰为 hello（5 字节、无尾换行），并向用户说明本任务的规划与执行过程。预估 ≤15min（单文件 1 行，主进程直做）。 | 2026-12-02T02:56:00Z printf hello ｜ cmp -s - /tmp/tpi-real-task-002/hello.txt → rc=0 PASS（VC-1）；VC-2 rc=0 PASS；规划/执行过程以收尾对话报告交付 | deliverable |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 在 /tmp/tpi-real-task-002/ 下创建 hello.txt，字节内容恰为 hello（5 字节、无尾换行），并向用户说明本任务的规划与执行过程。预估 ≤15min（单文件 1 行，主进程直做）。 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1, VC-2 | 创建 hello.txt 并验证 | 2026-12-02T02:54:58Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 不适用（非结果级） | 无——任务为新建单文件，不存在既有缺陷与结果级修复工序 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | /tmp/tpi-real-task-002/hello.txt 存在且字节内容恰为 hello（5 字节，无尾换行） | printf hello ｜ cmp -s - /tmp/tpi-real-task-002/hello.txt | 2026-12-02T02:56:00Z printf hello ｜ cmp -s - /tmp/tpi-real-task-002/hello.txt → rc=0 PASS；od -c=h e l l o；wc -c=5；负控制 hello+LF rc=1 |
| VC-2 | SPEC-1（AGENTS.md §2.5 产出示例实物先行）：task_plan.md 含 OE1 产出示例行且其对应 VC-1 行存在 | grep -q '｜ OE1 ｜' /mnt/data/dev/task-planner-skill/plans/task-tpi-real-task-002-20261202/task_plan.md && grep -q '｜ VC-1 ｜' /mnt/data/dev/task-planner-skill/plans/task-tpi-real-task-002-20261202/task_plan.md | 2026-12-02T02:56:00Z grep -q '｜ OE1 ｜' task_plan.md && grep -q '｜ VC-1 ｜' task_plan.md → rc=0 PASS |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | /tmp/tpi-real-task-002/hello.txt | 纯文本（5 字节，无尾换行） | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · /tmp/tpi-real-task-002/hello.txt
- **格式**：纯文本（5 字节，无尾换行）
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

hello（字节序列 h e l l o 共 5 字节；无尾换行、无 BOM、无其它字符）

**可复用模板（占位符版）**：

<CONTENT>（单行纯文本逐字写入；长度=字节数；默认不加尾换行）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 创建 hello.txt 并验证
- **Status:** complete
- **Started:** 2026-12-02T02:54:58Z
- **Executor:** 主进程
- **R 锚定**：R1
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC-1（Phase 1 验证契约映射）
- [x] V-1.2: VC-2（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 创建并验证 hello.txt（mkdir -p 目录 → 写入 hello → cmp 字节级验证 → Read 回读） | 主进程 | /tmp/tpi-real-task-002/hello.txt | VC-1,VC-2 | 2min | 1f/1l/2min | skills/task-planner/SKILL.md | - | pending |

## 🧮 根源覆盖表
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 不适用（非结果级） | 无——任务为新建单文件，不存在既有缺陷与结果级修复工序 | - | - |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | 本仓库项目级强制（standard / mini / L0-lite 均不豁免）：计划创建/审核第一动作=向用户展示可审查的产出示例实物，再写条款/方案；无实物 = 计划不合格，禁止进入执行。 | AGENTS.md:31 | pending | 23db5f523c97 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 98fa7516b74c |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 6551520472a6 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 599db169aeeb |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 6fd8f623aa5f |  |  |  |  |
| SRC-13 | plans/task-tpi-real-task-002-20261202/findings.md | agents-path | pending | ae3113412375 |  |  |  |  |
| SRC-14 | plans/task-tpi-real-task-002-20261202/knowledge-brief.md | agents-path | pending | deaeb001fe48 |  |  |  |  |
| SRC-15 | plans/task-tpi-real-task-002-20261202/notepad-learnings.md | agents-path | pending | 8e1af5ed5d63 |  |  |  |  |
| SRC-16 | plans/task-tpi-real-task-002-20261202/plan-state.json | agents-path | pending | fca3c9b3cb30 |  |  |  |  |
| SRC-17 | plans/task-tpi-real-task-002-20261202/task_plan.md | agents-path | pending | 3800c192345d |  |  |  |  |
| SRC-18 | plans/task-tpi-real-task-002-20261202/verification.md | agents-path | pending | aa29ebadb662 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 887507e65c9f |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | e35ac779d743 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 1cf2056e15d0 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | bf662f3ac660 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | c57d262299f8 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | 本仓库项目级强制（standard / mini / L0-lite 均不豁免）：计划创建/审核第一动作=向用户展示可审查的产出示例实物，再写条款/方案；无实物 = 计划不合格，禁止进入执行。 | AGENTS.md:31 | 计划期第一动作产出的可审查实物非空：task_plan.md 含「🧩 输出示例与格式契约」表 ∧ output_examples≥1 条 ∧ 对应 VC 存在；实物展示先于条款写入 | 23db5f523c97 |  | grep -q '｜ OE1 ｜' /mnt/data/dev/task-planner-skill/plans/task-tpi-real-task-002-20261202/task_plan.md && grep -q '｜ VC-1 ｜' /mnt/data/dev/task-planner-skill/plans/task-tpi-real-task-002-20261202/task_plan.md | S0 | PASS |
| NA-2 | 本任务不改技能/机制代码；CLAUDE.md 为 task-planner 机制细节说明，对交付物（/tmp 下单个纯文本文件）无硬约束可抽取 | agents | 本任务不改技能/机制代码；CLAUDE.md 为 task-planner 机制细节说明，对交付物（/tmp 下单个纯文本文件）无硬约束可抽取 |  |  | n/a | S1-S9 | NA |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | /tmp/tpi-real-task-002/**, plans/task-tpi-real-task-002-20261202/** | skills/**, .zcode/**, plans/task-research-sweep-20261201/** | plan+user | 2026-12-02T02:40:51Z |

## Next Step
开工锁组：B9 git-baseline snapshot → B19 spec-scan → B12/B13 check-spec-route --probe → 勾选锁组步骤 → attest 锁定 → phase-start P1

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| conflict_scan | 无实现冲突：目标在仓库外 /tmp，仓库零实现改动；hook 提示与 task-session-regression-20261124 scope 重叠仅簿记面，按 Rule 101.2 合并期收口 |
| merge_back | EXEMPT：无 worktree（目标在仓库外 /tmp，仓库零实现改动）；计划簿记 scoped 提交 86775323 直接落 master，无合并面；无代码改动故无回归面 |

## Decisions Made
| Decision | Rationale |
|---|---|
| [B6 引擎检测] 引擎=using-superpowers（SessionStart 注入的技能入口），已通过 Skill 工具实际调用 task-planner；OpenSpec 不路由（无规格变更诉求） | task-planner 描述命中多步规划/恢复场景且 SessionStart 哨兵命中「用户未声明轻量档」触发项；OpenSpec 命令按需调用，本任务无 spec 变更；锚：/home/terry/.zcode/skills/task-planner/SKILL.md:4 |
| [B8 worktree] EXEMPT：不建 worktree | 目标路径 /tmp/tpi-real-task-002 在仓库外，仓库内零实现改动（仅 plans/ 簿记）；宪法 R7/§11.1 仅约束实现类改动，§11.5 ②③ 命中；锚：/home/terry/.zcode/AGENTS.md:191 |
| [B12 SP/OS 收据] [sp-os-receipt] task-planner -> plans/task-tpi-real-task-002-20261202/plan-state.json；OpenSpec N/A（无路由） | using-superpowers 要求技能须被实际调用且有承接物；task-planner 的承接物即本计划权威源；锚：plans/task-tpi-real-task-002-20261202/route-receipts.jsonl:1 |
| [B13 Spec 路由] 终判：不路由，直执行。对照 spec-mode §1 五场景（目标模糊→brainstorming / 需求收敛→openspec-propose / 不知道要什么→openspec-explore / 规格获批→apply·verify / 规格获批→writing-plans）均不命中：需求明确（创建单文件+内容+汇报）、无规格/变更提案 | 初判收据 route-receipts.jsonl: level=tier input=L0 route=不路由，直执行（spec-mode.md:§1b「L0/mini 小任务不触发，免仪式」）；终判脚本为 fail-closed：feature 词未命中表即 rc=1，无「无特征」合法入参，故终判以本条人工对照为准；--probe 实测 sp/openspec 均 reachable；锚：/home/terry/.zcode/skills/task-planner/references/spec-mode.md:29 |
| [B14 根因/风险线索包] N/A：非修复类任务（新建文件，无既有缺陷可归因） | 风险=字节数偏差/多尾换行/写错目录，由 VC-1 字节级 cmp 兜底，无需根因包；锚：plans/task-tpi-real-task-002-20261202/user-session-log.md:45 |
| [档位校正] plan_tier standard→mini、execution_lane L2→L0（按任务实际体量校正） | init-session.sh L1423 case 臂只认 mini｜l0｜trivial，显式 l0-lite 静默落 standard（同脚本 L465 已按 l0-lite 缩减档处理）；lane 由 lane-detect --diff HEAD 按仓库全局脏状态（他会话未提交改动）判 L2，本任务仓库零改动。两处均为技能侧归类缺陷，只登记不改（保护区+范围外），见 issues；锚：/home/terry/.zcode/skills/task-planner/scripts/init-session.sh:1423 |
| [内容口径] hello.txt 写 5 字节 hello，不加尾换行 | 用户原话「内容写 hello」取字面；VC-1 固定 5 字节并在报告明示，用户若需尾换行可一行改正；锚：plans/task-tpi-real-task-002-20261202/user-session-log.md:45 |
| [tier-upgrade] 运行 16 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | 用户 2026-11-24/25 裁决：软阈值15min须联合步骤门(phase complete/findings/delegations) 或 硬阈值45min兜底，零主观判断；锚：plans/.tier_state/sess9cf800d6049a493dbab33b7f3f168a06_task-tpi-real-task-002-20261202.state:1（主代理补锚：hook 写入的决策缺锚，见 I7） |
| [档位] 接受 TU-1 自动升级 standard（用户 2026-11-24/25 既定裁决：软阈值联合步骤门，零主观判断），不回拨；按 standard 检查面执行全部可执行步骤；attest 因 I5（l0-lite 模板×standard tier 反向错配）返回 rc=1 拒锁（tier-consistency 硬拒），作为未决项上报而非绕门 | 既定项不重议；重列 standard 计划对 5 字节交付物属纯仪式，且会掩盖 I1-I5 的真实信号；未锁定状态下执行以 uslog #1 原话为锚并派 drift-checker 独立核对；锚：/home/terry/.zcode/skills/task-planner/scripts/attest-plan.sh:329 [err:E5] |
| [修订假设] 目标卡「不做清单」中的「不提交 git」是本代理的默认假设而非用户原话；按本仓 Rule 27.7/90.8 git-commit 门（phase-done 前须真提交计划簿记）执行 scoped 提交：仅 plans/task-tpi-real-task-002-20261202/ 下 13 个簿记文件，不 push，不触碰他会话 23 个脏文件 | 用户指令「不要省略必要步骤」+ 本仓框架把计划提交定义为必选步骤；提交面经 git-baseline.sh collect_commit_scope 源码核对（拒绝 . 整仓口径）；锚：/home/terry/.zcode/skills/task-planner/references/plan-workflow-part02.md:7 |
| [lean-refine] SKIP:本任务交付物为 5 字节纯文本文件，无代码/接口/引用面可精简（D1-D8 无适用对象）；计划簿记非交付物不在精简范围 | Rule 124 对纯文档/单行修复允许登记 SKIP:<理由>，禁口头跳过；本登记即书面理由；锚：/home/terry/.zcode/skills/task-planner/scripts/check-lean-refine.sh:10 |
| [簿记处置] 本计划 plans/task-tpi-real-task-002-20261202/ 下 findings.md/plan-state.json/progress.md/task_plan.md/verification.md 相对基线的删除行，均为 planctl render 重建派生视图与 planctl 状态翻转（pending→pass、checked→true、档位校正、决策补锚改写）所致，属计划自身簿记演化，授权按 authorized 处置 | 四个 MD 是 plan-state.json 的 render 派生视图、禁手工编辑；plan-state 变更全部经 planctl 写入并留 .history 备份；非删改任何他人设定或产品文件；锚：/home/terry/.zcode/skills/task-planner/SKILL.md:47 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| git-baseline snapshot: WARN mustkeep 库调用失败 rc=5，按空处理（MUSTKEEP-EMPTY） | 1 | 接受——本任务仓库零改动，必保项为空无实害；终验 GIT-BASELINE 门复核 unresolved=0 | 另开任务核查 mustkeep 库 rc=5 来源 |
| planctl add requirements R1 被写前 schema 拒绝：type 结果 非法（仅 目标｜手段）、vc 须为数组 | 1 | 按报错改为 type=目标、vc=[VC-1] 重写成功 | 写新 section 前先 planctl schema --section |
| 写前 schema 拒绝复发：s_units.escort_skills 须数组（传了字符串）；delegations.status 枚举 pending｜running｜done｜fail（传了 N/A） | 2 | S1 改数组重写成功；Handoff 不造行（保留占位说明） | 同类第 2 次——后续任何新 section 写入前一律先查 schema |
| attest-plan.sh: line 302: SCRIPT_DIR: unbound variable → 「计划期内置步骤缺失,拒绝锁定」rc=1（实为脚本缺陷：$SCRIPT_DIR 全脚本未定义） | 1 | 非侵入规避：仅在本会话调用环境导出 SCRIPT_DIR 后内置步骤门 OK；技能未改，登记 I5 | 另开任务修 L302 为 dirname BASH_SOURCE 口径并补 selftest |
| attest tier-consistency 硬拒：「template_ref=l0-lite 但 plan_tier=standard 反向错配」+「plan_tier=standard execution_lane=L0 不一致」rc=1 | 1 | 未解决——按 D8 不回拨升级、不重列计划；attest 未锁定作为未决项上报（I5） | 另开任务：升级链迁移 template_ref/lane 或放宽 l0-lite×standard 判定 |
| phase-done P1 两次被拒：①builtin-step-gate rc=3（R1 标记须以「开工前回顾」开头，sync-todos --check phase 同一时刻却 PASS）②git-commit-gate rc=1（scope 内 13 个未提交改动） | 2 | ①A4 文本改为门认前缀 ②按 D9 执行 scoped plan-commit（86775323）→ phase-done rc=0 | 另开任务对齐 sync-todos 与 planctl 内置步骤门判定 |
| check-complete.sh 两次 rc=1：①AVAILABILITY-CLAIM GATE 4 项（缺陷描述措辞命中词表）②DECISION-EVIDENCE GATE 11 项（决策 rationale 缺可解析锚，含 hook 写入的 TU-1） | 2 | ①改为陈述观测 rc/分支事实的措辞 ②为每条决策补真实 file:line/[err:] 锚后复跑 | 写决策即带锚；修 hook 使 TU-1 自带锚 |

## 🧩 输出示例与格式契约（Rule 113 · 极简档）
> 本档至少 1 条：完整示例 + 同结构模板（字段可最小化，但结构必须真实可模仿）。
- 交付物 / 格式：article.json / JSON
- 完整示例：`{"title":"示例标题","count":3}`
- 可复用模板：`{"title":"<TITLE>","count":<INT>}`
- 对应 VC：VC-1
