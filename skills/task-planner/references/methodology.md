# Methodology 指针文档（v063 新增机制层）

> **定位**：本文档是 task-planner 技能的**新增机制层**（v063），把 14 条可操作方法论（v063 九条+task-v084 §思维方法论五条）落为「规划期可预演、门控点可检查、降质可降级」的显式条款。**不改动 Rule 1-28 任何既有语义**——方法论只补位、不替代；凡本文与卫星规则卷（各 `../../<卫星>/references/critical-rules-<域>.md`）冲突，以卫星规则卷为准。
> **指针入口**：SKILL.md:82（Poka-Yoke 前置门）/ SKILL.md:159 后（内容质量门控）/ task_plan.md「📊 FMEA 预演（规划期）」/ templates/variant/writing-type.md Phase 3.5 / SKILL.md 计划确认后（思维方法论前置解构 bullet，task-v084）。
> **开关键**：`config.json#fmea_enforce`（规划期可靠性门控）/ `config.json#content_quality_enforce`（内容质量门控），三态 `enforce|warn|off`，默认 `warn`；§思维方法论零新键（行为纪律+selftest 文本守护，task-v084）。

## 定位声明

1. 本文档只定义「方法论 → 既有 Rule 的映射」，不新造门控语义、不重编号既有条款。
2. 每条方法论固定五字段：**方法名 / 出处 / 可操作动作 / 与既有机制映射 / 失败惩罚映射**。
3. 失败惩罚原则上引用 Rule 26.3 确定性惩罚表，同一行为不双计（Rule 26.5）；**风格惩罚维度的唯一显式例外=T3 金字塔原理（提醒级：风格类无客观判据，不进硬门，见 §思维方法论 T3；T5/Q5 为转引既有机制非例外）**。
4. 适用场景见各条「触发场景」行；未触发者不强制。
5. 本文档自身的防篡改由 `scripts/selftest-methodology.sh` 守护（文件存在 + 14 条方法名关键词 + 两开关键默认值）。


## 📚 分卷索引（S92 切分 2026-12-10；正文按主题分卷，规则零删改）

> **触发判定**：命中下表「触发谓词」任一项 → 按「路径」读取对应分卷全文；均未命中 → 不读分卷。路径相对本文件目录（`references/`）。原路径保留本索引，供 S64 既有引用解析。

| 路径 | 简介 | 触发谓词（可判定） |
|---|---|---|
| `methodology-reliability.md` | §加载面引导 + §可靠性：第一性原理、5 Whys/TOC、Poka-Yoke、FMEA/RPN、Q1-Q3、批量与 chunk 门控（原 L15-123） | 需做 FMEA 预演或 RPN=S×O×D 计算、跑 Poka-Yoke 前置检查、失败后按 5 Whys 追根因，或判定 chunk>3 / 失败率>5% 批量门控时 |
| `methodology-thinking.md` | §思维方法论 T1–T5：解决问题前先思考问题（原 L124-182） | 动手前跑 T1 三问、计划「核心问题定义」需按 T2 四问作答、候选方案前需 T3 结论先行或 Rule 32.2 禁令检查，失败纠偏需 T4/T5 推导链复盘时 |
| `methodology-content-quality.md` | §内容质量 Q1–Q5 + 生成性判据 G1–G5 / 叙事类 G1′–G5′（原 L183-321） | `template_type ∈ {writing, longform-continuity}` 且需判定 VC-1~12 / VC-7 / VC-8 内容质量项，或需按 `content_quality_enforce`（warn/enforce）决定告警放行还是阻断时 |
| `methodology-abstraction.md` | 与 Rule 1-28 关系表 + 普及化抽象方法论（Rule 31.7）+ 反模式（原 L322-349） | 需把具体案例抽象为通用规则、核对方法论与 Rule 1-28 映射关系，或审查「过度特化 / 过宽 / 过窄」反模式时 |
