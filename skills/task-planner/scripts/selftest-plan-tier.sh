#!/usr/bin/env bash
# selftest-plan-tier.sh — task-v086 P3-S4: Rule 38 任务难度分级与轻量档静态+行为守护
# [task-v171 2026-10-12 锚修复] Rule 38 随模板域收编入 plan-template-kit：条款断言（PT-01..06）target=CRIT_T
#   （../plan-template-kit/references/critical-rules-template.md）；SKILL 联动 target=核心 SKILL.md frontmatter 全集索引
#   （PT-08）+ plan-template-kit SKILL.md（PT-09/10）。守护面语义零改动，详见锚定义处注释。
# 守护（条款+键+SKILL 联动+模板契约+init 分流+4 锚点豁免行为）:
#   PT-01 critical-rules-template.md 含 Rule 38 头（### 38 任务难度分级与轻量档）
#   PT-02 含 38.1 判定锚（机器可测 + MISMATCH）
#   PT-03 含 38.2 档位矩阵锚（mini-lite-type + standard 13 variant + full general）
#   PT-04 含 38.3 轻量模板契约锚（区块白名单）
#   PT-05 含 38.4 门控豁免清单锚（锚表 5 点 + 非 mini 零影响铁律）
#   PT-06 含 38.5 机制锚（plan_tier_enforce + selftest-plan-tier）
#   PT-07 config.json 含 plan_tier_enforce 键（默认 warn, enum 三档）
#   PT-08 SKILL.md frontmatter 索引含「1-4[56]」（task-v088 级联 1-38→1-39；[task-v117 口径扩展] 字面锚 1-39→1-45，frontmatter 全集具名演进，语义等价；[task-v118 口径扩展] 字面锚 1-45→宽容 1-4[56]（frontmatter 全集具名演进 1-46，语义等价，同 v117 WF-10/PT-08 先例）；[2026-12-05 task-research-first-20261205 纪元演进] 窗口 1-(8x|9x|10x|11x|12x)→1-(8x|9x|10x-13x)（Rule 130 落地纪元 130））
#   PT-09 SKILL.md 含 C26 检查项（Rule 38 档位判定）
#   PT-10 SKILL.md Critical Rules 列表含 Rule 38 摘要行
#   PT-11 templates/variant/mini-lite-type.md 存在 ∧ ≤90 行 ∧ frontmatter 含 plan_tier: mini（2026-12-05 task-research-first-20261205：80→90，Rule 130.1 调研两块轻量区块加入 mini 白名单，行数基线 84）
#   PT-12 mini-lite-type.md 无六仪式区块（FMEA 预演/必要知识储备/委派统计/Batch Report/Chain 区块/Drift Log）
#   PT-13 init-session.sh 含 PLAN_TIER 分流锚（TASK_PLAN_TIER env + mini-lite 复制源）
#   PT-14 既有 13 variant + general 各含「plan_tier: standard」标记（S2 落点，≥14 处）
#   PT-15 行为: init 缺省场景 task_plan.md 复制 general 源（产物无 plan_tier: mini 标记）
#   PT-16 行为: TASK_PLAN_TIER=mini 场景复制 mini-lite（产物含 plan_tier: mini）
#   PT-17 行为: mini+variant(bugfix) 场景 variant 定制优先+打忽略提示
#   PT-18 行为: mini 样例计划 attest → 含 MINI-TIER SKIP 且 rc=0（锚1 FMEA 豁免）
#   PT-19 行为: mini 样例计划 check-complete → 含 VC-GATE PASSED（VC=2 降档放行）
#   PT-20 行为: mismatch mini 计划（Goal 缺 ≤15min ∧ 范围表>4 行）warn 档 → 含 MISMATCH 且 rc=0
#   PT-21 行为: 同 mismatch 计划 TASK_PLANNER_PLAN_TIER_ENFORCE=enforce → rc=1（阻断锁定）
#   PT-22 行为: standard 样例（无 plan_tier 声明）check-plan-dispatch rc=0 且输出无 plan-tier 字样
#   PT-23 S6: --list 输出含内置 ≥14 variant(含 mini-lite) + project 项 + [default] 标记行, 不创建文件
#   PT-24 S6: 项目 plan-templates/default 文件生效(未显式 type → 复制项目 my-custom + frontmatter 插入)
#   PT-25 S6: env TASK_TEMPLATE_DEFAULT 生效(无项目 default 文件时)
#   PT-26 S6: 全缺省(无项目目录/无 default/env) 零影响: 产物=general 首行, 无 S6 路由/插入行
#   PT-27 S6: 自造模板(无 template_type 行)显式指定 type 时复制后头部插入 frontmatter 行
#   PT-28 S7: mini 样例在 plan_tier enforce 档(plan_tier 消费链 attest 锁定+check-complete 终验)通过
#   PT-29 行为: init auto-tier 四条件 env 提交(TASK_AUTO_TIER=1) → mini 产物含 auto_tier: mini 标记(Rule 38.6, task-v091 S23)
#   PT-30 行为: 显式 TASK_PLAN_TIER=mini(无 TASK_AUTO_TIER) → 产物无 auto_tier 标记(显式不打标, 显式优先)
#   PT-31 行为: auto_tier=mini ∧ 执行范围表数据行>2 → check-complete AUTO-TIER WARNING 点名 rc=0(warn 档不阻断)
#   PT-32 行为: auto_tier=mini ∧ 体量合规 → AUTO-TIER REVIEW PASSED 无 WARNING(复核两态闭环, S23)
# 32 断言全 PASS exit 0; 任一 FAIL exit 1。行为级样例在 /tmp/selftest-plan-tier-* 目录, 用完即清理。
# [task-v086 S7-3] PT-18~21 mini 样例构造改为真实 mini-lite 模板 cp 基座(注释单形态 plan_tier 标记, 与真实 init 产物一致), 仅最小改写占位。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CRIT="$(bash "$(cd "$(dirname "$0")" && pwd)/rules-lookup.sh" path critical-rules)"
# [task-v171 模板域收编 2026-10-12 锚修复] 现象: PT-01..06/08/09/10 FAIL（grep 目标核心 critical-rules.md/SKILL.md 已无 Rule 38 文本）｜
# 根因: Rule 38（任务难度分级与轻量档）随模板域收编入 plan-template-kit（S25），全文已逐字迁至
#   skills/plan-template-kit/references/critical-rules-template.md；核心 SKILL.md 瘦身（S33）删除 C26 合规行、
#   frontmatter「Critical Rules 全集 1-4x/1-5x」旧索引与 Critical Rules 列表 Rule 38 摘要行（Rule 82）｜
# 修法（只改断言 target，断言语义零改动——守护面=Rule 38 条款层+SKILL 消费层在位）:
#   PT-01..06 条款断言改指 CRIT_T（逐字文本 verified: critical-rules-template.md:35-44）；
#   PT-08 改指核心 SKILL.md frontmatter「Critical Rules 核心域——Rules 1-80 全集索引」（原 1-4x 纪元锚后继面）；
#   PT-09 改指 plan-template-kit SKILL.md 调用条件段「（Rule 38）」（原 C26 合规检查行后继面）；
#   PT-10 改指 plan-template-kit SKILL.md 卫星路由段「Rule 38 任务难度分级与轻量档」（原核心摘要行后继面）。
# [2026-12-10 task-skillfix-p0-20261210 S92 切分回归] 现象: PT-01..06 全 FAIL（原 target 只剩索引 stub，Rule 38 全文已逐字迁至 part02）｜
# 根因: S92 单文件体积硬门将 critical-rules-template.md 拆为索引 stub + part01/02/03，原路径 grep 命不到规则正文｜
# 修法: 断言目标改为「stub + 3 分卷」逐字拼接的临时快照（零内容改写、断言条件不变），随既有 EXIT trap 清理；
#   真实规则文件零改动。无 fixture cp 覆盖链，拼接发生在脚本初始化期，不受后续 /tmp 夹具操作影响。
CRIT_RULE_DIR="$SKILL_ROOT/../plan-template-kit/references"
CRIT_T="$(mktemp /tmp/selftest-plan-tier-crit.XXXXXX)"
cat "$CRIT_RULE_DIR/critical-rules-template.md" \
    "$CRIT_RULE_DIR/critical-rules-template-part01.md" \
    "$CRIT_RULE_DIR/critical-rules-template-part02.md" \
    "$CRIT_RULE_DIR/critical-rules-template-part03.md" > "$CRIT_T"
