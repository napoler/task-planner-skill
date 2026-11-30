# sem-discipline 合规审计报告（只读）

- 审计范围：`skills/task-discipline`、`skills/task-dispatch`、`skills/task-drift-guard`（仅 Read/命令取证，未修改 `skills/**` 与部署位）
- 审计时间：2026-11-29（会话实跑）
- 标准来源：`/home/terry/.zcode/skills/skill-fix/SKILL.md`、`references/standard-87~92`、`references/audit-workflow-details.md`（G18/G20/G21/G24-G33）、`references/sop-rigor-audit.md`、`references/verification-completeness-audit.md`
- 机器结果：`plans/task-skill-compliance-audit-20261129/drift/{task-discipline,task-dispatch,task-drift-guard}.json`
- 铁律声明：本报告只报不改；证据均来自 Read 或命令实跑；存疑处标注「未验证」；**detector 候选 ≠ FAIL**（S88/S89/S92 机械候选需智能层裁决）。

## 0. 实测基线（证据）

| 对象 | 字节 | 机器信号（drift JSON） |
|---|---:|---|
| `skills/task-discipline/SKILL.md` | 11210 | S87 `over_budget=true`（budget 10000）；wiring_missing=3 |
| `skills/task-discipline/references/critical-rules-discipline.md` | 286587 | S92 `over_budget=true` ratio 9.55；S88 candidates=45；S85 T4=1 |
| `skills/task-discipline/references/batch-quality-gate.md` | 13156 | S92 PASS |
| `skills/task-dispatch/SKILL.md` | 4642 | S87 PASS；wiring_missing=3 |
| `skills/task-dispatch/references/critical-rules-dispatch.md` | 109238 | S92 `over_budget=true` ratio 3.64；S88 candidates=22；S85 T4=1 |
| `skills/task-drift-guard/SKILL.md` | 5056 | S87 PASS；wiring_missing=3 |
| `skills/task-drift-guard/references/critical-rules-drift.md` | 15730 | S92 PASS；S88 candidates=2 |

取证命令：

```bash
wc -c skills/task-discipline/SKILL.md skills/task-discipline/references/critical-rules-discipline.md \
     skills/task-discipline/references/batch-quality-gate.md skills/task-dispatch/SKILL.md \
     skills/task-dispatch/references/critical-rules-dispatch.md skills/task-drift-guard/SKILL.md \
     skills/task-drift-guard/references/critical-rules-drift.md
python3 -m json.tool plans/task-skill-compliance-audit-20261129/drift/task-discipline.json >/dev/null
python3 -m json.tool plans/task-skill-compliance-audit-20261129/drift/task-dispatch.json >/dev/null
python3 -m json.tool plans/task-skill-compliance-audit-20261129/drift/task-drift-guard.json >/dev/null
```

> 观测偏差（未验证影响）：用户提示“critical-rules-discipline.md 67 条规则”；实测 `^### \d+` 顶层规则编号为 54 个（`[4,6,7,8,9,10,18,27,28,29,31,32,33,35,36,41,42,43,44,45,48,53,54,55,56,57,60,65,67,69,70,71,72,73,74,76,85,86,87,88,89,90,92,93,94,95,97,98,99,100,101,102,105,106]`），与 SKILL.md 第 87 行“本索引现共 54 条全文可消费”一致。下文 S92 映射按**实测 54 条顶层规则**给出，并将该计数差异登记为 DISC-01。

---

## 1. S92 切分映射（Standard 92，硬门）

### 1.1 task-discipline `references/critical-rules-discipline.md`（286,587B, ratio 9.55, 实测 54 顶层规则）

**切分目标**：每个分片 ≤ 30,000B（`config.json thresholds.subdoc_budget_bytes`）；按规则主题簇切分，禁止把一条规则/一张表切成两半；切分后补 S90 三要素指针 + S80 frontmatter/路由同步；原文件保留 ≤2KB 索引 stub（S64 防悬空）。

| 单元 | 目标文件 | 规则号区间 / 内容 | 行区间（实测） | 字节（实测） | 复测目标 |
|---:|---|---|---:|---:|---:|
| 1 | `references/critical-rules-discipline-00-index.md` | 索引 stub：域声明、适用范围、分片路由表（路径+简介+触发）、权威版本说明；不承载规则正文 | 替换原文件为 ≤2KB stub | ≤2048 | PASS |
| 2 | `references/critical-rules-discipline-01-planning-errors.md` | Rule 4,6,7,8,9,10,18（决策重读/错误记账/不重复失败/新请求重规划/错误暴露/Scope 重规划/批量质量门控） | 9-49 | 11,150 | PASS |
| 3 | `references/critical-rules-discipline-02-interaction-context.md` | Rule 28,29（交互模式与询问门控、上下文与工作文件维护） | 50-78 | 23,998 | PASS（若接近阈值可把 28.2.2/28.8/28.9 长子条独立为附录片段，但需保持规则内完整） |
| 4 | `references/critical-rules-discipline-03-learning-veto-reflect.md` | Rule 31,32,33,35,36（错误学习闭环/否决禁令/反思验证/执行结论/技能修改保守化） | 79-137 | 21,741 | PASS |
| 5 | `references/critical-rules-discipline-04-resolution-quality.md` | Rule 41,42,43,44,45（问题自主消解/质量审查检测/执行可靠性/默认项超时/注释完整性） | 138-212 | 33,485 | **需二次切分**（>30K）→ 04a: Rule 41-43 (18,866B), 04b: Rule 44-45 (14,619B) |
| 6 | `references/critical-rules-discipline-05-delivery-honesty.md` | Rule 27,48,53,54,55,56,57,60（工作产物提交/交付总结/根源解决/执行诚实/能力沉淀/用户指令优先/迭代测试/主动解决） | 213-343 | 31,623 | **需二次切分** → 05a: Rule 27,48,53,54 (17,503B), 05b: Rule 55,56,57,60 (15,220B) |
| 7 | `references/critical-rules-discipline-06-review-alignment.md` | Rule 65,67,69,70,71,72,73（周期回顾/上下文压力/裁决子代理化/呈报审批/无源不写/决策分级/对齐不变量） | 344-488 | 28,383 | PASS |
| 8 | `references/critical-rules-discipline-07-scope-consistency.md` | Rule 74,76,85,86,87,88,89（变更吸收/总结审查/用户输入一致性/可测禁问/精准执行/任务射程/前后逻辑一致性） | 489-577 | 30,929 | **边界超限**（+929B）→ 将 Rule 76(2,207B) 移入 06b 或 08a，复测 |
| 9 | `references/critical-rules-discipline-08-git-hygiene.md` | Rule 90,92,93,94,95,97（首尾Git双提交/文件尺寸/规范再召回/任务专注隔离/非必要暂停/惰性上抛） | 578-661 | 37,157 | **需二次切分** → 08a: Rule 90,92,93 (11,969B), 08b: Rule 94,95,97 (25,269B) |
| 10 | `references/critical-rules-discipline-09-boundary-ops.md` | Rule 98,99,100,101,102（否定矛盾触发/跨项目授权/临时目录与worktree/ git加强/新请求计划同步） | 662-730 | 35,328 | **需二次切分** → 09a: Rule 98,99,100 (18,409B), 09b: Rule 101,102 (16,919B) |
| 11 | `references/critical-rules-discipline-10-doc-enum.md` | Rule 105,106（可枚举全量枚举/文档修改复检与todo驱动对齐） | 731-806 | 26,562 | PASS |

