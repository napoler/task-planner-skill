#!/usr/bin/env bash
# check-research-budget.sh — 主进程调研预算门（Rule 131 / task-research-budget-gate-20261205 S4）
#
# What: 三层判据一体——L0 pretool 从 hook stdin 计数并阻断超阈值的 Grep/Glob/WebSearch/WebFetch(scan>3)
#       与非白名单 Read(read>10)；B1 计划侧查「主进程执行调研类 S-unit」；B2/B3 登记对账查
#       analysis-delegation.json 回执真实性 + 超预算有无豁免登记。
# Why:  主进程=大模型档，直做调研=数倍 flash 子代理成本 + 上下文爆炸（判例 sess_2dddfbb0）。
#       Rule 131 的双阈值此前零机器门；本脚本把「默认派低档子代理、单点查询才豁免」变成可判门控。
#       零新 config 键：阈值内置常量，档位只走 env，避免与 config.json schema 双源漂移。
#
# Usage:
#   check-research-budget.sh pretool                 # 从 stdin 读 hook JSON；0=放行/2=enforce 阻断
#   check-research-budget.sh plan <task_plan.md>     # B1 计划侧；0=PASS/1=FAIL/2=输入错误
#   check-research-budget.sh receipt <plan-dir>      # B2/B3 对账；0=receipt OK/1=FAIL/2=输入错误
#
# 环境: TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=enforce|warn|off（默认 enforce；off 全程放行）
#       TASK_PLANNER_PLAN_DIR=<dir>（显式计划目录；未设则从 cwd 向上找 plans/task-*/task_plan.md）
#       档位: enforce=阻断(2) / warn=同等输出但放行(0) / off=静默放行(0)
#       [cr-fix 2026-12-05 MAJOR-4] 三子命令同档位口径：receipt 原漏读档位, 现 off=SKIP rc0 /
#       warn=FAIL 降级告警 rc0 / enforce=FAIL rc1，与 pretool/plan 对齐。
# 状态: <plan-dir>/.research-budget-side/<sid>.json  {"scan":N,"read":N}（jq 同目录 tmp + mv 原子替换）
#       无活跃计划 → /tmp/task-planner-research-budget-<sid>.json；豁免标志=<状态目录>/<sid>.exempt
# 依赖: bash + jq；pretool 缺 jq fail-open(0)；plan 不依赖 jq；receipt 缺 jq 时 B2 跳过 / B3 降级 grep 解析
#       （注释说明：B2 的 JSON 契约无 jq 无法可靠判定 → fail-open 并在 stderr 留痕，禁静默吞错）。
# 退出码: 0=PASS/放行/fail-open；1=FAIL(B1/B2/B3)；2=输入错误或 enforce 阻断
#
# [2026-12-05 task-research-budget-gate-20261205 S4] 修改说明：新建脚本。
#   What: 三子命令原子交付，体例照 check-dispatch.sh:1-13（What/Why/Usage/env/fail-open/exit）；
#         S-unit 表状态机照 check-plan-dispatch.sh:504-548（表头含 | ID |+执行体、数据行 ^| S<num>、
#         空行/非 S-unit 表头复位列位，防 Goal 单元表串列）。
#   Why: 拆成多次小改会留下「门已挂但判据未齐」的中间态；S6 挂点依赖本文件三入口同时可用。
set -euo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

SCAN_LIMIT=3     # Rule 131 双阈值：scan(Grep|Glob|WebSearch|WebFetch) ≤3
READ_LIMIT=10    # Rule 131 双阈值：非白名单 Read ≤10
# 调研词表权威源：references/analysis-delegation.md §10 主进程调研预算（开放词表，机制零写死项目域数据）
RESEARCH_WORDS=(调研 盘点 扫描 搜索 摸底 查资料 资料收集 research sweep investigate 检索 梳理现状 摸清 探查)

get_mode() {
    local m="${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-enforce}"
    case "$m" in
        enforce|warn|off) printf '%s' "$m" ;;
        *) printf 'enforce' ;;   # 非法值按默认 enforce，禁止静默降级为放行
    esac
}

