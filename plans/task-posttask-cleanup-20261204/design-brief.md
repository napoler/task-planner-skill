# 设计稿：收尾同步清理机制（卫星 skill `skills/sync-cleanup/`）

> 任务：task-posttask-cleanup-20261204 · 状态：已获用户批准（2026-12-04，AskUserQuestion 裁决 DEC-1~5）
> 本文件是 brainstorming 产出承接物（[sp-activate:brainstorming] 先例），实现派发的唯一设计依据；实现须在 worktree 隔离区进行（Rule 123）。

## 0. 背景与用户原话（目标卡）
- R1「我希望可以创建一个就是用于清理这些垃圾的流程……每次执行完任务之后，对所产生的非可用内容……进行清理。确保产出内容的纯粹性」
- R2（核心）「修改后，其他相关的内容可能没有同步对齐，这个问题才是最大的问题。现在已经全部转向了Python加JSON的方案执行，但是还遗留大量的Markdown的方案。那么这就是遗留的垃圾，导致执行过程中会去选用Markdown执行……这些需要在执行任务的时候一起同步清理掉」
- R3「之前我记得做要求做过对齐之类的文档，对齐同步之类的好像没有起效」

## 1. 已批准的设计（四件套）
1. **卫星 skill** `skills/sync-cleanup/`：`SKILL.md`（入口，触发词：收尾清理|同步清理|垃圾清理|残留扫描|sync-cleanup）+ `references/protocol.md`（协议：触发时机/判废判据/处置表/SKIP 登记格式）+ `scripts/check-sync-cleanup.sh`（门①方案切换残留扫描）+ `scripts/sweep-garbage.sh`（门②垃圾盘点与判废处置）+ `examples/demo/`（可审查实物+C1–Cn 审查命令，形态复刻 `examples/json-template-upgrade/review.md`）
2. **核心消费点**（Rule 82 分层，核心只留指针）：
   - `skills/task-planner/templates/task_plan.md:477` 收尾清理表加「同步」行
   - `skills/task-planner/SKILL.md` 交付前必要步骤加一行调用
   - `skills/task-planner/scripts/lib/cc-main-gates.sh` 门链接线：TEMP-HYGIENE GATE（:1741 附近）旁加 SYNC-CLEANUP GATE（标准档 enforce；mini/L0-lite 轻量模式）
   - `skills/task-planner/references/critical-rules-part05.md` 增 Rule 127（124–126 之后）+ `critical-rules.md` 索引行
3. **检测源协议**：方案切换决策落盘时在 plan-state `changes` 段登记（type=switch，复用现有字段 {id,object,type,absorb,quote,basis,action} 零 schema 变更）：object=旧方案关键词（grep 词），basis=新方案指针，action=处置登记（resolved:<证据行> 或 keep:<路径清单>）
4. **豁免收窄**（DEC-4）：mini/L0-lite 不再整板块豁免——轻量模式必跑门①残留扫描+门②盘点（「精简」行 lean-refine 维持原豁免不变）

## 2. 运行时序
- **执行期（主体）**：方案切换决策发生 → 当轮 `planctl add changes` 登记 from→to → 当轮跑门① → 残留立即处置（更新或判废 mv trash/）
- **收尾期（兜底）**：check-complete 门链 → SYNC-CLEANUP GATE（残留复验零命中）→ POSTTASK/SWEEP GATE（盘点清单输出；判废项 --execute 才动）

