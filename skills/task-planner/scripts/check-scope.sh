#!/usr/bin/env bash
# check-scope.sh — PreToolUse guard: verify Write/Edit against session-scoped plan-required sentinel
#
# 哨兵机制：
#   - SessionStart 时 task-plan-init.cjs 写会话私有哨兵 <ROOT>/plans/.plan_required_side/<sidkey>.plan_required
#   - Agent 创建有效计划后调用 plan-created.cjs 清除本会话哨兵
#   - 哨兵存在时，禁止向非 plans/ 路径写入
#
# [2026-09-10 task-planrequired-race] 修改说明：原行为=从 $PWD 向上 4 级盲搜全局共享 .plan-required
#   （B2 位置写串 / B4 无会话归属，他会话写哨兵即误拦本会话）。现改为：
#   - 项目根解析：从 $PWD 向上找含 plans/ 的祖先（≤6 级）；找不到 → 无项目无拦截 exit 0
#   - 会话侧：env TASK_PLANNER_SID（zcode-pretooluse 透传）→ 本会话 side 哨兵判定；
#     check-time 仲裁（D10）：ROOT/plans 下任一 task_plan.md（不含 archive 前缀目录）mtime 晚于
#     哨兵 created_epoch → 视为计划已满足放行（毫秒/秒 epoch 均兼容，取不到时间戳按存在即拦，保守）
#   - legacy 降级：无 sid 或 side 未命中时仅查 <ROOT>/.plan-required 固定位置（原 4 级盲搜已删除）
#   - plans/ 目录豁免 + 文件名豁免表原样保留；set -eu 与 exit code 语义（0=放行 1=拦）不变
#
# Usage (from PreToolUse hook):
#   TASK_PLANNER_SID=<sid> check-scope.sh Write "/path/to/file"
#   check-scope.sh Edit "/path/to/file"            （无 sid → legacy 降级）
#
# Exit codes:
#   0 = ALLOWED。放行来源（按实际代码逐条枚举；节号=代码内 ①-⑥ 标记）:
#     · 空 FILE_PATH（部分工具调用不含路径，脚本入口即放行）
#     · 无项目根（无 plans/ 祖先，≤6 级上溯；无 plans/ 项目不产生哨兵）
#     · 写 plans/ 目录（创建计划本身豁免，节 ②；4 个派生 MD 除外，见节②前置）
#     · 豁免文件名（memory 前缀 + 豁免表，节 ③）
#     · D10 check-time 仲裁（task_plan.md mtime 晚于哨兵 created_epoch，节 ⑤）
#     · D10'' attestation 仲裁（side 指针 + plan_sha256 一致，节 ⑤）
#     · P1 会话级轻量标记 .plan_lightweight + 机械产物区/gitignore 区（节 ④ 口径①，
#       由 task-plan-init.cjs 检出轻量/机械词面时写入；该标记仅免「无计划」门控，不放开受管文件写入）
#     · P1 机械产物区（项目根下 tmp/ output/ .cache/）或 gitignore 区（git check-ignore 命中，节 ④ 口径②；
#       legacy .plan-required 哨兵在位时亦经同入口放行，节 ⑥）
#     · 无哨兵（会话 side 未命中且 legacy .plan-required 不存在，节 ⑥）
#   1 = BLOCKED (哨兵存在且判定未满足，写入 plans/ 外非豁免路径，派生 MD 无 render 令牌，或 worktree REQUIRED 未满足)

set -eu

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# [2026-12-03 perf/B-2] sid 规范化原为 tr -cd + head -c 40 两次外部进程，且本文件出现 4 处。
# LC_ALL=C 下 glob 的 [!a-zA-Z0-9] 与 tr -cd 同口径，${s:0:40} 与 head -c 40 同为字节上限。
# 子 shell 隔离 locale，调用方及各判定分支的取值不变。
_norm_alnum40() {
  local LC_ALL=C
  local s="$1"
  s="${s//[!a-zA-Z0-9]/}"
  printf '%s' "${s:0:40}"
}

# [2026-12-03 perf/B-2] 同一次调用内 ⑤ 两轮 + scope-boundary 第三轮重复解析同一 sid /
# 哨兵 created_epoch / resolve-plan-dir 结果，D10'' 哈希更被计算 3 次。原实现每轮 fork
# 一个 bash resolve-plan-dir.sh（实测 17~28ms）。以下仅缓存纯读值；所有 echo/exit 位置、
# 文案与优先级保持原样，故 rc/stdout/stderr 判定语义不变。
_scope_sidkey=""
_scope_epoch_done=0
_scope_created_epoch=""
_scope_rp_done=0
_scope_rp=""
_scope_d10pp_dir=""
_scope_d10pp_ok=0

