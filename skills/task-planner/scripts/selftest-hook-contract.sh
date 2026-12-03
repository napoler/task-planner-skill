#!/usr/bin/env bash
# selftest-hook-contract.sh — ZCode hook 契约↔安装器↔对账接线级回归（2026-12-03 task-gate-fix S18/VC8）
#
# What: 守护缺陷4 修复：契约↔安装器↔对账三者一致性。T01 校验 config/hooks.zcode.json 是四类 hook 事件的
#       唯一事实源（jq keys 判定；"$comment" 含 Stop 字样不得被当作事件键）；T02 用伪造 HOME + 线上旧形态
#       config.json（1 条第三方 hook + matcher 无 Bash 的旧 task-planner 条目）驱动真实 install.sh
#       --register-hooks：dry-run 不写盘不备份 / 实跑所有权合并+备份+展开占位符 / 二次实跑哈希不变；
#       T03 用伪造 HOME 驱动真实 lib/verify.sh：一致场景契约对账 0 不符，matcher 去 Bash、删
#       UserPromptSubmit、timeout 改值三类漂移各报对应不符且 summary fail 数增加。
# Why: 需求锚 R13「自测只测检查脚本本身，不测有没有接上——新增接线测试」：既有 selftest 仅静态检查
#       单个脚本自身，契约文件→安装器写入→对账读取三者是否互认缺少行为级证据；本脚本执行真实安装器与
#       真实对账脚本，任一环断开即 FAIL（不静默放过）。夹具全部落 /tmp，不写仓库与真实 HOME。
#
# 用法: bash selftest-hook-contract.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CONTRACT="$SKILL_ROOT/config/hooks.zcode.json"
INSTALL="$SKILL_ROOT/install.sh"
VERIFY="$SKILL_ROOT/lib/verify.sh"
TP_SCRIPT_MARK='/task-planner/scripts/'

TMPBASE="$(mktemp -d /tmp/tp-hook-contract.XXXXXX)"
trap 'rm -rf "$TMPBASE"' EXIT

PASS=0
FAIL=0
pass() { PASS=$((PASS + 1)); printf 'PASS %s | %s\n' "$1" "$2"; }
fail() { FAIL=$((FAIL + 1)); printf 'FAIL %s | %s\n' "$1" "$2"; }
evidence() { printf '  EVID %s | %s\n' "$1" "$2"; }
count_fixed() { printf '%s\n' "$1" | awk -v s="$2" 'index($0, s) { n++ } END { print n+0 }'; }
first_match() { printf '%s\n' "$1" | awk -v s="$2" 'index($0, s) { print; exit }'; }
file_hash() { sha256sum "$1" | cut -d' ' -f1; }

if ! command -v jq >/dev/null 2>&1; then
  printf 'FAIL T00 | jq 不可用，无法做接线级对账\n'
  printf 'SUMMARY: PASS=0 FAIL=1 Total=1\n'
  exit 1
fi

# 线上旧形态：第三方 hook 必须原样保留；本技能旧 PreToolUse 条目 matcher 无 Bash 且路径含 tp 标记，
# 安装器按所有权（而非 matcher）判定整体删除它，避免新旧两条并存造成 Write/Edit 双触发。
make_old_online_config() {
  local out="$1"
  mkdir -p "$(dirname "$out")"
  jq -n '{
    hooks: { events: {
      SessionStart: [
        { hooks: [ { type: "command", command: "bash /usr/local/bin/third-party-session.sh", enabled: true, timeout: 5 } ] }
      ],
      PreToolUse: [
        { matcher: "Write|Edit|Agent|CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet",
          hooks: [ { type: "command", command: "bash /opt/legacy/task-planner/scripts/zcode-pretooluse.sh",
                     enabled: true, statusMessage: "[task-planner] 旧形态", timeout: 8 } ] }
      ],
      PostToolUse: [],
      UserPromptSubmit: []
    } }
  }' > "$out"
}

# 对账基准线上配置：由契约逐字展开 ${TASK_PLANNER_ROOT} 得到，等价于安装器实跑后的目标态。
# [2026-12-04 task-gate-fix-20261203-g] What: 展开根改为 verify.sh 实际使用的部署位根
#   (TOOL_STUB_ROOT[zcode]=$HOME/.zcode/skills/task-planner)，而非 canonical SKILL_ROOT。
# Why: verify.sh S16 对账用 _hc_root="${TOOL_STUB_ROOT[zcode]:-$TASK_PLANNER_ROOT}"；
#   夹具 HOME 下 detect-tools 会探测到 ~/.zcode 并把 stub root 设为 $HOME/.zcode/skills/task-planner，
#   若仍按 SKILL_ROOT 展开则 command 路径与线上不符，产生 5 项假 FAIL（T03a baseline 即失败）。
#   断言语义不变：T03a 仍验"一致场景 0 不符"，T03b-d 仍验漂移被检出且 fail 增加。
make_consistent_config() {
  local out="$1"
  local home="$2"
  local deploy_root="$home/.zcode/skills/task-planner"
  mkdir -p "$(dirname "$out")"
  jq --arg root "$deploy_root" \
    '{hooks:{events:(.events | with_entries(.value |= map(.hooks |= map(.command |= gsub("\\$\\{TASK_PLANNER_ROOT\\}"; $root)))))}}' \
    "$CONTRACT" > "$out"
}

