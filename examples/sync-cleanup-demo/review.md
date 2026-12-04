# 收尾同步清理：产出实物与 C1–C8 审查清单

> 任务：task-posttask-cleanup-20261204 · 采集日：2026-12-04 · worktree：`wt/task-posttask-cleanup-20261204`（基点 834af41c）。
> 本目录是 **Rule 113 可审查实物**：门①/门②的真实输出、`sweep-report.json` 样例、判别性回放证据；生产条款与脚本不在本目录内。
> 夹具运行约定：门①扫描根=`--plan-dir` 所属 git 仓根；因此每次审查先把 `fixture/` 或 `fixture-execute/` 复制到临时目录并 `git init`，使夹具自包含、不污染生产扫描面。

## 1. 实物清单

| 文件 | 作用 |
|---|---|
| `fixture/fixture-plan/plan-state.json` | 门①负控制夹具：`CHG-1 type=switch object="Markdown 方案" action=""`（未登记处置） |
| `fixture/docs/old-guide.md`、`fixture/skills/demo/references/legacy.md` | 两处含关键词的残留，分别验证 `docs/**` 与 `skills/*/references/**` 扫描面 |
| `fixture-execute/fixture-plan/plan-state.json`、`fixture-execute/tmp/old-artifact.tmp` | 门② `--execute` 夹具（tmp 超龄项；复制后 `touch -d '10 days ago'`） |
| `sweep-report.json` | 从 C4 真实 dry-run 拷贝的报告样例（1 item / 1 hint，字段与条款一致） |
| `review.md` | 本文件：审查命令与实测输出 |

## 2. C1–C8 实跑（实测输出均为本次真实采集，节选关键行）

| # | 命令（在 worktree 根执行；`$D` = 临时复制目录） | 预期 | 实测输出（关键行） |
|---|---|---|---|
| C1 | `python3 -m json.tool examples/sync-cleanup-demo/sweep-report.json >/dev/null` | exit 0 合法 JSON | `json_rc=0`；报告 `"summary": {"garbage_total": 1, "movable": 1, "hint_only": 1}`、`"mode": "dry-run"` |
| C2 | `cp -r .../fixture $D/c2 && git init -q $D/c2 && bash skills/sync-cleanup/scripts/check-sync-cleanup.sh --plan-dir $D/c2/fixture-plan` | FAIL 且列命中行（负控制） | rc=1；`[sync-cleanup] FAIL (count=2)`；`skills/demo/references/legacy.md:3`、`docs/old-guide.md:3` 均命中；`[next] …` 行在位 |
| C3 | C2 复制品内把 `action` 改为 `resolved:[sync-cleanup] 2026-12-04 fixture 残留已处置`，重跑同门 | PASS | rc=0；两条 `[sync-cleanup]   - 已处置登记命中: …`；`[sync-cleanup] PASS（已处置登记命中=2）` |
| C4 | `cp -r .../fixture-execute $D/c4 && git init -q $D/c4 && touch -d '10 days ago' $D/c4/tmp/old-artifact.tmp && bash skills/sync-cleanup/scripts/sweep-garbage.sh --plan-dir $D/c4/fixture-plan` | dry-run 清单 JSON，不动文件 | rc=0；`[sweep-garbage] PASS (items=1, hints=1, mode=dry-run)`；报告 item=`tmp/old-artifact.tmp` / `tmp_task_artifact` / `"executed": false`；原文件仍在 |
| C5 | C4 同构复制到 `$D/c5` 后加 `--execute` | 只动 fixture 判据项，回填 disposition | rc=0；`mode=execute`、`tmp file=removed`；`"disposition": {"executed": true, "moved_to_trash": [], "removed": ["tmp/old-artifact.tmp"]}`；受管文件零删除 |
| C6 | `grep -nF 'SYNC_CLEANUP_ENFORCE=warn' skills/task-planner/scripts/lib/cc-main-gates.sh` + `SYNC_CLEANUP_ENFORCE=warn bash .../check-sync-cleanup.sh --plan-dir $D/c6/fixture-plan` | 轻量档照跑不阻断 | `1767: SYNC_CLEANUP_ENFORCE=warn`；门输出 `FAIL (warn-downgraded, count=2)`；rc=0 |
| C7 | 对 `fixture-execute`（`changes: []`）跑门① | `PASS（无声明）` 不误报 | rc=0；`[sync-cleanup] PASS（无声明）` |
| C8 | `grep -c '同步' skills/task-planner/templates/task_plan.md` + `grep -nF '\| 同步 \|' …` | 收尾清理表含「同步」行 | `482:\| 同步 \| 方案切换残留…`；计数 `11` |

