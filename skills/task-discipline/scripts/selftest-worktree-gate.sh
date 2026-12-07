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
#     N-01     git 夹具 REQUIRED → 自动建树（rc=2 + 文案含已自动补全 + worktree 注册 + ledger 留痕）
#     N-02     同输入二触发 → 复用既有树不重建（worktree 数不变）
#     N-03     非 git 目标 → 提示词降级（rc=2 + allow-direct 兜底文案 + 无建树）
#     N-04     mutation（拆掉自动补全调用 → 建树行为消失，判别有效）
#
# Why:
#   判例 sess_c451b1bb：Write/Edit 被拦后改用 shell 落盘，原门只挂 Write/Edit，
#   shell 通道零覆盖。本测试把「换工具不改变判定」钉死；任何人删掉 Bash 通道或
#   把令牌校验收宽，必须 FAIL。
#
# 运行：bash scripts/selftest-worktree-gate.sh（任意 cwd 结果一致）
# 输出：逐行 PASS/FAIL + Total；全 PASS exit 0，否则 exit 1。

set -u

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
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

# git 夹具仓（供 N-01..04 主动补全面：主树内 PROTECTED 目标 → REQUIRED → 自动建树）
GREPO="$FIX/grepo"
mkdir -p "$GREPO"
(
  set -u
  cd "$GREPO"
  git init -q
  git config user.email t@e.com
  git config user.name t
  mkdir -p skills/demo
  echo x > skills/demo/SKILL.md
  git add -A
  git commit -qm init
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

# --- 主动补全面（2026-12-04 task-wtg-autoprovision-20261204）---
# N-01 REQUIRED → 自动建树 + 切树指引 + worktree 注册 + ledger 留痕
n01_out="$(bash "$GATE" --tool Write --file "$GREPO/skills/demo/SKILL.md" --cwd "$FIX" --plan-dir "$FIX/plans/task-x" 2>&1)"; n01_rc=$?
n01_wt="$GREPO/tmp/worktrees/task-x"
if [ "$n01_rc" -eq 2 ] \
   && printf '%s' "$n01_out" | grep -q '已自动补全 worktree' \
   && printf '%s' "$n01_out" | grep -qF "$n01_wt" \
   && git -C "$GREPO" worktree list --porcelain 2>/dev/null | grep -Fxq "worktree $n01_wt" \
   && [ -f "$FIX/plans/task-x/ledger-worktree.jsonl" ] \
   && grep -q '"event":"auto_provisioned"' "$FIX/plans/task-x/ledger-worktree.jsonl"; then
  ok "N-01-autoprovision" "REQUIRED→自动建树+切树指引+worktree 注册+ledger"
else
  bad "N-01-autoprovision" "rc=$n01_rc out=$(printf '%s' "$n01_out" | head -3 | tr '\n' ' ')"
fi

# N-02 同输入二触发 → 复用既有树不重建
n02_before="$(git -C "$GREPO" worktree list --porcelain 2>/dev/null | grep -c '^worktree ')"
n02_out="$(bash "$GATE" --tool Edit --file "$GREPO/skills/demo/SKILL.md" --cwd "$FIX" --plan-dir "$FIX/plans/task-x" 2>&1)"; n02_rc=$?
n02_after="$(git -C "$GREPO" worktree list --porcelain 2>/dev/null | grep -c '^worktree ')"
if [ "$n02_rc" -eq 2 ] \
   && printf '%s' "$n02_out" | grep -qF "$n01_wt" \
   && [ "$n02_before" -eq "$n02_after" ]; then
  ok "N-02-reuse" "同输入二触发→复用既有树不重建"
else
  bad "N-02-reuse" "rc=$n02_rc before=$n02_before after=$n02_after out=$(printf '%s' "$n02_out" | head -2 | tr '\n' ' ')"
fi

# N-03 非 git 目标 → 提示词降级（$FIX 非 git 仓，AGENTS.md=PROTECTED）
n03_out="$(bash "$GATE" --tool Write --file "$FIX/AGENTS.md" --cwd "$FIX" --plan-dir "$FIX/plans/task-x" 2>&1)"; n03_rc=$?
if [ "$n03_rc" -eq 2 ] \
   && printf '%s' "$n03_out" | grep -q '自动补全 worktree 未成功' \
   && printf '%s' "$n03_out" | grep -q 'allow-direct' \
   && printf '%s' "$n03_out" | grep -q '源码仓'; then
  ok "N-03-fallback" "非 git 目标→提示词降级（含 allow-direct 兜底+源码仓指引）"
else
  bad "N-03-fallback" "rc=$n03_rc out=$(printf '%s' "$n03_out" | head -3 | tr '\n' ' ')"
fi

# N-04 mutation：拆掉自动补全调用 → 建树行为消失（判别有效）
# 边界：mutant 必须与真门同目录（SCRIPT_DIR 解析 REQUIRED_CHECK），否则整门 fail-open 不触达目标段
MUT4="$SCRIPT_DIR/.mut4-gate-$$.sh"
trap 'rm -f "$MUT4" 2>/dev/null' EXIT
sed 's|_auto_provision "$_block_path" "$_block_cls"|:|' "$GATE" > "$MUT4"
n04_before="$(git -C "$GREPO" worktree list --porcelain 2>/dev/null | grep -c '^worktree ')"
bash "$MUT4" --tool Write --file "$GREPO/skills/demo/SKILL.md" --cwd "$FIX" --plan-dir "$FIX/plans/task-x" 2> "$FIX/n04.err"
n04_rc=$?
n04_after="$(git -C "$GREPO" worktree list --porcelain 2>/dev/null | grep -c '^worktree ')"
rm -f "$MUT4"
if [ "$n04_rc" -eq 0 ] \
   && ! grep -q '已自动补全' "$FIX/n04.err" \
   && [ "$n04_before" -eq "$n04_after" ]; then
  ok "N-04-mutation" "拆掉自动补全段→建树行为消失（判别有效）"
else
  bad "N-04-mutation" "rc=$n04_rc before=$n04_before after=$n04_after err=$(head -2 "$FIX/n04.err" 2>/dev/null | tr '\n' ' ')"
fi

# N-05 未注册 sid 且无 --plan-dir → 拦截保持（rc=2）且不建树
# （2026-12-07 task-slow-exec-fix-20261207：删 mtime 回退后无计划=拒绝推测建树；CR-r1 m-2 守护断言）
n05_before="$(git -C "$GREPO" worktree list --porcelain 2>/dev/null | grep -c '^worktree ')"
n05_out="$(bash "$GATE" --tool Write --file "$GREPO/skills/demo/SKILL.md" --cwd "$FIX" --sid nosuch-sess-00000000 2>&1)"; n05_rc=$?
n05_after="$(git -C "$GREPO" worktree list --porcelain 2>/dev/null | grep -c '^worktree ')"
if [ "$n05_rc" -eq 2 ] \
   && printf '%s' "$n05_out" | grep -q '拒绝按 mtime/时间戳推测任务建树' \
   && [ "$n05_before" -eq "$n05_after" ]; then
  ok "N-05-noreg" "未注册 sid→拦截保持且不建树（拒绝推测）"
else
  bad "N-05-noreg" "rc=$n05_rc before=$n05_before after=$n05_after out=$(printf '%s' "$n05_out" | head -3 | tr '\n' ' ')"
fi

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
