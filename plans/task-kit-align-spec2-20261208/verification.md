<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-kit-align-spec2-20261208

- task_id: `task-kit-align-spec2-20261208`
- 时间: created_at=2026-12-07T20:20:27Z / updated_at=2026-12-07T23:28:47Z

## Goal (1 sentence)
- kit 脚本/文档与 task-planner 规范零漂移，守卫复验全绿
- 35 个 JSON 模板全部 spec_version=2 且调研两块齐全
- 5 宿主位部署完成且对账通过

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | kit 对齐且 2 个 v1 模板补齐后全量门控绿 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/scripts/scan-template-spec.sh --target-spec 2 && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/scripts/selftest-template-principles.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-retrofit.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-json.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-lifecycle.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/task-planner/scripts/selftest-template-sense.sh |  |  |
| VC2 | pass | 模板规范补齐且扫描全绿 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/scripts/scan-template-spec.sh --target-spec 2 |  |  |
| VC3 | pass | 部署对账通过 | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |  |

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
