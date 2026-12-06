<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-solution-card-gate-20261206

- task_id: `task-solution-card-gate-20261206`
- 时间: created_at=2026-12-05T22:11:44Z / updated_at=2026-12-06T01:12:06Z
template_type: rule-clause-cascade
template_ref: skills/task-planner/templates/json/rule-clause-cascade.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐终验 A1「分析/调研/提案委派登记或N/A」；命令：在 findings 写 [analysis-delegation:PASS|N/A] <产物/理由>


## 🎯 用户需求原文
- **R1（目标）** 纠正/缺陷修复路径强制方案对比卡：≥2 候选分属不同层面+最小改动面优选+跨层歧义报用户拍板（uslog #1 逐字锚：判例 sess_94d61a7d v5 全稿回炉绕路 vs 初期物资一处修改）
- **R2（手段）** Rule 132 条款落地：part05 正文+critical-rules.md 索引行+reservation reserved→landed+SKILL.md/methodology.md 指针+AGENTS/CLAUDE 对齐注记
- **R3（手段）** check-solution-card.sh 机器门：纠正事件-卡片配对+字段校验+跨层 uslog 锚判定，接线 check-complete 主门+gate-schedule.tsv
- **R4（手段）** selftest-solution-card.sh：正负控制+判例 fixture 回放+退出码契约
- **R5（手段）** examples/solution-card/review.md 权威示例+C1-C8 审查命令表
- **R6（手段）** master 合并+部署位同步（goal 预授权护栏：备份+逐位 diff+verify 对账）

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
| R1 | 目标 | 纠正/缺陷修复路径强制方案对比卡：≥2 候选分属不同层面+最小改动面优选+跨层歧义报用户拍板（uslog #1 逐字锚：判例 sess_94d61a7d v5 全稿回炉绕路 vs 初期物资一处修改） | VC-1, VC-2, VC-3 |  |
| R2 | 手段 | Rule 132 条款落地：part05 正文+critical-rules.md 索引行+reservation reserved→landed+SKILL.md/methodology.md 指针+AGENTS/CLAUDE 对齐注记 | VC-1 |  |
| R3 | 手段 | check-solution-card.sh 机器门：纠正事件-卡片配对+字段校验+跨层 uslog 锚判定，接线 check-complete 主门+gate-schedule.tsv | VC-2 |  |
| R4 | 手段 | selftest-solution-card.sh：正负控制+判例 fixture 回放+退出码契约 | VC-3 |  |
| R5 | 手段 | examples/solution-card/review.md 权威示例+C1-C8 审查命令表 | VC-4 |  |
| R6 | 手段 | master 合并+部署位同步（goal 预授权护栏：备份+逐位 diff+verify 对账） | VC-5 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 条款+门+selftest 就位且判例回放正负控制成立（无卡禁动手修复可机械判定） |  |  |
| G2 | 索引/指针/registry/gate-schedule/示例/对齐注记同批落地，无孤锚 |  |  |
| G3 | master 合并+部署位同步+verify.sh 对账 rc=0 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 机制可用 | 条款+门+selftest 就位且判例回放正负控制成立（无卡禁动手修复可机械判定） | bash skills/task-planner/scripts/run-selftests.sh --only solution-card 全绿（FAIL=0） | S2, S3, S4 | pending |
| G2 | 对齐面完整 | 索引/指针/registry/gate-schedule/示例/对齐注记同批落地，无孤锚 | grep 三锚（part05 标题/索引行/reservation landed）+ check-spec-contract.sh rc=0 | S2, S3, S5 | pending |
| G3 | 部署生效 | master 合并+部署位同步+verify.sh 对账 rc=0 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh → summary 0 fail | S7 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 计划锁定 | 2026-12-05T22:19:47Z |  |
| P2 | complete |  |  | worktree 实施（条款+门+selftest+示例） | 2026-12-05T22:44:42Z |  |
| P3 | complete |  |  | 判例回放验证与回归 |  |  |
| P4 | complete |  |  | 合并部署对账 | 2026-12-06T00:05:31Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2, VC-3 |
| R2 | VC-1 |
| R3 | VC-2 |
| R4 | VC-3 |
| R5 | VC-4 |
| R6 | VC-5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | Rule 132 三锚在位：part05『#### Rule 132 最小改动面方案优选门』标题+critical-rules.md 索引行+reservation landed 行；SKILL.md 方法论引导与 methodology.md T2 含 Rule 132 指针；SPEC-1（AGENTS.md 对齐注记行 grep Rule 132 rc=0）与 SPEC-2（CLAUDE.md 对齐注记 grep Rule 132 rc=0）处置判据本 VC 点名兑现 | grep -nF '#### Rule 132' /mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules-part05.md && grep -nF 'Rule 132 最小改动面方案优选门' /mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md && grep -F '"rule":132' /mnt/data/dev/task-planner-skill/plans/.rule-reservations.jsonl ｜ grep -F landed && grep -nF 'Rule 132' /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md && grep -nF 'Rule 132' /mnt/data/dev/task-planner-skill/skills/task-planner/references/methodology.md |  |
| VC-2 | 门判据正确：正例 rc=0/负例 rc=1/零纠正不误伤 rc=0/findings 缺失 exit 2；gate-schedule.tsv 含 SOLUTION-CARD 行；check-complete 接线段在位 | bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-solution-card.sh && grep -c solution-card /mnt/data/dev/task-planner-skill/skills/task-planner/config/gate-schedule.tsv |  |
| VC-3 | selftest FAIL=0（含判例 sess_94d61a7d fixture 回放断言） | bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-solution-card.sh |  |
| VC-4 | examples/solution-card/review.md 在位：实物引用+8 条审查命令表+PASS 标准（C2/C8 rc=0 且 C3-C7 rc=1） | grep -c '^｜ C' /mnt/data/dev/task-planner-skill/examples/solution-card/review.md |  |
| VC-5 | master 合并+部署位同步后 verify.sh 对账：summary N pass / 0 fail | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | skills/task-planner/references/critical-rules-part05.md Rule 132 条款 | markdown 条款段（132.1-132.7 子条） | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | findings.md 方案对比卡登记形态（判例回放） | findings 条目文本（[correct:]/[solution-card:] 配对块） | VC-2, VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | check-solution-card.sh 输出 | 标准输出（PASS/FAIL 行+exit 码） | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-4 | selftest-solution-card.sh 输出 | SC-xx PASS/FAIL 逐条+Total 行 | VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-5 | examples/solution-card/review.md 审查命令表 | markdown 表（# ｜ 命令 ｜ 预期 ｜ 实测输出） | VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · skills/task-planner/references/critical-rules-part05.md Rule 132 条款
- **格式**：markdown 条款段（132.1-132.7 子条）
- **对应 VC**：VC-1

