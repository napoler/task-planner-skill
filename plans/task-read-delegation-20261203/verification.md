<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-read-delegation-20261203

- task_id: `task-read-delegation-20261203`
- 时间: created_at=2026-12-02T20:23:11Z / updated_at=2026-12-02T22:03:50Z

## Goal (1 sentence)
- 主进程禁止直读 >200 行文件正文（无论后续是否改动），必须派子代理只回收结论+锚点（Rule 13.1-13.3）
- 补齐悬空指针：task-dispatch/SKILL.md 真实存在 §子代理路由与模型分级（阈值单一数值源+模型档位+回执形态）
- 消除 500 行双源（plan-cost-guard 两处 + dispatch-part04 A4 行），统一引 Rule 13.1
- 读取后行为边界（零命中不扩范围）+ 禁一次性内联脚本，纳入 13.5/13.7
- 静态锚机器门守护上述全部：防指针再悬空、防旧文案回潮

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | bash -n 通过且 --only read-delegation 全 PASS | bash skills/task-planner/scripts/run-selftests.sh --only read-delegation |  |  |
| VC-2 | pass | selftest-registry 一致性 T01-T05 全 PASS | bash skills/task-planner/scripts/selftest-registry.sh |  |  |
| VC-3 | pass | dispatch 域既有门零回归 | bash skills/task-planner/scripts/selftest-dispatch.sh |  |  |
| VC-4 | pass | 全量 selftest FAIL 集与 master 基线对照零新增 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |  |
| VC-5 | pass | 纪元未动：PLAN_EPOCH_MAX=124 保持 | grep -n PLAN_EPOCH_MAX=124 skills/task-planner/scripts/plan-constants.sh |  |  |
| VC-6 | pass | 改动面仅限 8 个目标文件（7 个主改动 + plan-resume 阈值一致性对齐） | git diff --stat |  |  |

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
