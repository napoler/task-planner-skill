#!/usr/bin/env bash
# selftest-planctl-query.sh — planctl get --fields/--format 通用投影回归
# 覆盖：s_units/vcs 投影、单条目、lines/tsv/json、缺失字段、错误格式、向后兼容
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLANCTL="python3 $SCRIPT_DIR/planctl.py"
TMPDIR_ROOT="${TMPDIR:-/tmp}"
WORK=$(mktemp -d "$TMPDIR_ROOT/planctl-query.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
PASS=0; FAIL=0
ok(){ if eval "$1" >/dev/null 2>&1; then echo "  PASS $2"; PASS=$((PASS+1)); else echo "  FAIL $2"; FAIL=$((FAIL+1)); fi }
eq(){ local got="$1" want="$2" name="$3"; if [ "$got" = "$want" ]; then echo "  PASS $name"; PASS=$((PASS+1)); else echo "  FAIL $name"; echo "    got:  $got"; echo "    want: $want"; FAIL=$((FAIL+1)); fi }

PLAN="$WORK/p"; mkdir -p "$PLAN"
$PLANCTL init --plan-dir "$PLAN" --task-id t1 >/dev/null
$PLANCTL add --plan-dir "$PLAN" --section s_units --json '{"id":"S1","phase":"P1","name":"first","status":"done"}' >/dev/null
$PLANCTL add --plan-dir "$PLAN" --section s_units --json '{"id":"S2","phase":"P1","name":"second","status":"pending"}' >/dev/null
$PLANCTL add --plan-dir "$PLAN" --section vcs --json '{"id":"VC1","criterion":"c1","status":"pass"}' >/dev/null

echo "== planctl get projection =="
# backward compat: full array
got=$($PLANCTL get --plan-dir "$PLAN" --section s_units | python3 -c 'import sys,json; d=json.load(sys.stdin); print(",".join(x["id"] for x in d))')
eq "$got" "S1,S2" "backward-compat-full-array"

# json projection
got=$($PLANCTL get --plan-dir "$PLAN" --section s_units --fields id,status --format json | python3 -c 'import sys,json; print(json.dumps(json.load(sys.stdin),separators=(",",":")))')
eq "$got" '[{"id":"S1","status":"done"},{"id":"S2","status":"pending"}]' "json-projection"

# single item projection
got=$($PLANCTL get --plan-dir "$PLAN" --section s_units --id S1 --fields id,name --format json | python3 -c 'import sys,json; print(json.dumps(json.load(sys.stdin),separators=(",",":")))')
eq "$got" '{"id":"S1","name":"first"}' "single-item-projection"

# lines single field
got=$($PLANCTL get --plan-dir "$PLAN" --section s_units --fields id --format lines)
eq "$got" $'S1\nS2' "lines-single-field"

# tsv
got=$($PLANCTL get --plan-dir "$PLAN" --section vcs --fields id,status --format tsv)
eq "$got" $'id\tstatus\nVC1\tpass' "tsv-header"

# missing field null
got=$($PLANCTL get --plan-dir "$PLAN" --section s_units --fields id,missing --format json | python3 -c 'import sys,json; print(json.load(sys.stdin)[0]["missing"] is None)')
eq "$got" "True" "missing-field-null"

# error: lines without fields
if $PLANCTL get --plan-dir "$PLAN" --section s_units --format lines >/dev/null 2>&1; then echo "  FAIL lines-without-fields"; FAIL=$((FAIL+1)); else echo "  PASS lines-without-fields"; PASS=$((PASS+1)); fi

# error: bad format rejected by argparse
if $PLANCTL get --plan-dir "$PLAN" --section s_units --fields id --format csv >/dev/null 2>&1; then echo "  FAIL bad-format"; FAIL=$((FAIL+1)); else echo "  PASS bad-format"; PASS=$((PASS+1)); fi

echo "RESULT PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ]
