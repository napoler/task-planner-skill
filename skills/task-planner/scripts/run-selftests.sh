#!/usr/bin/env bash
# run-selftests.sh — 全量 selftest 回归的统一入口（输入指纹缓存版）
#
# What:
#   枚举 scripts/selftest-*.sh 逐个执行，逐脚本输出 [run]/[reused]/[FAIL]，
#   末行以既有口径汇总 "Total: N PASS=x FAIL=y"（另附 reused=z，簿记可只抄前半）。
#   指纹 = 全部 selftest 脚本内容 + 技能源目录状态戳（git porcelain+HEAD，非 git 仓降级 tree-hash）；
#   指纹未变的脚本命中缓存即跳过重跑（[reused]），rc/FAIL 数照缓存值入账。
#   [Task4 2026-11-27] 汇总前对每个被枚举脚本跑 selftest-assertion-guard.sh（复用已捕获输出，
#   不重复执行脚本）：PASS=0 且 FAIL=0 的零断言假绿脚本计入 FAIL，任一命中 → 整体 exit 1。
#
# Why（病灶与移植来源）：
#   task-planner 实测病灶=单任务固定开销含两轮全量回归（77 脚本 × 5-12s ≈ 6-15min/轮），
#   而两轮之间技能源码常零变更仍全量重跑；且历史上无任何入口/缓存机制，主进程手工 for 循环逐跑。
#   本脚本移植两处外部机制：
#     ① comet 0.4.5 检查证据指纹复用（输入语义匹配即 reused，绝不因缓存粉饰失败）；
#     ② planning-with-files KV-cache 稳定设计（未变化的检查不重复执行）。
#   缓存仅省 CPU，不省正确性：--fresh 可无视缓存全量重跑。
#
# 命名说明（2026-10-11 改名裁决）：
#   原名 selftest-runner.sh 以 selftest- 开头，会被自身 glob selftest-*.sh 命中 → 无参重跑全量
#   无限递归（实测 2000+ 进程）；且 selftest-registry.sh T02 要求每个 selftest-*.sh 登记 registry，
#   而本脚本是"入口"不是"断言脚本"，不该登记。改名 run-selftests.sh 一并规避两者，语义更准确。
#
# 用法：
#   run-selftests.sh                # 跑全部（命中缓存则复用）
#   run-selftests.sh --fresh        # 忽略缓存，全量重跑（新基线/发布前用）
#   run-selftests.sh --only PAT     # 仅跑脚本名匹配 PAT 的子集（如 --only dispatch；"--only PAT" 与 "--only=PAT" 均可）
#   run-selftests.sh --status       # 只读：打印指纹与缓存目录，立即退出（不执行任何脚本）
#   run-selftests.sh --affected [--base REF]  # 按受影响域选子集（fast 集兜底）
# 合并/发布前仍以 --fresh 全量为完成判据（子集=开发内环）
#
# 环境变量：
#   TASK_PLANNER_SELFTEST_CACHE_DIR   # 自定义缓存根目录（默认 ~/.cache/task-planner-selftest）

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"

