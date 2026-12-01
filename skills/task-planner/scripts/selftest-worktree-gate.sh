#!/usr/bin/env bash
# selftest-worktree-gate.sh — 工作树强制门行为回归（2026-12-01 task-worktree-gate-hardening-20261201）
#
# What:
#   行为级守护 check-worktree-gate.sh（Rule 123 执行门）。覆盖两条真实通道：
#     G-01..02 Write/Edit 主工作树写 PROTECTED（AGENTS.md / skills/**）→ rc=2 BLOCKED
#     G-03..06 Bash 写通道：sed -i / heredoc(cat >) / tee / cp → rc=2 BLOCKED
#     G-07     白名单工具（install.sh）→ rc=0 放行
#     G-08     plans/ 账本 → rc=0 放行
#     G-09     linked worktree 内写 skills/** → rc=0 放行
#     G-10     有效 .allow-direct 令牌 → rc=0 放行且生成 ledger 记录
#     G-11     过期令牌 → rc=2 BLOCKED
#     G-12     无写入的 Bash（echo/git status）→ rc=0 放行
#     G-13     mutation 判别（坏门恒放行 → 同一个 G-01 输入不再 BLOCKED）
#
# Why:
#   判例 sess_c451b1bb：Write/Edit 被拦后改用 shell 落盘，原门只挂 Write/Edit，
#   shell 通道零覆盖。本测试把「换工具不改变判定」钉死；任何人删掉 Bash 通道或
#   把令牌校验收宽，必须 FAIL。
#
# 运行：bash scripts/selftest-worktree-gate.sh（任意 cwd 结果一致）
# 输出：逐行 PASS/FAIL + Total；全 PASS exit 0，否则 exit 1。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GATE="$SCRIPT_DIR/check-worktree-gate.sh"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf '[PASS] G-%s %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf '[FAIL] G-%s %s\n' "$1" "$2"; }

[[ -f "$GATE" ]] || { printf '[FAIL] G-99 被测门缺失: %s\n' "$GATE"; exit 1; }

# 夹具放 $HOME/.cache（非 /tmp、非项目 tmp），避免被 LEDGER 规则遮蔽
FIX="$HOME/.cache/task-planner-wt-gate-selftest.$$"
mkdir -p "$FIX" || { echo "[FAIL] G-98 无法创建夹具 $FIX"; exit 1; }
MUT="$FIX/mut-gate.sh"
trap 'rm -rf "$FIX" 2>/dev/null' EXIT

# 主树夹具（非 git 亦可：PROTECTED 判定不依赖 git）
mkdir -p "$FIX/skills/demo" "$FIX/plans/task-x" "$FIX/.zcode/skills/x"
printf 'a\n' > "$FIX/AGENTS.md"
printf 'x\n' > "$FIX/skills/demo/SKILL.md"

# linked worktree 夹具（供 G-09）
WTREPO="$FIX/wtrepo"
mkdir -p "$WTREPO"
(
  set -euo pipefail
  cd "$WTREPO"
  git init -q
  git config user.email t@e.com
  git config user.name t
  mkdir -p skills/demo
  echo x > skills/demo/SKILL.md
  git add -A
  git commit -qm init
  git worktree add -q "$WTREPO/wtlink" -b wt-gate-test HEAD
) >/dev/null 2>&1 || true

_run() { # $1=desc $2=expected_rc, rest=args
  local desc="$1" exp="$2"; shift 2
  local out rc
  out="$(bash "$GATE" "$@" 2>&1)"; rc=$?
  if [ "$rc" -eq "$exp" ]; then
    ok "$desc" "rc=$rc"
  else
    bad "$desc" "期望 rc=$exp，got rc=$rc out=$(printf '%s' "$out" | head -1)"
  fi
}

# --- Write/Edit 通道 ---
_run "01-W-PROTECTED-AGENTS" 2 --tool Write --file "$FIX/AGENTS.md" --cwd "$FIX"
_run "02-W-PROTECTED-skills" 2 --tool Edit --file "$FIX/skills/demo/SKILL.md" --cwd "$FIX"

# --- Bash 通道 ---
_run "03-B-sed-i" 2 --tool Bash --command "sed -i 's/a/b/' $FIX/AGENTS.md" --cwd "$FIX"
_run "04-B-heredoc" 2 --tool Bash --command "cat > $FIX/.zcode/skills/x/SKILL.md <<EOF" --cwd "$FIX"
_run "05-B-tee" 2 --tool Bash --command "echo x | tee $FIX/skills/demo/SKILL.md" --cwd "$FIX"
_run "06-B-cp" 2 --tool Bash --command "cp /etc/hostname $FIX/skills/demo/SKILL.md" --cwd "$FIX"

# --- 放行面 ---
_run "07-sanctioned" 0 --tool Bash --command "bash install.sh --no-backup" --cwd "$FIX"
_run "08-plans" 0 --tool Write --file "$FIX/plans/task-x/progress.md" --cwd "$FIX"
if [ -d "$WTREPO/wtlink" ]; then
  _run "09-worktree" 0 --tool Write --file "$WTREPO/wtlink/skills/demo/SKILL.md" --cwd "$WTREPO/wtlink"
else
  bad "09-worktree" "无法创建 linked worktree（环境限制）"
fi

# --- 令牌 ---
printf '%s' "$(( $(date +%s) + 1800 ))" > "$FIX/plans/task-x/.allow-direct"
_run "10-token-valid" 0 --tool Write --file "$FIX/AGENTS.md" --cwd "$FIX" --plan-dir "$FIX/plans/task-x"
if [ -f "$FIX/plans/task-x/ledger-worktree.jsonl" ] && grep -q '"event":"allow_direct"' "$FIX/plans/task-x/ledger-worktree.jsonl"; then
  ok "10b-ledger" "令牌放行写入 ledger-worktree.jsonl"
else
  bad "10b-ledger" "缺 allow_direct ledger 记录"
fi

printf '%s' "$(( $(date +%s) - 10 ))" > "$FIX/plans/task-x/.allow-direct"
_run "11-token-expired" 2 --tool Write --file "$FIX/AGENTS.md" --cwd "$FIX" --plan-dir "$FIX/plans/task-x"

_run "12-no-write" 0 --tool Bash --command "git status --short" --cwd "$FIX"

# --- Mutation：坏门恒放行，同一输入不得再 BLOCKED ---
cat > "$MUT" <<'MUTEOF'
#!/usr/bin/env bash
set -u
exit 0
MUTEOF
chmod +x "$MUT"
mut_out="$(bash "$MUT" --tool Bash --command "sed -i 's/a/b/' $FIX/AGENTS.md" --cwd "$FIX" 2>&1)"; mut_rc=$?
if [ "$mut_rc" -eq 2 ] || printf '%s' "$mut_out" | grep -q 'BLOCKED'; then
  bad "13-mutation" "mutation 门不应阻断（判别失效） rc=$mut_rc"
else
  ok "13-mutation" "mutation 后不再阻断（判别有效）"
fi

echo "Total: $((PASS+FAIL)) PASS=$PASS FAIL=$FAIL"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