**切分后形态（满足“≥10 切分单元”且每片 ≤30K）**：

| 最终片 | 规则覆盖 | 预估字节 | 说明 |
|---|---|---:|---|
| `...-00-index.md` | 路由索引 stub | ≤2048 | 原文件名保留为 stub，防 S64 悬空 |
| `...-01-planning-errors.md` | 4,6,7,8,9,10,18 | 11,150 | 主题：规划/错误/重规划 |
| `...-02-interaction-context.md` | 28,29 | 23,998 | 主题：交互门控/上下文卫生 |
| `...-03-learning-veto-reflect.md` | 31,32,33,35,36 | 21,741 | 主题：学习闭环/保守化 |
| `...-04a-resolution-reliability.md` | 41,42,43 | 18,866 | 主题：自主消解/质量审查/可靠性 |
| `...-04b-defaults-annotation.md` | 44,45 | 14,619 | 主题：默认超时/注释规范 |
| `...-05a-delivery-honesty.md` | 27,48,53,54 | 17,503 | 主题：提交/总结/根源/诚实 |
| `...-05b-capability-exec.md` | 55,56,57,60 | 15,220 | 主题：能力沉淀/指令优先/迭代/主动解决 |
| `...-06-review-alignment.md` | 65,67,69,70,71,72,73 | 28,383 | 主题：回顾/压力/裁决/呈报/锚/分级/对齐 |
| `...-07-scope-consistency.md` | 74,76,85,86,87,88,89 | 30,929 | **边界值**：实施时将 Rule 76 移 06 尾或拆 07a/07b 使两片均 ≤30K |
| `...-08a-git-discipline.md` | 90,92,93 | 11,969 | 主题：git/尺寸/召回 |
| `...-08b-focus-pause.md` | 94,95,97 | 25,269 | 主题：专注隔离/执行优先/惰性上抛 |
| `...-09a-boundary-auth.md` | 98,99,100 | 18,409 | 主题：矛盾触发/跨项目授权/tmp与worktree |
| `...-09b-git-sync.md` | 101,102 | 16,919 | 主题：git加强/新请求计划同步 |
| `...-10-doc-enum.md` | 105,106 | 26,562 | 主题：全量枚举/文档复检todo对齐 |

> 共 15 个物理分片 + 1 个索引 stub = 16 个文件，≥10 单元要求满足；其中 07 需实施时微调（移动 Rule 76 或再拆）以严格 ≤30K。

### 1.2 task-dispatch `references/critical-rules-dispatch.md`（109,238B, ratio 3.64, 15 顶层规则）

| 最终片 | 目标文件 | 规则号区间 / 内容 | 行区间（实测） | 字节（实测） | 复测目标 |
|---:|---|---|---:|---:|---:|
| 1 | `references/critical-rules-dispatch-00-index.md` | 索引 stub：15 条规则路由表（路径+简介+触发） | stub | ≤2048 | PASS |
| 2 | `references/critical-rules-dispatch-01-isolation.md` | Rule 12,13,14（冲突隔离/子代理隔离/代码编辑派子代理） | 7-16 | 2,177 | PASS |
| 3 | `references/critical-rules-dispatch-02-split-model.md` | Rule 21（子任务拆分与模型分工） | 17-47 | 12,390 | PASS |
| 4 | `references/critical-rules-dispatch-03-contract.md` | Rule 22,23（子代理规模限制与交接文件、并行任务检测与冲突规避） | 48-106 | 33,513 | **需二次切分** → 03a: Rule 22 (26,270B), 03b: Rule 23 (7,243B) |
| 5 | `references/critical-rules-dispatch-04-gate-focus.md` | Rule 25,46,52（委派门控/单任务专注度/执行体专业化） | 107-154 | 12,570 | PASS |
| 6 | `references/critical-rules-dispatch-05-granularity-skill.md` | Rule 59,68（拆分粒度硬门与技能伴飞/依赖分析并行分组） | 155-194 | 15,763 | PASS |
| 7 | `references/critical-rules-dispatch-06-activation-qc.md` | Rule 96,103,104（子代理激活默认档/双轮质检/使用点显式标注） | 195-311 | 25,352 | PASS |
| 8 | `references/critical-rules-dispatch-07-tier-matching.md` | Rule 110（任务分级×模型档位强制匹配） | 312-331 | 7,122 | PASS |

