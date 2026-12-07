#!/usr/bin/env bash
# selftest-contract-writer-split.sh — task-contract-writer-split-20261207: 契约写入主体分型防回归
#
# 守护（R4/VC4 三断言组）:
#   组1 writer 必填（依赖 S1：spec-contract.py load_contracts 的 writer 三枚举校验）
#     CW-01 临时根剥离一条契约 writer → spec-contract.py list rc!=0 且报「缺 writer」
#     CW-02 真 spec → spec-contract.py list rc=0（正向对照，防校验误伤）
#   组2 SPEC-INLINE 瘦身面（依赖 S3：spec-contract.py 分流渲染 + SKILL.md sync 产物）
#     CW-03 区块 ≤2000B
#     CW-04 无 render 型行级正反例（grep -cF '| S1 | 实施' == 0）
#     CW-05 含「禁手写」CLI 产出禁令行
#   组3 入口拒收（依赖 S2：planctl entry_check 接线 s_units.id）
#     CW-06 planctl add s_units id=SU1 → rc!=0 且 stderr 含 S1 / s-unit-row / 「正确形态示例」
#     CW-07 SU1 拒收未落盘（plan-state.json 不含 SU1，拒收发生在写入前）
#     CW-08 planctl add s_units id=S1 → rc=0（正向对照）
#     CW-09 [CR-r1 M-1] set duration=2h（advisory 契约）→ rc=0 且 stderr 含 WARN（提示不阻断）
#     CW-10 [CR-r1 M-2] set executor=" "（纯空白）→ rc=1（入口 fullmatch 排纯空白）
#     CW-11 [CR-r1 M-2] add id="S3\n"（尾部换行）→ rc=1（fullmatch 拒尾部换行蒙混）
#     CW-12 [CR-r1 m-4] set executor="-" → rc=1（set 通道与 add 同口径拒收）
#     CW-13 [CR-r1 m-4] add findings（无 entry_check 分节）→ rc=0 且 stderr 无「入口校验」（零变化）
#   组4b [2026-12-07 F4] update 整对象替换入口校验（原 update 无 check_entry 绕过面）
#     CW-14 update executor="-" → rc!=0 且报错含契约 id + good 示例（与 set 同口径）
#     CW-15 update 拒收未落盘（plan-state.json 无坏值）
#     CW-16 update 合法 executor → rc=0（正向对照）
#   组4c [2026-12-07 m-3] 两条 advisory 契约 retype data+entry_check 入口面生效
#     CW-17 files 逗号分隔 → rc=0 且 WARN 含 s-unit-input-files
#     CW-18 actions 含换行 → rc=0 且 WARN 含 s-unit-steps-count
#     CW-19 合法 files/actions → rc=0 且无 WARN（正向对照）
#
# 依赖就绪性（实现期实测）：S1/S2/S3 均已在本 worktree 交付，三断言组无 SKIP 分支；
# 任一依赖回归缺失时对应断言 FAIL（不 mock、不 SKIP 假绿）。
# [CR-r1 n-3] 断言 FAIL 时回放命令与捕获输出（原实现 2>/dev/null 吞掉 stderr 无诊断）。
# 断言全 PASS exit 0；任一 FAIL exit 1。除 mktemp 临时目录外只读。

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SPEC_PY="$SCRIPT_DIR/spec-contract.py"
SPEC_JSON="$ROOT/spec/format-contracts.json"
PLANCTL="$SCRIPT_DIR/planctl.py"
SKILL="$ROOT/SKILL.md"

total=0; ok=0; bad=0
check() {
    total=$((total+1))
    # [CR-r1 n-3] 捕获命令输出（含 stderr）供失败诊断回放；原实现 2>/dev/null 丢弃报错难排查。
    local out rc=0
    out=$(eval "$1" 2>&1) || rc=$?
    if [ "$rc" -eq 0 ]; then
        ok=$((ok+1))
        printf 'CW-%02d PASS %s\n' "$total" "$2"
    else
        bad=$((bad+1))
        printf 'CW-%02d FAIL %s\n' "$total" "$2"
        printf '    cmd: %s\n' "$1"
        printf '%s\n' "$out" | sed 's/^/    out: /'
    fi
}

