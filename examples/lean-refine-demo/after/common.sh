#!/usr/bin/env bash
# [demo] 状态归一化公共函数（唯一实现）。
normalize_status() {
  case "$1" in
    ok|OK|pass|PASS) echo "PASS" ;;
    warn|WARN|degraded) echo "WARN" ;;
    *) echo "FAIL" ;;
  esac
}
