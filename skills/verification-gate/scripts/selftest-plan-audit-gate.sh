#!/usr/bin/env bash
# [2026-11-17 task-auditgate-machine-20261116] selftest-plan-audit-gate.sh — 计划审计门自测（CA-9, Rule 57/84 迭代留痕纪律）
# 覆盖: checker（check-plan-audit-gate.sh）静态/行为断言 16 项 + attest [audit-gate] 接线行为断言（enforce 拒锁不写锁/放行写锁/缓存隔离）
# 权威用例清单: plans/task-auditgate-machine-20261116/verification.md VC-3（R7/R8 增补 r5/r6/r7/legacy SKIP/中间态/fixture a b）; 规格=findings.md D3。
# fixture 纪律（kb §4-64）: 全部 /tmp（mktemp+trap 清理）; 正负例独立 task_plan 内容; attest 用例每例前清计划目录 .attest-cache/（缓存隔离，2026-12-01 G-01 止血迁移出 /tmp）。
# attest 用例注: fixture 走真门链需过 51.1 四锚（requirement-gate 无逃生）——fixture task_plan 内建四锚最小合规体;
#   其余门（dispatch/template/fmea/goal/vc）以既有 --skip-* 旗标跳过（本 selftest 只证审计门交互, 披露于此）;
#   tier-consistency 默认 warn 档（fixture 体量不达 standard 不阻断）。
# 依赖: 同目录 check-plan-audit-gate.sh 与 attest-plan.sh 已在位（S1/S2 产物）; 缺任一 → FAIL 退出非 0。

set -u
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CK="$SCRIPT_DIR/check-plan-audit-gate.sh"
AT="$CORE_SCRIPTS/attest-plan.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'PAG-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'PAG-%s FAIL %s\n' "$1" "$2"; }

ROOT="$(mktemp -d)"
trap 'rm -rf "$ROOT"' EXIT
clear_cache() { find "$ROOT" -type f -path '*/.attest-cache/*.result' -delete 2>/dev/null || true; rm -f /tmp/attest-cache-*.result 2>/dev/null || true; }

# [2026-11-26 task-spec-consumption-chain 回归修复 C 段] What: 为走 attest 真门链的 PAG 夹具补规范基线契约
#   （9 列基线表 1 条 SPEC + 真实来源锚 sha + 零 must 收据 + plan-state.json 同构 + 核验表 PASS + 正文点名）。
# Why: attest 计划期 spec-gate C1..C9 会拒锁旧口径夹具，导致 PAG-14..19/15/16 的审计门交互断言连锁 FAIL；
#   夹具审计留痕语义（APPROVED/REJECTED/无留痕/删文件）由各用例自行在 state 的 audits 字段表达，断言本体不变。
#   口径同 S23/S24，只写 /tmp 夹具目录、门脚本零改动、零 git 触碰。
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
# 审计留痕注入：JSON 权威源下 planctl check audit 取末轮 verdict；用例切换 verdict 时同步改 state。
ag_audit_set() { # <dir> <APPROVED|REJECTED>
  sed -i "s/\"audits\":\[\]/\"audits\":[{\"round\":1,\"verdict\":\"$2\",\"by\":\"critic\",\"counts\":{\"C\":0,\"I\":0,\"W\":0},\"at\":\"2026-11-26T00:00:00Z\",\"tags\":[]}]/" "$1/plan-state.json"
  [ "$2" = 'APPROVED' ] || sed -i 's/"verdict":"APPROVED"/"verdict":"REJECTED"/' "$1/plan-state.json"
}

# fixture 构造器: task_plan.md（四锚最小合规体——requirement-gate 判据 =## 🎯 用户需求原文/`- **R1**`/R→VC 映射标题/根源覆盖表 ## 标题）
# $1=dir $2=tier(可空) $3=lane(可空) $4=附加内容(可空, 如行首 [plan-audit-skip] 声明行)
mkplan() {
  mkdir -p "$1"
  {
    [ -n "${2:-}" ] && printf 'plan_tier: %s\n' "$2"
    [ -n "${3:-}" ] && printf 'execution_lane: %s\n' "$3"
    printf '# 测试计划 fixture（selftest-plan-audit-gate）\n\n'
    [ -n "${4:-}" ] && printf '%s\n\n' "$4"
    printf '## 🎯 用户需求原文\n- **R1**: 计划审计门机器强门（fixture 需求锚）\n\n'
    printf '### R→VC 映射\n- R1→VC-1\n\n'
    printf '## 🧮 根源覆盖表\n\n| 来源 | 覆盖 |\n|------|------|\n| 51.1 | fixture |\n'
  } > "$1/task_plan.md"
}
# progress.md 构造器
mkprog() { local d="$1"; shift; printf '%s\n' "$@" > "$d/progress.md"; }

