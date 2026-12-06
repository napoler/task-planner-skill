<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-effectiveness-gate-20261206

- task_id: `task-effectiveness-gate-20261206`
- 时间: created_at=2026-12-05T23:17:01Z / updated_at=2026-12-06T01:08:06Z
template_type: rule-clause-cascade
template_ref: skills/task-planner/templates/json/rule-clause-cascade.template.json
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted
> ✅ 终态 COMPLETE；可结束回合


## 🎯 用户需求原文
- **R1（手段）** 通用条款 Rule 133 起效证明门落地 skills/task-planner/references/critical-rules-part05.md，体例照 Rule 128-131（建制/分条 P0/判据命令/通用面三问/增补记录）
- **R2（手段）** 机器门 scripts/check-effectiveness.sh：扫描 plan-state 声明生效面（goals.verify/requirements.text/vcs.criterion+command+evidence 五列），三要件判据（生效声明/可回放命令/时点证据锚 [effectiveness:replay]）+不充分证据类检测（指针计数/文档结构完备/纸面推演/无破坏即生效 显式 FAIL）+生效声明开放词表（默认+项目侧可扩展）+豁免通道（双锚=标志文件+findings [effectiveness:N/A]）+档位 env TASK_PLANNER_EFFECTIVENESS_ENFORCE 默认 enforce
- **R3（手段）** check-complete.sh 接线段 EFFECTIVENESS GATE：插既有门控段后尾部 exit 汇合点前，体例照 RESEARCH-BUDGET RECEIPT GATE 段；SKIP 政策=mini/l0 档仅当无机制交付声明时整门 SKIP，含生效声明词命中者不 SKIP（防降档绕过）；存量计划 created_at 早于 2026-12-06 不追溯
- **R4（手段）** selftest scripts/selftest-effectiveness.sh：正例三要件齐/负例判例形态/负例纸面回放/豁免双锚/档位/mini 含声明不 SKIP 断言组，并注册 selftest-registry.tsv/.sh
- **R5（目标）** 判例回放与部署位实测：tmp/ 夹具判例形态 rc=1+合规形态 rc=0 双向回放记录落 findings；部署位薄壳抽跑+verify.sh 对账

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
| R1 | 手段 | 通用条款 Rule 133 起效证明门落地 skills/task-planner/references/critical-rules-part05.md，体例照 Rule 128-131（建制/分条 P0/判据命令/通用面三问/增补记录） | VC-1 |  |
| R2 | 手段 | 机器门 scripts/check-effectiveness.sh：扫描 plan-state 声明生效面（goals.verify/requirements.text/vcs.criterion+command+evidence 五列），三要件判据（生效声明/可回放命令/时点证据锚 [effectiveness:replay]）+不充分证据类检测（指针计数/文档结构完备/纸面推演/无破坏即生效 显式 FAIL）+生效声明开放词表（默认+项目侧可扩展）+豁免通道（双锚=标志文件+findings [effectiveness:N/A]）+档位 env TASK_PLANNER_EFFECTIVENESS_ENFORCE 默认 enforce | VC-2 |  |
| R3 | 手段 | check-complete.sh 接线段 EFFECTIVENESS GATE：插既有门控段后尾部 exit 汇合点前，体例照 RESEARCH-BUDGET RECEIPT GATE 段；SKIP 政策=mini/l0 档仅当无机制交付声明时整门 SKIP，含生效声明词命中者不 SKIP（防降档绕过）；存量计划 created_at 早于 2026-12-06 不追溯 | VC-2, VC-4 |  |
| R4 | 手段 | selftest scripts/selftest-effectiveness.sh：正例三要件齐/负例判例形态/负例纸面回放/豁免双锚/档位/mini 含声明不 SKIP 断言组，并注册 selftest-registry.tsv/.sh | VC-3 |  |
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
| P2 | complete |  |  | 实施（worktree 隔离） | 2026-12-05T23:34:17Z |  |
| P3 | complete |  |  | 验证与合并收尾 | 2026-12-05T23:55:08Z |  |
| P1 | complete |  |  | 规划与锁定 | 2026-12-05T23:24:03Z |  |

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
| VC-1 | Rule 133 条款在 critical-rules-part05.md 且分条 133.1-133.6 齐（合并前以 worktree 文件为验证对象，合并后随 master 生效）：开放词表/三要件/六类不充分证据/机器门判据/判例锚与通用面三问/增补记录；SPEC-1 通用性锚与 SPEC-3 分条锚同时满足 | test "$(grep -cE '^#### Rule 133' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/references/critical-rules-part05.md)" -eq 1 && test "$(grep -c 'sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/references/critical-rules-part05.md)" -ge 1 && test "$(grep -c '通用面' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/references/critical-rules-part05.md)" -ge 1 |  |
| VC-2 | 机器门 rc 行为四向：判例形态夹具（指针计数判据+纸面回放）rc=1 且输出点名不充分证据类；合规形态夹具 rc=0；豁免双锚齐 rc=0 缺一 rc=1；warn/off 档位 rc=0；SPEC-2 独立门不挂 F 通道 | ! bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-effectiveness.sh /mnt/data/dev/task-planner-skill/tmp/effectiveness-gate-fixtures/paper-gate >/dev/null 2>&1 && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-effectiveness.sh /mnt/data/dev/task-planner-skill/tmp/effectiveness-gate-fixtures/wired-gate >/dev/null 2>&1 |  |
| VC-3 | selftest-effectiveness.sh 全绿（正例/负例判例形态/豁免双锚/档位/mini 含声明不 SKIP 断言组）且 SPEC-4/SPEC-5 注册锚满足 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/run-selftests.sh --only effectiveness 2>&1 ｜ grep -qE 'FAIL=0' |  |
| VC-4 | 判例回放双向记录落 findings（[effectiveness:replay] 锚含消费面 path:line+双向结果）且 check-complete.sh 含 EFFECTIVENESS GATE 接线段 | grep -qF '[effectiveness:replay]' /mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206/findings.md && grep -q 'EFFECTIVENESS GATE' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-complete.sh |  |
| VC-5 | 部署位形态实测（薄壳位抽跑 rc 判定正确）+verify.sh 对账 0 fail+spec 契约面不变 | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh 2>&1 ｜ grep -qE '0 fail' |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | Rule 133 条款（critical-rules-part05.md 增补） | markdown 条款（体例照 Rule 128-131） | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | 机器门输出（check-effectiveness.sh stdout） | 行式门输出+退出码 | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | 判例回放夹具（tmp/effectiveness-gate-fixtures/） | 最小 plan-state.json 夹具目录 | VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · Rule 133 条款（critical-rules-part05.md 增补）
- **格式**：markdown 条款（体例照 Rule 128-131）
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

