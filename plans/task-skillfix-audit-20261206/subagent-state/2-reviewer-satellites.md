# 2-reviewer-satellites — 卫星技能 skill-fix 只读快审（人工深审面）

- 角色: General Reviewer（只读；唯一写权限=本检查点文件）
- 仓库根: /mnt/data/dev/task-planner-skill
- 审计口径: 已 Read `/home/terry/.zcode/skills/skill-fix/references/standard-89-prohibition-lists.md`（S89 三联禁令/G1-G3/E1-E3）与 `standard-94-comprehension-audit.md`（S94 D1 文件引用可解析 / D2 用词可判定）。
- 数据面: `ls skills/*/SKILL.md` = 25（1 核心 task-planner + 24 卫星）；机械面已扫，本件为人审面，未修改任何被审查文件。

## 结论
**有条件通过**：24 卫星 frontmatter 的 name 一致性 100%（24/24）；无 P0。核心风险集中在 ①task-discipline 规则索引体系的三处计数漂移与两处悬空引用；②part10 44KB 超 S92 且索引标注仍是旧尺寸；③三入口 S89 禁令清单普遍缺「为何错」列、S94 裸文件名首现。以下 11 条均附 file:line + 原文摘录 + 判定 + 复现命令（evidence 四元组）。

---

## 任务 1 — 全 24 卫星 frontmatter 快扫

### 1.1 name 与目录一致性（正面结论，INFO）
24/24 卫星 `name:` 值 == 所在目录名（`for f in skills/*/SKILL.md; grep '^name:'` 逐行核对）。无异常。

### 1.2 allowed-tools 形态（P2，形态不统一）
- **逗号串形态（8）**：authority-ledger:4、lean-refine:5、media-planner:4、research-channels:4、sync-cleanup:5、task-discipline:4、task-dispatch:4、verification-gate:5 — 均形如 `allowed-tools: "Read, Write, Edit, Bash, Grep, Glob"`。
- **YAML 数组形态（1，异类）**：`todo-skill/SKILL.md:4-16` `allowed-tools:` 后接 12 行 `- Bash`/`- Read`/…`- TaskGet`，含 TaskCreate/TaskUpdate/TaskList/TaskGet/Agent/Skill 等非通用工具名。
- **字段缺失（15）**：context-corrector、error-fix-prompt-forge、iterative-optimizer、longform-continuity、md-edit-ops、plan-collab-router、plan-cost-guard、plan-history-recall、plan-resume、plan-research-router、plan-template-advisor、plan-template-kit、progress-tracker、task-drift-guard、workflow-model-tiers。
- 判定：CLI 兼容层面 24 个均可加载（数组与逗号串均合法），不构成阻断；但三种形态并存削弱可预测性。建议：统一为逗号串（或统一数组），并对 15 个缺字段卫星按实际最小权限补声明（尤其只读型 research/plan-* 被隐式授予全工具）。

### 1.3 model 声明（P2，缺失面大）
- sonnet（5）：authority-ledger:5、lean-refine:4、plan-history-recall:3、plan-resume:3、sync-cleanup:7。
- haiku（5）：context-corrector:4、progress-tracker:4、task-drift-guard:4、todo-skill:17、verification-gate:4。
- 无 `model:`（14）：error-fix-prompt-forge、iterative-optimizer、longform-continuity、md-edit-ops、media-planner、plan-collab-router、plan-cost-guard、plan-research-router、plan-template-advisor、plan-template-kit、research-channels、task-discipline、task-dispatch、workflow-model-tiers。
- 判定：与 Rule 91（模型档位强制匹配）/Rule 110（任务分级×模型档位）的「档位经济」取向不一致——14 个卫星无默认档，实际走宿主默认。建议：为规则/索引型卫星显式钉 `model: haiku`，为分析型钉 `sonnet`。

