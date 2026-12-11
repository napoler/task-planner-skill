#!/usr/bin/env bash
# sweep-garbage.sh — 收尾垃圾盘点/判废门（task-posttask-cleanup-20261204）
# What:  盘点 tmp 超龄产物、受管临时后缀、会话状态残留；worktree/trash 只提示；写 sweep-report.json。
# Why:   用户 2026-12-04 要求任务结束清理非可用内容且保证产出纯粹；判废必须可审查、受管文件不物理删。
# Usage: sweep-garbage.sh --plan-dir <目录> [--execute]
# Env:   SYNC_CLEANUP_ENFORCE=enforce|warn|off；SWEEP_MAX_AGE_DAYS=7（零新 config 键）
# Rc:    0=PASS/提示清单/warn 降级, 1=FAIL(enforce 有未处置受管临时后缀), 2=环境错误, 3=用法错误
# 依赖: bash + find/git/coreutils（纯 shell，无 python/node）；协议见 ../references/protocol.md。
set -euo pipefail

PLAN_DIR=""; EXECUTE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --plan-dir) [ $# -ge 2 ] || { printf '[sweep-garbage] usage: --plan-dir <目录>\n' >&2; exit 3; }; PLAN_DIR="$2"; shift 2 ;;
    --plan-dir=*) PLAN_DIR="${1#*=}"; shift ;;
    --execute) EXECUTE=1; shift ;;
    -h|--help) printf '[sweep-garbage] usage: sweep-garbage.sh --plan-dir <目录> [--execute]\n'; exit 0 ;;
    *) printf '[sweep-garbage] unknown arg: %s\n' "$1" >&2; exit 3 ;;
  esac
done
[ -n "$PLAN_DIR" ] || { printf '[sweep-garbage] usage: --plan-dir <目录>\n' >&2; exit 3; }
ENFORCE="${SYNC_CLEANUP_ENFORCE:-enforce}"
case "$ENFORCE" in enforce|warn|off) ;; *) ENFORCE="enforce" ;; esac
if [ "$ENFORCE" = "off" ]; then
  printf '[sweep-garbage] SKIP (SYNC_CLEANUP_ENFORCE=off)\n'
  exit 0
fi
if [ ! -d "$PLAN_DIR" ]; then
  printf '[sweep-garbage] SKIP plan-dir-not-found: %s\n' "$PLAN_DIR"
  exit 0
fi
PLAN_DIR="$(cd "$PLAN_DIR" && pwd -P)"
ROOT="$(git -C "$PLAN_DIR" rev-parse --show-toplevel 2>/dev/null || printf '')"
[ -n "$ROOT" ] || ROOT="$(cd "$PLAN_DIR/../.." 2>/dev/null && pwd -P || printf '%s' "$PLAN_DIR")"
DAYS="${SWEEP_MAX_AGE_DAYS:-7}"
case "$DAYS" in ''|*[!0-9]*) printf '[sweep-garbage] ENV-ERROR: SWEEP_MAX_AGE_DAYS 须为非负整数\n' >&2; exit 2 ;; esac

jesc() { local s="$1"; s="${s//\\/\\\\}"; s="${s//\"/\\\"}"; printf '%s' "$s"; }
declare -a IP=() IC=() IR=() IE=() ID=() IM=()
declare -A seen=()
add_item() {
  local p="$1" cat="$2" risk="$3" ev="$4" disp="$5" move="$6"
  [ -n "${seen[$p]+x}" ] && return 0
  seen[$p]=1
  IP+=("$p"); IC+=("$cat"); IR+=("$risk"); IE+=("$ev"); ID+=("$disp"); IM+=("$move")
}
is_temp_basename() {
  case "$(basename -- "$1")" in
    *.tmp|*.tmp.*|*~|*.swp|*.swo|.DS_Store|.#*|._*) return 0 ;;
  esac
  return 1
}

# ① tmp/ 超龄产物（gitignore 丢弃区；--execute 才 rm）
# 2026-12-04 task-posttask-cleanup-20261204 ① prune：
# What: tmp 扫描 prune 排除 tmp/worktrees/**（find -prune 跳过整个工作树目录）
# Why:  worktree 内可能有未提交产物，只能走 git worktree remove（Rule 123/§十一）；--execute 直接 rm 会误删在途任务工作树；dogfooding 判例=主仓 dry-run 曾把 wt 内文件列为 tmp 项。
if [ -d "$ROOT/tmp" ]; then
  while IFS= read -r -d '' f; do
    add_item "${f#$ROOT/}" "tmp_task_artifact" "低" "mtime>${DAYS}天" "--execute 时 rm（tmp=gitignore 丢弃区）" 2
  done < <(find "$ROOT/tmp" -path "$ROOT/tmp/worktrees" -prune -o -type f -mtime "+$DAYS" -print0 2>/dev/null || true)
