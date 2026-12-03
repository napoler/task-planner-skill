#!/usr/bin/env bash
# selftest-git-commit.sh — git-baseline commit/recover + planctl phase-done git-commit gate 回归
#
# [2026-12-01 task-git-version-control] What: 覆盖真实提交、scope 过滤、NOCHANGE、recover 还原、
#   phase-done scope 脏阻断与 TASK_PLANNER_GIT_COMMIT_GATE=off 放行。
# Why: 用户反馈“改完不提交、git log 看不到、无法回滚”；本脚本锁定真实提交与恢复入口行为，
#   防止回归到影子提交或 scope 误伤。

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GB="$SCRIPT_DIR/git-baseline.sh"
PC="$SCRIPT_DIR/plan-commit.sh"
PLANCTL="$SCRIPT_DIR/planctl.py"
T="$(mktemp -d /tmp/selftest-git-commit.XXXXXX)" || exit 2
trap 'rm -rf -- "$T"' EXIT

PASS=0
FAIL=0

ok() { PASS=$((PASS + 1)); echo "[PASS] $1"; }
bad() { FAIL=$((FAIL + 1)); echo "[FAIL] $1"; [ -n "${OUT:-}" ] && printf '%s\n' "$OUT" | sed 's/^/  | /'; }

run() { OUT="$("$@" 2>&1)"; RC=$?; }

mk_fixture() {
  local name="$1"
  local base="$T/$name"
  mkdir -p "$base/repo" "$base/plan"
  git init -q "$base/repo"
  git -C "$base/repo" config user.name "selftest"
  git -C "$base/repo" config user.email "selftest@localhost"
  printf 'base\n' > "$base/repo/keep.txt"
  git -C "$base/repo" add -A
  git -C "$base/repo" commit -qm "init"
  cat > "$base/plan/plan-state.json" <<'JSON'
{
  "schema_version": 1,
  "task_id": "TASK-COMMIT-001",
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
    "scope_files": ["keep.txt"]
  }
}
JSON
  printf '%s\n' "$base"
}

# ── T1 commit 产生真实提交且 tag 存在 ─────────────────────────────────────────
{
  B="$(mk_fixture t1)"
  printf 'changed\n' > "$B/repo/keep.txt"
  run bash "$GB" commit "$B/plan" --label "phase-1" --repo "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '\[git-commit\] COMMIT '; then
    SHA="$(git -C "$B/repo" rev-parse HEAD)"
    SUBJ="$(git -C "$B/repo" log -1 --format=%s)"
    TAG="task/plan/001-phase-1"
    # task_id derived from plan dir basename "plan" in mk_fixture? check actual tag
    ACTUAL_TAG="$(git -C "$B/repo" tag --list 'task/*/*-phase-1' | head -n1)"
    if printf '%s' "$SUBJ" | grep -q '^wip('; then
      if [ -n "$ACTUAL_TAG" ] && git -C "$B/repo" rev-parse "$ACTUAL_TAG" >/dev/null 2>&1; then
        ok "T1 commit 产生真实提交且 tag 存在"
      else
        OUT="$OUT"$'\n'"missing tag for phase-1: $ACTUAL_TAG"
        bad "T1 commit 产生真实提交且 tag 存在"
      fi
    else
      OUT="$OUT"$'\n'"subject=$SUBJ"
      bad "T1 commit 产生真实提交且 tag 存在"
    fi
  else
    bad "T1 commit 产生真实提交且 tag 存在 (rc=$RC)"
  fi
}

