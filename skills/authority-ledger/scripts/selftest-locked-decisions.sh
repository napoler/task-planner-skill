#!/usr/bin/env bash
# selftest-locked-decisions.sh — Rule 122 既定项不可篡改链判别性自测
# [2026-12-01 task-canon-lock-option-legality-20261201]
# WHAT: 正例必须 PASS、负例必须 FAIL（禁只做存在性 grep）；覆盖台账/封存/锚点/override/阶段闸/终验门锚。
# WHY: Rule 122.8 要求判别性验证——机制若不能区分「合规」与「篡改」，等于没有门。
# 依赖: bash + git + python3；夹具全部在 mktemp -d 下，不动仓库。
set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLANCTL="$CORE_SCRIPTS/planctl.py"
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: 规则卷/模板/门控 lib 改指迁移后真实落点；
#   Why: Rule 122 正文已迁本卫星 references/critical-rules-authority.md，templates/ 与 scripts/lib/ 仍归核心
#   task-planner（卫星不含这两类资源）；旧写法解析到不存在的 authority-ledger/references/critical-rules-part06.md
#   与 authority-ledger/templates|lib，T10a-d 恒 FAIL（假阴性）。
RULES="$SCRIPT_DIR/../references/critical-rules-authority.md"
SLOG_TPL="$CORE_ROOT/templates/user-session-log.md"
DISPATCH_TPL="$CORE_ROOT/templates/subagent_dispatch.md"

PASS=0
FAIL=0
ok() { PASS=$((PASS+1)); echo "[PASS] $*"; }
bad() { FAIL=$((FAIL+1)); echo "[FAIL] $*"; }

T="$(mktemp -d "${TMPDIR:-/tmp}/locked-selftest.XXXXXX")"
trap 'rm -rf "$T"' EXIT
PD="$T/repo/plans/p1"

mkplan() {
    mkdir -p "$PD"
    ( cd "$T/repo" && git init -q && git config user.email t@t && git config user.name t \
      && echo "CAMP anchor line" > anchor.txt && git add -A && git commit -qm init )
    python3 "$PLANCTL" init --plan-dir "$PD" --task-id p1 >/dev/null 2>&1 || return 1
    # P1/D12: #1 承载「大本营+分队营地」供 T02 合法登记；#3 保留给 override 语义。
    cat > "$PD/user-session-log.md" <<'USLOG'
## #1 | 2026-12-01 | 来源：用户裁决
> 营地模型：大本营+分队营地

## #3 | 2026-12-01 | 来源：用户新需求
> 营地设定改成各队独立营
USLOG
    python3 "$PLANCTL" add --plan-dir "$PD" --section phases \
        --json '{"id":"P1","name":"t","status":"in_progress","s_units":[],"v_checks":[]}' >/dev/null
}

# ── 01 无台账 → SKIP rc 0（存量兼容）────────────────────────────────────────
mkplan
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'LOCKED CHECK SKIP'; then
    ok "T01 无台账 SKIP rc=0"
else
    bad "T01 无台账应 SKIP rc=0（got rc=$rc: $out）"
fi

# ── 02 登记+封存 → PASS ────────────────────────────────────────────────────
python3 "$PLANCTL" locked-add --plan-dir "$PD" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null
python3 "$PLANCTL" locked-seal --plan-dir "$PD" >/dev/null
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'LOCKED CHECK PASS'; then
    ok "T02 登记+封存 → PASS"
else
    bad "T02 应 PASS（got rc=$rc: $out）"
fi

# ── 03 篡改台账 → FAIL ─────────────────────────────────────────────────────
python3 - "$PD/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for x in d.get('invariants',[]):
    if x.get('id')=='LK1': x['item']='共用主营'
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '封存哈希不匹配'; then
    ok "T03 篡改台账 → FAIL（封存哈希不匹配）"
else
    bad "T03 应 FAIL（got rc=$rc: $out）"
fi
# 还原
python3 - "$PD/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for x in d.get('invariants',[]):
    if x.get('id')=='LK1': x['item']='大本营+分队营地'
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY

# ── 04 锚点缺失（uslog 条目被删）→ FAIL ─────────────────────────────────────
mv "$PD/user-session-log.md" "$PD/uslog.bak"
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'user-session-log 条目缺失'; then
    ok "T04 uslog 锚点缺失 → FAIL"
else
    bad "T04 应 FAIL（got rc=$rc: $out）"
fi
mv "$PD/uslog.bak" "$PD/user-session-log.md"

# ── 05 无授权 override（引用不存在条目）→ 拒绝 ──────────────────────────────
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD" --id LK1 --user-ref uslog:#9 --user-quote '改成各队独立营' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '不存在'; then
    ok "T05 无授权 override → 拒绝"
else
    bad "T05 应拒绝（got rc=$rc: $out）"
fi

# ── 06 原话不含改设语义词 → 拒绝 ────────────────────────────────────────────
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD" --id LK1 --user-ref uslog:#3 --user-quote '我觉得可以' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '改设语义词'; then
    ok "T06 无语义词 override → 拒绝"
else
    bad "T06 应拒绝（got rc=$rc: $out）"
