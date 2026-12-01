<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-git-version-control-20261201

- task_id: `task-git-version-control-20261201`
- 时间: created_at=2026-11-30T21:15:01Z / updated_at=2026-12-01T01:28:14Z

## Requirements
- 我发现当前项目在整个执行过程中积压大量的Git提交。就是导致的问题就是所谓的使用Git的版本控制严重失效。
- 比如说单次提交，就是修改完内容之后完全不做提交，或者是不做备份，那么完全失去版本控制的意义。
- 导致了改错之后，很多内容很多内容无法恢复，这是严重的问题。
- 那之前我已经优化过，要求过当前项目必须优化Git的管理，就是版本控制。是实际上实际实实际工作中，你有没有做到？
- 我想要的就是通过Git遇到问题修改，这些都可以通过Git管理，然后修改完之后然后合并提交，这些都可以主动帮我维护，而不是给我卡死，或者说每次乱七八糟的改完之后不提交

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-30T21:41:31Z | spec-scan |  |
| F1 | 工作树未提交 47 条（34 plans / 10 .zcode / todo.json+bak / .inventory.tsv）；plans 96M、6192 文件；.history 46 目录且其中 547 文件已被 git 跟踪，故不做忽略/untrack（避免半口径），维持原状入库。 | git status --porcelain; find/du; git ls-files plans/*/.history/* |  |
| F2 | 已有影子基线 17 条 refs/task-baseline、6 条 refs/task-checkpoint，均可用 git show/restore 恢复；但无入口文档，用户不可发现。git fsck --unreachable 90s 超时未完成（96MB 仓）。 | git for-each-ref refs/task-baseline refs/task-checkpoint; timeouts |  |
| F3 | 制度文本其实齐全：Rule 27（Phase 级提交、禁 add -A）、Rule 90（首尾双提交）、Rule 101（开工基线+合并收口）、workflow 步骤 4.5 已写 S-unit 即 commit；11-22 task-git-rework-guard 也已 COMPLETE 并提交 95 文件。缺口是运行时无强制/无真实提交动作，新的 100+ 计划又堆积。 | critical-rules-discipline-part05/08/11; plan-workflow-part02:5-7; memory git-rework-guard-20261122 |  |
| F4 | 分批提交后 git status 仅剩他会话写入的 1 个 .history 临时文件（plans/task-canon-lock-.../.plan-state-*.tmp），非本任务范围，不提交不删除。 | git status --porcelain |  |
| F5 | 既有制度已含 Rule 27 逐 Phase 提交 / Rule 90 首尾双提交 / Rule 101 基线+合并；本次不新增规则编号，只补 27.7 真实提交载体与 90.8 会话收尾兜底，避免规则膨胀与编号冲突（max=122 被 task-canon-lock 占用）。 | critical-rules-discipline part05/part08; plans/.rule-reservations.jsonl |  |
| F6 | skill-modify-warn 告警说明：本任务修改 skills/** 属用户 2026-12-01 明确要求的机制改造，已登记 scope_limits（SL-1）与 S-unit 文件清单；告警源于 check-skill-modify.sh 只认「执行范围限制」段反引号 token（模板渲染未消费 scope_limits），非越权。 | zcode-pretooluse 告警 + check-skill-modify.sh:71-89 + plan-state.scope_limits |  |
| F7 | 实弹发现并修复两个真缺陷：①commit 裸 git commit 会带上他人 staged 改动（已改 pathspec，T7 断言）；②门与 commit 排除口径不一致导致 .history/.attest-cache/.git-baseline.json 假脏死锁（两处同口径修正，T9 断言）。 | selftest-git-commit T7/T9；planctl phase-done 实测三次拒绝 |  |
| F8 | 机器自产物脱管：.history（855 跟踪）/attest-cache/基线侧车共 897 文件移出 index（git rm --cached，磁盘与历史均保留），.gitignore 增 5 条；否则 planctl 每次写入都会制造脏文件，工作树永远无法干净（实测 plan-commit 后仍 8~10 项）。 | git rm --cached 897 files; commit 7045064a |  |
| F9 | 终验门链实测补齐：Batch Report（本任务无批量单元→不适用声明）、spec-final 观测/PASS、Delegations 登记（executor/general-coder）、去除 deprecated template_body（其 >### Phase 伪段导致终验 3/4）。 | check-complete 连续 6 轮输出 |  |
| F10 | CR 复审边角：scope_files 含 "." 时门判脏而 plan-commit 拒 "." 返回 NOCHANGE（自锁）；已在 gate 侧跳过并告警，删除 commit 侧不可达死分支。 | CR round2 file:line + 修复 planctl.py/git-baseline.sh |  |
| F11 | 首轮全量 selftest 107/130 FAIL=23 系与他会话并发 fresh 运行互相污染（单跑各用例均 PASS；他会话干净跑 130/130）。结论：全量回归必须独占运行，失败集不可与并发跑混算。 | run-selftests 输出 + 逐用例单独复跑 |  |
| F12 | 活会话残留（canon-lock 5 文件等）此前被 carryover 的 owner 检查直接跳过，属机制缺口而非合理豁免；wip 分支快照零侵入，正确做法是记录与主线提交分离：记录无条件、主线提交看 owner。 | zcode-sessionstart.sh:79 旧逻辑 + 344c28df 快照实测 |  |
| F13 | 回归：.gitignore 忽略 plans/**/.history 后，git-baseline diff 的 EXCLUDE_PATHSPECS 只排 .history/** 未排目录本身，git add -A 报 ignored → ADD_FAILED（B11 门降级）。修法=补目录级 exclude；branch-snapshot 因清空 excludes 不受影响。 | git-baseline.sh:210-220 + diff 实测 |  |
| F14 | 既有缺陷暴露：diff 体量大时 sc_apply 用 --argjson 传 items，jq 报 Argument list too long（git-baseline.sh:1373-1378），sidecar 写入失败导致 B11 降级。需改 --slurpfile 文件传参；与本次 exclude 修复分开处理。 | 实测 diff 输出 + 行号 |  |
| F15 | 本计划基线重打（snapshot --force）：原基线建立于 2026-12-01 07:45，早于 897 个 .history/侧车文件脱管，导致 diff 把 855 个历史文件视为删除、逐文件审计数分钟并撞 jq 参数上限。重打后 diff 只反映当前任务增量。 | snapshot --force 输出 + diff 实测 |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=27 must=2 ref=25 at=2026-11-30T21:41:31Z — spec-scan
- 工作树未提交 47 条（34 plans / 10 .zcode / todo.json+bak / .inventory.tsv）；plans 96M、6192 文件；.history 46 目录且其中 547 文件已被 git 跟踪，故不做忽略/untrack（避免半口径），维持原状入库。 — git status --porcelain; find/du; git ls-files plans/*/.history/*
- 已有影子基线 17 条 refs/task-baseline、6 条 refs/task-checkpoint，均可用 git show/restore 恢复；但无入口文档，用户不可发现。git fsck --unreachable 90s 超时未完成（96MB 仓）。 — git for-each-ref refs/task-baseline refs/task-checkpoint; timeouts
- 制度文本其实齐全：Rule 27（Phase 级提交、禁 add -A）、Rule 90（首尾双提交）、Rule 101（开工基线+合并收口）、workflow 步骤 4.5 已写 S-unit 即 commit；11-22 task-git-rework-guard 也已 COMPLETE 并提交 95 文件。缺口是运行时无强制/无真实提交动作，新的 100+ 计划又堆积。 — critical-rules-discipline-part05/08/11; plan-workflow-part02:5-7; memory git-rework-guard-20261122
- 分批提交后 git status 仅剩他会话写入的 1 个 .history 临时文件（plans/task-canon-lock-.../.plan-state-*.tmp），非本任务范围，不提交不删除。 — git status --porcelain
- 既有制度已含 Rule 27 逐 Phase 提交 / Rule 90 首尾双提交 / Rule 101 基线+合并；本次不新增规则编号，只补 27.7 真实提交载体与 90.8 会话收尾兜底，避免规则膨胀与编号冲突（max=122 被 task-canon-lock 占用）。 — critical-rules-discipline part05/part08; plans/.rule-reservations.jsonl
- skill-modify-warn 告警说明：本任务修改 skills/** 属用户 2026-12-01 明确要求的机制改造，已登记 scope_limits（SL-1）与 S-unit 文件清单；告警源于 check-skill-modify.sh 只认「执行范围限制」段反引号 token（模板渲染未消费 scope_limits），非越权。 — zcode-pretooluse 告警 + check-skill-modify.sh:71-89 + plan-state.scope_limits
- 实弹发现并修复两个真缺陷：①commit 裸 git commit 会带上他人 staged 改动（已改 pathspec，T7 断言）；②门与 commit 排除口径不一致导致 .history/.attest-cache/.git-baseline.json 假脏死锁（两处同口径修正，T9 断言）。 — selftest-git-commit T7/T9；planctl phase-done 实测三次拒绝
- 机器自产物脱管：.history（855 跟踪）/attest-cache/基线侧车共 897 文件移出 index（git rm --cached，磁盘与历史均保留），.gitignore 增 5 条；否则 planctl 每次写入都会制造脏文件，工作树永远无法干净（实测 plan-commit 后仍 8~10 项）。 — git rm --cached 897 files; commit 7045064a
- 终验门链实测补齐：Batch Report（本任务无批量单元→不适用声明）、spec-final 观测/PASS、Delegations 登记（executor/general-coder）、去除 deprecated template_body（其 >### Phase 伪段导致终验 3/4）。 — check-complete 连续 6 轮输出
- CR 复审边角：scope_files 含 "." 时门判脏而 plan-commit 拒 "." 返回 NOCHANGE（自锁）；已在 gate 侧跳过并告警，删除 commit 侧不可达死分支。 — CR round2 file:line + 修复 planctl.py/git-baseline.sh
- 首轮全量 selftest 107/130 FAIL=23 系与他会话并发 fresh 运行互相污染（单跑各用例均 PASS；他会话干净跑 130/130）。结论：全量回归必须独占运行，失败集不可与并发跑混算。 — run-selftests 输出 + 逐用例单独复跑
- 活会话残留（canon-lock 5 文件等）此前被 carryover 的 owner 检查直接跳过，属机制缺口而非合理豁免；wip 分支快照零侵入，正确做法是记录与主线提交分离：记录无条件、主线提交看 owner。 — zcode-sessionstart.sh:79 旧逻辑 + 344c28df 快照实测
- 回归：.gitignore 忽略 plans/**/.history 后，git-baseline diff 的 EXCLUDE_PATHSPECS 只排 .history/** 未排目录本身，git add -A 报 ignored → ADD_FAILED（B11 门降级）。修法=补目录级 exclude；branch-snapshot 因清空 excludes 不受影响。 — git-baseline.sh:210-220 + diff 实测
- 既有缺陷暴露：diff 体量大时 sc_apply 用 --argjson 传 items，jq 报 Argument list too long（git-baseline.sh:1373-1378），sidecar 写入失败导致 B11 降级。需改 --slurpfile 文件传参；与本次 exclude 修复分开处理。 — 实测 diff 输出 + 行号
- 本计划基线重打（snapshot --force）：原基线建立于 2026-12-01 07:45，早于 897 个 .history/侧车文件脱管，导致 diff 把 855 个历史文件视为删除、逐文件审计数分钟并撞 jq 参数上限。重打后 diff 只反映当前任务增量。 — snapshot --force 输出 + diff 实测

## Technical Decisions
| Decision | Rationale |
|---|---|
| 自动提交落 master，按任务前缀 wip(<task-id>): <label> 并打 tag | 用户裁决：git log 必须一眼可见、git restore 随时可回退；不引入分支合并成本 |
| 触发点=Phase 翻转门 + 会话收尾等价实现（SessionStart 补提交） | 用户裁决阶段门+会话收尾；ZCode 无 Stop 事件（plan-doctor.sh:125），故收尾以已注册 SessionStart 的 carryover 补提交落地，不改 cli/config.json |
| 存量先打 backup/pre-git-sync-20261201 tag，再按 plans/runtime/杂项三批提交 | 用户裁决；每批独立可回滚，拒绝 git add -A 一把梭 |
| plans/**/.history/ 入库前先判定；若未跟踪则写入 .gitignore | planctl 的 20 版备份在每阶段真提交后属冗余，且是 96M 体积主要来源 |
| [template-select] general：本任务为 Git 提交/恢复机制改造，无匹配专用 variant，按 Rule 34.1 通用回退 | 项目级模板存在但无 infrastructure 类变体；general 恒合法 |
| SPEC-01 消费：所有新增提交/回滚机制以真实 git 提交为判据，影子 ref 不计入交付证据 | 用户 R1-R5 要求可回退、可管理；影子提交 git log 不可见，不能满足 |
| drift_exempt：P1 仅执行用户已裁决的分批提交（纯 Git 操作、无新增实现），漂移风险面为零；P2 完成后统一再跑 drift-checker | Rule 64.2 允许登记 drift_exempt；P0 已由 drift-checker 判定 ALIGNED（subagent-state/001-drift-checker.md） |
| 若不宜/不能进当前分支，必须 branch-snapshot 到 wip/carryover/<date>-<sid>；wip 分支只作记录不自动合并 | 用户 2026-12-01 二次指令：单独临时分支包含完整修改记录，合适时再合回；禁止以范围为由跳过无风险记录 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- （本任务暂无资源引用）

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
