<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-effectiveness-gate-20261206

- task_id: `task-effectiveness-gate-20261206`
- 时间: created_at=2026-12-05T23:17:01Z / updated_at=2026-12-05T23:25:36Z
template_type: rule-clause-cascade
template_ref: skills/task-planner/templates/json/rule-clause-cascade.template.json
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /home/terry/.zcode/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206


## 🎯 用户需求原文
- **R1（手段）** 通用条款 Rule 133 起效证明门落地 skills/task-planner/references/critical-rules-part05.md，体例照 Rule 128-131（建制/分条 P0/判据命令/通用面三问/增补记录）
- **R2（手段）** 机器门 scripts/check-effectiveness-gate.sh：扫描 plan-state 声明生效面，三要件判据（运行时消费链+双向机器回放+声明源绑定触发点）+不充分证据类检测（指针计数/文档结构完备/纸面推演/无破坏即生效 显式 FAIL）+生效声明开放词表（默认+项目侧可扩展）+豁免通道（findings 登记 [effectiveness:N/A] 对齐 Rule 131.3 双锚）+档位 env TASK_PLANNER_EFFECTIVENESS_ENFORCE 默认 enforce
- **R3（手段）** check-complete.sh 接线段 EFFECTIVENESS GATE：插既有门控段后尾部 exit 汇合点前，体例照 RESEARCH-BUDGET RECEIPT GATE 段；SKIP 政策=mini/l0 档仅当无机制交付声明时整门 SKIP，含生效声明词命中者不 SKIP（防降档绕过）；存量计划 created_at 早于 2026-12-06 不追溯
- **R4（手段）** selftest scripts/selftest-effectiveness-gate-133.sh：正例三要件齐/负例判例形态/负例纸面回放/豁免通道/档位/mini SKIP 断言组
- **R5（目标）** 判例回放与部署位实测：tmp/ 夹具判例形态 rc=1+合规形态 rc=0 双向回放记录落 findings；部署位薄壳抽跑+verify.sh 对账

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
| R1 | 手段 | 通用条款 Rule 133 起效证明门落地 skills/task-planner/references/critical-rules-part05.md，体例照 Rule 128-131（建制/分条 P0/判据命令/通用面三问/增补记录） | VC-1 |  |
| R2 | 手段 | 机器门 scripts/check-effectiveness-gate.sh：扫描 plan-state 声明生效面，三要件判据（运行时消费链+双向机器回放+声明源绑定触发点）+不充分证据类检测（指针计数/文档结构完备/纸面推演/无破坏即生效 显式 FAIL）+生效声明开放词表（默认+项目侧可扩展）+豁免通道（findings 登记 [effectiveness:N/A] 对齐 Rule 131.3 双锚）+档位 env TASK_PLANNER_EFFECTIVENESS_ENFORCE 默认 enforce | VC-2 |  |
| R3 | 手段 | check-complete.sh 接线段 EFFECTIVENESS GATE：插既有门控段后尾部 exit 汇合点前，体例照 RESEARCH-BUDGET RECEIPT GATE 段；SKIP 政策=mini/l0 档仅当无机制交付声明时整门 SKIP，含生效声明词命中者不 SKIP（防降档绕过）；存量计划 created_at 早于 2026-12-06 不追溯 | VC-2, VC-4 |  |
| R4 | 手段 | selftest scripts/selftest-effectiveness-gate-133.sh：正例三要件齐/负例判例形态/负例纸面回放/豁免通道/档位/mini SKIP 断言组 | VC-3 |  |
| R5 | 目标 | 判例回放与部署位实测：tmp/ 夹具判例形态 rc=1+合规形态 rc=0 双向回放记录落 findings；部署位薄壳抽跑+verify.sh 对账 | VC-4, VC-5 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 纠正「文档堆冒充实现、声明生效但运行时零消费却声称完成」的虚假实现：凡交付物声明生效，完成前必须提供三要件证明；机制零内容域写死，判例 sess_3f28ea3b 只作判别载体 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | Rule 133 起效证明门通用机制落地 | 纠正「文档堆冒充实现、声明生效但运行时零消费却声称完成」的虚假实现：凡交付物声明生效，完成前必须提供三要件证明；机制零内容域写死，判例 sess_3f28ea3b 只作判别载体 | check-effectiveness-gate.sh 对判例形态夹具 rc=1 且对合规夹具 rc=0；selftest N pass 0 fail；verify.sh 对账 N pass 0 fail | S1, S2, S3, S4, S5, S6 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P2 | pending |  |  | 实施（worktree 隔离） |  |  |
| P3 | pending |  |  | 验证与合并收尾 |  |  |
| P1 | in_progress |  |  | 规划与锁定 | 2026-12-05T23:24:03Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1 |
| R2 | VC-2 |
| R3 | VC-2, VC-4 |
| R4 | VC-3 |
| R5 | VC-4, VC-5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | Rule 133 条款在 critical-rules-part05.md 且分条 133.1-133.6 齐：适用判据开放词表/三要件/不充分证据类/机器门判据命令/判例锚 sess_3f28ea3b 与通用面三问/增补记录 | grep -cE "^#### Rule 133" skills/task-planner/references/critical-rules-part05.md 为 1 且 grep -c "133\.[1-6]" 命中大于等于 6 且 grep -c sess_3f28ea3b 命中大于等于 1 |  |
| VC-2 | 机器门 rc 行为四向：判例形态夹具（指针计数判据+纸面回放）rc=1 且输出点名不充分证据类；合规形态夹具（可执行入口+双向回放命令+声明源绑定）rc=0；豁免 [effectiveness:N/A] 登记 rc=0；warn/off 档位不阻断 | bash skills/task-planner/scripts/check-effectiveness-gate.sh tmp/effectiveness-gate-fixtures/paper-gate 退出码 1；同脚本 tmp/effectiveness-gate-fixtures/wired-gate 退出码 0 |  |
| VC-3 | selftest-effectiveness-gate-133.sh 全绿（正例/负例判例形态/负例纸面回放/豁免/档位/mini SKIP 断言组）且存量相关组无新增 fail | bash skills/task-planner/scripts/run-selftests.sh --only effectiveness-gate 输出含 0 fail |  |
| VC-4 | 判例回放双向记录落 findings（证据锚=夹具命令+rc）；本计划 check-complete.sh 终验实跑输出含 EFFECTIVENESS GATE 行且判定正确 | grep effectiveness findings.md 命中回放记录；bash skills/task-planner/scripts/check-complete.sh 含本计划目录上下文输出 EFFECTIVENESS GATE |  |
| VC-5 | 部署位形态实测（薄壳位抽跑 check-effectiveness-gate.sh rc 判定正确）+verify.sh 对账 N pass 0 fail+spec 契约面不变 | TASK_PLANNER_ROOT=源 bash skills/task-planner/lib/verify.sh 输出 summary N pass 0 fail 且退出码 0；部署位 bash check-effectiveness-gate.sh 抽跑 rc 判定正确 |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | Rule 133 条款（critical-rules-part05.md 增补） | markdown 条款（体例照 Rule 128-131） | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | 机器门输出（check-effectiveness-gate.sh stdout） | 行式门输出+退出码 | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | 判例回放夹具（tmp/effectiveness-gate-fixtures/） | 最小 plan-state.json 夹具目录 | VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · Rule 133 条款（critical-rules-part05.md 增补）
- **格式**：markdown 条款（体例照 Rule 128-131）
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

