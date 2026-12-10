#!/usr/bin/env bash
# selftest-template-sense.sh — task-v096 P6-S1: 三时点模板感知网（Rule 34.7）行为级守护
# 守护面（T1 机器激活点 + T2 条款锚 + T3 终验 warn 兜底）:
#   case-1 T1 正例: init-session 类型空缺（general 兜底）→ 输出含 [template-sense] 且生成的 task_plan.md 末尾含「🔁 模板感知」区块
#   case-2 T1 正例: 未知类型 foobar → 输出含 [template-sense] 与「🔁 模板感知」
#   case-3 T1 负例: 已知类型 bugfix → [template-sense] 计 0（known-type 路径零触发）
#   case-4 条款锚: critical-rules-template.md 34.7 恰 1 条且含「研究前置/审后落盘」；plan-template-kit SKILL.md 含「研究前置/审后落盘合约（34.7）」；4 相关文件不含旧「全自动不 AskUserQuestion，silent 合法」
#   case-5 T3 warn: 计划含「🔁 模板感知」区块且无处置登记 → check-complete 输出含 [template-sense]；无区块计划零输出
#   case-6 registry 自检: selftest-registry.tsv 含本脚本登记行（含本 S-unit 写入的 dep_anchors）
#   case-7 T1 CR-fix 负例: mini 档（tier=mini + 空类型）→ 产物 mini-lite 带标记, 无「🔁 模板感知」区块、无 general 注释（无标记守卫消除 P1-1）
#   case-8 T1 CR-fix 负例: 重跑（先 bugfix 再空类型重跑）→ 产物类型标记仍 bugfix 且无感知区块（无标记守卫消除 P1-2, 来源守卫保留）
#   case-9 静态守护: Rule16 35/46 验收句保留；34.1 三层；研究前置/用户明确审核授权在 kit/advisor/critical-rules-template
# 9 断言全 PASS exit 0; 任一 FAIL exit 1。行为级用例临时产物均在 mktemp -d 目录, 脚本退出前清理, 不写仓库内任何路径。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
# [task-v171 模板域收编 2026-10-12 锚修复] 现象: case-4 FAIL（34.7 条数=0）｜
# 根因: Rule 34.7 随 Rule 34 模板域收编入 plan-template-kit（S25），全文已逐字迁至
#   skills/plan-template-kit/references/critical-rules-template.md（:21，34.7 恰 1 条+「全自动生成合约」verified）；
#   同时核心 SKILL.md C22 行随 S33 瘦身删除，「34.7 全自动生成」后继权威面=plan-template-kit SKILL.md
#   「**全自动生成合约（34.7）**」段（:25，verified）｜
# 修法（只改断言 target，断言语义零改动——守护面=34.7 条款层+SKILL 消费层在位）。
# [2026-12-10 task-skillfix-p0-20261210 S92 切分回归修复] What: case-4/case-9 原只扫单文件，S92 切分后
#   Rule 16/34.7 全文逐字迁至 critical-rules-template-part01.md，stub 仅剩索引 → 2 条静态守护假红。
#   修法（只改夹具准备，断言关键词/阈值零改动）: 拼接 stub + part01..03 为临时只读视图，恢复单文件全文扫描面；
#   清理并入下方 cleanup()（本脚本已有 EXIT trap，不重复注册）。
CRIT_T="$(mktemp /tmp/tsense-crit-template.XXXXXX)"
cat "$SKILL_ROOT/../plan-template-kit/references/critical-rules-template"*.md > "$CRIT_T"
TPL_SKILL="$SKILL_ROOT/../plan-template-kit/SKILL.md"
ADVISOR_SKILL="$SKILL_ROOT/../plan-template-advisor/SKILL.md"
SKILL="$SKILL_ROOT/SKILL.md"
INIT="$SCRIPT_DIR/init-session.sh"
CHECK="$SCRIPT_DIR/check-complete.sh"
TSV="$SCRIPT_DIR/selftest-registry.tsv"
SELF_NAME="$(basename "${BASH_SOURCE[0]}")"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'case-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'case-%s FAIL %s\n' "$1" "$2"; }

T_DIRS=""
cleanup() { [ -n "$T_DIRS" ] && rm -rf $T_DIRS; rm -f "$CRIT_T"; }
trap cleanup EXIT

