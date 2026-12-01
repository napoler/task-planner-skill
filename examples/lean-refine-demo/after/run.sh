#!/usr/bin/env bash
# [demo] 固定输入跑两个入口，产出可 diff 的行为快照。
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
echo "report:"
bash "$here/report_status.sh" ok FAIL warn pass
echo "summary:"
bash "$here/summary.sh" ok FAIL warn pass
