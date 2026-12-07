#!/usr/bin/env bash
# check-worktree-gate.sh — 工作树隔离强制门（PreToolUse，2026-12-01 task-worktree-gate-hardening-20261201）
#
# What：
#   对「即将发生的文件写入」执行工作树隔离判定并阻断。覆盖两条通道：
#     ① Write/Edit/ApplyPatch：按 tool_input.file_path 判定；
#     ② Bash：解析命令中的写操作目标（重定向、tee、sed -i、cp/mv/install 目的位、
#        dd of=、truncate、ln、git apply/patch），同等受门。
# Why（判例 sess_c451b1bb-479c-4e3a-b745-31a90daf72a9）：
#   Write/Edit 被 hook 拦住后，该会话改用 shell 落盘，直接在 main 工作树改了 AGENTS.md 与
#   .zcode/skills/**（8 改 2 新），全程未建 worktree。原门只挂 Write/Edit 且埋在 check-scope
#   早退链末端，shell 通道完全无门 —— 本脚本是独立执行的唯一执行点。
#
# 判定来源：check-worktree-required.sh --paths（路径分类优先；行数/文件数只作加重信号）。
#
# 豁免（仅两条，禁止自助绕过）：
#   ① 目标路径位于其所属仓的 linked worktree 内（由判定器返回 SATISFIED）；
#   ② 当前计划目录存在有效 .allow-direct 令牌（用户终端执行
#      `allow-direct.sh on --confirm-user-requested` 生成，30 分钟，ledger 留痕）。
#
# 响应（2026-12-04 task-wtg-autoprovision-20261204）：REQUIRED 不再止于拦截——
#   门主动 git worktree add 建树（已注册同名树直接复用），文案=「已自动补全+切树指引」；
#   非 git 目标/建树失败 → 提示词降级（解析好真实路径的完整命令）。
#   判定分类器语义零改动（sess_c451b1bb 防绕过契约保留），只改响应形态；
#   原行为=手工模板文案 exit 2，零建树动作。
#
# 用法：
#   check-worktree-gate.sh --tool <Write|Edit|Bash|...> [--file <p>] [--command <cmd>]
#                          [--cwd <dir>] [--sid <sid>] [--plan-dir <dir>]
# 退出码：0 = 放行；2 = 阻断（PreToolUse 语义）；1 = 内部参数错误（fail-open 由调用方决定）
#
# 设计边界：
#   - Bash 解析为保守启发式：宁可漏报（由终验门 check-complete + ledger 兜底），
#     不因无法解析而误杀常规命令；命中 PROTECTED/IMPL 字面路径即阻断。
#   - 已列入白名单的项目自有工具（部署/簿记/渲染/测试）不解析其内部写入——
#     它们本身就是被授权的写入通道，且各自有独立校验。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REQUIRED_CHECK="$SCRIPT_DIR/check-worktree-required.sh"

usage() {
  cat >&2 <<'USAGE'
Usage:
  check-worktree-gate.sh --tool <Write|Edit|Bash|...> [--file <p>] [--command <cmd>]
                         [--cwd <dir>] [--sid <sid>] [--plan-dir <dir>]
Exit: 0 allow / 2 block
USAGE
}

TOOL=""; FILE=""; COMMAND=""; CWD=""; SID=""; PLAN_DIR_ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --tool)     TOOL="${2:-}"; shift 2 ;;
    --file)     FILE="${2:-}"; shift 2 ;;
    --command)  COMMAND="${2:-}"; shift 2 ;;
    --cwd)      CWD="${2:-}"; shift 2 ;;
    --sid)      SID="${2:-}"; shift 2 ;;
    --plan-dir) PLAN_DIR_ARG="${2:-}"; shift 2 ;;
    -h|--help)  usage; exit 0 ;;
    *) echo "ERROR: unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

[[ -n "$TOOL" ]] || { echo "ERROR: --tool required" >&2; exit 1; }
CWD="${CWD:-$PWD}"
[[ -d "$CWD" ]] || CWD="$PWD"
[[ -f "$REQUIRED_CHECK" ]] || { echo "[worktree-gate] WARN 判定器缺失，放行: $REQUIRED_CHECK" >&2; exit 0; }

