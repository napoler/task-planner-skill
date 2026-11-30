<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-git-version-control-20261201

- task_id: `task-git-version-control-20261201`
- 时间: created_at=2026-11-30T21:15:01Z / updated_at=2026-11-30T22:20:35Z
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 我发现当前项目在整个执行过程中积压大量的Git提交。就是导致的问题就是所谓的使用Git的版本控制严重失效。
- **R2（目标）** 比如说单次提交，就是修改完内容之后完全不做提交，或者是不做备份，那么完全失去版本控制的意义。
- **R3（目标）** 导致了改错之后，很多内容很多内容无法恢复，这是严重的问题。
- **R4（目标）** 那之前我已经优化过，要求过当前项目必须优化Git的管理，就是版本控制。是实际上实际实实际工作中，你有没有做到？
- **R5（目标）** 我想要的就是通过Git遇到问题修改，这些都可以通过Git管理，然后修改完之后然后合并提交，这些都可以主动帮我维护，而不是给我卡死，或者说每次乱七八糟的改完之后不提交

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 我发现当前项目在整个执行过程中积压大量的Git提交。就是导致的问题就是所谓的使用Git的版本控制严重失效。 | VC1, VC2 |  |
| R2 | 目标 | 比如说单次提交，就是修改完内容之后完全不做提交，或者是不做备份，那么完全失去版本控制的意义。 | VC2 |  |
| R3 | 目标 | 导致了改错之后，很多内容很多内容无法恢复，这是严重的问题。 | VC3 |  |
| R4 | 目标 | 那之前我已经优化过，要求过当前项目必须优化Git的管理，就是版本控制。是实际上实际实实际工作中，你有没有做到？ | VC4 |  |
| R5 | 目标 | 我想要的就是通过Git遇到问题修改，这些都可以通过Git管理，然后修改完之后然后合并提交，这些都可以主动帮我维护，而不是给我卡死，或者说每次乱七八糟的改完之后不提交 | VC5 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 每次任务/阶段收尾都产生 git log 可见的真实提交并打 tag |  |  |
| G2 | 任意任务/阶段可一条命令回滚到指定提交 |  |  |
| G3 | 遗留脏改动自动补提交，不阻塞用户 |  |  |
| G4 | 存量积压清零并保留安全备份 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 真实提交 | 每次任务/阶段收尾都产生 git log 可见的真实提交并打 tag | git log --oneline 与 git tag -l 可见 task/* 标签 | - | pending |
| G2 | 可回滚 | 任意任务/阶段可一条命令回滚到指定提交 | git-baseline.sh recover --restore <sha｜tag> 成功还原并留 pre-restore 检查点 | - | pending |
| G3 | 不卡死 | 遗留脏改动自动补提交，不阻塞用户 | SessionStart 对无活会话计划的脏改动自动 carryover 提交 | - | pending |
| G4 | 存量清零 | 存量积压清零并保留安全备份 | git status --porcelain 为空且 backup/pre-git-sync-20261201 tag 存在 | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P0 | complete | S1, S2 | VC1, VC2 | 安全网与可恢复性盘点 | 2026-11-30T21:45:49Z |  |
| P1 | complete | S3, S4, S5, S6 | VC1, VC8 | 存量分批提交 | 2026-11-30T21:55:15Z |  |
| P2 | complete | S7, S8, S9, S10, S11, S12 | VC2, VC3, VC4, VC5, VC8 | 机制固化 | 2026-11-30T22:07:17Z |  |
| P3 | in_progress | S13, S14, S15, S16 | VC6, VC7 | 实弹验证/回归/合并/部署 | 2026-11-30T22:20:35Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC2 |
| R2 | VC2 |
| R3 | VC3 |
| R4 | VC4 |
| R5 | VC5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 工作树无未提交改动：git status --porcelain 输出 0 行 | git status --porcelain ｜ wc -l |  |
| VC2 | 阶段收尾产生真实提交与 tag：selftest-git-commit.sh 全 PASS | bash skills/task-planner/scripts/selftest-git-commit.sh |  |
| VC3 | recover --list 列出真实提交/快照且 --restore 能还原被改坏文件 | bash skills/task-planner/scripts/selftest-git-commit.sh --only recover |  |
| VC4 | scope 内存在未提交改动时 planctl phase-done 拒绝翻转（rc!=0） | bash skills/task-planner/scripts/selftest-git-commit.sh --only gate |  |
| VC5 | SessionStart 对无活会话所有者的遗留脏改动自动 carryover 提交并打 tag | bash skills/task-planner/scripts/selftest-git-commit.sh --only carryover |  |
| VC6 | 全量 selftest 无新增 FAIL 且 verify.sh 退出码 0 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC7 | 部署位与源码逐文件一致（diff=0） | diff -r skills/task-planner/scripts ~/.zcode/skills/task-planner/scripts |  |
| VC8 | README_zh.md 含面向用户的版本控制与恢复章节（可自助 git log/tag/recover） | grep -q 版本控制与恢复 README_zh.md |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | 阶段收尾真实提交（plan-commit.sh 输出） | stdout 两行 | VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE2 | 恢复清单（recover --list） | stdout 文本表 | VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · 阶段收尾真实提交（plan-commit.sh 输出）
- **格式**：stdout 两行
- **对应 VC**：VC2

**完整示例（可直接查看）**：

[git-commit] COMMIT 1a2b3c4d tag=task/task-git-version-control-20261201/001-phase-p0 files=3

**可复用模板（占位符版）**：

bash skills/task-planner/scripts/plan-commit.sh <plan-dir> --label phase-p0

### 示例 OE2 · 恢复清单（recover --list）
- **格式**：stdout 文本表
- **对应 VC**：VC3

**完整示例（可直接查看）**：

REAL_COMMITS=2\n001 phase-p0 sha=1a2b3c4d files=3\n002 deliver sha=9f8e7d6c files=5\nBASELINE refs/task-baseline/task-git-version-control-20261201 sha=0a1b2c3d

**可复用模板（占位符版）**：

bash skills/task-planner/scripts/git-baseline.sh recover <plan-dir> --list

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 0: 安全网与可恢复性盘点
- **Status:** complete
- **Started:** 2026-11-30T21:45:49Z
- **Executor:** executor
- [ ] V-0.1: VC1（Phase 0 验证契约映射）
- [ ] V-0.2: VC2（Phase 0 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P0] 安全 tag/branch（git tag backup/pre-git-sync-20261201；git branch backup/pre-git-sync-20261201） | executor | (git refs only) | git tag -l backup/pre-git-sync-20261201 | 5min | ≤30行 | 无 | - [parallel-group:no] | pending |
| S2 | [P0] 可恢复源盘点（git fsck --lost-found；列出 refs/task-baseline｜checkpoint；统计 .history） | executor | plans/task-git-version-control-20261201/recovery-inventory.md | test -s plans/task-git-version-control-20261201/recovery-inventory.md | 15min | ≤120行 | 无 | - [parallel-group:no] | pending |

### Phase 1: 存量分批提交
- **Status:** complete
- **Started:** 2026-11-30T21:55:15Z
- **Executor:** executor
- [ ] V-1.1: VC1（Phase 1 验证契约映射）
- [ ] V-1.2: VC8（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P1] .history 忽略判定（git ls-files plans/**/.history 若为 0 则追加忽略规则） | executor | .gitignore | git check-ignore -q plans/task-skill-s87-20261129/.history | 5min | ≤10行 | 无 | - [parallel-group:no] | pending |
| S4 | [P1] plans 批提交（显式 pathspec 提交 plans/task-*/ 与 INDEX/.rule-reservations） | executor | plans/** | git log -1 --stat ｜ grep plans | 10min | ≤50行 | 无 | - [parallel-group:no] | pending |
| S5 | [P1] runtime 批提交（提交会话快照与待办） | executor | .zcode/plans/**,todo.json | git log -1 --stat ｜ grep .zcode | 5min | ≤20行 | 无 | - [parallel-group:no] | pending |
| S6 | [P1] 杂项批提交（判定临时产物→移 trash 或入库，再提交） | executor | .inventory.tsv,todo.json.bak | git status --porcelain ｜ wc -l 为 0 | 10min | ≤30行 | 无 | - [parallel-group:no] | pending |

### Phase 2: 机制固化
- **Status:** complete
- **Started:** 2026-11-30T22:07:17Z
- **Executor:** general-coder、executor
- [ ] V-2.1: VC2（Phase 2 验证契约映射）
- [ ] V-2.2: VC3（Phase 2 验证契约映射）
- [ ] V-2.3: VC4（Phase 2 验证契约映射）
- [ ] V-2.4: VC5（Phase 2 验证契约映射）
- [ ] V-2.5: VC8（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P2] git-baseline commit/recover（新增 commit/recover 子命令（真实提交+tag+sidecar real_commits）） | general-coder | skills/task-planner/scripts/git-baseline.sh | bash scripts/git-baseline.sh commit --help | 90min | ≤300行 | 无 | - [parallel-group:no] | pending |
| S8 | [P2] plan-commit 封装（render+commit 一步封装） | general-coder | skills/task-planner/scripts/plan-commit.sh | bash -n plan-commit.sh | 20min | ≤60行 | 无 | - [parallel-group:no] | pending |
| S9 | [P2] phase-done 提交门（scope 脏则拒翻 complete；新增 git_commit_gate 键） | general-coder | skills/task-planner/scripts/planctl.py,skills/task-planner/config.json | selftest-git-commit.sh --only gate | 60min | ≤200行 | 无 | - [parallel-group:no] | pending |
| S10 | [P2] SessionStart carryover（无活会话所有者的遗留脏改动自动提交） | general-coder | skills/task-planner/scripts/zcode-sessionstart.sh | selftest-git-commit.sh --only carryover | 60min | ≤150行 | 无 | - [parallel-group:no] | pending |
| S11 | [P2] 规则与文档（补真实提交义务与恢复手册） | executor | references/critical-rules*.md,plan-workflow-part02.md,todo-sync.md,README_zh.md,CONTRIBUTING_zh.md | grep -q 版本控制与恢复 README_zh.md | 60min | ≤200行 | 无 | - [parallel-group:no] | pending |
| S12 | [P2] selftest-git-commit（夹具验证 commit/tag/scope/recover/gate/carryover） | general-coder | skills/task-planner/scripts/selftest-git-commit.sh | bash selftest-git-commit.sh | 90min | ≤300行 | 无 | - [parallel-group:no] | pending |

### Phase 3: 实弹验证/回归/合并/部署
- **Status:** in_progress
- **Started:** 2026-11-30T22:20:35Z
- **Executor:** executor
- [ ] V-3.1: VC6（Phase 3 验证契约映射）
- [ ] V-3.2: VC7（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S13 | [P3] 实弹闭环（造脏→拒翻→提交→改坏→restore） | executor | tmp/ | 闭环命令全 PASS | 30min | ≤80行 | 无 | - [parallel-group:no] | pending |
| S14 | [P3] 全量回归（run-selftests --fresh + verify.sh） | executor | (no edits) | FAIL 不高于基线，verify 0 fail | 40min | (no edits) | 无 | - [parallel-group:no] | pending |
| S15 | [P3] 合并清理（smart-merge-back + 清理 worktree/branch） | executor | tmp/worktrees/** | git worktree list 无本任务 | 20min | (no code) | 无 | - [parallel-group:no] | pending |
| S16 | [P3] 部署与实测（install.sh --no-backup + 部署位 diff=0 + 新会话实测） | executor | ~/.zcode/skills/task-planner/** | diff -r 源 部署位 | 30min | (no edits) | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| none-justified | 本任务不修改既有业务硬约束，仅新增 Git 提交/恢复机制 | plans/task-git-version-control-20261201/task_plan.md |  |  |  |  |  |  |
| SPEC-01 | 所有任务/阶段产物必须形成真实 git 提交并可回滚（用户裁决 2026-12-01） | plans/task-git-version-control-20261201/user-session-log.md:42 | scope 内未提交条目数=0 且 本任务 wip 提交数≥1；缺一即 FAIL | 21480340ebc0 | logic | git log 含 wip(<task-id>) 提交且 scope 内 git status --porcelain 为空 | * |  |
| SRC-1 | AGENTS.md | agents |  | 2196c995ded1 |  |  |  |  |
| SRC-2 | CLAUDE.md | claude |  |  |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | ef26f04fc4b7 |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | c2a2af8be426 |  |  |  |  |
| SRC-13 | plans/task-git-version-control-20261201/findings.md | agents-path | pending | 25163469049e |  |  |  |  |
| SRC-14 | plans/task-git-version-control-20261201/knowledge-brief.md | agents-path | pending | 4ca59b70ee12 |  |  |  |  |
| SRC-15 | plans/task-git-version-control-20261201/notepad-learnings.md | agents-path | pending | da145e298afc |  |  |  |  |
| SRC-16 | plans/task-git-version-control-20261201/plan-state.json | agents-path | pending | 07afeabac47a |  |  |  |  |
| SRC-17 | plans/task-git-version-control-20261201/task_plan.md | agents-path | pending | 45e9ce64963b |  |  |  |  |
| SRC-18 | plans/task-git-version-control-20261201/verification.md | agents-path | pending | 5d4a9b5c71c8 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | e35ac779d743 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | 1cf2056e15d0 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | b968d20f0d10 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| NA-01 | AGENTS.md 不适用于本任务：未修改项目指令条款，仅新增 Git 提交/恢复机制 | AGENTS.md |  |  |  |  |  |  |
| NA-02 | CLAUDE.md 不适用于本任务：未修改机制说明内容，无新增硬约束 | CLAUDE.md |  |  |  |  |  |  |

## 📦 进度产出基线
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| 工作树未提交条目数 | 47（2026-12-01 初始） | git status --porcelain 行数 | 禁止以只读/忽略方式假装清零 | 已登记 |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| allow | skills/task-planner/scripts/git-baseline.sh, skills/task-planner/scripts/planctl.py, skills/task-planner/scripts/plan-commit.sh, skills/task-planner/scripts/selftest-git-commit.sh, skills/task-planner/scripts/zcode-sessionstart.sh, skills/task-planner/config.json, skills/task-planner/references/plan-workflow-part02.md, skills/task-planner/references/todo-sync.md, skills/task-discipline/references/critical-rules-discipline-part05.md, skills/task-discipline/references/critical-rules-discipline-part08.md, README_zh.md, CONTRIBUTING_zh.md |  |

## Current Phase
Phase 3

## Next Step
Phase 0：打 backup tag/branch + 三类可恢复源盘点

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(46b6b6b) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 自动提交误把并行会话/他人的在途改动一并提交 | 7 | 4 | 5 | 140 | 严格 scope：仅计划目录+scope_files+显式 --path；提交前列出文件清单并记录到 sidecar；selftest 断言 scope 外文件不被捎带 |
| P3 | 自动提交在审查未通过时固化半成品 | 5 | 5 | 3 | 75 | wip 提交+tag 可随时丢弃/回滚；合回仍走 review 门，wip 不等于交付 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 自动提交落 master，按任务前缀 wip(<task-id>): <label> 并打 tag | 用户裁决：git log 必须一眼可见、git restore 随时可回退；不引入分支合并成本 |
| 触发点=Phase 翻转门 + 会话收尾等价实现（SessionStart 补提交） | 用户裁决阶段门+会话收尾；ZCode 无 Stop 事件（plan-doctor.sh:125），故收尾以已注册 SessionStart 的 carryover 补提交落地，不改 cli/config.json |
| 存量先打 backup/pre-git-sync-20261201 tag，再按 plans/runtime/杂项三批提交 | 用户裁决；每批独立可回滚，拒绝 git add -A 一把梭 |
| plans/**/.history/ 入库前先判定；若未跟踪则写入 .gitignore | planctl 的 20 版备份在每阶段真提交后属冗余，且是 96M 体积主要来源 |
| [template-select] general：本任务为 Git 提交/恢复机制改造，无匹配专用 variant，按 Rule 34.1 通用回退 | 项目级模板存在但无 infrastructure 类变体；general 恒合法 |
| SPEC-01 消费：所有新增提交/回滚机制以真实 git 提交为判据，影子 ref 不计入交付证据 | 用户 R1-R5 要求可回退、可管理；影子提交 git log 不可见，不能满足 |
| drift_exempt：P1 仅执行用户已裁决的分批提交（纯 Git 操作、无新增实现），漂移风险面为零；P2 完成后统一再跑 drift-checker | Rule 64.2 允许登记 drift_exempt；P0 已由 drift-checker 判定 ALIGNED（subagent-state/001-drift-checker.md） |

