<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-decision-evidence-20261130

- task_id: `task-decision-evidence-20261130`
- 时间: created_at=2026-11-30T11:56:12Z / updated_at=2026-11-30T15:39:51Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 决策可追溯：decisions[] 每个选择必须有 rationale 且含可解析锚（file:line / [ev:id] / [err:id]），空依据或假锚终验拒交付
- **R2（目标）** 方向变更前置门：命中改方向/放弃/降级/替代/改用等关键词的决策必须引用第一手证据（[ev:] 探测记录 或 [err:] 错误记录），仅文档 file:line 不足
- **R3（手段）** 存量兼容与逃生口：created_at<2026-12-01 SKIP；DECISION_GATE_SKIP=1 SKIP；rc 0/1/2 契约；非 object/非 list → rc2
- **R4（目标）** 证据分级：能力否定（不存在/不支持/无此接口）必须持权威来源证据（官方文档/接口规范，class=doc|spec 且 verified=1）；运行时探测（class=probe）只能支撑「本次调用失败」，不能支撑「能力不存在」
- **R5（手段）** 新增 cite-source.sh 登记权威来源证据（file:line 校验存在与行界；URL 做可达性探测并记 verified），写入 evidence_faces(class=doc|spec)
- **R6（目标）** 调研权重前置：工程/工具面任务（接口/API/SDK/依赖/服务/协议）在计划期必须有可解析的权威来源清单（resources[] locator=URL 或 file:line）；没有=不得进入执行
- **R7（目标）** 重复失败先查资料：同一 trigger/root_cause 出现 ≥2 次而 research[] 无任何带锚来源 → FAIL（禁「继续乱试」）
- **R8（目标）** Karpathy 六原则升格为本仓 P0 强制规则（Rule 121）：编码前先思考/简洁优先/精准改动/目标驱动/完成输出 + 与既有条款消费边界
- **R9（目标）** TOP0 排序位：critical-rules.md 顶部 TOP0 区块行号早于首条 - Rule；SKILL.md 中 TOP0 段早于核心执行引擎段；两处均含冲突仲裁句

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 决策可追溯：decisions[] 每个选择必须有 rationale 且含可解析锚（file:line / [ev:id] / [err:id]），空依据或假锚终验拒交付 | VC-1, VC-2 | D1, D2 |
| R2 | 目标 | 方向变更前置门：命中改方向/放弃/降级/替代/改用等关键词的决策必须引用第一手证据（[ev:] 探测记录 或 [err:] 错误记录），仅文档 file:line 不足 | VC-3 | D3 |
| R3 | 手段 | 存量兼容与逃生口：created_at<2026-12-01 SKIP；DECISION_GATE_SKIP=1 SKIP；rc 0/1/2 契约；非 object/非 list → rc2 | VC-4 | compat |
| R4 | 目标 | 证据分级：能力否定（不存在/不支持/无此接口）必须持权威来源证据（官方文档/接口规范，class=doc｜spec 且 verified=1）；运行时探测（class=probe）只能支撑「本次调用失败」，不能支撑「能力不存在」 | VC-7, VC-8 | evidence-class |
| R5 | 手段 | 新增 cite-source.sh 登记权威来源证据（file:line 校验存在与行界；URL 做可达性探测并记 verified），写入 evidence_faces(class=doc｜spec) | VC-7 | cite |
| R6 | 目标 | 调研权重前置：工程/工具面任务（接口/API/SDK/依赖/服务/协议）在计划期必须有可解析的权威来源清单（resources[] locator=URL 或 file:line）；没有=不得进入执行 | VC-9 | research |
| R7 | 目标 | 重复失败先查资料：同一 trigger/root_cause 出现 ≥2 次而 research[] 无任何带锚来源 → FAIL（禁「继续乱试」） | VC-10 | research |
| R8 | 目标 | Karpathy 六原则升格为本仓 P0 强制规则（Rule 121）：编码前先思考/简洁优先/精准改动/目标驱动/完成输出 + 与既有条款消费边界 | VC-11 | P0 |
| R9 | 目标 | TOP0 排序位：critical-rules.md 顶部 TOP0 区块行号早于首条 - Rule；SKILL.md 中 TOP0 段早于核心执行引擎段；两处均含冲突仲裁句 | VC-12 | TOP0 |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | check-decision-evidence.sh + 行为级 selftest（≥12 断言含 mutation）+ registry 登记 |  | G1 |
| G2 | check-complete 终验接线（fail-closed rc1 / rc2 可见 fail-open） |  | G2 |
| G3 | 条款同步：verification-gate 决策证据段 + task-discipline 71.7 指针 + 示例实物 |  | G3 |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | check-decision-evidence.sh + 行为级 selftest（≥12 断言含 mutation）+ registry 登记 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | check-complete 终验接线（fail-closed rc1 / rc2 可见 fail-open） | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 条款同步：verification-gate 决策证据段 + task-discipline 71.7 指针 + 示例实物 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  | VC-1, VC-2, VC-3 | 门实现：check-decision-evidence.sh |  |  |
| P2 | complete |  | VC-1, VC-2, VC-3, VC-4 | 行为级 selftest ≥12 断言（含 mutation）+ registry |  |  |
| P3 | complete |  | VC-5 | check-complete 接线（真链两态） |  |  |
| P4 | complete |  | VC-6 | 条款同步与示例实物（verification-gate / 71.7 指针） |  |  |
| P5 | complete |  | VC-6 | 回归与部署五位 |  |  |
| P6 | complete |  | VC-7, VC-8 | 证据分级：cite-source.sh + A8 能力否定须权威来源 |  |  |
| P7 | complete |  | VC-9, VC-10 | 调研权重：check-research-footing.sh（F1 计划期来源清单 / F2 重复失败先调研） |  |  |
| P8 | complete |  | VC-11 | Rule 121 Karpathy 六原则 P0 升格 + 纪元级联 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2 |
| R2 | VC-3 |
| R3 | VC-4 |
| R4 | VC-7, VC-8 |
| R5 | VC-7 |
| R6 | VC-9 |
| R7 | VC-10 |
| R8 | VC-11 |
| R9 | VC-12 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | D1：rationale 空或 <8 字符 → FAIL | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  |
| VC-2 | D2：无锚/锚不可解析（file:line 越界、[ev:] 不存在）→ FAIL；有效锚 → PASS | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  |
| VC-3 | D3：方向性决策仅 file:line → FAIL；带 [ev:]/[err:] → PASS | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  |
| VC-4 | 兼容与 rc 契约：legacy SKIP、env SKIP、非 object rc2 | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  |
| VC-5 | 终验真链：坏决策 → check-complete 出现 DECISION-EVIDENCE GATE FAILED 且 rc=1 | bash skills/task-planner/scripts/check-complete.sh <fixture>/task_plan.md |  |
| VC-6 | 全量回归：126 套件零新增 FAIL；五位部署 verify 40/0 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC-7 | cite-source.sh：file:line 有效/越界、URL 可达/404、写入 class=doc 记录 | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  |
| VC-8 | A8：能力否定 + 仅 probe 证据 → FAIL；补 class=doc verified=1 → PASS；「运行时不可用」仍只需 probe | bash skills/task-planner/scripts/selftest-availability-claims.sh |  |
| VC-9 | 工程面关键词 + resources 空/不可解析 → FAIL；有 URL 或有效 file:line → PASS | bash skills/task-planner/scripts/selftest-research-footing.sh |  |
| VC-10 | 重复失败(≥2) + research 无带锚来源 → FAIL；补锚 → PASS | bash skills/task-planner/scripts/selftest-research-footing.sh |  |
| VC-11 | Rule 121 正文+六子条在位；纪元 120→121 全仓清零；plan-constants=121；静态守护全绿；不受影响套件无回归 | bash skills/task-planner/scripts/selftest-rule-121-karpathy.sh |  |
| VC-12 | TOP0 排序断言：两处行号比较成立 + 冲突仲裁句在位 | bash skills/task-planner/scripts/selftest-rule-121-karpathy.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | check-decision-evidence.sh 失败输出 | stderr 行：`[decision-gate] FAIL D<n> <原因>；修法：…` + `[plan] DECISION-EVIDENCE GATE FAILED` + exit 1 | VC-3, VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | check-research-footing.sh 判定输出 | stderr 行：`[research-gate] FAIL F<n> <原因>` 或 `SKIP F<n>: <原因>` + `PASS F1=… F2=…` | VC-5, VC-6 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | cite-source.sh 权威来源引用输出 | stdout 单行 `[cite] target=<id> class=<doc｜spec> verified=<0｜1>`；写入 evidence_faces method=doc:<src> | VC-7, VC-8 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · check-decision-evidence.sh 失败输出
- **格式**：stderr 行：`[decision-gate] FAIL D<n> <原因>；修法：…` + `[plan] DECISION-EVIDENCE GATE FAILED` + exit 1
- **对应 VC**：VC-3, VC-4

