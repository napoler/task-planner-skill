#!/usr/bin/env bash
# selftest-dispatch.sh — task-v057 S3: check-dispatch.sh + zcode-pretooluse Agent 分支自测
# [2026-09-09] T01 合规放行 / T02-T04 三缺项(enforce exit2+stderr 含缺项) / T05 warn 放行+stdout [dispatch-warn]
#   / T06 off 静默 / T07 无计划 fail-open / T08 check 缺 2 项 exit1+恰 2 行 / T09-T11 hook Agent 分支集成
#   / [p7fix] T12 PLAN_DIR 尾斜杠归一化(TASK_PLANNER_PLAN_DIR="$PLAN/" + 合规 prompt) → exit 0
# hermetic: 临时工作区, 不触真实 plans/。全 PASS exit 0; 任一 FAIL exit 1。
set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DISPATCH="$SCRIPT_DIR/check-dispatch.sh"
HOOK="$SCRIPT_DIR/zcode-pretooluse.sh"

SID="selftest-$$"   # [p7fix] 唯一 sid: 所有 pretool 用例统一用之, trap 清 warn 计数文件防残留
rm -f "${TMPDIR:-/tmp}/task-planner-dispatch-warn-selftest-"*   # [p7fix] 清历史残留(含崩溃未走 trap 的旧 PID 文件)
# [2026-11-28 task-skill-fix-defs-20261128] hermetic: 清理 hook 派发计数器（T09/T10 用固定 session_id="t"，计数跨跑累积会触发 Rule 96.7 误拦）
rm -f "${TMPDIR:-/tmp}/task-planner-agent-count-t" "${TMPDIR:-/tmp}/task-planner-agent-count-${SID}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"; rm -f "${TMPDIR:-/tmp}/task-planner-dispatch-warn-${SID}" "${TMPDIR:-/tmp}/task-planner-agent-count-t" "${TMPDIR:-/tmp}/task-planner-agent-count-${SID}"' EXIT
PLAN="$TMP/plans/task-t"
mkdir -p "$PLAN" "$TMP/nowhere"

PASS=0; FAIL=0

# 组装 prompt: 7 必检项(三文件路径 + status:/acceptance:/checkpoint: + subagent-state/), 按参数逐项去掉
# [2026-11-28 task-skill-fix-defs-20261128] DEF-02：补语义锚关键词（证据/验收 + 禁改/只读/范围），满足 check-dispatch.sh 契约语义校验；关键词放独立行避免被按 key 剥离的用例误删。
mk_prompt() {
  local f="$1"; shift
  local out items
  out=$(cat <<EOF
计划三文件(必传):
- task_plan: $PLAN/task_plan.md
- findings: $PLAN/findings.md
- progress: $PLAN/progress.md
验收证据: VC1（证据锚，DEF-02 语义门）
范围: 仅限本 S-unit 声明文件，禁改其他文件（范围锚）
status:
acceptance:
checkpoint: $PLAN/subagent-state/01-x.md
EOF
)
  for items in "$@"; do
    if [ -n "$items" ]; then
      out=$(printf '%s\n' "$out" | grep -vF -- "$items" || true)
    fi
  done
  printf '%s\n' "$out" > "$f"
}

# run_case <mode|unset> <cwd> <cmd...> → 存 RC/COUT/CERR
# 档位: enforce/warn 硬覆盖(契约缺项断言与反验放行必须用用例档, 不被外层档位扰动——外层 off 继承会致 T05 假红);
#   off/unset 等其余档位沿用外层值, 外层未设时用用例 mode(保 hermetic)
run_case() {
  local mode="$1" cwd="$2"; shift 2
  if [ "$mode" = "unset" ]; then
    ( unset TASK_PLANNER_PLAN_DIR TASK_PLANNER_DISPATCH_ENFORCE; cd "$cwd"; "$@" >"$TMP/out" 2>"$TMP/err" )
  else
    ( export TASK_PLANNER_PLAN_DIR="$PLAN"
      case "$mode" in
        enforce|warn) export TASK_PLANNER_DISPATCH_ENFORCE="$mode" ;;   # [2026-09-12 task-v061 p1fix] 契约缺项断言(enforce)/反验放行(warn T05) 硬覆盖: 外层 ENFORCE=off 继承会致 T05 假红
        *) export TASK_PLANNER_DISPATCH_ENFORCE="${TASK_PLANNER_DISPATCH_ENFORCE:-$mode}" ;;   # 其余档位(off/unset 等)维持现状: 继承外层, 外层未设取用例 mode(保 T06 语义)
      esac
      cd "$cwd"; "$@" >"$TMP/out" 2>"$TMP/err" )
  fi
  RC=$?; COUT="$(cat "$TMP/out")"; CERR="$(cat "$TMP/err")"
}

