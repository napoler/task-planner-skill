<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-merge-back-safety-20261213

- task_id: `task-merge-back-safety-20261213`
- 时间: created_at=2026-12-13T00:05:11Z / updated_at=2026-12-13T06:22:05Z

## Requirements
- 我发现当前项目 的工作树产出合并时候不是很谨慎  没有做好有缺陷点分析 也就是没有做是否合并给出合理分析 这是严重的风险 会导致合并会倒退 所以必须进行纠正skill中关于合并工作树的操作
- 分级拦截：硬风险拒绝合并；软风险须具体失败模式、验证命令和输出摘要；脚本定硬风险与骨架，模型补语义缺陷与 go/no-go 理由；合并前实跑受影响 selftest 并与基线对比

## Findings
| id | text | source | tags |
|---|---|---|---|
| FND-1 | 现有合并只做形式预检：smart-merge-back.sh V6 前无 diff 审查、无测试、无决策记录与回滚；清理早于 stage-advance/deploy。 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/smart-merge-back.sh:385 |  |
| FND-2 | B16/WORKTREE-CLOSE 只验 merged 字符串、祖先与清理，不验被审内容、回归或决策理由。 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/lib/cc-main-gates.sh:2526 |  |
| FND-3 | HR1=合并树相对 base_head 新增失败（含 FAIL 计数增加、rc 0→非0、guard 降级），共同脚本比较，新脚本须 rc=0 且 FAIL=0；HR2=保护区删除/重命名/移出或截断>50%且<20行；HR3=既有结构 selftest 在物化树失败；HR4=git-baseline mustkeep LOST；HR-harness=runner 或 guard 与 merge-base 版本不一致。报告含 analysis_generated_at/tree_oid/base_head/branch_tip。 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/run-selftests.sh:118 |  |
| FND-4 | ALREADY_MERGED 不跑 M，保留原 token 并追加 nothing enters base；报告固定落 plans/<task>/merge-analysis.json，无计划目录时落 TMPDIR 且 exit 9-14 不豁免。AFFECTED_MAP=registry 5 项+卫星 2 项+新增分析套件。 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/smart-merge-back.sh:351 |  |
| FND-5 | exit 语义：9 硬风险拒绝，10 软风险缺理由/分析过期重跑，11 预演冲突，12 外来报告路径冲突，13 refs 已变化要求重跑 --analyze-only，14 实际合入树与受审树不一致；报告落点固定主仓 plans/<task>/merge-analysis.json，无计划目录落 TMPDIR；ALREADY_MERGED 不跑 M 且保留 token。 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/smart-merge-back.sh:351 |  |
| FND-6 | [rootcause-followup:N/A] 独立 -rc 阶段2深挖不适用：根因=合并被当作 git 操作而非交付决策；B16 与 WORKTREE-CLOSE 只验结果字符串与清理，不验预演树、回归差集或 go/no-go 理由。本任务已在同一 worktree 落地通用 M 门，并经用户 warn 授权完成合并；合并后主仓显式受影响集 7/7、六位 cmp ALL3_SAME、verify 47/0；deployed-form、lazy-refs 与合并后新判定的 vc-gate 基线红均为合并前既有红，另立任务不扩大范围。原 PASS 前缀是 B14 恢复标记误用，按 Rule 119 N/A 豁免更正。 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/lib/cc-main-gates.sh:2526 |  |
| F-SPEC-SCAN | [spec-scan] n=28 must=2 ref=26 at=2026-12-13T00:25:26Z | spec-scan |  |
| FND-7 | [audit-converge] 2026-12-13 AUDIT_CAP_2 触发后 decision-arbiter 终裁（R3 位）=REJECT-REWORK：锁前修订 P1/P2 阶段门（新增 VC-8/VC-9）、全部 VC 命令加仓库根前缀、VC-1 补 exit 12 与 ALREADY_MERGED、VC-4 拆时序、补 R2 逐字锚与真实证据锚；修后携新证据重派 decision-arbiter 增量确认，通过后登记 R3 APPROVED 再 attest。 | plans/task-merge-back-safety-20261213/plan-audit-r2.md:1 |  |
| FND-8 | S5 回归根因：protected-paths.sh 顶部 set -euo pipefail 被 cc-main-gates.sh source 后泄漏到 check-complete.sh 宿主（原无 set -e），使 TC-02 夹具在标题门提前退出、走不到 STAGE-ADVANCE 门。修法：cc 顶部 source 前后保存并恢复宿主 shell 选项。 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/lib/cc-main-gates.sh:11 |  |
| FND-9 | [history-anchor] alignment-review P1-7 统一标注：FND-1..FND-6/FND-8 source 中的 tmp/worktrees/task-merge-back-safety-20261213 路径是合并前隔离 worktree 历史锚；该 worktree/分支已由 [CLEANUP-DONE] 清理。权威合并提交=34e98651594c7b2036ddf034f82999bde19c0daa、受审树=4abcba96ec7e9040c355ac429ab0c8f3f1822396，合并后 canonical 文件在主仓 skills/... 对应路径，历史行号以 34e98651 为准；本条统一标注，不逐条重写历史 source。P1-6 范围外 skills/alignment-task/scripts/alignment-task.py 未提交脏改与 .continue 卫星缺失属其他任务/既有部署状态，已在 alignment-review-verdict 记 waiv/out-of-scope，未纳入 follow-up 7e9beefa。 | plans/task-merge-back-safety-20261213/alignment-review-verdict.md | history-anchor, alignment-p1 |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| worktree-isolation 合并合约 | skills/task-planner/references/worktree-isolation.md:105 | true | S3/S6 |
| smart-merge-back 既有 V1-V6 与清理顺序 | skills/task-planner/scripts/smart-merge-back.sh:185 | true | S3 |

