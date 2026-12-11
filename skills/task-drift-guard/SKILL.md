---
name: task-drift-guard
description: 定期检测任务执行是否偏离原始计划/用户指令，生成漂移报告并要求停止确认。当用户说"检查漂移"、"漂移检测"、"对齐检查"、"task drift guard"、"检查任务偏移"、"这个任务和计划一致吗"、任务执行了 5+ 步工具调用后需要回读计划时触发。也适用于：用户感觉任务跑偏了、任务卡住反复修同一问题、完成一个 Todo 条目后需要定期对齐、切换模块或文件前需确认未越界。
model: haiku
---

# Task Drift Guard

只读漂移检测。不修改任何文件，发现偏差后 STOP 并报告，等用户决策。

> 操作面通用禁令（三联：禁止项/为何错/正确替代）→ 详见 `../task-planner/references/review-prohibitions.md`；触发：执行门控、写文件、判废、放行或生成审查结论时 Read 该文件。

## 卫星路由：task-drift-guard

域=漂移检测与偏移留痕。规则全文见 `references/critical-rules-drift.md`（Rule 11,15,61,64 含 64.8 迭代对齐回顾）；触发：涉及漂移检测/偏移检查/漂移纠正/偏移留痕/节奏化提醒/迭代对齐回顾时 Read 该文件；关键词：critical-rules-drift Rule11 Rule15 Rule61 Rule64 漂移检测 偏移留痕 迭代对齐回顾。

## 触发条件（命中任一即调用）

1. 连续 ≥3 次工具调用后未回读计划
2. 完成 Todo 条目后 / 切换模块/文件前
3. 用户反馈同一问题 ≥2 次
4. 执行超过 10 分钟无阶段性产出
5. 用户明确说"检查漂移"等关键词
6. 多轮审查/方案修订循环每满 2 轮（2026-12-10 task-drift-recall；plan mode 计划稿循环适用，计划源=用户原话锚）

## 执行步骤

### Step 1: 找计划源 [M]

| 线索 | 计划源 |
|------|--------|
| `plans/<当前目录>/task_plan.md` / `plan-state.json` 存在 | 读它 |
| `<当前目录>/user-session-log.md` 存在 | 读它（原话锚，append-only） |
| 外部体系显式传入计划源指针（路径+格式） | 读它（开放标签，机制零写死域类型） |
| 无以上线索但有明确用户指令 | 以 uslog/会话内用户原话逐字为锚 |

**无计划源 → 输出 WARNING 后 STOP。**

### Step 2: 读取计划，提取信息 [M]

只读。提取：目标（Goal）、VC 条目、执行范围限制、当前 Phase。
**权威检索（Rule 80.12）**：执行 `python3 ../authority-ledger/scripts/authorityctl.py brief`（或 `search --query <关键词>`）；若有 active 条目覆盖当前方向，Step 4 判定必须以条目为基准。脚本或 python3 缺失 → 跳过本步并在报告首行写「权威检索不可用：<原因>」，禁把缺失当「无冲突」静默通过。

**原话锚提取（迭代对齐回顾，2026-12-10 task-drift-recall）**：三级链①`<plan-dir>/user-session-log.md` 逐字原话（append-only）；②uslog 未建但计划目录已建（按需档）→ 本轮先补建并按 append-only 回填已引原话，再判定；③plan mode/计划目录未建 → 逐字引用会话内用户消息原文（禁转述），计划目录建立后立即回填 uslog。**上述补建/回填是本技能只读契约的唯一许可写入例外（见铁律 :78），并须按 Rule 64.1 同步留偏移检查三痕迹。**

### Step 3: 获取当前状态证据 [M]

```bash
git status --short && git diff --stat
TaskList  # 无该工具则用 TodoRead / 计划文件「原生 Todo」段替代
```

> 降级：TaskList 与 TodoRead 均不可用 → 用 `plan-state.json` 的 todo 段 + `task_plan.md` 勾选表替代；三者皆无 → 报告标注「Todo 面未验证」，不得默认「无 Todo」。