# ── T2 scope 外文件不被提交 ───────────────────────────────────────────────────
{
  B="$(mk_fixture t2)"
  printf 'in-scope\n' > "$B/repo/keep.txt"
  printf 'out-scope\n' > "$B/repo/other.txt"
  run bash "$GB" commit "$B/plan" --label "scope-check" --repo "$B/repo"
  if [ "$RC" -eq 0 ]; then
    # keep.txt should be committed, other.txt should remain untracked and not in commit
    if git -C "$B/repo" ls-files --error-unmatch keep.txt >/dev/null 2>&1; then
      if git -C "$B/repo" show --name-only --format='' HEAD | grep -qx 'keep.txt'; then
        if git -C "$B/repo" show --name-only --format='' HEAD | grep -qx 'other.txt'; then
          OUT="$OUT"$'\n'"other.txt unexpectedly committed"
          bad "T2 scope 外文件不被提交"
        else
          if [ -f "$B/repo/other.txt" ] && git -C "$B/repo" status --porcelain -- other.txt | grep -q '??'; then
            ok "T2 scope 外文件不被提交"
          else
            OUT="$OUT"$'\n'"other.txt missing or not untracked"
            bad "T2 scope 外文件不被提交"
          fi
        fi
      else
        OUT="$OUT"$'\n'"keep.txt not in HEAD commit"
        bad "T2 scope 外文件不被提交"
      fi
    else
      OUT="$OUT"$'\n'"keep.txt not tracked"
      bad "T2 scope 外文件不被提交"
    fi
  else
    bad "T2 scope 外文件不被提交 (rc=$RC)"
  fi
}

# ── T3 无改动时 commit rc=0 且输出 NOCHANGE ───────────────────────────────────
{
  B="$(mk_fixture t3)"
  run bash "$GB" commit "$B/plan" --label "nochange" --repo "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q 'NOCHANGE'; then
    ok "T3 无改动时 commit rc=0 且输出 NOCHANGE"
  else
    bad "T3 无改动时 commit rc=0 且输出 NOCHANGE (rc=$RC)"
  fi
}

# ── T4 recover --list 输出 REAL 行；改坏文件后 restore 还原成功 ────────────────
{
  B="$(mk_fixture t4)"
  printf 'v1\n' > "$B/repo/keep.txt"
  run bash "$GB" commit "$B/plan" --label "v1" --repo "$B/repo"
  SHA1="$(git -C "$B/repo" rev-parse HEAD)"
  run bash "$GB" recover "$B/plan" --list --repo "$B/repo"
  if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '^REAL '; then
    printf 'broken\n' > "$B/repo/keep.txt"
    run bash "$GB" recover "$B/plan" --restore "$SHA1" --repo "$B/repo"
    if [ "$RC" -eq 0 ] && [ "$(cat "$B/repo/keep.txt")" = "v1" ]; then
      ok "T4 recover --list 输出 REAL 行且 restore 还原成功"
    else
      OUT="$OUT"$'\n'"content=$(cat "$B/repo/keep.txt")"
      bad "T4 recover --list 输出 REAL 行且 restore 还原成功 (restore rc=$RC)"
    fi
  else
    bad "T4 recover --list 输出 REAL 行且 restore 还原成功 (list rc=$RC)"
  fi
}

