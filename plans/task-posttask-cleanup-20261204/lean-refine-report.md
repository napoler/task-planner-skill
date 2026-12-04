# lean-refine 降复杂度精简报告 — task-posttask-cleanup-20261204

> 依据：Rule 124 / lean-refine 技能；执行时点=终验门 `check-complete.sh` 前；扫描面=本任务新增面（`skills/sync-cleanup/**`、核心接线三处、`examples/sync-cleanup-demo/**`、计划簿记）。
> 结论：**无冗余对象可精简（首发机制，无存量重复实现/死代码/双源真相）**；保留项见 §4。

## E1 行为输出（精简前后等价性证据）
| 行为面 | 命令/证据 | 实测结果 |
|---|---|---|
| 门①残留扫描 selftest | `cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/run-selftests.sh --only sync-cleanup` | rc=0 PASS=11 FAIL=0（`progress.md:96`） |
| 门②垃圾盘点 selftest | `cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/run-selftests.sh --only sweep-garbage` | rc=0 PASS=9 FAIL=0（`progress.md:96`） |
| C1-C8 可审查实物 | `/mnt/data/dev/task-planner-skill/examples/sync-cleanup-demo/review.md` | C2 负控制真实 FAIL、C3 处置后 PASS（`verification.md:15`） |
| 判别性回放 | `/mnt/data/dev/task-planner-skill/plans/task-posttask-cleanup-20261204/design-brief.md` §7 | 门①真残留≥1 命中→处置后 PASS；门②真会话残留 26 项（`verification.md:17`） |
| 回归 | lean-refine 20/20、temp-hygiene 8/8 | 零新增 FAIL（`progress.md:95`） |

## E2 接口面（对外契约，精简不得删）
| 接口 | 路径 | 消费方 |
|---|---|---|
| 卫星 skill 入口 | `/mnt/data/dev/task-planner-skill/skills/sync-cleanup/SKILL.md` | Agent 加载（两位部署形态实测） |
| 门① CLI | `/mnt/data/dev/task-planner-skill/skills/sync-cleanup/scripts/check-sync-cleanup.sh` | 任务收尾直接调用 + selftest |
| 门② CLI | `/mnt/data/dev/task-planner-skill/skills/sync-cleanup/scripts/sweep-garbage.sh` | dry-run 默认 / `--execute` 显式判废 |
| 协议说明 | `/mnt/data/dev/task-planner-skill/skills/sync-cleanup/references/protocol.md` | from→to 声明与判废规则 |
| 核心接线① | `/mnt/data/dev/task-planner-skill/skills/task-planner/templates/task_plan.md:482` | 收尾清理表「同步」行 |
| 核心接线② | `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/lib/cc-main-gates.sh:1761` | SYNC-CLEANUP GATE 终验门 |
| 核心接线③ | `/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules-part05.md:204` | Rule 127 条款 |
| 权威实物 | `/mnt/data/dev/task-planner-skill/examples/sync-cleanup-demo/review.md` | C1-C8 复核入口 |

## E3 引用完整性（精简后不得留死链）
| 检查项 | 命令 | 结果 |
|---|---|---|
| Rule 127 锚三处同值 | `cd /mnt/data/dev/task-planner-skill && grep -n 'Rules 1-127' AGENTS.md CLAUDE.md` | 命中（`verification.md:56`） |
| 模板同步行同源 | `cd /mnt/data/dev/task-planner-skill && grep -n '同步' skills/task-planner/templates/task_plan.md` | `:482` 命中 |
| GATE 段存在 | `cd /mnt/data/dev/task-planner-skill && grep -n 'SYNC-CLEANUP GATE' skills/task-planner/scripts/lib/cc-main-gates.sh` | `:1761` 命中 |
| selftest 登记 | `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-registry.tsv` | 两件已登记，包装器可发现 |

## 精简判定与保留项
- 重复实现：无（门①扫描 / 门②盘点职责互斥，无交叠函数）。
- 死代码：无（双门脚本全部被 SKILL.md、selftest、GATE 三面消费）。
- 双源真相：无（from→to 声明唯一落 `plan-state.json` changes 段，模板/GATE 只消费不重写）。
- KEEP-1：`check-sync-cleanup.sh`（6.1K）与 `sweep-garbage.sh`（8.5K）超 5K 推荐线——拆分为多文件会破坏单一 CLI 入口与 selftest 锚，属范围扩张，登记保留（`progress.md:92`）。
- 复核入口：`cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/run-selftests.sh --only sync-cleanup`。
