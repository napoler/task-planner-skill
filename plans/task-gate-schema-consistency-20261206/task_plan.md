<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-gate-schema-consistency-20261206

- task_id: `task-gate-schema-consistency-20261206`
- 时间: created_at=2026-12-06T04:17:58Z / updated_at=2026-12-06T05:14:48Z
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: followup-of:task-gate-schema-consistency-20261206
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐终验 B7「对齐核查」；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-gate-schema-consistency-20261206


## 🎯 用户需求原文
- **R1（手段）** planctl 正规通道可写 research[].note：schemas/plan-state.schema.json research_item.properties + planctl_gates.py research 分支 known + planctl.py SECTION_DEFAULTS 三面同步加 note（可选字段，required 不变 id/claim/source），F7 门引导的字段不再被拒
- **R2（手段）** 通用对账门 check-gate-schema-consistency.sh：静态扫描 check-*.sh（含 lib/）读 plan-state sections 的字段访问（.get(X)/[X]），对账 plan-state.schema.json 声明面；门读字段未声明=FAIL(enforce)/WARN(warn)，防 F7×note 同型矛盾复发
- **R3（手段）** 存量处置：全仓 plans/*/plan-state.json schema 外字段清点回执 + check-complete FAILOPEN waiver 对账登记（decisions 留痕披露 authorized=False 存量）

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | 设计通道实际激活（SP/OS/plan-mode） | [ ] | 必须实际走任一已登记设计通道并记录激活标记 + 非空 artifact：[sp-activate:<brainstorming｜writing-plans>] / [os-activate:<openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] / [plan-mode] 或 [plan-mode:<步骤>]（含 approved/ExitPlanMode）/ [plan-activate:plan-mode]；唯一事实源=scripts/lib/design_channels.py；仅探测/N/A 不通过 |
| B8 | worktree核验或EXEMPT声明 | [ ] | 实现类需worktree；明确豁免写EXEMPT |
| B9 | Git基线快照（首次写入前） | [ ] | B9证据读.git-baseline.json |
| B12 | SP/OS 技能承接收据（技能->产物） | [x] | 必须实际调用 SP/OS 具体步骤并记录 [sp-os-receipt] <skill> -> <artifact>（含 -> 或 →，产物非空）；裸探针可达/SP/OS:N/A 不通过 |
| B13 | Spec路由命中终判 | [x] | 命中路由须有route-receipts.jsonl末行 |
| B14 | 根因/风险线索包或N/A | [x] | 修复类PASS+后续任务；非修复类N/A+理由 |
| B19 | 规范基线扫描 | [ ] | spec-scan/.spec-baseline侧车 |

### 每个 Phase（开工→翻转）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| R1 | 开工前回顾本Phase服务哪条原话 | [ ] | 重读user-session-log最新条目；偏离先纠正再开工 |
| B1 | 修改后验证留痕 | [ ] | 无改动写[recheck:N/A] |
| B10 | Git修改后备份（S-unit/Phase） | [x] | 侧车有checkpoint |
| B11 | Git差异分析与处置（unresolved=0） | [x] | last_diff.unresolved=0 |

### 收尾期（outcome 前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| B3 | 终验VC全部通过 | [ ] | 全部VC pass |
| B4 | 收尾回读对账 | [x] | 全量回读专档#1→最新 |
| B7 | 对齐核查 | [ ] | 复用ALIGN-ANCHOR门 |
| B17 | 口径对齐 | [x] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [x] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [ ] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [x] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [ ] | .spec-final.json PASS |
| A1 | 分析/调研/提案委派登记或N/A | [x] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 手段 | planctl 正规通道可写 research[].note：schemas/plan-state.schema.json research_item.properties + planctl_gates.py research 分支 known + planctl.py SECTION_DEFAULTS 三面同步加 note（可选字段，required 不变 id/claim/source），F7 门引导的字段不再被拒 | VC1, VC3 |  |
| R2 | 手段 | 通用对账门 check-gate-schema-consistency.sh：静态扫描 check-*.sh（含 lib/）读 plan-state sections 的字段访问（.get(X)/[X]），对账 plan-state.schema.json 声明面；门读字段未声明=FAIL(enforce)/WARN(warn)，防 F7×note 同型矛盾复发 | VC2 |  |
| R3 | 手段 | 存量处置：全仓 plans/*/plan-state.json schema 外字段清点回执 + check-complete FAILOPEN waiver 对账登记（decisions 留痕披露 authorized=False 存量） | VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 机械矛盾闭环：F7 门引导的 research[].note 可经 planctl 正规通道写入，台账不再被迫直写 | [goal:G1] VC1 pass（夹具 add rc=0+落库复验+存量兼容）+VC3 pass（F7 三态实测+attest 链真实拦截）→ plans/task-gate-schema-consistency-20261206/verification.md |  |
| G2 | 通用机制落地：门-schema 一致性对账门 + selftest，防同型矛盾复发（通用性升级改造，非点状补丁） | [goal:G2] VC2 pass（门 39 section/233 键+selftest 8/0 含 T7/T8）+接线三要素（gate-schedule 声明+attest 锁定链调用+T8 去接线断言）+CR round2 APPROVED（NC1-5 负控制）→ plans/task-gate-schema-consistency-20261206/verification.md |  |
| G3 | 存量清账+收口：schema 外字段清点、FAILOPEN waiver 对账登记、部署+verify 对账 | [goal:G3] VC4 pass（66/66 validate+灵敏度抽查+246 waiver 对账+部署 verify 41/0+部署位门 PASS）→ plans/task-gate-schema-consistency-20261206/verification.md |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 机械矛盾闭环：F7 门引导的 research[].note 可经 planctl 正规通道写入，台账不再被迫直写 | planctl add 带 note 条目 rc=0 + check-research-footing.sh --only F7 PASS（端到端） | S1, S3 | complete |
| G2 |  | 通用机制落地：门-schema 一致性对账门 + selftest，防同型矛盾复发（通用性升级改造，非点状补丁） | check-gate-schema-consistency.sh 正例 PASS + 反例 FAIL + selftest-gate-schema-consistency.sh 全绿 | S2, S4 | complete |
| G3 |  | 存量清账+收口：schema 外字段清点、FAILOPEN waiver 对账登记、部署+verify 对账 | 清点回执落 findings + decisions 登记在案 + verify.sh N pass/0 fail | S5, S6 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S3 | VC1, VC3 | note 字段三面同步+F7 端到端 |  |  |
| P2 | complete | S2, S4 | VC2 | 对账门+selftest |  |  |
| P3 | complete | S5, S6 | VC4 | 存量清账+部署收口 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC3 |
| R2 | VC2 |
| R3 | VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | planctl 正规通道写 research[].note 成功 | SPEC-1/SPEC-2 点名；tmp 夹具 planctl init 后 add --section research 带 note 条目 rc=0 且落库（写前基线 rc=1 已实证） | 2026-12-06 实跑：worktree 版 add 带 note rc=0，落库 note=[wheel-check] decision=build 复验一致；显式空 note/无 note 存量 rc=0 兼容 |
| VC2 | 对账门正反双锚 | SPEC-1/SPEC-2 点名；bash skills/task-planner/scripts/check-gate-schema-consistency.sh 现仓 PASS rc0+夹具注入 FAIL rc1+selftest 全绿 | 主进程复验实跑：门 PASS 39 section/233 字段键（4 处注册表豁免已复核真实）；selftest PASS=6 FAIL=0（T2/T3 反例夹具 FAIL 定位正确）；worktree planctl 系 selftest 回归仅 chokepoints T04 两断言败=master 基线存量失败（主仓对照同败），非 S1/S2 回归 |
| VC3 | F7 门端到端 | SPEC-1/SPEC-2 点名；夹具含 wheel-check note 条目（经 planctl 写入）: bash check-research-footing.sh <夹具> --only F7 → PASS F7 | S3 三态实测：网络锚 PASS/无条目 FAIL rc=1 引导语含 note 引导/本地锚+声明 PASS；attest 链真实拦截后 PASS（.plan-attestation SHA 26a49664） |
| VC4 | 存量清账回执 | SPEC-1/SPEC-2 点名；清点脚本对全仓 plans/*/plan-state.json 出回执+decisions FAILOPEN 对账登记+verify.sh N pass/0 fail rc=0 | 66/66 存量 validate 全过+灵敏度抽查（ghost_field 副本 rc=1 被拦）；246 条 waiver 对账+D3 处置裁决+4 条数量锚 F5；部署后 verify.sh 41 pass/0 fail rc=0（部署位门 PASS+schema note 在位） |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | 修复后正规写入口正例 | bash 会话记录（写前 rc=1 vs 写后 rc=0） | VC1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE2 | 通用对账门输出形态 | bash 门输出（正例 PASS/反例 FAIL） | VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE3 | F7 门端到端 | bash 门输出 | VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · 修复后正规写入口正例
- **格式**：bash 会话记录（写前 rc=1 vs 写后 rc=0）
- **对应 VC**：VC1

**完整示例（可直接查看）**：

写前（2026-12-06 实测 rc=1）: planctl add --section research --json {"id":"R2","claim":"检索","source":"https://example.com/doc","note":"[wheel-check] decision=build"} 输出=写前 schema 校验失败: 未知字段 note（合法字段: claim, id, source, tags）。写后（worktree 修复版实测 rc=0）: 输出={"section":"research","added":{"id":"R2","claim":"检索","source":"https://example.com/doc","note":"[wheel-check] decision=build"}} 且 plan-state.json research[1].note 落库一致

**可复用模板（占位符版）**：

planctl add --section research --json {"id":"<ID>","claim":"<结论>","source":"<可解析锚>","note":"<机器消费标记>"} → rc=0 且 plan-state.json 落库

### 示例 OE2 · 通用对账门输出形态
- **格式**：bash 门输出（正例 PASS/反例 FAIL）
- **对应 VC**：VC2

**完整示例（可直接查看）**：

bash scripts/check-gate-schema-consistency.sh → [gate-schema] PASS: 门读字段 N 项全部在 schema 声明面（note→research_item.note ✓）；反例夹具注入 schema 外字段 → [gate-schema] FAIL: check-xxx.sh 读 research.note2 未声明（F7×note 同型）exit 1

**可复用模板（占位符版）**：

bash scripts/check-gate-schema-consistency.sh [--warn] → 正例 [gate-schema] PASS rc=0 / 反例 [gate-schema] FAIL exit 1

### 示例 OE3 · F7 门端到端
- **格式**：bash 门输出
- **对应 VC**：VC3

**完整示例（可直接查看）**：

bash scripts/check-research-footing.sh <夹具> --only F7 → [research-gate] PASS F7: wheel-check 条目在案（https://…，decision 已登记）——note 经 planctl 正规写入后门直读 JSON 判定通过

**可复用模板（占位符版）**：

bash scripts/check-research-footing.sh <plan-dir> --only F7 → [research-gate] PASS F7 或 FAIL F7（含补救引导语）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: note 字段三面同步+F7 端到端
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（①用户显式：/goal 原话直接修复授权；≤3 文件路径已知小改）、主进程（③机械验证：VC 复验与三态夹具实测）
- **R 锚定**：R1（三面合法化=VC1/VC3 实测）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC1（Phase 1 验证契约映射）
- [x] V-1.2: VC3（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] note 字段三面合法化（三面同步加 note 字段） | 主进程（①用户显式：/goal 原话直接修复授权；≤3 文件路径已知小改） | schemas/plan-state.schema.json, scripts/lib/planctl_gates.py, scripts/planctl.py | VC1 夹具 add rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:false] | done |
| S3 | [P1] F7 端到端夹具实测（三态实测+attest 链真实拦截验证） | 主进程（③机械验证：VC 复验与三态夹具实测） | tmp/ 夹具 | VC3 | 10min | 1f/40l/10min | 无 | - [parallel-group:true] | done |

### Phase 2: 对账门+selftest
- **Status:** complete
- **Started:** 
- **Executor:** general-coder
- **R 锚定**：R2（对账门=VC2 正反双锚+T8 接线断言）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC2（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 门-schema 对账门新写（worktree 内新写三面对账门（ast 静态解析+注册表豁免；sonnet 档）） | general-coder | scripts/check-gate-schema-consistency.sh | VC2 正反双锚 | 15min | 2f/100l/15min | 无 | - [parallel-group:false] | done |
| S4 | [P2] 对账门 selftest（六断言正反双锚（sonnet 档）） | general-coder | scripts/selftest-gate-schema-consistency.sh | VC2 selftest 段 | 10min | 1f/60l/10min | 无 | - [parallel-group:true] | done |

### Phase 3: 存量清账+部署收口
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（③机械验证：66/66 validate 清点+灵敏度抽查+246 条 waiver 对账）、主进程（①git 编排：合并合约+部署对账+收口链）
- **R 锚定**：R3（存量清账=VC4 清点+对账+verify 41/0）
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] 存量清点+waiver 对账（清点+对账+D3/D4 裁决） | 主进程（③机械验证：66/66 validate 清点+灵敏度抽查+246 条 waiver 对账） | plans/ 清点回执→findings | VC4 前半 | 10min | 1f/50l/10min | 无 | - [parallel-group:false] | done |
| S6 | [P3] 合并+部署+verify 对账（master 合并 e13d15ed+install.sh+verify 41/0） | 主进程（①git 编排：合并合约+部署对账+收口链） | 部署位 ~/.zcode/skills/task-planner | VC4 verify 段 | 10min | 1f/30l/10min | 无 | - [parallel-group:false] | done |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | /mnt/data/dev/task-planner-skill/AGENTS.md:1 | AGENTS.md §2.5 output_examples≥3 条OE ⇄ example/template/vc_refs 齐备 | ae90f8878106 |  |  |  |  |
| SRC-2 | CLAUDE.md | /mnt/data/dev/task-planner-skill/CLAUDE.md:1 | CLAUDE.md 唯一写入口 ⇄ 状态写入 100% 经 planctl 且 rc=0 ≥1 次实跑 | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | ac721864be4b |  |  |  |  |
| SRC-13 | plans/task-gate-schema-consistency-20261206/findings.md | agents-path | pending | b34e4ed171d0 |  |  |  |  |
| SRC-14 | plans/task-gate-schema-consistency-20261206/knowledge-brief.md | agents-path | pending | b2545f1d3436 |  |  |  |  |
| SRC-15 | plans/task-gate-schema-consistency-20261206/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-gate-schema-consistency-20261206/plan-state.json | agents-path | pending | a9fcc6fef5d6 |  |  |  |  |
| SRC-17 | plans/task-gate-schema-consistency-20261206/task_plan.md | agents-path | pending | 499f1f909fd2 |  |  |  |  |
| SRC-18 | plans/task-gate-schema-consistency-20261206/verification.md | agents-path | pending | f5aa233f88b2 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 67a8b6a8532c |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 2beb8b5e79e1 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 4f5eaa0b54a6 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md §2.5 示例契约 | /mnt/data/dev/task-planner-skill/AGENTS.md:1 | AGENTS.md §2.5 output_examples≥3 条OE ⇄ example/template/vc_refs 齐备 | ae90f8878106 | 机器门 | attest example-gate OK 3 条可审查示例（attest rc=0 锁定在案） | S0,S1,S2,S3,S4,S5,S6 | PASS |
| SPEC-2 | CLAUDE.md planctl 唯一写入口 | /mnt/data/dev/task-planner-skill/CLAUDE.md:1 | CLAUDE.md 唯一写入口 ⇄ 状态写入 100% 经 planctl 且 rc=0 ≥1 次实跑 | 97c282c9cf4b | 机器门 | 全程 planctl add/update/set/render/vc-pass/phase-done 实跑（40+ 次调用全 rc=0 或门控拒绝如实披露） | S0,S1,S2,S3,S4,S5,S6 | PASS |
| NA-3 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | template | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-4 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | template | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-5 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | template | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-6 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-7 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-8 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-9 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-10 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-11 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-12 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-13 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-14 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-15 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-16 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-17 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-18 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-19 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-20 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-21 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-22 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-23 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-24 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-25 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-26 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-27 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-28 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-29 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |
| NA-30 | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 | agents-path | 本任务范围=schema三面同步+对账门（S1-S4），不改该规范源文件；引用面零接触 |  |  | n/a | S1-S9 | NA |

## 🔍 证据面清单
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚 | 状态 |
|---|---|---|---|---|
| availability | network | curl -sS -m 10 -o /dev/null -w %{http_code} https://api.github.com | rc=0;ts=2026-12-06T04:39:47Z;scope=session;out_sha=27badc983df1780b;out_lines=0;hash_algo=sha256 | REACHABLE |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐终验 B7「对齐核查」；命令：bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-gate-schema-consistency-20261206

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
| isolation/worktree_path | tmp/worktrees/task-gate-schema-consistency-20261206（已合并清理） |
| branch | wt/task-gate-schema-consistency-20261206（已删除） |
| merge_back | merged(274ddcb); 修复批 merged(b3cf62ae) |

## Decisions Made
| Decision | Rationale |
|---|---|
| [sp-activate:brainstorming] artifact=/mnt/data/dev/task-planner-skill/plans/task-gate-schema-consistency-20261206/design-schema-consistency.md 方案A=三面同步合法化note+通用对账门（B否决=别名改写致F7读不到note值；C否决=豁免直写破坏唯一写入口P0） | 设计通道实际激活；方案对比与裁决详见设计文档 [ev:VC1] [ev:VC3] plans/task-gate-schema-consistency-20261206/design-schema-consistency.md:1 |
| [sp-os-receipt] brainstorming -> plans/task-gate-schema-consistency-20261206/design-schema-consistency.md（brainstorming 技能已实际加载并产出方案对比承接物） | B12 真实收据 [ev:VC3] plans/task-gate-schema-consistency-20261206/design-schema-consistency.md:1 |
| 存量 FAILOPEN waiver（check-complete R-COVERAGE GATE F1 兜底+REPORT-LINT 无 delivery-summary.md，全仓 228 条 authorized=False）处置=对账披露不逐条补授权：系 R-COVERAGE/REPORT-LINT 在 delivery-summary 缺失时的既定 fail-open 兜底体例（cc-main-gates.sh:1235 口径同源），门语义本身合法， waiver 账本已逐条留痕可审计；随本任务交付的 delivery-summary.md 补齐后新增不再产生 | S5 存量清账裁决 [ev:VC4] plans/task-gate-schema-consistency-20261206/findings.md:1 plans/*/gate-waivers.jsonl |
| [in-repo-sufficient] 本任务=纯内仓机制修复：F7×note 矛盾的权威源全部在内仓（schemas/plan-state.schema.json research_item+planctl_gates._validate_entry+check-research-footing.sh F7 判定+FIELD_ALIASES 判例），网络可达但外部资料不含本仓私有机制定义，网络调研对本任务无增量；probe REACHABLE 证据在案 | Rule 130.3 纯内仓任务声明 [ev:avail-network-20261206T043947Z-841386] skills/task-planner/scripts/check-research-footing.sh:342 |
| [stage2-observe] 批准建立 stage2 观测计划 plans/task-gate-schema-consistency-20261206-rc（Rule 119 两段式；smart-merge-back [stage2-pending] 机器登记在案，action=init 命令原文留痕）：观测判据=对账门+selftest+verify 定期重跑；该计划目录内全部文件属本任务授权产物，随主计划台账纳管 | Rule 119 两段式观测裁决 [ev:VC4] plans/task-gate-schema-consistency-20261206-rc/plan-state.json:1 |
| [machine-sidecars] 授权主计划目录内机器产物侧车随任务纳管：.spec-scan.json/.spec-scan.tsv（spec-scan --write 落盘回执）/INDEX.md（sync-todos --index 派生登记）/.research-budget-side/*.json（调研预算会话侧车）/plan-state.json（planctl 唯一写入口执行期簿记，monotonic 只增）；全部经正规机器通道产生，属 Rule 119/84.15 授权面 | 机器产物侧车纳管裁决 [ev:VC4] plans/task-gate-schema-consistency-20261206/plan-state.json:1 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| S4 s_units update JSON 字段名生成退化：出现乱码字段" garanular入"致 schema 校验 rc=1 拒写（同会话另两处命令截断） | 1 | 单条重写 update 命令（去掉退化字段）后 rc=0 | 长 JSON 一律小步提交+逐条验证（本次即逐条发现逐条修复，未扩散）；复杂结构改用 python 文件驱动替代内联 |
