<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-b6-plan-mode-channel-20261205

- task_id: `task-b6-plan-mode-channel-20261205`
- 时间: created_at=2026-12-04T18:53:11Z / updated_at=2026-12-04T19:14:12Z
template_type: mini-lite
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: mini
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-planner/scripts/**,skills/task-planner/config/**,skills/task-planner/references/**,skills/task-discipline/references/**,plans/task-b6-plan-mode-channel-20261205/** exclude=tmp/**,~/.zcode/**
> ▶ 现在做（未执行不得结束回合）：补齐 B8「worktree核验或EXEMPT声明」；命令：test -f /mnt/data/dev/task-planner-skill/tmp/worktrees/task-b6-plan-mode-channel-20261205/plans/task-b6-plan-mode-channel-20261205/.git-baseline.json -o "$(python3 -c \"import json;print(json.load(open('/mnt/data/dev/task-planner-skill/tmp/worktrees/task-b6-plan-mode-channel-20261205/plans/task-b6-plan-mode-channel-20261205/plan-state.json')).get('isolation',{}).get('merge_back',''))\")" = "EXEMPT"


## 🎯 用户需求原文
- **R1（目标）** 解决skill设计缺陷 task-planner 完成度门 B6 仍 rc=1：其白名单只认 brainstorming/writing-plans/openspec-* 六技能，不认本任务实际走的 plan-mode 设计通道

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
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
| A1 | 分析/调研/提案委派登记或N/A | [ ] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 解决skill设计缺陷 task-planner 完成度门 B6 仍 rc=1：其白名单只认 brainstorming/writing-plans/openspec-* 六技能，不认本任务实际走的 plan-mode 设计通道 | VC1 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/scripts/**, skills/task-planner/config/**, skills/task-planner/references/**, skills/task-discipline/references/**, plans/task-b6-plan-mode-channel-20261205/** | tmp/**, ~/.zcode/** | plan+user | 2026-12-04T18:54:10Z |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 B8「worktree核验或EXEMPT声明」；命令：test -f /mnt/data/dev/task-planner-skill/tmp/worktrees/task-b6-plan-mode-channel-20261205/plans/task-b6-plan-mode-channel-20261205/.git-baseline.json -o "$(python3 -c \"import json;print(json.load(open('/mnt/data/dev/task-planner-skill/tmp/worktrees/task-b6-plan-mode-channel-20261205/plans/task-b6-plan-mode-channel-20261205/plan-state.json')).get('isolation',{}).get('merge_back',''))\")" = "EXEMPT"

## Decisions Made
| Decision | Rationale |
|---|---|
| B6 设计通道判定下沉到 scripts/lib/design_channels.py 注册表；新增 plan-mode 通道，三处判定点统一消费；禁在三处门内散落硬编码六技能白名单 | 锚=skills/task-planner/scripts/lib/design_channels.py:1；缺陷根因=把真实设计过程绑死在 SP/OS 技能名，plan-mode 产物再实也过不了门 |