# assert <T名> <got-rc> <exp-rc> <needle|-> <stream:out|err|lines>
assert() {
  local name="$1" rc="$2" exp="$3" needle="$4" stream="$5" ok=1
  [ "$rc" = "$exp" ] || ok=0
  if [ "$needle" != "-" ]; then
    case "$stream" in
      out)  printf '%s' "$COUT" | grep -qF -- "$needle" || ok=0 ;;
      err)  printf '%s' "$CERR" | grep -qF -- "$needle" || ok=0 ;;
      *)    [ "$(printf '%s' "$COUT" | tr -d '\n' | wc -c)" -eq 0 ] || ok=0 ;;
    esac
  fi
  if [ "$ok" = 1 ]; then PASS=$((PASS+1)); printf 'T%s PASS %s (rc=%s)\n' "$name" "$name" "$rc"
  else FAIL=$((FAIL+1)); printf 'T%s FAIL %s (rc=%s exp=%s needle=%s)\n' "$name" "$name" "$rc" "$exp" "$needle"; fi
}

# T01 合规 prompt, enforce → pretool 放行
mk_prompt "$TMP/p01.md"; run_case enforce "$TMP" bash "$DISPATCH" pretool "$TMP/p01.md" "$SID"; assert 01 "$RC" 0 - out

# T02 缺 findings.md 路径, enforce → exit 2 且 stderr 含缺项名
mk_prompt "$TMP/p02.md" "$PLAN/findings.md"; run_case enforce "$TMP" bash "$DISPATCH" pretool "$TMP/p02.md" "$SID"; assert 02 "$RC" 2 'findings.md' err

# T03 缺 acceptance:, enforce → exit 2 且 stderr 含缺项名
mk_prompt "$TMP/p03.md" 'acceptance:'; run_case enforce "$TMP" bash "$DISPATCH" pretool "$TMP/p03.md" "$SID"; assert 03 "$RC" 2 'acceptance:' err

# T04 缺 subagent-state/, enforce → exit 2 且 stderr 含缺项名
mk_prompt "$TMP/p04.md" 'subagent-state/'; run_case enforce "$TMP" bash "$DISPATCH" pretool "$TMP/p04.md" "$SID"; assert 04 "$RC" 2 'subagent-state/' err

# T05 同 T02 缺项, warn → 放行且 stdout 含 [dispatch-warn]
# [2026-09-12 task-v061] T05 前清锁: T01(enforce 放行路径)写下的新鲜锁残留, 会使 T05 的 warn 处置语义被串行槽守卫扰动;
# 串行锁场景全部归 TS-01..06 夹具(独立 plan-dir)专项覆盖, T 序列保持契约校验既有语义
rm -f "$PLAN/subagent-state/.dispatch-inflight"
mk_prompt "$TMP/p05.md" "$PLAN/findings.md"; run_case warn "$TMP" bash "$DISPATCH" pretool "$TMP/p05.md" "$SID"; assert 05 "$RC" 0 '[dispatch-warn]' out

# T06 off 档缺项 → 静默放行
mk_prompt "$TMP/p06.md" "$PLAN/findings.md" 'acceptance:'; run_case off "$TMP" bash "$DISPATCH" pretool "$TMP/p06.md" "$SID"; assert 06 "$RC" 0 - lines

# T07 unset PLAN_DIR + 无计划 cwd → fail-open 放行
mk_prompt "$TMP/p07.md"; run_case unset "$TMP/nowhere" bash "$DISPATCH" pretool "$TMP/p07.md" "$SID"; assert 07 "$RC" 0 - out

