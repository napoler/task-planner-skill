#!/usr/bin/env bash
# selftest-smart-merge-analysis.sh — smart-merge-back.sh 合并前预演分析门(M 阶段)hermetic 行为回归
#
# What:
#   以完全 hermetic 的临时 git 夹具(每个用例 mktemp 独立 bare origin + clone 主仓 + worktree，
#   不依赖本仓任何路径)直接调用被测 skills/task-planner/scripts/smart-merge-back.sh，覆盖 M 阶段
#   (git merge-tree --write-tree 预演合并树 + 缺陷分析)的硬风险/软风险/退出码/阶段行为/fail-closed：
#     - HR1 合并树回归: 新增 selftest 失败 / 同名脚本 FAIL 计数上升 / 合并树引入新失败 → exit 9；
#                      合法重构全绿 → 不触发(负例 + 正例)。
#     - HR2 保护区: 保护区文件被删/重命名 → exit 9；普通保护区修改 + accept-risk → 放行(负例 + 正例)。
#     - HR3 结构破坏: 物化树内结构 selftest 失败 → exit 9；无相关脚本 → SKIP 披露不硬失败(负例 + 正例)。
#     - HR4 必保项: mustkeep LOST → exit 9；无 plan 目录 → SKIP_NO_PLAN；有目录无 sidecar → SKIP_NO_SIDECAR。
#     - HR-harness: 分支改 runner 且与 merge-base 不一致 → exit 9；两侧同一 harness(自指) → 不触发。
#     - 退出码语义: 预演冲突 exit 11 / 外来报告冲突 exit 12 / rationale 三锚不一致 exit 13 /
#                   合入树不等 exit 14(PATH git shim 伪造 HEAD^{tree}，不改生产脚本)。
#     - 阶段行为: 软风险无理由 exit 10、补 accept-risk 放行；--analyze-only 只产报告 exit 0 不合并；
#                 ALREADY_MERGED 不跑 M 且保留 token；报告同 task 原子覆盖留 .prev。
#     - fail-closed: 缺 lib/protected-paths.sh 时 enforce 打印 MISSING_LIB 且 exit 2；off 档不受影响。
#     - [2026-12-13 task-merge-back-safety-align P1-5] 变异: 坏 plan-state.json 真实 check-complete fail-closed
#       (rc2) + 逐字抽取 worktree-close PYISONEED 段断言 PLAN_STATE_UNPARSEABLE；篡改 protected-paths 写死
#       sha256 的副本 --selfcheck 必红(HASH_MISMATCH)，生产原文件仍绿。Total 24→26。
# Why:
#   task-merge-back-safety-20261213 把 smart-merge-back 的"合并"从纯 git 操作升级为有证据的
#   go/no-go 决策(M 阶段: 硬风险 exit 9/软风险 exit 10/预演冲突 11/报告冲突 12/过期 13/树不等 14)。
#   既有 selftest-smart-merge.sh 只覆盖 V1-V6 + --deploy，对这些新退出码零覆盖；本套件以行为级
#   夹具逐条钉死契约，防"分析门形同虚设/假绿放行/静默降级"回归。
#
# 夹具设计要点(为什么这样造):
#   - 假 run-selftests.sh 与假 selftest-assertion-guard.sh 在分叉前提交进 base 且两树逐字相同：
#     M 阶段的 HR-harness 会对这两个 harness 做 merge-base↔branch blob 比对；若夹具缺文件，
#     `git rev-parse <rev>:<path>` 对缺失路径会把入参原样回显(非空) → 误判"已变更"触发 HR-harness。
#     两树同内容则 blob 相等 → 自指不触发(正是 HR-harness 的正例语义)。
#   - 假 runner 实现真实 M 阶段消费的两条接口: `--affected --base X --status` 打印 `子集模式: faketests`;
#     `--only <pat>` 逐 script 打印 `[run] name (rc= PASS= FAIL=)`，使 HR1 的 python 解析器
#     (新增失败 / 失败计数上升)按真实口径工作。
#   - 大多数正/负例的 branch 改动落在 skills/ 之外(faketests/、data/、仓根)，避免 default protect
#     正则(任何 skills/ 路径)无条件产生 SR-protected 软风险；需要保护区语义的用例才显式改 skills/。
#   - 报告落点: 有 plans/<task-id>/ 时落计划目录，否则落 $TMPDIR；每用例把 TMPDIR 指向用例内
#     work/ 子目录，从 `[merge-analysis] report: <path>` 行取回路径做结构化断言，全程零仓写入。
#   - exit 14 用 PATH git shim 仅伪造 `rev-parse HEAD^{tree}` 输出，其余调用透传真 git(不改生产脚本)。
#
# 记账口径: 与 run-selftests.sh 一致，末行 `Total: N PASS=x FAIL=y`；PASS/FAIL 为 report() 真实累计，
#   框架断言 PASS+FAIL==TOTAL_CASES，不一致打印 FRAMEWORK_BROKEN 并 exit 97(记账框架自身损坏)。
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="$SCRIPT_DIR/smart-merge-back.sh"
# [2026-12-13 task-merge-back-safety-align P1-5] 变异测试用真实门入口与单源正则实现位置
CHECK_COMPLETE="$SCRIPT_DIR/check-complete.sh"
CC_GATES="$SCRIPT_DIR/lib/cc-main-gates.sh"

PASS=0; FAIL=0
R1=0; R2=""; R3=""

# 全部夹具目录登记，EXIT trap 统一清理(含分析阶段 add 的 ephemeral worktree 所在 tmp)
CLEANUP_DIRS=()
cleanup_all() {
  local d
  for d in "${CLEANUP_DIRS[@]:-}"; do
    [ -n "$d" ] || continue
    [ -d "$d" ] && rm -rf "$d" 2>/dev/null
  done
}
trap 'cleanup_all' EXIT
record_dir() { CLEANUP_DIRS+=("$1"); }

