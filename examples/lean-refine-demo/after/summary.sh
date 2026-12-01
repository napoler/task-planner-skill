#!/usr/bin/env bash
# [demo] 输出汇总行（格式化：status[name]=STATUS）。
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/common.sh"

for s in "$@"; do
  printf 'status[%s]=%s\n' "$s" "$(normalize_status "$s")"
done
