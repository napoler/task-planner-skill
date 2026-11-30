# agent-B3 checkpoint (S5-fixup C3 L4 message split)

## Status
done

## Changes
- `skills/task-planner/scripts/check-lazy-refs.sh`: L4 else branch split into two cases:
  - filename present in SKILL.md but no same-line trigger/exempt -> `指向 <ref> 有指针缺触发标记（同行无 触发： token）`
  - filename absent from SKILL.md -> `未指向 <ref>（常载面零指针=不可达死文件）`
- `skills/task-planner/scripts/selftest-lazy-refs.sh`: added LR-18/19/20 covering both-state distinction (present-but-missing-trigger must report "有指针缺触发标记" and must NOT be mislabeled "不可达死文件").

## Evidence
- `bash -n check-lazy-refs.sh`: SYNTAX_OK
- `bash skills/task-planner/scripts/selftest-lazy-refs.sh`: Total 20 PASS=20 FAIL=0 (includes LR-18/19/20)
- True-tree spot check: `bash skills/task-planner/scripts/check-lazy-refs.sh --root skills` shows many `有指针缺触发标记` L4 failures and `grep "不可达死文件"` returns 0 matches in current worktree state; remaining L4 fails are all "pointer present missing trigger", no semantic mislabel observed.

## Scope
Only the two gate script files modified; no git restore/checkout/reset/clean.