# 行为级公共: init-session 需在 plans/<task-id>/ 目录运行（CWD 守卫）;
# 清掉 env 类型兜底防干扰
# [task-perf-default-mini 2026-11-24] What: helper 加 TASK_AUTO_TIER=0 逃生门；
# Why: 缺省 mini 会让 AUTO_TIER_FIRED=1 前置分支吞掉 general/unknown/bugfix 模板选择，
#       使 T1 模板感知正例/重跑幂等负例失效；隔离 tier 后保留 Rule 34.7 原测试意图。
run_init() { # $1=task-dir $2=type-arg(""=不传)
    local dir="$1" ttype="$2"
    ( cd "$dir/plans/demo" && TASK_TEMPLATE_TYPE= TASK_TEMPLATE_DEFAULT= TASK_AUTO_TIER=0 bash "$INIT" proj ${ttype:+"$ttype"} ) 2>&1
}

# case-7/8 CR-fix 负例: 第 3 位置参 tier 直传 (init-session.sh proj "" mini)。
# 注意: ttype 为空时须显式传空串占位, 否则 tier 会前移落入第 2 位置参 (template_type),
# 本 helper 与 run_init 的区别正在此。清掉 env tier/类型兜底防干扰
run_init_tier() { # $1=task-dir $2=type-arg(""=显式传空串占位) $3=tier-arg(""=不传)
    local dir="$1" ttype="$2" tier="$3"
    ( cd "$dir/plans/demo" && TASK_TEMPLATE_TYPE= TASK_TEMPLATE_DEFAULT= TASK_PLAN_TIER= TASK_AUTO_TIER= bash "$INIT" proj "${ttype:-}" ${tier:+"$tier"} ) 2>&1
}

# case-1 T1 general 空缺正例
T1D="$(mktemp -d /tmp/tsense-case1.XXXXXX)"; T_DIRS="$T_DIRS $T1D"
mkdir -p "$T1D/plans/demo"
out1="$(run_init "$T1D" "")"
if [ "$(grep -cF '[template-sense]' <<<"$out1")" -ge 1 ] \
   && [ "$(grep -cF '🔁 模板感知' "$T1D/plans/demo/task_plan.md")" -ge 1 ]; then
    ok 1 "general 空缺 → 输出含 [template-sense] 且 task_plan.md 含「🔁 模板感知」"
else
    bad 1 "general 空缺未触发 [template-sense]/区块: $(grep -F '[template-sense]' <<<"$out1" || true)"
fi

# case-2 T1 unknown 正例
T2D="$(mktemp -d /tmp/tsense-case2.XXXXXX)"; T_DIRS="$T_DIRS $T2D"
mkdir -p "$T2D/plans/demo"
out2="$(run_init "$T2D" "foobar")"
if [ "$(grep -cF '[template-sense]' <<<"$out2")" -ge 1 ] \
   && [ "$(grep -cF '🔁 模板感知' "$T2D/plans/demo/task_plan.md")" -ge 1 ]; then
    ok 2 "unknown 类型 foobar → 输出含 [template-sense] 且 task_plan.md 含「🔁 模板感知」"
else
    bad 2 "unknown 类型未触发 [template-sense]/区块: $(grep -F '[template-sense]' <<<"$out2" || true)"
fi

# case-3 T1 known 负例
T3D="$(mktemp -d /tmp/tsense-case3.XXXXXX)"; T_DIRS="$T_DIRS $T3D"
mkdir -p "$T3D/plans/demo"
out3="$(run_init "$T3D" "bugfix")"
n3="$(grep -cF '[template-sense]' <<<"$out3" || true)"
m3="$(grep -cF '🔁 模板感知' "$T3D/plans/demo/task_plan.md" 2>/dev/null || true)"
if [ "$n3" = 0 ] && [ "$m3" = 0 ]; then
    ok 3 "known 类型 bugfix → [template-sense] 计 0（输出与产物区块均零触发）"
else
    bad 3 "known 类型 bugfix 误触发: out=[template-sense] 计 $n3, 区块计 $m3"
fi

