#!/usr/bin/env bash
# selftest-research-sweep.sh — research-sweep.sh 行为级回归（2026-12-01 task-research-sweep）
#
# What: 在 mktemp 夹具仓（提交→删除文件）上实跑 research-sweep.sh，断言四层编排、
#       空结果留证、网络未配置显式标记、--json/--emit-planctl 契约。
# Why:  工具的核心价值是「路径当前缺失时仍留下历史证据」；只做静态 grep 无法证明它真跑过。
# 断言（正反双向）:
#   SW-01 四层 META 齐（local/history/network/corpus）
#   SW-02 判例复演：已删文件 → local=0 且 history≥3（历史层兜住）
#   SW-03 网络未配置 → META network=unconfigured + stderr 明确「未执行」
#   SW-04 --network CMD → 产出 net 行（URL 锚）
#   SW-05 --json → 合法 JSON（python3 json.load 通过）
#   SW-06 --emit-planctl → research[] 含 history: 前缀
#   SW-07 空 --keywords → rc=2（用法错误，非静默）
# 只读被测脚本；写入仅 TMPDIR；任一 FAIL exit 1。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SWEEP="$SCRIPT_DIR/../../research-channels/scripts/research-sweep.sh"
PLANCTL="$SCRIPT_DIR/planctl.py"
PASS=0; FAIL=0; SKIP=0
ok()   { PASS=$((PASS+1)); printf 'SW-%s PASS %s\n' "$1" "$2"; }
bad()  { FAIL=$((FAIL+1)); printf 'SW-%s FAIL %s\n' "$1" "$2"; }
skip() { SKIP=$((SKIP+1)); printf 'SW-%s SKIP %s\n' "$1" "$2"; }

[ -f "$SWEEP" ] || { bad 00 "找不到 research-sweep.sh: $SWEEP"; printf 'Total: 1 PASS=0 FAIL=1\n'; exit 1; }
command -v git >/dev/null 2>&1 || { skip 00 "git 缺失，整脚本跳过"; printf 'Total: 1 PASS=0 FAIL=0 SKIP=1\n'; exit 0; }

ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sweep-selftest.XXXXXX")"
trap 'rm -rf "$ROOT"' EXIT
REPO="$ROOT/repo"; PD="$ROOT/plan"
mkdir -p "$REPO/docs" "$PD"
git -C "$REPO" init -q
git -C "$REPO" config user.email t@t
git -C "$REPO" config user.name t
printf 'garbage alpha\nclean\n' > "$REPO/docs/trash-report.md"
printf 'normal\n' > "$REPO/docs/keep.md"
git -C "$REPO" add -A && git -C "$REPO" commit -qm "add docs"
printf 'garbage alpha\nmore garbage\n' > "$REPO/docs/trash-report.md"
git -C "$REPO" add -A && git -C "$REPO" commit -qm "churn trash-report"
git -C "$REPO" rm -q docs/trash-report.md && git -C "$REPO" commit -qm "delete trash-report"

OUT="$ROOT/out.tsv"; ERR="$ROOT/err.txt"
bash "$SWEEP" --keywords "trash-report,garbage" --root "$REPO" --path docs/trash-report.md --limit 5 >"$OUT" 2>"$ERR"
RC_RUN=$?
[ "$RC_RUN" -eq 0 ] || bad 00 "基线运行 rc=$RC_RUN（期望 0；空网络层不阻断）"

# SW-01 四层 META 齐
n_meta=$(grep -c '^META' "$OUT" 2>/dev/null || true)
if [ "${n_meta:-0}" -ge 4 ] && grep -q '^META	local' "$OUT" && grep -q '^META	history' "$OUT" \
   && grep -q '^META	network' "$OUT" && grep -q '^META	corpus' "$OUT"; then
  ok 01 "四层 META 齐（$n_meta 行）"
else
  bad 01 "四层 META 缺失（n=$n_meta）"
fi

# SW-02 判例复演：local=0 且 history≥3
l_hits=$(awk -F'\t' '$1=="META"&&$2=="local"{print $6}' "$OUT" | head -1)
h_hits=$(awk -F'\t' '$1=="META"&&$2=="history"{print $6}' "$OUT" | head -1)
if [ "${l_hits:-x}" = "0" ] && [ "${h_hits:-0}" -ge 3 ]; then
  ok 02 "判例复演：local=0, history=$h_hits（历史层兜住缺失文件）"
else
  bad 02 "判例复演失败（local=${l_hits:-?} 期望 0 / history=${h_hits:-?} 期望 ≥3）"
fi

# SW-03 网络未配置显式标记
if grep -q '^META	network	unconfigured' "$OUT" && grep -q 'network:unconfigured' "$ERR"; then
  ok 03 "网络未配置显式 unconfigured + stderr 提示（禁假称已查）"
