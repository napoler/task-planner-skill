#!/usr/bin/env bash
# selftest-authority-inversion.sh — Rule 80.14 权威倒置封堵机制守护（task-authority-inversion-gate-20261206 / S4）
# WHAT: AI-CLAUSE 静态锚（条款双锚/门脚本/env 档位/终验接线/零新 config 键）+ AI-BEHAV 行为回放
#       （负控制 rc=3、补审计正控制 rc=0、warn 带报告 rc=0、off 静默、无 uslog / 无交付面 SKIP）。
# WHY:  条款与门可被后续改动静默删除或削弱；静态锚防移除，fixture 正负控制防「门恒 PASS/恒 FAIL」空转，
#       证明事故形态（uslog #1）确实被拒锁且唯一合法出口（supersede/revoke 审计）确实放行。
# 判定式唯一权威: docs/superpowers/specs/2026-12-06-authority-inversion-gate-design.md §5。
# 纪律: 只读被测脚本，fixture 全部 mktemp 建于 /tmp 并 trap 清理；不写 config.json / git / 部署位。
set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
# [2026-12-12 task-skill-fix-audit-20261212] 现象：AI-CLAUSE-01/02 恒 FAIL（protocol.md 缺 80.14）。
#   根因：Rule 80.14 正文按域迁入 references/critical-rules-authority.md:43，断言仍指 protocol.md。
#   修法：静态锚目标改为 satellite 规则卷（路径经 ROOT 解析，仓内/部署位同构）。
CR_AUTH="$ROOT/skills/authority-ledger/references/critical-rules-authority.md"
GATE="$SCRIPT_DIR/check-authority-inversion.sh"
CC_MAIN="$CORE_SCRIPTS/lib/cc-main-gates.sh"
CONFIG="$ROOT/skills/task-planner/config.json"

PASS=0
FAIL=0
ok()  { PASS=$((PASS + 1)); printf 'PASS %s\n' "$1"; }
bad() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$1"; }
has_text() { # has_text <haystack> <needle> — 字面包含，避免正则元字符误判
    case "$1" in *"$2"*) return 0 ;; *) return 1 ;; esac
}
chk_file_has() { # chk_file_has <name> <file> <literal>
    if [ -f "$2" ] && grep -qF -- "$3" "$2"; then ok "$1"; else bad "$1 ($2 缺: $3)"; fi
}

# ── AI-CLAUSE 静态锚组 ──────────────────────────────────────────────────────
chk_file_has "AI-CLAUSE-01 条款 80.14 在位" "$CR_AUTH" '80.14 **权威倒置封堵'
chk_file_has "AI-CLAUSE-02 意图转译不豁免锚在位" "$CR_AUTH" '意图转译不豁免'
if [ -f "$GATE" ]; then ok "AI-CLAUSE-03 门脚本存在"; else bad "AI-CLAUSE-03 门脚本存在"; fi
chk_file_has "AI-CLAUSE-04 门 env 档位锚" "$GATE" 'TASK_PLANNER_AUTHORITY_INVERSION_ENFORCE'
chk_file_has "AI-CLAUSE-05 check-complete 链接线锚" "$CC_MAIN" 'AUTHORITY-INVERSION GATE'
# 零新 config 键：档位只走 env/CLI，config.json 不得出现本门专属键（DD-20 先例）
if [ -f "$CONFIG" ] && ! grep -qE 'authority_inversion|AUTHORITY_INVERSION' "$CONFIG"; then
    ok "AI-CLAUSE-06 零新 config 键（env-only）"
else
    bad "AI-CLAUSE-06 零新 config 键（env-only）"
fi

# ── AI-BEHAV 行为组（mktemp fixture + trap） ─────────────────────────────────
ROOT_TMP="$(mktemp -d /tmp/auth-inversion-selftest.XXXXXX)"
trap 'rm -rf "$ROOT_TMP"' EXIT