fi

# ── 07 授权 override → PASS + 旧条目 overridden ─────────────────────────────
python3 "$PLANCTL" locked-override --plan-dir "$PD" --id LK1 --user-ref uslog:#3 \
    --user-quote '营地设定改成各队独立营' \
    --new-item '{"id":"LK2","item":"各队独立营","anchor":"uslog:#3"}' >/dev/null 2>&1
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
st_old="$(python3 - "$PD/plan-state.json" <<'PY'
import json,sys
d=json.load(open(sys.argv[1]))
print(next((x.get('state') for x in d.get('invariants',[]) if x.get('id')=='LK1'),''))
PY
)"
if [ "$rc" -eq 0 ] && [ "$st_old" = "overridden" ]; then
    ok "T07 授权 override → PASS 且 LK1=overridden"
else
    bad "T07 应 PASS/overridden（got rc=$rc state=$st_old: $out）"
fi

# ── 07b 伪造 quote（引用别的条目原文）→ 拒绝 ───────────────────────────────
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD" --id LK2 --user-ref uslog:#3 --user-quote '把设定改成别的东西' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '未在 uslog:#3 条目中逐字出现'; then
    ok "T07b 伪造 quote → 拒绝（须逐字出现在所引条目）"
else
    bad "T07b 应拒绝（got rc=$rc: $out）"
fi

# ── 08 file 锚点存在 → PASS；锚点被删 → FAIL（新增项走 override --new-item）──
# N2/N4: item 必须出现在 --user-ref 条目正文，且 file anchor 要求 item 在来源正文。
printf '## #5 | 2026-12-01 | 来源：用户裁决\n> 营地设定改成各队独立营 CAMP\n' >> "$PD/user-session-log.md"
python3 "$PLANCTL" locked-override --plan-dir "$PD" --id LK2 --user-ref uslog:#5 \
    --user-quote '营地设定改成各队独立营 CAMP' \
    --new-item '{"id":"LK3","item":"CAMP","anchor":"file:anchor.txt#CAMP"}' >/dev/null 2>&1
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "T08a file 锚点在位 → PASS" || bad "T08a 应 PASS（got rc=$rc: $out）"
echo "REWRITTEN" > "$T/repo/anchor.txt"
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '锚点子串缺失'; then
    ok "T08b file 锚点被删 → FAIL"
else
    bad "T08b 应 FAIL（got rc=$rc: $out）"
fi
echo "CAMP anchor line" > "$T/repo/anchor.txt"

# ── 08c 篡改后台账再 seal → 拒绝重封存（B1 绕过封堵）─────────────────────
python3 - "$PD/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for x in d.get('invariants',[]):
    if x.get('id')=='LK3': x['item']='ANCHOR'
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" locked-seal --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -eq 3 ] && printf '%s' "$out" | grep -q '禁直接用 seal 重封存'; then
    ok "T08c 篡改后 re-seal → rc=3 拒绝（须 override）"
else
    bad "T08c 应 rc=3（got rc=$rc: $out）"
fi
python3 - "$PD/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for x in d.get('invariants',[]):
    if x.get('id')=='LK3': x['item']='CAMP'
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY

# ── 09 阶段闸：无 stamp 拒锁 / stamp 后通过 / stamp 后改动 FAIL ─────────────
# master 的 git-commit 门要求 phase-done 前 scope 干净；先提交夹具（不影响 locked 门断言）。
( cd "$T/repo" && git add -A && git commit -qm fixture >/dev/null 2>&1 )
# [2026-12-04 task-gate-fix-20261203-f R1-5] S34/S35 后 phase-done 强制 builtin-step-gate
#   (R1/B1/B10/B11)。T09a 预期 locked-gate 先触发(仍在 builtin 前)保持不变；T09b 需补齐证据。
#   归类=夹具缺口（非门语义回退），最小补证据不改断言语义。
python3 "$PLANCTL" add --plan-dir "$PD" --section actions \
    --json '{"id":"A-R1","phase":"P1","text":"开工前回顾: locked-decisions fixture","at":"2026-12-04T00:00:00Z"}' >/dev/null 2>&1 || true
printf '\n[recheck] locked-decisions fixture\n' >> "$PD/progress.md"
cat > "$PD/.git-baseline.json" <<'GBL'
{"baseline_sha":"fixture","baseline_ref":"fixture","checkpoints":[{"at":"2026-12-04T00:00:00Z","label":"fixture"}],"last_diff":{"at":"2026-12-04T00:00:00Z","unresolved":"0"}}
GBL
out="$(python3 "$PLANCTL" phase-done --plan-dir "$PD" --id P1 2>&1)"; rc=$?
if [ "$rc" -eq 3 ] && printf '%s' "$out" | grep -q 'locked-gate'; then
    ok "T09a 无 stamp → phase-done rc=3 拒锁"
else
    bad "T09a 应 rc=3（got rc=$rc: $out）"
