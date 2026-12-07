#!/usr/bin/env bash
# check-delegation.sh — task-v055 执行期委派门控核心
# [2026-09-07 task-v055] 实施 task-v055 Phase 3「执行期委派门控」(session-owner 对比 + 白名单 + exit2 阻断 + warn 计数)
#
# 双模式:
#   pretool (默认,供 zcode-pretooluse.sh 调用):
#     check-delegation.sh pretool <file_path> [session_id] [new_string_lines]
#       exit 0  = 放行(白名单命中 / 子代理 sid / .allow-direct 有效 / trivial / 无活跃计划)
#       exit 2  = enforce 模式阻断(主进程白名单外 Write/Edit)
#       exit 0 + stdout {"additionalContext":...} = warn 模式注入警告(主进程被通知但不被阻断)
#
#   stats (供终验调用,去口供化委派率统计):
#     check-delegation.sh stats <plan-dir>
#       stdout: 单行 JSON {"phases_total":N,"phases_delegated":N,"delegation_rate":x.x,
#                         "main_direct":[{phase,executor,reason}],
#                         "violations":[...],"verdict":"ok"|"violation"}
#       exit 0/1 视 violations 是否非空
#
# 设计原则(P0 / 用户指令锁定):
#   - fail-open: jq/JSON 解析失败 → exit 0 + stderr 记录(禁止静默,m-4)
#   - B-1: 文案禁止引导模型自助绕过;放行只能来自显式 allow-direct.sh on
#   - B-2 去口供化:stats 不只信 Executor 字段文本,做白名单编号标识判定(M-1/B-1)
#     + Handoff 交叉校验;白名单外理由/unverified 子代理类型 → violations
#   - [2026-09-07 task-v055-fix-review] 白名单格式:理由必须含 ①~⑥ / 白名单1~6 编号标识
#     才算已登记;reason 为空/无括注 → missing_reason;无标识 → self_declared_reason
#   - [2026-09-07 task-v055-fix-review] M-2:.session-owner 读取走 read_session_owner(首行 + 规范化);
#     owner 缺失/空 = 降级观察模式(本轮放行 + 附加上下文 + stderr 痕迹),不阻断首执行轮
#   - [2026-09-07 task-v055-fix-review] M-5:plans/ 祖先白名单仅放行 .md/.json(覆盖三件套);
#     业务项目 plans/<...>/.ts 等其他扩展名继续走拦截链
#   - [2026-09-07 task-v055-fix-review] M-6:stats flush 逻辑提取 _flush_phase 统一调用,
#     补齐 EOF 分支 Handoff 校验 + 对齐 ## 分支 colon-prefix 剥离
#   - 30 分钟 allow-direct 过期;同一会话二次 bypass 拒绝
#   - bash 纯实现,禁止 python

set -u
# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"

# ── 常量 ─────────────────────────────────────────────────────────────────────
ALLOW_TTL_SECONDS=1800          # 30 分钟 allow-direct 有效期
LEDGER_FILE="ledger-delegation.jsonl"

# ── 工具函数 ─────────────────────────────────────────────────────────────────
# [2026-12-03 perf/B-2] 归一 sid/owner：原 `tr -cd 'a-zA-Z0-9' | head -c 40` 两次外部进程。
# LC_ALL=C 下 bash glob 的 [!a-zA-Z0-9] 与 tr -cd 同口径，${s:0:40} 与 head -c 40 同为字节上限。
# 只替换过滤实现，调用方与返回值不变；用子 shell 隔离 LC_ALL，避免污染调用方 locale。
_norm_alnum40() {
    local LC_ALL=C
    local s="$1"
    s="${s//[!a-zA-Z0-9]/}"
    printf '%s' "${s:0:40}"
}

SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# [2026-09-07 task-v055] BASH_SOURCE 推导出的 SKILL_ROOT 是 scripts/ 目录,
# config.json 在 skill 根(上一级);写错层级会让 get_enforce_mode 恒走 failopen
CONFIG_JSON="$CORE_ROOT/config.json"

# 解析活跃 plan 目录(复用 resolve-plan-dir.sh)
resolve_plan_dir() {
    local cwd="${1:-$PWD}"
    local plan_file=""
    if [ -f "$CORE_SCRIPTS/resolve-plan-dir.sh" ]; then
        plan_file="$(bash "$CORE_SCRIPTS/resolve-plan-dir.sh" "$cwd" 2>/dev/null || true)"
    fi
    if [ -n "$plan_file" ] && [ -f "$plan_file" ]; then
        # [2026-12-03 perf/B-2] resolve-plan-dir.sh 恒输出绝对路径；原外部 dirname 每调用 fork 一次。
        # 参数展开等价：/a/b → /a，/a → ""（归一为 /，与 dirname /a 一致）。
        local _pd="${plan_file%/*}"
        [ -n "$_pd" ] || _pd="/"
        printf '%s\n' "$_pd"
    fi
}

