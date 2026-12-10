#!/usr/bin/env bash
# [2026-10-11 task-v169-user-session-log-write-once] selftest-session-log.sh — Rule 80 用户会话逐字记录全链落点静态断言套件（SL-01..10）
# [2026-10-15 task-v176 CR 修复 MAJOR-2] 续增 SL-11 动态断言（空锚豁免实证，fixture 全部 mktemp 建于 /tmp，trap EXIT 清理）：
#      基线 `- 0`（init 建档时无条目，D4a 归一形态）+ append 首条 `## #1` → enforce 档 check-complete 全门链
#      PASS（rc=0，不误判 baseline-drift）；删条回退（基线条目数=2 现存=1）→ enforce 档 rc=1（回退校验仍拦截）。
#      原行为：sl_bl_sha=`-` 时 cur_sha≠`-` 恒成立 → enforce 误阻断 / warn 告警噪音；豁免后 `-` 基线
#      只锚定「不可回退为有旧首条」，合法 append 首条放行（豁免语义见 check-complete.sh SESSION-LOG GATE 注释）。
# WHAT: 机械断言 Rule 80「用户会话逐字记录专档（只写不改 append-only）」全链守护面 11 组落点：
#      模板存在性/三关键词/条目格式/恢复协议（SL-01/02）→ task_plan.md 指针区块在案（SL-03）
#      → critical-rules 80.1-80.6 六子条（SL-04）→ SKILL.md 1-80 索引接线（SL-05）
#      → check-complete.sh SESSION-LOG GATE 三件套（SL-06）→ init-session.sh 建档块+6/6 字面（SL-07）
#      → 指针区块纯静态负断言（SL-08）→ 零新 config 键 properties=44（SL-09, 对齐 DD-20; task-perf-opt 合法新增 2 键 42→44）
#      → registry 自登记（SL-10）。10 组断言全 PASS exit 0, 任一 FAIL exit 1。纯 grep/awk/jq 静态断言, 无 fixture。
# [2026-10-24 task-tplrender CR-fix BLOCKER-1] 续增 SL-12 动态断言（二次 init 幂等：渲染接线只渲本轮
#      新建文件，不触碰用户已 append 的 user-session-log.md——见断言处 Rule 45 注释）。原 11 组 → 12 组。
# WHY: 需求锚 R4（用户任务需求与对话内容逐字记录进 Task Plan 文档）+ R5（记录性文档只写入不修改）
#      是用户原话铁律；Rule 80.6③ 要求 selftest 静态断言守护全链落点，防模板/规则/门控被后续改动静默移除。
# 口径: 任务书 task-v169 §2 十条断言判定口径表；结构/style 照抄 selftest-knowledge-brief.sh 范式
#      （set -u / t() 计数器 / [PASS]/[FAIL] / Total / exit 语义）。
# 纪律: 本脚本只做只读静态断言 —— 禁写 config.json、禁 git 写操作（Rule 80.6/80.2 同口径）。
set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/plan-constants.sh"  # [2026-11-29 task-skill-step-followup-20261129] 纪元/键数单一数值源
ROOT="$SCRIPT_DIR/.."                    # <repo-root>/skills/task-planner
SLOG="$ROOT/templates/user-session-log.md"
TPL="$ROOT/templates/task_plan.md"
# [2026-12-10 S92 切分回归修复] SL-19c 的「收尾回读梳理记录」两块已随切分流入 closeout/execution 分卷，
# 改扫 stub+3 分卷拼接流（保持原文行序）；未切分布局回退 stub 单文件。>=2 阈值与关键词不动，不新增夹具。
TPL_PARTS="$ROOT/templates/parts"
if [ -f "$TPL_PARTS/task_plan-contract.md" ] && [ -f "$TPL_PARTS/task_plan-execution.md" ] && [ -f "$TPL_PARTS/task_plan-closeout.md" ]; then
  _TPL_SRC="$(cat "$TPL" "$TPL_PARTS/task_plan-contract.md" "$TPL_PARTS/task_plan-execution.md" "$TPL_PARTS/task_plan-closeout.md")"
else
  _TPL_SRC="$(cat "$TPL")"
fi
CRULES="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
SKILL="$ROOT/SKILL.md"
INIT="$SCRIPT_DIR/init-session.sh"
CHECK="$SCRIPT_DIR/check-complete.sh"
CONFIG="$ROOT/config.json"
REG="$SCRIPT_DIR/selftest-registry.tsv"