TOOL="${1:-}"
FILE_PATH="${2:-}"

# 无文件路径 → 允许（如某些工具调用不含路径）
if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# ─── ① 项目根解析（plans/ 祖先，≤6 级；根除 B2 的 4 级盲搜与跨项目泄漏）────
ROOT=""
_dir="$PWD"
for _ in 1 2 3 4 5 6; do
  if [ -d "$_dir/plans" ]; then
    ROOT="$_dir"
    break
  fi
  [ "$_dir" = "/" ] && break
  # [2026-12-03 perf/B-2] $PWD 恒为绝对路径；参数展开替代外部 dirname（最多 6 次 fork）。
  _dir="${_dir%/*}"
  [ -n "$_dir" ] || _dir="/"
done
# 无项目根 → 无拦截语义（无 plans/ 项目不产生哨兵）
[ -z "$ROOT" ] && exit 0

# ─── ② 前置：派生 MD 直接写保护（2026-11-27 Task 3 / controller D6）─────────
# What：4 个派生 MD（task_plan.md/findings.md/progress.md/verification.md）只能由
#   planctl render 落盘；无 render 令牌的直接 Write/Edit → BLOCK rc=1，
#   TASK_PLAN_ALLOW_RENDER=1（render 专用令牌）→ 放行。
# Why 位置（实测判例）：节② plans/ 祖先 exit 0 与节③ basename 豁免表都会提前放行
#   plans/<task-id>/ 下的派生 MD；保护段放在节③之前（:85 前）经探针实测仍 rc=0，
#   故 abs_path 计算 + 保护段必须整体置于节② walk-up 之前。
# 边界：仅收紧这 4 个 basename；其它 plans/ 路径继续走原节②/③放行语义，行为零变化。
# abs_path 由原节②整段前移（全脚本仅此一处赋值，realpath -m -- byte 语义不变），下游共用。
# [2026-09-27 task-v091 S17 C-1d] python3 abspath → realpath -m: 去除每次调用 fork python
# 解释器(Python 冷启动数十 ms vs realpath ~1ms, PreToolUse 热路径); 语义对拍一致
# (绝对/相对/../×2/尾斜杠/不存在路径共 10 组 byte 一致; realpath -m 同为不要求路径存在,
# `--` 防 - 开头路径被当选项, 对齐 python argv 语义; 两个已界定边界: ① 空串 python 回
# cwd / realpath rc1——不可达, :32 已在前拦截空 FILE_PATH; ② realpath 额外解析已存在
# symlink 组件为物理路径(如 slink→sub), 对本脚本下游(向上找 plans 名目录/文件名豁免/
# memory 前缀豁免, 本机 $HOME 为真实目录)无行为影响, 详见 S17 报告 risks)
abs_path="$(realpath -m -- "$FILE_PATH" 2>/dev/null || echo "$FILE_PATH")"
case "$abs_path" in
  */plans/*/task_plan.md|*/plans/*/findings.md|*/plans/*/progress.md|*/plans/*/verification.md)
    if [ "${TASK_PLAN_ALLOW_RENDER:-0}" != "1" ]; then
      echo "[scope] BLOCKED 派生 MD 禁止直接写入（只能经 planctl render）: $abs_path" >&2
      exit 1
    fi
    ;;
esac

# ─── ② plans/ 目录豁免（abs 化已在节②前置完成，其余原样保留）────────────────
# Walk up from abs_path to find plans/ ancestor
# [2026-12-03 perf/B-2] 原每级两次外部 dirname/basename；abs_path 经 realpath -m 恒为绝对路径，
# 用参数展开等价替代（/a → /a 的父 /，/ → 终止）；相对路径（realpath 异常兜底）仍走原命令。
case "$abs_path" in
  /*) _check_dir="${abs_path%/*}"; [ -n "$_check_dir" ] || _check_dir="/" ;;
  *)  _check_dir="$(dirname "$abs_path")" ;;
esac
while [ "$_check_dir" != "/" ] && [ -n "$_check_dir" ]; do
  case "$_check_dir" in
    /*) _cb="${_check_dir##*/}" ;;
    *)  _cb="$(basename "$_check_dir")" ;;
  esac
  if [ "$_cb" = "plans" ]; then
    # 写入 plans/ 目录 → 允许（创建计划本身）
    exit 0
  fi
  case "$_check_dir" in
    /*) _check_dir="${_check_dir%/*}"; [ -n "$_check_dir" ] || _check_dir="/" ;;
    *)  _check_dir="$(dirname "$_check_dir")" ;;
  esac
done

# ─── ③ 特殊豁免：init-session.sh 等计划初始化文件（原豁免表保留）────────────
# [task-v068 E1] 前缀豁免：memory 写入（$HOME/.zcode/cli/memories/）放行，修哨兵误拦 memory 系统
case "$abs_path" in
  "$HOME/.zcode/cli/memories/"*)
    exit 0 ;;
esac
# [2026-12-03 perf/B-2] 同上：绝对路径用参数展开，basename "/" 的边界也对齐。
case "$abs_path" in
  /*) _base="${abs_path##*/}"; [ -n "$_base" ] || _base="/" ;;
  *)  _base="$(basename "$abs_path")" ;;
