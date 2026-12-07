# Task Plan: [物理事实与交通合规核验任务]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,CurrentPhase,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,Notes,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）" -->
<!-- JSON 模板源(task-json-template-20261125)：skills/task-planner/templates/json/physics-compliance.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- planctl 派生口径(task-planctl-exec-surface-20261122)：本骨架数据经 python3 <skill>/scripts/planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->
<!-- template_type: physics-compliance -->
<!-- template_meta: {"type": "physics-compliance", "name": "物理合规核验", "summary": "判定审查工序：风险清单→逐镜合规核对→多态状态声明→修正路由→判定报告，纯审查零生成。", "scenarios": ["物理核验", "合规检查", "交通合规", "装备核对", "物理审查"], "features": ["风险清单", "逐镜合规核对", "多态状态声明", "修正路由", "判定报告"]} -->
<!-- 判定审查工序：风险清单→逐镜合规核对→多态状态声明→修正路由→判定报告。边界：纯审查零生成调用；缺陷重生成处置入 qc-defect/video-fix-type；完整词工序入 prompt-struct-type。触发词：物理核验/合规检查/交通合规/装备核对/物理审查 -->
<!-- 五要素：①编号原子步骤+显式状态定义（逐镜风险状态卡）+合规检（本模板即判定工序）+静默迭代（核对 FAIL 回改环）+验收判据（VC 表） -->
<!-- 交互：默认 interaction_mode: silent——核对与回改环静默；唯一合法打断=发现系统性风险面（建议全批冻结）时 STOP 与 Rule 28 D6 -->

<!-- plan_tier: standard -->
## Skill Activations
<!-- 模板声明激活的卫星（通用机制，零内容域写死）：格式 `- <skill-id>: <为何激活> | <phase 范围> | <触发条件>`；空模板写 `- (none): 无额外卫星激活`；项目侧可追加。 -->
- (none): 无额外卫星激活

## Goal
[一句话：对哪批镜头行/提示词做物理事实与交通合规判定，达成标准（逐镜判定报告+修正路由清单+零未处置 FAIL）]

## 任务分型（三选一）
| 型 | 场景 | 差异 |
|----|------|------|
| A 发批前预检 | 生成前镜头行/词判定 | 全镜序核对 |
| B 成图/成片后核验 | 对产出物判定 | 附加画面层证据（抽帧） |
| C 规则修订触发 | 同型 FAIL 复盘 | P1 并入判例归因 |

## ✅ Verification Contract
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|---------|
| VC-1 | 原子闭环：五相顺序；未出判定报告禁进生成/投产（预检前置） | Phase 链+报告文件 | task_plan |
| VC-2 | 显式状态定义：逐镜风险状态卡（镜号×风险类[骑行/水域/夜驾/载具态/开门/装备]×判定×证据），判定枚举 PASS/FAIL/WAIVED（waived 须条款依据） | 状态卡 grep 逐镜 | progress.md/报告 |
| VC-3 | 合规检（判定清单）：骑行全员头盔含后座/水域按场景补救生装备/行驶中禁开门与升顶落下锁定/危险驾驶动作零容忍/交通法规基线——逐镜逐条过 | 判定层（review-physics/safety）清单逐条 | 判定报告 |
| VC-4 | 静默迭代：FAIL 项路由修正（改剧本/改词/改状态声明）后复检环静默；复检仍 FAIL=升级 STOP（合法打断，附已尝试清单） | 修正路由行+复检环计数 | 判定报告 |
| VC-5 | 验收判据：多态状态声明块齐（V38 口径：每镜载具态/装备态/环境态显式）+判定报告 verdict=全 PASS 或 FAIL 项全部路由处置 | verdict 行+声明块 grep | 判定报告 |
| VC-6 | 登记收口：判定报告归档（批次×日期×verdict）；同型 FAIL ≥2 固化子句/条款；判例入 docs/experience/ | 归档行+固化记录 | docs/experience/ |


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


## Phases（五原子步骤）

### Phase 1: ① 风险清单提取
- [ ] 对象件（镜头行/提示词/画面）逐镜扫风险类（骑行/水域/夜驾/载具/装备/人群）；产出=风险清单（镜×风险类，状态：待核对）
- **V-N:** VC-2, VC-3
- **Status:** pending
- **Executor:** 判定执行体（子代理，清单提取）

