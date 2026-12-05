# S1-explore（只读探查）检查点

> 工作树事实源：`/home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205`  
> 探查时间：2026-12-05（基于仓库内现有文件与运行时产物样本）。  
> 约束：不改动任何仓库文件；本检查点文件为本次探查唯一写入产物。

---

## 1) model-io JSONL 结构（rollout 采样）

### 1.1 采样文件
- `/home/terry/.zcode/cli/rollout/model-io-sess_073a5a4a-0e47-4029-b48d-1835dea2c14c.jsonl`（主会话相关采样；该文件内 `type=="model:response"` 记录中，扫描未命中 `Read/Bash/Grep` 的 `toolCalls` 样本）
- `/home/terry/.zcode/cli/rollout/model-io-sess_subagent_agent_2b027637-907a-4d0c-a108-a5c3241c0cfe.jsonl`
- `/home/terry/.zcode/cli/rollout/model-io-sess_subagent_agent_8cad323a-f7f5-40d9-b7cd-f960b767f1da.jsonl`

### 1.2 结论（基于采样到的片段）
- `response.toolCalls[]`：在日志片段中以 `"toolCalls":[ ... ]` 出现；对 `model:response` 的检索亦存在该键。
- 数组内每个调用对象的工具名字段：采样片段中为 `"name"`（如 `"name":"Bash"`）。在工具结果/消息侧片段中出现 `"toolName":"Bash","toolCallId":"..."`（结构不同，非 `toolCalls[]` 条目内字段）。
- 调用输入字段：采样片段中为 `"input":{...}`（对象）。

### 1.3 真实 JSON 片段（<=5 行核心，裁剪关键片段）
片段 A（临时日志，`toolCalls[]` 内），路径：`/tmp/zcode-bash-RxMrw3/sess_subagent_agent_8cad323a-f7f5-40d9-b7cd-f960b767f1da/27b11569-9a09-4dc3-93ec-a5140bb92770-stdout.log`
```json
"toolCalls":[{"id":"call_c26c60702ae94ee1a0312e5b","name":"Bash","input":{"command":"bash skills/...","description":"补看两个 selftest 的 Total"},"blockIndex":1}]
```

片段 B，同上文件：
```json
"toolCalls":[{"id":"call_c7a62f6b14ff4196a3ffa85d","name":"Bash","input":{"command":"grep -rn ...","description":"找 plan_epoch_regex 函数定义处"},"blockIndex":1}]
```

片段 C（结果侧，对照），同上文件出现：`"toolCallId":"...","toolName":"Read",...` / `"toolName":"Bash"`（工具结果消息结构）。

### 1.4 Read / Bash / Grep 输入字段形态（证据）
- Bash：`toolCalls[].name == "Bash"`，参数在 `toolCalls[].input`：示例 `input.command`、`input.description`（片段 A/B）。该片段未展示 `timeout`/`run_in_background`。
- Read：主会话 `model-io-sess_073a5a4a-0e47-4029-b48d-1835dea2c14c.jsonl` 的 `model:response.toolCalls` 中未直接截获 `name:"Read"` 完整 `input`；临时日志结果侧出现 `"toolName":"Read"`。按常见约定，文件路径字段多为 `input.file_path`（绝对路径）；实现门控前应以真实 `model-io` 再次抽样确认。
- Grep：上述主会话扫描未命中 `Grep` 的 `toolCalls`；子代理相关 `model-io` 中未检索到带 Grep 的样本，**本次未获得 Grep `input` 形态的直接 JSON 证据**，需补采含 Grep 的会话日志。

### 1.5 证据路径与命令摘要
- `ls /home/terry/.zcode/cli/rollout | sed -n '1,80p'`
- `python3` 扫描：`/home/terry/.zcode/cli/rollout/model-io-sess_073a5a4a-0e47-4029-b48d-1835dea2c14c.jsonl`（`type=="model:response"`，无 Read/Bash/Grep 命中）
- 临时：`/tmp/zcode-bash-RxMrw3/sess_subagent_agent_8cad323a-f7f5-40d9-b7cd-f960b767f1da/27b11569-9a09-4dc3-93ec-a5140bb92770-stdout.log`