**切分后形态（≥10 单元）**：将 03a 再按 Rule 22 子条拆为 `03a-contract-core.md`（22.1-22.4f，约 14K）+ `03b-contract-checkpoint.md`（22.5-22.8+瞬态合并规则，约 12K），03b 原 Rule 23 改为 `03c-parallel-conflict.md`（7,243B）；或将 06 拆为 59/68 两片。推荐最终 11 片：

`00-index, 01-isolation, 02-split-model, 03a-contract-return, 03b-contract-checkpoint, 03c-parallel-conflict, 04-gate-focus, 05-granularity-skill, 06-parallel-grouping, 07-activation-qc, 08-markup-tier` —— 共 11 片，均可控 ≤30K（03a 实施时按 22.x 子条边界复测）。

### 1.3 索引/路由文件保留方式（S92 §3/S80/S90）

1. **原文件保留为索引 stub**：`critical-rules-discipline.md` / `critical-rules-dispatch.md` 不删除，替换为 ≤2KB 路由索引（域声明 + 分片表 `路径|规则范围|简介|触发` + “权威正文见分片”声明）。目的：消除既有引用悬空（S64）。
2. **SKILL.md 路由同步**：`## 卫星路由` / `## 参考文档` / 规则索引锚点改为“索引 stub + 分片按需加载”；每个分片在 SKILL.md 或索引 stub 中具备 S90 三要素（路径+简介+触发）。
3. **frontmatter references 同步**：各 SKILL.md `references:` 登记索引 stub 与新增分片（S80）。
4. **消费者更新**：`grep -rl 'critical-rules-discipline.md' skills/task-discipline` 等命中点逐一核销，区分“需要全文”改为“按规则号路由到分片”。
5. **验证**：切分后 `wc -c` 复测每片 ≤30000；`detect_drift.ts` 的 `subdoc_budget.over_budget` 清空；`bash -n`/selftest 不受影响（规则文本迁移不改脚本逻辑）。

---

## 2. S87 task-discipline 入口瘦身映射（11,210B > 10,000B）

### 2.1 现状证据

```bash
wc -c skills/task-discipline/SKILL.md  # 11210
```

drift JSON：`entry_budget.over_budget=true, wiring_missing=[frontmatter references / routing: standard-87-entry-budget.md, entry routing: Standard 87, entry summary: 10000-byte hard budget]`。

SKILL.md 段落字节分布（实测）：

| 行区间 | 字节 | 段落 | 瘦身建议 |
|---:|---:|---|---|
| 1-7 | 273 | frontmatter | 保留；补 S87 routing 引用 |
| 8-26 | 3696 | 定位/域边界/卫星路由 | 压缩为 6-8 行摘要；域边界长清单移 references |
| 27-88 | 4434 | 规则索引（54 行表） | **主迁移对象**：迁入 `references/critical-rules-discipline-00-index.md` 或保留 10 行高频入口+“完整索引见…”指针 |
| 89-102 | 1099 | 脚本/参考文档 | 保留精简表 |
| 103-111 | 971 | 交付前必要步骤 | 保留为 P0 摘要（合规必需） |

### 2.2 瘦身映射（目标 ≤10,000B）

| # | 源段落（现 SKILL.md） | 动作 | 目标位置 | 入口保留摘要 | 预计节省 |
|---:|---|---|---|---|---:|
| M1 | frontmatter `references` | 增补 | `SKILL.md` frontmatter | 加 `standard-87-entry-budget.md`（若纳入本技能自检）或在路由段显式声明 S87 合规 | +~40B（必要） |
| M2 | `## 域边界` 15-21 行长文（“管…”一段超长枚举） | 迁移 | `references/critical-rules-discipline-00-index.md` §域边界 | 保留 2 行：管执行纪律与工作产物（非四文件流转/非派发调度/非媒体）；详表见索引 | ~1400B |
| M3 | `## 规则索引` 54 行全量表（27-88） | 迁移 | `references/critical-rules-discipline-00-index.md` §规则索引（切分后该索引也承载分片路由） | 保留 8-12 行：高频 Rule（4/6/7/28/31/36/41/54/93/106）+“完整 54 条索引见 references/critical-rules-discipline-00-index.md” | ~3200B |
| M4 | `## 参考文档` 触发描述过长行 | 压缩 | 原位压缩 | 每行“路径+一句触发” | ~250B |
| M5 | 规则索引与参考文档重复锚点文字 | 去重 | 原位 | 同一规则只保留一次锚点 | ~150B |

**预计结果**：11210 - ~5000B + ~200B（新增路由行） ≈ **~6410B**，充足低于 10000B。实施后复测 `wc -c SKILL.md`。

### 2.3 S87 P0 约束检查

- 入口必须保留 P0 可执行摘要：第 103-111 行“交付前必要步骤（P0，Rule 120）”保留，不可只留指针。✅
- 三层加载：入口=路由+P0摘要；索引=规则索引/分片路由；细则=分片规则文件。需在瘦身时显式写出。⚠️ 当前缺 S87 路由声明（wiring_missing）。

---

## 3. S88 内容纯净度（detector 候选，候选≠FAIL）

### 3.1 计数（drift JSON）

| skill | candidates | truncated | 说明 |
|---|---:|:---:|---|
| task-discipline | 45 | false | batch-quality-gate 3 + critical-rules-discipline 42 |
| task-dispatch | 22 | false | critical-rules-dispatch 20 + dispatch-examples 1 + split-pattern-library 3 |
| task-drift-guard | 2 | false | critical-rules-drift 2 |

### 3.2 >=8 条 Read 核实抽样（逐条裁决）

