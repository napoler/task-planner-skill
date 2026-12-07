<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-f4-m3-fix-20261207

- task_id: `task-f4-m3-fix-20261207`
- 时间: created_at=2026-12-06T20:33:54Z / updated_at=2026-12-07T00:35:34Z
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：完成 P3；命令：python3 /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/planctl.py phase-done --plan-dir /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/plans/task-f4-m3-fix-20261207 --id P3


## 🎯 用户需求原文
- **R1（手段）** F4：cmd_update 在 normalize_entry 后、赋值前对显式供值字段调用 check_entry；坏值 rc=1 且 stderr 含 good 示例；补 update 旁路负例 selftest；findings F4 销账
- **R2（手段）** m-3：s-unit-input-files/s-unit-steps-count 两条 retype 为 writer=data + entry_check（挂 s_units.files/actions，形态正则、只校形态不校上限），tier 保持 advisory
- **R3（手段）** mini-tier-conditions 维持 writer=render，登记 D3 扩展说明（无 planctl 分节字段可挂，顶层 set 通道已排除）
- **R4（手段）** 不做清单：43B 余量不主动消耗；不改 tier；不动顶层 set；不改无关契约与机制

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
| R1 | 手段 | F4：cmd_update 在 normalize_entry 后、赋值前对显式供值字段调用 check_entry；坏值 rc=1 且 stderr 含 good 示例；补 update 旁路负例 selftest；findings F4 销账 | VC1, VC2 |  |
| R2 | 手段 | m-3：s-unit-input-files/s-unit-steps-count 两条 retype 为 writer=data + entry_check（挂 s_units.files/actions，形态正则、只校形态不校上限），tier 保持 advisory | VC3, VC4 |  |
| R3 | 手段 | mini-tier-conditions 维持 writer=render，登记 D3 扩展说明（无 planctl 分节字段可挂，顶层 set 通道已排除） | VC5, VC6 |  |
| R4 | 手段 | 不做清单：43B 余量不主动消耗；不改 tier；不动顶层 set；不改无关契约与机制 | VC-B19 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | F4 从披露转为销账：update 与 add/set 同口径入口校验 | VC1+VC2 复验行 |  |
| G2 | m-3 两条 advisory 契约语义归位为 data + entry_check，mini-tier 登记 D3 扩展 | VC3+VC4 复验行 |  |
| G3 | 全量终验与 worktree 合并清理，源码/部署位一致 | VC5+VC6 复验行 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | F4 从披露转为销账：update 与 add/set 同口径入口校验 | bash skills/task-planner/scripts/selftest-contract-writer-split.sh 且 rc=0 | - | pending |
| G2 |  | m-3 两条 advisory 契约语义归位为 data + entry_check，mini-tier 登记 D3 扩展 | python3 skills/task-planner/scripts/spec-contract.py check 且 rc=0 | - | pending |
| G3 |  | 全量终验与 worktree 合并清理，源码/部署位一致 | bash skills/task-planner/scripts/check-complete.sh plans/task-f4-m3-fix-20261207/task_plan.md 且 rc=0 | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S2 | VC1, VC2 | F4 接线与 update 旁路负例 |  |  |
| P2 | complete | S3, S4 | VC3, VC4 | m-3 两条契约 retype 与销账登记 |  |  |
| P3 | in_progress | S5 | VC5, VC6 | 终验与合并收口 | 2026-12-06T21:01:15Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC2 |
| R2 | VC3, VC4 |
| R3 | VC5, VC6 |
| R4 | VC-B19 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | cmd_update 在落盘前对显式供值字段调用 check_entry | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/selftest-contract-writer-split.sh | 待复验 |
| VC2 | update 旁路负例被拒且未落盘，合法 update rc=0 对照通过 | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/selftest-contract-writer-split.sh | 待复验 |
| VC3 | 两条契约 writer=data 且 entry_check 可编译、advisory tier 不变 | python3 /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/spec-contract.py check | 待复验 |
| VC4 | mini-tier 维持 render，D3 扩展登记在 findings | grep -n 'mini-tier-conditions' /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/spec/format-contracts.json | 待复验 |
| VC5 | SPEC-INLINE 区块 ≤2000B 且三方 sha 一致 | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/selftest-contract-writer-split.sh | 待复验 |
| VC6 | worktree 干净、合并 master 并清理，主仓无范围重叠未提交变更 | git status --short | 待复验 |
| VC-B19 | R4 不做清单对齐：SPEC-1/SPEC-2 must 处置（applies=S0..S5）；check-spec-baseline rc=0 | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/check-spec-baseline.sh /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/plans/task-f4-m3-fix-20261207 --final |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| retype 后契约 JSON 片段 | retype 后契约 JSON 片段 | json | VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| 瘦身前后区块对照 | 瘦身前后区块对照 | text | VC5 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| update 负例断言骨架 | update 负例断言骨架 | bash | VC2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 retype 后契约 JSON 片段 · retype 后契约 JSON 片段
- **格式**：json
- **对应 VC**：VC3

**完整示例（可直接查看）**：

真实结构拟制样本：s-unit-input-files writer=data, tier=advisory, entry_check{section:s_units,field:files,pattern,message,good}, pattern 可编译正则

**可复用模板（占位符版）**：

{
  "id": "s-unit-input-files",
  "tier": "advisory",
  "writer": "data",
  "requirement": "输入列须为空白分隔的路径 token；数量上限仍由 check-plan-dispatch.sh:295 提示级门负责",
  "pattern": "^[^[:space:]]+\\.[A-Za-z0-9]+([[:space:]]+[^[:space:]]+\\.[A-Za-z0-9]+)*$",
  "entry_check": {"section": "s_units", "field": "files", "pattern": "^[^[:space:]]+\\.[A-Za-z0-9]+([[:space:]]+[^[:space:]]+\\.[A-Za-z0-9]+)*$", "message": "s_units.files 须为路径 token 序列，例 a.py b.py（契约 s-unit-input-files）", "good": "a.py b.py"},
  "good": "a.py b.py", "bad": ["a.py, b.py（逗号分隔非路径 token）"]
}

### 示例 瘦身前后区块对照 · 瘦身前后区块对照
- **格式**：text
- **对应 VC**：VC5

**完整示例（可直接查看）**：

前行为 SKILL.md:29 原文；后行仅方案 B 需要，本任务（方案 A）不改区块

**可复用模板（占位符版）**：

前：- **render 型契约**（s-unit-table-header、goal-table-block-header、rescue-chain-handoff、template-lineage-version、verdict-outcome-line、rvc-mapping-lines）：格式由 render/门保证，不陈列行级正反例；完整契约见 `${TASK_PLANNER_ROOT}/references/format-contracts-full.md`。
后：- **render 型契约**（6 条）：格式由 render/门保证，不陈列行级正反例；完整契约见 `${TASK_PLANNER_ROOT}/references/format-contracts-full.md`。

### 示例 update 负例断言骨架 · update 负例断言骨架
- **格式**：bash
- **对应 VC**：VC2

**完整示例（可直接查看）**：

仿 selftest-contract-writer-split.sh:159-164 CW-12 模板；组4 新增 CW-14；拒收未落盘另补 check

**可复用模板（占位符版）**：

# CW-14 [F4] update 整对象替换也走入口校验（与 CW-12 set 同口径）
u_rc=0
python3 "$PLANCTL" update --plan-dir "$PLAN_DIR" --section s_units --id S1   --json '{"id":"S1","executor":" "}' >"$TMPDIR_ST/u.out" 2>"$TMPDIR_ST/u.err" || u_rc=$?
check "test $u_rc -ne 0 && grep -qF '入口校验拒绝写入' "$TMPDIR_ST/u.err""   "组4: update executor=' '（纯空白）被拒收 rc!=0(rc=${u_rc})"

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: F4 接线与 update 旁路负例
- **Status:** complete
- **Started:** 
- **Executor:** code-assistant(haiku-1)
- **R 锚定**：R1
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC1（Phase 1 验证契约映射）
- [x] V-1.2: VC2（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] F4 cmd_update 接线（normalize_entry 后、赋值前调 check_entry；fields=payload 显式供值键（归一别名）） | code-assistant(haiku-1) | skills/task-planner/scripts/planctl.py | bash skills/task-planner/scripts/selftest-contract-writer-split.sh 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |
| S2 | [P1] update 旁路负例 selftest（组4 新增 CW-14 update executor 空白拒收 + 未落盘 + 合法对照） | code-assistant(haiku-1) | skills/task-planner/scripts/selftest-contract-writer-split.sh | bash skills/task-planner/scripts/selftest-contract-writer-split.sh 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

