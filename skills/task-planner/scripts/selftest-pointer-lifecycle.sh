#!/usr/bin/env bash
# selftest-pointer-lifecycle.sh — task-v159: 指针与部署生命周期守护面（PL-01..14）
# What: 静态断言 8（PL-01..07: gc 全局指针生命周期 / 哨兵-side 缺口巡检 / set 所有权守卫 /
#      set ROOT fallback 修正 / deploy staging+post-verify / check-complete 移交提醒 / SKILL 移交纪律行；
#      PL-14 fallback 身份门控静态锚）
#      + 行为断言 6（PL-08 set ROOT 回归 / PL-09 stale 夹具 gc / PL-10 所有权守卫夹具 /
#        PL-11 init 一次切换 / PL-12 非加粗不漏判 / PL-13 注释散文不误拦）。
#      行为级夹具全部在 /tmp 隔离仓（mktemp -d），禁触真实 plans/ 与真实 side 键。
# Why: 守护 design-pointer-fix.md §新 selftest 断言清单 的 F1-F5 机制点（D1-D5）不回退；
#      守措辞不守行为错位复发风险（53.2/59.6 范式），行为级断言补齐「改了源码但行为错」盲区。
# PL-05 硬断言（F5 staging 已落地; 2026-10-10 CR修复移除自愈式 SKIP 分支, .stage 缺失即 FAIL）。
# 全 PASS exit 0；任一 FAIL exit 1。
set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INIT="$SCRIPT_DIR/init-session.sh"
SET="$SCRIPT_DIR/set-active-plan.sh"
MERGE="$SCRIPT_DIR/smart-merge-back.sh"
COMPL="$SCRIPT_DIR/check-complete.sh"
SKILL="$SCRIPT_DIR/../SKILL.md"
PASS=0; FAIL=0
ok()  { echo "PASS $1"; PASS=$((PASS+1)); }
bad() { echo "FAIL $1 ($2)"; FAIL=$((FAIL+1)); }
# [2026-10-10 CR修复 MAJOR-测试] 断言前剥注释行, 防 grep 计注释致腐化
# Why: 原 cnt() 用 grep -c 计整文件命中(含注释), 删码留注释仍 PASS。修法=管道 grep -v '^\s*#' 剥注释行。
cnt() { [ -f "$2" ] || { echo 0; return; }; grep -v '^\s*#' "$2" 2>/dev/null | grep -c -e "$1" 2>/dev/null || true; }

# ── 静态断言 PL-01..07 ──
# PL-01: gc 源码含全局生命周期分支（死引用 dead-ref + 完成态 TTL completed-ttl 双因）
[ "$(cnt 'stale\|dead-ref\|completed-ttl' "$SET")" -ge 1 ] && ok "PL-01 gc 源码含全局生命周期分支（stale/dead-ref/completed-ttl 锚在位）" || bad "PL-01" "gc 全局生命周期锚缺失"
# PL-02: gc 源码含哨兵-side 缺口巡检（advisory 只报告不代写）
[ "$(cnt '巡检' "$SET")" -ge 1 ] && [ "$(cnt '\.plan_required_side' "$SET")" -ge 1 ] && ok "PL-02 gc 源码含哨兵-side 缺口巡检" || bad "PL-02" "巡检或 .plan_required_side 锚缺失"
# PL-03: set 源码含所有权守卫（.session-owner 扫描, 防 side 键沿袭互踩）
[ "$(cnt 'session-owner' "$SET")" -ge 1 ] && ok "PL-03 set 源码含所有权守卫（.session-owner 扫描在位）" || bad "PL-03" "session-owner 扫描锚缺失"
# PL-04: set 分支 ROOT 默认 $PWD（F4: 计划目录内运行 set 不把 task-id 当 root）
[ "$(cnt 'positional\[1\]:-\$PWD' "$SET")" -ge 1 ] && ok "PL-04 set 分支 ROOT 默认 \$PWD（positional[1]:-\$PWD 锚在位）" || bad "PL-04" "ROOT fallback 修正锚缺失"
# PL-05: deploy 段含 staging 与 post-verify（'.stage' + 'diff -r' 各≥1；F5 已落地, 硬断言）
# [2026-10-10 CR修复 MAJOR-测试] 移除 SKIP 分支改硬断言: .stage 已落地, 自愈式 SKIP 使 F5 守护不可失败
PL05_STAGE="$(cnt '\.stage' "$MERGE")"; PL05_DIFFR="$(cnt 'diff -r' "$MERGE")"
if [ "$PL05_DIFFR" -ge 1 ] && [ "$PL05_STAGE" -ge 1 ]; then
  ok "PL-05 deploy 段含 staging 与 post-verify（stage=${PL05_STAGE}, diff-r=${PL05_DIFFR}）"
