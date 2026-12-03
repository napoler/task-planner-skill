<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-research-sweep-20261201

- task_id: `task-research-sweep-20261201`
- 时间: created_at=2026-12-01T14:58:15Z / updated_at=2026-12-01T19:15:56Z
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/research-channels/**,skills/task-planner/**,skills/task-discipline/**,skills/verification-gate/**,skills/plan-history-recall/**,plans/task-research-sweep-20261201/**,tmp/worktrees/task-research-sweep-20261201/** exclude=AGENTS.md,~/.zcode/**,projects/**,trash/**

## 🎯 用户需求原文
- **R1（目标）** 禁止以目标文件/产出物当前不存在为由中止调研或声称任务不可达；必须先做 Git 历史取证并留下结构化证据
- **R2（目标）** 网络允许时调研至少一半走网络（以 research[] 条目中 net/http 来源占比≥50% 为可判口径）；本地参考语料必须实际消费（台账+引用阈值）；Git/浏览器/find 等调研工具必须显式评估
- **R3（目标）** 为调研技能提供一键检索兜底工具：给关键词即自动跑本地/历史/网络三渠道并回收结构化结果；调研技能内必须再强调方法论，防上下文冲散

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 禁止以目标文件/产出物当前不存在为由中止调研或声称任务不可达；必须先做 Git 历史取证并留下结构化证据 |  |  |
| R2 | 目标 | 网络允许时调研至少一半走网络（以 research[] 条目中 net/http 来源占比≥50% 为可判口径）；本地参考语料必须实际消费（台账+引用阈值）；Git/浏览器/find 等调研工具必须显式评估 |  |  |
| R3 | 目标 | 为调研技能提供一键检索兜底工具：给关键词即自动跑本地/历史/网络三渠道并回收结构化结果；调研技能内必须再强调方法论，防上下文冲散 |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 让资料不可得≠任务不可达：历史/网络/本地语料三渠道必须被尝试并留可机读证据，且提供一键编排器降低执行门槛 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 让资料不可得≠任务不可达：历史/网络/本地语料三渠道必须被尝试并留可机读证据，且提供一键编排器降低执行门槛 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P8 | complete |  |  | 回归对账与合并 | 2026-12-01T15:47:02Z |  |
| P1 | complete |  |  | 环境与夹具(worktree/夹具仓) | 2026-12-01T15:46:51Z |  |
| P2 | complete |  |  | 一键兜底 sweep 工具 | 2026-12-01T15:46:53Z |  |
| P3 | complete |  |  | 方法论层 L4.5+执行期强化 | 2026-12-01T15:46:54Z |  |
| P4 | complete |  |  | 纪律层 97.8.8/97.9.4-97.9.6 | 2026-12-01T15:46:56Z |  |
| P5 | complete |  |  | 机器门 A9/F4/F5/F6 | 2026-12-01T15:46:58Z |  |
| P6 | complete |  |  | 关联面四点对齐 | 2026-12-01T15:46:59Z |  |
| P7 | complete |  |  | selftest 与注册表 | 2026-12-01T15:47:01Z |  |
| P9 | complete |  |  | 优化：F4 数据量硬门+时间校验 / F5 覆盖率口径 | 2026-12-01T16:55:50Z |  |
| P10 | in_progress |  |  | 执行形态子代理化：brief/out + SKILL 强制段 | 2026-12-01T18:25:19Z |  |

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
| VC-1 | sweep 工具四层编排与判例复演（local=0/history≥3/网络 unconfigured 显式） | bash skills/task-planner/scripts/selftest-research-sweep.sh | selftest-research-sweep.sh: 8 PASS 0 FAIL (SW-02 local=0/history=9) |
| VC-2 | A9/F4/F5/F6 判别性（推诿必拦/取证放行/防误伤/阈值/规格面豁免） | bash skills/task-planner/scripts/selftest-research-sufficiency.sh | selftest-research-sufficiency.sh: 14 PASS 0 FAIL |
| VC-3 | 条款锚与双源一致（97.8.8/97.9.4-6 与 research-channels L4.5 同步） | bash skills/task-planner/scripts/selftest-anti-deferral.sh | selftest-anti-deferral.sh: 16 PASS 0 FAIL (AD-14/15/16) |
| VC-4 | 全量 selftest 回归零新增 FAIL（对照 master 基线） | bash skills/task-planner/scripts/run-selftests.sh --fresh | run-selftests.sh --fresh: Total 135 PASS=135 FAIL=0 |
| VC-5 | 判例复演实物：删除后推诿被 A9 拦、取证后放行（真实 stdout） | bash skills/task-planner/scripts/selftest-research-sufficiency.sh ｜ grep -E "AS-01｜AS-02" | AS-01 FAIL→AS-02 PASS 判例复演 |
| VC-6 | F4 以数据量(字节)硬门+时间偏差>20pp WARN；sidecar 缺失回退条目计数 | bash skills/task-planner/scripts/selftest-research-sufficiency.sh | AS-16 数据量 80/100 PASS(条目 1/4)；AS-17 数据量 10/100 FAIL(条目 3/4) |
| VC-7 | F5 以去重语料种类覆盖率判定；同一本重复引用不得凑数 | bash skills/task-planner/scripts/selftest-research-sufficiency.sh | AS-15 同一语料重复引 10 次 → FAIL F5；AS-08 10 种不同语料 → PASS |
| VC-8 | sweep --brief 输出 ≤10 行且含四层摘要；--out 落全量 | bash skills/task-planner/scripts/selftest-research-sweep.sh | SW-10: brief=7 行四层齐无 META；--out 含 4 条 META |
| VC-9 | 调研技能含子代理执行形态强制段（模板+回收契约），双源锚一致 | bash skills/task-planner/scripts/selftest-anti-deferral.sh | AD-17 PASS（SKILL §执行形态 + 条款执行形态/子代理/--brief）；anti-deferral 17/17 |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 8: 回归对账与合并
- **Status:** complete
- **Started:** 2026-12-01T15:47:02Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 1: 环境与夹具(worktree/夹具仓)
- **Status:** complete
- **Started:** 2026-12-01T15:46:51Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 2: 一键兜底 sweep 工具
- **Status:** complete
- **Started:** 2026-12-01T15:46:53Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 3: 方法论层 L4.5+执行期强化
- **Status:** complete
- **Started:** 2026-12-01T15:46:54Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 4: 纪律层 97.8.8/97.9.4-97.9.6
- **Status:** complete
- **Started:** 2026-12-01T15:46:56Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 5: 机器门 A9/F4/F5/F6
- **Status:** complete
- **Started:** 2026-12-01T15:46:58Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 6: 关联面四点对齐
- **Status:** complete
- **Started:** 2026-12-01T15:46:59Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 7: selftest 与注册表
- **Status:** complete
- **Started:** 2026-12-01T15:47:01Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 9: 优化：F4 数据量硬门+时间校验 / F5 覆盖率口径
- **Status:** complete
- **Started:** 2026-12-01T16:55:50Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 10: 执行形态子代理化：brief/out + SKILL 强制段
- **Status:** in_progress
- **Started:** 2026-12-01T18:25:19Z
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/research-channels/**, skills/task-planner/**, skills/task-discipline/**, skills/verification-gate/**, skills/plan-history-recall/**, plans/task-research-sweep-20261201/**, tmp/worktrees/task-research-sweep-20261201/** | AGENTS.md, ~/.zcode/**, projects/**, trash/** | plan+user | 2026-12-01T15:33:53Z |

## Current Phase
Phase 10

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
| [tier-upgrade] 运行 30 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | 用户 2026-11-24/25 裁决：软阈值15min须联合步骤门(phase complete/findings/delegations) 或 硬阈值45min兜底，零主观判断 |
| 采纳独立审查全部 P1 与 P2：git 失败不得伪造 verified 证据；emit 失败可见并影响 rc；A9 逐 token 覆盖；F4 校验探针形状；F5 小语料阈值可满足；A9 窗口级+绝对路径；sweep 去重/控制符/信任提示 | 审查证据成立且均为可触发缺陷；选择实现对齐规则（拒收窄规则迁就实现） |
| F4 采用数据量(字节)硬门 + 时间占比一致性校验(>20pp WARN)；F5 改为语料文件去重覆盖率 | 时间自报可造假；字节由 sweep 机器实测。去重覆盖防同一语料重复引用凑数（用户 2026-12-02 裁决） |
| 不新增专用子代理定义，改为「调研技能强制子代理执行形态 + sweep --brief/--out」；子代理复用 Explore/general-researcher | 新增 agent 类型需新会话才可见且会触发 agent-coverage 行数/实体断言；模板+契约即时生效、零注册成本 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
|  | 0 | 整组重定向到 JSON_OUT |  |
|  | 0 | 生成唯一 id 并保留错误可见性 |  |
|  | 0 | 新增规格面小节豁免 + AS-10 断言 |  |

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
