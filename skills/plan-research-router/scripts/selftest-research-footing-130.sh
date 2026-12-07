#!/usr/bin/env bash
# selftest-research-footing-130.sh — Rule 130 调研先行与来源等价行为守护（task-research-first-20261205）
# What: F4 第三出口正/负例 + F7 wheel-check 正/负例/legacy/网络不可用等价 + 模板两块静态锚 + 守卫负例。
# Why:  判别性验证=ISSUE-F4-INREPO 活体判例回放（内仓声明→PASS / 无声明→FAIL）；
#       F7 enforce（用户 2026-12-05 裁决）+ 全模板两块（用户显式指令）须可机器复验。
# Usage: bash skills/task-planner/scripts/selftest-research-footing-130.sh
# Exit:  0=全 PASS；1=有 FAIL
# 依赖: bash + python3 + mktemp（git 仓内运行）
set -u
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
GATE="$ROOT/skills/task-planner/scripts/check-research-footing.sh"
GUARD=("$ROOT/skills/task-planner/scripts/check-template-principles.sh")
G="bash $GATE"
total=0; ok=0; bad=0
run() { local name="$1" exp_rc="$2" pat="$3"; shift 3
  local out rc
  out=$("$@" 2>&1); rc=$?
  total=$((total+1))
  if [ "$rc" = "$exp_rc" ] && echo "$out" | grep -q "$pat"; then
    printf '[PASS] %s\n' "$name"; ok=$((ok+1))
  else
    printf '[FAIL] %s (rc=%s expect=%s)\n' "$name" "$rc" "$exp_rc"
    echo "$out" | head -3
    bad=$((bad+1))
  fi
}
# ── fixture 工厂（最小 plan-state.json）──
mkfix() { # dir created_at research_json decisions_json evidence_faces_json
  mkdir -p "$1"
  python3 - "$@" <<'FIXEOF'
import json, sys
d, ca, rj, dj, ef = sys.argv[1:6]
doc = {
  "created_at": ca,
  "requirements": [{"id": "R1", "text": "修复部署脚本的接口退出码并补单元测试", "type": "手段"}],
  "goals": [{"id": "G1", "text": "修复接口退出码"}],
  "phases": [{"id": "Phase 1", "name": "修复脚本"}],
  "resources": [{"id": "RES-1", "locator": "skills/task-planner/scripts/check-research-footing.sh:1"}],
  "decisions": json.loads(dj),
  "research": json.loads(rj),
  "errors": []
}
if ef:
    _efv = json.loads(ef)
    doc["evidence_faces"] = _efv if isinstance(_efv, list) else [_efv]
json.dump(doc, open(d + "/plan-state.json", "w"), ensure_ascii=False)
FIXEOF
}

# ═══ T1-T6 门行为断言（mktemp 沙箱）═══
TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT
INREPO='[{"source":"local:skills/x.py","note":"层0索引"},{"source":"history:plans/old","note":"层2历史"},{"source":"corpus:knowledge/n.md","note":"层3语料"}]'
mkfix "$TMPD/t1" "2026-12-06T00:00:00Z" "$INREPO" '[{"id":"D1","decision":"纯内仓","rationale":"[in-repo-sufficient] 调研对象=本仓机制，无外部依赖面，内仓锚齐备"}]' ""
run "T1 F4 内仓声明→PASS(in-repo-sufficient)" 0 "PASS(in-repo-sufficient)" bash "$GATE" "$TMPD/t1" --only F4
mkfix "$TMPD/t2" "2026-12-06T00:00:00Z" "$INREPO" '[]' ""
run "T2 无声明→FAIL F4 rc=1" 1 "FAIL F4" bash "$GATE" "$TMPD/t2" --only F4
mkfix "$TMPD/t3" "2026-12-06T00:00:00Z" '[{"source":"https://github.com/jqlang/jq/issues/1","note":"[wheel-check] 上游已有方案，decision=reuse（复用输出约定）"},{"source":"local:skills/x.py","note":"[unverified-reference] 未验证参考"},{"source":"history:plans/o","note":"历史"}]' '[]' ""
run "T3 F7 网络锚 wheel-check→PASS" 0 "PASS(wheel-check" bash "$GATE" "$TMPD/t3" --only F7
mkfix "$TMPD/t4" "2026-12-06T00:00:00Z" '[{"source":"local:skills/x.py","note":"无标记普通条目"},{"source":"history:plans/o","note":"历史"},{"source":"corpus:knowledge/n.md","note":"语料"}]' '[]' ""
run "T4 工程面无 wheel-check→FAIL F7 rc=1" 1 "FAIL F7" bash "$GATE" "$TMPD/t4" --only F7
mkfix "$TMPD/t5" "2026-12-05T00:00:00Z" '[{"source":"local:skills/x.py","note":"普通条目"}]' '[]' ""
run "T5 legacy 计划→SKIP F7 不追溯" 0 "SKIP F7" bash "$GATE" --only F7 "$TMPD/t5"
mkfix "$TMPD/t6" "2026-12-06T00:00:00Z" '[{"source":"local:skills/x.py","note":"[wheel-check] probe UNREACHABLE 在案，参考内仓判例，decision=adapt（改造本地实现）"},{"source":"history:plans/o","note":"历史"}]' '[]' '{"face":"availability","target":"network","status":"UNREACHABLE","method":"probe-channel.sh","anchor":"rc=0 ts=2026-12-06 scope=network out_sha=abc"}'
run "T6 网络不可用等价→PASS F7" 0 "PASS(wheel-check" bash "$GATE" "$TMPD/t6" --only F7

