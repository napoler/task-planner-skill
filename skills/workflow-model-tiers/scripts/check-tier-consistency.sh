#!/usr/bin/env bash
# check-tier-consistency.sh — P-09「档位声明外部体量复核」（mini 四条件体量复核 + L0 禁滥用复核）
# [2026-10-16 P-09 实施] 审计提案 P-09 根因：task_plan.md 的 plan_tier（standard/mini）与
#   execution_lane（L0/L1/L2）由计划文件内自行声明，无外部体量复核——重计划可自声明 mini/L0
#   降档规避门控（38.4 五处豁免 + 38.7 轻量通道都被降档声明白拿）。本脚本把判定面落在计划文件
#   本体的机器可抽指标上，让「声明」与「体量」可机器对照。
#
# What（判定面 + 输入输出契约）：
#   输入: <plan-dir>/task_plan.md；抽取 frontmatter `plan_tier:` 与 `execution_lane:` 声明值
#     （行首锚定 ^plan_tier: / ^execution_lane:，排除 HTML 注释伪声明 `<!-- plan_tier: standard -->`）。
#   外部体量指标（全部由计划本体机器抽取，无外部输入）：
#     lines   = 计划行数（wc -l）
#     phases  = Phase 标题数（^#{2,4} Phase[数字] 行；容器标题「## Phases」不计——防计数虚增）
#     vc      = VC 去重数（VC-N 字面）
#     sunit   = S-unit 去重数（S-N 字面，词边界守护防 PASS-1 / VC-1 式误命中）
#     scope   = 「执行范围限制」表数据行数（无该段 = 0 且跳过文件数检查）
#   判定（仅当声明 mini 或 L0/L0-T 时触发；standard/full 声明不触发——降档声明才有复核面）：
#     · mini 体量复核（Rule 38.1 四条件的机器近似，任一命中 → 不一致）：
#         phases > 2 ∨ vc ≥ 5 ∨ sunit ≥ 3 ∨ lines > 150
#     · L0 禁滥用复核（Rule 38.7「禁止 L0/L0-T 滥用」，任一命中 → 不一致）：
#         多 Phase（phases ≥ 2；L0=单 Phase 执行）∨ 多文件（scope > 3；L0-T cap 12）
#         ∨ 重门控（sunit ≥ 3，多 S-unit 派发=超出轻量通道单 Phase 直做形态）
#   输出（**stdout**，供 caller 中继）前缀 `[tier-consistency]`：
#     不一致: `[tier-consistency] ✗ 声明 plan_tier=mini 但体量达 standard 级: <指标>`
#             `[tier-consistency] ✗ 声明 execution_lane=L0 但形态超出轻量通道: <指标>`
#     无声明: `[tier-consistency] SKIP (无档位声明 ...)` → exit 0（无判定面 fail-open）
#   退出码: 0=档位声明与体量一致（或无判定面）；1=存在不一致；2=输入缺失（plan-dir 缺失/非目录 / task_plan.md 缺失）
#
# Why（设计取舍，逐条给理由）：
#   · 判定面为何是计划本体指标而非「声明 vs 外部输入」：P-09 痛点恰是声明自洽（无外部输入可比对）——
#     唯一可机器对照的面 = 计划本体自身的体量形态（Phase/VC/S-unit/行数/scope 表），且该面重计划
#     自己填写、可被机器清点，构成「自声明」的外部复核闭环。
#   · 阈值为何取「达 standard 级才报」的保守单指标触发（无多数投票）：
#     phases ≤2 与 vc <5 精确对齐 38.2/38.4（mini=2 Phase；VC 门 standard=5 vs mini=2，
#     mini 计划 vc 达 5 = 体量已按 standard 仪式展开）；sunit ≥3 = 多单元派发已超出轻量档单 Phase
#     直做形态；lines=150 保守取值——容忍携带 standard 区块（51.1 用户需求原文/53.1 根源覆盖表
#     等标配段）的 mini 计划，阈值是「体量达 standard 级」的下界而非 mini 模板 80 行硬限。
#   · 无档位声明为何 exit 0 而非 2：对齐 38.1「未声明 plan_tier 的既有计划 → 全部按 standard 执行，
#     零影响」口径——无声明 = 无降档行为 = 无判定面（fail-open）；exit 2 仅留给输入缺失（无文件可判）。
#   · scope 表缺失为何跳过文件数检查：无表即无文件清单可清点（fail-open，同 check-evidence-anchor.sh
#     「缺表头即跳过」范式）；但多 Phase / 重门控两项与 scope 表无关，照常判定。
#   · L0-T 为何 cap 12 非 3：L0-T 纯文本档（2026-10-15 文本优先裁决，task-v177）文件数不设硬上限、
#     cap ≤12 防变相基建（38.7 L0-T 条款原文）；判定以计划内 `L0-T` 字面探测分流。
# [2026-11-26 task-spec-consumption-chain S6] 增量（仅追加判定面，既有 exit 0/1/2 语义不变）：
#   ① 反向错配硬错: 同目录 plan-state.json 的 template_ref 文件名含 mini-lite/l0-lite，而 task_plan.md
#     行首声明 plan_tier=standard → ✗ + FAILS（不受 plan_tier_enforce=warn 默认影响）。
#     根因: init 轻量档会强制改写 JSON 模板为 mini-lite，档位未声明时仍按 standard 执行，原脚本只查
#     「mini 声明但体量过大」，反向（轻量模板+standard 标签）无判定面（plan-brief.md §2 gap 4/5）。
#   ② 项目级模板存在性提示: 从 plan-dir 向上找到 .zcode|claude/plan-templates 目录，且计划声明
#     template_type=general/mini-lite，且无 [template-select] 理由行 → 提示行并计 FAILS。
#     理由: 项目已带专属创作模板却选通用/轻量模板，属于规范消费漏接，须在计划期登记选择理由才可豁免。
#   抽取只用 grep/sed/basename，不引入 jq/python（SPEC-2 纯 bash）；不新增 hook/派发前拦截（22.4e）。
# 用法: bash check-tier-consistency.sh <plan-dir>
# 依赖: bash + grep/awk/sed/sort/wc（无 jq / 无 python，纯 bash 实现，同 check-evidence-anchor.sh 口径）
set -u

