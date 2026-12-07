#!/bin/bash
# [2026-09-04] 新增 5 文件存在性复核（Rule 19.5 配套），缺失/空文件 exit 1
# [2026-09-13 task-v067] 第 6 文件 knowledge-brief.md 纳入建立/复核（5 文件→6 文件）
# [task-perf-opt 2026-10-13 Change #1/#7] trivial 代码修复档：TASK_AUTO_TIER=1 ∧ TASK_SCOPE_FILES=1 ∧
#   TASK_SCOPE_MODULES=1 ∧ TASK_EST_MINUTES≤15 ∧ TASK_EST_LINES≤3 ∧ TASK_SCOPE_FILE_LIST 唯 1 个代码文件
#   （.sh/.ts/.cjs/.js/.py/.json）→ auto-tier 第四条件命中 mini+L0（TRIVIAL_CODE_TIER=1），
#   且 7 计划文件缩减为 3（task_plan/progress/verification），user-session-log.md 改按需创建。
# Initialize planning files for a new session
# Usage: ./init-session.sh [project-name] [template-type] [plan-tier]  (tier: mini, env TASK_PLAN_TIER 亦可, task-v086 Rule 38.2)
#        bash init-session.sh --list [--project]  列出可用模板(内置 14 variant+项目目录 *-type.md+当前默认项), 不创建文件
#        默认模板: 项目 plan-templates/default 文件(内容=模板名) > env TASK_TEMPLATE_DEFAULT > 缺省 general (task-v086 S6)
#
# Template priority (per-file):
#   1. {project}/.claude/plan-templates/{filename}   (project-level, optional)
#   2. ~/.zcode/skills/task-planner/templates/{filename}    (built-in fallback)
#
# Path resolution: look for .claude/plan-templates/ by traversing upward from CWD

set -e

