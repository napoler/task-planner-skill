# 收尾同步清理协议（sync-cleanup）

> What：把「方案切换后的旧口径残留」与「任务垃圾」变成可机器复验的收尾动作；Why：用户 2026-12-04 指出方案已切到新管线，旧文档口径仍被 Agent 选用，且以往「对齐」未生效——口头同步不算完成，必须留可审查的证据行。
> 适用：task-planner 主技能与全部卫星技能；判定阈值/关键词由计划侧声明（changes 段 + env），机制零写死。

## ① 执行期触发（主处置点）

1. 方案切换决策一落盘，当轮用 `planctl.py add changes` 登记一条 `type=switch`：
   - `object` = 旧方案关键词（供门① `grep -F` 使用；关键词由项目侧声明，机制不内置词表）；
   - `basis` = 新方案指针（路径/锚）；
   - `quote` = 用户切换原话或理由（逐字，禁意译）；
   - `action` = 处置登记（见 ③）。
2. 登记当轮立刻跑门①；残留非零即当场处置（更新为新口径，或按 ⑥ 判废），并回填 `action`。
3. 收尾期再跑一次门①作兜底复验——执行期已处置的条目应只输出「已处置登记命中」，不得重新判 FAIL。

```bash
python3 <task-planner>/scripts/planctl.py add changes --plan-dir <plan-dir> \
  --id CHG-1 --object '<旧方案关键词>' --type switch \
  --basis '<新方案指针>' --quote '<用户切换原话>' --action 'resolved:<证据行>'
bash <skill>/scripts/check-sync-cleanup.sh --plan-dir <plan-dir>
```

`<skill>` = 本技能目录（仓库 `skills/sync-cleanup/`；部署位 `~/.zcode/skills/sync-cleanup/`），`<task-planner>` = task-planner 技能目录；按此拼绝对路径，禁按 cwd 相对调用。

## ② 收尾期（check-complete 门链必经）

`check-complete.sh` 的 `cc-main-gates.sh` 段在 TEMP-HYGIENE GATE 后接 SYNC-CLEANUP GATE：
- 标准档 `SYNC_CLEANUP_ENFORCE=enforce`（门① FAIL 阻断终验）；
- mini / L0-lite 轻量档由门链传 `warn`（照跑不阻断，仍需证据行）；
- `off` = 显式豁免，跳过；脚本缺失 = fail-open SKIP 并留 `[sync-cleanup] SKIP script-missing (fail-open)`。
- 门②（盘点）默认 dry-run，由收尾步骤/用户显式 `--execute` 才处置；不得由 hook 自动 `--execute`。

## ③ changes 段字段映射（复用既有七字段，零 schema 变更）

| 字段 | 含义 | 示例 |
|---|---|---|
| `id` | 声明编号 | `CHG-1` |
| `object` | 旧方案关键词（门① grep 词） | `旧方案关键词` |
| `type` | 固定 `switch` | `switch` |
| `basis` | 新方案指针 | `skills/task-planner/scripts/planctl.py` |
| `quote` | 切换原话/理由（逐字） | `方案切换：文档管线→结构化数据管线` |
| `action` | 处置登记，格式 `resolved:<证据行>` 或 `keep:<路径清单>`；多条处置用 `;` 分隔 | `resolved:[sync-cleanup] 2026-12-04 残留已更新;keep:docs/guide.md:12` |

判据：门① 解析 `changes[]` 中 `type`=`switch` 的条目；`action` 含 `resolved:` 或 `keep:` 即视为已登记处置——命中也只输出「已处置登记命中」并列文件:行，不再 FAIL；未登记而命中即 FAIL 并给 `[next]` 行。`keep:` 后须列命中路径（可带 `:行号`），供复核「为何保留」。**无 switch 条目的两类结果见 ④ 输出条**：已声明（有 `changes` 键或 progress SKIP）= PASS（无声明）；未登记（无键无 SKIP）= FAIL(cause=no-declaration)。

## ④ 门① 扫描面与豁免

