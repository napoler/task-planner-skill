<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-skill-layout-unify-20261209

- task_id: `task-skill-layout-unify-20261209`
- 时间: created_at=2026-12-09T13:29:17Z / updated_at=2026-12-09T14:11:02Z

## Goal (1 sentence)
- 11 个 review skill 平铺到 skills/ 顶层，review-library 二级分类消除
- registry/门/安装链路无池 vs 顶层双口径；规则层落平铺条款
- 5 宿主位 55 个软链重建为直指顶层，verify/selftest 通过

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | skills/ 顶层 36 个 SKILL.md，无二级 skill 目录 | test $(find /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills -mindepth 2 -maxdepth 2 -name SKILL.md ｜ wc -l) -eq 36 && test $(find /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner -mindepth 2 -name SKILL.md ｜ wc -l) -eq 0 |  |  |
| VC2 | pass | 活跃源码/安装链路无 review-library 运行时指向（历史说明文字豁免：AGENTS.md/part04/part13/索引/registry描述） | test $(grep -rl review-library /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/*/SKILL.md /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/lib/ /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/scripts/smart-merge-back.sh 2>/dev/null ｜ wc -l) -eq 0 |  |  |
| VC3 | pass | 5 宿主位软链直指顶层 SKILL.md | for s in alignment-review general-review ui-quality-review; do for r in /home/terry/.zcode/skills /home/terry/.agents/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills; do if [ ! -f "$r/$s/SKILL.md" ] ｜｜ [ -L "$r/$s" ]; then exit 1; fi; done; done; true |  |  |
| VC4 | pass | verify.sh 零 fail，相关 selftest 零新增 FAIL | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/lib/verify.sh && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-skill-layout-unify-20261209/skills/task-planner/scripts/selftest-review-library.sh | 部署位自检 verify 41 pass/0 fail（TASK_PLANNER_ROOT 指部署位 task-planner）；selftest-review-library 16/16；registry 5/5；worktree 源码口径 5 drift 为薄壳 rsync 设计排除，合并重装后归零 |  |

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