# 全局 err 文件(供 run 捕获 stderr)，置于独立临时目录避免污染
ERRD="$(mktemp -d "${TMPDIR:-/tmp}/smx-err.XXXXXX")"; record_dir "$ERRD"
ERRF="$ERRD/err"
: > "$ERRF"

# run <cmd...> → 全局 R1=exit码 R2=stdout(换行→'|'单行化) R3=stderr
# 以 env KEY=VAL 前缀注入目标进程 env(不经 export，杜绝跨用例继承)
run() {
  local out
  out="$(cd / && "$@" 2>"$ERRF")"; local rc=$?
  R1=$rc
  R2="$(printf '%s\n' "$out" | tr '\n' '|')"
  R3="$(cat "$ERRF" 2>/dev/null)"
}

report() {   # <名> <ok:0/1> <详情>
  if [ "$2" = 1 ]; then PASS=$((PASS+1)); printf '%s PASS %s\n' "$1" "$3"
  else FAIL=$((FAIL+1)); printf '%s FAIL %s\n' "$1" "$3"; fi
}

has()      { printf '%s' "$R2" | grep -qF -- "$1"; }            # stdout 含字面量
has_err()  { printf '%s' "$R3" | grep -qF -- "$1"; }            # stderr 含字面量
rp_has()   { [ -n "${1:-}" ] && [ -f "$1" ] && grep -qF -- "$2" "$1"; }   # 报告 JSON 含字面量

# 从 stdout 的 `[merge-analysis] report: <path>` 行取报告路径(R2 已 '|' 单行化)
report_path() {
  printf '%s' "$R2" | tr '|' '\n' | sed -n 's/^\[merge-analysis\] report: //p' | tail -n1
}

# 夹具: bare origin + clone 主仓(master) + worktree(wt/<tid>)
# 预置(分叉前提交, 两树同内容): 假 harness 两件 + 假 faketests/a.sh + 保护区 notes.md + data/keep.txt。
# 可选 EXTRA=structural-fail: 额外提交一个恒失败的 selftest-deployed-form.sh(HR3 负例)。
# Why 见头注释「夹具设计要点」。
seed_repo() {
  local T="$1" TID="$2" EXTRA="${3:-}"
  local main="$T/main" wt="$T/$TID" origin="$T/origin.git"
  git -c core.hooksPath=/dev/null init --bare -q "$origin" 2>/dev/null
  git -c core.hooksPath=/dev/null clone -q "$origin" "$main" 2>/dev/null
  git -C "$main" config user.email selftest@local 2>/dev/null
  git -C "$main" config user.name selftest 2>/dev/null
  git -C "$main" config core.hooksPath /dev/null 2>/dev/null
  git -C "$main" config advice.detachedHead false 2>/dev/null

  mkdir -p "$main/skills/task-planner/scripts" "$main/faketests" "$main/data"
  # 假 runner: 消费 M 阶段的两条接口(--affected --status 子集; --only 逐 script 汇总)
  cat > "$main/skills/task-planner/scripts/run-selftests.sh" <<'FAKERUN'
#!/usr/bin/env bash
set -u
only=""
while [ $# -gt 0 ]; do
  case "$1" in
    --base) shift ;;
    --base=*) ;;
    --only) only="${2:-}"; shift ;;
    --only=*) only="${1#--only=}" ;;
  esac
  shift
done
if [ -z "${only:-}" ]; then
  printf '[affected] 子集模式: faketests\n'
  exit 0
fi
for f in faketests/*.sh; do
  [ -f "$f" ] || continue
  name="$(basename "$f" .sh)"
  out="$(bash "$f" 2>&1)"; rc=$?
  p="$(printf '%s\n' "$out" | sed -n 's/.*PASS=\([0-9][0-9]*\).*/\1/p' | tail -1)"
  fl="$(printf '%s\n' "$out" | sed -n 's/.*FAIL=\([0-9][0-9]*\).*/\1/p' | tail -1)"
  [ -z "$p" ] && p=0; [ -z "$fl" ] && fl=0
  printf '[run] %s (rc=%s PASS=%s FAIL=%s)\n' "$name" "$rc" "$p" "$fl"
done
exit 0
FAKERUN
  # 假 assertion-guard(仅占位存在，保证 HR-harness 两树 blob 相等=自指不触发)
  printf '#!/usr/bin/env bash\nexit 0\n' > "$main/skills/task-planner/scripts/selftest-assertion-guard.sh"
  # 假 selftest: 默认绿；data/break.flag 存在时红(供"合并树引入新失败"用例)
  cat > "$main/faketests/a.sh" <<'FAKETEST'
#!/usr/bin/env bash
if [ -f data/break.flag ]; then echo "PASS=0 FAIL=1"; exit 1; fi
echo "PASS=1 FAIL=0"; exit 0
FAKETEST
  # 保护区普通文件(供 HR2 删/改名/修改用例)
  printf 'notes-line\n' > "$main/skills/task-planner/notes.md"
  # 必保项 verbatim 载体(供 HR4 LOST 用例)
  printf 'hello KEEP-ME-123 keep line\n' > "$main/data/keep.txt"
  if [ "$EXTRA" = "structural-fail" ]; then
    # 恒失败结构 selftest(HR3 负例)。Why: HR3 在物化树内实跑既有结构 selftest，失败即硬风险。
    printf '#!/usr/bin/env bash\nexit 1\n' > "$main/skills/task-planner/scripts/selftest-deployed-form.sh"
  fi
  git -C "$main" add . >/dev/null 2>&1 && git -C "$main" commit -qm base 2>/dev/null
  git -C "$main" checkout -qb master 2>/dev/null
  git -C "$main" push -q origin master 2>/dev/null
  git -c core.hooksPath=/dev/null -C "$main" worktree add -q "$wt" -b "wt/$TID" master 2>/dev/null
}

