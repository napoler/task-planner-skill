#!/usr/bin/env bash
# selftest-decision-evidence.sh — 决策证据门行为回归（2026-11-30 task-decision-evidence）
#
# 守护对象（行为级，非静态文本锚）:
#   DE-01 D1: rationale 为空 → FAIL
#   DE-02 D1: rationale 去空白后 < 8 字符 → FAIL
#   DE-03 D2: rationale 无锚 → FAIL
#   DE-04 file:line 有效 → PASS
#   DE-05 file:line 行号越界 → FAIL D2
#   DE-06 [ev:] 有效（face=availability, method/anchor 非空）→ PASS
#   DE-07 [ev:] 指向不存在记录 → FAIL D2
#   DE-08 方向决策仅 file:line → FAIL D3
#   DE-09 方向决策 + [ev:availability] → PASS
#   DE-10 CORR-* 豁免（含 [correction# 标记 + rationale 非空）→ 不触发 D1/D2
#   DE-11 legacy created_at < 2026-12-01 → SKIP rc0
#   DE-12 DECISION_GATE_SKIP=1 → SKIP rc0
#   DE-13 非 object decision 条目 → rc2
#   DE-14 mutation 负控制：有效 file:line 决策被篡改为无锚后必须翻 FAIL
#   DE-15 CORR-* 无 [correction#] 标记 + 空 rationale → FAIL D1（豁免收紧）
#   DE-16 CORR-* 含 [correction#1] + rationale → PASS
#   DE-17 "替代配色方案" + 有效 file:line → PASS（D3 不命中）
#   DE-18 "改用备用通道" 仅 file:line → FAIL D3
#
# 判据: 全部 PASS 时末行 `Total: PASS=<n> FAIL=0`；任一 FAIL → exit 1。
set -uo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

SD="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GATE="$SD/check-decision-evidence.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'DE-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'DE-%s FAIL %s\n' "$1" "$2"; }

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

# 真实锚点文件（file:line 用）
ANCHOR_FILE="$WORK/anchor.txt"
cat > "$ANCHOR_FILE" <<'TXT'
line1
line2
line3
line4
line5
TXT

write_state() { # $1=dir $2=json_body
  local d="$1"
  mkdir -p "$d"
  cat > "$d/plan-state.json"
}

run_gate() { # $1=dir $2=mode -> sets OUT/RC
  OUT="$(bash "$GATE" "$1" "${2:---enforce}" 2>&1)"; RC=$?
}

# base doc helper (python for safe JSON)
mk_doc() { # $1=dir $2=decisions_json $3=extra_json_kv (e.g. ,"evidence_faces":[...])
  local d="$1" decisions="$2" extra="${3:-}"
  mkdir -p "$d"
  cat > "$d/plan-state.json" <<JSON
{
  "schema_version": 1,
  "task_id": "fixture-decision-gate",
  "plan_tier": "standard",
  "execution_lane": "L1",
  "created_at": "2026-12-01T00:00:00Z",
  "updated_at": "2026-12-01T00:00:00Z",
  "requirements": [],
  "goals": [],
  "vcs": [],
  "phases": [],
  "findings": [],
  "audits": [],
  "delegations": [],
  "tags": [],
  "decisions": ${decisions},
  "errors": [],
  "evidence_faces": []
  ${extra}
}
JSON
}

# ── DE-01 D1: rationale 为空 → FAIL ─────────────────────────────────────────
P01="$WORK/p01"
mk_doc "$P01" '[{"id":"D-01","decision":"选 A","rationale":""}]'
run_gate "$P01"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D1' && printf '%s' "$OUT" | grep -q 'D-01'; then
  ok "01" "D1 空 rationale → FAIL"
else
  bad "01" "期望 rc=1+D1, got rc=$RC out=$OUT"
fi

# ── DE-02 D1: rationale 去空白后 < 8 字符 → FAIL ───────────────────────────
P02="$WORK/p02"
mk_doc "$P02" '[{"id":"D-02","decision":"选 A","rationale":"  短  "}]'
run_gate "$P02"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D1'; then
  ok "02" "D1 rationale<8 → FAIL"
else
  bad "02" "期望 rc=1+D1, got rc=$RC out=$OUT"
fi

# ── DE-03 D2: rationale 无锚 → FAIL ─────────────────────────────────────────
P03="$WORK/p03"
mk_doc "$P03" '[{"id":"D-03","decision":"选 A","rationale":"这是一个足够长的依据但是没有锚"}]'
run_gate "$P03"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D2' && printf '%s' "$OUT" | grep -q 'D-03'; then
  ok "03" "D2 无锚 → FAIL"
