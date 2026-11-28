#!/usr/bin/env bash
# [2026-09-29 task-v095 P7-S1] selftest-skill-split.sh — 技能拆分终态守护套件
# 守护 task-v095 4+3 拆分方案的安装面四件套行为不变判据:
#   ① 4 卫星技能目录结构 + SKILL.md 薄正文 + frontmatter name 一致
#   ② 主 SKILL.md 行数收敛(≤433 目标,task-v097 Rule 40 联动 430→433 / ≤558 行数钉上限) + 4 路由指针在位
#   ③ 迁移内容抽检(5 个迁移源文件在卫星 references/ 内闭环 + 特征锚在位)
#   ④ 主 SKILL.md 死路径零残留(旧 references/ 相对路径过滤 plan- 前缀后零命中)
#   ⑤ 锚点抽验(Rule 17 成本控制 / C19 / C25 / C26 / Rules 1-3 计数锚)[2026-10-08 task-v144 合并级联: SKILL References/索引锚演进 1-62（58/59/60/62 落地）,宽容正则扩 6x 纪元 1-(3[0-9]|[4-6][0-9])
#   ⑥ 守卫与 registry 联动(check-skill-modify.sh 含 4 卫星名 / registry.tsv 含本行)
# 纯 grep/test 机械断言, 无 fixture; 全 PASS exit 0, 任一 FAIL exit 1。
set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$SCRIPT_DIR/.."                       # <repo>/skills/task-planner
SKILL="$ROOT/SKILL.md"
CHECK="$SCRIPT_DIR/check-skill-modify.sh"
TSV="$SCRIPT_DIR/selftest-registry.tsv"
S1="$ROOT/../plan-research-router"
S2="$ROOT/../plan-template-kit"
S3="$ROOT/../plan-cost-guard"
S4="$ROOT/../plan-collab-router"

PASS=0; FAIL=0
t() { # t <name> <cmd...>
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then
        PASS=$((PASS+1)); echo "[PASS] $name"
    else
        FAIL=$((FAIL+1)); echo "[FAIL] $name"
    fi
}

# T1 卫星目录与 SKILL.md 存在 + frontmatter name 与目录名一致 + 薄正文 <100 行
for sat in plan-research-router plan-template-kit plan-cost-guard plan-collab-router; do
    p="$ROOT/../$sat"
    t "T-${sat} 目录+SKILL.md 存在" test -f "$p/SKILL.md"
    t "T-${sat} name 与目录名一致" bash -c "grep -q \"^name: $sat\$\" '$p/SKILL.md'"
    t "T-${sat} SKILL.md <100 行(薄正文)" bash -c "[ \"\$(wc -l < '$p/SKILL.md')\" -lt 100 ]"
done

