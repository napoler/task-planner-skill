#!/usr/bin/env bash
# probe-channel.sh — 通道可用性探针（规则 97.1「最小探针」的机器载体，2026-11-30 task-avail-claim-gate）
#
# What: 按项目侧配方注册表实际执行一次通道探测，把结果落成 plan-state 的 evidence_faces 记录
#       （face=availability），供 check-availability-claims.sh 消费。
# Why:  事故判例 sess_9a35ee07——本会话 IAB attach 失败（browser guest not attached / webview not ready）
#       被表述为「浏览器不可用」，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」。
#       根因不是缺条款（Rule 35 / Rule 97 已各治理一次），而是缺「探测」这个动作的可执行载体：
#       agent 想探也不知道探什么，于是直接贴标签。
# 设计取舍:
#   - 配方数据归项目侧（.probes.tsv），机制零写死渠道/域名，换项目仍成立（项目铁律 §2.6 / Rule 115）。
#   - 探测结果一律经本脚本执行产生：脚本不产出记录 ⇒ 没有 anchor ⇒ 终验门拒交付。
#     机器层只保证「探测动作真的发生过且形状完整」，结论是否合理由语义审查（Rule 84.7）兜底。
#   - scope 默认 session：本会话能做什么 ≠ 该通道全局能力。只有配方显式声明 scope=global 的探针
#     （如从宿主直连健康端点）才可支撑全局不可用判词——正是事故里缺失的那道区分。
#
# Usage:
#   probe-channel.sh --list [--registry <file>]
#   probe-channel.sh --channel <id> [--plan-dir <dir>] [--scope session|global] [--note <text>]
#   probe-channel.sh --channel <id> --cmd '<命令>' [--plan-dir <dir>] [--scope ...]
#
# 注册表（TSV，首行表头，'#' 开头为注释）：
#   channel<TAB>probe_cmd<TAB>expect<TAB>scope<TAB>require_env<TAB>notes
#   probe_cmd 原样交给 bash -c 执行（可用 $CHANNEL 变量）；expect 仅作人读说明。
#   require_env 逗号分隔的环境变量名；缺失即判 NO_CREDENTIAL（不执行 probe_cmd）。
#
# 配方来源（N1-B，2026-11-30）：默认不自动发现。只有三种来源可执行：
#   ① --registry <path> 显式传入
#   ② $TASK_PROBE_REGISTRY 显式设置
#   ③ TASK_PROBE_AUTO_REGISTRY=1 显式开启自动发现（路径仍限定 git 仓库根下 .probes.tsv/config/probes.tsv，并打印 WARN）
# 自动发现被拒时 rc=2 + ERROR。TASK_PROBE_STRICT_TRUST=1 等价于强制不自动发现（兼容旧语义）。
#
# Exit codes: 0=REACHABLE；1=已执行但判定 UNREACHABLE/NO_CREDENTIAL；2=用法/环境错误（含 NO_RECIPE/未指定配方来源）；
#             3=记录落盘失败（planctl 报错）
# 输出: stdout `[probe] channel=<id> state=<STATE> rc=<n> scope=<s>` + 结果摘要行
# 依赖: bash + (sha256sum|shasum|cksum 任一) + (可选)python3（仅在 --plan-dir 落盘时经 planctl.py）

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLANCTL="$SCRIPT_DIR/planctl.py"

die() { printf '[probe] ERROR: %s\n' "$*" >&2; exit 2; }

CHANNEL=""; CMD_OVERRIDE=""; PLAN_DIR=""; SCOPE=""; NOTE=""; REGISTRY=""; LIST=0; LIST_ONLY_REG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --list) LIST=1; shift ;;
    --channel) CHANNEL="${2:-}"; shift 2 ;;
    --cmd) CMD_OVERRIDE="${2:-}"; shift 2 ;;
    --plan-dir) PLAN_DIR="${2:-}"; shift 2 ;;
    --scope) SCOPE="${2:-}"; shift 2 ;;
    --note) NOTE="${2:-}"; shift 2 ;;
    --registry) REGISTRY="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,30p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "未知参数: $1" ;;
  esac
done