**完整示例（可直接查看）**：


132.1 **触发条件（P0）**：出现需要产出修复方案的决策点——用户纠正/缺陷报告/合理性质疑/逻辑漏洞等「存在问题」类事件登记（Rule 51.7 纠正回锚、task-discipline Rule 31 错误学习闭环、Rule 98 context-corrector 整理完成）之后、派发修复执行或改动任何产物/真源之前，必须先产出**方案对比卡**并以 findings 条目登记（`[correct:<id>]` 事件登记 + `[solution-card:<id>]` 卡片，id 对应）。无卡片禁动手修复。**生产者绑定**：Rule 51.7 纠正 R 行登记的同一轮次内必须同步登记 `[correct:<id>]`/`[solution-card:<id>]` findings 条目——纠正事件与卡片同源同批，禁只回锚 R 行不落卡（防门空转；CR R1 C-2）。
132.2 **卡片必填字段**：①≥2 个候选方案且至少分属两个不同层面（层面分类基准：约束/真源层=设定·规则·契约·配置；产物/实现层=稿件·代码·派生视图；流程/机制层=门·脚本·流程步骤；项目可按域扩展自声明，机制零内容写死）；②每候选一行 `- 候选N@<层面> | <方案> | 改动面=<度量> | 根因=<消除|压制> | 终态=<直达|偏离|持平> | 授权=<需用户|否>`，改动面必须带度量（文件数/行数/重写范围，禁「小/简单/轻微」类无度量词）；③`- verdict:` 选优裁决行——必须点名「根因=消除 × 改动面最小」的候选编号（如「选候选1」）；点名非最小候选时必须同时含用户裁决锚（uslog:#N）与可证伪理由（verdict 选优校验=机器门强制项，CR R1 C-1）。改动面度量取行内最大数字（文件/行数），跨层判定按族关键词包含匹配（层名含「约束/真源」=约束族、含「产物/实现」=产物族，不依赖精确层名字面——自声明兼容）。
132.3 **跨层歧义门**：候选跨「约束/真源层 vs 产物/实现层」且方向互斥、最优层候选涉用户裁决域（真源/设定/规范/保护区）时，必须呈报用户拍板并在 verdict 落 uslog 裁决锚（uslog:#N）后执行；用户已在原话给出方向裁决的，按裁决执行并在 verdict 标注裁决锚。禁自主选层。
132.4 **自我约束降级禁令**：目标卡「不做清单」或执行体自加的约束（如「不改 canon」「不改规范」）非用户一手裁决时，不得作为静默放弃某层面候选的理由——该层面候选仍必须入卡并标注「授权=需用户」。自我约束导致唯一候选=重写式大改动面方案而排除小改动面候选=本条违规（判例锚：sess_94d61a7d v5 全稿回炉 vs 初期物资一处修改）。
132.5 **流程机械不替代方案质量**：纠正协议机械步骤（偏差报告/版本 bump/旧产物作废头标/实测清单）照常执行，但不得视为方案对比的替代物；先走 132.1-132.4 定方案，再走流程机械。
132.6 **机器门**：`bash skills/task-planner/scripts/check-solution-card.sh <plan-dir>`——扫描 findings 中 `[correct:*]` 纠正/缺陷事件登记；存在事件时每个 id 必须有配套 `[solution-card:<id>]` 卡片：有效候选≥2（编号互异+全字段齐备）、层面≥2、改动面度量在（黑名单词子串拒绝）、verdict 行在且点名最小改动面×根因消除候选（选非最小须 uslog:#N 锚）；跨层（约束族×产物族）候选的 verdict 必须含 uslog:#N 裁决锚。违反=exit 1（FAIL）；findings 缺失=exit 2，接线按 fail-closed 处置。接线 check-complete 主门（SOLUTION-CARD）+ config/gate-schedule.tsv 声明；selftest-solution-card.sh 正负控制守护（T1-T15 含判例回放与 CR R1 全部探针负例）。
132.7 **通用性**：层面分类与改动面度量按项目自声明（数据驱动），本条不绑定任何内容域；sess_94d61a7d 判例仅作判别性验证载体（selftest fixture），禁把案例细节写进机制。

