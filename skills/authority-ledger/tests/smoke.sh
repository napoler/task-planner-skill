#!/usr/bin/env bash
set -euo pipefail

CASE="all"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --case) CASE="${2:-all}"; shift 2 ;;
    *) echo "usage: smoke.sh [--case all|quote-gate|rotation|tamper|idempotent]" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLI="$SCRIPT_DIR/../scripts/authorityctl.py"
if [[ ! -f "$CLI" ]]; then
  echo "FAIL: CLI not found: $CLI" >&2
  exit 1
fi

TMPDIR_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_ROOT"' EXIT

PASS=0
FAIL=0
TOTAL=0

run_case() {
  local name="$1"
  local fn="$2"
  if [[ "$CASE" != "all" && "$CASE" != "$name" ]]; then
    return 0
  fi
  TOTAL=$((TOTAL + 1))
  if "$fn"; then
    echo "PASS $name"
    PASS=$((PASS + 1))
  else
    echo "FAIL $name"
    FAIL=$((FAIL + 1))
  fi
}

assert_rc() {
  local expected="$1"; shift
  local rc=0
  "$@" >/tmp/auth_smoke_out.$$ 2>/tmp/auth_smoke_err.$$ || rc=$?
  if [[ "$rc" -ne "$expected" ]]; then
    echo "  assert_rc expected=$expected got=$rc cmd=$*" >&2
    echo "  stdout:" >&2; cat /tmp/auth_smoke_out.$$ >&2 || true
    echo "  stderr:" >&2; cat /tmp/auth_smoke_err.$$ >&2 || true
    rm -f /tmp/auth_smoke_out.$$ /tmp/auth_smoke_err.$$
    return 1
  fi
  rm -f /tmp/auth_smoke_out.$$ /tmp/auth_smoke_err.$$
  return 0
}

assert_file_le() {
  local path="$1" limit="$2"
  local size
  size=$(wc -c < "$path")
  if [[ "$size" -gt "$limit" ]]; then
    echo "  assert_file_le $path size=$size > $limit" >&2
    return 1
  fi
  return 0
}

setup_quote_fixture() {
  local root="$1"
  mkdir -p "$root/plans/p1" "$root/authority"
  cat > "$root/plans/p1/user-session-log.md" <<'USLOG'
## #1 | 2026-12-02 | 来源：用户新需求
> 测试引文AB
### #1 理解镜像
> 镜像不应入库
USLOG
}

case_quote_gate() {
  local root="$TMPDIR_ROOT/quote-gate"
  mkdir -p "$root"
  setup_quote_fixture "$root"
  assert_rc 0 python3 -I "$CLI" init --root "$root" --apply || return 1
  assert_rc 0 python3 -I "$CLI" add --root "$root" --topic explicit --quote "测试引文AB" --source-file plans/p1/user-session-log.md --confirm-user || return 1
  assert_rc 3 python3 -I "$CLI" add --root "$root" --topic explicit --quote "编造的引文" --source-file plans/p1/user-session-log.md --confirm-user || return 1
  assert_rc 3 python3 -I "$CLI" add --root "$root" --topic explicit --quote "测试引文AB" --source-file plans/p1/user-session-log.md || return 1

  local out rc=0
  out=$(python3 -I "$CLI" collect --root "$root" --plan-dir plans/p1 2>&1) || rc=$?
  if [[ "$rc" -ne 0 ]]; then
    echo "  collect rc=$rc output=$out" >&2
    return 1
  fi
  if printf '%s' "$out" | grep -q "镜像不应入库"; then
    echo "  collect output should not contain mirror quote" >&2
    echo "$out" >&2
    return 1
  fi
  cat >> "$root/plans/p1/user-session-log.md" <<'USLOG2'
## #2 | 2026-12-02 | 来源：用户新需求
> 收集路径测试引文CD
USLOG2
  assert_rc 0 python3 -I "$CLI" collect --root "$root" --plan-dir plans/p1 --apply --select 1 --topic explicit --scope test --confirm-user || return 1
  if ! grep -q '"id"' "$root/authority/auth-explicit.jsonl"; then
    echo "  collect --apply should have written an entry" >&2
    return 1
  fi
  return 0
}

