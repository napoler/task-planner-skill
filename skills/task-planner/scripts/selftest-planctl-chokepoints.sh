#!/usr/bin/env bash
# selftest-planctl-chokepoints.sh — planctl 写阶段拆分/首次开工 + attest 锁定的调研门必经点行为级回归
#
# What:
#   在 repo/skills/task-planner/scripts 三层夹具里真跑被改脚本并断言 rc 与关键输出行：
#     T01 合规工程面计划（requirements 含"接口"、resources 一条可解析 path:line）→ add --section phases rc=0；
#     T02 同夹具删 resources → add --section phases rc=3 且 stderr 含 "[research-gate] FAIL F1"，phase 未落盘；
#     T03 phase-start 两态：无 resources rc=3 / 补回 resources rc=0；
#     T04 check-research-footing.sh --only F1 无资源 rc=1 / 有资源 rc=0、--only F3 rc=2；
#         不带 --only 时与 git show master 的同版脚本在同一夹具对账（仅允许 I8 的 WARN F4 SKIP 差异）；
#     T05 静态断言 attest-plan.sh 的 F1 门调用位于写 .plan-attestation 之前（报告三处行号）；
#     T06 set --field outcome=COMPLETE 遇收尾门 rc=1 → rc=3 且 outcome/verified 未落盘；
#     T07 收尾门 rc=0 → rc=0 且 verified.rc=0，render 派生视图出现 verified: check-complete rc=0；
#     T08 收尾门 rc=1 + --force-unverified → rc=0 且 verified.forced=true，视图标「未经终验（forced）」；
#     T09 收尾门 rc=1 但写 PARTIAL → rc=0 且无 verified（非完成态不触发门，向后兼容）。
# Why:
#   守护缺陷1 修复：调研门四个必经点接线（2026-12-03 task-gate-fix-20261203-a/A-1+A-2+A-3）。
#   旧实现只在收尾 check-complete.sh 调一次门；先写阶段/先开工/先锁定即可绕过"先查文档再动手"。
#   本回归用真实命令的 rc、输出行与 git 基线对账守住四个入口，避免只改提示语的假修复。
#   [2026-12-03 S7] 补 T06-T09：完成态是状态机终点，旧口径可无终验直写 COMPLETE；用确定性
#   rc 桩把「拦截/放行/强制留痕/非完成态不触发」四态固定在同一个夹具上，避免只补提示语的假修复。
#   夹具三层布局是 planctl.py 的硬约束（REPO_ROOT=SCRIPT_DIR.parents[2]）；schemas/ 与 templates/
#   两份只读副本仅用于让 init/commit 的 jsonschema 叠加校验在夹具内可运行（不改被判源码）。
# 退出码：0=全部断言 PASS；1=任一断言 FAIL；2=夹具/环境搭建失败（非断言失败）。
# [2026-12-03] 新建：S6/A-8 交付物；夹具留在工作树 tmp/ 供复核，不做 rm -rf。
# [2026-12-03] S7/A-8 追加：T06-T09（完成绑定四态）与独立 plan 夹具；不改 S6 既有断言。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
[ -d "$REPO_ROOT/tmp" ] || mkdir -p "$REPO_ROOT/tmp" || { echo "[pchk] rc2: 无法建 tmp 目录" >&2; exit 2; }
FIXTURE="$(mktemp -d "$REPO_ROOT/tmp/selftest-planctl-chokepoints.XXXXXX")" || {
  echo "[pchk] rc2: mktemp 失败" >&2; exit 2;
}
S="$FIXTURE/repo/skills/task-planner/scripts"
PLAN="$FIXTURE/repo/plans/p_ok"
BAD="$FIXTURE/repo/plans/p_f1bad"
# [2026-12-03 S7] T06-T09 用独立计划，避免完成态写入影响 S6 的 T01-T05 夹具与彼此证据。
P_GATE="$FIXTURE/repo/plans/p_gate"
P_PARTIAL="$FIXTURE/repo/plans/p_partial"
mkdir -p "$S" "$FIXTURE/repo/skills/task-planner/schemas" \
         "$FIXTURE/repo/skills/task-planner/templates" "$PLAN" "$BAD" "$P_GATE" "$P_PARTIAL" || {
  echo "[pchk] rc2: 夹具目录创建失败: $FIXTURE" >&2; exit 2;
}
# [2026-12-03 S7] 门脚本按 SCRIPT_DIR 定位，真实 check-complete.sh 也须进三层夹具，
# 再由 write_gate_stub 覆盖为确定性 rc 桩（保留原名，planctl 不感知测试替换）。
for f in planctl.py check-research-footing.sh attest-plan.sh check-complete.sh; do
  cp "$SCRIPT_DIR/$f" "$S/$f" || { echo "[pchk] rc2: 复制 $f 失败" >&2; exit 2; }
