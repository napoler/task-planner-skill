<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-residual-fix-20261201

- task_id: `task-residual-fix-20261201`
- 时间: created_at=2026-11-30T16:21:46Z / updated_at=2026-11-30T18:57:20Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 继续以上发现的遗留风险 必须进行纠正
- **R2（手段）** 遗留①4 条文档/注释 MINOR（97.10.3 未枚举结构化正则、A8 名词表少 端点/SDK/协议、check-complete 全角括号、既有注释措辞）
- **R3（手段）** 遗留②三门 *_SKIP=1 开关无机器审计
- **R4（手段）** 遗留③legacy cutoff 前计划无法强制扫描（决策门/调研门缺 FORCE_PLANS）
- **R5（手段）** 遗留④TOP0 区块与 121.6 冲突仲裁口径宽窄不一
- **R6（手段）** 遗留⑤仓库根 AGENTS.md 仍写 Rules 1-120 滞后
- **R7（手段）** 遗留⑥部署薄壳 SKILL.md 由 install-stub.sh 硬编码模板生成，不含 TOP0 段

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 继续以上发现的遗留风险 必须进行纠正 | VC-1, VC-2, VC-3, VC-4, VC-5, VC-6, VC-7, VC-8 |  |
| R2 | 手段 | 遗留①4 条文档/注释 MINOR（97.10.3 未枚举结构化正则、A8 名词表少 端点/SDK/协议、check-complete 全角括号、既有注释措辞） | VC-1, VC-2 |  |
| R3 | 手段 | 遗留②三门 *_SKIP=1 开关无机器审计 | VC-3 |  |
| R4 | 手段 | 遗留③legacy cutoff 前计划无法强制扫描（决策门/调研门缺 FORCE_PLANS） | VC-4 |  |
| R5 | 手段 | 遗留④TOP0 区块与 121.6 冲突仲裁口径宽窄不一 | VC-5 |  |
| R6 | 手段 | 遗留⑤仓库根 AGENTS.md 仍写 Rules 1-120 滞后 | VC-6 |  |
| R7 | 手段 | 遗留⑥部署薄壳 SKILL.md 由 install-stub.sh 硬编码模板生成，不含 TOP0 段 | VC-7 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 6 类遗留全部有机器可验证纠正（每条 VC 可复跑） | 产物 plans/task-residual-fix-20261201/evidence/VC-4.out；bash skills/verification-gate/scripts/run-verification.sh 实跑 exit=0 |  |
| G2 | 不削弱既有门判定力：全量回归 129/129 零新增 FAIL | 产物 plans/task-residual-fix-20261201/evidence/VC-8.out；bash skills/task-planner/scripts/run-selftests.sh --fresh 实跑 PASS=129 FAIL=0 |  |
| G3 | 部署位形态实测：五位 SKILL.md 可见 TOP0 + verify 40/0 | 产物 plans/task-residual-fix-20261201/evidence/VC-7.out；bash skills/verification-gate/scripts/run-verification.sh 实跑 exit=0 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 6 类遗留全部有机器可验证纠正（每条 VC 可复跑） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |
| G2 |  | 不削弱既有门判定力：全量回归 129/129 零新增 FAIL | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |
| G3 |  | 部署位形态实测：五位 SKILL.md 可见 TOP0 + verify 40/0 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 |  | 文档/注释 MINOR 修正（R2） |  |  |
| P2 | complete | S2 |  | 三门 SKIP 审计可观测（R3） |  |  |
| P3 | complete | S3 |  | FORCE_PLANS 强制扫描开关（R4） |  |  |
| P4 | complete | S4, S5 |  | TOP0/121.6 口径统一 + AGENTS.md 纪元（R5/R6） |  |  |
| P5 | complete | S6 |  | 部署薄壳注入 TOP0（R7） |  |  |
| P6 | complete | S7, S8 |  | 回归+重部署+审查收口 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2, VC-3, VC-4, VC-5, VC-6, VC-7, VC-8 |
| R2 | VC-1, VC-2 |
| R3 | VC-3 |
| R4 | VC-4 |
| R5 | VC-5 |
| R6 | VC-6 |
| R7 | VC-7 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 97.10.3 含结构化方向正则；A8 名词表含 端点/SDK/协议（part10 与 vg#11） | grep -c 结构化方向正则 skills/task-discipline/references/critical-rules-discipline-part10.md; grep -c 端点/SDK/协议 skills/task-discipline/references/critical-rules-discipline-part10.md; grep -c 端点/SDK/协议 skills/verification-gate/SKILL.md |  |
| VC-2 | check-complete 纠正提醒恢复全角括号；可用性门块注释改为活动计划确认后 | grep -n 规则 98/97.8 skills/task-planner/scripts/check-complete.sh; grep -n 活动计划确认后 skills/task-planner/scripts/check-complete.sh |  |
| VC-3 | 三门 SKIP 时输出 WARN 审计行并写明须在 decisions 登记理由 | env AVAIL_GATE_SKIP=1 bash skills/task-planner/scripts/check-availability-claims.sh /tmp/noexist 2>&1 ｜ grep WARN; env DECISION_GATE_SKIP=1 bash skills/task-planner/scripts/check-decision-evidence.sh /tmp/noexist 2>&1 ｜ grep WARN; env RESEARCH_FOOTING_SKIP=1 bash skills/task-planner/scripts/check-research-footing.sh /tmp/noexist 2>&1 ｜ grep WARN |  |
| VC-4 | 旧计划 created_at<2026-12-01 在 FORCE_PLANS=1 下实际判定而非 SKIP（DE-22/RF-27/AC-88 三态断言） | bash skills/task-planner/scripts/selftest-decision-evidence.sh 2>&1 ｜ tail -1 ｜ grep -q PASS=22 && bash skills/task-planner/scripts/selftest-research-footing.sh 2>&1 ｜ tail -1 ｜ grep -q PASS=27 && bash skills/task-planner/scripts/selftest-availability-claims.sh 2>&1 ｜ tail -1 ｜ grep -q PASS=88 |  |
| VC-5 | TOP0 与 121.6 仲裁口径一致且 selftest 断言 | bash skills/task-planner/scripts/selftest-rule-121-karpathy.sh 2>&1 ｜ tail -2 |  |
| VC-6 | 仓库根 AGENTS.md 纪元 1-121 且无 1-120 残留 | grep -c 1-120 AGENTS.md; grep -c 1-121 AGENTS.md |  |
| VC-7 | install-stub.sh 含 TOP0；五位部署位 SKILL.md grep TOP0 均≥1；verify 40/0 | grep -c TOP0 skills/task-planner/lib/install-stub.sh; grep -c TOP0 ~/.zcode/skills/task-planner/SKILL.md ~/.claude/skills/task-planner/SKILL.md ~/.config/opencode/skills/task-planner/SKILL.md ~/.cursor/skills/task-planner/SKILL.md ~/.agents/skills/task-planner/SKILL.md |  |
| VC-8 | 全量回归 129 套件零新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --fresh ｜ tail -1 |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 三门 SKIP 审计行 | stderr 行 `[<prefix>] WARN SKIP <ENV>=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）`，rc 仍 0 | VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | FORCE_PLANS 解除 legacy 截止输出 | `[<prefix>] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at=<日期>），判定照常执行` + 正常判据行 | VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | 部署薄壳 SKILL.md TOP0 段 | 薄壳 body 首段区块：`## TOP0 第一原则（Rule 121 编码行为六原则 — 排序优先于一切其它规则）` 位于 `## 核心执行引擎` 之前 | VC-7 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 三门 SKIP 审计行
- **格式**：stderr 行 `[<prefix>] WARN SKIP <ENV>=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）`，rc 仍 0
- **对应 VC**：VC-3