#### Rule 133 起效证明门（Effectiveness Proof Gate，P0，2026-12-06 task-effectiveness-gate-20261206；治理目标：根治「文档堆冒充实现——声明机制/门/规则已生效，运行时可执行面零消费，却声称完成任务」）分条：133.1 适用判据（生效声明词命中即适用，开放词表项目侧可扩展）133.2 三要件（运行时消费链/双向机器回放/声明源绑定触发点）133.3 不充分证据类（指针计数/文档结构完备/纸面推演/无破坏即生效）133.4 机器门判据命令 133.5 判例锚与通用面三问 133.6 增补记录

**可复用模板（占位符版）**：

#### Rule <N> <中文名>（<英文名>，P0，<日期> <task-id>；治理目标：根治「<缺陷形态>」）分条 <N>.1 适用判据/<N>.2 要件/<N>.3 不充分证据类/<N>.4 机器门/<N>.5 判例锚与通用面/<N>.6 增补记录，每分条带判据命令

### 示例 OE-2 · 机器门输出（check-effectiveness.sh stdout）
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
- **Status:** complete
- **Started:** 2026-12-05T23:34:17Z
- **Executor:** general-coder(sonnet-1)
- **R 锚定**：R1 条款+R2 机器门+R3 接线+R4 selftest（手段链，VC-1..VC-3）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] Rule 133 条款落地（worktree 内 critical-rules-part05.md 增补 Rule 133（133.1-133.6 按设计稿 §3）+critical-rules.md 索引行顺延） | general-coder(sonnet-1) | skills/task-planner/references/critical-rules-part05.md | VC-1 判据命令命中 | 15min | 2f/90l/15min | 无 | - | done |
| S4 | [P2] 机器门 check-effectiveness.sh（新建 check-effectiveness.sh（扫描五列+词表+replay 锚 resolve_pathline+豁免双锚+档位 env+legacy 截止+--only E1/E2+rc 0/1/2）） | general-coder(sonnet-1) | skills/task-planner/scripts/check-effectiveness.sh | VC-2 判据四向 rc 行为 | 15min | 2f/220l/15min 例外登记：门脚本主体体量超 100l 上限不可再拆 | 无 | - | done |
| S5 | [P2] 接线+selftest+示例实物（check-complete.sh EFFECTIVENESS GATE 接线段+selftest-effectiveness.sh 断言组+selftest-registry.tsv/.sh 注册行+examples/effectiveness/review.md 审查实物（C1-C5 实测输出回填）） | general-coder(sonnet-1) | skills/task-planner/scripts/check-complete.sh | VC-3 selftest 0 fail；VC-4 接线段在终验输出 | 15min | 3f/120l/15min 例外登记：selftest 断言组体量超限 | 无 | - | pending |

