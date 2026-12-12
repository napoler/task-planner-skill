#!/usr/bin/env bash
# selftest-deployed-form.sh — 守护 I10 修复：部署形态四锚与 frontmatter 形态
#
# What: 用 lib/install-stub.sh 的真实生成函数在 /tmp 生成 ZCode 薄壳 SKILL.md；
#       (DF-01) 四锚逐字命中——锚清单从 check-complete.sh:2570 的 for a in 行解析，避免与门漂移；
#       (DF-02) frontmatter 不含 hooks: 块；(DF-03) 含 config/hooks.zcode.json 唯一事实源行；
#       (DF-04) 负控制：把「一致性/对齐核查」改成「一致性对齐核查」再跑锚校验，必须报 MISS；
#       (DF-05) 从 check-complete.sh:2509 段解析 ALIGN-ANCHOR 四锚逐串过样例，并显式核对
#               「终验强制对齐」+「一致性/对齐核查」+「对齐核查」三串共存（两门同过，防只补一侧）；
#       (T-rt) 把生成的薄壳 + 工作树全套 scripts/config/templates/references 放入临时部署结构，
#              对最小夹具计划实跑 check-complete.sh，stderr 不得出现 STEP-BASELINE GATE FAILED，
#              且必须出现 PASSED（防门未执行造成的恒真假绿）。
# Why: 2026-12-03 task-gate-fix-b I10——旧 ZCode 薄壳在 SKILL frontmatter 自带 Stop hook（ZCode 不读该块），
#       且 Step-Baseline 精确锚写成无斜杠「一致性对齐核查」；端点加载的是薄壳，部署形态下
#       STEP-BASELINE GATE 必然 FAILED。S17 已修生成器，本 selftest 把修复锁成可复跑机器证据（VC9）。
# WHEN: lib/install-stub.sh / check-complete.sh STEP-BASELINE 门改动后必跑（无参，自建 mktemp 沙箱）。
# 边界: 判 STEP-BASELINE + ALIGN-ANCHOR 两门锚（2026-12-03 S19 纠偏后 ALIGN-ANCHOR 不再降档）。
#       其余门（git-baseline 无基线 / BUILTIN S0）非本单元验收项，夹具内用 env 降档仅为避免
#       早退使目标门不可达；原始输出全部留档，不静默吞错。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$SCRIPT_DIR/.."
GATE_SRC="$SCRIPT_DIR/check-complete.sh"
INSTALL_STUB="$SKILL_ROOT/lib/install-stub.sh"

PASS=0
FAIL=0
TMP="$(mktemp -d)"
# 校验结果走文件：check_anchors 在 $(...) 子 shell 内执行，变量赋值不会回传父 shell（set -u 下未初始化还会报错）。
ANCHOR_MISSING_FILE="$TMP/anchor-missing.txt"
trap 'rm -rf "$TMP"' EXIT

pass() { PASS=$((PASS + 1)); echo "[PASS] $1 $2"; }
fail() { FAIL=$((FAIL + 1)); echo "[FAIL] $1 $2"; }
summary() {
  echo "SUMMARY: $PASS passed / $FAIL failed"
  echo "Total: $((PASS + FAIL)) PASS=$PASS FAIL=$FAIL"
  [ "$FAIL" -eq 0 ] && exit 0
  exit 1
}

# DF-00 前置：锚清单必须从门的 for a in 行取得（禁止在 selftest 内另写一份四锚常量）。
# What: grep 取行 → sed 剥掉 for a in 前缀与 ; do 后缀 → read 成数组。
# Why: 门改锚而 selftest 不改会形成两套口径；解析失败/锚数≠4 直接 FAIL，不允许静默跳过。
# [S40 机械拆分] 锚行搬迁到 lib/cc-main-gates.sh，兼容查主文件+lib
ANCHOR_LINE="$(grep -m1 'for a in 交付前必要步骤' "$GATE_SRC" "$SCRIPT_DIR/lib/cc-main-gates.sh" 2>/dev/null | head -1 || true)"
# grep -h across files may prefix nothing; with multiple files grep prefixes filename - normalize
ANCHOR_LINE="$(printf '%s\n' "$ANCHOR_LINE" | sed 's/^[^:]*://')"
if [ -z "$ANCHOR_LINE" ]; then
  fail "DF-00" "check-complete.sh/lib 中未找到 for a in 交付前必要步骤 锚行（门已漂移）"
  summary