INSTALL_OUT=""
INSTALL_RC=0
run_install() {
  local home="$1"; shift
  INSTALL_OUT=""
  if INSTALL_OUT="$(HOME="$home" TASK_PLANNER_ROOT="$SKILL_ROOT" INSTALL_LOG="$TMPBASE/install.log" \
      bash "$INSTALL" "$@" 2>&1)"; then
    INSTALL_RC=0
  else
    INSTALL_RC=$?
  fi
}

VERIFY_OUT=""
VERIFY_RC=0
VERIFY_FAILS="-1"
run_verify() {
  local home="$1"
  local summary
  VERIFY_OUT=""
  VERIFY_RC=0
  VERIFY_FAILS="-1"
  if VERIFY_OUT="$(HOME="$home" TASK_PLANNER_ROOT="$SKILL_ROOT" bash "$VERIFY" 2>&1)"; then
    VERIFY_RC=0
  else
    VERIFY_RC=$?
  fi
  summary="$(first_match "$VERIFY_OUT" '[verify] summary:')"
  VERIFY_FAILS="$(printf '%s\n' "$summary" | sed -n 's|.*/ \([0-9][0-9]*\) fail.*|\1|p' | tail -1)"
  [ -n "$VERIFY_FAILS" ] || VERIFY_FAILS="-1"
}

# ── T01 契约合法性 ────────────────────────────────────────────────────────
if jq -e . "$CONTRACT" >/dev/null 2>&1; then
  pass "T01a" "jq -e 解析契约成功: $CONTRACT"
else
  fail "T01a" "jq -e 解析契约失败: $CONTRACT"
fi

CONTRACT_KEYS="$(jq -c '.events | keys' "$CONTRACT" 2>/dev/null || printf '[]')"
EXPECT_KEYS='["PostToolUse","PreToolUse","SessionStart","UserPromptSubmit"]'
if [ "$CONTRACT_KEYS" = "$EXPECT_KEYS" ] \
   && jq -e '(.events | keys | index("Stop")) == null' "$CONTRACT" >/dev/null 2>&1; then
  pass "T01b" "jq keys 恰四类且无 Stop 键（非文本 grep）: keys=$CONTRACT_KEYS"
else
  fail "T01b" "events keys 异常或含 Stop: keys=$CONTRACT_KEYS"
fi

PRE_MATCH_COUNT="$(jq -r '[.events.PreToolUse[]? | select((.matcher // "") | contains("Bash"))] | length' "$CONTRACT" 2>/dev/null || printf '0')"
if [ "$PRE_MATCH_COUNT" -ge 1 ]; then
  pass "T01c" "PreToolUse matcher 含 Bash: 命中条目数=$PRE_MATCH_COUNT"
else
  fail "T01c" "PreToolUse matcher 缺 Bash: 命中条目数=$PRE_MATCH_COUNT"
fi

# ── T02 安装器行为（伪造 HOME + 线上旧形态 config.json）───────────────────
H_INSTALL="$TMPBASE/home-install"
CFG_INSTALL="$H_INSTALL/.zcode/cli/config.json"
make_old_online_config "$CFG_INSTALL"
HASH_OLD="$(file_hash "$CFG_INSTALL")"

run_install "$H_INSTALL" --register-hooks zcode --dry-run
UNCHANGED_DRY="$(file_hash "$CFG_INSTALL")"
BACKUP_LIST_DRY="$(compgen -G "$CFG_INSTALL.bak.*" || true)"
BACKUP_COUNT_DRY="$(printf '%s\n' "$BACKUP_LIST_DRY" | awk 'NF { n++ } END { print n+0 }')"
if [ "$INSTALL_RC" -eq 0 ] \
   && [ "$(count_fixed "$INSTALL_OUT" 'dry-run: 仅预览')" -ge 1 ] \
   && [ "$UNCHANGED_DRY" = "$HASH_OLD" ] && [ "$BACKUP_COUNT_DRY" -eq 0 ]; then
  pass "T02a" "--dry-run rc=0 有预览、不写盘不备份: hash_before=$HASH_OLD hash_after=$UNCHANGED_DRY backups=$BACKUP_COUNT_DRY"