**完整示例（可直接查看）**：

[decision-gate] WARN SKIP DECISION_GATE_SKIP=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）
[decision-gate] SKIP DECISION_GATE_SKIP=1（须在 decisions 登记理由）

**可复用模板（占位符版）**：

`[avail-gate|decision-gate|research-gate] WARN SKIP <ENV>=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）`

### 示例 OE-2 · FORCE_PLANS 解除 legacy 截止输出
- **格式**：`[<prefix>] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at=<日期>），判定照常执行` + 正常判据行
- **对应 VC**：VC-4

**完整示例（可直接查看）**：

[decision-gate] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at=2026-11-01T00:00:00Z），判定照常执行
[decision-gate] FAIL D-1 D1 无依据：rationale 为空或去空白后 < 8 字符

**可复用模板（占位符版）**：

`[decision-gate|research-gate] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at=<ISO>），判定照常执行`

### 示例 OE-3 · 部署薄壳 SKILL.md TOP0 段
- **格式**：薄壳 body 首段区块：`## TOP0 第一原则（Rule 121 编码行为六原则 — 排序优先于一切其它规则）` 位于 `## 核心执行引擎` 之前
- **对应 VC**：VC-7

**完整示例（可直接查看）**：

## TOP0 第一原则（Rule 121 编码行为六原则 — 排序优先于一切其它规则）
动手前先思考→简洁优先→精准改动→先定可验证成功标准再推进→交付必答。冲突仲裁：与任意其它规则冲突以本六原则为准；唯一例外=用户当前显式指令（P0-1）与安全红线（§五）。详见 `${TASK_PLANNER_ROOT}/references/critical-rules.md` 顶部「TOP0 第一原则」区块。

