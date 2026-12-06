#!/usr/bin/env bash
# [2026-12-03 S20/C-1] waiver-log.sh — 跳过/降级/放行豁免账本（追加式唯一入口）
#
# What: 提供 CLI（record / summary）与 bash API（waiver_record），把每次门控豁免
#       以单行 JSON 追加到 <plan-dir>/gate-waivers.jsonl；summary 输出汇总行与逐条清单。
# Why:  历史上 *_SKIP=1 / *_FORCE_PLANS=1 / *_ENFORCE=off / fail-open 分支直接 rc=0
#       且无持久留痕（track-c-brief:18-20），事后无法回答「谁在何时授权了哪次放行」。
#       本文件是 C-1 对外契约，字段名与 summary 文案不得改；轨道 A 按同一契约调用。
# 契约: 永不阻断调用方——参数缺失、目录不存在/不可写、jq 缺失、JSON 解析失败一律 rc=0，
#       并在 stderr 打 WARN；同 gate+kind+via 重复出现按在案去重（首因保留，≥3 条附升级提示），
#       rc 与放行语义零变化。
# 依赖: bash + jq（可选；jq 缺失时 authorized=false；summary 走纯 bash 文本回退），
#       不依赖 Python/Node（AGENTS.md §5 脚本规范）。
set -euo pipefail

waiver_log_warn() {
  printf '[waiver] WARN %s\n' "$*" >&2
}

