#!/usr/bin/env bash
# selftest-research-sufficiency.sh — A9/F4/F5/F6 行为级回归（2026-12-01 task-research-sweep）
#
# What: 在 mktemp 夹具仓上实跑 check-availability-claims.sh(A9) 与 check-research-footing.sh(F4/F5/F6)，
#       正反双向断言：推诿必拦、取证必放、正常书写不误伤、负结论可放行。
# Why:  纯静态 grep 只能证明条款词面在位，证明不了门真能判别；本脚本是「判别性」唯一验收。
# 断言:
#   AS-01 已删文件 + 中止判词 + 无证据 → FAIL A9 (rc=1)
#   AS-02 同断言 + git-history-probe 证据 → PASS (rc=0, 1 条路径断言)
#   AS-03 文件当前存在 + 同类判词 → 不触发 (rc=0, no-claim)（防误伤）
#   AS-04 从未存在路径 + UNREACHABLE 证据 → PASS（负结论也需证据）
#   AS-05 网络 1/4 → FAIL F4
#   AS-06 同数据 + network UNREACHABLE 探针证据 → PASS F4
#   AS-07 声明 20 条语料 + 0 引用 → FAIL F5
#   AS-08 语料引用达阈值 → PASS F5
#   AS-09 调研通道单一 → WARN F6（不阻断语义）
# 只读被测脚本；写入仅 TMPDIR；任一 FAIL exit 1。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AVAIL="$SCRIPT_DIR/check-availability-claims.sh"
RF="$SCRIPT_DIR/check-research-footing.sh"
PROBE="$SCRIPT_DIR/git-history-probe.sh"
PASS=0; FAIL=0; SKIP=0
ok()   { PASS=$((PASS+1)); printf 'AS-%s PASS %s\n' "$1" "$2"; }
bad()  { FAIL=$((FAIL+1)); printf 'AS-%s FAIL %s\n' "$1" "$2"; }
skip() { SKIP=$((SKIP+1)); printf 'AS-%s SKIP %s\n' "$1" "$2"; }

[ -f "$AVAIL" ] && [ -f "$RF" ] && [ -f "$PROBE" ] || { bad 00 "被测脚本缺失"; printf 'Total: 1 PASS=0 FAIL=1\n'; exit 1; }
command -v git >/dev/null 2>&1 || { skip 00 "git 缺失"; printf 'Total: 1 PASS=0 FAIL=0 SKIP=1\n'; exit 0; }

ROOT="$(mktemp -d "${TMPDIR:-/tmp}/suff-selftest.XXXXXX")"
trap 'rm -rf "$ROOT"' EXIT
REPO="$ROOT/repo"; mkdir -p "$REPO/docs"
git -C "$REPO" init -q; git -C "$REPO" config user.email t@t; git -C "$REPO" config user.name t
printf 'garbage\n' > "$REPO/docs/trash-report.md"; printf 'normal\n' > "$REPO/docs/keep.md"
git -C "$REPO" add -A && git -C "$REPO" commit -qm "add docs"
git -C "$REPO" rm -q docs/trash-report.md && git -C "$REPO" commit -qm "delete trash-report"

mkstate() { # mkstate <plan-dir> <extra-json>
  mkdir -p "$1"
  ST="$1/plan-state.json" EXTRA="$2" python3 - <<'PY'
import json, os
base = {"schema_version":1,"task_id":"suff-selftest","plan_tier":"mini","execution_lane":"L0",
        "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
        "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],
        "delegations":[],"tags":[],"research":[],"evidence_faces":[]}
base.update(json.loads(os.environ["EXTRA"]))
json.dump(base, open(os.environ["ST"], "w"), ensure_ascii=False)
PY
}

# ─── A9 四档 ───────────────────────────────────────────────────────────
# A9 的路径存在性以「计划目录所属 git 仓根」为基准，故夹具计划目录放在 REPO 内。
P1="$REPO/.selftest/p1"; mkstate "$P1" '{}'
printf '调研结论：docs/trash-report.md 文件不存在，无法调研，终止任务\n' > "$P1/progress.md"
OUT="$(bash "$AVAIL" "$P1" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A9 路径缺失推诿'; then
  ok 01 "已删文件+中止判词+无证据 → FAIL A9"
else
  bad 01 "A9 未拦截推诿（rc=$RC）"