PASS=0; FAIL=0
t() { # t <name> <cond-expr...>
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then
        PASS=$((PASS+1)); echo "[PASS] $name"
    else
        FAIL=$((FAIL+1)); echo "[FAIL] $name"
    fi
}

# SL-01: user-session-log.md 存在 + 「只写不改」「append-only」「逐字抄录」三关键词各 ≥1
t "SL-01 user-session-log.md 存在且三关键词(只写不改∧append-only∧逐字抄录)各≥1" bash -c "
    test -f '$SLOG' &&
    [ \"\$(grep -c '只写不改' '$SLOG')\" -ge 1 ] &&
    [ \"\$(grep -c 'append-only' '$SLOG')\" -ge 1 ] &&
    [ \"\$(grep -c '逐字抄录' '$SLOG')\" -ge 1 ]"

# SL-02: 条目格式 `## #N` 形态示例行 + 「## 恢复协议」标题段
t "SL-02 user-session-log.md '## #' 条目示例行 ∧ '^## 恢复协议' 标题段" bash -c "
    [ \"\$(grep -cE '^## #' '$SLOG')\" -ge 1 ] &&
    [ \"\$(grep -c '^## 恢复协议' '$SLOG')\" -ge 1 ]"

# SL-03: task_plan.md 指针区块在案（🗣️ 标题 ≥1 且 user-session-log ≥2）
t "SL-03 task_plan.md 指针区块('🗣️ 用户会话逐字记录'≥1 ∧ 'user-session-log'≥2)" bash -c "
    [ \"\$(grep -c '🗣️ 用户会话逐字记录' '$TPL')\" -ge 1 ] &&
    [ \"\$(grep -c 'user-session-log' '$TPL')\" -ge 2 ]"

# SL-04: 卫星规则卷 Rule 80 六子条（80.1-80.6 行首字面, 精确 =6 防多/缺）
t "SL-04 卫星规则卷 '^80.[1-6] ' = 6" bash -c "
    [ \"\$(grep -cE '^80\.[1-6] ' '$CRULES')\" -eq 6 ]"

# SL-05: Rule 80/81 接线（迁移态口径）
# [2026-10-11 task-v169 原钉: '1-80' = 3] → [2026-10-11 task-v170: '1-81'] → [2026-11-04 R2/R3 宽窗]
#   → [task-skill-step-baseline-20261129 12x 窗口]：历史上本断言=SKILL.md 纪元字面（Rule 80/81 编号索引接线）。
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: 改为双锚——①核心 SKILL.md 保留的
#   user-session-log 方法论锚（逐字落盘/append-only/决策前必读）≥3；②卫星 authority 规则卷 Rule 80 定义锚在案。
#   Why: 核心 SKILL.md 已无编号规则（Rules 1-133 索引随规则卷迁至卫星），纪元字面断言的对象已消失（恒 FAIL）；
#   保留的语义=「Rule 80 方法论在核心落地 + 规则正文在卫星可查」，改锚不改意图。
AUTH_CR="$ROOT/../authority-ledger/references/critical-rules-authority.md"
t "SL-05 SKILL.md 'user-session-log' 方法论锚≥3 ∧ 卫星 authority 卷含 Rule 80 定义锚" bash -c "
    [ \"\$(grep -c 'user-session-log' '$SKILL')\" -ge 3 ] &&
    [ -f '$AUTH_CR' ] &&
    grep -qF '80.8 **决策前读取纪律' '$AUTH_CR'"

# SL-06: check-complete.sh SESSION-LOG GATE 三件套（[session-log-gate] 前缀 + env 开关名 + 零新 config 键/env-only 注释）
# [2026-12-04 task-gate-fix-20261203-f R1-1] P5 合并后 session-log gate 实现在 lib/cc-main-gates.sh，
#   主文件 check-complete.sh 仅保留 source 接线。锚改为查主文件+lib/cc-*.sh（语义不变：三符号仍须在位）。
t "SL-06 check-complete.sh SESSION-LOG GATE('[session-log-gate]'∧TASK_PLANNER_SESSION_LOG_ENFORCE∧零新 config 键|env-only)" bash -c "
    _sl_src=\"\$(cat '$CHECK' '$SCRIPT_DIR'/lib/cc-*.sh 2>/dev/null)\"
    printf '%s' \"\$_sl_src\" | grep -qF '[session-log-gate]' &&
    printf '%s' \"\$_sl_src\" | grep -q 'TASK_PLANNER_SESSION_LOG_ENFORCE' &&
    printf '%s' \"\$_sl_src\" | grep -qE '零新 config 键|env-only'"

# SL-07: init-session.sh 建档（copy_template 专档调用 ≥1 且 verify 回显语句在位）
# [2026-10-24 task-tplrender S13 级联适配]
#   原因: task-tplrender 的渲染接线块注释（init-session.sh L986）含「6/6 verified」字样，
#     全文 `grep -c '6/6'` 由 1 变 2 → 旧断言语义过期（S12 回归 SL-07 FAIL；基线复现确认
#     非既有失败，属新注释撞词导致的断言过期，非真实行为回归）。
#   原行为: [ "$(grep -c '6/6' '$INIT')" -eq 1 ]（全文计数，任何注释/文档撞词即误判）。
#   新断言: 锚定 echo 语句字面 -F 固定串 'echo "[init] 6/6 planning files verified"' 计数=1
#     → 测试意图「最终 verify 输出存在」不放松，且免疫注释撞词；仍为 -eq 1（防重复回显）。
t "SL-07 init-session.sh 'copy_template \"user-session-log.md\"'≥1 ∧ verify 回显语句=1" bash -c "
    [ \"\$(grep -cF 'copy_template \"user-session-log.md\"' '$INIT')\" -ge 1 ] &&
    [ \"\$(grep -cF 'echo \"[init] 6/6 planning files verified\"' '$INIT')\" -eq 1 ]"

# SL-08（负断言）: task_plan.md 指针区块纯静态 —— 无「当前条目数/最近一条」类可变计数（=0）
t "SL-08 task_plan.md 指针区块无可变计数('当前条目数|最近一条'=0, 纯静态)" bash -c "
    [ \"\$(grep -cE '当前条目数|最近一条' '$TPL')\" -eq 0 ]"

# SL-09: 零新 config 键（properties 键数恒 53; task-perf-opt 42→44, task-v172 合法新增 2 键 44→46, P-01 新增 evidence_anchor_enforce 46→47, task-v172/v174/v184 合法新增至 53；[task-v184-S2b] 键数 47→53（S1 引号形态级联漏网补齐））；jq 缺失 = SKIP 计 PASS（对齐 DD-20 先例）
# [task-skill-step-baseline-20261129] 纪元/键数级联：合法新增 step_baseline_enforce 1 键 54→55
if command -v jq >/dev/null 2>&1; then
    _KC="$(plan_config_key_count)"
    t "SL-09 config.json properties 键数 = $_KC（零新 config 键, jq; task-perf-opt 42→44, task-v172 合法新增 2 键 44→46, P-01 1 键 46→47, [task-v184-S2b] 47→53, step_baseline 54→55）" bash -c "
        [ \"\$(jq '.properties|keys|length' '$CONFIG')\" -eq $_KC ]"  # [task-v184-S2b] 键数 47→53（S1 引号形态级联漏网补齐）; [task-align-mandatory-step-20261123] 合法新增 align_anchor_enforce 1 键 53→54; [task-skill-step-baseline-20261129] step_baseline_enforce 54→55
else
    echo "[SKIP] SL-09 jq 不可用, 降级 SKIP 计 PASS（对齐 DD-20 先例）"
    PASS=$((PASS+1))
fi

# SL-10: registry 自登记（本脚本名在 selftest-registry.tsv 恰 1 行 且该行 4 列全非空）
t "SL-10 registry 自登记('selftest-session-log.sh'=1 行 ∧ 该行 NF=4 且四列非空)" bash -c "
    [ \"\$(grep -c 'selftest-session-log.sh' '$REG')\" -eq 1 ] &&
    awk -F'\t' '\$1 ~ /selftest-session-log\\.sh/ {ok = (NF==4 && \$1!=\"\" && \$2!=\"\" && \$3!=\"\" && \$4!=\"\"); found=found ok} END {exit !(found+0)}' '$REG'"

# SL-11 [2026-10-15 task-v176 CR 修复 MAJOR-2]: 基线空锚 `- 0` 豁免动态实证（check-complete.sh 全门链，
# fixture 全部 /tmp mktemp，trap 清理；计划形态对齐 selftest-vc-gate.sh T01 最小全门链过法——
# 无 plan_tier/无 🎯 Goal 单元表/无指针区块的既有放行 fixture，SESSION-LOG GATE 由本断言显式
# 注入 task_plan.md 指针区块激活，.session-log-baseline 手工写 `- 0` 模拟 init 建档空态）：
#   a) 基线 `- 0` + append 首条 `## #1` → enforce 档 rc=0 且 stderr 无 baseline-drift（豁免生效，
#      原实现 cur_sha 恒≠`-` 必报漂移=误阻断）；
#   b) 删条回退（基线 sha 实值 + 条目数 2→1）→ enforce 档 rc=1（回退校验保留，篡改面不放开）。
SL11_TMP="$(mktemp -d)"
trap 'rm -rf "$SL11_TMP"' EXIT
sl_mk_plan() { # <dir> <baseline 行|-> — 最小全门链过法计划（同 selftest-vc-gate scaffold 底座：
    # 三文件非 stub + subagent-state 检查点 + Subagent Handoff 登记表，委派率门交叉校验全过；
    # S-unit 表须位于 Phase 块内——check-plan-dispatch 遇 `## ` 即结算 Phase，缺表=Rule 22.6 违规
    # （PLAN-DISPATCH GATE FAILED 前置阻断，实测 2026-10-15 sl11dbg））
    local d="$1" bl="$2"
    mkdir -p "$d/subagent-state"
    printf 'x\ny\nz\nw\n' > "$d/findings.md"
    printf 'a\nb\nc\nd\n' > "$d/progress.md"
    : > "$d/subagent-state/01-explore.md"
    { printf '%s\n' '# task_plan' \
        '## ✅ Verification Contract' \
        '| # | 判定标准 | 验证方式 | 证据路径 |' '|---|----------|----------|---------|' \
        '| VC-1 | 标准1 | cmd | path |' \
        '### Phase 1: Alpha' '- **Status:** complete' '- **Executor:** explore（mini）' \
        '| ID | 目标 | 执行体 | 输入 | 验收 | 预估时长 | 状态 |' \
        '|----|------|--------|------|------|---------|------|' \
        '| S1 | 勘察 | explore | e1/task_plan.md | PASS | 5min | complete |' \
        '## 🔗 Subagent Handoff 登记表' \
        '| # | 时间 | subagent_type | 任务目标 | 状态 | 结论摘要 | 证据 | checkpoint 路径 | rescue |' \
        '|---|------|--------------|---------|------|---------|------|----------------|--------|' \
        '| 1 | 2026-10-15 | explore | 勘察 | done | ok | ok.md:1 | 01-explore.md | - |'
    } >> "$d/task_plan.md"
    # 激活 SESSION-LOG GATE：指针区块 + 非空 user-session-log（≥1 条 `## #N` 记录条目）
    printf '%s\n' '## 🗣️ 用户会话逐字记录' '（指针）见同目录 user-session-log.md（append-only，Rule 80.2）' >> "$d/task_plan.md"
    printf '## #1 任务需求原话（逐字）\n' > "$d/user-session-log.md"
    [ "$bl" != "-" ] && printf '%s\n' "$bl" > "$d/.session-log-baseline"
}
# a) 空锚豁免：基线 `- 0` + log 已 append 首条 → enforce 档须 PASS
sl_mk_plan "$SL11_TMP/e1" "- 0"
TASK_PLANNER_SESSION_LOG_ENFORCE=enforce bash "$CHECK" "$SL11_TMP/e1/task_plan.md" > "$SL11_TMP/e1.out" 2> "$SL11_TMP/e1.err"
RC=$?
if [ "$RC" -eq 0 ] && ! grep -qF 'baseline-drift' "$SL11_TMP/e1.err"; then
    t "SL-11a 基线空锚（- 0）+ append 首条 enforce 档 PASS（无 baseline-drift, task-v176 CR MAJOR-2 豁免）" true
else
    t "SL-11a 基线空锚（- 0）+ append 首条 enforce 档 PASS（无 baseline-drift, task-v176 CR MAJOR-2 豁免）" false
fi
# b) 删条回退保留：基线 sha 实值（首条 sha）+ 条目数 2，现存 log 仅 1 条 → enforce 档须 FAIL
sl_first_sha="$(head -n1 "$SL11_TMP/e1/user-session-log.md" | sha256sum | cut -d' ' -f1)"
# 基线条目数=1（= e1 log 现存 1 条，计数校验本应通过）→ 隔离「sha 漂移」单变量；
# 现实现（MAJOR-2 修复后）下 cur 首条 sha == 基线 sha → 无 drift → rc=0：
# 若回归到原实现（未豁免 `-` 口径混淆/误报漂移），此断言 FAIL 报警
sl_mk_plan "$SL11_TMP/e2" "$sl_first_sha 1"
TASK_PLANNER_SESSION_LOG_ENFORCE=enforce bash "$CHECK" "$SL11_TMP/e2/task_plan.md" > "$SL11_TMP/e2.out" 2> "$SL11_TMP/e2.err"
RC=$?
# 回退校验保留实证：基线条目数=2 > 现存 1 → 条目数回退（drift 单变量）→ enforce 档必 FAIL
sl_mk_plan "$SL11_TMP/e3" "$sl_first_sha 2"
TASK_PLANNER_SESSION_LOG_ENFORCE=enforce bash "$CHECK" "$SL11_TMP/e3/task_plan.md" > "$SL11_TMP/e3.out" 2> "$SL11_TMP/e3.err"
RC3=$?
if [ "$RC" -eq 0 ] && ! grep -qF 'baseline-drift' "$SL11_TMP/e2.err" \
   && [ "$RC3" -eq 1 ] && grep -qF 'baseline-drift' "$SL11_TMP/e3.err" && grep -qF '条目数回退' "$SL11_TMP/e3.err"; then
    t "SL-11b 回退校验保留（基线条目数 2→现存 1 = FAIL；基线=现存 1 = PASS, 篡改面不放开）" true
else
    t "SL-11b 回退校验保留（基线条目数 2→现存 1 = FAIL；基线=现存 1 = PASS, 篡改面不放开）" false
fi
# SL-12 [2026-10-24 task-tplrender CR-fix BLOCKER-1] 二次 init 不改写既有条目（Rule 80.2 append-only）动态实证：
#   fixture 复用 SL-11 的 mktemp 根（$SL11_TMP/plans/<task-id>，上方 trap EXIT 已覆盖清理）。
#   a) 首次 init（rc=0）→ 向 user-session-log.md append 含字面 `[DATE]`/`<task-id>`/`{{TEST_KEEP}}`
#      的假逐字条目 + 手改 task_plan.md 的 Goal 值；
#   b) 二次 init（rc=0，不因记录内 {{TEST_KEEP}} 误触残留校验 fail-closed）→ 断言
#      user-session-log.md **逐字节未变**（sha 一致）、假条目原文仍在、Goal 手改仍在。
#   Why: 渲染接线原 `for *.md` 全目录遍历会对既有文件重跑旧形态映射（`[DATE]`→日期、
#      `<task-id>`→目录名），静默改写用户逐字记录（违反 Rule 80.2）；本断言是该 BLOCKER
#      的回归护栏（渲染面收窄为「本轮新建文件」后必须持续成立）。
SL12_DIR="$SL11_TMP/plans/task-sl12"
mkdir -p "$SL12_DIR"
( cd "$SL12_DIR" && bash "$INIT" "SL12" >/dev/null 2>&1 ); SL12_RC1=$?
printf '\n## #99 用户原话（逐字）\n- 含字面 [DATE] 与 <task-id> 与 {{TEST_KEEP}} 均应逐字保留\n' >> "$SL12_DIR/user-session-log.md"
SL12_BEFORE="$(sha256sum "$SL12_DIR/user-session-log.md" | cut -d' ' -f1)"
sed -i 's/^## Goal.*/## Goal — SL12手改哨兵ZZZ/' "$SL12_DIR/task_plan.md" 2>/dev/null || true
( cd "$SL12_DIR" && bash "$INIT" "SL12" >/dev/null 2>&1 ); SL12_RC2=$?
SL12_AFTER="$(sha256sum "$SL12_DIR/user-session-log.md" | cut -d' ' -f1)"
SL12_NAME="SL-12 二次 init 不改写既有条目（user-session-log sha 不变 ∧ 假条目/Goal 手改保留 ∧ rc=0, Rule 80.2）"
if [ "$SL12_RC1" -eq 0 ] && [ "$SL12_RC2" -eq 0 ] \
   && [ "$SL12_BEFORE" = "$SL12_AFTER" ] \
   && [ "$(grep -c '含字面 \[DATE\] 与 <task-id> 与 {{TEST_KEEP}} 均应逐字保留' "$SL12_DIR/user-session-log.md")" -eq 1 ] \
   && [ "$(grep -c 'SL12手改哨兵ZZZ' "$SL12_DIR/task_plan.md")" -ge 1 ]; then
    t "$SL12_NAME" true
else
    t "$SL12_NAME" false
fi
# ── 汇总（旧位置移除，见文件末尾统一汇总）──
# ══════════════════════════════════════════════════════════════════════════════
# SL-13..SL-18 [2026-11-05 task-userlog-recall-20261105 S5]
# WHAT: Rule 80.8「决策前读取纪律」五决策点读取面机器守护 — 8 文件锚点 + 1 完整性负断言。
# WHY: 80.8 落地后，写入面(80.1-80.7)由既有 SL 守护，但「先读专档再决策」的消费面锚点
#      若被后续改动静默移除，决策纪律退化为纯文本无护栏；SL 断言扩展补齐读取面守护。
# 纪律: 纯静态 grep 断言，零 fixture；沿用既有 $ROOT/$SCRIPT_DIR 路径推导，禁硬编码绝对路径；
#      既有断言(SL-01..SL-12)一行未改（append-only）。
# ══════════════════════════════════════════════════════════════════════════════
# 路径推导（沿用既有风格；task-discipline 为 task-planner 同级兄弟目录）
DISCIPLINE_CR="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-discipline)"
DELIVERY_TPL="$ROOT/templates/delivery-summary.md"
DISPATCH_TPL="$ROOT/templates/subagent_dispatch.md"
UPSUBMIT="$SCRIPT_DIR/zcode-userpromptsubmit.sh"

# td: 带诊断输出的断言（失败时打印缺失文件/锚，不吞 stderr；复用既有 PASS/FAIL 计数）
td() { # td <name> <bash-expr-string> [diag-msg]
    local name="$1" expr="$2" diag="${3:-}"
    if bash -c "$expr" >/dev/null 2>&1; then
        PASS=$((PASS+1)); echo "[PASS] $name"
    else
        FAIL=$((FAIL+1)); echo "[FAIL] $name"
        [ -n "$diag" ] && echo "  [diag] $diag"
    fi
}

# SL-13 (item 1,2): 卫星规则卷 80.8 决策前读取纪律 + 51.3 双锚升级
td "SL-13a 卫星规则卷 含 '80.8 **决策前读取纪律' (80.8 header)" \
   "[ -f '$CRULES' ] && grep -qF '80.8 **决策前读取纪律' '$CRULES'" \
   "missing file=$CRULES OR anchor='80.8 **决策前读取纪律'"
# [2026-12-11 S88 语义锚] 原锚 `双锚升级（task-userlog-recall-20261105，Rule 80.8③）` 依赖来源任务 ID，
#   该 ID 已随 S88 出处锚清理从 51.3 正文移除；改锚现行语义形态「双锚升级（Rule 80.8③）」——
#   仍锁 51.3「需求覆盖核对须同时对照专档原话（双锚）」这条行为语义 + Rule 80.8③ 接线，判据 ≥1 不降。
td "SL-13b 卫星规则卷 含 51.3 双锚升级语义锚 (Rule 80.8③)" \
   "[ -f '$CRULES' ] && grep -qF '双锚升级（Rule 80.8③）' '$CRULES'" \
   "missing file=$CRULES OR anchor='双锚升级（Rule 80.8③）'"

# SL-14 (item 3,4,5): task-discipline 五决策点读取纪律锚
td "SL-14a task-discipline 含 '暂停前四问' (Rule 80.8① 上抛裁决前读档)" \
   "[ -f '$DISCIPLINE_CR' ] && grep -qF '暂停前四问' '$DISCIPLINE_CR'" \
   "missing file=$DISCIPLINE_CR OR anchor='暂停前四问'"
td "SL-14b task-discipline 含 '反思门**五问' (Rule 80.8② 新指令反思)" \
   "[ -f '$DISCIPLINE_CR' ] && grep -qF '反思门**五问' '$DISCIPLINE_CR'" \
   "missing file=$DISCIPLINE_CR OR anchor='反思门**五问'"
td "SL-14c task-discipline 含 '前置读档门' (Rule 80.8① 86.1 前置)" \
   "[ -f '$DISCIPLINE_CR' ] && grep -qF '前置读档门' '$DISCIPLINE_CR'" \
   "missing file=$DISCIPLINE_CR OR anchor='前置读档门'"

# SL-15 (item 6): SKILL.md G9/Rule80 索引读取纪律双锚
# [2026-11-28 FIX-2 R1 重指向（SKILL 瘦身迁移）] G9 行随 SKILL 瘦身迁至 plan-workflow-details.md。
# [2026-12-07 task-satellite-migration-20261207 收尾修复] SL-15b 由 SKILL.md 锚 `决策前读取纪律（80.8`
#   改指卫星 authority 规则卷（Rule 80.8 正文唯一权威落点，核心 SKILL.md 已无编号规则正文）；断言语义
#   =「决策前读取纪律在权威载体可查」不变，只换载体路径（原文锚 80.8 + 纪律短语双锚）。
PWD_REF="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path plan-workflow-details)"
td "SL-15a plan-workflow-details.md 含 '决策前读取已过' (G9 自查项)" \
   "[ -f '$PWD_REF' ] && grep -qF '决策前读取已过' '$PWD_REF'" \
   "missing file=$PWD_REF OR anchor='决策前读取已过'"
td "SL-15b 卫星 authority 规则卷含 '决策前读取纪律' ∧ '80.8' (Rule 80 正文接线)" \
   "[ -f '$AUTH_CR' ] && grep -qF '决策前读取纪律' '$AUTH_CR' && grep -qF '80.8' '$AUTH_CR'" \
   "missing file=$AUTH_CR OR anchor='决策前读取纪律' / '80.8'"

# SL-16 (item 7,8,9): 模板消费点/双锚列/派发双锚
td "SL-16a user-session-log.md 模板含消费点区块 (Rule 80.8 五决策点)" \
   "[ -f '$SLOG' ] && grep -qF '## 消费点（读取触发点 — Rule 80.8 五决策点）' '$SLOG'" \
   "missing file=$SLOG OR anchor='## 消费点（读取触发点 — Rule 80.8 五决策点）'"
td "SL-16b delivery-summary.md 含 '专档条目#' 列 (51.3 双锚交付面)" \
   "[ -f '$DELIVERY_TPL' ] && grep -qF '专档条目#' '$DELIVERY_TPL'" \
   "missing file=$DELIVERY_TPL OR anchor='专档条目#'"
td "SL-16c subagent_dispatch.md 含 '双锚升级（Rule 80.8④）' (派发需求锚双锚)" \
   "[ -f '$DISPATCH_TPL' ] && grep -qF '双锚升级（Rule 80.8④）' '$DISPATCH_TPL'" \
   "missing file=$DISPATCH_TPL OR anchor='双锚升级（Rule 80.8④）'"

# SL-17 (item 10): zcode-userpromptsubmit.sh 80.8 提示接线
# [task-userlog-recall-20261105 CR MINOR-1 收紧] 原断言仅 grep -qF '80.8' 特异性弱（CR 2026-11-05 建议）：
# 改为匹配 note 文案句尾关键片段「冲突以逐字原话为准（Rule 80.8②）」+ 计数 ≥3（三处 note 分支各 1）
td "SL-17 zcode-userpromptsubmit.sh 含 '冲突以逐字原话为准（Rule 80.8②）' ×≥3 (反思提示/专档对照接线)" \
   "[ -f '$UPSUBMIT' ] && [ \$(grep -cF '冲突以逐字原话为准（Rule 80.8②）' '$UPSUBMIT') -ge 3 ]" \
   "missing file=$UPSUBMIT OR anchor count<3 (expected 3 note branches)"

# SL-18 (item 11): 完整性负断言 — 卫星规则卷 '^80.[1-8] ' 计数 = 8（80.1-80.8 全在）
# 与 SL-04（80.1-80.6=6）并存不冲突：SL-04 守护既有写入面未被破坏，SL-18 守护 80.7+80.8 扩展完整性。
# 断言失败时输出实际计数，便于定位缺失子条。
_sl18_n="$(grep -cE '^80\.[1-8] ' "$CRULES" 2>/dev/null || echo 0)"
if [ "$_sl18_n" -eq 8 ]; then
    PASS=$((PASS+1)); echo "[PASS] SL-18 卫星规则卷 '^80.[1-8] ' = 8 (80.1-80.8 完整性, 写入面未被破坏)"
else
    FAIL=$((FAIL+1)); echo "[FAIL] SL-18 卫星规则卷 '^80.[1-8] ' = 8 (got=$_sl18_n)"
    echo "  [diag] expected 8 lines matching '^80.[1-8] ' in $CRULES; got=$_sl18_n"
    grep -nE '^80\.[1-8] ' "$CRULES" 2>/dev/null | sed 's/^/  [diag] present: /' || true
fi

# ══════════════════════════════════════════════════════════════════════════════
# SL-19a..SL-19f [2026-11-05 task-finalrecall-20261105 S5]
# WHAT: Rule 84.14「收尾回读梳理与迭代」六载体落点机器守护（静态锚断言）。
# WHY: 84.14 落地后，若六载体锚被后续改动静默移除，收尾回读梳理迭代门退化为无护栏；
#      SL-19 系列补齐定义/流程/模板/纪律面守护，防回归。
# 纪律: 纯静态 grep 断言，零 fixture；沿用既有 $ROOT 路径推导，禁硬编码绝对路径；
#      既有断言(SL-01..SL-18)一行未改（append-only）。
# ══════════════════════════════════════════════════════════════════════════════
VG_CRULES="$ROOT/../verification-gate/references/critical-rules-verification.md"
TODO_SYNC="$ROOT/references/todo-sync.md"

# SL-19a: verification-gate 84.14 定义锚 + 收敛出口
td "SL-19a verification-gate 含 '84.14 **收尾回读梳理与迭代' 且含 '收敛出口' (84.14 定义锚)" \
   "[ -f '$VG_CRULES' ] && grep -qF '84.14 **收尾回读梳理与迭代' '$VG_CRULES' && grep -qF '收敛出口' '$VG_CRULES'" \
   "missing file=$VG_CRULES OR anchor='84.14 **收尾回读梳理与迭代' / '收敛出口'"

# SL-19b: task-planner SKILL.md 收尾回读梳理接线
# [2026-12-07 task-satellite-migration-20261207 收尾修复] 原锚=SKILL.md `全文档收尾回读梳理（Rule 84.14`；
#   核心 SKILL.md 已无编号规则正文 → 改指卫星 verification-gate 规则卷（84.14 正文唯一权威落点），
#   保留「全文档收尾回读梳理」语义锚（断言语义不变，只换载体）。
td "SL-19b 卫星 verification-gate 卷含 '全文档收尾回读梳理' (84.14 收尾回读流程接线)" \
   "[ -f '$VG_CRULES' ] && grep -qF '全文档收尾回读梳理' '$VG_CRULES'" \
   "missing file=$VG_CRULES OR anchor='全文档收尾回读梳理'"

# SL-19c: task_plan.md 模板含「收尾回读梳理记录」≥2（checkbox+区块标题）
_sl19c_n="$(printf '%s\n' "$_TPL_SRC" | grep -c '收尾回读梳理记录' 2>/dev/null || echo 0)"
if [ "$_sl19c_n" -ge 2 ]; then
    PASS=$((PASS+1)); echo "[PASS] SL-19c task_plan.md 模板含 '收尾回读梳理记录' ≥2 (got=$_sl19c_n, checkbox+区块标题)"
else
    FAIL=$((FAIL+1)); echo "[FAIL] SL-19c task_plan.md 模板含 '收尾回读梳理记录' ≥2 (got=$_sl19c_n)"
    echo "  [diag] expected count>=2 in stub+parts of $TPL (checkbox+区块标题)"
    printf '%s\n' "$_TPL_SRC" | grep -n '收尾回读梳理记录' 2>/dev/null | sed 's/^/  [diag] present: /' || true
fi

# SL-19d: delivery-summary.md 模板含回读梳理结论
td "SL-19d delivery-summary.md 含 '回读梳理结论（Rule 84.14）' (交付面回读结论)" \
   "[ -f '$DELIVERY_TPL' ] && grep -qF '回读梳理结论（Rule 84.14）' '$DELIVERY_TPL'" \
   "missing file=$DELIVERY_TPL OR anchor='回读梳理结论（Rule 84.14）'"

# SL-19e: user-session-log.md 模板含 ⑥ 收尾回读
td "SL-19e user-session-log.md 含 '⑥ 收尾回读' (消费点触发)" \
   "[ -f '$SLOG' ] && grep -qF '⑥ 收尾回读' '$SLOG'" \
   "missing file=$SLOG OR anchor='⑥ 收尾回读'"

# SL-19f: todo-sync.md 含 S4 前置引用短语
# [task-finalrecall-20261105 CR MINOR-1 收紧] 原断言仅 grep -qF '84.14' 特异性弱（CR 2026-11-05 建议）：
# 收紧为 S4 行前置短语「前置=Rule 84.14 收尾回读梳理迭代已完成」
td "SL-19f todo-sync.md 含 '前置=Rule 84.14 收尾回读梳理迭代已完成' (终态同步前置收尾回读纪律)" \
   "[ -f '$TODO_SYNC' ] && grep -qF '前置=Rule 84.14 收尾回读梳理迭代已完成' '$TODO_SYNC'" \
   "missing file=$TODO_SYNC OR anchor='前置=Rule 84.14 收尾回读梳理迭代已完成'"

# ── 汇总（Total/exit 语义对齐 selftest-knowledge-brief.sh）──
TOTAL=$((PASS + FAIL))
echo "Total: $TOTAL  PASS=$PASS  FAIL=$FAIL"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
