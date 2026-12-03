# cc-final-gates.sh — check-complete.sh 抽出的 LOCKED-DECISION / BUILTIN-STEP / S25 收尾降级+豁免汇总段
# What: 被 check-complete.sh source，承载原 2825-3000 行机械搬移代码；Why: 按功能拆文件降低单文件体积，命令行用法不变（brief 条15）
# ─── [LOCKED-DECISION-GATE] Rule 122.5 既定项终验对账 ─────────────────────────
# [2026-12-01 task-canon-lock-option-legality-20261201]
# What: 计划存在既定项台账（plan-state invariants state=locked/overridden）时，终验必跑
#       planctl locked-check --final（封存哈希 + 每条锚点 + 无未授权改写）。
# Why: 用户裁决「执行全程都可能出现投毒」——建议门之外，交付前必须对账既定项；无台账=存量兼容 SKIP。
if [ -f "${PLAN_DIR_GUESS:-}/plan-state.json" ] && [ -f "$SKILL_ROOT/scripts/planctl.py" ]; then
    _ld_out="$(python3 "$SKILL_ROOT/scripts/planctl.py" locked-check --plan-dir "$PLAN_DIR_GUESS" --final 2>&1)"; _ld_rc=$?
    if [ "$_ld_rc" -ne 0 ]; then
        printf '[LOCKED-DECISION-GATE] FAILED: %s\n' "$_ld_out" >&2
        printf '[LOCKED-DECISION-GATE] 修法：按 Rule 122.7 取用户逐字原话后 planctl locked-override 重封存；禁代理自行改写既定项\n' >&2
        exit 1
    fi
    printf '[LOCKED-DECISION-GATE] %s\n' "$(printf '%s' "$_ld_out" | tail -n1)" >&2
    # [critic W-2] 台账缺失但有规范 must 项时给出 WARN（不阻断，存量兼容）；提示应锁定既定项。
    _ld_must_cnt="$(grep -c '"disposition": "must"' "$PLAN_DIR_GUESS/plan-state.json" 2>/dev/null || true)"
    _ld_must_cnt="${_ld_must_cnt:-0}"
    if printf '%s' "$_ld_out" | grep -q 'LOCKED CHECK SKIP' \
       && [ "$_ld_must_cnt" -gt 0 ]; then
        printf '[LOCKED-DECISION-GATE] WARN: 存在 spec_baseline must 但无既定项台账（建议 planctl locked-add 锁定关键设定）\n' >&2
    fi
fi

# ─── [BUILTIN-STEP-GATE] 内置必选步骤终验拒绝（B1-B19+回顾）────────────────────
# [2026-12-02 task-todo-plan-integration] What: 计划存在内置步骤(S0)时，终验前必须跑 sync-todos.sh --check final。
# [2026-12-02 task-tpi-p0-fixes] 有 plan-state 但无 S0/builtin_steps → rc=1 拒绝（不再 SKIP）；仅无 plan-state 时可跳过。
_bs_state_tail="${PLAN_DIR_GUESS:-}/plan-state.json"
if [ "${TASK_PLANNER_BUILTIN_ENFORCE:-}" = "off" ]; then
    printf '[BUILTIN-STEP-GATE] SKIP (TASK_PLANNER_BUILTIN_ENFORCE=off，须在交付报告披露)\n' >&2
elif [ ! -f "$_bs_state_tail" ]; then
    printf '[BUILTIN-STEP-GATE] SKIP (无 plan-state.json)\n' >&2
elif ! grep -q '"id":"S0"\|"id": "S0"' "$_bs_state_tail" 2>/dev/null; then
    printf '[BUILTIN-STEP-GATE] FAILED (plan-state 存在但缺少 section=builtin_steps/S0；拒绝完成，请重建计划注入内置步骤)\n' >&2
    exit 1
else
    _bs_out="$(bash "$SKILL_ROOT/scripts/sync-todos.sh" --check final "$PLAN_DIR_GUESS" 2>&1)"; _bs_rc=$?
    if [ "$_bs_rc" -ne 0 ]; then
        printf '[BUILTIN-STEP-GATE] FAILED: %s\n' "$_bs_out" >&2
        printf '[BUILTIN-STEP-GATE] 修法：补齐缺失内置步骤证据后重跑 check-complete；命令见 sync-todos --json 的 command 字段\n' >&2
        exit 1
    fi
    printf '[BUILTIN-STEP-GATE] %s\n' "$(printf '%s' "$_bs_out" | tail -n1)" >&2
fi

