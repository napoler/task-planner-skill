#!/usr/bin/env bash
# selftest-selfheal.sh — 门失败后的自愈回归（VC5 机器验收）
# [2026-12-03 task-stop-causes-20261203] What: 两个夹具验证「缺内置步骤→migrate-builtin」
#   与「tier 半升级→repair-tier」的幂等修复，以及 phase-done --auto-sidecar 补 B10/B11。
# Why: 判例专档 #1 —— 存量/半升级计划在门失败后如果只报“缺证据”，代理会反复格式打转并停摆；
#   自愈命令必须给出可重入的下一步，修复后门判定要随之改变。
# 负例（可判 FAIL）：首遍 migrate 若 migrated=[] 或第二遍仍非空 → B1 FAIL（幂等失效）；
#   repair 后 check-tier-consistency 仍 rc≠0 → B4 FAIL；带 --auto-sidecar 仍报
#   builtin-step-gate B10/B11 → B5 FAIL（自愈未生效）。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLANCTL="$SCRIPT_DIR/planctl.py"
SYNC="$SCRIPT_DIR/sync-todos.sh"
TIER_CHECK="$SCRIPT_DIR/check-tier-consistency.sh"
GIT_BASELINE="$SCRIPT_DIR/git-baseline.sh"

PASS=0; FAIL=0
ok()   { printf 'PASS %s\n' "$1"; PASS=$((PASS+1)); }
bad()  { printf 'FAIL %s\n' "$1" >&2; FAIL=$((FAIL+1)); }
assert_contains() {
  local hay="$1" needle="$2" label="$3"
  # [2026-12-03] --auto-sidecar 这类以 -- 开头的 needle 必须经 -- 终止 grep 选项解析，否则误报 missing
  if printf '%s' "$hay" | grep -qF -- "$needle"; then ok "$label"; else bad "$label (missing '$needle')"; fi
}
assert_not_contains() {
  local hay="$1" needle="$2" label="$3"
  if printf '%s' "$hay" | grep -qF -- "$needle"; then bad "$label (unexpected '$needle')"; else ok "$label"; fi
}
assert_rc() {
  local expect="$1" actual="$2" label="$3"
  if [[ "$actual" -eq "$expect" ]]; then ok "$label"; else bad "$label (expected rc=$expect got rc=$actual)"; fi
}
count_missing_items() { printf '%s\n' "$1" | grep -c '^ - ' || true; }

TMPROOT="$(mktemp -d "${TMPDIR:-/tmp}/tp-selfheal.XXXXXX")"
trap 'rm -rf "$TMPROOT"' EXIT

echo "=== selftest-selfheal ==="

# ── 夹具 1：legacy（init standard 后删掉 template_checks 模拟存量计划）──────────
LEGACY="$TMPROOT/legacy"
mkdir -p "$LEGACY"
python3 "$PLANCTL" init --plan-dir "$LEGACY" --task-id TP-LEGACY --tier standard >/dev/null 2>&1
assert_rc 0 "$?" "B0 legacy fixture init"
python3 - "$LEGACY" <<'PY'
# What: 从 plan-state.json 删除 template_checks 段，模拟 builtin_steps 机制落地前的存量计划。
# Why: 门失败必须迁移补种而非 SKIP；删除权威源字段才能让 migrate-builtin 有真实缺口。
import json, sys
from pathlib import Path
state = Path(sys.argv[1]) / 'plan-state.json'
doc = json.loads(state.read_text(encoding='utf-8'))
doc.pop('template_checks', None)
state.write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
PY
assert_rc 0 "$?" "B0 legacy fixture strip template_checks"

LOCK_BEFORE="$(bash "$SYNC" --check lock "$LEGACY" 2>&1)"
assert_rc 2 "$?" "B2-before lock 报结构级缺 S0 而拒重建"
assert_contains "$LOCK_BEFORE" "缺少 section=builtin_steps/S0" "B2-before 结构性缺项可见"

