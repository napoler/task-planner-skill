<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-boundary-advance-20261127

- task_id: `task-boundary-advance-20261127`
- 时间: created_at=2026-11-26T19:54:14Z / updated_at=2026-11-26T21:05:32Z

## Goal (1 sentence)
- Phase1 Comet 蒸馏清单落盘（4 URL+本地锚，禁脑补）
- Phase2 边界门四件套（planctl 字段/check-scope 段/条款/selftest+examples）落地
- Phase3 推进门四件套（merge_back 写入/pending 登记/STAGE-ADVANCE GATE/SessionStart 注入+selftest）落地
- Phase4 全链回归零新增+部署对账+合并回+清理收口

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | 范围边界拦截 mutation 判别：夹具计划 scope-set 后 include 外写→非0+[scope-boundary] BLOCKED；删 scope_boundary 段→selftest-scope-boundary.sh FAIL（消费 SPEC-1） | bash skills/task-planner/scripts/selftest-scope-boundary.sh |  | R2, R7 |
| VC2 | pass | 存量兼容：无 scope_boundary 字段计划仅 WARN 一行且放行 exit 0 | bash skills/task-planner/scripts/selftest-scope-boundary.sh |  | R2 |
| VC3 | pass | merge_back 证据：smart-merge-back 成功路径写 isolation.merge_back=merged(sha) 且 stdout 含 [merge-back] | bash skills/task-planner/scripts/selftest-stage-advance.sh |  | R3 |
| VC4 | pass | STAGE-ADVANCE GATE 三态：两段式+merged+无rc→exit1；建-rc→PASS；N/A豁免→PASS；mutation 删GATE段→selftest-stage-advance.sh FAIL（消费 SPEC-3） | bash skills/task-planner/scripts/selftest-stage-advance.sh |  | R4, R7 |
| VC5 | pass | SessionStart 注入：存在未消费 followup-of:* 时输出 [stage2-pending] 块 | bash skills/task-planner/scripts/selftest-stage-advance.sh |  | R5 |
| VC6 | pass | 全量回归零新增：run-selftests --fresh FAIL集合==基线2（11-26 记录 112/114）AND INDEX 手改 grep==0 且行数≥1（消费 SPEC-2） | bash skills/task-planner/scripts/run-selftests.sh --fresh |  | R8 |
| VC7 | pass | 部署对账：install.sh+--deploy 后四位 diff=0、第五位 waiver 逐文件登记、verify.sh 0 fail | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  | R8 |
| VC8 | pass | 蒸馏来源锚齐全：findings 含 4 个官网 URL 实抓记录+本地文件:行号，无脑补段落 | grep -c docs.comet.rpamis.com <plan-dir>/findings.md |  | R6 |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：EX1（范围边界门实物（scope_boundary 字段+越界拦截输出） / code-block → VC1, VC2）, EX2（两段式推进门实物（merge_back 证据+pending 登记+GATE 阻断输出） / code-block → VC3, VC4）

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
| SPEC-1 | AGENTS.md/CLAUDE.md 规范基线：改动 skills/task-planner 后提交前必过 bash -n/py_compile + run-selftests --fresh FAIL==基线 + verify.sh 0 fail（消费 R8 闭环） |  | 待终验 | AGENTS.md:2 | 待终验 |
| SPEC-2 | INDEX.md 手改检测：grep -c 手改 == 0 且 sync-todos 刷新后行数>=1；收口走 archive-plan.sh/sync-todos.sh，禁手 Edit（判据: grep 计数==0 AND 行数>=1） |  | 待终验 | CLAUDE.md:11 | 待终验 |
| SPEC-3 | 源码位铁律消费：worktree 内 skills/ 改动（test -d tmp/worktrees/task-boundary-advance-20261127 == 1）AND 部署位只经 install/smart-merge-back --deploy（deploy diff==0） |  | 待终验 | AGENTS.md:2 | 待终验 |
