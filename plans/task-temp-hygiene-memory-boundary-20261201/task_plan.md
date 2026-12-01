<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-temp-hygiene-memory-boundary-20261201

- task_id: `task-temp-hygiene-memory-boundary-20261201`
- 时间: created_at=2026-12-01T01:49:04Z / updated_at=2026-12-01T03:48:09Z
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 为了避免Git管理时候，将一些临时文件也作为提交的内容进行提交。我希望优化一下，确保一些临时文件全部丢入到临时目录中执行。
- **R2（目标）** 就是在提交或者在解决问题的时候，提到的所谓的就是将内容固化到固化，比如说将某一个条件固化到文件之后，这这种要求之后，实际上执行过程中是将文件固化到了临时目录，这也是严重的缺陷。
- **R3（目标）** 像这种可以就是作为规则或固定下来的东西，不应该记录到这种临时性的记忆文件中，这是严重的浪费，因为后期整理记忆的时候进行清理掉。

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 为了避免Git管理时候，将一些临时文件也作为提交的内容进行提交。我希望优化一下，确保一些临时文件全部丢入到临时目录中执行。 | VC1, VC2 |  |
| R2 | 目标 | 就是在提交或者在解决问题的时候，提到的所谓的就是将内容固化到固化，比如说将某一个条件固化到文件之后，这这种要求之后，实际上执行过程中是将文件固化到了临时目录，这也是严重的缺陷。 | VC2 |  |
| R3 | 目标 | 像这种可以就是作为规则或固定下来的东西，不应该记录到这种临时性的记忆文件中，这是严重的浪费，因为后期整理记忆的时候进行清理掉。 | VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 临时产物只落 tmp/ 或 $TMPDIR，永不进入提交 | selftest-temp-hygiene T1/T4/T6；tracked .tmp=0；SKIP-TEMP 实测 |  |
| G2 | 固化/交付要求只落持久受管载体，禁止 tmp/trash | check-temp-hygiene 真实计划 PASS；T3/T6 违规仍检出 |  |
| G3 | 长期规则写入规则载体而非 Memory | Rule 100.7-100.9 + AGENTS §2.7/2.8；memory 规则文本计数=0 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 临时产物治理 | 临时产物只落 tmp/ 或 $TMPDIR，永不进入提交 | selftest-temp-hygiene + git status 检查 | - | complete |
| G2 | 固化载体纪律 | 固化/交付要求只落持久受管载体，禁止 tmp/trash | check-temp-hygiene 固化面 + selftest | - | complete |
| G3 | Memory 边界 | 长期规则写入规则载体而非 Memory | AGENTS.md/Rule 100 条款 + memory 清理核对 | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S2 | VC3 | 规则载体（AGENTS.md / Rule 100 扩展 / 文档） |  |  |
| P2 | complete | S3, S4, S5, S6 | VC1, VC2 | 机器面（临时文件检查 + 提交跳过 + 写入告警 + selftest） |  |  |
| P3 | complete | S7 | VC4 | Memory 治理（规则迁出、仅留事实与指针） |  |  |
| P4 | complete | S8, S9 | VC5 | 验证/合并/部署 | 2026-12-01T02:15:20Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC2 |
| R2 | VC2 |
| R3 | VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 临时后缀文件（*.tmp*/*~/*.swp）与 tmp/ 下文件永不进入提交 | bash skills/task-planner/scripts/selftest-temp-hygiene.sh |  |
| VC2 | 固化/交付路径指向 tmp//tmp/trash 时检查失败 | bash skills/task-planner/scripts/selftest-temp-hygiene.sh |  |
| VC3 | 规则载体落盘：AGENTS.md + Rule 100.7-100.9 可检索 | grep -q 100.7 skills/task-discipline/references/critical-rules-discipline-part10.md |  |
| VC4 | Memory 中不再承载规则性约束（仅项目事实+指针） | grep -c 禁止 /home/terry/.zcode/cli/memories/projects/task-planner-skill-fba311568bf6d7b3/memory/git-real-commit-mechanism-20261201.md |  |
| VC5 | 全量 selftest 0 FAIL + verify 40/0 + 部署位 diff=0 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | 临时产物检查输出 | stdout 两行 | VC1, VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · 临时产物检查输出
- **格式**：stdout 两行
- **对应 VC**：VC1, VC2

**完整示例（可直接查看）**：

[temp-hygiene] FAIL 提交面: a.tmp\n[temp-hygiene] FAIL 固化面: task_plan.md:12 tmp/x.json

**可复用模板（占位符版）**：

bash skills/task-planner/scripts/check-temp-hygiene.sh <plan-dir>

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 规则载体（AGENTS.md / Rule 100 扩展 / 文档）
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R3（规则不得写临时记忆）→ VC3
- [ ] V-1.1: VC3（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 规则条款落盘（Rule 100.7/100.8/100.9 + AGENTS.md §2.7/2.8） | executor | skills/task-discipline/references/critical-rules-discipline-part10.md,AGENTS.md | grep -q 100.7 part10 | 15min | 2f/30l/15min | 无 | - [parallel-group:no] | pending |
| S2 | [P1] README 说明（版本控制章节补临时产物/固化两条 bullet） | executor | README_zh.md | grep -q 临时产物 README_zh.md | 10min | 1f/10l/10min | 无 | - [parallel-group:no] | pending |

### Phase 2: 机器面（临时文件检查 + 提交跳过 + 写入告警 + selftest）
- **Status:** complete
- **Started:** 
- **Executor:** general-coder
- **R 锚定**：R1/R2（临时文件/固化）→ VC1/VC2
- [ ] V-2.1: VC1（Phase 2 验证契约映射）
- [ ] V-2.2: VC2（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] check-temp-hygiene 脚本（提交污染面+固化载体面检查，enforce/warn/off） | general-coder | skills/task-planner/scripts/check-temp-hygiene.sh | selftest-temp-hygiene T1-T3 | 15min | 1f/95l/15min | 无 | - [parallel-group:no] | pending |
| S4 | [P2] 提交跳过与写入告警（commit 跳过临时后缀并输出 SKIP-TEMP；PreToolUse 告警） | general-coder | skills/task-planner/scripts/git-baseline.sh,skills/task-planner/scripts/zcode-pretooluse.sh | selftest-temp-hygiene T4 | 15min | 2f/40l/15min | 无 | - [parallel-group:no] | pending |
| S5 | [P2] selftest + registry（T1-T5 与登记） | general-coder | skills/task-planner/scripts/selftest-temp-hygiene.sh,skills/task-planner/scripts/selftest-registry.tsv | selftest-temp-hygiene 全 PASS | 15min | 2f/95l/15min | 无 | - [parallel-group:no] | pending |
| S6 | [P2] gitignore 与终验接线（临时后缀 ignore + check-complete 调 check-temp-hygiene） | general-coder | .gitignore,skills/task-planner/scripts/check-complete.sh | git check-ignore -q x.tmp | 10min | 2f/20l/10min | 无 | - [parallel-group:no] | pending |

### Phase 3: Memory 治理（规则迁出、仅留事实与指针）
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R3（Memory 边界）→ VC4
- [ ] V-3.1: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P3] Memory 治理（规则性内容迁出到 Rule 100.7-100.9；memory 只留项目事实+指针） | executor | （用户记忆文件，仓外） | grep -c 禁止 memory 文件下降 | 10min | 1f/20l/10min | 无 | - [parallel-group:no] | pending |

### Phase 4: 验证/合并/部署
- **Status:** complete
- **Started:** 2026-12-01T02:15:20Z
- **Executor:** executor
- **R 锚定**：R1/R2/R3（闭环验证）→ VC5
- [ ] V-4.1: VC5（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S8 | [P4] 全量回归与校验（run-selftests --fresh + verify.sh） | executor | （无代码改动） | 0 FAIL 且 verify 40/0 | 15min | 0f/0l/15min | 无 | - [parallel-group:no] | pending |
| S9 | [P4] 合并与部署（smart-merge-back + install + 部署对账） | executor | tmp/worktrees/task-temp-hygiene-20261201 | diff -r 源 部署位 | 15min | 0f/0l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SPEC-01 | 临时产物只允许 tmp/$TMPDIR；固化必须持久受管载体；长期规则不得写入 memory | plans/task-temp-hygiene-memory-boundary-20261201/user-session-log.md:42 | 提交中临时后缀路径数=0 且 固化行 tmp 路径数=0 且 规则条款存在；缺一 FAIL | b8246a2206d9 | logic | check-temp-hygiene 两项检查 PASS 且 Rule 100.7-100.9 可检索 | * | PASS |
| SRC-1 | AGENTS.md | agents | pending | 2196c995ded1 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 98fa7516b74c |  |  |  |  |
| SRC-3 | skills/task-discipline/references/capability-registry.md | asset | pending | f88b613d24b9 |  |  |  |  |
| SRC-4 | skills/task-planner/scripts/selftest-registry.sh | asset | pending | 7dfd08ff8776 |  |  |  |  |
| SRC-5 | skills/task-planner/scripts/selftest-registry.tsv | asset | pending | 302f48af2a5a |  |  |  |  |
| SRC-6 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-7 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-8 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-9 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-10 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-11 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-12 | README_zh.md | agents-path | pending | cfa8c924c422 |  |  |  |  |
| SRC-13 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-14 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-15 | plans/INDEX.md | agents-path | pending | 2772736544af |  |  |  |  |
| SRC-16 | plans/task-temp-hygiene-memory-boundary-20261201/findings.md | agents-path | pending | 83bf479711dd |  |  |  |  |
| SRC-17 | plans/task-temp-hygiene-memory-boundary-20261201/knowledge-brief.md | agents-path | pending | dc624d3c4a0c |  |  |  |  |
| SRC-18 | plans/task-temp-hygiene-memory-boundary-20261201/notepad-learnings.md | agents-path | pending | 052968fd3b9d |  |  |  |  |
| SRC-19 | plans/task-temp-hygiene-memory-boundary-20261201/plan-state.json | agents-path | pending | 92bc1f06900d |  |  |  |  |
| SRC-20 | plans/task-temp-hygiene-memory-boundary-20261201/task_plan.md | agents-path | pending | 4056ec422f76 |  |  |  |  |
| SRC-21 | plans/task-temp-hygiene-memory-boundary-20261201/verification.md | agents-path | pending | 27e61dffdf5a |  |  |  |  |
| SRC-22 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-23 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-24 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-25 | skills/task-planner/install.sh | agents-path | pending | e35ac779d743 |  |  |  |  |
| SRC-26 | skills/task-planner/lib/verify.sh | agents-path | pending | 1cf2056e15d0 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | b968d20f0d10 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| NA-01 | AGENTS.md 不适用于本任务的硬约束断言：仅作为规则载体被新增章节，不改既有条款 | AGENTS.md |  |  |  |  |  |  |
| NA-02 | CLAUDE.md 不适用于本任务：不涉及机制说明修改 | CLAUDE.md |  |  |  |  |  |  |
| NA-03 | capability-registry.md 不适用于本任务：不新增/变更能力登记 | skills/task-discipline/references/capability-registry.md |  |  |  |  |  |  |
| NA-04 | selftest-registry.sh 不适用于本任务：只新增 registry 行，不改校验器 | skills/task-planner/scripts/selftest-registry.sh |  |  |  |  |  |  |
| NA-05 | selftest-registry.tsv 由本任务追加一行登记，不改既有行语义 | skills/task-planner/scripts/selftest-registry.tsv |  |  |  |  |  |  |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| allow | AGENTS.md, README_zh.md, .gitignore, skills/task-planner/scripts/check-temp-hygiene.sh, skills/task-planner/scripts/selftest-temp-hygiene.sh, skills/task-planner/scripts/selftest-registry.tsv, skills/task-planner/scripts/git-baseline.sh, skills/task-planner/scripts/zcode-pretooluse.sh, skills/task-planner/scripts/check-complete.sh, skills/task-discipline/references/critical-rules-discipline-part10.md |  |

## Next Step
P1 规则载体 + P2 机器面（worktree 实施中）

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 临时文件被执行体写在仓库根/plans 并被提交 | 7 | 5 | 4 | 140 | 提交入口跳过临时后缀+SKIP-TEMP；check-temp-hygiene 终验兜底；PreToolUse 写入告警 |
| P1 | 固化要求被写到 tmp/ 却宣称完成 | 8 | 4 | 5 | 160 | check-temp-hygiene 固化面扫描 task_plan/verification/progress 中『固化+tmp』同现行（[fixture]/[test]/[tmp-ok] 豁免）并 FAIL |

## Decisions Made
| Decision | Rationale |
|---|---|
| 临时文件默认落 <project-root>/tmp/ 或 $TMPDIR；提交入口跳过 temp 后缀并报 SKIP-TEMP | 用户原话锚 plans/task-temp-hygiene-memory-boundary-20261201/user-session-log.md:42（临时文件不得进提交） |
| 固化/交付路径只允许持久受管载体；tmp/trash 视为未完成 | 用户判例锚 plans/task-temp-hygiene-memory-boundary-20261201/user-session-log.md:42（固化到临时目录=严重缺陷） |
| 规则写 Rule 100.7-100.9 + AGENTS.md；memory 只留事实与指针 | 用户原话锚 plans/task-temp-hygiene-memory-boundary-20261201/user-session-log.md:42（规则不应记到临时记忆） |
| SPEC-01 消费：三要求分别由 check-temp-hygiene 两项检查、Rule 100.7-100.9 与 selftest 承接 | 验收锚 skills/task-planner/scripts/selftest-temp-hygiene.sh:1 与 verification.md |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 首版 check-temp-hygiene 对规则/VC/示例表格行误报（count=14），且 T7/T8 夹具因 .gitignore tmp/ 未锚定误判 | 1 | 表格行全豁免+关键词 -i+补扫 findings；.gitignore 改 /tmp//trash；夹具强制 staged/根锚定；8/8 PASS | 表格/自指行豁免规则锚定；tmp/trash 根锚定；selftest 覆盖 tracked/staged/src-tmp/表格四形态 |

## 📦 Batch Report
| 字段 | 值 |
|---|---|
| total | 0 |
| success | 0 |
| failed | 0 |
| failure_rate | n/a |
| sampled_pass | 0 |
| sampled_fail | 0 |
| pre_check | 不适用（无批量生成单元） |
| rollback_point | 无 |