## 📎 领域模板原文附录（仅供参考；权威判据以 JSON 结构化段+机器门为准）
> # Task Plan: task-git-version-control-20261201
<!-- 渲染契约(task-tplrender-20261024)：{{VAR}} token 由 init-session.sh render_template() 脚本渲染（task-id/任务名/日期/路径）；planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架仅供 init，正式数据经 planctl add/set 写入 plan-state.json 后 render 派生本视图——直接填写会在首次 render 被覆盖；领域段(task-json-template-20261125)：JSON 模板为源；plan-state.json 的 template_doc/template_checks 为权威，task_plan.md 为 render 派生视图；template_body 仅旧计划兼容（deprecated）-->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/task_plan.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 planctl set --section template_checks ... -->
<!-- template-lineage: level=base spec_version=1 -->
<!-- ===== frontmatter 头（Rule 16 选模板 + Rule 34.1 门控 + Rule 38.7 执行通道分级）=====
  选定 variant 后 template_type 填所选类型名（白名单=/mnt/data/dev/task-planner-skill/skills/task-planner/templates/variant/*-type.md 动态派生，见 check-template-type.sh）；general=通用回退（恒合法，Rule 34.1）
  plan_tier ∈ {standard, mini}（Rule 38.1，mini 四条件机器判定）；execution_lane ∈ {L0, L1, L2}（Rule 38.7，缺省 L1；L0 禁滥用见 38.7 末段）
  check-template-type.sh 三形态之一：行首 `^template_type:`（本块）/ 表格行 / HTML 注释；本块用行首形态 -->
<!-- template_meta: {"type": "general", "name": "通用计划", "summary": "任务计划通用骨架与回退档，含需求原文抄录、根源覆盖、不变量、验证契约、双轮质检与 Phases 等完整区块。", "scenarios": ["通用任务规划", "无匹配 variant 时的通用回退", "复杂多阶段任务规划", "跨模块/跨文件任务编排"], "features": ["用户需求原文抄录", "根源覆盖表", "不变量与规范基线", "Verification Contract", "Phases 与 FMEA 规划"]} -->
template_type: general
plan_tier: standard
execution_lane: L1
<!-- 
  WHAT: This is your roadmap for the entire task. Think of it as your "working memory on disk."
  WHY: After 50+ tool calls, your original goals can get forgotten. This file keeps them fresh.
  WHEN: Create this FIRST, before starting any work. Update after each phase completes.
-->

> ## 🎯 用户需求原文（Rule 51.1 — 逐条抄录，禁转译/缩写/合并）
<!-- 2026-10-05 task-v131：Rule 51.1 计划侧载体（审计 H-3 清账）。R 行=用户原话逐条编号抄录；映射=每条核心需求 ≥1 VC；缺区块或缺映射=计划无效先回炉（51.1/51.2） -->
<!-- 2026-10-07 task-v143：Rule 58.4 手段/目标二分——每条 R 行末尾标注 [手段] 或 [目标]；[目标] 行必须映射 ≥1 条「问题解决判据」VC（核心问题的可观察解决证据，非手段产物完成）；目标型任务终验必填「🎯 核心目标达成裁决」区块（58.5） -->

- **R1**: 「<用户原话第 1 条，逐字抄录，禁转译>」<sub>（[手段]/[目标]）</sub>
- **R2**: 「<按需增行>」<sub>（[手段]/[目标]）</sub>

> ### R→VC 映射（Rule 51.2 验证机制先行）
| R | 映射 VC | 覆盖判据（可观察证据形态） |
|---|---------|---------------------------|
| R1 | VC-1 | <判据：计数=0/文件在位+绝对路径/命令输出形态> |

> ### 🗣️ 用户会话逐字记录（Rule 80 — 只写不改专档指针）
<!-- 2026-10-11 task-v169（Rule 80 落地）：用户会话逐字记录专档指针区块——用户需求与对话内容逐字落档 plans/task-git-version-control-20261201/user-session-log.md（只写不改，append-only）；本区块纯静态（专档路径+铁律+恢复协议，禁条目计数/首末条目标记类需随记录更新的可变内容——改 task_plan.md 即 [PLAN TAMPERED] 与 attest 哈希锁冲突） -->
- **专档路径**：`plans/task-git-version-control-20261201/user-session-log.md`（模板 = /mnt/data/dev/task-planner-skill/skills/task-planner/templates/user-session-log.md）
- **只写不改铁律**：条目 append-only；已写条目冻结，禁修订/删除/改写（Rule 80.2）
- **恢复协议**：会话恢复/上下文压缩后先读专档（#1 至最新条目），再读 task_plan.md（目标/验收/下一步）
- **理解镜像**：每条逐字条目后同号配对「理解镜像」块（Rule 80.7；非权威对照面，冲突以逐字原文为准）

> ## 🧭 指令理解迭代草稿（Rule 28.2.2 — 执行前方向对齐｜粗稿非定稿）
<!-- 3-4轮：用于暴露理解与方向、便于早纠偏；明确任务不因本模块新增阻塞确认，歧义/多候选(典型3-4)才选项确认（28.3）；与28.2.1执行思路复述分工 -->
- **① 原始指令复述（锚）**：<逐字/等价复述，冲突以 user-session-log 原话为准>
- **② 模型理解（理解1）**：目标/对象/范围/约束/验收期望；**不做什么**：<排除项>
- **③ 思路与候选（思路2）**：推导与可选路径；**歧义门控**：`明确-按默认路径` / `歧义-待确认`（列 2-4 选项+推荐+理由）
- **④ 大体执行方向（思路3/4）**：阶段/步骤预判与验收口径（草稿，非计划外承诺；后续以计划/VC 为准）

> ## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
<!-- 2026-10-05 task-v131：Rule 53.1 载体。结果级需求（确保质量/性能/可靠类）必须分解生产管线逐工序审计缺陷面；
     非结果级（单点动作）任务须写「不适用（非结果级需求）」+ 一句定性理由（53.1 禁裸豁免，attest/终验可核；
     与 init-session.sh 注入版脚手架注释同口径） -->

| 工序 | 缺陷面 | 修复点 | VC |
|------|--------|--------|----|
| <工序 1> | <此工序削弱该结果的缺陷/缺口，无则"无"> | <修复 S-unit/Phase> | <VC-n> |

<!-- plan_tier: standard -->

> ## 🔒 不变量声明区（Rule 73.3 — 声明后改动须走 73.2 对齐三问）
<!-- WHAT: 任务要素显式分三态——不变量(锁)/可变量(自主调+登记)/学得量(只入 findings、禁反写不变量)。
     WHY: 用户 R2「强化四文件，确保哪些不变/哪些可变/哪些学得」；无声明=执行期风格/范围漂移无对照物（R1 实证）。 -->
| 三态 | 条目 | 来源锚 |
|------|------|--------|
| 🔒 不变量 | <Goal/VC 表/用户需求原文 R 条目/风格与质量约束，逐条列> | <task_plan.md 对应章节锚> |
| 🔀 可变量 | <执行细节/工序排期/工具选型/S-unit 拆分> | - |
| 📈 学得量 | <执行期新事实/教训/锚点→findings.md/notepad-learnings.md；禁反向改写不变量> | findings.md |

> ## 🔒 规范基线（Spec-Baseline，Rule 51.15 — 含已确立硬约束时必填）
<!-- 2026-11-19 task-spec-baseline-freeze-20261119：把「已确立且影响验收的业务硬约束」登记为受管基线。本区块随 task_plan.md 纳入 attest SHA-256 锁（Rule 20.1），修改/放宽/删除=[SPEC-BASELINE TAMPERED] P0。区间型必须同时登记上下界（如 4s≤单镜≤12s），禁只写单边——单边口径=无下限，是 3s 过审的机制根因。无硬约束的任务填一行「none（经确认本任务无已确立硬约束）」。四环消费：派发携带 22.4e / 复检回归 103.3b / 返工续写回归 106.7 / 终验门 84.15。 -->
<!-- 维度=开放标签，经 .source-registry.tsv 声明，机制零枚举（Rule 114.0）。 -->
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---------|-------------------|------------------|-----------|------------|
| <如 SPEC-DUR-01> | <如 单镜头时长 4-12s> | <弧规格:5 / skill:53> | <4s≤单镜≤12s；越界即FAIL，禁NOTE豁免> | <sha256 或 n/a(文本片段)> |
2026-11-24 task-session-regression-20261124：修改既有文件的任务，把必保事实以 `MK<n>` 登记在本表——四列对应：目标文件（`spec_id` 列写 `MK<n>` + 目标文件路径）/ 字面片段（`约束原文(verbatim)` 列写必保事实词原文）/ 真源锚（`来源锚(path:line)` 列写派发材料包或事实源出处）/ sha（`来源 sha256` 列写片段摘要或 n/a）；`双向判定式` 列写固定串查证式（如 `grep -cF` ≥1）。
确无可保事实时登记 `MK-NA` 并写明理由，格式：`MK-NA | 无既有事实需保（理由…） | n/a | none(固定串查证不适用) | n/a`；禁止留空。
MK 与 `MK-NA` 均在计划期登记并随 attest 锁定（Rule 51.15 基线锁定口径）。

> ## 📦 进度产出基线（Rule 111 进度产出防倒退）
<!-- Rule 111（2026-11-20 task-antiregress-tplgov-20261120）：存在项目级进度/产出基线候选时计划期必登，禁止拆东墙补西墙。来源=对项目关键产出/能力面盘点（如模板数与结构、规则编号面、selftest 基线、部署位状态、核心流程可用性）。本区块随 task_plan.md 纳入 Rule 20.1 SHA-256 attestation 锁定面（同 51.15 口径）；执行期修改/放宽/删除已登记项须 STOP→用户显式授权→Decisions Made 登记→更新基线→重跑 attest 重锁。无候选须显式填写 none-justified（附理由），禁静默遗漏。 -->
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|--------|------------|---------------|------------|------|
| <如 B-01 模板数量与结构> | <动工前可复核快照/证据锚> | <关键产出与指标> | <禁止删除/降级/替换项；净效果<0 禁止> | <已登记/已回填/none-justified> |

> 无候选时：在上表填一行 `none-justified | <理由> | n/a | n/a | 已登记`（禁止留空/静默省略）。

> ## Goal
<!-- 
  WHAT: One clear sentence describing what you're trying to achieve.
  WHY: This is your north star. Re-reading this keeps you focused on the end state.
  EXAMPLE: "Create a Python CLI todo app with add, list, and delete functionality."
-->
[One sentence describing the end state]

> ## 🔍 Code Review 配置

<!--
  设计代码修改类任务：将下方值改为 required
  纯调研/文档/规划类任务：留空或写 n/a
  默认按 template_type 机制画像自动判定（Rule 37 + template-mapping.md §九）：代码组默认 required，内容组默认 n/a，通用组未声明时按通用守卫；显式声明优先于画像默认值
-->
| 字段 | 值 |
|------|-----|
| `code_review` | `n/a` / `required` |
| `session_id` | `<uuid>` | 启动时生成,注册表追踪 |
| `worktree_path` | `<path>` | §十一 隔离决策已有字段 |
| `scope_files` | `[paths]` | 从「执行范围限制」解析,并发检测基础 |
| `interaction_mode` | `ask` / `silent`（可省略，缺省回落 config.json#interaction_mode） | Rule 28 交互模式：ask=关键决策点给选项；silent=静默+静默决策清单登记 |
| `对齐审查` | `[登记]` | Rule 42.6 消费：任务产出或更新的文档在完成前跑 alignment-review 对齐审查（标准收尾流程）;文档更新前跑版本一致性校验（未经校验不追加）;变更记录随交付物落盘;mini 档豁免（42.6.4） |
| `自动超时默认项` | `[询问点: 默认选项/超时值]` | Rule 44 消费：本任务所有 2+ 选项询问点逐个登记默认选项（推荐项）与自动超时时长（默认 5 分钟,可覆盖）;低区分度选项（产出一致仅步骤/耗时差异）不询问、直接裁决并登记理由（44.2）;用户超时未答复按默认选项自动执行+登记自动裁决记录五要素（44.3）;mini 档豁免（44.4） |
| `new_rule` | `<NN>` / 留空 | Rule 20.6：本任务新增 Rule 编号时填写（attest 自动预留+查重；无则留空） |
| `质量审查工具` | `[检测结论]` | Rule 42 消费登记（42.4）：任务涉及质量审查面时按 42.2 四级检测（含内置 review-library 兜底池）,填 技能名/既有 agent 名/待补充 S-unit 指针;缺口按 42.3 补建并登记 S-unit;执行期必须用登记工具;mini 档豁免（42.5） |

> ## ✅ Verification Contract（目标完成判定标准 — 全部通过 = 完成）

<!--
  WHAT: 任务执行完毕 ≠ 目标完成。此表确保每一步有可验证证据。
  RULE: 每个 phase 完成后对照 VC 编号复验；phase 全部 complete ≠ 通过终验。
  FORMAT: VC-N 是客观判定标准（可测试/可追溯/不依赖主观判断）。
  V-N: goal-gate.md 规定「≥5 条 VC + 每 phase ≥2 条 V-N（映射到 VC 编号）」；
       在每个 Phase 段（`### Phase N` 的 - **Status:** 行前）补 `- **V-N:**` 占位行，
       填写本 Phase 验收映射的 VC 编号（≥2 条，如 `VC-1, VC-2`；对应逐条验收记录在
       /mnt/data/dev/task-planner-skill/skills/task-planner/templates/verification.md 的 `V-N.N` 项，映射目标须为已定义 VC 编号）。
       check-complete.sh 终验 VC-GATE 段机械校验（config.json vc_gate_enforce，默认 warn）。
-->

> **验证独立性**：本计划验证动作默认由独立子代理执行（Executor 字段可填 V-类执行体），主进程既有上下文自测不作为有效验收（Rule 33.3 延伸）

| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|----------|----------|---------------|
| VC-1 | [交付物可观测要求 1] | [运行命令 / 检查文件 / 查看输出] | [路径或命令] |
| VC-2 | [交付物可观测要求 2] | [同上] | [路径或命令] |
| VC-3 | [交付物可观测要求 3] | [同上] | [路径或命令] |
| VC-4 | [边界条件通过] | [同上] | [路径或命令] |
| VC-5 | [无回归破坏] | [同上] | [路径或命令] |

**终验规则**：
- 全部 VC 通过 → outcome: **COMPLETE**
- VC 通过但有已知遗留缺陷 → outcome: **PARTIAL**（列出 + 建议后续）
- ≥1 VC 失败且重试 3 次无效 → outcome: **BLOCKED**（升级用户决策）

> **注意**：若 `code_review: required`，终验前必须先通过 Code Review Gate（详见 SKILL.md），否则不得标记 COMPLETE。

> ## 🧩 输出示例与格式契约（Rule 113 — 凡声明输出格式必给可直接查看的完整示例）
> **展示义务（Rule 113.10 · 项目级强制）**：先向用户展示至少一个完整产出示例实物（真实路径/可读代码块 + 同结构占位模板 + 审查命令与预期输出），再写条款；权威形态=`examples/json-template-upgrade/review.md`；禁仅标题 token。
<!--
  WHAT: 让用户与执行体在计划期就能看到产出长什么样；根治「说输出 JSON 却不给 JSON 实例，执行产出与计划完全相背」。
  RULE: Rule 113.1-113.4；示例写入 plan-state.json.output_examples（planctl add --section output_examples），本区块由 planctl render 全量派生；禁止只改本 MD（下次 render 覆盖）。
  FORMAT: 每条示例含 id/交付物/格式/完整示例 fenced 代码块/同结构占位符模板/对应 VC；禁「略/同上/TBD」。
-->

> **强制**：本计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown 表格 / CSV / 文件树 / API payload 等），必须在此给出至少 1 个完整可读示例 + 1 个同结构可复用模板，并映射至少 1 个已存在 VC。无格式交付物写 `none-justified（理由）`，禁留空。

| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | article.json | JSON | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

> ### 示例 OE-1 · article.json
- **格式**：JSON
- **对应 VC**：VC-1

**完整示例（可直接查看；字段/层级/类型必须是真实交付物形态，禁省略号与 TBD）**：

```json
{
  "title": "示例标题",
  "count": 3,
  "tags": ["示例标签"]
}
```

**可复用模板（与示例同字段集、同层级，值用占位符；供执行期直接复制填写）**：

```json
{
  "title": "<TITLE>",
  "count": <INT>,
  "tags": ["<TAG_1>", "<TAG_2>"]
}
```

**示例模板（新任务从这里复制）**：上方 `json` 围栏可替换为 `yaml` / `markdown` / `text`；表格类交付物用 Markdown 表格并保留表头 + ≥1 行数据；文件树类用 `text` 围栏给出完整目录层级。填写纪律见 Rule 113.2 / 113.4。

> ## 🛡 双轮质检与同步完整性声明（Rule 103 — 计划期设计位，standard/full 必填，mini 豁免）
<!-- task-dualqc-20261104 新增：双轮质检机制在计划阶段显式设计——派发型实质产出 S-unit 默认两道检核（第一轮执行体自审 103.2 checkpoint 自审段；第二轮主代理派全新子代理独立复检 103.3，档位升一档 103.4、复检任务书简洁五要素 103.5）；多文件变更集（≥2 受管文件）Phase 翻转前过 103.6 同步完整性审查（关联面推导四族→同步核对清单全绿）。豁免面=103.7，逐 S-unit 登记理由；mini 档整体豁免。 -->
| 登记项 | 值 |
|--------|-----|
| 双轮质检适用面 | （派发型实质产出 S-unit 清单或「默认全适用」） |
| 豁免登记 | （逐 S-unit+豁免理由；无则写 none） |
| 多文件变更集预判 | （预判触发 103.6 核对清单的 Phase/S-unit；无则写 none） |


> ## 🎯 核心目标达成裁决（Rule 58.5 — 含目标型需求([目标]标注)的任务终验必填）
<!--
  WHEN: 终验时填写;含 [目标] 标注需求（下方 R 行）的任务必须在交付前出三态裁决
  WHY: Rule 58.5 完成裁决门——「分析报告已交付」不等于「问题解决了」;not-solved/partial 禁止标 COMPLETE
  载体: 58.4 手段/目标二分在需求原文区逐条标注 [手段]/[目标];本区块回收目标型需求的解决状态
-->
| 字段 | 值 |
|------|-----|
| **目标型需求** | （R 行编号，如 R1/R3） |
| **裁决** | `solved` / `partial` / `not-solved`（三选一必填） |
| **解决证据锚** | （file#锚点/取证记录行；solved 必填） |
| **未解决面+原因** | （partial/not-solved 必填） |
| **已排除路径** | （not-solved 必填：试过什么+为何不行） |
| **下一步建议** | （not-solved 必填：可执行的下一步）（按 Rule 70：对象路径+看点+动作） |

> 纯手段型任务（用户只要动作/产物，无问题待解）可填 `n/a（纯手段型任务）`——须与需求区标注一致，禁裸豁免。

> ## 🎯 Goal 单元表（Rule 66.1 — 规划获批后任务单元固化；standard/full 必填，mini 档豁免）
<!--
  WHEN: attest 获批后立即填写（自动分解：S-unit/Phase → goal 单元映射）
  WHY: 用户 2026-10-09 裁决——任务分解后逐格固定为「任务名+目标+完整验证方式」，
       执行按 goal 逐个推进（66.3），/goal 目标模式完成审计的证据源（66.2 映射供料）
  列契约（66.1 六列）: goal-id(G1..) | 任务名(≤8字) | 目标(≤1句) | 完整验证方式(命令+判据/路径+关键行/diff形态,三选一必具其一) | 对应 S-unit/Phase | 状态(pending/complete)
  状态机: pending → complete(仅 66.3 三证据齐备后翻格,同步 progress.md [goal:Gn] 证据行)
-->
| goal-id | 任务名 | 目标（≤1 句） | 完整验证方式（可复现） | 对应 S-unit/Phase | 状态 |
|---------|--------|--------------|------------------------|------------------|------|
| G1 | <示例> | | <命令+判据 或 路径+关键行> | S1/Phase 1 | pending |

> ## ⚠️ 执行范围限制（强制 - 只操作列表内的文件）

<!-- 
  🚫 禁止发散规则:
  - 只操作本列表中明确列出的文件
  - 未在列表中的文件一律不碰
  - 如需扩展范围，必须获得用户授权
-->
| 类别 | 允许的文件 | 禁止 |
|-------|------------|------|
| 源码 | [明确列出，如 src/a.ts, src/b.ts] | 其他 .ts 文件 |
| 测试 | [明确列出，如 tests/*.test.ts] | 其他测试文件 |
| 配置 | [明确列出，如 package.json] | 其他配置 |
| 文档 | [明确列出，如 README.md] | 其他文档 |

**执行前自我检查:**
- [ ] 这个文件在上面的列表中吗？
- [ ] 这个修改对完成任务有必要吗？
- [ ] 用户明确要求我做这个修改吗？
- 全部 Yes → 可以执行 | 任一 No → 先问用户（问询按 Rule 70 四要素）

> ## 📋 变更标注表（Rule 74.3 — 修订方案必填，无表=无效方案）

<!--
  WHAT: Rule 74.3 变更标注表 — 任何对既有文件/条目的变更，制定方案时逐条登记（编号/对象+锚点/类型/吸收判定/依据/执行动作）。
  WHY: 落实 74.2 三判门（增量默认·替代四条件·删除授权）留痕；无表=无效方案禁入执行（74.3b），表兼验收清单（74.3c）。
  WHEN: 制定修订方案时填写；用户新指令到达时先逐条转标注行再动任何文件（先标注后执行，74.3d）。
-->

任何对既有文件/条目的变更，制定方案时在此逐条登记；本表兼任验收清单（执行后逐行勾核，新增而产物缺失/增量而旧内容被改=FAIL）。用户新指令到达时先转标注行再动任何文件——先标注后执行。

| 编号 | 对象（文件+锚点） | 类型（新增·修改·删除·更新） | 吸收判定（增量·替代·删除） | 用户原话（逐字） | 依据（证据） | 执行动作 |
|------|------------------|---------------------------|-----------|----------------|------------------------|---------|
| CA-1 | <示例: 文件:锚点> | 新增 | 增量 | <用户原话> | <证据> | <执行动作> |

> ## 📚 必要知识储备（任务知识库对齐 — 开工前必填）

<!--
  WHAT: 本任务依赖的知识源清单(规范/官方文档/内部知识库/文献/图书)。
  WHY: 对齐任务知识库 — 凭记忆硬写是返工与造谣的首要来源;开工前确认知识源可获取。
  WHEN: 计划创建时填写;Phase 1 开工前逐项确认「已确认」列;必读项缺失 → STOP 记入 Errors Encountered。
-->
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。

| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|------|-----------|--------------------------------|---------|--------|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |

**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。

> ## ⚠️ 核心问题定义（强制 - 任务开始前必须回答）

<!-- 
  在开始任何任务前，必须明确回答以下问题：
  1. 核心问题是什么？
  2. 解决这个问题后，结果能交付吗？
  3. 解决这个问题的方法是什么？
-->
**核心问题**: [解决这个问题后，结果能交付吗？]

**核心问题判断**:
- [ ] 核心问题解决后，产品/结果能交付吗？
- [ ] 核心问题不解决，其他工作都白费吗？
- [ ] 核心问题的解决方法是清晰的、可执行的？

**如果无法回答核心问题，禁止开始任务！**

> ## 🔍 调研需求与检索计划（Rule 75.1 — 计划期调研需求三态分析）
<!-- Rule 75.1 载体：计划期为每个子目标/S-unit 强制标注调研三态之一。NET-* 条目必登记关键词+渠道+产出形态。
     豁免：mini 档任务整体豁免（Rule 38.3 区块白名单同口径）；纯机械 S-unit 默认 LOCAL-ONLY 无需逐行标注 -->

| S-unit/子目标 | 三态 | 检索关键词（≥2） | 检索渠道（63.2 四步链） | 预期产出形态 | 网络解难评估（R5） |
|---------------|------|------------------|--------------------------|--------------|-------------------|
| <S-unit id> | LOCAL-ONLY / NET-RESEARCH / NET-DATA-DEPENDENT | <关键词1>、<关键词2> | WebSearch / Doc Search Agent / research-assistant / GitHub CLI / Forum Search Agent | <findings 小节 / 现成实现 / 媒体参考> | <是/否/不适用> |

> 三态判定：LOCAL-ONLY=本地数据可完全解决（纯机械/簿记/既定步骤）；NET-RESEARCH=需网络调研补充知识/方案/报错解法；NET-DATA-DEPENDENT=必须接入网络数据（实时信息/外部 API/媒体参考/现成实现）。无 NET-* 条目且无豁免声明=计划不完整（check-plan-dispatch 机器校验）。

<!-- Rule 115 通道接线（2026-11-26 task-research-channels-20261126）：调研第 0 步=project-inventory 索引；五层通道失败纪律=当轮换层+留证据，五层穷尽才可声明受限。 -->
| 通道层 | 入口/命令 | 失败纪律 | 证据锚 |
|--------|-----------|----------|--------|
| 0 索引 | `bash <skill>/scripts/project-inventory.sh --root <root> [--check]` | 索引缺失/失败→记录后进声明源扫描 | `[inventory]` |
| 1 声明源扫描 | spec-scan / `.source-registry.tsv` 命中源 | 未命中/失败→进历史层 | `[source-scan]` |
| 2 历史 | plans 历史 / history-miner | 未命中/失败→进知识库层 | `[history]` |
| 3 知识库/corpus | 项目知识库/corpus 检索 | 未命中/失败→进外部层 | `[corpus]` |
| 4 外部 | plan-research-router / WebSearch 降级链 | 失败→换下一外部通道；五层穷尽才可声明受限 | `[external]` |

> ## 🔍 证据面清单（Rule 58.1 — 调研/分析/评估/归因类任务计划期必填）
<!--
  WHEN: 计划创建时填写（适用判定:产出=结论/判断/建议/原因解释的任务）
  WHY: Rule 58.1 证据面清单——下结论前三类基线证据面缺一不可,防「无对标就下结论」(用户 2026-10-07 判例:竞品分析没做就归因流量问题)
  豁免: 纯执行类任务(单点动作)填 `n/a（纯执行类）`;对标面豁免仅限 58.2 两种登记理由,禁裸豁免
-->
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚（54.5 格式） | 状态 |
|--------|------------------|---------|---------------------|------|
| ① 自身样本 | （自身内容/产品/数据） | | | ☐ |
| ② 对标样本（58.2 强制） | （竞品/同类成功案例/历史基线，≥1 个可指名） | | | ☐ |
| ③ 外部约束 | （平台规则/市场环境/算法机制） | | | ☐ |

> 归因类结论（为什么没流量/为什么不如人）在 ② 未完成第一手取证前禁止产出（58.2 无对标取证=无据结论）。

> ## Current Phase
<!-- 
  WHAT: Which phase you're currently working on (e.g., "Phase 1", "Phase 3").
  WHY: Quick reference for where you are in the task. Update this as you progress.
-->
Phase 1

> ## Next Step
<!-- 
  WHAT: 单一下一步动作(一句话,可执行)。
  WHY: 恢复会话/上下文压缩后无需推断"接下来干嘛";5Q 第 6 问的答案源;smart 注入块每轮携带本字段。
  WHEN: Phase 状态每次变更时同步刷新(Rule 20.4);完成一个动作后立即更新为再下一步。
  EXAMPLE: "派 code-assistant 修复 src/auth.ts 的 token 空值判断,然后跑 bun test"
-->
[一句话下一步动作]

> ## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
<!--
  WHAT: 逐 Phase 登记命中的 harness 执行工具面与选择理由（Rule 40.1 六类: /workflow 动态工作流、/goal 会话目标、Agent 子代理、卫星技能、MCP/平台工具、机械守卫脚本）。
  WHY: 计划期显式选择最合适的执行工具,替代"默认只有串行 Agent 派发一条路"的隐式决策;记录工具选择的可追溯依据。
  WHEN: 计划创建时（plan-writer）填写;执行期工具变更时回填。
  定位声明: 本区块是 Executor 字段的**上游分析记录,不替代**其委派门控机器事实源地位（check-delegation/check-plan-dispatch 消费面不变）;本区块内禁止出现 Phase/Status/Executor 三形态伪行。mini 档豁免本区块（Rule 38.3 区块白名单）。机器校验边界见 Rule 40.5（LLM 行为面,selftest-tool-selection.sh 静态守护）。
-->
| Phase | 命中工具面（40.1 六类） | 选择理由 |
|-------|----------------------|---------|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

**workflow 编排判定（Rule 40.4）**: [命中 39.8 激活条件（独立并行 ≥3 S-unit 可 fan-out / 长链编排型 / 用户点名）→ 登记『CreateWorkflow 路由（39.8 条件命中）』并执行期按 39.8 三件套主动创建；未命中 → Rule 21.4 独立性守门调度（并行默认+声明制）]
**/goal 对齐（Rule 40.3）**: [本计划 Goal+VC 即 session goal 的证据源;如用户已用 /goal 锚定本任务,在执行范围或 Goal 段注明映射;/goal 为用户侧 harness 命令,技能层不可代调]