else
  bad "03" "期望 rc=1+D2, got rc=$RC out=$OUT"
fi

# ── DE-04 file:line 有效 → PASS ─────────────────────────────────────────────
P04="$WORK/p04"
# use absolute path to anchor file
mk_doc "$P04" "[{\"id\":\"D-04\",\"decision\":\"选 A\",\"rationale\":\"依据见 $ANCHOR_FILE:3 的内容\"}]"
run_gate "$P04"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok "04" "file:line 有效 → PASS"
else
  bad "04" "期望 rc=0+PASS, got rc=$RC out=$OUT"
fi

# ── DE-05 file:line 行号越界 → FAIL D2 ──────────────────────────────────────
P05="$WORK/p05"
mk_doc "$P05" "[{\"id\":\"D-05\",\"decision\":\"选 A\",\"rationale\":\"依据见 $ANCHOR_FILE:999 的内容\"}]"
run_gate "$P05"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D2' && printf '%s' "$OUT" | grep -q '越界'; then
  ok "05" "file:line 越界 → FAIL D2"
else
  bad "05" "期望 rc=1+D2+越界, got rc=$RC out=$OUT"
fi

# ── DE-06 [ev:] 有效（face=availability）→ PASS ─────────────────────────────
P06="$WORK/p06"
mkdir -p "$P06"
cat > "$P06/plan-state.json" <<JSON
{
  "schema_version": 1, "task_id": "t", "plan_tier": "standard", "execution_lane": "L1",
  "created_at": "2026-12-01T00:00:00Z", "updated_at": "2026-12-01T00:00:00Z",
  "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [], "audits": [],
  "delegations": [], "tags": [], "errors": [],
  "evidence_faces": [{"id":"ev1","face":"availability","target":"svc","method":"curl -I","anchor":"rc=0;ts=2026-12-01T00:00:00Z;scope=global;out_sha=ab","status":"REACHABLE"}],
  "decisions": [{"id":"D-06","decision":"选方案A","rationale":"探测通过可用 [ev:ev1]"}]
}
JSON
run_gate "$P06"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok "06" "[ev:] 有效 → PASS"
else
  bad "06" "期望 rc=0+PASS, got rc=$RC out=$OUT"
fi

# ── DE-07 [ev:] 指向不存在记录 → FAIL D2 ────────────────────────────────────
P07="$WORK/p07"
mk_doc "$P07" '[{"id":"D-07","decision":"选 A","rationale":"依据见 [ev:nope] 探测记录"}]'
run_gate "$P07"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D2' && printf '%s' "$OUT" | grep -q '不存在'; then
  ok "07" "[ev:] 不存在 → FAIL D2"
else
  bad "07" "期望 rc=1+D2+不存在, got rc=$RC out=$OUT"
fi

# ── DE-08 方向决策仅 file:line → FAIL D3 ────────────────────────────────────
P08="$WORK/p08"
mk_doc "$P08" "[{\"id\":\"D-08\",\"decision\":\"改方案为B\",\"rationale\":\"参考现状 $ANCHOR_FILE:2 决定调整\"}]"
run_gate "$P08"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D3' && printf '%s' "$OUT" | grep -q 'D-08'; then
  ok "08" "方向决策仅 file:line → FAIL D3"
else
  bad "08" "期望 rc=1+D3, got rc=$RC out=$OUT"
fi

# ── DE-09 方向决策 + [ev:availability] → PASS ───────────────────────────────
P09="$WORK/p09"
mkdir -p "$P09"
cat > "$P09/plan-state.json" <<JSON
{
  "schema_version": 1, "task_id": "t", "plan_tier": "standard", "execution_lane": "L1",
  "created_at": "2026-12-01T00:00:00Z", "updated_at": "2026-12-01T00:00:00Z",
  "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [], "audits": [],
  "delegations": [], "tags": [], "errors": [],
  "evidence_faces": [{"id":"ev2","face":"availability","target":"api","method":"probe","anchor":"rc=1;ts=2026-12-01T00:00:00Z;scope=global;out_sha=ab","status":"UNREACHABLE"}],
  "decisions": [{"id":"D-09","decision":"降级改用备用方案","rationale":"探测不可达触发降级 [ev:ev2]"}]
}
JSON
run_gate "$P09"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok "09" "方向决策+[ev:availability] → PASS"
else
  bad "09" "期望 rc=0+PASS, got rc=$RC out=$OUT"
fi

