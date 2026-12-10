#!/usr/bin/env bash
# selftest-methodology.sh — task-v063 Phase6/S1: methodology 门控面 hermetic 守护套件
# (task-v075 P4 B1 扩至 M-08..M-11: fmea_enforce 三档分化端到端守护, 见 :11-14 与 M-08..M-11 段)
# 守护 v063 引入的 FMEA/内容质量门控嵌入点 (config 两键 + methodology.md + 模板/指针):
#   M-01 config.json 两键存在 (fmea_enforce + content_quality_enforce 均在 .properties)
#   M-02 两键默认值=warn 且 enum 含 enforce/warn/off (default=warn, enum 长度=3)
#   M-03 methodology.md 存在且含 R/Q 九条方法名关键词 (Poka-Yoke/FMEA/… ≥9; T1-T5 由 M-12 另计)
#   M-04 模板 FMEA 段在位 (task_plan.md "FMEA 预演"=1 + RPN 表 7 列 "RPN=S×O×D" ≥1)
#   M-05 writing-type.md 质量门控指针在位 ("五维评分卡"=1)
#   M-06 SKILL.md 3 处指针在位 (grep -c "methodology" ≥3)
#   M-07 README 键说明 21 项在位 ("21 项"=1 + 两键名 grep ≥2)
#   M-08..M-11 (task-v075 P4 B1): fmea_enforce 三档分化在 attest-plan.sh 端到端可观测
#     (无 FMEA 段 warn 档锁定成功+stderr 有 ⚠ / enforce 档 exit 1 / 高 RPN 无兜底 enforce
#      exit 1 / off 档静默无 fmea-gate 输出; 均经 --skip-dispatch-check --skip-template-check
#      隔离既有两道门控; 高 RPN 有兜底行放行由 M-10 对照断言覆盖)
# hermetic: mktemp 夹具 = 真实 worktree 文件最小镜像 (<root>/skills/task-planner/… cp 而来),
# 用例只对 fixture 跑, 不污染真实仓且防 CWD 依赖; trap 清理; 对真实文件只读。
#   M-12..M-16 (task-v084): 思维方法论 T1-T5 守护 (五方法名关键词≥5 / §思维方法论章标题=1
#     +同法不同时交叉引用钉 / 14 条联动在位+9 条清零双向钉 / SKILL 解构 bullet+Poka-Yoke 指针 /
#     plan-writer 四问契约行; fixture 增镜像 companion/agents/plan-writer.md)
#   M-17..M-18 (存量) / M-19..M-20 (task-content-quality-contract) / M-21 (alignment-review 补叙事判据锚):
#     21 用例 (M-01..M-21) 全 PASS exit 0; 任一 FAIL exit 1。
# 幂等: 连跑两遍结果一致 (fixture 每次重建)。

set -u

# 真实仓文件定位: 本脚本在 <root>/skills/task-planner/scripts/ 内, 真实根 = SCRIPT_DIR/..
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REAL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

PASS=0; FAIL=0

assert() {
  # assert <m_num> <desc> <cond_rc: 0=pass>
  local num="$1" desc="$2" rc="$3"
  if [ "$rc" -eq 0 ]; then
    PASS=$((PASS+1)); printf 'M-%s PASS %s\n' "$num" "$desc"
  else
    FAIL=$((FAIL+1)); printf 'M-%s FAIL %s\n' "$num" "$desc"
  fi
}

