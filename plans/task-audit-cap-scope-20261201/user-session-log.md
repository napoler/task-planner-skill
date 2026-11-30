# 用户会话逐字记录 — task-audit-cap-scope-20261201（append-only 只写不改 逐字记录专档）
<!-- 渲染契约(task-tplrender-20261024)：{{VAR}} 由 init-session.sh render_template() 渲染；#N 序号与 YYYY-MM-DD 示例=模型填写面，脚本禁碰 -->
<!--
  WHAT: 用户任务需求与对话内容的逐字抄录专档，每批需求/对话一个条目，只写不改（append-only）。
  WHY: 需求锚 R4「用户提交的任务需求以及对话内容都记录下来，确保后期无论如何」——原始需求逐字落盘，
       会话中断/压缩后可无损恢复；需求锚 R5「这些文档只写入不修改，记录性内容只记录不修改」。
  规则: 新条目只允许追加在文件末尾（append-only）；已写条目禁修订/删除/改写（只写不改铁律，R5）。
  定位: 与 task_plan.md 同目录（plans/task-audit-cap-scope-20261201/，第 7 计划文件）；会话恢复时先读本文件，再读 task_plan.md。
-->

## #N | YYYY-MM-DD | 来源：用户新需求（条目格式示例行——复制模板后把 #N 替换为 #1、#2 顺延；本行 N 非数字，不计入 SESSION-LOG GATE 的真实条目判定，防占位条目冒充记录）
> <用户任务需求或对话内容的逐字原文，禁转译/缩写/合并，多段则逐段续引用块>
> <引用块续行：每段需求一行「>」，保持原文标点与措辞不变>

### #N 理解镜像 | YYYY-MM-DD（模型理解同步记录 — Rule 80.7；紧随同号逐字条目追加；非权威对照面，冲突以逐字原文为准）
> <模型对该条请求的整理理解，要点化 ≤10 行：任务对象/范围边界/验收期望/约束假设；理解演进时追加「### #N 理解镜像更正」新块注明改判要点与依据，禁改旧镜像块>
> <!-- Rule 28.2.2（理解迭代草稿，粗稿非定稿）：可在本镜像或同号追加块中记录 3-4 轮要点——①原始指令锚 ②理解(目标/范围/约束/不做什么) ③思路与候选+歧义判定(无歧义则默认路径/有歧义则候选与推荐) ④大体方向；明确任务不因展示新增确认，歧义/多候选才确认；仍须以逐字原文为准，禁计划外承诺 -->

<!-- 条目格式范式（复制后随正文保留；示例行的 #N 必须替换为真实数字序号）:
  ① 条目标题: `## #N | 日期 | 来源` — N 单调递增（#1, #2, ...），日期=YYYY-MM-DD，
     来源=用户新需求 / 用户补充 / 会话对话 / 恢复补录 之一
  ② 条目正文: `>` 引用块逐字抄录，禁转译/缩写/合并（Rule 51.1 同口径）
  ③ 只写不改: 条目写入后即冻结（append-only）；后续记录新增 #N+1 条目，禁改旧条目任何一字
  ④ 理解镜像配对（Rule 80.7）：每条逐字条目后同号追加理解镜像块（非权威对照面；冲突以逐字原文为准；更正=追加新块禁改旧块；写入者=主进程单写） -->

## 消费点（读取触发点 — Rule 80.8 五决策点）
<!-- 本专档不止写入面（80.1-80.7）；以下决策点必须先读本档对照再决策（Rule 80.8 决策前读取纪律，task-userlog-recall-20261105） -->
| 决策点 | 触发时机 | 读取动作 |
|--------|---------|---------|
| ① 上抛裁决前 | AskUserQuestion/暂停请示/升级前（Rule 95.4 第④问+86.1 前置读档门） | Read 尾部条目（≤30 行）；已有原话裁决 → 按原话执行禁上抛 |
| ② 新指令反思门 | 新指令到达（Rule 102.0 第⑤问） | 对照既有条目；冲突以逐字原话为准（80.4 权威序） |
| ③ 完成声称与交付前 | 需求覆盖核对（Rule 51.3 双锚） | task_plan R 条目+本档同号条目双锚核对；原话面 > 转译面 |
| ④ 子代理派发 | 需求相关 S-unit 派发（Rule 51.1a 派发侧锚） | 需求锚带本档条目 #N（双锚） |
| ⑤ 周期对照 | 每 S-unit 完成（Rule 19.7 3f） | Read 本档尾部 ≤30 行回顾（定时回顾承载） |
| ⑥ 收尾回读 | 全部 Phase complete 后、outcome 判定前（Rule 84.14） | Read 本档 #1→最新全量（非尾部），五维互洽检查 |
| 会话恢复 | 恢复/压缩后第一动作（80.4 既有） | 先读本档 #1 至最新条目，再读 task_plan.md |

## 恢复协议
- 会话恢复 / 上下文压缩后：先读本文件（从 #1 到最新条目，确认用户全部需求原话与约束表述），再读 task_plan.md（目标/验收/下一步）
- 本文件条目与 task_plan.md 既有内容冲突时：以本文件为「用户原话」事实源，task_plan.md 侧按 Rule 74.3 变更标注表对齐，不反向改写本文件

## #1 | 2026-12-01 | 来源：用户新需求
> 继续现有任务（不要 init 新计划）：task-canon-lock-option-legality-20261201。计划权威源=主仓 /mnt/data/dev/task-planner-skill/plans/task-canon-lock-option-legality-20261201/plan-state.json；状态/语义变更一律走 `python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py ...` + `render`，禁手改 4 个 MD。实现工作树=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-canon-lock-option-legality-20261201-r2（分支 wt/task-canon-lock-option-legality-20261201-r2，基于当前 master 8138ef9e）。只改该工作树；禁改部署位（~/.zcode 等）、禁 merge/push/deploy、禁改 StoryLab。
> 7. 不派 critic/审计体（主会话有 AUDIT_CAP_2，终裁由主会话另派 decision-arbiter）；不要 merge/push/deploy。委派纪律：代码编辑优先派 executor 子代理执行（Rule 25.4），并保存其产出证据。
> （本任务直接来源）对「executor 派发被 [audit-cap] hook 拦截…开哪条通道让我继续修复？」的裁决（选项原文）：先修 hook 再继续 —— 另开通用任务把 audit-cap 收窄到审计体清单（治本，符合通用性升级定位），本轮 C-1/I-5/I-1/I-6 修复顺延到 hook 修复合并后。

### #1 理解镜像 | 2026-12-01
> 任务对象：task-planner PreToolUse hook `zcode-pretooluse.sh` 的 [audit-cap]（AUDIT_CAP_2）判定。
> 范围：只拦审计体清单（critic/Verifier/auditor/reviewer 等），执行体（executor/code-assistant 等）放行；decision-arbiter 仍为唯一终裁出口。
> 验收：判别性 selftest（正例放行/负例拦截）+ 既有 selftest-dispatch 回归 + 全量 selftest 回归。
> 约束（沿原指令）：只在独立 worktree 改源码；禁改部署位、禁 merge/push/deploy；hook 生效依赖用户合并部署。
> 不做：canon-lock 的 C-1/I-5/I-1/I-6 修复（顺延，D15）。