norm_sid() {
    local s="$1" out="" i ch
    for ((i = 0; i < ${#s}; i++)); do
        ch="${s:i:1}"
        case "$ch" in
            [a-zA-Z0-9])
                out+="$ch"
                if [ "${#out}" -ge 40 ]; then break; fi
                ;;
        esac
    done
    printf '%s' "${out:-default}"
}

# 解析计数状态路径；写全局 RB_SIDE_DIR / RB_STATE_FILE（无活跃计划 → /tmp 单例文件）
resolve_state_paths() {
    local cwd="$1" sid="$2" envdir="${TASK_PLANNER_PLAN_DIR:-}" d candidate best="" best_mt=0 mt
    if [ -n "$envdir" ] && [ -d "$envdir" ]; then
        RB_SIDE_DIR="${envdir%/}/.research-budget-side"
        RB_STATE_FILE="$RB_SIDE_DIR/$sid.json"
        return 0
    fi
    [ -n "$cwd" ] || cwd="$PWD"
    d="$cwd"
    while :; do
        for candidate in "$d"/plans/task-*; do
            if [ ! -f "$candidate/task_plan.md" ]; then continue; fi
            mt="$(stat -c %Y "$candidate/task_plan.md" 2>/dev/null || printf '0')"
            if [ -z "$best" ] || [ "$mt" -gt "$best_mt" ]; then best="$candidate"; best_mt="$mt"; fi
        done
        if [ -n "$best" ] || [ "$d" = / ]; then break; fi
        d="$(dirname "$d")"
    done
    if [ -n "$best" ]; then
        RB_SIDE_DIR="${best%/}/.research-budget-side"
        RB_STATE_FILE="$RB_SIDE_DIR/$sid.json"
    else
        RB_SIDE_DIR=/tmp
        RB_STATE_FILE="/tmp/task-planner-research-budget-$sid.json"
    fi
}

is_read_whitelisted() {
    local p="$1" base="${1##*/}"
    case "$base" in
        task_plan.md|findings.md|progress.md|verification.md|knowledge-brief.md|\
        user-session-log.md|plan-state.json|notepad-learnings.md) return 0 ;;
    esac
    case "$p" in
        */subagent-state/*|*/plans/*|*/.zcode/*|*/.research-budget-side/*|\
        subagent-state/*|plans/*|.zcode/*|.research-budget-side/*) return 0 ;;
    esac
    return 1
}

bump_count() {
    local file="$1" key="$2" tmp
    if [ -f "$file" ]; then
        if ! jq -e 'type == "object"' "$file" >/dev/null 2>&1; then
            printf '{"scan":0,"read":0}' > "$file"   # 损坏状态重置；stderr 留痕在调用方
            printf '[research-budget] WARN 计数状态损坏已重置: %s\n' "$file" >&2
        fi
    else
        printf '{"scan":0,"read":0}' > "$file"
    fi
    if ! tmp="$(mktemp "${file}.XXXXXX")"; then return 1; fi
    if ! jq --arg k "$key" '.[$k] = ((.[$k] // 0) + 1)' "$file" > "$tmp" 2>/dev/null; then
        rm -f "$tmp"; return 1
    fi
    local n
    if ! n="$(jq -r --arg k "$key" '.[$k] // 0' "$tmp" 2>/dev/null)"; then
        rm -f "$tmp"; return 1
    fi
    if ! mv -f "$tmp" "$file"; then rm -f "$tmp"; return 1; fi
    printf '%s' "$n"
}

emit_block() {
    local kind="$1" n="$2" tool="$3" dir="$4" sid="$5" limit
    if [ "$kind" = scan ]; then limit=$SCAN_LIMIT; else limit=$READ_LIMIT; fi
    printf '[research-budget] ✗ 主进程调研超预算: %s %s/%s(第 %s 次 %s 被拦)\n' "$kind" "$n" "$limit" "$n" "$tool" >&2
    printf '[research-budget] 主进程=大模型档,直做调研=数倍 flash 成本+上下文爆炸(Rule 131)\n' >&2
    printf '[research-budget] 必须改派: Agent(subagent_type=general-researcher, 低档模型) 只回收 ≤10 行结论\n' >&2
    printf '[research-budget] 确属单点查询(≤3文件路径已知)→ 写 %s/%s.exempt(含理由)+findings 登记 [research-budget:N/A]\n' "$dir" "$sid" >&2
}

cmd_pretool() {
    # [2026-12-05 S4] off 档最先短路: "全程放行"包括 jq 缺失/非法 JSON，零 stderr 噪音。
    local mode; mode="$(get_mode)"
    if [ "$mode" = off ]; then return 0; fi
    if ! command -v jq >/dev/null 2>&1; then
        printf '[research-budget] jq 缺失，pretool fail-open(exit 0)\n' >&2
        return 0
    fi

    local input; input="$(cat)"
    local -a f=()
    while IFS= read -r -d '' field; do f+=("$field"); done < <(
        printf '%s' "$input" | jq -j '
            (.tool_name? // .toolName? // empty), "\u0000",
            (.tool_input.file_path? // .tool_input.path? // empty), "\u0000",
            (.session_id? // empty), "\u0000",
            (.cwd? // empty), "\u0000"
        ' 2>/dev/null || true
    )
    if [ "${#f[@]}" -ne 4 ]; then
        printf '[research-budget] hook JSON 无法解析，pretool fail-open(exit 0)\n' >&2
        return 0
    fi
    local tool="${f[0]}" file="${f[1]}" sid_raw="${f[2]}" cwd="${f[3]}"
    local sid_lc="${sid_raw,,}"
    case "$sid_lc" in
        *subagent*|agent_*) return 0 ;;   # 子代理不受限，鼓励派发
    esac

    local kind=""
    case "$tool" in
        Grep|Glob|WebSearch|WebFetch) kind=scan ;;
        Read) kind=read ;;
        *) return 0 ;;
    esac
    if [ "$kind" = read ] && is_read_whitelisted "$file"; then return 0; fi  # 白名单不计数

    local sid; sid="$(norm_sid "$sid_raw")"
    local RB_SIDE_DIR="" RB_STATE_FILE=""
    resolve_state_paths "$cwd" "$sid"
    if ! mkdir -p "$RB_SIDE_DIR" 2>/dev/null; then
        printf '[research-budget] 状态目录不可写: %s，fail-open(exit 0)\n' "$RB_SIDE_DIR" >&2
        return 0
    fi
    local n
    if ! n="$(bump_count "$RB_STATE_FILE" "$kind")"; then
        printf '[research-budget] 计数更新失败: %s，fail-open(exit 0)\n' "$RB_STATE_FILE" >&2
        return 0
    fi
    # [cr-fix 2026-12-05 BLOCKER-2] 原判据 `[ -f .exempt ]` 空文件即放行;
    # 改为 exemption_valid(sid): .exempt 理由 ≥10 字 AND findings 行级登记, 双锚缺一不放行。
    local _rb_pd; _rb_pd="$(plan_dir_from_side "$RB_SIDE_DIR")"
    if [ -n "$_rb_pd" ] && exemption_valid "$_rb_pd" "$sid"; then
        printf '[research-budget] exempted\n'   # 豁免放行但计数照记（对账 B3 仍可见）
        return 0
    fi

    local limit=$SCAN_LIMIT
    if [ "$kind" = read ]; then limit=$READ_LIMIT; fi
    if [ "$n" -gt "$limit" ] 2>/dev/null; then
        emit_block "$kind" "$n" "$tool" "$RB_SIDE_DIR" "$sid"
        if [ "$mode" = enforce ]; then return 2; fi
    fi
    return 0
}

# B1：S-unit 表状态机输出 `id\037目标\037执行体`；列位遇空行/非 S-unit 表头复位（照 check-plan-dispatch）
dump_sunits() {
    awk -F'|' '
        /^\|[[:space:]]*ID[[:space:]]*\|/ {
            if (/执行体/) {
                in_tbl=1; gi=0; ei=0
                for (i=1; i<=NF; i++) {
                    c=$i; gsub(/^[[:space:]]+|[[:space:]]+$/, "", c)
                    if (gi==0 && c ~ /目标|名称/) gi=i
                    if (ei==0 && c ~ /执行体/) ei=i
                }
            } else { in_tbl=0; gi=0; ei=0 }
            next
        }
        /^[[:space:]]*$/ { in_tbl=0; gi=0; ei=0; next }
        in_tbl && /^\|[[:space:]]*S[0-9]+[[:space:]]*\|/ {
            id=$2; gsub(/^[[:space:]]+|[[:space:]]+$/, "", id)
            g=""; e=""
            if (gi>0) { g=$gi; gsub(/^[[:space:]]+|[[:space:]]+$/, "", g) }
            if (ei>0) { e=$ei; gsub(/^[[:space:]]+|[[:space:]]+$/, "", e) }
            printf "%s\037%s\037%s\n", id, g, e
            next
        }
        { if (in_tbl && $0 !~ /^[[:space:]]*\|/) in_tbl=0 }
    ' "$1" 2>/dev/null || true
}

# [2026-12-05 主进程授权补修（task-research-budget-gate-20261205 S7）] findings 豁免理由校验：
# [cr-fix 2026-12-05 MAJOR-3] 现象: 空壳 marker 后紧跟 ≥10 字普通正文被当作理由, B1 rc=0。
#   根因: 旧实现 pending 分支只数紧邻下一行的非空白字符数, 不校验该行是否为登记行。
#   修法: 行级锚定——marker 必须在行首(允许 -/* 列表符与 ** 粗体包裹), 理由必须与 marker 同行且
#   去空白 ≥10 字符; 普通正文偶含 marker 串不算登记(对齐 analysis-delegation.md §10.3 格式)。
# Why:  原判定只 grep marker，空壳 marker 也放行 = 假豁免，违背 Rule 131.3 /
#       analysis-delegation.md §10.3 的「豁免须登记理由」条款；改为机器判据。
#       字符数用 bash ${#s}（本仓 UTF-8 locale 下按字符计），避免按字节把短中文理由误判达标。
findings_exemption_valid() {
    local f="$1" line reason compact has_marker=0 ok=0
    while IFS= read -r line || [[ -n "$line" ]]; do
        case "$line" in
            *"[research-budget:N/A]"*) has_marker=1 ;;
        esac
        # 行级锚定: 仅「行首(可带列表符/粗体) + marker + 同行理由」为合法登记行
        if [[ "$line" =~ ^[[:space:]]*([\-\*][[:space:]]+)?(\*\*)?\[research-budget:N/A\] ]]; then
            reason="${line#*\[research-budget:N/A\]}"
            compact="${reason//[[:space:]]/}"
            if [ "${#compact}" -ge 10 ]; then ok=1; fi
        fi
    done < "$f"
    [ "$has_marker" -eq 1 ] && [ "$ok" -eq 1 ]
}

# [cr-fix 2026-12-05 BLOCKER-2] Rule 131.3 双锚统一判定:
# 现象: 三道门把 .exempt 只按「文件存在」判定, 空文件即可豁免, OR 语义架空双锚。
# 根因: pretool/plan/receipt 各自实现, 既未校验理由长度也未校验 findings 登记。
# 修法: 抽取统一校验——①.exempt 去空白 ≥10 字符 ②findings 行级登记有效, 两者 AND; 三处共用。
exempt_reason_valid() {
    local f="$1" compact
    [ -f "$f" ] || return 1
    compact="$(tr -d '[:space:]' < "$f" 2>/dev/null)" || return 1
    [ "${#compact}" -ge 10 ]
}

exemption_valid() {
    local pd="$1" sid="$2" findings="$1/findings.md"
    exempt_reason_valid "$pd/.research-budget-side/$sid.exempt" || return 1
    [ -f "$findings" ] || return 1
    findings_exemption_valid "$findings"
}

plan_dir_from_side() {
    local side="$1"
    case "$side" in
        */.research-budget-side) printf '%s' "${side%/.research-budget-side}" ;;
        *) printf '' ;;   # /tmp 兜底无计划目录 → 无 findings 可配对, 拒绝豁免(fail-closed)
    esac
}

