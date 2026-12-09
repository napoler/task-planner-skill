# 对齐任务报告 · task-alignment-task-20261209

- 基线: `5588a94e10ab`
- 变更集: 8 文件
- open_count: **15**

## 逐文件 × 四族核对

| 文件 | 字面面 | 引用面 | 部署镜像面 | 断言面 | 状态 |
|---|---|---|---|---|---|
| docs/superpowers/specs/2026-12-09-alignment-task-design.md | ✓ | ✓ | ✓ | ✓ | closed |
| skills/alignment-task/SKILL.md | ✓ | ✓ | ✗ 部署位尚无此文件（待部署）: /home/terry/.zcode/skills | ✓ | pending |
| skills/alignment-task/scripts/alignment-task.py | ✓ | ✓ | ✗ 部署位尚无此文件（待部署）: /home/terry/.zcode/skills | ✓ | pending |
| skills/alignment-task/scripts/selftest-alignment-task.sh | ✓ | ✓ | ✗ 部署位尚无此文件（待部署）: /home/terry/.zcode/skills | ✓ | pending |
| skills/task-planner/SKILL.md | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/templates/json/code-edit.template.json | ✓ | ✓ | ✗ 部署位内容漂移: /home/terry/.zcode/skills/task- | ✓ | open |
| skills/task-planner/templates/json/task_plan.template.json | ✓ | ✓ | ✗ 部署位内容漂移: /home/terry/.zcode/skills/task- | ✓ | open |
| skills/task-planner/templates/task_plan.md | ✓ | ✓ | ✗ 部署位内容漂移: /home/terry/.zcode/skills/task- | ✓ | open |

## 缺项清单

- [O1] skills/alignment-task/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.zcode/skills/alignment-task/SKILL.md → pending
- [O2] skills/alignment-task/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.claude/skills/alignment-task/SKILL.md → pending
- [O3] skills/alignment-task/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.config/opencode/skills/alignment-task/SKILL.md → pending
- [O4] skills/alignment-task/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.cursor/skills/alignment-task/SKILL.md → pending
- [O5] skills/alignment-task/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.agents/skills/alignment-task/SKILL.md → pending
- [O6] skills/alignment-task/scripts/alignment-task.py / mirror — 部署位尚无此文件（待部署）: /home/terry/.zcode/skills/alignment-task/scripts/alignment-task.py → pending
- [O7] skills/alignment-task/scripts/alignment-task.py / mirror — 部署位尚无此文件（待部署）: /home/terry/.claude/skills/alignment-task/scripts/alignment-task.py → pending
- [O8] skills/alignment-task/scripts/alignment-task.py / mirror — 部署位尚无此文件（待部署）: /home/terry/.config/opencode/skills/alignment-task/scripts/alignment-task.py → pending
- [O9] skills/alignment-task/scripts/alignment-task.py / mirror — 部署位尚无此文件（待部署）: /home/terry/.cursor/skills/alignment-task/scripts/alignment-task.py → pending
- [O10] skills/alignment-task/scripts/alignment-task.py / mirror — 部署位尚无此文件（待部署）: /home/terry/.agents/skills/alignment-task/scripts/alignment-task.py → pending
- [O11] skills/alignment-task/scripts/selftest-alignment-task.sh / mirror — 部署位尚无此文件（待部署）: /home/terry/.zcode/skills/alignment-task/scripts/selftest-alignment-task.sh → pending
- [O12] skills/alignment-task/scripts/selftest-alignment-task.sh / mirror — 部署位尚无此文件（待部署）: /home/terry/.claude/skills/alignment-task/scripts/selftest-alignment-task.sh → pending
- [O13] skills/alignment-task/scripts/selftest-alignment-task.sh / mirror — 部署位尚无此文件（待部署）: /home/terry/.config/opencode/skills/alignment-task/scripts/selftest-alignment-task.sh → pending
- [O14] skills/alignment-task/scripts/selftest-alignment-task.sh / mirror — 部署位尚无此文件（待部署）: /home/terry/.cursor/skills/alignment-task/scripts/selftest-alignment-task.sh → pending
- [O15] skills/alignment-task/scripts/selftest-alignment-task.sh / mirror — 部署位尚无此文件（待部署）: /home/terry/.agents/skills/alignment-task/scripts/selftest-alignment-task.sh → pending
- [O16] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.zcode/skills/task-planner/templates/json/code-edit.template.json → open
- [O17] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.claude/skills/task-planner/templates/json/code-edit.template.json → open
- [O18] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.config/opencode/skills/task-planner/templates/json/code-edit.template.json → open
- [O19] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.cursor/skills/task-planner/templates/json/code-edit.template.json → open
- [O20] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.agents/skills/task-planner/templates/json/code-edit.template.json → open
- [O21] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.zcode/skills/task-planner/templates/json/task_plan.template.json → open
- [O22] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.claude/skills/task-planner/templates/json/task_plan.template.json → open
- [O23] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.config/opencode/skills/task-planner/templates/json/task_plan.template.json → open
- [O24] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.cursor/skills/task-planner/templates/json/task_plan.template.json → open
- [O25] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.agents/skills/task-planner/templates/json/task_plan.template.json → open
- [O26] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.zcode/skills/task-planner/templates/task_plan.md → open
- [O27] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.claude/skills/task-planner/templates/task_plan.md → open
- [O28] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.config/opencode/skills/task-planner/templates/task_plan.md → open
- [O29] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.cursor/skills/task-planner/templates/task_plan.md → open
- [O30] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.agents/skills/task-planner/templates/task_plan.md → open
