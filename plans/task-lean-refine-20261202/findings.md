<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-lean-refine-20261202

- task_id: `task-lean-refine-20261202`
- 时间: created_at=2026-12-01T16:41:00Z / updated_at=2026-12-01T18:59:24Z

## Requirements
- 新建一个专门 skill：在「不降低任何已有实现」前提下精简结果、消除多余冗余，降低屎山代码产出风险
- 把该步骤接入 task-planner 执行流程：任务大体完成/创作完成后、提交前做质量审查，清理垃圾代码与低质产出
- 精细实现：分类学完整、功能等价证据链、产出可审查报告实物

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 仓库无精简/降复杂度专用技能；code-quality-review 只审查不改码；code-simplifier/refactor-cleaner 是部署位 agent，无基线/等价证据契约 — skills/*/SKILL.md 盘点 + ~/.zcode/agents/*.md
- 接线点：SKILL.md 交付前必要步骤(75-81)；Rule 最大 123；planctl 收尾清理表硬编码于 planctl.py:3087-3092；模板同表在 templates/task_plan.md:477；纪元字面 1-123 分布于 SKILL.md/索引/plan-constants/2 个 selftest — grep/Read 实测
- step-baseline-registry 固定 33 行且有精确计数断言，新技能不登记以免改断言；技能总数计数在 AGENTS.md §1 — selftest-skill-step-baseline.sh:44-45
- Agent Skills 结构：SKILL.md 概览导航 + reference/examples/scripts 按需加载；SKILL.md 建议 <500 行、按需加载的参考材料成本低 — https://code.claude.com/docs/en/skills
- 小型自包含变更更易审、回归概率更低；纯重构应有测试覆盖且与功能变更分离 — https://google.github.io/eng-practices/review/developer/small-cls.html
- 重构定义=保持可观察行为不变的结构调整，验证依赖行为不变不变量 — https://martinfowler.com/bliki/DefinitionOfRefactoring.html

## Technical Decisions
| Decision | Rationale |
|---|---|
| 技能定位=执行型收尾精简，功能等价三证据（E1 行为输出/E2 接口面/E3 引用完整性）；分类学 D1-D8 | 与 code-quality-review（只审查）差异化；用证据防止借精简删功能（skills/lean-refine/references/candidate-taxonomy.md:16） |
| 接线三处：Rule 124 + SKILL.md 交付前步骤 + planctl/模板收尾清理表「精简」行；并新增静态 selftest 守护 | 散文条款需消费点与静态守护，否则执行时被跳过；采用文本+静态守护实现，对存量计划影响最小（skills/task-planner/SKILL.md:82） |
| 纪元 123→124，同步 SKILL.md 三处、索引、plan-constants 与两处 selftest 字面 | Rule 124 连续编号；R121-12 负断言要求 part05 最大编号=PLAN_EPOCH_MAX（skills/task-planner/scripts/plan-constants.sh:17） |
| 本仓库 verify.sh 的 6 项 FAIL 归因：5 项为源码领先部署位的预期 drift + 1 项为 worktree 内陈旧计划 mtime；非本次改动缺陷 | 基线工作树 verify 40/0；部署后应恢复 40/0，部署需用户授权（plans/task-lean-refine-20261202/lean-refine-report.md:1） |
| 归档暂缓：archive-plan.sh 以 live-owner 守卫拒绝（本会话仍在途），按 Rule 81 不强移，会话结束后重跑归档 | 守卫在途保护；计划已完成且 check-complete rc=0（plans/task-lean-refine-20261202/verification.md） |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- https://code.claude.com/docs/en/skills
- https://google.github.io/eng-practices/review/developer/small-cls.html
- https://martinfowler.com/bliki/DefinitionOfRefactoring.html
- skills/lean-refine/SKILL.md:1

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
