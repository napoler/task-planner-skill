#!/usr/bin/env bash
# [2026-08-27] zcode-pretooluse.sh — ZCode PreToolUse 适配器(task-planner)
# [2026-09-10 task-planrequired-race] 哨兵检查透传会话 sid: TASK_PLANNER_SID 传给 check-scope.sh(哨兵会话私有化, 见 check-scope.sh 头部说明)
# 职责:
#   1. 哨兵期:检查 Write/Edit 是否在 plans/ 外(原有功能)
#   2. 运行时并发检测(Rule 23):写入文件是否命中其他 in_progress plan 的 scope
#   3. [2026-09-07 task-v055] 委派门控(Rule 25 执行期):Write/Edit/ApplyPatch 主进程白名单外文件
#      → check-delegation.sh pretool 判定(enforce=exit2 阻断 / warn=注入警告)
# 约束:fail-open —— 任何异常 exit 0 不阻塞指令
input="$(cat)"
tool="$(printf '%s' "$input" | jq -r '.tool_name // .toolName // empty' 2>/dev/null)"
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.filePath // .tool_input.path // empty' 2>/dev/null)"
# [2026-12-01 task-worktree-gate-hardening-20261201] Bash 写操作通道解析所需字段
# What: 取 tool_input.command 与 hook 上报的 cwd。
# Why: 判例 sess_c451b1bb——Write/Edit 被拦后改用 shell 落盘，原适配器只取 file_path，
#      Bash 完全无门。命令交由 check-worktree-gate.sh 解析写入目标。
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)"
hook_cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)"
hook_cwd="${hook_cwd:-$PWD}"
SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 原有哨兵检查
# [2026-09-10 task-planrequired-race] 透传会话 sid（哨兵会话私有化，见 check-scope.sh）
sid_scope="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null | tr -cd 'a-zA-Z0-9' | head -c 40)"

# [2026-12-01 task-worktree-gate-hardening-20261201] 工作树隔离强制门（独立执行点）
# What: Write/Edit/ApplyPatch/MultiEdit 与 Bash 均先过 check-worktree-gate.sh；rc=2 阻断。
# Why: 该门不进 check-scope.sh 的早退链（plans/、basename 豁免、D10' mtime 均会提前 exit 0），
#      否则「有计划的会话」天然绕过；Bash 通道更是原先零覆盖。
#      通过后置 TASK_WORKTREE_GATE_DONE=1，让 check-scope 内同类检查跳过，避免重复判定。
if [ -f "$SKILL_ROOT/check-worktree-gate.sh" ]; then
  case "$tool" in
    Write|Edit|ApplyPatch|MultiEdit)
      TASK_WORKTREE_GATE_DONE=1 bash "$SKILL_ROOT/check-worktree-gate.sh" --tool "$tool" --file "$file" --cwd "$hook_cwd" --sid "$sid_scope"
      [ $? -eq 2 ] && exit 2
      export TASK_WORKTREE_GATE_DONE=1
      ;;
    Bash)
      if [ -n "$cmd" ]; then
        TASK_WORKTREE_GATE_DONE=1 bash "$SKILL_ROOT/check-worktree-gate.sh" --tool Bash --command "$cmd" --file "$file" --cwd "$hook_cwd" --sid "$sid_scope"
        [ $? -eq 2 ] && exit 2
      fi
      export TASK_WORKTREE_GATE_DONE=1
      ;;
  esac
fi

TASK_PLANNER_SID="$sid_scope" bash "$SKILL_ROOT/check-scope.sh" "$tool" "$file"
rc=$?
if [ "$rc" -eq 1 ]; then
  echo 'task-planner: 检测到 .plan-required 哨兵——本会话尚无有效计划，禁止写入 plans/ 之外路径。轻量/单文件小改（L0-T 纯文本档，≤2 文件 ∧ ≤15min）：写一个 ≤12 行极简 task_plan.md stub（mkdir -p plans/task-{id}/ 后填 Goal/一行 VC/一行 scope，含 `plan_tier: mini`，见 templates/variant/l0-lite-type.md）即解除本写入门并放行受管文件 ≤30 行（check-scope D10 mtime + check-delegation ④b mini 双门，零新脚本零 attest）；中/重任务请调用 Skill("task-planner") 建全量计划。' >&2
  exit 2