# _waiver_json_quote <字符串> — 输出 JSON 字符串字面量（含两端引号）
# What: 转义反斜杠、双引号与三种常见控制字符；Why: jq 为可选依赖，写账本时不能假定它存在。
_waiver_json_quote() {
  local s="$1"
  s=${s//\\/\\\\}
  s=${s//\"/\\\"}
  s=${s//$'\n'/\\n}
  s=${s//$'\r'/\\r}
  s=${s//$'\t'/\\t}
  printf '"%s"' "$s"
}

# _waiver_unescape <JSON 字符串内容> — 单遍反转义（不把 \\n 误判为换行）
# What: 逐字符扫描 \n \r \t \" \\ ; Why: 两次批量替换会把字面量反斜杠+n 错转成换行。
_waiver_unescape() {
  local s="$1" out="" i ch next
  for ((i = 0; i < ${#s}; i++)); do
    ch="${s:i:1}"
    if [ "$ch" != '\' ]; then
      out+="$ch"
      continue
    fi
    i=$((i + 1))
    next="${s:i:1}"
    case "$next" in
      n) out+=$'\n' ;;
      r) out+=$'\r' ;;
      t) out+=$'\t' ;;
      '"') out+='"' ;;
      '\') out+='\' ;;
      *) out+="$next" ;;
    esac
  done
  printf '%s' "$out"
}

# _waiver_json_string <整行 JSON> <字段名> — 文本回退取值（jq 缺失时使用）
_waiver_json_string() {
  local line="$1" key="$2" value=""
  if [[ $line =~ \"$key\"[[:space:]]*:[[:space:]]*\"(([^\"\\]|\\.)*)\" ]]; then
    value=$(_waiver_unescape "${BASH_REMATCH[1]}")
  fi
  printf '%s' "$value"
}

# _waiver_authorized <plan-dir> <via> — 判定 via 中的变量/参数名是否在 decisions 文本中被授权
# What: 从 via 提取大写标识符（如 RESEARCH_FOOTING_SKIP），逐个在 plan-state.json 的
#       decisions[].decision / .rationale 中做 contains 匹配；无大写标识符时用整个 via。
# Why:  授权证据只存在 decisions 文本（C-1 原文），不能靠调用方自报；jq 缺失按契约
#       记 false + WARN，绝不因判定失败阻断调用方。
_waiver_authorized() {
  local plan_dir="$1" via="$2"
  local state="$plan_dir/plan-state.json"
  if ! command -v jq >/dev/null 2>&1; then
    waiver_log_warn "jq 不可用，authorized=false（via=$via）"
    printf 'false'
    return 0
  fi
  if [ ! -f "$state" ]; then
    printf 'false'
    return 0
  fi

  local -a needles=()
  local rest="$via" needle
  while [[ $rest =~ ([A-Z][A-Z0-9_]{2,}) ]]; do
    needle="${BASH_REMATCH[1]}"
    needles+=("$needle")
    rest="${rest#*"$needle"}"
  done
  if [ ${#needles[@]} -eq 0 ]; then
    needles+=("$via")
  fi

  local authorized=false rc
  for needle in "${needles[@]}"; do
    [ -n "$needle" ] || continue
    if jq -e --arg needle "$needle" '
      (.decisions // []) | any(.[]?;
        (((.decision // "") | tostring) + " " + ((.rationale // "") | tostring)) | contains($needle))
    ' "$state" >/dev/null 2>&1; then
      authorized=true
      break
    else
      rc=$?
      if [ "$rc" -gt 1 ]; then
        waiver_log_warn "plan-state.json 解析失败（jq rc=$rc）：$state"
        break
      fi
    fi
  done
  printf '%s' "$authorized"
}

# waiver_record --plan-dir <dir> --gate <name> --kind <KIND> --via <via> [--note <note>]
# What: 追加一条账本记录；字段固定 at/gate/kind/via/authorized/sid/task_id（C-1 原文）。
# --note: 仅兼容 CLI 调用形态；固定字段契约不含 note，故不写入（不擅自扩字段）。
# Why:  失败时 rc 恒 0，避免把「留痕」变成新的阻断源；不可写时只 WARN 一次。
waiver_record() {
  local plan_dir="" gate="" kind="" via="" note="" key
  while [ $# -gt 0 ]; do
    key="$1"
    if [ $# -lt 2 ]; then
      waiver_log_warn "参数 $key 缺少取值，记录跳过"
      return 0
    fi
    case "$key" in
      --plan-dir) plan_dir="$2" ;;
      --gate) gate="$2" ;;
      --kind) kind="$2" ;;
      --via) via="$2" ;;
      --note) note="$2" ;;
      *) waiver_log_warn "未知参数 $key，记录跳过" ; return 0 ;;
    esac
    shift 2
  done

  if [ -z "$plan_dir" ] || [ -z "$gate" ] || [ -z "$kind" ] || [ -z "$via" ]; then
    waiver_log_warn "record 缺少必填参数（plan-dir/gate/kind/via），记录跳过"
    return 0
  fi
  if [ ! -d "$plan_dir" ] || [ ! -w "$plan_dir" ]; then
    waiver_log_warn "计划目录不存在或不可写，放弃留痕：$plan_dir"
    return 0
  fi
  local log="$plan_dir/gate-waivers.jsonl"
  if [ -e "$log" ] && [ ! -w "$log" ]; then
    waiver_log_warn "账本文件不可写，放弃留痕：$log"
    return 0
  fi

  # [2026-12-07 task-failopen-selftest-slim-20261207 修复4] 同因豁免去重+存量计数升级提示
  # What: 同 plan 内同 gate+kind+via 三元组已有记录 → 不重复追加（记账幂等化）；在案 ≥3 条
  #       → 额外输出「门判定与事实脱节」升级指引（不阻断原流程，rc 与放行语义零变化）。
  # Why:  取证 sess_8904 判例：254 条 FAILOPEN 全部为「delivery-summary.md 缺失」成对重复
  #       (每跑一次 check-complete 记一对)，单任务 8-44 条纯记账噪声——重复记账不改判定
  #       只涨日志，且把「可选交付物被门当必填」的脱节信号淹没在重复里。去重消除噪声；
  #       存量计数提示让脱节浮出水面（产出交付物，或在门判定/计划中声明可选）。
  # 边界:  历史存量（≥3 条同因）首次再触发即见升级提示；新账本首条照记（保留首因审计）。
  local _dup=0 _pat
  if [ -f "$log" ]; then
    _pat="\"gate\":$(_waiver_json_quote "$gate"),\"kind\":$(_waiver_json_quote "$kind"),\"via\":$(_waiver_json_quote "$via")"
    _dup=$(grep -cF -- "$_pat" "$log" 2>/dev/null) || _dup=0
    if [ "${_dup:-0}" -ge 1 ]; then
      waiver_log_warn "既有同因豁免在案（gate=$gate via=${via:0:48}…，在案 $_dup 条，去重不重复记账）"
      if [ "${_dup:-0}" -ge 3 ]; then
        waiver_log_warn "同因豁免在案已达 ${_dup} 条（≥3 升级线）——门判定与事实脱节信号：要么产出该交付物，要么在门判定/计划中声明其为可选；请人工裁决，本门不再重复记账"
      fi
      return 0
    fi
  fi

  local at sid authorized base task_id line
  if ! at=$(date -u '+%Y-%m-%dT%H:%M:%SZ'); then
    waiver_log_warn "date 失败，记录跳过"
    return 0
  fi
  sid="${ZCODE_SESSION_ID:-${CLAUDE_SESSION_ID:-}}"
  authorized=$(_waiver_authorized "$plan_dir" "$via")
  base="${plan_dir%/}"
  [ -n "$base" ] || base="/"
  task_id="${base##*/}"

  line="{\"at\":$(_waiver_json_quote "$at"),\"gate\":$(_waiver_json_quote "$gate"),\"kind\":$(_waiver_json_quote "$kind"),\"via\":$(_waiver_json_quote "$via"),\"authorized\":$authorized,\"sid\":$(_waiver_json_quote "$sid"),\"task_id\":$(_waiver_json_quote "$task_id")}"
  if ! printf '%s\n' "$line" >> "$log"; then
    waiver_log_warn "写入账本失败：$log"
  fi
  return 0
}

# _waiver_summary_fallback <账本文件> — jq 缺失/解析失败时输出 TSV 行（at/gate/kind/via/authorized）
_waiver_summary_fallback() {
  local log="$1" line at gate kind via authorized
  [ -f "$log" ] || return 0
  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    at=$(_waiver_json_string "$line" at)
    gate=$(_waiver_json_string "$line" gate)
    kind=$(_waiver_json_string "$line" kind)
    via=$(_waiver_json_string "$line" via)
    if [[ $line =~ \"authorized\"[[:space:]]*:[[:space:]]*true ]]; then
      authorized=true
    else
      authorized=false
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$at" "$gate" "$kind" "$via" "$authorized"
  done < "$log"
}

# waiver_summary --plan-dir <dir> — 输出汇总行 + 逐条清单（C-1 文案原样）
waiver_summary() {
  local plan_dir="" key
  while [ $# -gt 0 ]; do
    key="$1"
    if [ $# -lt 2 ]; then
      waiver_log_warn "参数 $key 缺少取值，summary 跳过"
      return 0
    fi
    case "$key" in
      --plan-dir) plan_dir="$2" ;;
      *) waiver_log_warn "未知参数 $key，summary 跳过" ; return 0 ;;
    esac
    shift 2
  done
  if [ -z "$plan_dir" ] || [ ! -d "$plan_dir" ]; then
    waiver_log_warn "计划目录不存在，summary 跳过：$plan_dir"
    return 0
  fi

  local log="$plan_dir/gate-waivers.jsonl"
  if [ ! -f "$log" ]; then
    printf '[waiver] 豁免/降级/放行 共 0 项（未授权 0 项）\n'
    return 0
  fi

  local tmp
  if ! tmp=$(mktemp "${TMPDIR:-/tmp}/waiver-summary.XXXXXX"); then
    waiver_log_warn "mktemp 失败，summary 跳过"
    return 0
  fi
  if command -v jq >/dev/null 2>&1; then
    if ! jq -r 'select(type == "object") | [(.at // ""), (.gate // ""), (.kind // ""), (.via // ""), (.authorized // false)] | @tsv' "$log" > "$tmp" 2>/dev/null; then
      waiver_log_warn "jq 解析 $log 失败，改用文本回退"
      : > "$tmp"
      _waiver_summary_fallback "$log" >> "$tmp" || waiver_log_warn "文本回退失败"
    fi
  else
    waiver_log_warn "jq 不可用，summary 使用文本回退"
    _waiver_summary_fallback "$log" > "$tmp" || waiver_log_warn "文本回退失败"
  fi

  local -a rows=()
  local at="" gate="" kind="" via="" authorized="" total=0 unauth=0 row
  while IFS=$'\t' read -r at gate kind via authorized || [ -n "$at$gate" ]; do
    [ -n "$at$gate" ] || continue
    rows+=("$(printf '%s\t%s\t%s\t%s\t%s' "$at" "$gate" "$kind" "$via" "$authorized")")
    total=$((total + 1))
    if [ "$authorized" != "true" ]; then
      unauth=$((unauth + 1))
    fi
  done < "$tmp"
  if ! rm -f "$tmp"; then
    waiver_log_warn "临时文件清理失败：$tmp"
  fi

  printf '[waiver] 豁免/降级/放行 共 %d 项（未授权 %d 项）\n' "$total" "$unauth"
  if [ ${#rows[@]} -gt 0 ]; then
    for row in "${rows[@]}"; do
      IFS=$'\t' read -r at gate kind via authorized <<< "$row"
      printf '[waiver] %s %s %s via=%s authorized=%s\n' "$at" "$gate" "$kind" "$via" "$authorized"
    done
  fi
  return 0
}

waiver_log_main() {
  local subcommand="${1:-}"
  if [ $# -gt 0 ]; then
    shift
  fi
  case "$subcommand" in
    record) waiver_record "$@" ;;
    summary) waiver_summary "$@" ;;
    *) waiver_log_warn "未知子命令 '$subcommand'（可用 record / summary）" ;;
  esac
  return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  if ! waiver_log_main "$@"; then
    waiver_log_warn "CLI 执行异常，按契约 rc=0"
  fi
  exit 0
fi