TPL_SKILL="$SKILL_ROOT/../plan-template-kit/SKILL.md"
SKILLMD="$SKILL_ROOT/SKILL.md"
CONFIG="$SKILL_ROOT/config.json"
MINI_TPL="$SKILL_ROOT/templates/variant/mini-lite-type.md"
INIT="$SKILL_ROOT/scripts/init-session.sh"
ATTEST="$SKILL_ROOT/scripts/attest-plan.sh"
CC="$SKILL_ROOT/scripts/check-complete.sh"
CPD="$SKILL_ROOT/scripts/check-plan-dispatch.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'PT-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'PT-%s FAIL %s\n' "$1" "$2"; }

# PT-01
if grep -q '^### 38 ' "$CRIT_T" && grep '^### 38 ' "$CRIT_T" | grep -q '任务难度分级与轻量档'; then ok 01 "Rule 38 头"; else bad 01 "Rule 38 头缺失"; fi
# PT-02
if grep '^38\.1 ' "$CRIT_T" | grep -q '机器可测' && grep '^38\.1 ' "$CRIT_T" | grep -q 'MISMATCH'; then ok 02 "38.1 判定锚"; else bad 02 "38.1 判定锚缺失"; fi
# PT-03
if grep '^38\.2 ' "$CRIT_T" | grep -q 'mini-lite-type' && grep '^38\.2 ' "$CRIT_T" | grep -q 'standard' && grep '^38\.2 ' "$CRIT_T" | grep -q 'full'; then ok 03 "38.2 档位矩阵锚"; else bad 03 "38.2 档位矩阵锚缺失"; fi
# PT-04
if grep '^38\.3 ' "$CRIT_T" | grep -q '区块白名单'; then ok 04 "38.3 轻量模板契约锚"; else bad 04 "38.3 区块白名单锚缺失"; fi
# PT-05
if grep '^38\.4 ' "$CRIT_T" | grep -q '零影响铁律' && grep '^38\.4 ' "$CRIT_T" | grep -q 'VC 最低要求 5→2'; then ok 05 "38.4 豁免清单锚（铁律+VC 降档）"; else bad 05 "38.4 豁免清单锚缺失"; fi
# PT-06
if grep '^38\.5 ' "$CRIT_T" | grep -q 'plan_tier_enforce' && grep '^38\.5 ' "$CRIT_T" | grep -q 'selftest-plan-tier'; then ok 06 "38.5 机制锚（开关键+守护）"; else bad 06 "38.5 机制锚缺失"; fi
# PT-07
if jq -e '.properties.plan_tier_enforce | .default=="warn" and ((.enum|sort)|. == ["enforce","off","warn"])' "$CONFIG" >/dev/null 2>&1; then
  ok 07 "config.json plan_tier_enforce（warn 默认+三档）"
else
  bad 07 "config.json plan_tier_enforce 缺失/默认非 warn/enum 非三档"
