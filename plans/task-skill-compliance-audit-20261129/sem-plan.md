# plan-* 技能合规审计报告（只读）

> 审计对象：`/mnt/data/dev/task-planner-skill/skills/plan-collab-router`、`plan-cost-guard`、`plan-history-recall`、`plan-research-router`、`plan-resume`、`plan-template-advisor`、`plan-template-kit`（7 个技能；另补充 plan-template-kit 作为第 7 项同纳入）。
> 审计时间：2026-11-29（会话实测）。
> 审计边界：**只读合规审计**。未修改 `skills/**`、未修改部署位；仅写入本报告 `plans/task-skill-compliance-audit-20261129/sem-plan.md`。
> 标准来源（按需 Read）：`/home/terry/.zcode/skills/skill-fix/SKILL.md`、`references/standard-87-entry-budget.md`、`standard-88-content-purity.md`、`standard-89-prohibition-lists.md`、`standard-90-lazy-pointers.md`、`standard-91-qc-alignment-gate.md`、`standard-92-subdoc-budget.md`、`audit-workflow-details.md`。
> 机器证据：`plans/task-skill-compliance-audit-20261129/drift/{plan-collab-router,plan-cost-guard,plan-history-recall,plan-research-router,plan-resume,plan-template-advisor,plan-template-kit}.json`。

## 0. 证据索引

| 证据 | 命令/路径 | 关键原始结果 |
|---|---|---|
| SKILL.md 字节 | `wc -c skills/plan-*/SKILL.md` | collab 5354 / cost 4690 / history 5874 / research 4174 / resume 11874 / advisor 10646 / template-kit 10737 |
| references 字节 | `find .../references -maxdepth 1 -type f -exec wc -c {} +` | research `critical-rules-research.md=30499`；template-kit `template-mapping.md=33559`；advisor 无 references 目录（`ls: cannot access .../references: No such file or directory`） |
| drift JSON | `Read plans/task-skill-compliance-audit-20261129/drift/*.json` | 7 份 JSON 均 `has_drift_risk:true`；S87 FAIL=resume/advisor/template-kit；S92 FAIL=plan-research-router/critical-rules-research.md、plan-template-kit/template-mapping.md；S90 unrouted 全 0 |
| S90 实测 | `python3 - <<'PY' ... lazy_pointers.summary` | 7 技能 `unrouted=0, frontmatter_only=0, no_trigger_marker=0`；plan-cost-guard direct=4，plan-research-router direct=2 |
| 交付步骤存在性 | `grep -n "## 交付前必要步骤\|Rule 120" skills/plan-*/SKILL.md` | 7/7 均有 `## 交付前必要步骤（P0，Rule 120）` |
| S87 wiring | `grep -n "standard-87-entry-budget.md|Standard 87|10000" ...` | 3 个超限技能均无 `Standard 87`/`10000`/`standard-87-entry-budget.md` 锚；drift `wiring_missing` 含 3 项 |

## 1. 总览

| 技能 | SKILL.md bytes | S87 | S92 over | S90 unrouted | S88 candidates | S89 candidates | 缺陷数（本报告） | 最严重 |
|---|---:|---|---:|---:|---:|---:|---:|---|
| plan-collab-router | 5354 | PASS | 0 | 0 | 3 | 0 | 2 | P2 |
| plan-cost-guard | 4690 | PASS | 0 | 0 | 3 | 3 | 3 | P1 |
| plan-history-recall | 5874 | PASS | 0 | 0 | 0 | 1 | 2 | P2 |
| plan-research-router | 4174 | PASS | 1 | 0 | 2 | 1 | 3 | P0 |
| plan-resume | 11874 | **FAIL** | 0 | 0 | 2 | 0 | 2 | P0 |
| plan-template-advisor | 10646 | **FAIL** | 0 | 0 | 4 | 0 | 3 | P0 |
| plan-template-kit | 10737 | **FAIL** | 1 | 0 | 13 | 0 | 5 | P0 |

> “缺陷数”统计本报告显式缺陷卡；detector 候选经核实为非 FAIL 的，仅记录为观察项，不计入 FAIL。

## 2. 必须产出 A：S87 入口瘦身映射（plan-resume / plan-template-advisor / plan-template-kit）

### 2.1 plan-resume（11874B，超 1874B）

| 迁出条款/块 | 目标 references 文件 | 入口保留摘要行 | 复测 wc -c（预计） |
|---|---|---|---:|
| `§7 自主推进模式` 7.2-7.6 详细机制要点扩展（`SKILL.md:92-94` 现为摘要，可进一步压为 1 行）+ `## 设计权衡`（`:77-79`） | `references/autonomous-resume-detail.md`（已存在，7187B，承载 §7 详情；仅追加“设计权衡”小节） | `§7 细则/权衡见 references/autonomous-resume-detail.md；触发：配置/打分/熔断/设计取舍时` | ~11680 |
| `## 工作流(六步)` 中各步 bash 示例与长说明（`:35-69`，含 ls/git worktree 命令块、阈值映射长句、过期判定细节、报告必含长清单） | 新建 `references/resume-workflow.md`（首版见 PLAN-01） | 入口保留 6 步一行表：`定位[M]→提取[M]→完成度[M]→三维过期[A]→报告[M]→路由[A]` + 指针 | ~8600 |
| `## 失败兜底` + `## 与其他 skill 的关系` 长表/枚举（`:71-76`） | `references/resume-workflow.md`（同文件“失败兜底/边界关系”节） | 入口保留 1 行：`兜底=损坏标corrupt/跳过失败检查不阻断；边界见 references/resume-workflow.md` | ~8300 |
| `§7.10/7.11` 长段（`:95-111`，决策框架+证据 YAML 模板） | `references/autonomous-resume-detail.md`（追加“7.10 决策框架/7.11 证据字段模板”） | 入口保留 2 行：`7.10 四测试(T1可逆/T2范围/T3宪法P0/T4先例)全PASS才裁决；7.11 evidence YAML 见 detail` | ~7600 |

