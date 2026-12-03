#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$SCRIPT_DIR/.."
SKILLS_ROOT="$SKILL_ROOT/.."

PASS=0
FAIL=0
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

pass() { PASS=$((PASS + 1)); echo "[PASS] $1 $2"; }
fail() { FAIL=$((FAIL + 1)); echo "[FAIL] $1 $2"; }

REG="$SKILL_ROOT/config/step-baseline-registry.tsv"
GATE_SRC="$SKILL_ROOT/scripts/check-complete.sh"
# [2026-12-04 task-gate-fix-20261203-f R1-4] P5 合并后 step_baseline_gate 定义在 lib/cc-main-gates.sh，
#   自包含可 sed 抽取 source。GATE_SRC 指向实际承载文件（fallback 主文件保持兼容）。
if ! grep -qF 'STEP-BASELINE GATE FN BEGIN' "$GATE_SRC" 2>/dev/null; then
  for _cc_lib in "$SCRIPT_DIR"/lib/cc-*.sh; do
    if grep -qF 'STEP-BASELINE GATE FN BEGIN' "$_cc_lib" 2>/dev/null; then GATE_SRC="$_cc_lib"; break; fi
  done
fi

# SB-01 注册表一致性：注册表存在；数据行（非 # 开头）=34；每行>=3列；
# 仓库模式下每行顶层或 src_path 至少一个可解析（运行时加载恒为顶层，src_path 仅仓库权威源回退）。
sb01_ok=1
if [ ! -f "$REG" ]; then
  fail "SB-01" "注册表不存在: $REG"
  sb01_ok=0
