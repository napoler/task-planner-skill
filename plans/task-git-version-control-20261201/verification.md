<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-git-version-control-20261201

- task_id: `task-git-version-control-20261201`
- 时间: created_at=2026-11-30T21:15:01Z / updated_at=2026-12-01T01:33:01Z

## Goal (1 sentence)
- 每次任务/阶段收尾都产生 git log 可见的真实提交并打 tag
- 任意任务/阶段可一条命令回滚到指定提交
- 遗留脏改动自动补提交，不阻塞用户
- 存量积压清零并保留安全备份

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pending | 工作树无未提交改动：git status --porcelain 输出 0 行 | git status --porcelain ｜ wc -l |  |  |
| VC2 | pending | 阶段收尾产生真实提交与 tag：selftest-git-commit.sh 全 PASS | bash skills/task-planner/scripts/selftest-git-commit.sh |  |  |
| VC3 | pending | recover --list 列出真实提交/快照且 --restore 能还原被改坏文件 | bash skills/task-planner/scripts/selftest-git-commit.sh --only recover |  |  |
| VC4 | pending | scope 内存在未提交改动时 planctl phase-done 拒绝翻转（rc!=0） | bash skills/task-planner/scripts/selftest-git-commit.sh --only gate |  |  |
| VC5 | pending | SessionStart 对无活会话所有者的遗留脏改动自动 carryover 提交并打 tag | bash skills/task-planner/scripts/selftest-git-commit.sh --only carryover |  |  |
| VC6 | pending | 全量 selftest 无新增 FAIL 且 verify.sh 退出码 0 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |  |
| VC7 | pending | 部署位与源码逐文件一致（diff=0） | diff -r skills/task-planner/scripts ~/.zcode/skills/task-planner/scripts |  |  |
| VC8 | pending | README_zh.md 含面向用户的版本控制与恢复章节（可自助 git log/tag/recover） | grep -q 版本控制与恢复 README_zh.md |  |  |
| VC9 | pass | branch-snapshot 生成的 wip 分支包含当前全部脏改动，且 HEAD/index/工作树 sha 前后不变 | bash skills/task-planner/scripts/selftest-git-commit.sh --only snapshot | T10：branch-snapshot 后 index/HEAD/status 三 sha 不变；wip/carryover/20261201-all @1593d1a2 含 18 文件 |  |
| VC10 | pass | 活会话持有计划时 SessionStart 仍生成 wip 分支记录（不再跳过） | bash skills/task-planner/scripts/selftest-git-commit.sh --only live | T12 活 owner 仍落 wip 分支且主分支 HEAD 不变；T13 每轮输入前 600s 节流快照 |  |
| VC11 | pass | recover --list 输出 WIP 行并给出取回命令 | bash skills/task-planner/scripts/selftest-git-commit.sh --only recover | recover --list 输出 WIP wip/carryover/20261201-all 344c28df + diff/checkout 提示（T11） |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（阶段收尾真实提交（plan-commit.sh 输出） / stdout 两行 → VC2）, OE2（恢复清单（recover --list） / stdout 文本表 → VC3）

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
| SPEC-01 | scope 内未提交条目数=0 且 本任务 wip 提交数≥1；缺一即 FAIL | git log 含 wip(<task-id>) 提交且 scope 内 git status --porcelain 为空 | wip 提交 05f6923f/d3161de9/6654b832 可见并带 task tag；recover --list 有 REAL 行；scope 内未提交=0（仅他会话文件） | plans/task-git-version-control-20261201/user-session-log.md:42 | PASS |