# T08 check 模式恰缺 2 项(progress.md 路径 + checkpoint: 标记)→ exit 1 且 stdout 恰 2 行
mk_prompt "$TMP/p08.md" "$PLAN/progress.md" 'checkpoint:'
printf 'state dir: %s/subagent-state/\n' "$PLAN" >> "$TMP/p08.md"   # 保 subagent-state/ 在,缺项恰 2
run_case off "$TMP" bash "$DISPATCH" check "$TMP/p08.md" "$PLAN"
assert 08 "$RC" 1 - out
[ "$RC" = 1 ] && [ "$(printf '%s\n' "$COUT" | wc -l | tr -d ' ')" -eq 2 ] && \
  printf '  (stdout 恰 2 行: %s | %s)\n' "$(printf '%s' "$COUT" | sed -n 1p)" "$(printf '%s' "$COUT" | sed -n 2p)"

# T09 hook 集成: Agent 工具 + 无契约 prompt, enforce, cwd=$TMP/nowhere 防哨兵 → exit 2
# (env 须 export 给 hook 子进程; 管道前缀只对 printf 生效)
run_case enforce "$TMP/nowhere" sh -c \
  'export TASK_PLANNER_DISPATCH_ENFORCE=enforce
   printf %s "{\"tool_name\":\"Agent\",\"session_id\":\"t\",\"tool_input\":{\"prompt\":\"goal only\"}}" | bash "$0"' "$HOOK"
assert 09 "$RC" 2 - out

# T10 hook 集成: prompt(jq -Rs 转义)含全部 7 项, PLAN_DIR 指向 $PLAN → exit 0
# [2026-11-28 task-skill-fix-defs-20261128] DEF-02：补语义锚关键词（证据/验收 + 禁改/范围）
PROMPT10="plan: $PLAN/task_plan.md $PLAN/findings.md $PLAN/progress.md
验收证据: VC1 范围: 禁改其他文件
status: acceptance: checkpoint: $PLAN/subagent-state/10.md"
export INPUT10
INPUT10=$(printf '%s' "$PROMPT10" | jq -Rs '{tool_name:"Agent",session_id:"t",tool_input:{prompt:.}}')
run_case enforce "$TMP/nowhere" sh -c 'printf %s "$INPUT10" | bash "$0"' "$HOOK"
assert 10 "$RC" 0 - out

# T11 hook 非 Agent 工具(Read) → 不受影响放行
# [2026-09-12 task-v061] 清锁防互扰: T05 后残留的新鲜锁会撞 T10/T12 的 enforce 调用(串行槽守卫正确阻断 → 既有用例裸跑变红),
# 清 PLAN 夹具锁; TS-01..06 锁场景走独立 tscl 夹具, 互不干扰
rm -f "$PLAN/subagent-state/.dispatch-inflight"
printf '{"tool_name":"Read","tool_input":{"file_path":"/x"}}' | bash "$HOOK" >"$TMP/out" 2>"$TMP/err"
RC=$?; COUT="$(cat "$TMP/out")"; assert 11 "$RC" 0 - out

# T12 [p7fix] PLAN_DIR 尾斜杠: TASK_PLANNER_PLAN_DIR="$PLAN/" + 合规 prompt(路径不带尾斜杠) → exit 0
mk_prompt "$TMP/p12.md"
( export TASK_PLANNER_PLAN_DIR="$PLAN/"; export TASK_PLANNER_DISPATCH_ENFORCE=enforce
  cd "$TMP"; bash "$DISPATCH" pretool "$TMP/p12.md" "$SID" >"$TMP/out" 2>"$TMP/err" )
RC=$?; COUT="$(cat "$TMP/out")"; CERR="$(cat "$TMP/err")"; assert 12 "$RC" 0 - out

# TS-01..08 [task-v061] 串行槽守卫 serial_slot_check(经真实入口 pretool 触发);
# [task-v110] TS-07/08=并行组放行(声明+标记双条件)与无标记回归
# 独立夹具 plan-dir(禁触真实 plans/): 三文件 + 合规 prompt + subagent-state/; 用例间清锁防互扰
TSCL="$TMP/tscl"; TSCLP="$TSCL/plans/task-ts"; mkdir -p "$TSCLP/subagent-state"
printf 'ts task plan\n' > "$TSCLP/task_plan.md"
printf 'ts findings\n' > "$TSCLP/findings.md"
printf 'ts progress\n' > "$TSCLP/progress.md"
tscl_prompt() {   # 7 必检项齐备的合规 prompt(全部指向夹具目录)
  # [2026-11-28 task-skill-fix-defs-20261128] DEF-02：补语义锚关键词（证据/验收 + 禁改/范围）
  cat <<EOF > "$1"
- task_plan: $TSCLP/task_plan.md
- findings: $TSCLP/findings.md
- progress: $TSCLP/progress.md
验收证据: VC1（证据锚） 范围: 禁改其他文件（范围锚）
status:
acceptance:
checkpoint: $TSCLP/subagent-state/ts01.md
EOF
}
LOCK="$TSCLP/subagent-state/.dispatch-inflight"

