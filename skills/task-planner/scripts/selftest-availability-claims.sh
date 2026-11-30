#!/usr/bin/env bash
# selftest-availability-claims.sh — 可用性断言证据门行为回归（2026-11-30 task-avail-claim-gate）
#
# 守护对象（行为级，非静态文本锚）:
#   AC-01..05 probe-channel.sh：注册表列举 / REACHABLE / UNREACHABLE / NO_CREDENTIAL / NO_RECIPE
#   AC-06..13 check-availability-claims.sh：正例 / 无锚 / 无记录 / 事故形态 scope 越级 /
#            假阳性豁免 / 存量 legacy / warn 档不阻断 / mutation 翻转（负控制）
#   AC-14     check-complete.sh 终验真链：坏例拒交付
#   AC-15     registry 自登记（selftest-registry.tsv 双向配对）
# 判据: 全部 PASS 时末行 `Total: PASS=<n> FAIL=0`；任一 FAIL → exit 1。
# 依赖: bash + python3（夹具 plan-state.json 生成）。只读技能源码，不修改任何仓内文件。
set -uo pipefail

SD="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL="$(cd "$SD/.." && pwd)"
PROBE="$SD/probe-channel.sh"
GATE="$SD/check-availability-claims.sh"
COMPLETE="$SD/check-complete.sh"
REGISTRY="$SD/selftest-registry.tsv"
SELF="$(basename "${BASH_SOURCE[0]}")"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'AC-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'AC-%s FAIL %s\n' "$1" "$2"; }

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

# ── 夹具生成：最小合法 plan-state.json（含可选 evidence_faces 记录）──────────────
mkplan() { # $1=dir [$2=target $3=status $4=scope]
  local d="$1"
  mkdir -p "$d"
  T="${2:-}" S="${3:-}" SC="${4:-session}" python3 - "$d" <<'PY'
import json, os, sys
d = sys.argv[1]
recs = []
if os.environ.get("T"):
    recs.append({"id": "avail-x", "face": "availability", "target": os.environ["T"],
                 "method": "fixture-probe --check",
                 "anchor": "rc=1;ts=2026-12-01T00:00:00Z;scope=%s;out_sha=deadbeef;out_lines=1" % os.environ.get("SC", "session"),
                 "status": os.environ.get("S", "UNREACHABLE")})
doc = {"schema_version": 1, "task_id": os.path.basename(d) or "fixture", "plan_tier": "standard",
       "execution_lane": "L1", "created_at": "2026-12-01T00:00:00Z", "updated_at": "2026-12-01T00:00:00Z",
       "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [], "audits": [],
       "delegations": [], "tags": [], "evidence_faces": recs}
open(os.path.join(d, "plan-state.json"), "w", encoding="utf-8").write(json.dumps(doc, ensure_ascii=False))
PY
}

run_gate() { # $1=dir $2=mode → sets OUT/RC
  OUT="$(bash "$GATE" "$1" "$2" 2>&1)"; RC=$?
}

# ── AC-01 注册表列举 ─────────────────────────────────────────────────────────
REG="$WORK/probes.tsv"
{
  printf 'channel\tprobe_cmd\texpect\tscope\trequire_env\tnotes\n'
  printf 'svc-ok\texit 0\tok\tsession\t\tfixture\n'
  printf 'svc-fail\techo boom; exit 7\tfail\tsession\t\tfixture\n'
  printf 'svc-auth\techo hi\tany\tglobal\tAC_FAKE_KEY\tfixture\n'
} > "$REG"
out="$(TASK_PROBE_REGISTRY=$REG bash "$PROBE" --list 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'svc-auth'; then ok 01 "注册表列举含 svc-auth"; else bad 01 "列举失败 rc=$rc out=$out"; fi

# ── AC-02 REACHABLE + 记录落盘 ───────────────────────────────────────────────
P1="$WORK/p1"; mkplan "$P1"
out="$(TASK_PROBE_REGISTRY=$REG bash "$PROBE" --channel svc-ok --plan-dir "$P1" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'state=REACHABLE' \
   && python3 -c "import json,sys;d=json.load(open('$P1/plan-state.json'));sys.exit(0 if any(x.get('status')=='REACHABLE' and x.get('face')=='availability' for x in d['evidence_faces']) else 1)"; then
  ok 02 "REACHABLE 并写 evidence_faces"
