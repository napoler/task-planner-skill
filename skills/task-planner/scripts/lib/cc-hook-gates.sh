# cc-hook-gates.sh — check-complete.sh 抽出的 stdin 读取 + hook 上下文计划解析 + RESEARCH-FOOTING GATE 段
# What: 被 check-complete.sh source，承载原 22-577 行机械搬移代码；Why: 按功能拆文件降低单文件体积，命令行用法不变（brief 条15）
# ─── stdin 单次读取（总期限 ≤2s、≤64KB；禁止二次读 stdin）────────────────────
# [2026-11-30 task-avail-hardening-20261130] 缺陷3: 原逐行 read -t 1 无总上限，慢速分片可无限延长；
#   改为 SECONDS 总预算 2s + 64KB 上限 + EOF/超时即停。
# [2026-11-30 task-avail-hardening-20261130] 缺陷1: Stop hook 无参调用时 stdin 携带 cwd/session_id，
#   需先读 stdin 再解析计划路径；同一份 _stdin_payload 供回复面扫描复用，不得二次读。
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
            # 首字节超时(2s已耗尽) 或 总预算已到 → 停止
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

# ─── probe 无条件写（stdin 非 tty 时，N1+N2：先于计划解析/早退）────────────
# [2026-11-30 task-avail-hardening-20261130] probe 与计划解析/路径匹配解耦：只要 stdin 非 tty 即写 TMPDIR。
# 路径: ${TMPDIR:-/tmp}/task-planner-stop-probe[-<uid>]/<sid>.probe
# <sid> 优先 CLAUDE_SESSION_ID，其次 ZCODE_SESSION_ID，否则 default；只保留 [A-Za-z0-9_-]。
# 内容 v2: stdin=<字节数> keys=<顶层键> shape=<k:type,...> key=<候选名> len=<n>；禁止写回复正文/用户内容。
# [N1] umask 077 + mkdir -p + owner/mode 校验；拒绝 symlink/非常规目标；mktemp 同目录 + mv 原子替换。
# [N1-A] 目录存在时 stat（不带 -L）判型：symlink/非常规目录拒绝；mkdir 后二次 lstat；chmod 前确认真实目录；
#        父目录全局可写且不属当前用户时目录名加 uid 后缀降低碰撞。
# [N2] probe 必须在 invalid-stdin 早退前写入，否则诊断证据丢失。
_rsp_sid_raw="${CLAUDE_SESSION_ID:-${ZCODE_SESSION_ID:-default}}"
_rsp_sid="$(printf '%s' "$_rsp_sid_raw" | tr -cd 'A-Za-z0-9_-')"
[ -n "$_rsp_sid" ] || _rsp_sid="default"
_rsp_tmpbase="${TMPDIR:-/tmp}"
_rsp_probe_dname="task-planner-stop-probe"
# N1-A req4: 父目录全局可写且不属于当前用户 → 加 uid 后缀降低碰撞
_rsp_p_uid="$(stat -c %u "$_rsp_tmpbase" 2>/dev/null || stat -f %u "$_rsp_tmpbase" 2>/dev/null || echo "")"
_rsp_p_mode="$(stat -c %a "$_rsp_tmpbase" 2>/dev/null || stat -f %Lp "$_rsp_tmpbase" 2>/dev/null || echo "")"
_rsp_my_uid="$(id -u 2>/dev/null || echo "")"
case "$_rsp_p_mode" in
  *[2367])
    if [ -n "$_rsp_p_uid" ] && [ -n "$_rsp_my_uid" ] && [ "$_rsp_p_uid" != "$_rsp_my_uid" ]; then
      _rsp_probe_dname="task-planner-stop-probe-${_rsp_my_uid}"
    fi
    ;;
