#!/usr/bin/env bash
# [2026-12-03 S27/C-7] selftest-waiver-log.sh — 豁免账本契约（T01..T04）+ 终验接线（T05/T06）行为回归
#
# What（守护对象 + 运行方式）:
#   T01 lib/waiver-log.sh record 后账本恰好追加一行，七字段 at/gate/kind/via/authorized/sid/task_id
#       齐全（jq 校验），at 为带时区的 ISO8601（Z 或 ±HH:MM）。
#   T02 authorized 判定：plan-state.json 的 decisions[].rationale 含 via 中的大写变量名 → true；
#       不含 → false；无 plan-state.json → false（三种夹具均为真实 CLI 调用，不 mock 判定函数）。
#   T03 plan-dir 不存在 → rc=0 且不产生 gate-waivers.jsonl（契约：留痕永不阻断调用方）。
#   T04 summary 对 3 条预置记录（其中 1 条 authorized=false）输出「共 3 项（未授权 1 项）」。
#   T05 接线断言：预置 1 条 authorized=false 的账本 → 跑三层 scripts 夹具中的 check-complete.sh
#       → stderr 出现 [waiver] WARN 存在未授权豁免，且逐条清单含预置 via 标记。
#   T06 接线断言：夹具 scripts 目录删除 check-research-footing.sh → check-complete.sh rc=1 且
#       stderr 含「重新部署」（缺陷6：关键门缺失不得静默放行）。
#   运行: bash scripts/selftest-waiver-log.sh；逐行 WL-NN PASS/FAIL，末行 Total: PASS=x FAIL=y。
#   全 PASS exit 0；任一 FAIL exit 1。夹具 mktemp 于 /tmp（可用 TMPDIR 覆盖），跑毕即删。
#
# Why（针对 R13）:
#   既有 selftest 只测检查脚本自身（单元面），无法发现「脚本写了但终验没调用」的断线事故；
#   T05/T06 把账本与终验放在同一夹具里真跑，钉住 S25 收尾汇总与 S25 门缺失改失败两条接线。
#   夹具用 cp -R 复制整套 scripts + SKILL.md（check-complete 按 BASH_SOURCE 定位同目录门脚本，
#   并按 SKILL_ROOT 读 config/templates/SKILL.md），故必须三层目录 <root>/skills/task-planner/。
#   TASK_PLANNER_BUILTIN_ENFORCE=off 仅为绕开夹具无内置步骤的无关门，保证能走到收尾审计段。
# 依赖: bash + jq（T01/T02/T04 校验）+ python3 无依赖；只读技能源码，所有写入在 mktemp 夹具内。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LIB="$SCRIPT_DIR/lib/waiver-log.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'WL-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'WL-%s FAIL %s\n' "$1" "$2"; }

WORK="$(mktemp -d "${TMPDIR:-/tmp}/wl-selftest.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

# ── T01 record 追加一行 + 七字段 + ISO8601 时区 ─────────────────────────────────────
D1="$WORK/t01"; mkdir -p "$D1"
_o1="$(bash "$LIB" record --plan-dir "$D1" --gate check-complete.sh --kind FAILOPEN \
       --via 'WL_T01_FLAG' --note '兼容参数不写入' 2>"$WORK/t01.err")"; _rc1=$?
_n1="$(wc -l < "$D1/gate-waivers.jsonl" 2>/dev/null || printf '0')"
if [ "$_rc1" -eq 0 ] && [ "$_n1" -eq 1 ] \
   && jq -e 'has("at") and has("gate") and has("kind") and has("via") and has("authorized") and has("sid") and has("task_id")' \
        "$D1/gate-waivers.jsonl" >/dev/null 2>&1 \
   && jq -e '.at | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:[0-9]{2})$")' \
        "$D1/gate-waivers.jsonl" >/dev/null 2>&1; then
    ok 01 "record 追加 1 行且七字段齐全、at=带时区 ISO8601"
else
    bad 01 "record 契约不符: rc=$_rc1 lines=$_n1 row=$(cat "$D1/gate-waivers.jsonl" 2>/dev/null) err=$(cat "$WORK/t01.err")"
fi

