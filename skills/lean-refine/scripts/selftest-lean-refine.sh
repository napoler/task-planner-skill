#!/usr/bin/env bash
# selftest-lean-refine.sh — Rule 124「收尾降复杂度精简（Lean Refine）」静态守护（零新 config 键）
# 断言清单 = task_plan §VC（VC1/VC2/VC3/VC4/VC5）：
#   LR-01 技能入口存在且 frontmatter name=lean-refine
#   LR-02 description 含触发词（精简/瘦身/去冗余）
#   LR-03 分类学 D1-D8 八类标题齐全
#   LR-04 协议含 E1/E2/E3/UNVERIFIED/STOP 面
#   LR-05 报告模板含 等价证据/保留项/回滚/DEFER
#   LR-06 Rule 124 在 part05 与索引中，索引头 1-130
#   LR-07 task-planner SKILL.md 交付前步骤含 Rule 124 + lean-refine
#   LR-08 planctl.py 收尾清理表含「精简」行
#   LR-09 task_plan 模板收尾清理表含「精简」行
#   LR-10 可审查实物 demo 报告存在且含等价证据
#   LR-11 PLAN_EPOCH_MAX=130 且 SKILL.md 无 1-123 残留
#   LR-12 路由登记：template-mapping / agent-coverage 含 lean-refine
# 只读守护，不修改任何文件。2026-12-02 task-lean-refine-20261202 新建。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"
LEAN="$SKILL_ROOT/../lean-refine"
# [2026-12-06 skill-fix-audit] What: Rule 124 随 S92 切分迁 part06；Why: 原单卷锚在新分卷下失效。
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: 核心规则卷与索引已按域删除 → 改读
#   `rules-lookup.sh path critical-rules` 的卫星规则卷 union（Rule 124 正文已迁 task-discipline 卷）；
#   Why: 旧路径（core references/critical-rules-part06.md / critical-rules.md）恒 FAIL 且报错指向不存在文件。
RULES_UNION="$(bash "$CORE_SCRIPTS/rules-lookup.sh" path critical-rules)"
SKILL_MD="$CORE_ROOT/SKILL.md"
PLAN_CONST="$CORE_SCRIPTS/plan-constants.sh"

pass=0; fail=0; skip=0
ok() { pass=$((pass+1)); printf '%s PASS %s\n' "$1" "$2"; }
ng() { fail=$((fail+1)); printf '%s FAIL %s\n' "$1" "$2"; }
sk() { skip=$((skip+1)); printf '%s SKIP %s\n' "$1" "$2"; }
chk() { local tag="$1" label="$2" cmd="$3"; if eval "$cmd" >/dev/null 2>&1; then ok "$tag" "$label"; else ng "$tag" "$label"; fi; }

