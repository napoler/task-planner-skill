# S6 检查点 — 五处挂点接线（L0 / B1 / B2+B3 / 审计 / 模板）

- task: task-research-budget-gate-20261205 / S6（把已就位的门脚本接到既有执行链）
- 时间: 2026-12-05
- 状态: done（五处精准插入，无既有代码重构）
- worktree: `/home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205`（分支 `wt/task-research-budget-gate-20261205`）
- 交付: 5 文件，+83/-4；未动计划三文件，未动门脚本本体（check-research-budget.sh / audit-context-bloat.sh）

## What / 五处挂点明细

1. `skills/task-planner/scripts/zcode-pretooluse.sh` L62-71（L0 事中门）
   在 jq 单次字段解析 + `sid_scope` 规整之后、「无哨兵+无活跃计划快路径」之前插 `case "$tool" in Grep|Glob|WebSearch|WebFetch|Read)`：stdin 透传 hook JSON 给 `check-research-budget.sh pretool`（`TASK_PLANNER_SID="$sid_scope"`），rc=2 → `exit 2`；warn/off rc=0 放行。无计划时门脚本内部回退 /tmp 计数，故门不依赖计划存在。
2. `skills/task-planner/scripts/attest-plan.sh`（B1 计划侧门）
   - L17 新增 Usage 行；`-h|--help` 的 `sed -n '2,17p'` 同步为 `'2,18p'`（保证新行可见）。
   - L47-49 定义 `skip_research_budget=""`；L63 argparse 分支 `--skip-research-budget) skip_research_budget=1 ;;`。
   - L244-247 缓存键第 13 分量追加 `"${skip_research_budget:-}"`（printf 格式同步加一个 `%s`，实测格式计数=13）；L266 缓存命中 WARN 重放行与门链逐字一致。
   - L1007-1024 紧接 research-footing 段之后插 B1 段：存在才调 `bash "$SCRIPT_DIR/check-research-budget.sh" plan "$plan_file"`；rc=1 打印门输出 + `[attest] ERROR: [research-budget-gate] B1 ...` → exit 1；rc=2/其他非 0 同样拒锁（防坏输入旁路）；脚本缺失或显式 skip → WARN fail-open。
3. `skills/task-planner/scripts/check-complete.sh` L159-195（B2/B3 收尾 + 事后审计）
   - 段A RESEARCH-BUDGET RECEIPT GATE：有 `.research-budget-side/` 或 `analysis-delegation.json` 才跑 `receipt "$PLAN_DIR_GUESS"`；rc=1 → `[research-budget] FAIL` + exit 1；rc=0/SKIPPED 继续；脚本缺失/无产物 SKIPPED fail-open。
   - 段B CTX-AUDIT WARN：读 `.session-owner` 得 sid（缺/空 → `[ctx-audit] SKIPPED` 一行），跑同目录 `audit-context-bloat.sh "$sid"`，恒 warn 不改退出码。
4. `skills/task-planner/config/hooks.zcode.json` L2 + L26
   PreToolUse matcher 追加 `|Read|Grep|Glob|WebSearch|WebFetch`（仅改该字符串）；`$comment` 末尾追加 2026-12-05 变更说明（task-research-budget-gate-20261205）。
5. `skills/task-planner/templates/task_plan.md` L359-360
   Phases 说明块之后加 2 行 HTML 注释示例（可选行、不进必填面）；`- **Research budget:**` 位于注释行中部而非行首，避免误触 B1 的 `^[[:space:]]*-[[:space:]]+\*\*Research budget:\*\*` 豁免正则。

## 自测证据

```
前置: bash -n check-research-budget.sh / audit-context-bloat.sh          → rc=0 / rc=0
语法: bash -n zcode-pretooluse.sh / attest-plan.sh / check-complete.sh    → rc=0 / rc=0 / rc=0
配置: jq -e . skills/task-planner/config/hooks.zcode.json                 → rc=0
挂点: grep check-research-budget / --skip-research-budget /
      RECEIPT GATE+ctx-audit / matcher WebFetch                            → 全部命中
L0 功能: 同一 sid 连续 4 次 Grep (enforce)                                 → rc=0,0,0,2；第4次 stderr 含「超预算」
L0 off: 第 5 次 TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=off                   → rc=0（状态 scan=4 正常写入）
B1 契约: attest-plan.sh --help                                            → 输出含 --skip-research-budget
        cksum printf %s 计数                                              → 13（与 13 个实参一致）
B2/B3 契约: receipt 违例(scan=9 无豁免) / 加 .exempt                       → rc=1 / rc=0
审计契约: audit-context-bloat.sh sess-no-such-s6                          → [ctx-audit] SKIPPED ... rc=0
git diff --stat（五文件）: 5 files changed, 83 insertions(+), 4 deletions(-)
```

## 遗留风险 / 未覆盖

- B1 段、check-complete 两段只做了语法 + 契约直测，未跑完整 `attest-plan.sh` / `check-complete.sh` 门链（门链前置依赖较多，超本次 S6 范围）；建议集成阶段跑一次真实计划的全链 attest。
- L0 门对 Read 的 10 次阈值未做 11 次回放（本次只回放 scan 路径）；门脚本本体逻辑属 S4，不在 S6 修改范围。
- hooks matcher 变更需部署/注册后才对线上会话生效；本次仅改仓库源码（canonical），未触碰部署位。