# ═══ T7-T9 模板两块静态锚 + 守卫负例 ═══
JDIR="$ROOT/skills/task-planner/templates/json"
VDIR="$ROOT/skills/task-planner/templates/variant"
c=0
for f in "$JDIR"/*.template.json; do
  b="$(basename "$f")"
  [ "$b" = "decision-point.template.json" ] && continue
  [ "$b" = "dirty-worktree.template.json" ] && continue
  # [2026-12-06 task-template-align-spec2-20261205 CR finding-4] 移除 article-batch 死豁免：
  #   该文件已迁出受管目录，豁免永不命中；保留会静默放行未来误入的非计划 JSON（T7 调研两块检查绕过）。
  total=$((total+1))
  if python3 -I -c "
import json,sys
d=json.load(open('$f'))
ids=[s.get('id') for s in (d.get('sections') or [])]
blob=''.join(str(b.get('text','')) for s in (d.get('sections') or []) for b in (s.get('blocks') or []))
sys.exit(0 if ('sec-research-local' in ids and 'sec-research-net' in ids and '**规格**' in blob and '**执行体**' in blob) else 1)
"; then
    ok=$((ok+1))
  else
    printf '[FAIL] T7 JSON 缺两块或三要素: %s\n' "$b"; bad=$((bad+1))
  fi
done
printf '[INFO] T7 JSON 模板两块+三要素静态锚: 共 %d 个已检\n' "$(ls "$JDIR"/*.template.json | wc -l)"
for f in "$VDIR"/*.md "$ROOT/skills/task-planner/templates/task_plan.md"; do
  [ -e "$f" ] || continue
  total=$((total+1))
  if grep -q "## 🔍 本地调研" "$f" && grep -q "## 🌐 网络调研" "$f" && grep -q '\*\*规格\*\*' "$f" && grep -q '\*\*执行体\*\*' "$f"; then
    ok=$((ok+1))
  else
    printf '[FAIL] T8 MD 缺两块或三要素: %s\n' "$(basename "$f")"; bad=$((bad+1))
  fi
done

# ═══ T9 守卫负例（变异：临时删一模板两块 → 守卫应 FAIL）═══
AV="$JDIR/audio-voice.template.json"
cp "$AV" "$TMPD/av.bak"
python3 -I -c "
import json
d=json.load(open('$AV'))
d['sections']=[s for s in d['sections'] if s.get('id') not in ('sec-research-local','sec-research-net')]
json.dump(d,open('$AV','w'),ensure_ascii=False,separators=(',',':'))
"
total=$((total+1))
if bash "$ROOT/skills/task-planner/scripts/check-template-principles.sh" >/dev/null 2>&1; then
  printf '[FAIL] T9 守卫负例：删两块后守卫仍 PASS（检查项未生效）\n'; bad=$((bad+1))
else
  printf '[PASS] T9 守卫负例：删两块→守卫 FAIL\n'; ok=$((ok+1))
fi
cp "$TMPD/av.bak" "$AV"
# ═══ T10 kit spec_version 对账（三处锚一致）═══
total=$((total+1))
KITV="$(grep -Eo 'spec_version=[0-9]+' "$ROOT/skills/plan-template-kit/SKILL.md" | head -1 | cut -d= -f2)"
REGV="$(grep -Eo 'SPEC_VERSION=[0-9]+' "$ROOT/skills/plan-template-kit/references/principle-template-registry.md" | head -1 | cut -d= -f2)"
JSONV="$(python3 -I -c "import json;print(json.load(open('$JDIR/task_plan.template.json'))['meta']['lineage']['spec_version'])")"
if [ "$KITV" = "2" ] && [ "$REGV" = "2" ] && [ "$JSONV" = "2" ]; then
  printf '[PASS] T10 kit spec_version 对账（SKILL=%s registry=%s lineage=%s）\n' "$KITV" "$REGV" "$JSONV"; ok=$((ok+1))
else
  printf '[FAIL] T10 kit spec_version 对账（SKILL=%s registry=%s lineage=%s）\n' "$KITV" "$REGV" "$JSONV"; bad=$((bad+1))
fi
echo "Total: $total PASS=$ok FAIL=$bad"
[ "$bad" -eq 0 ] || exit 1
