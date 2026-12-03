#!/usr/bin/env bash
# selftest-next-step.sh — next_step 自动派生的运行时回归（VC3/VC4 机器验收）
# [2026-12-03 task-stop-causes-20261203] What: 以 $TMPDIR 内的 standard 夹具验证
#   「▶ 现在做（可执行命令）→ 刷新 → ❓ 等用户 → ✅ 终态」四态、render 置顶、recover 带出。
# Why: 判例 sess_9c5898ff——原行为 next_step 只能手工 set，回合以“接下来我……”文字收尾，
#       模型把宣布下一步当作交付物而提前停摆；派生值必须带命令且不 stale。
# 负例（可判 FAIL）：若 S0 勾选后 next_step 不刷新，A7 的 after 仍含 S0 → FAIL；
#   若 blocking 决策/终态分支失效，A3/A2 前缀不符 → FAIL；若 render 未把下一步放在前 14 行 → FAIL。
# A6「计划模式占位：无」= 下一步串不得出现占位符，见 A6 断言。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PLANCTL="$SCRIPT_DIR/planctl.py"

PASS=0; FAIL=0
ok()   { printf 'PASS %s\n' "$1"; PASS=$((PASS+1)); }
bad()  { printf 'FAIL %s\n' "$1" >&2; FAIL=$((FAIL+1)); }
assert_contains() {
  local hay="$1" needle="$2" label="$3"
  if printf '%s' "$hay" | grep -qF "$needle"; then ok "$label"; else bad "$label (missing '$needle')"; fi
}
assert_not_contains() {
  local hay="$1" needle="$2" label="$3"
  if printf '%s' "$hay" | grep -qF "$needle"; then bad "$label (unexpected '$needle')"; else ok "$label"; fi
}
assert_rc() {
  local expect="$1" actual="$2" label="$3"
  if [[ "$actual" -eq "$expect" ]]; then ok "$label"; else bad "$label (expected rc=$expect got rc=$actual)"; fi
}

TMPROOT="$(mktemp -d "${TMPDIR:-/tmp}/tp-next-fixture.XXXXXX")"
trap 'rm -rf "$TMPROOT"' EXIT
FIX="$TMPROOT/tp-next-fixture"
mkdir -p "$FIX"

echo "=== selftest-next-step ==="

python3 "$PLANCTL" init --plan-dir "$FIX" --task-id TP-NEXT --tier standard --lane L0 >/dev/null 2>&1
assert_rc 0 "$?" "A0 planctl init fixture"
# 填充 1 条 requirement/goal/vc/phase（type 合法值=目标/手段，实测 schema 拒绝 must）
python3 "$PLANCTL" add --plan-dir "$FIX" --section requirements --json '{"id":"R-T","type":"目标","text":"测试需求原文"}' >/dev/null 2>&1
assert_rc 0 "$?" "A0 add requirement"
python3 "$PLANCTL" add --plan-dir "$FIX" --section goals --json '{"id":"G1","text":"测试目标","tags":[]}' >/dev/null 2>&1
assert_rc 0 "$?" "A0 add goal"
python3 "$PLANCTL" add --plan-dir "$FIX" --section vcs --json '{"id":"VC1","criterion":"测试判据","command":"echo ok"}' >/dev/null 2>&1
assert_rc 0 "$?" "A0 add vc"
python3 "$PLANCTL" add --plan-dir "$FIX" --section phases --json '{"id":"P1","name":"阶段1","status":"pending","v_checks":["VC1"]}' >/dev/null 2>&1
assert_rc 0 "$?" "A0 add phase"

# 只取 Next Step 行断言：recover 还会内联技能正文，全文 grep 会把正文里的“现在做”误当派生值。
recover_next_line() {
  python3 "$PLANCTL" recover --plan-dir "$FIX" --fields next_step 2>&1 \
    | grep -m1 '^Next Step: ' || true
}

