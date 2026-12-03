#!/usr/bin/env bash
# is-baseline-lane.sh — init-session.sh 抽出的 session-log 基线 + lane 检测块
# What: 被 init-session.sh source，承载 .session-log-baseline 创建与 execution_lane 定级写入；Why: 按功能拆文件降低单文件体积，命令行用法不变（brief 条15 S45，机械搬移）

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
