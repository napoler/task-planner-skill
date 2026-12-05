# S4 检查点 — check-research-budget.sh（2026-12-05）

- 状态：完成（新建 1 文件，349 行，未触碰 zcode-pretooluse.sh / 计划三文件 / S2-S3-S5 并行文件）
- worktree：`/home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205`
- 产物：`skills/task-planner/scripts/check-research-budget.sh`（chmod +x）

## 实现口径（对齐派发单）
- `pretool`：stdin 单次 `jq -j` NUL 分隔解析 tool_name/file_path/session_id/cwd；off 最先短路（连 jq 缺失也静默放行）；`*subagent*` / `agent_*` 跳过；scan=Grep|Glob|WebSearch|WebFetch、read=Read，其它工具放行；Read 白名单（8 个基名 + `/subagent-state/`、`/plans/`、`/.zcode/`、`/.research-budget-side/`，兼容相对路径）不计数。
- 状态：env 计划目录 > cwd 向上找 `plans/task-*/task_plan.md`（同层取 mtime 最新，即最近活跃）> `/tmp/task-planner-research-budget-<sid>.json`；`<plan-dir>/.research-budget-side/<sid>.json` 用 jq 同目录 tmp+mv 原子写；损坏状态重置并 stderr 留痕；`.exempt` 存在→stdout 一行 `[research-budget] exempted` 且计数照记；enforce 超阈 stderr 恰好 4 行 + rc2，warn 同输出 rc0。
- `plan`：S-unit 表状态机照 check-plan-dispatch.sh:504-548（表头 `| ID |`+执行体、数据行 `^| S<num>|`、空行/非 S-unit 表头复位列位）；词表数组注释声明权威源=analysis-delegation.md §10；三豁免（预算行/findings N/A/任一 .exempt）；违规 rc1(enforce)/rc0(warn/off)，无表 legacy rc0。
- `receipt`：B2 只查 research 类 accepted（兼容 class/cls），result_ref 真实存在 + subagent-state 检查点文件名含 ref 基名/stem 或 executor 主干；B3 超阈无豁免 FAIL；缺 jq→B2 fail-open + B3 grep 降级，均 stderr 留痕；全过 stdout `[research-budget] receipt OK`。

## 自测输出（原样粘贴）
```text
bash -n <script> → bash -n rc=0

T=$(mktemp -d /tmp/rb-accept.XXXXXX); SID=accept-sid-4x
for i in 1 2 3 4; do printf '{"tool_name":"Grep","session_id":"accept-sid-4x","cwd":"'$T'"}' | bash <script> pretool; echo rc=$?; done
pretool#1 rc=0 lines=1
pretool#2 rc=0 lines=1
pretool#3 rc=0 lines=1
pretool#4 rc=2 lines=4
[research-budget] ✗ 主进程调研超预算: scan 4/3(第 4 次 Grep 被拦)
[research-budget] 主进程=大模型档,直做调研=数倍 flash 成本+上下文爆炸(Rule 130)
[research-budget] 必须改派: Agent(subagent_type=general-researcher, 低档模型) 只回收 ≤10 行结论
[research-budget] 确属单点查询(≤3文件路径已知)→ 写 /tmp/rb-accept.qCEsDe/plans/task-fixture/.research-budget-side/acceptsid4x.exempt(含理由)+findings 登记 [research-budget:N/A]
state: {"scan":4,"read":0}

TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=off ... pretool → off rc=0
env PATH=/nonexistent TASK_PLANNER_RESEARCH_BUDGET_ENFORCE=off /bin/bash <script> pretool → off-no-jq rc=0 stderr+stdout_bytes=0
env PATH=/nonexistent /bin/bash <script> pretool → jq 缺失，pretool fail-open(exit 0) / rc=0
printf 'not-json' | <script> pretool → hook JSON 无法解析，pretool fail-open(exit 0) / rc=0
subagent session(agent_abc123) pretool → rc=0；warn 第 5 次 → rc=0 + 同样 4 行；.exempt 命中 → stdout `[research-budget] exempted` rc=0

Read 阈值（非白名单 /tmp/unrelated-source.txt，same sid）:
read1=0 read2=0 read3=0 read4=0 read5=0 read6=0 read7=0 read8=0 read9=0 read10=0 read11=2
state={"scan":0,"read":11}；白名单 Read(task_plan.md) rc=0 且计数不变

plan fixture（| S3 | 调研现有实现 | 主进程(glm) |）:
plan-violation rc=1
[research-budget] ✗ B1 S3: 主进程执行调研类 S-unit「调研现有实现」（Rule 130 应派低档子代理）
追加 `- **Research budget:** scan<=3 read<=10` → plan-exempt rc=0
另测 findings `[research-budget:N/A]` rc=0 / .exempt rc=0 / warn rc=0 / legacy 无表 rc=0

receipt fixture:
receipt-empty rc=0 → [research-budget] receipt OK
scan=4/11 无豁免 → ✗ B3 超预算未豁免: acceptsid4x.json (scan=4/3 read=0/10) / rc=1
对应 .exempt 或 findings N/A → receipt OK rc=0
analysis-delegation.json=[{"class":"research","executor":"general-researcher","result_ref":"plans/task-fixture2/research.md","status":"accepted"}] + subagent-state/S1-general-researcher.md → receipt OK rc=0；删检查点 → ✗ B2 ... / rc=1
```

## 遗留风险 / 交棒
1. 脚本 349 行 > S4 粒度栏 300l（该行已登记「新门脚本原子交付物无从拆分」例外，check-plan-dispatch 对行内例外 SKIPPED）；如需压行，只压注释不拆文件（S6 依赖单文件三入口）。
2. 计数写入用同目录 tmp+mv 原子替换但无 flock；并发 PreToolUse 同 sid 理论上有丢更新风险（现有 hook 链单会话串行，未观测到）。
3. jq 缺失时 B2 为 fail-open（JSON 契约无法可靠 grep）；S7 selftest 若覆盖该分支应断言 stderr 留痕而非 PASS 静默。
4. 未写 findings.md（planctl 派生视图，禁手工 Edit）；请主进程按 Rule 8.6 登记 S4 完成结论。
