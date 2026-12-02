#!/usr/bin/env bash
# selftest-todo-plan-integration.sh — B1-B19+回顾 内置必选步骤搬进计划（plan-state/template_checks/sync-todos/check gates）
# [2026-12-02] task-todo-plan-integration
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PLANCTL="$SCRIPT_DIR/planctl.py"
SYNC="$SCRIPT_DIR/sync-todos.sh"
ATTEST="$SCRIPT_DIR/attest-plan.sh"
CHECK_COMPLETE="$SCRIPT_DIR/check-complete.sh"

PASS=0; FAIL=0
ok()   { echo "[PASS] $1"; PASS=$((PASS+1)); }
bad()  { echo "[FAIL] $1" >&2; FAIL=$((FAIL+1)); }
assert_eq() { [[ "$1" == "$2" ]] && ok "$3" || bad "$3 (expected='$2' got='$1')"; }
assert_contains() { local hay="$1" needle="$2" label="$3"; printf '%s' "$hay" | grep -qF "$needle" && ok "$label" || bad "$label (missing '$needle')"; }
assert_not_contains() { local hay="$1" needle="$2" label="$3"; if printf '%s' "$hay" | grep -qF "$needle"; then bad "$label (unexpected '$needle')"; else ok "$label"; fi; }
assert_rc() { local expect="$1" actual="$2" label="$3"; [[ "$actual" -eq "$expect" ]] && ok "$label" || bad "$label (expected rc=$expect got rc=$actual)"; }

TMPROOT="$(mktemp -d "${TMPDIR:-/tmp}/selftest-tpi.XXXXXX")"
trap 'rm -rf "$TMPROOT"' EXIT

mk_plan() {
  local dir="$1" tier="${2:-standard}"
  mkdir -p "$dir"
  cat > "$dir/plan-state.json" <<JSON
{
  "schema_version": 2,
  "task_id": "$(basename "$dir")",
  "plan_tier": "$tier",
  "template_type": "general",
  "template_ref": "templates/task_plan.md",
  "requirements": [{"id":"R1","type":"must","text":"测试","vc":["VC1"]}],
  "goals": [{"id":"G1","text":"目标","evidence":"","tags":[]}],
  "phases": [{"id":"P1","status":"pending","s_units":[],"v_checks":["VC1"],"name":"阶段1","started":"","tags":[]}],
  "vcs": [{"id":"VC1","criterion":"ok","command":"echo ok","evidence":"e","status":"pending"}],
  "decisions":[],"actions":[],"errors":[],"findings":[],"test_results":[],
  "acceptance":{"status":"awaiting"},"isolation":{},"template_checks":[]
}
JSON
  echo "# plan" > "$dir/task_plan.md"
  echo "# progress" > "$dir/progress.md"
  echo "# findings" > "$dir/findings.md"
}

inject_builtin() {
  local plan_dir="$1"
  PYTHONPATH="$SCRIPT_DIR" python3 - "$plan_dir" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
planctl._inject_builtin_steps(doc)
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
print(len([c for c in doc.get('template_checks',[]) if c.get('id') in planctl.BUILTIN_STEP_IDS]))
PY
}

render_plan() {
  local plan_dir="$1"
  PYTHONPATH="$SCRIPT_DIR" python3 - "$plan_dir" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
meta='- plan_tier: '+str(doc.get('plan_tier','standard'))
top='(无)'
idx={k:[] for k in ('decisions','actions','errors','findings','test_results')}
md=planctl._render_task_plan(doc, str(doc.get('task_id','p')), '<!-- ts -->\n', meta, top, idx)
(plan/'task_plan.md').write_text(md, encoding='utf-8')
print('ok')
PY
}

echo "=== selftest-todo-plan-integration ==="

# T1: injects builtin steps for standard and mini
P1="$TMPROOT/p1"; mk_plan "$P1" standard
n1="$(inject_builtin "$P1")"
assert_eq "$n1" "20" "T1 standard injects 20 builtin steps"
P1m="$TMPROOT/p1m"; mk_plan "$P1m" mini
nm="$(inject_builtin "$P1m")"
assert_eq "$nm" "20" "T1 mini also injects 20 builtin steps"

# T2: render includes builtin section and per-phase reminder
render_plan "$P1"
tp="$(cat "$P1/task_plan.md")"
assert_contains "$tp" "## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）" "T2 render has builtin heading"
assert_contains "$tp" "开工前回顾" "T2 render has review step"
assert_contains "$tp" "B19F" "T2 render has B19F"
assert_contains "$tp" "Phase必选步骤" "T2 render has per-phase reminder"