else bad 02 "REACHABLE 路径异常 rc=$rc out=$out"; fi

# ── AC-03 UNREACHABLE ───────────────────────────────────────────────────────
out="$(TASK_PROBE_REGISTRY=$REG bash "$PROBE" --channel svc-fail --plan-dir "$P1" 2>&1)"; rc=$?
if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'state=UNREACHABLE'; then ok 03 "UNREACHABLE 判定 rc=1"; else bad 03 "UNREACHABLE 路径异常 rc=$rc"; fi

# ── AC-04 NO_CREDENTIAL（require_env 缺失，不执行 probe_cmd）─────────────────
out="$(env -u AC_FAKE_KEY TASK_PROBE_REGISTRY=$REG bash "$PROBE" --channel svc-auth --plan-dir "$P1" 2>&1)"; rc=$?
if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'state=NO_CREDENTIAL'; then ok 04 "缺凭证判 NO_CREDENTIAL（非不可用）"; else bad 04 "NO_CREDENTIAL 路径异常 rc=$rc out=$out"; fi

# ── AC-05 NO_RECIPE（注册表无此渠道）→ rc2，不得静默 ─────────────────────────
out="$(TASK_PROBE_REGISTRY=$REG bash "$PROBE" --channel nonexistent --plan-dir "$P1" 2>&1)"; rc=$?
if [ "$rc" -eq 2 ] && printf '%s' "$out" | grep -q 'NO_RECIPE'; then ok 05 "缺配方显式 NO_RECIPE rc=2"; else bad 05 "NO_RECIPE 路径异常 rc=$rc"; fi

# ── AC-06 正例：session 证据 + 显式限定 → PASS ───────────────────────────────
P2="$WORK/p2"; mkplan "$P2" browser UNREACHABLE session
printf '## Actions\n- 本会话浏览器通道不可用，已改用 WebFetch 替代抓取 [avail:browser]\n' > "$P2/progress.md"
run_gate "$P2" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then ok 06 "正例 PASS"; else bad 06 "正例未 PASS rc=$RC out=$OUT"; fi

# ── AC-07 负控制：删锚 → 必须翻 FAIL（判据敏感性）────────────────────────────
P3="$WORK/p3"; cp -r "$P2" "$P3"
sed -i 's/ \[avail:browser\]//' "$P3/progress.md"
run_gate "$P3" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then ok 07 "mutation 去锚 → FAIL A1（负控制有效）"; else bad 07 "负控制未翻转 rc=$RC"; fi

# ── AC-08 锚指向不存在的记录 → FAIL A2 ─────────────────────────────────────
P4="$WORK/p4"; mkplan "$P4"
printf '## Actions\n- 接口不可用 [avail:ghost]\n' > "$P4/progress.md"
run_gate "$P4" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A2'; then ok 08 "无记录锚 FAIL A2"; else bad 08 "A2 未触发 rc=$RC"; fi

# ── AC-09 事故形态：session 证据 + 全局判词 → FAIL A5 ────────────────────────
P5="$WORK/p5"; mkplan "$P5" browser UNREACHABLE session
printf '## Actions\n- 浏览器不可用，改用 WebFetch 顶替完成调研 [avail:browser]\n' > "$P5/progress.md"
run_gate "$P5" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then ok 09 "事故形态 scope 越级 → FAIL A5"; else bad 09 "A5 未触发 rc=$RC out=$OUT"; fi

# ── AC-10 假阳性豁免：条款引用/代码围栏 → PASS(no-claim) ────────────────────
P6="$WORK/p6"; mkplan "$P6"
{ printf '# Findings\nRule 97.2：一切「不可用/不支持」判词须附证据链。\n'
  printf '> 单通道失败 ≠ 通道不可用\n'
  printf '```bash\necho "不可用/被阻塞"\n```\n'; } > "$P6/findings.md"
