#!/usr/bin/env bash
# selftest-solution-card.sh — task-solution-card-gate-20261206: SOLUTION-CARD 门（Rule 132）自检
# 守护:
#   SC-01 T1 正例：判例回放卡（设计稿 §3 形态，跨层+uslog 裁决锚）→ rc=0 PASS
#   SC-02 T2 负例：有 [correct:c9] 无配对卡 → rc=1 且含 missing-solution-card
#   SC-03 T3 负例：单候选卡 → rc=1 且含 candidate-count
#   SC-04 T4 负例：两候选同层面 → rc=1 且含 layer-count
#   SC-05 T5 负例：改动面=小（黑名单无度量）→ rc=1 且含 blacklist-metric
#   SC-06 T6 负例：跨层 verdict 无 uslog 锚 → rc=1 且含 cross-layer-missing-uslog-anchor
#   SC-07 T7 负例：缺 verdict 行 → rc=1 且含 missing-verdict
#   SC-08 T8 正例：零纠正事件计划 → rc=0
#   SC-09 T9 负例：findings.md 缺失 → rc=2
#   SC-10 T10 契约：--help → rc=0 且输出 Usage
# 断言全 PASS exit 0；任一 FAIL exit 1。零断言=自暴自弃（run-selftests 有零断言假绿防护）。
# 仅写 mktemp 沙箱，不改真实 plans/。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GATE="$SCRIPT_DIR/check-solution-card.sh"

total=0; ok=0; bad=0
check() {
    total=$((total+1))
    if eval "$1" 2>/dev/null; then
        ok=$((ok+1))
        printf 'SC-%02d PASS %s\n' "$total" "$2"
    else
        bad=$((bad+1))
        printf 'SC-%02d FAIL %s\n' "$total" "$2"
    fi
}

TMPDIR_ST="$(mktemp -d)"
cleanup() { rm -rf "$TMPDIR_ST"; }
trap cleanup EXIT

# ---- 通用夹具构造器 ----
mk_plan() {
    local name="$1"
    local dir="$TMPDIR_ST/$name"
    mkdir -p "$dir"
    printf '%s\n' "$dir"
}

write_findings() {
    local dir="$1"
    cat > "$dir/findings.md"
}

# ==== T1 正例：判例回放卡（设计稿 §3 形态）====
# 候选1@约束/真源层 vs 候选2@产物/实现层，跨层 + verdict 含 uslog:#8 → PASS
P1="$(mk_plan t1_replay)"
write_findings "$P1" <<'F'
# Findings

- [correct:c7] 用户纠正：口粮链合理性问题（前期无钓鱼无食物，D4 凭空压缩饼干）
- [solution-card:c7] 纠正 c7 口粮链 bug
  - 候选1@约束/真源层 | 初期物资含3天基础食物(压缩饼干),吃完不追加 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 全稿回炉+A15每日口粮链三选一闭合 | 改动面=全稿重写(1文件/316行)+新增规则 | 根因=压制 | 终态=偏离(D1-D3饿三天) | 授权=否
  - verdict: 选候选1(最小改动面x根因消除)；跨层歧义→用户裁决锚 uslog:#8(用户原话已裁决初期物资方案)
F
out="$TMPDIR_ST/t1.out"; rc=0
bash "$GATE" "$P1" >"$out" 2>&1 || rc=$?
check "test $rc -eq 0 && grep -q 'RESULT PASS' \"$out\" && grep -q 'events=1' \"$out\" && grep -q 'paired=1' \"$out\"" "T1 正例:判例回放卡(跨层+uslog:#8) rc=0 PASS (rc=$rc)"

# ==== T2 负例：有 [correct:c9] 无配对卡 ====
P2="$(mk_plan t2_missing_card)"
write_findings "$P2" <<'F'
# Findings

- [correct:c9] 用户纠正：某问题描述
- 其它发现内容，无 solution-card
F
out="$TMPDIR_ST/t2.out"; rc=0
bash "$GATE" "$P2" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'missing-solution-card' \"$out\" && grep -q 'id=c9' \"$out\"" "T2 负例:有[correct:c9]无卡 rc=1 且含 missing-solution-card (rc=$rc)"

# ==== T3 负例：单候选卡 ====
P3="$(mk_plan t3_single_candidate)"
write_findings "$P3" <<'F'
# Findings

- [correct:c3] 某缺陷
- [solution-card:c3] 只有一个候选
  - 候选1@产物/实现层 | 直接改稿 | 改动面=1文件/5行 | 根因=消除 | 终态=直达 | 授权=否
  - verdict: 选候选1