chk "LR-01" "lean-refine/SKILL.md 存在且 name=lean-refine" "test -f '$LEAN/SKILL.md' && grep -q '^name: lean-refine$' '$LEAN/SKILL.md'"
chk "LR-02" "description 含触发词（精简/瘦身/去冗余）" "grep -q '精简' '$LEAN/SKILL.md' && grep -q '瘦身' '$LEAN/SKILL.md' && grep -q '去冗余' '$LEAN/SKILL.md'"
chk "LR-03" "分类学 D1-D8 八类齐全" "[ \"\$(grep -c '^### D[1-8]' '$LEAN/references/candidate-taxonomy.md')\" = 8 ]"
chk "LR-04" "协议含 E1/E2/E3/UNVERIFIED/STOP" "grep -q 'E1' '$LEAN/references/protocol.md' && grep -q 'E2' '$LEAN/references/protocol.md' && grep -q 'E3' '$LEAN/references/protocol.md' && grep -q 'UNVERIFIED' '$LEAN/references/protocol.md' && grep -q 'STOP' '$LEAN/references/protocol.md'"
chk "LR-05" "报告模板含 等价证据/保留项/回滚/DEFER" "grep -q '等价证据' '$LEAN/references/report-template.md' && grep -q '保留项' '$LEAN/references/report-template.md' && grep -q '回滚' '$LEAN/references/report-template.md' && grep -q 'DEFER' '$LEAN/references/report-template.md'"
# [2026-12-03 task-stop-causes-20261203] 纪元随 Rule 125 顺延（索引头同步，否则 LR-06 误 FAIL）
# [2026-12-03 task-analysis-delegation-20261203] What: LR-06 索引头期望 1-125→1-126；Why: Rule 126 已落地，
#   旧期望会把合法纪元升级误报 FAIL；仍用 head -1 精确匹配首行，回退 1-125 或其它乱改继续 FAIL。
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: 索引头 1-130 断言退役（核心索引已删），改为
#   「Rule 124 在卫星规则卷可检索 ∧ 核心 SKILL.md 无 1-123 过期纪元残留」；Why: 语义=规则可溯源 + 无旧纪元漂移，
#   不再依赖已删除的 critical-rules.md 首行。
chk "LR-06" "Rule 124 在卫星规则卷，核心 SKILL.md 无 1-123 残留" "grep -q 'Rule 124' '$RULES_UNION' && ! grep -q '1-123' '$SKILL_MD'"
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: 「Rule 124」锚从核心 SKILL.md 改指 lean-refine 技能入口
#   （Rule 124 正文/接线现存载体），核心 SKILL.md 侧保留交付前步骤 + lean-refine 路由锚；Why: 核心 SKILL.md 已无编号规则。
chk "LR-07" "核心 SKILL.md 交付前步骤 + lean-refine 路由 ∧ lean-refine SKILL.md 含 Rule 124" "grep -q '交付前必要步骤' '$SKILL_MD' && grep -q 'lean-refine' '$SKILL_MD' && grep -q 'Rule 124' '$LEAN/SKILL.md'"
# [2026-12-04 task-gate-fix-20261203-f R2-9] planctl.py 按功能拆分后收尾清理表渲染在 lib/planctl_render.py，
# 主入口仅做 import 分发。锚聚合 planctl.py+lib/planctl_*.py，语义不变。
# [2026-12-07 task-satellite-migration-20261207 收尾修复] LR-08/LR-09：planctl.py 与 templates/ 仍归核心 task-planner
#   （卫星不含这两类资源），旧 $SCRIPT_DIR/planctl.py 与 $SKILL_ROOT/templates 指向不存在路径 → 改经 CORE_* 解析。
chk "LR-08" "planctl.py/lib 收尾清理表含「精简」行" "grep -q '\"精简\", \"新增重复/死代码/双源真相' '$CORE_SCRIPTS/planctl.py' '$CORE_SCRIPTS'/lib/planctl_*.py"
# [2026-12-12 task-skill-fix-audit-20261212 LR-09 修复] 现象：LR-09 恒 FAIL（模板断言指向 task_plan.md）。
#   根因：模板按 parts 拆分后「收尾清理表」实际渲染源=task_plan-closeout.md:26；templates/task_plan.md 无该行。
#   修法：断言目标改指 parts/task_plan-closeout.md（行内容与正则不变）。
chk "LR-09" "task_plan 模板收尾清理表含「精简」行" "grep -q '^| 精简 | 新增重复/死代码/双源真相' '$CORE_ROOT/templates/parts/task_plan-closeout.md'"
if [ -d "$REPO_ROOT/examples/lean-refine-demo" ]; then
  chk "LR-10" "demo 报告存在且含等价证据" "test -f '$REPO_ROOT/examples/lean-refine-demo/reduction-report.md' && grep -q '等价证据' '$REPO_ROOT/examples/lean-refine-demo/reduction-report.md'"
else
  sk "LR-10" "部署位无 examples 目录（仓库专属，跳过）"
fi
# [2026-12-06 task-solution-card-gate-20261206] What: LR-11 期望值从写死 130 改为动态同步判（PLAN_EPOCH_MAX ==
#   四卷分卷集合 part05-08 最大 #### Rule 号）；Why: 同 R121-10——127-131 五次落地未回填致长期误报，动态化后随纪元顺延，
#   漂移类根除，脱同步仍 FAIL；无 1-123 残留检查保留。
_epoch_lr="$(grep -E '^PLAN_EPOCH_MAX=' "$PLAN_CONST" | head -1 | cut -d= -f2)"
_max_rule_lr="$(grep -hoE '^#{2,4}[[:space:]]+(Rule[[:space:]]+)?[0-9]+' "$RULES_UNION" 2>/dev/null | grep -oE '[0-9]+$' | sort -n | tail -1)"
chk "LR-11" "PLAN_EPOCH_MAX($_epoch_lr) 与 分卷集合最大 Rule($_max_rule_lr) 同步 且无 1-123 残留" "[ '$_epoch_lr' = '$_max_rule_lr' ] && ! grep -q '1-123' '$SKILL_MD'"
chk "LR-12" "路由登记含 lean-refine（mapping+coverage）" "grep -q 'lean-refine' '$SKILL_ROOT/../plan-template-kit/references/template-mapping.md' && grep -q 'lean-refine' '$SKILL_ROOT/../task-dispatch/references/agent-coverage.md'"

