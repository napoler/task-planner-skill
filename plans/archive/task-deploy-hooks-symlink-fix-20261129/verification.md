<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-deploy-hooks-symlink-fix-20261129

- task_id: `task-deploy-hooks-symlink-fix-20261129`
- 时间: created_at=2026-11-28T23:23:31Z / updated_at=2026-11-29T00:08:49Z

## Goal (1 sentence)
- deploy 后 frontmatter-hook 平台自动生成含 hooks 的 SKILL.md
- 五位 review 顶层统一软链
- 回归==基线且五位一致

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | verify.sh 0 fail（hooks 两项转 pass） | cd /mnt/data/dev/task-planner-skill && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh 2>&1 ｜ tail -1 | verify.sh 40 pass / 0 fail（含 opencode/cursor hooks 与 step-baseline 顶层检查） |  |
| VC-2 | pass | 五位 review 顶层为软链且 SKILL.md 可读 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do test -L $d/alignment-review ｜｜ exit 1; test -f $d/alignment-review/SKILL.md ｜｜ exit 1; done; echo PASS | 五位 alignment-review 均 test -L 且 SKILL.md 可读（.zcode/.claude 原软链；opencode/cursor/agents 已由实拷贝转软链，备份 review-copies-20261129T072959） |  |
| VC-3 | pass | 本分支相对 master 基线零新增失败（master HEAD 既有 8 项红为并发 B1-B3 引入，其中 batch-pilot 已由本任务修复）；本任务相关测试全绿 | cd /mnt/data/dev/task-planner-skill && for s in selftest-batch-pilot selftest-skill-step-baseline selftest-smart-merge; do bash skills/task-planner/scripts/$s.sh >/dev/null 2>&1 ｜｜ exit 1; done; echo PASS | batch-pilot 11/11、skill-step-baseline 11/11、smart-merge 25/25；master 既有红项未由本分支新增 |  |
| VC-4 | pass | 部署链生效：smart-merge-back --deploy 后 opencode/cursor 部署位 SKILL.md 含 ^hooks: | cd /mnt/data/dev/task-planner-skill && grep -q "^hooks:" /home/terry/.config/opencode/skills/task-planner/SKILL.md && grep -q "^hooks:" /home/terry/.cursor/skills/task-planner/SKILL.md && echo PASS | grep ^hooks: opencode=1 cursor=1（install.sh 与 deploy hook 同一生成器）；部署链代码已并入 smart-merge-back |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（review 顶层软链形态（ls -l + 可读性） / Text → VC-2）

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
| SPEC-1 | grep -qF 部署位 AGENTS.md | grep -qF 派生物 AGENTS.md | AGENTS.md:18 条文在位；五位 IDENTICAL + verify 40/0 | AGENTS.md:18 | PASS |
| SPEC-2 | grep -qF 五步 skills/task-planner/references/skill-step-baseline.md | test -s skills/task-planner/references/skill-step-baseline.md | 共享 SOP 在位；技能侧仅指针；review 块已去不可解析路径 | skills/task-planner/references/skill-step-baseline.md:1 | PASS |
| SPEC-3 | grep -qE 1-120 CLAUDE.md | grep -qE Rules.1-120 CLAUDE.md | CLAUDE.md:35 含 Rules 1-120 | CLAUDE.md:35 | PASS |
