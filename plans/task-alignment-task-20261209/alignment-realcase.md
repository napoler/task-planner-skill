# 对齐任务报告 · task-content-quality-contract-20261209

- 基线: `d395dba21429`
- 变更集: 14 文件
- open_count: **31**

## 逐文件 × 四族核对

| 文件 | 字面面 | 引用面 | 部署镜像面 | 断言面 | 状态 |
|---|---|---|---|---|---|
| CHANGELOG.md | ✓ | ✓ | ✓ | ✓ | closed |
| docs/superpowers/specs/2026-12-09-alignment-task-design.md | ✓ | ✓ | ✓ | ✓ | closed |
| skills/alignment-task/SKILL.md | ✓ | ✓ | ✓ | ✓ | closed |
| skills/alignment-task/scripts/alignment-task.py | ✓ | ✓ | ✓ | ✓ | closed |
| skills/alignment-task/scripts/selftest-alignment-task.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/SKILL.md | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/references/methodology.md | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/review-library/alignment-review/SKILL.md | ✓ | ✓ | ✗ 部署位尚无此文件（待部署）: /home/terry/.zcode/skills | ✓ | pending |
| skills/task-planner/scripts/selftest-methodology.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/templates/json/code-edit.template.json | ✓ | ✓ | ✗ 部署位内容漂移: /home/terry/.zcode/skills/task- | ✓ | open |
| skills/task-planner/templates/json/task_plan.template.json | ✓ | ✓ | ✗ 部署位内容漂移: /home/terry/.zcode/skills/task- | ✓ | open |
| skills/task-planner/templates/task_plan.md | ✓ | ✓ | ✗ 部署位内容漂移: /home/terry/.zcode/skills/task- | ✓ | open |
| skills/task-planner/templates/variant/longform-continuity-type.md | ✓ | ✗ 净增锚 CHANGES_REQUESTED 未同步至 skills/task-p | ✓ | ✓ | open |
| skills/task-planner/templates/variant/writing-type.md | ✓ | ✗ 净增锚 CHANGES_REQUESTED 未同步至 skills/task-p | ✓ | ✓ | open |
| skills/task-planner/templates/json/longform-continuity.template.json | ✓ | ✗ 配对权威源缺锚 CHANGES_REQUESTED（源=skills/task- | ✓ | ✓ | open |
| skills/task-planner/templates/json/writing.template.json | ✓ | ✗ 配对权威源缺锚 CHANGES_REQUESTED（源=skills/task- | ✓ | ✓ | open |

## 缺项清单

