#!/usr/bin/env bash
# smart-merge-back.sh — 合并回智能门 [task-v064-smart-merge-back]
#
# 用途: 把 worktree 隔离任务"合并回 master"升级为智能门:
#   V1-V6 结构化预检(目录/分支在册、worktree 干净、主仓 scope 重叠、已合并自动检测、
#   master 前进检测)+ --no-ff 合并执行 + 可选 --deploy 逐位重部署与 diff 对账。
#   机制化 v062 双窗口事故教训: 另一窗口已合并 → V4 ALREADY_MERGED 跳过合并转提示, 无需人工 git 考古。
#
# Usage:
#   smart-merge-back.sh <worktree-path> [--base master] [--deploy] [--force] [--no-cleanup]
#
# 参数:
#   <worktree-path>  必填; worktree 绝对路径
#   --base <branch>  目标分支, 默认 master
#   --no-cleanup     显式保留 worktree+分支现场(默认: merge 成功后主动 worktree remove + branch -d);
#                    仅显式传入才生效, 输出 [CLEANUP-SKIP] WARN; 用于调试/取证, 非默认路径
#   --deploy         合并后对部署位执行 F5 staging 原子化部署 — 2026-10-10 task-v159 替代旧直写路径
#                    (D4 事故根因: 2026-10-10 04:45-04:49 claude 写入后 zcode 删除致技能全局停摆):
#                    ①staging: 全部 slot 先行 cp -rL 至 cache 根 <slot>.stage.$$(内容就位与指针切换分离,
#                    任 slot stage 失败=整体 exit 1 不进入 swap); ②swap: 先 mv 旧 slot 到 cache backup
#                    (旧技能立即退出扫描根) → mv stage→slot → post-verify PASS → 删除 backup; ③post-verify:
#                    身份断言(basename+规范化路径精确等于声明 slot)+存在性+diff -r 零差异, 任一失败 exit 1,
#                    禁止部分 slot 成功当整体成功; EXIT trap 清理 stage/恢复 backup。
#                    源=主仓 skills/task-planner — 2026-09-17 task-v077 修复假 IDENTICAL: 部署源/对账基准不再用
#                    SKILL_ROOT(脚本运行处), 从部署位运行亦以主仓 canonical 内容为源);
#                    slot 校验 REJECTED / 部署源缺失 → DRIFT exit 6(fail-closed);
#                    [2026-11-26 事故修复] slot 身份校验: basename 必须等于期望技能名且规范化路径精确等于
#                    已配置扫描根下 <root>/<skill-name>; 父目录级/祖先/后代/相对/worktree/主仓根一律
#                    [slot-identity] REJECTED, --allow-home-slot 不绕过身份校验(仅影响 $HOME 白名单)。
#                    [2026-11-26 事故修复] TASK_PLANNER_DEPLOY_CACHE_ROOT(默认 ${HOME}/.cache/task-planner-deploy):
#                    stage/backup 必须落在 cache 根, 绝不可落在 skills 扫描根或任何 git 仓目录; cache 根落在
#                    扫描根/仓内 → fail-closed [deploy-cache] exit 1。Why: .bak/.stage 留扫描根且含 SKILL.md
#                    时仍被加载器识别=重大漏洞; 备份放 .zcode(git 管理仓)会搞乱项目。
#                    [2026-11-25 task-skill-deploy-fix] B2: 默认槽位扩为 5 位(+cursor/continue)，不加入 .agents
#                    (全局保护区,走 TASK_PLANNER_DEPLOY_SLOTS env 显式覆盖)；SLOTS/DEFAULT_DEPLOY_ROOTS 同源函数输出。
#                    [2026-11-25 task-deploy-all-skills] F6: --deploy 现含全量 skill 同步(末尾调 canonical install-companion.sh,
#                    把 task-planner 之外全部 skill 发到所有探测工具根); Why: 原路径只发 task-planner 一个 skill, 其余完全不同步;
#                    TASK_PLANNER_DEPLOY_SLOTS 已注入(selftest 临时 slot)或 TASK_PLANNER_DEPLOY_ALL=0 时跳过(防 companion 污染真实工具根)。
#                    守卫语义(2026-09-12 R3): $HOME 内部 slot = 白名单口径 — 仅当位于任一默认部署根
#                    ($HOME/.zcode/skills/task-planner、$HOME/.claude/skills/task-planner、
#                    $HOME/.config/opencode/skills/task-planner、$HOME/.cursor/skills/task-planner、
#                    $HOME/.continue/skills/task-planner)之内(或等于)才放行; 其余 $HOME 子路径
#                    (含 $HOME/.zcode 本身、$HOME/.ssh) → REJECTED;
#                    显式逃生口 --allow-home-slot(默认关): $HOME 内部任意子路径放行(风险自担, 无生产需要);
#                    SKILL_ROOT/WT_PATH/MAIN_REPO = exact + 内部 + 祖先全向
#   --legacy         仅 --deploy 相关: 走 F5 之前旧直写路径(cp→rm→mv 改名换位 + 两级对账 L1/L2);
#                    2026-10-10 task-v159 保留为 fallback(新路径默认启用; 旧路径失败语义 exit 6 不变)
#   --force          V5 MASTER_AHEAD 时强制继续(默认中止;  merge 冲突仍 exit 7 STOP)
#   —— 合并前预演分析门 (2026-12-13 task-merge-back-safety; 顺序: M分析 → merge → stage-advance → deploy → cleanup) ——
#   M 阶段在 V6 实际合并前用 git merge-tree --write-tree 预演合并树并做缺陷分析(HR1-4/HR-harness/SR-*),
#   产出 merge-analysis.json; 默认 enforce: 硬风险 exit 9、软风险缺理由 exit 10。env 开关:
#   TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off|warn|enforce (默认 enforce; off 跳过 M 且行为与改造前一致)
#   --analyze-only        只产出 merge-analysis.json 骨架并 exit 0, 不合并; 注意: 退出码 rc 不代表 verdict,
#                         硬/软风险须读报告 hard_risks[]/soft_risks[]/semantic
#   --rationale-file <p>  语义段入参(JSON: base_head/branch_tip/tree_oid 三锚 + semantic{defects,verdict});
#                         三锚与重算不一致 = 分析过期 → exit 13 要求重跑 --analyze-only
#   --accept-risk=<file>  软风险接受文件(JSON: {"soft_risks":[{"id","failure_mode","verify_cmd","out_summary"}]}),
#                         与 --force 的 V5 语义分离; 每条软风险须提供具体失败模式+验证命令+输出摘要
#   --test-cmd <cmd>      显式测试命令通道(替代 run-selftests 受影响选集; 两侧同一命令对比 rc)
#   --no-cleanup     merge 成功后保留 worktree+分支现场(默认主动清理); 仅显式传入才生效
#   --allow-home-slot  仅 --deploy 相关: $HOME 内部任意子路径放行(默认关; 生产三默认位均在白名单内, 无需要)
#   TASK_PLANNER_DEPLOY_CACHE_ROOT  仅 --deploy 相关: stage/backup 落盘根目录(默认 ${HOME}/.cache/task-planner-deploy);
#                    必须位于 skills 扫描根与 git 仓之外, 否则 [deploy-cache] fail-closed exit 1
#
# 接口规格(照 findings「smart-merge-back.sh 设计」):
#   - branch 由 `git -C <wt> branch --show-current` 取得, 须匹配 wt/<task-id> 且目录名 = task-id(双校验)
#   - 主仓路径从 `git -C <wt> worktree list` 解析(主仓 = 不带 branch 的工作树行), 禁止假设 CWD
#   - 每步一行结构化输出 `[Vn] VERDICT: 详情`(stdout, 机器可解析); 失败详情补充走 stderr
#
# 检查序列:
#   V1 前提(worktree 目录在册 + 分支名 wt/* 双校验)        → 失败 exit 2  PRECHECK_INVALID
#   V2 worktree 干净(git status --porcelain 为空)           → 失败 exit 3  PRECHECK_DIRTY(列出文件)
#   V3 主仓未提交文件 ∩ 分支变更文件(merge-base..branch)     → 非空 exit 4 SCOPE_OVERLAP(列出交集)
#   V4 已合并检测(merge-base --is-ancestor branch base)     → 真: [V4] ALREADY_MERGED, 跳过合并继续清理提示与 --deploy, 最终 exit 0
#   V5 master 前进检测(base HEAD ≠ merge-base)               → exit 5 MASTER_AHEAD(--force 才继续; 冲突仍 exit 7)
#   V6 合并执行(git -C <主仓> merge --no-ff branch)          → [V6] MERGED: <commit>; 冲突 exit 7 MERGE_CONFLICT(收口义务语义, Rule 101.2)
#
# 后续输出:
#   merge 成功(含 ALREADY_MERGED)后默认主动清理: git worktree remove <wt> && git branch -d <branch>
#     → 成功输出 [CLEANUP-DONE] worktree_removed=<path> branch_deleted=<branch> merge_commit=<sha>
#     → 清理失败输出 [CLEANUP-FAIL] + stderr 详情并 exit 1(禁止 || true 吞错; 未 merge 成功绝不清理)
#   --no-cleanup: 显式保留现场, 输出 [CLEANUP-SKIP] WARN: 保留 worktree=<path> branch=<branch> merge_commit=<sha>
#   --deploy: 逐位 [DEPLOY] REJECTED|IDENTICAL|DRIFT: <位>; 任一 REJECTED/DRIFT → exit 6 DEPLOY_DRIFT
#     (2026-09-17 task-v077: IDENTICAL 判定基准 = 主仓 skills/task-planner(DEPLOY_SRC); 部署源缺失亦 DRIFT exit 6)
#   slot 列表由 env TASK_PLANNER_DEPLOY_SLOTS(冒号分隔)覆盖(供自测注入); 未设默认 5 真实位(+cursor/continue,
#   .agents 不进默认、走 env 显式覆盖 — 全局保护区);
#   HOME 未设置且 env 未覆盖 → [DEPLOY] REJECTED: (HOME 未设置 — 默认部署位不可解析) + exit 6。
#   slot 安全: IFS=':' 解析 + validate_slot 守卫(拒空/非绝对/含空白或 glob/规范化后为
#     / 或 .git 末组件 → REJECTED exit 6);
#     2026-09-12 洞①②修复轮: 新增祖先方向守卫 — 任一 guard 位于 slot 内部(slot 是 guard 的祖先)
#     即 REJECTED(slot 若包含任一受保护路径, rm -rf slot 必然摧毁它); GUARDS 移除失效的 "/" 条目
#     (洞①: gn="/" 时前缀模式退化为 "//"/* 双斜杠永不命中, "/" 守卫形同虚设; 根场景已由
#     norm="/" 显式拒绝 + $HOME 等祖先/内部双向守卫覆盖);
#     替换原子(改名换位): cp -rL 至同目录 .tmp-new.$$ → mv slot→.bak.$$ → mv tmp→slot → rm .bak;
#     常规退出/TERM/INT 由 EXIT trap 兜底恢复(.bak 尚在且 slot 缺席时 mv 回原位); SIGKILL 不可捕获,
#     残留 slot.bak.$$ 需人工 mv 回原位; slot 常规失败路径均恢复原位(SIGKILL 不可捕获, 见 R3 ②)
#   2026-09-12 R2 复审修复轮: ① 守卫比较前统一规范化(norm_path: realpath -m 优先, 失败回退纯串
#     归并 //→/、剥 .、.. 弹出) — //tmp/x、/tmp/./x、/tmp/y/../x 与 /tmp/x 同判;
#     ② 守卫语义分级(GUARDS 带 :type 后缀): $HOME:home 豁免 slot 位于
#     $HOME 内部(三默认部署位都在 $HOME 内, 全向则生产路径永不成功);
#     SKILL_ROOT/WT_PATH/MAIN_REPO:full = exact+inside+ancestor 全向;
#     ③ 原子替换改改名换位(slot→.bak.$$ → tmp→slot → rm .bak), 任一 mv 失败恢复原位,
#     slot 常规失败路径均恢复原位(SIGKILL 不可捕获, 残留 .bak 需人工 mv 回); cp 前 rm -rf tmpdir 防 PID 复用残留嵌套;
#     ④ 本批次 tmpdir 数组累积 trap 逐个清理(不再用前缀 glob 误删他进程);
#     ⑤ V3 rename 记录(R/C 双 NUL 记录)解析时额外消费下一条旧路径, 新路径计入重叠集;
#     ⑥ worktree list --porcelain awk 改 branch 行累积至下一块/END 输出, 保证 path|branch 配对
#     (兜底判据③ bare-origin+base-branch 形态真正可达);
#     ⑦ MERGE_HEAD 检测改绝对路径(--path-format=absolute; 不支持时回退 --git-dir 相对则 cd 主仓解析)。
#   2026-11-27 task-worktree-required-mergeback-20261127 缺陷②根治: merge 成功后默认主动清理 worktree+分支
#     (worktree remove + branch -d, git 原生命令, 禁 rm -rf); 成功输出 [CLEANUP-DONE] + merge_commit;
#     清理失败 [CLEANUP-FAIL] + stderr + exit 1, 禁止 || true 吞错; 显式 --no-cleanup 才保留现场并输出
#     [CLEANUP-SKIP] WARN; merge 冲突/exit 7 语义不变; 未 merge 成功绝不清理。
#   2026-09-12 R3 复审修复轮: ① $HOME home 豁免改白名单口径 — 复审实证 slot=$HOME/.zcode 在旧
#     "home 类型整体豁免 inside"下 rc=0 假绿且 $HOME/.zcode/{skills,memories,AGENTS.md} 被摧毁;
#     新语义: home 类型 slot 仅当 norm_path(slot) 位于 DEFAULT_DEPLOY_ROOTS 五默认部署根之一
#     (之内或等于)才放行, 其余 $HOME 子路径按 inside 规则 REJECTED; 显式逃生口 --allow-home-slot
#     (默认关, 风险自担);
#     ② EXIT trap 体封成 cleanup_tmpdirs() 函数(顶层 local 报错), stderr 零输出; 正常退出/TERM/INT 由
#     EXIT trap 兜底恢复 slot(.bak 尚在且 slot 缺席 → mv 回原位); SIGKILL 不可捕获, 残留
#     slot.bak.$$ 需人工 mv 回原位;
#     ③ V3 两侧口径统一: MAIN_DIRTY 与 BRANCH_FILES 同加 -c core.quotePath=false + BRANCH_FILES
#     改 --name-only -z NUL 解析 — 非 ASCII 路径重叠可检出;
#     ④ P3: SLOTS 默认值 ${HOME:-} 口径 + HOME 空显式 REJECTED; 孤立注释删除/顶层缩进归零;
#     头注释替换序列改改名换位措辞。
#
# 通用: set -u; 无 jq 依赖; 头注释块标注任务与用途; 退出码表如下。
#
# 退出码:
#   0 = 成功(MERGED 或 ALREADY_MERGED, 且 --deploy 全位 IDENTICAL; 对账基准=主仓 skills/task-planner — task-v077)
#   2 = PRECHECK_INVALID      (worktree 目录不存在 / 分支名不合规 / 不在 worktree list 在册)
#   3 = PRECHECK_DIRTY        (worktree 有未提交变更, 列出文件)
#   4 = SCOPE_OVERLAP         (主仓未提交文件 ∩ 分支变更文件非空, 列出交集)
#   5 = MASTER_AHEAD          (base 前进于 merge-base, 建议先 merge base 入分支再重跑; --force 才继续)
#   6 = DEPLOY_DRIFT          (--deploy 任一位 DRIFT: 两级对账 L1 文件集合差/L2 内容定向 diff 有差异(基准=主仓 skills/task-planner) / cp 失败 / 部署源缺失 / slot 校验 REJECTED(危险路径))
#   7 = MERGE_CONFLICT        (merge 冲突状态报告 — 冲突=调用方收口义务(2026-11-04 Rule 101.2: LLM 侧走 41.1 消解链解决所有冲突+复验后重跑本脚本; 仅消解配额耗尽才真门 STOP 报告用户); 主仓残留 mid-merge, 恢复: git -C <主仓> merge --abort)
#   8 = MERGE_IN_PROGRESS     (V1 检测主仓存在未完成合并 MERGE_HEAD — 恢复: git -C <主仓> merge --abort 后重跑)
#   2 = ARG_INVALID           (参数错误: 未知选项/缺参/多余位置参数 — 与文档对齐, 原 exit 1 矛盾已修)
#   —— M 合并前预演分析门 (merge-analysis; TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off|warn|enforce, 默认 enforce) ——
#   9  = MERGE_ANALYSIS_HARD_RISK  (预演分析命中硬风险 HR1-HR4/HR-harness 且未命中 authority 豁免 — enforce 拒绝合并)
#   10 = MERGE_ANALYSIS_SOFT_RISK  (软风险 SR-* 未经 --accept-risk/rationale 提供失败模式+验证命令+输出摘要; 或 FAST_FALLBACK 未接受)
#   11 = MERGE_CONFLICT_PREVIEW    (git merge-tree --write-tree 预演冲突 — 不写报告、不产生 mid-merge 态; 先在 worktree 消解)
#   12 = MERGE_ANALYSIS_REPORT_CONFLICT (目标 merge-analysis.json 为外来 task_id 或损坏 JSON — 拒绝覆盖)
#   13 = MERGE_ANALYSIS_STALE      (rationale/accept-risk 三锚与重算不一致, 或分析窗口内 refs 前进 — 要求重跑 --analyze-only)
#   14 = MERGE_TREE_MISMATCH       (实际合入 HEAD^{tree} ≠ 受审 tree_oid — 打印 git revert -m 1 <merge-sha> 回滚锚, 不自动 reset)
#   1 = 环境错误(缺参数已归 2; git 命令失败/合并分析物化失败等未归类项)
#
# 已知偏差(记录在案): 目录名双校验为 "basename = task-id 或 *-$TASK_ID 后缀匹配" —
#   兼容 task-id 尾缀变体命名(2026-11-04 Rule 100 = <project-root>/tmp/worktrees/<task-id>; 旧集中目录 <repo>-worktrees/<task-id> / 旧式 <repo>-wt-<task-id>);
#   属有意放宽, 非实现误差。slot 校验拒绝含空格/空白/glob 字符路径(REJECTED exit 6)。
# 2026-09-12 S2 修复轮(P0/P1/P2/P3 findings): --deploy 重写(IFS 解析 + validate_slot 守卫 + cp→rm→mv 原子替换)、
#   MAIN_REPO 改 worktree list --porcelain、V3 NUL 安全、MERGE_CONFLICT 恢复指引 + V1 MERGE_IN_PROGRESS exit 8、ARG_INVALID exit 2。
set -u

