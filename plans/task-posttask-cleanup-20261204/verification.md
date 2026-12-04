<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-posttask-cleanup-20261204

- task_id: `task-posttask-cleanup-20261204`
- 时间: created_at=2026-12-04T02:50:40Z / updated_at=2026-12-04T14:00:15Z

## Goal (1 sentence)
- 任务收尾同步清理机制落地为卫星 skill skills/sync-cleanup/（四件套：SKILL.md+protocol+门①残留扫描+门②垃圾盘点判废）+核心消费点接线+Rule 127 条款+selftest+可审查实物+部署闭环

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | selftest-sync-cleanup.sh 与 selftest-sweep-garbage.sh 全 PASS 且 run-selftests 接入成功 | bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/run-selftests.sh --fresh |  |  |
| VC2 | pass | examples/sync-cleanup-demo C1-C8 审查命令实跑全 PASS（C2 负控制必须真实 FAIL） | 见 examples/sync-cleanup-demo/review.md 输出对照表 |  |  |
| VC3 | pass | 部署闭环：install.sh --no-backup 后实位 verify.sh N pass/0 fail，部署位形态实测 | env TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |  |
| VC4 | pass | 判别性回放：门①检出本仓真实 Markdown→Python+JSON 面残留≥1、处置后 PASS；门② dry-run 命中真实会话状态残留≥1 类 | 见 plans/task-posttask-cleanup-20261204/design-brief.md §7 |  |  |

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

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-1 | 若本任务改动 skills/（sync-cleanup/Rule127/接线）→必须逐条对照 AGENTS.md §2 源码-部署位判定、§4 标准闭环、§5 脚本规范核验；若 AGENTS.md 闭环/规范条款变化→必须回查 sync-cleanup 门与本机制是否受影响 | TASK_PLANNER_ROOT 实位 verify.sh+run-selftests --only sync-cleanup,sweep-garbage+grep Rules 1-127 | §2 源码-部署位判定遵守（改 skills/ 源码→install.sh→verify 对账）；§4 闭环全走（bash -n→install→verify→selftest→提交）；§5 脚本规范符合（set -euo pipefail/dry-run 默认/退出码契约/纯 shell）；锚注释 1-127 已同步（fa7f6462）；双 selftest 9/0+7/0 | AGENTS.md:75 | PASS |
| SPEC-2 | 若本任务改动核心引擎或模板→必须对照 CLAUDE.md 机制细节核验四文件罗盘/收尾清理表消费链；若 CLAUDE.md 机制文档变化→必须回查 Rule 127 双门接线是否同步 | grep 收尾清理表同步行+CLAUDE.md:35 锚+接线 grep | CLAUDE.md 全文 100 行核读无冲突；四文件罗盘/收尾清理表消费链一致；锚注释 1-127 已同步（fa7f6462）；Rule 127 接线（cc-main-gates:1761+模板:482）与 CLAUDE.md 机制描述互认 | CLAUDE.md:35 | PASS |
