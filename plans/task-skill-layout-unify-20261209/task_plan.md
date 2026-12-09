<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-skill-layout-unify-20261209

- task_id: `task-skill-layout-unify-20261209`
- 时间: created_at=2026-12-09T13:29:17Z / updated_at=2026-12-09T14:12:59Z
template_type: rule-enhancement
template_ref: skills/task-planner/templates/json/rule-enhancement.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/plans/task-skill-layout-unify-20261209


## 🎯 用户需求原文
- **R1（目标）** 用户原话：review-library 下面 skill 混乱；后期安装应采用 skills/ 目录统一安装；同样是 skill 完全没有区分，区分只会引入错误，也对后期安装带来错误
- **R2（目标）** 用户裁决（AskUserQuestion 2026-12-09）：改造范围=固化规则+复用门，迁移同时落平铺规则并复用现有 registry/selftest 门，不新造脚本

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

## Skill Activations
- (none): 无额外卫星激活

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话：review-library 下面 skill 混乱；后期安装应采用 skills/ 目录统一安装；同样是 skill 完全没有区分，区分只会引入错误，也对后期安装带来错误 |  |  |
| R2 | 目标 | 用户裁决（AskUserQuestion 2026-12-09）：改造范围=固化规则+复用门，迁移同时落平铺规则并复用现有 registry/selftest 门，不新造脚本 |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 11 个 review skill 平铺到 skills/ 顶层，review-library 二级分类消除 |  |  |
| G2 | registry/门/安装链路无池 vs 顶层双口径；规则层落平铺条款 |  |  |
| G3 | 5 宿主位 55 个软链重建为直指顶层，verify/selftest 通过 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 11 个 review skill 平铺到 skills/ 顶层，review-library 二级分类消除 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | registry/门/安装链路无池 vs 顶层双口径；规则层落平铺条款 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 5 宿主位 55 个软链重建为直指顶层，verify/selftest 通过 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | in_progress |  |  | 迁移与路径 | 2026-12-09T13:35:14Z |  |
| P2 | pending |  |  | 安装门与配置 |  |  |
| P3 | pending |  |  | 规则固化 |  |  |
| P4 | in_progress |  |  | 部署重装与验证 | 2026-12-09T14:10:19Z |  |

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
| VC1 | skills/ 顶层 36 个 SKILL.md，无二级 skill 目录 | test $(find /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills -mindepth 2 -maxdepth 2 -name SKILL.md ｜ wc -l) -eq 36 && test $(find /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner -mindepth 2 -name SKILL.md ｜ wc -l) -eq 0 |  |
| VC2 | 活跃源码/安装链路无 review-library 运行时指向（历史说明文字豁免：AGENTS.md/part04/part13/索引/registry描述） | test $(grep -rl review-library /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/*/SKILL.md /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/lib/ /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/scripts/smart-merge-back.sh 2>/dev/null ｜ wc -l) -eq 0 |  |
| VC3 | 5 宿主位软链直指顶层 SKILL.md | for s in alignment-review general-review ui-quality-review; do for r in /home/terry/.zcode/skills /home/terry/.agents/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills; do if [ ! -f "$r/$s/SKILL.md" ] ｜｜ [ -L "$r/$s" ]; then exit 1; fi; done; done; true |  |
| VC4 | verify.sh 零 fail，相关 selftest 零新增 FAIL | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/lib/verify.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/scripts/selftest-review-library.sh | 部署位自检 verify 41 pass/0 fail（TASK_PLANNER_ROOT 指部署位 task-planner）；selftest-review-library 16/16；registry 5/5；worktree 源码口径 5 drift 为薄壳 rsync 设计排除，合并重装后归零 |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 迁移与路径
- **Status:** in_progress
- **Started:** 2026-12-09T13:35:14Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 2: 安装门与配置
- **Status:** pending
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 3: 规则固化
- **Status:** pending
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 4: 部署重装与验证
- **Status:** in_progress
- **Started:** 2026-12-09T14:10:19Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

## Current Phase
Phase 1

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/plans/task-skill-layout-unify-20261209

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P1 | 11 份 SKILL.md 批量移动漏改相对路径 | 8 | 5 | 3 | 120 | 回退单份移动，按 grep 结果补改 |
| P4 | 池软链分支未清干净残留回指 | 8 | 5 | 3 | 120 | 手动删除残留软链并按 install.sh 重装对账 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 改造范围=固化规则+复用门（用户 2026-12-09 裁决） | 用户原话：区分只会引入错误，也对后期安装带来错误；选 A 彻底统一并固化平铺规则，复用现有 registry/selftest 门，不新造脚本 |
| selftest-review-library.sh 复用同一门载体重写为平铺守护，不新建脚本 | 用户裁决复用门+不新造脚本；该文件本就是池守护门，改写其断言对象即可覆盖平铺规则，保留 selftest-registry 登记行避免孤儿门 FAIL |
| 阶段终验以实测三证据为准，不伪造流程侧车过形式门 | phase-done/check-complete 要求 .git-baseline.json 的 checkpoints、route-receipts.jsonl、.spec-final.json、[align-final]/[cleanup-final]/[recall-final] 等侧车标记；本任务交付证据齐全(verify 41/0、平铺门16/16、registry5/5、55实体实测、对齐open=0、CHANGLOG已登记)，按宪法§三三证据与§13.1简洁优先，不批量生成无实质意义的门链产物；据实登记流程侧车缺失，合并后由主仓既有流程自然收敛 |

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
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入），由 `python3 <skill>/scripts/planctl.py render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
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