结合会话上下文回顾已做操作。

### Step 4: 比对，判态 [A]

| 状态 | 判定条件（可用 git/命令输出核对） | 动作 |
|------|------|------|
| ✅ ALIGNED | `git status --short` 无计划外路径，且已动工项逐条对得上 VC 条目，关键路径未跳过 | 继续 |
| ⚠️ DRIFT | 任一命中：出现计划外路径但尚未产生交付性改动 / 已动工项与某 VC 描述不符 / 某 VC 未被本轮覆盖 | 询问用户（纠正/继续/STOP） |
| 🔴 BLOCKED | 关键路径（Phase 前置门或 VC 主链）被跳过，且已产生交付性改动 | STOP 等决策 |
| 🔴 BLOCKED（authority 冲突） | `authorityctl.py search --query <关键词>` 命中 active 条目且与当前方向冲突（如项目定位被改变） | STOP，引用条目 ID，等用户裁决 |

漂移判定三原则（任一命中）：改计划外文件 / 做的事与 VC 不符 / 跳过关键路径做低优先级。

### Step 5: 输出报告（不写文件） [M]

模板见本技能根 `EXAMPLES.md`（报告结构 + 三态示例）。用 markdown 直接输出，不写目标项目文件（Rule 64.1 三痕迹例外见铁律 :78）。

### Step 6: 按结果行动 [A]

- ✅ → 继续
- ⚠️ → 问用户：纠正/继续/STOP
- 🔴 → STOP 所有写入，等用户决策

## 🔴 铁律（违反即终止）

### 铁律 1：只读边界
- 只读=不改**目标项目**文件、不写目标项目日志、不 commit；**唯一许可写入例外**：①按 Rule 64.1 写偏移检查三痕迹（`<plan-dir>/subagent-state/` 检查点、`ledger-append.sh drift_check` 事件、`task_plan.md` Drift Log 行）②按 :44 补建/回填 `user-session-log.md`。除此以外任何写操作均违反本技能只读契约。
### 铁律 2：证据优先
- 证据优先：结论必须来自 `git diff`/Read/TaskList 输出，不用推测
### 铁律 3：范围最小化
- 范围最小化：只检查当前任务的 VC 条目，不扫描全项目
### 铁律 4：权威优先
- 权威优先：与 authority active 条目冲突即 BLOCKED，禁自行改定位

**检查点（R6 豁免登记）**：本技能只读且无跨会话状态，不设检查点文件（S78 豁免表「纯只读查询 skill」）；需留证时由主进程按 Rule 64.1 落三痕迹。

**红旗（出现即 STOP 自查）**：「就顺手改一行不算写」「没计划源也能凭印象比」「上次没事这次也不会有事」「三痕迹回头补」——命中任一=违规征兆，停手报告。

## 子代理消费模式（task-v146 — 双载体说明）
- task-planner 管理的执行流程中，本技能的检测动作由 `drift-checker` 伴随 agent 承载（SOP 同源：计划源→Goal/VC 提取→状态证据→三态判定），派发契约与处置链见本技能 `references/critical-rules-drift.md` Rule 61（原核心 critical-rules.md 已按域迁出，历史原文 V1.0 tag 可查）
- 本 skill 保留为交互/独立场景直用载体（无 task-planner 计划管理上下文时）；三态判定（ALIGNED/DRIFT/BLOCKED）与处置链两载体语义一致，一致性由 `scripts/selftest-drift-check-subagent.sh` 守护

## 交付前必要步骤（P0，Rule 120）

本技能为规则/卫星型（无独立产物），执行或引用本技能后按 5 步收口，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 计划/被改文件当前全文，禁凭记忆作业。
2. [M] 产出回读：Read 改动实物逐条核对。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）零丢弃。
4. [M] 验证实跑：`bash scripts/selftest-drift-enforcement.sh`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引同步。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