# ─── 项目根/计划目录解析（供令牌与 ledger 使用）───────────────────────────────
_find_project_root() {
  local d="$1"
  while [[ "$d" != "/" && -n "$d" ]]; do
    [[ -d "$d/plans" ]] && { printf '%s' "$d"; return 0; }
    d="$(dirname "$d")"
  done
  return 1
}

_norm_sid() {
  printf '%s' "${1:-}" | tr -cd 'a-zA-Z0-9' | head -c 40 | sed 's/^sess//'
}

PROJECT_ROOT="$( (cd "$CWD" && _find_project_root "$CWD") || true )"

_resolve_plan_dir() {
  [[ -n "$PLAN_DIR_ARG" ]] && { [[ -d "$PLAN_DIR_ARG" ]] && printf '%s' "$PLAN_DIR_ARG"; return 0; }
  [[ -n "$PROJECT_ROOT" ]] || return 1
  local key f dir
  key="$(_norm_sid "$SID")"
  if [[ -n "$key" ]]; then
    for f in "$PROJECT_ROOT/plans/.active_plan_side/${key}.active_plan" \
             "$PROJECT_ROOT/plans/.active_plan_side/sess${key}.active_plan"; do
      if [[ -f "$f" ]]; then
        dir="$(tr -d '[:space:]' < "$f" 2>/dev/null || true)"
        [[ -n "$dir" && -d "$PROJECT_ROOT/plans/$dir" ]] && { printf '%s' "$PROJECT_ROOT/plans/$dir"; return 0; }
      fi
    done
  fi
  # [2026-12-07 task-slow-exec-fix-20261207] 删除「ls -t 最新 task_plan.md」mtime 回退。
  # 现象: sid 未注册 active_plan 时按 mtime 抓最新计划目录充当当前任务，配合同函数下游
  #   taskid 兜底把自动建树建到不相干旧任务名下（sess_89046d41 判例：误建
  #   wt/task-audit-cap-scope-20261201）。根因: mtime 最新 ≠ 本 session 任务。
  # 修法: 未注册 → 解析失败（return 1），由 _auto_provision 拒绝建树并给指引；
  #   已核实 check-scope.sh 无独立 ls -t 回退（仅 active_plan 指针查询），无口径冲突。
  return 1
}

PLAN_DIR="$(_resolve_plan_dir || true)"

_ledger() {
  # $1=event $2=path $3=class $4=detail
  local line ts dir
  ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  line="{\"ts\":\"$ts\",\"event\":\"$1\",\"tool\":\"$TOOL\",\"class\":\"$3\",\"path\":\"$2\",\"detail\":\"$4\",\"sid\":\"$SID\"}"
  if [[ -n "$PLAN_DIR" && -d "$PLAN_DIR" ]]; then
    printf '%s\n' "$line" >> "$PLAN_DIR/ledger-worktree.jsonl" 2>/dev/null || true
  else
    printf '%s\n' "$line" >> "${TMPDIR:-/tmp}/task-planner-worktree-violations.jsonl" 2>/dev/null || true
  fi
}

_allow_direct_valid() {
  local marker now exp
  [[ -n "$PLAN_DIR" ]] || return 1
  marker="$PLAN_DIR/.allow-direct"
  [[ -f "$marker" ]] || return 1
  now="$(date +%s)"
  exp="$(tr -cd '0-9' < "$marker" 2>/dev/null | head -c 20)"
  [[ -n "$exp" ]] || return 1
  [[ "$exp" -gt "$now" ]]
}