cmd_plan() {
    local pf="${1:-}" mode; mode="$(get_mode)"
    if [ "$mode" = off ]; then return 0; fi
    if [ -z "$pf" ] || [ ! -f "$pf" ]; then
        printf '[research-budget] B1 task_plan.md 不可读: %s\n' "$pf" >&2
        return 2
    fi
    local pd; pd="$(cd "$(dirname "$pf")" && pwd)"
    local bad=0
    # 豁免：①计划预算声明行 ②Rule 131.3 双锚=findings N/A 登记(行级理由≥10字) AND side .exempt(理由≥10字)
    # [cr-fix 2026-12-05 BLOCKER-2] 原两通道各自 return 0 = OR; 现合并为 AND, 缺任一锚即不豁免。
    if grep -qE '^[[:space:]]*-[[:space:]]+\*\*Research budget:\*\*' "$pf"; then return 0; fi
    local findings_ok=0
    if [ -f "$pd/findings.md" ] && grep -qF '[research-budget:N/A]' "$pd/findings.md"; then
        if findings_exemption_valid "$pd/findings.md"; then
            findings_ok=1
        else
            printf '[research-budget] ✗ B1 findings 豁免缺理由(≥10字): %s\n' "$pd/findings.md"
            bad=1
        fi
    fi
    shopt -s nullglob
    local exempts=("$pd"/.research-budget-side/*.exempt)
    shopt -u nullglob
    if [ "$findings_ok" -eq 1 ]; then
        local e esid exempt_ok=0
        for e in "${exempts[@]}"; do
            esid="${e##*/}"; esid="${esid%.exempt}"
            if exemption_valid "$pd" "$esid"; then exempt_ok=1; break; fi
        done
        if [ "$exempt_ok" -eq 1 ]; then return 0; fi
        printf '[research-budget] ✗ B1 豁免双锚不全: findings 已登记但 .exempt 缺理由(≥10字)\n'
        bad=1
    fi

    local rows; rows="$(dump_sunits "$pf")"
    # legacy / 无 S-unit 表 → 跳过表判据，但 findings 空壳违规仍由末尾 bad 出口拒绝
    local id goal exec gl kw hit
    while [ -n "$rows" ] && IFS=$'\037' read -r id goal exec; do
        gl="${goal,,}"
        hit=0
        for kw in "${RESEARCH_WORDS[@]}"; do
            case "$gl" in
                *"$kw"*) hit=1; break ;;
            esac
        done
        if [ "$hit" -eq 1 ] && [[ "$exec" == *主进程* ]]; then
            printf '[research-budget] ✗ B1 %s: 主进程执行调研类 S-unit「%s」（Rule 131 应派低档子代理）\n' "$id" "$goal"
            bad=1
        fi
    done <<< "$rows"
    if [ "$bad" -eq 0 ] || [ "$mode" = warn ]; then return 0; fi
    return 1
}