esac
case "$_base" in
  task_plan.md|findings.md|progress.md|notepad-learnings.md|verification.md|knowledge-brief.md)
    exit 0 ;;
  init-session.sh|init-session.ps1|session-catchup.py|session-catchup.ts)
    exit 0 ;;
  check-complete.sh|check-complete.ps1|check-scope.sh|sync-todos.sh)
    exit 0 ;;
  plan-created.cjs|task-plan-init.cjs)
    exit 0 ;;
esac

# ─── ④ 轻量/机械操作放行判定（P1，2026-10-22 用户授权 task-videop1-protectfix-001）──
# Why（审计判例 F3 + videop1 机械合图停摆投诉 session_a40eae17265b5414c27e8c45d2c27b5c）：
#   原拦截链对「轻量档」零豁免（全文 grep 轻量/LIGHTWEIGHT/简单 零命中）→ 机械操作
#   （写 tmp/ spec 跑既有 tools/*.py，零生成零新语义）同样被「本会话计划哨兵未满足」拦截
#   → 机械小任务在指令→完成链路上无零停摆通道。两个放行口径（任一命中即放行）：
#   ① 会话级轻量标记：task-plan-init.cjs 检出轻量/机械词面（合图/compose/拼接/抽帧/下载…）时
#      写 <sidkey>.plan_lightweight 并跳过哨兵写入；该 hook 拿不到 prompt 时本口径不触发。
#   ② 路径级机械产物区：写入目标落在 gitignore 区（tmp/ output/ .cache/ 等）→ 属机械操作产物落盘，
#      不构成仓库受管文件变更 → 免「无计划」拦截。
# Why②必要（SessionStart 载荷实测无 prompt）：zcode-sessionstart.sh 读 stdin 后不再向 node 透传，
#   task-plan-init.cjs 的 promptText 恒空 → 口径①在现行 hook 链下不可达；若只有①则 P1 形同死文。
# 边界：两个口径均不放开「仓库受管文件」的写入拦截（非 tmp/output/.cache/gitignore 区的路径语义不变）。
_lightweight_marker_path() {
  [ -n "${TASK_PLANNER_SID:-}" ] || return 1
  # [2026-12-03 perf/B-2] ⑤ 已算过同一 sidkey 时直接复用；否则按原口径现算。
  local _k="${_scope_sidkey:-}"
  if [ -z "$_k" ]; then
    _k="$(_norm_alnum40 "$TASK_PLANNER_SID")"
    case "$_k" in
      sess*) _k="${_k#sess}" ;;
    esac
  fi
  [ -n "$_k" ] || return 1
  printf '%s' "$ROOT/plans/.plan_required_side/$_k.plan_lightweight"
}

# 机械产物区 ∨ gitignore 区 统一判定（④ 口径①/② 共用）。
# [task-kb-cr-lits-20261023 S3 L-7] 原代码在口径①与口径②各写一遍本判定（case 前缀匹配 + git check-ignore），
#   同构重复 → 易漂移；抽为本函数，两口径调用同一判定。形态参照 check-delegation.sh
#   is_mechanical_artifact_path，但 check-scope 侧含 gitignore 区，故判定 =「机械产物区 ∨ gitignore 区」。
#   判定顺序与原版逐字一致：先 case 前缀（项目根 tmp/ output/ .cache/ 三目录），再 git check-ignore，
#   两者同时命中仍返 0。纯判定（无 echo / 无副作用），文案子区标签由 _lightweight_release 选；行为零变化（纯重构）。
_is_artifact_or_gitignored_path() {
  local _fp="$1"
  case "$_fp" in
    "$ROOT/tmp/"*|"$ROOT/output/"*|"$ROOT/.cache/"*)
      return 0 ;;
  esac
  if git -C "$ROOT" check-ignore -q -- "$_fp" 2>/dev/null; then
    return 0
  fi
  return 1
}