esac
_rsp_probe_dir="${_rsp_tmpbase}/${_rsp_probe_dname}"
_rsp_probe_file="$_rsp_probe_dir/${_rsp_sid}.probe"
_rsp_key="none"; _rsp_text=""; _rsp_len=0
_rsp_stdin_bytes="${_stdin_bytes:-0}"; _rsp_keys=""; _rsp_shape=""
_rsp_probe_dir_ready=0
_rsp_probe_dir_prepare() {
    # N1: 目录创建/校验（只做一次）；不符则 WARN 并放弃写入
    # N1-A: 目录存在时 stat（不带 -L）判型；mkdir 后二次 lstat 防 TOCTOU；chmod 前确认真实目录
    [ "$_rsp_probe_dir_ready" -eq 1 ] && return 0
    [ "$_rsp_probe_dir_ready" -eq 2 ] && return 1
    local _old_umask _uid _d_uid _d_mode _d_type _l_type
    _uid="$(id -u 2>/dev/null)" || _uid=""
    # N1-A req1: 目录存在时用 stat（不带 -L）判定类型：symlink/非常规目录 → 拒绝
    if [ -e "$_rsp_probe_dir" ] || [ -L "$_rsp_probe_dir" ]; then
        _l_type="$(stat -c %F "$_rsp_probe_dir" 2>/dev/null || stat -f %HT "$_rsp_probe_dir" 2>/dev/null || echo "")"
        case "$_l_type" in
          *directory*)
            # 仍需排除 symlink-to-directory：-L 与非 -L 目标不同时为 symlink
            if [ -L "$_rsp_probe_dir" ]; then
              printf '%s\n' "[plan] WARN probe 目录为符号链接，拒绝写入: $_rsp_probe_dir" >&2
              _rsp_probe_dir_ready=2; return 1
            fi
            ;;
          *)
            printf '%s\n' "[plan] WARN probe 路径存在但非常规目录(type=${_l_type:-unknown})，拒绝写入: $_rsp_probe_dir" >&2
            _rsp_probe_dir_ready=2; return 1
            ;;
        esac
    else
        _old_umask="$(umask)"
        umask 077
        mkdir -p "$_rsp_probe_dir" 2>/dev/null || { umask "$_old_umask"; printf '%s\n' "[plan] WARN probe 目录不可创建: $_rsp_probe_dir" >&2; _rsp_probe_dir_ready=2; return 1; }
        umask "$_old_umask"
    fi
    # N1-A req2: mkdir -p 后再做一次 lstat 校验（防 TOCTOU 窗口内替换）
    if [ -L "$_rsp_probe_dir" ]; then
        printf '%s\n' "[plan] WARN probe 目录 mkdir 后检测为符号链接(TOCTOU)，拒绝写入: $_rsp_probe_dir" >&2
        _rsp_probe_dir_ready=2; return 1
    fi
    _l_type="$(stat -c %F "$_rsp_probe_dir" 2>/dev/null || stat -f %HT "$_rsp_probe_dir" 2>/dev/null || echo "")"
    case "$_l_type" in
      *directory*) ;;
      *)
        printf '%s\n' "[plan] WARN probe 路径 mkdir 后非常规目录(type=${_l_type:-unknown})，拒绝写入: $_rsp_probe_dir" >&2
        _rsp_probe_dir_ready=2; return 1
        ;;
    esac
    _d_uid="$(stat -c %u "$_rsp_probe_dir" 2>/dev/null || stat -f %u "$_rsp_probe_dir" 2>/dev/null || echo "")"
    _d_mode="$(stat -c %a "$_rsp_probe_dir" 2>/dev/null || stat -f %Lp "$_rsp_probe_dir" 2>/dev/null || echo "")"
    if [ -z "$_d_uid" ] || [ -z "$_d_mode" ]; then
        printf '%s\n' "[plan] WARN probe 目录 stat 失败，放弃写入: $_rsp_probe_dir" >&2
        _rsp_probe_dir_ready=2; return 1
    fi
    if [ -n "$_uid" ] && [ "$_d_uid" != "$_uid" ]; then
        printf '%s\n' "[plan] WARN probe 目录 owner 非当前用户(uid=$_uid d_uid=$_d_uid)，放弃写入: $_rsp_probe_dir" >&2
        _rsp_probe_dir_ready=2; return 1
    fi
    # N1-A req3: chmod 前确认是真实目录（非 symlink）
    if [ -L "$_rsp_probe_dir" ]; then
        printf '%s\n' "[plan] WARN probe 目录 chmod 前检测为符号链接，拒绝写入: $_rsp_probe_dir" >&2
        _rsp_probe_dir_ready=2; return 1
    fi
    if [ "$_d_mode" != "700" ]; then
        chmod 700 "$_rsp_probe_dir" 2>/dev/null || {
            printf '%s\n' "[plan] WARN probe 目录 mode=$_d_mode 非 700 且 chmod 失败，放弃写入: $_rsp_probe_dir" >&2
            _rsp_probe_dir_ready=2; return 1
        }
        # chmod 后再次 lstat 确认仍是目录且非 symlink
        if [ -L "$_rsp_probe_dir" ]; then
            printf '%s\n' "[plan] WARN probe 目录 chmod 后检测为符号链接，拒绝写入: $_rsp_probe_dir" >&2
            _rsp_probe_dir_ready=2; return 1
        fi
        _d_mode="$(stat -c %a "$_rsp_probe_dir" 2>/dev/null || stat -f %Lp "$_rsp_probe_dir" 2>/dev/null || echo "")"
        if [ "$_d_mode" != "700" ]; then
            printf '%s\n' "[plan] WARN probe 目录 chmod 后 mode=$_d_mode 非 700，放弃写入: $_rsp_probe_dir" >&2
            _rsp_probe_dir_ready=2; return 1
        fi
    fi
    _rsp_probe_dir_ready=1
    return 0
}
_rsp_write_probe() {
    # $1=stdin_bytes $2=state $3=keys $4=shape $5=key $6=len
    [ -n "$_rsp_probe_file" ] || return 0
    local _pb_stdin="${1:-0}" _pb_state="${2:-none}" _pb_keys="${3:-}" _pb_shape="${4:-}" _pb_key="${5:-none}" _pb_len="${6:-0}"
    local _pb_line _pb_tmp _old_umask
    # N1: 拒绝 symlink 或已存在但非常规文件的目标
    if [ -L "$_rsp_probe_file" ]; then
        printf '%s\n' "[plan] WARN probe 目标为符号链接，拒绝写入: $_rsp_probe_file" >&2
        return 0
    fi
    if [ -e "$_rsp_probe_file" ] && [ ! -f "$_rsp_probe_file" ]; then
        printf '%s\n' "[plan] WARN probe 目标存在但非常规文件，拒绝写入: $_rsp_probe_file" >&2
        return 0
    fi
    _rsp_probe_dir_prepare || return 0
    _pb_line="stdin=${_pb_stdin} state=${_pb_state} keys=${_pb_keys} key=${_pb_key} len=${_pb_len}"
    if [ "${_pb_stdin}" -gt 0 ] 2>/dev/null && [ -n "${_pb_shape}" ]; then
        _pb_line="stdin=${_pb_stdin} state=${_pb_state} keys=${_pb_keys} shape=${_pb_shape} key=${_pb_key} len=${_pb_len}"
    fi
    _old_umask="$(umask)"
    umask 077
    _pb_tmp="$(mktemp "$_rsp_probe_dir/.probe.XXXXXX" 2>/dev/null)" || { umask "$_old_umask"; printf '%s\n' "[plan] WARN probe mktemp 失败，放弃写入: $_rsp_probe_dir" >&2; return 0; }
    umask "$_old_umask"
    # N1: 写入内容仅诊断元数据，不含用户内容
    printf '%s\n' "$_pb_line" > "$_pb_tmp" 2>/dev/null || { rm -f "$_pb_tmp" 2>/dev/null; return 0; }
    mv -f "$_pb_tmp" "$_rsp_probe_file" 2>/dev/null || { rm -f "$_pb_tmp" 2>/dev/null; printf '%s\n' "[plan] WARN probe mv 失败，放弃写入: $_rsp_probe_file" >&2; return 0; }
}
if [ ! -t 0 ] || [ -n "$_stdin_payload" ]; then
    # stdin 非 tty（或已消费到 payload）时无条件写 probe
    if [ -n "$_stdin_payload" ] && command -v jq >/dev/null 2>&1; then
        # keys: 合法 JSON 取顶层键名；非 JSON 记 <nonjson>
        _rsp_keys="$(printf '%s' "$_stdin_payload" | jq -r 'if type=="object" then (keys|join(",")) else "<nonjson>" end' 2>/dev/null)" || _rsp_keys="<nonjson>"
        [ -z "$_rsp_keys" ] && _rsp_keys="<nonjson>"
        if [ "$_rsp_keys" != "<nonjson>" ]; then
            # shape: 仅键名与值类型，截断至 300 字节；禁止写回复正文/用户内容
            _rsp_shape="$(printf '%s' "$_stdin_payload" | jq -r '[to_entries[] | "\(.key):\(.value|type)"] | join(",")' 2>/dev/null | head -c 300)" || _rsp_shape=""
            for _rsp_k in response last_assistant_message message response_preview; do
                _rsp_v="$(printf '%s' "$_stdin_payload" | jq -r --arg k "$_rsp_k" '.[$k] // empty' 2>/dev/null)" || _rsp_v=""
                if [ -n "$_rsp_v" ] && [ "$_rsp_v" != "null" ]; then
                    _rsp_key="$_rsp_k"; _rsp_text="$_rsp_v"; break
                fi
            done
            _rsp_len="$(printf '%s' "$_rsp_text" | wc -c | tr -d '[:space:]')"
        fi
    fi
    _rsp_write_probe "$_rsp_stdin_bytes" "${_stdin_state:-none}" "$_rsp_keys" "$_rsp_shape" "$_rsp_key" "$_rsp_len"