# [2026-09-21 task-v086 S6] --list 子命令: 输出当前可用模板清单(内置 variant+项目/用户目录 *-type.md+当前默认项),
# 不创建任何文件, 无需 plans/<task-id> CWD 守卫, 直接 exit 0
# [2026-11-25 task-json-template P3] JSON 原生模板切主:
#   What: 清单并入 templates/json/<type>.template.json（去后缀即类型名），附加 [json]/[legacy] 来源列；
#         旧 "  <type> (built-in)/(project)" 前缀与 "[default]" 行逐字保留（selftest PT-23 断言依赖）。
#   Why: 用户批准「JSON 原生模板 + 结构化勾选」，规划者须能从 --list 直接辨认 JSON/legacy 两类来源。
# [2026-11-27 task-tplsys-systematic-correction R3/R5] 三层发现+ZCode-first:
#   What: --list 扫描 项目(.zcode优先/.claude compat fallback) → 用户(~/.zcode/plan-templates) → 内置；
#         标签严格为 (project)/(user)/(built-in)，并保留 [json]/[legacy] 来源标记（JSON-first 不回退）。
#   Why: R3/R5 要求三层优先级同口径，且 .claude 仅 compat fallback、不作 ZCode 默认优先路径。
LIST_TEMPLATES=0
for a in "$@"; do [ "$a" = "--list" ] && LIST_TEMPLATES=1; done
if [ "$LIST_TEMPLATES" = 1 ]; then
    _sdir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    _bvd="$_sdir/../templates/variant"
    _jdir="$_sdir/../templates/json"
    _agent_home_name="${TASK_PLANNER_AGENT_HOME:-.zcode}"
    _user_tpl_dir="${TASK_PLANNER_USER_TEMPLATES_DIR:-$HOME/${_agent_home_name}/plan-templates}"
    _list_pdir=""
    _d="$(pwd)"
    while [ "$_d" != "/" ]; do
        if [ -d "$_d/${_agent_home_name}/plan-templates" ]; then _list_pdir="$_d/${_agent_home_name}/plan-templates"; break; fi
        # 兼容: ZCode 场景优先 .zcode, .claude 仅作次级 compat fallback（不作为默认优先路径）
        if [ "$_agent_home_name" = ".zcode" ] && [ -d "$_d/.claude/plan-templates" ]; then _list_pdir="$_d/.claude/plan-templates"; break; fi
        _d="$(dirname "$_d")"
    done
    _list_udir=""
    [ -d "$_user_tpl_dir" ] && _list_udir="$_user_tpl_dir"
    _def=""
    _def_src=""
    if [ -n "$_list_pdir" ] && [ -f "$_list_pdir/default" ]; then
        _def="$(head -n1 "$_list_pdir/default" 2>/dev/null | tr -d '[:space:]')"
        [ -n "$_def" ] && _def_src="project"
    fi
    if [ -z "$_def" ] && [ -n "$_list_udir" ] && [ -f "$_list_udir/default" ]; then
        _def="$(head -n1 "$_list_udir/default" 2>/dev/null | tr -d '[:space:]')"
        [ -n "$_def" ] && _def_src="user"
    fi
    if [ -z "$_def" ] && [ -n "${TASK_TEMPLATE_DEFAULT:-}" ]; then
        _def="${TASK_TEMPLATE_DEFAULT}"; _def_src="env"
    fi
    echo "Available templates (task-v086 S6 --list, precedence: project > user > built-in):"
    # general + JSON 模板 + legacy variant + 项目/用户 *-type.md + 项目/用户 *.template.json，去重排序
    # (Rule 34.1 单一事实源=模板目录；三层发现顺序=project>user>built-in)
    _all_types="$({
        printf '%s\n' general
        ls "$_jdir"/*.template.json 2>/dev/null | sed 's/.*\///;s/\.template\.json$//'
        ls "$_bvd"/*-type.md 2>/dev/null | sed 's/.*\///;s/-type\.md$//'
        if [ -n "$_list_pdir" ]; then
            ls "$_list_pdir"/*-type.md 2>/dev/null | sed 's/.*\///;s/-type\.md$//'
            # [2026-11-25 task-json-template-recommend] 项目级 JSON 权威源并入清单（根目录 + json/ 子目录两种落位）
            ls "$_list_pdir"/*.template.json 2>/dev/null | sed 's/.*\///;s/\.template\.json$//'
            ls "$_list_pdir"/json/*.template.json 2>/dev/null | sed 's/.*\///;s/\.template\.json$//'
        fi
        if [ -n "$_list_udir" ]; then
            ls "$_list_udir"/*-type.md 2>/dev/null | sed 's/.*\///;s/-type\.md$//'
            ls "$_list_udir"/*.template.json 2>/dev/null | sed 's/.*\///;s/\.template\.json$//'
            ls "$_list_udir"/json/*.template.json 2>/dev/null | sed 's/.*\///;s/\.template\.json$//'
        fi
    } | sed '/^$/d' | sort -u)"
    for _t in $_all_types; do
        _origin="built-in"
        _source="legacy"
        # 来源判定按发现优先级 project > user > built-in（与路由同口径）
        _has_pjson=0; _has_ujson=0; _has_bjson=0
        [ -n "$_list_pdir" ] && { [ -f "$_list_pdir/$_t.template.json" ] || [ -f "$_list_pdir/json/$_t.template.json" ]; } && _has_pjson=1
        [ -n "$_list_udir" ] && { [ -f "$_list_udir/$_t.template.json" ] || [ -f "$_list_udir/json/$_t.template.json" ]; } && _has_ujson=1
        { [ -f "$_jdir/$_t.template.json" ] || { [ "$_t" = "general" ] && [ -f "$_jdir/task_plan.template.json" ]; }; } && _has_bjson=1
        _has_pmd=0; _has_umd=0; _has_bmd=0
        [ -n "$_list_pdir" ] && [ -f "$_list_pdir/$_t-type.md" ] && _has_pmd=1
        [ -n "$_list_udir" ] && [ -f "$_list_udir/$_t-type.md" ] && _has_umd=1
        [ -f "$_bvd/$_t-type.md" ] && _has_bmd=1
        # origin = 最高优先级命中层；source = 该层是否为 JSON（JSON-first 可见性保留）
        if [ "$_has_pjson" -eq 1 ] || [ "$_has_pmd" -eq 1 ]; then
            _origin="project"
            if [ "$_has_pjson" -eq 1 ]; then _source="json"; else _source="legacy"; fi
        elif [ "$_has_ujson" -eq 1 ] || [ "$_has_umd" -eq 1 ]; then
            _origin="user"
            if [ "$_has_ujson" -eq 1 ]; then _source="json"; else _source="legacy"; fi
        else
            _origin="built-in"
            if [ "$_has_bjson" -eq 1 ]; then _source="json"; else _source="legacy"; fi
        fi
        echo "  $_t ($_origin) [$_source]"
    done
    [ -n "$_def" ] && echo "[default] $_def${_def_src:+ ($_def_src)}" || echo "[default] general"
    exit 0
fi

# 2026-09-06 task-v053: CWD 守卫 — 原 PLAN_ROOT="$(cd .. && pwd)" 无校验,在非 plans/<task-id>/ 目录运行会把模板写进任意目录并向 ${PLAN_ROOT}/.active_plan(可能为根目录)写指针(实测 /tmp 运行 PLAN_ROOT 解析为 /)
if [ "$(basename "$(dirname "$(pwd)")")" != "plans" ]; then
    echo "[init] ERROR: 必须在 plans/<task-id>/ 目录下运行(当前目录: $(pwd),父目录: $(dirname "$(pwd)"))" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILTIN_TEMPLATES="${SCRIPT_DIR}/../templates"  # <platform-home>/skills/task-planner/templates/ (由安装位置派生, 平台无关)
# [2026-12-03 S44 task-gate-fix-20261203-e] 条15 拆分：渲染/注入辅助函数迁入 lib/is-render-inject.sh
IS_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
. "$IS_LIB_DIR/is-render-inject.sh"

# [2026-11-27 task-tplsys-systematic-correction R3/R5] Agent-aware 模板目录：
# What: env TASK_PLANNER_USER_TEMPLATES_DIR 覆盖用户级目录，默认 ~/.zcode/plan-templates；
#       env TASK_PLANNER_AGENT_HOME 默认 .zcode（决定项目/用户目录名）。
# Why: ZCode-first 三层发现（项目→用户→内置），.claude 仅 compat fallback，不作为默认优先路径。
AGENT_HOME_NAME="${TASK_PLANNER_AGENT_HOME:-.zcode}"
USER_TEMPLATE_DIR="${TASK_PLANNER_USER_TEMPLATES_DIR:-$HOME/${AGENT_HOME_NAME}/plan-templates}"

# Find project-level templates: traverse upward from CWD.
# Precedence at each level (ZCode): .zcode/plan-templates first; .claude/plan-templates only as compat fallback.
find_project_templates() {
    local dir="$(pwd)"
    while [ "$dir" != "/" ]; do
        if [ -d "$dir/${AGENT_HOME_NAME}/plan-templates" ]; then
            echo "$dir/${AGENT_HOME_NAME}/plan-templates"
            return 0
        fi
        # 兼容: ZCode 场景下 .claude 仅作次级 compat fallback（不作为默认优先路径）
        if [ "$AGENT_HOME_NAME" = ".zcode" ] && [ -d "$dir/.claude/plan-templates" ]; then
            echo "$dir/.claude/plan-templates"
            return 0
        fi
        dir="$(dirname "$dir")"
    done
    return 1
}

# Find user-level templates directory for current agent (if exists).
find_user_templates() {
    if [ -d "$USER_TEMPLATE_DIR" ]; then
        echo "$USER_TEMPLATE_DIR"
        return 0
    fi
    return 1
}

# Resolve first matching path for a template file by precedence: project -> user -> built-in.
# Usage: resolve_template_path <filename>
resolve_template_path() {
    local filename="$1"
    local project_templates user_templates
    if project_templates=$(find_project_templates) && [ -f "$project_templates/$filename" ]; then
        echo "$project_templates/$filename"; return 0
    fi
    if user_templates=$(find_user_templates) && [ -f "$user_templates/$filename" ]; then
        echo "$user_templates/$filename"; return 0
    fi
    if [ -f "$BUILTIN_TEMPLATES/$filename" ]; then
        echo "$BUILTIN_TEMPLATES/$filename"; return 0
    fi
    return 1
}

# [2026-11-26 task-spec-consumption-chain S5] 项目根探测（供 spec-scan --project-root 使用）:
# What: 自 CWD 向上找首个含 AGENTS.md / CLAUDE.md / .git（文件或目录皆可，worktree 的 .git 是文件）的目录。
# Why: spec-scan 的六源采集需以真实项目根为基准；不带 --project-root 时 planctl 自行推断，
#       但 init 侧显式传参可与 planctl 的 _spec_infer_project_root 同一口径且可留痕。
find_project_root() {
    local dir="$(pwd)"
    while [ "$dir" != "/" ]; do
        if [ -f "$dir/AGENTS.md" ] || [ -f "$dir/CLAUDE.md" ] || [ -e "$dir/.git" ]; then
            echo "$dir"
            return 0
        fi
        dir="$(dirname "$dir")"
    done
    return 1
}

# Copy a template file by precedence: project-level > user-level > built-in
# Usage: copy_template <filename>
copy_template() {
    local filename="$1"
    local project_templates user_templates

    if project_templates=$(find_project_templates) && [ -f "$project_templates/$filename" ]; then
        cp "$project_templates/$filename" "$filename"
        echo "  └─ $filename (project-level)"
    elif user_templates=$(find_user_templates) && [ -f "$user_templates/$filename" ]; then
        cp "$user_templates/$filename" "$filename"
        echo "  └─ $filename (user-level)"
    elif [ -f "$BUILTIN_TEMPLATES/$filename" ]; then
        cp "$BUILTIN_TEMPLATES/$filename" "$filename"
        echo "  └─ $filename (built-in)"
    else
        echo "  └─ $filename: no template found, skipping"
        return 1
    fi
}


# [2026-09-15 task-v074 P4-S1] 1) TEMPLATE_TYPE 位置参数为空时兜底 env TASK_TEMPLATE_TYPE
#    (消 SKILL.md:505 "自动路由"语义漂移——SKILL 描述与实现一致化) # 2026-10-08 task-v149 行号锚对齐实态（D10）
#    2026-10-11 task-v170 S10f Rule 45 锚校准: 原锚 :505 已失真（"自动路由" 字样在当前 SKILL.md 全文 0 命中）；
#    该注释想指向的「模板类型选取由 init-session.sh 自动处理」描述现值 = SKILL.md:60（「模板优先级（由 init-session.sh 自动处理，无需手动干预）」），锚 :505→:60
#    2) VALID_TYPES 改为从 $BUILTIN_TEMPLATES/variant/*-type.md 动态派生 + general 兜底
#    (Rule 34.1 单一事实源=模板目录, 与 check-template-type.sh 同源原则; 原行为保留:
#     未知/缺失类型 WARNING 回退 generic task_plan.md)
PROJECT_NAME="${1:-project}"
TEMPLATE_TYPE="${2:-${TASK_TEMPLATE_TYPE:-}}"   # positional first, env fallback
# [2026-11-26 task-spec-consumption-chain S5] 显式/项目级模板选择标记：只用于「轻量档 JSON 权威源
# 不得覆盖已选模板」与「无显式 tier 时标准档模板不被自动判为 mini」两处；不参与档位自动判定本身。
_TEMPLATE_SELECTED=0
if [ -n "$TEMPLATE_TYPE" ]; then _TEMPLATE_SELECTED=1; fi
_PROJECT_TEMPLATE_SELECTED=0
# [2026-09-20 task-v086 P2-S2 Rule 38.2] 第 3 位置参或 env TASK_PLAN_TIER=mini（tier 路由，
#   与 template_type 正交；38.4 非 mini 零影响铁律）
# [2026-09-27 task-v091 S22 A-1 Rule 38.6] 缺省契约改写（36.4 清单①登记）：
#   原「缺省=现状行为逐字节不变」→「四条件全命中（env TASK_AUTO_TIER=1 提交体量事实且
#   预估 ≤15min ∧ scope_files ≤2 ∧ 单模块 ∧ ④排除未命中）且未显式指定 tier 时自动 mini」；
#   无 TASK_AUTO_TIER=1 输入的调用路径仍与 task-v091 前逐字节一致
PLAN_TIER="${3:-${TASK_PLAN_TIER:-}}"
# S5: 区分「调用方显式指定档位」与「缺省/自动 mini」——仅用于 JSON 档位推导与模板同源判定。
_TIER_EXPLICIT=0
if [ -n "$PLAN_TIER" ]; then _TIER_EXPLICIT=1; fi
# [2026-12-02 task-tpi-p0-fixes] 显式 tier 规范化：保留 l0-lite 一等档位，不静默映射 standard；未知值 WARN。
if [ -n "$PLAN_TIER" ]; then
    case "$PLAN_TIER" in
      mini) PLAN_TIER="mini" ;;
      l0-lite|l0|trivial) PLAN_TIER="l0-lite" ;;
      standard|full) PLAN_TIER="standard" ;;
      *)
        echo "[init] WARN: 未知 PLAN_TIER='${PLAN_TIER}'，回落 standard（显式支持: mini|l0-lite|l0|trivial|standard|full）；请显式传入合法 tier" >&2
        PLAN_TIER="standard"
        ;;
    esac
fi
# [2026-09-21 task-v086 S6] 复制源命中项目级自造模板=1 (frontmatter 插入判定用)
PROJECT_TPL_USED=0
# [2026-09-27 task-v091 S22 A-1] auto-tier 四条件判定（Rule 38.6；慢源 R16=忘传 tier 即落
#   419 行 general 重档）。主进程调用前以 env 提交任务体量事实（三体量条件为派发前模型估计、
#   ④排除同为模型自判——提案质量风险披露），脚本侧机器闸门：四条件全过且未显式指定 tier
#   才自动降 mini；任一不过/输入缺失/非法 → 保持缺省档（fail-safe，兼容 38.4 非 mini 零影响
#   铁律：无 TASK_AUTO_TIER=1 的调用零影响）。显式优先：第 3 位置参 > env TASK_PLAN_TIER >
#   自动判定（显式声明任何档位时本块不参与，auto_tier 不覆盖显式值）。
#   ④排除语义：目标命中保护区（§六 skills/agents/commands/AGENTS.md）、Rule 36 技能修改类、
#   D6 高危类（schema/基础设施/破坏性操作）→ 禁止自动降 mini（显式指定 mini 仍可）。
AUTO_TIER_FIRED=0
# [task-perf-opt 2026-10-13 Change #1] TRIVIAL_CODE_TIER：trivial 代码修复档标记（第四条件分支命中时置 1）。
# 与既有 AUTO_TIER_FIRED 正交：AUTO_TIER_FIRED 记「自动降 mini」事实（终验 AUTO-TIER 复核段消费锚），
# TRIVIAL_CODE_TIER 记「trivial 代码修复」子类（Change #7 三文件缩减 + L0 通道强制共用同一条件，
# 条件口径与本块第四分支逐字一致，避免两处判定漂移）。
TRIVIAL_CODE_TIER=0
_s22_uint() { case "$1" in ''|*[!0-9]*) return 1 ;; *) return 0 ;; esac; }
# trivial 代码修复判定（Change #1 第四条件）：TASK_SCOPE_FILE_LIST 逗号分隔文件名列表中
# 唯 1 个文件 ∧ 该文件匹配代码扩展名（.sh/.ts/.cjs/.js/.py/.json）。
# 主进程在调用 init-session.sh 前以 env 提交 TASK_SCOPE_FILE_LIST（从用户指令解析的 scope 文件列表）
# 与 TASK_EST_LINES（预估变更行数）；未设置/非法 → 本判定=0，fail-safe 落既有四条件/缺省档。
_trivial_code=0
if [ "${TASK_SCOPE_FILES:-}" = "1" ] && [ "${TASK_SCOPE_MODULES:-}" = "1" ] \
   && _s22_uint "${TASK_EST_MINUTES:-}" && [ "${TASK_EST_MINUTES}" -le 15 ] \
   && _s22_uint "${TASK_EST_LINES:-}" && [ "${TASK_EST_LINES}" -le 3 ] \
   && [ -n "${TASK_SCOPE_FILE_LIST:-}" ]; then
    _t_nfiles="$(printf '%s' "${TASK_SCOPE_FILE_LIST}" | awk -F',' '{print NF}')"
    if [ "${_t_nfiles:-0}" = "1" ]; then
        _t_fname="$(printf '%s' "${TASK_SCOPE_FILE_LIST}" | tr -d '[:space:]')"
        case "$_t_fname" in
            *.sh|*.ts|*.cjs|*.js|*.py|*.json) _trivial_code=1 ;;
        esac
    fi
    # [H2-fix 2026-10-14] 保护区路径检查：扩展名命中 ≠ trivial 可放行。
    # 宪法 §11.5 条件4 明确要求「非保护区文件」，此处机器化该前提：
    # 镜像 check-delegation.sh:332-345 保护区 case 列表，保护区路径命中则强制 _trivial_code=0，
    # 防止 trivial 档将保护区文件（~/.zcode/skills/ 下脚本、package.json 等基础设施）路由到 L0 薄验证通道。
    if [ "${_trivial_code:-0}" = "1" ]; then
        case "$_t_fname" in
            */.zcode/skills/*|*/.zcode/agents/*|*/.zcode/commands/*|*/.zcode/AGENTS.md|*/.zcode/cli/*)
                _trivial_code=0 ;;
            */.claude/skills/*|*/.agents/skills/*|*/.agents/AGENTS.md|*/.agents/agents/*|*/.agents/commands/*|*/.config/opencode/*)
                _trivial_code=0 ;;
            skills/*|*/skills/*|agents/*|*/agents/*)
                _trivial_code=0 ;;
            *package.json|*pyproject.toml|*/.github/*|*/.gitlab-ci.yml|*/k8s/*)
                _trivial_code=0 ;;
            *docker-compose*|*/.env*|*Dockerfile|*nginx.conf)
                _trivial_code=0 ;;
        esac
        [ "${_trivial_code}" = "0" ] && echo "[init] trivial 代码修复档：文件 ${_t_fname} 命中保护区（§六/§11.5 条件4），强制不降档"
    fi
