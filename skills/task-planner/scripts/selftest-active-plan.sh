#!/usr/bin/env bash
# selftest-active-plan.sh — task-v059 Phase 4: active-plan-race 会话私有指针自测
# [2026-09-10] T01 side 指针优先(side 有/无 sid 双验) / T02 无 sid legacy 兜底(零破坏回归) / T03 TTL 24h 过期
#   / T04 side 内容路径穿越拒绝 / T05 set 旧位置参数写 legacy + set --sid 写 side / T06 gc 清扫
#   / T07 --show 双视图 / T08 init-session sid 分支(有 sid 写 side / 无 sid 写 legacy) / T09 fail-open
# [2026-10-07 fix-pointer-race] T12e 新鲜窗负例(陈旧哨兵=他会话拒抢, 指针按 env sid 落盘) / T12f sidmap 确定性映射优先
#   / T12g env 带前缀直配(canon 剥 sess 前缀; 诱饵新鲜哨兵判别力加固) / T12h cjs sidmap 优先(node 依赖)
#   / T12i cjs 新鲜窗负例(无映射+陈旧拒抢防误删) / T12j init sidmap 权威+防抢负例(映射键无哨兵仍采用, 不探新鲜诱饵)
#   / T12k cjs sidmap 同语义(映射键无哨兵不删不探, 他会话新鲜哨兵留存) / T12l resolve env-only sidmap 转译(双形态 miss 经 sidmap 命中)
#   / T13 resolve 双命名空间读(历史 sess* 指针回查) / T14 gc 清扫 sidmap(TTL 24h)
# hermetic: 夹具全在 mktemp -d, 跑完 trap rm -rf; 不触真实 plans/。全 PASS exit 0; 任一 FAIL exit 1。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RES="$SCRIPT_DIR/resolve-plan-dir.sh"
SET="$SCRIPT_DIR/set-active-plan.sh"
INIT="$SCRIPT_DIR/init-session.sh"
SYNC="$SCRIPT_DIR/sync-todos.sh"
ATTEST="$SCRIPT_DIR/attest-plan.sh"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
PASS=0; FAIL=0

pass() { PASS=$((PASS+1)); printf 'T%s PASS %s\n' "$1" "$1"; }
fail() { FAIL=$((FAIL+1)); printf 'T%s FAIL %s\n' "$1" "$2"; }

mk_root() {  # <name> → 建 plans/{aa,bb}/task_plan.md, 输出 root 路径
  local r="$TMP/$1"
  mkdir -p "$r/plans/aa" "$r/plans/bb"
  for d in aa bb; do printf '# plan %s\n' "$d" > "$r/plans/$d/task_plan.md"; done
  printf '%s' "$r"
}

# [2026-11-26 task-spec-consumption-chain 回归修复 C 段] What: 为 legacy 夹具补规范基线新契约最小实物
#   （9 列基线表 1 条 SPEC + 真实来源锚 sha + 零 must 扫描收据 + plan-state.json 同构 + 核验表 PASS + 正文点名）。
# Why: attest 计划期新门要求 C1..C9；T11 的 bb 夹具停留旧口径会被 spec-gate 拒锁，测试意图（side 指针锁 bb）
#   与门无关。口径同 S23/S24（21-pins-s23s24.md）；只写夹具目录、断言本体与门脚本零改动、零 git 触碰。
spec_fixture_scaffold() {
  local d="$1" src="$1/spec-source.md" sha abs
  printf '%s\n' '# spec fixture source' 'alpha constraint line.' 'beta constraint line.' > "$src"
  sha="$(sha256sum "$src" | awk '{print substr($1,1,12)}')"
  abs="$(cd "$d" && pwd)"
  {
    printf '\n## 🔒 规范基线（Spec-Baseline）\n\n'
    printf '| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |\n'
    printf '|---|---|---|---|---|---|---|---|---|\n'
    printf '| SPEC-1 | selftest 夹具约束 | %s/spec-source.md:2 | grep -c alpha %s/spec-source.md = 1 | %s | check | grep -c alpha %s/spec-source.md | * | 待终验 |\n' "$abs" "$abs" "$sha" "$abs"
    printf '\n## ✅ 规范消费点（selftest 夹具）\nSPEC-1 在本节由 VC-1 判据点名（Rule 84.15 / C9）\n'
  } >> "$d/task_plan.md"
  printf '{"at":"2026-11-26T00:00:00Z","project_root":"%s","must":0,"ref":"selftest-fixture","candidates":[]}\n' "$abs" > "$d/.spec-scan.json"
  cat > "$d/plan-state.json" <<EOF
{"schema_version":1,"task_id":"selftest-spec-fixture","plan_tier":"mini","execution_lane":"L0-T","created_at":"2026-11-26T00:00:00Z","updated_at":"2026-11-26T00:00:00Z","requirements":[],"goals":[],"vcs":[],"phases":[],"findings":[],"audits":[],"delegations":[],"tags":[],"template_type":"mini-lite","isolation":{"path":"/tmp/wt","branch":"wt/x","merge_back":"EXEMPT:selftest"},"actions":[{"id":"A1","phase":"P1","text":"[sp-activate:brainstorming] artifact=plans/x/a.md","at":"2026-01-01T00:00:00+08:00"}],"output_examples":[{"id":"EX-1","deliverable":"task_plan.md","example":"{\"id\":1,\"name\":\"alpha\"}","template":"{\"id\":<INT>,\"name\":<STRING>}","format":"JSON","vc_refs":["VC-1"],"tags":["selftest"]}],"template_checks":[{"id":"S0","section":"builtin_steps","text":"S0","checked":true},{"id":"B6","section":"builtin_steps","text":"B6","checked":true},{"id":"B8","section":"builtin_steps","text":"B8","checked":true},{"id":"B9","section":"builtin_steps","text":"B9","checked":true},{"id":"B12","section":"builtin_steps","text":"B12","checked":true},{"id":"B13","section":"builtin_steps","text":"B13","checked":true},{"id":"B14","section":"builtin_steps","text":"B14","checked":true}],"spec_baseline":[{"id":"SPEC-1","verbatim":"selftest 夹具约束","anchor":"$abs/spec-source.md:2","rule":"grep -c alpha $abs/spec-source.md = 1","sha":"$sha","kind":"check","check":"grep -c alpha $abs/spec-source.md","applies":"*","src":""}]}
EOF
  cat > "$d/verification.md" <<EOF
# Verification: selftest fixture

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-1 | grep -c alpha $abs/spec-source.md = 1 | grep -c alpha | 1 hit (实测) | spec-source.md:2 | PASS |
EOF
  printf '[sp-os-receipt] brainstorming -> plans/x/a.md\n[rootcause-followup:N/A] fixture\n' > "$d/findings.md"
  printf '[recheck] fixture\n' > "$d/progress.md"
  printf '{"route":"plan","input":"fixture"}\n' > "$d/route-receipts.jsonl"
  cat > "$d/.git-baseline.json" <<GB
{"baseline_sha":"deadbeef","baseline_ref":"HEAD","checkpoints":[],"last_diff":{"at":"2026-01-01T00:00:00+08:00","unresolved":"0"}}
GB
}

