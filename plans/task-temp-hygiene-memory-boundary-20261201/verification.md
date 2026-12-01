<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-temp-hygiene-memory-boundary-20261201

- task_id: `task-temp-hygiene-memory-boundary-20261201`
- 时间: created_at=2026-12-01T01:49:04Z / updated_at=2026-12-01T02:52:51Z

## Goal (1 sentence)
- 临时产物只落 tmp/ 或 $TMPDIR，永不进入提交
- 固化/交付要求只落持久受管载体，禁止 tmp/trash
- 长期规则写入规则载体而非 Memory

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pending | 临时后缀文件（*.tmp*/*~/*.swp）与 tmp/ 下文件永不进入提交 | bash skills/task-planner/scripts/selftest-temp-hygiene.sh |  |  |
| VC2 | pending | 固化/交付路径指向 tmp//tmp/trash 时检查失败 | bash skills/task-planner/scripts/selftest-temp-hygiene.sh |  |  |
| VC3 | pending | 规则载体落盘：AGENTS.md + Rule 100.7-100.9 可检索 | grep -q 100.7 skills/task-discipline/references/critical-rules-discipline-part10.md |  |  |
| VC4 | pending | Memory 中不再承载规则性约束（仅项目事实+指针） | grep -c 禁止 /home/terry/.zcode/cli/memories/projects/task-planner-skill-fba311568bf6d7b3/memory/git-real-commit-mechanism-20261201.md |  |  |
| VC5 | pending | 全量 selftest 0 FAIL + verify 40/0 + 部署位 diff=0 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（临时产物检查输出 / stdout 两行 → VC1, VC2）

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
| SPEC-01 | 提交中临时后缀路径数=0 且 固化行 tmp 路径数=0 且 规则条款存在；缺一 FAIL | check-temp-hygiene 两项检查 PASS 且 Rule 100.7-100.9 可检索 | check-temp-hygiene PASS；tracked .tmp=0；Rule 100.7-100.9 在位；memory 规则文本 0 | plans/task-temp-hygiene-memory-boundary-20261201/user-session-log.md:42 | PASS |