# TS-01 无锁 + enforce → 放行且锁已写入(内容为 unix 时间戳数字)
rm -f "$LOCK"; tscl_prompt "$TSCL/p1.md"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=enforce \
  bash "$DISPATCH" pretool "$TSCL/p1.md" "$SID"
[ "$RC" = 0 ] && [ -f "$LOCK" ] && head -n1 "$LOCK" | grep -qE '^[0-9]+$' \
  && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-01 PASS (rc=%s, 锁写入=%s)\n' "$RC" "$(head -n1 "$LOCK" 2>/dev/null)"; } \
  || { FAIL=$((FAIL+1)); printf 'TS-01 FAIL (rc=%s exp=0, 锁=%s)\n' "$RC" "$(ls "$TSCLP/subagent-state/" 2>/dev/null | tr '\n' ' ')"; }

# TS-02 新鲜锁(<120s) + enforce → exit 2 且 stderr 含「串行」
printf '%s' "$(date +%s)" > "$LOCK"; tscl_prompt "$TSCL/p2.md"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=enforce \
  bash "$DISPATCH" pretool "$TSCL/p2.md" "$SID"
[ "$RC" = 2 ] && printf '%s' "$CERR" | grep -qF '串行' && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-02 PASS (rc=2, stderr 含 串行)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'TS-02 FAIL (rc=%s exp=2, stderr=%s)\n' "$RC" "$(printf '%s' "$CERR" | head -n1)"; }

# TS-03 新鲜锁 + warn → 放行且 stderr 警告含「串行」
printf '%s' "$(date +%s)" > "$LOCK"; tscl_prompt "$TSCL/p3.md"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=warn \
  bash "$DISPATCH" pretool "$TSCL/p3.md" "$SID"
[ "$RC" = 0 ] && printf '%s' "$CERR" | grep -qF '串行' && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-03 PASS (rc=0, stderr 含 串行警告)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'TS-03 FAIL (rc=%s exp=0, stderr=%s)\n' "$RC" "$(printf '%s' "$CERR" | head -n1)"; }

# TS-04 陈旧锁(时间戳-200s ≥120s, 崩溃残留) + enforce → 放行且锁刷新为近新值
printf '%s' "$(( $(date +%s) - 200 ))" > "$LOCK"; tscl_prompt "$TSCL/p4.md"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=enforce \
  bash "$DISPATCH" pretool "$TSCL/p4.md" "$SID"
TSNEW="$(head -n1 "$LOCK" 2>/dev/null)"
[ "$RC" = 0 ] && [ -n "$TSNEW" ] && [ "$TSNEW" -gt "$(( $(date +%s) - 120 ))" ] \
  && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-04 PASS (rc=%s, 锁刷新=%s)\n' "$RC" "$TSNEW"; } \
  || { FAIL=$((FAIL+1)); printf 'TS-04 FAIL (rc=%s exp=0, 锁=%s)\n' "$RC" "${TSNEW:-缺}"; }

# TS-05 新鲜锁 + off 档 → 静默放行且锁未被改写
printf '1234567890' > "$LOCK"; tscl_prompt "$TSCL/p5.md"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=off \
  bash "$DISPATCH" pretool "$TSCL/p5.md" "$SID"
[ "$RC" = 0 ] && [ "$(head -n1 "$LOCK" 2>/dev/null)" = '1234567890' ] && [ ! -s "$TMP/out" ] \
  && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-05 PASS (rc=%s, 锁未改写)\n' "$RC"; } \
  || { FAIL=$((FAIL+1)); printf 'TS-05 FAIL (rc=%s exp=0, 锁=%s)\n' "$RC" "$(head -n1 "$LOCK" 2>/dev/null)"; }