run_ck() { bash "$CK" "$1" >"$1/.ag_out" 2>&1; echo $?; }

# ── PAG-01 规范示意形态 APPROVED 通过（r3; `- 问题清单: 无`）──────────────────
D="$ROOT/c01"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **APPROVED**' '- 问题清单: 无'
rc=$(run_ck "$D"); [ "$rc" -eq 0 ] && ok 01 "规范示意 APPROVED rc0" || bad 01 "规范示意 APPROVED 期望 rc0 实得 $rc"

# ── PAG-02 真实生产形态 APPROVED 通过（r7; R6 段字节形态 `- 问题清单（留档，不阻断）:`——R7 I-1）──
D="$ROOT/c02"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R6] 2026-11-17 计划独立审计第 6 轮' '- 轮次: R6 | 审计体: critic | 结论: **APPROVED**（0 CRITICAL / 0 IMPORTANT；残留留档）' '- 问题清单（留档，不阻断）:' '  - W-1[W] 留档' '- 审计体: critic'
rc=$(run_ck "$D"); [ "$rc" -eq 0 ] && ok 02 "真实生产形态 APPROVED rc0（容忍括注 token）" || bad 02 "真实生产形态期望 rc0 实得 $rc"

# ── PAG-03 无留痕拒锁（progress.md 存在但空=rc1, R7 Q-2）──────────────────────
D="$ROOT/c03"; mkplan "$D" standard L1; : > "$D/progress.md"
rc=$(run_ck "$D"); [ "$rc" -eq 1 ] && ok 03 "无留痕（空文件）rc1" || bad 03 "无留痕期望 rc1 实得 $rc"

# ── PAG-04 无声明 → rc0 + SKIP legacy-no-decl（W-2 legacy 分支判据）───────────
D="$ROOT/c04"; mkplan "$D" "" ""
rc=$(run_ck "$D"); out=$(cat "$D/.ag_out")
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'SKIP legacy-no-decl'; then ok 04 "无声明 SKIP legacy-no-decl rc0"; else bad 04 "无声明期望 rc0+SKIP 行, 实得 rc=$rc out=$out"; fi

# ── PAG-05 轻量档行首 [plan-audit-skip] 声明放行 rc0（109.3）──────────────────
D="$ROOT/c05"; mkplan "$D" mini "" '[plan-audit-skip] 109.3 轻量档豁免登记（fixture 声明行）'
rc=$(run_ck "$D"); [ "$rc" -eq 0 ] && ok 05 "轻量档 skip 声明放行 rc0" || bad 05 "轻量档 skip 期望 rc0 实得 $rc"

# ── PAG-06 L1+ 含行首 skip 声明拒锁 rc1（F11 自声明旁路封堵）─────────────────
D="$ROOT/c06"; mkplan "$D" standard L1 '[plan-audit-skip] 试图自声明豁免（fixture）'
rc=$(run_ck "$D"); [ "$rc" -eq 1 ] && ok 06 "L1+ skip 自声明拒锁 rc1" || bad 06 "L1+ skip 期望 rc1 实得 $rc"

# ── PAG-07 mini 单独跳过 rc0（轻量档审计门不适用）────────────────────────────
D="$ROOT/c07"; mkplan "$D" mini ""
rc=$(run_ck "$D"); [ "$rc" -eq 0 ] && ok 07 "mini 单独跳过 rc0" || bad 07 "mini 单独期望 rc0 实得 $rc"

# ── PAG-08 mini×L1 冲突必审 rc1（lane 优先按最严, R1 F6）────────────────────
D="$ROOT/c08"; mkplan "$D" mini L1; : > "$D/progress.md"
rc=$(run_ck "$D"); [ "$rc" -eq 1 ] && ok 08 "mini×L1 冲突必审 rc1" || bad 08 "mini×L1 期望 rc1 实得 $rc"

# ── PAG-09 APPROVED 形态残缺 FAIL rc1（缺 问题清单 token——字面连写冒参见 R7 I-1; 此处彻底缺 token）──
D="$ROOT/c09"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **APPROVED**' '- 备注: 无问题清单行'
rc=$(run_ck "$D"); [ "$rc" -eq 1 ] && ok 09 "形态残缺（缺问题清单 token）rc1" || bad 09 "形态残缺期望 rc1 实得 $rc"

