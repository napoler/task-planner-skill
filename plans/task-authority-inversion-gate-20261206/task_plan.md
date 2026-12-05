<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-authority-inversion-gate-20261206

- task_id: `task-authority-inversion-gate-20261206`
- 时间: created_at=2026-12-05T17:46:04Z / updated_at=2026-12-05T19:37:09Z
template_type: rule-clause-cascade
template_ref: skills/task-planner/templates/json/rule-clause-cascade.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐终验 B7「对齐核查」；命令：bash /home/terry/.zcode/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-authority-inversion-gate-20261206


## 🎯 用户需求原文
- **R1（目标）** 用户铆钉指令必须被机械保护：禁止执行体以派生载体「真源声明」取代用户显式铆钉要求；静默取代=投毒级倒退必须围堵（uslog #1 逐字锚）
- **R2（手段）** 新增 Rule 80.14 权威倒置封堵条款（critical-rules-part03.md Rule 80 块内紧随 80.13，含意图转译不豁免面）
- **R3（手段）** 机器门 check-authority-inversion.sh：扫描交付面取代宣告+对账 .authority-log.jsonl supersede/revoke 审计+三档位 env-only（零新 config 键）
- **R4（手段）** check-complete 链 [AUTHORITY-INVERSION GATE] 接线于 cc-main-gates.sh，默认 warn，enforce/off 可切，对齐 SESSION-LOG GATE 范式
- **R5（手段）** selftest-authority-inversion.sh：静态锚加判例回放正负控制，无审计拒锁，补审计放行
- **R6（手段）** 用户裁决登记 authority auth-forbidden 分片，authorityctl fail-closed 通道，引文取 uslog 第 1 条逐字
- **R7（手段）** C1-C8 审查实测留痕于 examples/authority-inversion-gate/review.md，加部署位形态实测
- **R8（手段）** 通用性约束手段级：机制零业务域写死，与既有 authority 链互认不开第二套口径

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
| R1 | 开工前回顾本Phase服务哪条原话 | [x] | 重读user-session-log最新条目；偏离先纠正再开工 |
| B1 | 修改后验证留痕 | [x] | 无改动写[recheck:N/A] |
| B10 | Git修改后备份（S-unit/Phase） | [x] | 侧车有checkpoint |
| B11 | Git差异分析与处置（unresolved=0） | [x] | last_diff.unresolved=0 |

