<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-research-budget-gate-20261205

- task_id: `task-research-budget-gate-20261205`
- 时间: created_at=2026-12-05T01:58:07Z / updated_at=2026-12-05T02:44:28Z

## Goal (1 sentence)
- 四层封堵机制全链路交付且部署位实测生效:hook第4次scan当场拦/计划门拒调研类主进程执行体/登记对账假豁免终验FAIL/审计WARN;判例形态回放三层命中

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pending | 语法:全部改动 sh 脚本 bash -n rc0;config.json jsonschema 校验过 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash -n skills/task-planner/scripts/check-research-budget.sh skills/task-planner/scripts/audit-context-bloat.sh skills/task-planner/scripts/zcode-pretooluse.sh skills/task-planner/scripts/attest-plan.sh skills/task-planner/scripts/check-complete.sh skills/task-planner/scripts/selftest-research-budget.sh && jq -e . skills/task-planner/config/hooks.zcode.json >/dev/null |  |  |
| VC-2 | pending | selftest-research-budget.sh 全 PASS:TH01-05(hook阻断/白名单/子代理跳过/豁免/read阈)+TC01-10(计划门B1/豁免B2/对账B3/审计/legacy/判例回放TC09/边界TC10);SPEC-1 脚本规范与 SPEC-2 子代理优先基线在用例中生效 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash skills/task-planner/scripts/selftest-research-budget.sh |  |  |
| VC-3 | pending | 回归四门 rc0:selftest-plan-dispatch + selftest-dispatch + selftest-context-pressure + selftest-spec-baseline(未破坏既有门/hook链/spec基线) | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash skills/task-planner/scripts/selftest-plan-dispatch.sh && bash skills/task-planner/scripts/selftest-dispatch.sh && bash skills/task-planner/scripts/selftest-context-pressure.sh && bash skills/task-planner/scripts/selftest-spec-baseline.sh |  |  |
| VC-4 | pending | 部署位 verify.sh:N pass/0 fail 退出码0(含 PreToolUse matcher 扩5工具后 hooks 契约逐字对账) | TASK_PLANNER_ROOT=/home/terry/.zcode/skills/task-planner bash /home/terry/.zcode/skills/task-planner/lib/verify.sh |  |  |
| VC-5 | pending | 部署位抽跑 TC01/TC07/TC09 rc0 + hook 链路真实验证:部署位会话发超阈 Grep 观察到 [research-budget] exit 2 阻断输出 | cd /tmp && TASK_PLANNER_MODEL_IO= bash /home/terry/.zcode/skills/task-planner/scripts/selftest-research-budget.sh && bash /home/terry/.zcode/skills/task-planner/scripts/check-research-budget.sh pretool 阻断探针 |  |  |
| VC-6 | pending | 判例回放 TC09 命中:按 sess_2dddfbb0 形态(主进程连续 scan≥4)构造 fixture,hook 拦截+计划门 B1+审计 WARN 三层全部命中 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash skills/task-planner/scripts/selftest-research-budget.sh 2>&1 ｜ grep -c PASS |  |  |
| VC-7 | pending | 通用面三问登记 findings:①换项目/源类型机制成立(词表/白名单/阈值全开放声明)②与 Rule126+context-pressure 互认零双口径③部署位形态实测(全量部署位) | grep -c 通用面 $PWD/plans/task-research-budget-gate-20261205/findings.md |  |  |
| VC-8 | pending | 合并收尾:主仓 merge --no-ff wt 分支后 git log 复验+关键文件 Read 复验+git worktree remove+git branch -d 清理完成 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill && git log --oneline -3 && git worktree list |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：EX1（Rule 130 主进程调研隔离与双阈值预算条款 / critical-rules.md 索引行 + critical-rules-part05.md 正文 → VC-2）, EX2（四层门输出样例(hook 阻断/计划门/审计) / stderr 文本行 → VC-2, VC-6）, EX3（计划预算声明行+findings 豁免登记格式 / task_plan.md 行 + findings.md 行 → VC-2）, EX4（selftest 用例集 / TH01-05 hook stdin mock + TC01-10 直接断言 → VC-2, VC-6）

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
| SPEC-1 | bash -n rc=0 且 grep set.*-euo.*pipefail 命中≥1 且阻断 exit=2 且验证失败 exit=1 | bash -n <script> && grep -c set.*-euo.*pipefail <script> | 待终验 | /home/terry/.zcode/worktrees/3574/task-planner-skill/AGENTS.md:110 | 待终验 |
| SPEC-2 | 调研类 S-unit 执行体=子代理 且 主进程调研有预算声明或豁免登记(双阈值 scan≤3/read≤10) | bash scripts/check-research-budget.sh plan <task_plan.md> → rc0 | 待终验 | /home/terry/.zcode/worktrees/3574/task-planner-skill/CLAUDE.md:11 | 待终验 |
