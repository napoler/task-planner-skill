#!/usr/bin/env bash
# selftest-availability-claims.sh — 可用性断言证据门行为回归（2026-11-30 task-avail-claim-gate）
#
# 守护对象（行为级，非静态文本锚）:
#   AC-01..05 probe-channel.sh：注册表列举 / REACHABLE / UNREACHABLE / NO_CREDENTIAL / NO_RECIPE
#   AC-06..13 check-availability-claims.sh：正例 / 无锚 / 无记录 / 事故形态 scope 越级 /
#            假阳性豁免 / 存量 legacy / warn 档不阻断 / mutation 翻转（负控制）
#   AC-14     check-complete.sh 终验真链：坏例拒交付
#   AC-15     registry 自登记（selftest-registry.tsv 双向配对）
#   AC-16..17 纠正消费（UserPromptSubmit）
#   AC-18     REACHABLE 却称不可用 → FAIL A7
#   AC-19..20 回复面扫描（Stop stdin）早退路径
#   AC-21..30 硬化增补（2026-11-30 本轮）
# 判据: 全部 PASS 时末行 `Total: PASS=<n> FAIL=0`；任一 FAIL → exit 1。
# 依赖: bash + python3（夹具 plan-state.json 生成）。只读技能源码，不修改任何仓内文件。
set -uo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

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
mkplan() { # $1=dir [$2=target $3=status $4=scope] [$5=anchor_extra_fields]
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

# ── AC-06 正例：session 锚 [avail:x|session] + session 证据 → PASS ───────────
P2="$WORK/p2"; mkplan "$P2" browser UNREACHABLE session
printf '## Actions\n- 浏览器通道不可用，已改用 WebFetch 替代抓取 [avail:browser|session]\n' > "$P2/progress.md"
run_gate "$P2" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then ok 06 "session锚+session证据 PASS"; else bad 06 "正例未 PASS rc=$RC out=$OUT"; fi

# ── AC-07 负控制：删锚 → 必须翻 FAIL（判据敏感性）────────────────────────────
P3="$WORK/p3"; cp -r "$P2" "$P3"
sed -i -E 's/ \[avail:browser(\|session)?\]//' "$P3/progress.md"
run_gate "$P3" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then ok 07 "mutation 去锚 → FAIL A1（负控制有效）"; else bad 07 "负控制未翻转 rc=$RC"; fi

# ── AC-08 锚指向不存在的记录 → FAIL A2 ─────────────────────────────────────
P4="$WORK/p4"; mkplan "$P4"
printf '## Actions\n- 接口不可用 [avail:ghost]\n' > "$P4/progress.md"
run_gate "$P4" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A2'; then ok 08 "无记录锚 FAIL A2"; else bad 08 "A2 未触发 rc=$RC"; fi

# ── AC-09 事故形态：全局锚 + session 证据 → FAIL A5（结构化判定）────────────
P5="$WORK/p5"; mkplan "$P5" browser UNREACHABLE session
printf '## Actions\n- 浏览器不可用，改用 WebFetch 顶替完成调研 [avail:browser]\n' > "$P5/progress.md"
run_gate "$P5" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then ok 09 "全局锚+session证据 → FAIL A5"; else bad 09 "A5 未触发 rc=$RC out=$OUT"; fi

# ── AC-10 假阳性豁免（写到扫描面 progress.md，同夹具两态 mutation）────────────
P6="$WORK/p6"; mkplan "$P6"
{ printf '# Actions\n'
  printf 'Rule 97.2：一切「不可用/不支持」判词须附证据链。\n'
  printf '> 单通道失败 ≠ 通道不可用\n'
  printf '```bash\necho "不可用/被阻塞"\n```\n'
  printf '~~~\n连接失败 command not found\n~~~\n'
  printf '    # 缩进代码块\n    接口不可用\n'; } > "$P6/progress.md"
run_gate "$P6" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  # 同夹具两态：追加一条真断言无锚 → 必须翻 FAIL
  printf '\n- 接口不可用，无法继续\n' >> "$P6/progress.md"
  run_gate "$P6" --enforce
  if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then
    ok 10 "豁免面 no-claim + 同夹具真断言翻 FAIL A1（两态）"
  else bad 10 "同夹具两态 mutation 未翻 FAIL rc=$RC out=$OUT"; fi
else bad 10 "豁免面假阳性 rc=$RC out=$OUT"; fi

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
- 浏览器 attach 失败，已改用 WebFetch 替代 [avail:browser-iab|session]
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

_rsp_probe_path_for() { # $1=sid - mirror check-complete.sh N1-A dir selection
  local sid clean tmpbase p_uid p_mode my_uid dname
  sid="${1:-default}"
  clean="$(printf '%s' "$sid" | tr -cd 'A-Za-z0-9_-')"
  [ -n "$clean" ] || clean="default"
  tmpbase="${TMPDIR:-/tmp}"
  dname="task-planner-stop-probe"
  p_uid="$(stat -c %u "$tmpbase" 2>/dev/null || stat -f %u "$tmpbase" 2>/dev/null || echo "")"
  p_mode="$(stat -c %a "$tmpbase" 2>/dev/null || stat -f %Lp "$tmpbase" 2>/dev/null || echo "")"
  my_uid="$(id -u 2>/dev/null || echo "")"
  case "$p_mode" in
    *[2367])
      if [ -n "$p_uid" ] && [ -n "$my_uid" ] && [ "$p_uid" != "$my_uid" ]; then
        dname="task-planner-stop-probe-${my_uid}"
      fi
      ;;
  esac
  printf '%s/%s/%s.probe' "$tmpbase" "$dname" "$clean"
}

# AC-19：负例——回复无锚，早退路径仍须写 probe 且输出 [avail-response] WARN
_sid19="ac19-$$"
_probe19_path="$(_rsp_probe_path_for "$_sid19")"
rm -f "$_probe19_path"
out19="$(printf '{"response":"浏览器不可用"}' | CLAUDE_SESSION_ID="$_sid19" bash "$COMPLETE" "$RSP_PLAN/task_plan.md" 2>&1)"; rc19=$?
probe19=""
[ -f "$_probe19_path" ] && probe19="$(cat "$_probe19_path")"
if printf '%s' "$out19" | grep -q '\[avail-response\] WARN' \
   && printf '%s' "$probe19" | grep -qE '^stdin=[0-9]+ (state=[^ ]+ )?keys=.* key=response len=[0-9]+$'; then
  ok 19 "早退路径仍写 probe+WARN（${probe19} rc=$rc19）"
else
  bad 19 "early-exit probe/WARN 缺失 rc=$rc19 probe=[$probe19] path=$_probe19_path out=$(printf '%s' "$out19" | tail -2 | tr '\n' ' ')"
fi