### 收尾期（outcome 前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| B3 | 终验VC全部通过 | [x] | 全部VC pass |
| B4 | 收尾回读对账 | [x] | 全量回读专档#1→最新 |
| B7 | 对齐核查 | [x] | 复用ALIGN-ANCHOR门 |
| B17 | 口径对齐 | [x] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [x] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [x] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [x] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [x] | .spec-final.json PASS |
| A1 | 分析/调研/提案委派登记或N/A | [x] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户铆钉指令必须被机械保护：禁止执行体以派生载体「真源声明」取代用户显式铆钉要求；静默取代=投毒级倒退必须围堵（uslog #1 逐字锚） | VC-1, VC-2, VC-3 |  |
| R2 | 手段 | 新增 Rule 80.14 权威倒置封堵条款（critical-rules-part03.md Rule 80 块内紧随 80.13，含意图转译不豁免面） | VC-1 |  |
| R3 | 手段 | 机器门 check-authority-inversion.sh：扫描交付面取代宣告+对账 .authority-log.jsonl supersede/revoke 审计+三档位 env-only（零新 config 键） | VC-2, VC-3 |  |
| R4 | 手段 | check-complete 链 [AUTHORITY-INVERSION GATE] 接线于 cc-main-gates.sh，默认 warn，enforce/off 可切，对齐 SESSION-LOG GATE 范式 | VC-4 |  |
| R5 | 手段 | selftest-authority-inversion.sh：静态锚加判例回放正负控制，无审计拒锁，补审计放行 | VC-2, VC-3 |  |
| R6 | 手段 | 用户裁决登记 authority auth-forbidden 分片，authorityctl fail-closed 通道，引文取 uslog 第 1 条逐字 | VC-5 |  |
| R7 | 手段 | C1-C8 审查实测留痕于 examples/authority-inversion-gate/review.md，加部署位形态实测 | VC-6, VC-7, VC-8 |  |
| R8 | 手段 | 通用性约束手段级：机制零业务域写死，与既有 authority 链互认不开第二套口径 | VC-2 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 条款+门+selftest 就位且判例回放正负控制成立（无审计取代宣告被拒锁） |  |  |
| G2 | 用户裁决入 auth-forbidden 且账本自洽 |  |  |
| G3 | 既有 selftest 无回归+部署位形态实测通过 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 围堵机制落地可用 | 条款+门+selftest 就位且判例回放正负控制成立（无审计取代宣告被拒锁） | bash skills/task-planner/scripts/selftest-authority-inversion.sh 全 PASS（含 fixture 负控制断言） | S2, S3, S4, S5 | pending |
| G2 | 权威登记与对账闭环 | 用户裁决入 auth-forbidden 且账本自洽 | python3 skills/authority-ledger/scripts/authorityctl.py check rc=0 且 auth-forbidden 命中新条目 | S6 | pending |
| G3 | 回归与部署面收口 | 既有 selftest 无回归+部署位形态实测通过 | run-selftests 相关子集 0 fail + verify.sh 0 fail + C1-C8 留痕 | S7, S8, S9, S10 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 计划锁定 |  |  |
| P2 | complete |  |  | 机制实现（条款/门/selftest/接线） |  |  |
| P3 | complete |  |  | 验证与判例回放 |  |  |
| P4 | complete |  |  | 登记与部署实测 |  |  |
| P5 | complete |  |  | 合并收尾 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2, VC-3 |
| R2 | VC-1 |
| R3 | VC-2, VC-3 |
| R4 | VC-4 |
| R5 | VC-2, VC-3 |
| R6 | VC-5 |
| R7 | VC-6, VC-7, VC-8 |
| R8 | VC-2 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 条款 80.14 在位且含意图转译不豁免锚（SPEC-1 判定式） | grep -nF "80.14 **权威倒置封堵" skills/task-planner/references/critical-rules-part03.md && grep -c "意图转译不豁免" skills/task-planner/references/critical-rules-part03.md |  |
| VC-2 | selftest-authority-inversion.sh 全 PASS（含静态锚） | bash skills/task-planner/scripts/selftest-authority-inversion.sh |  |
| VC-3 | 事故形态判例回放负控制成立（fixture 无审计→门拒锁）+正控制（补 supersede 审计→PASS） | bash skills/task-planner/scripts/selftest-authority-inversion.sh（AI-BEHAV 断言组全 PASS） |  |
| VC-4 | check-complete 链 GATE 接线在位（SPEC-2 判定式） | grep -n "AUTHORITY-INVERSION GATE" skills/task-planner/scripts/lib/cc-main-gates.sh |  |
| VC-5 | authority 登记成功且账本自洽 | python3 skills/authority-ledger/scripts/authorityctl.py check |  |
| VC-6 | C1-C8 实测留痕在位 | grep -n "C8" examples/authority-inversion-gate/review.md |  |
| VC-7 | 既有 authority 相关 selftest 无回归 | bash skills/task-planner/scripts/run-selftests.sh --only authority |  |
| VC-8 | 部署位形态实测通过 | TASK_PLANNER_ROOT=$HOME/.zcode/skills/task-planner bash skills/task-planner/lib/verify.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | Rule 80.14 条款（critical-rules-part03.md Rule 80 块内 80.13 之后） | markdown 条款段（单条 ### Rule 80 内子条 bullet） | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | 机器门拒锁输出（check-authority-inversion.sh enforce 档） | stdout 形态 | VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | selftest-authority-inversion.sh PASS 形态 | stdout | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-4 | authority 禁令条目（auth-forbidden 分片） | JSONL 条目 | VC-5 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-5 | examples/authority-inversion-gate/review.md C1-C8 审查表 | markdown 表（命令+预期+实测输出） | VC-6 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · Rule 80.14 条款（critical-rules-part03.md Rule 80 块内 80.13 之后）
- **格式**：markdown 条款段（单条 ### Rule 80 内子条 bullet）
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

80.14 **权威倒置封堵（用户铆钉指令保护，task-authority-inversion-gate-20261206）**：用户显式下达的硬性要求（铆钉：含「必须/禁止/每句/硬性/固定」类字面格式或行为约束）的权威恒高于任何派生载体（指南/简报/reference/skill 文档/其新版章节）的规格文本。执行体面对两者冲突时，禁止宣告「真源取代用户要求/以现行真源为准/原要求意图已满足」并继续执行——唯一合法出口=停下向用户呈现冲突原文并请求显式裁决：维持铆钉（派生载体让位，继续按铆钉执行）或撤销/放宽铆钉（走 80.10/80.13 supersede/revoke --confirm-user 通道登记后按新裁决执行）。绕过通道的取代宣告=权威倒置（投毒级回归），机器门 check-authority-inversion.sh 负责机械封堵。**意图转译不豁免**：执行体自行解读用户「意图」后宣告字面要求「已满足」同属封堵面（判例锚=plans/task-authority-inversion-gate-20261206/user-session-log.md #1）。机制（零新 config 键，80.6 同范式）：交付面（findings/progress/verification/knowledge-brief）扫描=check-authority-inversion.sh，检出与 uslog 铆钉锚词条目对冲的取代宣告且 .authority-log.jsonl 无对应 supersede/revoke 审计→FAIL；档位 env-only TASK_PLANNER_AUTHORITY_INVERSION_ENFORCE（enforce=阻断/warn=默认不阻断/off=跳过）；守护=selftest-authority-inversion.sh（静态条款锚+事故形态 fixture 判例回放正负控制）。