check_b2_entry() {
    local pd="$1" ref="$2" executor="$3" base stem key cp fn
    if [ -z "$ref" ]; then return 1; fi
    if [[ "$ref" = /* ]]; then
        if [ ! -f "$ref" ]; then return 1; fi
    else
        if [ ! -f "$pd/$ref" ] && [ ! -f "$pd/../../$ref" ]; then return 1; fi
    fi
    base="${ref##*/}"
    if [ -z "$base" ]; then return 1; fi
    stem="${base%.*}"
    key="${executor%%（*}"
    key="${key%%(*}"
    key="${key%% *}"
    for cp in "$pd"/subagent-state/*; do
        if [ ! -f "$cp" ]; then continue; fi
        fn="${cp##*/}"
        if [[ "$fn" == *"$base"* ]] || [[ "$fn" == *"$stem"* ]] || { [ -n "$key" ] && [[ "$fn" == *"$key"* ]]; }; then
            return 0
        fi
    done
    return 1
}

cmd_receipt() {
    # [cr-fix 2026-12-05 MAJOR-4] 现象: 头部契约声明 off 全程放行, 但 receipt 无 get_mode, off 档 B3 仍 rc1;
    #   warn 档同样 rc1, 与 pretool/plan 的 warn→rc0 口径三套并存。
    # 根因: cmd_receipt 从未读取档位 env。
    # 修法: off 入口短路(SKIP 一行, rc0); enforce 维持 rc1; warn 在末尾把 FAIL 降级为告警且 rc0。
    local mode; mode="$(get_mode)"
    if [ "$mode" = off ]; then
        printf '[research-budget] SKIP: off 档全程放行（B2/B3 不判定）\n'
        return 0
    fi
    local pd="${1:-}"
    if [ -z "$pd" ] || [ ! -d "$pd" ]; then
        printf '[research-budget] B2/B3 plan-dir 不可读: %s\n' "$pd" >&2
        return 2
    fi
    pd="$(cd "$pd" && pwd)"
    local bad=0 has_jq=0 jf="$pd/analysis-delegation.json" ref executor
    # [2026-12-05 续单 task-research-budget-gate-20261205 S7] B3 豁免理由校验：
    # What: 超预算计数存在时，findings 豁免须行级 marker + ≥10 字非空白理由；.exempt 须理由 ≥10 字。
    # Why:  与 plan 子命令共用 findings_exemption_valid()/exemption_valid()，防 B3 绕过 Rule 131.3
    #       「豁免须登记理由 + 双锚」形成两套口径；空壳 marker/空 .exempt 须显式 FAIL 而非静默放行。
    # [cr-fix 2026-12-05 BLOCKER-2] 原 `.exempt 存在 OR findings 有效` 已改为双锚 AND（详见 exemption_valid）。
    local findings="$pd/findings.md" has_na=0 valid_na=0
    if command -v jq >/dev/null 2>&1; then has_jq=1; fi
    if [ -f "$findings" ] && grep -qF '[research-budget:N/A]' "$findings"; then
        has_na=1
        if findings_exemption_valid "$findings"; then valid_na=1; fi
    fi

    # B2：仅校验 research 类且 status=accepted 的回执；class/cls 双字段兼容（权威字段=class，见 analysis-delegation.md §7）
    if [ -f "$jf" ]; then
        if [ "$has_jq" -eq 0 ]; then
            printf '[research-budget] jq 缺失，B2 fail-open（stderr 留痕，不冒领 PASS）\n' >&2
        elif ! jq -e 'type == "array"' "$jf" >/dev/null 2>&1; then
            printf '[research-budget] ✗ B2 analysis-delegation.json 非 JSON 数组: %s\n' "$jf" >&2
            bad=1
        else
            while IFS=$'\t' read -r ref executor; do
                if ! check_b2_entry "$pd" "$ref" "$executor"; then
                    printf '[research-budget] ✗ B2 research/accepted 回执无真实 result_ref 或 subagent-state 检查点: %s\n' "$ref" >&2
                    bad=1
                fi
            done < <(jq -r '
                [.[]? | select((((.class // .cls // "") | tostring) | ascii_downcase) | contains("research"))
                       | select(.status == "accepted")]
                | .[] | [(.result_ref // ""), (.executor // "")] | @tsv
            ' "$jf" 2>/dev/null || true)
        fi
    fi

    # B3：计数超阈且无对应 .exempt、findings 无 [research-budget:N/A] → FAIL
    local side="$pd/.research-budget-side" f scan readc
    shopt -s nullglob
    for f in "$side"/*.json; do
        scan=0; readc=0
        if [ "$has_jq" -eq 1 ]; then
            scan="$(jq -r '(.scan // 0)' "$f" 2>/dev/null || printf '0')"
            readc="$(jq -r '(.read // 0)' "$f" 2>/dev/null || printf '0')"
        else
            # 降级 grep 解析：只抽数字，格式腐烂时归零 → fail-open（不误拦），stderr 留痕
            printf '[research-budget] jq 缺失，B3 降级 grep 解析: %s\n' "$f" >&2
            scan="$(grep -o '"scan"[[:space:]]*:[[:space:]]*[0-9]\+' "$f" 2>/dev/null | grep -o '[0-9]\+$' | head -n 1 || true)"
            readc="$(grep -o '"read"[[:space:]]*:[[:space:]]*[0-9]\+' "$f" 2>/dev/null | grep -o '[0-9]\+$' | head -n 1 || true)"
        fi
        if [[ ! "$scan" =~ ^[0-9]+$ ]]; then scan=0; fi
        if [[ ! "$readc" =~ ^[0-9]+$ ]]; then readc=0; fi
        if [ "$scan" -gt "$SCAN_LIMIT" ] || [ "$readc" -gt "$READ_LIMIT" ]; then
            local esid="${f##*/}"; esid="${esid%.json}"
            local ef="${f%.json}.exempt"
            # [cr-fix 2026-12-05 BLOCKER-2] 双锚 AND: .exempt 理由 + findings 行级登记缺一即 FAIL。
            if exemption_valid "$pd" "$esid"; then continue; fi
            if [ "$has_na" -eq 1 ] && [ "$valid_na" -eq 0 ]; then
                printf '[research-budget] ✗ B3 豁免缺理由(≥10字): %s\n' "$findings" >&2
            fi
            if [ -f "$ef" ] && ! exempt_reason_valid "$ef"; then
                printf '[research-budget] ✗ B3 .exempt 豁免缺理由(≥10字): %s\n' "$ef" >&2
            fi
            printf '[research-budget] ✗ B3 超预算未豁免: %s (scan=%s/%s read=%s/%s)\n' "${f##*/}" "$scan" "$SCAN_LIMIT" "$readc" "$READ_LIMIT" >&2
            bad=1
        fi
    done
    shopt -u nullglob
    if [ "$bad" -ne 0 ]; then
        # [cr-fix 2026-12-05 MAJOR-4] warn=FAIL 降级告警 rc0；enforce 维持 rc1。
        if [ "$mode" = warn ]; then
            printf '[research-budget] WARN: warn 档 B2/B3 FAIL 降级告警（rc=0，未阻断终验）\n' >&2
            return 0
        fi
        return 1
    fi
    printf '[research-budget] receipt OK\n'
    return 0
}

case "${1:-}" in
    pretool) cmd_pretool ;;
    plan) shift; cmd_plan "${1:-}" ;;
    receipt) shift; cmd_receipt "${1:-}" ;;
    *)
        printf '[research-budget] Usage: %s pretool|plan <task_plan.md>|receipt <plan-dir>\n' "$0" >&2
        exit 2
        ;;
esac
