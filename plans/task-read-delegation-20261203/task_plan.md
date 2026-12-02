<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-read-delegation-20261203

- task_id: `task-read-delegation-20261203`
- 时间: created_at=2026-12-02T20:23:11Z / updated_at=2026-12-02T20:42:15Z
template_type: mini-lite
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: mini
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-dispatch/**,skills/plan-cost-guard/**,skills/task-planner/scripts/selftest-read-delegation.sh,skills/task-planner/scripts/selftest-registry.tsv,plans/task-read-delegation-20261203/** exclude=AGENTS.md,CLAUDE.md,README_zh.md,~/.zcode/**,其他 skills/**

## 🎯 用户需求原文
- **R1（目标）** 用户原话：我发现当前项目存在问题 比如下面这个明明就是一个文件内容读取竟然连续拆分为多次
- **R2（目标）** 用户原话：你这里最大的问题是将这个文件的读取放在了主进程中执行，因为主进程执行你来回读，读毫无意义的上下文堆积，导致整个任务偏移的非常严重。如果说你将该尤其你上面提到的一个大文件的读取，为什么不放在子代理中处理？这样的话就不会出现这种堆积上下文的问题，也可以使用相对较小的模型来降低负担。
- **R3（目标）** 用户裁决：三项一起治成一族；仅 skill 条款；静态锚 selftest；先只改源码部署另议；主进程直读上限=200 行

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
| R1 | 目标 | 用户原话：我发现当前项目存在问题 比如下面这个明明就是一个文件内容读取竟然连续拆分为多次 |  | 判例 |
| R2 | 目标 | 用户原话：你这里最大的问题是将这个文件的读取放在了主进程中执行，因为主进程执行你来回读，读毫无意义的上下文堆积，导致整个任务偏移的非常严重。如果说你将该尤其你上面提到的一个大文件的读取，为什么不放在子代理中处理？这样的话就不会出现这种堆积上下文的问题，也可以使用相对较小的模型来降低负担。 |  | 根因 |
| R3 | 目标 | 用户裁决：三项一起治成一族；仅 skill 条款；静态锚 selftest；先只改源码部署另议；主进程直读上限=200 行 |  | 裁决 |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 主进程禁止直读 >200 行文件正文（无论后续是否改动），必须派子代理只回收结论+锚点（Rule 13.1-13.3） |  | deliverable |
| G2 | 补齐悬空指针：task-dispatch/SKILL.md 真实存在 §子代理路由与模型分级（阈值单一数值源+模型档位+回执形态） |  | deliverable |
| G3 | 消除 500 行双源（plan-cost-guard 两处 + dispatch-part04 A4 行），统一引 Rule 13.1 |  | deliverable |
| G4 | 读取后行为边界（零命中不扩范围）+ 禁一次性内联脚本，纳入 13.5/13.7 |  | deliverable |
| G5 | 静态锚机器门守护上述全部：防指针再悬空、防旧文案回潮 |  | deliverable |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 主进程禁止直读 >200 行文件正文（无论后续是否改动），必须派子代理只回收结论+锚点（Rule 13.1-13.3） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 补齐悬空指针：task-dispatch/SKILL.md 真实存在 §子代理路由与模型分级（阈值单一数值源+模型档位+回执形态） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 消除 500 行双源（plan-cost-guard 两处 + dispatch-part04 A4 行），统一引 Rule 13.1 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | 读取后行为边界（零命中不扩范围）+ 禁一次性内联脚本，纳入 13.5/13.7 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G5 |  | 静态锚机器门守护上述全部：防指针再悬空、防旧文案回潮 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | in_progress | S1 |  | 重写 Rule 13.1-13.7 | 2026-12-02T20:40:38Z |  |
| P2 | in_progress | S2 |  | 补章节+修反向指令+消双源 | 2026-12-02T20:40:39Z |  |
| P3 | in_progress | S3 |  | 新增 selftest + registry 登记 | 2026-12-02T20:40:41Z |  |
| P4 | in_progress | S4 |  | 验证与收口 | 2026-12-02T20:40:42Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 |  |
| R2 |  |
| R3 |  |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | bash -n 通过且 --only read-delegation 全 PASS | bash skills/task-planner/scripts/run-selftests.sh --only read-delegation |  |
| VC-2 | selftest-registry 一致性 T01-T05 全 PASS | bash skills/task-planner/scripts/selftest-registry.sh |  |
| VC-3 | dispatch 域既有门零回归 | bash skills/task-planner/scripts/selftest-dispatch.sh |  |
| VC-4 | 全量 selftest FAIL 集与 master 基线对照零新增 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC-5 | 纪元未动：PLAN_EPOCH_MAX=124 保持 | grep -n PLAN_EPOCH_MAX=124 skills/task-planner/scripts/plan-constants.sh |  |
| VC-6 | 改动面仅限 7 个目标文件 | git diff --stat |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 重写 Rule 13.1-13.7
- **Status:** in_progress
- **Started:** 2026-12-02T20:40:38Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 2: 补章节+修反向指令+消双源
- **Status:** in_progress
- **Started:** 2026-12-02T20:40:39Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 3: 新增 selftest + registry 登记
- **Status:** in_progress
- **Started:** 2026-12-02T20:40:41Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 4: 验证与收口
- **Status:** in_progress
- **Started:** 2026-12-02T20:40:42Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-dispatch/**, skills/plan-cost-guard/**, skills/task-planner/scripts/selftest-read-delegation.sh, skills/task-planner/scripts/selftest-registry.tsv, plans/task-read-delegation-20261203/** | AGENTS.md, CLAUDE.md, README_zh.md, ~/.zcode/**, 其他 skills/** | plan+user | 2026-12-02T20:28:29Z |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 源码/规则载体（本任务唯一写入面） | skills/task-dispatch/references/critical-rules-dispatch-part01.md, skills/task-dispatch/references/critical-rules-dispatch-part04.md, skills/task-dispatch/SKILL.md, skills/plan-cost-guard/references/critical-rules-cost.md, skills/plan-cost-guard/references/cost-control.md, skills/task-planner/scripts/selftest-read-delegation.sh, skills/task-planner/scripts/selftest-registry.tsv | 其他 skills/**, 仓库 AGENTS.md, CLAUDE.md, README_zh.md |
| 计划目录（全期） | plans/task-read-delegation-20261203/** | 其他 plans/** |
| 部署位（本任务不写） |  | ~/.zcode/skills/**, ~/.claude/skills/**, ~/.agents/skills/**, ~/.config/opencode/skills/** |

## Current Phase
Phase 1

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| Rule 36 skill-modify warn 持续触发：check-skill-modify.sh 从 render 视图提取反引号 token，而 renderer 输出的 include 单元格无反引号 | 1 | warn 档不阻断；已登记 scope_boundary+scope_limits，门本身未改 | 单独任务修 check-skill-modify.sh 或 renderer 输出 |
