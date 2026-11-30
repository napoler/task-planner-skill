<!-- template_type: l0-lite -->
# Task Plan: task-deploy-all-skills-fix-20261126
plan_tier: mini
## Goal
- 修复 smart-merge-back --deploy 只部署 task-planner 的缺陷；补登记新增 selftest 消除 registry 回归
## VC
- `bash skills/task-planner/scripts/selftest-registry.sh` 与 `bash skills/task-planner/scripts/run-selftests.sh` 全绿；4 部署位脚本 md5 与 canonical 一致
## Scope
- 仅 selftest-registry.tsv 一行登记 + 部署位同步；不新增脚本、不改 hooks/config、不写 ~/.agents 保护区