# ---------- 参数解析 ----------
usage() {
    cat <<'EOF'
Usage: smart-merge-back.sh <worktree-path> [--base master] [--deploy] [--force] [--no-cleanup] [--allow-home-slot] [--legacy]
                           [--analyze-only] [--rationale-file <path>] [--accept-risk=<file>] [--test-cmd <cmd>]
退出码: 0 成功(含 merge 后主动清理) | 1 环境错误/清理失败(CLEANUP-FAIL)/未归类项
        2 PRECHECK_INVALID/ARG_INVALID | 3 PRECHECK_DIRTY | 4 SCOPE_OVERLAP
        5 MASTER_AHEAD | 6 DEPLOY_DRIFT | 7 MERGE_CONFLICT | 8 MERGE_IN_PROGRESS
        9 MERGE_ANALYSIS_HARD_RISK | 10 MERGE_ANALYSIS_SOFT_RISK | 11 MERGE_CONFLICT_PREVIEW
        12 MERGE_ANALYSIS_REPORT_CONFLICT | 13 MERGE_ANALYSIS_STALE | 14 MERGE_TREE_MISMATCH
--no-cleanup       merge 成功后保留 worktree+分支现场(显式 flag 才生效, 默认主动清理)
--allow-home-slot  $HOME 内部任意 slot 放行(默认关, 风险自担)
--legacy          --deploy 走 F5 前旧直写路径(fallback; 新路径默认)
--analyze-only    只产出 merge-analysis.json 骨架并 exit 0(不合并; rc 不代表 verdict, 须读报告)
--rationale-file <path>  语义段入参(JSON: base_head/branch_tip/tree_oid + semantic{defects,verdict})
--accept-risk=<file>     软风险接受文件(JSON: {"soft_risks":[{"id","failure_mode","verify_cmd","out_summary"}]})
--test-cmd <cmd>  显式测试命令通道(替代 run-selftests 受影响选集)
env TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off|warn|enforce (默认 enforce; off 跳过 M 且行为与改造前一致)
EOF
}

WT_PATH=""
BASE="master"
DO_DEPLOY=0
DO_FORCE=0
ALLOW_HOME_SLOT=0
DO_LEGACY=0
DO_CLEANUP=1
ANALYZE_ONLY=0
RATIONALE_FILE=""
ACCEPT_RISK=""
TEST_CMD=""

while [ $# -gt 0 ]; do
    case "$1" in
    --base)
        shift
        if [ $# -lt 1 ]; then
            echo "[V1] ARG_INVALID: --base 缺参数" >&2; usage; exit 2
        fi
        BASE="$1"; shift ;;
    --deploy) DO_DEPLOY=1; shift ;;
    --force)  DO_FORCE=1; shift ;;
    --allow-home-slot) ALLOW_HOME_SLOT=1; shift ;;
    --legacy) DO_LEGACY=1; shift ;;
    --no-cleanup) DO_CLEANUP=0; shift ;;
    --analyze-only) ANALYZE_ONLY=1; shift ;;
    --rationale-file)
        shift
        if [ $# -lt 1 ]; then
            echo "[V1] ARG_INVALID: --rationale-file 缺参数" >&2; usage; exit 2
        fi
        RATIONALE_FILE="$1"; shift ;;
    --rationale-file=*) RATIONALE_FILE="${1#--rationale-file=}"; shift ;;
    --accept-risk)
        shift
        if [ $# -lt 1 ]; then
            echo "[V1] ARG_INVALID: --accept-risk 缺参数" >&2; usage; exit 2
        fi
        ACCEPT_RISK="$1"; shift ;;
    --accept-risk=*) ACCEPT_RISK="${1#--accept-risk=}"; shift ;;
    --test-cmd)
        shift
        if [ $# -lt 1 ]; then
            echo "[V1] ARG_INVALID: --test-cmd 缺参数" >&2; usage; exit 2
        fi
        TEST_CMD="$1"; shift ;;
    --test-cmd=*) TEST_CMD="${1#--test-cmd=}"; shift ;;
    -h|--help) usage; exit 0 ;;
    -*)
        echo "[V1] ARG_INVALID: 未知选项 $1" >&2; usage; exit 2 ;;
    *)
        if [ -n "$WT_PATH" ]; then
            echo "[V1] ARG_INVALID: 多余的位置参数 $1" >&2; usage; exit 2
        fi
        WT_PATH="$1"; shift ;;
    esac
done

if [ -z "$WT_PATH" ]; then
    echo "[V1] ARG_INVALID: 缺 <worktree-path>" >&2; usage; exit 2
fi

# 合并分析门开关 (2026-12-13 task-merge-back-safety): 默认 enforce; 未知值按 enforce 处理并 WARN。
# Why: off 用于既有夹具隔离(VC-9)与回退; warn 用于观察期(跑 M 写报告但不拦截)。
MERGE_ANALYSIS_ENFORCE="${TASK_PLANNER_MERGE_ANALYSIS_ENFORCE:-enforce}"
case "$MERGE_ANALYSIS_ENFORCE" in
    off|warn|enforce) ;;
    *)
        echo "[merge-analysis] WARN: 未知 TASK_PLANNER_MERGE_ANALYSIS_ENFORCE='$MERGE_ANALYSIS_ENFORCE', 按 enforce 处理" >&2
        MERGE_ANALYSIS_ENFORCE=enforce ;;
esac

# ---------- V1 前提检查 ----------
# worktree 目录存在
if [ ! -d "$WT_PATH" ]; then
    echo "[V1] FAIL: worktree 目录不存在 $WT_PATH"
    echo "[V1] PRECHECK_INVALID: 目录 $WT_PATH 不存在" >&2
    exit 2
fi

# 取 worktree 当前分支
BRANCH="$(git -C "$WT_PATH" branch --show-current 2>/dev/null)" || {
    echo "[V1] PRECHECK_INVALID: 无法在 $WT_PATH 读取当前分支(非 git 仓或 detached HEAD)" >&2
    exit 2
}