### 1.4 description 触发精度（P2，6 个弱触发）
缺显式触发句（「当…触发/Use when/用户直呼/适用」）的 6 个：
- `task-discipline/SKILL.md:3` `description: 执行纪律与工作产物维护（执行纪律/错误闭环/证据面/调研/模板/反思/可靠性/能力沉淀/卫生/交互/超时/注释/来源锚/变更吸收/工作产物）`
- `task-dispatch/SKILL.md:3` `description: 子代理派发与拆分调度（子代理派发/拆分/并行调度/粒度门/伴飞/返回格式校验/执行体选型；…）`
- `media-planner/SKILL.md:3` `description: 媒体制作任务派发（媒体制作/视频生成/图片生成/剧集创作/单元线并行/内容要求分级）`
- `todo-skill/SKILL.md:3` `description: 将用户大目标拆解为结构化步骤，通过混合模式（Agent 拆解 + 原生 Task 执行 + 持久化同步）逐项推进完成。`
- `workflow-model-tiers/SKILL.md:3` `description: 工作流模型分档（Rule 91 对齐）— 在 dynamic-workflow 脚本内按任务力度为子代理分配 CCR 四档…`
- `md-edit-ops/SKILL.md:3` 关键词罗列式，仅描述功能无触发条件。
- 判定（S90 口径：简介须带触发要素）：task-discipline/task-dispatch 正文有「卫星路由」触发段（:22-24），description 层面的自动发现仍偏弱。建议：每个 description 末尾补一句「当<条件>时触发」。

---

## 任务 2 — 超限文件 part10 深审

**对象**：`skills/task-discipline/references/critical-rules-discipline-part10.md`
- 结构：85 行 / 44015 B；Rule 标题 4 个（97:5 / 98:46 / 99:57 / 100:70 行）；标题即整段（Rule 97 独占 L5-45）。
- 长行分布：`>300` 字符 34 行、`>500` 字符 11 行、`>1000` 字符 0 行 → 超长由「Rule 97 多子条 + Rule 100 七子条」的密集单段造成，非个别失控行。
- 段字节（sed|wc -c 实测）：header 184 B、Rule97 24167 B（55%）、Rule98 4356 B、Rule99 6113 B、Rule100 9195 B。
- **判定 [S92|P1]**：44015 B > 30000 B 上限，超 14015 B。

**切分映射建议（不动手）**：
| 新卷 | 承载 | 源行区间 | 预估字节 | 依据 |
|---|---|---|---|---|
| part10（保留） | Rule 97（含 97.0–97.10 全部子条） | L5-45 | ≈24167 B | 单 Rule 语义完整、内部十子条并列，独立成卷后 <30K |
| part13（新增） | Rule 98 + 99 + 100 | L46-85 | ≈19664 B | 三条各自独立且合计 <30K，同为「触发纪律/授权纪律/落点纪律」执行域 |

- 切点：**L45/L46 之间**（Rule 97 末 → Rule 98 起），天然段落边界，无需拆 Rule。
- 若追求均衡可二切：Rule 97 的 97.8/97.9/97.10（L18-45，三个机器门子条，≈17K）另起 part14；但当前 24K 已合规，属可选。
- **联动必改**（切分时）：`critical-rules-discipline.md` 索引段 part10 的旧标注 26654 B → 更新；`SKILL.md:95` part10 索引行不变、新增 part13 行；`SKILL.md:78-80` Rule 98/99/100 锚点需重定向到 part13（当前指向主卷的 `### 98/99/100` 段，而主卷并无该标题，见 3.1.3）。

---

## 任务 3 — 三代表入口深审（S89 + S94 + 结构）

### 3.1 task-discipline/SKILL.md（13591 B / 129 行，入口 <20K ✓）
结构分层：定位(9)→域边界(13)→卫星路由(22)→规则索引(27)→脚本(101)→参考文档(108)→高危禁令(115)→交付前步骤(122)。分层清晰、无混层 ✓。

