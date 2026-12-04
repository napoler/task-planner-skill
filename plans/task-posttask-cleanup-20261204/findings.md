<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-posttask-cleanup-20261204

- task_id: `task-posttask-cleanup-20261204`
- 时间: created_at=2026-12-04T02:50:40Z / updated_at=2026-12-04T05:49:02Z

## Requirements
- 用户原话①：「我希望可以创建一个就是用于清理这些垃圾的流程。也就是说，每次执行完任务之后，对所产生的非可用内容，也就是垃圾内容进行清理。确保产出内容的纯粹性，或者说是干净……将那些乱七八糟的无用的东西清理掉」（任务收尾垃圾清理流程）
- 用户原话②（核心）：「问题不出在只出在工作处新产生的内容上，而出在就是说修改后，其他相关的内容可能没有同步对齐，这个问题才是最大的问题。就比如上面这个问题，现在已经全部转向了Python加JSON的方案执行，但是还遗留大量的Markdown的方案。那么这就是遗留的垃圾，导致执行过程中会去选用Markdown执行，这就是最大的问题。这些需要在执行任务的时候一起同步清理掉，这才是解快解决问题最大的」（方案切换后旧内容未同步对齐清理=最大痛点）
- 用户原话③：「之前我记得做要求做过对齐之类的文档，对齐同步之类的好像没有起效，那也就是出现问题的地地方之一」（既有对齐机制未起效，需查明失效原因并修复）

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=28 must=2 ref=26 at=2026-12-04T04:48:00Z | spec-scan |  |
| F-RECEIPT | [sp-os-receipt] brainstorming -> plans/task-posttask-cleanup-20261204/design-brief.md（设计承接物，2026-12-04 用户批准） | Rule 102 B12 收据 |  |
| F-ROOTCAUSE | [rootcause-followup:PASS] 对齐机制失效根因=收尾清理表无「同步」行+无机器门（登记行不强制）；修复=Rule 127 双门（check-sync-cleanup+sweep-garbage）+收尾清理表同步行+SYNC-CLEANUP GATE 接线；证据=selftest 7/0+6/0、C1-C8 实跑、VC4 真数据回放 | R3 验证 |  |
| F-ALIGN | [align-final] 对齐核查：Rule 100.x/124/125 原文零改动（衔接不改动）；CLAUDE.md/AGENTS.md 锚注释已同步 1-127（fa7f6462）；收尾清理表「同步」行与 cc-main-gates SYNC-CLEANUP GATE 同源；部署位形态已实测 | Rule 42.6 收尾对齐 |  |
| F-CLEANUP | [cleanup-final] 本任务新增痕迹注为 0：新增文件无历史旁注/过期注；已知边界登记 KEEP=门脚本 6.1K/8.5K 字符超 5K 推荐线（实现报告+review.md 已记，不拆以免扩范围） | 收尾清理表 清理行 |  |
| F-SWEEPFIND | dogfooding 判例：门②主仓 dry-run items=8477（tmp 8440+会话残留 37），发现 tmp 扫描全递归未排除 tmp/worktrees/**——--execute 将违反 Rule 123/§十一（工作树不可 rm）。处置=prune 修复+selftest T7 断言（已派修复子代理，经 worktree 门路由）；dry-run 默认恰好挡住误删=DEC-3 安全设计生效 | sweep-report.json 首跑 2026-12-04 |  |
| F-LIVENESS | dogfooding 判例②：门②会话残留活跃判定存在缺陷——.active_plan_side 为目录被 [ -f ] 跳过、.plan_required 文件内容为空致 grep 恒假=并行活跃会话状态会被误判为死残留。正确判据=sid ∈ .plan_required_side/*.plan_required 与 .active_plan_side/*.active_plan 的 basename 并集（set-active-plan 写入语义）。处置=派修复（worktree+selftest T8）后以 SWEEP_MAX_AGE_DAYS=99999 跑 --execute（tmp 清单为空=零 rm，仅移真死残留入 trash） | sweep-garbage.sh:74-90 审读 2026-12-04 |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 收尾清理表已存在于 templates/task_plan.md:477-484「🧹 收尾对齐与清理（交付前必填）」三行：对齐[align-final]/清理[cleanup-final]/精简[lean-refine]；时机=outcome判定前+合并回前；mini/L0-lite 豁免；全部为登记行无机器门=失效根因之一 — skills/task-planner/templates/task_plan.md:477
- Rule 124.8 lean-refine 机制模式=卫星技能(skills/lean-refine/)+core消费点(SKILL.md交付前步骤+planctl收尾清理表精简行)+selftest+可审查实物 examples/lean-refine-demo/；新机制可复制此模式 — skills/task-planner/references/critical-rules-part05.md:182
- Rule 112 检索排除清单 RETRIEVAL_EXCLUDE.md=既有「噪声不入检索」机制；Rule 82 分层=非核心域归卫星；Rule 100.6 trash/=判废文件唯一去处(不物理删) — skills/task-planner/references/critical-rules.md:56
- plan-state changes 段字段{id,object,type,absorb,quote,basis,action}已存在——方案切换 from→to 声明可落 changes 段作为机器门检测源 — skills/task-planner/scripts/planctl.py schema
- §2.5 权威示例形态=examples/json-template-upgrade/review.md：实物清单+字段级对照+C1-C8实跑审查命令+已知边界+后期审查流程；PASS标准=全部实测 — examples/json-template-upgrade/review.md:48
- [spec-scan] n=28 must=2 ref=26 at=2026-12-04T04:48:00Z — spec-scan
- [sp-os-receipt] brainstorming -> plans/task-posttask-cleanup-20261204/design-brief.md（设计承接物，2026-12-04 用户批准） — Rule 102 B12 收据
- [rootcause-followup:PASS] 对齐机制失效根因=收尾清理表无「同步」行+无机器门（登记行不强制）；修复=Rule 127 双门（check-sync-cleanup+sweep-garbage）+收尾清理表同步行+SYNC-CLEANUP GATE 接线；证据=selftest 7/0+6/0、C1-C8 实跑、VC4 真数据回放 — R3 验证
- [align-final] 对齐核查：Rule 100.x/124/125 原文零改动（衔接不改动）；CLAUDE.md/AGENTS.md 锚注释已同步 1-127（fa7f6462）；收尾清理表「同步」行与 cc-main-gates SYNC-CLEANUP GATE 同源；部署位形态已实测 — Rule 42.6 收尾对齐
- [cleanup-final] 本任务新增痕迹注为 0：新增文件无历史旁注/过期注；已知边界登记 KEEP=门脚本 6.1K/8.5K 字符超 5K 推荐线（实现报告+review.md 已记，不拆以免扩范围） — 收尾清理表 清理行
- dogfooding 判例：门②主仓 dry-run items=8477（tmp 8440+会话残留 37），发现 tmp 扫描全递归未排除 tmp/worktrees/**——--execute 将违反 Rule 123/§十一（工作树不可 rm）。处置=prune 修复+selftest T7 断言（已派修复子代理，经 worktree 门路由）；dry-run 默认恰好挡住误删=DEC-3 安全设计生效 — sweep-report.json 首跑 2026-12-04
- dogfooding 判例②：门②会话残留活跃判定存在缺陷——.active_plan_side 为目录被 [ -f ] 跳过、.plan_required 文件内容为空致 grep 恒假=并行活跃会话状态会被误判为死残留。正确判据=sid ∈ .plan_required_side/*.plan_required 与 .active_plan_side/*.active_plan 的 basename 并集（set-active-plan 写入语义）。处置=派修复（worktree+selftest T8）后以 SWEEP_MAX_AGE_DAYS=99999 跑 --execute（tmp 清单为空=零 rm，仅移真死残留入 trash） — sweep-garbage.sh:74-90 审读 2026-12-04

## Technical Decisions
| Decision | Rationale |
|---|---|
| 机制载体=新建卫星 skill（完整 lean-refine 模式：SKILL.md+references 协议+scripts+selftest+可审查实物），非仅条款+表行 | 用户 AskUserQuestion 裁决 2026-12-04，否决轻量方案；卫星 skill 保证机制自包含可演进（Rule 82 分层：非核心域归卫星） |
| 方案切换残留检测源=计划显式声明 from→to：任务做方案切换时在 plan-state changes 段登记（from 关键词/to 方案/处置），机器门按声明关键词扫 Agent 可读面 | 用户裁决采纳推荐项；通用零写死（§2.6），检测源机器可判 |
| 垃圾处置=盘点门 fail-closed 出清单 + Rule 100.6 判废 mv 入 trash/（不物理删）+ --execute 显式才动 | 用户裁决采纳推荐项；R5 安全 + trash 可回取 |
| 豁免收窄：mini/L0-lite 也必跑同步清理门（轻量模式=方案切换残留关键词+垃圾盘点）；仅纯文档/只读任务可 SKIP 登记 | 用户裁决采纳推荐项；小任务是垃圾累积源头，豁免面宽=继续漏 |
| 卫星 skill 命名=sync-cleanup（目录 skills/sync-cleanup/） | 用户 AskUserQuestion 裁决 2026-12-04 |
| scope 扩张纳入 CLAUDE.md/AGENTS.md（主仓与 worktree 绝对路径各一）：Rule 127 落地后锚注释 Rules 1-126→1-127 同步 | SPEC-1/SPEC-2 must 处置双向判定式第二分支触发；经 scope-extend --reason 通道+本条登记；已按 worktree 门路由二次合并 fa7f6462 |
| [sp-activate:brainstorming] artifact=plans/task-posttask-cleanup-20261204/design-brief.md | B6 SP 激活登记：brainstorming 技能实际调用，承接物=design-brief.md（2026-12-04 用户批准） |

## Issues Encountered
| Issue | Resolution |
|---|---|
| ZCode hook 注册 timeout 漂移：verify 5 fail（SessionStart 期望10实际30、SP-inject/PreToolUse/PostToolUse/UserPromptSubmit 期望8实际15-20）；非本任务引入（P4 时 verify 41/0，期间有并行会话），属 §五 基础设施保护面，留待用户专项处置；VC3 以其 P4 时点 41/0 实跑凭证为准 | OPEN：不属本任务 scope，登记待用户决策 |

## Resources
- /mnt/data/dev/task-planner-skill/skills/task-planner/templates/task_plan.md:477

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
