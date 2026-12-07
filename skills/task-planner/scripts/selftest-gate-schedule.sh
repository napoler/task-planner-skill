#!/usr/bin/env bash
# selftest-gate-schedule.sh — 检查排期表六道门接线端到端判别 + 去接线变异负控制
#
# What: 逐行消费 config/gate-schedule.tsv（TAB 五列，# 行跳过），在 /tmp 三层 scripts 夹具里真跑：
#   T01 调研门：无 resources 的 add --section phases → rc=3；补 resources → rc=0；
#   T02 完成门：rc=1 桩 check-complete.sh → set outcome=COMPLETE → rc=3；
#   T03 降级门：progress.md 含「门脚本缺失（fail-open」痕迹 → check-complete.sh rc=1；
#   T04 verdict 门：verification.md BLOCKED 无 confirmed → check-complete.sh rc=1；
#   T05 审计门：静态断言 audit-gate 调用行号早于写 .plan-attestation；
#   T06 waiver-log：record authorized=false → summary 显示「未授权 1 项」。
#   变异负控制：T01/T02 删夹具 planctl.py 门调用、T03/T04 删夹具 check-complete.sh 门调用，
#   同一场景必须由「拦截」变「放行」；否则测试自身无效，该 T 项 FAIL。
# Why: 缺陷13：去接线即失败——既有 selftest 只测检查脚本本身，无法发现「脚本写了但没接上」。
#   每道真跑门配一份去接线副本，使「删调用仍 PASS」的假绿测试无法混过 VC7。
# 退出码 0=全 PASS / 1=任一 FAIL / 2=夹具搭建失败（非断言失败）。
set -uo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL="$(cd "$SRC/.." && pwd)"
SCHED="$SKILL/config/gate-schedule.tsv"
PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf '[PASS] %s\n' "$1"; }
bad() { FAIL=$((FAIL+1)); printf '[FAIL] %s\n' "$1" >&2; }
eq()  { if [ "$2" = "$3" ]; then ok "$1 (实际=$2)"; else bad "$1 (实际=$2 / 期望=$3)"; fi; }
has() { case "$2" in *"$3"*) ok "$1 (命中: $3)";; *) bad "$1 (未命中: $3)";; esac; }
absent() { if grep -qF "$2" "$1"; then bad "$1 仍含 $2（变异未生效）"; else ok "$1 已删 $2"; fi; }
die() { echo "[gs] rc2: $1（夹具 $WORK）" >&2; exit 2; }
WORK="$(mktemp -d "${TMPDIR:-/tmp}/gs-selftest.XXXXXX")" || exit 2
trap 'rm -rf "$WORK"' EXIT
[ -r "$SCHED" ] || die "排期表不可读: $SCHED"

# 逐行消费排期表（含注释/空行判定），六门各行必须存在，否则本 selftest 覆盖不全。
ROWS=0; declare -A GMAP
while IFS=$'\t' read -r gate cp mode prot fail || [ -n "${gate:-}" ]; do
  case "$gate" in ''|\#*) continue;; esac
  ROWS=$((ROWS+1)); GMAP["$gate"]="$cp"
  printf '[SCHED] %s | %s | %s\n' "$gate" "$cp" "$mode"
done < "$SCHED"
# [2026-12-07 task-satellite-migration-20261207] 规则门行随脚本迁至卫星排期；核心只断言留驻门行。
for k in 'check-complete.sh' 'check-gate-degraded.sh' \
         'check-verdict.sh' 'waiver-log.sh'; do
  if [ -n "${GMAP[$k]:-}" ]; then ok "SCHED 行存在: $k"; else bad "SCHED 缺行: $k"; fi
done
printf '[SCHED] 消费数据行=%s\n' "$ROWS"

# 三层夹具 <root>/skills/task-planner/scripts（planctl / check-complete 均按 BASH_SOURCE 定位）。
make_root() { mkdir -p "$1/skills/task-planner" "$1/tmp" || die "建目录 $1";
  cp -R "$SKILL/." "$1/skills/task-planner/" || die "复制技能到 $1"
  # [2026-12-07 task-satellite-migration-20261207] 规则门实现已迁卫星技能：核心转发壳需同级卫星可达，
  # 否则夹具内转发目标缺失 rc=2 会污染接线判定（非被测核心逻辑）。
  for _sat in "$SKILL/../plan-research-router" "$SKILL/../verification-gate" "$SKILL/../task-discipline" \
              "$SKILL/../task-drift-guard" "$SKILL/../task-dispatch" "$SKILL/../authority-ledger" \
              "$SKILL/../plan-history-recall" "$SKILL/../plan-template-kit" "$SKILL/../workflow-model-tiers" \
              "$SKILL/../lean-refine" "$SKILL/../context-corrector"; do
    [ -d "$_sat" ] && cp -R "$_sat" "$1/skills/" 2>/dev/null || true
  done; }
