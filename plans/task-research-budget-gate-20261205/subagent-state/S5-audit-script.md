# S5 检查点 — audit-context-bloat.sh

- task: task-research-budget-gate-20261205 / S5（P3 门脚本实现）
- 时间: 2026-12-05
- 状态: done（恒 warn，fail-open，rc 恒 0；入参错误 rc=2）
- 交付: `tmp/worktrees/task-research-budget-gate-20261205/skills/task-planner/scripts/audit-context-bloat.sh`（新建，可执行，1 文件）

## What / 实现要点

- 顶部 `set -euo pipefail`；纯 bash + jq，无 python/node；头部 What/Why/Usage/fail-open/退出码注释，体例照 check-dispatch.sh。
- Usage: `audit-context-bloat.sh <session-id> [--json]`；入参错误（缺 sid/未知参数/空 sid）stderr Usage + rc=2。
- model-io 定位: `TASK_PLANNER_MODEL_IO` 非空显式路径优先（空串视同未设置），否则 `/home/terry/.zcode/cli/rollout/model-io-<sid>.jsonl`；缺文件 → `[ctx-audit] SKIPPED model-io 不可得(轮转/无会话)` + rc0。
- jq 缺失 → `[ctx-audit] SKIPPED jq 不可得(无法解析 model-io)` + rc0（先于文件定位检查）。
- jq 逐行统计 `.response.toolCalls[]`，工具名 `.name`，输入 `.input`：
  - scan = Grep/Glob/WebSearch/WebFetch 计数；
  - read = Read 且路径非白名单计数；路径宽口径 `.input.file_path // .input.path // ""`，抽不到按非白名单；白名单基名 8 项 + 路径含 `/subagent-state/`、`/plans/`、`/.zcode/`、`/.research-budget-side/`；
  - agent = Agent 计数。
- sid 含 `subagent` → 统计照跑，summary/verdict 人读行后缀 ` (subagent session)`；JSON 行保持纯净。
- 大输出: `/home/terry/.zcode/cli/artifacts/<sid>/tool-result-*.json`，`stat -c %s > 16384` 计数；目录缺失 = 0。
- 判定: scan≥3 或 read≥10 → WARN；否则 OK；`--json` 追加 `{"scan":N,"read":M,"agent":K,"big":L,"verdict":"WARN|OK"}`。

## 自测证据（fixture 在 /tmp/ctx-audit-fixtures/，不入库）

```
bash -n <script>                                   → bash -n rc=0
TC1 Grep×3 + Read(/x.py) + Agent, --json:
[ctx-audit] scan 调用 3 次 / 非白名单 Read 1 次 / Agent 派发 1 次 / 大输出(>16KB)直灌 0 个
[ctx-audit] WARN 调研未走子代理(Rule 130 双阈值,判例形态 sess_2dddfbb0)
{"scan":3,"read":1,"agent":1,"big":0,"verdict":"WARN"}      rc=0
TC2 scan=2 + 白名单 Read×2 + 无路径 Read×1, --json:
[ctx-audit] scan 调用 2 次 / 非白名单 Read 1 次 / Agent 派发 0 次 / 大输出(>16KB)直灌 0 个
[ctx-audit] OK 调研预算内(≤3 scan/≤10 read)
{"scan":2,"read":1,"agent":0,"big":0,"verdict":"OK"}        rc=0
TC3 sid 不存在(TASK_PLANNER_MODEL_IO=):
[ctx-audit] SKIPPED model-io 不可得(轮转/无会话)              rc=0
TC4 subagent sid: summary + verdict 两行均带 (subagent session) rc=0
TC5 无入参: [ctx-audit] 入参错误: 缺 session-id + Usage        rc=2
TC6 PATH 空 + /bin/bash: [ctx-audit] SKIPPED jq 不可得        rc=0
TC7 read=10: WARN, {"scan":0,"read":10,"agent":0,"big":0,"verdict":"WARN"} rc=0
TC8 非 JSON 行: [ctx-audit] SKIPPED model-io 有 1 行非 JSON(未计入统计) + OK rc=0
```

## 判例与风险

- 判例锚: sess_2dddfbb0（主进程连续 scan≥4）在 WARN 文案中固定引用，供 TC09 回放对账。
- 大输出 >16KB 计数分支的现网 tool-result 抽查计数为 0（无可读样本），分支代码按 `stat -c %s` 实现但未做真数据触发；风险等级低（仅观察输出，不阻断）。
- 工作树内 `git status --short` 另见并行 S-unit 对 references/ 的修改，非本 S-unit 触碰；本 S-unit 只新增上述脚本文件。
