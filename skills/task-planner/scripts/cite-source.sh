#!/usr/bin/env bash
# cite-source.sh — 权威来源引用记录器（2026-11-30 task-decision-evidence，A8 证据面载体）
#
# What: 为可用性断言写入一条权威来源（官方文档/接口规范）证据记录到 plan-state 的
#       evidence_faces(face=availability)。
# Why:  能力否定（"接口不存在/不支持/未实现"）不能仅凭一次运行时 probe 就下结论；
#       必须给出可核验的权威来源。A8 门检查 class=doc|spec 且 verified=1 的记录。
#
# Usage:
#   cite-source.sh --target <channel> --class doc|spec --src <file:line|URL> [--note "..."] --plan-dir <dir>
#
# 行为:
#   --src path:line (相对 git 仓根或绝对路径) → 校验文件存在、行号>=1 且 <=文件行数 → verified=1，否则 verified=0
#   --src http(s)://... → curl -fsS -m 10 -o /dev/null -w '%{http_code}' 探测；2xx/3xx → verified=1，否则 verified=0
#   写 evidence_faces[]: face=availability, target=<channel>, method=doc:<src>,
#     anchor=class=<doc|spec>;src=<src>;verified=<0|1>;ts=<ISO8601>;rc=...;scope=global;out_sha=...;out_lines=1;hash_algo=...
#     status=REACHABLE(verified=1) 或 UNVERIFIED(verified=0)
#   输出: [cite] target=... class=... verified=...
# Exit: 0=verified, 1=未验证, 2=用法/环境错误（含 plan-dir 不可写）
# 依赖: bash + python3（planctl 落盘） + (curl 用于 URL) + (sha256sum|shasum|cksum)
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLANCTL="$SCRIPT_DIR/planctl.py"

die() { printf '[cite] ERROR: %s\n' "$*" >&2; exit 2; }

TARGET=""; CLASS=""; SRC=""; NOTE=""; PLAN_DIR=""
while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="${2:-}"; shift 2 ;;
    --class) CLASS="${2:-}"; shift 2 ;;
    --src) SRC="${2:-}"; shift 2 ;;
    --note) NOTE="${2:-}"; shift 2 ;;
    --plan-dir) PLAN_DIR="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,30p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "未知参数: $1" ;;
  esac
done

[ -n "$TARGET" ] || die "缺少 --target <channel>"
[ -n "$CLASS" ] || die "缺少 --class doc|spec"
case "$CLASS" in doc|spec) ;; *) die "--class 只接受 doc|spec" ;; esac
[ -n "$SRC" ] || die "缺少 --src <file:line|URL>"
[ -n "$PLAN_DIR" ] || die "缺少 --plan-dir <dir>"
[ -d "$PLAN_DIR" ] || die "plan-dir 不存在: $PLAN_DIR"
[ -f "$PLANCTL" ] || die "planctl.py 不在位: $PLANCTL"
command -v python3 >/dev/null 2>&1 || die "python3 缺失"

# plan-dir 可写性预检
if ! touch "$PLAN_DIR/.cite-write-test.$$" 2>/dev/null; then
  die "plan-dir 不可写: $PLAN_DIR"
fi
rm -f "$PLAN_DIR/.cite-write-test.$$"

TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
VERIFIED=0
RC=1
REASON=""

# 判定 src 类型：URL 或 file:line
if printf '%s' "$SRC" | grep -qE '^https?://'; then
  # URL 探测：2xx/3xx -> verified=1，否则 verified=0（网络失败/404 都记 verified=0，不得假装成功）
  HTTP_CODE=""
  if command -v curl >/dev/null 2>&1; then
    HTTP_CODE="$(curl -fsS -m 10 -o /dev/null -w '%{http_code}' "$SRC" 2>/dev/null || true)"
  else
    HTTP_CODE=""
    REASON="curl_missing"
  fi
  case "$HTTP_CODE" in
    2??|3??)
      VERIFIED=1; RC=0; REASON="http_${HTTP_CODE}" ;;
    "")
      VERIFIED=0; RC=1; REASON="${REASON:-http_fail}" ;;
    *)
      VERIFIED=0; RC=1; REASON="http_${HTTP_CODE}" ;;
  esac
