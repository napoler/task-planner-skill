<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-boundary-advance-20261127

- task_id: `task-boundary-advance-20261127`
- 时间: created_at=2026-11-26T19:54:14Z / updated_at=2026-11-26T21:05:32Z
template_type: general
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted

## 🎯 用户需求原文
- **R1（手段）** 范围边界机器门：plan-state.json 新增 scope_boundary 结构化字段（enabled/include/exclude），planctl scope-set/scope-extend 唯一写入口，extend 须 --reason 且登记用户批准（来源：用户指令①任务A被无限拓展须明确划定边界确保可控）
- **R2（手段）** check-scope.sh PreToolUse 追加范围比对段：活跃计划 enabled 且写目标不匹配 include/命中 exclude 时拦截（[scope-boundary] BLOCKED），plans/ 簿记与计划文件豁免，存量计划无字段仅 WARN 放行（来源：用户指令①+调研缺口②无写路径比对门）
- **R3（手段）** 两段式推进链闭环：smart-merge-back.sh 合并成功后自动写 isolation.merge_back=merged(sha) 并对两段式声明计划登记 stage-2 pending（plan-state tag + .tags-index.json followup-of）+ stdout [stage2-pending] 指令行（来源：用户指令②+调研断点A4）
- **R4（手段）** check-complete.sh 新增 STAGE-ADVANCE GATE（fail-closed）：声明两段式 && merged && 无 -rc 计划 && 无 N/A/waiver 豁免 → exit 1 阻断会话完成（来源：用户指令②真正的自动两段而非流于表面）
- **R5（手段）** SessionStart 扫描未消费 followup-of:* 注入 [stage2-pending] 续推提示块（跨会话兜底），不引入 CronCreate（来源：裁决推进载体=门禁+扫描）
- **R6（手段）** Comet 蒸馏：真实抓取官网4页（continuation-and-checkpoints/safety-and-recovery/decision-ownership/artifacts-and-state）+本地 comet 技能族补漏，蒸馏清单带来源锚落盘 findings 禁脑补；Eval/Supervisor/自进化仅登记 backlog（来源：用户指令借鉴Comet蒸馏）
- **R7（手段）** 新条款两条（范围边界契约/两段式推进机器门，编号按盘上最大号顺延）+selftest-scope-boundary.sh+selftest-stage-advance.sh（TC正负例+mutation）+selftest-registry.tsv 登记+examples/scope-boundary 与 examples/stage-advance 两份 review.md 实物（来源：落地范式=Rule117样板）
- **R8（手段）** 回归 FAIL 集合==既有基线（11-26 记录 112/114 FAIL=2）零新增 + lib/verify.sh 0 fail + 变异复演（删新门段→对应 selftest 必 FAIL）+ 部署四位 diff=0（~/.agents 第五位逐文件 waiver）+ 合并回 master + worktree 清理（来源：项目闭环SOP+宪法§11）
- **R9（目标）** task-planner 获得两台机器门：①范围边界门使任务A不被无限拓展（越界写入被拦截、扩张须授权登记）②两段式自动推进链使阶段1合并后自动进入阶段2深挖（事件→登记→消费→门禁四环咬合），并以 Comet 阶段守卫/断点续推为对标蒸馏落地

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 手段 | 范围边界机器门：plan-state.json 新增 scope_boundary 结构化字段（enabled/include/exclude），planctl scope-set/scope-extend 唯一写入口，extend 须 --reason 且登记用户批准（来源：用户指令①任务A被无限拓展须明确划定边界确保可控） | VC1 | scope |
| R2 | 手段 | check-scope.sh PreToolUse 追加范围比对段：活跃计划 enabled 且写目标不匹配 include/命中 exclude 时拦截（[scope-boundary] BLOCKED），plans/ 簿记与计划文件豁免，存量计划无字段仅 WARN 放行（来源：用户指令①+调研缺口②无写路径比对门） | VC1, VC2 | scope |
| R3 | 手段 | 两段式推进链闭环：smart-merge-back.sh 合并成功后自动写 isolation.merge_back=merged(sha) 并对两段式声明计划登记 stage-2 pending（plan-state tag + .tags-index.json followup-of）+ stdout [stage2-pending] 指令行（来源：用户指令②+调研断点A4） | VC3 | advance |
| R4 | 手段 | check-complete.sh 新增 STAGE-ADVANCE GATE（fail-closed）：声明两段式 && merged && 无 -rc 计划 && 无 N/A/waiver 豁免 → exit 1 阻断会话完成（来源：用户指令②真正的自动两段而非流于表面） | VC4 | advance |
| R5 | 手段 | SessionStart 扫描未消费 followup-of:* 注入 [stage2-pending] 续推提示块（跨会话兜底），不引入 CronCreate（来源：裁决推进载体=门禁+扫描） | VC5 | advance |
| R6 | 手段 | Comet 蒸馏：真实抓取官网4页（continuation-and-checkpoints/safety-and-recovery/decision-ownership/artifacts-and-state）+本地 comet 技能族补漏，蒸馏清单带来源锚落盘 findings 禁脑补；Eval/Supervisor/自进化仅登记 backlog（来源：用户指令借鉴Comet蒸馏） | VC8 | comet |
| R7 | 手段 | 新条款两条（范围边界契约/两段式推进机器门，编号按盘上最大号顺延）+selftest-scope-boundary.sh+selftest-stage-advance.sh（TC正负例+mutation）+selftest-registry.tsv 登记+examples/scope-boundary 与 examples/stage-advance 两份 review.md 实物（来源：落地范式=Rule117样板） | VC1, VC4 | docs |
| R8 | 手段 | 回归 FAIL 集合==既有基线（11-26 记录 112/114 FAIL=2）零新增 + lib/verify.sh 0 fail + 变异复演（删新门段→对应 selftest 必 FAIL）+ 部署四位 diff=0（~/.agents 第五位逐文件 waiver）+ 合并回 master + worktree 清理（来源：项目闭环SOP+宪法§11） | VC6, VC7 | closeout |
| R9 | 目标 | task-planner 获得两台机器门：①范围边界门使任务A不被无限拓展（越界写入被拦截、扩张须授权登记）②两段式自动推进链使阶段1合并后自动进入阶段2深挖（事件→登记→消费→门禁四环咬合），并以 Comet 阶段守卫/断点续推为对标蒸馏落地 | VC1, VC2, VC3, VC4, VC5, VC6, VC7, VC8 | goal |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | Phase1 Comet 蒸馏清单落盘（4 URL+本地锚，禁脑补） |  |  |
| G2 | Phase2 边界门四件套（planctl 字段/check-scope 段/条款/selftest+examples）落地 |  |  |
| G3 | Phase3 推进门四件套（merge_back 写入/pending 登记/STAGE-ADVANCE GATE/SessionStart 注入+selftest）落地 |  |  |
| G4 | Phase4 全链回归零新增+部署对账+合并回+清理收口 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | Phase1 Comet 蒸馏清单落盘（4 URL+本地锚，禁脑补） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | Phase2 边界门四件套（planctl 字段/check-scope 段/条款/selftest+examples）落地 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | Phase3 推进门四件套（merge_back 写入/pending 登记/STAGE-ADVANCE GATE/SessionStart 注入+selftest）落地 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | Phase4 全链回归零新增+部署对账+合并回+清理收口 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC8 | Comet 深读蒸馏（只读+findings 落盘） | 2026-11-26T20:08:48Z |  |
| P2 | complete | S2, S3, S4 | VC1, VC2 | 边界门实现 | 2026-11-26T20:09:12Z |  |
| P3 | complete | S5, S6, S7 | VC3, VC4, VC5 | 推进门实现 | 2026-11-26T20:29:34Z |  |
| P4 | complete | S8 | VC6, VC7 | 回归+部署+合并回+清理 | 2026-11-26T20:50:07Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
| R2 | VC1, VC2 |
| R3 | VC3 |
| R4 | VC4 |
| R5 | VC5 |
| R6 | VC8 |
| R7 | VC1, VC4 |
| R8 | VC6, VC7 |
| R9 | VC1, VC2, VC3, VC4, VC5, VC6, VC7, VC8 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 范围边界拦截 mutation 判别：夹具计划 scope-set 后 include 外写→非0+[scope-boundary] BLOCKED；删 scope_boundary 段→selftest-scope-boundary.sh FAIL（消费 SPEC-1） | bash skills/task-planner/scripts/selftest-scope-boundary.sh |  |
| VC2 | 存量兼容：无 scope_boundary 字段计划仅 WARN 一行且放行 exit 0 | bash skills/task-planner/scripts/selftest-scope-boundary.sh |  |
| VC3 | merge_back 证据：smart-merge-back 成功路径写 isolation.merge_back=merged(sha) 且 stdout 含 [merge-back] | bash skills/task-planner/scripts/selftest-stage-advance.sh |  |
| VC4 | STAGE-ADVANCE GATE 三态：两段式+merged+无rc→exit1；建-rc→PASS；N/A豁免→PASS；mutation 删GATE段→selftest-stage-advance.sh FAIL（消费 SPEC-3） | bash skills/task-planner/scripts/selftest-stage-advance.sh |  |
| VC5 | SessionStart 注入：存在未消费 followup-of:* 时输出 [stage2-pending] 块 | bash skills/task-planner/scripts/selftest-stage-advance.sh |  |
| VC6 | 全量回归零新增：run-selftests --fresh FAIL集合==基线2（11-26 记录 112/114）AND INDEX 手改 grep==0 且行数≥1（消费 SPEC-2） | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC7 | 部署对账：install.sh+--deploy 后四位 diff=0、第五位 waiver 逐文件登记、verify.sh 0 fail | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |
| VC8 | 蒸馏来源锚齐全：findings 含 4 个官网 URL 实抓记录+本地文件:行号，无脑补段落 | grep -c docs.comet.rpamis.com <plan-dir>/findings.md |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| EX1 | 范围边界门实物（scope_boundary 字段+越界拦截输出） | code-block | VC1, VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX2 | 两段式推进门实物（merge_back 证据+pending 登记+GATE 阻断输出） | code-block | VC3, VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 EX1 · 范围边界门实物（scope_boundary 字段+越界拦截输出）
- **格式**：code-block
- **对应 VC**：VC1, VC2

