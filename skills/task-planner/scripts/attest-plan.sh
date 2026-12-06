#!/usr/bin/env bash
# [2026-09-02] attest-plan.sh — 计划 attestation(SHA-256 锁定,Rule 20.1)
# 职责:用户批准计划后,把 task_plan.md 的 SHA-256 写入同目录 .plan-attestation;
#       此后 zcode-userpromptsubmit.sh 每次注入前校验,哈希不匹配 → [PLAN TAMPERED] 拒绝注入计划内容。
#       防止计划被静默篡改(意外编辑/注入攻击)后仍在执行循环中被当作事实源。
# Usage:
#   attest-plan.sh [plan_file]              # 锁定(默认: 探测活跃计划)
#   attest-plan.sh --show   [plan_file]     # 显示已存 attestation
#   attest-plan.sh --verify [plan_file]     # 校验: exit 0=匹配 1=不匹配 2=未锁定
#   attest-plan.sh --clear  [plan_file]     # 清除锁定(计划重规划并重新获批后使用)
#   attest-plan.sh --skip-template-check [plan_file]  # 跳过模板门控(Rule 34.1, 须在交付报告披露)
#   attest-plan.sh --skip-fmea-check [plan_file]      # 跳过 FMEA 门控(v075 P4, 与 --skip-dispatch-check 同构, 须在交付报告披露)
#   attest-plan.sh --skip-goal-check [plan_file]      # 跳过 Rule 66.5 Goal 单元表门(2026-10-09 CR F1 接线; 透传 check-plan-dispatch.sh, 须在交付报告披露)
#   attest-plan.sh --skip-vc-check [plan_file]        # 跳过 Rule 84.1 VC 可执行性门(task-v173 验证技能独立化; 校验 verification.md 每条 VC 含可执行命令, 须在交付报告披露)
#   attest-plan.sh --skip-audit-check [plan_file]     # 跳过计划审计门(Rule 109.8, task-auditgate-machine-20261116; L1+ 唯一逃生口, 须在交付报告披露)
#   attest-plan.sh --skip-spec-gate [plan_file]       # 跳过 Rule 51.15 规范基线门(task-spec-consumption-chain S11, 须在交付报告披露)
#   attest-plan.sh --skip-research-budget [plan_file] # 跳过 Rule 131 B1 调研预算门(task-research-budget-gate-20261205, 须在交付报告披露)
# 说明: Rule 51.1 需求原文区块门(缺区块/无 R 行/无 R→VC 映射/无 🧮 根源覆盖表 → 拒锁)为 fail-closed 硬门, 无 --skip 逃生口;
#       mini 档(plan_tier: mini)整块豁免(与 FMEA mini 豁免同先例), 非 mini 计划必含四锚(51.1 三锚 + 53.1 第 4 锚)方可锁定。
# 约束:fail-open 不适用本脚本(写操作需明确);被 hook 调用(--verify)时任何异常 exit 2 视为"未锁定"。
# [task-perf-opt Change #9] 门结果缓存：attest 模式门链通过且 plan_file 未变更时，门链输出写入
#   $plan_dir/.attest-cache/<cksum>.result（cksum=plan_file SHA-256 + 门控配置）；下次 attest 同 plan_file
#   直接回放缓存跳过完整门链（9.287s→~0s）。plan_file 变更（hash 变）或门控配置变（cksum 变）→
#   缓存失效重跑。仅 rc=0 写缓存，失败不缓存。--verify 模式不受影响（仅 sha256 比对，无门链）。
# [2026-12-01 G-01 止血] 缓存从 /tmp 迁移到 plan_dir/.attest-cache/（umask 077，owner-only 回放），避免跨计划污染与写失败吞错。
set -uo pipefail

# [2026-12-02 task-tpi-p0-fixes] What: 定义本脚本目录，供内置步骤门调用同目录 sync-todos.sh。
# Why: 真实会话暴露 :302 使用 $SCRIPT_DIR 但全脚本未定义，set -u 下 unbound 被误判为缺内置步骤；其他脚本均用 BASH_SOURCE 口径。
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

plan_file=""
mode="attest"
skip_dispatch=""
skip_template=""
skip_fmea=""
skip_goal=""
# [task-v173] Rule 84.1 VC 可执行性门开关（--skip-vc-check）
skip_vc=""
# [2026-11-17 task-auditgate-machine-20261116] 计划审计门逃生开关（--skip-audit-check, Rule 109.8 CA-8）:
#   L1+ 计划唯一逃生口（[plan-audit-skip] 自声明对 L1+ 无效）; 任何档位使用必留 WARN+交付披露。
skip_audit=""
# [2026-11-26 task-spec-consumption-chain S11] Rule 51.15 规范基线门逃生开关（--skip-spec-gate）:
#   与 --skip-goal-check 同先例——使用时须在交付报告披露；四锚硬门 MK1 无此逃生口。
skip_spec=""
skip_builtin=""
# [2026-12-05 task-research-budget-gate-20261205 S6] Rule 131 B1 调研预算门逃生开关（--skip-research-budget）：
#   与 --skip-spec-gate 同先例——使用时须在交付报告披露；缓存键含本分量防 skip/非 skip 串扰。
skip_research_budget=""
for arg in "$@"; do
  case "$arg" in
    --show) mode="show" ;;
    --verify) mode="verify" ;;
    --clear) mode="clear" ;;
    --skip-dispatch-check) skip_dispatch=1 ;;
    --skip-template-check) skip_template=1 ;;
    --skip-fmea-check) skip_fmea=1 ;;
    --skip-goal-check) skip_goal=1 ;;
    --skip-vc-check) skip_vc=1 ;;
    --skip-audit-check) skip_audit=1 ;;
    --skip-spec-gate) skip_spec=1 ;;
    --skip-builtin-check) skip_builtin=1 ;;
    --skip-research-budget) skip_research_budget=1 ;;
    -h|--help) sed -n '2,18p' "$0" | sed 's/^# \?//'; exit 0 ;;
    *) plan_file="$arg" ;;
  esac
done

# ─── 探测活跃计划(未显式给路径时)────────────────────────────────────────
# task-v065/V-8 [2026-09-13] 优先走会话隔离解析链 resolve-plan-dir.sh [root] [sid]
# (Rule 22.9: side 会话指针 → legacy 全局指针 → mtime → legacy 根单文件, 口径与
#  zcode-userpromptsubmit hook 一致); resolver 缺失/无输出时回落原 ls -t 并 stderr 说明
if [ -z "$plan_file" ]; then
  resolver="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/resolve-plan-dir.sh"
  up_sid="${ZCODE_SESSION_ID:-${CLAUDE_SESSION_ID:-}}"
  if [ -f "$resolver" ]; then
    plan_file="$(bash "$resolver" "$(pwd)" "${up_sid}" 2>/dev/null | head -n 1)"
    if [ -z "$plan_file" ]; then
      echo "[attest] WARN: resolve-plan-dir.sh 无解析结果, 回落 ls -t mtime 探测" >&2
    fi
  else
    echo "[attest] WARN: resolve-plan-dir.sh 缺失, 回落 ls -t mtime 探测" >&2
  fi
  if [ -z "$plan_file" ]; then
    if [ -d "plans" ]; then
      plan_file="$(ls -t plans/*/task_plan.md 2>/dev/null | head -1)"
    fi
    [ -z "$plan_file" ] && [ -f "task_plan.md" ] && plan_file="task_plan.md"
  fi
fi
if [ -z "$plan_file" ] || [ ! -f "$plan_file" ]; then
  echo "[attest] ERROR: no task_plan.md found (pass path or run from project root)" >&2
  exit 2
fi

plan_dir="$(cd "$(dirname "$plan_file")" && pwd)"
# [2026-12-03 task-stop-causes-20261203] 失败出口输出可执行下一步：门失败只报原因会让代理以
# "失败说明"收尾（形态B判例 task-tpi-real-task-002 停在 attest 未锁定）；带 [next] 命令后
# 代理可同回合自愈。fail-open：planctl/recover 不可用时静默跳过，不影响原 rc。
_tp_attest_next() {
  local _rc=$?
  [ "$_rc" -ne 0 ] || return 0
  [ -n "${plan_dir:-}" ] && [ -d "$plan_dir" ] || return 0
  local _nx
  _nx="$(python3 "$SCRIPT_DIR/planctl.py" recover --plan-dir "$plan_dir" --fields next_step --max-lines 3 2>/dev/null | sed -n 's/^Next Step: //p' | head -n1)"
  [ -n "$_nx" ] && echo "[next] $_nx" >&2
}
trap '_tp_attest_next' EXIT
attest_file="$plan_dir/.plan-attestation"

# [2026-12-03 S37/条10] What: 计算 plan-state.json 的语义投影哈希（goals/requirements/vcs/
#   phases/scope_limits/spec_baseline 六键，sort_keys + 紧凑 JSON + UTF-8 sha256），供锁文件
#   semantic_sha256 字段与 verify 三级判定共用；与 planctl.py 的 semantic_projection_hash 同口径。
# Why: 修复缺陷10：锁整文件哈希导致正常簿记必破锁（P1 活体判例），改锁语义投影。整文件锁把
#   commit_state 记一条 action 这类合法簿记与真篡改在机器上混为一谈，逼出「自己登记一笔再重锁」
#   的洗白路径；语义投影只覆盖语义字段，簿记演进不再破锁，语义变更仍必报 TAMPERED。
#   取舍: 无 plan-state.json / JSON 非法 / python3 不可用 → 返回空串，verify 自动回落旧的
#   整文件口径（存量计划零回归），异常在 stderr 显式 WARN，不静默吞错。
_attest_semantic_sha256() {
  local state="$plan_dir/plan-state.json" _sem _rc
  [ -f "$state" ] || { printf ''; return 0; }
  _sem="$(python3 - "$state" <<'PY'
import hashlib, json, sys
try:
    doc = json.load(open(sys.argv[1], encoding='utf-8'))
except (OSError, ValueError) as exc:
    print(f'[attest] WARN: 语义投影读取失败（{exc}），退化为整文件锁口径', file=sys.stderr)
    print('')
else:
    keys = ('goals', 'requirements', 'vcs', 'phases', 'scope_limits', 'spec_baseline')
    proj = {k: doc.get(k) for k in keys}
    raw = json.dumps(proj, sort_keys=True, separators=(',', ':'), ensure_ascii=False)
    print(hashlib.sha256(raw.encode('utf-8')).hexdigest())
PY
  )"
  _rc=$?
  if [ "$_rc" -ne 0 ]; then
    echo "[attest] WARN: 语义投影计算失败（python3 rc=$_rc），本轮退化为整文件锁口径" >&2
    printf ''
    return 0
  fi
  printf '%s' "$_sem"
}

# [2026-12-03 S3/A-3] What: 统一的豁免留痕入口（CLI 子进程调用 lib/waiver-log.sh record）。
# Why: 需要让 --skip-* / *_ENFORCE=off 的跳过与降级可见可审计（brief §1 根因）；账本库属轨道 C
#   产物、本工作树尚无，故库不存在或计划目录推导不出时静默跳过、不改门判定/rc/既有文案；
#   记录失败只在 stderr 打一行 WARN（不静默吞错、不阻断锁定），与 A-7 契约一致。
_attest_waiver_record() {
  local _kind="$1" _via="$2"
  [ -n "${plan_dir:-}" ] && [ -d "$plan_dir" ] || return 0
  [ -f "$SCRIPT_DIR/lib/waiver-log.sh" ] || return 0
  bash "$SCRIPT_DIR/lib/waiver-log.sh" record --plan-dir "$plan_dir" --gate attest-plan.sh \
    --kind "$_kind" --via "$_via" >/dev/null 2>&1 \
    || printf '[attest] WARN 豁免账本记录失败（%s/%s）\n' "$_kind" "$_via" >&2
  return 0
}

