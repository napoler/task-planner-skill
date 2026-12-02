#!/usr/bin/env bash
# sync-todos.sh — Phase-to-ClaudeCodeTodo sync report generator
#
# Usage:
#   sync-todos.sh                        # human-readable report
#   sync-todos.sh --json                 # machine-parseable JSON report
#   sync-todos.sh /path/to/plans/dir      # sync specific plans dir
#
# NOTE: Claude Code Todo API (TaskWrite/TaskUpdate) is only callable
#       by the agent via tool calls, NOT from bash scripts.
#       This script PARSES task_plan.md and EMITS what to sync.
#       The agent reads output and calls TaskWrite/TaskUpdate.

set -euo pipefail

# [2026-09-27 task-v091 S17 C-1c] scope 提取统一库(语义权威源+调用方清单见 lib/plan-parse.sh);
# 以脚本自身绝对路径 source(范式同 check-conflicts.sh S16 接入)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/plan-parse.sh
. "$SCRIPT_DIR/lib/plan-parse.sh"

PLANS_DIR=""
JSON_OUTPUT=false
INDEX_MODE=false
CHECK_MODE=""
CHECK_PHASE=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        --json) JSON_OUTPUT=true ;;
        --index) INDEX_MODE=true ;;
        --check)
            CHECK_MODE="${2:-}"
            if [[ "$CHECK_MODE" != "lock" && "$CHECK_MODE" != "phase" && "$CHECK_MODE" != "final" ]]; then
                echo "[sync-todos] --check 需要 lock|phase|final" >&2; exit 2
            fi
            shift
            ;;
        --phase) CHECK_PHASE="${2:-}"; shift ;;
        -h|--help)
            echo "Usage: sync-todos.sh [--json|--index|--check lock|phase|final [--phase Pn]] [/path/to/plans/dir]"
            echo "  (default)  emit Phase→Todo sync report (human, or machine via --json)"
            echo "             --json also emits baseline group from plan-state.template_checks (fallback to legacy B1-B19)"
            echo "  --check    verify builtin step evidence at lock/phase/final; exit 1 on missing evidence"
            echo "  --index    write plans/INDEX.md cross-task registry + print summary"
            exit 0
            ;;
        *)
            PLANS_DIR="$1"
            ;;
    esac
    shift
done
# task-v065/V-5 [2026-09-13] 未显式指定时, 从 CWD 向上逐级查找名为 plans 的祖先目录
# (最多 6 级); 找不到回落 $(pwd)/plans 并 stderr 提示(口径参考 resolve-plan-dir.sh / plan-created.cjs)
resolve_plans_dir() {
    local d="$(pwd)"
    local i
    for i in 0 1 2 3 4 5; do
        if [[ -d "$d/plans" ]]; then
            printf '%s' "$d/plans"
            return 0
        fi
        [[ "$i" -eq 5 ]] && break
        [[ -L "$d" ]] && break
        d="$(dirname "$d")"
    done
    echo "[sync-todos] WARN: 未找到 plans 祖先目录,请显式传 PLANS_DIR 或在项目根执行" >&2
    printf '%s' "$(pwd)/plans"
}
PLANS_DIR="${PLANS_DIR:-$(resolve_plans_dir)}"

# ─── Builtin step check (plan-state authority) ──────────────────────────────
check_builtin_steps() {
    local target="$1" mode="$2" phase="${3:-}"
    local plan_dir=""
    if [[ -f "$target/plan-state.json" ]]; then
        plan_dir="$target"
    else
        plan_dir="$(ls -td "$target"/*/plan-state.json 2>/dev/null | head -1 | xargs -r dirname || true)"
    fi
    if [[ -z "$plan_dir" || ! -f "$plan_dir/plan-state.json" ]]; then
        echo "[sync-todos] WARN: 未找到 plan-state.json，跳过 builtin step 检查" >&2
        return 0
    fi
    python3 - "$plan_dir" "$mode" "$phase" <<'PYCHK'
import json, os, re, sys
from pathlib import Path
plan = Path(sys.argv[1]); mode=sys.argv[2]; phase=sys.argv[3] if len(sys.argv)>3 else ''
doc = json.loads((plan/'plan-state.json').read_text(encoding='utf-8'))
checks = {str(c.get('id')): c for c in doc.get('template_checks',[]) if isinstance(c,dict)}
def checked(i): return bool(checks.get(i,{}).get('checked', False))
findings = ''
for fn in ('findings.md','progress.md'):
    p = plan/fn
    if p.exists(): findings += '\n' + p.read_text(encoding='utf-8', errors='ignore')
actions = doc.get('actions',[]) if isinstance(doc.get('actions'), list) else []
def has_phase_action(prefix):
    for a in actions:
        if not isinstance(a, dict): continue
        if phase and str(a.get('phase','')) != phase: continue
        if str(a.get('text','')).startswith(prefix): return True
    return False
missing=[]
def need(i, ok, cmd, detail):
    if not ok: missing.append((i,cmd,detail))
# lock
if mode in ('lock','final'):
    need('S0', checked('S0'), 'planctl set --section template_checks --id S0 --field checked --value true', 'S0 未勾选')
    dec = json.dumps(doc.get('decisions',[]), ensure_ascii=False)
    need('B6', bool(re.search(r'引擎检测|Superpowers|OpenSpec', dec, re.I)), '在 decisions 登记引擎检测', 'B6 未登记')
    iso = doc.get('isolation',{}) if isinstance(doc.get('isolation'),dict) else {}
    need('B8', bool(iso.get('path') or iso.get('branch') or iso.get('merge_back')=='EXEMPT' or (plan/'.git-baseline.json').exists()), '声明 isolation/worktree 或 EXEMPT', 'B8 无证据')
    sd={}
    sp=plan/'.git-baseline.json'
    if sp.exists():
        try: sd=json.loads(sp.read_text(encoding='utf-8'))
        except Exception: sd={}
    need('B9', bool(sd.get('baseline_sha') or sd.get('baseline_ref')), 'git-baseline.sh snapshot <plan-dir>', 'B9 无基线')
    need('B12', ('[sp-os-receipt]' in findings or 'SP/OS:N/A' in findings or 'route=N/A' in findings), 'check-spec-route.sh --probe 或写 N/A 收据', 'B12 无收据')
    need('B13', ((plan/'route-receipts.jsonl').exists() and (plan/'route-receipts.jsonl').stat().st_size>0), 'check-spec-route.sh --feature ... --receipt-file route-receipts.jsonl', 'B13 无终判收据')
    need('B14', bool(re.search(r'\[rootcause-followup:(PASS|N/A)\]', findings)), 'planctl add --section findings "[rootcause-followup:PASS|N/A] ..."', 'B14 无标记')
    need('B19', ((plan/'.spec-scan.json').exists() or (plan/'.spec-baseline.json').exists()), 'check-spec-baseline.sh --scan <plan-dir>', 'B19 无spec侧车')
# phase
if mode in ('phase','final'):
    need('R1', has_phase_action('开工前回顾') if phase else True, 'planctl add --section actions --item {phase,text:"开工前回顾:..."}', f'phase {phase} 缺 R1')
    prog=(plan/'progress.md').read_text(encoding='utf-8',errors='ignore') if (plan/'progress.md').exists() else ''
    need('B1', ('[recheck' in prog), '在 progress 写 [recheck] ...', 'B1 无 [recheck]')
    sd={}
    sp=plan/'.git-baseline.json'
    if sp.exists():
        try: sd=json.loads(sp.read_text(encoding='utf-8'))
        except Exception: sd={}
    cps=sd.get('checkpoints') if isinstance(sd.get('checkpoints'),list) else []
    need('B10', len(cps)>0, 'git-baseline.sh checkpoint <plan-dir> --label <phase>', 'B10 无 checkpoint')
    ld=sd.get('last_diff') if isinstance(sd.get('last_diff'),dict) else {}
    need('B11', bool(ld.get('at')) and str(ld.get('unresolved'))=='0', 'git-baseline.sh diff <plan-dir>', f"B11 unresolved={ld.get('unresolved')}")
# final
if mode == 'final':
    vcs = doc.get('vcs',[]) if isinstance(doc.get('vcs'),list) else []
    need('B3', bool(vcs) and all(str(v.get('status'))=='pass' for v in vcs if isinstance(v,dict)), 'planctl vc-pass ... / check-complete', 'B3 VC 未全pass')
    prog=(plan/'progress.md').read_text(encoding='utf-8',errors='ignore') if (plan/'progress.md').exists() else ''
    need('B4', ('[recall-final' in prog) and checked('B4'), '写 [recall-final] 并勾选 B4', 'B4 无 recall-final/未勾选')
    need('B17', ('[align-final' in prog or '[align-final' in findings), '写 [align-final:PASS]', 'B17 缺 align-final')
    need('B18', ('[cleanup-final' in prog or '[cleanup-final' in findings), '写 [cleanup-final:PASS]', 'B18 缺 cleanup-final')
    idx=plan.parent/'INDEX.md'
    need('B5', (idx.exists() and plan.name in idx.read_text(encoding='utf-8',errors='ignore')), 'sync-todos.sh --index', 'B5 INDEX 未列出')
    mb=str((doc.get('isolation',{}) or {}).get('merge_back',''))
    need('B16', ('merged(' in mb or mb.startswith('EXEMPT')), '合并回主分支并登记 isolation.merge_back', 'B16 未合并')
    need('B19F', (plan/'.spec-final.json').exists(), 'check-spec-baseline.sh --final <plan-dir>', 'B19F 无 spec-final')
if missing:
    print(f'[sync-todos] FAIL builtin step check mode={mode} plan={plan.name} missing={len(missing)}')
    for i,cmd,detail in missing:
        print(f' - {i}: {detail} | cmd: {cmd}')
    sys.exit(1)
print(f'[sync-todos] PASS builtin step check mode={mode} plan={plan.name}')
PYCHK
}

