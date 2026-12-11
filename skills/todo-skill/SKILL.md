---
name: todo-skill
description: 将用户大目标拆解为结构化步骤，用 Agent 拆解 + 原生 Task 执行 + JSON 持久化同步逐项推进；用户说"任务拆解/规划并执行/todo-skill/检查 todo 进度"时触发。
model: haiku
---

# Todo Skill

## 目标

将复杂任务拆解为可执行步骤，逐条创建 Todo 推进执行，完成后清理自身 Todo。

## 触发条件

"todo-skill"、"规划执行"、"任务拆解"、"plan and execute"、"break down and execute"

## 用法

- `用 todo-skill 规划并执行 [大任务]`
- `帮我拆解这个任务`
- `检查 todo-skill 进度`

## 工具

| 工具 | 用途 |
|------|------|
| `tools/cli_todo-manager.ts <cmd> [args]` | 持久化任务管理（TS CLI；前置=node ≥22.6 或 bun，见下） |
| `session-kv set/get/del` | 存储/读取/删除计划 |
| `Agent(description=..., prompt=..., subagent_type="general-purpose")` | 任务拆解 |
| `TaskCreate(subject=..., description=...)` | 创建原生 Todo |
| `TaskUpdate(taskId=..., status=...)` | 推进 Todo 状态 |

> 路径说明：`tools/<cmd>.ts` 为技能目录相对路径；已安装时解析基准 = `<宿主 skills 根>/todo-skill/tools/`（如 `~/.zcode/skills/todo-skill/tools/`），cwd≠技能目录时须带全路径调用。
>
> 运行器降级链：`node --experimental-strip-types tools/cli_todo-manager.ts …`（node ≥22.6）→ `bun tools/cli_todo-manager.ts …` → 均不可用则改用 `python3 ../task-planner/scripts/todoctl.py`（同语义待办 CLI），并在交付总结登记「已降级到 todoctl.py」。

## 工作流

### Step 1: 创建计划骨架 [M]

```bash
# TS 运行器按降级链选一个：node --experimental-strip-types（≥22.6）/ bun / 降级 todoctl.py
node --experimental-strip-types tools/cli_todo-manager.ts plan --goal "<用户目标>" --max_steps 10 \
  || bun tools/cli_todo-manager.ts plan --goal "<用户目标>" --max_steps 10 \
  || { echo "TS 运行器不可用 → 降级 todoctl.py 维护待办"; python3 ../task-planner/scripts/todoctl.py list; }
```

记录返回的 JSON，确认 `steps` 数组为空（后续由 Agent 填充）。

### Step 2: 任务拆解（Agent） [A]

启动 Agent 子代理，传入用户目标和计划骨架，要求输出结构化 JSON：

```json
{
  "steps": [
    {"id": 1, "title": "步骤标题", "description": "详细描述", "priority": "High|Medium|Low", "depends_on": []},
    ...
  ]
}
```

约束：
- `steps` 数组按执行顺序排列
- `depends_on` 为前置步骤 id 数组，无前驱则为 `[]`
- 每个步骤的 `description` 必须包含可操作的指令，禁止模糊描述
- 步骤总数不超过 `max_steps`

**可选思路**：
1. 思路 A：单 Agent 一次性拆解全量步骤，直接输出完整 `steps` 数组（适用场景：步骤数少（≤10）、依赖关系简单、无需分层细化时）
2. 思路 B：分阶段拆解——先由 Agent 输出高层里程碑，再逐个里程碑展开为可执行步骤（适用场景：任务庞大或边界模糊、单次拆解易遗漏或粒度失当时）

### Step 3: 存储计划 [M]

将 Agent 返回的完整 JSON 通过 session-kv 存储（session-kv 不可用 → 写 plan 到 `tools/store.json` 的 `plan` 字段并在交付总结注明「计划仅存本地 store」）：

```
session-kv set todo-plan '{"steps": [...], "goal": "..."}'
```

### Step 4: 创建 Todo 列表 [M]

对每个步骤，用 TaskCreate 创建带 `[todo-skill]` 前缀的 Todo：