fi
python3 "$PLANCTL" locked-stamp --plan-dir "$PD" --phase P1 >/dev/null 2>&1
out="$(TASK_PLANNER_GIT_COMMIT_GATE=off python3 "$PLANCTL" phase-done --plan-dir "$PD" --id P1 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "T09b stamp 后 phase-done → PASS" || bad "T09b 应 PASS（got rc=$rc: $out）"
echo "drift after stamp" >> "$T/repo/anchor.txt"
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" --phase P1 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'stamp 与当前工作树不一致'; then
    ok "T09c stamp 后改动 → FAIL"
else
    bad "T09c 应 FAIL（got rc=$rc: $out）"
fi

# ── 10 静态锚：条款/消费点/派发模板/终验门 ──────────────────────────────────
grep -qF 'Rule 122 既定项不可篡改链' "$RULES" && ok "T10a 卫星权威卷含 Rule 122 标题" || bad "T10a 缺 Rule 122 标题"
grep -qF '⑦ 选项生成前' "$SLOG_TPL" && ok "T10b 消费点表含 ⑦ 选项生成前" || bad "T10b 缺 ⑦ 选项生成前"
grep -qF '{locked_decisions}' "$DISPATCH_TPL" && ok "T10c dispatch 模板含 {locked_decisions}" || bad "T10c 缺 {locked_decisions}"
# [2026-12-04 task-gate-fix-20261203-f R1-5] P5 合并后 LOCKED-DECISION-GATE 实现在 lib/cc-final-gates.sh，锚查主+lib。
_ld_gate_src="$(cat "$CORE_SCRIPTS/check-complete.sh" "$CORE_SCRIPTS"/lib/cc-*.sh 2>/dev/null)"
printf '%s' "$_ld_gate_src" | grep -qF 'LOCKED-DECISION-GATE' && ok "T10d check-complete 含终验门" || bad "T10d 缺终验门"

# ── 11 薄壳入口（check-locked-decisions.sh）--final 可用 ────────────────────
python3 "$PLANCTL" locked-stamp --plan-dir "$PD" --phase P1 >/dev/null 2>&1
out="$(bash "$SCRIPT_DIR/check-locked-decisions.sh" "$PD" --final 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'LOCKED CHECK PASS'; then
    ok "T11 薄壳 check-locked-decisions.sh --final → PASS"
else
    bad "T11 薄壳应 PASS（got rc=$rc: $out）"
fi

# ── 13 未封存台账 + phase-done → 拒绝（C-1 首次封存门）──────────────────────
PD2="$T/repo2/plans/p2"
mkdir -p "$PD2"
( cd "$T/repo2" && git init -q && git config user.email t@t && git config user.name t && echo x > x.txt && git add -A && git commit -qm init )
python3 "$PLANCTL" init --plan-dir "$PD2" --task-id p2 >/dev/null 2>&1
python3 "$PLANCTL" add --plan-dir "$PD2" --section phases --json '{"id":"P1","status":"in_progress","s_units":[],"v_checks":[]}' >/dev/null
python3 "$PLANCTL" locked-add --plan-dir "$PD2" --json '{"id":"LK1","item":"未封存既定项","anchor":"free:fixture"}' >/dev/null
out="$(python3 "$PLANCTL" phase-done --plan-dir "$PD2" --id P1 2>&1)"; rc=$?
if [ "$rc" -eq 3 ] && printf '%s' "$out" | grep -q '台账未封存'; then
    ok "T13 未封存台账 phase-done → rc=3 拒锁（C-1）"
else
    bad "T13 应 rc=3（got rc=$rc: $out）"
fi

# ── 14 未跟踪文件 stamp 后改写 → FAIL（C-2）────────────────────────────────
echo "v1" > "$T/repo/newfile.txt"
python3 "$PLANCTL" locked-stamp --plan-dir "$PD" --phase P1 >/dev/null 2>&1
echo "POISON" > "$T/repo/newfile.txt"
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" --phase P1 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'stamp 与当前工作树不一致'; then
    ok "T14 未跟踪文件 stamp 后改写 → FAIL（C-2）"
else
    bad "T14 应 FAIL（got rc=$rc: $out）"
fi
python3 "$PLANCTL" locked-stamp --plan-dir "$PD" --phase P1 >/dev/null 2>&1

# ── 15 set 直改 phases.status=complete → 拒绝（I-1）────────────────────────
python3 "$PLANCTL" add --plan-dir "$PD" --section phases --json '{"id":"P2","status":"pending","s_units":[],"v_checks":[]}' >/dev/null
out="$(python3 "$PLANCTL" set --plan-dir "$PD" --section phases --id P2 --field status --value complete 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'phase-done'; then
    ok "T15 set 直改 complete → 拒绝（I-1）"
else
    bad "T15 应拒绝（got rc=$rc: $out）"
fi

# ── 16 overridden 项锚点清理不误伤（I-4/R4 夹具修正）────────────────────────
echo "TMP anchor" > "$T/repo/temp.txt"
printf '## #6 | 2026-12-01 | 来源：用户补充\n> 这条不要了，临时锚点改为 TMP\n' >> "$PD/user-session-log.md"
out_add="$(python3 "$PLANCTL" locked-override --plan-dir "$PD" --id LK2 --user-ref uslog:#6 \
    --user-quote '这条不要了' \
    --new-item '{"id":"LK4","item":"TMP","anchor":"file:temp.txt#TMP"}' 2>&1)"; rc_add=$?
