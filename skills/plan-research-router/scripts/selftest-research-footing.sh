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
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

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
old = '''    is_engineering = is_engineering_task(task_text)
    class_reason = "keyword"'''
new = '''    is_engineering = False  # MUTATION
    class_reason = "keyword"'''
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

# RF-13 capital 非工程写作 → SKIP F1（"api" 子串不应误命中）
P13="$WORK/p13"; mkplan "$P13" "2026-12-01T00:00:00Z" \
  '[{"id":"R1","text":"Compute the capital of France and summarize","type":"目标","vc":[],"tags":[]}]' \
  "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P13"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP F1'; then
  ok 13 "capital含api子串 → SKIP F1（词边界生效）"
else
  bad 13 "期望 SKIP F1 rc=0, got rc=$RC out=$OUT"
fi

# RF-14 社区养老服务 → SKIP F1（裸"服务"不应误命中）
P14="$WORK/p14"; mkplan "$P14" "2026-12-01T00:00:00Z" \
  '[{"id":"R1","text":"撰写社区养老服务调研报告","type":"目标","vc":[],"tags":[]}]' \
  "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P14"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP F1'; then
  ok 14 "社区养老服务 → SKIP F1（裸服务已移除）"
else
  bad 14 "期望 SKIP F1 rc=0, got rc=$RC out=$OUT"
fi

# RF-15 修复部署脚本… → FAIL F1（应判工程）
P15="$WORK/p15"; mkplan "$P15" "2026-12-01T00:00:00Z" \
  '[{"id":"R1","text":"修复部署脚本的退出码错误并补测试","type":"目标","vc":[],"tags":[]}]' \
  "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P15"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then
  ok 15 "修复部署脚本… → FAIL F1（工程面命中）"
else
  bad 15 "期望 FAIL F1 rc=1, got rc=$RC out=$OUT"
fi

# RF-16 同 root_cause 不同 trigger 两条 → FAIL F2
P16="$WORK/p16"; mkplan "$P16" "2026-12-01T00:00:00Z" "$NONENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" \
  '[{"id":"E1","trigger":"npm ci failed","root_cause":"registry timeout"},{"id":"E2","trigger":"pnpm install failed","root_cause":"registry timeout"}]'
run_gate "$P16"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F2' && printf '%s' "$OUT" | grep -q 'root_cause'; then
  ok 16 "同root_cause不同trigger → FAIL F2（root_cause分组）"
else
  bad 16 "期望 FAIL F2 按root_cause分组 rc=1, got rc=$RC out=$OUT"
fi

# RF-17 RESEARCH_FOOTING_CLASS=non-engineering 强制 SKIP（即使任务看似工程）+ decisions 已登记理由
P17="$WORK/p17"; mkplan "$P17" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
python3 - "$P17/plan-state.json" <<'PY17'
import json, sys
p=sys.argv[1]
d=json.load(open(p))
d['decisions']=[{"id":"D17","decision":"标记为non-engineering","rationale":"本任务为纯文案整理，non-engineering"}]
json.dump(d, open(p,'w', encoding='utf-8'), ensure_ascii=False)
PY17
OUT="$(RESEARCH_FOOTING_CLASS=non-engineering bash "$GATE" "$P17" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP F1' && printf '%s' "$OUT" | grep -q '显式声明non-engineering'; then
  ok 17 "RESEARCH_FOOTING_CLASS=non-engineering+已登记理由 → SKIP F1"
else
  bad 17 "期望 SKIP F1 显式声明, got rc=$RC out=$OUT"
fi

# RF-18 tags 含 non-engineering → SKIP（需 decisions 登记理由）
P18="$WORK/p18"; mkplan "$P18" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
python3 - "$P18/plan-state.json" <<'PY18'
import json, sys
p=sys.argv[1]
d=json.load(open(p))
d['tags']=['non-engineering']
d['decisions']=[{"id":"D18","decision":"non-engineering","rationale":"内容侧写作任务，非工程面"}]
json.dump(d, open(p,'w', encoding='utf-8'), ensure_ascii=False)
PY18
run_gate "$P18"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP F1' && printf '%s' "$OUT" | grep -q '显式声明non-engineering'; then
  ok 18 "tags含non-engineering+已登记理由 → SKIP F1"
else
  bad 18 "期望 SKIP F1 显式声明, got rc=$RC out=$OUT"
fi

# RF-19 Review APIs → FAIL F1（词边界+扩展：APIs 应命中 api）
P19="$WORK/p19"; mkplan "$P19" "2026-12-01T00:00:00Z" \
  '[{"id":"R1","text":"Review APIs","type":"目标","vc":[],"tags":[]}]' \
  "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P19"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then
  ok 19 "Review APIs → FAIL F1（APIs命中api扩展）"
else
  bad 19 "期望 FAIL F1 rc=1, got rc=$RC out=$OUT"
fi

# RF-20 Dockerfile changes → FAIL F1
P20="$WORK/p20"; mkplan "$P20" "2026-12-01T00:00:00Z" \
  '[{"id":"R1","text":"Dockerfile changes","type":"目标","vc":[],"tags":[]}]' \
  "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P20"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then
  ok 20 "Dockerfile changes → FAIL F1"
