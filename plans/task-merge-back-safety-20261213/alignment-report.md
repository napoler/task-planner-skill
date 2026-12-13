# 对齐任务报告 · task-merge-back-safety-20261213

- 基线: `ff089a65efc8`
- 变更集: 15 文件
- open_count: **0**

## 逐文件 × 四族核对

| 文件 | 字面面 | 引用面 | 部署镜像面 | 断言面 | 状态 |
|---|---|---|---|---|---|
| authority/.authority-log.jsonl | ✓ | ✓ | ✓ | ✓ | closed |
| authority/.render-manifest.json | ✓ | ✓ | ✓ | ✓ | closed |
| authority/INDEX.md | ✓ | ✓ | ✓ | ✓ | closed |
| authority/auth-decision.jsonl | ✓ | ✓ | ✓ | ✓ | closed |
| authority/auth-decision.md | ✓ | ✓ | ✓ | ✓ | closed |
| skills/alignment-task/scripts/alignment-task.py | ✓ | ✓ | ✗ 部署位尚无此文件（待部署）: /home/terry/.continue/ski | ✓ | pending |
| skills/task-planner/scripts/lib/cc-main-gates.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/lib/protected-paths.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/run-selftests.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/selftest-deploy-all-skills.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/selftest-registry.tsv | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/selftest-smart-merge-analysis.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/selftest-smart-merge.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/selftest-stage-advance.sh | ✓ | ✓ | ✓ | ✓ | closed |
| skills/task-planner/scripts/smart-merge-back.sh | ✓ | ✓ | ✓ | ✓ | closed |

## 缺项清单

- [O1] skills/alignment-task/scripts/alignment-task.py / mirror — 部署位尚无此文件（待部署）: /home/terry/.continue/skills/alignment-task/scripts/alignment-task.py → pending
