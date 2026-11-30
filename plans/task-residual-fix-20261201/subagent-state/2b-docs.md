# 2b-docs checkpoint (stage1 stopgap)

## Final conclusion
- status: done
- scope: 5 target docs only in /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stage1-stopgap-20261201
- post-review correction applied: AGENTS.md planctl count de-hardcoded; SKILL.md part05 corrected to 115-121 and ranges made explicit.

## Acceptance
- [1] PASS README_zh.md:153,246 and CLAUDE.md:35 no visible "Rules 1-120" (now 1-121).
- [2] PASS critical-rules.md:4 replaced nonexistent critical-rules.full.md with rules-lookup.sh + part files.
- [3] PASS AGENTS.md:59 now "planctl.py（计划状态权威写入；子命令以 `planctl.py --help` 为准）" (no hardcoded count).
- [4] PASS AGENTS.md:9 "其余 21 个（合计 22 个；以 ls skills/*/SKILL.md 为准）"; verified 22.
- [5] PASS SKILL.md:84 explicit actual ranges: part01 1,2,3,5,19,20,26; part02 51,62,66; part03 80-83; part04 109,111-113; part05 115-121.
- [6] PASS conflicting old tail notes marked "历史：...后续已演进至 1-121".

## Evidence
- grep -n "31 子命令|116-121" AGENTS.md skills/task-planner/SKILL.md => no output
- grep -n "planctl.py --help" AGENTS.md => 59
- grep -n "part05" skills/task-planner/SKILL.md => 84 with "part05 115-121"
- git diff --numstat -- AGENTS.md skills/task-planner/SKILL.md => 4/4, 1/1

## Notes
- No git reset/checkout/stash/clean/commit performed.
- Worktree pre-existing modified files untouched: lib/verify.sh, scripts/attest-plan.sh, scripts/selftest-plan-audit-gate.sh.