fi
# PT-08
# PT-08 [task-v118 口径扩展] 字面锚 1-45→宽容 1-4[56]（frontmatter 全集具名演进 1-46，语义等价，同 v117 WF-10/PT-08 先例；
# 守护 frontmatter 索引面存在性，断言语义不变。修改时间 2026-10-03，原行为=固定字面 grep -q 'Critical Rules 全集 1-45'）
# [task-v121 预扩] 1-4[56]→1-4[5-9]（消除 Rule 47-49 级联，2026-10-03）
# [task-v127 口径演进] 1-4[5-9]→1-4[5-9]|1-50（Rule 50 落体 SKILL.md 现值「全集 1-50」，只扩匹配窗，断言语义=「全集行存在且覆盖至 1-4x 段」不反转，2026-10-04）；[S12 合流重锚] 1-50→1-5[0-9]（v129 并入全集 1-51，匹配窗再扩一档，语义不反转）
# [task-v171 2026-10-12 锚修复] PT-08 原行为=核心 SKILL.md frontmatter grep「Critical Rules 全集 1-4[5-9]|1-5[0-9]」；
# S33 重写后 frontmatter 索引演进为「Critical Rules 核心域——Rules 1-80 全集索引（核心在位 1,2,3,5,19,20,26,51,62,66,80 + Rule 82…）」，
# 全集覆盖语义由 1-80 全集索引承载（核心 12 条全文+66 条卫星归属路由表）。守护语义不变（frontmatter 全集索引存在且覆盖核心域在位）。
# [2026-11-04 task-crossprojauth-20261104 R2/R3: 纪元 1-101 四位顶字面, 顶锚放宽 10[0-9] 窗口 [2026-11-04 task-crossprojauth-20261104-R8: 11x 预放宽] frontmatter 全集锚 Rules 1-[89][0-9]→Rules 1-([89][0-9]|10[0-9]|11[0-9])
# [task-skill-step-baseline-20261129] 纪元/键数级联：追加 12x 窗口覆盖 Rules 1-121
# [2026-12-07 task-satellite-migration-20261207] 现象: 核心规则迁卫星后 SKILL.md frontmatter「Critical Rules 核心域
#   Rules 1-12x 全集索引」行随规则正文一起退役，PT-08 恒 FAIL｜根因: 全集索引载体改为「卫星激活目录」｜
#   修法: 改锚卫星激活目录行数 ≥13（全集覆盖新载体；每条 satellite 一行=全集声明等价物），
#   并保留 plan-template-kit 行在位（Rule 38 难度分级归属卫星，PT-09/10 消费面），语义不降。
_pt_catalog="$(grep -cE '^\| [a-z][a-z-]+ \|' "$SKILLMD" || true)"
if [ "$_pt_catalog" -ge 13 ] && grep -qE '^\| plan-template-kit \|' "$SKILLMD"; then ok 08 "SKILL.md 卫星激活目录 $_pt_catalog 行 ≥13 ∧ plan-template-kit 行在位（全集索引新载体）"; else bad 08 "SKILL.md 卫星激活目录行=$_pt_catalog（应 ≥13）或缺 plan-template-kit 行"; fi
# PT-09
# [task-v171 2026-10-12 锚修复] 原行为=核心 SKILL.md grep「| C26 |」合规检查行含 Rule 38；C 清单随 S33 瘦身删除，
# 后继权威面=plan-template-kit SKILL.md 调用条件段「轻量档 mini 判定与门控豁免（Rule 38）」。语义不变（SKILL 层 Rule 38 消费提示在位）。
if grep -q '（Rule 38）' "$TPL_SKILL"; then ok 09 "plan-template-kit SKILL.md（Rule 38）调用条件"; else bad 09 "plan-template-kit SKILL.md 缺（Rule 38）调用条件"; fi
# PT-10
# [task-v171 2026-10-12 锚修复] 原行为=核心 SKILL.md「## Critical Rules」列表 grep Rule 38 摘要行；非核心域规则已不在核心列表（Rule 82），
# 后继权威面=plan-template-kit SKILL.md 卫星路由段「Rule 38 任务难度分级与轻量档」摘要。语义不变（Rule 38 摘要行在归属域 SKILL 在位）。
if grep -q 'Rule 38 任务难度分级与轻量档' "$TPL_SKILL"; then ok 10 "plan-template-kit SKILL.md 卫星路由段 Rule 38 摘要"; else bad 10 "plan-template-kit SKILL.md 卫星路由段缺 Rule 38 摘要"; fi
# PT-11
if [ -f "$MINI_TPL" ]; then
  mlines="$(wc -l < "$MINI_TPL")"
  if [ "$mlines" -le 90 ] && grep -q 'plan_tier: mini' "$MINI_TPL"; then ok 11 "mini-lite 模板契约（$mlines 行 ≤80 + plan_tier: mini 标记）"; else bad 11 "mini-lite 模板契约不满足（行数=$mlines / 标记=$(grep -c 'plan_tier: mini' "$MINI_TPL" || true)）"; fi
else
  bad 11 "mini-lite-type.md 不存在"
fi
# PT-12
forbidden=0
for kw in 'FMEA 预演' '必要知识储备' '委派统计' 'Batch Report' 'Chain 区块' 'Drift Log'; do
  grep -q "$kw" "$MINI_TPL" && forbidden=1
done
if [ "$forbidden" -eq 0 ]; then ok 12 "mini-lite 无六仪式区块"; else bad 12 "mini-lite 含禁仪式区块（38.3 违约）"; fi
# PT-13
if grep -q 'TASK_PLAN_TIER' "$INIT" && grep -q 'variant/mini-lite-type.md' "$INIT" && grep -q 'tier=mini 忽略' "$INIT"; then ok 13 "init-session.sh tier 分流锚（env+复制源+variant 忽略提示）"; else bad 13 "init-session.sh 缺 tier 分流锚"; fi
# PT-14
std_marks="$(cat "$SKILL_ROOT"/templates/variant/*.md "$SKILL_ROOT/templates/task_plan.md" 2>/dev/null | grep -c 'plan_tier: standard')"
if [ "${std_marks:-0}" -ge 14 ]; then ok 14 "13 variant + general 含 plan_tier: standard 标记（实测 ${std_marks} 处）"; else bad 14 "standard 标记仅 ${std_marks:-0} 处（需 ≥14）"; fi