# ─── 响应：主动补全（2026-12-04 task-wtg-autoprovision-20261204）──────────────
# What: 命中 REQUIRED 后门先主动 git worktree add 建树（已注册同名树直接复用），
#       文案变为「已自动补全+切树指引」；非 git 目标或建树失败 → 提示词降级。
# Why:  用户裁决 2026-12-04「遇到没有使用工作树直接粗暴拦截，而不是主动补全工作树」
#       ——门从裁判升级为裁判+施工队，任务零人工推进；脚本建树复杂时降级为提示词型
#       （用户原话「直接搞一个提示词要求使用工作树」）。判定分类器语义零改动
#       （sess_c451b1bb 防绕过契约保留），只改响应形态；原行为=手工模板文案 exit 2。
_wt_registered() {
  # $1=wtpath $2=repo：该路径是否已注册为 linked worktree
  git -C "$2" worktree list --porcelain 2>/dev/null | grep -Fxq "worktree $1"
}

_emit_provisioned() {
  # $1=target $2=cls $3=wtpath $4=branch：切树指引文案 + ledger 留痕，恒 exit 2
  _ledger "auto_provisioned" "$1" "$2" "wt=$3 branch=$4 tool=$TOOL"
  {
    echo "[worktree-gate] BLOCKED $2"
    echo "  Tool: $TOOL"
    echo "  Target: $1"
    [[ "$TOOL" == "Bash" ]] && echo "  Command: $COMMAND"
    echo ""
    echo "  ✅ 已自动补全 worktree（无需人工操作）："
    echo "     路径: $3"
    echo "     分支: $4（基于当前 HEAD）"
    echo "  ▶ 请把本次写入切到该路径继续：目标改为 $3/…（file_path 或 command 内路径）"
    echo "     任务完成后按 worktree-isolation.md §6 合并回收（smart-merge-back）"
    echo "  （本仓存在未提交改动时，worktree 基于 HEAD，不含未提交内容——需要时先提交/备份）"
    echo "  禁止改用 shell/cp/sed 等通道绕过本门——绕过=投毒事件（Rule 123.5）。"
  } >&2
  exit 2
}

_prompt_fallback() {
  # $1=target $2=cls $3=reason $4=repo(可空) $5=wtpath(可空) $6=branch(可空)
  # 提示词降级形态：给解析好真实路径的完整命令（非占位符模板）；令牌路径保留兜底。
  local target="$1" cls="$2" reason="$3" repo="$4" wtpath="$5" branch="$6"
  _ledger "provision_failed" "$target" "$cls" "reason=$reason tool=$TOOL"
  {
    echo "[worktree-gate] BLOCKED $cls"
    echo "  Tool: $TOOL"
    echo "  Target: $target"
    [[ "$TOOL" == "Bash" ]] && echo "  Command: $COMMAND"
    echo ""
    echo "  自动补全 worktree 未成功：$reason"
    if [[ -n "$repo" ]]; then
      echo "  ▶ 请先执行（已解析好本仓真实路径的完整命令）再在该树内继续本任务："
      echo "    git -C $repo worktree add ${wtpath:-<主仓根>/tmp/worktrees/<task-id>} -b ${branch:-wt/<task-id>} HEAD"
    else
      echo "  ▶ 目标不在 git 仓内（典型=部署位/非受管面）：改为在其源码仓的 worktree 中修改源文件并走部署/同步链路；源码仓未知时向用户确认。"
    fi
    echo "  若用户已明文要求直接改（不经 worktree），请用户在终端执行一次："
    echo "    bash <skill>/scripts/allow-direct.sh on --confirm-user-requested"
    echo "  （30 分钟窗口，ledger 留痕；agent 不得自助生成令牌）"
    echo "  禁止改用 shell/cp/sed 等通道绕过本门——绕过=投毒事件（Rule 123.5）。"
  } >&2
  exit 2
}

