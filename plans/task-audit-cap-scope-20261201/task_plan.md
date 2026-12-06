<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-audit-cap-scope-20261201

- task_id: `task-audit-cap-scope-20261201`
- 时间: created_at=2026-11-30T21:01:47Z / updated_at=2026-11-30T21:12:39Z
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: mini
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 S0「S0」；命令：python3 /home/terry/.zcode/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-audit-cap-scope-20261201


## 🎯 用户需求原文

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | [audit-cap] hook 只拦审计体清单（critic/Verifier/auditor/reviewer/drift-checker/quality-check/linter，大小写不敏感子串，env TASK_PLANNER_AUDIT_BODIES 可覆盖），执行体（executor/code-assistant 等）放行；subagent_type 缺失保守仍拦；decision-arbiter 仍为唯一终裁出口 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | audit-cap 收窄到审计体 | [audit-cap] hook 只拦审计体清单（critic/Verifier/auditor/reviewer/drift-checker/quality-check/linter，大小写不敏感子串，env TASK_PLANNER_AUDIT_BODIES 可覆盖），执行体（executor/code-assistant 等）放行；subagent_type 缺失保守仍拦；decision-arbiter 仍为唯一终裁出口 | bash skills/task-planner/scripts/selftest-audit-cap-scope.sh（判别性全 PASS）+ selftest-dispatch 回归 + 全量 run-selftests --fresh | S1 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | in_progress | S1 | VC1 | hook 收窄 + 判别性 selftest + registry 登记（executor） | 2026-11-30T21:04:55Z |  |
| P2 | pending |  | VC2 | 回归与收口（主进程复验 diff + 全量回归 + 交付报告，停在可合并） |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 判别性：audits≥2 REJECTED 且无 APPROVED/无 [audit-converge] 时，critic/Verifier/agent-quality-auditor 与缺失 subagent_type 被 [audit-cap] 拦（rc=2）；executor/decision-arbiter 放行（rc=0 无 [audit-cap]）；<2 轮、已 converge、env 覆盖清单三组对照成立 | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-audit-cap-scope-20261201 && bash -n skills/task-planner/scripts/zcode-pretooluse.sh && bash skills/task-planner/scripts/selftest-audit-cap-scope.sh |  |
| VC2 | 回归：selftest-dispatch（hook Agent 分支）全 PASS；selftest-registry 通过（新 selftest 已登记）；全量 run-selftests --fresh = 130/130（129+1），报告实际数 | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-audit-cap-scope-20261201 && bash skills/task-planner/scripts/selftest-dispatch.sh && bash skills/task-planner/scripts/selftest-registry.sh && bash skills/task-planner/scripts/run-selftests.sh --fresh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | [audit-cap] hook 收窄：只拦审计体清单、执行体放行（skills/task-planner/scripts/zcode-pretooluse.sh L159-165 源码 diff）+ 判别性 selftest（selftest-audit-cap-scope.sh）+ 审查命令 | bash 源码（PreToolUse hook）+ bash selftest + tsv registry 行 | VC1, VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · [audit-cap] hook 收窄：只拦审计体清单、执行体放行（skills/task-planner/scripts/zcode-pretooluse.sh L159-165 源码 diff）+ 判别性 selftest（selftest-audit-cap-scope.sh）+ 审查命令
- **格式**：bash 源码（PreToolUse hook）+ bash selftest + tsv registry 行
- **对应 VC**：VC1, VC2

**完整示例（可直接查看）**：

改前：
```bash
if [ "$_cap_subagent" != "decision-arbiter" ]; then
  printf '%s\n' '[audit-cap] ⛔ …禁止再派任何第 3 轮审计体…' >&2
  exit 2
fi
```
改后（清单大小写不敏感子串匹配；env TASK_PLANNER_AUDIT_BODIES 可覆盖；subagent_type 缺失保守仍拦；decision-arbiter 不在清单内=唯一终裁出口不变）：
```bash
_audit_bodies="${TASK_PLANNER_AUDIT_BODIES:-critic|verifier|auditor|reviewer|drift-checker|quality-check|linter}"
if [ -z "$_cap_subagent" ] || printf '%s' "$_cap_subagent" | grep -qiE -- "$_audit_bodies"; then
  printf '%s\n' "[audit-cap] ⛔ 本计划审计已累计 2 轮 REJECTED（AUDIT_CAP_2）：禁止再派审计体（${_cap_subagent}；换 critic key/换审计体名不构成合法理由）；执行体（executor/code-assistant 等）不受本门限制。唯一出口：派一次 decision-arbiter 终裁，按裁决由主进程收口并在计划登记 [audit-converge] 行 + 遗留风险清单。" >&2
  exit 2
fi
```
判别性 selftest 实样（夹具=plans/p1 的 plan-state.json 含 2 轮 REJECTED audits；stdin 喂 {"session_id","cwd","tool_name":"Agent","tool_input":{"subagent_type","prompt"}}）：
| 用例 | subagent_type | 预期 |
|---|---|---|
| T01-T03 | critic / Verifier / agent-quality-auditor | rc=2，stderr 含 [audit-cap] |
| T04-T05 | executor / decision-arbiter（合规 prompt） | rc=0，无 [audit-cap] |
| T06 | 缺失 | rc=2（保守，同原行为） |
| T07-T09 | 对照：<2 轮 REJECTED / progress.md 含 [audit-converge] / env 覆盖清单 TASK_PLANNER_AUDIT_BODIES=foo-body | critic 放行；foo-body 拦 |
审查命令与预期输出：
```bash
cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-audit-cap-scope-20261201
bash -n skills/task-planner/scripts/zcode-pretooluse.sh && bash skills/task-planner/scripts/selftest-audit-cap-scope.sh
# 预期：Total: >=14  PASS=N  FAIL=0（rc=0）
bash skills/task-planner/scripts/selftest-dispatch.sh   # 预期：全 PASS（Agent 分支回归）
bash skills/task-planner/scripts/run-selftests.sh --fresh # 预期：130/130（129+1）
```