### Phase 3: 验证与合并收尾
- **Status:** complete
- **Started:** 2026-12-05T23:55:08Z
- **Executor:** 主进程（白名单①：终验簿记与部署对账属主进程单写面）
- **R 锚定**：R5 判例回放与部署位实测+VC-4/VC-5
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P3] 判例回放+部署位+合并收尾（fixtures 双夹具回放（判例形态 rc=1/合规 rc=0）+reservations 133 landed 行+run-selftests 回归+部署位 install 同步+verify.sh 对账+薄壳抽跑+lean-refine+check-complete 终验+合并 master+worktree 清理） | 主进程（白名单①：终验簿记与部署对账属主进程单写面） | plans/task-effectiveness-gate-20261206/verification.md | VC-4/VC-5 判据命令全过 | 15min | 2f/60l/15min | 无 | - | pending |

### Phase 1: 规划与锁定
- **Status:** complete
- **Started:** 2026-12-05T23:24:03Z
- **Executor:** 主进程（白名单①：设计稿消费与裁决属主进程单写面）、主进程（白名单①：计划锁定属主进程单写面）
- **R 锚定**：R5（目标）+VC-1..VC-5 全集对照用户原话 #1「必须纠正」
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 设计稿消费与裁决（消费 analysis-brainstormer 设计稿；主进程 Read 复核+按推荐项裁决五项待批并登记 D5） | 主进程（白名单①：设计稿消费与裁决属主进程单写面） | plans/task-effectiveness-gate-20261206/design/design-comparison.md | D5 在案含 sp-activate 标记 | 10min | 1f/30l/10min | 无 | - | done |
| S2 | [P1] 规划数据填充与 attest 锁定（plan-state 各段数据填充（requirements/vcs/goals/findings/decisions/resources 与 oe/spec 五处置）+reservation 133+git-baseline 三步+attest 锁定） | 主进程（白名单①：计划锁定属主进程单写面） | plans/task-effectiveness-gate-20261206/plan-state.json | attest-plan.sh rc=0 锁定行 | 15min | 2f/80l/15min | 无 | - | done |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 671770c246f7 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 80dbd09b41f7 |  |  |  |  |
| SRC-3 | skills/task-planner/references/critical-rules-part05.md | requirement | pending | 0bc26be048bb |  |  |  |  |
| SRC-4 | skills/task-planner/scripts/selftest-registry.sh | asset | pending | 7dfd08ff8776 |  |  |  |  |
| SRC-5 | skills/task-planner/scripts/selftest-registry.tsv | asset | pending | fce3916039ec |  |  |  |  |
| SRC-6 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-7 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-8 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-9 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-10 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-11 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-12 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-13 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-14 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-15 | plans/INDEX.md | agents-path | pending | 652e6560de08 |  |  |  |  |
| SRC-16 | plans/task-effectiveness-gate-20261206/findings.md | agents-path | pending | 1f157c094af6 |  |  |  |  |
| SRC-17 | plans/task-effectiveness-gate-20261206/knowledge-brief.md | agents-path | pending | 4049c5324f5f |  |  |  |  |
| SRC-18 | plans/task-effectiveness-gate-20261206/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-19 | plans/task-effectiveness-gate-20261206/plan-state.json | agents-path | pending | b5a8b53b5ce4 |  |  |  |  |
| SRC-20 | plans/task-effectiveness-gate-20261206/task_plan.md | agents-path | pending | 6cffbf5ae817 |  |  |  |  |
| SRC-21 | plans/task-effectiveness-gate-20261206/verification.md | agents-path | pending | 351850acdb3b |  |  |  |  |
| SRC-22 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-23 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-24 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-25 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 67a8b6a8532c |  |  |  |  |
| SRC-26 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-27 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-28 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-29 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 2beb8b5e79e1 |  |  |  |  |
| SRC-30 | skills/task-planner/references/critical-rules.md | agents-path | pending | 4ad4ff2ff086 |  |  |  |  |
| SRC-31 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-32 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-33 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:1 | 通用性铁律：机制零内容域写死+通用面三问自检，判定式 grep -c 通用面 skills/task-planner/references/critical-rules-part05.md 输出大于等于 1 且门词表零内容域词 | ae90f8878106 |  | grep -c 通用面 critical-rules-part05.md 输出 11 大于等于 1；grep -c 判例全称 sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04 输出 2 大于等于 1（合并后主仓实跑） | VC-1,VC-2,S0,S3,S4,S5 | PASS |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | 机制细节权威：门为独立 rc 判定不挂调研门 F 通道，判定式 bash skills/task-planner/scripts/check-effectiveness.sh 判例夹具 rc=1 且合规夹具 rc=0 | 97c282c9cf4b |  | 门独立成脚本不挂 F 通道；判例夹具 rc=1 且合规夹具 rc=0（VC-2 --run 实跑；部署位薄壳抽跑同 rc 形态） | VC-2,S4,S6 | PASS |
| SPEC-3 | skills/task-planner/references/critical-rules-part05.md | skills/task-planner/references/critical-rules-part05.md:217 | Rule 133 分条齐备：判定式 grep -cE 133.1 至 133.6 锚命中大于等于 6 且 grep -cE "^#### Rule 133" 输出 1 | 04e495d601d6 |  | grep -cE 133.1 至 133.6 锚=6 且 grep -cE 标题 Rule 133=1（合并后主仓实跑） | VC-1,S3 | PASS |
| SPEC-4 | skills/task-planner/scripts/selftest-registry.sh | skills/task-planner/scripts/selftest-registry.sh:1 | selftest 注册机制在位：判定式 grep -c effectiveness skills/task-planner/scripts/selftest-registry.tsv 输出大于等于 1 且 run-selftests --only effectiveness 可发现 | 7dfd08ff8776 |  | selftest-registry.tsv effectiveness 行在位（grep -c effectiveness=1 大于等于 1） | VC-3,S5 | PASS |
| SPEC-5 | skills/task-planner/scripts/selftest-registry.tsv | skills/task-planner/scripts/selftest-registry.tsv:1 | selftest 全绿可判定：判定式 bash skills/task-planner/scripts/run-selftests.sh --only effectiveness 输出含 0 fail 且 rc=0 | e4c50fd52941 |  | run-selftests --only effectiveness 输出 FAIL=0（17/17 实跑） | VC-3,S5,S6 | PASS |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 执行范围 | skills/task-planner/references/critical-rules-part05.md（Rule 133 增补）, skills/task-planner/references/critical-rules.md（索引行）, skills/task-planner/scripts/check-effectiveness.sh（新建）, skills/task-planner/scripts/check-complete.sh（接线段）, skills/task-planner/scripts/selftest-effectiveness.sh（新建）, skills/task-planner/scripts/selftest-registry.tsv/.sh（注册行）, examples/effectiveness/（审查实物）, plans/.rule-reservations.jsonl（133 reserved/landed）, plans/task-effectiveness-gate-20261206/（本计划目录）, tmp/effectiveness-gate-fixtures/（回放夹具） | 其他技能目录与卫星 skill 源码, 部署位直接改（走 install 链路）, 其他计划目录与并行任务文件（task-solution-card-gate-20261206 等）, 外部项目写操作（StoryLab 等判例项目只读）, spec/format-contracts.json（契约面不动） |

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
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206 |
| branch | wt/task-effectiveness-gate-20261206 |
| merge_back | merged(a7f50e57) |

