<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-research-first-20261205

- task_id: `task-research-first-20261205`
- 时间: created_at=2026-12-05T01:18:25Z / updated_at=2026-12-05T03:49:51Z
template_type: general
template_ref: skills/task-planner/templates/json/task_plan.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-planner/scripts/check-research-footing.sh,skills/task-planner/config/gate-schedule.tsv,skills/task-planner/scripts/selftest-research-footing-130.sh,skills/task-planner/scripts/selftest-registry.tsv,skills/task-planner/references/critical-rules*.md,skills/task-planner/SKILL.md,skills/task-discipline/references/critical-rules-discipline-part10.md,skills/task-planner/templates/**,skills/plan-template-kit/**,skills/task-planner/companion/agents/plan-writer.md,skills/task-planner/scripts/scan-template-spec.sh,examples/research-first/**,plans/task-research-first-20261205/** exclude=-
> ✅ 终态 COMPLETE；可结束回合


## 🎯 用户需求原文
- **R1（目标）** 当前项目的调研强调没有被准备 尤其网络调研的重要性没有被有效利用 网络上有的没有必要重复造轮子 即便不可用 参考也可以
- **R2（目标）** 优化模板 在模板中 明确指明 该步骤使用什么规格 什么工具 来执行本部分工作 这才是关键 也就是在模板中标注需要使用的工具 规范 skill 这样只要模板被加载 就可以那么就可以在固定区块引导执行
- **R3（手段）** 裁决：F7=enforce 强档；内仓来源充分声明=decisions 理由+锚校验；所有计划模板必须含本地调研+网络调研两块且标注规格/工具/skill；plan-template-kit 生成技能同步补充要求

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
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
| B4 | 收尾回读对账 | [x] | 全量回读专档#1→最新 |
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
| R1 | 目标 | 当前项目的调研强调没有被准备 尤其网络调研的重要性没有被有效利用 网络上有的没有必要重复造轮子 即便不可用 参考也可以 | VC-1, VC-2 |  |
| R2 | 目标 | 优化模板 在模板中 明确指明 该步骤使用什么规格 什么工具 来执行本部分工作 这才是关键 也就是在模板中标注需要使用的工具 规范 skill 这样只要模板被加载 就可以那么就可以在固定区块引导执行 | VC-3, VC-4, VC-7 |  |
| R3 | 手段 | 裁决：F7=enforce 强档；内仓来源充分声明=decisions 理由+锚校验；所有计划模板必须含本地调研+网络调研两块且标注规格/工具/skill；plan-template-kit 生成技能同步补充要求 | VC-3, VC-4, VC-5, VC-6 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 门层：F4 第三出口 PASS(in-repo-sufficient) + F7 wheel-check enforce 落地并接线 gate-schedule | evidence/VC-1.out evidence/VC-2.out（selftest T1-T6 行为断言 73/73） |  |
| G2 | 规则层：Rule 130 调研先行与来源等价落地 + 索引/计数联动 + Rule 97.9 F4 出口描述更新 | evidence/VC-4.out（Rule 130 四处落地 grep 锚+kit spec_version=2） |  |
| G3 | 模板层：36 JSON + 31 MD 注入本地/网络调研两块（区块含规格/工具/skill 执行载体标注）+ kit spec_version=2 + Rule 34.2 三点登记 | evidence/VC-3.out（守卫 PASS+负例 fail=1→恢复） |  |
| G4 | kit 生成规范固化「区块须标注执行载体三要素」+ plan-writer 契约补两块必填 | evidence/VC-4.out（kit 生成规范/mapping §7.2/plan-writer 契约三锚） |  |
| G5 | 验证与交付：selftest 全绿+全量回归零新增 FAIL + 示例实物 + 部署 verify 对账 | evidence/VC-5.out evidence/VC-6.out evidence/VC-7.out（回归零新增+verify 41/0+终验组全绿） |  |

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
| Phase 6 | complete |  |  | 示例实物+部署+verify+全量回归 | 2026-12-05T01:59:22Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2 |
| R2 | VC-3, VC-4, VC-7 |
| R3 | VC-3, VC-4, VC-5, VC-6 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | F4 内仓声明 fixture → PASS(in-repo-sufficient) rc=0；同 fixture 去 decisions 声明 → FAIL F4 rc=1 | bash skills/task-planner/scripts/selftest-research-footing-130.sh（含 T-F4 正/负例断言） |  |
| VC-2 | F7：有 wheel-check 条目 PASS；工程面无 wheel-check FAIL rc=1；legacy(created_at<上线日) SKIP；网络不可用等价（本地锚+参考声明）PASS | bash skills/task-planner/scripts/selftest-research-footing-130.sh（T-F7 断言组） |  |
| VC-3 | 36 JSON + 31 MD 模板两块在位且区块含规格/工具/skill 执行载体标注，守卫零缺失（SPEC-1 用户裁决绑定） | bash skills/task-planner/scripts/scan-template-spec.sh（新增检查项 rc=0 零缺失） |  |
| VC-4 | kit spec_version=2 对账：SKILL.md 头部/principle-template-registry/lineage 头三处一致 | grep spec_version=2 三处锚 + selftest 模板守卫断言 |  |
| VC-5 | 相关 selftest 全绿 + 全量回归与动工前基线对比零新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --fresh；对比基线 FAIL 集 |  |
| VC-6 | 部署闭环：语法检查过 + install.sh + verify.sh N pass/0 fail + 部署位与源码逐位对账 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |
| VC-7 | 示例实物 examples/research-first/review.md 在位：含 C1-Cn 审查命令+至少 1 负控制+实测输出 | bash examples/research-first/review.md 中 C 命令逐条复跑 |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | F4/F7 门判定输出 | text | VC-1, VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | 调研两块模板区块 | markdown | VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · F4/F7 门判定输出
- **格式**：text
- **对应 VC**：VC-1, VC-2

**完整示例（可直接查看）**：

[research-gate] PASS F4: 内仓来源充分声明在案（Rule 130.3）→ rc=0
[research-gate] FAIL F7: 工程面计划无现成方案检索记录（wheel-check）→ rc=1

**可复用模板（占位符版）**：

[research-gate] {PASS|FAIL} {F4|F7}: {判定文案} → rc={0|1}

### 示例 OE-2 · 调研两块模板区块
- **格式**：markdown
- **对应 VC**：VC-3

**完整示例（可直接查看）**：

## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）
> **规格**：Rule 115 · Rule 112 · Rule 63
> **执行体**：Skill("research-channels")；project-inventory.sh --check；research-sweep.sh --layers local,history,corpus
> **产出落点**：findings.md + research[]

## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）
> **规格**：Rule 75.3 · 75.4 · 75.10 · Rule 130
> **执行体**：Skill("plan-research-router")（降级链以 SOP 为准）
> **轮子检查**：[wheel-check]+decision=reuse|adapt|build（F7 门校验 enforce）

**可复用模板（占位符版）**：

## {本地调研|网络调研}
> **规格**：{Rule 锚列表}
> **执行体**：{skill 名+工具命令}
> {产出落点|轮子检查|不可用兜底}：{内容}

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase Phase 1: 规则层：Rule 130 + 索引/计数 + 97.9 描述
- **Status:** complete
- **Started:** 2026-12-05T01:23:09Z
- **Executor:** main-direct
- **R 锚定**：R2（Rule 130 条款+索引/计数/97.9 联动）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [Phase 1] Rule 130 条款+索引/计数/97.9 联动（rule-reserve 查重→part05 追加→四处联动） | main-direct | critical-rules-part05.md,critical-rules.md,SKILL.md,critical-rules-discipline-part10.md | grep Rule 130 四处命中+rule-reserve landed | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

### Phase Phase 2: 门层：F4 第三出口 + F7 enforce + gate-schedule 行
- **Status:** complete
- **Started:** 2026-12-05T01:24:45Z
- **Executor:** main-direct
- **R 锚定**：R1+R3（F4 第三出口/F7 enforce/attest 接线，用户裁决档位与声明严格度）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [Phase 2] F4 第三出口+F7 enforce+gate-schedule+attest 接线（出口函数→F7 段→调度行→attest F7 段） | main-direct | check-research-footing.sh,gate-schedule.tsv,attest-plan.sh | T1-T6 行为测试+selftest 73+chokepoints 44 | 15min | 1f/80l/15min | 无 | - [parallel-group:no] | pending |

### Phase Phase 3: 模板层：36 JSON+31 MD 两块注入+kit spec_version=2+Rule 34.2 登记
- **Status:** complete
- **Started:** 2026-12-05T01:33:49Z
- **Executor:** main-direct
- **R 锚定**：R2+R3（全模板两块+三要素标注+kit spec_version=2）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [Phase 3] 模板两块批量注入+kit spec_version=2+Rule 34.2 登记（迁移脚本 dry→apply→抽检→lineage bump→registry/mapping 登记） | main-direct | templates/json/*.template.json,templates/variant/*.md,task_plan.md,plan-template-kit/** | 守卫零缺失+负例 fail=1→恢复+T10 版本对账 | 15min | 2f/100l/15min | 无 | - [parallel-group:no] | pending |

### Phase Phase 4: kit 生成规范+plan-writer 契约
- **Status:** complete
- **Started:** 
- **Executor:** main-direct
- **R 锚定**：R2（kit 生成规范+plan-writer 契约）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [Phase 4] kit 生成规范+plan-writer 契约（SKILL 生成规范段→mapping §7.2→plan-writer 契约行） | main-direct | plan-template-kit/SKILL.md,template-mapping.md,plan-writer.md | grep 三处锚命中 | 5min | 1f/30l/5min | 无 | - [parallel-group:no] | pending |

### Phase Phase 5: selftest+registry+守卫检查项
- **Status:** complete
- **Started:** 2026-12-05T01:45:41Z
- **Executor:** main-direct
- **R 锚定**：R3（selftest 73 断言+守卫负例+纪元演进）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [Phase 5] selftest+registry+守卫检查项+纪元演进（selftest 三段→registry 登记→守卫四 token→PLAN_EPOCH_MAX 130→T04 滤除演进） | main-direct | selftest-research-footing-130.sh,selftest-registry.tsv,check-template-principles.sh,plan-constants.sh,selftest-plan-tier.sh | 73/73+32/32+17/17+44/44 全绿+负例 | 15min | 2f/100l/15min | 无 | - [parallel-group:no] | pending |

### Phase Phase 6: 示例实物+部署+verify+全量回归
- **Status:** complete
- **Started:** 2026-12-05T01:59:22Z
- **Executor:** main-direct
- **R 锚定**：R1+R2+R3（示例实物+部署 verify+回归对比+收尾门链）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [Phase 6] 示例实物+部署+verify+全量回归+收尾门链（review.md C1-C13→install→verify→回归对比→内置步骤补齐→attest） | main-direct | examples/research-first/review.md,plans/task-research-first-20261205/** | C1-C13 实测+verify 41/0+FAIL 集对比零新增 | 15min | 2f/100l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | f521adfdaeac |  |  | S0 |  |
| SRC-2 | CLAUDE.md | agents | pending | aa75c12ec0d5 |  |  | S0 |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 9049b92eebef |  |  |  |  |
| SRC-13 | plans/task-research-first-20261205/findings.md | agents-path | pending | ebc7e08aef1d |  |  |  |  |
| SRC-14 | plans/task-research-first-20261205/knowledge-brief.md | agents-path | pending | fd867d3c122d |  |  |  |  |
| SRC-15 | plans/task-research-first-20261205/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-research-first-20261205/plan-state.json | agents-path | pending | d7ef8e922952 |  |  |  |  |
| SRC-17 | plans/task-research-first-20261205/task_plan.md | agents-path | pending | 0a275f0c0044 |  |  |  |  |
| SRC-18 | plans/task-research-first-20261205/verification.md | agents-path | pending | efb7bccb7992 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 67a8b6a8532c |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 76a3b663c6da |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 32fcdf3a8776 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| NA-1 | template_ref 迁移引发的扫描重跑伪候选：非本任务硬约束源 | agents | template_ref 迁移引发的扫描重跑伪候选：非本任务硬约束源 |  |  | n/a | S1-S9 | NA |
| NA-2 | 同上：run-selftests 缓存机制非本任务规范源 | agents | 同上：run-selftests 缓存机制非本任务规范源 |  |  | n/a | S1-S9 | NA |
| SPEC-1 | 所有计划模板必须包含本地调研和网络调研两块并且同步要求在模板生成技能补充要求 | plans/task-research-first-20261205/user-session-log.md:50 | grep -c "🔍 本地调研" <每个模板> >= 1 且 grep -c "🌐 网络调研" >= 1（33 JSON+31 MD 全过=0 缺失） | 50cfe5b4bc65 |  | grep -c "🔍 本地调研" <每个模板> >= 1（33 JSON+31 MD 全过） | S0,S1,S2,S3,S4,S5,S6 | PASS |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/scripts/check-research-footing.sh, skills/task-planner/config/gate-schedule.tsv, skills/task-planner/scripts/selftest-research-footing-130.sh, skills/task-planner/scripts/selftest-registry.tsv, skills/task-planner/references/critical-rules*.md, skills/task-planner/SKILL.md, skills/task-discipline/references/critical-rules-discipline-part10.md, skills/task-planner/templates/**, skills/plan-template-kit/**, skills/task-planner/companion/agents/plan-writer.md, skills/task-planner/scripts/scan-template-spec.sh, examples/research-first/**, plans/task-research-first-20261205/** |  | plan+user | 2026-12-05T01:26:03Z |

## Next Step
✅ 终态 COMPLETE；可结束回合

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
| conflict_scan | safe |
| isolation/worktree_path | /home/terry/.zcode/worktrees/2baa/task-planner-skill（ZCode 会话隔离树） |
| branch | wt/task-research-first-20261205 |
| merge_back | merged(9be2e24f) |

## Decisions Made
| Decision | Rationale |
|---|---|
| plan_tier mini→standard 覆盖 auto_tier | 任务 70+ 文件多阶段（33 JSON+31 MD 模板/门/规则/selftest/部署），standard 档匹配；用户批准计划含全模板扩域裁决 [2026-12-05]（锚 plans/task-research-first-20261205/user-session-log.md:50 裁决三选答+批准计划全文） |
| plan-mode 设计通道已激活 | [plan-mode:approved] artifact=ExitPlanMode 批准计划全文（会话记录锚：用户批准 task-research-first-20261205 六组件交付清单； plans/task-research-first-20261205/user-session-log.md:46-54 诉求锚） |
| [template-select] 选 general 基座模板理由 | auto_tier=mini 初始化后升档 standard；机制改造任务无领域变体匹配（bugfix/refactor 等均非机制条款+门+模板批量注入形态），用 general 基座+S-unit 显式登记补派发面（锚 skills/task-planner/templates/json/task_plan.template.json:1） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 门脚本 F4 判定链与迁移脚本生成中出现 5+ 次中文词插入代码区退化（罝/清理7/整数/进程/factory 等），均由语法/行为测试当轮捕获当轮修复 | 1 | 小步 Edit+每步语法/行为验证策略；修复后全部测试绿 | 长段中英混合代码生成必须拆小步+逐步编译验证，禁止一次生成 30+ 行混合块 |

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
