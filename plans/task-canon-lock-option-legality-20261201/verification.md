<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-canon-lock-option-legality-20261201

- task_id: `task-canon-lock-option-legality-20261201`
- 时间: created_at=2026-11-30T18:13:45Z / updated_at=2026-11-30T22:39:24Z

## Goal (1 sentence)
- Rule 122 条款全文在位，覆盖既定项识别/选项合法性四禁/冲突消解/违规处置/机制五面
- 选项生成前消费触发点可发现（模板消费点表 ⑦）
- 机器断言防回潮（selftest-session-log.sh 扩展断言全 PASS）
- 规则计数/索引口径一致（Rules 1-122）
- 既定项台账（plan-state locked 段）+ 封存哈希 + 逐阶段 stamp，形成可对账的完整性链
- 五门接线：计划门(attest)/建议门(122.2)/执行门(phase-done stamp)/派发门(dispatch 契约)/交付门(check-complete)

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | Rule 122 全文在位（122.1-122.5 五子条） | grep -q 122.5 skills/task-planner/references/critical-rules-part05.md && grep -q 既定项 skills/task-planner/references/critical-rules-part05.md |  |  |
| VC2 | pass | 模板消费点表新增 ⑦ 选项生成前 行 | grep -q 选项生成前 skills/task-planner/templates/user-session-log.md |  |  |
| VC3 | pass | selftest-session-log 全断言 PASS | bash skills/task-planner/scripts/selftest-session-log.sh | selftest-session-log 31/31 PASS |  |
| VC4 | pass | 判例判别性验证：D1 假二选一被条款判为非法（示例实物含非法选项判定） | grep -q 非法选项 plans/task-canon-lock-option-legality-20261201/proposal-example.md |  |  |
| VC5 | pass | 语法检查 + 定向回归全绿 | bash -n skills/task-planner/scripts/selftest-session-log.sh && python3 -m py_compile skills/task-planner/scripts/planctl.py && bash skills/task-planner/scripts/run-selftests.sh --only session-log | bash -n + py_compile OK；run-selftests --only session-log PASS |  |
| VC6 | pass | 规则计数/索引口径统一为 Rules 1-122 | grep -rq 1-122 AGENTS.md skills/task-planner/SKILL.md skills/task-planner/references/critical-rules.md |  |  |
| VC7 | pass | 工作树(r2, 基于当前 master)改动清单 ⊆ scope include；无越界/跨计划删除 | git -C tmp/worktrees/task-canon-lock-option-legality-20261201 diff --stat | git diff --stat master = 15 M + 2 ??，均在 AGENTS.md / skills/task-planner/**；落后 master 问题已由 r2 重建消除 |  |
| VC8 | pass | 既定项台账可登记/封存/渲染：locked-add+seal 后 render 的 task_plan.md「🔒 不变量声明区」出现条目；selftest T02/T08a 判别 | bash skills/task-planner/scripts/selftest-locked-decisions.sh | fixture 内 locked-add+seal → locked-check PASS（T02），file 锚点渲染/校验 T08a PASS |  |
| VC9 | pass | 负例判别：改台账/删锚点/无授权 override 均 FAIL；有 uslog 授权 override 才 PASS | bash skills/task-planner/scripts/selftest-locked-decisions.sh | selftest-locked-decisions 17/17 PASS（含篡改/锚点缺失/无授权 override/stamp 失效负例） |  |
| VC10 | pass | phase-done/attest 计划门/check-complete 终验三处接线在位，set/update 直改 complete 被拒 | grep -q locked-check skills/task-planner/scripts/check-complete.sh && grep -q locked-gate skills/task-planner/scripts/attest-plan.sh && bash skills/task-planner/scripts/selftest-locked-decisions.sh |  |  |
| VC11 | pass | 派发契约携带既定项清单锚（subagent_dispatch 模板 + Rule 122.5） | grep -q 既定项 skills/task-planner/templates/subagent_dispatch.md |  |  |
| VC12 | pass | SPEC-1 消费：改动仅落 skills/ 源仓（不触部署位），交付前 bash -n/py_compile/selftest 全绿 | bash -n skills/task-planner/scripts/check-complete.sh && python3 -m py_compile skills/task-planner/scripts/planctl.py |  |  |
| VC13 | pass | SPEC-2 消费：遵守 CLAUDE.md plan-state 唯一权威源/4 MD 派生视图禁手改 | grep -q 唯一权威源 skills/task-planner/SKILL.md |  |  |
| VC14 | pending | critic 对抗审查 APPROVED（C 级问题清零） | test -f plans/task-canon-lock-option-legality-20261201/audit-critic.md |  |  |
| VC15 | pending | Verifier 复核 PASS（VC 表与实跑一致，无虚报） | test -f plans/task-canon-lock-option-legality-20261201/audit-verifier.md |  |  |
| VC16 | pending | C-1 闭合（arbiter N1-N7）：登记+check 双端要求 item 出现在来源正文（uslog/file/decision）；全 free 只数 locked；add complete 拒绝；日志哈希链；122.8 文本改实测口径；T02 夹具改 uslog#1；原28断言不回归 | bash skills/task-planner/scripts/selftest-locked-decisions.sh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（Rule 122 条款草案 / markdown → VC1, VC4）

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
| SPEC-1 | grep -q 'Rules 1-122' SKILL.md = 1 且 bash -n/py_compile/selftest 退出码 = 0；仅改 skills/ 源仓 |  | 待终验 | AGENTS.md:1 | 待终验 |
| SPEC-2 | grep -q plan-state.json SKILL.md ≥1 且改后 selftest FAIL = 0 |  | 待终验 | CLAUDE.md:1 | 待终验 |
