#!/usr/bin/env bash
# is-finalize.sh — init-session.sh 抽出的 silent attest / active-plan / research-channels 收尾块
# What: 被 init-session.sh source，承载 silent 路径即时锁定、active_plan 指针写入、research-channels 增量检查；Why: 按功能拆文件降低单文件体积，命令行用法不变（brief 条15 S45，机械搬移）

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
  _irc_skill_dir="$SCRIPT_DIR"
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