TMPDIR_ST="$(mktemp -d)"
cleanup() { rm -rf "$TMPDIR_ST"; }
trap cleanup EXIT

# ---------------------------------------------------------------------------
# 组1: writer 字段必填校验生效（load_contracts fail-closed）
# ---------------------------------------------------------------------------
# 拷贝 spec/ 到临时根，剥离第一条契约的 writer 字段，模拟「契约新增漏写 writer」的回归形态。
# spec-contract.py list 走 load_contracts，缺 writer 即 fail(exit 3)。
NEG_ROOT="$TMPDIR_ST/neg-root"
mkdir -p "$NEG_ROOT/spec"
cp "$SPEC_JSON" "$NEG_ROOT/spec/format-contracts.json"
strip_rc=0
python3 - "$NEG_ROOT/spec/format-contracts.json" <<'PY' || strip_rc=$?
import json
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)
contracts = data.get("contracts", [])
if not contracts:
    raise SystemExit("no contracts to strip")
contracts[0].pop("writer", None)
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
PY

neg1_out="$TMPDIR_ST/neg1.out"
neg1_rc=0
python3 "$SPEC_PY" list --root "$NEG_ROOT" >"$neg1_out" 2>&1 || neg1_rc=$?
check "test $strip_rc -eq 0 && test $neg1_rc -ne 0 && grep -q '缺 writer' \"$neg1_out\"" \
    "组1: 剥离 writer 后 list rc!=0 且报「缺 writer」(rc=${neg1_rc})"

pos1_out="$TMPDIR_ST/pos1.out"
pos1_rc=0
python3 "$SPEC_PY" list --root "$ROOT" >"$pos1_out" 2>&1 || pos1_rc=$?
check "test $pos1_rc -eq 0" "组1: 真 spec list rc=0 正向对照(rc=${pos1_rc})"

# ---------------------------------------------------------------------------
# 组2: SPEC-INLINE 区块瘦身面（体积上限 / 无 render 型行级正反例 / 禁令行）
# ---------------------------------------------------------------------------
awk '/SPEC-INLINE:BEGIN/,/SPEC-INLINE:END/' "$SKILL" >"$TMPDIR_ST/block.txt"
block_bytes=$(wc -c <"$TMPDIR_ST/block.txt")
check "test \"$block_bytes\" -le 2000" \
    "组2: SPEC-INLINE 区块 ≤2000B(实际 ${block_bytes}B)"

render_bad_count=$(grep -cF '| S1 | 实施' "$TMPDIR_ST/block.txt" || true)
check "test \"$render_bad_count\" -eq 0" \
    "组2: 无 render 型行级正反例「| S1 | 实施」(命中 ${render_bad_count})"

check "grep -qF '禁手写' \"$TMPDIR_ST/block.txt\"" \
    "组2: 含「禁手写」CLI 产出禁令行"

# ---------------------------------------------------------------------------
# 组3: planctl 入口拒收 bad 值且内嵌 good 示例
# ---------------------------------------------------------------------------
PLAN_DIR="$TMPDIR_ST/plan"
mkdir -p "$PLAN_DIR"
init_rc=0
python3 "$PLANCTL" init --plan-dir "$PLAN_DIR" --task-id T-CWS-SELFTEST --tier mini --lane L0 \
    >"$TMPDIR_ST/init.out" 2>&1 || init_rc=$?

su1_err="$TMPDIR_ST/su1.err"
su1_rc=0
python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section s_units --json '{"id":"SU1"}' \
    >"$TMPDIR_ST/su1.out" 2>"$su1_err" || su1_rc=$?
check "test $init_rc -eq 0 && test $su1_rc -ne 0 && grep -qF 's-unit-row' \"$su1_err\" && grep -qF 'S1' \"$su1_err\" && grep -qF '正确形态示例' \"$su1_err\"" \
    "组3: add s_units id=SU1 被拒(rc=${su1_rc}) 且报错含 s-unit-row/S1/正确形态示例"

# 拒收必须发生在写入前：SU1 不得落盘（防「先写后校验」的假拒收）
check "! grep -qF 'SU1' \"$PLAN_DIR/plan-state.json\"" \
    "组3: SU1 拒收未落盘(plan-state.json 无 SU1)"