**可复用模板（占位符版）**：

task_plan

### 示例 OE-2 · findings.md 方案对比卡登记形态（判例回放）
- **格式**：findings 条目文本（[correct:]/[solution-card:] 配对块）
- **对应 VC**：VC-2, VC-3

**完整示例（可直接查看）**：

- [correct:c7] 用户纠正：口粮链合理性问题（前期无钓鱼无食物，D4 凭空压缩饼干）
- [solution-card:c7] 纠正 c7 口粮链 bug
  - 候选1@约束/真源层 | 初期物资含3天基础食物(压缩饼干),吃完不追加 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 全稿回炉+A15每日口粮链三选一闭合 | 改动面=全稿重写(1文件/316行)+新增规则 | 根因=压制 | 终态=偏离(D1-D3饿三天) | 授权=否
  - verdict: 选候选1(最小改动面x根因消除)；跨层歧义→用户裁决锚 uslog:#8(用户原话已裁决初期物资方案)

**可复用模板（占位符版）**：

findings

### 示例 OE-3 · check-solution-card.sh 输出
- **格式**：标准输出（PASS/FAIL 行+exit 码）
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

[SOLUTION-CARD] events=1 paired=1
[SOLUTION-CARD] card c7: candidates=2 layers=2 verdict=OK cross-layer uslog:#8 OK
[SOLUTION-CARD] PASS (exit 0)
--- 负例 ---
[SOLUTION-CARD] card c7: candidates=1 (<2)
[SOLUTION-CARD] FAIL: card c7 候选<2 或层面<2 或缺 verdict（exit 1）

