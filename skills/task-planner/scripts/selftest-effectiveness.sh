#!/usr/bin/env bash
# selftest-effectiveness.sh — Rule 133 起效证明门行为守护（task-effectiveness-gate-20261206 S5）
# What: 临时夹具覆盖判例形态（指针计数+无 replay 锚）FAIL 且逐行点名 133.3、合规形态（可解析
#       [effectiveness:replay] 锚 + --fixture 回放命令）PASS、豁免双锚齐/缺一、mini 声明/无声明、
#       legacy 不追溯、warn/off 档位、--only E1/E2 选择性与 check-complete 接线静态锚。
# Why:  2026-12-06 判例 sess_3f28ea3b 的 VC 全 pass + 30× 未授权 FAILOPEN 掩盖完成时点零消费；
#       门若被削弱为「指针/文档齐全即 PASS」会重演虚假完成，故以判别性回放（正反夹具）守护。
# 已知边界（实测，非静默吞错）→ [2026-12-06 S6 修] --only rc 语义已修复：check-effectiveness.sh
#       rc 现只由 --only 所指定子检查决定（与 Usage 契约一致）；本守护 T12-T15 断言随之升级=
#       输出选择性 + 被选子检查 verdict + rc 隔离；原 S4 缺陷（rc 汇总连坐）已消除并留本注记。
# Usage: bash skills/task-planner/scripts/selftest-effectiveness.sh
# Exit: 0=全 PASS；1=有 FAIL
# 依赖: bash + python3 + mktemp + jq（门本体依赖）
set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
GATE="$ROOT/skills/task-planner/scripts/check-effectiveness.sh"
WIRE="$ROOT/skills/task-planner/scripts/check-complete.sh"

total=0; ok=0; bad=0
run() { # name exp_rc pattern cmd...
  local name="$1" exp_rc="$2" pat="$3"; shift 3
  local out rc
  out="$("$@" 2>&1)"; rc=$?
  total=$((total + 1))
  if [ "$rc" = "$exp_rc" ] && printf '%s\n' "$out" | grep -Fq -- "$pat"; then
    printf '[PASS] %s\n' "$name"; ok=$((ok + 1))
  else
    printf '[FAIL] %s (rc=%s expect=%s, want=%s)\n' "$name" "$rc" "$exp_rc" "$pat"
    printf '%s\n' "$out" | head -4
    bad=$((bad + 1))
  fi
}
run_absent() { # name exp_rc absent_pat present_pat cmd...
  local name="$1" exp_rc="$2" absent="$3" present="$4"; shift 4
  local out rc
  out="$("$@" 2>&1)"; rc=$?
  total=$((total + 1))
  if [ "$rc" = "$exp_rc" ] \
     && printf '%s\n' "$out" | grep -Fq -- "$present" \
     && ! printf '%s\n' "$out" | grep -Fq -- "$absent"; then
    printf '[PASS] %s\n' "$name"; ok=$((ok + 1))
  else
    printf '[FAIL] %s (rc=%s expect=%s, present=%s, absent=%s)\n' "$name" "$rc" "$exp_rc" "$present" "$absent"
    printf '%s\n' "$out" | head -4
    bad=$((bad + 1))
  fi
}
static() { # name file literal
  local name="$1" file="$2" pat="$3"
  total=$((total + 1))
  if [ -f "$file" ] && grep -Fq -- "$pat" "$file"; then
    printf '[PASS] %s\n' "$name"; ok=$((ok + 1))
  else
    printf '[FAIL] %s (missing anchor: %s)\n' "$name" "$pat"; bad=$((bad + 1))
  fi
}