### Phase 2: m-3 两条契约 retype 与销账登记
- **Status:** complete
- **Started:** 
- **Executor:** code-assistant(haiku-1)
- **R 锚定**：R2
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC3（Phase 2 验证契约映射）
- [x] V-2.2: VC4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] 两条契约 retype data+entry_check（writer=render→data；pattern 改可编译正则；补 entry_check；tier 仍 advisory；sync 刷 sha） | code-assistant(haiku-1) | skills/task-planner/spec/format-contracts.json | python3 skills/task-planner/scripts/spec-contract.py check 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |
| S4 | [P2] D3 扩展与 F4 销账登记（planctl add findings/decisions 登记 mini-tier 维持 render 理由与 F4 接线完成） | code-assistant(haiku-1) | plans/task-f4-m3-fix-20261207/findings.md | grep -n 'D3' plans/task-f4-m3-fix-20261207/findings.md | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

### Phase 3: 终验与合并收口
- **Status:** in_progress
- **Started:** 2026-12-06T21:01:15Z
- **Executor:** code-assistant(haiku-1)
- **R 锚定**：R3
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC5（Phase 3 验证契约映射）
- [ ] V-3.2: VC6（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] 终验与合并收口（全量 selftest + check-complete + lean-refine + 合并 master + 清理 worktree） | code-assistant(haiku-1) | plans/task-f4-m3-fix-20261207/ | bash skills/task-planner/scripts/check-complete.sh plans/task-f4-m3-fix-20261207/task_plan.md 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 41da4f0c8c09 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | b7d9f855b3a3 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 94791e42ae47 |  |  |  |  |
| SRC-13 | plans/task-f4-m3-fix-20261207/findings.md | agents-path | pending | c03f0367a5d3 |  |  |  |  |
| SRC-14 | plans/task-f4-m3-fix-20261207/knowledge-brief.md | agents-path | pending | 737641deffa0 |  |  |  |  |
| SRC-15 | plans/task-f4-m3-fix-20261207/notepad-learnings.md | agents-path | pending | 908ce1a0d8da |  |  |  |  |
| SRC-16 | plans/task-f4-m3-fix-20261207/plan-state.json | agents-path | pending | 65c16eccd3d9 |  |  |  |  |
| SRC-17 | plans/task-f4-m3-fix-20261207/task_plan.md | agents-path | pending | 34dc25106b15 |  |  |  |  |
| SRC-18 | plans/task-f4-m3-fix-20261207/verification.md | agents-path | pending | 024c823a7619 |  |  |  |  |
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
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | e54f42c0b7f7 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:2 | 机判=grep -F "writer" AGENTS.md → rc=0；反向面=直改部署位即 FAIL | 41da4f0c8c09 |  |  | S0,S1,S2,S3,S4,S5 | PASS |
| SPEC-2 | CLAUDE.md | CLAUDE.md:2 | 机判=grep -F "planctl" CLAUDE.md → rc=0；反向面=手写派生视图即 FAIL | 97c282c9cf4b |  |  | S0,S1,S2,S3,S4,S5 | PASS |

## Current Phase
Phase 3

## Next Step
▶ 现在做（未执行不得结束回合）：完成 P3；命令：python3 /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/planctl.py phase-done --plan-dir /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/plans/task-f4-m3-fix-20261207 --id P3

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
| P1 | update 绕过入口校验致坏值入库，attest 才爆形成返工环 | 8 | 4 | 7 | 224 | S1 接线 + S2 CW-14 update executor 空白拒收断言 |
| P2 | retype 后正则散文不可编译致入口校验失效 | 6 | 3 | 5 | 90 | S3 写可编译正则并跑 spec-contract check + selftest 组1 writer 断言 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 用户 2026-12-07 裁决范围=F4+m-3 全修；43B 余量不主动消耗，顶层 set 披露无独立证据不纳入 | 用户 AskUserQuestion 选择 F4+m-3 全修；锚=plans/task-f4-m3-fix-20261207/user-session-log.md:46（#2 逐字原话） |
| 方案 A（保守全修）获批：两条 advisory retype data+entry_check、tier 不变；mini-tier 维持 render 登记扩展；无瘦身 | 用户选择方案 A；锚=plans/task-f4-m3-fix-20261207/user-session-log.md:54（#3 逐字原话）+ skills/task-planner/scripts/selftest-contract-writer-split.sh:22（组4c 断言清单） |
| mini-tier-conditions 维持 render 扩展说明：无 planctl 分节字段可挂，顶层 set 提前 return（planctl.py:842-874）且用户已排除该通道 | check_entry 单字段分节匹配无法覆盖 mini-tier；锚=skills/task-planner/scripts/planctl.py:842（顶层 set 提前 return）+ format-contracts.json:224（mini-tier 维持 render） |
| [plan-mode:approved] artifact=方案A保守全修（用户 AskUserQuestion 两次批准：范围 F4+m-3 全修 → 方案 A） | brainstorming 实物+方案卡已获批准；锚=plans/task-f4-m3-fix-20261207/plan-state.json:400（output_examples 三条实物）+ plans/task-f4-m3-fix-20261207/user-session-log.md:54（#3 批准） |
| [template-select] general 兜底：skill 内聚机制改造（契约分型/入口校验接线），非内容管线变体族，无适配的项目级 plan-template 场景 | skill 机制类任务 general 兜底判例链；锚=skills/task-planner/scripts/check-tier-consistency.sh:167（template-select 门）+ AGENTS.md:1 |