_auto_provision() {
  # $1=block_path $2=block_cls；两态均 exit 2（不返回放行）：建树成功=切树指引，失败=提示词降级
  local target="$1" cls="$2"
  local tdir repo common mainroot taskid branch wtpath
  _ledger "blocked" "$target" "$cls" "tool=$TOOL"

  if [[ "$target" == "__REPO__" ]]; then
    tdir="$CWD"
  else
    tdir="$(dirname "$target")"
    while [[ ! -d "$tdir" && "$tdir" != "/" ]]; do tdir="$(dirname "$tdir")"; done
  fi

  # 非 git 目标（典型=$HOME 部署位/非受管面）：无树可建 → 提示词降级
  # repo 解析取「最外层仓」（2026-12-04 真数据回放判例 VC-2：本仓 skills/task-planner
  # 内嵌 .git 使 --show-toplevel 停在内层导致 worktree add 失败、主动补全失效；
  # 嵌套/vendor 场景下外层仓的 worktree 才是内容消费位，故向上遍历取最外层非空结果，
  # 遍历上界=$HOME——$HOME 之上的仓不拥有项目内容）
  repo=""
  _ard="$tdir"
  while :; do
    _arr="$(git -C "$_ard" rev-parse --show-toplevel 2>/dev/null || true)"
    [[ -n "$_arr" ]] && repo="$_arr"
    [[ "$_ard" == "/" || "$_ard" == "$HOME" ]] && break
    _ard="$(dirname "$_ard")"
  done
  if [[ -z "$repo" ]]; then
    _prompt_fallback "$target" "$cls" "非 git 目标（无 worktree 可建）" "" "" ""
    return
  fi

  # 主仓根 = git-common-dir 父目录；树路径对齐契约 §3：<主仓根>/tmp/worktrees/<task-id>
  common="$(git -C "$repo" rev-parse --git-common-dir 2>/dev/null || true)"
  [[ -n "$common" ]] || common="$repo/.git"
  mainroot="$(cd "$repo" && cd "$(dirname "$common")" && pwd)"

  # task-id：活跃计划目录名（basename 即 task-id 语义）。
  # [2026-12-07 task-slow-exec-fix-20261207] 现象: 旧逻辑无计划时用 auto-wt-<时间戳> 兜底建
  #   无名树，配合上游 mtime 回退会把树建到不相干旧任务名下；两者都是"推测任务归属"的污染源
  #   （sess_89046d41 判例）。修法: PLAN_DIR 缺失 → 不建树，走 _prompt_fallback 给明确指引
  #   （保持拦截语义，不误建）；显式 --plan-dir 与已注册 active_plan 两条正路不受影响。
  if [[ -z "${PLAN_DIR:-}" ]]; then
    _prompt_fallback "$target" "$cls" "session 未注册 active_plan 且未显式传 --plan-dir，拒绝按 mtime/时间戳推测任务建树（先 init 计划或显式指定 --plan-dir）" "$repo" "" ""
    return
  fi
  taskid="$(basename "$PLAN_DIR")"

  wtpath="$mainroot/tmp/worktrees/$taskid"
  branch="wt/$taskid"
  if _wt_registered "$wtpath" "$repo"; then
    _emit_provisioned "$target" "$cls" "$wtpath" "$branch"
  fi

  if [[ -e "$wtpath" ]] || ! timeout 5 git -C "$repo" worktree add -b "$branch" "$wtpath" HEAD >/dev/null 2>&1; then
    # [2026-12-04 task-stopfix-20261204] What: worktree add 包 timeout 5（原=无界 git worktree add，两次尝试同护栏）。
    # Why: 建树=全树 checkout，大仓/慢盘可达秒级，包在 8s PreToolUse 窗口内有超时风险；
    #      超时/失败 → 走既有 _prompt_fallback 降级（语义不变，只加护栏）。
    # 残留未注册目录/分支占用等冲突 → -2 后缀重试一次
    local taskid2="${taskid}-2"
    local wtpath2="$mainroot/tmp/worktrees/$taskid2" branch2="wt/$taskid2"
    if timeout 5 git -C "$repo" worktree add -b "$branch2" "$wtpath2" HEAD >/dev/null 2>&1; then
      wtpath="$wtpath2"; branch="$branch2"
    else
      _prompt_fallback "$target" "$cls" "git worktree add 失败（重跑上方解析好的命令可见 git 报错）" "$repo" "$wtpath" "$branch"
      return
    fi
  fi

  _emit_provisioned "$target" "$cls" "$wtpath" "$branch"
}