else
  bad 03 "网络未配置未显式标记（META 或 stderr 缺失）"
fi

# SW-04 自定义网络命令产出 net 行
bash "$SWEEP" --keywords "alpha" --root "$REPO" \
  --network 'printf "https://example.com/%s\t%s\n" "$1" "$1"' --limit 3 >"$ROOT/net.tsv" 2>/dev/null
if awk -F'\t' '$1=="network"&&$2=="url"&&$3 ~ /^https:\/\//{f=1} END{exit !f}' "$ROOT/net.tsv"; then
  ok 04 "--network CMD 产出 net 行（URL 锚）"
else
  bad 04 "--network CMD 未产出预期 net 行"
fi

# SW-05 --json 合法
bash "$SWEEP" --keywords "garbage" --root "$REPO" --json "$ROOT/s.json" >/dev/null 2>&1
if [ -f "$ROOT/s.json" ] && python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));assert isinstance(d,list) and d' "$ROOT/s.json" >/dev/null 2>&1; then
  ok 05 "--json 输出为合法非空 JSON 数组"
else
  bad 05 "--json 输出非法或为空"
fi

# SW-06 --emit-planctl 前缀
cat > "$PD/plan-state.json" <<'JSON'
{"schema_version":1,"task_id":"sweep-selftest","plan_tier":"mini","execution_lane":"L0","created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z","requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],"research":[],"evidence_faces":[]}
JSON
bash "$SWEEP" --keywords "trash-report" --root "$REPO" --plan-dir "$PD" --emit-planctl >/dev/null 2>&1
if python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));assert any(str(r.get("source","")).startswith("history:") for r in d.get("research") or [])' "$PD/plan-state.json" >/dev/null 2>&1; then
  ok 06 "--emit-planctl 写入 history: 前缀 research[]"
else
  bad 06 "--emit-planctl 未写入 history: 前缀条目"
fi

# SW-07 空关键词 rc=2
bash "$SWEEP" --root "$REPO" >/dev/null 2>&1
[ "$?" -eq 2 ] && ok 07 "空 --keywords → rc=2" || bad 07 "空 --keywords 未返回 rc=2"

# SW-08 --emit-planctl 失败必须可见且 rc≠0（禁"失败却报已写入"，审计 P1-2）
bash "$SWEEP" --keywords "trash-report" --root "$REPO" --plan-dir "$ROOT/no-such-plan" --emit-planctl \
  >"$ROOT/emit.out" 2>"$ROOT/emit.err"; ERC=$?
if [ "$ERC" -ne 0 ] && grep -q '写入失败' "$ROOT/emit.err"; then
  ok 08 "--emit-planctl 写盘失败可见且 rc≠0（$ERC）"
else
  bad 08 "--emit-planctl 失败被吞（rc=$ERC）"
fi


# SW-09 数据量 sidecar：META 第 7 列为字节，且 research-volume.json 合法
bash "$SWEEP" --keywords "garbage" --root "$REPO" --plan-dir "$PD" >"$ROOT/vol.out" 2>/dev/null
if awk -F'\t' '$1=="META" && NF>=7 {f=1} END{exit !f}' "$ROOT/vol.out" \
   && python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));assert set(["local","history","network","corpus"]) <= set(d)' "$PD/research-volume.json" >/dev/null 2>&1; then
  ok 09 "META 含 bytes 列 + research-volume.json 合法（F4 数据源）"
else
  bad 09 "数据量 sidecar 缺失或 META 列数不足"
fi


# SW-10 子代理形态：--brief ≤10 行且四层齐；--out 落全量（行数 > brief）
bash "$SWEEP" --keywords "trash-report" --root "$REPO" --out "$ROOT/full.tsv" --brief >"$ROOT/brief.txt" 2>/dev/null
BL=$(wc -l < "$ROOT/brief.txt"); MF=$(grep -c '^META' "$ROOT/full.tsv" 2>/dev/null || echo 0)
if [ "$BL" -le 10 ] && grep -q '^local ' "$ROOT/brief.txt" && grep -q '^history ' "$ROOT/brief.txt" \
   && grep -q '^network ' "$ROOT/brief.txt" && grep -q '^corpus ' "$ROOT/brief.txt" \
   && [ "${MF:-0}" -ge 4 ] && ! grep -q '^META' "$ROOT/brief.txt"; then
  ok 10 "--brief ≤10 行四层齐无 META + --out 含 META（brief=$BL meta=$MF）"
else
  bad 10 "--brief/--out 契约不符（brief=$BL meta=$MF）"
fi


printf 'Total: %d PASS=%d FAIL=%d SKIP=%d\n' "$((PASS+FAIL+SKIP))" "$PASS" "$FAIL" "$SKIP"
exit $((FAIL > 0))
