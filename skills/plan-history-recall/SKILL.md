---
name: plan-history-recall
model: sonnet
description: 跨任务历史经验挖掘——从 plans/ 文档体系（含 archive/）+git 提交历史按需挖掘过往任务经验，产出证据锚齐全的简报供规划参考。触发：用户要求梳理过往任务/经验/教训（「梳理一下之前做过的 X」「之前有没有做过类似的」）；task-planner L1+ 规划期同类改造/既有机制扩展/曾犯错领域建议触发。不做中断恢复（plan-resume）、不做在途账本（progress-tracker）、不做外部调研缓存（research-kb）、不做全量沉淀库。
---

# plan-history-recall — 跨任务历史经验挖掘

从本仓 plans/ 计划档案（含 plans/archive/）+ git 提交历史，按主题挖掘过往任务「做了什么/什么成功/什么犯错」，产出可落盘的经验简报，作为后续任务规划的经验参考。

## 何时触发

- **显式**：用户要求梳理过往相关任务/经验/教训/成败。
- **建议**（task-planner L1+ 规划期指针）：新任务主题属同类改造、既有机制扩展、曾犯错领域。
- **不触发**：L0-T/mini 纯新增任务；主题与历史无关。

## 不做的事

- 只读纪律：禁写任何 plans/ 历史任务文件（唯一写入=§落盘 的消费方产物）。
- 不做中断恢复/续推（→ plan-resume）；不做在途进度账本（→ progress-tracker）；
  不做外部网络调研缓存（→ research-kb）；不做 knowledge/ 检索（→ 仓根 `scripts/kb-search.sh`）。
- 不做全量沉淀库/增量索引脚本（YAGNI，design §9）。

> 操作面通用禁令（三联：禁止项/为何错/正确替代）→ 详见 `../task-planner/references/review-prohibitions.md`；触发：执行门控、写文件、判废、放行或生成审查结论时 Read 该文件。

## 工作流（五步）

### 1 输入解析
输入=主题/问题（必需）+范围（可选，默认 `$PWD/plans/` 含 `plans/archive/`）。

### 2 路由（主进程）
- 通道 A：grep INDEX.md 主表（Task ID|Status|Goal 列）匹配主题关键词。
- 通道 B：`git log --oneline --grep "<关键词>"` 反查 subject 括号内 task-id。
- 两路并集 → 候选任务清单 **候选任务 ≤8**（按相关性排序，③ 自由判断：强模型依赖，需 sonnet 及以上；降档到 haiku/fast 时改为按 INDEX 关键词命中数 + 最近 last_update 排序；排除项留一句理由，禁盲搜漏合规件）。

### 3 并行挖掘派发（history-miner 伴飞子代理）
- **≤3 并行**，**每代理 ≤3 任务**；超 8 个候选 → 分轮，按轮合并简报。
- 派发材料包（Rule 35.3）：任务目录清单（绝对路径）+主题+卡片落盘路径+八字段返回要求。
- 子代理逐任务读五文档（task_plan/findings/progress/user-session-log/knowledge-brief，按需分段读+关键段定向 grep（如 grep -n '^## \|Decisions' 定位证据段）；行号锚必须 ≤ wc -l）+
  `git log --grep "<task-id>"` 提交面 → 按 references/experience-card-schema.md 产卡落盘；触发：history-miner 产出经验卡前需遵循卡片字段与证据锚契约时；关键词：experience-card 经验卡 证据锚。

### 4 综合简报（主进程）
按 references/brief-template.md 填充（触发：主进程汇总简报前需遵循简报结构与证据锚要求时；关键词：brief-template 历史简报 证据锚），**简报 ≤150 行**：
跨任务结论四维（成功模式/失败教训频次与根因聚类/用户偏好演变/可复用资产）——③ 自由判断：强模型依赖，需 sonnet 及以上；降档时只做逐卡摘录不做跨任务聚类（并标注「未聚类」）；
每条结论必须带证据锚（卡路径+源文件:行号）；无锚结论禁写，查不到的字段如实标「未查到」。

### 5 落盘
- 任务上下文内（规划期）：`<plans>/<消费任务id>/history-recall/cards/<task-id>.md` + `<plans>/<消费任务id>/history-recall/history-brief.md`
- 独立咨询：`plans/history-recall/<topic>-<date>/`（cards/ + brief.md）

## 失败兜底

| 失败 | 兜底 |
|------|------|
| INDEX.md 缺失/新项目空仓 | 降级纯 `git log --grep` 扫描+简报注明降级原因 |
| **目标文件/计划文件当前缺失** | **先 Git 历史取证**（`git log --all --full-history -- <p>`、`--diff-filter=D`、`git show <sha>:<path>`，或 `skills/research-channels/scripts/research-sweep.sh`）再判「无相关历史」；跳过取证直接降级=A9 推诿（Rule 97.8.8） |
| history-miner 失败 | 重派 1 次 → 仍败主进程直读（≤2 任务）并在简报留痕 |
| 候选零命中 | 如实产出「无相关历史」简报+已查维度清单（禁编造相关性） |
| 子代理产出存疑 | 主进程盘上抽查 ≥3 条证据锚（路径+行号命中才采信；虚假=记 Error Log 并重派） |

## 成本护栏（硬数字）

候选任务 ≤8；history-miner ≤3 并行 × 每代理 ≤3 任务；简报 ≤150 行；经验卡 ≤60 行/卡。

## 与其他 skill 的关系

| 技能 | 边界 |
|------|------|
| plan-resume | 它管中断计划续推（恢复执行视角）；本技能只读提炼经验，不推进任何计划 |
| progress-tracker | 它管项目级在途/完成事实账本；本技能挖过程经验（成败/教训/偏好） |
| research-kb / kb-search.sh | 它们管外部调研缓存与 knowledge/ 域；本技能域=plans/ 档案+git 历史 |
| task-planner Rule 93/84.14 | 单任务执行期召回/收口回读；本技能是跨任务经验层（互补非替代） |

## 参考

- 设计来源=源仓 plans/ 档案（非运行期依赖）
- 卡契约：references/experience-card-schema.md（触发：产出或审阅经验卡需按字段/证据锚规范时；关键词：experience-card schema 经验卡）；简报契约：references/brief-template.md（触发：生成或审阅历史简报需按模板结构/证据要求时；关键词：brief-template 简报 模板）
- 派发执行体：../task-planner/companion/agents/history-miner.md（伴飞，只读+卡落盘）
- **硬阻断门**：`scripts/check-decision-recall.sh <plan-dir>`（rc=1=缺召回卡/跨计划召回不全/否定锚缺失/锚造假即阻断；rc=2=输入错误；自检脚本 `scripts/selftest-decision-recall.sh`）；触发：任何 2+ 方案/选项/推荐呈报前、任务收尾 collect 前，以及本技能把历史裁决作为结论引用前；关键词：decision-recall 否定锚 召回卡 历史裁决。该门只读 findings.md，不写计划文件（不与「只读纪律」冲突）。

## 交付前必要步骤（P0，Rule 120）

产出交付前按 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 目标文件/数据当前全文，禁凭记忆/旧副本作业。
2. [M] 产出回读：Read 本次产出实物，逐条比对预期结果。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）+ 引用面 + 多副本 diff 零差异。
4. [M] 验证实跑：`Read 产出 + grep 关键锚`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引/登记同步落盘，禁只执行不记录。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
