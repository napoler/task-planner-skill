#!/usr/bin/env bash
# selftest-temp-hygiene.sh — check-temp-hygiene.sh + git-baseline SKIP-TEMP 回归
#
# [2026-12-01 task-temp-hygiene-memory-boundary-20261201] What: 覆盖临时后缀污染检测、
#   tmp/ 豁免、固化载体面 tmp 落点检测、[test] 豁免、git-baseline commit SKIP-TEMP。
# Why: 用户 2026-12-01 显式要求“临时文件全进 tmp/、固化必须落持久载体、规则不进 memory”；
#   本脚本锁定机器门行为，防止回归为静默污染/伪固化。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$SCRIPT_DIR/check-temp-hygiene.sh"
GB="$SCRIPT_DIR/git-baseline.sh"
REGISTRY="$CORE_SCRIPTS/selftest-registry.tsv"
T="$(mktemp -d /tmp/selftest-temp-hygiene.XXXXXX)" || exit 2
trap 'rm -rf -- "$T"' EXIT

PASS=0
FAIL=0

ok() { PASS=$((PASS + 1)); echo "[PASS] $1"; }
bad() { FAIL=$((FAIL + 1)); echo "[FAIL] $1"; [ -n "${OUT:-}" ] && printf '%s\n' "$OUT" | sed 's/^/  | /'; }
run() { OUT="$("$@" 2>&1)"; RC=$?; }

mk_repo() {
  local name="$1"
  local base="$T/$name"
  mkdir -p "$base/repo/plans/p1"
  git init -q "$base/repo"
  git -C "$base/repo" config user.name "selftest"
  git -C "$base/repo" config user.email "selftest@localhost"
  # /tmp/ 根锚定：只忽略仓库根 tmp/，避免误忽略 src/tmp 等合法子目录
  printf '/tmp/\n' > "$base/repo/.gitignore"
  printf 'base\n' > "$base/repo/keep.txt"
  git -C "$base/repo" add -A
  git -C "$base/repo" commit -qm "init"
  cat > "$base/repo/plans/p1/task_plan.md" <<'MD'
# Task Plan
## Goal
fixture
MD
  cat > "$base/repo/plans/p1/verification.md" <<'MD'
# Verification
MD
  cat > "$base/repo/plans/p1/progress.md" <<'MD'
# Progress
MD
  printf '%s\n' "$base"
}

# ── T1：tracked/staged 临时文件 → FAIL；unstage 后 PASS ─────────────────────
# 语义：ignored 未跟踪临时文件不会进提交=PASS；tracked/staged=风险=FAIL。
{
  B="$(mk_repo t1)"
  printf 'tmp\n' > "$B/repo/a.tmp"
  git -C "$B/repo" add -f a.tmp >/dev/null 2>&1
  run bash "$CHECK" "$B/repo/plans/p1"
  if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q '\[temp-hygiene\] FAIL'; then
    git -C "$B/repo" rm --cached -f a.tmp >/dev/null 2>&1
    run bash "$CHECK" "$B/repo/plans/p1"
    if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[temp-hygiene\] PASS'; then
      ok "T1 tracked/staged a.tmp → FAIL；unstage 后 PASS"
    else
      bad "T1 unstage 后应 PASS (rc=$RC out=$OUT)"
    fi
  else
    bad "T1 tracked/staged a.tmp 应 FAIL (rc=$RC out=$OUT)"
  fi
}

# ── T2：tmp/ 下（含 tracked）→ check PASS；src/tmp/ 不是仓库根 tmp 豁免 ──────
{
  B="$(mk_repo t2)"
  mkdir -p "$B/repo/tmp"
  printf 'tmp\n' > "$B/repo/tmp/a.tmp"
  run bash "$CHECK" "$B/repo/plans/p1"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[temp-hygiene\] PASS'; then
    # 强制跟踪 repo-root tmp/ 下文件：仍应豁免
    git -C "$B/repo" add -f tmp/a.tmp >/dev/null 2>&1
    run bash "$CHECK" "$B/repo/plans/p1"
    if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[temp-hygiene\] PASS'; then
      ok "T2 repo-root tmp/（含 tracked）→ PASS；tmp 豁免有效"
    else
      bad "T2 tracked tmp/a.tmp 应 PASS (rc=$RC out=$OUT)"
    fi
  else
    bad "T2 tmp/a.tmp 应 PASS (rc=$RC out=$OUT)"
  fi
}