## 3. 盘点类目 v1（判据项目侧可声明覆盖，机制零写死）
| 类目 | 判据 | 动作 |
|---|---|---|
| tmp/ 任务产物 | mtime>N 天（默认 7，env `SWEEP_MAX_AGE_DAYS` 覆盖，零新 config 键） | 清单；--execute 时 rm（tmp=gitignore 丢弃区） |
| 受管路径临时后缀 | 复用 check-temp-hygiene 污染面判据 | 判废 mv trash/ |
| 会话状态残留 | `.content-drift`/`.tier_state`/`.zcode/plans` 中非活跃 sid（对照 `.plan_required_side`/`.active_plan_side`）或 mtime>7 天 | 判废 mv trash/ |
| worktree 遗留 | wt/* 分支+孤儿 worktree 目录 | 仅提示（不自动 git） |
| 审计 | trash/ 自身堆积（条目数/体积/最老 mtime） | 只报告；清空 trash 需用户显式指令 |

## 4. 输出契约（Rule 113 完整示例）
**盘点报告** `<plan-dir>/sweep-report.json`：
```json
{
  "task_id": "task-posttask-cleanup-20261204",
  "generated_at": "2026-12-04T03:06:20Z",
  "mode": "dry-run",
  "summary": {"garbage_total": 3, "movable": 2, "hint_only": 1},
  "items": [
    {"path": "plans/.content-drift/sess206eeb6c75874b54b36d2d61ba3797f7.state", "category": "session_state_residue", "risk": "低", "evidence": "非活跃 sid+mtime>7天", "disposition": "判废→mv trash/"},
    {"path": "docs/old-markdown-guide.md", "category": "stale_approach_residue", "risk": "中", "evidence": "命中已声明旧方案关键词「Markdown 方案」", "disposition": "判废→mv trash/ 或改写为新方案口径"}
  ],
  "hints": [
    {"type": "worktree_residue", "detail": "wt/task-xxx 遗留分支 1 个（已合并）", "action": "人工 git worktree remove + branch -d（本机制不动 git）"}
  ],
  "disposition": {"executed": false, "moved_to_trash": [], "removed": []}
}
```
**门①输出**：
```
[sync-cleanup] FAIL (count=2)
  - docs/guide.md:30 命中已声明旧方案关键词「Markdown 方案」，changes 段无处置登记
  - skills/foo/references/bar.md:12 命中「awk 正则解析」，处置未登记
[next] python3 skills/task-planner/scripts/check-sync-cleanup.sh --plan-dir <计划目录>
```
**收尾清理表「同步」行**（模板追加）：
```
| 同步 | 方案切换残留（changes 段 type=switch 声明 → Agent 可读面残留 0 命中） | 门① PASS 或 SKIP:<理由> | progress `[sync-cleanup]` 行 |
```
**changes 段登记示例**：
```json
{"id":"CHG-1","object":"Markdown 方案","type":"switch","absorb":"","quote":"方案切换：markdown 管线→python+json 管线","basis":"skills/task-planner/scripts/planctl.py","action":"resolved:[sync-cleanup] 2026-12-04 全部残留已处置"}
```

## 5. C1–C8 审查命令（examples/demo/ 验收用，实现期按实跑回填输出列）
| # | 命令（示意） | 预期 |
|---|---|---|
| C1 | `python3 -m json.tool examples/demo/sweep-report.json >/dev/null` | exit 0 合法 JSON |
| C2 | `bash skills/sync-cleanup/scripts/check-sync-cleanup.sh --plan-dir <含 CHG-1 的 fixture 计划目录>` | FAIL 且列命中行（负控制） |
| C3 | 处置登记后重跑 C2 同门 | PASS |
| C4 | `bash skills/sync-cleanup/scripts/sweep-garbage.sh --plan-dir <计划目录>`（dry-run） | 输出清单 JSON，默认不动文件 |
| C5 | C4 加 `--execute`（在 tmp fixture 上） | 仅动 fixture 判据命中项，报告回填 disposition |
| C6 | `TASK_PLAN_TIER=mini` fixture 跑门① | 轻量模式仍跑（豁免收窄生效） |
| C7 | 无 changes 声明时跑门① | `PASS（无声明）` 不误报 |
| C8 | `grep -c "同步" skills/task-planner/templates/task_plan.md` | 收尾清理表含「同步」行 |

## 6. 通用面三问（§2.6）
① 换项目成立：类目判据/阈值/关键词全部项目侧声明（plan-state changes + env 覆盖），机制零写死；② 与既有消费链互认：复用 changes 段、收尾清理表、check-complete 门链、Rule 100.6 trash 机制，不建平行口径；③ 部署位实测：install.sh → verify.sh → 部署位跑 selftest。

## 7. VC 草案（写入 plan-state 后以 plan-state 为准）
- VC1 selftest（selftest-sync-cleanup.sh + selftest-sweep-garbage.sh）全 PASS
- VC2 examples/demo C1–C8 实跑全 PASS（C2 必须真实 FAIL=负控制有效）
- VC3 部署闭环：install.sh --no-backup → TASK_PLANNER_ROOT=... lib/verify.sh N pass/0 fail → 部署位形态实测
- VC4 判别性回放：本仓真实「Markdown→Python+JSON 遗留」载体——声明 from 关键词→门①检出真实残留≥1→处置后 PASS；门② dry-run 命中真实会话状态残留≥1 类

## 8. 不做清单
不物理删除受管文件（判废只 mv trash/）；不自动 git 操作（worktree 清理仍人工 SOP）；不清空 trash/；不改 Rule 100.x 原文（衔接不改动）；零新 config 键（阈值走 env/参数默认+项目侧声明）；memory 清理不在本期（YAGNI）。

## 9. 裁决记录
DEC-1 卫星 skill 形态（用户裁决）· DEC-2 检测源=changes 显式声明 · DEC-3 盘点门+判废 mv trash/ · DEC-4 豁免收窄 · DEC-5 命名 sync-cleanup（用户裁决，2026-12-04）