M1="$(python3 "$PLANCTL" migrate-builtin --plan-dir "$LEGACY" 2>&1)"
assert_rc 0 "$?" "B1 migrate 第1遍 rc=0"
assert_contains "$M1" '"migrated": [' "B1 migrate 第1遍 migrated 数组存在"
assert_contains "$M1" '"S0"' "B1 migrate 第1遍 migrated 含 S0"
M2="$(python3 "$PLANCTL" migrate-builtin --plan-dir "$LEGACY" 2>&1)"
assert_rc 0 "$?" "B1 migrate 第2遍 rc=0"
assert_contains "$M2" '"migrated": []' "B1 migrate 第2遍 migrated=[]（幂等）"

LOCK_AFTER="$(bash "$SYNC" --check lock "$LEGACY" 2>&1)"
assert_not_contains "$LOCK_AFTER" "缺少 section=builtin_steps/S0" "B2-after 不再要求重建计划"
N_BEFORE="$(count_missing_items "$LOCK_AFTER")"
if [[ "$N_BEFORE" -gt 0 ]]; then ok "B2-after 剩余证据项可枚举（n=$N_BEFORE）"; else bad "B2-after 未列出任何待补项"; fi
python3 "$PLANCTL" set --plan-dir "$LEGACY" --section template_checks --id S0 --field checked --value true >/dev/null 2>&1
assert_rc 0 "$?" "B2 set S0 checked"
LOCK_FIXED="$(bash "$SYNC" --check lock "$LEGACY" 2>&1)"
N_AFTER="$(count_missing_items "$LOCK_FIXED")"
if [[ "$N_AFTER" -lt "$N_BEFORE" ]]; then ok "B2 FAIL 项减少（$N_BEFORE→$N_AFTER）"; else bad "B2 FAIL 项未减少（$N_BEFORE→$N_AFTER）"; fi
assert_not_contains "$LOCK_FIXED" ' - S0:' "B2-after 无 S0 缺项（不要求全 PASS）"

# ── 夹具 2：tier（init l0-lite 后改 plan_tier=standard 模拟半升级错配）────────
TIER="$TMPROOT/tier"
mkdir -p "$TIER"
python3 "$PLANCTL" init --plan-dir "$TIER" --task-id TP-TIER --tier l0-lite >/dev/null 2>&1
assert_rc 0 "$?" "B3 tier fixture init"
python3 "$PLANCTL" set --plan-dir "$TIER" --field plan_tier --value standard >/dev/null 2>&1
assert_rc 0 "$?" "B3 模拟半升级 plan_tier=standard"
python3 "$PLANCTL" render --plan-dir "$TIER" >/dev/null 2>&1
TIER_NEG="$(bash "$TIER_CHECK" "$TIER" 2>&1)"
TIER_NEG_RC=$?
assert_rc 1 "$TIER_NEG_RC" "B3-before 反向错配被检出（负例对照）"
assert_contains "$TIER_NEG" "反向错配" "B3-before 报 tier_upgrade_incomplete"

R1="$(python3 "$PLANCTL" repair-tier --plan-dir "$TIER" 2>&1)"
assert_rc 0 "$?" "B3 repair-tier 第1遍 rc=0"
assert_contains "$R1" '"repaired"' "B3 repair-tier 第1遍 repaired 非空"
assert_contains "$R1" '"general"' "B3 template_type 对齐为 general"
R2="$(python3 "$PLANCTL" repair-tier --plan-dir "$TIER" 2>&1)"
assert_rc 0 "$?" "B3 repair-tier 第2遍 rc=0"
assert_contains "$R2" '"noop": true' "B3 repair-tier 第2遍 noop（幂等）"
TIER_POS="$(bash "$TIER_CHECK" "$TIER" 2>&1)"
assert_rc 0 "$?" "B4 repair 后 check-tier-consistency rc=0"
assert_contains "$TIER_POS" "档位声明与体量一致" "B4 repair 后档位一致"

