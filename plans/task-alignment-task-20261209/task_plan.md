<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-alignment-task-20261209

- task_id: `task-alignment-task-20261209`
- 时间: created_at=2026-12-09T12:05:15Z / updated_at=2026-12-09T13:53:59Z
template_type: code-edit
template_ref: skills/task-planner/templates/json/code-edit.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: followup-of:task-alignment-task-20261209
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 B8「worktree核验或EXEMPT声明」；命令：test -f /mnt/data/dev/task-planner-skill/plans/task-alignment-task-20261209/.git-baseline.json -o "$(python3 -c \"import json;print(json.load(open('/mnt/data/dev/task-planner-skill/plans/task-alignment-task-20261209/plan-state.json')).get('isolation',{}).get('merge_back',''))\")" = "EXEMPT"


## 🎯 用户需求原文
- **R1（目标）** /task-planner 修改完成任务后需要执行对齐任务  因为我发现当前执行后总是会导致 一部分修改了一部分遗留缺陷 必须进行对齐
- **R2（手段）** 形态=独立对齐任务 / 方案A 独立 Skill 入口；每次修改完成后必须跑并产出对齐报告
- **R3（手段）** 不新增机器门/config 键/锚点/B 步骤；不改 alignment-review；通用不绑定单一内容类型

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | 设计通道实际激活（SP/OS/plan-mode） | [x] | 必须实际走任一已登记设计通道并记录激活标记 + 非空 artifact：[sp-activate:<brainstorming｜writing-plans>] / [os-activate:<openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] / [plan-mode] 或 [plan-mode:<步骤>]（含 approved/ExitPlanMode）/ [plan-activate:plan-mode]；唯一事实源=scripts/lib/design_channels.py；仅探测/N/A 不通过 |
| B8 | worktree核验或EXEMPT声明 | [x] | 实现类需worktree；明确豁免写EXEMPT |
| B9 | Git基线快照（首次写入前） | [x] | B9证据读.git-baseline.json |
| B12 | SP/OS 技能承接收据（技能->产物） | [x] | 必须实际调用 SP/OS 具体步骤并记录 [sp-os-receipt] <skill> -> <artifact>（含 -> 或 →，产物非空）；裸探针可达/SP/OS:N/A 不通过 |
| B13 | Spec路由命中终判 | [x] | 命中路由须有route-receipts.jsonl末行 |
| B14 | 根因/风险线索包或N/A | [x] | 修复类PASS+后续任务；非修复类N/A+理由 |
| B19 | 规范基线扫描 | [x] | spec-scan/.spec-baseline侧车 |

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
| A1 | 分析/调研/提案委派登记或N/A | [x] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Skill Activations
- task-dispatch: 实现类改动需拆分与隔离派发 | all | 任务跨 3+ 文件或需并行派发
- verification-gate: 实现类交付需全链路验证 | final | 声明完成或 VC 终验时

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | /task-planner 修改完成任务后需要执行对齐任务  因为我发现当前执行后总是会导致 一部分修改了一部分遗留缺陷 必须进行对齐 | VC2, VC4, VC5 |  |
| R2 | 手段 | 形态=独立对齐任务 / 方案A 独立 Skill 入口；每次修改完成后必须跑并产出对齐报告 | VC1, VC3 |  |
| R3 | 手段 | 不新增机器门/config 键/锚点/B 步骤；不改 alignment-review；通用不绑定单一内容类型 | VC3, VC6 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 交付可独立调用的 alignment-task Skill：按变更集推导四族、产出逐文件对齐报告与缺项清单 |  |  |
| G2 | 真数据回放能抓到 writing-type.md 有 G1-G5 而 JSON 权威模板无的引用面缺项 |  |  |
| G3 | 入口接线到位：task-planner SKILL.md 调用句 + task_plan 模板两行，且不动门/config/锚点 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 交付可独立调用的 alignment-task Skill：按变更集推导四族、产出逐文件对齐报告与缺项清单 | test -f skills/alignment-task/SKILL.md && python3 -m py_compile skills/alignment-task/scripts/alignment-task.py && grep -Fq 四族 skills/alignment-task/SKILL.md | - | pending |
| G2 |  | 真数据回放能抓到 writing-type.md 有 G1-G5 而 JSON 权威模板无的引用面缺项 | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case writing-json-gap | - | pending |
| G3 |  | 入口接线到位：task-planner SKILL.md 调用句 + task_plan 模板两行，且不动门/config/锚点 | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case wiring-dual-source | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S2 | VC1 |  | 2026-12-09T12:48:01Z |  |
| P2 | complete | S3 | VC3, VC6 |  | 2026-12-09T12:48:03Z |  |
| P3 | complete | S4 | VC2, VC5 |  | 2026-12-09T12:48:07Z |  |
| P4 | in_progress | S5, S6 | VC4 |  | 2026-12-09T12:48:10Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC2, VC4, VC5 |
| R2 | VC1, VC3 |
| R3 | VC3, VC6 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 多文件修改后无强制对齐执行入口 | ALIGN-ANCHOR 只守文本锚、B17 只验字符串、ZCode 无 Stop hook；执行率 6/56 | 独立 alignment-task Skill 产出结构化报告 + open_count 机器断言；接线 JSON 权威源与 MD 教学视图双写 | VC2,VC5 |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 脚本可编译且 Skill 入口在位（SPEC-1/SPEC-2 口径对齐） | test -f skills/alignment-task/SKILL.md && test -f skills/alignment-task/scripts/alignment-task.py && python3 -m py_compile skills/alignment-task/scripts/alignment-task.py && grep -qF skills/ AGENTS.md && grep -qF skills/ CLAUDE.md | rc=0：SKILL.md/脚本在位，py_compile OK，AGENTS.md/CLAUDE.md 的 skills/ 口径命中（2026-12-09 复验） |
| VC2 | 真数据回放抓到 writing.template.json 缺 G1-G5（显式 base，实跑报告为证） | python3 skills/alignment-task/scripts/alignment-task.py --plan-dir plans/task-content-quality-contract-20261209 --base 72b268e6^ --output plans/task-alignment-task-20261209/alignment-realcase.json && grep -qF writing.template.json plans/task-alignment-task-20261209/alignment-realcase.json | rc=0：真数据回放生成 alignment-realcase.json，命中 writing.template.json 缺 G1/G5；见 plans/task-alignment-task-20261209/alignment-realcase.json |
| VC3 | 接线真生效：JSON 权威源与 MD 教学视图双写，四子句全源码面断言 | grep -qF alignment-task skills/task-planner/SKILL.md && grep -qF alignment-report skills/task-planner/templates/json/task_plan.template.json && grep -qF alignment-report skills/task-planner/templates/json/code-edit.template.json && grep -qF alignment-report skills/task-planner/templates/task_plan.md | rc=0：四源码面断言全命中（task-planner/SKILL.md、task_plan.template.json、code-edit.template.json、templates/task_plan.md） |
| VC4 | 五部署位三态对账 + 全量 selftest 零新增 FAIL + verify.sh 0 fail（部署后收尾阶段） | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case deployed-form && bash skills/task-planner/scripts/run-selftests.sh --fresh && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh | deployed-form 5/5 PASS；verify.sh 41 pass / 0 fail；C9 全量回归 master 93/26 vs 任务 92/27，唯一差异 selftest-hook-latency 经两端单独复跑裁定为环境波动（基线 2/2 rc=1，任务 1/3 rc=0），零新增真实回归，见 c9-baseline-fail-compare.md |
| VC5 | 零 open 断言：实跑报告结构化 open_count==0 才放行；有缺项时报告必须列出（判别性对照） | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case zero-open-assert | rc=0：selftest zero-open-assert PASS，判别性 fixture open_count 2→0 |
| VC6 | 通用性零写死：脚本不含 writing/小说/文章/novel/article 等内容类型字面 | ! grep -cF -e writing -e 小说 -e 文章 -e novel -e article skills/alignment-task/scripts/alignment-task.py | rc=0：grep -cF writing/小说/文章/novel/article = 0，机制零内容类型写死 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | alignment-report.md | markdown | VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE2 | skills/alignment-task/SKILL.md | markdown | VC1, VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · alignment-report.md
- **格式**：markdown
- **对应 VC**：VC2

