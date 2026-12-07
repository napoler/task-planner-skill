#!/usr/bin/env bash
# check-lean-refine.sh — Rule 124「收尾降复杂度精简」运行期可见性门
#
# What: 在 check-complete.sh 终验链中判定：本计划是否该做 lean-refine、是否有报告或 SKIP 登记。
# Why:  Rule 124 文本/planctl 收尾表/模板都在位，但若无运行期消费点，端点可完全不执行（用户判例：
#       「规则写了，是否真正激活？」）。本门不替代 lean-refine 技能，只保证「该做的没做」可见。
# 判定（按序）:
#   SKIP-NOT-APPLICABLE: mini/L0 档，或计划范围无代码类文件（纯文档/规则/配置声明）
#   PASS: <plan-dir>/lean-refine-report.md 存在
#   PASS-SKIP: 计划账本/进度存在显式 SKIP 登记（lean-refine ... SKIP:<理由>）
#   MISSING: 适用但无报告且无 SKIP
# 档位: 默认 warn（MISSING 仅警告，rc=0）；--enforce 时 MISSING rc=1。
# Usage: check-lean-refine.sh <plan-dir|task_plan.md> [--warn|--enforce]
# Exit: 0=PASS/SKIP/WARN；1=enforce 下 MISSING；2=输入错误
set -uo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

TARGET="${1:-}"
MODE="warn"
case "${2:-}" in
  ""|--warn) MODE="warn" ;;
  --enforce) MODE="enforce" ;;
  *) printf '[lean-refine-gate] ERROR 未知参数: %s（可用 --warn|--enforce）\n' "${2:-}" >&2; exit 2 ;;
esac
[ -n "$TARGET" ] || { printf '[lean-refine-gate] ERROR 用法: check-lean-refine.sh <plan-dir|task_plan.md> [--warn|--enforce]\n' >&2; exit 2; }

if [ -f "$TARGET" ]; then
  PLAN_DIR="$(cd "$(dirname "$TARGET")" && pwd)"
elif [ -d "$TARGET" ]; then
  PLAN_DIR="$(cd "$TARGET" && pwd)"
else
  printf '[lean-refine-gate] ERROR 目标不存在: %s\n' "$TARGET" >&2; exit 2
fi

REPORT="$PLAN_DIR/lean-refine-report.md"
STATE="$PLAN_DIR/plan-state.json"

# ── SKIP 判定与适用范围（JSON 解析失败 = fail-open SKIP，避免误伤存量计划） ──
DECISION="$(python3 - "$STATE" "$PLAN_DIR/progress.md" <<'PY'
import json, re, sys, os
state_path, progress_path = sys.argv[1], sys.argv[2]
try:
    d = json.load(open(state_path, encoding='utf-8'))
except Exception:
    print('SKIP|plan-state 不可解析（fail-open）')
    raise SystemExit(0)

tier = str(d.get('plan_tier') or '')
lane = str(d.get('execution_lane') or '')
if tier in ('mini', 'l0-lite', 'trivial') or lane in ('L0', 'L0-T', 'L0-E'):
    print('SKIP|mini/L0 档豁免')
    raise SystemExit(0)

# 适用面：计划范围或 files 段含代码类扩展（纯文档/规则计划不强制）
# [2026-12-02 gatefix] 原正则带 `$` 行尾锚：include 为逗号/空格拼接的多路径串时只有末项能命中，
#   导致「多文件代码计划」被误判为纯文档 SKIP。改为词边界匹配（逐项判断）。
code_ext = re.compile(r'\.(?:sh|py|ts|js|cjs|mjs|json|ya?ml|toml|go|rs|java|rb|php)\b')
sb = d.get('scope_boundary') or {}
include = sb.get('include') if isinstance(sb, dict) else []
include = include if isinstance(include, list) else []
blob = ' '.join(str(x) for x in include)
files = d.get('files') or []
fpaths = ' '.join(str(f.get('path', '')) for f in files if isinstance(f, dict))
if not (code_ext.search(blob) or code_ext.search(fpaths)):
    print('SKIP|范围无代码类文件（纯文档/规则声明）')
    raise SystemExit(0)

# SKIP 登记：actions/decisions 文本或 progress 文本含 lean-refine 且 SKIP
texts = []
for sec in ('actions', 'decisions'):
    for x in (d.get(sec) or []):
        if isinstance(x, dict):
            texts.append(str(x.get('text', '')))
            texts.append(str(x.get('decision', '')))
try:
    texts.append(open(progress_path, encoding='utf-8').read())
except Exception:
    pass
joined = '\n'.join(texts)
# [2026-12-02 gatefix] 原正则 `lean-refine … SKIP` 会把「测试结果里提到 SKIP」误判为已登记；
#   收紧为显式登记形态：`lean-refine SKIP:` / `[lean-refine] … SKIP`（冒号或方括号标记）。
if re.search(r'lean-refine[^\n]{0,40}SKIP\s*[:：]', joined, re.I) or re.search(r'\[lean-refine\][^\n]{0,40}SKIP\s*[:：]', joined, re.I):
    print('PASS-SKIP|存在显式 SKIP 登记')
    raise SystemExit(0)

if os.path.isfile(os.path.join(os.path.dirname(state_path), 'lean-refine-report.md')):
    print('PASS|报告存在')
else:
    print('MISSING|适用但无 lean-refine-report.md 且无 SKIP 登记')
PY
)" || DECISION="SKIP|解析器异常（fail-open）"

kind="${DECISION%%|*}"
detail="${DECISION#*|}"

case "$kind" in
  PASS) printf '[lean-refine-gate] PASS: %s (%s)\n' "$detail" "$PLAN_DIR" ;;
  PASS-SKIP) printf '[lean-refine-gate] PASS(skip): %s (%s)\n' "$detail" "$PLAN_DIR" ;;
  SKIP)
    printf '[lean-refine-gate] SKIPPED (not applicable): %s\n' "$detail"
    exit 0
    ;;
  MISSING)
    if [ "$MODE" = "enforce" ]; then
      printf '[lean-refine-gate] ✗ MISSING (Rule 124): %s — 执行 lean-refine 产出报告，或登记 lean-refine SKIP:<理由>；或在计划账本补 [lean-refine] 行\n' "$detail" >&2
      exit 1
    fi
    printf '[lean-refine-gate] ⚠ MISSING (Rule 124, warn): %s — 建议执行 lean-refine 或登记 SKIP；设 TASK_PLANNER_LEAN_REFINE_ENFORCE=enforce 升级阻断\n' "$detail" >&2
    exit 0
    ;;
  *)
    printf '[lean-refine-gate] SKIPPED (unknown decision, fail-open): %s\n' "$DECISION"
    exit 0
    ;;
esac