# ─── [Rule 122.1 计划门] 既定项台账必须已封存 ────────────────────────────────
# [2026-12-01 task-canon-lock-option-legality-20261201] What: 有 locked invariants 但无 .locked-ledger
#   （或封存哈希不匹配）→ attest 拒锁。Why: 否则「先登记、全程篡改、最后才 seal」可整链洗白（critic C-1）；
#   无台账计划 locked-check 返回 SKIP rc0，存量零影响。
_lk_script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/planctl.py"
if [ -f "$plan_dir/plan-state.json" ] && [ -f "$_lk_script" ]; then
    _lk_out="$(python3 "$_lk_script" locked-check --plan-dir "$plan_dir" 2>&1)"; _lk_rc=$?
    if [ "$_lk_rc" -ne 0 ]; then
        printf '[attest] ✗ [locked-gate] %s\n' "$_lk_out" >&2
        printf '[attest] 计划门：既定项台账未封存/被改写；先 planctl locked-seal（Rule 122.1）后重试\n' >&2
        exit 1
    fi
fi

# [2026-11-28 task-skill-fix-defs-20261128] SOFT_ONLY 空壳检测：warn-only → fail-closed（审计 DEF-01）。
#   What: plan-state.json 业务数组全空（requirements/goals/vcs/phases/findings 均空）而 task_plan.md
#     已非骨架（>2048B）→ 判空壳手填；attest 模式默认拒锁（exit 1）；逃生阀
#     TASK_PLANNER_SOFT_ONLY_ENFORCE=off 时降级为 WARN 不阻断；非 attest 模式仅告警不阻断。
#   Why:  根因=审计 DEF-01 warn-only 空壳全程绿灯（判例 sess_1d7e33d6）；原行为=2026-11-22 用户裁决
#     warn-only（S7 返工仅留痕不阻断）；现=fail-closed+逃生阀；依据=用户 /goal 原话「基于以上分析的内容进行逐个修改 优化确保skill的可用性」。
#   位置=入口段（mode 分派与门链之前）：保证任何跑法（含门链失败/缓存命中）都能看到信号；拒锁仅在 attest 模式生效。
_soft_only_hit=0
if [ -f "$plan_dir/plan-state.json" ]; then
  if python3 - "$plan_dir" <<'_PWARN' >/dev/null 2>&1
import json, os, sys
pd = sys.argv[1]
try:
    d = json.load(open(os.path.join(pd, 'plan-state.json')))
except Exception:
    sys.exit(1)
biz_empty = all(not d.get(k) for k in ('requirements', 'goals', 'vcs', 'phases', 'findings'))
tp = os.path.join(pd, 'task_plan.md')
md_big = os.path.exists(tp) and os.path.getsize(tp) > 2048
sys.exit(0 if (biz_empty and md_big) else 1)
_PWARN
  then
    _soft_only_hit=1
  fi
fi
if [ "$_soft_only_hit" = "1" ]; then
  _so_enforce="${TASK_PLANNER_SOFT_ONLY_ENFORCE:-enforce}"
  case "$_so_enforce" in off|OFF|0|false) _so_enforce="off" ;; *) _so_enforce="enforce" ;; esac
  if [ "$_so_enforce" = "off" ]; then
    # [2026-12-03 S3/A-3] off 生效=硬门被降级放行，留痕可审计；WARN 文案与 rc 不变。
    _attest_waiver_record DOWNGRADE "TASK_PLANNER_SOFT_ONLY_ENFORCE=off"
    echo "[attest] WARN: plan-state.json 业务数据为空而 task_plan.md 已被手工填写（SOFT_ONLY 信号；TASK_PLANNER_SOFT_ONLY_ENFORCE=off 降级 warn 不阻断；正确流程=planctl 写入+render）" >&2
  elif [ "$mode" = "attest" ]; then
    echo "[attest] ✗ SOFT_ONLY 空壳计划拒绝锁定（plan-state.json 业务数组全空而 task_plan.md 已被手工填写>2048B；2026-11-28 task-skill-fix-defs-20261128 升级 fail-closed，依据=用户 /goal 逐个修改授权；legacy 逃生阀 TASK_PLANNER_SOFT_ONLY_ENFORCE=off）" >&2
    exit 1
  else
    echo "[attest] WARN: SOFT_ONLY 空壳信号（非 attest 模式仅告警；正确流程=planctl 写入+render）" >&2
  fi
fi

case "$mode" in
  attest)
    # [task-perf-opt Change #9] 门结果缓存：复用下方 :342 的 SHA-256 作为缓存键主分量（+门控配置，
    # 防 enforce 档与 warn 档缓存串扰），门链通过且 plan_file 未变更 → 下次 attest 直接回放缓存结果，
    # 跳过完整门链（计时诊断实测 9.287s/任务）。覆盖范围说明：键主分量=task_plan.md 的 SHA-256
    # （复用现有计算，不新增指纹逻辑）；门链主要校验 task_plan.md 内容，其他计划文件变更不触发
    # 失效——重 attest（plan 变更后 hash 变）为常规失效路径。
    _attest_hash="$(sha256sum "$plan_file" | awk '{print $1}')"
    # [2026-10-17 task-v184-S5c] cksum 补 5 个新门控 env 档（vc-nonvacuous/rvc-coverage/step-
    # placeholder/tier-consistency/goal-cjk）——档位翻转须失效缓存，防 enforce→warn/warn→enforce
    # 时回放陈旧 PASS 结果（S3/S4 遗留风险「cksum 未纳入新 env」收口；最小增量追加第 7 参数组）。
    # [2026-11-17 task-auditgate-machine-20261116] 第 8 参数组=审计门三项（R1 F3/F4; R7 Q-2 契约）:
    #   skip_audit（--skip-audit-check 翻转）+ TASK_PLANNER_AUDIT_GATE_ENFORCE（enforce 档翻转）+
    #   sha256(progress.md)（APPROVED 留痕追加/REJECTED→APPROVED 变更均须失效缓存, 防「先拒后准」回放陈旧拒锁或陈旧放行）。
    # [2026-11-21 task-json-state-20261121] 第 8 参数组尾部追加 plan-state.json 的 SHA-256（存在才追加）:
    #   What: JSON 权威源每次写入（set/add/vc-pass/...）后 hash 变 → 缓存键变 → 不回放陈旧门结果。
    #   Why: 门结果现可由 planctl 对 JSON 判定；只按 task_plan.md/progress.md 做键会在 JSON 变更后
    #        错误回放旧门结果。存量计划无该文件 → key="" → 缓存键逐字不变（零回归）。
    _attest_state_key=""
    if [ -f "$plan_dir/plan-state.json" ]; then
      _attest_state_key="|$(sha256sum "$plan_dir/plan-state.json" 2>/dev/null | cut -d' ' -f1)"
    fi
    # [2026-11-25 defect-fix P1] 缓存键原缺两个维度：
    # ① skip_goal（:44 定义、:156 确实改变门链）——带/不带 --skip-goal-check 复用同一缓存；
    # ② 计划路径——两个内容相同但路径不同的计划共用缓存（/tmp/attest-cache-<cksum> 无路径分量）。
    # 两者均导致门链被错误跳过。追加 skip_goal 与 plan_file 绝对规范路径两个分量。
    _attest_plan_key="$(cd "$plan_dir" 2>/dev/null && pwd -P || printf '%s' "$plan_dir")"
    # [2026-11-26 task-spec-consumption-chain S11] 缓存键追加 skip_spec 分量：
    #   What: --skip-spec-gate 翻转会改变门链，带/不带该 flag 不得复用同一缓存（同 skip_goal 先例）。
    #   Why:  否则缓存命中会跳过新增的 Rule 51.15 门，逃生口状态与门结果串扰。
    # [2026-12-05 task-research-budget-gate-20261205 S6] 缓存键第 13 分量=skip_research_budget：
    #   What: --skip-research-budget 翻转会改变 B1 门链，带/不带该 flag 不得复用同一缓存。
    #   Why:  否则缓存命中会跳过新增的 Rule 131 调研预算门，逃生口状态与门结果串扰。
    # [cr-fix 2026-12-05 MAJOR-5] 现象: off 档锁定的缓存可在 enforce 档复用, 跳过 B1 违规计划被锁定。
    #   根因: 第 13 分量只含 skip flag, 未含档位变量, 与其它 ENFORCE 进门键的既有范式不一致。
    #   修法: 第 13 分量追加 ${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-}, 档位翻转即键变→重跑门链。
    _attest_cksum="$(printf '%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s' "$_attest_hash" "$skip_dispatch" "$skip_template" "${skip_fmea:-}" "${skip_vc:-}" "${TASK_PLANNER_TEMPLATE_GATE_ENFORCE:-}|${TASK_PLANNER_FMEA_ENFORCE:-}|${TASK_PLANNER_VC_ENFORCE:-}" "${TASK_PLANNER_VC_NONVACUOUS_ENFORCE:-}|${TASK_PLANNER_RVC_COVERAGE_ENFORCE:-}|${TASK_PLANNER_STEP_PLACEHOLDER_ENFORCE:-}|${TASK_PLANNER_TIER_CONSISTENCY_ENFORCE:-}|${TASK_PLANNER_GOAL_CJK_ENFORCE:-}" "${skip_audit:-}|${TASK_PLANNER_AUDIT_GATE_ENFORCE:-}|$(sha256sum "$plan_dir/progress.md" 2>/dev/null | cut -d' ' -f1)${_attest_state_key}" "${skip_goal:-}" "$_attest_plan_key" "${skip_spec:-}" "${skip_builtin:-}|${TASK_PLANNER_BUILTIN_ENFORCE:-}" "${skip_research_budget:-}|${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-}" | sha256sum | cut -d' ' -f1)"
    # Why (2026-12-01 G-01 stopgap): 原缓存固定 /tmp/attest-cache-*，命中即 exit 0 跳过门链，
    # 且跨计划/跨用户共享带污染与权限风险。迁移到 plan_dir/.attest-cache/，仅 owner 可读写可回放。
    _attest_cache_dir="$plan_dir/.attest-cache"
    mkdir -p "$_attest_cache_dir" && chmod 700 "$_attest_cache_dir" 2>/dev/null || true
    _attest_cache="$_attest_cache_dir/${_attest_cksum}.result"
    if [ -f "$_attest_cache" ] && [ -O "$_attest_cache" ] && [ ! "$plan_file" -nt "$_attest_cache" ]; then
      # plan_file 未变更（mtime 不新于缓存）→ 回放缓存结果，跳过完整门链
      cat "$_attest_cache"
      # [task-perf-opt Change #9] 重放当前 skip flags 对应的门链 stderr WARN（保持 stream 语义：
      # selftest T06 断言 --skip-dispatch-check 的 WARN 在 stderr；缓存命中不跑门链 → 须手动重放）。
      # 文案与门链 :109/:150 逐字一致（改动任一处须同步另一处，防漂移）。
      [ -n "$skip_dispatch" ] && echo "[attest] WARN: --skip-dispatch-check 跳过 S-unit 执行体校验" >&2
      [ -n "$skip_template" ] && echo "[attest] WARN: --skip-template-check 跳过模板门控(Rule 34.1, 须在交付报告披露)" >&2
      # [2026-11-17 task-auditgate-machine-20261116] 审计门逃生 WARN 同步重放（文案与门链内 :575 附近逐字一致, 防漂移）
      [ -n "$skip_audit" ] && echo "[attest] [audit-gate] WARN: 已显式跳过审计门（--skip-audit-check）——交付须披露" >&2
      # [2026-11-26 task-spec-consumption-chain S11] 文案与门链 skip_spec 分支逐字一致（防漂移）
      [ -n "$skip_spec" ] && echo "[attest] WARN: --skip-spec-gate 跳过规范基线门(Rule 51.15, 须在交付报告披露)" >&2
      [ -n "$skip_builtin" ] && echo "[attest] WARN: --skip-builtin-check 跳过内置步骤门（须在交付报告披露）" >&2
      # [2026-12-05 S6] 文案与下方 B1 门链 skip 分支逐字一致（防缓存命中/实跑漂移）
      [ -n "$skip_research_budget" ] && echo "[attest] WARN: --skip-research-budget 跳过 B1 调研预算门（Rule 131, 须在交付报告披露）" >&2
      echo "[attest] 门结果缓存命中（Change #9：跳过完整门链，回放缓存结果；键含门控配置防 enforce 漂移）" >&2
      exit 0
    fi
    _attest_out="$(mktemp)"
    # [task-perf-opt Change #9 fix] 子 shell 包裹门链主体（原命令组 { } 内 exit 1 会终止整个脚本、
    # 跳过下方 cat log → enforce 档失败时无输出, selftest methodology M-09/M-10 断言「fmea-gate ✗」失配）；
    # 子 shell ( ) 内 exit 1 只 exit 子 shell（rc=1），主 shell 继续 cat log（回放门链输出）+ rc=0 才写缓存 + exit rc。
    (
    # [2026-09-09 task-v058] 计划期 S-unit 执行体校验(Rule 22.6/25.1 机制化);--skip-dispatch-check 可跳过
    # [2026-12-03 S3/A-3] --skip-goal-check 透传给 check-plan-dispatch.sh；留痕统一记在此处，
    # 无论派发门本身是否被跳过都只记一行（不改透传行为、门判定与既有 WARN 文案）。
    [ -n "$skip_goal" ] && _attest_waiver_record SKIP "--skip-goal-check"
    cpl="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-plan-dispatch.sh"
    if [ -z "$skip_dispatch" ]; then
      if [ -x "$cpl" ]; then
        # [2026-10-09 task-v151 CR F1] --skip-goal-check 透传到 check-plan-dispatch.sh：
        #   What：attest 真入口此前无该参数分支，传入即落入 `*) plan_file="$arg"` 被静默吞掉，
        #         故声称「对齐 --skip-dispatch-check 惯例」的 Rule 66.5 逃生口经 attest 不可达。
        #   Why ：--skip-dispatch-check 走「整段跳过调用」，而 66.5 goal 门与 S-unit 门同处一次 cpl 调用，
        #         不能整段跳过（会连 S-unit 校验一并放行）——故按 flag 透传范式接线（CR F1 修复建议方案①）。
        bash "$cpl" "$plan_file" $([ -n "$skip_goal" ] && echo --skip-goal-check) || { echo "[attest] ✗ 派发型 Phase 未规划子代理,拒绝锁定(Rule 22.6/25.1);紧急 --skip-dispatch-check(将记 ledger 告警)" >&2; exit 1; }
      else
        # [2026-09-16 task-v074 P10] fail-open 显式化(CR P2a 收口):脚本缺失/不可执行时不再静默跳过
        echo "[plan-dispatch] SKIPPED (check-plan-dispatch.sh 不可执行)" >&2
      fi
    else
      # [2026-12-03 S3/A-3] 显式跳过留痕（kind=SKIP，via=参数名）；WARN 文案与 rc 不变。
      _attest_waiver_record SKIP "--skip-dispatch-check"
      echo "[attest] WARN: --skip-dispatch-check 跳过 S-unit 执行体校验" >&2
    fi
    # [2026-09-15 task-v074 Rule 34.1] 模板选取门控: 锁定前校验 template_type ∈ 白名单
    # 档位解析(对齐 P2 REFLECT-GATE resolve 范式):
    #   env TASK_PLANNER_TEMPLATE_GATE_ENFORCE > config.json template_gate_enforce.default > warn(jq 不可用回退 warn)
    # off=整体跳过; enforce=缺失/非法拒绝锁定; warn=告警放行; --skip-template-check 逃生(须交付报告披露)
    if [ -z "$skip_template" ]; then
      tcfg="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../config.json"
      resolve_template_tier() {
        local m="${TASK_PLANNER_TEMPLATE_GATE_ENFORCE:-}"
        case "$m" in enforce|warn|off) printf '%s' "$m"; return 0 ;; esac
        if command -v jq >/dev/null 2>&1 && [ -f "$tcfg" ]; then
          m="$(jq -r '.properties.template_gate_enforce.default // "warn"' "$tcfg" 2>/dev/null)" || m=""
        fi
        case "$m" in enforce|warn|off) printf '%s' "$m" ;; *) printf 'warn' ;; esac
      }
      TTIER="$(resolve_template_tier)"
      if [ "$TTIER" != "off" ]; then
        ctt="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-template-type.sh"
        if [ -x "$ctt" ]; then
          bash "$ctt" "$plan_file"; t_rc=$?
        else
          # [2026-09-16 task-v074 P10] fail-open 显式化(CR P2a 收口):脚本缺失/不可执行时不再静默跳过
          echo "[template-gate] SKIPPED (check-template-type.sh 不可执行)" >&2
          t_rc=0
        fi
        if [ "$t_rc" -eq 0 ]; then
          echo "[attest] [template-gate] OK (Rule 34.1)"
        else
          case "$TTIER" in
            enforce)
              echo "[attest] ✗ 模板门控失败,拒绝锁定(Rule 34.1/34.6, template_gate_enforce=enforce); 修正 template_type 或紧急 --skip-template-check(须记交付报告)" >&2
              exit 1
              ;;
            *)
              echo "[attest] [template-gate] WARNING (warn 档不阻断: TASK_PLANNER_TEMPLATE_GATE_ENFORCE=enforce 或 config.json template_gate_enforce=enforce 可升级; 紧急 --skip-template-check)" >&2
              ;;
          esac
        fi
      else
        # [2026-12-03 S3/A-3] off 分支使模板门整体不运行，留痕可审计；门判定与文案不变。
        _attest_waiver_record DOWNGRADE "TASK_PLANNER_TEMPLATE_GATE_ENFORCE=off"
      fi
    else
      # [2026-12-03 S3/A-3] 显式跳过留痕（kind=SKIP，via=参数名）；WARN 文案与 rc 不变。
      _attest_waiver_record SKIP "--skip-template-check"
      echo "[attest] WARN: --skip-template-check 跳过模板门控(Rule 34.1, 须在交付报告披露)" >&2
    fi
    # [2026-11-25 task-example-mandatory] Rule 113.10 项目级强制：新计划锁定前必须已有可审查示例实物。
    # What: output_examples 缺失/空/占位即拒锁；展示义务与权威形态见 examples/json-template-upgrade/review.md。
    # Why: 旧 Rule 113 只要求「计划里有条目」，守卫只查标题 token；实际仍出现产出模板未展示、无法审查。
    # 存量兼容: 无 plan-state.json 的存量计划 SKIP 不追溯；validate_state 不加全局 FAIL（commit_state 每次写入都调用，
    #           仓库 22/22 存量 plan-state 无本字段，加门会瘫痪存量读写）。
    _ex_state="$plan_dir/plan-state.json"
    if [ -f "$_ex_state" ]; then
      _ex_msg="$(python3 - "$_ex_state" <<'PY'