**完整示例（可直接查看）**：

# 对齐任务报告 · task-alignment-task-20261209
- 基线: `5588a94e10ab`
- 变更集: 8 文件
- open_count: **15**
| 文件 | 字面面 | 引用面 | 部署镜像面 | 断言面 | 状态 |
| skills/alignment-task/SKILL.md | ✓ | ✓ | ✗ 部署位尚无此文件（待部署）: /home/terry/.zcode/skills | ✓ | pending |
| skills/task-planner/templates/json/code-edit.template.json | ✓ | ✓ | ✗ 部署位内容漂移: /home/terry/.zcode/skills/task- | ✓ | open |

**可复用模板（占位符版）**：

# 对齐任务报告 · {{task_id}}
- 基线: `{{base}}` / 变更集: {{changed_count}} 文件
- open_count: {{n}}
| 文件 | 字面面 | 引用面 | 部署镜像面 | 断言面 | 状态 |
| {{file}} | {{literal}} | {{reference}} | {{mirror}} | {{assertion}} | {{status}} |
- [{{issue_id}}] {{file}} / {{family}} — {{evidence}} → open

### 示例 OE2 · skills/alignment-task/SKILL.md
- **格式**：markdown
- **对应 VC**：VC1, VC3

**完整示例（可直接查看）**：

