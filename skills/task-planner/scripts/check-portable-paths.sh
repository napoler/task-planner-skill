#!/usr/bin/env bash
# check-portable-paths.sh — skill 文本宿主特化绝对路径门
# What: 扫描 skills/** 的 md/sh/py/ts/json/yaml，拒绝写死的宿主用户目录与
#       $HOME/.<host> 默认值；输出 file:line + 原文片段，rc=1 表示有违规。
# Why:  skill 内容安装到其它宿主（Claude/opencode/agents...）后，写死的宿主路径
#       不存在，子代理首动作与运行时默认值直接失效；这是可迁移性的硬约束。
# 豁免: 安装/迁移/架构文档中「描述宿主位本身」的行、注释、历史判例锚、mktemp 夹具、
#       /<skills-root> 与 ../<skill>/ 占位符、门自身模式串。
# 退出码: 0=无违规 / 1=有违规 / 2=环境或参数错误。门零写入，--dry-run 为兼容开关。
set -euo pipefail

usage() { printf 'usage: %s [--root DIR] [--dry-run]\n' "$0" >&2; exit 2; }
ROOT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="${2:-}"; shift 2 ;;
    --root=*) ROOT="${1#--root=}"; shift ;;
    --dry-run) shift ;;
    -h|--help) printf 'check-portable-paths.sh [--root DIR] [--dry-run]\n'; exit 0 ;;
    *) usage ;;
  esac
done

SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
[ -z "$ROOT" ] && ROOT="$(cd "$(dirname "$SELF")/../.." && pwd)"
[ -d "$ROOT" ] || { printf 'rc2: root missing: %s\n' "$ROOT" >&2; exit 2; }
for c in grep find sort; do
  command -v "$c" >/dev/null 2>&1 || { printf 'rc2: missing %s\n' "$c" >&2; exit 2; }
done
ROOT="$(cd "$ROOT" && pwd)"

P=(
  '/home/[A-Za-z0-9._-]+/'
  '/mnt/data/'
  '/Users/'
  '~/\.(zcode|claude|agents|config/opencode|cursor|continue)/'
  '\$HOME/\.(zcode|claude|agents|config/opencode|cursor|continue)/'
  '\$\{TASK_PLANNER_ROOT:-\$HOME/(\.zcode|dev)/'
)
RE="$(IFS='|'; printf '%s' "${P[*]}")"
C='^[[:space:]]*(#|<!--|//)'
H='判例|实测|原实现|旧|历史|legacy|deprecated'
F='\$TMP|\$TMPDIR|\$\{TMP|\$FIXTURE|\$\{FIXTURE|mktemp|worktree|\$T[0-9]+'
X='宿主|部署位|安装位|安装路径|安装源|迁移|探测|fallback|默认|default|deploy|stub|slot|install|uninstall|canonical|TASK_PLANNER_ROOT'

skip() {
  local b="${1##*/}" l="$2"
  [[ "$l" =~ $C || "$l" =~ $H || "$l" =~ $F ]] && return 0
  [[ "$l" == *'/<skills-root>'* || "$l" == *'../<skill>/'* ]] && return 0
  # 宿主工具面：这些文件的主题就是「装到哪个宿主/探测哪个宿主/迁移旧宿主路径」，
  # 路径是主题本身而非待解析常量；整面豁免，否则门会把安装器判成违规。
  case "$b" in
    INSTALL.md|MIGRATION.md|README*|ARCHITECTURE*|install.sh|uninstall.sh|detect-tools.sh|\
    install-stub.sh|verify.sh|install-companion.sh|migrate-refs.sh|register-hooks-cj.ts|\
    check-spec-route.sh|zcode-pretooluse.sh|check-scope.sh|check-doc-sync.sh|smart-merge-back.sh)
      return 0 ;;
  esac
  return 1
}

V=0
while IFS= read -r -d '' f; do
  [ "$f" = "$SELF" ] && continue
  [ "${f##*/}" = "check-portable-paths.sh" ] && continue
  rel="${f#"$ROOT"/}"
  # 文档面豁免：references/ 与 docs/ 描述宿主目录约定/历史判例，路径是叙述对象而非待解析常量。
  case "$rel" in */references/*|*/docs/*) continue ;; esac
  while IFS= read -r ln; do
    n="${ln%%:*}"; t="${ln#*:}"
    skip "$(basename "$f")" "$t" && continue
    printf '%s:%s: %.200s\n' "${f#"$ROOT"/}" "$n" "$t"
    V=$((V+1))
  done < <(grep -nE -- "$RE" "$f" 2>/dev/null || true)
done < <(find "$ROOT" -type f \( -name '*.md' -o -name '*.sh' -o -name '*.py' -o -name '*.ts' -o -name '*.json' -o -name '*.yaml' -o -name '*.yml' \) -print0 | sort -z)

printf 'check-portable-paths: violations=%s\n' "$V"
[ "$V" -eq 0 ]