else
  bad 20 "期望 FAIL F1 rc=1, got rc=$RC out=$OUT"
fi

# RF-21 Fix OAuth2 callback → FAIL F1
P21="$WORK/p21"; mkplan "$P21" "2026-12-01T00:00:00Z" \
  '[{"id":"R1","text":"Fix OAuth2 callback","type":"目标","vc":[],"tags":[]}]' \
  "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P21"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then
  ok 21 "Fix OAuth2 callback → FAIL F1"
else
  bad 21 "期望 FAIL F1 rc=1, got rc=$RC out=$OUT"
fi

# RF-22 Check gitignore rules → FAIL F1
P22="$WORK/p22"; mkplan "$P22" "2026-12-01T00:00:00Z" \
  '[{"id":"R1","text":"Check gitignore rules","type":"目标","vc":[],"tags":[]}]' \
  "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P22"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then
  ok 22 "Check gitignore rules → FAIL F1"
else
  bad 22 "期望 FAIL F1 rc=1, got rc=$RC out=$OUT"
fi

# RF-23 env non-engineering 但无 decisions 登记 → FAIL F1
P23="$WORK/p23"; mkplan "$P23" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
OUT="$(RESEARCH_FOOTING_CLASS=non-engineering bash "$GATE" "$P23" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1' && printf '%s' "$OUT" | grep -q '未登记理由'; then
  ok 23 "env non-engineering 无decisions理由 → FAIL F1"
else
  bad 23 "期望 FAIL F1 未登记理由 rc=1, got rc=$RC out=$OUT"
fi

# RF-24 env + decisions 含「非工程」→ SKIP+WARN
P24="$WORK/p24"; mkplan "$P24" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
python3 - "$P24/plan-state.json" <<'PY24'
import json, sys
p=sys.argv[1]
d=json.load(open(p))
d['decisions']=[{"id":"D24","decision":"归类","rationale":"该任务属于非工程写作，不涉及代码"}]
json.dump(d, open(p,'w', encoding='utf-8'), ensure_ascii=False)
PY24
OUT="$(RESEARCH_FOOTING_CLASS=non-engineering bash "$GATE" "$P24" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP F1' && printf '%s' "$OUT" | grep -q 'WARN 显式声明 non-engineering（已登记理由）'; then
  ok 24 "env non-engineering+decisions含非工程 → SKIP+WARN"
else
  bad 24 "期望 SKIP+WARN rc=0, got rc=$RC out=$OUT"
fi

# RF-25 两条 errors root_cause `registry timeout` / `registry timeout.` 不同 trigger→FAIL F2
P25="$WORK/p25"; mkplan "$P25" "2026-12-01T00:00:00Z" "$NONENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" \
  '[{"id":"E1","trigger":"npm ci failed","root_cause":"registry timeout"},{"id":"E2","trigger":"pnpm install failed","root_cause":"registry timeout."}]'
run_gate "$P25"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F2' && printf '%s' "$OUT" | grep -q 'root_cause'; then
  ok 25 "root_cause标点变体归组 → FAIL F2"
else
  bad 25 "期望 FAIL F2 root_cause rc=1, got rc=$RC out=$OUT"
fi

# RF-26 RESEARCH_FOOTING_SKIP=1 → rc0 且输出含 WARN SKIP
P26="$WORK/p26"; mkplan "$P26" "2026-12-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
OUT="$(RESEARCH_FOOTING_SKIP=1 bash "$GATE" "$P26" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'WARN SKIP RESEARCH_FOOTING_SKIP=1'; then
  ok 26 "RESEARCH_FOOTING_SKIP=1 → rc0+WARN SKIP"
else
  bad 26 "期望 rc=0+WARN SKIP RESEARCH_FOOTING_SKIP=1, got rc=$RC out=$OUT"
fi

# RF-27 legacy plan（工程面关键词 + resources 空）→ 默认 SKIP rc0；FORCE_PLANS=1 → rc1 FAIL F1
P27="$WORK/p27"; mkplan "$P27" "2026-11-01T00:00:00Z" "$ENG_REQ" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY" "$EMPTY"
run_gate "$P27"
RC_DEFAULT=$RC; OUT_DEFAULT="$OUT"
OUT="$(RESEARCH_FOOTING_FORCE_PLANS=1 bash "$GATE" "$P27" --enforce 2>&1)"; RC_FORCE=$?
if [ "$RC_DEFAULT" -eq 0 ] && printf '%s' "$OUT_DEFAULT" | grep -q 'SKIP legacy' \
  && [ "$RC_FORCE" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F1'; then
  ok 27 "legacy默认SKIP(rc0) + FORCE_PLANS=1→rc1 FAIL F1"
else
  bad 27 "期望 default rc=0+SKIP legacy, force rc=1+FAIL F1; got default rc=$RC_DEFAULT out=$OUT_DEFAULT | force rc=$RC_FORCE out=$OUT"
fi

printf 'Total: PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
