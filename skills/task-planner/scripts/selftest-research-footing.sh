#!/usr/bin/env bash
# selftest-research-footing.sh — 调研权重门行为回归（2026-11-30 task-research-footing-gate）
#
# 守护对象（行为级，非静态文本锚）:
#   RF-01  工程面 + resources 空 → FAIL F1
#   RF-02  工程面 + resources locator=URL → PASS
#   RF-03  工程面 + resources locator 指向不存在文件 → FAIL F1
#   RF-04  工程面 + resources locator=有效 file:line → PASS
#   RF-05  非工程面 + resources 空 → SKIP/PASS（打印 SKIP）
#   RF-06  同 trigger 出现 2 次 + research 空 → FAIL F2
#   RF-07  同 trigger 2 次 + research 有 URL 锚 → PASS
#   RF-08  同 trigger 1 次 + research 空 → PASS（未重复不强制）
#   RF-09  created_at 老计划 → SKIP
#   RF-10  RESEARCH_FOOTING_SKIP=1 → SKIP
#   RF-11  plan-state 根为 list → rc=2
#   RF-12  mutation：把 F1 的“工程面关键词判定”改成恒 False → 断言 1 必须翻红（/tmp 副本）
#
# 判据: 全部 PASS 时末行 `Total: PASS=<n> FAIL=0`；任一 FAIL → exit 1。
# 依赖: bash + python3。只读源码，不修改仓内文件。
set -uo pipefail

SD="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GATE="$SD/check-research-footing.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'RF-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'RF-%s FAIL %s\n' "$1" "$2"; }

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

mkplan() {
  # $1=dir $2=created_at $3=requirements_json $4=goals_json $5=phases_json $6=resources_json $7=research_json $8=errors_json
  local d="$1" created="$2" req="$3" goals="$4" phases="$5" resources="$6" research="$7" errors="$8"
  mkdir -p "$d"
  PLAN_CREATED="$created" PLAN_REQ="$req" PLAN_GOALS="$goals" PLAN_PHASES="$phases" \
  PLAN_RES="$resources" PLAN_RESEARCH="$research" PLAN_ERRORS="$errors" \
  python3 - "$d/plan-state.json" <<'PY'
import json, os, sys
out = sys.argv[1]
def j(name, default):
    raw = os.environ.get(name)
    if raw is None or raw == "":
        return default
    return json.loads(raw)
doc = {
    "schema_version": 1,
    "task_id": os.path.basename(os.path.dirname(out)),
    "plan_tier": "standard",
    "execution_lane": "L1",
    "created_at": os.environ.get("PLAN_CREATED") or "2026-12-01T00:00:00Z",
    "updated_at": "2026-12-01T00:00:00Z",
    "requirements": j("PLAN_REQ", []),
    "goals": j("PLAN_GOALS", []),
    "vcs": [],
    "phases": j("PLAN_PHASES", []),
    "findings": [],
    "audits": [],
    "delegations": [],
    "tags": [],
    "resources": j("PLAN_RES", []),
    "research": j("PLAN_RESEARCH", []),
    "errors": j("PLAN_ERRORS", []),
}
with open(out, "w", encoding="utf-8") as fh:
    json.dump(doc, fh, ensure_ascii=False)
PY
}

run_gate() { # $1=dir $2=mode(optional)
  local dir="$1" mode="${2:---enforce}"
  OUT="$(bash "$GATE" "$dir" "$mode" 2>&1)"; RC=$?
}

ENG_REQ='[{"id":"R1","text":"实现一个 API 接口并接入 SDK","type":"目标","vc":[],"tags":[]}]'
NONENG_REQ='[{"id":"R1","text":"撰写一篇活动总结文章","type":"目标","vc":[],"tags":[]}]'
EMPTY='[]'

# RF-01 工程面 + resources 空 → FAIL F1
P1="$WORK/p1"; mkplan "$P1" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P1"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then ok 01 "工程面+resources空 → FAIL F1"; else bad 01 "期望 FAIL F1 rc=1, got rc=$RC out=$OUT"; fi

# RF-02 工程面 + resources locator=URL → PASS
P2="$WORK/p2"; mkplan "$P2" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" '[{"id":"RES1","locator":"https://example.com/docs/api"}]' "$EMPTY" "$EMPTY"
run_gate "$P2"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS F1'; then ok 02 "工程面+URL locator → PASS F1"; else bad 02 "期望 PASS F1 rc=0, got rc=$RC out=$OUT"; fi

# RF-03 工程面 + resources locator 指向不存在文件 → FAIL F1
P3="$WORK/p3"; mkplan "$P3" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" '[{"id":"RES1","locator":"no/such/file.md:12"}]' "$EMPTY" "$EMPTY"
run_gate "$P3"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then ok 03 "工程面+不存在file:line → FAIL F1"; else bad 03 "期望 FAIL F1 rc=1, got rc=$RC out=$OUT"; fi