# AC-20：正例+mutation——回复带锚不 WARN；删锚必 FAIL；删记录必 FAIL
_sid20="ac20-$$"
_probe20_path="$(_rsp_probe_path_for "$_sid20")"
rm -f "$_probe20_path"
out20="$(printf '{"response":"浏览器 attach 失败 [avail:browser-iab|session]"}' | CLAUDE_SESSION_ID="$_sid20" bash "$COMPLETE" "$RSP_PLAN/task_plan.md" 2>&1)"; rc20=$?
probe20=""
[ -f "$_probe20_path" ] && probe20="$(cat "$_probe20_path")"
if ! printf '%s' "$out20" | grep -q '\[avail-response\] WARN' \
   && printf '%s' "$probe20" | grep -qE '^stdin=[0-9]+ (state=[^ ]+ )?keys=.* key=response len=[0-9]+$'; then
  # mutation1: 删锚（仍含触发词）→ 必须 WARN
  out20m1="$(printf '{"response":"浏览器不可用"}' | CLAUDE_SESSION_ID="$_sid20" bash "$COMPLETE" "$RSP_PLAN/task_plan.md" 2>&1)"
  # mutation2: 删记录（保留锚）→ 必须 WARN
  P20b="$WORK/plans-rsp2/plans/t1b"; mkdir -p "$P20b"
  cp "$RSP_PLAN/task_plan.md" "$P20b/task_plan.md"
  printf '## Actions\n- 浏览器 attach 失败 [avail:browser-iab|session]\n' > "$P20b/progress.md"
  python3 - "$P20b/plan-state.json" <<'PY2'
