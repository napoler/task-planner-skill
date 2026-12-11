#!/usr/bin/env bash
# alignment-task 自测：判别性回放 + 零 open 断言 + 双写接线 + 部署三态。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
PY="$SCRIPT_DIR/alignment-task.py"
CASE="${1:-all}"
# 兼容两种调用形态：selftest.sh <case> 与 selftest.sh --case <case>。
if [ "$CASE" = "--case" ]; then
    shift
    CASE="${1:-all}"
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# [2026-12-12 task-skill-fix-audit-20261212 SYS-1] 补计数收尾行：卫星 selftest 纳入 run-selftests.sh 枚举后，
#   selftest-assertion-guard 要求输出含 PASS=/FAIL= 计数锚；原脚本只有 PASS 行无 Total，被误判零断言。
PASSN=0
pass() { PASSN=$((PASSN+1)); printf '[selftest:alignment] PASS %s\n' "$1"; }
fail() { printf '[selftest:alignment] FAIL %s: %s\n' "$1" "$2" >&2; exit 1; }

case_writing_gap() {
    # 真数据回放：已确认教学视图有锚、JSON 权威源缺锚；报告必须抓到配对缺项。
    local plan="$ROOT/plans/task-content-quality-contract-20261209"
    [ -d "$plan" ] || fail writing-json-gap "真实案例计划目录不存在"
    python3 "$PY" --plan-dir "$plan" --base '72b268e6^' --output "$TMP/real.json" >/dev/null
    grep -qF 'writing.template.json' "$TMP/real.json" || fail writing-json-gap "报告未命中配对权威源缺项"
    grep -qF 'G1' "$TMP/real.json" || fail writing-json-gap "报告未命中缺失锚"
    pass "writing-json-gap 真数据回放抓到改一半"
}

case_zero_open() {
    # 全对齐 fixture：先造缺项，再补齐，验证 open_count 由 >0 变 0。
    local repo="$TMP/repo"
    mkdir -p "$repo/templates/variant" "$repo/templates/json" "$repo/plan"
    git -C "$repo" init -q
    git -C "$repo" config user.email selftest@local
    git -C "$repo" config user.name selftest
    printf 'base line\n' > "$repo/templates/variant/demo-type.md"
    printf '{"meta":{"template_type":"demo"},"sections":[]}\n' > "$repo/templates/json/demo.template.json"
    git -C "$repo" add -A
    git -C "$repo" commit -q -m fixture-base
    local base
    base="$(git -C "$repo" rev-parse HEAD)"
    printf 'G1 anchor added\n' >> "$repo/templates/variant/demo-type.md"
    git -C "$repo" add -A
    git -C "$repo" commit -q -m variant-updated

    python3 "$PY" --plan-dir "$repo/plan" --base "$base" --output "$TMP/fixture.json" >/dev/null
    local n1
    n1="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["open_count"])' "$TMP/fixture.json")"
    [ "$n1" -gt 0 ] || fail zero-open "缺锚 fixture 未产生 open 缺项（got $n1）"

    printf '{"meta":{"template_type":"demo","anchor":"G1"},"sections":[]}\n' > "$repo/templates/json/demo.template.json"
    git -C "$repo" add -A
    git -C "$repo" commit -q -m authority-synced
    python3 "$PY" --plan-dir "$repo/plan" --base "$base" --output "$TMP/fixture-fixed.json" >/dev/null
    local n2
    n2="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["open_count"])' "$TMP/fixture-fixed.json")"
    [ "$n2" -eq 0 ] || fail zero-open "全对齐 fixture 仍有 open 缺项（got $n2）"
    pass "zero-open-assert 结构断言 open_count $n1 -> $n2"
}

