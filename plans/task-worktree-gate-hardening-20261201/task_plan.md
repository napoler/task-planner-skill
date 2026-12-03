<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-worktree-gate-hardening-20261201

- task_id: `task-worktree-gate-hardening-20261201`
- 时间: created_at=2026-12-01T02:26:02Z / updated_at=2026-12-01T02:45:00Z
plan_tier: mini
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 纠正工作树判定逻辑缺陷：判定按路径类别而非自报体积；Write/Edit 与 Bash 写通道同门；仓外部署位纳入；豁免只认 worktree 或用户令牌

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 纠正工作树判定逻辑缺陷：判定按路径类别而非自报体积；Write/Edit 与 Bash 写通道同门；仓外部署位纳入；豁免只认 worktree 或用户令牌 |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 判定器路径分类优先 + 独立门 + 终验闭环，selftest 全绿 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 判定器路径分类优先 + 独立门 + 终验闭环，selftest 全绿 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 |  |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 两个 selftest 全 PASS（14+14） | bash skills/task-planner/scripts/selftest-worktree-required.sh --fresh && bash skills/task-planner/scripts/selftest-worktree-gate.sh |  |
| VC2 | 端到端回放：Write AGENTS.md 与 Bash sed 均 rc=2 | 见 selftest-worktree-gate.sh G-01/G-03 |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(3c6405a) |

## Decisions Made
| Decision | Rationale |
|---|---|
| 强制面=Write/Edit+Bash+仓外部署位；高风险 BLOCK、过程文档 WARN+ledger；部署随任务 | 用户未答三问，按推荐项执行；不封 Bash 等于偷渡通道仍在 |