# ── T02 authorized 三态：rationale 含变量名 / 不含 / 无 plan-state ───────────────────
# mk_state <dir> <rationale> — 最小合法 plan-state（decisions[].rationale 是授权证据面）
mk_state() {
    mkdir -p "$1"
    printf '{"schema_version":1,"task_id":"t02","plan_tier":"standard","execution_lane":"L1","created_at":"2026-12-03T00:00:00Z","updated_at":"2026-12-03T00:00:00Z","requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],"decisions":[{"id":"D1","decision":"用户裁决","rationale":"%s"}]}\n' \
        "$2" > "$1/plan-state.json"
}
D2A="$WORK/t02-auth"; D2B="$WORK/t02-noauth"; D2C="$WORK/t02-nostate"
mk_state "$D2A" '允许按用户裁决使用 RESEARCH_FOOTING_SKIP=1 放行本轮'
mk_state "$D2B" '本轮无该门授权，仅记录其他事项'
mkdir -p "$D2C"
for d in "$D2A" "$D2B" "$D2C"; do
    bash "$LIB" record --plan-dir "$d" --gate check-complete.sh --kind SKIP \
        --via 'RESEARCH_FOOTING_SKIP=1' >/dev/null 2>"$d.err" || :
done
_a2a="$(jq -r '.authorized' "$D2A/gate-waivers.jsonl" 2>/dev/null)"
_a2b="$(jq -r '.authorized' "$D2B/gate-waivers.jsonl" 2>/dev/null)"
_a2c="$(jq -r '.authorized' "$D2C/gate-waivers.jsonl" 2>/dev/null)"
if [ "$_a2a" = true ] && [ "$_a2b" = false ] && [ "$_a2c" = false ]; then
    ok 02 "authorized 三态: 含变量名=true / 不含=false / 无 plan-state=false"
else
    bad 02 "authorized 判定异常: $_a2a/$_a2b/$_a2c（应 true/false/false）"
fi

# ── T03 plan-dir 不存在 → rc=0、零文件 ──────────────────────────────────────────────
D3="$WORK/t03-missing"
bash "$LIB" record --plan-dir "$D3" --gate check-complete.sh --kind SKIP \
    --via 'WL_T03_FLAG' >"$WORK/t03.out" 2>"$WORK/t03.err"; _rc3=$?
if [ "$_rc3" -eq 0 ] && [ ! -e "$D3/gate-waivers.jsonl" ]; then
    ok 03 "plan-dir 不存在 rc=0 且不产生账本文件"
else
    bad 03 "不存在目录行为异常: rc=$_rc3 file=$([ -e "$D3/gate-waivers.jsonl" ] && echo yes || echo no) err=$(cat "$WORK/t03.err")"
fi

# ── T04 summary 计数：3 条含 1 条未授权 ─────────────────────────────────────────────
D4="$WORK/t04"; mkdir -p "$D4"
printf '%s\n' \
    '{"at":"2026-12-03T00:00:00Z","gate":"g1","kind":"SKIP","via":"V1","authorized":true,"sid":"s","task_id":"t"}' \
    '{"at":"2026-12-03T00:01:00Z","gate":"g2","kind":"FAILOPEN","via":"V2","authorized":false,"sid":"s","task_id":"t"}' \
    '{"at":"2026-12-03T00:02:00Z","gate":"g3","kind":"SKIP","via":"V3","authorized":true,"sid":"s","task_id":"t"}' \
    > "$D4/gate-waivers.jsonl"
_o4="$(bash "$LIB" summary --plan-dir "$D4" 2>"$WORK/t04.err")"
if printf '%s\n' "$_o4" | grep -qF '共 3 项（未授权 1 项）'; then
    ok 04 "summary 计数正确：共 3 项（未授权 1 项）"
else
    bad 04 "summary 计数异常: out=$_o4 err=$(cat "$WORK/t04.err")"
fi

