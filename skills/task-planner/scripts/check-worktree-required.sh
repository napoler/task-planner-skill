#!/usr/bin/env bash
# check-worktree-required.sh — worktree 隔离判定器（2026-11-27 立；2026-12-01 判定重构）
#
# What/Why（2026-12-01 task-worktree-gate-hardening-20261201）：
#   原判定只按「文件数 / 行数 / delivery」三要素，且三者全部由调用方自报 →
#   ① 单文件 1 行改 skills/**、AGENTS.md、agents/*.md 等系统受管文件会被判 EXEMPT，
#      与契约「实现类无条件 REQUIRED」相悖；
#   ② 调用方传 --lines 1 即可自证豁免（判例 sess_c451b1bb：Write/Edit 被拦后改用 shell，
#      AGENTS.md 与 .zcode/skills/** 在主工作树直改，全程未建 worktree）。
#   现改为「路径分类优先」：先按目标路径归类（PROTECTED / IMPL / LEDGER / DOC / UNKNOWN），
#   再由类别定 REQUIRED/EXEMPT；行数与文件数只作加重信号，永不作为豁免依据。
#
# 用法（新，推荐）：
#   check-worktree-required.sh --paths <p1[,p2...]> [--lines N] [--delivery 0|1]
#                              [--root <project-root>] [--cwd <dir>]
# 用法（旧，兼容）：--files 等价于 --paths；--lines/--delivery 保留为加重信号。
#
# 输出（单行；rc=0 判定完成，rc=2 参数/环境错误 fail-closed）：
#   SATISFIED worktree                     全部目标均位于其所属仓的 linked worktree 内
#   REQUIRED worktree: <class> <path>
#   EXEMPT trivial: <reason>
#
# 类别：
#   LEDGER     plans/ 段、tmp/ output/ .cache/、git check-ignore 命中 → EXEMPT
#   DOC        .md/.txt 且 <=2 行且非交付型（delivery=0）→ EXEMPT
#   PROTECTED  任一路径含 skills/ 段；**/AGENTS.md、**/CLAUDE.md；$HOME 下
#              .zcode/.agents/.claude/.cursor/.config/opencode 的 skills|agents|commands 段；
#              settings*.json、cli/config.json、.mcp.json → REQUIRED（无条件）
#   IMPL       .sh/.py/.ts/.cjs/.js/.json/.yaml/.yml/.toml/.ini/.conf → REQUIRED
#   UNKNOWN    其余 → REQUIRED（fail-closed）
#
# 边界：本脚本只做判定，不创建 worktree、不读取计划状态；豁免令牌与阻断由
#       check-worktree-gate.sh 统一执行（单一执行点）。

set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage:
  check-worktree-required.sh --paths <p1[,p2...]> [--lines N] [--delivery 0|1] [--root DIR] [--cwd DIR]
  check-worktree-required.sh --files <p1[,p2...]> [--lines N] [--delivery 0|1] [--cwd DIR]   # 旧参数兼容

Exit: 0 = 判定完成；2 = 参数/环境错误（fail-closed）
Output: SATISFIED worktree | REQUIRED worktree: <reason> | EXEMPT trivial: <reason>
USAGE
}

PATHS_CSV=""
LINES=""
DELIVERY="0"
CWD=""
ROOT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --paths|--files) PATHS_CSV="${2:-}"; shift 2 ;;
    --lines)         LINES="${2:-}"; shift 2 ;;
    --delivery)      DELIVERY="${2:-}"; shift 2 ;;
    --root)          ROOT="${2:-}"; shift 2 ;;
    --cwd)           CWD="${2:-}"; shift 2 ;;
    -h|--help)       usage; exit 0 ;;
    *) echo "ERROR: unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$LINES" ]] || { echo "ERROR: --lines must be integer >= 0" >&2; exit 2; }
[[ "$LINES" =~ ^[0-9]+$ ]] || { echo "ERROR: --lines must be a non-negative integer, got: $LINES" >&2; exit 2; }
[[ "$DELIVERY" == "0" || "$DELIVERY" == "1" ]] || { echo "ERROR: --delivery must be 0 or 1, got: $DELIVERY" >&2; exit 2; }

_check_cwd="${CWD:-${TASK_WORKTREE_CHECK_CWD:-}}"
if [[ -n "$_check_cwd" ]]; then
  [[ -d "$_check_cwd" ]] || { echo "ERROR: check cwd not a directory: $_check_cwd" >&2; exit 2; }
  cd "$_check_cwd"
fi
[[ -n "$ROOT" ]] || ROOT="$(pwd)"

