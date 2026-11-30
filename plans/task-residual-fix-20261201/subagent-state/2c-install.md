# 2c-install checkpoint

- status: done
- task: install/uninstall 安全止血（S-02/S-03）reapply
- worktree: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stage1-stopgap-20261201

## Changes (reapplied after parallel reset)

- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-stage1-stopgap-20261201/skills/task-planner/install.sh`
  - L69: `cd "$TASK_PLANNER_ROOT" || { log "ERROR: 无法进入 $TASK_PLANNER_ROOT"; exit 2; }`
  - L72-75: `if [ "$DRY_RUN" -eq 0 ]; then if ! git pull --quiet 2>&1; then log "WARN: git pull 失败（继续安装）"; fi; fi`
  - L92: `cd "$TASK_PLANNER_ROOT" || { log "ERROR: 无法进入 $TASK_PLANNER_ROOT"; exit 2; }`
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-stage1-stopgap-20261201/skills/task-planner/uninstall.sh`
  - L36: `run_cmd() { dry "$*"; [ "$DRY_RUN" -eq 0 ] && "$@"; }`
  - L54: `run_cmd rm -rf -- "$stub"`
  - L63: `run_cmd rm -rf -- "$TASK_PLANNER_ROOT"`
  - L73: `run_cmd rm -rf -- "$TASK_PLANNER_ROOT/.backup"`

## Verification

- `bash -n skills/task-planner/install.sh && bash -n skills/task-planner/uninstall.sh` -> `SYNTAX_OK`
- `grep -n 'eval' skills/task-planner/uninstall.sh` -> `NO_EVAL`
- `grep -n 'run "' skills/task-planner/uninstall.sh` -> `NO_RUN_QUOTED`
- cd guards present at install.sh:69,92; git pull WARN path at install.sh:72-75

## Acceptance

- [1] PASS bash -n both scripts
- [2] PASS uninstall no eval
- [3] PASS install cd has failure guards (both sites)
- [4] PASS git pull failure outputs WARN, no silent `|| true`
- [5] PASS no related selftest scripts found (N/A)

## Blockers

none
