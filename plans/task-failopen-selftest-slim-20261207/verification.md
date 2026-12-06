<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-failopen-selftest-slim-20261207

- task_id: `task-failopen-selftest-slim-20261207`
- 时间: created_at=2026-12-06T19:03:52Z / updated_at=2026-12-06T19:41:50Z

## Goal (1 sentence)
- 豁免记账幂等化+受影响面子集选择交付合并部署

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | record 同因二次调用不追加（log 仅 1 条）且存量 dup≥3 时输出升级提示；判定语义不变 | worktree 内对临时 plan 目录调 waiver-log.sh record 同 via 两次比对 log 行数 |  |  |
| VC2 | pass | --affected 对 spec-contract 域 diff 选 selftest-format-contract 子集；全不命中选 fast 集；--only/--fresh/--status 原行为不变 | worktree 内构造 diff 后跑 run-selftests.sh --affected --status 观察选定清单 |  |  |
| VC3 | pass | 合并部署后部署位 verify 0 fail 且 run-selftests --status 正常 | TASK_PLANNER_ROOT=部署位 bash lib/verify.sh；bash run-selftests.sh --status |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（豁免记账去重 / record 行为变化（bash 重放） → VC1）, OE2（run-selftests --affected 子集 / 命令输出（--status 三态） → VC2, VC3）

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
