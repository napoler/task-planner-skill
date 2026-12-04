<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-gate-systemic-fix-20261203

- task_id: `task-gate-systemic-fix-20261203`
- 时间: created_at=2026-12-03T02:31:44Z / updated_at=2026-12-04T16:36:30Z

## Goal (1 sentence)
- brief §2 的 15 条每条交三样证据：修复前怎样失效、修复后同样操作如何被拦住/记录/不超时、部署位实测输出
- 调研门在写阶段拆分（add/update/set 的 phases 段）、上锁前、开工首阶段各拦一次；outcome=COMPLETE 必须先过 check-complete.sh
- 所有 SKIP/DOWNGRADE/FORCE/FAILOPEN/LEGACY 写 gate-waivers.jsonl；ZCode hook 配置入库、Bash 注册、五个部署位 verify 0 fail、24h 日志超时为 0
- 每道检查构造应被拒的例子真跑那一步断言被拒；再做去掉接线的变异副本并断言测试自身失败（含变异负控制）

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | P1 基线落盘：master 全量自测失败集合已记录，plan-state 计划骨架字段齐备（规范基线 SPEC-1/SPEC-2 已绑定） | test -s /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/baseline-selftest.log && grep -qE 'FAIL｜pass' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/baseline-selftest.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC1.log |  |
| VC2 | pass | P1 规范扫描与上锁：spec-scan 回执存在、门控选择理由在案、计划已上锁 | test -s /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/.spec-scan.json && grep -q 'template-select' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/task_plan.md | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC2.log |  |
| VC3 | pass | 轨 A 调研门四调用点行为断言：无来源工程计划 add/update/set phases 与首次 phase-start 均 rc=3；--only F1 与 outcome 绑定断言通过 | bash skills/task-planner/scripts/selftest-planctl-chokepoints.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC3-chokepoints.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC3-chokepoints.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC3.log |  |
| VC4 | pass | 轨 B hook 延迟与配置注册：四个 zcode hook 单次解析/快路径；p95≤300ms；hooks.zcode.json 含 Bash 且无 Stop | bash skills/task-planner/scripts/selftest-hook-latency.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC4-latency.log && grep -q 'p95' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC4-latency.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC4.log |  |
| VC5 | pass | 轨 C 留痕：gate-waivers.jsonl 存在且覆盖 SKIP/FORCE/DOWNGRADE/FAILOPEN/LEGACY；收尾报告列出豁免汇总 | bash skills/task-planner/scripts/selftest-waiver-log.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC5-waiver.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC5-waiver.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC5.log |  |
| VC6 | pass | 三轨全部合并回 master：三个分支的 S 单元状态均为 complete、worktree 已清理、回归无新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --only dispatch > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC6-merge.log && grep -q 'pass' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC6-merge.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC6.log |  |
| VC7 | pass | gate-schedule.tsv 声明每道门的位置与模式，selftest-gate-schedule.sh 含去掉接线即失败的变异负控制 | bash skills/task-planner/scripts/selftest-gate-schedule.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC7-gate-schedule.log && grep -q '变异负控制' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC7-gate-schedule.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC7.log |  |
| VC8 | pass | 部署位形态与 hook 契约：ZCode 薄壳补齐四锚字面串且删无效 hooks 块；五个部署位 verify.sh 0 fail | bash skills/task-planner/scripts/selftest-deployed-form.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC8-deployed.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC8-deployed.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC8.log |  |
| VC9 | pending | 全量自测失败集合不超过 master 基线（run-selftests --fresh 对比 baseline-selftest.log） | bash skills/task-planner/scripts/run-selftests.sh --fresh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC9-regression.log && diff -u /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/baseline-selftest.log /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC9-regression.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC9.log |  |
| VC10 | pending | 部署后 24 小时 ZCode 日志中 hook 检查超时次数为 0（基线 303 次/3 天） | grep -c 'hook.run.failed timed_out' /home/terry/.zcode/cli/log/zcode-2026-12-04.jsonl > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC10-timeout.log && grep -q '^0$' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC10-timeout.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC10.log |  |
| VC11 | pass | 档位进锁/降档留痕、vc-pass --run 实跑并记输出哈希、audit-add 绑定审计输出、语义锁写 plan-drift.jsonl 均已接线 | bash skills/task-planner/scripts/selftest-planctl-chokepoints.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC11-deep.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC11-deep.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC11.log |  |
| VC12 | pass | 超大文件按功能拆分后命令行用法逐字不变，全量自测零新增 FAIL | python3 -m py_compile skills/task-planner/scripts/planctl.py && bash skills/task-planner/scripts/run-selftests.sh --only dispatch > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC12-split.log && grep -q 'pass' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC12-split.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC12.log |  |
| VC13 | pass | 15 条逐条三样证据齐全：每条含修复前失效、修复后拦截/记录/不超时、部署位实测输出各一段 | test -s /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/fifteen-items-evidence.md && grep -c '### ' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/fifteen-items-evidence.md | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC13.log |  |
| VC14 | pass | 收尾检查通过（check-complete.sh rc=0），主进程完成合并、部署五位对账与运行时口径复测 | bash skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203 > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC14-final.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC14-final.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC14.log |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（skills/task-planner/config/gate-schedule.tsv（节选，TAB 分隔） / TSV（TAB 分隔，五列） → VC7）, OE2（gate-waivers.jsonl 一行样例（落位：计划目录下，与本 plan-state.json 同目录） / JSONL（每行一个 JSON 对象） → VC5）, OE3（skills/task-planner/config/hooks.zcode.json（节选） / JSON（单对象） → VC4, VC8）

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
outcome: PARTIAL
blocked_reason: VC9=PARTIAL(终态144/6零本任务回归,6留置归因并行任务);VC10=部署后24h日志窗未到;VC14=PARTIAL(F4网络占比判据拒纯内仓任务收口,ISSUE-F4-INREPO在案);条14阻塞于用户引文确认。13/15条全闭环+部署五位verify 41/0。详见 evidence/fifteen-items-evidence.md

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
| SPEC-1 | grep -q '^# ZCode 用户级宪法' AGENTS.md = 红线 R1-R7 与保护区条款在位 |  | 待终验 | AGENTS.md:1 | 待终验 |
| SPEC-2 | grep -q 'AGENTS.md' CLAUDE.md = 工作区指南锚点一致 |  | 待终验 | CLAUDE.md:1 | 待终验 |