run_gate "$P6" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then ok 10 "条款引用/围栏不误报"; else bad 10 "假阳性 rc=$RC out=$OUT"; fi

# ── AC-11 存量 legacy（无 plan-state.json）→ SKIP ───────────────────────────
P7="$WORK/p7"; mkdir -p "$P7"; printf '## Actions\n- 接口不可用\n' > "$P7/progress.md"
run_gate "$P7" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'legacy'; then ok 11 "legacy 计划 SKIP 放行"; else bad 11 "legacy 处理异常 rc=$RC"; fi

# ── AC-12 warn 档：判出缺口但不阻断 ─────────────────────────────────────────
run_gate "$P5" --warn
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'A5'; then ok 12 "warn 档打印缺口但 rc=0"; else bad 12 "warn 档语义异常 rc=$RC"; fi

# ── AC-13 fail-closed 负断言：UNVERIFIED 支撑阻塞判词 → FAIL A6 ──────────────
P8="$WORK/p8"; mkplan "$P8" api UNVERIFIED global
printf '## Actions\n- 发布接口未验证，任务阻塞无法继续 [avail:api]\n' > "$P8/progress.md"
run_gate "$P8" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A6'; then ok 13 "UNVERIFIED 不得支撑阻塞判词"; else bad 13 "A6 未触发 rc=$RC"; fi

# ── AC-14 check-complete 真链：坏例拒交付 ───────────────────────────────────
P9="$WORK/p9"; mkplan "$P9" browser UNREACHABLE session
printf '## Phase 状态\n- [x] P1\n' > "$P9/task_plan.md"
# 断言写在 progress.md（执行记录面）——task_plan.md 是规格面，不由本门扫描
printf '## Actions\n- 浏览器不可用，用 WebFetch 顶替 [avail:browser]\n' > "$P9/progress.md"
out="$(bash "$COMPLETE" "$P9/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'AVAILABILITY-CLAIM GATE FAILED'; then ok 14 "终验真链拒交付"; else bad 14 "终验未拒 rc=$rc out=$(printf '%s' "$out" | head -3)"; fi

# ── AC-15 registry 自登记（双向配对）────────────────────────────────────────
if [ -f "$REGISTRY" ] && awk -F'\t' -v s="$SELF" 'NR>1 && $1==s {found=1} END{exit !found}' "$REGISTRY"; then
  ok 15 "selftest-registry.tsv 已登记"
else
  bad 15 "selftest-registry.tsv 未登记 $SELF"
fi

# ── AC-16/17 纠正消费（复用 UserPromptSubmit 体，不新增 hook）────────────────
_hook="$SD/zcode-userpromptsubmit.sh"
if [ -f "$_hook" ]; then
  # hook 用 <cwd>/plans/*/task_plan.md 兜底解析计划 → fixture 必须放进 plans/ 结构下
  P11="$WORK/proj/plans/t-cor"; mkdir -p "$P11"
  printf '# Task Plan\nfixture\n' > "$P11/task_plan.md"; mkplan "$P11"
  o1="$(printf '{"cwd":"%s","session_id":"ac","prompt":"方向性错误，还是不行"}' "$WORK/proj" | bash "$_hook" 2>/dev/null || true)"
  o2="$(printf '{"cwd":"%s","session_id":"ac","prompt":"完全错误，你又搞错了"}' "$WORK/proj" | bash "$_hook" 2>/dev/null || true)"
  if printf '%s' "$o1" | grep -q 'correction#1'; then ok 16 "第 1 次纠正登记 correction#1"; else bad 16 "首次纠正未登记 out=$(printf '%s' "$o1" | head -c 120)"; fi
  if printf '%s' "$o2" | grep -q 'CORRECTION-GATE' && grep -q 'correction#2' "$P11/plan-state.json"; then
    ok 17 "第 2 次纠正注入强制复述块并落 CORR-2"
  else bad 17 "第 2 次纠正未注入/未落盘"; fi
else
  bad 16 "zcode-userpromptsubmit.sh 缺失"
  bad 17 "zcode-userpromptsubmit.sh 缺失"
fi