| # | 证据锚（file:line） | 模式 | 摘录/实读结论 | 裁决 | 理由 |
|---:|---|---|---|---|---|
| S88-01 | `skills/task-discipline/references/batch-quality-gate.md:37` | N1-paren-date | `> 零单元逃生（2026-09-16 task-v074 P9）：...`（Read 实证） | **可删历史注记（G1 候选）** | 日期+任务号为变更痕迹；保留“零单元逃生”行为语义，去掉括号内日期/任务编号。 |
| S88-02 | `skills/task-discipline/references/batch-quality-gate.md:148` | N1-paren-date | `> 用户训诫原文（2026-09-18）：「单个处理都做不好...」` | **判例锚-保留（G3/E1 倾向）** | 引号内是用户原话裁决，属于行为规则依据（Why）；日期可改为“用户裁决原话”或保留作判例锚，但需确认无脚本字面依赖。建议保留原话，日期移注释/commit。 |
| S88-03 | `skills/task-discipline/references/batch-quality-gate.md:171` | N1-paren-date | `「为了快/省时间/任务急」在 18.9/18.10 语境下自动无效。用户明示（2026-09-18）：...` | **混合：语义保留+日期可清理** | 前半是可执行禁令；“用户明示（2026-09-18）”是判例锚。建议改为“用户明示：接受速度慢，不接受批量出错（判例锚）”。 |
| S88-04 | `skills/task-discipline/references/critical-rules-discipline.md:4` | N3-migrate | `> 本文件为 task-discipline 卫星技能规则全文，从核心 task-planner ... 逐字迁移...` | **判例/来源锚-暂保留（G2）** | 迁移说明解释文件来源与权威边界；若文件长期稳定可精简为“权威正文”一句，但当前有审计追溯价值。建议降为一行来源声明，不含过程叙述。 |
| S88-05 | `skills/task-discipline/references/critical-rules-discipline.md:64` | N2-sess-id + N1-date | `28.8 **goal/目标迭代模式强制自治...（P0, 2026-11-17 task-goal-autonomous-20261117...）**` | **判例锚-保留（G3）** | 规则标题携带 task-id/日期作为判例追溯；删除会损失“为何存在此条”的审计线索。建议保留 task-id 于正文末尾判例锚，标题精简。 |
| S88-06 | `skills/task-discipline/references/critical-rules-discipline.md:91` | N1-paren-date | `31.8 **诉求层级契约... 2026-10-16 用户裁决）**` | **判例锚-保留（G3）** | “用户裁决”是规则合法性来源；日期/任务可下沉到判例锚。 |
| S88-07 | `skills/task-discipline/references/critical-rules-discipline.md:626` | N1/N2 context in 94.4 | `94.4 隔离处置...`（S85 T4 也命中） | **非纯噪音（G2）** | 内容是可执行处置协议；S88 候选可能由日期/任务号触发，但规则语义有效。 |
| S88-08 | `skills/task-discipline/references/critical-rules-discipline.md:692` | N1-paren-date | `100.1 **工作树内放生命周期**（替代 2026-08-29 仓外集中目录约定...）` | **判例锚/演进语义-保留（G2）** | “替代旧约定”是行为边界说明，删除日期可，但“替代仓外集中目录约定”语义应保留。 |
| S88-09 | `skills/task-dispatch/references/critical-rules-dispatch.md:32` | N2-sess-id | `**Why 锚(保留)**:09-12 实证 sess_1316c7f8...` | **判例锚-保留（G3）** | 明确标注“Why 锚(保留)”，用于解释并行语义演进；属行为性 Why。 |
| S88-10 | `skills/task-dispatch/references/critical-rules-dispatch.md:66` | N2-sess-id/task-session | `22.4e **规范基线强制携带... 2026-11-19 task-spec-baseline-freeze-20261119...**` | **判例锚-保留（G3）** | 规则来源与判例；可标题精简、尾部保留判例锚。 |
| S88-11 | `skills/task-drift-guard/references/critical-rules-drift.md:4` | N3-migrate | `> 本文件为 task-drift-guard 卫星技能规则全文，从核心...逐字迁移...` | **G2（同 S88-04）** | 来源声明可精简，不宜无脑删除。 |
| S88-12 | `skills/task-drift-guard/references/critical-rules-drift.md:49` | N1-date-tag | `<!-- Rule 64 ... 2026-10-08 ... -->` | **可删历史注记（G1 候选）** | HTML 注释携带任务号/日期，且正文已包含 Rule 64 标题与判例；注释可删除或移入 commit。 |

### 3.3 S88 处置清单（候选≠FAIL，需智能层逐条复核）

- **可直接清理（低风险 G1）**：纯 HTML 迁移/日期注释、无行为语义的变更戳（如 S88-12）；清理前 `grep -R` 确认无脚本字面依赖。
- **改写保留语义（G2）**：标题中的 `(P0, YYYY-MM-DD task-xxx)` 改为正文末尾 `判例锚：task-xxx`；“替代 YYYY-MM-DD 旧约定”保留“替代旧约定”语义。
- **保留（G3/E1）**：Why 锚、用户原话裁决、导致规则存在的事故判例（S88-02/05/06/09/10）。
- **禁止动作**：未经用户授权，不在本次审计中修改 `skills/**`；本清单仅为整改工单。

---

## 4. S89 禁止项三联缺口（高危写入/删除/部署/并行/子代理）

S89 要求操作/决策指令具备“推荐做法 + 禁止项（禁止项/为何错/正确替代）”三联；模糊禁令不算。drift JSON：discipline/dispatch/drift 的 `prohibition_scan` 仅给文件级候选（action_hits 高但禁词标记不足），**候选≠FAIL**，需智能层判定。

### 4.1 高危面覆盖审计