# ─── 解析注册表路径 ───────────────────────────────────────────────────────────
# N1-B (2026-11-30 task-avail-hardening-20261130): 默认不自动发现。
# 仅三种来源可执行：① --registry 显式 ② $TASK_PROBE_REGISTRY 显式 ③ TASK_PROBE_AUTO_REGISTRY=1 显式开启自动发现
# REG_SOURCE: explicit(--registry) | env(TASK_PROBE_REGISTRY) | auto(<root>/...) | none
resolve_registry() {
  if [ -n "$REGISTRY" ]; then printf '%s' "$REGISTRY"; return 0; fi
  if [ -n "${TASK_PROBE_REGISTRY:-}" ]; then printf '%s' "$TASK_PROBE_REGISTRY"; return 0; fi
  # N1-B: 自动发现仅在 TASK_PROBE_AUTO_REGISTRY=1 时开启；默认拒绝
  if [ "${TASK_PROBE_AUTO_REGISTRY:-0}" = "1" ]; then
    local root
    root="$(git -C "${1:-$PWD}" rev-parse --show-toplevel 2>/dev/null || true)"
    [ -n "$root" ] || root="$PWD"
    if [ -f "$root/.probes.tsv" ]; then printf '%s' "$root/.probes.tsv"; return 0; fi
    if [ -f "$root/config/probes.tsv" ]; then printf '%s' "$root/config/probes.tsv"; return 0; fi
  fi
  return 1
}

REG="$(resolve_registry "${PLAN_DIR:-$PWD}" || true)"
REG_SOURCE="none"
if [ -n "$REG" ]; then
  if [ -n "$REGISTRY" ]; then
    REG_SOURCE="explicit"
  elif [ -n "${TASK_PROBE_REGISTRY:-}" ]; then
    REG_SOURCE="env"
  else
    REG_SOURCE="auto"
  fi
fi

# N1-B: 默认禁用自动发现。未显式指定来源且未开启 TASK_PROBE_AUTO_REGISTRY=1 时，
# 直接报错 rc=2（即使仓库内存在 .probes.tsv，也不自动发现）。
# TASK_PROBE_STRICT_TRUST=1 保留为兼容语义：等价于强制不自动发现。
_AUTO_DISCOVER_BLOCKED=0
if [ -z "$REG" ] && [ -z "$REGISTRY" ] && [ -z "${TASK_PROBE_REGISTRY:-}" ]; then
  if [ "${TASK_PROBE_AUTO_REGISTRY:-0}" != "1" ] || [ "${TASK_PROBE_STRICT_TRUST:-0}" = "1" ]; then
    _AUTO_DISCOVER_BLOCKED=1
  fi
fi

# 信任边界：自动发现的仓库级注册表是可执行代码（bash -c）。
# 仅当 TASK_PROBE_AUTO_REGISTRY=1 显式开启时才允许自动发现，并打印 WARN。
if [ -n "$REG" ] && [ "$REG_SOURCE" = "auto" ]; then
  if [ "${TASK_PROBE_STRICT_TRUST:-0}" = "1" ]; then
    printf '[probe] ERROR registry=%s 来自仓库自动发现，但 TASK_PROBE_STRICT_TRUST=1 拒绝自动发现；请用 --registry 显式指定受信配方\n' "$REG" >&2
    exit 2
  fi
  printf '[probe] WARN registry=%s 来自仓库自动发现（内容会被 bash -c 执行）；仅信任你审查过的配方。显式指定 TASK_PROBE_AUTO_REGISTRY=1 已开启\n' "$REG" >&2
fi

if [ "$LIST" = 1 ]; then
  if [ "$_AUTO_DISCOVER_BLOCKED" = "1" ]; then
    printf '[probe] ERROR 未指定配方来源（默认禁用自动发现）：请用 --registry 或 TASK_PROBE_REGISTRY，或显式 TASK_PROBE_AUTO_REGISTRY=1\n' >&2
    exit 2
  fi
  if [ -z "$REG" ] || [ ! -f "$REG" ]; then
    printf '[probe] NO_RECIPE registry 未找到（查找: $TASK_PROBE_REGISTRY, <root>/.probes.tsv, <root>/config/probes.tsv）\n'
    exit 2
  fi
  printf '[probe] registry=%s\n' "$REG"
  awk -F'\t' 'BEGIN{OFS="\t"} /^[[:space:]]*#/ {next} NF>=1 && $1!="" {print $1}' "$REG"
  exit 0
fi

[ -n "$CHANNEL" ] || die "缺少 --channel <id>（或用 --list 查看可用渠道）"
case "${SCOPE:-}" in "") ;; session|global) ;; *) die "--scope 只接受 session|global" ;; esac

