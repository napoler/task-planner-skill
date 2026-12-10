#!/usr/bin/env bash
# selftest-decision-recall.sh — DECISION-RECALL 门正负控制（T1-T17）
# What: mktemp 沙箱构造迷你 plan-dir；覆盖召回卡结构、跨计划否定触发、候选↔否锚独立命中、
#       逐字锚伪造、极性词表同源、末条 flush 等正负控制；失败形态均来自真实事故抽象。
# Why:  事故形态=否定裁决留在另一份计划专档里没被召回，已否方案自报 LEGAL 仍被当作正确
#       候选呈给用户；只测「卡自洽」的假绿不能证明门有效，故用判别性负控制。
# Usage: bash selftest-decision-recall.sh
# Exit:  0=全部通过 / 1=存在 FAIL
set -euo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GATE="$SCRIPT_DIR/check-decision-recall.sh"
PY="$SCRIPT_DIR/decision-recall.py"
TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT
PASS_N=0
FAIL_N=0

# [2026-12-11 task-gate-restore-20261211] 接线静态断言（对齐 selftest-effectiveness T16/T17 形态）：
#   迁移曾摘除 check-complete 的 decision-recall shell-out 而本 selftest 只测门本体未测接线，无人拦。
#   恢复后必须在核心 check-complete 命中关键 FAIL 分支；再次被摘即本断言红。
WIRE_CHECK_COMPLETE="$CORE_SCRIPTS/check-complete.sh"
if [ -f "$WIRE_CHECK_COMPLETE" ] && grep -qF 'decision-recall-gate] FAIL: 历史裁决召回/否定锚门未通过' "$WIRE_CHECK_COMPLETE"; then
  PASS_N=$((PASS_N + 1)); printf 'ok   DECISION-RECALL 接线: check-complete.sh 含关键 FAIL 分支\n'
else
  FAIL_N=$((FAIL_N + 1)); printf 'FAIL DECISION-RECALL 接线: check-complete.sh 缺 decision-recall shell-out FAIL 分支\n'
fi

check_rc() {
  local desc="$1" want="$2" got="$3"
  if [ "$want" = "$got" ]; then
    printf 'PASS %s (rc=%s)\n' "$desc" "$got"; PASS_N=$((PASS_N + 1))
  else
    printf 'FAIL %s (want rc=%s got rc=%s)\n' "$desc" "$want" "$got"; FAIL_N=$((FAIL_N + 1))
  fi
}
check_txt() {
  local desc="$1" needle="$2" hay="$3"
  if printf '%s\n' "$hay" | grep -qF -- "$needle"; then
    printf 'PASS %s\n' "$desc"; PASS_N=$((PASS_N + 1))
  else
    printf 'FAIL %s (missing: %s)\n' "$desc" "$needle"; FAIL_N=$((FAIL_N + 1))
  fi
}
run_gate() { local rc=0; bash "$GATE" "$FIX" >"$TMPD/out" 2>&1 || rc=$?; printf '%s' "$rc"; }
out() { cat "$TMPD/out"; }

FIX="$TMPD/proj/plans/P1"
mkdir -p "$FIX" "$TMPD/proj/plans/P2" "$TMPD/proj/authority"
printf '## #1 | 2026-12-07 | 用户纠正\n> 不要使用无信息量机械标记，必须明确指认角色。\n' > "$FIX/user-session-log.md"
printf '## #1 | 2026-12-05 | 用户新需求\n> 必须逐句指认角色。\n' > "$TMPD/proj/plans/P2/user-session-log.md"
printf '{"topic":"forbidden","quote":"禁止倒退式重提","status":"active"}\n' > "$TMPD/proj/authority/auth-forbidden.jsonl"
FINDINGS="$FIX/findings.md"