## 📎 领域模板原文附录（仅供参考；权威判据以 JSON 结构化段+机器门为准）
> # Task Plan: task-f4-m3-fix-20261207
<!-- 渲染契约(task-tplrender-20261024)：{{VAR}} token 由 init-session.sh render_template() 脚本渲染（task-id/任务名/日期/路径）；planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架仅供 init，正式数据经 planctl add/set 写入 plan-state.json 后 render 派生本视图——直接填写会在首次 render 被覆盖；领域段(task-json-template-20261125)：JSON 模板为源；plan-state.json 的 template_doc/template_checks 为权威，task_plan.md 为 render 派生视图；template_body 仅旧计划兼容（deprecated）-->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/task_plan.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 planctl set --section template_checks ... -->
<!-- template-lineage: level=base spec_version=2 -->
<!-- ===== frontmatter 头（Rule 16 选模板 + Rule 34.1 门控 + Rule 38.7 执行通道分级）=====
  选定 variant 后 template_type 填所选类型名（白名单=/home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/templates/variant/*-type.md 动态派生，见 check-template-type.sh）；general=通用回退（恒合法，Rule 34.1）
  plan_tier ∈ {standard, mini}（Rule 38.1，mini 四条件机器判定）；execution_lane ∈ {L0, L1, L2}（Rule 38.7，缺省 L1；L0 禁滥用见 38.7 末段）
  check-template-type.sh 三形态之一：行首 `^template_type:`（本块）/ 表格行 / HTML 注释；本块用行首形态 -->
<!-- template_meta: {"type": "general", "name": "通用计划", "summary": "任务计划通用骨架与回退档，含需求原文抄录、根源覆盖、不变量、验证契约、双轮质检与 Phases 等完整区块。", "scenarios": ["通用任务规划", "无匹配 variant 时的通用回退", "复杂多阶段任务规划", "跨模块/跨文件任务编排"], "features": ["用户需求原文抄录", "根源覆盖表", "不变量与规范基线", "Verification Contract", "Phases 与 FMEA 规划"]} -->
template_type: general
plan_tier: standard
execution_lane: L1
<!-- 
  WHAT: This is your roadmap for the entire task. Think of it as your "working memory on disk."
  WHY: After 50+ tool calls, your original goals can get forgotten. This file keeps them fresh.
  WHEN: Create this FIRST, before starting any work. Update after each phase completes.
-->

> ## 🎯 用户需求原文（Rule 51.1 — 逐条抄录，禁转译/缩写/合并）
<!-- 2026-10-05 task-v131：Rule 51.1 计划侧载体（审计 H-3 清账）。R 行=用户原话逐条编号抄录；映射=每条核心需求 ≥1 VC；缺区块或缺映射=计划无效先回炉（51.1/51.2） -->
<!-- 2026-10-07 task-v143：Rule 58.4 手段/目标二分——每条 R 行末尾标注 [手段] 或 [目标]；[目标] 行必须映射 ≥1 条「问题解决判据」VC（核心问题的可观察解决证据，非手段产物完成）；目标型任务终验必填「🎯 核心目标达成裁决」区块（58.5） -->

- **R1**: 「<用户原话第 1 条，逐字抄录，禁转译>」<sub>（[手段]/[目标]）</sub>
- **R2**: 「<按需增行>」<sub>（[手段]/[目标]）</sub>

> ### R→VC 映射（Rule 51.2 验证机制先行）
| R | 映射 VC | 覆盖判据（可观察证据形态） |
|---|---------|---------------------------|
| R1 | VC-1 | <判据：计数=0/文件在位+绝对路径/命令输出形态> |

> ### 🗣️ 用户会话逐字记录（Rule 80 — 只写不改专档指针）
<!-- 2026-10-11 task-v169（Rule 80 落地）：用户会话逐字记录专档指针区块——用户需求与对话内容逐字落档 plans/task-f4-m3-fix-20261207/user-session-log.md（只写不改，append-only）；本区块纯静态（专档路径+铁律+恢复协议，禁条目计数/首末条目标记类需随记录更新的可变内容——改 task_plan.md 即 [PLAN TAMPERED] 与 attest 哈希锁冲突） -->
- **专档路径**：`plans/task-f4-m3-fix-20261207/user-session-log.md`（模板 = /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/templates/user-session-log.md）
- **只写不改铁律**：条目 append-only；已写条目冻结，禁修订/删除/改写（Rule 80.2）
- **恢复协议**：会话恢复/上下文压缩后先读专档（#1 至最新条目），再读 task_plan.md（目标/验收/下一步）
- **理解镜像**：每条逐字条目后同号配对「理解镜像」块（Rule 80.7；非权威对照面，冲突以逐字原文为准）

> ## 🧭 指令理解迭代草稿（Rule 28.2.2 — 执行前方向对齐｜粗稿非定稿）
<!-- 3-4轮：用于暴露理解与方向、便于早纠偏；明确任务不因本模块新增阻塞确认，歧义/多候选(典型3-4)才选项确认（28.3）；与28.2.1执行思路复述分工 -->
- **① 原始指令复述（锚）**：<逐字/等价复述，冲突以 user-session-log 原话为准>
- **② 模型理解（理解1）**：目标/对象/范围/约束/验收期望；**不做什么**：<排除项>
- **③ 思路与候选（思路2）**：推导与可选路径；**歧义门控**：`明确-按默认路径` / `歧义-待确认`（列 2-4 选项+推荐+理由）
- **④ 大体执行方向（思路3/4）**：阶段/步骤预判与验收口径（草稿，非计划外承诺；后续以计划/VC 为准）

> ## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
<!-- 2026-10-05 task-v131：Rule 53.1 载体。结果级需求（确保质量/性能/可靠类）必须分解生产管线逐工序审计缺陷面；
     非结果级（单点动作）任务须写「不适用（非结果级需求）」+ 一句定性理由（53.1 禁裸豁免，attest/终验可核；
     与 init-session.sh 注入版脚手架注释同口径） -->

| 工序 | 缺陷面 | 修复点 | VC |
|------|--------|--------|----|
| <工序 1> | <此工序削弱该结果的缺陷/缺口，无则"无"> | <修复 S-unit/Phase> | <VC-n> |

<!-- plan_tier: standard -->

> ## 🔒 不变量声明区（Rule 73.3 — 声明后改动须走 73.2 对齐三问）
<!-- WHAT: 任务要素显式分三态——不变量(锁)/可变量(自主调+登记)/学得量(只入 findings、禁反写不变量)。
     WHY: 用户 R2「强化四文件，确保哪些不变/哪些可变/哪些学得」；无声明=执行期风格/范围漂移无对照物（R1 实证）。 -->
| 三态 | 条目 | 来源锚 |
|------|------|--------|
| 🔒 不变量 | <Goal/VC 表/用户需求原文 R 条目/风格与质量约束，逐条列> | <task_plan.md 对应章节锚> |
| 🔀 可变量 | <执行细节/工序排期/工具选型/S-unit 拆分> | - |
| 📈 学得量 | <执行期新事实/教训/锚点→findings.md/notepad-learnings.md；禁反向改写不变量> | findings.md |

> ## 🔒 规范基线（Spec-Baseline，Rule 51.15 — 含已确立硬约束时必填）
<!-- 2026-11-19 task-spec-baseline-freeze-20261119：把「已确立且影响验收的业务硬约束」登记为受管基线。本区块随 task_plan.md 纳入 attest SHA-256 锁（Rule 20.1），修改/放宽/删除=[SPEC-BASELINE TAMPERED] P0。区间型必须同时登记上下界（如 4s≤单镜≤12s），禁只写单边——单边口径=无下限，是 3s 过审的机制根因。无硬约束的任务填一行「none（经确认本任务无已确立硬约束）」。四环消费：派发携带 22.4e / 复检回归 103.3b / 返工续写回归 106.7 / 终验门 84.15。 -->
<!-- 维度=开放标签，经 .source-registry.tsv 声明，机制零枚举（Rule 114.0）。 -->
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---------|-------------------|------------------|-----------|------------|
| <如 SPEC-DUR-01> | <如 单镜头时长 4-12s> | <弧规格:5 / skill:53> | <4s≤单镜≤12s；越界即FAIL，禁NOTE豁免> | <sha256 或 n/a(文本片段)> |
2026-11-24 task-session-regression-20261124：修改既有文件的任务，把必保事实以 `MK<n>` 登记在本表——四列对应：目标文件（`spec_id` 列写 `MK<n>` + 目标文件路径）/ 字面片段（`约束原文(verbatim)` 列写必保事实词原文）/ 真源锚（`来源锚(path:line)` 列写派发材料包或事实源出处）/ sha（`来源 sha256` 列写片段摘要或 n/a）；`双向判定式` 列写固定串查证式（如 `grep -cF` ≥1）。
确无可保事实时登记 `MK-NA` 并写明理由，格式：`MK-NA | 无既有事实需保（理由…） | n/a | none(固定串查证不适用) | n/a`；禁止留空。
MK 与 `MK-NA` 均在计划期登记并随 attest 锁定（Rule 51.15 基线锁定口径）。

> ## 📦 进度产出基线（Rule 111 进度产出防倒退）
<!-- Rule 111（2026-11-20 task-antiregress-tplgov-20261120）：存在项目级进度/产出基线候选时计划期必登，禁止拆东墙补西墙。来源=对项目关键产出/能力面盘点（如模板数与结构、规则编号面、selftest 基线、部署位状态、核心流程可用性）。本区块随 task_plan.md 纳入 Rule 20.1 SHA-256 attestation 锁定面（同 51.15 口径）；执行期修改/放宽/删除已登记项须 STOP→用户显式授权→Decisions Made 登记→更新基线→重跑 attest 重锁。无候选须显式填写 none-justified（附理由），禁静默遗漏。 -->
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|--------|------------|---------------|------------|------|
| <如 B-01 模板数量与结构> | <动工前可复核快照/证据锚> | <关键产出与指标> | <禁止删除/降级/替换项；净效果<0 禁止> | <已登记/已回填/none-justified> |

> 无候选时：在上表填一行 `none-justified | <理由> | n/a | n/a | 已登记`（禁止留空/静默省略）。

> ## Goal
<!-- 
  WHAT: One clear sentence describing what you're trying to achieve.
  WHY: This is your north star. Re-reading this keeps you focused on the end state.
  EXAMPLE: "Create a Python CLI todo app with add, list, and delete functionality."
-->
[One sentence describing the end state]

> ## 🔍 Code Review 配置

<!--
  设计代码修改类任务：将下方值改为 required
  纯调研/文档/规划类任务：留空或写 n/a
  默认按 template_type 机制画像自动判定（Rule 37 + template-mapping.md §九）：代码组默认 required，内容组默认 n/a，通用组未声明时按通用守卫；显式声明优先于画像默认值
-->
| 字段 | 值 |
|------|-----|
| `code_review` | `n/a` / `required` |
| `session_id` | `<uuid>` | 启动时生成,注册表追踪 |
| `worktree_path` | `<path>` | §十一 隔离决策已有字段 |
| `scope_files` | `[paths]` | 从「执行范围限制」解析,并发检测基础 |
| `interaction_mode` | `ask` / `silent`（可省略，缺省回落 config.json#interaction_mode） | Rule 28 交互模式：ask=关键决策点给选项；silent=静默+静默决策清单登记 |
| `对齐审查` | `[登记]` | Rule 42.6 消费：任务产出或更新的文档在完成前跑 alignment-review 对齐审查（标准收尾流程）;文档更新前跑版本一致性校验（未经校验不追加）;变更记录随交付物落盘;mini 档豁免（42.6.4） |
| `自动超时默认项` | `[询问点: 默认选项/超时值]` | Rule 44 消费：本任务所有 2+ 选项询问点逐个登记默认选项（推荐项）与自动超时时长（默认 5 分钟,可覆盖）;低区分度选项（产出一致仅步骤/耗时差异）不询问、直接裁决并登记理由（44.2）;用户超时未答复按默认选项自动执行+登记自动裁决记录五要素（44.3）;mini 档豁免（44.4） |
| `new_rule` | `<NN>` / 留空 | Rule 20.6：本任务新增 Rule 编号时填写（attest 自动预留+查重；无则留空） |
| `质量审查工具` | `[检测结论]` | Rule 42 消费登记（42.4）：任务涉及质量审查面时按 42.2 四级检测（含内置 review-library 兜底池）,填 技能名/既有 agent 名/待补充 S-unit 指针;缺口按 42.3 补建并登记 S-unit;执行期必须用登记工具;mini 档豁免（42.5） |

> ## ✅ Verification Contract（目标完成判定标准 — 全部通过 = 完成）

<!--
  WHAT: 任务执行完毕 ≠ 目标完成。此表确保每一步有可验证证据。
  RULE: 每个 phase 完成后对照 VC 编号复验；phase 全部 complete ≠ 通过终验。
  FORMAT: VC-N 是客观判定标准（可测试/可追溯/不依赖主观判断）。
  V-N: goal-gate.md 规定「≥5 条 VC + 每 phase ≥2 条 V-N（映射到 VC 编号）」；
       在每个 Phase 段（`### Phase N` 的 - **Status:** 行前）补 `- **V-N:**` 占位行，
       填写本 Phase 验收映射的 VC 编号（≥2 条，如 `VC-1, VC-2`；对应逐条验收记录在
       /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/templates/verification.md 的 `V-N.N` 项，映射目标须为已定义 VC 编号）。
       check-complete.sh 终验 VC-GATE 段机械校验（config.json vc_gate_enforce，默认 warn）。
-->

> **验证独立性**：本计划验证动作默认由独立子代理执行（Executor 字段可填 V-类执行体），主进程既有上下文自测不作为有效验收（Rule 33.3 延伸）

| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|----------|----------|---------------|
| VC-1 | [交付物可观测要求 1] | [运行命令 / 检查文件 / 查看输出] | [路径或命令] |
| VC-2 | [交付物可观测要求 2] | [同上] | [路径或命令] |
| VC-3 | [交付物可观测要求 3] | [同上] | [路径或命令] |
| VC-4 | [边界条件通过] | [同上] | [路径或命令] |
| VC-5 | [无回归破坏] | [同上] | [路径或命令] |

**终验规则**：
- 全部 VC 通过 → outcome: **COMPLETE**
- VC 通过但有已知遗留缺陷 → outcome: **PARTIAL**（列出 + 建议后续）
- ≥1 VC 失败且重试 3 次无效 → outcome: **BLOCKED**（升级用户决策）

> **注意**：若 `code_review: required`，终验前必须先通过 Code Review Gate（详见 SKILL.md），否则不得标记 COMPLETE。


> ## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）

> **规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
> **执行体**：Skill("research-channels")；第 0 步 `bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/project-inventory.sh --check`；一键四层 `bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/research-sweep.sh --layers local,history,corpus`（留 META 证据）
> **产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）

| 调研点 | 通道层(0索引/1声明源/2历史/3corpus) | 本地锚(path:line/corpus:/history:) | 结论 |
|---|---|---|---|
| <na+理由 或 按通道层填写> | | | |

> ## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）

> **规格**：Rule 75.3（现成方案优先）· 75.4（GitHub 优先）· 75.10（降级链）· Rule 130（调研先行与来源等价）
> **执行体**：Skill("plan-research-router")（Web/GitHub 路由）（降级链以 SOP 为准，禁双源复制）
> **轮子检查**：候选落 research[]：note 含 [wheel-check] + decision=reuse|adapt|build + source 可解析锚（F7 门校验 enforce）
> **不可用兜底**：`probe-channel.sh --channel network` 留 UNREACHABLE → 允许参考等价（内仓判例锚 / [unverified-reference] 标注），禁凭无锚记忆断言
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）

| 调研点(现成方案候选) | 外部锚(URL/库名/issue) 或 参考声明 | 决策(reuse/adapt/build) | 理由 |
|---|---|---|---|
| <na+理由 或 填写> | | | |


> ## 🧩 输出示例与格式契约（Rule 113 — 凡声明输出格式必给可直接查看的完整示例）
> **展示义务（Rule 113.10 · 项目级强制）**：先向用户展示至少一个完整产出示例实物（真实路径/可读代码块 + 同结构占位模板 + 审查命令与预期输出），再写条款；权威形态=`examples/json-template-upgrade/review.md`；禁仅标题 token。
<!--
  WHAT: 让用户与执行体在计划期就能看到产出长什么样；根治「说输出 JSON 却不给 JSON 实例，执行产出与计划完全相背」。
  RULE: Rule 113.1-113.4；示例写入 plan-state.json.output_examples（planctl add --section output_examples），本区块由 planctl render 全量派生；禁止只改本 MD（下次 render 覆盖）。
  FORMAT: 每条示例含 id/交付物/格式/完整示例 fenced 代码块/同结构占位符模板/对应 VC；禁「略/同上/TBD」。
-->

> **强制**：本计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown 表格 / CSV / 文件树 / API payload 等），必须在此给出至少 1 个完整可读示例 + 1 个同结构可复用模板，并映射至少 1 个已存在 VC。无格式交付物写 `none-justified（理由）`，禁留空。

| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | article.json | JSON | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

> ### 示例 OE-1 · article.json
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

> ## 🛡 双轮质检与同步完整性声明（Rule 103 — 计划期设计位，standard/full 必填，mini 豁免）
<!-- task-dualqc-20261104 新增：双轮质检机制在计划阶段显式设计——派发型实质产出 S-unit 默认两道检核（第一轮执行体自审 103.2 checkpoint 自审段；第二轮主代理派全新子代理独立复检 103.3，档位升一档 103.4、复检任务书简洁五要素 103.5）；多文件变更集（≥2 受管文件）Phase 翻转前过 103.6 同步完整性审查（关联面推导四族→同步核对清单全绿）。豁免面=103.7，逐 S-unit 登记理由；mini 档整体豁免。 -->
| 登记项 | 值 |
|--------|-----|
| 双轮质检适用面 | （派发型实质产出 S-unit 清单或「默认全适用」） |
| 豁免登记 | （逐 S-unit+豁免理由；无则写 none） |
| 多文件变更集预判 | （预判触发 103.6 核对清单的 Phase/S-unit；无则写 none） |


> ## 🎯 核心目标达成裁决（Rule 58.5 — 含目标型需求([目标]标注)的任务终验必填）
<!--
  WHEN: 终验时填写;含 [目标] 标注需求（下方 R 行）的任务必须在交付前出三态裁决
  WHY: Rule 58.5 完成裁决门——「分析报告已交付」不等于「问题解决了」;not-solved/partial 禁止标 COMPLETE
  载体: 58.4 手段/目标二分在需求原文区逐条标注 [手段]/[目标];本区块回收目标型需求的解决状态
-->
| 字段 | 值 |
|------|-----|
| **目标型需求** | （R 行编号，如 R1/R3） |
| **裁决** | `solved` / `partial` / `not-solved`（三选一必填） |
| **解决证据锚** | （file#锚点/取证记录行；solved 必填） |
| **未解决面+原因** | （partial/not-solved 必填） |
| **已排除路径** | （not-solved 必填：试过什么+为何不行） |
| **下一步建议** | （not-solved 必填：可执行的下一步）（按 Rule 70：对象路径+看点+动作） |

> 纯手段型任务（用户只要动作/产物，无问题待解）可填 `n/a（纯手段型任务）`——须与需求区标注一致，禁裸豁免。

> ## 🎯 Goal 单元表（Rule 66.1 — 规划获批后任务单元固化；standard/full 必填，mini 档豁免）
<!--
  WHEN: attest 获批后立即填写（自动分解：S-unit/Phase → goal 单元映射）
  WHY: 用户 2026-10-09 裁决——任务分解后逐格固定为「任务名+目标+完整验证方式」，
       执行按 goal 逐个推进（66.3），/goal 目标模式完成审计的证据源（66.2 映射供料）
  列契约（66.1 六列）: goal-id(G1..) | 任务名(≤8字) | 目标(≤1句) | 完整验证方式(命令+判据/路径+关键行/diff形态,三选一必具其一) | 对应 S-unit/Phase | 状态(pending/complete)
  状态机: pending → complete(仅 66.3 三证据齐备后翻格,同步 progress.md [goal:Gn] 证据行)
-->
| goal-id | 任务名 | 目标（≤1 句） | 完整验证方式（可复现） | 对应 S-unit/Phase | 状态 |
|---------|--------|--------------|------------------------|------------------|------|
| G1 | <示例> | | <命令+判据 或 路径+关键行> | S1/Phase 1 | pending |

> ## ⚠️ 执行范围限制（强制 - 只操作列表内的文件）

<!-- 
  🚫 禁止发散规则:
  - 只操作本列表中明确列出的文件
  - 未在列表中的文件一律不碰
  - 如需扩展范围，必须获得用户授权
-->
| 类别 | 允许的文件 | 禁止 |
|-------|------------|------|
| 源码 | [明确列出，如 src/a.ts, src/b.ts] | 其他 .ts 文件 |
| 测试 | [明确列出，如 tests/*.test.ts] | 其他测试文件 |
| 配置 | [明确列出，如 package.json] | 其他配置 |
| 文档 | [明确列出，如 README.md] | 其他文档 |

**执行前自我检查:**
- [ ] 这个文件在上面的列表中吗？
- [ ] 这个修改对完成任务有必要吗？
- [ ] 用户明确要求我做这个修改吗？
- 全部 Yes → 可以执行 | 任一 No → 先问用户（问询按 Rule 70 四要素）

> ## 📋 变更标注表（Rule 74.3 — 修订方案必填，无表=无效方案）

<!--
  WHAT: Rule 74.3 变更标注表 — 任何对既有文件/条目的变更，制定方案时逐条登记（编号/对象+锚点/类型/吸收判定/依据/执行动作）。
  WHY: 落实 74.2 三判门（增量默认·替代四条件·删除授权）留痕；无表=无效方案禁入执行（74.3b），表兼验收清单（74.3c）。
  WHEN: 制定修订方案时填写；用户新指令到达时先逐条转标注行再动任何文件（先标注后执行，74.3d）。
-->

任何对既有文件/条目的变更，制定方案时在此逐条登记；本表兼任验收清单（执行后逐行勾核，新增而产物缺失/增量而旧内容被改=FAIL）。用户新指令到达时先转标注行再动任何文件——先标注后执行。

| 编号 | 对象（文件+锚点） | 类型（新增·修改·删除·更新） | 吸收判定（增量·替代·删除） | 用户原话（逐字） | 依据（证据） | 执行动作 |
|------|------------------|---------------------------|-----------|----------------|------------------------|---------|
| CA-1 | <示例: 文件:锚点> | 新增 | 增量 | <用户原话> | <证据> | <执行动作> |

> ## 📚 必要知识储备（任务知识库对齐 — 开工前必填）

<!--
  WHAT: 本任务依赖的知识源清单(规范/官方文档/内部知识库/文献/图书)。
  WHY: 对齐任务知识库 — 凭记忆硬写是返工与造谣的首要来源;开工前确认知识源可获取。
  WHEN: 计划创建时填写;Phase 1 开工前逐项确认「已确认」列;必读项缺失 → STOP 记入 Errors Encountered。
-->
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。

| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|------|-----------|--------------------------------|---------|--------|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |

**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。

> ## ⚠️ 核心问题定义（强制 - 任务开始前必须回答）

<!-- 
  在开始任何任务前，必须明确回答以下问题：
  1. 核心问题是什么？
  2. 解决这个问题后，结果能交付吗？
  3. 解决这个问题的方法是什么？
-->
**核心问题**: [解决这个问题后，结果能交付吗？]

**核心问题判断**:
- [ ] 核心问题解决后，产品/结果能交付吗？
- [ ] 核心问题不解决，其他工作都白费吗？
- [ ] 核心问题的解决方法是清晰的、可执行的？

**如果无法回答核心问题，禁止开始任务！**

> ## 🔍 调研需求与检索计划（Rule 75.1 — 计划期调研需求三态分析）
<!-- Rule 75.1 载体：计划期为每个子目标/S-unit 强制标注调研三态之一。NET-* 条目必登记关键词+渠道+产出形态。
     豁免：mini 档任务整体豁免（Rule 38.3 区块白名单同口径）；纯机械 S-unit 默认 LOCAL-ONLY 无需逐行标注 -->

| S-unit/子目标 | 三态 | 检索关键词（≥2） | 检索渠道（63.2 四步链） | 预期产出形态 | 网络解难评估（R5） |
|---------------|------|------------------|--------------------------|--------------|-------------------|
| <S-unit id> | LOCAL-ONLY / NET-RESEARCH / NET-DATA-DEPENDENT | <关键词1>、<关键词2> | WebSearch / Doc Search Agent / research-assistant / GitHub CLI / Forum Search Agent | <findings 小节 / 现成实现 / 媒体参考> | <是/否/不适用> |

> 三态判定：LOCAL-ONLY=本地数据可完全解决（纯机械/簿记/既定步骤）；NET-RESEARCH=需网络调研补充知识/方案/报错解法；NET-DATA-DEPENDENT=必须接入网络数据（实时信息/外部 API/媒体参考/现成实现）。无 NET-* 条目且无豁免声明=计划不完整（check-plan-dispatch 机器校验）。

<!-- Rule 115 通道接线（2026-11-26 task-research-channels-20261126）：调研第 0 步=project-inventory 索引；五层通道失败纪律=当轮换层+留证据，五层穷尽才可声明受限。 -->
| 通道层 | 入口/命令 | 失败纪律 | 证据锚 |
|--------|-----------|----------|--------|
| 0 索引 | `bash <skill>/scripts/project-inventory.sh --root <root> [--check]` | 索引缺失/失败→记录后进声明源扫描 | `[inventory]` |
| 1 声明源扫描 | spec-scan / `.source-registry.tsv` 命中源 | 未命中/失败→进历史层 | `[source-scan]` |
| 2 历史 | plans 历史 / history-miner；**路径当前缺失→Git VCS 取证（L4.5：`git log --all --full-history` / `--diff-filter=D` / `git show <sha>:<path>`，或 `research-sweep.sh`）** | 未命中/失败→进知识库层 | `[history]` / `[hist:]` |
| 3 知识库/corpus | 项目知识库/corpus 检索 | 未命中/失败→进外部层 | `[corpus]` |
| 4 外部 | plan-research-router / WebSearch 降级链 | 失败→换下一外部通道；五层穷尽才可声明受限 | `[external]` |

> ## 🔍 证据面清单（Rule 58.1 — 调研/分析/评估/归因类任务计划期必填）
<!--
  WHEN: 计划创建时填写（适用判定:产出=结论/判断/建议/原因解释的任务）
  WHY: Rule 58.1 证据面清单——下结论前三类基线证据面缺一不可,防「无对标就下结论」(用户 2026-10-07 判例:竞品分析没做就归因流量问题)
  豁免: 纯执行类任务(单点动作)填 `n/a（纯执行类）`;对标面豁免仅限 58.2 两种登记理由,禁裸豁免
-->
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚（54.5 格式） | 状态 |
|--------|------------------|---------|---------------------|------|
| ① 自身样本 | （自身内容/产品/数据） | | | ☐ |
| ② 对标样本（58.2 强制） | （竞品/同类成功案例/历史基线，≥1 个可指名） | | | ☐ |
| ③ 外部约束 | （平台规则/市场环境/算法机制） | | | ☐ |

> 归因类结论（为什么没流量/为什么不如人）在 ② 未完成第一手取证前禁止产出（58.2 无对标取证=无据结论）。

> ## Current Phase
<!-- 
  WHAT: Which phase you're currently working on (e.g., "Phase 1", "Phase 3").
  WHY: Quick reference for where you are in the task. Update this as you progress.
-->
Phase 1

> ## Next Step
<!-- 
  WHAT: 单一下一步动作(一句话,可执行)。
  WHY: 恢复会话/上下文压缩后无需推断"接下来干嘛";5Q 第 6 问的答案源;smart 注入块每轮携带本字段。
  WHEN: Phase 状态每次变更时同步刷新(Rule 20.4);完成一个动作后立即更新为再下一步。
  EXAMPLE: "派 code-assistant 修复 src/auth.ts 的 token 空值判断,然后跑 bun test"
-->
[一句话下一步动作]

> ## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
<!--
  WHAT: 逐 Phase 登记命中的 harness 执行工具面与选择理由（Rule 40.1 六类: /workflow 动态工作流、/goal 会话目标、Agent 子代理、卫星技能、MCP/平台工具、机械守卫脚本）。
  WHY: 计划期显式选择最合适的执行工具,替代"默认只有串行 Agent 派发一条路"的隐式决策;记录工具选择的可追溯依据。
  WHEN: 计划创建时（plan-writer）填写;执行期工具变更时回填。
  定位声明: 本区块是 Executor 字段的**上游分析记录,不替代**其委派门控机器事实源地位（check-delegation/check-plan-dispatch 消费面不变）;本区块内禁止出现 Phase/Status/Executor 三形态伪行。mini 档豁免本区块（Rule 38.3 区块白名单）。机器校验边界见 Rule 40.5（LLM 行为面,selftest-tool-selection.sh 静态守护）。
-->
| Phase | 命中工具面（40.1 六类） | 选择理由 |
|-------|----------------------|---------|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

**workflow 编排判定（Rule 40.4）**: [命中 39.8 激活条件（独立并行 ≥3 S-unit 可 fan-out / 长链编排型 / 用户点名）→ 登记『CreateWorkflow 路由（39.8 条件命中）』并执行期按 39.8 三件套主动创建；未命中 → Rule 21.4 独立性守门调度（并行默认+声明制）]
**/goal 对齐（Rule 40.3）**: [本计划 Goal+VC 即 session goal 的证据源;如用户已用 /goal 锚定本任务,在执行范围或 Goal 段注明映射;/goal 为用户侧 harness 命令,技能层不可代调]