else
  fail "T02a" "dry-run 断言失败: rc=$INSTALL_RC hash_before=$HASH_OLD hash_after=$UNCHANGED_DRY backups=$BACKUP_COUNT_DRY"
fi
evidence "T02a" "$(first_match "$INSTALL_OUT" 'dry-run:')"

run_install "$H_INSTALL" --register-hooks zcode
TP_COUNT="$(jq -r --arg mark "$TP_SCRIPT_MARK" '[.hooks.events.PreToolUse[]? | select(any(.hooks[]?; (.command // "") | contains($mark)))] | length' "$CFG_INSTALL")"
BASH_MATCH_COUNT="$(jq -r --arg mark "$TP_SCRIPT_MARK" '[.hooks.events.PreToolUse[]? | select(any(.hooks[]?; (.command // "") | contains($mark))) | select((.matcher // "") | contains("Bash"))] | length' "$CFG_INSTALL")"
EXPANDED_COUNT="$(jq -r --arg root "$SKILL_ROOT" '[.hooks.events.PreToolUse[]? | .hooks[]? | select((.command // "") == ("bash " + $root + "/scripts/zcode-pretooluse.sh"))] | length' "$CFG_INSTALL")"
LEGACY_COUNT="$(jq -r '[.. | objects | .command? // empty | select(contains("legacy"))] | length' "$CFG_INSTALL")"
THIRD_PARTY_COUNT="$(jq -r '[.. | objects | .command? // empty | select(contains("third-party-session"))] | length' "$CFG_INSTALL")"
BACKUP_LIST="$(compgen -G "$CFG_INSTALL.bak.*" || true)"
BACKUP_COUNT="$(printf '%s\n' "$BACKUP_LIST" | awk 'NF { n++ } END { print n+0 }')"
if [ "$INSTALL_RC" -eq 0 ] && [ "$TP_COUNT" -eq 1 ] && [ "$BASH_MATCH_COUNT" -eq 1 ] \
   && [ "$EXPANDED_COUNT" -eq 1 ] && [ "$LEGACY_COUNT" -eq 0 ] \
   && [ "$THIRD_PARTY_COUNT" -eq 1 ] && [ "$BACKUP_COUNT" -ge 1 ]; then
  pass "T02b" "实跑 rc=0: tp_entries=$TP_COUNT withBash=$BASH_MATCH_COUNT expandedRoot=$EXPANDED_COUNT legacy=$LEGACY_COUNT thirdParty=$THIRD_PARTY_COUNT backups=$BACKUP_COUNT"
else
  fail "T02b" "实跑断言失败: rc=$INSTALL_RC tp_entries=$TP_COUNT withBash=$BASH_MATCH_COUNT expandedRoot=$EXPANDED_COUNT legacy=$LEGACY_COUNT thirdParty=$THIRD_PARTY_COUNT backups=$BACKUP_COUNT"
fi
evidence "T02b" "$(first_match "$INSTALL_OUT" 'PreToolUse:')"

HASH_AFTER_FIRST="$(file_hash "$CFG_INSTALL")"
run_install "$H_INSTALL" --register-hooks zcode
HASH_AFTER_SECOND="$(file_hash "$CFG_INSTALL")"
if [ "$INSTALL_RC" -eq 0 ] && [ "$HASH_AFTER_SECOND" = "$HASH_AFTER_FIRST" ]; then
  pass "T02c" "二次实跑幂等: hash=$HASH_AFTER_SECOND (两次一致)"
else
  fail "T02c" "二次实跑不幂等: rc=$INSTALL_RC first=$HASH_AFTER_FIRST second=$HASH_AFTER_SECOND"
fi

# ── T03 对账判定（伪造 HOME + 真实 lib/verify.sh）─────────────────────────
H_VERIFY_BASE="$TMPBASE/home-verify-base"
make_consistent_config "$H_VERIFY_BASE/.zcode/cli/config.json" "$H_VERIFY_BASE"
run_verify "$H_VERIFY_BASE"
BASE_FAILS="$VERIFY_FAILS"
BASE_SUMMARY="$(first_match "$VERIFY_OUT" '[verify] summary:')"
if [ "$(count_fixed "$VERIFY_OUT" 'ZCode hook contract matches online hooks.events (0 不符)')" -eq 1 ] \
   && [ "$(count_fixed "$VERIFY_OUT" '[verify] ✗ ZCode hook contract')" -eq 0 ] \
   && [ "$BASE_FAILS" -ge 0 ]; then
  pass "T03a" "一致场景契约对账 0 不符且无契约 fail: $BASE_SUMMARY"