# 解析活跃计划存在性(任意 cwd);解析失败空字符串
resolve_plan_dir_any() {
    local cwd="${1:-$PWD}"
    # 尝试输入 cwd
    local d
    d="$(resolve_plan_dir "$cwd")"
    [ -n "$d" ] && { printf '%s' "$d"; return 0; }
    # 兜底:从 CWD 的父目录向上找 plans/<slug>/task_plan.md
    # [2026-12-03 perf/B-2] 原循环首轮 p="$cwd" 与上方 resolve_plan_dir "$cwd" 完全同参，
    # 每次调用多起一次 bash resolve-plan-dir.sh（实测约 15ms）。上方已覆盖该输入，故从父目录起；
    # 静态输入下第二次同参调用结果必然相同，判定语义不变。
    local p
    case "$cwd" in
        /*) p="${cwd%/*}"; [ -n "$p" ] || p="/" ;;
        *)  p="$(dirname "$cwd")" ;;
    esac
    while [ "$p" != "/" ] && [ -n "$p" ]; do
        if [ -d "$p/plans" ]; then
            d="$(resolve_plan_dir "$p")"
            [ -n "$d" ] && { printf '%s' "$d"; return 0; }
        fi
        p="$(dirname "$p")"
    done
    # 最后兜底:home/.zcode/plans
    if [ -d "$HOME/.zcode/plans" ]; then
        d="$(resolve_plan_dir "$HOME/.zcode/plans")"
        [ -n "$d" ] && { printf '%s' "$d"; return 0; }
    fi
    return 1
}

# [2026-09-07 task-v055-fix-review] M-2 健壮化:.session-owner 读取
#  - 多行/带垃圾字符 → 取首行 + 规范化(仅保留 [a-zA-Z0-9_-],前 40 字节)
#  - 与传入 sid 比较时双方先规范化 + 严格相等
#  - 文件缺失/为空 → stdout 输出「观察模式」附加上下文(返回 0,caller 后续按主进程放行);
#    首执行轮不阻断,但保留可见痕迹(让 UserPromptSubmit 紧接写入有据可查)
read_session_owner() {
    local plan_dir="$1"
    local owner_file="$plan_dir/.session-owner"
    if [ ! -f "$owner_file" ]; then
        printf 'NO_OWNER'
        return 1
    fi
    # [2026-12-03 perf/B-2] 原流水线两次 fork（tr + head -c）；保留 head -n 1 读取语义，
    # 过滤/截断改走 _norm_alnum40（LC_ALL=C 同口径），观察模式/严格相等判定不变。
    local raw
    raw="$(head -n 1 "$owner_file" 2>/dev/null)"
    raw="$(_norm_alnum40 "$raw")"
    case "$raw" in
        "")
            printf 'EMPTY_OWNER'
            return 1
            ;;
    esac
    printf '%s' "$raw"
    return 0
}

# 输出 owner 缺失/空的观察模式提示(JSON additionalContext,stdout)
emit_owner_observation() {
    local plan_dir="$1"
    local sid="$2"
    local msg
    msg="[delegation-observe] .session-owner 未初始化(plan_dir=${plan_dir##*/},sid=${sid});首次交互后 UserPromptSubmit 会写入,本轮委派门控降级观察模式。"
    printf '{"additionalContext": %s}\n' "$(printf '%s' "$msg" | jq -Rs . 2>/dev/null || printf '"observe"')"
}

# 读 delegation_enforce 配置(enforce|warn)。
# [2026-09-07 task-v055 m-4] jq 缺失或解析失败 → 输出 "failopen" sentinel;
#   caller 收到后 → exit 0 + stderr 记录(避免 hook 链整体崩坏时把用户锁死)
get_enforce_mode() {
    if ! command -v jq >/dev/null 2>&1; then
        printf 'failopen\n' >&2
        printf 'failopen'
        return 0
    fi
    if [ ! -f "$CONFIG_JSON" ]; then
        printf 'failopen\n' >&2
        printf 'failopen'
        return 0
    fi
    local mode
    # [2026-09-26 task-v091 C-1b：双层路径修复，顶层覆盖优先] config.json 顶层键=用户覆盖值、.properties.delegation_enforce.default=schema 默认值；
    # 原单层路径致顶层用户覆盖静默失效 → 改为 .delegation_enforce // .properties.delegation_enforce.default // "enforce"（无覆盖时行为与原值一致）
    mode="$(jq -r '.delegation_enforce // .properties.delegation_enforce.default // "enforce"' "$CONFIG_JSON" 2>/dev/null)" || {
        printf 'failopen\n' >&2
        printf 'failopen'
        return 0
    }
    case "$mode" in enforce|warn) printf '%s' "$mode" ;; *) printf '%s' "enforce" ;; esac
}

