<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-contract-writer-split-20261207

- task_id: `task-contract-writer-split-20261207`
- 时间: created_at=2026-12-06T18:01:32Z / updated_at=2026-12-06T20:00:06Z
template_type: general
template_ref: skills/task-planner/templates/json/task_plan.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐终验 B7「对齐核查」；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207


## 🎯 用户需求原文
- **R1（目标）** 19 条格式契约按写入主体分型（writer=render/data/agent-text 落 spec/format-contracts.json），render 型格式模型零手写，加载区块不再以 md 行级正反例教学
- **R2（手段）** data 型契约经 entry_check 在 planctl add/set 入口校验，拒收即报错内嵌 good 示例（格式学习下沉到报错点，替代加载期整表教学），通道通用不特判契约 id
- **R3（手段）** SPEC-INLINE 加载区块瘦身至 2000 字节以内：render 型契约不出行级正反例（聚合为一条 CLI 产出禁令+供值速查），agent-text 型契约保留正反例并可指针化到消费时机
- **R4（手段）** 防回归 selftest 三断言：writer 字段必填校验生效、SPEC-INLINE 无 render 型 md 行正反例、SU1 入口拒收且报错含 good 示例
- **R5（手段）** 全链对齐交付：spec-contract sync 两处嵌入段（源仓 SKILL.md+lib/install-stub.sh）一致，部署位经 install.sh 同步，verify.sh 0 fail，相关 selftest 全绿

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
| R1 | 目标 | 19 条格式契约按写入主体分型（writer=render/data/agent-text 落 spec/format-contracts.json），render 型格式模型零手写，加载区块不再以 md 行级正反例教学 | VC1, VC3 |  |
| R2 | 手段 | data 型契约经 entry_check 在 planctl add/set 入口校验，拒收即报错内嵌 good 示例（格式学习下沉到报错点，替代加载期整表教学），通道通用不特判契约 id | VC2 |  |
| R3 | 手段 | SPEC-INLINE 加载区块瘦身至 2000 字节以内：render 型契约不出行级正反例（聚合为一条 CLI 产出禁令+供值速查），agent-text 型契约保留正反例并可指针化到消费时机 | VC3 |  |
| R4 | 手段 | 防回归 selftest 三断言：writer 字段必填校验生效、SPEC-INLINE 无 render 型 md 行正反例、SU1 入口拒收且报错含 good 示例 | VC4 |  |
| R5 | 手段 | 全链对齐交付：spec-contract sync 两处嵌入段（源仓 SKILL.md+lib/install-stub.sh）一致，部署位经 install.sh 同步，verify.sh 0 fail，相关 selftest 全绿 | VC5 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | writer 分型+入口校验下沉+加载区块瘦身+防回归 selftest+部署对账全绿并合并清理 | [goal:G1] bash skills/task-planner/lib/verify.sh → 41 pass / 0 fail；bash skills/task-planner/scripts/check-complete.sh → PASS（终验门链 rc=0）；产物=master 合并 e6966da3（9 文件）+部署位 SKILL.md 1957B 形态实测+worktree 已清理 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 契约写入主体分型通用机制交付 | writer 分型+入口校验下沉+加载区块瘦身+防回归 selftest+部署对账全绿并合并清理 | selftest-contract-writer-split.sh 全 PASS 且 lib/verify.sh 0 fail 且 VC1-VC5 全 pass 且 worktree 合并清理完成 | S1, S2, S3, S4, S5 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC1 | 契约分型与 schema 同源扩展 | 2026-12-06T18:17:17Z |  |
| P2 | complete | S2, S3 | VC2, VC3 | 入口校验下沉与分流渲染瘦身 | 2026-12-06T18:24:18Z |  |
| P3 | complete | S4, S5 | VC4, VC5 | 防回归与部署对账收尾 | 2026-12-06T18:37:40Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC3 |
| R2 | VC2 |
| R3 | VC3 |
| R4 | VC4 |
| R5 | VC5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | format-contracts.json 全部契约含 writer 枚举（render/data/agent-text）且 spec-contract.py load_contracts 对缺 writer 或非法枚举 fail（schema 同源扩展）；SPEC-1/SPEC-2 must 处置对齐（applies=S1,S2,S3,S4） | cd <worktree> 后：jq 全量断言 format-contracts.json 每条契约 has(writer) 且 writer 属于 render/data/agent-text 三枚举（jq -e 两个 all 表达式），再加 python3 skills/task-planner/scripts/spec-contract.py check --root skills/task-planner 退出 0 |  |
| VC2 | planctl add s_units 喂 id=SU1 退出非 0 且报错含「S1」good 示例与契约 id；喂 id=S1 合法入库 rc=0（entry_check 通用通道，非 id 特判硬码） | python3 skills/task-planner/scripts/planctl.py add --plan-dir <tmp-plan-dir> --section s_units --json（SU1 拒收/S1 放行双对照回放：调用点双命中=planctl.py:917 cmd_add 接线+lib/planctl_entry_check.py:207 匹配出口，python3 实跑 SU1 rc=1 且报错含 s-unit-row+S1 示例、S1 rc=0；批回放=bash skills/task-planner/scripts/selftest-contract-writer-split.sh CW-01~13） | CW-09~13+tmp 实跑双对照+22/22 planctl 回归 |
| VC3 | sync 后源仓 SKILL.md SPEC-INLINE 区块 ≤2000 字节、不含 render 型契约行级正反例（grep -F "｜ S1 ｜ 实施" 零命中，ASCII 竖线）、含禁令行且 lib/install-stub.sh 嵌入段 sha 一致（CR-r1 m-5 修正：全角竖线恒真不可判别，改 ASCII）；合并统一后 check 5/5 含瘦身面附闸 | cd <worktree> 后：awk 提取 SPEC-INLINE 区块 wc -c 断言 ≤2000；grep -cF "｜ S1 ｜ 实施" 结果为 0；grep 禁令词「禁手写」命中；python3 skills/task-planner/scripts/spec-contract.py check --root skills/task-planner 退出 0 |  |
| VC4 | selftest-contract-writer-split.sh 退出 0：三断言（writer 缺失被 load_contracts 拒、SPEC-INLINE 瘦身面、SU1 入口拒收含示例）全 PASS | cd <worktree> 后：bash skills/task-planner/scripts/selftest-contract-writer-split.sh 退出 0 且输出无 FAIL 行 |  |
| VC5 | 部署对账：install.sh 同步后 TASK_PLANNER_ROOT 指向仓内 lib/verify.sh summary 0 fail，且 selftest-format-contract.sh PASS | TASK_PLANNER_ROOT 指向仓内 skills/task-planner 后：bash lib/verify.sh 退出 0 且 bash scripts/selftest-format-contract.sh 退出 0 |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | spec/format-contracts.json 契约条目新形态（writer 分型+entry_check 入口校验声明） | JSON 对象片段（pretty-print） | VC1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | planctl add/set 入口拒收报错样例（data 型契约，报错内嵌 good 示例） | stderr 单行文本 | VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | 瘦身后 SKILL.md 加载期格式契约区块（SPEC-INLINE 瘦身形态实物） | markdown 区块（render/sync 自 format-contracts.json writer 分型渲染） | VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · spec/format-contracts.json 契约条目新形态（writer 分型+entry_check 入口校验声明）
- **格式**：JSON 对象片段（pretty-print）
- **对应 VC**：VC1

