#!/bin/bash
# selftest-authority-ledger.sh — Rule 80.9-80.13 权威账本接线静态守护
# What: 断言 authority-ledger 技能文件、Rule 80.9-80.13 条款、task-planner/drift-guard/AGENTS 接线与 worktree LEDGER 分类齐备。
# Why: 纯文本条款会被后续修改静默删除；本守护提供零依赖判别性断言（缺任一锚=FAIL）。
set -uo pipefail

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
SK="$ROOT/skills/authority-ledger"
TP="$ROOT/skills/task-planner"
DG="$ROOT/skills/task-drift-guard"
pass=0
fail=0

ok() { pass=$((pass + 1)); echo "PASS $1"; }
no() { fail=$((fail + 1)); echo "FAIL $1"; }
chk() {
  local name="$1" file="$2" pat="$3"
  if [ -f "$file" ] && grep -qF -- "$pat" "$file"; then ok "$name"; else no "$name ($file 缺: $pat)"; fi
}

chk "SK-01 技能入口存在" "$SK/SKILL.md" "name: authority-ledger"
chk "SK-02 唯一写入口" "$SK/SKILL.md" "authorityctl.py"
chk "SK-03 单一写入口铁律" "$SK/SKILL.md" "唯一写入口"
chk "CF-01 配置主题" "$SK/config.json" "positioning"
chk "PR-01 协议存在" "$SK/references/protocol.md" "quote_sha256"
chk "TS-01 烟雾测试存在" "$SK/tests/smoke.sh" "--case"
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: RULE-09..13 改指本卫星权威卷（80.9-80.13 正文唯一
#   权威落点）；Why: 核心 references/critical-rules-part03.md 已按域删除，旧路径恒 FAIL（假阴性）。
chk "RULE-09" "$SK/references/critical-rules-authority.md" "80.9 **权威母目录定位"
chk "RULE-10" "$SK/references/critical-rules-authority.md" "80.10 **收录门槛"
chk "RULE-11" "$SK/references/critical-rules-authority.md" "80.11 **分片与大小上限"
chk "RULE-12" "$SK/references/critical-rules-authority.md" "80.12 **消费四时点"
chk "RULE-13" "$SK/references/critical-rules-authority.md" "80.13 **变更与冲突消解"
chk "TP-01 卫星路由行" "$TP/SKILL.md" "authority-ledger"
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: 锚收窄为 `authorityctl.py collect`（收尾收录步骤核心
#   动词）；Why: 核心 SKILL.md 迁移瘦身后行内不再带 `--plan-dir` 字面，原锚恒 FAIL；保留「收尾收录步骤在位」语义。
chk "TP-02 收尾收录步骤" "$TP/SKILL.md" "authorityctl.py collect"
chk "TP-03 每轮锚定检索" "$TP/SKILL.md" "authority/INDEX.md"
chk "DG-01 drift 检索" "$DG/SKILL.md" "authorityctl.py brief"
chk "DG-02 drift BLOCKED" "$DG/SKILL.md" "与 authority active 条目冲突"
chk "AG-01 AGENTS 指针" "$ROOT/AGENTS.md" "2.6.1 用户权威母目录"
# [2026-12-07 task-satellite-migration-20261207 收尾修复] WT-01 改指卫星实现（门随迁移落 task-discipline/scripts）；
#   Why: 核心侧 check-worktree-required.sh 已迁走，旧路径恒 FAIL；锚 `*/authority/*` 与断言语义不变。
chk "WT-01 worktree LEDGER" "$ROOT/skills/task-discipline/scripts/check-worktree-required.sh" "*/authority/*"

if python3 -m py_compile "$SK/scripts/authorityctl.py" 2>/dev/null; then ok "PY-01 py_compile"; else no "PY-01 py_compile"; fi
if [ -f "$SK/tests/smoke.sh" ] && bash "$SK/tests/smoke.sh" --case quote-gate >/dev/null 2>&1; then
  ok "SM-01 quote-gate smoke"
else
  no "SM-01 quote-gate smoke"
fi

echo "PASS=$pass FAIL=$fail"
[ "$fail" -eq 0 ]
