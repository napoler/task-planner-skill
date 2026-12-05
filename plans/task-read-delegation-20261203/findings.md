<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-read-delegation-20261203

- task_id: `task-read-delegation-20261203`
- 时间: created_at=2026-12-02T20:23:11Z / updated_at=2026-12-02T23:00:46Z

## Requirements
- 用户原话：我发现当前项目存在问题 比如下面这个明明就是一个文件内容读取竟然连续拆分为多次
- 用户原话：你这里最大的问题是将这个文件的读取放在了主进程中执行，因为主进程执行你来回读，读毫无意义的上下文堆积，导致整个任务偏移的非常严重。如果说你将该尤其你上面提到的一个大文件的读取，为什么不放在子代理中处理？这样的话就不会出现这种堆积上下文的问题，也可以使用相对较小的模型来降低负担。
- 用户裁决：三项一起治成一族；仅 skill 条款；静态锚 selftest；先只改源码部署另议；主进程直读上限=200 行

## Findings
| id | text | source | tags |
|---|---|---|---|
| F1 | 基线对照：主仓 master 全量 138 用例/134 PASS/4 FAIL；worktree 全量 139/135/4 FAIL（同集：evidence-anchor/git-commit/locked-decisions/template-json）→ 零新增 FAIL。新增的第 139 个用例=selftest-read-delegation.sh（21/21 PASS） | run-selftests.sh --fresh ×2 输出对照 |  |
| F2 | [rootcause-followup:PASS] 线索包已落盘：判例=主进程 420 行 sed 分段读；根因=Rule 13 操作性定义悬空（指向不存在章节）+ 合取式禁令 + 四处阈值双源 + 反向指令；已按 13.1-13.7 根治并加静态锚守护；线索包=F1/F2 + lean-refine-report.md | skills/task-dispatch/references/critical-rules-dispatch-part01.md:8-24 | rootcause-followup:PASS |
| F-SPEC-SCAN | [spec-scan] n=32 must=4 ref=28 at=2026-12-02T22:50:00Z | spec-scan |  |
| F3 | [sp-os-receipt] brainstorming -> docs/superpowers/specs/2026-12-03-read-delegation-threshold-design.md | docs/superpowers/specs/2026-12-03-read-delegation-threshold-design.md:1 |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 基线对照：主仓 master 全量 138 用例/134 PASS/4 FAIL；worktree 全量 139/135/4 FAIL（同集：evidence-anchor/git-commit/locked-decisions/template-json）→ 零新增 FAIL。新增的第 139 个用例=selftest-read-delegation.sh（21/21 PASS） — run-selftests.sh --fresh ×2 输出对照
- [rootcause-followup:PASS] 线索包已落盘：判例=主进程 420 行 sed 分段读；根因=Rule 13 操作性定义悬空（指向不存在章节）+ 合取式禁令 + 四处阈值双源 + 反向指令；已按 13.1-13.7 根治并加静态锚守护；线索包=F1/F2 + lean-refine-report.md — skills/task-dispatch/references/critical-rules-dispatch-part01.md:8-24
- [spec-scan] n=32 must=4 ref=28 at=2026-12-02T22:50:00Z — spec-scan
- [sp-os-receipt] brainstorming -> docs/superpowers/specs/2026-12-03-read-delegation-threshold-design.md — docs/superpowers/specs/2026-12-03-read-delegation-threshold-design.md:1

## Technical Decisions
| Decision | Rationale |
|---|---|
| 落点选 task-dispatch Rule 13 而非新增 Rule 125 | Rule 13 本就是子代理隔离强制域；新增编号会牵动纪元与十余处 Rules 1-124 断言，锚=skills/task-planner/scripts/plan-constants.sh:17 |
| 主进程直读上限取 200 行（用户裁决） | 覆盖本次 420 行案例且严于 Rule 21.1/92.2 的 300 行档，避免中间尺寸文件留在主上下文；锚=skills/task-dispatch/references/critical-rules-dispatch-part01.md:12 |
| 不新增 hook/config 键，静态锚 selftest 承载（用户裁决） | PreToolUse 不覆盖 Read，且按用户既往禁重型门裁决；静态锚防回潮，锚=skills/task-planner/scripts/selftest-read-delegation.sh:1 |
| 终验仅剩 stage-advance 未过，交用户裁决（二选一：建 -rc 第二段计划 / 登记 N/A 豁免） | 本任务根因已在 F1/F2 定案并落地机制+守护，深挖与修复同段完成；后续项（AC-05 他任务回归、Rule 36 授权门缺陷）属独立任务，锚=plans/task-read-delegation-20261203/findings.md:16 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- skills/task-dispatch/references/critical-rules-dispatch-part01.md:8-24（Rule 13 原文与指针）
- skills/task-dispatch/SKILL.md:1-100（8 个标题，证 §子代理路由与模型分级 不存在）
- skills/plan-cost-guard/references/critical-rules-cost.md:16（17.6 旧 500 行阈值）
- skills/plan-cost-guard/references/cost-control.md:34（17.6 旧 500 行阈值）
- skills/task-dispatch/references/critical-rules-dispatch-part04.md:56（A4 旧 500 行阈值）
- skills/plan-resume/SKILL.md:47（同一行为另一阈值 500 行）
- skills/task-planner/scripts/plan-constants.sh:17（PLAN_EPOCH_MAX=124，纪元约束）

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- task-read-delegation-20261203#findings/F2