**S87 wiring 补齐（同次改动）**：frontmatter `references:` 增加 `standard-87-entry-budget.md`；入口新增 `Standard 87：SKILL.md ≤10000 bytes（硬门，见 references/standard-87-entry-budget.md）` 摘要行；P0 禁令（不自动 git 写操作、不删计划、Goal 变更 STOP、跨仓只报告）必须留入口可执行摘要。

### 2.2 plan-template-advisor（10646B，超 646B；无 references/ 目录）

| 迁出条款/块 | 目标 references 文件（新建） | 入口保留摘要行 | 复测 wc -c（预计） |
|---|---|---|---:|
| `①-⑥` 六步 SOP 详细清单（`SKILL.md:16-55`，约 40 行操作细节） | `references/advisor-sop.md`（首版目录大纲见 PLAN-02） | 入口保留 6 步一行表：`分析→预测→缺口映射→研究前置产出候选→审查授权→登记`，每步给 1 条禁令/门控摘要 | ~7600 |
| `## 边界铁律` 7 条详细 bullet（`:62-68`） | `references/advisor-guardrails.md`（首版目录大纲见 PLAN-02） | 入口保留 3 条 P0 摘要：禁写官方 templates/、禁无调研产候选、用户明确授权前禁落盘持久库 | ~6900 |
| JSON 缺口判定/C1-C8 审查细节长句（`:14,31,40-41,45-47`） | `references/advisor-sop.md` §“示例优先/C1-C8/JSON+MD 双产物” | 入口保留 1 行：`升级/新增模板先开 examples/json-template-upgrade/review.md 出实物过 C1-C8，未见实物禁定稿` | ~6400 |

**新建 references 目录与文件（P1 改法要求）**：

| 文件名 | 首版目录大纲 | 触发词/何时读 |
|---|---|---|
| `references/advisor-sop.md` | `# Advisor SOP` / `## 示例优先硬入口(C1-C8)` / `## ①项目分析证据清单` / `## ②问题预测` / `## ③缺口映射与基底扫描` / `## ④候选产出(JSON+MD+调研依据)` / `## ⑤审查与用户授权(G1-G3)` / `## ⑥登记与回链` / `## 反模式` | 触发：执行项目模板适配/生成候选/审查授权/登记时；关键词：advisor-sop C1-C8 template-candidate 授权落盘 |
| `references/advisor-guardrails.md` | `# Advisor Guardrails` / `## 禁写范围(官方templates/核心7文件)` / `## 证据与调研依据` / `## 授权前禁落盘` / `## 零新脚本与复用契约` / `## 失败处置` | 触发：判断是否可写入、是否可沉淀、是否越权自动落盘时；关键词：guardrails 授权 禁silent落盘 零新脚本 |

**S87 wiring 补齐**：frontmatter 增加 `references:`（至少含 advisor-sop.md、advisor-guardrails.md、standard-87-entry-budget.md）；入口加 Standard 87 预算摘要+路由行。

### 2.3 plan-template-kit（10737B，超 737B）

| 迁出条款/块 | 目标 references 文件 | 入口保留摘要行 | 复测 wc -c（预计） |
|---|---|---|---:|
| `## JSON 模板结构与勾选约定` 全节（`SKILL.md:28-37`，约 10 行长文） | `references/template-guide.md` 新增 `## JSON 模板结构与勾选约定`（或新建 `references/json-template-contract.md`；优先并入 template-guide，避免再增孤儿） | 入口保留 3 行：JSON 权威源+schema 关键字段+勾选 `template_checks[].checked` 唯一权威源+to-json 指针 | ~9400 |
| `## 沉淀指针（Rule 34）` 细节（`:38-45`） | `references/critical-rules-template.md` 已有 Rule 34 全文；入口缩为 2 行指针 | `命中34.3→34.4研究前置+候选+用户授权后落盘；四点同步+JSON权威源，详见 references/critical-rules-template.md` | ~9000 |
| `## 与机械层（task-planner）的关系` 中长句（`:20-27`） | `references/template-guide.md` 或保留首句+指针 | 入口保留 2 行：JSON 权威源路径+机械层职责边界（init/check-template-type/attest/planctl） | ~8700 |

**S87 wiring 补齐**：frontmatter `references:` 增加 `standard-87-entry-budget.md`；入口加 Standard 87 预算摘要+路由行；P0 禁令（禁改 task-planner 侧文件、禁 silent 落盘、JSON 缺失视为沉淀未完成）保留入口摘要。

## 3. 必须产出 B：S92 四列切分映射

### 3.1 `skills/plan-research-router/references/critical-rules-research.md`（30499B，ratio 1.02，超 499B）

| 原文件 | 切分单元 | 目标文件 | 预计字节 |
|---|---|---|---:|
| `critical-rules-research.md` | L1-L7 文件头 + 总索引（Rule 58/63/75 一句话+触发） | `references/critical-rules-research.md`（保留为薄索引 stub，≤2KB；含三文件指针） | ~900 |
| `critical-rules-research.md` | L8-L25 `### 58 调研分析证据纪律与核心目标达成门控` 全节（实测段约 7980B） | `references/critical-rules-research-r58.md` | ~8200 |
| `critical-rules-research.md` | L26-L41 `### 63 检索优先与反推诿纪律` 全节（实测段约 5562B） | `references/critical-rules-research-r63.md` | ~5800 |
| `critical-rules-research.md` | L42-EOF `### 75 网络调研主动激活与外部数据依赖纪律` 全节（实测段约 16689B；若后续增长再二切为 75.0-75.8/75.9-75.15） | `references/critical-rules-research-r75.md` | ~16900 |

