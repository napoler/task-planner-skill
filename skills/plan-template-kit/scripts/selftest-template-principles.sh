#!/bin/bash
# selftest-template-principles.sh — 原则→模板区块注册表与覆盖守卫机器守护（S5）
# 覆盖：注册表存在与关键词/守卫脚本/--selftest-smoke rc=0 与正反夹具行为/kit 指针(含双参照)
set -euo pipefail

PASS=0
FAIL=0

ok()  { PASS=$((PASS + 1)); echo "  [PASS] $1"; }
bad() { FAIL=$((FAIL + 1)); echo "  [FAIL] $1" >&2; }

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"

REGISTRY="$ROOT/skills/plan-template-kit/references/principle-template-registry.md"
GUARD="$SKILL_ROOT/scripts/check-template-principles.sh"
KIT_SKILL="$ROOT/skills/plan-template-kit/SKILL.md"

# [2026-12-08 task-kit-align-spec2-20261208 B3] 读取注册表 `registry-assertions` 机读块的 SPEC_VERSION 权威值。
# Why: TP-07 旧断言只靠历史串 `spec_version=1` 假通过（注册表正文提及即命中），无法证明口径=2。
registry_spec_assert() { # file -> SPEC_VERSION 值（缺块/缺键输出空）
  awk '/^```registry-assertions/{f=1;next} /^```/{if(f)exit} f && /^SPEC_VERSION=/{sub(/^SPEC_VERSION=/,"");gsub(/[[:space:]]/,"");print;exit}' "$1" 2>/dev/null || true
}

echo "=== selftest-template-principles: 原则注册表 + 覆盖守卫 ==="

# TP-01: 注册表存在
if [ -f "$REGISTRY" ]; then
  ok "TP-01: 注册表文件存在(principle-template-registry.md)"
else
  bad "TP-01: 注册表文件缺失: $REGISTRY"
fi

# TP-02: 注册表关键词覆盖（防倒退/验证/证据/理解迭代/双参照/spec_version）
kw_ok=1
for kw in 防倒退 验证 证据 理解迭代 双参照 spec_version; do
  if [ -f "$REGISTRY" ] && grep -Fq -- "$kw" "$REGISTRY"; then
    :
  else
    kw_ok=0
    bad "TP-02: 注册表缺关键词[$kw]"
  fi
done
if [ "$kw_ok" -eq 1 ]; then
  ok "TP-02: 注册表含必备关键词(防倒退/验证/证据/理解迭代/双参照/spec_version)"
fi

# TP-03: 守卫脚本存在且可执行
if [ -f "$GUARD" ] && [ -x "$GUARD" ]; then
  ok "TP-03: 守卫脚本存在且可执行(check-template-principles.sh)"
else
  bad "TP-03: 守卫脚本缺失或不可执行: $GUARD"
fi

# TP-04: 守卫 --selftest-smoke rc=0 且含 PASS
tmp_smoke="/tmp/_tp_smoke_selftest.$$"
if [ -x "$GUARD" ]; then
  set +e
  bash "$GUARD" --selftest-smoke >"$tmp_smoke" 2>&1
  rc=$?
  set -e
  if [ $rc -eq 0 ] && grep -q "SELFTEST-SMOKE PASS" "$tmp_smoke"; then
    ok "TP-04: 守卫 --selftest-smoke rc=0 且输出 SELFTEST-SMOKE PASS"
  else
    bad "TP-04: 守卫 --selftest-smoke 异常 rc=$rc"
    sed -n '1,40p' "$tmp_smoke" >&2 || true
  fi
else
  bad "TP-04: 无法执行守卫 --selftest-smoke（脚本不可执行）"
fi

# TP-05: 正反夹具行为级（缺块 FAIL / 全齐 PASS）——由 smoke 内 case 断言并输出
if [ -f "$tmp_smoke" ] && grep -q "\[smoke\]\[PASS\] all-ok" "$tmp_smoke" && grep -q "\[smoke\]\[PASS\] missing-block" "$tmp_smoke"; then
  ok "TP-05: 正反夹具行为级通过(all-ok PASS / missing-block FAIL)"
else
  bad "TP-05: 正反夹具行为级证据缺失（期望 smoke 输出 all-ok 与 missing-block PASS）"
fi
# smoke 证据保留到 TP-08 复核后再清理

# TP-06: kit 指针行（注册表路径 + 派生铁律含“双参照”）
if [ -f "$KIT_SKILL" ] && grep -Fq 'references/principle-template-registry.md' "$KIT_SKILL" && grep -Fq '双参照' "$KIT_SKILL"; then
  ok "TP-06: plan-template-kit SKILL.md 含注册表指针与派生铁律(双参照)"
else
  bad "TP-06: kit SKILL.md 指针或双参照关键词缺失"
fi

