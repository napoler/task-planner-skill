#!/usr/bin/env bash
# [demo] 输出每个输入的状态判定（格式化：name=STATUS）。
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/common.sh"

for s in "$@"; do
  printf '%s=%s\n' "$s" "$(normalize_status "$s")"
done