# ── 夹具 3：phase-done --auto-sidecar（仅缺 B10/B11 的真实 git 仓库场景）──────
REPO="$TMPROOT/sidecar-repo"
mkdir -p "$REPO"
git -C "$REPO" init -q
git -C "$REPO" config user.email selftest@example.com
git -C "$REPO" config user.name selftest
printf 'seed\n' > "$REPO/README.md"
git -C "$REPO" add README.md
git -C "$REPO" commit -qm seed
assert_rc 0 "$?" "B0 sidecar fixture git commit"
P="$REPO/plans/t-fixture"
mkdir -p "$P"
python3 "$PLANCTL" init --plan-dir "$P" --task-id t-fixture --tier standard >/dev/null 2>&1
assert_rc 0 "$?" "B5 sidecar fixture init"
python3 "$PLANCTL" add --plan-dir "$P" --section phases --json '{"id":"P1","name":"阶段1","status":"pending","v_checks":[]}' >/dev/null 2>&1
assert_rc 0 "$?" "B5 add phase"
python3 "$PLANCTL" phase-start --plan-dir "$P" --id P1 >/dev/null 2>&1
assert_rc 0 "$?" "B5 phase-start"
python3 - "$P" "$REPO" <<'PY'
# What: 补齐 R1/B1 证据（开工前回顾 action + progress [recheck]）并声明 worktree 根。
# Why: 隔离出「仅缺 B10/B11 侧车」这一种场景，才能判别 --auto-sidecar 是否真正补证。
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); repo = sys.argv[2]
state = plan / 'plan-state.json'
doc = json.loads(state.read_text(encoding='utf-8'))
doc.setdefault('actions', []).append({
    'id': 'A-RECHECK', 'phase': 'P1', 'at': '2026-12-03T00:00:00Z',
    'text': '开工前回顾：自愈夹具',
})
doc['isolation'] = {'path': repo, 'branch': 'selftest'}
state.write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
(plan / 'progress.md').write_text('# progress\n[recheck] selftest\n', encoding='utf-8')
PY
assert_rc 0 "$?" "B5 注入 R1/B1 证据"
bash "$GIT_BASELINE" snapshot "$P" --repo "$REPO" >/dev/null 2>&1
assert_rc 0 "$?" "B5 git-baseline snapshot"

HELP="$(python3 "$PLANCTL" phase-done --help 2>&1)"
assert_contains "$HELP" '--auto-sidecar' "B5 phase-done --help 暴露 --auto-sidecar"

# 未带 flag：应被 B10/B11 内置步骤门拒锁（负例对照）
PD_NO="$(TASK_PLANNER_GIT_COMMIT_GATE=off python3 "$PLANCTL" phase-done --plan-dir "$P" --id P1 2>&1)"
assert_rc 3 "$?" "B5-before 无 flag 因缺 B10/B11 rc=3"
assert_contains "$PD_NO" 'builtin-step-gate' "B5-before 报内置步骤门"
assert_contains "$PD_NO" 'B10: 缺少 checkpoint' "B5-before 缺 B10 checkpoint"

PD_AUTO="$(TASK_PLANNER_GIT_COMMIT_GATE=off python3 "$PLANCTL" phase-done --plan-dir "$P" --id P1 --auto-sidecar 2>&1)"
assert_rc 0 "$?" "B5 带 --auto-sidecar 不再拒锁"
assert_not_contains "$PD_AUTO" 'builtin-step-gate' "B5 带 flag 无内置步骤拒锁"
assert_contains "$PD_AUTO" '[auto-sidecar]' "B5 auto-sidecar 实际执行"
PHASE_STATE="$(python3 "$PLANCTL" get --plan-dir "$P" --section phases --id P1 2>&1)"
assert_contains "$PHASE_STATE" '"status": "complete"' "B5 phase 已翻转为 complete"

printf 'Total: %d PASS=%d FAIL=%d\n' "$PASS" "$PASS" "$FAIL"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
