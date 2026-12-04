<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-stopfix-20261204

- task_id: `task-stopfix-20261204`
- 时间: created_at=2026-12-04T04:04:33Z / updated_at=2026-12-04T05:22:31Z

## Goal (1 sentence)
- 根治部署版三类系统级缺陷（hook 延迟爆炸/跨会话计划串扰/派发误拦截），使任务恢复基本一次性执行完成

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | resolve-plan-dir.sh 无指针路径 ≤100ms 且无指针会话零计划催逼注入（绑定 SPEC-1/SPEC-4；实测 0.01s/零注入） | /usr/bin/time -f %es bash /home/terry/.zcode/skills/task-planner/scripts/resolve-plan-dir.sh /mnt/data/dev/task-planner-skill sess_probe_lock |  |  |
| VC2 | pass | check-dispatch 仅 env 锚定走 enforce，路径字面量自声明降 warn 放行（绑定 SPEC-2 阈值面；实测 exit 0+warn） | bash /home/terry/.zcode/skills/task-planner/scripts/check-dispatch.sh pretool /tmp/probe-prompt-stopfix.txt sess_probe_lock |  |  |
| VC3 | pass | SessionStart 带 git 快照 ≤10s 且 hook 8s 超时 <10 次/日；verify pass ≥41 且 fail=0（绑定 SPEC-3；实测 41/0） | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：EX1（六文件 hook 修复（resolver/posttooluse/sessionstart/dispatch/worktree-gate/config） / 探针实测输出 → VC1, VC2, VC3）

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
| SPEC-1 | verify.sh fail 数 = 0 且 selftest FAIL 数 = 0 | bash lib/verify.sh + selftest | 41 pass / 0 fail | AGENTS.md:1 | PASS |
| SPEC-2 | todo_sync_interval_calls ≥ 20 且 plan_update_interval_minutes ≥ 30 | python3 -c json.load(config.json) | 20/30 | skills/task-planner/config.json:287 | PASS |
| SPEC-3 | verify pass ≥ 41 且 fail = 0 | TASK_PLANNER_ROOT=... bash lib/verify.sh | 41 pass / 0 fail | skills/task-planner/lib/verify.sh:1 | PASS |
| SPEC-4 | resolver 无指针耗时 ≤ 100ms 且 hook 超时 < 10 次/日 | /usr/bin/time resolver 探针 | 0.01s | skills/task-planner/scripts/resolve-plan-dir.sh:118 | PASS |