else
  # file:line 形态。允许 path:line；不含冒号行号则视为无效
  FILE_PART=""; LINE_PART=""
  if printf '%s' "$SRC" | grep -qE ':([0-9]+)$'; then
    LINE_PART="$(printf '%s' "$SRC" | sed -E 's/.*:([0-9]+)$/\1/')"
    FILE_PART="$(printf '%s' "$SRC" | sed -E 's/:([0-9]+)$//')"
  else
    FILE_PART="$SRC"
    LINE_PART=""
  fi

  # 解析路径：绝对路径直接用；相对路径相对 git 仓根
  RESOLVED=""
  if [ -z "$FILE_PART" ]; then
    VERIFIED=0; RC=1; REASON="bad_src"
  else
    if [ "${FILE_PART#/}" != "$FILE_PART" ]; then
      RESOLVED="$FILE_PART"
    else
      REPO_ROOT="$(git -C "$PLAN_DIR" rev-parse --show-toplevel 2>/dev/null || true)"
      [ -n "$REPO_ROOT" ] || REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"
      if [ -n "$REPO_ROOT" ]; then
        RESOLVED="$REPO_ROOT/$FILE_PART"
      else
        RESOLVED="$FILE_PART"
      fi
    fi

    if [ ! -f "$RESOLVED" ]; then
      VERIFIED=0; RC=1; REASON="file_missing"
    elif [ -z "$LINE_PART" ]; then
      VERIFIED=0; RC=1; REASON="line_missing"
    elif ! printf '%s' "$LINE_PART" | grep -qE '^[0-9]+$'; then
      VERIFIED=0; RC=1; REASON="line_bad"
    else
      LINE_N="$LINE_PART"
      FILE_LINES="$(wc -l < "$RESOLVED" | tr -d ' ')"
      # wc -l counts newlines; an empty file has 0. A 1-line file without trailing newline may count as 0 in some wc - handle generously: treat >=1 if file exists and non-empty
      if [ "$FILE_LINES" -eq 0 ] && [ -s "$RESOLVED" ]; then
        FILE_LINES=1
      fi
      if [ "$LINE_N" -ge 1 ] && [ "$LINE_N" -le "$FILE_LINES" ]; then
        VERIFIED=1; RC=0; REASON="file_line_ok"
      else
        VERIFIED=0; RC=1; REASON="line_oob"
      fi
    fi
  fi
fi

# 证据哈希（可移植 + fail-closed，与 probe-channel.sh 一致）
HASH_INPUT="$(mktemp)"
trap 'rm -f "$HASH_INPUT"' EXIT
printf 'target=%s\nclass=%s\nsrc=%s\nverified=%s\nts=%s\n' "$TARGET" "$CLASS" "$SRC" "$VERIFIED" "$TS" > "$HASH_INPUT"
OUT_SHA=""; HASH_ALGO=""
if command -v sha256sum >/dev/null 2>&1; then
  OUT_SHA="$(sha256sum "$HASH_INPUT" | awk '{print substr($1,1,16)}')"; HASH_ALGO="sha256"
elif command -v shasum >/dev/null 2>&1; then
  OUT_SHA="$(shasum -a 256 "$HASH_INPUT" | awk '{print substr($1,1,16)}')"; HASH_ALGO="sha256"
elif command -v cksum >/dev/null 2>&1; then
  OUT_SHA="$(cksum "$HASH_INPUT" | awk '{printf "%s-%s", $1, $2}')"; HASH_ALGO="cksum"
fi
[ -n "$OUT_SHA" ] || die "无可用哈希命令（sha256sum/shasum/cksum 均缺失），拒绝写出无 out_sha 的证据记录"

STATUS="UNVERIFIED"
[ "$VERIFIED" -eq 1 ] && STATUS="REACHABLE"
REC_ID="avail-cite-$(printf '%s' "$TARGET" | tr -c 'A-Za-z0-9._-' '-')-$(date -u +%Y%m%dT%H%M%SZ)-$$"
# anchor 必须满足 A3: rc/ts/scope/out_sha；同时携带 class/src/verified
ANCHOR="class=${CLASS};src=${SRC};verified=${VERIFIED};ts=${TS};rc=${RC};scope=global;out_sha=${OUT_SHA};out_lines=1;hash_algo=${HASH_ALGO}"
[ -n "$REASON" ] && ANCHOR="${ANCHOR};reason=${REASON}"
[ -n "$NOTE" ] && ANCHOR="${ANCHOR};note=$(printf '%s' "$NOTE" | tr ';' ' ')"

METHOD="doc:${SRC}"

rec_json="$(REC_ID="$REC_ID" REC_METHOD="$METHOD" REC_TARGET="$TARGET" REC_ANCHOR="$ANCHOR" REC_STATUS="$STATUS" python3 - <<'PY'
import json, os
print(json.dumps({
    "id": os.environ["REC_ID"],
    "face": "availability",
    "target": os.environ["REC_TARGET"],
    "method": os.environ["REC_METHOD"],
    "anchor": os.environ["REC_ANCHOR"],
    "status": os.environ["REC_STATUS"],
}, ensure_ascii=False))
PY
)"

if ! python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section evidence_faces --json "$rec_json" >/dev/null 2>"$HASH_INPUT.err"; then
  printf '[cite] ERROR 记录落盘失败: %s\n' "$(head -2 "$HASH_INPUT.err" 2>/dev/null || true)" >&2
  rm -f "$HASH_INPUT.err"
  exit 2
fi
rm -f "$HASH_INPUT.err"

printf '[cite] target=%s class=%s verified=%s\n' "$TARGET" "$CLASS" "$VERIFIED"
printf '[cite] recorded evidence_faces[face=availability,target=%s,status=%s,class=%s]\n' "$TARGET" "$STATUS" "$CLASS"

if [ "$VERIFIED" -eq 1 ]; then
  exit 0
fi
exit 1