# ── T3：固化到 tmp/x.json → FAIL；[test] 豁免 → PASS ────────────────────────
{
  B="$(mk_repo t3)"
  cat > "$B/repo/plans/p1/task_plan.md" <<'MD'
# Task Plan
## Goal
fixture
## Deliverable
- 固化到 tmp/x.json
MD
  run bash "$CHECK" "$B/repo/plans/p1"
  if [ "$RC" -eq 1 ] && printf '%s\n' "$OUT" | grep -q 'carrier:'; then
    cat > "$B/repo/plans/p1/task_plan.md" <<'MD'
# Task Plan
## Goal
fixture
## Deliverable
- [test] 夹具 tmp/x.json
MD
    run bash "$CHECK" "$B/repo/plans/p1"
    if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[temp-hygiene\] PASS'; then
      ok "T3 固化到 tmp/x.json → FAIL；[test] 豁免 → PASS"
    else
      bad "T3 [test] 豁免后应 PASS (rc=$RC out=$OUT)"
    fi
  else
    bad "T3 固化到 tmp/x.json 应 FAIL (rc=$RC out=$OUT)"
  fi
}

# ── T4：a.tmp + keep.txt 修改 → commit 只含 keep.txt，输出含 SKIP-TEMP ──────
{
  B="$(mk_repo t4)"
  cat > "$B/repo/plans/p1/plan-state.json" <<'JSON'
{
  "schema_version": 1,
  "task_id": "TASK-TMP-HYGIENE-001",
  "plan_tier": "mini",
  "execution_lane": "L0",
  "created_at": "2026-12-01T00:00:00Z",
  "updated_at": "2026-12-01T00:00:00Z",
  "requirements": [],
  "goals": [],
  "vcs": [],
  "phases": [
    {"id":"P1","status":"pending","s_units":[],"v_checks":[],"tags":[],"name":"Phase 1","started":""}
  ],
  "findings": [],
  "audits": [],
  "delegations": [],
  "tags": [],
  "config": {
    "scope_files": ["keep.txt", "a.tmp"]
  }
}
JSON
  printf 'changed\n' > "$B/repo/keep.txt"
  printf 'tmp\n' > "$B/repo/a.tmp"
  run bash "$GB" commit "$B/repo/plans/p1" --label "phase-1" --repo "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q 'SKIP-TEMP'; then
    # keep.txt should be in HEAD commit, a.tmp should NOT
    if git -C "$B/repo" show --name-only --format='' HEAD | grep -qx 'keep.txt'; then
      if git -C "$B/repo" show --name-only --format='' HEAD | grep -qx 'a.tmp'; then
        OUT="$OUT"$'\n'"a.tmp unexpectedly committed"
        bad "T4 commit 只含 keep.txt，输出含 SKIP-TEMP"
      else
        ok "T4 commit 只含 keep.txt，输出含 SKIP-TEMP"
      fi
    else
      OUT="$OUT"$'\n'"keep.txt not in HEAD"
      bad "T4 commit 只含 keep.txt，输出含 SKIP-TEMP"
    fi
  else
    bad "T4 commit 应 rc=0 且含 SKIP-TEMP (rc=$RC out=$OUT)"
  fi
}

# ── T5：脚本存在于 scripts/ 且 registry 行存在，且 4 列非空 ──────────────────
{
  if [ -f "$SCRIPT_DIR/check-temp-hygiene.sh" ] && [ -f "$SCRIPT_DIR/selftest-temp-hygiene.sh" ]; then
    reg_line="$(grep '^selftest-temp-hygiene.sh	' "$REGISTRY" | head -n1 || true)"
    if [ -n "$reg_line" ]; then
      col_count="$(printf '%s' "$reg_line" | awk -F'\t' '{print NF}')"
      c1="$(printf '%s' "$reg_line" | awk -F'\t' '{print $1}')"
      c2="$(printf '%s' "$reg_line" | awk -F'\t' '{print $2}')"
      c3="$(printf '%s' "$reg_line" | awk -F'\t' '{print $3}')"
      c4="$(printf '%s' "$reg_line" | awk -F'\t' '{print $4}')"
      if [ "$col_count" -ge 4 ] && [ -n "$c1" ] && [ -n "$c2" ] && [ -n "$c3" ] && [ -n "$c4" ]; then
        ok "T5 脚本存在且 registry 行 4 列非空"
      else
        OUT="registry cols bad: count=$col_count line=$reg_line"
        bad "T5 脚本存在且 registry 行 4 列非空"
      fi
    else
      OUT="registry missing selftest-temp-hygiene.sh"
      bad "T5 脚本存在且 registry 行 4 列非空"
    fi
  else
    OUT="missing check-temp-hygiene.sh or selftest-temp-hygiene.sh in $SCRIPT_DIR"
    bad "T5 脚本存在且 registry 行 4 列非空"
  fi
}