# ── 行为级（样例构造: /tmp/selftest-plan-tier-* 用后清理）──
# [2026-11-26 task-spec-consumption-chain S23/S24] What: 夹具补规范基线契约实物（9 列基线表 1 条 SPEC +
#   来源锚真实文件 sha256 前 12 位 + .spec-scan.json 零 must 收据 + plan-state.json spec_baseline 同构 +
#   verification.md 核验表 PASS 行 + 正文 VC 点名），满足 attest/check-complete 新门（SPEC-2 断言语义零弱化）。
# Why: 新不变量=规范基线全档位必填（l0-lite 除外）；PT-18/19/28/31/32 原夹具停留旧口径被 spec-gate 拦，
#   唯一合法修法=升级夹具计划到新契约，禁改门脚本。纯 bash/grep/sed/sha256sum，只写夹具目录、零 git 触碰。
spec_fixture_scaffold() {
    local dir="$1" units="${2:-}"
    local src="$dir/spec-source.md" sha abs
    printf '%s\n' '# spec fixture source' 'alpha constraint line.' 'beta constraint line.' > "$src"
    sha="$(sha256sum "$src" | awk '{print substr($1,1,12)}')"
    abs="$(cd "$dir" && pwd)"
    {
        printf '\n## 🔒 规范基线（Spec-Baseline）\n\n'
        printf '| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |\n'
        printf '|---|---|---|---|---|---|---|---|---|\n'
        printf '| SPEC-1 | selftest 夹具约束 | %s/spec-source.md:2 | grep -c alpha %s/spec-source.md = 1 | %s | check | grep -c alpha %s/spec-source.md | %s | 待终验 |\n' \
            "$abs" "$abs" "$sha" "$abs" "${units:-*}"
        printf '\n## ✅ 规范消费点（selftest 夹具）\nSPEC-1 在本节由 VC-1 判据点名（Rule 84.15 / C9）\n'
    } >> "$dir/task_plan.md"
    # 扫描收据：无 must 候选 → candidates 空 + must=0（check-spec-baseline C2 落点）
    printf '{"at":"2026-11-26T00:00:00Z","project_root":"%s","must":0,"ref":"selftest-fixture","candidates":[]}\n' "$abs" > "$dir/.spec-scan.json"
    # [2026-11-28 FIX-2 B模式] SOFT_ONLY fail-closed 夹具补最小业务数据:
    #   requirements/goals/vcs/phases 各≥1, 避免空壳拒锁; 断言语义/门文案不变。
    cat > "$dir/plan-state.json" <<EOF
{
  "schema_version": 1,
  "task_id": "selftest-spec-fixture",
  "plan_tier": "mini",
  "execution_lane": "L0-T",
  "created_at": "2026-11-26T00:00:00Z",
  "updated_at": "2026-11-26T00:00:00Z",
  "requirements": [{"id":"R1","text":"fixture req","type":"手段","vc":["VC-1","VC-2"],"tags":[]}],
  "goals": [{"id":"G1","text":"fixture goal","tags":[],"evidence":""}],
  "vcs": [
    {"id":"VC-1","criterion":"fixture vc","command":"grep -qF alpha $abs/spec-source.md","status":"pending","evidence":"","tags":[]},
    {"id":"VC-2","criterion":"fixture regression","command":"test -f $abs/spec-source.md","status":"pending","evidence":"","tags":[]}
  ],
  "phases": [{"id":"P1","status":"complete","s_units":[],"v_checks":["VC-1","VC-2"],"tags":[],"name":"实施","started":"2026-11-28T00:00:00Z"}],
  "findings": [{"id":"F1","text":"fixture finding","source":"selftest","tags":[]}],
  "audits": [],
  "delegations": [],
  "tags": [],
  "template_type": "mini-lite",
  "output_examples": [
    {
      "id": "EX-1",
      "deliverable": "task_plan.md",
      "example": "{\"id\":1,\"name\":\"alpha\"}",
      "template": "{\"id\":<INT>,\"name\":<STRING>}",
      "format": "JSON",
      "vc_refs": ["VC-1"],
      "tags": ["selftest"]
    }
  ],
  "spec_baseline": [
    {
      "id": "SPEC-1",
      "verbatim": "selftest 夹具约束",
      "anchor": "$abs/spec-source.md:2",
      "rule": "grep -c alpha $abs/spec-source.md = 1",
      "sha": "$sha",
      "kind": "check",
      "check": "grep -c alpha $abs/spec-source.md",
      "applies": "${units:-*}",
      "src": ""
    }
  ]
}
EOF
    cat > "$dir/verification.md" <<EOF
# Verification: selftest fixture

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-1 | grep -c alpha $abs/spec-source.md = 1 | grep -c alpha | 1 hit (实测) | spec-source.md:2 | PASS |

## 全量终验
Total: 32 PASS=32 FAIL=0
EOF
}
T="$(mktemp -d /tmp/selftest-plan-tier.XXXXXX)"
# [2026-11-26 S23/S24] 夹具生命周期：EXIT 统一清理 T/T6（原脚本无 trap，历史遗留 /tmp 夹具残留）
trap 'rm -rf "$T" "${T6:-}"; rm -f "$CRIT_T"' EXIT
# [2026-11-26 S23/S24] plan-state.json 落夹具后 check-complete 的 git-baseline 门会触发（夹具在 /tmp 无基线证据）；
#   off 档仅作用于本 selftest 进程（同 selftest-git-baseline.sh 既有先例），断言本体与门脚本零改动。
export TASK_PLANNER_GIT_BASELINE_ENFORCE=off
rm -rf "$T"; mkdir -p "$T/dflt/plans/p1" "$T/mini/plans/p2" "$T/var/plans/p3" "$T/planmini" "$T/planbad" "$T/planstd"

# [task-perf-default-mini 2026-11-24] PT-15 契约同步（Why: 缺省档由 general 改为 mini，原断言「无 mini 标记」直接失效；
# What: 改为断言缺省产物=mini-lite 源 + plan_tier/auto_tier 双标记，测试意图「缺省复制源正确」不放松）。
(cd "$T/dflt/plans/p1" && bash "$INIT" p1 >/dev/null 2>&1)
if [ -f "$T/dflt/plans/p1/task_plan.md" ] && grep -q 'plan_tier: mini' "$T/dflt/plans/p1/task_plan.md" \
   && grep -q 'auto_tier: mini' "$T/dflt/plans/p1/task_plan.md" \
   && grep -q 'template_type: mini-lite' "$T/dflt/plans/p1/task_plan.md"; then
  ok 15 "init 缺省场景=mini 源（缺省 mini + auto_tier 双标记, task-perf-default-mini）"
else
  bad 15 "init 缺省场景复制源异常（非 mini-lite 或缺 mini 标记）"
fi

# PT-16 init TASK_PLAN_TIER=mini
(cd "$T/mini/plans/p2" && TASK_PLAN_TIER=mini bash "$INIT" p2 >/dev/null 2>&1)
if [ -f "$T/mini/plans/p2/task_plan.md" ] && grep -q 'plan_tier: mini' "$T/mini/plans/p2/task_plan.md"; then ok 16 "init TASK_PLAN_TIER=mini 复制 mini-lite"; else bad 16 "init mini 场景未复制 mini-lite"; fi