# ── T5 phase-done 在 scope 脏时 rc!=0 且 stderr 含 git-commit-gate；off 时 rc=0 ─
{
  B="$(mk_fixture t5)"
  printf 'dirty\n' > "$B/repo/keep.txt"
  # plan-dir is outside repo, so gate uses scope_files (keep.txt) relative to repo;
  # but we need planctl to find repo. Our implementation resolves repo from worktree_path or plan-dir git toplevel.
  # plan-dir is not in repo, so set worktree_path to repo.
  #
  # [2026-12-04 task-gate-fix-20261203-g] 夹具适配：phase-done 在 git-commit-gate 之前
  # 还有 builtin-step-gate（R1/B1/B10/B11，rc=3）。T5 语义只验证 git-commit-gate 的
  # 阻断/放行，故补齐最小 builtin 证据让执行流能到达 git-commit-gate；断言语义不变。
  python3 - "$B/plan/plan-state.json" "$B/repo" <<'PY'
import json, sys
p, repo = sys.argv[1], sys.argv[2]
d=json.load(open(p))
d.setdefault('config',{})['worktree_path']=repo
d.setdefault('config',{})['scope_files']=['keep.txt']
d.setdefault('actions',[]).append({
    "id":"A-R1-T5", "phase":"P1",
    "text":"开工前回顾（T5 fixture）"
})
open(p,'w').write(json.dumps(d, ensure_ascii=False, indent=2))
PY
  printf '[recheck] T5 fixture\n' > "$B/plan/progress.md"
  cat > "$B/plan/.git-baseline.json" <<'JSON'
{
  "baseline_sha": "fixture",
  "checkpoints": [{"at":"2026-12-01T00:00:00Z","label":"t5","sha":"fixture"}],
  "last_diff": {"at":"2026-12-01T00:00:00Z","unresolved":"0"}
}
JSON
  run env TASK_PLANNER_GIT_COMMIT_GATE=enforce python3 "$PLANCTL" phase-done --plan-dir "$B/plan" --id P1
  if [ "$RC" -ne 0 ] && printf '%s\n' "$OUT" | grep -q 'git-commit-gate'; then
    # off should pass
    run env TASK_PLANNER_GIT_COMMIT_GATE=off python3 "$PLANCTL" phase-done --plan-dir "$B/plan" --id P1
    if [ "$RC" -eq 0 ]; then
      ok "T5 phase-done scope 脏时阻断且 off 放行"
    else
      bad "T5 phase-done scope 脏时阻断且 off 放行 (off rc=$RC)"
    fi
  else
    bad "T5 phase-done scope 脏时阻断且 off 放行 (enforce rc=$RC)"
  fi
}

# ── T7 索引里他人 staged 的文件不被本任务提交（commit 必带 pathspec）────────────
{
  B="$(mk_fixture t7)"
  printf 'other\n' > "$B/repo/other.txt"
  git -C "$B/repo" add other.txt
  printf 'changed\n' > "$B/repo/keep.txt"
  run bash "$GB" commit "$B/plan" --label "phase-7" --repo "$B/repo"
  if [ "$RC" -eq 0 ]; then
    if git -C "$B/repo" show --pretty=format: --name-only HEAD | grep -qx 'other.txt'; then
      OUT="$OUT"$'\n'"other.txt leaked into task commit"
      bad "T7 索引中他人 staged 文件不被提交"
    elif git -C "$B/repo" diff --cached --name-only | grep -qx 'other.txt'; then
      ok "T7 索引中他人 staged 文件不被提交"
    else
      bad "T7 索引中他人 staged 文件不被提交 (staged other.txt lost)"
    fi
  else
    bad "T7 索引中他人 staged 文件不被提交 (rc=$RC)"
  fi
}

# ── T9 .history / .attest-cache 等机器自产物不入任务提交 ─────────────────────
{
  B="$(mk_fixture t9)"
  mkdir -p "$B/repo/plans" && mv "$B/plan" "$B/repo/plans/px"
  mkdir -p "$B/repo/plans/px/.history"
  printf '{"x":1}\n' > "$B/repo/plans/px/.history/plan-state-20261201T000000-01.json"
  printf 'n2\n' > "$B/repo/plans/px/notes.md"
  git -C "$B/repo" add -A >/dev/null 2>&1
  git -C "$B/repo" commit -qm "add plan" >/dev/null 2>&1
  printf 'dirty\n' > "$B/repo/plans/px/notes.md"
  printf '{"x":2}\n' > "$B/repo/plans/px/.history/plan-state-20261201T000001-01.json"
  run bash "$GB" commit "$B/repo/plans/px" --label "phase-9" --repo "$B/repo"
  if [ "$RC" -eq 0 ] && ! git -C "$B/repo" show --pretty=format: --name-only HEAD | grep -q '/.history/'; then
    ok "T9 .history 机器自产物不入任务提交"
  else
    OUT="$OUT"$'\n'"history leaked or commit failed"
    bad "T9 .history 机器自产物不入任务提交"
  fi
}

