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

# sed 替换段转义助手（render_template 专用）
# What: 把一段待嵌入 sed `s|pat|rep|` 替换段（rep）的值做转义，返回转义后字符串。
# Why: 值中的 `\`（转义引导）、`&`（sed 替换段 =「整个匹配」）、`|`（本渲染选定界符）
#   三者任一未转义都会破坏替换（`&` 会展开为被匹配的 token 字面量、`|` 会提前闭合
#   定界符、`\` 会吞掉后继字符）。`\` 必须**最先**处理，否则会二次转义后插入的 `\`。
#   sed 用 GNU 版（与本脚本 lane 定级写入段的既有 `sed -i` 调用同款 GNU 假设；
#   [2026-10-24 CR-fix NIT-2] 原注释硬编码「L694」行号已漂移（该 sed 现位于 lane 定级段），
#   改为按调用点描述引用，避免后续插行再次漂移）。
_sed_escape_repl() {
    local s="$1"
    s="${s//\\/\\\\}"   # \  -> \\   （先做：避免后续插入的反斜杠被再次转义）
    s="${s//&/\\&}"     # &  -> \&   （sed 替换段中 & 是「整个匹配」引用）
    s="${s//|/\\|}"     # |  -> \|   （本函数选定界符）
    printf '%s' "$s"
}

# HTML 注释区间剥离助手（残留校验专用）
# What: 读取 stdin，丢弃 `<!--` 起始行至 `-->` 结束行之间的所有行（含边界行），其余原样输出。
# Why: 残留校验的语义靶 = 待渲染**正文**里的未定义 token；HTML 注释是文档性内容，注释里
#   举例 token 名（如 `{{VAR}}`）是合法用法，不应触发 fail-closed。判例（2026-10-24 跨单元
#   冲突）：模板「渲染契约」注释含字面 `{{VAR}}`，若不过滤会让每个 init 全量 rc=1。
#   非注释行严格度不放松（真拼错照拦）。范围跨行注释亦正确（awk 区间模式）。
#   已知局限（[2026-10-24 CR-fix NIT-1]）：awk 区间模式遇到**未闭合** `<!--` 会吞掉其后
#   整个文件（区间永不结束）——此时该文件后半段的残留 token 逃过校验（漏拦，不会误拦）。
#   现网 7 个模板的 HTML 注释均配平（起止成对），无实害；若后续模板出现未闭合注释，属
#   模板缺陷，应在模板侧修复（本助手不做配平探测，避免引入括号配对状态机）。
_strip_html_comments() {
    awk '/<!--/,/-->/ {next} {print}'
}

# ============================================================================
# [2026-10-24 task-tplrender S3] render_template — 模板占位符脚本侧确定性渲染
#
# What: 对传入的文件路径做**就地**（in-place）替换，把模板内的机械占位符
#   {{VAR}}（主形态）换成 init 运行时的真实值；一次 sed 多 -e 表达式单遍完成。
#   维护者变量表（6 变量 × 来源 × 用途）：
#     {{TASK_ID}}           → basename "$PWD"
#                             来源：init 脚本运行 CWD 即 plans/<task-id>/（L56 CWD 守卫已保证）
#                             用途：计划目录名 = task-id（文件名/指针/日志的稳定标识）
#     {{TASK_NAME}}         → ${PROJECT_NAME:-project}
#                             来源：L395 第 1 位置参（缺省字面量 'project' 同源）
#                             用途：人类可读任务名；注意与目录名 task-id 可能不同
#     {{DATE}}              → ${DATE:-$(date +%Y-%m-%d)}
#                             来源：复用 L479 既有 $DATE 全局（未定义时现算，防御性）
#                             用途：计划日期（YYYY-MM-DD）
#     {{DATETIME}}          → $(date '+%Y-%m-%d %H:%M')
#                             来源：现算，分钟精度（无秒，避免逐次运行值漂移）
#                             用途：生成时间戳（YYYY-MM-DD HH:MM）
#     {{TASK_PLANNER_ROOT}} → $(cd "${SCRIPT_DIR}/.." && pwd)
#                             来源：L61 $SCRIPT_DIR（= <home>/skills/task-planner/scripts）的父目录
#                             用途：技能根绝对路径（引用模板/脚本/规则文档时的路径基）
#     {{PLAN_DIR}}          → $PWD
#                             来源：init 运行时的计划目录绝对路径
#                             用途：计划文件内绝对路径引用（与 TASK_ID 同指一目录，一相对一绝对）
#
# Why: 模板复制（copy_template）原为纯 cp 零替换——模板内任务ID/日期/路径等机械
#   占位符全靠模型生成后逐文件手工修正，易漏改/改错（用户 2026-10-24 投诉点）。
#   脚本侧在 init 时直接替换为真实值 → 确定性、零遗漏、可复现，模型不再需要手工
#   修占位符（用户 2026-10-24 裁决：渲染层落在 init 脚本内）。
#
# 实现取舍（sed 单遍 vs bash 内建逐行）：
#   选 sed 多 -e 单遍 in-place：① 无 bash 逐行读+重写的中间态与换行处理负担；
#   ② 与脚本既有风格一致（lane 定级写入段已用 GNU `sed -i`）；③ 值转义集中于 _sed_escape_repl。
#   放弃 bash `${line//pat/rep}` 逐行法：需自行保换行、大文件逐行 fork 慢、替换值含
#   换行时语义更复杂——收益不抵成本。
#   定界符选 `|`（避开路径 `/`，无需转义斜杠）；token 字面量 `{{`/`}}` 在 BRE 中
#   无需转义（`{`/`}` 非 BRE 元字符），故 pattern 段直接写字面量。
#
# 已知局限（低风险，由 S4 残留校验兜底）：替换值若**自身**含 `{{OTHER_VAR}}` 字样，
#   会被同遍 sed 的后续表达式二次替换（sed 逐表达式顺序处理，无法天然避免）。
#   真实取值域（任务名/绝对路径/日期）含此类字面量的概率可忽略；S4 残留校验捕获异常。
#
# 幂等（[2026-10-24 CR-fix BLOCKER-1] 语义收紧）: 调用侧只对本轮**新建**文件渲染，重复 init
#   对既有文件零触碰（幂等由「不渲染」保证，而非依赖「渲染为 no-op」）；函数自身对已渲染
#   文件仍为 no-op（无 token 匹配 → sed 不改内容），双保险。
# 接线（S4, 2026-10-24；[CR-fix BLOCKER-1] 收窄遍历面）：主流程对**本轮 copy_template 新建**
#   的计划文件（`_created_this_round` 列表）逐个调用一次；**不再** `for *.md` 全目录遍历——
#   否则重复 init 会对用户已 append 的 user-session-log.md 重跑旧形态映射，静默改写逐字记录
#   （违反 Rule 80.2 append-only），且记录中的 `{{FOO}}` 会误触残留校验阻断恢复。
#   任一文件 rc≠0 → init exit 1（fail-closed，VC-4 验收依赖）。
# rc 语义：0=成功（无 {{大写}} 残留）；2=残留未定义 token（stderr 列清单，fail-closed）；
#   1=文件不存在 / sed 失败（stderr 明确报错）。（非静默，遵守 §五 错误曝光）
# Usage: render_template <file-path>
# ============================================================================
render_template() {
    local file="$1"

    if [ ! -f "$file" ]; then
        echo "[init] WARN: render_template 跳过：文件不存在 ${file}" >&2
        return 1
    fi

    # 真实值来源（变量表见函数头注释）
    local task_id task_name date_val datetime_val skill_root plan_dir
    task_id="$(basename "$PWD")"
    task_name="${PROJECT_NAME:-project}"
    date_val="${DATE:-$(date +%Y-%m-%d)}"
    datetime_val="$(date '+%Y-%m-%d %H:%M')"
    skill_root="$(cd "${SCRIPT_DIR}/.." && pwd)"
    plan_dir="$PWD"

    # 逐值转义后嵌入 sed 替换段（& / \ / | 三者）
    local e_task_id e_task_name e_date e_datetime e_root e_plan
    e_task_id="$(_sed_escape_repl "$task_id")"
    e_task_name="$(_sed_escape_repl "$task_name")"
    e_date="$(_sed_escape_repl "$date_val")"
    e_datetime="$(_sed_escape_repl "$datetime_val")"
    e_root="$(_sed_escape_repl "$skill_root")"
    e_plan="$(_sed_escape_repl "$plan_dir")"

    # ---- 替换序列区 ----
    # A) 主形态 {{VAR}}（6 条，变量表见函数头）
    # B) 兼容旧形态映射（S4 追加，8 条；替换值复用上方已转义变量 e_*）
    #    兼容映射表（旧形态 → 映射目标）：
    #      {task-id}            → e_task_id    （计划目录名 = task-id）
    #      <task-id>            → e_task_id
    #      <task>               → e_task_id    （完整 task-id，不做前缀剥离）
    #      {task-name}          → e_task_name  （人类可读任务名）
    #      [Brief Description]  → e_task_name
    #      [DATE]               → e_date
    #      [YYYY-MM-DD HH:MM]   → e_datetime
    #      ${TASK_PLANNER_ROOT:-$HOME/.zcode/skills/task-planner} → e_root
    #    Why: 29 个 variant 模板现存旧形态零文本迁移的兼容兜底（一次性改写全部模板
    #      风险高、且项目级/自造模板不在仓内）——渲染层两种形态同时认，模板可渐进迁移。
    #      末条同时修 27 处 markdown 死串 bug：模板里该串位于 markdown 正文，不会像 shell
    #      那样展开，读者看到的是字面 `${...}`；渲染成技能根实际绝对路径后，正文引用
    #      （`/references/...` 后缀）直接可复制执行。替换只吃掉前缀串，后缀原样保留。
#    顺序约束（[2026-10-24 CR-fix NIT-3] 修正原措辞）: 原注释称「`<task-id>` 必须先于 `<task>`，
#      否则 `<task>` 吃掉 `<task-id` 前缀」，该理据**不成立**——两 pattern 各带闭合 `>`，
#      `<task>` 不匹配 `<task-id>` 内的子串（CR 探针实证：反序执行亦无 `-id>` 残留）。
#      故本序列中遗留替换表达式之间互不为前缀，顺序对结果无影响；下方仍按
#      `{task-id}`/`<task-id>`/`<task>` 的书写顺序排列，仅为便于人工对照映射表，非正确性约束。
    #    pattern 转义: `[Brief Description]`/`[DATE]`/`[YYYY-MM-DD HH:MM]` 的 `[`/`]`
    #      在 BRE 是字符类定界符 → 必须 `\[`/`\]`；`${TASK...}` 串的 `$`→`\$`、`.`→`\.`
    #      （`{`/`}` 在 BRE 非元字符，保持字面；`:-` 无需转义）。定界符仍为 `|`。
    if ! sed -i \
        -e "s|{{TASK_ID}}|${e_task_id}|g" \
        -e "s|{{TASK_NAME}}|${e_task_name}|g" \
        -e "s|{{DATE}}|${e_date}|g" \
        -e "s|{{DATETIME}}|${e_datetime}|g" \
        -e "s|{{TASK_PLANNER_ROOT}}|${e_root}|g" \
        -e "s|{{PLAN_DIR}}|${e_plan}|g" \
        -e "s|{task-id}|${e_task_id}|g" \
        -e "s|<task-id>|${e_task_id}|g" \
        -e "s|<task>|${e_task_id}|g" \
        -e "s|{task-name}|${e_task_name}|g" \
        -e "s|\[Brief Description\]|${e_task_name}|g" \
        -e "s|\[DATE\]|${e_date}|g" \
        -e "s|\[YYYY-MM-DD HH:MM\]|${e_datetime}|g" \
        -e "s|\${TASK_PLANNER_ROOT:-\$HOME/\.zcode/skills/task-planner}|${e_root}|g" \
        "$file"; then
        echo "[init] WARN: render_template 失败：sed 就地替换出错 ${file}" >&2
        return 1
    fi

    # ---- 残留校验（fail-closed, S4 / VC-4）----
    # What: 渲染后扫描未定义的 `{{全大写}}` 形态 token（ERE '\{\{[A-Z_][A-Z_0-9]*\}\}'），
    #   命中 → stderr 列 token 清单 + return 2（由调用方判定 init 整体 exit 1）。
    # Why: 渲染层契约是「渲染后无未定义 {{VAR}} 残留」。残留 = 模板新增了渲染表未覆盖的
    #   token（或拼错），属渲染缺陷——静默放行会让模型再次陷入手工修正（本任务要消灭的
    #   故障模式），故 fail-closed 阻断（§五 错误必须曝光）。
    # 不误伤边界（有意收窄校验面）:
    #   ① 只认 `{{`+大写/下划线+`}}`——语义占位如尖括号中文 `<用户原话>`、小写
    #      `{placeholder}`、普通方括号文本 `[TODO]` 均不在校验面（它们是给规划者/读者的
    #      人读占位，不是渲染变量）；② 旧形态 8 条已在上一段消费完毕，本轮不再校验其残留
    #      （旧形态与普通 markdown 文本歧义大，如 `[DATE]` 可能是有意保留的字面示例）；
    #   ③ grep 无匹配 rc=1 但处于管道末端 tr 之后，赋值语句整体 rc=0（set -e 安全）。
    #   ④ [2026-10-24 裁决 B] **HTML 注释区间豁免**：先经 _strip_html_comments 丢弃
    #      `<!-- ... -->` 区间再扫描——注释里的 token 名举例（如 `{{VAR}}`）是文档性内容，
    #      非待渲染正文；不豁免会让模板「渲染契约」注释自触雷（跨单元冲突判例，见助手注释）。
    #      非注释行严格度不放松。调用侧 gate 用同一过滤器（口径一致，避免 FAIL 行误列注释 token）。
    local residual
    residual="$(_strip_html_comments < "$file" | grep -oE '\{\{[A-Z_][A-Z_0-9]*\}\}' 2>/dev/null | sort -u | tr '\n' ' ')"
    if [ -n "$residual" ]; then
        echo "[render] 残留未定义 token: ${residual}（文件: ${file}，fail-closed）" >&2
        return 2
    fi

    return 0
}