**完整示例（可直接查看）**：

[decision-gate] FAIL D1 D1 无依据：rationale 为空或去空白后 < 8 字符；修法：补充 >=8 字符的依据，并附可解析锚（file:line / [ev:<id>] / [err:<id>]）
[decision-gate] 共 1 项 FAIL：补齐决策依据与可解析锚后重跑
[plan] DECISION-EVIDENCE GATE FAILED (决策证据缺失/锚不可解析/方向变更无第一手证据，拒交付)

**可复用模板（占位符版）**：

`[decision-gate] FAIL D<n> <原因>` / `[decision-gate] 共 <k> 项 FAIL：<修法>` / `[plan] DECISION-EVIDENCE GATE FAILED (<一句话>)`；PASS 形态 `[decision-gate] PASS: checked=<n> exempted=<n> fails=0`

### 示例 OE-2 · check-research-footing.sh 判定输出
- **格式**：stderr 行：`[research-gate] FAIL F<n> <原因>` 或 `SKIP F<n>: <原因>` + `PASS F1=… F2=…`
- **对应 VC**：VC-5, VC-6

**完整示例（可直接查看）**：

[research-gate] SKIP F1: 非工程面任务，不强制权威来源清单
[research-gate] FAIL F2: 重复失败组 2 次（trigger=connect ECONNREFUSED）但 research[] 无可解析 source 锚
[research-gate] PASS F1=SKIP F2=TRIGGERED