A="$WORK/wired"; make_root "$A"; AS="$A/skills/task-planner/scripts"; P="$A/plans/gs"
mkdir -p "$P" || die "建计划目录 $P"
python3 "$AS/planctl.py" init --plan-dir "$P" --task-id GS-VC7 --tier standard --lane L1 \
  >"$WORK/setup.out" 2>"$WORK/setup.err" || die "init"
python3 "$AS/planctl.py" add --plan-dir "$P" --section requirements \
  --json '{"id":"R1","text":"实现接口并登记来源","type":"手段","vc":[],"tags":[]}' \
  >>"$WORK/setup.out" 2>>"$WORK/setup.err" || die "add requirements"
python3 "$AS/planctl.py" render --plan-dir "$P" >>"$WORK/setup.out" 2>>"$WORK/setup.err" || die "render"
printf 'anchor line\n' > "$A/anchor.md"
RES="{\"id\":\"S1\",\"locator\":\"$A/anchor.md:1\"}"
PH='{"id":"P1","name":"阶段一","status":"pending","s_units":[],"v_checks":[],"tags":[],"started":""}'
PM='{"id":"PM","name":"变异阶段","status":"pending","s_units":[],"v_checks":[],"tags":[],"started":""}'

# T01 接线在：无 resources → 调研门拦截 rc=3；补 resources → 放行 rc=0。
python3 "$AS/planctl.py" add --plan-dir "$P" --section phases --json "$PH" \
  >"$WORK/t01a.out" 2>"$WORK/t01a.err"; T1A=$?
eq "T01 无 resources rc" "$T1A" 3
has "T01 stderr FAIL F1" "$(cat "$WORK/t01a.err")" '[research-gate] FAIL F1'
python3 "$AS/planctl.py" add --plan-dir "$P" --section resources --json "$RES" \
  >>"$WORK/setup.out" 2>>"$WORK/setup.err" || die "add resources"
python3 "$AS/planctl.py" add --plan-dir "$P" --section phases --json "$PH" \
  >"$WORK/t01b.out" 2>"$WORK/t01b.err"; T1B=$?
eq "T01 补 resources rc" "$T1B" 0
printf '[T01] 接线在→无资源拦截 rc=%s / 补资源放行 rc=%s | %s\n' "$T1A" "$T1B" \
  "$(grep -m1 -F '[research-gate] FAIL F1' "$WORK/t01a.err" || true)"

# M1 去接线：快照接线夹具 → 删 add phases 入口的 _research_footing_gate 调用 → 同场景放行。
M1="$WORK/m1"; cp -R "$A" "$M1" || die "快照 M1"; M1S="$M1/skills/task-planner/scripts"
sed -i 's|_research_footing_gate(plan, doc, "add --section phases")|0|' "$M1S/planctl.py"
absent "$M1S/planctl.py" '_research_footing_gate(plan, doc, "add --section phases")'
python3 "$M1S/planctl.py" delete --plan-dir "$M1/plans/gs" --section resources --id S1 \
  >/dev/null 2>&1 || die "M1 delete resources"
python3 "$M1S/planctl.py" add --plan-dir "$M1/plans/gs" --section phases --json "$PM" \
  >"$WORK/m1.out" 2>"$WORK/m1.err"; M1RC=$?
eq "M1 去接线同场景 rc（应放行）" "$M1RC" 0
if [ "$T1A" -ne 0 ] && [ "$M1RC" -eq 0 ]; then ok "T01 变异负控制：接线在拦截→删调用放行";
else bad "T01 变异负控制失效：接线在 rc=$T1A / 去接线 rc=$M1RC"; fi