# ============================================================================
# [2026-10-05 task-v131 Phase 2] inject_requirement_block —
# Rule 51.1「🎯 用户需求原文」+ 第 4 锚「🧮 根源覆盖表」（Rule 53.1 载体）
# 区块的生成面注入兜底（审计 H-3 清账 + critic P1-3 对称性修复）
#
# What: 对任何刚生成/复制完成的 task_plan.md——两个区块锚**各自独立判断**：
#   锚 A `## 🎯 用户需求原文` / 锚 B `根源覆盖表`，缺哪个补哪个（模板已含其一
#   则只注入缺的那个；两者都缺则一次插入两个区块：🎯 区块在前、🧮 区块紧随其后，
#   格式对齐主模板 task_plan.md 现有同名区块）；非 mini 档 → 在第一个 `## Goal`
#   标题行之前插入脚手架（即头部「空行/HTML 注释/frontmatter 定界」块之后；无
#   Goal 行 → 头部块之后的首正文行之前；首行即正文时回落第 1 行）；占位符保留供
#   规划者填写；两锚俱在（主模板/rule-enhancement 变体自带载体）→ echo 一行
#   INFO 跳过。
# Why: 29 个 variant 模板零载体（审计 H-3）——前序单元只给了主模板+
#   rule-enhancement 变体载体；生成面注入是最后兜底，保证任何模板生成的新
#   计划必有 Rule 51.1 载体（计划侧零兜底修复）。critic P1-3：根源覆盖表无
#   锁定门与 51.1 三锚不对称 → 53.5 定稿「attest 51.1 门第 4 锚=根源覆盖表」，
#   生成面同步兜底（非 mini 计划两区块必在位，「不适用+定性理由」声明由规划者
#   在表格区填写，注入脚手架保留占位）。fail-open 设计：注入失败
#   （awk/写文件/磁盘/权限）仅 stderr 警告后继续 init、函数恒 return 0——
#   注入是增强而非前置依赖：缺区块不应阻断 6 文件校验与活跃指针写入，
#   规划者仍可手补（attest 侧四锚门另行把关）。
#   mini 豁免（Rule 38.2 区块白名单）：mini-lite 白名单仅 Goal/VC/执行范围
#   限制表/单 Phase/Handoff 表，增仪式区块=模板违约（selftest-plan-tier
#   断言）→ mini 档跳过注入。判定沿用脚本内既有分流变量/文件标记（二者或）：
#     ① TASK_PLAN_SRC=variant/mini-lite-type.md（L195 tier 分流路由产物）
#     ② 产物含 `plan_tier: mini` 标记（mini-lite 模板 :2 frontmatter /
#        auto-tier 命中标记 L256-258）
#   ①②都未命中而 PLAN_TIER=mini 且 variant 定制优先（L191-197 忽略场景）时，
#   产物实为中档定制 → 不豁免照注入（中档计划必须载 Rule 51.1/53.1 区块）。
# 幂等：锚 A/锚 B 独立判断，已含者永不重复插入；task_plan.md 已存在走
#   skip 分支的重复 init 再入本函数亦被锚判定短路。
# 插入量=🎯 脚手架 10 行（空行分隔符 1 + 9）；🧮 脚手架 11 行（空行分隔符 1
#   + 10，含 HTML 注释 2 行+四列表+占位行，格式对齐 templates/task_plan.md :19-25）；
#   双缺场景共写 21 行。
# [2026-11-26 task-spec-consumption-chain S5] 锚 C「🔒 规范基线（Rule 51.15）」兜底注入：
#   What: 新增第三锚独立判定（grep '规范基线'），缺则于锚 B 脚手架之后插入 9 列表格
#         （spec_id/约束原文/来源锚/双向判定式/来源 sha256/槽/校验命令/适用S-unit/结果）
#         + 1 行占位说明 + 1 行示例行（格式与 planctl render / check-spec-baseline.sh 消费列同序）；
#         三锚俱在才 echo INFO 跳过；双区块注入消息同步补锚 C 文案。
#   Why: 事故形态=正式计划零规范基线，而旧注入只覆盖 51.1/53.1 两锚，模板未携带即永久缺位；
#         规范基线是 22.4e 派发携带与 attest 硬门的事实源，生成面必须全档位兜底。
#   Gate 2 的 mini 白名单豁免只作用于锚 A/锚 B（原行为逐字保留）；锚 C 对 mini/l0/trivial
#         全档位注入，l0-lite/trivial 三文件缩减档（TRIVIAL_CODE_TIER=1 / plan_tier: l0-lite）
#         除外并输出 INFO（零 attest 通道无需基线门）。
#   插入量=锚 C 脚手架 5 行（空行分隔 1 + 说明 1 + 表头 1 + 分隔符 1 + 示例行 1）。
# ============================================================================
inject_requirement_block() {
    local file="task_plan.md"
    local scaffold insat inja injb injc _c_tail _sb_skip

    [ -f "$file" ] || return 0

    # Gate 1: 三锚独立判断（P1-3 双锚判据保留；S5 增锚 C=规范基线，全档位必填）
    # 锚 A = 51.1 需求原文区块；锚 B = 53.1 根源覆盖表；锚 C = 51.15 规范基线（grep「规范基线」字样）
    inja=0; injb=0; injc=0
    grep -q '## 🎯 用户需求原文' "$file" 2>/dev/null || inja=1
    grep -q '根源覆盖表' "$file" 2>/dev/null || injb=1
    grep -q '规范基线' "$file" 2>/dev/null || injc=1
    if [ "$inja" -eq 0 ] && [ "$injb" -eq 0 ] && [ "$injc" -eq 0 ]; then
        echo "[init] INFO: task_plan.md 已含 🎯 用户需求原文 + 🧮 根源覆盖表 + 🔒 规范基线 三区块（模板自带载体）— 注入跳过"
        return 0
    fi

    # Gate 2: mini 档豁免（Rule 38.2 白名单；判定见函数头注释 ①②）只作用于锚 A/锚 B。
    # S5: 原「直接 return 0」改为仅清零 A/B 注入标志，锚 C 不受 mini 豁免影响继续注入；
    #     mini 且三锚俱缺时仍先输出原 INFO 文案，既有 A/B 豁免形态不变。
    if [ "$inja" -eq 1 ] || [ "$injb" -eq 1 ]; then
        if [ "$TASK_PLAN_SRC" = "variant/mini-lite-type.md" ] \
           || grep -q 'plan_tier: mini' "$file" 2>/dev/null; then
            echo "[init] INFO: mini 档豁免（Rule 38.2 区块白名单）— 不注入 🎯 用户需求原文/🧮 根源覆盖表 区块"
            inja=0; injb=0
        fi
    fi
    # l0-lite/trivial 三文件缩减档（零 attest 通道）：锚 C 亦不注入，输出 INFO 留痕。
    _sb_skip=0
    case "${PLAN_TIER:-}" in l0-lite|trivial) _sb_skip=1 ;; esac
    case "${TEMPLATE_TYPE:-}" in *l0-lite*) _sb_skip=1 ;; esac
    if [ "${TRIVIAL_CODE_TIER:-0}" = "1" ]; then _sb_skip=1; fi
    if grep -q 'plan_tier:[[:space:]]*l0-lite' "$file" 2>/dev/null; then _sb_skip=1; fi
    if [ "$injc" -eq 1 ] && [ "$_sb_skip" -eq 1 ]; then
        echo "[init] INFO: l0-lite/trivial 三文件缩减档豁免 — 不注入 🔒 规范基线 区块（零 attest 通道）"
        injc=0
    fi
    if [ "$inja" -eq 0 ] && [ "$injb" -eq 0 ] && [ "$injc" -eq 0 ]; then
        return 0
    fi

    # 插入位计算: 第一个 `## Goal` 标题行之前；无 Goal 行 → 文件头部注释块
    # （顶部连续的 空行 / HTML 注释行 / --- frontmatter 定界行）之后
    insat="$(grep -n '^## Goal' "$file" | head -n1 | cut -d: -f1)"
    if [ -z "$insat" ]; then
        # Why 用 awk 单遍扫描而非 shell 循环: 头部判定需跟踪多行 HTML 注释
        # 开闭状态（<!-- ... --> 跨行），awk 变量比 shell 临时文件干净
        # [2026-10-05 task-v131 CR-fix P1-1] 原 awk 在 { } 块内使用 pattern-action
        # 混合形式（`:154-186 区段`）gawk/mawk 均报 syntax error → 命令替换吞错
        # 置 insat=1 插文件顶、破坏 frontmatter，且 fail-open WARN 永不触发（与函数头
        # 文档不符）。整体重写为顶层 if/else 语句链 + END，语义不变=记录最后一个
        # 空行/分隔行位置作为插入点（frontmatter 注释块之后）。同步修正 :99 函数头
        # 「插文件头部注释块之后」不实描述与 :158 旧注释「mawk 不支持 || &&」错误
        # 前提（原行为 mawk 1.3.4 / gawk 5.2.1 实测均支持 || &&，该注释无实据）。
        # [2026-10-05 task-v131 CR-fix P1-1b] 注释开闭判定修正：
        # ① 单行自闭注释（含 --> 一行内闭合）原被误置 cmt=1；
        # ② 多行注释闭行若 --> 前有其它文本（如 "     multi-line note -->"），
        #    行首锚定正则 ^--> / ^[[:space:]]*--> 均不命中 → cmt 永不复位 →
        #    后续正文行全被吞为「注释内部」→ last 滑到文件尾 → 插入点越界
        #    （insat=文件行数+1，脚手架静默丢失，实测 insat=6/5 行文件）。
        # 修法：闭行判定改为「行内含 -->」（自闭注释与多行闭行同命中，cmt 复位）。
        insat="$(awk '
            {
                if (done) next
                # 首行即正文（非空行/非 HTML 注释开/非 frontmatter 定界）→ 插文件顶
                if (NR==1 && $0 !~ /^[[:space:]]*$/ && $0 !~ /^<!--/ && $0 !~ /^---$/) { print 1; done=1; exit }
                # 行内含 -->（自闭注释行 或 多行注释闭行，闭行 --> 前可带任意文本/缩进）
                # → 注释态复位，头部块记到本行
                if ($0 ~ /-->/) { cmt=0; last=FNR; next }
                # 空行 / frontmatter 定界行属头部块
                if ($0 ~ /^[[:space:]]*$/ || $0 ~ /^---$/) { last=FNR; next }
                # 多行 HTML 注释开（<!-- 起且本行未闭合，上一 if 已排除）
                if ($0 ~ /^<!--/) { cmt=1; last=FNR; next }
                # 多行 HTML 注释内部行（既非开也非闭）
                if (cmt) { last=FNR; next }
                # 首个正文行 → 头部块止于上一行（插入点=本行行号，即"之后"）
                print FNR; done=1; exit
            }
            END { if (!done) print (last>0 ? last+1 : 1) }
        ' "$file" 2>/dev/null)"
        if [ -z "$insat" ]; then
            # [2026-10-05 task-v131 CR-fix P1-1] awk 失败原本仅 `|| insat=""` 静默回落
            # insat=1，fail-open WARN 永不触发（与 :107-110 文档不符）。改为显式
            # WARN 到 stderr 后回落（fail-open 语义保留：仅警告不阻断 init）
            echo "[init] WARN: 需求区块插入位计算失败（awk 扫描异常）— 回落第 1 行注入（fail-open: 规划者可复核插入位置）" >&2
            insat=1
        fi
    fi

    # 脚手架落临时文件（quoted heredoc: 占位符 <...> 与 ** 须原样保留，禁展开）
    # 双区块独立拼接：缺哪个注入哪个；双缺=🎯 在前 🧮 紧随（主模板 :19-25 顺序）
    scaffold="$(mktemp)" || {
        echo "[init] WARN: 需求区块注入失败（mktemp 失败）— 继续 init（fail-open: 注入是增强非前置依赖，规划者可手补）" >&2
        return 0
    }
    if [ "$inja" -eq 1 ]; then
        cat > "$scaffold" <<'EOF'
