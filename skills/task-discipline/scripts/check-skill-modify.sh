#!/usr/bin/env bash
# check-skill-modify.sh — task-v079 Rule 36 技能修改保守化门(pretool 守卫)
# [2026-09-17 task-v079 S5] 技能文件写入须登记于活跃计划「执行范围限制」表(36.7①)
# 调用(镜像 check-delegation.sh pretool): check-skill-modify.sh pretool <file> [sid]
# 退出码: 0=放行(非技能文件/已授权/off 档/warn 档放行但 stdout 输出
#   {"additionalContext":...} warn JSON; 内部错误 fail-open + stderr 一行警告)
#          2=阻断(enforce 档且未授权, zcode-pretooluse.sh 透传 exit 2)
# 设计要点: 主/子代理一致生效(不检查 sid 是否 .session-owner —— 补 check-delegation
#   子代理空档); 三档=env TASK_PLANNER_SKILL_MODIFY_ENFORCE > config.json
#   .properties.skill_modify_enforce.default > "warn"; 授权优先于档位(target 命中
#   计划「执行范围限制」表 token → 恒 exit 0); 无写操作(仅 /tmp 计数); 无 network
set -u
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

MODE="${1:-}"; TARGET="${2:-}"; SID="${3:-default}"
[ "$MODE" = "pretool" ] || { echo "usage: check-skill-modify.sh pretool <file> [sid]" >&2; exit 0; }
[ -n "$TARGET" ] || { echo "check-skill-modify: 缺 target 参数, fail-open" >&2; exit 0; }

# realpath -m 规范化(兼容 worktree/部署位/相对路径); 失败用原路径继续
T="$(realpath -m "$TARGET" 2>/dev/null)" || T="$TARGET"