call() {  # 清 CLAUDE_CODE_SESSION_ID 后跑命令 → RC/COUT/CERR(防外层 env 扰动, 保 hermetic)
  RC=0; COUT="$(env -u CLAUDE_CODE_SESSION_ID "$@" 2>"$TMP/err")"; RC=$?
  CERR="$(cat "$TMP/err")"
}

# T01 side 指针优先: side(s1)=bb 与 legacy=aa 并存 → 带 sid 返回 side 指向
R1="$(mk_root t01)"; P1="$R1/plans"
bash "$SET" aa "$R1" > /dev/null 2>&1                       # 旧位置参数写 legacy
bash "$SET" set bb --sid s1 "$R1" > /dev/null 2>&1           # 写 side
call bash "$RES" "$R1" s1
[ "$COUT" = "$P1/bb/task_plan.md" ] && pass 01 || fail 01 "got=$COUT exp=$P1/bb/task_plan.md"
call bash "$RES" "$R1" s2                                     # s2 无 side → 回落 legacy aa
[ "$COUT" = "$P1/aa/task_plan.md" ] && pass 01b || fail 01b "got=$COUT exp=$P1/aa/task_plan.md"

# T02 无 sid 回退: 只 legacy 存在, 无 sid 调用返回 legacy(旧版零破坏回归)
R2="$(mk_root t02)"; P2="$R2/plans"
bash "$SET" aa "$R2" > /dev/null 2>&1
call bash "$RES" "$R2"
[ "$COUT" = "$P2/aa/task_plan.md" ] && pass 02 || fail 02 "got=$COUT exp=$P2/aa/task_plan.md"

# T03 TTL 过期: side mtime>24h 被跳过, 走 legacy
R3="$(mk_root t03)"; P3="$R3/plans"
bash "$SET" aa "$R3" > /dev/null 2>&1
bash "$SET" set bb --sid s1 "$R3" > /dev/null 2>&1
touch -d '25 hours ago' "$P3/.active_plan_side/s1.active_plan"
call bash "$RES" "$R3" s1
[ "$COUT" = "$P3/aa/task_plan.md" ] && pass 03 || fail 03 "got=$COUT exp=$P3/aa/task_plan.md"

# T04 非法 slug 内容: side 文件含路径穿越字符 → 拒绝, 走 legacy
R4="$(mk_root t04)"; P4="$R4/plans"
bash "$SET" aa "$R4" > /dev/null 2>&1
mkdir -p "$P4/.active_plan_side"
printf '%s\n' '../evil' > "$P4/.active_plan_side/s1.active_plan"
call bash "$RES" "$R4" s1
[ "$COUT" = "$P4/aa/task_plan.md" ] && pass 04 || fail 04 "got=$COUT exp=$P4/aa/task_plan.md"
printf '%s\n' '/abs/evil' > "$P4/.active_plan_side/s1.active_plan"   # 前导点/绝对路径同拒
call bash "$RES" "$R4" s1
[ "$COUT" = "$P4/aa/task_plan.md" ] && pass 04b || fail 04b "got=$COUT exp=$P4/aa/task_plan.md"