fi
ANCHOR_LIST="$(printf '%s\n' "$ANCHOR_LINE" | sed -E 's/^.*for a in[[:space:]]+([^;]*);.*$/\1/')"
read -r -a ANCHORS <<< "$ANCHOR_LIST"
if [ "${#ANCHORS[@]}" -ne 4 ]; then
  fail "DF-00" "锚解析数=${#ANCHORS[@]}（期望4），解析结果=$ANCHOR_LIST"
  summary
fi
pass "DF-00" "锚清单从门源码解析: ${ANCHORS[*]}"

# check_anchors <md> <label>：逐锚 grep -F 并打印 HIT/MISS 行，缺失清单写入 ANCHOR_MISSING_FILE。
# Why: 同一函数同时服务正例与负控制，保证负控制 MISS 与正例 HIT 用的是完全相同的判据；
#      结果落文件而非全局变量的理由见上方 ANCHOR_MISSING_FILE 注释。
check_anchors() {
  local md="$1" label="$2" a missing=""
  for a in "${ANCHORS[@]}"; do
    if grep -Fq -- "$a" "$md" 2>/dev/null; then
      printf '[anchor] %s HIT %s\n' "$label" "$a"
    else
      printf '[anchor] %s MISS %s\n' "$label" "$a"
      missing="$missing|$a"
    fi
  done
  printf '%s' "$missing" > "$ANCHOR_MISSING_FILE"
}

# 生成薄壳：source 真实安装器后调用其生成函数（不复制仓库 SKILL.md，不写部署位）。
DEPLOYED="$TMP/deploy/skills/task-planner"
mkdir -p "$DEPLOYED"
if ! TASK_PLANNER_ROOT="$SKILL_ROOT" bash -c '
  source "$1/lib/install-stub.sh"
  generate_stub_skill_md zcode zcode-frontmatter "$2/SKILL.md" "$2"
' _ "$SKILL_ROOT" "$DEPLOYED" > "$TMP/gen.out" 2>&1; then
  fail "DF-00" "真实生成器调用失败: $(tr '\n' '|' < "$TMP/gen.out")"
  summary
fi
STUB="$DEPLOYED/SKILL.md"

# DF-01 四锚逐字命中（锚来自 DF-00 解析的门源码）。
df01_out="$(check_anchors "$STUB" zcode-stub)"
printf '%s\n' "$df01_out"
ANCHOR_MISSING="$(cat "$ANCHOR_MISSING_FILE")"
if [ -z "$ANCHOR_MISSING" ]; then
  pass "DF-01" "ZCode 薄壳四锚逐字命中（${ANCHORS[*]}）"
else
  fail "DF-01" "缺锚: $ANCHOR_MISSING"
fi

# DF-02 frontmatter 无 hooks: 块（ZCode 只从 cli/config.json 读 hook，frontmatter 块从不生效）。
awk 'NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { exit } fm { print }' \
  "$STUB" > "$TMP/frontmatter.txt"
if grep -Eq '^[[:space:]]*hooks:[[:space:]]*($|#)' "$TMP/frontmatter.txt"; then
  fail "DF-02" "frontmatter 仍含 hooks: 块: $(grep -nE '^[[:space:]]*hooks:' "$TMP/frontmatter.txt" | tr '\n' '|')"
else
  pass "DF-02" "frontmatter hooks: 块=0 行（frontmatter 行数=$(wc -l < "$TMP/frontmatter.txt" | tr -d ' ')）"
fi

# DF-03 frontmatter 无 allowed-tools（2026-12-13 task-real-deploy：§2.4 用户裁决，技能用宿主默认工具集）。
if grep -Eq '^[[:space:]]*allowed-tools:' "$TMP/frontmatter.txt"; then
  fail "DF-03" "frontmatter 仍含 allowed-tools: $(grep -nE '^[[:space:]]*allowed-tools:' "$TMP/frontmatter.txt" | tr '\n' '|')"
else
  pass "DF-03" "frontmatter allowed-tools=0 行（使用宿主默认工具集）"
fi

# DF-04 负控制：仅改斜杠锚，跑同一 check_anchors 必须报 MISS（防恒真）。
NEG="$TMP/negative-control/SKILL.md"
mkdir -p "$TMP/negative-control"
cp "$STUB" "$NEG"
if ! grep -Fq '一致性/对齐核查' "$NEG"; then
  fail "DF-04" "负控制前置失败：样例中无带斜杠锚，无法做 mutation"