# ① 技能文件模式: 含 /skills/ 段 且 (basename=SKILL.md 或 技能根后前缀∈受控目录/config.json/knowledge-brief.md)
is_skill_file() {
  case "$1" in */skills/*) ;; *) return 1 ;; esac
  local name="${1##*/skills/}"
  case "$name" in
    */*)
      local rest="${name#*/}"
      case "${name%%/*}" in
        # [task-v095 P7] 卫星技能纳入 Rule 36 保护(首段命中即整目录受控, 不依赖 rest 泛化前缀)
        plan-research-router|plan-template-kit|plan-cost-guard|plan-collab-router) return 0 ;;
      esac
      case "$rest" in
        SKILL.md|config.json|knowledge-brief.md|references/*|scripts/*|templates/*|agents/*|assets/*|companion/*) return 0 ;;
      esac
      return 1 ;;
    SKILL.md|config.json|knowledge-brief.md) return 0 ;;
  esac
  return 1
}
is_skill_file "$T" || exit 0

# ② 定位活跃计划(镜像 resolve-plan-dir 管线: 实仓 root → git-common-dir 根 → cwd;
#    会话归属=.session-owner 严格相等 或 side 指针指向本计划; 无归属 → 无授权, 跳分档)
SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_DEPLOY="$(realpath -m "$SKILL_ROOT" 2>/dev/null)" || _DEPLOY="$SKILL_ROOT"
REPO_ROOT="$(cd "$(dirname "$(dirname "$_DEPLOY")")" 2>/dev/null && pwd)"
GT="$(git -C "$_DEPLOY" rev-parse --git-common-dir 2>/dev/null)"
[ -n "$GT" ] && [ -d "$GT" ] && GT="$(cd "$GT" && pwd)"
[ -n "$GT" ] && GTROOT="$(cd "$(dirname "$GT")" 2>/dev/null && pwd)"
PLAN_FILE=""
PLAN_STATE=""
# [2026-12-03 task-read-delegation-20261203-rc] 注入点：显式指定计划目录（行为夹具/CI 用），
#   跳过活跃计划解析；不改变正常运行时的解析语义。
if [ -n "${TASK_PLANNER_SKILL_MODIFY_PLAN_DIR:-}" ]; then
  PLAN_FILE="$TASK_PLANNER_SKILL_MODIFY_PLAN_DIR/task_plan.md"
  PLAN_STATE="$TASK_PLANNER_SKILL_MODIFY_PLAN_DIR/plan-state.json"
fi
if [ -z "$PLAN_FILE" ]; then
for _ROOT in "${REPO_ROOT:-}" "${GTROOT:-}" "$PWD"; do
  [ -n "${_ROOT:-}" ] || continue
  _PF="$(bash "$CORE_SCRIPTS/resolve-plan-dir.sh" "$_ROOT" "$SID" 2>/dev/null || true)"
  [ -z "$_PF" ] && continue
  case "$SID" in
    default) PLAN_FILE="$_PF"; break ;;
    *)
      _SIDKEY="$(printf '%s' "$SID" | tr -cd 'a-zA-Z0-9' | head -c 40)"
      case "$_SIDKEY" in sess*) _SIDKEY="${_SIDKEY#sess}" ;; esac
      _DIR="$(dirname "$_PF")"
      _OWN="$(head -n 1 "$_DIR/.session-owner" 2>/dev/null | tr -cd 'a-zA-Z0-9' | head -c 40)"
      case "$_OWN" in sess*) _OWN="${_OWN#sess}" ;; esac
      if [ -n "$_OWN" ] && [ "$_OWN" = "$_SIDKEY" ]; then PLAN_FILE="$_PF"; break; fi
      if [ -f "$_ROOT/plans/.active_plan_side/${_SIDKEY}.active_plan" ]; then
        [ "$(tr -d ' \r\n\t' < "$_ROOT/plans/.active_plan_side/${_SIDKEY}.active_plan" 2>/dev/null)" = "$(basename "$_DIR")" ] && PLAN_FILE="$_PF" && break
      fi
      continue ;;
  esac
done
fi
[ -n "$PLAN_FILE" ] && [ -z "$PLAN_STATE" ] && PLAN_STATE="$(dirname "$PLAN_FILE")/plan-state.json"

# ③ 授权判定（2026-12-03 task-read-delegation-20261203-rc 修复）
#   What: 优先读权威源 plan-state.json 的 scope_boundary.include + scope_limits[].allow，
#         支持 glob（* / **）与仓库相对路径；读到为空才回退旧 render 视图反引号 token。
#   Why : 旧实现只解析 render 派生视图 task_plan.md 的「执行范围限制」段反引号 token，
#         而 renderer 输出的 include 单元格不带反引号 → 授权恒为空，enforce 档全拦、
#         warn 档永远告警（判例 task-read-delegation-20261203 实测 9 次写入全 warn）。
if [ -n "$PLAN_STATE" ] && [ -f "$PLAN_STATE" ] && command -v python3 >/dev/null 2>&1; then
  AUTH="$(python3 - "$PLAN_STATE" <<'PYAUTH'
import json, sys
try:
    d = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception:
    raise SystemExit(0)
out = []
sb = d.get("scope_boundary") or {}
if isinstance(sb, dict) and sb.get("enabled", True):
    out += [str(x) for x in (sb.get("include") or [])]
for it in (d.get("scope_limits") or []):
    if isinstance(it, dict):
        out += [str(x) for x in (it.get("allow") or [])]
seen = set()
for x in out:
    x = x.strip()
    if x and x not in seen:
        seen.add(x)
        print(x)
PYAUTH
)"
else
  AUTH=""
fi
# legacy 回退（旧计划无 plan-state 或未登记 scope）：沿用 render 反引号 token
if [ -z "$AUTH" ] && [ -n "$PLAN_FILE" ] && [ -f "$PLAN_FILE" ]; then
  AUTH="$(awk '/^## .*执行范围限制/{f=1; next} /^## /{f=0} f' "$PLAN_FILE" 2>/dev/null | grep -oE '`[^`]+`' | tr -d '`')"
fi
if [ -n "$AUTH" ]; then
  RT="$T"
  if [ -n "${REPO_ROOT:-}" ]; then
    case "$T" in "$REPO_ROOT"/*) RT="${T#"$REPO_ROOT"/}" ;; esac
  fi
  while IFS= read -r tok; do
    [ -n "$tok" ] || continue
    case "$tok" in
      *'*')
        case "$T"  in $tok) exit 0 ;; esac
        case "$RT" in $tok) exit 0 ;; esac
        # REPO_ROOT 计算口径可能比真实仓根少一层（历史实现），故再按「任意前缀 + token」匹配一次
        case "$T"  in */$tok) exit 0 ;; esac
        if [ -n "${REPO_ROOT:-}" ]; then case "$T" in "$REPO_ROOT"/$tok) exit 0 ;; esac; fi
        ;;
      *)
        case "$T"  in *"$tok"*) exit 0 ;; esac
        case "$RT" in *"$tok"*) exit 0 ;; esac
        ;;
    esac
  done <<< "$AUTH"
fi

# ④ 分档处置: env > config 默认 > warn
TIER="${TASK_PLANNER_SKILL_MODIFY_ENFORCE:-}"
[ -n "$TIER" ] || TIER="$(jq -r '.properties.skill_modify_enforce.default // "warn"' "$CORE_ROOT/config.json" 2>/dev/null)" || TIER="warn"
case "$TIER" in
  warn)
    n="$(cat "/tmp/task-planner-skillmod-${SID}.count" 2>/dev/null || echo 0)"
    case "$n" in ''|*[!0-9]*) n=0 ;; esac
    echo $((n + 1)) > "/tmp/task-planner-skillmod-${SID}.count" 2>/dev/null || true
    MSG="[skill-modify-warn] ⚠️ Rule 36: 技能文件写入未在当前计划执行范围授权: ${T##*/}（36.2 归因/36.4 删除确认/计划范围表登记后放行；enforce 升级=TASK_PLANNER_SKILL_MODIFY_ENFORCE）"
    printf '{"additionalContext": %s}\n' "$(printf '%s' "$MSG" | jq -Rs . 2>/dev/null || printf '"warn"')"
    exit 0 ;;
  enforce)
    echo "[skill-modify] BLOCKED (task-v079 Rule 36): ${T##*/} 未在活跃计划执行范围限制表登记（36.5 纯增量纪律/36.4 删除确认门；先归因 36.2 再走计划授权）" >&2
    exit 2 ;;
  *) exit 0 ;;
esac
