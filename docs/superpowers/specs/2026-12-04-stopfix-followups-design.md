# task-stopfix-20261204 遗留风险与观察项（承接物）

> 设计→批准→实施链已完成（用户 AskUserQuestion 2026-12-04 明选 P0+P1；六文件已合 master 2f969249 并部署，verify 41/0）。
> 本文档按 brainstorming 技能文档步骤登记**收尾后的遗留面**，供后续任务消费；不新开实施。

## 已消缺陷（修复锚）
| 缺陷 | 修复锚 |
|---|---|
| resolver mtime 兜底（1.2s/次 + 跨会话劫持） | `skills/task-planner/scripts/resolve-plan-dir.sh:118` |
| posttooluse 无效 ls -t 探测 | `skills/task-planner/scripts/zcode-posttooluse.sh`（resolver-first 块） |
| 自声明锚定误拦只读派发 | `skills/task-planner/scripts/check-dispatch.sh:333` |
| SessionStart 脏检查无界 git | `skills/task-planner/scripts/zcode-sessionstart.sh:96` 区块（timeout3+目录级） |
| worktree add 无界 | `skills/task-planner/scripts/check-worktree-gate.sh:236`（timeout 5 ×2） |
| 注入频率 | `skills/task-planner/config.json:287/293`（10→20 / 15→30） |

## 遗留观察项（非本任务范围，不实施）
| # | 觡察项 | 依据 | 建议 |
|---|---|---|---|
| O1 | ups-planned p95 贴 300ms 首超阈值波动 | A/B/A/B 交替复测（新旧交替超限=环境噪声） | 观察；持续>320ms 再优化 userpromptsubmit attest 缓存键 |
| O1b | userpromptsubmit 43KB 为最大注入体（43KB 脚本每次用户输入执行） | 部署位 ls 实测 | 后续减重候选 |
| O2 | 运行时进程周期性崩溃（本任务会话内 2 次） | SessionStart 注入“runtime exited unexpectedly”；`owner disconnected` 12-04×14 | 环境面：内存/桌面端稳定性自查 |
| O3 | plans/ 残留 81 个近期计划（>14d 判据未覆盖近期完结任务） | 归档后 plans/=82 项 | 后续按 plan-state.json outcome 判据二次归档 |
| O4 | provider 拒绝/all-providers-failed 基线（12-01×49） | 逐日日志成因分解 | 环境面：ccr 代理 192.168.123.36:3456 稳定性自查 |
| O5 | gate-schedule.tsv 门位声明一致性巡检 | f0f5877f 配置入库 | 后续 selftest 扩展候选 |

## 回滚锚
- 单提交回滚：`git revert 2f50725d`（六文件修复体）+ 重跑 `install.sh`；归档可逆（git mv 逆向）。
- 六点修复互相独立，可单点 revert。