# ── fixture 工厂（最小 plan-state.json；只写 mktemp 沙箱，退出清理）──
mkfix() { # dir kind
  mkdir -p "$1"
  python3 - "$1" "$2" <<'FIXEOF'
import json, pathlib, sys
p = pathlib.Path(sys.argv[1]); kind = sys.argv[2]
decl = kind not in ('mini_nodecl',)
strong = kind in ('wired', 'only_e1')
replay = kind in ('wired', 'only_e2')
tier = 'mini' if kind.startswith('mini_') else 'standard'
created = '2026-11-30T00:00:00Z' if kind == 'legacy' else '2026-12-06T00:00:00Z'
doc = {
  'created_at': created,
  'plan_tier': tier,
  'requirements': [{'id': 'R1',
    'text': '机制交付使 basic-logic-gate 在真实执行链起效，消费面调用点须可回放' if decl else '修复脚本退出码并补单元测试',
    'type': '机制' if decl else '手段'}],
  'goals': [{'id': 'G1', 'verify': '门在真实执行链被消费并起效' if decl else '脚本 exit 0'}],
  'vcs': [{'id': 'VC-2',
    'criterion': '挂接链≥15 文件含 basic-logic-gate 指针且路径可达' if decl else '脚本退出码为 0',
    'command': 'bash --fixture fixture/replay.sh 回放判例形态 FAIL / 合规形态 PASS；消费面调用点 consumer.sh:2 双命中' if strong else 'rg -l basic-logic-gate AGENTS.md docs/standards 命中清单逐一点名',
    'evidence': ''}],
  'scope_limits': [],
}
(p / 'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False))
if replay:
    (p / 'consumer.sh').write_text('#!/bin/bash\n# consumption face\nscan_basic_logic() { :; }\n')
    (p / 'findings.md').write_text('[effectiveness:replay] consumer.sh:2; 判例形态 FAIL / 合规形态 PASS; bash --fixture fixture/replay.sh\n')
if kind == 'exempt_ok':
    (p / 'findings.md').write_text('- [effectiveness:N/A] 本计划纯文档一次性数据交付无执行链消费面故豁免\n')
    (p / '.research-budget-side').mkdir(exist_ok=True)
    (p / '.research-budget-side' / 'sid.exempt').write_text('纯文档一次性数据交付无机制消费面豁免登记\n')
if kind == 'exempt_no_na':
    (p / '.research-budget-side').mkdir(exist_ok=True)
    (p / '.research-budget-side' / 'sid.exempt').write_text('纯文档一次性数据交付无机制消费面豁免登记\n')
if kind == 'exempt_no_file':
    (p / 'findings.md').write_text('- [effectiveness:N/A] 本计划纯文档一次性数据交付无执行链消费面故豁免\n')
FIXEOF
}

TMPD="$(mktemp -d "${TMPDIR:-/tmp}/effectiveness-selftest.XXXXXX")" || exit 2
trap 'rm -rf -- "$TMPD"' EXIT
for k in paper wired only_e1 only_e2 exempt_ok exempt_no_na exempt_no_file mini_nodecl mini_decl legacy; do
  mkfix "$TMPD/$k" "$k"
done

# ═══ T1-T2 判例形态 vs 合规形态（判别性回放）═══
run "T1 判例形态(指针计数+无锚) rc=1 且点名 133.3" 1 '133.3' bash "$GATE" "$TMPD/paper"
run "T2 合规形态(replay 锚可解析+--fixture) rc=0" 0 'PASS: E1=PASS E2=PASS' bash "$GATE" "$TMPD/wired"

# ═══ T3-T5 豁免双锚（缺一即 FAIL）═══
run "T3 豁免双锚齐(含声明) rc=0 SKIP" 0 'SKIP 纯文档/一次性数据交付：豁免双锚齐备' bash "$GATE" "$TMPD/exempt_ok"
run "T4 豁免缺 findings 行级 N/A rc=1" 1 '豁免双锚不全' bash "$GATE" "$TMPD/exempt_no_na"
run "T5 豁免缺 .exempt 标志文件 rc=1" 1 '豁免双锚不全' bash "$GATE" "$TMPD/exempt_no_file"

# ═══ T6-T7 mini/l0 SKIP 政策（降档绕过防护）═══
run "T6 mini 无声明 rc=0 SKIP TIER" 0 'SKIP plan_tier=mini' bash "$GATE" "$TMPD/mini_nodecl"
run "T7 mini 含机制交付声明 rc=1 不 SKIP" 1 'FAIL E1' bash "$GATE" "$TMPD/mini_decl"

# ═══ T8 legacy 存量不追溯 ═══
run "T8 created_at 早于上线日 rc=0 SKIP LEGACY" 0 'SKIP legacy 计划' bash "$GATE" "$TMPD/legacy"

# ═══ T9-T11 档位（FAIL 不阻断 / 整门关闭 / CLI 覆盖 env）═══
run "T9 warn 档 FAIL 不阻断 rc=0" 0 'WARN 档：FAIL 未阻断' env TASK_PLANNER_EFFECTIVENESS_ENFORCE=warn bash "$GATE" "$TMPD/paper"
run "T10 off 档整门 SKIP rc=0" 0 'SKIP TASK_PLANNER_EFFECTIVENESS_ENFORCE=off' env TASK_PLANNER_EFFECTIVENESS_ENFORCE=off bash "$GATE" "$TMPD/paper"
run "T11 --warn 覆盖 env=enforce rc=0" 0 'WARN 档：FAIL 未阻断' env TASK_PLANNER_EFFECTIVENESS_ENFORCE=enforce bash "$GATE" "$TMPD/paper" --warn

# ═══ T12-T15 --only E1/E2 输出选择性与被选子检查 verdict ═══
# 说明: 见头部注记——门 --only rc 已修复为只看所指定子检查（S6 修）；T12/T13 用
#       only_e1（E1 FAIL / E2 PASS）与 only_e2（E1 PASS / E2 FAIL）分别验被选子检查 verdict
#       与 rc 隔离，用 wired（双 PASS）验 PASS 分支输出仅含被选子检查。
run_absent "T12 --only E2 只输出 E2：PASS 分支 rc=0" 0 'PASS: E1' 'PASS: E2=PASS' bash "$GATE" "$TMPD/wired" --only E2
run_absent "T13 --only E1 只输出 E1：PASS 分支 rc=0" 0 'PASS: E2' 'PASS: E1=PASS' bash "$GATE" "$TMPD/wired" --only E1
run_absent "T14 --only E1 命中 E1 FAIL、不输出 E2 rc=1" 1 'PASS E2:' 'FAIL E1:' bash "$GATE" "$TMPD/only_e1" --only E1
run_absent "T15 --only E2 命中 E2 FAIL、不输出 E1 rc=1" 1 'PASS E1:' 'FAIL E2:' bash "$GATE" "$TMPD/only_e2" --only E2

# ═══ T16-T17 check-complete 接线静态锚（S5）═══
static "T16 check-complete.sh 含 EFFECTIVENESS GATE 段" "$WIRE" 'EFFECTIVENESS GATE'
static "T17 check-complete.sh 用 SCRIPT_DIR 相对调用门" "$WIRE" '"$SCRIPT_DIR/check-effectiveness.sh"'

echo "Total: $total PASS=$ok FAIL=$bad"
[ "$bad" -eq 0 ] || exit 1
exit 0
