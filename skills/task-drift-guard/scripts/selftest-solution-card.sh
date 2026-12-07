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
#   SC-11 T11 负例：重复候选编号 → rc=1 且含 dup-candidate-number（b6）
#   SC-12 T12 层名变体（@约束层/@实现层）跨层识别：无锚 rc=1 / 有uslog:#8 rc=0（b2）
#   SC-13 T13 负例：卡块吞并（伪候选缺字段）→ rc=1 不计入有效候选（b4）
#   SC-14 T14 负例：非最小 verdict 无 uslog 锚 → rc=1 且含 verdict-not-minimal（b7/C-1 判例形态）
#   SC-15 T15 正例：非最小 verdict 带 uslog:#N 裁决锚 → rc=0
# 断言全 PASS exit 0；任一 FAIL exit 1。零断言=自暴自弃（run-selftests 有零断言假绿防护）。
# 仅写 mktemp 沙箱，不改真实 plans/。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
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

# ==== T11 负例：重复候选编号（同一方案贴两层不同层面名）→ rc=1 且含 dup-candidate-number ====
P11="$(mk_plan t11_dup_number)"
write_findings "$P11" <<'F'
# Findings

- [correct:c11] 用户纠正：重复编号示例
- [solution-card:c11] 纠正 c11 重复编号
  - 候选1@流程/机制层 | 改流程入口 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=否
  - 候选1@产物/实现层 | 同一方案换层名 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=否
  - verdict: 选候选1(最小改动面)
F
out="$TMPDIR_ST/t11.out"; rc=0
bash "$GATE" "$P11" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'dup-candidate-number' \"$out\"" "T11 负例:重复候选编号 rc=1 且含 dup-candidate-number (rc=$rc)"

# ==== T12 层名变体（@约束层/@实现层 自声明变体）跨层识别 ====
# 无 uslog 锚 → rc=1 且含 cross-layer-missing-uslog-anchor；含 uslog:#8 → rc=0（b2 绕过封堵）
P12a="$(mk_plan t12_layer_variant_no_anchor)"
write_findings "$P12a" <<'F'
# Findings

- [correct:c12a] 用户纠正：层名变体绕过示例
- [solution-card:c12a] 纠正 c12a 层名变体
  - 候选1@约束层 | 改约束 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@实现层 | 改实现 | 改动面=1文件/50行 | 根因=压制 | 终态=偏离 | 授权=否
  - verdict: 选候选1(最小改动面)
F
out="$TMPDIR_ST/t12a.out"; rc12a=0
bash "$GATE" "$P12a" >"$out" 2>&1 || rc12a=$?
P12b="$(mk_plan t12_layer_variant_with_anchor)"
write_findings "$P12b" <<'F'
# Findings

- [correct:c12b] 用户纠正：层名变体放行示例
- [solution-card:c12b] 纠正 c12b 层名变体带锚
  - 候选1@约束层 | 改约束 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@实现层 | 改实现 | 改动面=1文件/50行 | 根因=压制 | 终态=偏离 | 授权=否
  - verdict: 选候选1(最小改动面)；跨层裁决 uslog:#8
F
out2="$TMPDIR_ST/t12b.out"; rc12b=0
bash "$GATE" "$P12b" >"$out2" 2>&1 || rc12b=$?
check "test $rc12a -eq 1 && grep -q 'cross-layer-missing-uslog-anchor' \"$out\" && test $rc12b -eq 0 && grep -q 'RESULT PASS' \"$out2\"" "T12 层名变体@约束层/@实现层:无uslog rc=1(含cross-layer-missing-uslog-anchor)/有uslog:#8 rc=0 (no_anchor=$rc12a with_anchor=$rc12b)"

# ==== T13 负例：卡块吞并（真单候选卡+后续无关候选样式行）→ rc=1（吞并行不计入）====
P13="$(mk_plan t13_swallow)"
write_findings "$P13" <<'F'
# Findings

- [correct:c13] 用户纠正：吞并示例
- [solution-card:c13] 纠正 c13 真单候选
  - 候选1@产物/实现层 | 直接重写 | 改动面=1文件/200行 | 根因=压制 | 终态=偏离 | 授权=否
  - verdict: 选候选1(唯一)

后续笔记（不属于卡块，应被终止或不被当有效候选）：
  - 候选2@约束/真源层 | 看起来像候选但缺少字段
F
out="$TMPDIR_ST/t13.out"; rc=0
bash "$GATE" "$P13" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && (grep -q 'candidate-count' \"$out\" || grep -q 'layer-count' \"$out\")" "T13 负例:卡块吞并(后续伪候选缺字段) rc=1 不被计入有效候选 (rc=$rc)"

# ==== T14 负例：非最小 verdict 无锚（候选1 2行消除 vs 候选2 316行压制，verdict 选候选2 无 uslog）====
# 这是 critic b7/判例形态负例（C-1）
P14="$(mk_plan t14_nonminimal_no_anchor)"
write_findings "$P14" <<'F'
# Findings

- [correct:c14] 用户纠正：口粮链判例复现
- [solution-card:c14] 纠正 c14 选了大改动面
  - 候选1@约束/真源层 | 初期物资含3天基础食物(压缩饼干),吃完不追加 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 全稿回炉+A15每日口粮链三选一闭合 | 改动面=全稿重写(1文件/316行)+新增规则 | 根因=压制 | 终态=偏离(D1-D3饿三天) | 授权=否
  - verdict: 选候选2（全稿回炉）
F
out="$TMPDIR_ST/t14.out"; rc=0
bash "$GATE" "$P14" >"$out" 2>&1 || rc=$?
check "test $rc -eq 1 && grep -q 'verdict-not-minimal' \"$out\"" "T14 负例:判例b7-选大改动面候选2无uslog rc=1 且含 verdict-not-minimal (rc=$rc)"

# ==== T15 正例：非最小 verdict 带 uslog 锚（用户裁决放行）====
P15="$(mk_plan t15_nonminimal_with_anchor)"
write_findings "$P15" <<'F'
# Findings

- [correct:c15] 用户纠正：用户裁决选大改动面
- [solution-card:c15] 纠正 c15 用户裁决
  - 候选1@约束/真源层 | 初期物资含3天基础食物(压缩饼干),吃完不追加 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 全稿回炉+A15每日口粮链三选一闭合 | 改动面=全稿重写(1文件/316行)+新增规则 | 根因=压制 | 终态=偏离(D1-D3饿三天) | 授权=否
  - verdict: 选候选2（用户明确要求全稿回炉）uslog:#8
F
out="$TMPDIR_ST/t15.out"; rc=0
bash "$GATE" "$P15" >"$out" 2>&1 || rc=$?
check "test $rc -eq 0 && grep -q 'RESULT PASS' \"$out\"" "T15 正例:非最小verdict但带uslog:#8裁决锚 rc=0 (rc=$rc)"

printf 'Total: %d PASS=%d FAIL=%d\n' "$total" "$ok" "$bad"
if [ "$bad" -gt 0 ]; then
    exit 1
fi
exit 0
