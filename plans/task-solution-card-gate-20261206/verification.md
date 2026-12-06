<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-solution-card-gate-20261206

- task_id: `task-solution-card-gate-20261206`
- 时间: created_at=2026-12-05T22:11:44Z / updated_at=2026-12-06T01:06:16Z

## Goal (1 sentence)
- 条款+门+selftest 就位且判例回放正负控制成立（无卡禁动手修复可机械判定）
- 索引/指针/registry/gate-schedule/示例/对齐注记同批落地，无孤锚
- master 合并+部署位同步+verify.sh 对账 rc=0

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | Rule 132 三锚在位：part05『#### Rule 132 最小改动面方案优选门』标题+critical-rules.md 索引行+reservation landed 行；SKILL.md 方法论引导与 methodology.md T2 含 Rule 132 指针；SPEC-1（AGENTS.md 对齐注记行 grep Rule 132 rc=0）与 SPEC-2（CLAUDE.md 对齐注记 grep Rule 132 rc=0）处置判据本 VC 点名兑现 | grep -nF '#### Rule 132' /mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules-part05.md && grep -nF 'Rule 132 最小改动面方案优选门' /mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md && grep -F '"rule":132' /mnt/data/dev/task-planner-skill/plans/.rule-reservations.jsonl ｜ grep -F landed && grep -nF 'Rule 132' /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md && grep -nF 'Rule 132' /mnt/data/dev/task-planner-skill/skills/task-planner/references/methodology.md |  |  |
| VC-2 | pass | 门判据正确：正例 rc=0/负例 rc=1/零纠正不误伤 rc=0/findings 缺失 exit 2；gate-schedule.tsv 含 SOLUTION-CARD 行；check-complete 接线段在位 | bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-solution-card.sh && grep -c solution-card /mnt/data/dev/task-planner-skill/skills/task-planner/config/gate-schedule.tsv |  |  |
| VC-3 | pass | selftest FAIL=0（含判例 sess_94d61a7d fixture 回放断言） | bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-solution-card.sh |  |  |
| VC-4 | pass | examples/solution-card/review.md 在位：实物引用+8 条审查命令表+PASS 标准（C2/C8 rc=0 且 C3-C7 rc=1） | grep -c '^｜ C' /mnt/data/dev/task-planner-skill/examples/solution-card/review.md |  |  |
| VC-5 | pass | master 合并+部署位同步后 verify.sh 对账：summary N pass / 0 fail | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/skills/task-planner bash /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（skills/task-planner/references/critical-rules-part05.md Rule 132 条款 / markdown 条款段（132.1-132.7 子条） → VC-1）, OE-2（findings.md 方案对比卡登记形态（判例回放） / findings 条目文本（[correct:]/[solution-card:] 配对块） → VC-2, VC-3）, OE-3（check-solution-card.sh 输出 / 标准输出（PASS/FAIL 行+exit 码） → VC-2）, OE-4（selftest-solution-card.sh 输出 / SC-xx PASS/FAIL 逐条+Total 行 → VC-3）, OE-5（examples/solution-card/review.md 审查命令表 / markdown 表（# | 命令 | 预期 | 实测输出） → VC-4）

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
| SPEC-1 | 已兑现：grep -nF 'Rule 132' skills/task-planner/references/critical-rules-part05.md rc=0 且 AGENTS.md 对齐注记已更新（grep -nF 'task-solution-card-gate-20261206 对齐实态' AGENTS.md rc=0） | grep -nF 'task-solution-card-gate-20261206 对齐实态' AGENTS.md → AGENTS.md:75 命中（对齐注记在位） | AGENTS.md:75 命中 task-solution-card-gate-20261206 对齐实态注记（grep 实测） | AGENTS.md:1 | PASS |
| SPEC-2 | 已兑现：grep -nF 'Rule 132' CLAUDE.md rc=0（对齐注记）；bash -n 门脚本 rc=0 | grep -nF 'Rule 132' CLAUDE.md → CLAUDE.md:36 命中（对齐注记在位） | CLAUDE.md:36 命中 Rule 132 对齐注记（grep 实测） | CLAUDE.md:1 | PASS |