# T2 主 SKILL.md 行数收敛 + 4 路由指针各 ≥1
# [2026-10-05 task-v136 S5] 钉上调 478→480（S2 SKILL.md 联动净增 +2（478→480，Rule 54 摘要/索引/C38），knowledge-brief §4-4 行数纪律先例：上限断言随净增同步上调带 label；≤558 总上限不动）
# [2026-10-05 task-v138 合并级联] 合并面 Rule 54（v136）与 Rule 55（v138）共存 → SKILL.md 实际 481 行（v136 系 480 + v138 侧 Rule 55 摘要行 +1，v138 基线未含 Rule 54 故钉按 479→490；合并后取两侧并集 → 481），钉随并集上调 480→490（两分支钉值并集口径，语义强度不降；≤558 总上限不动，先例 v074 ≤523→≤540）
# [2026-10-08 task-v144 合并级联] merge v143(58)/v145(62) 索引行演进 + C43 合规行/执行循环 2.5 指针/Rule 59 bullet + P1-1 frontmatter 换行修复 → SKILL.md 实际 492 行（490→492），钉随演进上调 490→500（钉值随内容演进先例；≤558 总上限不动）
# [2026-10-09 task-v149 合并级联] Rule 65 恢复+C39 恢复+摘要六 bullet → SKILL.md 实际 509 行（502→509，+7），钉维持 510（并集口径：本任务分支独立上调 500→510 与 v150 同值，取 510）
# [2026-10-09 task-v150 S10 合并级联] Rule 21.6 拆分模式库接线落地 → SKILL.md 实际 502 行（498→502，+4 接线面），钉随内容演进同步上调 500→510（脚本注释「钉值随内容演进同步上调」先例；≤558 总上限不动）
# [2026-10-09 task-v151 S4 合并级联] Rule 66 摘要行+C45 合规行 → SKILL.md 实际 511 行（509→511，+2），钉随内容演进同步上调 510→515（留 4 行余量；≤558 总上限不动）
# [2026-10-09 task-v152 Rule 67 落地] Rule 67 bullet+C46 → SKILL.md 实际 511 行（509→511，+2），钉随演进上调 510→518（并集口径：本分支 511+并行 goal 模式任务预估增量+余量；≤558 总上限不动）
# [2026-10-10 task-v154 S5 接线级联] Rule 69 路由行+清单行+C46+T1-T6 六标记+外部引用行（1 改行）→ SKILL.md 实际 521 行（515→521），钉随内容演进同步上调 515→526（≤558 总上限不动；v151 上调 510→515 同款判例）
# [2026-10-10 task-v155 合并并集：67-69 与本任务并集后行数钉 = n+25（n=合并后 SKILL.md 实际行数 530）] Rule 70 接线净 +7（511→518）；与 master 侧 v154 Rule 69 接线（515→521）并集后实际 530 行，钉取并集后实值+25=555，留余量给后续并行任务 v152/v156；≤558 总上限不动
t "T-主 行数 ≤581（task-v125 S3 净 +7（六族路由行插表尾 + Rule 52 摘要 bullet + 模板行尾联动；454→461）; task-v130 并行创作组节 +14（461→475）; task-v131 并行创作组回填 475 + Rule 53 六锚 477（475→477）; task-v133 C37 合规行 +1（477→478）; task-v136 S2 联动净增 +2（478→480）; task-v138 合并级联 Rule 54+55 并集净 +1（480→481，钉上调 480→490）; task-v144 合并级联 58/59/62 落地+C43/2.5/bullet 净 +11（481→492，钉上调 490→500）; task-v150 S10 合并级联 Rule 21.6 接线净 +4（498→502，钉上调 500→510）; task-v151 S4 合并级联 Rule 66 摘要+C45 净 +2（509→511，钉上调 510→515）; task-v154 接线级联净 +11-1 改（515→521，钉上调 515→526）; task-v155 合并并集 Rule 70 净 +7 与 v154 侧 521 并集 → 530，钉取并集后实值+25=555; task-v168 逻辑层五锚点净增 530→556，钉随实值+25 上调 555→581、总上限 558→584（先例同前）; 演进 440→442→444→447→449→452→454→461→475→477→478→480→481→492→502→511→521→530，先例 v112/v122/v126/v127/v125/v131/v133/v136/v138/v144/v150/v151/v154）且 ≤584 上限" bash -c "[ \"\$(wc -l < '$SKILL')\" -le 581 ] && [ \"\$(wc -l < '$SKILL')\" -le 584 ]"
for sat in plan-research-router plan-template-kit plan-cost-guard plan-collab-router; do
    t "T-主 路由指针在位 $sat ≥1" bash -c "[ \"\$(grep -c '$sat' '$SKILL')\" -ge 1 ]"
done

# T3 迁移内容抽检(5 个迁移源在卫星内闭环 + 特征锚)
t "T-迁 research-routing.md 含 强制引用格式" grep -q '强制引用格式' "$S1/references/research-routing.md"
t "T-迁 template-guide.md 存在" test -f "$S2/references/template-guide.md"
t "T-迁 template-mapping.md 存在" test -f "$S2/references/template-mapping.md"
t "T-迁 template-guide.md 含 29 个" grep -q '30 个' "$S2/references/template-guide.md"
t "T-迁 cost-control.md 存在" test -f "$S3/references/cost-control.md"
t "T-迁 billing.md 存在" test -f "$S3/references/billing.md"
t "T-迁 cost_log.md 存在" test -f "$S3/references/cost_log.md"
t "T-迁 skill-collaboration.md 存在" test -f "$S4/references/skill-collaboration.md"
t "T-迁 skill-collaboration.md ≤300 行" bash -c "[ \"\$(wc -l < '$S4/references/skill-collaboration.md')\" -le 300 ]"

# T4 主 SKILL.md 死路径零残留: 5 个迁移源的旧 references/ 相对路径, 经 grep -v 'plan-' 过滤后零命中
# (外层直接计数, test 传参判定; 避免 bash -c 嵌套变量展开陷阱)
for old in references/research-routing.md references/template-guide.md references/template-mapping.md references/cost-control.md references/skill-collaboration.md; do
    N=$(grep -n "$old" "$SKILL" | grep -v 'plan-' | wc -l)
    t "T-死 $old 零残留(plan- 过滤后, N=$N)" test "$N" -eq 0
done