---
name: alignment-task
description: 每次修改完成后按变更集执行四族对齐核查
allowed-tools: Read, Bash, Skill
---
# alignment-task
## 触发
任何任务修改完成后、终验判定前
## 流水线
1. python3 skills/alignment-task/scripts/alignment-task.py --plan-dir <plan-dir> --base <sha>
2. Skill("alignment-review") -> CHANGES_REQUESTED
3. 回写结论至 <plan-dir>/alignment-report.md
4. 追缺项：open_count==0 才可出 outcome

**可复用模板（占位符版）**：

---
name: alignment-task
description: {{one_line_trigger}}
allowed-tools: Read, Bash, Skill
---
# alignment-task
## 触发
{{trigger_condition}}
## 流水线
1. python3 <skill>/scripts/alignment-task.py --plan-dir {{plan_dir}} --base {{base}}
2. Skill("alignment-review") -> {{APPROVED|CHANGES_REQUESTED}}
3. 回写结论至 {{report_path}}
4. 追缺项: open_count==0 才可出 outcome

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1:
- **Status:** complete
- **Started:** 2026-12-09T12:48:01Z
- **Executor:** general-coder(sonnet)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC1（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 实现四族推导与报告脚本（git diff 变更集→四族推导→部署位比对→报告骨架） | general-coder(sonnet) | skills/alignment-task/scripts/alignment-task.py | python3 -m py_compile skills/alignment-task/scripts/alignment-task.py |  | 2f/100l/15min | 无 | - | pending |
| S2 | [P1] 编写 Skill 编排入口（触发契约+四步流水线：跑脚本→调alignment-review→回写→追缺项） | general-coder(sonnet) | skills/alignment-task/SKILL.md | grep -Fq 四族 skills/alignment-task/SKILL.md |  | 1f/60l/10min | 无 | - | pending |

