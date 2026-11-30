# Drift Check (Rule 15/61)
- time: 2026-11-27 (session read-only check) | trigger: 用户请求偏移检查 | verdict: ALIGNED
- scope: main=/mnt/data/dev/task-planner-skill; wt=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127 [wt/task-worktree-required-mergeback-20261127 @28533b45]

## Evidence (commands + anchors)
- `git status --short` (main): M plans/task-cleanup-alignment-20261125/.compact-recovery.md; M plans/task-perf-default-mini-20261124/.compact-recovery.md; ?? .inventory.tsv, .zcode/plans/*, plans/task-worktree-required-mergeback-20261127/ 等。无 skills/ 生产改动。
- `git diff --stat` (main): 2 files changed, 5 insertions(+), 1 deletion(-).
- `git worktree list`: main 28533b45 [master]; wt 28533b45 [wt/task-worktree-required-mergeback-20261127].
- `git -C <wt> status --short`: M skills/task-planner/references/worktree-isolation.md; ?? skills/task-planner/references/worktree-isolation.md.tmp.1493525.4b2d895640e1.
- `git -C <wt> diff --stat`: skills/task-planner/references/worktree-isolation.md | 22 +++++++++++++++------- (1 file).

## Item judgments
| # | Item | Verdict | Evidence |
|---|---|---|---|
| 1 | 按改动量而非 .md 后缀判定 | ALIGNED(部分完成) | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/references/worktree-isolation.md:22 注释“文件扩展名不是隔离判据”；:27 “交付型 Markdown...或预计改动>2行或多文件...REQUIRED”；:28 “非交付型过程文档且≤2行 trivial...EXEMPT”；:33 判定要点。缺口：VC1 要求 check-worktree-required.sh/selftest+critical-rules/SKILL/scripts 同步，worktree 未见 check-worktree-required.sh、selftest-worktree-required.sh、critical-rules.md、SKILL.md、check-delegation.sh 等改动。 |
| 2 | 实施是否在隔离 worktree | ALIGNED | 生产改动仅在 wt：M skills/task-planner/references/worktree-isolation.md。main `git status` 无 skills/ 变更；`git diff --stat` 仅两 .compact-recovery.md。 |
| 3 | 部署/主仓生产写入 | ALIGNED | 无 --deploy/部署位证据。main 生产文件未改；wt 内也无 deploy 执行痕迹。main 脏项为他任务恢复/计划目录 ??，不属本任务生产写入。 |
| 4 | 两个 executor 越界改对方文件 | UNCERTAIN | 可见 wt 仅 S3 面文件 worktree-isolation.md 被改；S4 目标 /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/scripts/selftest-smart-merge.sh、smart-merge-back.sh、check-complete.sh 在 wt 无 diff/status。未读取 executor 独立检查点/日志，无法证实“未越界”，仅能证实“未见越界产物”。 |
| 5 | 计划写“完成后合并回 master+清理”为强制验收 | ALIGNED | /mnt/data/dev/task-planner-skill/plans/task-worktree-required-mergeback-20261127/task_plan.md:15 R2“必须主动合并回主分支，禁止搁置”；:29 G2“收尾强制合并回 master + worktree remove + branch -d；SM-07 不再把 worktree 保留当 PASS”；:60 VC2 含 merge --no-ff+remove+branch -d；:62 VC4 含“真实 worktree 端到端合并闭环”；:150 S4 目标改 SM-07/merge+remove+branch -d；:225-228 Decisions 明确 merge --no-ff + remove + branch -d/STOP；:399 merge_back pending/merged(<commit>). |
| 6 | SM-07“worktree保留=是”仍被当 PASS | DRIFTED(缺陷未修复，P3进行中) | main /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-smart-merge.sh:254 “SM-07 SM-02 通过后: 输出含 [CLEANUP] 行且 worktree 目录仍存在(脚本不自动删)”; :261 `[ "$R1" = 0 ] && printf '%s' "$R2" | grep -qF '[CLEANUP]' && [ -d "$T7/task-test" ] && SMOK=1`; :262 `report SM-07 ... worktree保留=$([ -d "$T7/task-test" ] && echo 是 || echo 否)`。wt 同文件同样 254/261/262。/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:66,340,367,371-373 仍“只提示不执行 — 清理时机留主进程”/输出[CLEANUP]。与 R2/VC2 冲突，当前为未完成项。 |
| 7 | SPEC 锚 AGENTS.md/CLAUDE.md 零改动 | ALIGNED | `git diff --name-only -- AGENTS.md CLAUDE.md | wc -l` => 0 (main)。`git -C <wt> diff --name-only -- AGENTS.md CLAUDE.md | wc -l` => 0 (wt)。 |

- suggestion: 继续 P3：S3 补 check-worktree-required.sh+selftest+critical-rules/SKILL/check-delegation 同步；S4 改 SM-07 为 merge+remove+branch -d 判别并落实 smart-merge-back/check-complete 强制合并回收。完成后重跑 VC1-VC4。