done
# [2026-12-03 task-gate-fix-20261203-e 条15拆分回归] planctl.py 拆分后运行时依赖 scripts/lib/planctl_*.py；
# check-complete.sh 依赖 scripts/lib/cc-*.sh。夹具必须复制 lib/，否则 import/source 失败（rc2 假阴性）。
mkdir -p "$S/lib" || { echo "[pchk] rc2: 建 lib 目录失败" >&2; exit 2; }
cp "$SCRIPT_DIR"/lib/*.py "$SCRIPT_DIR"/lib/*.sh "$S/lib/" || { echo "[pchk] rc2: 复制 lib/* 失败" >&2; exit 2; }
cp "$SCRIPT_DIR/../schemas/plan-state.schema.json" "$FIXTURE/repo/skills/task-planner/schemas/" || {
  echo "[pchk] rc2: 复制 schema 失败" >&2; exit 2;
}
cp "$SCRIPT_DIR/../templates/plan-state.json" "$FIXTURE/repo/skills/task-planner/templates/" || {
  echo "[pchk] rc2: 复制 template 失败" >&2; exit 2;
}
# [2026-12-07 task-satellite-migration-20261207 迁移回归修复] 门/规则脚本已迁卫星，核心仅留转发壳；
#   planctl.py / attest-plan.sh 调用的 check-research-footing/check-spec-baseline 等经 ../.. 解析到卫星实现。
#   原夹具只建 task-planner 三层，卫星缺失 → 转发壳 exit 2 → 调研门 fail-open 放行，T02/T03/T04 拦截断言全 FAIL
#   （13F）。修法：按卫星布局镜像各兄弟技能 scripts/references/SKILL.md + 核心 config/references，
#   使 CORE_ROOT 解析到夹具 task-planner。断言本体零改动。
cp "$SCRIPT_DIR/../config.json" "$FIXTURE/repo/skills/task-planner/config.json" || {
  echo "[pchk] rc2: 复制 config 失败" >&2; exit 2;
}
cp -r "$SCRIPT_DIR/../references/." "$FIXTURE/repo/skills/task-planner/references/" 2>/dev/null || true
for _sat_root in "$SCRIPT_DIR"/../../*/; do
  _sat="$(basename "$_sat_root")"
  [ "$_sat" = task-planner ] && continue
  mkdir -p "$FIXTURE/repo/skills/$_sat"
  for _sub in scripts references; do
    [ -d "$_sat_root/$_sub" ] && cp -r "$_sat_root/$_sub" "$FIXTURE/repo/skills/$_sat/$_sub"
  done
  [ -f "$_sat_root/SKILL.md" ] && cp "$_sat_root/SKILL.md" "$FIXTURE/repo/skills/$_sat/SKILL.md"
done
printf 'anchor line one\nanchor line two\n' > "$FIXTURE/repo/anchor.md" || {
  echo "[pchk] rc2: 建锚点夹具文件失败" >&2; exit 2;
}

PASS=0
FAIL=0
ok() { PASS=$((PASS + 1)); printf '[PASS] %s\n' "$1"; }
no() { FAIL=$((FAIL + 1)); printf '[FAIL] %s\n' "$1" >&2; }
assert_eq() { # label actual expected
  if [ "$2" = "$3" ]; then ok "$1 (实际=$2)"; else no "$1 (实际=$2 / 期望=$3)"; fi
}
assert_has() { # label haystack needle
  case "$2" in *"$3"*) ok "$1 (命中: $3)" ;; *) no "$1 (未命中: $3)" ;; esac
}
assert_nonempty() { # label value
  if [ -n "$2" ]; then ok "$1 (实际=$2)"; else no "$1 (实际为空)"; fi
}
assert_no() { # label haystack needle（反向断言：不应出现）
  case "$2" in *"$3"*) no "$1 (不应命中却命中: $3)" ;; *) ok "$1 (确认无: $3)" ;; esac
}
setup_die() { echo "[pchk] rc2: 夹具准备失败($1)，详见 $FIXTURE" >&2; exit 2; }

