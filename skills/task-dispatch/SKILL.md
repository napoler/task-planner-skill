---
name: task-dispatch
description: 子代理派发与拆分调度（子代理派发/拆分/并行调度/粒度门/伴飞/返回格式校验/执行体选型；返回格式与段结构归本技能，返回内容正确性与 Read 复核归 verification-gate）
---

# task-dispatch — 子代理派发与拆分调度

## 定位

管「计划如何被拆分、派发、校验、调度」——子代理全生命周期的机器门控与执行纪律。

## 域边界

**管**：拆分粒度（Rule 21/59）、派发契约（Rule 22/25）、返回校验（Rule 22.4b/22.8）、并行调度（Rule 21.4/23/68）、专注度（Rule 46）、执行体选型（Rule 52）、冲突隔离（Rule 12/13）、代码编辑派子代理（Rule 14）、依赖分析（Rule 68.1）。

**不管**：
- 四文件内容本身（核心 task-planner，Rule 62）
- 执行诚实/错误闭环等通用纪律（task-discipline）
- 媒体制作（media-planner）

## 卫星路由：task-dispatch

域=子代理派发与拆分调度。规则全文见 `references/critical-rules-dispatch.md`（Rule 12,13,14,21,22,23,25,46,52,59,68,96,103,104,110）；触发：涉及子代理拆分/派发/并行/粒度校验/伴飞/返回校验/执行体选型/冲突隔离/依赖分析/双轮质检/使用点标注时 Read 该文件；关键词：critical-rules-dispatch Rule12-25-68 拆分 派发 并行 粒度校验 伴飞 返回校验。

## 规则索引

| 编号 | 标题 | 锚点 |
|------|------|------|
| 12 | 冲突即隔离（工作树默认首选） | `references/critical-rules-dispatch.md` |
| 13 | 子代理隔离强制（P0） | 同上 |
| 14 | 代码编辑必须派子代理（P0） | 同上 |
| 21 | 子任务拆分与模型分工（P0） | 同上 |
| 22 | 子代理规模限制与交接文件(P0) | 同上 |
| 23 | 并行任务检测与冲突规避(P0) | 同上 |
| 25 | 子代理委派门控（P0） | 同上 |
| 46 | 子代理单任务专注度（P0） | 同上 |
| 52 | 执行体专业化优先与覆盖矩阵维护（P0） | 同上 |
| 59 | 子代理拆分粒度硬门与技能伴飞纪律（P0） | 同上 |
| 68 | 计划期依赖分析、并行分组、组内异构分摊与组域写一致性纪律 | 同上 |
| 96 | 子代理激活默认档与并行推进强化（P0） | 同上 |
| 103 | 双轮质检与同步完整性审查（P0） | 同上 |
| 104 | 子代理使用点显式标注纪律（P0） | 同上 |
| 110 | 任务分级×模型档位强制匹配（P0） | 同上 |
| `references/critical-rules-dispatch-part01.md` | dispatch 分卷 01（Rule 12/13/14/21：冲突隔离、子代理隔离、代码编辑派发、拆分与模型分工） | 触发：涉及冲突隔离/子代理隔离强制/主进程直读上限/拆分与模型分工时；关键词：dispatch part01 Rule12-13-14-21 |
| `references/critical-rules-dispatch-part02.md` | dispatch 分卷 02（Rule 22：子代理规模限制与交接文件） | 触发：核对子代理返回字段契约/交接文件/回执规模时；关键词：dispatch part02 Rule22 返回校验 |
| `references/critical-rules-dispatch-part03.md` | dispatch 分卷 03（Rule 23/25/46/52：并行检测、委派门控、单任务专注度、执行体选型） | 触发：并行派发判冲突/委派门控/专注度校验/执行体或模型档选型时；关键词：dispatch part03 Rule23-25-46-52 |
| `references/critical-rules-dispatch-part04.md` | dispatch 分卷 04（Rule 59/68/96：拆分粒度硬门与伴飞、依赖分组、激活默认档） | 触发：拆分粒度 enforce/依赖分析并行分组/激活默认档与并行推进时；关键词：dispatch part04 Rule59-68-96 |
| `references/critical-rules-dispatch-part05.md` | dispatch 分卷 05（Rule 103/104：双轮质检与同步审查、使用点显式标注） | 触发：双轮质检/同步完整性审查/子代理使用点标注时；关键词：dispatch part05 Rule103-104 |
| `references/critical-rules-dispatch-part06.md` | dispatch 分卷 06（Rule 110/123/126：模型档位强制匹配、工作树隔离强制门、思考型工作委派） | 触发：任务分级×档位匹配/写入隔离判定/思考型工作委派与技能调用时；关键词：dispatch part06 Rule110-123-126 |