fi

# [2026-09-07 task-v055] 委派门控(Rule 25 执行期拦截)
# 仅 Write/Edit/ApplyPatch 触发;其他工具直接 return 0
# Edit 的 new_string 行数:从 stdin JSON 截前 4KB(M-4)后 wc -l;字段缺失传 "-"
case "$tool" in
  Write|Edit|ApplyPatch)
    # [2026-12-01 task-temp-hygiene-memory-boundary-20261201] Rule 100.7 临时文件写入告警（非阻断，fail-open）
    # What: Write/Edit/ApplyPatch 目标 basename 命中临时后缀且不在 <project-root>/tmp/ 下 → additionalContext 告警。
    # Why:  用户 2026-12-01 显式要求“临时文件全部丢入临时目录执行”；PreToolUse 提前提醒减少污染。
    #       tmp 判定必须是绝对路径且以 <repo-root>/tmp/ 为前缀，废弃 */tmp/* 宽匹配（避免误把非项目 tmp 认作豁免）。
    if [ -n "$file" ]; then
      _th_warn_temp_hygiene() {
        local _f="$1"
        local _base _norm _sid _flag _cwd _root _msg _tmp_prefix
        _base="$(basename -- "$_f" 2>/dev/null || printf '')"
        case "$_base" in
          *.tmp|*.tmp.*|*~|*.swp|*.swo|.DS_Store|.#*|._*) ;;
          *) return 0 ;;
        esac
        _norm="$(realpath -m -- "$_f" 2>/dev/null || printf '%s' "$_f")"
        case "$_norm" in /*) ;; *) return 0 ;; esac
        _sid="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null | tr -cd 'a-zA-Z0-9' | head -c 40)"
        _sid="${_sid:-default}"
        _flag="/tmp/task-planner-temphygiene-${_sid}.warned"
        [ -f "$_flag" ] && return 0
        _cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null || printf '')"
        _cwd="${_cwd:-$PWD}"
        _root="$(git -C "$_cwd" rev-parse --show-toplevel 2>/dev/null || printf '')"
        [ -n "$_root" ] || _root="$_cwd"
        _tmp_prefix="${_root%/}/tmp/"
        case "$_norm" in
          "$_tmp_prefix"*) return 0 ;;
        esac
        printf '1\n' > "$_flag" 2>/dev/null || true
        _msg="[temp-hygiene] 临时文件应写入 ${_root}/tmp/：${_norm}（Rule 100.7）"
        printf '{"additionalContext":%s}\n' "$(printf '%s' "$_msg" | jq -Rs . 2>/dev/null || printf '"[temp-hygiene] 临时文件应写入项目 tmp/（Rule 100.7）"')"
      }
      _th_warn_temp_hygiene "$file" || true
    fi
    # [2026-11-16 task-mdedit-trigger-20261116] md-edit-ops advisory (What: Write/Edit 修改 .md 时按结构化/批量信号输出 md-edit-ops 提醒; Why: 封堵普通会话随手编辑 .md 不触发 md-edit-ops 的缺口，Rule 106.6 协同；fail-open 仅提醒不阻断)
    if [ "$tool" = "Write" ] || [ "$tool" = "Edit" ]; then
      case "$file" in
        *.md)
          case "$file" in
            */plans/*|plans/*) : ;;
            *)
              # [2026-11-16 task-mdedit-repeatfix-20261116] 同文件重复编辑计数 (What: 会话内同一 .md 第 2 次起编辑触发漂移提醒; Why: 真实故障模式=逐处单行小改使行号/锚点漂移——前次改动移位后续目标位置致改错(用户判例), 单次体量判据漏掉该序列风险; Write 重置=新基线; jq 失败 fail-open 默认第 1 次不提醒)
              _md_seq=1
              _md_sid="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null || printf '')"
              _md_cdir="/tmp/task-planner-mdedit-count-${_md_sid:-nosid}"
              _md_ckey="$(printf '%s' "$file" | md5sum 2>/dev/null | cut -c1-12)"
              _md_cfile="$_md_cdir/${_md_ckey:-x}.count"
              mkdir -p "$_md_cdir" 2>/dev/null
              if [ "$tool" = "Write" ]; then
                echo 1 > "$_md_cfile" 2>/dev/null
              else
                _md_seq=$(( $(cat "$_md_cfile" 2>/dev/null || echo 0) + 1 ))
                echo "$_md_seq" > "$_md_cfile" 2>/dev/null
              fi
              _md_hit=0
              if [ "$tool" = "Edit" ]; then
                _os="$(printf '%s' "$input" | jq -r '.tool_input.old_string // ""' 2>/dev/null || printf '')"
                _ns="$(printf '%s' "$input" | jq -r '.tool_input.new_string // ""' 2>/dev/null || printf '')"
                if [[ "$_os" == *$'\n'* || "$_ns" == *$'\n'* ]]; then
                  _md_hit=1
                elif [ $(( ${#_os} + ${#_ns} )) -ge 200 ] 2>/dev/null; then
                  _md_hit=1
                fi
              elif [ "$tool" = "Write" ]; then
                _ct="$(printf '%s' "$input" | jq -r '.tool_input.content // ""' 2>/dev/null || printf '')"
                if [ "${#_ct}" -ge 600 ] 2>/dev/null; then
                  _md_hit=1
                fi
              fi
              if [ "$_md_hit" -eq 0 ] && [ "${_md_seq:-1}" -ge 2 ] 2>/dev/null; then
                _md_hit=2
              fi
              if [ "$_md_hit" -eq 1 ] 2>/dev/null; then
                printf '%s\n' "[md-edit-ops] 提醒: 批量/结构化 markdown 修改优先走 md-edit-ops 指令单（<技能位>/md-edit-ops/scripts/md-edit-ops.ts --order <单>.json；写前预校验/原子/回滚/apply-report；Rule 106.6）；单行小改可直接 Edit"
              elif [ "$_md_hit" -eq 2 ] 2>/dev/null; then
                printf '%s\n' "[md-edit-ops] 提醒: 这是本会话对该文件的第 $_md_seq 次编辑——多次连续小改会使行号/锚点漂移（前次改动会移位后续目标位置），建议把多处修改合并为一次 md-edit-ops 指令单提交，或先 Read 最新内容再编辑（Rule 106.6）"
              fi
              ;;
          esac
          ;;
      esac
    fi
    sid="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null | tr -cd 'a-zA-Z0-9' | head -c 40)"
    sid="${sid:-default}"
    lines_arg="-"
    if [ "$tool" = "Edit" ]; then
      # 截前 4KB 后 wc -l(防 mega-string 撑爆)
      ns="$(printf '%s' "$input" | jq -r '.tool_input.new_string // empty' 2>/dev/null | head -c 4096)"
      if [ -n "$ns" ]; then
        lines_arg="$(printf '%s\n' "$ns" | wc -l | tr -d ' ')"
      fi
    fi
    bash "$SKILL_ROOT/check-delegation.sh" pretool "$file" "$sid" "$lines_arg"
    rc=$?
    if [ "$rc" -eq 2 ]; then
      # [2026-09-07 task-v055-fix-review] M-3/M-4:
      #  - 阻断反馈走 stderr + exit 2(Claude hook 规范;与 check-scope 路径一致)
      #  - 文案不打印可执行 bypass 命令原文(防模型自助绕过;指向技能目录下脚本名让用户在终端确认后运行)
      msg="[delegation-block] 🚫 主进程直做拦截 — file=${file}
按 SKILL.md 路由表派子代理执行(Write/Edit/ApplyPatch 业务代码默认派 code-assistant/executor);
若属误拦,确认文件路径是否应纳入 plans/ 白名单(.md/.json,见 check-delegation.sh);
若用户明文要求主进程亲为,请**用户**在主对话确认后运行技能目录下 allow-direct.sh(路径见 scripts/):
  提示语:on 子命令需要 --confirm-user-requested 参数;同时会校验当前 sid 是否已 bypass 过(同 sid 仅一次;若需同 plan-dir 二次 bypass,加 --force)
(30 分钟窗口;会被 ledger 记录并在终验展示)"
      printf '%s\n' "$msg" >&2
      exit 2
    fi
    # [2026-09-17 task-v079] Rule 36 技能修改保守化门(36.7①): 技能文件写入授权检查(主进程+子代理一致生效,
    # 补 check-delegation 对子代理 sid≠owner exit 0 放行的空档); rc=2 透传阻断(镜像上方既有惯例)
    bash "$SKILL_ROOT/check-skill-modify.sh" pretool "$file" "$sid"
    rc=$?
    [ "$rc" -eq 2 ] && exit 2
    # rc=0 时 check-skill-modify 自身可能已输出 warn JSON(注入);不重复
    ;;
  Agent)
    # [2026-09-09 task-v057] 派发契约守卫(Rule 22.4c):检查 Agent() prompt 含计划三文件绝对路径 + 8 字段返回 key + 检查点路径
    # fail-open:mktemp/jq 失败一律 exit 0;阻断反馈由 check-dispatch.sh 走 stderr,此处只透传 exit 2
    # [2026-09-10 task-planrequired-race] B5 根因注记：Agent 工具 hook 输入的 session_id 实测解析
    # 常落不到主会话 side 指针（子代理 sid/命名空间分裂），回退全局指针被并发会话翻转 → 误拦合规
    # 派发（当日实锤 4 次）。守卫侧修复见 check-dispatch.sh（prompt 自声明计划目录优先 + warn 降级）。
    sid="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null | tr -cd 'a-zA-Z0-9' | head -c 40)"
    sid="${sid:-default}"

    # [2026-11-24 task-perf-default-mini 包3] What: 在 check-dispatch 之前加两层客观刹车——
    #   ① 审计 cap：活跃计划累计 ≥2 轮 REJECTED 且无 APPROVED 且未登记 [audit-converge] → 拦派发；
    #   ② Rule 96.7：会话级派发计数 >40 且未登记 [dispatch-checkpoint] → 拦派发。
    # Why: 判例 5 轮审计全无 issues 字段 → NO_PROGRESS_STREAK_3 永不命中，审计循环体内无任何
    #   脚本被调用，止损只挂默认 warn 的 attest；用户裁决按客观规则（轮数）刹车。原行为=Agent
    #   分支直接进 check-dispatch，无轮数/次数门。两层均 fail-open：解析/读文件/jq 失败一律跳过，
    #   decision-arbiter 终裁与 [audit-converge] 收口登记是唯一合法出口；不触碰既有判定语义。
    _agent_count_file="/tmp/task-planner-agent-count-${sid}"
    _agent_count="$(cat "$_agent_count_file" 2>/dev/null || printf '')"
    case "$_agent_count" in
      ''|*[!0-9]*) _agent_count=1 ;;
      *) _agent_count=$((_agent_count + 1)) ;;
    esac
    printf '%s\n' "$_agent_count" > "$_agent_count_file" 2>/dev/null || :

    # 活跃计划解析：复用 check-dispatch 同款 resolve-plan-dir.sh "$CWD" "$sid"；无 plan → 跳过 cap
    _cap_plan_dir=""
    if [ -f "$SKILL_ROOT/resolve-plan-dir.sh" ]; then
      _cap_cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null || printf '')"
      _cap_cwd="${_cap_cwd:-$PWD}"
      _cap_plan_file="$(bash "$SKILL_ROOT/resolve-plan-dir.sh" "$_cap_cwd" "$sid" 2>/dev/null | head -n 1 || printf '')"
      _cap_plan_dir="${_cap_plan_file%/task_plan.md}"
      [ -n "$_cap_plan_file" ] && [ -f "$_cap_plan_dir/plan-state.json" ] || _cap_plan_dir=""
    fi

    # checkpoint 登记 → 计数重置放行（What: 防计数跨阶段累积误伤；Why: Rule 96.7 以登记换额度）
    _dispatch_checkpoint=0
    if [ -n "$_cap_plan_dir" ] && grep -q '\[dispatch-checkpoint\]' "$_cap_plan_dir/progress.md" 2>/dev/null; then
      _dispatch_checkpoint=1
      _agent_count=1
      printf '1\n' > "$_agent_count_file" 2>/dev/null || :
    fi

    # 审计 cap：只看 REJECTED 计数与 APPROVED 存在性（与 planctl.audit_cap 同口径）
    if [ -n "$_cap_plan_dir" ]; then
      _cap_state="$_cap_plan_dir/plan-state.json"
      _cap_rejected="$(jq -r '[.audits[]? | select(.verdict == "REJECTED")] | length' "$_cap_state" 2>/dev/null || printf '')"
      _cap_approved="$(jq -r 'any(.audits[]?; .verdict == "APPROVED")' "$_cap_state" 2>/dev/null || printf '')"
      case "$_cap_rejected" in ''|*[!0-9]*) _cap_rejected=0 ;; esac
      _cap_converged="$(grep -l '\[audit-converge\]' "$_cap_plan_dir/task_plan.md" "$_cap_plan_dir/progress.md" 2>/dev/null || printf '')"
      if [ "$_cap_rejected" -ge 2 ] && [ "$_cap_approved" != "true" ] && [ -z "$_cap_converged" ]; then
        _cap_subagent="$(printf '%s' "$input" | jq -r '.tool_input.subagent_type // empty' 2>/dev/null || printf '')"
        if [ "$_cap_subagent" != "decision-arbiter" ]; then
          printf '%s\n' '[audit-cap] ⛔ 本计划审计已累计 2 轮 REJECTED（AUDIT_CAP_2）：禁止再派任何第 3 轮审计体（换 critic key/换审计体名不构成合法理由）。唯一出口：派一次 decision-arbiter 终裁，按裁决由主进程收口并在计划登记 [audit-converge] 行 + 遗留风险清单。' >&2
          exit 2
        fi
      fi
    fi

    # Rule 96.7 次数门 + 时间提醒（时间维度只提醒不阻断，stdout 注入上下文）
    if [ "$_agent_count" -gt 40 ] && [ "$_dispatch_checkpoint" -eq 0 ]; then
      printf '%s\n' '[96.7] 会话累计派发已超 40 次且未登记 [dispatch-checkpoint]：请先在 <plan>/progress.md 登记 checkpoint（Rule 96.7）后再派发' >&2
      exit 2
    fi
    _cap_birth="$(stat -c %W "$_agent_count_file" 2>/dev/null || printf '')"
    _cap_mtime="$(stat -c %Y "$_agent_count_file" 2>/dev/null || printf '')"
    case "$_cap_birth" in ''|*[!0-9]*) _cap_birth=0 ;; esac
    case "$_cap_mtime" in ''|*[!0-9]*) _cap_mtime=0 ;; esac
    if [ "$_cap_birth" -gt 0 ] && [ "$_cap_mtime" -gt "$_cap_birth" ] && [ $(( _cap_mtime - _cap_birth )) -gt 3600 ]; then
      printf '%s\n' '[96.7] 累计派发已超 60 分钟——建议按 96.7 登记 checkpoint'
    fi

    pf="$(mktemp "${TMPDIR:-/tmp}/task-planner-dispatch-XXXXXX" 2>/dev/null)" || exit 0
    printf '%s' "$input" | jq -r '.tool_input.prompt // empty' > "$pf" 2>/dev/null || { rm -f "$pf"; exit 0; }
    # [2026-09-10 active-plan-race] 传会话 sid 给 check-dispatch → 其 resolve 走 .active_plan_side/<sid>.active_plan,
    # 并行会话的派发守卫各查各的计划,不再被并发覆写的全局层误拦
    # [2026-10-10 task-v164] 原措辞"并发翻转全局指针误拦"叙事退役:plans/.active_plan 现为工作树内
    #   瞬态 fallback(路径随 $PWD 本地化;git rm --cached + .gitignore 同族瞬态,非入库单例);
    #   正常路径 = side 会话私有指针(权威层),旧"单例全局指针"框架不再适用。
    TASK_PLANNER_SID="$sid" bash "$SKILL_ROOT/check-dispatch.sh" pretool "$pf" "$sid"
    rc=$?
    rm -f "$pf"
    [ "$rc" -eq 2 ] && exit 2
    exit 0
    ;;
  CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet)
    # [2026-09-25 task-v090] Rule 39.7.3 workflow 工具观察分支（39.5 观察面扩展，零阻断语义）:
    # 仅注入一行观察提醒——workflow 编排已激活（用户显式点名 /workflow，Rule 39.1），
    # 39.4 并行豁免须登记 Decisions Made + progress.md；派发契约（22.4/22.4b）非 hook 强制（39.5 披露），
    # 本分支 exit 0 恒放行，不构成守卫（39.7.3: 观察面扩展 ≠ 守卫面扩展）。
    printf '%s\n' "[workflow-observe] Rule 39.7.3 观察提醒（非阻断）: workflow 编排工具调用已见（tool=${tool}）。须登记 Decisions Made + progress.md 一行 39.4 并行豁免（显式调用期登记制）；workflow 内部派发契约非 hook 强制（39.5 边界不变）。"
    exit 0
    ;;
esac

# Rule 23: 运行时并发冲突检测(仅 Write/Edit)
if [ "$tool" = "Write" ] || [ "$tool" = "Edit" ]; then
  # 探测活跃 plan
  plan=""
  # [2026-09-26 task-v091 C-1a①：cwd 来源修复] 原 $PWD 是宿主进程 cwd 非目标项目根，改从 stdin JSON .cwd 取（兜底链保留）
  # 范式对齐 zcode-posttooluse.sh:18-19 / zcode-userpromptsubmit.sh:16（.cwd // empty → ${CWD:-$PWD}）
  CWD="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)"
  CWD="${CWD:-$PWD}"
  if [ -d "$CWD/plans" ]; then
    plan="$(ls -t "$CWD"/plans/*/task_plan.md 2>/dev/null | head -1)"
  fi
  [ -z "$plan" ] && [ -f "$CWD/task_plan.md" ] && plan="$CWD/task_plan.md"
  
  if [ -n "$plan" ]; then
    # [2026-09-27 task-v091 C-1a②③] 完结计划豁免+提取正则修复+awk 合并；非 COMPLETE 全保留（残留面：COMPLETE 后带外改动不再提醒）
    #   日期注记: 原草稿标 09-26 系沿用 a① 标签笔误, 以实际落盘日 2026-09-27 为准
    # ②提取正则修复: 原 /\\.[a-zA-Z]/ 被 awk 解析为「字面反斜杠+任意字符」, 点分路径(src/main.py)不命中 → other_scope 恒空 → [conflict] 从不产出; 改 /\.[a-zA-Z]/(转义点号)
    # ③性能合并: 每计划 1 次 awk 双文件输入完成「outcome 豁免+scope 提取+session_id 提取」(原每计划 ~9 进程流水线 → 每计划 1 进程; 仅命中时 +1 次 jq 转义)
    # verification.md outcome 兜底(本仓约定 outcome 常落盘于 verification.md 而 task_plan.md 不含, 对齐 zcode-posttooluse.sh:100-105 v078 先例):
    #   实测 gawk 5.2.1 对 argv 中不存在文件为 fatal(rc=2 且 END 不执行), 故 [ -f ] 前置过滤、2>/dev/null 仅兜底残留告警——
    #   无 verification.md 的计划退化为单文件输入照常扫; scope/session 提取以 NR==FNR 门控仅取第一文件(task_plan.md), verification.md 表格不扩大 hit 面
    # 豁免只看 outcome(两文件任一行命中即豁免; tolower 等价 grep -qiE 同款判定), 无 mtime/指针门槛 → 非 COMPLETE(含无指针过期在途)全保留(R23-03)
    # tgt 空串分支已删: 原 tgt == "" ||(源自 grep -qF "" 恒真语义)在 ② 提取正则修复后成可触发误报源(空 basename 将命中任意点分 scope 行),
    #   改 tgt 空恒不命中(gawk index(s,"") 恒 0, fail-open 自洽)
    # 原 plan_dir/current_scope 为死代码(赋值后无引用)随合并一并移除
    # [2026-09-27 task-v091 C-1c] scope 提取语义权威源=scripts/lib/plan-parse.sh plan_parse_scope(本处热路径保留内联不 source, 语义变更两处必须同步——互指锚)
    tgt="$(basename "$file")"
    # 检查写入文件是否在其他 plan 的 scope 中(保持 ls -t 顺序; 自计划跳过; 路径含空格为与原实现一致的既有未解限制)
    for other_plan in $(ls -t "$CWD/plans"/*/task_plan.md 2>/dev/null); do
      [ "$other_plan" = "$plan" ] && continue
      other_dir="${other_plan%/task_plan.md}"
      scan_files=("$other_plan")
      [ -f "$other_dir/verification.md" ] && scan_files+=("$other_dir/verification.md")
      scan_out="$(awk -v tgt="$tgt" '
        # 第一文件(task_plan.md, NR==FNR): outcome 豁免 + session_id 首次出现捕获(等价原 print $2; exit 单用途 awk) +
        # 「## 执行范围限制」状态机区间内表格行第 3+ 列点分路径提取(等价原 awk|grep ^| 管线)后与 basename 子串匹配(等价 grep -qF);
        # completed 单调置位, 命中先记 hit、END 统一判(防 outcome 落在 scope 之后漏豁免)
        NR == FNR {
          if (tolower($0) ~ /outcome: *(complete|blocked)/) completed = 1
          if ($0 ~ /^session_id:/ && !seen_sess) { seen_sess = 1; sess = $2 }
          if ($0 ~ /^## .*执行范围限制/) { inscope = 1; next }
          if (inscope && $0 ~ /^## /) inscope = 0
          if (inscope && $0 ~ /^\|/ && $0 !~ /^\|---/) {
            n = split($0, f, "|")
            for (i = 3; i <= n; i++)
              if (f[i] ~ /\.[a-zA-Z]/) {
                s = f[i]; gsub(/ /, "", s)
                if (index(s, tgt) > 0) hit = 1
              }
          }
          next
        }
        # 第二文件(verification.md, NR>FNR 自然门控): 只参与 outcome 豁免, 不扫 scope/session(防其表格扩大 hit 面)
        tolower($0) ~ /outcome: *(complete|blocked)/ { completed = 1 }
        END { if (hit && !completed) { print "HIT"; print (sess == "" ? "unknown" : sess) } }
      ' "${scan_files[@]}" 2>/dev/null)"
      if [ "${scan_out%%$'\n'*}" = "HIT" ]; then
        other_taskid="${other_dir##*/}"
        other_session="${scan_out#*$'\n'}"
        printf '{"additionalContext": %s}\n' "$(printf '[conflict] 文件 %s 与其他在途 plan(%s, session=%s)同域(scope 重叠)——仅作合并期收口记录：worktree/执行期不打断、不向用户确认 scope，照常执行；冲突统一延后至合并回阶段(smart-merge-back V3/V5/V6, Rule 101.2)解决' "$file" "$other_taskid" "$other_session" | jq -Rs .)"
        break
      fi
    done
  fi
fi
exit 0