# ─── Bash 目标解析 ─────────────────────────────────────────────────────────────
# 词法切分：尊重单/双引号与反斜杠；每 token 一行输出。
_tokenize() {
  printf '%s' "$1" | awk '
  {
    s=$0; n=length(s); i=1; cur=""; q="";
    while (i<=n) {
      c=substr(s,i,1);
      if (q=="") {
        if (c=="'"'"'" || c=="\"") { q=c; i++; continue }
        if (c=="\\") { i++; if(i<=n){cur=cur substr(s,i,1)} i++; continue }
        if (c==" " || c=="\t" || c=="\n" || c==";" || c=="|" || c=="&") {
          if (cur!="") { print cur; cur="" }
          if (c=="|") { print "|" }
          if (c==";") { print ";" }
          i++; continue
        }
        cur=cur c; i++; continue
      } else {
        if (c==q) { q=""; i++; continue }
        if (c=="\\" && q=="\"") { i++; if(i<=n){cur=cur substr(s,i,1)} i++; continue }
        cur=cur c; i++; continue
      }
    }
    if (cur!="") print cur
  }'
}

# 输出候选目标路径（每行一个）
_extract_bash_targets() {
  local cmd="$1"
  local -a tok=()
  local line
  while IFS= read -r line; do tok+=("$line"); done < <(_tokenize "$cmd")
  local i=0 n=${#tok[@]}
  local current_cmd=""
  while [[ $i -lt $n ]]; do
    local t="${tok[$i]}"
    case "$t" in
      '|'|';')
        current_cmd=""; i=$((i + 1)); continue ;;
    esac

    # 重定向：> / >> / >file
    case "$t" in
      '>'|'>>')
        i=$((i + 1)); [[ $i -lt $n ]] && printf '%s\n' "${tok[$i]}"; i=$((i + 1)); continue ;;
      '>'*)
        local red="${t#>}"; red="${red#>}"
        [[ -n "$red" && "$red" != "/dev/null" && "$red" != "&1" && "$red" != "&2" ]] && printf '%s\n' "$red"
        i=$((i + 1)); continue ;;
    esac

    # 依据当前命令名解析参数
    case "$(basename "$t" 2>/dev/null || printf '%s' "$t")" in
      tee)
        i=$((i + 1))
        while [[ $i -lt $n && "${tok[$i]}" != '|' && "${tok[$i]}" != ';' ]]; do
          case "${tok[$i]}" in
            -*) : ;;
            *) printf '%s\n' "${tok[$i]}" ;;
          esac
          i=$((i + 1))
        done
        continue ;;
      sed)
        local has_i=0 last=""
        i=$((i + 1))
        while [[ $i -lt $n && "${tok[$i]}" != '|' && "${tok[$i]}" != ';' ]]; do
          case "${tok[$i]}" in
            -i|-i*) has_i=1 ;;
            -e|-f) i=$((i + 1)) ;;
            -*) : ;;
            *) last="${tok[$i]}" ;;
          esac
          i=$((i + 1))
        done
        [[ "$has_i" == "1" && -n "$last" ]] && printf '%s\n' "$last"
        continue ;;
      cp|mv|install)
        local last=""; local -a args=()
        i=$((i + 1))
        while [[ $i -lt $n && "${tok[$i]}" != '|' && "${tok[$i]}" != ';' ]]; do
          case "${tok[$i]}" in
            -t) i=$((i + 1)); [[ $i -lt $n ]] && printf '%s\n' "${tok[$i]}" ;;
            -*) : ;;
            *) args+=("${tok[$i]}") ;;
          esac
          i=$((i + 1))
        done
        local k=${#args[@]}
        [[ $k -ge 1 ]] && printf '%s\n' "${args[$((k - 1))]}"
        continue ;;
      dd)
        i=$((i + 1))
        while [[ $i -lt $n && "${tok[$i]}" != '|' && "${tok[$i]}" != ';' ]]; do
          case "${tok[$i]}" in
            of=*) printf '%s\n' "${tok[$i]#of=}" ;;
          esac
          i=$((i + 1))
        done
        continue ;;
      truncate|ln)
        local last=""
        i=$((i + 1))
        while [[ $i -lt $n && "${tok[$i]}" != '|' && "${tok[$i]}" != ';' ]]; do
          case "${tok[$i]}" in
            -*) : ;;
            *) last="${tok[$i]}" ;;
          esac
          i=$((i + 1))
        done
        [[ -n "$last" ]] && printf '%s\n' "$last"
        continue ;;
      git)
        if [[ $((i + 1)) -lt $n && "${tok[$((i + 1))]}" == "apply" ]]; then
          printf '__REPO__\n'
          i=$((i + 2)); continue
        fi
        i=$((i + 1)); continue ;;
      patch)
        printf '__REPO__\n'; i=$((i + 1)); continue ;;
    esac
    i=$((i + 1))
  done
}

