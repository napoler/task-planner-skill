<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-skill-compliance-fix-20261129

- task_id: `task-skill-compliance-fix-20261129`
- 时间: created_at=2026-11-28T22:58:31Z / updated_at=2026-11-29T03:10:32Z

## Goal (1 sentence)
- install/backup 止血：运行时残留不再进部署位
- 脚本可移植与并发安全：PRT-01 + S76-01

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | install-stub rsync 排除 .backup/.git/install.log/.zcode/__pycache__ | grep -c "exclude=.*backup.*git.*install.log" skills/task-planner/lib/install-stub.sh |  |  |
| VC-2 | pass | backup 根在技能树外 | grep -n task-planner-backups skills/task-planner/lib/backup.sh |  |  |
| VC-3 | pass | PRT 无仓库专属/家目录字面量 | grep -rn "/mnt/data/dev/task-planner-skill\｜/home/terry/.npm-global" skills/task-planner/scripts/selftest-stage-advance.sh skills/task-planner/scripts/selftest-scope-boundary.sh skills/task-planner/scripts/check-spec-route.sh ｜ wc -l |  |  |
| VC-4 | pass | settings 读改写有锁 | grep -n acquireLock skills/task-planner/scripts/register-hooks-cj.ts |  |  |
| VC-5 | pass | 受影响 selftest 全 PASS | bash skills/task-planner/scripts/selftest-verify-hooks.sh |  |  |
| VC-6 | pass | 改动面仅登记文件 | git show --stat --oneline HEAD~1 |  |  |
| VC-7 | pass | .backup 在源码与五槽均不存在且归档存在 | test ! -e skills/task-planner/.backup && ls ~/.task-planner-backups/task-planner-20261129 ｜ head |  |  |
| VC-8 | pass | 两个 S92 超限文件切分后每卷<=30000 且旧路径为 stub | wc -c skills/plan-research-router/references/critical-rules-research*.md skills/plan-template-kit/references/template-mapping*.md ｜ sort -n ｜ tail -3 |  |  |
| VC-9 | pass | check-lazy-refs rc=0 或 fail 数显著下降且 task-planner 入口<=26900B | bash skills/task-planner/scripts/check-lazy-refs.sh --root . >/dev/null 2>&1; echo rc=$?; wc -c skills/task-planner/SKILL.md |  |  |
| VC-10 | pass | 五位部署 IDENTICAL 且 verify 不劣于 29/2 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh 2>&1 ｜ tail -2 |  |  |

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
