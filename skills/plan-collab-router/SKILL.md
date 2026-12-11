---
name: plan-collab-router
description: 专业技能协同路由知识库——comet（跨会话 5 阶段托管）/OpenSpec（规格化提案流）/superpowers（TDD/调试/审查成员技能）三族触发矩阵、移交 vs 嵌入合约、22.3.3 卡壳接管评估、progress-tracker 协同契约。主路由是 task-planner 协同触发点与 22.3.3 评估的显式 Skill("plan-collab-router") 调用；用户直呼「该用 comet 吗」「技能协同路由」时可触发。不用于 /workflow 动态编排（走 Rule 39 dynamic-workflows）。
---

# Plan Collab Router

卫星技能：为 task-planner 承接「专业技能协同路由」——把复杂任务按信号移交/嵌入到 comet、OpenSpec、superpowers 三族专业技能的判定矩阵、合约与反模式全文。完整正文在 references/skill-collaboration.md（本卫星为该知识库唯一正文），主技能 SKILL.md 仅保留协同触发条件与指针行。UI 提示：触发：需要查阅三族判定矩阵/移交与嵌入合约/反模式细则时 Read 该文件；关键词：skill-collaboration comet OpenSpec superpowers 协同路由 移交 嵌入。

## 何时读 references/skill-collaboration.md

- task-planner 计划期进入协同评估（触发条件命中）需查三族判定矩阵 / CLI 探针前置 / 移交 vs 嵌入语义时
- 执行期进入 22.3.3 卡壳接管评估（位于 ④主进程接管 与 ⑤AskUserQuestion 之间的兜底档）需查评估 SOP 与接管/回退合约时
- progress-tracker / research-assistant / browser-use 嵌入触发（Rule 30 / 嵌入合约族）需查合约列时
- 用户问「该用 comet 吗」「这个任务要不要移交 OpenSpec」「技能协同路由怎么走」时

## 三族一句话画像与判定顺序（顺序敏感，先命中先用，重→轻）

1. **comet**（跨会话 5 阶段托管：open→design→build→verify→archive，重，comet CLI + .comet.yaml）：Phase≥5 / 跨模块 / 需架构选型 / 需归档 / 跨会话续做 任意 3 项命中 → 首选移交
2. **OpenSpec**（spec 驱动 change 生命周期，中，openspec CLI + openspec/ 目录）：需求需 spec 化 / 变更触及已有 spec → 移交；多族命中 = 叠加协同（comet classic 本身即 OpenSpec+superpowers 双星）
3. **superpowers**（单会话过程纪律，轻，无 CLI）：bug→systematic-debugging / TDD→test-driven-development / 审查→requesting-code-review，以嵌入为主（主进程保持统筹）

## 22.3.3 档位说明

22.3.3「协同技能接管评估」位于 22.3 兜底全序 ④主进程接管 与 ⑤AskUserQuestion/STOP 之间：④ 不可行或接管后仍失败时，先评估「是否存在更适配的专业技能族可接管」（comet / openspec-propose / superpowers，CLI 探针前置，缺失标「不可接管」），接管失败才落 ⑤。条款正文本体在 task-dispatch 卫星 `../task-dispatch/references/critical-rules-dispatch-part02.md`（Rule 22.3.3），本技能承载评估 SOP、判定矩阵与合约全文。

## 与 task-planner 的关系

- 纯知识层卫星：无 config / 无 hook / 无 scripts，仅 SKILL.md + references 文档（config.json#skill_collab_enforce 三档由主技能侧流程层执行）
- 不改变 task-planner 触发范围；被 task-planner 协同触发点与 22.3.3 评估显式调用，或用户直呼时独立触发
- 22.3.3 条款正文（含全序图与既有条款关系）权威源 = ../task-dispatch/references/critical-rules-dispatch-part02.md（Rule 22.3.3）；本卫星的触发矩阵/合约/反模式唯一正文 = `references/skill-collaboration.md`（SKILL.md 仅存画像与指针），两处不可双份改写

## 使用入口（两种）

1. 主路由：task-planner 计划期协同触发点 / 22.3.3 评估处显式 `Skill(skill="plan-collab-router")`
2. 直接触发：用户说「该用 comet 吗」「技能协同路由」「要不要移交 OpenSpec」时加载本技能

## 🔴 铁律（违反即终止）

1. **禁假设 CLI 已装**：移交/接管前必须跑 CLI 探针（`bash <task-planner>/scripts/check-spec-route.sh --probe` 等），缺失即标 `unavailable(不可接管)`。
2. **移交与嵌入互斥**：嵌入不得升级为移交；同一任务不得并行两族托管。
3. **接管调用计入 Rule 17 opus 节流**：超限须走 AskUserQuestion 或降级，禁静默超额。
4. **silent 模式处置必须登记决策行**：未登记 `silent:` 行即视为越权处置。

红旗清单（命中任一即终止并报告）：探针缺失未标不可接管 / 嵌入被升级为移交 / 双族并行托管 / silent 处置未登记。全文 6 条反模式见 references/skill-collaboration.md §五（触发：评估协同接管/排查反模式时；关键词：skill-collaboration 反模式 接管）。

## 卫星路由：plan-collab-router — 域=技能协同与工具面选择（Rule 39,40,91）

规则全文见 references/critical-rules-collab.md（Rule 39 动态工作流编排、Rule 40 harness 工具面主动选择，自 task-planner 核心 critical-rules.md 收编）；触发：涉及 /workflow 动态工作流编排路由（Rule 39）、计划期 harness 执行工具面主动分析（Rule 40）或 workflow 脚本内 per-subagent 模型分档纪律（Rule 91）时 Read 该文件；关键词：critical-rules-collab Rule39 Rule40 Rule91 动态工作流 工具面选择。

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