## 核心执行引擎（P0 — 四文件罗盘唯一写入口）

**可复用模板（占位符版）**：

`## TOP0 第一原则…` 区块 + 六原则单行 + 冲突仲裁句 + 指针；必须出现在 `## 核心执行引擎` 之前

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 文档/注释 MINOR 修正（R2）
- **Status:** complete
- **Started:** 
- **Executor:** executor
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 97.10.3 正则/A8 名词/括号/注释（补结构化正则句、名词表补三词、全角括号、注释措辞） | executor | skills/task-discipline/references/critical-rules-discipline-part10.md;skills/verification-gate/SKILL.md;skills/task-planner/scripts/check-complete.sh | VC-1 VC-2 | 15min | 1f/30l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: 三门 SKIP 审计可观测（R3）
- **Status:** complete
- **Started:** 
- **Executor:** executor
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 三门 SKIP WARN 审计行（SKIP 分支统一输出 WARN 审计行；selftest 断言 WARN 存在） | executor | skills/task-planner/scripts/check-availability-claims.sh;skills/task-planner/scripts/check-decision-evidence.sh;skills/task-planner/scripts/check-research-footing.sh;三个 selftest | VC-3 | 25min | 2f/60l/15min | 无 | - [parallel-group:no] | pending |

### Phase 3: FORCE_PLANS 强制扫描开关（R4）
- **Status:** complete
- **Started:** 
- **Executor:** executor
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P3] DECISION/RESEARCH FORCE_PLANS（新增 FORCE_PLANS 环境变量绕过 legacy SKIP；selftest 双向断言） | executor | check-decision-evidence.sh;check-research-footing.sh;两个 selftest | VC-4 | 20min | 2f/50l/15min | 无 | - [parallel-group:no] | pending |

### Phase 4: TOP0/121.6 口径统一 + AGENTS.md 纪元（R5/R6）
- **Status:** complete
- **Started:** 
- **Executor:** executor
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P4] TOP0 与 121.6 口径统一（121.6 对齐 TOP0 全文仲裁；selftest 断言两处一致） | executor | skills/task-planner/references/critical-rules-part05.md;skills/task-planner/scripts/selftest-rule-121-karpathy.sh | VC-5 | 15min | 1f/30l/15min | 无 | - [parallel-group:no] | pending |
| S5 | [P4] AGENTS.md 纪元 1-121（同步 Rules 1-120 → 1-121） | executor | AGENTS.md | VC-6 | 5min | 1f/10l/5min | 无 | - [parallel-group:no] | pending |

### Phase 5: 部署薄壳注入 TOP0（R7）
- **Status:** complete
- **Started:** 
- **Executor:** executor
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P5] install-stub 注入 TOP0 段（四薄壳模板追加 TOP0 区块（与 critical-rules.md 同文）；不破坏既有 ENGINE_BLOCK） | executor | skills/task-planner/lib/install-stub.sh | VC-7 | 20min | 1f/50l/15min | 无 | - [parallel-group:no] | pending |