| 技能 | 高危面 | 现状证据 | 判定 | 缺口 |
|---|---|---|---|---|
| task-discipline | 写入/删除 | SKILL.md 有“失败即修禁 skip”；规则正文大量“禁止…”但多为单句禁令，少量缺“正确替代”三联 | **G2** | 需抽样补齐高危写入/删除的三联表（尤其 Rule 36 删除防护、Rule 90/101 git 操作、Rule 100 tmp/worktree）。 |
| task-discipline | 部署 | Rule 28.9 有部署预算内/外条件，但 SKILL 入口未给“禁止直接改部署位”三联 | **G2** | 入口应补：禁止改 `~/.zcode/skills` 部署位 / 为何错（漂移+覆盖）/ 正确替代（改仓库源码→install/verify）。 |
| task-discipline | 并行/子代理 | 域边界声明“不管子代理派发调度”，但执行纪律中仍涉及 worktree/subagent 边界 | **G3/G2 边界** | 建议在 SKILL 增加“本技能不直接派发子代理；涉及派发转 task-dispatch”三联。 |
| task-dispatch | 子代理/并行 | SKILL.md 仅 1 条禁令命中；references 有大量规则，但 S89 三联格式不统一 | **G2** | 对“并行写冲突/越权写/批次追加/缺契约字段派发”补三联模板。 |
| task-dispatch | 写入/删除/部署 | 主要是派发契约，直接写删部署较少 | **G3（E1 倾向）** | 标注“不直接承担部署写入”并指向 task-planner/worktree-isolation。 |
| task-drift-guard | 写入 | SKILL 明确“只读。不改任何文件，不写日志，不 commit” | **G2->可升G3** | 有禁止项但缺“为何错/正确替代”完整三联；建议补齐三列。 |
| task-drift-guard | 并行/子代理 | Rule 61 载体说明存在；SKILL 只读 | **G3** | 保持只读边界即可。 |

### 4.2 建议补齐的 S89 三联（P1 草稿，可直接粘贴）

