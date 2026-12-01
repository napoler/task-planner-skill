<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-git-version-control-20261201

- task_id: `task-git-version-control-20261201`
- 时间: created_at=2026-11-30T21:15:01Z / updated_at=2026-12-01T01:33:01Z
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
| G1 | 每次任务/阶段收尾都产生 git log 可见的真实提交并打 tag | git log: 3e93078a/05f6923f/d3161de9/6654b832/23b4a649；tags task/task-git-version-control-20261201/001..004 |  |
| G2 | 任意任务/阶段可一条命令回滚到指定提交 | git-baseline.sh recover --list 输出 REAL 1-4；selftest-git-commit T4 restore PASS |  |
| G3 | 遗留脏改动自动补提交，不阻塞用户 | SessionStart 与 UserPromptSubmit 双触发快照；wip/carryover/20261201-all @82560dff 含 13 文件（活会话在途亦留档） |  |
| G4 | 存量积压清零并保留安全备份 | backup/pre-git-sync-20261201 + 两批提交 + 897 机器产物脱管；非他会话文件 git status=0 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 真实提交 | 每次任务/阶段收尾都产生 git log 可见的真实提交并打 tag | git log --oneline 与 git tag -l 可见 task/* 标签 | - | complete |
| G2 | 可回滚 | 任意任务/阶段可一条命令回滚到指定提交 | git-baseline.sh recover --restore <sha｜tag> 成功还原并留 pre-restore 检查点 | - | complete |
| G3 | 不卡死 | 遗留脏改动自动补提交，不阻塞用户 | SessionStart 对无活会话计划的脏改动自动 carryover 提交 | - | complete |
| G4 | 存量清零 | 存量积压清零并保留安全备份 | git status --porcelain 为空且 backup/pre-git-sync-20261201 tag 存在 | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P0 | complete | S1, S2 | VC1, VC2 | 安全网与可恢复性盘点 | 2026-11-30T21:45:49Z |  |
| P1 | complete | S3, S4, S5, S6 | VC1, VC8 | 存量分批提交 | 2026-11-30T21:55:15Z |  |
| P2 | complete | S7, S8, S9, S10, S11, S12 | VC2, VC3, VC4, VC5, VC8 | 机制固化 | 2026-11-30T22:07:17Z |  |
| P3 | complete | S13, S14, S15, S16 | VC6, VC7 | 实弹验证/回归/合并/部署 | 2026-11-30T22:20:35Z |  |
| P4 | complete | S17, S18, S19, S20, S21, S22 | VC9, VC10, VC11 | 无风险分支记录（wip branch-snapshot + carryover 两段化） | 2026-11-30T23:43:56Z |  |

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
| VC9 | branch-snapshot 生成的 wip 分支包含当前全部脏改动，且 HEAD/index/工作树 sha 前后不变 | bash skills/task-planner/scripts/selftest-git-commit.sh --only snapshot | T10：branch-snapshot 后 index/HEAD/status 三 sha 不变；wip/carryover/20261201-all @1593d1a2 含 18 文件 |
| VC10 | 活会话持有计划时 SessionStart 仍生成 wip 分支记录（不再跳过） | bash skills/task-planner/scripts/selftest-git-commit.sh --only live | T12 活 owner 仍落 wip 分支且主分支 HEAD 不变；T13 每轮输入前 600s 节流快照 |
| VC11 | recover --list 输出 WIP 行并给出取回命令 | bash skills/task-planner/scripts/selftest-git-commit.sh --only recover | recover --list 输出 WIP wip/carryover/20261201-all 344c28df + diff/checkout 提示（T11） |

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
- **R 锚定**：R1/R3（版本控制失效/无法恢复）→ VC1/VC2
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
- **R 锚定**：R1/R2（改完不提交）→ VC1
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
- **Executor:** general-coder
- **R 锚定**：R1/R2/R5（主动维护不卡死）→ VC2/VC3/VC4/VC5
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
| S11 | [P2] 规则与文档（补真实提交义务与恢复手册） | general-coder | references/critical-rules*.md,plan-workflow-part02.md,todo-sync.md,README_zh.md,CONTRIBUTING_zh.md | grep -q 版本控制与恢复 README_zh.md | 60min | ≤200行 | 无 | - [parallel-group:no] | pending |
| S12 | [P2] selftest-git-commit（夹具验证 commit/tag/scope/recover/gate/carryover） | general-coder | skills/task-planner/scripts/selftest-git-commit.sh | bash selftest-git-commit.sh | 90min | ≤300行 | 无 | - [parallel-group:no] | pending |

### Phase 3: 实弹验证/回归/合并/部署
- **Status:** complete
- **Started:** 2026-11-30T22:20:35Z
- **Executor:** executor
- **R 锚定**：R4/R5（可自助回退）→ VC6/VC7/VC8
- [ ] V-3.1: VC6（Phase 3 验证契约映射）
- [ ] V-3.2: VC7（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S13 | [P3] 实弹闭环（造脏→拒翻→提交→改坏→restore） | executor | tmp/ | 闭环命令全 PASS | 30min | ≤80行 | 无 | - [parallel-group:no] | pending |
| S14 | [P3] 全量回归（run-selftests --fresh + verify.sh） | executor | (no edits) | FAIL 不高于基线，verify 0 fail | 40min | (no edits) | 无 | - [parallel-group:no] | pending |
| S15 | [P3] 合并清理（smart-merge-back + 清理 worktree/branch） | executor | tmp/worktrees/** | git worktree list 无本任务 | 20min | (no code) | 无 | - [parallel-group:no] | pending |
| S16 | [P3] 部署与实测（install.sh --no-backup + 部署位 diff=0 + 新会话实测） | executor | ~/.zcode/skills/task-planner/** | diff -r 源 部署位 | 30min | (no edits) | 无 | - [parallel-group:no] | pending |

### Phase 4: 无风险分支记录（wip branch-snapshot + carryover 两段化）
- **Status:** complete
- **Started:** 2026-11-30T23:43:56Z
- **Executor:** general-coder
- **R 锚定**：R1/R2/R5（无风险记录/不主动卡死）→ VC9/VC10/VC11
- [x] V-4.1: VC9（Phase 4 验证契约映射）
- [x] V-4.2: VC10（Phase 4 验证契约映射）
- [x] V-4.3: VC11（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S17 | [P4] branch-snapshot 子命令（新增 branch-snapshot（--all/--branch/--label），make_tree+commit_tree+update-ref，零侵入） | general-coder | skills/task-planner/scripts/git-baseline.sh | selftest-git-commit T10 | 15min | 1f/95l/15min | 无 | - [parallel-group:no] | pending |
| S18 | [P4] carryover 两段化（无条件先 branch-snapshot；过期 owner 再主分支提交） | general-coder | skills/task-planner/scripts/zcode-sessionstart.sh | selftest-git-commit T11 | 15min | 1f/80l/15min | 无 | - [parallel-group:no] | pending |
| S19 | [P4] recover 列 WIP + 规则文档（recover --list 增 WIP 行；Rule 27.7/90.8 与 README 补临时分支纪律） | general-coder | skills/task-planner/scripts/git-baseline.sh | grep 临时分支 README_zh.md | 15min | 1f/40l/15min | 无 | - [parallel-group:no] | pending |
| S20 | [P4] selftest 扩展 + 存量落盘（T10/T11/T12；对真实残留执行 branch-snapshot wip/carryover/20261201-all） | general-coder | skills/task-planner/scripts/selftest-git-commit.sh | selftest-git-commit 12/12 | 15min | 1f/80l/15min | 无 | - [parallel-group:no] | pending |
| S21 | [P4] 规则条款补临时分支纪律（Rule 27.7/90.8 补 branch-snapshot 义务） | general-coder | skills/task-discipline/references/critical-rules-discipline-part05.md,skills/task-discipline/references/critical-rules-discipline-part08.md | grep branch-snapshot 两文件 | 15min | 2f/10l/15min | 无 | - [parallel-group:no] | pending |
| S22 | [P4] README/CONTRIBUTING 临时分支手册（补临时分支保管小节与一句话纪律） | general-coder | README_zh.md,CONTRIBUTING_zh.md | grep 临时分支 README_zh.md | 15min | 2f/40l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| none-justified | 本任务不修改既有业务硬约束，仅新增 Git 提交/恢复机制 | plans/task-git-version-control-20261201/task_plan.md |  |  |  |  |  |  |
| SPEC-01 | 所有任务/阶段产物必须形成真实 git 提交并可回滚（用户裁决 2026-12-01） | plans/task-git-version-control-20261201/user-session-log.md:42 | scope 内未提交条目数=0 且 本任务 wip 提交数≥1；缺一即 FAIL | 21480340ebc0 | logic | git log 含 wip(<task-id>) 提交且 scope 内 git status --porcelain 为空 | * | PASS |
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
| allow | skills/task-planner/scripts/selftest-git-commit.sh, README_zh.md, CONTRIBUTING_zh.md |  |

## Next Step
收尾：全量回归结果核对 + 部署对账 + 终验簿记提交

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
| 若不宜/不能进当前分支，必须 branch-snapshot 到 wip/carryover/<date>-<sid>；wip 分支只作记录不自动合并 | 用户 2026-12-01 二次指令：单独临时分支包含完整修改记录，合适时再合回；禁止以范围为由跳过无风险记录 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 全量 run-selftests --fresh 出现 23 个 FAIL，但逐用例单跑全部 PASS | 1 | 确认与另一会话并发 fresh 运行互相污染；改为独占运行 | 全量回归独占运行；失败集必须逐用例单跑复核后再定性 |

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
