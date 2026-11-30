# agent-B2 checkpoint (S5-fixup L1 calibration)

## Status
done

## Changes
- `skills/task-planner/scripts/check-lazy-refs.sh`: added `is_runtime_compass_file()` skip for runtime compass files (task_plan.md/plan-state.json/findings.md/progress.md/verification.md/user-session-log.md/knowledge-brief.md/notepad-learnings.md); added bare-filename resolution bases (<skill-root>/scripts for .sh, <skill-root>/references for .md, <skill-root>/config|assets for .json); extended multi-base candidates with $ROOT/$token, $REPO_ROOT/skills/$token, $(dirname $skill_root)/$token for cross-skill refs like verification-gate/references/....
- `skills/task-planner/scripts/selftest-lazy-refs.sh`: added LR-14/15 bare-sh-resolves fixture, LR-16/17 runtime-file-skip fixture.

## Evidence
- selftest-lazy-refs.sh: Total: 17 PASS=17 FAIL=0, rc=0
- true-tree run: `bash skills/task-planner/scripts/check-lazy-refs.sh --root skills` -> summary 138 pass / 31 fail, rc=1; `FAIL [L1]` count = 0; remaining 31 are L4 (other executor scope).

## Scope
Only scripts modified; no plan files, no git restore/checkout/reset/clean.