# ─── 取配方 ──────────────────────────────────────────────────────────────────
RECIPE_CMD=""; RECIPE_SCOPE=""; RECIPE_ENV=""
if [ -n "$CMD_OVERRIDE" ]; then
  RECIPE_CMD="$CMD_OVERRIDE"
else
  # N1-B: 无显式来源且自动发现被阻断时，拒绝执行仓库注册表
  if [ "$_AUTO_DISCOVER_BLOCKED" = "1" ]; then
    printf '[probe] ERROR 未指定配方来源（默认禁用自动发现）：请用 --registry 或 TASK_PROBE_REGISTRY，或显式 TASK_PROBE_AUTO_REGISTRY=1\n' >&2
    exit 2
  fi
  [ -n "$REG" ] && [ -f "$REG" ] || {
    printf '[probe] NO_RECIPE 注册表未找到：无法探测 channel=%s。\n' "$CHANNEL"
    printf '[probe] 正确动作（不可是「贴不可用标签」）：用 --cmd 构造一次性探针并落盘，例如\n'
    printf '        probe-channel.sh --channel %s --cmd "<curl/健康检查/最小请求>" --plan-dir <dir>\n' "$CHANNEL"
    exit 2
  }
  line="$(awk -F'\t' -v ch="$CHANNEL" '/^[[:space:]]*#/ {next} NR>1 && $1==ch {print; exit}' "$REG")"
  [ -n "$line" ] || {
    printf '[probe] NO_RECIPE 注册表 %s 无 channel=%s 配方。\n' "$REG" "$CHANNEL"
    printf '[probe] 补配方（项目侧数据，机制不改）或 --cmd 自建一次性探针。\n'
    exit 2
  }
  RECIPE_CMD="$(printf '%s' "$line" | awk -F'\t' '{print $2}')"
  RECIPE_SCOPE="$(printf '%s' "$line" | awk -F'\t' '{print $4}')"
  RECIPE_ENV="$(printf '%s' "$line" | awk -F'\t' '{print $5}')"
fi
[ -n "$RECIPE_CMD" ] || die "配方 probe_cmd 为空（channel=$CHANNEL）"

# ─── scope 归一化 ────────────────────────────────────────────────────────────
# Why: 事故修复 task-avail-hardening（2026-11-30）——CLI 传 --scope global 能把注册表里
# session 配方写成 global 证据，导致本会话级失败被表述为全局不可用。注册表声明的是该配方
# 可信赖的最大作用域；CLI 只能向下收窄（global→session），不能向上升格（session→global）。
# N4（2026-11-30）：配方来自 --cmd（无注册表配方）时，scope 由调用者决定（默认 session，
# 允许显式 global）；只有注册表配方声明 session 时才拒绝升格。两种情况都要有明确 NOTE。
FROM_CMD=0
[ -n "$CMD_OVERRIDE" ] && FROM_CMD=1

if [ "$FROM_CMD" = 1 ]; then
  # --cmd 一次性探针：无注册表配方，调用者决定 scope
  if [ -z "$SCOPE" ]; then
    SCOPE="session"
  else
    case "$SCOPE" in session|global) ;; *) die "--scope 只接受 session|global" ;; esac
    if [ "$SCOPE" = "global" ]; then
      printf '[probe] NOTE channel=%s scope=global（--cmd 显式指定）\n' "$CHANNEL" >&2
    else
      printf '[probe] NOTE channel=%s scope=session（--cmd 显式指定）\n' "$CHANNEL" >&2
    fi
  fi
else
  RECIPE_SCOPE_NORM="$(printf '%s' "${RECIPE_SCOPE:-session}" | tr -d '[:space:]')"
  case "$RECIPE_SCOPE_NORM" in
    session|global) ;;
    "" ) RECIPE_SCOPE_NORM="session" ;;
    *) die "配方 scope 非法: $RECIPE_SCOPE_NORM（只接受 session|global）" ;;
  esac
  if [ -z "$SCOPE" ]; then
    SCOPE="$RECIPE_SCOPE_NORM"
  else
    case "$SCOPE" in session|global) ;; *) die "--scope 只接受 session|global" ;; esac
    if [ "$RECIPE_SCOPE_NORM" = "session" ] && [ "$SCOPE" = "global" ]; then
      printf '[probe] NOTE channel=%s 注册表 scope=session（上限），CLI --scope global 被拒绝升格；记录仍为 scope=session\n' "$CHANNEL" >&2
      SCOPE="session"
    elif [ "$RECIPE_SCOPE_NORM" = "global" ] && [ "$SCOPE" = "session" ]; then
      printf '[probe] NOTE channel=%s 注册表 scope=global，CLI --scope session 收窄生效\n' "$CHANNEL" >&2
      SCOPE="session"
    fi
  fi