### Phase 6: 回归+重部署+审查收口
- **Status:** complete
- **Started:** 
- **Executor:** executor
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P6] 零并发全量回归（run-selftests --fresh 零并发） | executor | - | VC-8 | 15min | 1f/5l/5min | 无 | - [parallel-group:no] | pending |
| S8 | [P6] 合并/部署/五位对账/审查（merge --no-ff；install.sh；verify；五位 cmp；独立审查） | executor | - | VC-7 | 40min | 2f/20l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 77ffd7f3db16 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | f4137e93f463 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | ec2d6a9e925e |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | a49770a55160 |  |  |  |  |
| SRC-13 | plans/task-residual-fix-20261201/findings.md | agents-path | pending | 7f60a5cf5746 |  |  |  |  |
| SRC-14 | plans/task-residual-fix-20261201/knowledge-brief.md | agents-path | pending | 1848ee39ffe2 |  |  |  |  |
| SRC-15 | plans/task-residual-fix-20261201/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-residual-fix-20261201/plan-state.json | agents-path | pending | 0b331edafa41 |  |  |  |  |
| SRC-17 | plans/task-residual-fix-20261201/task_plan.md | agents-path | pending | 740f180da5b8 |  |  |  |  |
| SRC-18 | plans/task-residual-fix-20261201/verification.md | agents-path | pending | fb14e93a4a35 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | da8789368c21 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | 9786eeb4ab95 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| isolation/worktree_path | tmp/worktrees/task-residual-fix-20261201 |
| branch | wt/task-residual-fix-20261201 |
| merge_back | 76112d11 merged --no-ff into master |

## Decisions Made
| Decision | Rationale |
|---|---|
| [tier-upgrade] 运行 18 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | 用户 2026-11-24/25 裁决：软阈值15min须联合步骤门(phase complete/findings/delegations) 或 硬阈值45min兜底，零主观判断 |
| 2026-12-01 系统性审计+两步走：Stage-1 止血仅在 worktree wt/task-stage1-stopgap-20261201 执行（不合并/不部署）；授权依据=用户 #1 原话『解决当前项目中的问题…依旧坚持两步解决…先止血 后进行深度解决…主动使用拆分会话』 | 用户要求系统性解决且先止血；保护区修改以隔离 worktree 降低风险，合并/部署待显式确认 |
| Stage-1 三路 executor 在同一 worktree 并行时，S3 的 install/uninstall 改动被并行代理 git reset 回滚；已令其仅重做两文件并禁止 git reset/checkout/stash/clean | 复现了『拆东墙补西墙』的并发版本：同工作区并行未隔离 git 状态；后续深度轨道须独立 worktree |
| Stage-1 worktree 完成并通过定向验收：doc-paths 3/3、registry 5/5、rule121 17/17、plan-audit-gate 24/24、verify-io 6/6；check-complete 隔离 rc=0；verify 35/5 仅 HOME 部署 stub drift（T2，待部署对账）；全量 run-selftests --fresh 后台运行中 | 先止血子集已可复核；合并/部署待用户显式授权，避免源仓已改而部署位未生效 |
| 全量 run-selftests --fresh 在 Stage-1 worktree 结果 129/129 PASS、0 FAIL、run=129 reused=0；与 master 基线一致，零新增 FAIL | 合并前证据：残留下 R2-R7 + Stage-1 止血未引入回归 |
| 他会话并行写入 plans/task-canon-lock-option-legality-20261201/plan-state.json 与 .history 属本任务范围外的外部变更，按 authorized 登记不处置 | 该目录属另一会话在途计划（02:15 持续写入），非本任务改动；本任务 diff 仅含 skills/ 与 AGENTS.md（见 merge 76112d11） |
| 用户 2026-12-01 指令『合并』：已将 wt/task-stage1-stopgap-20261201（含 residual R2-R7 + Stage-1 止血）merge --no-ff 到 master，merge commit 0c30d960；未部署，VC-7（部署位 TOP0/verify 40/0）仍 pending | 用户显式授权合并；按字面只合并不部署，运行环境仍为旧版直到部署 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 建计划时 S-unit granularity 用裸数字（30/60/50），VC-8 未挂到任何 R，git-baseline 未在开工时 snapshot → 收口时被 PLAN-DISPATCH/RVC-COVERAGE/GIT-BASELINE 三门连拦 | 1 | granularity 改为 Nf/Nl/Nmin 且时长≤15min；VC-8 补入 R1 引用；补 snapshot+diff --final；重跑 check-complete 逐门收敛 | 建计划数据前先跑 planctl schema + 读 check-plan-dispatch/RVC/B9 要求；granularity 一律写 Nf/Nl/Nmin 且 ≤15min；每个 VC 必须在至少一条 R 的 vc 列表中出现；开工第一动作 git-baseline snapshot |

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
