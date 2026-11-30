<!-- template_type: l0-lite -->
# Task Plan: task-agents-pointer-20261125
plan_tier: mini
## Goal
- 把 AGENTS.md §2.5 收敛为指向 Rule 113.10 的指针，消除项目指令与端点规范的双源漂移
## VC
| VC | 验收 | 命令 |
|---|---|---|
| VC-1 | §2.5 仅导航且权威锚在位 | `grep -n 'Rule 113.10' AGENTS.md` |
## Scope
- AGENTS.md 单文件纯文档改动，≤30 行；不进部署链路，无需 redeploy