# ── T8 SessionStart carryover：过期 owner + 脏计划 → 自动真实提交 ─────────────
{
  B="$(mk_fixture t8)"
  SS="$SCRIPT_DIR/zcode-sessionstart.sh"
  # 把 plan 搬进 repo 的 plans/px，并造过期 owner + 脏改动
  mkdir -p "$B/repo/plans"
  mv "$B/plan" "$B/repo/plans/px"
  printf 'n1\n' > "$B/repo/plans/px/notes.md"
  git -C "$B/repo" add -A >/dev/null 2>&1
  git -C "$B/repo" commit -qm "add plan" >/dev/null 2>&1
  printf 'old-owner\n' > "$B/repo/plans/px/.session-owner"
  touch -d "2 days ago" "$B/repo/plans/px/.session-owner"
  printf 'dirty\n' > "$B/repo/plans/px/notes.md"
  if [ -f "$SS" ] && command -v node >/dev/null 2>&1; then
    OUT="$(cd "$B/repo" && printf '%s\n' '{"session_id":"newsid999"}' | bash "$SS" 2>&1)"
    RC=$?
    SUBJ="$(git -C "$B/repo" log -1 --format=%s)"
    if [ "$RC" -eq 0 ] && printf '%s' "$SUBJ" | grep -q '^wip(' && printf '%s' "$OUT" | grep -q 'git-carryover'; then
      ok "T8 SessionStart 对过期 owner 的遗留脏计划自动 carryover 提交"
    else
      bad "T8 SessionStart carryover (rc=$RC subj=$SUBJ)"
    fi
  else
    bad "T8 SessionStart carryover (missing node or script)"
  fi
}

# ── T10 branch-snapshot 零侵入整树快照到 wip 分支 ─────────────────────────────
{
  B="$(mk_fixture t10)"
  # 先补一个 tracked 文件并提交，便于造 2 个修改
  printf 'second\n' > "$B/repo/second.txt"
  git -C "$B/repo" add -A >/dev/null 2>&1
  git -C "$B/repo" commit -qm "second" >/dev/null 2>&1
  printf 'm1\n' > "$B/repo/keep.txt"
  printf 'm2\n' > "$B/repo/second.txt"
  printf 'u\n' > "$B/repo/untracked.txt"
  IDX_BEFORE="$(sha256sum "$B/repo/.git/index" | cut -d' ' -f1)"
  HEADF_BEFORE="$(sha256sum "$B/repo/.git/HEAD" | cut -d' ' -f1)"
  ST_BEFORE="$(GIT_OPTIONAL_LOCKS=0 git -C "$B/repo" status --porcelain -uall | sha256sum | cut -d' ' -f1)"
  run bash "$GB" branch-snapshot --all --branch wip/carryover/test-all --repo "$B/repo"
  IDX_AFTER="$(sha256sum "$B/repo/.git/index" | cut -d' ' -f1)"
  HEADF_AFTER="$(sha256sum "$B/repo/.git/HEAD" | cut -d' ' -f1)"
  ST_AFTER="$(GIT_OPTIONAL_LOCKS=0 git -C "$B/repo" status --porcelain -uall | sha256sum | cut -d' ' -f1)"
  if [ "$RC" -eq 0 ] && git -C "$B/repo" rev-parse --verify --quiet refs/heads/wip/carryover/test-all >/dev/null; then
    DIFFL="$(git -C "$B/repo" diff --name-only HEAD..wip/carryover/test-all)"
    if printf '%s\n' "$DIFFL" | grep -qx 'keep.txt' && printf '%s\n' "$DIFFL" | grep -qx 'second.txt' \
       && printf '%s\n' "$DIFFL" | grep -qx 'untracked.txt' \
       && [ "$IDX_BEFORE" = "$IDX_AFTER" ] && [ "$HEADF_BEFORE" = "$HEADF_AFTER" ] && [ "$ST_BEFORE" = "$ST_AFTER" ]; then
      ok "T10 branch-snapshot 零侵入快照（分支含 3 路径且 index/HEAD/status 不变）"
    else
      OUT="$OUT"$'\n'"diff=$DIFFL idx=$IDX_BEFORE/$IDX_AFTER head=$HEADF_BEFORE/$HEADF_AFTER st=$ST_BEFORE/$ST_AFTER"
      bad "T10 branch-snapshot 零侵入快照（分支含 3 路径且 index/HEAD/status 不变）"
    fi
  else
    bad "T10 branch-snapshot 零侵入快照（rc=$RC）"
  fi
  T10B="$B"
}

