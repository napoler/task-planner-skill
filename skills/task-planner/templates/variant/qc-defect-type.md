# Task Plan: [质量审查与缺陷检测任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,执行范围限制,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/qc-defect.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: qc-defect -->
<!-- template_meta: {"type": "qc-defect", "name": "质量审查与缺陷检测", "summary": "质检工序：抽样拆批→机检→亲检→四维归因→最小范围处置→判例固化。", "scenarios": ["质检/QC", "缺陷检测", "成片审查", "择优", "产出件质量审查"], "features": ["抽样拆批", "机检与亲检", "四维归因", "最小范围处置", "判例固化"]} -->
<!-- 质检工序：抽样拆批→机检→亲检→四维归因→最小范围处置→判例固化。边界：判定与处置路由（重生成执行入 image-type/video-fix-type 生产域）；单一资产补制入 multiview-ref-type。触发词：质检/QC/缺陷检测/成片审查/择优 -->
<!-- 五要素：①编号原子步骤+显式状态定义（逐件质检卡+处置枚举）+合规检（双硬错误+风格+一致性）+静默迭代（QC-重抽环 0 打断）+验收判据（VC 表） -->
<!-- 交互：默认 interaction_mode: silent——QC 与重抽修正环静默；唯一合法打断=全量级缺陷（须用户显式批准 full-regen）与预算冻结 STOP、Rule 28 D6 -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：对哪批产出件（图/片）质检并出处置清单，达成标准（逐件质检卡齐+FAIL 全路由+判例固化）]

## 任务分型（三选一）
| 型 | 场景 | 差异 |
|----|------|------|
| A 成图质检 | 图片批交付前 | 机检 ≤4 图/批+亲检择优 |
| B 成片质检 | 视频段/成片判定 | 四趟协议×五层判据（video-qc 口径） |
| C 缺陷专案 | 用户指认/复现缺陷 | P1 并入归因；最小范围处置 |

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 原子闭环：六相顺序；未过质检件禁交付/入台账/进下游（先 QC 后展示） | Phase 链+质检卡 | task_plan |
| VC-2 | 显式状态定义：逐件质检卡（件名×检种×结论枚举 PASS/FAIL/WAIVED×缺陷分类×处置枚举[剪辑补救/段级重生成/整件重生成/全量例外]） | 质检卡 grep | progress.md |
| VC-3 | 合规检：双硬错误（事实逻辑+解剖）逐件必检；水印乱码/风格漂移/元素缺失/一致性偏离分类判；机检 ≤4 图/批拆批纪律 | 机检输出+亲检记录 | tmp/qc+progress.md |
| VC-4 | 静默迭代：FAIL 处置回生产域修正环（静默）；复检闭环至 PASS；同型缺陷 ≥2=模板级（先固化子句再分流） | 复检环计数+固化记录 | progress.md |
| VC-5 | 验收判据：主进程 Read 亲检=机判之上的前置仲裁（机判=参考项，判例 visual-audit-discipline）；择优件=亲检记录在案；处置=最小范围四级阶梯（能小不大，全量=用户显式批准登记） | 亲检行+处置登记 | progress.md+Decisions |
| VC-6 | 登记收口：质检报告归档（批×verdict）；PASS 件入台账；FAIL 件按处置路由移交；判例入 docs/experience/ | 报告+台账行 | 报告+output 台账 |


## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）

> **规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
> **执行体**：Skill("research-channels")；第 0 步 `bash {{TASK_PLANNER_ROOT}}/scripts/project-inventory.sh --check`；一键四层 `bash {{TASK_PLANNER_ROOT}}/scripts/research-sweep.sh --layers local,history,corpus`（留 META 证据）
> **产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）

| 调研点 | 通道层(0索引/1声明源/2历史/3corpus) | 本地锚(path:line/corpus:/history:) | 结论 |
|---|---|---|---|
| <na+理由 或 按通道层填写> | | | |

## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）

> **规格**：Rule 75.3（现成方案优先）· 75.4（GitHub 优先）· 75.10（降级链）· Rule 130（调研先行与来源等价）
> **执行体**：Skill("plan-research-router")（Web/GitHub 路由）（降级链以 SOP 为准，禁双源复制）
> **轮子检查**：候选落 research[]：note 含 [wheel-check] + decision=reuse|adapt|build + source 可解析锚（F7 门校验 enforce）
> **不可用兜底**：`probe-channel.sh --channel network` 留 UNREACHABLE → 允许参考等价（内仓判例锚 / [unverified-reference] 标注），禁凭无锚记忆断言
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）

| 调研点(现成方案候选) | 外部锚(URL/库名/issue) 或 参考声明 | 决策(reuse/adapt/build) | 理由 |
|---|---|---|---|
| <na+理由 或 填写> | | | |