fi

# [task-perf-default-mini 2026-11-24] 分级缺省=mini（用户裁决：默认简单 SOP、运行时间升级、不做主观判断）。
# What: 无显式 tier 时一律 mini；唯一例外=④排除（TASK_TIER_EXCLUDE=1：保护区/Rule 36 技能修改/D6 高危，
#       宪法 §六 硬红线，属安全规则非主观判断）与 TASK_AUTO_TIER=0 逃生门（恢复旧 standard 缺省）。
# Why: 原四条件/纯文档判定依赖 env 体量事实，全仓无调用方提交 → 机制从未触发（11-23 判例）；词面推断
#       （.plan_scope 方案）被用户裁决否弃——推断本身即主观判断。缺省 mini 后升级由 zcode-posttooluse
#       hook 按运行时间自动执行（plan_tier→standard 检查面全链恢复），判定依据=客观时间。
# 原行为: 四条件(≤2文件/单模块/≤15min)+trivial 代码档+纯文档档(≤5)逐级判断，全不过→standard。
# [保留说明 2026-11-24] `_trivial_code` 判定块（:602-637）保留：grep 实证 TRIVIAL_CODE_TIER 仍被下游
#   :805/:889/:936/:1044/:1099/:1110 消费（3 文件缩减 + lane-detect --trivial 传参），故降级判定不再由
#   trivial 决定档位，但保留子类标记；`_pure_doc` 仅被下方旧 tier 分支消费、全仓无其他调用方，随旧分支移除。
if [ -z "$PLAN_TIER" ]; then
    if [ "${TASK_AUTO_TIER:-1}" = "1" ] && [ "${TASK_TIER_EXCLUDE:-}" != "1" ]; then
        PLAN_TIER="mini"
        AUTO_TIER_FIRED=1
        # [task-perf-default-mini 2026-11-24] trivial 子类标记保留（消费者同上），仅影响文件集/lane 增强，
        # 不再参与档位判定：档位缺省已统一 mini，避免旧「单文件代码」主观闸门继续左右 SOP。
        if [ "$_trivial_code" = "1" ]; then
            TRIVIAL_CODE_TIER=1
        fi
        echo "[init] 缺省轻量档 mini（task-perf-default-mini：默认简单 SOP；运行超时由 hook 自动升级 standard，检查面随之恢复）"
    else
        echo "[init] 保持 standard 缺省（TASK_AUTO_TIER=0 逃生门 或 ④排除命中：保护区/技能修改/D6）"
    fi
fi
DATE=$(date +%Y-%m-%d)

echo "Initializing planning files for: $PROJECT_NAME"

# Template type routing (Rule 16, v2.2.1 + Rule 34.1 动态派生): task_plan selected by template_type
# Usage: ./init-session.sh [project-name] [template-type] | TASK_TEMPLATE_TYPE=<type> ./init-session.sh [project-name]
# [2026-09-15 task-v074 P4-S1] 白名单动态派生: general + ls $BUILTIN_TEMPLATES/variant/*-type.md 去后缀
#    (与 check-template-type.sh 同源自模板目录, 消除硬编码 12 类清单副本)
# [2026-11-25 task-json-template P3] JSON 原生模板切主:
#   What: 白名单 = general + json/*.template.json(去后缀) + variant/*-type.md + 项目/用户 *-type.md + 项目/用户 *.template.json，去重排序；
#         命中 JSON → JSON_TEMPLATE_ABS 记绝对路径，MD 骨架仍取 legacy variant（无则通用 task_plan.md），
#         仅作首轮渲染前的人读临时视图；未知类型 warning 回落 general（JSON general 存在则作权威源）。
#   Why: 用户批准「JSON 原生模板 + 结构化勾选」，反对把整份 MD 读入 JSON 再吐出；JSON 是权威源，
#         MD 骨架正文不得进入 plan-state.json（planctl init 接线见下方）。
# [2026-11-27 task-tplsys-systematic-correction R3/R5] 三层发现+ZCode-first:
#   发现/覆盖顺序 项目(.zcode优先/.claude compat fallback) → 用户(~/.zcode/plan-templates) → 内置；
#   白名单/默认/default 同口径；JSON-first 保留（不得回退纯 MD 路由）。
JSON_DIR="${BUILTIN_TEMPLATES}/json"
JSON_TEMPLATE_ABS=""
# 轻量档集合与下方 planctl init 的 _json_init_tier 判定保持同源（mini|l0-lite|l0|trivial → 轻量档）
_LIGHT_TIER=0
case "${PLAN_TIER:-}" in mini|l0-lite|l0|trivial) _LIGHT_TIER=1 ;; esac
# 通用 JSON 模板兼容两种落盘命名：canonical general.template.json 与早期 task_plan.template.json
#（catalog to-json 首轮产物为后者，2026-11-25 实测同仓并存；两者都按 general 权威源消费）。
_GENERAL_JSON=""
for _cand in general task_plan; do
    if [ -f "${JSON_DIR}/${_cand}.template.json" ]; then
        _GENERAL_JSON="${JSON_DIR}/${_cand}.template.json"
        break
    fi
done
VARIANTS_DIR="${BUILTIN_TEMPLATES}/variant"
_json_types="$(ls "$JSON_DIR"/*.template.json 2>/dev/null | sed 's/.*\///;s/\.template\.json$//' | tr '\n' ' ')"
_variant_types="$(ls "$VARIANTS_DIR"/*-type.md 2>/dev/null | sed 's/.*\///;s/-type\.md$//' | tr '\n' ' ')"
# [2026-09-21 task-v086 S6] 项目 plan-templates 目录内的 *-type.md(去后缀)并入合法类型集合;
# [2026-11-27 R3/R5] 用户级 plan-templates 同并入白名单；发现顺序 项目→用户→内置。
PDIR_RESOLVED="$(find_project_templates || true)"
UDIR_RESOLVED="$(find_user_templates || true)"
_pextra=""; _uextra=""; _pjson_types=""; _ujson_types=""
if [ -n "$PDIR_RESOLVED" ]; then
    _pextra="$(ls "$PDIR_RESOLVED"/*-type.md 2>/dev/null | sed 's/.*\///;s/-type\.md$//' | tr '\n' ' ')"
    # [2026-11-25 task-json-template-recommend] 项目级 JSON 权威源类型入白名单（根目录 + json/ 子目录两种落位）；
    _pjson_types="$({ ls "$PDIR_RESOLVED"/*.template.json 2>/dev/null; ls "$PDIR_RESOLVED"/json/*.template.json 2>/dev/null; } | sed 's/.*\///;s/\.template\.json$//' | sed '/^task_plan$/d' | sort -u | tr '\n' ' ')"
fi
if [ -n "$UDIR_RESOLVED" ]; then
    _uextra="$(ls "$UDIR_RESOLVED"/*-type.md 2>/dev/null | sed 's/.*\///;s/-type\.md$//' | tr '\n' ' ')"
    _ujson_types="$({ ls "$UDIR_RESOLVED"/*.template.json 2>/dev/null; ls "$UDIR_RESOLVED"/json/*.template.json 2>/dev/null; } | sed 's/.*\///;s/\.template\.json$//' | sed '/^task_plan$/d' | sort -u | tr '\n' ' ')"
fi
VALID_TYPES="$(printf '%s\n' general $_json_types $_variant_types $_pextra $_uextra $_pjson_types $_ujson_types | sed '/^$/d' | sort -u | tr '\n' ' ')"
VALID_TYPES="$(printf '%s' "$VALID_TYPES" | tr -s ' ')"
# [2026-09-21 task-v086 S6] 默认模板(每次只加载 1 个的选择入口):
# [2026-11-27 R3/R5] 默认模板优先级: 项目 default > 用户 default > env TASK_TEMPLATE_DEFAULT > general
if [ -z "$TEMPLATE_TYPE" ]; then
    _default_src=""
    _default_type=""
    if [ -n "$PDIR_RESOLVED" ] && [ -f "$PDIR_RESOLVED/default" ]; then
        _default_type="$(head -n1 "$PDIR_RESOLVED/default" 2>/dev/null | tr -d '[:space:]')"
        [ -n "$_default_type" ] && _default_src="project default 文件($PDIR_RESOLVED/default)"
        # S5: 项目级 default 命中=项目级模板已选，轻量档不得覆盖其 JSON 权威源。
        if [ -n "$_default_type" ]; then _PROJECT_TEMPLATE_SELECTED=1; fi
    fi
    if [ -z "$_default_type" ] && [ -n "$UDIR_RESOLVED" ] && [ -f "$UDIR_RESOLVED/default" ]; then
        _default_type="$(head -n1 "$UDIR_RESOLVED/default" 2>/dev/null | tr -d '[:space:]')"
        [ -n "$_default_type" ] && _default_src="user default 文件($UDIR_RESOLVED/default)"
    fi
    if [ -z "$_default_type" ] && [ -n "${TASK_TEMPLATE_DEFAULT:-}" ]; then
        _default_type="$TASK_TEMPLATE_DEFAULT"
        _default_src="env TASK_TEMPLATE_DEFAULT"
    fi
    if [ -n "$_default_type" ]; then
        TEMPLATE_TYPE="$_default_type"
        # S5: default 文件/env 默认也是「已选模板」，轻量档 JSON 强制改选不得吞掉它。
        _TEMPLATE_SELECTED=1
        echo "Template routing: 未显式给 template_type, 采用默认模板 $TEMPLATE_TYPE (${_default_src}, task-v086 S6)"
    fi