# [2026-12-03 S22/C-2] What: 定位 lib/waiver-log.sh 供 rc=2 留痕调用；Why: 门可从任意 cwd 调用，脚本目录须从 BASH_SOURCE 推导（S21 既有口径）。
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PLAN_DIR="${1:-}"
if [ -z "$PLAN_DIR" ] || [ ! -d "$PLAN_DIR" ]; then
    # [2026-12-03 S22/C-2] What: 计划目录推导不出，跳过留痕（不报错）；Why: 账本写入依赖目录存在，brief C-2 规定此情形只跳过。
    printf '[tier-consistency] ERROR: plan-dir 缺失或非目录: %s\n' "${PLAN_DIR:-<empty>}" >&2
    exit 2
fi
# [2026-12-03 task-stop-causes-20261203] 失败出口输出可执行下一步（tier 反向错配时 [next] 给 repair-tier）；fail-open。
_tp_tier_next() {
  local _rc=$?
  [ "$_rc" -ne 0 ] || return 0
  [ -n "${PLAN_DIR:-}" ] && [ -d "$PLAN_DIR" ] || return 0
  local _sd _nx
  _sd="$(cd "$(dirname "$0")" && pwd)"
  _nx="$(python3 "$_sd/planctl.py" recover --plan-dir "$PLAN_DIR" --fields next_step --max-lines 3 2>/dev/null | sed -n 's/^Next Step: //p' | head -n1)"
  [ -n "$_nx" ] && echo "[next] $_nx" >&2
}
trap '_tp_tier_next' EXIT
PLAN_FILE="$PLAN_DIR/task_plan.md"
if [ ! -f "$PLAN_FILE" ]; then
    # [2026-12-03 S22/C-2] What: rc=2 输入异常放行前追加 FAILOPEN 记录（目录=既有入参 PLAN_DIR）；Why: 静默放行须可审计，CLI 子进程不改动 shell 选项以守住 EXIT trap 下的 rc=2 与 stdout。
    [ -f "$CORE_SCRIPTS/lib/waiver-log.sh" ] && bash "$CORE_SCRIPTS/lib/waiver-log.sh" record --plan-dir "$PLAN_DIR" --gate check-tier-consistency.sh --kind FAILOPEN --via "rc=2 input-error" || true
    printf '[tier-consistency] ERROR: task_plan.md 缺失: %s\n' "$PLAN_FILE" >&2
    exit 2
