#!/usr/bin/env bash
# git-baseline.sh — 修改型任务的 Git 防倒退机器面（基线 / 检查点 / 差异 / 处置 / 还原）
#
# [2026-11-24 task-session-regression-20261124] What: 任务开始先用「真实索引副本」种子生成不可变基线提交与 ref，
#       修改中可打检查点，完成后对照基线/检查点做逐文件差异分析，强制为删除行/越界文件/必保项丢失登记处置，
#       必要时可从基线或指定提交还原工作树（不删除基线后新增文件）。机器证据落在 <plan-dir>/.git-baseline.json。
# [2026-11-24 task-session-regression-20261124] Why: 此前修改型任务没有任何 Git 执行点——无基线、无检查点、
#       完成后不对照差异，出现「修复动作删掉既有设定」而验收全绿的事故。本脚本把 B9/B10/B11 的命令载体固化，
#       供 Phase 翻转门与终验门自动调用；快照必须非侵入（真实索引/HEAD/工作树逐字节不变），否则门自身会污染证据。
#
# 约束: 纯 bash + git + coreutils + jq（不依赖 Python/Node）；路径含空格、以 - 开头安全（一律 -- + 相对路径）；
#       退出码 0=成功 / 1=判定或使用错误 / 2=环境错误 / 3=无基线。
# 仓库根优先级（2026-11-24 补充）: --repo > env TASK_GIT_BASELINE_ROOT >
#       <plan-dir>/plan-state.json 的 .config.worktree_path（须存在目录且本身是 git 工作树根）> 当前目录
#       git rev-parse --show-toplevel。禁止从 <plan-dir> 自身路径推导仓库根（计划目录与实际被改的树不同树）。
#       背景: 实测 12 个在途计划仅 2 个声明 worktree_path，多数任务直接在主仓改，故默认锚定当前目录；
#       声明了 worktree 的任务改动发生在 worktree，若锚到主仓则 B9 快照打错树、worktree 改动在 diff 中不可见。
#
# Usage:
#   git-baseline.sh snapshot  <plan-dir> [--force] [--late] [--repo <path>]
#   git-baseline.sh checkpoint <plan-dir> --label <id> [--repo <path>]
#   git-baseline.sh diff      <plan-dir> [--final] [--from <sha|label>] [--scope <file>] [--repo <path>]
#   git-baseline.sh dispose   <plan-dir> --file <path> --state retained|authorized|restored|fixed|volatile --evidence "<text>" [--repo <path>]
#   git-baseline.sh restore   <plan-dir> (--file <path> | --all) [--from <sha>] [--repo <path>]
#   git-baseline.sh status    <plan-dir> [--repo <path>]
#   git-baseline.sh branch-snapshot --all [--branch <wip/...>] [--label <text>] [--repo <path>]
#       [2026-12-01 task-git-wip-branch-20261201] 把当前整树（含未跟踪）快照到 wip/ 前缀临时分支：
#       零侵入（不改真实 index/HEAD/工作树），分支只作记录、不自动合并。
#
# 档位: env TASK_PLANNER_GIT_BASELINE_ENFORCE=off → diff 打印 SKIP off 且 rc=0；
#       =warn → diff 照常打印 PASS/FAIL 但 rc 恒 0；其它/缺省 =strict。

set -euo pipefail

# ─────────────────────────── 通用输出与退出 ───────────────────────────

die() { # die <rc> <message...> — 统一错误出口（stdout 保持契约字符串，错误走 stderr）
  local rc="$1"; shift
  printf '[git-baseline] %s\n' "$*" >&2
  exit "$rc"
}

usage() {
  printf '%s\n' \
    'usage: git-baseline.sh <snapshot|checkpoint|diff|manifest|dispose|restore|anchor-auth|anchor-preexisting|status|commit|recover|branch-snapshot> [<plan-dir>] [options]' \
    '  snapshot   [--force] [--late]' \
    '  anchor-auth          只刷新授权锚（sidecar.auth_anchor），不动 baseline/checkpoint' \
    '  anchor-preexisting   只刷新存量脏文件锚（sidecar.preexisting_dirty）' \
    '  checkpoint --label <id>' \
    '  diff       [--final] [--from <sha|label>] [--scope <file>]' \
    '  manifest   (只读输出/重生成 .diff-manifest.json，等价 diff --final 的 manifest 部分)' \
    '  dispose    --file <path> --state retained|authorized|restored|fixed|volatile --evidence "<text>"  (volatile: 机器生成状态快照值抖动的窄口)' \
    '  restore    (--file <path> | --all) [--from <sha>]' \
    '  status' \
    '  commit     --label <id> [--path <p>]...' \
    '  recover    [--list] [--restore <sha|tag|ref>] [--path <p>]...' \
    '  branch-snapshot --all [--branch <wip/...>] [--label <text>] [--repo <path>]' \
    '                省略 <plan-dir>；把整树快照到 wip/ 临时分支（零侵入，不改 HEAD/index/工作树）' >&2
  exit 1
}

# 临时目录统一在 EXIT 回收（die 中途退出也不留垃圾）
CLEANUP_DIRS=()
cleanup_all() {
  local d
  for d in "${CLEANUP_DIRS[@]}"; do
    [ -n "$d" ] && rm -rf -- "$d"
  done
  return 0
}
trap cleanup_all EXIT

# ─────────────────────────── 参数解析 ───────────────────────────

cmd="${1:-}"
[ $# -ge 1 ] && shift || true
case "$cmd" in
  snapshot|checkpoint|diff|manifest|dispose|restore|anchor-auth|anchor-preexisting|status|commit|recover|branch-snapshot) ;;
  -h|--help) usage ;;
  *) usage ;;
esac

plan_dir_arg=""
repo_opt=""
force=0
late=0
label=""
from_arg=""
final=0
scope_file=""
evidence_arg=""
state_arg=""
all_flag=0
RESTORE_FILES=()
list_flag=0
restore_ref=""
COMMIT_PATHS=()
branch_opt=""   # [2026-12-01 task-git-wip-branch-20261201] branch-snapshot 目标分支

while [ $# -gt 0 ]; do
  case "$1" in
    --repo)
      [ $# -ge 2 ] || die 1 "--repo 缺值"
      repo_opt="$2"; shift 2 ;;
    --force) force=1; shift ;;
    --late) late=1; shift ;;
    --label)
      [ $# -ge 2 ] || die 1 "--label 缺值"
      label="$2"; shift 2 ;;
    --from)
      [ $# -ge 2 ] || die 1 "--from 缺值"
      from_arg="$2"; shift 2 ;;
    --final) final=1; shift ;;
    --scope)
      [ $# -ge 2 ] || die 1 "--scope 缺值"
      scope_file="$2"; shift 2 ;;
    --file)
      [ $# -ge 2 ] || die 1 "--file 缺值"
      RESTORE_FILES+=("$2"); shift 2 ;;
    --path)
      [ $# -ge 2 ] || die 1 "--path 缺值"
      COMMIT_PATHS+=("$2"); shift 2 ;;
    --state)
      [ $# -ge 2 ] || die 1 "--state 缺值"
      state_arg="$2"; shift 2 ;;
    --evidence)
      [ $# -ge 2 ] || die 1 "--evidence 缺值"
      evidence_arg="$2"; shift 2 ;;
    --all) all_flag=1; shift ;;
    --branch)
      [ $# -ge 2 ] || die 1 "--branch 缺值"
      branch_opt="$2"; shift 2 ;;
    --list) list_flag=1; shift ;;
    --restore)
      [ $# -ge 2 ] || die 1 "--restore 缺值"
      restore_ref="$2"; shift 2 ;;
    *)
      [ -z "$plan_dir_arg" ] || die 1 "未知参数: $1"
      plan_dir_arg="$1"; shift ;;
  esac
done

# [2026-12-01 task-git-wip-branch-20261201] branch-snapshot 对整树快照，不绑计划目录：
# plan_dir 置空（task_id=all）、sidecar 置空，保证不读写任何计划 sidecar；其余子命令保持 plan-dir 必填。
if [ "$cmd" = branch-snapshot ]; then
  [ "$all_flag" -eq 1 ] || die 1 "branch-snapshot 需要 --all"
  plan_dir=""
  sidecar=""
  report=""
  task_id="all"
  now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
else
  [ -n "$plan_dir_arg" ] || die 1 "缺少 <plan-dir>"
  [ -d "$plan_dir_arg" ] || die 1 "<plan-dir> 不是目录: $plan_dir_arg"
  plan_dir="$(cd -- "$plan_dir_arg" && pwd -P)"
  sidecar="${plan_dir}/.git-baseline.json"
  report="${plan_dir}/.git-baseline-report.md"
  now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

  # task-id = plan-dir basename，仅保留白名单字符（git ref 组件安全）
  task_id="$(basename -- "$plan_dir" | tr -cd 'A-Za-z0-9._-')"
  [ -n "$task_id" ] || die 1 "task-id 白名单过滤后为空: $(basename -- "$plan_dir")"
fi

# 档位：off 只影响 diff（门据此跳过），且不依赖 jq/git 环境
enforce="${TASK_PLANNER_GIT_BASELINE_ENFORCE:-strict}"
if [ "$cmd" = diff ] && [ "$enforce" = off ]; then
  printf '[git-baseline] SKIP off\n'
  exit 0
fi

command -v jq >/dev/null 2>&1 || die 2 "jq 不可用（hook 已依赖 jq，此处为环境错误）"

# ─────────────────────────── 仓库根解析（禁止从 plan-dir 推导） ───────────────────────────

repo=""
repo_mode="direct"
resolve_repo() {
  local r="" gd gcd declared wt_top valid=0 declared_present=0
  if [ -n "$repo_opt" ]; then
    r="$repo_opt"
  elif [ -n "${TASK_GIT_BASELINE_ROOT:-}" ]; then
    r="$TASK_GIT_BASELINE_ROOT"
  else
    # 第 3 级: 计划声明的工作树。必须同时满足「非空 + 目录存在 + git 顶层等于自身」，
    # 否则按契约打印 note 并落回第 4 级（当前目录），绝不静默猜树。
    # [2026-12-01 task-git-wip-branch-20261201] branch-snapshot 无 plan_dir：跳过计划声明级，直接落 cwd/--repo。
    declared=""
    if [ -n "$plan_dir" ]; then
      declared="$(jq -r '.config.worktree_path // ""' "${plan_dir}/plan-state.json" 2>/dev/null || true)"
    fi
    # 降噪（2026-11-24 实测反馈）：未声明时静默落回当前目录；只有「声明了但失效」才打印 note。
    declared_present=0
    [ -n "$declared" ] && declared_present=1
    if [ -n "$declared" ] && [ -d "$declared" ]; then
      declared="$(cd -- "$declared" && pwd -P)"
      wt_top="$(git -C "$declared" rev-parse --show-toplevel 2>/dev/null || true)"
      if [ -n "$wt_top" ] && [ "$(cd -- "$wt_top" 2>/dev/null && pwd -P)" = "$declared" ]; then
        r="$declared"; valid=1
      fi
    fi
    if [ "$valid" -eq 0 ]; then
      if [ "$declared_present" -eq 1 ]; then
        printf '[git-baseline] note: declared worktree_path invalid or absent, falling back to CWD\n'
      fi
      r="$(git rev-parse --show-toplevel 2>/dev/null || true)"
    fi
  fi
  [ -n "$r" ] && [ -d "$r" ] || return 2
  r="$(cd -- "$r" && pwd -P)"
  [ "$(git -C "$r" rev-parse --is-inside-work-tree 2>/dev/null || true)" = true ] || return 2
  repo="$r"
  # 链接工作树判定：git-dir 与 common-dir 不同即为 worktree
  gd="$(cd -- "$repo" && git rev-parse --absolute-git-dir 2>/dev/null || true)"
  gcd="$(cd -- "$repo" && readlink -f -- "$(git rev-parse --git-common-dir 2>/dev/null || printf '.')" 2>/dev/null || true)"
  if [ -n "$gd" ] && [ -n "$gcd" ] && [ "$gd" != "$gcd" ]; then
    repo_mode="worktree"
  else
    repo_mode="direct"
  fi
  return 0
}

if ! resolve_repo; then
  printf '[git-baseline] SKIP degraded: NO_GIT\n'
  exit 2
fi