**可复用模板（占位符版）**：

verification

### 示例 OE-4 · selftest-solution-card.sh 输出
- **格式**：SC-xx PASS/FAIL 逐条+Total 行
- **对应 VC**：VC-3

**完整示例（可直接查看）**：

SC-01 PASS 判例回放卡正例 rc=0
SC-02 PASS 有correct无卡 rc=1
SC-03 PASS 单候选 rc=1
SC-04 PASS 同层面 rc=1
SC-05 PASS 无度量改动面 rc=1
SC-06 PASS 跨层无uslog锚 rc=1
SC-07 PASS 缺verdict rc=1
SC-08 PASS 零纠正不误伤 rc=0
SC-09 PASS findings缺失 exit 2
SC-10 PASS 帮助与退出码契约
Total: 10 PASS=10 FAIL=0

**可复用模板（占位符版）**：

verification

### 示例 OE-5 · examples/solution-card/review.md 审查命令表
- **格式**：markdown 表（# | 命令 | 预期 | 实测输出）
- **对应 VC**：VC-4

**完整示例（可直接查看）**：

| # | 命令 | 预期 | 实测输出 |
|---|---|---|---|
| C1 | grep -nF '#### Rule 132' skills/task-planner/references/critical-rules-part05.md | 标题行在位 | :259 |
| C2 | bash check-solution-card.sh tmp/fixtures/positive | rc=0 | PASS |
| C3 | bash check-solution-card.sh tmp/fixtures/no-card | rc=1 | FAIL 缺卡 |
| C4 | 单候选 fixture | rc=1 | FAIL |
| C5 | 同层面 fixture | rc=1 | FAIL |
| C6 | 无度量改动面 fixture | rc=1 | FAIL |
| C7 | 跨层无 uslog 锚 | rc=1 | FAIL |
| C8 | 零纠正 fixture | rc=0 | PASS 不误伤 |

**可复用模板（占位符版）**：

task_plan

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 计划锁定
- **Status:** complete
- **Started:** 2026-12-05T22:19:47Z
- **Executor:** 主进程（白名单①：计划锁定属主进程单写面）
- **R 锚定**：uslog #1（判例 sess_94d61a7d 最优解=初期物资一处修改，技能缺方案优选机制）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 计划数据填充与 attest 锁定（输入=uslog #1+设计稿；填充 plan-state 全 section；spec-scan 处置；git-baseline snapshot；attest 锁定） | 主进程（白名单①：计划锁定属主进程单写面） |  | attest-plan.sh 锁定 rc=0 | 10min | 0f/40l/10min | 无 | - | done |

### Phase 2: worktree 实施（条款+门+selftest+示例）
- **Status:** complete
- **Started:** 2026-12-05T22:44:42Z
- **Executor:** code-assistant
- **R 锚定**：uslog #1 理解镜像④
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] Rule 132 条款面（part05+索引+reservation landed+SKILL/methodology 指针+AGENTS/CLAUDE 对齐注记）（输入=OE-1 逐字源；part05 追加条款；索引+1 行；reservation landed；SKILL.md 方法论引导+1 指针；methodology.md T2 升级为 Rule 132 指针；AGENTS.md/CLAUDE.md 对齐注记） | code-assistant | skills/task-planner/references/critical-rules-part05.md,critical-rules.md,SKILL.md,methodology.md,AGENTS.md,CLAUDE.md,plans/.rule-reservations.jsonl | VC-1 grep 三锚 rc=0 | 15min | 1f/70l/15min | 无 | - | done |
| S3 | [P2] 门面（check-solution-card.sh+gate-schedule.tsv+check-complete 接线）（输入=设计稿 §4 判据；新增门脚本（事件-卡片配对+字段校验+跨层 uslog 锚）；gate-schedule.tsv +1 行；cc-main-gates/check-complete 接线段） | code-assistant | skills/task-planner/scripts/check-solution-card.sh,config/gate-schedule.tsv,scripts/lib/cc-main-gates.sh | 门自测正负例 rc 判定正确（S4 selftest 复验） | 15min | 1f/135l/15min 例外登记:门脚本逻辑密度高>100l | 无 | - | done |
| S4 | [P2] selftest 面（selftest-solution-card.sh+registry 登记）（输入=设计稿 §5 T1-T10；新增 selftest（mktemp 沙箱 fixture 正负控制+判例回放）；selftest-registry.tsv +1 行） | code-assistant | skills/task-planner/scripts/selftest-solution-card.sh,selftest-registry.tsv | run-selftests --only solution-card FAIL=0 | 15min | 1f/170l/15min 例外登记:10组正负控制fixture>100l | 无 | - | done |

