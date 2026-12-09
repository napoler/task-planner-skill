#!/usr/bin/env bash
# audit-context-bloat.sh — 会话调研预算事后审计 (Rule 131 双阈值, task-research-budget-gate-20261205 S5)
# What: 逐行读 model-io JSONL 的 response.toolCalls[]，统计 scan(Grep/Glob/WebSearch/WebFetch)、
#       非白名单 Read、Agent 派发；另数 artifacts/<sid>/tool-result-*.json 中 >16KB 的大输出。
#       scan>=3 或 非白名单 Read>=10 → WARN，否则 OK；--json 追加一行机器对账 JSON。
# Why:  Rule 126 只有原则没有机器证据；判例 sess_2dddfbb0 主进程连续 scan 把 6.4MB 上下文直灌大模型。
#       本脚本是事后观察门（恒 warn 不阻断），为复盘提供可机读证据，与 hook 硬阻断门互补。
# Usage: audit-context-bloat.sh <session-id> [--json]
#   model-io: env TASK_PLANNER_MODEL_IO 显式路径，或 TASK_PLANNER_CLI_ROOT/rollout/model-io-<sid>.jsonl
#   大输出:   $TASK_PLANNER_CLI_ROOT/artifacts/<sid>/tool-result-*.json (size>16384 字节)
#   两者均无默认宿主路径；缺失即 SKIPPED（不静默扫错目录）。
# fail-open: model-io 不可得 / jq 缺失 → stdout [ctx-audit] SKIPPED 一行 + exit 0；
#            sid 含 subagent 时统计照跑，人读行加注 (subagent session)。
# 退出码: 0=审计完成|SKIPPED|WARN|OK；2=入参错误(缺 sid/多余参数/未知选项)。
# [2026-12-05 task-research-budget-gate-20261205 S5] 新建：按派发契约实现事实统计；纯 bash + jq；
#   白名单/阈值均为本脚本内开放常量，不写死特定项目内容（通用性升级要求）。
set -euo pipefail

USAGE='Usage: audit-context-bloat.sh <session-id> [--json]'

if (( $# == 0 )); then
  printf '[ctx-audit] 入参错误: 缺 session-id\n%s\n' "$USAGE" >&2
  exit 2
fi
sid=$1
shift
if [[ -z "$sid" ]]; then
  printf '[ctx-audit] 入参错误: session-id 为空\n%s\n' "$USAGE" >&2
  exit 2
fi
json=0
while (( $# > 0 )); do
  case $1 in
    --json) json=1 ;;
    *) printf '[ctx-audit] 入参错误: 未知参数 %s\n%s\n' "$1" "$USAGE" >&2; exit 2 ;;
  esac
  shift
done

if ! command -v jq >/dev/null 2>&1; then
  printf '[ctx-audit] SKIPPED jq 不可得(无法解析 model-io)\n'
  exit 0
fi

# 显式 env 路径优先；无默认宿主目录，缺失则 SKIPPED。
model_io="${TASK_PLANNER_MODEL_IO:-}"
if [[ -z "$model_io" && -n "${TASK_PLANNER_CLI_ROOT:-}" ]]; then
  model_io="$TASK_PLANNER_CLI_ROOT/rollout/model-io-${sid}.jsonl"
fi
if [[ -z "$model_io" ]]; then
  printf '[ctx-audit] SKIPPED model-io 未提供(TASK_PLANNER_MODEL_IO/TASK_PLANNER_CLI_ROOT)\n'
  exit 0
fi
if [[ ! -f "$model_io" ]]; then
  printf '[ctx-audit] SKIPPED model-io 不可得(轮转/无会话)\n'
  exit 0
fi

# jq 程序：每个 toolCall 一行统计结果（scan \t read \t agent）。
# 路径宽口径 .input.file_path // .input.path // ""；抽不到路径按非白名单计。
# 白名单 = 计划罗盘基名 + 约定目录片段；目录片段用 contains 精确字面匹配，避免正则转义歧义。
JQ_STATS='
  def allow_path:
    (.input | if type == "object" then . else {} end) as $in
    | ($in.file_path // $in.path // "") as $p
    | ($p | split("/") | last) as $base
    | (["task_plan.md", "findings.md", "progress.md", "verification.md",
        "knowledge-brief.md", "user-session-log.md", "plan-state.json",
        "notepad-learnings.md"] | index($base) != null)
      or ($p | contains("/subagent-state/") or contains("/plans/")
               or contains("/.zcode/") or contains("/.research-budget-side/"));
  [.response.toolCalls[]?] as $calls
  | ([$calls[] | select(.name == "Grep" or .name == "Glob"
                         or .name == "WebSearch" or .name == "WebFetch")] | length) as $scan
  | ([$calls[] | select(.name == "Read" and (allow_path | not))] | length) as $nread
  | ([$calls[] | select(.name == "Agent")] | length) as $agent
  | [$scan, $nread, $agent] | @tsv
'

scan=0
nread=0
agent=0
bad=0
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ -z "$line" ]]; then
    continue
  fi
  # 单行坏 JSON 不致命：跳过并计数，末尾汇报（不静默吞错）。
  if ! row=$(printf '%s\n' "$line" | jq -r "$JQ_STATS" 2>/dev/null); then
    bad=$((bad + 1))
    continue
  fi
  IFS=$'\t' read -r s r a <<< "$row"
  scan=$((scan + s))
  nread=$((nread + r))
  agent=$((agent + a))
done < "$model_io"
if (( bad > 0 )); then
  printf '[ctx-audit] SKIPPED model-io 有 %d 行非 JSON(未计入统计)\n' "$bad"
fi

# 大输出：artifacts/<sid>/ 下 tool-result-*.json 超过 16KB 的文件数；目录缺失=0。
big=0
artifact_dir="${TASK_PLANNER_CLI_ROOT:+$TASK_PLANNER_CLI_ROOT/artifacts/$sid}"
[[ -n "$artifact_dir" ]] || printf '[ctx-audit] SKIPPED 大输出(未设 TASK_PLANNER_CLI_ROOT)\n'
shopt -s nullglob
for f in ${artifact_dir:+"$artifact_dir"/tool-result-*.json}; do
  if [[ -f "$f" ]]; then
    if size=$(stat -c %s "$f" 2>/dev/null); then
      if (( size > 16384 )); then
        big=$((big + 1))
      fi
    else
      printf '[ctx-audit] SKIPPED 大输出文件不可读: %s\n' "$f"
    fi
  fi
done
shopt -u nullglob

suffix=""
if [[ "$sid" == *subagent* ]]; then
  suffix=" (subagent session)"
fi
printf '[ctx-audit] scan 调用 %d 次 / 非白名单 Read %d 次 / Agent 派发 %d 次 / 大输出(>16KB)直灌 %d 个%s\n' \
  "$scan" "$nread" "$agent" "$big" "$suffix"
if (( scan >= 3 || nread >= 10 )); then
  verdict=WARN
  printf '[ctx-audit] WARN 调研未走子代理(Rule 131 双阈值,判例形态 sess_2dddfbb0)%s\n' "$suffix"
else
  verdict=OK
  printf '[ctx-audit] OK 调研预算内(≤3 scan/≤10 read)%s\n' "$suffix"
fi
if (( json == 1 )); then
  printf '{"scan":%d,"read":%d,"agent":%d,"big":%d,"verdict":"%s"}\n' \
    "$scan" "$nread" "$agent" "$big" "$verdict"
fi
exit 0
