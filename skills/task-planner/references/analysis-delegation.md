# 分析委派方法论与类别→技能注册表（Rule 126 配套）

> 触发：根因/方案/调研/提案/审查类思考工作需委派子代理，或需在子代理中启用某技能时；关键词：分析委派 Read-escort brainstorming headless 伴飞 类别注册表
> 定位：Rule 126 的机制载体——方法论 + 开放注册表 + 契约。零新 config 键、零新机器门、不新增 hook；与 Rule 59.2（伴飞注入）、59.3（执行前技能扫描）、21.6.5（伴飞映射表）互认，复用既有派发链，禁形成第二套口径。

## 1. 方法论（What + Why）

| 环节 | What（做什么） | Why（为什么） |
|------|---------------|--------------|
| ① 识别类别 | 把思考型工作归入根因/方案/调研/提案/审查之一 | 类别驱动选体与回执格式，防止「分析」成为无法验收的黑盒 |
| ② 注册表查技能 | 先查 §2 表取默认技能与绝对路径；未命中才全池扫描（59.3） | 库表命中=直接引用，避免每次重扫描 200+ 技能 |
| ③ Read-escort 注入 | 任务书写 `skill_read_path` 绝对路径 + 首动作 Read（59.2） | 子代理 Skill() 名称解析实测失败，Read 是全 agent 可泛化通道 |
| ④ headless 执行 | 技能方法论生效，交互动作跳过，产出 2-3 方案+权衡+推荐+反例 | 隔离子代理无法等待用户输入；审批必须上移父进程 |
| ⑤ 证据回执 | ≤10 行摘要 + ≥1 证据锚 + checkpoint 路径 | 主上下文稀缺，只收结论不收分析链（宪法 §一） |
| ⑥ A1 登记 | `[analysis-delegation:PASS|N/A]` + `analysis-delegation.json` | 派没派、读了哪个技能须可机器对账，禁口述 |

## 2. 类别 → 技能注册表（开放表，机制零写死）

> 表中技能/路径均为**项目侧声明实例**而非机制硬编码：新增或替换类别/技能只加改本表行，不动 Rule 126、不动脚本、不动 config。`skill_read_path` 必须是派发时 `test -f` 通过的绝对路径（下表为部署位实例；源码位=`<repo>/skills/<name>/SKILL.md`）。

| 类别 | 默认技能 | 伴飞绝对路径（部署位实例） | 接收执行体 | 回执必含 | 备注 |
|------|---------|---------------------------|-----------|---------|------|
| 根因 | systematic-debugging | `/<skills-root>/systematic-debugging/SKILL.md` | debugger / executor | 主断点 + 复现命令 + 排除项 | 单点根因优先 Code Assistant 小改，不派 |
| 方案 | brainstorming | `/<skills-root>/brainstorming/SKILL.md` | analysis-brainstormer（D1/D3 登记；源码已落 companion/agents，部署位待部署） | 2-3 方案 + 权衡 + 推荐 + 反例 | 本表唯一 headless 交互跳过项（§6） |
| 调研 | research-assistant | `/<skills-root>/research-assistant/SKILL.md` | research-assistant(skill) / web-search-agent(agent) | 来源锚 + 通道清单 + 未探索区 | skill 非 agent，双列标注（agent-coverage B3）；轻量调研(简单调研)同属 research 类,不因简单豁免派发(Rule 131 成本纪律:主进程=大模型档,直做=数倍 flash 成本) |
| 调研（路由） | plan-research-router | `/<skills-root>/plan-research-router/SKILL.md` | plan-research-router | 反推诿判定 + 通道降级证据 | 调研通道选择场景 |
| 提案 | brainstorming | `/<skills-root>/brainstorming/SKILL.md` | analysis-brainstormer / plan-writer | 推荐方案 + 反例 + 待父审批项 | 方案落文档前必须父进程转呈用户 |
| 审查 | code-quality-review | `/<skills-root>/code-quality-review/SKILL.md` | code-reviewer / general-review | 问题清单 + 证据行 + 严重度 | 只审查不改；修由父进程另派执行体 |
| 审查（对齐） | alignment-review | `/<skills-root>/alignment-review/SKILL.md` | alignment-review | 四族对齐结论 + 漂移锚 | 跨载体一致性场景 |

