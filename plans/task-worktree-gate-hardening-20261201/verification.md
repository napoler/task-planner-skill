<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-worktree-gate-hardening-20261201

- task_id: `task-worktree-gate-hardening-20261201`
- 时间: created_at=2026-12-01T02:26:02Z / updated_at=2026-12-01T02:45:00Z

## Goal (1 sentence)
- 判定器路径分类优先 + 独立门 + 终验闭环，selftest 全绿

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pending | 两个 selftest 全 PASS（14+14） | bash skills/task-planner/scripts/selftest-worktree-required.sh --fresh && bash skills/task-planner/scripts/selftest-worktree-gate.sh |  |  |
| VC2 | pending | 端到端回放：Write AGENTS.md 与 Bash sed 均 rc=2 | 见 selftest-worktree-gate.sh G-01/G-03 |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：（无 —— 若无格式交付物请写 none-justified 理由）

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