_abs() {
  case "$1" in
    /*) printf '%s' "$1" ;;
    *)  printf '%s/%s' "$(pwd)" "$1" ;;
  esac
}

# 路径所在目录（不存在则向上找已存在祖先）
_existing_dir() {
  local d="$1"
  while [[ ! -d "$d" && "$d" != "/" ]]; do d="$(dirname "$d")"; done
  printf '%s' "$d"
}

# 返回 0 = 该目录属于 linked worktree（git-dir 与 git-common-dir 不同）
_in_linked_worktree() {
  local dir="$1" repo gitdir common
  dir="$(_existing_dir "$dir")"
  repo="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || true)"
  [[ -n "$repo" ]] || return 1
  gitdir="$(git -C "$dir" rev-parse --git-dir 2>/dev/null || true)"
  common="$(git -C "$dir" rev-parse --git-common-dir 2>/dev/null || true)"
  [[ -n "$gitdir" && -n "$common" ]] || return 1
  [[ "$(cd "$dir" && cd "$gitdir" 2>/dev/null && pwd)" != "$(cd "$dir" && cd "$common" 2>/dev/null && pwd)" ]]
}

_repo_root_of() {
  local dir
  dir="$(_existing_dir "$(dirname "$1")")"
  git -C "$dir" rev-parse --show-toplevel 2>/dev/null || true
}

# 输出：<CLASS> <abs-path>
_classify_one() {
  local abs
  abs="$(realpath -m -- "$(_abs "$1")" 2>/dev/null || _abs "$1")"

  # LEDGER：计划簿记段（任意项目）+ 项目内机械产物区 + 全局临时区
  # 注意：不能用通配 */tmp/* —— 会把 <repo>/tmp/worktrees/<id>/skills/** 误判成产物区。
  case "$abs" in
    */plans/*|*/authority/*) printf 'LEDGER %s\n' "$abs"; return 0 ;;
  esac
  case "$abs" in
    /tmp/*|"${TMPDIR:-/tmp}"/*) printf 'LEDGER %s\n' "$abs"; return 0 ;;
    "$ROOT"/tmp/*|"$ROOT"/output/*|"$ROOT"/.cache/*) printf 'LEDGER %s\n' "$abs"; return 0 ;;
  esac
  local _r; _r="$(_repo_root_of "$abs")"
  if [[ -n "$_r" ]] && git -C "$_r" check-ignore -q -- "$abs" 2>/dev/null; then
    printf 'LEDGER %s\n' "$abs"; return 0
  fi

  case "$abs" in
    */skills/*) printf 'PROTECTED %s\n' "$abs"; return 0 ;;
    */AGENTS.md|*/CLAUDE.md) printf 'PROTECTED %s\n' "$abs"; return 0 ;;
    */.mcp.json|*/settings.json|*/settings.local.json) printf 'PROTECTED %s\n' "$abs"; return 0 ;;
    "$HOME"/.zcode/*|"$HOME"/.agents/*|"$HOME"/.claude/*|"$HOME"/.cursor/*|"$HOME"/.config/opencode/*)
      case "$abs" in
        */agents/*|*/commands/*|*/skills/*|*/cli/config.json|*/AGENTS.md)
          printf 'PROTECTED %s\n' "$abs"; return 0 ;;
      esac
      ;;
  esac

  case "$abs" in
    *.sh|*.py|*.ts|*.cjs|*.js|*.json|*.yaml|*.yml|*.toml|*.ini|*.conf)
      printf 'IMPL %s\n' "$abs"; return 0 ;;
  esac

  case "$abs" in
    *.md|*.markdown|*.MD|*.txt)
      if [[ "$DELIVERY" != "1" && "$LINES" -le 2 ]]; then
        printf 'DOC %s\n' "$abs"; return 0
      fi
      printf 'DOCDELIVERY %s\n' "$abs"; return 0 ;;
  esac

  printf 'UNKNOWN %s\n' "$abs"
}

[[ -n "$PATHS_CSV" && "$PATHS_CSV" != "none" ]] || { echo "EXEMPT trivial: no changes specified"; exit 0; }

_offending_class=""
_offending_path=""
_high_count=0
_doc_count=0
_count=0

IFS=',' read -r -a _paths <<< "$PATHS_CSV"
for _p in "${_paths[@]}"; do
  _p_trim="$(printf '%s' "$_p" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -n "$_p_trim" ]] || continue
  _count=$((_count + 1))
  _line="$(_classify_one "$_p_trim")"
  _cls="${_line%% *}"
  _ap="${_line#* }"
  case "$_cls" in
    LEDGER) continue ;;
    DOC) _doc_count=$((_doc_count + 1)); continue ;;
    *) _high_count=$((_high_count + 1)) ;;
  esac
  if _in_linked_worktree "$(dirname "$_ap")"; then
    continue
  fi
  if [[ -z "$_offending_class" ]]; then
    _offending_class="$_cls"; _offending_path="$_ap"
  elif [[ "$_cls" == "PROTECTED" && "$_offending_class" != "PROTECTED" ]]; then
    _offending_class="PROTECTED"; _offending_path="$_ap"
  fi
done

if [[ "$_count" -eq 0 ]]; then
  echo "EXEMPT trivial: no changes specified"; exit 0
fi

if [[ -n "$_offending_class" ]]; then
  case "$_offending_class" in
    PROTECTED)   echo "REQUIRED worktree: protected path $_offending_path" ;;
    IMPL)        echo "REQUIRED worktree: implementation path $_offending_path" ;;
    DOCDELIVERY) echo "REQUIRED worktree: delivery doc path $_offending_path" ;;
    *)           echo "REQUIRED worktree: unclassified (fail-closed) $_offending_path" ;;
  esac
  exit 0
fi

if [[ "$_high_count" -gt 0 ]]; then
  echo "SATISFIED worktree"; exit 0
fi

# 契约保留项：多文件改动 → REQUIRED（含纯过程文档；2026-11-27 决策矩阵原文）
if [[ "$_doc_count" -ge 2 ]]; then
  echo "REQUIRED worktree: multi-file change (files=${_doc_count})"; exit 0
fi

echo "EXEMPT trivial: process doc <=2 lines (lines=${LINES})"
exit 0