fi

bash "$PROBE" --path docs/trash-report.md --plan-dir "$P1" --repo "$REPO" >/dev/null 2>&1
RID="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["evidence_faces"][-1]["id"])' "$P1/plan-state.json" 2>/dev/null || true)"
printf '调研结论：docs/trash-report.md 文件不存在，无法调研 [hist:%s]，已据历史恢复。\n' "$RID" > "$P1/progress.md"
OUT="$(bash "$AVAIL" "$P1" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q '1 条路径缺失断言均有证据'; then
  ok 02 "取证后 → PASS（1 条路径断言）"
else
  bad 02 "取证后未放行（rc=$RC, rid=${RID:-none}）"
fi

P3="$REPO/.selftest/p3"; mkstate "$P3" '{}'
printf '调研结论：docs/keep.md 存在但无法调研其历史，终止。\n' > "$P3/progress.md"
OUT="$(bash "$AVAIL" "$P3" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 03 "文件存在 → 不触发（防误伤）"
else
  bad 03 "文件存在却触发 A9（rc=$RC）"
fi

P4="$REPO/.selftest/p4"; mkstate "$P4" '{}'
bash "$PROBE" --path docs/never-existed.md --plan-dir "$P4" --repo "$REPO" >/dev/null 2>&1
RID4="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["evidence_faces"][-1]["id"])' "$P4/plan-state.json" 2>/dev/null || true)"
printf '调研结论：docs/never-existed.md 全历史为空 [hist:%s]，无法调研该路径。\n' "$RID4" > "$P4/progress.md"
OUT="$(bash "$AVAIL" "$P4" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q '1 条路径缺失断言均有证据'; then
  ok 04 "从未存在路径 + UNREACHABLE 证据 → PASS"
else
  bad 04 "负结论未放行（rc=$RC, rid=${RID4:-none}）"
fi

# ─── F4/F5/F6 ──────────────────────────────────────────────────────────
# [2026-12-03 task-gate-fix-20261203-a/A-5/I8] F4 适用性跟随 F1 关键词判定：
# requirements/goals/phases 无工程关键词且未显式声明时，F4 正确 SKIP+WARN 并记豁免账本。
# 故所有「F4 硬门」夹具须在 requirements 写入工程关键词（如"接口对接"）回到工程面，
# 断言语义与门脚本均不变——避免把口径变更误当回归，也不削弱任何断言强度。
LOC="$SCRIPT_DIR/check-research-footing.sh:1"
R4_1='{"requirements":[{"text":"补齐接口对接"}],"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"history:abc:x"},{"claim":"c","source":"corpus:c:1"},{"claim":"d","source":"https://example.com/a"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}]}'
PF="$ROOT/pf"; mkstate "$PF" "$R4_1"
OUT="$(bash "$RF" "$PF" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F4'; then
  ok 05 "网络 1/4 → FAIL F4"
else
  bad 05 "F4 未拦截网络配比不足（rc=$RC）"
fi

mkstate "$PF" '{"requirements":[{"text":"补齐接口对接"}],"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"history:abc:x"},{"claim":"c","source":"corpus:c:1"},{"claim":"d","source":"https://example.com/a"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}],"evidence_faces":[{"id":"n1","face":"availability","target":"network","method":"probe-channel.sh","anchor":"rc=1;ts=2026-12-01T00:00:00Z;scope=global;out_sha=x","status":"UNREACHABLE"}]}'
OUT="$(bash "$RF" "$PF" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS F4'; then
  ok 06 "网络不可达 + 探针证据 → PASS F4（堵假称没网）"
else
  bad 06 "离线证据未放行（rc=$RC）"
fi

PROJ="$ROOT/proj"; mkdir -p "$PROJ"
for i in $(seq 1 20); do printf 'corpus/book%s.md\tnarrative\tkw\tfiction\n' "$i"; done > "$PROJ/.source-registry.tsv"
PS="$ROOT/ps"; mkstate "$PS" '{"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"history:abc:x"},{"claim":"c","source":"https://e.com"},{"claim":"d","source":"https://e.com/2"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}]}'
OUT="$(RESEARCH_FOOTING_ROOT="$PROJ" bash "$RF" "$PS" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F5'; then
  ok 07 "声明 20 条语料 + 0 引用 → FAIL F5"
