#!/usr/bin/env bash
# selftest-research-budget.sh — 主进程调研预算四层门行为回归（2026-12-05 task-research-budget-gate-20261205 S7）
#
# What: 23 条行为断言——TH01-05/TH06（L0 hook 阻断、白名单、子代理、豁免、Read 阈、非调研工具）
#       + TC01-10（计划门 B1、findings 豁免理由、登记对账 B2、事后审计、判例回放、边界）
#       + TC06b（receipt B3 与 plan 同口径的豁免理由校验：空壳/exempt/补理由三态）
#       + attest-plan.sh --help 中 --skip-research-budget 逃生口静态断言（不跑完整 attest）
#       + [cr-fix 2026-12-05] RB-19..23：审查报告 2 BLOCKER + 3 MAJOR 回归（hook Read 全链、
#         空 exempt 三道门、marker 行级锚定、receipt 档位、缓存键档位分量）。
# Why:  Rule 131 双阈值与豁免登记此前零机器门；用 fixture 回放判据，防「门在但判据静默失效」
#       （判例锚 sess_2dddfbb0：主进程连续 scan 把 6.4MB 直灌大模型档）。
# 体例: 照 selftest-research-footing.sh:20-29（ok/bad 助手 + WORK mktemp -d + trap 清理）；
#       不设 -e——单条用例失败后继续跑完，末尾按 FAIL 数决定退出码。
# 判据: 每行 `RB-<编号> PASS/FAIL <说明>`，末行 `PASS=N FAIL=M`；FAIL>0 → exit 1，全过 exit 0。
# 依赖: bash + jq；hermetic——每条用例独立 WORK 子目录防计数串扰，唯一 SID=selftest-$$。
# [2026-12-05 S7] 新建：只读调用被测脚本，不改仓内产品文件；TC04 按主进程授权补修后的严格口径断言
#   （findings marker 须带 ≥10 字理由，空壳 marker → rc1）。
set -uo pipefail
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

SD="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GATE="$SD/check-research-budget.sh"
AUDIT="$SD/audit-context-bloat.sh"
HOOK="$SD/zcode-pretooluse.sh"
ATTEST="$SD/attest-plan.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'RB-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'RB-%s FAIL %s\n' "$1" "$2"; }

WORK="$(mktemp -d)"
# SID 带 PID 保证同机并发 selftest 不共用计数状态；trap 同时回收 /tmp 兜底计数残留。
SID="selftest-$$"
trap 'rm -rf "$WORK"; rm -f /tmp/task-planner-research-budget-*' EXIT

# 与被测脚本 norm_sid 同口径：只留字母数字，截 40 字符（用于预置 .exempt/读取计数文件）。
norm_sid() { local s="${1//[^a-zA-Z0-9]/}"; printf '%s' "${s:0:40}"; }

# 预建「活跃计划」目录——门从 TASK_PLANNER_PLAN_DIR 取状态目录。
mk_plan_dir() { mkdir -p "$1/plans/task-fx"; printf '# fixture task_plan\n' > "$1/plans/task-fx/task_plan.md"; }

# S-unit 表 fixture：表头必须含 `| ID |` + `执行体`，数据行第 4 列=执行体（否则被判 legacy 放行）。
mk_sunit_plan() {
  local f="$1" goal="$2" executor="$3"
  mkdir -p "$(dirname "$f")"
  printf '# fixture\n\n| ID | 名称 | 执行体 | 备注 |\n|---|---|---|---|\n| S3 | %s | %s | 无 |\n' \
    "$goal" "$executor" > "$f"
}

# hook 调用器：$1=tool，$2=tool_input 原始 JSON（可空），其余经 H_ROOT/H_PD/H_SID/H_MODE 注入。
# 说明：合并 stdout+stderr，避免被测脚本把判据写到不同流导致断言漏检。
hook() {
  local tool="$1" ti="${2:-}" json
  if [ -n "$ti" ]; then
    json="$(printf '{"tool_name":"%s","session_id":"%s","cwd":"%s","tool_input":%s}' \
      "$tool" "$H_SID" "$H_ROOT" "$ti")"
  else
    json="$(printf '{"tool_name":"%s","session_id":"%s","cwd":"%s"}' \
      "$tool" "$H_SID" "$H_ROOT")"
  fi
  printf '%s' "$json" | TASK_PLANNER_RESEARCH_BUDGET_ENFORCE="$H_MODE" \
    TASK_PLANNER_PLAN_DIR="$H_PD" bash "$HOOK" 2>&1
}

