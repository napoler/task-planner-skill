#!/usr/bin/env bash
# git-history-probe.sh — 路径历史取证探针（A9 / 97.8.8 的机器载体）
#
# What: 对一条路径执行 Git 全历史查询，把结果落成 plan-state 的 evidence_faces 记录
#       （face=availability, class=history），供 check-availability-claims.sh 的 A9 消费。
# Why:  判例(2026-12-01)=目标文件当前被删除后，执行方以「文件不存在」为由中止调研。
#       工具一直存在（git log --all --full-history / --diff-filter=D / rev-list --objects），
#       缺的是「必须执行并留证」的载体。本脚本让"历史查过没有"变成可判定的结构化记录。
#       空结果同样是证据：UNREACHABLE 表示全历史查询已执行且为空，支撑「该路径从未入库」的结论。
#
# 判据:
#   REACHABLE   = 全历史对象里有该路径的 blob（git rev-list --all --objects -- <path> 非空）
#   UNREACHABLE = 全历史查询已执行且为空（rc=0，输出为空）
#   两种状态都写 class=history;verified=1;rc=0;ts=...;scope=...;out_sha=...
#
# Usage:
#   git-history-probe.sh --path <p> --plan-dir <dir> [--repo <path>]
#     [--scope global|session] [--dry-run]
# Exit: 0=记录已落盘；1=REACHABLE/UNREACHABLE 判定后写盘失败；2=用法/环境错误
# 依赖: bash + git + (sha256sum|shasum|cksum) + python3（经 planctl.py 落盘）
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLANCTL="$SCRIPT_DIR/planctl.py"

die() { printf '[hist-probe] ERROR: %s\n' "$*" >&2; exit 2; }

PATH_ARG=""; PLAN_DIR=""; REPO=""; SCOPE="global"; DRY=0
while [ $# -gt 0 ]; do
  case "$1" in
    --path)     PATH_ARG="${2:-}"; shift 2 ;;
    --plan-dir) PLAN_DIR="${2:-}"; shift 2 ;;
    --repo)     REPO="${2:-}"; shift 2 ;;
    --scope)    SCOPE="${2:-}"; shift 2 ;;
    --dry-run)  DRY=1; shift ;;
    -h|--help)  sed -n '2,22p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "未知参数: $1" ;;
  esac
done
[ -n "$PATH_ARG" ] || die "缺少 --path <p>"
[ -n "$PLAN_DIR" ] || die "缺少 --plan-dir <dir>"
case "$SCOPE" in global|session) ;; *) die "--scope 只接受 global|session" ;; esac

if [ -z "$REPO" ]; then
  REPO="$(git -C "$PLAN_DIR" rev-parse --show-toplevel 2>/dev/null || true)"
fi
[ -n "$REPO" ] || REPO="$(git rev-parse --show-toplevel 2>/dev/null || true)"
[ -n "$REPO" ] || die "无法解析 git 仓库根（用 --repo 指定）"
git -C "$REPO" rev-parse --git-dir >/dev/null 2>&1 || die "不是 git 工作树: $REPO"

# 统一成相对仓库根的形式（兼容绝对路径/带 ./ 前缀）
REL="$PATH_ARG"
case "$REL" in
  "$REPO"/*) REL="${REL#"$REPO"/}" ;;
  ./*) REL="${REL#./}" ;;
esac

sha256_or_sum() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum | cut -d' ' -f1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 | cut -d' ' -f1
  else cksum | cut -d' ' -f1,2 | tr ' ' '-'
  fi
}

TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

# 全历史对象查询：输出 "<blob-sha> <path>"（若该路径任何历史版本存在）
# Why 先取 rc 再截断: `git ... | head` 会吞掉 git 失败（pipe 返回 head 的 rc），
# 从而把"查询失败"误记成 UNREACHABLE+verified=1 的伪证据——审计 P1 判例。
OBJ_OUT="$(git -C "$REPO" rev-list --all --objects -- "$REL" 2>/dev/null)"; GIT_RC=$?
[ "$GIT_RC" -eq 0 ] || { printf '[hist-probe] ERROR git 查询失败 rc=%s（不写证据；先修仓库/权限再重试）\n' "$GIT_RC" >&2; exit 2; }
OBJ_OUT="$(printf '%s' "$OBJ_OUT" | head -n 50)"
if [ -n "$OBJ_OUT" ]; then
  STATE="REACHABLE"
  BLOB_SHA="$(printf '%s\n' "$OBJ_OUT" | head -n 1 | cut -d' ' -f1)"
  OUT_SHA="$(printf '%s' "$OBJ_OUT" | sha256_or_sum)"
  DEL_COMMITS="$(git -C "$REPO" log --all --diff-filter=D --format='%h' -- "$REL" 2>/dev/null | head -n 5 | tr '\n' ',' || true)"
  NOTE="blob=$BLOB_SHA;deleted_in=${DEL_COMMITS%,}"
else
  # 再确认一次：全历史提交轨迹也为空，才允许 UNREACHABLE（同样校验 rc）
  LOG_OUT="$(git -C "$REPO" log --all --full-history --oneline -- "$REL" 2>/dev/null)"; LOG_RC=$?
  [ "$LOG_RC" -eq 0 ] || { printf '[hist-probe] ERROR git log 失败 rc=%s（不写证据）\n' "$LOG_RC" >&2; exit 2; }
  LOG_OUT="$(printf '%s' "$LOG_OUT" | head -n 5)"
  STATE="UNREACHABLE"
  BLOB_SHA=""
  OUT_SHA="$(printf '%s' "$LOG_OUT" | sha256_or_sum)"
  NOTE="no-history"
fi

ANCHOR="class=history;path=${REL};sha=${BLOB_SHA:-none};rc=0;ts=${TS};scope=${SCOPE};out_sha=${OUT_SHA};verified=1;${NOTE}"

if [ "$DRY" -eq 1 ]; then
  printf '[hist-probe] DRY path=%s state=%s anchor=%s\n' "$REL" "$STATE" "$ANCHOR"
  exit 0
fi

# 经 planctl 落盘（evidence_faces 唯一写入口）
# 记录 id 必须唯一（同一路径可多次取证）：hist-<path slug>-<UTC秒>-<pid>，避免同秒覆盖。
REC_ID="hist-$(printf '%s' "$REL" | tr -c 'A-Za-z0-9._-' '-')-$(date -u +%Y%m%dT%H%M%SZ)-$$"
JSON="$(REC_ID="$REC_ID" REL="$REL" ANCHOR="$ANCHOR" STATE="$STATE" python3 - <<'PY'
import json, os
print(json.dumps({
    "id": os.environ["REC_ID"],
    "face": "availability",
    "target": "path:" + os.environ["REL"],
    "method": "git:rev-list --all --objects",
    "anchor": os.environ["ANCHOR"],
    "status": os.environ["STATE"],
}, ensure_ascii=False))
PY
)"
if ! python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section evidence_faces --json "$JSON" >/dev/null 2>&1; then
  printf '[hist-probe] ERROR 记录落盘失败（planctl add）\n' >&2
  exit 1
fi

printf '[hist-probe] path=%s state=%s sha=%s scope=%s id=%s\n' "$REL" "$STATE" "${BLOB_SHA:-none}" "$SCOPE" "$REC_ID"
printf '[hist-probe] anchor: %s\n' "$ANCHOR"
exit 0