**切分后复测预期**：索引 ~0.9KB + R58 ~8.2KB + R63 ~5.8KB + R75 ~16.9KB，均 < 30000B。需同步更新 `SKILL.md` 指针（原指向单文件改为索引或按 Rule 号指向子文件）、frontmatter references、S90 指针触发词。

### 3.2 `skills/plan-template-kit/references/template-mapping.md`（33559B，ratio 1.12，超 3559B）

| 原文件 | 切分单元 | 目标文件 | 预计字节 |
|---|---|---|---:|
| `template-mapping.md` | L1-L95 决策树总览 + §二/§三/§四/§五入口（至 §六前的选型路径） | `references/template-mapping.md`（保留为决策树索引 stub，含子文件路由表） | ~7500 |
| `template-mapping.md` | L174-L230 §六 模板路径速查表 + 互斥关系表（实测两段合计 ~5615B） | `references/template-mapping-catalog.md` | ~6000 |
| `template-mapping.md` | L231-L281 §七 定制红线/契约补充 + §八 验证命令（实测合计 ~2294B，可与 §六合并或独立） | `references/template-mapping-guardrails.md` | ~2600 |
| `template-mapping.md` | L282-L330 §九 机制适用性矩阵（实测 ~8023B） | `references/template-mapping-mechanism-matrix.md` | ~8300 |
| `template-mapping.md` | L331-EOF §十 工具选择映射（实测 ~4497B） | `references/template-mapping-tool-selection.md` | ~4800 |

**切分后复测预期**：5 文件均 < 10000B。需同步更新 `SKILL.md:17` 指针、`references/template-guide.md` 反向引用（如有）、frontmatter references 与 S90 路由。原文件保留 stub 可避免 S64 悬空引用。

## 4. 必须产出 C：S90 lazy_unrouted 核实（detector 候选≠FAIL）

| 技能 | detector/派发声称 | 实测证据（drift JSON + 目录） | 逐条核实结论 | 判定 |
|---|---|---|---|---|
| plan-cost-guard | “lazy_unrouted 3” | `lazy_pointers.summary={direct:4,indirect:0,unrouted:0,frontmatter_only:0,no_trigger_marker:0}`；`unrouted=[]`；references 实有 4 文件且全部 direct+trigger（`references/cost-control.md,cost_log.md,billing.md,critical-rules-cost.md`） | 4 个 references 文件均在 SKILL.md 正文有路径+简介+触发（`SKILL.md:14-16,41`）；未发现 L0 不可达 | **未复现/未验证为 FAIL（detector 候选≠FAIL）** |
| plan-research-router | “lazy_unrouted 1” | `lazy_pointers.summary={direct:2,indirect:0,unrouted:0,frontmatter_only:0,no_trigger_marker:0}`；`unrouted=[]`；references 实有 2 文件均 direct+trigger | `SKILL.md:11,39,45` 指向 `references/research-routing.md` 与 `references/critical-rules-research.md`，均含触发词；未发现 L0 | **未复现/未验证为 FAIL（detector 候选≠FAIL）** |

**观察**：drift JSON 无 `lazy_unrouted` 键，只有 `lazy_pointers.unrouted`。若外部 detector 版本使用旧键名/旧扫描面，需记录版本差异；本次按仓内 JSON 实测结论为“无 unrouted FAIL”。

## 5. 必须产出 D：S88/S89 抽样核实

| 技能 | 候选类型 | drift 候选 | 抽样核实（Read） | 结论 | 处置 |
|---|---:|---|---|---|---|
| plan-template-kit | S88 content_purity | 13 | `SKILL.md:40` 含 `(2026-11-25；示例优先)`；`critical-rules-template.md:4,8,15,24,52` 含迁移/日期标签；`template-guide.md:35,63,108` 含日期/括注；`template-mapping.md:52` 含日期+sess 形态。均为 N1/N2/N3 变更痕迹/迁移脚手架候选，非行为语义 | **候选成立（G1 清理建议）**，非误报 | 逐条清理日期/迁移标注，保留行为语义；改写需用户授权 |
| plan-template-kit | S89 prohibition_scan | 0 | `SKILL.md:10,26,42,53-54` 有“不得/禁止/禁”；`template-mapping.md:146,231,233,328` 有禁止项；`template-guide.md`/`critical-rules-template.md` 也有大量禁令。detector 0 可能因文件级“action_hits 且 prohibition=0”逻辑未命中 | **detector 漏报风险（观察项）**，不直接判 G1 | 人工复核禁令三联质量；必要时增强 detector 或补 S89 人工表 |
| plan-collab-router | S88 content_purity | 3 | `critical-rules-collab.md:33` `[EVOLVED 2026-10-18 task-v187]`；`skill-collaboration.md:60,68` 含日期/变更说明。属于 N1 变更痕迹候选 | **候选成立（G2/G1 边界）** | 清理日期标签，保留行为语义与证据链到 commit |
| plan-collab-router | S89 prohibition_scan | 0 | `SKILL.md:40` 有“禁假设已装；...禁空等”；`skill-collaboration.md` 有反模式，但 detector 候选 0 | **未发现 G1 缺禁令面**；detector 0 与实际存在禁令不矛盾 | 抽样通过；建议补齐“禁止项/为何错/正确替代”三联格式 |
| plan-cost-guard | S88 content_purity | 3 | `SKILL.md:29` 日期修正括注；`cost-control.md:115` `2026-08-27`；`critical-rules-cost.md:4` 迁移说明 | **候选成立（G1 清理建议）** | 清理日期/迁移出处，保留规则语义 |
| plan-cost-guard | S89 prohibition_scan | 3 | `SKILL.md` action_hits 11，`billing.md` 16，`cost_log.md` 11，detector 候选 3（文件级 action>=阈值且 prohibition marker=0）。抽样：`billing.md` 有“❌/不计费/避免重复计费”但缺规范三联禁令格式；`cost_log.md` 为模板/日志，无明确“禁止项/为何错/正确替代” | **候选成立（G1/G2）** | 为 billing/cost_log/SKILL.md 补三联禁令或显式豁免模板文件（E2 需引用外部强约束） |