> ## Phases
<!-- 
  WHAT: Break your task into 3-7 logical phases. Each phase should be completable.
  WHY: Breaking work into phases prevents overwhelm and makes progress visible.
  WHEN: Update status after completing each phase: pending → in_progress → complete
  Executor 字段(Rule 25.1):每个 Phase 必须声明执行体;主进程直做必须写例外理由;选型按 SKILL.md §子代理路由与模型分级路由表;Executor≠主进程的 Phase 必附 S-unit 派发单元表(Rule 22.6,示范见 Phase 3);S-unit 表「执行体」列:默认写"继承"(= Phase Executor),混用模型时逐行写具体 subagent_type(model);check-plan-dispatch.sh 在计划批准时校验(22.6/25.1)
-->
<!-- [2026-12-05 task-research-budget-gate-20261205 S6] Rule 131 调研预算声明为可选行，不进必填面；B1 门只认行首显式声明 -->
<!-- 可选:主进程直做调研须声明预算(Rule 131): - **Research budget:** scan<=3 read<=10;豁免须 findings [research-budget:N/A]+.research-budget-side/<sid>.exempt -->

> ### Phase 1: Requirements & Discovery
<!-- 
  WHAT: Understand what needs to be done and gather initial information.
  WHY: Starting without understanding leads to wasted effort. This phase prevents that.
