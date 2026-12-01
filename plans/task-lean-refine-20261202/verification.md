<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-lean-refine-20261202

- task_id: `task-lean-refine-20261202`
- 时间: created_at=2026-12-01T16:41:00Z / updated_at=2026-12-01T17:16:58Z

## Goal (1 sentence)
- 新技能 skills/lean-refine/（SKILL.md + references 分类学/协议/报告模板）
- task-planner 接线：Rule + SKILL.md 收尾步骤 + 模板收口检查点
- 可审查产出实物 examples/lean-refine-demo（before/after + reduction-report）

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pending | 新技能入口存在且 frontmatter name=lean-refine | test -f skills/lean-refine/SKILL.md && grep -q "^name: lean-refine" skills/lean-refine/SKILL.md |  |  |
| VC2 | pending | D1-D8 八类冗余逐类有判定条件+证据要求 | grep -c "^### D[1-8]" skills/lean-refine/references/candidate-taxonomy.md |  |  |
| VC3 | pending | 示例实物可审查：before/after 差异明确、报告含 before/after 指标与等价证据 | test -f examples/lean-refine-demo/reduction-report.md && grep -q "等价证据" examples/lean-refine-demo/reduction-report.md |  |  |
| VC4 | pending | 新 Rule 编号连续且被 SKILL.md 与模板交叉引用 | grep -n "Lean Refine\｜降复杂度精简" skills/task-planner/SKILL.md |  |  |
| VC5 | pending | 收尾步骤定位在质量审查后、提交前，含跳过条件与证据要求 | grep -n "收尾\｜提交前" skills/task-planner/SKILL.md ｜ grep -i "lean\｜精简" |  |  |
| VC6 | pending | 回归 FAIL 数不高于改动前基线 | bash skills/task-planner/scripts/run-selftests.sh |  |  |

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