## 子代理路由与模型分级

> 数值单一来源：**主进程直读上限 = 200 行**（超阈即大文件；判定式见 `references/critical-rules-dispatch-part01.md` Rule 13.1）。其他技能/规则一律引用本节；本 SKILL 内为可读性保留的复述必须与本节数值一致（由 `selftest-read-delegation.sh` 守护，禁另立数值）。

| 读取任务 | 执行体 | 模型档 | 回执形态 |
|---|---|---|---|
| 单文件 >200 行：提取/摘要/定位 | Explore | haiku-1 | 结论 + `path:line` 锚 + ≤10 行摘要 |
| 跨文件批量读取（≥2 文件） | Explore | haiku-1 | 同上，按文件分条 |
| 日志/长输出消化 | log-distiller | haiku-1 | 错误模式/关键事件 + 行号 |
| 读后需判断（根因/选型/对照审查） | general-analyst / Code Reviewer | sonnet-1 | 判断结论 + 证据链 |

**反规避**：分段读、多次读、`sed/head/tail` 分块**不豁免**委派义务（Rule 13.3）。**豁免清单**见 Rule 13.6。

## 脚本

| 脚本 | 用途 |
|------|------|
| `scripts/analyze-splits.sh` | S-unit 表三值列超限行拆分建议 |
| `scripts/check-subagent-return.sh` | 子代理返回 8 字段契约校验 |
| `scripts/check-rescue-chain.sh` | 兜底链完整性校验 |
| `scripts/subagent-fallback.sh` | provider 失败主动 fallback |
| `scripts/selftest-rescue-chain.sh` | 兜底链 selftest |
| `scripts/selftest-fallback.sh` | fallback selftest |
| `../task-planner/scripts/selftest-subagent-granularity-skill-escort.sh` | 粒度门+伴飞 selftest（机械层留守主技能，Rule 82） |
| `scripts/selftest-subagent-return.sh` | 返回校验 selftest |

## 参考文档

- `references/critical-rules-dispatch.md` — 15 条规则全文（索引表列 15 条：Rule 12,13,14,21,22,23,25,46,52,59,68,96,103,104,110；[2026-11-23 task-fix-all-20261123] 补齐 Rule 96/103/104 入表，对齐实际编号清单）
- `references/agent-coverage.md` — 执行体覆盖矩阵；触发：选择执行体/查阅覆盖矩阵或路由映射时；关键词：agent-coverage 覆盖矩阵 执行体路由。
- `references/dispatch-examples.md` — 派发示例；触发：需要派发示例/写派发 prompt 模板参考时；关键词：dispatch-examples 派发示例 模板。
- `references/split-pattern-library.md` — 拆分模式库；触发：需要拆分模式库/粒度拆分参考时；关键词：split-pattern-library 拆分模式 粒度。

## 高危禁令（并行/子代理，P0 摘要）

- 禁止：同文件多执行体并行写 → 替代：按文件分组串行或拆 S-unit。
- 禁止：派发 prompt 缺验收判据/绝对路径 → 替代：九字段模板 + 可执行验收命令。
- 禁止：子代理自证完成即采信 → 替代：主进程 Read 产出复跑（Rule 84.4）。
- 禁止：主进程直读 >200 行文件正文（含 `sed/head/tail` 分块、多次 Read offset）→ 替代：派子代理，只回收结论 + 证据锚（Rule 13.1-13.3）。
- 三联细则：task-planner `references/review-prohibitions.md`（按域改写适用）。

## 交付前必要步骤（P0，Rule 120）

本技能为规则/卫星型（无独立产物），执行或引用本技能后按 5 步收口，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 计划/被改文件当前全文（**≤200 行直读；>200 行按 Rule 13.2 派子代理取结论 + 锚点核对，禁主进程全文通读**），禁凭记忆作业。
2. [M] 产出回读：Read 改动实物逐条核对（单次 ≤200 行窗口，禁全文通读；Rule 13.6③）。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）零丢弃。
4. [M] 验证实跑：`bash scripts/selftest-dispatch.sh`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引同步。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
