#!/usr/bin/env bash
# selftest-stop-behavior.sh — “提前停摆”机制锚点的静态守护（VC1 机器验收）
# [2026-12-03 task-stop-causes-20261203] What: 校验 next_step 三前缀常量、四个门脚本的
#   [next] 出口锚、入口 SKILL.md 的回合收尾纪律、sessionstart 旧句清除、selftest 注册表登记。
# Why: 这些锚是运行时行为的承载点；锚被回退（门只报 FAIL 无下一步 / 薄壳删掉收尾纪律 /
#   旧“勿自动执行”句回归 / 新 selftest 未登记）会让机制静默失效，且无运行时用例能发现。
# 负例（可判 FAIL）：任一 grep 锚缺失即 FAIL；C4 为反向断言——若 sessionstart 重新出现
#   「未经用户确认勿自动执行」则 FAIL；C5 若三条 registry 行缺任一条则 FAIL。
# 本脚本不写任何夹具文件（纯只读静态守护），无需 TMPDIR。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PLANCTL="$SCRIPT_DIR/planctl.py"
REGISTRY="$SCRIPT_DIR/selftest-registry.tsv"

PASS=0; FAIL=0
ok()   { printf 'PASS %s\n' "$1"; PASS=$((PASS+1)); }
bad()  { printf 'FAIL %s\n' "$1" >&2; FAIL=$((FAIL+1)); }
assert_file_contains() {
  local file="$1" needle="$2" label="$3"
  if [[ ! -f "$file" ]]; then bad "$label (file missing: $file)"; return; fi
  if grep -qF -- "$needle" "$file"; then ok "$label"; else bad "$label (missing '$needle' in $(basename "$file"))"; fi
}
assert_file_not_contains() {
  local file="$1" needle="$2" label="$3"
  if [[ ! -f "$file" ]]; then bad "$label (file missing: $file)"; return; fi
  if grep -qF -- "$needle" "$file"; then bad "$label (unexpected '$needle' in $(basename "$file"))"; else ok "$label"; fi
}

echo "=== selftest-stop-behavior ==="

# C1 planctl.py 三前缀常量（continue / terminal / ask）
# [2026-12-03 S43 mech-split] NEXT_STEP_*_PREFIX 随 recover/builtin 组迁至 lib/planctl_recovery.py，
#   主文件通过显式 import 接线。锚点检查接受定义位于 planctl.py 或 planctl_recovery.py。
RECOVERY_PY="$SCRIPT_DIR/lib/planctl_recovery.py"
assert_file_contains_any() {
  local needle="$1" label="$2"; shift 2
  local f
  for f in "$@"; do
    if [[ -f "$f" ]] && grep -qF -- "$needle" "$f"; then ok "$label"; return; fi
  done
  bad "$label (missing '$needle' in any of: $*)"
}
assert_file_contains_any 'NEXT_STEP_CONTINUE_PREFIX = "▶ 现在做' "C1 NEXT_STEP_CONTINUE_PREFIX 在位" "$PLANCTL" "$RECOVERY_PY"
assert_file_contains_any 'NEXT_STEP_TERMINAL_PREFIX = "✅ 终态' "C1 NEXT_STEP_TERMINAL_PREFIX 在位" "$PLANCTL" "$RECOVERY_PY"
assert_file_contains_any 'NEXT_STEP_ASK_PREFIX = "❓ 等待用户决策' "C1 NEXT_STEP_ASK_PREFIX 在位" "$PLANCTL" "$RECOVERY_PY"

# C2 四个门脚本的失败出口 [next] 锚（相位别名随脚本命名不同）
assert_file_contains "$SCRIPT_DIR/attest-plan.sh" '_tp_attest_next' "C2 attest-plan [next] 锚"
# [2026-12-07 task-satellite-migration-20261207] check-tier-consistency.sh 随分档域迁 workflow-model-tiers，
# C2 锚改指卫星实现（断言语义零改动）。
assert_file_contains "$SCRIPT_DIR/../../workflow-model-tiers/scripts/check-tier-consistency.sh" '_tp_tier_next' "C2 check-tier-consistency [next] 锚"
assert_file_contains "$SCRIPT_DIR/sync-todos.sh" '_st_next' "C2 sync-todos [next] 锚"
# [2026-12-03 S38/mech-split] _rsp_next 随 cc-hook-gates.sh 抽离到 lib/；锚点改查 lib（主文件 source 该 lib）
assert_file_contains "$SCRIPT_DIR/lib/cc-hook-gates.sh" '_rsp_next' "C2 check-complete [next] 锚"

# C3 入口 SKILL.md 含回合收尾纪律（Rule 125）[2026-12-13 task-real-deploy: 薄壳生成器退役，锚迁至 canonical SKILL.md]
assert_file_contains "$SKILL_ROOT/SKILL.md" '回合收尾纪律（Rule 125）' "C3 SKILL.md 收尾纪律锚"

# C4 sessionstart 已清除“未经用户确认勿自动执行”旧句（反向断言：出现即 FAIL）
assert_file_not_contains "$SCRIPT_DIR/zcode-sessionstart.sh" '未经用户确认勿自动执行' "C4 sessionstart 无旧劝阻句"

# C5 三新 selftest 已登记注册表（TSV 行以脚本名+tab 起始）
for name in selftest-next-step.sh selftest-selfheal.sh selftest-stop-behavior.sh; do
  if [[ -f "$REGISTRY" ]] && grep -qF -- "$name"$'\t' "$REGISTRY"; then
    ok "C5 registry 登记 $name"
  else
    bad "C5 registry 缺行 $name"
  fi
done
# C5b 注册表自守护：缺行/孤儿/重复/字段缺陷任一即 FAIL
REG_OUT="$(bash "$SCRIPT_DIR/selftest-registry.sh" 2>&1)"
REG_RC=$?
assert_rc() {
  local expect="$1" actual="$2" label="$3"
  if [[ "$actual" -eq "$expect" ]]; then ok "$label"; else bad "$label (expected rc=$expect got rc=$actual; out=$REG_OUT)"; fi
}
assert_rc 0 "$REG_RC" "C5b selftest-registry.sh 守护通过"

printf 'Total: %d PASS=%d FAIL=%d\n' "$PASS" "$PASS" "$FAIL"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
