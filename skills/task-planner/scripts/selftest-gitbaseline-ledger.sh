#!/usr/bin/env bash
# [2026-12-05 task-gitbaseline-ledger-20261205] selftest-gitbaseline-ledger.sh
# What: F9 ledger monotonic 回归（ledger_deleted_ids / disposal_valid_for plan-state.json 特判 /
#       validate_disposal ledger 分支 / is_render_derived_auto_exempt .compact-recovery.md）。
# Why:  plan-state.json 权威源执行期合法登记曾因 dispose 四态无出口导致 mini 档死结；
#       锁住“纯增改自动放行 + 真删除须 ledger 显式点名 + 伪/漏点名拒绝 + 域外拒绝”。
# 约束: 只读断言，不改 git-baseline.sh；临时 git 树 mktemp+trap；不碰真实 plans/。
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GB="$SCRIPT_DIR/git-baseline.sh"
T="$(mktemp -d /tmp/selftest-gitbaseline-ledger.XXXXXX)" || exit 2
trap 'rm -rf -- "$T"' EXIT
PASS=0; FAIL=0; OUT=""; RC=0
ok()  { PASS=$((PASS+1)); echo "[PASS] $1"; }
bad() { FAIL=$((FAIL+1)); echo "[FAIL] $1"; printf '%s\n' "$OUT" | sed 's/^/  | /'; }
t() { local name="$1"; shift; set +e; OUT="$("$@" 2>&1)"; RC=$?; set -e; [ "$RC" -eq 0 ] && ok "$name" || bad "$name (rc=$RC)"; }
run() { set +e; OUT="$("$@" 2>&1)"; RC=$?; set -e; }

# plan_dir 位于 repo 内（真实布局 plans/p/）；ledger_deleted_ids 按 repo 相对路径查 baseline blob。
mkcase() {
  local c="$T/$1"; mkdir -p "$c/repo/plans/p"
  git init -q "$c/repo"; git -C "$c/repo" config user.name selftest; git -C "$c/repo" config user.email s@l
  printf 'keep\n' > "$c/repo/keep.txt"; git -C "$c/repo" add -A; git -C "$c/repo" commit -qm init
  cat > "$c/repo/plans/p/plan-state.json" <<'JSON'
{"spec_baseline":[{"id":"A","verbatim":"alpha","rule":"r","anchor":"-"},{"id":"B","verbatim":"beta","rule":"r","anchor":"-"}],"decisions":[],"config":{"scope_files":["keep.txt"]}}
JSON
  printf '# plan\nplan_tier: mini\n' > "$c/repo/plans/p/task_plan.md"
  printf '%s' "$c"
}
pdir() { printf '%s' "$1/repo/plans/p"; }
ps()   { printf '%s' "$1/repo/plans/p/plan-state.json"; }
PREL="plans/p/plan-state.json"   # repo-relative path (disposal_valid_for / dispose --file)

# ── T1 正例-monotonic 自动放行：baseline A/B，追加 C（无删除）→ diff --final PASS ──
C1="$(mkcase t1)"; run bash "$GB" snapshot "$(pdir "$C1")" --repo "$C1/repo"
cat > "$(ps "$C1")" <<'JSON'
{"spec_baseline":[{"id":"A","verbatim":"alpha","rule":"r","anchor":"-"},{"id":"B","verbatim":"beta","rule":"r","anchor":"-"},{"id":"C","verbatim":"gamma","rule":"r","anchor":"-"}],"decisions":[],"config":{"scope_files":["keep.txt"]}}
JSON
run bash "$GB" diff "$(pdir "$C1")" --final --repo "$C1/repo"
if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q 'PASS unresolved=0'; then ok "T1 monotonic 追加条目→diff PASS(自动放行,无需 dispose)"; else bad "T1 monotonic 自动放行 (rc=$RC)"; fi