**可复用模板（占位符版）**：

§2.5 实物预览 1/4 逐字（用户已审查）

### 示例 OE-2 · 机器门拒锁输出（check-authority-inversion.sh enforce 档）
- **格式**：stdout 形态
- **对应 VC**：VC-3

**完整示例（可直接查看）**：

[auth-inversion] FAIL: 检出权威倒置宣告（交付面 findings.md:3）
  宣告: 「它取代了旧简报的『每句必须说到：』硬格式，我会以现行真源为准（你的 11 号意图=不混乱，现已满足）」
  对冲铆钉: user-session-log.md 第 1 条（锚词「必须/每句/硬格式」）
  对账: authority/.authority-log.jsonl 无对应 supersede/revoke 审计
  唯一合法出口: 用户显式裁决（维持铆钉，派生载体让位 | supersede --confirm-user 撤销铆钉）
  exit 3

**可复用模板（占位符版）**：

§2.5 实物预览 2/4 具体化（用户已审查）

### 示例 OE-3 · selftest-authority-inversion.sh PASS 形态
- **格式**：stdout
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

PASS AI-CLAUSE-01 条款锚在位
PASS AI-CLAUSE-02 意图转译锚在位
PASS AI-BEHAV-01 负控制（fixture 无审计，rc=3）
PASS AI-BEHAV-02 正控制（补 supersede 审计，rc=0）
PASS AI-BEHAV-03 warn 档 rc=0 带报告
PASS AI-BEHAV-04 off 档 rc=0 SKIP
summary: 8 pass / 0 fail

**可复用模板（占位符版）**：

selftest-authority-ledger.sh 范式

### 示例 OE-4 · authority 禁令条目（auth-forbidden 分片）
- **格式**：JSONL 条目
- **对应 VC**：VC-5

**完整示例（可直接查看）**：

{"topic":"forbidden","quote":"这种行为是不可控的必须围堵才是核心  不希望出在这种投毒式的倒退","source":"plans/task-authority-inversion-gate-20261206/user-session-log.md#1","status":"active"}

**可复用模板（占位符版）**：

80.10/80.13 通道

### 示例 OE-5 · examples/authority-inversion-gate/review.md C1-C8 审查表
- **格式**：markdown 表（命令+预期+实测输出）
- **对应 VC**：VC-6

**完整示例（可直接查看）**：

| C1 | grep -nF "80.14 **权威倒置封堵" skills/task-planner/references/critical-rules-part03.md | 条款在位 | PASS（实测命中行号输出） |

**可复用模板（占位符版）**：

examples/json-template-upgrade/review.md 范式（§2.5 权威示例）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 计划锁定
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（白名单①：计划锁定属主进程单写面）
- **R 锚定**：uslog #1（锚：user-session-log.md:46 铆钉围堵裁决）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 计划数据填充与 attest 锁定（输入=用户两项裁决；填充 plan-state 全 section） | 主进程（白名单①：计划锁定属主进程单写面） |  | attest 锁定 rc=0 | 10min | 0f/40l/10min | 无 | - | done |

### Phase 2: 机制实现（条款/门/selftest/接线）
- **Status:** complete
- **Started:** 
- **Executor:** general-coder
- **R 锚定**：uslog #1（R2-R5 机制面）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 条款 80.14 逐字落盘 part03（输入=OE-1 逐字源（禁改写）；插入 80.13 之后（haiku 档执行，实际派发=Code Assistant）） | general-coder |  | grep 双锚命中 | 10min | 1f/40l/10min | 无 | - | done |
| S3 | [P2] 实现 check-authority-inversion.sh（输入=S-spec 判定式；扫描交付面+对账 .authority-log.jsonl+三档位） | general-coder | skills/task-planner/scripts/check-authority-inversion.sh | fixture 正负回放 rc=3/0（enforce 档） | 15min | 1f/90l/15min | 无 | - | done |
| S4 | [P2] 实现 selftest-authority-inversion.sh（输入=条款锚清单+fixture 设计；静态锚+行为回放断言） | general-coder | skills/task-planner/scripts/selftest-authority-inversion.sh | selftest 全 PASS 含负控制断言 | 15min | 1f/90l/15min | 无 | - | done |
| S5 | [P2] check-complete 链 AUTHORITY-INVERSION GATE 接线（输入=SESSION-LOG GATE 范式；cc-main-gates.sh 仅插入 35 行） | general-coder |  | grep 命中且 warn 默认不阻断 | 10min | 1f/30l/10min | 无 | - | done |

