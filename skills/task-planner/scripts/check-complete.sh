#!/bin/bash
# check-complete.sh — 终验完成度校验: 解析 task_plan.md 全部 Phase 的 - [x] 进度并在「全 complete」判定前
# 依次跑各门控(头注四要素范式对齐 Rule 45.3 / task-v115 线C 注释补强; 原头部无脚本名范式第一行, 此处补齐)
# 用途: 判定所有 Phase 是否 complete; 供 Stop hook 调用汇报任务完成状态 (Rule 18.6/19.5/23.6/31.5/25.4)
# 输入: $1=plan 文件路径(默认 task_plan.md, 相对/绝对均可); 读取同目录 findings.md/progress.md
#      (3-File Gate)、config.json 各门档位键(vc_gate_enforce/error_loop_enforce/fmea_enforce/delegation_rate_floor);
#      依赖外部命令: python3(段解析主体)/ jq(档位解析, 缺失时按各门 fail-open 语义回退)
# 输出: exit 0=全 complete 且各门放行(或全门 fail-open 通过); exit 1=门控失败或进度未完成;
#      exit 2=用户门账本权威源解析失败(环境错误); 用户门未决 blocking 项按 exit 1 拒锁
#      stdout 输出 [plan] 行; 全 complete 时透传 [plan-deferred-delegation-check] plan_dir= 行供 shell 层委派率终验
# 依赖: 同目录 check-rescue-chain.sh / check-delegation.sh / check-plan-dispatch.sh(缺失各自行 fail-open)
#       + git-baseline.sh(GIT-BASELINE GATE, 缺失 SKIP 放行) + templates/progress.md(3-File Gate stub 判定对照)
# 支持 single-block 与 multi-block 链式任务 (chain_mode: linked / fan-out)
# 门控失败时 exit 1 (Batch Report Rule 18.6 / Aggregator Rule 23.6 / 3-File Gate Rule 19.5 / Learning Gate Rule 31.5)
# Used by Stop hook to report task completion status

PLAN_ARG="${1:-}"
PLAN_FILE="${PLAN_ARG:-task_plan.md}"
# [2026-12-03 S24/C-2] What: 从 BASH_SOURCE 定位 lib/waiver-log.sh 供各放行分支留痕；Why: 门可从任意 cwd 调用，账本库路径不能依赖 cwd（S21/S22/S23 既有口径），仅定位不参与判定。
_CC_WAIVER_LIB="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)/lib/waiver-log.sh"

CC_LIB="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
. "$CC_LIB/cc-hook-gates.sh"

. "$CC_LIB/cc-scope-porcelain.sh"

# 仅当 plan 文件存在时跑预检(无 plan 场景由上方 early-exit 处理,此处不影响)
. "$CC_LIB/cc-main-gates.sh"
# [2026-11-27 task-boundary-advance-20261127 Rule 119] STAGE-ADVANCE GATE — 两段式推进机器门
# [stage-advance] marker: selftest mutation 依赖此标记行（删本行→TC-02夹具翻FAIL，证明门有效）
# What: 两段式声明计划在阶段1合并后，必须创建 -rc 阶段2计划或登记 N/A 豁免，才可终验 complete。
# Why:  防止“合并即结束”导致根因深挖阶段静默丢失（Comet continuation-and-checkpoints 蒸馏）。
# Trigger (ALL AND): 两段式声明(plan-state tags 含 rootcause-followup:* 或 findings 含 [rootcause-followup:PASS])
#   AND isolation.merge_back 含 merged( AND plans/<task-id>-rc 不存在 AND 无 N/A 豁免
# Tier: mini 豁免照抄 rootcause evidence-anchor 门同款（PLAN_TIER_MINI==1 → SKIPPED）。
if [ "$VC_GATE_TIER" != "off" ] && [ "${PLAN_TIER_MINI:-0}" != 1 ] && [ -n "${PLAN_DIR_GUESS:-}" ]; then
    _sa_task_id="$(basename "$PLAN_DIR_GUESS")"
    _sa_plans_root="$(cd "$PLAN_DIR_GUESS/.." && pwd 2>/dev/null)" || _sa_plans_root=""
    _sa_state="$PLAN_DIR_GUESS/plan-state.json"
    _sa_findings="$PLAN_DIR_GUESS/findings.md"
    _sa_two_stage=0
    _sa_has_na=0
    _sa_merge_back=""
    # 两段式声明检测（spec: tags 含 rootcause-followup:* 或 findings 含 [rootcause-followup:PASS]）
    if [ -f "$_sa_state" ]; then
        if grep -qF 'rootcause-followup:' "$_sa_state" 2>/dev/null; then
            _sa_two_stage=1
        fi
        if grep -qF '[rootcause-followup:N/A]' "$_sa_state" 2>/dev/null; then
            _sa_has_na=1
        fi
        # 读取 isolation.merge_back（轻量 python3，避免 jq 依赖）
        if command -v python3 >/dev/null 2>&1; then
            _sa_merge_back="$(python3 - "$_sa_state" <<'PYSA'
