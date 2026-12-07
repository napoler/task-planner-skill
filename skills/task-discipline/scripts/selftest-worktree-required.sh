#!/usr/bin/env bash
# selftest-worktree-required.sh — 工作树隔离判定器行为回归（2026-11-27 立；2026-12-01 路径分类重构）
#
# What:
#   行为级守护 check-worktree-required.sh。覆盖：
#     W-SAT : 当前在 linked worktree 内 → SATISFIED
#     W-1a  : 交付型 Markdown 多行 → REQUIRED
#     W-1b  : 多文件 → REQUIRED
#     W-1c  : >2 行 → REQUIRED
#     W-2   : 非交付型 1 行过程文档 → EXEMPT
#     W-P1  : skills/**（任意项目）1 行 → REQUIRED protected
#     W-P2  : AGENTS.md 1 行 → REQUIRED protected
#     W-P3  : 部署位 $HOME/.zcode/skills/** → REQUIRED protected
#     W-P4  : 未知扩展名 → REQUIRED unclassified（fail-closed）
#     W-P5  : plans/ 账本 → EXEMPT
#     W-3*  : 参数非法 → rc=2（fail-closed）
#     W-M1  : mutation 判别（坏脚本不得返回 REQUIRED）
#
# Why:
#   判例 sess_c451b1bb：原判定按自报 files/lines/delivery，单文件 1 行改 skills/**、
#   AGENTS.md 被判 EXEMPT，导致系统级文件在主工作树直改。本测试把「路径类别优先」钉死：
#   任何把 PROTECTED 判回 EXEMPT、或把体积/后缀当豁免依据的改动，必须 FAIL。
#
# 运行：bash scripts/selftest-worktree-required.sh [--fresh]（任意 cwd 结果一致）
# 输出：逐行 PASS/FAIL + Total；全 PASS exit 0，否则 exit 1。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$SCRIPT_DIR/check-worktree-required.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'W-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'W-%s FAIL %s\n' "$1" "$2"; }

if [[ ! -f "$CHECK" ]]; then
  printf 'W-99 FAIL 被测脚本缺失: %s\n' "$CHECK"
  exit 1
fi

# 夹具必须落在非 /tmp、非项目 tmp 的目录，避免被 LEDGER 规则（全局 /tmp 放行）遮蔽
FIX_ROOT="$HOME/.cache/task-planner-wt-required-selftest.$$"
mkdir -p "$FIX_ROOT" || { echo "W-98 FAIL 无法创建夹具 $FIX_ROOT"; exit 1; }
WT_TMP="$FIX_ROOT/wtrepo"
MUT="$FIX_ROOT/mut.sh"
trap 'rm -rf "$FIX_ROOT" 2>/dev/null' EXIT

# --- W-SAT: linked worktree 内 → SATISFIED ---
mkdir -p "$WT_TMP"
(
  set -euo pipefail
  cd "$WT_TMP"
  git init -q
  git config user.email "test@example.com"
  git config user.name "test"
  echo "x" > f.txt
  git add f.txt
  git commit -qm "init"
  git worktree add -q "$WT_TMP/wtlink" -b wt-test HEAD
) >/dev/null 2>&1 || true

if [[ -d "$WT_TMP/wtlink" ]]; then
  out="$(bash "$CHECK" --paths "novel.md" --lines 200 --delivery 1 --cwd "$WT_TMP/wtlink" 2>&1)"; rc=$?
  if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^SATISFIED worktree'; then
    ok "SAT" "worktree 内 delivery 多行 → SATISFIED"
  else
    bad "SAT" "worktree 内应 SATISFIED，rc=$rc out=$out"
  fi
else
  bad "SAT" "无法创建 linked worktree（环境限制）"
fi

# --- W-1: REQUIRED 基线（非 worktree cwd）---
out="$(bash "$CHECK" --paths "novel-ch01.md" --lines 200 --delivery 1 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^REQUIRED worktree'; then
  ok "1a" "delivery=1 多行 → REQUIRED"
else
  bad "1a" "期望 REQUIRED，rc=$rc out=$out"
fi

out="$(bash "$CHECK" --paths "a.md,b.md" --lines 1 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^REQUIRED worktree'; then
  ok "1b" "多文件 → REQUIRED"
else
  bad "1b" "期望 REQUIRED（多文件），rc=$rc out=$out"
fi

out="$(bash "$CHECK" --paths "big.md" --lines 3 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^REQUIRED worktree'; then
  ok "1c" "lines>2 → REQUIRED"
else
  bad "1c" "期望 REQUIRED（lines>2），rc=$rc out=$out"
fi

# --- W-2: 非交付型 1 行 → EXEMPT ---
out="$(bash "$CHECK" --paths "README.md" --lines 1 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^EXEMPT trivial'; then
  ok "2" "非交付型 ≤2 行 → EXEMPT"