# A1 未 attest 前过门：下一步必须是 ▶ 现在做 + 可执行 planctl 命令
R1="$(python3 "$PLANCTL" recover --plan-dir "$FIX" --fields next_step 2>&1)"
N1="$(recover_next_line)"
assert_contains "$N1" "▶ 现在做" "A1 next_step 前缀=现在做"
assert_contains "$N1" "planctl" "A1 next_step 带可执行 planctl 命令"

# A4 置顶：材料要求“第 14 行内含 ▶ 现在做”；当前 render 实落第 11 行，
# 故按「前 14 行内」判定（若被移出置顶区即 FAIL，保留判别力）。
python3 "$PLANCTL" render --plan-dir "$FIX" >/dev/null 2>&1
assert_rc 0 "$?" "A4 planctl render"
if head -n 14 "$FIX/task_plan.md" | grep -qF '▶ 现在做'; then
  ok "A4 render 前 14 行内置顶下一步"
else
  bad "A4 render 前 14 行内缺少下一步"
fi
A4_LINE="$(grep -n -m1 '▶ 现在做' "$FIX/task_plan.md" | cut -d: -f1)"
printf 'INFO A4 实际行号=%s\n' "${A4_LINE:-none}"

# A5 recover 带出：Next Step: 行存在且含 ▶
assert_contains "$R1" "Next Step: " "A5 recover 输出含 Next Step 字段"
assert_contains "$N1" "▶" "A5 recover 下一步带执行锚"

# A7 刷新：勾选 S0 后下一步必须换掉 S0（未勾选前含 S0 = 负例对照）
N_BEFORE="$(recover_next_line)"
assert_contains "$N_BEFORE" "S0" "A7-before next_step 指向 S0（负例对照）"
python3 "$PLANCTL" set --plan-dir "$FIX" --section template_checks --id S0 --field checked --value true >/dev/null 2>&1
assert_rc 0 "$?" "A7 set S0 checked"
N_AFTER="$(recover_next_line)"
assert_not_contains "$N_AFTER" "S0" "A7-after next_step 不再含 S0"
assert_contains "$N_AFTER" "▶ 现在做" "A7-after 仍是可执行的下一步"

# A6 计划模式占位：无——派生串不得残留占位文本
assert_not_contains "$N_AFTER" "计划模式占位" "A6 下一步无占位符"

# A3 等用户：blocking 未确认决策优先，终态前缀不得串入
python3 "$PLANCTL" add --plan-dir "$FIX" --section decisions --json '{"id":"D-X","decision":"测试等待","blocking":true}' >/dev/null 2>&1
assert_rc 0 "$?" "A3 add blocking decision"
N_ASK="$(recover_next_line)"
assert_contains "$N_ASK" "❓ 等待用户决策" "A3 等用户决策前缀"
assert_not_contains "$N_ASK" "▶ 现在做" "A3 等用户优先于继续做（判别性）"

# A2 终态：outcome.result=COMPLETE 覆盖等用户分支（set 支持顶层对象字段，实测）
# [2026-12-03 缺陷2 适配] outcome=COMPLETE 现绑定收尾检查（planctl _completion_gate）；本自测
#   测的是 next_step 派生而非收尾门，夹具用 --force-unverified 写入（留痕 verified.forced，语义不变）。
python3 "$PLANCTL" set --plan-dir "$FIX" --field outcome --value '{"result":"COMPLETE"}' --force-unverified >/dev/null 2>&1
assert_rc 0 "$?" "A2 set outcome.result=COMPLETE"
N_TERM="$(recover_next_line)"
assert_contains "$N_TERM" "✅ 终态 COMPLETE" "A2 终态前缀"
assert_not_contains "$N_TERM" "❓ 等待用户决策" "A2 终态优先于等用户（判别性）"

printf 'Total: %d PASS=%d FAIL=%d\n' "$PASS" "$PASS" "$FAIL"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