## 🎯 用户需求原文（Rule 51.1 — 逐条抄录，禁转译/缩写/合并）
<!-- 2026-10-05 task-v131：init 注入载体（审计 H-3 清账；Rule 51.1 计划侧零兜底修复）。R 行=用户原话逐条编号；映射=每条核心需求 ≥1 VC；本脚手架由规划者填写后 attest 校验 -->

- **R1**: 「<用户原话第 1 条，逐字抄录，禁转译>」

### R→VC 映射（Rule 51.2 验证机制先行）
| R | 映射 VC | 覆盖判据（可观察证据形态） |
|---|---------|---------------------------|
| R1 | VC-1 | <判据：计数=0/文件在位+绝对路径/命令输出形态> |
EOF
    fi
    if [ "$injb" -eq 1 ]; then
        # 双缺场景补空行分隔 🎯/🧮 两区块；单缺场景（仅注 🧮）前补空行与上文隔开
        printf '\n' >> "$scaffold"
        cat >> "$scaffold" <<'EOF'
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
<!-- 2026-10-05 task-v131：Rule 53.1 载体（critic P1-3 对称性修复：attest 51.1 门第 4 锚=根源覆盖表，
     53.5 定稿）；结果级需求（确保质量/性能/可靠类）必须分解生产管线逐工序审计缺陷面；
     非结果级（单点动作）任务须写「不适用（非结果级需求）」+一句定性理由（53.1 禁裸豁免，
     attest/终验可核）；attest 锚级 grep 本区块标题/字样判定在位 -->

| 工序 | 缺陷面 | 修复点 | VC |
|------|--------|--------|----|
| <工序 1> | <此工序削弱该结果的缺陷/缺口，无则"无"> | <修复 S-unit/Phase> | <VC-n> |
EOF
    fi
    # [2026-11-26 S5] 锚 C 脚手架：插在锚 B 之后（同一 insat 位、追加写），9 列顺序与
    # check-spec-baseline.sh:81-90 抽取器及 planctl render 的扩列视图严格一致，禁改表头/删列。
    if [ "$injc" -eq 1 ]; then
        printf '\n' >> "$scaffold"
        cat >> "$scaffold" <<'EOF'