# [2026-12-12 task-skill-fix-audit-20261212 SYS-1] 卫星 selftest 纳入枚举。
# What：SELFTEST_LIST = 本目录 selftest-*.sh + <repo>/skills/*/scripts/selftest-*.sh（存在性守卫）；
#   base 命名跨 skill 唯一：卫星=<skill-name>__<basename>，task-planner 保持原名（两处循环共用本规则，
#   防 selftest-locked-decisions.sh 等同名脚本输出文件串台）。
# Why：原两处 for 只枚举 $SCRIPT_DIR/selftest-*.sh，卫星（context-corrector/lean-refine/workflow-model-tiers
#   等）的守护永不运行，红门不可见。
# 回退：SATELLITE_SELFTESTS=0 → 仅本目录（原行为，向后兼容）。
SATELLITE_SELFTESTS="${SATELLITE_SELFTESTS:-1}"
SELFTEST_LIST=()
if [ "$SATELLITE_SELFTESTS" != "0" ]; then
  for _sat in "$REPO_ROOT"/skills/*/scripts/selftest-*.sh; do
    [ -f "$_sat" ] || continue
    # 部署位下 REPO_ROOT/skills/task-planner 与本目录重合 → 跳过，避免重复枚举
    [ "$(dirname "$_sat")" = "$SCRIPT_DIR" ] && continue
    SELFTEST_LIST+=("$_sat")
  done
fi
for _own in "$SCRIPT_DIR"/selftest-*.sh; do
  [ -f "$_own" ] || continue
  SELFTEST_LIST+=("$_own")
done
selftest_base() {
  local p="$1" d
  d="$(dirname "$p")"
  if [ "$(dirname "$d")" = "$SKILL_ROOT" ]; then
    basename "$p" .sh
  else
    printf '%s__%s\n' "$(basename "$(dirname "$d")")" "$(basename "$p" .sh)"
  fi
}

CACHE_DIR="${TASK_PLANNER_SELFTEST_CACHE_DIR:-${HOME}/.cache/task-planner-selftest}"
FRESH=0; ONLY=""; STATUS=0; AFFECTED=0; BASE_REF="master"
# 参数解析（2026-10-11 缺陷修正）：while+shift 循环，--only PAT 分离写法与 --only=PAT 相等写法均支持；
# 原 for+PREV 方案中 "--only PAT" 分离写法会在下一轮 case 把 PAT 落入 * 分支误报 usage
while [ $# -gt 0 ]; do
  case "$1" in
    --fresh)   FRESH=1; shift ;;
    --status)  STATUS=1; shift ;;
    --only)    ONLY="${2:-}"; shift 2 ;;
    --only=*)  ONLY="${1#--only=}"; shift ;;
    --affected) AFFECTED=1; shift ;;
    --base)     BASE_REF="${2:-master}"; shift 2 ;;
    --base=*)   BASE_REF="${1#--base=}"; shift ;;
    *) echo "usage: $0 [--fresh] [--only PAT] [--affected] [--base REF] [--status]" >&2; exit 2 ;;
  esac
done

# [2026-12-07 task-failopen-selftest-slim-20261207 修复5] --affected 受影响面子集选择
# What: git diff（BASE...HEAD+未提交）文件列表 × 声明式域映射表 → selftest 子集；
#       全不命中或 diff 为空 → fast 集（核心门 selftest）。--only 优先级高于 --affected。
# Why:  全量 162 脚本每轮 6-15 分钟而两轮间源码常零变更或仅单域变更；按域选子集把日常回归
#       降到分钟内。声明式映射为开放清单（可增补）；合并/发布前仍应跑 --fresh 全量兜底。
# 边界:  映射未覆盖的域不猜（宁漏勿错）；git 不可用或非仓 → 无法算受影响面，退化 fast 集（合并/发布前须 --fresh 全量兜底）。
# 位置:  置于 --status 早退之前，使 --affected --status 也能观察到实际选定的子集模式。
if [ "$AFFECTED" -eq 1 ] && [ -z "$ONLY" ]; then
  _aff_diff="$(git -C "$REPO_ROOT" diff "${BASE_REF}...HEAD" --name-only 2>/dev/null; git -C "$REPO_ROOT" diff HEAD --name-only 2>/dev/null; git -C "$REPO_ROOT" ls-files --others --exclude-standard 2>/dev/null)" || _aff_diff=""
  _aff_files="$(printf '%s\n' "$_aff_diff" | grep -v '^$' | sort -u)"
  if [ -z "$_aff_files" ]; then
    echo "[affected] diff 为空（vs ${BASE_REF}）→ 跑 fast 集"
    ONLY="worktree-required|worktree-gate|format-contract|waiver-log|hook-latency|todo-plan-integration"
  else
    _sel=""
    # 声明式域映射表（开放清单：key=grep -E 域模式，value=空格分隔的 selftest 名单；按需增补）
    # 说明: IFS='|' 只切两列，故域模式用单条 grep -E 表达式；一个域多个模式各占一行，名单列空格分隔。
    while IFS='|' read -r _pat _tests; do
      [ -n "$_pat" ] || continue
      if printf '%s\n' "$_aff_files" | grep -Eq -- "$_pat"; then
        _sel="$_sel $_tests"
      fi
    done <<'AFFECTED_MAP'
spec-contract|selftest-format-contract
format[-_]contract|selftest-format-contract
selftest-format-contract|selftest-format-contract
check-worktree|selftest-worktree-required selftest-worktree-gate
worktree-gate|selftest-worktree-required selftest-worktree-gate
smart-merge-back|selftest-smart-merge selftest-smart-merge-analysis selftest-review-library selftest-pointer-lifecycle selftest-deploy-all-skills selftest-stage-advance selftest-worktree-required selftest-worktree-gate
waiver-log|selftest-waiver-log
run-selftests|selftest-registry selftest-assertion-guard selftest-todo-plan-integration
selftest-registry|selftest-registry selftest-assertion-guard selftest-todo-plan-integration
selftest-assertion-guard|selftest-registry selftest-assertion-guard selftest-todo-plan-integration
hook|selftest-hook-latency selftest-hook-contract selftest-verify-hooks
zcode-pretooluse|selftest-hook-latency selftest-hook-contract selftest-verify-hooks
zcode-userpromptsubmit|selftest-hook-latency selftest-hook-contract selftest-verify-hooks
planctl|selftest-plan-audit-gate selftest-vc-gate selftest-locked-decisions
plan-state|selftest-plan-audit-gate selftest-vc-gate selftest-locked-decisions
attest|selftest-plan-audit-gate selftest-vc-gate selftest-locked-decisions
check-complete|selftest-gate-schedule selftest-gate-degraded selftest-softonly-gate selftest-waiver-log
cc-main-gates|selftest-gate-schedule selftest-gate-degraded selftest-softonly-gate selftest-waiver-log
cc-final-gates|selftest-gate-schedule selftest-gate-degraded selftest-softonly-gate selftest-waiver-log
AFFECTED_MAP
    _sel="$(printf '%s' "${_sel# }" | tr ' ' '\n' | sort -u | grep -v '^$' | paste -sd'|' -)"
    if [ -n "$_sel" ]; then
      echo "[affected] 命中域映射 → 子集模式: $_sel"
      ONLY="$_sel"
    else
      echo "[affected] diff 非空但无域命中 → 跑 fast 集"
      ONLY="worktree-required|worktree-gate|format-contract|waiver-log|hook-latency|todo-plan-integration"
    fi
  fi
fi

# ---- 全局指纹：所有 selftest 内容 + 技能源目录状态 ——
# [2026-12-12 SYS-1] 卫星 selftest 内容与 skills/ 未提交变更纳入指纹；否则卫星改动命中旧缓存 = 假绿。
fingerprint() {
  local content_hash state_hash _state
  content_hash="$( { cat "$SCRIPT_DIR"/selftest-*.sh 2>/dev/null; \
                    [ "$SATELLITE_SELFTESTS" != "0" ] && cat "$REPO_ROOT"/skills/*/scripts/selftest-*.sh 2>/dev/null; \
                  } | sha256sum | cut -d' ' -f1)"
  if [ -d "$REPO_ROOT/.git" ] && git -C "$REPO_ROOT" rev-parse HEAD >/dev/null 2>&1; then
    # git 仓：HEAD + 未提交变更（含未跟踪）——任何技能源码变动都使指纹失效
    _state="$(git -C "$REPO_ROOT" rev-parse HEAD 2>/dev/null; git -C "$REPO_ROOT" status --porcelain "$SKILL_ROOT" 2>/dev/null)"
    if [ "$SATELLITE_SELFTESTS" != "0" ]; then
      _state="$_state$(git -C "$REPO_ROOT" status --porcelain "$REPO_ROOT/skills" 2>/dev/null)"
    fi
    state_hash="$(printf '%s' "$_state" | sha256sum | cut -d' ' -f1)"
  else
    # 非 git 仓：目录内容 tree-hash（慢路径，仅在无 .git 时触发）
    _state="$(find "$SKILL_ROOT" -type f \( -name '*.sh' -o -name '*.md' -o -name '*.json' \) \
      -exec sha256sum {} + 2>/dev/null)"
    if [ "$SATELLITE_SELFTESTS" != "0" ]; then
      _state="$_state$(find "$REPO_ROOT/skills" -type f \( -name '*.sh' -o -name '*.md' -o -name '*.json' \) \
        -exec sha256sum {} + 2>/dev/null | sort -k2)"
    fi
    state_hash="$(printf '%s' "$_state" | sort -k2 | sha256sum | cut -d' ' -f1)"
  fi
  printf '%s' "${content_hash}${state_hash}" | sha256sum | cut -d' ' -f1
}