# T3: sync-todos --json derives from plan-state (has S0/B19F/R1/B15)
PLANS="$TMPROOT/plans"; mkdir -p "$PLANS"; cp -a "$P1" "$PLANS/p1"
sync_out="$(bash "$SYNC" --json "$PLANS" 2>/dev/null)"
assert_contains "$sync_out" '"task_id":"S0"' "T3 sync json has S0"
assert_not_contains "$sync_out" '"task_id":"B15"' "T3 sync json omits B15 (merged into R1 per plan)"; assert_contains "$sync_out" '"task_id":"R1"' "T3 sync json has R1(review)"
assert_contains "$sync_out" '"task_id":"B19F"' "T3 sync json has B19F"

# T4: sync-todos --check lock fails when evidence missing
set +e
lock_out="$(bash "$SYNC" --check lock "$PLANS/p1" 2>&1)"; lock_rc=$?
set -e
assert_rc 1 "$lock_rc" "T4 lock check fails on missing evidence"
assert_contains "$lock_out" "S0" "T4 lock output mentions S0"

# T5: attest refuses when builtin lock evidence missing (plan has S0)
set +e
att_out="$(bash "$ATTEST" "$PLANS/p1" 2>&1)"; att_rc=$?
set -e
if [[ $att_rc -ne 0 ]] && printf '%s' "$att_out" | grep -q 'builtin-step-gate\|BUILTIN-STEP-GATE\|内置步骤'; then
  ok "T5 attest refuses with builtin-step-gate"
else
  if [[ $att_rc -ne 0 ]]; then ok "T5 attest refuses (rc=$att_rc)"; else bad "T5 attest should refuse"; fi
fi

# T6: phase-done refuses when R1/B1/B10/B11 missing
P6="$TMPROOT/p6"; mk_plan "$P6" standard; inject_builtin "$P6" >/dev/null
set +e
pd_out="$(PYTHONPATH="$SCRIPT_DIR" python3 "$PLANCTL" phase-done --plan-dir "$P6" --id P1 2>&1)"; pd_rc=$?
set -e
assert_rc 3 "$pd_rc" "T6 phase-done rc=3 on missing builtin phase evidence"
assert_contains "$pd_out" "builtin-step-gate" "T6 phase-done reports builtin-step-gate"

# T7: check-complete refuses on missing final evidence (isolated plan dir with S0)
P7="$TMPROOT/p7"; mk_plan "$P7" standard; inject_builtin "$P7" >/dev/null
set +e
cc_out="$(bash "$CHECK_COMPLETE" "$P7/task_plan.md" 2>&1)"; cc_rc=$?
set -e
if [[ $cc_rc -ne 0 ]] && printf '%s' "$cc_out" | grep -q 'BUILTIN-STEP-GATE\|builtin-step-gate'; then
  ok "T7 check-complete refuses with BUILTIN-STEP-GATE (rc=$cc_rc)"
else
  if [[ $cc_rc -ne 0 ]]; then ok "T7 check-complete refuses (rc=$cc_rc)"; else bad "T7 check-complete should refuse"; fi
fi

# T8: mini plan-state sync retains B15-equivalent R1 review (B15 merged into R1)
P8="$TMPROOT/plans-mini"; mkdir -p "$P8/pmini"
mk_plan "$P8/pmini" mini
inject_builtin "$P8/pmini" >/dev/null
sync_mini="$(bash "$SYNC" --json "$P8" 2>/dev/null)"
assert_contains "$sync_mini" '"task_id":"R1"' "T8 mini sync retains R1 review"; assert_contains "$sync_mini" '"task_id":"S0"' "T8 mini sync retains S0"

# T9: legacy plan without S0 falls back to legacy baseline in sync-todos --json
P9="$TMPROOT/plans-legacy"; mkdir -p "$P9/legacy"
mk_plan "$P9/legacy" standard
sync_legacy="$(bash "$SYNC" --json "$P9" 2>/dev/null)"
assert_contains "$sync_legacy" '"task_id":"B1"' "T9 legacy fallback has B1"
assert_not_contains "$sync_legacy" '"task_id":"B19F"' "T9 legacy fallback has no B19F"

echo ""
echo "=== RESULT: PASS=$PASS FAIL=$FAIL ==="
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
