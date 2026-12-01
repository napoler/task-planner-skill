#!/usr/bin/env bash
# selftest-lean-refine.sh — Rule 124「收尾降复杂度精简（Lean Refine）」静态守护（零新 config 键）
# 断言清单 = task_plan §VC（VC1/VC2/VC3/VC4/VC5）：
#   LR-01 技能入口存在且 frontmatter name=lean-refine
#   LR-02 description 含触发词（精简/瘦身/去冗余）
#   LR-03 分类学 D1-D8 八类标题齐全
#   LR-04 协议含 E1/E2/E3/UNVERIFIED/STOP 面
#   LR-05 报告模板含 等价证据/保留项/回滚/DEFER
#   LR-06 Rule 124 在 part05 与索引中，索引头 1-124
#   LR-07 task-planner SKILL.md 交付前步骤含 Rule 124 + lean-refine
#   LR-08 planctl.py 收尾清理表含「精简」行
#   LR-09 task_plan 模板收尾清理表含「精简」行
#   LR-10 可审查实物 demo 报告存在且含等价证据
#   LR-11 PLAN_EPOCH_MAX=124 且 SKILL.md 无 1-123 残留
#   LR-12 路由登记：template-mapping / agent-coverage 含 lean-refine
# 只读守护，不修改任何文件。2026-12-02 task-lean-refine-20261202 新建。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"
LEAN="$SKILL_ROOT/../lean-refine"
RULES_P05="$SKILL_ROOT/references/critical-rules-part05.md"
RULES_IDX="$SKILL_ROOT/references/critical-rules.md"
SKILL_MD="$SKILL_ROOT/SKILL.md"
PLAN_CONST="$SCRIPT_DIR/plan-constants.sh"

pass=0; fail=0
ok() { pass=$((pass+1)); printf '%s PASS %s\n' "$1" "$2"; }
ng() { fail=$((fail+1)); printf '%s FAIL %s\n' "$1" "$2"; }
chk() { local tag="$1" label="$2" cmd="$3"; if eval "$cmd" >/dev/null 2>&1; then ok "$tag" "$label"; else ng "$tag" "$label"; fi; }

chk "LR-01" "lean-refine/SKILL.md 存在且 name=lean-refine" "test -f '$LEAN/SKILL.md' && grep -q '^name: lean-refine$' '$LEAN/SKILL.md'"
chk "LR-02" "description 含触发词（精简/瘦身/去冗余）" "grep -q '精简' '$LEAN/SKILL.md' && grep -q '瘦身' '$LEAN/SKILL.md' && grep -q '去冗余' '$LEAN/SKILL.md'"
chk "LR-03" "分类学 D1-D8 八类齐全" "[ \"\$(grep -c '^### D[1-8]' '$LEAN/references/candidate-taxonomy.md')\" = 8 ]"
chk "LR-04" "协议含 E1/E2/E3/UNVERIFIED/STOP" "grep -q 'E1' '$LEAN/references/protocol.md' && grep -q 'E2' '$LEAN/references/protocol.md' && grep -q 'E3' '$LEAN/references/protocol.md' && grep -q 'UNVERIFIED' '$LEAN/references/protocol.md' && grep -q 'STOP' '$LEAN/references/protocol.md'"
chk "LR-05" "报告模板含 等价证据/保留项/回滚/DEFER" "grep -q '等价证据' '$LEAN/references/report-template.md' && grep -q '保留项' '$LEAN/references/report-template.md' && grep -q '回滚' '$LEAN/references/report-template.md' && grep -q 'DEFER' '$LEAN/references/report-template.md'"
chk "LR-06" "Rule 124 在 part05+索引，索引头 1-124" "grep -q '^#### Rule 124 ' '$RULES_P05' && grep -q 'Rule 124' '$RULES_IDX' && head -1 '$RULES_IDX' | grep -q '1-124'"
chk "LR-07" "SKILL.md 交付前步骤含 Rule 124 + lean-refine" "grep -q 'Rule 124 收尾精简' '$SKILL_MD' && grep -q 'lean-refine' '$SKILL_MD'"
chk "LR-08" "planctl.py 收尾清理表含「精简」行" "grep -q '\"精简\", \"新增重复/死代码/双源真相' '$SCRIPT_DIR/planctl.py'"
chk "LR-09" "task_plan 模板收尾清理表含「精简」行" "grep -q '^| 精简 | 新增重复/死代码/双源真相' '$SKILL_ROOT/templates/task_plan.md'"
chk "LR-10" "demo 报告存在且含等价证据" "test -f '$REPO_ROOT/examples/lean-refine-demo/reduction-report.md' && grep -q '等价证据' '$REPO_ROOT/examples/lean-refine-demo/reduction-report.md'"
chk "LR-11" "PLAN_EPOCH_MAX=124 且无 1-123 残留" "grep -q '^PLAN_EPOCH_MAX=124$' '$PLAN_CONST' && ! grep -q '1-123' '$SKILL_MD'"
chk "LR-12" "路由登记含 lean-refine（mapping+coverage）" "grep -q 'lean-refine' '$SKILL_ROOT/../plan-template-kit/references/template-mapping.md' && grep -q 'lean-refine' '$SKILL_ROOT/../task-dispatch/references/agent-coverage.md'"

printf '\n[selftest-lean-refine] Total: %d PASS=%d FAIL=%d\n' "$((pass+fail))" "$pass" "$fail"
[ "$fail" -eq 0 ]