FP="$(fingerprint)"
if [ "$STATUS" = "1" ]; then
  # --status 只读（2026-10-11 缺陷修正）：打印指纹后立即退出，绝不进入执行循环
  echo "fingerprint=$FP cache_dir=$CACHE_DIR"
  # [2026-12-12 SYS-1] 列出实际枚举面（含卫星），只读
  echo "selftest_count=${#SELFTEST_LIST[@]} satellite_selftests=$([ "$SATELLITE_SELFTESTS" != "0" ] && echo on || echo off)"
  for _s in "${SELFTEST_LIST[@]:-}"; do
    [ -n "$_s" ] || continue
    echo "selftest: $(selftest_base "$_s")  <- $_s"
  done
  exit 0
fi

TOTAL=0; PASSN=0; FAILN=0; RUNN=0; REUSEDN=0; FAILED_LIST=""
mkdir -p "$CACHE_DIR"

# [task-perf-opt Change #11] top-5 重脚本并行化（config selftest_heavy_concurrent=on 启用，default off）：
# 计时诊断实测 top-5（final-gate-hash/requirement-coverage/vc-gate/plan-tier/smart-merge）合计 86.2s=42% 全量。
# on + fresh 模式下 top-5 后台并行（& + wait）执行，其余 73 脚本串行；总 Total 行汇总逻辑不变（PASS/FAIL 照算）。
# 各 top-5 脚本独立写自己的输出文件（无共享状态），并行安全。off（默认）/非 fresh/带 --only → 全串行（原行为）。
_PARALLEL_MODE="$(jq -r '.properties.selftest_heavy_concurrent.default // "off"' "$SKILL_ROOT/config.json" 2>/dev/null || echo off)"
case "$_PARALLEL_MODE" in ''|off|on) ;; *) _PARALLEL_MODE=off ;; esac
_PARALLEL_ACTIVE=0
if [ "$_PARALLEL_MODE" = "on" ] && [ "$FRESH" = "1" ] && [ -z "$ONLY" ]; then _PARALLEL_ACTIVE=1; fi
_TOP5_RE='final-gate-hash|requirement-coverage|vc-gate|plan-tier|smart-merge'
# [2026-11-25 defect-fix P1] 缓存完整性校验：原实现 read 失败 || true + ${rc:-0} 兜底，
# 缓存文件损坏/被篡改（空文件、'0 999 999'）时按 rc=0 PASS 复用 → 假绿且脚本根本不执行。
# 缓存内容必须是恰好三个整数 'N N N'，否则判为无效并强制重跑。
_cache_valid() {
  local cf="$1" line
  [ -f "$cf" ] || return 1
  line="$(cat "$cf" 2>/dev/null)"
  printf '%s' "$line" | grep -qE '^[0-9]+ [0-9]+ [0-9]+$' || return 1
  return 0
}
# [2026-11-27 Task3 终审修复 P1] 缓存命中幻影 FAIL：
#   Why：原缓存分支无条件合成 `Total: PASS=0 FAIL=0` 供 guard 扫描；3 个存量枚举脚本使用非标准
#   Total 格式（`Total: N pass, N fail` / `TOTAL: N PASS / N FAIL` 等），harness 解析 p=f=0 后
#   assertion-guard 把零断言误判为失败（隔离缓存实测 fresh rc0 / cached rc1 幻影 FAIL）。
#   What：仅在缓存 p=f=0 时实跑目标一次，把真实输出落到 out_file 供 guard 扫描；rc/p/f 仍按缓存
#   记账、不写回缓存，PASS/FAIL 统计口径不变；p>0||f>0 保持原合成行，不增加额外开销。
#   选型理由：相比把规范化 Total 写成缓存第 4 字段，本方案不改缓存文件格式，存量缓存零迁移成本。
_probe_zero_assertion() {
  local script="$1" out_file="$2"
  # 此处不关心 rc：仅捕获输出给 guard；本脚本未启用 set -e，非零返回不会中断汇总。
  bash "$script" > "$out_file" 2>&1
}
# 单脚本执行封装：写独立结果文件 <res_file>（4 字段：rc p f mode），供并行/串行统一汇总
exec_one() {
  local script="$1" base="$2" cache_key="$3" cache_file="$4" res_file="$5" log_file="$6" out_file="$7"
  local rc p f
  if [ "$FRESH" = "0" ] && _cache_valid "$cache_file"; then
    read -r rc p f < "$cache_file"
    # [Task4] 缓存命中无原始输出：有断言计数时用缓存计数合成最小 Total 行供 guard 复核（避免重跑）；
    # [2026-11-27 Task3] p=f=0 改为实跑取真实输出，规避非标准 Total 格式被解析成零断言的幻影 FAIL。
    if [ "$p" -eq 0 ] && [ "$f" -eq 0 ]; then
      _probe_zero_assertion "$script" "$out_file"
    else
      printf 'Total: PASS=%s FAIL=%s\n' "$p" "$f" > "$out_file"
    fi
    printf '%s %s %s reused\n' "$rc" "$p" "$f" > "$res_file"
    printf '[reused] %s (rc=%s PASS=%s FAIL=%s)\n' "$base" "$rc" "$p" "$f" >> "$log_file"
    return 0
  fi
  # 缓存损坏：删除后强制实跑（^[0-9]+ [0-9]+ [0-9]+$ 校验失败时不复用）
  [ -f "$cache_file" ] && rm -f "$cache_file"
  out="$(bash "$script" 2>&1)"; rc=$?
  # [Task4] 保留原始输出供汇总处 guard 复核（各脚本独立文件，并行安全）
  printf '%s\n' "$out" > "$out_file"
  p="$(printf '%s\n' "$out" | grep -oE 'PASS=[0-9]+' | tail -1 | cut -d= -f2)"
  f="$(printf '%s\n' "$out" | grep -oE 'FAIL=[0-9]+' | tail -1 | cut -d= -f2)"
  [ -z "$p" ] && p=0; [ -z "$f" ] && f=0
  # [2026-11-25 defect-fix P1] 自报 FAIL>0 即使 rc=0 也视为失败，杜绝"断言失败却 exit 0"假绿。
  if [ "$rc" -eq 0 ] && [ "$f" -gt 0 ]; then rc=1; fi
  if [ "$rc" = "0" ]; then printf '%s %s %s\n' "$rc" "$p" "$f" > "$cache_file"; fi
  if [ "$rc" = "0" ]; then
    printf '0 %s %s run\n' "$p" "$f" > "$res_file"
    printf '[run]    %s (rc=0 PASS=%s FAIL=%s)\n' "$base" "$p" "$f" >> "$log_file"
  else
    printf '%s %s %s fail\n' "$rc" "$p" "$f" > "$res_file"
    printf '[FAIL]   %s (rc=%s FAIL=%s)\n' "$base" "$rc" "$f" >> "$log_file"
  fi
  return 0
}
_RUN_DIR="$(mktemp -d "${TMPDIR:-/tmp}/task-planner-run-XXXXXX")"
trap 'rm -rf "$_RUN_DIR"' EXIT