### Phase 3: 判例回放验证与回归
- **Status:** complete
- **Started:** 
- **Executor:** code-assistant、主进程（白名单①：判例回放与回归属终验执行面）
- **R 锚定**：uslog #1 理解镜像④
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] 权威示例（examples/solution-card/review.md）（输入=设计稿 §2/§3/§6；落盘 review.md（实物引用+C1-C8 审查命令表+PASS 标准）） | code-assistant | examples/solution-card/review.md | VC-4 grep C 行 >=8 | 10min | 1f/80l/10min | 无 | - | done |
| S6 | [P3] 判例回放验证+相关 selftest 回归（主进程实跑：门正负例+判例 fixture+run-selftests 相关集（solution-card/spec-baseline/gate-schedule/registry/gate-degraded）+语法检查三件套） | 主进程（白名单①：判例回放与回归属终验执行面） |  | VC-2/VC-3 实测 rc 全达预期 | 15min | 0f/0l/15min | 无 | - | done |

### Phase 4: 合并部署对账
- **Status:** complete
- **Started:** 2026-12-06T00:05:31Z
- **Executor:** 主进程（白名单①：合并部署对账属主进程单写面）
- **R 锚定**：uslog #1 理解镜像④
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P4] 合并 master+部署位同步+verify 对账（worktree 合并合约五条+install.sh 部署（备份+逐位 diff）+TASK_PLANNER_ROOT verify.sh rc=0） | 主进程（白名单①：合并部署对账属主进程单写面） |  | VC-5 verify.sh summary 0 fail | 15min | 0f/0l/15min | 无 | - | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | ae90f8878106 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 652e6560de08 |  |  |  |  |
| SRC-13 | plans/task-solution-card-gate-20261206/findings.md | agents-path | pending | b729bb28ec74 |  |  |  |  |
| SRC-14 | plans/task-solution-card-gate-20261206/knowledge-brief.md | agents-path | pending | 96bde608ba0f |  |  |  |  |
| SRC-15 | plans/task-solution-card-gate-20261206/notepad-learnings.md | agents-path | pending | b6a6777b36df |  |  |  |  |
| SRC-16 | plans/task-solution-card-gate-20261206/plan-state.json | agents-path | pending | 62db2a445af9 |  |  |  |  |
| SRC-17 | plans/task-solution-card-gate-20261206/task_plan.md | agents-path | pending | b1537a93ca93 |  |  |  |  |
| SRC-18 | plans/task-solution-card-gate-20261206/verification.md | agents-path | pending | afa041525408 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 67a8b6a8532c |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 2beb8b5e79e1 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 4ad4ff2ff086 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:1 | 已兑现：grep -nF 'Rule 132' skills/task-planner/references/critical-rules-part05.md rc=0 且 AGENTS.md 对齐注记已更新（grep -nF 'task-solution-card-gate-20261206 对齐实态' AGENTS.md rc=0） | ae90f8878106 |  | grep -nF 'task-solution-card-gate-20261206 对齐实态' AGENTS.md → AGENTS.md:75 命中（对齐注记在位） | S0,S2,S3,S4,S5,S6,S7 | PASS |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | 已兑现：grep -nF 'Rule 132' CLAUDE.md rc=0（对齐注记）；bash -n 门脚本 rc=0 | 97c282c9cf4b |  | grep -nF 'Rule 132' CLAUDE.md → CLAUDE.md:36 命中（对齐注记在位） | S0,S2,S3,S4,S6 | PASS |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 范围边界 | skills/task-planner/**（references/scripts/config/SKILL.md）, examples/solution-card/**, plans/task-solution-card-gate-20261206/**, plans/.rule-reservations.jsonl, AGENTS.md/CLAUDE.md 对齐注记行, tmp/（填数脚本等会话产物） | 其他卫星 skills/ 实体改动（指针登记除外）, 部署位 ~/.zcode 等直改（只经 install.sh 通道）, ~/.zcode/AGENTS.md 用户级宪法改动, 内容域案例细节写死机制（§2.6 禁单一域特化）, 新增 config.json 键 |

## 🔍 证据面清单
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚 | 状态 |
|---|---|---|---|---|
| availability | authority-dir | ls /mnt/data/dev/task-planner-skill/authority/*.jsonl 2>/dev/null ｜ wc -l | rc=0;ts=2026-12-06T00:16:56Z;scope=global;out_sha=f0b5c2c2211c8d67;out_lines=1;hash_algo=sha256;note=F-3 权威检索断言探测(Rule 97.8) | REACHABLE |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐终验 A1「分析/调研/提案委派登记或N/A」；命令：在 findings 写 [analysis-delegation:PASS|N/A] <产物/理由>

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
| conflict_scan | none |
| isolation/worktree_path | tmp/worktrees/task-solution-card-gate-20261206（已合并清理） |
| branch | wt/task-solution-card-gate-20261206（已删除） |
| merge_back | merged(f2536c30); epoch 对账 133(23:plan-constants); SKILL 字面 1-133(08dea857); probes+reservation 簿记 chore; 冲突并集解 part05/索引/gate-schedule/registry/reservations |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P3 | 门误伤（正当 findings 提及纠正关键词但无 [correct:] 登记） | 3 | 2 | 2 | 12 | 门只认显式 [correct:] 登记；改动面黑名单仅 小/简单/轻微 三词；判例 fixture 校准；误伤回放进 selftest |
| P3 | 执行体绕过登记直接改（不登 [correct:] 直接修复） | 4 | 2 | 2 | 16 | 132.1 无卡片禁动手修复条款+Rule 51.7 纠正必登记 R 行兜底+终验 findings 抽查 |
| P4 | 条款被后续任务篡改/弱化 | 4 | 1 | 3 | 12 | 132.6 机器门 selftest 负例守护+reservation landed 对账+Rule 122 既定项不可篡改链 |

## Decisions Made
| Decision | Rationale |
|---|---|
| [sp-activate:brainstorming] artifact=plans/task-solution-card-gate-20261206/design-solution-card.md 设计通道激活：方案对比（A/B/C 三案+权衡+推荐+反例）与判例定性见设计稿 §1/§0；artifact 非空 | Rule 126.3 headless 契约：设计类任务先出设计稿再锁定；审批上移父进程（goal 模式自主推进） 锚=plans/task-solution-card-gate-20261206/design-solution-card.md:25 |
| 机制落核心域（task-planner Rule 132+机器门）而非新卫星 skill——方案 A vs C 选 A | 设计稿 §1 方案对比裁决：A 根因命中最高×充分最小改动面；C 卫星化触发点远离纠正路径且违反禁为派而派；判例跨层歧义已由用户在判例会话 #8 亲自裁决（uslog #1 内嵌） 锚=plans/task-solution-card-gate-20261206/design-solution-card.md:25 |
| init 档位=standard+rule-clause-cascade（重开本会话误初始化的 mini 脚手架）；planctl 用仓内 canonical 脚本而非部署位脚本 | P0 规则落地先例（authority-inversion-gate）同款档位；部署位滞后 54+ 提交，仓内脚本保证 schema 一致 锚=plans/archive/task-authority-inversion-gate-20261206/plan-state.json:1 |
| 产出示例实物先行（AGENTS.md §2.5）：design-solution-card.md §2 Rule 132 条款全文+§3 判例回放卡样例已落盘并随计划呈示 | §2.5 项目级强制：计划创建第一动作=展示可审查产出示例实物；OE-1/OE-2 以设计稿为逐字源 锚=plans/task-solution-card-gate-20261206/design-solution-card.md:35 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| progress 回填延迟：P2 执行期连续 2 次 plan-compass 提醒未及时回填（Rule 19.7/26.3） | 1 | 补 E1 登记+S6 纠错批 actions 留痕；后续每完成一个 S-unit 即回填 | S-unit 状态翻转与 findings/actions 留痕合并为同一命令批 |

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
