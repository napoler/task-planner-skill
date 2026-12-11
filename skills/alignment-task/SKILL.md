---
name: alignment-task
description: 独立对齐任务——任何任务修改完成后必须执行：从本次变更集推导四族关联面（字面/引用/部署镜像/断言），调 alignment-review 审查，产出结构化对齐报告；存在 open 缺项时不得出 outcome。触发：修改完成/终验判定前、用户要求对齐、部署前后核查。
agent: executor
model: sonnet
---

# alignment-task — 独立对齐任务

> 用户铆钉（逐字）：「修改完成任务后需要执行对齐任务……总是会导致一部分修改了一部分遗留缺陷，必须进行对齐」。
> 三次复发（11-04 / 11-23 / 12-09）的共同根因：对齐条款很稳，执行是空的。本 Skill 是**执行入口**，不是第 N 条条款。

## 何时必须调用

- 任何任务**修改完成后、终验判定前 / outcome 前**，调用一次；这不是可选项。
- 用户显式要求对齐、部署前后核查、跨文件批量改动后，也调用。
- 无论 tier（standard / mini / L0-lite）都不豁免：**执行覆盖面**不因任务体量缩小而缩小；如因客观原因无法跑，须在 progress 写显式 N/A + 理由，禁静默跳过。

## 四步流水线（严格按序）

### 1. 跑机械面（只做发现，不做审查）

> **`<skill-dir>` 约定**：本技能安装目录——本仓 = `skills/alignment-task`，宿主部署位 = `~/.zcode/skills/alignment-task`（`~/.claude` / `~/.config/opencode` / `~/.cursor` 同构）。下文命令一律用它解析，禁写死宿主绝对路径。

```bash
# <skill-dir> = 本技能安装目录（本仓：skills/alignment-task；部署位：~/.zcode/skills/alignment-task）
SKILL_DIR=<skill-dir>
PYTHONDONTWRITEBYTECODE=1 python3 "$SKILL_DIR/scripts/alignment-task.py" \
  --plan-dir <被对齐任务的 plan-dir> \
  --base <显式基线提交> \
  --output <plan-dir>/alignment-report.json
```

- 基线解析优先级：显式 `--base` > 计划 B9 基线快照 > **报错**。禁猜测、禁用全量 diff 冒充。
- 产物：`<output>.json`（机器判据：`open_count` / `issues[]`）+ 同前缀 `.md`（人读核对表）。
- 机械面**不调用**任何审查技能，也不自动修复缺项。

### 2. 调审查面

`Skill("alignment-review")` 对变更文件清单与四族核对表做十维审查，回收 `APPROVED` / `CHANGES_REQUESTED`。
审查技能的内容不改；它只负责判定，不负责产物落盘。

### 3. 回写结论

把审查 verdict 与问题行写回 `<plan-dir>/alignment-report.md`；每条缺项带
`id / file / family / evidence / status(open|fixed|waived) / note`。
`waived` 必须写理由与授权来源；无理由的 waived 按 open 处理。

### 4. 追缺项（放行判据）

- **机器判据**：`open_count == 0` 才放行。可用
  `PYTHONDONTWRITEBYTECODE=1 python3 "$SKILL_DIR/scripts/alignment-task.py" --plan-dir <plan-dir> --base <base> --output <out.json> --check-open 0` 或读 JSON 断言。
- 存在任意 `open` 缺项 → **不得出 outcome**；先修，再重跑本流水线。
- 证据沿用既有 `[align-final:PASS:<report-path>]` 写进 progress（不改门、不新增锚）。

## 🔴 铁律（违反即终止）

1. `open_count > 0` 时禁止出 outcome / 禁止标 COMPLETE——包括 `waived` 未写理由或授权来源者（无授权即按 open 计）。
2. 禁以全量 diff 冒充基线、禁猜测基线、禁空报告冒充通过（`EMPTY_CHANGESET` 必须以非零码退出）。
3. 机械面不得调用审查技能、不得自动修复缺项；审查判定权只在 `alignment-review`。

## 四族核对面（沿用既有定义，零写死）

| 族 | 查什么 | 典型缺项 |
|---|---|---|
| 字面面 | 改动引入/移除的版本、计数、锚字面 | 旧值仍在受管文件残留 |
| 引用面 | variant ↔ JSON 权威源、符号/路径引用 | 教学视图改了、权威源没跟上 |
| 部署镜像面 | 受管文件在已注册部署位是否同内容 | 源码改了、端点仍是旧版 |
| 断言面 | 规则号/断言名是否被 selftest 点名 | 规则改了、守卫断言钉旧值 |

部署位由 `--deploy-slots` 或 `ALIGNMENT_DEPLOY_SLOTS` 显式提供；不设默认宿主路径（缺失则跳过镜像面并显式告知），机制不绑定任何工具或内容类型。

## 错误与诚实边界

- 无 git 仓库 / 无基线 / plan-dir 不存在 → **显式报错退出**，禁空报告冒充通过。
- 薄壳部署位缺文件不算漂移（形态允许）；目标存在但内容不同才算。
- 本 Skill 只报告缺项，不代替用户决定修法；不得以"已跑过对齐"作为质量免责。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
