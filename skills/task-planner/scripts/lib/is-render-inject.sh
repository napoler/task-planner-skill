# is-render-inject.sh — init-session.sh 抽出的模板渲染/注入辅助函数
# What: 被 init-session.sh source，承载 _sed_escape_repl/_strip_html_comments/render_template/inject_requirement_block/inject_evidence_goal_block；Why: 按功能拆文件降低单文件体积，命令行用法不变（brief 条15 S44，机械搬移）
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