# write_gate_stub — 在夹具 scripts/ 写固定 rc 的 check-complete.sh 桩。
# What（2026-12-03 S7/A-8）：覆盖夹具内由源码复制来的同名门脚本，桩打印带 rc 与实参的标记行。
# Why：planctl._completion_gate 以 SCRIPT_DIR/check-complete.sh 定位门；真门依赖全仓状态不可控，
#   确定性 rc 桩才能在同一夹具上复现拦截/放行/强制/不触发四态，并用标记行证明门确实被调用。
write_gate_stub() { # rc
  local rc="$1"
  cat > "$S/check-complete.sh" <<STUB
#!/usr/bin/env bash
# [2026-12-03 S7] 测试桩：模拟收尾检查 rc=$rc（非产品脚本，仅夹具内生效）
printf '[completion-gate] STUB check-complete rc=$rc args=%s\n' "\$*"
exit $rc
STUB
  chmod +x "$S/check-complete.sh" || setup_die "chmod check-complete 桩 rc=$rc"
}

REQ='{"id":"R1","text":"实现接口契约并登记可解析来源","type":"手段","vc":[],"tags":[]}'
PH1='{"id":"P1","name":"阶段一","status":"pending","s_units":[],"v_checks":[],"tags":[],"started":""}'
PH2='{"id":"P2","name":"阶段二","status":"pending","s_units":[],"v_checks":[],"tags":[],"started":""}'
RES="{\"id\":\"S1\",\"locator\":\"$FIXTURE/repo/anchor.md:2\"}"

python3 "$S/planctl.py" init --plan-dir "$PLAN" --task-id PCHK-OK --tier standard --lane L1 \
  >"$FIXTURE/setup.out" 2>"$FIXTURE/setup.err" || setup_die "init ok plan"
python3 "$S/planctl.py" init --plan-dir "$BAD" --task-id PCHK-BAD --tier standard --lane L1 \
  >>"$FIXTURE/setup.out" 2>>"$FIXTURE/setup.err" || setup_die "init bad plan"
python3 "$S/planctl.py" add --plan-dir "$PLAN" --section requirements --json "$REQ" \
  >>"$FIXTURE/setup.out" 2>>"$FIXTURE/setup.err" || setup_die "add requirements ok"
python3 "$S/planctl.py" add --plan-dir "$BAD" --section requirements --json "$REQ" \
  >>"$FIXTURE/setup.out" 2>>"$FIXTURE/setup.err" || setup_die "add requirements bad"
python3 "$S/planctl.py" add --plan-dir "$PLAN" --section resources --json "$RES" \
  >>"$FIXTURE/setup.out" 2>>"$FIXTURE/setup.err" || setup_die "add resources ok"

# ── T01 正控制：有可解析来源 → add --section phases 放行 ──────────────────
python3 "$S/planctl.py" add --plan-dir "$PLAN" --section phases --json "$PH1" \
  >"$FIXTURE/t01.out" 2>"$FIXTURE/t01.err"; T01_RC=$?
assert_eq "T01 add phases rc" "$T01_RC" 0
assert_has "T01 返回体含新增 phase" "$(cat "$FIXTURE/t01.out")" '"id": "P1"'
printf '[T01] rc=%s 证据行: %s\n' "$T01_RC" \
  "$(grep -m1 -F '"section": "phases"' "$FIXTURE/t01.out" || true)"

# ── T02 负控制：删 resources → add --section phases 拦截 ──────────────────
python3 "$S/planctl.py" delete --plan-dir "$PLAN" --section resources --id S1 \
  >"$FIXTURE/t02-del.out" 2>"$FIXTURE/t02-del.err" || setup_die "delete resources"
python3 "$S/planctl.py" add --plan-dir "$PLAN" --section phases --json "$PH2" \
  >"$FIXTURE/t02.out" 2>"$FIXTURE/t02.err"; T02_RC=$?
