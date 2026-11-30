# agent-B checkpoint — defect② worktree merge-back + cleanup

## Scope (only files touched)
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/scripts/smart-merge-back.sh
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/scripts/selftest-smart-merge.sh
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127/skills/task-planner/scripts/check-complete.sh

No changes to: critical-rules.md, worktree-isolation.md, SKILL.md, check-worktree-required.sh, selftest-worktree-required.sh, selftest-registry.tsv, check-scope.sh, planctl.py schema, AGENTS.md, CLAUDE.md. No --deploy executed. No deployment targets touched.

## 1) smart-merge-back.sh (default auto-cleanup)
- Header/usage updated: added `--no-cleanup` in Usage/args/help (`:10-15`, `:44-47`, `:71-78`, `:121-129`).
- Arg parse: `DO_CLEANUP=1` default, `--no-cleanup` sets `DO_CLEANUP=0` (`:155-180`).
- V4/V6 merge paths capture `MERGE_COMMIT`; V4 uses branch tip when already ancestor (`:340-390` in patched section).
- New cleanup block after merge success / ALREADY_MERGED only (`:392-414`):
  - default: `git -C "$MAIN_REPO" worktree remove "$WT_PATH"` then `git -C "$MAIN_REPO" branch -d "$BRANCH"`; no `|| true`.
  - success: `[CLEANUP-DONE] worktree_removed=$WT_PATH branch_deleted=$BRANCH merge_commit=${MERGE_COMMIT:-unknown}`.
  - failure: `[CLEANUP-FAIL] ...` to stdout/stderr context + `exit 1`, preserves state for manual inspection.
  - `--no-cleanup`: `[CLEANUP-SKIP] WARN: 保留 worktree=$WT_PATH branch=$BRANCH merge_commit=... (--no-cleanup 显式传入)`.
- Merge conflict exit 7 behavior unchanged (conflict path still exits before cleanup block).

## 2) selftest-smart-merge.sh (SM-07 reversal + negatives + mutation)
- Header/count updated to SM-01..SM-22, TOTAL_BASE=24 (+SM-10 => 25) (`:2-24`, tail totals).
- SM-07 rewritten: asserts merge commit on master ancestor + worktree dir removed + branch deleted + `[CLEANUP-DONE]` (`~:292-315`).
- SM-07b added: `--no-cleanup` preserves worktree+branch and emits `[CLEANUP-SKIP] WARN` (`~:317-331`).
- SM-08 adjusted with `--no-cleanup` because case purpose is REJECTED-guard md5 proof, not cleanup (`~:333-360`).
- SM-10 adjusted with `--no-cleanup` to preserve shadow worktree for zero-change guard assertion (`run ... --deploy --no-cleanup`).
- SM-20A/SM-20B adjusted with `--no-cleanup` because scenario tests deploy-cache fail-closed; default cleanup would remove worktree between A/B.
- SM-21 mutation probe: copies TARGET, strips default cleanup action via python regex anchor replacement, expects mutation captured (no CLEANUP-DONE or worktree/branch still present). Mutation anchor missing => FAIL (safe-side). (`tail section`).
- SM-22 cleanup-fail negative: tracked blocked-subdir chmod 555 causes `git worktree remove` failure; expects rc!=0, `[CLEANUP-FAIL]`, MERGED present, worktree still exists. Permissions restored after run.

## 3) check-complete.sh (WORKTREE-CLOSE terminal gate)
- Added `[worktree-close]` gate in python_rc==0 complete domain, after pointer-lifecycle reminder (`:2317-2418`).
- Isolated-task detection: plan-state.json `isolation.path` non-empty, else git worktree porcelain has `branch refs/heads/wt/<task_id>` (git fact fallback). Non-isolated => `[worktree-close] SKIPPED`.
- Git-fact verification (not field-existence): merge SHA extracted from `isolation.merge_back` (fallback grep git log --grep task_id) must be ancestor of base(master/main); worktree path must not exist; branch `wt/<task_id>` must be deleted unless `isolation.merge_back` contains explicit `EXEMPT:` marker. Any missing fact => `exit 1`.
- No planctl schema change; gate reads existing plan-state isolation fields only.

## Verification
- Syntax: `bash -n skills/task-planner/scripts/smart-merge-back.sh && bash -n skills/task-planner/scripts/selftest-smart-merge.sh && bash -n skills/task-planner/scripts/check-complete.sh` => `SYNTAX_OK`.
- Smart-merge selftest: `bash skills/task-planner/scripts/selftest-smart-merge.sh` => `Total: 25 PASS=25 FAIL=0` (SM-10 injected in this environment). Key cases: SM-07 PASS (CLEANUP-DONE, worktree删, 分支删, merge_sha_on_master), SM-07b PASS (no-cleanup WARN保留), SM-21 PASS (mutation captured), SM-22 PASS (CLEANUP-FAIL rc!=0 MERGED在 worktree仍在).
- Initial run before SM-08/10/20/22 test-harness adjustments exposed 4 failures caused by new default-cleanup semantics interacting with pre-existing test assumptions; fixed by adding `--no-cleanup` where case intent was not cleanup, and by making SM-22 a clean-but-unremovable tracked-dir case. Final rerun green.
- check-complete smoke: non-isolated path reaches `[worktree-close] SKIPPED`; isolated missing merge/worktree/branch path exits non-zero with `[worktree-close] ✗ WORKTREE-CLOSE GATE FAILED ...` (observed in temp harness; harness also showed unrelated missing-template warnings due minimal fixture).

## Risks / notes
- check-complete worktree-close gate is fail-closed for plans declaring isolation.path; plans that are isolated but lack merge_back evidence will be blocked until merge evidence/EXEMPT is recorded. This matches R2.
- No planctl.py changes made; merge_back writeback not auto-added by smart-merge-back (optional item not implemented to avoid schema/wiring risk).
- No deploy executed (`--deploy` not run).