fi
TASK_PLAN_SRC="task_plan.md"
if [ -n "$TEMPLATE_TYPE" ]; then
    if echo " $VALID_TYPES " | grep -q " $TEMPLATE_TYPE "; then
        # [2026-11-27 task-tplsys-systematic-correction R3/R5] 三层发现+JSON-first:
        # JSON 权威源按 项目 → 用户 → 内置 查找（项目/用户支持根目录 + json/ 子目录两种落位）；
        # MD 临时视图骨架同按 项目 → 用户 → 内置 查找；JSON 权威源优先级高于 MD。
        _project_json=""; _user_json=""; _json_src_label=""
        if [ -n "$PDIR_RESOLVED" ]; then
            for _pj in "$PDIR_RESOLVED/json/${TEMPLATE_TYPE}.template.json" "$PDIR_RESOLVED/${TEMPLATE_TYPE}.template.json"; do
                if [ -f "$_pj" ]; then _project_json="$_pj"; break; fi
            done
            # S5: 项目级 JSON 命中=项目级模板已选（轻量档沿用，不改选 mini-lite）。
            if [ -n "$_project_json" ]; then _PROJECT_TEMPLATE_SELECTED=1; fi
        fi
        if [ -z "$_project_json" ] && [ -n "$UDIR_RESOLVED" ]; then
            for _uj in "$UDIR_RESOLVED/json/${TEMPLATE_TYPE}.template.json" "$UDIR_RESOLVED/${TEMPLATE_TYPE}.template.json"; do
                if [ -f "$_uj" ]; then _user_json="$_uj"; break; fi
            done
        fi
        _json_candidate=""
        # [2026-11-27 回归修复] What: JSON 路由提示沿用 master 的中文来源标签（项目级/用户级）；
        # Why: selftest-template-json TJ-10b 断言 `JSON 权威模板(项目级)`，英文标签会使既有回归新增 FAIL；
        # 原行为=project-level/user-level 英文标签，修法=仅提示文案改中文，发现/路由优先级不变。
        if [ -n "$_project_json" ]; then
            _json_candidate="$_project_json"; _json_src_label="项目级"
        elif [ -n "$_user_json" ]; then
            _json_candidate="$_user_json"; _json_src_label="用户级"
        elif [ -f "${JSON_DIR}/${TEMPLATE_TYPE}.template.json" ]; then
            _json_candidate="${JSON_DIR}/${TEMPLATE_TYPE}.template.json"; _json_src_label="built-in"
        fi
        if [ -n "$_json_candidate" ]; then
            # [2026-11-25 task-json-template P3] JSON 原生模板命中：JSON 为唯一权威源；
            # MD 骨架仍从 legacy 模板复制（无则通用骨架），仅供首次 render 前人读。
            JSON_TEMPLATE_ABS="$_json_candidate"
            if [ "$_json_src_label" = "built-in" ]; then
                echo "Template routing: JSON 权威模板 <- json/${TEMPLATE_TYPE}.template.json (template_type: $TEMPLATE_TYPE, built-in)"
            else
                echo "Template routing: JSON 权威模板(${_json_src_label}) <- $_json_candidate (template_type: $TEMPLATE_TYPE)"
            fi
            VARIANT_REL="variant/${TEMPLATE_TYPE}-type.md"
            # MD 临时视图骨架: 项目 → 用户 → 内置（JSON-first，不改权威源）
            if [ -n "$PDIR_RESOLVED" ] && [ -f "$PDIR_RESOLVED/${TEMPLATE_TYPE}-type.md" ]; then
                TASK_PLAN_SRC="$PDIR_RESOLVED/${TEMPLATE_TYPE}-type.md"
                _PROJECT_TEMPLATE_SELECTED=1  # S5: 项目级模板命中标记
                echo "Template routing: task_plan.md(临时视图) <- ${TEMPLATE_TYPE}-type.md (project-level, JSON 权威源优先)"
            elif [ -n "$UDIR_RESOLVED" ] && [ -f "$UDIR_RESOLVED/${TEMPLATE_TYPE}-type.md" ]; then
                TASK_PLAN_SRC="$UDIR_RESOLVED/${TEMPLATE_TYPE}-type.md"
                echo "Template routing: task_plan.md(临时视图) <- ${TEMPLATE_TYPE}-type.md (user-level, JSON 权威源优先)"
            elif [ -f "${BUILTIN_TEMPLATES}/${VARIANT_REL}" ]; then
                TASK_PLAN_SRC="$VARIANT_REL"
                echo "Template routing: task_plan.md(临时视图) <- $VARIANT_REL (JSON 权威源优先, 首次 render 重建)"
            else
                echo "Template routing: task_plan.md(临时视图) <- 通用骨架 (JSON 权威源优先, 首次 render 重建)"
            fi
        else
            # legacy 回退：项目 → 用户 → 内置（JSON-first 体系下无 JSON 时的 MD 兼容路径）
            VARIANT_REL="variant/${TEMPLATE_TYPE}-type.md"
            if [ -n "$PDIR_RESOLVED" ] && [ -f "$PDIR_RESOLVED/${TEMPLATE_TYPE}-type.md" ]; then
                TASK_PLAN_SRC="$PDIR_RESOLVED/${TEMPLATE_TYPE}-type.md"
                _PROJECT_TEMPLATE_SELECTED=1  # S5: 项目级模板命中标记
                echo "Template routing: task_plan.md <- ${TEMPLATE_TYPE}-type.md (project-level, task-v086 S6)"
            elif [ -n "$UDIR_RESOLVED" ] && [ -f "$UDIR_RESOLVED/${TEMPLATE_TYPE}-type.md" ]; then
                TASK_PLAN_SRC="$UDIR_RESOLVED/${TEMPLATE_TYPE}-type.md"
                echo "Template routing: task_plan.md <- ${TEMPLATE_TYPE}-type.md (user-level)"
            elif [ -f "${BUILTIN_TEMPLATES}/${VARIANT_REL}" ]; then
                TASK_PLAN_SRC="$VARIANT_REL"
                echo "Template routing: task_plan.md <- $VARIANT_REL (template_type: $TEMPLATE_TYPE, built-in)"
            else
                echo "WARNING: variant template not found for '$TEMPLATE_TYPE' — falling back to generic task_plan.md"
            fi
        fi
    else
        echo "WARNING: unknown template_type '$TEMPLATE_TYPE' — valid: $VALID_TYPES"
        echo "Falling back to generic task_plan.md"
        # [2026-11-25 task-json-template P3] 未知类型回落 general：JSON general 存在则作权威源，
        # 原 unknown 告警与 template-sense 区块语义不动（TEMPLATE_TYPE 保持原值供终验识别）。
        if [ -n "$_GENERAL_JSON" ]; then
            JSON_TEMPLATE_ABS="$_GENERAL_JSON"
            echo "Template routing: 未知类型回落 JSON general 权威模板 (task-json-template P3)"
        fi
    fi
elif [ -n "$_GENERAL_JSON" ]; then
    # [2026-11-25 task-json-template P3] 无显式/默认类型时，general JSON 存在即作权威源；MD 骨架仍通用。
    JSON_TEMPLATE_ABS="$_GENERAL_JSON"
    echo "Template routing: 未指定 template_type, 采用 JSON general 权威模板 (task-json-template P3)"
fi

# [2026-09-20 task-v086 P2-S2 Rule 38.2] tier 分流: mini 档 → mini-lite 模板
# 正交语义: 已命中 variant template_type(定制中档)时 tier=mini 不生效, 仅提示
if [ "$PLAN_TIER" = "mini" ]; then
    # [task-perf-tiers 2026-11-24 Change #2] auto-tier 轻量档不被 variant 吞（前置分支）:
    # What: AUTO_TIER_FIRED=1（自动判定 mini）→ 强制 TASK_PLAN_SRC=variant/mini-lite-type.md，
    #       跳过下方「variant 定制优先 + tier=mini 忽略」原逻辑；显式 TASK_PLAN_TIER=mini
    #       （AUTO_TIER_FIRED=0）仍走原逻辑，PT-13/PT-17 锁定的显式场景语义逐字不变。
    # Why: auto-tier 自动降档的 mini 遇 writing/storyboard/character-design 等 variant 被同一分支吞掉，
    #       产物丢 plan_tier: mini 标记 → check-delegation ④b 与 check-scope D10 双门失效 → 被迫全套委派。
    #       mini-lite-type.md 自带 plan_tier: mini 行，下游 auto_tier 标记插入逻辑（依赖 AUTO_TIER_FIRED=1
    #       ∧ 产物含该行）自然成立，链路无需另改。
    if [ "${AUTO_TIER_FIRED:-0}" = "1" ]; then
        TASK_PLAN_SRC="variant/mini-lite-type.md"
        echo "[init] auto-tier 轻量档不被 variant 吞：template_type=${TEMPLATE_TYPE:-无} 自动降档优先，沿用 mini-lite 模板（Rule 38.2 正交语义仅对显式 mini 生效, task-perf-tiers 2026-11-24）"
    elif [ -n "$TEMPLATE_TYPE" ] && [ "$TASK_PLAN_SRC" != "task_plan.md" ]; then
        echo "[init] tier=mini 忽略：template_type=$TEMPLATE_TYPE 定制优先（variant 即中档定制，mini 不适用，Rule 38.2）"
    else
        TASK_PLAN_SRC="variant/mini-lite-type.md"
        echo "Template routing: task_plan.md <- variant/mini-lite-type.md (plan_tier: mini, Rule 38.2)"
    fi
fi
# [2026-12-02 task-tpi-p0-fixes] 显式 l0-lite 一等档位路由：优先 l0-lite 模板，不被项目模板存在性静默提升为 standard。
# Why: 真实会话显式 l0-lite 被静默映射 standard/lane L2；l0-lite 是独立档位，不是 mini 的别名。
# 正交语义: 已命中定制 variant 且非轻量 stub 时，显式 l0-lite 默认保持 l0-lite 模板以防 silent promotion；
# 若用户显式给出 template_type 且该模板确为项目/定制意图，仍可沿用但必须 WARN 暴露冲突。
if [ "$PLAN_TIER" = "l0-lite" ] || [ "$PLAN_TIER" = "l0" ] || [ "$PLAN_TIER" = "trivial" ]; then
    _l0_tpl="variant/l0-lite-type.md"
    if [ -n "$TEMPLATE_TYPE" ] && [ "$TASK_PLAN_SRC" != "task_plan.md" ] && [ "$_TEMPLATE_SELECTED" -eq 1 ]; then
        # 显式模板选择：尊重用户意图，但若会导致 l0-lite 被提升为 standard/heavy 形态必须 WARN。
        # 这里不改 PLAN_TIER；只暴露冲突，保持 tier 一等性。
        echo "[init] WARN: 显式 PLAN_TIER=${PLAN_TIER} 与显式 template_type=${TEMPLATE_TYPE} 并存；保持 plan_tier=${PLAN_TIER} 不静默提升 standard，请确认模板/检查面是否匹配（task-tpi-p0-fixes 2026-12-02）" >&2
    else
        TASK_PLAN_SRC="$_l0_tpl"
        echo "Template routing: task_plan.md <- $_l0_tpl (plan_tier: ${PLAN_TIER}, explicit l0-lite routing)"
    fi