s1_rc=0
python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section s_units --json '{"id":"S1"}' \
    >"$TMPDIR_ST/s1.out" 2>&1 || s1_rc=$?
check "test $s1_rc -eq 0" "组3: add s_units id=S1 合法入库 rc=0(rc=${s1_rc})"

# ---------------------------------------------------------------------------
# 组4: [CR-r1] tier 语义 / fullmatch 边界 / set 通道 / 无契约分节零变化
# ---------------------------------------------------------------------------
# CW-09 [CR-r1 M-1] advisory 契约（s_units.duration，tier=advisory）不匹配只 WARN 不阻断：
#   契约自身 requirement 为「提示不阻断」，入口通道不得把它降级成硬门。
adv_err="$TMPDIR_ST/adv.err"
adv_rc=0
python3 "$PLANCTL" set --plan-dir "$PLAN_DIR" --section s_units --id S1 --field duration --value '2h' \
    >"$TMPDIR_ST/adv.out" 2>"$adv_err" || adv_rc=$?
check "test $adv_rc -eq 0 && grep -qF 'WARN' \"$adv_err\"" \
    "组4: set duration=2h（advisory）rc=0 且 stderr 含 WARN 提示(rc=${adv_rc})"

# CW-10 [CR-r1 M-2] 纯空白 executor 被入口拒收（原 pattern 只排纯「-」，空白值过入口后在
#   check-plan-dispatch 事后门爆「执行体为空」，形成返工环——R2 要消除的形态）。
ws_rc=0
python3 "$PLANCTL" set --plan-dir "$PLAN_DIR" --section s_units --id S1 --field executor --value ' ' \
    >"$TMPDIR_ST/ws.out" 2>"$TMPDIR_ST/ws.err" || ws_rc=$?
check "test $ws_rc -ne 0" \
    "组4: set executor=' '（纯空白）被拒收 rc!=0(rc=${ws_rc})"

# CW-11 [CR-r1 M-2] 尾部换行 id 被拒收（原 re.search + `$` 允许尾部换行通过 ^S[0-9]+$）。
nl_rc=0
python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section s_units --json '{"id":"S3\n"}' \
    >"$TMPDIR_ST/nl.out" 2>"$TMPDIR_ST/nl.err" || nl_rc=$?
check "test $nl_rc -ne 0" \
    "组4: add id='S3\\n'（尾部换行）被拒收 rc!=0(rc=${nl_rc})"

# CW-12 [CR-r1 m-4] set 通道与 add 同口径：executor="-" 走 set 同样拒收（防 set 绕过接线回退）。
dash_rc=0
python3 "$PLANCTL" set --plan-dir "$PLAN_DIR" --section s_units --id S1 --field executor --value '-' \
    >"$TMPDIR_ST/dash.out" 2>"$TMPDIR_ST/dash.err" || dash_rc=$?
check "test $dash_rc -ne 0" \
    "组4: set executor='-' 被拒收 rc!=0(rc=${dash_rc})"

# CW-13 [CR-r1 m-4] 无 entry_check 契约的分节零行为变化：findings add rc=0 且无入口校验输出。
fd_err="$TMPDIR_ST/fd.err"
fd_rc=0
python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section findings \
    --json '{"id":"F1","text":"selftest 夹具"}' \
    >"$TMPDIR_ST/fd.out" 2>"$fd_err" || fd_rc=$?
check "test $fd_rc -eq 0 && ! grep -qF '入口校验' \"$fd_err\"" \
    "组4: add findings（无契约分节）rc=0 且 stderr 无入口校验(rc=${fd_rc})"

# ---------------------------------------------------------------------------
# 组4b: [2026-12-07 F4] update 整对象替换同口径入口校验（原 update 无 check_entry，坏值
#   经整对象替换绕过 add/set 入口——F4 [entry-check-bypass:disclosed] 的防回归断言）
# ---------------------------------------------------------------------------
# CW-14 update executor="-"（纯 -）被拒：RC!=0 且报错含契约 id + good 示例（与 CW-12 set 同口径）
u_dash_err="$TMPDIR_ST/u-dash.err"
u_dash_rc=0
python3 "$PLANCTL" update --plan-dir "$PLAN_DIR" --section s_units --id S1 \
    --json '{"id":"S1","executor":"-"}' >"$TMPDIR_ST/u-dash.out" 2>"$u_dash_err" || u_dash_rc=$?