fi

# ── 声明抽取（优先 plan-state.json，MD meta 行作兼容）────────────────────────────
# [2026-12-02 task-tpi-p0-fixes] 统一 l0-lite 识别：优先 plan-state.json；MD meta 兼容。
TIER=""; LANE=""; TEMPLATE_REF_PS=""
STATE_FILE="$PLAN_DIR/plan-state.json"
if [ -f "$STATE_FILE" ]; then
    TIER="$(grep -oE '"plan_tier"[[:space:]]*:[[:space:]]*"[^"]*"' "$STATE_FILE" 2>/dev/null | head -1 | sed -E 's/.*"([^"]*)"[[:space:]]*$/\1/' || true)"
    LANE="$(grep -oE '"execution_lane"[[:space:]]*:[[:space:]]*"[^"]*"' "$STATE_FILE" 2>/dev/null | head -1 | sed -E 's/.*"([^"]*)"[[:space:]]*$/\1/' || true)"
    TEMPLATE_REF_PS="$(grep -oE '"template_ref"[[:space:]]*:[[:space:]]*"[^"]*"' "$STATE_FILE" 2>/dev/null | head -1 | sed -E 's/.*"([^"]*)"[[:space:]]*$/\1/' || true)"
fi
[ -n "$TIER" ] || TIER="$(grep -m1 -E '^plan_tier:' "$PLAN_FILE" 2>/dev/null | sed -E 's/^plan_tier:[[:space:]]*//' | tr -d '[:space:]' | tr 'A-Z' 'a-z' || true)"
if [ -z "$LANE" ]; then
    LANE="$(grep -m1 -E '^execution_lane:' "$PLAN_FILE" 2>/dev/null | grep -oE 'L[012]([_-][A-Za-z0-9]+)*' | head -n 1 || true)"
fi
IS_L0T=0
grep -q 'L0-T' "$PLAN_FILE" && IS_L0T=1

