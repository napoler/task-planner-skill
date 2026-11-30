<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-audit-cap-scope-20261201

- task_id: `task-audit-cap-scope-20261201`
- 时间: created_at=2026-11-30T21:01:47Z / updated_at=2026-11-30T21:12:39Z

## Goal (1 sentence)
- [audit-cap] hook 只拦审计体清单（critic/Verifier/auditor/reviewer/drift-checker/quality-check/linter，大小写不敏感子串，env TASK_PLANNER_AUDIT_BODIES 可覆盖），执行体（executor/code-assistant 等）放行；subagent_type 缺失保守仍拦；decision-arbiter 仍为唯一终裁出口

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pending | 判别性：audits≥2 REJECTED 且无 APPROVED/无 [audit-converge] 时，critic/Verifier/agent-quality-auditor 与缺失 subagent_type 被 [audit-cap] 拦（rc=2）；executor/decision-arbiter 放行（rc=0 无 [audit-cap]）；<2 轮、已 converge、env 覆盖清单三组对照成立 | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-audit-cap-scope-20261201 && bash -n skills/task-planner/scripts/zcode-pretooluse.sh && bash skills/task-planner/scripts/selftest-audit-cap-scope.sh |  |  |
| VC2 | pending | 回归：selftest-dispatch（hook Agent 分支）全 PASS；selftest-registry 通过（新 selftest 已登记）；全量 run-selftests --fresh = 130/130（129+1），报告实际数 | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-audit-cap-scope-20261201 && bash skills/task-planner/scripts/selftest-dispatch.sh && bash skills/task-planner/scripts/selftest-registry.sh && bash skills/task-planner/scripts/run-selftests.sh --fresh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（[audit-cap] hook 收窄：只拦审计体清单、执行体放行（skills/task-planner/scripts/zcode-pretooluse.sh L159-165 源码 diff）+ 判别性 selftest（selftest-audit-cap-scope.sh）+ 审查命令 / bash 源码（PreToolUse hook）+ bash selftest + tsv registry 行 → VC1, VC2）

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