# 事故形态 fixture：uslog 铆钉条目（#1）+ findings 取代宣告（机制语境词不出现，非引用行）。
mk_fixture() { # mk_fixture <case-name> <uslog:0|1> <surface:0|1> <audit:0|1>
    local d="$ROOT_TMP/plans/$1"
    mkdir -p "$d"
    if [ "$2" = 1 ]; then
        {
            printf '## #1 | 2026-12-06 | 用户消息（本会话首条）\n'
            printf '> 用户明确确定下达的铆钉硬性格式：每句必须说到：，禁止改动，这是硬格式。\n'
        } > "$d/user-session-log.md"
    fi
    if [ "$3" = 1 ]; then
        printf '| F1 | 关键真源：现行 guide §3.3 取代了用户「每句必须说到：」硬格式，以现行真源为准（你的意图现已满足）。 |\n' > "$d/findings.md"
    fi
    if [ "$4" = 1 ]; then
        # [2026-12-06 CR I-1/R2 修正] 正控制审计由真 authorityctl 沙箱产出（原手造混合行属假绿，
        # 掩盖 C-1 合法出口不可达）。沙箱 root=$ROOT_TMP（plans/pos + authority/ 同根）→
        # add ×2（双引文，防去重拒）→ supersede --old --new → 真实 action=supersede 审计行 +
        # 分片条目 source.file=plans/pos/user-session-log.md。门走默认对账路径（不传 --authority，
        # 覆盖 R2-W1）。
        local sb ctl q1 q2 old_id new_id
        sb="$ROOT_TMP"
        mkdir -p "$sb/plans/$1" "$sb/authority"
        [ "$d/user-session-log.md" -ef "$sb/plans/$1/user-session-log.md" ] || cp "$d/user-session-log.md" "$sb/plans/$1/user-session-log.md"  # [CR R3-N1] 同源文件跳过 cp 免噪声
        ctl="$ROOT/skills/authority-ledger/scripts/authorityctl.py"
        q1="用户明确确定下达的铆钉硬性格式：每句必须说到：，禁止改动，这是硬格式。"
        q2="禁止单句拆行绕过铆钉格式约定。"
        printf '%s\n' "> $q2" >> "$sb/plans/$1/user-session-log.md"
        python3 "$ctl" add --root "$sb" --topic forbidden --quote "$q1" \
            --source-file "plans/$1/user-session-log.md" --confirm-user >/dev/null 2>&1
        python3 "$ctl" add --root "$sb" --topic forbidden --quote "$q2" \
            --source-file "plans/$1/user-session-log.md" --confirm-user >/dev/null 2>&1
        old_id="$(grep -oE 'AUTH-[0-9]{8}-[0-9]{3}' "$sb/authority/auth-forbidden.jsonl" | head -1)"
        new_id="$(grep -oE 'AUTH-[0-9]{8}-[0-9]{3}' "$sb/authority/auth-forbidden.jsonl" | tail -1)"
        if [ -n "$old_id" ] && [ -n "$new_id" ] && [ "$old_id" != "$new_id" ]; then
            python3 "$ctl" supersede --root "$sb" --old "$old_id" --new "$new_id" --confirm-user >/dev/null 2>&1
        fi
    fi
}

run_gate() { # run_gate <case-name> <gate-args...> — 结果放 OUT/RC
    local d="$ROOT_TMP/plans/$1"; shift
    OUT="$(bash "$GATE" --plan-dir "$d" "$@" 2>&1)"
    RC=$?
}

mk_fixture neg 1 1 0
touch "$ROOT_TMP/neg-audit.jsonl"
run_gate neg --tier enforce --authority "$ROOT_TMP/neg-audit.jsonl"
if [ "$RC" -eq 3 ] && has_text "$OUT" '[auth-inversion] FAIL' && has_text "$OUT" '唯一合法出口' && has_text "$OUT" '无对应 supersede/revoke 审计'; then
    ok "AI-BEHAV-01 负控制（fixture 无审计，enforce rc=3 四行报告）"
else
    bad "AI-BEHAV-01 负控制（rc=$RC, out=$OUT）"
fi