assert_eq "T02 add phases rc" "$T02_RC" 3
assert_has "T02 stderr 含 FAIL F1" "$(cat "$FIXTURE/t02.err")" '[research-gate] FAIL F1'
PHASES_AFTER="$(python3 "$S/planctl.py" get --plan-dir "$PLAN" --section phases 2>>"$FIXTURE/t02.err")"
case "$PHASES_AFTER" in
  *'"P2"'*) no "T02 被拦截后 P2 未落盘 (实际: P2 已写入)" ;;
  *) ok "T02 被拦截后 P2 未落盘" ;;
esac
printf '[T02] rc=%s 证据行: %s | %s\n' "$T02_RC" \
  "$(grep -m1 -F '[research-gate] FAIL F1' "$FIXTURE/t02.err" || true)" \
  "$(grep -m1 -F '[next]' "$FIXTURE/t02.err" || true)"

# ── T03 phase-start 两态 ──────────────────────────────────────────────────
python3 "$S/planctl.py" phase-start --plan-dir "$PLAN" --id P1 \
  >"$FIXTURE/t03a.out" 2>"$FIXTURE/t03a.err"; T03A_RC=$?
assert_eq "T03a phase-start 无 resources rc" "$T03A_RC" 3
assert_has "T03a stderr 含 FAIL F1" "$(cat "$FIXTURE/t03a.err")" '[research-gate] FAIL F1'
python3 "$S/planctl.py" add --plan-dir "$PLAN" --section resources --json "$RES" \
  >>"$FIXTURE/setup.out" 2>>"$FIXTURE/setup.err" || setup_die "re-add resources"
python3 "$S/planctl.py" phase-start --plan-dir "$PLAN" --id P1 \
  >"$FIXTURE/t03b.out" 2>"$FIXTURE/t03b.err"; T03B_RC=$?
assert_eq "T03b phase-start 补回 resources rc" "$T03B_RC" 0
assert_has "T03b 返回体含 in_progress" "$(cat "$FIXTURE/t03b.out")" '"status": "in_progress"'
printf '[T03] 无资源 rc=%s / 补回资源 rc=%s 证据行: %s | %s\n' "$T03A_RC" "$T03B_RC" \
  "$(grep -m1 -F '[research-gate] FAIL F1' "$FIXTURE/t03a.err" || true)" \
  "$(grep -m1 -F '"status": "in_progress"' "$FIXTURE/t03b.out" || true)"

# ── T04 --only 单选 + 缺省输出对 git master 基线 ─────────────────────────
bash "$S/check-research-footing.sh" "$BAD" --enforce --only F1 \
  >"$FIXTURE/t04-f1bad.out" 2>"$FIXTURE/t04-f1bad.err"; T04_F1BAD_RC=$?
assert_eq "T04 --only F1 无资源 rc" "$T04_F1BAD_RC" 1
assert_has "T04 --only F1 无资源输出含 FAIL F1" \
  "$(cat "$FIXTURE/t04-f1bad.out")" '[research-gate] FAIL F1'
bash "$S/check-research-footing.sh" "$PLAN" --enforce --only F1 \
  >"$FIXTURE/t04-f1ok.out" 2>"$FIXTURE/t04-f1ok.err"; T04_F1OK_RC=$?
assert_eq "T04 --only F1 有资源 rc" "$T04_F1OK_RC" 0
assert_has "T04 --only F1 有资源输出含 PASS F1" \
  "$(cat "$FIXTURE/t04-f1ok.out")" '[research-gate] PASS F1'
bash "$S/check-research-footing.sh" "$PLAN" --enforce --only F3 \
  >"$FIXTURE/t04-f3.out" 2>"$FIXTURE/t04-f3.err"; T04_F3_RC=$?
assert_eq "T04 --only F3 rc" "$T04_F3_RC" 2
assert_has "T04 --only F3 报非法取值" "$(cat "$FIXTURE/t04-f3.err")" '--only 取值非法: F3'
printf '[T04] --only F1 无资源 rc=%s / 有资源 rc=%s / --only F3 rc=%s 证据行: %s | %s | %s\n' \
  "$T04_F1BAD_RC" "$T04_F1OK_RC" "$T04_F3_RC" \
  "$(grep -m1 -F '[research-gate] FAIL F1' "$FIXTURE/t04-f1bad.out" || true)" \
  "$(grep -m1 -F '[research-gate] PASS F1' "$FIXTURE/t04-f1ok.out" || true)" \
  "$(grep -m1 -F -- '--only 取值非法' "$FIXTURE/t04-f3.err" || true)"