# 文案子区标签选取（机械产物区 vs gitignore 区）：纯 case 前缀匹配，不调 git。
# Why 需独立函数（L-7 配套）：原文案按「哪个命中」区分两子区（case 先、gitignore 后）；判定抽函数后，
#   文案选取须复刻同一「case 优先」规则——否则同时命中两区的路径文案会从「机械产物区」漂移成
#   「gitignore 区」（违反行为零变化契约）。本函数只做 case 前缀（不判定/不 git），判定面全归
#   _is_artifact_or_gitignored_path，无逻辑漂移面。
_artifact_zone_label() {
  case "$1" in
    "$ROOT/tmp/"*|"$ROOT/output/"*|"$ROOT/.cache/"*) printf '%s' "机械产物区" ;;
    *) printf '%s' "gitignore 区" ;;
  esac
}

_lightweight_release() {
  local _fp="$1"
  local _lm _zone
  _lm="$(_lightweight_marker_path 2>/dev/null || true)"
  if [ -n "$_lm" ] && [ -f "$_lm" ]; then
    # 口径① 会话级轻量标记：**仅免除「无计划」门控，不放开仓库受管文件写入**。
    # Why（修 2026-10-22 task-kb-cr-fix-20261022 / CR blocker）：原实现对任意路径直接 return 0，
    #   与上方 ④ 边界声明（「两个口径均不放开仓库受管文件的写入拦截」）相反，也与 L0-E 档
    #   自身契约（条件①=零仓库受管文件变更）冲突——轻量会话写标记后可旁路受管源码写入。
    # How：口径① 复用口径② 的机械产物区 + gitignore 区判定，两口径同边界。
    # [task-kb-cr-lits-20261023 S3 L-7/L-8②] case + check-ignore 的重复判定抽至
    #   _is_artifact_or_gitignored_path，文案标签走 _artifact_zone_label（case 优先，行为同原版）；
    #   放行留痕 echo 改 >&2（消费面核查无 stdout 展示证据，对齐阻断反馈走 stderr 惯例）。
    if _is_artifact_or_gitignored_path "$_fp"; then
      _zone="$(_artifact_zone_label "$_fp")"
      echo "[PLAN-GUARD] ✅ 轻量档放行（会话级标记 $(basename "$_lm") + $_zone $_fp）" >&2
      return 0
    fi
    echo "[PLAN-GUARD] ⚠ 轻量档标记存在但目标非机械产物区（$_fp）→ 按仓库受管文件拦截" >&2
  fi
  # 口径② 路径级机械产物区 / gitignore 区放行（无需会话标记；legacy .plan-required 哨兵在位时经同入口放行，见 ⑥）
  if _is_artifact_or_gitignored_path "$_fp"; then
    _zone="$(_artifact_zone_label "$_fp")"
    echo "[PLAN-GUARD] ✅ $_zone放行（$_fp 不构成仓库受管文件变更）" >&2
    return 0
  fi
  return 1
}

# ─── ⑤ 会话 side 哨兵判定（TASK_PLANNER_SID 非空）────────────────────────────
_side_sentinel=""
if [ -n "${TASK_PLANNER_SID:-}" ]; then
  # sidkey 规范：剥非字母数字取前 40，再剥 sess 前缀（对齐 norm_sid / check-dispatch 侧）
  # [2026-12-03 perf/B-2] 原值只算一次并缓存，供本段两轮与 scope-boundary 复用。
  _scope_sidkey="$(_norm_alnum40 "$TASK_PLANNER_SID")"
  case "$_scope_sidkey" in
    sess*) _scope_sidkey="${_scope_sidkey#sess}" ;;
  esac
  _sidkey="$_scope_sidkey"
  [ -n "$_sidkey" ] && _side_sentinel="$ROOT/plans/.plan_required_side/$_sidkey.plan_required"
fi