fi
# [2026-11-25 task-json-template P3] mini/L0/trivial 档 MD 极简 stub 不变；JSON 权威源补齐：
# What: 轻量档（与 planctl init 同源判定）优先对应 lite JSON（l0-lite→l0-lite, 其余→mini-lite，0 checklist，勾选段可为空），
#       general JSON 仅兜底；planctl init 因此仍写 template_ref/template_doc。
# Why: 轻量档不能因「无复杂领域段」丢掉模板溯源字段，也不能把 standard 模板的勾选段强塞进 stub。
#       实测 general(task_plan.template.json) 带 19 条 checklist，mini-lite 带 0 条——按 tier 选档。
# [2026-11-26 task-spec-consumption-chain S5] 轻量档 JSON 强制改选单一化：
# What: 仅当「未显式指定 template_type 且未命中项目级模板」时才把 JSON 权威源改选 lite 模板；
#       显式 template_type（位置参/env TASK_TEMPLATE_TYPE/默认模板）或项目级模板命中且已有 JSON
#       权威源时，轻量档沿用所选 JSON 模板（原强制覆盖只在这些场景被条件化，非 mini 档零影响）。
#       已选类型无 JSON（legacy MD 模板）仍走原 lite/general 兜底，旧链路不断档。
# Why: 事故形态 tier=standard + template_ref=mini-lite 的同源反向错配——轻量档无条件覆盖会吞掉
#       显式 longform/writing 等模板的权威源，规范化勾选段与基线被清零。档位与模板必须同源。
_S5_ALLOW_LIGHT_OVERRIDE=1
if { [ "$_TEMPLATE_SELECTED" -eq 1 ] || [ "$_PROJECT_TEMPLATE_SELECTED" -eq 1 ]; } \
   && [ -n "$JSON_TEMPLATE_ABS" ]; then
    _S5_ALLOW_LIGHT_OVERRIDE=0
fi
_light_json_default="${JSON_DIR}/mini-lite.template.json"
case "${PLAN_TIER:-}" in l0-lite|l0|trivial) _light_json_default="${JSON_DIR}/l0-lite.template.json" ;; esac
if [ "$_LIGHT_TIER" = "1" ] && [ "$_S5_ALLOW_LIGHT_OVERRIDE" -eq 1 ]; then
    if [ -f "$_light_json_default" ]; then
        if [ "$JSON_TEMPLATE_ABS" != "$_light_json_default" ]; then
            echo "Template routing: 轻量档 JSON 权威源改选 $(basename "$_light_json_default" .template.json)（不继承 standard 勾选段, task-tpi-p0-fixes 2026-12-02）"
        fi
        JSON_TEMPLATE_ABS="$_light_json_default"
    elif [ -f "${JSON_DIR}/mini-lite.template.json" ]; then
        if [ "$JSON_TEMPLATE_ABS" != "${JSON_DIR}/mini-lite.template.json" ]; then
            echo "Template routing: 轻量档 JSON 权威源回落 mini-lite（缺少 l0-lite JSON, task-tpi-p0-fixes 2026-12-02）"
        fi
        JSON_TEMPLATE_ABS="${JSON_DIR}/mini-lite.template.json"
    elif [ -z "$JSON_TEMPLATE_ABS" ] && [ -n "$_GENERAL_JSON" ]; then
        JSON_TEMPLATE_ABS="$_GENERAL_JSON"
        echo "Template routing: 轻量档回落 JSON general 权威模板 (task-json-template P3)"
    fi
elif [ "$_LIGHT_TIER" = "1" ] && [ -n "$JSON_TEMPLATE_ABS" ]; then
    echo "Template routing: 轻量档沿用所选 JSON 权威源（显式/项目级模板命中, task-spec-consumption-chain S5）: $JSON_TEMPLATE_ABS"
fi

# Check for project/user-level templates (agent-aware, ZCode prefers .zcode)
if project_templates=$(find_project_templates); then
    echo "Using project templates: $project_templates"
else
    echo "No project-level templates found for current agent (${AGENT_HOME_NAME}/plan-templates)"
fi
if user_templates=$(find_user_templates); then
    echo "Using user templates: $user_templates"
else
    echo "No user-level templates found: $USER_TEMPLATE_DIR"
    echo "  (Project: ./${AGENT_HOME_NAME}/plan-templates or User: ~/${AGENT_HOME_NAME}/plan-templates)"
fi
echo ""

# Initialize each template file (only if it doesn't exist)
# [2026-10-24 CR-fix BLOCKER-1] `_created_this_round` = 本轮**新建**（原不存在、本次才 cp）的
#   计划文件列表。渲染接线只遍历它（见下方 render 段），使重复 init 对既有文件零触碰：
#   ① 保 Rule 80.2 append-only（用户 append 的 user-session-log.md 逐字记录不被旧形态映射改写）；
#   ② 记录内 `{{FOO}}` 不再误触残留校验阻断会话恢复；③ `.session-log-baseline` sha 不失配。
#   现状前提：三个 copy_template 调用点均有 `[ -f ] → skipping` 守卫（目标存在即跳过，不覆盖），
#   故「本轮新建」= 进入 cp 分支的文件，与「目标原不存在」等价。
_created_this_round=()
# [task-perf-opt Change #7] trivial 代码修复档（TRIVIAL_CODE_TIER=1，条件与 Change #1 第四分支统一）
# 缩减为 3 文件（task_plan.md + progress.md + verification.md），跳过 findings/notepad-learnings/knowledge-brief
# （trivial 单文件 ≤3 行修复无调研/知识沉淀需求）；verification.md 仍创建（LANE-L0 GATE ① 全量终验锚依赖）。
# 非 trivial 档（含既有 mini 档）保持 5 文件全量，行为逐字节不变。
if [ "${TRIVIAL_CODE_TIER:-0}" = "1" ]; then
    _init_files="progress.md verification.md"
else
    _init_files="findings.md progress.md notepad-learnings.md verification.md knowledge-brief.md"
fi
for file in $_init_files; do
    if [ -f "$file" ]; then
        echo "$file already exists, skipping"
    else
        if copy_template "$file"; then
            _created_this_round+=("$file")
            echo "    Created $file"
        fi
    fi
done

# task_plan.md handled separately (may come from variant/)
# [2026-11-25 task-json-template P3] 仅本轮新建的骨架允许打临时视图标记（重复 init 对既有文件零触碰）
_TASK_PLAN_CREATED=0
if [ -f "task_plan.md" ]; then
    echo "task_plan.md already exists, skipping"
