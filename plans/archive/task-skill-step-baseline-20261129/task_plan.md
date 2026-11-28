<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-skill-step-baseline-20261129

- task_id: `task-skill-step-baseline-20261129`
- 时间: created_at=2026-11-28T18:40:53Z / updated_at=2026-11-28T20:43:55Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/**,plans/task-skill-step-baseline-20261129/**,AGENTS.md,CLAUDE.md,README_zh.md,todo.json,skills/task-planner/scripts/selftest-skill-step-baseline.sh,skills/task-planner/references/critical-rules.md,skills/task-planner/config/step-baseline-registry.tsv exclude=tmp/**,plans/archive/**

## 🎯 用户需求原文
- **R1（目标）** 把一致性检查/对齐等必要任务列为技能执行步骤，覆盖本仓全部 22 个顶层技能（用户裁决）
- **R2（目标）** 每技能必要步骤=5 步全链：读输入实物/产出回读/一致性对齐核查/验证实跑/收口登记（用户裁决）
- **R3（目标）** 机器门保证步骤不被后续修改静默删除（用户裁决：文本+门+selftest）
- **R4（目标）** selftest 判别性验证：删锚 FAIL / 齐锚 PASS / off-warn 不阻断 / 注册表未安装 WARN
- **R5（目标）** 部署五位（zcode/claude/opencode/cursor/agents）同步生效，端点实际加载新步骤
- **R6（手段）** 约束：单一事实源=共享 SOP+注册表，禁 22 份全文镜像（Rule 82）；注册表为数据源，新增技能零代码接入
- **R7（手段）** 约束：review-library 11 个审查技能本次不加块（已含审查清单/证据要求/输出合约等价载体），列入遗留待裁决

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 把一致性检查/对齐等必要任务列为技能执行步骤，覆盖本仓全部 22 个顶层技能（用户裁决） | VC-2 | step-baseline |
| R2 | 目标 | 每技能必要步骤=5 步全链：读输入实物/产出回读/一致性对齐核查/验证实跑/收口登记（用户裁决） | VC-2 | step-baseline |
| R3 | 目标 | 机器门保证步骤不被后续修改静默删除（用户裁决：文本+门+selftest） | VC-3, VC-4 | gate |
| R4 | 目标 | selftest 判别性验证：删锚 FAIL / 齐锚 PASS / off-warn 不阻断 / 注册表未安装 WARN | VC-4 | selftest |
| R5 | 目标 | 部署五位（zcode/claude/opencode/cursor/agents）同步生效，端点实际加载新步骤 | VC-6 | deploy |
| R6 | 手段 | 约束：单一事实源=共享 SOP+注册表，禁 22 份全文镜像（Rule 82）；注册表为数据源，新增技能零代码接入 | VC-1 | generic |
| R7 | 手段 | 约束：review-library 11 个审查技能本次不加块（已含审查清单/证据要求/输出合约等价载体），列入遗留待裁决 | VC-2 | scope |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 22 个技能 SKILL.md 全部含交付前必要步骤块（4 锚齐备） | bash skills/task-planner/scripts/selftest-skill-step-baseline.sh ｜ grep SB-02 → PASS 四锚 22/22 | R1, R2 |
| G2 | Rule 120 条款+共享 SOP+22 行注册表落地 | grep -c "#### Rule 120" skills/task-planner/references/critical-rules.md → 1；grep -vc "^#" config/step-baseline-registry.tsv → 22 | R6 |
| G3 | 机器门 step_baseline_gate + config 档位 + 判别性 selftest 落地 | selftest-skill-step-baseline.sh Total 6 PASS=6 FAIL=0（含 mutation rc=1 判别） | R3, R4 |
| G4 | 规则索引/区间级联对齐（1-120）与部署五位生效 | grep "Rules 1-120" SKILL.md → 3；五位部署 md-edit-ops 锚=1 且 smart-merge-back IDENTICAL | R5 |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 22 个技能 SKILL.md 全部含交付前必要步骤块（4 锚齐备） | 见下方 ✅ Verification Contract 区块（VC 全集） | S5, S6, S7, S8, S9, S10, S11, S12, S13, S14, S15 | complete |
| G2 |  | Rule 120 条款+共享 SOP+22 行注册表落地 | 见下方 ✅ Verification Contract 区块（VC 全集） | S2, S3, S4 | complete |
| G3 |  | 机器门 step_baseline_gate + config 档位 + 判别性 selftest 落地 | 见下方 ✅ Verification Contract 区块（VC 全集） | S16, S17, S18, S19 | complete |
| G4 |  | 规则索引/区间级联对齐（1-120）与部署五位生效 | 见下方 ✅ Verification Contract 区块（VC 全集） | S20, S21, S22, S23, S24, S25, S29, S32 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1 | 初始化与隔离 |  |  |
| P2 | complete | S2, S3, S4 | VC-1 | 条款+共享SOP+注册表 | 2026-11-28T18:53:59Z |  |
| P3 | complete | S5, S6, S7, S8, S9, S10, S11, S12, S13, S14, S15 | VC-2 | 22 技能步骤块 | 2026-11-28T18:58:33Z |  |
| P4 | complete | S16, S17, S18, S19 | VC-3, VC-4 | 机器门+selftest | 2026-11-28T19:05:01Z |  |
| P5 | complete | S20, S21, S22, S23, S24, S25, S32 | VC-5 | 区间级联对齐 | 2026-11-28T19:09:25Z |  |
| P6 | complete | S26, S27, S28, S29 | VC-6, VC-7 | 回归与部署 | 2026-11-28T19:18:41Z |  |
| P7 | complete | S30, S31 | VC-1, VC-2, VC-3, VC-4, VC-5, VC-6, VC-7 | 终验合并归档 | 2026-11-28T20:26:45Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-2 |
| R2 | VC-2 |
| R3 | VC-3, VC-4 |
| R4 | VC-4 |
| R5 | VC-6 |
| R6 | VC-1 |
| R7 | VC-2 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 注册表 22 条且每条指向真实技能目录（repo 侧 22/22） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-01" && echo PASS | SB-01 PASS: 注册表数据行=22，三列完整，22 技能目录均存在（部署位同脚本 6/0 PASS） |
| VC-2 | 注册表中每个技能 SKILL.md 四锚齐备，输出 22/22 PASS | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-02" && echo PASS | SB-02 PASS: 四锚齐备，命中计数=22 |
| VC-3 | 门判别性实跑：齐锚 enforce rc=0；删一技能锚 rc=1；off/warn rc=0（禁 grep 冒充） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-0[3-5]" ｜ wc -l ｜ grep -qx 3 && echo PASS | SB-03/04/05 PASS：齐锚 enforce rc=0、mutation 删锚 rc=1、off/warn rc=0（mktemp 夹具实跑） |
| VC-4 | selftest-skill-step-baseline.sh 全 PASS 且 0 FAIL | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh >/dev/null 2>&1 && echo PASS | selftest-skill-step-baseline.sh: Total 6 PASS=6 FAIL=0（repo 与 ~/.zcode 部署位各跑一次均 6/0） |
| VC-5 | 规则区间级联对齐：宣言面（排除 # 注释迁移注记）无残留 1-117 声明；唯一白名单=selftest-context-pressure.sh 中「Rules 1-117｜Rules 1-120」兼容别名（正则备选，非纪元宣言）；SKILL.md 含 Rules 1-120 | cd /mnt/data/dev/task-planner-skill && test -z "$(grep -rn 1-117 skills/ AGENTS.md CLAUDE.md README_zh.md 2>/dev/null ｜ grep -vE ":[[:space:]]*#｜<!--" ｜ grep -v "Rules 1-117｜Rules 1-120")" && grep -q "Rules 1-120" skills/task-planner/SKILL.md && echo PASS | grep 1-117 宣言面零残留（唯一白名单=CP c2 兼容别名）+ SKILL.md Rules 1-120 命中 → PASS |
| VC-6 | 五位部署各含四锚+STEP-BASELINE GATE+config 键，逐位 diff 判向零漂移 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do grep -qF "交付前必要步骤" "$d/md-edit-ops/SKILL.md" ｜｜ exit 1; grep -qF "step_baseline_gate" "$d/task-planner/scripts/check-complete.sh" ｜｜ exit 1; grep -qF "step_baseline_enforce" "$d/task-planner/config.json" ｜｜ exit 1; done; echo PASS | 五位（zcode/claude/opencode/cursor/agents）：md-edit-ops 锚=1、task-planner 锚=1、gate=2、key=1；smart-merge-back 报 IDENTICAL |
| VC-7 | 全量 selftest 回归 FAIL 数等于改动前基线（基线执行期记录于 progress） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/run-selftests.sh --fresh 2>&1 ｜ grep -c "^\[FAIL\]" | run-selftests --fresh: Total 125 PASS=124 FAIL=1（唯一 FAIL=selftest-execution-stability，与改动前基线一致，零新增） |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 技能 SKILL.md「交付前必要步骤」块（22 个技能统一结构） | Markdown | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | step-baseline-registry.tsv 注册表（22 行） | TSV | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 技能 SKILL.md「交付前必要步骤」块（22 个技能统一结构）
- **格式**：Markdown
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

## 交付前必要步骤（P0，Rule 120）
产出交付前按 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 目标 MD 当前全文与 ops JSON，禁凭记忆/旧副本作业。
2. [M] 产出回读：Read 改后文件实物，逐条比对预期 edit 结果。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）+多副本 diff 零差异。
4. [M] 验证实跑：`bash scripts/selftest-md-edit-ops.sh`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引同步落盘，禁只执行不记录。

**可复用模板（占位符版）**：

## 交付前必要步骤（P0，Rule 120）
产出交付前按 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read <本技能输入对象> 当前全文，禁凭记忆/旧副本作业。
2. [M] 产出回读：Read <本技能产出文件/数据>，逐条比对预期结果。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）+多副本 diff 零差异。
4. [M] 验证实跑：`<本技能验证命令>`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引同步落盘，禁只执行不记录。

### 示例 OE-2 · step-baseline-registry.tsv 注册表（22 行）
- **格式**：TSV
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

# 列: skill  kind(exec|rule|sat)  verify_hint(- 表示文本断言)
md-edit-ops	exec	scripts/selftest-md-edit-ops.sh
plan-cost-guard	rule	../task-planner/scripts/check-cost-gate.sh
task-discipline	sat	../task-planner/scripts/run-selftests.sh --only discipline

**可复用模板（占位符版）**：

# 列: skill  kind(exec|rule|sat)  verify_hint(- 表示文本断言)
<skill-name>	<exec|rule|sat>	<验证命令 或 ->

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
| S1 | [P1] 初始化+worktree 隔离（init-session 已完成；建 worktree wt/task-skill-step-baseline-20261129） | cli-executor-agent | plans/task-skill-step-baseline-20261129/,tmp/worktrees/task-skill-step-baseline-20261129 | git worktree list 含目标路径 | 15min | 2f/40l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: 条款+共享SOP+注册表
- **Status:** complete
- **Started:** 2026-11-28T18:53:59Z
- **Executor:** executor
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] Rule120 条款（写 Rule 120 全文+交叉锚） | executor | skills/task-planner/references/critical-rules.md | grep -qF Rule_120 critical-rules.md | 15min | 1f/80l/15min | 无 | - [parallel-group:no] | pending |
| S3 | [P2] 共享五步 SOP（写五步定义/证据形态/三类实例化/反例） | executor | skills/task-planner/references/skill-step-baseline.md | test -s skill-step-baseline.md | 15min | 1f/90l/15min | 无 | - [parallel-group:no] | pending |
| S4 | [P2] 注册表 22 行（列 22 技能 kind+verify_hint） | executor | skills/task-planner/config/step-baseline-registry.tsv | grep -vc ^# = 22 | 10min | 1f/25l/10min | 无 | - [parallel-group:no] | pending |

### Phase 3: 22 技能步骤块
- **Status:** complete
- **Started:** 2026-11-28T18:58:33Z
- **Executor:** executor
- [x] V-3.1: VC-2（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] 步骤块 context-corrector+error-fix-prompt-forge（两技能各加交付前必要步骤块(4 锚)） | executor | skills/context-corrector/SKILL.md,skills/error-fix-prompt-forge/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S6 | [P3] 步骤块 iterative-optimizer+longform-continuity（两技能各加交付前必要步骤块(4 锚)） | executor | skills/iterative-optimizer/SKILL.md,skills/longform-continuity/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S7 | [P3] 步骤块 md-edit-ops+media-planner（两技能各加交付前必要步骤块(4 锚)） | executor | skills/md-edit-ops/SKILL.md,skills/media-planner/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S8 | [P3] 步骤块 plan-collab-router+plan-cost-guard（两技能各加交付前必要步骤块(4 锚)） | executor | skills/plan-collab-router/SKILL.md,skills/plan-cost-guard/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S9 | [P3] 步骤块 plan-history-recall+plan-research-router（两技能各加交付前必要步骤块(4 锚)） | executor | skills/plan-history-recall/SKILL.md,skills/plan-research-router/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S10 | [P3] 步骤块 plan-resume+plan-template-advisor（两技能各加交付前必要步骤块(4 锚)） | executor | skills/plan-resume/SKILL.md,skills/plan-template-advisor/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S11 | [P3] 步骤块 plan-template-kit+progress-tracker（两技能各加交付前必要步骤块(4 锚)） | executor | skills/plan-template-kit/SKILL.md,skills/progress-tracker/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S12 | [P3] 步骤块 research-channels+task-discipline（两技能各加交付前必要步骤块(4 锚)） | executor | skills/research-channels/SKILL.md,skills/task-discipline/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S13 | [P3] 步骤块 task-dispatch+task-drift-guard（两技能各加交付前必要步骤块(4 锚)） | executor | skills/task-dispatch/SKILL.md,skills/task-drift-guard/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S14 | [P3] 步骤块 task-planner+todo-skill（两技能各加交付前必要步骤块(4 锚)） | executor | skills/task-planner/SKILL.md,skills/todo-skill/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |
| S15 | [P3] 步骤块 verification-gate+workflow-model-tiers（两技能各加交付前必要步骤块(4 锚)） | executor | skills/verification-gate/SKILL.md,skills/workflow-model-tiers/SKILL.md | grep 4 锚 two files | 10min | 2f/24l/10min | 无 | - [parallel-group:yes] | pending |

### Phase 4: 机器门+selftest
- **Status:** complete
- **Started:** 2026-11-28T19:05:01Z
- **Executor:** executor
- [x] V-4.1: VC-3（Phase 4 验证契约映射）
- [x] V-4.2: VC-4（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S16 | [P4] 门函数 step_baseline_gate（FN BEGIN/END 自包含门+档位解析+调用） | executor | skills/task-planner/scripts/check-complete.sh | grep STEP-BASELINE GATE | 15min | 1f/60l/15min | 无 | - [parallel-group:no] | pending |
| S17 | [P4] config 档位键（加 step_baseline_enforce 属性声明） | executor | skills/task-planner/config.json | jq .properties.step_baseline_enforce | 10min | 1f/12l/10min | 无 | - [parallel-group:no] | pending |
| S18 | [P4] 判别性 selftest（SB-01..06 断言含 mutation） | executor | skills/task-planner/scripts/selftest-skill-step-baseline.sh | bash selftest 全 PASS | 15min | 1f/90l/15min | 无 | - [parallel-group:no] | pending |
| S19 | [P4] selftest 登记 registry（追加一行登记） | executor | skills/task-planner/scripts/selftest-registry.tsv | grep skill-step-baseline registry | 5min | 1f/3l/5min | 无 | - [parallel-group:no] | pending |

### Phase 5: 区间级联对齐
- **Status:** complete
- **Started:** 2026-11-28T19:09:25Z
- **Executor:** executor
- [x] V-5.1: VC-5（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S20 | [P5] SKILL 规则索引 1-120（三处区间+索引行更新） | executor | skills/task-planner/SKILL.md | grep Rules 1-120 | 10min | 1f/15l/10min | 无 | - [parallel-group:no] | pending |
| S21 | [P5] core 边界段口径（边界段核心条数/区间更新） | executor | skills/task-planner/references/critical-rules.md | grep 1-120 critical-rules | 10min | 1f/10l/10min | 无 | - [parallel-group:no] | pending |
| S22 | [P5] AGENTS 区间对齐（两处 Rules 1-116→1-120） | executor | AGENTS.md | grep 1-120 AGENTS.md | 5min | 1f/5l/5min | 无 | - [parallel-group:no] | pending |
| S23 | [P5] CLAUDE 区间对齐（Rules 1-113→1-120） | executor | CLAUDE.md | grep 1-120 CLAUDE.md | 5min | 1f/5l/5min | 无 | - [parallel-group:no] | pending |
| S24 | [P5] README 区间对齐（两处 Rules 1-113→1-120） | executor | README_zh.md | grep 1-120 README_zh.md | 5min | 1f/5l/5min | 无 | - [parallel-group:no] | pending |
| S25 | [P5] EN-06 上界断言（1-117→1-120 断言更新） | executor | skills/task-planner/scripts/selftest-enumerate-first.sh | bash selftest-enumerate-first 全 PASS | 10min | 1f/8l/10min | 无 | - [parallel-group:no] | pending |
| S32 | [P5] 两处区间断言窗口（c1/c2 与 skill_max 正则加 12x 窗口） | executor | skills/task-planner/scripts/selftest-context-pressure.sh,skills/task-planner/scripts/selftest-parallel-scheduling.sh | 两 selftest 全 PASS | 10min | 2f/6l/10min | 无 | - [parallel-group:no] | pending |

### Phase 6: 回归与部署
- **Status:** complete
- **Started:** 2026-11-28T19:18:41Z
- **Executor:** cli-executor-agent
- [x] V-6.1: VC-6（Phase 6 验证契约映射）
- [x] V-6.2: VC-7（Phase 6 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S26 | [P6] 语法与静态检查（bash -n / py_compile / bun build） | cli-executor-agent | skills/task-planner/scripts/check-complete.sh | bash -n rc=0 | 10min | 1f/5l/10min | 无 | - [parallel-group:no] | pending |
| S27 | [P6] install+verify 对账（install --dry-run→install→verify.sh） | cli-executor-agent | skills/task-planner/lib/verify.sh | verify summary 0 fail | 15min | 1f/5l/15min | 无 | - [parallel-group:no] | pending |
| S28 | [P6] 全量 selftest 回归（run-selftests --fresh 与基线对比） | cli-executor-agent | skills/task-planner/scripts/run-selftests.sh | FAIL 数==基线 | 15min | 1f/5l/15min | 无 | - [parallel-group:no] | pending |
| S29 | [P6] 五位部署+diff 判向（--deploy 五位+逐位 diff 判向+实弹跑门） | cli-executor-agent | skills/task-planner/scripts/smart-merge-back.sh,skills/task-planner/scripts/check-complete.sh | 五位四锚+GATE 齐备 | 15min | 2f/10l/15min | 无 | - [parallel-group:no] | pending |

### Phase 7: 终验合并归档
- **Status:** complete
- **Started:** 2026-11-28T20:26:45Z
- **Executor:** executor
- [x] V-7.1: VC-1（Phase 7 验证契约映射）
- [x] V-7.2: VC-2（Phase 7 验证契约映射）
- [x] V-7.3: VC-3（Phase 7 验证契约映射）
- [x] V-7.4: VC-4（Phase 7 验证契约映射）
- [x] V-7.5: VC-5（Phase 7 验证契约映射）
- [x] V-7.6: VC-6（Phase 7 验证契约映射）
- [x] V-7.7: VC-7（Phase 7 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S30 | [P7] VC 全量复验+合并回（VC1-7 复验+merge --no-ff+cleanup） | executor | skills/task-planner/scripts/smart-merge-back.sh | check-complete exit 0 | 15min | 1f/20l/15min | 无 | - [parallel-group:no] | pending |
| S31 | [P7] 归档+索引同步（archive-plan + sync-todos --index） | executor | skills/task-planner/scripts/archive-plan.sh | plans/archive 目录存在 | 10min | 1f/10l/10min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 68be033d5251 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 80ccc11551bd |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 4f31bcd7d8eb |  |  |  |  |
| SRC-13 | plans/task-skill-step-baseline-20261129/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-skill-step-baseline-20261129/knowledge-brief.md | agents-path | pending | 7235c0906be2 |  |  |  |  |
| SRC-15 | plans/task-skill-step-baseline-20261129/notepad-learnings.md | agents-path | pending | 63dda74ef669 |  |  |  |  |
| SRC-16 | plans/task-skill-step-baseline-20261129/plan-state.json | agents-path | pending | ab72ffa59713 |  |  |  |  |
| SRC-17 | plans/task-skill-step-baseline-20261129/task_plan.md | agents-path | pending | 548967d5fbf2 |  |  |  |  |
| SRC-18 | plans/task-skill-step-baseline-20261129/verification.md | agents-path | pending | 13839329adc8 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 838fc9590f4e |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | db9510227e94 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | dc32b3aa2ac6 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | 部署位 / 下游产物 = 由 install.sh / smart-merge-back.sh --deploy 生成的 stub（软链/薄壳/全量副本），是派生物，下次部署会被覆盖 | AGENTS.md:18 | grep -qF 部署位 AGENTS.md | 77ffd7f3db16 | deploy | grep -qF 派生物 AGENTS.md && grep -qF 部署位 AGENTS.md | * | PASS |
| SPEC-2 | critical-rules.md ← Rules 1-113 核心执行约束（规则区间声明须与实态一致） | CLAUDE.md:35 | grep -qE 1-[0-9]+ CLAUDE.md | f4137e93f463 | format | grep -qE Rules.1-[0-9]+ CLAUDE.md | * | PASS |
| SPEC-3 | 103.6 同步完整性审查：修改轮完成且变更集 ≥2 受管文件时，关联面推导四族（字面/引用/部署镜像/断言面）产出同步核对清单，清单全绿才可翻转 Phase complete | skills/task-dispatch/references/critical-rules-dispatch.md:249 | grep -qF 103.6 skills/task-dispatch/references/critical-rules-dispatch.md | 62898eb3b161 | sync | grep -qF 同步完整性审查 skills/task-dispatch/references/critical-rules-dispatch.md | * | PASS |
| SPEC-4 | 84.4 子代理产出复核：subagent 返回 done 后必须 Read 实际文件验证变更，声称完成≠完成 | skills/verification-gate/references/critical-rules-verification.md:17 | grep -qF 84.4 skills/verification-gate/references/critical-rules-verification.md | c44aba02c164 | verify | grep -qF 84.4 skills/verification-gate/references/critical-rules-verification.md | * | PASS |
| SPEC-5 | 每个 selftest-*.sh 必须登记 selftest-registry.tsv（未登记=门视为未注册） | skills/task-planner/scripts/run-selftests.sh:22 | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | 884fa0a2c9d4 | selftest | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | * | PASS |

## 📦 进度产出基线
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| 全量 selftest FAIL 数 | 执行期记录基线 | FAIL count |  | pending |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/**, plans/task-skill-step-baseline-20261129/**, AGENTS.md, CLAUDE.md, README_zh.md, todo.json, skills/task-planner/scripts/selftest-skill-step-baseline.sh, skills/task-planner/references/critical-rules.md, skills/task-planner/config/step-baseline-registry.tsv | tmp/**, plans/archive/** | plan+user | 2026-11-28T20:37:55Z |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 本任务产出物（技能与项目文档） | skills/, skills/task-planner/references/, skills/task-planner/scripts/, skills/task-planner/config/, AGENTS.md, CLAUDE.md, README_zh.md, plans/task-skill-step-baseline-20261129/ | tmp/, plans/archive/ |

## 📋 变更标注表
| 编号 | 对象（文件+锚点） | 类型 | 吸收判定 | 用户原话（逐字） | 依据（证据） | 执行动作 |
|---|---|---|---|---|---|---|
| C1 | critical-rules.md/skill-step-baseline.md/step-baseline-registry.tsv | 增量 |  |  | 用户裁决 D1-D3；Rule 120 | 新增 Rule 120+共享 SOP+22 行注册表（无删除/无替代） |
| C2 | skills/*/SKILL.md x22 | 增量 |  |  | Rule 120.2 | 各追加「交付前必要步骤」小节；task-planner 既有四锚零改动 |
| C3 | check-complete.sh/config.json/4 个 selftest/AGENTS/CLAUDE/README/task-planner SKILL.md | 增量 |  |  | Rule 120.4/120.6；SPEC-2 | 门函数+配置键+断言窗口+区间声明 1-120；CP-09 派生计数 54→55 |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(53e05ce) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P3 | 22 文件批量插块错位/吞锚 | 7 | 3 | 3 | 63 | 逐文件 Read 后 Edit，同批抽查 4 个文件结构；插块锚用 ## 标题+前后文唯一性 |
| P6 | 部署位漂移/误覆盖 | 8 | 2 | 2 | 32 | deploy 前备份+逐位 diff 判向，禁整文件覆盖；verify.sh 对账 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 覆盖范围=全部 22 个顶层技能统一加必要步骤（用户 2026-11-29 裁决） | 避免半套形态；执行型写完整块、规则型写最小块，共用一套 SOP |
| 强制方式=文本步骤+机器门+selftest（用户 2026-11-29 裁决） | 历史纯文本条款被静默丢弃（11-23 对齐门即为修复该缺陷而建），必须有判别性回归保护 |
| 步骤内容=5 步全链（用户 2026-11-29 裁决） | 直接对应产出可靠性全链：读输入→回读→对齐→实跑→登记 |
| 规范基线锁定 5 条：SPEC-1 部署位=派生物(AGENTS.md:18)；SPEC-2 规则区间声明须与实态一致(CLAUDE.md:35)；SPEC-3 同步完整性四族清单(Rule 103.6)；SPEC-4 子代理产出须 Read 复核(Rule 84.4)；SPEC-5 selftest 必须登记 registry。执行期不降级不放宽 | 这 5 条直接约束本任务改法：改源仓必须部署、计数/区间必须对齐、多文件改动必须出四族清单、子代理产出必须复读、新 selftest 必须登记 |
| 执行顺序调整为：先在 worktree 内完成 P5/P6 语法检查+全量回归，再 merge --no-ff 到 master，最后从 master 基线执行 --deploy 五位并 verify 对账 | 部署位只承接已合并基线，避免把未合并 worktree 内容推到 live；与既往「先 merge 后 deploy」判例一致（部署位为派生物，见 SPEC-1） |
| SPEC-1/SPEC-2 的来源文件（AGENTS.md/CLAUDE.md）在本计划 P5 内按任务要求完成 1-120 对齐，sha 随之刷新（68be033d5251→77ffd7f3db16 / 7b4f8ef5a526→f4137e93f463）；非外部篡改、未放宽任何约束 | 规范基线 sha 的本义是检出漂移；该两文件变更属本计划授权范围的区间对齐，故刷新 sha 并登记，执行链其余四门未改阈值 |
| 终验期三处生成型 sidecar（.plan-attestation / .spec-baseline.json / .spec-final.json）的变更为授权状态：attest 重锁与两道 spec 门每次运行重写状态时间戳，属门自身写入契约，非内容漂移；git-baseline 以 state=authorized 登记后放行 | 三文件由门脚本生成且语义 PASS 未变（spec=5/10 pass、attest SHA 已登记）；不登记则 git-baseline 把门自身的幂等写入误判为计划篡改 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 首轮回归 35 FAIL：纪元窗 12x 缺失 + config 键数 54 硬编码 + 新 selftest 无 Total 计数锚 + task-planner SKILL.md 超行预算 1 行 | 1 | 逐脚本扩 12[0-9] 窗口/键数改 55/补 Total/压块至 184 行；不放宽断言 | 跨技能统一纪元/键数断言建议改读注册表或共享常量（遗留项） |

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
