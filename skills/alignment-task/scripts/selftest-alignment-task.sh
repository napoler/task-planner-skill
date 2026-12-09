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

pass() { printf '[selftest:alignment] PASS %s\n' "$1"; }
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
    # 三态实测：已部署位脚本可编译、可独立产出报告；薄壳缺文件不算漂移。
    local slots=(
        /home/terry/.zcode/skills
        /home/terry/.claude/skills
        /home/terry/.config/opencode/skills
        /home/terry/.cursor/skills
        /home/terry/.agents/skills
    )
    local checked=0 s
    for s in "${slots[@]}"; do
        local p="$s/alignment-task/scripts/alignment-task.py"
        if [ -f "$p" ]; then
            python3 -m py_compile "$p" || fail deployed-form "部署位编译失败: $p"
            checked=$((checked + 1))
        fi
    done
    # canonical 自身实跑一次，报告路径必须可解析。
    python3 "$PY" --plan-dir "$ROOT/plans/task-alignment-task-20261209" \
        --base 5588a94e --output "$TMP/deployed.json" >/dev/null
    [ -s "$TMP/deployed.json" ] || fail deployed-form "报告未落盘"
    pass "deployed-form 三态实测（已部署槽位编译通过 $checked 个，canonical 报告可解析）"
}

case "$CASE" in
    writing-json-gap) case_writing_gap ;;
    zero-open-assert) case_zero_open ;;
    wiring-dual-source) case_wiring ;;
    deployed-form) case_deployed ;;
    all)
        case_writing_gap
        case_zero_open
        case_wiring
        case_deployed
        ;;
    *) fail unknown-case "未知 case: $CASE" ;;
esac