# PT-17 init mini+variant(bugfix) 定制优先
(cd "$T/var/plans/p3" && TASK_PLAN_TIER=mini bash "$INIT" p3 bugfix > "$T/var/out.log" 2>&1)
if grep -q 'template_type: bugfix' "$T/var/plans/p3/task_plan.md" 2>/dev/null && grep -q 'tier=mini 忽略' "$T/var/out.log"; then ok 17 "mini+variant 定制优先+忽略提示"; else bad 17 "mini+variant 场景异常（variant 定制优先失守）"; fi

# mini 样例计划（task-v086 S7-3: 真实 mini-lite 模板 cp 基座, plan_tier 标记=注释单形态与真实 init 产物一致; 仅最小改写占位）
cp "$MINI_TPL" "$T/planmini/task_plan.md"
python3 - "$T/planmini/task_plan.md" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
repl = [
 ('# Task Plan: [轻量任务名]', '# Task Plan: [selftest mini 样例]'),
 ('[一句话: 目标 + 「预估 ≤15min」（Rule 38.1 机器条件，必写 Goal 行）]', '[一句话: 目标 + 预估 ≤15min]'),
 ('| [文件 1] | [禁改文件 / 禁改范围] |', '| a.md | b.md |'),
 ('- [1-3 条实施动作]', '- 动作 1'),
 ('- [Read 回填复核 + 回归验证（与实施同 Phase 闭环）]', '- Read 回填复核'),  # [task-v094 T-B2] 单 Phase 模板锚同步
 # [task-v094 T-B2] 单 Phase 模板 Executor 行已自带「白名单②⑥登记」理由, S7-3 裸主进程补理由 repl 移除
]
for a, b in repl:
    assert a in s, f'S7-3 基座锚缺失: {a!r}'
    s = s.replace(a, b)
s = s.replace('- **Status:** pending', '- **Status:** complete')
s = s.replace('（派发时填写；全程主进程填「无」） | | pending | | |', '（无派发: 全程主进程） | 无 | complete | 无 | 无 | 无 |')
open(p, 'w', encoding='utf-8').write(s)
print('planmini written')
PYEOF
# [2026-12-03 task-analysis-delegation-20261203] What: mini 夹具 findings 补 A1 委派标记（档位测试无分析单元，用 N/A+理由）。
# Why: A1 内置步骤落地后终验门要求 [analysis-delegation:PASS|N/A]，夹具缺标记会把合法档位测试误判 FAIL。
printf '%s\n' "# Findings（selftest fake）" "- F1: mini 样例构造" "- F2: FMEA 段缺失豁免验证" "- F3: VC=2 降档验证" "- [analysis-delegation:N/A] 本夹具为档位/路由测试，无分析委派单元" > "$T/planmini/findings.md"
printf '%s\n' "# Progress（selftest fake）" "- 2026-09-20 P1 实施 complete" "- 2026-09-20 P2 验收 complete" > "$T/planmini/progress.md"
# [2026-11-26 S23/S24] mini 夹具升级到规范基线新契约（PT-18/19/28 + planbad/planautobad/planautook 继承基座）
spec_fixture_scaffold "$T/planmini" ''
# [2026-12-02 task-tpi-p0-fixes] fail-closed: 有 plan-state 必须含 builtin_steps/S0；同时满足 lock 所需最小证据。
PYTHONPATH="$SCRIPT_DIR" python3 - "$T/planmini" "$SCRIPT_DIR" <<'PY2'
import json, sys
from pathlib import Path
plan = Path(sys.argv[1]); script_dir = sys.argv[2]
sys.path.insert(0, script_dir)
import planctl
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
planctl._inject_builtin_steps(doc)
# satisfy lock-mode builtin evidence minimally (fixture intent is tier gate, not builtin evidence)
for c in doc.get('template_checks', []):
    if isinstance(c, dict) and c.get('id') == 'S0':
        c['checked'] = True
iso = doc.setdefault('isolation', {})
iso['merge_back'] = 'EXEMPT:selftest-fixture'
doc.setdefault('decisions', []).append({'text':'[sp-activate:brainstorming] artifact=plans/fake/brainstorm.md','at':'2026-01-01T00:00:00+08:00'})
doc.setdefault('findings', []).append({'text':'[sp-os-receipt] brainstorming -> plans/fake/brainstorm.md\n[rootcause-followup:N/A] fixture','at':'2026-01-01T00:00:00+08:00'})
# final-mode builtin minimal evidence
doc['phases'] = [{"id":"P1","status":"complete","s_units":[],"v_checks":["VC-1"],"name":"fixture phase","started":"","tags":[]}]
doc.setdefault('actions', []).append({"phase":"P1","text":"开工前回顾：fixture","at":"2026-01-01T00:00:00+08:00"})
for v in doc.get('vcs', []):
    if isinstance(v, dict):
        v['status'] = 'pass'
for c in doc.get('template_checks', []):
    if isinstance(c, dict) and c.get('id') == 'B4':
        c['checked'] = True
(plan/'plan-state.json').write_text(json.dumps(doc, ensure_ascii=False, indent=2), encoding='utf-8')
(plan/'.git-baseline.json').write_text(json.dumps({'baseline_sha':'deadbeef','baseline_ref':'HEAD','checkpoints':[{'at':'2026-01-01T00:00:00+08:00','label':'P1'}],'last_diff':{'at':'2026-01-01T00:00:00+08:00','unresolved':'0'}}), encoding='utf-8')
(plan/'route-receipts.jsonl').write_text('{"ok":true}\n', encoding='utf-8')
(plan/'.spec-scan.json').write_text('{"must":0,"candidates":[]}', encoding='utf-8')
# [2026-12-03 task-analysis-delegation-20261203] What: auto 夹具 findings 同步补 A1 标记（clone 基座，PT-31/32 复用）。
# Why: 同 mini 夹具，A1 终验门消费 findings/progress 文本；缺标记使 AUTO-TIER 合法态误判 FAIL。
(plan/'findings.md').write_text('# findings\n[sp-os-receipt] brainstorming -> plans/fake/brainstorm.md\n[rootcause-followup:N/A] fixture\n[analysis-delegation:N/A] 本夹具为档位/路由测试，无分析委派单元\n', encoding='utf-8')
(plan/'progress.md').write_text('# progress\n[recheck] fixture\n[recall-final:PASS] fixture\n[align-final:PASS] fixture\n[cleanup-final:PASS] fixture\n', encoding='utf-8')
(plan/'.spec-final.json').write_text(json.dumps({'status':'PASS','spec':1,'pass':1}), encoding='utf-8')
(plan.parent/'INDEX.md').write_text('planmini\nplanbad\nplanautobad\nplanautook\nplanstd\n', encoding='utf-8')
PY2

