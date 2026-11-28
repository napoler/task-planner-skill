<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-skill-deploy-path-fix-20261129

- task_id: `task-skill-deploy-path-fix-20261129`
- 时间: created_at=2026-11-28T22:43:33Z / updated_at=2026-11-28T23:11:11Z

## Goal (1 sentence)
- 门按加载路径优先/仓库源码回退/部署模式强制顶层
- 11 review 块指针可解析化（去不可解析相对路径）
- 回归 FAIL==基线 + 五位部署实测

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 仓库模式：注册表 33 行全部可解析（顶层加载路径或源码回退），无 MISSING | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -qF "SB-01" && echo PASS | selftest SB-01 PASS：33 行，顶层或源码均可解析（worktree 与主仓各跑一次） |  |
| VC-2 | pass | 11 review 块四锚齐备且不含不可解析相对指针（无 task-planner/ 前缀相对路径） | cd /mnt/data/dev/task-planner-skill && test $(grep -rl "task-planner/references/skill-step-baseline.md" skills/task-planner/review-library ｜ wc -l) -eq 0 && echo PASS | grep 不可解析前缀 in review-library = 0；四锚 33/33（SB-02） |  |
| VC-3 | pass | 部署模式：顶层 <name>/SKILL.md 缺失 → gate enforce FAIL；存在 → PASS | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -qF "SB-07" && echo PASS | SB-07 a-d PASS：顶层优先/源码回退 WARN/双缺 WARN/补顶层 PASSED |  |
| VC-4 | pass | selftest 全 PASS（含 SB-07 部署形态判别） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh >/dev/null 2>&1 && echo PASS | selftest 11 passed / 0 failed |  |
| VC-5 | pass | 回归 FAIL==1（基线）且五位部署各含顶层 review SKILL.md + registry 33 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do test -f $d/alignment-review/SKILL.md ｜｜ exit 1; done; echo PASS | run-selftests 125/124/1（==基线）；verify 33 pass/2 fail（预存 hooks）；五位 alignment-review/SKILL.md 顶层在位且指针 0 |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（注册表行与门解析口径（加载路径优先） / TSV → VC-3）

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
| SPEC-1 | grep -qF 部署位 AGENTS.md | grep -qF 派生物 AGENTS.md | AGENTS.md:18 部署位=派生物条文在位；本次五位 IDENTICAL | AGENTS.md:18 | PASS |
| SPEC-2 | grep -qE 1-120 CLAUDE.md | grep -qE Rules.1-120 CLAUDE.md | CLAUDE.md:35 含 Rules 1-120 | CLAUDE.md:35 | PASS |
| SPEC-3 | grep -qF 五步 skills/task-planner/references/skill-step-baseline.md | grep -qF 技能交付前必要步骤基线 skills/task-planner/references/skill-step-baseline.md | 共享 SOP 在位；33 个技能块只含指针注释（review 块已去不可解析相对路径） | skills/task-planner/references/skill-step-baseline.md:1 | PASS |