# 显式 return "$RC"：赋值语句自身 rc=0，若省略会把门的 rc=1 吞成 0（自检首跑实证）。
run_plan()    { OUT="$(bash "$GATE" plan "$1" 2>&1)"; RC=$?; return "$RC"; }
run_receipt() { OUT="$(bash "$GATE" receipt "$1" 2>&1)"; RC=$?; return "$RC"; }
run_audit()   { OUT="$(TASK_PLANNER_MODEL_IO="$1" bash "$AUDIT" "$2" 2>&1)"; RC=$?; return "$RC"; }

# ---------------------------------------------------------------- RB-01..05 / TH hook 链
# RB-01 TH01: 主进程连续 Grep×4，第 4 次被 L0 当场阻断。
W="$WORK/th01"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
OUT1="$(hook Grep)"; R1=$?
OUT2="$(hook Grep)"; R2=$?
OUT3="$(hook Grep)"; R3=$?
OUT4="$(hook Grep)"; R4=$?
if [ "$R1" -eq 0 ] && [ "$R2" -eq 0 ] && [ "$R3" -eq 0 ] && [ "$R4" -eq 2 ] \
   && printf '%s' "$OUT4" | grep -qF '[research-budget] ✗ 主进程调研超预算'; then
  ok 01 'hook 全链阻断: scan 第4次 rc=2 + 超预算判据'
else
  bad 01 "rc=$R1/$R2/$R3/$R4 out=$OUT4"
fi

# RB-02 TH02: 白名单 Read（plans/ 下）连发 12 次恒放行且不计 read。
W="$WORK/th02"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
printf 'fixture note\n' > "$H_PD/notes.md"
ALL0=1; RC=0; OUT=''
for _ in $(seq 1 12); do
  OUT="$(hook Read "{\"file_path\":\"$H_PD/notes.md\"}")"; RC=$?
  [ "$RC" -ne 0 ] && ALL0=0
done
if [ "$ALL0" -eq 1 ]; then ok 02 '白名单 Read×12 rc=0（不误伤计划罗盘）'; else bad 02 "rc=$RC out=$OUT"; fi

# RB-03 TH03: 子代理 sid 不受 scan 约束，连发 6 次恒放行且不留计数状态。
W="$WORK/th03"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID='sess_subagent_agent_x'; H_MODE=enforce
ALL0=1; RC=0; OUT=''
for _ in $(seq 1 6); do
  OUT="$(hook Grep)"; RC=$?
  [ "$RC" -ne 0 ] && ALL0=0
done
SF="$H_PD/.research-budget-side/$(norm_sid "$H_SID").json"
if [ "$ALL0" -eq 1 ] && [ ! -f "$SF" ]; then
  ok 03 '子代理 sid Grep×6 rc=0（跳过计数）'
else
  bad 03 "rc=$RC state_exists=$([ -f "$SF" ] && echo yes || echo no) out=$OUT"
fi

# RB-04 TH04: 先跑满 3 次，再写豁免标志（含理由）；第 4 次放行但计数照记。
W="$WORK/th04"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
ALL0=1; RC=0; OUT=''
for _ in $(seq 1 3); do
  OUT="$(hook Grep)"; RC=$?
  [ "$RC" -ne 0 ] && ALL0=0