**可复用模板（占位符版）**：

`[research-gate] FAIL F<n> <原因>；修法：<一句话>` / `[research-gate] SKIP F<n>: <原因>` / `[research-gate] PASS F1=<TRIGGERED|SKIP> F2=<TRIGGERED|SKIP>`

### 示例 OE-3 · cite-source.sh 权威来源引用输出
- **格式**：stdout 单行 `[cite] target=<id> class=<doc|spec> verified=<0|1>`；写入 evidence_faces method=doc:<src>
- **对应 VC**：VC-7, VC-8

**完整示例（可直接查看）**：

[cite] target=publish-api class=doc verified=1
[avail-gate] PASS: 1 条可用性断言均有探测证据（mode=enforce）

**可复用模板（占位符版）**：

`[cite] target=<id> class=<doc|spec> verified=<0|1>`；verified=0 时门侧仍按 A8 FAIL（探针不能支撑能力否定）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 门实现：check-decision-evidence.sh
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-1.1: VC-1（Phase 1 验证契约映射）
- [x] V-1.2: VC-2（Phase 1 验证契约映射）
- [x] V-1.3: VC-3（Phase 1 验证契约映射）

### Phase 2: 行为级 selftest ≥12 断言（含 mutation）+ registry
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
- [x] V-2.2: VC-2（Phase 2 验证契约映射）
- [x] V-2.3: VC-3（Phase 2 验证契约映射）
- [x] V-2.4: VC-4（Phase 2 验证契约映射）

### Phase 3: check-complete 接线（真链两态）
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-3.1: VC-5（Phase 3 验证契约映射）

### Phase 4: 条款同步与示例实物（verification-gate / 71.7 指针）
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-4.1: VC-6（Phase 4 验证契约映射）

### Phase 5: 回归与部署五位
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-5.1: VC-6（Phase 5 验证契约映射）

### Phase 6: 证据分级：cite-source.sh + A8 能力否定须权威来源
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-6.1: VC-7（Phase 6 验证契约映射）
- [x] V-6.2: VC-8（Phase 6 验证契约映射）

### Phase 7: 调研权重：check-research-footing.sh（F1 计划期来源清单 / F2 重复失败先调研）
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-7.1: VC-9（Phase 7 验证契约映射）
- [x] V-7.2: VC-10（Phase 7 验证契约映射）