# RF-04 工程面 + resources locator=有效 file:line → PASS
P4="$WORK/p4"; mkplan "$P4" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
mkdir -p "$P4/docs"
printf 'line1\nline2\nline3\nline4\nline5\n' > "$P4/docs/api.md"
# update resources with valid file:line relative to plan dir
python3 - "$P4/plan-state.json" <<'PY'
import json, sys
p=sys.argv[1]
d=json.load(open(p))
d['resources']=[{"id":"RES1","locator":"docs/api.md:3"}]
json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False)
PY
run_gate "$P4"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS F1'; then ok 04 "工程面+有效file:line → PASS F1"; else bad 04 "期望 PASS F1 rc=0, got rc=$RC out=$OUT"; fi

# RF-05 非工程面 + resources 空 → SKIP/PASS（打印 SKIP）
P5="$WORK/p5"; mkplan "$P5" "2026-12-01T00:00:00Z" "$NONENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P5"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP F1'; then ok 05 "非工程面+resources空 → SKIP F1"; else bad 05 "期望 SKIP F1 rc=0, got rc=$RC out=$OUT"; fi

# RF-06 同 trigger 出现 2 次 + research 空 → FAIL F2
P6="$WORK/p6"; mkplan "$P6" "2026-12-01T00:00:00Z" "$NONENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" \
  '[{"id":"E1","trigger":"npm install failed","root_cause":"registry timeout"},{"id":"E2","trigger":"npm install failed","root_cause":"registry timeout again"}]'
run_gate "$P6"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F2'; then ok 06 "同trigger×2+research空 → FAIL F2"; else bad 06 "期望 FAIL F2 rc=1, got rc=$RC out=$OUT"; fi

# RF-07 同 trigger 2 次 + research 有 URL 锚 → PASS
P7="$WORK/p7"; mkplan "$P7" "2026-12-01T00:00:00Z" "$NONENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" \
  '[{"id":"R1","claim":"registry mirror","source":"https://registry.npmmirror.com/docs"}]' \
  '[{"id":"E1","trigger":"npm install failed","root_cause":"registry timeout"},{"id":"E2","trigger":"npm install failed","root_cause":"registry timeout again"}]'
run_gate "$P7"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS F2'; then ok 07 "同trigger×2+research有URL锚 → PASS F2"; else bad 07 "期望 PASS F2 rc=0, got rc=$RC out=$OUT"; fi

# RF-08 同 trigger 1 次 + research 空 → PASS（未重复不强制）
P8="$WORK/p8"; mkplan "$P8" "2026-12-01T00:00:00Z" "$NONENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" \
  '[{"id":"E1","trigger":"npm install failed","root_cause":"registry timeout"}]'
run_gate "$P8"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP F2'; then ok 08 "同trigger×1+research空 → SKIP F2"; else bad 08 "期望 SKIP F2 rc=0, got rc=$RC out=$OUT"; fi

# RF-09 created_at 老计划 → SKIP
P9="$WORK/p9"; mkplan "$P9" "2026-11-30T23:59:59Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P9"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP legacy'; then ok 09 "老计划(created_at<2026-12-01) → SKIP"; else bad 09 "期望 SKIP legacy rc=0, got rc=$RC out=$OUT"; fi

# RF-10 RESEARCH_FOOTING_SKIP=1 → SKIP
P10="$WORK/p10"; mkplan "$P10" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
OUT="$(RESEARCH_FOOTING_SKIP=1 bash "$GATE" "$P10" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'RESEARCH_FOOTING_SKIP=1'; then ok 10 "RESEARCH_FOOTING_SKIP=1 → SKIP"; else bad 10 "期望 SKIP rc=0, got rc=$RC out=$OUT"; fi

# RF-11 plan-state 根为 list → rc=2
P11="$WORK/p11"; mkdir -p "$P11"; printf '[]\n' > "$P11/plan-state.json"
run_gate "$P11"
if [ "$RC" -eq 2 ] && printf '%s' "$OUT" | grep -q '根非 object'; then ok 11 "根为list → rc=2"; else bad 11 "期望 rc=2 + 根非object, got rc=$RC out=$OUT"; fi

# RF-12 mutation：把 F1 的“工程面关键词判定”改成恒 False → 断言 1 必须翻红（/tmp 副本）
MUT="$WORK/check-research-footing.mut.sh"
cp "$GATE" "$MUT"
python3 - "$MUT" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
old = 'is_engineering = any(k.lower() in task_text_lower for k in ENGINEERING_KEYWORDS)'
new = 'is_engineering = False  # MUTATION'
if old not in s:
    raise SystemExit('mutation anchor not found')
open(p, 'w', encoding='utf-8').write(s.replace(old, new))
PY
MUT_OUT="$(bash "$MUT" "$P1" --enforce 2>&1)"; MUT_RC=$?
# Original P1 should FAIL F1; mutated gate treats it as non-engineering so should SKIP F1 (rc=0)
if [ "$MUT_RC" -eq 0 ] && printf '%s' "$MUT_OUT" | grep -q 'SKIP F1'; then
  ok 12 "mutation(工程面判定恒False) 使 RF-01 翻转为 SKIP → 负控制有效"
else
  bad 12 "mutation 负控制未翻转 rc=$MUT_RC out=$MUT_OUT"
fi

printf 'Total: PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