printf '## #7 | 2026-12-01 | 来源：用户补充\n> 这条不要了，也删掉 TMP\n' >> "$PD/user-session-log.md"
out_ovr="$(python3 "$PLANCTL" locked-override --plan-dir "$PD" --id LK4 --user-ref uslog:#7 \
    --user-quote '这条不要了' 2>&1)"; rc_ovr=$?
rm -f "$T/repo/temp.txt"
st_lk4="$(python3 - "$PD/plan-state.json" <<'PY'
import json,sys
d=json.load(open(sys.argv[1]))
print(next((x.get('state') for x in d.get('invariants',[]) if x.get('id')=='LK4'),''))
PY
)"
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && [ "$rc_add" -eq 0 ] && [ "$rc_ovr" -eq 0 ] && [ "$st_lk4" = "overridden" ]; then
    ok "T16 overridden 项锚点清理 → PASS（setup rc0 / LK4 overridden）"
else
    bad "T16 应 PASS（got rc=$rc add=$rc_add ovr=$rc_ovr st=$st_lk4: $out | add:${out_add:-} | ovr:${out_ovr:-}）"
fi

# ── 17 全部 free: 锚点 → FAIL（I-5）─────────────────────────────────────────
PD3="$T/repo3/plans/p3"
mkdir -p "$PD3"
python3 "$PLANCTL" init --plan-dir "$PD3" --task-id p3 >/dev/null 2>&1
python3 "$PLANCTL" locked-add --plan-dir "$PD3" --json '{"id":"LK1","item":"无来源既定项","anchor":"free:随便"}' >/dev/null
python3 "$PLANCTL" locked-seal --plan-dir "$PD3" >/dev/null 2>&1
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD3" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'free: 锚点'; then
    ok "T17 全部 free: 锚点 → FAIL（I-5）"
else
    bad "T17 应 FAIL（got rc=$rc: $out）"
fi

# ── 18 stamp 记录 root + --final 检测 stamp 后脏树（I-3/W-1）────────────────
python3 "$PLANCTL" locked-stamp --plan-dir "$PD" --phase P1 >/dev/null 2>&1
out="$(python3 "$PLANCTL" locked-list --plan-dir "$PD" 2>&1)"
printf '%s' "$out" | grep -q 'root=' && ok "T18a stamp 记录 root（I-3）" || bad "T18a stamp 缺 root"
echo "dirty after final stamp" >> "$T/repo/anchor.txt"
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" --final 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '最新 stamp 后'; then
    ok "T18b --final 检出 stamp 后脏树（W-1）"
else
    bad "T18b 应 FAIL（got rc=$rc: $out）"
fi

# ── 12 清空台账（封存记录/日志仍在）→ FAIL（B2/I-6 绕过封堵）───────────────
python3 - "$PD/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p)); d['invariants']=[]; json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '台账被清空'; then
    ok "T12 清空台账 → FAIL（禁止删除既定项）"
else
    bad "T12 应 FAIL（got rc=$rc: $out）"
fi

# ── 19 台账+封存行全删但 append-only 日志仍在 → FAIL（I-6）────────────────
python3 - "$PD/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
d['evidence_binding']=[e for e in d.get('evidence_binding',[]) if e.get('path')!='.locked-ledger']
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '日志仍在'; then
    ok "T19 台账+封存行全删但日志仍在 → FAIL（I-6）"
else
    bad "T19 应 FAIL（got rc=$rc: $out）"
fi

# ── P3/N1: 伪造 item + 首封存 → 登记拒绝 ─────────────────────────────────────
PD4="$T/repo4/plans/p4"
mkdir -p "$PD4"
( cd "$T/repo4" && git init -q && git config user.email t@t && git config user.name t \
  && echo "A" > a.txt && git add -A && git commit -qm init )
python3 "$PLANCTL" init --plan-dir "$PD4" --task-id p4 >/dev/null 2>&1
cat > "$PD4/user-session-log.md" <<'USLOG'
## #1 | 2026-12-01 | 来源：用户裁决
> 营地模型：大本营+分队营地
USLOG
out="$(python3 "$PLANCTL" locked-add --plan-dir "$PD4" --json '{"id":"LK1","item":"共用主营","anchor":"uslog:#1"}' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'item 未在来源正文中逐字出现\|N1'; then
    ok "T20 P3/N1 伪造 item 登记拒绝"
else
    bad "T20 应拒绝伪造 item（got rc=$rc: $out）"
fi

# ── P3/N3: 直改 JSON 注入 + seal → check FAIL ───────────────────────────────
python3 "$PLANCTL" locked-add --plan-dir "$PD4" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null
python3 - "$PD4/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for x in d.get('invariants',[]):
    if x.get('id')=='LK1': x['item']='共用主营'
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
python3 "$PLANCTL" locked-seal --plan-dir "$PD4" >/dev/null 2>&1
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD4" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'item 未在来源正文中逐字出现\|LOCKED CHECK FAIL'; then
    ok "T21 P3/N3 直改JSON注入+seal → check FAIL"