CARD="$(cat <<'EOF'
- [correct:c1] 方案把明确指认降级为机械标记
- [decision-recall:c1] 历史裁决召回卡
  - scan_manifest: uslogs=2 authority=checked
  - anchor@POSITIVE: source=plans/P2/user-session-log.md#1 | quote=必须逐句指认角色。
  - anchor@NEGATIVE: source=plans/P1/user-session-log.md#1 | quote=不要使用无信息量机械标记，必须明确指认角色。 | terms=机械标记,不要
  - candidate:名字紧贴 | compatibility=满足POS | 改动面=1文件/2行 | verdict=LEGAL
  - candidate:机械标记 | compatibility=命中NEG | 改动面=1文件/2行 | verdict=ILLEGAL
  - verdict: 选候选1(名字紧贴)
EOF
)"

printf '%s\n' "$CARD" > "$FINDINGS"
check_rc "T1 正例双锚合法候选" 0 "$(run_gate)"

printf '%s\n' '- [correct:c1] 缺卡' > "$FINDINGS"
check_rc "T2 缺召回卡" 1 "$(run_gate)"

printf '%s\n' "$CARD" | sed 's/uslogs=2/uslogs=1/' > "$FINDINGS"
check_rc "T3 少扫跨计划 uslog" 1 "$(run_gate)"

printf '%s\n' "$CARD" | grep -v 'anchor@NEGATIVE' > "$FINDINGS"
check_rc "T4 漏否定锚" 1 "$(run_gate)"

printf '%s\n' "$CARD" | sed 's/verdict: 选候选1(名字紧贴)/verdict: 选候选2(机械标记)/' > "$FINDINGS"
check_rc "T5 否锚复发被选中" 1 "$(run_gate)"

# T6 意图转译：候选含否锚 term 却自报 LEGAL 且被选中（独立命中优先于自报）
printf '%s\n' "$CARD" \
  | sed 's/candidate:机械标记 | compatibility=命中NEG | 改动面=1文件\/2行 | verdict=ILLEGAL/candidate:机械标记串匹配 | compatibility=字面满足POS但降级意图 | 改动面=1文件\/2行 | verdict=LEGAL/' \
  | sed 's/verdict: 选候选1(名字紧贴)/verdict: 选候选2(机械标记串匹配)/' > "$FINDINGS"
check_rc "T6 意图转译降级自报LEGAL" 1 "$(run_gate)"
check_txt "T6 命中独立否定比对" "candidate-neg-hit-not-illegal" "$(out)"

printf '%s\n' "$CARD" | sed 's/ | 改动面=1文件\/2行//g' > "$FINDINGS"
check_rc "T7 缺改动面度量" 1 "$(run_gate)"

printf '%s\n' '- 普通 findings 行，无事件标记' > "$FINDINGS"
check_rc "T8 零事件不误伤" 0 "$(run_gate)"

rm -f "$FINDINGS"
check_rc "T9 findings 缺失" 2 "$(run_gate)"

printf '%s\n' "$CARD" | sed 's/authority=checked/authority=unchecked/' > "$FINDINGS"
check_rc "T10 forbidden 未检" 1 "$(run_gate)"

# T11 否定只在【另一份计划】uslog：当前计划无否定词，卡零否锚必须 FAIL（事故原形）
CROSS="$TMPD/cross"
mkdir -p "$CROSS/plans/P1" "$CROSS/plans/P2" "$CROSS/authority"
printf '## #1 | 2026-12-05 | 用户新需求\n> 必须逐句指认角色。\n' > "$CROSS/plans/P1/user-session-log.md"
printf '## #1 | 2026-12-07 | 用户纠正\n> 完全错误，改为毫无意义的机械标记是恶意引导，否决该方案。\n' > "$CROSS/plans/P2/user-session-log.md"
printf '%s\n' "$CARD" | grep -v 'anchor@NEGATIVE' | sed 's/uslogs=2/uslogs=2/' > "$CROSS/plans/P1/findings.md"
FIX="$CROSS/plans/P1"
check_rc "T11 跨计划否定未召回" 1 "$(run_gate)"
check_txt "T11 点名缺否定锚" "missing-negative-anchor" "$(out)"