## 6. 必须产出 E：S86 模板/示例优先

| 技能 | 现状证据 | 判定 | 整改要求 |
|---|---|---|---|
| plan-template-kit | 有 `references/template-guide.md`、`template-mapping.md`、JSON 模板约定、`to-json`/`scan-template-spec.sh` 命令；但 SKILL.md 未给“最小可复制骨架+填写说明”的短模板块，读者需跳多份 reference | **部分满足（G2）** | 在 SKILL.md 或 reference 顶部补“最小可复制骨架+填写说明”（JSON 模板最小骨架 + checklist item 填写说明 + dry-run 命令）；避免只给长文 |
| plan-collab-router | 无最小可复制协同评估/移交记录骨架；只有规则指针 | **G1 缺口** | 新增 `references/collab-handoff-template.md` 或在 SKILL.md 给“移交评估最小记录骨架”（触发信号/探针结果/移交or嵌入/登记行） |
| plan-cost-guard | `references/cost_log.md` 是模板，但 SKILL.md 未明确“最小可复制记账骨架+填写说明”；billing 估算无最小示例块 | **G2** | 在 SKILL.md 增 5 行最小 cost_log 记录示例+字段填写说明，指向 cost_log.md |
| plan-history-recall | 有 `references/brief-template.md`、`experience-card-schema.md`，入口指针清晰 | **基本满足（PASS）** | 保持；可在 SKILL.md 补 3 行最小卡片示例 |
| plan-research-router | 有 research-routing.md，但无“调研记录最小骨架+来源锚填写说明” | **G2** | 增加最小调研记录模板：`问题/检索路径/证据锚/结论/未验证项` |
| plan-resume | 有 Rule 120 步骤与 7.11 evidence YAML 示例（`SKILL.md:102-110`） | **部分满足（PASS-边缘）** | 保留 YAML 示例；补“扫描报告最小骨架”链接或片段 |
| plan-template-advisor | 有 C1-C8 示例引用（外部 examples），但技能自身无最小候选骨架/填写说明 | **G2** | 新建 references 时补“候选模板最小骨架+填写说明+授权记录模板” |

## 7. 必须产出 F：S91/S82 质检门与验证手段

| 技能 | S82 步骤级验证手段 | S91 提交边界/QC 门 | 证据 | 判定 | 整改 |
|---|---|---|---|---|---|
| plan-collab-router | Rule 120 第4步 `grep 关键锚（本技能无独立脚本）`，有最小验证但判据偏弱 | 无显式 Q1 三要素（触发点/判据/失败处置）表；B1/B3/B5 隐含 | `SKILL.md:46-54` | **S82 G2 / S91 G2** | 为“移交评估结论输出/决策行登记”补 QC 门：触发=输出前；判据=探针结果+登记行+来源锚；失败=标 PARTIAL/STOP |
| plan-cost-guard | Rule 120 第4步 grep 关键锚；无 cost_log 写后复核命令 | 缺提交前质检门（记账写入/成本结论） | `SKILL.md:43-51` | **S82 G2 / S91 G2** | 增加“cost_log 记账后 Read 复核+累计门控判据”门 |
| plan-history-recall | Rule 120 第4步 `Read 产出 + grep 关键锚`，较好；但无固定命令/失败处置细则 | 有“主进程盘上抽查 ≥3 条证据锚”隐含门（`SKILL.md:56`），未写成 Q1 三要素 | `SKILL.md:56,77-85` | **S82 G2 / S91 G2** | 把“≥3 条证据锚抽查”升格为显式 QC 门并加失败处置（重派/标未验证） |
| plan-research-router | Rule 120 第4步 grep 关键锚；调研结论来源铁律有但无可判定门 | 缺 B1/B3 质检门 | `SKILL.md:47-55` | **S82 G2 / S91 G2** | 增加“来源锚缺失=FAIL、未验证项显式标注”门 |
| plan-resume | 有 7.11 evidence YAML 最小模板（S82 加强）；Rule 120 第4步 `bash scripts/scan-plans.sh` | 有报告必含字段与熔断/停点，但未整理为 Q1/Q2/Q3 审计表 | `SKILL.md:98-111,115-123` | **S82 PASS-边缘 / S91 G2** | 补提交前 QC 门：scan 输出存在、报告路径落盘、证据字段完整；失败=PARTIAL |
| plan-template-advisor | Rule 120 第4步 `grep -qF '卫星路由' SKILL.md` 过弱，不能验证候选产物/G1-G3 | 有 G1-G2-G3 文字门，但缺失败处置与证据锚留痕格式 | `SKILL.md:44-49,73-81` | **S82 G1 / S91 G1-G2** | 将 Rule 120 验证改为候选实物+review.md C1-C8+授权记录检查；补 Q1 三要素 |
| plan-template-kit | Rule 120 第4步 `bash scripts/scan-template-spec.sh`，有脚本验证；但未覆盖 S92/S87/四点同步后对齐 | 有一致性守护脚本提示，但无提交边界 Q1 表 | `SKILL.md:60-68` | **S82 G2 / S91 G2** | 增加“改模板后 scan-template-spec + template-catalog dry-run + 四点同步核销”门 |

## 8. 缺陷卡