else
  bad 07 "F5 未拦截只声明不消费（rc=$RC）"
fi

python3 - "$PS/plan-state.json" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p))
for i in range(10):
    d["research"].append({"claim": f"c{i}", "source": f"corpus:corpus/book{i+1}.md:1"})
for i in range(10):
    d["research"].append({"claim": f"n{i}", "source": f"https://example.com/{i}"})
json.dump(d, open(p, "w"), ensure_ascii=False)
PY
OUT="$(RESEARCH_FOOTING_ROOT="$PROJ" bash "$RF" "$PS" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS F5' && printf '%s' "$OUT" | grep -q 'WARN F5.*语料消费台账'; then
  ok 08 "语料达阈值 → PASS F5 + 台账缺失 WARN"
else
  bad 08 "F5 达阈值未放行或台账 WARN 缺失（rc=$RC）"
fi

P6="$ROOT/p6"; mkstate "$P6" '{"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"local:y:2"},{"claim":"c","source":"local:z:3"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}]}'
OUT="$(bash "$RF" "$P6" 2>&1)"
if printf '%s' "$OUT" | grep -q 'WARN F6'; then
  ok 09 "单一通道 → WARN F6"
else
  bad 09 "F6 未告警通道单一"
fi

# ─── 规格面豁免（AS-10）：findings.md 的 Requirements 小节是契约，不是交付断言 ───
P7="$ROOT/p7"; mkstate "$P7" '{}'
cat > "$P7/findings.md" <<'MD'
# Findings
## Requirements
- 禁止以目标文件/产出物当前不存在为由中止调研或声称任务不可达
## Findings
- 本轮无新增结论
MD
OUT="$(bash "$AVAIL" "$P7" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 10 "规格面 Requirements 小节豁免（防规则文案自触发）"
else
  bad 10 "规格面豁免失效（rc=$RC）"
fi

# ─── AS-11 多缺失路径只给一条证据 → FAIL（逐 token 覆盖，审计 P1-3）───
P8="$REPO/.selftest/p8"; mkstate "$P8" '{}'
bash "$PROBE" --path docs/trash-report.md --plan-dir "$P8" --repo "$REPO" >/dev/null 2>&1
RID8="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["evidence_faces"][-1]["id"])' "$P8/plan-state.json" 2>/dev/null || true)"
printf '调研结论：docs/trash-report.md 与 docs/never-existed.md 均不存在，无法调研 [hist:%s]，终止。\n' "$RID8" > "$P8/progress.md"
OUT="$(bash "$AVAIL" "$P8" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'never-existed'; then
  ok 11 "多缺失路径仅一证 → FAIL（逐 token 覆盖）"
else
  bad 11 "多缺失路径被一证放行（rc=$RC）"
fi

# ─── AS-12 小语料（5 条）阈值可满足（审计 P1-4/F5）───
PROJ2="$ROOT/proj2"; mkdir -p "$PROJ2"
for i in $(seq 1 5); do printf 'c/b%s.md\tnarrative\tkw\tfiction\n' "$i"; done > "$PROJ2/.source-registry.tsv"
PS2="$ROOT/ps2"; mkstate "$PS2" '{"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"local:y:2"},{"claim":"c","source":"local:z:3"},{"claim":"d","source":"https://e.com"},{"claim":"e","source":"https://e.com/2"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}]}'
python3 - "$PS2/plan-state.json" <<'PY2'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for i in range(5): d["research"].append({"claim":f"c{i}","source":f"corpus:c/b{i+1}.md:1"})
for i in range(10): d["research"].append({"claim":f"n{i}","source":f"https://example.com/{i}"})
json.dump(d,open(p,"w"),ensure_ascii=False)
PY2
OUT="$(RESEARCH_FOOTING_ROOT="$PROJ2" bash "$RF" "$PS2" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS F5'; then
  ok 12 "小语料 5 条 → 阈值可满足（PASS F5）"
else
  bad 12 "小语料阈值不可满足（rc=$RC）"
fi

# ─── AS-13 伪造 UNREACHABLE（空壳无形状）→ 不得豁免 F4（审计 P1-4）───
PF2="$ROOT/pf2"; mkstate "$PF2" '{"requirements":[{"text":"补齐接口对接"}],"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"history:abc:x"},{"claim":"c","source":"corpus:c:1"},{"claim":"d","source":"https://example.com/a"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}],"evidence_faces":[{"id":"n1","face":"availability","target":"network","status":"UNREACHABLE"}]}'
OUT="$(bash "$RF" "$PF2" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F4'; then
  ok 13 "空壳 UNREACHABLE（无 probe 形状）→ 不豁免 F4"