# 用例公共准备: 建夹具并 mkdir work(TMPDIR 落点)
mk_case() {   # <T> <tid> [extra]
  local T="$1" TID="$2" EXTRA="${3:-}"
  record_dir "$T"
  seed_repo "$T" "$TID" "$EXTRA"
  mkdir -p "$T/work"
}

# ---------- EXIT-11: 预演合并冲突(merge-tree --write-tree 返回冲突) → exit 11 ----------
# 设计: 分叉后 master 与 branch 各自改同一行 data/keep.txt(语义不同) → V5 master 前进，
#   用 --force 越过 V5，M 阶段 merge-tree 预演必冲突 → exit 11 且不写报告、不产生 mid-merge 态。
T="$(mktemp -d)"; mk_case "$T" t-e11; wt="$T/t-e11"; main="$T/main"
printf 'BRANCH-VALUE\n' > "$wt/data/keep.txt"; git -C "$wt" commit -aqm br 2>/dev/null
printf 'MASTER-VALUE\n' > "$main/data/keep.txt"; git -C "$main" commit -aqm mn 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce \
  bash "$TARGET" "$wt" --force --no-cleanup
OK=0; [ "$R1" = 11 ] && has 'MERGE_CONFLICT_PREVIEW' && [ ! -f "$main/.git/MERGE_HEAD" ] && OK=1
report EXIT-11-preview-conflict "$OK" "rc=$R1(期望11) MERGE_CONFLICT_PREVIEW=$(has 'MERGE_CONFLICT_PREVIEW' && echo 在 || echo 缺) 无mid-merge态=$([ ! -f "$main/.git/MERGE_HEAD" ] && echo 是 || echo 否)"

# ---------- EXIT-12: 目标 merge-analysis.json 属外来 task_id → exit 12 拒绝覆盖 ----------
# 设计: 预置 plans/<tid>/merge-analysis.json(task_id=someone-else)，本 task 分析落盘时须拒覆盖。
T="$(mktemp -d)"; mk_case "$T" t-e12; wt="$T/t-e12"; main="$T/main"
mkdir -p "$main/plans/t-e12"
printf '{"task_id":"someone-else"}\n' > "$main/plans/t-e12/merge-analysis.json"
printf 'newfile\n' > "$wt/brand-new.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm nf 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce \
  bash "$TARGET" "$wt" --no-cleanup
KEPT=0; [ "$(cat "$main/plans/t-e12/merge-analysis.json" 2>/dev/null)" = '{"task_id":"someone-else"}' ] && KEPT=1
OK=0; [ "$R1" = 12 ] && has_err 'REPORT_CONFLICT' && [ "$KEPT" = 1 ] && OK=1
report EXIT-12-report-conflict "$OK" "rc=$R1(期望12) REPORT_CONFLICT=$(has_err 'REPORT_CONFLICT' && echo 在 || echo 缺) 外来报告未覆盖=$([ "$KEPT" = 1 ] && echo 是 || echo 否)"

# ---------- EXIT-13: rationale 三锚与重算不一致 → exit 13(STALE) ----------
# 设计: --rationale-file 提供错误 base_head 锚(全 0xde) → 语义段判过期 → exit 13，不写报告。
T="$(mktemp -d)"; mk_case "$T" t-e13; wt="$T/t-e13"
printf 'newfile13\n' > "$wt/brand-new13.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm nf 2>/dev/null
printf '{"base_head":"deadbeefdeadbeefdeadbeefdeadbeefdeadbeef","branch_tip":"x","tree_oid":"y","semantic":{"defects":[],"verdict":"go"}}\n' > "$T/rat.json"
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce \
  bash "$TARGET" "$wt" --rationale-file "$T/rat.json" --no-cleanup
OK=0; [ "$R1" = 13 ] && has_err 'STALE' && OK=1
report EXIT-13-stale-anchors "$OK" "rc=$R1(期望13) STALE=$(has_err 'STALE' && echo 在 || echo 缺)"

# ---------- EXIT-14: 实际合入 HEAD^{tree} ≠ 受审 tree_oid → exit 14(打印回滚锚) ----------
# 设计: PATH git shim 仅对 `rev-parse HEAD^{tree}` 返回伪造 oid(其余透传真 git) → 合入后对账必不等。
#   Why: 生产脚本不改；用 shim 确定性伪造"分析窗口内仓库内容漂移"的可见后果(不改生产脚本即可复现)。
T="$(mktemp -d)"; mk_case "$T" t-e14; wt="$T/t-e14"
printf 'newfile14\n' > "$wt/brand-new14.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm nf 2>/dev/null
REALGIT="$(command -v git)"
mkdir -p "$T/bin"
cat > "$T/bin/git" <<SHIM
#!/usr/bin/env bash
for a in "\$@"; do
  if [ "\$a" = "HEAD^{tree}" ]; then
    echo "1111111111111111111111111111111111111111"; exit 0
  fi
done
exec "$REALGIT" "\$@"
SHIM
chmod +x "$T/bin/git"
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce PATH="$T/bin:$PATH" \
  bash "$TARGET" "$wt" --no-cleanup
OK=0; [ "$R1" = 14 ] && has_err 'MERGE_TREE_MISMATCH' && has_err 'revert -m 1' && OK=1
report EXIT-14-tree-mismatch "$OK" "rc=$R1(期望14) MERGE_TREE_MISMATCH=$(has_err 'MERGE_TREE_MISMATCH' && echo 在 || echo 缺) 回滚锚=$(has_err 'revert -m 1' && echo 在 || echo 缺)"