判据命令（先设 `SKILLS_ROOT=<当前宿主 skills 根>`）：`test -f "$SKILLS_ROOT/brainstorming/SKILL.md" && test -f "$SKILLS_ROOT/systematic-debugging/SKILL.md" && echo REGISTRY_PATHS_OK`

## 3. Read-escort 契约（默认通道）

- **3.1 注入格式（What/Why）**：任务书 §2「伴飞技能」写 `技能名` + `skill_read_path:<绝对路径>` + `子代理首动作：Read 该路径对齐方法论后再执行本任务`。What=路径随任务书到达子代理；Why=22.4 九字段无技能字段且多数子代理无 Skill 工具（59.2 实证）。
- **3.2 重型技能降级**：SKILL.md >300 行或含多 variant 时，主进程提炼 ≤20 行要点内联并附全文路径供按需回读，禁要求通读（59.2 / R3 上下文叠加）。
- **3.3 Skill() 例外**：仅当**本会话**对目标子代理实测 `Skill(<name>)` 成功并留下输出证据时才允许；失败即回退 3.1，禁把一次成功泛化为「子代理普遍可用」，禁为让 Skill() 生效去改 agent 定义（保护区，须显式授权）。
- **3.4 证据要求**：回执必须引用所读 SKILL.md 的路径 + 至少一处对齐点（行号或原句片段）；无引用按 Rule 126.6 判 FAIL。
- 判据命令：`grep -nF 'skill_read_path' skills/task-planner/references/analysis-delegation.md && grep -nF '首动作 Read' skills/task-planner/templates/subagent_dispatch.md`

## 4. 派发 prompt 六段式

> 六段式是对既有 `templates/subagent_dispatch.md` 九字段的**分析类取值约定**，不替代九字段、不新增字段；§1/§2/§4/§5/§7/§8 照填。

| 段 | 名称 | 必含字段 | 既有锚 |
|----|------|---------|--------|
| 1 | 身份与类型 | `subagent_type`/model/任务 ID、`[analysis-delegation]` 标记 | Rule 52 / agent-coverage.md:29 |
| 2 | 目标与范围 | 一句话目标、输入清单、Scope 禁改清单 | 22.4 §1/§4 |
| 3 | Read-escort 注入 | `skill_read_path` 绝对路径、首动作 Read、重型技能要点 | 59.2 / 21.6.5 |
| 4 | 材料与证据源 | 四文件绝对路径、类别与证据锚、既定项台账（如有） | 22.4a / 122.4 |
| 5 | headless 契约与回执 | 2-3 方案+权衡+推荐+反例，≤10 行摘要，禁问用户/禁获批前实现 | Rule 126.3 / §6 |
| 6 | 验收与写隔离 | checkpoint 路径、`findings.md` 追加位、8 字段返回、禁改计划三文件 | 22.4b / 22.8 |

填好的骨架（方案类示例，实测前不得替换 `skill_read_path` 为 Skill() 调用）：

> 路径占位符 `/<skills-root>` = 派发时由主进程按当前宿主 skills 根解析出的绝对路径。原 `/home/terry/...` 写死宿主目录，装到其它宿主即失效；skill 文本禁写死任何宿主专属目录。可重放命令中先设置 `SKILLS_ROOT=<当前宿主 skills 根>`，再用 `$SKILLS_ROOT` 引用。

