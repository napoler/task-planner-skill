# P3-a 派发材料包：三个门脚本的失败出口追加 [next]（逐字采用，勿增删）

## ① attest-plan.sh
文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/attest-plan.sh
插入位置: `plan_dir="$(cd "$(dirname "$plan_file")" && pwd)"` 行之后。
插入内容:
```bash
# [2026-12-03 task-stop-causes-20261203] 失败出口输出可执行下一步：门失败只报原因会让代理以
# "失败说明"收尾（形态B判例 task-tpi-real-task-002 停在 attest 未锁定）；带 [next] 命令后
# 代理可同回合自愈。fail-open：planctl/recover 不可用时静默跳过，不影响原 rc。
_tp_attest_next() {
  local _rc=$?
  [ "$_rc" -ne 0 ] || return 0
  [ -n "${plan_dir:-}" ] && [ -d "$plan_dir" ] || return 0
  local _nx
  _nx="$(python3 "$SCRIPT_DIR/planctl.py" recover --plan-dir "$plan_dir" --fields next_step --max-lines 3 2>/dev/null | sed -n 's/^Next Step: //p' | head -n1)"
  [ -n "$_nx" ] && echo "[next] $_nx" >&2
}
trap '_tp_attest_next' EXIT
```

## ② check-tier-consistency.sh
文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/check-tier-consistency.sh
插入位置: `PLAN_DIR="${1:-}"` 的参数校验块结束的 fi 之后（即 `printf '[tier-consistency] ERROR: plan-dir 缺失或非目录: %s\n' "${PLAN_DIR:-<empty>}" >&2` 所在 if 块的 fi 之后）。
插入内容:
```bash
# [2026-12-03 task-stop-causes-20261203] 失败出口输出可执行下一步（tier 反向错配时 [next] 给 repair-tier）；fail-open。
_tp_tier_next() {
  local _rc=$?
  [ "$_rc" -ne 0 ] || return 0
  [ -n "${PLAN_DIR:-}" ] && [ -d "$PLAN_DIR" ] || return 0
  local _sd _nx
  _sd="$(cd "$(dirname "$0")" && pwd)"
  _nx="$(python3 "$_sd/planctl.py" recover --plan-dir "$PLAN_DIR" --fields next_step --max-lines 3 2>/dev/null | sed -n 's/^Next Step: //p' | head -n1)"
  [ -n "$_nx" ] && echo "[next] $_nx" >&2
}
trap '_tp_tier_next' EXIT
```

## ③ sync-todos.sh
文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/sync-todos.sh
插入位置: `check_builtin_steps` 函数内，heredoc 结束行 `PYCHK` 之后、函数结束 `}` 之前。
插入内容:
```bash
  _st_rc=$?
  if [ "$_st_rc" -ne 0 ]; then
    _st_next="$(python3 "$SCRIPT_DIR/planctl.py" recover --plan-dir "$plan_dir" --fields next_step --max-lines 3 2>/dev/null | sed -n 's/^Next Step: //p' | head -n1)"
    [ -n "$_st_next" ] && echo "[next] $_st_next" >&2
    return "$_st_rc"
  fi
```

## 验收
- `bash -n` 三个文件全部 rc=0
- `grep -c '_tp_attest_next' attest-plan.sh` ≥2；`grep -c '_tp_tier_next' check-tier-consistency.sh` ≥2；`grep -c '_st_next' sync-todos.sh` ≥2
- 实弹：`bash sync-todos.sh --check final --plan-dir /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203`（当前缺 final 证据应 FAIL）输出必须含以 `[next] ` 开头的行；PASS 路径（--check lock 当前已齐时应 PASS）不得输出 [next]