check "test $u_dash_rc -ne 0 && grep -qF '入口校验拒绝写入' \"$u_dash_err\" && grep -qF 's-unit-executor-column' \"$u_dash_err\" && grep -qF 'code-assistant(haiku-1)' \"$u_dash_err\"" \
    "组4b: update executor='-' 被拒 rc!=0 且报错含契约 id+good 示例(rc=${u_dash_rc})"

# CW-15 拒收未落盘：坏值经整对象替换在 doc 赋值前被拦（原行为会写入 plan-state.json）
check "! grep -qF '\"executor\": \"-\"' \"$PLAN_DIR/plan-state.json\"" \
    "组4b: update 拒收未落盘（plan-state.json 无坏值 executor）"

# CW-16 合法 update rc=0 正向对照（防入口校验误伤最小合法条目）
u_ok_rc=0
python3 "$PLANCTL" update --plan-dir "$PLAN_DIR" --section s_units --id S1 \
    --json '{"id":"S1","executor":"code-assistant(haiku-1)"}' >"$TMPDIR_ST/u-ok.out" 2>"$TMPDIR_ST/u-ok.err" || u_ok_rc=$?
check "test $u_ok_rc -eq 0" \
    "组4b: update 合法 executor rc=0 正向对照(rc=${u_ok_rc})"

# ---------------------------------------------------------------------------
# 组4c: [2026-12-07 m-3] 两条 advisory 契约 retype data+entry_check 后入口面生效
#   advisory 语义=命中不匹配只 WARN 不阻断（planctl_entry_check.py:240-243），
#   验证点是「WARN 确实出现且带契约 id」，不是硬拒（tier 保持 advisory 是方案 A 的裁决）。
# ---------------------------------------------------------------------------
# CW-17 s_units.files 逗号分隔 → rc=0 且 stderr WARN 含 s-unit-input-files
f_bad_err="$TMPDIR_ST/f-bad.err"
f_bad_rc=0
python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section s_units \
    --json '{"id":"S2","files":"a.py, b.py"}' >"$TMPDIR_ST/f-bad.out" 2>"$f_bad_err" || f_bad_rc=$?
check "test $f_bad_rc -eq 0 && grep -qF 'WARN' \"$f_bad_err\" && grep -qF 's-unit-input-files' \"$f_bad_err\"" \
    "组4c: add files 逗号分隔触发 advisory WARN+契约id rc=${f_bad_rc}"

# CW-18 s_units.actions 含换行 → rc=0 且 stderr WARN 含 s-unit-steps-count
a_bad_err="$TMPDIR_ST/a-bad.err"
a_bad_rc=0
python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section s_units \
    --json '{"id":"S3","actions":"实施\n验证"}' >"$TMPDIR_ST/a-bad.out" 2>"$a_bad_err" || a_bad_rc=$?
check "test $a_bad_rc -eq 0 && grep -qF 'WARN' \"$a_bad_err\" && grep -qF 's-unit-steps-count' \"$a_bad_err\"" \
    "组4c: add actions 含换行触发 advisory WARN+契约id rc=${a_bad_rc}"

# CW-19 合法 files/actions → rc=0 且无 WARN（正向对照，防 advisory 误报成硬拦）
f_ok_err="$TMPDIR_ST/f-ok.err"
f_ok_rc=0
python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section s_units \
    --json '{"id":"S4","files":"a.py b.py","actions":"实施+验证"}' >"$TMPDIR_ST/f-ok.out" 2>"$f_ok_err" || f_ok_rc=$?
check "test $f_ok_rc -eq 0 && ! grep -qF 'WARN' \"$f_ok_err\"" \
    "组4c: add 合法 files/actions rc=0 且无 WARN(rc=${f_ok_rc})"

printf 'Total: %d PASS=%d FAIL=%d\n' "$total" "$ok" "$bad"
if [ "$bad" -gt 0 ]; then
    exit 1
fi
exit 0