fi

# ─── 无参计划解析（仅 hook 上下文启用）──────────────────────────────────────────
# [2026-11-30 fix(hooks): verify.sh/手动调用回归] Why: 无参自动解析原本在任何非 tty stdin 场景
#   都会按 cwd/plans/*/task_plan.md 最新 mtime 回退，导致 verify.sh、手动调用等非 hook 上下文
#   在仓库根被误解析到未完成计划 → 跑全部门链 → 非零退出（check-complete rc=1 / check-doc-sync rc=1）。
#   旧语义是「无 task_plan.md → exit 0 / exit 2」。自动解析只对 Stop/PostToolUse hook 有意义，
#   因此仅在 hook 上下文启用：判据 = CLAUDE_SESSION_ID 或 ZCODE_SESSION_ID 非空（ZCode/Claude hook 注入）。
#   两变量皆空时完全恢复旧行为（保持 PLAN_FILE 默认 task_plan.md）。
# hook 上下文内行为不变：stdin 四态 ok/invalid/indeterminate/none 语义保持原样。
# 优先: stdin cwd + session_id → resolve-plan-dir.sh；回退: <cwd>/plans/*/task_plan.md 最新 mtime；
# 全部失败保持原早退语义（check-complete 早退 rc=0，见下方 [ ! -f "$PLAN_FILE" ]）。
# [N2] invalid stdin: 不用 $PWD 回退解析计划，打印 WARN 并按无参早退语义处理（rc=0）。
# [OLD-3] indeterminate (超时零字节) 同 invalid：禁止 PWD 回退，避免扫描错误计划。
_cc_in_hook_ctx=0
[ -n "${CLAUDE_SESSION_ID:-}" ] || [ -n "${ZCODE_SESSION_ID:-}" ] && _cc_in_hook_ctx=1