"""[example-gate] Rule 113.10：output_examples 必选且 example/template 为完整可审查内容。"""
import json, re, sys
p = sys.argv[1]
try:
    with open(p, encoding="utf-8") as f:
        doc = json.load(f)
except Exception as exc:
    print(f"plan-state.json 不可读: {exc}")
    sys.exit(1)
ex = doc.get("output_examples")
if not isinstance(ex, list) or not ex:
    print("output_examples 缺失或空数组（Rule 113.10 项目级强制）")
    sys.exit(1)
for i, item in enumerate(ex):
    if not isinstance(item, dict):
        print(f"条目 {i} 非 object")
        sys.exit(1)
    for key in ("example", "template"):
        value = item.get(key)
        # [2026-12-02 task-tpi-p0-fixes] 短内容交付物允许字节级完整描述（如 hello 5 字节），
        # 不再因去空白 <8 字符硬性误伤；仍拒绝空值/TBD/省略占位。
        if not isinstance(value, str) or len(value.strip()) < 1:
            print(f"条目 {i}.{key} 为空（须完整可审查示例/字节级完整描述）")
            sys.exit(1)
        if re.search(r"\bTBD\b|示例略|同上|略$|\.\.\.|待补充|待定", value, re.I):
            print(f"条目 {i}.{key} 含占位文本（Rule 113.2/113.10）")
            sys.exit(1)