fi

# ② 受管路径临时后缀（复用 check-temp-hygiene 污染面：已跟踪/staged，仓根 tmp/ 豁免）
if command -v git >/dev/null 2>&1 && [ -n "$(git -C "$ROOT" rev-parse --show-toplevel 2>/dev/null || true)" ]; then
  while IFS= read -r -d '' p; do
    case "$p" in tmp/*|./tmp/*) continue ;; esac
    while [ "${p#./}" != "$p" ]; do p="${p#./}"; done
    is_temp_basename "$p" || continue
    [ -e "$ROOT/$p" ] || continue
    add_item "$p" "managed_temp_suffix" "中" "git 已跟踪/staged 临时后缀（check-temp-hygiene 污染面）" "判废→mv trash/" 1
  done < <({ git -C "$ROOT" ls-files -z 2>/dev/null || true; git -C "$ROOT" diff --cached --name-only -z 2>/dev/null || true; })
fi

# ③ 会话状态残留（非活跃 sid 或超龄）
# 2026-12-04 task-posttask-cleanup-20261204 ③ 活跃判定修正（dogfooding 判例②）：
# What: 活跃判定=sid 命中 .plan_required_side/*.plan_required 与 .active_plan_side/*.active_plan 的 basename 并集（case 首尾补空格防子串误匹配）。
# Why:  旧逻辑 grep 文件内容且 [ -f ] 误跳过 .active_plan_side 目录（其内容为空文件），并行活跃会话状态会被误判为死残留（dogfooding 判例②）。
# 2026-12-04 task-posttask-cleanup-20261204 判例③：What: sid 比对前统一去连字符归一化（norm_sid）；Why: plan-sess_*.md 带连字符而 sidecar basename 无连字符，不归一化活跃会话被误判死残留（ERR-SIDNORM 已实损 2 文件后恢复）。
live_sids=""
for marker in "$ROOT/plans/.plan_required_side"/*.plan_required "$ROOT/plans/.active_plan_side"/*.active_plan; do
  [ -f "$marker" ] || continue
  b="$(basename -- "$marker")"
  b="${b%.plan_required}"; b="${b%.active_plan}"
  b="${b//-/}"
  live_sids="$live_sids $b"
done
for f in "$ROOT/plans/.content-drift"/*.state "$ROOT/plans/.tier_state"/*.st "$ROOT/.zcode/plans"/plan-sess_*.md; do
  [ -f "$f" ] || continue
  sid="$(basename -- "$f")"
  sid="${sid%.state}"; sid="${sid%.st}"; sid="${sid#plan-sess_}"; sid="${sid%.md}"
  norm_sid="${sid//-/}"
  active=0
  case " $live_sids " in *" $norm_sid "*) active=1 ;; esac
  old=0
  [ -n "$(find "$f" -mtime "+$DAYS" -print -quit 2>/dev/null || true)" ] && old=1
  if [ "$active" -eq 0 ] || [ "$old" -eq 1 ]; then
    add_item "${f#$ROOT/}" "session_state_residue" "低" "非活跃 sid${sid:+:$sid}${old:++mtime>${DAYS}天}" "判废→mv trash/" 1
  fi
done

# ④ hints: worktree 遗留（仅提示，不动 git）；⑤ trash 审计（只报告）
declare -a HINTS=()
wt_branches="$(git -C "$ROOT" branch --list 'wt/*' 2>/dev/null | grep -c . || true)"
wt_dirs=0
[ -d "$ROOT/tmp/worktrees" ] && wt_dirs="$(find "$ROOT/tmp/worktrees" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | grep -c . || true)"
if [ "${wt_branches:-0}" -gt 0 ] || [ "${wt_dirs:-0}" -gt 0 ]; then
  wt_names="$(git -C "$ROOT" branch --list 'wt/*' 2>/dev/null | sed 's/^[* ]*//' | paste -sd, - 2>/dev/null || printf '')"
  HINTS+=("{\"type\": \"worktree_residue\", \"detail\": \"wt/* 分支 ${wt_branches:-0} 个($([ -n "$wt_names" ] && jesc "${wt_names:0:120}")) / 孤儿目录 ${wt_dirs:-0} 个\", \"action\": \"人工 git worktree remove + branch -d（本机制不动 git）\"}")
fi
if [ -d "$ROOT/trash" ]; then
  n="$(find "$ROOT/trash" -mindepth 1 -maxdepth 1 2>/dev/null | grep -c . || true)"
  oldest="$(find "$ROOT/trash" -mindepth 1 -printf '%TY-%Tm-%Td\n' 2>/dev/null | sort | head -n1 || true)"
  HINTS+=("{\"type\": \"trash_audit\", \"detail\": \"trash/ 条目 ${n:-0} 个，最老 ${oldest:-n/a}\", \"action\": \"只报告；清空需用户显式指令\"}")