> ## Phases
<!-- 
  WHAT: Break your task into 3-7 logical phases. Each phase should be completable.
  WHY: Breaking work into phases prevents overwhelm and makes progress visible.
  WHEN: Update status after completing each phase: pending → in_progress → complete
  Executor 字段(Rule 25.1):每个 Phase 必须声明执行体;主进程直做必须写例外理由;选型按 SKILL.md §子代理路由与模型分级路由表;Executor≠主进程的 Phase 必附 S-unit 派发单元表(Rule 22.6,示范见 Phase 3);S-unit 表「执行体」列:默认写"继承"(= Phase Executor),混用模型时逐行写具体 subagent_type(model);check-plan-dispatch.sh 在计划批准时校验(22.6/25.1)
-->

> ### Phase 1: Requirements & Discovery
<!-- 
  WHAT: Understand what needs to be done and gather initial information.
  WHY: Starting without understanding leads to wasted effort. This phase prevents that.
-->
- [ ] Understand user intent
- [ ] Identify constraints and requirements
- [ ] Document findings in findings.md
- [ ] 知识储备必读项已确认可获取(勾选「必要知识储备」表"已确认"列)
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** in_progress
- **Executor:** explore（mini）
<!-- 
  STATUS VALUES:
  - pending: Not started yet
  - in_progress: Currently working on this
  - complete: Finished this phase
