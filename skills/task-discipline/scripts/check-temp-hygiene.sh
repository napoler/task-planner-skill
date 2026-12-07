#!/usr/bin/env bash
# check-temp-hygiene.sh — 临时文件卫生门（task-temp-hygiene-memory-boundary-20261201）
# What:  检查 1) git 提交污染面（仓库内 tmp/ 外的临时后缀文件）；
#        检查 2) 固化载体面（计划文档把“固化/交付/落盘/deliverable”落点写到 tmp//tmp/trash/）。
# Why:   用户 2026-12-01 显式要求“临时文件全部丢入临时目录执行”且“固化到文件却固化到临时目录=严重缺陷”，
#        需机器门阻断污染与伪固化；规则载体见 task-discipline Rule 100.7-100.9。
# Usage: check-temp-hygiene.sh <plan-dir>
# Env:   TEMP_HYGIENE_ENFORCE=enforce|warn|off (default enforce)
# Rc:    0=PASS/SKIP/warn-降级, 1=FAIL(enforce). 纯 bash+coreutils+git，无 python 依赖。
set -euo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

PLAN_DIR="${1:-}"
ENFORCE="${TEMP_HYGIENE_ENFORCE:-enforce}"
case "$ENFORCE" in enforce|warn|off) ;; *) ENFORCE="enforce" ;; esac

if [ "$ENFORCE" = "off" ]; then
  printf '[temp-hygiene] SKIP (TEMP_HYGIENE_ENFORCE=off)\n'
  exit 0
fi

if [ -z "$PLAN_DIR" ]; then
  printf '[temp-hygiene] FAIL usage: check-temp-hygiene.sh <plan-dir>\n' >&2
  exit 1
fi

# 解析 plan-dir（允许相对路径）；不存在时 fail-open SKIP（计划尚未创建/夹具场景不阻断）
if [ -d "$PLAN_DIR" ]; then
  PLAN_DIR="$(cd "$PLAN_DIR" && pwd -P)"
else
  printf '[temp-hygiene] SKIP plan-dir-not-found: %s\n' "$PLAN_DIR"
  exit 0
fi

# 临时模式（basename 匹配）
is_temp_basename() {
  local b="$1"
  case "$b" in
    *.tmp|*.tmp.*|*~|*.swp|*.swo|.DS_Store|.#*|._*) return 0 ;;
  esac
  return 1
}