- **[S89|P2] L115-120** 「高危禁令（写入/删除/部署，P0 摘要）」三条形如 L117 `禁止：主进程绕过派发直接写受管文件 → 替代：白名单外一律 Agent() 派发 executor.` — 只有「禁止项|正确替代」两列，缺「为何错（后果）」列；且三列禁令集中在文末而非就近各操作章节 → S89 §5 G2。L120 虽指向 `task-planner references/review-prohibitions.md` 三联细则（E2 部分兜底），但该外部细则不覆盖本技能全部操作面。建议：按 S89 §2 补「为何错」列，或显式声明 E2 并列出被兜底的错误面。
- **[S64|P1] 主卷 `references/critical-rules-discipline.md:4`**：`> 本文件为索引（S92 拆分）；机器兼容全文见技能根 \`critical-rules-discipline.full.md\`。` — 全仓 `find skills -name critical-rules-discipline.full.md` = 空，悬空引用。建议：删该句或补建 full.md（若 full.md 为历史产物，改为指向 `references/critical-rules-discipline.md` 自身 + 分卷索引）。
- **[S94/S64|P2] `SKILL.md:99`**：`见 \`references/critical-rules-discipline.md\` \`### 107\`` — `grep -rlE '^### 107' skills/task-discipline/references/` = 空（107 全文未落盘，仅索引表 L85 有行）。建议：改为指向实际承载文件，或标注「待落盘」。
- **[计数|P2] 三处口径不一**：L15「共 54 条」、L24 卫星路由列 52 个 Rule 号、L29-97 规则索引表 55 行（实测 `sed -n '29,97p' | grep -cE '^\| [0-9]+ \|'` = 55）、L99/L110「54 条全文」。差值来自 Rule 105/106/107 在索引表 L83-85 有行但未进 L24 路由、未计入 54。建议：统一为 55（或明确 54=已落盘全文、55=含 3 条待落盘索引）。
- **[S94|P2] L78-85**：Rule 98/99/100/101/102/105/106 的锚点写 `\`references/critical-rules-discipline.md\` \`### N\` 段`，但主卷是索引文件、并无 `### N` 标题（实测 `### 98/99/100` 在 part10、`### 101/102` 在 part11、`### 105` 在 part11、`### 106` 在 part12）。建议：锚点改指对应分卷（如 Rule 98 → `references/critical-rules-discipline-part10.md` `### 98`）。

### 3.2 task-dispatch/SKILL.md（7163 B / 99 行，入口 <20K ✓）
结构：定位(9)→域边界(13)→卫星路由(22)→规则索引(26)→模型分级(51)→脚本(64)→参考文档(77)→高危禁令(84)→交付前步骤(92)。分层清晰 ✓；L53 明确「数值单一来源=200 行」并声明机器守护，属良好锚定。

- **[S94 D1|P2] L53**：`由 \`selftest-read-delegation.sh\` 守护，禁另立数值` — 首现裸文件名；实测文件在 `skills/task-planner/scripts/selftest-read-delegation.sh`（L74 脚本表才给全路径）。建议：L53 首现处改为 `../task-planner/scripts/selftest-read-delegation.sh`。
- **[S89|P2] L84-90** 高危禁令 5 条「禁止→替代」两列，同样缺「为何错」列（如 L86 `禁止：同文件多执行体并行写 → 替代：按文件分组串行或拆 S-unit.`）→ G2。建议：补后果列。
- **[S94|P2] L3 description** 无触发句（见 1.4）。

### 3.3 verification-gate/SKILL.md（15745 B / 135 行，入口 <20K ✓）
结构：定位(12)→三阶段表(16)→调用时机(24)→执行步骤(34)→反作弊规约(77)→脚本索引(106)→References(119)→交付前步骤(128)。分层清晰；L77-104 严禁清单 13 条为三入口中禁令最完备者。