# T05 set 位置参数兼容: 旧签名 <task-id> [root] 写 legacy; set <task-id> [--sid s] [root] 写 side
R5="$(mk_root t05)"; P5="$R5/plans"
call bash "$SET" aa "$R5"
[ "$RC" = 0 ] && [ -f "$P5/.active_plan" ] && [ "$(cat "$P5/.active_plan")" = "aa" ] && pass 05a || \
  fail 05a "rc=$RC legacy 未写入或内容非 aa"
call bash "$SET" set bb --sid sX "$R5"
[ "$RC" = 0 ] && [ -f "$P5/.active_plan_side/sX.active_plan" ] && [ "$(cat "$P5/.active_plan_side/sX.active_plan")" = "bb" ] && pass 05b || \
  fail 05b "rc=$RC side/sX 未写入或内容非 bb"

# T06 gc 清扫: >24h side 文件被清, 新 side 文件保留 (root 为 gc 的位置参数)
R6="$(mk_root t06)"; P6="$R6/plans"
mkdir -p "$P6/.active_plan_side"
printf 'old\n' > "$P6/.active_plan_side/sold.active_plan"
touch -d '25 hours ago' "$P6/.active_plan_side/sold.active_plan"
printf 'new\n' > "$P6/.active_plan_side/snew.active_plan"
call bash "$SET" gc "$R6"
[ "$RC" = 0 ] && [ ! -f "$P6/.active_plan_side/sold.active_plan" ] && [ -f "$P6/.active_plan_side/snew.active_plan" ] && \
  printf '%s' "$COUT" | grep -qF 'gc 清除过期 side 指针: 1' && pass 06 || \
  fail 06 "rc=$RC out=$COUT (sold 应删 snew 应留 计数=1)"

# T07 --show 双视图: 同时展示 legacy 与 side 及解析结果
R7="$(mk_root t07)"; P7="$R7/plans"
bash "$SET" aa "$R7" > /dev/null 2>&1
bash "$SET" set bb --sid sZ "$R7" > /dev/null 2>&1
call bash "$SET" --show --sid sZ "$R7"
[ "$RC" = 0 ] && printf '%s\n' "$COUT" | grep -qF '全局指针:' && \
  printf '%s\n' "$COUT" | grep -qF 'side 指针(sid=sZ): bb' && \
  printf '%s\n' "$COUT" | grep -qF "$P7/bb/task_plan.md" && pass 07 || \
  fail 07 "rc=$RC out=$COUT"

