<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-alignment-task-20261209

- task_id: `task-alignment-task-20261209`
- 时间: created_at=2026-12-09T12:05:15Z / updated_at=2026-12-09T14:02:10Z

## Goal (1 sentence)
- 交付可独立调用的 alignment-task Skill：按变更集推导四族、产出逐文件对齐报告与缺项清单
- 真数据回放能抓到 writing-type.md 有 G1-G5 而 JSON 权威模板无的引用面缺项
- 入口接线到位：task-planner SKILL.md 调用句 + task_plan 模板两行，且不动门/config/锚点

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | 脚本可编译且 Skill 入口在位（SPEC-1/SPEC-2 口径对齐） | test -f skills/alignment-task/SKILL.md && test -f skills/alignment-task/scripts/alignment-task.py && python3 -m py_compile skills/alignment-task/scripts/alignment-task.py && grep -qF skills/ AGENTS.md && grep -qF skills/ CLAUDE.md | rc=0：SKILL.md/脚本在位，py_compile OK，AGENTS.md/CLAUDE.md 的 skills/ 口径命中（2026-12-09 复验） |  |
| VC2 | pass | 真数据回放抓到 writing.template.json 缺 G1-G5（显式 base，实跑报告为证） | python3 skills/alignment-task/scripts/alignment-task.py --plan-dir plans/task-content-quality-contract-20261209 --base 72b268e6^ --output plans/task-alignment-task-20261209/alignment-realcase.json && grep -qF writing.template.json plans/task-alignment-task-20261209/alignment-realcase.json | rc=0：真数据回放生成 alignment-realcase.json，命中 writing.template.json 缺 G1/G5；见 plans/task-alignment-task-20261209/alignment-realcase.json |  |
| VC3 | pass | 接线真生效：JSON 权威源与 MD 教学视图双写，四子句全源码面断言 | grep -qF alignment-task skills/task-planner/SKILL.md && grep -qF alignment-report skills/task-planner/templates/json/task_plan.template.json && grep -qF alignment-report skills/task-planner/templates/json/code-edit.template.json && grep -qF alignment-report skills/task-planner/templates/task_plan.md | rc=0：四源码面断言全命中（task-planner/SKILL.md、task_plan.template.json、code-edit.template.json、templates/task_plan.md） |  |
| VC4 | pass | 五部署位三态对账 + 全量 selftest 零新增 FAIL + verify.sh 0 fail（部署后收尾阶段） | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case deployed-form && bash skills/task-planner/scripts/run-selftests.sh --fresh && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh | deployed-form 5/5 PASS；verify.sh 41 pass / 0 fail；C9 全量回归 master 93/26 vs 任务 92/27，唯一差异 selftest-hook-latency 经两端单独复跑裁定为环境波动（基线 2/2 rc=1，任务 1/3 rc=0），零新增真实回归，见 c9-baseline-fail-compare.md |  |
| VC5 | pass | 零 open 断言：实跑报告结构化 open_count==0 才放行；有缺项时报告必须列出（判别性对照） | bash skills/alignment-task/scripts/selftest-alignment-task.sh --case zero-open-assert | rc=0：selftest zero-open-assert PASS，判别性 fixture open_count 2→0 |  |
| VC6 | pass | 通用性零写死：脚本不含 writing/小说/文章/novel/article 等内容类型字面 | ! grep -cF -e writing -e 小说 -e 文章 -e novel -e article skills/alignment-task/scripts/alignment-task.py | rc=0：grep -cF writing/小说/文章/novel/article = 0，机制零内容类型写死 |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（alignment-report.md / markdown → VC2）, OE2（skills/alignment-task/SKILL.md / markdown → VC1, VC3）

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
| SPEC-1 | grep -Fq skills/ AGENTS.md = must：改动 skills/** 时若 AGENTS.md 声明对应口径则须同步；grep 无命中则 N/A 留证 | grep -Fq skills/ AGENTS.md → rc=0（2026-12-09 VC1 实跑复验；四文件罗盘权威源口径在位） | grep -Fq skills/ AGENTS.md → rc=0（2026-12-09 VC1 实跑复验，四文件罗盘口径在位） | AGENTS.md:1 | PASS |
| SPEC-2 | grep -Fq skills/ CLAUDE.md = must：改动 skills/** 时若 CLAUDE.md 声明对应口径则须同步；grep 无命中则 N/A 留证 | grep -Fq skills/ CLAUDE.md → rc=0（2026-12-09 VC1 实跑复验；四文件罗盘权威源口径在位） | grep -Fq skills/ CLAUDE.md → rc=0（2026-12-09 VC1 实跑复验，四文件罗盘口径在位） | CLAUDE.md:1 | PASS |