# TP-07: 派生铁律与 spec_version=2 在注册表显式可 grep；断言权威值=2 并以 v1 负控制禁止旧串假通过（B3）
tp07_ok=1
[ -f "$REGISTRY" ] || tp07_ok=0
if [ -f "$REGISTRY" ]; then
  grep -Fq '派生铁律' "$REGISTRY" || tp07_ok=0
  grep -Fq '二级派生' "$REGISTRY" || tp07_ok=0
  grep -Fq 'spec_version=2' "$REGISTRY" || tp07_ok=0
  [ "$(registry_spec_assert "$REGISTRY")" = "2" ] || tp07_ok=0
fi
# 负控制：同解析器读 v1 夹具必须得 1——证明「v1 不会被当 v2 通过」，历史串不再能假通过
tmp_reg_v1="/tmp/_tp_reg_v1.$$"
printf '```registry-assertions\nSPEC_VERSION=1\n```\n' > "$tmp_reg_v1"
tp07_neg="$(registry_spec_assert "$tmp_reg_v1")"
rm -f "$tmp_reg_v1"
[ "$tp07_neg" = "1" ] || tp07_ok=0
# [2026-12-08 task-kit-align-spec2 fix-wave C1] 守护：inject --with-base --dry-run 不得把 kit 声明回写为 v1（自毁路径回归）。
#   What: 断言 ① dry-run rc=0 且输出 `KIT unchanged`（正向、防脚本崩溃时半开放行）；② 不产出 `KIT replace`；③ kit 声明行保持 spec_version=2。
#   Why:  ensure_kit 旧实现 want 固定 v1 串，命中即整行替换 kit SKILL.md 的 v2 声明（scan/catalog 的 CURRENT-SPEC 唯一来源被推翻）；
#         复验审查指出纯否定断言在 inject 报错退出（输出空）时仍 PASS，故补正向断言堵住 fail-open。
INJECT="$SKILL_ROOT/scripts/inject-template-lineage.sh"
if [ -f "$INJECT" ]; then
  inj_out="$(bash "$INJECT" --with-base --dry-run 2>&1)"; inj_rc=$?
  if [ "$inj_rc" -ne 0 ] || ! printf '%s\n' "$inj_out" | grep -Fq 'KIT unchanged'; then
    tp07_ok=0
  fi
  if printf '%s\n' "$inj_out" | grep -Fq 'KIT replace'; then
    tp07_ok=0
  fi
else
  tp07_ok=0
fi
# kit 声明行首条 spec_version 即权威版本（retrofit SOP step1 唯一权威源）
kit_decl_spec="$(grep -Eo '^> 模板规范版本: spec_version=[0-9]+' "$KIT_SKILL" 2>/dev/null | head -n1 | grep -Eo '[0-9]+$' || true)"
[ "$kit_decl_spec" = "2" ] || tp07_ok=0
# 负控制：v1 声明夹具经同一解析必须得 1——证明上面「kit 保持 v2」断言非恒真（v1 会被检出）
tmp_kit_v1="/tmp/_tp_kit_v1.$$"
printf '# Kit fixture\n\n> 模板规范版本: spec_version=1（夹具）\n' > "$tmp_kit_v1"
kit_neg="$(grep -Eo '^> 模板规范版本: spec_version=[0-9]+' "$tmp_kit_v1" | head -n1 | grep -Eo '[0-9]+$' || true)"
rm -f "$tmp_kit_v1"
[ "$kit_neg" = "1" ] || tp07_ok=0
if [ "$tp07_ok" -eq 1 ]; then
  ok "TP-07: 注册表含 派生铁律/二级派生/spec_version=2 且权威断言=2（负控制：v1 不通过）；inject dry-run 不回写 v1、kit 声明保持 v2"
else
  bad "TP-07: 注册表派生铁律或 spec_version=2/权威断言缺失，或 v1 负控制异常，或 inject 回写 v1/kit 声明≠v2"
fi

# TP-08: Rule 113.10 强制展示示例实物的文本锚 + 行为负控制（smoke case-3）
# [2026-12-08 B3] rules-lookup.sh 实体在 task-planner/scripts（kit 目录无此文件），复用脚本顶部 CORE_SCRIPTS 解析。
if grep -Fq '113.10 **展示义务与项目级强制' "$(bash "$CORE_SCRIPTS/rules-lookup.sh" path critical-rules)" \
   && grep -Fq '[example-gate]' "$CORE_SCRIPTS/attest-plan.sh" \
   && grep -Fq 'examples/json-template-upgrade/review.md' "$REGISTRY" \
   && [ -f "$tmp_smoke" ] && grep -q "\[smoke\]\[PASS\] empty-example" "$tmp_smoke"; then
  ok "TP-08: Rule 113.10 + [example-gate] + 权威实物锚 + 空壳示例负控制全在位"
else
  bad "TP-08: 强制展示示例锚或空壳负控制缺失"
fi
rm -f "$tmp_smoke"

echo ""
printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS + FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