-->

> ### Phase 2: Planning & Structure
<!-- 
  WHAT: Decide how you'll approach the problem and what structure you'll use.
  WHY: Good planning prevents rework. Document decisions so you remember why you chose them.
-->
- [ ] Define technical approach
- [ ] Create project structure if needed
- [ ] Document decisions with rationale
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** 主进程（例外理由:② 计划系统文件维护——Rule 25.3 白名单）

> ### Phase 3: Implementation
<!-- 
  WHAT: Actually build/create/write the solution.
  WHY: This is where the work happens. Break into smaller sub-tasks if needed.
-->
- [ ] Execute the plan step by step
- [ ] Write code to files before executing
- [ ] Test incrementally
- [ ] 规范召回（Rule 93）：每 3 个 S-unit/Phase 翻转主进程 Read ../task-discipline/references/execution-recall-card.md 并 progress 留 [recall] 行；压缩/恢复后第一动作
- [ ] **周期性会话记忆回顾（Rule 93/80.8⑤）**：每完成 3 个 Todo/S-unit（"3/5 步"节奏，config `periodic_review_interval_calls`），主进程重读会话记忆四载体——`findings.md`（结论/纠偏）+ `knowledge-brief.md` §2-§4（知识锚/易错点）+ `user-session-log.md` 尾部 ≤30 行（用户原话锚）+ `progress.md` 本 Phase 尾部（动作/测试）→ ①梳理（当前执行与记忆是否一致）②纠偏（偏移记 `[corrected]`，Rule 65.4）③反思（遗漏/未利用知识回填 findings/kb）④留痕 progress `[memory-review]` 行；与 3f/3g 同拍执行，mini/L0 档豁免
- [ ] **Git checkpoint（git-rework-guard）**：单个 S-unit/大改动完成即 `git add <scope 文件> && git commit`（不等整 Phase），commit message 含 task-id + Phase/S-unit 标识；返工/回退第一动作=`git log --oneline` 定位正确 commit → `git checkout <commit> -- <file>` 精确找回，禁凭记忆重做；方向彻底错=丢弃 wt/task-git-version-control-20261201 分支不污染 master（细则→worktree-isolation.md §4.5）；方向根本错误且阈值命中→弃旧开新(§4.6)：评估归因+用户确认→salvage-manifest 提取有效数据→从基线牵新 wt/task-git-version-control-20261201-rN→新计划 restarted_from 登记，旧计划 outcome=RESTARTED
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** code-assistant（haiku-1）
（示例为代码组画像；非代码任务按 template-mapping.md §九 机制画像选内容类执行体，如 article-writer）