-->
- [ ] Understand user intent
- [ ] Identify constraints and requirements
- [ ] Document findings in findings.md
- [ ] 知识储备必读项已确认可获取(勾选「必要知识储备」表"已确认"列)
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** in_progress
- **Executor:** explore（mini）
<!-- 
  STATUS VALUES:
  - pending: Not started yet
  - in_progress: Currently working on this
  - complete: Finished this phase
-->

> ### Phase 2: Planning & Structure
<!-- 
  WHAT: Decide how you'll approach the problem and what structure you'll use.
  WHY: Good planning prevents rework. Document decisions so you remember why you chose them.
-->
- [ ] Define technical approach
- [ ] Create project structure if needed
- [ ] Document decisions with rationale
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** 主进程（例外理由:② 计划系统文件维护——Rule 25.3 白名单）

> ### Phase 3: Implementation
<!-- 
  WHAT: Actually build/create/write the solution.
  WHY: This is where the work happens. Break into smaller sub-tasks if needed.
-->
- [ ] Execute the plan step by step
- [ ] Write code to files before executing
- [ ] Test incrementally
- [ ] 规范召回（Rule 93）：每 3 个 S-unit/Phase 翻转主进程 Read ../task-discipline/references/execution-recall-card.md 并 progress 留 [recall] 行；压缩/恢复后第一动作
- [ ] **周期性会话记忆回顾（Rule 93/80.8⑤）**：每完成 3 个 Todo/S-unit（"3/5 步"节奏，config `periodic_review_interval_calls`），主进程重读会话记忆四载体——`findings.md`（结论/纠偏）+ `knowledge-brief.md` §2-§4（知识锚/易错点）+ `user-session-log.md` 尾部 ≤30 行（用户原话锚）+ `progress.md` 本 Phase 尾部（动作/测试）→ ①梳理（当前执行与记忆是否一致）②纠偏（偏移记 `[corrected]`，Rule 65.4）③反思（遗漏/未利用知识回填 findings/kb）④留痕 progress `[memory-review]` 行；与 3f/3g 同拍执行，mini/L0 档豁免
- [ ] **Git checkpoint（git-rework-guard）**：单个 S-unit/大改动完成即 `git add <scope 文件> && git commit`（不等整 Phase），commit message 含 task-id + Phase/S-unit 标识；返工/回退第一动作=`git log --oneline` 定位正确 commit → `git checkout <commit> -- <file>` 精确找回，禁凭记忆重做；方向彻底错=丢弃 wt/task-f4-m3-fix-20261207 分支不污染 master（细则→worktree-isolation.md §4.5）；方向根本错误且阈值命中→弃旧开新(§4.6)：评估归因+用户确认→salvage-manifest 提取有效数据→从基线牵新 wt/task-f4-m3-fix-20261207-rN→新计划 restarted_from 登记，旧计划 outcome=RESTARTED
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** code-assistant（haiku-1）
（示例为代码组画像；非代码任务按 template-mapping.md §九 机制画像选内容类执行体，如 article-writer）

