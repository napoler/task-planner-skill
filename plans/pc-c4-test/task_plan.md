<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: pc-c4-test

- task_id: `pc-c4-test`
- 时间: created_at=2026-12-10T23:51:03Z / updated_at=2026-12-11T01:36:31Z
template_type: project-cleanup
template_ref: skills/task-planner/templates/json/project-cleanup.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/tmp/worktrees/task-project-cleanup-20261211/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/tmp/worktrees/task-project-cleanup-20261211/plans/pc-c4-test


## 🎯 用户需求原文

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [ ] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | 设计通道实际激活（SP/OS/plan-mode） | [ ] | 必须实际走任一已登记设计通道并记录激活标记 + 非空 artifact：[sp-activate:<brainstorming｜writing-plans>] / [os-activate:<openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] / [plan-mode] 或 [plan-mode:<步骤>]（含 approved/ExitPlanMode）/ [plan-activate:plan-mode]；唯一事实源=scripts/lib/design_channels.py；仅探测/N/A 不通过 |
| B8 | worktree核验或EXEMPT声明 | [ ] | 实现类需worktree；明确豁免写EXEMPT |
| B9 | Git基线快照（首次写入前） | [ ] | B9证据读.git-baseline.json |
| B12 | SP/OS 技能承接收据（技能->产物） | [ ] | 必须实际调用 SP/OS 具体步骤并记录 [sp-os-receipt] <skill> -> <artifact>（含 -> 或 →，产物非空）；裸探针可达/SP/OS:N/A 不通过 |
| B13 | Spec路由命中终判 | [ ] | 命中路由须有route-receipts.jsonl末行 |
| B14 | 根因/风险线索包或N/A | [ ] | 修复类PASS+后续任务；非修复类N/A+理由 |
| B19 | 规范基线扫描 | [ ] | spec-scan/.spec-baseline侧车 |

### 每个 Phase（开工→翻转）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| R1 | 开工前回顾本Phase服务哪条原话 | [ ] | 重读user-session-log最新条目；偏离先纠正再开工 |
| B1 | 修改后验证留痕 | [ ] | 无改动写[recheck:N/A] |
| B10 | Git修改后备份（S-unit/Phase） | [ ] | 侧车有checkpoint |
| B11 | Git差异分析与处置（unresolved=0） | [ ] | last_diff.unresolved=0 |

### 收尾期（outcome 前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| B3 | 终验VC全部通过 | [ ] | 全部VC pass |
| B4 | 收尾回读对账 | [ ] | 全量回读专档#1→最新 |
| B7 | 对齐核查 | [ ] | 复用ALIGN-ANCHOR门 |
| B17 | 口径对齐 | [ ] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [ ] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [ ] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [ ] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [ ] | .spec-final.json PASS |
| A1 | 分析/调研/提案委派登记或N/A | [ ] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Skill Activations
- (none): 无额外卫星激活

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|

## R→VC 映射
| requirement | vcs |
|---|---|
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/tmp/worktrees/task-project-cleanup-20261211/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/tmp/worktrees/task-project-cleanup-20261211/plans/pc-c4-test

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| Rule 19.7：pc-c4-test 计划 findings.md 连续 2 次提醒未回填 | 0 | 经 planctl add --section research 补记 G3 结论并 render |  |
| 全量 run-selftests 首次 post FAIL 集新增 selftest-hook-latency（rc=1 FAIL=0，无断言输出） | 0 | 第三次全量与基线完全一致，hook-latency 未出现；前两次为并发负载下的 p95 阈值抖动；单跑共 5 次全绿；不修改任何门脚本 |  |

## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）
**规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
**执行体**：Skill("research-channels")；第 0 步 project-inventory.sh --check；一键四层 research-sweep.sh --layers local,history,corpus
**产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）
| 调研点 | 通道层 | 本地锚 | 结论 |
|---|---|---|---|

## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）
**规格**：Rule 75.3（现成方案优先）· Rule 75.4（GitHub 优先）· Rule 75.10（降级链）· Rule 130（调研先行与来源等价）
**执行体**：Skill("plan-research-router")（Web/GitHub 路由）；完整通道日志与逐条引文见 <plan-dir>/template-candidate/project-cleanup/research-record.md
**轮子检查**：候选落 research[]：note 含 [wheel-check] + decision=reuse|adapt|build
**不可用兜底**：probe-channel.sh --channel network 留 UNREACHABLE → 允许参考等价，禁凭无锚记忆断言
| 调研点 | 外部锚(URL) | 决策 | 理由 |
|---|---|---|---|
| 保留判据应为价值而非年龄 | https://www2.archivists.org/glossary/citation/records-retention-periods-generally-will-be-based-on-several-factors-%C2%B6-operational | adapt | SAA 四因子映射为项目内判据，排除「看起来旧」 |
| 保留 = 仍有引用或最近基线 | https://docs.gitlab.com/ci/jobs/job_artifacts/ | adapt | 可机械判定的「仍被引用」定义 |
| 临时/派生文件应有留存期 | https://docs.github.com/en/organizations/managing-organization-settings/configuring-the-retention-period-for-github-actions-artifacts-and-logs-in-your-organization | adapt | 默认留存期+可配区间+不追溯三段式 |
| 移入 trash 才是默认删除 | https://specifications.freedesktop.org/trash/latest | reuse | 回滚登记字段采用 Path/DeletionDate |
| 清理须先预览、只清未受管 | https://git-scm.com/docs/git-clean | reuse | 与「删除永不自动执行+保留判据」同构 |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
列出依赖的注册表/规则条款/既有机制，Phase 1 开工前逐项确认；必读项缺失 → STOP 记入 findings.md Errors。
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|---|---|---|---|---|
| 项目侧注册表 | .cleanup-registry.tsv | <project-root>/.cleanup-registry.tsv（缺表合法） | 必读 | ☐ |
| 既有执行机制 | sync-cleanup 协议与 sweep 报告 | skills/sync-cleanup/references/protocol.md | 必读 | ☐ |
| 规则锚 | 127.5/100.6/73.5/100.9 | skills/task-discipline/references/critical-rules-discipline-part*.md | 参考 | ☐ |
| 外部调研 | 8 源记录 | <plan-dir>/template-candidate/project-cleanup/research-record.md | 参考 | ☐ |
- [x] KN-知识源已确认

## Current Phase
Phase 1。Phase 1 派 executor(fresh) 只读盘点；Phase 4 派全新 verifier 重跑抽样锚与机械门；Phase 执行 shell 开 xtrace 写 commands.log，门控/验证命令在独立未 trace shell 执行。

## 📋 清理协议（本模板核心合约 — C1–C5）
C1 盘点表：复用 sweep-report.json 的 category token（tmp_task_artifact/managed_temp_suffix/session_state_residue/worktree_residue(hint-only)/trash_audit(hint-only)），临时文档由项目根 .cleanup-registry.tsv 声明（五列 category/path_glob/retention_basis/owner/declared_on），机制零写死。
C2 保留判据四问：仍被引用/最近基线；retention value（SAA 四因子）；受管/用户新增资产；应然内容迁规则载体（Rule 100.9）。废弃内容只入 deprecated.md（Rule 73.5）；证据消费查 evidence_faces/97.8.x；不误用 100.8/A9/114.3；retention_basis 不预判处置。
C3 四态：retain / relocate（mv 到项目根 trash/，重名 .N，Rule 100.6+127.5；tmp_task_artifact 一律 relocate 覆盖 sweep 的 rm；禁用 --execute）/ propose-delete（仅建议，永不自动）/ escalate（应然内容迁规则载体）。worktree_residue/trash_audit hint-only。
C4 回滚登记：全部盘点项 from→to；relocate 的 to=trash 实际目标（含 .N），其余 to=from；字段含 freedesktop Trash Spec v1.0 的 Path + DeletionDate、批次 id、基线 git status -sb、worktree 分支。
C5 验证门复用：check-temp-hygiene.sh / check-sync-cleanup.sh / check-template-type.sh / template-catalog.sh recommend / 独立 verifier / drift-checker；VC-8 为 denylist 守卫非沙箱。

## Notes
删除永不自动执行；只消费 sweep --dry-run 报告、禁 --execute；三锚不得入 pruned（防 pruned_allows 假合规）；每 2 个 Phase 派 drift-checker（Rule 61）。

## Phases 派发表骨架（S-unit 10 列固定列序——check-plan-dispatch.sh $4/$5/$7/$8 定位，禁增列/禁单元格管道转义）
| ID | 目标 | 执行体 | 输入 | 验收 | 预估时长 | 粒度 | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|---|---|

## 🧩 输出示例与格式契约（Rule 113）
展示义务（Rule 113.10 · 项目级强制）：权威形态=examples/json-template-upgrade/review.md；本候选的 candidate-review.md 已声明完整示例、同结构占位模板、审查命令与预期输出。必填：声明输出格式的交付物在 plan-state.json.output_examples 登记至少 1 条完整示例 + 1 个同结构可复用模板，由 render 派生。
| 交付物 | 格式 | 完整示例 | 可复用模板 | 对应 VC |
|---|---|---|---|---|
| findings 盘点表 | Markdown 表 | 见 MD fenced 示例 | 见 MD 占位模板 | VC-1a, VC-1b, VC-2 |
| rollback-map 回滚映射 | Markdown 表 | 见 MD fenced 示例 | 见 MD 占位模板 | VC-3, VC-4 |