#### Rule 133 起效证明门（Effectiveness Proof Gate，P0，2026-12-06 task-effectiveness-gate-20261206；治理目标：根治「文档堆冒充实现——声明机制/门/规则已生效，运行时可执行面零消费，却声称完成任务」）分条：133.1 适用判据（生效声明词命中即适用，开放词表项目侧可扩展）133.2 三要件（运行时消费链/双向机器回放/声明源绑定触发点）133.3 不充分证据类（指针计数/文档结构完备/纸面推演/无破坏即生效）133.4 机器门判据命令 133.5 判例锚与通用面三问 133.6 增补记录

**可复用模板（占位符版）**：

#### Rule <N> <中文名>（<英文名>，P0，<日期> <task-id>；治理目标：根治「<缺陷形态>」）分条 <N>.1 适用判据/<N>.2 要件/<N>.3 不充分证据类/<N>.4 机器门/<N>.5 判例锚与通用面/<N>.6 增补记录，每分条带判据命令

### 示例 OE-2 · 机器门输出（check-effectiveness-gate.sh stdout）
- **格式**：行式门输出+退出码
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

EFFECTIVENESS-GATE 生效声明命中 G1 起效声明；EFFECTIVENESS-GATE VC-2 判据=指针计数类（15 文件含指针）属不充分证据类 133.3；EFFECTIVENESS-GATE 缺双向机器回放（违规 FAIL/合规 PASS 走可执行入口）；EFFECTIVENESS-GATE FAIL rc=1 补法=入口 grep 加实跑 rc 落盘+双向回放+声明源绑定，豁免=[effectiveness:N/A] findings 登记