# 夹具: 真实文件最小镜像 (仅 cp, 不动真实仓)
FIX="$TMP/skills/task-planner"
mkdir -p "$FIX/references" "$FIX/templates/variant"
cp "$REAL_ROOT/config.json"              "$FIX/config.json"
cp "$REAL_ROOT/SKILL.md"                 "$FIX/SKILL.md"
cp "$REAL_ROOT/README.md"                "$FIX/README.md"
# S92 切分后 templates 正文分布在 stub + 分卷；夹具拼接回单文件（仅测试夹具，不动真实文件）
cat "$REAL_ROOT"/templates/task_plan.md "$REAL_ROOT"/templates/parts/task_plan-*.md > "$FIX/templates/task_plan.md"
cp "$REAL_ROOT/templates/variant/writing-type.md" "$FIX/templates/variant/writing-type.md"
# [2026-12-09 task-content-quality-contract] M-20 需核对 longform 模板 VC-7/8 挂载，fixture 增镜像
cp "$REAL_ROOT/templates/variant/longform-continuity-type.md" "$FIX/templates/variant/longform-continuity-type.md"
# task-v084: M-16 需镜像 plan-writer 契约行
mkdir -p "$FIX/companion/agents"
cp "$REAL_ROOT/companion/agents/plan-writer.md" "$FIX/companion/agents/plan-writer.md"
# task-v075 P4 B1: M-08..M-11 端到端跑真实 attest-plan.sh (fixture 镜像内), 需镜像 scripts/
cp -r "$REAL_ROOT/scripts" "$FIX/scripts"
# [2026-12-07 task-satellite-migration-20261207 迁移回归修复] 门/规则脚本已迁卫星，核心仅留转发壳；
#   attest-plan.sh 调用的 check-plan-dispatch/check-spec-baseline/check-research-budget 等经 ../.. 解析到
#   卫星实现。原夹具只镜像 task-planner，卫星缺失 → 转发壳 exit 2 → research-budget 门 fail-closed 拒锁，
#   M-08/M-10/M-11（attest 三档）全 FAIL。修法：按卫星布局镜像各兄弟技能的 scripts/references/SKILL.md
#   （仅脚本与规则资源，不镜像计划/状态），使 CORE_ROOT 解析到夹具 task-planner。断言语义零改动。
for _sat_root in "$REAL_ROOT"/../*/; do
  _sat="$(basename "$_sat_root")"
  [ "$_sat" = task-planner ] && continue
  mkdir -p "$TMP/skills/$_sat"
  for _sub in scripts references; do
    [ -d "$_sat_root/$_sub" ] && cp -r "$_sat_root/$_sub" "$TMP/skills/$_sat/$_sub"
  done
  [ -f "$_sat_root/SKILL.md" ] && cp "$_sat_root/SKILL.md" "$TMP/skills/$_sat/SKILL.md"
done
cp -r "$REAL_ROOT/references/." "$FIX/references/" 2>/dev/null || true
# 上一步会把 methodology stub 覆盖夹具；再按序拼接回单文件，保持 M-03/12/13/18/19/21 静态断言语义
cat "$REAL_ROOT"/references/methodology.md "$REAL_ROOT"/references/methodology-*.md > "$FIX/references/methodology.md"
CFG="$FIX/config.json"

# M-01: config.json 两键存在
M01_RC=1
jq -e '.properties.fmea_enforce and .properties.content_quality_enforce' "$CFG" >/dev/null 2>&1
M01_RC=$?
assert 01 "config 两键存在" "$M01_RC"

# M-02: 两键 default=warn 且 enum 长度=3 (含 enforce/warn/off)
M02_RC=1
if [ "$(jq -r '.properties.fmea_enforce.default' "$CFG")" = "warn" ] \
   && [ "$(jq -r '.properties.content_quality_enforce.default' "$CFG")" = "warn" ] \
   && [ "$(jq -r '.properties.fmea_enforce.enum | length' "$CFG")" = "3" ] \
   && [ "$(jq -r '.properties.content_quality_enforce.enum | length' "$CFG")" = "3" ]; then
  M02_RC=0
fi
assert 02 "两键 default=warn 且 enum 长度=3" "$M02_RC"

# M-03: methodology.md 含 R/Q 九条方法名关键词（T1-T5 由 M-12 另计）
KCNT="$(grep -c "Poka-Yoke\|FMEA\|checkpoint\|三级引用\|交叉验证\|去 AI 化\|五维评分卡\|8 字段\|chunk" "$FIX/references/methodology.md" 2>/dev/null)"
[ "${KCNT:-0}" -ge 9 ]
M03_RC=$?
assert 03 "methodology.md 方法名关键词 ≥9 (实测 ${KCNT:-0})" "$M03_RC"

# M-04: 模板 FMEA 段在位
N_A="$(grep -c "FMEA 预演" "$FIX/templates/task_plan.md" 2>/dev/null)"
N_B="$(grep -c "RPN=S×O×D" "$FIX/templates/task_plan.md" 2>/dev/null)"
# S92 切分后 stub 指针简介也提及「FMEA 预演」，故按「段在位」用 ≥1（与 RPN 断言同口径）
[ "${N_A:-0}" -ge 1 ] && [ "${N_B:-0}" -ge 1 ]
M04_RC=$?
assert 04 "模板 FMEA 段在位 (预演=${N_A:-0}, RPN 7 列表头 ${N_B:-0})" "$M04_RC"

# M-05: writing-type.md 质量门控指针
N_C="$(grep -c "五维评分卡" "$FIX/templates/variant/writing-type.md" 2>/dev/null)"
[ "${N_C:-0}" -eq 1 ]
M05_RC=$?
assert 05 "writing-type.md 五维评分卡指针" "$M05_RC"

# M-06: SKILL.md 3 处 methodology 指针
N_D="$(grep -c "methodology" "$FIX/SKILL.md" 2>/dev/null)"
[ "${N_D:-0}" -ge 3 ]
M06_RC=$?
assert 06 "SKILL.md methodology 指针 ≥3 (实测 ${N_D:-0})" "$M06_RC"

# M-07: README 键说明 21 项在位
N_E="$(grep -c "21 项" "$FIX/README.md" 2>/dev/null)"
N_F="$(grep -c "fmea_enforce\|content_quality_enforce" "$FIX/README.md" 2>/dev/null)"
[ "${N_E:-0}" -eq 1 ] && [ "${N_F:-0}" -ge 2 ]
M07_RC=$?
assert 07 "README 21 项说明 (实测 ${N_E:-0}/${N_F:-0})" "$M07_RC"

# ── task-v075 P4 B1: fmea_enforce 三档分化端到端守护 (M-08..M-11) ─────────────────
# 夹具计划 = 含 Executor 行 (现代计划, 非 legacy fail-open) 的最小 task_plan.md;
# --skip-dispatch-check --skip-template-check 隔离既有两道门控, 只留 FMEA 段;
# 档位一律经 env TASK_PLANNER_FMEA_ENFORCE 注入 (高于 config 键, hermetic 不受真实
# config 默认值影响); CWD 锁定 $TMP 使 attest 活跃计划探测链 (resolve-plan-dir.sh)
# 解析不到真实仓 plans/, 零主仓写入; attest 落盘 .plan-attestation 只在 $TMP 内。
# [2026-10-05 task-v131 回归清账 Rule 45] 原行为: 夹具无 Rule 51.1 需求区块, 新增的
#   51.1 四锚 fail-closed 门先于 FMEA 门拒锁 → M-08..M-11 全 FAIL (实测 attest rc=1,
#   连 off 档「静默锁定成功」也 rc=1)。修法: 三处夹具 heredoc 统一补四锚最小集 (下方
#   锚块变量), 只让夹具过新门; 各用例原本测试目标 (FMEA warn/enforce/off 三档分化) 不变。
cd "$TMP"
PLAN_T="$TMP/plan-fmea.md"
# 四锚最小集 (Rule 51.1 三锚 + Rule 53.1 第 4 锚; 非结果级需求按 53.1 口径写「不适用」+定性理由)
ANCHORS='## 🎯 用户需求原文（Rule 51.1 — 逐条抄录，禁转译/缩写/合并）

- **R1**: 「fixture」

### R→VC 映射

## 🧮 根源覆盖表

> 不适用（非结果级需求）: FMEA 门控夹具为单点动作场景, 无「确保质量/性能/可靠」类
> 结果级需求, 无需全链工序审计（Rule 53.1 口径）。'
cat > "$PLAN_T" <<EOF
# Task Plan
### Phase 1: X
- **Executor:** executor（sonnet-1）
- **Status:** pending

$ANCHORS
EOF
ATT="$TMP/.plan-attestation"
ATTARGS=(--skip-dispatch-check --skip-template-check --skip-vc-check "$PLAN_T")
M08_RC=1
out_w="$(TASK_PLANNER_FMEA_ENFORCE=warn bash "$FIX/scripts/attest-plan.sh" "${ATTARGS[@]}" 2>&1)"; rc_w=$?
if [ "$rc_w" -eq 0 ] && [ -f "$ATT" ] && printf '%s' "$out_w" | grep -q 'fmea-gate.*⚠'; then
  M08_RC=0
fi
assert 08 "无 FMEA 段计划: warn 档锁定成功且 stderr 有 ⚠ (实测 rc=$rc_w attested=$([ -f "$ATT" ] && echo y || echo n))" "$M08_RC"

# M-08: 无 FMEA 段夹具 attest 实测 (warn/enforce/off 三档分化, M-10/M-11 复用同夹具)
# M-09: 同夹具 enforce 档 → 拒绝锁定 exit 1
rm -f "$ATT"
M09_RC=1
out_e1="$(TASK_PLANNER_FMEA_ENFORCE=enforce bash "$FIX/scripts/attest-plan.sh" "${ATTARGS[@]}" 2>&1)"; rc_e1=$?
if [ "$rc_e1" -eq 1 ] && [ ! -f "$ATT" ] && printf '%s' "$out_e1" | grep -q 'fmea-gate.*✗'; then
  M09_RC=0
fi
assert 09 "无 FMEA 段计划: enforce 档 (env TASK_PLANNER_FMEA_ENFORCE=enforce) attest exit 1" "$M09_RC"

# M-10: 高 RPN(>100) 行: 无兜底 enforce 档 exit 1; 补兜底后同档位通过
# [2026-10-05 task-v131 回归清账 Rule 45] 夹具补 Rule 51.1 四锚最小集 (同 M-08 段 ANCHORS),
#   FMEA 段为 M-10 原测试目标, 不变。
cat > "$PLAN_T" <<EOF
# Task Plan
### Phase 1: X
- **Executor:** executor（sonnet-1）
- **Status:** pending

$ANCHORS

## 📊 FMEA 预演
| Phase | 失败模式 | S | O | D | RPN | 预设兜底动作（RPN>100 必填） |
|-------|---------|---|---|---|-----|------------------------------|
| P1 | 依赖缺失 | 7 | 4 | 5 | 140 |  |
EOF
rm -f "$ATT"
M10_RC=1
out_e2="$(TASK_PLANNER_FMEA_ENFORCE=enforce bash "$FIX/scripts/attest-plan.sh" "${ATTARGS[@]}" 2>&1)"; rc_e2=$?
if [ "$rc_e2" -eq 1 ] && [ ! -f "$ATT" ] && printf '%s' "$out_e2" | grep -q 'RPN>100 行缺预设兜底'; then
  M10_RC=0
fi
# 补兜底: 把数据行末尾空列替换为登记动作 (sed 单行替换, 免重写整段 heredoc)
sed -i 's/| 140 |  |/| 140 | 按 22.3② 拆细重派 |/' "$PLAN_T"
rm -f "$ATT"
out_e3="$(TASK_PLANNER_FMEA_ENFORCE=enforce bash "$FIX/scripts/attest-plan.sh" "${ATTARGS[@]}" 2>&1)"; rc_e3=$?
[ "$M10_RC" -eq 0 ] && [ "$rc_e3" -eq 0 ] && [ -f "$ATT" ] || M10_RC=1
assert 10 "高 RPN(>100) 无兜底行 enforce 档 exit 1; 有兜底行通过 (实测 rc=$rc_e2/$rc_e3)" "$M10_RC"

# M-11: off 档完全静默 (无任何 fmea-gate 输出, 锁定成功) — 复用无 FMEA 段夹具
# [2026-10-05 task-v131 回归清账 Rule 45] 同 M-08 夹具补 Rule 51.1 四锚最小集, off 档断言不变。
rm -f "$ATT"
cat > "$PLAN_T" <<EOF
# Task Plan
### Phase 1: X
- **Executor:** executor（sonnet-1）
- **Status:** pending

$ANCHORS
EOF
out_o="$(TASK_PLANNER_FMEA_ENFORCE=off bash "$FIX/scripts/attest-plan.sh" "${ATTARGS[@]}" 2>&1)"; rc_o=$?
M11_RC=1
if [ "$rc_o" -eq 0 ] && [ -f "$ATT" ] && ! printf '%s' "$out_o" | grep -q 'fmea-gate'; then
  M11_RC=0
fi
assert 11 "off 档: 无 FMEA 段计划静默锁定成功 (实测 rc=$rc_o)" "$M11_RC"

# ── task-v084: 思维方法论 T1-T5 守护 (M-12..M-16) ─────────────────

# M-12: methodology.md 含 T1-T5 五个条目标题锚（标题锚只在对应节存在——任一节被删即红，审查轮 2 处方）
T_RED=0
for kw in "^### T1 问题先行" "^### T2 问题解构四问" "^### T3 金字塔原理" "^### T4 逐步推导剖析" "^### T5 消费点与联动"; do
  c="$(grep -c "$kw" "$FIX/references/methodology.md" 2>/dev/null)"
  [ "${c:-0}" -lt 1 ] && T_RED=1 && break
done
[ "$T_RED" -eq 0 ]
M12_RC=$?
assert 12 "methodology.md T1-T5 条目标题锚逐条≥1（任一节删除即红）" "$M12_RC"

# M-13: §思维方法论章标题 + 同法不同时交叉引用钉
N_T="$(grep -c "^## §思维方法论" "$FIX/references/methodology.md" 2>/dev/null)"
N_X="$(grep -c "同法不同时" "$FIX/references/methodology.md" 2>/dev/null)"
[ "${N_T:-0}" -eq 1 ] && [ "${N_X:-0}" -ge 1 ]
M13_RC=$?
assert 13 "§思维方法论章标题=1 且 同法不同时≥1 (实测 ${N_T:-0}/${N_X:-0})" "$M13_RC"

# M-14: 14 条联动在位 + 9 条清零 (双向钉)
N_14="$(grep -c "14 条" "$FIX/references/methodology.md" 2>/dev/null)"
N_9="$(grep -c "9 条" "$FIX/references/methodology.md" 2>/dev/null)"
[ "${N_14:-0}" -ge 1 ] && [ "${N_9:-0}" -eq 0 ]
M14_RC=$?
assert 14 "机械联动 14 条≥1 且 9 条=0 (实测 ${N_14:-0}/${N_9:-0})" "$M14_RC"

# M-15 [task-v171 核心瘦身] SKILL.md 思维方法论指针 (解构 bullet + Poka-Yoke 行内)——措辞演进重锚
#   现象：SKILL.md 瘦身后计划制作循环 bullet 重写，旧字面「思维方法论问题解构」与「§R1/R2/§思维方法论」组合串
#     双双零命中（新措辞=「**思维方法论解构**（`references/methodology.md` T1-T5，指针）」+「**Poka-Yoke 前置检查**
#     （`references/methodology.md` §R1/R2）」），M-15 恒 FAIL。
#   根因：断言钉旧 bullet 标题字面；瘦身后方法论仍是计划期指针 bullet（在位），仅措辞简化。
#   修法：N_B 锚改「思维方法论解构」=1；N_P 锚改「Poka-Yoke」=1（Poka-Yoke 行内指针字面，语义=两指针在位不变）。
# [2026-12-07 task-satellite-migration-20261207 迁移回归修复] 迁移后 SKILL.md 方法论引导行内 Poka-Yoke 指针
#   字面为「Poka-Yoke 防错」（§R1/R2 组合串退役），N_P 锚随动为「Poka-Yoke」，断言强度不变（解构+Poka-Yoke 两指针）。
N_B="$(grep -c "思维方法论解构" "$FIX/SKILL.md" 2>/dev/null)"
N_P="$(grep -c "Poka-Yoke" "$FIX/SKILL.md" 2>/dev/null)"
[ "${N_B:-0}" -ge 1 ] && [ "${N_P:-0}" -ge 1 ]
M15_RC=$?
assert 15 "SKILL.md 解构 bullet≥1 且 Poka-Yoke 指针≥1 (实测 ${N_B:-0}/${N_P:-0})" "$M15_RC"

# M-16: plan-writer 产出契约表四问契约行
N_W="$(grep -c "问题解构四问" "$FIX/companion/agents/plan-writer.md" 2>/dev/null)"
[ "${N_W:-0}" -ge 1 ]
M16_RC=$?
assert 16 "plan-writer 问题解构四问契约行 (实测 ${N_W:-0})" "$M16_RC"

# ── [2026-12-01 task-planner-method-20261201] 加载面方法论守护 (M-17/M-18) ──
# M-17: SKILL.md 顶部「方法论引导」五方法名关键词齐（任一缺失即红）
M17_RC=0
for kw in "方法论引导" "第一性原理" "根因+核心冲突" "TRIZ 矛盾分离" "预演失败" "可证伪验证"; do
  c="$(grep -c "$kw" "$FIX/SKILL.md" 2>/dev/null)"
  [ "${c:-0}" -lt 1 ] && M17_RC=1 && break
done
assert 17 "SKILL.md 方法论引导五方法名齐（任一缺失即红）" "$M17_RC"

# M-18: methodology.md §加载面引导 章标题=1 且五方法名齐
N_L="$(grep -c "^## §加载面引导" "$FIX/references/methodology.md" 2>/dev/null)"
M18_RC=0
[ "${N_L:-0}" -eq 1 ] || M18_RC=1
for kw in "第一性原理" "TOC" "TRIZ" "Pre-mortem" "可证伪"; do
  c="$(grep -c "$kw" "$FIX/references/methodology.md" 2>/dev/null)"
  [ "${c:-0}" -lt 1 ] && M18_RC=1 && break
done
assert 18 "methodology.md §加载面引导=1 且五方法名齐" "$M18_RC"

# ── [2026-12-09 task-content-quality-contract] 内容生成性判据守护 (M-19/M-20/M-21) ──
# M-19: G1–G5 五节标题在位且每节各有 可操作动作/失败惩罚映射/开关键 三段
#   Why=用户反馈内容成品质量极低；既有 Q1–Q5 只查防错，缺生成性判据；本断言防 G 系列被静默删改
#   Fix(2026-12-09 alignment-review P1-1): 原实现全文 grep -c 阈值 5（全文实测 20/21/28），删任一 G 节
#     三段仍绿；改为按节切片逐段计数各 ≥1，任一节缺字段即红。
M19_RC=0
for g in 1 2 3 4 5; do
  section="$(awk -v pat="^#### G${g} " '
    $0 ~ pat {insec=1; print; next}
    insec && /^#### / {exit}
    insec {print}
  ' "$FIX/references/methodology.md" 2>/dev/null)"
  [ -z "$section" ] && M19_RC=1 && break
  for kw in "可操作动作" "失败惩罚映射" "开关键"; do
    c="$(printf '%s\n' "$section" | grep -c "$kw" 2>/dev/null || true)"
    [ "${c:-0}" -lt 1 ] && M19_RC=1 && break 2
  done
done
assert 19 "methodology.md G1–G5 五节标题齐且每节三段齐全 (实测 rc=$M19_RC)" "$M19_RC"

# M-20: writing-type.md VC-8~VC-12 挂载 + Phase 3.5 G1–G5 指针 + longform VC-7/VC-8
M20_RC=0
for kw in "VC-8 选题-立论" "VC-9 论证密度" "VC-10 结构连贯" "VC-11 读者增量" "VC-12 五维评分"; do
  c="$(grep -c "$kw" "$FIX/templates/variant/writing-type.md" 2>/dev/null)"
  [ "${c:-0}" -lt 1 ] && M20_RC=1 && break
done
c="$(grep -c "G1–G5" "$FIX/templates/variant/writing-type.md" 2>/dev/null)"
[ "${c:-0}" -lt 1 ] && M20_RC=1
for kw in "VC-7 单元立论与增量" "VC-8 里程碑论证质量审查"; do
  c="$(grep -c "$kw" "$FIX/templates/variant/longform-continuity-type.md" 2>/dev/null)"
  [ "${c:-0}" -lt 1 ] && M20_RC=1 && break
done
assert 20 "writing VC-8~12 + G1–G5 指针 + longform VC-7/8 挂载 (实测 rc=$M20_RC)" "$M20_RC"

# M-21: 叙事类等价判据节 + G1′/G5′ 锚（2026-12-09 alignment-review P2-1 补；原 M-19/M-20 零覆盖）
M21_RC=0
for kw in "#### G1–G5 叙事类等价判据（小说/连载/剧集/故事）" "G1′" "G5′"; do
  c="$(grep -c "$kw" "$FIX/references/methodology.md" 2>/dev/null)"
  [ "${c:-0}" -lt 1 ] && M21_RC=1 && break
done
assert 21 "methodology.md 叙事类等价判据节 + G1′/G5′ 锚在位 (实测 rc=$M21_RC)" "$M21_RC"

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