# ── [S6 2026-11-26] 模板/档位反向错配 + 项目级模板选择登记（FAILS 在此统一初始化）──
# [2026-12-02 task-tpi-p0-fixes] 统一 l0-lite 识别：优先 plan-state.json；MD meta 兼容。
# 合法 l0-lite = plan_tier:l0-lite && template_type/ref 含 l0-lite && execution_lane:L0
# standard+lite 模板 = tier_upgrade_incomplete（非法半升级）→ 拒绝并提示迁移。
FAILS=0
# 反向错配: 只读同目录 plan-state.json（权威源），grep -o 抽 template_ref，禁 jq/python。
STATE_FILE="$PLAN_DIR/plan-state.json"
TEMPLATE_REF="${TEMPLATE_REF_PS:-}"
[ -n "$TEMPLATE_REF" ] || TEMPLATE_REF="$(grep -o '"template_ref"[^,}]*' "$STATE_FILE" 2>/dev/null | head -n 1 | sed -E 's/.*"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/')"
# MD meta template_type/ref 兼容（plan-state 无 template_ref 时兜底）
TEMPLATE_REF_MD="$(grep -m1 -E '^(template_type|template_ref):' "$PLAN_FILE" 2>/dev/null | sed -E 's/^[^:]+:[[:space:]]*//' | tr -d '[:space:]')"
TEMPLATE_REF_EFF="${TEMPLATE_REF:-$TEMPLATE_REF_MD}"
_tier_l="${TIER,,}"; _lane_l="${LANE,,}"; _ref_l="${TEMPLATE_REF_EFF,,}"
_lite_ref=0; case "$_ref_l" in *l0-lite*|*mini-lite*) _lite_ref=1 ;; esac
_l0lite_tier=0; { [ "$_tier_l" = "l0-lite" ] || [ "$_tier_l" = "l0_lite" ]; } && _l0lite_tier=1
_standard_tier=0; { [ "$_tier_l" = "standard" ] || [ "$_tier_l" = "full" ]; } && _standard_tier=1
if [ -n "$TEMPLATE_REF_EFF" ]; then
    REF_BASE="$(basename "$TEMPLATE_REF_EFF")"
    case "$REF_BASE" in
        *mini-lite*|*l0-lite*)
            if [ "$_standard_tier" -eq 1 ]; then
                REF_TYPE="${REF_BASE%.template.json}"
                REF_TYPE="${REF_TYPE%-type.md}"
                REF_EXT='.template.json'
                case "$REF_BASE" in *-type.md) REF_EXT='-type.md' ;; esac
                FAILS=$((FAILS + 1))
                printf '[tier-consistency] ✗ 反向错配 tier_upgrade_incomplete: template_ref=%s(%s) 但 plan_tier=%s（非法半升级）；请迁移到标准模板，或显式设置 plan_tier=l0-lite + execution_lane=L0 + lite 模板\n' \
                    "$REF_TYPE" "$REF_EXT" "$TIER"
            fi
            ;;
    esac
fi
# 合法 l0-lite 组合补充校验：tier=l0-lite 但缺 lane=L0 或缺 lite ref → 视为半升级/不一致
if [ "$_l0lite_tier" -eq 1 ]; then
    if [ "$_lite_ref" -ne 1 ] || [ "$_lane_l" != "l0" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ tier_upgrade_incomplete: plan_tier=l0-lite 但组合不合法（template_ref=%s execution_lane=%s）；合法组合=plan_tier:l0-lite + lite 模板 + execution_lane:L0\n' \
            "${TEMPLATE_REF_EFF:-<无>}" "${LANE:-<无>}"
    fi
fi

# 项目级模板存在性提示: 只查 plan-dir 祖先链上的模板目录，不扫描任意路径（对齐 check-template-type.sh 探测口径）。
_PJ_TPL_ROOT=""
_WALK_DIR="$(cd "$PLAN_DIR" && pwd)"
while [ "$_WALK_DIR" != "/" ]; do
    if [ -d "$_WALK_DIR/.claude/plan-templates" ]; then
        _PJ_TPL_ROOT="$_WALK_DIR/.claude/plan-templates"
        break
    fi
    if [ -d "$_WALK_DIR/.zcode/plan-templates" ]; then
        _PJ_TPL_ROOT="$_WALK_DIR/.zcode/plan-templates"
        break
    fi
    _WALK_DIR="$(dirname "$_WALK_DIR")"
done
if [ -n "$_PJ_TPL_ROOT" ]; then
    # 三形态声明抽取: 行首 / HTML 注释 / 表格行（同 check-template-type.sh 兼容面）；空值=无判定面。
    _DECL="$(grep -m1 -E '^template_type:' "$PLAN_FILE" | sed 's/^template_type:[[:space:]]*//;s/[[:space:]（].*$//')"
    if [ -z "$_DECL" ]; then
        _DECL="$(grep -m1 -oE '<!--[[:space:]]*template_type:[[:space:]]*[A-Za-z0-9-]+' "$PLAN_FILE" | sed 's/.*template_type:[[:space:]]*//')"
    fi
    if [ -z "$_DECL" ]; then
        _DECL="$(grep -m1 '|[[:space:]]*template_type[[:space:]]*|' "$PLAN_FILE" | awk -F'|' '{gsub(/[[:space:]]/,"",$3); print $3}' | sed 's/（.*//')"
    fi
    case "$_DECL" in
        general|mini-lite)
            if ! grep -q '\[template-select\]' "$PLAN_FILE"; then
                FAILS=$((FAILS + 1))
                printf '[tier-consistency] ⚠ 项目级模板存在（%s）但 template_type=%s 未登记 [template-select] 理由（计入 FAILS；计划期登记 [template-select] <理由> 即豁免）\n' \
                    "$_PJ_TPL_ROOT" "$_DECL"
            fi
            ;;
    esac
