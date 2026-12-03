# 派发材料包 16：P5 回归修复两件（render 回写容错 + 纪元顺延 124→125）

## 背景
干净回归对照 master 基线 FAIL=4 出现 2 个新 FAIL，定性见 findings RES-RENDER-REG。
仓库根（worktree）：/mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203

## ① planctl.py cmd_render 回写容错
文件: skills/task-planner/scripts/planctl.py（cmd_render 内）
old（逐字，共 5 行）:
    _fresh_next = derive_next_step(doc, plan)
    if _fresh_next != str(doc.get("next_step") or ""):
        doc["next_step"] = _fresh_next
        commit_state(plan, doc, backup=False, touch=False)
        atomic_write(plan / "task_plan.md", _render_task_plan(doc, tid, stamp, meta, top_tags, idx))
new（逐字，保留上方既有三行注释不动）:
    _fresh_next = derive_next_step(doc, plan)
    if _fresh_next != str(doc.get("next_step") or ""):
        doc["next_step"] = _fresh_next
        atomic_write(plan / "task_plan.md", _render_task_plan(doc, tid, stamp, meta, top_tags, idx))
        try:
            commit_state(plan, doc, backup=False, touch=False)
        except PlanctlError as _e:
            print(f"[render] WARN next_step 回写跳过（写前校验未过）: {_e}", file=sys.stderr)
（回写前先把 task_plan.md 重写为新头视图——"视图先行"；commit_state 抛 PlanctlError 时跳过回写仅 WARN，rc 仍 0。计划目录 task_plan.md 顶部若已有 `▶ 现在做` 头说明新逻辑生效。）

## ② 纪元顺延 124→125（字面同步；每处改动行尾加 # [2026-12-03 task-stop-causes-20261203] 纪元随 Rule 125 顺延——仅常量/断言行加，注释行整行更新即可）
A. plan-constants.sh:17: `PLAN_EPOCH_MAX=124` → `PLAN_EPOCH_MAX=125`
B. SKILL.md 纪元字面 3 处: 行58 `纪元锚 1-124 宽容` → `纪元锚 1-125 宽容`；行59 `Rules 1-124 全集索引` → `Rules 1-125 全集索引` 且行内 `其余 98 条` → `其余 99 条`；行91 `Rules 1-124 全集索引` → `Rules 1-125 全集索引`
C. references/critical-rules.md:1: `（Rules 1-124）` → `（Rules 1-125）`
D. selftest-rule-121-karpathy.sh:
   - 行13/14/15 注释: `PLAN_EPOCH_MAX=124（纪元随 Rule 124 顺延）`→`...125（纪元随 Rule 125 顺延）`、`1-124`→`1-125`、`PLAN_EPOCH_MAX（124）`→`（125）`
   - 行192: `'^PLAN_EPOCH_MAX=124$'` → `'^PLAN_EPOCH_MAX=125$'`
   - 行193: 消息 `PLAN_EPOCH_MAX=124` → `PLAN_EPOCH_MAX=125`
   - 行195: `非 124` → `非 125`
   - 行200: `grep -oE '1-124'` → `grep -oE '1-125'`
   - 行202/204 消息: `1-124` → `1-125`
   - 行215: `${PLAN_EPOCH_MAX:-124}` → `${PLAN_EPOCH_MAX:-125}`
E. selftest-enumerate-first.sh（EN-06, 行92-98）: 行92/94/96/98 的 `1-124` → `1-125`（注释与 grep 与消息）；行93 历史注释保留不动，在其正上方插入一行:
`# [2026-12-03 task-stop-causes-20261203] 纪元随 Rule 125 顺延为 1-125`
F. selftest-lean-refine.sh: 行14 注释 `PLAN_EPOCH_MAX=124` → `=125`；行49 chk 内 `'^PLAN_EPOCH_MAX=124$'` → `'^PLAN_EPOCH_MAX=125$'`，label 串 `PLAN_EPOCH_MAX=124 且无 1-123 残留` → `PLAN_EPOCH_MAX=125 且无 1-123 残留`

## 验收（全过才算 done）
1. bash -n 5 个 .sh 改动文件 rc=0；python3 -m py_compile planctl.py rc=0
2. 单跑四件 rc=0：selftest-rule-121-karpathy.sh（17/17）、selftest-lean-refine.sh、selftest-enumerate-first.sh、selftest-todo-plan-integration.sh（PASS=48）
3. render 容错负例实弹：mktemp -d 建 fixture，写入下面 JSON 为 plan-state.json，跑 render：
   rc=0、stderr 含 `[render] WARN next_step 回写跳过`、plan-state.json 内容与写入前逐字节一致（cmp）、task_plan.md 存在非空
4. render 正例：init 一个 standard 夹具跑 render rc=0 且 task_plan.md 前 14 行含 `▶ 现在做`（回写路径正常）
{"schema_version": 2, "task_id": "p1-render", "plan_tier": "l0-lite", "execution_lane": "L0", "template_type": "l0-lite", "template_ref": "templates/variant/l0-lite-type.md", "requirements": [{"id":"R1","type":"must","text":"测试","vc":["VC1"]}], "goals": [{"id":"G1","text":"目标","evidence":"","tags":[]}], "phases": [{"id":"P1","status":"pending","s_units":[],"v_checks":["VC1"],"name":"阶段1","started":"","tags":[]}], "vcs": [{"id":"VC1","criterion":"ok","command":"echo ok","evidence":"e","status":"pending"}], "decisions":[],"actions":[],"errors":[],"findings":[],"test_results":[], "acceptance":{"status":"awaiting"},"isolation":{},"template_checks":[], "output_examples":[{"id":"EX1","example":"ok","notes":"test fixture"}]}
（JSON 单行，写入 $FIX/plan-state.json 后跑 render；此夹具=T2b 同款最小 v2 文档）
5. git status 无 .tmp/.swp/~ 残留；禁碰 plans/task-stop-causes-20261203/；禁 git add/commit/checkout/reset；禁跑全量 run-selftests（如需 runner 验证用 --only，BRE 交替用 \|，带独立 mktemp 缓存）