print(f"OK {len(ex)}")
PY
)" && _ex_rc=0 || _ex_rc=$?
      if [ "$_ex_rc" -eq 0 ]; then
        echo "[example-gate] OK (Rule 113.10: $_ex_msg 条可审查示例)"
      else
        echo "[attest] ✗ 示例门失败,拒绝锁定(Rule 113.10): $_ex_msg" >&2
        exit 1
      fi
    else
      echo "[example-gate] SKIP (无 plan-state.json，存量计划不追溯)" >&2
    fi
    # [2026-12-02 task-tpi-p0-fixes] 计划期内置必选步骤门：
    # - 无活动计划（无 plan-state.json）→ early-exit 不在此阻断（上游早已缺计划处理）
    # - 有 plan-state 但无 section=builtin_steps/S0 → rc=1 拒绝锁定，提示重建计划（不再 SKIP）
    # - 有 S0 → 走 sync-todos.sh --check lock
    # --skip-builtin-check 仅供 selftest/迁移场景显式披露使用，生产计划不得跳过。
    if [ -n "$skip_builtin" ] || [ "${TASK_PLANNER_BUILTIN_ENFORCE:-}" = "off" ]; then
      # [2026-12-03 S3/A-3] 同一 WARN 分支的两种触发方式分别留痕；门判定、文案与 rc 不变。
      [ -n "$skip_builtin" ] && _attest_waiver_record SKIP "--skip-builtin-check"
      [ "${TASK_PLANNER_BUILTIN_ENFORCE:-}" = "off" ] && _attest_waiver_record DOWNGRADE "TASK_PLANNER_BUILTIN_ENFORCE=off"
      echo "[attest] WARN: 内置步骤门被显式跳过（--skip-builtin-check / TASK_PLANNER_BUILTIN_ENFORCE=off，须在交付报告披露）" >&2
    elif [ -f "$_ex_state" ]; then
      if ! grep -q '"id":"S0"\|"id": "S0"' "$_ex_state" 2>/dev/null; then
        echo "[attest] ✗ [builtin-step-gate] 有 plan-state 但缺少 section=builtin_steps/S0，拒绝锁定；请重建计划以注入内置步骤" >&2
        exit 1
      fi
      _bs_out="$(bash "$SCRIPT_DIR/sync-todos.sh" --check lock "$plan_dir" 2>&1)"; _bs_rc=$?
      if [ "$_bs_rc" -eq 0 ]; then
        echo "[builtin-step-gate] OK (lock)"
      else
        echo "[attest] ✗ 计划期内置步骤缺失,拒绝锁定: $_bs_out" >&2
        exit 1
      fi
    else
      echo "[builtin-step-gate] SKIP (无 plan-state.json，非活动计划)" >&2
    fi
    # [2026-10-17 task-v184-S4/P-09] 档位声明外部复核接线。
    # What: shell-out check-tier-consistency.sh 复核 plan_tier: standard/mini 自声明与 Rule 38.1
    #       体量判据（Phase 数/VC 数/S-unit 数/行数/scope 文件数，机器近似；含 execution_lane
    #       L0/L0-T 轻量通道复核）——自声明降档无外部复核=L0/mini 滥用入口（report §5 P-09）。
    # Why:  R1+report §5 P-09「复用 Rule 38.1 判据为单一 truth source 不新造阈值」——判定器
    #       内机器近似 38.1 四条件，本接线层 enforce=enforce 时 rc=1 即拒锁。档位: env
    #       TASK_PLANNER_TIER_CONSISTENCY_ENFORCE > config.json tier_consistency_enforce
    #       > enforce（结构类门 enforce 起步=task-v184 [align] 分档裁决：warn 档实证挡不住
    #       交付声称）。off=跳过；判定器缺失 fail-open 放行；rc=2 输入异常 fail-open；
    #       standard 声明不触发（无降档行为=无判定面，判定器自身 SKIP）。
    tc_tier="${TASK_PLANNER_TIER_CONSISTENCY_ENFORCE:-}"
    case "$tc_tier" in enforce|warn|off) ;; *)
      tc_tier="$(jq -r '.tier_consistency_enforce // .properties.tier_consistency_enforce.default // "enforce"' \
        "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../config.json" 2>/dev/null)" || tc_tier="enforce"
      case "$tc_tier" in enforce|warn|off) ;; *) tc_tier="enforce" ;; esac
    esac
    if [ "$tc_tier" != "off" ]; then
      tc_script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-tier-consistency.sh"
      if [ -f "$tc_script" ]; then
        bash "$tc_script" "$plan_dir"
        tc_rc=$?
        if [ "$tc_rc" -eq 2 ]; then
          echo "[attest] [tier-consistency] ⚠ 判定器输入异常 rc=2（fail-open 不阻断）" >&2
        elif [ "$tc_rc" -eq 1 ]; then
          if [ "$tc_tier" = "enforce" ]; then
            echo "[attest] ✗ [tier-consistency] 档位声明与体量不符（plan_tier 降档但体量达 standard 级），拒绝锁定(P-09/task-v184；降档 env TASK_PLANNER_TIER_CONSISTENCY_ENFORCE=warn)" >&2
            exit 1
          else
            echo "[attest] [tier-consistency] ⚠ 档位声明与体量不符（warn 档不阻断）" >&2
          fi
        fi
      else
        echo "[attest] [gate-degraded] check-tier-consistency.sh 缺失，P-09 门 fail-open 放行" >&2
      fi
    else
      # [2026-12-03 S3/A-3] off 生效使档位一致性门整段跳过（S22 规格偏差移交项），留痕可审计。
      _attest_waiver_record DOWNGRADE "TASK_PLANNER_TIER_CONSISTENCY_ENFORCE=off"
    fi
    # [2026-10-05 task-v131 S-unit P2-S3] Rule 51.1 需求原文区块门(审计 H-3 清账, 锁定面载体):
    # ① What: 非 mini 计划锁定前必含四锚——51.1 三锚(标题「## 🎯 用户需求原文」+ R 需求行 ≥1
    #   (正则 ^[[:space:]]*[-*][[:space:]]+\*\*R[0-9] 覆盖行首/缩进、- 或 * 号列表项的
    #   `**R1**` 形态)+ 「R→VC 映射」标题行)+ 第 4 锚「🧮 根源覆盖表」标题行
    #   (Rule 53.1 载体, critic P1-3 对称性修复: 根源覆盖表无锁定门 与 51.1 三锚不对称
    #   → 与三锚同 fail-closed 门控)。53.1 口径: 非结果级需求可写
    #   「不适用（非结果级）」声明, 但必须附定性理由——本门 grep 标题行「根源覆盖表」,
    #   该声明写在表格区/标题行之后, 区块在位即算通过(锚级检查, 声明内容合规性由
    #   53.1 条文侧 attest/终验把关, 不在此门做语义判定)。
    #   任一缺失 = 51.1/53.1「缺区块=计划无效」的机器化, fail-closed 拒绝锁定(exit 1)。
    # ② Why: 51.1 原文锚堵「绕过 init 手写计划」的转译漂移入口(判例: 一个月→72h, videop1 S15
    #   改写后全链绿灯); 第 4 锚堵同入口的 53.1 侧(结果级需求无全链工序审计=只修最显性层,
    #   51.3 口径 partial/uncovered); 本门为锁定面硬门(生成面=init-session.sh 注入已同任务落地),
    #   故不新增 --skip 逃生口——缺区块只能回炉补区块后重 attest(与「先哈希后写」纪律同向:
    #   门失败退出时不产生 .plan-attestation, 未获批内容不会被 hook 当事实源注入)。
    # ③ 位置: check-plan-dispatch → check-template-type 之后、锁定写入(哈希)之前(本文件
    #   注释口径「前置门」= 本四道可拒锁门, v132/Phase4 后另有窗口 lint 增强检查
    #   挂于四门之后/写锁之前, 不入 rejectable 门计数); mini 档(plan_tier: mini)整块豁免——
    #   轻量计划不做需求逐条抄录(与 FMEA mini 豁免 Rule 38.4① 同先例, 口径=全文 grep)。
    tier_flag="$(grep -qm1 'plan_tier: mini' "$plan_file" 2>/dev/null && printf mini || printf standard)"
    if [ "$tier_flag" = "mini" ]; then
      echo "[requirement-gate] INFO: plan_tier: mini 豁免(Rule 51.1 mini 档不要求需求原文区块, 同 FMEA mini 先例)"
    else
      req_msgs=""
      grep -q '^## 🎯 用户需求原文' "$plan_file" 2>/dev/null || req_msgs="${req_msgs}· 标题「## 🎯 用户需求原文」缺失"
      # [2026-10-05 task-v131 CR-fix P2-2] 原正则 `^- \*\*R[0-9]` 只认行首非缩进的 `- **R1**`
      # 形态, 注释自称覆盖「宽松 **R1**」形态不实(CR 实锤)。放宽为接受缩进与 * 号列表项:
      # `^[[:space:]]*[-*][[:space:]]+\*\*R[0-9]`(R1/R10 均命中, 原行为 缩进/星号形态被误拒)。
      grep -qE '^[[:space:]]*[-*][[:space:]]+\*\*R[0-9]' "$plan_file" 2>/dev/null || req_msgs="${req_msgs} · R 需求行(≥1, 正则 ^[[:space:]]*[-*][[:space:]]+\\*\\*R[0-9], 接受缩进与 * 号列表项)缺失"
      # [2026-10-05 task-v131 CR-fix P2-3] 「R→VC 映射」原为纯子串 grep `R→VC 映射`,
      # 正文任意提及即可满足(CR P2 弱化项)。升级为标题行锚 `^#{2,3}.*R→VC 映射`
      # (= ###/## 级标题行内含字样, 正文提及不再满足; 模板/注入脚手架/既有合规计划
      # 实测均匹配, 原行为 子串任意位置命中即过)。
      grep -qE '^#{2,3}.*R→VC 映射' "$plan_file" 2>/dev/null || req_msgs="${req_msgs} · 「R→VC 映射」标题行(^#{2,3})缺失（第 3 锚, CR P2-3 锚升级）"
      # [2026-10-05 task-v131 CR-fix P2-3] 第 4 锚「根源覆盖表」同升级为 ## 级标题行锚
      # `^##[^#].*根源覆盖表`(仅 ## 级, 排除 ### 及更深; 模板/注入脚手架/既有合规计划实测均匹配)。
      grep -qE '^##[^#].*根源覆盖表' "$plan_file" 2>/dev/null || req_msgs="${req_msgs} · 「🧮 根源覆盖表」## 标题行缺失（第 4 锚, Rule 53.1 载体；非结果级须写「不适用（非结果级）」+定性理由于表格区, 标题行在位即算在位）"
      if [ -n "$req_msgs" ]; then
        echo "[attest] ✗ 缺 Rule 51.1 用户需求原文区块或第 4 锚「🧮 根源覆盖表」（Rule 53.1 载体, critic P1-3 对称性修复）；mini 档豁免——先回炉补区块再锁定" >&2
        echo "[attest] ✗ 缺失锚:${req_msgs} (fail-closed 硬门, 无 --skip 逃生口; 补区块或声明 plan_tier: mini 后重 attest)" >&2
        exit 1
      fi
      echo "[attest] [requirement-gate] OK (Rule 51.1 三锚 + 第 4 锚「🧮 根源覆盖表」(Rule 53.1) 共四锚在位)"
    fi
    # [2026-11-26 task-spec-consumption-chain S11] Rule 51.15 规范基线门接线。
    # What: 在四锚 requirement-gate 之后 shell-out 同目录 check-spec-baseline.sh <plan-dir>：
    #       rc=0 → OK 行；rc=1 → fail-closed 拒锁（输出首条失败原因）；rc=2 → 输入缺失 SKIPPED。
    # Why:  S4 判定器已能机器判「规范是否在计划期逐条处置/验真」，此前无消费者=文本承诺仍可锁定；
    #       与 FMEA/goal 门同构接到锁定面，堵「无基线/无扫描收据仍获批」入口。MK1 四锚块零改动且
    #       无 --skip（本门是独立后置门）；判定器缺失对齐既有 [gate-degraded] 先例 SKIPPED 放行。
    if [ -n "$skip_spec" ]; then
      # [2026-12-03 S3/A-3] 显式跳过留痕（kind=SKIP，via=参数名）；WARN 文案与 rc 不变。
      _attest_waiver_record SKIP "--skip-spec-gate"
      echo "[attest] WARN: --skip-spec-gate 跳过规范基线门(Rule 51.15, 须在交付报告披露)" >&2
    else
      _sb_script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-spec-baseline.sh"
      if [ -f "$_sb_script" ]; then
        _sb_out="$(mktemp "${TMPDIR:-/tmp}/attest-spec-baseline.XXXXXX")"
        bash "$_sb_script" "$plan_dir" > "$_sb_out"; _sb_rc=$?
        case "$_sb_rc" in
          0)
            cat "$_sb_out"
            echo "[attest] [spec-baseline] OK (Rule 51.15)"
            ;;
          1)
            # 判定器 stdout/stderr 双写失败行；仅取首条原因，避免重复整段噪声。
            _sb_first="$(grep -m1 '\[spec-baseline\] ✗' "$_sb_out" 2>/dev/null || true)"
            rm -f "$_sb_out"
            echo "[attest] ✗ [spec-baseline] 拒绝锁定（Rule 51.15）: ${_sb_first:-判定器未给出具体原因}" >&2
            exit 1
            ;;
          2)
            echo "[attest] [spec-baseline] SKIPPED (输入缺失 rc=2；规范基线检查未运行)" >&2
            ;;
          *)
            echo "[attest] [spec-baseline] SKIPPED (判定器异常 rc=$_sb_rc；规范基线检查未运行)" >&2
            ;;
        esac
        rm -f "$_sb_out"
      else
        echo "[attest] [gate-degraded] check-spec-baseline.sh 缺失，规范基线门 SKIPPED（Rule 51.15 门未运行）" >&2
      fi
    fi
    # [2026-10-14 task-v173] Rule 84.1 VC 可执行性门（attest 前置硬门；创建任务时须写好验证规则与脚本）:
    # 校验 plan_dir/verification.md 的 VC 条目每条含可执行验证命令（非占位）。
    # What: ①verification.md 存在 ②VC 条目数≥1 ③每条 VC 对应非占位 Verify command 行。
    # Why : 用户 2026-10-14 裁决「创建任务时须写验证规则和脚本」——计划期拒锁可执行性缺口的 VC，
    #        堵「描述性 VC 占位通过计划确认」的入口（与 51.1 需求锚、66.5 goal 门同 fail-closed 档）。
    # 档位: env TASK_PLANNER_VC_ENFORCE > config.json vc_gate_enforce.default > enforce（默认 fail-closed，
    #        与 51.1/66.5 同档；存量计划 attest 前须补 VC 命令或 --skip-vc-check 逃生）；mini 档降 warn。
    if [ -z "$skip_vc" ]; then
      resolve_vc_tier() {
        local m="${TASK_PLANNER_VC_ENFORCE:-}"
        case "$m" in enforce|warn|off) printf '%s' "$m"; return 0 ;; esac
        # env-only 开关（Rule 84.6 零新 config 键，对齐 64.6/80.6 env-only 先例）：
        # 禁读 config.json 的 vc_gate_enforce——该键属终验 VC-GATE（task-v065），复用会两门档位串扰。
        # 默认 enforce（fail-closed，与 51.1/66.5 同档）。
        printf 'enforce'
      }
      VCTIER="$(resolve_vc_tier)"
      [ "$tier_flag" = "mini" ] && [ "$VCTIER" = "enforce" ] && VCTIER="warn"
      if [ "$VCTIER" != "off" ]; then
        vfile="$plan_dir/verification.md"
        if [ ! -f "$vfile" ]; then
          if [ "$VCTIER" = "enforce" ]; then
            echo "[attest] ✗ verification.md 缺失,拒绝锁定(Rule 84.1 创建任务须写验证规则);补 verification.md(VC 表含可执行命令)后重 attest 或紧急 --skip-vc-check(须在交付报告披露)" >&2
            exit 1
          else
            echo "[attest] [vc-gate] WARNING: verification.md 缺失(warn 档不阻断; TASK_PLANNER_VC_ENFORCE=enforce 可升级)" >&2
          fi
        else
          # [2026-11-25 task-json-template P4] What: VC 计数 JSON-first —— plan-state.json 的 vcs
          #   非空时以 `planctl get --section vcs` 为唯一计数权威（id 去重计总数，command 非空且非
          #   模板占位计可执行数）；无 JSON / JSON 无 vcs 数据时才走下方 MD 正则回退。
          # Why:  P1 已把 verification.md 变派生视图，手改 MD 勾选/命令不能再决定锁定门计数；
          #   JSON 存在但读取失败 = fail-closed 拒锁，禁静默回退 MD。
          vc_json_total=0
          vc_json_ok=0
          if [ -f "$plan_dir/plan-state.json" ] && [ -f "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/planctl.py" ]; then
            _vcj_py="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/planctl.py"
            _vcj_err="$(mktemp "${TMPDIR:-/tmp}/attest-vc-json.XXXXXX")"
            _vcj_out="$(mktemp "${TMPDIR:-/tmp}/attest-vc-count.XXXXXX")"
            python3 "$_vcj_py" get --plan-dir "$plan_dir" --section vcs > "$_vcj_out" 2>"$_vcj_err"; _vcj_rc=$?
            _vcj_counts="$(python3 - "$_vcj_out" <<'PYEOF'
