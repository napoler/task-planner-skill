#!/usr/bin/env bash
# selftest-format-contract.sh — task-format-contract-spec-20261205: 格式契约三方同源自检
# 守护:
#   FC-01 spec-contract.py check rc=0 且输出含 "4/4"（2026-12-13 task-real-deploy：薄壳拼装项退役后 5/5→4/4）
#   FC-02 负例-1: 临时篡改 SKILL.md 嵌入段 sha 锚（模拟手工编辑/漂移）→ check rc=3 且报 sha 不匹配；finally 恢复原文件
#   FC-03 负例-2: 含 "| SU1 |" 的临时 task_plan 样例 → check-plan-dispatch.sh rc!=0 且输出含违规词
#   FC-04 正例对照: 含 "| S1 |" 的临时 task_plan 样例 → 不含「缺 S-unit 表或数据行」
#   FC-05 SKILL.md 含 "<!-- SPEC-INLINE:BEGIN" 且区块位于前 60 行内
#   FC-06 install-stub.sh 不再携带 SPEC_BLOCK 薄壳拼装（部署入口=canonical 全文）
# 断言全 PASS exit 0; 任一 FAIL exit 1。除负例-1 对 SKILL.md 的临时改动(try/finally 恢复)外只读。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SPEC_PY="$CORE_SCRIPTS/spec-contract.py"
DISPATCH_SH="$SCRIPT_DIR/check-plan-dispatch.sh"
SKILL="$ROOT/SKILL.md"
STUB="$ROOT/lib/install-stub.sh"

total=0; ok=0; bad=0
check() {
    total=$((total+1))
    if eval "$1" 2>/dev/null; then
        ok=$((ok+1))
        printf 'FC-%02d PASS %s\n' "$total" "$2"
    else
        bad=$((bad+1))
        printf 'FC-%02d FAIL %s\n' "$total" "$2"
    fi
}

TMPDIR_ST="$(mktemp -d)"
cleanup() { rm -rf "$TMPDIR_ST"; }
trap cleanup EXIT

# FC-01 check rc=0 且输出含 "4/4"（2026-12-13 task-real-deploy：原 5/5 的 install-stub 拼装项已删）
out1="$TMPDIR_ST/check.out"
rc1=0
python3 "$SPEC_PY" check --root "$ROOT" >"$out1" 2>&1 || rc1=$?
check "test $rc1 -eq 0 && grep -q '4/4' \"$out1\"" "spec-contract.py check rc=0 且输出含 4/4"

# FC-02 负例-1: 临时篡改 SKILL.md 嵌入段 sha 锚（模拟手工编辑漂移）→ check rc=3 且报 sha 不匹配；finally 恢复
# 说明：仅 bump JSON version 不会改变 render body（version 不参与 body sha，见 spec-contract.py render_block），
# 因此本负例直接篡改嵌入锚 sha 以稳定触发“sha 不匹配”分支；同时覆盖“被手工编辑/未 sync”真实故障形态。
backup_skill="$TMPDIR_ST/SKILL.md.bak"
cp "$SKILL" "$backup_skill"
neg2_out="$TMPDIR_ST/neg2.out"
neg2_rc=0
python3 - "$SKILL" <<'PY' || neg2_rc=99
import sys, re
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
# corrupt the first embedded sha anchor
m = re.search(r'(<!-- SPEC-INLINE:BEGIN v=\d+ sha=)([0-9a-f]{6})([^\n]* -->)', s)
if not m:
    raise SystemExit(2)
bad = m.group(2)
bad = '000000' if bad != '000000' else 'ffffff'
s2 = s[:m.start(2)] + bad + s[m.end(2):]
open(path, 'w', encoding='utf-8').write(s2)
PY
if [ "$neg2_rc" -ne 99 ]; then
    neg2_rc=0
    python3 "$SPEC_PY" check --root "$ROOT" >"$neg2_out" 2>&1 || neg2_rc=$?