## 🔒 规范基线（Rule 51.15 — 全档位必填）
<!-- 2026-11-26 task-spec-consumption-chain S5：init 锚 C 兜底（全档位，mini 不豁免；l0-lite/trivial 三文件缩减档除外）。占位说明: 下表 SPEC-1 为占位示例行，规划者须依 init 末尾 spec-scan 回执的 SRC-<n> 逐条替换为真值（禁留空；无硬约束写 none-justified+理由）；9 列顺序=render/check-spec-baseline.sh 消费口径，禁改表头/删列；随 task_plan.md 纳入 SHA-256 锁定 -->
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽/类别 | 校验命令 | 适用S-unit | 结果 |
|---------|-------------------|------------------|-----------|------------|--------|---------|-----------|------|
| SPEC-1 | <约束原文逐字抄录，禁转译/缩写> | <真实存在的 path:line> | <如 4s≤单镜≤12s；越界即 FAIL，禁 NOTE 豁免> | <来源文件 sha256 前 12 位> | <hard/naming/rhythm/language/reference> | <可执行的校验命令> | <S<n> 或 *> | <PASS/FAIL/待核验> |
EOF
    fi
    # 在 insat 行之前打印脚手架 + 1 行空行分隔（保住 markdown 结构；写入行数
    # =🎯 9 行 / 🧮 10 行 / 双缺 9+1+10，见函数头「插入量」注释）
    if ! awk -v f="$scaffold" -v insat="$insat" '
        NR==insat && !done { while ((getline s < f) > 0) print s; print ""; done=1 }
        { print }
    ' "$file" > "${file}.v131tmp" 2>/dev/null; then
        # fail-open（见函数头 Why）: awk 失败 → stderr 警告，清理，继续 init
        echo "[init] WARN: 需求区块注入失败（awk 写出异常）— 继续 init（fail-open: 注入是增强非前置依赖，规划者可手补）" >&2
        rm -f "${file}.v131tmp" "$scaffold"
        return 0
    fi
    if ! mv "${file}.v131tmp" "$file" 2>/dev/null; then
        # fail-open: 磁盘/权限类写回失败同样不中断 init
        echo "[init] WARN: 需求区块写回失败（磁盘/权限）— 继续 init（fail-open: 注入是增强非前置依赖，规划者可手补）" >&2
        rm -f "${file}.v131tmp" "$scaffold"
        return 0
    fi
    rm -f "$scaffold"
    # S5: 锚 C 文案作为追加尾巴；injc=0 时为空串 → 原 A/B 三分支消息逐字节不变。
    _c_tail=""
    if [ "$injc" -eq 1 ]; then
        _c_tail=" + 🔒 规范基线（Rule 51.15 全档位必填, task-spec-consumption-chain S5；规划者据 spec-scan 回执逐条处置后 attest 锁定）"
    fi
    if [ "$inja" -eq 0 ] && [ "$injb" -eq 0 ] && [ "$injc" -eq 1 ]; then
        echo "    [init] 🔒 规范基线 脚手架已插入（Rule 51.15 全档位兜底, task-spec-consumption-chain S5；mini 不豁免；规划者据 spec-scan 回执填写 9 列后 attest 校验）"
    elif [ "$inja" -eq 1 ] && [ "$injb" -eq 1 ]; then
        echo "    [init] 🎯 用户需求原文 + 🧮 根源覆盖表${_c_tail} 双脚手架已插入（Rule 51.1/53.1 生成面兜底, task-v131 P1-3；规划者填写 R 行/映射/覆盖表后 attest 校验）"
    elif [ "$inja" -eq 1 ]; then
        echo "    [init] 🎯 用户需求原文${_c_tail} 脚手架已插入（Rule 51.1 生成面兜底, task-v131；规划者填写 R 行+映射后 attest 校验；🧮 根源覆盖表已含于模板）"
    else
        echo "    [init] 🧮 根源覆盖表${_c_tail} 脚手架已插入（Rule 53.1 载体, critic P1-3；🎯 用户需求原文已含于模板；规划者填表或写「不适用+定性理由」后 attest 校验）"
    fi
    return 0
}

# ============================================================================
# [2026-10-07 task-v143 CR-fix F-1] inject_evidence_goal_block —
#   Rule 58 计划载体生成面兜底（镜像 inject_requirement_block 范式，task-v131 先例）。
#
# What:
#   variant 路由任务（cp variant/<x>-type.md task_plan.md 直拷，含 research-type.md——
#   恰是 Rule 58 的首要覆盖面）的产物不含主模板新增的「🔍 证据面清单」「🎯 核心目标达成裁决」
#   双区块；本函数对缺锚产物按同一脚手架兜底注入，使 58.1/58.7「init 全任务注入」声明在
#   主模板与 variant 双路径下均成立。
#
# Why:
#   Rule 58 的任务级强制依赖模板载体（58.7 消费侧声明）；仅主模板携带而 variant 零载体 =
#   调研/分析类任务（research-type 路由）恰成覆盖盲区（CR F-1 MAJOR，2026-10-07）。
#   与 51.1 注入兜底（task-v131 因 29 variant 零载体补建）同构。
#
# 语义（与 inject_requirement_block 同范式）:
#   幂等：锚 C（证据面清单）/锚 D（达成裁决）独立判断，已含者永不重复插入；重复 init 走
#   skip 分支再入本函数亦被锚判定短路。mini 档豁免（Rule 38.2，判定同 51.1 函数：mini-lite
#   路由或 plan_tier: mini 标记）。插入位=「## Current Phase」行之前（对齐主模板区块序）；
#   无该行回落「## Goal」行之前；再无（极端残缺模板）→ stderr WARN 跳过（fail-open：
#   注入是增强非前置依赖，规划者可手补），不阻断 init。
# 插入量=🔍 脚手架 13 行（含 HTML 注释 4+空行分隔）+🎯 脚手架 16 行（含 HTML 注释 5）
#   +区块间空行 1；双缺共写 30 行；单缺按需。内容与 templates/task_plan.md 对应区块一致。
# ============================================================================
inject_evidence_goal_block() {
    local file="task_plan.md"
    local insc insd insat scaffold

    [ -f "$file" ] || return 0

    # Gate 1: 双锚独立判断
    insc=0; insd=0
    grep -q '## 🔍 证据面清单' "$file" 2>/dev/null || insc=1
    grep -q '## 🎯 核心目标达成裁决' "$file" 2>/dev/null || insd=1
    if [ "$insc" -eq 0 ] && [ "$insd" -eq 0 ]; then
        echo "[init] INFO: task_plan.md 已含 🔍 证据面清单 + 🎯 核心目标达成裁决 双区块（模板自带载体）— 注入跳过"
        return 0
    fi

    # Gate 2: mini 档豁免（Rule 38.2 白名单，与 inject_requirement_block 同判定）
    if [ "$TASK_PLAN_SRC" = "variant/mini-lite-type.md" ] \
       || grep -q 'plan_tier: mini' "$file" 2>/dev/null; then
        echo "[init] INFO: mini 档豁免（Rule 38.2 区块白名单）— 不注入 🔍 证据面清单/🎯 核心目标达成裁决 区块"
        return 0
    fi

    # 插入位：优先「## Current Phase」行前（主模板区块序）；回落「## Goal」行前；
    # 均无 → WARN 跳过（fail-open，不阻断 init）
    insat="$(grep -n '^## Current Phase' "$file" | head -n1 | cut -d: -f1)"
    if [ -z "$insat" ]; then
        insat="$(grep -n '^## Goal' "$file" | head -n1 | cut -d: -f1)"
    fi
    if [ -z "$insat" ]; then
        echo "[init] WARN: Rule 58 区块插入位未找到（无 Current Phase/Goal 锚行）— 跳过注入（fail-open: 规划者可手补双区块）" >&2
        return 0
    fi

    # 脚手架落临时文件（quoted heredoc: 占位符原样保留，禁展开）；双区块独立拼接
    scaffold="$(mktemp)" || {
        echo "[init] WARN: Rule 58 区块注入失败（mktemp 失败）— 继续 init（fail-open: 注入是增强非前置依赖，规划者可手补）" >&2
        return 0
    }
    if [ "$insc" -eq 1 ]; then
        cat > "$scaffold" <<'EOF'
## 🔍 证据面清单（Rule 58.1 — 调研/分析/评估/归因类任务计划期必填）
<!-- 2026-10-07 task-v143：init 注入载体（CR F-1 修复，镜像 51.1 注入兜底范式）。适用判定:产出=结论/判断/建议/原因解释的任务；
     豁免: 纯执行类任务(单点动作)填 `n/a（纯执行类）`;对标面豁免仅限 58.2 两种登记理由,禁裸豁免 -->
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚（54.5 格式） | 状态 |
|--------|------------------|---------|---------------------|------|
| ① 自身样本 | （自身内容/产品/数据） | | | ☐ |
| ② 对标样本（58.2 强制） | （竞品/同类成功案例/历史基线，≥1 个可指名） | | | ☐ |
| ③ 外部约束 | （平台规则/市场环境/算法机制） | | | ☐ |

> 归因类结论（为什么没流量/为什么不如人）在 ② 未完成第一手取证前禁止产出（58.2 无对标取证=无据结论）。
EOF
    fi
    if [ "$insd" -eq 1 ]; then
        # 双缺/单缺场景统一前补空行与上文隔开
        printf '\n' >> "$scaffold"
        cat >> "$scaffold" <<'EOF'
## 🎯 核心目标达成裁决（Rule 58.5 — 含目标型需求([目标]标注)的任务终验必填）
<!-- 2026-10-07 task-v143：init 注入载体（CR F-1 修复）。58.4 手段/目标二分在需求区 R 行标注 [手段]/[目标]；
     本区块终验时回收目标型需求的解决状态；not-solved/partial 禁止标 COMPLETE（58.5②） -->
| 字段 | 值 |
|------|-----|
| **目标型需求** | （R 行编号，如 R1/R3） |
| **裁决** | `solved` / `partial` / `not-solved`（三选一必填） |
| **解决证据锚** | （file#锚点/取证记录行；solved 必填） |
| **未解决面+原因** | （partial/not-solved 必填） |
| **已排除路径** | （not-solved 必填：试过什么+为何不行） |
| **下一步建议** | （not-solved 必填：可执行的下一步） |

> 纯手段型任务（用户只要动作/产物，无问题待解）可填 `n/a（纯手段型任务）`——须与需求区标注一致，禁裸豁免。
EOF
    fi
    # 在 insat 行之前打印脚手架 + 1 行空行分隔（保住 markdown 结构）
    if ! awk -v f="$scaffold" -v insat="$insat" '
        NR==insat && !done { while ((getline s < f) > 0) print s; print ""; done=1 }
        { print }
    ' "$file" > "${file}.v143tmp" 2>/dev/null; then
        echo "[init] WARN: Rule 58 区块注入失败（awk 写出异常）— 继续 init（fail-open: 注入是增强非前置依赖，规划者可手补）" >&2
        rm -f "${file}.v143tmp" "$scaffold"
        return 0
    fi
    if ! mv "${file}.v143tmp" "$file" 2>/dev/null; then
        echo "[init] WARN: Rule 58 区块写回失败（磁盘/权限）— 继续 init（fail-open: 注入是增强非前置依赖，规划者可手补）" >&2
        rm -f "${file}.v143tmp" "$scaffold"
        return 0
    fi
    rm -f "$scaffold"
    if [ "$insc" -eq 1 ] && [ "$insd" -eq 1 ]; then
        echo "    [init] 🔍 证据面清单 + 🎯 核心目标达成裁决 双脚手架已插入（Rule 58.1/58.5 生成面兜底, task-v143 CR-fix F-1；规划者填写取证行/裁决表后 attest 复核）"
    elif [ "$insc" -eq 1 ]; then
        echo "    [init] 🔍 证据面清单 脚手架已插入（Rule 58.1 生成面兜底, task-v143；🎯 核心目标达成裁决已含于模板）"
    else
        echo "    [init] 🎯 核心目标达成裁决 脚手架已插入（Rule 58.5 生成面兜底, task-v143；🔍 证据面清单已含于模板）"
    fi
    return 0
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

# [2026-10-15 task-v176 D4] user-session-log append-only 完整性基线 .session-log-baseline（Rule 80.2 机器承载）
# What: user-session-log.md 存在且基线未建时，写 `.session-log-baseline` =
#       「<首条目行 sha256> <条目数>」单行（首条目=首个 `## #[0-9]` 行；无条目时记 `- 0`——
#       模板占位行 `## #N` 因 N 非数字不计入条目，沿用 SESSION-LOG GATE 既有口径）。
# Why: 专档「append-only 只写不改」（Rule 80.2）此前无完整性载体——历史改写/删条机器不可检测，
#      而 task_plan.md 有 SHA-256 锁=记录强度倒挂（S1-7：用户原话权威源反成最弱载体）。
#      check-complete.sh SESSION-LOG GATE enforce 档据此校验「现存条目数 ≥ 基线条目数 ∧ 现存首条目
#      sha == 基线 sha」（禁删条/禁改首条；append 新条目合法——条目数只增不减、首条冻结不变）。
# 幂等: 基线已存在（重复 init）→ 不重建（重生成会重置完整性锚=让篡改后重跑 init 洗白，须保冻结语义）。
# 档位: 非 trivial 档强制建档路径生成；trivial 档 user-session-log 按需创建（Change #7），
#       文件缺席时本块自然跳过——首次建档由后续 append 触发场景兜底（基线缺失时 GATE fail-open）。
if [ -f "user-session-log.md" ] && [ ! -f ".session-log-baseline" ]; then
    _sl_first_line="$(grep -m1 -E '^## #[0-9]' "user-session-log.md" 2>/dev/null || true)"
    if [ -n "$_sl_first_line" ]; then
        _sl_first_rec="$(printf '%s\n' "$_sl_first_line" | sha256sum | awk '{print $1}')"
    else
        _sl_first_rec="-"
    fi
    _sl_entry_n="$(grep -cE '^## #[0-9]' "user-session-log.md" 2>/dev/null || true)"
    case "${_sl_entry_n:-}" in ''|*[!0-9]*) _sl_entry_n=0 ;; esac
    printf '%s %s\n' "$_sl_first_rec" "$_sl_entry_n" > ".session-log-baseline"
    echo "    [init] .session-log-baseline created (task-v176 D4: first-entry-sha=${_sl_first_rec:0:12}… entries=${_sl_entry_n}, append-only 完整性基线)"