**可复用模板（占位符版）**：

[EFFECTIVENESS-GATE] 命中声明行+缺陷点名行+FAIL 或 PASS 行（rc=0 或 rc=1），FAIL 文案含三要件补法与豁免通道指引

### 示例 OE-3 · 判例回放夹具（tmp/effectiveness-gate-fixtures/）
- **格式**：最小 plan-state.json 夹具目录
- **对应 VC**：VC-4

**完整示例（可直接查看）**：

paper-gate 夹具=仅文档存在性判据计划（VC 判据写挂接 15 文件含指针+回放为 verification.md 纸面推演），门判定 rc=1；wired-gate 夹具=VC 判据含可执行入口命令与双向回放 rc 记录（违规样例 rc=1/合规样例 rc=0），门判定 rc=0

**可复用模板（占位符版）**：

tmp/effectiveness-gate-fixtures/<paper-gate 或 wired-gate>/plan-state.json 最小夹具，判据形态分别复刻判例与合规两面

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 2: 实施（worktree 隔离）
- **Status:** pending
- **Started:** 
- **Executor:** general-coder(sonnet-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] Rule 133 条款落地（worktree 内 critical-rules-part05.md 增补 Rule 133（133.1-133.6 按设计稿 §3）+critical-rules.md 索引行+.rule-reservations.jsonl landed 行） | general-coder(sonnet-1) | skills/task-planner/references/critical-rules-part05.md | VC-1 判据命令命中 | 15min | 3f/90l/15min | 无 | - | pending |
| S4 | [P2] 机器门 check-effectiveness.sh（新建 check-effectiveness.sh（扫描五列+词表+replay 锚+豁免双锚+档位 env+legacy 截止+--only E1/E2）与 gate-schedule E 行登记（如 gate-schedule.tsv 在位）） | general-coder(sonnet-1) | skills/task-planner/scripts/check-effectiveness.sh | VC-2 判据四向 rc 行为 | 25min | 2f/220l/25min 例外登记：门脚本体量超 100l 上限，属机器门主体不可再拆 | 无 | - | pending |
| S5 | [P2] 接线+selftest+示例实物（check-complete.sh EFFECTIVENESS GATE 接线段+selftest-effectiveness.sh 断言组+examples/effectiveness/review.md 审查实物（C1-C5 实测输出回填）） | general-coder(sonnet-1) | skills/task-planner/scripts/check-complete.sh | VC-3 selftest 0 fail；VC-4 接线段在终验输出 | 15min | 3f/120l/15min 例外登记：selftest 断言组体量超限 | 无 | - | pending |

### Phase 3: 验证与合并收尾
- **Status:** pending
- **Started:** 
- **Executor:** 主进程
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P3] 判例回放+部署位+合并收尾（fixtures 双夹具回放（判例形态 rc=1/合规 rc=0）+run-selftests 回归+部署位 install 同步+verify.sh 对账+薄壳抽跑+lean-refine+check-complete 终验+合并 master+worktree 清理） | 主进程 | plans/task-effectiveness-gate-20261206/verification.md | VC-4/VC-5 判据命令全过 | 15min | 2f/60l/15min | 无 | - | pending |