- **[S89|P2] L87-100** 严禁清单 13 条形如 L89 `❌ 严禁空洞/自证验证命令（\`true\`、\`echo ok\`、不消费产出物的命令）` — 多数自带后果（「=作弊实锤」「验证作废」），但无标准化「为何错|正确替代」两列；正向要求仅在 L81-85 集中给出，非就近成对 → G2（非 G1，因 L82-85 与 L102 冻结协议提供部分替代指引）。建议：补三联表，或按 S89 §5 声明 E2（列出被 check-vc-nonvacuous.sh 兜底的面）。
- **[S94 D1|P1] 裸文件名密集区**：
  - L78 `与机械层 \`check-vc-nonvacuous.sh\`（拦空洞命令）互补` — 首现裸名；实测在 `skills/task-planner/scripts/check-vc-nonvacuous.sh`（L117 才给路径）。
  - L98 `须持 \`probe-channel.sh\` 产生的…` / `由 \`cite-source.sh --class doc|spec\` 写入` / `机器门 \`check-availability-claims.sh\``；L99 `机器门 \`check-decision-evidence.sh\``；L100 `机器门 \`check-research-footing.sh\`` — 5 个首现裸名，实测全部在 `skills/task-planner/scripts/`。
  - 该段是运行期门控语义位（「须持…方可」），读者无法免检索定位 → S94 §5 G1（D1 无声明裸名首现）。建议：首现处统一加 `../task-planner/scripts/` 前缀；L106-117 脚本索引表补入这 5 个机器门。
- **[S94|P2] L3 description** 触发词齐备（「当…时触发。也适用于…」）✓，无需整改。

---

## 任务 4 — 计数面

- **[文档一致性|P1] `AGENTS.md:9`**：`其余 23 个是伴随/卫星 Skill（合计 24 个；以 \`ls skills/*/SKILL.md\` 为准）` — 实测 `ls skills/*/SKILL.md | wc -l` = 25，卫星 = 24。应改为「其余 24 个…合计 25 个」。与背景一致，确认成立。
- **[S94|P2] `critical-rules-discipline.md` 分卷字节标注 5 处漂移**（标注 vs `wc -c` 实测）：part03 27996/28791、part05 25292/26516、part08 26066/26991、**part10 26654/44015**、part12 23716/23984。part10 标注仍是拆分前旧值，掩盖了 S92 超限。建议：改索引标注为实测值，并加一条 selftest 断言标注==实测。
- **[INFO|无漂移] `README_zh.md:131`**：`10 个伴生 agent（plan-writer / … / analysis-brainstormer）` vs `ls skills/task-planner/companion/agents/*.md | wc -l` = 10 ✓ 一致。
- **[INFO|无漂移]** 根文档 README_zh.md / INSTALL_zh.md / CONTRIBUTING_zh.md / CHANGELOG.md / CLAUDE.md / RETRIEVAL_EXCLUDE.md 中 grep `24/23/25 个技能|卫星` 均无命中（命中项均在 `plans/archive/` 历史记录与 `knowledge/` 判例，非当前声明）。

---