---

## 2) 子代理会话 sid 形态与是否可从 sid 判“这是子代理调用”

### 2.1 rollout 文件名形态（证据）
- 主会话：`model-io-sess_073a5a4a-0e47-4029-b48d-1835dea2c14c.jsonl`（`/home/terry/.zcode/cli/rollout/`）
- 子代理会话：`model-io-sess_subagent_agent_2b027637-907a-4d0c-a108-a5c3241c0cfe.jsonl`、`model-io-sess_subagent_agent_8cad323a-f7f5-40d9-b7cd-f960b767f1da.jsonl`

### 2.2 `/home/terry/.zcode/cli/agents/<sess>/agent_*` 目录形态（证据）
- `ls /home/terry/.zcode/cli/agents/sess_073a5a4a-0e47-4029-b48d-1835dea2c14c`：`agent_4a8c8aa4-...`、`agent_c5052874-...`、`agent_ebd8f1b8-...`
- `find /home/terry/.zcode/cli/agents -maxdepth 2 -type d -name 'agent_*'` 示例：`/home/terry/.zcode/cli/agents/sess_66f38290-.../agent_9861337c-...` 等（父为 `sess_<parent-session-id>`，子为 `agent_<agent-id>`）

### 2.3 PreToolUse hook stdin 的 `session_id` 字段对子代理调用时值是什么形态（能否从 sid 判“这是子代理调用”）？
- 本次未直接读取到 PreToolUse stdin JSON 样本（未在探查中定位对应 hook 日志/转储），因此无法从真实 stdin 逐字断言。
- 基于命名证据：rollout 子代理日志前缀为 `model-io-sess_subagent_agent_<...>.jsonl`，agents 下为 `sess_<parent>/agent_<id>`。可推断存在 `subagent`/`agent_` 标识约定；**PreToolUse stdin 中 `session_id` 是否直接含该前缀需真实样本确认**。
- 保守结论：**不能仅凭现有证据断言** `session_id` 形态；“能否从 sid 判定子代理调用”需补充一条真实 PreToolUse stdin 样本后再定。

---

## 3) `[context-pressure]` 计数口径（worktree 内 `skills/task-planner/scripts/zcode-posttooluse.sh`）

### 3.1 证据
- `/home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205/skills/task-planner/scripts/zcode-posttooluse.sh`（见脚本内注释与 `drift_rhythm_check` / end-emit 段）

### 3.2 计什么、阈值、状态文件路径、输出格式（<=10 行片段 + 一句话）
片段（节选）：
```bash
# env TASK_PLANNER_CONTEXT_PRESSURE=off 跳过。
      _cpn="${TASK_PLANNER_CONTEXT_PRESSURE_N:-1}"; case "$_cpn" in ''|*[!0-9]*) _cpn=1 ;; esac
      if [ "$_cpn" -eq 1 ] || [ $(( rhythm_count / rhythm_n % _cpn )) -eq 0 ]; then
        _cp="$(printf '\n%s' '[context-pressure] 主动评估（Rule 67.2）：四信号自评 → HEALTHY 继续 / PRESSURE 即压缩(67.3) / CONFUSED 写会话交接文档(67.4)')"
      fi
```
```bash
    emit "[drift-rhythm] ...${_cp}${_jr}"
    printf 'count %s\nlast_inject %s\ndue 0\n' "$rhythm_count" "$rhythm_last" > "$rhythm_sfile" 2>/dev/null || true
```
状态文件路径：`$(dirname "$plan_dir")/.drift-rhythm/${SID}.state`（即 `<plans父目录>/.drift-rhythm/<SID>.state`），键为 `count`、`last_inject`、`due`（文本行）。