### Phase 2: ② 逐镜合规核对
- [ ] 判定清单逐镜逐条核对（头盔含后座/救生装备/禁开门/升顶锁定/危险动作/交通法规）；画面核验场景附抽帧证据；产出=逐镜状态卡
- **V-N:** VC-3, VC-2
- **Status:** pending
- **Executor:** 判定执行体（review-physics/safety 判定层口径）

### Phase 3: ③ 多态状态声明核对
- [ ] 每镜载具态/装备态/环境态显式声明核对（缺声明=FAIL——状态先验污染防线）；产出=声明块核对行
- **V-N:** VC-5, VC-2
- **Status:** pending
- **Executor:** 判定执行体

### Phase 4: ④ 修正路由（FAIL 处置）
- [ ] FAIL 逐项路由：改剧本（script-dev 域）/改词（prompt-struct 域）/改状态声明（上游补块）；路由后复检环静默；系统性风险面=STOP 建议（合法打断）
- **V-N:** VC-4, VC-3
- **Status:** pending
- **Executor:** 判定执行体出路由+主进程复核

### Phase 5: ⑤ 判定报告与固化
- [ ] verdict 汇总（全 PASS/FAIL 全路由）；报告归档登记；同型 FAIL ≥2 固化子句与判例；单份收尾报告
- **V-N:** VC-6, VC-5
- **Status:** pending
- **Executor:** 主进程

## 🔗 隔离与静默纪律
- 判定执行体独立于被审对象的生产执行体（审查不同执行体，防自我背书）
- 静默环：复检环不呈送中间态；用户可见=系统性风险 STOP、批次末收尾报告
- waived 判定必须附条款依据行，禁无依据豁免

## ⚠️ 执行范围限制

| 类别 | 允许的文件 | 禁止 |
|------|-----------|------|
| 被审对象 | [镜头行/提示词/成图成片文件路径] | 非本批无关文件 |
| 判定产物 | 逐镜风险状态卡+判定报告（plans/task-{id}/*） | 根目录临时文件 |
| 修正路由 | 登记路由行（改剧本/改词/补状态声明） | 本工序直接改写被审对象 |
| 计划文件 | plans/task-{id}/* | 其他 plan 目录 |

## 📚 必要知识储备（均仓相对路径或技能名）
| 类别 | 名称/主题 | 定位 | 必读级别 | 已确认 |
|------|----------|------|---------|--------|
| 判定层 | physics 判定技能（成图/成片 QC 默认门+行驶禁开门锚例） | 仓库技能层 .zcode/skills/videop1-review-physics/ | 必读 | ☐ |
| 安全判定 | safety 判定技能 | 仓库技能层 .zcode/skills/videop1-review-safety/ | 必读 | ☐ |
| 基线 | 安全合规基线（头盔含后座/救生/危险动作）+状态链 | AGENTS.md 约束 7/9；docs/experience/ 判例 | 必读 | ☐ |
| 多态声明 | V38 多态状态声明块口径 | script-craft 判定清单 | 必读 | ☐ |
| 装备 | 装备三元组/道具状态锁 | script-craft V12/V13 | 参考 | ☐ |

- **调研需求三态（Rule 75.1/75.6）**：默认 **可选**——判定基线（头盔含后座/救生装备/行驶禁开门与升顶锁定/危险动作/交通法规）以仓内资产为准（videop1-review-physics·safety 判定层、AGENTS.md 约束 7/9、docs/experience/ 判例），零外部依赖；C 型规则修订触发若需核对外部法规条款 → 升为「必需」并登记检索关键词+渠道+预期产出到计划「🔍 调研需求与检索计划」区块后方可执行。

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
| physics-verdict.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2 |

**完整示例（可直接查看、可比对）**：

```json
{
  "batch": "ep01-precheck",
  "cards": [
    {"shot_id": "S01", "risk": "骑行", "verdict": "PASS", "evidence": "全员头盔含后座"},
    {"shot_id": "S02", "risk": "载具态", "verdict": "FAIL", "evidence": "行驶中车门开启"}
  ],
  "verdict": "FAIL",
  "routed": ["改词"]
}
```

**可复用模板（占位符版，供执行期复制）**：

```json
{
  "batch": "<PLACEHOLDER>",
  "cards": [
    {"shot_id": "<PLACEHOLDER>", "risk": "<PLACEHOLDER>", "verdict": "<PLACEHOLDER>", "evidence": "<PLACEHOLDER>"}
  ],
  "verdict": "<PLACEHOLDER>",
  "routed": ["<PLACEHOLDER>"]
}
```

填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