# ---------- HR1-a: 分支新增 selftest 且 FAIL>0 → 合并树新增失败 → exit 9(HR1) ----------
# 设计: branch 新增 faketests/newfail.sh(PASS=0 FAIL=1 rc=1)；物化合并树跑出该 script 失败，
#   base 树无此 script → new_fails 非空 → HR1 硬风险。
T="$(mktemp -d)"; mk_case "$T" t-h1a; wt="$T/t-h1a"
printf '#!/usr/bin/env bash\necho "PASS=0 FAIL=1"\nexit 1\n' > "$wt/faketests/newfail.sh"
git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm newfail 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR1"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HR1-new-selftest-fail "$OK" "rc=$R1(期望9) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) HR1=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- HR1-b: 同名脚本 FAIL 计数增加 → exit 9(HR1) ----------
# 设计: branch 改 faketests/a.sh 使其报告 FAIL=2(行数不变避免触发机械截断)，base 侧 FAIL=0
#   → increased_fails 非空 → HR1。Why: 计数上升(而非仅 rc)是 HR1 的第二判据，须显式覆盖。
T="$(mktemp -d)"; mk_case "$T" t-h1b; wt="$T/t-h1b"
cat > "$wt/faketests/a.sh" <<'EDIT'
#!/usr/bin/env bash
if [ -f data/break.flag ]; then echo "PASS=0 FAIL=1"; exit 1; fi
echo "PASS=0 FAIL=2"
exit 0
EDIT
git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm failup 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR1"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HR1-fail-increase "$OK" "rc=$R1(期望9) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) HR1=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- HR1-c: 合并树引入新失败(branch 新增 data/break.flag 使既有 a.sh 转红) → exit 9(HR1) ----------
# 设计: a.sh 两侧同内容；branch 仅新增 data/break.flag → 合并树里 a.sh 报 FAIL=1，base 树 FAIL=0
#   → 同名脚本计数上升 → HR1。Why: 这是"合并结果的副作用"型回归，区别于直接改脚本。
T="$(mktemp -d)"; mk_case "$T" t-h1c; wt="$T/t-h1c"
printf 'flag\n' > "$wt/data/break.flag"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm flag 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR1"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HR1-merged-new-fail "$OK" "rc=$R1(期望9) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) HR1=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- HR1-d / HR-harness 正例: 合法重构全绿 + 两侧同一 harness → 不触发任何硬风险，exit 0 合并 ----------
# 设计: branch 仅给 faketests/a.sh 加注释(行为不变，绿) → 无 HR1；harness 两树同内容 → 无 HR-harness；
#   无 skills/ 改动 → 无 SR-protected 软风险 → 分析通过并真实合并(cleanup 生效) exit 0。
#   本用例同时是 HR-harness 正例(自指不触发)与"合法重构全绿不误红"的正向锚。
T="$(mktemp -d)"; mk_case "$T" t-h1d; wt="$T/t-h1d"
cat > "$wt/faketests/a.sh" <<'REFAC'
#!/usr/bin/env bash
# refactor: behavior unchanged (comment-only change)
if [ -f data/break.flag ]; then echo "PASS=0 FAIL=1"; exit 1; fi
echo "PASS=1 FAIL=0"; exit 0
REFAC
git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm refac 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt"
rp="$(report_path)"; NO_HARD=1
rp_has "$rp" '"id": "HR1"' && NO_HARD=0
rp_has "$rp" '"id": "HR-harness"' && NO_HARD=0
OK=0; [ "$R1" = 0 ] && has '[merge-analysis] OK' && has '[V6] MERGED' && [ "$NO_HARD" = 1 ] && OK=1
report HR1-clean-refactor-green "$OK" "rc=$R1(期望0) MERGED=$(has '[V6] MERGED' && echo 在 || echo 缺) 无HR1/HR-harness=$([ "$NO_HARD" = 1 ] && echo 是 || echo 否)"

# ---------- DEFAULT-ENFORCE: 未显式设 env → 默认档为 enforce(硬风险仍 exit 9) ----------
# 设计: 复用 HR1 硬风险场景，子进程 env 显式 -u 掉 TASK_PLANNER_MERGE_ANALYSIS_ENFORCE，验证脚本默认 enforce。
#   Why: 其余用例均注入显式档位(--off/warn/enforce)，若默认档被误改为 off/warn 则分析门默认失效(假绿)，
#   须单独钉死"默认 enforce"这一档位契约(并核对报告 env_mode 记录)。
T="$(mktemp -d)"; mk_case "$T" t-def; wt="$T/t-def"
printf '#!/usr/bin/env bash\necho "PASS=0 FAIL=1"\nexit 1\n' > "$wt/faketests/newfail.sh"
git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm newfail 2>/dev/null
run env -u TASK_PLANNER_MERGE_ANALYSIS_ENFORCE TMPDIR="$T/work" bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR1"' && HAS=1
ENV_MODE=0; rp_has "$rp" '"env_mode": "enforce"' && ENV_MODE=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && [ "$ENV_MODE" = 1 ] && OK=1
report DEFAULT-ENFORCE "$OK" "rc=$R1(期望9) HR1=$([ "$HAS" = 1 ] && echo 在 || echo 缺) 报告env_mode=enforce=$([ "$ENV_MODE" = 1 ] && echo 是 || echo 否)"

