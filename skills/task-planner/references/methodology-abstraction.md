## 与 Rule 1-28 关系

| 关系 | 说明 |
|------|------|
| **不改语义** | 本文档是新增机制层，不重编号、不修改 Rule 1-28 任何既有条款文本；冲突时以卫星规则卷为准 |
| **映射而非替换** | 14 条方法论每条都声明既有 Rule 映射；检测点复用既有 hook/selftest，不重复检测（Rule 26.5 不双计） |
| **惩罚统一** | 失败惩罚原则上引用 Rule 26.3 确定性惩罚表，方法论不另造惩罚档位；唯一例外 T3 金字塔原理=提醒级（见 §思维方法论 T3） |
| **开关键归口** | 仅新增 `fmea_enforce` / `content_quality_enforce` 两键（默认 warn），置于 config.json properties（additionalProperties:false 生效），由 selftest-methodology.sh 守护 |
| **落点** | R1/R2 → SKILL.md:81 + task_plan.md「📊 FMEA 预演」；R3/R4 → Rule 19/22.8/21.1b 复用；Q1-Q4 → SKILL.md:156 后 + writing-type.md Phase 3.5；Q5 → Rule 22.4b 复用；T1-T5 → SKILL.md 计划确认后 bullet/Poka-Yoke 行 + plan-writer 契约行 + 核心问题定义段（task-v084） |
| **防护** | 本文档由 `scripts/selftest-methodology.sh` 守护（文件存在 + 14 条方法名关键词 + 两开关键默认值），移除或改写即自测 fail |

> **待补项汇总**（不瞎编，登记待后续轮补全）：ISO 21434 条款号 / Google Cloud 幂等文档链接 / Lean 小批量原始文献 / 证据化写作与事实核查流水线原始出处 / GPTZero 与 Poynter 报告链接 / DeepMind 五维论文标题 / Anthropic 8 字段规范链接。
> **task-v075 P5 出处待补登记**（v063 遗留②，2026-09-16 泛化改写，原始出处待补，不瞎编）：① Q4 五维内容评分卡（:137 原文「Google DeepMind 2023 文本质量分类法」不可核 → 已改「业界通行实践/公开报道综合」）② Q5 8 字段输出契约（:158 原文「Anthropic Claude Code 2024 内部规范」不可核 → 已改「业界通行实践/公开报道综合」）。

## 普及化抽象方法论（Rule 31.7）

### 从具体案例到通用规则

1. **识别模式**：从具体案例中识别可复用的模式
2. **抽象条件**：将具体条件抽象为适用条件
3. **提炼措施**：将具体措施提炼为可操作的一般性措施
4. **验证覆盖**：验证通用规则能覆盖原案例及类似场景

### 反模式

- ❌ 只记录具体案例而不抽象
- ❌ 通用规则过于宽泛（失去指导意义）
- ❌ 通用规则过于具体（失去泛化能力）
