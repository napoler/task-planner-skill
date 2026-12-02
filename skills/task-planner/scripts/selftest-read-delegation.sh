#!/bin/bash
# selftest-read-delegation.sh — Rule 13 主进程读取边界与委派契约 静态守护
#
# What: 守护 13.1-13.7 条款锚、SKILL「子代理路由与模型分级」章节在位（防指针悬空）、
#       三处旧「500 行」双源已清除、以及「Read 当前全文」反向指令已收窄。
# Why : 2026-12-03 判例——420 行文件在主进程用 sed 分两段读，原文堆满主上下文致任务偏移。
#       根因不是「读了几次」，而是 Rule 13 把「大文件读取必须派子代理」的操作性定义指向了
#       一个并不存在的 SKILL 章节，且具体禁令写成「>500 行后改动、跑测试」（合取条件），
#       使「只读不改」与 420 行文件双双漏网。静态锚只能保证条款/指针/文案不被删改或反转，
#       行为面仍由 LLM 自律（本任务不引入 hook，用户裁决）。
# [2026-12-03 task-read-delegation-20261203] 新增

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(dirname "$SCRIPT_DIR")"
ROOT="$(dirname "$SKILL_ROOT")"

DISPATCH_RULE="$ROOT/task-dispatch/references/critical-rules-dispatch-part01.md"
DISPATCH_P4="$ROOT/task-dispatch/references/critical-rules-dispatch-part04.md"
DISPATCH_SKILL="$ROOT/task-dispatch/SKILL.md"
COST_RULE="$ROOT/plan-cost-guard/references/critical-rules-cost.md"
COST_CTRL="$ROOT/plan-cost-guard/references/cost-control.md"
REG="$SCRIPT_DIR/selftest-registry.tsv"

PASS=0; FAIL=0

check() {
    local cmd="$1"
    local label="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        PASS=$((PASS+1))
        echo "✓ $label"
    else
        echo "✗ $label"
        FAIL=1
    fi
}

echo "=== selftest-read-delegation (Rule 13) ==="

# --- 13.1-13.7 条款锚 ---
check "grep -q '^### 13 主进程读取边界与委派契约' \"$DISPATCH_RULE\"" "13 节标题锚"
check "grep -q '13\.1 .*单文件 \*\*>200 行\*\* = 大文件' \"$DISPATCH_RULE\"" "13.1 大文件定义=200 行"
check "grep -q '禁止直接读取大文件正文' \"$DISPATCH_RULE\"" "13.1 主进程直读禁令"
check "grep -q '与后续是否改动、是否跑测试、是否只读均无关' \"$DISPATCH_RULE\"" "13.1 合取条件已废止"
check "grep -q '结论 + 证据锚' \"$DISPATCH_RULE\" && grep -q '≤10 行摘要' \"$DISPATCH_RULE\"" "13.2 回执契约"
check "grep -q '分段读不豁免' \"$DISPATCH_RULE\" && grep -q '化整为零' \"$DISPATCH_RULE\"" "13.3 反规避"
check "grep -q 'haiku-1' \"$DISPATCH_RULE\" && grep -q 'sonnet-1' \"$DISPATCH_RULE\"" "13.4 模型档位"
check "grep -q '零命中' \"$DISPATCH_RULE\"" "13.5 读取后行为边界"
check "grep -q '13\.6 .*豁免清单' \"$DISPATCH_RULE\"" "13.6 豁免清单"
check "grep -q '计划四文件罗盘' \"$DISPATCH_RULE\"" "13.6⑤ 计划四文件豁免（防与 Rule 19.6/20.5 冲突）"
check "grep -q '13\.7 .*禁一次性内联脚本' \"$DISPATCH_RULE\"" "13.7 禁内联脚本"

# --- 指针落地：SKILL 章节必须真实存在（本任务最关键的判别性断言）---
check "grep -q '^## 子代理路由与模型分级' \"$DISPATCH_SKILL\"" "RD-02 SKILL §子代理路由与模型分级 存在（防指针悬空）"
check "grep -q '主进程直读上限 = 200 行' \"$DISPATCH_SKILL\"" "RD-03 阈值单一数值源在位"
check "grep -q '回执形态' \"$DISPATCH_SKILL\" && grep -q 'haiku-1' \"$DISPATCH_SKILL\"" "RD-04 路由表含回执形态与 haiku-1"

# --- 负断言：旧文案不得回潮 ---
check "! grep -q '>500 行' \"$DISPATCH_RULE\"" "RD-05 Rule 13 不再含 >500 行"
check "[ \"\$(grep -c '500 行' \"$COST_RULE\")\" -eq 0 ]" "RD-06 critical-rules-cost 无 500 行双源"
check "[ \"\$(grep -c '500 行' \"$COST_CTRL\")\" -eq 0 ]" "RD-07 cost-control 无 500 行双源"
check "[ \"\$(grep -c '500 行' \"$DISPATCH_P4\")\" -eq 0 ]" "RD-08 dispatch-part04 无 500 行双源"

# --- 反向指令已收窄 ---
check "grep -q '>200 行按 Rule 13.2 派子代理' \"$DISPATCH_SKILL\"" "RD-09 交付步骤 1 已收窄为阈值分流"
check "grep -q '单次 ≤200 行窗口，禁全文通读' \"$DISPATCH_SKILL\"" "RD-10 交付步骤 2 已收窄为定片段核对"

# --- registry 自登记 ---
check "grep -q '^selftest-read-delegation\\.sh	' \"$REG\"" "RD-11 registry 自登记"

printf 'Total: PASS=%d FAIL=%d\n' "$PASS" "$FAIL"

if [ "$FAIL" -eq 0 ]; then
    echo "=== ALL PASS ==="
    exit 0
else
    echo "=== FAIL ==="
    exit 1
fi
