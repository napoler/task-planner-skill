<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-plan-isolated-review-20261209

- task_id: `task-plan-isolated-review-20261209`
- 时间: created_at=2026-12-09T17:43:39Z / updated_at=2026-12-09T18:10:26Z

## Goal (1 sentence)
- 只改文档与入口文本：Rule 109 去豁免并加第一性透镜；入口加三步核心步骤并同步生成器；工作流两处改为必审；CHANGELOG 一行

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | 判例回放：v100 原计划节选单独交审查体、只用五问透镜，结论为 REJECTED 且含存放位置问题 | test -s /mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209/audit/replay-v100.md && grep -q REJECTED /mnt/data/dev/task-planner-skill/plans/task-plan-isolated-review-20261209/audit/replay-v100.md |  |  |
| VC2 | pass | 入口文件不超过 20000 字节 | test $(wc -c < /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md) -le 20000 |  |  |
| VC3 | pass | 生成器语法正确且文本常量与三处注入点齐全 | bash -n /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh && test $(grep -c AUDIT_CORE_BLOCK /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh) -ge 4 |  |  |
| VC4 | pass | 工作流两处不再出现免审计口径 | grep -q 仍须过计划独立审计体 /mnt/data/dev/task-planner-skill/skills/task-planner/references/plan-workflow-part02.md && ! grep -q 免计划独立审计体 /mnt/data/dev/task-planner-skill/skills/task-planner/references/plan-workflow-part02.md |  |  |
| VC5 | pass | Rule 109 无豁免且 109.9 第一性透镜在位 | test $(grep -c "^109\.3 \*\*无豁免\*\*" /mnt/data/dev/task-planner-skill/skills/verification-gate/references/critical-rules-verification.md) -eq 1 && test $(grep -c "^109\.9 \*\*第一性透镜" /mnt/data/dev/task-planner-skill/skills/verification-gate/references/critical-rules-verification.md) -eq 1 && ! grep -q "^109\.3 \*\*分档豁免" /mnt/data/dev/task-planner-skill/skills/verification-gate/references/critical-rules-verification.md |  |  |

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
