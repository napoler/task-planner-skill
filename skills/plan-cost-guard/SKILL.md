---
name: plan-cost-guard
description: 成本控制与计费知识库——Rule 17 嵌套 opus Skill 节流、单会话 opus 累计门控、cost_log 记账契约与成本估算表。主路由为 task-planner Rule 17 场景显式 Skill("plan-cost-guard") 调用；用户直呼「技能成本/计费/opus 成本控制」时也可触发。不用于代码性能优化（性能优化请用 performance 类技能）。
---

# Plan Cost Guard

卫星技能：为 task-planner 承接成本控制与计费知识层——Rule 17 节流条款详解、计费模式说明、cost_log 记账模板契约。完整正文在 references/ 三份文档，本 SKILL.md 只做速记与路由。

## 三份 references 分工

| 文档 | 职责 | 何时读 |
|------|------|--------|
| `references/cost-control.md` | Rule 17 详解：八条款节流机制（17.1 同 phase ≤1 次 / 17.5 累计门控 / 17.8 记账）+ 模型档位映射 + opus 降级路径（ROI 排序清单） | 需要完整节流策略、降级候选、hook 集成点时；触发：评估/制定 opus 节流策略或查阅模型档位与降级路径时；关键词：cost-control 节流 模型档位 降级 |
| `references/billing.md` | 计费模式（单次 `/plan` 必烧 1 opus + 嵌套/子代理独立计费）+ 子代理成本估算表 + 避免重复计费规则 | 估算任务成本、回答「这次会花多少」时；触发：估算任务/子代理调用成本或解释计费规则时；关键词：billing 计费 成本估算 子代理 |
| `references/cost_log.md` | opus 调用日志模板：字段契约（时间/类型/触发点/累计/备注）+ 累计统计 + 节流自检 checklist | 写/更新 plans/{task-id}/cost_log.md 时；触发：记录或复盘 opus 调用成本、填写 cost_log 模板时；关键词：cost_log 记账 日志 复盘 |

> 操作面通用禁令（三联：禁止项/为何错/正确替代）→ 详见 `../task-planner/references/review-prohibitions.md`；触发：执行门控、写文件、判废、放行或生成审查结论时 Read 该文件。

## 关键契约速记

- **Rule 17.1**：opus 档 Skill（systematic-debugging/code-review/brainstorming/writing-plans/comet-*）同 phase 内 ≤1 次，超出 → AskUserQuestion「继续/拆型/降级」
- **Rule 17.5**：单会话 opus 累计调用（主进程+嵌套+subagent 升级）≥10 次 → 触发 AskUserQuestion（与主侧 critical-rules.md 17.5 同源同改 task-v116：删除无源「>15 强制 STOP」档，v107 C-P1 清账）
- **Rule 17.8**：每次 opus 调用记 `references/cost_log.md` 模板对应的一行；plan-writer 产出契约含 `cost_estimate` 字段（main_process_opus / subagent_calls / estimated_opus_equivalent / estimated_savings_vs_naive）
- 典型 phase 成本 ≈ 1.5-3.0 opus 等效（naive 全 opus 为 5-7×，节流后节省约 50-70%）

## 与 task-planner 主技能的关系

- 纯知识层：无 config、无 hook、无 scripts；本技能不读 config.json
- Rule 17 摘要行与流程执行（hook 计数、节流提醒）条款正文本体在本技能 `references/critical-rules-cost.md`（Rule 17）；本技能承载详解与模板
- 本技能文档中的成本门控规则指针一律指向本技能 `references/critical-rules-cost.md`（Rule 17 定位于本卫星；原核心 critical-rules.md 已按域迁出，历史原文 V1.0 tag 可查；技能根文件用 `../` 单级——`../../` 仅适用于 references/ 子目录文件，2026-10-26 修正）
- 记账产物落 `plans/{task-id}/cost_log.md`（模板在本技能 references/cost_log.md）

## 使用入口（两种）

1. 主路由：task-planner Rule 17 场景（嵌套 opus 节流/门控/记账）显式 `Skill(skill="plan-cost-guard")`
2. 直接触发：用户说「技能成本」「计费规则」「opus 成本控制」「这次会烧多少 opus」时加载本技能

铁律：只承载知识/模板，不执行节流判定（判定留守主技能与 hook）；不复制 critical-rules.md 条款正文，防止双份漂移。

## 卫星路由：plan-cost-guard — 域=成本控制（Rule 17）

域=成本控制。规则全文见 `references/critical-rules-cost.md`（Rule 17）；触发：涉及 opus 嵌套 Skill 节流/单会话 opus 累计门控/cost_log 记账/成本估算时 Read 该文件；关键词：critical-rules-cost Rule17 opus 节流 cost_log。

## 交付前必要步骤（P0，Rule 120）

本技能为规则/索引型（无独立产物），按最小 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 被引用的计划/配置/规则现状，禁凭记忆引用。
2. [M] 产物回读：改动后 Read 回读核对（阈值/编号/必引锚逐条）。
3. [M] 一致性/对齐核查：同一口径在 SKILL.md/references/注册表三面一致，零残留。
4. [M] 验证实跑：`grep 关键锚`（本技能无独立脚本），贴关键输出。
5. [M] 收口登记：证据行 + 遗留项。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