# T02 接线在：rc=1 门桩 → set outcome=COMPLETE 被拒 rc=3。
cat > "$AS/check-complete.sh" <<'STUB'
#!/usr/bin/env bash
echo '[completion-gate] STUB rc=1'
exit 1
STUB
chmod +x "$AS/check-complete.sh" || die "chmod 门桩"
python3 "$AS/planctl.py" set --plan-dir "$P" --field outcome --value '{"result":"COMPLETE"}' \
  >"$WORK/t02.out" 2>"$WORK/t02.err"; T2=$?
eq "T02 set COMPLETE rc" "$T2" 3
has "T02 stderr 门桩调用标记" "$(cat "$WORK/t02.err")" '[completion-gate] STUB rc=1'
printf '[T02] 接线在→拦截 rc=%s | %s\n' "$T2" "$(grep -m1 -F '[completion-gate] STUB' "$WORK/t02.err" || true)"
M2="$WORK/m2"; cp -R "$A" "$M2" || die "快照 M2"; M2S="$M2/skills/task-planner/scripts"
sed -i 's|_completion_gate(plan, value, force=.*|0|' "$M2S/planctl.py"
absent "$M2S/planctl.py" '_completion_gate(plan, value'
python3 "$M2S/planctl.py" set --plan-dir "$M2/plans/gs" --field outcome \
  --value '{"result":"COMPLETE"}' >"$WORK/m2.out" 2>"$WORK/m2.err"; M2RC=$?
eq "M2 去接线同场景 rc（应放行）" "$M2RC" 0
if [ "$T2" -ne 0 ] && [ "$M2RC" -eq 0 ]; then ok "T02 变异负控制：接线在拦截→删调用放行";
else bad "T02 变异负控制失效：接线在 rc=$T2 / 去接线 rc=$M2RC"; fi

# T03/T04 终验夹具：真 check-complete.sh 跑到 S25 审计段（跳过无关内置步骤门）。
run_complete() { local r="$1"; ( cd "$r" && TMPDIR="$r/tmp" TASK_PLANNER_BUILTIN_ENFORCE=off \
  CLAUDE_SESSION_ID= ZCODE_SESSION_ID=gs-selftest \
  bash "$r/skills/task-planner/scripts/check-complete.sh" "$r/plans/t-gs/task_plan.md" \
  </dev/null >"$r/out" 2>"$r/err" ); RC=$?; return "$RC"; }
make_plan() { local r="$1" d="$1/plans/t-gs"; mkdir -p "$d" || die "建计划 $d";
  printf '# Task Plan: t-gs\n- **Status:** in_progress\n\n### Phase 1: fixture\n\n- **Status:** complete\n- [x] 构造夹具\n' > "$d/task_plan.md"
  printf '# Findings\n- 结论一：接线回归专用夹具。\n- 结论二：无外部依赖。\n- 结论三：仅测试用途。\n' > "$d/findings.md"
  # 3-File Gate 要求 progress.md ≥3 实质行，否则门链提前 FAIL 掩盖被测的降级/裁决门。
  printf '%s\n' '- 步骤一：构造夹具。' '- 步骤二：跑终验。' '- 步骤三：核对汇总。' > "$d/progress.md"
  printf '%s\n' '{"schema_version":1,"task_id":"t-gs","plan_tier":"standard","execution_lane":"L1","created_at":"2026-12-03T00:00:00Z","updated_at":"2026-12-03T00:00:00Z","requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],"decisions":[],"evidence_faces":[]}' > "$d/plan-state.json"; }
C="$WORK/comp"; make_root "$C"; make_plan "$C"
printf '%s\n' '- [plan] 门脚本缺失（fail-open 降级放行，门未实际执行）' >> "$C/plans/t-gs/progress.md"
run_complete "$C"; T3=$?
eq "T03 降级痕迹 rc" "$T3" 1
has "T03 stderr 终验 FAIL" "$(cat "$C/err")" '[gate-degraded] ✗ 终验 FAIL'
printf '[T03] 接线在→拦截 rc=%s | %s\n' "$T3" "$(grep -m1 -F '[gate-degraded] ✗ 终验 FAIL' "$C/err" || true)"
M3="$WORK/m3"; cp -R "$C" "$M3" || die "快照 M3"
# [2026-12-03 S39] 锚点迁移：_cc_gd_out= 随 S25 收尾段机械搬至 lib/cc-final-gates.sh
sed -i 's|^[[:space:]]*_cc_gd_out=.*|        :|' "$M3/skills/task-planner/scripts/lib/cc-final-gates.sh"
absent "$M3/skills/task-planner/scripts/lib/cc-final-gates.sh" '_cc_gd_out='
run_complete "$M3"; M3RC=$?
eq "M3 去接线同场景 rc（应放行）" "$M3RC" 0
if [ "$T3" -ne 0 ] && [ "$M3RC" -eq 0 ]; then ok "T03 变异负控制：接线在拦截→删调用放行";
else bad "T03 变异负控制失效：接线在 rc=$T3 / 去接线 rc=$M3RC"; fi