# ── 终验夹具：三层目录 <root>/skills/task-planner/{scripts,SKILL.md,...} + plans/t-wl ──
# make_complete_fixture <root> — 复制整套门脚本供 check-complete 按 BASH_SOURCE 解析；
# 预置 1 条 authorized=false 的账本（带唯一 via 标记，供 T05 证明是读账本而非自报）。
make_complete_fixture() {
    local root="$1" pd="$1/plans/t-wl"
    mkdir -p "$root/skills" "$pd" "$root/tmp"
    cp -R "$SKILL_DIR/." "$root/skills/task-planner/"
    # [2026-12-07 task-satellite-migration-20261207] 现象: 门脚本实现迁卫星后夹具只含 task-planner，check-complete
    # 经 ../../<satellite>/scripts 解析失败（[gate-moved] 卫星实现缺失 rc=2 fail-open），T05 恒 FAIL｜
    # 修法: 一并复制各卫星 scripts 兄弟目录，还原文末「三层目录」夹具形态（语义不变：门真实可达）。
    for _sib in "$SKILL_DIR"/../*/; do
        _name="$(basename "$_sib")"
        [ "$_name" = "task-planner" ] && continue
        [ -d "$_sib/scripts" ] || continue
        mkdir -p "$root/skills/$_name"
        cp -R "$_sib/scripts" "$root/skills/$_name/scripts"
    done
    cat > "$pd/task_plan.md" <<'MD'
# Task Plan: t-wl
- **Status:** in_progress

### Phase 1: fixture

- **Status:** complete
- [x] 构造夹具
MD
    cat > "$pd/findings.md" <<'MD'
# Findings
- 结论一：夹具专用于豁免账本接线回归。
- 结论二：无外部依赖。
- 结论三：仅测试用途。
MD
    cat > "$pd/progress.md" <<'MD'
# Progress
- 步骤一：构造夹具。
- 步骤二：跑终验。
- 步骤三：核对汇总。
MD
    printf '%s\n' '{"schema_version":1,"task_id":"t-wl","plan_tier":"standard","execution_lane":"L1","created_at":"2026-12-03T00:00:00Z","updated_at":"2026-12-03T00:00:00Z","requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],"decisions":[],"evidence_faces":[]}' > "$pd/plan-state.json"
    printf '%s\n' '{"at":"2026-12-03T00:00:00Z","gate":"check-complete.sh","kind":"FAILOPEN","via":"WL_SELFTEST_UNAUTH","authorized":false,"sid":"wl-selftest","task_id":"t-wl"}' > "$pd/gate-waivers.jsonl"
}

# run_complete <root> — 在夹具内跑 check-complete.sh，rc 置 RC；stdin 显式 EOF 避免 Stop hook 扫描。
run_complete() {
    local root="$1"
    ( cd "$root" && TMPDIR="$root/tmp" TASK_PLANNER_BUILTIN_ENFORCE=off \
      CLAUDE_SESSION_ID= ZCODE_SESSION_ID=wl-selftest \
      bash "$root/skills/task-planner/scripts/check-complete.sh" \
      "$root/plans/t-wl/task_plan.md" </dev/null >"$root/out" 2>"$root/err" )
    RC=$?
}

# ── T05 接线：收尾汇总发现预置未授权豁免 → stderr WARN + 逐条清单 ───────────────────
F5="$WORK/wiring-auth"; make_complete_fixture "$F5"; run_complete "$F5"
if [ "$RC" -eq 0 ] && grep -qF '[waiver] WARN 存在未授权豁免' "$F5/err" \
   && grep -qF 'via=WL_SELFTEST_UNAUTH authorized=false' "$F5/err"; then
    ok 05 "终验接线: 预置未授权豁免 → stderr WARN + 逐条清单命中预置 via"
else
    bad 05 "终验豁免汇总未接上: rc=$RC err=$(grep -F 'waiver' "$F5/err" | tail -5 | tr '\n' ';')"
fi

# ── T06 接线：关键门脚本缺失 → rc=1 + 重新部署文案（缺陷6）─────────────────────────
F6="$WORK/wiring-missing"; make_complete_fixture "$F6"
rm -f "$F6/skills/task-planner/scripts/check-research-footing.sh"
run_complete "$F6"
if [ "$RC" -eq 1 ] && grep -qF '重新部署' "$F6/err"; then
    ok 06 "终验接线: 门脚本缺失 → rc=1 且 stderr 含「重新部署」"
else
    bad 06 "门缺失未改失败: rc=$RC (应 1) err=$(grep -F 'research' "$F6/err" | tail -4 | tr '\n' ';')"
fi

echo "----------------------------------------------------------------"
printf '[selftest-waiver-log] Total: PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
exit 0