### Phase 1: 规划与锁定
- **Status:** in_progress
- **Started:** 2026-12-05T23:24:03Z
- **Executor:** 主进程
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 设计稿消费与裁决（消费 analysis-brainstormer 设计稿；主进程 Read 复核+按推荐项裁决五项待批并登记 D5） | 主进程 | plans/task-effectiveness-gate-20261206/design/design-comparison.md | D5 在案含 sp-activate 标记 | 10min | 1f/30l/10min | 无 | - | done |
| S2 | [P1] 规划数据填充与 attest 锁定（plan-state 数据填充 R/VC/G/findings/research/resources/oe+spec-scan 处置+reservation 133+git-baseline 快照+attest 锁定） | 主进程 | plans/task-effectiveness-gate-20261206/plan-state.json | attest-plan.sh rc=0 锁定行 | 15min | 2f/80l/15min | 无 | - | in_progress |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 执行范围 | skills/task-planner/references/critical-rules-part05.md（Rule 133 增补）, skills/task-planner/scripts/check-effectiveness-gate.sh（新建）, skills/task-planner/scripts/check-complete.sh（接线段）, skills/task-planner/scripts/selftest-effectiveness-gate-133.sh（新建）, plans/.rule-reservations.jsonl（Rule 133 登记）, plans/task-effectiveness-gate-20261206/（本计划目录）, tmp/effectiveness-gate-fixtures/（回放夹具，机械写豁免区） | 其他技能目录与卫星 skill 源码, 部署位直接改（走 install 链路）, 其他计划目录与并行任务文件（task-solution-card-gate-20261206 等）, 外部项目写操作（StoryLab 等判例项目只读）, spec/format-contracts.json（契约面不动） |

## Current Phase
Phase 1

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /home/terry/.zcode/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206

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
| 机制定位=起效证明门（Effectiveness Proof Gate）：凡交付物声明生效，完成前必须证明 运行时消费链+双向机器回放+声明源绑定触发点 三要件；指针计数/文档结构完备/纸面推演/「不破坏现有链路」四类单独出现=不充分证据 | 用户原话（user-session-log #1）「生成了一堆所谓的文档 实际 不在真正的创作过程起效，实际完全没有做到就提交结束任务 必须纠正」+判例证据链双向 grep 实证；confirmed |
| Rule 编号取 133 | plans/.rule-reservations.jsonl 实读显示 Rule 132 已被并行任务 task-solution-card-gate-20261206 保留；先例 128-131 同构 rule-clause-cascade 档 |
| 判例只作判别载体，机制零创作域写死：生效声明词表/声明源/触发点全部开放（项目侧声明），换项目换内容类型成立 | AGENTS.md §2.6 通用性升级改造铁律+通用面三问（Rule 130.5/131.6 先例同构） |
| FAILOPEN 治理列停车场，本任务范围外 | R2 目标纪律做 A 不做 A+B；FAILOPEN 是完成门豁免策略缺陷，与起效证明正交，判例数据已存 findings F2 供后续任务取用 |
| 设计稿裁决（headless 审批上移回收）：采纳方案 A 独立门 check-effectiveness.sh 为主+B 条款配套（VC 须含消费判据文本增量），否决方案 C（塞 check-research-footing F8=双口径）；Rule 编号 133；默认档 enforce（env 可降）；mini/l0 含机制交付声明不 SKIP+存量 created_at 截止 2026-12-06；实现期 worktree 边界按设计稿。 [sp-activate:brainstorming] artifact=design/design-comparison.md | 设计稿 design/design-comparison.md §2 选优裁决行+§7 五项按推荐项自主裁决并登记假设（宪法歧义门：无 G1-G4 命中，默认值可逆且与用户原话「必须纠正」一致）；主进程已 Read 复核设计稿全文 167 行 |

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