else
  bad "PL-05" "staging/post-verify 锚缺失"
fi
# PL-06: check-complete 含移交提醒（S3 实现: 提醒行走 stderr, 断言用 2>&1 等价 grep 校验 stderr 锚在位）
# [2026-12-04 task-gate-fix-20261203-f R1-2] P5 合并后移交提醒实现在 lib/cc-main-gates.sh，锚查主+lib。
_compl_src="$(cat "$COMPL" "$SCRIPT_DIR"/lib/cc-*.sh 2>/dev/null)"
_compl_remind="$(printf '%s' "$_compl_src" | grep -c '移交提醒' || true)"
_compl_stderr="$(printf '%s' "$_compl_src" | grep -c '移交提醒.*>&2' || true)"
[ "$_compl_remind" -ge 1 ] && [ "$_compl_stderr" -ge 1 ] && ok "PL-06 check-complete 移交提醒在位（stderr 通道锚已校验）" || bad "PL-06" "移交提醒或 stderr 通道锚缺失"
# PL-07 [task-v171 核心瘦身] SKILL.md 含指针清理纪律行（锚措辞演进重定向）
#   现象：SKILL.md 瘦身后旧「指针清理 25 完成项」纪律行（曾挂原合规清单/交付段）随瘦身移除，'指针清理' 命中=0，PL-07 恒 FAIL。
#   根因：指针清理语义（残留 side 指针清扫）在瘦身后由「初始化 → 会话隔离指针」bullet 承载
#     （SKILL.md L40：「残留由 `set-active-plan.sh gc` 清扫」——gc 清扫指令=指针清理纪律的现存字面载体）。
#   修法：锚随现措辞演进为 'set-active-plan.sh gc'（≥1），守护语义（SKILL 侧指针清理纪律行在位）不变。
# [2026-11-28 FIX-2 R1 重指向（SKILL 瘦身迁移）] gc 清扫措辞迁至 plan-workflow-details.md，断言改指该文件。
PWD_REF="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path plan-workflow-details)"
[ "$(cnt 'set-active-plan.sh gc' "$PWD_REF")" -ge 1 ] && ok "PL-07 plan-workflow-details.md 含指针清理纪律行（gc 清扫措辞承载）" || bad "PL-07" "plan-workflow-details.md 指针清理纪律行缺失（set-active-plan.sh gc 措辞未在位）"

# ── 行为断言 PL-08..10（/tmp 隔离夹具, 禁触真实 plans/ 与真实 side 键）──
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# PL-08: set ROOT 回归——在计划目录内运行 set, exit 0（F4: 原实现把 task-id 当 root → PLAN 误报）
mkdir -p "$TMP/p8/proj/plans/demo-task"
printf '### Phase 1\n- **Status:** in_progress\n' > "$TMP/p8/proj/plans/demo-task/task_plan.md"
if ( cd "$TMP/p8/proj/plans/demo-task" && bash "$SET" set demo-task --sid "p8$$" ) >/dev/null 2>&1; then
  ok "PL-08 set ROOT 回归（计划目录内 set exit 0, side 指针写入）"
else
  bad "PL-08" "计划目录内 set rc!=0"
fi

# PL-09: stale 夹具 gc——临时 PLAN_ROOT 双场景: dead-ref（指向不存在目录）+ completed-ttl（完成态+指针 mtime>24h）,
#        判据=输出含 stale 且 .active_plan 被置空（原子语义=写空串不删文件）
mkdir -p "$TMP/p9a/proj/plans"
printf 'gone-task\n' > "$TMP/p9a/proj/plans/.active_plan"
OUT9A="$(bash "$SET" gc "$TMP/p9a/proj" 2>&1)"
mkdir -p "$TMP/p9b/proj/plans/done-task"
printf '### Phase 1\n- **Status:** complete\n' > "$TMP/p9b/proj/plans/done-task/task_plan.md"
printf 'done-task\n' > "$TMP/p9b/proj/plans/.active_plan"
touch -d '25 hours ago' "$TMP/p9b/proj/plans/.active_plan"
OUT9B="$(bash "$SET" gc "$TMP/p9b/proj" 2>&1)"
if printf '%s' "$OUT9A" | grep -q 'stale(dead-ref)' && [ ! -s "$TMP/p9a/proj/plans/.active_plan" ] \
   && printf '%s' "$OUT9B" | grep -q 'stale(completed-ttl)' && [ ! -s "$TMP/p9b/proj/plans/.active_plan" ]; then
  ok "PL-09 stale 夹具 gc（dead-ref + completed-ttl 双场景, 输出含 stale 且指针置空）"
