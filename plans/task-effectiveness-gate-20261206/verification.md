<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-effectiveness-gate-20261206

- task_id: `task-effectiveness-gate-20261206`
- 时间: created_at=2026-12-05T23:17:01Z / updated_at=2026-12-06T01:05:34Z

## Goal (1 sentence)
- 纠正「文档堆冒充实现、声明生效但运行时零消费却声称完成」的虚假实现：凡交付物声明生效，完成前必须提供三要件证明；机制零内容域写死，判例 sess_3f28ea3b 只作判别载体

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | Rule 133 条款在 critical-rules-part05.md 且分条 133.1-133.6 齐（合并前以 worktree 文件为验证对象，合并后随 master 生效）：开放词表/三要件/六类不充分证据/机器门判据/判例锚与通用面三问/增补记录；SPEC-1 通用性锚与 SPEC-3 分条锚同时满足 | test "$(grep -cE '^#### Rule 133' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/references/critical-rules-part05.md)" -eq 1 && test "$(grep -c 'sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/references/critical-rules-part05.md)" -ge 1 && test "$(grep -c '通用面' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/references/critical-rules-part05.md)" -ge 1 |  |  |
| VC-2 | pass | 机器门 rc 行为四向：判例形态夹具（指针计数判据+纸面回放）rc=1 且输出点名不充分证据类；合规形态夹具 rc=0；豁免双锚齐 rc=0 缺一 rc=1；warn/off 档位 rc=0；SPEC-2 独立门不挂 F 通道 | ! bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-effectiveness.sh /mnt/data/dev/task-planner-skill/tmp/effectiveness-gate-fixtures/paper-gate >/dev/null 2>&1 && bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-effectiveness.sh /mnt/data/dev/task-planner-skill/tmp/effectiveness-gate-fixtures/wired-gate >/dev/null 2>&1 |  |  |
| VC-3 | pass | selftest-effectiveness.sh 全绿（正例/负例判例形态/豁免双锚/档位/mini 含声明不 SKIP 断言组）且 SPEC-4/SPEC-5 注册锚满足 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/run-selftests.sh --only effectiveness 2>&1 ｜ grep -qE 'FAIL=0' |  |  |
| VC-4 | pass | 判例回放双向记录落 findings（[effectiveness:replay] 锚含消费面 path:line+双向结果）且 check-complete.sh 含 EFFECTIVENESS GATE 接线段 | grep -qF '[effectiveness:replay]' /mnt/data/dev/task-planner-skill/plans/task-effectiveness-gate-20261206/findings.md && grep -q 'EFFECTIVENESS GATE' /mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-complete.sh |  |  |
| VC-5 | pass | 部署位形态实测（薄壳位抽跑 rc 判定正确）+verify.sh 对账 0 fail+spec 契约面不变 | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh 2>&1 ｜ grep -qE '0 fail' |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（Rule 133 条款（critical-rules-part05.md 增补） / markdown 条款（体例照 Rule 128-131） → VC-1）, OE-2（机器门输出（check-effectiveness.sh stdout） / 行式门输出+退出码 → VC-2）, OE-3（判例回放夹具（tmp/effectiveness-gate-fixtures/） / 最小 plan-state.json 夹具目录 → VC-4）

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
outcome: COMPLETE
verified: check-complete rc=0 @2026-12-06T01:04:14Z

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
| SPEC-1 | 通用性铁律：机制零内容域写死+通用面三问自检，判定式 grep -c 通用面 skills/task-planner/references/critical-rules-part05.md 输出大于等于 1 且门词表零内容域词 | grep -c 通用面 critical-rules-part05.md 输出 11 大于等于 1；grep -c 判例全称 sess_3f28ea3b-b4f2-44d9-89b8-013a942c6c04 输出 2 大于等于 1（合并后主仓实跑） | 实测：grep -c 通用面=11 大于等于 1；判例全称=2 大于等于 1（合并后主仓 grep 实跑输出） | AGENTS.md:1 | PASS |
| SPEC-2 | 机制细节权威：门为独立 rc 判定不挂调研门 F 通道，判定式 bash skills/task-planner/scripts/check-effectiveness.sh 判例夹具 rc=1 且合规夹具 rc=0 | 门独立成脚本不挂 F 通道；判例夹具 rc=1 且合规夹具 rc=0（VC-2 --run 实跑；部署位薄壳抽跑同 rc 形态） | 实测：paper-gate rc=1 且 wired-gate rc=0（VC-2 --run 管道退出码 0）；部署位抽跑同 rc 形态 | CLAUDE.md:1 | PASS |
| SPEC-3 | Rule 133 分条齐备：判定式 grep -cE 133.1 至 133.6 锚命中大于等于 6 且 grep -cE "^#### Rule 133" 输出 1 | grep -cE 133.1 至 133.6 锚=6 且 grep -cE 标题 Rule 133=1（合并后主仓实跑） | 实测：Rule 133 标题=1、133.1-133.6 锚=6（合并后主仓 grep 实跑输出） | skills/task-planner/references/critical-rules-part05.md:217 | PASS |
| SPEC-4 | selftest 注册机制在位：判定式 grep -c effectiveness skills/task-planner/scripts/selftest-registry.tsv 输出大于等于 1 且 run-selftests --only effectiveness 可发现 | selftest-registry.tsv effectiveness 行在位（grep -c effectiveness=1 大于等于 1） | 实测：selftest-registry.tsv effectiveness 行 grep=1 大于等于 1 | skills/task-planner/scripts/selftest-registry.sh:1 | PASS |
| SPEC-5 | selftest 全绿可判定：判定式 bash skills/task-planner/scripts/run-selftests.sh --only effectiveness 输出含 0 fail 且 rc=0 | run-selftests --only effectiveness 输出 FAIL=0（17/17 实跑） | 实测：run-selftests --only effectiveness FAIL=0（17/17） | skills/task-planner/scripts/selftest-registry.tsv:1 | PASS |