- [O1] skills/task-planner/review-library/alignment-review/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.zcode/skills/task-planner/review-library/alignment-review/SKILL.md → pending
- [O2] skills/task-planner/review-library/alignment-review/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.claude/skills/task-planner/review-library/alignment-review/SKILL.md → pending
- [O3] skills/task-planner/review-library/alignment-review/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.config/opencode/skills/task-planner/review-library/alignment-review/SKILL.md → pending
- [O4] skills/task-planner/review-library/alignment-review/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.cursor/skills/task-planner/review-library/alignment-review/SKILL.md → pending
- [O5] skills/task-planner/review-library/alignment-review/SKILL.md / mirror — 部署位尚无此文件（待部署）: /home/terry/.agents/skills/task-planner/review-library/alignment-review/SKILL.md → pending
- [O6] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.zcode/skills/task-planner/templates/json/code-edit.template.json → open
- [O7] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.claude/skills/task-planner/templates/json/code-edit.template.json → open
- [O8] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.config/opencode/skills/task-planner/templates/json/code-edit.template.json → open
- [O9] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.cursor/skills/task-planner/templates/json/code-edit.template.json → open
- [O10] skills/task-planner/templates/json/code-edit.template.json / mirror — 部署位内容漂移: /home/terry/.agents/skills/task-planner/templates/json/code-edit.template.json → open
- [O11] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.zcode/skills/task-planner/templates/json/task_plan.template.json → open
- [O12] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.claude/skills/task-planner/templates/json/task_plan.template.json → open
- [O13] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.config/opencode/skills/task-planner/templates/json/task_plan.template.json → open
- [O14] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.cursor/skills/task-planner/templates/json/task_plan.template.json → open
- [O15] skills/task-planner/templates/json/task_plan.template.json / mirror — 部署位内容漂移: /home/terry/.agents/skills/task-planner/templates/json/task_plan.template.json → open
- [O16] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.zcode/skills/task-planner/templates/task_plan.md → open
- [O17] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.claude/skills/task-planner/templates/task_plan.md → open
- [O18] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.config/opencode/skills/task-planner/templates/task_plan.md → open
- [O19] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.cursor/skills/task-planner/templates/task_plan.md → open
- [O20] skills/task-planner/templates/task_plan.md / mirror — 部署位内容漂移: /home/terry/.agents/skills/task-planner/templates/task_plan.md → open
- [O21] skills/task-planner/templates/variant/longform-continuity-type.md / reference — 净增锚 CHANGES_REQUESTED 未同步至 skills/task-planner/templates/json/longform-continuity.template.json → open
- [O22] skills/task-planner/templates/json/longform-continuity.template.json / reference — 配对权威源缺锚 CHANGES_REQUESTED（源=skills/task-planner/templates/variant/longform-continuity-type.md） → open
- [O23] skills/task-planner/templates/variant/longform-continuity-type.md / reference — 净增锚 G1 未同步至 skills/task-planner/templates/json/longform-continuity.template.json → open
- [O24] skills/task-planner/templates/json/longform-continuity.template.json / reference — 配对权威源缺锚 G1（源=skills/task-planner/templates/variant/longform-continuity-type.md） → open
- [O25] skills/task-planner/templates/variant/longform-continuity-type.md / reference — 净增锚 G2 未同步至 skills/task-planner/templates/json/longform-continuity.template.json → open
- [O26] skills/task-planner/templates/json/longform-continuity.template.json / reference — 配对权威源缺锚 G2（源=skills/task-planner/templates/variant/longform-continuity-type.md） → open
- [O27] skills/task-planner/templates/variant/longform-continuity-type.md / reference — 净增锚 G3 未同步至 skills/task-planner/templates/json/longform-continuity.template.json → open
- [O28] skills/task-planner/templates/json/longform-continuity.template.json / reference — 配对权威源缺锚 G3（源=skills/task-planner/templates/variant/longform-continuity-type.md） → open
- [O29] skills/task-planner/templates/variant/longform-continuity-type.md / reference — 净增锚 G5 未同步至 skills/task-planner/templates/json/longform-continuity.template.json → open
- [O30] skills/task-planner/templates/json/longform-continuity.template.json / reference — 配对权威源缺锚 G5（源=skills/task-planner/templates/variant/longform-continuity-type.md） → open
- [O31] skills/task-planner/templates/variant/writing-type.md / reference — 净增锚 CHANGES_REQUESTED 未同步至 skills/task-planner/templates/json/writing.template.json → open
- [O32] skills/task-planner/templates/json/writing.template.json / reference — 配对权威源缺锚 CHANGES_REQUESTED（源=skills/task-planner/templates/variant/writing-type.md） → open
- [O33] skills/task-planner/templates/variant/writing-type.md / reference — 净增锚 G1 未同步至 skills/task-planner/templates/json/writing.template.json → open
- [O34] skills/task-planner/templates/json/writing.template.json / reference — 配对权威源缺锚 G1（源=skills/task-planner/templates/variant/writing-type.md） → open
- [O35] skills/task-planner/templates/variant/writing-type.md / reference — 净增锚 G5 未同步至 skills/task-planner/templates/json/writing.template.json → open
- [O36] skills/task-planner/templates/json/writing.template.json / reference — 配对权威源缺锚 G5（源=skills/task-planner/templates/variant/writing-type.md） → open