D="$WORK/verdict"; cp -R "$C" "$D" || die "快照 D"
printf '%s\n' '- 步骤一：构造夹具。' '- 步骤二：跑终验。' '- 步骤三：核对汇总（无门标记）。' > "$D/plans/t-gs/progress.md"
printf '%s\n' 'outcome: BLOCKED' > "$D/plans/t-gs/verification.md"
run_complete "$D"; T4=$?
eq "T04 BLOCKED 无确认 rc" "$T4" 1
has "T04 stderr verdict FAIL" "$(cat "$D/err")" '[verdict] ✗ 终验 FAIL'
printf '[T04] 接线在→拦截 rc=%s | %s\n' "$T4" "$(grep -m1 -F '[verdict] ✗' "$D/err" || true)"
M4="$WORK/m4"; cp -R "$D" "$M4" || die "快照 M4"
# [2026-12-03 S39] 锚点迁移：_cc_v_out= 随 S25 收尾段机械搬至 lib/cc-final-gates.sh
sed -i 's|^[[:space:]]*_cc_v_out=.*|        :|' "$M4/skills/task-planner/scripts/lib/cc-final-gates.sh"
absent "$M4/skills/task-planner/scripts/lib/cc-final-gates.sh" '_cc_v_out='
run_complete "$M4"; M4RC=$?
eq "M4 去接线同场景 rc（应放行）" "$M4RC" 0
if [ "$T4" -ne 0 ] && [ "$M4RC" -eq 0 ]; then ok "T04 变异负控制：接线在拦截→删调用放行";
else bad "T04 变异负控制失效：接线在 rc=$T4 / 去接线 rc=$M4RC"; fi

# T05 审计门静态接线：调用行早于写 attestation 行（端到端门链过重，按行号判别）。
AG=$(grep -n -m1 -F 'ag_out="$(bash "$agc"' "$SRC/attest-plan.sh" | cut -d: -f1)
WR=$(grep -n -m1 -F '> "$attest_file"' "$SRC/attest-plan.sh" | cut -d: -f1)
if [ -n "$AG" ] && [ -n "$WR" ] && [ "$AG" -lt "$WR" ]; then
  ok "T05 audit-gate 调用在写 .plan-attestation 之前 (调用=$AG / 写=$WR)"
else bad "T05 audit-gate 接线/行号异常 (调用=${AG:-N/A} / 写=${WR:-N/A})"; fi
printf '[T05] 行号: audit-gate 调用=%s / 写 .plan-attestation=%s\n' "${AG:-N/A}" "${WR:-N/A}"

# T06 豁免账本：无用户裁决变量 → authorized=false → summary 汇总未授权 1 项。
W6="$WORK/waiver"; mkdir -p "$W6" || die "建 T06 目录"
bash "$SRC/lib/waiver-log.sh" record --plan-dir "$W6" --gate check-complete.sh \
  --kind FAILOPEN --via GS_SELFTEST_UNAUTH >"$WORK/t06.out" 2>"$WORK/t06.err"
AUTH="$(grep -o '"authorized":[^,}]*' "$W6/gate-waivers.jsonl" 2>/dev/null | head -1)"
eq "T06 authorized" "$AUTH" '"authorized":false'
S6="$(bash "$SRC/lib/waiver-log.sh" summary --plan-dir "$W6" 2>&1)"
has "T06 summary 未授权计数" "$S6" '未授权 1 项'
printf '[T06] %s | %s\n' "$AUTH" "$(printf '%s\n' "$S6" | grep -m1 '未授权' || true)"

printf 'Total: %s PASS=%s FAIL=%s (T01-T06 + 4 去接线变异负控制)\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
printf '[gs] 夹具路径（退出后清理）: %s\n' "$WORK"
[ "$FAIL" -eq 0 ] || exit 1
exit 0