# ── PAG-10 中间态假阳性 rc1（r4: REJECTED 段+后随 H2 修复轮块含反引号 APPROVED 元引用; R6a）──
D="$ROOT/c10"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **REJECTED**' '- 问题清单: C-1' '## 2026-11-17 R1 修复轮' '- 自证: 无审计段级 `结论: **APPROVED**` 预写'
rc=$(run_ck "$D"); [ "$rc" -eq 1 ] && ok 10 "中间态假阳性被拒 rc1" || bad 10 "中间态期望 rc1 实得 $rc"

# ── PAG-11 仅锚定假 PASS 路径（fixture a=r5: REJECTED 段内裸文 APPROVED 意见文本; R7 I-2）──
D="$ROOT/c11"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **REJECTED**' '- 问题清单: C-1' '- 意见: 缺少 结论: **APPROVED** 行，不满足 0C/0I'
rc=$(run_ck "$D"); [ "$rc" -eq 1 ] && ok 11 "fixture a（段内裸文 APPROVED）rc1——锚定约束承重" || bad 11 "fixture a 期望 rc1 实得 $rc"

# ── PAG-12 仅边界假 PASS 路径（fixture b=r6: 后随 H2 块内正规锚定 APPROVED 行; R7 I-2）──
D="$ROOT/c12"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **REJECTED**' '- 问题清单: C-1' '## 2026-11-17 R9 修复轮' '- 轮次: R9 | 审计体: critic | 结论: **APPROVED**' '- 问题清单: 无'
rc=$(run_ck "$D"); [ "$rc" -eq 1 ] && ok 12 "fixture b（后随 H2 块锚定 APPROVED）rc1——边界约束承重" || bad 12 "fixture b 期望 rc1 实得 $rc"

# ── PAG-13 rc2=删除 progress.md 文件（非清空; R7 Q-2 分层契约）+WARN ──────────
D="$ROOT/c13"; mkplan "$D" standard L1; mkprog "$D" 'x'
rm -f "$D/progress.md"
out=$(bash "$CK" "$D" 2>&1); rc=$?
if [ "$rc" -eq 2 ] && printf '%s' "$out" | grep -q 'WARN 判定器输入异常'; then ok 13 "删除 progress.md → rc2+WARN"; else bad 13 "缺文件期望 rc2+WARN, 实得 rc=$rc out=$out"; fi

# ── PAG-14 缓存隔离（同 enforce 档下改留痕→不复用陈旧 PASS; progress 哈希入 cksum, R1 F4）──
# [2026-11-17 CR 修复 I-2] 判别性修正（两轮）：① **第二次 attest 前禁清缓存**（原实现两次都清,
# 对哈希入键零判别力——critic mutation 实证）；② **两次同用 enforce 档**（首版修正误把 env 翻转当
# 判别面——常量化 mutation 复测仍 PASS, 因 env 入键已先差异化 cksum, progress 维度仍未被测）。
# 现判据: 同 enforce+只改 progress.md → 哈希入键则 K2≠K1 miss 重跑拒锁 rc1; 未入键则缓存回放 rc0 → FAIL。
D="$ROOT/c14"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **APPROVED**' '- 问题清单: 无'
spec_fixture_scaffold "$D"; ag_audit_set "$D" APPROVED
clear_cache
SK="--skip-dispatch-check --skip-template-check --skip-fmea-check --skip-goal-check --skip-vc-check"
TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce bash "$AT" $SK "$D/task_plan.md" >/dev/null 2>&1; r_pass=$?
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **REJECTED**' '- 问题清单: X'
ag_audit_set "$D" REJECTED   # 留痕反转同步进 JSON 权威源，缓存隔离命中的是「同 enforce 只改留痕」而非门链差异
TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce bash "$AT" $SK "$D/task_plan.md" >/dev/null 2>&1; r_rej=$?
if [ "$r_pass" -eq 0 ] && [ "$r_rej" -ne 0 ]; then ok 14 "缓存隔离: 同 enforce 只改 progress 留痕→不回放陈旧 PASS（哈希入键生效）"; else bad 14 "缓存隔离期望 0/非0, 实得 $r_pass/$r_rej"; fi
rm -f "$D/.plan-attestation"; clear_cache

