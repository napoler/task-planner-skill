<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-stop-causes-20261203

- task_id: `task-stop-causes-20261203`
- 时间: created_at=2026-12-02T18:43:26Z / updated_at=2026-12-02T22:02:12Z

## Goal (1 sentence)
- 回合最后一条消息只能是工具调用、终态（COMPLETE/PARTIAL/BLOCKED）或真正的 G1-G4 提问；不再出现'接下来/下一步'文字收尾
- 任何门/报错后输出 [next] 可执行命令，代理同回合执行后继续；只有无命令的真门才输出 [ask-user]
- next_step 由 plan-state 自动派生为可执行命令，render 置顶、recover 带出，不再依赖手工填写
- 存量计划缺 builtin_steps、tier 反向错配、缺侧车证据均有幂等自愈命令，执行后可通过对应门

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | 行为审计：多阶段任务中 finishReason=stop 的每条都有终态或 [ask-user]；不得出现最后一条为'接下来/下一步'文字且无工具调用的 stop | bash skills/task-planner/scripts/selftest-stop-behavior.sh |  |  |
| VC2 | pass | 门失败输出含 [next] 且命令可执行；执行后对应门可通过（幂等） | bash skills/task-planner/scripts/selftest-selfheal.sh |  |  |
| VC3 | pass | 运行时加载面（薄壳 SKILL.md）含禁止"接下来/下一步"收尾的规则与"▶ 现在做"指令；allowed-tools 含 AskUserQuestion；Rule 125/SPEC-125 锚点在部署位可 grep 到 | bash skills/task-planner/scripts/selftest-next-step.sh |  |  |
| VC4 | pass | next_step 在终态/等用户/Phase 中/无计划四态派生正确；变更命令后自动刷新；render 置顶；recover 带出 | bash skills/task-planner/scripts/selftest-next-step.sh |  |  |
| VC5 | pass | migrate-builtin / repair-tier / phase-done --auto-sidecar 均幂等且修复后过门 | bash skills/task-planner/scripts/selftest-selfheal.sh |  |  |
| VC6 | pass | 全量 selftest 回归 FAIL 集与改动前基线一致（零新增） | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |  |
| VC7 | pending | 五个部署位 verify 对账 0 fail；部署位 Stop/规则形态与源码一致 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（task_plan.md 顶部下一步 / Markdown 引用块 → VC3, VC4）, OE2（门失败输出 / 纯文本 → VC2）, OE3（真门输出 / 纯文本 → VC2）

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
| SPEC-125 | 回合最后一条消息 ∈ {工具调用, 终态, [ask-user]}；否则 FAIL | bash skills/task-planner/scripts/selftest-next-step.sh | selftest-next-step.sh 主进程实跑 Total: 22 PASS=22 FAIL=0 rc=0（本会话两轮实弹+最终全量回归同批 PASS=137 集合）；Rule 125 三载体锚在位（part05:187+索引:57+薄壳DELIVERY_BLOCK第5条） | skills/task-planner/references/critical-rules-part05.md:187 | PASS |