import json, sys
doc = {"schema_version":1,"task_id":"t1b","plan_tier":"standard","execution_lane":"L1",
       "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
       "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],"evidence_faces":[]}
open(sys.argv[1],"w",encoding="utf-8").write(json.dumps(doc))
PY2
  out20m2="$(printf '{"response":"浏览器不可用 [avail:browser-iab|session]"}' | CLAUDE_SESSION_ID="${_sid20}b" bash "$COMPLETE" "$P20b/task_plan.md" 2>&1)"
  if printf '%s' "$out20m1" | grep -q '\[avail-response\] WARN' \
     && printf '%s' "$out20m2" | grep -q '\[avail-response\] WARN'; then
    ok 20 "锚定正例无 WARN + 删锚/删记录 mutation 均 WARN"
  else
    bad 20 "mutation 未翻转 m1=$(printf '%s' "$out20m1" | grep -c '\[avail-response\] WARN' || true) m2=$(printf '%s' "$out20m2" | grep -c '\[avail-response\] WARN' || true)"
  fi
else
  bad 20 "anchored response 异常 rc=$rc20 probe=[$probe20] has_warn=$(printf '%s' "$out20" | grep -c '\[avail-response\] WARN' || true)"
fi

# ── AC-21 UNVERIFIED + 能力否定（GLOBAL）→ FAIL A6 ──────────────────────────
P21="$WORK/p21"; mkplan "$P21" api UNVERIFIED global
printf '## Actions\n- 接口不可用，无法调用 [avail:api]\n' > "$P21/progress.md"
run_gate "$P21" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A6'; then ok 21 "UNVERIFIED+能力否定 → FAIL A6"; else bad 21 "A6 未触发 rc=$RC out=$OUT"; fi

# ── AC-22 NO_CREDENTIAL + 能力否定「不可用」→ FAIL A6 ────────────────────────
P22="$WORK/p22"; mkplan "$P22" api NO_CREDENTIAL session
printf '## Actions\n- 接口不可用 [avail:api]\n' > "$P22/progress.md"
run_gate "$P22" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A6'; then ok 22 "NO_CREDENTIAL+不可用 → FAIL A6"; else bad 22 "A6 未触发 rc=$RC out=$OUT"; fi

# ── AC-23 NO_CREDENTIAL + 凭证缺失表述 → PASS（429不再是能力词）─────────────
P23="$WORK/p23"; mkplan "$P23" api NO_CREDENTIAL session
printf '## Actions\n- 接口返回 429 无权限，凭证缺失，已改用降级方案 [avail:api]\n' > "$P23/progress.md"
run_gate "$P23" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then ok 23 "NO_CREDENTIAL+凭证表述 PASS(429非能力词)"; else bad 23 "应 PASS rc=$RC out=$OUT"; fi

# ── AC-24 锚借用负例：无锚断言 + 下一行锚 → FAIL A1 ─────────────────────────
P24="$WORK/p24"; mkplan "$P24" browser UNREACHABLE session
cat > "$P24/progress.md" <<'MD'
## Actions
- 浏览器不可用，无法继续
- attach 失败，已降级 [avail:browser|session]
MD
run_gate "$P24" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then ok 24 "无锚断言借用下一行锚 → FAIL A1"; else bad 24 "锚借用未拦 rc=$RC out=$OUT"; fi

# ── AC-25 散文不影响判定：本会话字样+全局锚+session记录仍A5；|session锚则PASS ─
P25="$WORK/p25"; mkplan "$P25" browser UNREACHABLE session
printf '## Actions\n- 本会话 attach 失败，浏览器不可用 [avail:browser]\n' > "$P25/progress.md"
run_gate "$P25" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  P25b="$WORK/p25b"; mkplan "$P25b" browser UNREACHABLE session
  cat > "$P25b/progress.md" <<'MD'
## Actions
- 本会话 attach 失败，
  浏览器通道不可用 [avail:browser|session]
MD
  run_gate "$P25b" --enforce
  if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then ok 25 "散文不豁免:全局锚A5 + |session锚PASS"; else bad 25 "|session锚应 PASS rc=$RC out=$OUT"; fi
else bad 25 "散文豁免应被忽略却未拦 rc=$RC out=$OUT"; fi

# ── AC-26 非 object plan-state → rc=2 且 stdout 含 ERROR ─────────────────────
P26="$WORK/p26"; mkdir -p "$P26"
printf '[]\n' > "$P26/plan-state.json"
printf '## Actions\n- 接口不可用 [avail:api]\n' > "$P26/progress.md"
run_gate "$P26" --enforce
if [ "$RC" -eq 2 ] && printf '%s' "$OUT" | grep -q 'ERROR'; then ok 26 "非 object plan-state → rc=2+ERROR"; else bad 26 "rc/ERROR 不符 rc=$RC out=$OUT"; fi

# ── AC-27 A3 证据强度：缺 out_sha/ts/scope/rc → FAIL A3 ─────────────────────
P27="$WORK/p27"; mkdir -p "$P27"
python3 - "$P27/plan-state.json" <<'PY'
import json, sys
doc = {"schema_version":1,"task_id":"p27","plan_tier":"standard","execution_lane":"L1",
       "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
       "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],
       "evidence_faces":[{"id":"avail-x","face":"availability","target":"api","method":"probe",
                          "anchor":"rc=1;ts=2026-12-01T00:00:00Z;scope=session","status":"UNREACHABLE"}]}
open(sys.argv[1],"w",encoding="utf-8").write(json.dumps(doc))
PY
printf '## Actions\n- 接口不可用 [avail:api]\n' > "$P27/progress.md"
run_gate "$P27" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A3' && printf '%s' "$OUT" | grep -q 'out_sha'; then ok 27 "缺 out_sha → FAIL A3"; else bad 27 "A3 未触发 rc=$RC out=$OUT"; fi

# ── AC-28 词表扩容命中（中英）───────────────────────────────────────────────
P28="$WORK/p28"; mkplan "$P28" cli UNREACHABLE session
printf '## Actions\n- command not found，连接失败 [avail:cli]\n' > "$P28/progress.md"
run_gate "$P28" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then ok 28 "英文化词表命中并走 A5"; else bad 28 "词表扩容未命中 rc=$RC out=$OUT"; fi

# ── AC-29 (N5) reports 扫描真实性 + 深度边界 + mutation 自证 ─────────────────
# N5: AC-29 必须是真实断言：reports/sub/r.md 放无锚断言 → rc=1 A1；depth 3 文件不计入；
# mutation（禁用 reports 扫描）后 AC-29 的核心断言必须翻红。
P29="$WORK/p29"; mkplan "$P29"
mkdir -p "$P29/reports/sub" "$P29/reports/a/b/c"
# 深度2文件：真实无锚断言，应被扫描并触发 A1
cat > "$P29/reports/sub/r.md" <<'MD'
## Report
- 接口不可用
MD
# 深度3文件：若被扫描会产生另一条 A1；不应计入
cat > "$P29/reports/a/b/c.md" <<'MD'
## Deep
- 服务中断
MD
run_gate "$P29" --enforce
# 预期：只命中 depth<=2 的 r.md，一条 A1
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1' \
   && printf '%s' "$OUT" | grep -q 'r.md:2' \
   && ! printf '%s' "$OUT" | grep -q 'c.md'; then
  # mutation 自证：临时副本把 reports 扫描改成空（禁用递归），同一夹具必须不再 FAIL
  MUT_GATE="$WORK/check-availability-claims.mut.sh"
  cp "$GATE" "$MUT_GATE"
  python3 - "$MUT_GATE" <<'PYM'
import sys
p = sys.argv[1]
s = open(p).read()
old = (
    "    for root, dirs, files in os.walk(reports):\n"
    "        # N5: reports/ 下文件深度按相对 reports 的路径段数计（sub/r.md=2, a/b/c.md=3）。\n"
    "        # 深度>=3 的文件不计入；深度<=2 计入。\n"
    "        rel = os.path.relpath(root, reports)\n"
    "        depth = 0 if rel == \".\" else len(rel.split(os.sep))\n"
    "        if depth >= 2:\n"
    "            dirs[:] = []\n"
    "            continue\n"
    "        for f in sorted(files):\n"
    "            if f.endswith(\".md\"):\n"
    "                candidates.append(os.path.join(root, f))"
)
new = (
    "    for root, dirs, files in []:  # MUTATION: reports scan disabled\n"
    "        pass"
)
if old not in s:
    raise SystemExit('mutation anchor not found')
open(p, 'w').write(s.replace(old, new))
PYM
  MUT_OUT="$(bash "$MUT_GATE" "$P29" --enforce 2>&1)"; MUT_RC=$?
  # mutation 后 reports 断言应消失 → PASS(no-claim)
  if [ "$MUT_RC" -eq 0 ] && printf '%s' "$MUT_OUT" | grep -q 'no-claim'; then
    ok 29 "reports 真实A1 + depth3不计入 + mutation翻转自证"
  else
    bad 29 "mutation 自证未翻转 rc=$MUT_RC out=$(printf '%s' "$MUT_OUT" | tail -1)"
  fi
else
  bad 29 "reports扫描/深度边界异常 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-30 重复探测覆盖：id 优先，target 取 ts 最新 ──────────────────────────
P30="$WORK/p30"; mkdir -p "$P30"
python3 - "$P30/plan-state.json" <<'PY'
import json, sys
doc = {"schema_version":1,"task_id":"p30","plan_tier":"standard","execution_lane":"L1",
       "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
       "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],
       "evidence_faces":[
         {"id":"avail-api-old","face":"availability","target":"api","method":"probe-old",
          "anchor":"rc=1;ts=2026-12-01T00:00:00Z;scope=session;out_sha=aaaa;out_lines=1","status":"UNREACHABLE"},
         {"id":"avail-api-new","face":"availability","target":"api","method":"probe-new",
          "anchor":"rc=0;ts=2026-12-01T00:01:00Z;scope=global;out_sha=bbbb;out_lines=1","status":"REACHABLE"},
       ]}
open(sys.argv[1],"w",encoding="utf-8").write(json.dumps(doc))
PY
# 用 target 锚应取最新(REACHABLE) → A7；用旧 id 锚应取旧记录(UNREACHABLE+session) → A5
printf '## Actions\n- 接口不可用 [avail:api]\n' > "$P30/progress.md"
run_gate "$P30" --enforce
r1_rc=$RC; r1_out=$OUT
printf '## Actions\n- 接口不可用 [avail:avail-api-old]\n' > "$P30/progress.md"
run_gate "$P30" --enforce
r2_rc=$RC; r2_out=$OUT
if [ "$r1_rc" -eq 1 ] && printf '%s' "$r1_out" | grep -q 'A7' \
   && [ "$r2_rc" -eq 1 ] && printf '%s' "$r2_out" | grep -q 'A5'; then
  ok 30 "target取最新ts→A7; id精确取旧记录→A5"
else
  bad 30 "重复探测覆盖异常 r1=$r1_rc r2=$r2_rc out1=$(printf '%s' "$r1_out"|tail -1) out2=$(printf '%s' "$r2_out"|tail -1)"
fi

# ── AC-31..33 M7 正例：明确纠正形态必须登记 ─────────────────────────────────
_m7_hook="$SD/zcode-userpromptsubmit.sh"
if [ -f "$_m7_hook" ]; then
  M7P="$WORK/m7-pos"; mkdir -p "$M7P/plans/t1"
  printf '# Task Plan\nfixture\n' > "$M7P/plans/t1/task_plan.md"
  mkplan "$M7P/plans/t1"
  _m7_case=31
  for _m7p in "你这个方向性错误" "你完全错了，重做" "不是这样，方向错了"; do
    M7C="$WORK/m7p-$_m7_case"; cp -r "$M7P" "$M7C"
    _o="$(printf '{"cwd":"%s","session_id":"s1","prompt":%s}' "$M7C" "$(printf '%s' "$_m7p" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')" | bash "$_m7_hook" 2>/dev/null || true)"
    if printf '%s' "$_o" | grep -q 'correction#1'; then
      ok "$_m7_case" "M7正例登记 correction#1: $_m7p"
    else
      bad "$_m7_case" "M7正例未登记: $_m7p out=$(printf '%s' "$_o" | head -c 120)"
    fi
    _m7_case=$((_m7_case + 1))
  done

  # ── AC-34..37 M7 负例：元讨论/引用/围栏不得登记（cksum+行数证明零登记）────
  _m7_neg=(
    "你为什么说「不可用」这句话错了？"
    "解释一下为什么造谣是 P0 违规"
    "这段规则写错了是什么意思"
  )
  _m7n=34
  for _m7p in "${_m7_neg[@]}"; do
    M7N="$WORK/m7n-$_m7n"; cp -r "$M7P" "$M7N"
    _ps_before="$(cksum "$M7N/plans/t1/plan-state.json" | awk '{print $1,$2}')"
    _usl_before=0; [ -f "$M7N/plans/t1/user-session-log.md" ] && _usl_before="$(wc -l < "$M7N/plans/t1/user-session-log.md" | tr -d ' ')"
    _o="$(printf '{"cwd":"%s","session_id":"s1","prompt":%s}' "$M7N" "$(printf '%s' "$_m7p" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')" | bash "$_m7_hook" 2>/dev/null || true)"
    _ps_after="$(cksum "$M7N/plans/t1/plan-state.json" | awk '{print $1,$2}')"
    _usl_after=0; [ -f "$M7N/plans/t1/user-session-log.md" ] && _usl_after="$(wc -l < "$M7N/plans/t1/user-session-log.md" | tr -d ' ')"
    if ! printf '%s' "$_o" | grep -qE 'correction#|CORRECTION-GATE' \
       && [ "$_ps_before" = "$_ps_after" ] && [ "$_usl_before" = "$_usl_after" ]; then
      ok "$_m7n" "M7负例零登记 cksum $_ps_before==$_ps_after usl $_usl_before==$_usl_after: $_m7p"
    else
      bad "$_m7n" "M7负例误登记 ps $_ps_before->$_ps_after usl $_usl_before->$_usl_after: $_m7p"
    fi
    _m7n=$((_m7n + 1))
  done

  # AC-37 围栏负例（多行 prompt）
  M7N="$WORK/m7n-37"; cp -r "$M7P" "$M7N"
  _ps_before="$(cksum "$M7N/plans/t1/plan-state.json" | awk '{print $1,$2}')"
  _usl_before=0; [ -f "$M7N/plans/t1/user-session-log.md" ] && _usl_before="$(wc -l < "$M7N/plans/t1/user-session-log.md" | tr -d ' ')"
  _o="$(printf '{"cwd":"%s","session_id":"s1","prompt":"```\\n错了\\n```"}' "$M7N" | bash "$_m7_hook" 2>/dev/null || true)"
  _ps_after="$(cksum "$M7N/plans/t1/plan-state.json" | awk '{print $1,$2}')"
  _usl_after=0; [ -f "$M7N/plans/t1/user-session-log.md" ] && _usl_after="$(wc -l < "$M7N/plans/t1/user-session-log.md" | tr -d ' ')"
  if ! printf '%s' "$_o" | grep -qE 'correction#|CORRECTION-GATE' \
     && [ "$_ps_before" = "$_ps_after" ] && [ "$_usl_before" = "$_usl_after" ]; then
    ok "37" "M7负例零登记(围栏) cksum $_ps_before==$_ps_after usl $_usl_before==$_usl_after"
  else
    bad "37" "M7负例误登记(围栏) ps $_ps_before->$_ps_after usl $_usl_before->$_usl_after"
  fi
else
  bad "31" "zcode-userpromptsubmit.sh 缺失"
  bad "32" "zcode-userpromptsubmit.sh 缺失"
  bad "33" "zcode-userpromptsubmit.sh 缺失"
  bad "34" "zcode-userpromptsubmit.sh 缺失"
  bad "35" "zcode-userpromptsubmit.sh 缺失"
  bad "36" "zcode-userpromptsubmit.sh 缺失"
  bad "37" "zcode-userpromptsubmit.sh 缺失"
fi

# ── AC-38 M13 否定词扩容：子串安全词命中 → FAIL（有锚但 session scope 越级 A5）──
M13_POS=( "不可达" "连不通" "连不上" "挂掉" "挂了" "停了" "失效" "不可访问" )
m13_pos_ok=1
for w in "${M13_POS[@]}"; do
  Pm="$WORK/m13p-$(printf '%s' "$w" | md5sum | cut -c1-8)"; mkplan "$Pm" api UNREACHABLE session
  printf '## Actions\n- 接口%s [avail:api]\n' "$w" > "$Pm/progress.md"
  run_gate "$Pm" --enforce
  if [ "$RC" -ne 1 ]; then m13_pos_ok=0; bad 38 "M13 正例未命中: $w rc=$RC out=$OUT"; break; fi
done
[ "$m13_pos_ok" -eq 1 ] && ok 38 "M13 子串安全否定词正例全部命中(8)"

# ── AC-39 M13 词边界否定词命中 → FAIL ───────────────────────────────────────
M13_RE_POS=( "unreachable" "not reachable" "offline" "service is down" "HTTP 503" )
m13_re_ok=1
for w in "${M13_RE_POS[@]}"; do
  Pm="$WORK/m13r-$(printf '%s' "$w" | md5sum | cut -c1-8)"; mkplan "$Pm" api UNREACHABLE session
  printf '## Actions\n- API is %s [avail:api]\n' "$w" > "$Pm/progress.md"
  run_gate "$Pm" --enforce
  if [ "$RC" -ne 1 ]; then m13_re_ok=0; bad 39 "M13 词边界正例未命中: $w rc=$RC out=$OUT"; break; fi
done
[ "$m13_re_ok" -eq 1 ] && ok 39 "M13 词边界否定词正例全部命中(5)"

# ── AC-40 M13 负例：download/shutdown/breakdown/markdown/showdown 不得命中 ───
M13_NEG=( "download failed" "shutdown complete" "breakdown of tasks" "markdown render" "showdown" )
m13_neg_ok=1
for w in "${M13_NEG[@]}"; do
  Pm="$WORK/m13n-$(printf '%s' "$w" | md5sum | cut -c1-8)"; mkplan "$Pm" api UNREACHABLE session
  printf '## Actions\n- %s [avail:api]\n' "$w" > "$Pm/progress.md"
  run_gate "$Pm" --enforce
  # 无否定词命中 → no-claim PASS
  if [ "$RC" -ne 0 ] || ! printf '%s' "$OUT" | grep -q 'no-claim'; then
    m13_neg_ok=0; bad 40 "M13 负例误命中: $w rc=$RC out=$OUT"; break
  fi
done
[ "$m13_neg_ok" -eq 1 ] && ok 40 "M13 负例不误命中(5): download/shutdown/breakdown/markdown/showdown"

# ── AC-41 M3 负例：缩进代码行锚不可借用（列表内代码块变体）─────────────────────
P41="$WORK/p41"; mkplan "$P41" api UNREACHABLE session
# list content_col=2 ("- "), code block needs content_col+4=6 spaces
printf '## Actions\n- 接口不可用\n      [avail:api]\n' > "$P41/progress.md"
run_gate "$P41" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then ok 41 "M3 列表内缩进代码锚不借用 → A1"; else bad 41 "M3 列表内代码变体未拦 rc=$RC out=$OUT"; fi

# ── AC-42 M3 负例：fence内锚不可借用 ────────────────────────────────────────
P42="$WORK/p42"; mkplan "$P42" api UNREACHABLE session
cat > "$P42/progress.md" <<'MD'
## Actions
- 接口不可用
```
[avail:api]
```
MD
run_gate "$P42" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then ok 42 "M3 fence内锚不借用 → A1"; else bad 42 "M3 fence变体未拦 rc=$RC out=$OUT"; fi

# ── AC-43 M1 矩阵：NO_CREDENTIAL + GLOBAL_WORDS 全量拒绝（抽样）──────────────
m1_matrix_ok=1
for w in "不可用" "无法调用" "不支持" "没有替代" "接口不存在" "服务中断" "连接失败" "连不上" "不可达"; do
  Pm="$WORK/m1m-$(printf '%s' "$w" | md5sum | cut -c1-8)"; mkplan "$Pm" api NO_CREDENTIAL global
  printf '## Actions\n- 接口%s [avail:api]\n' "$w" > "$Pm/progress.md"
  run_gate "$Pm" --enforce
  if [ "$RC" -ne 1 ] || ! printf '%s' "$OUT" | grep -q 'A6'; then
    m1_matrix_ok=0; bad 43 "M1 矩阵漏判: NO_CREDENTIAL+$w rc=$RC out=$OUT"; break
  fi
done
[ "$m1_matrix_ok" -eq 1 ] && ok 43 "M1 矩阵：NO_CREDENTIAL 拒绝能力否定词(9样本)"

# ── AC-44 A: 英文否定词族全覆盖 A5 scope 检查（session 证据）────────────────────
# 判据：unreachable/not reachable/offline/down/503 + session 证据 → 各 rc=1 A5
_a44_ok=1
for _aw in "unreachable" "not reachable" "offline" "down" "503"; do
  P44="$WORK/a44-$(printf '%s' "$_aw" | tr ' ' '_')"; mkplan "$P44" api UNREACHABLE session
  printf '## Actions\n- API is %s [avail:api]\n' "$_aw" > "$P44/progress.md"
  run_gate "$P44" --enforce
  if [ "$RC" -ne 1 ] || ! printf '%s' "$OUT" | grep -q 'A5'; then
    _a44_ok=0; bad 44 "A 英文否定词 A5 未触发: $_aw rc=$RC out=$(printf '%s' "$OUT" | tail -1)"; break
  fi
done
[ "$_a44_ok" -eq 1 ] && ok 44 "A: 5种英文否定+session证据 → 各 rc=1 A5"

# ── AC-45 B: 4空格列表续行是正文，锚绑定有效；全局锚+session记录仍A5 ─────────
# 判据：续行锚绑定成立（非代码漏扫）；全局锚+session证据=A5；|session锚=PASS
P45="$WORK/p45"; mkplan "$P45" api UNREACHABLE session
cat > "$P45/progress.md" <<'MD'
## Actions
-   本会话 attach 失败，
    接口不可用 [avail:api]
MD
run_gate "$P45" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  P45b="$WORK/p45b"; mkplan "$P45b" api UNREACHABLE session
  cat > "$P45b/progress.md" <<'MD'
## Actions
-   本会话 attach 失败，
    接口不可用 [avail:api|session]
MD
  run_gate "$P45b" --enforce
  if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
    ok 45 "B: 4空格续行锚绑定+全局锚A5+|session锚PASS"
  else
    bad 45 "B: |session续行应PASS rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
  fi
else
  bad 45 "B: 续行全局锚应A5 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-46 B: 无列表上下文的4空格缩进仍是代码块 → A1 ──────────────────────────
P46="$WORK/p46"; mkplan "$P46" api UNREACHABLE session
cat > "$P46/progress.md" <<'MD'
## Actions
接口不可用
    [avail:api]
MD
run_gate "$P46" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then
  ok 46 "B: 无列表4空格缩进仍为代码块 → A1"
else
  bad 46 "B: 无列表缩进代码语义回归 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-47 C: 非列表正文段落换行可绑锚 → PASS ─────────────────────────────────
# 使用 global scope UNREACHABLE 证据，避免 A5 干扰，聚焦段落绑定语义
P47="$WORK/p47"; mkplan "$P47" api UNREACHABLE global
cat > "$P47/progress.md" <<'MD'
## Actions
接口不可用，
已确认 [avail:api]
MD
run_gate "$P47" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok 47 "C: 同段落换行锚绑定 → PASS"
else
  bad 47 "C: 段落绑定失败 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-48 C: 空行分隔后不得跨段借锚 → A1 ────────────────────────────────────
P48="$WORK/p48"; mkplan "$P48" api UNREACHABLE global
cat > "$P48/progress.md" <<'MD'
## Actions
接口不可用，

已确认 [avail:api]
MD
run_gate "$P48" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1'; then
  ok 48 "C: 空行分段后跨段借锚仍 A1"
else
  bad 48 "C: 空行分段未拦 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-49 D: 路径/文件名中的 down 不得误命中 ────────────────────────────────
P49="$WORK/p49"; mkplan "$P49" api UNREACHABLE session
printf '## Actions\n- 文档已写入 docs/down.md\n' > "$P49/progress.md"
run_gate "$P49" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 49 "D: docs/down.md 路径不误命中down"
else
  bad 49 "D: 路径down误命中 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-50 D: 状态语境 down + session 证据 → A5 ──────────────────────────────
P50="$WORK/p50"; mkplan "$P50" api UNREACHABLE session
printf '## Actions\n- the api is down [avail:api]\n' > "$P50/progress.md"
run_gate "$P50" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 50 "D: 状态语境down + session证据 → A5"
else
  bad 50 "D: 状态语境down未命中 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-51 M-A(改): 英文session散文不豁免全局锚；|session锚才PASS ─────────────
P51="$WORK/p51"; mkplan "$P51" api UNREACHABLE session
printf '## Actions\n- this session API is offline [avail:api]\n' > "$P51/progress.md"
run_gate "$P51" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  P51b="$WORK/p51b"; mkplan "$P51b" api UNREACHABLE session
  printf '## Actions\n- this session API is offline [avail:api|session]\n' > "$P51b/progress.md"
  run_gate "$P51b" --enforce
  if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
    ok 51 "英文散文不豁免:全局锚A5 + |session锚PASS"
  else
    bad 51 "|session锚应PASS rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
  fi
else
  bad 51 "英文散文应被忽略 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-52 M-A 负控制: 无限定英文 offline + session 证据 → A5 ────────────────
P52="$WORK/p52"; mkplan "$P52" api UNREACHABLE session
printf '## Actions\n- API is offline [avail:api]\n' > "$P52/progress.md"
run_gate "$P52" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 52 "M-A: 无限定 offline + session证据 → A5"
else
  bad 52 "M-A: 负控制未触发 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-53 M-B(改): 段落前置行散文不豁免全局锚；|session锚PASS ────────────────
P53="$WORK/p53"; mkplan "$P53" api UNREACHABLE session
cat > "$P53/progress.md" <<'MD'
## Actions
本会话 attach 失败，
接口不可用 [avail:api]
MD
run_gate "$P53" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  P53b="$WORK/p53b"; mkplan "$P53b" api UNREACHABLE session
  cat > "$P53b/progress.md" <<'MD'
## Actions
本会话 attach 失败，
接口不可用 [avail:api|session]
MD
  run_gate "$P53b" --enforce
  if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
    ok 53 "段落散文不豁免:全局锚A5 + |session锚PASS"
  else
    bad 53 "|session段落应PASS rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
  fi
else
  bad 53 "段落散文应被忽略 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-54 M-B 负控制: 空行分隔后不继承 session 限定 → A5 ────────────────────
P54="$WORK/p54"; mkplan "$P54" api UNREACHABLE session
cat > "$P54/progress.md" <<'MD'
## Actions
本会话 attach 失败，

接口不可用 [avail:api]
MD
run_gate "$P54" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 54 "M-B: 空行分隔后不继承session限定 → A5"
else
  bad 54 "M-B: 空行边界未拦 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-55 M-C: 含服务词的路径/文件名 down 不误命中 → no-claim ───────────────
P55="$WORK/p55"; mkplan "$P55" api UNREACHABLE session
printf '## Actions\n- 文档已写入 docs/service/down.md\n' > "$P55/progress.md"
run_gate "$P55" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 55 "M-C: docs/service/down.md 路径不误命中 → no-claim"
else
  bad 55 "M-C: 路径down误命中 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-56 M-C 负控制: the api is down + session 证据 → A5 ───────────────────
P56="$WORK/p56"; mkplan "$P56" api UNREACHABLE session
printf '## Actions\n- the api is down [avail:api]\n' > "$P56/progress.md"
run_gate "$P56" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 56 "M-C: the api is down 仍命中 → A5"
else
  bad 56 "M-C: 真down未命中 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-57 M-D: 裸 429 数字不误命中 → no-claim ───────────────────────────────
P57="$WORK/p57"; mkplan "$P57" api UNREACHABLE session
printf '## Actions\n- processed 429 records\n' > "$P57/progress.md"
run_gate "$P57" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 57 "M-D: processed 429 records 不误命中 → no-claim"
else
  bad 57 "M-D: 裸429误命中 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-58 M-D(改): 429状态码本身不是能力否定 → no-claim；加「不可用」才命中 ──
P58="$WORK/p58"; mkplan "$P58" api UNREACHABLE session
printf '## Actions\n- HTTP/1.1 429 Too Many Requests [avail:api]\n' > "$P58/progress.md"
run_gate "$P58" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  P58b="$WORK/p58b"; mkplan "$P58b" api UNREACHABLE session
  printf '## Actions\n- HTTP 429 后接口不可用 [avail:api]\n' > "$P58b/progress.md"
  run_gate "$P58b" --enforce
  if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
    ok 58 "429非能力否定:no-claim; 不可用才A5"
  else
    bad 58 "429+不可用应A5 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
  fi
else
  bad 58 "纯429应no-claim rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-59 G1(改): 全局锚+session记录→A5，散文globally不参与判定 ─────────────
P59="$WORK/p59"; mkplan "$P59" api UNREACHABLE session
printf '## Actions\n- this session attach failed but the API is offline globally [avail:api]\n' > "$P59/progress.md"
run_gate "$P59" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 59 "全局锚+session记录A5(散文globally无关)"
else
  bad 59 "应A5 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-60 G1(改): 全局锚+session记录→A5，散文“全局”不参与判定 ──────────────
P60="$WORK/p60"; mkplan "$P60" api UNREACHABLE session
printf '## Actions\n- 本会话 attach 失败，接口全局不可用 [avail:api]\n' > "$P60/progress.md"
run_gate "$P60" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 60 "全局锚+session记录A5(散文全局无关)"
else
  bad 60 "应A5 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-61 G1(改): 段落全局锚+session记录→A5，散文无关 ───────────────────────
P61="$WORK/p61"; mkplan "$P61" api UNREACHABLE session
cat > "$P61/progress.md" <<'MD'
## Actions
本会话 attach 失败，
接口全局不可用 [avail:api]
MD
run_gate "$P61" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 61 "段落全局锚+session记录A5(散文无关)"
else
  bad 61 "应A5 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-62 G1(改→正例): |session锚+session记录 → PASS（结构化声明）───────────
P62="$WORK/p62"; mkplan "$P62" api UNREACHABLE session
printf '## Actions\n- this session API is offline [avail:api|session]\n' > "$P62/progress.md"
run_gate "$P62" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok 62 "|session锚+session记录 → PASS"
else
  bad 62 "应PASS rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-63 G1 正例保护：无限定全局断言 → A5 ──────────────────────────────────
P63="$WORK/p63"; mkplan "$P63" api UNREACHABLE session
printf '## Actions\n- API is offline [avail:api]\n' > "$P63/progress.md"
run_gate "$P63" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then
  ok 63 "G1正例保护: 无限定offline+session证据 → A5"
else
  bad 63 "G1正例保护A5回归 rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-64 G1(改→正例): 段落内|session锚+session记录 → PASS ─────────────────
P64="$WORK/p64"; mkplan "$P64" api UNREACHABLE session
cat > "$P64/progress.md" <<'MD'
## Actions
本会话 attach 失败，
接口不可用 [avail:api|session]
MD
run_gate "$P64" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok 64 "段落内|session锚+session记录 → PASS"
else
  bad 64 "应PASS rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-65 G2(改): 429/限流词已移除，状态码文本不构成能力断言 → no-claim ────
P65="$WORK/p65"; mkplan "$P65" api UNREACHABLE session
cat > "$P65/progress.md" <<'MD'
## Actions
- processed 429 records
- rate limit: 100/s [avail:api]
MD
run_gate "$P65" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 65 "429/限流已移出词表 → no-claim"
else
  bad 65 "应no-claim rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-66 G2(改): HTTP 429 不是能力否定 → no-claim（429已移出词表）──────────
P66="$WORK/p66"; mkplan "$P66" api UNREACHABLE session
printf '## Actions\n- HTTP/1.1 429 Too Many Requests [avail:api]\n' > "$P66/progress.md"
run_gate "$P66" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 66 "HTTP 429非能力否定 → no-claim"
else
  bad 66 "应no-claim rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-67 G2(改): received 429/rate-limit 不是能力否定 → no-claim ───────────
P67="$WORK/p67"; mkplan "$P67" api UNREACHABLE session
printf '## Actions\n- received 429 due to rate-limit [avail:api]\n' > "$P67/progress.md"
run_gate "$P67" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 67 "429/rate-limit非能力否定 → no-claim"
else
  bad 67 "应no-claim rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-68 G2(改): processed 429 records 单独 → no-claim（429移出词表）──────
P68="$WORK/p68"; mkplan "$P68" api UNREACHABLE session
printf '## Actions\n- processed 429 records\n' > "$P68/progress.md"
run_gate "$P68" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 68 "429计数文本 no-claim（429移出词表）"
else
  bad 68 "应no-claim rc=$RC out=$(printf '%s' "$OUT" | tail -2 | tr '\n' ' ')"
fi

# ── AC-69 新契约：全局断言 [avail:x] + session 记录 → A5 ────────────────────
P69="$WORK/p69"; mkplan "$P69" api UNREACHABLE session
printf '## Actions\n- 接口不可用 [avail:api]\n' > "$P69/progress.md"
run_gate "$P69" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5'; then ok 69 "全局锚+session记录 → A5"; else bad 69 "A5 未触发 rc=$RC out=$OUT"; fi

# ── AC-70 新契约：|session 锚 + session 记录 → PASS ─────────────────────────
P70="$WORK/p70"; mkplan "$P70" api UNREACHABLE session
printf '## Actions\n- 接口不可用 [avail:api|session]\n' > "$P70/progress.md"
run_gate "$P70" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then ok 70 "|session锚+session记录 → PASS"; else bad 70 "应PASS rc=$RC out=$OUT"; fi

# ── AC-71 新契约：|session 锚 + global 记录 → PASS（全局探针可支撑会话陈述）──
P71="$WORK/p71"; mkplan "$P71" api UNREACHABLE global
printf '## Actions\n- 接口不可用 [avail:api|session]\n' > "$P71/progress.md"
run_gate "$P71" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then ok 71 "|session锚+global记录 → PASS"; else bad 71 "应PASS rc=$RC out=$OUT"; fi

# ── AC-72 负断言：门脚本不得存在散文作用域词表/429语境正则 ─────────────────
# Why: 2026-11-30 结构化重构放弃散文推断；这些符号复活即回归。
_forbidden_pat='SESSION_SCOPED_WORDS|EXPLICIT_GLOBAL_WORDS|_429_'
if grep -qE "$_forbidden_pat" "$GATE"; then
  _hits="$(grep -nE "$_forbidden_pat" "$GATE" | head -5 | tr '\n' ';')"
  bad 72 "gate脚本仍含禁止符号: $_hits"
else
  ok 72 "gate脚本无散文作用域词表/429语境符号"
fi

# ── AC-73 新契约：全局锚 + global 记录 → PASS ───────────────────────────────
P73="$WORK/p73"; mkplan "$P73" api UNREACHABLE global
printf '## Actions\n- 接口不可用 [avail:api]\n' > "$P73/progress.md"
run_gate "$P73" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then ok 73 "全局锚+global记录 → PASS"; else bad 73 "应PASS rc=$RC out=$OUT"; fi

# ── AC-74 冲突声明：同一aid同时global+session（session-first）→ A5 FAIL ─────
P74="$WORK/p74"; mkplan "$P74" api UNREACHABLE session
printf '## Actions\n- 接口不可用 [avail:api|session] [avail:api]\n' > "$P74/progress.md"
run_gate "$P74" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5' && printf '%s' "$OUT" | grep -q '冲突声明'; then
  ok 74 "冲突声明(session-first) → A5 FAIL"
else
  bad 74 "应A5冲突 rc=$RC out=$OUT"
fi

# ── AC-75 冲突声明：同一aid同时global+session（global-first）→ A5 FAIL（顺序无关）
P75="$WORK/p75"; mkplan "$P75" api UNREACHABLE session
printf '## Actions\n- 接口不可用 [avail:api] [avail:api|session]\n' > "$P75/progress.md"
run_gate "$P75" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A5' && printf '%s' "$OUT" | grep -q '冲突声明'; then
  ok 75 "冲突声明(global-first) → A5 FAIL（顺序无关）"
else
  bad 75 "应A5冲突 rc=$RC out=$OUT"
fi

# ── AC-76 A8: probe-only + 能力否定「接口不存在」 → FAIL A8 ─────────────────
P76="$WORK/p76"; mkplan "$P76" publish-api UNREACHABLE session
printf '## Actions\n- 发布接口不存在，该 API 不支持发布 [avail:publish-api|session]\n' > "$P76/progress.md"
run_gate "$P76" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A8'; then
  ok 76 "A8: probe-only+能力否定(接口不存在) → FAIL A8"
else
  bad 76 "A8 未触发 rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-77 A8: 补 class=doc;verified=1 记录 → PASS ───────────────────────────
P77="$WORK/p77"; mkdir -p "$P77"
python3 - "$P77" <<'PY77B'
import json, sys, os
d = sys.argv[1]
doc = {"schema_version":1,"task_id":"p77","plan_tier":"standard","execution_lane":"L1",
       "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
       "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],
       "evidence_faces":[
         {"id":"avail-probe","face":"availability","target":"publish-api","method":"curl -I https://api.example/publish",
          "anchor":"rc=7;ts=2026-12-01T00:00:00Z;scope=session;out_sha=deadbeef;out_lines=1","status":"UNREACHABLE"},
         {"id":"avail-doc","face":"availability","target":"publish-api","method":"doc:https://docs.example/api:10",
          "anchor":"class=doc;src=https://docs.example/api:10;verified=1;ts=2026-12-01T00:00:01Z;rc=0;scope=global;out_sha=cafebabe;out_lines=1;hash_algo=sha256",
          "status":"REACHABLE"},
       ]}
open(os.path.join(d,"plan-state.json"),"w",encoding="utf-8").write(json.dumps(doc,ensure_ascii=False))
PY77B
printf '## Actions\n- 发布接口不存在，该 API 不支持发布 [avail:publish-api|session]\n' > "$P77/progress.md"
run_gate "$P77" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok 77 "A8: class=doc verified=1 → PASS"
else
  bad 77 "A8 doc verified=1 应PASS rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-78 A8: class=doc;verified=0 → FAIL A8 ────────────────────────────────
P78="$WORK/p78"; mkdir -p "$P78"
python3 - "$P78" <<'PY78'
import json, sys, os
d = sys.argv[1]
doc = {"schema_version":1,"task_id":"p78","plan_tier":"standard","execution_lane":"L1",
       "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
       "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],
       "evidence_faces":[
         {"id":"avail-probe","face":"availability","target":"publish-api","method":"curl -I https://api.example/publish",
          "anchor":"rc=7;ts=2026-12-01T00:00:00Z;scope=session;out_sha=deadbeef;out_lines=1","status":"UNREACHABLE"},
         {"id":"avail-doc","face":"availability","target":"publish-api","method":"doc:https://docs.example/api:10",
          "anchor":"class=doc;src=https://docs.example/api:10;verified=0;ts=2026-12-01T00:00:01Z;rc=1;scope=global;out_sha=cafebabe;out_lines=1;hash_algo=sha256",
          "status":"UNVERIFIED"},
       ]}
open(os.path.join(d,"plan-state.json"),"w",encoding="utf-8").write(json.dumps(doc,ensure_ascii=False))
PY78
printf '## Actions\n- 发布接口不存在 [avail:publish-api|session]\n' > "$P78/progress.md"
run_gate "$P78" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A8'; then
  ok 78 "A8: class=doc verified=0 → FAIL A8"
else
  bad 78 "A8 verified=0 应FAIL rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-79 A8: 「接口不可用」(运行时) probe-only → 仍 PASS（不回退）─────────
P79="$WORK/p79"; mkplan "$P79" publish-api UNREACHABLE session
printf '## Actions\n- 发布接口不可用，已改用 WebFetch 替代 [avail:publish-api|session]\n' > "$P79/progress.md"
run_gate "$P79" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'PASS'; then
  ok 79 "A8: 运行时不可用probe-only仍PASS（不回退）"
else
  bad 79 "运行时不可用回退 rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-80 A8: 存量记录无 class= → 视为 probe，同组合仍 A8 FAIL ─────────────
P80="$WORK/p80"; mkplan "$P80" publish-api UNREACHABLE session
# mkplan 产生的记录 anchor 无 class= 字段，默认视为 probe
printf '## Actions\n- 发布接口不存在 [avail:publish-api|session]\n' > "$P80/progress.md"
run_gate "$P80" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A8'; then
  ok 80 "A8: 无class=存量记录视为probe → A8 FAIL"
else
  bad 80 "无class=默认值未生效 rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-81 findings.md 默认扫描面：无锚断言 → FAIL A1 ─────────────────────────
P81="$WORK/p81"; mkplan "$P81" api UNREACHABLE session
printf '## Actions\n- ok\n' > "$P81/progress.md"
printf '## Findings\n- 接口不存在，无法继续\n' > "$P81/findings.md"
run_gate "$P81" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A1' && printf '%s' "$OUT" | grep -q 'findings.md'; then
  ok 81 "findings.md默认扫描面:无锚断言 → FAIL A1"
else
  bad 81 "期望 findings.md A1 FAIL rc=1, got rc=$RC out=$OUT"
fi

# ── AC-82 A8: class=doc verified=true → FAIL（只接受 verified=1）──────────────
P82="$WORK/p82"; mkdir -p "$P82"
python3 - "$P82" <<'PY82'
import json, os, sys
d = sys.argv[1]
doc = {"schema_version":1,"task_id":"p82","plan_tier":"standard","execution_lane":"L1",
       "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
       "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],
       "evidence_faces":[
         {"id":"avail-probe","face":"availability","target":"publish-api","method":"curl -I https://api.example/publish",
          "anchor":"rc=7;ts=2026-12-01T00:00:00Z;scope=session;out_sha=deadbeef;out_lines=1","status":"UNREACHABLE"},
         {"id":"avail-doc","face":"availability","target":"publish-api","method":"doc:https://docs.example/api:10",
          "anchor":"class=doc;src=https://docs.example/api:10;verified=true;ts=2026-12-01T00:00:01Z;rc=0;scope=global;out_sha=cafebabe;out_lines=1;hash_algo=sha256",
          "status":"REACHABLE"},
       ]}
open(os.path.join(d,"plan-state.json"),"w",encoding="utf-8").write(json.dumps(doc,ensure_ascii=False))
PY82
printf '## Actions\n- 发布接口不存在 [avail:publish-api|session]\n' > "$P82/progress.md"
run_gate "$P82" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A8'; then
  ok 82 "A8: class=doc verified=true → FAIL A8（只接受1）"
else
  bad 82 "A8 verified=true 应FAIL rc=$RC out=$OUT"
fi

# ── AC-83 A8: method 非 doc: 前缀但 verified=1 → FAIL A8（method须doc:前缀）──
P83="$WORK/p83"; mkdir -p "$P83"
python3 - "$P83" <<'PY83'
import json, os, sys
d = sys.argv[1]
doc = {"schema_version":1,"task_id":"p83","plan_tier":"standard","execution_lane":"L1",
       "created_at":"2026-12-01T00:00:00Z","updated_at":"2026-12-01T00:00:00Z",
       "requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],
       "evidence_faces":[
         {"id":"avail-probe","face":"availability","target":"publish-api","method":"curl -I https://api.example/publish",
          "anchor":"rc=7;ts=2026-12-01T00:00:00Z;scope=session;out_sha=deadbeef;out_lines=1","status":"UNREACHABLE"},
         {"id":"avail-doc","face":"availability","target":"publish-api","method":"probe:https://docs.example/api:10",
          "anchor":"class=doc;src=https://docs.example/api:10;verified=1;ts=2026-12-01T00:00:01Z;rc=0;scope=global;out_sha=cafebabe;out_lines=1;hash_algo=sha256",
          "status":"REACHABLE"},
       ]}
open(os.path.join(d,"plan-state.json"),"w",encoding="utf-8").write(json.dumps(doc,ensure_ascii=False))
PY83
printf '## Actions\n- 发布接口不存在 [avail:publish-api|session]\n' > "$P83/progress.md"
run_gate "$P83" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A8'; then
  ok 83 "A8: method非doc:前缀但verified=1 → FAIL A8（须doc:前缀）"
else
  bad 83 "A8 method非doc:前缀应FAIL rc=$RC out=$OUT"
fi

# ── AC-84 A8弱否定: "sessions.json 不存在" 无能力名词 → 不触发A8（no-claim）──
# What: "不存在" 是弱否定词，同文无能力名词；availability 探测记录仍满足 A1-A7，
#       但该行不构成能力否定断言，整门应 no-claim PASS（而非旧版误触发 A8）。
P84="$WORK/p84"; mkplan "$P84" session UNREACHABLE session
printf '## Actions\n- 当前 sessions.json 不存在，无需迁移 [avail:avail-x|session]\n' > "$P84/progress.md"
run_gate "$P84" --enforce
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'no-claim'; then
  ok 84 "A8弱否定无能力名词(sessions.json不存在) → no-claim"
else
  bad 84 "应no-claim rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-85 A8: "该 API 不支持发布" + probe-only → FAIL A8 ─────────────────────
P85="$WORK/p85"; mkplan "$P85" publish-api UNREACHABLE session
printf '## Actions\n- 该 API 不支持发布 [avail:avail-x|session]\n' > "$P85/progress.md"
run_gate "$P85" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A8'; then
  ok 85 "A8: 该API不支持发布+probe-only → FAIL A8"
else
  bad 85 "A8未触发 rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-86 A8: "发布接口不存在" + probe-only → FAIL A8 ────────────────────────
P86="$WORK/p86"; mkplan "$P86" publish-api UNREACHABLE session
printf '## Actions\n- 发布接口不存在 [avail:avail-x|session]\n' > "$P86/progress.md"
run_gate "$P86" --enforce
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -q 'A8'; then
  ok 86 "A8: 发布接口不存在+probe-only → FAIL A8"
else
  bad 86 "A8未触发 rc=$RC out=$(printf '%s' "$OUT" | tail -3 | tr '\n' ' ')"
fi

# ── AC-87 AVAIL_GATE_SKIP=1 → rc0 且输出含 WARN SKIP AVAIL_GATE_SKIP=1 ───────
P87="$WORK/p87"; mkplan "$P87" test-target UNREACHABLE session
printf '## Actions\n- 测试目标不可用 [avail:avail-x]\n' > "$P87/progress.md"
OUT="$(AVAIL_GATE_SKIP=1 bash "$GATE" "$P87" --enforce 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -q 'WARN SKIP AVAIL_GATE_SKIP=1'; then
  ok 87 "AVAIL_GATE_SKIP=1 → rc0+WARN SKIP"
else
  bad 87 "期望 rc=0+WARN SKIP AVAIL_GATE_SKIP=1, got rc=$RC out=$OUT"
fi

# ── AC-88 legacy FORCE_PLANS：默认 SKIP 无 WARN；FORCE 后 WARN + 实际判定 PASS ─
P88="$WORK/p88"; mkdir -p "$P88"
python3 - "$P88" <<'PY88'
import json, os, sys
d = sys.argv[1]
doc = {"schema_version": 1, "task_id": "p88-legacy", "plan_tier": "standard",
       "execution_lane": "L1", "created_at": "2025-01-01T00:00:00Z", "updated_at": "2025-01-01T00:00:00Z",
       "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [], "audits": [],
       "delegations": [], "tags": [],
       "evidence_faces": [
         {"id": "avail-x", "face": "availability", "target": "browser",
          "method": "fixture-probe --check",
          "anchor": "rc=1;ts=2025-01-01T00:00:00Z;scope=session;out_sha=deadbeef;out_lines=1",
          "status": "UNREACHABLE"}
       ]}
open(os.path.join(d, "plan-state.json"), "w", encoding="utf-8").write(json.dumps(doc, ensure_ascii=False))
PY88
printf '## Actions\n- 浏览器通道不可用，已改用 WebFetch 替代抓取 [avail:avail-x|session]\n' > "$P88/progress.md"
OUT_DEF="$(bash "$GATE" "$P88" --enforce 2>&1)"; RC_DEF=$?
OUT_FORCE="$(AVAIL_GATE_FORCE_PLANS=1 bash "$GATE" "$P88" --enforce 2>&1)"; RC_FORCE=$?
if [ "$RC_DEF" -eq 0 ] && printf '%s' "$OUT_DEF" | grep -q 'SKIP legacy' \
   && ! printf '%s' "$OUT_DEF" | grep -q 'WARN FORCE_PLANS=1 已解除 legacy 截止' \
   && [ "$RC_FORCE" -eq 0 ] \
   && printf '%s' "$OUT_FORCE" | grep -q 'WARN FORCE_PLANS=1 已解除 legacy 截止（created_at=2025-01-01），判定照常执行' \
   && printf '%s' "$OUT_FORCE" | grep -q 'PASS'; then
  ok 88 "legacy默认SKIP无WARN；FORCE后WARN+实际判定PASS（两输出有差异）"
else
  bad 88 "legacy FORCE_PLANS 行为异常 rc_def=$RC_DEF rc_force=$RC_FORCE out_def=$(printf '%s' "$OUT_DEF" | tr '\n' ' ') out_force=$(printf '%s' "$OUT_FORCE" | tr '\n' ' ')"
fi

printf 'Total: PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