# 本工具自己的机器证据（sidecar/报告）不参与基线/差异比对：它们由本命令反复改写，
# 若纳入 diff 会self-referential 产生无意义的删除行并让每次 diff 恒 FAIL。
# [2026-11-30] 扩面：框架自产物（planctl .history/** 分卷裁旧、规范基线门重写 .spec-*final/baseline.json、
# sync-todos --index 全量重生成 plans/INDEX.md）属同类 self-referential 噪音，按相同原则排除；
# 粒度只限这几类，禁止排除 plans/** 整目录。
# [2026-12-01 修 bug] git add -A 对被 .gitignore 覆盖的路径若带 :(exclude) pathspec 会报
# "The following paths are ignored ... Use -f"（rc=1）；但这些自产物仍须排除出基线树。
# 方案：EXCLUDE_REL_PATHS 存 repo 相对纯路径（无 :(exclude)），make_tree 在 git add -A 后
# 用 git rm -r --cached --ignore-unmatch 从临时索引移除；EXCLUDE_PATHSPECS 由其派生为 :(exclude)
# 形式，仅供 git diff/status 等不受 ignored-pathspec 限制的消费者使用。
EXCLUDE_REL_PATHS=()
EXCLUDE_PATHSPECS=()
case "$plan_dir" in
  "$repo")
    EXCLUDE_REL_PATHS+=('.git-baseline.json' '.git-baseline-report.md' '.diff-manifest.json' '.history' '.attest-cache' '.spec-final.json' '.spec-baseline.json') ;;
  "$repo"/*)
    rel_plan="${plan_dir#$repo/}"
    EXCLUDE_REL_PATHS+=("${rel_plan}/.git-baseline.json" "${rel_plan}/.git-baseline-report.md" "${rel_plan}/.diff-manifest.json" "${rel_plan}/.history" "${rel_plan}/.attest-cache" "${rel_plan}/.spec-final.json" "${rel_plan}/.spec-baseline.json")
    case "$rel_plan" in
      plans/*) EXCLUDE_REL_PATHS+=('plans/INDEX.md') ;;
    esac ;;
esac
for _ep in "${EXCLUDE_REL_PATHS[@]+"${EXCLUDE_REL_PATHS[@]}"}"; do EXCLUDE_PATHSPECS+=(":(exclude)${_ep}"); done
unset _ep

# ─────────────────────────── sidecar 原子写入 ───────────────────────────

sc_get() { # sc_get <jq-filter> — 读 sidecar 单值，缺失给空
  [ -f "$sidecar" ] || { printf ''; return 0; }
  jq -r "$1" "$sidecar" 2>/dev/null || true
}

sc_ensure() { # 首次建立完整骨架（所有契约字段齐全）
  [ -f "$sidecar" ] && return 0
  local tmp
  tmp="$(mktemp "${plan_dir}/.git-baseline.tmp.XXXXXX")" || return 2
  if jq -n --arg tid "$task_id" --arg root "$repo" --arg mode "$repo_mode" --arg at "$now" \
    '{schema:1,task_id:$tid,repo_root:$root,mode:$mode,baseline_ref:"",baseline_sha:"",
      baseline_tree:"",created_at:$at,file_count:0,seed:"real-index-copy",late:false,
      mustkeep:{count:0,empty:true,source:"missing"},checkpoints:[],files:[],
      last_diff:{at:"",from_ref:"",report:"",added:0,modified:0,deleted:0,out_of_scope:0,
                 deleted_lines:0,unresolved:0,mustkeep_lost:0,items:[]},disposal:[],real_commits:[]}' > "$tmp"; then
    mv -f -- "$tmp" "$sidecar"
  else
    rm -f -- "$tmp"; return 2
  fi
}

sc_apply() { # sc_apply <filter> [--arg|--argjson|--slurpfile NAME VALUE ...] — jq 改 + 同目录 tmp + mv 原子替换
  # [2026-12-01 修 bug] 支持 --slurpfile：大 diff 时 items/mk_lost 用 --argjson 会触发
  # "Argument list too long"（execve 参数上限）；改为写临时文件 + --slurpfile，filter 内用 $x[0]。
  local filter="$1"; shift
  local opts=()
  while [ $# -gt 0 ]; do
    case "$1" in
      --arg|--argjson|--slurpfile) opts+=("$1" "$2" "$3"); shift 3 ;;
      *) return 2 ;;
    esac
  done
  local tmp rc=0
  tmp="$(mktemp "${plan_dir}/.git-baseline.tmp.XXXXXX")" || return 2
  if jq "${opts[@]}" "$filter" "$sidecar" > "$tmp"; then
    mv -f -- "$tmp" "$sidecar"
  else
    rc=$?; rm -f -- "$tmp"; return "$rc"
  fi
}

# ─────────────────────────── 非侵入树生成 ───────────────────────────

CUR_TREE=""
make_tree() {
  # 关键：真实索引副本做种子，不能 mktemp 出 0 字节文件当索引（git 报 index file smaller than expected）；
  # 也不能用空索引 git add -A（仓内嵌套 .git 时报 does not have a commit checked out）。
  # 全过程 GIT_INDEX_FILE 指向工作树外临时索引，真实索引/HEAD/工作树均不被写。
  local idxdir idx realidx rc=0
  idxdir="$(mktemp -d "${TMPDIR:-/tmp}/git-baseline.XXXXXX")" || return 2
  CLEANUP_DIRS+=("$idxdir")
  idx="${idxdir}/index"   # 必须不存在，由 cp 创建
  realidx="$(git -C "$repo" rev-parse --git-path index 2>/dev/null || true)"
  if [ -z "$realidx" ]; then
    printf '[git-baseline] ERROR NO_INDEX\n'; return 2
  fi
  case "$realidx" in /*) ;; *) realidx="${repo}/${realidx}" ;; esac
  if [ ! -f "$realidx" ]; then
    printf '[git-baseline] ERROR NO_INDEX\n'; return 2
  fi
  cp -- "$realidx" "$idx" || return 2
  # [2026-11-24 修 bug] 真实索引带 stat 缓存；「同大小 + 同秒 mtime」的内容改动会被 git add 跳过，
  # 当前树漏掉该改动（实测二进制夹具偶发漏报）。用 ls-files -s | update-index --index-info 重建
  # 临时索引，抹掉 stat 信息，强制 git add 按内容重新 hash；真实索引仍完全不动。
  if ! ( cd -- "$repo" && export GIT_INDEX_FILE="$idx" && git ls-files -s -z | git update-index -z --index-info ); then
    printf '[git-baseline] ERROR INDEX_RESET_FAILED\n' >&2; return 2
  fi

  # nested 未出生仓排除仍用 :(exclude)（不被 .gitignore 覆盖，无 "ignored pathspec" 风险）；
  # 框架自产物排除改走 add 后 git rm --cached（见下），避免 add 因 ignored pathspec 报错。
  local -a add_specs=()
  local ent d comp prefix
  declare -A seen_nested=()
  # [2026-11-24] 未出生的嵌套 git 仓（nested/.git 且无 HEAD）会让 git add -A 直接报
  # "does not have a commit checked out"。这类仓不是本次被改的树，显式用 pathspec 排除其顶层路径；
  # 有 HEAD 的嵌套仓仍按 git 原生语义作为 gitlink 放入树，不排除。
  while IFS= read -r -d '' ent; do
    case "$ent" in */) d="${ent%/}" ;; *) continue ;; esac
    local -a parts=()
    IFS='/' read -ra parts <<< "$d"
    prefix=""
    for comp in "${parts[@]}"; do
      prefix="${prefix:+$prefix/}$comp"
      if [ -e "${repo}/${prefix}/.git" ] && [ -z "${seen_nested[$prefix]:-}" ] \
         && ! git -C "${repo}/${prefix}" rev-parse --verify --quiet HEAD >/dev/null 2>&1; then
        add_specs+=(":(exclude)$prefix"); seen_nested["$prefix"]=1
        break
      fi
    done
  done < <(git -C "$repo" ls-files --others --exclude-standard -z 2>/dev/null || true)

  # 有排除项时必须给 " -- . " 作为正 pathspec，否则 git 只按排除模式理解命令
  if ! ( cd -- "$repo" && GIT_INDEX_FILE="$idx" git add -A -- . "${add_specs[@]}" ); then
    printf '[git-baseline] ERROR ADD_FAILED\n' >&2; return 2
  fi
  # 从临时索引剥离框架自产物（无论 tracked/untracked/ignored）；不触及工作树与真实索引。
  if [ "${#EXCLUDE_REL_PATHS[@]}" -gt 0 ]; then
    ( cd -- "$repo" && GIT_INDEX_FILE="$idx" git rm -r --cached --ignore-unmatch -q -- "${EXCLUDE_REL_PATHS[@]}" ) || true
  fi
  CUR_TREE="$(cd -- "$repo" && GIT_INDEX_FILE="$idx" git write-tree)" || { rc=$?; return "$rc"; }
  return 0
}

commit_tree() { # commit_tree <tree> <message> [parent] — 输出 sha；HEAD 未出生时不带 -p
  local tree="$1" msg="$2" parent="${3:-}" sha=""
  # 无用户身份的裸环境也要能生成证据提交（不改仓库 config）
  : "${GIT_AUTHOR_NAME:=task-planner}"; export GIT_AUTHOR_NAME
  : "${GIT_AUTHOR_EMAIL:=task-planner@localhost}"; export GIT_AUTHOR_EMAIL
  : "${GIT_COMMITTER_NAME:=task-planner}"; export GIT_COMMITTER_NAME
  : "${GIT_COMMITTER_EMAIL:=task-planner@localhost}"; export GIT_COMMITTER_EMAIL
  if [ -n "$parent" ] && git -C "$repo" cat-file -e "${parent}^{commit}" 2>/dev/null; then
    sha="$(git -C "$repo" commit-tree "$tree" -p "$parent" -m "$msg")" || return 2
  else
    sha="$(git -C "$repo" commit-tree "$tree" -m "$msg")" || return 2
  fi
  printf '%s' "$sha"
}

count_tree_files() { # count_tree_files <tree> — 基线文件数
  git -C "$repo" ls-tree -r --name-only "$1" 2>/dev/null | grep -c . || true
}

# ─────────────────────────── mustkeep 采集 ───────────────────────────

MK_ID=(); MK_VERB=(); MK_TARGET=(); MK_ANCHOR=(); mk_source="missing"
mk_collect() {
  # 调用同目录 lib/plan-recovery.sh mustkeep <plan-dir>；输出 TSV: id \t verbatim \t target \t anchor
  # [2026-11-24] 库尚不存在或调用失败时按空处理并标 source=missing（MUSTKEEP-EMPTY 只是提示，阻断由门决定）
  MK_ID=(); MK_VERB=(); MK_TARGET=(); MK_ANCHOR=(); mk_source="missing"
  local lib script_dir tsv="" rc=0 id vb tg an
  script_dir="$(dirname -- "$(readlink -f -- "$0")")"
  lib="${script_dir}/lib/plan-recovery.sh"
  if [ -f "$lib" ]; then
    tsv="$(bash "$lib" mustkeep "$plan_dir" 2>/dev/null)" || rc=$?
    if [ "$rc" -eq 0 ]; then
      mk_source="lib"
    else
      printf '[git-baseline] WARN mustkeep 库调用失败 rc=%s，按空处理\n' "$rc" >&2
    fi
  fi
  if [ -n "$tsv" ]; then
    while IFS=$'\t' read -r id vb tg an; do
      id="${id%$'\r'}"; vb="${vb%$'\r'}"; tg="${tg%$'\r'}"; an="${an%$'\r'}"
      [ -n "$id" ] || continue
      # [2026-11-24 实测反馈] MK-NA = 计划声明「无既有事实需保」的占位项，verbatim 是理由、target=n/a；
      # 它不是可查证的必保事实，不能计入数量、更不能查证成永久 LOST。大小写不敏感。
      case "${id^^}" in MK-NA) continue ;; esac
      MK_ID+=("$id"); MK_VERB+=("$vb"); MK_TARGET+=("$tg"); MK_ANCHOR+=("${an:-}")
    done <<< "$tsv"
  fi
}

# ─────────────────────────── 授权锚（防事后自补授权） ───────────────────────────

AUTH_NDEC=""; AUTH_NLOG=""
refresh_auth_anchor() {
  # [2026-11-24 P1 修复] 授权凭据在 snapshot / anchor-auth 时固化进 sidecar；之后执行体自补
  # plan-state.json.decisions 或自写 user-session-log.md 的 `>` 行都不再被 dispose 采信。
  # decisions = {id, text=decision+rationale}；userlog = `^>` 行去掉 > 前缀后的逐行文本。
  local ps="${plan_dir}/plan-state.json" ulog="${plan_dir}/user-session-log.md"
  local dec='[]' ul='[]'
  if [ -f "$ps" ]; then
    dec="$(jq -c '[.decisions[]? | select(type == "object") | {id:(.id // ""), text:((.decision // "") + " " + (.rationale // ""))}]' "$ps" 2>/dev/null || printf '[]')"
  fi
  if [ -f "$ulog" ]; then
    ul="$(grep -E '^>' "$ulog" 2>/dev/null | sed -e 's/^>[[:space:]]*//' -e 's/\r$//' \
          | jq -Rs 'split("\n") | map(select(length > 0))' 2>/dev/null || printf '[]')"
  fi
  [ -n "$dec" ] || dec='[]'; [ -n "$ul" ] || ul='[]'
  sc_apply '(.auth_anchor = {at:$at,decisions:$dec,userlog:$ul})' \
    --arg at "$now" --argjson dec "$dec" --argjson ul "$ul" || return 2
  AUTH_NDEC="$(printf '%s' "$dec" | jq 'length' 2>/dev/null || printf '0')"
  AUTH_NLOG="$(printf '%s' "$ul" | jq 'length' 2>/dev/null || printf '0')"
  return 0
}

cmd_anchor_auth() { # 只刷新授权锚，不动 baseline / checkpoint
  require_sidecar_repo
  refresh_auth_anchor || die 2 "auth_anchor 写入失败"
  printf '[git-baseline] AUTH ANCHOR decisions=%s userlog=%s\n' "$AUTH_NDEC" "$AUTH_NLOG"
}

# ─────────────────────────── 存量脏文件锚（非本任务偏移） ───────────────────────────

PREEXIST_N=0
refresh_preexisting_anchor() {
  # [2026-11-24] 基线若来自干净 worktree，任务开始前别人留下的未提交改动会被 diff 误判为本任务偏移。
  # 首次 snapshot / 显式 anchor-preexisting 时把当时的工作树脏文件（含未跟踪、相对 HEAD）按内容 blob
  # 固化；diff 时仅当 path 与 blob 都未变才豁免。本任务侧车/报告自身必须排除，否则每轮都会自豁免。
  # [2026-11-24 补漏] D 项（任务前已删除的文件）工作树无内容可 hash，改锚 HEAD:<path> 的 blob 并标
  # deleted=true；否则这类存量删除会被当成任务偏移，终验门永远阻断。
  local -a items=() skips=() paths=()
  local s
  for s in "${EXCLUDE_PATHSPECS[@]}"; do skips+=("${s#:(exclude)}"); done
  local rec st p oldp f blob
  while IFS= read -r -d '' rec; do
    st="${rec:0:2}"; p="${rec:3}"
    case "$st" in R*|C*) IFS= read -r -d '' oldp || oldp="" ;; esac  # 重名记录多一条 old path
    [ -n "$p" ] || continue
    paths=("$p")
    case "$p" in
      */) paths=()
          # status -z 对未跟踪目录只报目录，展开为其中的文件，才能与 diff 的文件级 path 对齐
          while IFS= read -r -d '' f; do paths+=("$f"); done \
            < <(git -C "$repo" ls-files --others --exclude-standard -z -- "$p" 2>/dev/null || true) ;;
    esac
    for f in "${paths[@]}"; do
      local skip=0 q
      for q in "${skips[@]}"; do [ "$q" = "$f" ] && skip=1; done
      [ "$skip" -eq 0 ] || continue
      if [ -f "${repo}/${f}" ]; then
        blob="$(git -C "$repo" hash-object -- "$f" 2>/dev/null || true)"
        [ -n "$blob" ] || continue
        items+=("$(jq -nc --arg path "$f" --arg blob "$blob" '{path:$path,blob:$blob}')")
      else
        # D 项：锚定 HEAD 中该路径的 blob，并标 deleted=true（工作树 hash-object 不可用）
        blob="$(git -C "$repo" rev-parse "HEAD:${f}" 2>/dev/null || true)"
        [ -n "$blob" ] || continue
        items+=("$(jq -nc --arg path "$f" --arg blob "$blob" '{path:$path,blob:$blob,deleted:true}')")
      fi
    done
  done < <(git -C "$repo" status --porcelain -z 2>/dev/null || true)
  local arrjson
  arrjson="[$(IFS=,; printf '%s' "${items[*]:-}")]"
  sc_apply '(.preexisting_dirty = $v)' --argjson v "$arrjson" || return 2
  PREEXIST_N=${#items[@]}
  return 0
}

cmd_anchor_preexisting() {
  require_sidecar_repo
  refresh_preexisting_anchor || die 2 "preexisting_dirty 写入失败"
  printf '[git-baseline] PREEXISTING DIRTY n=%s\n' "$PREEXIST_N"
}

# ─────────────────────────── 路径安全 ───────────────────────────