<!-- S-unit 派发单元表(Rule 22.6 — Executor≠主进程的 Phase 计划期必填;每行 = 一次 Agent() 派发;单步 ≤step_max_files(2) 文件 / ≤step_max_lines(100) 行 / ≤step_max_minutes(15) 分钟,超限再拆而非升档;「执行体」列可写"继承"或具体 subagent_type(model);「输入」列在计划期预写材料包 = 路径 + ≤10 行摘要,执行期照单派发)
  机器契约(check-plan-dispatch.sh attest 校验):
  ① 预估时长列一律写 NNmin 格式(先估出可测的时长),逐行数值校验——超限= enforce 档硬阻断拒锁回炉重拆（Rule 59.1，2026-10-08 由 SKIPPED 提示升级）
  ② 输入列文件路径 token 计数 ≤2,超限= enforce 档硬阻断拒锁回炉重拆（Rule 59.1，2026-10-08 由 SKIPPED 提示升级）
  ③ 拆分决策基准 = 预估时间(用户裁决 09-17):写表时先给每行可测的 NNmin 预估,模型据此决定拆不拆,机侧校验行供 review 对照
  ④ ID 列一律纯数字（S1/S2…），禁字母后缀——check-plan-dispatch.sh 数据行正则不认 S2a 式命名，attest 拒锁（task-v076 教训）
  - 粒度三值列 Nf/Nl/Nmin 格式逐行校验,任一超 step_max_files/step_max_lines/step_max_minutes → enforce 拒锁
  - 伴飞技能列非「无」→ 校验对应 SKILL.md 路径存在(Rule 59.2)
  - Rule 68.1 前置依赖列必填,无依赖填 -（多依赖顿号分隔）
  - Rule 96.3 并行硬标注:前置依赖为 - 且独立性四问全 no 的 S-unit ≥2 个 → 必须声明并行组（frontmatter parallel_groups: 组名 + 行内注解 [parallel-group:<组名>];未声明且未按 Rule 68.2 登记全串行论证=计划缺陷,回炉补分析再 attest）
  - Rule 96.7 全局预算(checkpoint):单会话 Agent() 累计 >40 次或 >60min 触发强制 checkpoint 上报,可数单元 >20 须拆多个 ≤10 单元分批计划——防长链返工爆炸（判例 sess_ba603cf5 54 子代理/9h）;公共上下文一次蒸馏传引用(Rule 62.4b),禁每子代理全量回读
  - Rule 104.3 计划期标注：类别以目标列内（An）前缀标注（A1-A7 / 47.2 具名 / LOCAL 纯执行）——S-unit 表为 10 列固定列序（ID/目标/执行体/输入/验收/预估时长/粒度/伴飞/前置/状态，check-plan-dispatch.sh $4/$5/$7/$8 定位），禁增列、禁单元格管道转义
-->
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|----|------------|------------------------|-------------|---------|------|------|------|------|------|
| S1 | (A6) | 继承 | | | ≤15min | 1f/30l/15min | 无(示例) | - | pending |
| S2 | (A7) | 继承 | | | ≤15min | 1f/30l/15min | 无(示例) | - | pending |

> ### Phase 4: Testing & Verification
<!-- 
  WHAT: Verify everything works and meets requirements.
  WHY: Catching issues early saves time. Document test results in progress.md.
-->
- [ ] Verify all requirements met
- [ ] Document test results in progress.md
- [ ] Fix any issues found
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** code-runner-agent（mini）

<!-- Executor≠主进程的 Phase 必附 S-unit 表（Rule 22.6；模板 CA-3 判例 task-tpl-verify-fix-20261113） -->
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|----|------------|------------------------|-------------|---------|------|------|------|------|------|
| S1 | (A6) <示例> | 继承 | | | ≤15min | 1f/30l/15min | 无 | - | pending |

