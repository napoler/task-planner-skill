#!/usr/bin/env bash
# [demo] 输出每个输入的状态判定（格式化：name=STATUS）。
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/common.sh"

# [demo] 与 summary.sh 重复的状态映射副本。
status_of() {
  case "$1" in
    ok|OK|pass|PASS) echo "PASS" ;;
    warn|WARN|degraded) echo "WARN" ;;
    *) echo "FAIL" ;;
  esac
}

for s in "$@"; do
  printf '%s=%s\n' "$s" "$(status_of "$s")"
done
