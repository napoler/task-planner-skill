# todo.json 消费侧闭环：扫描推进 / 主动退场 / 主动登记 / 跟进检查

## Context
上一轮已落地项目根 `todo.json` + `todoctl.py` + Rule 117（只解决「记录与统计」）。用户补充要求把共用待办升级为可消费闭环：用户说「检查一下还有什么任务没有解决，帮我推进」时主动扫描并选一个推进；主动退场清理已完成任务计划；执行中主动把新发现的问题加入 todo；及时检查、清理、更新跟进状态。探查确认可复用资产：Rule 81 + `archive-plan.sh`（单任务/批量 dry-run + fail-closed 守卫）、`plan-resume` 的 Top1 续推模式、`todoctl.py` 现有写入/校验骨架、`check-complete.sh` 的 `[ARCHIVE-GATE]` warn。用户裁决（本轮 AskUserQuestion）：**文本规则 + CLI 扩展，不新增 hook、不侵入现有运行时**。

## 0. 产出示例实物（Rule 113.10 / 项目 §2.5：先实物后条款）
第一产出仍是 `examples/shared-todo/` 的更新版（`todo.example.json` 给 done 项补 `source.plan_id`）+ `review.md` 新增 C7–C10，命令与判据以本计划为蓝本，实跑后写真实输出：

```json
// done 项补 source.plan_id（用于 retire 关联计划；schema 不变）
"source": {"type": "scan", "ref": "check-doc-sync.sh", "plan_id": "task-demo-retire-20261126"}
```

| # | 命令 | 预期 |
|---|---|---|
| C7 | `todoctl.py next --root <repo>` | 选中优先级最高且最旧的未结项，输出 `{"status":"selected","item":...,"reason":...}`；done/cancelled 永不被选 |
| C8 | `todoctl.py review --root <repo> --older-than-days 7` | 输出 `open/stale/retire_candidates/index_hint`；fresh 项不进 stale |
| C9 | `todoctl.py retire --root <repo>` | 默认 dry-run，零移动，输出 `eligible/skipped`，不创建 archive |
| C10 | `todoctl.py retire --root <repo> --id task-demo-retire-20261126 --execute` | 仅当该 id 来自 done 项且通过 `archive-plan.sh` 守卫才归档；命中 active 指针必须 SKIP/REJECT |

C6 负控制保持（改坏 schema → check FAIL）。C7/C9 另加 mutation：改优先级或把 done 改回 open → 选中项/候选集随之变化。

## 1. 数据契约：不扩字段、不升 schema
现有 11 字段已足够：`source.plan_id` 关联计划，`created_at/updated_at` 供陈旧判定，`status` 供终态过滤。**schema_version 保持 1，存量 todo.json 零迁移**。
- 选取口径（确定性、零新 config 键）：候选 = `open|in_progress`；排序 = `priority` 降序（urgent>high>normal>low）→ `created_at` 升序 → `id` 升序；输出 `reason` 说明命中原因；无候选返回 `{"status":"empty"}`。
- 陈旧口径：`review --older-than-days N`（默认 7，仅 CLI 参数，不写 config.json）；`stale` = 未结项年龄 ≥ N 天。
- 退场口径：候选 = 终态（done/cancelled）条目的 `source.plan_id` 去重后、且 `plans/<id>/task_plan.md` 存在的计划。默认 dry-run；`--execute` 才调用 archive-plan.sh；`--id` 必须属于该候选集（拒绝对任意计划动手）。

## 2. CLI 扩展：`skills/task-planner/scripts/todoctl.py`
复用现有 `resolve_root/read_state/validate_state/commit_state/find_item/parse_ts/now_ts/add_root_arg/build_parser/main`，新增三个**只读/受控写入**子命令：
- `next`：纯只读选择，输出 JSON（含 selected item + reason + 候选数）；不写 todo.json。
- `review`：纯只读，输出 `{"counts":...,"stale":[...],"retire_candidates":[...],"index_hint":"bash sync-todos.sh --index"}`；`retire_candidates` 仅从 todo 关联推导，权威守卫交给 retire/archive-plan。
- `retire`：默认 dry-run；调用 `bash <skill>/scripts/archive-plan.sh --batch --dry-run --root <plans>` 解析 `SKIP <id> (candidate/none)` 得 eligible，其余原因码原样保留；`--execute` 时对 eligible 逐个调 `archive-plan.sh <id>`，任一失败累计并 rc=1；成功后调用 `bash sync-todos.sh --index <plans>` 满足 Rule 81.4 联动。**不自行复刻 guard 逻辑、不删 active/side 指针、不碰 worktree**。
- 所有子命令继续遵守 stdout JSON / stderr 错误 / rc 0-1-2 契约；`--root` 支持任意项目根。