F
out="$TMPDIR_ST/t3.out"; rc=0
bash "$GATE" "$P3" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'candidate-count' \"$out\"" "T3 负例:单候选卡 rc=1 且含 candidate-count (rc=$rc)"

# ==== T4 负例：两候选同层面 ====
P4="$(mk_plan t4_same_layer)"
write_findings "$P4" <<'F'
# Findings

- [correct:c4] 某缺陷
- [solution-card:c4] 两候选同层
  - 候选1@产物/实现层 | 改A文件 | 改动面=1文件/10行 | 根因=消除 | 终态=直达 | 授权=否
  - 候选2@产物/实现层 | 改B文件 | 改动面=2文件/30行 | 根因=压制 | 终态=偏离 | 授权=否
  - verdict: 选候选1
F
out="$TMPDIR_ST/t4.out"; rc=0
bash "$GATE" "$P4" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'layer-count' \"$out\"" "T4 负例:两候选同层面 rc=1 且含 layer-count (rc=$rc)"

# ==== T5 负例：改动面=小（黑名单无度量）====
P5="$(mk_plan t5_blacklist_metric)"
write_findings "$P5" <<'F'
# Findings

- [correct:c5] 某缺陷
- [solution-card:c5] 改动面无度量
  - 候选1@约束/真源层 | 改规则 | 改动面=小 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 改实现 | 改动面=1文件/20行 | 根因=压制 | 终态=偏离 | 授权=否
  - verdict: 选候选1 uslog:#5
F
out="$TMPDIR_ST/t5.out"; rc=0
bash "$GATE" "$P5" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'blacklist-metric' \"$out\"" "T5 负例:改动面=小(黑名单) rc=1 且含 blacklist-metric (rc=$rc)"

# ==== T6 负例：跨层 verdict 无 uslog 锚 ====
P6="$(mk_plan t6_cross_no_uslog)"
write_findings "$P6" <<'F'
# Findings

- [correct:c6] 某缺陷
- [solution-card:c6] 跨层但无裁决锚
  - 候选1@约束/真源层 | 改规则 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 改实现 | 改动面=1文件/50行 | 根因=压制 | 终态=偏离 | 授权=否
  - verdict: 选候选1(最小改动面)
F
out="$TMPDIR_ST/t6.out"; rc=0
bash "$GATE" "$P6" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'cross-layer-missing-uslog-anchor' \"$out\"" "T6 负例:跨层verdict无uslog锚 rc=1 且含 cross-layer-missing-uslog-anchor (rc=$rc)"

# ==== T7 负例：缺 verdict 行 ====
P7="$(mk_plan t7_missing_verdict)"
write_findings "$P7" <<'F'
# Findings

- [correct:c7b] 某缺陷
- [solution-card:c7b] 缺 verdict
  - 候选1@约束/真源层 | 改规则 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 改实现 | 改动面=1文件/50行 | 根因=压制 | 终态=偏离 | 授权=否
F
out="$TMPDIR_ST/t7.out"; rc=0
bash "$GATE" "$P7" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'missing-verdict' \"$out\"" "T7 负例:缺verdict行 rc=1 且含 missing-verdict (rc=$rc)"

# ==== T8 正例：零纠正事件计划 ====
P8="$(mk_plan t8_zero_correction)"
write_findings "$P8" <<'F'
# Findings

- 这是普通发现，没有 correct 事件标记
- 另一条记录
F
out="$TMPDIR_ST/t8.out"; rc=0
bash "$GATE" "$P8" >"$out" 2>&1 || rc=$?
check "test $rc -eq 0 && grep -q 'zero-correction PASS' \"$out\" && grep -q 'events=0' \"$out\"" "T8 正例:零纠正计划 rc=0 PASS (rc=$rc)"

# ==== T9 负例：findings.md 缺失 ====
P9="$(mk_plan t9_no_findings)"
# 故意不创建 findings.md
out="$TMPDIR_ST/t9.out"; rc=0
bash "$GATE" "$P9" >"$out" 2>&1 || rc=$?
check "test $rc -eq 2 && grep -q 'findings.md not found' \"$out\"" "T9 负例:findings.md缺失 rc=2 (rc=$rc)"

# ==== T10 契约：--help → rc=0 ====
out="$TMPDIR_ST/t10.out"; rc=0
bash "$GATE" --help >"$out" 2>&1 || rc=$?
check "test $rc -eq 0 && grep -q 'Usage:' \"$out\"" "T10 契约:--help rc=0 且输出 Usage (rc=$rc)"

printf 'Total: %d PASS=%d FAIL=%d\n' "$total" "$ok" "$bad"
if [ "$bad" -gt 0 ]; then
    exit 1
fi
exit 0
