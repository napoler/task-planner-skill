#!/usr/bin/env bash
# regen-frontmatter-stub.sh — 为 frontmatter-hook 平台（opencode/cursor/continue）在部署位重生成 per-tool SKILL.md
#
# [2026-11-29 task-deploy-hooks-symlink-fix-20261129]
# What: 复用 lib/install-stub.sh 的 generate_stub_skill_md（单一事实源），把部署位 SKILL.md 重写为
#       带 `hooks:` frontmatter 的平台专属版本。
# Why: F5 全量拷贝会把 canonical 无 hooks 版 SKILL.md 带进这些平台，verify.sh 因
#      "missing hooks: block in full-copy deploy" 判 FAIL（长期欠账）。部署链与 install.sh 必须同一口径。
# 用法: TASK_PLANNER_ROOT=<canonical skill dir> regen-frontmatter-stub.sh <tool> <stub_dir>
# 退出码: 0 成功 / 2 参数或环境错误 / 1 生成失败
set -euo pipefail

tool="${1:-}"; stub="${2:-}"
case "$tool" in opencode|cursor|continue) ;; *) echo "[regen-stub] 不支持的工具: ${tool:-<空>}" >&2; exit 2 ;; esac
[ -n "$stub" ] && [ -d "$stub" ] || { echo "[regen-stub] stub_dir 非法: ${stub:-<空>}" >&2; exit 2; }
: "${TASK_PLANNER_ROOT:?TASK_PLANNER_ROOT must be set}"
[ -f "$TASK_PLANNER_ROOT/lib/install-stub.sh" ] || { echo "[regen-stub] 缺 install-stub.sh: $TASK_PLANNER_ROOT" >&2; exit 2; }

# 子 shell source：隔离 install-stub.sh 的变量/函数，避免污染调用方环境
bash -c '
  set -euo pipefail
  export TASK_PLANNER_ROOT="$1"
  . "$TASK_PLANNER_ROOT/lib/install-stub.sh"
  # 走完整 per-tool 安装：rsync(排除 SKILL.md) + 生成 per-tool SKILL.md + 硬编码路径改写 + chmod。
  # 只生成 SKILL.md 会留下「canonical 硬编码路径」并被 verify 的 thin-shell 分支判 FAIL（3 类脚本）。
  install_stub_for_tool "$2" "$3" "$2-frontmatter"
' _ "$TASK_PLANNER_ROOT" "$tool" "$stub"

grep -q '^hooks:' "$stub/SKILL.md" || { echo "[regen-stub] 生成后仍缺 hooks: $stub/SKILL.md" >&2; exit 1; }
echo "[regen-stub] $tool → $stub/SKILL.md (hooks ok)"