else
  fail "T03a" "一致场景对账异常: $BASE_SUMMARY"
fi
evidence "T03a" "$(first_match "$VERIFY_OUT" 'ZCode hook contract matches')"

check_variant() {
  local id="$1" home="$2" needle="$3" label="$4"
  local summary
  run_verify "$home"
  summary="$(first_match "$VERIFY_OUT" '[verify] summary:')"
  if [ "$VERIFY_FAILS" -gt "$BASE_FAILS" ] 2>/dev/null \
     && [ "$(count_fixed "$VERIFY_OUT" "$needle")" -ge 1 ] \
     && [ "$(count_fixed "$VERIFY_OUT" 'ZCode hook contract matches online hooks.events (0 不符)')" -eq 0 ]; then
    pass "$id" "$label: baseline_fail=$BASE_FAILS variant_fail=$VERIFY_FAILS; $summary"
  else
    fail "$id" "$label: 未报对应不符或 fail 未增加; baseline_fail=$BASE_FAILS variant_fail=$VERIFY_FAILS; $summary"
  fi
  evidence "$id" "$(first_match "$VERIFY_OUT" "$needle")"
}

# [2026-12-04 task-gate-fix-20261203-g] 变体夹具必须把 command 根从 base home 改写为
# 变体自身 home，否则 verify.sh 按变体 HOME 的 TOOL_STUB_ROOT[zcode] 展开契约后命令路径
# 全部不匹配，产生“command 不在”假阳性而掩盖真正的 matcher/timeout/event 漂移断言。
BASE_DEPLOY_ROOT="$H_VERIFY_BASE/.zcode/skills/task-planner"

H_VERIFY_MATCHER="$TMPBASE/home-verify-matcher"
mkdir -p "$H_VERIFY_MATCHER/.zcode/cli"
MATCHER_DEPLOY_ROOT="$H_VERIFY_MATCHER/.zcode/skills/task-planner"
jq --arg from "$BASE_DEPLOY_ROOT" --arg to "$MATCHER_DEPLOY_ROOT" '
  .hooks.events.PreToolUse |= map(if ((.matcher // "") | contains("Bash")) then .matcher |= gsub("Bash\\|"; "") else . end)
  | .hooks.events |= with_entries(.value |= map(.hooks |= map(.command |= gsub($from; $to))))
' "$H_VERIFY_BASE/.zcode/cli/config.json" > "$H_VERIFY_MATCHER/.zcode/cli/config.json"
check_variant "T03b" "$H_VERIFY_MATCHER" 'ZCode hook contract mismatch: matcher 不等: PreToolUse' 'matcher 去 Bash'

H_VERIFY_EVENT="$TMPBASE/home-verify-event"
mkdir -p "$H_VERIFY_EVENT/.zcode/cli"
EVENT_DEPLOY_ROOT="$H_VERIFY_EVENT/.zcode/skills/task-planner"
jq --arg from "$BASE_DEPLOY_ROOT" --arg to "$EVENT_DEPLOY_ROOT" '
  del(.hooks.events.UserPromptSubmit)
  | .hooks.events |= with_entries(.value |= map(.hooks |= map(.command |= gsub($from; $to))))
' "$H_VERIFY_BASE/.zcode/cli/config.json" > "$H_VERIFY_EVENT/.zcode/cli/config.json"
check_variant "T03c" "$H_VERIFY_EVENT" 'ZCode hook contract mismatch: 事件缺失: UserPromptSubmit' '删 UserPromptSubmit'

H_VERIFY_TIMEOUT="$TMPBASE/home-verify-timeout"
mkdir -p "$H_VERIFY_TIMEOUT/.zcode/cli"
TIMEOUT_DEPLOY_ROOT="$H_VERIFY_TIMEOUT/.zcode/skills/task-planner"
jq --arg from "$BASE_DEPLOY_ROOT" --arg to "$TIMEOUT_DEPLOY_ROOT" '
  .hooks.events.PreToolUse |= map(.hooks |= map(.timeout = 999))
  | .hooks.events |= with_entries(.value |= map(.hooks |= map(.command |= gsub($from; $to))))
' "$H_VERIFY_BASE/.zcode/cli/config.json" > "$H_VERIFY_TIMEOUT/.zcode/cli/config.json"
check_variant "T03d" "$H_VERIFY_TIMEOUT" 'ZCode hook contract mismatch: timeout 不等: PreToolUse' 'timeout 改值'

printf 'SUMMARY: PASS=%d FAIL=%d Total=%d\n' "$PASS" "$FAIL" "$((PASS + FAIL))"
[ "$FAIL" -gt 0 ] && exit 1
exit 0