else
  bad "PL-09" "stale 夹具 gc 行为异常: A=[$OUT9A] B=[$OUT9B]"
fi

# PL-10: 所有权守卫夹具——假 claimant（.session-owner 声明 sess<SID> 且其 Status=in_progress）,
#        判据=skip 写入 + WARN 输出含 claimant 键名; 再验 --force 显式覆盖可写
mkdir -p "$TMP/p10/proj/plans/claimant-task" "$TMP/p10/proj/plans/my-task"
printf '### Phase 1\n- **Status:** in_progress\n' > "$TMP/p10/proj/plans/claimant-task/task_plan.md"
printf '### Phase 1\n- **Status:** in_progress\n' > "$TMP/p10/proj/plans/my-task/task_plan.md"
SID10="pl10$$"
printf 'sess%s\n' "$SID10" > "$TMP/p10/proj/plans/claimant-task/.session-owner"
SIDE10="$TMP/p10/proj/plans/.active_plan_side/${SID10}.active_plan"
OUT10="$(cd "$TMP/p10" && bash "$SET" set my-task --sid "$SID10" "$TMP/p10/proj" 2>&1)"
if printf '%s' "$OUT10" | grep -q 'claimant-task' \
   && [ ! -f "$SIDE10" ] \
   && bash "$SET" set my-task --sid "$SID10" --force "$TMP/p10/proj" >/dev/null 2>&1 \
   && [ -f "$SIDE10" ]; then
  ok "PL-10 所有权守卫（假 claimant in_progress → skip 写入 + WARN 含 claimant 键名; --force 覆盖写入）"
else
  bad "PL-10" "守卫行为异常: OUT=[$OUT10] side_exists=$([ -f "$SIDE10" ] && echo 1 || echo 0)"
fi

# ── 行为断言 PL-11..14（2026-11-20 task-pointer-switch-defect-20261120；四类场景对应 G1/G3/G4）──
# What: 固化 P1/P2 四类修复场景为回归断言——PL-11 init 一次切换（G1）、PL-12 非加粗不漏判（G3/G4）、
#       PL-13 注释/散文不误拦 fail-open（G3）、PL-14 fallback 身份门控保留（G1 静态锚）。
# Why: 2026-11-20 用户投诉「每次 init/D 类切换反复报指针错误、2-3 次 --force 才成功」；P1/P2 已改
#       init-session.sh 与 set-active-plan.sh 守卫语义，若后续回退（skip 静默失切 / 全文裸匹配误伤 /
#       fallback 覆写他会话 side 键）须由本 selftest 立即抓住，而非靠人工复查。
# 夹具范式：沿用现有 $TMP（mktemp -d + EXIT trap 统一清理），每条断言独立子目录 + 不同随机 sid 前缀
#           （pl11/pl12/pl13）防 claimant glob 互扰；目标计划一律含 task_plan.md（require_plan 校验要求）。

# PL-11 [G1] init 一次切换：夹具=old-claimant（加粗 `- **Status:** in_progress` + owner=sess<sid>）
#       + new-task 目录；export CLAUDE_CODE_SESSION_ID 后 cd new-task 跑 init-session.sh。
#       判据=side 键内容=new-switch-task，且 stdout/stderr 含「明确切换意图」与 claimant 名、无「skip 写入」。
mkdir -p "$TMP/p11/plans/old-claimant" "$TMP/p11/plans/new-switch-task"
printf '%s\n' '### Phase 1' '- **Status:** in_progress' > "$TMP/p11/plans/old-claimant/task_plan.md"
SID11="pl11${RANDOM}$$"
printf 'sess%s\n' "$SID11" > "$TMP/p11/plans/old-claimant/.session-owner"
INIT_OUT11="$( export CLAUDE_CODE_SESSION_ID="$SID11"; cd "$TMP/p11/plans/new-switch-task" && bash "$INIT" 2>&1 )"
SIDE11="$TMP/p11/plans/.active_plan_side/${SID11}.active_plan"
if [ -f "$SIDE11" ] && grep -qx 'new-switch-task' "$SIDE11" \
   && printf '%s' "$INIT_OUT11" | grep -q '明确切换意图' \
   && printf '%s' "$INIT_OUT11" | grep -q 'old-claimant' \
   && ! printf '%s' "$INIT_OUT11" | grep -q 'skip 写入'; then
  ok "PL-11 init 一次切换（G1: 同 sid 在途 claimant → 通告+直写 side=new-switch-task, 无 skip）"
else
  bad "PL-11" "init 一次切换场景异常: side=$([ -f "$SIDE11" ] && cat "$SIDE11" || echo '<无>') OUT=[$INIT_OUT11]"
fi