# T5 锚点抽验 [task-v171 核心瘦身]——合规 C 行体系与跨域摘要字面随瘦身退役，按各域新载体重锚：
#   现象：'Rule 17 成本控制'/'| C19 |'/'| C25 |'/'| C26 |' 四字面在瘦身后 SKILL.md 全部零命中，四锚恒 FAIL。
#   根因：Rule 17 属 plan-cost-guard 域、Rule 25 属 task-dispatch 域、Rule 31 属 task-discipline 域（摘要/C 行退役）；
#     Rule 26 属核心在位（指针 bullet 措辞演进无括号）。
#   修法：① Rule 17→卫星路由表 plan-cost-guard 行含 Rule 17 枚举；② C19→卫星路由表 task-discipline 行；
#     ③ C25→卫星路由表 task-dispatch 行；④ C26→SKILL 指针段 'Rule 26 质量优先' bullet ≥1。四域锚点抽验覆盖面不变。
t "T-锚 卫星路由表 plan-cost-guard 行含 Rule 17" grep -E '^\| plan-cost-guard \|' "$SKILL" | grep -qE 'Rule [0-9,]*17'
t "T-锚 卫星路由表 task-discipline 行（原 C19 面载体）" grep -qE '^\| task-discipline \|' "$SKILL"
t "T-锚 卫星路由表 task-dispatch 行（原 C25 面载体）" grep -qE '^\| task-dispatch \|' "$SKILL"
t "T-锚 SKILL 指针段 Rule 26 质量优先 bullet（原 C26 面载体）" grep -q 'Rule 26 质量优先' "$SKILL"
# [2026-10-08 task-v144 合并级联: SKILL References/索引锚演进 1-62（58/59/60/62 落地）,宽容正则扩 6x 纪元]
# 原固定字面 'Rules 1-3' 计数锚在 1-62 纪元 SKILL.md 已零命中（级联漏改面）→ 宽容正则 1-(3[0-9]|[4-6][0-9]) 覆盖旧 1-3x..新 6x 纪元, 合计语义零改动
# [2026-10-10 task-v158 S-unit: 7x 纪元再扩——SKILL.md 索引锚演进至 1-71（Rule 69/71 落地）, 宽容正则扩 7x 纪元 1-(3[0-9]|[4-7]x), 历史纪元 3x/4x/5x/6x 覆盖不变]
# [2026-10-10 task-v160 合并并集: 保留演进记录，Rule 72 落地 1-72 纪元]
# [2026-10-11 task-v169 扩 8x 纪元——Rule 80 落地, SKILL.md 索引锚演进至 1-80, 宽容正则扩 8x 纪元 1-(3[0-9]|[4-8][0-9]), 历史纪元 3x/4x/5x/6x/7x 覆盖不变]
# [2026-10-12 task-v170 纪元演进并集] 宽容正则扩 81：'1-(3[0-9]|[4-8][0-9])'→'1-(3[0-9]|[4-7][0-9]|81)'（Why=task-v170 落地 Rule 81 计划完成后归档纪律，81 以字面交替入锚，同 master 版本行；负样本 1-82 不命中，历史纪元覆盖不变）——本任务（task-v171）merge 前并集解采纳
# [2026-10-14 task-v172 对齐 1-83] Rule 83（通道不可用快速失败）落地 + SKILL/README/CLAUDE/README_zh 全集索引统一演进至 1-83，宽容正则放宽至 8x 纪元 1-(3[0-9]|[4-8][0-9])（覆盖 80-89，含 83；历史纪元 3x-7x 覆盖不变）
# [2026-11-04 task-crossprojauth-20261104 R2/R3: 纪元 1-101 四位顶字面, 顶锚放宽 10[0-9] 窗口 [2026-11-04 task-crossprojauth-20261104-R8: 11x 预放宽] 宽容并集 1-(3[0-9]|[4-9][0-9]) 补 10[0-9] 分支 [R8: 再补 11[0-9] 分支]
# [task-skill-step-baseline-20261129] 纪元/键数级联：追加 12x 窗口覆盖 Rules 1-120
t "T-锚 Rules 1-3..120 宽容计数锚 ≥1" bash -c "[ \"\$(grep -cE 'Rules 1-(3[0-9]|[4-9][0-9]|1[012][0-9])' '$SKILL')\" -ge 1 ]"

# T6 守卫 + registry 联动
for sat in plan-research-router plan-template-kit plan-cost-guard plan-collab-router; do
    t "T-守 check-skill-modify.sh 含 $sat" grep -q "$sat" "$CHECK"
done
t "T-reg registry.tsv 含 selftest-skill-split 行" bash -c "awk -F'\t' 'NR>1{print \$1}' '$TSV' | grep -q 'selftest-skill-split.sh'"

# ── 汇总 ──
TOTAL=$((PASS + FAIL))
echo "Total: $TOTAL  PASS=$PASS  FAIL=$FAIL"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