import json, sys
try:
    d=json.load(open(sys.argv[1], encoding='utf-8'))
except Exception:
    print('')
    raise SystemExit(0)
iso=d.get('isolation') or {}
if not isinstance(iso, dict):
    iso={}
v=iso.get('merge_back','')
print('' if v is None else str(v))
PYSA
)" || _sa_merge_back=""
        else
            _sa_merge_back="$(grep -o '"merge_back"[[:space:]]*:[[:space:]]*"[^"]*"' "$_sa_state" 2>/dev/null | head -1 | sed 's/.*"merge_back"[[:space:]]*:[[:space:]]*"//; s/"$//')"
        fi
    fi
    if [ -f "$_sa_findings" ]; then
        if grep -qF '[rootcause-followup:PASS]' "$_sa_findings" 2>/dev/null; then
            _sa_two_stage=1
        fi
        if grep -qF '[rootcause-followup:N/A]' "$_sa_findings" 2>/dev/null; then
            _sa_has_na=1
        fi
    fi
    # 判定: 两段式声明 AND merged AND 无 -rc 计划 AND 无 N/A 豁免 → fail-closed
    if [ "$_sa_two_stage" -eq 1 ] && printf '%s' "$_sa_merge_back" | grep -qF 'merged('; then
        _sa_rc_dir="$_sa_plans_root/${_sa_task_id}-rc"
        if [ "$_sa_has_na" -eq 1 ]; then
            printf '[stage-advance] SKIPPED: %s 已标记 N/A 豁免\n' "$_sa_task_id" >&2
        elif [ -n "$_sa_plans_root" ] && [ -d "$_sa_rc_dir" ]; then
            printf '[stage-advance] OK: %s 阶段2计划已存在 (%s)\n' "$_sa_task_id" "$_sa_rc_dir" >&2
        else
            printf '[stage-advance] FAIL 两段式已合并但阶段2未创建（无 %s-rc 计划 / 无 N/A 豁免）\n' "$_sa_task_id" >&2
            printf '[stage-advance] 修复: 创建 plans/%s-rc 计划并完成阶段2深挖，或在 findings/tags 登记 [rootcause-followup:N/A] 豁免后重跑\n' "$_sa_task_id" >&2
            exit 1
        fi
    fi
fi

# [2026-10-11 task-v170 Phase 4 S7] ARCHIVE-GATE — 终验后「已完成计划未归档」提醒（Rule 81 机制件）
# What: 枚举 plans 根（PLAN_DIR_GUESS 的上级目录）直接子目录，按 archive-plan.sh guard_reason 同口径
#   （archive-plan.sh:88-123）逐目录判定「- **Status:** 行全 complete（总数>0）∧ 无 .active_plan /
#   .active_plan_side 指针指向该任务 ∧ .session-owner 新鲜窗口（mtime<1440min）外 ∧ 不在
#   plans/archive/」，对合格目录计数；N>0 → WARN 行提醒跑 archive-plan.sh --batch --dry-run，
#   N=0 → OK 行。
# Why: 「任务完成却不归档」是历史复发面——完成计划残留 plans/ 根目录使归档器无提醒入口、
#   active 指针/会话标记漂移无兜底可见性（R2「必须添加归档」）。warn 形态=不阻断既有
#   门控 exit 语义（本段恒不改退出码，插入点=全部既有门控段之后、脚本尾部 exit 汇合点前；
#   fail-open：plans 根不可解析/无目录 → SKIPPED 静默，终验不受影响）。
if [ -n "$PLAN_DIR_GUESS" ] && [ -d "$PLAN_DIR_GUESS/.." ]; then
    _ag_plans_root="$(cd "$PLAN_DIR_GUESS/.." && pwd 2>/dev/null)" || _ag_plans_root=""
    if [ -n "$_ag_plans_root" ] && [ -d "$_ag_plans_root" ]; then
        _ag_candidate_count=0
        while IFS= read -r _ag_name; do
            # 2026-10-11 CR-fix (034-code-reviewer-s14 MAJOR-1): 现象=侧指针命中某任务后,
            # 其后 sort 序候选目录均因 _ag_ptr_hit 残留被 continue 丢弃, 计数假阴性
            # (复现: 1 active 指针任务 + 2 complete 候选 → count=0, 期望 2);
            # 根因=while 体在当前 shell 执行, 变量跨迭代不自动清零, 标志一旦置 1 永不复位;
            # 修法=每轮目录判定前复位, 语义收窄为「当前目录是否被 active 指针指向」
            _ag_ptr_hit=""
            # 与 archive-plan.sh:166-189 同枚举口径：直接子目录仅 task-* 且含 task_plan.md，
            # archive 目标目录与圆点目录天然排除（glob 跳 dot 目录，无归类面）
            [ -n "$_ag_name" ] || continue
            case "$_ag_name" in
                task-*) : ;;
                *) continue ;;
            esac
            _ag_dir="$_ag_plans_root/$_ag_name"
            [ -f "$_ag_dir/task_plan.md" ] || continue
            # 幂等：目标已存在 = 已归档（archive-plan.sh:186 同判据），不计
            [ -e "$_ag_plans_root/archive/$_ag_name" ] && continue
            # 守卫① Status 全 complete（archive-plan.sh:109-121 同口径：总数>0 且全行 complete）
            _ag_status_total="$(grep -cE '^[[:space:]]*[-*][[:space:]]+\*\*Status:\*\*' "$_ag_dir/task_plan.md" 2>/dev/null)"
            _ag_status_ok="$(grep -c 'Status:\*\* complete' "$_ag_dir/task_plan.md" 2>/dev/null)"
            { [ -n "${_ag_status_total:-}" ] && [ "${_ag_status_total}" -ge 1 ] && [ "${_ag_status_total}" = "${_ag_status_ok:-0}" ]; } || continue
            # 守卫② active 指针（全局 .active_plan 或 .active_plan_side/*.active_plan 内容 == 任务 id）→ 在途，不计
            # （archive-plan.sh:92-100 同口径；指针缺失时 [ -f ] 前置使 glob 字面残留不产生误判）
            if [ -f "$_ag_plans_root/.active_plan" ] && [ "$(cat "$_ag_plans_root/.active_plan" 2>/dev/null)" = "$_ag_name" ]; then
                continue
            fi
            for _ag_ptr in "$_ag_plans_root/.active_plan_side/"*.active_plan; do
                [ -f "$_ag_ptr" ] || continue
                if [ "$(cat "$_ag_ptr" 2>/dev/null)" = "$_ag_name" ]; then
                    _ag_ptr_hit=1
                    break
                fi
            done
            [ -z "${_ag_ptr_hit:-}" ] || continue
            # 守卫③ 新鲜 .session-owner（mtime<1440min=24h 活会话窗口，archive-plan.sh:101-108 同口径）→ 活会话，不计
            if [ -f "$_ag_dir/.session-owner" ]; then
                _ag_fresh="$(find "$_ag_dir/.session-owner" -mmin -1440 2>/dev/null | wc -l | tr -d '[:space:]')"
                [ "${_ag_fresh:-0}" -ge 1 ] && continue
            fi
            _ag_candidate_count=$((_ag_candidate_count + 1))
        done < <(find "$_ag_plans_root" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | xargs -n 1 basename 2>/dev/null | sort)
        if [ "$_ag_candidate_count" -gt 0 ]; then
            printf '[ARCHIVE-GATE] WARN: %s 个已完成计划未归档，运行 bash scripts/archive-plan.sh --batch --dry-run 查看\n' "$_ag_candidate_count"
        else
            printf '[ARCHIVE-GATE] OK: 0 个待归档\n'
        fi
    fi
