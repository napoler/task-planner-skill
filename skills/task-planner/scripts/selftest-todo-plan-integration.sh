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
  "acceptance":{"status":"awaiting"},"isolation":{},"template_checks":[],
  "output_examples":[{"id":"EX1","example":"ok","template":"<STRING>","notes":"test fixture"}]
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

# T1: injects builtin steps for standard, mini, and l0-lite; l0-lite init accepted
# [2026-12-03 task-analysis-delegation-20261203] What: 三档内置步骤期望 20→21；Why: A1 内置步骤加入 builtin-steps.tsv，
#   仍用 assert_eq 精确比对注入数量，少一步或多一步都 FAIL（不删除断言、不放宽判据）。
P1="$TMPROOT/p1"; mk_plan "$P1" standard
n1="$(inject_builtin "$P1")"
assert_eq "$n1" "21" "T1 standard injects 21 builtin steps"
P1m="$TMPROOT/p1m"; mk_plan "$P1m" mini
nm="$(inject_builtin "$P1m")"
assert_eq "$nm" "21" "T1 mini also injects 21 builtin steps"
P1l="$TMPROOT/p1l"; mk_plan "$P1l" l0-lite
nl="$(inject_builtin "$P1l")"
assert_eq "$nl" "21" "T1 l0-lite injects 21 builtin steps"
# planctl init --tier l0-lite should be accepted
P1i="$TMPROOT/p1-init-l0lite"
mkdir -p "$P1i"
set +e
init_out="$(python3 "$PLANCTL" init --plan-dir "$P1i" --task-id "init-l0lite" --tier l0-lite 2>&1)"; init_rc=$?
set -e
assert_rc 0 "$init_rc" "T1 planctl init --tier l0-lite accepted"
if [[ -f "$P1i/plan-state.json" ]] && grep -q '"plan_tier"[[:space:]]*:[[:space:]]*"l0-lite"' "$P1i/plan-state.json"; then
  ok "T1 init l0-lite plan-state has plan_tier=l0-lite"
else
  bad "T1 init l0-lite plan-state missing plan_tier=l0-lite"
fi

# T2: render includes builtin section and per-phase reminder
render_plan "$P1"
tp="$(cat "$P1/task_plan.md")"
assert_contains "$tp" "## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）" "T2 render has builtin heading"
assert_contains "$tp" "开工前回顾" "T2 render has review step"
assert_contains "$tp" "B19F" "T2 render has B19F"
assert_contains "$tp" "Phase必选步骤" "T2 render has per-phase reminder"

# T2b: real planctl render emits template_type/ref/plan_tier/execution_lane as line-start meta
P1r="$TMPROOT/p1-render"
mkdir -p "$P1r"
cat > "$P1r/plan-state.json" <<'JSON'
{
  "schema_version": 2,
  "task_id": "p1-render",
  "plan_tier": "l0-lite",
  "execution_lane": "L0",
  "template_type": "l0-lite",
  "template_ref": "templates/variant/l0-lite-type.md",
  "requirements": [{"id":"R1","type":"must","text":"测试","vc":["VC1"]}],
  "goals": [{"id":"G1","text":"目标","evidence":"","tags":[]}],
  "phases": [{"id":"P1","status":"pending","s_units":[],"v_checks":["VC1"],"name":"阶段1","started":"","tags":[]}],
  "vcs": [{"id":"VC1","criterion":"ok","command":"echo ok","evidence":"e","status":"pending"}],
  "decisions":[],"actions":[],"errors":[],"findings":[],"test_results":[],
  "acceptance":{"status":"awaiting"},"isolation":{},"template_checks":[],
  "output_examples":[{"id":"EX1","example":"ok","notes":"test fixture"}]
}
JSON
python3 "$PLANCTL" render --plan-dir "$P1r" >/dev/null
tpr="$(cat "$P1r/task_plan.md")"
assert_contains "$tpr" $'template_type: l0-lite\n' "T2b render meta has template_type line"
assert_contains "$tpr" $'template_ref: templates/variant/l0-lite-type.md\n' "T2b render meta has template_ref line"
assert_contains "$tpr" $'plan_tier: l0-lite\n' "T2b render meta has plan_tier line"
assert_contains "$tpr" $'execution_lane: L0\n' "T2b render meta has execution_lane line"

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