case_dirty() {
    # 终裁 B1/C1/C2：提交前必须看见未提交与未跟踪文件；提交前后文件集一致；真空集非零退出。
    local repo="$TMP/dirty"
    mkdir -p "$repo/plan" "$repo/skills/demo"
    git -C "$repo" init -q
    git -C "$repo" config user.email selftest@local
    git -C "$repo" config user.name selftest
    printf 'base\n' > "$repo/skills/demo/tracked.py"
    git -C "$repo" add -A
    git -C "$repo" commit -q -m base
    local base
    base="$(git -C "$repo" rev-parse HEAD)"
    printf 'change\n' >> "$repo/skills/demo/tracked.py"
    printf 'new\n' > "$repo/skills/demo/untracked.py"

    python3 "$PY" --plan-dir "$repo/plan" --base "$base" --output "$TMP/dirty-before.json" >/dev/null
    python3 - "$TMP/dirty-before.json" <<'PYEOF' || fail dirty "未提交/未跟踪文件未出现在报告"
import json, sys
files = json.load(open(sys.argv[1]))["changed_files"]
assert "skills/demo/tracked.py" in files, files
assert "skills/demo/untracked.py" in files, files
PYEOF

    git -C "$repo" add -A
    git -C "$repo" commit -q -m after
    python3 "$PY" --plan-dir "$repo/plan" --base "$base" --output "$TMP/dirty-after.json" >/dev/null
    python3 - "$TMP/dirty-before.json" "$TMP/dirty-after.json" <<'PYEOF' || fail dirty "提交前后文件集不一致"
import json, sys
a = json.load(open(sys.argv[1]))["changed_files"]
b = json.load(open(sys.argv[2]))["changed_files"]
assert a == b, (a, b)
PYEOF

    local clean="$TMP/clean"
    mkdir -p "$clean/plan"
    git -C "$clean" init -q
    git -C "$clean" config user.email selftest@local
    git -C "$clean" config user.name selftest
    printf 'x\n' > "$clean/seed"
    git -C "$clean" add -A
    git -C "$clean" commit -q -m seed
    if python3 "$PY" --plan-dir "$clean/plan" \
        --base "$(git -C "$clean" rev-parse HEAD)" \
        --output "$TMP/empty.json" >/dev/null 2>&1; then
        fail dirty "空变更集未报错（假绿）"
    fi
    pass "dirty-worktree 未提交/未跟踪可见、提交前后一致、空集非零退出"
}

case_wiring() {
    # 双写接线：JSON 权威源 + MD 教学视图 + 入口 + 真实渲染产物，缺一即“改一半”。
    local f
    for f in \
        "skills/task-planner/SKILL.md:alignment-task" \
        "skills/task-planner/templates/json/task_plan.template.json:alignment-report" \
        "skills/task-planner/templates/json/code-edit.template.json:alignment-report" \
        "skills/task-planner/templates/task_plan.md:alignment-report" \
        "plans/task-alignment-task-20261209/task_plan.md:alignment-report"; do
        grep -qF "${f#*:}" "$ROOT/${f%%:*}" || fail wiring-dual-source "缺接线: $f"
    done
    pass "wiring-dual-source 五面接线齐备"
}

case_deployed() {
    # 三态实测：部署位由调用方显式注入，skill 文本不内置任何宿主目录。
    local slots=() s
    IFS=',' read -r -a slots <<< "${ALIGNMENT_DEPLOY_SLOTS:-}"
    local total=${#slots[@]}
    if (( total == 0 )); then
        printf '[selftest:alignment] SKIP deployed-form: 未设 ALIGNMENT_DEPLOY_SLOTS\n'
        return 0
    fi
    local checked=0
    for s in "${slots[@]}"; do
        local p="$s/alignment-task/scripts/alignment-task.py"
        # 只在保护区读存在性/非空；不在部署位 py_compile（会写 __pycache__ 进保护区）。
        if [ -f "$p" ] && [ -s "$p" ]; then
            checked=$((checked + 1))
        fi
    done
    [ "$checked" -eq "$total" ] || fail deployed-form "部署数 $checked/$total，未全量在位（禁止 0/$total 假绿）"
    # canonical 自身实跑一次，报告路径必须可解析。
    python3 "$PY" --plan-dir "$ROOT/plans/task-alignment-task-20261209" \
        --base 5588a94e --deploy-slots "$ALIGNMENT_DEPLOY_SLOTS" \
        --output "$TMP/deployed.json" >/dev/null
    [ -s "$TMP/deployed.json" ] || fail deployed-form "报告未落盘"
    pass "deployed-form 三态实测（$checked/$total 部署位技能在位，canonical 报告可解析）"
}

case "$CASE" in
    dirty-worktree) case_dirty ;;
    writing-json-gap) case_writing_gap ;;
    zero-open-assert) case_zero_open ;;
    wiring-dual-source) case_wiring ;;
    deployed-form) case_deployed ;;
    all)
        case_dirty
        case_writing_gap
        case_zero_open
        case_wiring
        # deployed-form 要求 5/5 部署，部署后单独跑；all 不含它以免未部署时假失败/假绿。
        ;;
    *) fail unknown-case "未知 case: $CASE" ;;
esac

printf '[selftest:alignment] Total: PASS=%d FAIL=0\n' "$PASSN"