fi

# [2026-12-05 task-research-budget-gate-20261205 S6] RESEARCH-BUDGET RECEIPT GATE（B2/B3 收尾对账）
# What: 计划目录存在 .research-budget-side/ 或 analysis-delegation.json 时跑 check-research-budget.sh receipt；
#       rc=1 → [research-budget] FAIL 行 + exit 1（enforce 对账），rc=0 / SKIPPED 继续。
# Why:  收尾是 B2 回执真实性 + B3 超预算豁免的最后对账点；无产物/门脚本缺失按 SKIPPED fail-open，
#       不改既有门控语义（体例照上方 ARCHIVE-GATE，插入点=全部既有门控段之后、尾部 exit 汇合点前）。
_rb_hook_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -n "${PLAN_DIR_GUESS:-}" ] && [ -d "$PLAN_DIR_GUESS" ]; then
    _rb_gate="$_rb_hook_dir/check-research-budget.sh"
    if [ -f "$_rb_gate" ] && { [ -d "$PLAN_DIR_GUESS/.research-budget-side" ] || [ -f "$PLAN_DIR_GUESS/analysis-delegation.json" ]; }; then
        _rb_out="$(bash "$_rb_gate" receipt "$PLAN_DIR_GUESS" 2>&1)"; _rb_rc=$?
        case "$_rb_rc" in
          0) [ -n "$_rb_out" ] && printf '%s\n' "$_rb_out" ;;
          1) printf '%s\n' "$_rb_out" >&2
             printf '[research-budget] FAIL: B2/B3 对账未通过（research 回执无真实产物或超预算未豁免），终验拒绝 complete\n' >&2
             exit 1 ;;
          *) printf '[research-budget] SKIPPED: receipt 判定器 rc=%s（fail-open，不改终验退出码）\n' "$_rb_rc" >&2 ;;
        esac
    else
        printf '[research-budget] SKIPPED: 无 .research-budget-side/ 或 analysis-delegation.json（或门脚本缺失）\n' >&2
    fi
