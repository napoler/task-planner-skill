# S2 检查点 — Rule 130 条款（task-research-budget-gate-20261205）

- 执行体：general-coder(sonnet-1)
- worktree：/home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205（分支 wt/task-research-budget-gate-20261205）

## 改动摘要（仅两文件，精准插入，禁重构）

### 文件 1：skills/task-planner/references/critical-rules.md（+2/-1 行）
1. 文件头 `# Critical Rules 核心域索引（Rules 1-129）` → `Rules 1-130`（当前权威区间表述；未改历史增补记录里的史实句）。
2. Rule 129 索引行后追加 Rule 130 索引行：主进程调研隔离与双阈值预算（P0, 2026-12-05 task-research-budget-gate-20261205），体例照 Rule 126/127（括号内 P0/日期/任务 id/目标/机制摘要），内容对齐批准计划 EX1：默认派低档模型子代理（general-researcher/web-search-agent）、简单调研不豁免、主进程唯一豁免=单点查询（路径已知≤3 文件单轮 + 豁免标志 + findings `[research-budget:N/A]` + 理由）、双阈值 scan≤3/非白名单 Read≤10 同任务累计判禁拆分、机制=PreToolUse 阻断门+check-research-budget.sh(pretool/plan/receipt)+audit-context-bloat.sh(事后 warn)、判例锚 sess_2dddfbb0（101 次 GLM-5.4 请求 6.4MB 上下文）、零新 config 键、与 Rule 126 互认、与 [context-pressure] 正交分工。

### 文件 2：skills/task-planner/references/critical-rules-part05.md（+12/-0 行）
Rule 129 正文后按同体例（#### 标题 + **建制（为什么有这条）** + `- **130.x ...（P0）**` 条目，What/Why 双层 + 判据命令）新增 Rule 130 正文，含：
- 130.1 适用与判据：调研词判据指向 analysis-delegation.md §10 开放词表（S3 增补）；主进程=大模型档依据（GLM-5.4 vs flash）。
- 130.2 双阈值预算口径：scan≤3/非白名单 Read≤10、同任务累计禁拆分；八项白名单文件 + 路径含 /subagent-state/、/plans/、/.zcode/、/.research-budget-side/；计数状态 `<plan-dir>/.research-budget-side/<sid>.json`，fallback `/tmp/task-planner-research-budget-<sid>.json`。
- 130.3 豁免通道：单点查询豁免标志 `<plan-dir>/.research-budget-side/<sid>.exempt`（理由 ≥10 字）+ findings `[research-budget:N/A]` 登记双锚；禁无登记豁免、禁拆分规避。
- 130.4 机制面：pretool exit 2 阻断 / 计划门 B1 / receipt B2 B3 / audit warn；env `TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=enforce|warn|off` 默认 enforce；零新 config 键。
- 130.5 成本纪律：调研执行体必须低档模型子代理；引用 README_zh.md:14 / CLAUDE.md:11 项目定位「子代理优先、专业分工——专业的事交给专业的执行体」与用户 2026-12-05 裁决原话要义。
- 130.6 判例锚 sess_2dddfbb0 + 通用面三问（词表/白名单/阈值全开放声明；与 Rule 126 及 context-pressure 互认零双口径；部署位形态实测）。
- 130.7 增补记录（任务 id + 裁决 #1/#2 + 判别性验证）。
- 每小节附 What/Why 双层注释 + 1 条可执行 grep 判据式。

## grep 验证输出（实跑）

```
===== V1: grep Rule 130 both files =====
critical-rules.md:62:- Rule 130 主进程调研隔离与双阈值预算（P0, 2026-12-05 task-research-budget-gate-20261205；...）
critical-rules-part05.md:238:#### Rule 130 主进程调研隔离与双阈值预算（P0, 2026-12-05 task-research-budget-gate-20261205；...）
===== V2: 区间引用 =====
1-130: critical-rules.md:1:# Critical Rules 核心域索引（Rules 1-130）
1-129: NONE
===== V3: 新正文关键字 =====
双阈值 => 3（part05 130 正文）
[research-budget:N/A] => 2（130.3 豁免登记 + 130.4 B3）
scan => 2 / Read≤10 => 1 / §10 => 1 / .research-budget-side/ => 2
TASK_PLANNER_RESEARCH_BUDGET_ENFORCE => 1 / general-researcher => 1 / web-search-agent => 1
context-pressure => 1 / sess_2dddfbb0 => 3 / 通用面 => 1
===== V4: 130.x 小节 =====
130.1（242）/ 130.2（243）/ 130.3（244）/ 130.4（245）/ 130.5（246）/ 130.6（247）/ 130.7（248）
===== V5: 行数增量（≤90 行/文件）=====
critical-rules.md：62 → 63 行（+2/-1，净 +1）
critical-rules-part05.md：236 → 248 行（+12/-0）
git diff --stat（仅本人两文件）：2 files changed, 14 insertions(+), 1 deletion(-)
```

## 隔离开销说明
- 同 worktree 内另有并行 S3（analysis-delegation.md）与 S5（audit-context-bloat.sh）的改动，非本 S2 所为；本 S2 只 Edit 上述两文件，未碰计划三文件、未碰 worktree 外源码文件（本检查点按派发要求写主仓 plans/subagent-state）。