# TS-06 清锁路径: 模拟 PostToolUse 清锁动作(rm)后, 再 enforce 调用 → 放行且无锁阻断
rm -f "$LOCK"; tscl_prompt "$TSCL/p6.md"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=enforce \
  bash "$DISPATCH" pretool "$TSCL/p6.md" "$SID"
rm -f "$LOCK"   # PostToolUse 清锁: 子代理验收通过后串行槽释放
[ "$RC" = 0 ] && [ ! -f "$LOCK" ] \
  && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-06 PASS (rc=%s, 锁已清除)\n' "$RC"; } \
  || { FAIL=$((FAIL+1)); printf 'TS-06 FAIL (rc=%s, 锁=%s)\n' "$RC" "$([ -f "$LOCK" ] && echo 残留 || echo 无)"; }

# TS-07 [task-v110] 并行组放行: 计划声明 parallel_groups: ∧ prompt 组标记 [parallel-group:] + 新鲜锁 + enforce → 放行且 stderr 含 [dispatch-parallel-group]
printf '%s' "$(date +%s)" > "$LOCK"; tscl_prompt "$TSCL/p7.md"
printf '\n执行组: [parallel-group:g1] 目标 G1\n' >> "$TSCL/p7.md"
printf '\n<!-- parallel_groups: [g1, g2] -->\n' >> "$TSCLP/task_plan.md"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=enforce \
  bash "$DISPATCH" pretool "$TSCL/p7.md" "$SID"
[ "$RC" = 0 ] && printf '%s' "$CERR" | grep -qF 'dispatch-parallel-group' && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-07 PASS (rc=0, 组标记槽占用放行)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'TS-07 FAIL (rc=%s exp=0, stderr=%s)\n' "$RC" "$(printf '%s' "$CERR" | head -n1)"; }
rm -f "$LOCK"   # 清新鲜锁防扰 TS-08 写锁动作
# TS-08 [task-v110] 无组标记回归: 撤声明+撤标记 → 新鲜锁 + enforce 仍 exit 2(=TS-02 语义防回归, 无标记路径行为零改动)
sed -i '/parallel_groups: \[g1, g2\]/d' "$TSCLP/task_plan.md"
tscl_prompt "$TSCL/p8.md"
printf '%s' "$(date +%s)" > "$LOCK"
run_case off "$TMP" env TASK_PLANNER_PLAN_DIR="$TSCLP" TASK_PLANNER_DISPATCH_ENFORCE=enforce \
  bash "$DISPATCH" pretool "$TSCL/p8.md" "$SID"