fi

# [2026-12-05 task-research-budget-gate-20261205 S6] CTX-AUDIT WARN（事后调研上下文膨胀审计）
# What: 从 <plan-dir>/.session-owner 读 sid，跑同目录 audit-context-bloat.sh <sid>；缺文件/空 sid → SKIPPED 一行。
# Why:  Rule 131 事后观察面（与事中阻断互补）；恒 warn 不改退出码，脚本缺失/审计异常只留痕不阻断终验。
if [ -n "${PLAN_DIR_GUESS:-}" ] && [ -f "$PLAN_DIR_GUESS/.session-owner" ]; then
    _ca_sid="$(tr -d '\r\n' < "$PLAN_DIR_GUESS/.session-owner" 2>/dev/null)"
    if [ -z "$_ca_sid" ]; then
        printf '[ctx-audit] SKIPPED: .session-owner 为空\n' >&2
    elif [ -f "$_rb_hook_dir/audit-context-bloat.sh" ]; then
        bash "$_rb_hook_dir/audit-context-bloat.sh" "$_ca_sid" || printf '[ctx-audit] WARN: 审计脚本 rc=%s（恒不改终验退出码）\n' "$?" >&2
    else
        printf '[ctx-audit] SKIPPED: audit-context-bloat.sh 缺失\n' >&2
    fi
else
    printf '[ctx-audit] SKIPPED: .session-owner 不存在\n' >&2
fi

# [2026-12-06 task-effectiveness-gate-20261206 S5] EFFECTIVENESS GATE（Rule 133）
# What: 活跃计划目录存在时调用同目录 check-effectiveness.sh；门 rc=1（生效声明已命中但缺
#       [effectiveness:replay] 可解析锚 / vcs[].command 全为指针计数·纸面回放·不破坏 exit 0
#       等 133.3 不充分形态 / 豁免双锚不全）→ 终验 exit 1，拒绝对该计划声称 complete。
# Why:  判例 sess_3f28ea3b 的 VC-1~6 全 pass、27 处 md 指针与 30× 未授权 FAILOPEN 托底，
#       完成时点 chain_integrity_check.py:628 调用点不存在（:547 仅定义，c4d00fb 二次令后补挂）；
#       既有门只拦真空/调研权重，拦不住「真命令但判错对象」，故完成时点补消费性终验门。
# 体例: 插入点=全部既有门控段之后、cc-final-gates.sh 汇合点之前；门脚本缺失 SKIPPED WARN 放行
#       （fail-open 体例），不改动任何既有门段语义；门输出原样透传，warn/off 档由门自身 rc=0 放行不阻断。
#       [2026-12-06 CR 修 M2] 判定器 rc=2（输入/环境错误）不再一律 fail-open：enforce 档（env 默认）
#       WARN 后 exit 1 阻断终验，warn/off 档仍 WARN 放行；「照 research-budget 类推放行」无本条授权。
# 相对引用: SCRIPT_DIR 从 BASH_SOURCE 现算，禁绝对路径硬编码，保证部署位薄壳形态可用。
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
if [ -z "${PLAN_DIR_GUESS:-}" ] || [ ! -d "$PLAN_DIR_GUESS" ]; then
    printf '[effectiveness-gate] SKIP: 无活跃计划目录（PLAN_DIR_GUESS 为空或不存在）\n' >&2
