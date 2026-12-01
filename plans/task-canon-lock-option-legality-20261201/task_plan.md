<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-canon-lock-option-legality-20261201

- task_id: `task-canon-lock-option-legality-20261201`
- 时间: created_at=2026-11-30T18:13:45Z / updated_at=2026-12-01T15:20:33Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-planner/**,plans/**,AGENTS.md,todo.json,tmp/worktrees/task-canon-lock-option-legality-20261201/**,tmp/worktrees/task-canon-lock-option-legality-20261201-r2/** exclude=.zcode/**,~/.zcode/**

## 🎯 用户需求原文
- **R1（目标）** 用户既定设定必须被遵守：已裁决的『大本营+分队营地』不得被重新包装成互斥选项（判例 sess_7e45e660 D1 假二选一）
- **R2（目标）** 通用机制化：新增『既定项识别→选项合法性校验→冲突消解』条款，覆盖任意项目/域（机制不含案例细节，案例仅作判例锚）
- **R3（目标）** 消费面落地：user-session-log 消费点表新增『选项生成前』触发行 + selftest 断言 + 计数/索引级联一致
- **R4（手段）** 边界：不改用户既有设定/bible 事实；不跨项目修改（StoryLab 侧只取证不改）；部署位改动需另行授权
- **R5（目标）** 全生命周期防篡改：既定项在建议/计划/执行/派发/汇总/交付任一环节被增删改拆省，均须被检测并按 PLAN TAMPERED 级处置
- **R6（目标）** 唯一变更通道：既定项变更只能由用户逐字原话触发（[locked-override] + uslog #N 引用），代理不得自行优化/统一表述

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户既定设定必须被遵守：已裁决的『大本营+分队营地』不得被重新包装成互斥选项（判例 sess_7e45e660 D1 假二选一） | VC1, VC4 |  |
| R2 | 目标 | 通用机制化：新增『既定项识别→选项合法性校验→冲突消解』条款，覆盖任意项目/域（机制不含案例细节，案例仅作判例锚） | VC1, VC5 |  |
| R3 | 目标 | 消费面落地：user-session-log 消费点表新增『选项生成前』触发行 + selftest 断言 + 计数/索引级联一致 | VC2, VC3, VC6 |  |
| R4 | 手段 | 边界：不改用户既有设定/bible 事实；不跨项目修改（StoryLab 侧只取证不改）；部署位改动需另行授权 | VC7 |  |
| R5 | 目标 | 全生命周期防篡改：既定项在建议/计划/执行/派发/汇总/交付任一环节被增删改拆省，均须被检测并按 PLAN TAMPERED 级处置 | VC8, VC9, VC10, VC11 |  |
| R6 | 目标 | 唯一变更通道：既定项变更只能由用户逐字原话触发（[locked-override] + uslog #N 引用），代理不得自行优化/统一表述 | VC9, VC10 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | Rule 122 条款全文在位，覆盖既定项识别/选项合法性四禁/冲突消解/违规处置/机制五面 | grep Rule 122 critical-rules-part05.md |  |
| G2 | 选项生成前消费触发点可发现（模板消费点表 ⑦） | grep ⑦ templates/user-session-log.md |  |
| G3 | 机器断言防回潮（selftest-session-log.sh 扩展断言全 PASS） | bash scripts/selftest-session-log.sh |  |
| G4 | 规则计数/索引口径一致（Rules 1-122） | grep -r 1-122 SKILL.md critical-rules.md AGENTS.md |  |
| G5 | 既定项台账（plan-state locked 段）+ 封存哈希 + 逐阶段 stamp，形成可对账的完整性链 | planctl locked-list / locked-check |  |
| G6 | 五门接线：计划门(attest)/建议门(122.2)/执行门(phase-done stamp)/派发门(dispatch 契约)/交付门(check-complete) | 各门实跑输出 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | Rule 122 条款全文在位，覆盖既定项识别/选项合法性四禁/冲突消解/违规处置/机制五面 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 选项生成前消费触发点可发现（模板消费点表 ⑦） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 机器断言防回潮（selftest-session-log.sh 扩展断言全 PASS） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | 规则计数/索引口径一致（Rules 1-122） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G5 |  | 既定项台账（plan-state locked 段）+ 封存哈希 + 逐阶段 stamp，形成可对账的完整性链 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G6 |  | 五门接线：计划门(attest)/建议门(122.2)/执行门(phase-done stamp)/派发门(dispatch 契约)/交付门(check-complete) | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC4 | 取证固化与示例实物 |  |  |
| P2 | complete | S2, S3 | VC1, VC2, VC6 | 条款与消费点落地 |  |  |
| P3 | complete | S4 | VC3 | 机器断言扩展 |  |  |
| P4 | complete | S5 | VC5, VC7 | 验证与收口 |  |  |
| P5 | complete | S6, S7 | VC8, VC10 | 既定项台账与状态机 |  |  |
| P6 | complete | S8, S9 | VC10, VC11, VC12 | 全链门接线与消费面 |  |  |
| P7 | complete | S10, S11 | VC9, VC5, VC7 | 判别性回归与收口 |  |  |
| P8 | in_progress | S12 | VC14 | 独立对抗审查（critic） |  |  |
| P9 | in_progress | S13 | VC15 | 独立证据复核（Verifier） |  |  |
| P10 | in_progress | S14, S15 | VC16 | critic 遗留修复：C-1/I-5/I-1/I-6 + 判别性负例 + 回归 | 2026-11-30T20:51:59Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC4 |
| R2 | VC1, VC5 |
| R3 | VC2, VC3, VC6 |
| R4 | VC7 |
| R5 | VC8, VC9, VC10, VC11 |
| R6 | VC9, VC10 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | Rule 122 全文在位（122.1-122.5 五子条） | grep -q 122.5 skills/task-planner/references/critical-rules-part05.md && grep -q 既定项 skills/task-planner/references/critical-rules-part05.md |  |
| VC2 | 模板消费点表新增 ⑦ 选项生成前 行 | grep -q 选项生成前 skills/task-planner/templates/user-session-log.md |  |
| VC3 | selftest-session-log 全断言 PASS | bash skills/task-planner/scripts/selftest-session-log.sh | selftest-session-log 31/31 PASS |
| VC4 | 判例判别性验证：D1 假二选一被条款判为非法（示例实物含非法选项判定） | grep -q 非法选项 plans/task-canon-lock-option-legality-20261201/proposal-example.md |  |
| VC5 | 语法检查 + 定向回归全绿 | bash -n skills/task-planner/scripts/selftest-session-log.sh && python3 -m py_compile skills/task-planner/scripts/planctl.py && bash skills/task-planner/scripts/run-selftests.sh --only session-log | bash -n + py_compile OK；run-selftests --only session-log PASS |
| VC6 | 规则计数/索引口径统一为 Rules 1-122 | grep -rq 1-122 AGENTS.md skills/task-planner/SKILL.md skills/task-planner/references/critical-rules.md |  |
| VC7 | 工作树(r2, 基于当前 master)改动清单 ⊆ scope include；无越界/跨计划删除 | git -C tmp/worktrees/task-canon-lock-option-legality-20261201 diff --stat | git diff --stat master = 15 M + 2 ??，均在 AGENTS.md / skills/task-planner/**；落后 master 问题已由 r2 重建消除 |
| VC8 | 既定项台账可登记/封存/渲染：locked-add+seal 后 render 的 task_plan.md「🔒 不变量声明区」出现条目；selftest T02/T08a 判别 | bash skills/task-planner/scripts/selftest-locked-decisions.sh | fixture 内 locked-add+seal → locked-check PASS（T02），file 锚点渲染/校验 T08a PASS |
| VC9 | 负例判别：改台账/删锚点/无授权 override 均 FAIL；有 uslog 授权 override 才 PASS | bash skills/task-planner/scripts/selftest-locked-decisions.sh | selftest-locked-decisions 17/17 PASS（含篡改/锚点缺失/无授权 override/stamp 失效负例） |
| VC10 | phase-done/attest 计划门/check-complete 终验三处接线在位，set/update 直改 complete 被拒 | grep -q locked-check skills/task-planner/scripts/check-complete.sh && grep -q locked-gate skills/task-planner/scripts/attest-plan.sh && bash skills/task-planner/scripts/selftest-locked-decisions.sh |  |
| VC11 | 派发契约携带既定项清单锚（subagent_dispatch 模板 + Rule 122.5） | grep -q 既定项 skills/task-planner/templates/subagent_dispatch.md |  |
| VC12 | SPEC-1 消费：改动仅落 skills/ 源仓（不触部署位），交付前 bash -n/py_compile/selftest 全绿 | bash -n skills/task-planner/scripts/check-complete.sh && python3 -m py_compile skills/task-planner/scripts/planctl.py |  |
| VC13 | SPEC-2 消费：遵守 CLAUDE.md plan-state 唯一权威源/4 MD 派生视图禁手改 | grep -q 唯一权威源 skills/task-planner/SKILL.md |  |
| VC14 | critic 对抗审查 APPROVED（C 级问题清零） | test -f plans/task-canon-lock-option-legality-20261201/audit-critic.md |  |
| VC15 | Verifier 复核 PASS（VC 表与实跑一致，无虚报） | test -f plans/task-canon-lock-option-legality-20261201/audit-verifier.md |  |
| VC16 | C-1 闭合（arbiter N1-N7）：登记+check 双端要求 item 出现在来源正文（uslog/file/decision）；全 free 只数 locked；add complete 拒绝；日志哈希链；122.8 文本改实测口径；T02 夹具改 uslog#1；原28断言不回归 | bash skills/task-planner/scripts/selftest-locked-decisions.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | Rule 122 条款草案 | markdown | VC1, VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · Rule 122 条款草案
- **格式**：markdown
- **对应 VC**：VC1, VC4

**完整示例（可直接查看）**：

plans/task-canon-lock-option-legality-20261201/proposal-example.md

**可复用模板（占位符版）**：

skills/task-planner/references/critical-rules-part05.md

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 取证固化与示例实物
- **Status:** complete
- **Started:** 
- **Executor:** 主进程
- [x] V-1.1: VC4（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 产出示例实物（Rule 122 草案 + 消费点行 + selftest 断言 + D1 判别例）（写可审查的产出示例实物：条款全文草案、消费点表新增行、selftest 断言、正负判别例（D1 假二选一=非法）） | 主进程 | plans/task-canon-lock-option-legality-20261201/proposal-example.md | VC4 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

### Phase 2: 条款与消费点落地
- **Status:** complete
- **Started:** 
- **Executor:** 主进程
- [x] V-2.1: VC1（Phase 2 验证契约映射）
- [x] V-2.2: VC2（Phase 2 验证契约映射）
- [x] V-2.3: VC6（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] Rule 122 条款落盘 + 规则号预留/landed（在 core part05 追加 Rule 122 全文（122.1-122.5）；预留台账登记 122 并 landed） | 主进程 | skills/task-planner/references/critical-rules-part05.md;plans/.rule-reservations.jsonl | VC1 | 20min | 2f/80l/20min | 无 | - [parallel-group:no] | pending |
| S3 | [P2] 消费点表 + 计数/索引级联（消费点表新增 ⑦ 选项生成前；SKILL/索引/AGENTS 规则计数与范围统一 1-122） | 主进程 | skills/task-planner/templates/user-session-log.md;skills/task-planner/SKILL.md;skills/task-planner/references/critical-rules.md;AGENTS.md | VC2,VC6 | 15min | 4f/20l/15min | 无 | - [parallel-group:no] | pending |

### Phase 3: 机器断言扩展
- **Status:** complete
- **Started:** 
- **Executor:** 主进程
- [x] V-3.1: VC3（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] selftest 断言扩展（追加 SL 断言：Rule 122 文本锚、消费点 ⑦ 行锚、非法选项词锚；不新增脚本/config 键） | 主进程 | skills/task-planner/scripts/selftest-session-log.sh | VC3 | 15min | 1f/30l/15min | 无 | - [parallel-group:no] | pending |

### Phase 4: 验证与收口
- **Status:** complete
- **Started:** 
- **Executor:** 主进程
- [x] V-4.1: VC5（Phase 4 验证契约映射）
- [x] V-4.2: VC7（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P4] 语法/定向回归/verify 与证据收口（bash -n、py_compile、run-selftests --only session-log、verify.sh；证据回填 VC） | 主进程 | (只读验证) | VC5,VC7 | 20min | 0f/0l/20min | 无 | - [parallel-group:no] | pending |

### Phase 5: 既定项台账与状态机
- **Status:** complete
- **Started:** 
- **Executor:** 主进程
- [x] V-5.1: VC8（Phase 5 验证契约映射）
- [x] V-5.2: VC10（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P5] plan-state locked 段 schema + 默认/render 常量（新增 top-level locked{items[],seal_hash,sealed_at,overrides[],phase_stamps[]}；SECTION 常量/默认/渲染块（🔒 既定项台账）） | 主进程 | skills/task-planner/schemas/plan-state.schema.json;skills/task-planner/scripts/planctl.py | VC8 | 25min | 2f/90l/25min | 无 | - [parallel-group:no] | pending |
| S7 | [P5] locked 子命令 + phase-done stamp 门（locked-add/list/seal/override/stamp/check；phase-done 校验本 phase stamp 与当前 diff 哈希一致；无台账 SKIP 兼容） | 主进程 | skills/task-planner/scripts/planctl.py | VC8,VC10 | 30min | 1f/120l/30min | 无 | - [parallel-group:no] | pending |

### Phase 6: 全链门接线与消费面
- **Status:** complete
- **Started:** 
- **Executor:** 主进程
- [x] V-6.1: VC10（Phase 6 验证契约映射）
- [x] V-6.2: VC11（Phase 6 验证契约映射）
- [x] V-6.3: VC12（Phase 6 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S8 | [P6] check-locked-decisions 薄壳 + check-complete 终验门（壳脚本调 planctl locked-check；check-complete 增 [LOCKED-DECISION-GATE]（有台账则 fail-closed）；输出单行 LOCKED CHECK） | 主进程 | skills/task-planner/scripts/check-locked-decisions.sh;skills/task-planner/scripts/check-complete.sh | VC10 | 15min | 2f/40l/15min | 无 | - [parallel-group:no] | pending |
| S9 | [P6] 建议门/派发门/台账模板/规则全文（Rule 122 全文扩为 122.1-122.8（含全链门/override/软篡改）；消费点 ⑦；dispatch 模板既定项字段；命令速查） | 主进程 | skills/task-planner/templates/user-session-log.md;skills/task-planner/templates/subagent_dispatch.md;skills/task-planner/references/critical-rules-part05.md;skills/task-planner/references/plan-workflow-details.md | VC11,VC1,VC2 | 25min | 4f/80l/25min | 无 | - [parallel-group:no] | pending |

### Phase 7: 判别性回归与收口
- **Status:** complete
- **Started:** 
- **Executor:** 主进程
- [x] V-7.1: VC9（Phase 7 验证契约映射）
- [x] V-7.2: VC5（Phase 7 验证契约映射）
- [x] V-7.3: VC7（Phase 7 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S10 | [P7] selftest-locked-decisions 正负例（夹具：改条目/删锚点/无授权 override=FAIL；uslog 授权 override/合规=PASS；phase stamp 失效=FAIL） | 主进程 | skills/task-planner/scripts/selftest-locked-decisions.sh | VC9 | 25min | 1f/100l/25min | 无 | - [parallel-group:no] | pending |
| S11 | [P7] 全链回归与证据收口（语法/全量 selftest/verify 对账；VC 证据回填；drift-checker 留痕） | 主进程 | (只读验证) | VC5,VC7,VC9 | 25min | 0f/0l/25min | 无 | - [parallel-group:no] | pending |

### Phase 8: 独立对抗审查（critic）
- **Status:** in_progress
- **Started:** 
- **Executor:** critic
- [ ] V-8.1: VC14（Phase 8 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S12 | [P8] critic 对抗审查 Rule 122 实现（绕过/判别性/冲突/代码质量/文档一致性）（逐条 file:line + 严重度 + 修法；verdict APPROVED/REJECTED） | critic | (只读审查) | VC14 | 20min | 0f/0l/20min | 无 | - [parallel-group:yes] | pending |

### Phase 9: 独立证据复核（Verifier）
- **Status:** in_progress
- **Started:** 
- **Executor:** Verifier
- [ ] V-9.1: VC15（Phase 9 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S13 | [P9] Verifier 独立实跑 VC1-VC13 与负例翻转（实跑 VC 命令/锁定 selftest/纪元 selftest；出 VC 表+虚报清单+verdict） | Verifier | (只读验证) | VC15 | 20min | 0f/0l/20min | 无 | - [parallel-group:yes] | pending |

### Phase 10: critic 遗留修复：C-1/I-5/I-1/I-6 + 判别性负例 + 回归
- **Status:** in_progress
- **Started:** 2026-11-30T20:51:59Z
- **Executor:** executor
- [ ] V-10.1: VC16（Phase 10 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S14 | [P10] executor 修 C-1/I-5/I-1（planctl.py）+ 夹具最小调整 + 负例 T20-T22（planctl：locked-add 与 --new-item 要求 item 逐字出自锚点（uslog 正文/file 正文/decision 文本）；locked-check 对每条 locked 项复验出处（防直改JSON+seal）；全 free 只数 state=locked；add phases complete 拒绝；补 N1-N7 负例） | executor | skills/task-planner/scripts/planctl.py;skills/task-planner/scripts/selftest-locked-decisions.sh | VC16 | 25min | 0f/0l/25min | 无 | - [parallel-group:no] | pending |
| S15 | [P10] executor 修 I-6 哈希链（planctl.py）+ 链篡改负例 T23 + 定向/全量回归（locked-ledger.log 改哈希链（prev｜sha｜ts→h），check 校验链连续+末行sha==seal；legacy 无链 PASS；负例：改末行/删中间/协同重写/重算h未改链头/降级legacy） | executor | skills/task-planner/scripts/planctl.py;skills/task-planner/scripts/selftest-locked-decisions.sh | VC16 | 30min | 0f/0l/30min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:1 | pending | 2196c995ded1 |  |  |  |  |
| SRC-2 | CLAUDE.md | CLAUDE.md:1 | pending | 98fa7516b74c |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | ef26f04fc4b7 |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | c2a2af8be426 |  |  |  |  |
| SRC-13 | plans/task-canon-lock-option-legality-20261201/findings.md | agents-path | pending | d0a68b7c4a46 |  |  |  |  |
| SRC-14 | plans/task-canon-lock-option-legality-20261201/knowledge-brief.md | agents-path | pending | 8561299e4986 |  |  |  |  |
| SRC-15 | plans/task-canon-lock-option-legality-20261201/notepad-learnings.md | agents-path | pending | 36fde3c1d5c0 |  |  |  |  |
| SRC-16 | plans/task-canon-lock-option-legality-20261201/plan-state.json | agents-path | pending | 986d231f0e29 |  |  |  |  |
| SRC-17 | plans/task-canon-lock-option-legality-20261201/task_plan.md | agents-path | pending | 462491163e7d |  |  |  |  |
| SRC-18 | plans/task-canon-lock-option-legality-20261201/verification.md | agents-path | pending | c6697286dc88 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | e35ac779d743 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | 1cf2056e15d0 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | b968d20f0d10 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:1 | grep -q 'Rules 1-122' SKILL.md = 1 且 bash -n/py_compile/selftest 退出码 = 0；仅改 skills/ 源仓 | 2196c995ded1 |  |  | S2-S11 |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | grep -q plan-state.json SKILL.md ≥1 且改后 selftest FAIL = 0 | 98fa7516b74c |  |  | S2-S11 |  |
| NA-3 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | template | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-4 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | template | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-5 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | template | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-6 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-7 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-8 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-9 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-10 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-11 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-12 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-13 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-14 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-15 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-16 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-17 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-18 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-19 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-20 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-21 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-22 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-23 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-24 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-25 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-26 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |
| NA-27 | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） | agents-path | ref 类参考源，非本任务约束面（本任务仅改 skills/ 机制条款/脚本/模板） |  |  | n/a | S1-S9 | NA |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/**, plans/**, AGENTS.md, todo.json, tmp/worktrees/task-canon-lock-option-legality-20261201/**, tmp/worktrees/task-canon-lock-option-legality-20261201-r2/** | .zcode/**, ~/.zcode/** | plan+user | 2026-11-30T20:05:11Z |

## Current Phase
Phase 8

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
| P2 | 漏检 | 8 | 4 | 6 | 192 | 模板消费点 ⑦ + selftest 断言双锚；无锚=不合并 |
| P2 | 级联遗漏 | 5 | 5 | 4 | 100 | grep 1-122 全域清单逐文件核对 |
| P4 | 假绿 | 7 | 4 | 5 | 140 | 断言语义锚（禁只锚案例词）；负例判别 + 实跑 rc 双证 |

## Decisions Made
| Decision | Rationale |
|---|---|
| Rule 122 落 core part05（与 118-121 同实践；选项合法性跨域，由核心条款承载，卫星只做路由索引） | 避免新增卫星产生双源；Rule 82 核心域边界按近期实践以 core part05 承载跨域 P0 |
| 不新增 selftest 脚本/hook/config 键；扩展现有 selftest-session-log.sh | 文本优先铁律；消费点表与 80.8 同载体，扩展断言即可防回潮 |
| StoryLab 侧技能/bible 不修改（跨项目隔离）；该会话已自行纠正 D1 选项并登记 decision.md | 宪法 §五 跨项目隔离；本仓只交付通用机制 |
| 实现只在 tmp/worktrees/task-canon-lock-option-legality-20261201 内；合并 master 与部署位同步待用户显式授权 | 宪法 §十一 worktree 隔离 + AGENTS.md §2 部署分离 |
| 复用 plan-state 现有 invariants/evidence_binding/decisions 三段承载台账/封存哈希/override，不新增 top-level 段与 schema 字段 | schema additionalProperties=false；复用现有段零迁移风险，render 已支持 invariants 渲染 |
| 五门接线：计划门(attest 前 seal)、建议门(122.2 四禁)、执行门(phase-done stamp 哈希)、派发门(清单+复核)、交付门(check-complete final) | 用户裁决『执行全程都可能出现投毒』；仅建议门不足，必须有阶段闸与终验对账 |
| 诚实边界：不宣称密码学防篡改；目标是默认拒绝+改写留痕+须用户逐字原话授权，任何绕过必留审计轨迹 | 避免过度承诺（宪法 §三）；本地代理拥有全写权限时无法绝对阻止，但可让静默篡改变成可见失败 |
| 废弃 r1 worktree，按当前 master 重建 r2 并重放改动；合并只从 r2 进行 | r1 基于 76112d11，落后 master 3 提交，diff 含越界删除（Verifier VC7 FAIL）；r2 diff vs master 仅本任务 15 M + 2 ?? |
| 不追加 attest 计划期 WARN（尝试编辑被 delegation-block 拦截，且非 C 级） | check-complete 已有同语义 WARN；避免为 W-2 触发额外通道风险；列入遗留风险 ISS-2 |
| 用户 2026-12-01 裁决『按照推进的方案执行』=按推荐方案开新隔离会话修 C-1；主会话只等结果并派 decision-arbiter 终裁 | 主会话受 delegation-block + AUDIT_CAP_2 自锁；新会话可合规派 executor 修 C-1 并跑回归 |
| free: 锚点登记门只要求 item 非空；『全部 free 判 FAIL』保留在 locked-check 且只数 state=locked 项（overridden 不参与掩护） | T13/T17 夹具须能登记孤 free 项以验证终验门；若登记期直接拒绝，孤 free 计划会退化为无台账 SKIP（终验门反被绕过），比 FAIL 更弱；用户第 2 条已把全 free 规则定位在 cmd_locked_check |
| selftest 夹具 T02 的 LK1 item『大本营+分队营地』原本不在 uslog#3 正文=C-1 判定的伪造形态；改为 uslog#1 承载初始设定并把 anchor 改引 #1，28 条原断言 ID/意图不变 | 出处门落地后该夹具必然被拒（这正是 C-1 要拦的形态）；只调夹具数据不调断言；T04 整文件移走仍覆盖条目缺失 |
| I-6 哈希链链头内嵌封存行 version（locked-v1:chain=<h>），沿 stamp version 内嵌 root= 的既有先例；evidence_binding 为 additionalProperties:false 不新增字段；legacy 无链日志+无链封存行=存量兼容只做末行 sha 比对 | 零 schema 扩张；链头锚使『重算日志链但未改封存行』与『整日志降级回 legacy 格式』均 FAIL；不宣称抗全量协同重写（无密钥，诚实边界沿 Decisions 既有声明） |
| 负例全部并入 selftest-locked-decisions.sh（用户指定文件；预期 ≥32/32），该文件将超 300 行 | 用户指令 P0 优先于 §九 300 行拆分建议；全量脚本数保持 130 以便回归对账 |
| 用户 2026-12-01 裁决『先修 hook 再继续』：另开通用任务 task-audit-cap-scope-20261201 把 [audit-cap] 收窄到审计体清单（critic/Verifier/auditor/reviewer 等）、执行体放行；本计划 P10（C-1/I-5/I-1/I-6）顺延至 hook 修复合并+部署后再派 executor | 主进程直改被 delegation-block 拦、executor 被 audit-cap 拦、arbiter 名额须留给修后终裁；治本符合本项目通用性升级定位（ISS-5）。部署位由用户合并部署后生效（源仓 hook 与部署位当前 IDENTICAL） |
| [audit-converge] 2026-12-01 decision-arbiter 终裁=REJECT-REWORK（审计循环收敛，P10 仍开放）：C-1 BLOCKER（locked-add/--new-item 不绑定 item 出处，已 /tmp 复现全门 PASS）；I-5/I-1(add)/I-6 残留；122.8 文本过度承诺。返工=P10 按 arbiter 收紧判据 N1-N7/P1-P3，执行体=主会话派 executor（cap 经本行合法释放，非依赖 Errors 行字面误命中）。修后验收=机器门 fresh 全绿 + 主进程 Read diff + 新证据重派 decision-arbiter 确认（不派第 3 轮 critic/Verifier，除非用户明示授权）。 | AUDIT_CAP_2 唯一出口；本行=真实收口登记，语义是审计循环收敛而非通过 |
| 用户 2026-12-01 裁决（原话）：『停止当前排查，不要尝试绕过 AUDIT_CAP_2（它是计划级审计预算守卫，按 cwd 解析到本计划 audits=3 轮 REJECTED；非审计体 executor 也被拦是同一守卫的保守行为）。本会话不要继续派发任何 Agent，也不要改代码。』主会话将按 AUDIT_CAP 唯一出口派 decision-arbiter 终裁后再决定修复通道。D15『先修 hook 再继续』作废 | 用户最新原话覆盖此前选项裁决；sess_ae39ff25 已执行：召回 executor、r2 零改动、hook worktree 零改动、部署位未动 |
| 按用户原话『直接帮我运行完成』执行 allow-direct → R2-R6 直改 → rebase master → merge aaba402c → install 部署五位；审计 REJECTED 轮次保留为已知记录 | 用户显式指令优先；交付以 fresh 133/133 + 部署位 48/48 + verify 40/0 为证据 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| DELEGATION GATE FAIL：7 个 Phase 均为 Executor=主进程，委派率 0.000 < floor 0.7；P2/P3/P5/P6 为 skills/ 机制代码编辑，未命中 Rule 25.3 六项白名单 | 1 | 待用户裁决：①显式授权主进程亲为（白名单④）并逐字登记；②要求子代理按已固化方案复做受影响 Phase | 机制类多文件改动先在计划期按白名单/派发矩阵定执行体；主进程只做编排与簿记 |
| critic REJECTED：首封存无门槛（C-1）、工作树指纹漏未跟踪文件内容（C-2）、set/update 可绕过阶段闸（I-1）等 13 项 | 1 | r2 重建后逐项修复，selftest 扩至 28 断言含 T13-T19 负例；待 critic 复评 | 机制类实现必须 adversarial 审查 + 每条绕过补判别性负例 |
| critic r2 复评 REJECTED：C-1 残留=locked-add 不绑定 item 文本与锚点来源，伪造 item+首封存可通过 --final/phase-done/attest；I-5 全 free 判定含 overridden 可被掩护；I-1 add 新建 complete phase 绕过；I-6 日志可协同重写 | 1 | 待用户授权主进程修复（delegation-block + AUDIT_CAP_2 双重门阻断自动修复/复审） | locked-add/--new-item 复用 _norm_ws 逐字绑定；负例补 2 条；日志哈希链/外锚 |
| sess_ae39ff25 派 executor（C-1/I-5/I-1 修复，S14）被 [audit-cap] PreToolUse hook 拦截 rc=2：AUDIT_CAP_2 按 resolve-plan-dir(cwd) 解析活跃计划（非按会话）；本计划 audits 3 轮 REJECTED/无 APPROVED/无 [audit-converge] → 拦一切 subagent_type!=decision-arbiter 的派发；ISS-4 所记『开新会话』出口不成立 | 1 | 等用户开通道：① 用户终端运行 allow-direct.sh on --confirm-user-requested（主进程直修两文件）或 ② 主会话先派 decision-arbiter 收口并登记 [audit-converge] 后再派 executor | 通用修复候选=cap 只拦审计体清单、放行执行体（见 ISS-5）；本任务不改 hook（保护区+越界） |
| arbiter 复核 REJECTED：R1 uslog 出处面含理解镜像/尾追加裸文本，可伪造 quote 与来源；R2 phase-done 不复验封存/出处；R3 legacy 续链误伤；R4 T16 空转/T24d 错因 | 1 | 已派 executor 修 R1-R6（uslog 只取 > 引用块、phase-done 复验、legacy 前缀+链尾、夹具修正、file 根内、旧条目回放拒绝） | 解析用户原话必须以 > 块为唯一边界；每门复用同一完整性 helper |

## 必要知识储备
- `skills/task-planner/SKILL.md`（卫星路由表、纪元/索引计数面）、`skills/task-planner/references/critical-rules.md`（规则正文与路由索引）、`skills/task-planner/scripts/selftest-registry.tsv` 与相关 selftest（锚/计数窗）。
- `skills/task-planner/lib/install-stub.sh`（`SATELLITE_SKILLS`）、`skills/task-planner/README.md`、`skills/task-planner/docs/ARCHITECTURE.md`（卫星表与计数串）。
- `plans/.rule-reservations.jsonl` 与编号账本现状；Rule 106.1a 插段纪律、Rule 71 无源不写；历史坑：吞锚(5f8d119)、计数窗漏改(2eded71)、硬编码行号锚(b3e671f)、悬空指针（落位指针机制名锚定）、init/render 签名误用（init-session.sh 调用签名契约）。