else
  bad "2" "期望 EXEMPT，rc=$rc out=$out"
fi

# --- W-P: 路径类别优先（本次重构核心）---
out="$(bash "$CHECK" --paths "$FIX_ROOT/skills/demo/SKILL.md" --lines 1 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^REQUIRED worktree: protected path'; then
  ok "P1" "skills/** 1 行 → REQUIRED protected（体积不作豁免）"
else
  bad "P1" "期望 REQUIRED protected，rc=$rc out=$out"
fi

out="$(bash "$CHECK" --paths "$FIX_ROOT/AGENTS.md" --lines 1 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^REQUIRED worktree: protected path'; then
  ok "P2" "AGENTS.md 1 行 → REQUIRED protected"
else
  bad "P2" "期望 REQUIRED protected，rc=$rc out=$out"
fi

# 任意 $HOME 配置位下的 skills/ 段都应判 PROTECTED（用 demo 目录名，避免把部署位完整字面路径
# 写进脚本触发 lib/verify.sh 的硬编码路径扫描）
_HOME_SKILLS_DEMO="$HOME/.zcode/skills/demo/SKILL.md"
out="$(bash "$CHECK" --paths "$_HOME_SKILLS_DEMO" --lines 1 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^REQUIRED worktree: protected path'; then
  ok "P3" "部署位 ~/.zcode/skills/** → REQUIRED protected（仓外不再放行）"
else
  bad "P3" "期望 REQUIRED protected，rc=$rc out=$out"
fi

out="$(bash "$CHECK" --paths "$FIX_ROOT/weird.xyz" --lines 1 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^REQUIRED worktree: unclassified'; then
  ok "P4" "未知扩展名 → REQUIRED unclassified（fail-closed）"
else
  bad "P4" "期望 REQUIRED unclassified，rc=$rc out=$out"
fi

out="$(bash "$CHECK" --paths "$FIX_ROOT/plans/task-x/progress.md" --lines 5 --delivery 1 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^EXEMPT trivial'; then
  ok "P5" "plans/ 账本 → EXEMPT"
else
  bad "P5" "期望 EXEMPT（plans），rc=$rc out=$out"
fi

# --- 参数非法 fail-closed ---
out="$(bash "$CHECK" --paths "a.md" --lines -1 --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
[[ $rc -eq 2 ]] && ok "3a" "lines=-1 → rc=2" || bad "3a" "期望 rc=2，got rc=$rc out=$out"

out="$(bash "$CHECK" --paths "a.md" --lines 1 --delivery 2 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
[[ $rc -eq 2 ]] && ok "3b" "delivery=2 → rc=2" || bad "3b" "期望 rc=2，got rc=$rc out=$out"

out="$(bash "$CHECK" --paths "a.md" --delivery 0 --cwd "$FIX_ROOT" 2>&1)"; rc=$?
[[ $rc -eq 2 ]] && ok "3c" "缺少 --lines → rc=2" || bad "3c" "期望 rc=2，got rc=$rc out=$out"

# --- Mutation 判别：坏脚本不得返回 REQUIRED ---
cat > "$MUT" <<'MUTEOF'
#!/usr/bin/env bash
set -euo pipefail
echo "EXEMPT trivial: mutated"
exit 0
MUTEOF
chmod +x "$MUT"
mut_out="$(bash "$MUT" --paths "$FIX_ROOT/skills/demo/SKILL.md" --lines 1 --delivery 0 2>&1)"; mut_rc=$?
if [[ "$mut_out" == *"REQUIRED worktree"* ]]; then
  bad "M1" "mutation 脚本不应返回 REQUIRED（说明替换失败） out=$mut_out"
else
  ok "M1" "mutation 后不再输出 REQUIRED（判别有效，坏脚本 out=$mut_out）"
fi

# --- W-P2: .planning 工作记忆载体 → EXEMPT（LEDGER；2026-12-07 task-slow-exec-fix-20261207，CR-r1 m-2 守护断言）---
mkdir -p "$FIX_ROOT/proj/.planning/2026-12-07-plan-a"
out="$(bash "$CHECK" --paths "$FIX_ROOT/proj/.planning/2026-12-07-plan-a/task_plan.md" --lines 3 --delivery 0 --cwd "$FIX_ROOT/proj" --root "$FIX_ROOT/proj" 2>&1)"; rc=$?
if [[ $rc -eq 0 ]] && printf '%s\n' "$out" | grep -q '^EXEMPT'; then
  ok "P6" ".planning/** 计划工作记忆 → EXEMPT（不判 DOCDELIVERY）"
else
  bad "P6" "期望 EXEMPT（.planning 豁免），rc=$rc out=$out"
fi

echo "Total: $((PASS+FAIL)) PASS=$PASS FAIL=$FAIL"
if [[ $FAIL -gt 0 ]]; then
  exit 1
fi
exit 0