```text
[analysis-delegation] 单元 S2-方案分析（subagent_type: analysis-brainstormer；未部署则 executor/sonnet-1 兜底并登记）
1. 目标：为「是否把分析委派做成默认派发」给出 2-3 个可行方案并推荐一个；不做实现。
2. 输入/范围：只读 <plan-dir>/task_plan.md、findings.md；只写 <plan-dir>/subagent-state/02-analysis.md 与 findings.md 的 【sub:02-analysis】 追加段。
3. 伴飞技能：brainstorming；skill_read_path: /<skills-root>/brainstorming/SKILL.md；首动作：Read 该路径对齐方法论后再执行本任务（160 行，可全文读）。
4. 证据源：Rule 126（`../../task-dispatch/references/critical-rules-dispatch-part05.md`）、用户原话锚 <plan-dir>/user-session-log.md；既定项 locked_decisions（如有）逐条禁改。
5. headless：方法论生效；禁逐问用户、禁逐段等批准、禁写 spec 后等复核、禁调用 writing-plans；回执 ≤10 行含方案/权衡/推荐/反例。
6. 验收：checkpoint 落 02-analysis.md；返回 8 字段（status/acceptance/files/evidence/checkpoint/findings_written/blockers/confidence）；无回执路径或首动作 Read 证据=FAIL。
```

## 5. 探针证据（实证记录，来源标注）

> **来源与时点**：本任务派发材料（task-analysis-delegation-20261203, 2026-12-03）记录的实测结论；本文件落地时**未重放** Skill() 探针，属派发材料提供的二手实证，不冒充本子任务一手观测。

| 探针 | 输入 | 观测输出 | 结论 |
|------|------|---------|------|
| A：子代理内 Skill() | `Skill("brainstorming")` | `Skill name is ambiguous for subagent` | 名称解析失败 → 禁设为默认 |
| B：Read-escort | 任务书给 `/<skills-root>/brainstorming/SKILL.md` + 首动作 Read | Read 返回 SKILL.md 正文，子代理据其产出结构化方案 | 可行 → 设为默认 |

可重放判据（先设 `SKILLS_ROOT=<当前宿主 skills 根>`；只验证路径与内容面，Skill() 行为须在真实子代理会话复现）：`test -f "$SKILLS_ROOT/brainstorming/SKILL.md" && grep -nE 'ask questions|get user approval' "$SKILLS_ROOT/brainstorming/SKILL.md" | head -3`

## 6. headless 契约（brainstorming → 分析回执）

> 事实锚：`/<skills-root>/brainstorming/SKILL.md:11`（逐问用户）、`:14`（获批前禁实现）、`:29`（分段等批准）、`:32-33`（spec 复核后转 writing-plans）。

| brainstorming 原动作 | headless 处置 | Why |
|--------------------|--------------|-----|
| 探索项目上下文 | 保留 | 无输入就没有方案 |
| 逐问用户澄清 | 跳过；用任务书已给的目标/约束/证据锚替代 | 子代理无法等待用户输入 |
| 提出 2-3 方案 + 权衡 | 保留 | 方法论核心，防单点方案拍脑袋 |
| 逐段呈设计等批准 | 跳过；作为回执一次性交父进程 | 审批上移，避免挂起 |
| 推荐 + 反例 | 保留 | 可证伪，防推荐无边界 |
| 写 spec 后等复核 / 转 writing-plans | 跳过 | 实现动作由父进程按 Rule 25/59 门控 |

回执模板（≤10 行）：`方案A/B/C 各一行 → 权衡一行 → 推荐一行 → 反例一行 → 证据锚一行 → 待父审批项一行`。

## 7. A1 登记数据契约

> What：登记字段统一取计划 `output_examples` EX-A 的字段集合（`class`/`executor`/`skill`/`skill_read_path`/`first_action`/`mode`/`result_ref`/`status`），JSON 数组每条一对象；Why=**与计划 output_examples EX-A 单一事实源对齐（2026-12-03 task-analysis-delegation-20261203）**，消除第二套字段口径；禁止同义改写字段名。

真实填充一条（EX-A 同款）：

```json
[
  {
    "class": "root-cause-analysis",
    "executor": "analysis-brainstormer",
    "skill": "brainstorming",
    "skill_read_path": "/<skills-root>/brainstorming/SKILL.md",
    "first_action": "Read(skill_read_path)",
    "mode": "headless",
    "result_ref": "plans/task-analysis-delegation-20261203/analysis-brainstorm.md",
    "status": "accepted"
  }
]
```