# ---------- HR2-a: 保护区文件被删除 → exit 9(HR2) ----------
# 设计: branch 删 skills/task-planner/notes.md(命中 protect 正则) → HR2 硬风险(删除)。
T="$(mktemp -d)"; mk_case "$T" t-h2a; wt="$T/t-h2a"
git -C "$wt" rm -q skills/task-planner/notes.md 2>/dev/null
git -C "$wt" commit -qm del 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR2"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HR2-del-protected "$OK" "rc=$R1(期望9) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) HR2=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- HR2-b: 保护区文件被重命名/移出 → exit 9(HR2) ----------
# 设计: branch 把 notes.md 改名到 notes-renamed.md(仍受保护) → R 记录旧路径受保护 → HR2。
T="$(mktemp -d)"; mk_case "$T" t-h2b; wt="$T/t-h2b"
git -C "$wt" mv skills/task-planner/notes.md skills/task-planner/notes-renamed.md 2>/dev/null
git -C "$wt" commit -qm ren 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR2"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HR2-rename-protected "$OK" "rc=$R1(期望9) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) HR2=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- PHASE-SOFT10: 软风险(保护区普通修改)无 accept-risk → exit 10 ----------
# 设计: branch 追加一行到 skills/task-planner/notes.md(M 型保护区修改) → SR-protected 软风险；
#   无 --accept-risk → enforce 下 exit 10。Why: 分离"硬风险即拒(9)"与"软风险须理由(10)"两档。
T="$(mktemp -d)"; mk_case "$T" t-s10; wt="$T/t-s10"
printf 'extra-line\n' >> "$wt/skills/task-planner/notes.md"
git -C "$wt" commit -aqm soft 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
OK=0; [ "$R1" = 10 ] && has_err '软风险未接受' && OK=1
report PHASE-SOFT10-no-rationale "$OK" "rc=$R1(期望10) 软风险未接受=$(has_err '软风险未接受' && echo 在 || echo 缺)"

# ---------- HR2-c(正例): 保护区普通修改 + accept-risk → 放行 exit 0 合并 ----------
# 设计: 同 PHASE-SOFT10 的 SR-protected 场景，补 --accept-risk 提供 failure_mode/verify_cmd/out_summary
#   → 软风险被接受 → 分析通过并真实合并 exit 0。
T="$(mktemp -d)"; mk_case "$T" t-h2c; wt="$T/t-h2c"
printf 'extra-accepted\n' >> "$wt/skills/task-planner/notes.md"
git -C "$wt" commit -aqm soft 2>/dev/null
cat > "$T/accept.json" <<'ACC'
{"soft_risks":[{"id":"SR-protected","failure_mode":"既有合并/结构回归","verify_cmd":"bash skills/task-planner/scripts/run-selftests.sh --fresh","out_summary":"mock: Total 1 PASS=1 FAIL=0"}]}
ACC
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce \
  bash "$TARGET" "$wt" --accept-risk "$T/accept.json"
OK=0; [ "$R1" = 0 ] && has '[merge-analysis] OK' && has '[V6] MERGED' && OK=1
report HR2-mod-protected-accept "$OK" "rc=$R1(期望0) 分析通过=$(has '[merge-analysis] OK' && echo 在 || echo 缺) MERGED=$(has '[V6] MERGED' && echo 在 || echo 缺)"

# ---------- HR3-a: 物化树内结构 selftest 失败 → exit 9(HR3) ----------
# 设计: 分叉前提交恒失败的 selftest-deployed-form.sh；branch 仅加仓根文件(changed>0 触发 HR3)
#   → 物化树内该结构 selftest 失败 → HR3 硬风险。
T="$(mktemp -d)"; mk_case "$T" t-h3a structural-fail; wt="$T/t-h3a"
printf 'trigger\n' > "$wt/trigger-hr3.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm trg 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR3"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HR3-structural-fail "$OK" "rc=$R1(期望9) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) HR3=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- HR3-b(正例): 物化树无相关结构脚本 → SKIP 披露且不硬失败 ----------
# 设计: 默认夹具无三个结构 selftest；--analyze-only 跑 M → 打印 `HR3 SKIP` 且报告 hard_risks 为空。
#   Why: 缺失脚本必须显式披露(不静默)，且不得因此判失败(不误红)。
T="$(mktemp -d)"; mk_case "$T" t-h3b; wt="$T/t-h3b"
printf 'benign\n' > "$wt/benign.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm bng 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --analyze-only
rp="$(report_path)"; EMPTY=0; rp_has "$rp" '"hard_risks": []' && EMPTY=1
OK=0; [ "$R1" = 0 ] && has 'HR3 SKIP' && [ "$EMPTY" = 1 ] && OK=1
report HR3-skip-disclosure "$OK" "rc=$R1(期望0) HR3-SKIP披露=$(has 'HR3 SKIP' && echo 在 || echo 缺) hard_risks空=$([ "$EMPTY" = 1 ] && echo 是 || echo 否)"