## Research Findings
- git merge-tree --write-tree 可在不污染工作树的前提下预演合并并输出树对象，冲突时返回非零 — https://git-scm.com/docs/git-merge-tree
- 现有合并只做形式预检：smart-merge-back.sh V6 前无 diff 审查、无测试、无决策记录与回滚；清理早于 stage-advance/deploy。 — /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/smart-merge-back.sh:385
- B16/WORKTREE-CLOSE 只验 merged 字符串、祖先与清理，不验被审内容、回归或决策理由。 — /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/lib/cc-main-gates.sh:2526
- HR1=合并树相对 base_head 新增失败（含 FAIL 计数增加、rc 0→非0、guard 降级），共同脚本比较，新脚本须 rc=0 且 FAIL=0；HR2=保护区删除/重命名/移出或截断>50%且<20行；HR3=既有结构 selftest 在物化树失败；HR4=git-baseline mustkeep LOST；HR-harness=runner 或 guard 与 merge-base 版本不一致。报告含 analysis_generated_at/tree_oid/base_head/branch_tip。 — /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/run-selftests.sh:118
- ALREADY_MERGED 不跑 M，保留原 token 并追加 nothing enters base；报告固定落 plans/<task>/merge-analysis.json，无计划目录时落 TMPDIR 且 exit 9-14 不豁免。AFFECTED_MAP=registry 5 项+卫星 2 项+新增分析套件。 — /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/smart-merge-back.sh:351
- exit 语义：9 硬风险拒绝，10 软风险缺理由/分析过期重跑，11 预演冲突，12 外来报告路径冲突，13 refs 已变化要求重跑 --analyze-only，14 实际合入树与受审树不一致；报告落点固定主仓 plans/<task>/merge-analysis.json，无计划目录落 TMPDIR；ALREADY_MERGED 不跑 M 且保留 token。 — /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/smart-merge-back.sh:351
- [rootcause-followup:N/A] 独立 -rc 阶段2深挖不适用：根因=合并被当作 git 操作而非交付决策；B16 与 WORKTREE-CLOSE 只验结果字符串与清理，不验预演树、回归差集或 go/no-go 理由。本任务已在同一 worktree 落地通用 M 门，并经用户 warn 授权完成合并；合并后主仓显式受影响集 7/7、六位 cmp ALL3_SAME、verify 47/0；deployed-form、lazy-refs 与合并后新判定的 vc-gate 基线红均为合并前既有红，另立任务不扩大范围。原 PASS 前缀是 B14 恢复标记误用，按 Rule 119 N/A 豁免更正。 — /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/lib/cc-main-gates.sh:2526
- [spec-scan] n=28 must=2 ref=26 at=2026-12-13T00:25:26Z — spec-scan
- [audit-converge] 2026-12-13 AUDIT_CAP_2 触发后 decision-arbiter 终裁（R3 位）=REJECT-REWORK：锁前修订 P1/P2 阶段门（新增 VC-8/VC-9）、全部 VC 命令加仓库根前缀、VC-1 补 exit 12 与 ALREADY_MERGED、VC-4 拆时序、补 R2 逐字锚与真实证据锚；修后携新证据重派 decision-arbiter 增量确认，通过后登记 R3 APPROVED 再 attest。 — plans/task-merge-back-safety-20261213/plan-audit-r2.md:1
- S5 回归根因：protected-paths.sh 顶部 set -euo pipefail 被 cc-main-gates.sh source 后泄漏到 check-complete.sh 宿主（原无 set -e），使 TC-02 夹具在标题门提前退出、走不到 STAGE-ADVANCE 门。修法：cc 顶部 source 前后保存并恢复宿主 shell 选项。 — /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/lib/cc-main-gates.sh:11
- [history-anchor] alignment-review P1-7 统一标注：FND-1..FND-6/FND-8 source 中的 tmp/worktrees/task-merge-back-safety-20261213 路径是合并前隔离 worktree 历史锚；该 worktree/分支已由 [CLEANUP-DONE] 清理。权威合并提交=34e98651594c7b2036ddf034f82999bde19c0daa、受审树=4abcba96ec7e9040c355ac429ab0c8f3f1822396，合并后 canonical 文件在主仓 skills/... 对应路径，历史行号以 34e98651 为准；本条统一标注，不逐条重写历史 source。P1-6 范围外 skills/alignment-task/scripts/alignment-task.py 未提交脏改与 .continue 卫星缺失属其他任务/既有部署状态，已在 alignment-review-verdict 记 waiv/out-of-scope，未纳入 follow-up 7e9beefa。 — plans/task-merge-back-safety-20261213/alignment-review-verdict.md

## Technical Decisions
| Decision | Rationale |
|---|---|
| 方案 A：M 阶段内聚 smart-merge-back.sh，审查预演合并树，默认 enforce，硬风险 exit 9，软风险缺理由 exit 10 | 十一轮审查收敛并获用户批准；复用既有判定链；证据 plans/task-merge-back-safety-20261213/user-session-log.md:50 与 authority/auth-decision.jsonl:3 |
| P4 合并前先处置主仓 plans/INDEX.md 未提交改写：确认其归属后提交或暂存，不与本任务合并提交混合；INDEX 更新在本任务合并后于主树单独处理并登记 | 主仓 plans/INDEX.md 脏面以 S6 合并前 git status 复核为准并处置；证据锚为 S6 actions 与 plans/task-merge-back-safety-20261213/findings.md FND-1 |
| 80.12 authority 检索：已登记批准实施条目并 check 通过 | authorityctl check PASS 7 entries，条目 AUTH-20261213-001；证据 authority/auth-decision.jsonl:3 与 plans/task-merge-back-safety-20261213/user-session-log.md:50 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/smart-merge-back.sh:185
- https://git-scm.com/docs/git-merge-tree
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213/skills/task-planner/scripts/lib/cc-main-gates.sh:2590

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
