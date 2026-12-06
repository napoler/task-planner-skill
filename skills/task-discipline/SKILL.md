---
name: task-discipline
description: 执行纪律与工作产物维护（执行纪律/错误闭环/证据面/调研/模板/反思/可靠性/能力沉淀/卫生/交互/超时/注释/来源锚/变更吸收/工作产物）
allowed-tools: "Read, Write, Edit, Bash, Grep, Glob"
---

# task-discipline — 执行纪律与工作产物维护

## 定位

管「执行过程的纪律与工作产物」——错误闭环/证据/调研/模板/反思/可靠性/能力沉淀/卫生/交互/超时/注释/来源锚/变更吸收等通用执行纪律。

## 域边界

**管**：除四文件数据流转（核心 task-planner，Rule 62）与子代理拆分/派发/调度（task-dispatch）之外的所有执行期纪律——决策前重读（Rule 4）、错误记账（Rule 6）、失败不重复（Rule 7）、新请求重规划（Rule 8/10）、错误提前暴露（Rule 9）、批量质量门控（Rule 18）、工作产物提交（Rule 27）、交互与询问门控（Rule 28）、上下文与工作文件维护（Rule 29）、错误学习闭环（Rule 31）、否决禁令追踪（Rule 32）、反思验证循环（Rule 33）、执行结论纪律（Rule 35）、技能修改保守化（Rule 36）、问题自主消解（Rule 41）、质量审查检测补充（Rule 42）、执行可靠性制度化（Rule 43）、默认项与自动超时（Rule 44）、注释完整性（Rule 45），及交付总结、根源解决、执行诚实、能力沉淀、用户指令优先、迭代测试、主动解决、周期回顾、上下文压力、裁决子代理化、呈报审批、来源锚、决策分级、变更吸收、总结审查、用户输入一致性、可测问题禁问、精准执行与极简改动、任务射程契约、前后逻辑一致性禁反言、规范再召回、非必要暂停禁令、惰性上抛禁令与不可用判词证据门、否定矛盾触发与上下文记录整理触发纪律、跨项目/跨目录操作授权纪律、临时目录统一与工作树内放纪律、git 使用加强纪律、新请求计划同步与反思门纪律等共 54 条已落盘全文（全文见规则索引；索引表 55 项含 Rule 107 待落盘）。

**不管**：
- 四文件内容本身（核心 task-planner，Rule 62）
- 子代理拆分/派发/并行/调度（task-dispatch）
- 媒体制作（media-planner）

## 卫星路由：task-discipline

域=执行过程纪律与工作产物维护。规则全文见 `references/critical-rules-discipline.md`（Rule 4,6,7,8,9,10,18,27,28,29,31,32,33,35,36,41,42,43,44,45,48,53,54,55,56,57,60,65,67,69,70,71,72,73,74,76,85,86,87,88,89,90,92,93,94,95,97,98,99,100,101,102,105,106）；触发：涉及执行纪律/错误闭环/证据面/调研/模板/反思/可靠性/能力沉淀/卫生/交互/超时/注释/来源锚/变更吸收/工作产物/产出文件尺寸与拆分时 Read 该文件；关键词：critical-rules-discipline 执行纪律 错误闭环 能力沉淀。
- md-edit-ops 指针（速查）：批量/结构化 markdown 修改优先走 md-edit-ops 指令单（Rule 106.6；apply-report 记 [recheck]）；裸 sed/python 0 命中即 FAIL。

## 规则索引