# ── 运行期激活面（task-lean-refine-activation-20261202）──────────────────────
GATE="$SCRIPT_DIR/check-lean-refine.sh"
chk "LR-13" "check-lean-refine.sh 存在且可解析" "test -f '$GATE' && bash -n '$GATE'"
# [2026-12-07 task-satellite-migration-20261207 收尾修复] What: 「Rule 124」锚改指 lean-refine 技能入口；Why: 核心
#   SKILL.md 已无编号规则正文，交付前步骤块（'交付前必要步骤'）仍在核心，二锚拆分断言。
chk "LR-14" "运行时：核心 SKILL.md 含交付前必要步骤 ∧ lean-refine SKILL.md 含 Rule 124" "grep -q '交付前必要步骤' '$SKILL_MD' && grep -q 'Rule 124' '$LEAN/SKILL.md'"
if [ -d "$REPO_ROOT/examples/lean-refine-demo" ]; then
  chk "LR-20" "入口含交付前步骤与 Rule 125 且生成器无薄壳拼装" "grep -q '交付前必要步骤' '$REPO_ROOT/skills/task-planner/SKILL.md' && grep -q '回合收尾纪律（Rule 125）' '$REPO_ROOT/skills/task-planner/SKILL.md' && ! grep -q '^DELIVERY_BLOCK=' '$REPO_ROOT/skills/task-planner/lib/install-stub.sh'"
else
  sk "LR-20" "部署位无 canonical 生成器（仓库专属，跳过）"
fi

_fx="$(mktemp -d "${TMPDIR:-/tmp}/lr-gate.XXXXXX")"
mkdir -p "$_fx/p1"
cat > "$_fx/p1/plan-state.json" <<'JSON'
{"plan_tier":"standard","execution_lane":"L2","scope_boundary":{"enabled":true,"include":["src/**/*.py"]},"actions":[],"decisions":[]}
JSON
_out="$(bash "$GATE" "$_fx/p1" --warn 2>&1)"; _rc=$?
if [ "$_rc" -eq 0 ] && printf '%s' "$_out" | grep -q 'MISSING'; then
  ok "LR-15" "无报告 + 代码范围 → warn 可见且 rc=0"
else
  ng "LR-15" "无报告 warn 行为异常 (rc=$_rc out=$_out)"
fi
: > "$_fx/p1/lean-refine-report.md"
if bash "$GATE" "$_fx/p1" --enforce >/dev/null 2>&1; then
  ok "LR-16" "报告存在 → PASS（enforce 下 rc=0）"
else
  ng "LR-16" "报告存在仍 FAIL"
fi
rm -f "$_fx/p1/lean-refine-report.md"
if ! bash "$GATE" "$_fx/p1" --enforce >/dev/null 2>&1; then
  ok "LR-17" "enforce 下无报告 → rc=1（可阻断）"
else
  ng "LR-17" "enforce 下无报告未阻断"
fi
mkdir -p "$_fx/p2"
cat > "$_fx/p2/plan-state.json" <<'JSON'
{"plan_tier":"standard","execution_lane":"L2","scope_boundary":{"enabled":true,"include":["docs/**"]},"actions":[],"decisions":[]}
JSON
if bash "$GATE" "$_fx/p2" --enforce >/dev/null 2>&1; then
  ok "LR-18" "纯文档范围 → SKIP（enforce 下不误伤）"
else
  ng "LR-18" "纯文档范围被误伤"
fi
mkdir -p "$_fx/p3"
cat > "$_fx/p3/plan-state.json" <<'JSON'
{"plan_tier":"standard","execution_lane":"L2","scope_boundary":{"enabled":true,"include":["src/a.py"]},"actions":[{"id":"A1","text":"[lean-refine] 四态：MISSING rc0 / SKIP rc0"}],"decisions":[]}
JSON
_out="$(bash "$GATE" "$_fx/p3" --warn 2>&1)"
if printf '%s' "$_out" | grep -q 'MISSING'; then
  ok "LR-19" "测试结果里提到 SKIP（无冒号）不冒充登记"
else
  ng "LR-19" "SKIP 误命中：$_out"
fi
rm -rf "$_fx"

printf '\n[selftest-lean-refine] Total: %d PASS=%d FAIL=%d SKIP=%d\n' "$((pass+fail+skip))" "$pass" "$fail" "$skip"
[ "$fail" -eq 0 ]