else
    bad "T21 应 FAIL（got rc=$rc: $out）"
fi

# ── P3/N5: overridden 非 free 掩护全 free → FAIL ─────────────────────────────
PD5="$T/repo5/plans/p5"
mkdir -p "$PD5"
( cd "$T/repo5" && git init -q && git config user.email t@t && git config user.name t \
  && echo "CAMP" > camp.txt && git add -A && git commit -qm init )
python3 "$PLANCTL" init --plan-dir "$PD5" --task-id p5 >/dev/null 2>&1
cat > "$PD5/user-session-log.md" <<'USLOG'
## #1 | 2026-12-01 | 来源：用户裁决
> 营地模型：大本营+分队营地
## #2 | 2026-12-01 | 来源：用户补充
> 这条不要了
USLOG
# 先合法登记一个 file 锚点项，再 override 掉；另加一个 free locked 项
python3 "$PLANCTL" locked-add --plan-dir "$PD5" --json '{"id":"LK1","item":"CAMP","anchor":"file:camp.txt#CAMP"}' >/dev/null
python3 "$PLANCTL" locked-seal --plan-dir "$PD5" >/dev/null
python3 "$PLANCTL" locked-override --plan-dir "$PD5" --id LK1 --user-ref uslog:#2 --user-quote '这条不要了' >/dev/null 2>&1
# 手工注入一个 free locked 项（模拟旧数据/绕过登记）；seal 已存在但我们走 override 流程无法加 free，通过直接改 state 再 override? 不行。
# 直接写入 plan-state: add a locked free item, then reseal via override hack not possible; instead build state directly and seal via evidence_binding manipulation.
python3 - "$PD5/plan-state.json" <<'PY'
import json,sys,hashlib
p=sys.argv[1]; d=json.load(open(p))
d.setdefault('invariants',[]).append({"id":"LKF","state":"locked","item":"自由项","anchor":"free:note"})
# recompute seal to simulate attacker writing both
items=[x for x in d['invariants'] if x.get('state') in ('locked','overridden')]
payload=[{"id":str(x.get("id","")),"state":str(x.get("state","")),"item":str(x.get("item","")),"anchor":str(x.get("anchor",""))} for x in sorted(items,key=lambda y:str(y.get("id","")))]
sha=hashlib.sha256(json.dumps(payload,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode()).hexdigest()
for e in d.get('evidence_binding',[]):
    if e.get('path')=='.locked-ledger':
        e['sha256']=sha
        e['version']='locked-v1:chain='+'0'*64
# append fake chain log line
logp=p.rsplit('/',1)[0]+'/locked-ledger.log'
# keep existing, append matching fake line
import datetime
ts=datetime.datetime.utcnow().strftime('%Y-%m-%dT%H:%M:%SZ')
prev='0'*64
# find last h in existing log
lasth=prev
try:
    for line in open(logp):
        m=__import__('re').search(r'\bh=([0-9a-f]{64})\b',line)
        if m: lasth=m.group(1)
        elif '[locked-seal]' in line:
            ms=__import__('re').search(r'sha=([0-9a-f]{64})',line)
            if ms: lasth=hashlib.sha256(f"legacy|{ms.group(1)}".encode()).hexdigest()
except: pass
h=hashlib.sha256(f"{lasth}|{sha}|{ts}".encode()).hexdigest()
open(logp,'a').write(f"[locked-seal] sha={sha} prev={lasth} h={h} at={ts}\n")
for e in d.get('evidence_binding',[]):
    if e.get('path')=='.locked-ledger':
        e['version']=f'locked-v1:chain={h}'
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD5" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'free: 锚点'; then
    ok "T22 P3/N5 overridden 非free掩护全free → FAIL"
else
    bad "T22 应 FAIL（got rc=$rc: $out）"
fi

# ── P3/N6: add phase complete → 拒绝 ────────────────────────────────────────
PD6="$T/repo6/plans/p6"
mkdir -p "$PD6"
python3 "$PLANCTL" init --plan-dir "$PD6" --task-id p6 >/dev/null 2>&1
out="$(python3 "$PLANCTL" add --plan-dir "$PD6" --section phases --json '{"id":"P9","status":"complete","s_units":[],"v_checks":[]}' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'phase-done'; then
    ok "T23 P3/N6 add phase complete → 拒绝"
else
    bad "T23 应拒绝 add complete（got rc=$rc: $out）"
fi

# ── P3/N7: 日志链篡改 → FAIL ────────────────────────────────────────────────
PD7="$T/repo7/plans/p7"
mkdir -p "$PD7"
( cd "$T/repo7" && git init -q && git config user.email t@t && git config user.name t \
  && echo "CAMP" > c.txt && git add -A && git commit -qm init )
python3 "$PLANCTL" init --plan-dir "$PD7" --task-id p7 >/dev/null 2>&1
cat > "$PD7/user-session-log.md" <<'USLOG'
## #1 | 2026-12-01 | 来源：用户裁决
> 营地模型：大本营+分队营地
## #2 | 2026-12-01 | 来源：用户裁决
> 这条不要了，改成 CAMP
USLOG
python3 "$PLANCTL" locked-add --plan-dir "$PD7" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null
python3 "$PLANCTL" locked-seal --plan-dir "$PD7" >/dev/null
python3 "$PLANCTL" locked-override --plan-dir "$PD7" --id LK1 --user-ref uslog:#2 --user-quote '这条不要了，改成 CAMP' \
    --new-item '{"id":"LK2","item":"CAMP","anchor":"file:c.txt#CAMP"}' >/dev/null 2>&1
# 基线 PASS
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD7" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ]; then ok "T24a N7 链基线 PASS"; else bad "T24a 基线应 PASS（got rc=$rc: $out）"; fi

# 改末行
cp "$PD7/locked-ledger.log" "$PD7/locked-ledger.log.bak"
python3 - "$PD7/locked-ledger.log" <<'PY'
import sys; p=sys.argv[1]; lines=open(p).readlines(); 
if lines: lines[-1]=lines[-1].replace('sha=','sha=0',1)
open(p,'w').writelines(lines)
PY
# fix: that corrupts format; better corrupt sha value while keeping format
python3 - "$PD7/locked-ledger.log" <<'PY'
import sys,re
p=sys.argv[1]; s=open(p).read()
# replace last sha=... value
m=list(re.finditer(r'sha=([0-9a-f]{64})',s))
if m:
    last=m[-1]; s=s[:last.start(1)]+'0'*64+s[last.end(1):]
open(p,'w').write(s)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD7" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ]; then ok "T24b N7 改末行sha → FAIL"; else bad "T24b 应 FAIL（got rc=$rc: $out）"; fi
mv "$PD7/locked-ledger.log.bak" "$PD7/locked-ledger.log"

# 删中间行（有>=2行）
cp "$PD7/locked-ledger.log" "$PD7/locked-ledger.log.bak"
python3 - "$PD7/locked-ledger.log" <<'PY'
import sys
p=sys.argv[1]; lines=open(p).readlines()
if len(lines)>=2: del lines[0]
open(p,'w').writelines(lines)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD7" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ]; then ok "T24c N7 删中间/首行 → FAIL"; else bad "T24c 应 FAIL（got rc=$rc: $out）"; fi
mv "$PD7/locked-ledger.log.bak" "$PD7/locked-ledger.log"

# 改首行 sha 并整链重算 h（链内部自洽），不动封存行 chain → 链头不一致 FAIL
cp "$PD7/locked-ledger.log" "$PD7/locked-ledger.log.bak"
python3 - "$PD7/locked-ledger.log" <<'PY'
import sys,re,hashlib
p=sys.argv[1]; lines=open(p).readlines()
rows=[]
for line in lines:
    m=re.search(r'sha=([0-9a-f]{64})',line); a=re.search(r'\bat=(\S+)',line)
    if m and a: rows.append([m.group(1),a.group(1),line])
if rows:
    rows[0][0]='0'*64
    prev='0'*64; out=[]
    for sha,at,line in rows:
        h=hashlib.sha256(f"{prev}|{sha}|{at}".encode()).hexdigest()
        line=re.sub(r'sha=[0-9a-f]{64}',f'sha={sha}',line,count=1)
        line=re.sub(r'prev=[0-9a-f]{64}',f'prev={prev}',line,count=1)
        line=re.sub(r'\bh=[0-9a-f]{64}',f'h={h}',line,count=1)
        out.append(line); prev=h
    open(p,'w').writelines(out)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD7" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '链头与封存行'; then ok "T24d N7 重算链未改封存行 → 链头 FAIL"; else bad "T24d 应 FAIL（got rc=$rc: $out）"; fi
mv "$PD7/locked-ledger.log.bak" "$PD7/locked-ledger.log"

# 降级 legacy（去掉 h/prev，seal chain 仍在）→ FAIL
cp "$PD7/locked-ledger.log" "$PD7/locked-ledger.log.bak"
python3 - "$PD7/locked-ledger.log" <<'PY'
import sys,re
lp=sys.argv[1]
s=open(lp).read()
s=re.sub(r' prev=[0-9a-f]{64}','',s)
s=re.sub(r' h=[0-9a-f]{64}','',s)
open(lp,'w').write(s)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD7" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ]; then ok "T24e N7 整日志降级legacy → FAIL"; else bad "T24e 应 FAIL（got rc=$rc: $out）"; fi
mv "$PD7/locked-ledger.log.bak" "$PD7/locked-ledger.log"

# seal 去 chain 但日志仍有 h/prev → FAIL（禁降级）
cp "$PD7/plan-state.json" "$PD7/plan-state.json.bak"
python3 - "$PD7/plan-state.json" <<'PY'
import sys,json
sp=sys.argv[1]; d=json.load(open(sp))
for e in d.get('evidence_binding',[]):
    if e.get('path')=='.locked-ledger':
        e['version']='locked-v1'
json.dump(d,open(sp,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD7" 2>&1)"; rc=$?
if [ "$rc" -ne 0 ]; then ok "T24f N7 seal降级legacy但日志为链 → FAIL"; else bad "T24f 应 FAIL（got rc=$rc: $out）"; fi
mv "$PD7/plan-state.json.bak" "$PD7/plan-state.json"

# ── N2 收紧：override --new-item item 必须出现在 --user-ref 条目正文 ─────────
PD8="$T/repo8/plans/p8"
mkdir -p "$PD8"
( cd "$T/repo8" && git init -q && git config user.email t@t && git config user.name t && echo "CAMP" > c.txt && git add -A && git commit -qm init )
python3 "$PLANCTL" init --plan-dir "$PD8" --task-id p8 >/dev/null 2>&1
cat > "$PD8/user-session-log.md" <<'USLOG'
## #1 | 2026-12-01 | 来源：用户裁决
> 营地模型：大本营+分队营地
## #3 | 2026-12-01 | 来源：用户新需求
> 营地设定改成各队独立营
USLOG
python3 "$PLANCTL" locked-add --plan-dir "$PD8" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null
python3 "$PLANCTL" locked-seal --plan-dir "$PD8" >/dev/null
# 负例：user-ref=#3 裁决“各队独立营”，但 new_item 搬旧设定“大本营+分队营地”且 anchor=uslog:#1 → 必须拒绝
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD8" --id LK1 --user-ref uslog:#3 \
    --user-quote '营地设定改成各队独立营' \
    --new-item '{"id":"LK2","item":"大本营+分队营地","anchor":"uslog:#1"}' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q 'N2'; then
    ok "T25 N2 new_item item 不在 user-ref 条目 → 拒绝"
else
    bad "T25 应拒绝（got rc=$rc: $out）"
fi
# 正例：new_item item 出现在 #3 正文片段 → 通过
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD8" --id LK1 --user-ref uslog:#3 \
    --user-quote '营地设定改成各队独立营' \
    --new-item '{"id":"LK2","item":"各队独立营","anchor":"uslog:#3"}' 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q '"overridden": "LK1"'; then
    ok "T26 N2 new_item item 在 user-ref 条目 → 通过"
else
    bad "T26 应通过（got rc=$rc: $out）"
fi

# ── R1: 理解镜像/文件尾追加不得作为用户正文 ────────────────────────────────
PD9="$T/repo9/plans/p9"
mkdir -p "$PD9"
python3 "$PLANCTL" init --plan-dir "$PD9" --task-id p9 >/dev/null 2>&1
cat > "$PD9/user-session-log.md" <<'USLOG'
## #1 | 2026-12-01 | 来源：用户裁决
> 营地模型：大本营+分队营地

### #1 理解镜像 | 2026-12-01
> 营地改成共用主营
代理备注：预算翻倍
USLOG
out="$(python3 "$PLANCTL" locked-add --plan-dir "$PD9" --json '{"id":"LK1","item":"营地改成共用主营","anchor":"uslog:#1"}' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ]; then ok "T27a 镜像块文本登记 → 拒绝（R1）"; else bad "T27a 应拒绝（got rc=$rc: $out）"; fi
python3 "$PLANCTL" locked-add --plan-dir "$PD9" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null 2>&1
python3 "$PLANCTL" locked-seal --plan-dir "$PD9" >/dev/null 2>&1
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD9" --id LK1 --user-ref uslog:#1 \
    --user-quote '营地改成共用主营' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '未在 uslog:#1 条目中逐字出现'; then
    ok "T27b 镜像块文本当 quote → 拒绝（R1）"
else
    bad "T27b 应拒绝（got rc=$rc: $out）"
fi
printf '代理备注：营地改成共用主营\n' >> "$PD9/user-session-log.md"
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD9" --id LK1 --user-ref uslog:#1 \
    --user-quote '营地改成共用主营' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ]; then ok "T28 文件尾追加裸文本 → 拒绝（R1）"; else bad "T28 应拒绝（got rc=$rc: $out）"; fi

# ── R2: phase-done 复验封存/出处 ────────────────────────────────────────────
PD10="$T/repo10/plans/p10"
mkdir -p "$PD10"
( cd "$T/repo10" && git init -q && git config user.email t@t && git config user.name t && echo x > x.txt && git add -A && git commit -qm init )
python3 "$PLANCTL" init --plan-dir "$PD10" --task-id p10 >/dev/null 2>&1
printf '## #1 | 2026-12-01 | 来源：用户裁决\n> 营地模型：大本营+分队营地\n' > "$PD10/user-session-log.md"
python3 "$PLANCTL" locked-add --plan-dir "$PD10" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null 2>&1
python3 "$PLANCTL" locked-seal --plan-dir "$PD10" >/dev/null 2>&1
python3 "$PLANCTL" add --plan-dir "$PD10" --section phases --json '{"id":"P1","status":"in_progress","s_units":[],"v_checks":[]}' >/dev/null
python3 "$PLANCTL" locked-stamp --plan-dir "$PD10" --phase P1 >/dev/null 2>&1
python3 - "$PD10/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
d.setdefault('invariants',[]).append({"id":"LK9","state":"locked","item":"营地改成共用主营","anchor":"uslog:#1"})
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" phase-done --plan-dir "$PD10" --id P1 2>&1)"; rc=$?
if [ "$rc" -eq 3 ] && printf '%s' "$out" | grep -q '既定项完整性'; then
    ok "T29a 直改注入后 phase-done → rc3（R2）"
else
    bad "T29a 应 rc3（got rc=$rc: $out）"
fi
python3 - "$PD10/plan-state.json" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
d['invariants']=[x for x in d.get('invariants',[]) if x.get('id')!='LK9']
json.dump(d,open(p,'w'),ensure_ascii=False,indent=2)
PY
mv "$PD10/user-session-log.md" "$PD10/uslog.bak"
out="$(python3 "$PLANCTL" phase-done --plan-dir "$PD10" --id P1 2>&1)"; rc=$?
if [ "$rc" -eq 3 ] && printf '%s' "$out" | grep -q 'user-session-log 条目缺失'; then
    ok "T29b 删除 uslog 条目后 phase-done → rc3（R2）"
else
    bad "T29b 应 rc3（got rc=$rc: $out）"
fi
mv "$PD10/uslog.bak" "$PD10/user-session-log.md"

# ── R6: 旧裁决回放 → 拒绝 ───────────────────────────────────────────────────
PD11="$T/repo11/plans/p11"
mkdir -p "$PD11"
python3 "$PLANCTL" init --plan-dir "$PD11" --task-id p11 >/dev/null 2>&1
cat > "$PD11/user-session-log.md" <<'USLOG'
## #1 | 2026-12-01 | 来源：用户裁决
> 营地模型：大本营+分队营地
## #2 | 2026-12-01 | 来源：用户裁决
> 这条不要了
## #3 | 2026-12-01 | 来源：用户裁决
> 营地设定改成各队独立营
USLOG
python3 "$PLANCTL" locked-add --plan-dir "$PD11" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null 2>&1
python3 "$PLANCTL" locked-seal --plan-dir "$PD11" >/dev/null 2>&1
python3 "$PLANCTL" locked-override --plan-dir "$PD11" --id LK1 --user-ref uslog:#3 \
    --user-quote '营地设定改成各队独立营' \
    --new-item '{"id":"LK2","item":"各队独立营","anchor":"uslog:#3"}' >/dev/null 2>&1
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD11" --id LK2 --user-ref uslog:#2 \
    --user-quote '这条不要了' 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -q '旧裁决回放'; then
    ok "T30 旧裁决条目回放 → 拒绝（R6）"
else
    bad "T30 应拒绝（got rc=$rc: $out）"
fi

# ── R3: legacy 存量 PASS / legacy + override PASS ───────────────────────────
PD12="$T/repo12/plans/p12"
mkdir -p "$PD12"
python3 "$PLANCTL" init --plan-dir "$PD12" --task-id p12 >/dev/null 2>&1
printf '## #1 | 2026-12-01 | 来源：用户裁决\n> 营地模型：大本营+分队营地\n' > "$PD12/user-session-log.md"
python3 "$PLANCTL" locked-add --plan-dir "$PD12" --json '{"id":"LK1","item":"大本营+分队营地","anchor":"uslog:#1"}' >/dev/null 2>&1
python3 "$PLANCTL" locked-seal --plan-dir "$PD12" >/dev/null 2>&1
python3 - "$PD12/locked-ledger.log" "$PD12/plan-state.json" <<'PY'
import sys,re,json
lp,sp=sys.argv[1],sys.argv[2]
out=[]
for line in open(lp):
    m=re.search(r'sha=([0-9a-f]{64})',line); a=re.search(r'\bat=(\S+)',line)
    if m and a: out.append(f"[locked-seal] sha={m.group(1)} at={a.group(1)}\n")
open(lp,'w').writelines(out)
d=json.load(open(sp))
for e in d.get('evidence_binding',[]):
    if e.get('path')=='.locked-ledger': e['version']='locked-v1'
json.dump(d,open(sp,'w'),ensure_ascii=False,indent=2)
PY
out="$(python3 "$PLANCTL" locked-check --plan-dir "$PD12" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ]; then ok "T31 legacy 存量 → PASS（R3）"; else bad "T31 应 PASS（got rc=$rc: $out）"; fi
printf '## #3 | 2026-12-01 | 来源：用户裁决\n> 这条不要了，改成 Z\n' >> "$PD12/user-session-log.md"
out="$(python3 "$PLANCTL" locked-override --plan-dir "$PD12" --id LK1 --user-ref uslog:#3 \
    --user-quote '这条不要了，改成 Z' \
    --new-item '{"id":"LK2","item":"Z","anchor":"uslog:#3"}' 2>&1)"; rc=$?
out2="$(python3 "$PLANCTL" locked-check --plan-dir "$PD12" 2>&1)"; rc2=$?
if [ "$rc" -eq 0 ] && [ "$rc2" -eq 0 ]; then
    ok "T32 legacy + 合法 override → PASS（R3）"
else
    bad "T32 应 PASS（got rc=$rc/$rc2: $out | $out2）"
fi

echo "Total: $((PASS+FAIL))  PASS=$PASS  FAIL=$FAIL"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