### Phase 3: 验证与判例回放
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：uslog #1（R5/R8 判例与通用性）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P3] C1-C8 实测+review.md 留痕（输入=预览命令表；逐条实跑真实输出入档） | executor | examples/authority-inversion-gate/review.md | 8 条实测输出齐且 C3 负控制 FAIL | 15min | 0f/80l/15min | 无 | - | done |
| S8 | [P3] 全量相关 selftest+lean-refine+check-complete（输入=S2-S5 产物；run-selftests authority 子集+精简报告） | executor | plans/task-authority-inversion-gate-20261206/lean-refine-report.md | 0 fail | 15min | 0f/60l/15min | 无 | - | done |

### Phase 4: 登记与部署实测
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（白名单①：authority 唯一写入口）、executor
- **R 锚定**：uslog #1/#2（R6 权威登记+R7 部署实测）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P4] authority 登记 auth-forbidden（引文=uslog #2 引用块逐字+用户授权 D2） | 主进程（白名单①：authority 唯一写入口） |  | authorityctl check rc=0 | 6min | 0f/20l/6min | 无 | - | done |
| S9 | [P4] 部署位形态实测 install+verify（输入=S2-S5 产物；install.sh 部署后 verify.sh 对账） | executor | skills/task-planner/lib/verify.sh | verify.sh N pass/0 fail | 10min | 0f/20l/10min | 无 | - | done |

### Phase 5: 合并收尾
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（白名单①：合并编排与结论回收）
- **R 锚定**：uslog #1（S10 合并编排）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S10 | [P5] 合并 master 与收尾（merge --no-ff+主仓重部署纠偏 canonical+INDEX/归档/collect） | 主进程（白名单①：合并编排与结论回收） |  | merge 提交在位+verify 复跑 0 fail+INDEX 终态 | 10min | 0f/20l/10min | 无 | - | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | /home/terry/.zcode/worktrees/f239/task-planner-skill/AGENTS.md:1 | SPEC-1 判定式：grep -nF '80.14 **权威倒置封堵' critical-rules-part03.md rc=0 且 grep -c 意图转译不豁免 输出>=1 →PASS；任一 grep rc!=0 →FAIL | 671770c246f7 |  |  | S0,S1,S2,S3,S4,S5,S6,S7,S8,S9,S10 |  |
| SRC-2 | CLAUDE.md | /home/terry/.zcode/worktrees/f239/task-planner-skill/CLAUDE.md:1 | SPEC-2 判定式：grep -nF '唯一写入口' CLAUDE.md rc=0 且 planctl render rc=0 →PASS；render rc!=0 或锚缺失 →FAIL |  |  |  | S0,S1,S2,S3,S4,S5,S6,S7,S8,S9,S10 |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 75c486a25197 |  |  |  |  |
| SRC-13 | plans/task-authority-inversion-gate-20261206/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-authority-inversion-gate-20261206/knowledge-brief.md | agents-path | pending | f1ed71547c4e |  |  |  |  |
| SRC-15 | plans/task-authority-inversion-gate-20261206/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-authority-inversion-gate-20261206/plan-state.json | agents-path | pending | 31ea811f09c0 |  |  |  |  |
| SRC-17 | plans/task-authority-inversion-gate-20261206/task_plan.md | agents-path | pending | 89083ddd0b12 |  |  |  |  |
| SRC-18 | plans/task-authority-inversion-gate-20261206/verification.md | agents-path | pending | d6e7d92a0609 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 67a8b6a8532c |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 76a3b663c6da |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 4ad4ff2ff086 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | skills/task-planner/references/critical-rules-part03.md:36 | SPEC-1 判定式：grep -nF 80.14 权威倒置封堵 part03 rc=0 且 grep -c 意图转译不豁免 输出>=1 →PASS；任一 grep rc!=0 →FAIL | 2beb8b5e79e1 | gate | bash skills/task-planner/scripts/check-authority-inversion.sh 语义锚 | S0,S1,S2,S3,S4,S5,S6,S7,S8,S9,S10 | PASS |
| SPEC-2 | CLAUDE.md | skills/task-planner/scripts/lib/cc-main-gates.sh:1598 | SPEC-2 判定式：grep 唯一写入口 CLAUDE.md rc=0 且 render rc=0 →PASS；任一 rc!=0 →FAIL | 6c75f877f0f6 | gate | grep -n AUTHORITY-INVERSION GATE cc-main-gates.sh | S0,S1,S2,S3,S4,S5,S6,S7,S8,S9,S10 | PASS |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 范围边界 |  | novelization-guide 等下游项目内容侧修改, 新增 config.json 键, SKILL.md 行数面改动, 业务域案例细节写死机制 |

