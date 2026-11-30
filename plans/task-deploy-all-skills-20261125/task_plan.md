<!-- template_type: l0-lite -->
# Task Plan: task-deploy-all-skills-20261125
plan_tier: mini
## Goal
- 将仓库 skills/ 下全部 skill 部署到所有部署位，纠正上一轮只覆盖 task-planner 的范围错误
## 输出示例
```
SKILL              SLOT                                      STATUS
task-planner       ~/.zcode/skills/task-planner              IDENTICAL
task-dispatch      ~/.zcode/skills/task-dispatch             DRIFT -> synced
...                ...                                       ...
SUMMARY: <N> skills × <M> slots; drift=<K> synced=<K> fail=<F>
```
## VC
| VC | 验收 | 命令 |
|---|---|---|
| VC-1 | 全部 skill × 全部部署位逐位 diff | `for s in skills/*; do for d in slots; do diff -rq ...; done; done` |
| VC-2 | verify.sh 与基线同集 | `TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh` |
## Scope
- 只读审计优先；仅差异文件备份后同步；薄壳 SKILL.md 平台 frontmatter 保留；不新建未在既有部署范围的槽位