norm_path() { # 拒绝绝对路径与 .. 穿越，去掉开头 ./；路径含空格安全
  local p="$1"
  case "$p" in /*) return 1 ;; esac
  case "/${p}/" in */../*) return 1 ;; esac
  while [ "${p#./}" != "$p" ]; do p="${p#./}"; done
  [ -n "$p" ] || return 1
  printf '%s' "$p"
}

# ─────────────────────────── 处置校验（dispose 与 diff 共用同一规则） ───────────────────────────

DREASON=""
validate_disposal() { # validate_disposal <path> <state> <evidence> [mkitems: 每行 id<TAB>verbatim]
  # [2026-11-24 P1 修复] authorized 只认 snapshot/anchor-auth 固化的 sidecar.auth_anchor，
  # 绝不读当前 plan-state.json / user-session-log.md——执行体可在删必保项后自补 D 与 > 原话洗白。
  #   a) D 号精确命中 auth_anchor.decisions[].id；b) 原话命中 auth_anchor.userlog[] 某行；
  #   c) 该 path 有 mustkeep_lost 时，锚内决定文本必须点名 MK 编号或 verbatim 原文。
  local p="$1" state="$2" evidence="$3" mkitems="${4:-}"
  local seg dpart upart d u rc=0 found f seg2 mid mverb dtext anchor_log
  DREASON=""
  case "$state" in
    retained|fixed)
      [ -n "$evidence" ] || { DREASON="evidence 为空"; return 1; }
      local IFS='|'
      local -a segs=()
      read -ra segs <<< "$evidence"
      [ "${#segs[@]}" -gt 0 ] || { DREASON="evidence 无片段"; return 1; }
      local IFS=$' \t\n'
      for seg in "${segs[@]}"; do
        [ -n "$seg" ] || { DREASON="evidence 含空片段"; return 1; }
        [ "${#seg}" -ge 4 ] || { DREASON="片段不足 4 字: $seg"; return 1; }
        if ! grep -qF -- "$seg" "${repo}/${p}" 2>/dev/null; then
          DREASON="片段未命中当前文件: $seg"; return 1
        fi
      done
      # 该文件存在 mustkeep_lost 时，证据片段必须逐条包含丢失原文（执行体自填其它片段无效）
      if [ -n "$mkitems" ]; then
        while IFS=$'\t' read -r mid mverb; do
          [ -n "$mid$mverb" ] || continue
          found=0
          for seg2 in "${segs[@]}"; do
            if [ -n "$mverb" ] && [ "$seg2" = "$mverb" ]; then found=1; break; fi
          done
          [ "$found" -eq 1 ] || { DREASON="缺少 mustkeep 原文片段: ${mverb:-$mid}"; return 1; }
        done <<< "$mkitems"
      fi
      # [P1 修复] deleted 原文约束：该 path 有 deleted 项时，证据至少含一条被删原文；
      # 只凭「任意 ≥4 字存活片段」不能洗白删除。无 deleted 项时保持旧行为。
      local dverbs
      dverbs="$(jq -r --arg p "$p" '.last_diff.items[]? | select(.kind=="deleted" and .path==$p) | .verbatim' "$sidecar" 2>/dev/null || true)"
      if [ -n "$dverbs" ]; then
        found=0
        while IFS= read -r seg2; do
          [ -n "$seg2" ] || continue
          for seg in "${segs[@]}"; do
            if [ "$seg" = "$seg2" ]; then found=1; break; fi
          done
          if [ "$found" -eq 1 ]; then break; fi
        done <<< "$dverbs"
        [ "$found" -eq 1 ] || { DREASON="retained/fixed 证据未包含被删原文（deleted 项）"; return 1; }
      fi
      return 0 ;;
    ledger)
      # [2026-12-05 task-gitbaseline-ledger-20261205 F9] 权威源簿记删除放行态（仅 plan-state.json）：
      # evidence=逗号分隔被删 id/顶层键；双向校验——①每个点名 id 真在 baseline 存在且当前不存在
      #（防点名未删项洗白）②差集须被 evidence 全覆盖（防漏点名绕过）。mustkeep 机制照常。
      if [ "$(basename -- "$p")" != "plan-state.json" ]; then
        DREASON="ledger 态仅适用于 plan-state.json（其他文件用 retained/authorized/restored/fixed）"; return 1
      fi
      local delsegs_all want_id cov found3
      delsegs_all="$(ledger_deleted_ids "$p")" || { DREASON="${DREASON:-ledger 差集校验失败}"; return 1; }
      [ -n "$delsegs_all" ] || { DREASON="无删除差异，无需 dispose（diff 自动放行）"; return 1; }
      [ -n "$evidence" ] || { DREASON="ledger 需 --evidence 点名被删 id（逗号分隔）"; return 1; }
      # ① evidence 逐个点名 → 必须真在差集内
      local IFS=','
      read -ra want_ids <<< "$evidence"
      local IFS=$' \t\n'
      for want_id in "${want_ids[@]}"; do
        want_id="$(printf '%s' "$want_id" | tr -d '[:space:]')"
        [ -n "$want_id" ] || continue
        case ",$delsegs_all," in *",$want_id,"*) ;; *) DREASON="点名的 id 未真被删除（不在 baseline vs 当前差集）: $want_id"; return 1 ;; esac
      done
      # ② 差集逐个 → 必须被 evidence 点名（全覆盖，防漏报绕过）
      cov=1
      local IFS=','
      read -ra all_arr <<< "$delsegs_all"
      local IFS=$' \t\n'
      for want_id in "${all_arr[@]}"; do
        found3=0
        for seg in "${want_ids[@]}"; do
          seg="$(printf '%s' "$seg" | tr -d '[:space:]')"
          [ "$seg" = "$want_id" ] && { found3=1; break; }
        done
        [ "$found3" -eq 1 ] || { DREASON="差集存在未被点名的删除项: $want_id"; cov=0; break; }
      done
      [ "$cov" -eq 1 ] || return 1
      return 0 ;;
    authorized)
      local IFS='|'
      local -a parts=()
      read -ra parts <<< "$evidence"
      local IFS=$' \t\n'
      [ "${#parts[@]}" -eq 2 ] || { DREASON="authorized 证据须为 decisions:<D号>|用户原话:<片段>"; return 1; }
      dpart="${parts[0]}"; upart="${parts[1]}"
      case "$dpart" in decisions:*) d="${dpart#decisions:}" ;; *) DREASON="缺少 decisions: 前缀"; return 1 ;; esac
      case "$upart" in 用户原话:*) u="${upart#用户原话:}" ;; *) DREASON="缺少 用户原话: 前缀"; return 1 ;; esac
      [ -n "$d" ] || { DREASON="D 编号为空"; return 1; }
      [ "${#u}" -ge 4 ] || { DREASON="用户原话片段不足 4 字"; return 1; }
      # 授权锚缺失 = 不可授权（老侧车须 snapshot --force 或 anchor-auth 显式补锚）
      if [ "$(jq -r 'if (.auth_anchor|type)=="object" then "1" else "0" end' "$sidecar" 2>/dev/null || printf '0')" != 1 ]; then
        DREASON="AUTH-ANCHOR-MISSING"; return 1
      fi
      # a) D 号精确命中锚内 decisions[].id，同时取出锚内决定文本供 c) 点名核对
      dtext="$(jq -r --arg d "$d" \
        '[.auth_anchor.decisions[]? | select(.id == $d) | .text] | join("\n")' \
        "$sidecar" 2>/dev/null || true)"
      [ "$(printf '%s' "$dtext" | tr -d '[:space:]')" != "" ] \
        || { DREASON="锚内 decisions 查无精确 D 编号 $d"; return 1; }
      # b) 用户原话只认锚内 userlog[] 的某一行（逐行 grep -F，不跨行拼接）
      anchor_log="$(jq -r '.auth_anchor.userlog[]?' "$sidecar" 2>/dev/null || true)"
      if ! printf '%s\n' "$anchor_log" | grep -qF -- "$u"; then
        DREASON="用户原话片段不在授权锚 userlog 中: $u"; return 1
      fi
      # c) 必保项丢失时，决定文本必须点名 MK 编号或 verbatim，防无关授权豁免
      if [ -n "$mkitems" ]; then
        while IFS=$'\t' read -r mid mverb; do
          [ -n "$mid$mverb" ] || continue
          found=0
          if [ -n "$mid" ] && printf '%s\n' "$dtext" | grep -qF -- "$mid"; then found=1; fi
          if [ "$found" -eq 0 ] && [ -n "$mverb" ] && printf '%s\n' "$dtext" | grep -qF -- "$mverb"; then found=1; fi
          [ "$found" -eq 1 ] || { DREASON="授权决定未点名必保项 ${mid:-$mverb}"; return 1; }
        done <<< "$mkitems"
      fi
      return 0 ;;
    restored)
      local sha
      sha="$(sc_get '.baseline_sha // ""')"
      [ -n "$sha" ] || { DREASON="无基线 sha"; return 1; }
      git -C "$repo" cat-file -e "${sha}:${p}" 2>/dev/null || { DREASON="基线中无此路径"; return 1; }
      rc=0
      git -C "$repo" diff --quiet "$sha" -- "$p" 2>/dev/null || rc=$?
      [ "$rc" -eq 0 ] || { DREASON="当前内容与基线不一致"; return 1; }
      return 0 ;;
    volatile)
      # 窄口硬化（2026-11-30）：volatile 仅用于机器生成的明确状态快照值抖动。
      # 路径白名单：文件名必须匹配 *.spec-final.json 或 *.spec-baseline.json（含以点开头
      # 的同族如 .spec-final.json）。其它任何 .json（业务 data.json / plan-state.json 等）
      # 一律拒绝，防止业务数据借 volatile 绕过防倒退门。
      # 结构化比较：允许差异仅限白名单易变字段值（at/updated_at/generated_at/timestamp/ts）。
      # 数组长度须相同且逐元素递归比较；对象键集任意层级须相同；值类型须相同；数组项/键增删拒绝。
      local dverbs vmatch vcmp_rc vcmp_out base
      base="$(basename -- "$p")"
      case "$base" in
        *.spec-final.json|*.spec-baseline.json) ;;
        *) DREASON="volatile 路径白名单拒绝: 仅允许 *.spec-final.json / *.spec-baseline.json（机器生成快照），拒绝 $p"; return 1 ;;
      esac
      [ -n "$evidence" ] || { DREASON="evidence 为空"; return 1; }
      dverbs="$(jq -r --arg p "$p" '.last_diff.items[]? | select(.kind=="deleted" and .path==$p) | .verbatim' "$sidecar" 2>/dev/null || true)"
      [ -n "$dverbs" ] || { DREASON="无 deleted verbatim 可匹配"; return 1; }
      vmatch=0
      while IFS= read -r seg2; do
        [ -n "$seg2" ] || continue
        if [ "$evidence" = "$seg2" ]; then vmatch=1; break; fi
      done <<< "$dverbs"
      [ "$vmatch" -eq 1 ] || { DREASON="evidence 未逐字命中 deleted verbatim"; return 1; }
      [ -f "${repo}/${p}" ] || { DREASON="当前文件不存在: $p"; return 1; }
      # 结构化递归比较：旧内容来自 evidence(deleted verbatim)，新内容为当前文件。
      # Why：白名单是「时间戳抖动」，不是「子树放行」。
      # 规则：白名单字段(at/updated_at/generated_at/timestamp/ts)仅当其值为标量时豁免该标量值比较；
      # 若白名单字段值为 object/array，必须 allow_val=False 递归严格比较（键集/数组长度/类型/值全部严格）。
      # 非白名单字段一律严格比较；allow_val 不向容器子树传播。
      vcmp_out="$(printf '%s' "$evidence" | python3 -c '
import json, sys
path_new = sys.argv[1]
ALLOW = {"at","updated_at","generated_at","timestamp","ts"}
try:
    old = json.load(sys.stdin)
except Exception as e:
    print("旧内容 JSON 解析失败: %s" % e)
    sys.exit(2)
try:
    with open(path_new, "r", encoding="utf-8") as f:
        new = json.load(f)
except Exception as e:
    print("当前文件 JSON 解析失败: %s" % e)
    sys.exit(2)

def typ(v):
    if isinstance(v, dict): return "object"
    if isinstance(v, list): return "array"
    if isinstance(v, bool): return "bool"
    if isinstance(v, int) and not isinstance(v, bool): return "int"
    if isinstance(v, float): return "float"
    if isinstance(v, str): return "str"
    if v is None: return "null"
    return type(v).__name__

def is_scalar(v):
    # 标量：可作为“时间戳抖动”值豁免的叶子；容器(object/array)不豁免。
    return not isinstance(v, (dict, list))

def walk(o, n, p, allow_val=False):
    # 结构不变量在任意层级强制：类型相同、对象键集相同、数组长度相同。
    # allow_val=True 仅豁免当前标量节点的值比较；它绝不向容器子树传播。
    # Why：白名单是“时间戳抖动”，不是“子树放行”——白名单字段值为 object/array 时必须严格递归比较。
    to, tn = typ(o), typ(n)
    if to != tn:
        return "%s 类型变化: %s -> %s" % (p, to, tn)
    if isinstance(o, dict):
        ko, kn = list(o.keys()), list(n.keys())
        so, sn = set(ko), set(kn)
        for k in ko:
            if k not in sn:
                return "%s.%s 丢失" % (p, k) if p != "$" else "%s 丢失" % k
        for k in kn:
            if k not in so:
                return "%s.%s 新增" % (p, k) if p != "$" else "%s 新增" % k
        for k in ko:
            child = "%s.%s" % (p, k) if p != "$" else k
            # 白名单字段仅在值为标量时豁免值比较；object/array 值强制 allow_val=False 严格递归。
            child_allow = (k in ALLOW) and is_scalar(o[k]) and is_scalar(n[k])
            r = walk(o[k], n[k], child, child_allow)
            if r:
                return r
        return None
    if isinstance(o, list):
        if len(o) != len(n):
            return "%s 数组长度变化: %d -> %d" % (p, len(o), len(n))
        for i, (oi, ni) in enumerate(zip(o, n)):
            # 数组元素不继承 allow_val：白名单豁免只针对命名字段的标量值，不是子树放行。
            r = walk(oi, ni, "%s[%d]" % (p, i), False)
            if r:
                return r
        return None
    # 标量：非白名单字段值必须完全相同；白名单标量字段仅豁免值变化。
    if (not allow_val) and o != n:
        return "%s 值变化" % p
    return None

err = walk(old, new, "$")
if err:
    print(err)
    sys.exit(1)
sys.exit(0)
' "$repo/$p" 2>&1)" && vcmp_rc=0 || vcmp_rc=$?
      if [ "$vcmp_rc" -ne 0 ]; then
        DREASON="volatile 结构化比较拒绝: ${vcmp_out:-python3 比较失败 rc=$vcmp_rc}"
        return 1
      fi
      return 0 ;;
    *) DREASON="非法 state: $state"; return 1 ;;
  esac
}

mk_verbs_sidecar() { # 从 sidecar.last_diff.items 取指定 path 的丢失项，每行 id<TAB>verbatim
  local p="$1"
  jq -r --arg p "$p" \
    '.last_diff.items[]? | select(.kind=="mustkeep_lost" and .path==$p) | [(.id // ""), (.verbatim // "")] | @tsv' \
    "$sidecar" 2>/dev/null || true
}

# ─────────────────────────── snapshot ───────────────────────────

refresh_baseline_sidecar() { # 幂等/强制共用：刷新基线字段，保留原 created_at
  local sha="$1" tree="$2" ref="$3" cnt created mkcount mkempty
  cnt="$(count_tree_files "$tree")"
  created="$(sc_get '.created_at // ""')"
  [ -n "$created" ] || created="$now"
  mk_collect
  mkcount=${#MK_ID[@]}
  mkempty=true; [ "$mkcount" -eq 0 ] || mkempty=false
  sc_apply '(.repo_root=$root) | (.mode=$mode) | (.baseline_ref=$ref) | (.baseline_sha=$sha) |
    (.baseline_tree=$tree) | (.created_at=$at) | (.file_count=$cnt) | (.seed="real-index-copy") |
    (.late=(if $late=="1" then true else .late end)) |
    (.mustkeep={count:$mkcount,empty:$mkempty,source:$mksrc})' \
    --arg root "$repo" --arg mode "$repo_mode" --arg ref "$ref" --arg sha "$sha" \
    --arg tree "$tree" --arg at "$created" --argjson cnt "$cnt" --arg late "$late" \
    --arg mksrc "$mk_source" --argjson mkcount "$mkcount" --argjson mkempty "$mkempty" \
    || die 2 "sidecar 基线字段写入失败"
  if [ "$mkcount" -eq 0 ]; then printf 'MUSTKEEP-EMPTY\n'; fi
}

cmd_snapshot() {
  local ref="refs/task-baseline/${task_id}" sha tree existing_root
  sc_ensure || die 2 "sidecar 初始化失败"
  existing_root="$(sc_get '.repo_root // ""')"

  # 幂等：ref 已存在且未 --force → 不改基线，只刷新 sidecar
  if [ "$force" -eq 0 ] && git -C "$repo" show-ref --verify --quiet "$ref"; then
    sha="$(git -C "$repo" rev-parse --verify "$ref")"
    tree="$(git -C "$repo" rev-parse --verify "${sha}^{tree}")"
    refresh_baseline_sidecar "$sha" "$tree" "$ref"
    printf '[git-baseline] BASELINE %s (idempotent)\n' "$ref"
    return 0
  fi

  # 强制重打但仓库变了 → 拒绝（防把别的树当基线）
  if [ "$force" -eq 1 ] && [ -n "$existing_root" ] && [ "$existing_root" != "$repo" ]; then
    die 2 "sidecar.repo_root=$existing_root 与本次仓库 $repo 不同；请传 --repo $existing_root"
  fi

  make_tree || die 2 "生成基线树失败"
  tree="$CUR_TREE"
  sha="$(commit_tree "$tree" "task-baseline ${task_id}" "$(git -C "$repo" rev-parse --verify --quiet HEAD 2>/dev/null || true)")" \
    || die 2 "commit-tree 失败"
  git -C "$repo" update-ref "$ref" "$sha" || die 2 "update-ref 失败"
  refresh_baseline_sidecar "$sha" "$tree" "$ref"
  # 仅在真正建/重打基线时固化各锚；幂等重跑不刷新（避免事后自补授权/存量偏移借 snapshot 洗白）
  refresh_auth_anchor || die 2 "snapshot 授权锚写入失败"
  refresh_preexisting_anchor || die 2 "snapshot 存量脏文件锚写入失败"
  printf '[git-baseline] BASELINE %s\n' "$ref"
}

# ─────────────────────────── checkpoint ───────────────────────────

CHECKPOINT_REF=""; CHECKPOINT_SHA=""
write_checkpoint() { # write_checkpoint <ref安全label> <原始label>
  local safe="$1" raw="$2" n ref parent sha tree
  [ -f "$sidecar" ] || return 3
  n="$(jq -r '.checkpoints|length+1' "$sidecar" 2>/dev/null || true)"
  [ -n "$n" ] && [ "$n" != null ] || n=1
  ref="$(printf 'refs/task-checkpoint/%s/%03d-%s' "$task_id" "$n" "$safe")"
  parent="$(jq -r '.checkpoints[-1].sha // ""' "$sidecar" 2>/dev/null || true)"
  if [ -z "$parent" ] || [ "$parent" = null ]; then
    parent="$(git -C "$repo" rev-parse --verify --quiet HEAD 2>/dev/null || true)"
  fi
  make_tree || return 2
  tree="$CUR_TREE"
  sha="$(commit_tree "$tree" "task-checkpoint ${task_id} ${raw}" "$parent")" || return 2
  git -C "$repo" update-ref "$ref" "$sha" || return 2
  sc_apply '(.checkpoints += [{n:$n,label:$label,ref:$ref,sha:$sha,tree:$tree,at:$at}])' \
    --argjson n "$n" --arg label "$raw" --arg ref "$ref" --arg sha "$sha" \
    --arg tree "$tree" --arg at "$now" || return 2
  CHECKPOINT_REF="$ref"; CHECKPOINT_SHA="$sha"
  return 0
}

require_sidecar_repo() { # 有基线 + repo_root 对账，防拿错树做对照
  [ -f "$sidecar" ] || die 3 "NO_BASELINE（先跑 snapshot）"
  local root
  root="$(sc_get '.repo_root // ""')"
  [ "$root" = "$repo" ] || die 2 "sidecar.repo_root=$root 与当前仓库 $repo 不同；请传 --repo $root"
}

cmd_checkpoint() {
  require_sidecar_repo
  [ -n "$label" ] || die 1 "checkpoint 需 --label <id>"
  local safe
  safe="$(printf '%s' "$label" | tr -cd 'A-Za-z0-9._-')"
  [ -n "$safe" ] || die 1 "--label 白名单过滤后为空"
  write_checkpoint "$safe" "$label" || die 2 "checkpoint 写入失败"
  printf '[git-baseline] CHECKPOINT %s\n' "$CHECKPOINT_REF"
}

# ─────────────────────────── diff-audit manifest（删除行锚词对账） ───────────────────────────

DIFF_MANIFEST_FILE=""
DIFF_AUDIT_HITS_JSON="[]"
DIFF_AUDIT_REGISTRY_PRESENT=0

diff_audit_reset() {
  DIFF_AUDIT_HITS_JSON="[]"
  DIFF_AUDIT_REGISTRY_PRESENT=0
}

# emit_diff_audit_manifest <plan-dir> <repo-root> <from-tree> <cur-tree>
# Reads .source-registry.tsv at repo root (4-col TSV: source_path spec_kind anchors_keywords(|sep) scope_tags).
# Scans deleted lines (- prefix, excluding ---/+++) in diff from-tree..cur-tree for anchor keyword hits.
# Writes <plan-dir>/.diff-manifest.json and emits [diff-audit] stdout lines.
# Missing registry => silent skip with one [diff-audit] skip line. Fault-tolerant: never non-zero.
emit_diff_audit_manifest() {
  local pd="$1" rr="$2" ft="$3" ct="$4"
  local reg="${rr}/.source-registry.tsv"
  local manifest="${pd}/.diff-manifest.json"
  DIFF_MANIFEST_FILE="$manifest"
  diff_audit_reset

  # Build files array from git diff numstat+name-status (same trees as diff)
  local files_json="[]"
  local tmpf
  tmpf="$(mktemp "${TMPDIR:-/tmp}/git-baseline-manifest.XXXXXX")" || tmpf=""
  if [ -n "$tmpf" ]; then
    CLEANUP_DIRS+=("$tmpf")
    # files: [{"path","added":n,"deleted":n}]
    local nsf numf
    nsf="$(mktemp "${TMPDIR:-/tmp}/git-baseline-mns.XXXXXX")" || nsf=""
    numf="$(mktemp "${TMPDIR:-/tmp}/git-baseline-mnum.XXXXXX")" || numf=""
    if [ -n "$nsf" ] && [ -n "$numf" ]; then
      CLEANUP_DIRS+=("$nsf" "$numf")
      git -C "$rr" diff --name-status -M -z "$ft" "$ct" -- . "${EXCLUDE_PATHSPECS[@]}" > "$nsf" 2>/dev/null || true
      git -C "$rr" diff --numstat -M -z "$ft" "$ct" -- . "${EXCLUDE_PATHSPECS[@]}" > "$numf" 2>/dev/null || true
      local -A _MA=() _MD=() _MB=()
      local rec a d p rest oldp
      while IFS= read -r -d '' rec; do
        case "$rec" in *$'\t'*) ;; *) continue ;; esac
        a="${rec%%$'\t'*}"; rest="${rec#*$'\t'}"
        case "$rest" in *$'\t'*) ;; *) continue ;; esac
        d="${rest%%$'\t'*}"; p="${rest#*$'\t'}"
        if [ -z "$p" ]; then
          IFS= read -r -d '' oldp || oldp=""
          IFS= read -r -d '' p || p=""
        fi
        [ -n "$p" ] || continue
        if [ "$a" = "-" ] || [ "$d" = "-" ]; then
          _MB["$p"]=1; _MA["$p"]=0; _MD["$p"]=0
        else
          _MB["$p"]=0; _MA["$p"]="$a"; _MD["$p"]="$d"
        fi
      done < "$numf"
      local st p1 p2 fp
      local fitems=""
      while IFS= read -r -d '' st; do
        IFS= read -r -d '' p1 || break
        case "$st" in R*|C*) IFS= read -r -d '' p2 || p2=""; fp="$p2" ;; *) fp="$p1" ;; esac
        [ -n "$fp" ] || continue
        local aa="${_MA[$fp]:-0}" dd="${_MD[$fp]:-0}"
        local fobj
        fobj="$(jq -nc --arg path "$fp" --argjson added "${aa:-0}" --argjson deleted "${dd:-0}" \
          '{path:$path,added:$added,deleted:$deleted}' 2>/dev/null)" || fobj=""
        [ -n "$fobj" ] || continue
        if [ -n "$fitems" ]; then fitems="${fitems},${fobj}"; else fitems="$fobj"; fi
      done < "$nsf"
      files_json="[${fitems}]"
    fi
  fi

  if [ ! -f "$reg" ]; then
    # No registry: write manifest with empty source_hits, emit skip line
    local gen_at
    gen_at="$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || printf '')"
    jq -nc --argjson files "$files_json" --argjson source_hits '[]' --arg generated_at "$gen_at" \
      '{files:$files,source_hits:$source_hits,generated_at:$generated_at}' > "$manifest" 2>/dev/null || true
    printf '[diff-audit] no .source-registry.tsv — skip\n'
    DIFF_AUDIT_HITS_JSON="[]"
    DIFF_AUDIT_REGISTRY_PRESENT=0
    return 0
  fi

  DIFF_AUDIT_REGISTRY_PRESENT=1

  # Parse registry: 4 cols TAB - source_path spec_kind anchors_keywords(|sep) scope_tags
  local -a REG_SRC=() REG_KWS=()
  local line src_path spec_kind anchors scope_tags kw
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    [ -n "$line" ] || continue
    case "$line" in \#*) continue ;; esac
    # split by TAB
    IFS=$'\t' read -r src_path spec_kind anchors scope_tags <<< "$line"
    [ -n "${src_path:-}" ] || continue
    [ -n "${anchors:-}" ] || continue
    REG_SRC+=("$src_path")
    REG_KWS+=("$anchors")
  done < "$reg"

  # Collect deleted lines from diff (unified=0, only - lines excluding ---)
  # We scan per-file deleted text; easier to use git diff -U0 and parse.
  local raw_del
  raw_del="$(git -C "$rr" diff -U0 -M "$ft" "$ct" -- . "${EXCLUDE_PATHSPECS[@]}" 2>/dev/null || true)"

  local -a HIT_KW=() HIT_SRC=() HIT_EX=()
  local -A HIT_SEEN=()  # dedupe by kw@src@excerpt
  local excerpt dl
  # Iterate deleted lines
  while IFS= read -r dl; do
    case "$dl" in
      ---*) continue ;;
      -*) ;;
      *) continue ;;
    esac
    # strip leading -
    dl="${dl#-}"
    [ -n "$dl" ] || continue
    local ri=0
    for ri in "${!REG_SRC[@]}"; do
      local kws="${REG_KWS[$ri]}"
      local sp="${REG_SRC[$ri]}"
      # split kws by |
      local IFS_SAVE="$IFS"
      IFS='|'
      local -a kwa=()
      read -ra kwa <<< "$kws"
      IFS="$IFS_SAVE"
      local k
      for k in "${kwa[@]}"; do
        [ -n "$k" ] || continue
        if [[ "$dl" == *"$k"* ]]; then
          excerpt="$dl"
          # trim to 60 chars
          if [ "${#excerpt}" -gt 60 ]; then excerpt="${excerpt:0:60}"; fi
          local key="${k}@${sp}@${excerpt}"
          if [ -z "${HIT_SEEN[$key]:-}" ]; then
            HIT_SEEN["$key"]=1
            HIT_KW+=("$k")
            HIT_SRC+=("$sp")
            HIT_EX+=("$excerpt")
          fi
        fi
      done
    done
  done <<< "$raw_del"

  # Build source_hits json
  local hits_items=""
  local hi
  for hi in "${!HIT_KW[@]}"; do
    local hobj
    hobj="$(jq -nc --arg anchor_kw "${HIT_KW[$hi]}" --arg source "${HIT_SRC[$hi]}" --arg first_line_excerpt "${HIT_EX[$hi]}" \
      '{anchor_kw:$anchor_kw,source:$source,first_line_excerpt:$first_line_excerpt}' 2>/dev/null)" || hobj=""
    [ -n "$hobj" ] || continue
    if [ -n "$hits_items" ]; then hits_items="${hits_items},${hobj}"; else hits_items="$hobj"; fi
  done
  DIFF_AUDIT_HITS_JSON="[${hits_items}]"

  # Emit per-source stdout lines (n=0 also output)
  local -A SRC_HITS=() SRC_KWS_SEEN=()
  for hi in "${!HIT_KW[@]}"; do
    local sp="${HIT_SRC[$hi]}" k="${HIT_KW[$hi]}"
    SRC_HITS["$sp"]=$(( ${SRC_HITS[$sp]:-0} + 1 ))
    # accumulate kws (unique-ish, pipe joined for display)
    if [ -z "${SRC_KWS_SEEN[$sp|$k]:-}" ]; then
      SRC_KWS_SEEN["$sp|$k"]=1
      if [ -z "${SRC_KWS_SEEN[$sp]:-}" ]; then SRC_KWS_SEEN["$sp"]="$k"; else SRC_KWS_SEEN["$sp"]="${SRC_KWS_SEEN[$sp]}|$k"; fi
    fi
  done
  local si
  for si in "${!REG_SRC[@]}"; do
    local sp="${REG_SRC[$si]}"
    local n="${SRC_HITS[$sp]:-0}"
    local kws_disp="${SRC_KWS_SEEN[$sp]:-}"
    if [ -z "$kws_disp" ]; then
      # show registry keywords when n=0? contract says "kw=<锚词>" - report matched kw; n=0 means none matched
      kws_disp="-"
    fi
    printf '[diff-audit] %s: deleted-line hits=%s (kw=%s)\n' "$sp" "$n" "$kws_disp"
  done

  local gen_at
  gen_at="$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || printf '')"
  jq -nc --argjson files "$files_json" --argjson source_hits "$DIFF_AUDIT_HITS_JSON" --arg generated_at "$gen_at" \
    '{files:$files,source_hits:$source_hits,generated_at:$generated_at}' > "$manifest" 2>/dev/null || true
  # Persist files list into sidecar for init-session overlap/acceptance checks (best-effort)
  if [ -f "$sidecar" ]; then
    local _fpaths
    _fpaths="$(printf '%s' "$files_json" | jq -c '[.[].path]' 2>/dev/null || printf '[]')"
    sc_apply '(.files = $f)' --argjson f "$_fpaths" >/dev/null 2>&1 || true
  fi
  return 0
}

# ─────────────────────────── diff ───────────────────────────

FROM_REF=""; FROM_TREE=""; FROM_SHA=""
resolve_from() { # --from <sha|label> → 检查点 label/ref/sha 或任意 commit/tree
  local arg="$1" idx t
  idx="$(jq -r --arg a "$arg" \
    '.checkpoints | to_entries | map(select(.value.label==$a or .value.ref==$a or .value.sha==$a)) | last | .key // empty' \
    "$sidecar" 2>/dev/null || true)"
  if [ -n "$idx" ] && [ "$idx" != null ]; then
    FROM_REF="$(jq -r --argjson i "$idx" '.checkpoints[$i].ref' "$sidecar")"
    FROM_TREE="$(jq -r --argjson i "$idx" '.checkpoints[$i].tree' "$sidecar")"
    FROM_SHA="$(jq -r --argjson i "$idx" '.checkpoints[$i].sha' "$sidecar")"
    return 0
  fi
  t="$(git -C "$repo" rev-parse --verify --quiet "${arg}^{tree}" 2>/dev/null || true)"
  [ -n "$t" ] || return 1
  FROM_REF="$arg"; FROM_TREE="$t"
  FROM_SHA="$(git -C "$repo" rev-parse --verify --quiet "${arg}^{commit}" 2>/dev/null || printf '%s' "$arg")"
  return 0
}

in_scope() { # in_scope <path> — plans/ 豁免；scope 列表逐条前缀匹配
  local p="$1" s
  case "$p" in plans/*) return 0 ;; esac
  for s in "${SCOPES[@]}"; do
    [ -n "$s" ] || continue
    if [ "$p" = "$s" ] || [[ "$p" == "$s"/* ]]; then return 0; fi
  done
  return 1
}

oos_head_clean() { # <path> — 范围外文件是否被 HEAD 跟踪且相对当前 HEAD 工作树/索引干净
  # [2026-11-24] 他会话在任务开始后提交的范围外文件：相对任务基线有 diff，但相对 HEAD 干净，
  # 不应记为本任务偏移；若本地仍有改动/未跟踪，则照常 unresolved。
  local p="$1" rc=0
  git -C "$repo" cat-file -e "HEAD:${p}" 2>/dev/null || return 1
  git -C "$repo" diff --quiet HEAD -- "$p" 2>/dev/null || rc=$?
  [ "$rc" -eq 0 ]
}

# [2026-12-02 task-tpi-p0-fixes] render 派生视图自动豁免；[2026-12-03 S29/I9] 扩面 + scope 判别：
# What: planctl render 机械重建 4 个派生视图造成的删除行，不要求手工 D 决策；diff 报告中单列。
# Why:  派生视图禁止手工 Edit，render 重建导致的 diff 是机械产物；旧版要求 plan-state.json 含
#       updated_at/schema_version 且文件必须在 plan 目录根，缺字段的存量计划仍 unresolved=2，
#       dispose retained 又要求证据含已消失的被删原文 → 死结（S29/I9 活体判例）。
#       按任务书口径改为「位于 plan-dir 内 + 四个规范 basename」的纯路径判定，不依赖簿记元数据。
# Scope: 仅 diff 侧车判定使用；MUSTKEEP / 越界文件 / 存量脏文件与 dispose 子命令逻辑不变。
#       显式 scope（--scope 或 plan-state.config.scope_files）内的变更属任务交付面，不得豁免；
#       此处不采用 in_scope() 的 plans/ 内置 OOS 豁免，否则 plans/ 下计划簿记将永远无法豁免。
# ─────────────────────────── plan-state.json 权威源 monotonic 校验（F9） ───────────────────────────
# [2026-12-05 task-gitbaseline-ledger-20261205] What: 对比 baseline blob 与当前 plan-state.json，
#   返回「被删除的条目 id / 顶层键」逗号分隔列表（空串=无删除，纯新增/字段更新）。
# Why: planctl 权威源的执行期登记（add/set）是合法簿记，但旧 dispose 四态对它无出口（retained 双条件
#   死锁、authorized 需 anchor-auth 双段、volatile 白名单不含权威源）→ mini 档多轮登记后 diff --final
#   形式不可达 PASS（F9 判例=task-format-contract-spec-20261205 unresolved=2 活体）。
#   monotonic 原则=条目只增不改 id 不删：新增/更新自动放行；删除必须经 dispose ledger 显式点名真删过
#   （防「删必保项后洗白」——mustkeep 机制不受影响，防倒退语义零削弱）。
ledger_deleted_ids() { # ledger_deleted_ids <relpath> → stdout 差集（逗号分隔，空=无删除）；rc!=0=校验环境失败
  local p="$1" sha tmpb tmpc out rc=0
  sha="$(sc_get '.baseline_sha // ""')"
  [ -n "$sha" ] || { DREASON="无基线 sha"; return 1; }
  git -C "$repo" cat-file -e "${sha}:${p}" 2>/dev/null || { DREASON="基线中无此路径: $p"; return 1; }
  tmpb="$(mktemp "${TMPDIR:-/tmp}/gb-base.XXXXXX")" || die 2 "mktemp 失败"
  tmpc="$(mktemp "${TMPDIR:-/tmp}/gb-cur.XXXXXX")" || die 2 "mktemp 失败"
  git -C "$repo" show "${sha}:${p}" > "$tmpb" 2>/dev/null
  if ! cp -- "${repo}/${p}" "$tmpc" 2>/dev/null; then
    rm -f "$tmpb" "$tmpc"; DREASON="当前文件不可读: $p"; return 1
  fi
  out="$(jq -rn --slurpfile b "$tmpb" --slurpfile c "$tmpc" '
    def allids: [.. | objects | select(has("id")) | (.id | tostring)] | unique;
    (($b[0] | allids) - ($c[0] | allids))
    + (($b[0] | keys) - ($c[0] | keys))
    | join(",")' 2>/dev/null)" || rc=1
  rm -f "$tmpb" "$tmpc"
  [ "$rc" -eq 0 ] || { DREASON="monotonic jq 校验失败（JSON 损坏?）: $p"; return 1; }
  printf '%s' "$out"
}

is_render_derived_auto_exempt() {
  local p="$1" base rel_plan s
  base="$(basename -- "$p")"
  # [2026-12-05 task-gitbaseline-ledger-20261205 F9] 纳入 .compact-recovery.md（hook 每次 PreToolUse
  # 更新的恢复快照=机器自动产物，与 render 视图同性质；同族死结 S29/I9 的残留面补齐）
  # [2026-12-05 task-research-first-20261205] 纳入 .plan-attestation（attest 重锁每次必然改写 sha 三行=
  # 机器产物与 render 视图同性质；Rule 129 同族残留面——不豁免则每个任务终验 B11 死锁于本文件）
  case "$base" in task_plan.md|progress.md|findings.md|verification.md|.compact-recovery.md|.plan-attestation) ;; *) return 1 ;; esac
  case "$plan_dir" in
    "$repo") rel_plan="" ;;
    "$repo"/*) rel_plan="${plan_dir#"$repo"/}" ;;
    *) return 1 ;;   # plan-dir 不在 repo 内，路径不可能属于该计划
  esac
  if [ -n "$rel_plan" ]; then
    case "$p" in "$rel_plan"/*) ;; *) return 1 ;; esac
  fi
  for s in "${SCOPES[@]}"; do
    [ -n "$s" ] || continue
    if [ "$p" = "$s" ] || [[ "$p" == "$s"/* ]]; then return 1; fi
  done
  return 0
}

disposal_valid_for() { # 按 dispose 同规则重放 sidecar 中该 path 的每条 ok=true 记录（防事后篡改）
  local p="$1" mkitems="$2" i=0 cnt dp dok ds de
  # [2026-12-02 task-tpi-p0-fixes; 2026-12-03 S29/I9] 机械 render 派生视图自动豁免（路径判定 + scope 判别）
  if is_render_derived_auto_exempt "$p"; then
    return 0
  fi
  # [2026-12-05 task-gitbaseline-ledger-20261205 F9] plan-state.json 权威源簿记 monotonic 自动判定：
  # 纯新增/字段更新（无既有条目/顶层键删除）→ 直接放行（合法登记无需人工 dispose）；
  # 检测到删除 → 落入下方 dispose 记录重放（须 ledger 态显式点名真删过的 id）。
  if [ "$(basename -- "$p")" = "plan-state.json" ]; then
    if [ -z "$(ledger_deleted_ids "$p")" ]; then
      return 0
    fi
  fi
  cnt="$(jq -r '.disposal|length' "$sidecar" 2>/dev/null || printf '0')"
  while [ "$i" -lt "$cnt" ]; do
    dp="$(jq -r --argjson i "$i" '.disposal[$i].path // ""' "$sidecar" 2>/dev/null || true)"
    if [ "$dp" = "$p" ]; then
      dok="$(jq -r --argjson i "$i" '.disposal[$i].ok // false' "$sidecar" 2>/dev/null || true)"
      if [ "$dok" = true ]; then
        ds="$(jq -r --argjson i "$i" '.disposal[$i].state // ""' "$sidecar" 2>/dev/null || true)"
        de="$(jq -r --argjson i "$i" '.disposal[$i].evidence // ""' "$sidecar" 2>/dev/null || true)"
        if validate_disposal "$p" "$ds" "$de" "$mkitems" >/dev/null 2>&1; then return 0; fi
      fi
    fi
    i=$((i + 1))
  done
  return 1
}

cmd_diff() {
  require_sidecar_repo
  # [2026-11-24 S5/S26] ATTTEST 一致性：必保清单随计划 attest 锁定；计划被改而没重新批准时，
  # MK 清单可能已被放宽，此时差异分析即便「必保项全 OK」也不能信——锁存在且 hash 不符即 rc=1 阻断。
  # 锁不存在/无 plan_sha256 行 = 存量计划不可读，WARN 放行（不静默当作通过）。
  local att="${plan_dir}/.plan-attestation" locked="" actual=""
  local warn='[git-baseline] WARN PLAN-NOT-ATTESTED（存量计划兼容；新计划应 attest-plan.sh）'
  if [ -f "$att" ]; then
    locked="$(grep -m1 '^plan_sha256=' "$att" 2>/dev/null | cut -d= -f2- | tr -d '[:space:]' || true)"
    if [ -n "$locked" ] && [ -f "${plan_dir}/task_plan.md" ]; then
      actual="$(sha256sum "${plan_dir}/task_plan.md" 2>/dev/null | cut -d' ' -f1)"
      [ "$actual" = "$locked" ] || die 1 "PLAN TAMPERED: 计划内容在 attest 之后被改动（MK 清单/必保项可能被改写），先重新 attest-plan.sh 再重跑 B11"
    else printf '%s\n' "$warn" >&2; fi
  else printf '%s\n' "$warn" >&2; fi
  local baseline_sha baseline_tree cur_tree td ns num rc=0
  baseline_sha="$(sc_get '.baseline_sha // ""')"
  baseline_tree="$(sc_get '.baseline_tree // ""')"
  [ -n "$baseline_sha" ] && [ -n "$baseline_tree" ] || die 3 "NO_BASELINE（sidecar 缺基线字段）"

  make_tree || die 2 "生成当前树失败"
  cur_tree="$CUR_TREE"

  if [ "$final" -eq 1 ]; then
    FROM_REF="baseline"; FROM_TREE="$baseline_tree"; FROM_SHA="$baseline_sha"
  elif [ -n "$from_arg" ]; then
    resolve_from "$from_arg" || die 1 "无法解析 --from=$from_arg"
  else
    FROM_REF="$(jq -r '.checkpoints[-1].ref // ""' "$sidecar" 2>/dev/null || true)"
    FROM_TREE="$(jq -r '.checkpoints[-1].tree // ""' "$sidecar" 2>/dev/null || true)"
    FROM_SHA="$(jq -r '.checkpoints[-1].sha // ""' "$sidecar" 2>/dev/null || true)"
    if [ -z "$FROM_TREE" ] || [ "$FROM_TREE" = null ]; then
      FROM_REF="baseline"; FROM_TREE="$baseline_tree"; FROM_SHA="$baseline_sha"
      printf '[git-baseline] WARN 无 checkpoint，增量对照回退到基线\n' >&2
    fi
  fi

  td="$(mktemp -d "${TMPDIR:-/tmp}/git-baseline-diff.XXXXXX")" || die 2 "mktemp 失败"
  CLEANUP_DIRS+=("$td")
  ns="${td}/ns"; num="${td}/num"
  git -C "$repo" diff --name-status -M -z "$FROM_TREE" "$cur_tree" -- . "${EXCLUDE_PATHSPECS[@]}" > "$ns" || die 2 "git diff --name-status 失败"
  git -C "$repo" diff --numstat -M -z "$FROM_TREE" "$cur_tree" -- . "${EXCLUDE_PATHSPECS[@]}" > "$num" || die 2 "git diff --numstat 失败"

  declare -a F_STATUS=() F_PATH=() F_OLD=() F_ADD=() F_DEL=() F_BIN=() F_DL=() F_OOS=() F_OK=()
  declare -A N_ADD=() N_DEL=() N_BIN=()
  local st p1 p2 stx fp old a d p dl nline rec rest oldp
  while IFS= read -r -d '' st; do
    IFS= read -r -d '' p1 || break
    case "$st" in
      R*|C*) IFS= read -r -d '' p2 || p2=""; stx="R"; fp="$p2"; old="$p1" ;;
      *) stx="${st:0:1}"; fp="$p1"; old="" ;;
    esac
    [ -n "$fp" ] || continue
    F_STATUS+=("$stx"); F_PATH+=("$fp"); F_OLD+=("$old")
  done < "$ns"

  # [2026-11-24 修 bug] git diff --numstat -z 的真实格式不是「a\0d\0path\0」：
  #   普通文件一条 NUL 记录 = "added<TAB>deleted<TAB>path"（两个 TAB 在同一记录里）；
  #   重命名文件首记录第三字段为空，old/new 续在随后两条 NUL 记录；二进制仍是 "-<TAB>-<TAB>path"。
  # 旧实现按三条记录读，键全错导致报告总表恒 +0/-0。
  while IFS= read -r -d '' rec; do
    case "$rec" in *$'\t'*) ;; *) continue ;; esac
    a="${rec%%$'\t'*}"
    rest="${rec#*$'\t'}"
    case "$rest" in *$'\t'*) ;; *) continue ;; esac
    d="${rest%%$'\t'*}"
    p="${rest#*$'\t'}"
    if [ -z "$p" ]; then
      IFS= read -r -d '' oldp || oldp=""
      IFS= read -r -d '' p || p=""
    fi
    [ -n "$p" ] || continue
    if [ "$a" = "-" ] || [ "$d" = "-" ]; then
      N_BIN["$p"]=1; N_ADD["$p"]=0; N_DEL["$p"]=0
    else
      N_BIN["$p"]=0; N_ADD["$p"]="$a"; N_DEL["$p"]="$d"
    fi
  done < "$num"

  # scope 列表：--scope 文件优先，否则 plan-state.json.config.scope_files；两者皆无 → plans/ 外全越界
  SCOPES=()
  local slist="" s
  if [ -n "$scope_file" ]; then
    [ -f "$scope_file" ] || die 1 "--scope 文件不存在: $scope_file"
    slist="$(cat -- "$scope_file")"
  else
    slist="$(jq -r '.config.scope_files[]?' "${plan_dir}/plan-state.json" 2>/dev/null || true)"
  fi
  if [ -n "$slist" ]; then
    while IFS= read -r s; do
      s="${s%$'\r'}"
      # 去首尾空白，忽略空行与注释
      s="${s#"${s%%[![:space:]]*}"}"; s="${s%"${s##*[![:space:]]}"}"
      [ -n "$s" ] && [[ "$s" != \#* ]] && SCOPES+=("$s")
    done <<< "$slist"
  fi

  # 逐文件：+/-、删除行、越界判定
  # [P1 修复] 每条删除行同步固化为 last_diff.items(kind=deleted)，供 retained/fixed 证据核对；
  # 片段截 240 字、每文件上限 20 条，避免巨型行/批量删除撑爆侧车。
  local -a DELETED_ITEMS=()
  local deleted_lines=0 n_added=0 n_modified=0 n_deleted=0 n_oos=0 i
  for i in "${!F_PATH[@]}"; do
    p="${F_PATH[$i]}"
    F_ADD[$i]="${N_ADD[$p]:-0}"; F_DEL[$i]="${N_DEL[$p]:-0}"
    case "${F_STATUS[$i]}" in A) n_added=$((n_added + 1)) ;; D) n_deleted=$((n_deleted + 1)) ;; *) n_modified=$((n_modified + 1)) ;; esac
    F_BIN[$i]="${N_BIN[$p]:-0}"; F_DL[$i]=""
    if [ "${F_BIN[$i]}" = 1 ]; then
      F_DL[$i]="Binary"   # 二进制无法逐行比，仍列为待处置
    elif [ "${F_STATUS[$i]}" = M ] || [ "${F_STATUS[$i]}" = D ] || [ "${F_STATUS[$i]}" = R ]; then
      dl="$(git -C "$repo" diff -U0 "$FROM_TREE" "$cur_tree" -- "$p" 2>/dev/null | grep -E '^-' | grep -vE '^---' || true)"
      F_DL[$i]="$dl"
      if [ -n "$dl" ]; then
        nline="$(printf '%s\n' "$dl" | grep -c . || true)"
        deleted_lines=$((deleted_lines + nline))
        local dn=0 vv
        while IFS= read -r vv; do
          [ -n "$vv" ] || continue
          dn=$((dn + 1)); [ "$dn" -le 20 ] || break
          # vv 来自 diff 输出（ "-原文" ）；证据要写真正的行内容，剥掉 diff 的 '-' 标记
          vv="${vv#-}"; vv="${vv:0:240}"
          DELETED_ITEMS+=("$(jq -nc --arg path "$p" --arg verbatim "$vv" \
            '{kind:"deleted",path:$path,verbatim:$verbatim}')")
        done <<< "$dl"
      fi
    fi
    if in_scope "$p"; then F_OOS[$i]=0; else F_OOS[$i]=1; n_oos=$((n_oos + 1)); fi
  done

  # 必保项查证（grep 字面串，不解释正则；路径穿越视为丢失）
  mk_collect
  local mk_lost=0 j id vb tg lost=0
  local -a MK_LOST_PATHS=() MK_LOST_VERBS=() MK_LOST_IDS=() MK_LOST_ITEMS=() MK_ITEMS=()
  for i in "${!MK_ID[@]}"; do
    id="${MK_ID[$i]}"; vb="${MK_VERB[$i]}"; tg="${MK_TARGET[$i]}"
    lost=0
    if [ -z "$vb" ] || [ -z "$tg" ] || [[ "$tg" == /* ]] || [[ "$tg" == *../* ]]; then
      lost=1
    elif [ ! -f "${repo}/${tg}" ]; then
      lost=1
    elif ! grep -qF -- "$vb" "${repo}/${tg}" 2>/dev/null; then
      lost=1
    fi
    if [ "$lost" -eq 1 ]; then
      mk_lost=$((mk_lost + 1))
      printf 'MK%s LOST %s @ %s\n' "$((i + 1))" "$vb" "$tg"
      MK_LOST_PATHS+=("$tg"); MK_LOST_VERBS+=("$vb"); MK_LOST_IDS+=("$id")
      MK_LOST_ITEMS+=("$(jq -nc --arg id "$id" --arg path "$tg" --arg verbatim "$vb" \
        '{kind:"mustkeep_lost",id:$id,path:$path,verbatim:$verbatim}')")
    else
      MK_ITEMS+=("$(jq -nc --arg id "$id" --arg path "$tg" \
        '{kind:"mustkeep_ok",id:$id,path:$path}')")
    fi
  done

  # 待处置需求：有删除行的文件 ∪ 越界文件 ∪ mustkeep_lost 文件（按 path 去重，同 path 合并校验）
  # 范围外且相对当前 HEAD 干净（HEAD 已跟踪、无本地改动）的文件不算本任务偏移；
  # 范围内（F_OOS=0）判定完全不变。
  local -a REQ_PATHS=() F_HEADCLEAN=()
  for i in "${!F_PATH[@]}"; do
    p="${F_PATH[$i]}"; F_HEADCLEAN[$i]=0
    if [ "${F_OOS[$i]}" = 1 ] && oos_head_clean "$p"; then
      F_HEADCLEAN[$i]=1
      continue
    fi
    if [ -n "${F_DL[$i]}" ] || [ "${F_OOS[$i]}" = 1 ]; then REQ_PATHS+=("$p"); fi
  done
  for tg in "${MK_LOST_PATHS[@]}"; do REQ_PATHS+=("$tg"); done
  local -a UNIQ_PATHS=()
  for p in "${REQ_PATHS[@]}"; do
    local seen=0 q
    for q in "${UNIQ_PATHS[@]}"; do [ "$q" = "$p" ] && seen=1; done
    [ "$seen" -eq 0 ] && UNIQ_PATHS+=("$p")
  done

  # [2026-11-24] 存量脏文件豁免：只有锚定过且内容 blob 未变才从待处置集合剔除；
  # 一旦内容被本任务改动（blob 变化）就恢复为普通未处置项。未锚定/字段缺失时行为完全不变。
  # deleted=true 的存量已删项：路径仍不存在且 HEAD blob 未变才豁免；恢复成文件则走普通处置。
  local -a PREEXIST_PATHS=() KEPT_PATHS=()
  local anchored_blob anchored_del cur_blob head_blob
  if [ "$(jq -r 'if (.preexisting_dirty|type)=="array" then "1" else "0" end' "$sidecar" 2>/dev/null || printf '0')" = 1 ]; then
    for p in "${UNIQ_PATHS[@]}"; do
      anchored_blob="$(jq -r --arg p "$p" '[.preexisting_dirty[]? | select(.path==$p) | .blob][0] // empty' "$sidecar" 2>/dev/null || true)"
      anchored_del="$(jq -r --arg p "$p" '[.preexisting_dirty[]? | select(.path==$p) | (.deleted // false)][0] // false' "$sidecar" 2>/dev/null || true)"
      if [ -n "$anchored_blob" ] && [ "$anchored_del" = true ]; then
        # 存量已删：只有路径仍不存在、且 HEAD blob 未变才豁免；被恢复成文件就不再豁免
        if [ ! -e "${repo}/${p}" ]; then
          head_blob="$(git -C "$repo" rev-parse "HEAD:${p}" 2>/dev/null || true)"
          if [ -n "$head_blob" ] && [ "$head_blob" = "$anchored_blob" ]; then
            PREEXIST_PATHS+=("$p"); continue
          fi
        fi
      elif [ -n "$anchored_blob" ] && [ -f "${repo}/${p}" ]; then
        cur_blob="$(git -C "$repo" hash-object -- "$p" 2>/dev/null || true)"
        if [ -n "$cur_blob" ] && [ "$cur_blob" = "$anchored_blob" ]; then
          PREEXIST_PATHS+=("$p"); continue
        fi
      fi
      KEPT_PATHS+=("$p")
    done
    UNIQ_PATHS=("${KEPT_PATHS[@]}")
  fi

  local mkitems="" unresolved=0
  local -a UNRES_ITEMS=() BOOKKEEP_EXEMPT=()
  for p in "${UNIQ_PATHS[@]}"; do
    mkitems=""
    for j in "${!MK_LOST_PATHS[@]}"; do
      if [ "${MK_LOST_PATHS[$j]}" = "$p" ]; then
        mkitems+="${MK_LOST_IDS[$j]}"$'\t'"${MK_LOST_VERBS[$j]}"$'\n'
      fi
    done
    # [2026-12-03 S29/I9] 簿记抖动只为报告留痕；unresolved 仍按原处置规则计数（此处自动豁免）。
    if is_render_derived_auto_exempt "$p"; then BOOKKEEP_EXEMPT+=("$p"); fi
    if disposal_valid_for "$p" "$mkitems"; then
      F_OK+=("1")
    else
      unresolved=$((unresolved + 1))
      UNRES_ITEMS+=("$(jq -nc --arg path "$p" '{kind:"unresolved",path:$path}')")
    fi
  done
  # 处置状态回填到总表（同 path 复用判定结果）
  for i in "${!F_PATH[@]}"; do
    p="${F_PATH[$i]}"
    mkitems=""
    for j in "${!MK_LOST_PATHS[@]}"; do
      if [ "${MK_LOST_PATHS[$j]}" = "$p" ]; then
        mkitems+="${MK_LOST_IDS[$j]}"$'\t'"${MK_LOST_VERBS[$j]}"$'\n'
      fi
    done
    if [ "${F_HEADCLEAN[$i]}" = 1 ]; then
      F_OK[$i]=1
    elif [ -n "${F_DL[$i]}" ] || [ "${F_OOS[$i]}" = 1 ]; then
      if disposal_valid_for "$p" "$mkitems"; then F_OK[$i]=1; else F_OK[$i]=0; fi
    else
      F_OK[$i]=1
    fi
  done

  # 报告（tmp + mv，读者不会看到半截文件）
  local rtmp; rtmp="$(mktemp "${plan_dir}/.git-baseline-report.tmp.XXXXXX")" || die 2 "报告临时文件失败"
  {
    printf '# Git Baseline 差异报告\n\n'
    printf -- '- 任务: %s\n' "$task_id"
    printf -- '- 起点(ref): %s\n' "$FROM_REF"
    printf -- '- 起点(tree): %s / 当前(tree): %s\n' "$FROM_TREE" "$cur_tree"
    printf -- '- 生成时间: %s\n\n' "$now"
    printf '## 总表\n\n'
    printf '| 文件 | 状态 | +/- | 处置状态 |\n| --- | --- | --- | --- |\n'
    for i in "${!F_PATH[@]}"; do
      local fcell="${F_PATH[$i]}"
      fcell="${fcell//|/\\|}"
      local is_pre=0 is_bk=0 q2
      for q2 in "${PREEXIST_PATHS[@]}"; do [ "$q2" = "${F_PATH[$i]}" ] && is_pre=1; done
      for q2 in "${BOOKKEEP_EXEMPT[@]}"; do [ "$q2" = "${F_PATH[$i]}" ] && is_bk=1; done
      if [ "$is_pre" -eq 1 ]; then ost="存量豁免"
      elif [ "$is_bk" -eq 1 ]; then ost="簿记抖动·自动豁免"
      elif [ "${F_HEADCLEAN[$i]}" = 1 ]; then ost="范围外·HEAD 干净"
      elif [ "${F_OK[$i]}" = 1 ]; then ost="已处置/无需处置"; else ost="未处置"; fi
      # 二进制在 git numstat 中是 "-/-"，照原样呈现，不再伪装成 +0/-0
      local counts
      if [ "${F_BIN[$i]}" = 1 ]; then counts='-/-'
      else counts="+${F_ADD[$i]}/-${F_DEL[$i]}"; fi
      printf '| %s | %s | %s | %s |\n' "$fcell" "${F_STATUS[$i]}" "$counts" "$ost"
    done
    printf '\n## 逐文件删除行\n\n'
    for i in "${!F_PATH[@]}"; do
      [ -n "${F_DL[$i]}" ] || continue
      printf '### %s\n\n```diff\n%s\n```\n\n' "${F_PATH[$i]}" "${F_DL[$i]}"
    done
    printf '## 必保项(MUSTKEEP)查证\n\n'
    if [ ${#MK_LOST_ITEMS[@]} -eq 0 ] && [ ${#MK_ITEMS[@]} -eq 0 ]; then
      printf '(无必保项)\n'
    else
      for i in "${!MK_ID[@]}"; do
        found=0
        for j in "${!MK_LOST_IDS[@]}"; do
          # id 相同即本条丢失（同 id 多条按 id 计）
          if [ "${MK_ID[$i]}" = "${MK_LOST_IDS[$j]}" ]; then found=1; fi
        done
        if [ "$found" -eq 1 ]; then
          printf -- '- %s LOST %s @ %s\n' "${MK_ID[$i]}" "${MK_VERB[$i]}" "${MK_TARGET[$i]}"
        else
          printf -- '- %s OK %s @ %s\n' "${MK_ID[$i]}" "${MK_VERB[$i]}" "${MK_TARGET[$i]}"
        fi
      done
    fi
    printf '\n## 越界文件\n\n'
    local oos_any=0
    for i in "${!F_PATH[@]}"; do
      if [ "${F_OOS[$i]}" = 1 ]; then printf -- '- %s\n' "${F_PATH[$i]}"; oos_any=1; fi
    done
    [ "$oos_any" -eq 1 ] || printf '(无)\n'
    printf '\n## 存量脏文件（非本任务，锚定时已存在且未变）\n\n'
    if [ ${#PREEXIST_PATHS[@]} -eq 0 ]; then printf '(无)\n'
    else for p in "${PREEXIST_PATHS[@]}"; do printf -- '- %s\n' "$p"; done; fi
    # [2026-12-03 S29/I9] 簿记抖动单列：render 派生视图的机械重建不计 unresolved，但必须可见可审计。
    printf '\n## 簿记抖动（自动豁免）\n\n'
    if [ ${#BOOKKEEP_EXEMPT[@]} -eq 0 ]; then printf '(无)\n'
    else
      for p in "${BOOKKEEP_EXEMPT[@]}"; do
        printf -- '- %s | 原因: 本计划目录内 render 派生视图 %s 的机械重建，且不在 scope 表\n' \
          "$p" "$(basename -- "$p")"
      done
    fi
    # [2026-11-24 可审计] 被授权豁免的删除必须在报告里一眼可见：逐行列出 sidecar.disposal
    printf '\n## 处置记录\n\n'
    local ndisp di dp ds de
    ndisp="$(jq -r '.disposal|length' "$sidecar" 2>/dev/null || printf '0')"
    if [ "$ndisp" = 0 ]; then
      printf '(无)\n'
    else
      di=0
      while [ "$di" -lt "$ndisp" ]; do
        dp="$(jq -r --argjson i "$di" '.disposal[$i].path // ""' "$sidecar" 2>/dev/null || true)"
        ds="$(jq -r --argjson i "$di" '.disposal[$i].state // ""' "$sidecar" 2>/dev/null || true)"
        de="$(jq -r --argjson i "$di" '.disposal[$i].evidence // ""' "$sidecar" 2>/dev/null || true)"
        de="${de//$'\n'/ }"   # 一条处置记录占一行，证据内换行折叠为空格
        printf -- '- %s | %s | %s\n' "$dp" "$ds" "$de"
        di=$((di + 1))
      done
    fi
    printf '\n## 结论\n\n'
    # [P1 修复] 必保项丢失即使已「处置」也不得 PASS：处置只表示有授权，事实仍缺失。
    if [ "$unresolved" -eq 0 ] && [ "$mk_lost" -eq 0 ]; then printf 'PASS unresolved=0 mustkeep_lost=0\n'
    else printf 'FAIL unresolved=%s mustkeep_lost=%s\n' "$unresolved" "$mk_lost"; fi
  } > "$rtmp"
  mv -f -- "$rtmp" "$report" || die 2 "报告写入失败"

  # sidecar.last_diff 固化（items = 未决项 + MK 丢失项 + deleted 原文项，供 dispose 复核）
  # [2026-12-01 修 bug] 大 diff 时 all_items/mk_lost 经 --argjson 走 execve 参数会触发
  # "Argument list too long"；改为写临时文件 + --slurpfile（jq $x[0] 取内容），消除参数长度上限。
  local all_items_json unres_json mk_json del_json items_file mk_file
  unres_json="[$(IFS=,; printf '%s' "${UNRES_ITEMS[*]:-}")]"
  mk_json="[$(IFS=,; printf '%s' "${MK_LOST_ITEMS[*]:-}")]"
  del_json="[$(IFS=,; printf '%s' "${DELETED_ITEMS[*]:-}")]"
  # 每段各自是 JSON 数组，jq -s 收成 [[…],…] 后 add 合并，避免 bash 拼串造成多余分隔符
  all_items_json="$(printf '%s\n%s\n%s\n' "$unres_json" "$mk_json" "$del_json" | jq -c -s 'add')" \
    || die 2 "items JSON 合并失败"
  items_file="$(mktemp "${TMPDIR:-/tmp}/git-baseline-items.XXXXXX")" || die 2 "items tmp 创建失败"
  mk_file="$(mktemp "${TMPDIR:-/tmp}/git-baseline-mklost.XXXXXX")" || { rm -f -- "$items_file"; die 2 "mklost tmp 创建失败"; }
  printf '%s\n' "$all_items_json" > "$items_file"
  printf '%s\n' "$mk_json" > "$mk_file"
  sc_apply '(.last_diff = {at:$at,from_ref:$from,report:$report,added:$added,modified:$modified,
    deleted:$deleted,out_of_scope:$oos,deleted_lines:$dl,unresolved:$unres,mustkeep_lost:$mklost[0],items:$items[0]})' \
    --arg at "$now" --arg from "$FROM_REF" --arg report "$report" \
    --argjson added "$n_added" --argjson modified "$n_modified" --argjson deleted "$n_deleted" \
    --argjson oos "$n_oos" --argjson dl "$deleted_lines" --argjson unres "$unresolved" \
    --slurpfile mklost "$mk_file" --slurpfile items "$items_file" \
    && { rm -f -- "$items_file" "$mk_file"; :; } \
    || { rm -f -- "$items_file" "$mk_file"; die 2 "sidecar last_diff 写入失败"; }

  # diff-audit manifest + [diff-audit] stdout lines (append-only; existing output preserved byte-for-byte above)
  emit_diff_audit_manifest "$plan_dir" "$repo" "$FROM_TREE" "$cur_tree" || true

  if [ "$unresolved" -eq 0 ] && [ "$mk_lost" -eq 0 ]; then
    printf '[git-baseline] PASS unresolved=0 mustkeep_lost=0 report=%s\n' "$report"
    return 0
  fi
  printf '[git-baseline] FAIL unresolved=%s mustkeep_lost=%s report=%s\n' "$unresolved" "$mk_lost" "$report"
  if [ "$enforce" = warn ]; then return 0; fi
  return 1
}

# ─────────────────────────── manifest（只读输出/重生成 manifest） ───────────────────────────

cmd_manifest() {
  require_sidecar_repo
  local baseline_sha baseline_tree cur_tree
  baseline_sha="$(sc_get '.baseline_sha // ""')"
  baseline_tree="$(sc_get '.baseline_tree // ""')"
  [ -n "$baseline_sha" ] && [ -n "$baseline_tree" ] || die 3 "NO_BASELINE（sidecar 缺基线字段）"
  make_tree || die 2 "生成当前树失败"
  cur_tree="$CUR_TREE"
  # manifest 等价 diff --final 的 manifest 部分：以 baseline tree 对照当前树
  emit_diff_audit_manifest "$plan_dir" "$repo" "$baseline_tree" "$cur_tree" || true
  # 输出 manifest 路径便于调用方
  printf '[diff-audit] manifest=%s\n' "${plan_dir}/.diff-manifest.json"
  return 0
}

# ─────────────────────────── dispose ───────────────────────────

cmd_dispose() {
  require_sidecar_repo
  [ -n "$state_arg" ] || die 1 "dispose 需 --state"
  case "$state_arg" in retained|authorized|restored|fixed|volatile|ledger) ;; *) die 1 "非法 --state: $state_arg" ;; esac
  [ -n "$evidence_arg" ] || die 1 "dispose 需 --evidence"
  [ "${#RESTORE_FILES[@]}" -gt 0 ] || die 1 "dispose 需 --file"
  local p
  p="$(norm_path "${RESTORE_FILES[$(( ${#RESTORE_FILES[@]} - 1 ))]}")" || die 1 "--file 路径非法"
  local mkitems
  mkitems="$(mk_verbs_sidecar "$p")"
  if validate_disposal "$p" "$state_arg" "$evidence_arg" "$mkitems"; then
    sc_apply '(.disposal += [{path:$p,state:$s,evidence:$e,at:$at,ok:true}])' \
      --arg p "$p" --arg s "$state_arg" --arg e "$evidence_arg" --arg at "$now" \
      || die 2 "sidecar disposal 写入失败"
    printf '[git-baseline] DISPOSE OK path=%s state=%s\n' "$p" "$state_arg"
    return 0
  fi
  printf '[git-baseline] DISPOSE REJECT path=%s state=%s reason=%s\n' "$p" "$state_arg" "$DREASON"
  return 1
}

# ─────────────────────────── restore ───────────────────────────

cmd_restore() {
  require_sidecar_repo
  if [ "$all_flag" -eq 0 ] && [ "${#RESTORE_FILES[@]}" -eq 0 ]; then
    die 1 "restore 需 --file <path> 或 --all"
  fi
  local src; src="${from_arg:-}"
  [ -n "$src" ] || src="$(sc_get '.baseline_sha // ""')"
  [ -n "$src" ] && git -C "$repo" cat-file -e "${src}^{commit}" 2>/dev/null || die 1 "--from 不是有效提交: $src"

  # 先自动打检查点，便于还原动作本身可审计/可回退
  write_checkpoint "pre-restore" "pre-restore" || die 2 "还原前 checkpoint 失败"
  printf '[git-baseline] CHECKPOINT %s\n' "$CHECKPOINT_REF"

  local td list; td="$(mktemp -d "${TMPDIR:-/tmp}/git-baseline-restore.XXXXXX")" || die 2 "mktemp 失败"
  CLEANUP_DIRS+=("$td"); list="${td}/paths"
  git -C "$repo" ls-tree -r -z --name-only "$src" > "$list" || die 2 "ls-tree 失败"

  local -a paths=()
  local np req pp hit
  if [ "$all_flag" -eq 1 ]; then
    while IFS= read -r -d '' pp; do paths+=("$pp"); done < "$list"
  else
    for req in "${RESTORE_FILES[@]}"; do
      np="$(norm_path "$req")" || die 1 "--file 路径非法: $req"
      hit=0
      while IFS= read -r -d '' pp; do
        if [ "$pp" = "$np" ]; then hit=1; break; fi
      done < "$list"
      if [ "$hit" -eq 1 ]; then paths+=("$np")
      else printf '[git-baseline] SKIP 源中不存在: %s\n' "$np"; fi
    done
  fi
  [ "${#paths[@]}" -gt 0 ] || die 1 "无可还原路径"

  git -C "$repo" restore --source="$src" --worktree -- "${paths[@]}" || die 1 "git restore 失败"

  local bad=0 rc=0 p
  for p in "${paths[@]}"; do
    rc=0; git -C "$repo" diff --quiet "$src" -- "$p" 2>/dev/null || rc=$?
    if [ "$rc" -ne 0 ]; then printf '[git-baseline] VERIFY FAIL %s\n' "$p"; bad=$((bad + 1)); fi
  done
  if [ "$bad" -eq 0 ]; then
    printf '[git-baseline] RESTORE OK src=%s files=%s\n' "$src" "${#paths[@]}"
    return 0
  fi
  printf '[git-baseline] RESTORE FAIL files=%s\n' "$bad"
  return 1
}

# ─────────────────────────── status ───────────────────────────

cmd_status() {
  if [ ! -f "$sidecar" ]; then
    printf '[git-baseline] ERROR NO_BASELINE\n'
    return 3
  fi
  local u mkl cp ndisp mkempty late
  u="$(sc_get '.last_diff.unresolved // 0')"; [ -n "$u" ] || u=0
  mkl="$(sc_get '.last_diff.mustkeep_lost // 0')"; [ -n "$mkl" ] || mkl=0
  cp="$(sc_get '.checkpoints|length')"
  ndisp="$(sc_get '.disposal|length')"
  mkempty="$(sc_get '.mustkeep.empty')"
  late="$(sc_get '.late')"
  printf '[git-baseline] STATUS task=%s repo=%s mode=%s\n' "$task_id" "$repo" "$repo_mode"
  printf '[git-baseline] baseline_ref=%s sha=%s files=%s late=%s\n' \
    "$(sc_get '.baseline_ref // ""')" "$(sc_get '.baseline_sha // ""')" \
    "$(sc_get '.file_count // 0')" "$late"
  printf '[git-baseline] mustkeep empty=%s count=%s source=%s\n' \
    "$mkempty" "$(sc_get '.mustkeep.count // 0')" "$(sc_get '.mustkeep.source // ""')"
  printf '[git-baseline] checkpoints=%s disposal=%s unresolved=%s mustkeep_lost=%s\n' \
    "$cp" "$ndisp" "$u" "$mkl"
  [ "$u" = 0 ] && return 0 || return 1
}

# ─────────────────────────── commit（真实 git commit，供 Phase 翻转门调用） ───────────────────────────
# [2026-12-01 task-git-version-control] What: 生成真实 git commit + tag，git log 可见，可回滚。
# Why: 原 git-baseline 仅用 commit-tree/update-ref 写 refs/task-baseline|checkpoint 的影子提交，
#      git log 看不到，用户无法回滚；本命令补齐真实提交能力并把证据记入 sidecar.real_commits。

collect_commit_scope() { # 输出 NUL 分隔的 repo 相对路径候选（去重由调用方处理）
  local p rel abs
  # a) plan-dir 若在 repo 内
  case "$plan_dir" in
    # [2026-12-01 CR P1 修正] plan-dir 恰为仓库根时不能用 "." scope：git status -- . 会把整个仓库
    # 的脏文件都纳入本任务提交（实测会带上 scope 外文件）。此场景只允许 plan-state.json 里的
    # scope_files / 显式 --path 决定提交面；无 scope 则 NOCHANGE。
    "$repo") : ;;
    "$repo"/*) printf '%s\0' "${plan_dir#$repo/}" ;;
  esac

  # b) plan-state.json .config.scope_files：数组或逗号/空格分隔字符串
  local ps="${plan_dir}/plan-state.json"
  if [ -f "$ps" ]; then
    local raw scope_item
    raw="$(jq -r '
      .config.scope_files as $s
      | if ($s|type)=="array" then $s[]
        elif ($s|type)=="string" then $s
        else empty end
    ' "$ps" 2>/dev/null || true)"
    if [ -n "$raw" ]; then
      # 数组元素逐行输出；字符串可能是逗号/空格分隔
      while IFS= read -r scope_item || [ -n "$scope_item" ]; do
        scope_item="${scope_item%$'\r'}"
        # 对字符串元素再按逗号/空白切分
        local IFS_SAVE="$IFS"
        IFS=$', \t\n'
        local -a parts=()
        read -ra parts <<< "$scope_item"
        IFS="$IFS_SAVE"
        local part
        for part in "${parts[@]}"; do
          [ -n "$part" ] || continue
          # 绝对路径须在 repo 内才转相对
          case "$part" in
            /*)
              abs="$(cd -- "$(dirname -- "$part")" 2>/dev/null && pwd -P)/$(basename -- "$part")" || continue
              case "$abs" in
                "$repo") printf '.\0' ;;
                "$repo"/*) printf '%s\0' "${abs#$repo/}" ;;
              esac ;;
            *) printf '%s\0' "$part" ;;
          esac
        done
      done <<< "$raw"
    fi
  fi

  # c) --path 参数
  for p in "${COMMIT_PATHS[@]}"; do
    case "$p" in
      /*)
        abs="$(cd -- "$(dirname -- "$p")" 2>/dev/null && pwd -P)/$(basename -- "$p")" || continue
        case "$abs" in
          "$repo") printf '.\0' ;;
          "$repo"/*) printf '%s\0' "${abs#$repo/}" ;;
        esac ;;
      *) printf '%s\0' "$p" ;;
    esac
  done
}

cmd_commit() {
  [ -n "$label" ] || die 1 "commit 需 --label <id>"
  local safe
  safe="$(printf '%s' "$label" | tr -cd 'A-Za-z0-9._-')"
  [ -n "$safe" ] || die 1 "--label 白名单过滤后为空"
  # [2026-12-01 CR P2 修正] 先按 git ref 规则拦非法 label 再提交：否则会先落真实提交、
  # 到 git tag 才失败（非原子，留下无 tag 的 wip 提交且 sidecar 无记录）。
  case "$safe" in
    .*|*..*|*.lock) die 1 "非法 --label（ref 规则）：$safe" ;;
  esac

  # 收集 scope，去重、过滤不存在/仓外
  local -A seen_scope=()
  local -a scopes=()
  local cand rel
  while IFS= read -r -d '' cand; do
    [ -n "$cand" ] || continue
    # 规范化 ./ 前缀和尾部 /
    while [ "${cand#./}" != "$cand" ]; do cand="${cand#./}"; done
    cand="${cand%/}"
    # [2026-12-01 CR P1 修正] 拒绝 "." scope（整仓口径会把 scope 外文件带进本任务提交）
    [ -n "$cand" ] || continue
    [ "$cand" = "." ] && continue
    # 拒绝穿越
    case "/${cand}/" in */../*) continue ;; esac
    # 绝对路径不应出现，但防御
    case "$cand" in /*) continue ;; esac
    [ -n "${seen_scope[$cand]:-}" ] && continue
    # 存在性检查：文件或目录存在于 repo 内（也允许已删除但 git 跟踪的路径? status 会报告；这里按存在或 git ls-files）
    if [ -e "${repo}/${cand}" ] || git -C "$repo" ls-files --error-unmatch -- "$cand" >/dev/null 2>&1 \
       || git -C "$repo" ls-files --others --exclude-standard -- "$cand" | grep -q . 2>/dev/null; then
      seen_scope["$cand"]=1
      scopes+=("$cand")
    fi
  done < <(collect_commit_scope)

  if [ ${#scopes[@]} -eq 0 ]; then
    printf '[git-commit] NOCHANGE task=%s label=%s\n' "$task_id" "$label"
    return 0
  fi

  # 取实际有改动的文件（NUL 分隔，解析 rename R  new\0old）
  local -a changed_files=()
  local -a add_files=()
  local -A seen_changed=()
  local -A seen_add=()
  local skip_temp_count=0
  local skip_temp_sample=""
  local rec st p oldp fp
  while IFS= read -r -d '' rec; do
    [ -n "$rec" ] || continue
    st="${rec:0:2}"
    p="${rec:3}"
    oldp=""
    case "$st" in R*|C*)
      IFS= read -r -d '' oldp || oldp=""
      fp="$p"   # new path
      ;;
    *)
      fp="$p"
      ;;
    esac
    [ -n "$fp" ] || continue
    # [2026-12-01 评审修正] 机器自产物不入本任务提交（与 git-baseline diff 的 EXCLUDE_PATHSPECS 同源口径）：
    # planctl .history 自动备份（每写一次多一份，提交会制造噪音/膨胀）、attest 缓存、基线报告与 manifest。
    case "$fp" in
      */.history/*|.history/*|*/.attest-cache/*|.attest-cache/*|*/.git-baseline.json|.git-baseline.json|*/.git-baseline-report.md|.git-baseline-report.md|*/.diff-manifest.json|.diff-manifest.json) continue ;;
    esac
    # [2026-12-01 task-temp-hygiene-memory-boundary-20261201] 临时产物不入任务提交（Rule 100.7）：
    # tmp/ 下任何路径 + 临时后缀文件（仓库内任意位置）一律跳过，防止污染 git log；count>0 时输出 SKIP-TEMP。
    # 先统一去掉 ./ 前缀再判定，避免 ./tmp/x.tmp 漏判。
    while [ "${fp#./}" != "$fp" ]; do fp="${fp#./}"; done
    case "$fp" in
      tmp/*|tmp)
        skip_temp_count=$((skip_temp_count + 1))
        [ -z "$skip_temp_sample" ] && skip_temp_sample="$fp"
        continue
        ;;
    esac
    case "$(basename -- "$fp")" in
      *.tmp|*.tmp.*|*~|*.swp|*.swo|.DS_Store|.#*|._*)
        skip_temp_count=$((skip_temp_count + 1))
        [ -z "$skip_temp_sample" ] && skip_temp_sample="$fp"
        continue
        ;;
    esac
    # 目录条目（未跟踪目录以 / 结尾）展开
    case "$fp" in
      */)
        while IFS= read -r -d '' f; do
          [ -n "$f" ] || continue
          case "$f" in
            */.history/*|.history/*|*/.attest-cache/*|.attest-cache/*|*/.git-baseline.json|.git-baseline.json|*/.git-baseline-report.md|.git-baseline-report.md|*/.diff-manifest.json|.diff-manifest.json) continue ;;
          esac
          # [2026-12-01 task-temp-hygiene-memory-boundary-20261201] 同 Rule 100.7：目录展开子项也过滤临时产物
          while [ "${f#./}" != "$f" ]; do f="${f#./}"; done
          case "$f" in
            tmp/*|tmp)
              skip_temp_count=$((skip_temp_count + 1))
              [ -z "$skip_temp_sample" ] && skip_temp_sample="$f"
              continue
              ;;
          esac
          case "$(basename -- "$f")" in
            *.tmp|*.tmp.*|*~|*.swp|*.swo|.DS_Store|.#*|._*)
              skip_temp_count=$((skip_temp_count + 1))
              [ -z "$skip_temp_sample" ] && skip_temp_sample="$f"
              continue
              ;;
          esac
          if [ -z "${seen_changed[$f]:-}" ]; then
            seen_changed["$f"]=1
            changed_files+=("$f")
          fi
          if [ -z "${seen_add[$f]:-}" ]; then
            seen_add["$f"]=1
            add_files+=("$f")
          fi
        done < <(git -C "$repo" ls-files --others --exclude-standard -z -- "$fp" 2>/dev/null || true)
        ;;
      *)
        if [ -z "${seen_changed[$fp]:-}" ]; then
          seen_changed["$fp"]=1
          changed_files+=("$fp")
        fi
        if [ -z "${seen_add[$fp]:-}" ]; then
          seen_add["$fp"]=1
          add_files+=("$fp")
        fi
        if [ -n "$oldp" ] && [ -z "${seen_add[$oldp]:-}" ]; then
          seen_add["$oldp"]=1
          add_files+=("$oldp")
        fi
        ;;
    esac
  done < <(git -C "$repo" status --porcelain -z -uall -- "${scopes[@]}" 2>/dev/null || true)

  if [ ${#changed_files[@]} -eq 0 ]; then
    if [ "$skip_temp_count" -gt 0 ]; then
      printf '[git-commit] SKIP-TEMP n=%s sample=%s\n' "$skip_temp_count" "$skip_temp_sample"
    fi
    printf '[git-commit] NOCHANGE task=%s label=%s\n' "$task_id" "$label"
    return 0
  fi

  # git add（不加 -A；rename 时把 old/new 都交给 git add 以记录删除）
  if ! git -C "$repo" add -- "${add_files[@]}" >/dev/null 2>&1; then
    printf '[git-commit] ERROR git add failed\n' >&2
    return 2
  fi

  # commit（不加 -a，不加 --no-verify）
  # [2026-12-01 评审修正] 必须带 pathspec：索引里可能已有其他会话/他人 staged 的改动，
  # 裸 `git commit` 会全量提交索引、越出本任务 scope。带 pathspec 后只提交本任务文件。
  local commit_msg="wip(${task_id}): ${label}"
  local commit_out rc=0
  commit_out="$(git -C "$repo" commit -m "$commit_msg" -- "${add_files[@]}" 2>&1)" || rc=$?
  if [ "$rc" -ne 0 ]; then
    printf '[git-commit] ERROR git commit failed: %s\n' "$commit_out" >&2
    return 2
  fi

  local sha
  sha="$(git -C "$repo" rev-parse HEAD 2>/dev/null || true)"
  [ -n "$sha" ] || { printf '[git-commit] ERROR rev-parse HEAD failed\n' >&2; return 2; }

  # sidecar 骨架与 real_commits
  sc_ensure || { printf '[git-commit] ERROR sidecar init failed\n' >&2; return 2; }
  # 兼容旧 sidecar 无 real_commits 字段
  if ! jq -e '.real_commits | type == "array"' "$sidecar" >/dev/null 2>&1; then
    sc_apply '.real_commits = (.real_commits // [])' || { printf '[git-commit] ERROR sidecar real_commits init failed\n' >&2; return 2; }
  fi

  local n
  n="$(jq -r '(.real_commits|length) + 1' "$sidecar" 2>/dev/null || printf '1')"
  local nnn tag_name
  nnn="$(printf '%03d' "$n")"
  tag_name="task/${task_id}/${nnn}-${safe}"

  if ! git -C "$repo" tag -f "$tag_name" "$sha" >/dev/null 2>&1; then
    printf '[git-commit] ERROR git tag failed\n' >&2
    return 2
  fi

  # files JSON 数组
  local files_json
  files_json="$(printf '%s\n' "${changed_files[@]}" | jq -R . | jq -s .)" || files_json='[]'

  sc_apply '(.real_commits += [{n:$n,label:$label,sha:$sha,tag:$tag,at:$at,files:$files}])' \
    --argjson n "$n" --arg label "$label" --arg sha "$sha" --arg tag "$tag_name" \
    --arg at "$now" --argjson files "$files_json" \
    || { printf '[git-commit] ERROR sidecar write failed\n' >&2; return 2; }

  local fcount=${#changed_files[@]}
  local script_path
  script_path="$(readlink -f -- "$0" 2>/dev/null || printf '%s' "$0")"
  if [ "$skip_temp_count" -gt 0 ]; then
    printf '[git-commit] SKIP-TEMP n=%s sample=%s\n' "$skip_temp_count" "$skip_temp_sample"
  fi
  printf '[git-commit] COMMIT %s tag=%s files=%s\n' "$sha" "$tag_name" "$fcount"
  printf '[git-commit] RECOVER bash %s recover %s --restore %s\n' "$script_path" "$plan_dir" "$sha"
  return 0
}

# ─────────────────────────── recover（真实提交/检查点恢复入口） ───────────────────────────
# [2026-12-01 task-git-version-control] What: 列出 baseline/checkpoint/real_commits 并按 sha/tag/ref 恢复文件。
# Why: 真实提交落地后需要可发现、可回滚的恢复入口，避免用户只能手工翻 git reflog。

cmd_recover() {
  if [ "$list_flag" -eq 1 ] || { [ -z "$restore_ref" ] && [ "$list_flag" -eq 0 ]; }; then
    # 默认 --list
    if [ -f "$sidecar" ]; then
      local bref bsha
      bref="$(sc_get '.baseline_ref // ""')"
      bsha="$(sc_get '.baseline_sha // ""')"
      if [ -n "$bref" ] || [ -n "$bsha" ]; then
        printf 'BASELINE %s sha=%s\n' "${bref:-none}" "${bsha:-}"
      else
        printf 'BASELINE none\n'
      fi
      # checkpoints
      local ck_count i cn cl cr cs
      ck_count="$(jq -r '.checkpoints|length' "$sidecar" 2>/dev/null || printf '0')"
      i=0
      while [ "$i" -lt "$ck_count" ]; do
        cn="$(jq -r --argjson i "$i" '.checkpoints[$i].n // ($i+1)' "$sidecar")"
        cl="$(jq -r --argjson i "$i" '.checkpoints[$i].label // ""' "$sidecar")"
        cr="$(jq -r --argjson i "$i" '.checkpoints[$i].ref // ""' "$sidecar")"
        cs="$(jq -r --argjson i "$i" '.checkpoints[$i].sha // ""' "$sidecar")"
        printf 'CKPT %s %s %s %s\n' "$cn" "$cl" "$cr" "$cs"
        i=$((i + 1))
      done
      # real_commits
      local rc_count rn rl rs rt rf
      rc_count="$(jq -r '(.real_commits // [])|length' "$sidecar" 2>/dev/null || printf '0')"
      i=0
      while [ "$i" -lt "$rc_count" ]; do
        rn="$(jq -r --argjson i "$i" '.real_commits[$i].n // ($i+1)' "$sidecar")"
        rl="$(jq -r --argjson i "$i" '.real_commits[$i].label // ""' "$sidecar")"
        rs="$(jq -r --argjson i "$i" '.real_commits[$i].sha // ""' "$sidecar")"
        rt="$(jq -r --argjson i "$i" '.real_commits[$i].tag // ""' "$sidecar")"
        rf="$(jq -r --argjson i "$i" '(.real_commits[$i].files // [])|length' "$sidecar")"
        printf 'REAL %s %s %s tag=%s files=%s\n' "$rn" "$rl" "$rs" "$rt" "$rf"
        i=$((i + 1))
      done
    else
      printf 'BASELINE none\n'
    fi
    local script_path
    script_path="$(readlink -f -- "$0" 2>/dev/null || printf '%s' "$0")"
    # [2026-12-01 task-git-wip-branch-20261201] WIP 列：列出所有 wip/carryover/* 临时分支（branch-snapshot 产物）
    # 数据源 for-each-ref 带 creatordate，无分支时输出 WIP none；取第一条给 RECOVER-HINT 作为示例分支。
    local wref wsha wdate wip_first=""
    while read -r wref wsha wdate; do
      [ -n "$wref" ] || continue
      printf 'WIP %s %s %s\n' "$wref" "$wsha" "$wdate"
      [ -n "$wip_first" ] || wip_first="$wref"
    done < <(git -C "$repo" for-each-ref --format='%(refname:short) %(objectname:short) %(creatordate:short)' refs/heads/wip/carryover 2>/dev/null || true)
    [ -n "$wip_first" ] || printf 'WIP none\n'
    printf 'RECOVER-HINT %s recover %s --restore <sha>\n' "$script_path" "$plan_dir"
    if [ -n "$wip_first" ]; then
      printf 'RECOVER-HINT git diff HEAD..%s\n' "$wip_first"
      printf 'RECOVER-HINT git checkout %s -- <path>\n' "$wip_first"
    fi
    return 0
  fi

  # --restore <ref>
  [ -n "$restore_ref" ] || die 1 "recover 需 --list 或 --restore <ref>"

  # 先写 pre-restore checkpoint（有 sidecar 才写）
  if [ -f "$sidecar" ]; then
    # write_checkpoint 需要 sidecar 存在且 repo_root 匹配
    local sr
    sr="$(sc_get '.repo_root // ""')"
    if [ -n "$sr" ] && [ "$sr" = "$repo" ]; then
      write_checkpoint "pre-restore" "pre-restore" || printf '[git-recover] WARN pre-restore checkpoint failed\n' >&2
    fi
  fi

  # 解析目标：优先在 real_commits 中按 sha 或 tag 匹配
  local target_sha="" target_files_json="[]"
  if [ -f "$sidecar" ]; then
    target_sha="$(jq -r --arg r "$restore_ref" '
      (.real_commits // [])[] | select(.sha==$r or .tag==$r or (.sha|startswith($r)) or ($r != "" and (.tag|endswith($r)))) | .sha
    ' "$sidecar" 2>/dev/null | head -n1 || true)"
    if [ -n "$target_sha" ]; then
      target_files_json="$(jq -c --arg r "$restore_ref" '
        [(.real_commits // [])[] | select(.sha==$r or .tag==$r or (.sha|startswith($r)) or ($r != "" and (.tag|endswith($r)))) | (.files // [])[]] | unique
      ' "$sidecar" 2>/dev/null || printf '[]')"
    fi
  fi

  # 不在 real_commits：要求 --path；目标 sha 用 git rev-parse
  if [ -z "$target_sha" ]; then
    if [ ${#COMMIT_PATHS[@]} -eq 0 ] && [ ${#RESTORE_FILES[@]} -eq 0 ]; then
      die 1 "recover --restore 未匹配 real_commits，需提供 --path"
    fi
    target_sha="$(git -C "$repo" rev-parse --verify "${restore_ref}^{commit}" 2>/dev/null || true)"
    [ -n "$target_sha" ] || die 2 "无法解析 restore ref: $restore_ref"
  fi

  # 确定要恢复的文件：real_commits 命中用其 files；否则/补充用 --path/--file
  local -a restore_paths=()
  if [ "$target_files_json" != "[]" ] && [ -n "$target_files_json" ]; then
    local fp
    while IFS= read -r fp; do
      [ -n "$fp" ] || continue
      restore_paths+=("$fp")
    done < <(jq -r '.[]' <<<"$target_files_json" 2>/dev/null || true)
  fi
  local p
  for p in "${COMMIT_PATHS[@]}" "${RESTORE_FILES[@]}"; do
    [ -n "$p" ] || continue
    restore_paths+=("$p")
  done

  # 去重并规范化
  local -A seen_rp=()
  local -a uniq_paths=()
  local rp
  for rp in "${restore_paths[@]}"; do
    [ -n "$rp" ] || continue
    case "$rp" in /*) continue ;; esac
    case "/${rp}/" in */../*) continue ;; esac
    while [ "${rp#./}" != "$rp" ]; do rp="${rp#./}"; done
    [ -n "$rp" ] || continue
    [ -n "${seen_rp[$rp]:-}" ] && continue
    seen_rp["$rp"]=1
    uniq_paths+=("$rp")
  done

  if [ ${#uniq_paths[@]} -eq 0 ]; then
    printf '[git-recover] NOCHANGE\n'
    return 0
  fi

  # [2026-12-01 CR P1 修正] 逐文件 restore：git restore 对「提交中含删除路径」是整批失败（全或无），
  # 会让其余文件一个都还原不了。改为逐文件：目标提交中不存在该路径（该提交里是删除）→ 跳过并计数，
  # 不擅自删除工作树文件；存在则单独 restore，单个失败累计后统一 rc=2 并列出失败路径。
  local restored=0 skipped=0 failed=0
  local -a failed_paths=()
  for p in "${uniq_paths[@]}"; do
    if ! git -C "$repo" cat-file -e "${target_sha}^{commit}:${p}" 2>/dev/null; then
      skipped=$(( skipped + 1 ))
      continue
    fi
    if git -C "$repo" restore --source="$target_sha" --worktree -- "$p" 2>/dev/null; then
      restored=$(( restored + 1 ))
    else
      failed=$(( failed + 1 ))
      failed_paths+=("$p")
    fi
  done
  if [ "$failed" -gt 0 ]; then
    printf '[git-recover] ERROR git restore failed for %s: %s\n' "$target_sha" "${failed_paths[*]}" >&2
    return 2
  fi
  if [ "$restored" -eq 0 ]; then
    printf '[git-recover] NOCHANGE (skipped=%s, 目标提交中这些路径均为删除)\n' "$skipped"
    return 0
  fi

  printf '[git-recover] RESTORED %s files from %s (skipped=%s)\n' "$restored" "$restore_ref" "$skipped"
  return 0
}

# ─────────────────────────── branch-snapshot（整树快照到 wip/ 临时分支） ───────────────────────────
# [2026-12-01 task-git-wip-branch-20261201] What: 把当前工作树整树（含未跟踪、含其他会话在途改动）快照成
#       wip/ 前缀临时分支：临时索引 write-tree + commit-tree + update-ref，真实 index/HEAD/工作树逐字节不变。
# Why: 用户 2026-12-01「不方便进主分支，就进临时分支；临时分支必须有完整修改记录」。活会话的脏改动此前被
#       carryover 直接跳过，连无风险快照都不做，会话断链即丢整段工作。临时分支只作记录，不自动合并。
cmd_branch_snapshot() {
  local br="${branch_opt:-wip/carryover/$(date +%Y%m%d)-all}"
  local lbl="${label:-auto}"
  local saved_excl=("${EXCLUDE_PATHSPECS[@]}")
  local saved_rel=("${EXCLUDE_REL_PATHS[@]+"${EXCLUDE_REL_PATHS[@]}"}")
  # 分支名纪律：必须 wip/ 前缀，且拒绝会破坏 ref 语法的字符
  case "$br" in
    wip/*) ;;
    *) die 1 "分支名必须以 wip/ 开头: $br" ;;
  esac
  case "$br" in
    *' '*|*'..'*|*'~'*|*'^'*|*':'*|*'?'*|*'*'*|*'['*|*'\'*)
      die 1 "分支名含非法字符: $br" ;;
  esac

  # 整树快照：临时清空排除路径（调试记录、机器自产物也要完整留档），生成后恢复原值
  EXCLUDE_PATHSPECS=()
  EXCLUDE_REL_PATHS=()
  local rc=0
  make_tree || rc=$?
  EXCLUDE_PATHSPECS=("${saved_excl[@]}")
  EXCLUDE_REL_PATHS=("${saved_rel[@]+"${saved_rel[@]}"}")
  [ "$rc" -eq 0 ] || die 2 "生成整树失败（make_tree rc=$rc）"

  local head_sha="" head_tree=""
  head_sha="$(git -C "$repo" rev-parse --verify --quiet HEAD 2>/dev/null || true)"
  if [ -n "$head_sha" ]; then
    head_tree="$(git -C "$repo" rev-parse --verify --quiet 'HEAD^{tree}' 2>/dev/null || true)"
  fi

  # 无变化：不建新提交，避免 wip 分支制造空提交噪音
  if [ -n "$head_tree" ] && [ "$CUR_TREE" = "$head_tree" ]; then
    printf '[git-snapshot] NOCHANGE branch=%s\n' "$br"
    return 0
  fi

  local sha files
  sha="$(commit_tree "$CUR_TREE" "wip-snapshot $br $lbl $now" "$head_sha")" || die 2 "commit-tree 失败"
  git -C "$repo" update-ref "refs/heads/$br" "$sha" || die 2 "update-ref refs/heads/$br 失败"

  if [ -n "$head_tree" ]; then
    files="$(git -C "$repo" diff --name-only "$head_tree" "$CUR_TREE" 2>/dev/null | wc -l | tr -d ' ')"
  else
    files="$(count_tree_files "$CUR_TREE")"
  fi

  printf '[git-snapshot] BRANCH %s sha=%s files=%s\n' "$br" "$sha" "$files"
  printf '[git-snapshot] VIEW git diff --stat HEAD..%s\n' "$br"
  printf '[git-snapshot] RESTORE git checkout %s -- <path>\n' "$br"
  return 0
}

# ─────────────────────────── 派发 ───────────────────────────

case "$cmd" in
  snapshot) cmd_snapshot ;;
  checkpoint) cmd_checkpoint ;;
  diff) cmd_diff ;;
  manifest) cmd_manifest ;;
  dispose) cmd_dispose ;;
  restore) cmd_restore ;;
  anchor-auth) cmd_anchor_auth ;;
  anchor-preexisting) cmd_anchor_preexisting ;;
  status) cmd_status ;;
  commit) cmd_commit ;;
  recover) cmd_recover ;;
  branch-snapshot) cmd_branch_snapshot ;;
esac