### PLAN-01（S87 入口超预算：plan-resume）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/plan-resume/SKILL.md:1-123`；drift `plans/task-skill-compliance-audit-20261129/drift/plan-resume.json` `entry_budget.skill_md_bytes=11874, over_budget=true`
- 取证命令：`wc -c skills/plan-resume/SKILL.md`；`python3 -m json.tool .../plan-resume.json`
- 原始结果：`11874 /mnt/data/dev/task-planner-skill/skills/plan-resume/SKILL.md`；`"over_budget": true, "budget_bytes": 10000, "wiring_missing": ["frontmatter references / routing: standard-87-entry-budget.md","entry routing: Standard 87","entry summary: 10000-byte hard budget"]`
- 根因：恢复流程、打分/过滤/熔断/决策框架/证据模板细节堆积在入口；S87 wiring 未落盘。
- 风险：入口超 10K 触发 S87 FAIL，不得标 COMPLETE；每次加载吞入过多恢复细则，稀释 P0 守卫。
- 改法：
  - P0：按 §2.1 执行瘦身映射；补 S87 wiring 三件套；保留 P0 守卫摘要。
  - P1 替换草稿（入口摘要段，可直接替换 `## §7 自主推进模式` 及以下冗长细节）：
```md
## §7 自主推进模式（摘要）
- 默认：恢复触发点①②③自主续推 1 个计划至交付；执行中/`autonomous_resume:false`/用户逃生=只报告。
- P0 守卫：跨仓/跨项目只报告；`[blocked]/[hold]/[user-vetoed]/熔断`跳过；Goal 变更 STOP `[awaiting-user]`；禁自动 git 写操作。
- 决策：7.10 四测试(T1可逆/T2范围/T3宪法P0/T4先例)全 PASS 才裁决并落盘；7.11 证据 YAML 模板必填。
- 细则（按需加载）→ `references/autonomous-resume-detail.md`；触发：打分/过滤/熔断/决策框架/证据字段。
- Standard 87：SKILL.md ≤10000 bytes（硬门）；超限先瘦身再追加，见 `references/standard-87-entry-budget.md`。
```
- 复验命令：`wc -c skills/plan-resume/SKILL.md`；`bun scripts/detect_drift.ts skills/plan-resume --output /tmp/plan-resume.drift.json && jq '.entry_budget' /tmp/plan-resume.drift.json`
- 回滚：`git restore -- skills/plan-resume/SKILL.md skills/plan-resume/references/autonomous-resume-detail.md skills/plan-resume/references/resume-workflow.md`（若新建文件则 `git clean -fd -- skills/plan-resume/references/resume-workflow.md`）

### PLAN-02（S87 入口超预算 + 无 references：plan-template-advisor）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/plan-template-advisor/SKILL.md:1-81`；drift `plan-template-advisor.json` `entry_budget.over_budget=true, skill_md_bytes=10646`；`ls .../references` -> `No such file or directory`
- 取证命令：`wc -c skills/plan-template-advisor/SKILL.md`；`ls -la skills/plan-template-advisor/references`；`jq '.entry_budget,.lazy_pointers' .../plan-template-advisor.json`
- 原始结果：`10646 .../plan-template-advisor/SKILL.md`；`ls: cannot access .../references: No such file or directory`；`lazy_pointers.lazy_total=0`
- 根因：六步 SOP、审查授权、边界铁律全写在入口；无 references 拆分层，无法惰性加载。
- 风险：超预算阻断 COMPLETE；后续加规则只能继续膨胀入口；无 references 使 S90/S92 结构无法扩展。
- 改法：
  - P0：按 §2.2 新建 `references/advisor-sop.md`、`references/advisor-guardrails.md`，迁出 ①-⑥ 与边界细则；入口保留 6 步表+3 条 P0 摘要+S87 路由。
  - P1 新建文件首版目录大纲：
```md
# references/advisor-sop.md
## 1. 触发与示例优先硬入口（C1-C8，先实物后条款）
## 2. ① 项目分析（证据源/落盘）
## 3. ② 问题预测（高频类型×典型坑）
## 4. ③ 缺口映射与基底扫描（JSON/MD 双形态、三层查重）
## 5. ④ 模板产出（研究前置、template-candidate、双产物）
## 6. ⑤ 审查与用户授权（G1-G3、授权记录）
## 7. ⑥ 登记与回链（manifest、复用入口）
## 8. 最小可复制候选骨架与填写说明
## 9. 反模式与失败处置
```
```md
# references/advisor-guardrails.md
## 1. 禁写范围（官方 templates/、核心7文件）
## 2. 证据与调研依据（Rule 71，无依据不产出）
## 3. 授权前禁落盘（候选仅 template-candidate/）
## 4. 零新脚本与复用既有门
## 5. 命名/查重/单次≤3候选
## 6. 失败处置与回滚
```
  - P1 入口替换草稿：
```md
## SOP 摘要（详见 references/advisor-sop.md）
| 步骤 | 动作 | P0 门控 |
|---|---|---|
| ①分析 | 读 AGENTS/README/plans/git 证据 | 无盘上证据禁结论 |
| ②预测 | 高频类型×典型坑 | 坑须可追溯 |
| ③缺口 | 扫项目/用户/内置 JSON+MD | 禁凭记忆判缺口 |
| ④产出 | 研究前置，候选落 template-candidate/ | 无调研依据禁产出；未授权禁落盘 |
| ⑤审查 | G1-G3 + 用户明确授权 | 未授权不写持久库 |
| ⑥登记 | manifest + findings/progress 回链 | 证据闭环 |
Standard 87：SKILL.md ≤10000 bytes（硬门），见 `references/standard-87-entry-budget.md`。
```
- 复验命令：`wc -c skills/plan-template-advisor/SKILL.md skills/plan-template-advisor/references/*.md`；`bun scripts/detect_drift.ts skills/plan-template-advisor --output /tmp/pta.json && jq '.entry_budget,.lazy_pointers.summary' /tmp/pta.json`
- 回滚：`git restore -- skills/plan-template-advisor/SKILL.md`；新建 references 需 `git clean -fd -- skills/plan-template-advisor/references`