## 分级清单（用户指定格式 `[S标准号|P0/P1/P2] 位置 | 现象 | 建议修法`）
1. `[S92|P1] skills/task-discipline/references/critical-rules-discipline-part10.md:1-85 | 44015B 超 30K，Rule97 独占 24167B，长行 34 行>300 字符 | 按 L45/L46 切为 part10(Rule97≈24K)+part13(Rule98/99/100≈20K)，联动改索引 26654B 与 SKILL.md:78-80 锚点`
2. `[S64|P1] skills/task-discipline/references/critical-rules-discipline.md:4 | 指向不存在的 critical-rules-discipline.full.md（全仓 find=空） | 删该句或补建 full.md`
3. `[文档一致性|P1] AGENTS.md:9 | 「合计 24 个」vs 实测 25 个 SKILL.md | 改为「其余 24 个…合计 25 个」`
4. `[S94 D1|P1] skills/verification-gate/SKILL.md:78,98,99,100 | check-vc-nonvacuous.sh/probe-channel.sh/cite-source.sh/check-availability-claims.sh/check-decision-evidence.sh/check-research-footing.sh 首现裸名，均为运行期门控语义位 | 首现加 ../task-planner/scripts/ 前缀并补入脚本索引表`
5. `[S89|P2] skills/task-discipline/SKILL.md:115-120、skills/task-dispatch/SKILL.md:84-90、skills/verification-gate/SKILL.md:87-100 | 三入口禁令清单均只有「禁止→替代」两列，缺「为何错」列，且未就近成对 | 补三联第三列或声明 E2 兜底面`
6. `[S94/S64|P2] skills/task-discipline/SKILL.md:78-85 | Rule 98-106 锚点指向主卷 ### N，主卷为索引无该标题（98-100 在 part10、101/102/105 在 part11、106 在 part12） | 锚点重定向到对应分卷`
7. `[计数|P2] skills/task-discipline/SKILL.md:15,24,29-97,99,110 | 54 条 / 52 个 / 55 行三口径不一（差 Rule 105/106/107） | 统一口径并写明「已落盘 vs 索引」`
8. `[S94|P2] skills/task-discipline/references/critical-rules-discipline.md:索引段 | 5 处分卷字节标注漂移（part03/05/08/10/12），part10 旧值 26654 掩盖超限 | 改实测值 + 加标注==实测断言`
9. `[S94/S64|P2] skills/task-discipline/SKILL.md:99 | 引用 ### 107 锚点，全仓 references 无该标题 | 改指实际文件或标「待落盘」`
10. `[frontmatter|P2] 24 卫星（清单见 1.2/1.3/1.4） | 15 个无 allowed-tools、14 个无 model、todo-skill 数组形态异类、6 个 description 无触发句 | 统一形态；按最小权限补声明；description 补触发句`
11. `[INFO] 24/24 卫星 name==目录名；README_zh.md:131 伴生 agent 10 个与实测一致；根文档无其它技能计数漂移 | 无 | 无需整改`

## evidence 四元组（对象 | 摘录 | 判定 | 复现）
- E1 `skills/task-planner/../task-discipline/references/critical-rules-discipline-part10.md:5` | `### 97 惰性上抛禁令与不可用判词证据门` | S92 超限（wc -c=44015） | `wc -c skills/task-discipline/references/critical-rules-discipline-part10.md`
- E2 `critical-rules-discipline.md:4` | `机器兼容全文见技能根 \`critical-rules-discipline.full.md\`` | S64 悬空 | `find skills -name critical-rules-discipline.full.md`（空）
- E3 `AGENTS.md:9` | `其余 23 个…（合计 24 个…）` | 计数漂移 | `ls skills/*/SKILL.md | wc -l` = 25
- E4 `verification-gate/SKILL.md:98` | `须持 \`probe-channel.sh\` 产生的 \`evidence_faces…\`` | S94 D1 裸名首现 | `find skills -name probe-channel.sh` → task-planner/scripts/
- E5 `task-discipline/SKILL.md:24` | `Rule 4,6,7,…,102` | 52 个 vs 索引表 55 行 | `sed -n '29,97p' … | grep -cE '^\| [0-9]+ \|'` = 55
- E6 `task-dispatch/SKILL.md:53` | `由 \`selftest-read-delegation.sh\` 守护` | S94 D1 裸名首现 | `find skills -name selftest-read-delegation.sh` → task-planner/scripts/

## 8 字段回执
- status: completed（只读快审完成，未改任何被审查文件）
- acceptance: 4/4 任务项完成（frontmatter 快扫、part10 深审+切分映射、3 入口 S89/S94+结构、计数面）
- files: 24 卫星 SKILL.md + task-discipline/references/{critical-rules-discipline.md, critical-rules-discipline-part10.md, part01-12} + task-dispatch/references/critical-rules-dispatch.md + verification-gate/SKILL.md + AGENTS.md + README_zh.md
- evidence: 见上 E1-E6；每 finding 均附 file:line + 原文摘录
- checkpoint: /mnt/data/dev/task-planner-skill/plans/task-skillfix-audit-20261206/subagent-state/2-reviewer-satellites.md（本文件）
- findings_written: 11（P1×4 / P2×6 / INFO×1）
- blockers: 无（无 P0；4 条 P1 为「应当修」，不阻断后续任务推进）
- confidence: HIGH（机械面命令 + 全文 Read 双证；唯一不确定项=Rule 107 是否「应落盘」，已按当前实态判定）