# ── DE-10 CORR-* 豁免（结构化：含 correction# 标记 + rationale 非空）→ PASS ──
P10="$WORK/p10"
mk_doc "$P10" '[{"id":"CORR-1","decision":"自动纠正","rationale":"[correction#1] 用户指出方向错误，已登记纠正"}]'
run_gate "$P10"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS' && printf '%s' "$OUT" | grep -q 'exempted=1'; then
  ok "10" "CORR-* 结构化豁免 → PASS"
else
  bad "10" "期望 rc=0+PASS+exempted=1, got rc=$RC out=$OUT"
fi

# ── DE-11 legacy created_at < 2026-12-01 → SKIP rc0 ────────────────────────
P11="$WORK/p11"
mkdir -p "$P11"
cat > "$P11/plan-state.json" <<JSON
{
  "schema_version": 1, "task_id": "t", "plan_tier": "standard", "execution_lane": "L1",
  "created_at": "2026-11-01T00:00:00Z", "updated_at": "2026-11-01T00:00:00Z",
  "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [], "audits": [],
  "delegations": [], "tags": [], "errors": [], "evidence_faces": [],
  "decisions": [{"id":"D-11","decision":"坏决策","rationale":""}]
}
JSON
run_gate "$P11"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP' && printf '%s' "$OUT" | grep -q 'legacy'; then
  ok "11" "legacy created_at<2026-12-01 → SKIP"
else
  bad "11" "期望 rc=0+SKIP legacy, got rc=$RC out=$OUT"
fi

# ── DE-12 DECISION_GATE_SKIP=1 → SKIP rc0 ───────────────────────────────────
P12="$WORK/p12"
mk_doc "$P12" '[{"id":"D-12","decision":"坏","rationale":""}]'
OUT="$(DECISION_GATE_SKIP=1 bash "$GATE" "$P12" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'SKIP'; then
  ok "12" "DECISION_GATE_SKIP=1 → SKIP"
else
  bad "12" "期望 rc=0+SKIP, got rc=$RC out=$OUT"
fi

# ── DE-13 非 object decision 条目 → rc2 ─────────────────────────────────────
P13="$WORK/p13"
mk_doc "$P13" '["not-an-object"]'
run_gate "$P13"
if [ "$RC" -eq 2 ] && printf '%s' "$OUT" | grep -q '输入错误'; then
  ok "13" "非 object decision → rc2"
else
  bad "13" "期望 rc=2+输入错误, got rc=$RC out=$OUT"
fi

