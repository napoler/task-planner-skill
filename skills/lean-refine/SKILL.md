---
name: lean-refine
description: 收尾降复杂度精简（功能等价）。任务大体完成、准备交付/提交前，把重复实现、死代码、过度抽象、双源真相、文档冗余等"屎山"收敛掉，同时用三项等价证据保证不降低任何已有功能与契约。当用户说"精简/瘦身/去冗余/降复杂度/清理垃圾代码/别留屎山/提交前收拾一下"，或任务迭代多轮、产出膨胀、审查发现重复与死代码时触发。与 code-quality-review 的区别：后者只审查不修改，本技能执行"发现→分级→最小改动→等价验证→报告"。
model: sonnet
---

# Lean Refine — 收尾降复杂度精简（功能等价）

**定位**：执行型收尾技能。唯一完成标准 = **功能等价 + 净复杂度下降/持平**；"看起来更简洁"不算完成，删掉功能换来的精简一律判失败。

## 触发 / 不触发

| 触发（命中任一） | 不触发（改走） |
|---|---|
| 任务大体完成，交付/合并/提交前的收尾 | 需要变更行为或架构重写 → `refactor` 计划模板 + complex-planner |
| 迭代多轮后产出膨胀、重复实现增多 | 只评审不改码 → `code-quality-review` / `general-review` |
| 审查发现重复/死代码/双源真相 | 单纯压缩 SKILL 入口 token → 入口瘦身类技能 |
| 用户说"精简/瘦身/去冗余/降复杂度/清理垃圾代码/防屎山" | 单点 bug 修复 → bugfix 流程 |

## 铁律（命中即 STOP，禁止自行放行）

1. **功能面不可删**：公开接口、命令与参数、配置键、规则条款语义、测试断言强度、错误曝光路径、用户可见文案与输出格式。要动 → 登记 `DEFER`，交用户裁决。
2. **无基线不改**：S0 基线快照缺失时禁止动手（否则无法证明等价）。
3. **无等价证据不算完成**：E1/E2/E3 缺一 = `UNVERIFIED`，禁止声称完成或合并。
4. **注释保护**：解释"为什么"的代码注释、历史旁注默认保留；只清 Skill 说明 Markdown（SKILL.md/references/templates）中过期重复的旁注——项目另有约定时从其约定。
5. **单批限额**：默认 ≤20 文件 / ≤400 行；超限拆批，每批独立跑等价验证。
6. **禁止形态**：借精简改名/搬文件制造大 diff；删测试断言；把异常吞掉当精简；合并语义不同的"相似"分支；删除保守失败兜底。

## 工作流（S0 → S5）

| 步骤 | 动作 | 门控 |
|---|---|---|
| S0 基线快照 | 采集测试/门结果、接口面（导出/CLI/配置键）、引用面、规模指标 | 无基线 = 禁止进入 S1 |
| S1 候选发现 | 按 `references/candidate-taxonomy.md` 扫 D1–D8，逐条记位置+证据+风险+建议 | 候选不得含功能面；含则直接 DEFER |
| S2 分级处置 | `SAFE-MERGE` / `SAFE-DELETE` / `KEEP` / `DEFER` | 功能面命中 → DEFER；不确定 → DEFER |
| S3 执行 | 先改引用点、后删本体；一类一批；每批留回滚点 | 超限额拆批；保护面命中即停 |
| S4 等价验证 | E1 行为输出 diff=0；E2 接口面 diff=0；E3 引用完整性=0 悬空 | 任一不过 = 回滚该批或降级标注 |
| S5 报告与登记 | 写 `<plan-dir>/lean-refine-report.md`；planctl 登记 decisions/actions | 报告缺等价证据 = 未完成 |

**无测试/无自动门时的降级**：仍须给可复现的替代证据（固定输入跑前后对照、接口面快照命令、引用扫描命令），并在报告标 `UNVERIFIED` 与残余风险；`UNVERIFIED` 不得作为 COMPLETE 依据。

## 产出物

`<plan-dir>/lean-refine-report.md`，必备章节：摘要（前/后指标）· 候选清单（D 类别/处置/证据/理由）· **等价证据**（E1/E2/E3）· 保留项与理由 · 回滚方式 · DEFER 清单。模板见 `references/report-template.md`；可审查实物见 `../../examples/lean-refine-demo/`（相对技能目录）。

## 接线

- **task-planner**：Rule 124 规定「任务大体完成后、`check-complete.sh` 前」执行；纯文档/单行修复可登记 SKIP，载体=planctl 写入的 decisions/actions 或 progress.md，文本必须含 `[lean-refine]` 标记且形如 `[lean-refine] SKIP:<理由>`（门按此形态识别，普通「SKIP:」不算登记）。
- **运行期门**：`bash scripts/check-lean-refine.sh <plan-dir> [--warn|--enforce]`（核心 `skills/task-planner/scripts/` 同名转发壳）；默认 warn，`--enforce` 下 MISSING → rc=1。
- **code-quality-review**：审查发现 → 本技能执行 → 复审移交；本技能不替代审查门。
- **refactor 模板**：其「行为不变」判据与本技能 E1–E3 对齐。
- **verification-gate**：报告中的等价证据可直接作为 VC 证据锚。

## References

| 文档 | 触发 |
|------|------|
| `references/candidate-taxonomy.md`（D1–D8 判定条件/证据要求/反例） | 触发：扫描候选、判定是否算冗余时 |
| `references/protocol.md`（基线清单/执行顺序/等价证据/STOP 面/回滚） | 触发：执行 S0–S5 任一步时 |
| `references/report-template.md`（报告骨架） | 触发：写报告时 |
| `../../examples/lean-refine-demo/reduction-report.md`（可审查实物，相对技能目录） | 触发：需要产出示例时（Rule 113） |

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