## 📐 评级契约（Rule 50）
<!-- WHAT: 复合内容要求（存在性+程度/强度）的逐条评级契约——原子验收条目表+逐条评级+程度双向判+加权判定。 WHY: 任务书随附的原子验收条目表是 QC 判定输入（补「需求清单+生成产物→逐需求判定」断链，Rule 50.5）；条款文本以 critical-rules.md Rule 50（50.1-50.6）为准 -->
任务书携带复合内容要求时，按**原子验收条目表**逐条评级后汇入质检卡：

| 条目 | 类型（存在性 P / 程度 E） | 层级（硬约束 H / 评分项 S） | 权重 | 判定刻度 | 评级 |
|------|------|------|------|---------|------|
| 逐条列出 | P / E（程度约束词显式成条，未标注层级默认 H） | H / S | 必过 / 1-5 分 | 条目级刻度定义 | PASS / PARTIAL / FAIL |

- **逐条评级 + 程度双向判**：每条按判定刻度评级；程度（E）条目双向判——过显眼（超上限）→ FAIL，低到不可见（低于下限）→ 亦 FAIL（连带违反对应 P 条目）；落在目标区间 → PASS。
- **加权判定**：全 H 过 + S 加权 ≥ 阈值 → 条级 PASS；H 类任一 FAIL = 整体 FAIL，不受 S 加权补偿（Rule 50.4，阈值/权重刻度仿 methodology.md Q4 五维评分卡）。
- **样例（泪痣案例）**：「人物脸上有泪痣」= P/H，必过（有=1 / 无=0）；「泪痣不注意看不到」= E/H，必过，显隐度刻度 0（不可见）…5（极显眼），目标区=不显眼——过显眼=FAIL / 不可见亦=FAIL。

## Phases（六原子步骤）

### Phase 1: ① 抽样与拆批
- [ ] 全件清点入检（件名×源任务×版本）；机检拆批（≤4 图/批，sheet 锚不离批）；产出=入检清单（状态：待机检）
- **V-N:** VC-2, VC-3
- **Status:** pending
- **Executor:** QC 执行体（子代理）

### Phase 2: ② 机检
- [ ] tools/qc.py 逐批机检（八类判据）；产出=机检原始结论（状态：待亲检）
- **V-N:** VC-3, VC-2
- **Status:** pending
- **Executor:** QC 执行体

### Phase 3: ③ 主进程亲检
- [ ] 逐件 Read 亲检（机判之上前置仲裁）；机检满分仍错=以亲检为准（判例）；产出=质检卡（状态：待归因）
- **V-N:** VC-5, VC-3
- **Status:** pending
- **Executor:** 主进程亲检

### Phase 4: ④ 缺陷归因
- [ ] FAIL 件四维归因（提示词缺陷/模型随机/参考带入/规格缺陷）；同型 ≥2 判模板级；产出=归因表
- **V-N:** VC-4, VC-2
- **Status:** pending
- **Executor:** QC 执行体出表+主进程复核

### Phase 5: ⑤ 最小范围处置路由
- [ ] 四级阶梯分流（剪辑补救 0 生成/片内段级重生成/整件重生成/全量例外=用户显式批准登记）；路由单发对应生产域；产出=处置清单
- **V-N:** VC-5, VC-4
- **Status:** pending
- **Executor:** 主进程（路由裁决）

### Phase 6: ⑥ 复检闭环与判例固化
- [ ] 修正件回 P1 复检环（静默）至 PASS；同型缺陷固化子句/模板件；判例入 docs/experience/；质检报告归档+台账收口
- **V-N:** VC-4, VC-6
- **Status:** pending
- **Executor:** QC 执行体+主进程

## 🔗 隔离与静默纪律
- QC 执行体独立于生产执行体；亲检=主进程；处置路由=主进程（子代理无权裁决处置级）
- 静默环：复检环不呈送中间态；用户可见=全量例外请求、预算冻结 STOP、批次末质检报告
- 先 QC 后展示；机检满分不豁免亲检

## 📚 必要知识储备（均仓相对路径或技能名）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 成片判定 | video-qc 技能（四趟协议×五层判据×可用性分级） | 仓库技能层 .zcode/skills/videop1-video-qc/ | 必读 | ☐ |
| 图检 | review-image 判定+机检拆批 ≤4 配方 | 仓库技能层 .zcode/skills/videop1-review-image/；tools/README.md | 必读 | ☐ |
| 处置 | 最小范围四级阶梯/seam 边界 | videop1-video-fix 技能；AGENTS.md 约束 17 | 必读 | ☐ |
| 判例 | 双硬错误/择优/亲检前置判例链 | docs/experience/ | 参考 | ☐ |
| 工具 | qc.py/img_compare/edit.py | tools/README.md | 必读 | ☐ |