# 白名单路径判定:file_path 是否在白名单路径下
# 白名单:*/plans/* 仅 .md/.json 放行(覆盖三件套/INDEX/ledger/attest/plan 模板);
#       .claude/plan-templates/, .zcode/plans/, $SKILL_ROOT(全部放行)
# [2026-09-07 task-v055-fix-review] M-5:祖先含 plans/ 还需扩展名命中计划文件白名单
#   - 业务项目自带 plans/<...>/*.ts 等代码文件不应被无差别放行
# Why（task-v115 线C）: 扩展名限定取舍=plans/ 目录在用户业务仓中常混放代码/脚本文件，
# 无差别放行整目录会把「主进程直写业务代码」伪装成计划簿记逃过门控；限制 .md/.json
# 即覆盖三件套/INDEX/ledger 全部合法簿记面而零误放行。
is_whitelisted_path() {
    local fp="$1"
    case "$fp" in
        "") return 1 ;;
    esac
    # 绝对路径化(脚本可能任意 CWD 调用)
    case "$fp" in
        /*) ;;
        *)  fp="$(cd "$(dirname "$fp")" 2>/dev/null && pwd)/$(basename "$fp")" || fp="$PWD/$fp" ;;
    esac
    # 1. 祖先含 plans/(计划三件套/INDEX/ledger/attest/plan 模板)→ 放行,仅 .md/.json 扩展名
    # [2026-12-03 perf/B-2] 原每级循环各起一次外部 dirname/basename（实测 4 级约 8 次 fork）。
    # fp 在上方已绝对化；绝对路径用参数展开等价替代，相对路径仍走原外部命令兜底。
    local d
    case "$fp" in
        /*) d="${fp%/*}"; [ -n "$d" ] || d="/" ;;
        *)  d="$(dirname "$fp")" ;;
    esac
    while [ "$d" != "/" ] && [ -n "$d" ]; do
        local _dbase
        case "$d" in
            /*) _dbase="${d##*/}" ;;
            *)  _dbase="$(basename "$d")" ;;
        esac
        if [ "$_dbase" = "plans" ]; then
            local ext="${fp##*.}"
            case "$ext" in
                md|json) return 0 ;;
                *)        return 1 ;;  # M-5:其他扩展名(.ts/.py 等)继续走拦截链
            esac
        fi
        d="$(dirname "$d")"
    done
    # 2. .claude/plan-templates/ 与 .zcode/plans/ 与 SKILL_ROOT 自身(全部放行)
    # [2026-09-09 task-v057] 记忆目录白名单:记忆写入是系统指令要求主进程直做
    case "$fp" in
        */.claude/plan-templates/*) return 0 ;;
        */.zcode/plans/*) return 0 ;;
        "$HOME/.zcode/cli/memories/"*) return 0 ;;
        "$SKILL_ROOT"/*|"$SKILL_ROOT") return 0 ;;
    esac
    return 1
}

# allow-direct 标记有效性检查 + ledger 记录
    # [2026-09-07 task-v055] 文件内容=过期时刻(epoch,写入时 now+1800),
    # 有效性 = remain = stamp - now ∈ [0, TTL];原 age=now-stamp 方向反了(恒不放行),已修
    # Why（task-v115 线C）: TTL 语义取舍=bypass 是用户显式裁决的 30 分钟窗口授权，
    # 过期即失效——防止一次「亲为」授权被无限期复用成常设豁免；stamp-now 方向修复
    # （原 now-stamp 使 remain 恒 ≤0 不放行）属行为修复，方向改回后旧数据自然过期无迁移问题。
check_allow_direct() {
    local plan_dir="$1"
    local sid="$2"
    local allow_file="$plan_dir/.allow-direct"
    [ -f "$allow_file" ] || return 1
    local stamp
    stamp="$(cat "$allow_file" 2>/dev/null | tr -cd '0-9')"
    case "$stamp" in ''|*[!0-9]*) return 1 ;; esac
    local now; now="$(date +%s)"
    local remain=$(( stamp - now ))
    if [ "$remain" -ge 0 ] && [ "$remain" -le "$ALLOW_TTL_SECONDS" ]; then
        # ledger 记录
        local ts; ts="$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || echo 1970-01-01T00:00:00Z)"
        local sid_esc; sid_esc="$(printf '%s' "$sid" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | tr '\001-\037' ' ')"
        local file_esc; file_esc="$(printf '%s' "${3:-pretool}" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | tr '\001-\037' ' ')"
        # [2026-09-13 task-v065/T-5 V-14] 与 ledger-append.sh:132 同构 flock:持锁期间计算+追加,
        # 防 check-delegation/allow-direct/ledger-append 三路径并发追加 ledger-delegation.jsonl 交错;
        # PreToolUse 高频路径——flock -w 5 仅竞争时等待,正常立即返回;lockfile 创建失败(无 flock/不可写)走 else fail-open 原语句
        local ledger_file="$plan_dir/$LEDGER_FILE"
        local lock_file="$plan_dir/.ledger_lock"
        if command -v flock >/dev/null 2>&1; then
            ( flock -w 5 9 || exit 0
              printf '{"ts":"%s","event":"bypass","sid":"%s","trigger":"%s","remain_sec":%d}\n' \
                  "$ts" "$sid_esc" "$file_esc" "$remain" >> "$ledger_file"
            ) 9>"$lock_file" 2>/dev/null || true
        else
            printf '{"ts":"%s","event":"bypass","sid":"%s","trigger":"%s","remain_sec":%d}\n' \
                "$ts" "$sid_esc" "$file_esc" "$remain" >> "$ledger_file"
        fi
        return 0
    fi
    return 1
}

# warn 模式注入 + 计数(M-3:warn 走 stdout additionalContext 是注入不是阻断,与原本设计一致)
# [2026-09-07 task-v055-fix-review] M-4:文案不再打印可执行 bypass 命令原文(防模型自助绕过),
#   改为指引用户在终端手动运行(指明脚本名,不含完整 bash 调用)
emit_warn() {
    local sid="$1"
    local file="$2"
    local count_file="/tmp/task-planner-warn-${sid}.count"
    local n; n="$(cat "$count_file" 2>/dev/null || echo 0)"
    case "$n" in ''|*[!0-9]*) n=0 ;; esac
    n=$(( n + 1 ))
    echo "$n" > "$count_file"
    local msg
    msg="[delegation-warn] ⚠️ 主进程直做尝试拦截($(date +%H:%M:%S),本次会话第 ${n} 次): file=${file}
按 SKILL.md 路由表派子代理执行;若属误拦,确认文件路径是否在 plans/ 白名单(.md/.json);
若用户明文请求主进程亲为,请**用户**在主对话确认后运行技能目录下 allow-direct.sh(路径见 scripts/),
on 子命令需要 --confirm-user-requested 参数(同 sid 仅一次;若需同 plan-dir 二次 bypass,加 --force)。
(30 分钟窗口;会被 ledger 记录并在终验展示)"
    printf '{"additionalContext": %s}\n' "$(printf '%s' "$msg" | jq -Rs . 2>/dev/null || printf '"warn"')"
}

# 保护区路径判定（skills/agents/commands/AGENTS.md/cli config/基础设施）
# [2026-10-22 task-videop1-protectfix-001 P4] 供 ④c L0-E 纯执行档直做通道复用；
#   与 ④b mini 档的保护区清单同源（两份清单须同步维护——mini 分支原文不动，避免行为面回归）。
is_protected_path() {
    local fp="$1"
    case "$fp" in
        */.zcode/skills/*|*/.claude/skills/*|*/skills/*|*/.config/opencode/skills/*|*/.agents/skills/*) return 0 ;;
        */.zcode/agents/*|*/.zcode/commands/*|*/.zcode/AGENTS.md|*/.agents/AGENTS.md|*/.zcode/cli/config.json) return 0 ;;
        *docker-compose*|*/.env*|*Dockerfile|*nginx.conf) return 0 ;;
        *package.json|*pyproject.toml|*/.github/*|*/.gitlab-ci.yml|*/.k8s/*|*/k8s/*) return 0 ;;
    esac
    return 1
}

# 机械产物区判定（L0-E 纯执行档直做通道专用）
# [2026-10-22 P4] 只放行「产物落 gitignore 区」的目标：项目根下的 tmp/ output/ .cache/ + git 忽略区。
#   Why 收紧到产物区（而非任意非保护区路径）：L0-E 档的定义即「零仓库受管变更 ∧ 产物全落 gitignore 区」，
#   业务代码写入本就不该出现在 L0-E 计划里（那是档位误标）→ 保持委派门对其 fail-closed，不被 L0-E 旁路。
is_mechanical_artifact_path() {
    local fp="$1"
    local root="$2"
    [ -n "$root" ] || return 1
    case "$fp" in
        "$root/tmp/"*|"$root/output/"*|"$root/.cache/"*) return 0 ;;
    esac
    if git -C "$root" check-ignore -q -- "$fp" 2>/dev/null; then
        return 0
    fi
    return 1
}

# ── pretool 模式 ──────────────────────────────────────────────────────────────
mode_pretool() {
    local file_path="${1:-}"
    local sid="${2:-default}"
    local lines_arg="${3:--}"

    # ① 无活跃计划 → 放行(拦截只在计划执行期生效)
    local cwd="${PWD}"
    local plan_dir
    plan_dir="$(resolve_plan_dir_any "$cwd" 2>/dev/null || true)"
    if [ -z "$plan_dir" ]; then
        exit 0
    fi

    # ② session_id 非空且 ≠ .session-owner → 判定为子代理 → 放行
    # Why（task-v115 线C）: 取舍=只识别「主进程违规直做」，子代理按 sid≠owner 放行而不验其白名单——
    # 子代理本就该在 prompt 授权范围内写文件（22.4a 契约承载），验 owner 之外即误伤全部合法子代理写入。
    # [2026-09-07 task-v055-fix-review] M-2 健壮化:
    #   a) owner 读取走 read_session_owner(首行 + 规范化,防多行注入绕过)
    #   b) owner 缺失/空 → 不放行也不拦截:输出观察模式提示 + 视为主进程继续走白名单链
    #   c) 对比 = 规范化后严格相等
    if [ -n "$sid" ] && [ "$sid" != "default" ]; then
        # [2026-12-03 perf/B-2] 同上归一实现替换；子代理 sid 判定/观察模式 flag 名逐字节不变。
        local sid_norm
        sid_norm="$(_norm_alnum40 "$sid")"
        local owner
        owner="$(read_session_owner "$plan_dir")"
        if [ "$owner" = "NO_OWNER" ] || [ "$owner" = "EMPTY_OWNER" ]; then
            # 降级观察模式:首次交互未写 owner,本轮不放行也不拦截,保留可见痕迹
            # [2026-09-13 task-v068 E3/E4] 会话级节流: observe 注入每会话仅首次, 之后静默
            #   (owner 由 zcode-userpromptsubmit.sh 写入后 observe 分支自然不再触发)
            printf '[check-delegation] .session-owner 缺失/为空(plan=%s) → 观察模式放行\n' "$plan_dir" >&2
            observe_flag="/tmp/task-planner-observe-${sid_norm}.flag"
            if [ ! -f "$observe_flag" ]; then
                emit_owner_observation "$plan_dir" "$sid_norm"
                touch "$observe_flag" 2>/dev/null || true
            fi
            exit 0
        fi
        if [ "$owner" != "$sid_norm" ]; then
            exit 0
        fi
        # owner == sid → 主进程,继续白名单链
    fi

    # ③ 白名单 → 放行
    if is_whitelisted_path "$file_path"; then
        exit 0
    fi

    # ④ trivial: new_string 行数 ≤3 且 >0 → 放行(仅 Edit 场景;Write 不适用)
    if [ "$lines_arg" != "-" ]; then
        case "$lines_arg" in
            ''|*[!0-9]*) ;;
            *) [ "$lines_arg" -ge 1 ] && [ "$lines_arg" -le 3 ] && exit 0 ;;
        esac
    fi

    # ④a [removed M4-fix 2026-10-14] 无活跃计划 trivial 修复前置分支（原 L304-326 死代码）
    # 根因：L252 在 plan_dir 为空时已 exit 0，到达 L304 时 plan_dir 必然非空，
    # 原条件 [ -z "$plan_dir" ] 永远为 false → 分支体永不可达（工作流审计 dwfrun-6e7dca7b M4 确认）
    # ① 的 resolve_plan_dir_any 边界防护由 ① 自身负责，无需下游不可达分支兜底。

    # ④b [2026-09-28 task-v094 T-B4] mini 直做通道: 活跃计划 plan_tier=mini(显式或 auto-tier) ∧ 目标非保护区 → 放行
    #    纪律口径(≤30 行/≤2 文件/单模块/≤15min)由计划 Executor 字段登记(25.3 白名单⑥)+终验 stats 抽查承载;
    #    保护区(§六: skills/agents/commands/AGENTS.md/cli config/基础设施)永不放行 — mini 直做红线
    if [ -f "$plan_dir/task_plan.md" ] && grep -q 'plan_tier: mini' "$plan_dir/task_plan.md" 2>/dev/null; then
        case "$file_path" in
            */.zcode/skills/*) ;;
            */.claude/skills/*) ;;
            */skills/*) ;;
            */.config/opencode/skills/*) ;;
            */.agents/skills/*) ;;
            */.zcode/agents/*) ;;
            */.zcode/commands/*) ;;
            */.zcode/AGENTS.md) ;;
            */.agents/AGENTS.md) ;;
            */.zcode/cli/config.json) ;;
            *docker-compose*|*/.env*|*Dockerfile|*nginx.conf) ;;
            *package.json|*pyproject.toml|*/.github/*|*/.gitlab-ci.yml|*/.k8s/*|*/k8s/*) ;;
            *)
                # [M3-fix 2026-10-14] new_string 行数上限：mini 纪律口径 ≤30 行（与 ④b 注释声明对齐）
                # 不可校验（Write 工具 lines_arg="-" 或非数字）→ 保守放行（保持原行为）
                # >30 行 → 不放行，落到 ⑤⑥ 原链（超 mini 纪律口径须走委派或 allow-direct）
                case "$lines_arg" in
                    ''|-*|*[!0-9]*) exit 0 ;;
                    *) [ "$lines_arg" -le 30 ] && exit 0 ;;
                esac
                ;;
        esac
        # 保护区命中 → 落到 ⑤⑥ 原链
    fi

    # ④c [2026-10-22 task-videop1-protectfix-001 P4] L0-E 纯执行档直做通道
    #   计划头声明 `execution_lane: L0-E`（零仓库受管文件变更 ∧ 仅调用既有 tools/*.py 等既有工具
    #   ∧ 产物全落 gitignore 区 tmp//output/）→ 主进程直做机械产物放行，不强制派子代理
    #   （审计判例 F10：写 tmp/ spec 字面命中 enforce 阻断 → 一条 compose 命令被迫派子代理）。
    #   保护区（skills/agents/commands/AGENTS.md/cli config/基础设施）永不放行——L0-E 红线同 mini 档。
    if [ -f "$plan_dir/task_plan.md" ] && grep -qE 'execution_lane: *L0-E' "$plan_dir/task_plan.md" 2>/dev/null; then
        # 项目根 = <ROOT>/plans/<task-id> → <ROOT>（机械产物区判定用）
        local _proj_root
        _proj_root="$(dirname "$(dirname "$plan_dir")")"
        if ! is_protected_path "$file_path" && is_mechanical_artifact_path "$file_path" "$_proj_root"; then
            exit 0
        fi
        # 保护区命中 / 非机械产物区 → 落到 ⑤⑥ 原链（档位误标时保持 fail-closed）
    fi

    # ⑤ .allow-direct 有效 → 放行 + ledger 记录
    if check_allow_direct "$plan_dir" "$sid" "pretool"; then
        exit 0
    fi

    # ⑥ 到此 = 违规
    local mode; mode="$(get_enforce_mode 2>/dev/null)"
    case "$mode" in
        failopen)
            # m-4: jq 不可用 / config 解析失败 → fail-open 放行 + stderr 记录
            printf '[check-delegation] jq 或 config 异常,fail-open 放行 mode=%s file=%s\n' "$mode" "$file_path" >&2
            exit 0
            ;;
        warn)
            emit_warn "$sid" "$file_path"
            exit 0
            ;;
    esac
    # enforce → exit 2
    exit 2
}

# ── stats 模式辅助:flush 单个 Phase(统一逻辑)─────────────────────────────────
# [2026-09-07 task-v055-fix-review] M-6:flush 逻辑原为 3 份复制(Phase 头分支/## 分支/EOF 分支),
#   且 EOF 分支缺 Handoff 交叉校验、## 分支缺 colon-prefix 剥离——提取为单一函数统一行为:
#   - B-1/M-1:Executor=主进程时 reason 为空 → missing_reason violation;
#     reason 非空但无白名单编号标识(①②③④⑤⑥ 或 白名单1~白名单6)→ self_declared_reason violation;
#     含白名单编号标识 → 已登记,不计 violation(删除旧「用户显式|规划|验收|编排|簿记」关键词
#     字面匹配——该正则会误伤按 Rule 25.3 白名单规范措辞填写的理由,BLOCKER B-1)
#   - 子代理:delegated++ + 复合 Executor 按 + 拆分逐个 Handoff 交叉校验
#   动态作用域写回调用方(mode_stats)局部变量:total/delegated/main_direct_count/pure_exec_count/
#   main_direct_json/violations_json;本函数不得再 local 这六个名字
#   用法: _flush_phase <executor> <reason> <phase_name> <plan_file>
_flush_phase() {
    local exec_norm="$1"
    local reason="$2"
    local phase_name="$3"
    local plan_file="$4"
    total=$(( total + 1 ))
    # [2026-10-22 task-videop1-protectfix-001 P4] 纯执行 S-unit 识别（L0-E 档/纯机械操作）：
    #   Executor 行或其括注理由含 `L0-E` / `纯执行` 标记 → 该 S-unit 属「零仓库受管变更 ∧ 仅调用
    #   既有工具 ∧ 产物落 gitignore 区」的纯执行单元 → 委派率统计权重 0（既不计入分子也不计入分母）。
    #   Why（审计判例 F9/F10）：机械任务被 floor 0.7 回炉、被 enforce exit 2 阻断 → 畸形激励「为凑
    #   委派率而派子代理执行一条命令」。标记载体=计划 Executor 行（主进程登记 L0-E 档）。
    local pure_exec=0
    if [[ "$exec_norm" =~ (L0-E|纯执行) ]] || [[ "$reason" =~ (L0-E|纯执行) ]]; then
        pure_exec=1
    fi
    if [[ "$exec_norm" =~ 主进程 ]]; then
        main_direct_count=$(( main_direct_count + 1 ))
        if [ "$pure_exec" -eq 1 ]; then
            pure_exec_count=$(( pure_exec_count + 1 ))
        fi
        local needs_git=0
        if [[ "$reason" =~ (3行|trivial|≤3行|≤ 3行) ]]; then
            needs_git=1
        fi
        # [2026-09-07 task-v055-fix-review] B-1/M-1:白名单编号标识判定
        # 格式要求(与 SKILL.md 对齐):**Executor:** 主进程（白名单N：<说明>）或（N <说明>）
        local self_declared=0
        local violation_type=""
        if [ "$pure_exec" -eq 1 ]; then
            # [2026-10-22 P4] 纯执行 S-unit：L0-E 标记本身即登记理由 → 免白名单编号要求、不计 violation
            self_declared=0
        elif [ -z "$reason" ]; then
            self_declared=1
            violation_type="missing_reason"
        elif [[ "$reason" =~ (①|②|③|④|⑤|⑥|白名单[1-6]) ]]; then
            self_declared=0   # 白名单编号标识命中 → 已登记,非自我声明
        else
            self_declared=1
            violation_type="self_declared_reason"
        fi
        # 写 main_direct 项
        local obj
        obj="$(printf '{"phase":"%s","executor":"%s","reason":"%s","needs_git_evidence":%s,"self_declared":%s}' \
            "$(printf '%s' "$phase_name" | sed 's/"/\\"/g')" \
            "$(printf '%s' "$exec_norm" | sed 's/"/\\"/g')" \
            "$(printf '%s' "$reason" | sed 's/"/\\"/g')" \
            "$needs_git" \
            "$self_declared")"
        if [ "$main_direct_json" = "[]" ]; then
            main_direct_json="$obj"
        else
            main_direct_json="${main_direct_json},${obj}"
        fi
        if [ "$self_declared" -eq 1 ]; then
            local vo
            vo="$(printf '{"type":"%s","phase":"%s","reason":"%s"}' \
                "$violation_type" \
                "$(printf '%s' "$phase_name" | sed 's/"/\\"/g')" \
                "$(printf '%s' "$reason" | sed 's/"/\\"/g')")"
            if [ "$violations_json" = "[]" ]; then
                violations_json="$vo"
            else
                violations_json="${violations_json},${vo}"
            fi
        fi
    else
        delegated=$(( delegated + 1 ))
        # Handoff 交叉校验(若 Executor 包含子代理类型,该类型应出现在 Handoff 表)
        local type_hint="$exec_norm"
        type_hint="${type_hint#*:}"     # 去 "code-assistant: ..." 的冒号前缀(若有;## 分支此前缺此剥离,M-6 对齐)
        type_hint="${type_hint%%（*}"
        type_hint="${type_hint%%(*}"
        type_hint="$(printf '%s' "$type_hint" | tr -d ' \t')"
        if [ -n "$type_hint" ] && [ "$type_hint" != "主进程" ]; then
            # [2026-09-07 task-v055-fix] 复合Executor按+拆分逐个校验
            # 例:"architect + critic（方案挑刺）" → 按 + 拆成 [architect, critic（方案挑刺）]
            # 每个 token trim 空白后再去括号/空白,然后逐个 grep Handoff 表;任一缺失才计 unverified
            # 用 NUL 分隔 + read -d '' 处理 "a+b" 这种无空白的复合 Executor
            # (tr '+' '\n' 末尾无换行时 read 会把整段当一行,故改 NUL)
            local handoff_found=0
            local missing_tokens=""
            local _tok
            local _tok_norm
            local _first=1
            while IFS= read -r -d '' _tok; do
                # trim 空白 + 去括号/空白(沿用上面同套清理)
                _tok_norm="$(printf '%s' "$_tok" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
                _tok_norm="${_tok_norm%%（*}"
                _tok_norm="${_tok_norm%%(*}"
                _tok_norm="$(printf '%s' "$_tok_norm" | tr -d ' \t')"
                if [ -z "$_tok_norm" ]; then
                    continue
                fi
                if grep -qE "\|[[:space:]]*${_tok_norm}[[:space:]]*\|" "$plan_file" 2>/dev/null; then
                    # 该 token 在 Handoff 表
                    :
                else
                    if [ "$_first" -eq 1 ]; then
                        missing_tokens="$_tok_norm"
                        _first=0
                    else
                        missing_tokens="${missing_tokens},${_tok_norm}"
                    fi
                fi
            done < <(printf '%s\0' "$type_hint" | tr '+' '\0')
            if [ -z "$missing_tokens" ]; then
                handoff_found=1
            fi
            if [ "$handoff_found" -eq 0 ]; then
                delegated=$(( delegated - 1 ))
                local vo
                vo="$(printf '{"type":"unverified_delegation","phase":"%s","executor":"%s","reason":"Executor 含未登记子代理类型:%s"}' \
                    "$(printf '%s' "$phase_name" | sed 's/"/\\"/g')" \
                    "$(printf '%s' "$exec_norm" | sed 's/"/\\"/g')" \
                    "$missing_tokens")"
                if [ "$violations_json" = "[]" ]; then
                    violations_json="$vo"
                else
                    violations_json="${violations_json},${vo}"
                fi
            fi
        fi
    fi
}

# ── stats 模式(去口供化委派率统计)────────────────────────────────────────
mode_stats() {
    local plan_dir="${1:-}"
    if [ -z "$plan_dir" ] || [ ! -d "$plan_dir" ]; then
        printf '{"error":"plan_dir_not_found","path":"%s"}\n' "$plan_dir"
        exit 1
    fi
    local plan_file="$plan_dir/task_plan.md"
    if [ ! -f "$plan_file" ]; then
        printf '{"error":"task_plan_missing","plan_dir":"%s"}\n' "$plan_dir"
        exit 1
    fi

    # 解析 Phases 段:状态机扫描 ### Phase N: ... **Status:** ... **Executor:** ...
    # 不用 gawk /start/,/end/(已知 gawk 5.2 bug)
    local total=0
    local delegated=0
    local main_direct_count=0
    # [2026-10-22 P4] 纯执行 S-unit 计数（委派率权重 0 的分母扣减项）
    local pure_exec_count=0
    local violations_json="[]"
    local main_direct_json="[]"

    # 读取整个文件(中小文件,直接载入;B-2 容忍 O(n))
    # 用 mktemp + 命名 pipe 方式避免 here-string while 死循环
    local tmp_plan
    tmp_plan="$(mktemp)"
    trap 'rm -f "$tmp_plan" 2>/dev/null' RETURN
    cat "$plan_file" 2>/dev/null > "$tmp_plan"

    # 状态机扫描 Phase 块
    local in_phase=0
    local current_executor=""
    local current_reason=""
    local current_phase_name=""
    local phase_buf=""
    local line
    while IFS= read -r line; do
        # Phase 头
        if [[ "$line" =~ ^###[[:space:]]*Phase[[:space:]]+([^:]+):[[:space:]]*(.*) ]]; then
            # [2026-09-07 task-v055] BASH_REMATCH 必须在 flush 之前立即捕获:
            # flush 块内含 [[ =~ ]] 匹配会重置 BASH_REMATCH,顺序反了会导致 phase_name 为空
            local _r1="${BASH_REMATCH[1]:-}"
            local _r2="${BASH_REMATCH[2]:-}"
            # flush 上一 Phase(M-6:统一走 _flush_phase)
            if [ "$in_phase" -eq 1 ]; then
                _flush_phase "$current_executor" "$current_reason" "$current_phase_name" "$plan_file"
            fi
            # 开始新 Phase
            in_phase=1
            current_executor=""
            current_reason=""
            current_phase_name="${_r1} ${_r2}"
            current_phase_name="${current_phase_name%% }"
            phase_buf=""
            continue
        fi
        if [ "$in_phase" -eq 1 ]; then
            # Phase 块结束:遇到 ## 顶层章节或 ### 非 Phase 开头(防 Plan 末尾丢 Phase)
            if [[ "$line" =~ ^##[[:space:]] ]]; then
                # flush 当前 Phase(Phase 3 后立即 ## 段时,末尾不 flush 会丢 Phase)
                # [2026-09-07 task-v055-fix-review] M-6:统一走 _flush_phase(补 colon-prefix 剥离对齐)
                _flush_phase "$current_executor" "$current_reason" "$current_phase_name" "$plan_file"
                in_phase=0
                continue
            fi
            if [[ "$line" =~ \*\*Status:\*\*[[:space:]]*(.+)$ ]]; then
                continue
            fi
            if [[ "$line" =~ \*\*Executor:\*\*[[:space:]]*(.+)$ ]]; then
                current_executor="${BASH_REMATCH[1]:-}"
                # 提取括号内例外理由
                if [[ "$current_executor" =~ （(.+)） ]]; then
                    current_reason="${BASH_REMATCH[1]:-}"
                elif [[ "$current_executor" =~ \((.+)\) ]]; then
                    current_reason="${BASH_REMATCH[1]:-}"
                fi
                continue
            fi
        fi
    done < "$tmp_plan"
    rm -f "$tmp_plan" 2>/dev/null
    trap - RETURN
    # flush 最后一个 Phase
    # [2026-09-07 task-v055-fix-review] M-6:EOF 分支补 Handoff 交叉校验(统一走 _flush_phase)
    if [ "$in_phase" -eq 1 ]; then
        _flush_phase "$current_executor" "$current_reason" "$current_phase_name" "$plan_file"
    fi

    # 委派率 = delegated / (delegated + main_direct_count - pure_exec_count)
    # 全部主进程直做均算入分母(含白名单内例外),与 Rule 25.4 一致
    # [2026-10-22 task-videop1-protectfix-001 P4] 纯执行 S-unit（L0-E 档）权重 0——既不计入分子也不计入分母。
    #   Why 排除出分母（而非「计入分母不计入分子」）：后者会拉低委派率，与「机械操作免强制派子代理/
    #   免终验回炉」的豁免意图方向相反（审计判例 F9）。分母为 0（整批皆纯执行 S-unit）→ 无委派义务
    #   → rate=1.000 视为达标，避免 floor 误判回炉；无纯执行单元时行为与改前逐字节一致。
    local denom=$(( delegated + main_direct_count - pure_exec_count ))
    [ "$denom" -lt 0 ] && denom=0
    local rate
    if [ "$denom" -lt 1 ]; then
        if [ "$pure_exec_count" -ge 1 ]; then
            rate="1.000"
        else
            denom=1
            rate="$(awk -v d="$delegated" -v de="$denom" 'BEGIN{printf "%.3f", d/de}')"
        fi
    else
        rate="$(awk -v d="$delegated" -v de="$denom" 'BEGIN{printf "%.3f", d/de}')"
    fi

    # verdict
    local verdict="ok"
    [ "$violations_json" != "[]" ] && verdict="violation"

    # violations_json / main_direct_json 包裹成数组
    [ -z "$main_direct_json" ] && main_direct_json="[]"
    [ "$main_direct_json" != "[]" ] && main_direct_json="[$main_direct_json]"
    [ -z "$violations_json" ] && violations_json="[]"
    [ "$violations_json" != "[]" ] && violations_json="[$violations_json]"

    printf '{"phases_total":%d,"phases_delegated":%d,"main_direct_count":%d,"delegation_rate":%s,"main_direct":%s,"violations":%s,"verdict":"%s"}\n' \
        "$total" "$delegated" "$main_direct_count" "$rate" "$main_direct_json" "$violations_json" "$verdict"

    if [ "$verdict" = "violation" ]; then
        exit 1
    fi
    exit 0
}

# ── 入口 ─────────────────────────────────────────────────────────────────────
main() {
    local mode="${1:-}"
    case "$mode" in
        pretool)
            shift
            mode_pretool "$@"
            ;;
        stats)
            shift
            mode_stats "$@"
            ;;
        -h|--help|"")
            cat <<EOF
Usage: $0 <mode> [args]
  pretool <file_path> [session_id] [new_string_lines]
  stats <plan-dir>
EOF
            exit 0
            ;;
        *)
            printf '{"error":"unknown_mode","mode":"%s"}\n' "$mode" >&2
            exit 2
            ;;
    esac
}

main "$@"