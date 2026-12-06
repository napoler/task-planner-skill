#!/usr/bin/env bash
# selftest-gate-schema-consistency.sh — check-gate-schema-consistency.sh 的判别性回归
#
# [2026-12-06 task-gate-schema-consistency-20261206] What: 正例=当前树三面一致 rc0/PASS；
#   反例1=schema 副本删 research_item.note（复刻事故：门引导字段不在 schema）rc1/FAIL；
#   反例2=手写面副本删 decisions.blocking（不同 section 的字段漂移仍被捕获）rc1/FAIL；
#   档位=--warn 漂移仅告警 rc0、--dry-run 只读 rc0、源文件缺失 rc2。
# Why: 三面对账门若只"扫到自己有"会假 PASS；用真源文件副本做单面删字段回放，
#   证明门对字段集漂移真失败，且 WHERE/字段名都能定位到具体一面。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ROOT="$(cd "$TP_DIR/../.." && pwd)"
CHECK="$SCRIPT_DIR/check-gate-schema-consistency.sh"
SCHEMA="$TP_DIR/schemas/plan-state.schema.json"
GATES="$SCRIPT_DIR/lib/planctl_gates.py"
PLANCTL="$SCRIPT_DIR/planctl.py"

TMPROOT="$ROOT/tmp"
mkdir -p "$TMPROOT" || exit 2
T="$(mktemp -d "$TMPROOT/selftest-gate-schema-consistency.XXXXXX")" || exit 2
trap 'rm -rf -- "$T"' EXIT

PASS=0
FAIL=0
ok() { PASS=$((PASS + 1)); echo "[PASS] $1"; }
bad() { FAIL=$((FAIL + 1)); echo "[FAIL] $1"; [ -n "${OUT:-}" ] && printf '%s\n' "$OUT" | sed 's/^/  | /'; }
run() { OUT="$("$@" 2>&1)"; RC=$?; }

# ── T1 正例：当前树 schema/手写面/默认面三面一致 ──────────────────────────────
run bash "$CHECK"
if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[gate-schema\] PASS'; then
  ok "T1 当前树 rc0 + PASS"
else
  bad "T1 当前树应 rc0/PASS (rc=$RC)"
fi

# ── T2 反例1：schema 副本缺 research_item.note（事故同型回放）────────────────
python3 - "$SCHEMA" "$T/schema-no-note.json" <<'PY'
import json, sys
src, dst = sys.argv[1:3]
with open(src, encoding="utf-8") as fh:
    doc = json.load(fh)
props = doc["definitions"]["research_item"]["properties"]
if "note" not in props:
    raise SystemExit("fixture precondition FAILED: research_item.note 不存在")
del props["note"]
with open(dst, "w", encoding="utf-8") as fh:
    json.dump(doc, fh, ensure_ascii=False, indent=2)
PY
if [ "$?" -ne 0 ]; then bad "T2 夹具生成失败"; else
  run bash "$CHECK" "$T/schema-no-note.json" "$GATES" "$PLANCTL"
  if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q '\[gate-schema\] FAIL' \
      && printf '%s\n' "$OUT" | grep -q 'research' \
      && printf '%s\n' "$OUT" | grep -q 'note'; then
    ok "T2 schema 缺 research/note → rc1/FAIL 且定位 research+note"
  else
    bad "T2 schema 缺 note 应 rc1/FAIL(research,note) (rc=$RC)"
  fi
fi

# ── T3 反例2：手写面副本缺 decisions.blocking（新 section 键漂移）─────────────
cp "$GATES" "$T/gates-no-blocking.py"
python3 - "$T/gates-no-blocking.py" <<'PY'
import sys
path = sys.argv[1]
with open(path, encoding="utf-8") as fh:
    src = fh.read()
old = '"blocking": BOOL_FIELD, "confirmed": BOOL_FIELD})'
new = '"confirmed": BOOL_FIELD})'
if src.count(old) != 1:
    raise SystemExit("fixture precondition FAILED: decisions blocking 锚点不唯一")
with open(path, "w", encoding="utf-8") as fh:
    fh.write(src.replace(old, new))
PY
if [ "$?" -ne 0 ]; then bad "T3 夹具生成失败"; else
  run bash "$CHECK" "$SCHEMA" "$T/gates-no-blocking.py" "$PLANCTL"
  if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q '\[gate-schema\] FAIL' \
      && printf '%s\n' "$OUT" | grep -q 'decisions' \
      && printf '%s\n' "$OUT" | grep -q 'blocking'; then
    ok "T3 手写面缺 decisions/blocking → rc1/FAIL 且定位 decisions+blocking"
  else
    bad "T3 手写面缺 blocking 应 rc1/FAIL(decisions,blocking) (rc=$RC)"
  fi
fi

# ── T4 档位与错误面：--warn 仅告警 rc0 / --dry-run 只读 rc0 / 缺源 rc2 ────────
run bash "$CHECK" --warn "$T/schema-no-note.json" "$GATES" "$PLANCTL"
if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[gate-schema\] WARN' \
    && printf '%s\n' "$OUT" | grep -q 'note'; then
  ok "T4a --warn 漂移仅告警 rc0"
else
  bad "T4a --warn 应 rc0/WARN (rc=$RC)"
fi
run bash "$CHECK" --dry-run
if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[gate-schema\] PASS'; then
  ok "T4b --dry-run 只读 rc0/PASS"
else
  bad "T4b --dry-run 应 rc0/PASS (rc=$RC)"
fi
run bash "$CHECK" "$T/no-such-schema.json" "$GATES" "$PLANCTL"
if [ "$RC" -eq 2 ] && printf '%s\n' "$OUT" | grep -q 'ENV'; then
  ok "T4c 源文件缺失 rc2/ENV"
else
  bad "T4c 源文件缺失应 rc2/ENV (rc=$RC)"
fi

printf '[selftest-gate-schema-consistency] summary: PASS=%d FAIL=%d\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
exit 0