# PT-18 锚1 FMEA 豁免
out="$(bash "$ATTEST" "$T/planmini/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q 'MINI-TIER SKIP'; then ok 18 "锚1: mini attest FMEA MINI-TIER SKIP + 锁定 rc=0"; else bad 18 "锚1: mini attest rc=$rc 缺 MINI-TIER SKIP"; fi

# PT-19 锚2 VC-GATE 降档
out="$(bash "$CC" "$T/planmini/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q 'VC-GATE PASSED'; then ok 19 "锚2: mini check-complete VC=2 降档 PASSED rc=0"; else bad 19 "锚2: mini check-complete rc=$rc 未放行"; fi

# mismatch 样例（Goal 无 ≤15min + 「执行范围限制」段数据行 4>2: 段内表格行=表头 2+数据 4=6 >4）
python3 - "$T/planmini/task_plan.md" "$T/planbad/task_plan.md" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding='utf-8').read()
src = src.replace('预估 ≤15min', '预估（未写时长）')
anchor = '| a.md | b.md |\n'
extra = ''.join(f'| r{i} | x |\n' for i in range(1, 5))
src = src.replace(anchor, anchor + extra, 1)
open(sys.argv[2], 'w', encoding='utf-8').write(src)
print('planbad written')
PYEOF
cp "$T/planmini/findings.md" "$T/planmini/progress.md" "$T/planbad/"
# 支腿自检: 段内表格行须 >4（否则「执行范围表数据行>2」支腿未钉住, S3 遗留 ① 未消除）
_scope_rows="$(awk '/^## .*执行范围限制/{f=1;next} /^## /{f=0} f' "$T/planbad/task_plan.md" | grep -c '^|' || true)"
if [ "${_scope_rows:-0}" -gt 4 ]; then :; else echo "PT-WARN: planbad 范围段表格行=${_scope_rows}（未 >4）, S3 遗留支腿未钉住"; fi

# PT-20 MISMATCH warn 档
out="$(bash "$CPD" "$T/planbad/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q '^\[plan-tier\] MISMATCH'; then ok 20 "锚4: MISMATCH warn 档提示 rc=0"; else bad 20 "锚4: MISMATCH warn 档 rc=$rc 输出异常"; fi
# PT-21 MISMATCH enforce 档
out="$(TASK_PLANNER_PLAN_TIER_ENFORCE=enforce bash "$CPD" "$T/planbad/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 1 ] && printf '%s\n' "$out" | grep -q '^\[plan-tier\] MISMATCH'; then ok 21 "锚4: MISMATCH enforce 档阻断 rc=1"; else bad 21 "锚4: MISMATCH enforce 档 rc=$rc（应=1）"; fi

# standard 样例（无 plan_tier 声明, VC=5, 派发型+S-unit 表）
cat > "$T/planstd/task_plan.md" <<'EOF'
<!-- template_type: rule-enhancement -->
| 字段 | 值 |
|------|-----|
| template_type | rule-enhancement |

# Task Plan: [selftest standard 样例]

## Goal
[一句话目标]

## ✅ Verification Contract

| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | A | Read | x |
| VC-2 | B | 命令 | y |
| VC-3 | C | 测试 | z |
| VC-4 | D | Read | w |
| VC-5 | E | 实测 | v |

## Phases

### Phase 1: 实施
- **Status:** complete
- **Executor:** executor（sonnet-1）

| ID | 目标(≤1 句) | 执行体 | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 状态 |
|----|------------|--------|-------------|---------|------|------|
| S1 | 动作 | 继承 | task_plan.md（摘要） | 通过 | 10min | pending |

### Phase 2: 验收
- **Status:** complete
- **Executor:** executor（sonnet-1）

| ID | 目标(≤1 句) | 执行体 | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 状态 |
|----|------------|--------|-------------|---------|------|------|
| S1 | 验证 | 继承 | task_plan.md（摘要） | 通过 | 10min | pending |
EOF

# PT-22 非 mini 回归
out="$(bash "$CPD" "$T/planstd/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && ! printf '%s\n' "$out" | grep -q 'plan-tier'; then ok 22 "非 mini 回归: standard rc=0 且无 plan-tier 输出"; else bad 22 "非 mini 回归异常 rc=$rc"; fi

# PT-28 (task-v086 S7-3) mini 样例在 plan_tier enforce 档经 plan_tier 消费链通过:
# attest 锁定(template_gate enforce 档, S7-1 注释形态提取修复后 mini 主路径可过) + check-complete 终验
out_a="$(TASK_PLANNER_TEMPLATE_GATE_ENFORCE=enforce bash "$ATTEST" "$T/planmini/task_plan.md" 2>&1)"; rc_a=$?
out_c="$(TASK_PLANNER_PLAN_TIER_ENFORCE=enforce bash "$CC" "$T/planmini/task_plan.md" 2>&1)"; rc_c=$?
if [ "$rc_a" -eq 0 ] && printf '%s\n' "$out_a" | grep -q 'MINI-TIER SKIP' \
   && [ "$rc_c" -eq 0 ] && printf '%s\n' "$out_c" | grep -q 'VC-GATE PASSED'; then
  ok 28 "mini 样例 enforce 档 attest 锁定(FMEA SKIP)+check-complete VC-GATE 均通过"
else
  bad 28 "mini 样例 enforce 档消费链失败 attest_rc=$rc_a cc_rc=$rc_c（输出尾部: $(printf '%s' "$out_a" | tail -1) | $(printf '%s' "$out_c" | tail -1)）"
fi