for script in "${SELFTEST_LIST[@]:-}"; do
  [ -f "$script" ] || continue
  # 防御性兜底（2026-10-11）：显式排除自身——即使未来本目录再出现 selftest- 前缀的非断言脚本，
  # 也不会被枚举命中导致递归
  [ "$script" = "$SCRIPT_DIR/run-selftests.sh" ] && continue
  # [Task4 2026-11-27] guard 是需参数的元检查器，不是断言脚本：不纳入枚举计数，避免无参 rc2 污染基线
  [ "$(basename "$script")" = "selftest-assertion-guard.sh" ] && continue
  base="$(selftest_base "$script")"
  # [2026-12-07 修复5 配套] 原 grep -q 按 BRE 把 '|' 当字面量，--affected 生成的 a|b|c 会选中空集；
  # 改 -E 后 --only 的单名模式语义不变（tier-consistency 等既有调用不受影响）。
  if [ -n "$ONLY" ] && ! printf '%s' "$base" | grep -qE -- "$ONLY"; then continue; fi
  TOTAL=$((TOTAL+1))
  cache_key="$(printf '%s' "$FP$base" | sha256sum | cut -d' ' -f1)"
  cache_file="$CACHE_DIR/$cache_key"

  if [ "$_PARALLEL_ACTIVE" = "1" ] && printf '%s' "$base" | grep -qE "^${_TOP5_RE}\$"; then
    # top-5 重脚本 → 后台并行（各写独立 res/log，无共享状态，竞态安全）
    res_file="$_RUN_DIR/$base.res"; log_file="$_RUN_DIR/$base.log"; out_file="$_RUN_DIR/$base.out"
    ( exec_one "$script" "$base" "$cache_key" "$cache_file" "$res_file" "$log_file" "$out_file" ) &
    _PAR_PIDS="$_PAR_PIDS $!"
    continue
  fi

  # 串行执行（非 top-5，或并行未启用）
  if [ "$FRESH" = "0" ] && _cache_valid "$cache_file"; then
    read -r rc p f < "$cache_file"
    # [Task4] 缓存命中合成最小 Total 行供 guard 复核（不重跑脚本）；
    # [2026-11-27 Task3] p=f=0 时实跑取真实输出供 guard 扫描，计数仍按缓存入账（幻影 FAIL 修复）。
    if [ "$p" -eq 0 ] && [ "$f" -eq 0 ]; then
      _probe_zero_assertion "$script" "$_RUN_DIR/$base.out"
    else
      printf 'Total: PASS=%s FAIL=%s\n' "$p" "$f" > "$_RUN_DIR/$base.out"
    fi
    REUSEDN=$((REUSEDN+1))
    # [2026-11-25 defect-fix P1] 复用缓存同样要求 f=0 才算 PASS
    if [ "$rc" = "0" ] && [ "$f" -eq 0 ]; then PASSN=$((PASSN+1)); else FAILN=$((FAILN+1)); FAILED_LIST="$FAILED_LIST $base"; fi
    echo "[reused] $base (rc=$rc PASS=$p FAIL=$f)"
    continue
  fi
  # 缓存损坏：删除后强制实跑
  [ -f "$cache_file" ] && rm -f "$cache_file"
  RUNN=$((RUNN+1))
  out="$(bash "$script" 2>&1)"; rc=$?
  # [Task4] 原始输出留给 guard 复核（与单脚本文件一一对应）
  printf '%s\n' "$out" > "$_RUN_DIR/$base.out"
  p="$(printf '%s\n' "$out" | grep -oE 'PASS=[0-9]+' | tail -1 | cut -d= -f2)"
  f="$(printf '%s\n' "$out" | grep -oE 'FAIL=[0-9]+' | tail -1 | cut -d= -f2)"
  [ -z "$p" ] && p=0; [ -z "$f" ] && f=0
  # [2026-11-25 defect-fix P1] 自报 FAIL>0 即使 rc=0 也判 FAIL；同时修正 run= 计数（原在缓存判断前，reused 也计入 run）
  if [ "$rc" -eq 0 ] && [ "$f" -gt 0 ]; then rc=1; fi
  if [ "$rc" = "0" ]; then printf '%s %s %s\n' "$rc" "$p" "$f" > "$cache_file"; fi
  if [ "$rc" = "0" ]; then PASSN=$((PASSN+1)); echo "[run]    $base (rc=0 PASS=$p FAIL=$f)"; else FAILN=$((FAILN+1)); FAILED_LIST="$FAILED_LIST $base"; echo "[FAIL]   $base (rc=$rc FAIL=$f)"; fi