# 白名单：项目自有写入通道（部署/簿记/渲染/测试），不解析其内部写入
_is_sanctioned_command() {
  local cmd="$1" t b
  for t in $(printf '%s' "$cmd" | sed 's/[|;&]/ /g'); do
    b="$(basename "$t" 2>/dev/null || printf '%s' "$t")"
    case "$b" in
      install.sh|install-stub.sh|smart-merge-back.sh|verify.sh|detect-tools.sh|\
      planctl.py|todoctl.py|sync-todos.sh|archive-plan.sh|git-baseline.sh|\
      md-edit-ops.ts|run-selftests.sh|attest-plan.sh|plan-commit.sh|init-session.sh|\
      selftest-*.sh)
        return 0 ;;
    esac
  done
  return 1
}

# ─── 主流程 ───────────────────────────────────────────────────────────────────
_targets=()

case "$TOOL" in
  Write|Edit|ApplyPatch|MultiEdit)
    [[ -n "$FILE" ]] && _targets+=("$FILE")
    ;;
  Bash)
    [[ -n "$COMMAND" ]] || exit 0
    if _is_sanctioned_command "$COMMAND"; then exit 0; fi
    while IFS= read -r _t; do
      [[ -n "$_t" ]] && _targets+=("$_t")
    done < <(_extract_bash_targets "$COMMAND")
    ;;
  *)
    [[ -n "$FILE" ]] && _targets+=("$FILE")
    ;;
esac

[[ ${#_targets[@]} -gt 0 ]] || exit 0

# 令牌：有效则整批放行并留痕
if _allow_direct_valid; then
  for _t in "${_targets[@]}"; do
    _ledger "allow_direct" "$_t" "token" "plan=$PLAN_DIR"
  done
  exit 0
fi

_blocked=0
_block_cls=""
_block_path=""
for _t in "${_targets[@]}"; do
  if [[ "$_t" == "__REPO__" ]]; then
    # git apply / patch：整仓受管面变更，以 cwd 所在仓为准
    _out="$(bash "$REQUIRED_CHECK" --paths "$CWD/AGENTS.md" --cwd "$CWD" --root "$CWD" 2>&1 || true)"
  else
    _out="$(bash "$REQUIRED_CHECK" --paths "$_t" --lines 3 --cwd "$CWD" --root "${PROJECT_ROOT:-$CWD}" 2>&1 || true)"
  fi
  case "$_out" in
    SATISFIED*|EXEMPT*) continue ;;
    REQUIRED*)
      _blocked=1
      _block_cls="${_out#REQUIRED worktree: }"
      _block_path="$_t"
      break ;;
    *)
      # 判定器异常：fail-open（错误已由判定器 stderr 曝光）
      continue ;;
  esac
done

# 响应（2026-12-04 task-wtg-autoprovision-20261204）：不再手工模板文案，交由主动补全器：
#   建树成功 → 「已自动补全+切树指引」exit 2；非 git/建树失败 → 提示词降级 exit 2。
# 原行为：_ledger "blocked" + 手工 git worktree add 模板文案 + allow-direct 指引。
if [[ "$_blocked" == "1" ]]; then
  _auto_provision "$_block_path" "$_block_cls"
fi

exit 0