if [ -n "$_side_sentinel" ] && [ -f "$_side_sentinel" ]; then
  # 读取 created_epoch:（D10 check-time 仲裁锚点；兼容秒/毫秒，取不到 → 视为存在即拦，保守）
  # [2026-12-03 perf/B-2] 原第二节重复读同一哨兵并重复 tr；这里读一次后缓存。
  if [ "$_scope_epoch_done" -eq 0 ]; then
    _created_epoch=""
    while IFS= read -r _line; do
      case "$_line" in
        created_epoch:*)
          _created_epoch="$(printf '%s' "${_line#created_epoch:}" | tr -d '[:space:]')"
          break ;;
      esac
    done < "$_side_sentinel"
    _scope_created_epoch="$_created_epoch"
    _scope_epoch_done=1
  else
    _created_epoch="$_scope_created_epoch"
  fi

  # D10'（2026-09-10 Code Review P0 修正）：仲裁仅锚定【本会话解析链命中的计划目录】
  # （resolve-plan-dir.sh：side→global→mtime），不再全计划目录扫描——原实现下活跃仓里
  # 任一他会话的新计划都会替本会话解锁哨兵（VC-2 保护回归）。解析未命中 → 存在即拦（保守）。
  if [ -n "$_created_epoch" ]; then
    # [2026-12-03 perf/B-2] _skill_dir 与脚本开头 SCRIPT_DIR 完全同源；resolve-plan-dir
    # 子进程结果缓存复用（第二节与 scope-boundary 原各再起一次，合计 3 次）。
    if [ "$_scope_rp_done" -eq 0 ]; then
      _rp="$(bash "$SCRIPT_DIR/resolve-plan-dir.sh" "$ROOT" "$_scope_sidkey" 2>/dev/null || true)"
      _scope_rp="$_rp"
      _scope_rp_done=1
    else
      _rp="$_scope_rp"
    fi
    if [ -n "$_rp" ] && [ -f "$_rp" ]; then
      # created_epoch 兼容毫秒（Date.now()）与秒：≥11 位截前 10 位（GNU date -d @ 只吃秒）
      _case_epoch="$_created_epoch"
      if [ "${#_created_epoch}" -ge 11 ]; then _case_epoch="${_created_epoch:0:10}"; fi
      _ref="/tmp/.plan-guard-ref.$$"
      if touch -d "@$_case_epoch" "$_ref" 2>/dev/null; then
        if [ "$_rp" -nt "$_ref" ]; then
          # 本会话解析命中的计划晚于哨兵创建 → 已满足放行（D10' 会话锚定仲裁）
          rm -f "$_ref"
          exit 0
        fi
        rm -f "$_ref"
      fi
    fi
  fi

  # D10''（[2026-09-15 task-v074 P8] attestation 仲裁，fail-closed）：
  # 动机：会话轮次重入时 SessionStart 会重写本会话哨兵（新 created_epoch），
  # D10' mtime 判定（计划 mtime > 哨兵 epoch）对恢复会话中已 attested 的计划误拦。
  # 新会话无 side 指针，不经过本分支——既有拦截语义不弱化；三条件任一缺失仍走拦截。
  #   ① 本会话 side 指针存在（.active_plan_side/$_sidkey.active_plan 或 sess$_sidkey.active_plan）
  #   ② 指针内容非空（= 计划目录名）且 $ROOT/plans/<目录名>/task_plan.md 存在
  #   ③ 同目录 .plan-attestation 的 plan_sha256 与 task_plan.md 实时 sha256sum 一致（大小写不敏感）
  _d10pp_plan_dir=""
  for _ap in "$ROOT/plans/.active_plan_side/$_sidkey.active_plan" "$ROOT/plans/.active_plan_side/sess$_sidkey.active_plan"; do
    if [ -f "$_ap" ]; then
      _ap_dir="$(tr -d '[:space:]' < "$_ap" 2>/dev/null || true)"
      if [ -n "$_ap_dir" ] && [ -f "$ROOT/plans/$_ap_dir/task_plan.md" ]; then
        _d10pp_plan_dir="$_ap_dir"
        break
      fi
    fi
  done
  # [2026-12-03 perf/B-2] 解析出的目录名与哈希判定缓存给下一节复用；原紧随其后的
  # _ap_hash2/_cur_hash2 复算段无任何副作用（只命中 `: # already handled`），整段删除。
  _scope_d10pp_dir="$_d10pp_plan_dir"
  if [ -n "$_d10pp_plan_dir" ] && [ -f "$ROOT/plans/$_d10pp_plan_dir/.plan-attestation" ]; then
    _ap_hash="$(sed -n 's/^plan_sha256=//p' "$ROOT/plans/$_d10pp_plan_dir/.plan-attestation" 2>/dev/null | head -1 | tr 'A-F' 'a-f')"
    _cur_hash="$(sha256sum "$ROOT/plans/$_d10pp_plan_dir/task_plan.md" 2>/dev/null | awk '{print $1}' | tr 'A-F' 'a-f')"
    if [ -n "$_ap_hash" ] && [ "$_ap_hash" = "$_cur_hash" ]; then
      # 三条件全满足：本会话 side 指针指向的 attested 计划未被篡改 → 放行（D10'' 仲裁）
      # [task-kb-cr-lits-20261023 S3 L-8②] 放行留痕 → >&2（消费面核查：zcode-pretooluse.sh 仅消费 rc，
      #   无 stdout 展示为放行原因文本的证据；对齐 zcode-pretooluse.sh 阻断反馈走 stderr 惯例）
      echo "[PLAN-GUARD] ✅ D10'' attestation 仲裁放行: $ROOT/plans/$_d10pp_plan_dir/.plan-attestation (plan_sha256 一致)" >&2
      _scope_d10pp_ok=1
      # [2026-11-27 worktree-required] 在已通过计划门的前提下，继续做 worktree REQUIRED 检查
      :
    else
      _d10pp_plan_dir=""
    fi
  fi
fi

# 重构：更清晰的 D10'' 放行后工作流
_d10pp_released="false"
if [ -n "${_side_sentinel:-}" ] && [ -f "${_side_sentinel:-}" ]; then
  # (keep existing epoch checks simplified? no, easier to recheck D10'')
  :
fi

# 重新实现 D10'' 放行逻辑（简洁版）
if [ -n "${_side_sentinel:-}" ] && [ -f "${_side_sentinel:-}" ]; then
  # D10'' check
  # [2026-12-03 perf/B-2] 上一节已用同一 sidkey 解析出目录并算过哈希；这里只复用结果，
  # 保留原 echo 位置与文案（attested 场景下原实现本就输出两行同样的留痕，逐字节不变）。
  _d10pp_plan_dir2="${_scope_d10pp_dir:-}"
  if [ "$_scope_d10pp_ok" -eq 1 ]; then
    echo "[PLAN-GUARD] ✅ D10'' attestation 仲裁放行: $ROOT/plans/$_d10pp_plan_dir2/.plan-attestation (plan_sha256 一致)" >&2
    _d10pp_released="true"
  fi

  if [ "$_d10pp_released" != "true" ]; then
    # do D10 epoch arbitration (original)
    # [2026-12-03 perf/B-2] 哨兵 created_epoch 与 resolve-plan-dir 结果均为上一节同参纯读值，
    # 直接复用缓存；原 sed 's/^sess//' 与本节 case 剥前缀等价，判定与留痕位置不变。
    if [ "$_scope_epoch_done" -eq 1 ]; then
      _created_epoch2="$_scope_created_epoch"
    else
      _created_epoch2=""
      while IFS= read -r _line; do
        case "$_line" in
          created_epoch:*) _created_epoch2="$(printf '%s' "${_line#created_epoch:}" | tr -d '[:space:]')"; break ;;
        esac
      done < "$_side_sentinel"
      _scope_created_epoch="$_created_epoch2"
      _scope_epoch_done=1
    fi
    if [ -n "$_created_epoch2" ]; then
      if [ "$_scope_rp_done" -eq 1 ]; then
        _rp2="$_scope_rp"
      else
        _rp2="$(bash "$SCRIPT_DIR/resolve-plan-dir.sh" "$ROOT" "$_scope_sidkey" 2>/dev/null || true)"
        _scope_rp="$_rp2"
        _scope_rp_done=1
      fi
      if [ -n "$_rp2" ] && [ -f "$_rp2" ]; then
        _case_epoch2="$_created_epoch2"
        if [ "${#_created_epoch2}" -ge 11 ]; then _case_epoch2="${_created_epoch2:0:10}"; fi
        _ref2="/tmp/.plan-guard-ref.$$"
        if touch -d "@$_case_epoch2" "$_ref2" 2>/dev/null; then
          if [ "$_rp2" -nt "$_ref2" ]; then
            rm -f "$_ref2"
            _d10pp_released="true"
          fi
          rm -f "$_ref2"
        fi
      fi
    fi
  fi

  if [ "$_d10pp_released" != "true" ]; then
    # [P1] lightweight release
    if _lightweight_release "$abs_path"; then
      exit 0
    fi
    echo "[PLAN-GUARD] 🚫 本会话计划哨兵未满足 (.plan_required_side active: $(basename "$_side_sentinel"))."
    echo "  Tool: $TOOL"
    echo "  File: $FILE_PATH"
    echo ""
    echo "  Steps to proceed:"
    echo "    1. 创建计划（plans/ 写入豁免）: mkdir -p <ROOT>/plans/task-{id}/ && 填写 task_plan.md"
    echo "       （task_plan.md 存在即 D10 仲裁放行，无需手动清哨兵）"
    echo "    2. 或清除本会话哨兵: node .../skills/task-planner/scripts/plan-created.cjs（调用即清）"
    echo "  Or call: Skill(\"task-planner\")"
    exit 1
  fi
  # _d10pp_released == true => continue to worktree check below
fi

# ─── ⑥ legacy 降级（无 sid 或 side 未命中）：仅查 <ROOT>/.plan-required 固定位置 ─
if [ -f "$ROOT/.plan-required" ]; then
  if _lightweight_release "$abs_path"; then
    exit 0
  fi
  echo "[PLAN-GUARD] 🚫 No valid plan exists (.plan-required sentinel active)."
  echo "  Tool: $TOOL"
  echo "  File: $FILE_PATH"
  echo ""
  echo "  Steps to proceed:"
  echo "    1. Create plan: mkdir -p plans/task-{id}/ && cd plans/task-{id}/"
  echo "       && bash ~/.zcode/skills/task-planner/scripts/init-session.sh"
  echo "    2. After plan creation: node ~/.zcode/skills/task-planner/scripts/plan-created.cjs"
  echo "  Or call: Skill(\"task-planner\")"
  exit 1
fi

# ─── [scope-boundary] 2026-11-27 task-boundary-advance-20261127 ────────────────
# What: 对“已通过计划门”的写入做范围边界比对（enabled && 不在 include 或命中 exclude → BLOCK）。
# Why: 无写路径比对门导致任务A无限拓展；scope_boundary 由 planctl scope-set/scope-extend 唯一写入口维护。
# 豁免: plans/ 目录与计划文件自身已在 ②/③ 提前 exit 0；既有放行分支优先级不变。
# 存量兼容: 无 scope_boundary 字段 → WARN 一行 + 放行。仅对本项目根内路径生效。
case "$abs_path" in
  "$ROOT"/*) ;;
  *) exit 0 ;;
esac
# [2026-11-27 回归修复] hermetic 夹具（如 selftest-rule23-conflict-scan 的 /tmp/r23-selftest-*）
# 也自带 plans/ 目录，会被误判成项目根；真实工作树隔离只存在于 git 仓，非 git 根直接放行。
if ! command -v git >/dev/null 2>&1 || ! git -C "$ROOT" rev-parse --show-toplevel >/dev/null 2>&1; then
  exit 0
fi

_scope_boundary_check() {
  local _fp="$1" _root="$2"
  local _sidkey="" _rp="" _plan_dir="" _state=""
  # [2026-12-03 perf/B-2] 第三轮同参解析：sidkey 与 resolve-plan-dir 结果命中缓存则不再 fork。
  _sidkey="${_scope_sidkey:-}"
  if [ -z "$_sidkey" ] && [ -n "${TASK_PLANNER_SID:-}" ]; then
    _sidkey="$(_norm_alnum40 "$TASK_PLANNER_SID")"
    case "$_sidkey" in sess*) _sidkey="${_sidkey#sess}" ;; esac
    _scope_sidkey="$_sidkey"
  fi
  if [ "$_scope_rp_done" -eq 1 ]; then
    _rp="$_scope_rp"
  else
    _rp="$(bash "$SCRIPT_DIR/resolve-plan-dir.sh" "$_root" "$_sidkey" 2>/dev/null || true)"
    _scope_rp="$_rp"
    _scope_rp_done=1
  fi
  if [ -z "$_rp" ]; then
    return 0
  fi
  _plan_dir="$(dirname "$_rp")"
  _state="$_plan_dir/plan-state.json"
  if [ ! -f "$_state" ]; then
    return 0
  fi
  python3 - "$_state" "$_fp" "$_root" <<'PY'
import json, os, sys, fnmatch
state_path, abs_path, root = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    doc = json.load(open(state_path, encoding='utf-8'))
except Exception:
    sys.exit(0)
sb = doc.get('scope_boundary')
if not isinstance(sb, dict):
    print('[scope-boundary] WARN 未声明范围边界，按存量计划放行')
    sys.exit(0)
if not bool(sb.get('enabled', False)):
    sys.exit(0)
include = sb.get('include') if isinstance(sb.get('include'), list) else []
exclude = sb.get('exclude') if isinstance(sb.get('exclude'), list) else []
task_id = str(doc.get('task_id') or os.path.basename(os.path.dirname(state_path)))

def norm(p):
    if not p:
        return ''
    p = os.path.abspath(p)
    return p

abs_n = norm(abs_path)
root_n = norm(root)

def rel(p):
    p = norm(p)
    try:
        return os.path.relpath(p, root_n).replace(os.sep, '/')
    except Exception:
        return p.replace(os.sep, '/')

abs_rel = rel(abs_n)

def match_one(pattern, path_abs, path_rel):
    pat = str(pattern or '').strip()
    if not pat:
        return False
    pat_norm = pat.replace(os.sep, '/')
    # absolute or relative pattern
    candidates = []
    if os.path.isabs(pat_norm):
        candidates.append(norm(pat_norm))
    else:
        candidates.append(norm(os.path.join(root_n, pat_norm)))
    # directory prefix semantics: ** suffix or trailing /
    for cand in candidates:
        cand_norm = cand.replace(os.sep, '/')
        if cand_norm.endswith('/**'):
            base = cand_norm[:-3].rstrip('/')
            if path_abs == base or path_abs.startswith(base + '/'):
                return True
        if cand_norm.endswith('/'):
            base = cand_norm.rstrip('/')
            if path_abs == base or path_abs.startswith(base + '/'):
                return True
        if path_abs == cand_norm or path_abs.startswith(cand_norm.rstrip('/') + '/'):
            return True
        # glob on absolute and rel
        if fnmatch.fnmatch(path_abs, cand_norm) or fnmatch.fnmatch(path_rel, pat_norm.lstrip('./')):
            return True
        if fnmatch.fnmatch(path_abs.replace(os.sep, '/'), cand_norm):
            return True
    # also try glob against rel path directly
    if fnmatch.fnmatch(path_rel, pat_norm.lstrip('./')):
        return True
    return False

in_include = any(match_one(p, abs_n, abs_rel) for p in include)
in_exclude = any(match_one(p, abs_n, abs_rel) for p in exclude)
if (not in_include) or in_exclude:
    inc_txt = ','.join(str(x) for x in include)
    print(f'[scope-boundary] BLOCKED 越界写入: {abs_path}（计划={task_id} include={inc_txt}；扩张通道: python3 planctl.py scope-extend --path {abs_path} --reason 用户批准理由（须用户批准+Decisions 登记））')
    sys.exit(1)
sys.exit(0)
PY
  return $?
}

_scope_boundary_check "$abs_path" "$ROOT" || exit 1

# ─── [worktree-gate] 2026-12-01 单一执行点（task-worktree-gate-hardening-20261201）──
# What: 委托 check-worktree-gate.sh 做工作树判定+阻断（路径分类优先，不再传 lines/delivery 自报值）。
# Why: 原实现 (a) 只按 --files/--lines 3 自报启发式判定；(b) 埋在 check-scope 早退链末端，
#      plans//basename 豁免与 D10' mtime 放行都会提前 exit 0，有计划的新会话天然绕过；
#      (c) 仓外路径直接放行，部署位/系统技能零门禁。
# 覆盖：ZCode 由 zcode-pretooluse.sh 先调 gate 并置 TASK_WORKTREE_GATE_DONE=1 → 此处跳过；
#      其它工具位（Claude/opencode 等直接调 check-scope.sh）由本段兜底。
# 边界：仓外路径不再放行——门内部按目标路径分类，部署位属 PROTECTED 必须阻断。
if [ "${TASK_WORKTREE_GATE_DONE:-0}" != "1" ] && [ -f "$SCRIPT_DIR/check-worktree-gate.sh" ]; then
  bash "$SCRIPT_DIR/check-worktree-gate.sh" --tool "${TOOL:-Write}" --file "$abs_path" \
    --cwd "$ROOT" --sid "${TASK_PLANNER_SID:-}" >/dev/null 2>&1
  _wt_rc=$?
  if [ "$_wt_rc" -eq 2 ]; then
    echo "[PLAN-GUARD] [worktree-required] 🚫 需要在 git worktree 中进行隔离开发后再写入受管文件。" >&2
    echo "  Tool: $TOOL" >&2
    echo "  File: $FILE_PATH" >&2
    echo "  判定: $(bash "$SCRIPT_DIR/check-worktree-required.sh" --paths "$abs_path" --lines 3 --cwd "$ROOT" 2>&1 || true)" >&2
    echo "" >&2
    echo "  请先创建/进入 worktree（契约真源：skills/task-planner/references/worktree-isolation.md §2/§4），" >&2
    echo "  例如: git worktree add <project-root>/tmp/worktrees/<task-id> -b wt/<task-id> master" >&2
    echo "  若用户已明文要求直接改：请用户在终端执行 allow-direct.sh on --confirm-user-requested（30 分钟令牌）。" >&2
    exit 1
  fi
  # SATISFIED / EXEMPT / 内部异常 → 放行（异常已由 gate 在 stderr 曝光）
fi

exit 0