else
    if [ "$TASK_PLAN_SRC" != "task_plan.md" ]; then
        # variant source: copy directly to task_plan.md (project-level override first)
        # [2026-09-21 task-v086 S6] TASK_PLAN_SRC 为绝对路径=项目 plan-templates 自造模板
        # (项目发现段命中, 内置未命中回落项目文件); 直接 cp 并置 PROJECT_TPL_USED=1
        case "$TASK_PLAN_SRC" in
            /*)
                cp "$TASK_PLAN_SRC" "task_plan.md"
                PROJECT_TPL_USED=1
                ;;
            *)
                # [2026-11-27 task-tplsys-systematic-correction R3/R5] 复制源按 项目 → 用户 → 内置 搜索
                _tpl_src=""; _tpl_from_builtin=0
                if project_templates=$(find_project_templates) && [ -f "$project_templates/$TASK_PLAN_SRC" ]; then
                    _tpl_src="$project_templates/$TASK_PLAN_SRC"
                elif user_templates=$(find_user_templates) && [ -f "$user_templates/$TASK_PLAN_SRC" ]; then
                    _tpl_src="$user_templates/$TASK_PLAN_SRC"
                else
                    _tpl_src="${BUILTIN_TEMPLATES}/${TASK_PLAN_SRC}"
                    _tpl_from_builtin=1
                fi
                cp "$_tpl_src" "task_plan.md"
                # 来自项目/用户层的自定义模板也需要 frontmatter 兜底
                [ "$_tpl_from_builtin" -eq 0 ] && PROJECT_TPL_USED=1
                ;;
        esac
        # [2026-10-24 CR-fix BLOCKER-1] 记入本轮新建列表（variant/通用两分支复制点已过；
        # 供渲染接线只渲染本轮新建文件，重复 init 时既有 task_plan.md 零触碰）
        _created_this_round+=("task_plan.md")
        _TASK_PLAN_CREATED=1
        # [2026-09-21 task-v086 S6] 自造模板 frontmatter 兜底: 复制产物无 template_type 标识行
        # (首行注释或表格行均无) 时头部插入一行, 保证 check-template-type 机器门控可识别
        if [ "$PROJECT_TPL_USED" = 1 ] && [ -n "$TEMPLATE_TYPE" ]; then
            if ! head -1 "task_plan.md" | grep -q "template_type" \
               && ! grep -qE '^[[:space:]]*\|[[:space:]]*template_type[[:space:]]*\|' "task_plan.md"; then
                awk -v tt="$TEMPLATE_TYPE" 'NR==1{print "<!-- template_type: " tt " -->"} {print}' "task_plan.md" > "task_plan.md.tmp" \
                    && mv "task_plan.md.tmp" "task_plan.md"
                echo "    [init] 项目模板缺 template_type 标识, 已插入 frontmatter 行 (template_type: $TEMPLATE_TYPE, task-v086 S6)"
            fi
        fi
        # [2026-09-27 task-v091 S22 A-1] auto_tier 标记：自动降档命中的 mini 产物在 plan_tier: mini
        # 行后插一行 auto_tier: mini（终验 AUTO-TIER 复核段消费锚，提案终审 #7 闭环：把误判从
        # 「单程 warn 提示」升级为「终验可观察复核点」）。显式声明 mini 不打标（auto_tier 只记
        # 自动判定，显式优先=不覆盖显式值）；variant 定制优先场景产物无 plan_tier: mini 行 →
        # 不打标（38.2 正交语义同 :164 分流）。
        if [ "$AUTO_TIER_FIRED" = 1 ] && grep -q 'plan_tier: mini' "task_plan.md" 2>/dev/null; then
            awk '!_s22done && /plan_tier: mini/ { print; print "<!-- auto_tier: mini -->"; _s22done=1; next } { print }' \
                "task_plan.md" > "task_plan.md.tmp" && mv "task_plan.md.tmp" "task_plan.md"
            echo "    [init] auto-tier 命中: frontmatter 已记 auto_tier: mini 标记 (Rule 38.6, task-v091 S22)"
        fi
        if [ -n "$TEMPLATE_TYPE" ]; then
            echo "    Created task_plan.md (variant: $TEMPLATE_TYPE)"
        elif [ -n "$PLAN_TIER" ]; then
            echo "    Created task_plan.md (plan_tier: $PLAN_TIER)"
        else
            echo "    Created task_plan.md"
        fi
    elif copy_template "task_plan.md"; then
        # [2026-10-24 CR-fix BLOCKER-1] 通用模板（TASK_PLAN_SRC 即 task_plan.md）分支同样入列
        _created_this_round+=("task_plan.md")
        _TASK_PLAN_CREATED=1
        echo "    Created task_plan.md"
    fi
fi

# [2026-11-25 task-json-template P3] JSON 原生模板模式下，MD 骨架=临时人读视图：
# What: 在新建的 task_plan.md 标题行之后插一条注释，声明首次 planctl render 将由 JSON 权威源重建；
#       planctl init 只接 --template-json，绝不把此 MD 正文写进 plan-state.json。
# Why: 避免规划者把过渡期骨架误当权威源手工填写，也避免 render 覆盖时误判「内容凭空消失」；
#       放在第 2 行而非首行，保持既有首行断言（selftest PT-26 标题精确匹配）逐字不变。
if [ -n "$JSON_TEMPLATE_ABS" ] && [ "$_TASK_PLAN_CREATED" = "1" ] && [ -f "task_plan.md" ]; then
    if ! head -3 "task_plan.md" | grep -q "TEMP VIEW: task-json-template"; then
        awk -v marker='<!-- TEMP VIEW: task-json-template — 临时人读骨架；首次 planctl render 由 plan-state.json(JSON 权威源)重建，勿手工依赖此文件正文 -->' \
            'NR==1{print; print marker; next} {print}' "task_plan.md" > "task_plan.md.tmp" \
            && mv "task_plan.md.tmp" "task_plan.md"
    fi
    echo "    [init] task_plan.md=临时视图（JSON 权威源: ${JSON_TEMPLATE_ABS}；首次 render 重建，正文不入 plan-state.json）"
fi

# [2026-10-11 task-v169 Rule 80.1] user-session-log.md（第 7 计划文件）独立建档：
# What: 六文件创建完成、task_plan.md 单独处理块结束之后，独立创建 user-session-log.md
#       （用户会话逐字记录专档）；故意**不并入上方六文件 for 循环**——六件套语义、
#       「六件套全量 verified」字面回显与六文件复核循环一字不动（selftest T3b/T10b 断言依赖）。
# Why: task_plan.md 受 attest 哈希锁禁追加，用户需求逐字记录须外置专档（需求锚 R1 全部
#       记录、R3 防会话异常丢失）；专档内容 append-only 只写不改（R5），复制模板即冻结
#       初始载体，后续只追加条目。
# 幂等: 文件已存在（重复 init）→ 打 already exists, skipping 后跳过，不覆写既有条目。
# [task-perf-opt Change #7] trivial 代码修复档（TRIVIAL_CODE_TIER=1）：user-session-log.md 改按需创建
# （mini 档 Rule 80 豁免口径，首次写入才建档），init 不预建；非 trivial 档保持强制建档原行为不变。
if [ "${TRIVIAL_CODE_TIER:-0}" != "1" ]; then
    if [ -f "user-session-log.md" ]; then
        echo "user-session-log.md already exists, skipping"
    else
        if copy_template "user-session-log.md"; then
            # [2026-10-24 CR-fix BLOCKER-1] 记入本轮新建列表；既有专档（重复 init 走上方
            # skipping 分支）**不入列**→ 渲染接线不触碰用户已 append 的逐字记录（Rule 80.2）
            _created_this_round+=("user-session-log.md")
            echo "    Created user-session-log.md (task-v169 Rule 80.1 第 7 计划文件, append-only 逐字记录专档)"
        fi
    fi
fi

# [2026-12-03 S45 task-gate-fix-20261203-e] 条15 拆分：session-log 基线 + lane 检测迁入 lib/is-baseline-lane.sh
. "$IS_LIB_DIR/is-baseline-lane.sh"

# [2026-09-29 task-v096 P2-S1 T1 分支①] template-sense 区块（Rule 34.3② 预登记触发点）：
# 仅当 TEMPLATE_TYPE 最终决议为 general（类型空缺落 general 兜底）时 emit 提示行并向 task_plan.md
# 末尾追加「🔁 模板感知」区块。已知 16 类（bugfix 等）零调用，known-type 路径逐字节不变。
# 区块内同时声明 template_type: general + 34.3② 预登记 → check-template-type 三形态命中
# （模板本体 task_plan.md 无 template_type 标记，运行时追加而非改本体，§4 条 1 约束）。
# 正交性（§4 条 10）：本调用点在 tier 分流/复制之后，mini 档只改 tier 不碰 sense；
# unknown 类型分支（L183-186 区段）本 S-unit 不动（P2-S2）。
# 幂等保护：同任务目录重复运行 init（task_plan.md 已存在=skip 分支）不重复追加。
# [task-v096 CR-fix] 仅非 general 的 known-type 标记产物才抑制（防 mini/known-type 产物被二次标记）:
# 新鲜 general 兜底副本（templates/task_plan.md）→ 触发；
# bugfix 等 known-type / mini-lite 产物带 template_type: <非 general 类型> 标记 → 不触发。
# [H3-fix 2026-10-14] 无标记守卫精确化：built-in task_plan.md 的 frontmatter 头本次已自带
# 行首 `template_type: general`（task_plan 模板 frontmatter 化引入，见 git diff L6），
# 原守卫 `! grep -q 'template_type:'` 恒命中 general 兜底产物 → [template-sense] 永不触发
# （selftest-template-sense case-1/case-2 FAIL 根因：general 空缺/unknown 均无法触发感知）。
# 根因=general 是兜底语义而非 known-variant，原守卫把 general 也算作"已标记"收窄过严；
# 修法=仅当产物带"非 general 的行首 template_type 值"（真正的 known-variant 标记）时才抑制，
# general 兜底产物与无标记产物一律照常触发。守卫覆盖三形态（行首 / HTML 注释 `<!-- template_type: X -->` /
# 表格行），与 check-template-type 三形态对齐；frontmatter 注释文档行（"行首 `^template_type:`（本块）"）
# 不匹配行首正则故不干扰。幂等保护（下方 模板感知 grep）不变。
_tt_val="$(grep -m1 -E '^[[:space:]]*(<!--[[:space:]]*)?template_type:[[:space:]]*[^[:space:]|)]+' "task_plan.md" 2>/dev/null | sed -E 's/^[[:space:]]*(<!--[[:space:]]*)?template_type:[[:space:]]*//' || true)"
_has_known_tt=0
[ -n "${_tt_val:-}" ] && [ "${_tt_val}" != "general" ] && _has_known_tt=1
if [ -z "$TEMPLATE_TYPE" ] && [ -f "task_plan.md" ] \
   && [ "${_has_known_tt}" -eq 0 ]; then
    echo "[template-sense] ⚠ 任务类型空缺（general 兜底）——按 Rule 34.3②/34.7 评估沉淀，终验必查"
    echo "[init] ⚠ general 兜底须登记理由（R3，2026-11-20 task-antiregress-tplgov-20261120）：计划期在 task_plan.md「🔁 模板感知」区块写明为何无适配 variant（数据依据=plans/ 类型分布），终验 check-complete 必查"
    if ! grep -q '🔁 模板感知' "task_plan.md" 2>/dev/null; then
        cat >> "task_plan.md" <<'EOF'

## 🔁 模板感知
<!-- template_type: general -->
<!-- task-v096 P2-S1: 运行时追加区块（非模板本体）; general=类型空缺兜底, 已知 16 类类型不产生本区块;
     上方注释行为 check-template-type 第三形态机读标记（general 恒合法, gate exit 0）, 同时完成 Rule 34.3② 预登记 -->
- 触发信号: 任务类型空缺 → 落 general 兜底（非 16 类已知类型之一）
- Rule 34.3②: 沉淀预登记 —— 任务完成终验时按 34.3 三条件评估是否沉淀为 variant
- 终验必查: check-complete T3 warn 兜底检索 [template-sense] token
- 处置登记处: 沉淀理由 / 不沉淀理由（二选一必填）→ 指向 plan-template-kit 卫星 SOP
EOF
        echo "    [template-sense] task_plan.md 末尾已追加「🔁 模板感知」区块"
    fi
fi

# [2026-09-29 task-v096 P2-S2 T1 分支②] unknown 类型感知块（Rule 34.3② 预登记触发点）：
# 显式给了未知类型（不在白名单, L183-186 WARNING 分支，WARNING 行为原样保留）→ 落 general 兜底：
# 与 P2-S1 同款 emit 提示行（措辞区分）+ 追加同款「🔁 模板感知」区块（机读注释行同为
# <!-- template_type: general -->, 因 unknown 最终落 general 产物; 区块正文与注释行区分 unknown 语义）。
# 判定条件与 L180/L183 白名单判定同构: TEMPLATE_TYPE 非空 ∧ 不在 VALID_TYPES ∧ 最终 TASK_PLAN_SRC
# 仍为 generic task_plan.md（unknown+tier=mini 时 mini 分流胜出=产物非 general, 不触发;
# 白名单内类型文件缺失（L181-182 WARNING）不触发——不在白名单才是 unknown）。
# 与 P2-S1 块互斥（一为 -z、一为 -n）; TASK_TEMPLATE_DEFAULT 显式=general（TEMPLATE_TYPE=general
# 在白名单内）不触发——字面语义=用户显式选了 general 不算空缺/未知（P2-S1 裁量项维持, findings 登记）。
# 幂等去重与 P2-S1 同款 grep。
# [task-v096 CR-fix] 仅无 template_type 标记的产物才追加（防 mini/known-type 产物被二次标记）:
# unknown 路径重跑时产物可能是已带标记的 mini/known-type 产物 → 不触发（与 P2-S1 同根，
# 既有 TASK_PLAN_SRC 来源守卫保留, 与无标记守卫双条件同时成立才追加）。
if [ -n "$TEMPLATE_TYPE" ] && ! echo " $VALID_TYPES " | grep -q " $TEMPLATE_TYPE " \
   && [ "$TASK_PLAN_SRC" = "task_plan.md" ] && [ -f "task_plan.md" ] \
   && [ "${_has_known_tt:-0}" -eq 0 ]; then
    echo "[template-sense] ⚠ 任务类型未知（$TEMPLATE_TYPE 不在白名单）——将落 general 兜底，按 Rule 34.3②/34.7 评估沉淀，终验必查"
    echo "[init] ⚠ general 兜底须登记理由（R3，2026-11-20 task-antiregress-tplgov-20261120）：计划期在 task_plan.md「🔁 模板感知」区块写明为何无适配 variant（数据依据=plans/ 类型分布），终验 check-complete 必查"
    if ! grep -q '🔁 模板感知' "task_plan.md" 2>/dev/null; then
        cat >> "task_plan.md" <<EOF