<!-- S-unit 派发单元表(Rule 22.6 — Executor≠主进程的 Phase 计划期必填;每行 = 一次 Agent() 派发;单步 ≤step_max_files(2) 文件 / ≤step_max_lines(100) 行 / ≤step_max_minutes(15) 分钟,超限再拆而非升档;「执行体」列可写"继承"或具体 subagent_type(model);「输入」列在计划期预写材料包 = 路径 + ≤10 行摘要,执行期照单派发)
  机器契约(check-plan-dispatch.sh attest 校验):
  ① 预估时长列一律写 NNmin 格式(先估出可测的时长),逐行数值校验——超限= enforce 档硬阻断拒锁回炉重拆（Rule 59.1，2026-10-08 由 SKIPPED 提示升级）
  ② 输入列文件路径 token 计数 ≤2,超限= enforce 档硬阻断拒锁回炉重拆（Rule 59.1，2026-10-08 由 SKIPPED 提示升级）
  ③ 拆分决策基准 = 预估时间(用户裁决 09-17):写表时先给每行可测的 NNmin 预估,模型据此决定拆不拆,机侧校验行供 review 对照
  ④ ID 列一律纯数字（S1/S2…），禁字母后缀——check-plan-dispatch.sh 数据行正则不认 S2a 式命名，attest 拒锁（task-v076 教训）
  - 粒度三值列 Nf/Nl/Nmin 格式逐行校验,任一超 step_max_files/step_max_lines/step_max_minutes → enforce 拒锁
  - 伴飞技能列非「无」→ 校验对应 SKILL.md 路径存在(Rule 59.2)
  - Rule 68.1 前置依赖列必填,无依赖填 -（多依赖顿号分隔）
  - Rule 96.3 并行硬标注:前置依赖为 - 且独立性四问全 no 的 S-unit ≥2 个 → 必须声明并行组（frontmatter parallel_groups: 组名 + 行内注解 [parallel-group:<组名>];未声明且未按 Rule 68.2 登记全串行论证=计划缺陷,回炉补分析再 attest）
  - Rule 96.7 全局预算(checkpoint):单会话 Agent() 累计 >40 次或 >60min 触发强制 checkpoint 上报,可数单元 >20 须拆多个 ≤10 单元分批计划——防长链返工爆炸（判例 sess_ba603cf5 54 子代理/9h）;公共上下文一次蒸馏传引用(Rule 62.4b),禁每子代理全量回读
  - Rule 104.3 计划期标注：类别以目标列内（An）前缀标注（A1-A7 / 47.2 具名 / LOCAL 纯执行）——S-unit 表为 10 列固定列序（ID/目标/执行体/输入/验收/预估时长/粒度/伴飞/前置/状态，check-plan-dispatch.sh $4/$5/$7/$8 定位），禁增列、禁单元格管道转义
