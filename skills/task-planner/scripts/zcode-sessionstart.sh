#!/usr/bin/env bash
# [2026-08-27] zcode-sessionstart.sh — ZCode SessionStart 适配器（task-planner 哨兵机制）
# 运行 task-plan-init.cjs 写入 .plan-required 哨兵；ZCode 对 hook stdout 做严格 JSON 校验，
# 纯文本输出会被判失败，故将脚本文本包装为 {"additionalContext": ...} 注入会话。
# 永远 exit 0（fail-open）：哨兵写入失败也不阻塞会话。
# [2026-09-10 task-planrequired-race] 读 stdin 提取 session_id 经 TASK_PLANNER_SID env 透传给 task-plan-init.cjs
# （原行为=不读 stdin、init 无条件写全局 <CWD>/.plan-required 致跨会话互写竞态 B1-B4；现改为会话私有 side 哨兵）。
# [2026-09-10 task-path-identity] 现象=L10 内嵌 node 绝对路径字面量,部署/迁移即坏;根因=硬编码 /home 拼写而非派生;修法=INIT_CJS 改 BASH_SOURCE 派生(对齐本文件 set-active-plan 调用既有范式),废除脚本内最后处路径字面量。
input="$(cat 2>/dev/null || true)"
# [2026-12-03 task-gate-systemic-fix B-2] What: 一次 jq 取 sid 后纯 bash 剥非字母数字取前 40；
# Why: 原 tr+head 两次 fork 在 SessionStart 热路径上属可省开销，结果与 canon 逐字节一致。
sid_raw="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)"
sid=""
for (( _si = 0; _si < ${#sid_raw}; _si++ )); do
  _sc="${sid_raw:_si:1}"
  case "$_sc" in
    [a-zA-Z0-9]) sid+="$_sc"; [ "${#sid}" -ge 40 ] && break ;;
  esac
done
# [2026-09-10 task-path-identity] 原=内嵌绝对路径(部署迁移即坏);改 BASH_SOURCE 派生(对齐本文件既有范式)
# [2026-12-03 B-2] 脚本根只解析一次；下文恢复库/哨兵 gc/恢复注入共用，避免重复 dirname+cd+pwd。
_SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INIT_CJS="$_SCRIPTS_DIR/task-plan-init.cjs"
out="$(TASK_PLANNER_SID="$sid" node "$INIT_CJS" 2>/dev/null)"
rc=$?

# [2026-11-24 task-session-regression-20261124] What: 压缩恢复后改注入磁盘在途计划的恢复包，跳过「新会话」开场白与 [task-resume]
# Why: 本 hook 每次上下文压缩后触发，但旧逻辑只注入 init cjs 文案 + INDEX.md 未完成任务，从不叫会话重读手头计划；
#       压缩后 SKILL.md 正文已不在上下文，「先读计划」文字规则失效（实证：某会话压缩后 6 分钟未读计划专档并误删既有设定事实）。
# 边界: 无在途计划 / 库缺失 / 执行失败 → 完全维持现状路径（cjs stdout + 既有 task-resume），逐字节不变；hook 仍 exit 0。
RECOVERY_LIB="$_SCRIPTS_DIR/lib/plan-recovery.sh"   # 仅用于 inflight 会话定位（在途判定），非核心数据获取
# [2026-11-25 task-planctl-recover] 压缩恢复的核心数据获取收口到 planctl 权威脚本：
#   下面两个变量=「压缩后注入哪些核心数据」的唯一定义处。升级数据面只改这里 + planctl.py 的 cmd_recover，
#   不再各自散落在 lib/plan-recovery.sh 的 jq 拼接里。RECOVER_FIELDS 显式传参给 planctl recover。
# [2026-11-25 task-compact-recover-inline] 恢复包=直接内联内容（任务核心状态取自权威源 plan-state.json
#   + 技能正文 SKILL.md 全文），不再只给路径叫模型自己 Read（用户裁决：要让模型直接知道）。
#   --max-lines 只限任务状态块，技能正文不受限。
PLANCTL_PY="$_SCRIPTS_DIR/planctl.py"
RECOVER_FIELDS="skill_contract,requirements,goal,phase,recent_actions,next_step,decisions,mustkeep,git_baseline"
# [2026-12-03 task-gate-systemic-fix B-2] What: 项目根向上扫描只做一次，恢复库/收尾兜底/stage2 探针共用。
# Why:  原实现同一段 ≤10 层扫描在恢复库与 carryover 段各跑一遍（每层一次 cd+pwd fork）。
#       判定口径不变：仍从 $PWD 向上按 -d plans/ 命中，最多 10 层。
scan_dir="$PWD"
scan_i=0
scan_root=""
while [ "$scan_i" -lt 10 ]; do
  if [ -d "$scan_dir/plans" ]; then scan_root="$scan_dir"; break; fi
  next_dir="$(cd "$scan_dir/.." 2>/dev/null && pwd)" || break
  [ "$next_dir" = "$scan_dir" ] && break
  scan_dir="$next_dir"
  scan_i=$((scan_i + 1))
done
recovery_plan=""
if [ -f "$RECOVERY_LIB" ] && [ -n "$scan_root" ]; then
  # [2026-12-03 B-2] O(1) 指针前置：plan-recovery.sh inflight 首判即 [ -f <sidkey>.active_plan ]，
  #   指针文件不存在时调用它必然 rc=1；先做同路径纯文件系统判定可省一次 bash 子脚本孵化。
  #   sidkey canon 与 inflight 完全一致：剥非字母数字取前 40、再剥开头 sess。
  _sidkey="$sid"
  case "$_sidkey" in sess*) _sidkey="${_sidkey#sess}" ;; esac
  _side_ptr="$scan_root/plans/.active_plan_side/${_sidkey}.active_plan"
  if [ -f "$_side_ptr" ]; then
    # inflight 只认本会话 side 指针：不看 mtime/TTL、不做「最近改动计划」兜底（避免别的会话的计划串进来）
    claim="$(bash "$RECOVERY_LIB" inflight "$scan_root" "$sid" 2>/dev/null)" || claim=""
    if [ -n "$claim" ]; then
      # 核心数据从 planctl 权威源读；python3 缺失/执行失败 → fail-open 维持现状路径
      # [2026-12-03 B-2] What: 两处只读恢复调用加 -S（跳过 site 初始化）。
      # Why:  实测 planctl.py 单次解释器启动 ~0.63s，其中 site 初始化 ~0.25s；
      #       recover/recover-skill 均纯标准库路径，改前后 stdout 逐字节相同（本地双次 sha256 对照）。
      # 边界: 仅本 hook 的只读恢复调用使用；写路径的 planctl 调用一律不碰，避免可选 jsonschema 环境差异。
      recovered="$(python3 -S "$PLANCTL_PY" recover --plan-dir "$claim" --fields "$RECOVER_FIELDS" --max-lines 150 2>/dev/null)" && recovery_plan="$claim" || recovery_plan=""
      if [ -n "$recovery_plan" ] && [ -n "$recovered" ]; then
        out="$recovered"
      else
        recovery_plan=""
      fi
    fi
  fi
fi

# [2026-12-01 task-git-version-control-20261201] 会话收尾兜底（Rule 90.8）：
# ZCode 无 Stop/SessionEnd 事件，关窗瞬间无法提交。等价实现=每次 SessionStart 检查「上一会话遗留的本任务脏改动」：
# 仅处理 ① .session-owner 存在且 mtime >6h（无活会话持有）② 计划未全 complete ③ 脏文件 1..30 个 的计划，
# 每个会话最多处理 1 个（硬上限，防 hook 超时），单次 commit 用 timeout 2 秒包裹；任何失败静默放行（fail-open）。
# 注释锚：Why=用户 2026-12-01 「每次乱七八糟的改完之后不提交，Git 管控我也没有办法恢复」。
# [2026-12-01 task-git-wip-branch-20261201] 两段化（用户「不方便进主分支，就进临时分支」）：
#   第一段（无条件）：只要工作树有脏改动，就把整树零侵入快照到 wip/carryover/<日期>-<会话前8位> 临时分支；
#     活会话在途也不跳过——快照不改 HEAD/index/工作树，可安全执行；失败静默留档（fail-open）。
#   第二段（保持既有）：仅 owner 已过期的计划才在主分支补真实提交，活会话继续跳过主分支提交。
_carryover_note=""        # 第二段：主分支补提交说明
_carryover_note_snap=""   # 第一段：wip 临时分支留档说明
if command -v git >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
  # [2026-12-03 B-2] 复用上文已算出的 scan_root（同一 ≤10 层 plans/ 口径），不再重复 fork cd/pwd。
  _co_root="$scan_root"
  # ── 第一段（无条件）：脏树 → wip 临时分支零侵入快照；timeout 3 秒 ──
  if [ -n "$_co_root" ] && [ -f "$_SCRIPTS_DIR/git-baseline.sh" ]; then
    # [2026-12-04 task-stopfix-20261204] What: 脏检查降重——`-uall`→目录级 untracked（untracked 目录折叠为单行，
    #       本仓 plans/tmp 大量 untracked 时省全量枚举），并包 timeout 3 防大仓慢盘拖满 10s hook 窗口。
    #       原行为=无界 `git status --porcelain -uall`（12-04 SessionStart hook 超时 20 次/日贡献项）。
    #       Why: 脏检查只用于"是否需要快照"的布尔判定，目录级计数足够；快照本体已有 timeout 3 护栏（:99）。
    _co_dirty_any="$(timeout 3 git -C "$_co_root" status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
    if [ "${_co_dirty_any:-0}" -ge 1 ] 2>/dev/null; then
      _co_branch="wip/carryover/$(date +%Y%m%d)-$(printf '%s' "$sid" | cut -c1-8)"
      _co_snap="$(timeout 3 bash "$_SCRIPTS_DIR/git-baseline.sh" branch-snapshot --all \
        --branch "$_co_branch" --label "session-start" --repo "$_co_root" 2>/dev/null)" || _co_snap=""
      case "$_co_snap" in
        *BRANCH*)
          _co_bline="$(printf '%s\n' "$_co_snap" | grep -m1 '\[git-snapshot\] BRANCH')"
          _co_bsha="$(printf '%s' "$_co_bline" | sed -n 's/.*sha=\([0-9a-f][0-9a-f]*\).*/\1/p')"
          _carryover_note_snap="[git-carryover] 已在临时分支留档：$_co_branch sha=${_co_bsha:-}" ;;
      esac
    fi
  fi
  # ── 第二段（保持既有）：owner 已过期的计划才在主分支补真实提交 ──
  if [ -n "$_co_root" ] && [ -f "$_SCRIPTS_DIR/plan-commit.sh" ]; then
    _co_done=0
    for _owner in "$_co_root"/plans/*/.session-owner; do
      [ "$_co_done" -eq 0 ] || break
      [ -f "$_owner" ] || continue
      _co_pd="$(dirname "$_owner")"; _co_name="$(basename "$_co_pd")"
      _co_sid_owner="$(head -c 200 "$_owner" 2>/dev/null)"
      case "$_co_sid_owner" in *"$sid"*) [ -n "$sid" ] && continue ;; esac
      _co_mt="$(stat -c %Y "$_owner" 2>/dev/null || printf '0')"
      _co_now="$(date +%s)"
      [ $(( _co_now - _co_mt )) -ge 21600 ] || continue
      [ -f "$_co_pd/plan-state.json" ] || continue
      jq -e '((.phases // []) | length) > 0 and (([.phases[].status] | all(. == "complete")) | not)' \
        "$_co_pd/plan-state.json" >/dev/null 2>&1 || continue
      _co_dirty="$(git -C "$_co_root" status --porcelain -uall -- "plans/$_co_name" 2>/dev/null | wc -l | tr -d ' ')"
      [ "${_co_dirty:-0}" -ge 1 ] 2>/dev/null && [ "${_co_dirty:-0}" -le 30 ] 2>/dev/null || continue
      _co_res="$(timeout 2 bash "$_SCRIPTS_DIR/plan-commit.sh" "$_co_pd" --label carryover --repo "$_co_root" 2>/dev/null)" || _co_res=""
      case "$_co_res" in
        *"[git-commit] COMMIT"*)
          _co_line="$(printf '%s\n' "$_co_res" | grep -m1 '\[git-commit\] COMMIT')"
          _carryover_note="[git-carryover] 上一会话遗留已自动补提交：$_co_name — ${_co_line}"
          _co_done=1 ;;
      esac
    done
  fi
fi

if [ -z "$recovery_plan" ]; then
# ↓↓↓ 现状 task-resume 段整体保留（仅包入跳过分支；未命中恢复包时行为逐字节不变）
# [2026-08-28] 未完成任务恢复提醒:读 CWD/plans/INDEX.md 待处理区,有欠账则追加 [task-resume] 段
# (每会话仅此一次;仅提示,未经用户确认不得自动拉起执行——防新会话意图被旧任务劫持)
# [2026-10-14 task-v172 CA-5] 陈旧任务折叠:in_progress 任务全部 >7 天未更新时,折叠为单行噪音抑制
# (根因:7 个 stale in_progress 制造噪音,每会话注入 top-3 陈旧任务无实际推进价值)
idx="$PWD/plans/INDEX.md"
if [ -f "$idx" ]; then
  # [CA-5] 提取待处理区所有未完成任务行(不限 top-3,用于新鲜度判定)
  pending_all="$(sed -n '/^## 待处理/,/^## 已完成/p' "$idx" | grep -E '^- \*\*')"
  if [ -n "$pending_all" ]; then
    n="$(printf '%s\n' "$pending_all" | grep -c '^- \*\*')"
    # [CA-5] 检查是否有任意 in_progress 任务在 7 天内有更新
    # 日期源=INDEX.md 表格区(非 list 区)；用整行正则找日期(不依赖列号——scope_files
    # 列含逗号内容导致 awk -F'|' 字段位移不可靠，2026-10-14 实弹验证);
    # 对表格区所有含 in_progress 状态的行取其日期,全部 >7 天=stale 折叠
    has_fresh="$(awk -v now="$(date +%s)" '
      # 表格数据行:以 | 开头,且第 2 个管道字段为 in_progress 或 pending
      /^\|/ && $0 ~ /in_progress|pending/ {
        # 取该行最后一个 YYYY-MM-DD(=「最后更新」列,近行尾)
        if (match($0, /[0-9]{4}-[0-9]{2}-[0-9]{2}/)) {
          # 逐段找所有日期,取最后一个
          s = $0
          while (match(s, /[0-9]{4}-[0-9]{2}-[0-9]{2}/)) {
            date_str = substr(s, RSTART, RLENGTH)
            s = substr(s, RSTART + RLENGTH)
          }
          cmd = "date -d \"" date_str "\" +%s 2>/dev/null"
          if ((cmd | getline epoch) > 0) {
            close(cmd)
            days = int((now - epoch) / 86400)
            if (days <= 7) { found = 1; exit }
          }
          close(cmd)
        }
      }
      END { print (found ? "fresh" : "stale") }
    ' "$idx" 2>/dev/null)"
    # 容错:若 INDEX.md 无表格区或 awk 取不到值,回退 fresh(保持既有注入行为)
    [ -z "$has_fresh" ] && has_fresh="fresh"
    if [ "$has_fresh" = "stale" ]; then
      # [CA-5] 全部 >7 天未更新,折叠为单行(噪音抑制)
      out="${out}
[task-resume] 📋 ${n} 项历史任务(未更新>7 天),按需 plan-resume。"
    else
      # 有新鲜任务,保持 top-3 注入(既有行为)
      pending="$(printf '%s\n' "$pending_all" | head -3)"
      out="${out}
[task-resume] 📋 检测到 ${n} 个未完成任务(plans/INDEX.md 待处理区):
${pending}
如需继续某项：调用 Skill('plan-resume')；开场默认继续本会话当前指令，不默认等待用户确认。"
    fi
    fi
  fi
  # [2026-11-24 task-compact-skill-always] 技能契约无条件续命：无在途计划也必须注入 SKILL.md 全文。
  # What: 调 planctl recover-skill 把技能正文直接内联到注入包（不给路径叫模型自己 Read）。
  # Why: 压缩会把整个技能体系冲掉；原逻辑把技能正文绑在 inflight 条件上，无 side 指针（首次/测试会话）
  #       或空壳计划（指针存在但无 task_plan.md）时技能正文完全不注入，实证测试会话压缩后只剩开场白。
  # 边界: python3 缺失/执行失败 → fail-open（保留现状开场白，不阻塞会话）；有在途计划时 cmd_recover
  #       已内联技能正文且跳过本分支，不会重复注入。
  skill_pkg="$(python3 -S "$PLANCTL_PY" recover-skill 2>/dev/null)" || skill_pkg=""   # [2026-12-03 B-2] 同上 -S，输出逐字节一致
  if [ -n "$skill_pkg" ]; then
    out="${out}
${skill_pkg}"
  fi
fi
# ↑↑↑ 现状 task-resume 段结束（在途计划命中时整段跳过，避免向做到一半的会话兜售无关任务）

# [2026-09-10 active-plan-race] 顺带清扫过期会话指针(.active_plan_side/ mtime>24h,会话残留)
# fail-open: 失败静默,不阻塞会话启动
# [2026-09-10 task-planrequired-race] gc stdout 原混入 hook stdout 破坏「单行 JSON」契约(ZCode 严格校验,既有缺陷)→ 1>/dev/null 抑出,stderr 保留
# [2026-12-03 B-2] 无本地 plans/ 时 gc 对 $PWD/plans 下的三类文件必然空操作，省一次子脚本孵化
if [ -d "$PWD/plans" ]; then
  bash "$_SCRIPTS_DIR/set-active-plan.sh" gc 1>/dev/null 2>/dev/null || true
fi

# [2026-11-27 task-boundary-advance-20261127 Rule 119] stage2-pending 只读探针
# [stage-advance] marker: SessionStart probe — 只读注入, 不建计划/不切分支/不改状态
# What: 扫描 plans 根 .tags-index.json 的 followup-of:* 未消费 tag（tag 在且对应 plans/<rc-id>/plan-state.json 不存在）
#       → 注入 [stage2-pending] 提示块。多候选全列；损坏/异常→静默；无 pending→完全静默。
# Why:  Comet resume-probe 蒸馏——只读探针纪律：不建计划/不跨分支/只输出文本，歧义不猜。
# [2026-12-03 B-2] O(1) 索引前置：探针内的首个判据即 plans/.tags-index.json 存在；
#   缺失时 Python 必然空输出，前置 [ -f ] 可省一次完整解释器启动（实测 ~90ms/次）。
_stage2_probe_out=""
if [ -n "$scan_root" ] && [ -f "$scan_root/plans/.tags-index.json" ]; then
_stage2_probe_out="$(
  python3 - "$PWD" <<'PYPROBE' 2>/dev/null || true
import json, os, sys
cwd = sys.argv[1]
scan_dir = cwd
scan_root = ''
for _ in range(10):
    if os.path.isdir(os.path.join(scan_dir, 'plans')):
        scan_root = scan_dir
        break
    parent = os.path.dirname(scan_dir)
    if parent == scan_dir:
        break
    scan_dir = parent
if not scan_root:
    raise SystemExit(0)
plans_root = os.path.join(scan_root, 'plans')
idx_path = os.path.join(plans_root, '.tags-index.json')
if not os.path.isfile(idx_path):
    raise SystemExit(0)
try:
    with open(idx_path, 'r', encoding='utf-8') as f:
        idx = json.load(f)
except Exception:
    raise SystemExit(0)
if not isinstance(idx, dict):
    raise SystemExit(0)
pending = []
for tag, refs in idx.items():
    if not isinstance(tag, str) or not tag.startswith('followup-of:'):
        continue
    task_id = tag[len('followup-of:'):].strip()
    if not task_id:
        continue
    rc_id = task_id + '-rc'
    rc_state = os.path.join(plans_root, rc_id, 'plan-state.json')
    if os.path.isfile(rc_state):
        continue
    pending.append((task_id, rc_id))
if not pending:
    raise SystemExit(0)
lines = ['[stage2-pending] 检测到未消费的两段式 followup（只读探针，不自动建计划/不切分支）:']
for task_id, rc_id in sorted(set(pending)):
    lines.append(f'- task={task_id} rc_plan={rc_id}')
    lines.append(f'  action: git -C "{scan_root}" worktree add "{scan_root}/tmp/worktrees/{rc_id}" -b "wt/{rc_id}" master && bash "{scan_root}/skills/task-planner/scripts/init-session.sh" "{scan_root}/plans/{rc_id}"')
print('\n'.join(lines))
PYPROBE
)"
fi
if [ -n "$_stage2_probe_out" ]; then
  out="${out}
${_stage2_probe_out}"
fi

if [ -n "${_carryover_note_snap:-}" ] || [ -n "${_carryover_note:-}" ]; then
  [ -n "${_carryover_note_snap:-}" ] && out="${out}
${_carryover_note_snap}"
  [ -n "${_carryover_note:-}" ] && out="${out}
${_carryover_note}"
fi

if [ "$rc" -eq 0 ] && [ -n "$out" ]; then
  printf '{"additionalContext": %s}\n' "$(printf '%s' "$out" | jq -Rs .)"
fi
exit 0