fi

# ─── 凭证前置检查（缺失 = NO_CREDENTIAL，不是「通道不可用」）──────────────────
missing_env=""
if [ -n "$RECIPE_ENV" ]; then
  IFS=',' read -r -a _envs <<< "$RECIPE_ENV"
  for e in "${_envs[@]}"; do
    e="$(printf '%s' "$e" | tr -d '[:space:]')"
    [ -n "$e" ] || continue
    if [ -z "${!e:-}" ]; then missing_env="${missing_env}${missing_env:+,}$e"; fi
  done
fi

OUT_FILE="$(mktemp)"; trap 'rm -f "$OUT_FILE"' EXIT
RC=0; STATE=""; REASON=""
PROBE_TIMEOUT="${PROBE_TIMEOUT:-20}"
# N7（2026-11-30）：只接受正整数；0/负数/非数字 → WARN 并回退 20，禁止关闭上限。
case "$PROBE_TIMEOUT" in
  ''|*[!0-9]*)
    printf '[probe] WARN PROBE_TIMEOUT=%s 非法（仅接受正整数），回退 20\n' "$PROBE_TIMEOUT" >&2
    PROBE_TIMEOUT=20
    ;;
  0)
    printf '[probe] WARN PROBE_TIMEOUT=0 非法（仅接受正整数），回退 20\n' "$PROBE_TIMEOUT" >&2
    PROBE_TIMEOUT=20
    ;;
esac
if [ -n "$missing_env" ]; then
  STATE="NO_CREDENTIAL"
  printf 'missing_env=%s\n' "$missing_env" > "$OUT_FILE"
  RC=1
  REASON="missing_env"
else
  # 总超时保护（2026-11-30 task-avail-hardening）：无超时的探针可能永久挂住。
  # 有 timeout 命令则强制上限；无则原样执行但打印 NOTE（可移植降级）。
  if command -v timeout >/dev/null 2>&1; then
    CHANNEL="$CHANNEL" timeout "$PROBE_TIMEOUT" bash -c "$RECIPE_CMD" > "$OUT_FILE" 2>&1
    RC=$?
  else
    printf '[probe] NOTE timeout 命令不可用，探针无强制上限执行（PROBE_TIMEOUT=%s 仅作记录）\n' "$PROBE_TIMEOUT" >&2
    CHANNEL="$CHANNEL" bash -c "$RECIPE_CMD" > "$OUT_FILE" 2>&1
    RC=$?
  fi
  if [ "$RC" -eq 0 ]; then
    STATE="REACHABLE"
  elif [ "$RC" -eq 124 ]; then
    # timeout(1) 超时约定退出码 124。超时 ≠ 通道不可用（可能只是慢/挂起），归 UNVERIFIED。
    STATE="UNVERIFIED"
    REASON="timeout"
  elif awk '
    BEGIN { IGNORECASE=1; throttled=0 }
    {
      lines[NR]=$0
      # HTTP 状态行含 429：如 HTTP/1.1 429 Too Many Requests
      if ($0 ~ /HTTP\/[0-9.]+[[:space:]]+429([^0-9]|$)/) { throttled=1 }
      # 429 token（非裸数字子串）
      if ($0 ~ /(^|[^0-9])429([^0-9]|$)/) has429[NR]=1
      # 限流语境词（同行/邻行）
      if ($0 ~ /too many|rate[ _-]?limit|throttl|retry-after|quota|请求过于频繁|频率限制|限流/) hasctx[NR]=1
    }
    END {
      if (throttled) exit 0
      for (i in has429) {
        if (hasctx[i] || hasctx[i-1] || hasctx[i+1]) exit 0
      }
      exit 1
    }
  ' "$OUT_FILE"; then
    # N6（2026-11-30）：限流识别要求 HTTP 语境——429 token 且同行/邻行有
    # too many/rate limit/throttl/retry-after/quota；或 HTTP/ 状态行含 429。
    # 纯数字 429（如 "processed 429 records"）不得命中。Rule 75.10：限流≠不可用。
    STATE="UNVERIFIED"
    REASON="throttled"
  elif grep -qiE '401|403|unauthoriz|forbidden|token|credential|invalid[_ -]?(api )?key|no such env|未配置|凭证' "$OUT_FILE"; then
    # 认证类失败：通道在、凭证不对。与「通道不可用」是不同结论，必须分开表述。
    STATE="NO_CREDENTIAL"
    REASON="auth"
  else
    STATE="UNREACHABLE"
  fi