-->
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|----|------------|------------------------|-------------|---------|------|------|------|------|------|
| S1 | (A6) | 继承 | | | ≤15min | 1f/30l/15min | 无(示例) | - | pending |
| S2 | (A7) | 继承 | | | ≤15min | 1f/30l/15min | 无(示例) | - | pending |

> ### Phase 4: Testing & Verification
<!-- 
  WHAT: Verify everything works and meets requirements.
  WHY: Catching issues early saves time. Document test results in progress.md.
-->
- [ ] Verify all requirements met
- [ ] Document test results in progress.md
- [ ] Fix any issues found
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** code-runner-agent（mini）

<!-- Executor≠主进程的 Phase 必附 S-unit 表（Rule 22.6；模板 CA-3 判例 task-tpl-verify-fix-20261113） -->
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|----|------------|------------------------|-------------|---------|------|------|------|------|------|
| S1 | (A6) <示例> | 继承 | | | ≤15min | 1f/30l/15min | 无 | - | pending |

> ### Phase 5: Delivery
<!-- 
  WHAT: Final review and handoff to user.
  WHY: Ensures nothing is forgotten and deliverables are complete.
-->
- [ ] Review all output files
- [ ] Ensure deliverables are complete
- [ ] Deliver to user
- [ ] 全文档收尾回读梳理记录（Rule 84.14）：全量回读六文档体系→五维互洽→偏移迭代→收敛出口（连续一轮零新发现）后才出 outcome
- [ ] 归档计划：check-complete exit 0 后先 `bash <skill>/scripts/set-active-plan.sh --clear` 再 `bash <skill>/scripts/archive-plan.sh task-git-version-control-20261201 --root <plans根>`（Rule 81；守卫拒绝时登记理由不强移）
      <!-- task-kb-auto-capture-20261022 增：收尾主动触发——归档与知识提取为收尾默认动作，勿依赖人想起手动跑 -->