# ── T11 recover --list 列出 wip/carryover/* 分支（复用 T10 夹具） ──────────────
{
  if [ -n "${T10B:-}" ]; then
    run bash "$GB" recover "$T10B/plan" --list --repo "$T10B/repo"
    if [ "$RC" -eq 0 ] && printf '%s\n' "$OUT" | grep -q '^WIP wip/carryover/test-all'; then
      ok "T11 recover --list 列出 WIP 临时分支"
    else
      OUT="$OUT"$'\n'"list rc=$RC"
      bad "T11 recover --list 列出 WIP 临时分支"
    fi
  else
    bad "T11 recover --list 列出 WIP 临时分支 (T10 夹具缺失)"
  fi
}

# ── T12 SessionStart 活 owner 也不跳过 wip 快照且主分支 HEAD 不变 ──────────────
{
  B="$(mk_fixture t12)"
  SS="$SCRIPT_DIR/zcode-sessionstart.sh"
  mkdir -p "$B/repo/plans"
  mv "$B/plan" "$B/repo/plans/px"
  printf 'n1\n' > "$B/repo/plans/px/notes.md"
  git -C "$B/repo" add -A >/dev/null 2>&1
  git -C "$B/repo" commit -qm "add plan" >/dev/null 2>&1
  HEAD_BEFORE="$(git -C "$B/repo" rev-parse HEAD)"
  # owner 写「当前会话 sid」且 mtime=now（不过期）→ 第二段跳过主分支提交
  printf 'livesid12345' > "$B/repo/plans/px/.session-owner"
  printf 'dirty\n' > "$B/repo/plans/px/notes.md"
  if [ -f "$SS" ] && command -v node >/dev/null 2>&1; then
    OUT="$(cd "$B/repo" && printf '%s\n' '{"session_id":"livesid12345"}' | bash "$SS" 2>&1)"
    RC=$?
    HEAD_AFTER="$(git -C "$B/repo" rev-parse HEAD)"
    WIPREFS="$(git -C "$B/repo" for-each-ref --format='%(refname:short)' refs/heads/wip/carryover)"
    if [ "$RC" -eq 0 ] && [ "$HEAD_BEFORE" = "$HEAD_AFTER" ] \
       && printf '%s\n' "$WIPREFS" | grep -q '^wip/carryover/' \
       && printf '%s' "$OUT" | grep -q 'git-carryover'; then
      ok "T12 活 owner 时 SessionStart 仍落 wip 快照且主分支 HEAD 不变"
    else
      OUT="$OUT"$'\n'"head=$HEAD_BEFORE/$HEAD_AFTER wip=$WIPREFS"
      bad "T12 活 owner 时 SessionStart 仍落 wip 快照且主分支 HEAD 不变 (rc=$RC)"
    fi
  else
    bad "T12 活 owner 时 SessionStart 仍落 wip 快照且主分支 HEAD 不变 (missing node or script)"
  fi
}

