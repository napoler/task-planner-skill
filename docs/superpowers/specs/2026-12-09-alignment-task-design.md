# 独立对齐任务（alignment-task）— 设计规格

- 日期：2026-12-09
- 状态：设计已批准（用户当日二选裁决：①「独立对齐任务」②方案 A「独立 Skill 入口」③四节设计「批准，写 spec」）
- 范围：新增 1 个 Skill 包 + task-planner 入口接线；**不新增机器门 / config 键 / 锚点 / B 步骤**，不改 `alignment-review`
- 用户原话（12-09）：「/task-planner 修改完成任务后需要执行对齐任务，因为我发现当前执行后总是会导致一部分修改了一部分遗留缺陷，必须进行对齐」

## 1. 背景与证据（三次复发）

同一诉求第三次出现，前两次都补在"条款/护条款的门"上，没有补在"执行覆盖度"上：

| 时间 | 用户原话锚 | 实际补了什么 | 缺口 |
|---|---|---|---|
| 2026-11-04 | `plans/archive/task-dualqc-20261104/user-session-log.md:29`「每一轮修改之后都做同步审查……其中一部分修改完了，另一部分没有修改」 | 规则/模板条款 | 无执行覆盖校验 |
| 2026-11-23 | `plans/archive/task-align-mandatory-step-20261123/user-session-log.md:43`「有一部分修改了，一部分丢弃了……修改完成之后必须执行对齐」 | `ALIGN-ANCHOR GATE`（`skills/task-planner/scripts/lib/cc-main-gates.sh:2053-2078`）默认 enforce + 五部署位同步 | 门只 grep SKILL.md 四个文本锚，不查本次改动是否全同步 |
| 2026-11-25 | `docs/superpowers/specs/2026-11-25-task-cleanup-alignment-design.md:11`「todo 最后两步对齐以及清理 + task 模板一个板块」 | B17/B18 + 模板板块 + `[align-final]` 证据行 | 门只验证据字符串存在（`sync-todos.sh:490`），不验内容覆盖度 |
| 2026-12-09 | 本任务 | 本设计 | 补"独立对齐任务"执行入口 |

实测执行率：11-25 之后 56 个非归档任务，仅 6 个在门控读取面留下 `[align-final]`/`[cleanup-final]`，50 个完全没有；`progress.md` 中仅 4 个有标记。条款很稳（`ALIGN-ANCHOR GATE` 守着四个锚），执行是空的。

五类真实遗留面（取证代理从 5 个真实任务归纳）：① 规则改了但门/断言没跟上（4/5）② 源码改了但部署位没同步（3/5）③ 权威源改了但视图/引用没跟上（3/5）；次生=验证簿记空、Phase 状态与 outcome 矛盾、侧车残留。

假绿实证：`lib/verify.sh:90-99` 只比 SKILL.md 正文 MD5；改 methodology/scripts/templates 时它全绿不代表端点最新（对应 `plans/task-kit-align-spec2-20261208/user-session-log.md:96-100` 用户逐字「部署完成完全是虚假的」）。

## 2. 目标 / 非目标

**目标**：把"对齐"做成一个**独立、可调用、有产物**的任务，任何修改完成后必须跑一次，产出逐文件 × 四族的对齐报告；有 `open` 缺项不得出 outcome。

**非目标**（防范围蔓延）：
- 不新增机器门、config 键、锚点、B 步骤；不改 `config.json` / `builtin-steps.tsv` / `gate-schedule.tsv`。
- 不改 `alignment-review` 内容（十维审查已够用）。
- 不自动修复缺项——脚本只**推导与报告**，修由执行者/用户决定。
- 不绑定任何内容类型（小说/文章/skill 通用）；四族靠路径模式 + 字面扫描推导，零写死。
- 不直接改部署位；部署同步仍走既有 `install.sh` / `smart-merge-back.sh --deploy` 链路。

## 3. 方案选型

| 方案 | 做法 | 结论 |
|---|---|---|
| **A（采纳）** | 新增独立 Skill `alignment-task` 作为可执行入口，脚本做机械面 + SKILL.md 编排审查，产出对齐报告 | 贴合用户「独立对齐任务」，复用现成 `alignment-review`/Rule 103.6，不堆门 |
| B | task_plan 内置必选 Phase（`planctl.py` 渲染 + tier 白名单） | 改渲染链与 schema，且 mini 档豁免会让部分任务跳过——正是现存病灶 |
| C | 新增 agent 定义由 task-planner 派发 | agent 定义属保护区需显式授权；仍靠规则触发，回执落盘另接 |

## 4. 详细设计

### 4.1 组件边界（职责分离）

| 组件 | 职责 | 形态 |
|---|---|---|
| `skills/alignment-task/SKILL.md` | 编排面：触发契约 + 4 步流水线（跑脚本 → 调 `alignment-review` → 回写结论 → 追缺项） | Skill 入口，可执行逻辑外置 |
| `skills/alignment-task/scripts/alignment-task.py` | 机械面：变更集推导四族清单、部署位比对、字面/引用/断言扫描、产出报告骨架 | Python 3.8+ 标准库，无第三方依赖 |
| `skills/alignment-task/references/`（按需） | 四族推导规则与判据（引用 Rule 103.6 / `skill-step-baseline.md:13`） | 文本，指针化不复制条款 |
| 既有 `alignment-review` | 十维 LLM 审查，输出 `APPROVED` / `CHANGES_REQUESTED` | 不改；由 SKILL.md 编排调用 |

