<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-analysis-delegation-20261203

- task_id: `task-analysis-delegation-20261203`
- 时间: created_at=2026-12-03T13:27:19Z / updated_at=2026-12-03T16:53:15Z
template_type: general
template_ref: /home/terry/.zcode/skills/task-planner/templates/json/task_plan.template.json
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ✅ 终态 COMPLETE；可结束回合


## 🎯 用户需求原文
- **R1（目标）** 用户原话：我发现当前项目的skill存在问题，希望使用 brainstorming 来分析和脑动，因为当前解决问题总是出错；zcode 支持子代理使用 skill，完全可以将分析调研提案拆入子代理执行
- **R2（目标）** 交付物=本仓技能体系通用机制（条款+可部署执行体+计划原生步骤+门/selftest+五位部署对账），非单次案情分析；禁单一任务特化
- **R3（手段）** 手段：Rule 126 + A1 内置步骤 + analysis-brainstormer 伴生体 + Read-escort 契约；零新 hook/新 config 键/新运行时门脚本
- **R4（手段）** 不改全局 brainstorming/skill-skill-tool 本体；不动其他在途计划未提交文件；部署到五位并逐位 verify 对账

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | SP/OS 实际激活（具体步骤） | [ ] | 必须实际调用 Superpowers 或 OpenSpec 具体步骤并记录 [sp-activate:<brainstorming｜writing-plans｜openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] artifact=<非空产物路径>（或 [os-activate:...]）；仅探测/N/A 不通过 |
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

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话：我发现当前项目的skill存在问题，希望使用 brainstorming 来分析和脑动，因为当前解决问题总是出错；zcode 支持子代理使用 skill，完全可以将分析调研提案拆入子代理执行 | VC1 |  |
| R2 | 目标 | 交付物=本仓技能体系通用机制（条款+可部署执行体+计划原生步骤+门/selftest+五位部署对账），非单次案情分析；禁单一任务特化 | VC2 |  |
| R3 | 手段 | 手段：Rule 126 + A1 内置步骤 + analysis-brainstormer 伴生体 + Read-escort 契约；零新 hook/新 config 键/新运行时门脚本 | VC3 |  |
| R4 | 手段 | 不改全局 brainstorming/skill-skill-tool 本体；不动其他在途计划未提交文件；部署到五位并逐位 verify 对账 | VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 把根因/方案/调研/提案/审查五类思考型工作默认派子代理，主进程只收结论；brainstorming 以 headless 契约在子代理中用 Read-escort 生效 | bash skills/task-planner/scripts/selftest-analysis-delegation.sh → PASS（12/12，FAIL 0，rc 0）；产物 skills/task-planner/companion/agents/analysis-brainstormer.md + plans/task-analysis-delegation-20261203/analysis-delegation.json | VC1, VC3 |
| G2 | 通用机制（条款+内置步骤+注册表+门/selftest）同步部署五位并逐位对账，不针对单一任务特化 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh → 41 pass / 0 fail；产物五位部署位 skills/task-planner/** 逐位对账 | VC2, VC4 |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 思考型工作委派机制 | 把根因/方案/调研/提案/审查五类思考型工作默认派子代理，主进程只收结论；brainstorming 以 headless 契约在子代理中用 Read-escort 生效 | bash skills/task-planner/scripts/selftest-analysis-delegation.sh（末行 PASS=12 FAIL=0 rc=0）+ dogfood 回读 | S1, S3 | complete |
| G2 | 通用机制五位部署 | 通用机制（条款+内置步骤+注册表+门/selftest）同步部署五位并逐位对账，不针对单一任务特化 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh（41 pass / 0 fail） | S4 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S2 | VC1, VC2 | 条款与门 | 2026-12-03T13:40:17Z |  |
| P2 | complete | S3 | VC3 | 执行体与自测 |  |  |
| P3 | complete | S4 | VC4 | 回归部署收口 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
| R2 | VC2 |
| R3 | VC3 |
| R4 | VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | Rule 126 条款落地：思考型工作默认派子代理 + Read-escort 契约 + headless brainstorming | grep -nF "Rule 126" skills/task-planner/references/critical-rules.md skills/task-planner/references/critical-rules-part05.md |  |
| VC2 | A1 内置步骤与门落地且存量 fail-open | grep -nF "A1" skills/task-planner/config/builtin-steps.tsv skills/task-planner/scripts/sync-todos.sh |  |
| VC3 | 新执行体与 selftest 通过（含负控制） | bash skills/task-planner/scripts/selftest-analysis-delegation.sh |  |
| VC4 | 五位部署对账 + 全量回归 FAIL 不增 + worktree 合并清理 | git worktree list ｜ grep -c task-analysis-delegation-20261203; TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| EX-A | analysis-delegation.json | JSON 数组，每条含 class/executor/skill/skill_read_path/first_action/mode/result_ref/status | VC2, VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX-B | headless brainstorming 子代理派发 prompt | 六段式文本（角色/背景/输入/模式/产出/禁止） | VC1, VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX-C | 审查命令与预期输出 | bash 命令 + 预期输出行 + 负控制 | VC3, VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 EX-A · analysis-delegation.json
- **格式**：JSON 数组，每条含 class/executor/skill/skill_read_path/first_action/mode/result_ref/status
- **对应 VC**：VC2, VC3

**完整示例（可直接查看）**：

[
  {
    "ts": "2026-12-03T13:05:00Z",
    "session": "sess_002f71fe",
    "task_id": "task-analysis-delegation-20261203",
    "class": "root-cause-analysis",
    "executor": "analysis-brainstormer",
    "skill": "brainstorming",
    "skill_read_path": "/home/terry/.zcode/skills/brainstorming/SKILL.md",
    "first_action": "Read(skill_read_path)",
    "mode": "headless",
    "input_ref": "plans/task-read-delegation-20261203/findings.md:9",
    "result_ref": "plans/task-analysis-delegation-20261203/analysis-brainstorm.md",
    "status": "accepted",
    "parent_consumed": "≤10行摘要 + 3 证据锚"
  }
]

**可复用模板（占位符版）**：

[
  {
    "ts": "<ISO8601>",
    "session": "<会话ID>",
    "task_id": "<task-*>",
    "class": "<root-cause-analysis|research|proposal|review>",
    "executor": "<agent-type>",
    "skill": "<skill-name|none>",
    "skill_read_path": "<SKILL.md 绝对路径|none>",
    "first_action": "Read(skill_read_path)",
    "mode": "headless|interactive",
    "input_ref": "<路径:行号>",
    "result_ref": "<产出路径>",
    "status": "<accepted|rejected>",
    "parent_consumed": "<≤10行摘要+证据锚>"
  }
]

### 示例 EX-B · headless brainstorming 子代理派发 prompt
- **格式**：六段式文本（角色/背景/输入/模式/产出/禁止）
- **对应 VC**：VC1, VC3

**完整示例（可直接查看）**：

【角色】分析执行体（analysis-brainstormer），首动作 Read /home/terry/.zcode/skills/brainstorming/SKILL.md 对齐方法论。
【背景】仓库 /mnt/data/dev/task-planner-skill；用户原话逐字："当前解决问题总是出错…分析调研提案拆入子代理"。
【输入】plans/task-read-delegation-20261203/findings.md:9 + Rule 13/96/104 无运行时分析门的证据表。
【模式】headless：一次产出 2-3 方案+权衡+推荐+反例，禁止中途提问；用户审批门由父进程承担。
【产出】<plan-dir>/analysis-brainstorm.md（方案表/根因链/推荐/反例）+ ≤10 行回执。
【禁止】不改文件、不调用实现技能、不代替用户拍板。

**可复用模板（占位符版）**：

【角色】<执行体名>，首动作 Read <SKILL.md 绝对路径> 对齐方法论。
【背景】<仓库绝对路径>；用户原话逐字："<逐字引用>"。
【输入】<证据路径:行号> + <现有机制证据摘要>。
【模式】headless：一次产出 2-3 方案+权衡+推荐+反例，禁止中途提问；用户审批门由父进程承担。
【产出】<plan-dir>/<分析产物>.md + ≤10 行回执。
【禁止】不改文件、不调用实现技能、不代替用户拍板。

### 示例 EX-C · 审查命令与预期输出
- **格式**：bash 命令 + 预期输出行 + 负控制
- **对应 VC**：VC3, VC4

**完整示例（可直接查看）**：

python3 -m json.tool plans/task-analysis-delegation-20261203/analysis-delegation.json >/dev/null
# 预期 rc=0
grep -nF '"skill_read_path"' plans/task-analysis-delegation-20261203/analysis-delegation.json
# 预期命中填充行
bash skills/task-planner/scripts/selftest-analysis-delegation.sh
# 预期末行：Total: 12 PASS=12 FAIL=0，rc=0
# 负控制：删掉填充行的 skill_read_path 后同命令 → AD-xx FAIL，rc=1

**可复用模板（占位符版）**：

python3 -m json.tool <plan-dir>/analysis-delegation.json >/dev/null          # rc=0
grep -nF '"skill_read_path"' <plan-dir>/analysis-delegation.json                # 命中
bash skills/task-planner/scripts/selftest-analysis-delegation.sh                # Total: 12 PASS=12 FAIL=0
# 负控制：删 skill_read_path → AD-xx FAIL rc=1

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 条款与门
- **Status:** complete
- **Started:** 2026-12-03T13:40:17Z
- **Executor:** general-coder
- **R 锚定**：R1/R3（条款与路由登记）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC1（Phase 1 验证契约映射）
- [x] V-1.2: VC2（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 条款与路由登记（原6文件单元，已按子任务分派执行）（追加Rule126六子条+索引1-126（子任务S1实际含注册表/矩阵/示例，分次交付）） | general-coder | critical-rules-part05.md,critical-rules.md | grep -F Rule 126 三处命中 | 15min | 2f/95l/15min | 无 | - [parallel-group:serial] | pending |
| S2 | [P1] A1内置步骤与门（TSV加A1行;final分支加need(A1)且无A1即跳过） | general-coder | builtin-steps.tsv,sync-todos.sh | bash -n + 存量旧计划 --check final 不新增FAIL | 15min | 2f/60l/15min | 无 | - [parallel-group:serial] | pending |

### Phase 2: 执行体与自测
- **Status:** complete
- **Started:** 
- **Executor:** general-coder
- **R 锚定**：R3（执行体与自测）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC3（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] 新执行体与selftest（新建headless执行体+12断言selftest含负例） | general-coder | analysis-brainstormer.md,selftest-analysis-delegation.sh | 末行 PASS=12 FAIL=0 rc=0 | 15min | 2f/95l/15min | 无 | - [parallel-group:serial] | pending |

### Phase 3: 回归部署收口
- **Status:** complete
- **Started:** 
- **Executor:** executor
- **R 锚定**：R2/R4（回归部署收口）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] 回归部署收口（run-selftests;dogfood;install五位;verify对账） | executor | install.sh,verify.sh | FAIL集合不增;verify 0 fail;worktree合并清理 | 15min | 2f/95l/15min | 无 | - [parallel-group:serial] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 23db5f523c97 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 98fa7516b74c |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 6551520472a6 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 599db169aeeb |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 24f30031e19d |  |  |  |  |
| SRC-13 | plans/task-analysis-delegation-20261203/findings.md | agents-path | pending | 9be4ce3a4328 |  |  |  |  |
| SRC-14 | plans/task-analysis-delegation-20261203/knowledge-brief.md | agents-path | pending | 4a7841556f6b |  |  |  |  |
| SRC-15 | plans/task-analysis-delegation-20261203/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-analysis-delegation-20261203/plan-state.json | agents-path | pending | 8efd3ac6ef4e |  |  |  |  |
| SRC-17 | plans/task-analysis-delegation-20261203/task_plan.md | agents-path | pending | 65aa871f73a9 |  |  |  |  |
| SRC-18 | plans/task-analysis-delegation-20261203/verification.md | agents-path | pending | ec5bb06aafa2 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 887507e65c9f |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 7296f5184eb3 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | bf662f3ac660 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 5da330bdbbed |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | 产品就是 `skills/` 目录里的这一组 Skill 包 | AGENTS.md:7 | grep -qF "skills/" AGENTS.md = true（源码位置唯一权威源存在性判定） | 23db5f523c97 | logic | grep -qF "skills/" AGENTS.md | S0,S1,S2,S3,S4 | PASS |
| NA-1 | CLAUDE.md 本轮无新增规范条款；通用机制约束全部落在本仓 critical-rules/AGENTS.md，故不提升为本计划 SPEC（收口期补登记） | CLAUDE.md:1 |  |  |  |  |  | N/A |

## 🔍 证据面清单
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚 | 状态 |
|---|---|---|---|---|
| availability | brainstorming 技能在本会话可调用并产出三方案权衡 | Skill(brainstorming) 实际调用 + Read 产物 | plans/task-analysis-delegation-20261203/analysis-brainstorm.md:8-16 | pass |
| availability | master 从 187aed58 前进到 2a725d84 且改动 planctl.py | git log --oneline -3 + git diff --stat 187aed58 HEAD | skills/task-planner/scripts/planctl.py:1658 | pass |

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
| conflict_scan | resolved: selftest-registry.tsv 两侧同位置追加，保留两行 |
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-analysis-delegation-20261203 |
| branch | wt/task-analysis-delegation-20261203 |
| merge_back | merged(9e1e51e3) 2026-12-03 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 用户裁决：交付物=改造本仓技能体系通用机制；同步部署到全部工具位（含保护区） | 用户 AskUserQuestion 两次明确选择；逐字原话见 plans/task-analysis-delegation-20261203/user-session-log.md:45-60 (#1/#2)，构成 R4/R5 授权显式来源 |
| 方案 B：条款+计划原生 A1+可部署伴生体，复用既有门；否 A 纯条款/否 C 独立 satellite skill | brainstorming 三方案权衡见 plans/task-analysis-delegation-20261203/analysis-brainstorm.md:8-16（方案 A 推荐+反例）；B 唯一满足机制进条款/门复用/五位实测 |
| 默认 Read-escort，不依赖子代理直调 Skill() | 只读探针实测：Skill() 报 Skill name is ambiguous for subagent，Read(SKILL.md) 成功；证据 plans/task-analysis-delegation-20261203/findings.md:22 (E3)；仓内先例 skills/task-dispatch/references/critical-rules-dispatch-part04.md:11 |
| [intent-switch] 从 task-gate-systemic-fix-20261203 切换；旧计划 P5 挂起并登记断点 | 旧计划 Goal=门控 15 缺陷修复（plans/task-gate-systemic-fix-20261203/task_plan.md:17-21），与本任务无交集；断点登记见同计划 decisions D-INTENT-SWITCH-20261203-002 |
| 实际部署顺序调整为：worktree 回归提交 → 合并 master → 从主仓 canonical 执行五位部署 | install.sh --dry-run 显示注册 hook 根路径；从将删除的 worktree 部署会致 hook 悬空，故从主仓部署。锚：skills/task-planner/install.sh:308 |
| [sp-activate:brainstorming] artifact=plans/task-analysis-delegation-20261203/analysis-brainstorm.md | Planning 阶段实际 Skill(brainstorming) 调用产出三方案权衡；第一手证据 [ev:EV-BRAINSTORM-ACT] |
| 合并前先把前进的 master(2a725d84) 并入 worktree 并解冲突，复验后再 --no-ff 合并回 master | master 被其他会话推进且改 planctl.py（+66 行）；与本任务同文件。第一手证据 [ev:EV-MASTER-AHEAD] |
| plan-tier 夹具补 A1 标记 + SKILL.md 纪元字面 1-125→1-126；R121-11 改动态纪元断言（不降门） | PT-19/28/31/32 因夹具缺标记 FAIL；R121-11 写死旧纪元须动态化；负控制实跑证明门有效。锚：skills/task-planner/scripts/selftest-plan-tier.sh:259 与 skills/task-planner/scripts/selftest-rule-121-karpathy.sh:210 |
| [template-select] 项目级模板 .zcode/plan-templates 存在；本任务为跨技能通用机制升级（条款+内置步骤+伴生体+门/selftest+五位部署对账），template_type=general 覆盖多面，非单一专用模板场景（收口期补登记） | 用户裁决交付物=通用机制改造；逐字原话锚 plans/task-analysis-delegation-20261203/user-session-log.md:45-60（AskUserQuestion #1/#2） |
| [spec-baseline] SPEC-1 绑定 AGENTS.md:7 源码位置权威源，约束 S0-S4 均只改 skills/ 源码；SRC-2/CLAUDE.md 登记 NA-1 理由 | Rule 51.15 规范消费门 C4/C8：must 候选逐条处置 + 执行体绑定；来源锚 AGENTS.md:7；sha256 前 12 位=23db5f523c97（收口期补登记） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 改动后全量回归新增 selftest-self-resolution FAIL（SR-12 registry 行数 150≠151）；根因=新增 selftest-analysis-delegation.sh 未登记 selftest-registry.tsv（S3 误判 run-selftests 自动枚举=无需登记） | 1 | 在 selftest-registry.tsv 末尾按 4 列格式补登新脚本；主进程复跑 selftest-self-resolution.sh 13/13 PASS rc=0，awk NF!=4 无输出 | 新增 selftest-*.sh 必须同步 selftest-registry.tsv；回归判据含 SR-12 |
| 改动后全量回归 FAIL=14 vs 基线 6 | 1 | 8 项定级完成：4 项 B（注册表补登修复）；3 项 A 已修并独立复验全绿（lean-refine 20/20、karpathy 17/17、todo-plan 48/48）；plan-tier 4 FAIL 因夹具缺 A1 标记，已派子代理补夹具数据（不放松门） | 新增 Rule/内置步骤必须同步 plan-constants 纪元、索引头断言、builtin 步数断言、registry 行数、依赖门夹具的 A1 标记 |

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
- [ ] 规范/标准 · 已确认
- [ ] 官方文档 · 已确认
- [ ] 项目内部文档/知识库 · 已确认
- [ ] 文献/论文 · 已确认
- [ ] 图书/教程 · 已确认

## ⚠️ 核心问题定义（强制 - 任务开始前必须回答）
**核心问题**: [解决这个问题后，结果能交付吗？]
**核心问题判断**:
**如果无法回答核心问题，禁止开始任务！**
- [ ] 核心问题解决后，产品/结果能交付吗？
- [ ] 核心问题不解决，其他工作都白费吗？
- [ ] 核心问题的解决方法是清晰的、可执行的？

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