# ── PAG-17 off→enforce 递进（env 入键判别; CR I-2 增补 task_plan:79 声明的 enforce→off→enforce 面）──
D="$ROOT/c17"; mkplan "$D" standard L1; : > "$D/progress.md"
spec_fixture_scaffold "$D"   # audits 留空：off 档放行 / enforce 档拒锁由本组用例自行判别
clear_cache
TASK_PLANNER_AUDIT_GATE_ENFORCE=off bash "$AT" $SK "$D/task_plan.md" >/dev/null 2>&1; r_off=$?
TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce bash "$AT" $SK "$D/task_plan.md" >/dev/null 2>&1; r_esc=$?
if [ "$r_off" -eq 0 ] && [ "$r_esc" -ne 0 ]; then ok 17 "off→enforce 递进拒锁（ENFORCE env 入键, off 档缓存不被 enforce 复用）"; else bad 17 "off→enforce 期望 0/非0, 实得 $r_off/$r_esc"; fi
rm -f "$D/.plan-attestation"; clear_cache

# ── PAG-18 --skip-audit-check 逃生（enforce+无留痕仍 rc0+WARN 行; CR I-2 增补未测面）──
TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce bash "$AT" --skip-audit-check $SK "$D/task_plan.md" >"$D/o18" 2>&1; r_skip=$?
if [ "$r_skip" -eq 0 ] && grep -q 'skip-audit-check' "$D/o18"; then ok 18 "--skip-audit-check enforce 下逃生 rc0+WARN"; else bad 18 "skip 逃生期望 rc0+WARN, 实得 rc=$r_skip"; fi
rm -f "$D/.plan-attestation"; clear_cache

# ── PAG-19 enforce+删除 progress.md（rc2 证据缺失）→ 拒锁不写锁（CR W-1 旁路面）────────
D="$ROOT/c19"; mkplan "$D" standard L1; : > "$D/progress.md"
spec_fixture_scaffold "$D"
rm -f "$D/progress.md"
TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce bash "$AT" $SK "$D/task_plan.md" >"$D/o19" 2>&1; r_del=$?
if [ "$r_del" -ne 0 ] && [ ! -f "$D/.plan-attestation" ] && grep -q 'audit-gate' "$D/o19"; then
  ok 19 "enforce+删 progress.md（rc2）拒锁不写锁——证据缺失不得旁路"
else
  bad 19 "enforce+删文件期望 rc≠0/无锁, 实得 rc=$r_del 锁=$(test -f "$D/.plan-attestation" && echo 有 || echo 无)"
fi
clear_cache

# ── PAG-15 attest enforce 无留痕 → 拒锁 rc≠0 且不写锁（S2 接线真实链路）────────
D="$ROOT/c15"; mkplan "$D" standard L1; : > "$D/progress.md"
spec_fixture_scaffold "$D"
clear_cache
out=$(TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce bash "$AT" $SK "$D/task_plan.md" 2>&1); rc=$?
if [ "$rc" -ne 0 ] && [ ! -f "$D/.plan-attestation" ] && printf '%s' "$out" | grep -q 'audit-gate'; then
  ok 15 "attest enforce 无留痕拒锁 rc≠0 不写锁+audit-gate 行"
else
  bad 15 "enforce 拒锁期望 rc≠0/无锁/含 audit-gate, 实得 rc=$rc 锁=$(test -f "$D/.plan-attestation" && echo 有 || echo 无)"
fi