## 🚨 Drift Log
| 时间 | 检测结果 | 涉及VC | 结论 |
|------|---------|--------|------|
|      |          |        |      |

## 📊 委派统计（Rule 25.4 — 终验前必填）
<!-- 
  WHAT: 本计划子代理 vs 主进程的执行分布统计。
  WHY: 子代理占比需要可见反馈闭环;委派率 < config.json#delegation_rate_floor(默认 0.7)或含白名单外理由 → outcome 最高 PARTIAL(白名单见 critical-rules.md Rule 25.3)。
  WHEN: 每个 Phase complete 后更新;终验交付前必须完整。
-->
| 字段 | 值 |
|------|-----|
| 子代理执行 Phase 数 / 总 Phase 数 |  /  |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
<!--
  WHEN: 每次 Agent() 派发前填一行;子代理返回 30s 内主进程必须 Read 实际产出 + 紧邻 Edit findings.md 回填结论(「findings 落点」列记段落锚点),两动作完成才在「备注」列勾 verify_done;failed/timeout 行必须回填 checkpoint 路径列(Rule 22.8.4)
  WHY: 子代理规模限制 + 交接文件保障(Rule 22);findings 回填绑定(Rule 19.1/22.5)防止结论只留会话记忆
  状态枚举: queued/pending/running/done/partial/timeout/failed/blocked/scaling-redispatch(22.3.1 provider 失败改派)
  列说明: 备注列 = 低频列折叠单列(rescue 换档挽救记录 档位/结果/时间,failed|timeout 行必填,Rule 22.7;retry_count = 22.3 retry_limit 计数,初值 0,每次重试 +1;verify_done☐ = Read 产出 + findings 复核/回填双条件,Rule 22.5)——字段内容不删,仅列位折叠;verify_done 无机器消费(grep 实证 scripts/*.sh 除 selftest 零命中),为人工义务,不声称机器门
  派发 prompt 八字段模板: templates/subagent_dispatch.md
  # [2026-09-27 task-v091 B-2] 单写者澄清+Handoff 低频列折叠（verify_done 无机器消费如实披露）
-->

| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|------|--------------|----------------|------|--------------|---------------|--------------|----------------|------------------------|
| 1 | | | | queued | | | | | - / 0 / ☐ |
| 2 | | | | | | | | | - / 0 / ☐ |
| 3 | | | | | | | | | - / 0 / ☐ |

## 🎯 Goal 单元表（Rule 66.1 — attest 获批后填写）
| goal-id | 任务名 | 目标（≤1 句） | 完整验证方式（可复现） | 对应 S-unit/Phase | 状态 |
|---------|--------|--------------|------------------------|------------------|------|
| G1 |  |  |  |  | pending |

## Phases 派发表骨架（S-unit 10 列固定列序——check-plan-dispatch.sh $4/$5/$7/$8 定位，禁增列/禁单元格管道转义；类别=目标列内（An）前缀）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|----|------------|------------------------|-------------|---------|------|------|------|------|------|
| S1 | （A6） | 继承 |  |  | 10min | 1f/10l/10min | 无 | - | pending |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|------|-----|
| `total` | n/a（<一句理由>） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:无共享写 / Q3:能 |
| `rollback_point` | <worktree 分支，合并前可弃> |

## 🧩 输出示例与格式契约（Rule 113）
> **展示义务（Rule 113.10 · 项目级强制）**：先向用户展示至少一个完整产出示例实物（真实路径/可读代码块 + 同结构占位模板 + 审查命令与预期输出），再写条款；权威形态=`examples/json-template-upgrade/review.md`；禁仅标题 token。
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入），由 `python3 <skill>/scripts/planctl.py render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。

| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| qc-report.md | Markdown 表格 | 见下方示例代码块 | 见下方模板代码块 | VC-2, VC-3, VC-5 |

**完整示例（可直接查看、可比对）**：

```markdown
| 件名 | 检种 | 结论 | 缺陷分类 | 处置 |
|------|------|------|----------|------|
| ep01-shot03.png | 机检+亲检 | FAIL | 元素缺失 | 整件重生成 |
| ep01-shot04.png | 机检+亲检 | PASS | 无 | 入台账 |
| ep01-shot05.png | 机检+亲检 | FAIL | 风格漂移 | 段级重生成 |
| ep01-shot06.png | 机检+亲检 | WAIVED | 水印乱码 | 全量例外（用户已批准） |
```

**可复用模板（占位符版，供执行期复制）**：

```markdown
| 件名 | 检种 | 结论 | 缺陷分类 | 处置 |
|------|------|------|----------|------|
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
| <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> | <PLACEHOLDER> |
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