# ---------- HR4-a: mustkeep verbatim LOST → exit 9(HR4) ----------
# 设计: 预置 plans/<tid>/{plan-state.json(spec_baseline MK-1 verbatim=KEEP-ME-123,target=data/keep.txt),
#   .git-baseline.json(mustkeep.count=1)}；branch 改写 data/keep.txt 去掉 verbatim(行数不变)
#   → 物化树中 verbatim 消失 → HR4 硬风险。
T="$(mktemp -d)"; mk_case "$T" t-h4a; wt="$T/t-h4a"; main="$T/main"
mkdir -p "$main/plans/t-h4a"
printf '{"mustkeep":{"count":1}}\n' > "$main/plans/t-h4a/.git-baseline.json"
printf '{"task_id":"t-h4a","spec_baseline":[{"id":"MK-1","verbatim":"KEEP-ME-123","rule":"target=data/keep.txt|fixed-string|retain","anchor":"a"}]}\n' > "$main/plans/t-h4a/plan-state.json"
printf 'hello GONE-xxx keep line\n' > "$wt/data/keep.txt"
git -C "$wt" commit -aqm lost 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
RP="$main/plans/t-h4a/merge-analysis.json"; HAS=0; rp_has "$RP" '"id": "HR4"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HR4-lost "$OK" "rc=$R1(期望9) report=$([ -f "$RP" ] && echo 有 || echo 缺) HR4=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- HR4-b(正例): 无 plan 目录 → hr4=SKIP_NO_PLAN 披露 ----------
# 设计: 默认夹具无 plans/<tid>；--analyze-only → 打印 hr4=SKIP_NO_PLAN，不硬失败。
T="$(mktemp -d)"; mk_case "$T" t-h4b; wt="$T/t-h4b"
printf 'noPlan\n' > "$wt/noplan.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm np 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --analyze-only
OK=0; [ "$R1" = 0 ] && has 'hr4=SKIP_NO_PLAN' && OK=1
report HR4-skip-no-plan "$OK" "rc=$R1(期望0) hr4=SKIP_NO_PLAN=$(has 'hr4=SKIP_NO_PLAN' && echo 在 || echo 缺)"

# ---------- HR4-c(正例): 有 plan 目录无 sidecar → hr4=SKIP_NO_SIDECAR 披露 ----------
# 设计: 仅建 plans/<tid>/ 目录(无 .git-baseline.json)；--analyze-only → hr4=SKIP_NO_SIDECAR，不硬失败。
T="$(mktemp -d)"; mk_case "$T" t-h4c; wt="$T/t-h4c"; main="$T/main"
mkdir -p "$main/plans/t-h4c"
printf 'noSidecar\n' > "$wt/noside.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm ns 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --analyze-only
OK=0; [ "$R1" = 0 ] && has 'hr4=SKIP_NO_SIDECAR' && OK=1
report HR4-skip-no-sidecar "$OK" "rc=$R1(期望0) hr4=SKIP_NO_SIDECAR=$(has 'hr4=SKIP_NO_SIDECAR' && echo 在 || echo 缺)"

# ---------- HRH-a: 分支改 runner 且与 merge-base 不一致 → exit 9(HR-harness) ----------
# 设计: branch 给 skills/task-planner/scripts/run-selftests.sh 追加注释(仍可运行) → 与 merge-base blob 不等
#   → 合并前后 harness 不同源 → HR-harness 硬风险。Why: 防"改了测试 harness 再合并"使回归对比失真。
T="$(mktemp -d)"; mk_case "$T" t-hrh; wt="$T/t-hrh"
printf '# harness tweak (branch)\n' >> "$wt/skills/task-planner/scripts/run-selftests.sh"
git -C "$wt" commit -aqm harness 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --no-cleanup
rp="$(report_path)"; HAS=0; rp_has "$rp" '"id": "HR-harness"' && HAS=1
OK=0; [ "$R1" = 9 ] && [ "$HAS" = 1 ] && OK=1
report HRH-harness-changed "$OK" "rc=$R1(期望9) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) HR-harness=$([ "$HAS" = 1 ] && echo 在 || echo 缺)"

# ---------- PHASE-ANALYZE-ONLY: --analyze-only 只产报告 exit 0，不合并、不清理 ----------
# 设计: branch 有良性改动 → --analyze-only；断言 rc=0 + 报告存在 + 无 [V6] MERGED + worktree/分支仍在。
T="$(mktemp -d)"; mk_case "$T" t-aon; wt="$T/t-aon"
printf 'aon\n' > "$wt/aon.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm aon 2>/dev/null
BASE_BEFORE="$(git -C "$T/main" rev-parse master)"
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --analyze-only
rp="$(report_path)"; OK=0
WT_KEPT=0; [ -d "$wt" ] && WT_KEPT=1
BR_KEPT=0; git -C "$T/main" show-ref --verify --quiet refs/heads/wt/t-aon 2>/dev/null && BR_KEPT=1
MERGED_ABSENT=1; has '[V6] MERGED' && MERGED_ABSENT=0
BASE_SAME=0; [ "$(git -C "$T/main" rev-parse master)" = "$BASE_BEFORE" ] && BASE_SAME=1
[ "$R1" = 0 ] && [ -n "$rp" ] && [ -f "$rp" ] && [ "$MERGED_ABSENT" = 1 ] && \
  [ "$WT_KEPT" = 1 ] && [ "$BR_KEPT" = 1 ] && [ "$BASE_SAME" = 1 ] && OK=1
report PHASE-ANALYZE-ONLY "$OK" "rc=$R1(期望0) report=$([ -n "$rp" ] && [ -f "$rp" ] && echo 有 || echo 缺) 未合并=$([ "$MERGED_ABSENT" = 1 ] && echo 是 || echo 否) worktree保留=$([ "$WT_KEPT" = 1 ] && echo 是 || echo 否) 分支保留=$([ "$BR_KEPT" = 1 ] && echo 是 || echo 否) master未动=$([ "$BASE_SAME" = 1 ] && echo 是 || echo 否)"

# ---------- PHASE-ALREADY-MERGED: 已合入 → 不跑 M，保留 ALREADY_MERGED token，仍清理 ----------
# 设计: 先主仓 merge --no-ff 该分支使其祖先化 → 运行 V4 ALREADY_MERGED，跳过 M(无 report 行)，清理现场。
T="$(mktemp -d)"; mk_case "$T" t-am; wt="$T/t-am"
printf 'am\n' > "$wt/am.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm am 2>/dev/null
git -C "$T/main" merge -q --no-ff wt/t-am 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt"
WT_GONE=1; [ -d "$wt" ] && WT_GONE=0
REPORT_ABSENT=1; has '[merge-analysis] report:' && REPORT_ABSENT=0
OK=0; [ "$R1" = 0 ] && has 'ALREADY_MERGED' && [ "$REPORT_ABSENT" = 1 ] && [ "$WT_GONE" = 1 ] && OK=1
report PHASE-ALREADY-MERGED "$OK" "rc=$R1(期望0) ALREADY_MERGED=$(has 'ALREADY_MERGED' && echo 在 || echo 缺) 未跑M(无report行)=$([ "$REPORT_ABSENT" = 1 ] && echo 是 || echo 否) 已清理=$([ "$WT_GONE" = 1 ] && echo 是 || echo 否)"

