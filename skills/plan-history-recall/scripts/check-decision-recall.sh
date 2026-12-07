#!/usr/bin/env bash
# check-decision-recall.sh — 历史裁决召回与否定锚硬阻断门（DECISION-RECALL）
# What:  扫描 <plan-dir>/findings.md 中 [correct:<id>] / [option-set:<id>] 事件；每个事件必须
#        配有 [decision-recall:<id>] 卡，且卡内 uslogs= 声明与项目实际 uslog 数一致、逐字
#        锚可从 source 文件 grep -F 命中、否定裁决存在时必须含 NEGATIVE 锚、候选不得命中
#        否定锚（verdict=ILLEGAL 的候选不得被 verdict 选中）、active forbidden 必须声明已检。
# Why:   事故形态=肯定面被召回而另一份计划 uslog 里的否定面丢失，已否方案被当作正确候选
#        呈给用户（Rule 32.2 只有文本禁令 + selftest 静态断言，无行为门）；本门把「召回
#        范围 + 否定锚 + 候选兼容性」变成机械检查点，纯 bash 无 Python 依赖。
# Usage: bash check-decision-recall.sh <plan-dir>
# Exit:  0=PASS（含零事件计划） / 1=FAIL（缺卡/召回不全/否锚复发/锚造假） / 2=输入或环境错误
# Reference: Rule 32.2/32.5（task-discipline）、80.8/80.12、122.1/122.2（task-planner）
set -euo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

