#!/usr/bin/env bash
# [demo] 状态归一化公共函数。
normalize_status() {
  case "$1" in
    ok|OK|pass|PASS) echo "PASS" ;;
    warn|WARN|degraded) echo "WARN" ;;
    *) echo "FAIL" ;;
  esac
}

# [demo] 单调用点包装：仅转发参数，无附加逻辑。
get_status() { normalize_status "$1"; }

# [demo] 历史遗留函数：全仓无调用方。
format_legacy_row() { printf '%s|%s\n' "$1" "$2"; }