> ### Phase 5: Delivery
<!-- 
  WHAT: Final review and handoff to user.
  WHY: Ensures nothing is forgotten and deliverables are complete.
-->
- [ ] Review all output files
- [ ] Ensure deliverables are complete
- [ ] Deliver to user
- [ ] 全文档收尾回读梳理记录（Rule 84.14）：全量回读六文档体系→五维互洽→偏移迭代→收敛出口（连续一轮零新发现）后才出 outcome
- [ ] 归档计划：check-complete exit 0 后先 `bash <skill>/scripts/set-active-plan.sh --clear` 再 `bash <skill>/scripts/archive-plan.sh task-f4-m3-fix-20261207 --root <plans根>`（Rule 81；守卫拒绝时登记理由不强移）
      <!-- task-kb-auto-capture-20261022 增：收尾主动触发——归档与知识提取为收尾默认动作，勿依赖人想起手动跑 -->
- [ ] 知识提取入库（条件式：项目存在 scripts/kb-sync-from-plan.sh 知识库机制则必做；不存在则登记「跳过：无知识库机制」）：`bash scripts/kb-sync-from-plan.sh <plan-dir>` 生成 draft → 精炼改名（去 _draft- 前缀、补行号锚、主题化去重）→ `bash scripts/kb-rebuild-index.sh`；条目规范见 knowledge/README.md（项目级 knowledge-brief.md §7 入库回链段，若有）<!-- 路径基准双轨：归档/模板类命令 <skill>/=技能根；kb-* 脚本实体在仓库根 scripts/（项目相对），勿混统一（2026-10-23 task-kb-cr-lits-20261023 CR MAJOR-1 回退） -->
- **V-N:** VC-x, VC-y（本 Phase 验收映射的 VC 编号,≥2 条）
- **Status:** pending
- **Executor:** 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单）

> ## 🛡 防倒退终检（交付/合并前强制）
<!-- Rule 111（2026-11-20 task-antiregress-tplgov-20261120）：交付/合并前对照「📦 进度产出基线」逐项判定。对既有产出的删除/降级/替换须登记消费方影响评估且净效果≥0，否则 BLOCK（禁止拆东墙补西墙，[PROGRESS-REGRESSION] P0）。 -->
| 检查项 | 判定方法（机器/可复核） | 证据锚 | 结果 |
|--------|-------------------------|--------|------|
| 既有能力未削弱 | 对照 📦 基线逐项：无未登记删除/降级/替换 | <grep/diff/路径锚> | <PASS/FAIL> |
| 模板解析兼容 | 模板/守卫解析与既有触点兼容（按任务触点验证） | <命令/输出锚> | <PASS/FAIL> |
| 净效果≥0 逐项对照 | 变更涉及既有产出时：消费方影响已登记且净效果≥0（对照 Rule 111.3） | <登记/证据锚> | <PASS/FAIL/不适用> |
| selftest 同集零增量 | 与动工前基线 FAIL 集对比无新增 FAIL | <baseline/final diff> | <PASS/FAIL> |
| 部署位无漂移 | 部署位与产物逐位对照无漂移（按任务部署机制实测） | <diff=0 清单/锚> | <PASS/FAIL/不适用> |

> 净效果判据（Rule 111）：既有产出的删除/降级/替换须登记消费方影响评估且**净效果≥0**，否则 `BLOCK`（禁止拆东墙补西墙，`[PROGRESS-REGRESSION]`）。

> ## 🔁 收尾回读梳理记录（Rule 84.14 — 迭代环留痕，交付前必填）
<!-- 每轮一行：轮次/发现/处置；连续一轮零新发现才可出 outcome（收敛出口，轮次不设上限）；
     发现面=需求↔目标↔执行↔验证↔知识五维互洽（偏移/遗漏/未利用知识） -->
| 轮次 | 发现（偏移/遗漏/未利用知识） | 处置（修复动作+证据） |
|------|------------------------------|----------------------|
| 1    |                              |                      |

> ## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown（SKILL.md/references/templates）中的历史旁注 / 过期注 / 残留物；**代码文件注释不在清理范围、受保护** | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 同步 | 方案切换残留（changes 段 type=switch 声明的旧方案关键词 → Agent 可读面残留 0 命中）+ 垃圾盘点 | 门① PASS 或 SKIP:<理由>；门② 清单已复核 | progress `[sync-cleanup]`/`[sweep]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释不进 Agent 上下文、便于后期理解，属保护对象，禁止清理。清理范围另含方案切换残留（changes 段 type=switch 声明的旧方案关键词，门① `check-sync-cleanup.sh` 扫描）+ 任务垃圾盘点（`sweep-garbage.sh`，dry-run 默认；判废只 mv trash/）。执行时机：outcome 判定之前、合并回动作之前；mini/L0-lite 轻量档必跑（SYNC_CLEANUP_ENFORCE=warn），其余精简板块维持原豁免。

> ## 🔀 隔离决策（冲突分析 — 实现类默认首选 worktree）
<!-- 
  WHAT: check-conflicts.sh 扫描结果与工作树隔离决策。
  WHY: 本仓多为运行中基础设施(skills/hooks/config 被所有会话实时使用),直接改动可能使功能工作期间半残;
       worktree 隔离 = 改动在副本上完成,验证后原子合并回原分支。
  WHEN: 计划创建时(init 后)运行 check-conflicts.sh 并填写;合并回后更新 merge_back。
-->
| 字段 | 值 |
|------|-----|
| `conflict_scan` | `safe` / `risk`（信号①-⑤ 摘要） |
| `isolation` | `worktree`（实现类默认首选） / `direct`（纯文档/调研或用户否决） |
| `worktree_path` | `<project-root>/tmp/worktrees/task-f4-m3-fix-20261207` 或 n/a(Rule 100:tmp/ 入 .gitignore) |
| `branch` | `wt/task-f4-m3-fix-20261207` 或 n/a |
| `merge_back` | `pending` / `merged(<commit>)` / n/a |

> 契约详见 `/home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/references/worktree-isolation.md`（决策矩阵/生命周期/合并回合约/反模式，按需加载）；触发：填写隔离决策区块、判定 worktree/direct 或执行合并回时；关键词：worktree 隔离 合并回 决策矩阵

> ## 📊 FMEA 预演（规划期 — v063 方法论引入，指针 /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/references/methodology.md §R2）

<!--
  WHAT: 对每个 Phase 枚举失败模式，打 S(严重度)/O(频度)/D(探测难度) 各 1-10 分，RPN=S×O×D。
  WHY: RPN>100 的高风险 Phase 必须预先登记兜底动作（对齐 Rule 22.3 五档兜底链，task-v113 后含 22.3.0 资料先行档），避免执行期临时决策。
  WHEN: 计划创建时填写（高 RPN 项）；纯文档/调研类小任务可写 n/a。
  开关键: config.json#fmea_enforce（默认 warn；enforce 档下 RPN>100 无兜底登记 = 计划无效）。
-->

| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作（RPN>100 必填，对齐 22.3 ①-⑤） |
|-------|---------|---------|---------|---------|-----------|---------------------------------------------|
| Phase 1 | （示例）依赖配置缺失 |  |  |  |  |  |

**填写规则**：RPN>100 的 Phase → 兜底动作列必填（写清走 22.3 哪一档：改派/拆细/降档/主进程接管/AskUserQuestion）；RPN≤100 可留空。本表是规划期预演，执行期实际失败仍走 Rule 22.3 完整兜底链，两者不互相替代。（AskUser/呈报按 Rule 70 四要素）

> ## 🔁 原生 Todo 同步（S1–S5 强制）
<!-- 
  WHAT: 计划文档 ↔ 原生 Todo（TodoWrite / Task 系统）的同步状态追踪。
  WHY: 计划文档是唯一事实源，Todo 是执行视图；不同步 = 执行视图丢失目标。
  WHEN: S1 计划创建后建映射 / S2 Phase 状态变更后紧邻同步 / S3 收到 [plan-sync] 提醒立即回写 / S4 会话结束前终态同步 / S5 用户新指令影响计划后先改计划再重映射 Todo。
-->
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|-------|-----------|--------------|------|
| Phase 1 | ☐ |  |  |
| Phase 2 | ☐ |  |  |
| Phase 3 | ☐ |  |  |
| Phase 4 | ☐ |  |  |
| Phase 5 | ☐ |  |  |

