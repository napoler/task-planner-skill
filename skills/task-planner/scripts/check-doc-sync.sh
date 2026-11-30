#!/usr/bin/env bash
# check-doc-sync.sh — Detect task_plan.md staleness and force-sync if needed
#
# Usage:
#   check-doc-sync.sh [task_plan_path] [max_age_minutes]
#
# Exit codes:
#   0 = plan is fresh (mtime within threshold)
#   1 = plan is STALE — caller MUST planctl add --section actions + render to append progress entry (derived view)
#   2 = no task_plan.md found — skip (no active planning session)
#
# Falls back to config.json#plan_update_interval_minutes if max_age_minutes not given.
# [2026-10-08 task-v149 D13] 注释原引用 sync_interval_calls（不存在）；实际代码用 plan_update_interval_minutes。
# git log -S '"sync_interval_calls"' 全历史零命中（该独立键从未存在）；2337ce0 为目录搬迁 refactor 非键改名；本脚本实际读取键=plan_update_interval_minutes（与代码一致）。
# 但本脚本实际引用的是 plan_update_interval_minutes（时间间隔阈值），与 todo_sync 调用次数阈值语义不同。
# 修正注释使其与实际代码一致。

set -euo pipefail

PLAN_ARG="${1:-}"
PLAN_FILE="${PLAN_ARG:-task_plan.md}"
MAX_AGE_MINUTES="${2:-}"