else
  sed -i 's|一致性/对齐核查|一致性对齐核查|g' "$NEG"
  neg_out="$(check_anchors "$NEG" negative-control)"
  printf '%s\n' "$neg_out"
  ANCHOR_MISSING="$(cat "$ANCHOR_MISSING_FILE")"
  if printf '%s\n' "$neg_out" | grep -Fq 'MISS 一致性/对齐核查' \
     && printf '%s' "$ANCHOR_MISSING" | grep -Fq '一致性/对齐核查' \
     && [ "$(printf '%s\n' "$neg_out" | grep -Fc 'HIT ')" -eq 3 ]; then
    pass "DF-04" "负控制报 MISS 一致性/对齐核查（其余三锚仍 HIT=3），锚校验有判别力"
  else
    fail "DF-04" "负控制未按预期报 MISS: missing=$ANCHOR_MISSING"
  fi
fi

# DF-05 ALIGN-ANCHOR ↔ STEP-BASELINE 双门锚共存（S19 纠偏回归面）。
# What: 从 check-complete.sh 的 ALIGN-ANCHOR FN 段解析四条 grep -Fq 字面锚（不另写常量，防漂移），
#       逐串过生成样例；再显式核对「终验强制对齐」+「一致性/对齐核查」+「对齐核查」三串同时命中。
# Why: S17 只补 STEP-BASELINE 斜杠锚时删掉了 A3「终验强制对齐」，部署形态 ALIGN-ANCHOR 必失败；
#       一句模板同时含三锚才能两门同过，此断言防任一门修好而另一门回退。
# [S40 机械拆分] ALIGN-ANCHOR FN 段搬迁到 lib/cc-main-gates.sh，兼容查主文件+lib
AA_SECTION="$(sed -n '/ALIGN-ANCHOR GATE FN BEGIN/,/ALIGN-ANCHOR GATE FN END/p' "$GATE_SRC" "$SCRIPT_DIR/lib/cc-main-gates.sh")"
AA_LIST="$(printf '%s\n' "$AA_SECTION" \
  | grep -oE "grep -Fq ['\"][^'\"]+['\"]" \
  | sed -E "s/^grep -Fq ['\"]//; s/['\"]$//" \
  | tr '\n' ' ')"   # read -a 只读首行：四锚须先折成单行，否则只解析到 1 个（首跑实测缺陷）
read -r -a AA_ANCHORS <<< "$AA_LIST"
df05_ok=1
df05_detail=""
if [ "${#AA_ANCHORS[@]}" -ne 4 ]; then
  df05_ok=0
  df05_detail="$df05_detail|ALIGN解析数=${#AA_ANCHORS[@]}"
else
  for a in "${AA_ANCHORS[@]}"; do
    if grep -Fq -- "$a" "$STUB"; then
      printf '[anchor] zcode-stub AA-HIT %s\n' "$a"
    else
      printf '[anchor] zcode-stub AA-MISS %s\n' "$a"
      df05_ok=0
      df05_detail="$df05_detail|$a"
    fi
  done
fi
for a in 终验强制对齐 一致性/对齐核查 对齐核查; do
  if grep -Fq -- "$a" "$STUB"; then
    printf '[anchor] zcode-stub 三串-HIT %s\n' "$a"
  else
    printf '[anchor] zcode-stub 三串-MISS %s\n' "$a"
    df05_ok=0
    df05_detail="$df05_detail|三串缺:$a"
  fi
done
if [ "$df05_ok" -eq 1 ]; then
  pass "DF-05" "ALIGN 四锚=${#AA_ANCHORS[@]}/4 且三串全命中: $(grep -F '终验强制对齐' "$STUB" | head -1)"
else
  fail "DF-05" "双门锚缺失: $df05_detail"
fi

# T-rt 运行时实跑：部署结构薄壳 + 全套 scripts（含门）+ config/templates/references。
cp -r "$SKILL_ROOT/scripts" "$DEPLOYED/scripts"
cp -r "$SKILL_ROOT/config" "$DEPLOYED/config"
cp -r "$SKILL_ROOT/templates" "$DEPLOYED/templates"
cp -r "$SKILL_ROOT/references" "$DEPLOYED/references"