### PLAN-03（S87 入口超预算：plan-template-kit）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/plan-template-kit/SKILL.md:1-68`；drift `plan-template-kit.json` `entry_budget.over_budget=true, skill_md_bytes=10737`
- 取证命令：`wc -c skills/plan-template-kit/SKILL.md`；`jq '.entry_budget' .../plan-template-kit.json`
- 原始结果：`10737 .../plan-template-kit/SKILL.md`；`"over_budget": true`
- 根因：JSON 结构约定、沉淀细则、机械层边界在入口展开过多；S87 wiring 缺失。
- 风险：入口硬门 FAIL；新增模板类型时入口继续膨胀，影响选型路由加载成本。
- 改法：
  - P0：按 §2.3 迁出 JSON 结构/勾选约定与沉淀细节；入口保留 3-5 行摘要 + 指针 + S87 摘要。
  - P1 替换草稿：
```md
## JSON 模板最小契约（详见 references/template-guide.md#json-模板结构与勾选约定）
- 权威源：`templates/json/<type>.template.json`；MD 为教学视图。
- 勾选唯一权威源：`plan-state.json.template_checks[].checked`；手改 MD 勾态无效。
- 转换/核对：`template-catalog.sh to-json --dry-run|--write`，数量非 33 拒绝部分转换。
- Standard 87：SKILL.md ≤10000 bytes（硬门），见 `references/standard-87-entry-budget.md`。
```
- 复验命令：`wc -c skills/plan-template-kit/SKILL.md`；`bun scripts/detect_drift.ts skills/plan-template-kit --output /tmp/ptk.json && jq '.entry_budget' /tmp/ptk.json`
- 回滚：`git restore -- skills/plan-template-kit/SKILL.md skills/plan-template-kit/references/template-guide.md`

### PLAN-04（S92 子文档超预算：plan-research-router/critical-rules-research.md）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/plan-research-router/references/critical-rules-research.md:1-83`；drift `plan-research-router.json` `subdoc_budget.over_budget=[{file:"references/critical-rules-research.md",bytes:30499,ratio:1.02}]`
- 取证命令：`wc -c skills/plan-research-router/references/critical-rules-research.md`；`jq '.subdoc_budget' .../plan-research-router.json`
- 原始结果：`30499 .../critical-rules-research.md`；`"over_budget": [{"file":"references/critical-rules-research.md","bytes":30499,"ratio":1.02}]`
- 根因：Rule 58/63/75 三条长规则合并在单文件，Rule 75 含 75.0-75.15 扩展，累计超过 30K。
- 风险：单次 Read 接近/超过子文档预算，加载成本高；后续追加 Rule 75 子条会继续超限。
- 改法：
  - P0：按 §3.1 四列拆分；保留原文件名为薄索引 stub，避免外部引用悬空（S64/S80/S90 同步）。
  - P1 stub 替换草稿：
```md
# plan-research-router 规则索引（S92 拆分后）
> 本文件为索引 stub；规则正文已按 Rule 拆分，避免单文件 >30000 bytes。

| Rule | 文件 | 触发 |
|---|---|---|
| 58 调研分析证据纪律与核心目标达成门控 | `references/critical-rules-research-r58.md` | 调研/分析/归因任务、证据面清单、三态裁决 |
| 63 检索优先与反推诿纪律 | `references/critical-rules-research-r63.md` | 不知道/报错/用法不确定、反推诿、检索优先 |
| 75 网络调研主动激活与外部数据依赖纪律 | `references/critical-rules-research-r75.md` | NET-* 三态、反死磕、75.9-75.15 概念锚定/卡住即搜 |
```
- 复验命令：`wc -c skills/plan-research-router/references/critical-rules-research*.md`；`bun scripts/detect_drift.ts skills/plan-research-router --output /tmp/prr.json && jq '.subdoc_budget.over_budget' /tmp/prr.json`
- 回滚：`git restore -- skills/plan-research-router/references/critical-rules-research.md skills/plan-research-router/SKILL.md`；新建分片用 `git clean -fd -- skills/plan-research-router/references/critical-rules-research-r58.md ...`

### PLAN-05（S92 子文档超预算：plan-template-kit/template-mapping.md）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/plan-template-kit/references/template-mapping.md:1-340`；drift `plan-template-kit.json` `subdoc_budget.over_budget=[{file:"references/template-mapping.md",bytes:33559,ratio:1.12}]`
- 取证命令：`wc -c skills/plan-template-kit/references/template-mapping.md`；`jq '.subdoc_budget.files[] | select(.over_budget)' .../plan-template-kit.json`
- 原始结果：`33559 .../template-mapping.md`；`"bytes":33559,"ratio":1.12,"over_budget":true`
- 根因：决策树、路径速查、互斥关系、契约补充、验证命令、机制矩阵、工具选择映射集中在单文件。
- 风险：超过 30K 硬门；模板选型只需局部信息时也会被迫加载大文件。
- 改法：
  - P0：按 §3.2 拆分为索引 stub + catalog/guardrails/mechanism-matrix/tool-selection 四分片；更新 SKILL.md 指针与 frontmatter references。
  - P1 stub 替换草稿：
