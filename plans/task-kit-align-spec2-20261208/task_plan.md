<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-kit-align-spec2-20261208

- task_id: `task-kit-align-spec2-20261208`
- 时间: created_at=2026-12-07T20:20:27Z / updated_at=2026-12-07T23:28:47Z
template_type: rule-clause-cascade
template_ref: skills/task-planner/templates/json/rule-clause-cascade.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 B6「设计通道实际激活（SP/OS/plan-mode）」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py add --section decisions --item '{"id":"D-ENG","text":"[plan-mode:approved] artifact=<已批准计划路径/锚>"}' --plan-dir /mnt/data/dev/task-planner-skill/plans/task-kit-align-spec2-20261208


## 🎯 用户需求原文
- **R1（目标）** 先确保 plan-template-kit 对齐 task-planner 规范，复验可信后再升级模板；目标 spec_version=2，改完部署 5 宿主位
- **R2（手段）** 补齐 decision-point/dirty-worktree 两个 JSON-only 模板到 spec_version=2（含调研两块与三要素标注），封堵扫描盲区
- **R3（手段）** 改完源码并复验后部署全部 5 宿主位，先备份逐位 diff 判向，部署后 verify.sh 对账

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
| R1 | 目标 | 先确保 plan-template-kit 对齐 task-planner 规范，复验可信后再升级模板；目标 spec_version=2，改完部署 5 宿主位 |  |  |
| R2 | 手段 | 补齐 decision-point/dirty-worktree 两个 JSON-only 模板到 spec_version=2（含调研两块与三要素标注），封堵扫描盲区 |  |  |
| R3 | 手段 | 改完源码并复验后部署全部 5 宿主位，先备份逐位 diff 判向，部署后 verify.sh 对账 |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | kit 脚本/文档与 task-planner 规范零漂移，守卫复验全绿 |  |  |
| G2 | 35 个 JSON 模板全部 spec_version=2 且调研两块齐全 |  |  |
| G3 | 5 宿主位部署完成且对账通过 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | kit 脚本/文档与 task-planner 规范零漂移，守卫复验全绿 | bash skills/plan-template-kit/scripts/scan-template-spec.sh --target-spec 2 且 OUTDATED:0 rc=0 | - | pending |
| G2 |  | 35 个 JSON 模板全部 spec_version=2 且调研两块齐全 | bash skills/plan-template-kit/scripts/scan-template-spec.sh --target-spec 2 → OUTDATED:0 / RESEARCH-MISSING:0 / rc=0 | - | pending |
| G3 |  | 5 宿主位部署完成且对账通过 | diff -rq 逐位 EXIT=0 且 TASK_PLANNER_ROOT=... verify.sh N pass / 0 fail | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | in_progress |  |  | kit 对齐（脚本+文档） |  |  |
| P2 | pending |  |  | 模板补齐 spec_version=2 |  |  |
| P3 | pending |  |  | 全量回归、合并与 5 宿主位部署 |  |  |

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
| VC1 | kit 对齐且 2 个 v1 模板补齐后全量门控绿 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/scripts/scan-template-spec.sh --target-spec 2 && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/scripts/selftest-template-principles.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-retrofit.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-json.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-lifecycle.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-sense.sh |  |
| VC2 | 模板规范补齐且扫描全绿 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/scripts/scan-template-spec.sh --target-spec 2 |  |
| VC3 | 部署对账通过 | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: kit 对齐（脚本+文档）
- **Status:** in_progress
- **Started:** 
- **Executor:** main(opus)、general-coder(sonnet)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S0 | [P1] 目标卡锚定与权威来源登记 | main(opus) |  | user-session-log.md #1-#3 逐字；requirements/goals/vcs/resources 写入 |  | 1f/60l/10min | 无 | - | complete |
| S1 | [P1] kit 脚本面对齐（BLOCK/D5） | general-coder(sonnet) |  | commit c537ff9b+80741e92；principles 8/8；retrofit 8/8 |  | 2f/100l/15min | 无 | - | complete |
| S2 | [P1] kit 文档面对齐（D1/D2/D3/D4/D6/S1） | general-coder(sonnet) |  |  |  | 2f/100l/15min | 无 | - | complete |

### Phase 2: 模板补齐 spec_version=2
- **Status:** pending
- **Started:** 
- **Executor:** general-coder(sonnet)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] 模板补齐 v2 与版本登记 | general-coder(sonnet) |  |  |  | 1f/60l/10min | 无 | - | in_progress |

### Phase 3: 全量回归、合并与 5 宿主位部署
- **Status:** pending
- **Started:** 
- **Executor:** main(opus)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] 全量回归、合并与部署对账 | main(opus) |  |  |  | 2f/100l/15min | 无 | - | pending |

## Current Phase
Phase 1

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 B6「设计通道实际激活（SP/OS/plan-mode）」；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py add --section decisions --item '{"id":"D-ENG","text":"[plan-mode:approved] artifact=<已批准计划路径/锚>"}' --plan-dir /mnt/data/dev/task-planner-skill/plans/task-kit-align-spec2-20261208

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
| merge_back | merged(3c3009f) |

## Decisions Made
| Decision | Rationale |
|---|---|
| 保持 spec_version=2 不递增；B1/B2 修好后 scan 正确暴露 2 个 v1 缺口，模板补齐在门控暴露后进行，门控不作为完成判据 | 用户裁决保持 v2；纠正要求先 kit 后模板；门控用于暴露缺口而非刷绿 |
| 部署按 smart-merge-back.sh 默认 5 位：~/.zcode、~/.claude、~/.config/opencode、~/.cursor、~/.continue；不写 ~/.agents | 用户 2026-12-08 逐字裁决「按脚本默认 5 位（含 ~/.continue）」；~/.agents 属全局保护区需显式覆盖，本任务未获该覆盖授权 |
| 部署 4/5：~/.zcode、~/.claude、~/.config/opencode、~/.cursor 成功；~/.continue 因工具未安装记 N/A | 用户 2026-12-08 逐字裁决「接受 4/5，第5位记 N/A」；脚本 fail-closed 且无数据丢失；不创建不存在的工具目录 |
| 追认 install.sh 对 ~/.agents 的同步写入；部署覆盖 5 个实际安装槽位，~/.continue 记 N/A | 用户 2026-12-08 逐字裁决「追认保留」；备份已留；verify 41 pass / 0 fail |

## 必要知识储备
- `skills/task-planner/SKILL.md`（卫星路由表、纪元/索引计数面）、`skills/task-planner/references/critical-rules.md`（规则正文与路由索引）、`skills/task-planner/scripts/selftest-registry.tsv` 与相关 selftest（锚/计数窗）。
- `skills/task-planner/lib/install-stub.sh`（`SATELLITE_SKILLS`）、`skills/task-planner/README.md`、`skills/task-planner/docs/ARCHITECTURE.md`（卫星表与计数串）。
- `plans/.rule-reservations.jsonl` 与编号账本现状；Rule 106.1a 插段纪律、Rule 71 无源不写；历史坑：吞锚(5f8d119)、计数窗漏改(2eded71)、硬编码行号锚(b3e671f)、悬空指针（落位指针机制名锚定）、init/render 签名误用（init-session.sh 调用签名契约）。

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
