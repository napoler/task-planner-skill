<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-wtg-autoprovision-20261204

- task_id: `task-wtg-autoprovision-20261204`
- 时间: created_at=2026-12-03T20:40:09Z / updated_at=2026-12-03T22:57:07Z

## Goal (1 sentence)
- worktree-gate 命中 REQUIRED 时主动补全 worktree（自动 git worktree add + 引导切树继续），建树失败降级提示词型；判定分类器零改动

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | selftest-worktree-gate.sh 全 PASS：既有 G-01..13 判据保持 + 新增 N-01 git夹具自动建树 / N-02 复用 / N-03 降级提示词 / N-04 mutation | bash skills/task-planner/scripts/selftest-worktree-gate.sh | selftest-worktree-gate 18/18 PASS（N-01..04 判别四态） |  |
| VC-2 | pass | 真数据回放：非 worktree 目标写 skills/** 或 .py → rc=2、git worktree list 含新树、文案含「已自动补全」+真实路径 | 真数据回放（临时夹具 git 仓） | 真数据回放 rc=2 + 已自动补全 + 真实路径（复用已注册实现树） |  |
| VC-3 | pass | 非 git 目标 → rc=2 且提示词型文案：含解析好的完整 worktree add 命令（真实路径，非占位符） | 真数据回放（非 git 夹具） | 非 git 安全位回放 rc=2 + 提示词降级 + 源码仓指引 |  |
| VC-4 | fail | 部署后 lib/verify.sh 0 fail；全量回归 FAIL==基线；部署位与 master 源一致 | TASK_PLANNER_ROOT=<repo>/skills/task-planner bash lib/verify.sh && bash scripts/run-selftests.sh --fresh | verify 41/0 + 五槽对账 PASS；全量 run-selftests 被用户拒绝、未执行→未达 PASS |  |
| VC-5 | pass | 判定分类器零改动：master..HEAD diff 对 check-worktree-required.sh 为空 | git diff master..HEAD --stat -- skills/task-planner/scripts/check-worktree-required.sh（应空输出） | master..HEAD 对 check-worktree-required.sh diff 为空 |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（check-worktree-gate.sh 新拦截输出（自动补全型） / stderr 文本 → VC-1, VC-2, VC-3）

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
