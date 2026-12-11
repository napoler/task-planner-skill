#!/usr/bin/env bash
# loop-state.sh — iterative-optimizer 循环状态文件唯一写入口（2026-12-12 task-skill-fix-audit）
# What: 初始化/追加轮次/校验 `loop-state.md`（轮次表 + QC 登记）。轮次与门控结果只经本脚本回填，
#       禁手改 Markdown（防轮次跳号、gate 枚举漂移、证据空壳——手写 MD 无法拦截）。
# Why:  原 SKILL.md 只规定"每轮结束必须回写状态文件（轮次表 + QC 证据 + 门控结果）"而无脚本入口，
#       门控结论靠手写、机器不可校验（skill-audit-g6 S85 命中）。
# Usage:
#   loop-state.sh init --state <file> --task-id <id> [--max N] [--qc "QC-1=检查命令;QC-2=检查命令"]
#   loop-state.sh add-round --state <file> --round <n> --action <文本> --evidence <文本> --gate <continue|RESOLVED|PARTIAL|BLOCKED>
#   loop-state.sh show --state <file>
#   loop-state.sh check --state <file>
# Rc: 0=ok, 1=用法/校验失败, 2=环境错误（state 不存在/不可读/已存在拒绝覆盖）
# 依赖: bash + coreutils（纯 shell，无 python/node）
set -euo pipefail

GATES="continue|RESOLVED|PARTIAL|BLOCKED"
usage() {
  printf '%s\n' \
    "usage: loop-state.sh init --state <file> --task-id <id> [--max N] [--qc \"QC-1=cmd;QC-2=cmd\"]" \
    "       loop-state.sh add-round --state <file> --round <n> --action <text> --evidence <text> --gate <$GATES>" \
    "       loop-state.sh show|check --state <file>" >&2
}

esc() { printf '%s' "$1" | tr '\n\r\t' '   ' | sed 's/|/\&#124;/g'; }

cmd="${1:-}"; [ -n "$cmd" ] || { usage; exit 1; }; shift || true