# PL-12 [G3/G4] 非加粗不漏判：claimant=`- Status: in_progress`（非加粗形态）+ owner，set target-12。
#       判据=输出含「指针未切换」（G4 文案）且 side≠target（锚定正则兼容非加粗，G3 不漏判）。
mkdir -p "$TMP/p12/plans/nonbold-claimant" "$TMP/p12/plans/target-12"
printf '%s\n' '- Status: in_progress' > "$TMP/p12/plans/nonbold-claimant/task_plan.md"
printf '%s\n' '### Phase 1' '- **Status:** pending' > "$TMP/p12/plans/target-12/task_plan.md"
SID12="pl12${RANDOM}$$"
printf 'sess%s\n' "$SID12" > "$TMP/p12/plans/nonbold-claimant/.session-owner"
SIDE12="$TMP/p12/plans/.active_plan_side/${SID12}.active_plan"
OUT12="$(cd "$TMP/p12" && bash "$SET" set target-12 --sid "$SID12" "$TMP/p12" 2>&1 || true)"
if printf '%s' "$OUT12" | grep -q '指针未切换' \
   && { [ ! -f "$SIDE12" ] || ! grep -qx 'target-12' "$SIDE12"; }; then
  ok "PL-12 非加粗不漏判（G3/G4: - Status: in_progress 命中守卫, 输出指针未切换且 side≠target）"
else
  bad "PL-12" "非加粗不漏判场景异常: OUT=[$OUT12] side=$([ -f "$SIDE12" ] && cat "$SIDE12" || echo '<无>')"
fi

# PL-13 [G3] 注释/散文不误拦：claimant 仅注释行 + 散文行含 in_progress 字样 + `- **Status:** complete`，
#       set target-13。判据=side=target-13（fail-open 写入成功），注释/散文不得被误判为在途 claimant。
mkdir -p "$TMP/p13/plans/annotated-claimant" "$TMP/p13/plans/target-13"
printf '%s\n' '<!-- 历史注释 Status: in_progress 仅说明 -->' \
  '- Update phase status as you progress: pending → in_progress → complete' \
  '- **Status:** complete' > "$TMP/p13/plans/annotated-claimant/task_plan.md"
printf '%s\n' '### Phase 1' '- **Status:** pending' > "$TMP/p13/plans/target-13/task_plan.md"
SID13="pl13${RANDOM}$$"
printf 'sess%s\n' "$SID13" > "$TMP/p13/plans/annotated-claimant/.session-owner"
SIDE13="$TMP/p13/plans/.active_plan_side/${SID13}.active_plan"
OUT13="$(cd "$TMP/p13" && bash "$SET" set target-13 --sid "$SID13" "$TMP/p13" 2>&1 || true)"
if [ -f "$SIDE13" ] && grep -qx 'target-13' "$SIDE13" \
   && ! printf '%s' "$OUT13" | grep -q '指针未切换'; then
  ok "PL-13 注释/散文不误拦（G3: 注释+散文含字样但状态 complete → fail-open 写入 side=target）"
else
  bad "PL-13" "注释/散文不误拦场景异常: OUT=[$OUT13] side=$([ -f "$SIDE13" ] && cat "$SIDE13" || echo '<无>')"
fi

# PL-14 [G1] fallback 门控保留（静态断言）：伪造 freshness fallback（无 sidmap + 抢用 ≤120s 他会话哨兵）
#       需构造哨兵 mtime 与命名空间，成本高且脆弱，故降级为静态锚：init-session.sh 须同时含
#       `_sid_fallback=1` 标记设置与「会话 id 未确定」WARN 文案。守住 fallback 时保留 skip+WARN、
#       不覆盖他会话 side 键（D3 事故路径）的门控语义不被后续改动删除。
# [2026-12-04 task-gate-fix-20261203-f R1-2] P5 合并后 _sid_fallback/未确定WARN 实现在 lib/is-finalize.sh，锚查主+lib。
_init_src="$(cat "$INIT" "$SCRIPT_DIR"/lib/is-*.sh 2>/dev/null)"
_init_fallback="$(printf '%s' "$_init_src" | grep -c '_sid_fallback=1' || true)"
_init_warn="$(printf '%s' "$_init_src" | grep -c '会话 id 未确定' || true)"
if [ "$_init_fallback" -ge 1 ] && [ "$_init_warn" -ge 1 ]; then
  ok "PL-14 fallback 门控保留（G1: 静态锚 _sid_fallback=1 + 「会话 id 未确定」WARN 在位）"
else
  bad "PL-14" "fallback 门控保留场景异常: init-session.sh/lib 缺 _sid_fallback=1 或未确定 WARN 锚"
fi

echo "Total: 14 PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
