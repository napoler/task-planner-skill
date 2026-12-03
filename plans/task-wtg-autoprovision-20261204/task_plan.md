<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-wtg-autoprovision-20261204

- task_id: `task-wtg-autoprovision-20261204`
- 时间: created_at=2026-12-03T20:40:09Z / updated_at=2026-12-03T21:01:45Z
template_type: mini-lite
template_ref: skills/task-planner/templates/json/mini-lite.template.json
plan_tier: mini
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/scripts/check-worktree-gate.sh,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/scripts/selftest-worktree-gate.sh,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/references/worktree-isolation.md,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/references/critical-rules-part05.md,/mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/references/critical-rules.md,/mnt/data/dev/task-planner-skill/plans/task-wtg-autoprovision-20261204/** exclude=-
> ▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /home/terry/.zcode/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /home/terry/.zcode/worktrees/b98a/task-planner-skill/plans/task-wtg-autoprovision-20261204


## 🎯 用户需求原文
- **R1（目标）** 「核心错误是 没有主动推进 遇到没有使用工作树 直接粗暴拦截 而不是主动补全 工作树」→ 门响应改为主动补全：REQUIRED 时自动建树并引导切树继续
- **R2（目标）** 「如果说 脚本执行复杂 直接搞一个 提示词要求使用工作树」→ 建树失败/非 git 目标降级提示词型（解析好真实路径的完整命令）
- **R3（手段）** 「判定不动，只改响应」（用户裁决 2026-12-04）：判定分类器 check-worktree-required.sh 零改动，不加 trivial 豁免——sess_c451b1bb 防绕过契约保留
- **R4（手段）** 「自动补全型」（用户裁决 2026-12-04 AskUserQuestion）：门形态=REQUIRED→主动 git worktree add+引导切树继续；建树失败降级提示词型

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [ ] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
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
| B4 | 收尾回读对账 | [ ] | 全量回读专档#1→最新 |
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
| R1 | 目标 | 「核心错误是 没有主动推进 遇到没有使用工作树 直接粗暴拦截 而不是主动补全 工作树」→ 门响应改为主动补全：REQUIRED 时自动建树并引导切树继续 | VC-1, VC-2 |  |
| R2 | 目标 | 「如果说 脚本执行复杂 直接搞一个 提示词要求使用工作树」→ 建树失败/非 git 目标降级提示词型（解析好真实路径的完整命令） | VC-3 |  |
| R3 | 手段 | 「判定不动，只改响应」（用户裁决 2026-12-04）：判定分类器 check-worktree-required.sh 零改动，不加 trivial 豁免——sess_c451b1bb 防绕过契约保留 | VC-5 |  |
| R4 | 手段 | 「自动补全型」（用户裁决 2026-12-04 AskUserQuestion）：门形态=REQUIRED→主动 git worktree add+引导切树继续；建树失败降级提示词型 | VC-1 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | worktree-gate 命中 REQUIRED 时主动补全 worktree（自动 git worktree add + 引导切树继续），建树失败降级提示词型；判定分类器零改动 | VC-1..VC-5 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | worktree-gate 命中 REQUIRED 时主动补全 worktree（自动 git worktree add + 引导切树继续），建树失败降级提示词型；判定分类器零改动 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 门改造实现（_auto_provision + 文案重构） |  |  |
| P2 | complete |  |  | selftest 更新（N-01..04 + 既有文案断言同步） |  |  |
| P3 | pending |  |  | 条款同步（isolation.md §2 ⑥ + Rule 123.8 + critical-rules.md 索引行） |  |  |
| P4 | pending |  |  | 合并部署与回归对账（merge+install+verify+selftests+部署位 diff） |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2 |
| R2 | VC-3 |
| R3 | VC-5 |
| R4 | VC-1 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | selftest-worktree-gate.sh 全 PASS：既有 G-01..13 判据保持 + 新增 N-01 git夹具自动建树 / N-02 复用 / N-03 降级提示词 / N-04 mutation | bash skills/task-planner/scripts/selftest-worktree-gate.sh |  |
| VC-2 | 真数据回放：非 worktree 目标写 skills/** 或 .py → rc=2、git worktree list 含新树、文案含「已自动补全」+真实路径 | 真数据回放（临时夹具 git 仓） |  |
| VC-3 | 非 git 目标 → rc=2 且提示词型文案：含解析好的完整 worktree add 命令（真实路径，非占位符） | 真数据回放（非 git 夹具） |  |
| VC-4 | 部署后 lib/verify.sh 0 fail；全量回归 FAIL==基线；部署位与 master 源一致 | TASK_PLANNER_ROOT=<repo>/skills/task-planner bash lib/verify.sh && bash scripts/run-selftests.sh --fresh |  |
| VC-5 | 判定分类器零改动：master..HEAD diff 对 check-worktree-required.sh 为空 | git diff master..HEAD --stat -- skills/task-planner/scripts/check-worktree-required.sh（应空输出） |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | check-worktree-gate.sh 新拦截输出（自动补全型） | stderr 文本 | VC-1, VC-2, VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · check-worktree-gate.sh 新拦截输出（自动补全型）
- **格式**：stderr 文本
- **对应 VC**：VC-1, VC-2, VC-3

**完整示例（可直接查看）**：

[worktree-gate] BLOCKED REQUIRED worktree: implementation path
  Tool: Edit   Target: /repo/skills/foo/x.py
  ✅ 已自动补全 worktree（无需人工操作）：
     路径: /repo/tmp/worktrees/<task-id>   分支: wt/<task-id>（基于当前 HEAD）
  ▶ 请把本次写入切到该路径继续：file_path /command 目标改为 <路径>/skills/foo/x.py
     任务完成后按 worktree-isolation.md §6 合并回收（smart-merge-back）
  [降级形态] 提示词型：含解析好真实路径的完整 git worktree add 命令

**可复用模板（占位符版）**：

无模板（stderr 文案直接内嵌于门脚本）

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 门改造实现（_auto_provision + 文案重构）
- **Status:** complete
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 2: selftest 更新（N-01..04 + 既有文案断言同步）
- **Status:** complete
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 3: 条款同步（isolation.md §2 ⑥ + Rule 123.8 + critical-rules.md 索引行）
- **Status:** pending
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

### Phase 4: 合并部署与回归对账（merge+install+verify+selftests+部署位 diff）
- **Status:** pending
- **Started:** 
- **Executor:** -
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。

## 📦 进度产出基线
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| [recheck] P1-P3 改动已验证：bash -n 全过、selftest-worktree-gate 18/18、worktree-required 14/14、VC-2/3/5 回放 PASS |  |  |  | done |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/scripts/check-worktree-gate.sh, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/scripts/selftest-worktree-gate.sh, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/references/worktree-isolation.md, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/references/critical-rules-part05.md, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-wtg-autoprovision-20261204/skills/task-planner/references/critical-rules.md, /mnt/data/dev/task-planner-skill/plans/task-wtg-autoprovision-20261204/** |  | plan+user | 2026-12-03T20:48:26Z |

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 S0「开工前回顾用户原话」；命令：python3 /home/terry/.zcode/skills/task-planner/scripts/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir /home/terry/.zcode/worktrees/b98a/task-planner-skill/plans/task-wtg-autoprovision-20261204

## Decisions Made
| Decision | Rationale |
|---|---|
| 门形态=自动补全型（REQUIRED→主动 git worktree add+引导切树；失败降级提示词型） | 用户 2026-12-04 AskUserQuestion 裁决（自动补全型，推荐项采纳） |
| 判定分类器 check-worktree-required.sh 零改动，不加 trivial 豁免 | 2026-12-01 刚加固的 sess_c451b1bb 防绕过契约；用户裁决「判定不动，只改响应」 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| VC-2 首轮回放失败：skills/task-planner 内嵌 .git（嵌套仓）致 --show-toplevel 停在内层，worktree add 失败、主动补全失效降级 | 0 | 改为最外层仓向上遍历（上界 $HOME），复跑 18/18+VC-2 复用实现树 PASS | 真数据回放须覆盖嵌套仓形态 |
| VC-3 首轮回放在 ~/.zcode/skills（实为 git 仓）真实建树+分支（回放副作用）且回放管道 ｜head 吞掉 rc | 0 | worktree remove --force + branch -D 清理；回放改无仓安全位并直跑捕获 rc（提示词降级 rc=2 PASS） | 回放命令禁管道吞 rc；先探目标仓归属再选址 |