**可复用模板（占位符版）**：

_audit_bodies="${TASK_PLANNER_AUDIT_BODIES:-<审计体正则清单，| 分隔>}"; if [ -z "$_cap_subagent" ] || printf '%s' "$_cap_subagent" | grep -qiE -- "$_audit_bodies"; then <stderr 文案含 [audit-cap]/AUDIT_CAP_2/decision-arbiter/[audit-converge] 四个稳定锚>; exit 2; fi

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: hook 收窄 + 判别性 selftest + registry 登记（executor）
- **Status:** in_progress
- **Started:** 2026-11-30T21:04:55Z
- **Executor:** executor
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-1.1: VC1（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] executor：改 zcode-pretooluse.sh audit-cap 只拦审计体清单 + 新 selftest-audit-cap-scope.sh + registry 行 + planctl AUDIT_CAP_MESSAGE 文案对齐（按计划 output_examples OE1 实样改 hook L159-165；新 selftest 覆盖 T01-T10（正负例判别）；registry 登记；定向跑 selftest-audit-cap-scope/dispatch/registry；原始输出落 tmp/evidence） | executor | skills/task-planner/scripts/zcode-pretooluse.sh;skills/task-planner/scripts/selftest-audit-cap-scope.sh;skills/task-planner/scripts/selftest-registry.tsv;skills/task-planner/scripts/planctl.py | VC1 | 20min | 0f/0l/20min | 无 | - [parallel-group:no] | pending |

### Phase 2: 回归与收口（主进程复验 diff + 全量回归 + 交付报告，停在可合并）
- **Status:** pending
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-2.1: VC2（Phase 2 验证契约映射）

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 执行范围（allow） | skills/task-planner/scripts/zcode-pretooluse.sh, skills/task-planner/scripts/selftest-audit-cap-scope.sh, skills/task-planner/scripts/selftest-registry.tsv, skills/task-planner/scripts/planctl.py（仅 AUDIT_CAP_MESSAGE 文案） | 部署位 ~/.zcode 与 ~/.agents 等, 其它 worktree（含 canon-lock r2）, merge/push/deploy, config.json/AGENTS.md |

## Current Phase
Phase 1

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「S0」；命令：python3 /home/terry/.zcode/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /mnt/data/dev/task-planner-skill/plans/task-audit-cap-scope-20261201

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| isolation/worktree_path | tmp/worktrees/task-audit-cap-scope-20261201 |
| branch | wt/task-audit-cap-scope-20261201 |
| merge_back | merged(8138ef9) |

## Decisions Made
| Decision | Rationale |
|---|---|
| 审计体清单=critic｜verifier｜auditor｜reviewer｜drift-checker｜quality-check｜linter（正则子串、大小写不敏感），env TASK_PLANNER_AUDIT_BODIES 可覆盖，零 config.json schema 变更；subagent_type 缺失保守仍拦（同原行为）；decision-arbiter 不在清单内 | 原实现拦一切非 arbiter 派发与文案『禁第 3 轮审计体』意图不符（canon-lock 计划 E4/ISS-5 判例：修复通道全关）；清单放脚本变量+env 覆盖=最小改动且可调 |
| 不在本任务 merge/push/deploy；停在『worktree 内可合并』状态交用户裁决；部署后 r2 的 canon-lock P10 再派 executor | 用户原指令禁 merge/push/deploy 与禁改部署位；hook 生效依赖部署位（源仓与部署位当前 IDENTICAL，合并部署后即生效） |
| 用户 2026-12-01 裁决停止本任务：不得以新计划（0 轮审计）绕过 AUDIT_CAP_2；executor S1 已 TaskStop 召回，worktree 干净（零改动）；本计划目录与 worktree/分支 wt/task-audit-cap-scope-20261201 原样保留待主会话处置（删除或归档） | AUDIT_CAP_2 是计划级审计预算守卫，executor 同拦属其保守行为；修复通道由主会话 arbiter 终裁后决定 |