## 🔁 模板感知
<!-- template_type: general -->
<!-- task-v096 P2-S2: 运行时追加区块（非模板本体）; unknown=显式类型 $TEMPLATE_TYPE 不在白名单, 落 general 兜底; 已知 16 类类型不产生本区块;
     上方注释行为 check-template-type 第三形态机读标记（general 恒合法, gate exit 0）, 同时完成 Rule 34.3② 预登记 -->
- 触发信号: 显式类型 $TEMPLATE_TYPE 不在白名单 → WARNING 后落 general 兜底（非 16 类已知类型之一）
- Rule 34.3②: 沉淀预登记 —— 任务完成终验时按 34.3 三条件评估是否沉淀为 variant
- 终验必查: check-complete T3 warn 兜底检索 [template-sense] token
- 处置登记处: 沉淀理由 / 不沉淀理由（二选一必填）→ 指向 plan-template-kit 卫星 SOP
EOF
        echo "    [template-sense] task_plan.md 末尾已追加「🔁 模板感知」区块"
    fi
fi

# [2026-10-05 task-v131 Phase 2] Rule 51.1 生成面注入调用点（审计 H-3 清账）：
# 调用点选择理由：须在整个模板复制/tier 分流/template-sense 追加完成之后执行——
# 此时 TASK_PLAN_SRC/plan_tier 标记/frontmatter 插入均定型，mini 判定 ①② 数据齐备；
# 且须放在下方 6 文件存在性复核（L"missing_files"循环）之前，保证注入产物参与复核。
# 幂等：已含锚/mini 档均 return 0（函数头注释）；重复 init（task_plan.md 已存在
# 走 skip 分支）再入亦被锚判定短路。fail-open：任何失败仅 WARN，不阻断 init。
inject_requirement_block
# [2026-10-07 task-v143 CR-fix F-1] Rule 58 载体注入调用点（与上方 51.1 调用点同位理由：
# 模板复制/tier 分流定型后、6 文件复核前；幂等+mini 豁免+fail-open 同范式）
inject_evidence_goal_block

echo ""
# [2026-09-04 Rule 19.5 配套] 文件存在性复核：缺失或空 → exit 1
# [2026-09-13 task-v067] 5 文件→6 文件（+knowledge-brief.md）
# [task-perf-opt Change #7] trivial 代码修复档（TRIVIAL_CODE_TIER=1）按需创建 3 文件 + user-session-log 改按需
# （首次写入才建档，mini 档 Rule 80 豁免口径），复核面=实际创建的文件集；非 trivial 档复核面保持 6+1 不变。
if [ "${TRIVIAL_CODE_TIER:-0}" = "1" ]; then
    _req_files="task_plan.md progress.md verification.md"
else
    _req_files="task_plan.md findings.md progress.md notepad-learnings.md verification.md knowledge-brief.md"
fi
missing_files=()
for f in $_req_files; do
    if [ ! -s "$f" ]; then
        missing_files+=("$f")
    fi