_cc_resolve_plan_noarg() {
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

if [ -z "$PLAN_ARG" ] && [ "$_cc_in_hook_ctx" -eq 1 ]; then
    _cc_script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    if [ "${_stdin_state:-none}" = "indeterminate" ]; then
        # OLD-3: 非TTY stdin 读取超时且零字节 —— 不回退 $PWD，避免扫描错误计划
        printf '%s\n' "[plan] WARN stdin 未在 2s 内到达，跳过本次回复面扫描并禁止 PWD 回退" >&2
        # 保持 check-complete 无参早退语义：rc=0
        exit 0
    fi
    if [ "${_stdin_state:-none}" = "invalid" ]; then
        # N2: 有字节但 JSON 非法/不完整 —— 不回退 $PWD，避免扫描错误计划
        printf '%s\n' "[plan] WARN stdin 载荷不完整，跳过本次回复面扫描/可用性门" >&2
        # 保持 check-complete 无参早退语义：rc=0
        exit 0
    fi
    # N2/OLD-3: 只有 none 时才允许按 cwd/ PWD 回退解析；ok/invalid/indeterminate 不得扫描 PWD
    _cc_resolve_cwd="${_stdin_cwd:-}"
    if [ "${_stdin_state:-none}" = "none" ] && [ -z "$_cc_resolve_cwd" ]; then
        _cc_resolve_cwd="$PWD"
    fi
    _cc_resolved=""
    if [ -n "$_cc_resolve_cwd" ]; then
        _cc_resolved="$(_cc_resolve_plan_noarg "$_cc_resolve_cwd" "$_stdin_sid" "$_cc_script_dir")" || _cc_resolved=""
    fi
    if [ -n "$_cc_resolved" ]; then
        PLAN_FILE="$_cc_resolved"
    fi
    # 未解析到则保持默认 task_plan.md，沿用既有早退 rc=0
fi

# ─── [2026-11-30 task-avail-fix2] RESPONSE-AVAILABILITY GATE（Stop 回复面扫描）──
# What: Stop hook 读取 stdin JSON 载荷中的模型回复文本，复用 check-availability-claims.sh
#       的同一词表/锚语义扫描「直接说给用户」的可用性断言；缺证据仅告警不阻断。
# Why:  落盘门（后文 AVAILABILITY-CLAIM GATE）只看 progress/delivery-summary/reports。
#       事故 sess_9a35ee07：「浏览器不可用」直接回复用户、未落盘 → 落盘门看不到。
#       Stop matcher 看 response preview，stdin 载荷可携带回复文本；本段把回复面纳入同一
#       证据门的 warn 观测面。
# 约束: 只告警不阻断（stdout [avail-response] WARN），不得 exit 2、不得改既有 rc；
#       stdin 非管道/空/无 jq/无门脚本/无 plan-state → 整段 fail-open；
#       手动 `bash check-complete.sh <file>` 不阻塞（read -t 0 探测）。
# 位置: PLAN_FILE 解析之后、所有门之前；stdin 只读一次；EXIT trap 保证任何早退路径
#       （含后续门 exit 1/2）都写 probe 且在保留原 rc 的前提下输出告警。
# [2026-11-30 task-stop-probe-20261130] probe 诊断增强：记录 stdin 字节数、顶层 keys、
# shape(key:type) 摘要，区分「无 stdin」与「有 JSON 但候选键未命中」；禁止写回复正文/用户内容。
# [2026-11-30 task-avail-hardening-20261130] probe 已在计划解析前无条件写入（见上方）；
# 此处仅保留 plan_dir（依赖解析后的 PLAN_FILE）供回复面扫描 EXIT trap 使用。
_rsp_plan_dir="$(cd "$(dirname "$PLAN_FILE")" 2>/dev/null && pwd)" || _rsp_plan_dir=""


_rsp_scan_on_exit() {
    local _rsp_exit_rc=$?
    local _rsp_skill_root _rsp_gate _rsp_ps _rsp_tmp _rsp_out _rsp_rc2 _rsp_line
    _rsp_skill_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
    _rsp_gate="$_rsp_skill_root/scripts/check-availability-claims.sh"
    _rsp_ps="$_rsp_plan_dir/plan-state.json"
    if [ "$_rsp_key" != "none" ] && [ -n "$_rsp_text" ] \
       && [ -n "$_rsp_plan_dir" ] && [ -f "$_rsp_gate" ] && [ -f "$_rsp_ps" ] \
       && command -v python3 >/dev/null 2>&1; then
        _rsp_tmp="$(mktemp -d "${TMPDIR:-/tmp}/avail-rsp.XXXXXX" 2>/dev/null)" || _rsp_tmp=""
        if [ -n "$_rsp_tmp" ] && [ -d "$_rsp_tmp" ]; then
            _RSP_TEXT="$_rsp_text" python3 - "$_rsp_ps" "$_rsp_tmp/plan-state.json" "$_rsp_tmp/progress.md" <<'PYRSP' 2>/dev/null
import json, os, sys
src, dst_state, dst_prog = sys.argv[1], sys.argv[2], sys.argv[3]
text = os.environ.get('_RSP_TEXT', '')
try:
    doc = json.load(open(src, encoding='utf-8'))
except Exception:
    doc = {}
faces = doc.get('evidence_faces') if isinstance(doc, dict) else []
if not isinstance(faces, list):
    faces = []
out = {
    'schema_version': 1,
    'task_id': 'stop-response-scan',
    'plan_tier': 'standard',
    'execution_lane': 'L1',
    'created_at': '2026-12-01T00:00:00Z',
    'updated_at': '2026-12-01T00:00:00Z',
    'evidence_faces': faces,
}
open(dst_state, 'w', encoding='utf-8').write(json.dumps(out, ensure_ascii=False))
open(dst_prog, 'w', encoding='utf-8').write('## Response Scan\n' + text + '\n')
PYRSP
            _rsp_rc2=0
            _rsp_out="$(bash "$_rsp_gate" "$_rsp_tmp" --warn 2>&1)" || _rsp_rc2=$?
            if printf '%s' "$_rsp_out" | grep -qE 'FAIL|WARN'; then
                while IFS= read -r _rsp_line; do
                    case "$_rsp_line" in
                        *FAIL*|*WARN*)
                            printf '[avail-response] WARN %s\n' "$_rsp_line"
                            ;;
                    esac
                done <<EOF_RSP
$_rsp_out
EOF_RSP
            fi
            rm -rf "$_rsp_tmp" 2>/dev/null || true
            : "$_rsp_rc2"
        fi
    fi
    # [2026-12-03 task-stop-causes-20261203] 失败出口输出可执行下一步：终验 FAIL 只报原因会让代理
    # 以"失败说明"收尾（形态B判例 task-tpi-real-task-002 终验两次 rc=1 后停在 attest 未锁定）。
    # 带 [next] 后代理可同回合自愈。fail-open：取不到下一步时静默跳过，不影响原 rc。
    if [ "$_rsp_exit_rc" -ne 0 ] && [ -n "$_rsp_plan_dir" ]; then
        _rsp_next="$(python3 "$_rsp_skill_root/scripts/planctl.py" recover --plan-dir "$_rsp_plan_dir" --fields next_step --max-lines 3 2>/dev/null | sed -n 's/^Next Step: //p' | head -n1)"
        [ -n "$_rsp_next" ] && echo "[next] $_rsp_next" >&2
    fi
    exit "$_rsp_exit_rc"
}
trap '_rsp_scan_on_exit' EXIT