**PASS 标准**：C2 必须真实 FAIL（负控制有效）、C3/C5/C6/C7/C8 为真 PASS、C1 报告合法；任一不符不得声称机制生效。
**复跑脚本**：采集用一次性脚本仅在 worktree `tmp/`（gitignore），不提交；按上表命令手工复跑即可。

## 3. 门② 报告字段（样例节选）

```json
{
  "task_id": "fixture-plan",
  "mode": "dry-run",
  "summary": {"garbage_total": 1, "movable": 1, "hint_only": 1},
  "items": [
    {"path": "tmp/old-artifact.tmp", "category": "tmp_task_artifact", "risk": "低",
     "evidence": "mtime>7天", "disposition": "--execute 时 rm（tmp=gitignore 丢弃区）"}
  ],
  "hints": [
    {"type": "trash_audit", "detail": "无 trash/ 目录（无需审计）", "action": "只报告；清空需用户显式指令"}
  ],
  "disposition": {"executed": false, "moved_to_trash": [], "removed": []}
}
```

## 4. VC4 判别性回放（真数据，非 fixture）

**声明**：fixture 计划目录置于 worktree `tmp/vc4/`（gitignore，不提交），`CHG-VC4 object` = 本仓 `docs/planning-with-files-comparison-20261124.md:18` 的真实旧措辞（文档方案管线 + grep 计数）；门①扫描根由 `git rev-parse` 解析到 worktree 仓根。关键词取自真实文件而非自造，保证判别性。

| 阶段 | 命令 | 实测 |
|---|---|---|
| a. 未登记处置 | `bash skills/sync-cleanup/scripts/check-sync-cleanup.sh --plan-dir <WT>/tmp/vc4` | rc=1；`[sync-cleanup] FAIL (count=1)`；`docs/planning-with-files-comparison-20261124.md:18` 命中（原文节选：`| 2 | 状态权威源 | Markdown 文本 + grep 计数（无 schema） |`），`changes` 段无处置登记 |
| b. 登记 `keep:<命中路径>:18` 后重跑 | 同上（action 改为 `keep:docs/planning-with-files-comparison-20261124.md:18`） | rc=0；`[sync-cleanup]   - 已处置登记命中: docs/planning-with-files-comparison-20261124.md:18 …`；`PASS（已处置登记命中=1）` |
| c. 门②真实盘点 | `bash skills/sync-cleanup/scripts/sweep-garbage.sh --plan-dir <WT>/tmp/vc4b` | rc=0；`items=26, hints=2`；`session_state_residue` 25 条（真实 `plans/.content-drift/*.state` 等非活跃 sid）、`tmp_task_artifact` 1 条；`wt/*` 与 `trash` 只在 hints |

**判别结论**：同一声明在未登记时必然 FAIL、登记后必然 PASS——门①不是「永远绿」也不是「永远红」；门②命中真实会话状态残留，说明盘点面在本仓有效。真实命中文件是历史对比文档，登记 `keep:` 表示人工判定保留（本机制不替用户删除受管文件）。

## 5. 已知边界

- 门①按 `grep -F` 逐文件字面匹配，关键词必须是 `changes.object` 的原文片段；语义等价但字面不同的残留需另行声明关键词（机制零内置词表，符合 DEC-2）。
- 门②对 `wt/*` 分支/`trash/` 只报告；清理需人工 `git worktree remove`/用户显式指令，本机制不动 git、不清空 trash。
- `sweep-report.json` 样例的 `generated_at` 为采集时点；复跑会生成新报告，字段结构须与本节一致。
- 轻量档 warn 是「照跑但阻断交给人工复核」，不是豁免；progress 证据行仍必填。
