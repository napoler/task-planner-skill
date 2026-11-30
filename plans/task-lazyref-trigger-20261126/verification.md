<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-lazyref-trigger-20261126

- task_id: `task-lazyref-trigger-20261126`
- 时间: created_at=2026-11-26T10:29:08Z / updated_at=2026-11-26T13:07:17Z

## Goal (1 sentence)
- Rule 116 惰性文件引入规范落地：core critical-rules.md ### 116（116.1 常载面判定原则+116.3 四判定门）+discipline 卫星接线指针+规则索引区间更新至 1-116
- 机器门 check-lazy-refs.sh 上线：L1 路径存在/L2 常载面触发标记/L3 简介存在/L4 可达性，fail-closed enforce+fixtures+selftest 含 mutation 判别
- 存量修复完成：census 66 指针（50 缺触发/36 缺简介）逐条补触发+简介；D2 死文件收编（longform-continuity-methodology.md 等常载面零指针文件）；门实跑 0 FAIL
- 部署闭环：install 后四位 verify 对账 diff=0、部署位跑门 PASS、全量 selftest 回归零新增 FAIL

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | core critical-rules.md 存在 ### 116 且含 116.1 常载面判定原则与 116.3 四判定门条款；discipline 卫星存在引用 core Rule 116 的接线指针条款；SKILL.md 规则索引行区间更新至 1-116；SPEC-1/SPEC-2 声明源已按处置行消费（AGENTS.md 仅区间行级更新、CLAUDE.md 零改动） | grep -n "### 116" skills/task-planner/references/critical-rules.md 与 grep -n "core Rule 116" skills/task-discipline/references/critical-rules-discipline.md 与 grep -n "1-116" skills/task-planner/SKILL.md 三者各命中 ≥1 | ### 116 @critical-rules.md:308（116.0-116.8 全子条）；101.6 接线 @discipline:713；SKILL.md 1-116 三处（9/239/319）；AGENTS.md 仅区间行级更新（61/100）；E 批次残渣清零后门复跑 172/0 |  |
| VC2 | pass | 门四判定实弹：合格 fixture PASS rc=0；缺触发/死路径/不可达 fixture 各自 FAIL rc=1；默认 enforce（非 warn） | 在 selftest 沙箱 fixtures 上实跑 bash skills/task-planner/scripts/check-lazy-refs.sh --root <fixture 各形态>，逐形态核对 rc 与 [lazyref] 输出 | selftest 沙箱四形态实跑 good rc=0/missing-trigger rc=1/dead-path rc=1/unreachable rc=1/exempt rc=0+mutation 判别 PASS；主进程亲跑复核 |  |
| VC3 | pass | selftest-lazy-refs.sh 全 PASS，且含 mutation 判别：删除合格 fixture 的触发标记后门必须转 FAIL（防判据可骗） | bash skills/task-planner/scripts/selftest-lazy-refs.sh，退出码 0 且输出含 mutation 判别 PASS | selftest 20 PASS=20 FAIL=0 rc=0（含 LR-18/19/20 文案二分断言+mutation 判别）；主进程亲跑复核 |  |
| VC4 | pass | 存量修复后对真实 skills 树实跑门：0 FAIL；L4 不可达清单=0 | bash skills/task-planner/scripts/check-lazy-refs.sh --root skills；rc=0 且输出 0 fail | 门真树终态 172 pass/0 fail rc=0（主进程实跑 worktree skills 树）；L1-L4 全绿；exempt=0 |  |
| VC5 | pending | 部署后各部署位 verify 对账 diff=0，且在部署位实跑门 PASS（部署位形态实测） | 部署同步后 TASK_PLANNER_ROOT=<部署位> bash <部署位>/task-planner/lib/verify.sh 对账；部署位跑 check-lazy-refs.sh rc=0 |  |  |
| VC6 | pending | 全量 selftest 回归 FAIL 集与改动前基线一致（零新增 FAIL）；出现 FAIL 时与 master 对照归因 | bash skills/task-planner/scripts/run-selftests.sh；FAIL 清单与基线差集=空 |  |  |
| VC7 | pass | 判例回放：longform-continuity-methodology.md 在 task-planner/SKILL.md 常载面获得带触发指针行，L4 判定对该文件由不可达转可达 | grep -n "longform-continuity-methodology" skills/task-planner/SKILL.md 命中且同行含 触发：；门输出不可达清单不含该文件 | SKILL.md:16/:323 两处指针行含 触发：；门 L4 reachable 含该文件；用户批评形态真数据回放闭环 |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（惰性指针规范形态 / Markdown → VC7）, OE-2（惰性指针普查明细 / Markdown表格 → VC4）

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
| SPEC-1 | AGENTS.md 改动行可 diff 追溯且逐字保留用户裁决原话（§2.5/§2.6 区间行更新），diff 行数 ≤5 且不动其它区块 |  | 待终验 | AGENTS.md:29 | 待终验 |
| SPEC-2 | CLAUDE.md未动；终验 diff 对账无 CLAUDE.md 差异行 |  | 待终验 | CLAUDE.md:1 | 待终验 |
