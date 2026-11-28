#!/usr/bin/env bash
# lib/detect-tools.sh — Detect installed agent tools and their skill locations
#
# Source this file; it populates:
#   TOOLS_DETECTED       — array of detected tool names
#   TOOL_STUB_ROOT_<X>   — stub directory for tool X
#   TOOL_HOOK_STYLE_<X>  — hook config style (claude-zhjson / zcode-yaml / ...)
#
# Returns exit 0 always (silent tools → silent skip).

set -u

# Canonical location assumption
: "${HOME:?HOME must be set}"

# Tool detection matrix: name | stub dir | hook style | probe path
TOOL_PROBES=(
  "claude-code|$HOME/.claude/skills/task-planner|claude-settings|$HOME/.claude"
  "zcode|$HOME/.zcode/skills/task-planner|zcode-frontmatter|$HOME/.zcode"
  # opencode 物理路径=~/.config/opencode；~/.opencode 为其 symlink 兼容入口
  # （2026-10-05 task-v131 审计 L-5 修正：原行为=探测/记录均用 ~/.opencode symlink 路径，
  #   symlink 缺失时探测误判工具未部署；改为物理路径后探测更稳健）
  "opencode|$HOME/.config/opencode/skills/task-planner|opencode-frontmatter|$HOME/.config/opencode"
  "cursor|$HOME/.cursor/skills/task-planner|cursor-frontmatter|$HOME/.cursor"
  "continue|$HOME/.continue/skills/task-planner|continue-frontmatter|$HOME/.continue"
  # [2026-11-29 task-skill-compliance-fix-20261129] ~/.agents/skills 纳入受管部署（审计 AUD-A-6/C-3：
  #   原默认链排除该根，长期停留旧态且 verify 不遍历）。hook 形态与 cursor/continue 同族（SKILL frontmatter）。
  "agents|$HOME/.agents/skills/task-planner|agents-frontmatter|$HOME/.agents"
)

TOOLS_DETECTED=()
declare -gA TOOL_STUB_ROOT
declare -gA TOOL_HOOK_STYLE
# [2026-11-25 task-skill-deploy-fix] B1: 暴露工具根目录。What: 新增 TOOL_ROOT 映射。Why: install-companion.sh
#   需遍历 TOOLS_DETECTED 对每个 TOOL_ROOT[$tool] 执行同步，而非只认单目标。
declare -gA TOOL_ROOT

detect_tools() {
  for probe in "${TOOL_PROBES[@]}"; do
    IFS='|' read -r name stub_dir hook_style probe_path <<< "$probe"
    if [ -d "$probe_path" ]; then
      TOOLS_DETECTED+=("$name")
      TOOL_STUB_ROOT[$name]="$stub_dir"
      TOOL_HOOK_STYLE[$name]="$hook_style"
      # [2026-11-25 task-skill-deploy-fix] B1: 记录探测到的工具根目录
      TOOL_ROOT[$name]="$probe_path"
    fi
  done
}

# Run detection on source
detect_tools
