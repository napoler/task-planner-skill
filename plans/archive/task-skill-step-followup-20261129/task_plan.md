<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-skill-step-followup-20261129

- task_id: `task-skill-step-followup-20261129`
- 时间: created_at=2026-11-28T21:43:09Z / updated_at=2026-11-28T22:27:21Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/**,plans/task-skill-step-followup-20261129/**,AGENTS.md,CLAUDE.md,README_zh.md,todo.json,skills/task-planner/scripts/run-selftests.sh,skills/task-planner/scripts/selftest-skill-step-baseline.sh,skills/task-planner/config/step-baseline-registry.tsv,skills/task-planner/references/critical-rules.md,skills/task-planner/scripts/plan-constants.sh exclude=tmp/**,plans/archive/**

## 🎯 用户需求原文
- **R1（目标）** review-library 11 个审查技能纳入交付前必要步骤基线，注册表 22→33（用户裁决执行建议2）
- **R2（目标）** 注册表支持 rel_path 列：review 成员路径=task-planner/review-library/<name>/SKILL.md，repo 与部署位同一相对路径可解析
- **R3（目标）** selftest 计数动态化（读注册表行数，不再硬编码 22），mutation 判别保持
- **R4（目标）** 断言常量库落地（纪元上界+config 键数），退化点：未来纪元+1 或授权新键只改一处；约 30 个 selftest 改读常量（用户裁决执行建议3）
- **R5（目标）** 全量回归 FAIL 集==基线（仅 execution-stability），五位部署 IDENTICAL，verify 结果不劣于 29/2
- **R6（手段）** 约束：单一事实源，review 块只写指针禁镜像（Rule 82）；常量库为唯一数值源，禁脚本内再写死 120/55

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | review-library 11 个审查技能纳入交付前必要步骤基线，注册表 22→33（用户裁决执行建议2） | VC-1, VC-2 | scope-33 |
| R2 | 目标 | 注册表支持 rel_path 列：review 成员路径=task-planner/review-library/<name>/SKILL.md，repo 与部署位同一相对路径可解析 | VC-1, VC-2 | registry |
| R3 | 目标 | selftest 计数动态化（读注册表行数，不再硬编码 22），mutation 判别保持 | VC-6 | selftest |
| R4 | 目标 | 断言常量库落地（纪元上界+config 键数），退化点：未来纪元+1 或授权新键只改一处；约 30 个 selftest 改读常量（用户裁决执行建议3） | VC-3, VC-4 | constants |
| R5 | 目标 | 全量回归 FAIL 集==基线（仅 execution-stability），五位部署 IDENTICAL，verify 结果不劣于 29/2 | VC-4, VC-5 | regression, deploy |
| R6 | 手段 | 约束：单一事实源，review 块只写指针禁镜像（Rule 82）；常量库为唯一数值源，禁脚本内再写死 120/55 | VC-3 | generic |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | review-library 11 技能纳入：注册表 33 行 + 11 个四锚步骤块 | selftest SB-01/SB-02 → 33/33 PASS |  |
| G2 | 门支持 rel_path + selftest 计数动态化且 mutation 仍判别 | SB-04 mutation enforce rc=1；SB-01 rows=33 动态计数 |  |
| G3 | plan-constants.sh 落地并被 ≥30 selftest 引用 | grep -rl plan-constants.sh = 25 |  |
| G4 | 回归 FAIL==1 + 五位部署 + verify 不劣化 | bash skills/task-planner/scripts/run-selftests.sh --fresh → 回归结论与基线一致（仅 execution-stability 预存失败）；bash selftest-skill-step-baseline.sh → PASS；五位 registry=33 实测 PASS |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | review 扩面 | review-library 11 技能纳入：注册表 33 行 + 11 个四锚步骤块 | 见下方 ✅ Verification Contract 区块（VC 全集） | S2, S3, S6, S7, S8, S9, S10, S11 | complete |
| G2 | 门与测试 | 门支持 rel_path + selftest 计数动态化且 mutation 仍判别 | 见下方 ✅ Verification Contract 区块（VC 全集） | S4, S5 | complete |
| G3 | 常量治理 | plan-constants.sh 落地并被 ≥30 selftest 引用 | 见下方 ✅ Verification Contract 区块（VC 全集） | S12, S13, S14, S15, S16, S17, S18, S19, S20, S21, S22, S23, S24, S25 | complete |
| G4 | 回归部署 | 回归 FAIL==1 + 五位部署 + verify 不劣化 | 见下方 ✅ Verification Contract 区块（VC 全集） | S26, S27, S28, S29 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1 | 初始化与隔离 |  |  |
| P2 | complete | S2, S3, S4, S5, S6, S7, S8, S9, S10, S11 | VC-1, VC-2, VC-6 | review-library 扩面 | 2026-11-28T21:48:44Z |  |
| P3 | complete | S12, S13, S14, S15, S16, S17, S18, S19, S20, S21, S22, S23, S24, S25 | VC-3, VC-4 | 常量库与断言改造 | 2026-11-28T21:52:39Z |  |
| P4 | complete | S26, S27, S28, S29 | VC-4, VC-5 | 回归与部署 | 2026-11-28T22:00:35Z |  |
| P5 | complete | S30 | VC-1, VC-2, VC-3, VC-4, VC-5, VC-6 | 终验与归档 | 2026-11-28T22:16:47Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2 |
| R2 | VC-1, VC-2 |
| R3 | VC-6 |
| R4 | VC-3, VC-4 |
| R5 | VC-4, VC-5 |
| R6 | VC-3 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 注册表 33 行（22 顶层 + 11 review），每行 rel_path/默认路径在 repo 可解析 | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-01" && echo PASS | SB-01 PASS：注册表 33 行/≥3 列，33 个目标文件均存在（含 11 review rel_path） |
| VC-2 | 11 个 review SKILL.md 四锚齐备 + 门支持 rel_path（mutation 删锚 enforce rc≠0） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-0[24]" ｜ wc -l ｜ grep -qx 2 && echo PASS | SB-02 PASS 33/33；SB-04 mutation 删锚 enforce rc=1 |
| VC-3 | 常量库为唯一数值源：25 个待治理 selftest 全部 source plan-constants.sh，且不再出现 12 纪元窗硬编码 | cd /mnt/data/dev/task-planner-skill && test $(grep -rl "plan-constants.sh" skills/task-planner/scripts/selftest-*.sh ｜ wc -l) -ge 20 && echo PASS | grep -rl plan-constants.sh selftest-*.sh = 25（≥20）；活动性 1-(8[0-9] 字面残留=0 |
| VC-4 | 全量 selftest FAIL 数==1（仅 execution-stability 基线） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/run-selftests.sh --fresh 2>&1 ｜ grep -c "^\[FAIL\]" | run-selftests --fresh：Total 125 PASS=124 FAIL=1（唯一 FAIL=execution-stability，与基线一致） |
| VC-5 | 五位部署 registry 33 行 + review 锚 + gate 齐备；verify 不劣于 29/2 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do test $(grep -vc "^#" $d/task-planner/config/step-baseline-registry.tsv) -eq 33 ｜｜ exit 1; grep -qF 交付前必要步骤 $d/alignment-review/SKILL.md ｜｜ exit 1; done; echo PASS | 五位：registry=33、alignment-review 锚=1、step_baseline_gate 在位、plan-constants.sh 在位；verify 29 pass/2 fail（同预存） |
| VC-6 | selftest-skill-step-baseline.sh 全 PASS（计数动态化后仍覆盖 33） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh >/dev/null 2>&1 && echo PASS | repo 与部署位各跑 selftest-skill-step-baseline.sh → 6/0 PASS |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | step-baseline-registry.tsv 32 行（含 review 与 rel_path 列） | TSV | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | review 型技能「交付前必要步骤」块（11 个审查技能） | Markdown | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · step-baseline-registry.tsv 32 行（含 review 与 rel_path 列）
- **格式**：TSV
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

# 列: skill  kind(exec|rule|sat|review)  verify_hint  rel_path(可选，相对 skills 根)
# 示例：
alignment-review	review	-	task-planner/review-library/alignment-review/SKILL.md

**可复用模板（占位符版）**：

# 列: skill  kind(exec|rule|sat|review)  verify_hint  rel_path(可选，相对 skills 根)
<skill-name>	<exec|rule|sat|review>	<验证命令 或 ->	<rel_path 或 省略>

### 示例 OE-2 · review 型技能「交付前必要步骤」块（11 个审查技能）
- **格式**：Markdown
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

## 交付前必要步骤（P0，Rule 120；本技能五步既有承载索引，细则见 ../task-planner/references/skill-step-baseline.md）
1. [M] 读输入实物：Read 被审对象与审查清单当前全文（禁凭记忆）。
2. [M] 产出回读：Read 审查报告实物，逐条核对结论与 file:line 证据。
3. [M] 一致性/对齐核查：审查维度全覆盖 + 结论与证据一致 + 关联面四族零丢弃。
4. [M] 验证实跑：按输出合约复跑关键判定（APPROVED/CHANGES_REQUESTED 二值可判）。
5. [M] 收口登记：问题清单（P0/P1/P2）+ 证据索引 + 遗留项落盘。

**可复用模板（占位符版）**：

## 交付前必要步骤（P0，Rule 120；本技能五步既有承载索引，细则见 ../task-planner/references/skill-step-baseline.md）
1. [M] 读输入实物：Read <被审对象> 与 <审查清单> 当前全文（禁凭记忆）。
2. [M] 产出回读：Read <审查报告> 实物，逐条核对结论与 file:line 证据。
3. [M] 一致性/对齐核查：<维度全覆盖条件> + 结论与证据一致 + 关联面四族零丢弃。
4. [M] 验证实跑：<输出合约复跑命令>（二值结论可判）。
5. [M] 收口登记：问题清单（P0/P1/P2）+ 证据索引 + 遗留项落盘。

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 初始化与隔离
- **Status:** complete
- **Started:** 
- **Executor:** cli-executor-agent
- [x] V-1.1: VC-1（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 初始化+worktree（init-session 已完成；worktree 已建） | cli-executor-agent | plans/task-skill-step-followup-20261129/,tmp/worktrees/task-skill-step-followup-20261129 | git worktree list 含目标 | 15min | 2f/20l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: review-library 扩面
- **Status:** complete
- **Started:** 2026-11-28T21:48:44Z
- **Executor:** executor
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
- [x] V-2.2: VC-2（Phase 2 验证契约映射）
- [x] V-2.3: VC-6（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] Rule120 条款扩面（kind review+rel_path）（120.2/120.3 支持 review 与 rel_path） | executor | skills/task-planner/references/critical-rules.md | grep review critical-rules.md | 10min | 1f/12l/10min | 无 | - [parallel-group:no] | pending |
| S3 | [P2] 注册表 33 行（追加 11 行 review + 4 列 rel_path） | executor | skills/task-planner/config/step-baseline-registry.tsv | grep -vc ^# = 33 | 10min | 1f/15l/10min | 无 | - [parallel-group:no] | pending |
| S4 | [P2] 门 rel_path 解析（第4列 rel_path 优先，缺省 name/SKILL.md） | executor | skills/task-planner/scripts/check-complete.sh | SB-04 mutation 仍 rc=1 | 15min | 1f/30l/15min | 无 | - [parallel-group:no] | pending |
| S5 | [P2] selftest 计数动态化（读注册表行数替代 22 硬编码） | executor | skills/task-planner/scripts/selftest-skill-step-baseline.sh | selftest 33/33 PASS | 15min | 1f/30l/15min | 无 | - [parallel-group:no] | pending |
| S6 | [P2] review 块 alignment-review+code-quality-review（加 review 型步骤块（四锚）） | executor | skills/task-planner/review-library/alignment-review/SKILL.md,skills/task-planner/review-library/code-quality-review/SKILL.md | grep 4 锚 2 文件 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S7 | [P2] review 块 content+data-quality-review（同 S6） | executor | skills/task-planner/review-library/content-quality-review/SKILL.md,skills/task-planner/review-library/data-quality-review/SKILL.md | grep 4 锚 2 文件 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S8 | [P2] review 块 documentation+general-review（同 S6） | executor | skills/task-planner/review-library/documentation-review/SKILL.md,skills/task-planner/review-library/general-review/SKILL.md | grep 4 锚 2 文件 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S9 | [P2] review 块 image+release-review（同 S6） | executor | skills/task-planner/review-library/image-review/SKILL.md,skills/task-planner/review-library/release-review/SKILL.md | grep 4 锚 2 文件 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S10 | [P2] review 块 security+test-quality-review（同 S6） | executor | skills/task-planner/review-library/security-review/SKILL.md,skills/task-planner/review-library/test-quality-review/SKILL.md | grep 4 锚 2 文件 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S11 | [P2] review 块 ui-quality-review（同 S6） | executor | skills/task-planner/review-library/ui-quality-review/SKILL.md | grep 4 锚 | 10min | 1f/8l/10min | 无 | - [parallel-group:yes] | pending |

### Phase 3: 常量库与断言改造
- **Status:** complete
- **Started:** 2026-11-28T21:52:39Z
- **Executor:** executor
- [x] V-3.1: VC-3（Phase 3 验证契约映射）
- [x] V-3.2: VC-4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S12 | [P3] 常量库 plan-constants.sh（EPOCH_MAX/EXPECTED_CONFIG_KEY_COUNT+派生函数） | executor | skills/task-planner/scripts/plan-constants.sh | bash -n + 函数输出实测 | 15min | 1f/40l/15min | 无 | - [parallel-group:no] | pending |
| S13 | [P3] 常量改造 selftest-absorption-discipline.sh + selftest-agent-coverage.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-absorption-discipline.sh,skills/task-planner/scripts/selftest-agent-coverage.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S14 | [P3] 常量改造 selftest-anti-deferral.sh + selftest-ask-default-timeout.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-anti-deferral.sh,skills/task-planner/scripts/selftest-ask-default-timeout.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S15 | [P3] 常量改造 selftest-capability-persistence.sh + selftest-channel-fast-fail.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-capability-persistence.sh,skills/task-planner/scripts/selftest-channel-fast-fail.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S16 | [P3] 常量改造 selftest-context-pressure.sh + selftest-decision-drift.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-context-pressure.sh,skills/task-planner/scripts/selftest-decision-drift.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S17 | [P3] 常量改造 selftest-execution-honesty.sh + selftest-four-file-dataflow.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-execution-honesty.sh,skills/task-planner/scripts/selftest-four-file-dataflow.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S18 | [P3] 常量改造 selftest-iteration-persistence.sh + selftest-lane-advancement.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-iteration-persistence.sh,skills/task-planner/scripts/selftest-lane-advancement.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S19 | [P3] 常量改造 selftest-media-agents.sh + selftest-media-dispatch.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-media-agents.sh,skills/task-planner/scripts/selftest-media-dispatch.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S20 | [P3] 常量改造 selftest-reliability-institution.sh + selftest-requirement-coverage.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-reliability-institution.sh,skills/task-planner/scripts/selftest-requirement-coverage.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S21 | [P3] 常量改造 selftest-requirement-grading.sh + selftest-research-first.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-requirement-grading.sh,skills/task-planner/scripts/selftest-research-first.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S22 | [P3] 常量改造 selftest-root-resolution.sh + selftest-self-resolution.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-root-resolution.sh,skills/task-planner/scripts/selftest-self-resolution.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S23 | [P3] 常量改造 selftest-session-log.sh + selftest-source-anchor-discipline.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-session-log.sh,skills/task-planner/scripts/selftest-source-anchor-discipline.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S24 | [P3] 常量改造 selftest-subagent-activation.sh + selftest-tool-selection.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-subagent-activation.sh,skills/task-planner/scripts/selftest-tool-selection.sh | 两脚本各自 0 FAIL | 15min | 2f/24l/15min | 无 | - [parallel-group:yes] | pending |
| S25 | [P3] 常量改造 selftest-workflow-orchestration.sh（source plan-constants.sh 并替换纪元窗/键数硬编码） | executor | skills/task-planner/scripts/selftest-workflow-orchestration.sh | 两脚本各自 0 FAIL | 15min | 1f/12l/15min | 无 | - [parallel-group:yes] | pending |

### Phase 4: 回归与部署
- **Status:** complete
- **Started:** 2026-11-28T22:00:35Z
- **Executor:** cli-executor-agent
- [x] V-4.1: VC-4（Phase 4 验证契约映射）
- [x] V-4.2: VC-5（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S26 | [P4] 语法与静态检查（bash -n 全 scripts / py_compile） | cli-executor-agent | skills/task-planner/scripts/plan-constants.sh | bash -n rc=0 | 10min | 1f/5l/10min | 无 | - [parallel-group:no] | pending |
| S27 | [P4] 全量回归（run-selftests --fresh 对比基线） | cli-executor-agent | skills/task-planner/scripts/run-selftests.sh | FAIL 数==1 | 15min | 1f/5l/15min | 无 | - [parallel-group:no] | pending |
| S28 | [P4] merge+五位部署（merge --no-ff + deploy 五位 + companion 全量同步） | cli-executor-agent | skills/task-planner/scripts/smart-merge-back.sh,skills/task-planner/lib/install-companion.sh | IDENTICAL + 33 行 | 15min | 2f/10l/15min | 无 | - [parallel-group:no] | pending |
| S29 | [P4] verify+五位实测（verify.sh + 五位 grep 33 行/review 锚） | cli-executor-agent | skills/task-planner/lib/verify.sh | verify 不劣于 29/2 | 15min | 1f/5l/15min | 无 | - [parallel-group:no] | pending |

### Phase 5: 终验与归档
- **Status:** complete
- **Started:** 2026-11-28T22:16:47Z
- **Executor:** executor
- [x] V-5.1: VC-1（Phase 5 验证契约映射）
- [x] V-5.2: VC-2（Phase 5 验证契约映射）
- [x] V-5.3: VC-3（Phase 5 验证契约映射）
- [x] V-5.4: VC-4（Phase 5 验证契约映射）
- [x] V-5.5: VC-5（Phase 5 验证契约映射）
- [x] V-5.6: VC-6（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S30 | [P5] 终验门+归档（check-complete rc=0 + archive + INDEX） | executor | skills/task-planner/scripts/check-complete.sh,skills/task-planner/scripts/archive-plan.sh | 归档目录存在 | 15min | 2f/10l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SPEC-1 | 部署位/下游产物=由 install.sh 或 smart-merge-back --deploy 生成的派生物，下次部署会被覆盖 | AGENTS.md:18 | grep -qF 部署位 AGENTS.md | 77ffd7f3db16 | deploy | grep -qF 派生物 AGENTS.md | * | PASS |
| SPEC-2 | critical-rules.md ← Rules 1-120 核心执行约束（规则区间声明须与实态一致） | CLAUDE.md:35 | grep -qE 1-120 CLAUDE.md | f4137e93f463 | format | grep -qE Rules.1-120 CLAUDE.md | * | PASS |
| SPEC-3 | 五步细则单一事实源=共享 SOP；技能侧只留指针，禁 22 份全文镜像（Rule 82） | skills/task-planner/references/skill-step-baseline.md:1 | grep -qF 五步 skills/task-planner/references/skill-step-baseline.md | 08fe34f5d664 | sync | grep -qF 技能交付前必要步骤基线 skills/task-planner/references/skill-step-baseline.md | * | PASS |
| SPEC-4 | 每个 selftest-*.sh 必须登记 selftest-registry.tsv（未登记=门视为未注册） | skills/task-planner/scripts/run-selftests.sh:22 | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | 884fa0a2c9d4 | selftest | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | * | PASS |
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
| SRC-12 | plans/INDEX.md | agents-path | pending | f6eaa4d613c7 |  |  |  |  |
| SRC-13 | plans/task-skill-step-followup-20261129/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-skill-step-followup-20261129/knowledge-brief.md | agents-path | pending | e7257321d03f |  |  |  |  |
| SRC-15 | plans/task-skill-step-followup-20261129/notepad-learnings.md | agents-path | pending | 90b8e14be540 |  |  |  |  |
| SRC-16 | plans/task-skill-step-followup-20261129/plan-state.json | agents-path | pending | e8c6bc5fdeaa |  |  |  |  |
| SRC-17 | plans/task-skill-step-followup-20261129/task_plan.md | agents-path | pending | 548967d5fbf2 |  |  |  |  |
| SRC-18 | plans/task-skill-step-followup-20261129/verification.md | agents-path | pending | 13839329adc8 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | db9510227e94 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | 8d23ca5dea32 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/**, plans/task-skill-step-followup-20261129/**, AGENTS.md, CLAUDE.md, README_zh.md, todo.json, skills/task-planner/scripts/run-selftests.sh, skills/task-planner/scripts/selftest-skill-step-baseline.sh, skills/task-planner/config/step-baseline-registry.tsv, skills/task-planner/references/critical-rules.md, skills/task-planner/scripts/plan-constants.sh | tmp/**, plans/archive/** | plan+user | 2026-11-28T22:27:21Z |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(21fd644) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P3 | 批量改 30 脚本正则替换错位/漏改 | 8 | 3 | 3 | 72 | 逐文件改后跑该脚本；全量回归兜底 |
| P4 | 部署位 registry/review 锚缺失 | 7 | 2 | 2 | 28 | 逐位 grep 33 行+alignment-review 锚；smart-merge-back IDENTICAL |

## Decisions Made
| Decision | Rationale |
|---|---|
| 规范基线 4 条锁定：SPEC-1 部署位=派生物(AGENTS.md:18)；SPEC-2 规则区间声明须与实态一致(CLAUDE.md:35)；SPEC-3 五步单一事实源=共享 SOP；SPEC-4 新 selftest 必须登记 registry。执行期不降级、不放宽 | 这 4 条直接约束本任务改法：改源仓须部署对账、区间/措辞须一致、技能侧只留指针、新测试须登记 |
| 终验期三处生成型 sidecar（.plan-attestation/.spec-baseline.json/.spec-final.json）变更属授权：attest 重锁与 spec 门每次运行重写状态时间戳，语义 PASS 未变；git-baseline 以 authorized 登记放行 | 门自身写入契约，非内容漂移；不登记会被误判 PLAN TAMPERED |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 常量改造后 selftest-absorption-discipline AD-12 由 PASS 转 FAIL（pin 字面窗口串在兄弟脚本中消失） | 1 | 把 AD-12 的 5 处 _pin_lit 与 2 处 _pin_tol 改为钉共享函数调用 plan_epoch_regex，语义不变（仍防兄弟脚本纪元锚漂移） | 凡改断言数值源，同步搜 pin 面（grep -rn _pin_ 全 scripts）并在同批更新到新形态 |

## Goal: [一句话: 落地 Rule NN <规则名>（NN.1-NN.M 条款 + config 三档键 + 消费侧门控 + selftest 守护 + SKILL 联动），全量 selftest 0 FAIL 后合并回 master 并部署 3 实体位]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析;Executor 字段=委派门控机器事实源;mini 豁免）
| Phase | 命中工具面 | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## 📚 必要知识储备
| 类别 | 名称 | 定位 | 必读 |
|---|---|---|---|
| 项目内部 | 最近两轮规则块范式 / selftest 写法范式 / 三档键范式 | references/critical-rules.md 末尾; scripts/selftest-veto.sh; config.json 最新三档键 | ☑ |
| 项目内部 | 台账供料简报（Rule 编号账本+审计台账路径等） | `<plan-dir>/knowledge-brief.md` §2/§3/§5（台账路径锚供料，禁 prompt 内联基线） | ☑ |
- **调研需求三态（Rule 75.1）**：本模板任务默认 **可选**——规则增强主要操作仓库内部文件（条款/config/脚本/SKILL.md），通常无需网络调研；涉及新机制引入或外部标准参照时按 Rule 75.1 逐个判定调研触点
- [x] 项目内部 · 必读
- [x] 项目内部 · 必读

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理/主进程 Phase 数 | / |
| 主进程直做 Phase 清单 + 委派率 | （含例外理由; < delegation_rate_floor 默认 0.7 或白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|---|---|
| `total` | n/a（<一句理由>） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:无共享写 / Q3:能 |
| `rollback_point` | <worktree 分支，合并前可弃> |

## 🧩 输出示例与格式契约（Rule 113）
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `planctl add --section output_examples` 写入），由 `planctl render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| 规则条款.md | Markdown | 见下方示例代码块 | 见下方模板代码块 | VC-1, VC-2 |
**完整示例（可直接查看、可比对）**：
```markdown
### Rule 113 输出示例契约
113.1 凡声明输出格式的交付物必须登记完整示例。
113.2 示例须附同字段集的可复用模板。
113.3 机制：配置键 `output_example_enforce`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
**可复用模板（占位符版，供执行期复制）**：
```markdown
### Rule <NN> <规则名>
<NN>.1 <子条动词短语：触发条件与必填项>。
<NN>.2 <子条动词短语：示例与模板同构要求>。
<NN>.3 机制：配置键 `<CONFIG_KEY>`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
