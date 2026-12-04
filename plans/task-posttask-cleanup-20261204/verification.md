<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-posttask-cleanup-20261204

- task_id: `task-posttask-cleanup-20261204`
- 时间: created_at=2026-12-04T02:50:40Z / updated_at=2026-12-04T16:56:24Z

## Goal (1 sentence)
- 任务收尾同步清理机制落地为卫星 skill skills/sync-cleanup/（四件套：SKILL.md+protocol+门①残留扫描+门②垃圾盘点判废）+核心消费点接线+Rule 127 条款+selftest+可审查实物+部署闭环

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | selftest-sync-cleanup 与 selftest-sweep-garbage 全 PASS 且 run-selftests 接入成功；SPEC-1 判定式核验=锚注释 Rules 1-127 grep 命中+§4 闭环全走（bash -n→install→verify→selftest→提交） | bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/run-selftests.sh --fresh |  |  |
| VC2 | pass | examples/sync-cleanup-demo C1-C8 实跑全 PASS（C2 负控制必须真实 FAIL）；SPEC-2 判定式核验=CLAUDE.md:35 锚一致+模板同步行与 SYNC-CLEANUP GATE 同源（grep ≥1） | 见 examples/sync-cleanup-demo/review.md 输出对照表 |  |  |
| VC3 | pass | 部署闭环：install.sh --no-backup 后实位 verify.sh N pass/0 fail，部署位形态实测 | env TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |  |
| VC4 | pass | 判别性回放：门①检出本仓真实 Markdown→Python+JSON 面残留≥1、处置后 PASS；门② dry-run 命中真实会话状态残留≥1 类 | 见 plans/task-posttask-cleanup-20261204/design-brief.md §7 |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（门②垃圾盘点报告 / JSON（sweep-report.json） → VC4）, OE-2（门①残留扫描输出与 C1-C8 审查 / 门输出文本+review.md 实测表 → VC2, VC4）, OE-3（收尾清理表「同步」行证据 / progress 证据行（[sync-cleanup]/[sweep] 行） → VC1, VC4）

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
outcome: COMPLETE
verified: 未经终验（forced）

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
| SPEC-1 | AGENTS.md 锚注释含 Rules 1-127→必须与 critical-rules.md 索引行同值；skills/ 机制改动命中→必须过 §4 闭环（bash -n→install→verify→selftest→提交）且 verify summary fail=0；否则=回查本机制接线 |  | 锚注释 Rules 1-127 同值命中（AGENTS.md×2/CLAUDE.md×1，fa7f6462）；闭环全走：bash -n OK→install verified→verify 41/0（P4 时点）→selftest 两件 11/0+9/0→提交链 dce2ace2 | AGENTS.md:75 | PASS |
| SPEC-2 | CLAUDE.md:35 锚=Rules 1-127→必须与 critical-rules.md 索引一致；模板收尾清理表含「同步」行→必须与 cc-main-gates SYNC-CLEANUP GATE 段同源（grep SYNC-CLEANUP ≥1 命中）；否则=回查 Rule 127 接线 |  | CLAUDE.md:35=Rules 1-127 与索引一致；模板:482「同步」行 grep 命中=1；cc-main-gates SYNC-CLEANUP 命中≥1（:1761 段+T11 wire 断言在 selftest 11/0 内复验） | CLAUDE.md:35 | PASS |