# 双校验: 分支名 = wt/<task-id> 且 目录名 = task-id
# (worktree 目录名 basename 即 task-id: 2026-11-04 Rule 100 新规范 = <project-root>/tmp/worktrees/<task-id>, 旧 §11.2 集中目录 <repo>-worktrees/<task-id> 亦 basename=task-id;
#  若用户以 wt-<task-id> 等带前缀形式命名, 取末尾 segment 匹配, 前缀可选)
case "$BRANCH" in
wt/*) TASK_ID="${BRANCH#wt/}" ;;
*)
    echo "[V1] PRECHECK_INVALID: 分支名 '$BRANCH' 不匹配 wt/<task-id>" >&2
    exit 2 ;;
esac
WT_DIRNAME="$(basename "$WT_PATH")"
case "$WT_DIRNAME" in
"$TASK_ID"|*"-$TASK_ID") ;;          # 目录名 = task-id, 或 = 带前缀的 task-id 命名
*)
    echo "[V1] PRECHECK_INVALID: worktree 目录名 '$WT_DIRNAME' 与 task-id '$TASK_ID' 不匹配(分支 $BRANCH)" >&2
    exit 2 ;;
esac

# 主仓解析: `worktree list --porcelain` — 每块以 "worktree <path>" 开头, 后续 "HEAD <sha>" / "branch refs/heads/<name>"。
# 主仓识别规则(优先序): ① 该仓的关联主仓(主仓内存在 .git/worktrees/<hash> 元数据目录,
#   git worktree add 必生此元数据) — git 原生判据, 兼容主仓 detached/bare 任意形态(2026-09-12 S2 P2:
#   原"无 branch 行"判据误把带 branch 的独立 worktree 块当主仓);
#   ② 兜底: 无 branch 行的块(detached 主仓, 元数据缺失等边界);
#   ③ 兜底: branch 恰为 refs/heads/<base> 的块(典型 bare origin + worktree add, 主仓跟踪 base)。
#   三判据全不中 → PRECHECK_INVALID "主仓不在 base 上或 detached 且无关联元数据"。
#   hex/分支匹配不限定 7 位(原 awk 硬编码 {7,} 缺陷已除)。
WT_HASH="$(git -C "$WT_PATH" rev-parse --git-dir 2>/dev/null | awk -F/ '{print $NF}')"
WTLIST_P="$(git -C "$WT_PATH" worktree list --porcelain 2>/dev/null)" || {
    echo "[V1] PRECHECK_INVALID: git worktree list --porcelain 失败" >&2; exit 2
}
WT_PATH="$(cd "$WT_PATH" && pwd)"   # 规范化, 与 porcelain 输出(绝对路径)前缀比较口径一致
# 块清单: 每行 "块路径|branch(无 branch 行则为空)"
# [2026-09-12 R2 P2] branch 行累积到下一 worktree 行/END 才输出(保证 path|branch 配对;
#  原实现在 worktree 行即时输出时 branch 尚未累积 → 配对错位, 兜底判据③(主仓带 base branch
#  的 bare-origin 形态)真正不可达)
_P="$(printf '%s\n' "$WTLIST_P" | awk '
    /^worktree /{ if (wt != "") print wt "|" br; wt=$2; br="" }
    /^branch refs\/heads\//{ br=$0; sub(/^branch /, "", br) }
    END{ if (wt != "") print wt "|" br }')"
# bash 循环按优先序取主仓: ① 关联主仓元数据(该仓 .git/worktrees/<wt_hash> 存在, git worktree add 必生)
#   ② 无 branch 的块(detached 主仓) ③ branch=refs/heads/<base> 的块(bare origin + 主仓跟踪 base 典型形态)
MAIN_REPO=""
while IFS='|' read -r p brx; do
    [ -n "$p" ] || continue
    if [ -n "$WT_HASH" ] && [ "$WT_HASH" != "HEAD" ] && [ -d "$p/.git/worktrees/$WT_HASH" ]; then
        MAIN_REPO="$p"; break
    fi
done <<< "$_P"
if [ -z "$MAIN_REPO" ]; then
    while IFS='|' read -r p brx; do
        [ -n "$p" ] || continue
        [ -z "$brx" ] && { MAIN_REPO="$p"; break; }
    done <<< "$_P"
fi
if [ -z "$MAIN_REPO" ]; then
    while IFS='|' read -r p brx; do
        [ -n "$p" ] || continue
        [ "$brx" = "refs/heads/$BASE" ] && { MAIN_REPO="$p"; break; }
    done <<< "$_P"
fi
if [ -z "$MAIN_REPO" ]; then
    echo "[V1] PRECHECK_INVALID: 无法从 worktree list --porcelain 解析主仓路径(主仓不在 $BASE 上, 或 detached 且无关联 worktrees 元数据)" >&2
    exit 2
fi
MAIN_REPO="$(cd "$MAIN_REPO" && pwd)"

# 在册校验: 分支 $BRANCH 出现在 worktree list(在 MAIN_REPO 查, 主仓视角完整)
WTLIST="$(git -C "$MAIN_REPO" worktree list 2>/dev/null)" || {
    echo "[V1] PRECHECK_INVALID: git worktree list 失败" >&2; exit 2
}

# 在册校验: 分支 $BRANCH 出现在 worktree list
if ! printf '%s\n' "$WTLIST" | grep -qF "[$BRANCH]"; then
    echo "[V1] PRECHECK_INVALID: 分支 $BRANCH 不在 worktree list 在册(主仓 $MAIN_REPO)" >&2
    exit 2
fi
# base 分支须存在
if ! git -C "$MAIN_REPO" rev-parse --verify "$BASE^{commit}" >/dev/null 2>&1; then
    echo "[V1] PRECHECK_INVALID: base 分支 '$BASE' 不存在于主仓" >&2
    exit 2
fi

echo "[V1] OK: worktree $WT_PATH 在册, branch=$BRANCH, main=$MAIN_REPO, base=$BASE"

# [2026-09-12 R2 P1-2] MERGE_HEAD 检测改绝对路径: 首选 --path-format=absolute(部分 git 版本
# 不支持); 回退: rev-parse --git-dir, 相对路径时先 cd 主仓解析为绝对
mh_abs="$(git -C "$MAIN_REPO" rev-parse --path-format=absolute --git-path MERGE_HEAD 2>/dev/null)"
if [ -z "$mh_abs" ]; then
    gh_dir="$(git -C "$MAIN_REPO" rev-parse --git-dir 2>/dev/null)" || gh_dir=""
    if [ -n "$gh_dir" ]; then
        case "$gh_dir" in /*) mh_abs="$gh_dir/MERGE_HEAD" ;; *) mh_abs="$MAIN_REPO/$gh_dir/MERGE_HEAD" ;; esac
    fi
fi
[ -n "$mh_abs" ] && [ -f "$mh_abs" ] && {
    echo "[V1] MERGE_IN_PROGRESS: 主仓 $MAIN_REPO 有未完成合并(存在 MERGE_HEAD)"
    echo "[V1] 恢复: git -C $MAIN_REPO merge --abort" >&2
    exit 8
}

# ---------- V2 worktree 干净 ----------
DIRTY="$(git -C "$WT_PATH" status --porcelain 2>/dev/null)"
if [ -n "$DIRTY" ]; then
    echo "[V2] PRECHECK_DIRTY: worktree 有未提交变更:"
    printf '%s\n' "$DIRTY"
    echo "[V2] PRECHECK_DIRTY: 先提交/还原再重跑" >&2
    exit 3
fi
echo "[V2] OK: worktree 干净"

# ---------- V3 scope 重叠 ----------
# 主仓未提交文件(改动+暂存+untracked; -uall 展开未跟踪目录不坍缩), 相对主仓路径
# [2026-09-12 S2 P2: 原 `awk '{print $NF}'` 对"未跟踪目录坍缩行(?? dir/)与含空格路径"双漏;
#  改 -z NUL 安全解析: read -d '' 逐条, 剥前 3 字符状态码取路径]
# [2026-09-12 R2 P2: V3 rename 记录: R/C 为两条 NUL 记录(新路径+旧路径), 状态首字符 R/C 时
#  额外消费下一条为旧路径; 重叠集取新路径(rename 会改写的目标)]
# [2026-09-12 R3 P2: 两侧口径统一 — 都走 -c core.quotePath=false 原始字节 + NUL 安全解析,
#  非 ASCII 路径(如 中文.txt)不再被 git 转义为 \344... 假阴性重叠漏检]
MAIN_DIRTY="$(git -C "$MAIN_REPO" -c core.quotePath=false status --porcelain -z -uall 2>/dev/null |
    while IFS= read -r -d '' entry; do
        st="${entry:0:3}"
        printf '%s\n' "${entry:3}"
        case "$st" in
        R??|C??) IFS= read -r -d '' _old || true ;;  # 第二条 NUL 记录 = 旧路径, 额外消费
        esac
    done)"
# 分支相对 merge-base 的变更文件, 相对主仓路径
MB="$(git -C "$MAIN_REPO" merge-base "$BASE" "$BRANCH" 2>/dev/null)"
if [ -z "$MB" ]; then
    echo "[V3] PRECHECK_INVALID: 无法计算 merge-base($BASE...$BRANCH)" >&2
    exit 2
fi
# [2026-09-12 R3 P2] BRANCH_FILES 与 MAIN_DIRTY 同口径: -c core.quotePath=false + --name-only -z
# NUL 解析(原换行解析对非 ASCII/含换行路径均失真); 两侧同为原始字节, 非 ASCII 路径重叠可检出
BRANCH_FILES="$(git -C "$MAIN_REPO" -c core.quotePath=false diff --name-only -z "$MB" "$BRANCH" 2>/dev/null |
    tr '\0' '\n')"
OVERLAP=""
if [ -n "$MAIN_DIRTY" ] && [ -n "$BRANCH_FILES" ]; then
    OVERLAP="$(comm -12 <(printf '%s\n' "$MAIN_DIRTY" | sort -u) \
                              <(printf '%s\n' "$BRANCH_FILES" | sort -u))"
fi
if [ -n "$OVERLAP" ]; then
    echo "[V3] SCOPE_OVERLAP: 主仓未提交文件 ∩ 分支变更文件:"
    printf '%s\n' "$OVERLAP"
    echo "[V3] SCOPE_OVERLAP: 主仓有与任务范围重叠的未提交变更, 先处理主仓再重跑" >&2
    exit 4
fi
echo "[V3] OK: 主仓无 scope 重叠(merge-base $MB)"

# ---------- V4 已合并检测 ----------
CLEANUP_LINE=""
ALREADY=0
MERGE_COMMIT=""
if git -C "$MAIN_REPO" merge-base --is-ancestor "$BRANCH" "$BASE" 2>/dev/null; then
    echo "[V4] ALREADY_MERGED: $BRANCH 已在 $BASE(merge-base $MB) — 跳过合并(另一窗口可能已合并) (nothing enters base)"
    # [2026-12-13 task-merge-back-safety] ALREADY_MERGED 不跑 M 分析(无增量进入 base); --analyze-only 亦无内容可分析。
    if [ "$ANALYZE_ONLY" -eq 1 ]; then
        echo "[merge-analysis] ALREADY_MERGED: --analyze-only 但分支已合入, 无增量可分析, exit 0"
        exit 0
    fi
    ALREADY=1
    # ALREADY_MERGED: merge commit = branch tip 已在 base 祖先链上; 取 branch tip 作为可追溯 SHA
    MERGE_COMMIT="$(git -C "$MAIN_REPO" rev-parse --verify "$BRANCH" 2>/dev/null || echo unknown)"
    CLEANUP_LINE="git worktree remove $WT_PATH && git branch -d $BRANCH"
else
    # ---------- V5 master 前进检测 ----------
    BASE_HEAD="$(git -C "$MAIN_REPO" rev-parse --verify "$BASE" 2>/dev/null)"
    if [ "$BASE_HEAD" != "$MB" ]; then
        if [ "$DO_FORCE" -ne 1 ]; then
            echo "[V5] MASTER_AHEAD: $BASE HEAD $BASE_HEAD ≠ merge-base $MB — 建议先在 worktree 内 'git merge $BASE' 再重跑(--force 可强制)"
            echo "[V5] MASTER_AHEAD: 默认中止, 不代替用户做策略分叉" >&2
            exit 5
        fi
        echo "[V5] MASTER_AHEAD(警告): $BASE 已前进($MB → $BASE_HEAD), --force 继续; 冲突仍 STOP(exit 7)"
    else
        echo "[V5] OK: $BASE 未前进(HEAD == merge-base)"
    fi

    # ---------- M: 预演合并分析门 (merge-analysis, TASK_PLANNER_MERGE_ANALYSIS_ENFORCE) ----------
    # What: 在 --no-ff 实际合并之前，用预演合并树(merge-tree --write-tree)做缺陷分析：
    #   HR1=合并树相对 base_head 新增测试失败；HR2=保护区删除/重命名/移出或机械截断；
    #   HR3=结构 selftest 在物化树失败；HR4=git-baseline mustkeep LOST；HR-harness=runner/guard 与
    #   merge-base 版本不一致；SR-*=软风险。产出 merge-analysis.json 并据此给出 go/no-go。
    # Why: 原实现把合并当纯 git 操作，V6 前无预演树、无回归对比、无决策记录与回滚锚，合并可能倒退
    #   (FND-1/FND-6)。本阶段把"是否合并"变成有证据的交付决策；硬风险默认拒绝(exit 9)，软风险须
    #   具体理由(exit 10)。off 档整体跳过(行为与改造前一致)。
    # 报告放行语义: 脚本每次重算全部硬风险，绝不采信报告内 verdict/HR 结论作为放行依据。
    if [ "$MERGE_ANALYSIS_ENFORCE" != "off" ]; then
        MA_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
        MA_LIB="$MA_SCRIPT_DIR/lib/protected-paths.sh"
        if [ ! -f "$MA_LIB" ]; then
            echo "[merge-analysis] MISSING_LIB $MA_LIB" >&2
            echo "[merge-analysis] 受管路径单源缺失; enforce/warn 档 fail-closed exit 2 (off 档不检查)" >&2
            exit 2
        fi
        # 惰性 source 单源正则; 读完立即恢复选项: 主脚本只 set -u，而 lib 顶部 set -euo pipefail，
        # 若不恢复会让后续整脚本继承 -e/pipefail → 既有失败容忍逻辑(|| true 等)语义漂移。
        # [2026-12-13 task-merge-back-safety-align P2] 改为「保存 set +o → source → eval 恢复」范式
        # (与 cc-main-gates.sh:8-19 同源): 精确还原宿主进入本段前的全部 shell 选项，而非硬编码 set +e/
        # set +o pipefail(可能静默关闭调用方已启用的其他选项，如 -E/-T)。
        _ma_saved_opts="$(set +o)"
        # shellcheck disable=SC1090
        . "$MA_LIB"
        eval "$_ma_saved_opts" >/dev/null 2>&1 || true
        unset _ma_saved_opts
        if [ -z "${TASK_PLANNER_PROTECTED_REGEX:-}" ]; then
            echo "[merge-analysis] MISSING_LIB $MA_LIB (未导出 TASK_PLANNER_PROTECTED_REGEX)" >&2
            exit 2
        fi

        MA_BASE_HEAD="$BASE_HEAD"
        MA_BRANCH_TIP="$(git -C "$MAIN_REPO" rev-parse --verify "$BRANCH" 2>/dev/null)"
        if [ -z "$MA_BRANCH_TIP" ]; then
            echo "[merge-analysis] MERGE_CONFLICT_PREVIEW: 无法解析 branch tip '$BRANCH'" >&2
            exit 11
        fi
        MA_MB="$MB"

        # --- (1) 预演合并树: git merge-tree --write-tree 第一行即 tree oid，冲突 rc≠0 ---
        if ! MA_MT_OUT="$(git -C "$MAIN_REPO" merge-tree --write-tree "$MA_BASE_HEAD" "$MA_BRANCH_TIP" 2>&1)"; then
            echo "[merge-analysis] MERGE_CONFLICT_PREVIEW: 预演合并冲突 base=$MA_BASE_HEAD branch=$MA_BRANCH_TIP"
            printf '%s\n' "$MA_MT_OUT" | head -n 40 >&2
            echo "[merge-analysis] MERGE_CONFLICT_PREVIEW — 预演冲突不写报告、不产生 mid-merge 态; 先在 worktree 内 git merge $BASE 消解冲突后重跑本脚本" >&2
            exit 11
        fi
        MA_TREE_OID="$(printf '%s\n' "$MA_MT_OUT" | head -n1 | tr -d '[:space:]')"
        if [ -z "$MA_TREE_OID" ] || ! git -C "$MAIN_REPO" cat-file -e "${MA_TREE_OID}^{tree}" 2>/dev/null; then
            echo "[merge-analysis] MERGE_CONFLICT_PREVIEW: merge-tree 未返回合法 tree oid('$MA_TREE_OID')" >&2
            exit 11
        fi

        # --- 物化工作区: 临时提交 + detached worktree（合并树 / 基线各一）；失败即 force remove + prune ---
        MA_WORK="$(mktemp -d "${TMPDIR:-/tmp}/merge-analysis.XXXXXX")" || {
            echo "[merge-analysis] WARN: mktemp 失败, 无法物化预演树" >&2; exit 1
        }
        MA_MERGED_WT="$MA_WORK/merged"
        MA_BASE_WT="$MA_WORK/base"
        MA_ADDED_WTS=""
        ma_cleanup() {
            local _w
            for _w in $MA_ADDED_WTS; do
                [ -n "$_w" ] || continue
                git -C "$MAIN_REPO" worktree remove --force "$_w" >/dev/null 2>&1 || true
            done
            git -C "$MAIN_REPO" worktree prune >/dev/null 2>&1 || true
            rm -rf "$MA_WORK" 2>/dev/null || true
        }
        trap 'ma_cleanup' EXIT
        MA_TMP_COMMIT="$(GIT_AUTHOR_NAME="tp-analysis" GIT_AUTHOR_EMAIL="tp-analysis@local" \
            GIT_COMMITTER_NAME="tp-analysis" GIT_COMMITTER_EMAIL="tp-analysis@local" \
            GIT_AUTHOR_DATE="2000-01-01T00:00:00 +0000" GIT_COMMITTER_DATE="2000-01-01T00:00:00 +0000" \
            git -C "$MAIN_REPO" commit-tree "$MA_TREE_OID" -p "$MA_BASE_HEAD" -p "$MA_BRANCH_TIP" \
            -m "merge-analysis preview (ephemeral, not pushed)")" || {
            echo "[merge-analysis] WARN: commit-tree 失败, 无法物化预演树" >&2; exit 1
        }
        if git -C "$MAIN_REPO" worktree add --detach "$MA_MERGED_WT" "$MA_TMP_COMMIT" >/dev/null 2>&1; then
            MA_ADDED_WTS="$MA_ADDED_WTS $MA_MERGED_WT"
        else
            echo "[merge-analysis] WARN: 物化合并树 worktree 失败: $MA_MERGED_WT" >&2; exit 1
        fi
        if git -C "$MAIN_REPO" worktree add --detach "$MA_BASE_WT" "$MA_BASE_HEAD" >/dev/null 2>&1; then
            MA_ADDED_WTS="$MA_ADDED_WTS $MA_BASE_WT"
        else
            echo "[merge-analysis] WARN: 物化基线 worktree 失败: $MA_BASE_WT" >&2; exit 1
        fi

        MA_HARD="$MA_WORK/hard.tsv"; MA_SOFT="$MA_WORK/soft.tsv"
        : > "$MA_HARD"; : > "$MA_SOFT"
        MA_HARDIDS=""

        # --- (7) HR-harness: runner/guard 相对 merge-base 是否被改（先于选集生成比对）---
        # 自指例外: 仅当被比对脚本在两棵树内容一致(sha 相同)时不触发；两次测量复用同一脚本 → 同一 harness。
        for _hf in "skills/task-planner/scripts/run-selftests.sh" "skills/task-planner/scripts/selftest-assertion-guard.sh"; do
            _b_blob="$(git -C "$MAIN_REPO" rev-parse "$MA_BRANCH_TIP:$_hf" 2>/dev/null || true)"
            _m_blob="$(git -C "$MAIN_REPO" rev-parse "$MA_MB:$_hf" 2>/dev/null || true)"
            if [ -z "$_b_blob" ] || [ -z "$_m_blob" ]; then
                printf 'HR-harness\t%s 缺失(merge-base 或分支缺该文件, 无法比对 harness 版本)\n' "$_hf" >> "$MA_HARD"
                MA_HARDIDS="$MA_HARDIDS HR-harness"
            elif [ "$_b_blob" != "$_m_blob" ]; then
                printf 'HR-harness\t%s 相对 merge-base 已变更(%s→%s) — 合并前后测试 harness 不同源, 回归对比不可信\n' "$_hf" "$_m_blob" "$_b_blob" >> "$MA_HARD"
                MA_HARDIDS="$MA_HARDIDS HR-harness"
            fi
        done

        # --- (3) HR1: 受影响选集在物化树内生成, 两侧显式 --only 跑同一选集对比 ---
        MA_FAST_ONLY='worktree-required|worktree-gate|format-contract|waiver-log|hook-latency|todo-plan-integration'
        MA_RUNNER_REL="skills/task-planner/scripts/run-selftests.sh"
        MA_TESTS_MODE=""
        MA_ONLY=""
        MA_FAST_UNACCEPTED=0
        if [ -n "${TEST_CMD:-}" ]; then
            MA_TESTS_MODE="TEST_CMD"
        elif [ -f "$MA_MERGED_WT/$MA_RUNNER_REL" ]; then
            MA_AFF_OUT="$(cd "$MA_MERGED_WT" && bash "$MA_RUNNER_REL" --affected --base "$MA_BASE_HEAD" --status 2>&1 || true)"
            if printf '%s\n' "$MA_AFF_OUT" | grep -q '跑 fast 集'; then
                MA_TESTS_MODE="FAST_FALLBACK"; MA_ONLY="$MA_FAST_ONLY"; MA_FAST_UNACCEPTED=1
            else
                MA_ONLY="$(printf '%s\n' "$MA_AFF_OUT" | sed -n 's/.*子集模式: //p' | tail -n1)"
                if [ -n "$MA_ONLY" ]; then
                    MA_TESTS_MODE="AFFECTED"
                else
                    MA_TESTS_MODE="FAST_FALLBACK"; MA_ONLY="$MA_FAST_ONLY"; MA_FAST_UNACCEPTED=1
                fi
            fi
        else
            MA_TESTS_MODE="SKIP_NO_RUNNER"
        fi
        MA_TESTS_JSON="$MA_WORK/tests.json"
        if [ "$MA_TESTS_MODE" = "SKIP_NO_RUNNER" ]; then
            printf '{"mode":"SKIP_NO_RUNNER","new_fails":[],"increased_fails":[]}\n' > "$MA_TESTS_JSON"
            echo "[merge-analysis] tests: SKIP_NO_RUNNER (物化树无 run-selftests.sh 且未提供 --test-cmd — 显式披露, 不宣称无失败)"
            printf 'SR-no-tests\t无 runner 且未提供 --test-cmd; 合并前未实跑受影响集\t可能合入未验证的回归; 无法宣称无失败\trun-selftests.sh --fresh\tTotal: 0 PASS=0 FAIL=0 (未运行)\n' >> "$MA_SOFT"
        else
            ma_run_tests() {  # $1=worktree $2=outfile
                local _wt="$1" _out="$2" _rc=0
                if [ "$MA_TESTS_MODE" = "TEST_CMD" ]; then
                    ( cd "$_wt" && eval "$TEST_CMD" ) > "$_out" 2>&1 || _rc=$?
                else
                    ( cd "$_wt" && bash "$MA_RUNNER_REL" --only "$MA_ONLY" ) > "$_out" 2>&1 || _rc=$?
                fi
                printf 'rc=%s\n' "$_rc" >> "$_out"
            }
            ma_run_tests "$MA_MERGED_WT" "$MA_WORK/merged.tests"
            ma_run_tests "$MA_BASE_WT" "$MA_WORK/base.tests"
            python3 - "$MA_WORK/merged.tests" "$MA_WORK/base.tests" "$MA_TESTS_MODE" "$MA_TESTS_JSON" <<'PYMA'
import sys, re, json
merged_p, base_p, mode, outp = sys.argv[1:5]

def parse(p):
    res = {}; failed = set(); guard = []; last_rc = None
    try:
        txt = open(p, encoding='utf-8', errors='replace').read()
    except Exception:
        txt = ''
    for line in txt.splitlines():
        m = re.match(r'^\[(run|FAIL)\]\s+(\S+)\s+\(rc=(\d+)(?:\s+PASS=(\d+))?\s+FAIL=(\d+)\)', line)
        if m:
            res[m.group(2)] = (int(m.group(3)), int(m.group(5)))
            continue
        if line.startswith('Failed:'):
            for n in line[len('Failed:'):].split():
                failed.add(n)
            continue
        if '[ASSERTION-GUARD-FAIL]' in line:
            mm = re.search(r'\[ASSERTION-GUARD-FAIL\]\s*(\S+)?', line)
            guard.append(mm.group(1) if (mm and mm.group(1)) else 'assertion-guard')
            continue
        mr = re.match(r'^rc=(\d+)$', line)
        if mr:
            last_rc = int(mr.group(1))
    return res, failed, guard, last_rc

mr, mf, mg, mrc = parse(merged_p)
br, bf, bg, brc = parse(base_p)
new_fails = set(mf - bf)
increased = []
if mode == 'TEST_CMD':
    if mrc not in (0, None) and (brc == 0 or brc is None):
        new_fails.add('TEST_CMD')
else:
    for name, (rc, fc) in mr.items():
        if name in br:
            brc2, bfc2 = br[name]
            if fc > bfc2 or (brc2 == 0 and rc != 0):
                increased.append(name)
        else:
            if rc != 0 or fc > 0:
                new_fails.add(name)
    for g in mg:
        if g not in bg:
            new_fails.add('ASSERTION-GUARD:' + g)
doc = {'mode': mode, 'new_fails': sorted(new_fails), 'increased_fails': sorted(set(increased))}
open(outp, 'w', encoding='utf-8').write(json.dumps(doc, ensure_ascii=False))
PYMA
            # HR1 判定: 新增失败/失败计数上升 → 硬风险
            # [2026-12-13 task-merge-back-safety-align P2] 原 `|| echo 0` 会把 tests.json 损坏/不可解析
            # （PYMA 刚写入，正常路径不会发生）静默当成 0 → HR1 fail-open 假绿。此处仅本处消费该 JSON，
            # 损坏即环境/脚本缺陷，改为显式 TESTS_JSON_PARSE_FAIL + fail-closed exit 1（SKIP_NO_RUNNER
            # 走合法 JSON 空数组，不受影响）。
            if ! MA_T_NEW="$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));print(len(d.get("new_fails",[])))' "$MA_TESTS_JSON" 2>/dev/null)"; then
                echo "[merge-analysis] TESTS_JSON_PARSE_FAIL: $MA_TESTS_JSON 不可解析 — fail-closed exit 1 (HR1 判定不可信)" >&2
                exit 1
            fi
            if ! MA_T_INC="$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));print(len(d.get("increased_fails",[])))' "$MA_TESTS_JSON" 2>/dev/null)"; then
                echo "[merge-analysis] TESTS_JSON_PARSE_FAIL: $MA_TESTS_JSON 不可解析 — fail-closed exit 1 (HR1 判定不可信)" >&2
                exit 1
            fi
            if [ "${MA_T_NEW:-0}" -gt 0 ] || [ "${MA_T_INC:-0}" -gt 0 ]; then
                printf 'HR1\t合并树相对 base_head 新增测试失败 new=%s increased=%s (mode=%s)\n' "$MA_T_NEW" "$MA_T_INC" "$MA_TESTS_MODE" >> "$MA_HARD"
                MA_HARDIDS="$MA_HARDIDS HR1"
            fi
        fi
        if [ "$MA_FAST_UNACCEPTED" -eq 1 ] && [ "$MERGE_ANALYSIS_ENFORCE" = "enforce" ]; then
            printf 'SR-fast-fallback\t受影响集回退为 fast 集(mode=FAST_FALLBACK), enforce 下须全量否则须显式接受\tfast 集不是受影响集, 可能漏跑本次改动域的回归\trun-selftests.sh --fresh (全量)\tTotal: fast-only\n' >> "$MA_SOFT"
        fi

        # --- (4) HR2 + 结构 SR: net diff(base_head→合并树) 经单源正则与结构阈值判定 ---
        MA_MAX_FILES="${TASK_PLANNER_MA_SR_MAX_FILES:-40}"
        MA_MAX_LINES="${TASK_PLANNER_MA_SR_MAX_LINES:-2000}"
        MA_AUTH="$MAIN_REPO/authority"
        python3 - "$MAIN_REPO" "$MA_BASE_HEAD" "$MA_TREE_OID" "$MA_HARD" "$MA_SOFT" "$MA_AUTH" "$MA_MAX_FILES" "$MA_MAX_LINES" "$TASK_PLANNER_PROTECTED_REGEX" <<'PYHR2'
import sys, os, re, subprocess, json

repo, base, tree, hard_p, soft_p, auth_dir, max_files, max_lines, prot_re = sys.argv[1:10]
max_files = int(max_files); max_lines = int(max_lines)

def git(*a):
    p = subprocess.run(['git', '-C', repo, '-c', 'core.quotePath=false'] + list(a),
                       stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    return p.returncode, p.stdout

rc, out = git('diff', '--name-status', '-z', base, tree)
recs = []
if rc == 0:
    parts = out.split(b'\x00')
    i = 0
    while i < len(parts):
        st = parts[i].decode('utf-8', 'replace')
        if not st:
            i += 1; continue
        if st[0] in ('R', 'C'):
            old = parts[i+1].decode('utf-8', 'replace'); new = parts[i+2].decode('utf-8', 'replace')
            recs.append((st[0], old, new)); i += 3
        else:
            path = parts[i+1].decode('utf-8', 'replace')
            recs.append((st[0], path, path)); i += 2

rc_ns, ns_out = git('diff', '--numstat', '-z', base, tree)
numstat = {}
if rc_ns == 0:
    for chunk in ns_out.split(b'\x00'):
        if not chunk: continue
        s = chunk.decode('utf-8', 'replace')
        m = re.match(r'^(\d+|-)\t(\d+|-)\t(.*)$', s, re.S)
        if m:
            a = 0 if m.group(1) == '-' else int(m.group(1))
            d = 0 if m.group(2) == '-' else int(m.group(2))
            numstat[m.group(3)] = (a, d)

def is_prot(path):
    try:
        return re.search(prot_re, path) is not None
    except re.error:
        return False

def new_line_count(path):
    rc, out = git('show', f'{tree}:{path}')
    if rc != 0:
        return 0
    return out.count(b'\n') + (0 if out.endswith(b'\n') or not out else 1)

# 读取 authority merge-exempt 条目
exempts = []  # list of (entry_id, glob)
def glob_to_re(g):
    if g.strip() in ('*', '**', ''):
        return None
    out = ['^']
    i = 0
    while i < len(g):
        c = g[i]
        if c == '*':
            if i + 1 < len(g) and g[i+1] == '*':
                out.append('.*'); i += 2; continue
            out.append('[^/]*'); i += 1; continue
        if c == '?':
            out.append('[^/]'); i += 1; continue
        out.append(re.escape(c)); i += 1
    out.append('$')
    try:
        return re.compile(''.join(out))
    except re.error:
        return None
for fn in ('auth-decision.jsonl', 'auth-explicit.jsonl'):
    p = os.path.join(auth_dir, fn)
    if not os.path.isfile(p):
        continue
    try:
        for line in open(p, encoding='utf-8'):
            line = line.strip()
            if not line:
                continue
            try:
                e = json.loads(line)
            except Exception:
                continue
            if e.get('status') != 'active' or e.get('superseded_by'):
                continue
            src = e.get('source') or {}
            sfile = str(src.get('file', '')) if isinstance(src, dict) else ''
            if not sfile.endswith('authority/inbox.md'):
                continue
            quote = str(e.get('quote', ''))
            for t in (e.get('tags') or []):
                if isinstance(t, str) and t.startswith('merge-exempt:'):
                    g = t[len('merge-exempt:'):]
                    if g and g in quote:  # 引文逐字含同一 glob
                        exempts.append((str(e.get('id', '')), g))
    except Exception:
        pass

def exempted(path):
    for eid, g in exempts:
        rx = glob_to_re(g)
        if rx and rx.match(path):
            return eid
    return None

hard = []; soft = []
changed = set()
for st, old, new in recs:
    changed.add(new)
    if st == 'D' and is_prot(old):
        eid = exempted(old)
        if eid:
            soft.append(('SR-protected', old, f'保护区删除已由 authority {eid} 豁免', 'run-selftests.sh --fresh', 'n/a'))
        else:
            hard.append(('HR2', f'保护区文件被删除: {old}'))
    elif st == 'R' and is_prot(old):
        eid = exempted(old)
        if eid:
            soft.append(('SR-protected', f'{old}->{new}', f'保护区重命名已由 authority {eid} 豁免', 'run-selftests.sh --fresh', 'n/a'))
        else:
            extra = '(移出保护区)' if not is_prot(new) else ''
            hard.append(('HR2', f'保护区文件被重命名/移出{extra}: {old} -> {new}'))
    elif st in ('M', 'A') and is_prot(new):
        soft.append(('SR-protected', new, '保护区修改/新增; 失败模式=既有合并/结构回归',
                     'bash skills/task-planner/scripts/run-selftests.sh --fresh', '见 tests 汇总'))

# 机械截断: 删除行>50% 且结果<20 行
for st, old, new in recs:
    if st not in ('M', 'D'):
        continue
    a, d = numstat.get(new, (0, 0))
    if d <= 0:
        continue
    if d > (a + d) / 2.0:
        nlc = 0 if st == 'D' else new_line_count(new)
        if nlc < 20:
            hard.append(('HR2', f'机械截断(删除{d}行>50% 且结果{nlc}行<20): {new}'))

# 结构软风险
nfiles = len(changed)
tot_lines = sum(a + d for (a, d) in numstat.values())
if nfiles > max_files:
    soft.append(('SR-size-files', f'{nfiles} 文件 > {max_files}', '改动面过大易引入回归', 'run-selftests.sh --fresh', 'n/a'))
if tot_lines > max_lines:
    soft.append(('SR-size-lines', f'{tot_lines} 行 > {max_lines}', '改动行数过大', 'run-selftests.sh --fresh', 'n/a'))
skills = set()
for c in changed:
    m = re.match(r'^skills/([^/]+)/', c)
    if m:
        skills.add(m.group(1))
if len(skills) > 1:
    soft.append(('SR-cross-skill', f'跨 {len(skills)} 个 skill: {",".join(sorted(skills))}', '跨 skill 改动耦合面大', 'run-selftests.sh --fresh', 'n/a'))
if any('references/critical-rules' in c for c in changed):
    soft.append(('SR-rules-volume', '改动 references/critical-rules 规则卷', '规则卷改动影响所有计划判定', 'selftest-registry.sh + 相关套件', 'n/a'))
if any(c.startswith('skills/task-planner/templates/') for c in changed):
    soft.append(('SR-template', '改动计划模板', '模板改动影响渲染契约', 'selftest-format-contract', 'n/a'))
scripts_changed = [c for c in changed if re.search(r'/scripts/.*\.(sh|py|ts)$', c)]
selftest_changed = [c for c in changed if re.search(r'selftest-.*\.sh$', c)]
if scripts_changed and not selftest_changed:
    soft.append(('SR-no-selftest', f'{len(scripts_changed)} 个脚本改动但无 selftest 改动', '脚本改动缺少回归覆盖', 'run-selftests.sh --fresh', 'n/a'))

# diff 删除注释行 / 惰性指针消失
rc_d, d_out = git('diff', '-U0', base, tree)
removed_comments = 0; removed_ptr = 0
if rc_d == 0:
    for line in d_out.split(b'\n'):
        if not line.startswith(b'-') or line.startswith(b'---'):
            continue
        body = line[1:].decode('utf-8', 'replace')
        if re.match(r'^\s*(#|//)', body):
            removed_comments += 1
        if re.search(r'\]\(references/', body) or re.search(r'references/[^\s)]*\.md', body):
            removed_ptr += 1
if removed_comments > 0:
    soft.append(('SR-comment-removed', f'删除 {removed_comments} 行注释', '删除注释可能丢失 Why/根因说明', 'git diff 复核', 'n/a'))
if removed_ptr > 0:
    soft.append(('SR-lazy-pointer', f'删除 {removed_ptr} 处惰性指针', '惰性引用消失导致规范链断裂', 'check-lazy-refs.sh', 'n/a'))

with open(hard_p, 'a', encoding='utf-8') as f:
    for hid, ev in hard:
        f.write(f'{hid}\t{ev}\n')
with open(soft_p, 'a', encoding='utf-8') as f:
    for sid, ev, fm, vc, os_ in soft:
        f.write(f'{sid}\t{ev}\t{fm}\t{vc}\t{os_}\n')
PYHR2

        # --- (5) HR3: 相关文件真实变更时, 物化树内跑既有结构 selftest (DF-03/check-lazy-refs/BP-08) ---
        MA_CHANGED_N="$(git -C "$MAIN_REPO" diff --name-only "$MA_BASE_HEAD" "$MA_TREE_OID" 2>/dev/null | wc -l | tr -d ' ')"
        if [ "${MA_CHANGED_N:-0}" -gt 0 ]; then
            for _hr3 in "skills/task-planner/scripts/selftest-deployed-form.sh" "skills/task-planner/scripts/check-lazy-refs.sh" "skills/task-planner/scripts/selftest-batch-pilot.sh"; do
                _hr3_path="$MA_MERGED_WT/$_hr3"
                if [ ! -f "$_hr3_path" ]; then
                    echo "[merge-analysis] HR3 SKIP: 物化树无 $_hr3 (不执行缺失脚本)"
                    continue
                fi
                if ! ( cd "$MA_MERGED_WT" && bash "$_hr3" ) > "$MA_WORK/hr3.out" 2>&1; then
                    printf 'HR3\t物化树结构 selftest 失败: %s (见报告/复跑 %s)\n' "$_hr3" "$_hr3" >> "$MA_HARD"
                    MA_HARDIDS="$MA_HARDIDS HR3"
                fi
            done
        fi

        # --- (6) HR4: git-baseline mustkeep LOST 判定 (只读) ---
        MA_PLAN_DIR="$MAIN_REPO/plans/$TASK_ID"
        MA_SIDECAR="$MA_PLAN_DIR/.git-baseline.json"
        MA_HR4_STATE=""
        if [ ! -d "$MA_PLAN_DIR" ]; then
            MA_HR4_STATE="SKIP_NO_PLAN"
            echo "[merge-analysis] hr4=SKIP_NO_PLAN (无计划目录 $MA_PLAN_DIR)"
        elif [ ! -f "$MA_SIDECAR" ]; then
            MA_HR4_STATE="SKIP_NO_SIDECAR"
            echo "[merge-analysis] hr4=SKIP_NO_SIDECAR (计划目录存在但无 .git-baseline.json)"
        else
            MA_MK_COUNT="$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));mk=d.get("mustkeep") or {};print(mk.get("count",0) if isinstance(mk,dict) else 0)' "$MA_SIDECAR" 2>/dev/null || echo ERR)"
            if [ "$MA_MK_COUNT" = "ERR" ]; then
                MA_HR4_STATE="SKIP_NO_SIDECAR"
                echo "[merge-analysis] hr4=SKIP_NO_SIDECAR (.git-baseline.json 不可解析, 不静默当作通过)" >&2
            elif [ "${MA_MK_COUNT:-0}" -le 0 ]; then
                MA_HR4_STATE="OK"
            else
                # 枚举 mustkeep (id/verbatim/target/anchor) 并对物化树逐条查证 verbatim 仍存在
                MA_RECOVERY="$MA_SCRIPT_DIR/lib/plan-recovery.sh"
                if [ -f "$MA_RECOVERY" ]; then
                    MA_MK_TSV="$(bash "$MA_RECOVERY" mustkeep "$MA_PLAN_DIR" 2>/dev/null || true)"
                    MA_LOST=0
                    while IFS=$'\t' read -r _mkid _mkverb _mktgt _mkanchor; do
                        [ -n "$_mktgt" ] || continue
                        _mktree_file="$MA_MERGED_WT/$_mktgt"
                        if [ ! -f "$_mktree_file" ] || ! grep -qF -- "$_mkverb" "$_mktree_file" 2>/dev/null; then
                            printf 'HR4\tmustkeep LOST %s: %s (verbatim 在物化树中消失)\n' "$_mkid" "$_mktgt" >> "$MA_HARD"
                            MA_HARDIDS="$MA_HARDIDS HR4"
                            MA_LOST=$((MA_LOST+1))
                        fi
                    done <<< "$MA_MK_TSV"
                    [ "$MA_LOST" -eq 0 ] && MA_HR4_STATE="OK"
                else
                    MA_HR4_STATE="SKIP_NO_SIDECAR"
                    echo "[merge-analysis] hr4=SKIP_NO_SIDECAR (缺 plan-recovery.sh, 无法枚举 mustkeep)" >&2
                fi
            fi
        fi

        # --- 语义段 + 软风险接受: 解析 --rationale-file / --accept-risk, 比对三锚判过期 ---
        MA_STALE=0
        python3 - "$MA_WORK" "$MA_BASE_HEAD" "$MA_BRANCH_TIP" "$MA_TREE_OID" "${RATIONALE_FILE:-}" "${ACCEPT_RISK:-}" <<'PYSEM'
import sys, os, json
work, base, branch, tree, rationale, accept = sys.argv[1:7]

def load(p):
    if not p or not os.path.isfile(p):
        return None
    try:
        with open(p, encoding='utf-8') as f:
            return json.load(f)
    except Exception:
        return 'ERR'

rat = load(rationale)
acc = load(accept)
stale = 0
semantic = {'defects': [], 'verdict': 'pending'}
accepted = set()

def absorb_soft(obj):
    if not isinstance(obj, dict):
        return
    for sr in (obj.get('soft_risks') or []):
        if isinstance(sr, dict):
            sid = str(sr.get('id', ''))
            if sid and sr.get('failure_mode') and sr.get('verify_cmd') and sr.get('out_summary'):
                accepted.add(sid)

if isinstance(rat, dict):
    if any(k in rat for k in ('base_head', 'branch_tip', 'tree_oid')):
        if (str(rat.get('base_head', '')) != base or str(rat.get('branch_tip', '')) != branch
                or str(rat.get('tree_oid', '')) != tree):
            stale = 1
    sem = rat.get('semantic')
    if isinstance(sem, dict):
        semantic = {'defects': sem.get('defects', []), 'verdict': str(sem.get('verdict', 'pending'))}
    absorb_soft(rat)
if isinstance(acc, dict):
    absorb_soft(acc)
elif isinstance(acc, list):
    for sr in acc:
        if isinstance(sr, dict):
            sid = str(sr.get('id', ''))
            if sid and sr.get('failure_mode') and sr.get('verify_cmd') and sr.get('out_summary'):
                accepted.add(sid)

if rat == 'ERR' or acc == 'ERR':
    # 损坏的入参: 视为过期/不可用, 强制重跑 --analyze-only
    stale = 1
open(os.path.join(work, 'stale.flag'), 'w').write('1' if stale else '0')
open(os.path.join(work, 'accepted.json'), 'w', encoding='utf-8').write(json.dumps(sorted(accepted), ensure_ascii=False))
open(os.path.join(work, 'semantic.json'), 'w', encoding='utf-8').write(json.dumps(semantic, ensure_ascii=False))
PYSEM

        # 决策: 先判过期(exit 13)，再写报告，再判硬/软风险
        MA_STALE="$(cat "$MA_WORK/stale.flag" 2>/dev/null || echo 0)"
        if [ "$MA_STALE" = "1" ]; then
            echo "[merge-analysis] STALE: rationale/accept-risk 三锚(base_head/branch_tip/tree_oid)与重算不一致或文件损坏 — exit 13, 先重跑 --analyze-only 刷新分析" >&2
            exit 13
        fi

        # --- 汇总计数 ---
        MA_HARD_N="$(wc -l < "$MA_HARD" | tr -d ' ')"
        MA_SOFT_N="$(wc -l < "$MA_SOFT" | tr -d ' ')"
        MA_NOW="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        MA_ACCEPTED="$(cat "$MA_WORK/accepted.json" 2>/dev/null || echo '[]')"

        # 计算未被接受的软风险 id 列表 (含 SR-no-tests/SR-fast-fallback)
        MA_UNACCEPTED="$(python3 - "$MA_SOFT" "$MA_ACCEPTED" <<'PYUN'
import sys, json
soft_p, acc_json = sys.argv[1:3]
try:
    accepted = set(json.loads(acc_json))
except Exception:
    accepted = set()
un = []
try:
    for line in open(soft_p, encoding='utf-8'):
        cols = line.rstrip('\n').split('\t')
        if not cols or not cols[0]:
            continue
        if cols[0] not in accepted:
            un.append(cols[0])
except Exception:
    pass
print('\t'.join(sorted(set(un))))
PYUN
)"

        # --- 写 merge-analysis.json (先 TMPDIR 暂存 → 原子落盘; 外来/损坏同名文件 exit 12) ---
        MA_REPORT_DEST="$MA_PLAN_DIR/merge-analysis.json"
        MA_REPORT_TMP="$MA_WORK/report.json"
        MA_ENV_MODE="$MERGE_ANALYSIS_ENFORCE"
        python3 - "$MA_WORK" "$TASK_ID" "$BASE" "$MA_BASE_HEAD" "$MA_BRANCH_TIP" "$MA_TREE_OID" \
            "$MA_HARD" "$MA_SOFT" "$MA_TESTS_JSON" "$MA_NOW" "$MA_ENV_MODE" "$MA_REPORT_TMP" <<'PYREP'
import sys, json
(work, task_id, base, base_head, branch_tip, tree_oid, hard_p, soft_p,
 tests_p, now, env_mode, outp) = sys.argv[1:13]
hard = []
try:
    for line in open(hard_p, encoding='utf-8'):
        cols = line.rstrip('\n').split('\t')
        if not cols or not cols[0].strip():
            continue
        hard.append({'id': cols[0], 'evidence': cols[1] if len(cols) > 1 else ''})
except Exception:
    pass
soft = []
try:
    for line in open(soft_p, encoding='utf-8'):
        cols = line.rstrip('\n').split('\t')
        if not cols or not cols[0].strip():
            continue
        soft.append({'id': cols[0], 'evidence': cols[1] if len(cols) > 1 else '',
                     'failure_mode': cols[2] if len(cols) > 2 else '',
                     'verify_cmd': cols[3] if len(cols) > 3 else '',
                     'out_summary': cols[4] if len(cols) > 4 else ''})
except Exception:
    pass
try:
    tests = json.load(open(tests_p, encoding='utf-8'))
except Exception:
    tests = {'mode': 'UNKNOWN', 'new_fails': [], 'increased_fails': []}
try:
    semantic = json.load(open(work + '/semantic.json', encoding='utf-8'))
except Exception:
    semantic = {'defects': [], 'verdict': 'pending'}
doc = {
    'task_id': task_id, 'base': base, 'base_head': base_head, 'branch_tip': branch_tip,
    'tree_oid': tree_oid, 'analysis_generated_at': now, 'tests': tests,
    'hard_risks': hard, 'soft_risks': soft, 'semantic': semantic,
    'rollback': {'base_head': base_head, 'revert_cmd': 'git revert -m 1 <merge-sha>'},
    'env_mode': env_mode, 'generated_at': now,
}
with open(outp, 'w', encoding='utf-8') as f:
    json.dump(doc, f, ensure_ascii=False, indent=2)
    f.write('\n')
PYREP

        # 落盘目标: 有主仓计划目录 → <plan-dir>/merge-analysis.json (同 task 原子覆盖+留 .prev);
        #           无计划目录 → $TMPDIR/merge-analysis-<task>-<pid>.json
        ma_place_report() {  # $1 = tmp report path; echo 实际落点
            local _tmp="$1" _dest _prev
            if [ -d "$MA_PLAN_DIR" ]; then
                _dest="$MA_REPORT_DEST"
                if [ -f "$_dest" ]; then
                    # 外来/损坏同名文件 → exit 12 (不覆盖他人报告)
                    local _tid _ok=0
                    _tid="$(python3 -c 'import json,sys
try:
    d=json.load(open(sys.argv[1]))
    print(str(d.get("task_id","")))
except Exception:
    print("__ERR__")' "$_dest" 2>/dev/null || echo __ERR__)"
                    if [ "$_tid" = "__ERR__" ]; then
                        echo "[merge-analysis] REPORT_CONFLICT: 既有 $_dest 不可解析(损坏) — exit 12" >&2
                        return 12
                    elif [ "$_tid" != "$TASK_ID" ]; then
                        echo "[merge-analysis] REPORT_CONFLICT: 既有 $_dest 属外来 task_id='$_tid'(≠$TASK_ID) — exit 12, 拒绝覆盖" >&2
                        return 12
                    fi
                    _prev="$_dest.prev"
                    cp -f "$_dest" "$_prev" 2>/dev/null || true
                fi
                local _dirtmp="$_dest.tmp.$$"
                cp -f "$_tmp" "$_dirtmp" 2>/dev/null || { echo "[merge-analysis] WARN: 无法写 $_dirtmp" >&2; return 1; }
                mv -f "$_dirtmp" "$_dest" 2>/dev/null || { rm -f "$_dirtmp" 2>/dev/null; return 1; }
                printf '%s\n' "$_dest"
            else
                _dest="${TMPDIR:-/tmp}/merge-analysis-${TASK_ID}-$$.json"
                cp -f "$_tmp" "$_dest" 2>/dev/null || return 1
                printf '%s\n' "$_dest"
            fi
        }

        MA_PLACED="$(ma_place_report "$MA_REPORT_TMP")"; MA_PLACE_RC=$?
        if [ "${MA_PLACE_RC:-1}" -ne 0 ]; then
            exit "$MA_PLACE_RC"
        fi
        echo "[merge-analysis] report: $MA_PLACED"
        echo "[merge-analysis] hard_risks=$MA_HARD_N soft_risks=$MA_SOFT_N tests_mode=$MA_TESTS_MODE env_mode=$MA_ENV_MODE"
        [ "$MA_HARD_N" -gt 0 ] && sed 's/^/  [HARD] /' "$MA_HARD"
        [ "$MA_SOFT_N" -gt 0 ] && sed 's/^/  [SOFT] /' "$MA_SOFT"

        # --- --analyze-only: 只产报告并 exit 0 (rc 不代表 verdict; 见 usage) ---
        if [ "$ANALYZE_ONLY" -eq 1 ]; then
            ma_cleanup
            trap - EXIT
            echo "[merge-analysis] --analyze-only: 已产出报告, 不合并, exit 0 (rc≠verdict: 请阅读报告 hard/soft/semantic)"
            exit 0
        fi

        # --- 决策 ---
        if [ "$MA_HARD_N" -gt 0 ]; then
            if [ "$MA_ENV_MODE" = "enforce" ]; then
                echo "[merge-analysis] BLOCKED: 硬风险 $MA_HARD_N 项, enforce 档拒绝合并 (exit 9); 消解后重跑 --analyze-only 复验" >&2
                ma_cleanup; trap - EXIT
                exit 9
            else
                echo "[merge-analysis] WARN: 硬风险 $MA_HARD_N 项, warn 档不拦截, 继续合并" >&2
            fi
        fi
        if [ -n "${MA_UNACCEPTED:-}" ]; then
            if [ "$MA_ENV_MODE" = "enforce" ]; then
                echo "[merge-analysis] BLOCKED: 软风险未接受: $(printf '%s' "$MA_UNACCEPTED" | tr '\t' ' ') — enforce 档要求每条软风险经 --accept-risk 或 rationale 提供失败模式+验证命令+输出摘要 (exit 10)" >&2
                ma_cleanup; trap - EXIT
                exit 10
            else
                echo "[merge-analysis] WARN: 软风险未接受: $(printf '%s' "$MA_UNACCEPTED" | tr '\t' ' ') — warn 档不拦截" >&2
            fi
        fi

        # 预演分析通过: 清理物化 worktree, 释放 trap, 继续 V6 实际合并
        ma_cleanup
        trap - EXIT
        echo "[merge-analysis] OK: 预演分析通过 (hard=$MA_HARD_N soft=$MA_SOFT_N mode=$MA_TESTS_MODE); 继续实际合并"

        # merge 前复核 refs 未变 (分析窗口内 refs 前进 → exit 13)
        MA_BASE_NOW="$(git -C "$MAIN_REPO" rev-parse --verify "$BASE" 2>/dev/null)"
        MA_BRANCH_NOW="$(git -C "$MAIN_REPO" rev-parse --verify "$BRANCH" 2>/dev/null)"
        if [ "$MA_BASE_NOW" != "$MA_BASE_HEAD" ] || [ "$MA_BRANCH_NOW" != "$MA_BRANCH_TIP" ]; then
            echo "[merge-analysis] STALE: 分析后 refs 已变化(base $MA_BASE_HEAD→$MA_BASE_NOW / branch $MA_BRANCH_TIP→$MA_BRANCH_NOW) — exit 13, 重跑 --analyze-only" >&2
            exit 13
        fi
    fi

    # ---------- V6 合并执行 ----------
    if ! merge_out="$(git -C "$MAIN_REPO" merge --no-ff "$BRANCH" 2>&1)"; then
        echo "[V6] MERGE_CONFLICT: merge --no-ff $BRANCH 失败:"
        printf '%s\n' "$merge_out"
        echo "[V6] MERGE_CONFLICT — 冲突=收口义务(2026-11-04 Rule 101.2): 调用方走 41.1 消解链(并集/三方/手动解+复验)解决所有冲突后重跑本脚本; 仅消解配额耗尽才真门 STOP 报告用户" >&2
        # [2026-09-12 S2 P2: 主仓可能残留 mid-merge 态, 重跑前须先 abort, 否则 V1 MERGE_HEAD 检测 exit 8 自锁]
        echo "[V6] 恢复: git -C $MAIN_REPO merge --abort (清除 mid-merge 态后重跑; 需保留合并结果则手工解冲突)" >&2
        # [Rule 97.6 仲裁 / 2026-11-04 Rule 101.2] 主进程消费本 [V6] MERGE_CONFLICT exit 7 时先走 41.1 消解链配额（并集/三方/手动解冲突+复验）解决所有冲突后重跑本脚本；仅消解配额耗尽才真门（Rule 95.5）STOP 报告用户；本脚本 exit 7=机械状态报告不变，收口义务在 LLM 行为层（101.2），不改脚本行为
        exit 7
    fi
    MERGE_COMMIT="$(git -C "$MAIN_REPO" rev-parse --verify HEAD 2>/dev/null)"
    echo "[V6] MERGED: $MERGE_COMMIT"
    # [2026-12-13 task-merge-back-safety] 合入后断言受审树 == 实际合入树; 不一致 exit 14 并打印回滚锚(不自动 reset)。
    # Why: FMEA P2 — 分析窗口内 refs 若已变化, 仓库可能把未经审查的内容合入基线; 必须用 HEAD^{tree} 对账。
    if [ -n "${MA_TREE_OID:-}" ]; then
        MA_HEAD_TREE="$(git -C "$MAIN_REPO" rev-parse "HEAD^{tree}" 2>/dev/null)"
        if [ "$MA_HEAD_TREE" != "$MA_TREE_OID" ]; then
            echo "[V6] MERGE_TREE_MISMATCH: 实际合入 HEAD^{tree}=$MA_HEAD_TREE ≠ 受审 tree_oid=$MA_TREE_OID — exit 14" >&2
            echo "[V6] 回滚锚: git -C $MAIN_REPO revert -m 1 $MERGE_COMMIT (未自动 reset; 请人工确认后执行)" >&2
            exit 14
        fi
        echo "[V6] MERGE_TREE_VERIFIED: HEAD^{tree} == 受审树 $MA_TREE_OID"
    fi
    CLEANUP_LINE="git worktree remove $WT_PATH && git branch -d $BRANCH"
fi

# (2026-12-13 task-merge-back-safety) 清理段已移至 --deploy 之后(新顺序: M分析→merge→stage-advance→deploy→cleanup)。
# 现场保留语义: 任一后续步骤(stage-advance/deploy)失败均不清理 worktree/分支, 便于核对与回滚。
# 清理块本体(含 [CLEANUP-DONE] 字面量与头注释, SM-21 mutation 锚)见本文件末尾 exit 0 之前。

# ---------- [stage-advance] merge_back 证据写入 + stage2 pending 登记 (Rule 119) ----------
# 2026-11-27 task-boundary-advance-20261127: 成功路径(merge --no-ff 成功且 cleanup 完成后、
# 最终 exit 0 之前)登记 merge_back + 两段式 pending。失败路径不写 merge_back。
# [stage-advance] marker: gate/probe/selftest 依赖此段存在性做 mutation 判别。
if [ -n "${MERGE_COMMIT:-}" ] && [ "${MERGE_COMMIT:-unknown}" != "unknown" ]; then
    _sa_plan_dir="$MAIN_REPO/plans/$TASK_ID"
    _sa_plan_state="$_sa_plan_dir/plan-state.json"
    _sa_task_id="$TASK_ID"
    _sa_merge_sha7="$(printf '%s' "$MERGE_COMMIT" | cut -c1-7)"
    if [ ! -f "$_sa_plan_state" ]; then
        echo "[merge-back] WARN: plan-state.json 不存在, 跳过登记: $_sa_plan_state" >&2
    else
        _sa_write_rc=0
        _sa_write_out="$(python3 - "$_sa_plan_state" "$_sa_task_id" "$_sa_merge_sha7" "$_sa_plan_dir" <<'PYSA'
import json, os, sys, tempfile

state_path, expected_task_id, sha7, plan_dir = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
try:
    with open(state_path, 'r', encoding='utf-8') as f:
        doc = json.load(f)
except Exception as e:
    print(f'WARN: plan-state.json 读取失败: {e}')
    sys.exit(2)

actual = str(doc.get('task_id', '') or '')
if actual != expected_task_id:
    print(f'WARN: task_id 不匹配, 拒绝写入 (expected={expected_task_id} actual={actual})')
    sys.exit(3)

iso = doc.get('isolation')
if not isinstance(iso, dict):
    iso = {}
iso['merge_back'] = f'merged({sha7})'
doc['isolation'] = iso

d = os.path.dirname(state_path)
fd, tmp = tempfile.mkstemp(dir=d, prefix='.plan-state.', suffix='.tmp')
try:
    with os.fdopen(fd, 'w', encoding='utf-8') as f:
        json.dump(doc, f, ensure_ascii=False, indent=2)
        f.write('\n')
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, state_path)
except Exception as e:
    try:
        os.unlink(tmp)
    except Exception:
        pass
    print(f'WARN: plan-state.json 写入失败: {e}')
    sys.exit(4)

# 两段式声明检测
tags = doc.get('tags') if isinstance(doc.get('tags'), list) else []
has_rc_tag = any(isinstance(t, str) and t.startswith('rootcause-followup:') for t in tags)
findings_path = os.path.join(plan_dir, 'findings.md')
has_rc_pass = False
has_na = False
try:
    with open(findings_path, 'r', encoding='utf-8') as f:
        ftxt = f.read()
    has_rc_pass = '[rootcause-followup:PASS]' in ftxt
    has_na = '[rootcause-followup:N/A]' in ftxt
except Exception:
    pass
is_two_stage = has_rc_tag or has_rc_pass
# N/A 信号优先于 pending：仅 N/A 且无 PASS/tag 时不登记 pending
if has_na and not has_rc_pass and not has_rc_tag:
    print('OK na-signal')
    sys.exit(0)
if not is_two_stage:
    print('OK no-two-stage')
    sys.exit(0)

plans_root = os.path.dirname(plan_dir)
rc_dir = os.path.join(plans_root, f'{expected_task_id}-rc')
if os.path.isdir(rc_dir):
    print('OK rc-exists')
    sys.exit(0)

follow_tag = f'followup-of:{expected_task_id}'
changed = False
if follow_tag not in tags:
    tags.append(follow_tag)
    tags = sorted(set([t for t in tags if isinstance(t, str)]))
    doc['tags'] = tags
    changed = True

idx_path = os.path.join(plans_root, '.tags-index.json')
idx = {}
if os.path.isfile(idx_path):
    try:
        with open(idx_path, 'r', encoding='utf-8') as f:
            idx = json.load(f)
        if not isinstance(idx, dict):
            idx = {}
    except Exception:
        idx = {}
ref = f'{expected_task_id}#tags/{follow_tag}'
refs = idx.get(follow_tag)
if not isinstance(refs, list):
    refs = []
if ref not in refs:
    refs.append(ref)
    refs = sorted(set(refs))
    idx[follow_tag] = refs
    changed = True

if changed:
    fd, tmp = tempfile.mkstemp(dir=d, prefix='.plan-state.', suffix='.tmp')
    try:
        with os.fdopen(fd, 'w', encoding='utf-8') as f:
            json.dump(doc, f, ensure_ascii=False, indent=2)
            f.write('\n')
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, state_path)
    except Exception as e:
        try:
            os.unlink(tmp)
        except Exception:
            pass
        print(f'WARN: plan-state.json followup tag 写入失败: {e}')
        sys.exit(4)
    fd2, tmp2 = tempfile.mkstemp(dir=plans_root, prefix='.tags-index.', suffix='.tmp')
    try:
        with os.fdopen(fd2, 'w', encoding='utf-8') as f:
            json.dump(idx, f, ensure_ascii=False, indent=2)
            f.write('\n')
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp2, idx_path)
    except Exception as e:
        try:
            os.unlink(tmp2)
        except Exception:
            pass
        print(f'WARN: tags-index.json 写入失败: {e}')
        sys.exit(4)

print(f'PENDING {expected_task_id}-rc')
sys.exit(0)
PYSA
)" || _sa_write_rc=$?
        if [ "$_sa_write_rc" -eq 0 ]; then
            echo "[merge-back] merged(${_sa_merge_sha7})"
            case "$_sa_write_out" in
                PENDING\ *)
                    _sa_rc_id="${_sa_write_out#PENDING }"
                    echo "[stage2-pending] task=${_sa_task_id} rc_plan=${_sa_rc_id}"
                    echo "[stage2-pending] action: git -C \"$MAIN_REPO\" worktree add \"$MAIN_REPO/tmp/worktrees/${_sa_rc_id}\" -b \"wt/${_sa_rc_id}\" master && bash \"$MAIN_REPO/skills/task-planner/scripts/init-session.sh\" \"$MAIN_REPO/plans/${_sa_rc_id}\""
                    ;;
                "OK na-signal")
                    echo "[stage2-pending] N/A: ${_sa_task_id} 标记 rootcause-followup:N/A，跳过阶段2登记"
                    ;;
                OK*)
                    : # no-two-stage / rc-exists - 保持向后兼容，仅 merge-back 行
                    ;;
                *)
                    [ -n "$_sa_write_out" ] && echo "[merge-back] WARN: 未预期输出: $_sa_write_out" >&2
                    ;;
            esac
        else
            [ -n "$_sa_write_out" ] && echo "[merge-back] WARN: $_sa_write_out" >&2
            echo "[merge-back] WARN: merge_back/stage2 登记失败 (rc=$_sa_write_rc)，不阻断主流程" >&2
        fi
    fi
fi

# [2026-12-13 task-merge-back-safety-align P1-4] 合并成功后部署阶段失败的回滚锚提示。
# What: 向 stderr 打印 merge sha、`git revert -m 1 <merge-sha>` 回滚命令、worktree/分支保留状态与备份路径。
# Why: V6 合并已成功后 --deploy 失败(exit 6/1)时清理段尚未执行 → worktree/分支/backup 实际保留，
#   但原输出没有统一 merge-sha revert 锚，用户难以快速回退。清理只在 deploy/stage-advance 成功后才跑，
#   因此失败出口必须显式告知现场仍保留。设计为纯函数(只依赖入参/全局兜底)，可被 selftest 抽取直测，
#   避免在每个失败分支重复大段输出；不改任何既有 exit code 与 [DEPLOY] token。
print_post_merge_recovery_hint() {
    local merge_sha="${1:-${MERGE_COMMIT:-unknown}}"
    local main_repo="${2:-${MAIN_REPO:-<main-repo>}}"
    local wt="${3:-${WT_PATH:-<worktree>}}"
    local br="${4:-${BRANCH:-<branch>}}"
    local backup="${5:-}"
    {
        echo "[MERGE-RECOVERY] merge 已成功(sha=$merge_sha)但后续部署阶段失败 — 现场保留, 未执行清理"
        echo "[MERGE-RECOVERY] 回滚锚: git -C $main_repo revert -m 1 $merge_sha"
        echo "[MERGE-RECOVERY] worktree 保留: $wt ; 分支保留: $br (失败路径不清理)"
        if [ -n "$backup" ]; then
            echo "[MERGE-RECOVERY] 部署备份保留: $backup"
        fi
    } >&2
}

# ---------- --deploy 逐位重部署对账 ----------
# [2026-09-12 S2 P0+P1 重写: 原实现"rm 先于 cp 验证 + 空格分词"可摧毁受保护路径(worktree/主仓/HOME)
#  且 exit 0 假绿。现: slot IFS 安全解析 + validate_slot 前缀守卫 + cp→rm→mv 原子替换(tmp 建同目录保 mv 原子)。]
# [2026-09-17 task-v077: 部署源/对账基准由 SKILL_ROOT(脚本运行处)改为主仓 $MAIN_REPO/skills/task-planner
#  (DEPLOY_SRC) — 修复从部署位运行时的假 IDENTICAL(自 copy 自 diff 恒真); 源缺失 fail-closed DRIFT exit 6。]
if [ "$DO_DEPLOY" -eq 1 ]; then
    # [2026-09-12 R2 P0] SKILL_ROOT 推导消除 /scripts/.. 字面量: cd+pwd -P 输出规范化绝对路径
    # (dirname 比 ${BASH_SOURCE%/*} 语义更明确, 与脚本目录推导口径一致)
    SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
    # [2026-09-17 task-v077] DEPLOY_SRC 推导: 部署源 = 主仓 canonical 内容 $MAIN_REPO/skills/task-planner。
    # 修复 v076 实证的假 IDENTICAL: 原实现以 SKILL_ROOT(脚本运行处)为 cp 源与 diff 基准 — 从部署位运行时
    # 以陈旧副本自 copy 再自 diff, 恒真假绿。SKILL_ROOT 仅保留于守卫(GUARDS 行)与自位 REJECTED 提示。
    DEPLOY_SRC="$MAIN_REPO/skills/task-planner"
    # [2026-11-26 事故修复] 期望技能名=部署源 basename, 作为 slot 身份强校验的唯一真源。
    # Why: 2026-11-26 真实事故 — 调用方误传 skills 父目录并用 --allow-home-slot 放行,
    # validate_slot 仅校验路径形态不校验 basename, rm -rf slot 后把 stage 移入导致四位 skills 根被覆盖。
    EXPECTED_SKILL_NAME="$(basename "$DEPLOY_SRC")"
    # [2026-11-26 事故修复] 部署 cache 根: stage/backup 统一落盘于此, 绝不落 skills 扫描根或 git 仓内。
    # Why: .bak/.stage 留在 skills 扫描根且含 SKILL.md 时仍被技能加载器识别=重大漏洞;
    # 备份放 .zcode(git 管理仓)会搞乱项目。用户裁决: 固定放 ~/.cache/task-planner-deploy/。
    DEPLOY_CACHE_ROOT="${TASK_PLANNER_DEPLOY_CACHE_ROOT:-${HOME:-}/.cache/task-planner-deploy}"
    # [2026-09-17 task-v077] fail-closed: 主仓无 skills/task-planner(非标准仓布局) → 显式 DRIFT exit 6,
    # 禁静默回退 SKILL_ROOT(回退 = 假 IDENTICAL 根因复发)。DRIFT 置位延迟至下方 DRIFT 初始化之后
    # (防 R3 P3 类缺陷: 初始化置 0 吞掉标志 → 假绿回归)。
    # [2026-09-12 R3 P3] HOME 未设置且 env 未覆盖 → 显式 REJECTED + DRIFT=1(exit 6), 不静默继续。
    # SLOTS 三路均必赋值(防 set -u 下未初始化变量; 原 R3 缺陷: HOME 空分支漏赋 SLOTS,
    # read <<< "" 产出单空元素循环被跳过 → exit 0 假绿, 已实证修复)。DRIFT 必须先于分支初始化
    # (原 477 行循环前无条件 DRIFT=0 会把此处置的 DRIFT=1 重置 → 假绿回归, 已实证修复)
    # [2026-09-17 task-v077] DRIFT 初始化上移: 源缺失判定已置 DRIFT=1, 此处置 0 会吞掉标志(假绿回归,
    # 与 R3 P3 同类缺陷; 现源缺失→保持 DRIFT=1, HOME 未设分支仍自行置位)
    DRIFT=0
    [ -d "$DEPLOY_SRC" ] || {
        echo "[DEPLOY] DRIFT: (部署源不存在: $DEPLOY_SRC — 主仓布局缺失, 禁回退 SKILL_ROOT)"
        DRIFT=1
    }
	    # [2026-11-25 task-skill-deploy-fix] B2: 共享默认槽位函数，SLOTS/DEFAULT_DEPLOY_ROOTS 同源，避免再漂移。
	    # 不加入 .agents（全局保护区, 走 TASK_PLANNER_DEPLOY_SLOTS env 显式覆盖）。
	    default_deploy_slots() {
	        printf '%s' "$HOME/.zcode/skills/task-planner:$HOME/.claude/skills/task-planner:$HOME/.config/opencode/skills/task-planner:$HOME/.cursor/skills/task-planner:$HOME/.continue/skills/task-planner"
	    }
	    if [ -n "${TASK_PLANNER_DEPLOY_SLOTS:-}" ]; then
	        SLOTS="$TASK_PLANNER_DEPLOY_SLOTS"
	    elif [ -n "${HOME:-}" ]; then
	        SLOTS="$(default_deploy_slots)"
	    else
        SLOTS=""
        echo "[DEPLOY] REJECTED: (HOME 未设置 — 默认部署位不可解析)"
        DRIFT=1
    fi
    # 受保护路径集合(带类型, |:type 后缀):
    # [2026-09-12 R3 P0] $HOME:home 白名单口径(slot=$HOME/.zcode 假绿实证 — 摧毁 $HOME/.zcode/{skills,memories,AGENTS.md}):
    # home 类型 slot **仅当** norm_path(slot) 位于任一 DEFAULT_DEPLOY_ROOTS 默认部署根之内(或等于)才放行;
    # 其余 $HOME 子路径($HOME/.ssh、$HOME/.zcode 本身等) → 按 inside 规则 REJECTED。
    # 显式逃生口 --allow-home-slot(默认关): $HOME 内部任意子路径放行(风险自担, 文档注明)。
    # full=exact+inside+ancestor 全向(SKILL_ROOT/WT_PATH/MAIN_REPO)。
    # ${HOME:-} 防 env -u HOME 下 set -u 中止; 空 guard 在比较前已过滤。
    GUARDS="${HOME:-}:home|$SKILL_ROOT:full|$WT_PATH:full|$MAIN_REPO:full"
    # [2026-11-26 事故修复] 扫描根身份清单: 用于 slot 身份校验与 cache 根隔离检查。
    # Why: slot 必须精确等于 <scan_root>/<EXPECTED_SKILL_NAME>; cache 根若落在扫描根/仓内,
    # stage/backup 仍可被技能加载器识别或污染 git 仓, 必须 fail-closed。
    SCAN_ROOTS=()
    if [ -n "${HOME:-}" ]; then
        SCAN_ROOTS+=("$HOME/.zcode/skills" "$HOME/.claude/skills" "$HOME/.config/opencode/skills" "$HOME/.cursor/skills" "$HOME/.continue/skills")
    fi
    # TASK_PLANNER_DEPLOY_SLOTS 显式注入时, 其父目录也视为扫描根参与隔离检查(不放宽身份白名单)。
    if [ -n "${TASK_PLANNER_DEPLOY_SLOTS:-}" ]; then
        IFS=':' read -r -a _scan_extra <<< "$TASK_PLANNER_DEPLOY_SLOTS"
        for _se in "${_scan_extra[@]}"; do
            [ -n "$_se" ] || continue
            SCAN_ROOTS+=("$(dirname "$_se")")
        done
    fi
    # [2026-09-12 R2 P3] 本批次 tmpdir 数组累积, trap 逐个清理(原前缀 glob 匹配他进程 .tmp-deploy.*)
    BATCH_TMPDIRS=()
    # [task-v159 F5] staging 原子化路径用: slot 归一路径与对应 stage/backup 路径(并行数组, 下标对齐)
    SLOTDIRS=()
    STAGEDIRS=()
    SLOTBACKUPS=()
    SLOTNORMS=()
    # [2026-11-26 事故修复+用户裁决复核] trap 兜底: stage/backup 全部位于 DEPLOY_CACHE_ROOT(扫描根外)。
    # 异常中断时若 slot 缺席且 backup 存在 → 优先恢复(保持旧技能可用)。
    # 2026-11-26 用户裁决: "回位+备份保留""不希望得到任何伤害" — 任何失败回位在 backup→slot 成功后,
    # 必须在 cache 根保留该 backup 的物理副本(cp -a slotdir backupdir); cp 失败仅 stderr WARN, 绝不静默删 backup。
    slotbak=""
    slotdir=""
    cleanup_tmpdirs() {
        for _t in ${BATCH_TMPDIRS[@]+"${BATCH_TMPDIRS[@]}"}; do
            [ -n "$_t" ] && rm -rf "$_t" 2>/dev/null
        done
        # legacy 单槽位兼容变量兜底
        if [ -n "${slotbak:-}" ] && [ ! -e "${slotdir:-x}" ] && [ -e "${slotbak:-y}" ]; then
            if mv "$slotbak" "$slotdir" 2>/dev/null; then
                cp -a "$slotdir" "$slotbak" 2>/dev/null || echo "[deploy-cache] WARN: trap 回位后备份副本重建失败, backup 路径: $slotbak" >&2
            fi
        fi
        local _i _sd _sb _sl
        for _i in $( [ ${#SLOTDIRS[@]} -gt 0 ] && seq 0 $((${#SLOTDIRS[@]}-1)) ); do
            _sl="${SLOTDIRS[$_i]:-}"
            _sd="${STAGEDIRS[$_i]:-}"
            _sb="${SLOTBACKUPS[$_i]:-}"
            [ -n "$_sl" ] || continue
            # slot 缺席且 backup 存在 → 优先恢复(保持旧技能可用)；恢复成功后重建物理备份副本(用户裁决: 回位+备份保留)。
            if [ ! -e "$_sl" ] && [ -n "$_sb" ] && [ -e "$_sb" ]; then
                if mv "$_sb" "$_sl" 2>/dev/null; then
                    if ! cp -a "$_sl" "$_sb" 2>/dev/null; then
                        echo "[deploy-cache] WARN: trap 回位后备份副本重建失败, backup 路径: $_sb" >&2
                    fi
                    [ -n "$_sd" ] && [ -e "$_sd" ] && rm -rf "$_sd" 2>/dev/null
                    continue
                else
                    echo "[deploy-cache] WARN: trap 恢复失败, 保留 backup: $_sb" >&2
                fi
            fi
            # slot 已存在时清理残留 stage; backup 保留策略由调用点决定(成功后显式删除)
            [ -n "$_sd" ] && [ -e "$_sd" ] && rm -rf "$_sd" 2>/dev/null
        done
        return 0
    }
    trap 'cleanup_tmpdirs' EXIT

    # [2026-09-12 R2 P0] 统一规范化: realpath -m 优先(不要求路径存在); 失败回退纯串归并
    # (循环 //→/、逐段剥 .、.. 弹出上一段, /.. → /)
    norm_path() {
        local p
        p="$(realpath -m -- "$1" 2>/dev/null)" && { printf '%s\n' "$p"; return 0; }
        p="${1#./}"
        local -a seg=()
        local s
        local IFS='/'
        local raw="$p"
        read -r -a seg <<< "$raw"
        local out=()
        for s in "${seg[@]}"; do
            if [ -z "$s" ] || [ "$s" = "." ]; then continue; fi
            if [ "$s" = ".." ]; then
                [ ${#out[@]} -gt 0 ] && unset 'out[${#out[@]}-1]'; continue
            fi
            out+=("$s")
        done
        if [ ${#out[@]} -eq 0 ]; then printf '/\n'; else
            printf '/%s\n' "$(IFS='/'; echo "${out[*]}")"
        fi
    }

    # [2026-11-26 事故修复] cache 根安全断言: stage/backup 绝不可落在 skills 扫描根或任一 git 仓目录内。
    # Why: 扫描根内的 .stage/.bak 若含 SKILL.md 会被技能加载器识别=重大漏洞; git 仓内备份会搞乱项目。
    # fail-closed: 任何不安全命中 → [deploy-cache] stderr + exit 1。
    assert_cache_root_safe() {
        local cache_norm
        cache_norm="$(norm_path "$DEPLOY_CACHE_ROOT")"
        [ -n "$cache_norm" ] && [ "$cache_norm" != "/" ] || {
            echo "[deploy-cache] FATAL: cache 根无效: $DEPLOY_CACHE_ROOT" >&2
            exit 1
        }
        # 扫描根隔离: cache 根不得等于/位于任一扫描根内, 也不得是扫描根的祖先(防把扫描根整个纳入 cache)
        local sr srn
        for sr in ${SCAN_ROOTS[@]+"${SCAN_ROOTS[@]}"}; do
            [ -n "$sr" ] || continue
            srn="$(norm_path "$sr")"
            [ -n "$srn" ] || continue
            if [ "$cache_norm" = "$srn" ]; then
                echo "[deploy-cache] FATAL: cache 根等于扫描根: $cache_norm == $srn" >&2; exit 1
            fi
            case "$cache_norm/" in "$srn"/*)
                echo "[deploy-cache] FATAL: cache 根位于扫描根内: $cache_norm in $srn" >&2; exit 1 ;;
            esac
            case "$srn/" in "$cache_norm"/*)
                echo "[deploy-cache] FATAL: cache 根是扫描根祖先: $cache_norm ancestor-of $srn" >&2; exit 1 ;;
            esac
        done
        # git 仓隔离: cache 根不得位于任一 git 仓内(覆盖主仓/worktree/任意扫描根下的 git 仓)。
        # 同时做路径前缀兜底: 即使 git 元数据不可用, 位于 MAIN_REPO/WT_PATH 下也拒绝。
        local _git_probe
        for _git_probe in "$MAIN_REPO" "$WT_PATH" "$SKILL_ROOT"; do
            [ -n "$_git_probe" ] || continue
            local _gp_norm
            _gp_norm="$(norm_path "$_git_probe")"
            if [ "$cache_norm" = "$_gp_norm" ]; then
                echo "[deploy-cache] FATAL: cache 根等于仓库路径: $cache_norm == $_gp_norm" >&2; exit 1
            fi
            case "$cache_norm/" in "$_gp_norm"/*)
                echo "[deploy-cache] FATAL: cache 根位于仓库路径内: $cache_norm in $_gp_norm" >&2; exit 1 ;;
            esac
            [ -d "$_git_probe" ] || continue
            local _git_top
            _git_top="$(git -C "$_git_probe" rev-parse --show-toplevel 2>/dev/null || true)"
            [ -n "$_git_top" ] || continue
            _git_top="$(norm_path "$_git_top")"
            if [ "$cache_norm" = "$_git_top" ]; then
                echo "[deploy-cache] FATAL: cache 根位于 git 仓内: $cache_norm in $_git_top" >&2; exit 1
            fi
            case "$cache_norm/" in "$_git_top"/*)
                echo "[deploy-cache] FATAL: cache 根位于 git 仓内: $cache_norm in $_git_top" >&2; exit 1 ;;
            esac
        done
        mkdir -p "$cache_norm" || { echo "[deploy-cache] FATAL: 无法创建 cache 根: $cache_norm" >&2; exit 1; }
        # 额外: 若 cache 根本身在某个 git work tree 中, 也拒绝(覆盖用户自定义路径)
        if git -C "$cache_norm" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
            echo "[deploy-cache] FATAL: cache 根位于 git work tree 内: $cache_norm" >&2; exit 1
        fi
        DEPLOY_CACHE_ROOT="$cache_norm"
    }

    # [2026-11-26 事故修复] slot 身份校验: basename 必须等于 EXPECTED_SKILL_NAME, 且规范化路径
    # 精确等于某个已配置扫描根下的 <root>/<EXPECTED_SKILL_NAME>。
    # Why: 2026-11-26 事故 — 父目录级 slot(basename=skills)被 validate_slot 放行,
    # 导致 rm -rf skills 根后四位 skills 根被覆盖。--allow-home-slot 不得绕过此身份校验。
    slot_identity_ok() {
        local norm="$1" raw="$2"
        local bn
        bn="$(basename "$norm")"
        if [ "$bn" != "$EXPECTED_SKILL_NAME" ]; then
            echo "[DEPLOY] REJECTED: $raw [slot-identity] basename '$bn' != expected '$EXPECTED_SKILL_NAME' (slot 必须是技能目录本身)"
            return 1
        fi
        local sr srn expected
        for sr in ${SCAN_ROOTS[@]+"${SCAN_ROOTS[@]}"}; do
            [ -n "$sr" ] || continue
            srn="$(norm_path "$sr")"
            expected="$srn/$EXPECTED_SKILL_NAME"
            if [ "$norm" = "$expected" ]; then
                return 0
            fi
        done
        echo "[DEPLOY] REJECTED: $raw [slot-identity] 规范化路径 '$norm' 不等于任一已配置扫描根下的 <root>/$EXPECTED_SKILL_NAME"
        return 1
    }

    # [2026-11-26 事故修复] post-verify 身份断言: 对账前确认 slot basename/规范化路径仍与声明值一致。
    # Why: 防止同源复制恒真或路径漂移导致假绿 IDENTICAL。
    assert_slot_identity_for_verify() {
        local slotdir="$1" declared_norm="$2"
        local actual_norm bn
        actual_norm="$(norm_path "$slotdir")"
        bn="$(basename "$actual_norm")"
        if [ "$bn" != "$EXPECTED_SKILL_NAME" ]; then
            echo "[DEPLOY] IDENTITY-MISMATCH: $slotdir (basename '$bn' != '$EXPECTED_SKILL_NAME')" >&2
            return 1
        fi
        if [ "$actual_norm" != "$declared_norm" ]; then
            echo "[DEPLOY] IDENTITY-MISMATCH: $slotdir (norm '$actual_norm' != declared '$declared_norm')" >&2
            return 1
        fi
        return 0
    }

    # [2026-11-26 事故修复] cache 内 per-slot 路径生成: 用 slot 规范化路径的 sha256 前缀隔离不同 slot。
    slot_cache_key() {
        local norm="$1"
        if command -v sha256sum >/dev/null 2>&1; then
            printf '%s' "$norm" | sha256sum | awk '{print substr($1,1,16)}'
        elif command -v shasum >/dev/null 2>&1; then
            printf '%s' "$norm" | shasum -a 256 | awk '{print substr($1,1,16)}'
        else
            # fallback: 可读但安全的转义 key
            printf '%s' "$norm" | sed 's#[^A-Za-z0-9._-]#_#g' | tail -c 64
        fi
    }

    # [2026-09-12 R2 P0] 守卫一次性规范化(循环外算好 norm 后数组): GUARDS 每项 "path:type" → "normpath:type"
    IFS='|' read -r -a guard_raw <<< "$GUARDS"
    guard_norm=()
    guard_type=()
    for g in "${guard_raw[@]}"; do
        [ -n "$g" ] || continue
        case "$g" in *:*) guard_norm+=("$(norm_path "${g%:*}")"); guard_type+=("${g##*:}") ;;
                 *) guard_norm+=("$(norm_path "$g")"); guard_type+=("full") ;;
        esac
    done

	    # [2026-09-12 R3 P0] 默认部署根白名单: home 类型 slot 仅当位于任一部署根之内(或等于)才放行 — 其余 $HOME 子路径按 inside 规则 REJECTED
	    # [2026-11-25 task-skill-deploy-fix] B2: 与 SLOTS 同源（5 位），不加入 .agents（全局保护区, env 显式覆盖）。
	    if [ -n "${HOME:-}" ]; then
	        DEFAULT_DEPLOY_ROOTS="$(default_deploy_slots)"
	    else
	        DEFAULT_DEPLOY_ROOTS=""
	    fi
    # 白名单根逐条规范化(循环外算好, 空根 — HOME 未设 — 比较前跳过)
    default_roots_norm=()
    if [ -n "${HOME:-}" ]; then
        IFS=':' read -r -a _dr_raw <<< "$DEFAULT_DEPLOY_ROOTS"
        for _r in "${_dr_raw[@]}"; do
            [ -n "$_r" ] || continue
            default_roots_norm+=("$(norm_path "$_r")")
        done
    fi

    validate_slot() {   # <slot> → 合法 return 0; 任一命中打印 REJECTED 并 return 1
        local slot="$1"
        [ -n "$slot" ] || { echo "[DEPLOY] REJECTED: $slot (空串 — 危险路径)"; return 1; }
        case "$slot" in /*) ;; *) echo "[DEPLOY] REJECTED: $slot (非绝对路径 — 危险路径)"; return 1 ;; esac
        case "$slot" in *" "*|*$'\t'*|*$'\n'*|*'*'*|*'?'*|*'['*) echo "[DEPLOY] REJECTED: $slot (含空白/glob 字符 — 危险路径)"; return 1 ;; esac
        # [2026-09-12 R2 P0] 规范化先于守卫比较: //tmp/x、/tmp/./x、/tmp/y/../x 三种拼写与 /tmp/x 同判
        local norm="$(norm_path "$slot")"
        [ -z "$norm" ] && { echo "[DEPLOY] REJECTED: $slot (规范化后为空 — 危险路径)"; return 1; }
        [ "$norm" = "/" ] && { echo "[DEPLOY] REJECTED: / (规范化后为根 — 危险路径)"; return 1; }
        # .git 末组件按规范化后判定
        case "$norm" in .git|*/.git) echo "[DEPLOY] REJECTED: $slot (末组件 .git — 危险路径)"; return 1 ;; esac
        # [2026-11-26 事故修复] slot 身份校验前置: basename 必须等于 EXPECTED_SKILL_NAME 且规范化路径
        # 精确等于已配置扫描根下 <root>/<EXPECTED_SKILL_NAME>。父目录级/祖先/后代/相对/worktree 自身/
        # 主仓根一律 REJECTED, 输出含 [slot-identity] token; --allow-home-slot 不得绕过此身份校验
        # (只影响 $HOME 白名单, 不放松 slot 身份)。前置于 guard 比较, 确保身份违规统一报 [slot-identity]。
        slot_identity_ok "$norm" "$slot" || return 1
        # [2026-09-12 R3 P0] 守卫比较按类型分支:
        #   home = 白名单口径(默认关): norm 位于任一 DEFAULT_DEPLOY_ROOTS 部署根内(或等于) → 放行
        #          (跳过其余 $HOME 检查, 生产三默认位均在 $HOME 下); 否则按 inside 规则 REJECTED
        #          (复审实证: 旧"home 整体豁免 inside"下 slot=$HOME/.zcode → rc=0 假绿,
        #           $HOME/.zcode/{skills,memories,AGENTS.md} 被摧毁)。
        #          显式逃生口 --allow-home-slot(默认关): $HOME 内部任意子路径放行, 风险自担。
        #   full = exact+inside+ancestor 全向(SKILL_ROOT/WT_PATH/MAIN_REPO)
        local i
        for i in $(seq 0 $((${#guard_norm[@]}-1))); do
            local gn="${guard_norm[$i]}" gt="${guard_type[$i]}"
            [ -n "$gn" ] || continue
            [ "$norm" = "$gn" ] && {
                _msg="[DEPLOY] REJECTED: $slot (= 受保护路径 ${guard_raw[$i]%:*})"
                case "${guard_raw[$i]%:*}" in
                "$SKILL_ROOT") _msg="$_msg(= 运行位自保护; 请改用主仓副本运行或手动 rm+cp 部署该位 — 部署源=主仓 skills/task-planner)" ;;
                esac
                echo "$_msg"; return 1; }
            if [ "$gt" = "home" ]; then
                # inside: slot 位于 $HOME 内部
                if ! [ "$ALLOW_HOME_SLOT" -eq 1 ]; then
                    case "$norm/" in
                    "$gn"/*)
                        for r in ${default_roots_norm[@]+"${default_roots_norm[@]}"}; do
                            [ -n "$r" ] || continue
                            case "$norm/" in "$r"/*|"$r") continue 2 ;; esac
                        done
                        echo "[DEPLOY] REJECTED: $slot (属 \$HOME 内部且不在默认部署根白名单内 — 危险路径; --allow-home-slot 可显式放行, 风险自担)"
                        return 1 ;;
                    esac
                fi
            else
                # 内部方向: slot 位于 guard 内部(full 全向才拒; home 已由白名单分支处理)
                case "$norm/" in "$gn"/*) echo "[DEPLOY] REJECTED: $slot (属受保护路径 ${guard_raw[$i]%:*} 内部 — 危险路径)"; return 1 ;; esac
            fi
            # 祖先方向(两种类型均拒): guard 位于 slot 内部 → rm -rf slot 必然摧毁 guard
            case "$gn/" in "$norm"/*) echo "[DEPLOY] REJECTED: $slot (是受保护路径 ${guard_raw[$i]%:*} 的祖先 — 危险路径)"; return 1 ;; esac
        done
        # home guard 为空(HOME 未设)时白名单无基准 — slot 非 $HOME 内部则无家可避, 直接放行(无 $HOME 检查可做)
        return 0
    }
    # [2026-11-26 事故修复] cache 根 fail-closed 校验: 必须在任何 staging/swap 前完成。
    # Why: cache 根落在扫描根/仓内会让 stage/backup 被加载器识别或污染 git 仓。
    assert_cache_root_safe

    # [2026-09-12 R3] 部署循环恒执行(不再条件包裹): HOME 未设且 env 未覆盖时 SLOTS="" → 循环零次,
    # DRIFT=1 已在上方(SLOTS 分支, 先于循环初始化)置位 → 仍走 exit 6
    # (DRIFT=0 初始化已移至 SLOTS 分支之前; 条件包裹会吞掉 HOME 空的 DRIFT 标志, 均已实证修复 rc=0 假绿回归)
    # [2026-09-17 task-v077] 对账基准 = DEPLOY_SRC(主仓 skills/task-planner), 非脚本运行处
    # [2026-09-27 task-v091 C-5] 部署对账两级化：L1 确定性文件集合差（抓增/缺/改名）+ L2 内容定向 diff（git porcelain 清单）+≥3 抽检；残留面=清单外同名文件带外热改
    # C-5 两级对账(定义先于 deploy 循环; 原 :555 全树 diff -rq 改为两级, 省 2 次全树内容读取成本):
    #   L1 确定性文件集合差: find|sort 逐行 diff — 抓增(多余)/缺(缺失)/改名, 全树文件面保留(确定性断言)
    #   L2 内容定向 diff: git 程序化清单(git diff --name-only MB..BRANCH 限 skills/task-planner, 禁手填 — 来源恒为 git 输出)
    #      + ≥3 清单外同名文件内容抽检(清单外不足 3 则全取; 取排序前 3 保可复现, 不依赖 $RANDOM)
    #   保守回退: 清单为空/不可用(无 skill 变更 / 非 git 环境 / 清单命令失败) → 全交集内容对比
    #   (语义与旧全树 diff -rq 等价, 非静默降级)
    #   残留面(明示): 清单外同名文件的带外内容热改不在定向清单内, 靠 ≥3 概率抽检兜底(未抽中即漏检, 记录在案)
    # 返回 0=IDENTICAL / 1=DRIFT(DRIFT 明细行 DRIFT-L1/DRIFT-L2 先行打印; 判定行与退出码语义不变, 由调用方打印)
    _re_lines() { [ -n "${1-}" ] && printf '%s\n' "$1"; return 0; }   # 空安全行清单(空变量→零行, 防 comm 对单空行误匹配)
    deploy_reconcile() {
        local slotdir="$1"
        local src_list slot_list
        # L1: 两侧相对路径文件清单(skill 根内相对路径口径; find -L 与 cp -rL 实体化口径一致, %P 输出相对路径)
        src_list="$(find -L "$DEPLOY_SRC" -type f -printf '%P\n' 2>/dev/null | sed 's|^\./||' | LC_ALL=C sort)"
        slot_list="$(cd "$slotdir" 2>/dev/null && find -L . -type f -printf '%P\n' 2>/dev/null | sed 's|^\./||' | LC_ALL=C sort)"
        local missing extra
        # [2026-09-27 task-v091 C-5-locale] comm 输入已 LC_ALL=C sort, comm 本身未 pin → zh_CN.UTF-8 下 L2 清单内差异假 IDENTICAL/L1 乱序; 逐处包 LC_ALL=C
        missing="$(LC_ALL=C comm -23 <(_re_lines "$src_list") <(_re_lines "$slot_list") | head -n 5)"
        extra="$(LC_ALL=C comm -13 <(_re_lines "$src_list") <(_re_lines "$slot_list") | head -n 5)"
        if [ -n "$missing" ] || [ -n "$extra" ]; then
            echo "[DEPLOY] DRIFT-L1: $slotdir (文件集合差: 缺/多如下)"
            [ -n "$missing" ] && echo "  缺失: $missing"
            [ -n "$extra" ] && echo "  多余: $extra"
            return 1
        fi
        # L2: 内容定向 diff。git 程序化清单 = 本次合并 MB..BRANCH 变更的 skill 文件(剥 skill 根前缀, 禁手填)
        local manifest common inman outman targets T
        manifest="$(git -C "$MAIN_REPO" diff --name-only "$MB" "$BRANCH" -- skills/task-planner 2>/dev/null | sed 's|^skills/task-planner/||' | sed '/^$/d' | LC_ALL=C sort)"
        common="$(LC_ALL=C comm -12 <(_re_lines "$src_list") <(_re_lines "$slot_list"))"
        if [ -n "$manifest" ]; then
            inman="$(LC_ALL=C comm -12 <(_re_lines "$manifest") <(_re_lines "$common"))"
            # 抽检: 清单外同名文件(交集-清单), 取前 3 保可复现; 不足 3 则全取
            outman="$(LC_ALL=C comm -23 <(_re_lines "$common") <(_re_lines "$manifest") | head -n 3)"
            # 定向目标 = 清单内∩存在(删除文件不入 targets, 防假 DRIFT) + 清单外抽检; 均 ⊆ common(cmp 两侧必存在)
            targets="$(printf '%s\n%s' "$inman" "$outman" | sed '/^$/d' | LC_ALL=C sort -u)"
        else
            # 保守回退: 清单为空/不可用 → 全交集内容对比(与旧全树 diff -rq 语义等价, 非静默降级)
            targets="$common"
        fi
        while IFS= read -r T; do
            [ -n "$T" ] || continue
            if ! cmp -s "$DEPLOY_SRC/$T" "$slotdir/$T" 2>/dev/null; then
                echo "[DEPLOY] DRIFT-L2: $slotdir (内容差异: $T)"
                return 1
            fi
        done <<< "$targets"
        return 0
    }
    # [2026-12-09 skill-layout] 原 task-v105 池成员顶层软链挂载已移除: 11 个 review skill
    # 平铺为 skills/<name>/, 由 install-companion.sh 的通用 skills/*/ 分发直接部署到顶层,
    # 不再需要回指二级目录的相对软链。
    IFS=':' read -r -a slots <<< "$SLOTS"
    if [ "$DO_LEGACY" -eq 1 ]; then
        # [--legacy task-v159] 旧直写路径: 保留为 fallback, 但强制遵守 2026-11-26 事故修复约束。
        # Why: F5 之前唯一实现; 新路径默认启用, --legacy 仅用于对照/应急(失败语义 exit 6 不变)。
        # [2026-11-26 事故修复] legacy 路径同样: (a) stage/backup 落 DEPLOY_CACHE_ROOT, 不落扫描根/仓内;
        # (b) 恢复失败必须报错并保持备份, 不得吞错后删除; (c) post-verify 前做身份断言。
        for slot in "${slots[@]}"; do
            [ -n "$slot" ] || continue
            if ! validate_slot "$slot"; then
                DRIFT=1
                continue
            fi
            # [2026-09-17 task-v077] fail-closed: 源缺失时整位跳过(不 cp/diff/mv, slot 原样保留)。
            # 检查置于 validate_slot 之后 — REJECTED 危险 slot 仍走既有拒绝路径(诊断语义不变);
            # 此处不再置 DRIFT(上方 DRIFT 初始化已置 1 → exit 6), 防重复标志语义漂移。
            if [ ! -d "$DEPLOY_SRC" ]; then
                echo "[DEPLOY] DRIFT: $slot (部署源缺失, 跳过部署)"
                continue
            fi
            slotdir="${slot%/}"                      # 末尾 / 归一(绝对路径, 已无空白)
            slotnorm="$(norm_path "$slotdir")"
            slotkey="$(slot_cache_key "$slotnorm")"
            # [2026-11-26 事故修复] stage/backup 落 cache 根, 绝不落扫描根。
            tmpdir="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.legacy-stage.${slotkey}.$$"
            slotbak="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.legacy-backup.${slotkey}.$$"
            rm -rf "$tmpdir" "$slotbak" 2>/dev/null || true
            # 注册到 trap 数组, 保证异常中断时可恢复
            SLOTDIRS+=("$slotdir")
            STAGEDIRS+=("$tmpdir")
            SLOTBACKUPS+=("$slotbak")
            SLOTNORMS+=("$slotnorm")
            if ! cp -rL "$DEPLOY_SRC" "$tmpdir" 2>/dev/null; then
                rm -rf "$tmpdir" 2>/dev/null || true
                STAGEDIRS[${#STAGEDIRS[@]}-1]=""
                SLOTBACKUPS[${#SLOTBACKUPS[@]}-1]=""
                echo "[DEPLOY] DRIFT: $slotdir (cp 失败 — 槽位不可写或路径不存在; 原 slot 保留未动)"
                DRIFT=1
                continue
            fi
            if ! mv "$slotdir" "$slotbak" 2>/dev/null; then
                rm -rf "$tmpdir" 2>/dev/null || true
                STAGEDIRS[${#STAGEDIRS[@]}-1]=""
                SLOTBACKUPS[${#SLOTBACKUPS[@]}-1]=""
                echo "[DEPLOY] DRIFT: $slotdir (slot→backup 换位失败 — 原 slot 保留未动)"
                DRIFT=1
                continue
            fi
            if ! mv "$tmpdir" "$slotdir" 2>/dev/null; then
                # [2026-11-26 事故修复+用户裁决复核] 恢复失败必须报错并保持备份, 不得吞错后删除。
                # 2026-11-26 用户裁决: "回位+备份保留""不希望得到任何伤害" — backup→slot 成功后必须在 cache 根
                # 保留该 backup 的物理副本(cp -a slotdir backupdir); cp 失败仅 stderr WARN, 绝不静默删 backup。
                if ! mv "$slotbak" "$slotdir" 2>/dev/null; then
                    echo "[DEPLOY] DRIFT: $slotdir (tmp→slot 换位失败, 且恢复 backup→slot 失败 — backup 保留供人工核对: $slotbak)" >&2
                    STAGEDIRS[${#STAGEDIRS[@]}-1]=""
                    # backup 保留, 不清 SLOTBACKUPS
                    DRIFT=1
                    continue
                fi
                if ! cp -a "$slotdir" "$slotbak" 2>/dev/null; then
                    echo "[DEPLOY] WARN: legacy 回位后备份副本重建失败 — backup 路径保留但可能不完整: $slotbak" >&2
                fi
                STAGEDIRS[${#STAGEDIRS[@]}-1]=""
                echo "[DEPLOY] DRIFT: $slotdir (tmp→slot 换位失败 — 原 slot 已恢复原位, backup 已保留: $slotbak)"
                DRIFT=1
                continue
            fi
            # 部署成功: 清理 backup, 清空数组登记(stage 已 mv 成 slot)
            if [ -e "$slotbak" ]; then
                if ! rm -rf "$slotbak" 2>/dev/null; then
                    echo "[DEPLOY] DRIFT: $slotdir (backup 清理失败 — 保留供人工核对: $slotbak)" >&2
                    STAGEDIRS[${#STAGEDIRS[@]}-1]=""
                    DRIFT=1
                    continue
                fi
            fi
            SLOTBACKUPS[${#SLOTBACKUPS[@]}-1]=""
            STAGEDIRS[${#STAGEDIRS[@]}-1]=""
            # [2026-11-26 事故修复] post-verify 前身份断言: 防同源复制恒真/路径漂移假绿。
            if ! assert_slot_identity_for_verify "$slotdir" "$slotnorm"; then
                echo "[DEPLOY] DRIFT: $slotdir (身份断言失败 — IDENTITY-MISMATCH)" >&2
                DRIFT=1
                continue
            fi
            # [2026-09-17 task-v077] 对账基准 = DEPLOY_SRC(主仓 skills/task-planner), 非脚本运行处
            # [2026-09-27 task-v091 C-5] 全树 diff -rq → 两级对账(L1 集合差 + L2 定向 diff, 明细行 DRIFT-L1/DRIFT-L2
            # 先行打印; 判定行与 exit 码语义不变: 两级全过 = IDENTICAL)
            if deploy_reconcile "$slotdir"; then
                echo "[DEPLOY] IDENTICAL: $slotdir (基准=主仓 skills/task-planner)"
            else
                DRIFT=1
            fi
        done
    else
        # [task-v159 F5] staging 原子化三段(替代旧直写路径; 默认启用)
        # Why(D4 事故根因=2026-10-10 04:45-04:49 claude 写入后 zcode 删除致技能全局停摆):
        #   旧路径 rm slot 后直写新内容, 写入中断=slot 缺席=全部会话技能停摆。新路径把"内容就位"
        #   与"指针切换"分离: staging 全部先行(任 slot stage 失败=整体 exit 1 不进入 swap);
        #   swap: 旧 slot mv→cache backup(旧技能立即退出扫描根) → stage mv→slot → post-verify PASS → 删 backup。
        # [2026-11-26 事故修复] stage/backup 必须落 DEPLOY_CACHE_ROOT, 绝不落扫描根/仓内;
        #   cache 根已在循环前 assert_cache_root_safe fail-closed 校验。
        # ---------- staging: 全部 slot 先行 cp -rL 至 cache 根 <name>.stage.<key>.$$ ----------
        for slot in "${slots[@]}"; do
            [ -n "$slot" ] || continue
            if ! validate_slot "$slot"; then
                DRIFT=1
                continue
            fi
            if [ ! -d "$DEPLOY_SRC" ]; then
                echo "[DEPLOY] DRIFT: $slot (部署源缺失, 跳过部署)"
                continue
            fi
            slotdir="${slot%/}"
            slotnorm="$(norm_path "$slotdir")"
            slotkey="$(slot_cache_key "$slotnorm")"
            stagedir="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.stage.${slotkey}.$$"
            backupdir="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.backup.${slotkey}.$$"
            rm -rf "$stagedir" "$backupdir" 2>/dev/null || true    # 防 PID 复用残留嵌套
            if ! cp -rL "$DEPLOY_SRC" "$stagedir" 2>/dev/null; then
                rm -rf "$stagedir" 2>/dev/null || true
                echo "[DEPLOY] STAGE-FAIL: $slotdir (cp 失败 — 整体退出, 不进入 swap)"
                # 清理本批已 stage 的残留(防半成品 stage 目录遗留 cache)
                for _sd in ${STAGEDIRS[@]+"${STAGEDIRS[@]}"}; do
                    [ -n "$_sd" ] && rm -rf "$_sd" 2>/dev/null || true
                done
                STAGEDIRS=()
                SLOTBACKUPS=()
                SLOTDIRS=()
                SLOTNORMS=()
                echo "[DEPLOY] DEPLOY_DRIFT: staging 阶段失败" >&2
                print_post_merge_recovery_hint "$MERGE_COMMIT" "$MAIN_REPO" "$WT_PATH" "$BRANCH"
                exit 1
            fi
            SLOTDIRS+=("$slotdir")
            STAGEDIRS+=("$stagedir")
            SLOTBACKUPS+=("$backupdir")
            SLOTNORMS+=("$slotnorm")
            echo "[DEPLOY] STAGED: $slotdir → $stagedir"
        done
        # ---------- swap: 旧 slot mv→cache backup, 再 stage mv→slot ----------
        # [2026-11-26 事故修复] 顺序强制: 先把旧 slot 整体 mv 到 backup(旧技能立即退出扫描根)
        # → 再把 stage mv 到 slot → post-verify PASS → 才删除 backup。
        # 任何一步失败: 把 backup 原样 mv 回 slot, 保留 backup 供人工核对, 不得静默删除;
        # 禁止 `|| true` 吞失败; 禁止无备份的 rm -rf slot。
        SWAP_FAIL=0
        for i in $( [ ${#SLOTDIRS[@]} -gt 0 ] && seq 0 $((${#SLOTDIRS[@]}-1)) ); do
            [ -n "${SLOTDIRS[$i]:-}" ] || continue
            slotdir="${SLOTDIRS[$i]}"
            stagedir="${STAGEDIRS[$i]}"
            backupdir="${SLOTBACKUPS[$i]}"
            # step 1: 旧 slot → backup (旧技能立即退出扫描根)
            if [ -e "$slotdir" ]; then
                if ! mv "$slotdir" "$backupdir" 2>/dev/null; then
                    echo "[DEPLOY] SWAP-FAIL: $slotdir (slot→backup 换位失败 — 原 slot 保留未动, backup=$backupdir)" >&2
                    SWAP_FAIL=1
                    continue
                fi
            else
                # slot 不存在: 记录为空 backup(后续回滚无需恢复旧内容)
                backupdir=""
                SLOTBACKUPS[$i]=""
            fi
            # step 2: stage → slot
            if ! mv "$stagedir" "$slotdir" 2>/dev/null; then
                echo "[DEPLOY] SWAP-FAIL: $slotdir (stage→slot 换位失败 — 尝试恢复 backup)" >&2
                if [ -n "$backupdir" ] && [ -e "$backupdir" ]; then
                    if mv "$backupdir" "$slotdir" 2>/dev/null; then
                        # [2026-11-26 用户裁决] 回位+备份保留: 恢复成功后在 cache 根保留 backup 物理副本。
                        if ! cp -a "$slotdir" "$backupdir" 2>/dev/null; then
                            echo "[DEPLOY] WARN: swap 回位后备份副本重建失败 — backup 路径保留但可能不完整: $backupdir" >&2
                        fi
                        echo "[DEPLOY] SWAP-RECOVERED: $slotdir (已从 backup 恢复原位, backup 已保留: $backupdir)"
                    else
                        echo "[DEPLOY] SWAP-FAIL: $slotdir (恢复 backup→slot 失败 — backup 保留供人工核对: $backupdir)" >&2
                    fi
                fi
                SWAP_FAIL=1
                continue
            fi
            echo "[DEPLOY] SWAPPED: $slotdir (backup=$backupdir)"
        done
        if [ "$SWAP_FAIL" -eq 1 ]; then
            echo "[DEPLOY] DEPLOY_DRIFT: swap 阶段失败(失败位已尝试恢复, backup 保留供人工核对)" >&2
            print_post_merge_recovery_hint "$MERGE_COMMIT" "$MAIN_REPO" "$WT_PATH" "$BRANCH" "${SLOTBACKUPS[*]:-}"
            exit 1
        fi
        # ---------- post-verify: 身份断言 + 存在性 + diff -r 零差异 ----------
        # [2026-11-26 事故修复] 对账前先断言目标 slot 的 basename 与期望技能名一致且规范化路径
        # 精确等于声明值; 身份不符输出 IDENTITY-MISMATCH 并以非 0 退出, 不得因同源复制恒真而假绿。
        # 对账基准明确来自 canonical DEPLOY_SRC 与已校验身份后的 slot, 不拿父目录自身与源比。
        VERIFY_FAIL=0
        for i in $( [ ${#SLOTDIRS[@]} -gt 0 ] && seq 0 $((${#SLOTDIRS[@]}-1)) ); do
            [ -n "${SLOTDIRS[$i]:-}" ] || continue
            slotdir="${SLOTDIRS[$i]}"
            slotnorm="${SLOTNORMS[$i]:-$(norm_path "$slotdir")}"
            backupdir="${SLOTBACKUPS[$i]:-}"
            # 身份断言先于内容对账
            if ! assert_slot_identity_for_verify "$slotdir" "$slotnorm"; then
                echo "[DEPLOY] VERIFY-FAIL: $slotdir (IDENTITY-MISMATCH — 禁止假绿)" >&2
                VERIFY_FAIL=1
                # [2026-11-26 用户裁决] 回位+备份保留, 不希望得到任何伤害:
                # 先将当前 slot 移到 cache quarantine(保留现场), 再 restore backup; restore 失败则把 quarantine 移回 slot。
                if [ -n "$backupdir" ] && [ -e "$backupdir" ]; then
                    _quarantine="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.quarantine.${slotkey:-$(slot_cache_key "$slotnorm")}.$$.$i"
                    rm -rf "$_quarantine" 2>/dev/null || true
                    if [ -e "$slotdir" ]; then
                        if ! mv "$slotdir" "$_quarantine" 2>/dev/null; then
                            echo "[DEPLOY] VERIFY-FAIL: $slotdir (身份不符, quarantine 失败 — slot 保持原位, backup 保留: $backupdir)" >&2
                            continue
                        fi
                    else
                        _quarantine=""
                    fi
                    if mv "$backupdir" "$slotdir" 2>/dev/null; then
                        if ! cp -a "$slotdir" "$backupdir" 2>/dev/null; then
                            echo "[DEPLOY] WARN: verify 回位后备份副本重建失败 — backup 路径保留但可能不完整: $backupdir" >&2
                        fi
                        echo "[DEPLOY] VERIFY-RECOVERED: $slotdir (身份不符, 已从 backup 恢复, backup 已保留: $backupdir)"
                        [ -n "$_quarantine" ] && [ -e "$_quarantine" ] && rm -rf "$_quarantine" 2>/dev/null || true
                    else
                        echo "[DEPLOY] VERIFY-FAIL: $slotdir (身份不符且恢复失败 — 尝试回滚 quarantine, backup 保留: $backupdir)" >&2
                        if [ -n "$_quarantine" ] && [ -e "$_quarantine" ]; then
                            mv "$_quarantine" "$slotdir" 2>/dev/null || echo "[DEPLOY] VERIFY-FAIL: $slotdir (quarantine 回滚也失败 — 人工介入: $_quarantine)" >&2
                        fi
                    fi
                fi
                continue
            fi
            if [ ! -d "$slotdir" ]; then
                echo "[DEPLOY] VERIFY-FAIL: $slotdir (slot 缺失)"
                VERIFY_FAIL=1
                # [2026-11-26 用户裁决] 回位+备份保留: 恢复成功后保留 backup 物理副本。
                if [ -n "$backupdir" ] && [ -e "$backupdir" ]; then
                    if mv "$backupdir" "$slotdir" 2>/dev/null; then
                        if ! cp -a "$slotdir" "$backupdir" 2>/dev/null; then
                            echo "[DEPLOY] WARN: verify slot缺失回位后备份副本重建失败 — backup 路径保留但可能不完整: $backupdir" >&2
                        fi
                        echo "[DEPLOY] VERIFY-RECOVERED: $slotdir (slot 缺失, 已从 backup 恢复, backup 已保留: $backupdir)"
                    else
                        echo "[DEPLOY] VERIFY-FAIL: $slotdir (slot 缺失且恢复失败 — backup 保留: $backupdir)" >&2
                    fi
                fi
                continue
            fi
            # 对账基准: canonical DEPLOY_SRC vs 已校验身份的 slotdir
            if ! diff -r "$slotdir" "$DEPLOY_SRC" >/dev/null 2>&1; then
                echo "[DEPLOY] VERIFY-FAIL: $slotdir (diff -r 差异详情, 基准=$DEPLOY_SRC):"
                diff -r "$slotdir" "$DEPLOY_SRC" 2>&1 | head -n 10
                VERIFY_FAIL=1
                # [2026-11-26 用户裁决] 回位+备份保留, 不希望得到任何伤害:
                # 先将当前 slot 移到 cache quarantine, 再 restore backup; restore 失败则把 quarantine 移回 slot。
                if [ -n "$backupdir" ] && [ -e "$backupdir" ]; then
                    _quarantine="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.quarantine.${slotkey:-$(slot_cache_key "$slotnorm")}.$$.$i"
                    rm -rf "$_quarantine" 2>/dev/null || true
                    if [ -e "$slotdir" ]; then
                        if ! mv "$slotdir" "$_quarantine" 2>/dev/null; then
                            echo "[DEPLOY] VERIFY-FAIL: $slotdir (diff 失败, quarantine 失败 — slot 保持原位, backup 保留: $backupdir)" >&2
                            continue
                        fi
                    else
                        _quarantine=""
                    fi
                    if mv "$backupdir" "$slotdir" 2>/dev/null; then
                        if ! cp -a "$slotdir" "$backupdir" 2>/dev/null; then
                            echo "[DEPLOY] WARN: verify 回位后备份副本重建失败 — backup 路径保留但可能不完整: $backupdir" >&2
                        fi
                        echo "[DEPLOY] VERIFY-RECOVERED: $slotdir (diff 失败, 已从 backup 恢复, backup 已保留: $backupdir)"
                        [ -n "$_quarantine" ] && [ -e "$_quarantine" ] && rm -rf "$_quarantine" 2>/dev/null || true
                    else
                        echo "[DEPLOY] VERIFY-FAIL: $slotdir (diff 失败且恢复失败 — 尝试回滚 quarantine, backup 保留: $backupdir)" >&2
                        if [ -n "$_quarantine" ] && [ -e "$_quarantine" ]; then
                            mv "$_quarantine" "$slotdir" 2>/dev/null || echo "[DEPLOY] VERIFY-FAIL: $slotdir (quarantine 回滚也失败 — 人工介入: $_quarantine)" >&2
                        fi
                    fi
                fi
            fi
        done
        if [ "$VERIFY_FAIL" -eq 1 ]; then
            echo "[DEPLOY] DEPLOY_DRIFT: post-verify 阶段失败(身份/存在性/diff 零差异未过, backup 已尽量保留)" >&2
            print_post_merge_recovery_hint "$MERGE_COMMIT" "$MAIN_REPO" "$WT_PATH" "$BRANCH" "${SLOTBACKUPS[*]:-}"
            exit 1
        fi
        # [2026-11-26 事故修复] post-verify PASS 后才删除 backup; 删除失败报错但不伪造成功后回滚已验证 slot。
        for i in $( [ ${#SLOTDIRS[@]} -gt 0 ] && seq 0 $((${#SLOTDIRS[@]}-1)) ); do
            backupdir="${SLOTBACKUPS[$i]:-}"
            [ -n "$backupdir" ] || continue
            if [ -e "$backupdir" ]; then
                if ! rm -rf "$backupdir" 2>/dev/null; then
                    echo "[DEPLOY] VERIFY-WARN: backup 删除失败(已验证 slot 保持不动, 请人工清理): $backupdir" >&2
                fi
            fi
            SLOTBACKUPS[$i]=""
        done
        # [2026-11-29 task-deploy-hooks-symlink-fix-20261129] frontmatter-hook 平台补生成 per-tool SKILL.md
        # What: F5 全量拷贝会把 canonical 的无 hooks 版 SKILL.md 带进 opencode/cursor/continue，导致
        #       verify.sh「SKILL.md missing hooks: block in full-copy deploy」长期 FAIL。此处按槽位路径识别平台，
        #       调用 lib/regen-frontmatter-stub.sh（内部复用 install-stub.generate_stub_skill_md 单一事实源）重写。
        # Why: 部署链（--deploy）与 install.sh 的 per-tool stub 生成必须同一口径；否则每次 deploy 都把旧缺陷带回。
        # 边界: 仅在识别到三位之一时动作；失败不改 exit 码（增强段），但打 WARN，由 verify.sh 兜底判 FAIL。
        for i in $( [ ${#SLOTDIRS[@]} -gt 0 ] && seq 0 $((${#SLOTDIRS[@]}-1)) ); do
            _fstub_slot="${SLOTDIRS[$i]:-}"
            [ -n "$_fstub_slot" ] || continue
            case "$_fstub_slot" in
                */.config/opencode/skills/task-planner) _fstub_tool=opencode ;;
                */.cursor/skills/task-planner)         _fstub_tool=cursor ;;
                */.continue/skills/task-planner)       _fstub_tool=continue ;;
                *) continue ;;
            esac
            if ! TASK_PLANNER_ROOT="$SKILL_ROOT" bash "$SKILL_ROOT/lib/regen-frontmatter-stub.sh" "$_fstub_tool" "$_fstub_slot"; then
                echo "[DEPLOY] WARN: per-tool SKILL.md 重生成失败($_fstub_tool: $_fstub_slot)，verify 将报 hooks 缺失" >&2
            fi
        done
        # [2026-10-10 CR修复 MINOR-6] OK 文案条件化: 仅当无 DRIFT/SWAP_FAIL/VERIFY_FAIL 且 slot 非空时才打印
        # Why: 原实现无条件打印 OK 文案, DRIFT=1(reconcile 失败但 post-verify 过)时先打印 OK 再 exit 6,
        #   成功文案误导(用户看到 OK 以为部署成功)。SWAP_FAIL/VERIFY_FAIL 虽已 exit 1 不到此,
        #   但条件包含它们作防御性断言(防未来控制流变更致 OK 文案在失败路径打印)。
        if [ "$DRIFT" -eq 0 ] && [ "${SWAP_FAIL:-0}" -eq 0 ] && [ "$VERIFY_FAIL" -eq 0 ] && [ "${#SLOTDIRS[@]}" -gt 0 ]; then
            echo "[DEPLOY] OK: 全部部署位 post-verify 零差异(基准=主仓 skills/task-planner)"
        fi
    fi
    if [ "$DRIFT" -eq 1 ]; then
        echo "[DEPLOY] DEPLOY_DRIFT: 至少一位部署位 DRIFT/REJECTED(详见上)" >&2
        print_post_merge_recovery_hint "$MERGE_COMMIT" "$MAIN_REPO" "$WT_PATH" "$BRANCH"
        exit 6
    fi
    echo "[DEPLOY] OK: 全部部署位 IDENTICAL(基准=主仓 skills/task-planner)"
    # [2026-11-25 task-deploy-all-skills] F6 全量 skill 同步。What: task-planner 逐位对账通过后调用 canonical 仓的
    #   lib/install-companion.sh(与 install.sh Phase 5.6 同源), 把 $MAIN_REPO/skills 下其余全部 skill 同步到
    #   detect-tools.sh 探测到的所有工具根; TASK_PLANNER_ROOT 显式指向 canonical(install-companion.sh:45-50 校验),
    #   防从部署位运行时把部署副本误当安装源。Why: 原 --deploy 只发 task-planner 一个 skill, 其余 20 个完全不同步。
    #   守卫: TASK_PLANNER_DEPLOY_SLOTS 已注入(selftest 用临时 slot, companion 会写真实工具根)或
    #   TASK_PLANNER_DEPLOY_ALL=0 时跳过本段; 失败 stderr 报 DEPLOY_DRIFT 并 exit 6(与既有部署失败语义一致)。
    if [ -z "${TASK_PLANNER_DEPLOY_SLOTS:-}" ] && [ "${TASK_PLANNER_DEPLOY_ALL:-1}" != "0" ]; then
        if ! TASK_PLANNER_ROOT="$MAIN_REPO/skills/task-planner" \
             bash "$MAIN_REPO/skills/task-planner/lib/install-companion.sh"; then
            echo "[DEPLOY-ALL] DEPLOY_DRIFT: 全量 skill 同步失败(canonical=$MAIN_REPO/skills)" >&2
            print_post_merge_recovery_hint "$MERGE_COMMIT" "$MAIN_REPO" "$WT_PATH" "$BRANCH"
            exit 6
        fi
        echo "[DEPLOY-ALL] OK: all skills synced"
    fi
fi

# ---------- 清理: 默认主动执行(2026-11-27 缺陷②根治) ----------
# merge 成功(V6 MERGED)或 ALREADY_MERGED 才进入本段; 冲突/未 merge 成功已 exit, 绝不清理。
# --no-cleanup: 显式保留现场并 WARN; 默认: worktree remove + branch -d, 任一步失败 exit 1, 禁止 || true。
if [ -n "$CLEANUP_LINE" ]; then
    if [ "$DO_CLEANUP" -ne 1 ]; then
        echo "[CLEANUP-SKIP] WARN: 保留 worktree=$WT_PATH branch=$BRANCH merge_commit=${MERGE_COMMIT:-unknown} (--no-cleanup 显式传入)"
    else
        cleanup_err=""
        if ! cleanup_err="$(git -C "$MAIN_REPO" worktree remove "$WT_PATH" 2>&1)"; then
            echo "[CLEANUP-FAIL] worktree remove 失败: $WT_PATH" >&2
            printf '%s\n' "$cleanup_err" >&2
            echo "[CLEANUP-FAIL] merge_commit=${MERGE_COMMIT:-unknown} branch=$BRANCH — worktree/分支保留供人工核对" >&2
            exit 1
        fi
        if ! cleanup_err="$(git -C "$MAIN_REPO" branch -d "$BRANCH" 2>&1)"; then
            echo "[CLEANUP-FAIL] branch -d 失败: $BRANCH (worktree 已移除: $WT_PATH)" >&2
            printf '%s\n' "$cleanup_err" >&2
            echo "[CLEANUP-FAIL] merge_commit=${MERGE_COMMIT:-unknown} — 分支保留供人工核对" >&2
            exit 1
        fi
        echo "[CLEANUP-DONE] worktree_removed=$WT_PATH branch_deleted=$BRANCH merge_commit=${MERGE_COMMIT:-unknown}"
    fi
fi

# 成功: MERGED 或 ALREADY_MERGED, 且 --deploy 全位 IDENTICAL(对账基准=主仓 skills/task-planner, task-v077)
exit 0
