<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-f4-m3-fix-20261207

- task_id: `task-f4-m3-fix-20261207`
- 时间: created_at=2026-12-06T20:33:54Z / updated_at=2026-12-07T01:16:06Z

## Goal (1 sentence)
- F4 从披露转为销账：update 与 add/set 同口径入口校验
- m-3 两条 advisory 契约语义归位为 data + entry_check，mini-tier 登记 D3 扩展
- 全量终验与 worktree 合并清理，源码/部署位一致

| 字段 | 值 |
|---|---|
| goal | F4 update 入口校验接线 + m-3 两条契约 retype data+entry_check（方案 A 保守） |
| verdict | PASS |
| evidence | Total: 19 PASS=19 FAIL=0（bash selftest-contract-writer-split.sh，合并后主仓实跑 rc=0）；spec-contract check 5/5 PASS；critic-review APPROVED |
| unresolved | none |
| excluded | 43B 余量不主动消耗；顶层 set 无独立证据不纳入；mini-tier 维持 render（D3-EXT） |
| next | outcome COMPLETE 收口 |

## 全量终验摘要（Goal Verdict）
Total: 19 PASS=19 FAIL=0（bash selftest-contract-writer-split.sh，合并后主仓实跑 rc=0）；spec-contract check 5/5 PASS；critic-review APPROVED
- goal: F4 update 入口校验接线 + m-3 两条契约 retype data+entry_check（方案 A 保守）
- verdict: PASS
- evidence: Total: 19 PASS=19 FAIL=0（bash selftest-contract-writer-split.sh，合并后主仓实跑 rc=0）；spec-contract check 5/5 PASS；critic-review APPROVED
- unresolved: none
- excluded: 43B 余量不主动消耗；顶层 set 无独立证据不纳入；mini-tier 维持 render（D3-EXT）
- next: outcome COMPLETE 收口

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | cmd_update 在落盘前对显式供值字段调用 check_entry | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/selftest-contract-writer-split.sh | 待复验 |  |
| VC2 | pass | update 旁路负例被拒且未落盘，合法 update rc=0 对照通过 | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/selftest-contract-writer-split.sh | 待复验 |  |
| VC3 | pass | 两条契约 writer=data 且 entry_check 可编译、advisory tier 不变 | python3 /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/spec-contract.py check | 待复验 |  |
| VC4 | pass | mini-tier 维持 render，D3 扩展登记在 findings | grep -n 'mini-tier-conditions' /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/spec/format-contracts.json | 待复验 |  |
| VC5 | pass | SPEC-INLINE 区块 ≤2000B 且三方 sha 一致 | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/selftest-contract-writer-split.sh | 待复验 |  |
| VC6 | pass | worktree 干净、合并 master 并清理，主仓无范围重叠未提交变更 | git status --short | 待复验 |  |
| VC-B19 | pass | R4 不做清单对齐：SPEC-1/SPEC-2 must 处置（applies=S0..S5）；check-spec-baseline rc=0 | bash /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/skills/task-planner/scripts/check-spec-baseline.sh /home/terry/.zcode/worktrees/d239/task-planner-skill/tmp/worktrees/task-f4-m3-fix-20261207/plans/task-f4-m3-fix-20261207 --final |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：retype 后契约 JSON 片段（retype 后契约 JSON 片段 / json → VC3）, 瘦身前后区块对照（瘦身前后区块对照 / text → VC5）, update 负例断言骨架（update 负例断言骨架 / bash → VC2）

## Phase Gates
| Goal | Depends on | Done when | Checks | Status |
|---|---|---|---|---|
| （本任务暂无Phase Gates 记录） |  |  |  |  |

## 📚 必要知识储备符合性核验（终验项）
| 必读知识源 | 核验方式(交付物对照点) | 结论(符合/偏离+说明) |
|---|---|---|
| （本任务暂无知识符合性记录） |  |  |

## 委派统计复验（Rule 25.4）
- （本任务暂无委派复验记录）

## 质量门控统计（Rule 26）
- （本任务暂无质量门控记录）

## Goal Gate (终验，所有 phase complete 后执行)
- （本任务暂无Goal Gate 记录）

---
## 交叉验证记录（Rule 108）
| 验证对象 | 机械面路径（命令+结果） | 语义面路径（复检体+结论） | 判定（一致/分歧→108.4 处置） |
|---|---|---|---|
| （本任务暂无交叉验证记录） |  |  |  |

## 5-Question Reboot Check
| # | Question | Answer (fill on resume) |
|---|---|---|
| （本任务暂无5Q 记录） |  |  |

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-1 | 机判=grep -F "writer" AGENTS.md → rc=0；反向面=直改部署位即 FAIL |  | grep -F writer AGENTS.md rc=0；本任务未直改部署位（源码在 worktree 隔离） | AGENTS.md:2 | PASS |
| SPEC-2 | 机判=grep -F "planctl" CLAUDE.md → rc=0；反向面=手写派生视图即 FAIL |  | grep -F planctl CLAUDE.md rc=0；四 MD 视图均由 planctl render 产出、零手写 | CLAUDE.md:2 | PASS |