# [2026-11-27 Task 6] USER-GATE LEDGER GATE — decisions 未决用户决定拒终验
# What: 同目录 plan-state.json 的 decisions 中只要有一条 blocking:true 且 confirmed 非 true → exit 1；
#       confirmed:true 或存量条目无这两个字段 → 放行；权威源不可读/结构异常 → exit 2（环境错误，曝光）。
# Why: 原终验只看 Phase 勾选/goal/VC 等簿记面，不消费用户裁决账本：等待用户决定的计划可被报成
#       COMPLETE。门置于所有早退之前，连「无 task_plan.md」的调用也无法绕过拒锁。
# 约束: 通用账本，不与 G1-G12 编号绑定；仅 python3 缺失时显式 fail-open（门自身故障惯例）；
#       权威源不可读或结构异常（含根非 object、decisions 非 array、行非 object、布尔字段类型非法）
#       一律 rc2 fail-closed——review F1：此前这些形态静默放行，等于把权威源损坏当成"无未决"。
USER_GATE_DIR="$(cd "$(dirname "$PLAN_FILE")" 2>/dev/null && pwd)" || USER_GATE_DIR=""
USER_GATE_STATE="${USER_GATE_DIR:-.}/plan-state.json"
if [ -f "$USER_GATE_STATE" ]; then
    # fd3 重定向失败不会启动 python3，若落到通用分支会 fail-open；先用实际 open 探测并 rc2 曝光。
    if ! ( : < "$USER_GATE_STATE" ) 2>/dev/null; then
        printf '[user-gate] rc2: 权威源结构异常/不可读，终验终止（环境错误）\n' >&2
        exit 2
    fi
    if command -v python3 >/dev/null 2>&1; then
        # heredoc 占 fd0，目标 JSON 挂 fd3 供 Python 读原文（Task 5 /dev/stdin 坑，避免读到源码尾）。
        ug_result="$(python3 - "$USER_GATE_STATE" 3<"$USER_GATE_STATE" <<'PYUG'
import json, sys

def rc2(reason):
    print(f"[user-gate] rc2 权威源结构异常: {reason}", file=sys.stderr)
    raise SystemExit(2)