**完整示例（可直接查看）**：

{"id":"s-unit-row","tier":"hard","writer":"值形态说明在下方 lesson 前：render=机器渲染产出，模型零手写；data=模型供值+入口校验；agent-text=真手写文本","scope":"task_plan.md 派发型 Phase S-unit 表数据行","requirement":"行首必须为 | S<纯数字> |（S 后紧跟纯数字，禁字母前缀/后缀/连字符）","pattern":"^\\|[:space:]]*S[0-9]+[[:space:]]*\\|","entry_check":{"section":"s_units","field":"id","pattern":"^S[0-9]+$","message":"s_units.id 须形如 S1（S 后紧跟纯数字），拒绝 SU1、S-1、S1a"},"good":"S1","bad":["SU1","S-1","S1a"],"enforced_by":["scripts/check-plan-dispatch.sh:269#S([0-9]+)"],"rule_anchor":"task-dispatch Rule 22.6/25.1","lesson":"task-v076 attest 拒锁判例；2026-12-05 用户判例 SU1 改 S1；2026-12-07 用户裁决 writer 分型+入口校验下沉"}

**可复用模板（占位符版）**：

{"id":"<契约id>","tier":"hard 或 advisory","writer":"render 或 data 或 agent-text","scope":"<契约范围>","requirement":"<格式要求>","pattern":"<门用正则>","entry_check":{"section":"<planctl分节名>","field":"<字段名>","pattern":"<入口正则>（writer=data 必填）","message":"<拒收提示含good示例>"},"good":"<正例值>","bad":["<反例值>"],"enforced_by":["<门脚本:行号#正则>"],"rule_anchor":"<规则锚>","lesson":"<判例>"}

### 示例 OE-2 · planctl add/set 入口拒收报错样例（data 型契约，报错内嵌 good 示例）
- **格式**：stderr 单行文本
- **对应 VC**：VC2

**完整示例（可直接查看）**：

[planctl] 入口校验拒绝写入: s_units.id=SU1 不匹配契约 s-unit-row 入口正则 ^S[0-9]+$ —— 正确形态示例: S1（S 后紧跟纯数字；render 型格式禁手写 md，修值请重发 planctl add）

**可复用模板（占位符版）**：

[planctl] 入口校验拒绝写入: <分节>.<字段>=<值> 不匹配契约 <契约id> 入口正则 <pattern> —— 正确形态示例: <good值>（<人读说明>）

### 示例 OE-3 · 瘦身后 SKILL.md 加载期格式契约区块（SPEC-INLINE 瘦身形态实物）
- **格式**：markdown 区块（render/sync 自 format-contracts.json writer 分型渲染）
- **对应 VC**：VC3