# ── [2026-09-27 task-v091 S23 A-1] auto-tier 消费层行为级（标记存在性 + 终验 AUTO-TIER 复核两态）──
mkdir -p "$T/auto/plans/pa" "$T/expl/plans/pe" "$T/planautobad" "$T/planautook"

# [task-perf-default-mini 2026-11-24] PT-29 日志锚同步（Why: 四条件闸门被缺省 mini 取代，旧日志字面不再出现；
# What: 产物双标记断言保留，日志锚改为新「缺省轻量档 mini」字面，测试意图「auto-tier 标记链路在位」不放松）。
(cd "$T/auto/plans/pa" && TASK_AUTO_TIER=1 TASK_EST_MINUTES=10 TASK_SCOPE_FILES=1 TASK_SCOPE_MODULES=1 bash "$INIT" pa > "$T/auto/out.log" 2>&1)
if [ -f "$T/auto/plans/pa/task_plan.md" ] \
   && grep -q 'plan_tier: mini' "$T/auto/plans/pa/task_plan.md" \
   && grep -q 'auto_tier: mini' "$T/auto/plans/pa/task_plan.md" \
   && grep -q '缺省轻量档 mini' "$T/auto/out.log"; then
  ok 29 "auto-tier 路径: mini 产物含 auto_tier: mini 标记 + 缺省日志（task-perf-default-mini）"
else
  bad 29 "auto-tier 路径标记缺失（产物/日志异常）"
fi

# PT-30 显式 mini 不打标: TASK_PLAN_TIER=mini 且无 TASK_AUTO_TIER → 产物有 plan_tier 无 auto_tier
(cd "$T/expl/plans/pe" && TASK_PLAN_TIER=mini bash "$INIT" pe >/dev/null 2>&1)
if grep -q 'plan_tier: mini' "$T/expl/plans/pe/task_plan.md" 2>/dev/null \
   && ! grep -q 'auto_tier: mini' "$T/expl/plans/pe/task_plan.md" 2>/dev/null; then
  ok 30 "显式 mini 不打 auto_tier 标记（显式优先=不覆盖显式值）"
else
  bad 30 "显式 mini 场景 auto_tier 标记异常（应无标记）"
fi

# auto_tier 标记样例: planmini 基座 + plan_tier: mini 行后插标记（同 S22 init 产物形态注释行）
python3 - "$T/planmini/task_plan.md" "$T/planautobad/task_plan.md" "$T/planautook/task_plan.md" <<'PYEOF'
import sys
s = open(sys.argv[1], encoding='utf-8').read()
assert 'plan_tier: mini' in s, '基座锚缺失: plan_tier: mini'
# 标记插入=行级（S22 init awk 同语义）：plan_tier: mini 所在行后插一行注释标记
# （模板形态为 `<!-- plan_tier: mini -->`，纯字符串 'plan_tier: mini\n' 不命中）
_lines = s.split('\n')
for _i, _ln in enumerate(_lines):
    if 'plan_tier: mini' in _ln:
        _lines.insert(_i + 1, '<!-- auto_tier: mini -->')
        break
marked = '\n'.join(_lines)
# planautobad = 标记 ∧ 体量超限（范围表数据行>2: 附加 4 行, 表格行 2+1+4=7>4, 口径同 PT-20 构造）
anchor = '| a.md | b.md |\n'
extra = ''.join(f'| r{i} | x |\n' for i in range(1, 5))
assert anchor in s, '基座锚缺失: 范围表数据行'
open(sys.argv[2], 'w', encoding='utf-8').write(marked.replace(anchor, anchor + extra, 1))
# planautook = 仅标记, 体量合规（2 Phase ∧ 范围表数据行=1）
open(sys.argv[3], 'w', encoding='utf-8').write(marked)
print('planautobad/planautook written')
PYEOF
cp "$T/planmini/findings.md" "$T/planmini/progress.md" "$T/planautobad/"
cp "$T/planmini/findings.md" "$T/planmini/progress.md" "$T/planautook/"
# [2026-11-26 S23/S24] AUTO-TIER 两夹具继承规范基线契约（PT-31/32 走到 check-complete --final 面）；
#   来源锚沿用基座绝对路径（文件在夹具生命周期内常驻，sha 与副本一致），核验表/收据/state 一并复制。
cp "$T/planmini/plan-state.json" "$T/planmini/verification.md" "$T/planmini/.spec-scan.json" "$T/planmini/spec-source.md" "$T/planmini/.git-baseline.json" "$T/planmini/route-receipts.jsonl" "$T/planmini/.spec-final.json" "$T/planautobad/"
cp "$T/planmini/plan-state.json" "$T/planmini/verification.md" "$T/planmini/.spec-scan.json" "$T/planmini/spec-source.md" "$T/planmini/.git-baseline.json" "$T/planmini/route-receipts.jsonl" "$T/planmini/.spec-final.json" "$T/planautook/"
# [2026-12-03 S34/P5-7] What: PT-31 夹具 lane 由 L0-T 改 L1（仅夹具数据，断言语义不变）。
# Why: 新终验档位复核把「L0-T + 6 个 scope 文件」判为档位错配 rc=1；PT-31 只测 auto_tier
#       超限的 warn 档不阻断（mini + 范围表>2 的触发面完整保留），改 L1 排除混入的 L0-T 违例。
sed -i 's/"execution_lane": "L0-T"/"execution_lane": "L1"/' "$T/planautobad/plan-state.json"

# PT-31 AUTO-TIER 复核触发态: 超限 → WARNING 点名 且 warn 档不阻断
out="$(bash "$CC" "$T/planautobad/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q 'AUTO-TIER WARNING' \
   && printf '%s\n' "$out" | grep -q '执行范围表数据行>2'; then
  ok 31 "AUTO-TIER 复核触发: 超限 → WARNING 点名 rc=0（warn 档不阻断）"
else
  bad 31 "AUTO-TIER 复核触发态异常 rc=$rc（输出尾部: $(printf '%s' "$out" | tail -1)）"
fi

# PT-32 AUTO-TIER 复核合规态: 体量合规 → REVIEW PASSED 且无 WARNING
out="$(bash "$CC" "$T/planautook/task_plan.md" 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q 'AUTO-TIER REVIEW PASSED' \
   && ! printf '%s\n' "$out" | grep -q 'AUTO-TIER WARNING'; then
  ok 32 "AUTO-TIER 复核合规态: REVIEW PASSED 且无 WARNING rc=0"