- [ ] 知识提取入库（条件式：项目存在 scripts/kb-sync-from-plan.sh 知识库机制则必做；不存在则登记「跳过：无知识库机制」）：`bash scripts/kb-sync-from-plan.sh <plan-dir>` 生成 draft → 精炼改名（去 _draft- 前缀、补行号锚、主题化去重）→ `bash scripts/kb-rebuild-index.sh`；条目规范见 knowledge/README.md（项目级 knowledge-brief.md §7 入库回链段，若有）<!-- 路径基准双轨：归档/模板类命令 <skill>/=技能根；kb-* 脚本实体在仓库根 scripts/（项目相对），勿混统一（2026-10-23 task-kb-cr-lits-20261023 CR MAJOR-1 回退） -->
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单）

> ## 🛡 防倒退终检（交付/合并前强制）
<!-- Rule 111（2026-11-20 task-antiregress-tplgov-20261120）：交付/合并前对照「📦 进度产出基线」逐项判定。对既有产出的删除/降级/替换须登记消费方影响评估且净效果≥0，否则 BLOCK（禁止拆东墙补西墙，[PROGRESS-REGRESSION] P0）。 -->
| 检查项 | 判定方法（机器/可复核） | 证据锚 | 结果 |
|--------|-------------------------|--------|------|
| 既有能力未削弱 | 对照 📦 基线逐项：无未登记删除/降级/替换 | <grep/diff/路径锚> | <PASS/FAIL> |
| 模板解析兼容 | 模板/守卫解析与既有触点兼容（按任务触点验证） | <命令/输出锚> | <PASS/FAIL> |
| 净效果≥0 逐项对照 | 变更涉及既有产出时：消费方影响已登记且净效果≥0（对照 Rule 111.3） | <登记/证据锚> | <PASS/FAIL/不适用> |
| selftest 同集零增量 | 与动工前基线 FAIL 集对比无新增 FAIL | <baseline/final diff> | <PASS/FAIL> |
| 部署位无漂移 | 部署位与产物逐位对照无漂移（按任务部署机制实测） | <diff=0 清单/锚> | <PASS/FAIL/不适用> |

> 净效果判据（Rule 111）：既有产出的删除/降级/替换须登记消费方影响评估且**净效果≥0**，否则 `BLOCK`（禁止拆东墙补西墙，`[PROGRESS-REGRESSION]`）。

> ## 🔁 收尾回读梳理记录（Rule 84.14 — 迭代环留痕，交付前必填）
<!-- 每轮一行：轮次/发现/处置；连续一轮零新发现才可出 outcome（收敛出口，轮次不设上限）；
     发现面=需求↔目标↔执行↔验证↔知识五维互洽（偏移/遗漏/未利用知识） -->
| 轮次 | 发现（偏移/遗漏/未利用知识） | 处置（修复动作+证据） |
|------|------------------------------|----------------------|
| 1    |                              |                      |

> ## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown（SKILL.md/references/templates）中的历史旁注 / 过期注 / 残留物；**代码文件注释不在清理范围、受保护** | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释不进 Agent 上下文、便于后期理解，属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

> ## 🔀 隔离决策（冲突分析 — 实现类默认首选 worktree）
<!-- 
  WHAT: check-conflicts.sh 扫描结果与工作树隔离决策。
  WHY: 本仓多为运行中基础设施(skills/hooks/config 被所有会话实时使用),直接改动可能使功能工作期间半残;
       worktree 隔离 = 改动在副本上完成,验证后原子合并回原分支。
  WHEN: 计划创建时(init 后)运行 check-conflicts.sh 并填写;合并回后更新 merge_back。
-->
| 字段 | 值 |
|------|-----|
| `conflict_scan` | `safe` / `risk`（信号①-⑤ 摘要） |
| `isolation` | `worktree`（实现类默认首选） / `direct`（纯文档/调研或用户否决） |
| `worktree_path` | `<project-root>/tmp/worktrees/task-git-version-control-20261201` 或 n/a(Rule 100:tmp/ 入 .gitignore) |
| `branch` | `wt/task-git-version-control-20261201` 或 n/a |
| `merge_back` | `pending` / `merged(<commit>)` / n/a |

> 契约详见 `/mnt/data/dev/task-planner-skill/skills/task-planner/references/worktree-isolation.md`（决策矩阵/生命周期/合并回合约/反模式，按需加载）；触发：填写隔离决策区块、判定 worktree/direct 或执行合并回时；关键词：worktree 隔离 合并回 决策矩阵

> ## 📊 FMEA 预演（规划期 — v063 方法论引入，指针 /mnt/data/dev/task-planner-skill/skills/task-planner/references/methodology.md §R2）

<!--
  WHAT: 对每个 Phase 枚举失败模式，打 S(严重度)/O(频度)/D(探测难度) 各 1-10 分，RPN=S×O×D。
  WHY: RPN>100 的高风险 Phase 必须预先登记兜底动作（对齐 Rule 22.3 五档兜底链，task-v113 后含 22.3.0 资料先行档），避免执行期临时决策。
  WHEN: 计划创建时填写（高 RPN 项）；纯文档/调研类小任务可写 n/a。
  开关键: config.json#fmea_enforce（默认 warn；enforce 档下 RPN>100 无兜底登记 = 计划无效）。
-->

| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作（RPN>100 必填，对齐 22.3 ①-⑤） |
|-------|---------|---------|---------|---------|-----------|---------------------------------------------|
| Phase 1 | （示例）依赖配置缺失 |  |  |  |  |  |

**填写规则**：RPN>100 的 Phase → 兜底动作列必填（写清走 22.3 哪一档：改派/拆细/降档/主进程接管/AskUserQuestion）；RPN≤100 可留空。本表是规划期预演，执行期实际失败仍走 Rule 22.3 完整兜底链，两者不互相替代。（AskUser/呈报按 Rule 70 四要素）

> ## 🔁 原生 Todo 同步（S1–S5 强制）
<!-- 
  WHAT: 计划文档 ↔ 原生 Todo（TodoWrite / Task 系统）的同步状态追踪。
  WHY: 计划文档是唯一事实源，Todo 是执行视图；不同步 = 执行视图丢失目标。
  WHEN: S1 计划创建后建映射 / S2 Phase 状态变更后紧邻同步 / S3 收到 [plan-sync] 提醒立即回写 / S4 会话结束前终态同步 / S5 用户新指令影响计划后先改计划再重映射 Todo。
-->
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|-------|-----------|--------------|------|
| Phase 1 | ☐ |  |  |
| Phase 2 | ☐ |  |  |
| Phase 3 | ☐ |  |  |
| Phase 4 | ☐ |  |  |
| Phase 5 | ☐ |  |  |