**完整示例（可直接查看）**：

### 加载期格式契约（P0 — 与机器门同源；CLI 产出固定格式，模型零手写）
- **禁令**：四文件格式全部由 planctl render 产出，禁手写 md；格式违规在 planctl add/set 入口即拒收，按报错内示例修值重发，禁手改派生视图。
- **供值速查（data 型契约，值级）**：S-unit id=S<纯数字>（拒 SU1/S-1/S1a）；执行体列非空非「-」；粒度三值 ≤2f/≤100l/≤15min（JSON 原生计划必填实值，超限须行内例外登记）；goal-id=G<纯数字> 从 G1 连续（拒 GU1/G-1/跳号）；Goal 验证方式列非空禁「检查没问题」类表述；VC 必须配非空 Verify command。
- **agent-text 契约（真手写文本，正反例保留）**：子代理回执块 8 字段（status/acceptance/files/evidence/checkpoint/findings_written/blockers/confidence）——派发时按 task-dispatch 派发书 SOP 执行；evidence/*.out 头 3 行内含 VC 编号+ISO8601 时间戳；sync-cleanup changes 段处置登记 resolved 或 keep 清单。
- **render 型契约**（S-unit 表行/Goal 表行/VC 条目/outcome 行/R-VC 映射/Handoff 表/template-lineage 头）格式由 render 与门保证，本区块不再陈列行级正反例；完整契约与门锚查 spec/format-contracts.json或 python3 scripts/spec-contract.py list。

**可复用模板（占位符版）**：

### 加载期格式契约（P0 — 与机器门同源；CLI 产出固定格式，模型零手写）
- **禁令**：<四文件禁手写一句+入口拒收修值指引>
- **供值速查（data 型契约，值级）**：<字段=值形态清单，值级示例>
- **agent-text 契约**：<真手写文本契约清单+消费时机指针>
- render 型契约格式由 render 与门保证，本区块不陈列行级正反例；完整契约查 <权威源路径> 或 <list 命令>

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 契约分型与 schema 同源扩展
- **Status:** complete
- **Started:** 2026-12-06T18:17:17Z
- **Executor:** general-coder
- **R 锚定**：R1（writer 分型落库+load_contracts 扩展=目标条目数据面兑现）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC1（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 契约分型落库：19 条逐条核验消费链写 writer+entry_check 字段，load_contracts 校验扩展 | general-coder | skills/task-planner/spec/format-contracts.json,skills/task-planner/scripts/spec-contract.py | VC1 通过 | 15min | 2f/95l/15min | 无 | - | pending |

### Phase 2: 入口校验下沉与分流渲染瘦身
- **Status:** complete
- **Started:** 2026-12-06T18:24:18Z
- **Executor:** general-coder
- **R 锚定**：R2,R3（入口校验下沉+分流渲染瘦身，报错点学习替代加载期整表教学）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC2（Phase 2 验证契约映射）
- [x] V-2.2: VC3（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] planctl 入口校验下沉：entry_check 通用通道接线 add/set，拒收报错内嵌 good 示例 | general-coder | skills/task-planner/scripts/planctl.py,skills/task-planner/scripts/lib/planctl_entry_check.py(新) | VC2 通过 | 15min | 2f/90l/15min | 无 | - | pending |
| S3 | [P2] 分流渲染与加载瘦身：spec-contract render/sync/check 按 writer 分型输出，SPEC-INLINE 瘦身落地两处嵌入段 | general-coder | skills/task-planner/scripts/spec-contract.py,skills/task-planner/SKILL.md(sync 产物) | VC3 通过 | 15min | 2f/90l/15min | 无 | - | pending |

### Phase 3: 防回归与部署对账收尾
- **Status:** complete
- **Started:** 2026-12-06T18:37:40Z
- **Executor:** general-coder、主进程（白名单③：计划簿记与收尾编排——部署对账/CR/合并/清理为唯一写入口编排动作）
- **R 锚定**：R4,R5（防回归 selftest 三断言+部署对账全链）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC4（Phase 3 验证契约映射）
- [x] V-3.2: VC5（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] 防回归 selftest：writer 必填+瘦身面+SU1 入口拒收三断言脚本与 registry 登记 | general-coder | skills/task-planner/scripts/selftest-contract-writer-split.sh(新),skills/task-planner/scripts/selftest-registry.tsv | VC4 通过 | 15min | 2f/85l/15min | 无 | - | pending |
| S5 | [P3] 部署对账与收尾：install 同步部署位+verify+相关 selftest 回归+CR+合并清理 | 主进程（白名单③：计划簿记与收尾编排——部署对账/CR/合并/清理为唯一写入口编排动作） | 无（部署对账与合并编排，证据落 progress） | VC5 通过且 worktree 合并清理完成 | 15min | 1f/30l/15min | 无 | - | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | /mnt/data/dev/task-planner-skill/AGENTS.md:2 | pending | 41da4f0c8c09 |  |  |  |  |
| SRC-2 | CLAUDE.md | /mnt/data/dev/task-planner-skill/CLAUDE.md:2 | pending | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | b7d9f855b3a3 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 5d60bbb7fc1d |  |  |  |  |
| SRC-13 | plans/task-contract-writer-split-20261207/findings.md | agents-path | pending | 46dffeabc4b1 |  |  |  |  |
| SRC-14 | plans/task-contract-writer-split-20261207/knowledge-brief.md | agents-path | pending | b93fd15e4daa |  |  |  |  |
| SRC-15 | plans/task-contract-writer-split-20261207/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-contract-writer-split-20261207/plan-state.json | agents-path | pending | ff2cabcb6f75 |  |  |  |  |
| SRC-17 | plans/task-contract-writer-split-20261207/task_plan.md | agents-path | pending | d156fec0ada5 |  |  |  |  |
| SRC-18 | plans/task-contract-writer-split-20261207/verification.md | agents-path | pending | 78fa417b8b79 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | f3246810eaaa |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 2beb8b5e79e1 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 0c309262c505 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | /mnt/data/dev/task-planner-skill/AGENTS.md:2 | 本计划消费 AGENTS.md §2 源码位置铁律与 §2.6 通用性铁律（通用机制载体不特化单案例）；机判=worktree 内 grep -F 「writer」 skills/task-planner/spec/format-contracts.json → rc=0，且瘦身区块 grep -cF 「SU1」=0；反向面=直改部署位或仅点状补丁即 FAIL | 41da4f0c8c09 |  | grep writer rc=0 | S0,S1,S2,S3,S4,S5 | PASS |
| SPEC-2 | CLAUDE.md | /mnt/data/dev/task-planner-skill/CLAUDE.md:2 | 本计划消费 CLAUDE.md 四文件 render 派生与 planctl 唯一写入口机制；机判=worktree 与主仓双跑 grep -F 「entry_check」 skills/task-planner/scripts/planctl.py → rc=0，且 spec-contract.py check → rc=0；反向面=绕过 planctl 手写派生视图即 FAIL | 97c282c9cf4b |  | grep entry_check planctl.py rc=0 | S0,S1,S2,S3,S4,S5 | PASS |

## 🔍 证据面清单
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚 | 状态 |
|---|---|---|---|---|
| availability | agent | test -s /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/7-critic.md && echo REACHABLE | rc=0;ts=2026-12-06T19:39:59Z;scope=session;out_sha=52d93bf417d1fa06;out_lines=1;hash_algo=sha256 | REACHABLE |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐终验 B7「对齐核查」；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207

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
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-contract-writer-split-20261207 |
| branch | wt/task-contract-writer-split-20261207 |
| merge_back | merged(e6966da) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P3 | writer 分型误判（真手写文本契约误标 render 致契约教学消失） | 3 | 2 | 2 | 12 | S1 逐条核验 enforced_by 消费链+主进程复核分型表；selftest 断言 agent-text 型契约仍出现在 SPEC-INLINE（VC4） |

## Decisions Made
| Decision | Rationale |
|---|---|
| 采纳全机制方案：writer 三型分型+entry_check 入口校验下沉+SPEC-INLINE 分流瘦身+防回归 selftest，演进 2026-12-05「契约 JSON 化+加载初期内联」裁决为分型分流形态 | 用户 2026-12-07 本轮 AskUserQuestion 拍板「全机制立项（Recommended）」（原话见 user-session-log #2）；根因证据锚=skills/task-planner/scripts/spec-contract.py:10（Why 注记：12-05 判例驱动，修法选择了让模型看见格式而非让 CLI 入口拦截格式）；诊断实测=19 条契约 enforced_by 全为事后门、planctl 入口 S[0-9] 零命中 |
| [template-select] general 兜底：本任务为 skill 内聚机制改造（契约分型/入口校验/渲染分流），项目级 .zcode/plan-templates 内容管线变体族（writing/storyboard/research 等）无适配场景；plans/ 类型分布近三月 skill 机制类任务均 general 兜底（task-slow-exec-fix/task-skillfix-audit/task-solution-card-gate） | 豁免依据=skills/task-planner/scripts/check-tier-consistency.sh:167（门只认 PLAN_FILE 内 [template-select] 行，decisions 渲染进 task_plan.md）；general 兜底属既有判例链；锚=skills/task-planner/scripts/check-tier-consistency.sh:167 |
| m-3 处置=登记口径不 retype：s-unit-input-files/s-unit-steps-count/mini-tier-conditions 维持 writer=render（约束面含供值列与档位声明，但 init/渲染链无对应 planctl 入口面；retype 将使加载区块体积震荡且 init 通道未接 entry_check） | CR-r1 m-3 两选项中取登记口径分支（critic 认可的替代项）；区块体积实测 1957B 余量 43B，retype 三条入 data 分区将逼近或突破 2000B 上限（R3/VC3 硬约束）；FMEA-1 同族隐患由本登记+终验披露承接；锚=skills/task-planner/scripts/spec-contract.py:78（WRITER_SECTIONS 体积约束面） |
| 终验簿记处置裁决：findings.md/计划目录 A 类簿记文件（compact-recovery/attestation/sidecar/drift 账本等）属 render 派生或会话私有机器簿记，按受管提交+fixed/authorized dispose 收口，不回滚不视作越界改动 | 判据=git-baseline.sh:620 volatile 白名单仅 spec 快照、:505 retained/fixed 需片段命中当前文件（派生视图头部时间戳刷新致片段失配）；授权锚机制=git-baseline.sh:511 authorized 只认 anchor-auth 固化快照防洗白；锚=skills/task-planner/scripts/git-baseline.sh:511 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| S1 派发 prompt 内联长文出现 5 次生成退化（混乱行），靠作废声明+文件权威（设计卡/计划文件）救回 | 1 | resolved | 指针化派发（载荷文件+短 prompt）——S2/S3/S4/CR 修复批全程执行零退化；判例已写入会话记忆 |
| git-baseline dispose 三态语义盲试被拒 9 次（volatile 白名单/retained 片段/authorized 锚定） | 9 | resolved | 先读门源码再操作；三态语义实测已沉淀（volatile=spec 快照白名单、fixed=片段须逐字命中当前文件+含删除原文、authorized=anchor-auth 锚定 D 号+原话） |
| 临时验证命令用 cmd｜tail 后取 $? 两次误读 rc（tail 退出码顶替真实 rc） | 2 | resolved | 无管道单命令取 rc 或前缀 set -o pipefail；S4 selftest 已按此风格写 |

## 🧭 指令理解迭代草稿（Rule 28.2.2 — 执行前方向对齐｜粗稿非定稿）
- **① 原始指令复述（锚）**：<逐字/等价复述，冲突以 user-session-log 原话为准>
- **② 模型理解（理解1）**：目标/对象/范围/约束/验收期望；**不做什么**：<排除项>
- **③ 思路与候选（思路2）**：推导与可选路径；**歧义门控**：`明确-按默认路径` / `歧义-待确认`（列 2-4 选项+推荐+理由）
- **④ 大体执行方向（思路3/4）**：阶段/步骤预判与验收口径（草稿，非计划外承诺；后续以计划/VC 为准）

## 🔒 不变量声明区（Rule 73.3 — 声明后改动须走 73.2 对齐三问）
| 三态 | 条目 | 来源锚 |
|---|---|---|
| 🔒 不变量 | <Goal/VC 表/用户需求原文 R 条目/风格与质量约束，逐条列> | <task_plan.md 对应章节锚> |
| 🔀 可变量 | <执行细节/工序排期/工具选型/S-unit 拆分> | - |
| 📈 学得量 | <执行期新事实/教训/锚点→findings.md/notepad-learnings.md；禁反向改写不变量> | findings.md |

## 🔒 规范基线（Spec-Baseline，Rule 51.15 — 含已确立硬约束时必填）
> 维度=开放标签，经 `.source-registry.tsv` 声明，机制零枚举（Rule 114.0）。
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <如 SPEC-DUR-01> | <如 单镜头时长 4-12s> | <弧规格:5 / skill:53> | <4s≤单镜≤12s；越界即FAIL，禁NOTE豁免> | <sha256 或 n/a(文本片段)> |
2026-11-24 task-session-regression-20261124：修改既有文件的任务，把必保事实以 `MK<n>` 登记在本表——四列对应：目标文件（`spec_id` 列写 `MK<n>` + 目标文件路径）/ 字面片段（`约束原文(verbatim)` 列写必保事实词原文）/ 真源锚（`来源锚(path:line)` 列写派发材料包或事实源出处）/ sha（`来源 sha256` 列写片段摘要或 n/a）；`双向判定式` 列写固定串查证式（如 `grep -cF` ≥1）。
确无可保事实时登记 `MK-NA` 并写明理由，格式：`MK-NA | 无既有事实需保（理由…） | n/a | none(固定串查证不适用) | n/a`；禁止留空。
MK 与 `MK-NA` 均在计划期登记并随 attest 锁定（Rule 51.15 基线锁定口径）。

## 📦 进度产出基线（Rule 111 进度产出防倒退）
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| <如 B-01 模板数量与结构> | <动工前可复核快照/证据锚> | <关键产出与指标> | <禁止删除/降级/替换项；净效果<0 禁止> | <已登记/已回填/none-justified> |
> 无候选时：在上表填一行 `none-justified | <理由> | n/a | n/a | 已登记`（禁止留空/静默省略）。

## 🧩 输出示例与格式契约（Rule 113 — 凡声明输出格式必给可直接查看的完整示例）
> **强制**：本计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown 表格 / CSV / 文件树 / API payload 等），必须在此给出至少 1 个完整可读示例 + 1 个同结构可复用模板，并映射至少 1 个已存在 VC。无格式交付物写 `none-justified（理由）`，禁留空。
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | article.json | JSON | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
### 示例 OE-1 · article.json
- **格式**：JSON
- **对应 VC**：VC-1
**完整示例（可直接查看；字段/层级/类型必须是真实交付物形态，禁省略号与 TBD）**：
```json
{
  "title": "示例标题",
  "count": 3,
  "tags": ["示例标签"]
}
```
**可复用模板（与示例同字段集、同层级，值用占位符；供执行期直接复制填写）**：
```json
{
  "title": "<TITLE>",
  "count": <INT>,
  "tags": ["<TAG_1>", "<TAG_2>"]
}
```
**示例模板（新任务从这里复制）**：上方 `json` 围栏可替换为 `yaml` / `markdown` / `text`；表格类交付物用 Markdown 表格并保留表头 + ≥1 行数据；文件树类用 `text` 围栏给出完整目录层级。填写纪律见 Rule 113.2 / 113.4。

## 🛡 双轮质检与同步完整性声明（Rule 103 — 计划期设计位，standard/full 必填，mini 豁免）
| 登记项 | 值 |
|---|---|
| 双轮质检适用面 | （派发型实质产出 S-unit 清单或「默认全适用」） |
| 豁免登记 | （逐 S-unit+豁免理由；无则写 none） |
| 多文件变更集预判 | （预判触发 103.6 核对清单的 Phase/S-unit；无则写 none） |

## 🎯 核心目标达成裁决（Rule 58.5 — 含目标型需求([目标]标注)的任务终验必填）
| 字段 | 值 |
|---|---|
| **目标型需求** | （R 行编号，如 R1/R3） |
| **裁决** | `solved` / `partial` / `not-solved`（三选一必填） |
| **解决证据锚** | （file#锚点/取证记录行；solved 必填） |
| **未解决面+原因** | （partial/not-solved 必填） |
| **已排除路径** | （not-solved 必填：试过什么+为何不行） |
| **下一步建议** | （not-solved 必填：可执行的下一步）（按 Rule 70：对象路径+看点+动作） |
> 纯手段型任务（用户只要动作/产物，无问题待解）可填 `n/a（纯手段型任务）`——须与需求区标注一致，禁裸豁免。

## 📋 变更标注表（Rule 74.3 — 修订方案必填，无表=无效方案）
任何对既有文件/条目的变更，制定方案时在此逐条登记；本表兼任验收清单（执行后逐行勾核，新增而产物缺失/增量而旧内容被改=FAIL）。用户新指令到达时先转标注行再动任何文件——先标注后执行。
| 编号 | 对象（文件+锚点） | 类型（新增·修改·删除·更新） | 吸收判定（增量·替代·删除） | 用户原话（逐字） | 依据（证据） | 执行动作 |
|---|---|---|---|---|---|---|
| CA-1 | <示例: 文件:锚点> | 新增 | 增量 | <用户原话> | <证据> | <执行动作> |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- [x] 规范/标准 · 已确认
- [x] 官方文档 · 已确认
- [x] 项目内部文档/知识库 · 已确认
- [x] 文献/论文 · 已确认
- [x] 图书/教程 · 已确认

## ⚠️ 核心问题定义（强制 - 任务开始前必须回答）
**核心问题**: [解决这个问题后，结果能交付吗？]
**核心问题判断**:
**如果无法回答核心问题，禁止开始任务！**
- [x] 核心问题解决后，产品/结果能交付吗？
- [x] 核心问题不解决，其他工作都白费吗？
- [x] 核心问题的解决方法是清晰的、可执行的？

## 🔍 调研需求与检索计划（Rule 75.1 — 计划期调研需求三态分析）
| S-unit/子目标 | 三态 | 检索关键词（≥2） | 检索渠道（63.2 四步链） | 预期产出形态 | 网络解难评估（R5） |
|---|---|---|---|---|---|
| <S-unit id> | LOCAL-ONLY / NET-RESEARCH / NET-DATA-DEPENDENT | <关键词1>、<关键词2> | WebSearch / Doc Search Agent / research-assistant / GitHub CLI / Forum Search Agent | <findings 小节 / 现成实现 / 媒体参考> | <是/否/不适用> |
> 三态判定：LOCAL-ONLY=本地数据可完全解决（纯机械/簿记/既定步骤）；NET-RESEARCH=需网络调研补充知识/方案/报错解法；NET-DATA-DEPENDENT=必须接入网络数据（实时信息/外部 API/媒体参考/现成实现）。无 NET-* 条目且无豁免声明=计划不完整（check-plan-dispatch 机器校验）。
| 通道层 | 入口/命令 | 失败纪律 | 证据锚 |
|---|---|---|---|
| 0 索引 | `bash <skill>/scripts/project-inventory.sh --root <root> [--check]` | 索引缺失/失败→记录后进声明源扫描 | `[inventory]` |
| 1 声明源扫描 | spec-scan / `.source-registry.tsv` 命中源 | 未命中/失败→进历史层 | `[source-scan]` |
| 2 历史 | plans 历史 / history-miner | 未命中/失败→进知识库层 | `[history]` |
| 3 知识库/corpus | 项目知识库/corpus 检索 | 未命中/失败→进外部层 | `[corpus]` |
| 4 外部 | plan-research-router / WebSearch 降级链 | 失败→换下一外部通道；五层穷尽才可声明受限 | `[external]` |
> Rule 115 通道接线（2026-11-26 task-research-channels-20261126）：调研第 0 步=project-inventory 索引；五层通道失败纪律=当轮换层+留证据，五层穷尽才可声明受限。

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

## 🔍 证据面清单（Rule 58.1 — 调研/分析/评估/归因类任务计划期必填）
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚（54.5 格式） | 状态 |
|---|---|---|---|---|
| ① 自身样本 | （自身内容/产品/数据） |  |  | ☐ |
| ② 对标样本（58.2 强制） | （竞品/同类成功案例/历史基线，≥1 个可指名） |  |  | ☐ |
| ③ 外部约束 | （平台规则/市场环境/算法机制） |  |  | ☐ |
> 归因类结论（为什么没流量/为什么不如人）在 ② 未完成第一手取证前禁止产出（58.2 无对标取证=无据结论）。
- [ ] ① 自身样本 · 状态
- [ ] ② 对标样本（58.2 强制） · 状态
- [ ] ③ 外部约束 · 状态

## Current Phase
Phase 1

## Next Step
[一句话下一步动作]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
| Phase | 命中工具面（40.1 六类） | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |
**workflow 编排判定（Rule 40.4）**: [命中 39.8 激活条件（独立并行 ≥3 S-unit 可 fan-out / 长链编排型 / 用户点名）→ 登记『CreateWorkflow 路由（39.8 条件命中）』并执行期按 39.8 三件套主动创建；未命中 → Rule 21.4 独立性守门调度（并行默认+声明制）]
**/goal 对齐（Rule 40.3）**: [本计划 Goal+VC 即 session goal 的证据源;如用户已用 /goal 锚定本任务,在执行范围或 Goal 段注明映射;/goal 为用户侧 harness 命令,技能层不可代调]

