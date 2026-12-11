---
name: plan-research-router
description: 面向计划/执行期的网络调研与 github 调研路由 SOP。主路由是 task-planner 调研环节显式 Skill("plan-research-router") 调用；用户直呼「调研路由」「怎么查资料」「找修复方案/找 issue」时也可触发。不用于纯本地单文件问答或已知 URL 的简单读取。
---

# Plan Research Router

卫星技能：为 task-planner 承接「调研类操作」路由——决定某类调研走 WebSearch（英文/技术关键词）还是 github-cli（issue/PR/代码搜索），给出调用顺序与降级链。完整 SOP 正文在 references/research-routing.md（本卫星为唯一正文）；下方路由速记仅供速查。

## 何时读 references/research-routing.md

- task-planner 流程进入调研环节（Rule 调研驱动）且需要选择调研路径时
- 用户问「这个报错怎么查」「有没有现成 issue/修复方案」「调研路由怎么走」时
- 调研工具失败需降级换路（≥2 次失败换策略）时
- 用户明确要求「上网查」但没说查什么渠道（WebSearch / github / 官方文档）时

## 路由速记（速查表；完整 SOP 在 references/research-routing.md）

| 调研需求 | 首选路径 | 备注 |
|----------|---------|------|
| 英文/技术关键词搜索 | WebSearch | 实测可用，直接调 |
| 代码仓库/issue/PR 查找 | github-cli | 优先官方 CLI |
| 中文资料/多源交叉验证 | research-assistant 链 | 见 task-planner 现行 SOP |
| 失败 ≥2 次 | 换路径重试，不原地死磕 | 记录失败原因 |

> 操作面通用禁令（三联：禁止项/为何错/正确替代）→ 详见 `../task-planner/references/review-prohibitions.md`；触发：执行门控、写文件、判废、放行或生成审查结论时 Read 该文件。

## 与 task-planner 的关系

- 门控实现归本技能：`scripts/check-research-budget.sh`（Rule 131 调研预算门：pretool/plan/receipt 三子命令）与 `scripts/check-research-footing.sh`（Rule 130 调研充分性门）为本技能权威实现；本技能不带独立 config、不自带 hook，宿主钩子按路径调用本技能脚本
- `../task-planner/scripts/` 同名脚本为 14 行兼容转发壳（exec 至本技能对应脚本），新调用方直接走本技能路径
- 不改变 task-planner 触发范围；被 task-planner 调研环节显式调用，或用户直呼时独立触发
- 调研结论必须记录来源（继承 task-planner 调研铁律）
- 检查点：本技能 SOP 为单轮检索链（无跨会话状态），失败只在 findings 留「已试通道+错误」一行，不设独立检查点文件（S78 R6 单轮豁免）

## 使用入口（两种）

1. 主路由：task-planner 计划/执行期调研环节显式 `Skill(skill="plan-research-router")`
2. 直接触发：用户说「调研路由」「怎么查资料」「找 issue/修复方案」时加载本技能

## 状态说明

本卫星的完整路由 SOP（细粒度判定表、降级链、双路并行策略）在 references/research-routing.md（触发：需要细粒度判定表/降级链/双路并行策略或排查调研路由选择时；关键词：research-routing 调研路由 降级链 双路），为该 SOP 唯一正文；「路由速记」表仅作速查。被调用时以 references/research-routing.md 为准。

铁律：只读路由决策，不代替调研工具执行；调研结论必须附来源；不再复制 task-planner 正文，防止双份漂移。

## 卫星路由：plan-research-router — 域=调研分析与证据纪律（Rule 58,63,75）

规则全文见 `references/critical-rules-research.md`（Rule 58 调研分析证据纪律与核心目标达成门控 / Rule 63 检索优先与反推诿纪律，自 task-planner 核心 critical-rules.md 收编）；触发：涉及调研/分析/评估/归因类任务的证据面清单编制与对标取证强制（Rule 58）、遇知识缺口/报错/工具用法不确定时的检索优先与反推诿（Rule 63）时 Read 该文件；关键词：critical-rules-research Rule58 Rule63 调研证据 反推诿。
Rule 75（网络调研主动激活与外部数据依赖）全文见 `references/critical-rules-research-75.md`；触发：计划期调研需求三态标注、执行期反死磕主动激活、外部工具缺失判定时；关键词：Rule75 网络调研 外部工具 外部数据。

## 交付前必要步骤（P0，Rule 120）

本技能为「路由 SOP + 门控实现」型：路由速记无独立产物，两道门控按脚本形态交付，按最小 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 被引用的计划/配置/规则现状，禁凭记忆引用。
2. [M] 产物回读：改动后 Read 回读核对（阈值/编号/必引锚逐条）。
3. [M] 一致性/对齐核查：同一口径在 SKILL.md/references/注册表三面一致，零残留。
4. [M] 验证实跑：`bash scripts/check-research-budget.sh --help`、`bash scripts/check-research-footing.sh --help` 与 `grep 关键锚`，贴关键输出。
5. [M] 收口登记：证据行 + 遗留项。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