else
  rows="$(grep -vc '^#' "$REG")"
  data_rows=()
  bad_cols=()
  missing_files=()
  while IFS=$'\t' read -r name kind hint src; do
    case "$name" in ''|'#'*) continue ;; esac
    data_rows+=("$name")
    if [ -z "$kind" ] || [ -z "${hint+x}" ]; then
      bad_cols+=("$name")
    fi
    top="$SKILLS_ROOT/$name/SKILL.md"
    src_md=""
    [ -n "$src" ] && [ "$src" != "-" ] && src_md="$SKILLS_ROOT/$src"
    if [ ! -f "$top" ] && { [ -z "$src_md" ] || [ ! -f "$src_md" ]; }; then
      missing_files+=("$name:top_or_src")
    fi
  done < "$REG"
  row_count=${#data_rows[@]}
  if [ "$rows" -ne 34 ] || [ "$row_count" -ne 34 ]; then
    fail "SB-01" "数据行数=$rows (期望=34, 实际rows=$row_count)"
    sb01_ok=0
  fi
  if [ ${#bad_cols[@]} -ne 0 ]; then
    fail "SB-01" "列数异常(<3列): ${bad_cols[*]} (rows=$row_count)"
    sb01_ok=0
  fi
  if [ ${#missing_files[@]} -ne 0 ]; then
    fail "SB-01" "顶层或src_path均不可解析: ${missing_files[*]} (rows=$row_count)"
    sb01_ok=0
  fi
  if [ "$sb01_ok" -eq 1 ]; then
    pass "SB-01" "注册表存在, 数据行=$rows (期望=34), >=3列完整, 顶层或src_path均可解析"
  fi
fi

# SB-02 四锚齐备：逐注册项按运行时身份解析（顶层优先，仓库模式可 src_path 回退）grep 四个锚词；输出命中计数==rows。
sb02_ok=1
hit_count=0
anchors=("交付前必要步骤" "一致性/对齐核查" "验证实跑" "收口登记")
sb02_rows="$(grep -vc '^#' "$REG" 2>/dev/null || echo 0)"
sb02_repo_mode=0
{ [ -e "$SKILLS_ROOT/../.git" ] && sb02_repo_mode=1; }
while IFS=$'\t' read -r name kind hint src; do
  case "$name" in ''|'#'*) continue ;; esac
  md="$SKILLS_ROOT/$name/SKILL.md"
  if [ ! -f "$md" ] && [ "$sb02_repo_mode" = 1 ] && [ -n "$src" ] && [ "$src" != "-" ] && [ -f "$SKILLS_ROOT/$src" ]; then
    md="$SKILLS_ROOT/$src"
  fi
  all_hit=1
  for a in "${anchors[@]}"; do
    if ! grep -Fq "$a" "$md" 2>/dev/null; then
      fail "SB-02" "缺锚 $name:$a (file=$md)"
      sb02_ok=0
      all_hit=0
    fi
  done
  if [ "$all_hit" -eq 1 ]; then
    hit_count=$((hit_count + 1))
  fi
done < "$REG"
if [ "$sb02_ok" -eq 1 ] && [ "$hit_count" -eq "$sb02_rows" ]; then
  pass "SB-02" "四锚齐备, 命中计数=$hit_count/$sb02_rows"
else
  if [ "$sb02_ok" -eq 1 ]; then
    fail "SB-02" "命中计数=$hit_count (期望$sb02_rows)"
  fi
fi

# SB-03 门实跑 PASS：sed 抽取 source 后 step_baseline_gate enforce "$SKILL_ROOT" rc=0 且输出含 STEP-BASELINE GATE PASSED
sed -n '/STEP-BASELINE GATE FN BEGIN/,/STEP-BASELINE GATE FN END/p' "$GATE_SRC" > "$TMP/gate.sh"
# shellcheck source=/dev/null
source "$TMP/gate.sh"
set +e
sb03_out="$(step_baseline_gate enforce "$SKILL_ROOT" 2>&1)"
sb03_rc=$?
set -e
if [ "$sb03_rc" -eq 0 ] && printf '%s' "$sb03_out" | grep -Fq "STEP-BASELINE GATE PASSED"; then
  pass "SB-03" "enforce rc=0 且输出含 STEP-BASELINE GATE PASSED"
else
  fail "SB-03" "rc=$sb03_rc output=$(printf '%s' "$sb03_out" | tr '\n' '|')"
fi

# SB-04 mutation 判别：造夹具删掉含「一致性/对齐核查」的行 → enforce 必须 rc≠0
# 夹具布局模拟真实结构：fixture_root 作为 skill_root，skills_root=fixture_root/..，
# md=skills_root/<name>/SKILL.md，因此把技能放在 $TMP/fx/skills/<name>/SKILL.md，
# skill_root 设为 $TMP/fx/skills/task-planner（与真实 skills/task-planner 同构）。
mut_skill="context-corrector"
FX_ROOT="$TMP/fx/skills/task-planner"
mkdir -p "$FX_ROOT/config" "$TMP/fx/skills/$mut_skill"
cp "$SKILLS_ROOT/$mut_skill/SKILL.md" "$TMP/fx/skills/$mut_skill/SKILL.md"
sed -i '/一致性\/对齐核查/d' "$TMP/fx/skills/$mut_skill/SKILL.md"
printf '%s\t%s\t%s\t%s\n' "$mut_skill" "exec" "-" "-" > "$FX_ROOT/config/step-baseline-registry.tsv"
set +e
sb04_out="$(step_baseline_gate enforce "$FX_ROOT" 2>&1)"
sb04_rc=$?
set -e
if [ "$sb04_rc" -ne 0 ]; then
  pass "SB-04" "mutation 夹具 enforce rc=$sb04_rc (非0), 缺锚被阻断"
else
  fail "SB-04" "mutation 夹具 enforce rc=0 (期望非0) output=$(printf '%s' "$sb04_out" | tr '\n' '|')"
fi

# SB-05 档位：同一 mutation 夹具下 warn rc=0 且 stderr 含 WARNING；off rc=0；补回锚后 enforce rc=0
set +e
sb05_warn_out="$(step_baseline_gate warn "$FX_ROOT" 2>&1)"
sb05_warn_rc=$?
sb05_off_out="$(step_baseline_gate off "$FX_ROOT" 2>&1)"
sb05_off_rc=$?
set -e
sb05_ok=1
if [ "$sb05_warn_rc" -ne 0 ] || ! printf '%s' "$sb05_warn_out" | grep -Fq "WARNING"; then
  fail "SB-05" "warn 档异常 rc=$sb05_warn_rc output=$(printf '%s' "$sb05_warn_out" | tr '\n' '|')"
  sb05_ok=0
fi
if [ "$sb05_off_rc" -ne 0 ]; then
  fail "SB-05" "off 档异常 rc=$sb05_off_rc output=$(printf '%s' "$sb05_off_out" | tr '\n' '|')"
  sb05_ok=0
fi
# 补回锚
cp "$SKILLS_ROOT/$mut_skill/SKILL.md" "$TMP/fx/skills/$mut_skill/SKILL.md"
set +e
sb05_fix_out="$(step_baseline_gate enforce "$FX_ROOT" 2>&1)"
sb05_fix_rc=$?
set -e
if [ "$sb05_fix_rc" -ne 0 ]; then
  fail "SB-05" "补锚后 enforce rc=$sb05_fix_rc (期望0) output=$(printf '%s' "$sb05_fix_out" | tr '\n' '|')"
  sb05_ok=0
fi
if [ "$sb05_ok" -eq 1 ]; then
  pass "SB-05" "warn rc=0+WARNING, off rc=0, 补锚后 enforce rc=0"
fi

# SB-06 缺失容错：注册表文件整体缺失 → enforce rc=1；部署模式不存在技能名由 SB-07 覆盖，仓库模式由 SB-07d 覆盖
NOREG_ROOT="$TMP/noreg/skills/task-planner"
mkdir -p "$NOREG_ROOT/config"
set +e
sb06_noreg_out="$(step_baseline_gate enforce "$NOREG_ROOT" 2>&1)"
sb06_noreg_rc=$?
set -e
if [ "$sb06_noreg_rc" -eq 1 ]; then
  pass "SB-06" "注册表缺失 enforce rc=1"
else
  fail "SB-06" "注册表缺失 enforce rc=$sb06_noreg_rc (期望1) output=$(printf '%s' "$sb06_noreg_out" | tr '\n' '|')"
fi

# SB-07 加载路径口径判别（双向夹具，全部在 $TMP 内，不写仓库）
# 语义：顶层 skills/<name>/SKILL.md=运行时唯一身份；源码回退仅告警；安装完整性由 verify.sh 把关（门不静默通过非加载路径）
# a) 顶层与源码均缺：注册表一行 foo → enforce rc=0（不阻断）且含 MISSING:foo
# b) 同夹具补顶层 foo/SKILL.md（含四锚）→ enforce rc=0 且含 PASSED
# c) 仓库模式回退：有 .git，顶层 foo/bar 缺失但 src_path 嵌套 SKILL.md 含四锚 → enforce rc=0 且 stderr 含「源码回退」
# d) 反向：src 也不存在 → enforce rc=0（WARN）且输出含 MISSING:bar
sb07_ok=1

# a) 部署模式缺顶层
DEP_ROOT="$TMP/dep/skills/task-planner"
mkdir -p "$DEP_ROOT/config" "$DEP_ROOT/scripts" "$TMP/dep/skills"
# 不建 .git；不建 foo/SKILL.md
printf '%s\t%s\t%s\t%s\n' "foo" "exec" "-" "-" > "$DEP_ROOT/config/step-baseline-registry.tsv"
set +e
sb07a_out="$(step_baseline_gate enforce "$DEP_ROOT" 2>&1)"
sb07a_rc=$?
set -e
if [ "$sb07a_rc" -ne 0 ] || ! printf '%s' "$sb07a_out" | grep -Fq "MISSING:foo"; then
  fail "SB-07a" "顶层与源码均缺应 rc=0+MISSING:foo(WARN), 实际 rc=$sb07a_rc output=$(printf '%s' "$sb07a_out" | tr '\n' '|')"
  sb07_ok=0
else
  pass "SB-07a" "顶层与源码均缺 enforce rc=$sb07a_rc 且含 MISSING:foo（不阻断，交 verify.sh 把关）"
fi

# b) 补顶层 foo/SKILL.md 含四锚 → rc=0 且 PASSED
mkdir -p "$TMP/dep/skills/foo"
cat > "$TMP/dep/skills/foo/SKILL.md" <<'MD'
# foo
## 交付前必要步骤
## 一致性/对齐核查
## 验证实跑
## 收口登记
MD
set +e
sb07b_out="$(step_baseline_gate enforce "$DEP_ROOT" 2>&1)"
sb07b_rc=$?
set -e
if [ "$sb07b_rc" -ne 0 ] || ! printf '%s' "$sb07b_out" | grep -Fq "STEP-BASELINE GATE PASSED"; then
  fail "SB-07b" "补顶层四锚后应 rc=0+PASSED, 实际 rc=$sb07b_rc output=$(printf '%s' "$sb07b_out" | tr '\n' '|')"
  sb07_ok=0
else
  pass "SB-07b" "补顶层四锚后 enforce rc=0 且含 PASSED"
fi

# c) 仓库模式回退：.git 存在，顶层缺失，src_path 嵌套有四锚
REPO_ROOT="$TMP/repo/skills/task-planner"
mkdir -p "$REPO_ROOT/config" "$TMP/repo/skills/task-planner/review-library/bar"
: > "$TMP/repo/.git"
cat > "$TMP/repo/skills/task-planner/review-library/bar/SKILL.md" <<'MD'
# bar
## 交付前必要步骤
## 一致性/对齐核查
## 验证实跑
## 收口登记
MD
printf '%s\t%s\t%s\t%s\n' "bar" "exec" "-" "task-planner/review-library/bar/SKILL.md" > "$REPO_ROOT/config/step-baseline-registry.tsv"
set +e
sb07c_out="$(step_baseline_gate enforce "$REPO_ROOT" 2>&1)"
sb07c_rc=$?
set -e
if [ "$sb07c_rc" -ne 0 ] || ! printf '%s' "$sb07c_out" | grep -Fq "源码回退"; then
  fail "SB-07c" "仓库模式回退应 rc=0+源码回退WARN, 实际 rc=$sb07c_rc output=$(printf '%s' "$sb07c_out" | tr '\n' '|')"
  sb07_ok=0
else
  pass "SB-07c" "仓库模式 src_path 回退 rc=0 且含 源码回退"
fi

# d) 反向：仓库模式 src 也不存在 → rc=0（WARN）且含 MISSING:bar
rm -f "$TMP/repo/skills/task-planner/review-library/bar/SKILL.md"
set +e
sb07d_out="$(step_baseline_gate enforce "$REPO_ROOT" 2>&1)"
sb07d_rc=$?
set -e
if [ "$sb07d_rc" -ne 0 ] || ! printf '%s' "$sb07d_out" | grep -Fq "MISSING:bar"; then
  fail "SB-07d" "仓库模式src缺失应 rc=0+MISSING:bar WARN, 实际 rc=$sb07d_rc output=$(printf '%s' "$sb07d_out" | tr '\n' '|')"
  sb07_ok=0
else
  pass "SB-07d" "仓库模式 src缺失 rc=0 且含 MISSING:bar"
fi

if [ "$sb07_ok" -eq 1 ]; then
  pass "SB-07" "加载路径口径全覆盖(a-d)：顶层优先/源码回退告警/双缺WARN/补顶层PASSED"
fi

echo "SUMMARY: $PASS passed / $FAIL failed"
# [2026-11-29 task-skill-step-baseline-20261129] 断言守卫要求机器可读计数锚（原仅 SUMMARY 行被判零断言假绿），补 Total 行不改判定逻辑。
echo "Total: $((PASS + FAIL)) PASS=$PASS FAIL=$FAIL"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