## Decisions Made
| Decision | Rationale |
|---|---|
| 机制定位=起效证明门（Effectiveness Proof Gate）：凡交付物声明生效，完成前必须证明 运行时消费链+双向机器回放+声明源绑定触发点 三要件；指针计数/文档结构完备/纸面推演/「不破坏现有链路」四类单独出现=不充分证据 | 用户原话（user-session-log #1）「生成了一堆所谓的文档 实际 不在真正的创作过程起效，实际完全没有做到就提交结束任务 必须纠正」+判例证据链双向 grep 实证；锚=plans/task-effectiveness-gate-20261206/design/design-comparison.md:104 裁决行 |
| Rule 编号取 133 | plans/.rule-reservations.jsonl 实读显示 Rule 132 已被并行任务保留（见 reservations:133 行）；先例 128-131 同构 rule-clause-cascade 档；锚=plans/.rule-reservations.jsonl:126 |
| 判例只作判别载体，机制零创作域写死：生效声明词表/声明源/触发点全部开放（项目侧声明），换项目换内容类型成立 | AGENTS.md §2.6 通用性升级改造铁律+通用面三问（Rule 130.5/131.6 先例同构）；锚=plans/task-effectiveness-gate-20261206/design/design-comparison.md:155 |
| FAILOPEN 治理列停车场，本任务范围外 | R2 目标纪律做 A 不做 A+B；FAILOPEN 是完成门豁免策略缺陷，与起效证明正交，判例数据已存 findings F2 供后续任务取用；锚=plans/task-effectiveness-gate-20261206/findings.md:20 |
| 设计稿裁决（headless 审批上移回收）：采纳方案 A 独立门 check-effectiveness.sh 为主+B 条款配套（VC 须含消费判据文本增量），否决方案 C（塞 check-research-footing F8=双口径）；Rule 编号 133；默认档 enforce（env 可降）；mini/l0 含机制交付声明不 SKIP+存量 created_at 截止 2026-12-06；实现期 worktree 边界按设计稿。 [sp-activate:brainstorming] artifact=design/design-comparison.md | 设计稿 §2 选优裁决行+§7 五项按推荐项自主裁决并登记假设（宪法歧义门：无 G1-G4 命中）；主进程已 Read 复核设计稿全文 167 行；锚=plans/task-effectiveness-gate-20261206/design/design-comparison.md:104 |
| [in-repo-sufficient] 纯内仓机制任务声明：判例证据（StoryLab 判例计划与主树文件）、条款体例（Rule 128-131）、门接线体例（check-research-footing/check-complete）、selftest/registry/examples 体例全部取自本仓与判例仓库实文件；网络检索对本任务零增量 | Rule 130.3 出口：research[] WR1-3 均含可解析内仓锚（check-research-footing.sh:1/check-complete.sh:159/critical-rules-part05.md:217）；判例取证属用户点名判例的第一手核查（exempt 标志在案）；锚=plans/task-effectiveness-gate-20261206/design/design-comparison.md:1 |
| CR findings 裁决：B1/B2/M1/M2/M3/N2/N3 全修；M4 部分采纳=EFF_TERMS 仅补确定性词（门禁真源｜判据文档｜挂接），裸词门/机制/规范/判据不采纳（组合词判据下纯文档计划会误伤，133.1 组合语义已覆盖措辞逃逸的主形态）；N2 裁决=豁免缺口仅在 E1/E2 正证据双 PASS 时降 WARN（防拿 .exempt 冒充正证据），维持 | CR 报告 subagent-state/7-cr-review.md §3 修法建议逐条对照；修复后 selftest 27/27+对抗夹具（自指锚/无双向结果/④⑤⑥+fixture 字面/fixture 不存在/legacy 矛盾）全 FAIL；锚=plans/task-effectiveness-gate-20261206/subagent-state/8-cr-fix.md:1 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| vc-pass --run 连续失败（rc=1/2）而手工同命令 rc=0 | 3 | VC command 全部绝对路径化后通过 | VC 判据命令一律写绝对路径，禁相对路径依赖 cwd |
| 门 rc 误读为 0（FAIL 后仍报通过） | 2 | 改用 PIPESTATUS[0] 独立取被验命令 rc 后复验 | 验证命令 rc 一律 PIPESTATUS[0] 或脱离管道单跑 |

## 🔗 Chain 区块交接配置
| 字段 | 值 |
|---|---|
| chain_mode | subagent-first |
| blocks | S3+S4+S5 实现子代理（回执 subagent-state/2/3/5-coder*.md）+analysis-brainstormer 设计+drift-checker |
| handoffs | general-coder |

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