## 3. 文本条款与接线（零新 hook）
1. `critical-rules.md` Rule 117 **扩充子条**（不新增 Rule 号，避免计数/预留级联）：117.2 命令列表加 `next/review/retire`；117.6 selftest 描述扩到 C7–C10；新增 117.8 主动消费触发（原话示例→命令）、117.9 选取与跟进判据、117.10 主动退场边界（默认 dry-run、只关联终态 todo、复用 archive-plan 守卫、禁强移/禁碰活跃计划）、117.11 与 plan-resume 的边界（`todo.json`=问题级 backlog 先扫；`plans/`=执行计划由 plan-resume 扫，互不镜像）、117.12 通用面三问自查。
2. `SKILL.md` 结构化状态操作 SOP 的待办指针段：补触发原话「检查一下还有什么任务没有解决 / 帮我推进 / 清理已完成计划 / 更新跟进状态」与三条命令一行示例；明确「选中后按 task-planner 现有流程建计划/worktree 推进 → `resolve` → `retire`」，并保留 Rule 116 惰性指针三要素（简介/触发/关键词）。
3. `plan-workflow-details.md` 的 script-index 中 todoctl 行描述补 `next/review/retire`（只改描述，不加脚本、不重算总数）。
4. **不改** `zcode-*.sh`、`register-hooks-cj.ts`、`~/.zcode/cli/config.json`、config.json、plan-state schema、todo-skill、plan-resume。

## 4. 实现流程（worktree 隔离）
- task-id `task-todo-consumption-20261126`，worktree `<repo>/tmp/worktrees/task-todo-consumption-20261126`，分支 `wt/task-todo-consumption-20261126`，基线 **master**（main 为无关历史）。创建前 `git status --short` 确认主仓无与范围重叠的未提交变更；不动 plans/ 下其他会话文件。
- Phase 1 示例实物 → Phase 2 CLI → Phase 3 条款/接线 → Phase 4 selftest → Phase 5 部署/回归/合并。每 Phase 提交；**删除 worktree 前先 `cd` 到主仓再执行 remove**（上一轮踩过 cwd 悬空 ENOENT）。
- 回归附在 `selftest-todoctl.sh`：TC-14 next 选中与 priority/age 排序、TC-15 next 排除终态、TC-16 review stale 阈值、TC-17 retire 默认零移动、TC-18 retire 候选只来自终态 todo（mutation：改回 open 后候选消失）、TC-19 active-pointer 被 archive-plan 守卫拒绝。更新 `selftest-registry.tsv` 描述与 `=== TOTAL: PASS=N FAIL=M ===` 契约。

## 5. 验证（端到端）
- C1–C10 全部实跑并把真实输出写入 `examples/shared-todo/review.md`；C6/C7/C9/C10 mutation 负控制必须按预期 FAIL/SKIP。
- `bash skills/task-planner/scripts/run-selftests.sh --only todoctl` 全绿（含新增 TC）；`selftest-registry.sh` T01–T05 全 PASS。
- `bash skills/task-planner/scripts/run-selftests.sh --fresh` 全量回归，FAIL 集合在 master 基线复跑对照（当前基线 2 项：`selftest-enumerate-first`、`selftest-execution-stability`），零新增 FAIL。
- 语法检查（`python3 -m py_compile` + `bash -n`）→ `install.sh` → `TASK_PLANNER_ROOT=$PWD/skills/task-planner bash lib/verify.sh`（当前基线 27/4，4 fail 为历史硬编码路径告警，需确认不新增）→ 四位部署位逐文件 diff=0 → 在 zcode 部署位实跑 `next/review/retire --dry-run`。
- 合并回 master（`--no-ff`）→ Read 关键锚 + git log 复验 → 清理 worktree/分支；交付按 S58 四字段总结。

## 6. 已知边界
- `retire --execute` 会移动计划目录并刷新 `plans/INDEX.md`；只针对 todo 关联的终态项，且完全服从 archive-plan 守卫；活跃指针/24h 内 `.session-owner`/未全 complete 一律 SKIP。
- `next` 只做选择与报告，**不自动建计划、不改状态**；真正推进由调用方按 task-planner 常规流程执行，完成后才 `resolve`。这防止只读选择产生未授权写入。
- 不预填任何 todo 条目，不为本轮演示创建/归档真实计划（用 /tmp fixture 验证）。
- 上一轮已确认的并行风险：合并期间若有其他任务并入 master，部署必须以**合并后的 master**为源重装，避免部署位回退。

## 7. 完成判据
- 示例实物 C1–C10 有真实输出记录；
- Rule 117 子条 + SKILL 触发词 + script-index 描述三处一致（`grep -n 'next\|review\|retire\|117.8'` 可见）；
- selftest 新增断言全绿且 mutation 判别有效，全量回归 FAIL 同基线；
- verify 无新增 FAIL，部署位 diff=0 且 CLI 在部署位实跑成功；
- worktree/分支已清理，master 上 merge commit 可查。