```md
# 场景化模板映射指南（索引）
> S92 拆分：原大文件按主题拆分，保留本索引作为稳定入口。

| 主题 | 文件 | 触发 |
|---|---|---|
| 决策树与选型入口 | `references/template-mapping.md`（本文件） | 先判任务类型/模板族 |
| 路径速查与互斥关系 | `references/template-mapping-catalog.md` | 选模板、查路径、避误选 |
| 定制红线与验证命令 | `references/template-mapping-guardrails.md` | 改模板、跑校验 |
| 机制适用性矩阵 | `references/template-mapping-mechanism-matrix.md` | Rule 37 画像裁剪 |
| 工具选择映射 | `references/template-mapping-tool-selection.md` | Rule 40.1/40.2 选工具面 |
```
- 复验命令：`wc -c skills/plan-template-kit/references/template-mapping*.md`；`bun scripts/detect_drift.ts skills/plan-template-kit --output /tmp/ptk.json && jq '.subdoc_budget.over_budget' /tmp/ptk.json`
- 回滚：`git restore -- skills/plan-template-kit/references/template-mapping.md skills/plan-template-kit/SKILL.md`；清理新分片 `git clean -fd -- skills/plan-template-kit/references/template-mapping-catalog.md ...`

### PLAN-06（S90 lazy_unrouted 声称未复现：plan-cost-guard / plan-research-router）
- 级别：P2
- 状态：OBSERVED（非 FAIL）
- 证据锚：`drift/plan-cost-guard.json` `lazy_pointers.summary.direct=4,unrouted=0`；`drift/plan-research-router.json` `lazy_pointers.summary.direct=2,unrouted=0`；`skills/plan-cost-guard/SKILL.md:14-16,41`；`skills/plan-research-router/SKILL.md:11,39,45`
- 取证命令：`python3 - <<'PY' ... print(lazy_pointers.summary/unrouted)`；`jq '.lazy_pointers' drift/plan-cost-guard.json drift/plan-research-router.json`
- 原始结果：两技能 `unrouted=[]`、`frontmatter_only=0`、`no_trigger_marker=0`；对应 references 文件均有正文指针+触发词。
- 根因：外部派发声称的 `lazy_unrouted` 计数与仓内 drift JSON schema/实测不一致；可能来自旧 detector 键名或不同扫描版本。
- 风险：若不核实会把候选误报为 FAIL，造成无效整改。
- 改法：
  - P2：在审计流程中固定记录 detector 版本/键名；保留本次实测结论。无需改技能内容。
  - P2 替换草稿（审计记录模板）：`| 候选 | 实测命令 | 实测结果 | 结论(detector候选≠FAIL/FAIL) |`
- 复验命令：`bun scripts/detect_drift.ts skills/plan-cost-guard --output /tmp/pcg.json && jq '.lazy_pointers.summary' /tmp/pcg.json`；同 plan-research-router
- 回滚：无代码改动；报告结论如需更正，`git restore -- plans/task-skill-compliance-audit-20261129/sem-plan.md`

### PLAN-07（S88/S89 候选抽样：plan-template-kit / plan-collab-router / plan-cost-guard）
- 级别：P1
- 状态：OPEN（候选成立项需清理/补齐；detector 漏报项为观察）
- 证据锚：drift JSON `content_purity/prohibition_scan`；`plan-template-kit/SKILL.md:40`；`plan-template-kit/references/critical-rules-template.md:4,8,15,24,52`；`plan-collab-router/references/critical-rules-collab.md:33`；`plan-collab-router/references/skill-collaboration.md:60,68`；`plan-cost-guard/SKILL.md:29`；`plan-cost-guard/references/cost-control.md:115`；`plan-cost-guard/references/critical-rules-cost.md:4`；`plan-cost-guard/references/billing.md:1-55`；`plan-cost-guard/references/cost_log.md:1-72`
- 取证命令：`jq '.content_purity,.prohibition_scan' drift/{plan-template-kit,plan-collab-router,plan-cost-guard}.json`；`sed -n ...` 对候选行抽样
- 原始结果：template-kit `content_purity.candidate_count=13, prohibition_scan.candidate_count=0`；collab `3/0`；cost `3/3`。抽样显示 N1/N2/N3 日期/迁移痕迹真实存在；cost 的 billing/cost_log 有动作指令但缺三联禁令。
- 根因：历史迁移/日期标注残留；部分 reference 为模板型文档未补禁止项三联；S89 detector 为文件级启发式，存在漏报可能。
- 风险：S88 噪音增加上下文成本并诱导过时口径；S89 缺口使 agent 在计费/记账场景边界不清。
- 改法：
  - P1：清理 S88 G1 候选（删日期/迁移标注，保留行为语义）；为 plan-cost-guard `billing.md`/`cost_log.md`/`SKILL.md` 补三联禁令或登记 E2 豁免。
  - P1 替换草稿（cost_log.md 可粘贴禁令块）：
```md
## 禁止项（S89）
| 禁止项 | 为何错 | 正确替代 |
|---|---|---|
| 在未实测调用记录时编造 opus 次数/来源 | 伪造成本证据，误导节流决策 | 只记录可追溯事件；未知写“未记录/未验证”并附原因 |
| 将 haiku/sonnet 子代理调用计入 opus 累计 | 口径污染，触发错误门控 | 按模型档位分列；opus 累计仅含主会话/opus Skill/subagent 升级 |
| 复用旧会话 cost_log 不更新累计/时间 | 历史污染当前会话决策 | 新会话新建或清零累计区块，并标注会话/日期来源 |
```
- 复验命令：`bun scripts/detect_drift.ts skills/plan-cost-guard --output /tmp/pcg.json && jq '.content_purity.candidate_count,.prohibition_scan.candidate_count' /tmp/pcg.json`
- 回滚：`git restore -- skills/plan-template-kit/SKILL.md skills/plan-template-kit/references/*.md skills/plan-collab-router/references/*.md skills/plan-cost-guard/SKILL.md skills/plan-cost-guard/references/*.md`