# T08 init-session 分支: CLAUDE_CODE_SESSION_ID 有值→写 side 不碰 legacy; 无值→写 legacy
R8="$(mk_root t08)"; P8="$R8/plans"
mkdir -p "$P8/xx" "$P8/yy"
( cd "$P8/xx" && env CLAUDE_CODE_SESSION_ID=v059selft bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
[ "$RC" = 0 ] && [ -f "$P8/.active_plan_side/v059selft.active_plan" ] && \
  [ "$(cat "$P8/.active_plan_side/v059selft.active_plan")" = "xx" ] && [ ! -f "$P8/.active_plan" ] && pass 08a || \
  fail 08a "rc=$RC err=$(cat "$TMP/err" | tail -n 2)"
( cd "$P8/yy" && env -u CLAUDE_CODE_SESSION_ID bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
[ "$RC" = 0 ] && [ -f "$P8/.active_plan" ] && [ "$(cat "$P8/.active_plan")" = "yy" ] && \
  [ ! -e "$P8/.active_plan_side/yy.active_plan" ] && pass 08b || \
  fail 08b "rc=$RC err=$(cat "$TMP/err" | tail -n 2)"

# T09 (加分) fail-open: 不存在的 root 恒 exit 0 空输出
call bash "$RES" "$TMP/no-such-root-$$" ""
[ "$RC" = 0 ] && [ -z "$COUT" ] && pass 09 || fail 09 "rc=$RC out=$COUT"

# T10 [task-v065/V-5] 从 plan 子目录执行 sync-todos.sh --json 经向上解析收录自身
# (SKILL.md 标准流程 cd 进 plan 目录执行, 修复前报 no_plans_dir; 夹具 aa/bb 均含 Phase 块)
# 注意: ① 夹具 aa/bb 计划以 >> 追加 Goal + Phase 块(mk_root 生成的裸 '# plan aa' 无 Phase, 需补全)
#       ② 仅断言「向上解析命中 plans/ 且收录执行目录所属计划 aa」——bb 是 fixture 邻居,
#          sync-todos find 递归收录全 plans/ 为既有设计行为, 非 V-5 修复目标
R10="$(mk_root t10)"
printf '## Goal\nfixture\n\n### Phase 1: 诊断前置\n- [x] step\n- **Status:** complete（2026-09-13）\n' >> "$R10/plans/aa/task_plan.md"
printf '## Goal\nfixture\n\n### Phase 2: 实施\n- [ ] step\n- **Status:** pending\n' >> "$R10/plans/bb/task_plan.md"
RC=0; COUT="$( cd "$R10/plans/aa" && bash "$SYNC" --json 2>/dev/null )"; RC=$?
[ "$RC" = 0 ] && printf '%s' "$COUT" | grep -q '"task_id":"aa"' && \
  printf '%s' "$COUT" | grep -q 'aa/Phase 1: 诊断前置' && \
  printf '%s' "$COUT" | grep -q '"status":"complete"' && \
  ! printf '%s' "$COUT" | grep -q 'no_plans_dir' && pass 10 || fail 10 "rc=$RC out=$COUT"

# T11 [task-v065/V-8] attest-plan.sh 在 side 指针存在时锁定指针计划
# (side 指向 bb、legacy 指向 aa、且 touch aa 使 mtime 最新——attest 未接 resolver 前会锁错为 aa)
# 注意: ① 先建 aa/bb 计划文件再写指针(set-active-plan 的 require_plan 门控)
#       ② 显式注入 CLAUDE_CODE_SESSION_ID=s11(= side 文件名,与 T05b 口径一致)——
#          sid 缺失时 resolver 走 default side/legacy/mtime 链, T02 场景合法回落 legacy;
#          本用例断言的是「带会话 sid 时 side 指针锁死目标, 不被 mtime 最新计划顶掉」
R11="$(mk_root t11)"
# [2026-10-05 task-v131 回归清账 Rule 45] 原行为: bb 夹具=裸 '# plan bb', 新增的 Rule 51.1 四锚
#   fail-closed 门(51.1 标题/R 行/R→VC 映射/🧮 根源覆盖表)先拒锁 → T11 attest rc=1 连锁 FAIL。
#   修法: bb(attest 实际锁定对象)补四锚最小集, 只让夹具过新门; 原测试目标(side 指针锁 bb 不
#   被 mtime 最新的 aa 顶掉)不变; aa 保持裸文本——T11 仅断言 aa 侧「不产生」attestation, 不需过门。
printf '%s\n' \
'## 🎯 用户需求原文（Rule 51.1 — 逐条抄录，禁转译/缩写/合并）' \
'- **R1**: 「fixture」' \
'### R→VC 映射' \
'## 🧮 根源覆盖表' \
'| 工序 | 缺陷面 | 修复点 | VC |' \
'|------|--------|--------|----|' \
'> 不适用（非结果级需求）: 单点动作夹具, 无结果级需求需全链工序审计（Rule 53.1 口径）' \
>> "$R11/plans/bb/task_plan.md"
# [2026-11-26 task-spec-consumption-chain 回归修复 C 段] bb 为 attest 实际锁定对象（aa 仅断言不产生锁），
#   故只升级 bb：补规范基线契约侧车，保持 T11「side 指针锁 bb 不被 mtime 更新的 aa 顶掉」语义不变。
spec_fixture_scaffold "$R11/plans/bb"
bash "$SET" aa "$R11" > /dev/null 2>&1
bash "$SET" set bb --sid s11 "$R11" > /dev/null 2>&1
	touch "$R11/plans/aa/task_plan.md"
	# [2026-11-23 task-fix-all-20261123] hermetic: scrub ZCODE_SESSION_ID/CLAUDE_SESSION_ID 防真实会话 env 泄漏导致 resolver 落错计划（同 T12 系列 env -u 口径）
	( cd "$R11" && env -u ZCODE_SESSION_ID -u CLAUDE_SESSION_ID CLAUDE_CODE_SESSION_ID=s11 bash "$ATTEST" --skip-dispatch-check --skip-vc-check > /dev/null 2>&1 )
	RC=$?
	[ "$RC" = 0 ] && [ -f "$R11/plans/bb/.plan-attestation" ] && \
  grep -q '^plan_file=.*bb/task_plan.md$' "$R11/plans/bb/.plan-attestation" && \
  [ ! -f "$R11/plans/aa/.plan-attestation" ] && pass 11 || \
  fail 11 "rc=$RC att_bb=$([ -f "$R11/plans/bb/.plan-attestation" ] && echo yes || echo no) att_aa=$([ -f "$R11/plans/aa/.plan-attestation" ] && echo no)"

# T12 [2026-09-16 task-v074 P10] sid 哨兵探测 fallback 行为级断言（env sid 与哨兵命名空间错位修复）
# T12a init-session: env sid(133bb…) 无对应哨兵 + 目录内存在 mtime 最新哨兵(sess038d…)
#   → side 指针文件名应为哨兵 stem 而非 env sid（对齐 SessionStart hook 命名空间）
# [2026-10-07 fix-pointer-race] canon 统一：原断言 sess* 文件名固化双命名空间缺陷，已随 RC-1 修复更新
#   （RC-1：init-session.sh 抢用哨兵时 canon 剥 sess 前缀 → 指针落 038d… 形态; 并补负例断言 sess* 形态不产生）
ROOT12A="$(mk_root t12a)"
mkdir -p "$ROOT12A/plans/.plan_required_side" "$ROOT12A/plans/tt"
printf 'plan-required\ncreated_epoch: 1789475721144\n' > "$ROOT12A/plans/.plan_required_side/sess038ddeadbeef.plan_required"
( cd "$ROOT12A/plans/tt" && env CLAUDE_CODE_SESSION_ID=133bbenvdead1 bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
if [ "$RC" = 0 ] && [ -f "$ROOT12A/plans/.active_plan_side/038ddeadbeef.active_plan" ] && \
   [ "$(cat "$ROOT12A/plans/.active_plan_side/038ddeadbeef.active_plan")" = "tt" ] && \
   [ ! -e "$ROOT12A/plans/.active_plan_side/133bbenvdead1.active_plan" ] && \
   [ ! -e "$ROOT12A/plans/.active_plan_side/sess038ddeadbeef.active_plan" ]; then
    PASS=$((PASS+1)); echo "T12a PASS 12a"
else
    FAIL=$((FAIL+1)); echo "T12a FAIL got_rc=$RC err=$(tail -n 3 "$TMP/err")"
fi
# T12b init-session 回归: env sid 有对应哨兵 → 指针名=env sid（语义红线：行为不变）
ROOT12B="$(mk_root t12b)"
mkdir -p "$ROOT12B/plans/.plan_required_side" "$ROOT12B/plans/tt"
printf 'plan-required\n' > "$ROOT12B/plans/.plan_required_side/aa11bb22cc33dd44ee55.plan_required"
( cd "$ROOT12B/plans/tt" && env CLAUDE_CODE_SESSION_ID=aa11bb22cc33dd44ee55 bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
if [ "$RC" = 0 ] && [ -f "$ROOT12B/plans/.active_plan_side/aa11bb22cc33dd44ee55.active_plan" ] && \
   [ "$(cat "$ROOT12B/plans/.active_plan_side/aa11bb22cc33dd44ee55.active_plan")" = "tt" ]; then
    PASS=$((PASS+1)); echo "T12b PASS 12b"
else
    FAIL=$((FAIL+1)); echo "T12b FAIL got_rc=$RC err=$(tail -n 3 "$TMP/err")"
fi
# T12c init-session 回归: 无哨兵目录 + 无 env sid → 维持 legacy 全局指针（零破坏回归）
ROOT12C="$(mk_root t12c)"
mkdir -p "$ROOT12C/plans/tt"
( cd "$ROOT12C/plans/tt" && env -u CLAUDE_CODE_SESSION_ID bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
if [ "$RC" = 0 ] && [ -f "$ROOT12C/plans/.active_plan" ] && [ "$(cat "$ROOT12C/plans/.active_plan")" = "tt" ] && \
   [ ! -d "$ROOT12C/plans/.active_plan_side" ]; then
    PASS=$((PASS+1)); echo "T12c PASS 12c"
else
    FAIL=$((FAIL+1)); echo "T12c FAIL got_rc=$RC err=$(tail -n 3 "$TMP/err")"
fi
# T12d plan-created.cjs: 哨兵(sess stem) + side 指针(sess stem) + 计划目录 + 无关 env sid
#   → 哨兵被清（双侧清除经 fallback sidkey 命中）；无 sid 兜底行为不回归
PCRE=$(command -v node >/dev/null 2>&1 && echo yes || echo no)
if [ "$PCRE" = "yes" ]; then
  ROOT12D="$(mk_root t12d)"
  mkdir -p "$ROOT12D/plans/.plan_required_side" "$ROOT12D/plans/zz"
  printf 'plan-required\ncreated_epoch: 1\n' > "$ROOT12D/plans/.plan_required_side/ffff0011aaaa2233.plan_required"
  mkdir -p "$ROOT12D/plans/.active_plan_side"
  printf 'zz\n' > "$ROOT12D/plans/.active_plan_side/ffff0011aaaa2233.active_plan"
  # [2026-11-24 task-session-regression-20261124] What: 夹具补 B9 基线证据（.git-baseline.json 含非空 baseline_ref）。
  # Why: plan-created.cjs 已加「清哨兵前校验基线证据」门；本用例原始意图=fallback sidkey 命中后的**正常清除**
  #   （断言哨兵被删 + 输出「会话哨兵已清除」），不是测「无证据拒绝」；此前夹具缺 sidecar 导致 rc=2 连锁 FAIL。
  #   只补过门所需最小证据，不改原断言与 sid 命名空间口径。
  printf '{"schema":1,"baseline_ref":"refs/task-baseline/t12d","baseline_sha":"fixture"}\n' > "$ROOT12D/plans/zz/.git-baseline.json"
  OUT12D="$( cd "$ROOT12D/plans/zz" && env -u TASK_PLANNER_SID CLAUDE_CODE_SESSION_ID=deadbeef44 node "$SCRIPT_DIR/plan-created.cjs" </dev/null 2>&1 )"
  RC=$?
  if [ "$RC" = 0 ] && [ ! -f "$ROOT12D/plans/.plan_required_side/ffff0011aaaa2233.plan_required" ] && \
     printf '%s' "$OUT12D" | grep -q '会话哨兵已清除'; then
      PASS=$((PASS+1)); echo "T12d PASS 12d"
  else
      FAIL=$((FAIL+1)); echo "T12d FAIL rc=$RC out=$OUT12D"
  fi
fi

# T12e [2026-10-07 fix-pointer-race RC-2] 新鲜窗负例: 陈旧哨兵(mtime 10min 前) = 他会话
#   → 拒抢(超 120s 新鲜窗), 指针按 env sid(133bb…) 落盘; 防「抢用他会话陈旧哨兵」误写命名空间
ROOT12E="$(mk_root t12e)"
mkdir -p "$ROOT12E/plans/.plan_required_side" "$ROOT12E/plans/tt"
printf 'plan-required\ncreated_epoch: 1789475721144\n' > "$ROOT12E/plans/.plan_required_side/sess038ddeadbeef.plan_required"
touch -d '10 minutes ago' "$ROOT12E/plans/.plan_required_side/sess038ddeadbeef.plan_required"
( cd "$ROOT12E/plans/tt" && env CLAUDE_CODE_SESSION_ID=133bbenvdead1 bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
if [ "$RC" = 0 ] && [ -f "$ROOT12E/plans/.active_plan_side/133bbenvdead1.active_plan" ] && \
   [ "$(cat "$ROOT12E/plans/.active_plan_side/133bbenvdead1.active_plan")" = "tt" ] && \
   [ ! -e "$ROOT12E/plans/.active_plan_side/038ddeadbeef.active_plan" ]; then
    PASS=$((PASS+1)); echo "T12e PASS 12e"
else
    FAIL=$((FAIL+1)); echo "T12e FAIL got_rc=$RC err=$(tail -n 3 "$TMP/err")"
fi
# T12f [2026-10-07 fix-pointer-race RC-2] sidmap 确定性映射优先:
#   <env_sidkey>.sidmap 内容=目标哨兵 sidkey(确定性事实) → 即便目标哨兵 mtime 陈旧(10min) 也命中,
#   映射优先于新鲜窗探测; 指针落映射目标(038d…)而非 env sid
ROOT12F="$(mk_root t12f)"
mkdir -p "$ROOT12F/plans/.plan_required_side" "$ROOT12F/plans/tt"
printf 'plan-required\ncreated_epoch: 1789475721144\n' > "$ROOT12F/plans/.plan_required_side/038ddeadbeef.plan_required"
touch -d '10 minutes ago' "$ROOT12F/plans/.plan_required_side/038ddeadbeef.plan_required"
printf '038ddeadbeef\n' > "$ROOT12F/plans/.plan_required_side/133bbenvdead1.sidmap"
( cd "$ROOT12F/plans/tt" && env CLAUDE_CODE_SESSION_ID=133bbenvdead1 bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
if [ "$RC" = 0 ] && [ -f "$ROOT12F/plans/.active_plan_side/038ddeadbeef.active_plan" ] && \
   [ "$(cat "$ROOT12F/plans/.active_plan_side/038ddeadbeef.active_plan")" = "tt" ]; then
    PASS=$((PASS+1)); echo "T12f PASS 12f"
else
    FAIL=$((FAIL+1)); echo "T12f FAIL got_rc=$RC err=$(tail -n 3 "$TMP/err")"
fi
# T12g [2026-10-07 fix-pointer-race RC-1] env 带 sess 前缀直配:
#   CLAUDE_CODE_SESSION_ID=sess62e7… 经 canon 剥 sess 前缀 → 直配无前缀哨兵 62e7…;
#   指针落剥前缀形态, 不产生 sess* 双命名空间, 不走兜底探测
# [2026-10-07 CR-fix 判别力加固] 主哨兵 touch '5 minutes ago'(陈旧), 另写当前时间的诱饵新鲜哨兵
#   decoy9999aaaa.plan_required: 直配(direct-strip)命中主哨兵 → 不走②新鲜窗探测; 若实现退化为
#   「仅探测最新哨兵」变异, 会误采更新的诱饵 decoy9999aaaa 指针落错键(CR 变异实测: 无
#   direct-strip 时落 decoy9999aaaa, 改造后真判别)。断言不变 + 追加诱饵键指针不产生。
ROOT12G="$(mk_root t12g)"
mkdir -p "$ROOT12G/plans/.plan_required_side" "$ROOT12G/plans/tt"
printf 'plan-required\ncreated_epoch: 1789475721144\n' > "$ROOT12G/plans/.plan_required_side/62e7uuiddeadbeef.plan_required"
touch -d '5 minutes ago' "$ROOT12G/plans/.plan_required_side/62e7uuiddeadbeef.plan_required"
printf 'plan-required\ncreated_epoch: 1\n' > "$ROOT12G/plans/.plan_required_side/decoy9999aaaa.plan_required"   # 诱饵: 当前时间(比主哨兵新鲜, 且无 120s 窗约束干扰——直配命中先于探测)
( cd "$ROOT12G/plans/tt" && env CLAUDE_CODE_SESSION_ID=sess62e7uuiddeadbeef bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
if [ "$RC" = 0 ] && [ -f "$ROOT12G/plans/.active_plan_side/62e7uuiddeadbeef.active_plan" ] && \
   [ "$(cat "$ROOT12G/plans/.active_plan_side/62e7uuiddeadbeef.active_plan")" = "tt" ] && \
   [ ! -e "$ROOT12G/plans/.active_plan_side/sess62e7uuiddeadbeef.active_plan" ] && \
   [ ! -e "$ROOT12G/plans/.active_plan_side/decoy9999aaaa.active_plan" ]; then
    PASS=$((PASS+1)); echo "T12g PASS 12g"
else
    FAIL=$((FAIL+1)); echo "T12g FAIL got_rc=$RC err=$(tail -n 3 "$TMP/err")"
fi
# T12h [2026-10-07 fix-pointer-race RC-2] cjs sidmap 优先(node 依赖, PCRE 包裹):
#   plan-created.cjs 清侧路径: env sidkey(deadbeef55) 经 .sidmap 映射到陈旧哨兵 ffff… → 命中映射
#   (确定性事实优先于新鲜窗), 哨兵被清, 输出含「经 sidmap 映射」留痕
if [ "$PCRE" = "yes" ]; then
  ROOT12H="$(mk_root t12h)"
  mkdir -p "$ROOT12H/plans/.plan_required_side" "$ROOT12H/plans/zz"
  printf 'plan-required\ncreated_epoch: 1\n' > "$ROOT12H/plans/.plan_required_side/ffff0011aaaa2233.plan_required"
  touch -d '10 minutes ago' "$ROOT12H/plans/.plan_required_side/ffff0011aaaa2233.plan_required"
  printf 'ffff0011aaaa2233\n' > "$ROOT12H/plans/.plan_required_side/deadbeef55.sidmap"
  OUT12H="$( cd "$ROOT12H/plans/zz" && env -u TASK_PLANNER_SID CLAUDE_CODE_SESSION_ID=deadbeef55 node "$SCRIPT_DIR/plan-created.cjs" </dev/null 2>&1 )"
  RC=$?
  if [ "$RC" = 0 ] && [ ! -f "$ROOT12H/plans/.plan_required_side/ffff0011aaaa2233.plan_required" ] && \
     printf '%s' "$OUT12H" | grep -q '经 sidmap 映射'; then
      PASS=$((PASS+1)); echo "T12h PASS 12h"
  else
      FAIL=$((FAIL+1)); echo "T12h FAIL rc=$RC out=$OUT12H"
  fi
fi
# T12i [2026-10-07 fix-pointer-race RC-2] cjs 新鲜窗负例(node 依赖, PCRE 包裹):
#   无 sidmap + 陈旧哨兵(10min) → 拒抢(防误删他会话哨兵), 哨兵保留, 输出含「疑似他会话」WARN 留痕
if [ "$PCRE" = "yes" ]; then
  ROOT12I="$(mk_root t12i)"
  mkdir -p "$ROOT12I/plans/.plan_required_side" "$ROOT12I/plans/zz"
  printf 'plan-required\ncreated_epoch: 1\n' > "$ROOT12I/plans/.plan_required_side/ffff0011aaaa2244.plan_required"
  touch -d '10 minutes ago' "$ROOT12I/plans/.plan_required_side/ffff0011aaaa2244.plan_required"
  OUT12I="$( cd "$ROOT12I/plans/zz" && env -u TASK_PLANNER_SID CLAUDE_CODE_SESSION_ID=deadbeef66 node "$SCRIPT_DIR/plan-created.cjs" </dev/null 2>&1 )"
  RC=$?
  if [ "$RC" = 0 ] && [ -f "$ROOT12I/plans/.plan_required_side/ffff0011aaaa2244.plan_required" ] && \
     printf '%s' "$OUT12I" | grep -q '疑似他会话'; then
      PASS=$((PASS+1)); echo "T12i PASS 12i"
  else
      FAIL=$((FAIL+1)); echo "T12i FAIL rc=$RC out=$OUT12I"
  fi
fi
# T12j [2026-10-07 fix-pointer-race CR-fix] init sidmap 权威+防抢负例:
#   sidmap 存在(133bbenvdead1→038ddeadbeef)但映射目标哨兵已被正常清除(不存在) → 映射键权威采用,
#   指针落 038ddeadbeef; 绝不因"有新鲜诱饵"而探 ②——他会话新鲜哨兵 freshdecoy000001 指针不产生(防抢)
ROOT12J="$(mk_root t12j)"
mkdir -p "$ROOT12J/plans/.plan_required_side" "$ROOT12J/plans/tt"
printf '038ddeadbeef\n' > "$ROOT12J/plans/.plan_required_side/133bbenvdead1.sidmap"
printf 'plan-required\ncreated_epoch: 1\n' > "$ROOT12J/plans/.plan_required_side/freshdecoy000001.plan_required"   # 诱饵: 当前时间(新鲜), 若误入②探测会被抢用
( cd "$ROOT12J/plans/tt" && env CLAUDE_CODE_SESSION_ID=133bbenvdead1 bash "$INIT" ) > "$TMP/err" 2>&1
RC=$?
if [ "$RC" = 0 ] && [ -f "$ROOT12J/plans/.active_plan_side/038ddeadbeef.active_plan" ] && \
   [ "$(cat "$ROOT12J/plans/.active_plan_side/038ddeadbeef.active_plan")" = "tt" ] && \
   [ ! -e "$ROOT12J/plans/.active_plan_side/freshdecoy000001.active_plan" ]; then
    PASS=$((PASS+1)); echo "T12j PASS 12j"
else
    FAIL=$((FAIL+1)); echo "T12j FAIL got_rc=$RC err=$(tail -n 3 "$TMP/err")"
fi
# T12k [2026-10-07 fix-pointer-race CR-fix] cjs 同语义(node 依赖, PCRE 包裹):
#   sidmap(deadbeef77→aaaa7777bbbb)目标哨兵不存在 → 权威采用映射键, 不探测; 他会话新鲜哨兵
#   othercccc1111.plan_required 必须留存(防探测误删他会话哨兵)
if [ "$PCRE" = "yes" ]; then
  ROOT12K="$(mk_root t12k)"
  mkdir -p "$ROOT12K/plans/.plan_required_side" "$ROOT12K/plans/zz"
  printf 'aaaa7777bbbb\n' > "$ROOT12K/plans/.plan_required_side/deadbeef77.sidmap"
  printf 'plan-required\ncreated_epoch: 1\n' > "$ROOT12K/plans/.plan_required_side/othercccc1111.plan_required"
  OUT12K="$( cd "$ROOT12K/plans/zz" && env -u TASK_PLANNER_SID CLAUDE_CODE_SESSION_ID=deadbeef77 node "$SCRIPT_DIR/plan-created.cjs" </dev/null 2>&1 )"
  RC=$?
  if [ "$RC" = 0 ] && [ -f "$ROOT12K/plans/.plan_required_side/othercccc1111.plan_required" ]; then
      PASS=$((PASS+1)); echo "T12k PASS 12k"
  else
      FAIL=$((FAIL+1)); echo "T12k FAIL rc=$RC out=$OUT12K (othercccc1111 哨兵应留存)"
  fi
fi
# T12l [2026-10-07 fix-pointer-race CR-fix] resolve env-only sidmap 转译:
#   指针落 hook 键名 aa00hookdead0001(active_plan), 调用方 env-only 只有 bb00envdead0001(无第二参);
#   双形态(裸/sess)皆 miss → 经 bb00envdead0001.sidmap=aa00hookdead0001 转译命中映射键指针
R12L="$(mk_root t12l)"
mkdir -p "$R12L/plans/.active_plan_side" "$R12L/plans/.plan_required_side"
printf 'bb\n' > "$R12L/plans/.active_plan_side/aa00hookdead0001.active_plan"
printf 'aa00hookdead0001\n' > "$R12L/plans/.plan_required_side/bb00envdead0001.sidmap"
COUT="$(cd "$R12L" && env CLAUDE_CODE_SESSION_ID=bb00envdead0001 bash "$RES" "$R12L" 2>"$TMP/err")"
RC=$?
if [ "$RC" = 0 ] && [ "$COUT" = "$R12L/plans/bb/task_plan.md" ]; then
    PASS=$((PASS+1)); echo "T12l PASS 12l"
else
    FAIL=$((FAIL+1)); echo "T12l FAIL rc=$RC out=$COUT exp=$R12L/plans/bb/task_plan.md err=$(tail -n 3 "$TMP/err")"
fi
#   历史写入方曾以裸 sid(含 sess 前缀)落盘 side 指针 → 主形态 miss 时回查 sess<sidkey> 形态,
#   剥前缀 sid 仍可解析(防本会话指针「写得出读不到」跌入 mtime 兜底被他会话劫持)
R13="$(mk_root t13)"
mkdir -p "$R13/plans/.active_plan_side"
printf 'bb\n' > "$R13/plans/.active_plan_side/sessq13sid.active_plan"
call bash "$RES" "$R13" q13sid
[ "$COUT" = "$R13/plans/bb/task_plan.md" ] && pass 13 || fail 13 "got=$COUT exp=$R13/plans/bb/task_plan.md"
# T14 [2026-10-07 fix-pointer-race] gc 清扫 sidmap: TTL 24h 同语义(.sidmap 映射文件 mtime>24h 删, 新的留)
R14="$(mk_root t14)"
mkdir -p "$R14/plans/.plan_required_side"
printf 'oldtarget\n' > "$R14/plans/.plan_required_side/oldmap.sidmap"
touch -d '25 hours ago' "$R14/plans/.plan_required_side/oldmap.sidmap"
printf 'newtarget\n' > "$R14/plans/.plan_required_side/newmap.sidmap"
call bash "$SET" gc "$R14"
[ "$RC" = 0 ] && [ ! -f "$R14/plans/.plan_required_side/oldmap.sidmap" ] && [ -f "$R14/plans/.plan_required_side/newmap.sidmap" ] && \
  printf '%s' "$COUT" | grep -qF 'sidmap 映射: 1' && pass 14 || \
  fail 14 "rc=$RC out=$COUT (oldmap 应删 newmap 应留 计数=1)"

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