bash "$S/check-research-footing.sh" "$PLAN" --enforce \
  >"$FIXTURE/t04-cur.out" 2>"$FIXTURE/t04-cur.err"; T04_CUR_RC=$?
git -C "$REPO_ROOT" show master:skills/task-planner/scripts/check-research-footing.sh \
  >"$S/master-check-research-footing.sh" 2>"$FIXTURE/t04-git.err"; T04_GIT_RC=$?
assert_eq "T04 git show master 门脚本 rc" "$T04_GIT_RC" 0
if [ "$T04_GIT_RC" -eq 0 ]; then
  bash "$S/master-check-research-footing.sh" "$PLAN" --enforce \
    >"$FIXTURE/t04-master.out" 2>"$FIXTURE/t04-master.err"; T04_MASTER_RC=$?
  assert_eq "T04 master 版同夹具 rc" "$T04_MASTER_RC" 0
  assert_eq "T04 当前版同夹具 rc" "$T04_CUR_RC" 0
  cat "$FIXTURE/t04-cur.out" "$FIXTURE/t04-cur.err" > "$FIXTURE/t04-cur.all"
  cat "$FIXTURE/t04-master.out" "$FIXTURE/t04-master.err" > "$FIXTURE/t04-master.all"
  # I8（A-5）在关键词判非工程面时多打一行 WARN F4 SKIP；除此以外输出必须逐字节一致。
  # [2026-12-05 task-research-first-20261205] Rule 130 差异面扩展：当前版多 F7= 汇总字段与 SKIP F7 明细行
  #   （Rule 130.2 增补行为，语义等价演进；滤除后再对账）。
  I8_WARN='[research-gate] WARN F4 SKIP: 关键词判非工程面（未显式声明）'
  grep -vF "$I8_WARN" "$FIXTURE/t04-cur.all" | sed -E '/^\[research-gate\] SKIP F7:/d; s/ F7=[^ ]*$//' > "$FIXTURE/t04-cur.filtered" || true
  grep -vF "$I8_WARN" "$FIXTURE/t04-master.all" | sed -E '/^\[research-gate\] SKIP F7:/d; s/ F7=[^ ]*$//' > "$FIXTURE/t04-master.filtered" || true
  diff -u "$FIXTURE/t04-master.filtered" "$FIXTURE/t04-cur.filtered" > "$FIXTURE/t04-diff.filtered"
  T04_DIFF_RC=$?
  assert_eq "T04 当前版 vs master 缺省输出（滤除 I8 WARN 后）一致" "$T04_DIFF_RC" 0
  diff -u "$FIXTURE/t04-master.all" "$FIXTURE/t04-cur.all" > "$FIXTURE/t04-diff.raw" || true
  RAW_DIFF="$(cat "$FIXTURE/t04-diff.raw")"
  if [ -z "$RAW_DIFF" ]; then
    printf '[T04] 缺省对账: 当前版与 master 输出无差异（rc cur=%s / master=%s）\n' "$T04_CUR_RC" "$T04_MASTER_RC"
  else
    printf '[T04] 缺省对账差异（仅允许 I8 WARN）:\n%s\n' "$RAW_DIFF"
  fi
fi

# ── T05 attest-plan.sh 静态接线：F1 调用在写 .plan-attestation 之前 ───────
RF_LINE="$(grep -n -m1 -F '_rf_script="$SCRIPT_DIR/check-research-footing.sh"' "$S/attest-plan.sh" | cut -d: -f1)"
CALL_LINE="$(grep -n -m1 -F -- '--only F1' "$S/attest-plan.sh" | cut -d: -f1)"
WRITE_LINE="$(grep -n -m1 -F '> "$attest_file"' "$S/attest-plan.sh" | cut -d: -f1)"
assert_nonempty "T05 存在 check-research-footing.sh 绑定行" "${RF_LINE:-}"
assert_nonempty "T05 存在 --only F1 调用行" "${CALL_LINE:-}"
assert_nonempty "T05 存在写 .plan-attestation 行" "${WRITE_LINE:-}"
if [ -n "${RF_LINE:-}" ] && [ -n "${CALL_LINE:-}" ] && [ -n "${WRITE_LINE:-}" ]; then
  if [ "$CALL_LINE" -gt "$RF_LINE" ] && [ "$CALL_LINE" -le "$((RF_LINE + 5))" ]; then
    ok "T05 F1 调用紧随门脚本绑定 (绑定=$RF_LINE / 调用=$CALL_LINE)"
  else
    no "T05 F1 调用未紧随门脚本绑定 (绑定=${RF_LINE:-?} / 调用=${CALL_LINE:-?})"
  fi
  if [ "$CALL_LINE" -lt "$WRITE_LINE" ]; then
    ok "T05 F1 调用在写 attestation 之前 (调用=$CALL_LINE / 写=$WRITE_LINE)"
  else
    no "T05 F1 调用不在写 attestation 之前 (调用=$CALL_LINE / 写=$WRITE_LINE)"
  fi