> 实现约束：Python 脚本**不能**直接调用 Agent 的 `Skill()` 工具，因此"调审查"必须由 SKILL.md 编排步骤完成；脚本只输出结构化清单与报告骨架，供审查步骤填写。

### 4.2 数据流

输入：`--plan-dir <path>`（必填）+ `--base <ref>`（可选）。基线解析优先级 = 显式 `--base` > 计划 B9 基线快照里的 `base_commit` > 显式报错要求补 `--base`；**禁止猜测基线或用全量 diff 冒充**。

```
git diff <base>..HEAD
  → 变更文件清单
  → 四族推导（字面 / 引用 / 部署镜像 / 断言）
  → 逐面核对（grep / md5 / diff -q）
  → alignment-report.md 骨架（逐文件 × 四族表 + 缺项清单，状态 open）
  → Skill("alignment-review") 审查 → APPROVED / CHANGES_REQUESTED
  → 回写结论 + 逐项处置（fixed / waived）
  → [align-final:PASS:<report-path>] 写进 progress（复用既有 B17 标记）
```

### 4.3 四族推导规则（通用，零写死）

沿用 Rule 103.6（`skills/task-dispatch/references/critical-rules-dispatch-part05.md:23`）与 `skills/task-planner/references/skill-step-baseline.md:13`：

1. **字面面**：从 diff 改动行按**通用 token 模式**（版本号 / 纯数字计数 / 全大写锚名 / `Rule N` / `vN` 等）提取字面 → 在**项目声明的核对范围**（默认=git 受管文件 + 已注册部署位）grep 旧值是否残留。模式表随脚本定义，零写死项目字面。
2. **引用面**：从改动文件提取被改符号 / 路径 / 路由 / 索引项 → grep 核对范围内的引用点是否仍指向旧值。
3. **部署镜像面**：受管文件路径 → 从**项目侧部署位注册表**读取目标位（task-planner 自身默认五工具位 = `~/.zcode/skills`、`~/.claude/skills`、`~/.config/opencode/skills`、`~/.cursor/skills`、`~/.agents/skills`，来源 `smart-merge-back.sh` / `install.sh`；机制内零写死）→ 同路径 `md5sum`/`diff -q` 逐位比对；差异按 canonical 权威判向，位侧独有资产按 Rule 114.2 保留不删。
4. **断言面**：从改动内容提取规则号 / 断言名 / 硬编码字面 → grep selftest 脚本与守卫断言是否仍钉旧值。

判据：无悬空引用、无镜像漂移、无断言口径分叉、字面族无旧值残留。

### 4.4 缺项处置与错误

- 每条缺项含 `id / file / family / evidence / status(open|fixed|waived) / note`。
- **存在 `open` 缺项 → 不得出 outcome**（复用 B17 现有门，不改门本身；报告是真产物，可被人工/子代理复核）。
- 无 git 仓库、无基线、plan-dir 不存在 → 显式报错退出，禁静默降级或空报告冒充通过。
- `waived` 必须写理由与授权来源；无理由的 waived 按 open 处理。

### 4.5 接线（最小）

- `skills/task-planner/SKILL.md`：在"交付前必要步骤"附近加**一句**调用句（沿用四个既有锚字面，不新增锚）。
- `skills/task-planner/templates/task_plan.md`：在既有「对齐审查」登记行（`:112`）与「收尾对齐与清理」表（`:513`）各补一行指向报告路径，沿用现有列，不动 schema。
- 不改 `planctl.py` 渲染结构（报告落 plan-dir，不进四文件派生视图，避免 render 覆盖）。
- 部署：新 Skill 随既有 `install.sh` / `smart-merge-back.sh --deploy` 链路传播到五工具位；部署后 `verify.sh` 对账。

## 5. 验收

1. **判别性验证（真数据回放）**：用 `plans/task-content-quality-contract-20261209` 的真实缺陷（`skills/task-planner/templates/variant/writing-type.md:42,122` 已写 G1–G5，而 `templates/json/writing.template.json` 零命中）回放，报告必须列出该引用面缺项——证明能抓"改一半"。
2. **新增 selftest**：造 fixture（改一个受管文件 + 故意漏一个部署位 + 留一个旧字面），报告须同时列出三类缺项；对照组全对齐时无 open 缺项。
3. **五部署位形态实测**：软链 / 薄壳 / 全量副本三态下脚本可运行，报告路径正确。
4. **回归**：`bash -n` + `py_compile` 语法检查；全量 `run-selftests.sh --fresh` 零新增 FAIL；`TASK_PLANNER_ROOT=<canonical> bash lib/verify.sh` 0 fail。
5. **产出示例可审查**：实施前展示报告样例（已在方案 A preview 给出），实施后以实跑报告对照。

## 6. 决策记录

- 2026-12-09 用户裁决①：强制方式=「独立对齐任务」（不选"补执行率"/"变更集覆盖核查+阻断"）。
- 2026-12-09 用户裁决②：形态=方案 A 独立 Skill 入口（不选 B 内置 Phase / C 子代理）。
- 2026-12-09 用户裁决③：四节设计批准，附条件=触发时机保持"终验判定前 / outcome 前"（用户未选"改为终验后"选项）。
- 边界：本设计不改门/config/锚点/B 步骤；用户否定"堆门/文档堆冒充实现/门链产物取代原话"，故产物必须是脚本实跑报告且以缺项清单为核心，不是通过声明。