| 编号 | 标题 | 锚点 |
|------|------|------|
| 4 | 决策前重读计划 | `references/critical-rules-discipline.md` |
| 6 | 记全部错误 | 同上 |
| 7 | 永不重复失败 | 同上 |
| 8 | 新请求强制重新规划（三分类判定） | 同上 |
| 9 | 错误提前暴露 | 同上 |
| 10 | Scope 变更必重规划 | 同上 |
| 18 | 批量处理质量门控 | 同上 |
| 27 | 工作产物及时提交 | 同上 |
| 28 | 交互模式与询问门控 | 同上 |
| 29 | 上下文与工作文件主动维护 | 同上 |
| 31 | 错误学习闭环 | 同上 |
| 32 | 用户否决与禁令追踪 | 同上 |
| 33 | 解决→反思→验证迭代循环 | 同上 |
| 35 | 执行结论纪律 | 同上 |
| 36 | 技能修改保守化与功能删除防护 | 同上 |
| 41 | 问题自主消解与升级纪律 | 同上 |
| 42 | 质量审查技能主动检测与补充 | 同上 |
| 43 | 执行可靠性制度化 | 同上 |
| 44 | 用户选择点默认项与自动超时裁决 | 同上 |
| 45 | 注释完整性规范 | 同上 |
| 48 | 交付总结可定位性与实用性 | 同上 |
| 53 | 根源解决与决策管辖 | 同上 |
| 54 | 执行诚实性与即时执行纪律 | 同上 |
| 55 | 可复用能力落盘纪律 | 同上 |
| 56 | 用户指令优先与自动执行 | 同上 |
| 57 | 迭代测试轮次落盘纪律 | 同上 |
| 60 | 主动解决问题 | 同上 |
| 65 | 周期性回顾与前后对照 | 同上 |
| 67 | 上下文压力主动评估与会话交接纪律 | 同上 |
| 69 | 判断裁决子代理化与驳回打回纪律 | 同上 |
| 70 | 用户呈报可审批性纪律 | 同上 |
| 71 | 无源不写·空段占位·写必带锚纪律 | 同上 |
| 72 | 决策分级与用户打断纪律 | 同上 |
| 73 | 执行期决策对齐与不变量纪律 | 同上 |
| 74 | 变更吸收三判纪律 | 同上 |
| 76 | 总结阶段格式可读性与审查清单实体化纪律 | 同上 |
| 85 | 用户输入一致性纪律 | 同上 |
| 86 | 可测问题禁问与无推荐禁上抛 | 同上 |
| 87 | 精准执行与极简改动纪律 | 同上 |
| 88 | 任务射程契约 | 同上 |
| 89 | 前后逻辑一致性与已确立事实禁反言 | 同上 |
| 90 | 任务执行首尾 Git 双提交纪律 | 同上 |
| 92 | 产出文件尺寸纪律与优先拆分 | 同上 |
| 93 | 规范再召回纪律 | 同上 |
| 94 | 任务专注性与计划隔离纪律 | 同上 |
| 95 | 非必要暂停禁令与执行优先纪律 | 同上 |
| 97 | 惰性上抛禁令与不可用判词证据门（含 97.8 可用性断言四态·scope 限定与机器门） | 同上 |
| 98 | 否定矛盾触发与上下文记录整理触发纪律 | `references/critical-rules-discipline-part13.md` `### 98` 段（触发：遇否定矛盾表述或需触发上下文记录整理时；关键词：否定矛盾 上下文整理 记录） |
| 99 | 跨项目/跨目录操作授权纪律 | `references/critical-rules-discipline-part13.md` `### 99` 段（触发：执行跨项目/跨目录操作前需确认授权与边界时；关键词：跨项目 跨目录 授权 隔离） |
| 100 | 临时目录统一与工作树内放纪律 | `references/critical-rules-discipline-part13.md` `### 100` 段（触发：需要确定临时目录放置位置或工作树内放约束时；关键词：临时目录 工作树 放置） |
| 101 | git 使用加强纪律 | `references/critical-rules-discipline-part11.md` `### 101` 段（触发：涉及 git 操作规范/起点固定/合并解冲突时；关键词：git 规范 合并 冲突） |
| 102 | 新请求计划同步与反思门纪律 | `references/critical-rules-discipline-part11.md` `### 102` 段（触发：新请求到达需判定计划同步与反思门时；关键词：新请求 计划同步 反思门） |
| 105 | 可枚举集合全量枚举优先纪律（ls-first）·素材/资产等可枚举集合检索方式选择与零命中回退复核 | `references/critical-rules-discipline-part11.md` `### 105` 段（触发：检索可枚举素材/资产集合需先全量枚举再筛选时；关键词：ls-first 全量枚举 零命中复核） |
| 106 | 文档修改复检与 todo 驱动对齐纪律（写后回读/派生值基准/同文件二次回归/交付物本体验证/两组 todo B1-B11） | `references/critical-rules-discipline-part12.md` `### 106` 段（触发：文档/规则批量修改后需复检对齐与 todo 驱动验收时；关键词：文档复检 todo对齐 派生值基准） |
| 107 | 序列与长文连续性治理纪律（项目级大纲/设定库/知识库/脑图先行+动笔前全局检索+冲突禁静默覆盖+长文本优化策略） | 待落盘：全仓无 `### 107` 正文（索引预留，非可消费全文）；口径见 2026-11-17 序列连续性增强（触发：长篇/连载/系列内容创作需连续性治理与资产先行时；关键词：长文连续性 大纲 设定库 冲突裁决） |
| `references/critical-rules-discipline-part01.md` | discipline 分卷 01 | 触发：查阅该分卷覆盖规则时；关键词：discipline part01 |
| `references/critical-rules-discipline-part02.md` | discipline 分卷 02 | 触发：查阅该分卷覆盖规则时；关键词：discipline part02 |
| `references/critical-rules-discipline-part03.md` | discipline 分卷 03 | 触发：查阅该分卷覆盖规则时；关键词：discipline part03 |
| `references/critical-rules-discipline-part04.md` | discipline 分卷 04 | 触发：查阅该分卷覆盖规则时；关键词：discipline part04 |
| `references/critical-rules-discipline-part05.md` | discipline 分卷 05 | 触发：查阅该分卷覆盖规则时；关键词：discipline part05 |
| `references/critical-rules-discipline-part06.md` | discipline 分卷 06 | 触发：查阅该分卷覆盖规则时；关键词：discipline part06 |
| `references/critical-rules-discipline-part07.md` | discipline 分卷 07 | 触发：查阅该分卷覆盖规则时；关键词：discipline part07 |
| `references/critical-rules-discipline-part08.md` | discipline 分卷 08 | 触发：查阅该分卷覆盖规则时；关键词：discipline part08 |
| `references/critical-rules-discipline-part09.md` | discipline 分卷 09 | 触发：查阅该分卷覆盖规则时；关键词：discipline part09 |
| `references/critical-rules-discipline-part10.md` | discipline 分卷 10 | 触发：查阅该分卷覆盖规则时；关键词：discipline part10 |
| `references/critical-rules-discipline-part11.md` | discipline 分卷 11 | 触发：查阅该分卷覆盖规则时；关键词：discipline part11 |
| `references/critical-rules-discipline-part12.md` | discipline 分卷 12 | 触发：查阅该分卷覆盖规则时；关键词：discipline part12 |
| `references/critical-rules-discipline-part13.md` | discipline 分卷 13（Rule 98-100） | 触发：查阅该分卷覆盖规则时；关键词：discipline part13 |