占位模板（新计划复制后逐字段替换；`first_action` 固定为 `Read(skill_read_path)`）：

```json
[
  {
    "class": "<root-cause-analysis|research|proposal|review>",
    "executor": "<agent-type>",
    "skill": "<skill-name|none>",
    "skill_read_path": "<SKILL.md 绝对路径|none>",
    "first_action": "Read(skill_read_path)",
    "mode": "<headless|interactive>",
    "result_ref": "<产出文件路径>",
    "status": "<accepted|rejected>"
  }
]
```

判据命令：`python3 -m json.tool <plan-dir>/analysis-delegation.json >/dev/null` + `python3 -c 'import json;d=json.load(open("<plan-dir>/analysis-delegation.json"));assert all(all(x.get(k) for k in ("skill_read_path","first_action","result_ref")) for x in d)'` + `grep -nF '[analysis-delegation:PASS]' <plan-dir>/findings.md`

## 8. 反作弊与存量兼容

- 无回执路径、无首动作 Read 证据 → `[analysis-delegation:FAIL]`，等同未委派（Rule 126.6）；禁主进程代写回执或事后补路径。
- N/A 必须附理由（如「任务为纯机械搬运，无思考型决策」）；禁无理由 N/A 冒领豁免。
- 存量计划无 `[analysis-delegation:*]` 锚、无 JSON → fail-open 放行、不追溯判违规（对齐 Rule 125 存量兼容口径）。
- 子代理自报 PASS 不作证据；主进程必须 Read 回执路径复核（Rule 25.4/103.6/120.1）。
- Rule 131 豁免同口径:豁免标志/预算声明缺 findings 登记或理由 <10 字 = FAIL(check-research-budget.sh receipt 判定)

## 9. 通用面三问自检表

| 问 | 判据 | 结论 | 证据 |
|----|------|------|------|
| ① 换项目/源类型机制还成立吗 | §2 表为开放声明实例；机制不写死 brainstorming；`skill_read_path` 由派发时绝对路径注入 | 成立 | 本表 + Rule 126.5 |
| ② 与既有消费链互认吗 | 复用 59.2 伴飞字段 / 59.3 扫描 / 21.6.5 映射表；零新门、零新 config 键 | 成立 | §1 ③④ + §3.1 |
| ③ 部署位形态实测过吗 | 伴飞路径用 `/<skills-root>` 占位符指向当前宿主 skills 根，`test -f` 判据在部署位可跑 | 成立（历史实测在 zcode 宿主 `test -f` 验证表内路径；换宿主按 `SKILLS_ROOT` 重设即可） | §2 判据命令 |

## 10. 主进程调研预算与双阈值口径（Rule 131 配套）

> 定位与时点：2026-12-05 task-research-budget-gate-20261205 增补。Rule 126 管「分析类委派」，本节管「主进程直做调研」的成本与上下文预算；两者正交互认，禁形成第二套派发口径。What=词表命中且执行体为主进程时按本节计数；Why=主进程=大模型档，直做调研=数倍 flash 成本，且大输出直灌主上下文。子代理调用跳过主进程计数，只回收 ≤10 行结论。

### 10.1 双阈值判据表

| 类别 | 计数对象 | 阈值 | 判定 |
|------|---------|------|------|
| scan | Grep / Glob / WebSearch / WebFetch | 累计 ≤3 | 第 4 次起 PreToolUse 阻断（rc2），必须改派低档子代理 |
| Read | 非白名单文件 | 累计 ≤10 | 第 11 次起阻断；白名单路径不计数 |
| 累计口径 | 同任务（task_id）全程 | scan/read 各自累计 | 禁拆分多轮或多个子任务规避；拆分仍按累计判，阈值不重置 |

### 10.2 白名单清单（开放声明，机制零写死）