fi
# 恢复（finally 语义：无论断言结果都恢复）
cp "$backup_skill" "$SKILL"
# 恢复后自检：确保恢复成功（防自检污染后续）
restore_rc=0
python3 "$SPEC_PY" check --root "$ROOT" >"$TMPDIR_ST/restore.out" 2>&1 || restore_rc=$?
check "test $neg2_rc -eq 3 && grep -q 'sha' \"$neg2_out\" && test $restore_rc -eq 0" "负例-1: 嵌入段 sha 锚篡改后 check rc=3 且报 sha 不匹配（已恢复且恢复后 check 通过）"

# FC-03 负例-2: 含 "| SU1 |" 的临时 task_plan 样例 → check-plan-dispatch.sh rc!=0 且输出含违规词
bad_plan="$TMPDIR_ST/task_plan_bad.md"
cat > "$bad_plan" <<'PLAN'
# Task Plan: bad-sample

- **Executor:** code-assistant
- **plan_tier:** standard

### Phase 1: test
- **Executor:** code-assistant

| ID | 目标 | 输入 | 执行体 | 验收 | 时长 | 粒度 | 风险 | 状态 |
|----|------|------|--------|------|------|------|------|------|
| SU1 | bad id | a.py | code-assistant | PASS | 10min | 1f/10l/10min | 无 | pending |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---------|--------|------|--------------|-------------|------|
| G1 | t | t | bash echo ok -> rc=0 | S1 | pending |
PLAN
bad_out="$TMPDIR_ST/bad.out"
bad_rc=0
bash "$DISPATCH_SH" "$bad_plan" >"$bad_out" 2>&1 || bad_rc=$?
check "test $bad_rc -ne 0 && grep -qE '违规|缺 S-unit|执行体' \"$bad_out\"" "负例-2: SU1 样例被 check-plan-dispatch.sh 拒绝(rc!=0 且含违规词)"

# FC-04 正例对照: 含 "| S1 |" 的样例不报「缺 S-unit 表或数据行」
good_plan="$TMPDIR_ST/task_plan_good.md"
cat > "$good_plan" <<'PLAN'
# Task Plan: good-sample

- **Executor:** code-assistant
- **plan_tier:** standard

### Phase 1: test
- **Executor:** code-assistant

| ID | 目标 | 输入 | 执行体 | 验收 | 时长 | 粒度 | 风险 | 状态 |
|----|------|------|--------|------|------|------|------|------|
| S1 | good id | a.py | code-assistant | PASS | 10min | 1f/10l/10min | 无 | pending |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---------|--------|------|--------------|-------------|------|
| G1 | t | t | bash echo ok -> rc=0 | S1 | pending |
PLAN
good_out="$TMPDIR_ST/good.out"
bash "$DISPATCH_SH" "$good_plan" >"$good_out" 2>&1 || true
check "! grep -q '缺 S-unit 表或数据行' \"$good_out\"" "正例: S1 样例不含「缺 S-unit 表或数据行」"

# FC-05 SKILL.md 含 "<!-- SPEC-INLINE:BEGIN" 且区块位于前 60 行内
begin_line=$(grep -n 'SPEC-INLINE:BEGIN' "$SKILL" | head -1 | cut -d: -f1)
begin_line=${begin_line:-99999}
check "grep -q 'SPEC-INLINE:BEGIN' \"$SKILL\" && test \"$begin_line\" -le 60" "SKILL.md 含 SPEC-INLINE:BEGIN 且位于前 60 行内(实际第 ${begin_line} 行)"

# FC-06 install-stub.sh 无 SPEC_BLOCK 薄壳拼装（2026-12-13 task-real-deploy：契约只内联在 SKILL.md）
def_count=$(grep -c "^SPEC_BLOCK='" "$STUB" || true); def_count=$((def_count+0))
ref_count=$(grep -c '^\${SPEC_BLOCK}$' "$STUB" || true); ref_count=$((ref_count+0))
check "test $def_count -eq 0 && test $ref_count -eq 0" "install-stub.sh 无 SPEC_BLOCK 薄壳拼装（定义=${def_count} 引用=${ref_count}）"

printf 'Total: %d PASS=%d FAIL=%d\n' "$total" "$ok" "$bad"
if [ "$bad" -gt 0 ]; then
    exit 1
fi
exit 0