# ─── [2026-12-03 S25/C-3+C-4] 收尾降级可见化 + 豁免汇总（主出口前）───────────────
# [2026-12-03 S25/C-3] What: 修复缺陷6：收尾对门缺失/降级静默放行；check-gate-degraded 此前零调用方。
# Why:  门链是否真跑过必须与「通过」可区分（P-07），跳过/降级/放行的授权状态必须在终验出口可见可审计；
#       本块放在最终 exit 之前，rc=1 先留汇总再 FAIL，保证失败路径同样有账本可查；rc=2 仅 WARN 放行。
# [2026-12-03 S39] What: BASH_SOURCE 在 source 语境下指向 lib/ 自身；Why: 判定器脚本位于 scripts/（lib 的父目录），/.. 保持与原位等效的 _CC_SCRIPT_DIR 解析。
_CC_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." 2>/dev/null && pwd)"
_CC_PLAN_OUT="${PLAN_DIR_GUESS:-}"
_cc_gd_rc=0
if [ -n "$_CC_PLAN_OUT" ] && [ -d "$_CC_PLAN_OUT" ]; then
    # C-4: 降级可见化判定器接入（stdout 为判定输出，原样中继到 stderr；不得 2>/dev/null 吞掉）
    if [ -f "$_CC_SCRIPT_DIR/check-gate-degraded.sh" ]; then
        _cc_gd_out="$(bash "$_CC_SCRIPT_DIR/check-gate-degraded.sh" "$_CC_PLAN_OUT" 2>&1)"; _cc_gd_rc=$?
        [ -n "$_cc_gd_out" ] && printf '%s\n' "$_cc_gd_out" >&2
        case "$_cc_gd_rc" in
            0|1) : ;;
            2) printf '[gate-degraded] WARN 输入异常 rc=2（放行；门链未获可见化判定）\n' >&2 ;;
            *) printf '[gate-degraded] WARN 未知 rc=%s（放行；门链未获可见化判定）\n' "$_cc_gd_rc" >&2 ;;
        esac
    else
        printf '[gate-degraded] WARN 判定器脚本缺失，降级可见化检查跳过: %s\n' "$_CC_SCRIPT_DIR/check-gate-degraded.sh" >&2
    fi
    # [2026-12-03 S34/P5-7] What: 修复缺陷7：档位可自己降（standard 改 mini 即可少过检查且收尾不复核）
    #   在 S25 降级门旁接入 check-tier-consistency.sh <plan_dir>：rc=1 → 终验 FAIL；
    #   rc=2 / 判定器缺失 → WARN 放行（口径同 S25），判定输出原样中继 stderr 不吞错。
    # Why: check-tier-consistency.sh 已接在 attest-plan.sh 上锁处，但改完档位不重锁仍可声明完成；
    #   把同一判定器接到 outcome=COMPLETE 的必经出口，使「降档少过检查」无法绕开复核，
    #   rc=2 是无判定面的输入异常，按既有 fail-open 口径放行但必须可见。
    _cc_tier_failed=0
    if [ -f "$_CC_SCRIPT_DIR/check-tier-consistency.sh" ]; then
        _cc_tc_out="$(bash "$_CC_SCRIPT_DIR/check-tier-consistency.sh" "$_CC_PLAN_OUT" 2>&1)"; _cc_tc_rc=$?
        [ -n "$_cc_tc_out" ] && printf '%s\n' "$_cc_tc_out" >&2
        case "$_cc_tc_rc" in
            0) : ;;
            1) _cc_tier_failed=1 ;;
            2) printf '[tier-consistency] WARN 输入异常 rc=2（放行；档位未获复核）\n' >&2 ;;
            *) printf '[tier-consistency] WARN 未知 rc=%s（放行；档位未获复核）\n' "$_cc_tc_rc" >&2 ;;
        esac
    else
        printf '[tier-consistency] WARN 判定器脚本缺失，档位复核跳过: %s\n' "$_CC_SCRIPT_DIR/check-tier-consistency.sh" >&2
    fi
    # [2026-12-03 S35/条8] What: 修复缺陷8：验证通过是自报的（vc-pass 只改状态不执行命令）
    #   终验逐条复核 status=pass 的 VC：带 --run 凭证（at/sha256/rc=0）→ PASS；
    #   不带凭证 → 一行 WARN「pass 无实跑凭证（建议 vc-pass --run）」，不 FAIL（兼容存量自报 pass）。
    # Why: 只看 status 无法区分「真跑过」与「自报通过」；凭证复核挂在 outcome=COMPLETE 必经出口、
    #   S34 档位复核旁，使跳过实跑在收尾审计面可见可审计；解析失败显式 WARN，不静默放行。
    _cc_vc_state="${_CC_PLAN_OUT}/plan-state.json"
    if [ -f "$_cc_vc_state" ]; then
        _cc_vc_review="$(python3 - "$_cc_vc_state" <<'PYEOF'
import json
import re
import sys

try:
    with open(sys.argv[1], encoding="utf-8") as fh:
        doc = json.load(fh)
except (OSError, ValueError) as exc:
    print(f"[vc-verified] WARN plan-state.json 不可解析，VC 实跑凭证未获复核: {exc}")
    raise SystemExit(0)

