<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-read-delegation-20261203-rc

- task_id: `task-read-delegation-20261203-rc`
- 时间: created_at=2026-12-02T22:31:33Z / updated_at=2026-12-02T22:43:40Z

## Goal (1 sentence)
- check-skill-modify.sh 授权源改为 plan-state.json（scope_boundary.include + scope_limits.allow），支持 glob/相对路径，保留 MD 反引号 legacy 回退
- 新增 4 条行为夹具（授权放行/越界阻断/legacy 回退/空 include 不误放），静态断言升级为行为验证

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pending | extended selftest 全 PASS（11 PASS / 0 FAIL） | bash skills/task-planner/scripts/selftest-skill-modify.sh |  |  |
| VC-2 | pending | 真实运行态：活跃计划已登记 scope 时，写 skills/ 文件不再告警（exit 0） | TASK_PLANNER_SKILL_MODIFY_ENFORCE=enforce bash skills/task-planner/scripts/check-skill-modify.sh pretool <in-scope file> |  |  |
| VC-3 | pending | 全量 selftest 相对当前基线零新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |  |
| VC-4 | pending | 既有 selftest-skill-modify / scope-boundary / skill-split 不回归 | bash skills/task-planner/scripts/selftest-scope-boundary.sh && bash skills/task-planner/scripts/selftest-skill-split.sh |  |  |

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