fi
printf '[T05] 行号: 门脚本绑定=%s / --only F1 调用=%s / 写 .plan-attestation=%s\n' \
  "${RF_LINE:-N/A}" "${CALL_LINE:-N/A}" "${WRITE_LINE:-N/A}"

# ── T06-T09 完成态绑定四态（2026-12-03 S7/A-8）───────────────────────────
# 两计划先 init+render：让 task_plan.md 存在，门接过真实 plan 文件参数；否则 planctl 会
# 走「plan 文件不存在早退 rc=0」旁路口，桩虽仍生效但证据里会混入门未运行的 WARN。
for p in "$P_GATE" "$P_PARTIAL"; do
  python3 "$S/planctl.py" init --plan-dir "$p" --task-id PCHK-GATE --tier standard --lane L1 \
    >>"$FIXTURE/setup.out" 2>>"$FIXTURE/setup.err" || setup_die "init gate plan $p"
  python3 "$S/planctl.py" render --plan-dir "$p" \
    >>"$FIXTURE/setup.out" 2>>"$FIXTURE/setup.err" || setup_die "render gate plan $p"
done

# ── T06 失效证据固定：门 rc=1 → 拒绝写 COMPLETE（rc=3，无 verified）──────
write_gate_stub 1
python3 "$S/planctl.py" set --plan-dir "$P_GATE" --field outcome --value '{"result":"COMPLETE"}' \
  >"$FIXTURE/t06.out" 2>"$FIXTURE/t06.err"; T06_RC=$?
assert_eq "T06 门 rc=1 时 set COMPLETE rc" "$T06_RC" 3
T06_GET="$(python3 "$S/planctl.py" get --plan-dir "$P_GATE" --section outcome 2>>"$FIXTURE/t06.err")"
T06_GET_RC=$?
assert_eq "T06 被拦截后 get outcome rc（未设置）" "$T06_GET_RC" 1
assert_no "T06 被拦截后 outcome 无 verified" "$T06_GET" '"verified"'
assert_no "T06 被拦截后 COMPLETE 未落盘" "$T06_GET" '"COMPLETE"'
assert_has "T06 stderr 含强制写入回退提示" "$(cat "$FIXTURE/t06.err")" \
  '[next] 按上方收尾检查失败项修正后重试'
printf '[T06] set rc=%s / get rc=%s 证据行: %s | %s\n' "$T06_RC" "$T06_GET_RC" \
  "$(grep -m1 -F '[completion-gate] STUB' "$FIXTURE/t06.err" || true)" \
  "$(grep -m1 -F '[next]' "$FIXTURE/t06.err" || true)"

# ── T07 修复后放行：门 rc=0 → rc=0 + verified.rc=0 + 派生视图回执 ────────
write_gate_stub 0
python3 "$S/planctl.py" set --plan-dir "$P_GATE" --field outcome --value '{"result":"COMPLETE"}' \
  >"$FIXTURE/t07.out" 2>"$FIXTURE/t07.err"; T07_RC=$?
assert_eq "T07 门 rc=0 时 set COMPLETE rc" "$T07_RC" 0
T07_GET="$(python3 "$S/planctl.py" get --plan-dir "$P_GATE" --section outcome 2>>"$FIXTURE/t07.err")"
assert_has "T07 verified.gate 为 check-complete.sh" "$T07_GET" '"gate": "check-complete.sh"'
assert_has "T07 verified.rc==0" "$T07_GET" '"rc": 0'
python3 "$S/planctl.py" render --plan-dir "$P_GATE" \
  >"$FIXTURE/t07-render.out" 2>"$FIXTURE/t07-render.err"; T07_RENDER_RC=$?
