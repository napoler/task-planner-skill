<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-read-delegation-20261203-rc

- task_id: `task-read-delegation-20261203-rc`
- 时间: created_at=2026-12-02T22:31:33Z / updated_at=2026-12-02T22:46:29Z
template_type: mini-lite
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: mini
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-planner/scripts/check-skill-modify.sh,skills/task-planner/scripts/selftest-skill-modify.sh,plans/task-read-delegation-20261203-rc/** exclude=AGENTS.md,~/.zcode/**,其他 skills/**
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-read-delegation-20261203-rc


## 🎯 用户需求原文
- **R1（目标）** 用户原话：关于第三点，你需要修改，发现了这么重大的缺陷，为什么不修改？
- **R2（目标）** 用户原话：关于第一条明确的有可以通过API创建，计划创建，计划自主执行，你为什么不是执行

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [ ] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | SP/OS 实际激活（具体步骤） | [ ] | 必须实际调用 Superpowers 或 OpenSpec 具体步骤并记录 [sp-activate:<brainstorming｜writing-plans｜openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] artifact=<非空产物路径>（或 [os-activate:...]）；仅探测/N/A 不通过 |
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

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话：关于第三点，你需要修改，发现了这么重大的缺陷，为什么不修改？ |  | 根因 |
| R2 | 目标 | 用户原话：关于第一条明确的有可以通过API创建，计划创建，计划自主执行，你为什么不是执行 |  | 裁决 |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | check-skill-modify.sh 授权源改为 plan-state.json（scope_boundary.include + scope_limits.allow），支持 glob/相对路径，保留 MD 反引号 legacy 回退 |  | deliverable |
| G2 | 新增 4 条行为夹具（授权放行/越界阻断/legacy 回退/空 include 不误放），静态断言升级为行为验证 |  | deliverable |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | check-skill-modify.sh 授权源改为 plan-state.json（scope_boundary.include + scope_limits.allow），支持 glob/相对路径，保留 MD 反引号 legacy 回退 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 新增 4 条行为夹具（授权放行/越界阻断/legacy 回退/空 include 不误放），静态断言升级为行为验证 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | in_progress | S1 | VC-1, VC-2 | 修复授权解析（plan-state 源 + glob） | 2026-12-02T22:44:53Z |  |
| P2 | in_progress | S2 | VC-1, VC-3, VC-4 | 行为夹具 + 回归验证 + 合并 | 2026-12-02T22:46:29Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 |  |
| R2 |  |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | extended selftest 全 PASS（11 PASS / 0 FAIL） | bash skills/task-planner/scripts/selftest-skill-modify.sh |  |
| VC-2 | 真实运行态：活跃计划已登记 scope 时，写 skills/ 文件不再告警（exit 0） | TASK_PLANNER_SKILL_MODIFY_ENFORCE=enforce bash skills/task-planner/scripts/check-skill-modify.sh pretool <in-scope file> |  |
| VC-3 | 全量 selftest 相对当前基线零新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC-4 | 既有 selftest-skill-modify / scope-boundary / skill-split 不回归 | bash skills/task-planner/scripts/selftest-scope-boundary.sh && bash skills/task-planner/scripts/selftest-skill-split.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 修复授权解析（plan-state 源 + glob）
- **Status:** in_progress
- **Started:** 2026-12-02T22:44:53Z
- **Executor:** 主进程（mini 直做，25.3⑥）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-1.1: VC-1（Phase 1 验证契约映射）
- [ ] V-1.2: VC-2（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 改写授权判定为权威源优先（加注入点 → plan-state 提取 → glob 匹配 → legacy 回退） | 主进程（mini 直做，25.3⑥） | skills/task-planner/scripts/check-skill-modify.sh | VC-2 | 12min | 1f/40l/12min | 无 | - | pending |

### Phase 2: 行为夹具 + 回归验证 + 合并
- **Status:** in_progress
- **Started:** 2026-12-02T22:46:29Z
- **Executor:** 主进程（mini 直做，25.3⑥）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-2.1: VC-1（Phase 2 验证契约映射）
- [ ] V-2.2: VC-3（Phase 2 验证契约映射）
- [ ] V-2.3: VC-4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 行为夹具与回归（4 夹具 → 跑门 → 全量对照 → 合并） | 主进程（mini 直做，25.3⑥） | skills/task-planner/scripts/selftest-skill-modify.sh | VC-1,VC-3,VC-4 | 15min | 1f/30l/15min | 无 | - | pending |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/scripts/check-skill-modify.sh, skills/task-planner/scripts/selftest-skill-modify.sh, plans/task-read-delegation-20261203-rc/** | AGENTS.md, ~/.zcode/**, 其他 skills/** | plan+user | 2026-12-02T22:39:30Z |

## Current Phase
Phase 1

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-read-delegation-20261203-rc

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| conflict_scan | risk（改受管门脚本，worktree 隔离） |
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-read-delegation-20261203-rc |
| branch | wt/task-read-delegation-20261203-rc |
| merge_back | merged(c780d80f) |

## Decisions Made
| Decision | Rationale |
|---|---|
| 授权源改为 plan-state.json，保留 render 反引号回退 | render 派生视图不带反引号是缺陷根因，锚=skills/task-planner/scripts/check-skill-modify.sh:81-125；legacy 回退保旧计划兼容 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| REPO_ROOT 计算少一层（=.../skills），导致仓库相对路径匹配失效 | 1 | 不改既有 REPO_ROOT 语义（另被计划解析复用），改为追加 */<token> 任意前缀 glob 匹配 | selftest SM-09/SM-11 行为夹具守护授权生效 |