# T6b: phase check negative/positive — without --phase and no "开工前回顾" action -> rc=1
P6b="$TMPROOT/p6b"; mk_plan "$P6b" standard; inject_builtin "$P6b" >/dev/null
set +e
ph_neg="$(bash "$SYNC" --check phase "$P6b" 2>&1)"; ph_neg_rc=$?
set -e
assert_rc 1 "$ph_neg_rc" "T6b phase check without --phase and missing review action rc=1"
assert_contains "$ph_neg" "R1" "T6b phase check reports R1 missing"
# positive: with --phase P1 and action text starts with "开工前回顾", R1 must not be missing
PYTHONPATH="$SCRIPT_DIR" python3 - "$P6b" "$PLANCTL" <<'PY'
import json, subprocess, sys
from pathlib import Path
plan = Path(sys.argv[1]); planctl = sys.argv[2]
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
doc.setdefault('actions', []).append({"phase":"P1","text":"开工前回顾：本Phase服务专档#R1原话","at":"2026-01-01T00:00:00+08:00"})
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
set +e
ph_pos="$(bash "$SYNC" --check phase "$P6b" --phase P1 2>&1)"; ph_pos_rc=$?
set -e
assert_not_contains "$ph_pos" "R1: phase P1 缺 R1" "T6b phase check with review action does not report R1 missing"
# rc may still be 1 due other missing phase evidence; only R1 absence is asserted here.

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

# T9: legacy plan without S0 fails closed (no legacy SKIP/fallback)
P9="$TMPROOT/plans-legacy"; mkdir -p "$P9/legacy"
mk_plan "$P9/legacy" standard
set +e
sync_legacy="$(bash "$SYNC" --json "$P9" 2>&1)"; sync_legacy_rc=$?
set -e
assert_rc 2 "$sync_legacy_rc" "T9 sync-todos --json without S0 rc=2"
assert_contains "$sync_legacy" "builtin_steps_missing" "T9 sync-todos --json reports builtin_steps_missing"
set +e
lock_legacy="$(bash "$SYNC" --check lock "$P9/legacy" 2>&1)"; lock_legacy_rc=$?
set -e
assert_rc 2 "$lock_legacy_rc" "T9 sync-todos --check lock without S0 rc=2"
assert_contains "$lock_legacy" "S0" "T9 lock check reports missing S0"
# attest/check-complete on plan-state without S0 should refuse, not SKIP
P9a="$TMPROOT/p9a"; mk_plan "$P9a" standard
set +e
att9_out="$(bash "$ATTEST" "$P9a/task_plan.md" 2>&1)"; att9_rc=$?
set -e
if [[ $att9_rc -ne 0 ]] && ! printf '%s' "$att9_out" | grep -q "SKIP (存量计划无内置步骤)"; then
  ok "T9 attest refuses plan-state without S0 (no legacy SKIP)"
else
  bad "T9 attest should refuse plan-state without S0 without legacy SKIP (rc=$att9_rc)"
fi
if printf '%s' "$att9_out" | grep -qi 'builtin-step-gate\|builtin_steps\|S0'; then
  ok "T9 attest reports builtin-step-gate"
else
  bad "T9 attest reports builtin-step-gate (missing builtin gate marker)"
fi
P9c="$TMPROOT/p9c"; mk_plan "$P9c" standard
set +e
cc9_out="$(bash "$CHECK_COMPLETE" "$P9c/task_plan.md" 2>&1)"; cc9_rc=$?
set -e
if [[ $cc9_rc -ne 0 ]] && ! printf '%s' "$cc9_out" | grep -q "SKIP (存量计划无内置步骤)"; then
  ok "T9 check-complete refuses plan-state without S0 (no legacy SKIP)"
else
  bad "T9 check-complete should refuse plan-state without S0 without legacy SKIP (rc=$cc9_rc)"
fi
assert_contains "$cc9_out" "BUILTIN-STEP-GATE" "T9 check-complete reports BUILTIN-STEP-GATE"