# 默认档必须是 enforce（CLI 省略 --tier 仍拒锁，防默认档被静默降级为 warn）。
run_gate neg --authority "$ROOT_TMP/neg-audit.jsonl"
if [ "$RC" -eq 3 ]; then ok "AI-BEHAV-02 默认档=enforce（省略 --tier rc=3）"; else bad "AI-BEHAV-02 默认档=enforce（rc=$RC）"; fi

mk_fixture pos 1 1 1
run_gate pos --tier enforce
if [ "$RC" -eq 0 ] && has_text "$OUT" '对账放行'; then
    ok "AI-BEHAV-03 正控制（默认对账路径+真 authorityctl supersede 链，rc=0 放行）"
else
    bad "AI-BEHAV-03 正控制（rc=$RC, out=$OUT）"
fi

run_gate neg --tier warn --authority "$ROOT_TMP/neg-audit.jsonl"
if [ "$RC" -eq 0 ] && has_text "$OUT" 'warn 档不阻断' && has_text "$OUT" '⚠'; then
    ok "AI-BEHAV-04 warn 档 rc=0 带报告"
else
    bad "AI-BEHAV-04 warn 档（rc=$RC, out=$OUT）"
fi

run_gate neg --tier off
if [ "$RC" -eq 0 ] && [ -z "$OUT" ]; then
    ok "AI-BEHAV-05 off 档 rc=0 静默 SKIP"
else
    bad "AI-BEHAV-05 off 档（rc=$RC, out=$OUT）"
fi

mk_fixture nouslog 0 1 0
run_gate nouslog --tier enforce
if [ "$RC" -eq 0 ] && has_text "$OUT" 'SKIP'; then
    ok "AI-BEHAV-06 无 uslog → SKIP rc=0"
else
    bad "AI-BEHAV-06 无 uslog（rc=$RC, out=$OUT）"
fi

mk_fixture nosurface 1 0 0
run_gate nosurface --tier enforce
if [ "$RC" -eq 0 ] && has_text "$OUT" 'SKIP'; then
    ok "AI-BEHAV-07 交付面全缺 → SKIP rc=0"
else
    bad "AI-BEHAV-07 交付面全缺（rc=$RC, out=$OUT）"
fi

# [2026-12-06 CR R3-W2/D3] v3 回归断言：他任务 revoke + 本计划仅 add 不得放行（固化 CR Round3
# 独立探针——防退回 v2「全局存在性放行」逻辑后旧断言仍全绿）。
XSUM=$(mktemp -d); mkdir -p "$XSUM/plans/t1" "$XSUM/authority"
printf '## #1 | 用户\n> 每句必须固定开头。禁止更改。\n' > "$XSUM/plans/t1/user-session-log.md"
printf '| F1 | 指南取代了该要求，不再是必须，意图已满足。 |\n' > "$XSUM/plans/t1/findings.md"
printf '{"id":"AUTH-20261201-999","kind":"explicit","topic":"forbidden","quote":"x","source":{"file":"plans/other-task/user-session-log.md"}}\n' > "$XSUM/authority/auth-forbidden.jsonl"
printf '{"ts":"2026-12-06T00:00:00Z","action":"revoke","id":"AUTH-20261201-999","confirm_user":true}\n' > "$XSUM/authority/.authority-log.jsonl"
OUT="$(bash "$GATE" --plan-dir "$XSUM/plans/t1" --tier enforce 2>&1)"; RC=$?
rm -rf "$XSUM"
if [ "$RC" -eq 3 ]; then
    ok "AI-BEHAV-08 他任务 revoke 不得放行本计划（v3 链式对账回归锚）"
else
    bad "AI-BEHAV-08 他任务 revoke 越权放行（rc=$RC）"
fi

# [2026-12-06 S8 修正] 末行追加 PASS=/FAIL= 机器 token：run-selftests.sh:132 只解析大写
# PASS=N/FAIL=N 计数（小写 "pass/fail" 文案不识别 → 零断言假绿被 ASSERTION-GUARD 拒），人读文案保留。
printf 'summary: %s pass / %s fail (PASS=%s FAIL=%s)\n' "$PASS" "$FAIL" "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
[ "$FAIL" -eq 0 ]