done
SIDE="$H_PD/.research-budget-side"
# [cr-fix 2026-12-05 BLOCKER-2] 双锚语义: .exempt 理由 + findings 行级登记必须同时存在
printf '[research-budget:N/A] 单点查询:路径已知2文件单轮\n' > "$H_PD/findings.md"
printf '单点查询:路径已知2文件单轮,理由充分登记\n' > "$SIDE/$(norm_sid "$H_SID").exempt"
OUT="$(hook Grep)"; RC=$?
SCAN="$(jq -r '.scan // 0' "$SIDE/$(norm_sid "$H_SID").json" 2>/dev/null)"
if [ "$ALL0" -eq 1 ] && [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -qF 'exempted' \
   && [ "$SCAN" = 4 ]; then
  ok 04 '双锚齐备第4次 rc=0 + exempted + 计数照记(scan=4)'
else
  bad 04 "rc=$RC scan=$SCAN out=$OUT"
fi

# RB-05 TH05: 非白名单 Read 连发 11 次，第 11 次触发 read 阈值（>10）。
W="$WORK/th05"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
printf 'x\n' > "$W/x.py"
ALL0=1; RC=0; OUT=''
for _ in $(seq 1 10); do
  OUT="$(hook Read "{\"file_path\":\"$W/x.py\"}")"; RC=$?
  [ "$RC" -ne 0 ] && ALL0=0
done
OUT="$(hook Read "{\"file_path\":\"$W/x.py\"}")"; RC=$?
if [ "$ALL0" -eq 1 ] && [ "$RC" -eq 2 ] && printf '%s' "$OUT" | grep -qF 'read 11/10'; then
  ok 05 'read 阈值: 前10次 rc=0，第11次 rc=2'
else
  bad 05 "first10_all0=$ALL0 rc=$RC out=$OUT"
fi

# ---------------------------------------------------------------- RB-06..10 / TC 计划门 B1
# RB-06 TC01: 调研词 + 主进程执行体 + 无豁免 → B1 违规。
W="$WORK/tc01"; mk_sunit_plan "$W/task_plan.md" '盘点既有实现' '主进程'
run_plan "$W/task_plan.md"
if [ "$RC" -eq 1 ] && printf '%s' "$OUT" | grep -qF '[research-budget] ✗ B1'; then
  ok 06 'plan 违规: 调研类主进程 → rc=1 + ✗ B1'
else
  bad 06 "rc=$RC out=$OUT"
fi

# RB-07 TC02: 同 fixture 改派低档子代理 → 放行。
W="$WORK/tc02"; mk_sunit_plan "$W/task_plan.md" '盘点既有实现' 'general-researcher(sonnet-1)'
run_plan "$W/task_plan.md"
if [ "$RC" -eq 0 ]; then ok 07 'plan 子代理执行体 → rc=0'; else bad 07 "rc=$RC out=$OUT"; fi

# RB-08 TC03: 主进程但计划显式声明双阈值预算 → 放行。
W="$WORK/tc03"; mk_sunit_plan "$W/task_plan.md" '盘点既有实现' '主进程'
printf -- '- **Research budget:** scan<=3 read<=10\n' >> "$W/task_plan.md"
run_plan "$W/task_plan.md"
if [ "$RC" -eq 0 ]; then ok 08 'plan 预算声明行 → rc=0'; else bad 08 "rc=$RC out=$OUT"; fi

# RB-09 TC04: findings 同目录 fixture。双锚齐备(marker+理由 AND .exempt+理由)→rc0；空壳 marker→rc1。
# [cr-fix 2026-12-05 BLOCKER-2] 补 .exempt 理由锚，双锚语义变更后的存量用例对齐。
W="$WORK/tc04"; mk_sunit_plan "$W/task_plan.md" '盘点既有实现' '主进程'
mkdir -p "$W/.research-budget-side"
printf '单点查询:路径已知3文件单轮,理由充分登记\n' > "$W/.research-budget-side/rb09.exempt"
printf '[research-budget:N/A] 单点查询:路径已知3文件单轮\n' > "$W/findings.md"
run_plan "$W/task_plan.md"; RC_REASON=$?; OUT_REASON="$OUT"
printf '[research-budget:N/A]\n' > "$W/findings.md"
run_plan "$W/task_plan.md"; RC_SHELL=$?; OUT_SHELL="$OUT"
if [ "$RC_REASON" -eq 0 ] && [ "$RC_SHELL" -eq 1 ] \
   && printf '%s' "$OUT_SHELL" | grep -qF 'findings 豁免缺理由(≥10字)'; then
  ok 09 'plan findings 有理由→rc0；空壳 marker→rc1+缺理由判据'
else
  bad 09 "reason_rc=$RC_REASON shell_rc=$RC_SHELL out=$OUT_REASON|$OUT_SHELL"
fi

# RB-10 TC05: 词未命中不误伤——子代理实现行 + 主进程无调研词行均放行。
W="$WORK/tc05"; mk_sunit_plan "$W/task_plan.md" '实现门脚本' 'general-coder(sonnet-1)'
printf '| S5 | 回归执行 | 主进程 | 无 |\n' >> "$W/task_plan.md"
run_plan "$W/task_plan.md"
if [ "$RC" -eq 0 ]; then ok 10 '无调研词行不误伤 → rc=0'; else bad 10 "rc=$RC out=$OUT"; fi

# ---------------------------------------------------------------- RB-11 / TC 登记对账 B2
# RB-12..15 注：RB-11 为 B2，其后审计/判例/边界顺延。
W="$WORK/tc06"; mkdir -p "$W/r1/subagent-state" "$W/r2/subagent-state"
printf '[{"cls":"research","executor":"general-researcher","result_ref":"%s/missing.md","status":"accepted"}]' \
  "$W/r1" > "$W/r1/analysis-delegation.json"
run_receipt "$W/r1"; RC_BAD=$?; OUT_BAD="$OUT"
printf 'result\n' > "$W/r2/research.md"
printf '[{"cls":"research","executor":"general-researcher","result_ref":"%s/research.md","status":"accepted"}]' \
  "$W/r2" > "$W/r2/analysis-delegation.json"
printf '# checkpoint\n' > "$W/r2/subagent-state/S1-research.md"
run_receipt "$W/r2"; RC_GOOD=$?; OUT_GOOD="$OUT"
if [ "$RC_BAD" -eq 1 ] && printf '%s' "$OUT_BAD" | grep -qF 'B2' \
   && [ "$RC_GOOD" -eq 0 ] && printf '%s' "$OUT_GOOD" | grep -qF 'receipt OK'; then
  ok 11 'receipt B2: 假 result_ref→rc1 FAIL B2；真实回执+检查点→rc0'
else
  bad 11 "bad_rc=$RC_BAD good_rc=$RC_GOOD out=$OUT_BAD|$OUT_GOOD"
fi

# ---------------------------------------------------------------- RB-12..13 / TC 事后审计
# RB-12 TC07: scan=3/read=1/agent=1 → WARN rc0；全白名单无 scan → OK rc0。
W="$WORK/tc07"; mkdir -p "$W/fx/plans/task-fx"
printf '{"response":{"toolCalls":[{"name":"Grep"},{"name":"Grep"},{"name":"Grep"}]}}\n' > "$W/warn.jsonl"
printf '{"response":{"toolCalls":[{"name":"Read","input":{"file_path":"/tmp/x.py"}}]}}\n' >> "$W/warn.jsonl"
printf '{"response":{"toolCalls":[{"name":"Agent"}]}}\n' >> "$W/warn.jsonl"
printf '{"response":{"toolCalls":[{"name":"Read","input":{"file_path":"%s/fx/plans/task-fx/notes.md"}}]}}\n' \
  "$W" > "$W/ok.jsonl"
run_audit "$W/warn.jsonl" 'selftest-audit-warn'; RC_W=$?; OUT_W="$OUT"
run_audit "$W/ok.jsonl" 'selftest-audit-ok'; RC_O=$?; OUT_O="$OUT"
if [ "$RC_W" -eq 0 ] && printf '%s' "$OUT_W" | grep -qF 'WARN' \
   && [ "$RC_O" -eq 0 ] && printf '%s' "$OUT_O" | grep -qF 'OK'; then
  ok 12 'audit: scan=3+read=1+agent=1→WARN；全白名单→OK（均 rc0）'
else
  bad 12 "warn_rc=$RC_W ok_rc=$RC_O out=$OUT_W|$OUT_O"
fi

# RB-13 TC08: sid 无 model-io → SKIPPED rc0（事后门恒不阻断）。
W="$WORK/tc08"
run_audit "$W/no-such.jsonl" 'selftest-sid-missing'
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -qF 'SKIPPED'; then
  ok 13 'audit sid 不存在 → SKIPPED rc=0'
else
  bad 13 "rc=$RC out=$OUT"
fi

# ---------------------------------------------------------------- RB-14 / TC 判例回放（三层命中）
# RB-14 TC09: sess_2dddfbb0 形态——hook 第4次拦 + audit scan=5 WARN + plan 调研词主进程 rc1。
W="$WORK/tc09"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
OUT_H=''; RC_H=0
for _ in $(seq 1 3); do OUT="$(hook Grep)"; done
OUT_H="$(hook Grep)"; RC_H=$?
printf '{"response":{"toolCalls":[{"name":"Grep"},{"name":"Grep"},{"name":"Grep"},{"name":"Grep"},{"name":"Grep"}]}}\n' \
  > "$W/model-io.jsonl"
run_audit "$W/model-io.jsonl" 'sess_2dddfbb0'; RC_A=$?; OUT_A="$OUT"
mk_sunit_plan "$W/plans/task-planfx/task_plan.md" '盘点既有实现' '主进程'
run_plan "$W/plans/task-planfx/task_plan.md"; RC_P=$?; OUT_P="$OUT"
if [ "$RC_H" -eq 2 ] && printf '%s' "$OUT_H" | grep -qF '[research-budget]' \
   && [ "$RC_A" -eq 0 ] && printf '%s' "$OUT_A" | grep -qF '[ctx-audit]' \
   && printf '%s' "$OUT_A" | grep -qF 'WARN' \
   && [ "$RC_P" -eq 1 ] && printf '%s' "$OUT_P" | grep -qF '[research-budget]' \
   && printf '%s' "$OUT_P" | grep -qF 'B1'; then
  ok 14 '判例回放三层命中: hook rc2 + audit WARN + plan B1 rc1'
else
  bad 14 "hook_rc=$RC_H audit_rc=$RC_A plan_rc=$RC_P out=$OUT_H|$OUT_A|$OUT_P"
fi

# ---------------------------------------------------------------- RB-15 / TC 阈值边界
# RB-16..17 顺延：RB-15 为边界，RB-16 为 TH06，RB-17 为 attest help。
# RB-15 TC10: pretool scan=3 放行/第4次拦；off 档同构造全放行；audit scan=3(read=0)→WARN。
W="$WORK/tc10"; mk_plan_dir "$W/enf"; mk_plan_dir "$W/off"
H_ROOT="$W/enf"; H_PD="$W/enf/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
ALL0=1; RC=0; OUT=''
for _ in $(seq 1 3); do OUT="$(hook Grep)"; RC=$?; [ "$RC" -ne 0 ] && ALL0=0; done
OUT4="$(hook Grep)"; RC4=$?
H_ROOT="$W/off"; H_PD="$W/off/plans/task-fx"; H_SID="$SID-off"; H_MODE=off
ALL_OFF=1; RC_OFF=0; OUT_OFF=''
for _ in $(seq 1 4); do OUT_OFF="$(hook Grep)"; RC_OFF=$?; [ "$RC_OFF" -ne 0 ] && ALL_OFF=0; done
printf '{"response":{"toolCalls":[{"name":"Grep"},{"name":"Grep"},{"name":"Grep"}]}}\n' > "$W/scan3.jsonl"
run_audit "$W/scan3.jsonl" 'selftest-scan3'; RC_A=$?; OUT_A="$OUT"
if [ "$ALL0" -eq 1 ] && [ "$RC4" -eq 2 ] && [ "$ALL_OFF" -eq 1 ] \
   && [ "$RC_A" -eq 0 ] && printf '%s' "$OUT_A" | grep -qF 'WARN'; then
  ok 15 '边界: scan=3→rc0/4→rc2；off 档→rc0；audit scan=3→WARN'
else
  bad 15 "first3=$ALL0 r4=$RC4 off=$ALL_OFF audit_rc=$RC_A out=$OUT4|$OUT_OFF|$OUT_A"
fi

# ---------------------------------------------------------------- RB-16 / TH 非调研工具
# RB-16 TH06: Bash 只读命令不触发调研门（确认 matcher 扩容未误伤既有工具面）。
W="$WORK/th06"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
OUT="$(hook Bash '{"command":"ls"}')"; RC=$?
if [ "$RC" -eq 0 ] && ! printf '%s' "$OUT" | grep -qF '[research-budget]'; then
  ok 16 'Bash 不触发调研门 → rc=0 且无 research-budget 输出'
else
  bad 16 "rc=$RC out=$OUT"
fi

# ---------------------------------------------------------------- RB-17 / attest 逃生口静态断言
# 只查 --help，不跑完整 attest（完整门链属 S6/终验范围，本用例不触碰计划锁）。
OUT="$(bash "$ATTEST" --help 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && printf '%s' "$OUT" | grep -qF -- '--skip-research-budget'; then
  ok 17 'attest --help 含 --skip-research-budget（披露型逃生口在位）'
else
  bad 17 "rc=$RC out=$OUT"
fi

# ---------------------------------------------------------------- RB-18 / TC06b 续单 B3 理由校验
# RB-18 TC06b: receipt B3 与 plan 同口径——超预算计数 + findings 空壳 marker→FAIL；
#              [cr-fix 2026-12-05 BLOCKER-2] 双锚 AND: .exempt 理由 + findings 行级理由齐备才放行。
W="$WORK/tc06b"; mkdir -p "$W/.research-budget-side"
B3_SID="$(norm_sid "$SID-b3")"
printf '{"scan":5,"read":0}\n' > "$W/.research-budget-side/$B3_SID.json"
printf '[research-budget:N/A]\n' > "$W/findings.md"
run_receipt "$W"; RC_SHELL=$?; OUT_SHELL="$OUT"
printf '单点查询:路径已知3文件单轮,理由充分登记\n' > "$W/.research-budget-side/$B3_SID.exempt"
printf '[research-budget:N/A] 单点查询:路径已知3文件单轮\n' > "$W/findings.md"
run_receipt "$W"; RC_EXEMPT=$?; OUT_EXEMPT="$OUT"
# 第三态=.exempt 理由保留 + findings 补理由（双锚齐备）→ 放行；空 exempt 负例见 RB-20。
printf '[research-budget:N/A] 单点查询:路径已知3文件单轮\n' > "$W/findings.md"
run_receipt "$W"; RC_REASON=$?; OUT_REASON="$OUT"
if [ "$RC_SHELL" -eq 1 ] && printf '%s' "$OUT_SHELL" | grep -qF 'B3 豁免缺理由(≥10字)' \
   && [ "$RC_EXEMPT" -eq 0 ] && [ "$RC_REASON" -eq 0 ] \
   && printf '%s' "$OUT_REASON" | grep -qF 'receipt OK'; then
  ok 18 'receipt B3: 空壳 marker→rc1+缺理由；exempt→rc0；补理由→rc0'
else
  bad 18 "shell_rc=$RC_SHELL exempt_rc=$RC_EXEMPT reason_rc=$RC_REASON out=$OUT_SHELL|$OUT_EXEMPT|$OUT_REASON"
fi

# ---------------------------------------------------------------- CR-fix 回归 RB-19..23
# [cr-fix 2026-12-05] 审查报告 2 BLOCKER + 3 MAJOR 的针对性回归；每条独立 WORK 子目录。
# RB-19 BLOCKER-1: hook 全链 Read plans 派生 MD → rc0（不得被 check-scope 写保护误伤）。
W="$WORK/rb19"; mk_plan_dir "$W"
H_ROOT="$W"; H_PD="$W/plans/task-fx"; H_SID="$SID"; H_MODE=enforce
printf '# findings fixture\n' > "$H_PD/findings.md"
OUT="$(cd "$W" && hook Read "{\"file_path\":\"$H_PD/findings.md\"}" 2>&1)"; RC=$?
if [ "$RC" -eq 0 ] && ! printf '%s' "$OUT" | grep -qF '[scope] BLOCKED'; then
  ok 19 'hook 全链 Read plans/<task>/findings.md → rc=0（无 scope 误拦）'
else
  bad 19 "rc=$RC out=$OUT"
fi

# RB-20 BLOCKER-2: 空 .exempt（0 字节）即使 findings 双锚之一齐备，三道门均不豁免。
W="$WORK/rb20"; mkdir -p "$W/.research-budget-side"
mk_sunit_plan "$W/task_plan.md" '盘点既有实现' '主进程'
printf '[research-budget:N/A] 单点查询:路径已知3文件单轮\n' > "$W/findings.md"
: > "$W/.research-budget-side/$(norm_sid "$SID").exempt"
H_ROOT="$W"; H_PD="$W"; H_SID="$SID"; H_MODE=enforce
ALL0=1
for _ in $(seq 1 3); do OUT="$(hook Grep)"; [ $? -ne 0 ] && ALL0=0; done
OUT_PT="$(hook Grep)"; RC_PT=$?
run_plan "$W/task_plan.md"; RC_PLAN=$?; OUT_PLAN="$OUT"
printf '{"scan":5,"read":0}\n' > "$W/.research-budget-side/$(norm_sid "$SID").json"
run_receipt "$W"; RC_RCPT=$?; OUT_RCPT="$OUT"
if [ "$ALL0" -eq 1 ] && [ "$RC_PT" -eq 2 ] && [ "$RC_PLAN" -eq 1 ] && [ "$RC_RCPT" -eq 1 ] \
   && printf '%s' "$OUT_PLAN" | grep -qF 'B1 豁免双锚不全' \
   && printf '%s' "$OUT_RCPT" | grep -qF 'B3 .exempt 豁免缺理由'; then
  ok 20 '空 .exempt 三道门均不豁免: pretool rc2 / plan rc1 / receipt rc1'
else
  bad 20 "all0=$ALL0 pt=$RC_PT plan=$RC_PLAN rcpt=$RC_RCPT out=$OUT_PT|$OUT_PLAN|$OUT_RCPT"
fi

# RB-21 MAJOR-3: 空壳 marker + 下一行正文 / 正文偶含 marker 串 → 均不构成登记行。
W="$WORK/rb21"; mk_sunit_plan "$W/task_plan.md" '盘点既有实现' '主进程'
printf '[research-budget:N/A]\n这是下一行的正常正文内容描述超过十个字\n' > "$W/findings.md"
run_plan "$W/task_plan.md"; RC_21A=$?; OUT_21A="$OUT"
printf '正文里偶然提到 [research-budget:N/A] 但没有作为登记行,理由也有十个字以上\n' > "$W/findings.md"
run_plan "$W/task_plan.md"; RC_21B=$?; OUT_21B="$OUT"
if [ "$RC_21A" -eq 1 ] && [ "$RC_21B" -eq 1 ] \
   && printf '%s' "$OUT_21A$OUT_21B" | grep -qF 'findings 豁免缺理由(≥10字)'; then
  ok 21 'marker 行级锚定: 空壳+正文/正文偶含 marker → plan rc1'
else
  bad 21 "rc=$RC_21A/$RC_21B out=$OUT_21A|$OUT_21B"
fi

# RB-22 MAJOR-4: receipt off=SKIP rc0 / warn=FAIL 降级告警 rc0 / enforce=FAIL rc1。
W="$WORK/rb22"; mkdir -p "$W/.research-budget-side"
printf '{"scan":5,"read":0}\n' > "$W/.research-budget-side/s.json"
OUT_OFF="$(TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=off bash "$GATE" receipt "$W" 2>&1)"; RC_OFF=$?
OUT_WARN="$(TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=warn bash "$GATE" receipt "$W" 2>&1)"; RC_WARN=$?
OUT_ENF="$(TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=enforce bash "$GATE" receipt "$W" 2>&1)"; RC_ENF=$?
if [ "$RC_OFF" -eq 0 ] && printf '%s' "$OUT_OFF" | grep -qF '[research-budget] SKIP: off 档全程放行' \
   && [ "$RC_WARN" -eq 0 ] && printf '%s' "$OUT_WARN" | grep -qF 'warn 档 B2/B3 FAIL 降级告警' \
   && printf '%s' "$OUT_WARN" | grep -qF 'B3 超预算未豁免' \
   && [ "$RC_ENF" -eq 1 ]; then
  ok 22 'receipt 档位: off=SKIP rc0 / warn=告警 rc0 / enforce=rc1'
else
  bad 22 "off=$RC_OFF warn=$RC_WARN enforce=$RC_ENF out=$OUT_OFF|$OUT_WARN|$OUT_ENF"
fi

# RB-23 MAJOR-5: attest 缓存键第 13 分量含档位 env（档位变→键变→重跑 B1）。
# 静态断言 cksum 行本身（完整 attest 双锁会写计划 attestation，本 selftest 不触碰计划锁）。
CK_LINE="$(grep -n '_attest_cksum=' "$ATTEST" | tail -n 1)"
if printf '%s' "$CK_LINE" | grep -qF '${skip_research_budget:-}|${TASK_PLANNER_RESEARCH_BUDGET_ENFORCE:-}' \
   && printf '%s' "$CK_LINE" | grep -qF 'sha256sum'; then
  ok 23 'attest 缓存键含 TASK_PLANNER_RESEARCH_BUDGET_ENFORCE 分量'
else
  bad 23 "cksum_line=$CK_LINE"
fi

printf 'PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