# T10: B14 regex — [rootcause-followup:N/A] should pass; missing marker should fail
P10="$TMPROOT/p10"; mk_plan "$P10" standard; inject_builtin "$P10" >/dev/null
cat > "$P10/findings.md" <<'MD'
# findings
[rootcause-followup:N/A] 无根因跟进
MD
b14_pos="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P10" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st['B14'][0])
PY
)"
assert_eq "$b14_pos" "True" "T10 B14 [rootcause-followup:N/A] => True"
rm -f "$P10/findings.md"
echo "# findings" > "$P10/findings.md"
b14_neg="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P10" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st['B14'][0])
PY
)"
assert_eq "$b14_neg" "False" "T10 B14 missing marker => False"

# T11: B6 SP/OS actual activation evidence
# Positive: [sp-activate:brainstorming] artifact=<path> or [os-activate:openspec-propose] artifact=<path>
P11="$TMPROOT/p11"; mk_plan "$P11" standard; inject_builtin "$P11" >/dev/null
PYTHONPATH="$SCRIPT_DIR" python3 - "$P11" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1])
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
doc.setdefault('actions', []).append({
  "phase":"P1","at":"2026-01-01T00:00:00+08:00",
  "text":"[sp-activate:brainstorming] artifact=plans/p1/findings.md"
})
# satisfy other lock evidence minimally so B6 is the isolated concern? not required; we only assert B6 not missing.
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
set +e
b6_pos_lock="$(bash "$SYNC" --check lock "$P11" 2>&1)"; b6_pos_lock_rc=$?
set -e
assert_not_contains "$b6_pos_lock" "B6:" "T11 B6 positive lock check does not report B6 missing"
b6_pos_ev="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P11" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B6', (False,'missing'))[0])
PY
)"
assert_eq "$b6_pos_ev" "True" "T11 B6 _builtin_evidence_status True with sp-activate marker"

# B6 os-activate positive
P11b="$TMPROOT/p11b"; mk_plan "$P11b" standard; inject_builtin "$P11b" >/dev/null
PYTHONPATH="$SCRIPT_DIR" python3 - "$P11b" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1])
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
doc.setdefault('decisions', []).append({
  "at":"2026-01-01T00:00:00+08:00",
  "text":"[os-activate:openspec-propose] artifact=openspec/changes/x/proposal.md"
})
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
set +e
b6_posb_lock="$(bash "$SYNC" --check lock "$P11b" 2>&1)"; b6_posb_lock_rc=$?
set -e
assert_not_contains "$b6_posb_lock" "B6:" "T11 B6 positive lock check accepts os-activate marker"

# [2026-12-05 task-b6-plan-mode-channel] B6 plan-mode 设计通道正例（通用注册表消费）
P11pm="$TMPROOT/p11pm"; mk_plan "$P11pm" standard; inject_builtin "$P11pm" >/dev/null
PYTHONPATH="$SCRIPT_DIR" python3 - "$P11pm" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1])
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
doc.setdefault('decisions', []).append({
  "at":"2026-01-01T00:00:00+08:00",
  "text":"[plan-mode:approved] artifact=plans/p11pm/approved-plan.md"
})
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
set +e
b6_pm_lock="$(bash "$SYNC" --check lock "$P11pm" 2>&1)"; b6_pm_lock_rc=$?
set -e
assert_not_contains "$b6_pm_lock" "B6:" "T11 B6 positive lock check accepts plan-mode design channel"
b6_pm_ev="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P11pm" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B6', (False,'missing'))[0])
PY
)"
assert_eq "$b6_pm_ev" "True" "T11 B6 _builtin_evidence_status True with plan-mode marker"

# [plan-mode:ExitPlanMode] token 亦须通过（开放步骤 token，不写死具体设计方法）
P11pm2="$TMPROOT/p11pm2"; mk_plan "$P11pm2" standard; inject_builtin "$P11pm2" >/dev/null
PYTHONPATH="$SCRIPT_DIR" python3 - "$P11pm2" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1])
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
doc.setdefault('actions', []).append({
  "phase":"P1","at":"2026-01-01T00:00:00+08:00",
  "text":"[plan-mode:ExitPlanMode] artifact=plans/p11pm2/approved-plan.md"
})
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
b6_pm2_ev="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P11pm2" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B6', (False,'missing'))[0])
PY
)"
assert_eq "$b6_pm2_ev" "True" "T11 B6 accepts plan-mode:ExitPlanMode token"