# ── T2 正例-ledger dispose：删除条目 B → dispose --state ledger --evidence "B" → DISPOSE OK ──
C2="$(mkcase t2)"; run bash "$GB" snapshot "$(pdir "$C2")" --repo "$C2/repo"
cat > "$(ps "$C2")" <<'JSON'
{"spec_baseline":[{"id":"A","verbatim":"alpha","rule":"r","anchor":"-"}],"decisions":[],"config":{"scope_files":["keep.txt"]}}
JSON
run bash "$GB" diff "$(pdir "$C2")" --final --repo "$C2/repo"  # 固化 last_diff
run bash "$GB" dispose "$(pdir "$C2")" --file "$PREL" --state ledger --evidence "B" --repo "$C2/repo"
if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q 'DISPOSE OK' && printf '%s\n' "$OUT" | grep -q 'state=ledger'; then ok "T2 删除B后 ledger dispose evidence=B → DISPOSE OK"; else bad "T2 ledger dispose 正例 (rc=$RC)"; fi

# ── T3 负例-伪点名：evidence=X 但 X 未真删 → REJECT 含“未真被删除” ──
C3="$(mkcase t3)"; run bash "$GB" snapshot "$(pdir "$C3")" --repo "$C3/repo"
cat > "$(ps "$C3")" <<'JSON'
{"spec_baseline":[{"id":"A","verbatim":"alpha","rule":"r","anchor":"-"}],"decisions":[],"config":{"scope_files":["keep.txt"]}}
JSON
run bash "$GB" dispose "$(pdir "$C3")" --file "$PREL" --state ledger --evidence "X" --repo "$C3/repo"
if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q 'DISPOSE REJECT' && printf '%s\n' "$OUT" | grep -q '未真被删除'; then ok "T3 伪点名X(未真删)→REJECT 含未真被删除"; else bad "T3 伪点名 (rc=$RC)"; fi

# ── T4 负例-漏点名：删 B 和 C 但 evidence 只点名 B → REJECT 含“未被点名” ──
C4="$(mkcase t4)"
cat > "$(ps "$C4")" <<'JSON'
{"spec_baseline":[{"id":"A","verbatim":"alpha","rule":"r","anchor":"-"},{"id":"B","verbatim":"beta","rule":"r","anchor":"-"},{"id":"C","verbatim":"gamma","rule":"r","anchor":"-"}],"decisions":[],"config":{"scope_files":["keep.txt"]}}
JSON
run bash "$GB" snapshot "$(pdir "$C4")" --repo "$C4/repo"
cat > "$(ps "$C4")" <<'JSON'
{"spec_baseline":[{"id":"A","verbatim":"alpha","rule":"r","anchor":"-"}],"decisions":[],"config":{"scope_files":["keep.txt"]}}
JSON
run bash "$GB" dispose "$(pdir "$C4")" --file "$PREL" --state ledger --evidence "B" --repo "$C4/repo"
if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q 'DISPOSE REJECT' && printf '%s\n' "$OUT" | grep -q '未被点名'; then ok "T4 删B+C但只点名B→REJECT 含未被点名"; else bad "T4 漏点名 (rc=$RC)"; fi

# ── T5 负例-域外文件：对非 plan-state.json dispose ledger → REJECT 含“仅适用于 plan-state.json” ──
C5="$(mkcase t5)"; run bash "$GB" snapshot "$(pdir "$C5")" --repo "$C5/repo"
printf '# findings\n' > "$C5/repo/findings.md"; git -C "$C5/repo" add -A; git -C "$C5/repo" commit -qm addf
run bash "$GB" snapshot "$(pdir "$C5")" --repo "$C5/repo" --force
run bash "$GB" dispose "$(pdir "$C5")" --file findings.md --state ledger --evidence "B" --repo "$C5/repo"
if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q 'DISPOSE REJECT' && printf '%s\n' "$OUT" | grep -q '仅适用于 plan-state.json'; then ok "T5 非plan-state.json dispose ledger→REJECT 含仅适用于plan-state.json"; else bad "T5 域外文件 (rc=$RC)"; fi

