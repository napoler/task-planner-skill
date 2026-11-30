#!/bin/bash
# Verify Contract runner for task-skill-compliance-audit-20261129
# 用法: bash verify-vcs.sh <vc1|vc2|...|vc9|all>
# 退出码: 0=PASS 1=FAIL 2=输入异常
set -uo pipefail

ROOT="/mnt/data/dev/task-planner-skill"
PD="$ROOT/plans/task-skill-compliance-audit-20261129"
MATRIX="$PD/compliance-matrix.tsv"
REPORT="$PD/audit-report.md"
HIST="$PD/history-recheck.md"
DEFECTS="$PD/defects-P0-P1.md"
DEPLOY="$PD/deploy-reconciliation.tsv"
EVID="$PD/evidence-recheck.tsv"
FOLLOWUP_PLAN="$ROOT/plans/task-skill-step-followup-20261129/task_plan.md"
# 本轮观测点锁定的在途计划哈希（2026-11-29 07:10；该计划已被并发会话完成并归档到 plans/archive/，见 D5/D6）
FOLLOWUP_PLAN="$ROOT/plans/archive/task-skill-step-followup-20261129/task_plan.md"
FOLLOWUP_SHA="76883808b7e10aa645e35629f7b30cf7f329a7074650253fee0e0ba071a1be15"

pass() { echo "PASS $1: $2"; return 0; }
fail() { echo "FAIL $1: $2"; return 1; }
need() { [ -f "$1" ] || { echo "INPUT_MISSING $1"; return 2; }; }

vc1() {
  need "$MATRIX" || return 2
  local n empty
  n=$(tail -n +2 "$MATRIX" | grep -c .)
  # 每行必须含 11 个 TAB 分隔的列（12 列），空列由调用方以 N/A 填充
  empty=$(tail -n +2 "$MATRIX" | awk -F'\t' 'NF>0 && NF<12 {c++} END{print c+0}')
  [ "$n" -eq 33 ] || { fail vc1 "matrix rows=$n (expect 33)"; return 1; }
  [ "$empty" -eq 0 ] || { fail vc1 "rows with <12 columns=$empty"; return 1; }
  pass vc1 "matrix 33 rows, 12 columns each"
}

vc2() {
  need "$EVID" || return 2
  local n ok
  n=$(tail -n +2 "$EVID" | grep -c .)
  ok=$(tail -n +2 "$EVID" | awk -F'\t' '$0 !~ /REPRODUCED/ {c++} END{print c+0}')
  [ "$n" -ge 5 ] || { fail vc2 "evidence recheck rows=$n (<5)"; return 1; }
  [ "$ok" -eq 0 ] || { fail vc2 "evidence rows without REPRODUCED=$ok"; return 1; }
  pass vc2 "5+ evidence rows reproduced"
}

vc3() {
  need "$HIST" || return 2
  local n
  n=$(grep -cE '^\| (AUD-|DEF-)' "$HIST")
  [ "$n" -eq 38 ] || { fail vc3 "history rows=$n (expect 38)"; return 1; }
  pass vc3 "38 historical defects rechecked"
}

vc4() {
  need "$DEFECTS" || return 2
  # 每张卡以 "### <ID>" 开始，必须含十个字段标签
  local cards missing=0 f
  cards=$(grep -c '^### ' "$DEFECTS")
  [ "$cards" -ge 1 ] || { fail vc4 "no defect cards"; return 1; }
  for f in '证据锚' '取证命令' '原始结果' '根因' '风险' '改法' '复验命令' '回滚' '级别' '状态'; do
    local c
    c=$(grep -c "$f" "$DEFECTS")
    [ "$c" -ge "$cards" ] || missing=$((missing+1))
  done
  [ "$missing" -eq 0 ] || { fail vc4 "field labels below card count: missing_fields=$missing"; return 1; }
  pass vc4 "P0/P1 cards=$cards with 10 fields"
}

vc5() {
  need "$DEPLOY" || return 2
  local n
  n=$(tail -n +2 "$DEPLOY" | grep -c .)
  [ "$n" -eq 165 ] || { fail vc5 "deploy rows=$n (expect 165)"; return 1; }
  pass vc5 "5x33 deployment rows"
}

vc6() {
  local dirty
  dirty=$(git -C "$ROOT" status --porcelain -- skills | grep -c . )
  [ "$dirty" -eq 0 ] || { fail vc6 "skills/ dirty files=$dirty"; return 1; }
  pass vc6 "skills/ untouched"
}

vc7() {
  need "$MATRIX" || return 2
  need "$REPORT" || return 2
  need "$DEFECTS" || return 2
  local fails declared cards total
  fails=$(tail -n +2 "$MATRIX" | awk -F'\t' '{for(i=2;i<=NF;i++) if($i ~ /FAIL/) {c++; break}} END{print c+0}')
  declared=$(grep -oE 'MATRIX_FAIL_ROWS=[0-9]+' "$REPORT" | tail -1 | cut -d= -f2)
  [ -n "$declared" ] || { fail vc7 "report lacks MATRIX_FAIL_ROWS=<n>"; return 1; }
  [ "$fails" -eq "$declared" ] || { fail vc7 "matrix FAIL rows=$fails != report MATRIX_FAIL_ROWS=$declared"; return 1; }
  cards=$(grep -c '^### ' "$DEFECTS")
  total=$(grep -oE 'TOTAL_DEFECTS=[0-9]+' "$REPORT" | tail -1 | cut -d= -f2)
  [ -n "$total" ] || { fail vc7 "report lacks TOTAL_DEFECTS=<n>"; return 1; }
  [ "$cards" -eq "$total" ] || { fail vc7 "defect cards=$cards != report TOTAL_DEFECTS=$total"; return 1; }
  pass vc7 "matrix FAIL rows == $fails; defect cards == $cards"
}

vc8() {
  need "$REPORT" || return 2
  local k
  for k in '用户需求原文' '已完成事项' '产出文件清单' '遗留问题' '下一步建议' 'W1' 'W2' 'W3' 'W4' 'W5' 'Scope Lock'; do
    grep -q "$k" "$REPORT" || { fail vc8 "report missing: $k"; return 1; }
  done
  pass vc8 "G1 anchor + S58 four fields + W1-W5 present"
}

vc9() {
  need "$FOLLOWUP_PLAN" || return 2
  local sha
  sha=$(sha256sum "$FOLLOWUP_PLAN" | cut -d' ' -f1)
  [ "$sha" = "$FOLLOWUP_SHA" ] || { fail vc9 "followup plan changed: $sha"; return 1; }
  pass vc9 "followup plan untouched"
}

case "${1:-all}" in
  vc1) vc1 ;;
  vc2) vc2 ;;
  vc3) vc3 ;;
  vc4) vc4 ;;
  vc5) vc5 ;;
  vc6) vc6 ;;
  vc7) vc7 ;;
  vc8) vc8 ;;
  vc9) vc9 ;;
  all)
    rc=0
    for f in vc1 vc2 vc3 vc4 vc5 vc6 vc7 vc8 vc9; do $f || rc=1; done
    exit $rc
    ;;
  *) echo "usage: $0 <vc1..vc9|all>"; exit 2 ;;
esac