# ── T6：表格行豁免，真实正文违规仍检出 ─────────────────────────────────────
{
  B="$(mk_repo t6)"
  cat > "$B/repo/plans/p1/task_plan.md" <<'MD'
# Task Plan
## Goal
fixture
| VC2 | 固化路径指向 tmp 时失败 | check FAIL |
| NOTE | Deliverable 固化到 tmp/x | 表格不报 |
- 示例输出 `[temp-hygiene] FAIL 固化面: x tmp/x.json`
- 固化到 tmp/x.json
MD
  run bash "$CHECK" "$B/repo/plans/p1"
  if [ "$RC" -eq 1 ]; then
    carrier_count="$(printf '%s\n' "$OUT" | grep -c 'carrier:')"
    if [ "$carrier_count" -eq 1 ] && printf '%s\n' "$OUT" | grep -q '固化到 tmp/x.json'; then
      if printf '%s\n' "$OUT" | grep -q 'VC2\|NOTE'; then
        OUT="$OUT"$'\n'"table row should be skipped"
        bad "T6 表格行豁免，真实正文违规仍检出"
      elif printf '%s\n' "$OUT" | grep -Fq '[temp-hygiene] FAIL 固化面'; then
        OUT="$OUT"$'\n'"self-reference example row should be skipped"
        bad "T6 表格行豁免，真实正文违规仍检出"
      else
        ok "T6 表格行豁免，真实正文违规仍检出"
      fi
    else
      OUT="$OUT"$'\n'"carrier_count=$carrier_count"
      bad "T6 表格行豁免，真实正文违规仍检出"
    fi
  else
    bad "T6 应 FAIL (rc=$RC out=$OUT)"
  fi
}

# ── T7：git-baseline commit 不提交 tmp/x.tmp（含 ./ 归一化场景）──────────────
{
  B="$(mk_repo t7)"
  cat > "$B/repo/plans/p1/plan-state.json" <<'JSON'
{
  "schema_version": 1,
  "task_id": "TASK-TMP-HYGIENE-007",
  "plan_tier": "mini",
  "execution_lane": "L0",
  "created_at": "2026-12-01T00:00:00Z",
  "updated_at": "2026-12-01T00:00:00Z",
  "requirements": [],
  "goals": [],
  "vcs": [],
  "phases": [
    {"id":"P1","status":"pending","s_units":[],"v_checks":[],"tags":[],"name":"Phase 1","started":""}
  ],
  "findings": [],
  "audits": [],
  "delegations": [],
  "tags": [],
  "config": {
    "scope_files": ["keep.txt", "tmp/x.tmp", "./tmp/x.tmp"]
  }
}
JSON
  printf 'changed\n' > "$B/repo/keep.txt"
  mkdir -p "$B/repo/tmp"
  printf 'tmp\n' > "$B/repo/tmp/x.tmp"
  git -C "$B/repo" add -f tmp/x.tmp >/dev/null 2>&1  # tmp/ ignored, force-add so status sees it
  run bash "$GB" commit "$B/repo/plans/p1" --label "phase-1" --repo "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q 'SKIP-TEMP n=1'; then
    if git -C "$B/repo" show --name-only --format='' HEAD | grep -qx 'tmp/x.tmp'; then
      OUT="$OUT"$'\n'"tmp/x.tmp unexpectedly committed"
      bad "T7 tmp/x.tmp 应被跳过且 SKIP-TEMP n=1"
    else
      ok "T7 tmp/x.tmp 应被跳过且 SKIP-TEMP n=1"
    fi
  else
    bad "T7 应 rc=0 且含 SKIP-TEMP n=1 (rc=$RC out=$OUT)"
  fi
}

# ── T8：src/tmp/x.py（非仓库根 tmp）不得被跳过 ───────────────────────────────
{
  B="$(mk_repo t8)"
  cat > "$B/repo/plans/p1/plan-state.json" <<'JSON'
{
  "schema_version": 1,
  "task_id": "TASK-TMP-HYGIENE-008",
  "plan_tier": "mini",
  "execution_lane": "L0",
  "created_at": "2026-12-01T00:00:00Z",
  "updated_at": "2026-12-01T00:00:00Z",
  "requirements": [],
  "goals": [],
  "vcs": [],
  "phases": [
    {"id":"P1","status":"pending","s_units":[],"v_checks":[],"tags":[],"name":"Phase 1","started":""}
  ],
  "findings": [],
  "audits": [],
  "delegations": [],
  "tags": [],
  "config": {
    "scope_files": ["src/tmp/x.py"]
  }
}
JSON
  mkdir -p "$B/repo/src/tmp"
  printf 'print(1)\n' > "$B/repo/src/tmp/x.py"
  run bash "$GB" commit "$B/repo/plans/p1" --label "phase-1" --repo "$B/repo"
  if [ "$RC" -eq 0 ]; then
    if git -C "$B/repo" show --name-only --format='' HEAD | grep -qx 'src/tmp/x.py'; then
      if printf '%s\n' "$OUT" | grep -q 'SKIP-TEMP'; then
        OUT="$OUT"$'\n'"src/tmp/x.py should not trigger SKIP-TEMP"
        bad "T8 src/tmp/x.py 不应被跳过"
      else
        ok "T8 src/tmp/x.py 不应被跳过"
      fi
    else
      OUT="$OUT"$'\n'"src/tmp/x.py not committed"
      bad "T8 src/tmp/x.py 不应被跳过"
    fi
  else
    bad "T8 应 rc=0 (rc=$RC out=$OUT)"
  fi
}

echo "PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