# 路径是否在仓库根 tmp/ 下（只认 repo-root 相对路径 tmp/ 前缀；不匹配 src/tmp/ 等任意层级）
is_under_tmp() {
  local p="$1"
  case "$p" in
    tmp/*|tmp) return 0 ;;
  esac
  return 1
}

failures=()
fail_count=0
add_fail() {
  local msg="$1"
  if [ "$fail_count" -lt 10 ]; then
    failures+=("$msg")
  fi
  fail_count=$((fail_count + 1))
}

# ── 检查 1：提交污染面 ──────────────────────────────────────────────────────
# 定位 plan 所属 git 仓；不在 git 仓则 SKIP 此检查（fail-open，不误伤非仓场景）
# 语义：只拦“会被提交的临时文件”——
#   - git ls-files（已跟踪）命中临时模式 → FAIL（已入索引/版本控制，风险）
#   - git diff --cached --name-only（已 staged）命中临时模式 → FAIL
# ignored 未跟踪临时文件=不会进提交，PASS 合理（.gitignore 已兜底）；不扫 status -uall 未跟踪项。
REPO=""
if git -C "$PLAN_DIR" rev-parse --show-toplevel >/dev/null 2>&1; then
  REPO="$(git -C "$PLAN_DIR" rev-parse --show-toplevel 2>/dev/null || true)"
fi

check_pollution_path() {
  local cp="$1"
  [ -n "$cp" ] || return 0
  while [ "${cp#./}" != "$cp" ]; do cp="${cp#./}"; done
  is_under_tmp "$cp" && return 0
  local base
  base="$(basename -- "$cp")"
  if is_temp_basename "$base"; then
    add_fail "pollution: $cp"
  fi
}

if [ -n "$REPO" ]; then
  # 已跟踪文件
  while IFS= read -r -d '' cp; do
    check_pollution_path "$cp"
  done < <(git -C "$REPO" ls-files -z 2>/dev/null || true)
  # 已 staged（含新增暂存）文件
  while IFS= read -r -d '' cp; do
    check_pollution_path "$cp"
  done < <(git -C "$REPO" diff --cached --name-only -z 2>/dev/null || true)
fi

# ── 检查 2：固化载体面 ──────────────────────────────────────────────────────
# 扫描 plan 文档中的“固化/交付/落盘/deliverable”行，若落点指向 tmp//tmp/trash/ 且无豁免标记则 FAIL。
# 取舍：所有 Markdown 表格行（^[[:space:]]*|）一律不作为固化违规——表格多为目标/VC/规范/示例摘要，误报面大；
# 仅正文陈述句（非表格行）触发，真实“固化到 tmp/...”仍 FAIL。自指/豁免标记额外保护。
check_doc_file() {
  local f="$1"
  [ -f "$f" ] || return 0
  local lineno=0
  local line
  while IFS= read -r line || [ -n "$line" ]; do
    lineno=$((lineno + 1))
    # a) 固化/交付/落盘/deliverable（大小写不敏感，避免 Deliverable: 漏报）
    printf '%s' "$line" | grep -iqE '固化|交付产物|交付物|落盘|deliverable' || continue
    # b) tmp//tmp/trash/ 落点
    printf '%s' "$line" | grep -qE '(^|[^A-Za-z0-9_./-])(\./)?tmp/|/tmp/|(^|[^A-Za-z0-9_./-])trash/' || continue
    # c) 豁免标记
    printf '%s' "$line" | grep -qF '[fixture]' && continue
    printf '%s' "$line" | grep -qF '[test]' && continue
    printf '%s' "$line" | grep -qF '[tmp-ok]' && continue
    # d) 所有表格行豁免：表格是摘要/判据/示例，误报面大；只检查正文陈述句
    printf '%s' "$line" | grep -qE '^[[:space:]]*\|' && continue
    # e) 禁止性条文/工具自指豁免
    printf '%s' "$line" | grep -qE '禁止|不得|不允许|不要|只允许' && continue
    printf '%s' "$line" | grep -qE 'temp-hygiene|check-temp-hygiene' && continue
    add_fail "carrier: ${f}:${lineno}: $(printf '%s' "$line" | head -c 160)"
  done < "$f"
}

check_doc_file "$PLAN_DIR/task_plan.md"
check_doc_file "$PLAN_DIR/verification.md"
check_doc_file "$PLAN_DIR/progress.md"
check_doc_file "$PLAN_DIR/findings.md"

# ── 输出 ────────────────────────────────────────────────────────────────────
if [ "$fail_count" -gt 0 ]; then
  if [ "$ENFORCE" = "warn" ]; then
    printf '[temp-hygiene] FAIL (warn-downgraded, count=%s)\n' "$fail_count"
    i=""
    for i in "${failures[@]+"${failures[@]}"}"; do
      printf '[temp-hygiene]   - %s\n' "$i"
    done
    if [ "$fail_count" -gt 10 ]; then
      printf '[temp-hygiene]   ... and %s more\n' "$((fail_count - 10))"
    fi
    exit 0
  fi
  printf '[temp-hygiene] FAIL (count=%s)\n' "$fail_count"
  i=""
  for i in "${failures[@]+"${failures[@]}"}"; do
    printf '[temp-hygiene]   - %s\n' "$i"
  done
  if [ "$fail_count" -gt 10 ]; then
    printf '[temp-hygiene]   ... and %s more\n' "$((fail_count - 10))"
  fi
  exit 1
fi

printf '[temp-hygiene] PASS\n'
exit 0