# ---------- PHASE-REPORT-PREV: 报告同 task 原子覆盖留 .prev ----------
# 设计: 预置 plans/<tid>/ 目录；连跑两次 --analyze-only(同 task) → 第二次把首份报告 cp 为 .prev 再覆盖。
T="$(mktemp -d)"; mk_case "$T" t-prv; wt="$T/t-prv"; main="$T/main"
mkdir -p "$main/plans/t-prv"
printf 'prv\n' > "$wt/prv.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm prv 2>/dev/null
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --analyze-only
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce bash "$TARGET" "$wt" --analyze-only
RP="$main/plans/t-prv/merge-analysis.json"; TID_OK=0; rp_has "$RP" '"task_id": "t-prv"' && TID_OK=1
OK=0; [ "$R1" = 0 ] && [ -f "$RP" ] && [ -f "$RP.prev" ] && [ "$TID_OK" = 1 ] && OK=1
report PHASE-REPORT-PREV "$OK" "rc=$R1(期望0) report=$([ -f "$RP" ] && echo 有 || echo 缺) .prev=$([ -f "$RP.prev" ] && echo 在 || echo 缺) task_id对=$([ "$TID_OK" = 1 ] && echo 是 || echo 否)"

# ---------- FAILCLOSED-MISSING-LIB: 缺 lib/protected-paths.sh → enforce 打印 MISSING_LIB exit 2 ----------
# 设计: 把被测脚本复制到无 lib/ 的目录运行(enforce) → M 阶段单源缺失 fail-closed exit 2 + MISSING_LIB。
#   Why: 单源正则缺失时禁止静默降级成"无保护区/无分析"，必须硬失败并暴露。
T="$(mktemp -d)"; mk_case "$T" t-ml; wt="$T/t-ml"
printf 'ml\n' > "$wt/ml.txt"; git -C "$wt" add . >/dev/null 2>&1; git -C "$wt" commit -qm ml 2>/dev/null
mkdir -p "$T/nolib/scripts"
cp "$TARGET" "$T/nolib/scripts/smart-merge-back.sh"
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=enforce \
  bash "$T/nolib/scripts/smart-merge-back.sh" "$wt" --no-cleanup
OK=0; [ "$R1" = 2 ] && has_err 'MISSING_LIB' && OK=1
report FAILCLOSED-missing-lib "$OK" "rc=$R1(期望2) MISSING_LIB=$(has_err 'MISSING_LIB' && echo 在 || echo 缺)"

# ---------- FAILCLOSED-OFF-UNAFFECTED: off 档不受缺 lib 影响(整体跳过 M) → 真实合并 exit 0 ----------
# 设计: 同一无 lib 副本以 TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off 运行 → 跳过 M 不检查 lib → 合并成功 exit 0。
#   Why: off 是既有夹具隔离/回退档，必须与改造前行为一致(不受新门影响)。
run env TMPDIR="$T/work" TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off \
  bash "$T/nolib/scripts/smart-merge-back.sh" "$wt"
OK=0; [ "$R1" = 0 ] && has '[V6] MERGED' && OK=1
report FAILCLOSED-off-unaffected "$OK" "rc=$R1(期望0) MERGED=$(has '[V6] MERGED' && echo 在 || echo 缺)"

# ---------- MUT-PLAN-STATE-UNPARSEABLE (2026-12-13 task-merge-back-safety-align P1-5) 坏 plan-state 变异 ----------
# 设计: (a) 真实门入口 check-complete.sh 对损坏 plan-state.json 必须 fail-closed(rc≠0 + 曝光 rc2 消息)；
#       (b) 从 lib/cc-main-gates.sh 逐字抽取 worktree-close 的 PYISONEED python 段，喂坏 JSON → rc=3 +
#           [protected-paths] PLAN_STATE_UNPARSEABLE；正例(合法 JSON + 保护区 include)命中并 rc=0。
# Why: 审查指 PRM_STATE_UNPARSEABLE 实现分支无触发用例、goals evidence 过称。真实 check-complete 在更早的
#   user-gate 即对坏 JSON fail-closed，故 PLAN_STATE_UNPARSEABLE token 走不到；不伪造端到端 token 断言，
#   改为「端到端 fail-closed(真实入口) + 段级 token(逐字抽取生产代码)」双证据，两者均对本仓真实实现判别。
T="$(mktemp -d)"; record_dir "$T"; mkdir -p "$T/plans/t-bad" "$T/work"
git -C "$T" init -q -b master 2>/dev/null
git -C "$T" config user.email selftest@local 2>/dev/null; git -C "$T" config user.name selftest 2>/dev/null
git -C "$T" config core.hooksPath /dev/null 2>/dev/null
echo init > "$T/README.txt"; git -C "$T" add README.txt >/dev/null 2>&1; git -C "$T" commit -qm init >/dev/null 2>&1
printf '{bad json\n' > "$T/plans/t-bad/plan-state.json"
printf '# Task Plan: t-bad\n- **Status:** in_progress\n' > "$T/plans/t-bad/task_plan.md"
printf '# findings\n' > "$T/plans/t-bad/findings.md"
printf '# progress\n' > "$T/plans/t-bad/progress.md"
printf '# verification\n' > "$T/plans/t-bad/verification.md"
run env TMPDIR="$T/work" bash "$CHECK_COMPLETE" "$T/plans/t-bad/task_plan.md"
RC_REAL="$R1"; OUT_REAL="$R3"
REAL_FAILCLOSED=0
[ "$RC_REAL" -ne 0 ] && printf '%s' "$OUT_REAL" | grep -qF 'rc2' && \
  printf '%s' "$OUT_REAL" | grep -qF 'plan-state.json' && REAL_FAILCLOSED=1