done
if [ ${#missing_files[@]} -gt 0 ]; then
    for f in "${missing_files[@]}"; do
        echo "[init] ERROR: $f missing or empty — planning files incomplete"
    done
    exit 1
fi
# ============================================================================
# [2026-10-24 task-tplrender S4] 模板渲染接线点 —
# What: 本轮新建的计划文件（`_created_this_round`）逐个调用一次 render_template；
#   任一文件 rc≠0 → stderr 打印 `[render] FAIL: <file> 残留未定义 token: <tokens>`
#   并置失败位，循环结束后 init 整体 exit 1（fail-closed）。
# Why: 见 render_template 函数头——脚本确定性替换替代模型生成后手工修正占位符
#   （用户 2026-10-24 裁决的投诉点）。
# [2026-10-24 CR-fix BLOCKER-1] 遍历面由「计划目录 *.md」收窄为「本轮新建列表」：
#   原 `for _rf in *.md` 无新建过滤，重复 init（会话恢复/重跑）会对已存在文件重跑旧形态
#   映射（`{task-id}`/`<task-id>`/`[DATE]` 等），把用户写入 user-session-log.md 的**逐字
#   原话**静默改写 → 违反 Rule 80.2 append-only；记录里若含 `{{FOO_BAR}}` 还会触发残留
#   校验 rc=1 误阻断恢复；`.session-log-baseline` sha 随之失配 → SESSION-LOG GATE 误报 tamper。
#   收窄后重复 init 对既有文件零触碰，幂等语义真正成立。
# 位置理由: ① 须在模板复制（copy_template）/tier 分流/区块注入（inject_*）全部完成
#   之后——否则注入产物内的占位符不参与本轮渲染；② 须在 PROJECT_NAME 赋值（L395）
#   之后——render_template 读 ${PROJECT_NAME}；③ 须在「6/6 verified」等最终 verify
#   回显之前——残留即失败必须早于成功回显（VC-4）。
# 失败判定: render_template 自身已在 stderr 列出残留清单；调用方再用**同一**
#   _strip_html_comments 口径 grep 一次（HTML 注释区间豁免，避免 FAIL 行误列注释 token），
#   统一成「[render] FAIL」格式（便于日志 grep），并 fail-closed 终止 init。
# ============================================================================
_render_fail=0
for _rf in "${_created_this_round[@]}"; do
    # [2026-10-24 CR-fix NIT-4] -f（普通文件）而非 -e：列表项若因 copy 失败/被同名目录
    # 占位而缺席，应静默跳过（-e 会把子目录当作待渲染文件 → render_template 报 rc=1 假失败）。
    [ -f "$_rf" ] || continue
    if ! render_template "$_rf"; then
        _rf_tokens="$(_strip_html_comments < "$_rf" | grep -oE '\{\{[A-Z_][A-Z_0-9]*\}\}' 2>/dev/null | sort -u | tr '\n' ' ')"
        echo "[render] FAIL: $_rf 残留未定义 token: ${_rf_tokens}" >&2
        _render_fail=1
    fi
done
if [ "$_render_fail" = "1" ]; then
    echo "[init] ERROR: 模板渲染未通过（残留未定义 token），init 终止（fail-closed, task-tplrender S4）" >&2
    exit 1
fi
# [task-perf-opt Change #7] 非 trivial 档保持「六文件全量 verified」字面回显（selftest-knowledge-brief T3b + session-log SL-07 断言锚依赖）；
# trivial 档按实际创建文件数回显（3/3，诚实不粉饰）。
if [ "${TRIVIAL_CODE_TIER:-0}" = "1" ]; then
    echo "[init] 3/3 planning files verified (trivial 代码修复档, Change #7: 缩减 3 文件)"
else
    echo "[init] 6/6 planning files verified"
fi
echo "    [init] 📦 提醒：计划期登记进度产出基线（Rule 111），禁倒退清单随计划 attest 锁定"
# [2026-10-11 task-v169 Rule 80.1] 第 7 文件 user-session-log.md 独立存在性复核：
# 六文件复核循环与「六件套全量 verified」回显行保持原样，第 7 文件单独成段——缺失或空 → ERROR + exit 1
# （错误必须曝光，禁静默放行；既有条目 append-only，本处只做存在/非空校验不改内容）
# [task-perf-opt Change #7] trivial 代码修复档：user-session-log.md 改按需创建（mini 档 Rule 80 豁免口径），
# init 不强制建档——首次由主进程/追加动作创建；非 trivial 档保持强制建档复核不变。
if [ "${TRIVIAL_CODE_TIER:-0}" != "1" ]; then
    if [ ! -s "user-session-log.md" ]; then
        echo "[init] ERROR: user-session-log.md missing or empty — 第 7 计划文件未建档（task-v169 Rule 80.1）" >&2
        exit 1
    fi
    echo "[init] user-session-log.md verified (7th planning file, task-v169 Rule 80.1)"
else
    echo "[init] user-session-log.md on-demand (trivial 代码修复档, Change #7; mini 档 Rule 80 豁免, 首次写入时建档)"
fi
# [2026-11-21 task-json-state-20261121] 结构化权威源初始化（JSON mode, planctl.py init）:
# What: 在 6/6（或 3/3）verified + user-session-log verified 之后、silent attest 之前，幂等生成
#       <plan-dir>/plan-state.json；已存在则跳过，且**不调用 render**（模板骨架保持现状）。
# Why: JSON 成为任务状态唯一权威源；planctl init 自身拒覆盖已有文件，双保险。
# [2026-11-22 task-jsonderive-deploy-20261122 回撤说明] 原修正「init 后立即 render」经全量回归证伪：
#       空数据 render 极简视图会当场覆盖 init 刚渲染好的模板骨架（mini-lite/variant 产物+填写面结构，
#       PT-16/PT-26 实测首行变 GENERATED_HEADER），模板渲染沦为死代码。修正口径：init 只建权威源，
#       **首次 planctl 数据写入后必须 render**（SKILL SOP 硬规则承载）——软堵机制不变（render 在每次
#       变更后覆盖手工编辑），模板 MD 为 plan-writer 过渡期结构参考，首次 render 后即转派生视图。
# fail-open: 调用失败（python 缺失/模板缺失/参数异常）不阻断原 init 流程；stderr 收敛但以 WARN
#            显式暴露（原流程无本步骤，最坏结果=退回纯 MD 流程，不静默吞错）。
if [ -f "$SCRIPT_DIR/planctl.py" ] && [ ! -f "plan-state.json" ]; then
    _json_init_tier="standard"
    case "${PLAN_TIER:-}" in
      mini)                _json_init_tier="mini" ;;
      l0-lite|l0|trivial)  _json_init_tier="l0-lite" ;;
      standard|full)       _json_init_tier="standard" ;;
      "")
        : ;;  # 未声明 → standard（维持现有策略；auto-tier 可能已在上游设定 PLAN_TIER）
      *)
        echo "[init] WARN: 未知 PLAN_TIER='${PLAN_TIER}'，回落 standard（显式支持: mini|l0-lite|l0|trivial|standard|full）" >&2
        _json_init_tier="standard"
        ;;
    esac
    # [2026-11-26 task-spec-consumption-chain S5] 档位与模板同源（仅无显式 tier 时）：
    # What: 模板命中内容/创作类（与 check-spec-baseline.sh:19 CONTENT_TEMPLATES 同清单）或
    #       项目级模板时，JSON 权威源 tier 取 standard；显式 tier（含显式 mini）始终优先。
    # Why: 原缺省 mini 由 task-perf-default-mini 自动派生，内容/项目模板的规范勾选段被判为 mini
    #       后与模板声明冲突（事故形态 tier=standard + mini-lite 模板的镜像错配）。
    # 不变量: 缺省仍 standard；本块不新增任何自动降档，只阻止自动 mini 覆盖已选标准模板。
    if [ "$_TIER_EXPLICIT" -eq 0 ]; then
        case "${TEMPLATE_TYPE:-}" in
          longform-continuity|writing|script-dev|storyboard|character-design|prompt-struct|video-prompt|image|video|video-fix)
              _json_init_tier="standard" ;;
        esac
        if [ "$_PROJECT_TEMPLATE_SELECTED" -eq 1 ]; then _json_init_tier="standard"; fi
    fi
    _json_init_lane="${_lane:-L1}"
    case "$_json_init_lane" in L0|L1|L2) ;; *) _json_init_lane="L1" ;; esac
    # [2026-11-25 task-json-template P3] JSON 原生模板切主（planctl init 接线）:
    #   What: 命中 JSON 模板 → --template-json <绝对路径>，新计划不再传 --template-body-from；
    #         legacy（variant/项目 MD）路径保留 deprecated --template-body-from 原有行为。
    #   Why: 用户批准「JSON 原生模板 + 结构化勾选」，反对把整份 MD 读入 JSON 再吐出（template_body）。
    #         mini/l0/trivial 档 MD 极简 stub 不变；若 JSON 模板存在仍写 template_ref/template_doc
    #         （template_checks 允许为空），仅不传 deprecated 的 --template-body-from。
    _json_init_tpl_args=()
    if [ -n "$JSON_TEMPLATE_ABS" ]; then
        if [ -f "$JSON_TEMPLATE_ABS" ]; then
            _json_init_tpl_args=(--template-json "$JSON_TEMPLATE_ABS")
        else
            # 错误必须曝光：JSON 模板消失时不静默退回写 template_body（新计划禁写该字段）。
            echo "[init] WARN: JSON 模板缺失 $JSON_TEMPLATE_ABS — 本次不写 template_body（task-json-template P3）" >&2
        fi
    elif [ "$_json_init_tier" = "standard" ] && [ -f "$PWD/task_plan.md" ]; then
        # legacy 回退路径（deprecated 参数，仅无 JSON 模板时保留）
        _json_init_tpl_args=(--template-body-from "$PWD/task_plan.md")
    fi
    _json_init_rc=0
    python3 "$SCRIPT_DIR/planctl.py" init --plan-dir "$PWD" --task-id "$(basename "$PWD")" \
        --tier "$_json_init_tier" --lane "$_json_init_lane" "${_json_init_tpl_args[@]}" >/dev/null 2>/dev/null || _json_init_rc=$?
    if [ "$_json_init_rc" -eq 0 ] && [ -f "plan-state.json" ]; then
        echo "[init] plan-state.json initialized (JSON mode)"
        # [2026-11-22 task-planctl-exec-surface-20261122] init 后下一步 CLI 指引：
        #   判例 sess_1d7e33d6=init 仅一行输出、无 planctl 指引 → 执行者随即手写 4 MD（JSON 空壳）。
        #   本块是执行者 init 后实际读到的第一个面，直接给出命令形态。
        echo "[init] 下一步（JSON 为唯一权威源；task_plan/findings/progress/verification 4 个 MD 是 render 派生视图，禁手工填写）:"
        echo "[init]   填数据: python3 \"$SCRIPT_DIR/planctl.py\" add --plan-dir \"$PWD\" --section <requirements|goals|vcs|phases|s_units|findings|decisions|actions|errors> --json '<JSON>'"
        echo "[init]   首次数据写入后必须: python3 \"$SCRIPT_DIR/planctl.py\" render --plan-dir \"$PWD\"（此后 4 MD=派生视图，手工编辑会被 render 覆盖）"
        # [2026-11-28 task-skill-fix-defs-20261128] 迁移自 SKILL.md：命令速查锚同改（原「SKILL.md『常用命令速查』」→ plan-workflow-details.md §命令速查与脚本索引）
        echo "[init]   状态变更: phase-start/phase-done/vc-pass/vc-fail/set；每次变更后 render；命令速查见 plan-workflow-details.md §命令速查与脚本索引"
        # [2026-11-22 task-template-json-compat-20261122] R-2：FMEA 门在非 mini 档 enforce；
        #   render 无 fmea 数据不出段会被正当拒锁。补登记指引（不改门、不开逃生口）。
        if [ "$_json_init_tier" = "standard" ]; then
            echo "[init]   standard 档须: python3 \"$SCRIPT_DIR/planctl.py\" add --plan-dir \"$PWD\" --section fmea --json '<FMEA 条目>'（否则 FMEA 门拒锁）"
        fi
        # [2026-12-07 task-satellite-migration-20261207] 模板声明激活卫星（通用激活机制）。
        # What: 按 template_type 派生默认 activations 并逐条 planctl add 落库；空=无额外激活（段缺省合法）。
        # Why: 核心 SKILL.md 去规则编号后卫星按需激活；init 落默认激活面，hook 只注入已激活卫星，
        #      未激活卫星零注入。映射表=数据（按任务形态分类），机制不写死业务内容域；项目侧可追加/覆盖。
        # fail-open: 单条登记失败仅 WARN，不阻断 init。
        _act_json_lines=""
        case "${TEMPLATE_TYPE:-}" in
          code-edit|bugfix|refactor|script-dev|deployment|migration|schema-migration|performance-tuning|test-writing)
            _act_json_lines='{"skill_id":"task-dispatch","reason":"实现类改动需拆分与隔离派发","phases":"all","trigger":"任务跨 3+ 文件或需并行派发"}
{"skill_id":"verification-gate","reason":"实现类交付需全链路验证","phases":"final","trigger":"声明完成或 VC 终验时"}' ;;
          research|diagnostic|qc-defect|multiview-ref)
            _act_json_lines='{"skill_id":"plan-research-router","reason":"存在未知事实需调研路由","phases":"P1","trigger":"遇到未知报错/外部事实依赖"}
{"skill_id":"verification-gate","reason":"结论需证据链终验","phases":"final","trigger":"声明完成或 VC 终验时"}' ;;
          *)
            _act_json_lines="" ;;
        esac
        if [ -n "$_act_json_lines" ]; then
          while IFS= read -r _act_json; do
            [ -z "$_act_json" ] && continue
            if python3 "$SCRIPT_DIR/planctl.py" add --plan-dir "$PWD" --section activations --json "$_act_json" >/dev/null 2>&1; then
              echo "[init]   激活卫星: $(printf '%s' "$_act_json" | sed -E 's/.*"skill_id":"([^"]+)".*/\1/')"
            else
              echo "[init] WARN: 激活卫星登记失败（template_type=${TEMPLATE_TYPE:-general}）: $_act_json" >&2
            fi
          done <<EOF
$_act_json_lines
EOF
        fi
    else
        echo "[init] WARN: plan-state.json init 失败（rc=$_json_init_rc; JSON mode fail-open, 存量 MD 流程继续）" >&2
    fi
fi
# [2026-11-26 task-spec-consumption-chain S5] 规范候选扫描守卫（init 收尾，dry-run 安全默认）:
# What: plan-state.json 在位时调用 planctl.py spec-scan（不带 --write，仅打印候选 + 回执），成功
#       回显候选汇总行与「下一步: 加 --write 落盘候选处置」提示；planctl/项目根缺失、无权威源或
#       rc≠0 时仅一行 WARN，不阻断 init（与上方 planctl init 同 fail-open 范式）。
# Why: 规范散落项目多处，规划者手抄必漏；init 是计划生成第一触点，须把候选面与处置入口即时呈现。
#       禁 --write 默认落盘：未经规划者逐条判定的候选不得进入权威源（Rule 51.15/22.4e）。
_S5_PROJECT_ROOT="$(find_project_root || true)"
if [ ! -f "$SCRIPT_DIR/planctl.py" ]; then
    echo "[init] WARN: planctl.py 缺失，跳过 spec-scan（fail-open: 规划者须手动执行 spec-scan --dry-run）" >&2
elif [ ! -f "plan-state.json" ]; then
    echo "[init] WARN: plan-state.json 缺失，跳过 spec-scan（fail-open: 无权威源不扫描）" >&2
elif [ -z "$_S5_PROJECT_ROOT" ]; then
    echo "[init] WARN: 项目根探测失败，跳过 spec-scan（fail-open: 规划者须手动指定 --project-root）" >&2
else
    _s5_scan_out=""
    _s5_scan_rc=0
    _s5_scan_out="$(python3 "$SCRIPT_DIR/planctl.py" spec-scan --plan-dir "$PWD" --project-root "$_S5_PROJECT_ROOT" 2>&1)" || _s5_scan_rc=$?
    if [ "$_s5_scan_rc" -eq 0 ]; then
        _s5_scan_receipt="$(printf '%s\n' "$_s5_scan_out" | grep -m1 '^\[spec-scan\]' 2>/dev/null || true)"
        echo "[init] ${_s5_scan_receipt:-spec-scan 回执缺失（dry-run 完成）}"
        echo "[init]   下一步: 加 --write 落盘候选处置（python3 \"$SCRIPT_DIR/planctl.py\" spec-scan --plan-dir \"$PWD\" --project-root \"$_S5_PROJECT_ROOT\" --write）"
    else
        echo "[init] WARN: spec-scan 失败（rc=$_s5_scan_rc）— 不阻断 init（fail-open: 规划者须手动复核规范候选）" >&2
    fi
fi
# [2026-12-03 S45 task-gate-fix-20261203-e] 条15 拆分：silent attest/active-plan/research-channels 迁入 lib/is-finalize.sh
. "$IS_LIB_DIR/is-finalize.sh"