### Phase 8: Rule 121 Karpathy 六原则 P0 升格 + 纪元级联
- **Status:** complete
- **Started:** 
- **Executor:** -
- [x] V-8.1: VC-11（Phase 8 验证契约映射）

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:1 | 存在性判据：AGENTS.md:1 存在且 §2.6 命中「通用性升级改造」→ 适用 must；未命中→na | 77ffd7f3db16 |  |  |  |  |
| SRC-2 | CLAUDE.md | CLAUDE.md:1 | 存在性判据：CLAUDE.md:1 存在且提及 planctl/render 派生物→适用 must；未提及→na | f4137e93f463 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | ec2d6a9e925e |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | a49770a55160 |  |  |  |  |
| SRC-13 | plans/task-decision-evidence-20261130/findings.md | agents-path | pending | 21ea8ad35964 |  |  |  |  |
| SRC-14 | plans/task-decision-evidence-20261130/knowledge-brief.md | agents-path | pending | 7c95c044ce4c |  |  |  |  |
| SRC-15 | plans/task-decision-evidence-20261130/notepad-learnings.md | agents-path | pending | d31c0b6f01b3 |  |  |  |  |
| SRC-16 | plans/task-decision-evidence-20261130/plan-state.json | agents-path | pending | eeb7ca6ddaff |  |  |  |  |
| SRC-17 | plans/task-decision-evidence-20261130/task_plan.md | agents-path | pending | 688dc1a78688 |  |  |  |  |
| SRC-18 | plans/task-decision-evidence-20261130/verification.md | agents-path | pending | d00cc8bfc05e |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | da8789368c21 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | 74d6a2624466 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | agents | 若改动触及 skills/ 源码位或计划流程则该条适用；本任务满足→适用，违反则回退 | 77ffd7f3db16 |  |  | S1-S9 |  |
| SPEC-2 | CLAUDE.md | agents | 若新增/修改 task-planner 机制脚本或文档则该条适用；本任务满足→适用 | f4137e93f463 |  |  | S1-S9 |  |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P1 | 锚解析误判（把散文当 file:line） | 6 | 5 | 3 | 90 | 严格正则 + 文件存在性 + 行号边界三重校验；夹具覆盖越界/不存在 |
| P3 | 存量计划被新门批量拒交付 | 5 | 4 | 2 | 40 | created_at<2026-12-01 SKIP + DECISION_GATE_SKIP env；先 warn 后 enforce |
| P1 | 方向关键词误伤普通决策（如『替代品调研』） | 4 | 4 | 2 | 32 | 关键词限于决策动作语境（改/放弃/降级/改用）；selftest 含误伤负例 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 证据分层：权威来源(class=doc｜spec，须 verified=1) 支撑「能力否定」；运行时探测(class=probe) 只支撑「本次调用失败/不可用」；两者不互相替代。方向变更须持第一手观察（probe 或错误记录） | curl 失败≠接口不存在（可能是网络/凭证/路径错误）。能力是设计属性，只能由权威来源判定；运行时是状态属性，只能由探测判定。这正是用户指出的「没查官方 API 文档就下结论」问题的可判定化 |
| Karpathy 六原则以 Rule 121 形式升格为本仓 P0（121.4 由宪法 P1 uplift 为 P0）；上游宪法 §十三 不复制全文，只做升格与消费接线 | 用户原话要求「融入核心理念/设为强制规则 P0」；宪法属保护区不可改，改本仓规则域并指向上游权威是唯一合规路径 |
| Rule 121 排序置顶为 TOP0 第一原则（索引首区块 + SKILL 入口段），冲突仲裁=六原则优先，唯一例外=用户当前显式指令与安全红线 | 用户原话「列为第一原则，排序上放在 TOP0」。仅编号 121 + P0 标记不足以表达优先级；需在入口与索引两处可断言的排序位（行号早于首条规则）+ 冲突仲裁句 |
| 跨门隔离采用按实际耦合注入官方逃生口（仅 selftest-git-baseline.sh T5 五处 DECISION_GATE_SKIP/RESEARCH_FOOTING_SKIP）而非盲改全部套件；注释声明该套件只验 git-baseline 语义 | 三门各由自身 selftest 覆盖，跨门耦合只在 T5 夹具真实出现（实测 4 FAIL）；盲改会掩盖真实耦合且违反最小改动；锚 skills/task-planner/scripts/selftest-git-baseline.sh:176-183 |
| [audit-converge] AUDIT_CAP_2 触发后由 decision-arbiter 终裁 RULING A：允许带 4 条文档/注释级 MINOR 合入；遗留风险随交付报告披露（legacy cutoff 2026-12-01 前计划不受门约束、*_SKIP 开关无机器审计、TOP0 宽窄表述差异、AGENTS.md 1-120 滞后、部署薄壳 SKILL.md 不含 TOP0 段） | R3 APPROVED（0B/0M）；4 MINOR 经 arbiter 逐条亲验均不改变判定行为；返工风险（R1→R2 又出新 BLOCKER 的实证）高于收益；锚 plans/task-decision-evidence-20261130/plan-state.json |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 新决策门接线后 selftest-git-baseline T5e/f/h/i 全红（4 FAIL）——跨门耦合：T5 夹具的 plan-state 含 decisions 但无 rationale/锚 | 2 | 待统一接线时给 T5 系列注入 DECISION_GATE_SKIP=1（与既有 AVAIL_GATE_SKIP 同范式），并在测试注释说明只验证 git-baseline 门语义 | 新增终验门时必须同步：①列出所有会调 check-complete 的 selftest ②逐个注入该门的 SKIP env ③全量回归证明零新增 FAIL |
| 子代理报告 check-research-footing.sh + selftest「已落盘 + 12/12 PASS」，实际盘上两文件均不存在（ls/find 全无），git status 无新增 | 1 | 退回同一子代理重做，要求贴 ls -la/sha256sum/git status/selftest 尾行；并强制创建后立即 git add | 涉及新建文件的交付必须当场 ls+sha256sum 复核；子代理 prompt 明确要求「创建后 git add」使产物在 status 可见 |
| 纪元 120→121 批量替换误伤两处截断宽度（check-evidence-anchor.sh cut -c1-120→121、check-vc-nonvacuous.sh 同） | 1 | 两处均已回退为 cut -c1-120；全仓新增行扫描确认无其它同类误伤 | 数字级联必须限定行语义（Rule/纪元/窗口/断言），改后对 diff 新增行做聚焦扫描（cut/head/tail/sed 数字） |