fi

# ── 体量指标抽取 ─────────────────────────────────────────────────────────────
# lines / phases（容器标题「## Phases」不计，只认带数字的 Phase 标题行）
LINES="$(wc -l < "$PLAN_FILE")"
PHASES="$(grep -cE '^#{2,4}[[:space:]]*Phase[[:space:]]*[0-9]' "$PLAN_FILE" || true)"
PHASES="${PHASES:-0}"
# vc / sunit 去重计数：前置词边界守护（前一字符非字母数字），防 PASS-1 / MISMATCH 等散文误命中
VC="$(grep -oE '(^|[^A-Za-z0-9])VC-[0-9]+' "$PLAN_FILE" | grep -oE 'VC-[0-9]+' | sort -u | wc -l)"
SUNIT="$(grep -oE '(^|[^A-Za-z0-9])S-[0-9]+' "$PLAN_FILE" | grep -oE 'S-[0-9]+' | sort -u | wc -l)"
# scope 表数据行数（「## ⚠️ 执行范围限制」段内 | 行，跳过表头与分隔行；无段=0 且 SCOPE_FOUND=0）
_SCOPE_OUT="$(awk '
    /^##[^#]/ { if (index($0, "执行范围限制") > 0) { insec = 1; found = 1 } else { insec = 0 } next }
    insec == 1 && /^\|/ {
        row = $0; gsub(/[*`]/, "", row)
        if (row ~ /^[[:space:]]*\|[[:space:]|-]+$/) next   # 分隔行 |----|
        if (!seen++) next                                    # 表头
        n++
    }
    END { printf "%d %d", n + 0, found + 0 }
' "$PLAN_FILE" 2>/dev/null)"
SCOPE="${_SCOPE_OUT%% *}"
SCOPE_FOUND="${_SCOPE_OUT#* }"
[ -n "$SCOPE" ] && [ -n "$SCOPE_FOUND" ] || { SCOPE=0; SCOPE_FOUND=0; }

# ── 无判定面：两档声明均缺 → SKIP exit 0（fail-open，对齐 38.1 legacy 零影响口径）──
# [S6] 仅当 S6 新增模板面也无 FAIL（如项目模板提示）时才 SKIP；有 FAIL 则继续走统一汇总 exit 1。
if [ -z "$TIER" ] && [ -z "$LANE" ] && [ "$FAILS" -eq 0 ]; then
    printf '[tier-consistency] SKIP (无档位声明: plan_tier / execution_lane 均缺 → 无判定面, exit 0)\n'
    exit 0
fi

# ── 阈值常量（保守「达 standard 级」近似，单一指标触发；改动前须跑存量基线）────────
MINI_MAX_PHASES=2    # 38.2: mini = 2 Phase（实施+验收）
MINI_VC_LIMIT=5      # 38.4 VC 门: standard=5 vs mini=2；vc ≥5 = 体量达 standard 级
MINI_MAX_SUNIT=2     # sunit ≥3 = 多 S-unit 派发，超出轻量档单 Phase 直做形态
MINI_MAX_LINES=150   # 行数保守下界（容忍 standard 区块携带）
L0_MAX_FILES=3       # 38.7 L0: ≤3 文件
L0T_MAX_FILES=12     # 38.7 L0-T 纯文本档 cap ≤12（task-v177 文本优先裁决）
L0_MAX_PHASES=1      # 38.7 L0: 单 Phase 执行
L0_MAX_SUNIT=2       # L0 重门控: sunit ≥3 = 多单元派发
# FAILS 已在 S6 模板/档位块初始化（上方），此处不再重置，避免覆盖新增判定结果。

# ── mini 体量复核（Rule 38.1 四条件外部近似）──
if [ "$TIER" = "mini" ]; then
    if [ "$PHASES" -gt "$MINI_MAX_PHASES" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ 声明 plan_tier=mini 但体量达 standard 级: Phase 数=%s（> %s, mini 应 ≤2 Phase）\n' "$PHASES" "$MINI_MAX_PHASES"
    fi
    if [ "$VC" -ge "$MINI_VC_LIMIT" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ 声明 plan_tier=mini 但体量达 standard 级: VC 数=%s（≥%s 达 standard 级, mini 阈值 ≤%s）\n' "$VC" "$MINI_VC_LIMIT" "$((MINI_VC_LIMIT - 1))"
    fi
    if [ "$SUNIT" -gt "$MINI_MAX_SUNIT" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ 声明 plan_tier=mini 但体量达 standard 级: S-unit 数=%s（> %s, 多单元派发超出轻量档形态）\n' "$SUNIT" "$MINI_MAX_SUNIT"
    fi
    if [ "$LINES" -gt "$MINI_MAX_LINES" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ 声明 plan_tier=mini 但体量达 standard 级: 计划行数=%s（> %s）\n' "$LINES" "$MINI_MAX_LINES"
    fi
fi

# ── L0 禁滥用复核（Rule 38.7: 多文件/多 Phase/重门控 → 不适用轻量通道）──
# L0-E 豁免: 纯执行档（权重 0 口径: 零受管变更 ∧ 产物落 gitignore 区, SKILL.md:187）, 套 L0 单 Phase cap 与其定义冲突 → 不进入本复核块
# L0-T 全量继承 L0 三项检查（单 Phase / cap 取 L0T_MAX_FILES / S-unit cap）; 仅 L0-E 整体豁免（修正轮 2026-10-23: L0-T 单 Phase cap 不回退, 主进程裁决）
if [ "$LANE" = "L0" ] || [ "$LANE" = "L0-T" ]; then
    CAP=$L0_MAX_FILES
    [ "$IS_L0T" -eq 1 ] && CAP=$L0T_MAX_FILES
    if [ "$PHASES" -gt "$L0_MAX_PHASES" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ 声明 execution_lane=%s 但形态超出轻量通道: 多 Phase（Phase 数=%s, L0 应单 Phase 执行）\n' "$LANE" "$PHASES"
    fi
    if [ "$SCOPE_FOUND" -eq 1 ] && [ "$SCOPE" -gt "$CAP" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ 声明 execution_lane=%s 但形态超出轻量通道: 多文件（scope 表文件数=%s > cap %s%s）\n' \
            "$LANE" "$SCOPE" "$CAP" "$([ "$IS_L0T" -eq 1 ] && printf '（L0-T 纯文本档）' || true)"
    fi
    if [ "$SUNIT" -gt "$L0_MAX_SUNIT" ]; then
        FAILS=$((FAILS + 1))
        printf '[tier-consistency] ✗ 声明 execution_lane=%s 但形态超出轻量通道: 重门控（S-unit 数=%s, 多单元派发超出轻量档形态）\n' "$LANE" "$SUNIT"
    fi
fi

if [ "$FAILS" -gt 0 ]; then
    printf '[tier-consistency] ✗ %d 项档位/体量不一致（plan_tier=%s execution_lane=%s; lines=%s phases=%s vc=%s sunit=%s scope=%s）— 改回 standard/L1 或按真实档位重列计划\n' \
        "$FAILS" "${TIER:-<无>}" "${LANE:-<无>}" "$LINES" "$PHASES" "$VC" "$SUNIT" "$SCOPE"
    exit 1
fi
printf '[tier-consistency] ✓ 档位声明与体量一致（plan_tier=%s execution_lane=%s; lines=%s phases=%s vc=%s sunit=%s scope=%s）\n' \
    "${TIER:-<无>}" "${LANE:-<无>}" "$LINES" "$PHASES" "$VC" "$SUNIT" "$SCOPE"
exit 0