# ─── stdin 单次读取（总期限 ≤2s、≤64KB；禁止二次读 stdin）────────────────────
# [2026-11-30 task-avail-hardening-20261130] 缺陷1/3: Stop/PostToolUse 无参调用时 stdin 携带 cwd/session_id；
#   同一份 payload 供计划解析与 probe 诊断复用；总预算 2s/64KB，慢速分片不无限延长。
# [2026-11-30 task-avail-hardening-20261130 N2] 三态: none(零字节)/invalid(有字节但JSON非法或不完整)/ok；
#   去掉 read -t 0 预判；对非 tty stdin 直接做一次有界读（首行 read -r -t 2 + 总预算 ≤2s、≤64KB），
#   超时/EOF 才判 none/invalid；read -t 超时(rc>128)时保留已读到的部分内容，不丢弃。
# [2026-11-30 task-avail-hardening-20261130 OLD-3] 四态: none(显式EOF无载荷)/indeterminate(超时零字节)/
#   invalid(有字节但JSON非法或不完整)/ok；非TTY超时零字节不得回退PWD。
_stdin_payload=""
_stdin_bytes=0
_stdin_cwd=""
_stdin_sid=""
_stdin_state="none"   # none | indeterminate | invalid | ok
_stdin_timed_out=0
if [ ! -t 0 ]; then
    _stdin_t0=$SECONDS
    _stdin_first=1
    while [ $(( SECONDS - _stdin_t0 )) -lt 2 ] && [ "${_stdin_bytes:-0}" -lt 65536 ]; do
        _stdin_rrc=0
        _stdin_line=""
        # N2: 首次读用 -t 2（有界等待首字节），后续用 -t 1 但受总预算约束
        _stdin_tmo=1
        [ "$_stdin_first" -eq 1 ] && _stdin_tmo=2
        IFS= read -r -t "$_stdin_tmo" _stdin_line 2>/dev/null || _stdin_rrc=$?
        _stdin_first=0
        if [ "$_stdin_rrc" -eq 0 ]; then
            _stdin_payload="${_stdin_payload}${_stdin_line}"$'\n'
            _stdin_bytes=$(( _stdin_bytes + ${#_stdin_line} + 1 ))
        elif [ "$_stdin_rrc" -gt 128 ]; then
            # N2: 超时也要保留已读到的部分内容（read 可能已将部分数据写入 _stdin_line）
            _stdin_timed_out=1
            if [ -n "$_stdin_line" ]; then
                _stdin_payload="${_stdin_payload}${_stdin_line}"
                _stdin_bytes=$(( _stdin_bytes + ${#_stdin_line} ))
            fi
            [ $(( SECONDS - _stdin_t0 )) -ge 2 ] && break
            # 首字节超时或总预算已到 → 停止
            break
        else
            # EOF (rc=1): read 仍可能填充了无换行尾的最后一行
            if [ -n "$_stdin_line" ]; then
                _stdin_payload="${_stdin_payload}${_stdin_line}"
                _stdin_bytes=$(( _stdin_bytes + ${#_stdin_line} ))
            fi
            break
        fi
    done
fi
if [ "${_stdin_bytes:-0}" -gt 0 ]; then
    if command -v jq >/dev/null 2>&1; then
        if printf '%s' "$_stdin_payload" | jq -e 'type == "object"' >/dev/null 2>&1; then
            _stdin_state="ok"
            _stdin_cwd="$(printf '%s' "$_stdin_payload" | jq -r '.cwd // empty' 2>/dev/null)" || _stdin_cwd=""
            _stdin_sid="$(printf '%s' "$_stdin_payload" | jq -r '.session_id // .sessionId // empty' 2>/dev/null)" || _stdin_sid=""
        else
            _stdin_state="invalid"
        fi
    else
        # 无 jq 时无法判定 JSON 合法性：保守按 invalid 处理，避免不完整载荷误导计划解析
        _stdin_state="invalid"
    fi
else
    # OLD-3: 显式 EOF 且零字节 → none；超时且零字节 → indeterminate（禁止 PWD 回退）
    if [ "${_stdin_timed_out:-0}" -eq 1 ]; then
        _stdin_state="indeterminate"
    else
        _stdin_state="none"
    fi
fi

# ─── probe 无条件写（stdin 非 tty 时）────────────────────────────────────────
# [2026-11-30 task-avail-hardening-20261130] probe 与计划解析/路径匹配解耦：只要 stdin 非 tty 即写 TMPDIR。
# 路径: ${TMPDIR:-/tmp}/task-planner-stop-probe[-<uid>]/<sid>.probe，sid=CLAUDE_SESSION_ID||ZCODE_SESSION_ID||default（清洗 [A-Za-z0-9_-]）。
# 内容 v2: stdin=<字节数> keys=<顶层键> shape=<k:type,...> key=<候选名> len=<n>；禁止写回复正文/用户内容。
# [2026-11-30 task-avail-hardening-20261130 N1] 安全：umask 077 + mkdir -p + owner/mode 校验；
#   拒绝 symlink/非常规目标；mktemp 同目录 + mv 原子替换；内容仅诊断元数据，不含用户内容。
# [N1-A] 目录存在时 stat（不带 -L）判型：symlink/非常规目录拒绝；mkdir 后二次 lstat；chmod 前确认真实目录；
#        父目录全局可写且不属当前用户时目录名加 uid 后缀降低碰撞。
_ds_sid_raw="${CLAUDE_SESSION_ID:-${ZCODE_SESSION_ID:-default}}"
_ds_sid="$(printf '%s' "$_ds_sid_raw" | tr -cd 'A-Za-z0-9_-')"
[ -n "$_ds_sid" ] || _ds_sid="default"
_ds_tmpbase="${TMPDIR:-/tmp}"
_ds_probe_dname="task-planner-stop-probe"
# N1-A req4: 父目录全局可写且不属于当前用户 → 加 uid 后缀降低碰撞
_ds_p_uid="$(stat -c %u "$_ds_tmpbase" 2>/dev/null || stat -f %u "$_ds_tmpbase" 2>/dev/null || echo "")"
_ds_p_mode="$(stat -c %a "$_ds_tmpbase" 2>/dev/null || stat -f %Lp "$_ds_tmpbase" 2>/dev/null || echo "")"
_ds_my_uid="$(id -u 2>/dev/null || echo "")"
case "$_ds_p_mode" in
  *[2367])
    if [ -n "$_ds_p_uid" ] && [ -n "$_ds_my_uid" ] && [ "$_ds_p_uid" != "$_ds_my_uid" ]; then
      _ds_probe_dname="task-planner-stop-probe-${_ds_my_uid}"
    fi
    ;;
esac
_ds_probe_dir="${_ds_tmpbase}/${_ds_probe_dname}"
_ds_probe_file="$_ds_probe_dir/${_ds_sid}.probe"
_ds_probe_key="none"; _ds_probe_len=0; _ds_probe_keys=""; _ds_probe_shape=""
_ds_probe_dir_ready=0
_ds_probe_dir_prepare() {
    # N1-A: 目录存在时 stat（不带 -L）判型；mkdir 后二次 lstat 防 TOCTOU；chmod 前确认真实目录
    [ "$_ds_probe_dir_ready" -eq 1 ] && return 0
    [ "$_ds_probe_dir_ready" -eq 2 ] && return 1
    local _old_umask _uid _d_uid _d_mode _l_type
    _uid="$(id -u 2>/dev/null)" || _uid=""
    # N1-A req1: 目录存在时用 stat（不带 -L）判定类型：symlink/非常规目录 → 拒绝
    if [ -e "$_ds_probe_dir" ] || [ -L "$_ds_probe_dir" ]; then
        _l_type="$(stat -c %F "$_ds_probe_dir" 2>/dev/null || stat -f %HT "$_ds_probe_dir" 2>/dev/null || echo "")"
        case "$_l_type" in
          *directory*)
            if [ -L "$_ds_probe_dir" ]; then
              printf '%s\n' "[plan] WARN probe 目录为符号链接，拒绝写入: $_ds_probe_dir" >&2
              _ds_probe_dir_ready=2; return 1
            fi
            ;;
          *)
            printf '%s\n' "[plan] WARN probe 路径存在但非常规目录(type=${_l_type:-unknown})，拒绝写入: $_ds_probe_dir" >&2
            _ds_probe_dir_ready=2; return 1
            ;;
        esac
    else
        _old_umask="$(umask)"
        umask 077
        mkdir -p "$_ds_probe_dir" 2>/dev/null || { umask "$_old_umask"; printf '%s\n' "[plan] WARN probe 目录不可创建: $_ds_probe_dir" >&2; _ds_probe_dir_ready=2; return 1; }
        umask "$_old_umask"
    fi
    # N1-A req2: mkdir -p 后再做一次 lstat 校验（防 TOCTOU 窗口内替换）
    if [ -L "$_ds_probe_dir" ]; then
        printf '%s\n' "[plan] WARN probe 目录 mkdir 后检测为符号链接(TOCTOU)，拒绝写入: $_ds_probe_dir" >&2
        _ds_probe_dir_ready=2; return 1
    fi
    _l_type="$(stat -c %F "$_ds_probe_dir" 2>/dev/null || stat -f %HT "$_ds_probe_dir" 2>/dev/null || echo "")"
    case "$_l_type" in
      *directory*) ;;
      *)
        printf '%s\n' "[plan] WARN probe 路径 mkdir 后非常规目录(type=${_l_type:-unknown})，拒绝写入: $_ds_probe_dir" >&2
        _ds_probe_dir_ready=2; return 1
        ;;
    esac
    _d_uid="$(stat -c %u "$_ds_probe_dir" 2>/dev/null || stat -f %u "$_ds_probe_dir" 2>/dev/null || echo "")"
    _d_mode="$(stat -c %a "$_ds_probe_dir" 2>/dev/null || stat -f %Lp "$_ds_probe_dir" 2>/dev/null || echo "")"
    if [ -z "$_d_uid" ] || [ -z "$_d_mode" ]; then
        printf '%s\n' "[plan] WARN probe 目录 stat 失败，放弃写入: $_ds_probe_dir" >&2
        _ds_probe_dir_ready=2; return 1
    fi
    if [ -n "$_uid" ] && [ "$_d_uid" != "$_uid" ]; then
        printf '%s\n' "[plan] WARN probe 目录 owner 非当前用户(uid=$_uid d_uid=$_d_uid)，放弃写入: $_ds_probe_dir" >&2
        _ds_probe_dir_ready=2; return 1
    fi
    # N1-A req3: chmod 前确认是真实目录（非 symlink）
    if [ -L "$_ds_probe_dir" ]; then
        printf '%s\n' "[plan] WARN probe 目录 chmod 前检测为符号链接，拒绝写入: $_ds_probe_dir" >&2
        _ds_probe_dir_ready=2; return 1
    fi
    if [ "$_d_mode" != "700" ]; then
        chmod 700 "$_ds_probe_dir" 2>/dev/null || {
            printf '%s\n' "[plan] WARN probe 目录 mode=$_d_mode 非 700 且 chmod 失败，放弃写入: $_ds_probe_dir" >&2
            _ds_probe_dir_ready=2; return 1
        }
        if [ -L "$_ds_probe_dir" ]; then
            printf '%s\n' "[plan] WARN probe 目录 chmod 后检测为符号链接，拒绝写入: $_ds_probe_dir" >&2
            _ds_probe_dir_ready=2; return 1
        fi
        _d_mode="$(stat -c %a "$_ds_probe_dir" 2>/dev/null || stat -f %Lp "$_ds_probe_dir" 2>/dev/null || echo "")"
        if [ "$_d_mode" != "700" ]; then
            printf '%s\n' "[plan] WARN probe 目录 chmod 后 mode=$_d_mode 非 700，放弃写入: $_ds_probe_dir" >&2
            _ds_probe_dir_ready=2; return 1
        fi
    fi
    _ds_probe_dir_ready=1
    return 0
}
_ds_write_probe() {
    local _pb_line="$1" _pb_tmp _old_umask
    [ -n "$_ds_probe_file" ] || return 0
    # N1: 拒绝 symlink 或已存在但非常规文件的目标
    if [ -L "$_ds_probe_file" ]; then
        printf '%s\n' "[plan] WARN probe 目标为符号链接，拒绝写入: $_ds_probe_file" >&2
        return 0
    fi
    if [ -e "$_ds_probe_file" ] && [ ! -f "$_ds_probe_file" ]; then
        printf '%s\n' "[plan] WARN probe 目标存在但非常规文件，拒绝写入: $_ds_probe_file" >&2
        return 0
    fi
    _ds_probe_dir_prepare || return 0
    _old_umask="$(umask)"
    umask 077
    _pb_tmp="$(mktemp "$_ds_probe_dir/.probe.XXXXXX" 2>/dev/null)" || { umask "$_old_umask"; printf '%s\n' "[plan] WARN probe mktemp 失败，放弃写入: $_ds_probe_dir" >&2; return 0; }
    umask "$_old_umask"
    # N1: 写入内容仅诊断元数据，不含用户内容
    printf '%s\n' "$_pb_line" > "$_pb_tmp" 2>/dev/null || { rm -f "$_pb_tmp" 2>/dev/null; return 0; }
    mv -f "$_pb_tmp" "$_ds_probe_file" 2>/dev/null || { rm -f "$_pb_tmp" 2>/dev/null; printf '%s\n' "[plan] WARN probe mv 失败，放弃写入: $_ds_probe_file" >&2; return 0; }
}
if [ ! -t 0 ] || [ -n "$_stdin_payload" ]; then
    if [ -n "$_stdin_payload" ] && command -v jq >/dev/null 2>&1; then
        _ds_probe_keys="$(printf '%s' "$_stdin_payload" | jq -r 'if type=="object" then (keys|join(",")) else "<nonjson>" end' 2>/dev/null)" || _ds_probe_keys="<nonjson>"
        [ -z "$_ds_probe_keys" ] && _ds_probe_keys="<nonjson>"
        if [ "$_ds_probe_keys" != "<nonjson>" ]; then
            _ds_probe_shape="$(printf '%s' "$_stdin_payload" | jq -r '[to_entries[] | "\(.key):\(.value|type)"] | join(",")' 2>/dev/null | head -c 300)" || _ds_probe_shape=""
            for _ds_k in response last_assistant_message message response_preview; do
                _ds_v="$(printf '%s' "$_stdin_payload" | jq -r --arg k "$_ds_k" '.[$k] // empty' 2>/dev/null)" || _ds_v=""
                if [ -n "$_ds_v" ] && [ "$_ds_v" != "null" ]; then
                    _ds_probe_key="$_ds_k"; _ds_probe_len="$(printf '%s' "$_ds_v" | wc -c | tr -d '[:space:]')"; break
                fi
            done
        fi
    fi
    _ds_pb="stdin=${_stdin_bytes:-0} state=${_stdin_state:-none} keys=${_ds_probe_keys} key=${_ds_probe_key} len=${_ds_probe_len}"
    if [ "${_stdin_bytes:-0}" -gt 0 ] 2>/dev/null && [ -n "$_ds_probe_shape" ]; then
        _ds_pb="stdin=${_stdin_bytes:-0} state=${_stdin_state:-none} keys=${_ds_probe_keys} shape=${_ds_probe_shape} key=${_ds_probe_key} len=${_ds_probe_len}"
    fi
    _ds_write_probe "$_ds_pb"
fi

# ─── 无参计划解析（仅 hook 上下文启用）──────────────────────────────────────────
# [2026-11-30 fix(hooks): verify.sh/手动调用回归] Why: 无参自动解析原本在任何非 tty stdin 场景
#   都会按 cwd/plans/*/task_plan.md 最新 mtime 回退，导致 verify.sh、手动调用等非 hook 上下文
#   在仓库根被误解析到未完成计划 → 跑全部门链 → 非零退出（check-complete rc=1 / check-doc-sync rc=1）。
#   旧语义是「无 task_plan.md → exit 0 / exit 2」。自动解析只对 Stop/PostToolUse hook 有意义，
#   因此仅在 hook 上下文启用：判据 = CLAUDE_SESSION_ID 或 ZCODE_SESSION_ID 非空（ZCode/Claude hook 注入）。
#   两变量皆空时完全恢复旧行为（保持 PLAN_FILE 默认 task_plan.md）。
# hook 上下文内行为不变：stdin 四态 ok/invalid/indeterminate/none 语义保持原样。
# [N2] invalid stdin: 不用 $PWD 回退解析计划，打印 WARN 并按无参早退语义处理（check-doc-sync rc=2）。
# [OLD-3] indeterminate (超时零字节) 同 invalid：禁止 PWD 回退，避免扫描错误计划。
_ds_in_hook_ctx=0
[ -n "${CLAUDE_SESSION_ID:-}" ] || [ -n "${ZCODE_SESSION_ID:-}" ] && _ds_in_hook_ctx=1

_ds_resolve_plan_noarg() {
    local cwd="$1" sid="$2" script_dir="$3" resolver resolved
    resolver="$script_dir/resolve-plan-dir.sh"
    if [ -n "$cwd" ] && [ -d "$cwd" ] && [ -f "$resolver" ]; then
        resolved="$(bash "$resolver" "$cwd" "$sid" 2>/dev/null)" || resolved=""
        [ -n "$resolved" ] && [ -f "$resolved" ] && { printf '%s' "$resolved"; return 0; }
    fi
    if [ -n "$cwd" ] && [ -d "$cwd/plans" ]; then
        resolved="$(ls -1t "$cwd"/plans/*/task_plan.md 2>/dev/null | head -1)" || resolved=""
        [ -n "$resolved" ] && [ -f "$resolved" ] && { printf '%s' "$resolved"; return 0; }
    fi
    # N2/OLD-3: PWD 回退仅由调用方在 stdin_state=none 时显式传入 cwd=$PWD；此处不隐式回退。
    return 1
}

if [ -z "$PLAN_ARG" ] && [ "$_ds_in_hook_ctx" -eq 1 ]; then
    _ds_script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [ "${_stdin_state:-none}" = "indeterminate" ]; then
        # OLD-3: 非TTY stdin 读取超时且零字节 —— 不回退 $PWD，避免扫描错误计划
        printf '%s\n' "[plan] WARN stdin 未在 2s 内到达，跳过本次回复面扫描并禁止 PWD 回退" >&2
        echo "[doc-sync] SKIP: stdin indeterminate (timeout, no bytes), PWD fallback disabled"
        exit 2
    fi
    if [ "${_stdin_state:-none}" = "invalid" ]; then
        # N2: 有字节但 JSON 非法/不完整 —— 不回退 $PWD，避免扫描错误计划
        printf '%s\n' "[plan] WARN stdin 载荷不完整，跳过本次回复面扫描/可用性门" >&2
        echo "[doc-sync] SKIP: stdin payload invalid, no plan resolved"
        exit 2
    fi
    # N2/OLD-3: 只有 none 时才允许按 cwd/ PWD 回退解析；ok/invalid/indeterminate 不得扫描 PWD
    _ds_resolve_cwd="${_stdin_cwd:-}"
    if [ "${_stdin_state:-none}" = "none" ] && [ -z "$_ds_resolve_cwd" ]; then
        _ds_resolve_cwd="$PWD"
    fi
    _ds_resolved=""
    if [ -n "$_ds_resolve_cwd" ]; then
        _ds_resolved="$(_ds_resolve_plan_noarg "$_ds_resolve_cwd" "$_ds_sid" "$_ds_script_dir")" || _ds_resolved=""
    fi
    if [ -n "$_ds_resolved" ]; then
        PLAN_FILE="$_ds_resolved"
    fi
fi

# Resolve absolute path
if [[ ! "$PLAN_FILE" = /* ]]; then
    PLAN_FILE="$(pwd)/$PLAN_FILE"
fi

if [[ ! -f "$PLAN_FILE" ]]; then
    echo "[doc-sync] SKIP: no task_plan.md at $PLAN_FILE"
    exit 2
fi

# ─── 读阈值：优先 CLI 参数，否则 config.json#plan_update_interval_minutes ────
# [2026-08-29] canonical：canonical source ($HOME/dev/task-planner) 优先；再尝试
# OPENCODE_SKILL_ROOT / zcode / claude stub 副本；均缺失时兜底 10 分钟。
CONFIG_FILE=""
for _c in "${TASK_PLANNER_ROOT:-$HOME/dev/task-planner}/config.json" \
          "${OPENCODE_SKILL_ROOT:-}/config.json" \
          "$HOME/.zcode/skills/task-planner/config.json" \
          "$HOME/.claude/skills/task-planner/config.json"; do
    if [ -n "$_c" ] && [ -f "$_c" ]; then CONFIG_FILE="$_c"; break; fi
done
CFG_MIN=""
if [ -n "$CONFIG_FILE" ]; then
    CFG_MIN="$(jq -r '.properties.plan_update_interval_minutes.default // 10' "$CONFIG_FILE" 2>/dev/null || true)"
fi
case "$CFG_MIN" in ''|*[!0-9]*) CFG_MIN=10 ;; esac
MAX_AGE_MINUTES="${MAX_AGE_MINUTES:-$CFG_MIN}"

# Calculate threshold in seconds
THRESHOLD_SEC=$(( MAX_AGE_MINUTES * 60 ))

# ─── [2026-11-30 task-avail-claim-gate] 可用性断言执行期提醒（warn 档，不改本脚本退出码）───
# What: 计划目录内出现「不可用/被阻塞」断言但无探测证据时，就地打印缺口行。
# Why:  事故发生在执行期报告里而非终验——若只在终验拦，方向早已按错误结论跑偏。
#       此处置 warn：只提示，不拦写、不改本脚本 rc（终验 fail-closed 在 check-complete.sh）。
_acg="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-availability-claims.sh"
if [ -f "$_acg" ]; then
    _acg_out="$(bash "$_acg" "$(dirname "$PLAN_FILE")" --warn 2>&1 || true)"
    printf '%s\n' "$_acg_out" | grep -E 'FAIL |WARN ' || true
fi

# Get file mtime in epoch seconds
FILE_MTIME=$(stat -c %Y "$PLAN_FILE" 2>/dev/null || stat -f %m "$PLAN_FILE" 2>/dev/null || echo "0")
NOW=$(date +%s)
AGE_SEC=$(( NOW - FILE_MTIME ))

if [[ "$AGE_SEC" -gt "$THRESHOLD_SEC" ]]; then
    AGE_MIN=$(( AGE_SEC / 60 ))
    echo "[doc-sync] STALE: last update ${AGE_MIN}min ago (threshold: ${MAX_AGE_MINUTES}min)"
    echo "[doc-sync] ACTION: Edit $PLAN_FILE to append progress entry"
    echo "[doc-sync] MTIME: $(date -d "@$FILE_MTIME" '+%Y-%m-%d %H:%M' 2>/dev/null || python3 -c "from datetime import datetime; print(datetime.fromtimestamp($FILE_MTIME).strftime('%Y-%m-%d %H:%M'))")"
    exit 1
else
    AGE_MIN=$(( AGE_SEC / 60 ))
    echo "[doc-sync] FRESH: last update ${AGE_MIN}min ago"
    exit 0
fi