# ── T13 UserPromptSubmit 在途快照：600s 节流 + 快照前进 ──────────────────────
# [2026-12-01 task-git-wip-prompt-20261201] 验收：脏树+旧 wip 分支 → 第一次 UPS 产出新快照；
#   立即第二次 UPS → 节流命中，分支 sha 不变；hook fail-open（退出码 0）且输出含 git-carryover。
{
  B="$(mk_fixture t13)"
  UPS="$SCRIPT_DIR/zcode-userpromptsubmit.sh"
  if [ -f "$UPS" ]; then
    mkdir -p "$B/repo/plans"
    mv "$B/plan" "$B/repo/plans/px"
    printf 'base\n' > "$B/repo/plans/px/notes.md"
    git -C "$B/repo" add -A >/dev/null 2>&1
    git -C "$B/repo" commit -qm "add plan" >/dev/null 2>&1

    # 造脏改动（UPS 只在有脏树时快照）
    printf 'dirty\n' > "$B/repo/plans/px/notes.md"
    printf 'untracked\n' > "$B/repo/untracked.txt"

    # 伪造 700 秒前的 wip 分支提交：先建分支，再 commit-tree 以旧时间重写 tip
    T13_SID="t13testsess01"
    T13_SID8="$(printf '%s' "$T13_SID" | cut -c1-8)"
    T13_BR="wip/carryover/$(date +%Y%m%d)-${T13_SID8}"
    run bash "$GB" branch-snapshot --all --branch "$T13_BR" --repo "$B/repo"
    if [ "$RC" -eq 0 ] && git -C "$B/repo" rev-parse --verify --quiet "refs/heads/$T13_BR" >/dev/null; then
      T13_OLD_SHA="$(git -C "$B/repo" rev-parse "refs/heads/$T13_BR")"
      T13_TREE="$(git -C "$B/repo" rev-parse "$T13_BR^{tree}")"
      T13_PARENT="$(git -C "$B/repo" rev-parse "$T13_OLD_SHA")"
      T13_OLD_EPOCH="$(( $(date +%s) - 700 ))"
      T13_AGED_SHA="$(GIT_AUTHOR_DATE="@${T13_OLD_EPOCH} +0000" GIT_COMMITTER_DATE="@${T13_OLD_EPOCH} +0000" \
        git -C "$B/repo" commit-tree "$T13_TREE" -p "$T13_PARENT" -m "wip-snapshot aged seed")"
      git -C "$B/repo" update-ref "refs/heads/$T13_BR" "$T13_AGED_SHA"

      # 第一次运行：应前进（分支 tip 变新）且退出码 0，输出含 git-carryover
      OUT1="$(cd "$B/repo" && printf '%s\n' "{\"session_id\":\"$T13_SID\",\"cwd\":\"$B/repo\"}" | bash "$UPS" 2>&1)"
      RC1=$?
      T13_SHA1="$(git -C "$B/repo" rev-parse "refs/heads/$T13_BR")"

      # 第二次运行：600s 节流命中，sha 不变
      OUT2="$(cd "$B/repo" && printf '%s\n' "{\"session_id\":\"$T13_SID\",\"cwd\":\"$B/repo\"}" | bash "$UPS" 2>&1)"
      RC2=$?
      T13_SHA2="$(git -C "$B/repo" rev-parse "refs/heads/$T13_BR")"

      if [ "$RC1" -eq 0 ] && [ "$RC2" -eq 0 ] \
         && [ "$T13_SHA1" != "$T13_AGED_SHA" ] \
         && [ "$T13_SHA2" = "$T13_SHA1" ] \
         && printf '%s' "$OUT1" | grep -q 'git-carryover'; then
        ok "T13 UPS 在途快照：首次前进+输出含 git-carryover，二次 600s 节流 sha 不变"
      else
        OUT="rc1=$RC1 rc2=$RC2 aged=$T13_AGED_SHA sha1=$T13_SHA1 sha2=$T13_SHA2"$'\n'"out1=$OUT1"$'\n'"out2=$OUT2"
        bad "T13 UPS 在途快照：首次前进+输出含 git-carryover，二次 600s 节流 sha 不变"
      fi
    else
      OUT="seed rc=$RC"
      bad "T13 UPS 在途快照：首次前进+输出含 git-carryover，二次 600s 节流 sha 不变 (seed failed)"
    fi
  else
    bad "T13 UPS 在途快照：首次前进+输出含 git-carryover，二次 600s 节流 sha 不变 (missing UPS script)"
  fi
}

# ── T6 清理由 trap 负责；此处校验夹具在 /tmp 下 ───────────────────────────────
{
  case "$T" in
    /tmp/*) ok "T6 夹具位于 /tmp 且由 trap 清理" ;;
    *) bad "T6 夹具位于 /tmp 且由 trap 清理 (T=$T)" ;;
  esac
}

echo "PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