## 🛡 防倒退终检（交付/合并前强制）
| 检查项 | 判定方法（机器/可复核） | 证据锚 | 结果 |
|---|---|---|---|
| 既有能力未削弱 | 对照 📦 基线逐项：无未登记删除/降级/替换 | <grep/diff/路径锚> | <PASS/FAIL> |
| 模板解析兼容 | 模板/守卫解析与既有触点兼容（按任务触点验证） | <命令/输出锚> | <PASS/FAIL> |
| 净效果≥0 逐项对照 | 变更涉及既有产出时：消费方影响已登记且净效果≥0（对照 Rule 111.3） | <登记/证据锚> | <PASS/FAIL/不适用> |
| selftest 同集零增量 | 与动工前基线 FAIL 集对比无新增 FAIL | <baseline/final diff> | <PASS/FAIL> |
| 部署位无漂移 | 部署位与产物逐位对照无漂移（按任务部署机制实测） | <diff=0 清单/锚> | <PASS/FAIL/不适用> |
> 净效果判据（Rule 111）：既有产出的删除/降级/替换须登记消费方影响评估且**净效果≥0**，否则 `BLOCK`（禁止拆东墙补西墙，`[PROGRESS-REGRESSION]`）。

## 🔁 收尾回读梳理记录（Rule 84.14 — 迭代环留痕，交付前必填）
| 轮次 | 发现（偏移/遗漏/未利用知识） | 处置（修复动作+证据） |
|---|---|---|
| 1 |  |  |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown（SKILL.md/references/templates）中的历史旁注 / 过期注 / 残留物；**代码文件注释不在清理范围、受保护** | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释不进 Agent 上下文、便于后期理解，属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策（冲突分析 — 实现类默认首选 worktree）
| 字段 | 值 |
|---|---|
| `conflict_scan` | `safe` / `risk`（信号①-⑤ 摘要） |
| `isolation` | `worktree`（实现类默认首选） / `direct`（纯文档/调研或用户否决） |
| `worktree_path` | `<project-root>/tmp/worktrees/{{TASK_ID}}` 或 n/a(Rule 100:tmp/ 入 .gitignore) |
| `branch` | `wt/{{TASK_ID}}` 或 n/a |
| `merge_back` | `pending` / `merged(<commit>)` / n/a |
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/worktree-isolation.md`（决策矩阵/生命周期/合并回合约/反模式）。

## 📊 FMEA 预演（规划期 — v063 方法论引入，指针 {{TASK_PLANNER_ROOT}}/references/methodology.md §R2）
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作（RPN>100 必填，对齐 22.3 ①-⑤） |
|---|---|---|---|---|---|---|
| Phase 1 | （示例）依赖配置缺失 |  |  |  |  |  |
**填写规则**：RPN>100 的 Phase → 兜底动作列必填（写清走 22.3 哪一档：改派/拆细/降档/主进程接管/AskUserQuestion）；RPN≤100 可留空。本表是规划期预演，执行期实际失败仍走 Rule 22.3 完整兜底链，两者不互相替代。（AskUser/呈报按 Rule 70 四要素）

## 🔁 原生 Todo 同步（S1–S5 强制）
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|---|---|---|---|
| Phase 1 | ☐ |  |  |
| Phase 2 | ☐ |  |  |
| Phase 3 | ☐ |  |  |
| Phase 4 | ☐ |  |  |
| Phase 5 | ☐ |  |  |
**基线组 B1-B11（S1 建组必含，B1-B5 逐字保留；B6-B8 不动；2026-11-24 task-session-regression-20261124）**：
B1 修改后验证 / B2 Phase翻转校验 / B3 终验VC复验 / B4 收尾回读 / B5 Todo终态 / B6 引擎检测（OpenSpec/Superpowers）/ B7 对齐核查 / B8 worktree核验 / B9 任务开始前备份 / B10 修改后备份 / B11 Git差异分析与处置。
B9 基线快照：`bash <skill>/scripts/git-baseline.sh snapshot <plan-dir>`；B10 检查点：`bash <skill>/scripts/git-baseline.sh checkpoint <plan-dir> --label <id>`；B11 差异分析：`bash <skill>/scripts/git-baseline.sh diff <plan-dir>`。B9-B11 完成判据=sidecar 证据 `<plan-dir>/.git-baseline.json`，非 todo 勾选。
门禁：B6 未留痕不得声称按引擎推进；B8 未勾实现类不得直接改主树；B9 无基线证据=受管写入未完成；B10 无检查点=Phase 禁 complete；B11 unresolved>0=Phase 禁 complete 且禁出 outcome；缺失（含 B9-B11）=S3 当次重建。
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/todo-sync.md`（映射规则/工具选择/hook 响应协议/反模式）。
- [ ] Phase 1 · Todo 已建
- [ ] Phase 2 · Todo 已建
- [ ] Phase 3 · Todo 已建
- [ ] Phase 4 · Todo 已建
- [ ] Phase 5 · Todo 已建