assert_eq "T07 render rc" "$T07_RENDER_RC" 0
T07_VIEW="$(cat "$P_GATE/verification.md" "$P_GATE/task_plan.md" 2>/dev/null || true)"
assert_has "T07 派生视图显示终验回执" "$T07_VIEW" 'verified: check-complete rc=0'
printf '[T07] set rc=%s / render rc=%s 证据行: %s | %s\n' "$T07_RC" "$T07_RENDER_RC" \
  "$(grep -m1 -F '"rc": 0' "$FIXTURE/t07.out" || true)" \
  "$(grep -m1 -F 'verified: check-complete rc=0' "$P_GATE/verification.md" || true)"

# ── T08 强制写入留痕：门 rc=1 + --force-unverified → forced=true + 视图警示 ─
write_gate_stub 1
python3 "$S/planctl.py" set --plan-dir "$P_GATE" --field outcome \
  --value '{"result":"COMPLETE"}' --force-unverified \
  >"$FIXTURE/t08.out" 2>"$FIXTURE/t08.err"; T08_RC=$?
assert_eq "T08 强制写 COMPLETE rc" "$T08_RC" 0
T08_GET="$(python3 "$S/planctl.py" get --plan-dir "$P_GATE" --section outcome 2>>"$FIXTURE/t08.err")"
assert_has "T08 verified.forced==true" "$T08_GET" '"forced": true'
assert_has "T08 verified.rc 保留门失败值 1" "$T08_GET" '"rc": 1'
assert_has "T08 stderr 明示强制非终验通过" "$(cat "$FIXTURE/t08.err")" \
  'planctl: [completion-gate] WARN 收尾检查 rc=1'
python3 "$S/planctl.py" render --plan-dir "$P_GATE" \
  >"$FIXTURE/t08-render.out" 2>"$FIXTURE/t08-render.err"; T08_RENDER_RC=$?
assert_eq "T08 render rc" "$T08_RENDER_RC" 0
T08_VIEW="$(cat "$P_GATE/verification.md" "$P_GATE/task_plan.md" 2>/dev/null || true)"
assert_has "T08 派生视图显示强制未终验" "$T08_VIEW" 'verified: 未经终验（forced）'
printf '[T08] set rc=%s / render rc=%s 证据行: %s | %s\n' "$T08_RC" "$T08_RENDER_RC" \
  "$(grep -m1 -F '"forced": true' "$FIXTURE/t08.out" || true)" \
  "$(grep -m1 -F 'verified: 未经终验（forced）' "$P_GATE/verification.md" || true)"

# ── T09 非 COMPLETE 不触发门：门仍 rc=1，写 PARTIAL 照常放行 ─────────────
python3 "$S/planctl.py" set --plan-dir "$P_PARTIAL" --field outcome --value '{"result":"PARTIAL"}' \
  >"$FIXTURE/t09.out" 2>"$FIXTURE/t09.err"; T09_RC=$?
assert_eq "T09 写 PARTIAL 不被门拦截 rc" "$T09_RC" 0
T09_GET="$(python3 "$S/planctl.py" get --plan-dir "$P_PARTIAL" --section outcome 2>>"$FIXTURE/t09.err")"
assert_has "T09 PARTIAL 已落盘" "$T09_GET" '"result": "PARTIAL"'
assert_no "T09 非 COMPLETE 无 verified" "$T09_GET" '"verified"'
assert_no "T09 门未被调用（stderr 无 STUB 标记）" "$(cat "$FIXTURE/t09.err")" '[completion-gate] STUB'
printf '[T09] set rc=%s 证据行: %s | %s\n' "$T09_RC" \
  "$(grep -m1 -F '"result": "PARTIAL"' "$FIXTURE/t09.out" || true)" \
  "$(grep -m1 -F 'STUB' "$FIXTURE/t09.err" || printf 'stderr 无门调用标记')"

TOTAL=$((PASS + FAIL))
printf 'Total: %s PASS=%s FAIL=%s (覆盖 T01-T09: 调研门四入口 + attest 接线 + 完成绑定四态)\n' \
  "$TOTAL" "$PASS" "$FAIL"
printf '[pchk] 夹具留存供复核: %s\n' "$FIXTURE"
if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0