**完整示例（可直接查看）**：

plan-state.json 顶层对象 scope_boundary：{"enabled":true,"include":["skills/task-planner/**"],"exclude":[],"declared_by":"plan+user","updated_at":"2026-11-27T10:00:00+08:00"}。check-scope.sh 越界输出：[scope-boundary] BLOCKED 越界写入: /repo/README.md（计划=task-x include=skills/task-planner/**；扩张通道: python3 planctl.py scope-extend --path /repo/README.md --reason 用户批准登记）。审查命令 C-B1 include外写→非0退出且含BLOCKED；C-B2 include内写→exit 0；C-B3 存量无字段→仅WARN行放行；C-B4 mutation删scope_boundary段→selftest-scope-boundary.sh FAIL

**可复用模板（占位符版）**：

planctl scope-set 子命令写入 scope_boundary 对象（include/exclude 传 glob 清单参数）；check-scope.sh 在既有放行分支后追加范围比对段；plan-state schema 增加 scope_boundary 对象字段

### 示例 EX2 · 两段式推进门实物（merge_back 证据+pending 登记+GATE 阻断输出）
- **格式**：code-block
- **对应 VC**：VC3, VC4

**完整示例（可直接查看）**：

smart-merge-back 成功后输出：[merge-back] merged(3f9c2ab) 落盘 isolation.merge_back；[stage2-pending] rootcause-followup:PASS 且 task-x-rc 未创建（同轮动作: git worktree add tmp/worktrees/task-x-rc -b wt/task-x-rc master 后 init-session.sh 建阶段2计划）。check-complete STAGE-ADVANCE GATE 输出：[stage-advance] FAIL 两段式已合并但阶段2未创建（无 task-x-rc 计划或无 N/A 豁免）。审查命令 C-A1 声明两段式+merged+无rc→exit 1；C-A2 建-rc→PASS；C-A3 rootcause-followup:N/A→PASS；C-A4 mutation删GATE段→selftest-stage-advance.sh 负控制 FAIL

**可复用模板（占位符版）**：

smart-merge-back.sh 在 CLEANUP-DONE 后新增登记段（planctl set isolation 或原子 json 改写）；check-complete.sh 在 WORKTREE-CLOSE 后新增 STAGE-ADVANCE GATE 段；zcode-sessionstart.sh 尾部新增 pending 扫描注入段

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: Comet 深读蒸馏（只读+findings 落盘）
- **Status:** complete
- **Started:** 2026-11-26T20:08:48Z
- **Executor:** general-purpose 子代理+主进程复核
- [x] V-1.1: VC8（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] Comet 4 页实抓+本地补漏→蒸馏清单落盘 findings（带来源锚） | general-purpose 子代理+主进程复核 |  |  |  | 1f/30l/15min | 无 | - | complete |

### Phase 2: 边界门实现
- **Status:** complete
- **Started:** 2026-11-26T20:09:12Z
- **Executor:** executor 子代理
- [x] V-2.1: VC1（Phase 2 验证契约映射）
- [x] V-2.2: VC2（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] planctl.py：scope_boundary 字段 schema/校验/render 区块+scope-set/scope-extend 子命令（planctl 单文件大改，例外登记） | executor 子代理 | skills/task-planner/scripts/planctl.py |  |  | 1f/150l/45min | 无 | - | complete |
| S3 | [P2] check-scope.sh：范围比对拦截段（BLOCK/WARN/豁免） | executor 子代理 | skills/task-planner/scripts/check-scope.sh |  |  | 1f/80l/15min | 无 | - | complete |
| S4 | [P2] Rule 范围边界契约条款+SKILL/plan-writer 指针+selftest-scope-boundary.sh+registry+examples/scope-boundary/review.md（批量文档面，例外登记） | executor 子代理 | skills/task-planner/references/critical-rules.md; skills/task-planner/SKILL.md; skills/task-planner/companion/agents/plan-writer.md; skills/task-planner/scripts/selftest-scope-boundary.sh; skills/task-planner/scripts/selftest-registry.tsv; examples/scope-boundary/review.md |  |  | 6f/220l/40min | 无 | - | complete |

### Phase 3: 推进门实现
- **Status:** complete
- **Started:** 2026-11-26T20:29:34Z
- **Executor:** executor 子代理
- [x] V-3.1: VC3（Phase 3 验证契约映射）
- [x] V-3.2: VC4（Phase 3 验证契约映射）
- [x] V-3.3: VC5（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] smart-merge-back.sh：merge_back 证据写入+pending 登记+[stage2-pending] 输出 | executor 子代理 | skills/task-planner/scripts/smart-merge-back.sh |  |  | 1f/90l/15min | 无 | - | complete |
| S6 | [P3] check-complete.sh：STAGE-ADVANCE GATE（三态 fail-closed） | executor 子代理 | skills/task-planner/scripts/check-complete.sh |  |  | 1f/70l/15min | 无 | - | complete |
| S7 | [P3] zcode-sessionstart 注入+Rule 推进机器门条款+selftest-stage-advance.sh+registry+examples/stage-advance/review.md（批量文档面，例外登记） | executor 子代理 | skills/task-planner/scripts/zcode-sessionstart.sh; skills/task-planner/references/critical-rules.md; skills/task-planner/scripts/selftest-stage-advance.sh; skills/task-planner/scripts/selftest-registry.tsv; examples/stage-advance/review.md |  |  | 5f/200l/40min | 无 | - | complete |

### Phase 4: 回归+部署+合并回+清理
- **Status:** complete
- **Started:** 2026-11-26T20:50:07Z
- **Executor:** 主进程
- [x] V-4.1: VC6（Phase 4 验证契约映射）
- [x] V-4.2: VC7（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S8 | [P4] 全量回归+变异复演+verify+部署对账+合并回+worktree 清理+INDEX/ledger/memory（收口长流，例外登记） | 主进程 |  | 回归 FAIL==2 基线零新增 AND verify.sh FAIL=0 AND 部署 diff=0 |  | 0f/0l/60min | 无 | - | complete |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:2（§2 源码位 vs 部署位铁律） | 提交前必过：bash -n 退出码0 + py_compile 退出码0 + run-selftests --fresh FAIL数==2（基线） + verify.sh FAIL=0，任一不满足即不得提交 | 68be033d5251 |  |  |  |  |
| SRC-2 | CLAUDE.md | CLAUDE.md:11 | INDEX.md 刷新必须走 archive-plan.sh/sync-todos.sh（grep INDEX 手改检测==0 命中）且索引行数≥1，禁手 Edit（grep 手改==0） | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | plans/task-boundary-advance-20261127/plan-state.json | plan-state.json:1（schema 顶层） | pending | 833ce3d039ca |  |  |  |  |
| SRC-4 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-6 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-7 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-8 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-9 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-10 | README_zh.md | agents-path | pending | 80ccc11551bd |  |  |  |  |
| SRC-11 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-12 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-13 | plans/INDEX.md | agents-path | pending | 1b61f30c2719 |  |  |  |  |
| SRC-14 | plans/task-boundary-advance-20261127/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-15 | plans/task-boundary-advance-20261127/knowledge-brief.md | agents-path | pending | 3c2dd9e25e68 |  |  |  |  |
| SRC-16 | plans/task-boundary-advance-20261127/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-17 | plans/task-boundary-advance-20261127/task_plan.md | agents-path | pending | a17834b5977e |  |  |  |  |
| SRC-18 | plans/task-boundary-advance-20261127/verification.md | agents-path | pending | ecd13cc90f04 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 838fc9590f4e |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | a70450c93142 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:2 | AGENTS.md/CLAUDE.md 规范基线：改动 skills/task-planner 后提交前必过 bash -n/py_compile + run-selftests --fresh FAIL==基线 + verify.sh 0 fail（消费 R8 闭环） | 68be033d5251 |  |  | S2,S3,S4,S5,S6,S7,S8 |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:11 | INDEX.md 手改检测：grep -c 手改 == 0 且 sync-todos 刷新后行数>=1；收口走 archive-plan.sh/sync-todos.sh，禁手 Edit（判据: grep 计数==0 AND 行数>=1） | 7b4f8ef5a526 |  |  | S8 |  |
| SPEC-3 | AGENTS.md §2 源码位 vs 部署位铁律 | AGENTS.md:2 | 源码位铁律消费：worktree 内 skills/ 改动（test -d tmp/worktrees/task-boundary-advance-20261127 == 1）AND 部署位只经 install/smart-merge-back --deploy（deploy diff==0） | 68be033d5251 |  |  | S2,S3,S4,S5,S6,S7 |  |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| [template-select] 选 general 标准模板：本任务为技能源码机器门实现（范围边界门+两段式推进门），以 Comet 阶段守卫/断点续推为对标，非媒体/小说/调研类场景，模板族不适用；新子命令 scope-set/scope-extend 不改既有子命令行为 | Rule 34 选型登记+档位一致性门豁免 |
| 推进载体=门禁+SessionStart 扫描（无 CronCreate 主动拉起）；D5 同轮推进由 STAGE-ADVANCE GATE fail-closed 强制 | 链路最短无外部依赖；cron 属宪法§十二兜底通道，真实需求出现再启用 |
| 边界门档位=fail-closed 新计划强制+存量 WARN 兼容（无字段→WARN 放行） | 对齐 Rule113.10 存量兼容判例不瘫痪存量；fail-closed 防重蹈 SOFT_ONLY 判例 |
| 单任务单计划+核心对标蒸馏（Eval/Supervisor/自进化仅登记 backlog） | 文件面重叠单 worktree 避互踩；backlog 登记满足借鉴诉求不扩范围 |

## 🔒 规范基线（Rule 51.15 — 全档位必填）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <SPEC-ID> | <约束原文> | <来源锚 path:line> | <上下界齐全的判定式，如 4s≤单镜≤12s> | <sha256 或 n/a(文本片段)> |
填写规则（全档位必填）：无候选写 `none-justified（理由）`，禁留空；区间型硬约束的双向判定式必须同时写上下界（如 `4s≤单镜≤12s`），禁单边；登记后任何放宽/删除须按 Rule 51.15 STOP→用户授权→Decisions Made 登记→重锁 attest。

## 🔗 Subagent Handoff 登记表（Rule 22.5）
| # | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要 | checkpoint 路径 |
|---|---|---|---|---|---|
| 1 | （派发时填写；全程主进程填「无」） |  | pending |  |  |

## 🧩 输出示例与格式契约（Rule 113 · 极简档）
> 本档至少 1 条：完整示例 + 同结构模板（字段可最小化，但结构必须真实可模仿）。
- 交付物 / 格式：article.json / JSON
- 完整示例：`{"title":"示例标题","count":3}`
- 可复用模板：`{"title":"<TITLE>","count":<INT>}`
- 对应 VC：VC-1