for v in doc.get("vcs") or []:
    if not isinstance(v, dict) or v.get("status") != "pass":
        continue
    vid = v.get("id", "?")
    verified = v.get("verified")
    has_receipt = (
        isinstance(verified, dict)
        and isinstance(verified.get("at"), str) and verified["at"] != ""
        and isinstance(verified.get("sha256"), str)
        and re.fullmatch(r"[0-9a-f]{64}", verified["sha256"]) is not None
        and isinstance(verified.get("rc"), int) and not isinstance(verified["rc"], bool)
        and verified["rc"] == 0
    )
    if has_receipt:
        print(f"[vc-verified] PASS VC {vid}: 实跑凭证 at={verified['at']} sha256={verified['sha256']}")
    else:
        print(f"[vc-verified] WARN VC {vid}: pass 无实跑凭证（建议 vc-pass --run）")
PYEOF
)"
        [ -n "$_cc_vc_review" ] && printf '%s\n' "$_cc_vc_review" >&2
    fi
    # [2026-12-03 S26/C-4] What: 三态裁决门接入终验审计段——verification.md 存在真实 outcome 时跑
    #       check-verdict.sh；rc=1（BLOCKED 未 confirmed:true 等实质失败）→ 终验 FAIL，rc=2 → WARN 放行。
    # Why:  check-verdict 此前零调用方，三态/BLOCKED 确认契约只由独立 selftest 守护，
    #       verification.md 可写成 BLOCKED 未确认仍被 check-complete 报 COMPLETE；挂在 S25 审计段
    #       （最终 exit 前、豁免汇总旁）使「裁决记录未过门」无法绕过，失败路径同样先留汇总账本。
    #       存量兼容：verification.md 缺失或只有模板 outcome 行 → 显式 SKIP/WARN 留痕（不静默放行）；
    #       不复制门内解析器，按门自身 rc1 输出文案区分「无 outcome」与实质裁决失败。
    _cc_vf="${_CC_PLAN_OUT}/verification.md"
    _cc_verdict_failed=0
    if [ -f "$_CC_SCRIPT_DIR/check-verdict.sh" ]; then
        _cc_v_out="$(bash "$_CC_SCRIPT_DIR/check-verdict.sh" "$_cc_vf" 2>&1)"; _cc_v_rc=$?
        [ -n "$_cc_v_out" ] && printf '%s\n' "$_cc_v_out" >&2
        case "$_cc_v_rc" in
            0) : ;;
            1)
                case "$_cc_v_out" in
                    *'rc1: no outcome')
                        printf '[verdict] SKIP 无三态裁决面（verification.md 无真实 outcome 行；存量兼容，本轮未获裁决判定）\n' >&2
                        ;;
                    *)
                        printf '[verdict] ✗ 终验 FAIL: verification.md 三态/确认门未通过（BLOCKED 须 confirmed:true）\n' >&2
                        _cc_verdict_failed=1
                        ;;
                esac
                ;;
            2) printf '[verdict] WARN 输入异常 rc=2（verification.md 缺失/不可读，放行；裁决记录未获判定）\n' >&2 ;;
            *) printf '[verdict] WARN 未知 rc=%s（放行；裁决记录未获判定）\n' "$_cc_v_rc" >&2 ;;
        esac
    else
        printf '[verdict] WARN 判定器脚本缺失，三态裁决校验跳过: %s\n' "$_CC_SCRIPT_DIR/check-verdict.sh" >&2
    fi
    # C-3: 豁免账本汇总（含逐条清单）输出到 stderr；未授权项 > 0 追加 WARN
    if [ -f "$_CC_WAIVER_LIB" ]; then
        _cc_waiver_out="$(bash "$_CC_WAIVER_LIB" summary --plan-dir "$_CC_PLAN_OUT" 2>&1)"
        [ -n "$_cc_waiver_out" ] && printf '%s\n' "$_cc_waiver_out" >&2
        if printf '%s\n' "$_cc_waiver_out" | grep -q '（未授权 [1-9]'; then
            printf '[waiver] WARN 存在未授权豁免\n' >&2
        fi
    fi
else
    printf '[waiver] WARN 计划目录不可解析，跳过豁免汇总与降级可见化检查\n' >&2
    # [2026-12-03 S34/P5-7] What: 计划目录不可解析时档位门无判定面，显式 WARN（同 rc=2 口径）。
    # Why: 缺目录与「档位已复核」在审计面上必须可区分，禁静默放行。
    printf '[tier-consistency] WARN 计划目录不可解析，档位复核跳过\n' >&2
fi
if [ "$_cc_gd_rc" -eq 1 ] || [ "${_cc_verdict_failed:-0}" -eq 1 ] || [ "${_cc_tier_failed:-0}" -eq 1 ]; then
    [ "$_cc_gd_rc" -eq 1 ] && printf '[gate-degraded] ✗ 终验 FAIL: 门链存在降级/未跑（详见上方逐条，P-07）\n' >&2
    # [2026-12-03 S26/C-4] verdict rc=1 已在上方案例分支逐条曝光，此处合并出口，保证汇总早于 FAIL。
    # [2026-12-03 S34/P5-7] tier rc=1 的输出已中继 stderr，此处给终验 FAIL 汇总行。
    [ "${_cc_tier_failed:-0}" -eq 1 ] && printf '[tier-consistency] ✗ 终验 FAIL: 档位与体量错配（详见上方逐条）\n' >&2
    exit 1
fi

exit $python_rc