- 扫描面 = Agent 可读面：`skills/*/SKILL.md`、`skills/*/references/**`、`skills/*/templates/**`、根目录 `README*` / `AGENTS.md` / `CONTRIBUTING*` / `CLAUDE.md`、`docs/**`。
- 扫描根 = `--plan-dir` 所属 git 仓根（非 git 时回退计划目录的上两级）；相对路径以仓根为基准输出。
- 豁免（不进扫描）：`trash/`、`tmp/`、`plans/`（含本任务设计稿/日志）、`examples/`（fixture 自身）、`.git/`、`node_modules/`。
- 输出：`[sync-cleanup] FAIL (count=N)` + `  - <路径>:<行号> 命中…` + `[next] …`；**已声明无切换**（plan-state.json 存在 `changes` 键〔含空数组〕，或 progress 已写 `[sync-cleanup] SKIP:<理由>`）= `[sync-cleanup] PASS（无声明）`；**未登记**（既无 `changes` 键、progress 也无 SKIP 行）= `FAIL (cause=no-declaration)`——门①无声明可判，禁以 `PASS（无声明）` 表示"无残留"（假绿空转）；全处置 = `PASS` 并保留命中行。
- 双态口径（现行）：`changes` 键由 `planctl.py add changes` 写入——**键不存在 = 从未登记**；`changes: []` = 已登记过且当前无 switch 条目。二者输出不同，防"没跑登记就拿 PASS"。
- 退出码：0=PASS/SKIP/warn 降级；1=FAIL(enforce)；2=环境错误（读取失败）；3=用法错误。

## ⑤ 门② 盘点类目与判据（项目侧可声明覆盖，机制零写死）

| 类目（`category`） | 判据 | 动作 |
|---|---|---|
| `tmp_task_artifact` | 仓根 `tmp/` 内 mtime > `SWEEP_MAX_AGE_DAYS`（默认 7）的普通文件 | 清单；`--execute` 时 `rm`（gitignore 丢弃区） |
| `managed_temp_suffix` | 复用 `check-temp-hygiene.sh` 污染面：git 已跟踪/staged 且 basename 命中 `*.tmp`/`*.tmp.*`/`*~`/`*.swp`/`*.swo`/`.DS_Store`/`.#*`/`._*`，仓根 `tmp/` 下豁免 | 判废 `mv trash/`；enforce 档未处置 = exit 1 |
| `session_state_residue` | `plans/.content-drift/*.state`、`plans/.tier_state/*.st`、`.zcode/plans/plan-sess_*.md` 中非活跃 sid（对照 `plans/.plan_required_side/*.plan_required` 与 `.active_plan_side`）或 mtime > 7 天 | 判废 `mv trash/` |
| `worktree_residue`（hints） | `wt/*` 分支 + 孤儿 worktree 目录 | 仅提示，本机制不动 git |
| `trash_audit`（hints） | `trash/` 条目数/体积/最老 mtime | 只报告；清空需用户显式指令 |

报告落 `<plan-dir>/sweep-report.json`（字段：`task_id`/`generated_at`/`mode`/`summary`/`items`/`hints`/`disposition`，完整示例见 `../../../examples/sync-cleanup-demo/review.md`）。

## ⑥ 处置动作与边界

1. 受管路径判废：`mkdir -p trash/` → `mv <path> trash/<basename>`；重名加 `.N` 后缀；原路径必须消失、trash 副本必须存在。
2. `tmp/` 内超龄产物：`--execute` 时 `rm`；非超龄一律保留。
3. 不物理删除任何受管文件；不动 git（分支/目录只提示）；不清空 `trash/`；不修改 `plan-state.json`（处置登记由 `planctl` 写）。
4. dry-run 只写报告，不改任何被盘点文件。

## ⑦ SKIP 与证据登记

- 纯文档/只读任务：progress 写 `[sync-cleanup] SKIP:<理由>`（门②同理 `[sweep] SKIP:<理由>`），禁口头跳过。
- 实际跑门：progress 写 `[sync-cleanup] PASS|FAIL (count=N)` / `[sweep] PASS …`，附 `sweep-report.json` 路径；FAIL 必须附 `[next]` 处置行。

## ⑧ 通用性与互认

换项目成立：关键词、阈值、类目路径全部来自 changes 声明/env/仓根发现，机制不写死任何方案名；与既有 changes 段、收尾清理表、check-complete 门链、Rule 100.6 trash 机制互认；部署位薄壳/全量形态以 `install.sh` + `lib/verify.sh` 对账为准。零新 config 键。
