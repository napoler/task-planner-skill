<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-research-budget-gate-20261205

- task_id: `task-research-budget-gate-20261205`
- 时间: created_at=2026-12-05T01:58:07Z / updated_at=2026-12-05T03:01:11Z

## Goal (1 sentence)
- 四层封堵机制全链路交付且部署位实测生效:hook第4次scan当场拦/计划门拒调研类主进程执行体/登记对账假豁免终验FAIL/审计WARN;判例形态回放三层命中

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 语法:全部改动 sh 脚本 bash -n rc0;jq hooks 合法 | bash -n 全改+jq -e hooks.zcode.json | worktree S9:bash -n 全过 rc0+HOOKS-N-OK+JQ-OK |  |
| VC-2 | pass | selftest-research-budget 全 PASS(TH+TC 18 用例) | bash skills/task-planner/scripts/selftest-research-budget.sh | 18/18 PASS 双跑(worktree+部署位)+plan/receipt 豁免理由严格断言 |  |
| VC-3 | pass | 回归五门 rc0 | 五 selftest 顺序跑 | context-pressure 9/9(纪元级联后)+plan-dispatch 12/12+dispatch 31/31+spec-baseline 36/36 |  |
| VC-4 | pass | 部署位 verify 0 fail 含 matcher 对账 | TASK_PLANNER_ROOT=部署位 bash lib/verify.sh | 41 pass/0 fail rc0,matcher 13 工具契约一致 |  |
| VC-5 | pass | 部署位抽跑+hook 真实阻断探针 | 部署位 selftest+zcode-pretooluse 直调超阈探针 | 部署位 18/18+第4次 Grep rc=2 完整4行 [research-budget] 阻断输出 |  |
| VC-6 | pass | 判例回放三层命中 | selftest RB-14 | RB-14 判例形态(hook拦+audit WARN+plan rc1)含于 18/18 PASS |  |
| VC-7 | pass | 通用面三问登记 findings | grep findings | analysis-delegation §10 通用面三问自检表+findings F-GAPFIX/F-EPOCHDEBT/F-REGRESS 登记 |  |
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