usage() { printf 'Usage: check-decision-recall.sh <plan-dir>\n' >&2; }
if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then usage; exit 0; fi
if [ $# -lt 1 ] || [ -z "${1:-}" ]; then
  printf '[DECISION-RECALL] ERROR: missing <plan-dir>\n' >&2; usage; exit 2
fi
PLAN_DIR="$1"
if [ ! -d "$PLAN_DIR" ]; then
  printf '[DECISION-RECALL] ERROR: plan-dir is not a directory: %s\n' "$PLAN_DIR" >&2; exit 2
fi
FINDINGS="$PLAN_DIR/findings.md"
if [ ! -f "$FINDINGS" ]; then
  printf '[DECISION-RECALL] ERROR: findings.md not found (fail-loud): %s\n' "$FINDINGS" >&2; exit 2
fi

# 项目根：plan-dir 位于 <root>/plans/<task> 时取 <root>；否则取 plan-dir 父目录
PD="$(cd "$PLAN_DIR" && pwd)"
if [ "$(basename "$(dirname "$PD")")" = "plans" ]; then
  PROJECT_ROOT="$(cd "$(dirname "$PD")/.." && pwd)"
else
  PROJECT_ROOT="$(dirname "$PD")"
fi

TMP_LIST="$(mktemp)"
trap 'rm -f "$TMP_LIST"' EXIT
if [ -f "$PLAN_DIR/user-session-log.md" ]; then
  printf '%s\n' "$PLAN_DIR/user-session-log.md" >> "$TMP_LIST"
fi
if [ -d "$PROJECT_ROOT/plans" ]; then
  find "$PROJECT_ROOT/plans" -mindepth 2 -maxdepth 2 -type f -name user-session-log.md >> "$TMP_LIST" 2>/dev/null || true
fi
sort -u "$TMP_LIST" -o "$TMP_LIST"
USLOG_COUNT="$(wc -l < "$TMP_LIST" | tr -d '[:space:]')"

# 事件 id（去重保序）
EVENT_IDS=()
while IFS= read -r _id; do
  [ -n "$_id" ] || continue
  _seen=0
  for _e in ${EVENT_IDS[@]+"${EVENT_IDS[@]}"}; do
    [ "$_e" = "$_id" ] && { _seen=1; break; }
  done
  [ "$_seen" -eq 1 ] || EVENT_IDS+=("$_id")
done < <(grep -oE '\[(correct|option-set):[A-Za-z0-9_-]+\]' "$FINDINGS" 2>/dev/null \
         | sed -E 's/^\[(correct|option-set)://; s/\]$//' || true)

if [ "${#EVENT_IDS[@]}" -eq 0 ]; then
  printf '[DECISION-RECALL] zero-event PASS events=0 paired=0\n'
  exit 0
fi

# 与 decision-recall.py NEG_PATTERNS 同源（selftest T11 做集合对账，禁单边漂移）
NEG_RE='不要|不许|禁止|不允许|别再|完全错误|严重错误|严重的错误|这是错误|毫无意义|恶意|投毒|否决|撤回|作废|取消|改成|换掉|惰性|推倒|去掉|删掉|反对|不采用|不要用|恶意引导|不合理|非常差|不符合|重大缺陷|乱七八糟|都是错'
HAS_NEG=0
while IFS= read -r _u; do
  [ -n "$_u" ] || continue
  if grep -qE "$NEG_RE" "$_u" 2>/dev/null; then HAS_NEG=1; break; fi
done < "$TMP_LIST"
FORBIDDEN_ACTIVE=0
if [ -f "$PROJECT_ROOT/authority/auth-forbidden.jsonl" ] \
   && grep -q '"status"[[:space:]]*:[[:space:]]*"active"' "$PROJECT_ROOT/authority/auth-forbidden.jsonl" 2>/dev/null; then
  FORBIDDEN_ACTIVE=1
fi

FAILS=0
PAIRED=0
for cid in "${EVENT_IDS[@]}"; do
  block="$(awk -v id="$cid" '
    BEGIN{inblk=0}
    {
      if ($0 ~ /^[[:space:]]*\|/) next
      if (inblk==0) { if ($0 ~ "\\[decision-recall:" id "\\]") { inblk=1; print; next } }
      else {
        if ($0 ~ /^[[:space:]]*- \[(correct|option-set|decision-recall):/) exit
        if ($0 ~ /^#{1,3} /) exit
        print
      }
    }' "$FINDINGS")"
  if [ -z "$block" ]; then
    printf '[DECISION-RECALL] FAIL id=%s reason=missing-recall-card\n' "$cid"
    FAILS=$((FAILS + 1)); continue
  fi
  PAIRED=$((PAIRED + 1))
  reasons=""
  NEG_TERMS=()

  # ① 召回范围至少覆盖项目全部 uslog（允许写卡后新增，禁少扫；至少跨当前 + 另一计划）
  declared="$(printf '%s\n' "$block" | sed -nE 's/.*uslogs=([0-9]+).*/\1/p' | head -n 1)"
  if [ -z "$declared" ] || [ "$declared" -lt 2 ] || [ "$declared" -lt "$USLOG_COUNT" ]; then
    reasons="${reasons}${reasons:+,}uslog-manifest-under-scanned(declared=${declared:-none},actual=${USLOG_COUNT})"
  fi

  # ② 任一项目 uslog 有否定裁决（跨计划也算）就必须有 NEGATIVE 锚
  neg_count="$(printf '%s\n' "$block" | grep -c '^[[:space:]]*- anchor@NEGATIVE' || true)"
  neg_count="$(printf '%s' "$neg_count" | tr -d '[:space:]')"
  if [ "$HAS_NEG" -eq 1 ] && [ "${neg_count:-0}" -eq 0 ]; then
    reasons="${reasons}${reasons:+,}missing-negative-anchor"
  fi

  # ③ 锚逐字校验 + 否定锚必须给 terms（terms 必须逐字出自 quote，供候选独立命中比对）
  while IFS= read -r aline; do
    [ -n "$aline" ] || continue
    src="$(printf '%s\n' "$aline" | sed -nE 's/.*source=([^ |]+).*/\1/p' | head -n 1)"
    quote="$(printf '%s\n' "$aline" | sed -nE 's/.*quote=([^|]*).*/\1/p' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
    if [ -z "$src" ] || [ -z "$quote" ]; then
      reasons="${reasons}${reasons:+,}anchor-incomplete"; continue
    fi
    src_file="${src%%#*}"
    case "$src_file" in /*) ;; *) src_file="$PROJECT_ROOT/$src_file" ;; esac
    # 根外/派生视图不得作为来源（Rule 122.1）
    case "$src_file" in
      "$PROJECT_ROOT"/*) ;;
      "$PLAN_DIR"/*) ;;
      *) reasons="${reasons}${reasons:+,}anchor-source-outside-root:${src}" ;;
    esac
    case "$src_file" in
      */findings.md|*/task_plan.md|*/verification.md) reasons="${reasons}${reasons:+,}anchor-source-derived:${src}" ;;
    esac
    if [ ! -f "$src_file" ]; then
      reasons="${reasons}${reasons:+,}anchor-source-missing:${src}"
      continue
    fi
    # 归一化 `> ` 前缀与换行，使多行 uslog 引用块与卡片单行 quote 可比
    src_norm="$(sed -E 's/^[[:space:]]*>[[:space:]]?//' "$src_file" | tr '\n' ' ' | tr -s '[:space:]' ' ')"
    q_norm="$(printf '%s' "$quote" | tr -s '[:space:]' ' ')"
    if [ "${#q_norm}" -lt 6 ]; then
      reasons="${reasons}${reasons:+,}anchor-quote-too-short:${src}"
    elif ! printf '%s' "$src_norm" | grep -Fq -- "$q_norm"; then
      reasons="${reasons}${reasons:+,}anchor-quote-not-verbatim:${src}"
    fi
    if printf '%s\n' "$aline" | grep -q 'anchor@NEGATIVE'; then
      terms="$(printf '%s\n' "$aline" | sed -nE 's/.*terms=([^|]*).*/\1/p' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
      if [ -z "$terms" ]; then
        reasons="${reasons}${reasons:+,}negative-anchor-missing-terms:${src}"
      else
        IFS=',' read -ra _ts <<< "$terms"
        for _t in "${_ts[@]}"; do
          _t="$(printf '%s' "$_t" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
          [ -n "$_t" ] || continue
          if ! printf '%s' "$q_norm" | grep -Fq -- "$_t"; then
            reasons="${reasons}${reasons:+,}term-not-in-quote:${_t}"
          else
            NEG_TERMS+=("$_t")
          fi
        done
      fi
    fi
  done < <(printf '%s\n' "$block" | grep '^[[:space:]]*- anchor@' || true)

  # ④ 候选项必须声明兼容性；verdict=ILLEGAL 的候选不得被选中（堵「错误主动引导复发」）
  verdict_line="$(printf '%s\n' "$block" | grep '^[[:space:]]*- verdict:' | head -n 1 || true)"
  [ -n "$verdict_line" ] || reasons="${reasons}${reasons:+,}missing-verdict"
  illegal_names=""
  while IFS= read -r cline; do
    [ -n "$cline" ] || continue
    name="$(printf '%s\n' "$cline" | sed -nE 's/^[[:space:]]*- candidate:([^|]*).*/\1/p' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
    if ! printf '%s\n' "$cline" | grep -q 'compatibility='; then
      reasons="${reasons}${reasons:+,}missing-compatibility"
    fi
    # 简单任务不扩大：改动面必须带度量（数字），复用 Rule 132 同口径
    metric="$(printf '%s\n' "$cline" | sed -nE 's/.*改动面=([^|]*).*/\1/p' | head -n 1)"
    if [ -z "$metric" ] || ! printf '%s' "$metric" | grep -qE '[0-9]'; then
      reasons="${reasons}${reasons:+,}missing-change-metric"
    fi
    is_bad=0
    if printf '%s\n' "$cline" | grep -qi 'verdict=illegal'; then is_bad=1; fi
    # 独立命中比对：候选文本含任一已核否定锚 terms 即视作否锚复发，自报 LEGAL 无效
    for _t in ${NEG_TERMS[@]+"${NEG_TERMS[@]}"}; do
      if printf '%s\n' "$cline" | grep -Fq -- "$_t"; then
        is_bad=1
        if ! printf '%s\n' "$cline" | grep -qi 'verdict=illegal'; then
          reasons="${reasons}${reasons:+,}candidate-neg-hit-not-illegal:${name}:${_t}"
        fi
        break
      fi
    done
    if [ "$is_bad" -eq 1 ] && ! printf '%s' "${illegal_names}|" | grep -Fq -- "${name}|"; then
      illegal_names="${illegal_names}${illegal_names:+|}${name}"
    fi
  done < <(printf '%s\n' "$block" | grep '^[[:space:]]*- candidate:' || true)
  # verdict 必须点名具体候选（禁只写「选候选N」让名称匹配落空）
  named=0
  IFS='|' read -ra _all_names <<< "${illegal_names}|$(printf '%s\n' "$block" | sed -nE 's/^[[:space:]]*- candidate:([^|]*).*/\1/p' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' | tr '\n' '|')"
  for _n in "${_all_names[@]}"; do
    [ -n "$_n" ] || continue
    if printf '%s\n' "$verdict_line" | grep -Fq -- "$_n"; then named=1; break; fi
  done
  if [ -n "$verdict_line" ] && [ "$named" -eq 0 ]; then
    reasons="${reasons}${reasons:+,}verdict-without-candidate-name"
  fi
  if [ -n "$illegal_names" ] && [ -n "$verdict_line" ]; then
    IFS='|' read -ra _bad <<< "$illegal_names"
    for _n in "${_bad[@]}"; do
      [ -n "$_n" ] || continue
      if printf '%s\n' "$verdict_line" | grep -Fq -- "$_n"; then
        reasons="${reasons}${reasons:+,}verdict-selects-illegal:${_n}"
      fi
    done
  fi

  # ⑤ active forbidden 分片必须声明已检
  if [ "$FORBIDDEN_ACTIVE" -eq 1 ] && ! printf '%s\n' "$block" | grep -q 'authority=checked'; then
    reasons="${reasons}${reasons:+,}forbidden-not-checked"
  fi

  if [ -z "$reasons" ]; then
    printf '[DECISION-RECALL] OK id=%s uslogs=%s neg_anchors=%s\n' "$cid" "$USLOG_COUNT" "$neg_count"
  else
    printf '[DECISION-RECALL] FAIL id=%s reasons=%s\n' "$cid" "$reasons"
    FAILS=$((FAILS + 1))
  fi
done

if [ "$FAILS" -gt 0 ]; then
  printf '[DECISION-RECALL] RESULT FAIL events=%s paired=%s fails=%s\n' "${#EVENT_IDS[@]}" "$PAIRED" "$FAILS"
  exit 1
fi
printf '[DECISION-RECALL] RESULT PASS events=%s paired=%s\n' "${#EVENT_IDS[@]}" "$PAIRED"
exit 0