elif [ ! -f "$SCRIPT_DIR/check-effectiveness.sh" ]; then
    printf '[effectiveness-gate] SKIPPED: check-effectiveness.sh 缺失（fail-open，不改终验退出码）\n' >&2
else
    _eff_out="$(bash "$SCRIPT_DIR/check-effectiveness.sh" "$PLAN_DIR_GUESS" 2>&1)"; _eff_rc=$?
    case "$_eff_rc" in
      0) [ -n "$_eff_out" ] && printf '%s\n' "$_eff_out" ;;
      1) printf '%s\n' "$_eff_out" >&2
         printf '[effectiveness-gate] FAIL: Rule 133 起效证明未通过（缺 replay 可解析锚／vcs 回放命令不充分／豁免双锚不全），终验拒绝 complete\n' >&2
         exit 1 ;;
      2) printf '%s\n' "$_eff_out" >&2
         printf '[effectiveness-gate] WARN: 判定器 rc=2（输入/环境错误，不放行生效计划的终验判定）\n' >&2
         case "${TASK_PLANNER_EFFECTIVENESS_ENFORCE:-enforce}" in
           enforce) printf '[effectiveness-gate] FAIL: rc=2 在 enforce 档阻断终验（输入/环境异常不放行，warn/off 除外）\n' >&2
                    exit 1 ;;
           *) printf '[effectiveness-gate] WARN: rc=2 在 warn/off 档仅告警放行\n' >&2 ;;
         esac ;;
      *) printf '[effectiveness-gate] SKIPPED: 判定器 rc=%s（未知 rc，fail-open，不改终验退出码）\n' "$_eff_rc" >&2 ;;
    esac
fi

# [2026-12-07 task-decision-recall-gate-20261207] DECISION-RECALL GATE（Rule 32.2 / 122.2）
# What: 活跃计划目录存在时调用 check-decision-recall.sh；rc=1（缺召回卡/漏跨计划扫描/否定锚缺失/
#       否锚复发/无改动面度量/forbidden 未检）→ exit 1；rc=2 在 enforce 档同样 exit 1。
# Why:  Rule 32 否决登记只有静态 selftest、Rule 122 原四禁只管肯定既定项（现扩五禁含否锚），导致已否方案被当作
#       正确选项呈给用户（判例=prose-rederive uslog #4 否定面未被召回）；终验补消费性硬门。
# 体例: 门脚本缺失 SKIPPED WARN 放行（与既有门段一致）；env TASK_PLANNER_DECISION_RECALL_ENFORCE 默认 enforce。
if [ -z "${PLAN_DIR_GUESS:-}" ] || [ ! -d "$PLAN_DIR_GUESS" ]; then
    printf '[decision-recall-gate] SKIP: 无活跃计划目录\n' >&2
elif [ ! -f "$SCRIPT_DIR/check-decision-recall.sh" ]; then
    printf '[decision-recall-gate] SKIPPED: 门脚本缺失（fail-open，不改终验退出码）\n' >&2
else
    _dr_out="$(bash "$SCRIPT_DIR/check-decision-recall.sh" "$PLAN_DIR_GUESS" 2>&1)"; _dr_rc=$?
    case "$_dr_rc" in
      0) [ -n "$_dr_out" ] && printf '%s\n' "$_dr_out" ;;
      1) printf '%s\n' "$_dr_out" >&2
         printf '[decision-recall-gate] FAIL: 历史裁决召回/否定锚门未通过，终验拒绝 complete\n' >&2
         exit 1 ;;
      2) printf '%s\n' "$_dr_out" >&2
         case "${TASK_PLANNER_DECISION_RECALL_ENFORCE:-enforce}" in
           enforce) printf '[decision-recall-gate] FAIL: rc=2 输入/环境错误在 enforce 档阻断\n' >&2
                    exit 1 ;;
           *) printf '[decision-recall-gate] WARN: rc=2 在 warn/off 档仅告警放行\n' >&2 ;;
         esac ;;
      *) printf '[decision-recall-gate] SKIPPED: 未知 rc=%s（fail-open，不改终验退出码）\n' "$_dr_rc" >&2 ;;
    esac
fi

. "$CC_LIB/cc-final-gates.sh"
