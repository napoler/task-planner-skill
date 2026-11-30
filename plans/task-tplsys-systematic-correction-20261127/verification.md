<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-tplsys-systematic-correction-20261127

- task_id: `task-tplsys-systematic-correction-20261127`
- 时间: created_at=2026-11-26T16:13:24Z / updated_at=2026-11-26T19:29:02Z

## Goal (1 sentence)
- 等价移植 R3 用户级模板发现与 R5 ZCode 目录优先：init-session.sh / check-template-type.sh / config.template_priority / 文档镜像
- 全面纠正 R2/R4：Rule 16/34.1/34.2/34.4/34.5/34.7/34.8/34.9（保留 Rule 16 的 35/39 验收句）+ kit/advisor SKILL + check-complete.sh + selftest-template-sense.sh 同步为研究前置/审后落盘/用户授权
- 修正 plans/INDEX.md 与计划正文状态漂移，保留 wt/tplsys-upgrade-20261117 @ 3b8a0219 分支指针
- 实施收口：worktree 隔离→语法检查→selftest 全量回归→verify→四位部署 diff=0→merge master→清理 worktree

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pending | [SPEC-1][SPEC-2] 用户级模板三层发现与 34.1 条款同源：--list 输出含 (project)/(user)/(built-in) 三类标签，Rule 34.1 行内含用户级三层白名单；用户 fixture 下三类均出现 | REPO="$(git rev-parse --show-toplevel)"; grep -nE -e USER_TEMPLATE_DIR -e find_user_templates -e resolve_template_path "$REPO/skills/task-planner/scripts/init-session.sh"; grep -n "^34\\.1 " "$REPO/skills/plan-template-kit/references/critical-rules-template.md" > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log; grep -q 用户级 /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log; TASK_PLANNER_USER_TEMPLATES_DIR=/tmp/tplsys-fixture/user-tpl TASK_PLAN_TIER=standard bash "$REPO/skills/task-planner/scripts/init-session.sh" --list exhibit-tplsys-20261127 >> /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log; grep -q "(project)" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log && grep -q "(user)" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log && grep -q "(built-in)" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log | evidence-vc1.log |  |
| VC2 | pending | ZCode 目录优先具判别力：临时项目放不同名模板 .zcode/demo-zcode-type.md 与 .claude/demo-claude-type.md，--list 命中 demo-zcode 且不出现 demo-claude | REPO="$(git rev-parse --show-toplevel)"; cd /tmp/tplsys-fixture/proj && TASK_PLAN_TIER=standard bash "$REPO/skills/task-planner/scripts/init-session.sh" --list exhibit-tplsys-20261127 > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc2.log; grep -q demo-zcode /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc2.log && ! grep -q demo-claude /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc2.log | evidence-vc2.log |  |
| VC3 | pending | Rule 34.7 新语义在位且门链/自测同步：无「全自动不 AskUserQuestion，silent 合法」残留；selftest-template-sense.sh PASS；mutation 恢复旧语义 FAIL | set -e; ! grep -RFn "全自动不 AskUserQuestion，silent 合法" skills/plan-template-kit/references/critical-rules-template.md skills/plan-template-kit/SKILL.md skills/task-planner/scripts/check-complete.sh skills/task-planner/scripts/selftest-template-sense.sh && bash skills/task-planner/scripts/selftest-template-sense.sh && test -f /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc3-mutation.log && grep -q mutation-fail /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc3-mutation.log | evidence-vc3.log |  |
| VC4 | pending | [SPEC-2] 研究前置/审后落盘文本+SOP+selftest 断言在位，且保留 master Rule 16 的 35/39 机读验收句；本轮不新增机器门（文本优先铁律），无回执落盘按 SOP 违规处理 | grep -qF "白名单模板标配（38.3 豁免 4 类不计入）,验收" skills/plan-template-kit/references/critical-rules-template.md && grep -qF "35/39" skills/plan-template-kit/references/critical-rules-template.md && grep -q 研究前置 skills/plan-template-kit/references/critical-rules-template.md && grep -q 用户明确审核授权 skills/plan-template-kit/references/critical-rules-template.md && bash skills/task-planner/scripts/selftest-template-sense.sh | evidence-vc4.log |  |
| VC5 | pending | [SPEC-3] INDEX 不再标 complete：旧计划源行带 parked 注记并重跑 sync-todos --index 后 INDEX 同步；历史分支 3b8a0219 仍存在；禁直接 Edit 自动生成的 INDEX.md | grep -F "task-tplsys-upgrade-20261117" plans/INDEX.md > plans/task-tplsys-systematic-correction-20261127/evidence-vc5-row.log && grep -q "pending" plans/task-tplsys-systematic-correction-20261127/evidence-vc5-row.log && ! grep -q "complete" plans/task-tplsys-systematic-correction-20261127/evidence-vc5-row.log && grep -q "parked：未入 master" plans/task-tplsys-upgrade-20261117/task_plan.md && test "$(git rev-parse wt/tplsys-upgrade-20261117)" = "3b8a0219e4c2b62c3ad89c3f8cc18ec8f5b1d252" | evidence-vc5.log |  |
| VC6 | pending | 全链回归零新增 FAIL（按失败脚本名比对，非仅计数）：动工前 master 基线日志已存；verify 无新增 FAIL；installer 管理四位逐文件 diff=0；~/.agents 第五份 diff 为零或 findings.md 有逐文件 deploy-waiver 登记；merge 后 worktree/分支清理 | set -e; bash -n skills/task-planner/scripts/*.sh; python3 -m py_compile skills/task-planner/scripts/*.py; test -f /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-baseline.log; bash skills/task-planner/scripts/run-selftests.sh --fresh > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-after.log; grep -oE "^\[FAIL\] +[^ ]+" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-baseline.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.log ｜｜ :; grep -oE "^\[FAIL\] +[^ ]+" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-after.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.log ｜｜ :; sort /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.sorted; sort /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.sorted; diff /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.sorted /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.sorted; TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh; diff -rq skills/task-planner ~/.agents/skills/task-planner > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-agents.diff ｜｜ test $? -eq 1; if [ -s /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-agents.diff ]; then test "$(grep -c 'deploy-waiver' /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/findings.md ｜｜ :)" -ge "$(grep -c . /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-agents.diff ｜｜ :)"; fi; git worktree list > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-worktrees.log; ! grep -q 'wt/task-tplsys-systematic-correction-20261127' /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-worktrees.log; test ! -d /mnt/data/dev/task-planner-skill/tmp/worktrees/task-tplsys-systematic-correction-20261127 | evidence-vc6.log |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（tplsys 纠正对象规格与审查命令 / Markdown → VC1, VC2, VC3, VC4, VC5, VC6）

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
| SPEC-1 | grep -q 'skills/' AGENTS.md = canonical 源码面；grep -q 'worktree' AGENTS.md = 隔离强制 |  | 待终验 | AGENTS.md:1 | 待终验 |
| SPEC-2 | grep -q 'CLAUDE.md' AGENTS.md = 机制基线在位；git diff --stat = 改动面可核验 |  | 待终验 | CLAUDE.md:1 | 待终验 |
| SPEC-3 | grep -q 'Auto-generated' plans/INDEX.md = 禁手改；grep 'task-tplsys-upgrade-20261117' plans/INDEX.md != complete = 状态纠正成立 |  | 待终验 | plans/INDEX.md:2 | 待终验 |
