<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-storylab-creation-chain-fix-20261201

- task_id: `task-storylab-creation-chain-fix-20261201`
- 时间: created_at=2026-11-30T23:42:37Z / updated_at=2026-11-30T23:48:42Z
plan_tier: mini
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 用户原话：多次要求“固定下来/不会再犯”，从未落实到真正的规范化文件；即使写了文档，也不会被创作流程读取 → 修复必须落在会加载的入口链
- **R2（目标）** 用户原话：要求降低语速时“将原本700多个字的台词压缩到400个字”，把用户添加的台词删除，而不选拆集这种合理做法
- **R3（目标）** 用户原话：子代理执行中剧集文件被删（264 个），无任何防护

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话：多次要求“固定下来/不会再犯”，从未落实到真正的规范化文件；即使写了文档，也不会被创作流程读取 → 修复必须落在会加载的入口链 |  |  |
| R2 | 目标 | 用户原话：要求降低语速时“将原本700多个字的台词压缩到400个字”，把用户添加的台词删除，而不选拆集这种合理做法 |  |  |
| R3 | 目标 | 用户原话：子代理执行中剧集文件被删（264 个），无任何防护 |  |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 指标冲突时处置顺序固定为拆集→拆场→改写→删减，删减须用户授权+清单；既有台词纳入零删除保护面 |  |  |
| G2 | 任何“防复发”交付以入口→条款引用链可达为完成判据，禁新建孤立文档充当交付 |  |  |
| G3 | 派发写入子代理前后有 git 基线/删除数核对护栏 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 指标冲突时处置顺序固定为拆集→拆场→改写→删减，删减须用户授权+清单；既有台词纳入零删除保护面 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 任何“防复发”交付以入口→条款引用链可达为完成判据，禁新建孤立文档充当交付 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 派发写入子代理前后有 git 基线/删除数核对护栏 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | in_progress |  |  | 条款落地与入口接线（creation-rules 条54/55+条34、creation-sop §1.1/1.2、qc-gates、AGENTS.md、script-craft 写时卡；验证入口可达后合并） |  |  |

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
| VC1 | 条54 存在，处置顺序含 ①拆集→②拆场/拆镜→③改写→④删减，且④须用户明示授权+删除清单 | grep -n "条 54｜" /mnt/data/dev/StoryLab/docs/standards/creation-rules.md | creation-rules.md:228 条54（4 步顺序+授权+清单）；worktree grep -c=1 |
| VC2 | 条55 载体可达性存在；creation-sop §1.1 有对应指针 | grep -n "条 55｜" /mnt/data/dev/StoryLab/docs/standards/creation-rules.md; grep -n "载体可达" /mnt/data/dev/StoryLab/.zcode/skills/creation-sop/SKILL.md | creation-rules.md:230 条55；creation-sop/SKILL.md:18 载体可达性指针；governance.md:46 §1.1.3 |
| VC3 | 1.2 零删除保护面含既有台词；写子代理护栏（派发前基线/派发后删除数核）存在 | grep -n "既有台词" /mnt/data/dev/StoryLab/.zcode/skills/creation-sop/SKILL.md; grep -n "diff-filter=D" /mnt/data/dev/StoryLab/.zcode/skills/creation-sop/SKILL.md | creation-sop/SKILL.md:23 既有台词保护；:19 写代理护栏；governance.md:64 §1.2.1 |
| VC4 | 入口可达：AGENTS.md 铁律行与 creation-sop 入口均能指到条54/55 | grep -n "条 54\｜条 55" /mnt/data/dev/StoryLab/AGENTS.md /mnt/data/dev/StoryLab/.zcode/skills/creation-sop/SKILL.md | AGENTS.md:27 条54/55；script-craft/SKILL.md:14 §1.0 写时硬卡；qc-gates-02.md:16 / qc-gates-03.md:8 勾核行 |
| VC5 | StoryLab 合并后工作树对本次范围干净、提交存在、worktree 已清理 | cd /mnt/data/dev/StoryLab && git log --oneline -1 && git worktree list && git status --short -- docs/standards .zcode/skills AGENTS.md | merge c5c9051；worktree removed；branch deleted；主仓仅遗留他任务未跟踪目录 |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 条款落地与入口接线（creation-rules 条54/55+条34、creation-sop §1.1/1.2、qc-gates、AGENTS.md、script-craft 写时卡；验证入口可达后合并）
- **Status:** in_progress
- **Started:** 
- **Executor:** -

## Current Phase
Phase 1

## Decisions Made
| Decision | Rationale |
|---|---|
| 范围=StoryLab 创作链（跨项目写入）；用户跳过选项，按其原话“拒绝修改相关技能”的反面诉求视为授权，登记假设 | 跨项目写入需授权；投诉核心即技能未改 |
| 形态=仅文本条款，不新增脚本/机器门 | 文本优先：新增脚本/hook/selftest 属范围扩张，未获显式要求 |