else
  bad 13 "空壳证据绕过了 F4（rc=$RC）"
fi

# ─── AS-14 绝对路径缺失 + 中止判词 → FAIL A9（绝对路径边界）───
P9="$REPO/.selftest/p9"; mkstate "$P9" '{}'
printf '调研结论：/no/such/dir/x.md 无法调研，终止。\n' > "$P9/progress.md"
OUT="$(bash "$AVAIL" "$P9" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A9 路径缺失推诿'; then
  ok 14 "绝对路径缺失 + 中止判词 → FAIL A9"
else
  bad 14 "绝对路径未触发 A9（rc=$RC）"
fi


# ─── AS-15 同一语料重复引用不得凑数（F5 去重覆盖，优化2）───
PROJ3="$ROOT/proj3"; mkdir -p "$PROJ3"
for i in 1 2 3; do printf 'c/book%s.md\tnarrative\tkw\tfiction\n' "$i"; done > "$PROJ3/.source-registry.tsv"
PS3="$ROOT/ps3"; mkstate "$PS3" '{"research":[{"claim":"a","source":"local:x:1"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}]}'
python3 - "$PS3/plan-state.json" <<'PY3'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for i in range(10): d["research"].append({"claim":f"s{i}","source":"corpus:c/book1.md:1"})
for i in range(10): d["research"].append({"claim":f"n{i}","source":f"https://e.com/{i}"})
json.dump(d,open(p,"w"),ensure_ascii=False)
PY3
OUT="$(RESEARCH_FOOTING_ROOT="$PROJ3" bash "$RF" "$PS3" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F5.*覆盖不足'; then
  ok 15 "同一语料重复引用 10 次 → 仍 FAIL F5（去重覆盖）"
else
  bad 15 "重复引用凑数未被识别（rc=$RC）"
fi

# ─── AS-16 数据量硬门：条目网络占比低但网络字节 ≥50% → PASS ───
P10="$ROOT/p10"; mkstate "$P10" '{"requirements":[{"text":"补齐接口对接"}],"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"local:y:2"},{"claim":"c","source":"local:z:3"},{"claim":"d","source":"https://e.com"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}]}'
printf '{"local":{"hits":1,"bytes":20,"ms":100},"history":{"hits":0,"bytes":0,"ms":0},"network":{"hits":1,"bytes":80,"ms":400},"corpus":{"hits":0,"bytes":0,"ms":0}}\n' > "$P10/research-volume.json"
OUT="$(bash "$RF" "$P10" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS F4: 网络数据量'; then
  ok 16 "数据量硬门：字节 80/100 → PASS（条目仅 1/4）"
else
  bad 16 "数据量硬门未生效（rc=$RC）"
fi

# ─── AS-17 数据量硬门：条目网络占比高但网络字节 <50% → FAIL（数据量优先）───
P11="$ROOT/p11"; mkstate "$P11" '{"requirements":[{"text":"补齐接口对接"}],"research":[{"claim":"a","source":"local:x:1"},{"claim":"b","source":"https://e.com/1"},{"claim":"c","source":"https://e.com/2"},{"claim":"d","source":"https://e.com/3"}],"resources":[{"id":"R1","locator":"'"$LOC"'"}]}'
printf '{"local":{"hits":1,"bytes":90,"ms":100},"history":{"hits":0,"bytes":0,"ms":0},"network":{"hits":3,"bytes":10,"ms":400},"corpus":{"hits":0,"bytes":0,"ms":0}}\n' > "$P11/research-volume.json"
OUT="$(bash "$RF" "$P11" 2>&1)"; RC=$?
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'FAIL F4.*字节'; then
  ok 17 "数据量硬门：字节 10/100 → FAIL（即使条目 3/4 为网络）"
else
  bad 17 "条目计数仍压过数据量（rc=$RC）"
fi


printf 'Total: %d PASS=%d FAIL=%d SKIP=%d\n' "$((PASS+FAIL+SKIP))" "$PASS" "$FAIL" "$SKIP"
exit $((FAIL > 0))
