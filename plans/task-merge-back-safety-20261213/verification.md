<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-merge-back-safety-20261213

- task_id: `task-merge-back-safety-20261213`
- 时间: created_at=2026-12-13T00:05:11Z / updated_at=2026-12-13T01:58:00Z

## Goal (1 sentence)
- smart-merge-back.sh 在实际合并前审查预演合并树，产生结构化缺陷分析与 go/no-go 依据，硬风险默认拒绝且不得由报告自填结论绕过
- 修正合并顺序为分析→合并→stage-advance→deploy→清理，失败保留现场并提供 git revert -m 1 回滚锚
- PROTECTED 正则由 scripts/lib/protected-paths.sh 单一提供并校验 SHA-256，解析失败或正则不一致硬失败，禁止静默 SKIPPED

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pending | 新合并分析 selftest 覆盖 HR1-HR4、HR-harness、exit 9-14（含 12 外来报告路径冲突）、报告原子覆盖、过期分析、fail-closed、ALREADY_MERGED 不跑 M 且保留原 token，并全部通过 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "/mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213" && bash skills/task-planner/scripts/selftest-smart-merge-analysis.sh |  |  |
| VC-2 | pending | 既有合并回归套件在文件级 ENFORCE=off 隔离下原断言不变且通过；新增与改动脚本语法检查通过 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash skills/task-planner/scripts/selftest-smart-merge.sh && bash skills/task-planner/scripts/selftest-deploy-all-skills.sh && bash skills/task-planner/scripts/selftest-stage-advance.sh && bash -n skills/task-planner/scripts/smart-merge-back.sh && bash -n skills/task-planner/scripts/lib/cc-main-gates.sh && bash -n skills/task-planner/scripts/lib/protected-paths.sh |  |  |
| VC-3 | pending | selftest 注册表与受影响选集一致：新增 selftest 已登记，registry 自守护通过，smart-merge-back 选集包含 registry 五套件、卫星两套件与新增套件 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash skills/task-planner/scripts/selftest-registry.sh && grep -q selftest-smart-merge-analysis skills/task-planner/scripts/selftest-registry.tsv && grep -qE "^smart-merge-back.(.* )?selftest-smart-merge([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-smart-merge-analysis([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-review-library([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-pointer-lifecycle([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-deploy-all-skills([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-stage-advance([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-worktree-required([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-worktree-gate([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh |  |  |
| VC-4 | pending | 时序一（合并前）：worktree 内跑受影响集，FAIL 清单须包含于先行落盘的 master 基线 FAIL 清单（零新增失败，runner rc 非零不等于 FAIL）；须在 S6 合并前实跑留证，事后补跑无效；时序二（合并部署后）：主仓对 --deploy 默认全部槽位（现 5 位）加 ~/.agents 位 cmp 三个改动脚本一致，再跑 verify rc=0 后置 pass [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash skills/task-planner/scripts/run-selftests.sh --fresh --affected --base master |  |  |
| VC-5 | pending | PROTECTED 专属用例：protected-paths.sh 导出值与 SHA-256 与 cc-main-gates 消费值一致；损坏 plan-state 与哈希不一致均硬失败并输出固定 token；须在 S6 合并前（worktree 仍在）置 pass [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "/mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213" && bash skills/task-planner/scripts/selftest-smart-merge-analysis.sh |  |  |
| VC-6 | pass | P1 阶段内静态验收：protected-paths.sh 与 cc-main-gates.sh 语法通过，PROTECTED 正则与 SHA256 导出存在，cc 含 PLAN_STATE_UNPARSEABLE 硬失败分支 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "/mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213" && bash -n skills/task-planner/scripts/lib/protected-paths.sh && bash -n skills/task-planner/scripts/lib/cc-main-gates.sh && grep -q TASK_PLANNER_PROTECTED_REGEX_SHA256 skills/task-planner/scripts/lib/protected-paths.sh && grep -q PLAN_STATE_UNPARSEABLE skills/task-planner/scripts/lib/cc-main-gates.sh |  |  |
| VC-7 | pending | P2 阶段内静态验收：smart-merge-back.sh 语法通过且含 exit 9-14 与 M 分析入口，清理段晚于 deploy 段 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash -n skills/task-planner/scripts/smart-merge-back.sh && grep -q merge-analysis skills/task-planner/scripts/smart-merge-back.sh && grep -q MERGE_ANALYSIS skills/task-planner/scripts/smart-merge-back.sh && { d=0; c=0; n=0; while IFS= read -r l; do n=$((n+1)); case "$l" in *"---------- --deploy"*) d=$n;; *"worktree remove"*) c=$n;; esac; done < skills/task-planner/scripts/smart-merge-back.sh; } && test "$d" -gt 0 && test "$c" -gt "$d" |  |  |
| VC-8 | pass | P1 阶段内可实跑：worktree 两卫星套件通过；protected-paths 导出值 sha256 自校验一致 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash skills/task-discipline/scripts/selftest-worktree-gate.sh && bash skills/task-discipline/scripts/selftest-worktree-required.sh && bash skills/task-planner/scripts/lib/protected-paths.sh --selfcheck |  |  |
| VC-9 | pending | P2 阶段内可实跑：ENFORCE=off 下既有 smart-merge 套件原断言通过 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off bash skills/task-planner/scripts/selftest-smart-merge.sh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：EX-1（merge-analysis.json / JSON → VC-1）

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
| SPEC-1 | cmp 部署位脚本 == 源码脚本 且 verify rc=0 |  | 待终验 | AGENTS.md:1 | 待终验 |
| SPEC-2 | git worktree list 中 wt/task-merge-back-safety-20261213 存在数 =1 且 merge 后 HEAD tree == tree_oid，否则 exit 9-14 |  | 待终验 | skills/task-planner/references/worktree-isolation.md:105 | 待终验 |
| SPEC-3 | VC 数 ≥5 且每 Phase V-N 数 ≥2 且全部 PASS |  | 待终验 | skills/verification-gate/references/critical-rules-verification.md:27 | 待终验 |
| SPEC-4 | grep HR1/HR2/HR3/HR4 在 smart-merge-back.sh 均有判定式且 selftest 覆盖 ≥1 正例+1 负例 |  | 待终验 | AGENTS.md:1 | 待终验 |