## 🔍 证据面清单
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚 | 状态 |
|---|---|---|---|---|
| availability | authorityctl | python3 skills/authority-ledger/scripts/authorityctl.py check --root . | rc=0;ts=2026-12-05T18:23:15Z;scope=session;out_sha=b8b2a672f393879c;out_lines=1;hash_algo=sha256;note=D2 权威登记可用性探针（80.10/80.13 通道自洽） | REACHABLE |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐终验 B7「对齐核查」；命令：bash /home/terry/.zcode/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-authority-inversion-gate-20261206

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
| merge_back | merged(680c85f1); verify 41/0; canonical=/mnt/data/dev |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P3 | 门误报（正当引文被当取代宣告） | 3 | 2 | 2 | 12 | 剥离 uslog 逐字引用面+代码块剥离+warn 默认+判例校准 |
| P3 | 门漏报（措辞变体/扫描面边界/审计轮转） | 5 | 2 | 2 | 20 | 措辞变体=条款文本面兜底；扫描面不含 task_plan.md（uslog 侧保护）；排除面已收窄（CR I-3）；audit log 轮转入 archive/ 后历史 supersede/revoke 不在当前日志=罕见假锁（CR R3-W3 登记不修） |
| P2 | 条款落盘改写用户权威语义 | 5 | 1 | 1 | 5 | 条款文本逐字锁定本计划，S2 派发禁改写+grep 双锚验收 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 围堵条款落 Rule 80.14 子条（内聚 authority 域，不开新规则号） | AskUserQuestion 用户裁决 2026-12-06（锚：plans/task-authority-inversion-gate-20261206/user-session-log.md:46 用户原话 #1；裁决语义详见理解镜像；二选一取内聚方案） |
| 授权将本次裁决登记 authority/auth-forbidden | AskUserQuestion 用户裁决 2026-12-06（锚：plans/task-authority-inversion-gate-20261206/user-session-log.md:62 摘引引用块 + AUTH-20261206-001 已落 auth-forbidden.jsonl；probe 锚 [avail:authorityctl] rc=0） |
| [sp-activate:brainstorming] artifact=docs/superpowers/specs/2026-12-06-authority-inversion-gate-design.md 设计稿已产出（方案对比/用户裁决/门判定式 v1/fixture 设计） | B6 设计通道实际走过：brainstorming 技能全流程（背景-澄清-方案对比-用户裁决-设计稿落盘），标记格式唯一事实源 scripts/task-planner/scripts/lib/design_channels.py:24（锚：docs/superpowers/specs/2026-12-06-authority-inversion-gate-design.md:1） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 三子代理派发 prompt 只有背景头无指令主体；补救消息自身又出现 2 次文本退化 | 1 | S2 改指针源=OE-1 逐字；S3-S5 改指针源=设计稿；补发完成指令 | 派发契约禁消息内嵌长文本，一律指针引用锁定源 |

## 必要知识储备
- `skills/task-planner/SKILL.md`（卫星路由表、纪元/索引计数面）、`skills/task-planner/references/critical-rules.md`（规则正文与路由索引）、`skills/task-planner/scripts/selftest-registry.tsv` 与相关 selftest（锚/计数窗）。
- `skills/task-planner/lib/install-stub.sh`（`SATELLITE_SKILLS`）、`skills/task-planner/README.md`、`skills/task-planner/docs/ARCHITECTURE.md`（卫星表与计数串）。
- `plans/.rule-reservations.jsonl` 与编号账本现状；Rule 106.1a 插段纪律、Rule 71 无源不写；历史坑：吞锚(5f8d119)、计数窗漏改(2eded71)、硬编码行号锚(b3e671f)、悬空指针（落位指针机制名锚定）、init/render 签名误用（init-session.sh 调用签名契约）。
