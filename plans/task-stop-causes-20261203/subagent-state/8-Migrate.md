status: done

# 8-Migrate checkpoint

## What
- Added `cmd_migrate_builtin` and `cmd_repair_tier` to `skills/task-planner/scripts/planctl.py`.
- Registered CLI subcommands `migrate-builtin` and `repair-tier` in `build_parser`.
- Added `_render_self_via_subprocess` helper to invoke `render --plan-dir` via subprocess after commit.

## Evidence
- `python3 -m py_compile skills/task-planner/scripts/planctl.py` -> rc=0, output `PY_COMPILE_OK`
- `python3 skills/task-planner/scripts/planctl.py --help | grep migrate-builtin\|repair-tier` -> shows subcommands at help lines 2,11,47,48
- Real plan (§2) `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203`:
  - `migrate-builtin` 1st: `{"migrated":[],"noop":true}`
  - `migrate-builtin` 2nd: `{"migrated":[],"noop":true}`
  - `repair-tier` 1st: `{"repaired":null,"noop":true}`
  - `repair-tier` 2nd: `{"repaired":null,"noop":true}`
- Temp plan (simulated legacy: builtin_steps removed, tier/template mismatched, .plan-attestation present):
  - `migrate-builtin` 1st: migrated 20 ids [S0,B6,B8,B9,B12,B13,B14,B19,R1,B1,B10,B11,B3,B4,B7,B17,B18,B5,B16,B19F]
  - `migrate-builtin` 2nd: `{"migrated":[],"noop":true}`
  - `repair-tier` 1st: repaired standard mini-lite->general, attestation_cleared=true
  - `repair-tier` 2nd: `{"repaired":null,"noop":true}`
  - attestation file removed: confirmed `ATTESTATION_CLEARED`
  - Decisions in rendered `task_plan.md`: lines 326-327 contain `[builtin-migrate]` and `[repair-tier]`

## Scope
- Only `skills/task-planner/scripts/planctl.py` modified by this subagent (+316/-1).
- No git add/commit/checkout/reset performed.

## Final
status: done
acceptance: 4/4 - [1:PASS 2:PASS 3:PASS 4:PASS]
files: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/planctl.py(+316/-1)
evidence: py_compile(planctl.py)->rc=0 "PY_COMPILE_OK"; --help->contains migrate-builtin/repair-tier (lines 47,48); §2 plan migrate-builtin 1st/2nd->{"migrated":[],"noop":true}/{"migrated":[],"noop":true}; §2 plan repair-tier 1st/2nd->{"repaired":null,"noop":true}/{"repaired":null,"noop":true}; temp legacy plan migrate-builtin 1st->migrated 20 ids,2nd noop; repair-tier 1st->repaired mini-lite->general attestation_cleared=true,2nd noop; temp task_plan.md:326-327 show [builtin-migrate]/[repair-tier]
checkpoint: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/subagent-state/8-Migrate.md (status: done)
findings_written: none
blockers: none
confidence: HIGH
spec_receipt: none
