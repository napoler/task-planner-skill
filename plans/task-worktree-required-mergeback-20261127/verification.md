<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-worktree-required-mergeback-20261127

- task_id: `task-worktree-required-mergeback-20261127`
- 时间: created_at=2026-11-26T16:50:34Z / updated_at=2026-11-26T18:47:42Z

## Goal (1 sentence)
- 工作树判定改按改动量/影响面：纯 MD 大任务 REQUIRED，≤2 行 trivial EXEMPT
- 收尾强制合并回 master + worktree remove + branch -d；SM-07 不再把 worktree 保留当 PASS

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | SPEC-1（AGENTS.md 零改动）+ 判定门按改动量：纯 MD >2 行 REQUIRED worktree，≤2 行 EXEMPT；mutation 删判定后门必须 FAIL | bash skills/task-planner/scripts/selftest-worktree-required.sh --fresh；grep -n "REQUIRED worktree" skills/task-planner/scripts/check-worktree-required.sh |  |  |
| VC2 | pass | 合并回收：worktree clean 且主仓无同范围脏文件时自动 merge --no-ff 回 master + remove + branch -d；SM-07 不再把 worktree保留=是 当 PASS | grep -n "worktree保留=是" skills/task-planner/scripts/selftest-smart-merge.sh；git worktree list；git branch --list "wt/<id>" |  |  |
| VC3 | pass | SPEC-2（CLAUDE.md 零改动）+ 规则文本同步：critical-rules/worktree-isolation/SKILL/scripts 中纯 Markdown 豁免与只保留工作树锚点按新判据改写，无残留旧口径 | grep -nE "纯[ ]*[Mm]arkdown｜markdown.*豁免｜worktree保留｜CLEANUP" skills/task-planner/references/critical-rules.md skills/task-planner/references/worktree-isolation.md skills/task-planner/SKILL.md skills/task-planner/scripts/*.sh |  |  |
| VC4 | pass | 回归零新增 FAIL + 本任务自身真实 worktree 端到端合并闭环（提交+merge commit+清理），AGENTS.md/CLAUDE.md 零改动 | bash skills/task-planner/scripts/run-selftests.sh --fresh；git log --oneline -3；git worktree list；git diff --name-only -- AGENTS.md CLAUDE.md ｜ wc -l |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（工作树判定与合并回收产出形态 / Markdown 表+审查命令 → VC1, VC2, VC3）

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
| SPEC-1 | git diff --name-only AGENTS.md ｜ wc -l = 0 | git diff --name-only 28533b45 699f4f99 -- AGENTS.md ｜ wc -l = 0 | 实测 git diff --name-only 28533b45..699f4f99 -- AGENTS.md 输出行数=0，合并提交未改动受保护文件 | AGENTS.md:29 | PASS |
| SPEC-2 | git diff --name-only CLAUDE.md ｜ wc -l = 0 | git diff --name-only 28533b45 699f4f99 -- CLAUDE.md ｜ wc -l = 0 | 实测 git diff --name-only 28533b45..699f4f99 -- CLAUDE.md 输出行数=0，合并提交未改动受保护文件 | CLAUDE.md:1 | PASS |