STATE=""; TASK_ID=""; MAX=5; QC=""; ROUND=""; ACTION=""; EVIDENCE=""; GATE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --state) [ $# -ge 2 ] || { usage; exit 1; }; STATE="$2"; shift 2 ;;
    --task-id) [ $# -ge 2 ] || { usage; exit 1; }; TASK_ID="$2"; shift 2 ;;
    --max) [ $# -ge 2 ] || { usage; exit 1; }; MAX="$2"; shift 2 ;;
    --qc) [ $# -ge 2 ] || { usage; exit 1; }; QC="$2"; shift 2 ;;
    --round) [ $# -ge 2 ] || { usage; exit 1; }; ROUND="$2"; shift 2 ;;
    --action) [ $# -ge 2 ] || { usage; exit 1; }; ACTION="$2"; shift 2 ;;
    --evidence) [ $# -ge 2 ] || { usage; exit 1; }; EVIDENCE="$2"; shift 2 ;;
    --gate) [ $# -ge 2 ] || { usage; exit 1; }; GATE="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) printf '[loop-state] unknown arg: %s\n' "$1" >&2; usage; exit 1 ;;
  esac
done
[ -n "$STATE" ] || { usage; exit 1; }

case "$cmd" in
  init)
    [ -n "$TASK_ID" ] || { printf '[loop-state] init 缺 --task-id\n' >&2; exit 1; }
    case "$MAX" in ''|*[!0-9]*) printf '[loop-state] --max 须为正整数: %s\n' "$MAX" >&2; exit 1 ;; esac
    [ "$MAX" -ge 1 ] || { printf '[loop-state] --max 须 ≥1\n' >&2; exit 1; }
    if [ -e "$STATE" ]; then
      printf '[loop-state] state 已存在，拒绝覆盖（断点续跑请直接 add-round/show）: %s\n' "$STATE" >&2; exit 2
    fi
    mkdir -p "$(dirname "$STATE")" 2>/dev/null || { printf '[loop-state] 目录不可建: %s\n' "$(dirname "$STATE")" >&2; exit 2; }
    {
      printf '# Loop State: %s\n\n' "$(esc "$TASK_ID")"
      printf '<!-- loop-state:format=v1 -->\n'
      printf -- '- max_iterations: %s\n\n' "$MAX"
      printf '## QC 登记\n\n| QC | 检查命令 |\n|---|---|\n'
      if [ -n "$QC" ]; then
        IFS=';' read -r -a _qcs <<< "$QC"
        for q in "${_qcs[@]}"; do
          [ -n "$q" ] || continue
          qid="${q%%=*}"; qcmd="${q#*=}"
          [ "$qid" != "$q" ] && [ -n "$qcmd" ] || { printf '[loop-state] --qc 条目须为 QC-N=检查命令: %s\n' "$q" >&2; exit 1; }
          printf '| %s | %s |\n' "$(esc "$qid")" "$(esc "$qcmd")"
        done
      fi
      printf '\n## 轮次表\n\n| 轮次 | 动作 | 证据 | 门控结果 |\n|---|---|---|---|\n'
    } > "$STATE" || { printf '[loop-state] 写入失败: %s\n' "$STATE" >&2; exit 2; }
    printf '[loop-state] init %s (max=%s)\n' "$STATE" "$MAX"
    ;;
  add-round)
    [ -f "$STATE" ] || { printf '[loop-state] state 不存在（先 init）: %s\n' "$STATE" >&2; exit 2; }
    case "$ROUND" in ''|*[!0-9]*) printf '[loop-state] --round 须为正整数: %s\n' "$ROUND" >&2; exit 1 ;; esac
    case "$GATE" in continue|RESOLVED|PARTIAL|BLOCKED) ;; *) printf '[loop-state] --gate 须为 %s: %s\n' "$GATES" "$GATE" >&2; exit 1 ;; esac
    [ -n "${ACTION// /}" ] || { printf '[loop-state] --action 不得为空\n' >&2; exit 1; }
    [ -n "${EVIDENCE// /}" ] || { printf '[loop-state] --evidence 不得为空（无证据 = 未验证）\n' >&2; exit 1; }
    grep -q '^## 轮次表' "$STATE" || { printf '[loop-state] state 缺「## 轮次表」段（非本脚本产物？）: %s\n' "$STATE" >&2; exit 1; }
    last="$(grep -E '^\| [0-9]+ \|' "$STATE" | tail -1 | awk -F'|' '{gsub(/ /,"",$2); print $2}' || true)"
    expect=$(( ${last:-0} + 1 ))
    if [ "$ROUND" -ne "$expect" ]; then
      printf '[loop-state] 轮次须连续递增：期望 %s，收到 %s（禁跳号/补写历史轮）\n' "$expect" "$ROUND" >&2; exit 1
    fi
    printf '| %s | %s | %s | %s |\n' "$ROUND" "$(esc "$ACTION")" "$(esc "$EVIDENCE")" "$GATE" >> "$STATE" \
      || { printf '[loop-state] 追加失败: %s\n' "$STATE" >&2; exit 2; }
    printf '[loop-state] round %s appended (gate=%s)\n' "$ROUND" "$GATE"
    ;;
  show)
    [ -f "$STATE" ] || { printf '[loop-state] state 不存在: %s\n' "$STATE" >&2; exit 2; }
    cat "$STATE"
    ;;
  check)
    [ -f "$STATE" ] || { printf '[loop-state] state 不存在: %s\n' "$STATE" >&2; exit 2; }
    bad=0
    grep -q '^<!-- loop-state:format=v1 -->' "$STATE" || { printf '[loop-state] FAIL: 缺 format 标记\n' >&2; bad=1; }
    grep -q '^## QC 登记' "$STATE" || { printf '[loop-state] FAIL: 缺 QC 登记段\n' >&2; bad=1; }
    grep -q '^## 轮次表' "$STATE" || { printf '[loop-state] FAIL: 缺 轮次表段\n' >&2; bad=1; }
    n=0; prev=0
    while IFS= read -r line; do
      r="$(printf '%s' "$line" | awk -F'|' '{gsub(/ /,"",$2); print $2}')"
      a="$(printf '%s' "$line" | awk -F'|' '{print $3}')"
      e="$(printf '%s' "$line" | awk -F'|' '{print $4}')"
      g="$(printf '%s' "$line" | awk -F'|' '{gsub(/ /,"",$5); print $5}')"
      [ "$r" -eq $((prev + 1)) ] 2>/dev/null || { printf '[loop-state] FAIL: 轮次不连续（%s 后出现 %s）\n' "$prev" "$r" >&2; bad=1; }
      case "$g" in continue|RESOLVED|PARTIAL|BLOCKED) ;; *) printf '[loop-state] FAIL: 轮次 %s gate 非法「%s」\n' "$r" "$g" >&2; bad=1 ;; esac
      [ -n "$(printf '%s' "$a" | tr -d ' ')" ] || { printf '[loop-state] FAIL: 轮次 %s 动作为空\n' "$r" >&2; bad=1; }
      [ -n "$(printf '%s' "$e" | tr -d ' ')" ] || { printf '[loop-state] FAIL: 轮次 %s 证据为空\n' "$r" >&2; bad=1; }
      prev="$r"; n=$((n + 1))
    done < <(grep -E '^\| [0-9]+ \|' "$STATE" || true)
    [ "$bad" -eq 0 ] || exit 1
    printf '[loop-state] PASS（轮次=%s，连续性/枚举/证据齐备）\n' "$n"
    ;;
  *) usage; exit 1 ;;
esac