# ── AC-18 判词与证据矛盾：探测 REACHABLE 却写不可用 → FAIL A7 ────────────────
P12="$WORK/p12"; mkplan "$P12" api REACHABLE global
printf '## Actions\n- 接口不可用，跳过 [avail:api]\n' > "$P12/progress.md"
run_gate "$P12" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A7'; then ok 18 "REACHABLE 却称不可用 → FAIL A7"; else bad 18 "A7 未触发 rc=$RC"; fi

# ── AC-19/20 回复面扫描（Stop stdin 早捕获 + EXIT trap，早退路径回归）──────────
# 约束：夹具必须位于 mktemp 下的 plans/<task>/ 形态（触发 probe 写入），不得写仓库 examples/。
RSP_ROOT="$WORK/plans-rsp"
RSP_PLAN="$RSP_ROOT/plans/t1"
mkdir -p "$RSP_PLAN"
cat > "$RSP_PLAN/task_plan.md" <<'MD'
# Task Plan
## Phase 1: fixture
- **Status:** complete
MD
cat > "$RSP_PLAN/progress.md" <<'MD'
## Actions
- 本会话浏览器 attach 失败，已改用 WebFetch 替代 [avail:browser-iab]
MD
python3 - "$RSP_PLAN/plan-state.json" <<'PY'
import json, sys
doc = {
  "schema_version": 1, "task_id": "t1", "plan_tier": "standard", "execution_lane": "L1",
  "created_at": "2026-12-01T00:00:00Z", "updated_at": "2026-12-01T00:00:00Z",
  "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [], "audits": [],
  "delegations": [], "tags": [],
  "evidence_faces": [{
    "face": "availability", "target": "browser-iab",
    "method": "playwright attach --check",
    "anchor": "rc=1;ts=2026-12-01T00:00:00Z;scope=session;out_sha=deadbeef;out_lines=1",
    "status": "UNREACHABLE"
  }]
}
open(sys.argv[1], "w", encoding="utf-8").write(json.dumps(doc, ensure_ascii=False))
PY

# AC-19：负例——回复无锚，早退路径仍须写 probe 且输出 [avail-response] WARN
rm -f "$RSP_PLAN/.stop-payload-probe"
out19="$(printf '{"response":"浏览器不可用"}' | bash "$COMPLETE" "$RSP_PLAN/task_plan.md" 2>&1)"; rc19=$?
probe19=""
[ -f "$RSP_PLAN/.stop-payload-probe" ] && probe19="$(cat "$RSP_PLAN/.stop-payload-probe")"
if printf '%s' "$out19" | grep -q '\[avail-response\] WARN' \
   && printf '%s' "$probe19" | grep -qE '^stdin=[0-9]+ keys=.* key=response len=[0-9]+$'; then
  ok 19 "早退路径仍写 probe+WARN（${probe19} rc=$rc19）"
else
  bad 19 "early-exit probe/WARN 缺失 rc=$rc19 probe=[$probe19] out=$(printf '%s' "$out19" | tail -2 | tr '\n' ' ')"
fi

# AC-20：正例——回复带锚，不得出现 [avail-response] WARN，但 probe 仍写入
rm -f "$RSP_PLAN/.stop-payload-probe"
out20="$(printf '{"response":"本会话浏览器 attach 失败 [avail:browser-iab]"}' | bash "$COMPLETE" "$RSP_PLAN/task_plan.md" 2>&1)"; rc20=$?
probe20=""
[ -f "$RSP_PLAN/.stop-payload-probe" ] && probe20="$(cat "$RSP_PLAN/.stop-payload-probe")"
if ! printf '%s' "$out20" | grep -q '\[avail-response\] WARN' \
   && printf '%s' "$probe20" | grep -qE '^stdin=[0-9]+ keys=.* key=response len=[0-9]+$'; then
  ok 20 "锚定正例无 WARN 且 probe ${probe20}"
else
  bad 20 "anchored response 异常 rc=$rc20 probe=[$probe20] has_warn=$(printf '%s' "$out20" | grep -c '\[avail-response\] WARN' || true)"
fi

printf 'Total: PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