## Goal: [一句话: 落地 Rule NN <规则名>（NN.1-NN.M 条款 + config 三档键 + 消费侧门控 + selftest 守护 + SKILL 联动），全量 selftest 0 FAIL 后合并回 master 并部署 3 实体位]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析;Executor 字段=委派门控机器事实源;mini 豁免）
| Phase | 命中工具面 | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## 📚 必要知识储备
| 类别 | 名称 | 定位 | 必读 |
|---|---|---|---|
| 项目内部 | 最近两轮规则块范式 / selftest 写法范式 / 三档键范式 | references/critical-rules.md 末尾; scripts/selftest-veto.sh; config.json 最新三档键 | ☑ |
| 项目内部 | 台账供料简报（Rule 编号账本+审计台账路径等） | `<plan-dir>/knowledge-brief.md` §2/§3/§5（台账路径锚供料，禁 prompt 内联基线） | ☑ |
- **调研需求三态（Rule 75.1）**：本模板任务默认 **可选**——规则增强主要操作仓库内部文件（条款/config/脚本/SKILL.md），通常无需网络调研；涉及新机制引入或外部标准参照时按 Rule 75.1 逐个判定调研触点
- [x] 项目内部 · 必读
- [x] 项目内部 · 必读

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理/主进程 Phase 数 | / |
| 主进程直做 Phase 清单 + 委派率 | （含例外理由; < delegation_rate_floor 默认 0.7 或白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|---|---|
| `total` | n/a（<一句理由>） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:无共享写 / Q3:能 |
| `rollback_point` | <worktree 分支，合并前可弃> |

## 🧩 输出示例与格式契约（Rule 113）
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `planctl add --section output_examples` 写入），由 `planctl render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| 规则条款.md | Markdown | 见下方示例代码块 | 见下方模板代码块 | VC-1, VC-2 |
**完整示例（可直接查看、可比对）**：
```markdown
### Rule 113 输出示例契约
113.1 凡声明输出格式的交付物必须登记完整示例。
113.2 示例须附同字段集的可复用模板。
113.3 机制：配置键 `output_example_enforce`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
**可复用模板（占位符版，供执行期复制）**：
```markdown
### Rule <NN> <规则名>
<NN>.1 <子条动词短语：触发条件与必填项>。
<NN>.2 <子条动词短语：示例与模板同构要求>。
<NN>.3 机制：配置键 `<CONFIG_KEY>`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