```
TaskCreate(subject="[todo-skill] 步骤N: <title>", description="<description>")
```

### Step 5a: 逐个执行（状态翻转与持久化） [M]

对每个 pending 的 Todo 依次执行状态翻转与持久化：

1. `TaskUpdate(taskId=<id>, status="in_progress")`
2. 执行步骤并收集完成证据（产物路径/命令输出/验证结果，至少一项可复核）
3. 仅在具备完成证据时：`TaskUpdate(taskId=<id>, status="completed")`
4. 同步到持久化管理器：`tools/cli_todo-manager.ts update --index N --status completed`（运行器同降级链）

**双写一致性**：先写持久管理器、成功后再 `TaskUpdate`；持久管理器失败 → 不翻转 Todo 状态并记 `todo-error-<N>`；两者不一致时以持久层 `tools/store.json` 为准，并在交付总结列出差异行。

如果某步骤执行失败：
- 保持 Todo 状态为 `in_progress`
- 记录错误到 session-kv：`session-kv set todo-error-<N> '{"step":N,"reason":"<失败原因>","action":"<失败动作/命令>","time":"<ISO8601>"}'`
- 尝试重试一次；重试仍失败时标记 `blocked` 并留痕（session-kv 保留失败原因/步骤/时间，Todo 描述或备注注明阻塞点），不得标记 `completed`
- `completed` 必须有完成证据；无证据不得声称完成，也不得标记 `completed`

### Step 5b: 逐个执行（执行步骤操作） [A]

按每个步骤的 `description` 执行对应操作（执行策略需按步骤性质判断）。

**每步最小完成判据（缺一不可）**：
- **执行证据**：实际执行了该步骤描述的动作（命令/工具调用/编辑记录）。
- **产物证据**：产生可观察的产出（文件变更、命令输出、生成对象等）。
- **验证证据**：对产出做了最小验证（Read 复核、命令 exit code、预期字段/内容存在）。
- 三项证据齐备才可进入 Step 5a 的 `completed` 状态翻转；任一缺失保持 `in_progress` 或标记 `blocked`，不得假完成。

**可选思路**：
1. 思路 A：直接顺序执行——按 description 逐条完成操作，不调整顺序（适用场景：步骤独立、顺序确定、无需协调时）
2. 思路 B：先评估依赖再执行——识别步骤间依赖/可并行项，调整执行顺序或合并执行（适用场景：步骤存在前后依赖或可合并执行时）

### Step 6: 清理 [M]

将本技能创建且**已具备完成证据**的 `[todo-skill]` Todo 标记 completed；`blocked` 条目保留原状态并输出阻塞清单（清单含步骤号/原因/下一步），禁改 completed，禁以「清理」为由抹掉失败状态。清理动作 = 完成后从列表移除，不是伪造完成。

## 约束

| 禁止项（可判定） | 正确替代 |
|---|---|
| 用非中文与用户沟通 | 全程中文沟通 |
| 创建 subject 不以 `[todo-skill]` 开头的 Todo | 统一前缀 `[todo-skill]`，便于清理时按前缀识别自身条目 |
| 修改或删除非本技能创建的 Todo | 只动 `[todo-skill]` 前缀条目；他人 Todo 只读引用（需变更则报告用户） |
| 步骤间并行执行（删依赖、跳序） | 严格按 `steps` 顺序串行；确有可并行项则先回 Step 2 重排 `depends_on` 再串行推进 |
| 无完成证据即标 `completed`（含 Step 6 清理时） | 保持 `in_progress` 或标 `blocked` 并输出阻塞清单 |

## 交付前必要步骤（P0，Rule 120）

产出交付前按 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 目标文件/数据当前全文，禁凭记忆/旧副本作业。
2. [M] 产出回读：Read 本次产出实物，逐条比对预期结果。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）+ 引用面 + 多副本 diff 零差异。
4. [M] 验证实跑：`bash tools/selftest-cli-todo-manager.sh`（静态契约 7 例；有 node/bun 时再实跑一次 `plan` 子命令），贴 `=== TOTAL: PASS=7 FAIL=0 ===`；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引/登记同步落盘，禁只执行不记录。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