# ── PAG-16 attest APPROVED → 放行 rc0 且写锁（含 [audit-gate] PASS 行）─────────
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **APPROVED**' '- 问题清单: 无'
ag_audit_set "$D" APPROVED   # JSON 权威源同步末轮 APPROVED，MD 留痕与 state 同口径
clear_cache
out=$(TASK_PLANNER_AUDIT_GATE_ENFORCE=enforce bash "$AT" $SK "$D/task_plan.md" 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [ -f "$D/.plan-attestation" ] && printf '%s' "$out" | grep -q 'audit-gate'; then
  ok 16 "attest APPROVED 放行 rc0 写锁+audit-gate PASS 行"
else
  bad 16 "APPROVED 放行期望 rc0/有锁/含 audit-gate, 实得 rc=$rc 锁=$(test -f "$D/.plan-attestation" && echo 有 || echo 无)"
fi

# ── PAG-20 JSON shim 无进展 reason 全文透传（2026-11-21 task-audit-rework-cap-20261121）────
D="$ROOT/c20"; mkplan "$D" standard L1; : > "$D/progress.md"
python3 "$CORE_SCRIPTS/planctl.py" init --task-id t20 --plan-dir "$D" >/dev/null 2>&1
# [2026-12-03 缺陷9 适配] audit-add 契约新增 --artifact 必填。
printf 'APPROVED\n' > "$D/audit-artifact.md"
for _r in 1 2 3; do
  python3 "$CORE_SCRIPTS/planctl.py" audit-add --round "$_r" --verdict REJECTED --by critic \
    --issues-json '[{"key":"I-5","severity":"I","state":"open"}]' --plan-dir "$D" \
    --artifact "$D/audit-artifact.md" >/dev/null 2>&1
done
out=$(bash "$CK" "$D" 2>&1); rc=$?
if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'NO_PROGRESS_STREAK_3 ESCALATE_USER_DECISION_REQUIRED' \
   && printf '%s' "$out" | grep -q '<details: R1={I-5}, R2={I-5}, R3={I-5}>'; then
  ok 20 "JSON shim 无进展 reason 全文透传（details 未截断）rc1"
else
  bad 20 "JSON shim 无进展期望 rc1+完整 reason, 实得 rc=$rc out=$out"
fi

# ── PAG-21 MD fallback 显式 key 解析无进展（去「残留/修复中」尾缀, 同一 I-5 三轮）────────
D="$ROOT/c21"; mkplan "$D" standard L1
mkprog "$D" \
 '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - I-5 残留' \
 '## [plan-audit-R2] fixture' '- 轮次: R2 | 审计体: critic | 结论: **REJECTED**' '- 问题清单（留档）:' '  - I-5残留' \
 '## [plan-audit-R3] fixture' '- 轮次: R3 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - I-5 修复中'
out=$(bash "$CK" "$D" 2>&1); rc=$?
if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'NO_PROGRESS_STREAK_3' \
   && printf '%s' "$out" | grep -q 'R3={I-5}'; then
  ok 21 "MD fallback 显式 I-5 key 三轮不下降 rc1"
else
  bad 21 "MD fallback 无进展期望 rc1+NO_PROGRESS, 实得 rc=$rc out=$out"
fi

# ── PAG-22 无显式 key → 保守 WARN NO_ISSUE_KEYS legacy + 原末段判定（不硬升级）──────────
D="$ROOT/c22"; mkplan "$D" standard L1
mkprog "$D" '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **APPROVED**' '- 问题清单: 无'
out=$(bash "$CK" "$D" 2>&1); rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'WARN NO_ISSUE_KEYS legacy' \
   && printf '%s' "$out" | grep -q '\[audit-gate\] PASS'; then
  ok 22 "无显式 key 保守 WARN legacy + 原判定 rc0"
else
  bad 22 "无 key 期望 rc0+WARN+PASS, 实得 rc=$rc out=$out"
fi

# ── PAG-23 末轮 APPROVED 收敛不误伤（3 轮同 key 后 R4 APPROVED → PASS）──────────────────
D="$ROOT/c23"; mkplan "$D" standard L1
mkprog "$D" \
 '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - I-5 残留' \
 '## [plan-audit-R2] fixture' '- 轮次: R2 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - I-5 残留' \
 '## [plan-audit-R3] fixture' '- 轮次: R3 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - I-5 残留' \
 '## [plan-audit-R4] fixture' '- 轮次: R4 | 审计体: critic | 结论: **APPROVED**' '- 问题清单: 无'
out=$(bash "$CK" "$D" 2>&1); rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q '\[audit-gate\] PASS' \
   && ! printf '%s' "$out" | grep -q 'NO_PROGRESS_STREAK_3'; then
  ok 23 "3 轮同 key 后末轮 APPROVED → PASS（收敛不误伤）"
else
  bad 23 "末轮 APPROVED 期望 rc0+PASS, 实得 rc=$rc out=$out"
fi

# ── PAG-24 仅 W/N key 重复不触发（开放 C/I key 集为空）──────────────────────────────────
D="$ROOT/c24"; mkplan "$D" standard L1
mkprog "$D" \
 '## [plan-audit-R1] fixture' '- 轮次: R1 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - W-1 留档' '  - N-1 留档' \
 '## [plan-audit-R2] fixture' '- 轮次: R2 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - W-1 留档' '  - N-1 留档' \
 '## [plan-audit-R3] fixture' '- 轮次: R3 | 审计体: critic | 结论: **REJECTED**' '- 问题清单:' '  - W-1 留档' '  - N-1 留档'
out=$(bash "$CK" "$D" 2>&1); rc=$?
if [ "$rc" -eq 1 ] && ! printf '%s' "$out" | grep -q 'NO_PROGRESS_STREAK_3'; then
  ok 24 "仅 W/N key 重复不触发无进展止损 rc1（原末段 REJECTED 判定）"
else
  bad 24 "W/N 重复期望 rc1 且无 NO_PROGRESS, 实得 rc=$rc out=$out"
fi

clear_cache
printf 'Total: %d PASS=%d FAIL=%d\n' $((PASS+FAIL)) "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
