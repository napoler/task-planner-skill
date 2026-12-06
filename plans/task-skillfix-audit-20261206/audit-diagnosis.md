# skill-fix 阶段 1 诊断报告 — task-skillfix-audit-20261206

> 生成：2026-12-06 · 机械面=批量扫描器（tmp/skillfix-audit-evidence.json）+ 引用面 grep；人工深审面=双子代理审计表（回执填充）
> Scope Lock：/mnt/data/dev/task-planner-skill/skills/（25 技能）+ 仓库根文档计数面；排除用户级保护区

## A. 机械面已确认违规（第一手证据，扫描器实测）

| # | 标准 | 级 | 对象 | 现象 | 引用面影响 |
|---|---|---|---|---|---|
| A1 | S87 | P0 | task-planner/SKILL.md | 20618B > 20000B（超 618B）；SPEC-INLINE 渲染区块 5686B 占 28% | 渲染链（spec-contract sync），禁手工直改 |
| A2 | S92 | P0 | task-planner/references/critical-rules-part05.md | 79521B > 30000B（2.65×）；281 行 19 条 Rule（115-133）长行密文 | SKILL.md+check-effectiveness+5 selftest |
| A3 | S92 | P0 | task-planner/templates/task_plan.md | 55573B > 30000B（1.85×）；722 行 init 骨架（说明文字 75%） | init 渲染契约+check-plan-dispatch+5 selftest |
| A4 | S92 | P0 | task-discipline/references/critical-rules-discipline-part10.md | 44015B > 30000B（1.47×）；86 行 Rule 100 段长行密文 | SKILL.md+索引（影响面最轻） |
| A5 | 计数 | P2 | 根 AGENTS.md §1 | 「合计 24 个」vs 实测 25（ls skills/*/SKILL.md） | 文档措辞 |

## B. 人工深审面（双子代理审计表汇总，全表锚=plans/task-skillfix-audit-20261206/subagent-state/）

### B1 task-planner 入口深审（12 条：P0×2/P1×6/P2×4，checkpoint=1-reviewer-entry.md）

| # | 标准 | 级 | 位置 | 现象与修法 |
|---|---|---|---|---|
| B1-1 | S87 | P0 | L1-137 | 20618B 超 618B；**最小修复=删 5 处变更注释 907B→19711B PASS**；中/全场景=2977B/5271B 外迁（预测 17641B/15347B） |
| B1-2 | S87 | P0 | 全文 | 缺「20000B 预算摘要行+S87 路由行」、frontmatter 无 references: 键（适用性存疑已登记） |
| B1-3 | S88 | P1 | L95/L96×3/L130 | 5 处变更痕迹注释 907B（N1/N4 迁 CHANGELOG 或删——主句已含计数无语义损失） |
| B1-4 | S93 | P1 | L66/L71-72 | H2（987B）与 I2（1159B）细节滞留未外迁+缺触发谓词（落点 references 已存在） |
| B1-5 | S94 | P1 | L117/L106/L57/L58/L74/L132-134 | 8 处裸名（最高=跨技能脚本 sync-cleanup 两脚本） |
| B1-6 | S94 | P1 | L112/L118 | 「关联面四族」无定义锚（门控语义位） |
| B1-7 | S89 | P1 | L11 | P0 安全禁令混排缺「为何错/正确替代」三联 |
| B1-8 | S89 | P2 | 11 处 | 操作/决策面禁令三联缺第三列（SPEC 反例列与 L63 合规不动） |
| B1-9 | S94 | P2 | 6 处 | 术语首现无锚（四文件罗盘/PLANCTL CHECK/D-A-B-C-E/T1-T5/V-N/[M]） |
| B1-10 | S88 | P2 | L112 | 与 L118 同义重复 120B |
| B1-11 | S87 | P1 | SPEC-INLINE L13-47 | 5686B 占 28%；good/bad 列 2294B 可裁但**须改渲染链**（spec-contract.py+install-stub 两处+sha 锚，禁手改） |
| B1-12 | S88 | P2 | L7 | hooks 注释判 G2 保留（解释性） |

### B2 卫星快审（11 条：P1×4/P2×6/INFO×1，checkpoint=2-reviewer-satellites.md）

| # | 标准 | 级 | 位置 | 现象与修法 |
|---|---|---|---|---|
| B2-1 | S92 | P1 | task-discipline part10 | 44015B；切点 L45/46→part10(Rule97≈24K)+part13(Rule98-100≈20K)，联动 SKILL.md:78-80 |
| B2-2 | S64 | P1 | task-discipline 主卷:4 | 悬空引用 critical-rules-discipline.full.md（全仓不存在）→删句 |
| B2-3 | 文档 | P1 | 根 AGENTS.md:9 | 24→25（实测 ls） |
| B2-4 | S94 | P1 | verification-gate SKILL.md:78,98-100 | 6 个跨技能脚本首现裸名（../task-planner/scripts/ 前缀） |
| B2-5 | S89 | P2 | 三卫星入口 | 禁令清单缺「为何错」列（补三联或声明 E2 兜底） |
| B2-6 | S94 | P2 | task-discipline:78-85 | Rule 98-106 锚点指向主卷无该标题（重定向分卷） |
| B2-7 | 计数 | P2 | 同文件 5 处 | 54/52/55 三口径不一 |
| B2-8 | S94 | P2 | task-discipline 索引 | 5 处分卷字节标注漂移（part10 旧值掩盖超限）→改实测值 |
| B2-9 | S94 | P2 | 同 SKILL.md:99 | ### 107 悬空锚 |
| B2-10 | fm | P2 | 24 卫星 | 15 无 allowed-tools/14 无 model/todo-skill YAML 数组异类/6 无触发句 |
| B2-11 | — | INFO | README agent 10 个 | 与实测一致 |

### B3 修复批范围与豁免判定（用户已授权纠正；S92 加载面定义适用）

- **本批修**：B1-1/2/3（S87+S88 入口最小修复+预算行）、B1-4/5/6/7（S93/S94/S89 入口面）、B2-1/2/3/4（part10 切分+悬空句+计数+裸名）、B2-6/7/8/9（散点）、S90 补句（C 节）、part05 切分（A2，引用面 7 文件同步）
- **判 N/A 豁免**（CR MAJOR-2 复核后**撤销豁免，改判工单**）：A3 templates/task_plan.md——S92 §1 明文将 templates/ 列入扫描面，原"机器消费面非加载面"论证与标准文本冲突；用户原话「纠正」不构成保留超限的 E1 豁免。**处置=登记已排期专项工单**（55573B 骨架瘦身高风险：涉及 init-session 渲染契约+Rule 34.2 模板登记链+plan-tier 等 selftest 回归，须独立小批实施）；S92 该项如实维持 FAIL，本任务 outcome 相应判 PARTIAL；B2-10 frontmatter 形态=统一动作大收益薄，登记建议泊车
- **专项工单泊车**：B1-11 SPEC-INLINE 渲染链瘦身（须 spec-contract.py+install-stub 两处+sha 锚+check 链，禁手改区块）、B1-8/9 三联与锚词批量补（11+6 处逐条精修，随下次入口改版批量做）

## C. S90 孤儿复核（扫描器 P1 → 降级说明）

references/critical-rules-part02/03/04.md 在入口正文零点名，但经 references/critical-rules.md 索引中转（part01/part05 有索引节，02-04 各 1 次点名）——指针链完整、入口未直列。按 S90「入口正文留指针」字面=弱指针，实际可达。**降级 P2**：建议入口 critical-rules.md 指针行补「五卷全文」一句（消除歧义）。

## D. 修复批风险分级（待用户复核确认执行顺序）

- 低风险（机械直修）：A5 计数措辞、C 指针补句
- 中风险（须回归）：A4 discipline-part10 切分（引用面 2 文件）
- 高风险（须全链回归）：A2 part05 切分（7+ 引用面+索引+版本号升级）、A3 templates 骨架瘦身（init 渲染契约+6 selftest）、A1 入口瘦身（渲染链+SPEC-INLINE+部署位形态）
- 用户已原话授权纠正（「对不合规的东西进行纠正」）；高/中风险修复批走 worktree+逐项回归