**基线组 B1-B11（S1 建组必含，B1-B5 逐字保留；B6-B8 不动；2026-11-24 task-session-regression-20261124）**：
B1 修改后验证 / B2 Phase翻转校验 / B3 终验VC复验 / B4 收尾回读 / B5 Todo终态 / B6 引擎检测（OpenSpec/Superpowers）/ B7 对齐核查 / B8 worktree核验 / B9 任务开始前备份 / B10 修改后备份 / B11 Git差异分析与处置。
B9 基线快照：`bash <skill>/scripts/git-baseline.sh snapshot <plan-dir>`；B10 检查点：`bash <skill>/scripts/git-baseline.sh checkpoint <plan-dir> --label <id>`；B11 差异分析：`bash <skill>/scripts/git-baseline.sh diff <plan-dir>`。B9-B11 完成判据=sidecar 证据 `<plan-dir>/.git-baseline.json`，非 todo 勾选。
门禁：B6 未留痕不得声称按引擎推进；B8 未勾实现类不得直接改主树；B9 无基线证据=受管写入未完成；B10 无检查点=Phase 禁 complete；B11 unresolved>0=Phase 禁 complete 且禁出 outcome；缺失（含 B9-B11）=S3 当次重建。

> 契约详见 `/mnt/data/dev/task-planner-skill/skills/task-planner/references/todo-sync.md`（映射规则/工具选择/hook 响应协议/反模式，按需加载）；触发：执行 Todo 同步、处理 plan-sync 提醒或核对 S1-S5 映射时；关键词：Todo同步 plan-sync 映射 S1-S5

> ## Key Questions
<!-- 
  WHAT: Important questions you need to answer during the task.
  WHY: These guide your research and decision-making. Answer them as you go.
  EXAMPLE: 
    1. Should tasks persist between sessions? (Yes - need file storage)
    2. What format for storing tasks? (JSON file)
-->
1. [Question to answer]
2. [Question to answer]

> ## Decisions Made
<!-- 
  WHAT: Technical and design decisions you've made, with the reasoning behind them.
  WHY: You'll forget why you made choices. This table helps you remember and justify decisions.
  WHEN: Update whenever you make a significant choice (technology, approach, structure).
  EXAMPLE:
    | Use JSON for storage | Simple, human-readable, built-in Python support |
-->
| Decision | Rationale |
|----------|-----------|
|          |           |

> ## Errors Encountered
<!-- 
  WHAT: Every error you encounter, what attempt number it was, and how you resolved it.
  WHY: Logging errors prevents repeating the same mistakes. This is critical for learning.
  WHEN: Add immediately when an error occurs, even if you fix it quickly.
  EXAMPLE:
    | FileNotFoundError | 1 | Check if file exists, create empty list if not |
    | JSONDecodeError | 2 | Handle empty file case explicitly |
-->
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|-------|---------|------------|---------------------------|
|       | 1       |            | → progress.md Error Log   |

> ## Notes
<!-- 
  REMINDERS:
  - Update phase status as you progress: pending → in_progress → complete
  - Re-read this plan before major decisions (attention manipulation)
  - Log ALL errors - they help avoid repetition
  - Never repeat a failed action - mutate your approach instead
-->
- Update phase status as you progress: pending → in_progress → complete
- Re-read this plan before major decisions (attention manipulation)
- Log ALL errors - they help avoid repetition

> ## 🚨 Drift Log（漂移检测记录）
<!-- 
  WHEN: 每次派发 drift-checker 偏移检查（Rule 61 载体）后追加一行记录
  FORMAT: | timestamp | 结果 | VC条目 | 结论 |
-->
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|
|      |             |        |      |

> ## 📦 Batch Report（批量处理质量门控 — Rule 18.6,批量任务必填）
<!-- 
  WHEN: chain_mode: fan-out 或 批量操作 ≥5 单元时必填;纯单次任务可删除整个区块
  WHY: 批量操作禁止以牺牲质量/准确性为代价(Rule 18);前置 3 问 + 双采样抽检 + 失败率熔断的落盘证据
  校验: failure_rate >5% → Phase 禁止 complete;sampled_fail >0 → 整批未验证;pre_check 缺项 → plan-writer 校验失败
  完整模板: /mnt/data/dev/task-planner-skill/skills/task-planner/templates/batch_report.md | 规则详解: /mnt/data/dev/task-planner-skill/skills/task-planner/references/batch-quality-gate.md
  留空会被 check-complete 18.6 门拦（判例同上）
-->
| 字段 | 值 |
|------|-----|
| `total` | n/a（非批量任务或填写实际数量） |
| `success` | n/a（非批量任务或填写实际数量） |
| `failed` | n/a（非批量任务或填写实际数量） |
| `failure_rate` | n/a（非批量任务；批量时填实际比率，>5% → STOP;>20% → 熔断回滚） |
| `sampled_pass` | n/a（非批量任务；批量时填运行后抽 10% 结果） |
| `sampled_fail` | n/a（非批量任务；批量时填运行前抽 2 结果，>0 → 整批熔断） |
| `pre_check` | n/a（非批量任务；批量时填 Q1:否/Q2:有/Q3:能） |
| `rollback_point` | n/a（非批量任务；批量时填回滚点，为空 → 禁止批量） |

> ## 📊 委派统计（Rule 25.4 — 终验前必填）
<!-- 
  WHAT: 本计划子代理 vs 主进程的执行分布统计。
  WHY: 子代理占比需要可见反馈闭环;委派率 < config.json#delegation_rate_floor(默认 0.7)或含白名单外理由 → outcome 最高 PARTIAL(白名单见 critical-rules.md Rule 25.3)。
  WHEN: 每个 Phase complete 后更新;终验交付前必须完整。
-->
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |
| 激活子代理数（Rule 96.5） | （Agent() 派发总次数） |
| 最大并行宽度（Rule 96.5） | （并行组数 / 最宽组宽,如 2 组 / 最宽 3） |
| 串行化例外理由（Rule 96.4） | （逐组一句话;无则写 none） |

> ## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
<!--
  WHEN: 每次 Agent() 派发前填一行;子代理返回 30s 内主进程必须 Read 实际产出 + 紧邻 Edit findings.md 回填结论(「findings 落点」列记段落锚点),两动作完成才在「备注」列勾 verify_done;failed/timeout 行必须回填 checkpoint 路径列(Rule 22.8.4)
  WHY: 子代理规模限制 + 交接文件保障(Rule 22);findings 回填绑定(Rule 19.1/22.5)防止结论只留会话记忆
  状态枚举: queued/pending/running/done/partial/timeout/failed/blocked/scaling-redispatch(22.3.1 provider 失败改派)
  列说明: 备注列 = 低频列折叠单列(rescue 换档挽救记录 档位/结果/时间,failed|timeout 行必填,Rule 22.7;retry_count = 22.3 retry_limit 计数,初值 0,每次重试 +1;verify_done☐ = Read 产出 + findings 复核/回填双条件,Rule 22.5)——字段内容不删,仅列位折叠;verify_done 无机器消费(grep 实证 scripts/*.sh 除 selftest 零命中),为人工义务,不声称机器门
  派发 prompt 八字段模板: /mnt/data/dev/task-planner-skill/skills/task-planner/templates/subagent_dispatch.md
  # [2026-09-27 task-v091 B-2] 单写者澄清+Handoff 低频列折叠（verify_done 无机器消费如实披露）
-->

| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|------|--------------|----------------|------|--------------|---------------|--------------|----------------|------------------------|
| 1 | | | | queued | | | | | - / 0 / ☐ |
| 2 | | | | | | | | | - / 0 / ☐ |
| 3 | | | | | | | | | - / 0 / ☐ |

> ## 🔗 Chain 区块交接配置（可选）

<!-- 仅多 skill 接力任务填写（如：调研→创作→发布）。单 skill 任务可删除此整个区块。 -->

> ### Chain 模式

| 字段 | 值 |
|------|-----|
| **chain_mode** | `single` / `linked`（串行接力）/ `fan-out`（一对多派发） |
| **current_block** | Block 1 |
| **handoff_on_complete** | ✅ 是 / ❌ 否 |

> ### Block 1: [本块名称]（当前块）

| 字段 | 值 |
|------|-----|
| **goal** | [本 block 独立目标] |
| **depends_on** | none |
| **passes_to** | Block 2: `[交接产物路径]` |
| **status** | in_progress / pending / complete |

> ### Block 2: [下游块名称]

| 字段 | 值 |
|------|-----|
| **goal** | [下游 block 目标] |
| **depends_on** | Block 1 → `[交接产物路径]` |
| **passes_to** | Block 3: `[...]` |
| **status** | pending |

<!-- 追加 Block N 时使用相同结构 -->

> ### 🔗 Handoff 追踪表

| Block | 状态 | 交接产物路径 | 验证命令 | 实际完成时间 |
|-------|------|------------|---------|-------------|
| Block 1 | - | - | - | - |
| Block 2 | - | - | - | - |

---
<!-- ★ Block 分隔符：每个独立交接区块下方用 --- 分隔，格式如下 -->
<!--
> ### Block 2: [名称]
> ## Goal
...
> ## Phases
...
（复制完整 task_plan 结构，仅包含本 block 的 Phase 和 VC）
-->