# case-4 条款锚（T2 静态守护）
# [2026-11-17 tplsys-upgrade 对齐] 34.7 合约由「全自动生成」改为「研究前置/审后落盘」；旧 silent 自动落盘语义禁止回归。
r347="$(grep -c '^34\.7 ' "$CRIT_T" 2>/dev/null || echo 0)"
old_silent="全自动不 AskUserQuestion，silent 合法"
if [ "$r347" = 1 ] \
   && grep '^34\.7 ' "$CRIT_T" | grep -q '研究前置/审后落盘' \
   && grep -q '研究前置/审后落盘合约（34.7）' "$TPL_SKILL" \
   && ! grep -RFn "$old_silent" "$CRIT_T" "$TPL_SKILL" "$ADVISOR_SKILL" "$CHECK" >/dev/null 2>&1; then
    ok 4 "34.7 恰 1 条且含「研究前置/审后落盘」; kit SKILL 含合约锚; 4 文件无旧 silent 自动落盘语义"
else
    bad 4 "条款锚缺失/漂移: 34.7 条数=$r347, kit=$(grep '研究前置/审后落盘合约（34.7）' "$TPL_SKILL" | head -1), old_silent_hits=$(grep -RFn "$old_silent" "$CRIT_T" "$TPL_SKILL" "$ADVISOR_SKILL" "$CHECK" | wc -l | tr -d ' ')"
fi

# case-5 T3 check-complete warn 行为
make_fake_plan() { # $1=dir $2=0|1(含区块与否)
    local d="$1" with="$2"
    mkdir -p "$d"
    # 2026-10-15 task-v176 D3 连带修正: fixture header 二级→三级（check-complete D3 fail-closed 要求 ### Phase）;
    #   且 T3 warn 门只在全 Phase complete（python_rc=0 后段）才输出 → fixture 补 `- **Status:** complete`
    #   与 `[x]` 勾选行（原 pending/未勾选使 python 段 exit 1, [template-sense] warn 永不触达）
    printf '%s\n' "# demo fake plan" "" "### Phase 1: 执行" "- **Status:** complete" "- [x] V-1.1: 示例验收行（占位）" > "$d/task_plan.md"
    if [ "$with" = 1 ]; then
        cat >> "$d/task_plan.md" <<'EOF'

## 🔁 模板感知
- 触发信号: 任务类型空缺 → 落 general 兜底（非 16 类已知类型之一）
- 处置登记处: 沉淀理由 / 不沉淀理由（二选一必填）
EOF
    fi
    printf '%s\n' "# findings" "- fake 占位" "- fake 占位" > "$d/findings.md"
    printf '%s\n' "# progress" "- fake 占位" "- fake 占位" > "$d/progress.md"
}
T5A="$(mktemp -d /tmp/tsense-case5a.XXXXXX)"; T_DIRS="$T_DIRS $T5A"
T5B="$(mktemp -d /tmp/tsense-case5b.XXXXXX)"; T_DIRS="$T_DIRS $T5B"
make_fake_plan "$T5A" 1
make_fake_plan "$T5B" 0
out5a="$( (cd "$T5A" && bash "$CHECK" task_plan.md) 2>&1 )"
out5b="$( (cd "$T5B" && bash "$CHECK" task_plan.md) 2>&1 )"
if [ "$(grep -cF '[template-sense]' <<<"$out5a")" -ge 1 ] \
   && [ "$(grep -cF '[template-sense]' <<<"$out5b")" = 0 ]; then
    ok 5 "含区块且无登记 → [template-sense] warn; 无区块计划 → 零 [template-sense] 输出"
else
    bad 5 "T3 warn 行为漂移: 含区块输出计 $(grep -cF '[template-sense]' <<<"$out5a" || true), 无区块输出计 $(grep -cF '[template-sense]' <<<"$out5b" || true)"
fi

# case-6 registry 自检（本 S-unit 登记行: 脚本名 + dep_anchors）
if [ -f "$TSV" ] \
   && grep -F "$SELF_NAME" "$TSV" | grep -F 'init-session.sh;check-complete.sh;critical-rules-template.md;plan-template-kit/SKILL.md;plan-template-advisor/SKILL.md' >/dev/null; then
    ok 6 "selftest-registry.tsv 含本脚本登记行且 dep_anchors 覆盖 init/check-complete/critical-rules-template/kit/advisor"
else
    bad 6 "registry 缺本脚本行或 dep_anchors 漂移: $(grep -F "$SELF_NAME" "$TSV" | head -1)"
fi