# ── DE-14 mutation 负控制：有效锚被篡改为无锚后必须翻 FAIL ──────────────────
P14="$WORK/p14"
mk_doc "$P14" "[{\"id\":\"D-14\",\"decision\":\"选 A\",\"rationale\":\"依据见 $ANCHOR_FILE:1 的内容\"}]"
run_gate "$P14"
RC_BEFORE=$RC
# mutation: remove anchor
python3 - "$P14/plan-state.json" <<'PY'
import json, sys
p=sys.argv[1]
d=json.load(open(p))
d['decisions'][0]['rationale']='这是一个足够长的依据但是没有锚'
json.dump(d, open(p,'w'), ensure_ascii=False)
PY
run_gate "$P14"
if [ "$RC_BEFORE" -eq 0 ] && [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D2'; then
  ok "14" "mutation 负控制：去锚后翻 FAIL D2"
else
  bad "14" "期望 before=0 after=1+D2, got before=$RC_BEFORE after=$RC out=$OUT"
fi

# ── DE-15 CORR-* 无 [correction#] 标记 + 空 rationale → FAIL D1 ──────────────
P15="$WORK/p15"
mk_doc "$P15" '[{"id":"CORR-99","decision":"改用备用方案","rationale":""}]'
run_gate "$P15"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D1' && printf '%s' "$OUT" | grep -q 'CORR-99'; then
  ok "15" "CORR-99 无correction标记+空rationale → FAIL D1"
else
  bad "15" "期望 rc=1+D1+CORR-99, got rc=$RC out=$OUT"
fi

# ── DE-16 CORR-* 含 [correction#1] + rationale → PASS ────────────────────────
P16="$WORK/p16"
mk_doc "$P16" '[{"id":"CORR-1","decision":"自动纠正方向","rationale":"[correction#1] 已按用户反馈纠正，见记录"}]'
run_gate "$P16"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS' && printf '%s' "$OUT" | grep -q 'exempted=1'; then
  ok "16" "CORR-1 含correction标记+rationale → PASS"
else
  bad "16" "期望 rc=0+PASS+exempted=1, got rc=$RC out=$OUT"
fi

# ── DE-17 "替代配色方案" + 有效 file:line → PASS（D3 不命中）──────────────────
P17="$WORK/p17"
mk_doc "$P17" "[{\"id\":\"D-17\",\"decision\":\"选择替代配色方案\",\"rationale\":\"依据设计稿 $ANCHOR_FILE:2 采用新配色\"}]"
run_gate "$P17"
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok "17" "替代配色方案+有效file:line → PASS（D3不误伤）"
else
  bad "17" "期望 rc=0+PASS, got rc=$RC out=$OUT"
fi

# ── DE-18 "改用备用通道" 仅 file:line → FAIL D3 ──────────────────────────────
P18="$WORK/p18"
mk_doc "$P18" "[{\"id\":\"D-18\",\"decision\":\"改用备用通道\",\"rationale\":\"参考现状 $ANCHOR_FILE:2 决定切换\"}]"
run_gate "$P18"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D3' && printf '%s' "$OUT" | grep -q 'D-18'; then
  ok "18" "改用备用通道+仅file:line → FAIL D3"
else
  bad "18" "期望 rc=1+D3, got rc=$RC out=$OUT"
fi

# ── DE-19 "改为备用方案" + 仅 file:line → FAIL D3 ─────────────────────────────
P19="$WORK/p19"
mk_doc "$P19" "[{\"id\":\"D-19\",\"decision\":\"改为备用方案\",\"rationale\":\"参考现状 $ANCHOR_FILE:2 决定调整\"}]"
run_gate "$P19"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D3' && printf '%s' "$OUT" | grep -q 'D-19'; then
  ok "19" "改为备用方案+仅file:line → FAIL D3"
else
  bad "19" "期望 rc=1+D3, got rc=$RC out=$OUT"
fi

# ── DE-20 "切换成备用通道" + 仅 file:line → FAIL D3 ───────────────────────────
P20="$WORK/p20"
mk_doc "$P20" "[{\"id\":\"D-20\",\"decision\":\"切换成备用通道\",\"rationale\":\"参考现状 $ANCHOR_FILE:2 决定调整\"}]"
run_gate "$P20"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D3' && printf '%s' "$OUT" | grep -q 'D-20'; then
  ok "20" "切换成备用通道+仅file:line → FAIL D3"
else
  bad "20" "期望 rc=1+D3, got rc=$RC out=$OUT"
fi

# ── DE-21 DECISION_GATE_SKIP=1 → rc0 且输出含 WARN SKIP DECISION_GATE_SKIP=1 ─
P21="$WORK/p21"
mk_doc "$P21" '[{"id":"D-21","decision":"坏","rationale":""}]'
OUT="$(DECISION_GATE_SKIP=1 bash "$GATE" "$P21" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'WARN SKIP DECISION_GATE_SKIP=1'; then
  ok "21" "DECISION_GATE_SKIP=1 → rc0+WARN SKIP"
else
  bad "21" "期望 rc=0+WARN SKIP DECISION_GATE_SKIP=1, got rc=$RC out=$OUT"
fi

# ── DE-22 legacy 默认 SKIP；FORCE_PLANS=1 → rc1 FAIL D1 ──────────────────────
P22="$WORK/p22"
mkdir -p "$P22"
cat > "$P22/plan-state.json" <<JSON
{
  "schema_version": 1, "task_id": "t", "plan_tier": "standard", "execution_lane": "L1",
  "created_at": "2026-11-01T00:00:00Z", "updated_at": "2026-11-01T00:00:00Z",
  "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [], "audits": [],
  "delegations": [], "tags": [], "errors": [], "evidence_faces": [],
  "decisions": [{"id":"D-22","decision":"坏决策","rationale":""}]
}
JSON
run_gate "$P22"
RC_DEFAULT=$RC; OUT_DEFAULT="$OUT"
OUT="$(DECISION_GATE_FORCE_PLANS=1 bash "$GATE" "$P22" --enforce 2>&1)"; RC_FORCE=$?
if [ "$RC_DEFAULT" -eq 0 ] && printf '%s' "$OUT_DEFAULT" | grep -q 'SKIP' && printf '%s' "$OUT_DEFAULT" | grep -q 'legacy' \
  && [ "$RC_FORCE" -eq 1 ] && printf '%s' "$OUT" | grep -q 'D1' && printf '%s' "$OUT" | grep -q 'FAIL'; then
  ok "22" "legacy默认SKIP(rc0) + FORCE_PLANS=1→rc1 FAIL D1"
else
  bad "22" "期望 default rc=0+SKIP legacy, force rc=1+FAIL D1; got default rc=$RC_DEFAULT out=$OUT_DEFAULT | force rc=$RC_FORCE out=$OUT"
fi

printf 'Total: PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