**基线组 B1-B11（S1 建组必含，B1-B5 逐字保留；B6-B8 不动；2026-11-24 task-session-regression-20261124）**：
B1 修改后验证 / B2 Phase翻转校验 / B3 终验VC复验 / B4 收尾回读 / B5 Todo终态 / B6 引擎检测（OpenSpec/Superpowers）/ B7 对齐核查 / B8 worktree核验 / B9 任务开始前备份 / B10 修改后备份 / B11 Git差异分析与处置。
B9 基线快照：`bash <skill>/scripts/git-baseline.sh snapshot <plan-dir>`；B10 检查点：`bash <skill>/scripts/git-baseline.sh checkpoint <plan-dir> --label <id>`；B11 差异分析：`bash <skill>/scripts/git-baseline.sh diff <plan-dir>`。B9-B11 完成判据=sidecar 证据 `<plan-dir>/.git-baseline.json`，非 todo 勾选。
门禁：B6 未留痕不得声称按引擎推进；B8 未勾实现类不得直接改主树；B9 无基线证据=受管写入未完成；B10 无检查点=Phase 禁 complete；B11 unresolved>0=Phase 禁 complete 且禁出 outcome；缺失（含 B9-B11）=S3 当次重建。

> 契约详见 `/home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/references/todo-sync.md`（映射规则/工具选择/hook 响应协议/反模式，按需加载）；触发：执行 Todo 同步、处理 plan-sync 提醒或核对 S1-S5 映射时；关键词：Todo同步 plan-sync 映射 S1-S5

> ## Key Questions
<!-- 
  WHAT: Important questions you need to answer during the task.
  WHY: These guide your research and decision-making. Answer them as you go.
  EXAMPLE: 
    1. Should tasks persist between sessions? (Yes - need file storage)
    2. What format for storing tasks? (JSON file)
-->
1. [Question to answer]
2. [Question to answer]

> ## Decisions Made
<!-- 
  WHAT: Technical and design decisions you've made, with the reasoning behind them.
  WHY: You'll forget why you made choices. This table helps you remember and justify decisions.
  WHEN: Update whenever you make a significant choice (technology, approach, structure).
  EXAMPLE:
    | Use JSON for storage | Simple, human-readable, built-in Python support |
-->
| Decision | Rationale |
|----------|-----------|
|          |           |

> ## Errors Encountered
<!-- 
  WHAT: Every error you encounter, what attempt number it was, and how you resolved it.
  WHY: Logging errors prevents repeating the same mistakes. This is critical for learning.
  WHEN: Add immediately when an error occurs, even if you fix it quickly.
  EXAMPLE:
    | FileNotFoundError | 1 | Check if file exists, create empty list if not |
    | JSONDecodeError | 2 | Handle empty file case explicitly |
-->
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|-------|---------|------------|---------------------------|
|       | 1       |            | → progress.md Error Log   |

> ## Notes
<!-- 
  REMINDERS:
  - Update phase status as you progress: pending → in_progress → complete
  - Re-read this plan before major decisions (attention manipulation)
  - Log ALL errors - they help avoid repetition
  - Never repeat a failed action - mutate your approach instead
-->
- Update phase status as you progress: pending → in_progress → complete
- Re-read this plan before major decisions (attention manipulation)
- Log ALL errors - they help avoid repetition

> ## 🚨 Drift Log（漂移检测记录）
<!-- 
  WHEN: 每次派发 drift-checker 偏移检查（Rule 61 载体）后追加一行记录
  FORMAT: | timestamp | 结果 | VC条目 | 结论 |
-->
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|
|      |             |        |      |

> ## 📦 Batch Report（批量处理质量门控 — Rule 18.6,批量任务必填）
<!-- 
  WHEN: chain_mode: fan-out 或 批量操作 ≥5 单元时必填;纯单次任务可删除整个区块
  WHY: 批量操作禁止以牺牲质量/准确性为代价(Rule 18);前置 3 问 + 双采样抽检 + 失败率熔断的落盘证据
  校验: failure_rate >5% → Phase 禁止 complete;sampled_fail >0 → 整批未验证;pre_check 缺项 → plan-writer 校验失败
  完整模板: /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/templates/batch_report.md | 规则详解: /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/references/batch-quality-gate.md
  留空会被 check-complete 18.6 门拦（判例同上）
-->
| 字段 | 值 |
|------|-----|
| `total` | n/a（非批量任务或填写实际数量） |
| `success` | n/a（非批量任务或填写实际数量） |
| `failed` | n/a（非批量任务或填写实际数量） |
| `failure_rate` | n/a（非批量任务；批量时填实际比率，>5% → STOP;>20% → 熔断回滚） |
| `sampled_pass` | n/a（非批量任务；批量时填运行后抽 10% 结果） |
| `sampled_fail` | n/a（非批量任务；批量时填运行前抽 2 结果，>0 → 整批熔断） |
| `pre_check` | n/a（非批量任务；批量时填 Q1:否/Q2:有/Q3:能） |
| `rollback_point` | n/a（非批量任务；批量时填回滚点，为空 → 禁止批量） |

> ## 📊 委派统计（Rule 25.4 — 终验前必填）
<!-- 
  WHAT: 本计划子代理 vs 主进程的执行分布统计。
  WHY: 子代理占比需要可见反馈闭环;委派率 < config.json#delegation_rate_floor(默认 0.7)或含白名单外理由 → outcome 最高 PARTIAL(白名单见 critical-rules.md Rule 25.3)。
  WHEN: 每个 Phase complete 后更新;终验交付前必须完整。
-->
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |
| 激活子代理数（Rule 96.5） | （Agent() 派发总次数） |
| 最大并行宽度（Rule 96.5） | （并行组数 / 最宽组宽,如 2 组 / 最宽 3） |
| 串行化例外理由（Rule 96.4） | （逐组一句话;无则写 none） |

> ## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
<!--
  WHEN: 每次 Agent() 派发前填一行;子代理返回 30s 内主进程必须 Read 实际产出 + 紧邻 Edit findings.md 回填结论(「findings 落点」列记段落锚点),两动作完成才在「备注」列勾 verify_done;failed/timeout 行必须回填 checkpoint 路径列(Rule 22.8.4)
  WHY: 子代理规模限制 + 交接文件保障(Rule 22);findings 回填绑定(Rule 19.1/22.5)防止结论只留会话记忆
  状态枚举: queued/pending/running/done/partial/timeout/failed/blocked/scaling-redispatch(22.3.1 provider 失败改派)
  列说明: 备注列 = 低频列折叠单列(rescue 换档挽救记录 档位/结果/时间,failed|timeout 行必填,Rule 22.7;retry_count = 22.3 retry_limit 计数,初值 0,每次重试 +1;verify_done☐ = Read 产出 + findings 复核/回填双条件,Rule 22.5)——字段内容不删,仅列位折叠;verify_done 无机器消费(grep 实证 scripts/*.sh 除 selftest 零命中),为人工义务,不声称机器门
  派发 prompt 八字段模板: /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/templates/subagent_dispatch.md
  # [2026-09-27 task-v091 B-2] 单写者澄清+Handoff 低频列折叠（verify_done 无机器消费如实披露）
-->

| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|------|--------------|----------------|------|--------------|---------------|--------------|----------------|------------------------|
| 1 | | | | queued | | | | | - / 0 / ☐ |
| 2 | | | | | | | | | - / 0 / ☐ |
| 3 | | | | | | | | | - / 0 / ☐ |

> ## 🔗 Chain 区块交接配置（可选）

<!-- 仅多 skill 接力任务填写（如：调研→创作→发布）。单 skill 任务可删除此整个区块。 -->

> ### Chain 模式

| 字段 | 值 |
|------|-----|
| **chain_mode** | `single` / `linked`（串行接力）/ `fan-out`（一对多派发） |
| **current_block** | Block 1 |
| **handoff_on_complete** | ✅ 是 / ❌ 否 |

> ### Block 1: [本块名称]（当前块）

| 字段 | 值 |
|------|-----|
| **goal** | [本 block 独立目标] |
| **depends_on** | none |
| **passes_to** | Block 2: `[交接产物路径]` |
| **status** | in_progress / pending / complete |

> ### Block 2: [下游块名称]

| 字段 | 值 |
|------|-----|
| **goal** | [下游 block 目标] |
| **depends_on** | Block 1 → `[交接产物路径]` |
| **passes_to** | Block 3: `[...]` |
| **status** | pending |

<!-- 追加 Block N 时使用相同结构 -->

> ### 🔗 Handoff 追踪表

| Block | 状态 | 交接产物路径 | 验证命令 | 实际完成时间 |
|-------|------|------------|---------|-------------|
| Block 1 | - | - | - | - |
| Block 2 | - | - | - | - |

---
<!-- ★ Block 分隔符：每个独立交接区块下方用 --- 分隔，格式如下 -->
<!--
> ### Block 2: [名称]
> ## Goal
...
> ## Phases
...
（复制完整 task_plan 结构，仅包含本 block 的 Phase 和 VC）
-->