import json, sys
try:
    vcs = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception as exc:
    print(f"[attest] [vc-gate] JSON 权威源解析失败: {exc}", file=sys.stderr)
    sys.exit(1)
if not isinstance(vcs, list):
    print("[attest] [vc-gate] JSON vcs 必须是 array", file=sys.stderr)
    sys.exit(1)
placeholders = ("must be runnable", "runnable command", "path+key-line",
                "diff/evidence", "bash command OR", "path + key")
total = ok = 0
seen = set()
for v in vcs:
    if not isinstance(v, dict):
        continue
    vid = str(v.get("id") or "")
    if not vid or vid in seen:
        continue
    seen.add(vid)
    total += 1
    cmd = str(v.get("command") or "").strip()
    if cmd and not any(p in cmd for p in placeholders):
        ok += 1
print(f"{total} {ok}")
PYEOF
)"
            _vcj_parse_rc=$?
            if [ "$_vcj_rc" -eq 0 ] && [ "$_vcj_parse_rc" -eq 0 ]; then
              read -r vc_json_total vc_json_ok <<< "$_vcj_counts"
            else
              echo "[attest] ✗ VC-GATE JSON 权威源不可读（rc=$_vcj_rc / parse=$_vcj_parse_rc: $(<"$_vcj_err")），拒锁；禁回退 MD" >&2
              exit 1
            fi
            rm -f "$_vcj_err" "$_vcj_out"
          fi
          if [ "${vc_json_total:-0}" -gt 0 ]; then
            vc_total="$vc_json_total"
            vc_cmd_ok="$vc_json_ok"
            echo "[attest] [vc-gate] JSON 权威源计数: $vc_total 条 VC / $vc_cmd_ok 条含可执行命令"
          else
          # [2026-11-22 task-template-json-compat-20261122] What: VC 计数兼容 planctl render 表格格式。
          # Why: render verification.md 输出 `| VC-1 | pass | criterion | command | ... |`，
          #   旧判据只认 `- [ ] VC-N` + `**Verify command**:` → vc_total=0 静默放行（P0-c 假绿）。
          #   两格式相加：存量 checklist 计划无表格(表计 0)、render 计划无 checklist(list 计 0)，互不干扰。
          #   command 列=表格第 4 数据列（awk -F'|' 的 $5），非空且非占位即计。
          vc_total_old="$(grep -cE '^[[:space:]]*- \[[ xX]\] VC-[0-9]+' "$vfile" || true)"
          vc_cmd_ok_old="$(grep -E '^[[:space:]]*\*\*Verify command\*\*:[[:space:]]*[^[:space:]]' "$vfile" | grep -cvE 'must be runnable|runnable command|path\+key-line|diff/evidence|bash command OR' || true)"
          vc_total_tbl="$(grep -cE '^\|[[:space:]]*VC-[0-9]+' "$vfile" || true)"
          vc_cmd_ok_tbl="$(awk -F'|' '/^\|[[:space:]]*VC-[0-9]+/ { cmd=$5; gsub(/^[[:space:]]+|[[:space:]]+$/, "", cmd); if (cmd != "" && cmd !~ /^(must be runnable|runnable command|path\+key-line|diff\/evidence|bash command OR)/) n++ } END { print n+0 }' "$vfile")"
          vc_total=$(( ${vc_total_old:-0} + ${vc_total_tbl:-0} ))
          vc_cmd_ok=$(( ${vc_cmd_ok_old:-0} + ${vc_cmd_ok_tbl:-0} ))
          fi  # JSON-first 分支结束：仅无 JSON vcs 数据时走 MD 正则回退
          if [ "${vc_total:-0}" -eq 0 ]; then
            echo "[attest] [vc-gate] ⚠ verification.md 无 VC 条目(Rule 84.3: standard≥5/mini≥2);按档位处置" >&2
          elif [ "${vc_cmd_ok:-0}" -lt "${vc_total}" ]; then
            if [ "$VCTIER" = "enforce" ]; then
              echo "[attest] ✗ $vc_total 条 VC 中仅 $vc_cmd_ok 条含可执行验证命令,拒绝锁定(Rule 84.1);补齐 Verify command 字段后重 attest 或紧急 --skip-vc-check(须在交付报告披露)" >&2
              exit 1
            else
              echo "[attest] [vc-gate] WARNING: $vc_total 条 VC 中仅 $vc_cmd_ok 条含可执行验证命令(warn 档不阻断)" >&2
            fi
          else
            echo "[attest] [vc-gate] OK: $vc_total 条 VC 全部含可执行验证命令(Rule 84.1)"
          fi
          # [2026-10-17 task-v184-S1/P-02] VC 非真空接线（general-purpose 三投执行；code-assistant 两投停摆判例）。
          # What: shell-out check-vc-nonvacuous.sh 补判「命令是否真空」（true/echo ok 类未引用产出物）——
          #       上方 VC-GATE 计数只判「有命令」，真空命令全链通过=审计确认漏检类①（report §3.1/§5 P-02）。
          # Why:  检测器发货即死教训（report §5.1 修订 3）——v183 只落判定器未接线，本批接线=使其在
          #       计划锁定期自动生效（用户 R1「主动发现」）。档位: env TASK_PLANNER_VC_NONVACUOUS_ENFORCE
          #       > config.json vc_nonvacuous_enforce > enforce（结构类门 enforce 起步=task-v184 [align] 分档
          #       裁决：warn 档实证挡不住交付声称）。off=跳过；判定器缺失 fail-open 放行；rc=2 输入异常
          #       fail-open；mini 档不降档（结构判定与体量无关，判定器对无判定面自身 SKIP）。
          vnv_tier="${TASK_PLANNER_VC_NONVACUOUS_ENFORCE:-}"
          case "$vnv_tier" in enforce|warn|off) ;; *)
            vnv_tier="$(jq -r '.vc_nonvacuous_enforce // .properties.vc_nonvacuous_enforce.default // "enforce"' \
              "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../config.json" 2>/dev/null)" || vnv_tier="enforce"
            case "$vnv_tier" in enforce|warn|off) ;; *) vnv_tier="enforce" ;; esac
          esac
          if [ "$vnv_tier" != "off" ]; then
            vnv_script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-vc-nonvacuous.sh"
            if [ -f "$vnv_script" ]; then
              bash "$vnv_script" "$plan_dir"
              vnv_rc=$?
              if [ "$vnv_rc" -eq 2 ]; then
                echo "[attest] [vc-nonvacuous] ⚠ 判定器输入异常 rc=2（fail-open 不阻断）" >&2
              elif [ "$vnv_rc" -eq 1 ]; then
                if [ "$vnv_tier" = "enforce" ]; then
                  echo "[attest] ✗ [vc-nonvacuous] 存在真空 Verify command（true/echo ok 类未引用本 VC 产出物），拒绝锁定(P-02/task-v184；降档 env TASK_PLANNER_VC_NONVACUOUS_ENFORCE=warn)" >&2
                  exit 1
                else
                  echo "[attest] [vc-nonvacuous] ⚠ 存在真空 Verify command（warn 档不阻断）" >&2
                fi
              fi
            else
              echo "[attest] [gate-degraded] check-vc-nonvacuous.sh 缺失，P-02 门 fail-open 放行" >&2
            fi
          else
            # [2026-12-03 S3/A-3] off 生效使该子门不运行，留痕可审计；门判定与文案不变。
            _attest_waiver_record DOWNGRADE "TASK_PLANNER_VC_NONVACUOUS_ENFORCE=off"
          fi
          # [2026-10-17 task-v184-S2/P-08] R→VC 双向覆盖接线。
          # What: shell-out check-rvc-coverage.sh 补判 R 行与「R→VC 映射」表双向覆盖——上方 VC-GATE
          #       只管 VC 自身质量，映射完整性靠模型自觉=审计漏检类②（report §5 P-08）。
          # Why:  R1 主动发现+report §5 P-08 落地方式——v183 只落判定器未接线，本批接线=使其在
          #       计划锁定期自动生效。档位: env TASK_PLANNER_RVC_COVERAGE_ENFORCE > config.json
          #       rvc_coverage_enforce > enforce（结构类门 enforce 起步=task-v184 [align] 分档裁决：
          #       warn 档实证挡不住交付声称）。off=跳过；判定器缺失 fail-open 放行；rc=2 输入异常
          #       fail-open；mini 档不降档（结构判定与体量无关，判定器对无判定面自身 SKIP）。
          rvc_tier="${TASK_PLANNER_RVC_COVERAGE_ENFORCE:-}"
          case "$rvc_tier" in enforce|warn|off) ;; *)
            rvc_tier="$(jq -r '.rvc_coverage_enforce // .properties.rvc_coverage_enforce.default // "enforce"' \
              "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../config.json" 2>/dev/null)" || rvc_tier="enforce"
            case "$rvc_tier" in enforce|warn|off) ;; *) rvc_tier="enforce" ;; esac
          esac
          if [ "$rvc_tier" != "off" ]; then
            rvc_script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-rvc-coverage.sh"
            if [ -f "$rvc_script" ]; then
              bash "$rvc_script" "$plan_dir"
              rvc_rc=$?
              if [ "$rvc_rc" -eq 2 ]; then
                echo "[attest] [rvc-coverage] ⚠ 判定器输入异常 rc=2（fail-open 不阻断）" >&2
              elif [ "$rvc_rc" -eq 1 ]; then
                if [ "$rvc_tier" = "enforce" ]; then
                  echo "[attest] ✗ [rvc-coverage] R→VC 映射缺口（存在未被任何 VC 覆盖的 R 行或 VC 无 R 溯源），拒绝锁定(P-08/task-v184；降档 env TASK_PLANNER_RVC_COVERAGE_ENFORCE=warn)" >&2
                  exit 1
                else
                  echo "[attest] [rvc-coverage] ⚠ R→VC 映射缺口（warn 档不阻断）" >&2
                fi
              fi
            else
              echo "[attest] [gate-degraded] check-rvc-coverage.sh 缺失，P-08 门 fail-open 放行" >&2
            fi
          else
            # [2026-12-03 S3/A-3] off 生效使该子门不运行，留痕可审计；门判定与文案不变。
            _attest_waiver_record DOWNGRADE "TASK_PLANNER_RVC_COVERAGE_ENFORCE=off"
          fi
          # [2026-10-17 task-v184-S3/P-03] 计划步骤占位符接线。
          # What: shell-out check-step-placeholders.sh 补判 Phases 段步骤行的硬占位符（TBD/待定类）
          #       与软模糊词（「优化一下」类）——上方门链只看结构不看步骤可执行性=审计漏检类③
          #       （report §5 P-03）。
          # Why:  R1+report §5 P-03「接线 attest-plan.sh 锁定门链+硬占位 enforce/软模糊 warn
          #       分档」——判定器内分档，本接线层 enforce=enforce 时 rc=1 即拒锁。档位: env
          #       TASK_PLANNER_STEP_PLACEHOLDER_ENFORCE > config.json step_placeholder_enforce
          #       > enforce（结构类门 enforce 起步=task-v184 [align] 分档裁决：warn 档实证挡不住
          #       交付声称）。off=跳过；判定器缺失 fail-open 放行；rc=2 输入异常 fail-open；
          #       mini 档不降档（结构判定与体量无关，判定器对无判定面自身 SKIP）。
          sp_tier="${TASK_PLANNER_STEP_PLACEHOLDER_ENFORCE:-}"
          case "$sp_tier" in enforce|warn|off) ;; *)
            sp_tier="$(jq -r '.step_placeholder_enforce // .properties.step_placeholder_enforce.default // "enforce"' \
              "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../config.json" 2>/dev/null)" || sp_tier="enforce"
            case "$sp_tier" in enforce|warn|off) ;; *) sp_tier="enforce" ;; esac
          esac
          if [ "$sp_tier" != "off" ]; then
            sp_script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-step-placeholders.sh"
            if [ -f "$sp_script" ]; then
              bash "$sp_script" "$plan_dir"
              sp_rc=$?
              if [ "$sp_rc" -eq 2 ]; then
                echo "[attest] [step-placeholder] ⚠ 判定器输入异常 rc=2（fail-open 不阻断）" >&2
              elif [ "$sp_rc" -eq 1 ]; then
                if [ "$sp_tier" = "enforce" ]; then
                  echo "[attest] ✗ [step-placeholder] 存在不可执行步骤（硬占位符 TBD/待定类或软模糊词无锚），拒绝锁定(P-03/task-v184；降档 env TASK_PLANNER_STEP_PLACEHOLDER_ENFORCE=warn)" >&2
                  exit 1
                else
                  echo "[attest] [step-placeholder] ⚠ 存在不可执行步骤（warn 档不阻断）" >&2
                fi
              fi
            else
              echo "[attest] [gate-degraded] check-step-placeholders.sh 缺失，P-03 门 fail-open 放行" >&2
            fi
          else
            # [2026-12-03 S3/A-3] off 生效使该子门不运行，留痕可审计；门判定与文案不变。
            _attest_waiver_record DOWNGRADE "TASK_PLANNER_STEP_PLACEHOLDER_ENFORCE=off"
          fi
        fi
      else
        # [2026-12-03 S3/A-3] off 生效使 VC 门整段不运行，留痕可审计；门判定与文案不变。
        _attest_waiver_record DOWNGRADE "TASK_PLANNER_VC_ENFORCE=off"
      fi
    else
      # [2026-12-03 S3/A-3] 显式跳过留痕（kind=SKIP，via=参数名）；WARN 文案与 rc 不变。
      _attest_waiver_record SKIP "--skip-vc-check"
      echo "[attest] WARN: --skip-vc-check 跳过 VC 可执行性门(Rule 84.1, 须在交付报告披露)" >&2
    fi
    # [2026-09-16 task-v075 P4 B1] FMEA 门控(v063 fmea_enforce 首次消费; 与 check-complete.sh 终验双点):
    # 档位解析(挂载范式照抄上方 resolve_template_tier 段 :77-100):
    #   env TASK_PLANNER_FMEA_ENFORCE > config.json fmea_enforce.default > warn(jq 缺失回退 warn+一行说明)
    # off=完全跳过无输出; warn=失败打 [fmea-gate] ⚠ 后继续锁定; enforce=打 [fmea-gate] ✗ 后 exit 1
    # 校验对象=被 attest 的 task_plan.md:
    #   ① 含「📊 FMEA」段标题(固定锚 grep「FMEA 预演」)且 RPN 表数据行 ≥1
    #      (数据行=以 | 开头且第 6 数据列可解析为纯数字; 表头行第 6 列=RPN 表头文本、
    #       分隔行=短横线均不可解析, 天然排除; awk -F'|' 下 $7=第 6 数据列)
    #   ② RPN 数值 >100 的数据行, 其第 7 数据列(预设兜底动作)trim 后非空(KQ2 定死口径)
    # legacy 计划(无 `- **Executor:**` 行)对齐 check-plan-dispatch.sh:37-40 fail-open 先例 → 跳过
    # check-fmea-gate <plan>: 0=通过/不适用; 1=违规(stdout 列明违规行); 2=无 FMEA 段或数据行=0
    check-fmea-gate() {
      local pf="$1"
      grep -q 'FMEA 预演' "$pf" 2>/dev/null || { echo "无「📊 FMEA 预演」段标题"; exit 2; }
      local datanum=0
      local badlines=""
      local ln rpn fb
      while IFS= read -r ln; do
        [ -n "$ln" ] || continue
        rpn="$(printf '%s\n' "$ln" | awk -F'|' '{v=$7; gsub(/^[ \t]+|[ \t]+$/, "", v); print v}')"
        case "$rpn" in (*[!0-9]*|'') continue ;; esac
        datanum=$((datanum + 1))
        if [ "$rpn" -gt 100 ]; then
          fb="$(printf '%s\n' "$ln" | awk -F'|' '{v=$8; gsub(/^[ \t]+|[ \t]+$/, "", v); print v}')"
          [ -z "$fb" ] && badlines="${badlines}RPN=${rpn}(兜底动作列空) "
        fi
      done < <(grep '^|' "$pf" 2>/dev/null)
      [ "$datanum" -ge 1 ] || { echo "RPN 表数据行=0(须 ≥1)"; exit 2; }
      [ -n "$badlines" ] && { echo "RPN>100 行缺预设兜底: ${badlines% }"; exit 1; }
      return 0
    }
    if [ -n "$skip_fmea" ]; then
      # [2026-12-03 S3/A-3] 显式跳过留痕（kind=SKIP，via=参数名）；SKIPPED 文案与 rc 不变。
      _attest_waiver_record SKIP "--skip-fmea-check"
      echo "[fmea-gate] SKIPPED (--skip-fmea-check 逃生, fmea_enforce 门控被跳过, 须在交付报告披露)"
    else
      fcfg="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../config.json"
      resolve_fmea_tier() {
        local m="${TASK_PLANNER_FMEA_ENFORCE:-}"
        case "$m" in enforce|warn|off) printf '%s' "$m"; return 0 ;; esac
        if command -v jq >/dev/null 2>&1 && [ -f "$fcfg" ]; then
          m="$(jq -r '.properties.fmea_enforce.default // "warn"' "$fcfg" 2>/dev/null)" || m=""
        fi
        case "$m" in enforce|warn|off) printf '%s' "$m" ;; *) printf 'warn' ;; esac
      }
      FTIER="$(resolve_fmea_tier)"
      if [ "$FTIER" != "off" ]; then
        if ! grep -qE '^- \*\*Executor:\*\*' "$plan_file" 2>/dev/null; then
          # [2026-09-16 task-v075 P4] legacy fail-open(对齐 check-plan-dispatch.sh:37-40 先例)
          : # legacy 计划无 FMEA 段 = 旧模板, 跳过门控
        else
          fmea_msgs="$(check-fmea-gate "$plan_file" 2>/dev/null)"; fmea_rc=$?
          case "$fmea_rc" in
            0)
              echo "[fmea-gate] OK (fmea_enforce=$FTIER)"
              ;;
            2)
              # [2026-09-20 task-v086 P2-S3 Rule 38.4①] mini 档 FMEA 豁免: RC=2=无「FMEA 预演」段或
              # RPN 表数据行=0 → mini 计划直接视为通过(打 SKIP 行); 非 mini 走下方 *) 原逻辑零改动;
              # RC=1(有 FMEA 段但违规, mini 填了就得合规)不豁免仍走 *)
              if grep -qm1 'plan_tier: mini' "$plan_file" 2>/dev/null; then
                echo "[fmea-gate] MINI-TIER SKIP (plan_tier: mini 豁免, Rule 38.4①)"
              else
                if [ "$FTIER" = "enforce" ]; then
                  echo "[fmea-gate] ✗ $fmea_msgs" >&2
                  echo "[fmea-gate] ✗ FMEA 门控失败,拒绝锁定(fmea_enforce=enforce; 补 FMEA 数据行/兜底或紧急 --skip-fmea-check)" >&2
                  exit 1
                else
                  echo "[fmea-gate] ⚠ $fmea_msgs (warn 档不阻断: TASK_PLANNER_FMEA_ENFORCE=enforce 或 config.json fmea_enforce=enforce 可升级; 紧急 --skip-fmea-check)" >&2
                fi
              fi
              ;;
            *)
              if [ "$FTIER" = "enforce" ]; then
                echo "[fmea-gate] ✗ $fmea_msgs" >&2
                echo "[fmea-gate] ✗ FMEA 门控失败,拒绝锁定(fmea_enforce=enforce; 补 FMEA 数据行/兜底或紧急 --skip-fmea-check)" >&2
                exit 1
              else
                echo "[fmea-gate] ⚠ $fmea_msgs (warn 档不阻断: TASK_PLANNER_FMEA_ENFORCE=enforce 或 config.json fmea_enforce=enforce 可升级; 紧急 --skip-fmea-check)" >&2
              fi
              ;;
          esac
        fi
      else
        # [2026-12-03 S3/A-3] off 生效使 FMEA 门整段不运行，留痕可审计；门判定与文案不变。
        _attest_waiver_record DOWNGRADE "TASK_PLANNER_FMEA_ENFORCE=off"
      fi
    fi
    # [2026-10-04 task-v128 D3] Rule 编号查重段(Rule 20.6, fail-open):
    # 全仓计划锁定入口, 稳定性优先 —— rule-reserve.sh 缺失 / 查重失败 / 账本损坏
    # → 打印 SKIPPED 并继续锁定(knowledge-brief §4-1, 禁阻断全仓 attest)。
    # 解析 new_rule 两种声明形态(对齐 check-template-type.sh 三形态先例 :20-30):
    #   ① HTML 注释 `<!-- new_rule: <N> -->` ② 配置表行 `| `new_rule` | <N> |`
    # 值为 none/缺失 → 整段跳过零输出(F4 逐字节 diff 零硬门, 老计划行为不变)
    new_rule="$(grep -m1 -oE '<!--[[:space:]]*new_rule:[[:space:]]*[A-Za-z0-9-]+' "$plan_file" 2>/dev/null | sed 's/.*new_rule:[[:space:]]*//')"
    if [ -z "$new_rule" ]; then
      new_rule="$(grep -m1 -E '^[[:space:]]*\|[[:space:]]*`?new_rule`?' "$plan_file" 2>/dev/null | awk -F'|' '{gsub(/[[:space:]`]/, "", $3); print $3}')"
    fi
    case "$new_rule" in
      ''|none|None|NONE|留空)
        : # 未声明/显式 none → 零输出(F4)
        ;;
      *[!0-9]*)
        echo "[rule-reserve] SKIPPED (new_rule 解析失败: '${new_rule}', fail-open 继续, Rule 20.6)" >&2
        ;;
      *)
        rr="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/rule-reserve.sh"
        if [ ! -f "$rr" ]; then
          echo "[rule-reserve] SKIPPED (rule-reserve.sh 缺失, fail-open 继续, Rule 20.6)" >&2
        else
          rr_task="$(basename "$plan_dir")"
          # 账本路径 env 透传: RULE_RESERVE_LEDGER 由调用方设置(测试台阶=/tmp 临时账本),
          # 未设置时 rule-reserve.sh 走 CWD 祖先 plans/ 解析三级链(D2 契约)
          rr_out="$(bash "$rr" check "$new_rule" 2>&1)"; rr_rc=$?
          # check 非 0 且输出无「rule <N>」持有人行 = 查重自身失败(账本损坏/路径解析失败) → fail-open
          if [ "$rr_rc" -ne 0 ] && ! printf '%s\n' "$rr_out" | grep -q "rule ${new_rule}"; then
            echo "[rule-reserve] SKIPPED (查重失败 fail-open: ${rr_out:-无输出}, Rule 20.6)" >&2
          else
            case "$rr_rc" in
              0)
                # 空闲 → 自动登记(D3 ③)
                rr_rev="$(bash "$rr" reserve "$new_rule" "$rr_task" 2>&1)"; rr_rev_rc=$?
                if [ "$rr_rev_rc" -eq 0 ]; then
                  echo "[rule-reserve] INFO: rule ${new_rule} 空闲 → 自动登记 (task=${rr_task}, 账本见 rule-reserve.sh)"
                else
                  # 登记自身失败(竞态被他人抢占等) → fail-open 不阻断
                  echo "[rule-reserve] SKIPPED (登记失败 fail-open: ${rr_rev:-无输出})" >&2
                fi
                ;;
              3)
                # 被持有(D3 ④/⑤): 持有人=本任务 → INFO 已登记(幂等, 含 contested 本任务在 claimants);
                # 他人持有/contested → WARN + next 建议, 默认不阻断
                if printf '%s\n' "$rr_out" | grep -qE "held by ${rr_task}[[:space:]]*\(|contested\[[^]]*${rr_task}"; then
                  echo "[rule-reserve] INFO: rule ${new_rule} 已由本任务登记/持有 (${rr_out}; task=${rr_task})"
                else
                  rr_next="$(bash "$rr" next 2>/dev/null)"
                  echo "[rule-reserve] WARN: ${rr_out} (task=${rr_task}; 建议改号 next=${rr_next:-?}; 默认不阻断, TASK_PLANNER_RULE_RESERVE_STRICT=1 可阻断)" >&2
                  if [ "${TASK_PLANNER_RULE_RESERVE_STRICT:-0}" = "1" ]; then
                    echo "[attest] ✗ Rule 编号冲突: new_rule=${new_rule} 被持有/contested, 拒绝锁定 (Rule 20.6, TASK_PLANNER_RULE_RESERVE_STRICT=1; 改号或用 \`rule-reserve.sh next\` 取建议号后重 attest)" >&2
                    exit 2
                  fi
                fi
                ;;
              *)
                # 非 0/3 的异常退出码(用法/IO 等) → fail-open
                echo "[rule-reserve] SKIPPED (rule-reserve.sh check exit ${rr_rc}: ${rr_out:-无输出}, fail-open 继续, Rule 20.6)" >&2
                ;;
            esac
          fi
        fi
        ;;
    esac
    # [2026-10-05 task-v132/Phase4 ALIGN-P1a+CR-P2b] 窗口口径 lint 接线（Rule 51.7「重建派发前重过
    # attest/dispatch 门（含窗口口径 lint）」的机器落地）:
    # ① What: 四道前置门（dispatch/template/51.1 requirement/FMEA）全部通过后、锁定写入(哈希)之前,
    #   调用 check-window-consistency.sh <plan-dir>（通用窗口口径一致性 lint, Rule 51.1a/51.7 G2）;
    #   lint 输出警报（跨族口径冲突）时按 warn 档打 [window-lint] 警告行、不阻断锁定（fail-open）——
    #   lint 的 exit 码只影响提示、不拒锁（同上方 FMEA 门 warn 档先例「warn 档不阻断」范式）;
    #   脚本缺失 / 无输出 → 静默（零行, 无警报可打故不打 SKIPPED 行）。
    #   需求锚 R2 判定口径: 该 lint 是增强检查非前置依赖（lint 头注释「无证据无指控」同向）,
    #   51.7 条文声称的「窗口口径 lint 门」落地为 warn 级=警报留痕供人复核, 不升级拒锁语义。
    # ② Why: 51.7 原文承诺运行期门控但代码无调用点（CR P2-CR-3「孤立机制」实锤: lint 仅 selftest
    #   可达, 生产链路永不自动运行）; 本接线使 G2 窗口口径保护在每次锁定自动运行。挂点选
    #   「四门后/写锁前」= 被 lint 的计划内容恰是即将被哈希固化的版本, 警报与固化内容一一对应。
    # ③ 位置: 本段（51.1 需求区块门 + FMEA 门之后、下方 hash= 哈希取用之前）;
    #   与「先哈希后写」纪律不冲突——lint 零写入零副作用, 仅读计划+载荷出警报行。
    wcl="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-window-consistency.sh"
    if [ -f "$wcl" ]; then
      wl_out="$(bash "$wcl" "$plan_dir" 2>/dev/null)" || true
      if printf '%s\n' "$wl_out" | grep -q '⚠'; then
        printf '%s\n' "$wl_out" | grep '⚠' >&2
        echo "[attest] [window-lint] 警告: 窗口口径跨族冲突（Rule 51.7 G2, 增强检查 warn 级不拒锁——重建派发/修正口径前重跑 check-window-consistency.sh 复核; 锁定照常继续）" >&2
      fi
    fi
    # [2026-11-17 task-auditgate-machine-20261116] 计划审计门机器强门接线（Rule 109.8; CA-8; R1-R8 八轮审计迭代收敛后落刀）:
    # ① What: 四道前置门+窗口 lint 之后、锁定哈希取用之前，调用独立判定器 check-plan-audit-gate.sh
    #    <plan-dir>（末段 [plan-audit-RN] 锚定 APPROVED+最小形态三 token+lane/skip 判定; rc 0/1/2）。
    # ② Why: 「未经审计的产出禁交用户」的锁定时机器硬校验（Rule 109 audit-before-delivery attest 面）——
    #    enforce 阶梯 env-only TASK_PLANNER_AUDIT_GATE_ENFORCE（enforce/warn/off; 零新 config 键 R1 F3 同族）:
    #    enforce=rc1 拒锁不写锁（子 shell exit 1 → 主 shell 不写缓存）; warn（**默认档**, 首版起步——
    #    存量 standard/L1 无留痕计划不被立即锁死, 交付披露登记迁移）=透传警告行不阻断; off=SKIP 行跳过。
    #    --skip-audit-check=L1+ 唯一逃生（WARN+交付披露; [plan-audit-skip] 自声明对 L1+ 无效已由 checker 拒）。
    # ③ 位置: 与 window-lint 同语义（被哈希固化的内容与门结果一一对应）; checker 输入=progress.md 审计留痕,
    #    cksum 已纳 sha256(progress.md) → 「先拒后准」场景必失效缓存（R7 Q-2/CA-8）。
    # ④ 聚合边界仅认 H2 `## `——审计段后随块必须用 H2 标题（H3/粗体则约束静默退化, R7 Q-1 前提, checker 头注释同登记）。
    agc="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-plan-audit-gate.sh"
    if [ -n "$skip_audit" ]; then
      # [2026-12-03 S3/A-3] 显式跳过留痕（kind=SKIP，via=参数名）；WARN 文案与 rc 不变。
      _attest_waiver_record SKIP "--skip-audit-check"
      echo "[attest] [audit-gate] WARN: 已显式跳过审计门（--skip-audit-check）——交付须披露" >&2
    elif [ "${TASK_PLANNER_AUDIT_GATE_ENFORCE:-warn}" = "off" ]; then
      # [2026-11-17 CR 修复 N-2] off 档=显式 SKIP 行且不调 checker（原实现 off 落入 warn 分支致文案误标）
      # [2026-12-03 S3/A-3] off 生效=降级放行，留痕可审计；SKIP 文案与 rc 不变。
      _attest_waiver_record DOWNGRADE "TASK_PLANNER_AUDIT_GATE_ENFORCE=off"
      echo "[attest] [audit-gate] SKIP (TASK_PLANNER_AUDIT_GATE_ENFORCE=off)" >&2
    elif [ -f "$agc" ]; then
      ag_out="$(bash "$agc" "$plan_dir" 2>&1)" && ag_rc=0 || ag_rc=$?
      if [ "$ag_rc" -eq 2 ]; then
        # [2026-11-17 CR 修复 W-1] enforce 档下 rc2（证据缺失/不可读）同拒锁——审计证据被删不得借
        # 「IO 异常 fail-open」旁路写锁（critic 实测: enforce+删 progress.md 曾 rc=0 照常写锁）;
        # warn 档维持 fail-open 透传（R7 Q-2 契约面=checker 语义不变, 本分支只改 attest 侧档位处理）。
        printf '%s\n' "$ag_out" >&2
        if [ "${TASK_PLANNER_AUDIT_GATE_ENFORCE:-warn}" = "enforce" ]; then
          echo "[attest] [audit-gate] 拒锁: 判定器输入异常且 enforce 档——审计证据缺失不得旁路（补全 progress.md 审计留痕或显式 --skip-audit-check）" >&2
          exit 1
        fi
      elif [ "$ag_rc" -eq 1 ] && [ "${TASK_PLANNER_AUDIT_GATE_ENFORCE:-warn}" = "enforce" ]; then
        printf '%s\n' "$ag_out" >&2
        echo "[attest] [audit-gate] 拒锁: 计划审计门未达标（TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce）——先过 critic 独立审计并由主进程登记 [plan-audit-RN] APPROVED 留痕, 或显式 --skip-audit-check（须披露）" >&2
        exit 1
      else
        printf '%s\n' "$ag_out" >&2   # rc0 PASS/SKIP 行留痕; rc1 warn 档透传+提示不阻断
        [ "$ag_rc" -eq 1 ] && echo "[attest] [audit-gate] 警告: 计划审计门未达标（warn 档不阻断; enforce 档可 TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce 硬门）" >&2
      fi
    else
      echo "[attest] [audit-gate] WARN: 判定器缺失（check-plan-audit-gate.sh 不存在）——门未运行（fail-open; 正常安装应存在）" >&2
    fi
    # [2026-12-03 S3/A-3] What: 修复缺陷1：调研门装在终点——此前 check-research-footing.sh 只在收尾
    #   check-complete.sh 被调用一次（ZCode 上收尾不自动触发），写方案/开工/锁定时均无机器门；
    #   本段把 F1 调研门接到「写 .plan-attestation 之前、现有门链之后」的必经点。
    # Why: 需求锚 R2——检查须挂在「不经过它就无法完成对应动作」的位置；rc=1 原样打印门输出并拒锁，
    #   rc=2 / 门脚本缺失一行 WARN 放行（同文件既有子门缺失口径），门自身判定语义与既有文案不变。
    _rf_script="$SCRIPT_DIR/check-research-footing.sh"
    if [ -f "$_rf_script" ]; then
      _rf_out="$(bash "$_rf_script" "$plan_dir" --enforce --only F1 2>&1)"; _rf_rc=$?
      case "$_rf_rc" in
        0)
          [ -n "$_rf_out" ] && printf '%s\n' "$_rf_out"
          ;;
        1)
          [ -n "$_rf_out" ] && printf '%s\n' "$_rf_out" >&2
          echo "[attest] ✗ [research-gate] F1 调研基线未通过，拒绝锁定（先调研补权威来源后重跑 attest）" >&2
          exit 1
          ;;
        2)
          echo "[attest] WARN: [research-gate] 判定器 rc=2（输入/环境异常），调研门未运行，放行（fail-open）" >&2
          ;;
        *)
          echo "[attest] WARN: [research-gate] 判定器异常 rc=${_rf_rc}，调研门未运行，放行（fail-open）" >&2
          ;;
      esac
    else
      echo "[attest] WARN: [research-gate] check-research-footing.sh 缺失，调研门未运行（fail-open 放行；正常安装应存在）" >&2
    fi
    # [2026-12-05 task-research-first-20261205] Rule 130.2 F7 现成方案检索（wheel-check）同点位接线：
    #   与 F1 同模式（rc=1 拒锁 / rc=2 或脚本缺失 fail-open WARN）；legacy 计划 F7 自然 SKIP 放行（不追溯）。
    if [ -f "$_rf_script" ]; then
      _f7_out="$(bash "$_rf_script" "$plan_dir" --enforce --only F7 2>&1)"; _f7_rc=$?
      case "$_f7_rc" in
        0)
          [ -n "$_f7_out" ] && printf '%s\n' "$_f7_out"
          ;;
        1)
          [ -n "$_f7_out" ] && printf '%s\n' "$_f7_out" >&2
          echo "[attest] ✗ [research-gate] F7 现成方案检索基线未通过，拒绝锁定（先补 [wheel-check] 条目后重跑 attest）" >&2
          exit 1
          ;;
        *)
          echo "[attest] WARN: [research-gate] F7 判定器异常 rc=${_f7_rc}，未运行，放行（fail-open）" >&2
          ;;
      esac
    fi

    # [2026-12-06 task-gate-schema-consistency-20261206 CR-I2] 门-schema 三面对账门同点位接线：
    #   What: 锁定前调 check-gate-schema-consistency.sh，判 planctl 写前校验三面（schema definitions ↔
    #         planctl_gates known ↔ ENTRY_DEFAULTS）字段集是否漂移——门引导字段若被任一面拒收即在此拦截
    #         （F7×note 判例：门读 research[].note 而 schema 拒收，逼台账直写）。
    #   Why:  CR REJECTED I-2（穷尽 grep 无调用点，机制不自动生效）；与 F1/F7 同模式（rc=1 拒锁 /
    #         rc=2 或脚本缺失 fail-open WARN）；门位声明= config/gate-schedule.tsv 对应行，
    #         去接线即失败断言= selftest-gate-schema-consistency.sh T8。
    _gs_script="$SCRIPT_DIR/check-gate-schema-consistency.sh"
    if [ -f "$_gs_script" ]; then
      _gs_out="$(bash "$_gs_script" 2>&1)"; _gs_rc=$?
      case "$_gs_rc" in
        0)
          [ -n "$_gs_out" ] && printf '%s\n' "$_gs_out"
          ;;
        1)
          [ -n "$_gs_out" ] && printf '%s\n' "$_gs_out" >&2
          echo "[attest] ✗ [gate-schema] 三面对账漂移，拒绝锁定（先按门输出补齐缺面字段后重跑 attest）" >&2
          exit 1
          ;;
        *)
          echo "[attest] WARN: [gate-schema] 三面对账门异常 rc=${_gs_rc}，未运行，放行（fail-open）" >&2
          ;;
      esac
    else
      echo "[attest] WARN: [gate-schema] check-gate-schema-consistency.sh 缺失，三面对账未运行（fail-open 放行；正常安装应存在）" >&2
    fi

    # [2026-12-05 task-research-budget-gate-20261205 S6] B1 计划侧主进程调研预算门（Rule 131）
    # What: 锁计划前调 check-research-budget.sh plan <plan_file>，判 S-unit 表是否把调研类单元交主进程直做。
    # Why:  与 L0 事中门/收尾对账门成三点闭环；rc≠0 一律拒锁（含 rc=2 输入错误，防坏输入旁路），
    #       脚本缺失或 --skip-research-budget 显式逃生才 WARN 放行（须披露）；WARN 文案与缓存重放行逐字一致。
    _rb_script="$SCRIPT_DIR/check-research-budget.sh"
    if [ -n "$skip_research_budget" ]; then
      echo "[attest] WARN: --skip-research-budget 跳过 B1 调研预算门（Rule 131, 须在交付报告披露）" >&2
    elif [ -f "$_rb_script" ]; then
      _rb_out="$(bash "$_rb_script" plan "$plan_file" 2>&1)"; _rb_rc=$?
      if [ "$_rb_rc" -ne 0 ]; then
        [ -n "$_rb_out" ] && printf '%s\n' "$_rb_out" >&2
        echo "[attest] ERROR: [research-budget-gate] B1 主进程调研预算门未通过（rc=$_rb_rc），拒绝锁定（Rule 131，改派低档子代理或声明预算）" >&2
        exit 1
      fi
      [ -n "$_rb_out" ] && printf '%s\n' "$_rb_out"
    else
      echo "[attest] WARN: [research-budget-gate] check-research-budget.sh 缺失，B1 未运行（fail-open 放行；正常安装应存在）" >&2
    fi
    hash="$(sha256sum "$plan_file" | awk '{print $1}')"
    # [2026-11-23 task-planner-lean 修2] What: 锁定 plan-state.json（JSON 权威源）的 SHA-256 到 state_sha256 字段。
    # Why: 原实现只锁 task_plan.md（render 每次全量覆盖的派生视图），执行期一 render 就必然失配，
    #       逼出「执行期只写 JSON 不 render」的绕行条款与四步返工。权威源 plan-state.json 不受 render
    #       影响，锁它才能做到「正常 render 不破锁」。存量计划无该文件 → state_hash="" → verify 自动
    #       回落 plan_sha256（见 verify 分支），零回归。
    state_hash=""
    if [ -f "$plan_dir/plan-state.json" ]; then
      state_hash="$(sha256sum "$plan_dir/plan-state.json" | awk '{print $1}')"
    fi
    # Why（task-v115 线C 补强）: 先哈希后写——哈希取的是通过 S-unit/模板/51.1 需求区块/FMEA/窗口
    # lint（增强）检查之后的
    # 计划内容；若先写 attestation 再跑门控，门失败退出时留下一份锁定着「未获批计划」的哈希，
    # 后续 hook 会把未获批内容当事实源注入（篡改语义等价）。锁定动作必须是批准流程的终点。
    # [2026-09-13 task-v068 E2] 追加 attested_by_sid 字段: 记录锁定时会话 sid(同 sid 获取链,
    # 无 sid 时空串;向后兼容: verify 优先读 state_sha256, 缺失则回落 plan_sha256, 旧 attestation 不受影响)
    attest_sid="${ZCODE_SESSION_ID:-${CLAUDE_SESSION_ID:-}}"
    # [2026-12-03 S37/条10] What: 锁文件新增 semantic_sha256 一行（语义投影哈希）。
    # Why: 修复缺陷10：锁整文件哈希导致正常簿记必破锁（P1 活体判例），改锁语义投影；
    #       verify 侧据此区分「簿记演进」与「真篡改」，旧锁无该字段时行为逐字节不变。
    semantic_hash="$(_attest_semantic_sha256)"
    printf 'plan_sha256=%s\nplan_file=%s\nattested_at=%s\nattested_by_sid=%s\nstate_sha256=%s\nsemantic_sha256=%s\n' "$hash" "$(cd "$plan_dir" && pwd)/$(basename "$plan_file")" "$(date -Iseconds)" "$attest_sid" "$state_hash" "$semantic_hash" > "$attest_file"
    echo "[attest] ✅ 计划已锁定: $plan_file"
    echo "[attest]   SHA-256: $hash"
    echo "[attest]   存储于: $attest_file(计划重规划并重新获批后重跑本命令更新锁定)"
    # [task-perf-opt Change #9] 子 shell 仅捕获 stdout（> log，不加 2>&1）：门链的 stderr（如
    # [fmea-gate] ✗ / WARN 行）实时透传到本脚本 stderr（保持既有 stream 语义——selftest-plan-dispatch
    # T06 断言 WARN 在 stderr、methodology M-09/M-10 grep fmea-gate 经 2>&1 捕获）；缓存只存 stdout
    # （门链成功消息），回放时 cat stdout + 命中提示走 stderr。失败（rc=1）不写缓存，stderr 已实时输出。
    ) > "$_attest_out"
    _attest_rc=$?
    cat "$_attest_out"
    # 仅门链成功（rc=0）写缓存；失败不缓存（下轮必须实跑重验）
    if [ "$_attest_rc" = "0" ]; then
      _attest_umask_old="$(umask)"
      umask 077
      mkdir -p "$_attest_cache_dir" 2>/dev/null || true
      if ! cp "$_attest_out" "$_attest_cache" 2>/dev/null; then
        echo "[attest] WARN: 缓存写入失败（不影响本次门结果）: $_attest_cache" >&2
      else
        echo "[attest] 门链结果已缓存: $_attest_cache (Change #9)" >&2
      fi
      umask "$_attest_umask_old"
    fi
    rm -f "$_attest_out"
    exit "$_attest_rc"
    ;;
  show)
    if [ -f "$attest_file" ]; then cat "$attest_file"; else echo "[attest] 未锁定: $attest_file 不存在"; exit 2; fi
    ;;
  clear)
    # Why（task-v115 线C 补强）: --clear 幂等设计——锁定文件不存在时不报错而是提示「无锁定可清除」
    # 并 exit 0：重规划流程常连跑「clear → 重新 attest」，中间态（已清/从未锁）必须可重复执行；
    # 若 clear 失败路径 exit 非 0，重规划脚本链会误报失败阻断重新批准流程。
    if [ -f "$attest_file" ]; then rm "$attest_file" && echo "[attest] 已清除: $attest_file"; else echo "[attest] 无锁定可清除"; fi
    ;;
  verify)
    [ -f "$attest_file" ] || exit 2
    # [2026-11-23 task-planner-lean 修2] What: 优先用 state_sha256（锁 JSON 权威源 plan-state.json）校验。
    # Why: render 会全量覆盖 task_plan.md，以它为准必然误判破锁。state_sha256 存在但 plan-state.json
    #       丢失=异常 rc2；旧 attestation 无该字段（或为空）→ 回落 plan_sha256，存量计划零回归。
    stored_state="$(grep '^state_sha256=' "$attest_file" | head -1 | cut -d= -f2)"
    if [ -n "$stored_state" ]; then
      [ -f "$plan_dir/plan-state.json" ] || exit 2
      actual_state="$(sha256sum "$plan_dir/plan-state.json" | awk '{print $1}')"
      # 三级判定(a): 整文件一致 → 最快路径，零额外子进程。
      [ "$stored_state" = "$actual_state" ] && exit 0
      # [2026-12-03 S37/条10] What: 三级判定(b)/(c)——整文件不一致但语义投影一致 → 打一行
      #   "[attest] 簿记演进（语义未变）" 并 exit 0；投影也不一致 → exit 1（TAMPERED）。
      # Why: 修复缺陷10：锁整文件哈希导致正常簿记必破锁（P1 活体判例），改锁语义投影；
      #   旧锁无 semantic_sha256 → 维持原 rc1 口径，存量计划零回归。
      stored_semantic="$(grep '^semantic_sha256=' "$attest_file" | head -1 | cut -d= -f2)"
      if [ -n "$stored_semantic" ]; then
        actual_semantic="$(_attest_semantic_sha256)"
        if [ -n "$actual_semantic" ] && [ "$stored_semantic" = "$actual_semantic" ]; then
          echo "[attest] 簿记演进（语义未变）"
          exit 0
        fi
      fi
      exit 1
    fi
    stored="$(grep '^plan_sha256=' "$attest_file" | head -1 | cut -d= -f2)"
    [ -z "$stored" ] && exit 2
    actual="$(sha256sum "$plan_file" | awk '{print $1}')"
    [ "$stored" = "$actual" ] && exit 0 || exit 1
    ;;
esac
exit 0