# 逐字抽取 worktree-close 的 PYISONEED python 段(生产代码，非副本重写)
PYIE="$T/pyisoneed.py"
awk "/<<'PYISONEED'/{f=1;next} f&&/^PYISONEED\$/{exit} f{print}" "$CC_GATES" > "$PYIE"
PYIE_EXTRACTED=0; grep -q 'PLAN_STATE_UNPARSEABLE' "$PYIE" && PYIE_EXTRACTED=1
ERRF="$T/err"
run env TASK_PLANNER_PROTECTED_REGEX='(^|/)skills/' python3 "$PYIE" "$T/plans/t-bad/plan-state.json"
BAD_RC="$R1"; BAD_ERR="$R3"
printf '{"scope_boundary":{"include":["skills/x.md","docs/y.md"]}}\n' > "$T/ok.json"
run env TASK_PLANNER_PROTECTED_REGEX='(^|/)skills/' python3 "$PYIE" "$T/ok.json"
GOOD_RC="$R1"; GOOD_OUT="$R2"
OK=0
[ "$REAL_FAILCLOSED" = 1 ] && [ "$PYIE_EXTRACTED" = 1 ] && \
  [ "$BAD_RC" = 3 ] && printf '%s' "$BAD_ERR" | grep -qF 'PLAN_STATE_UNPARSEABLE' && \
  [ "$GOOD_RC" = 0 ] && printf '%s' "$GOOD_OUT" | grep -qF 'skills/x.md' && OK=1
report MUT-PLAN-STATE-UNPARSEABLE "$OK" "真实入口rc=$RC_REAL(期望非0,fail-closed rc2)=$( [ "$REAL_FAILCLOSED" = 1 ] && echo 是 || echo 否) 段抽取PLAN_STATE_UNPARSEABLE=$( [ "$PYIE_EXTRACTED" = 1 ] && echo 在 || echo 缺) 坏JSON段rc=$BAD_RC(期望3) token=$(printf '%s' "$BAD_ERR" | grep -qF 'PLAN_STATE_UNPARSEABLE' && echo 在 || echo 缺) 正例rc=$GOOD_RC(期望0) 命中skills/x.md=$(printf '%s' "$GOOD_OUT" | grep -qF 'skills/x.md' && echo 是 || echo 否)"

# ---------- MUT-HASH-MISMATCH (2026-12-13 task-merge-back-safety-align P1-5) 正则哈希篡改变异 ----------
# 设计: 复制 lib/protected-paths.sh 到临时文件，把写死的 TASK_PLANNER_PROTECTED_REGEX_SHA256 篡改为全 0
#   (不改生产文件)，bash 副本 --selfcheck → rc≠0 + [protected-paths] HASH_MISMATCH；生产原文件 --selfcheck 仍 rc=0。
# Why: 单源正则被静默篡改时 --selfcheck 必须红；审查指该分支无负例断言。副本自包含、临时目录清理。
T="$(mktemp -d)"; record_dir "$T"
MUTPP="$T/protected-paths.mut.sh"
cp "$SCRIPT_DIR/lib/protected-paths.sh" "$MUTPP"
python3 - "$MUTPP" <<'PYMUT'
import sys, re
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
s2, n = re.subn(r"(TASK_PLANNER_PROTECTED_REGEX_SHA256=')[0-9a-f]{64}(')",
                lambda m: m.group(1) + '0' * 64 + m.group(2), s, count=1)
if n != 1:
    sys.stderr.write('MUTATION_APPLY_FAILED\n')
    raise SystemExit(2)
open(p, 'w', encoding='utf-8').write(s2)
PYMUT
MUT_APPLIED=$?
ERRF="$T/err"
run bash "$MUTPP" --selfcheck
MUT_RC="$R1"; MUT_ERR="$R3"
run bash "$SCRIPT_DIR/lib/protected-paths.sh" --selfcheck
BASE_RC="$R1"
OK=0
[ "$MUT_APPLIED" = 0 ] && [ "$MUT_RC" -ne 0 ] && printf '%s' "$MUT_ERR" | grep -qF 'HASH_MISMATCH' && \
  [ "$BASE_RC" = 0 ] && OK=1
report MUT-HASH-MISMATCH "$OK" "mutation应用=$MUT_APPLIED 篡改副本rc=$MUT_RC(期望非0) HASH_MISMATCH=$(printf '%s' "$MUT_ERR" | grep -qF 'HASH_MISMATCH' && echo 在 || echo 缺) 生产原文件rc=$BASE_RC(期望0)"

# ---------- 记账收尾(与 run-selftests.sh 口径一致) ----------
TOTAL_CASES=26
PASS_TOTAL=$((PASS + FAIL))
if [ "$PASS_TOTAL" -ne "$TOTAL_CASES" ]; then
  printf 'FRAMEWORK_BROKEN: 断言行 %d 与声明用例数 %d 不一致(PASS=%d FAIL=%d)\n' \
    "$PASS_TOTAL" "$TOTAL_CASES" "$PASS" "$FAIL" >&2
  exit 97
fi
printf 'Total: %d PASS=%d FAIL=%d\n' "$TOTAL_CASES" "$PASS" "$FAIL"
exit $((FAIL > 0))