# ─── Phase parser ───────────────────────────────────────────────────────────
# Parses task_plan.md for Phase blocks.
# Output records (pipe-delimited, one line per emitted record):
#   TASK|TASK_ID|PHASE_NUM|STATUS|SUBJECT  非 pending 的 phase(STATUS 已归一)
#   S|RAW_STATUS                            锚定 Status 行的剥前缀原始值(与 TASK 记录
#                                           同序, 供调用方经共享 parse_status 二次校验)
# 2026-10-15 task-v176/D1 锚定口径: 只认行首列表锚 '- **Status:**'/'* **Status:**'
# (关键词大小写不限, 游离 Status 行=正文引用/表格单元格, 不参与捕获)——与 write_index
# 的计数锚完全一致; 归一口径也同一套(剥 ** 与括号注记→全词判定, 注记含 complete 不翻
# complete, 全词未中回落前缀, 仍不中→pending; 双入口不口径分裂, 见 parse_status 注释)。
parse_task_plan() {
    local task_plan="$1"

    # Extract task_id from path: plans/task-YYYYMMDD-HHMMSS/task_plan.md
    local task_id
    task_id=$(dirname "$task_plan" | xargs basename)

    # State machine: capture phase info on header, capture status on line-anchored
    # list Status line ('- ' / '* ' 列表符, 原仅 '- ' 形态——2026-10-15 task-v176/D1
    # 扩为 '- /* 双形态, 与 write_index 同一锚)。
    awk -v tid="$task_id" '
    /^### Phase [0-9]+:/ {
        if (match($0, /^### Phase ([0-9]+):/, arr)) {
            phase_num = arr[1]
        }
        # Extract phase title (everything after "Phase N: ")
        phase_title = $0
        sub(/^### Phase [0-9]+: */, "", phase_title)
    }
    /^[-*] +\*\*[Ss]tatus:\*\*/ && phase_num {
        st = $0
        sub(/^[-*] +\*\*[Ss]tatus:\*\*/, "", st)
        # 2026-10-15 task-v176/D1: 行首列表锚(只认 "- " / "* " 列表符形态, 与
        # write_index 计数块同一锚; 游离 Status 行不捕获)。判定梯与 bash 共享
        # parse_status() 及 write_index 逐字同步(三处一改全改):
        # ① 剥 ** 与 (）/() 括号注记 → ② 全词判定(注记含 complete 字样不得翻
        # complete, D1 fixture 实证) → ③ 全词未中回落前缀匹配(task-v065/V-4 旧
        # 口径, 未知词不静默归 pending) → 仍不中 → pending。
        v = st
        gsub(/\*\*/, "", v)
        sub(/^[[:space:]]+/, "", v)
        # ② 剥括号注记: 首个(全角（/半角(至行尾整段剥除
        #    (与 parse_status 的 v%%（* / v%%(* 同语义;
        #     awk 单遍正则: 首个任意括号命中即截断)
        p = match(v, /（|\(/)
        if (p > 0) v = substr(v, 1, p - 1)
        sub(/[[:space:]]+$/, "", v)
        # ③ 全词判定 + ④ 前缀回落(与 write_index 计数块/parse_status 逐字同梯,
        # 三处一改全改; 注记含 complete 字样不得翻 complete——D1 失真根因)
        if (v == "complete") st = "complete"
        else if (v == "in_progress") st = "in_progress"
        else if (v == "pending") st = "pending"
        else if (v ~ /^in_progress/) st = "in_progress"
        else if (v ~ /^complete/) st = "complete"
        else st = "pending"

        # Skip pending (no Todo needed for phases not started)
        if (st == "pending") {
            phase_num = 0
            next
        }

        # S 标记行: 携带本 Status 锚定行判定后的归一值, 由调用方 forward_sync 送共享
        # parse_status() 二次归一(幂等校验通道——两入口收敛同一语义函数, task-v176/D1)
        print "S|" st

        # Build subject (max 60 chars for Claude Code limit)
        # task-v065/V-4 [2026-09-13] subject 补 phase title(原为死变量): 截断 40 字符加 …
        # (与 todo-sync.md 契约 subject 格式 "{task-id}/Phase N: title" 一致)
        t = phase_title
        if (length(t) > 40) t = substr(t, 1, 39) "…"
        subject = tid "/Phase " phase_num ": " t
        if (length(subject) > 60) {
            subject = substr(subject, 1, 57) "..."
        }

        # Output: TASK|TASK_ID|PHASE_NUM|STATUS|SUBJECT
        printf "TASK|%s|%s|%s|%s\n", tid, phase_num, st, subject
        phase_num = 0
    }
    ' "$task_plan"
}

# [2026-11-24 task-session-regression-20261124 S6] What: JSON 字符串转义（\ " 换行/回车/Tab），零第三方依赖。
# Why: evidence/command 来自侧车与环境变量，直接拼接可能破坏 --json 结构；统一转义后再嵌入。
baseline_json_escape() {
    local s="${1-}"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    printf '%s' "$s"
}

# [2026-11-24 task-session-regression-20261124 S6] What: 只认本会话 side 指针 <plans>/.active_plan_side/<sidkey>.active_plan 指向的计划侧车，返回其绝对路径。
# sid 优先级 TASK_PLANNER_SID → CLAUDE_CODE_SESSION_ID → ZCODE_SESSION_ID；规范化=剥非字母数字取前 40 再剥开头 sess（与 check-scope.sh:114 / plan-recovery.sh 同口径）。
# Why: 12 个在途计划/多会话仓里，全局 .active_plan 或 mtime 兜底会把别的会话证据塞进本会话 Todo（假证据）；
#       无 sid/无 side 指针/指针腐烂/侧车缺失一律返回空串，evidence 与 command 的 repo_root 随之降级为空，绝不跨会话猜测。
baseline_sidecar_file() {
    local plans_dir="$1" sid="" sidkey="" ptr="" pid="" plans_abs=""
    if [[ -n "${TASK_PLANNER_SID:-}" ]]; then sid="$TASK_PLANNER_SID"
    elif [[ -n "${CLAUDE_CODE_SESSION_ID:-}" ]]; then sid="$CLAUDE_CODE_SESSION_ID"
    elif [[ -n "${ZCODE_SESSION_ID:-}" ]]; then sid="$ZCODE_SESSION_ID"
    else return 0
    fi
    sidkey="$(printf '%s' "$sid" | tr -cd 'a-zA-Z0-9' | head -c 40)"
    sidkey="${sidkey#sess}"
    [[ -n "$sidkey" ]] || return 0
    plans_abs="$(cd "$plans_dir" 2>/dev/null && pwd)" || return 0
    ptr="$plans_abs/.active_plan_side/$sidkey.active_plan"
    [[ -f "$ptr" ]] || return 0
    pid="$(tr -d '[:space:]' < "$ptr" 2>/dev/null || true)"
    [[ -n "$pid" ]] || return 0
    # 指针内容只接受 slug（拒路径分隔符/隐藏目录），防跨计划穿越。
    case "$pid" in */*|.*|*..*) return 0 ;; esac
    if [[ -f "$plans_abs/$pid/.git-baseline.json" ]]; then
        printf '%s' "$plans_abs/$pid/.git-baseline.json"
    fi
}

# [2026-11-24 task-session-regression-20261124 S6] What: repo_root 三级来源：侧车 .repo_root → 计划 plan-state.json 的 .config.worktree_path（有效目录）→ plans 根父目录（直改模式）。
# Why: 命令行必须带实际仓库绝对路径，避免执行体靠 CWD 猜树；侧车缺失（无本会话指针）时调用方直接传空串，不在此处猜。
baseline_repo_root() {
    local sidecar="$1" plans_dir="$2" repo="" declared="" plans_abs=""
    [[ -n "$sidecar" && -f "$sidecar" ]] || return 0
    if command -v jq >/dev/null 2>&1; then
        repo="$(jq -r '.repo_root // empty' "$sidecar" 2>/dev/null || true)"
        if [[ -z "$repo" ]]; then
            declared="$(jq -r '.config.worktree_path // empty' "$(dirname "$sidecar")/plan-state.json" 2>/dev/null || true)"
            if [[ -n "$declared" && -d "$declared" ]]; then
                repo="$(cd "$declared" && pwd)"
            fi
        fi
    fi
    if [[ -z "$repo" ]]; then
        plans_abs="$(cd "$plans_dir" 2>/dev/null && pwd)" || return 0
        repo="$(dirname "$plans_abs")"
    fi
    printf '%s' "$repo"
}

# [2026-11-24 方案A/H3] What: B12「SP/OS 技能到达检查」证据——从计划文件/actions 中读取「技能步骤产物承接收据」标记。
# Why: 仅查 SKILL.md 存在只能证明技能已安装，无法证明 R4「被调用并用于推进」；必须同时登记技能名与该步骤产出物
#       路径（如 brainstorming 选项文档、systematic-debugging 根因报告）才产生证据，缺收据返回空串 → todo-sync.md
#       的 B12 fail-closed 门不通过。收据格式约定（写入 findings.md / actions.md / task_plan.md / progress.md 任一）:
#       [sp-os-receipt] <skill> -> <artifact-path>
# 例: [sp-os-receipt] brainstorming -> docs/superpowers/specs/2026-11-24-x-design.md
baseline_b12_receipt() {
    local plans_dir="${1-}" pd="" tp="" f="" hit="" rest="" skill="" artifact=""
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    # 遍历所有在途计划目录（排除 archive），任一计划登记了承接收据即视为该项有证据；不依赖本会话侧车。
    while IFS= read -r tp; do
        [[ -n "$tp" ]] || continue
        pd="$(dirname "$tp")"
        for f in findings.md actions.md task_plan.md progress.md; do
            [[ -f "$pd/$f" ]] || continue
            hit="$(grep -m1 -F '[sp-os-receipt]' "$pd/$f" 2>/dev/null || true)"
            [[ -n "$hit" ]] || continue
            rest="${hit#*\[sp-os-receipt\]}"
            rest="${rest#"${rest%%[![:space:]]*}"}"   # 去前导空白
            skill="${rest%%[[:space:]]*}"
            rest="${rest#"$skill"}"
            rest="${rest#"${rest%%[![:space:]]*}"}"
            rest="${rest#->}"                          # 剥 -> 分隔符
            rest="${rest#"${rest%%[![:space:]]*}"}"
            artifact="${rest%%[[:space:]]*}"
            if [[ -n "$skill" && -n "$artifact" && "$artifact" != -* ]]; then
                printf 'receipt=%s@%s' "$skill" "$artifact"
                return 0
            fi
        done
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    return 0
}

# [2026-11-24 方案A/H3] What: B13「Spec 路由命中核查」证据——读取 check-spec-route.sh 写入的需求特征级终判收据
#       （<plan-dir>/route-receipts.jsonl 末行，字段 route/input/level）。
# Why: 路由命中必须在需求产出后由运行时脚本判定并留痕；仅凭 SKILL.md 或文本指针无法证明「命中已被核查」。
#       末行缺文件/缺 route 字段一律空串，保证 fail-closed 门与 --json 可解析。纯 bash 解析，无 jq/Python 依赖。
baseline_b13_receipt() {
    local plans_dir="${1-}" tp="" pd="" rf="" last="" route="" input="" found_route="" found_input=""
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    while IFS= read -r tp; do
        [[ -n "$tp" ]] || continue
        pd="$(dirname "$tp")"
        rf="$pd/route-receipts.jsonl"
        [[ -f "$rf" ]] || continue
        last="$(tail -n 1 "$rf" 2>/dev/null || true)"
        [[ -n "$last" ]] || continue
        route=""; input=""
        if [[ "$last" =~ \"route\":\"([^\"]*)\" ]]; then route="${BASH_REMATCH[1]}"; fi
        if [[ "$last" =~ \"input\":\"([^\"]*)\" ]]; then input="${BASH_REMATCH[1]}"; fi
        [[ -n "$route" ]] && { found_route="$route"; found_input="$input"; }
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    [[ -n "$found_route" ]] || return 0
    printf 'route=%s@input=%s' "$found_route" "$found_input"
}

# [2026-11-24 task-two-stage-fix-20261124 B14] What: 两段式根因/风险线索包登记证据——从在途计划 findings.md 读 [rootcause-followup:PASS|N/A] 机器标记。
# Why: B12/B13（方案A/H3）占用于 SP/OS 技能到达与 Spec 路由命中；两段式驱动点避让编号为 B14，语义不重叠。
#      证据为真 planctl add/render 产出的 findings 标记（非自填 todo 勾选），缺标记=空串 fail-closed。纯 bash，无 jq/Python 依赖。
baseline_b14_receipt() {
    local plans_dir="${1-}" tp="" pd="" f="" hit=""
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    while IFS= read -r tp; do
        [[ -n "$tp" ]] || continue
        pd="$(dirname "$tp")"
        f="$pd/findings.md"
        [[ -f "$f" ]] || continue
        hit="$(grep -m1 -E '\[rootcause-followup:(PASS|N/A)\]' "$f" 2>/dev/null || true)"
        if [[ -n "$hit" ]]; then printf 'rootcause-followup=%s' "${hit:0:60}"; return 0; fi
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    return 0
}

# [2026-11-25 压缩后核心任务丢失根治 B15] What: 周期性偏移回顾证据——从在途计划 findings.md/progress.md 读 periodic-review 机器标记。
# Why: 用户明确要求「todo 中每隔几次循环回顾一次基础信息判断是否偏移」，此前该驱动点从未进入基线组（B1-B14 无此项），
#       hook 层 [drift-rhythm] 仅是文字提醒、无可勾选 todo 承载 ⇒ 回顾动作无落盘、压缩后无从找回。
#       B15 把「周期性读 user-session-log 全原话 + periodic-review.sh 对照 Goal/结论」升为每次建组必带的证据项；
#       证据为真 planctl add/render 产出的 findings/progress 标记（非自填勾选），缺标记=空串 fail-closed。纯 bash，无 jq/Python 依赖。
#       标记约定：[periodic-review:PASS]（无矛盾）/ [periodic-review:DRIFT:<n>]（发现 n 处偏移，须处置后再标 PASS）。
baseline_b15_receipt() {
    local plans_dir="${1-}" tp="" pd="" f="" hit=""
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    while IFS= read -r tp; do
        [[ -n "$tp" ]] || continue
        pd="$(dirname "$tp")"
        for f in findings.md progress.md; do
            [[ -f "$pd/$f" ]] || continue
            hit="$(grep -m1 -E '\[periodic-review:(PASS|DRIFT:[0-9]+)\]' "$pd/$f" 2>/dev/null || true)"
            if [[ -n "$hit" ]]; then printf 'periodic-review=%s' "${hit:0:60}"; return 0; fi
        done
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    return 0
}

# [2026-11-24 task-session-regression-20261124 续 B16] What: B16「合并回主分支+合并后回归核验」证据——从在途计划
#       plan-state.json 的 .isolation.merge_back 读取 planctl 已写入的 merged(...) 合并回执。
# Why: 合并回主分支是收尾环节，不能靠 todo 自填勾选自证；plan-state.json 是 planctl 权威状态，
#       其 isolation.merge_back 含 merged( 即客观合并证据（实例如 "merged(1acf0cff); ..."）。
#       jq 缺失/字段缺失/值不含 merged( 一律返回空串 fail-closed，不报错退出，保证 --json 可解析。
#       不做截断：merged( 可能出现在长值中部，截断会丢掉判据锚点。
baseline_b16_receipt() {
    local plans_dir="${1-}" tp="" pd="" sf="" val=""
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    command -v jq >/dev/null 2>&1 || return 0
    while IFS= read -r tp; do
        [[ -n "$tp" ]] || continue
        pd="$(dirname "$tp")"
        sf="$pd/plan-state.json"
        [[ -f "$sf" ]] || continue
        val="$(jq -r '.isolation.merge_back // empty' "$sf" 2>/dev/null || true)"
        [[ -n "$val" && "$val" == *"merged("* ]] || continue
        printf 'merge=%s' "$val"
        return 0
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    return 0
}

# [2026-11-25 task-skill-deploy-fix A7] What: B17「口径对齐」证据——从在途计划 findings.md/progress.md 读 [align-final] 机器标记。
# Why: 交付前口径对齐此前无基线 todo 承载，易遗漏计数/锚点/冲突条款拉平；证据为真 planctl add/render 产出标记，缺标记=空串 fail-closed。
# 标记约定：[align-final:PASS] / [align-final:PASS:<摘要>]
baseline_b17_receipt() {
    local plans_dir="${1-}" tp="" pd="" f="" hit=""
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    while IFS= read -r tp; do
        [[ -n "$tp" ]] || continue
        pd="$(dirname "$tp")"
        for f in progress.md findings.md; do
            [[ -f "$pd/$f" ]] || continue
            hit="$(grep -m1 -E '\[align-final:(PASS|OK)(:[^]]*)?\]' "$pd/$f" 2>/dev/null || true)"
            if [[ -n "$hit" ]]; then printf 'align-final=%s' "${hit:0:60}"; return 0; fi
        done
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    return 0
}

# [2026-11-25 task-skill-deploy-fix A7] What: B18「垃圾清理」证据——从在途计划 findings.md/progress.md 读 [cleanup-final] 机器标记。
# Why: Skill说明Markdown历史旁注清理易被遗漏或误伤代码注释；证据为真 planctl add/render 产出标记，缺标记=空串 fail-closed。
# 标记约定：[cleanup-final:PASS] / [cleanup-final:PASS:<摘要>]
baseline_b18_receipt() {
    local plans_dir="${1-}" tp="" pd="" f="" hit=""
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    while IFS= read -r tp; do
        [[ -n "$tp" ]] || continue
        pd="$(dirname "$tp")"
        for f in progress.md findings.md; do
            [[ -f "$pd/$f" ]] || continue
            hit="$(grep -m1 -E '\[cleanup-final:(PASS|OK)(:[^]]*)?\]' "$pd/$f" 2>/dev/null || true)"
            if [[ -n "$hit" ]]; then printf 'cleanup-final=%s' "${hit:0:60}"; return 0; fi
        done
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    return 0
}

# [2026-11-26 task-spec-consumption-chain S12] What: B19「规范基线闭环」证据——从在途计划目录的 .spec-scan.json /
#       .spec-baseline.json / .spec-final.json 三个侧车读取 must/ref 计数与 PASS 收据，拼成
#       spec-scan=<must+ref>(must:<a>/ref:<b>) baseline=PASS(spec:<m>) final=PASS(<p>/<m>)。
# Why: 规范基线从扫描→基线→终验的闭环此前无基线 todo 承载；缺任一侧车、status 非 PASS 或 spec 计数为 0 一律空串
#       fail-closed（沿用 B17/B18「遍历在途计划、缺证据空串」先例），避免自填勾选假通过。字段只读 grep/tr，
#       禁 jq/Python 依赖；l0-lite 零 attest 档（同 check-spec-baseline.sh:176 判定）返回 l0-lite-exempt 常量串，
#       避免该档位永久空证据。lite 判定优先于侧车证据（同目录多计划时 l0-lite 豁免优先）。
baseline_b19_receipt() {
    local plans_dir="${1-}" tp="" pd="" ss="" sb="" sf="" must="" ref="" bspec="" fspec="" fpass=""
    local bstatus="" fstatus="" total=""
    local -a tps=()
    [[ -n "$plans_dir" && -d "$plans_dir" ]] || return 0
    while IFS= read -r tp; do
        [[ -n "$tp" ]] && tps+=("$tp")
    done < <(find "$plans_dir" -name task_plan.md -type f -not -path '*/archive/*' 2>/dev/null | sort)
    [[ ${#tps[@]} -gt 0 ]] || return 0
    for tp in "${tps[@]}"; do
        if grep -E '^(template_type|template_ref):.*l0-lite|^plan_tier:[[:space:]]*l0-lite' "$tp" >/dev/null 2>&1; then
            printf 'l0-lite-exempt'
            return 0
        fi
    done
    for tp in "${tps[@]}"; do
        pd="$(dirname "$tp")"
        ss="$pd/.spec-scan.json"; sb="$pd/.spec-baseline.json"; sf="$pd/.spec-final.json"
        [[ -f "$ss" && -f "$sb" && -f "$sf" ]] || continue
        must="$(grep -oE '"must"[[:space:]]*:[[:space:]]*[0-9]+' "$ss" 2>/dev/null | head -n 1 | tr -cd '0-9' || true)"
        ref="$(grep -oE '"ref"[[:space:]]*:[[:space:]]*[0-9]+' "$ss" 2>/dev/null | head -n 1 | tr -cd '0-9' || true)"
        bstatus="$(grep -oE '"status"[[:space:]]*:[[:space:]]*"PASS"' "$sb" 2>/dev/null | head -n 1 || true)"
        fstatus="$(grep -oE '"status"[[:space:]]*:[[:space:]]*"PASS"' "$sf" 2>/dev/null | head -n 1 || true)"
        bspec="$(grep -oE '"spec"[[:space:]]*:[[:space:]]*[0-9]+' "$sb" 2>/dev/null | head -n 1 | tr -cd '0-9' || true)"
        fspec="$(grep -oE '"spec"[[:space:]]*:[[:space:]]*[0-9]+' "$sf" 2>/dev/null | head -n 1 | tr -cd '0-9' || true)"
        fpass="$(grep -oE '"pass"[[:space:]]*:[[:space:]]*[0-9]+' "$sf" 2>/dev/null | head -n 1 | tr -cd '0-9' || true)"
        [[ -n "$must" && -n "$ref" && -n "$bstatus" && -n "$fstatus" && -n "$bspec" && -n "$fspec" && -n "$fpass" ]] || continue
        total=$(( must + ref ))
        # [2026-11-26 task-spec-consumption-chain 回归修复 A 段配套] What: B19 证据串计数门槛由「>0」改为「>=0」，
        #   兼容零 SPEC 计划的 spec-scan=0(must:0/ref:0) baseline=PASS(spec:0) final=PASS(0/0) 形态。
        # Why: check-spec-baseline.sh --final 对无 SPEC 计划按新语义 SKIP 并写 spec=0 侧车；若仍要求计数>0，
        #   B19 对这些计划恒空串（假阴性），与终验门放行结果矛盾。三侧车齐备且 status=PASS 的守卫保持不变。
        [[ "$total" -ge 0 && "$bspec" -ge 0 && "$fspec" -ge 0 ]] || continue
        printf 'spec-scan=%d(must:%d/ref:%d) baseline=PASS(spec:%d) final=PASS(%d/%d)' \
            "$total" "$must" "$ref" "$bspec" "$fpass" "$fspec"
        return 0
    done
    return 0
}

# [2026-11-24 task-session-regression-20261124 S6] What: 读取侧车生成 B9/B10/B11 的 evidence（B9=baseline:<sha7>@<mode> / B10=最近 checkpoint label / B11=unresolved=<n>@<last_diff.at>）。
# Why: B11 初始侧车的 last_diff.unresolved=0 代表「从未跑过差异分析」，必须判为无证据（空串），否则假通过；
#       at 是差异分析真实发生的时标，与 unresolved 一同带出才能证明该项已完成。文件/jq/字段缺失一律空串，保证 --json 可解析。
# [2026-11-24 方案A/H3] 增量: B12/B13 不依赖侧车（读计划文件收据），故在 jq 守卫之前先判；B9-B11 逻辑逐字不变。
baseline_evidence_json() {
    local tid="$1" sidecar="$2" plans_dir="${3-}" val="" ref="" sha="" mode="" at="" unresolved=""
    case "$tid" in
        B12) val="$(baseline_b12_receipt "$plans_dir")" ;;
        B13) val="$(baseline_b13_receipt "$plans_dir")" ;;
        B14) val="$(baseline_b14_receipt "$plans_dir")" ;;
        B15) val="$(baseline_b15_receipt "$plans_dir")" ;;
        # [2026-11-24 续 B16] 合并回执同样读在途计划文件（非侧车），故与 B12-B15 同置于 jq 守卫之前。
        B16) val="$(baseline_b16_receipt "$plans_dir")" ;;
        # [2026-11-25 task-skill-deploy-fix A7] B17/B18：口径对齐/垃圾清理证据，读计划文件 [align-final]/[cleanup-final] 标记。
        B17) val="$(baseline_b17_receipt "$plans_dir")" ;;
        B18) val="$(baseline_b18_receipt "$plans_dir")" ;;
        # [2026-11-26 task-spec-consumption-chain S12] B19：规范基线闭环证据，读三个 spec 侧车（与 B12-B18 同置于 jq 守卫之前）。
        B19) val="$(baseline_b19_receipt "$plans_dir")" ;;
    esac
    if [[ -z "$val" && -n "$sidecar" && -f "$sidecar" ]] && command -v jq >/dev/null 2>&1; then
        case "$tid" in
            B9)
                ref="$(jq -r '.baseline_ref // empty' "$sidecar" 2>/dev/null || true)"
                sha="$(jq -r '.baseline_sha // empty' "$sidecar" 2>/dev/null || true)"
                mode="$(jq -r '.mode // empty' "$sidecar" 2>/dev/null || true)"
                if [[ -n "$ref" && -n "$sha" ]]; then
                    val="baseline:${sha:0:7}"
                    [[ -n "$mode" ]] && val="$val@$mode"
                fi
                ;;
            B10)
                val="$(jq -r '.checkpoints[-1].label // empty' "$sidecar" 2>/dev/null || true)"
                ;;
            B11)
                at="$(jq -r '.last_diff.at // empty' "$sidecar" 2>/dev/null || true)"
                if [[ -n "$at" ]]; then
                    unresolved="$(jq -r '.last_diff.unresolved // 0' "$sidecar" 2>/dev/null || true)"
                    val="unresolved=$unresolved@$at"
                fi
                ;;
        esac
    fi
    baseline_json_escape "$val"
}

# [2026-11-24 task-session-regression-20261124 S6] What: 给 B9/B10/B11 生成一条含实际绝对路径的可复制短命令（snapshot/checkpoint/diff + --repo <repo_root>）。
# Why: todo 只写 subject 时执行体仍要自己拼命令，易漏 --repo 或用错树；命令随侧车 repo_root 运行时生成，前八条基线项无对应命令→空串。
# [2026-11-24 方案A/H3] 增量: B12=运行时技能到达探针（check-spec-route.sh --probe），B13=需求特征级终判并落终判收据；
#       与 B9-B11 的 Git 基线快照/备份/差异无语义重叠，仅复用同一 command 字段形态。
baseline_command_json() {
    local tid="$1" scripts_dir="$2" plan_dir="$3" repo_root="$4" cmd=""
    case "$tid" in
        B9)  cmd="bash $scripts_dir/git-baseline.sh snapshot $plan_dir --repo $repo_root" ;;
        B10) cmd="bash $scripts_dir/git-baseline.sh checkpoint $plan_dir --label <S-unit> --repo $repo_root" ;;
        B11) cmd="bash $scripts_dir/git-baseline.sh diff $plan_dir --repo $repo_root" ;;
        B12) cmd="bash $scripts_dir/check-spec-route.sh --probe --dry-run" ;;
        # 无本会话侧车时 plan_dir 为空 → 用 <plan-dir> 占位，避免生成写入根目录的 /route-receipts.jsonl 危险命令。
        B13) cmd="bash $scripts_dir/check-spec-route.sh --feature <需求特征> --no-dry-run --receipt-file ${plan_dir:-<plan-dir>}/route-receipts.jsonl" ;;
        B14) cmd="bash $scripts_dir/check-evidence-anchor.sh ${plan_dir:-<plan-dir>} --source=rootcause-followup" ;;
        B15) cmd="bash $scripts_dir/periodic-review.sh ${plan_dir:-<plan-dir>}" ;;
        # [2026-11-24 续 B16] 合并本身是多步 git 流程（merge --no-ff / worktree remove / branch -d，见
        # references/worktree-isolation.md），无单一可执行参数；故只给客观回归命令 + 合并步骤注释，
        # 不编造 --final 之类不存在的参数。verify.sh 真实路径 = <skill-root>/lib/verify.sh（由 SCRIPT_DIR 剥 /scripts 得到）。
        B16) cmd="bash $scripts_dir/run-selftests.sh --fresh # 合并: git merge --no-ff + git worktree remove <path> + git branch -d wt/<task-id>（见 references/worktree-isolation.md）；回归: bash ${scripts_dir%/scripts}/lib/verify.sh 需 TASK_PLANNER_ROOT；证据: plan-state.json isolation.merge_back 含 merged(" ;;
        # [2026-11-25 task-skill-deploy-fix A7] B17/B18：核验命令直接 grep 计划文件收据标记（不虚构脚本）。
        B17) cmd="grep -nF '[align-final]' ${plan_dir:-<plan-dir>}/progress.md ${plan_dir:-<plan-dir>}/findings.md" ;;
        B18) cmd="grep -nF '[cleanup-final]' ${plan_dir:-<plan-dir>}/progress.md ${plan_dir:-<plan-dir>}/findings.md" ;;
        # [2026-11-26 task-spec-consumption-chain S12] B19：终验命令复用 check-spec-baseline.sh --final（与 S11b SPEC-GATE 同一判定器）。
        B19) cmd="bash $scripts_dir/check-spec-baseline.sh --final ${plan_dir:-<plan-dir>}" ;;
    esac
    baseline_json_escape "$cmd"
}

# task-v065/V-6 [2026-09-13] 删除此处与下方 extract_plan_meta 的字节级重复定义(diff 逐字相同), 仅保留下方一份
forward_sync() {
    local plans_dir="$1"

    if [[ ! -d "$plans_dir" ]]; then
        $JSON_OUTPUT && echo '{"error":"no_plans_dir","path":"'"$plans_dir"'"}' || echo "[sync-todos] No plans directory: $plans_dir"
        return 1
    fi

    local count=0
    local json_entries=""

    # Find all task_plan.md files under plans/
    # task-v170/S5 [2026-10-11] 排除 archive/ 子树: 归档后 plans/archive/<id>/task_plan.md 深度≥3,
    # 原递归 find 无深度限制会把已归档任务扫入 sync 报告(findings §6 记录 L152 形态)。
    # Why=归档目录仅为历史记录, 不得再进入活跃同步面; 与 write_index(maxdepth 2, 天然不命中
    # archive 下 task_plan.md)的口径对齐——INDEX 只列根目录在途任务(见 findings Technical Decisions)。
    # -not -path 对 find 起始路径本身也做匹配, "*/archive/*" 不含起始路径(其自身非 archive 子项),
    # 根目录在途任务不受影响; 不破坏 L201 write_index 的 maxdepth 2 行为(此处仅动 forward_sync)。
    while IFS= read -r task_plan; do
        [[ -z "$task_plan" ]] && continue

        # 2026-10-15 task-v176/D1: 记录现为带行首标签的 pipe 输出——
        #   TASK|<tid>|<pnum>|<STATUS>|<subject>  非 pending 的 phase(主记录)
        #   S|<raw>                               STATUS 原始值标记(与所属 TASK 记录同序,
        #                                           经共享 parse_status 二次归一校验)
        # 主记录 STATUS 由 awk 按与 write_index 同一套判定梯产出, 再经 bash 共享
        # parse_status 归一兜底——两入口同一解析语义, 消除口径分裂(findings D1)。
        while IFS='|' read -r kind f2 f3 status subject; do
            [[ -z "$kind" ]] && continue
            case "$kind" in
                TASK)
                    tid="$f2"; pnum="$f3"
                    status="$(parse_status "$status")"   # 共享归一锚点(与 --index 同一判定梯)
                    if $JSON_OUTPUT; then
                        [[ -n "$json_entries" ]] && json_entries="${json_entries},"
                        json_entries="${json_entries}{\"task_id\":\"$tid\",\"phase\":$pnum,\"status\":\"$status\",\"subject\":\"$subject\"}"
                    else
                        echo "[sync-todos] $tid | Phase $pnum | $status | $subject"
                    fi
                    ((count++)) || true
                    ;;
                S)
                    # S|<normalized>: parse_status 归一(统一语义锚; 与所属 TASK 记录
                    # STATUS 同一梯判定 → 幂等, 结果不改变输出形态, 纯校验通道,
                    # 消费方契约不变——task-v176/D1 两入口收敛同一判定函数)。
                    parse_status "$f2" >/dev/null
                    ;;
            esac
        done < <(parse_task_plan "$task_plan")

    done < <(find "$plans_dir" -name "task_plan.md" -type f -not -path "*/archive/*" 2>/dev/null | sort)

    if $JSON_OUTPUT; then
        # [2026-11-23 S4/task-todo-default-engine] 基线组 B1-B11 由脚本自动带出，
        # 不再依赖执行体手抄（用户缺陷③：todo 默认项纯文本契约）。
        # WHAT: 构造与现有 task entries 同字段(task_id/phase/status/subject)的 11 条基线记录；
        # WHY: 让 --json 消费方一次拿到完整 Todo 基线,避免 S1 建组遗漏门禁项。
        # [2026-11-24 task-session-regression-20261124 S6] What: 追加 B9-B11 三条 Git 基线步骤，并为 11 条记录统一注入 evidence/command 字符串（B9/B10/B11 读本会话侧车，其余空串）。
        # Why: 差异分析此前无强制执行点；带命令+侧车证据让 TodoWrite 建组时即拿到可执行步骤与客观完成凭据，不依赖模型记忆。
        # [2026-11-24 方案A/H3] What: 再追加 B12「SP/OS 技能到达与产物承接收据检查」+ B13「Spec 路由命中核查（需求特征终判）」两条必选基线项；
        # Why: SP/OS 技能此前无脚本驱动点（功能同构竞争根因），B12/B13 把「技能到达+承接收据」与「路由命中终判」升为每次建组必带的可执行步骤+证据字段；
        # 取舍: 避开 commit 5915e78a 已占用的 B9-B11，与 Git 基线快照/备份/差异零语义重叠；B1-B11 字面量逐字保留。
        # 取舍: B12/B13 证据读计划文件收据（非侧车），故 evidence 生成在 jq 守卫之前分支处理。
        # [2026-12-02 task-todo-plan-integration] 基线 todo 优先从 plan-state.template_checks 派生；
        # 存量无内置步骤的老计划回落旧硬编码清单。保持 task_id/phase/status/subject/evidence/command 字段兼容。
        local plan_tier_for_baseline="${TASK_PLANNER_PLAN_TIER:-}"
        if [ -z "$plan_tier_for_baseline" ]; then
            local latest_state=""
            latest_state="$(ls -t "$plans_dir"/*/plan-state.json 2>/dev/null | head -1 || true)"
            if [ -n "$latest_state" ] && command -v jq >/dev/null 2>&1; then
                plan_tier_for_baseline="$(jq -r '.plan_tier // empty' "$latest_state" 2>/dev/null || true)"
            fi
            if [ -z "$plan_tier_for_baseline" ]; then
                local latest_plan=""
                latest_plan="$(ls -t "$plans_dir"/*/task_plan.md 2>/dev/null | head -1 || true)"
                if [ -n "$latest_plan" ] && grep -qE 'plan_tier:[[:space:]]*mini' "$latest_plan" 2>/dev/null; then
                    plan_tier_for_baseline="mini"
                fi
            fi
        fi
        local mini_baseline=0
        if [ "$plan_tier_for_baseline" = "mini" ]; then
            mini_baseline=1
        fi
        local sidecar plan_dir repo_root
        sidecar="$(baseline_sidecar_file "$plans_dir")"
        plan_dir=""
        [[ -n "$sidecar" ]] && plan_dir="$(dirname "$sidecar")"
        repo_root="$(baseline_repo_root "$sidecar" "$plans_dir")"
        local baseline_with_evidence=""
        # plan-state 派生路径：存在内置步骤(S0)时从 template_checks 生成，保持旧字段。
        local ps_plan_dir="" ps_state=""
        ps_state="$(ls -t "$plans_dir"/*/plan-state.json 2>/dev/null | head -1 || true)"
        [[ -n "$ps_state" ]] && ps_plan_dir="$(dirname "$ps_state")"
        if [[ -n "$ps_state" ]] && grep -q '"id":"S0"\|"id": "S0"' "$ps_state" 2>/dev/null; then
            baseline_with_evidence="$(python3 - "$ps_state" "$SCRIPT_DIR" "$ps_plan_dir" "$repo_root" <<'PYBL'
import json, os, re, sys
from pathlib import Path
state_p = Path(sys.argv[1]); scripts_dir=sys.argv[2]; plan_dir=Path(sys.argv[3]); repo_root=sys.argv[4]
doc = json.loads(state_p.read_text(encoding='utf-8'))
checks = [c for c in doc.get('template_checks',[]) if isinstance(c,dict) and str(c.get('section'))=='builtin_steps']
gate_order={'lock':0,'phase':1,'final':2}
checks.sort(key=lambda c:(gate_order.get(str(c.get('block')),9), str(c.get('id'))))
findings=''
for fn in ('findings.md','progress.md'):
    p=plan_dir/fn
    if p.exists(): findings += '\n'+p.read_text(encoding='utf-8',errors='ignore')
sidecar_p=plan_dir/'.git-baseline.json'; sd={}
if sidecar_p.exists():
    try: sd=json.loads(sidecar_p.read_text(encoding='utf-8'))
    except Exception: sd={}
def esc(s):
    return str(s).replace('\\','\\\\').replace('"','\\"').replace('\n','\\n').replace('\r','\\r').replace('\t','\\t')
def ev_cmd(tid, checked):
    ev=''; cmd=''
    if tid=='S0': ev='checked' if checked else ''; cmd=f'python3 {scripts_dir}/planctl.py set --section template_checks --id S0 --field checked --value true --plan-dir {plan_dir}'
    elif tid=='B6': ev='decisions' if re.search(r"引擎检测|Superpowers|OpenSpec", json.dumps(doc.get('decisions',[]),ensure_ascii=False), re.I) else ''; cmd='在 decisions 登记引擎检测结论'
    elif tid=='B8':
        iso=doc.get('isolation',{}) if isinstance(doc.get('isolation'),dict) else {}
        ev='isolation' if (iso.get('path') or iso.get('branch') or iso.get('merge_back')=='EXEMPT' or sidecar_p.exists()) else ''
        cmd=f'test -f {plan_dir}/.git-baseline.json 或声明 isolation.merge_back=EXEMPT'
    elif tid=='B9': ev=(sd.get('baseline_sha') or sd.get('baseline_ref') or '')[:12]; cmd=f'bash {scripts_dir}/git-baseline.sh snapshot {plan_dir} --repo {repo_root}'
    elif tid=='B10':
        cps=sd.get('checkpoints') if isinstance(sd.get('checkpoints'),list) else []
        ev=str(cps[-1].get('label','')) if cps else ''; cmd=f'bash {scripts_dir}/git-baseline.sh checkpoint {plan_dir} --label <S-unit> --repo {repo_root}'
    elif tid=='B11':
        ld=sd.get('last_diff') if isinstance(sd.get('last_diff'),dict) else {}
        ev=f"unresolved={ld.get('unresolved')}@{ld.get('at','')}" if ld.get('at') else ''; cmd=f'bash {scripts_dir}/git-baseline.sh diff {plan_dir} --repo {repo_root}'
    elif tid=='B12':
        m=re.search(r'\[sp-os-receipt[^\]]*\]|SP/OS:N/A|route=N/A', findings)
        ev=m.group(0)[:60] if m else ''; cmd=f'bash {scripts_dir}/check-spec-route.sh --probe --dry-run'
    elif tid=='B13': rr=plan_dir/'route-receipts.jsonl'; ev='route-receipts.jsonl' if rr.exists() and rr.stat().st_size>0 else ''; cmd=f'bash {scripts_dir}/check-spec-route.sh --feature <需求特征> --no-dry-run --receipt-file {plan_dir}/route-receipts.jsonl'
    elif tid=='B14':
        m=re.search(r'\[rootcause-followup:(PASS|N/A)[^\]]*\]', findings); ev=m.group(0)[:60] if m else ''; cmd=f'python3 {scripts_dir}/planctl.py add --section findings --item \'{{"id":"RF","text":"[rootcause-followup:N/A] 理由"}}\' --plan-dir {plan_dir}'
    elif tid=='B15':
        m=re.search(r'\[periodic-review:(PASS|DRIFT)[^\]]*\]', findings); ev=m.group(0)[:60] if m else ''; cmd=f'bash {scripts_dir}/periodic-review.sh {plan_dir}'
    elif tid=='B16':
        mb=str((doc.get('isolation',{}) or {}).get('merge_back','')); ev='merged' if 'merged(' in mb or mb.startswith('EXEMPT') else ''; cmd='合并回主分支并登记 isolation.merge_back'
    elif tid=='B17':
        m=re.search(r'\[align-final[^\]]*\]', findings); ev=m.group(0)[:60] if m else ''; cmd=f"grep -nF '[align-final]' {plan_dir}/progress.md {plan_dir}/findings.md"
    elif tid=='B18':
        m=re.search(r'\[cleanup-final[^\]]*\]', findings); ev=m.group(0)[:60] if m else ''; cmd=f"grep -nF '[cleanup-final]' {plan_dir}/progress.md {plan_dir}/findings.md"
    elif tid=='B19': ev='spec-scan' if ((plan_dir/'.spec-scan.json').exists() or (plan_dir/'.spec-baseline.json').exists()) else ''; cmd=f'bash {scripts_dir}/check-spec-baseline.sh --scan {plan_dir}'
    elif tid=='B19F': ev='spec-final' if (plan_dir/'.spec-final.json').exists() else ''; cmd=f'bash {scripts_dir}/check-spec-baseline.sh --final {plan_dir}'
    elif tid=='R1':
        ev='action' if any(isinstance(a,dict) and str(a.get('text','')).startswith('开工前回顾') for a in doc.get('actions',[])) else ''
        cmd=f'python3 {scripts_dir}/planctl.py add --section actions --item \'{{"phase":"P<n>","text":"开工前回顾：本Phase服务专档#N原话..."}}\' --plan-dir {plan_dir}'
    elif tid in ('B1',):
        prog=(plan_dir/'progress.md').read_text(encoding='utf-8',errors='ignore') if (plan_dir/'progress.md').exists() else ''
        ev='recheck' if '[recheck' in prog else ''; cmd='在 progress 写 [recheck] ...'
    elif tid in ('B3',):
        vcs=doc.get('vcs',[]) if isinstance(doc.get('vcs'),list) else []
        ev='vc-pass' if vcs and all(str(v.get('status'))=='pass' for v in vcs if isinstance(v,dict)) else ''
        cmd=f'python3 {scripts_dir}/planctl.py gate {plan_dir}'
    elif tid in ('B4',):
        prog=(plan_dir/'progress.md').read_text(encoding='utf-8',errors='ignore') if (plan_dir/'progress.md').exists() else ''
        ev='recall-final' if '[recall-final' in prog else ''; cmd='写 [recall-final:PASS] 并勾选 B4'
    elif tid in ('B5',):
        idx=plan_dir.parent/'INDEX.md'; ev='indexed' if idx.exists() and plan_dir.name in idx.read_text(encoding='utf-8',errors='ignore') else ''; cmd=f'bash {scripts_dir}/sync-todos.sh --index'
    elif tid in ('B7',):
        prog=(plan_dir/'progress.md').read_text(encoding='utf-8',errors='ignore') if (plan_dir/'progress.md').exists() else ''
        ev='align' if ('[align-final' in prog or 'ALIGN-ANCHOR' in prog) else ''; cmd=f'bash {scripts_dir}/check-complete.sh {plan_dir}'
    return ev, cmd
entries=[]
for c in checks:
    tid=str(c.get('id')); checked_flag=bool(c.get('checked',False))
    ev,cmd=ev_cmd(tid,checked_flag)
    status='completed' if checked_flag else 'baseline'
    entries.append('{"task_id":"%s","phase":0,"status":"%s","subject":"%s","evidence":"%s","command":"%s"}' % (esc(tid), esc(status), esc(str(c.get('text',''))), esc(ev), esc(cmd)))
print(','.join(entries))
PYBL
)"
        else
            # legacy fallback: hardcoded B1-B19
            local legacy_entries=''
            legacy_entries+='{"task_id":"B1","phase":0,"status":"baseline","subject":"修改后验证"},'
            legacy_entries+='{"task_id":"B2","phase":0,"status":"baseline","subject":"Phase翻转校验"},'
            legacy_entries+='{"task_id":"B3","phase":0,"status":"baseline","subject":"终验VC复验"},'
            legacy_entries+='{"task_id":"B4","phase":0,"status":"baseline","subject":"收尾回读"},'
            legacy_entries+='{"task_id":"B5","phase":0,"status":"baseline","subject":"Todo终态"},'
            legacy_entries+='{"task_id":"B6","phase":0,"status":"baseline","subject":"引擎检测"},'
            legacy_entries+='{"task_id":"B7","phase":0,"status":"baseline","subject":"对齐核查"},'
            legacy_entries+='{"task_id":"B8","phase":0,"status":"baseline","subject":"worktree核验"},'
            legacy_entries+='{"task_id":"B9","phase":0,"status":"baseline","subject":"Git基线快照（首次写入前）"},'
            legacy_entries+='{"task_id":"B10","phase":0,"status":"baseline","subject":"Git修改后备份（S-unit/Phase）"},'
            legacy_entries+='{"task_id":"B11","phase":0,"status":"baseline","subject":"Git差异分析与处置（Phase/终验）"},'
            legacy_entries+='{"task_id":"B12","phase":0,"status":"baseline","subject":"SP/OS技能到达与产物承接收据检查"},'
            legacy_entries+='{"task_id":"B13","phase":0,"status":"baseline","subject":"Spec路由命中核查（需求特征终判）"},'
            legacy_entries+='{"task_id":"B14","phase":0,"status":"baseline","subject":"两段式根因/风险线索包已落盘+后续任务已登记（N/A+证据）"},'
            legacy_entries+='{"task_id":"B15","phase":0,"status":"baseline","subject":"周期性偏移回顾（每N次工具调用读user-session-log全原话+periodic-review对照，落PASS/DRIFT标记）"},'
            legacy_entries+='{"task_id":"B16","phase":0,"status":"baseline","subject":"合并回主分支+合并后回归核验（merge --no-ff/worktree清理/verify+selftest不增FAIL）"},'
            legacy_entries+='{"task_id":"B17","phase":0,"status":"baseline","subject":"口径对齐（交付前拉平触及的过期计数与冲突条款，冲突锚grep无新增命中）"},'
            legacy_entries+='{"task_id":"B18","phase":0,"status":"baseline","subject":"垃圾清理（Skill说明Markdown历史旁注清理；代码注释保护不清理）"},'
            legacy_entries+='{"task_id":"B19","phase":0,"status":"baseline","subject":"规范基线闭环（spec-scan/基线/终验三侧车齐备且计数非零，PASS 收据可复核）"}'
            local rest chunk tid ev cmd sep='},' brace='}'
            rest="$legacy_entries"
            while [[ -n "$rest" ]]; do
                if [[ "$rest" == *"$sep"* ]]; then chunk="${rest%%"$sep"*}"; rest="${rest#*"$sep"}"; else chunk="$rest"; rest=""; fi
                chunk="${chunk%"$brace"}"
                tid=""
                if [[ "$chunk" =~ \"task_id\":\"([^\"]+)\" ]]; then tid="${BASH_REMATCH[1]}"; fi
                if [[ "$mini_baseline" -eq 1 ]]; then case "$tid" in B2|B6|B7|B8|B16|B17|B18) continue ;; esac; fi
                ev="$(baseline_evidence_json "$tid" "$sidecar" "$plans_dir")"
                cmd="$(baseline_command_json "$tid" "$SCRIPT_DIR" "$plan_dir" "$repo_root")"
                if [[ -n "$baseline_with_evidence" ]]; then baseline_with_evidence+=","; fi
                baseline_with_evidence+="${chunk},\"evidence\":\"$ev\",\"command\":\"$cmd\"}"
            done
        fi
        local all_entries="$baseline_with_evidence"
        if [[ -n "$json_entries" ]]; then
            all_entries="${json_entries},${baseline_with_evidence}"
        fi
        echo "[$all_entries]"
    else
        echo "[sync-todos] Total: $count phases to sync"
    fi
}

# task-v176/D1 [2026-10-15] 共享状态解析(唯一判定实现): forward_sync 的 TASK 记录 STATUS
# 经本函数归一; write_index 内联 awk 按本函数判定梯逐字镜像(三处一改全改, 语义以本注释为准)。
# ① 锚定: 只认行首列表锚 '- **Status:**' / '* **Status:**'(关键词大小写不限),
#    游离 Status 行(正文引用/表格单元格)不参与 Phase 计数
# ② 剥除: 去 ** 加粗残留 + 行尾 (）/() 括号注记
# ③ 全词判定: 剥除后剩余值须 == complete|in_progress|pending(注记含 complete 字样
#    不得翻 complete——D1 fixture 实证: 'in_progress（前一轮 complete 判定已撤回）'
#    原 contains 匹配被 write_index 误计 complete, 进行中→已完成失真)
# ④ 前缀回落: 全词未中才按 ^in_progress/^complete 前缀归一(保留 task-v065/V-4 旧
#    口径, 未知词如 'done' 不静默归 pending); 仍不中 → pending。
# 输入=剥列表符与关键词前缀后的原始值; 输出=complete|in_progress|pending
parse_status() {
    local v="${1-}"
    # ② 剥 Markdown 加粗残留(全部 ** 出现, 与 awk 侧 gsub(/\*\*/) 同语义)
    v="${v//\*\*/}"
    # ② 剥括号注记: 全角（与半角(各自"首个出现至行尾"整段剥除, 顺序执行
    #    (v 中无对应括号时 %% 模式不命中→原样保留, 天然幂等)
    v="${v%%（*}"
    v="${v%%(*}"
    # ② 剥首尾空白
    v="${v#"${v%%[![:space:]]*}"}"
    # 行尾: 先取"首个非空白到行尾"再剥(若行尾无空白, ## 取回原值, % 剥自身→原样, 幂等)
    v="${v%"${v##*[![:space:]]}"}"
    # ③ 全词判定(注记含 complete 字样不得翻 complete——D1 失真根因)
    if [[ "$v" == complete || "$v" == in_progress || "$v" == pending ]]; then
        printf '%s' "$v"
    elif [[ "$v" == in_progress* ]]; then
        # ④ 前缀回落(保留 task-v065/V-4 旧口径, 未知词不静默归 pending)
        printf 'in_progress'
    elif [[ "$v" == complete* ]]; then
        printf 'complete'
    else
        printf 'pending'
    fi
}

# ─── Write plans/INDEX.md (persistent cross-task registry) ──────────────────
# Answers "which tasks need processing after interruption?" by rolling up every
# task-{id}/ state into ONE file at the plans/ parent level. Read INDEX.md first on resume.
#
# [2026-09-27 task-v091 C-3] 重构为单 awk 全量重算: 原实现(rollup_task+extract_plan_meta)
# 每计划 fork stat/cut/dirname/xargs basename/awk×3/head/tr/sed ≈11 进程 ×37 计划;
# 现合并为 find -printf 携 mtime 出一次清单 → sort -k1,1(与旧 find|sort 字典序逐字一致,
# 37 计划对拍) → 单 awk getline 流式解析全部计划, 直接产出 R/T/D/S 四类成品行, bash 仅
# 回写 INDEX.md 骨架。输出与重构前逐字节一致(37 计划对拍, 见 selftest-sync-index.sh)。
# v3 口径: 「按 mtime 仅重写变化行」增量选项已在提案终审 #4 删除——恒全量重算, mv 归档
# 后目录从 find 清单消失即行同步消失(critical-rules 29.6 防 INDEX 统计回归依赖此特性;
# 现行实现本无 mtime 比较分支, 此处无删除物, 行为=保持全量重算)。
# 语义锚义务(任一处语义变更必须同步另一处, 改本块前先跑 selftest-sync-index.sh):
#   - scope 提取块 = lib/plan-parse.sh plan_parse_scope 的内联语义副本(范式同
#     zcode-pretooluse.sh Rule23 内联锚); head -10 上限+逗号 join 保留原调用侧口径
#   - goal/Phase/状态计数块 = 原 rollup_task awk 规则逐字迁移(含括号注记整词归一
#     与 goal 50 字符截断)
#   - session_id 缺省补 none / worktree_path 无缺省 = 原 extract_plan_meta 口径
write_index() {
    local plans_dir="$1"
    if [[ ! -d "$plans_dir" ]]; then
        echo "[index] No plans directory: $plans_dir" >&2
        return 1
    fi

    local -a rows_arr=() todo_arr=() done_arr=()
    local ttodo=0 tdone=0 tinprog=0
    local tag rest

    # 行标签: R=汇总表行 T=待处理行(in_progress+pending) D=已完成行 S=三类计数
    # (tab 分隔, 防与行内容中的表格 | 冲突)
    while IFS=$'\t' read -r tag rest; do
        [[ -z "$tag" ]] && continue
        case "$tag" in
            R) rows_arr+=("$rest") ;;
            T) todo_arr+=("$rest") ;;
            D) done_arr+=("$rest") ;;
            S) IFS=$'\t' read -r tinprog ttodo tdone <<< "$rest" ;;
        esac
    done < <(
        find "$plans_dir" -maxdepth 2 -name "task_plan.md" -type f \
             -printf '%p\t%TY-%Tm-%Td\n' 2>/dev/null \
        | sort -t$'\t' -k1,1 \
        | awk '
            # 每条 stdin 记录 = <task_plan.md 路径>\t<mtime YYYY-MM-DD>;
            # FS 显式 tab: 路径含空格时 $1 仍为完整路径(对齐旧实现 while read 整行语义)
            BEGIN { FS = "\t" }
            {
                path = $1; mt = $2
                # —— 每文件状态复位(= 原两函数每计划独立进程的复位语义) ——
                goal = ""; ingoal = 0
                total = comp = inp = pend = 0
                sid = ""; sid_seen = 0; wt = ""; wt_seen = 0
                scopes = ""; nscope = 0; inscope = 0
                nseg = split(path, seg, "/")            # task_id = basename(dirname(path))
                tid = seg[nseg - 1]

                r = (getline line < path)
                if (r < 0) next          # 读失败: 原实现 rollup 输出空被 [[ -z row ]] 跳过
                while (r > 0) {
                    # —— goal: 「## Goal」起, 下一标题止, 首个剥注释/前导空白后非空行 ——
                    if (line ~ /^## Goal[[:space:]]*$/) { ingoal = 1 }
                    else if (ingoal && line ~ /^#/) { ingoal = 0 }
                    else if (ingoal) {
                        t = line
                        sub(/<!--.*-->/, "", t)
                        sub(/^[[:space:]]*/, "", t)
                        if (t != "" && goal == "") goal = t
                    }
                    if (line ~ /^### Phase [0-9]+:/) total++
                    # 2026-10-15 task-v176/D1: 锚定+全词判定, 判定梯与 bash 共享
                    # parse_status()(上方, 唯一判定实现)逐字镜像——三处一改全改:
                    # ① 行首列表锚 "- **Status:**"/"* **Status:**"(游离 Status 行不计),
                    # ② 剥 ** 加粗残留 + 行首/行尾 (）/() 注记 → ③ 全词判定(注记含
                    # complete 字样不得翻 complete, D1 fixture 实证) → ④ 前缀回落
                    # (保留 task-v065/V-4 旧口径, 未知词→pending)。
                    # 原 "s ~ /complete/" 含注记 contains 匹配+无行首锚, 是失真根因。
                    if (line ~ /^[-*] +\*\*[Ss]tatus:\*\*/) {
                        s = line
                        sub(/^[-*] +\*\*[Ss]tatus:\*\*/, "", s)   # 剥列表符与关键词前缀
                        gsub(/\*\*/, "", s)                          # ② 剥加粗残留
                        sub(/^[[:space:]]+/, "", s)                 # ② 剥行首空白
                        # ② 剥括号注记: 首个(全角（/半角(至行尾整段剥除
                        #    (与 parse_status 的 v%%（* / v%%(* 同语义;
                        #     awk 单遍正则: 首个任意括号命中即截断)
                        p = match(s, /（|\(/)
                        if (p > 0) s = substr(s, 1, p - 1)
                        sub(/[[:space:]]+$/, "", s)                # ② 剥行尾空白
                        # ③ 全词判定(与 parse_status 逐字同梯; 注记含 complete 字样
                        # 被误计 complete) → ④ 前缀回落 → pending
                        if (s == "complete") comp++
                        else if (s == "in_progress") inp++
                        else if (s == "pending") pend++
                        else if (s ~ /^in_progress/) inp++
                        else if (s ~ /^complete/) comp++
                        else pend++
                    }
                    # —— frontmatter 首个命中(原独立 awk …exit 的首行语义) ——
                    if (!sid_seen && line ~ /^session_id:/) { split(line, f, " "); sid = f[2]; sid_seen = 1 }
                    if (!wt_seen && line ~ /^worktree_path:/) { split(line, f, " "); wt = f[2]; wt_seen = 1 }
                    # —— scope(语义锚=lib/plan-parse.sh plan_parse_scope): 「## …执行
                    #    范围限制」到下一「## 」标题, 表格行第 3+ 字段含点分路径的整格,
                    #    头 10 条逗号 join(原 head -10|tr|sed 口径) ——
                    if (line ~ /^## .*执行范围限制/) { inscope = 1 }
                    else if (line ~ /^## /) { inscope = 0 }
                    if (inscope && line ~ /^\|/ && line !~ /^\|---/) {
                        n = split(line, c, "|")
                        for (i = 3; i <= n; i++) {
                            s = c[i]
                            gsub(/^[[:space:]]+/, "", s)
                            gsub(/[[:space:]]+$/, "", s)
                            if (s ~ /\.[a-zA-Z]/ && nscope < 10) {
                                scopes = (nscope ? scopes "," : "") s
                                nscope++
                            }
                        }
                    }
                    r = (getline line < path)
                }
                close(path)

                if (goal == "") goal = "(no goal)"
                if (sid == "") sid = "none"
                g = substr(goal, 1, 50)

                # —— 状态归并(原 write_index bash 判定逐字迁移)与三类行产出 ——
                if (total+0 > 0 && comp+0 == total+0) {
                    st = "complete"; icon = "✓"; tdone++
                    printf "D\t- %s ✓ (%d/%d) — %s\n", tid, comp, total, mt
                } else if (inp+0 > 0 || comp+0 > 0) {
                    st = "in_progress"; icon = "⚠ 续"; tinprog++
                    printf "T\t- **%s** — in_progress, Phase %d/%d（中断恢复首选）\n", tid, comp, total
                } else {
                    st = "pending"; icon = "⚠ 未开始"; ttodo++
                    printf "T\t- **%s** — pending, 未开始 (0/%d)\n", tid, total
                }
                printf "R\t| %s | %s | %d/%d | %s | %s | %s | %s | %s | %s |\n", \
                       tid, st, comp, total, g, sid, wt, scopes, mt, icon
            }
            END { printf "S\t%d\t%d\t%d\n", tinprog, ttodo, tdone }
        '
    )

    local now
    now="$(date +%Y-%m-%d_%H:%M)"

    {
        echo "# Task Index"
        echo "<!-- Auto-generated by sync-todos.sh --index. 勿手改，重跑脚本刷新。 -->"
        echo "<!-- Last refreshed: ${now} -->"
        echo ""
        echo "> 恢复时先读本文件：in_progress=中断待续 / pending=未开始 / complete=已完成。"
        echo "> 单任务详情 → 对应 task-{id}/task_plan.md。刷新：\`sync-todos.sh --index\`"
        echo ""
        if [[ ${#rows_arr[@]} -eq 0 ]]; then
            echo "_No tasks found under ${plans_dir}_"
        else
            echo "| Task ID | Status | Phase 进度 | Goal | session_id | worktree | scope_files | 最后更新 | 待办 |"
            echo "|---------|--------|-----------|------|---------|------|"
            printf '%s\n' "${rows_arr[@]}"
            echo ""
            echo "## 待处理（需关注）"
            if [[ ${#todo_arr[@]} -eq 0 ]]; then
                echo "_无待处理任务_"
            else
                printf '%s\n' "${todo_arr[@]}"
            fi
            echo ""
            echo "## 已完成"
            if [[ ${#done_arr[@]} -eq 0 ]]; then
                echo "_无_"
            else
                printf '%s\n' "${done_arr[@]}"
            fi
            echo ""
            echo "## 汇总"
            echo "- in_progress: ${tinprog} | pending: ${ttodo} | complete: ${tdone}"
        fi
    } > "$plans_dir/INDEX.md"

    echo "[index] Wrote $plans_dir/INDEX.md (in_progress=${tinprog} pending=${ttodo} complete=${tdone})"
    echo "[index] Resume: read $plans_dir/INDEX.md → 待处理区"
}

# ─── Main ────────────────────────────────────────────────────────────────────
main() {
    if $INDEX_MODE; then
        write_index "$PLANS_DIR"
    elif [[ -n "$CHECK_MODE" ]]; then
        check_builtin_steps "$PLANS_DIR" "$CHECK_MODE" "$CHECK_PHASE"
    else
        forward_sync "$PLANS_DIR"
    fi
}

main