# ── T6 负例-无删除空 dispose：无删除时 dispose ledger → REJECT 含“无删除差异” ──
C6="$(mkcase t6)"; run bash "$GB" snapshot "$(pdir "$C6")" --repo "$C6/repo"
run bash "$GB" dispose "$(pdir "$C6")" --file "$PREL" --state ledger --evidence "A" --repo "$C6/repo"
if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q 'DISPOSE REJECT' && printf '%s\n' "$OUT" | grep -q '无删除差异'; then ok "T6 无删除时 dispose ledger→REJECT 含无删除差异"; else bad "T6 无删除空 dispose (rc=$RC)"; fi

# ── T7 回归：.compact-recovery.md auto_exempt 生效 ──
C7="$(mkcase t7)"; printf 'snap1\n' > "$C7/repo/plans/p/.compact-recovery.md"
git -C "$C7/repo" add -A; git -C "$C7/repo" commit -qm addcr
run bash "$GB" snapshot "$(pdir "$C7")" --repo "$C7/repo"
printf 'snap2-changed\n' > "$C7/repo/plans/p/.compact-recovery.md"
run bash "$GB" diff "$(pdir "$C7")" --final --repo "$C7/repo"
if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q 'PASS unresolved=0'; then ok "T7 .compact-recovery.md 修改后 diff PASS（auto_exempt 生效）"; else bad "T7 .compact-recovery.md auto_exempt (rc=$RC)"; fi

# ── T9 回归锚：ledger_deleted_ids 输出无 JSON 引号包裹（raw 裸字符串）──
C9="$(mkcase t9)"; run bash "$GB" snapshot "$(pdir "$C9")" --repo "$C9/repo"
cat > "$(ps "$C9")" <<'JSON'
{"spec_baseline":[{"id":"A","verbatim":"alpha","rule":"r","anchor":"-"}],"decisions":[],"config":{"scope_files":["keep.txt"]}}
JSON
RAW_OUT="$(bash -c '
set -euo pipefail
GB="$1"; REPO="$2"; PDIR="$3"; PREL="$4"
sc_get(){ [ -f "$sidecar" ] || { printf ""; return 0; }; jq -r "$1" "$sidecar" 2>/dev/null || true; }
die(){ printf "[die] %s\n" "$*" >&2; exit "${1:-2}"; }
repo="$REPO"; plan_dir="$PDIR"; sidecar="$PDIR/.git-baseline.json"; DREASON=""
eval "$(awk "/^ledger_deleted_ids\(\)/,/^\}/{print}" "$GB")"
ledger_deleted_ids "$PREL"
' _ "$GB" "$C9/repo" "$(pdir "$C9")" "$PREL" 2>&1)"; RC9=$?
if [ "$RC9" -eq 0 ] && [ "$RAW_OUT" = "B" ]; then ok "T9 ledger_deleted_ids 裸输出=B（无JSON引号/括号）"; else bad "T9 ledger_deleted_ids raw 输出 (rc=$RC9 out=[$RAW_OUT])"; fi
if [ "$RC9" -eq 0 ] && ! printf '%s' "$RAW_OUT" | grep -q '"'; then ok "T9b ledger_deleted_ids 输出不含双引号"; else bad "T9b 输出含引号 (out=[$RAW_OUT])"; fi

# ── T8 回归：既有 selftest-git-baseline.sh 全绿 ──
run bash "$SCRIPT_DIR/selftest-git-baseline.sh"
if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q 'FAIL=0'; then ok "T8 回归 selftest-git-baseline.sh 全绿"; else bad "T8 回归 selftest-git-baseline.sh (rc=$RC)"; fi

TOTAL=$((PASS+FAIL))
echo "Total: $TOTAL  PASS=$PASS  FAIL=$FAIL"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