fi

# ─── 输出摘要哈希（可移植 + fail-closed）─────────────────────────────────────
# Why: 空 out_sha 会让判定器只看 rc/ts 形状放过伪证据。sha256sum 在 macOS/BSD 可能缺失，
# 需回退 shasum -a 256，再回退 cksum（注明算法）。三者都不可用 → rc=2 且不写记录。
OUT_SHA=""; HASH_ALGO=""
if command -v sha256sum >/dev/null 2>&1; then
  OUT_SHA="$(sha256sum "$OUT_FILE" | awk '{print substr($1,1,16)}')"
  HASH_ALGO="sha256"
elif command -v shasum >/dev/null 2>&1; then
  OUT_SHA="$(shasum -a 256 "$OUT_FILE" | awk '{print substr($1,1,16)}')"
  HASH_ALGO="sha256"
elif command -v cksum >/dev/null 2>&1; then
  OUT_SHA="$(cksum "$OUT_FILE" | awk '{printf "%s-%s", $1, $2}')"
  HASH_ALGO="cksum"
fi
if [ -z "$OUT_SHA" ]; then
  printf '[probe] ERROR 无可用哈希命令（sha256sum/shasum/cksum 均缺失），拒绝写出无 out_sha 的证据记录\n' >&2
  exit 2
fi

OUT_LINES="$(wc -l < "$OUT_FILE" | tr -d ' ')"
TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
ANCHOR="rc=${RC};ts=${TS};scope=${SCOPE};out_sha=${OUT_SHA};out_lines=${OUT_LINES};hash_algo=${HASH_ALGO}"
[ -n "$REASON" ] && ANCHOR="${ANCHOR};reason=${REASON}"
[ -n "$NOTE" ] && ANCHOR="${ANCHOR};note=${NOTE//;/ }"

printf '[probe] channel=%s state=%s rc=%s scope=%s%s\n' "$CHANNEL" "$STATE" "$RC" "$SCOPE" "${REASON:+ reason=$REASON}"
printf '[probe] cmd=%s\n' "$RECIPE_CMD"
sed -n '1,3p' "$OUT_FILE" | sed 's/^/[probe]   /'

# ─── 落盘（无 plan-dir = 结果不可用于交付断言）───────────────────────────────
if [ -z "$PLAN_DIR" ]; then
  printf '[probe] WARN 未指定 --plan-dir：结果未落盘，不得用作交付面可用性断言（会缺失 anchor）\n' >&2
else
  [ -f "$PLANCTL" ] || die "planctl.py 不在位: $PLANCTL"
  # 记录 id 必须唯一（同一渠道可多次探测）：channel+UTC 秒+pid 后缀，避免同秒覆盖。
  REC_ID="avail-$(printf '%s' "$CHANNEL" | tr -c 'A-Za-z0-9._-' '-')-$(date -u +%Y%m%dT%H%M%SZ)-$$"
  rec_json="$(REC_ID="$REC_ID" REC_CMD="$RECIPE_CMD" REC_TARGET="$CHANNEL" REC_ANCHOR="$ANCHOR" REC_STATE="$STATE" python3 - <<'PY'
import json, os
print(json.dumps({
    "id": os.environ["REC_ID"],
    "face": "availability",
    "target": os.environ["REC_TARGET"],
    "method": os.environ["REC_CMD"],
    "anchor": os.environ["REC_ANCHOR"],
    "status": os.environ["REC_STATE"],
}, ensure_ascii=False))
PY
)"
  printf '%s' "$rec_json" >/dev/null
  if ! python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section evidence_faces --json "$rec_json" >/dev/null 2>"$OUT_FILE.err"; then
    printf '[probe] ERROR 记录落盘失败: %s\n' "$(head -2 "$OUT_FILE.err" 2>/dev/null || true)" >&2
    rm -f "$OUT_FILE.err"
    exit 3
  fi
  rm -f "$OUT_FILE.err"
  printf '[probe] recorded evidence_faces[face=availability,target=%s,status=%s]\n' "$CHANNEL" "$STATE"
  printf '[probe] anchor: %s\n' "$ANCHOR"
fi

case "$STATE" in
  REACHABLE) exit 0 ;;
  *) exit 1 ;;
esac
