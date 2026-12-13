#!/usr/bin/env bash
# protected-paths.sh — 单源受管路径正则（PROTECTED regex）。
#
# 用途（What）：集中定义 task-planner 中"受管/保护区路径"的判定正则，
#   供 cc-main-gates.sh 与 smart-merge-back.sh 共同消费，避免两处各自维护
#   一份字面量导致漂移。
# Why：原先正则字面量散落在 cc-main-gates.sh（python re.compile）中；
#   smart-merge-back 需要同一判定，故抽为单源，两消费者改为引用本文件导出的
#   TASK_PLANNER_PROTECTED_REGEX，保证判定口径一致。
#
# 消费者（Consumers）：
#   - skills/task-planner/scripts/lib/cc-main-gates.sh（worktree-close gate）
#   - skills/task-planner/scripts/smart-merge-back.sh（merge-back 安全门）
#
# 单源不变量：TASK_PLANNER_PROTECTED_REGEX 的值必须与 cc-main-gates.sh 原
#   python re.compile 字面量逐字一致；TASK_PLANNER_PROTECTED_REGEX_SHA256 为
#   该正则字符串的 sha256（printf %s | sha256sum），--selfcheck 用运行时现算
#   哈希与之比对，防止常量被静默篡改。

set -euo pipefail

# 受管路径正则（与 cc-main-gates.sh 原字面量逐字一致）
export TASK_PLANNER_PROTECTED_REGEX='(^|/)skills/|(^|/)AGENTS\.md$|(^|/)CLAUDE\.md$|(^|/)agents/|(^|/)\.mcp\.json$|(^|/)settings(\.local)?\.json$'

# 该正则字符串的 sha256（printf %s | sha256sum），写死，运行时现算仅用于 --selfcheck 比对
export TASK_PLANNER_PROTECTED_REGEX_SHA256='1720f381d11bb7e4404cd7970aca06ac937e8f222aeb647dd65dece5be14646b'

# --selfcheck：直接执行本脚本且参数含 --selfcheck 时，现算正则哈希并与写死期望比对。
#   仅在"直接执行"（非 source）时生效，避免被 source 时误触发退出。
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    case " $* " in
        *" --selfcheck "*|*" --selfcheck")
            _actual="$(printf '%s' "$TASK_PLANNER_PROTECTED_REGEX" | sha256sum | awk '{print $1}')"
            if [ "$_actual" = "$TASK_PLANNER_PROTECTED_REGEX_SHA256" ]; then
                printf '[protected-paths] SELFCHECK OK\n'
                exit 0
            else
                printf '[protected-paths] HASH_MISMATCH\n' >&2
                printf '[protected-paths] expected=%s actual=%s\n' "$TASK_PLANNER_PROTECTED_REGEX_SHA256" "$_actual" >&2
                exit 1
            fi
            ;;
    esac
fi