### PLAN-08（S86 模板/示例优先缺口：plan-template-kit 部分满足，其余 plan-* 缺最小骨架）
- 级别：P1
- 状态：OPEN
- 证据锚：`plan-template-kit/SKILL.md:28-37,40`（有约定但无最小可复制骨架）；`plan-history-recall/references/brief-template.md,experience-card-schema.md`（有模板，PASS）；`plan-resume/SKILL.md:102-110`（有 evidence YAML）；`plan-collab-router/SKILL.md` 无移交记录骨架；`plan-cost-guard/references/cost_log.md` 有模板但 SKILL 无填写说明。
- 取证命令：`find skills/plan-template-kit -maxdepth 2 -type f | sort`；`grep -n "示例\|骨架\|template" skills/plan-*/SKILL.md`
- 原始结果：plan-template-kit 有 references 与 scripts，但 SKILL 无“最小可复制骨架+填写说明”段；collab/cost/research/advisor 缺显式最小骨架。
- 根因：知识型卫星技能偏重规则指针，缺少“一眼可复制”的最小产物模板。
- 风险：执行者理解偏差，产出格式不一致；审查时缺少对照基线。
- 改法：
  - P1：各技能补“最小可复制骨架+填写说明”段（<=20行），复杂模板仍放 references。
  - P1 替换草稿（通用嵌入块）：
```md
## 最小可复制骨架（S86）
> 填写说明：仅替换尖括号字段；未取证字段写“未验证”；产出前按 QC 门核对。
```text
<artifact-type>: <name>
input: <path/url>
evidence: <file:line|command -> output>
decision: <pass/fail/partial>
notes: <为何 + 下一步>
```
```
- 复验命令：`grep -n "最小可复制骨架\|填写说明" skills/plan-collab-router/SKILL.md skills/plan-cost-guard/SKILL.md skills/plan-research-router/SKILL.md skills/plan-template-advisor/SKILL.md skills/plan-template-kit/SKILL.md`
- 回滚：`git restore -- skills/plan-collab-router/SKILL.md skills/plan-cost-guard/SKILL.md skills/plan-research-router/SKILL.md skills/plan-template-advisor/SKILL.md skills/plan-template-kit/SKILL.md`

### PLAN-09（S91/S82 QC 门与验证手段偏弱：7 技能共性 + advisor 明显不足）
- 级别：P1
- 状态：OPEN
- 证据锚：7 技能 Rule 120 段：`plan-collab-router/SKILL.md:46-54`、`plan-cost-guard:43-51`、`plan-history-recall:77-85`、`plan-research-router:47-55`、`plan-resume:115-123`、`plan-template-advisor:73-81`、`plan-template-kit:60-68`；advisor G1-G3 仅文字门（`:44-49`）。
- 取证命令：`grep -n "## 交付前必要步骤\|Rule 120\|验证实跑" skills/plan-*/SKILL.md`
- 原始结果：7/7 有 Rule 120，但验证多为 `grep 关键锚`/单命令；缺 S91 三要素（触发点/可判定判据/失败处置）成套表；advisor 验证为 `grep -qF '卫星路由'`，不足以证明候选/G1-G3。
- 根因：Rule 120 统一最小步被当作充分 QC；未按 B1-B5 提交边界建门。
- 风险：可出现“步骤执行了但边界未检查”的假完成；审查结论不可复核。
- 改法：
  - P1：为各技能补 S91 最小 Q1 表（提交边界+触发+判据+失败处置）；S82 验证命令改为产物相关实跑。
  - P1 替换草稿（可粘贴到各技能 Rule 120 后）：
```md
## S91 最小质检门（提交前）
| 边界 | 触发点 | 判据 | 失败处置 |
|---|---|---|---|
| B1 交付用户 | 输出结论前 | 结论含证据锚；未验证项显式标注 | 标 PARTIAL/未验证，禁止声称完成 |
| B2 写持久面 | 写文件前后 | 写前展示范围，写后 Read 复核关键锚 | 回滚本次写入并登记原因 |
| B5 状态上报 | 标完成前 | Rule 120 五步证据齐全 | 不得标 COMPLETE，改 PARTIAL+缺口清单 |
```
- 复验命令：`grep -n "S91 最小质检门\|触发点\|判据\|失败处置" skills/plan-*/SKILL.md`
- 回滚：`git restore -- skills/plan-collab-router/SKILL.md skills/plan-cost-guard/SKILL.md skills/plan-history-recall/SKILL.md skills/plan-research-router/SKILL.md skills/plan-resume/SKILL.md skills/plan-template-advisor/SKILL.md skills/plan-template-kit/SKILL.md`

## 9. 审计结论

- **S87**：7 技能中 3 个 FAIL（plan-resume/plan-template-advisor/plan-template-kit），均缺 S87 wiring；已给逐文件瘦身映射与 plan-template-advisor 新建 references 目录大纲。
- **S92**：2 个 FAIL（plan-research-router/critical-rules-research.md 30499B、plan-template-kit/template-mapping.md 33559B）；已给四列切分映射。
- **S90**：派发声称 lazy_unrouted（cost 3、research 1）**未复现**，实测 `unrouted=0`；按“detector 候选≠FAIL”记录。
- **S88/S89**：抽样确认 plan-template-kit/collab/cost 存在 S88 候选；cost 存在 S89 候选；template-kit S89=0 但人工抽样发现禁令三联质量仍需复核（detector 漏报风险，观察项）。
- **S86**：plan-history-recall 基本满足；plan-resume 边缘满足；plan-template-kit 部分满足；collab/cost/research/advisor 存在缺口。
- **S91/S82**：7/7 有 Rule 120，但 QC 三要素与验证判据普遍偏弱；plan-template-advisor 验证命令明显不足。

**本报告只报不改。** 未经用户授权，不对 `skills/**` 与部署位做任何写入。