# [2026-12-07 task-satellite-migration-20261207] 现象: 门脚本实现迁卫星后部署夹具缺兄弟目录，
#   转发壳按 ../../<satellite>/scripts 解析失败（[gate-moved] 卫星实现缺失 rc=2 fail-open），T-rt 恒 FAIL｜
#   修法: 部署夹具补齐各卫星 scripts 兄弟目录（还原文部署形态：<deploy>/skills/<satellite>/scripts），
#   门真实可达，T-rt 断言语义（双门 PASSED）不变。
for _sib in "$SKILL_ROOT"/../*/; do
  _name="$(basename "$_sib")"
  [ "$_name" = "task-planner" ] && continue
  [ -d "$_sib/scripts" ] || continue
  mkdir -p "$TMP/deploy/skills/$_name"
  cp -r "$_sib/scripts" "$TMP/deploy/skills/$_name/scripts"
done

# 最小夹具：一个 complete Phase 使 python_rc=0（STEP-BASELINE 在 python_rc==0 分支内），
# plan-state.json 与 task_plan.md 同目录；findings/progress  substantive 行≥3 过 3-File Gate。
FIXTURE="$TMP/rt-fixture"
mkdir -p "$FIXTURE"
cat > "$FIXTURE/task_plan.md" <<'MD'
# 任务：部署形态门实跑夹具
plan_tier: standard
execution_lane: L1
template_type: standard

## 目标
验证部署形态 STEP-BASELINE GATE 可达且不 FAILED。

### Phase 1: 实跑
- [x] 运行 check-complete.sh

- **Status:** complete
MD
cat > "$FIXTURE/plan-state.json" <<'JSON'
{
  "schema_version": 1,
  "task_id": "selftest-deployed-form",
  "plan_tier": "standard",
  "execution_lane": "L1",
  "template_ref": "standard",
  "requirements": [],
  "goals": [],
  "vcs": [],
  "phases": [],
  "findings": [],
  "audits": [],
  "delegations": [],
  "tags": [],
  "isolation": {"conflict": "none", "path": "", "branch": "", "merge_back": ""}
}
JSON
printf '# findings\nnotes line 1\nnotes line 2\nnotes line 3\n' > "$FIXTURE/findings.md"
printf '# progress\nnotes line 1\nnotes line 2\nnotes line 3\n' > "$FIXTURE/progress.md"

# 其余门降档说明（R6：不静默）：git-baseline 无快照、BUILTIN S0 非本单元验收范围；不降档会在
# 目标门前 exit 1，T-rt 变成恒真空跑。STEP-BASELINE 与 ALIGN-ANCHOR 均显式 enforce（不降档），
# 防外部继承 env=off 把目标门关掉；ALIGN-ANCHOR 现由 DF-05 修复后的模板句真实通过。
set +e
TASK_PLANNER_STEP_BASELINE_ENFORCE=enforce \
TASK_PLANNER_ALIGN_ANCHOR_ENFORCE=enforce \
TASK_PLANNER_GIT_BASELINE_ENFORCE=warn \
TASK_PLANNER_BUILTIN_ENFORCE=off \
  bash "$DEPLOYED/scripts/check-complete.sh" "$FIXTURE/task_plan.md" \
  > "$TMP/rt.out" 2> "$TMP/rt.err"
rt_rc=$?
set -e

rt_failed="$(grep -Fc 'STEP-BASELINE GATE FAILED' "$TMP/rt.err" || true)"
rt_passed="$(grep -Fc 'STEP-BASELINE GATE PASSED' "$TMP/rt.err" || true)"
rt_missed="$(grep -Fc 'MISSING:' "$TMP/rt.err" || true)"
rt_align="$(grep -Fc 'ALIGN-ANCHOR GATE PASSED' "$TMP/rt.err" || true)"
echo "[rt] rc=$rt_rc FAILED行数=$rt_failed PASSED行数=$rt_passed MISSING警告行数=$rt_missed ALIGN_PASSED行数=$rt_align"
grep -F 'STEP-BASELINE GATE' "$TMP/rt.err" | grep -Fv 'MISSING:' | head -3 || true
grep -F 'ALIGN-ANCHOR GATE' "$TMP/rt.err" | head -3 || true
if [ "$rt_failed" -eq 0 ] && [ "$rt_passed" -ge 1 ] && [ "$rt_align" -ge 1 ]; then
  pass "T-rt" "部署形态实跑双门 PASSED（STEP-BASELINE 无 FAILED；ALIGN-ANCHOR enforce 真实通过）"
else
  fail "T-rt" "FAILED=$rt_failed PASSED=$rt_passed stderr尾部=$(tail -5 "$TMP/rt.err" | tr '\n' '|')"
fi

summary