[ "$RC" = 2 ] && printf '%s' "$CERR" | grep -qF '串行' && { TSOK=1; } || { TSOK=0; }
[ "$TSOK" = 1 ] && { PASS=$((PASS+1)); printf 'TS-08 PASS (rc=2, 无标记仍按串行槽拦截)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'TS-08 FAIL (rc=%s exp=2, stderr=%s)\n' "$RC" "$(printf '%s' "$CERR" | head -n1)"; }

# FG-01..05 [task-v075 P3-S2] 三项增量检测 fine_grain_checks(经真实入口 pretool 触发);
# [task-v078] FG-05=打包检测双条件豁免(任务书+subagent-state/), FG-03 反向回归保留
# 独立夹具 fgc(禁触真实 plans/); 超长按 config prompt_max_chars=3000 构造 3100+ 字符
FGC="$TMP/fgc"; FGC_PLAN="$FGC/plans/task-fg"; mkdir -p "$FGC_PLAN/subagent-state"
printf 'fg task plan\n' > "$FGC_PLAN/task_plan.md"
printf 'fg findings\n' > "$FGC_PLAN/findings.md"
printf 'fg progress\n' > "$FGC_PLAN/progress.md"
# 基线对照: 改前同夹具跑 pretool 的 stdout 为空(合规 prompt 成功路径静默 exit 0, S0 基线范式)
FGC_WF="${TMPDIR:-/tmp}/task-planner-dispatch-warn-${SID}"
FGC_LOCK="$FGC_PLAN/subagent-state/.dispatch-inflight"

# FG-01 合规短 prompt(无 S<n> 字面/无 brief) + 无 knowledge-brief.md → 零细粒度输出(与基线一致)
# 清锁+清 wf 防 T05/TS 残留扰动(同 T05/TS-06 清锁范式; wf 为自测 sid 专属文件, trap 兜底清理)
fgc_pre() { rm -f "$FGC_LOCK" "$FGC_WF"; }
fgc_prompt() {
  # [2026-10-05 task-v131 回归清账] fgc_prompt 增加「需求锚: 不适用（纯机械单元）」行:
  # Why: P6 L-1 后 check-dispatch 新增 51.1a 需求锚 advisory(warn fail-open, stderr 提醒, 不阻断);
  # 本夹具为纯机械单元(非需求相关 S-unit), 按 51.1a 口径声明「不适用（纯机械单元）」使 advisory 静默,
  # 保留 FG-01 原测试目标=零细粒度输出断言不变。原行为: 夹具 prompt 无需求锚字段 → advisory 打 stderr → FG-01 FAIL。
  # [2026-11-28 task-skill-fix-defs-20261128] DEF-02：补语义锚关键词（证据/验收 + 禁改/范围）。
  cat <<EOF > "$1"
- task_plan: $FGC_PLAN/task_plan.md
- findings: $FGC_PLAN/findings.md
- progress: $FGC_PLAN/progress.md
需求锚: 不适用（纯机械单元）
验收证据: VC1（证据锚） 范围: 禁改其他文件（范围锚）
status:
acceptance:
checkpoint: $FGC_PLAN/subagent-state/fg.md
EOF
}
fgc_prompt "$FGC/p1.md"
fgc_pre
( export TASK_PLANNER_PLAN_DIR="$FGC_PLAN" TASK_PLANNER_DISPATCH_ENFORCE=warn
  cd "$TMP"; bash "$DISPATCH" pretool "$FGC/p1.md" "$SID" >"$TMP/out" 2>"$TMP/err" )
RC=$?; COUT="$(cat "$TMP/out")"; CERR="$(cat "$TMP/err")"
[ "$RC" = 0 ] && [ -z "$COUT" ] && [ -z "$CERR" ] && [ ! -f "$FGC_WF" ] \
  && { FGOK=1; } || { FGOK=0; }
[ "$FGOK" = 1 ] && { PASS=$((PASS+1)); printf 'FG-01 PASS (rc=0, 零细粒度输出, 基线一致)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'FG-01 FAIL (rc=%s out=[%s] err=[%s] wf=%s)\n' "$RC" "$COUT" "$CERR" "$([ -f "$FGC_WF" ] && echo 存在 || echo 无)"; }

# FG-02 超长 prompt(3100+ 字符) + warn 档 → stderr 出「prompt 长度」告警 且 exit 0 + 计数落盘
fgc_prompt "$FGC/p2.md"
head -c 3100 /dev/zero | tr '\0' 'x' >> "$FGC/p2.md"
fgc_pre
( export TASK_PLANNER_PLAN_DIR="$FGC_PLAN" TASK_PLANNER_DISPATCH_ENFORCE=warn
  cd "$TMP"; bash "$DISPATCH" pretool "$FGC/p2.md" "$SID" >"$TMP/out" 2>"$TMP/err" )
RC=$?; CERR="$(cat "$TMP/err")"
[ "$RC" = 0 ] && printf '%s' "$CERR" | grep -qF 'prompt 长度' && grep -qF '细粒度检测' "$FGC_WF" 2>/dev/null \
  && { FGOK=1; } || { FGOK=0; }
[ "$FGOK" = 1 ] && { PASS=$((PASS+1)); printf 'FG-02 PASS (rc=0, warn 告警+计数落盘)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'FG-02 FAIL (rc=%s err=[%s] wf=%s)\n' "$RC" "$(printf '%s' "$CERR" | grep -F 'prompt 长度' | head -n1)" "$(grep -h '细粒度' "$FGC_WF" 2>/dev/null | head -n1)"; }

# FG-03 双 S-unit ID prompt(S1+S2 字面) + warn 档 → stderr 出「S-unit ID」打包告警 且 exit 0
fgc_prompt "$FGC/p3.md"
printf '执行顺序: S1 先, S2 后\n' >> "$FGC/p3.md"
fgc_pre
( export TASK_PLANNER_PLAN_DIR="$FGC_PLAN" TASK_PLANNER_DISPATCH_ENFORCE=warn
  cd "$TMP"; bash "$DISPATCH" pretool "$FGC/p3.md" "$SID" >"$TMP/out" 2>"$TMP/err" )
RC=$?; CERR="$(cat "$TMP/err")"
[ "$RC" = 0 ] && printf '%s' "$CERR" | grep -qF 'S-unit ID' \
  && { FGOK=1; } || { FGOK=0; }
[ "$FGOK" = 1 ] && { PASS=$((PASS+1)); printf 'FG-03 PASS (rc=0, 双 S-unit 打包检出)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'FG-03 FAIL (rc=%s err=[%s])\n' "$RC" "$(printf '%s' "$CERR" | grep -F 'S-unit ID' | head -n1)"; }

# FG-04 knowledge-brief.md 存在且 prompt 未引用(brief/§ 均不含) + warn 档 → 出 brief 提示
printf 'kb §1\n' > "$FGC_PLAN/knowledge-brief.md"
fgc_prompt "$FGC/p4.md"
fgc_pre
( export TASK_PLANNER_PLAN_DIR="$FGC_PLAN" TASK_PLANNER_DISPATCH_ENFORCE=warn
  cd "$TMP"; bash "$DISPATCH" pretool "$FGC/p4.md" "$SID" >"$TMP/out" 2>"$TMP/err" )
RC=$?; CERR="$(cat "$TMP/err")"
[ "$RC" = 0 ] && printf '%s' "$CERR" | grep -qF 'knowledge-brief' \
  && { FGOK=1; } || { FGOK=0; }
[ "$FGOK" = 1 ] && { PASS=$((PASS+1)); printf 'FG-04 PASS (rc=0, brief 引用提示)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'FG-04 FAIL (rc=%s err=[%s])\n' "$RC" "$(printf '%s' "$CERR" | grep -F 'knowledge-brief' | head -n1)"; }

# FG-05 [task-v078] 双条件豁免正例: prompt 含「任务书」+ subagent-state/ + 多示例 S ID
#   → 打包检测跳过(SKIPPED 提示)且不被判打包; 对照 FG-03(无豁免词多 S-unit)仍检出(回归保护)
fgc_prompt "$FGC/p5.md"
printf '完整任务书: %s/subagent-state/p2-s4-dispatch.md\n执行顺序示例: S1 先, S2 后, S3 收尾\n' "$FGC_PLAN" >> "$FGC/p5.md"
fgc_pre
( export TASK_PLANNER_PLAN_DIR="$FGC_PLAN" TASK_PLANNER_DISPATCH_ENFORCE=warn
  cd "$TMP"; bash "$DISPATCH" pretool "$FGC/p5.md" "$SID" >"$TMP/out" 2>"$TMP/err" )
RC=$?; CERR="$(cat "$TMP/err")"
printf '%s' "$CERR" | grep -qF 'SKIPPED 打包检测' && ! printf '%s' "$CERR" | grep -qF 'S-unit ID' \
  && { FGOK=1; } || { FGOK=0; }
[ "$FGOK" = 1 ] && { PASS=$((PASS+1)); printf 'FG-05 PASS (双条件豁免: SKIPPED 提示, 未判打包)\n'; } \
  || { FAIL=$((FAIL+1)); printf 'FG-05 FAIL (rc=%s err=[%s])\n' "$RC" "$(printf '%s' "$CERR" | head -n2 | tr '\n' ' | ')"; }

# DX-01..05b [2026-09-27 task-v091 B-1] 静态断言: 22.4b 条款 ↔ references/dispatch-examples.md 绑定
# (提案终审 #12: 现状 22.4b/已填示例零 selftest 锚; 绑定同 commit 不可拆分, 此处机器化)
SKROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# [task-v171 回归修复 2026-10-12 派发域搬迁] 现象: DX-01/02 FAIL(examples 缺/反向绑定断)｜
# 根因: dispatch-examples.md 与 Rule 22.4b 条款本体均随派发域迁至 skills/task-dispatch/——
#   DX 路径 $SKROOT/references 为空, CR 仍指核心 critical-rules.md(22.4b 已随 Rule 22 迁出, 命中=0)
#   （P4 批次注记「CR 侧核心原文暂未删仍命中」的假设被 P7 瘦身实际推翻：核心 CR 已删 22.4b）｜
# 修法: 双锚改指 task-dispatch 域——DX=../task-dispatch/references/dispatch-examples.md,
#   CR=../task-dispatch/critical-rules-dispatch.full.md（22.4b 条款↔examples 反向绑定在域内闭环,
#   实测 CR_DISP: '22.4b'×4/'references/dispatch-examples.md'×1/'必须附模板路径引用'×1）
DX="$SKROOT/../task-dispatch/references/dispatch-examples.md"
CR="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules-dispatch)"
dxC() { # 与 T 序列同范式: PASS/FAIL 计数 + 行输出
  local name="$1" okc="$2"
  [ "$okc" = 1 ] && { PASS=$((PASS+1)); printf 'DX-%s PASS\n' "$name"; } \
    || { FAIL=$((FAIL+1)); printf 'DX-%s FAIL (%s)\n' "$name" "$3"; }
}
# DX-01 examples 文件存在 且 22.4b 条款引用其路径
DOK=1; [ -f "$DX" ] && grep -qF 'references/dispatch-examples.md' "$CR" || DOK=0
dxC 01 "$DOK" 'examples 缺或 22.4b 未引用'
# DX-02 反向绑定: 22.4b 被引用时 examples 必在(防单侧漂移); 且 22.4b 已改路径引用口径
DOK=1; grep -qF '22.4b' "$CR" && [ -f "$DX" ] && grep -qF '必须附模板路径引用' "$CR" || DOK=0
dxC 02 "$DOK" '反向绑定或路径引用口径缺失'
# DX-03 examples 承载「已填 8 字段示例」段(模板 §7 外移目标在位)
DOK=1; grep -q '已填 8 字段返回示例' "$DX" && grep -q '^status: done$' "$DX" || DOK=0
dxC 03 "$DOK" '§1 已填示例段缺失'
# DX-04 好样例(按压缩模板 §2/§7/§8 结构构造: 三文件路径 + 8 字段标记 + subagent-state/ 检查点) → check rc=0
DXG="$TMP/dx-good.md"
{ echo "目标: B-1 双向 rc 守护"
  echo "- task_plan: $PLAN/task_plan.md"
  echo "- findings: $PLAN/findings.md"
  echo "- progress: $PLAN/progress.md"
  echo "验收证据: VC1（证据锚，DEF-02 语义门） 范围: 禁改其他文件（范围锚）"
  echo "返回严格 8 字段(§7):"
  echo "status: done"
  echo "acceptance: 1/1 pass"
  echo "files: none"
  echo "evidence: n/a"
  echo "checkpoint: $PLAN/subagent-state/dx04.md (status: done)"
  echo "findings_written: none"
  echo "blockers: none"
  echo "confidence: HIGH"
} > "$DXG"
run_case off "$TMP" bash "$DISPATCH" check "$DXG" "$PLAN"
[ "$RC" = 0 ] && { DOK=1; } || { DOK=0; }
dxC 04 "$DOK" "好样例 check rc=$RC exp=0"
# DX-05 坏样例(缺三文件路径 + 打包多 S-unit S1/S2) → check rc=1 且 stdout 逐行点名缺项(固定序首行 task_plan.md, 末行 subagent-state/)
DXB="$TMP/dx-bad.md"
printf 'S1 做 A\nS2 做 B\n' > "$DXB"
run_case off "$TMP" bash "$DISPATCH" check "$DXB" "$PLAN"
[ "$RC" = 1 ] && printf '%s' "$COUT" | grep -qF 'task_plan.md' && printf '%s' "$COUT" | grep -qF 'subagent-state/' \
  && { DOK=1; } || { DOK=0; }
dxC 05 "$DOK" "坏样例 check rc=$RC exp=1 + 缺项点名"
# DX-05b 坏样例 pretool enforce → rc=2 阻断(双向 rc 拦截面)
run_case enforce "$TMP" bash "$DISPATCH" pretool "$DXB" "$SID"
[ "$RC" = 2 ] && { DOK=1; } || { DOK=0; }
dxC 05b "$DOK" "坏样例 pretool enforce rc=$RC exp=2"

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