**落盘状态（task-v171 批次进度）**：Rule 4,6,7,8,9,10,18,28,29,31,32,33,35,36,41,42,43,44,45 共 19 条已由 S15-S17 迁移落盘（源行区间与迁移注记见 `references/critical-rules-discipline.md` 头部）；Rule 27,48,53,54,55,56,57,60,65,67,69,70,71,72,73,74,76 属 v171 后续批次（S18+，均已落盘）；Rule 85（task-v175 用户输入一致性）、Rule 86（task-v177 可测问题禁问）与 Rule 87（task-v179 精准执行与极简改动）、Rule 88（task-v180 任务射程契约）与 Rule 89（task-v181 前后逻辑一致性禁反言）已后补落盘、Rule 90/92/93（task-v182/v185/v195）与 Rule 94（task-focus-plan-split-20261023 任务专注性与计划隔离）、Rule 95（task-nopause-execfirst-20261023 非必要暂停禁令与执行优先）与 Rule 97（task-lazy-escalation-20261102 惰性上抛禁令与不可用判词证据门）、Rule 98（task-ctxcorrect-20261103 否定矛盾触发与上下文记录整理触发纪律）与 Rule 99（task-crossprojauth-20261104 跨项目/跨目录操作授权纪律）与 Rule 100（task-crossprojauth-20261104-R2 临时目录统一与工作树内放纪律）与 Rule 101（task-crossprojauth-20261104-R3 git 使用加强纪律——起点原始数据固定提交+终点主动合并解冲突）已后补落盘、Rule 102（task-crossprojauth-20261104-R5 新请求计划同步与反思门纪律——五类判定+计划优先门+取消同步+痕迹累积）已后补落盘——本索引现共 54 条已落盘全文可消费（规则表 55 项含 Rule 107 索引预留、全文待落盘，不得按已落盘计；路由简表 54 项）。Rule 107 为序列与长文连续性治理的索引预留项（2026-11-17 增强口径：项目级资产+全局检索+冲突裁决），全仓无 `### 107` 正文，全文待落盘。

## 脚本

| 脚本 | 用途 |
|------|------|
| `scripts/plan-hygiene.sh` | plans/ 工作文件整理扫描（Rule 29.4 消费） |
| `scripts/capabilities/` | 能力沉淀脚本目录（Rule 55 消费面，随 S21 资产迁入） |

## 参考文档

- `references/critical-rules-discipline.md` — 54 条已落盘规则全文（索引另列 Rule 107 待落盘；含后补落盘的 Rule 85/86/87/88/89/90/92/93/94/95/97/98/99/100/101/102）
- `references/batch-quality-gate.md` — 批量质量门控细则（Rule 18 正文引用）；触发：涉及批量质量门控细则/Rule18 执行细则查阅时；关键词：batch-quality-gate 批量质量门控 Rule18
- `references/capability-registry.md` — 能力沉淀登记台账（随 S21 资产迁入）；触发：需要查阅或更新能力沉淀登记台账时；关键词：capability-registry 能力沉淀 登记台账
- `references/execution-recall-card.md` — 执行规范召回卡（Rule 93.1 唯一召回摘要；≤120 行，非权威摘要，权威原文见 critical-rules-*.md）；触发：需要快速回召执行规范摘要（非权威，权威以 critical-rules-*.md 为准）时；关键词：execution-recall-card 规范召回 摘要 Rule93.1

## 高危禁令（写入/删除/部署，P0 摘要）

- 禁止：主进程绕过派发直接写受管文件 → 替代：白名单外一律 `Agent()` 派发 executor。
- 禁止：未授权删除文件/目录 → 替代：移入 `trash/` 或先归档并获用户授权。
- 禁止：直接改部署位（~/.zcode 等）→ 替代：改仓库 `skills/` 源码 → 部署 → verify 对账。
- 三联细则：task-planner `references/review-prohibitions.md`（同类格式，适用于非审查面时按域改写）。

## 交付前必要步骤（P0，Rule 120）

本技能为规则/卫星型（无独立产物），执行或引用本技能后按 5 步收口，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 计划/被改文件当前全文，禁凭记忆作业。
2. [M] 产出回读：Read 改动实物逐条核对。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）零丢弃。
4. [M] 验证实跑：`bash ../task-planner/scripts/run-selftests.sh --only discipline`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引同步。