else
  bad 32 "AUTO-TIER 复核合规态异常 rc=$rc（输出尾部: $(printf '%s' "$out" | tail -1)）"
fi


# ── S6 多模板行为级（task-v086 S6: 项目模板发现 + default 文件 + --list + frontmatter 插入）──
T6="$(mktemp -d /tmp/selftest-plan-tier-s6.XXXXXX)"
rm -rf "$T6"; mkdir -p "$T6/proj/.claude/plan-templates" "$T6/proj/plans/px" "$T6/env/plans/pe" "$T6/plain/plans/pp"
cat > "$T6/proj/.claude/plan-templates/my-custom-type.md" <<'S6_EOF'
# Task Plan: [selftest S6 自造模板样例]

## Goal
[一句话]

## Phases
### Phase 1
- **Status:** complete
- **Executor:** 主进程（白名单② 计划系统文件登记）
S6_EOF
printf 'my-custom\n' > "$T6/proj/.claude/plan-templates/default"

# PT-23 --list
out="$(cd "$T6/proj" && bash "$INIT" --list 2>&1)"; rc=$?
builtin_n="$(printf '%s\n' "$out" | grep -c '(built-in)')"
if [ "$rc" -eq 0 ] && [ "$builtin_n" -ge 14 ] && printf '%s\n' "$out" | grep -q '^\[default\] my-custom' \
   && printf '%s\n' "$out" | grep -q 'my-custom (project)' \
   && [ ! -f "$T6/proj/plans/px/task_plan.md" ]; then
  ok 23 "--list 输出内置 ${builtin_n} 项+project 项+[default] 标记, 不创建文件"
else
  bad 23 "--list 异常 rc=$rc built-in=${builtin_n}(应≥14) 不创建文件=$([ -f "$T6/proj/plans/px/task_plan.md" ] && echo 否 || echo 是)"
fi

# [task-perf-default-mini 2026-11-24] PT-24~27 隔离说明（Why: 缺省 mini 下 AUTO_TIER_FIRED=1 前置分支会吞掉所有
# variant/项目 default 选择；What: 这四条 S6 路由断言显式加 TASK_AUTO_TIER=0 逃生门恢复 standard 缺省，
# 保留「路由/渲染/frontmatter 插入」原测试意图，不被新 tier 缺省覆盖）。
# PT-24 项目 default 文件生效(未显式 type)
(cd "$T6/proj/plans/px" && env -u TASK_TEMPLATE_DEFAULT TASK_AUTO_TIER=0 bash "$INIT" px >/dev/null 2>&1)
if [ -f "$T6/proj/plans/px/task_plan.md" ] \
   && head -1 "$T6/proj/plans/px/task_plan.md" | grep -q 'template_type: my-custom' \
   && grep -q 'selftest S6 自造模板样例' "$T6/proj/plans/px/task_plan.md"; then
  ok 24 "项目 default 文件生效: 未显式 type → my-custom + frontmatter 插入"
else
  bad 24 "项目 default 文件未生效或 frontmatter 未插入"
fi

# PT-25 env TASK_TEMPLATE_DEFAULT(无 default 文件的环境目录)
(cd "$T6/env/plans/pe" && TASK_TEMPLATE_DEFAULT=bugfix TASK_AUTO_TIER=0 bash "$INIT" pe >/dev/null 2>&1)
if grep -q 'template_type: bugfix' "$T6/env/plans/pe/task_plan.md" 2>/dev/null; then
  ok 25 "env TASK_TEMPLATE_DEFAULT=bugfix 生效(无项目 default 文件)"
else
  bad 25 "env TASK_TEMPLATE_DEFAULT 未生效"
fi

# PT-26 全缺省零影响(无项目目录/无 default/无 env)
# [2026-10-24 task-tplrender S13 级联适配]
#   原因: task-tplrender 引入脚本侧渲染层（init-session.sh render_template），模板里的
#     `[Brief Description]` 已被渲染为传入任务名 → 旧断言「首行=旧字面 `# Task Plan: [Brief Description]`」
#     语义过期（S12 回归 PT-26 FAIL；基线复现确认非既有失败，属新契约行为导致的断言过期）。
#   原行为: head -1 | grep -q 'Task Plan: \[Brief Description\]'（断言占位符原样保留）。
#   新断言: 标题行**精确等于** `# Task Plan: pp`（传参任务名）+ 显式断言无 `[Brief Description]`
#     残留 → 测试意图「标题被正确填充」不放松（旧断言只证占位符在，新断言证填充值正确，更严）。
(cd "$T6/plain/plans/pp" && env -u TASK_TEMPLATE_DEFAULT TASK_AUTO_TIER=0 bash "$INIT" pp > "$T6/plain/out.log" 2>&1)
_pt26_title="$(head -1 "$T6/plain/plans/pp/task_plan.md" 2>/dev/null)"
if [ -f "$T6/plain/plans/pp/task_plan.md" ] \
   && [ "$_pt26_title" = "# Task Plan: pp" ] \
   && ! printf '%s' "$_pt26_title" | grep -qF '[Brief Description]' \
   && ! grep -q '未显式给 template_type' "$T6/plain/out.log" \
   && ! grep -q '已插入 frontmatter' "$T6/plain/out.log"; then
  ok 26 "全缺省零影响: 产物标题已渲染为任务名(pp)且无占位残留, 无 S6 路由/插入行"
else
  bad 26 "全缺省路径行为漂移(首行=[${_pt26_title}] 期望='# Task Plan: pp' / 出现 S6 路由行或占位残留)"
fi

# PT-27 显式指定自造模板 type(无 template_type 行) → 复制 + frontmatter 插入
(cd "$T6/proj/plans" && rm -f px/task_plan.md; cd px && TASK_AUTO_TIER=0 bash "$INIT" px my-custom >/dev/null 2>&1)
if head -1 "$T6/proj/plans/px/task_plan.md" 2>/dev/null | grep -q 'template_type: my-custom'; then
  ok 27 "自造模板无 template_type 行时显式指定 → 头部插入 frontmatter 行"
else
  bad 27 "自造模板 frontmatter 插入未生效"
fi

rm -rf "$T6"

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