## Key Questions
1. [Question to answer]
2. [Question to answer]

## Decisions Made
| Decision | Rationale |
|---|---|
|  |  |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
|  | 1 |  | → progress.md Error Log |

## Notes
- Update phase status as you progress: pending → in_progress → complete
- Re-read this plan before major decisions (attention manipulation)
- Log ALL errors - they help avoid repetition

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
|  |  |  |  |

## 📦 Batch Report（批量处理质量门控 — Rule 18.6,批量任务必填）
| 字段 | 值 |
|---|---|
| `total` | n/a（非批量任务或填写实际数量） |
| `success` | n/a（非批量任务或填写实际数量） |
| `failed` | n/a（非批量任务或填写实际数量） |
| `failure_rate` | n/a（非批量任务；批量时填实际比率，>5% → STOP;>20% → 熔断回滚） |
| `sampled_pass` | n/a（非批量任务；批量时填运行后抽 10% 结果） |
| `sampled_fail` | n/a（非批量任务；批量时填运行前抽 2 结果，>0 → 整批熔断） |
| `pre_check` | n/a（非批量任务；批量时填 Q1:否/Q2:有/Q3:能） |
| `rollback_point` | n/a（非批量任务；批量时填回滚点，为空 → 禁止批量） |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理执行 Phase 数 / 总 Phase 数 | / |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |
| 激活子代理数（Rule 96.5） | （Agent() 派发总次数） |
| 最大并行宽度（Rule 96.5） | （并行组数 / 最宽组宽,如 2 组 / 最宽 3） |
| 串行化例外理由（Rule 96.4） | （逐组一句话;无则写 none） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  | - / 0 / ☐ |
| 2 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
| 3 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
- [ ] 1 · 备注(rescue/retry/verify_done)
- [ ] 2 · 备注(rescue/retry/verify_done)
- [ ] 3 · 备注(rescue/retry/verify_done)

## 🔗 Chain 区块交接配置（可选）
### Chain 模式
| 字段 | 值 |
|---|---|
| **chain_mode** | `single` / `linked`（串行接力）/ `fan-out`（一对多派发） |
| **current_block** | Block 1 |
| **handoff_on_complete** | ✅ 是 / ❌ 否 |
### Block 1: [本块名称]（当前块）
| 字段 | 值 |
|---|---|
| **goal** | [本 block 独立目标] |
| **depends_on** | none |
| **passes_to** | Block 2: `[交接产物路径]` |
| **status** | in_progress / pending / complete |
### Block 2: [下游块名称]
| 字段 | 值 |
|---|---|
| **goal** | [下游 block 目标] |
| **depends_on** | Block 1 → `[交接产物路径]` |
| **passes_to** | Block 3: `[...]` |
| **status** | pending |
### 🔗 Handoff 追踪表
| Block | 状态 | 交接产物路径 | 验证命令 | 实际完成时间 |
|---|---|---|---|---|
| Block 1 | - | - | - | - |
| Block 2 | - | - | - | - |
---