fi

# [2026-10-11 task-v167 Rule 38.7] 执行通道（lane）定级接线：计划文件创建后调 lane-detect.sh 对
# 当前 git 状态判定（BASE=env TASK_LANE_BASE, 默认 HEAD；非 git 仓/判不定 → lane-detect 兜底 L1,
# fail-safe 向重侧）。lane=执行通道, 与 plan_tier=模板轻重正交（两者并存写入计划头）。
# 写入行 execution_lane: L0|L1|L2 供 check-complete.sh L0 门组消费（缺 L1 行=零行为变化）。
# [2026-12-02 task-tpi-p0-fixes] scope/tier 优先：显式 l0-lite 或仓库外/零实现改动 scope 默认 L0；
# 全仓脏状态仅作 fallback，且与 scope 判定冲突时 WARN，不得把其他会话脏文件算成本任务 L2。
# [2026-12-03 I2] fallback 收窄：scope 文件列表可解析时只喂 scope 路径给 lane-detect（--paths），
# 未声明 scope 仍按全仓（stderr 一行提示）；scope 外脏文件不再抬升本任务 lane。
if [ -f "task_plan.md" ] && [ -f "${SCRIPT_DIR}/lane-detect.sh" ]; then
    # 2>/dev/null + || true: 判不定 rc=2（非 git 仓/BASE 无效）不得经 set -e 传播中断 init 主流程
    #（lane-detect 已兜底 stdout 输出 L1, 此处取不到合法值时同样兜底 L1——fail-safe 向重侧）
    # [M1/M5-fix 2026-10-14] TRIVIAL_CODE_TIER=1 时传 --trivial，使 lane-detect 统一判定面内
    # 可审计「代码文件改动可进 L0」的 trivial 例外（取代原 L640 覆写：lane-detect L1 → init-session 强制 L0
    # 的分离判定逻辑，使 Rule 38.7 禁令与 trivial 例外在同一判定点内显式调和）。
    _lane_source="lane-detect"
    _lane_scope_hint="${TASK_SCOPE_FILE_LIST:-}"
    _lane_repo_outside=0
    _lane_scope_has_impl=0
    _lane_scope_has_files=0
    # [2026-12-03 I2] 解析后的非空 scope 路径：既供 tier/仓库外判定，也供 fallback --paths 使用。
    # What: 保留修剪后的路径而非丢弃；Why: 全仓 fallback 把 scope 外脏文件算进 L2（本单元修复点）。
    _lane_scope_paths=()
    if [ -n "$_lane_scope_hint" ]; then
        _lane_scope_has_files=1
        IFS=',' read -r -a _lane_scope_arr <<< "$_lane_scope_hint"
        _repo_root_for_lane="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
        for _sf in "${_lane_scope_arr[@]}"; do
            _sf="$(printf '%s' "$_sf" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
            [ -z "$_sf" ] && continue
            _lane_scope_paths+=("$_sf")
            case "$_sf" in
                *.sh|*.ts|*.cjs|*.js|*.py|*.json|*.mjs|*.tsx|*.jsx|*.go|*.rs|*.java|*.c|*.cc|*.cpp|*.h|*.hpp)
                    _lane_scope_has_impl=1 ;;
            esac
            case "$_sf" in
                /*)
                    case "$_sf" in
                        "$_repo_root_for_lane"/*) : ;;
                        *) _lane_repo_outside=1 ;;
                    esac
                    ;;
            esac
        done
    fi
    _lane_scope_zero_impl=0
    if [ "$_lane_scope_has_files" -eq 1 ] && [ "$_lane_scope_has_impl" -eq 0 ]; then
        _lane_scope_zero_impl=1
    fi

    _lane_scope_prefers_l0=0
    case "${PLAN_TIER:-}" in l0-lite|l0|trivial) _lane_scope_prefers_l0=1 ;; esac
    if [ "${TRIVIAL_CODE_TIER:-0}" = "1" ]; then _lane_scope_prefers_l0=1; fi
    if [ "$_lane_repo_outside" -eq 1 ] || [ "$_lane_scope_zero_impl" -eq 1 ]; then _lane_scope_prefers_l0=1; fi

    # fallback + scope/tier 优先决策。[2026-12-03 I2] scope 可解析时只按 scope 路径判定：
    # What: lane-detect 加 --paths 限定脏状态统计面；Why: 原全仓 --diff HEAD 会把别的会话/任务的脏文件
    # 算成本任务 L2。scope 未声明时保持原全仓调用（逐字不变），仅补一行 stderr 提示判定口径。
    _lane_scope_paths_declared=0
    if [ "${#_lane_scope_paths[@]}" -gt 0 ]; then
        _lane_scope_paths_declared=1
    fi
    _lane_fallback=""
    _lane_fallback_source="lane-detect-fallback"
    if [ "$_lane_scope_paths_declared" -eq 1 ]; then
        _lane_scope_arg="$(IFS=,; printf '%s' "${_lane_scope_paths[*]}")"
        if [ "${TRIVIAL_CODE_TIER:-0}" = "1" ]; then
            _lane_fallback="$(bash "${SCRIPT_DIR}/lane-detect.sh" --diff "${TASK_LANE_BASE:-HEAD}" --paths "$_lane_scope_arg" --trivial 2>/dev/null)" || true
        else
            _lane_fallback="$(bash "${SCRIPT_DIR}/lane-detect.sh" --diff "${TASK_LANE_BASE:-HEAD}" --paths "$_lane_scope_arg" 2>/dev/null)" || true
        fi
        _lane_fallback_source="lane-detect-scope-fallback"
    else
        echo "[init] lane-detect scope 未声明：按全仓脏状态判定（--diff ${TASK_LANE_BASE:-HEAD}）；可用 TASK_SCOPE_FILE_LIST 声明 scope，避免他任务脏文件污染 lane" >&2
        if [ "${TRIVIAL_CODE_TIER:-0}" = "1" ]; then
            _lane_fallback="$(bash "${SCRIPT_DIR}/lane-detect.sh" --diff "${TASK_LANE_BASE:-HEAD}" --trivial 2>/dev/null)" || true
        else
            _lane_fallback="$(bash "${SCRIPT_DIR}/lane-detect.sh" --diff "${TASK_LANE_BASE:-HEAD}" 2>/dev/null)" || true
        fi
    fi
    _lane_fallback="${_lane_fallback#execution_lane: }"; case "${_lane_fallback}" in L0|L1|L2) ;; *) _lane_fallback="L1" ;; esac

    if [ "$_lane_scope_prefers_l0" -eq 1 ]; then
        _lane="L0"
        _lane_source="scope/tier"
        if [ "$_lane_fallback" = "L2" ]; then
            echo "[init] WARN: lane-detect 回退检测判定 L2，但本任务 scope/tier 更轻（tier=${PLAN_TIER:-unset}, repo_outside=${_lane_repo_outside}, zero_impl_scope=${_lane_scope_zero_impl}）；优先采用 L0，避免全仓其他会话脏文件污染 lane（task-tpi-p0-fixes 2026-12-02；I2 2026-12-03）" >&2
            _lane_source="scope/tier-override-dirty-L2"
        fi
    else
        _lane="$_lane_fallback"
        _lane_source="$_lane_fallback_source"
        # 兜底冲突：fallback 判 L2，但 scope 信号明确轻量（仓库外/零实现改动）时保留 L0 并 WARN。
        # （显式 l0-lite 已在 prefers_l0 分支处理；此处覆盖非 l0-lite 但 scope 轻量的边界信号）
        if [ "$_lane" = "L2" ] && { [ "$_lane_scope_zero_impl" -eq 1 ] || [ "$_lane_repo_outside" -eq 1 ]; }; then
            echo "[init] WARN: lane-detect 回退检测判定 L2，但本任务 scope 更轻（repo_outside=${_lane_repo_outside}, zero_impl_scope=${_lane_scope_zero_impl}）；保留 L0，避免全仓其他会话脏文件污染 lane（task-tpi-p0-fixes 2026-12-02；I2 2026-12-03）" >&2
            _lane="L0"
            _lane_source="scope-override-after-dirty-fallback"
        fi
    fi
    _lane="${_lane#execution_lane: }"; case "${_lane}" in L0|L1|L2) ;; *) _lane=L1 ;; esac
    # 2i 而非 1i: 保持文件首行语义不变（自造模板 frontmatter 插入落在首行, 既有 selftest
    # plan-tier PT-24/27 断言 head -1；lane 行居第 2 行不位移任何既有首行锚）
    grep -qE '^[[:space:]]*execution_lane:' "task_plan.md" 2>/dev/null || sed -i "2i execution_lane: ${_lane}" "task_plan.md"
    echo "    [lane] execution_lane=${_lane} (source=${_lane_source})"
    # Why if 块式: set -e 下「[ ... ] && echo」尾链在 L1 时返回 1 会中断脚本（实测 selftest 回归）
    if [ "$_lane" = "L0" ]; then
        echo "    [lane] L0 微变更通道已激活（相关 selftest 子集+交付前 fresh 全量终验）"
    fi
fi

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
# [2026-10-05 task-v132 G3 R3] silent 路径锚哈希即时落盘（G3：防窗口期篡改）：
# 原因: silent/自动档交互模式（Rule 28 唯一权威解析口径, 层级见下方 ALIGN-P1b 注）下
#       计划生成后即直接执行、无用户批准环节——原行为哈希锁定（attest-plan.sh）延后到执行中
#       甚至遗漏，审批→锁定之间存在窗口期，期间 task_plan.md 可被篡改而无 attestation 门禁；
#       非 silent（ask）路径保持原行为（锁定发生在用户批准计划时，见 SKILL.md Rule 28），零改动。
# 时间: 2026-10-05 (task-v132 Phase 3 R3; Phase 4 ALIGN-P1b 解析口径修正)
# 原行为: init 生成 6 文件后仅写活跃计划指针，不做任何哈希锁定；silent 档的 .plan-attestation
#         依赖后续人工/执行中补跑 attest-plan.sh，锁定前窗口期内篡改无机器门禁。
# [2026-10-05 task-v132/Phase4 ALIGN-P1b] silent 判定接权威解析器（06-code-reviewer P1-ALIGN-2:
# 原实现仅 ① env 直判, 经 ②/③ 判定 silent 的计划不会即时落锁=窗口期保护缺口; :530 注释自称
# 「Rule 28 解析口径」与实现不符）。判定层级（对齐 Rule 28 解析优先级 env>plan>config）:
#   第一优先 = env TASK_PLANNER_INTERACTION_MODE=silent 直判（保留 Phase 3 原判定, 零额外调用）;
#   第二/三优先 = 权威解析器 resolve-interaction-mode.sh（② 计划配置表行 → ②b mini 档缺省
#     → ③ config.json → ④ 兜底 ask）: 非交互环境 env 缺失时经 ②/②b/③ 判定 silent 的计划
#     此前永不落锁, 现在也走两级落锁。
#   覆盖性论证: 解析器第一层即 env（合法值原样输出）——env 直判命中时解析器恒同结果,
#   故「env 直判 + 解析器补充」= 解析器的超集; 非交互环境 env 缺失解析器兜底 ask 的担忧
#   不成立——env 通道恒可达（调用方显式设 env 即命中第一优先）, silent 落锁不会永不触发。
#   解析器缺失/异常 → 其自身 fail-safe 降级 ask（exit 恒 0 + 兜底 ask）= 保持 Phase 3 原行为,
#   ask 路径零改动。
# fail-open: attest 失败（磁盘/权限/脚本异常）仅 WARN 不阻断 init（与 inject_requirement_block
# 同范式：增强而非前置依赖，规划者可事后手补 attest）。两级锁定策略（2026-10-05 实测 /tmp/v132-g3
# 发现：标准档新计划无 S-unit 表→dispatch 门 exit 1 拒锁，直接 attest 成功率为 0，G3 落盘目标落空）：
#   ① 主锁 attest-plan.sh（全门控）——已填 S-unit 表的计划一次成功；
#   ② 兜底加 --skip-dispatch-check --skip-fmea-check 再试——新计划无 S-unit 表/无 FMEA 段属
#      规划期常态（非篡改信号），此时先锁哈希堵住窗口期；--skip 仅限 dispatch/fmea 两可跳过
#      门（脚本既有先例，WARN 可留痕），Rule 51.1 需求原文四锚门仍 fail-closed 在位不绕——
#      缺锚的 silent 计划照样拒锁+WARN，门禁语义不倒退；两锁均失败 → WARN 落 stderr，init 照过。
# 幂等: 重复 init（task_plan.md 已存在走 skip 分支）再次触发 attest=重锁既有哈希，无副作用。
# 留痕: 落锁输出带 silent 判定来源（env=第一优先直判 / resolver=二三优先解析器口径）。
silent_lock=0
silent_src=""
if [ "${TASK_PLANNER_INTERACTION_MODE:-}" = "silent" ]; then
    silent_lock=1
    silent_src="env"
elif [ -f "task_plan.md" ]; then
    # 二三优先（ALIGN-P1b）: 权威解析器 ②计划配置表行 → ②b mini 缺省 → ③config.json → ④兜底 ask。
    # 传参=当前计划目录（解析器 usage: <plan_dir> → 取 <dir>/task_plan.md 配置表行）;
    # 取 stdout 首行（解析器契约: stdout 单行 ask|silent, exit 恒 0）; 脚本缺失/无输出 → 保持非 silent。
    _ri="$(bash "$SCRIPT_DIR/resolve-interaction-mode.sh" "$(pwd)" 2>/dev/null | head -n1)"
    case "$_ri" in
        silent)
            silent_lock=1
            silent_src="resolver"
            ;;
        *)
            # ask/无输出/解析器缺失 → fail-safe 保持非 silent 路径（Phase 3 原行为, 零改动）
            :
            ;;
    esac
fi
if [ "$silent_lock" -eq 1 ] && [ -f "task_plan.md" ]; then
    if ! bash "$SCRIPT_DIR/attest-plan.sh" "$(pwd)/task_plan.md" >/dev/null 2>&1; then
        # 兜底级（见 fail-open 注两级策略）：dispatch/fmea 可跳过门逃生再试，51.1 硬门仍生效
        if bash "$SCRIPT_DIR/attest-plan.sh" --skip-dispatch-check --skip-fmea-check "$(pwd)/task_plan.md" >/dev/null 2>&1; then
            echo "[init] INFO: silent 路径兜底锁已落盘 .plan-attestation（G3：防窗口期篡改；判定来源=${silent_src}; dispatch/fmea 门逃生锁，S-unit 表/FMEA 段补齐后应重跑全门控 attest 复锁）"
        else
            echo "[init] WARN: silent 路径 attest-plan.sh 锁定失败（判定来源=${silent_src}; 主锁/兜底锁均拒锁——51.1 需求区块缺失或磁盘/脚本异常）— 不阻断 init（fail-open: 规划者须事后补跑 attest-plan.sh 锁定）" >&2
        fi
    else
        echo "[init] INFO: silent 路径已即时落盘 .plan-attestation（G3：防窗口期篡改；判定来源=${silent_src}）"
    fi
fi
# [2026-09-05 task-active-plan] 自动写活跃计划指针(最新创建的计划=默认活跃);
# 失败仅警告不阻断(指针缺失时 resolve-plan-dir.sh 回退 mtime 最新)
# 2026-09-10 active-plan-race: 原行为=无条件覆写全局 plans/.active_plan(后写者赢,多并行会话互顶,
#   09-09 实锤 7 次 check-dispatch 误拦)。改为:env CLAUDE_CODE_SESSION_ID 有值(ZCode 会话)→
#   原子写会话私有 side 指针 .active_plan_side/<sidkey>.active_plan,不碰全局 fallback 指针;
#   无值(cron/纯脚本单会话场景)→保持原行为写全局 fallback 指针(7am cron 兼容)。
# [2026-10-10 task-v164] 上两行原措辞以「legacy」描述全局 plans/.active_plan 层,改述为「全局 fallback 指针」:
#   实为工作树内瞬态兜底(路径随 $PWD 本地化;git rm --cached + .gitignore,与 .active_plan_side/ 同族瞬态运行态);
#   正常路径 = side 会话私有指针(权威层);退役「legacy/移交」旧叙事。
# [2026-09-16 task-v074 P10] PLAN_ROOT 解析修正：原 `cd .. && pwd` 假设 CWD=plans/<task-id>/
# （即 <root>/plans/<task-id>），哨兵/指针写到 <root>/.active_plan_side；但 canonical 侧
# 目录（task-plan-init.cjs :76 / resolve-plan-dir.sh :33 / set-active-plan.sh / check-scope.sh
# 及主仓真实布局）均在 <root>/plans/ 下。原错位下新写的指针 resolve 侧查不到 →
# P1-2 指针/哨兵错位根因之一。修正：CWD=plans/ → root=CWD；CWD=plans/<task-id>/（既有标准
# 运行方式）→ root=..（行为不变）；其他（非标准目录）→ 维持旧 cd ..（降级，无破坏）。
# 副作用登记：CWD=plans/<task-id> 运行时全局 fallback 指针与 side 指针落点从 <root>/.active_plan
# 迁移到 <root>/plans/.active_plan{,_side}，与 set-active-plan/resolve/attest 的现有口径对齐。
# [2026-10-10 task-v164] 上一行原措辞以「legacy」框定该全局层,改述为「全局 fallback 指针」(语义见 :720 注记)。
if [ "$(basename "$(pwd)")" = "plans" ]; then
    PLAN_ROOT="$(pwd)"
elif [ "$(basename "$(dirname "$(pwd)")")" = "plans" ]; then
    PLAN_ROOT="$(cd .. && pwd)"
else
    PLAN_ROOT="$(cd .. && pwd)"  # 非标准目录：维持旧行为（CWD 守卫已限制风险面）
fi
SIDSRC="${CLAUDE_CODE_SESSION_ID:-}"
if [ -n "$SIDSRC" ]; then
    # [2026-10-07 fix-pointer-race RC-1] canon 对齐:剥 sess 前缀(与 task-plan-init.cjs normSidkey /
    # resolve-plan-dir.sh / set-active-plan.sh / check-scope.sh 一致)。原只剥非字母数字,ZCode env sid
    # 带 sess 前缀时指针/哨兵落 sess* 双命名空间,resolve 侧查不到 → mtime 兜底被并行会话劫持。
    SIDKEY="$(printf '%s' "$SIDSRC" | tr -cd 'a-zA-Z0-9' | head -c 40)"
    case "$SIDKEY" in
        sess*) SIDKEY="${SIDKEY#sess}" ;;
    esac
    # [2026-09-16 task-v074 P10 sid 哨兵探测 fallback] env CLAUDE_CODE_SESSION_ID 与
    # hook stdin .session_id 是两个命名空间(SessionStart 哨兵用 hook sid 写,init 用 env sid
    # 清/登记 → 指针/哨兵错位,见 findings P1-2)。
    # [2026-10-07 fix-pointer-race RC-2] 兜底两级化:① .sidmap 确定性映射(SessionStart 写
    # <env_sidkey>.sidmap=hook sidkey)优先——消除"最新哨兵=本会话"猜测;② 无映射才探测最新哨兵,
    # 且仅当其 mtime ≤120s(会话刚启动场景)才抢用;陈旧哨兵=并行会话的,抢用=把指针写进他会话
    # 命名空间(2026-10-07 事故根因,实时复现 4272173a 污染)。超窗拒抢+WARN。
    # [2026-10-07 fix-pointer-race CR-fix] sidmap 升级为权威身份事实:
    # ① 命中不再要求目标哨兵存在——目标哨兵已被正常清除属常态(同会话第二次建计划时
    #    plan-created 已删哨兵,身份映射仍有效); ② 仅当本 env sidkey 不存在 sidmap 文件时才允许
    #    新鲜窗探测(有 sidmap=身份已确定,绝不抢他会话); sidmap 内容损坏(_mapped 为空)同样跳过
    #    ②(fail-conservative: 指针按 env sid 落盘,不抢)。修后语义: ① sidmap 在→用映射键;
    #    ② 无 sidmap→新鲜窗探测; ③ 其余→env key 原样。
    # [2026-11-20 task-pointer-switch-defect-20261120] fallback 身份状态标志（G1 门控）：
    # What: 记录 SIDKEY 是否来自 freshness fallback 抢用他会话哨兵（:1210-1216 抢用分支）。
    # Why: fallback 场景下会话身份未确定（sid 属他会话命名空间，D3 事故路径），直写 side 键
    #   会覆盖他会话指针空间；claimant 守卫据此保留 skip+WARN，仅 env/sidmap 身份确定时才
    #   通告+直写，根治用户投诉的「反复 --force 切换」同时不破坏防互踩安全性。
    _sid_fallback=0
    _sidmap_checked=0   # 既有 sidmap 门控初始化（编辑中曾误删，F4 fallback 夹具捕获后恢复；勿删，:1194 -eq 0 依赖）
    if [ -n "$SIDKEY" ] && [ ! -f "${PLAN_ROOT}/.plan_required_side/${SIDKEY}.plan_required" ]; then
        _sent_dir="${PLAN_ROOT}/.plan_required_side"
        _map="${_sent_dir}/${SIDKEY}.sidmap"
        if [ -f "$_map" ]; then
            _sidmap_checked=1   # 读到 sidmap 文件存在即置位: 身份已确定, ② 不再探测(无论映射是否有效)
            _mapped="$(head -n 1 "$_map" | tr -cd 'a-zA-Z0-9' | head -c 40)"
            if [ -n "$_mapped" ] && [ "$_mapped" != "$SIDKEY" ]; then
                echo "[init] INFO: env sid(${SIDKEY}) 经 sidmap 映射到会话哨兵 sid(${_mapped})(目标哨兵缺失属已清除常态)"
                SIDKEY="$_mapped"
            fi
        fi
    fi
    if [ "$_sidmap_checked" -eq 0 ] && [ -n "$SIDKEY" ] && [ ! -f "${PLAN_ROOT}/.plan_required_side/${SIDKEY}.plan_required" ]; then
        _sent_dir="${PLAN_ROOT}/.plan_required_side"
        if [ -d "$_sent_dir" ]; then
            _latest_sent=""
            _latest_mt=0
            for _sf in "$_sent_dir"/*.plan_required; do
                [ -e "$_sf" ] || continue
                _mt=$(stat -c %Y "$_sf" 2>/dev/null || echo 0)
                if [ "$_mt" -gt "$_latest_mt" ]; then _latest_mt=$_mt; _latest_sent="$_sf"; fi
            done
            if [ -n "$_latest_sent" ]; then
                _sent_sid="$(basename "$_latest_sent" .plan_required)"
                _sent_sid="$(printf '%s' "$_sent_sid" | tr -cd 'a-zA-Z0-9' | head -c 40)"
                case "$_sent_sid" in sess*) _sent_sid="${_sent_sid#sess}" ;; esac
                _now="$(date +%s)"
                _sent_age=$(( _now - _latest_mt ))
                if [ -n "$_sent_sid" ] && [ "$_sent_sid" != "$SIDKEY" ] && [ "$_sent_age" -le 120 ]; then
                    echo "[init] INFO: env sid(${SIDKEY}) 无对应哨兵,fallback 最新哨兵 sid(${_sent_sid}, age=${_sent_age}s≤120s)"
                    SIDKEY="$_sent_sid"
                    # [2026-11-20 task-pointer-switch-defect-20261120] 标记身份来自 fallback 抢用：
                    # Why: 该 sid 属他会话哨兵命名空间（D3 事故路径），身份未确定，claimant 守卫须保留
                    #   skip+WARN 防覆写他会话 side 键（详见下方 claimant 守卫重构注释）。
                    _sid_fallback=1
                elif [ -n "$_sent_sid" ] && [ "$_sent_sid" != "$SIDKEY" ]; then
                    echo "[init] WARN: env sid(${SIDKEY}) 无对应哨兵,最新哨兵(${_sent_sid}) age=${_sent_age}s>120s 疑似他会话 → 不抢用;指针按本 env sid 落盘,如错位请跑 set-active-plan.sh set <task> --sid" >&2
                fi
            fi
        fi
    fi
    # [2026-10-10 task-v159] F3 init 侧: side 写入所有权守卫(与 set-active-plan.sh set 分支同语义)
    # Why: 写 ${SIDKEY}.active_plan 前须确认该 sid 键未被"在途"的他计划沿袭占用——
    #   D3 缺陷=v156/v157 owner=sesscbab959f 共享 SessionStart key,init 误写他会话指针空间。
    #   扫 plans/*/.session-owner: claimant=声明 sess<${SIDKEY}> 的计划目录;
    #   ①claimant≠本计划(当前 PWD)且其 task_plan.md Status=in_progress→skip 本键写入防互踩;
    #   ②claimant 不存在或已 complete→fail-open 正常写(只 INFO/WARN, 不拦)。
    #   sidmap 映射逻辑(:759-794)保留不动——映射值撞车由本守卫兜底。
    # 基线行为: init 直接写 side 键, 无所有权检查。
    SKIP_SIDE_WRITE=0
    _claimant=""
    for _ownfile in "${PLAN_ROOT}"/*/.session-owner; do
        [ -f "$_ownfile" ] || continue
        # [2026-10-10 CR修复 MAJOR-F3] owner 匹配兼容双形态 ^(sess)?${SIDKEY}$
        # Why: 同 set-active-plan.sh set 分支 F3 修复——裸 uuid owner 会话(无 sess 前缀)被漏判,
        #   守卫失效直接写入(trample)。修法=兼容双形态, 整行锚定($)实现 norm 后比较。
        if grep -qE "^(sess)?${SIDKEY}$" "$_ownfile" 2>/dev/null; then
            _claimant="$(basename "$(dirname "$_ownfile")")"
            break
        fi
    done
    # [2026-11-20 task-pointer-switch-defect-20261120] claimant 守卫重构（G1 直写 + G3 锚定）：
    # 现象: 用户投诉每次新任务 init / D 类切换反复报「指针仍被旧计划声明，需 --force」，2-3 次交互才切换成功。
    # 根因: ①旧逻辑对同 sid 在途 claimant 一律置 SKIP_SIDE_WRITE=1 静默失切，与「init 于新计划目录执行
    #   =明确切换意图」冲突，且无 force 通道；②旧判定用不锚定的全文匹配扫 in_progress 字样，
    #   注释/散文/模板示例误命中，扩大无谓拦截面。
    # 修法: 身份确定（env/sidmap, _sid_fallback=0）时输出通告后直接写 side 指针（内置 force 语义），
    #   通告含 claimant 名与挂起/恢复/session-owner 提示；仅 fallback 抢用 sid（_sid_fallback=1）时
    #   保留 skip+WARN 防覆盖他会话 side 键；判定锚定状态控制行，兼容加粗/非加粗两种真实形态。
    #   claimant 不存在/已 complete 的 fail-open 分支保持不变。
    if [ -n "$_claimant" ] && [ "$_claimant" != "$(basename "$PWD")" ]; then
        if [ -f "${PLAN_ROOT}/${_claimant}/task_plan.md" ] \
           && grep -Eq '^[[:space:]]*[-*][[:space:]]*(\*\*)?Status:(\*\*)?[[:space:]]*in_progress' "${PLAN_ROOT}/${_claimant}/task_plan.md" 2>/dev/null; then
            if [ "$_sid_fallback" = "1" ]; then
                # fallback 抢用他会话 sid，身份未确定：保留 skip+WARN，防覆盖他会话 side 键（D3 路径）。
                echo "[init] WARN: 会话 id 未确定（freshness fallback），side 键 sid=${SIDKEY} 被在途计划 ${_claimant} 声明，skip 写入防覆盖他会话 side 键" >&2
                SKIP_SIDE_WRITE=1
            else
                # 身份确定：init 于新计划目录执行=明确切换意图，通告后直接写 side 指针（不再置 SKIP_SIDE_WRITE）。
                echo "[init] NOTICE: 检测到同会话在途计划 ${_claimant}——init 于新计划目录执行=明确切换意图，side 指针切换写入。"
                echo "[init] 旧计划请按意图切换清单挂起登记并释放 .session-owner 占用；plan-resume 可恢复。"
            fi
        else
            echo "[init] INFO: side 键 sid=${SIDKEY} 曾被计划 ${_claimant} 声明（已 complete/不存在），fail-open 继续写入"
        fi
    fi
    SIDE_DIR="${PLAN_ROOT}/.active_plan_side"
    if [ -n "$SIDKEY" ] && [ "$SKIP_SIDE_WRITE" = "0" ] && mkdir -p "$SIDE_DIR" 2>/dev/null; then
        side_tmp="$(mktemp "${SIDE_DIR}/.tmp.XXXXXX" 2>/dev/null)" || side_tmp=""
        if [ -n "$side_tmp" ]; then
            printf '%s\n' "$(basename "$PWD")" > "$side_tmp" 2>/dev/null \
                && mv -f "$side_tmp" "${SIDE_DIR}/${SIDKEY}.active_plan" 2>/dev/null \
                && echo "[init] active_plan side 指针已指向: $(basename "$PWD")(sid=${SIDKEY})"
        fi
    fi
else
    if printf '%s\n' "$(basename "$PWD")" > "${PLAN_ROOT}/.active_plan" 2>/dev/null; then
        echo "[init] active_plan 指针已指向: $(basename "$PWD")"
    else
        echo "[init] WARN: 指针写入失败(hook 将回退 mtime 最新解析)"
    fi
fi
echo "Planning files initialized!"

# ── [task-research-channels-20261126] init 后增量检查（全部容错，不改 rc） ──
# 索引检查 / 重叠警告 [init-overlap] / [acceptance-warning]
# 既有输出已完整输出；以下仅追加新行，任何异常静默跳过。
{
  _irc_skill_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  _irc_repo_root=""
  _irc_repo_root="$(git -C "$PWD" rev-parse --show-toplevel 2>/dev/null || true)"
  [ -n "$_irc_repo_root" ] || _irc_repo_root="$(git -C "${PLAN_ROOT:-}" rev-parse --show-toplevel 2>/dev/null || true)"

  # 1) 索引检查：兄弟技能 project-inventory.sh --root <repo-root> --check
  _irc_inv="${_irc_skill_dir}/../research-channels/scripts/project-inventory.sh"
  if [ -n "$_irc_repo_root" ] && [ -f "$_irc_inv" ]; then
    _irc_inv_rc=0
    bash "$_irc_inv" --root "$_irc_repo_root" --check >/dev/null 2>&1 || _irc_inv_rc=$?
    if [ "$_irc_inv_rc" -eq 2 ]; then
      echo "[research-channels] 项目索引缺失——研究第 0 步建议生成：bash ${_irc_inv} --root ${_irc_repo_root}" >&2
    elif [ "$_irc_inv_rc" -eq 1 ]; then
      echo "[research-channels] 项目索引陈旧——建议刷新：bash ${_irc_inv} --root ${_irc_repo_root} --refresh" >&2
    elif [ "$_irc_inv_rc" -eq 0 ]; then
      : # 安静或一行 OK（遵循 --quiet 语义，这里不强制输出）
    fi
  fi

  # 2) 重叠警告 [init-overlap]：其他 plan .git-baseline.json files 与本次 repo-root git status 脏文件交集
  _irc_plans_root="${PLAN_ROOT:-}"
  if [ -z "$_irc_plans_root" ]; then
    # fallback: PWD is plans/<task-id> per CWD guard
    _irc_plans_root="$(cd "$PWD/.." 2>/dev/null && pwd || true)"
  fi
  _irc_cur_plan="$(basename "$PWD")"
  if [ -n "$_irc_repo_root" ] && [ -d "$_irc_plans_root" ] && command -v git >/dev/null 2>&1; then
    _irc_dirty=""
    _irc_dirty="$(git -C "$_irc_repo_root" status --porcelain 2>/dev/null | awk '{print $NF}' || true)"
    if [ -n "$_irc_dirty" ]; then
      for _irc_plan_dir in "$_irc_plans_root"/*; do
        [ -d "$_irc_plan_dir" ] || continue
        _irc_other="$(basename "$_irc_plan_dir")"
        [ "$_irc_other" = "$_irc_cur_plan" ] && continue
        _irc_side="${_irc_plan_dir}/.git-baseline.json"
        [ -f "$_irc_side" ] || continue
        # extract files list from sidecar
        _irc_files=""
        if command -v jq >/dev/null 2>&1; then
          _irc_files="$(jq -r '.files[]? // empty' "$_irc_side" 2>/dev/null || true)"
        else
          # crude fallback: grep quoted paths
          _irc_files="$(grep -oE '"[^"]+"' "$_irc_side" 2>/dev/null | tr -d '"' || true)"
        fi
        [ -n "$_irc_files" ] || continue
        while IFS= read -r _irc_f; do
          [ -n "$_irc_f" ] || continue
          if printf '%s\n' "$_irc_dirty" | grep -Fxq -- "$_irc_f"; then
            echo "[init-overlap] 警告: 文件 ${_irc_f} 与在途计划 ${_irc_other} 重叠（未验收接力风险）——建议先 checkpoint 或显式 --inherit" >&2
          fi
        done <<< "$_irc_files"
      done
    fi
  fi

  # 3) [acceptance-warning]: 其他非归档 plan acceptance.status==awaiting 且 files 与本次范围交集非空
  if [ -n "$_irc_plans_root" ] && [ -d "$_irc_plans_root" ]; then
    _irc_dirty2=""
    if [ -n "$_irc_repo_root" ]; then
      _irc_dirty2="$(git -C "$_irc_repo_root" status --porcelain 2>/dev/null | awk '{print $NF}' || true)"
    fi
    for _irc_plan_dir2 in "$_irc_plans_root"/*; do
      [ -d "$_irc_plan_dir2" ] || continue
      _irc_other2="$(basename "$_irc_plan_dir2")"
      [ "$_irc_other2" = "$_irc_cur_plan" ] && continue
      # skip archived (heuristic: archived dir or status archived in plan-state)
      case "$_irc_other2" in archive|archived|_archive) continue ;; esac
      _irc_ps="${_irc_plan_dir2}/plan-state.json"
      _irc_side2="${_irc_plan_dir2}/.git-baseline.json"
      [ -f "$_irc_ps" ] || continue
      [ -f "$_irc_side2" ] || continue
      _irc_acc=""
      if command -v jq >/dev/null 2>&1; then
        _irc_acc="$(jq -r '.acceptance.status // ""' "$_irc_ps" 2>/dev/null || true)"
      else
        _irc_acc="$(grep -oE '"status"[[:space:]]*:[[:space:]]*"awaiting"' "$_irc_ps" 2>/dev/null | head -1 || true)"
        [ -n "$_irc_acc" ] && _irc_acc="awaiting"
      fi
      [ "$_irc_acc" = "awaiting" ] || continue
      _irc_files2=""
      if command -v jq >/dev/null 2>&1; then
        _irc_files2="$(jq -r '.files[]? // empty' "$_irc_side2" 2>/dev/null || true)"
      else
        _irc_files2="$(grep -oE '"[^"]+"' "$_irc_side2" 2>/dev/null | tr -d '"' || true)"
      fi
      [ -n "$_irc_files2" ] || continue
      _irc_overlap2=0
      if [ -n "$_irc_dirty2" ]; then
        while IFS= read -r _irc_f2; do
          [ -n "$_irc_f2" ] || continue
          if printf '%s\n' "$_irc_dirty2" | grep -Fxq -- "$_irc_f2"; then _irc_overlap2=1; break; fi
        done <<< "$_irc_files2"
      fi
      if [ "$_irc_overlap2" -eq 1 ]; then
        echo "[acceptance-warning] ${_irc_other2} awaiting acceptance 且文件重叠" >&2
      fi
    done
  fi
} || true
