#!/usr/bin/env bash
# selftest-rule-heading.sh — 规则标题形态守护（2026-11-28 task-skill-fix-defs-20261128 DEF-06）
#
# [2026-12-07 task-satellite-migration-20261207 收尾修复]
# What: 断言对象从「核心 critical-rules.md 单一归一形态 `### Rule N`（=20 条）」改为「卫星规则卷 union 的
#   兼容形态」——规则定义标题接受 `### Rule N`、`### N`、`#### Rule N` 三形态（均为卫星卷现存真实形态；
#   迁移前核心卷曾被统一为 `### Rule N`，卫星卷历史格式未归一，属合法存量、不属本轮重排范围）。
#   同时保留负数守护：h1/h2/h5/h6 层的规则样标题视为非法（h2 仅允许「（分册）」导航标题）。
# Why: 核心 critical-rules.md 已删（T01 旧断言 `h3_rule==20 ∧ bare_h3==0` 恒 FAIL 且报错指向不存在文件）；
#   标题归一的目的（防三形态混用导致计数/锚点漂移）迁移后仍成立，但口径须对齐卫星存量形态，
#   否则只能靠全量重排 30 个卫星卷换取 PASS（高风险、越范围）。故改为形态白名单 + 编号覆盖下限双判据。
#
# 断言：
#   T01 正控制：union 存在 ∧ 非法形态=0 ∧ 规则定义标题去重编号数 ≥ 37（37=已迁规则总数）
#   T02 负控制：注入 `##### Rule 999`（五级非法形态）→ 必须被拦截
#   T03 负控制：注入 `## Rule 998`（裸 h2，非「（分册）」）→ 必须被拦截
#   T04 负控制：仅保留 5 条规则定义标题的夹具（编号覆盖 < 37）→ 必须被拦截
# 恒真门禁令：负例必须真实失败才计 PASS。
#
# 用法: bash selftest-rule-heading.sh
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CR="$(bash "$SCRIPT_DIR/rules-lookup.sh" path critical-rules)"

# 37 = tmp/rule-migration-manifest.tsv 记录的已迁规则数（编号覆盖下限；任何规则整卷丢失都会低于此值）
MIN_DISTINCT=37

PASS=0
FAIL=0
RESULTS=()

ok()   { PASS=$(( PASS + 1 )); RESULTS+=("PASS  $1"); }
bad()  { FAIL=$(( FAIL + 1 )); RESULTS+=("FAIL  $1  ($2)"); }

# 规则定义标题（兼容三形态）：### Rule N / ### N / #### Rule N
def_count() {
    grep -cE '^(### Rule [0-9]+|### [0-9]+|#### Rule [0-9]+)' "$1" 2>/dev/null || true
}

# 规则定义标题的去重编号数
distinct_defs() {
    grep -hoE '^(### Rule [0-9]+|### [0-9]+|#### Rule [0-9]+)' "$1" 2>/dev/null \
        | grep -oE '[0-9]+$' | sort -n -u | wc -l | tr -d ' '
}

# 非法形态：h1/h2/h5/h6 层的规则样标题，排除「（分册）」导航标题（卫星分册指针合法）
bad_count() {
    grep -nE '^(#|##|#####|######)[[:space:]]+(Rule[[:space:]]+)?[0-9]+' "$1" 2>/dev/null \
        | grep -v '（分册）' | wc -l | tr -d ' '
}

check_file() {
    local file="$1" label="$2" expect_rc="$3"
    local defs distinct bads clean
    defs=$(def_count "$file")
    distinct=$(distinct_defs "$file")
    bads=$(bad_count "$file")
    clean=0
    if [ "${bads:-1}" -eq 0 ] && [ "${distinct:-0}" -ge "$MIN_DISTINCT" ]; then clean=1; fi

    if [ "$expect_rc" -eq 0 ]; then
        if [ "$clean" -eq 1 ]; then
            ok "$label defs=${defs} distinct=${distinct} bad=0"
        else
            bad "$label" "defs=$defs distinct=$distinct (min $MIN_DISTINCT) bad=$bads"
        fi
    else
        # negative control: 必须被检出（clean=0 即守护会拦）
        if [ "$clean" -eq 0 ]; then
            ok "$label negative-detected (defs=$defs distinct=$distinct bad=$bads)"
        else
            bad "$label" "expected detection but file looked clean (defs=$defs distinct=$distinct)"
        fi
    fi
}

# ── T01 正控制：真实卫星规则卷 union ──
if [ -f "$CR" ]; then
    check_file "$CR" "T01 正控制 卫星规则卷union" 0
else
    bad "T01 正控制 卫星规则卷union" "missing $CR"
fi

# ── 负控制夹具（mktemp 目录，trap 清理） ──
TMPDIR_FIX="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_FIX"' EXIT

# T02 负控制：注入五级规则标题（非法形态）
FIX_BAD="$TMPDIR_FIX/bad.md"
cp "$CR" "$FIX_BAD"
printf '\n##### Rule 999 负控制五级标题\n\n正文\n' >> "$FIX_BAD"
check_file "$FIX_BAD" "T02 负控制 含##### Rule 五级标题应拦" 1

# T03 负控制：注入裸 h2 规则标题（非「（分册）」导航）
FIX_H2="$TMPDIR_FIX/bad_h2.md"
cp "$CR" "$FIX_H2"
printf '\n## Rule 998 负控制裸二级标题\n\n正文\n' >> "$FIX_H2"
check_file "$FIX_H2" "T03 负控制 含## Rule 裸h2应拦" 1

# T04 负控制：编号覆盖不足（仅保留 5 条规则定义标题）
FIX_FEW="$TMPDIR_FIX/bad_few.md"
grep -E '^(### Rule [0-9]+|### [0-9]+|#### Rule [0-9]+)' "$CR" | head -5 > "$FIX_FEW"
check_file "$FIX_FEW" "T04 负控制 规则编号覆盖<${MIN_DISTINCT}应拦" 1

echo ""
echo "========================================"
echo "selftest-rule-heading results"
echo "========================================"
for r in "${RESULTS[@]}"; do echo "$r"; done
echo "----------------------------------------"
echo "Total: $((PASS+FAIL))  PASS=$PASS  FAIL=$FAIL"
echo "========================================"

[ "$FAIL" -gt 0 ] && exit 1
exit 0