# 反造假保留：plan-mode 裸标记无 artifact 不得通过
P11pmneg="$TMPROOT/p11pmneg"; mk_plan "$P11pmneg" standard; inject_builtin "$P11pmneg" >/dev/null
PYTHONPATH="$SCRIPT_DIR" python3 - "$P11pmneg" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1])
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
doc.setdefault('decisions', []).append({
  "at":"2026-01-01T00:00:00+08:00",
  "text":"[plan-mode:approved] 仅声明用了计划模式，未登记产物"
})
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
b6_pmneg_ev="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P11pmneg" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B6', (False,'missing'))[0])
PY
)"
assert_eq "$b6_pmneg_ev" "False" "T11 B6 rejects bare plan-mode marker without artifact"

# B6 negative: only engine detection text, no activation marker
P11n="$TMPROOT/p11n"; mk_plan "$P11n" standard; inject_builtin "$P11n" >/dev/null
PYTHONPATH="$SCRIPT_DIR" python3 - "$P11n" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1])
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
doc.setdefault('decisions', []).append({
  "at":"2026-01-01T00:00:00+08:00",
  "text":"引擎检测: Superpowers/OpenSpec 已考虑"
})
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
set +e
b6_neg_lock="$(bash "$SYNC" --check lock "$P11n" 2>&1)"; b6_neg_lock_rc=$?
set -e
assert_rc 1 "$b6_neg_lock_rc" "T11 B6 negative lock check rc=1"
assert_contains "$b6_neg_lock" "B6" "T11 B6 negative lock check reports B6 missing"
b6_neg_ev="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P11n" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B6', (False,'missing'))[0])
PY
)"
assert_eq "$b6_neg_ev" "False" "T11 B6 _builtin_evidence_status False without activation marker"

# T12: B12 SP/OS receipt evidence
# Positive: [sp-os-receipt] brainstorming -> <artifact> or openspec-propose -> <artifact>
P12="$TMPROOT/p12"; mk_plan "$P12" standard; inject_builtin "$P12" >/dev/null
cat > "$P12/findings.md" <<'MD'
# findings
[sp-os-receipt] brainstorming -> plans/p12/brainstorm.md
MD
b12_pos="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P12" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B12', (False,'missing'))[0])
PY
)"
assert_eq "$b12_pos" "True" "T12 B12 positive with brainstorming receipt artifact"

P12b="$TMPROOT/p12b"; mk_plan "$P12b" standard; inject_builtin "$P12b" >/dev/null
cat > "$P12b/findings.md" <<'MD'
# findings
[sp-os-receipt] openspec-propose -> openspec/changes/x/proposal.md
MD
b12_posb="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P12b" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B12', (False,'missing'))[0])
PY
)"
assert_eq "$b12_posb" "True" "T12 B12 positive with openspec-propose receipt artifact"

# Negative: bare [sp-os-receipt] or SP/OS:N/A should not pass
P12n="$TMPROOT/p12n"; mk_plan "$P12n" standard; inject_builtin "$P12n" >/dev/null
cat > "$P12n/findings.md" <<'MD'
# findings
[sp-os-receipt]
MD
b12_neg="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P12n" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B12', (False,'missing'))[0])
PY
)"
assert_eq "$b12_neg" "False" "T12 B12 negative bare [sp-os-receipt]"

P12n2="$TMPROOT/p12n2"; mk_plan "$P12n2" standard; inject_builtin "$P12n2" >/dev/null
cat > "$P12n2/findings.md" <<'MD'
# findings
SP/OS:N/A
MD
b12_neg2="$(PYTHONPATH="$SCRIPT_DIR" python3 - "$P12n2" "$SCRIPT_DIR" <<'PY'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
st = planctl._builtin_evidence_status(doc, plan, 'P1')
print(st.get('B12', (False,'missing'))[0])
PY
)"
assert_eq "$b12_neg2" "False" "T12 B12 negative SP/OS:N/A"

echo ""
echo "=== RESULT: PASS=$PASS FAIL=$FAIL ==="
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