### Phase 2:
- **Status:** complete
- **Started:** 2026-12-09T12:48:03Z
- **Executor:** Code Assistant(haiku-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC3（Phase 2 验证契约映射）
- [x] V-2.2: VC6（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] task-planner 最小接线（JSON权威源(templates/json/*.template.json)+MD教学视图(templates/task_plan.md)双写调用句与报告路径；不改门/config/锚点；验收含真实渲染产物断言） | Code Assistant(haiku-1) | skills/task-planner/SKILL.md skills/task-planner/templates/task_plan.md skills/task-planner/templates/json/task_plan.template.json skills/task-planner/templates/json/code-edit.template.json | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case wiring-dual-source |  | 1f/60l/10min | 无 | - | pending |

### Phase 3:
- **Status:** complete
- **Started:** 2026-12-09T12:48:07Z
- **Executor:** general-coder(sonnet)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC2（Phase 3 验证契约映射）
- [x] V-3.2: VC5（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] selftest 与判别性回放（造 fixture 与 writing-json-gap 真数据回放，验证报告抓到缺项） | general-coder(sonnet) | skills/alignment-task/scripts/selftest-alignment-task.sh | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case writing-json-gap |  | 2f/100l/15min | 无 | - | pending |

### Phase 4:
- **Status:** in_progress
- **Started:** 2026-12-09T12:48:10Z
- **Executor:** cli-executor-agent(haiku-1)、general-ops(sonnet)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-4.1: VC4（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P4] 三态实测与全量回归（五部署位三态实测；全量 selftest 零新增 FAIL；verify.sh 0 fail） | cli-executor-agent(haiku-1) | skills/alignment-task/SKILL.md skills/alignment-task/scripts/alignment-task.py | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  | 1f/60l/15min | 无 | - | pending |
| S6 | [P4] 合并部署与清理（合并回 master + 部署五工具位 + 清理 worktree/分支） | general-ops(sonnet) | tmp/worktrees/task-alignment-task-20261209 | git log -1 --format=%s ｜ grep -q alignment-task |  | 1f/60l/15min | 无 | - | pending |

## 🧮 根源覆盖表
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 多文件修改后无强制对齐执行入口 | ALIGN-ANCHOR 只守文本锚、B17 只验字符串、ZCode 无 Stop hook；执行率 6/56 | 独立 alignment-task Skill 产出结构化报告 + open_count 机器断言；接线 JSON 权威源与 MD 教学视图双写 | VC2,VC5 |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 41da4f0c8c09 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | e4526a0fc5ee |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 378c6bda567e |  |  |  |  |
| SRC-13 | plans/task-alignment-task-20261209/findings.md | agents-path | pending | b8830a3a455a |  |  |  |  |
| SRC-14 | plans/task-alignment-task-20261209/knowledge-brief.md | agents-path | pending | bee737681c4c |  |  |  |  |
| SRC-15 | plans/task-alignment-task-20261209/notepad-learnings.md | agents-path | pending | 370df3873194 |  |  |  |  |
| SRC-16 | plans/task-alignment-task-20261209/plan-state.json | agents-path | pending | 4e7965abc060 |  |  |  |  |
| SRC-17 | plans/task-alignment-task-20261209/task_plan.md | agents-path | pending | 4f4a148f9f66 |  |  |  |  |
| SRC-18 | plans/task-alignment-task-20261209/verification.md | agents-path | pending | cf9dc7dfd45e |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | f3246810eaaa |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | a9c8fd86e9ed |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | faf3fb18b947 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | e54f42c0b7f7 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:1 | grep -Fq skills/ AGENTS.md = must：改动 skills/** 时若 AGENTS.md 声明对应口径则须同步；grep 无命中则 N/A 留证 | 41da4f0c8c09 |  |  | * |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | grep -Fq skills/ CLAUDE.md = must：改动 skills/** 时若 CLAUDE.md 声明对应口径则须同步；grep 无命中则 N/A 留证 | 97c282c9cf4b |  |  | * |  |

## Current Phase
Phase 4

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 B8「worktree核验或EXEMPT声明」；命令：test -f /mnt/data/dev/task-planner-skill/plans/task-alignment-task-20261209/.git-baseline.json -o "$(python3 -c \"import json;print(json.load(open('/mnt/data/dev/task-planner-skill/plans/task-alignment-task-20261209/plan-state.json')).get('isolation',{}).get('merge_back',''))\")" = "EXEMPT"

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(736e01f) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P1 | 四族推导漏项导致报告假绿 | 8 | 5 | 4 | 160 | 判别性回放 writing-json-gap 必须抓到缺项，未抓到禁进 P2 |
| P3 | 全量 selftest 绿但新 Skill 未部署 | 7 | 4 | 3 | 84 | 五部署位 md5/diff 实测 + verify.sh 对账，缺一不可 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 强制方式=独立对齐任务（用户裁决①） | 用户经 AskUserQuestion 裁决强制方式为独立对齐任务（非补执行率/非变更集覆盖门），见 plans/task-alignment-task-20261209/user-session-log.md:50 |
| 形态=方案A 独立 Skill 入口，不改门/config/锚点/B步骤 | 用户裁决形态为方案A独立 Skill 入口，且明确不新增门/config键/锚点/B步骤，见 plans/task-alignment-task-20261209/user-session-log.md:50 |
| 触发时机保持终验判定前/outcome前 | 用户原话要求修改完成任务后需要执行对齐任务，故触发点固定在终验判定前/outcome前，见 plans/task-alignment-task-20261209/user-session-log.md:50 |
| [sp-activate:brainstorming] artifact=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-alignment-task-20261209/docs/superpowers/specs/2026-12-09-alignment-task-design.md | brainstorming 承接物=设计规格文档，四节设计与 spec 均经用户批准，见 docs/superpowers/specs/2026-12-09-alignment-task-design.md:1 |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
| 上游源码/release | 依赖库源码与 release notes | URL + commit SHA/tag | 必读 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- **现成方案检索（Rule 75.3/75.4）**：代码编辑前必须先 GitHub 检索现成实现（gh CLI 搜仓库/issues）+官方文档——检索到现成实现评估借鉴/适配，未检索就自研=违规
- [x] 规范/标准 · 已确认
- [ ] 官方文档 · 已确认
- [x] 项目内部文档/知识库 · 已确认
- [ ] 文献/论文 · 已确认
- [ ] 图书/教程 · 已确认
- [ ] 上游源码/release · 已确认

## Current Phase
Phase 1

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
逐 Phase 登记工具面与理由;Executor 字段仍是委派门控机器事实源;mini 豁免
| Phase | 命中工具面 | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| `conflict_scan` | `safe` / `risk` |
| `isolation` | `worktree`(单仓)/ `direct`(用户明确说不用) |
| `worktree_path` | `<project-root>/tmp/worktrees/<task-id>`(Rule 100:临时产物统一当前项目 tmp/,tmp/ 入 .gitignore) |
| `branch` | `wt/<task-id>` |
| `merge_back` | `pending` → `merged(<commit>)` |

## 🔁 原生 Todo 同步
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|---|---|---|---|
| Phase 1 | ☐ |  | 读现状 |
| Phase 2 | ☐ |  | 实施修改 |
| Phase 3 | ☐ |  | 编译测试 |
| Phase 4 | ☐ |  | Code Review |
| Phase 5 | ☐ |  | 提交收尾 |
- [ ] Phase 1 · Todo 已建
- [ ] Phase 2 · Todo 已建
- [ ] Phase 3 · Todo 已建
- [ ] Phase 4 · Todo 已建
- [ ] Phase 5 · Todo 已建

## Key Questions
1. 修改涉及哪些上下游调用方?
2. 是否有现成的测试覆盖?
3. 是否需要更新文档?

## Decisions Made
| Decision | Rationale |
|---|---|
|  |  |

## Errors Encountered
| Error | Attempt | Resolution |
|---|---|---|
|  | 1 |  |

## Notes
- 每次 Phase 完成 → 派发 `drift-checker` 偏移检查（Rule 61 载体）
- 修改必须派 `code-assistant`/`executor` 子代理,主进程不直接 Edit 业务代码

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
|  |  |  |  |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理执行 Phase 数 / 总 Phase 数 | / |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
每次 Agent() 派发前填一行;子代理返回后 Read 产出+findings 回填双条件才勾 verify_done(Rule 22.5)
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  |

## Phases 派发表骨架（S-unit 10 列固定列序——check-plan-dispatch.sh $4/$5/$7/$8 定位，禁增列/禁单元格管道转义；类别=目标列内（An）前缀）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | （A6） | 继承 |  |  | 10min | 1f/10l/10min | 无 | - | pending |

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
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入），由 `python3 <skill>/scripts/planctl.py render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| code-change-manifest.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2, VC-3 |
**完整示例（可直接查看、可比对）**：
```json
{
  "task": "配置解析器编辑",
  "changes": [
    {"file": "src/parser.ts", "symbol": "parseConfig", "change_type": "modify", "lines_added": 12, "lines_removed": 4}
  ],
  "vc_refs": ["VC-2", "VC-3"]
}
```
**可复用模板（占位符版，供执行期复制）**：
```json
{
  "task": "<PLACEHOLDER>",
  "changes": [
    {"file": "<PLACEHOLDER>", "symbol": "<PLACEHOLDER>", "change_type": "<PLACEHOLDER>", "lines_added": "<PLACEHOLDER>", "lines_removed": "<PLACEHOLDER>"}
  ],
  "vc_refs": ["<PLACEHOLDER>"]
}
```
填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。

## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）
> **规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
> **执行体**：Skill("research-channels")；第 0 步 `bash {{TASK_PLANNER_ROOT}}/scripts/project-inventory.sh --check`；一键四层 `bash {{TASK_PLANNER_ROOT}}/scripts/research-sweep.sh --layers local,history,corpus`（留 META 证据）
> **产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）
| 调研点 | 通道层(0索引/1声明源/2历史/3corpus) | 本地锚(path:line/corpus:/history:) | 结论 |
|---|---|---|---|
| <na+理由 或 按通道层填写> |  |  |  |
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）

## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）
> **规格**：Rule 75.3（现成方案优先）· 75.4（GitHub 优先）· 75.10（降级链）· Rule 130（调研先行与来源等价）
> **执行体**：Skill("plan-research-router")（Web/GitHub 路由）（降级链以 SOP 为准，禁双源复制）
> **轮子检查**：候选落 research[]：note 含 [wheel-check] + decision=reuse|adapt|build + source 可解析锚（F7 门校验 enforce）
> **不可用兜底**：`probe-channel.sh --channel network` 留 UNREACHABLE → 允许参考等价（内仓判例锚 / [unverified-reference] 标注），禁凭无锚记忆断言
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）
| 调研点(现成方案候选) | 外部锚(URL/库名/issue) 或 参考声明 | 决策(reuse/adapt/build) | 理由 |
|---|---|---|---|
| <na+理由 或 填写> |  |  |  |
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）