try:
    try:
        with open("/dev/fd/3", encoding="utf-8") as fh:
            doc = json.load(fh)
    except Exception as exc:
        rc2(f"plan-state.json 不可读或解析失败: {exc}")
    if not isinstance(doc, dict):
        rc2("根必须是 object")
    decisions = doc.get("decisions", [])
    if not isinstance(decisions, list):
        rc2(f"decisions 必须是 array（实际 {type(decisions).__name__}）")
    for row in decisions:
        if not isinstance(row, dict):
            rc2(f"decisions[] 元素必须是 object（实际 {type(row).__name__}）")
        for key in ("blocking", "confirmed"):
            if key in row and not isinstance(row[key], bool):
                rc2(f"decisions[].{key} 必须是 boolean（实际 {row[key]!r}）")
    pending = [str(row.get("id") or "<no-id>") for row in decisions
               if row.get("blocking") is True and row.get("confirmed") is not True]
    print("BLOCK:" + ",".join(pending) if pending else "OK")
except Exception as exc:  # 未预期异常也按权威源异常 fail-closed，禁止 traceback + rc=0 形态
    rc2(f"未预期判定异常: {exc}")
PYUG
)"
        ug_rc=$?
        case "$ug_rc" in
            0)
                case "$ug_result" in
                    BLOCK*)
                        printf '[user-gate] FAIL: blocking 用户决定尚未确认 (%s) — 取得用户确认并把 decisions[].confirmed 置 true 后重跑终验\n' "${ug_result#BLOCK:}" >&2
                        exit 1
                        ;;
                    OK) printf '[user-gate] OK: decisions 无未决 blocking 项（含存量无字段条目）\n' >&2 ;;
                    *) printf '[user-gate] rc2: 权威源结构异常/不可读（未知判定结果 %s），终验终止（环境错误）\n' "$ug_result" >&2; exit 2 ;;
                esac
                ;;
            2) printf '[user-gate] rc2: 权威源结构异常/不可读，终验终止（环境错误）\n' >&2; exit 2 ;;
            *) printf '[user-gate] rc2: 权威源结构异常/不可读（python3 判定异常 rc=%s），终验终止（环境错误）\n' "$ug_rc" >&2; exit 2 ;;
        esac
    else
        printf '[user-gate] ⚠ python3 缺失，账本门 fail-open（不阻断终验）\n' >&2
        # [2026-12-03 S24/C-2] What: python3 缺失放行前追加 FAILOPEN 留痕（目录=既有 USER_GATE_DIR）；Why: 静默放行须可审计，CLI 子进程不改 rc 与判定语义。
        [ -f "$_CC_WAIVER_LIB" ] && [ -n "${USER_GATE_DIR:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$USER_GATE_DIR" --gate check-complete.sh --kind FAILOPEN --via "USER-GATE LEDGER GATE python3 缺失" || true
    fi
fi

if [ ! -f "$PLAN_FILE" ]; then
    echo "[plan] No task_plan.md found — no active planning session."
    exit 0
fi

# ─── [2026-11-30 task-avail-claim-gate] AVAILABILITY-CLAIM GATE（Rule 97.8）─────────────
# What: 交付面「不可用/无法调用/被阻塞」类断言必须逐条绑定 evidence_faces(face=availability)
#       记录（由 probe-channel.sh 实际执行产生）；无证据即拒交付。
# Why:  Rule 35 / Rule 97 两次纯文本治理后仍复发（事故 sess_9a35ee07：本会话 IAB attach 失败
#       被写成「浏览器不可用」）。在活动计划确认后、其余簿记门前，避免被后续 skip 绕过。
# 约束: 门脚本缺失/自身异常 → fail-open 但 stderr 可见（沿用本文件既有惯例）；
#       计划无断言词时门内部直接 PASS(no-claim)，存量计划零影响。
_acg_gate="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/check-availability-claims.sh"
_acg_dir="$(cd "$(dirname "$PLAN_FILE")" 2>/dev/null && pwd)"
if [ -f "$_acg_gate" ] && [ -n "$_acg_dir" ]; then
    _acg_out="$(bash "$_acg_gate" "$_acg_dir" --enforce 2>&1)"; _acg_rc=$?
    printf '%s\n' "$_acg_out" | grep -E 'FAIL|WARN|SKIP legacy|PASS\(' >&2 || true
    if [ "$_acg_rc" -eq 1 ]; then
        printf '[plan] AVAILABILITY-CLAIM GATE FAILED (Rule 97.8: 可用性断言缺探测证据，拒交付)\n' >&2
        exit 1
    elif [ "$_acg_rc" -ne 0 ]; then
        printf '[avail-gate] ⚠ 门自身异常 rc=%s（fail-open 不阻断；请检查 plan-state.json 可解析性）\n' "$_acg_rc" >&2
        # [2026-12-03 S24/C-2] What: 门自身异常 rc≠0/1 放行前追加 FAILOPEN 留痕（目录=既有 _acg_dir）；Why: 静默放行须可审计，CLI 子进程不改 rc 与判定语义。
        [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_acg_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_acg_dir" --gate check-complete.sh --kind FAILOPEN --via "AVAILABILITY-CLAIM GATE 门自身异常 rc=$_acg_rc" || true
    fi
else
    # [2026-12-03 S25/C-3] What: 门脚本缺失从 fail-open 改为终验 FAIL（exit 1，文案点名脚本并提示重新部署）；Why: 修复缺陷6——门不存在时仍可完成动作=静默绕过；计划目录不可解析仍维持原 fail-open 留痕口径，门自身 rc=2 分支不动。
    if [ ! -f "$_acg_gate" ]; then
        printf '[avail-gate] ✗ 门脚本缺失（终验 FAIL；请重新部署）: %s\n' "$_acg_gate" >&2
        printf '[plan] AVAILABILITY-CLAIM GATE FAILED (门脚本缺失，无法执行检查，请重新部署后重跑终验)\n' >&2
        [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_acg_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_acg_dir" --gate check-complete.sh --kind FAILOPEN --via "AVAILABILITY-CLAIM GATE 门脚本缺失或计划目录不可解析" || true
        exit 1
    fi
    printf '[avail-gate] ⚠ 计划目录不可解析（fail-open 不阻断）\n' >&2
    # [2026-12-03 S24/C-2] What: 目录不可解析放行前追加 FAILOPEN 留痕（目录推导不出则跳过）；Why: 静默放行须可审计，CLI 子进程不改 rc 与判定语义。
    [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_acg_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_acg_dir" --gate check-complete.sh --kind FAILOPEN --via "AVAILABILITY-CLAIM GATE 门脚本缺失或计划目录不可解析" || true
fi

# ─── [2026-11-30 task-avail-claim-gate] 纠正消费提醒（warn，不阻断）──────────────
# What: 计划已记录 [correction#N] 但无 [correction-handled] 修订登记时提示。
# Why:  用户连纠多轮仍按原方向推进是判例的直接症状；终验此刻只提醒，不制造新的死锁。
if [ -f "$_acg_dir/plan-state.json" ]; then
    _corr_n="$(grep -o '\[correction#[0-9]*\]' "$_acg_dir/plan-state.json" 2>/dev/null | wc -l | tr -d ' ')"
    _corr_h="$(grep -o '\[correction-handled\]' "$_acg_dir/plan-state.json" 2>/dev/null | wc -l | tr -d ' ')"
    if [ "${_corr_n:-0}" -gt 0 ] && [ "${_corr_h:-0}" -eq 0 ]; then
        printf '[correction] WARN 本计划已有 %s 次用户纠正但无 [correction-handled] 修订登记（Rule 98/97.8）\n' "$_corr_n" >&2
    fi
fi

# ─── [2026-11-30 task-decision-evidence] DECISION-EVIDENCE GATE ─────────────────────
# What: decisions[] 每条选择必须可追溯（rationale>=8 字符 + 可解析锚 file:line/[ev:]/[err:]）；
#       方向性决策必须引用第一手证据（[ev:<id>] face=availability 或 [err:<id>]）。
# Why:  决策缺依据/锚不可审计；方向变更仅凭 file:line 不能证明当时探测或失败事实。
# 约束: 门脚本缺失/自身异常 → fail-open 但 stderr 可见（与 AVAILABILITY-CLAIM GATE 同范式）；
#       rc=1 拒交付；rc=2 环境/输入错误 fail-open；legacy(created_at<2026-12-01)/DECISION_GATE_SKIP=1 SKIP。
_dec_gate="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/check-decision-evidence.sh"
_dec_dir="$(cd "$(dirname "$PLAN_FILE")" 2>/dev/null && pwd)"
if [ -f "$_dec_gate" ] && [ -n "$_dec_dir" ]; then
    _dec_out="$(bash "$_dec_gate" "$_dec_dir" --enforce 2>&1)"; _dec_rc=$?
    printf '%s\n' "$_dec_out" | grep -E 'FAIL|WARN|SKIP|PASS' >&2 || true
    if [ "$_dec_rc" -eq 1 ]; then
        printf '[plan] DECISION-EVIDENCE GATE FAILED (决策证据缺失/锚不可解析/方向变更无第一手证据，拒交付)\n' >&2
        exit 1
    elif [ "$_dec_rc" -ne 0 ]; then
        printf '[decision-gate] ⚠ 门自身异常 rc=%s（fail-open 不阻断；请检查 plan-state.json 可解析性）\n' "$_dec_rc" >&2
        # [2026-12-03 S24/C-2] What: 门自身异常 rc≠0/1 放行前追加 FAILOPEN 留痕（目录=既有 _dec_dir）；Why: 静默放行须可审计，CLI 子进程不改 rc 与判定语义。
        [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_dec_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_dec_dir" --gate check-complete.sh --kind FAILOPEN --via "DECISION-EVIDENCE GATE 门自身异常 rc=$_dec_rc" || true
    fi
else
    # [2026-12-03 S25/C-3] What: 门脚本缺失从 fail-open 改为终验 FAIL（exit 1，文案点名脚本并提示重新部署）；Why: 修复缺陷6——门不存在时决策证据无从校验；计划目录不可解析维持原 fail-open 留痕口径，门自身 rc=2 分支不动。
    if [ ! -f "$_dec_gate" ]; then
        printf '[decision-gate] ✗ 门脚本缺失（终验 FAIL；请重新部署）: %s\n' "$_dec_gate" >&2
        printf '[plan] DECISION-EVIDENCE GATE FAILED (门脚本缺失，无法校验决策证据，请重新部署后重跑终验)\n' >&2
        [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_dec_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_dec_dir" --gate check-complete.sh --kind FAILOPEN --via "DECISION-EVIDENCE GATE 门脚本缺失或计划目录不可解析" || true
        exit 1
    fi
    printf '[decision-gate] ⚠ 计划目录不可解析（fail-open 不阻断）\n' >&2
    # [2026-12-03 S24/C-2] What: 目录不可解析放行前追加 FAILOPEN 留痕（目录推导不出则跳过）；Why: 静默放行须可审计，CLI 子进程不改 rc 与判定语义。
    [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_dec_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_dec_dir" --gate check-complete.sh --kind FAILOPEN --via "DECISION-EVIDENCE GATE 门脚本缺失或计划目录不可解析" || true
fi

# ─── [2026-11-30 task-decision-evidence] RESEARCH FOOTING GATE ──────────────────────
# What: 工程面任务（文本命中 接口/API/SDK/依赖/…）必须有可解析权威来源清单（resources[].locator）；
#       同一 trigger/root_cause 重复 >=2 次必须先有带可解析锚的 research[] 记录。
# Why:  用户裁决——"出问题后不想着检索资料学习，只想着乱七八糟地测试；查接口查文档是最简单
#       高效的方案，一定要提高调研与查询的权重"。全仓此前只有散文指标（research-channels/stage-advance），
#       零机器消费 → 本门把"先查文档再动手"变成终验可判事实。
# 约束: 门脚本缺失/自身异常 → fail-open 但 stderr 可见（与 DECISION-EVIDENCE GATE 同范式）；
#       rc=1 拒交付；rc=2 环境/输入错误 fail-open；legacy(created_at<2026-12-01)/RESEARCH_FOOTING_SKIP=1 SKIP。
_rf_gate="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/check-research-footing.sh"
_rf_dir="$(cd "$(dirname "$PLAN_FILE")" 2>/dev/null && pwd)"
if [ -f "$_rf_gate" ] && [ -n "$_rf_dir" ]; then
    _rf_out="$(bash "$_rf_gate" "$_rf_dir" --enforce 2>&1)"; _rf_rc=$?
    printf '%s\n' "$_rf_out" | grep -E 'FAIL|WARN|SKIP|PASS' >&2 || true
    if [ "$_rf_rc" -eq 1 ]; then
        printf '[plan] RESEARCH-FOOTING GATE FAILED (工程面任务缺权威来源清单/重复失败无调研记录，拒交付)\n' >&2
        exit 1
    elif [ "$_rf_rc" -ne 0 ]; then
        printf '[research-gate] ⚠ 门自身异常 rc=%s（fail-open 不阻断；请检查 plan-state.json 可解析性）\n' "$_rf_rc" >&2
        # [2026-12-03 S24/C-2] What: 门自身异常 rc≠0/1 放行前追加 FAILOPEN 留痕（目录=既有 _rf_dir）；Why: 静默放行须可审计，CLI 子进程不改 rc 与判定语义。
        [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_rf_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_rf_dir" --gate check-complete.sh --kind FAILOPEN --via "RESEARCH-FOOTING GATE 门自身异常 rc=$_rf_rc" || true
    fi
else
    # [2026-12-03 S25/C-3] What: 门脚本缺失从 fail-open 改为终验 FAIL（exit 1，文案点名脚本并提示重新部署）；Why: 修复缺陷6——门不存在时调研依据无从校验；计划目录不可解析维持原 fail-open 留痕口径，门自身 rc=2 分支不动。
    if [ ! -f "$_rf_gate" ]; then
        printf '[research-gate] ✗ 门脚本缺失（终验 FAIL；请重新部署）: %s\n' "$_rf_gate" >&2
        printf '[plan] RESEARCH-FOOTING GATE FAILED (门脚本缺失，无法校验调研依据，请重新部署后重跑终验)\n' >&2
        [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_rf_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_rf_dir" --gate check-complete.sh --kind FAILOPEN --via "RESEARCH-FOOTING GATE 门脚本缺失或计划目录不可解析" || true
        exit 1
    fi
    printf '[research-gate] ⚠ 计划目录不可解析（fail-open 不阻断）\n' >&2
    # [2026-12-03 S24/C-2] What: 目录不可解析放行前追加 FAILOPEN 留痕（目录推导不出则跳过）；Why: 静默放行须可审计，CLI 子进程不改 rc 与判定语义。
    [ -f "$_CC_WAIVER_LIB" ] && [ -n "${_rf_dir:-}" ] && bash "$_CC_WAIVER_LIB" record --plan-dir "$_rf_dir" --gate check-complete.sh --kind FAILOPEN --via "RESEARCH-FOOTING GATE 门脚本缺失或计划目录不可解析" || true
fi

# [2026-09-06 task-v053 Rule 27.3 porcelain 预检]
# 从 task_plan.md「执行范围限制」表格动态识别"允许的文件"列,
# 提取候选路径 → git status --porcelain -- <候选...> 检查未提交变更。
# 无 plan / 非 git 仓 / 候选列表为空 → 跳过,不改变退出码。