# T12 逐字锚短缺伪造（quote=恶意 仅 2 字）
printf '%s\n' "$CARD" | sed 's/quote=不要使用无信息量机械标记，必须明确指认角色。/quote=恶意/' > "$FINDINGS"
FIX="$TMPD/proj/plans/P1"
check_rc "T12 短 quote 伪造" 1 "$(run_gate)"
check_txt "T12 点名 quote 过短" "anchor-quote-too-short" "$(out)"

# T13 派生视图不得作锚来源
printf '%s\n' "$CARD" | sed 's|source=plans/P2/user-session-log.md#1|source=findings.md#1|' > "$FINDINGS"
check_rc "T13 派生视图来源" 1 "$(run_gate)"

# T14 大小写绕过 ILLEGAL（小写自报且被选中仍必须拦）
printf '%s\n' "$CARD" \
  | sed 's/verdict=ILLEGAL/verdict=illegal/' \
  | sed 's/verdict: 选候选1(名字紧贴)/verdict: 选候选2(机械标记)/' > "$FINDINGS"
check_rc "T14 lowercase illegal 仍被拦" 1 "$(run_gate)"

# T15 词表同源：python NEG_PATTERNS 与 bash NEG_RE 集合必须相等
py_pats="$(sed -n '/^NEG_PATTERNS = (/,/^)/p' "$PY" | grep -oE '"[^"]+"' | tr -d '"' | sort -u)"
sh_pats="$(grep -oE "NEG_RE='[^']+'" "$GATE" | sed -E "s/^NEG_RE='//; s/'$//" | tr '|' '\n' | sort -u)"
if [ "$py_pats" = "$sh_pats" ]; then
  printf 'PASS T15 否定词表python/bash同源\n'; PASS_N=$((PASS_N + 1))
else
  printf 'FAIL T15 否定词表漂移\n'; FAIL_N=$((FAIL_N + 1))
fi

# T16 末条条目 flush（无镜像块时最新纠正不得被静默丢弃）
FLUSH="$TMPD/flush"
mkdir -p "$FLUSH/plans/A"
printf '## #1 | 2026-12-07 | 纠正1\n> 不要使用机械标记。\n\n## #2 | 2026-12-07 | 纠正2\n> 完全错误，恶意引导，否决该方案。\n' > "$FLUSH/plans/A/user-session-log.md"
flush_out="$(python3 "$PY" --plan-dir "$FLUSH/plans/A" --format md)"
check_txt "T16 末条纠正被召回" 'user-session-log.md#2' "$flush_out"

# T17 真实判例极性定向（肯定不得误判为否定）
REAL="/mnt/data/dev/StoryLab/plans/task-diaoyou-prose-rederive-001"  # 历史判例夹具：真实路径保留作证据锚  # 历史判例夹具：真实路径保留作证据锚
if [ -d "$REAL" ]; then
  real_out="$(python3 "$PY" --plan-dir "$REAL" --topic '发言人,说到,铆钉,明确指认' --format md || true)"
  check_txt "T17a #11 肯定面极性正确（历史判例）" 'anchor@POSITIVE | source=/mnt/data/dev/StoryLab/plans/task-diaoyou-first-batch-entry-001/user-session-log.md#11' "$real_out"
  check_txt "T17b #4 否定面极性正确（历史判例）" 'anchor@NEGATIVE | source=/mnt/data/dev/StoryLab/plans/task-diaoyou-prose-rederive-001/user-session-log.md#4' "$real_out"
else
  printf 'SKIP T17 真实判例目录不存在（非失败）\n'
fi

printf 'TOTAL=%s PASS=%s FAIL=%s\n' "$((PASS_N + FAIL_N))" "$PASS_N" "$FAIL_N"
[ "$FAIL_N" -eq 0 ] || exit 1
exit 0