- 计划罗盘 8 文件：`task_plan.md`、`findings.md`、`progress.md`、`verification.md`、`knowledge-brief.md`、`user-session-log.md`、`plan-state.json`、`notepad-learnings.md`（按文件名匹配，路径随计划目录注入）。
- 路径片段白名单：含 `/subagent-state/`、`/plans/`、`/.zcode/`、`/.research-budget-side/` 的 Read 不计数（回执/计划/状态面，非调研面）。
- 新增白名单项只改本节清单并同步 `check-research-budget.sh` 内置白名单；机制不写死具体项目路径。

### 10.3 豁免登记格式与反作弊

- 单点查询（路径已知 ≤3 文件、单轮）为主进程直做调研的唯一豁免：须**同时**写豁免标志 `<plan-dir>/.research-budget-side/<sid>.exempt`（内容含理由 ≥10 字）与 findings 行 `[research-budget:N/A] <理由>`。
- 计划侧预算声明示例：`- **Research budget:** scan<=3 read<=10;[research-budget:N/A] 单点查询:路径已知3文件单轮,scan 0 次`。
- 反作弊：无登记豁免 = FAIL；豁免标志缺 findings 登记或理由 <10 字 = FAIL（`check-research-budget.sh` receipt 判定）；拆分规避按同任务累计判，不按单次轮次重置。

### 10.4 开放调研词表（权威源 = 本节）

> 机制零写死：权威表在本节，`check-research-budget.sh` 内置同表仅作运行副本，脚本注释声明权威源在此；新词只加本表并同步脚本内置表，不改 Rule 131 正文。

开放增行词表：`调研|盘点|扫描|搜索|摸底|查资料|资料收集|research|sweep|investigate|检索|梳理现状|摸清|探查`。词表命中即触发本节计数；「简单调研/轻量调研」不因简单而豁免（见 §2 备注）。

### 10.5 计数状态文件规范

| 场景 | 路径 | 内容 |
|------|------|------|
| 有活跃计划 | `<plan-dir>/.research-budget-side/<sid>.json` | scan/read 计数，按 task_id + sid 累计 |
| 无活跃计划 fallback | `/tmp/task-planner-research-budget-<sid>.json` | 同字段，仅临时兜底；计划出现后迁回 plan-dir |
| 豁免标志 | `<plan-dir>/.research-budget-side/<sid>.exempt`（与计数文件同目录） | 理由 ≥10 字，与 findings 的 `[research-budget:N/A]` 行配对 |

### 10.6 判例锚与互认声明

- 判例锚 `sess_2dddfbb0`（2026-12-05，StoryLab `task-research-first-rootfix-001`）：主进程把轻量调研按单点查询连续直做，101 次 GLM-5.4 请求 / 6.4MB，大输出 16–58KB 直灌主上下文；双阈值门 + 事后审计两层可回放该形态。判例只作判别载体，案例细节不写死进机制。
- 与 Rule 126 分析类委派（A1 登记）互认：`analysis-delegation.json` 调研类 PASS 条目须有 `subagent-state/` 检查点实存（B2 对账）；无检查点按 Rule 126.6 FAIL，不因本节豁免放行。
- 与 [context-pressure]（drift-rhythm 节拍提示，posttooluse）正交分工零双口径：本节管调研预算计数/阻断，context-pressure 管上下文压力节拍提示；本节不新增 hook/matcher 之外的注册面（复用既有 pretool/plan/posttool 链）。

### 10.7 通用面三问自检表

| 问 | 判据 | 结论 | 证据 |
|----|------|------|------|
| ① 换项目/源类型机制还成立吗 | 词表/白名单/阈值均为本节开放声明，案例细节不写死；换项目只增行 | 成立 | §10.2 / §10.4 |
| ② 与 126/context-pressure/59.2 互认吗 | 调研类 PASS 走 A1 + B2 对账；节拍提示正交；伴飞 Read-escort 仍走 §3 | 成立 | §10.6 + §1 ③④ |
| ③ 部署位形态实测过吗 | 本节随 SKILL 引用在全量/薄壳/软链三态部署，`check-research-budget.sh` 部署位可跑（由 VC-5 实测） | 成立（部署位实测见 VC-5 回执） | §10.5 + 计划 VC-5 |