case_rotation() {
  local root="$TMPDIR_ROOT/rotation"
  mkdir -p "$root/plans/p1"
  : > "$root/plans/p1/user-session-log.md"
  assert_rc 0 python3 -I "$CLI" init --root "$root" --apply || return 1
  local i
  for i in $(seq 1 200); do
    local q="rotation-quote-${i}-0123456789abcdefghijklmnopqrstuvwxyz"
    printf '## #%d | 2026-12-02 | 来源：用户新需求\n> %s\n### #%d 理解镜像\n> mirror-%d\n\n' "$i" "$q" "$i" "$i" >> "$root/plans/p1/user-session-log.md"
    assert_rc 0 python3 -I "$CLI" add --root "$root" --topic explicit --quote "$q" --source-file plans/p1/user-session-log.md --confirm-user || return 1
  done
  if [[ ! -f "$root/authority/auth-explicit-part2.jsonl" ]]; then
    echo "  expected auth-explicit-part2.jsonl" >&2
    return 1
  fi
  local f
  while IFS= read -r -d '' f; do
    assert_file_le "$f" 65536 || return 1
  done < <(find "$root/authority" -maxdepth 1 -type f \( -name '*.jsonl' -o -name '*.md' \) -print0)
  return 0
}

case_tamper() {
  local root="$TMPDIR_ROOT/tamper"
  mkdir -p "$root"
  setup_quote_fixture "$root"
  assert_rc 0 python3 -I "$CLI" init --root "$root" --apply || return 1
  assert_rc 0 python3 -I "$CLI" add --root "$root" --topic explicit --quote "测试引文AB" --source-file plans/p1/user-session-log.md --confirm-user || return 1
  printf '\nTAMPER\n' >> "$root/authority/auth-explicit.md"
  assert_rc 3 python3 -I "$CLI" check --root "$root" --strict || return 1
  assert_rc 0 python3 -I "$CLI" check --root "$root" --fix || return 1
  assert_rc 0 python3 -I "$CLI" check --root "$root" --strict || return 1
  return 0
}

case_idempotent() {
  local root="$TMPDIR_ROOT/idempotent"
  mkdir -p "$root"
  setup_quote_fixture "$root"
  assert_rc 0 python3 -I "$CLI" init --root "$root" --apply || return 1
  assert_rc 0 python3 -I "$CLI" add --root "$root" --topic explicit --quote "测试引文AB" --source-file plans/p1/user-session-log.md --confirm-user || return 1
  assert_rc 0 python3 -I "$CLI" render --root "$root" || return 1
  local h1 h2
  h1=$(sha256sum "$root/authority/auth-explicit.md" "$root/authority/INDEX.md" | sha256sum | awk '{print $1}')
  assert_rc 0 python3 -I "$CLI" render --root "$root" || return 1
  h2=$(sha256sum "$root/authority/auth-explicit.md" "$root/authority/INDEX.md" | sha256sum | awk '{print $1}')
  if [[ "$h1" != "$h2" ]]; then
    echo "  render not idempotent: $h1 != $h2" >&2
    return 1
  fi
  local before after out rc=0
  before=$(grep -c '"id"' "$root/authority/auth-explicit.jsonl" || true)
  out=$(python3 -I "$CLI" add --root "$root" --topic explicit --quote "测试引文AB" --source-file plans/p1/user-session-log.md --confirm-user 2>&1) || rc=$?
  if [[ "$rc" -ne 0 ]] && ! printf '%s' "$out" | grep -qi 'DUPLICATE'; then
    echo "  duplicate add rc=$rc out=$out" >&2
    return 1
  fi
  after=$(grep -c '"id"' "$root/authority/auth-explicit.jsonl" || true)
  if [[ "$before" != "$after" ]]; then
    echo "  duplicate add changed count: $before -> $after" >&2
    return 1
  fi
  return 0
}

run_case quote-gate case_quote_gate
run_case rotation case_rotation
run_case tamper case_tamper
run_case idempotent case_idempotent

if [[ "$FAIL" -gt 0 ]]; then
  echo "SMOKE FAIL $PASS/$TOTAL"
  exit 1
fi
echo "SMOKE PASS $PASS/$TOTAL"
exit 0
