<!-- template_type: l0-lite -->
# Task Plan: task-deploy-20261125
plan_tier: mini
## Goal
- 将 master 已合并的 skills/ 源码同步到部署位并对账；AGENTS.md 不进部署链路
## 输出示例
```
[DEPLOY] IDENTICAL: ~/.zcode/skills/task-planner
[DEPLOY] IDENTICAL: ~/.claude/skills/task-planner
[DEPLOY] IDENTICAL: ~/.config/opencode/skills/task-planner
[DEPLOY] IDENTICAL: ~/.cursor/skills/task-planner
[DEPLOY] IDENTICAL: ~/.continue/skills/task-planner
VERIFY: N pass / 0 fail
```
## VC
| VC | 验收 | 命令 |
|---|---|---|
| VC-1 | 五位逐位 diff 判向 | `for s in ...; do diff -rq skills/task-planner "$s" ...; done` |
## Scope
- 只读核对优先；仅差异文件备份后同步，保留薄壳 SKILL.md frontmatter