done

# [task-perf-opt Change #11] 并行 top-5 汇总：wait 后台 + 读各 res_file 更新统计 + 打印各 log
if [ -n "${_PAR_PIDS:-}" ]; then
  for _pp in $_PAR_PIDS; do wait "$_pp" 2>/dev/null || true; done
  for _res in "$_RUN_DIR"/*.res; do
    [ -f "$_res" ] || continue
    _b="$(basename "$_res" .res)"
    read -r _rc _p _f _m < "$_res" 2>/dev/null || true
    _log="$_RUN_DIR/${_b}.log"
    [ -f "$_log" ] && cat "$_log"
    case "$_m" in
      reused) REUSEDN=$((REUSEDN+1));;
      run) RUNN=$((RUNN+1));;
      *) RUNN=$((RUNN+1));;
    esac
    # [2026-11-25 defect-fix P1] 并行汇总同样要求 rc=0 且 f=0
    if [ "${_rc:-0}" = "0" ] && [ "${_f:-0}" -eq 0 ]; then PASSN=$((PASSN+1)); else FAILN=$((FAILN+1)); FAILED_LIST="$FAILED_LIST $_b"; fi
  done
fi

# [Task4 2026-11-27] 零断言拒绝汇总：对每个被发现脚本跑 guard（第二参复用已捕获输出，不重跑）。
#   仅对当前计入 PASS 的脚本追补 FAIL：已因 rc/自报 FAIL 失败的脚本不重复计数，保持基线口径。
GUARD="$SCRIPT_DIR/selftest-assertion-guard.sh"
if [ ! -f "$GUARD" ]; then echo "[assertion-guard] rc2: guard missing: $GUARD" >&2; exit 2; fi
GUARD_FAIL_LIST=""
for script in "${SELFTEST_LIST[@]:-}"; do
  [ -f "$script" ] || continue
  [ "$(basename "$script")" = "selftest-assertion-guard.sh" ] && continue
  base="$(selftest_base "$script")"
  if [ -n "$ONLY" ] && ! printf '%s' "$base" | grep -qE -- "$ONLY"; then continue; fi
  out_file="$_RUN_DIR/$base.out"
  if [ ! -f "$out_file" ]; then
    echo "[ASSERTION-GUARD-FAIL] $base (no captured output)" >&2
    GUARD_FAIL_LIST="$GUARD_FAIL_LIST $base"
  elif ! bash "$GUARD" "$script" "$out_file" >/dev/null 2>&1; then
    echo "[ASSERTION-GUARD-FAIL] $base" >&2
    GUARD_FAIL_LIST="$GUARD_FAIL_LIST $base"
  fi
done
for base in $GUARD_FAIL_LIST; do
  case " $FAILED_LIST " in
    *" $base "*) continue ;;
  esac
  # 从 PASS 移项到 FAIL，保持 PASS+FAIL=TOTAL 的汇总不变量
  [ "$PASSN" -gt 0 ] && PASSN=$((PASSN-1))
  FAILN=$((FAILN+1)); FAILED_LIST="$FAILED_LIST $base"
done

echo "Total: $TOTAL PASS=$PASSN FAIL=$FAILN (run=$RUNN reused=$REUSEDN)"
[ -n "$FAILED_LIST" ] && echo "Failed:$FAILED_LIST"
[ "$FAILN" -gt 0 ] && exit 1
exit 0
