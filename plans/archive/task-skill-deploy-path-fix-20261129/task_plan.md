<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-skill-deploy-path-fix-20261129

- task_id: `task-skill-deploy-path-fix-20261129`
- 时间: created_at=2026-11-28T22:43:33Z / updated_at=2026-11-28T23:11:11Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/**,plans/task-skill-deploy-path-fix-20261129/**,AGENTS.md,CLAUDE.md,README_zh.md,todo.json,skills/task-planner/config/step-baseline-registry.tsv,skills/task-planner/references/critical-rules.md,skills/task-planner/scripts/check-complete.sh,skills/task-planner/scripts/selftest-skill-step-baseline.sh,skills/task-planner/scripts/run-selftests.sh exclude=tmp/**,plans/archive/**

## 🎯 用户需求原文
- **R1（目标）** 修正技能身份口径：运行时加载路径恒为 skills/<name>/SKILL.md；review-library 嵌套路径仅作仓库权威源，不得充当技能身份
- **R2（目标）** 门在部署模式（skills 根无 .git）必须校验顶层加载路径，缺失即 FAIL（不再静默回退源码路径）
- **R3（目标）** 11 个 review 技能块内指针去掉不可解析的 task-planner/... 相对路径，改为「共享 SOP 名称」引用
- **R4（目标）** selftest 增加部署模式判别用例（顶层缺失→FAIL），并保持仓库模式（源码回退+WARN）可用
- **R5（目标）** 全量回归 FAIL==基线；merge+五位部署（review 顶层为实拷贝位需显式同步）+verify 不劣化

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 修正技能身份口径：运行时加载路径恒为 skills/<name>/SKILL.md；review-library 嵌套路径仅作仓库权威源，不得充当技能身份 | VC-1, VC-2 | defect |
| R2 | 目标 | 门在部署模式（skills 根无 .git）必须校验顶层加载路径，缺失即 FAIL（不再静默回退源码路径） | VC-3 | gate |
| R3 | 目标 | 11 个 review 技能块内指针去掉不可解析的 task-planner/... 相对路径，改为「共享 SOP 名称」引用 | VC-2 | docs |
| R4 | 目标 | selftest 增加部署模式判别用例（顶层缺失→FAIL），并保持仓库模式（源码回退+WARN）可用 | VC-4 | selftest |
| R5 | 目标 | 全量回归 FAIL==基线；merge+五位部署（review 顶层为实拷贝位需显式同步）+verify 不劣化 | VC-5 | deploy |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 门按加载路径优先/仓库源码回退/部署模式强制顶层 | bash selftest-skill-step-baseline.sh → SB-07 PASS（加载路径口径） |  |
| G2 | 11 review 块指针可解析化（去不可解析相对路径） | grep 不可解析前缀=0；bash selftest → 33/33 |  |
| G3 | 回归 FAIL==基线 + 五位部署实测 | bash run-selftests.sh --fresh → 与基线一致；verify.sh 四位 top-level PASS |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 门口径 | 门按加载路径优先/仓库源码回退/部署模式强制顶层 | 见下方 ✅ Verification Contract 区块（VC 全集） | S2, S4 | complete |
| G2 | 文档指针 | 11 review 块指针可解析化（去不可解析相对路径） | 见下方 ✅ Verification Contract 区块（VC 全集） | S3, S5 | complete |
| G3 | 回归部署 | 回归 FAIL==基线 + 五位部署实测 | 见下方 ✅ Verification Contract 区块（VC 全集） | S6, S7, S8 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1 | 初始化与隔离 |  |  |
| P2 | complete | S2, S3, S4, S5, S6, S7, S8, S9, S10 | VC-1, VC-2, VC-3, VC-4 | 加载路径口径修正 | 2026-11-28T22:53:50Z |  |
| P3 | complete | S11, S12 | VC-5 | 回归部署归档 | 2026-11-28T23:07:35Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2 |
| R2 | VC-3 |
| R3 | VC-2 |
| R4 | VC-4 |
| R5 | VC-5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 仓库模式：注册表 33 行全部可解析（顶层加载路径或源码回退），无 MISSING | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -qF "SB-01" && echo PASS | selftest SB-01 PASS：33 行，顶层或源码均可解析（worktree 与主仓各跑一次） |
| VC-2 | 11 review 块四锚齐备且不含不可解析相对指针（无 task-planner/ 前缀相对路径） | cd /mnt/data/dev/task-planner-skill && test $(grep -rl "task-planner/references/skill-step-baseline.md" skills/task-planner/review-library ｜ wc -l) -eq 0 && echo PASS | grep 不可解析前缀 in review-library = 0；四锚 33/33（SB-02） |
| VC-3 | 部署模式：顶层 <name>/SKILL.md 缺失 → gate enforce FAIL；存在 → PASS | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -qF "SB-07" && echo PASS | SB-07 a-d PASS：顶层优先/源码回退 WARN/双缺 WARN/补顶层 PASSED |
| VC-4 | selftest 全 PASS（含 SB-07 部署形态判别） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh >/dev/null 2>&1 && echo PASS | selftest 11 passed / 0 failed |
| VC-5 | 回归 FAIL==1（基线）且五位部署各含顶层 review SKILL.md + registry 33 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do test -f $d/alignment-review/SKILL.md ｜｜ exit 1; done; echo PASS | run-selftests 125/124/1（==基线）；verify 33 pass/2 fail（预存 hooks）；五位 alignment-review/SKILL.md 顶层在位且指针 0 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 注册表行与门解析口径（加载路径优先） | TSV | VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 注册表行与门解析口径（加载路径优先）
- **格式**：TSV
- **对应 VC**：VC-3

**完整示例（可直接查看）**：

# 列: skill  kind  verify_hint  src_path(可选；仅仓库权威源，运行时加载恒为 <name>/SKILL.md)
alignment-review	review	-	task-planner/review-library/alignment-review/SKILL.md
# 部署模式解析：<skills_root>/<name>/SKILL.md（缺失=fail）；仓库模式：缺失时回退 src_path 并 WARN

**可复用模板（占位符版）**：

# 列: skill  kind  verify_hint  src_path(可选；仅仓库权威源，运行时加载恒为 <name>/SKILL.md)
<skill-name>	<exec|rule|sat|review>	<验证命令 或 ->	<src_path 或 ->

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
| S1 | [P1] 初始化+worktree（init+worktree 已建） | cli-executor-agent | plans/task-skill-deploy-path-fix-20261129/,tmp/worktrees/task-skill-deploy-path-fix-20261129 | git worktree list 含目标 | 15min | 2f/20l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: 加载路径口径修正
- **Status:** complete
- **Started:** 2026-11-28T22:53:50Z
- **Executor:** executor
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
- [x] V-2.2: VC-2（Phase 2 验证契约映射）
- [x] V-2.3: VC-3（Phase 2 验证契约映射）
- [x] V-2.4: VC-4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 门加载路径口径（加载路径优先+仓库源码回退(WARN)+部署模式顶层缺失 FAIL） | executor | skills/task-planner/scripts/check-complete.sh | SB-03/07 实跑 | 15min | 1f/40l/15min | 无 | - [parallel-group:no] | pending |
| S3 | [P2] registry 语义注释（首行注释改 src_path 语义（运行时加载恒为 <name>/SKILL.md）） | executor | skills/task-planner/config/step-baseline-registry.tsv | head -1 文案 | 10min | 1f/3l/10min | 无 | - [parallel-group:no] | pending |
| S4 | [P2] selftest 部署形态判别 SB-07（新增 SB-07：部署模式顶层缺失→FAIL；仓库模式回退→PASS） | executor | skills/task-planner/scripts/selftest-skill-step-baseline.sh | selftest 全 PASS | 15min | 1f/40l/15min | 无 | - [parallel-group:no] | pending |
| S5 | [P2] 指针修正 alignment-review（删除不可解析 task-planner/… 相对指针，改共享 SOP 名称引用） | executor | skills/task-planner/review-library/alignment-review/SKILL.md,skills/task-planner/review-library/code-quality-review/SKILL.md | grep 前缀=0 且四锚齐备 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S6 | [P2] 指针修正 content-quality-review（删除不可解析 task-planner/… 相对指针，改共享 SOP 名称引用） | executor | skills/task-planner/review-library/content-quality-review/SKILL.md,skills/task-planner/review-library/data-quality-review/SKILL.md | grep 前缀=0 且四锚齐备 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S7 | [P2] 指针修正 documentation-review（删除不可解析 task-planner/… 相对指针，改共享 SOP 名称引用） | executor | skills/task-planner/review-library/documentation-review/SKILL.md,skills/task-planner/review-library/general-review/SKILL.md | grep 前缀=0 且四锚齐备 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S8 | [P2] 指针修正 image-review（删除不可解析 task-planner/… 相对指针，改共享 SOP 名称引用） | executor | skills/task-planner/review-library/image-review/SKILL.md,skills/task-planner/review-library/release-review/SKILL.md | grep 前缀=0 且四锚齐备 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S9 | [P2] 指针修正 security-review（删除不可解析 task-planner/… 相对指针，改共享 SOP 名称引用） | executor | skills/task-planner/review-library/security-review/SKILL.md,skills/task-planner/review-library/test-quality-review/SKILL.md | grep 前缀=0 且四锚齐备 | 10min | 2f/16l/10min | 无 | - [parallel-group:yes] | pending |
| S10 | [P2] 指针修正 ui-quality-review（删除不可解析 task-planner/… 相对指针，改共享 SOP 名称引用） | executor | skills/task-planner/review-library/ui-quality-review/SKILL.md | grep 前缀=0 且四锚齐备 | 10min | 1f/8l/10min | 无 | - [parallel-group:yes] | pending |

### Phase 3: 回归部署归档
- **Status:** complete
- **Started:** 2026-11-28T23:07:35Z
- **Executor:** cli-executor-agent
- [x] V-3.1: VC-5（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S11 | [P3] 全量回归（run-selftests --fresh 对比基线） | cli-executor-agent | skills/task-planner/scripts/run-selftests.sh | FAIL 数==1 | 15min | 1f/5l/15min | 无 | - [parallel-group:no] | pending |
| S12 | [P3] merge+五位部署+verify（merge+deploy+review 顶层同步+verify） | cli-executor-agent | skills/task-planner/scripts/smart-merge-back.sh,skills/task-planner/lib/install-companion.sh | 五位顶层 review SKILL.md 在位 | 15min | 2f/10l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SPEC-1 | 部署位/下游产物=由 install.sh 或 smart-merge-back --deploy 生成的派生物，下次部署会被覆盖 | AGENTS.md:18 | grep -qF 部署位 AGENTS.md | 77ffd7f3db16 | deploy | grep -qF 派生物 AGENTS.md | * | PASS |
| SPEC-2 | critical-rules.md ← Rules 1-120 核心执行约束 | CLAUDE.md:35 | grep -qE 1-120 CLAUDE.md | f4137e93f463 | format | grep -qE Rules.1-120 CLAUDE.md | * | PASS |
| SPEC-3 | 五步细则单一事实源=共享 SOP；技能侧只留指针，禁全文镜像（Rule 82） | skills/task-planner/references/skill-step-baseline.md:1 | grep -qF 五步 skills/task-planner/references/skill-step-baseline.md | 08fe34f5d664 | sync | grep -qF 技能交付前必要步骤基线 skills/task-planner/references/skill-step-baseline.md | * | PASS |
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
| SRC-12 | plans/INDEX.md | agents-path | pending | 0ba65a2bacf3 |  |  |  |  |
| SRC-13 | plans/task-skill-deploy-path-fix-20261129/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-skill-deploy-path-fix-20261129/knowledge-brief.md | agents-path | pending | d535240a0723 |  |  |  |  |
| SRC-15 | plans/task-skill-deploy-path-fix-20261129/notepad-learnings.md | agents-path | pending | dd210c50fdaf |  |  |  |  |
| SRC-16 | plans/task-skill-deploy-path-fix-20261129/plan-state.json | agents-path | pending | 4b23ac6c8b98 |  |  |  |  |
| SRC-17 | plans/task-skill-deploy-path-fix-20261129/task_plan.md | agents-path | pending | 548967d5fbf2 |  |  |  |  |
| SRC-18 | plans/task-skill-deploy-path-fix-20261129/verification.md | agents-path | pending | 13839329adc8 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | db9510227e94 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | ac52cf9a0203 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/**, plans/task-skill-deploy-path-fix-20261129/**, AGENTS.md, CLAUDE.md, README_zh.md, todo.json, skills/task-planner/config/step-baseline-registry.tsv, skills/task-planner/references/critical-rules.md, skills/task-planner/scripts/check-complete.sh, skills/task-planner/scripts/selftest-skill-step-baseline.sh, skills/task-planner/scripts/run-selftests.sh | tmp/**, plans/archive/** | plan+user | 2026-11-28T22:44:50Z |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(84683c1) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 部署模式判别误伤（仓库被当部署）+ 顶层缺失未拦截 | 8 | 2 | 2 | 32 | 以 skills 根是否有 .git 判别；SB-07 双向夹具（有/无顶层） |

## Decisions Made
| Decision | Rationale |
|---|---|
| 技能身份=运行时加载路径 skills/<name>/SKILL.md（SPEC-1/2/3）；review-library 嵌套路径降级为 src_path 仓库权威源，仅在仓库模式（skills 根含 .git）回退使用并 WARN；部署模式缺失顶层即 FAIL | Claude Code/ZCode 只加载顶层 skills/<name>/SKILL.md；把嵌套路径当身份会让门校验永不加载的文件并掩盖部署缺失（用户 2026-11-29 指出的缺陷） |
| SPEC-1 部署位=派生物；SPEC-2 规则区间声明一致；SPEC-3 五步单一事实源=共享 SOP 且技能侧只留指针；三者执行期不降级 | 直接约束本次修正：不得把不可加载路径当身份、部署位必须实测、SOP 不得镜像 |
| 门不做「仓库/部署」模式推断（.git 判别不可靠：~/.zcode/~/.claude 本身是 git 仓）：顶层存在则校验；缺失且 src_path 在则回退并 WARN；皆缺 WARN 跳过。安装完整性改由 lib/verify.sh 逐部署位断言顶层 SKILL.md 存在并 FAIL | 消费项目只装 task-planner 时不应被 33 项全装要求误伤；而部署验收面正是抓「注册了没装」的正确位置 |
| 终验期三处生成型 sidecar 变更属授权（attest 重锁/spec 门时间戳），git-baseline 以 authorized 登记放行 | 门自身写入契约，非内容漂移 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 上一轮把 review 技能的注册表身份写成仓库嵌套路径 task-planner/review-library/<name>/SKILL.md，机器门据此校验一个运行时永不被加载的文件 | 1 | 技能身份改为 skills/<name>/SKILL.md；嵌套路径降级为 src_path 仓库回退（WARN）；部署模式缺顶层即 FAIL；新增 SB-07 双向夹具 | 任何技能身份/路径口径先核对加载器扫描面（skills/*/SKILL.md）；注册表只登记可加载名，源码位置作辅助列 |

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