```markdown
| 禁止项（可判定） | 为何错（后果） | 正确替代（照着做） |
|---|---|---|
| 在未获用户显式授权时修改 `skills/**`、`~/.zcode/skills/**`、`~/.agents/skills/**` | 命中宪法/仓库保护区，造成漂移或 P0 投毒；部署位改动会被覆盖 | 只读审计并报告；获授权后改仓库 `skills/<name>/`，再 install/verify |
| 在 task-discipline 审计中直接 Edit 部署位或运行 deploy 命令 | 审计与部署职责混淆，破坏只读证据链 | 输出整改工单；由用户授权后走 `install.sh`/`smart-merge-back.sh --deploy` |
| 在并行组未声明或四问未通过时并行派发写类子代理 | 文件/状态冲突导致产物污染、验收失真 | 先过独立性四问；不满足则串行；写计划三文件仅主进程单写者 |
| 子代理返回缺 8 字段或含契约外附加却直接采信 | 主进程误采信污染上下文，下游决策基于坏证据 | 先跑 `check-subagent-return.sh`；VIOLATION 视为 partial，打回重报并以 checkpoint 兜底 |
| drift-guard 检测中为“顺手修复”写入仓库文件 | 漂移检测失去只读可信度，扩大事故面 | 只输出 ALIGNED/DRIFT/BLOCKED 报告；修复动作交用户决策或对应执行技能 |
```

---

## 5. S78/S82（SOP 严谨性 / 验证机制完备性）

> 目标技能为纪律类：重点看“条款是否可判定、是否有机器门”。本节基于 SKILL/规则抽样 + drift JSON + grep 证据；未逐条全量复核 54/15/4 条规则的每个判据，标注“抽样审计”。

### 5.1 S78 SOP 严谨性抽样

| 技能 | R1 输入输出/依赖 | R2 验收可观察 | R3 门控 PASS/FAIL | R4 失败降级链 | R5 小模型适配 | R6 检查点落盘 | R7 可审计性 | 结论 |
|---|---|---|---|---|---|---|---|---|
| task-discipline | 中：规则多，但 SKILL 入口未给分阶段 SOP；规则内部有触发/处置 | 中：多数规则有“禁止/必须/登记”动作，但少量“应/建议/可”需判定 | 中：有 `check-3file-gate`/`check-complete`/selftest 锚；但 SKILL 未集中列门禁 | 中：部分规则给降级（28.4.1/41.1），覆盖不均 | 风险：286KB 规则文件超 S92 9.55x，小模型不可一次加载 | 有：Rule 29/67/106/检查点协议 | 中：有 `[recheck]`/ledger/selftest，但非所有规则有统一证据模板 | **G2（抽样）**：规则丰富但入口不可执行性弱、单文件过大影响 R5/R1。 |
| task-dispatch | 强：Rule 22/25/59 有输入输出、S-unit、契约 | 强：8 字段返回、check-dispatch/check-subagent-return | 强：enforce/warn/off、VIOLATION 处置 | 强：22.3 兜底链、22.7 STOP、重试/降档 | 中：规则文件 109KB 仍超 S92；SKILL 可读 | 强：checkpoint/subagent-state/Handoff | 强：verify_done、Read 复核、selftest-dispatch | **G2**：机制较强，但 S92 超限与 S87 wiring_missing 影响可加载性。 |
| task-drift-guard | 强：Step 1-6 清晰 | 强：ALIGNED/DRIFT/BLOCKED 三态 | 中：STOP/询问用户，但 SKILL 无明确“缺证据时 FAIL 分支”模板化输出字段 | 中：无计划源→WARNING STOP；有 Rule 61.5 兜底在 references | 强：5056B 入口，小模型友好 | 中：检查点由 drift-checker 协议承载，SKILL 本体未强制写 | 中：只读+证据优先，但无命令级 gate | **G2**：简洁可判定，但缺独立机器 gate 与失败分支细化。 |

### 5.2 S82 验证机制完备性

| 技能 | (i) 步骤级验证手段+可靠性判据 | (ii) 技能级评估/自检/复核/完成度判定 | 判定 |
|---|---|---|---|
| task-discipline | SKILL 无分步 SOP；规则内有大量 selftest/check 锚（`grep selftest|check-*.sh` 105 命中），但未形成“步骤→命令→判据→失败处置”统一表 | 有“交付前必要步骤（P0，Rule 120）”第 4 步要求跑 `run-selftests.sh --only discipline` | **G2（部分合规）**：有终验命令，但入口级步骤验证不完整。 |
| task-dispatch | Rule 22.4c/22.5/22.8/103 提供机械守卫与复核；SKILL 有 selftest-dispatch 终验 | 有 Rule 120 收口 + `selftest-dispatch.sh` | **G2**：验证较强，但 S92 超限文件承载规则导致“验证存在但加载不稳”。 |
| task-drift-guard | Step 1-6 为操作步骤，但每步缺统一“命令/输出/exit/失败处置”三元组 | 有 Rule 120 收口 + `selftest-drift-enforcement.sh` | **G2**：有终验脚本，缺步骤级证据三元组模板。 |

S82 结论：三技能均未达“完全不合规(P0)”的缺失评估环节，但均存在步骤级验证条款颗粒度不足；建议作为 **P1 补全工单**，不得仅凭“有 selftest”标记为完全合规。

---

## 6. S79 跨技能冗余/镜像审查

### 6.1 规则编号重叠（实测）

```text
discipline: 54 rules [4,6,7,8,9,10,18,27,28,29,31,32,33,35,36,41,42,43,44,45,48,53,54,55,56,57,60,65,67,69,70,71,72,73,74,76,85,86,87,88,89,90,92,93,94,95,97,98,99,100,101,102,105,106]
dispatch:   15 rules [12,13,14,21,22,23,25,46,52,59,68,96,103,104,110]
drift:       4 rules [11,15,61,64]
planner:    20 top-level headings matched by '^### Rule N' (separate namespace)
交集：d∩disp=∅, d∩drift=∅, disp∩drift=∅, 三者与 planner Rule N 集合亦未见同号顶层交集（按当前正则实测）。
```

**判定**：规则编号无直接冲突/无镜像重复。编号体系为分域切片（来自 task-planner critical-rules 拆分历史），不是重复定义。

### 6.2 冗余/镜像风险（需关注）

| 类型 | 证据 | 判定 | 建议 |
|---|---|---|---|
| R1 逐字节镜像 | 未发现三技能间逐字节重复规则正文 | PASS | 无 |
| R2 漂移双份（索引 vs 正文） | SKILL.md 规则索引与 references 标题重复是导航设计；但 discipline SKILL 索引 54 行占入口体积大 | **G2** | 索引迁移到 00-index stub，SKILL 只留高频指针（同时解 S87）。 |
| R3 同义条款 | drift guard 与 discipline/drift references 都涉及 drift 检测（Rule 11/15/61/64）；task-drift-guard SKILL 说明“双载体三态一致” | **G3（有意设计）** | 保留，但在索引中明确“权威语义=critical-rules-drift.md；SKILL 为交互载体”。 |
| R4 双树同名双安装 | 运行环境存在 `~/.zcode/skills/*` 与 `~/.agents/skills/*` 同名技能；本审计未比对部署位内容（只读限制） | **未验证** | 需授权后做部署位 diff 对账。 |
| R5 游离嵌套/陈旧备份 | 本次范围未见 `.backup` 嵌入；未全仓扫描 | **未验证** | 后续可 `find skills/task-{discipline,dispatch,drift-guard} -name '*.backup*'`。 |

---

## 缺陷卡

### DISC-01（规则计数口径不一致）
- 级别：P2
- 状态：OPEN（只报不改）
- 证据锚：`skills/task-discipline/SKILL.md:87`；`skills/task-discipline/references/critical-rules-discipline.md` `^### \d+` 实测 54 条；用户审计输入称“67 条规则”
- 取证命令：`python3 - <<'PY' ... grep '^### <n>' ... PY`（见 §0）
- 原始结果：顶层规则编号 54 个，SKILL 自述“本索引现共 54 条全文可消费”；与审计输入“67 条规则”不一致。
- 根因：规则计数口径未锁定（顶层规则/子条/历史批次口径混用）。
- 风险：S92 切分范围被误估，可能漏切或过度切分；审计/自检脚本阈值误判。
- 改法：P2 文本澄清——在 `critical-rules-discipline-00-index.md` 写明“顶层规则=54；子条按 `N.M` 计不另编号”；同步审计任务描述口径。
- 复验命令：`grep -nE '^### [0-9]+' skills/task-discipline/references/critical-rules-discipline*.md | wc -l`
- 回滚：恢复索引说明原文（git revert 对应 commit）。

### DISC-02（S92 超限：discipline 规则单文件 286,587B）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/task-discipline/references/critical-rules-discipline.md`（286587B）；drift JSON `subdoc_budget.over_budget=[critical-rules-discipline.md ratio 9.55]`
- 取证命令：`wc -c skills/task-discipline/references/critical-rules-discipline.md`；`python3 -m json.tool .../drift/task-discipline.json | jq .subdoc_budget`
- 原始结果：`286587 / 30000 = 9.55`，FAIL。
- 根因：规则持续增量追加到单一 references 文件，未执行 S92 子文档预算门。
- 风险：执行体按需加载退化为一次性大加载；小模型上下文被挤爆；规则检索命中率下降。
- 改法（P0 替换草稿）：
  ```markdown
  # references/critical-rules-discipline-00-index.md（stub, ≤2KB）
  # Critical Rules — task-discipline 索引
  > 权威正文已按 S92 切分。按需加载：先读本索引，再只读命中分片。
  | 分片 | 规则 | 简介 | 触发 |
  |---|---|---|---|
  | critical-rules-discipline-01-planning-errors.md | 4,6,7,8,9,10,18 | 规划/错误/重规划/批量门控 | 计划重读、错误闭环、重规划、批量处理 |
  | ... | ... | ... | ... |
  ```
  实施按 §1.1 的 15 分片+stub 映射执行；切分后复测每片 ≤30K。
- 复验命令：`bun scripts/detect_drift.ts skills/task-discipline --output /tmp/discipline.json && jq '.subdoc_budget.over_budget' /tmp/discipline.json`
- 回滚：`git revert <split-commit>` 恢复原单文件；保留 stub 不适用。

### DISC-03（S87 超限：task-discipline SKILL.md 11,210B）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/task-discipline/SKILL.md`（11210B）；drift JSON `entry_budget.over_budget=true, wiring_missing=3`
- 取证命令：`wc -c skills/task-discipline/SKILL.md`；`jq .entry_budget .../drift/task-discipline.json`
- 原始结果：11210 > 10000；缺 S87 预算摘要/路由/wiring。
- 根因：规则索引全量内嵌入口，入口承担正文载体职责。
- 风险：入口加载成本超预算；S87 硬门 FAIL 时不得标 COMPLETE。
- 改法（P0 替换草稿）：
  ```markdown
  ## 规则索引（按需加载）
  高频入口：Rule 4/6/7/28/31/36/41/54/93/106。完整 54 条索引与分片路由见 `references/critical-rules-discipline-00-index.md`；触发：需要定位具体 Rule 编号、子条或判例锚时。
  ## Standard 87
  入口预算 10000B 硬门；本文件只保留路由+P0 摘要，细则按需加载 references。
  ```
  并按 §2.2 M1-M5 执行。
- 复验命令：`wc -c skills/task-discipline/SKILL.md`（期望 ≤10000）；`bun scripts/detect_drift.ts skills/task-discipline --output /tmp/discipline.json && jq '.entry_budget' /tmp/discipline.json`
- 回滚：`git revert <slim-commit>`。

### DISC-04（S90 wiring 缺失：S87 路由未接线）
- 级别：P1
- 状态：OPEN
- 证据锚：drift JSON `entry_budget.wiring_missing` 三项；`skills/task-discipline/SKILL.md` frontmatter 无 `standard-87-entry-budget.md`
- 取证命令：`jq -r '.entry_budget.wiring_missing[]' .../drift/task-discipline.json`；`grep -n "standard-87-entry-budget\|Standard 87\|10000" skills/task-discipline/SKILL.md`
- 原始结果：三项缺失；SKILL 正文无 10000/S87 路由。
- 根因：入口瘦身标准落地后未回写到该卫星技能。
- 风险：审计工具/执行者无法发现预算门，后续继续膨胀。
- 改法：P1——frontmatter references 增补 `standard-87-entry-budget.md`（如该技能纳入标准体系）或在参考文档加路由行；正文加“入口 ≤10000B，超限先瘦身后追加”摘要。
- 复验命令：`bun scripts/detect_drift.ts skills/task-discipline --output /tmp/discipline.json && jq '.entry_budget.wiring_missing' /tmp/discipline.json`
- 回滚：删除新增路由行。

### DISC-05（S88 候选密度高：45 条，需智能层分流）
- 级别：P1
- 状态：OPEN（候选≠FAIL）
- 证据锚：drift JSON `content_purity.candidate_count=45`；抽样见 §3.2 S88-01~S88-08
- 取证命令：`jq '.content_purity.candidate_count,.content_purity.candidates[0:8]' .../drift/task-discipline.json`
- 原始结果：45 条 N1/N2/N3 候选，0 截断。
- 根因：规则演进历史（日期/task-id/sess 锚）写入正文；迁移说明保留。
- 风险：运行时上下文噪音；但误删会丢失判例/Why 锚。
- 改法：P1——按 §3.3 建审计表：G1 删纯注释戳，G2 将日期/task-id 下沉判例锚，G3 保留用户裁决/事故锚。未经授权不改文件。
- 复验命令：`bun scripts/detect_drift.ts skills/task-discipline --output /tmp/discipline.json && jq '.content_purity.candidate_count' /tmp/discipline.json`
- 回滚：逐条 git revert；保留判例锚优先。

### DISC-06（S89 高危三联缺口：写入/删除/部署/子代理边界）
- 级别：P1
- 状态：OPEN
- 证据锚：`skills/task-discipline/SKILL.md:109` 仅“失败即修禁 skip”；drift JSON `prohibition_scan.candidate_count=1, action_hits=37`
- 取证命令：`grep -n "禁止\|禁 \|不得\|严禁" skills/task-discipline/SKILL.md`；`jq .prohibition_scan .../drift/task-discipline.json`
- 原始结果：操作标记 37，禁词命中极少；高危面缺三联。
- 根因：规则正文有禁令，但入口缺“禁止项/为何错/正确替代”成对呈现。
- 风险：执行者知道“要做什么”但边界不清，易越权写部署位/误删/误派发。
- 改法：P1——按 §4.2 三联表补入口“高危禁令”节；正文规则在 S92 切分时顺手补三联（需授权）。
- 复验命令：`grep -nE "禁止项|为何错|正确替代" skills/task-discipline/SKILL.md`
- 回滚：删除新增表格。

### DISC-07（S82 步骤级验证颗粒度不足）
- 级别：P1
- 状态：OPEN（抽样）
- 证据锚：`skills/task-discipline/SKILL.md:103-111` 有终验命令但无步骤级证据三元组模板；`critical-rules-discipline.md` 有 105 处 selftest/check 锚但分布不均
- 取证命令：`sed -n '103,111p' skills/task-discipline/SKILL.md`；`grep -rn "selftest\|check-.*\.sh" skills/task-discipline/references/critical-rules-discipline.md | wc -l`
- 原始结果：终验存在（`run-selftests.sh --only discipline`）；步骤级“命令→输出→exit→失败处置”未统一。
- 根因：纪律规则以文本行为为主，机器门增量演进，入口未收敛为 S82 模板。
- 风险：执行者可声称“已遵守规则”但无可复核证据。
- 改法：P1——在 SKILL 入口增加 S82 最小核查表：`变更规则→跑 run-selftests --only discipline→贴 PASS/FAIL 行→FAIL 即修`；规则分片时给高频 Rule 补验证条款。
- 复验命令：`grep -n "证据三元组\|exit 0\|FAIL" skills/task-discipline/SKILL.md`
- 回滚：删除新增核查表。

### DISP-01（S92 超限：dispatch 规则单文件 109,238B）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/task-dispatch/references/critical-rules-dispatch.md`（109238B）；drift JSON `subdoc_budget.over_budget ratio 3.64`
- 取证命令：`wc -c skills/task-dispatch/references/critical-rules-dispatch.md`；`jq .subdoc_budget .../drift/task-dispatch.json`
- 原始结果：109238B，FAIL。
- 根因：Rule 22/96/103 等长条款集中堆积。
- 风险：派发规则加载成本高；小模型漏读契约字段导致 VIOLATION。
- 改法（P0 替换草稿）：按 §1.2 拆为 11 片+索引 stub；Rule 22 单独拆 contract-return/checkpoint 两片。
- 复验命令：`bun scripts/detect_drift.ts skills/task-dispatch --output /tmp/dispatch.json && jq '.subdoc_budget.over_budget' /tmp/dispatch.json`
- 回滚：git revert 切分提交。

### DISP-02（S87 wiring 缺失：dispatch SKILL 未声明 S87 路由）
- 级别：P1
- 状态：OPEN
- 证据锚：drift JSON `entry_budget.wiring_missing=3`；`skills/task-dispatch/SKILL.md` 4642B 虽未超预算
- 取证命令：`jq .entry_budget .../drift/task-dispatch.json`
- 原始结果：预算 PASS，但 wiring_missing 三项。
- 根因：标准 87 引入后未全量回写卫星技能。
- 风险：后续入口膨胀无预警；审计口径不一致。
- 改法：P1——补 frontmatter/reference 或路由段声明 S87；不强制扩正文。
- 复验命令：同上 drift 检测。
- 回滚：删除路由声明。

### DISP-03（S88 候选 22 条：历史锚与可清理注记混杂）
- 级别：P2
- 状态：OPEN（候选≠FAIL）
- 证据锚：drift JSON `content_purity.candidate_count=22`；抽样 S88-09/10
- 取证命令：`jq '.content_purity.candidates[] | select(.file=="references/critical-rules-dispatch.md")' .../drift/task-dispatch.json`
- 原始结果：20 条在 critical-rules-dispatch.md，1 条 dispatch-examples，3 条 split-pattern-library。
- 根因：规则演进日期/task-id/会话锚嵌入正文。
- 风险：噪音与判例锚混杂，误删会丢 Why。
- 改法：P2——保留“Why 锚(保留)”类（S88-09），清理纯日期注释；拆分 S92 时顺手分流。
- 复验命令：detect_drift content_purity。
- 回滚：git revert。

### DISP-04（S89/S78：并行与子代理高危动作三联不统一）
- 级别：P1
- 状态：OPEN
- 证据锚：`skills/task-dispatch/SKILL.md` 禁令命中少；`references/critical-rules-dispatch.md` 有大量 MUST/禁止但非统一三联；drift `prohibition_scan.candidate_count=3`
- 取证命令：`grep -n "禁止\|不得\|严禁" skills/task-dispatch/SKILL.md`；`jq .prohibition_scan .../drift/task-dispatch.json`
- 原始结果：action-heavy 文件命中候选 3（SKILL/agent-coverage/split-pattern-library）。
- 根因：规则以条款形式存在，未统一 S89 三联表。
- 风险：并行写冲突、越权派发、缺契约采信等高危动作边界不直观。
- 改法：P1——在 SKILL 加“派发高危禁令三联”表（见 §4.2）；Rule 21.4/22.4c/22.5 保留为权威规则。
- 复验命令：`grep -nE "禁止项|为何错|正确替代" skills/task-dispatch/SKILL.md`
- 回滚：删除表格。

### DRIFT-01（S87 wiring 缺失 + S89 三联不足）
- 级别：P2
- 状态：OPEN
- 证据锚：`skills/task-drift-guard/SKILL.md:83` “只读。不改任何文件，不写日志，不 commit”；drift JSON `entry_budget.wiring_missing=3`；`prohibition_scan.candidate_count=1`
- 取证命令：`jq .entry_budget.wiring_missing,.prohibition_scan .../drift/task-drift-guard.json`；`sed -n '80,90p' skills/task-drift-guard/SKILL.md`
- 原始结果：有禁止项但缺三联列；S87 wiring 未声明。
- 根因：轻量技能未回写新标准接线。
- 风险：边界清晰但不可审计性弱；后续扩写可能突破预算。
- 改法：P2——补三联小表与 S87 路由一句。
- 复验命令：detect_drift + grep 三联。
- 回滚：删除新增行。

### DRIFT-02（S82 步骤级验证模板缺失）
- 级别：P2
- 状态：OPEN（抽样）
- 证据锚：`skills/task-drift-guard/SKILL.md:25-80` Step 1-6；`97:4` 有 `selftest-drift-enforcement.sh` 终验
- 取证命令：`sed -n '25,111p' skills/task-drift-guard/SKILL.md`
- 原始结果：步骤有动作，无统一“命令/输出摘录/exit/失败处置”证据三元组。
- 根因：技能偏流程说明，终验脚本存在但步骤级契约未模板化。
- 风险：执行者口头判 ALIGNED/DRIFT/BLOCKED，缺复核锚。
- 改法：P2——每步补“证据：`git status --short`/`TaskList`/Read 输出；失败：标未验证并 STOP”。
- 复验命令：grep “证据/exit/失败处置”。
- 回滚：删除模板行。

---

## 汇总

| 技能 | 缺陷数 | P0 | P1 | P2 | 最严重 3 条 |
|---|---:|---:|---:|---:|---|
| task-discipline | 7 (DISC-01~07) | 2 | 4 | 1 | DISC-02 S92 286KB 超限；DISC-03 S87 入口超预算；DISC-06 S89 高危三联缺口 |
| task-dispatch | 4 (DISP-01~04) | 1 | 2 | 1 | DISP-01 S92 109KB 超限；DISP-04 并行/子代理高危三联不统一；DISP-02 S87 wiring 缺失 |
| task-drift-guard | 2 (DRIFT-01~02) | 0 | 0 | 2 | DRIFT-01 S89/S87 接线缺口；DRIFT-02 S82 步骤级验证模板缺失；（无第三条 P0/P1） |

**审计结论**：三技能均存在标准接线/结构性预算问题，其中 **S92 子文档超限** 是 task-discipline、task-dispatch 的硬门阻断项（不得标 COMPLETE）。S88 候选已抽样 >=8 条并区分“可删历史注记/判例锚/混合”，但全部候选仍需授权后的智能层逐条裁决；本报告未执行任何修复写入。
