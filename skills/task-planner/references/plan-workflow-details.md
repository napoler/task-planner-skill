# 计划工作流细节 索引

> 触发：执行计划制作循环/查命令速查与脚本索引时；关键词：plan-workflow 索引
> 本文件为索引 + §python-json-exec（入口外迁细节，单源=本文件）；其余单源=分卷无全文副本；机器兼容全文经 `scripts/rules-lookup.sh path plan-workflow-details` 读取（`references/plan-workflow-part*.md` 按序拼接，缓存不入库）。

## plan-workflow-part01.md（24233B）
触发：命中本卷小节时；关键词：plan-workflow part

- 前言
- 计划制作循环（完整细节，自 SKILL.md 迁入，2026-11-28 task-skill-fix-defs-20261128）
- 计划制作循环（1）

## plan-workflow-part02.md（27352B）
触发：命中本卷小节时；关键词：plan-workflow part

- 计划制作循环（2）
- 📄 产出落盘映射（3-File Pattern）
- 合规检查清单（核心域，每 Phase 开始前逐项确认）
- 🔁 原生 Todo 同步（强制）
- 🆕 用户新指令处理（计划影响判定 — 强制）

## plan-workflow-part03.md（2094B）
触发：命中本卷小节时；关键词：plan-workflow part

- 🔀 冲突分析与工作树隔离（默认首选）

## plan-workflow-part04.md（入口瘦身迁出内容，2026-11-29 task-skill-s87-20261129）
触发：命中本卷小节时；关键词：plan-workflow part

- positioning-details（定位演进与完整论证）
- complaint-protocol-a / complaint-protocol-b（投诉响应协议 A/B + Rule 83 通道快速失败）
- critical-rules-summary-a（核心规则摘要 Rule 1/3/5/19/20/26/51/62/66/80/81/82）
- planctl-json-examples（语义段 JSON 示例）
- planctl-four-piece（命令选择决策表/端到端示例/正反例/常见误用）
- script-index（脚本发现性索引）
- python-json-exec（执行期数据操作默认：JSON+Python recipes、脚本契约、高频包清单；本文件 §python-json-exec 承载入口外迁原文，完整 recipe 见 `references/plan-workflow-part04.md` 同节；触发：重复/结构化数据操作、批量文章 JSON、固定检查脚本时；关键词：JSON Python 脚本 原子写 高频包）
- references-table（全量参考表）

## python-json-exec

<!-- 2026-12-06 skill-fix 修复批 A：What=从 `SKILL.md` L66 外迁执行期数据操作默认细节原文；Why=入口 ≤20000B 硬门，入口留自足核心、细节按需加载，避免手拼 JSON 漂移。 -->
> 触发：结构化数据操作/批量 JSON/检查脚本/高频包选型；关键词：JSON Python 脚本 原子写 高频包。完整 recipe/脚本契约表见 `references/plan-workflow-part04.md` 同节。

- **执行期数据操作默认（JSON+Python）**：执行中遇结构化数据的创建/存储/读取/修改/校验/批量生成/未来重跑（文章字段、检查清单、抽取结果、临时任务数据、技能改造数据资产等）→优先 **JSON 承载数据（固定字段、可校验、可 diff）+ Python 脚本承载操作**（`argparse` CLI，按需 `init/add/get/update/list/check/render`，`--dry-run`，校验失败 rc!=0，原子写 tmp+fsync+`os.replace`）；一次写脚本，后续填数据/传参复跑。Markdown 仅叙事/人读说明；禁 `python3 -c`/heredoc 手拼改 JSON。task-planner 自身 `scripts/*.py` 仍 stdlib-only（`jsonschema` 仅 optional warn/degrade）；任务脚本可按需复用高频包（先确认环境、最小安装）。