else
  HINTS+=("{\"type\": \"trash_audit\", \"detail\": \"无 trash/ 目录（无需审计）\", \"action\": \"只报告；清空需用户显式指令\"}")
fi

# --execute: tmp 内 rm；判废受管项 mv trash/（mkdir -p；重名 .N）；禁删受管文件/禁 git 操作
declare -a MOVED=() REMOVED=()
if [ "$EXECUTE" -eq 1 ]; then
  mkdir -p "$ROOT/trash"
  for i in "${!IP[@]}"; do
    src="$ROOT/${IP[$i]}"
    [ -e "$src" ] || continue
    case "${IM[$i]}" in
      2) rm -f -- "$src" && REMOVED+=("${IP[$i]}") ;;
      1) base="$(basename -- "$src")"; dest="$ROOT/trash/$base"; n=1
         while [ -e "$dest" ]; do dest="$ROOT/trash/$base.$n"; n=$((n + 1)); done
         if mv -- "$src" "$dest"; then MOVED+=("${IP[$i]}"); fi ;;
    esac
  done
fi

# 报告写计划目录（mktemp 同目录 + mv 原子落盘），字段名对齐 design-brief §4
TMP_REPORT="$(mktemp "$PLAN_DIR/.sweep-report.XXXXXX")"
{
  printf '{\n  "task_id": "%s",\n' "$(jesc "$(basename -- "$PLAN_DIR")")"
  printf '  "generated_at": "%s",\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  "mode": "%s",\n' "$([ "$EXECUTE" -eq 1 ] && printf execute || printf dry-run)"
  printf '  "summary": {"garbage_total": %s, "movable": %s, "hint_only": %s},\n' "${#IP[@]}" "${#IP[@]}" "${#HINTS[@]}"
  printf '  "items": ['
  for i in "${!IP[@]}"; do
    [ "$i" -gt 0 ] && printf ','
    printf '\n    {"path": "%s", "category": "%s", "risk": "%s", "evidence": "%s", "disposition": "%s"}' \
      "$(jesc "${IP[$i]}")" "${IC[$i]}" "${IR[$i]}" "$(jesc "${IE[$i]}")" "$(jesc "${ID[$i]}")"
  done
  printf '\n  ],\n  "hints": ['
  for i in "${!HINTS[@]}"; do
    [ "$i" -gt 0 ] && printf ','
    printf '\n    %s' "${HINTS[$i]}"
  done
  printf '\n  ],\n  "disposition": {"executed": %s, "moved_to_trash": [' "$([ "$EXECUTE" -eq 1 ] && printf true || printf false)"
  for i in "${!MOVED[@]}"; do [ "$i" -gt 0 ] && printf ','; printf '"%s"' "$(jesc "${MOVED[$i]}")"; done
  printf '], "removed": ['
  for i in "${!REMOVED[@]}"; do [ "$i" -gt 0 ] && printf ','; printf '"%s"' "$(jesc "${REMOVED[$i]}")"; done
  printf ']}\n}\n'
} > "$TMP_REPORT"
mv -f -- "$TMP_REPORT" "$PLAN_DIR/sweep-report.json"

# 退出判定：enforce 档下未处置的 managed_temp_suffix 才阻断；其他类目只清单提示。
unresolved=0
for i in "${!IC[@]}"; do
  [ "${IC[$i]}" = "managed_temp_suffix" ] || continue
  case " ${MOVED[*]+"${MOVED[*]}"} " in *" ${IP[$i]} "*) continue ;; esac
  unresolved=$((unresolved + 1))
done
if [ "$unresolved" -gt 0 ] && [ "$ENFORCE" = "enforce" ]; then
  printf '[sweep-garbage] FAIL (managed_temp_suffix 未处置=%s)\n' "$unresolved"
  printf '[next] bash <skill>/scripts/sweep-garbage.sh --plan-dir <计划目录> --execute（受管判废 mv trash/，不物理删；<skill>=本技能目录，仓库 skills/sync-cleanup/，部署位 ~/.zcode/skills/sync-cleanup/）\n'
  exit 1
fi
printf '[sweep-garbage] PASS (items=%s, hints=%s, mode=%s)\n' "${#IP[@]}" "${#HINTS[@]}" "$([ "$EXECUTE" -eq 1 ] && printf execute || printf dry-run)"
if [ "${#IP[@]}" -gt 0 ] || [ "${#HINTS[@]}" -gt 0 ]; then
  printf '[next] 复核 %s/sweep-report.json；判废项用 --execute 处置；worktree/trash 仅提示\n' "$PLAN_DIR"
fi
exit 0
