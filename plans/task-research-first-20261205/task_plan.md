<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-research-first-20261205

- task_id: `task-research-first-20261205`
- 时间: created_at=2026-12-05T01:18:25Z / updated_at=2026-12-05T02:17:24Z
template_type: mini-lite
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-planner/scripts/check-research-footing.sh,skills/task-planner/config/gate-schedule.tsv,skills/task-planner/scripts/selftest-research-footing-130.sh,skills/task-planner/scripts/selftest-registry.tsv,skills/task-planner/references/critical-rules*.md,skills/task-planner/SKILL.md,skills/task-discipline/references/critical-rules-discipline-part10.md,skills/task-planner/templates/**,skills/plan-template-kit/**,skills/task-planner/companion/agents/plan-writer.md,skills/task-planner/scripts/scan-template-spec.sh,examples/research-first/**,plans/task-research-first-20261205/** exclude=-
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /home/terry/.zcode/worktrees/2baa/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /home/terry/.zcode/worktrees/2baa/task-planner-skill/plans/task-research-first-20261205


## 🎯 用户需求原文
- **R1（目标）** 当前项目的调研强调没有被准备 尤其网络调研的重要性没有被有效利用 网络上有的没有必要重复造轮子 即便不可用 参考也可以
- **R2（目标）** 优化模板 在模板中 明确指明 该步骤使用什么规格 什么工具 来执行本部分工作 这才是关键 也就是在模板中标注需要使用的工具 规范 skill 这样只要模板被加载 就可以那么就可以在固定区块引导执行
- **R3（手段）** 裁决：F7=enforce 强档；内仓来源充分声明=decisions 理由+锚校验；所有计划模板必须含本地调研+网络调研两块且标注规格/工具/skill；plan-template-kit 生成技能同步补充要求

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [ ] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | 设计通道实际激活（SP/OS/plan-mode） | [ ] | 必须实际走任一已登记设计通道并记录激活标记 + 非空 artifact：[sp-activate:<brainstorming｜writing-plans>] / [os-activate:<openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] / [plan-mode] 或 [plan-mode:<步骤>]（含 approved/ExitPlanMode）/ [plan-activate:plan-mode]；唯一事实源=scripts/lib/design_channels.py；仅探测/N/A 不通过 |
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
| R1 | 目标 | 当前项目的调研强调没有被准备 尤其网络调研的重要性没有被有效利用 网络上有的没有必要重复造轮子 即便不可用 参考也可以 |  |  |
| R2 | 目标 | 优化模板 在模板中 明确指明 该步骤使用什么规格 什么工具 来执行本部分工作 这才是关键 也就是在模板中标注需要使用的工具 规范 skill 这样只要模板被加载 就可以那么就可以在固定区块引导执行 |  |  |
| R3 | 手段 | 裁决：F7=enforce 强档；内仓来源充分声明=decisions 理由+锚校验；所有计划模板必须含本地调研+网络调研两块且标注规格/工具/skill；plan-template-kit 生成技能同步补充要求 |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 门层：F4 第三出口 PASS(in-repo-sufficient) + F7 wheel-check enforce 落地并接线 gate-schedule | T1-T6 门行为测试全过+gate-schedule 30/30+整门回归 enforce 实证 |  |
| G2 | 规则层：Rule 130 调研先行与来源等价落地 + 索引/计数联动 + Rule 97.9 F4 出口描述更新 | Rule 130 part05/索引卷/SKILL.md 计数/97.9 描述四处落地+rule-reserve landed |  |
| G3 | 模板层：36 JSON + 31 MD 注入本地/网络调研两块（区块含规格/工具/skill 执行载体标注）+ kit spec_version=2 + Rule 34.2 三点登记 | 33 JSON+31 MD 注入+守卫负例 fail=1→恢复 PASS+kit spec_version=2 三处对账+registry/mapping/plan-writer 登记 |  |
| G4 | kit 生成规范固化「区块须标注执行载体三要素」+ plan-writer 契约补两块必填 | kit SKILL.md 生成规范+mapping §7.2+plan-writer 调研两块契约行（修复过一次误插） |  |
| G5 | 验证与交付：selftest 全绿+全量回归零新增 FAIL + 示例实物 + 部署 verify 对账 | verify 41/0+示例 C1-C13 实测+73 断言 selftest+VC-1..4/6/7 pass（VC-5 待全量回归） |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 门层：F4 第三出口 PASS(in-repo-sufficient) + F7 wheel-check enforce 落地并接线 gate-schedule | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 规则层：Rule 130 调研先行与来源等价落地 + 索引/计数联动 + Rule 97.9 F4 出口描述更新 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 模板层：36 JSON + 31 MD 注入本地/网络调研两块（区块含规格/工具/skill 执行载体标注）+ kit spec_version=2 + Rule 34.2 三点登记 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | kit 生成规范固化「区块须标注执行载体三要素」+ plan-writer 契约补两块必填 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G5 |  | 验证与交付：selftest 全绿+全量回归零新增 FAIL + 示例实物 + 部署 verify 对账 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| Phase 1 | complete |  |  | 规则层：Rule 130 + 索引/计数 + 97.9 描述 | 2026-12-05T01:23:09Z |  |
| Phase 2 | complete |  |  | 门层：F4 第三出口 + F7 enforce + gate-schedule 行 | 2026-12-05T01:24:45Z |  |
| Phase 3 | complete |  |  | 模板层：36 JSON+31 MD 两块注入+kit spec_version=2+Rule 34.2 登记 | 2026-12-05T01:33:49Z |  |
| Phase 4 | complete |  |  | kit 生成规范+plan-writer 契约 |  |  |
| Phase 5 | complete |  |  | selftest+registry+守卫检查项 | 2026-12-05T01:45:41Z |  |
| Phase 6 | in_progress |  |  | 示例实物+部署+verify+全量回归 | 2026-12-05T01:59:22Z |  |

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
| VC-1 | F4 内仓声明 fixture → PASS(in-repo-sufficient) rc=0；同 fixture 去 decisions 声明 → FAIL F4 rc=1 | bash skills/task-planner/scripts/selftest-research-footing-130.sh（含 T-F4 正/负例断言） |  |
| VC-2 | F7：有 wheel-check 条目 PASS；工程面无 wheel-check FAIL rc=1；legacy(created_at<上线日) SKIP；网络不可用等价（本地锚+参考声明）PASS | bash skills/task-planner/scripts/selftest-research-footing-130.sh（T-F7 断言组） |  |
| VC-3 | 36 JSON + 31 MD 模板两块在位且区块含规格/工具/skill 执行载体标注，守卫零缺失 | bash skills/task-planner/scripts/scan-template-spec.sh（新增检查项 rc=0 零缺失） |  |
| VC-4 | kit spec_version=2 对账：SKILL.md 头部/principle-template-registry/lineage 头三处一致 | grep spec_version=2 三处锚 + selftest 模板守卫断言 |  |
| VC-5 | 相关 selftest 全绿 + 全量回归与动工前基线对比零新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --fresh；对比基线 FAIL 集 |  |
| VC-6 | 部署闭环：语法检查过 + install.sh + verify.sh N pass/0 fail + 部署位与源码逐位对账 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |
| VC-7 | 示例实物 examples/research-first/review.md 在位：含 C1-Cn 审查命令+至少 1 负控制+实测输出 | bash examples/research-first/review.md 中 C 命令逐条复跑 |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase Phase 1: 规则层：Rule 130 + 索引/计数 + 97.9 描述
- **Status:** complete
- **Started:** 2026-12-05T01:23:09Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase Phase 2: 门层：F4 第三出口 + F7 enforce + gate-schedule 行
- **Status:** complete
- **Started:** 2026-12-05T01:24:45Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase Phase 3: 模板层：36 JSON+31 MD 两块注入+kit spec_version=2+Rule 34.2 登记
- **Status:** complete
- **Started:** 2026-12-05T01:33:49Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase Phase 4: kit 生成规范+plan-writer 契约
- **Status:** complete
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase Phase 5: selftest+registry+守卫检查项
- **Status:** complete
- **Started:** 2026-12-05T01:45:41Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase Phase 6: 示例实物+部署+verify+全量回归
- **Status:** in_progress
- **Started:** 2026-12-05T01:59:22Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/scripts/check-research-footing.sh, skills/task-planner/config/gate-schedule.tsv, skills/task-planner/scripts/selftest-research-footing-130.sh, skills/task-planner/scripts/selftest-registry.tsv, skills/task-planner/references/critical-rules*.md, skills/task-planner/SKILL.md, skills/task-discipline/references/critical-rules-discipline-part10.md, skills/task-planner/templates/**, skills/plan-template-kit/**, skills/task-planner/companion/agents/plan-writer.md, skills/task-planner/scripts/scan-template-spec.sh, examples/research-first/**, plans/task-research-first-20261205/** |  | plan+user | 2026-12-05T01:26:03Z |

## Current Phase
Phase Phase 6

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /home/terry/.zcode/worktrees/2baa/task-planner-skill/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /home/terry/.zcode/worktrees/2baa/task-planner-skill/plans/task-research-first-20261205

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| plan_tier mini→standard 覆盖 auto_tier | 任务 70+ 文件多阶段（36 JSON+31 MD 模板/门/规则/selftest/部署），standard 档匹配；用户批准计划含全模板扩域裁决 [2026-12-05] |

## 🔒 规范基线（Rule 51.15 — 全档位必填）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <SPEC-ID> | <约束原文> | <来源锚 path:line> | <上下界齐全的判定式，如 4s≤单镜≤12s> | <sha256 或 n/a(文本片段)> |
填写规则（全档位必填）：无候选写 `none-justified（理由）`，禁留空；区间型硬约束的双向判定式必须同时写上下界（如 `4s≤单镜≤12s`），禁单边；登记后任何放宽/删除须按 Rule 51.15 STOP→用户授权→Decisions Made 登记→重锁 attest。

## 🔗 Subagent Handoff 登记表（Rule 22.5）
| # | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要 | checkpoint 路径 |
|---|---|---|---|---|---|
| 1 | （派发时填写；全程主进程填「无」） |  | pending |  |  |

## 🧩 输出示例与格式契约（Rule 113 · 极简档）
> 本档至少 1 条：完整示例 + 同结构模板（字段可最小化，但结构必须真实可模仿）。
- 交付物 / 格式：article.json / JSON
- 完整示例：`{"title":"示例标题","count":3}`
- 可复用模板：`{"title":"<TITLE>","count":<INT>}`
- 对应 VC：VC-1