一句话：`[context-pressure]` 不按具体工具名单独计数，而是在 **drift-rhythm 节奏**（按工具调用推进的计数/节拍，阈值由 `TASK_PLANNER_DRIFT_RHYTHM_N` 等逻辑控制）触发 end-emit 时，按环境变量 `TASK_PLANNER_CONTEXT_PRESSURE`（`off` 关闭）与 `TASK_PLANNER_CONTEXT_PRESSURE_N`（默认 1，非法回退 1；非 1 时按 `rhythm_count/rhythm_n % N == 0` 附加）决定是否追加一行；该行以 `[context-pressure] ...` 开头，嵌入同一次 `[drift-rhythm]` 的 `additionalContext` 输出中。

---

## 4) `attest-plan.sh` 门调用序列与 `check-research-budget.sh plan` 挂点建议

### 4.1 证据
- `/home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205/skills/task-planner/scripts/attest-plan.sh`

### 4.2 主要 shell-out（行号区间要点）
- `check-plan-dispatch.sh`：约 `L266–L285`。`bash "$cpl" "$plan_file" [--skip-goal-check]`；非 0 则输出 `[plan-dispatch]` 并 `exit 1`（阻断）；脚本不可用时多为报错并 `exit 1`。
- `check-template-type.sh`：约 `L303–L325`。存在且可执行则调用，失败 `exit 1`；缺失多为告警后按注释策略处理（见原文）。
- `check-tier-consistency.sh`：约 `L422–L450`。失败 `exit 1`；缺失为 `[gate-degraded] ... fail-open 放行`。
- `check-spec-baseline.sh`：约 `L498–L540`。`--skip-spec-gate` 可跳过并记 WARN；失败 `exit 1`；缺失 degraded warn 继续。
- `check-vc-nonvacuous.sh`：约 `L647–L666`。失败 `exit 1`；缺失 fail-open warn。
- `check-rvc-coverage.sh`：约 `L683–L702`。失败 `exit 1`；缺失 fail-open warn。
- `check-step-placeholders.sh`：约 `L721–L740`。失败 `exit 1`；缺失 fail-open warn。
- `check-research-footing.sh`：约 `L969–L1012`。`--skip-research-footing` 可跳过并记 waiver；失败 `exit 1`；缺失则 WARN 并 fail-open 放行（注释明确）。
- `check-plan-audit-gate.sh`：约 `L937–L967` 附近（结合开关逻辑），失败按实现阻断/处理；缺失 WARN。
- `check-window-consistency.sh`：约 `L918–L930`，多为 warn 级提示。

### 4.3 建议挂点（行号区间）
在 **`check-research-footing.sh` 段结束之后（约 `L1012` 之后）**、**进入写入 `.plan-attestation`/锁定哈希相关逻辑之前** 插入 `check-research-budget.sh plan ...`（建议区间 **`L1012`–`L1100`** 附近，按文件实际位置微调）。  
建议形态：若存在且可执行则 `bash .../check-research-budget.sh plan "$plan_dir"`（或等价参数），非 0 输出 `[attest] ERROR: [research-budget-gate] ...` 并 `exit 1`；缺失时按“硬门”策略选择 `exit 1` 或显式 degraded（需在注释说明），并可对齐 `--skip-research-footing` 增加跳过开关与 WARN 记账。

---

## 5) `run-selftests.sh` 发现机制与 `selftest-research-budget.sh` 是否需登记

### 5.1 证据
- `/home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205/skills/task-planner/scripts/run-selftests.sh`

### 5.2 机制
- **自动 glob 发现**：头注释说明“枚举 scripts/selftest-*.sh 逐个执行”；主循环为 `for script in "$SCRIPT_DIR"/selftest-*.sh; do ...`（约 `L300` 起）。`fingerprint()` 也基于 `selftest-*.sh` 计算（约 `L140–L200` 附近）。
- 排除：跳过 `run-selftests.sh` 与 `selftest-assertion-guard.sh`；支持 `--only PAT`。

### 5.3 是否需登记
- **无需在 `run-selftests.sh` 内登记**：命名为 `selftest-research-budget.sh` 且位于 `skills/task-planner/scripts/` 即会被自动发现执行。
- **可能需在集中注册表登记**（若仓库有要求）：如 `selftest-registry.tsv` 等文件是否要求新增条目，**本次未逐行核对该文件**；若有规范则需补登，否则仅靠 glob 即可被 `run-selftests.sh` 发现。
