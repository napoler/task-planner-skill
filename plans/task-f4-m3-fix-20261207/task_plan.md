<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-f4-m3-fix-20261207

- task_id: `task-f4-m3-fix-20261207`
- 时间: created_at=2026-12-06T20:33:54Z / updated_at=2026-12-07T01:17:39Z
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐终验 A1「分析/调研/提案委派登记或N/A」；命令：在 findings 写 [analysis-delegation:PASS|N/A] <产物/理由>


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
| B6 | 设计通道实际激活（SP/OS/plan-mode） | [x] | 必须实际走任一已登记设计通道并记录激活标记 + 非空 artifact：[sp-activate:<brainstorming｜writing-plans>] / [os-activate:<openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] / [plan-mode] 或 [plan-mode:<步骤>]（含 approved/ExitPlanMode）/ [plan-activate:plan-mode]；唯一事实源=scripts/lib/design_channels.py；仅探测/N/A 不通过 |
| B8 | worktree核验或EXEMPT声明 | [x] | 实现类需worktree；明确豁免写EXEMPT |
| B9 | Git基线快照（首次写入前） | [x] | B9证据读.git-baseline.json |
| B12 | SP/OS 技能承接收据（技能->产物） | [x] | 必须实际调用 SP/OS 具体步骤并记录 [sp-os-receipt] <skill> -> <artifact>（含 -> 或 →，产物非空）；裸探针可达/SP/OS:N/A 不通过 |
| B13 | Spec路由命中终判 | [x] | 命中路由须有route-receipts.jsonl末行 |
| B14 | 根因/风险线索包或N/A | [x] | 修复类PASS+后续任务；非修复类N/A+理由 |
| B19 | 规范基线扫描 | [x] | spec-scan/.spec-baseline侧车 |

### 每个 Phase（开工→翻转）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| R1 | 开工前回顾本Phase服务哪条原话 | [x] | 重读user-session-log最新条目；偏离先纠正再开工 |
| B1 | 修改后验证留痕 | [x] | 无改动写[recheck:N/A] |
| B10 | Git修改后备份（S-unit/Phase） | [x] | 侧车有checkpoint |
| B11 | Git差异分析与处置（unresolved=0） | [x] | last_diff.unresolved=0 |

### 收尾期（outcome 前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| B3 | 终验VC全部通过 | [x] | 全部VC pass |
| B4 | 收尾回读对账 | [x] | 全量回读专档#1→最新 |
| B7 | 对齐核查 | [x] | 复用ALIGN-ANCHOR门 |
| B17 | 口径对齐 | [x] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [x] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [x] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [x] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [x] | .spec-final.json PASS |
| A1 | 分析/调研/提案委派登记或N/A | [x] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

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
| P3 | complete | S5 | VC5, VC6 | 终验与合并收口 | 2026-12-06T21:01:15Z |  |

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
- **Executor:** 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单）
- **R 锚定**：R1
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC1（Phase 1 验证契约映射）
- [x] V-1.2: VC2（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] F4 cmd_update 接线（normalize_entry 后、赋值前调 check_entry；fields=payload 显式供值键（归一别名）） | 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单） | skills/task-planner/scripts/planctl.py | bash skills/task-planner/scripts/selftest-contract-writer-split.sh 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |
| S2 | [P1] update 旁路负例 selftest（组4 新增 CW-14 update executor 空白拒收 + 未落盘 + 合法对照） | 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单） | skills/task-planner/scripts/selftest-contract-writer-split.sh | bash skills/task-planner/scripts/selftest-contract-writer-split.sh 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

### Phase 2: m-3 两条契约 retype 与销账登记
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单）
- **R 锚定**：R2
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC3（Phase 2 验证契约映射）
- [x] V-2.2: VC4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] 两条契约 retype data+entry_check（writer=render→data；pattern 改可编译正则；补 entry_check；tier 仍 advisory；sync 刷 sha） | 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单） | skills/task-planner/spec/format-contracts.json | python3 skills/task-planner/scripts/spec-contract.py check 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |
| S4 | [P2] D3 扩展与 F4 销账登记（planctl add findings/decisions 登记 mini-tier 维持 render 理由与 F4 接线完成） | 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单） | plans/task-f4-m3-fix-20261207/findings.md | grep -n 'D3' plans/task-f4-m3-fix-20261207/findings.md | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

### Phase 3: 终验与合并收口
- **Status:** complete
- **Started:** 2026-12-06T21:01:15Z
- **Executor:** 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单）
- **R 锚定**：R3
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC5（Phase 3 验证契约映射）
- [x] V-3.2: VC6（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] 终验与合并收口（全量 selftest + check-complete + lean-refine + 合并 master + 清理 worktree） | 主进程（例外理由:① git 编排+② 簿记——Rule 25.3 白名单） | plans/task-f4-m3-fix-20261207/ | bash skills/task-planner/scripts/check-complete.sh plans/task-f4-m3-fix-20261207/task_plan.md 且 rc=0 | 10min | 1f/60l/10min | 无 | - [parallel-group:no] | pending |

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

## Next Step
▶ 现在做（未执行不得结束回合）：补齐终验 A1「分析/调研/提案委派登记或N/A」；命令：在 findings 写 [analysis-delegation:PASS|N/A] <产物/理由>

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
| merge_back | merged(c323aaf) |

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

## 📦 Batch Report
| 字段 | 值 |
|---|---|
| total | 0 |
| success | 0 |
| failed | 0 |
| failure_rate | n/a（非批量任务：5 个 S-unit 顺序实现、无 fan-out 批量生成） |
| sampled_pass | 0 |
| sampled_fail | 0 |
| pre_check | n/a（非批量任务） |
| rollback_point | git revert merge c323aaf / restore master |
