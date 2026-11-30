# agent-B checkpoint (S5+S6)

## Status
done (S5+S6 scope complete)

## What was done
- Created `skills/task-planner/scripts/check-lazy-refs.sh` (L1-L4 fail-closed, --root, multi-base path resolve, lazyref-exempt, summary rc).
- Created `skills/task-planner/scripts/selftest-lazy-refs.sh` (mktemp fixtures: good/missing-trigger/dead-path/unreachable/exempt/mutation).
- Registered selftest in `skills/task-planner/scripts/selftest-registry.tsv`.
- `bash -n` clean on check/selftest/run-selftests.

## Evidence
- selftest-lazy-refs.sh: Total: 13 PASS=13 FAIL=0, rc=0
- run-selftests.sh --only lazy-refs: [run] selftest-lazy-refs (rc=0 PASS=13 FAIL=0); Total: 1 PASS=1 FAIL=0

## Fixture acceptance mapping
- good: rc=0 (LR-01 PASS)
- missing-trigger: rc=1 (LR-03 PASS, reports L2)
- dead-path: rc=1 (LR-05 PASS, reports L1)
- unreachable: rc=1 (LR-07 PASS, reports L4)
- exempt: rc=0 (LR-09 PASS, lazyref-exempt skips)
- mutation: trigger removed from good -> rc=1 (LR-11 PASS, reports L2/L4)

## Notes
- L4 reachability treats a reference as reachable when SKILL.md contains filename+trigger OR filename+lazyref-exempt, consistent with "豁免 token lazyref-exempt（行内）跳过判定".