# case-7 CR-fix 负例: mini 档 tier=mini + 空类型 → mini-lite 产物无感知区块、无 general 注释（P1-1 消除）
T7D="$(mktemp -d /tmp/tsense-case7.XXXXXX)"; T_DIRS="$T_DIRS $T7D"
mkdir -p "$T7D/plans/demo"
out7="$(run_init_tier "$T7D" "" "mini")"
p7="$(grep -cF 'mini-lite' "$T7D/plans/demo/task_plan.md" 2>/dev/null || true)"
s7="$(grep -cF '🔁 模板感知' "$T7D/plans/demo/task_plan.md" 2>/dev/null || true)"
g7="$(grep -cF 'template_type: general' "$T7D/plans/demo/task_plan.md" 2>/dev/null || true)"
n7="$(grep -cF '[template-sense]' <<<"$out7" || true)"
if [ "$p7" -ge 1 ] && [ "$s7" = 0 ] && [ "$g7" = 0 ] && [ "$n7" = 0 ]; then
    ok 7 "mini 档空类型 → mini-lite 产物带标记, 无感知区块、无 general 注释（CR P1-1 负例通过）"
else
    bad 7 "mini 档误触发/缺标记: mini-lite 计 $p7, 区块计 $s7, general 注释计 $g7, 输出 [template-sense] 计 $n7"
fi

# case-8 CR-fix 负例: 先 bugfix 再空类型重跑 → 产物标记仍 bugfix 且无感知区块（P1-2 消除, 幂等/来源双守卫）
T8D="$(mktemp -d /tmp/tsense-case8.XXXXXX)"; T_DIRS="$T_DIRS $T8D"
mkdir -p "$T8D/plans/demo"
out8a="$(run_init "$T8D" "bugfix")"
out8b="$(run_init "$T8D" "")"
b8="$(grep -cF 'template_type: bugfix' "$T8D/plans/demo/task_plan.md" 2>/dev/null || true)"
s8="$(grep -cF '🔁 模板感知' "$T8D/plans/demo/task_plan.md" 2>/dev/null || true)"
g8="$(grep -cF 'template_type: general' "$T8D/plans/demo/task_plan.md" 2>/dev/null || true)"
n8b="$(grep -cF '[template-sense]' <<<"$out8b" || true)"
if [ "$b8" -ge 1 ] && [ "$s8" = 0 ] && [ "$g8" = 0 ] && [ "$n8b" = 0 ]; then
    ok 8 "bugfix 后空类型重跑 → 产物标记仍 bugfix 且无感知区块（CR P1-2 负例通过）"
else
    bad 8 "重跑误追加: bugfix 标记计 $b8, 区块计 $s8, general 注释计 $g8, 二次输出 [template-sense] 计 $n8b"
fi

# case-9 静态守护: Rule16 35/46 验收句保留 + 34.1 三层 + 研究前置/用户明确审核授权
# [2026-12-08 task-kit-align-spec2] 原断言 35/39；kit D1 把 MD 分母改为实态 46（含 11 例外），断言随文档口径级联，否则全量回归新增 1 FAIL。
r16_anchor='白名单模板标配（38.3 豁免类不计入）,验收'
if grep -qF "$r16_anchor" "$CRIT_T" \
   && grep -qF '35/46' "$CRIT_T" \
   && grep -qE '项目级.*用户级.*内置|项目级 → 用户级 → 内置' "$CRIT_T" \
   && grep -q '研究前置' "$CRIT_T" && grep -q '研究前置' "$TPL_SKILL" && grep -q '研究前置' "$ADVISOR_SKILL" \
   && grep -q '用户明确审核授权' "$CRIT_T" && grep -q '用户明确审核授权' "$TPL_SKILL" && grep -q '用户明确审核授权' "$ADVISOR_SKILL"; then
    ok 9 "Rule16 35/46 验收句保留; 34.1 三层; 研究前置/用户明确审核授权覆盖 kit/advisor/critical-rules-template"
else
    bad 9 "静态守护缺失: r16=$(grep -cF "$r16_anchor" "$CRIT_T" || true) 35/46=$(grep -cF '35/46' "$CRIT_T" || true) 三层=$(grep -cE '项目级.*用户级.*内置|项目级 → 用户级 → 内置' "$CRIT_T" | wc -l | tr -d ' ')"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
