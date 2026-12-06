# 1-reviewer-entry — task-planner SKILL.md 入口只读深审回执

- 审计对象：`/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md`
- 审计规范：S87（入口预算与渐进披露）、S93（加载分层）、S89（禁止项显式化）、S94（可理解性）、S88（内容纯净度）
- 审计性质：**只读**。未修改任何被审查文件；本文件为派发 prompt 指定的唯一写入点。
- 结论：**不通过（S87 G1 FAIL，超限 618B；伴随 S88 G1 噪音 907B、S94 D1 多发性裸名）**。修复优先级：S88 删注释（最小动作即可 PASS）→ S87 分层外迁 → S93 补触发谓词 → S94 补路径/锚 → S89 补三联。

## evidence 四元组

| 项 | 值 | 采集命令 |
|---|---|---|
| path | `/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md` | `stat -c '%n'` |
| size | `20618` 字节（137 行） | `stat -c %s` + `wc -c -l` |
| mtime | `2026-12-06 08:12:14.977093491 +0800` | `stat -c %y` |
| sha256 前 12 | `5321f3b003bf` | `sha256sum` → 全值 `5321f3b003bfdcc8c89e018aadd43cb92c18bc4f620f6c45f423b1b97250cc2a` |

采样时刻：2026-12-06 审计会话内；后续若文件变动，本回执证据失效须重采。

---

## 1. S87 瘦身映射（入口预算与渐进披露）

### 1.0 机械门核查

| 检查项 | 证据锚 | 判定 |
|---|---|---|
| `wc -c SKILL.md` ≤ 20000 | `20618`（超 618B） | **FAIL（G1）** |
| 入口含 20000 字节硬预算摘要 + Standard 87 路由行 | `grep -n '20000\|Standard 87\|standard-87-entry-budget'`：无匹配（L96 仅因任务名 `task-research-budget-gate-20261205` 误命中 `budget` 子串） | **FAIL**（若该条适用；若仅针对 skill-fix 自身入口则由 skill-fix owner 裁决，但缺行为事实成立） |
| frontmatter `references:` 含 `standard-87-entry-budget.md` | 全文无 `^references:` 键；路由走正文 `## References` 表（L125-137） | **FAIL / N/A（同上适用性存疑，登记存疑）** |
| `report.entry_budget.wiring_missing/wiring_orphan` 为空 | 本次只读未运行 `detect_drift.ts`；仓内既有 drift 报告非当前证据 | **N/A（未采证，禁宣称）** |
| P0 条款在入口有可执行摘要（非纯指针） | L11 全局 P0；L51 TOP0；L114-123 交付前 P0 步骤 | **PASS（但三联缺项见 S89）** |
| 外迁块入口均有自足简洁核心 | 当前入口无已外迁块（内容全内联） | **N/A** |
| 超限项已附瘦身映射并复测 | 本节已附映射；本次只读未复测 | **待复测（修复方执行）** |

### 1.1 逐块字节基线（按 `splitlines(keepends=True)` 累计偏移实测）

| 块 | 行号 | 实测字节 | 说明 |
|---|---|---|---|
| A frontmatter | 1-9 | 517 | 含 description 183B / allowed-tools 159B / L7 hooks 注释 99B |
| B P0 全局禁令锚 | 11 | 168 | 单行 P0 |
| C SPEC-INLINE 区块 | 13-47 | 5686（按含行尾边界为 5687） | 机器渲染，15 条 hard-tier 契约 |
| D 完成总结 S58 | 48 | 233 | 交付前格式门 |
| E TOP0 六原则 | 50-51 | 443 | 冲突仲裁 |
| F 方法论引导 | 53-58 | 957 | L58 Rule 132 落地闸 364B |
| G Goal 段 | 60 | 483 | 每轮锚定 + 权威冲突门 |
| H 定位 planctl.py | 62-66 | 2085 | L66 JSON+Python 默认 987B |
| I 工作流 | 68-74 | 2371 | L71 349B + L72 810B 为长表 |
| J 卫星路由表 | 76-92 | 2150 | 13 行；L81 单行 302B |
| K Critical Rules 指针 | 94-100 | 1671 | L96 单行 1067B（其中注释 712B） |
| L Scope/Goal/Completion Gate | 102-103 | 258 | 门控摘要 |
| M I/O 契约与协同路由 | 105-106 | 236 | L106 含裸名 `reference.md` |
| N 结构化状态操作 SOP | 108-110 | 282 | — |
| O 修改后强制对齐 | 112 | 120 | 与 L118 语义重复 |
| P 交付前必要步骤 | 114-123 | 1510 | P0 Rule 120 + Rule 124 |
| Q References 表 | 125-137 | 1432 | L130 含日期注释 125B |
| 空行 | 15 行 | 15 | — |
| **合计** | 1-137 | **20618** | 与 `wc -c` 一致 |

### 1.2 切分映射表（必载禁外迁 vs 可延后+三要素指针）

判定口径：必载 = P0 硬约束 / 路由必需 / 全局锚点 / 首错测试（S93 J1-J4）；可延后须同时给「触发谓词 + 路径 + 简介 + 触发」（S93 D1-D4 + S90 三要素），且入口保留自足简洁核心（S87 修订 2026-12-06）。

| 块 | 行 | 字节 | 必载（依据）禁外迁 | 可延后（路径 / 简介 / 触发谓词） | 处置 | 可省字节 |
|---|---|---|---|---|---|---|
| A frontmatter | 1-9 | 517 | **必载**：description=触发面（S93 §1 B 类保护）；allowed-tools=权限边界；model=路由 | 无（L7 hooks 注释另见 S88 建议，属 INFO 非外迁） | 保留 | 0 |
| B P0 禁令锚 | 11 | 168 | **必载 J1/J3**：跨项目/虚构/Read+diff/逐项授权，全局生效 | 无 | 保留（补三联见 S89） | 0 |
| C1 SPEC-INLINE 契约表头+作用域+要求列 | 13-17,45-47 | 554 | **必载 J1/J4**：首错测试（写出即 attest 拒锁）；P0 与机器门同源 | 无 | 保留（**须改渲染链**，见 1.3） | 0 |
| C2 SPEC-INLINE 正例/反例明细列 | 18-44 | 5132（其中 good/bad 列 2294） | **必载核心要求列**（scope+requirement 2838B 留入口，自足） | 路径：`references/format-contracts-detail.md`（渲染产物落盘）或 `python3 scripts/spec-contract.py list --tier hard`；简介：15 条 hard 契约的正/反例与判例（如 SU1 拒锁）；触发：写计划时若某契约正反例不确定（S-unit 行首 / goal-id / 回执 8 字段 / evidence 头）→ Read 明细 | **须改渲染链**（禁手工编辑区段） | **2294** |
| D 完成总结 S58 | 48 | 233 | **必载 J2/J4**：交付前门控摘要，四字段格式禁模糊语 | 无 | 保留 | 0 |
| E TOP0 六原则 | 50-51 | 443 | **必载 J1/J3**：冲突仲裁唯一例外，全局声明 | 无 | 保留 | 0 |
| F1 三条方法论原则 | 54-56 | 405 | **必载 J3**：加载即生效的全局思维纪律 | 无 | 保留 | 0 |
| F2 反演/预演指针 | 57 | 124 | 静态指针本身无裁决 | 路径：`references/methodology.md` §加载面引导；简介：反演/预演失败、可证伪验证与判例；触发：需展开某方法时 | 保留原行（已是规范指针，仅补 `references/` 前缀见 S94） | 0 |
| F3 Rule 132 方案对比卡落地闸 | 58 | 364 | **必载 J1/J4**：修复方案动手前的门控，首错即拒 | 路径：`references/critical-rules-part05.md` Rule 132；简介：方案对比卡登记/门 `scripts/check-solution-card.sh`/守护 selftest；触发：修复方案动手前 | 入口压缩为「动手前登记方案对比卡（门=check-solution-card.sh，Rule 132）；细则见 references/critical-rules-part05.md（触发：修复方案动手前）」 | ~150 |
| G Goal 段 | 60 | 483 | **必载 J2/J3/J1**：每轮锚定 + active 权威冲突停止门（Rule 80.12） | 无 | 保留 | 0 |
| H1 核心定位+分流铁律 | 62-65 | 1125 | **必载 J1/J2/J3**：唯一写入口 planctl.py、四文件罗盘、分流铁律 | 无 | 保留 | 0 |
| H2 JSON+Python 执行默认细节 | 66 | 987 | **必载自足核心**（约 120B：结构化数据→JSON+Python；Markdown 仅叙事；禁 `python3 -c`/heredoc 手拼 JSON） | 路径：`references/plan-workflow-details.md` §python-json-exec（L66/137 已指）；简介：argparse 子命令模板、原子写 tmp+fsync+os.replace、高频包选型/最小安装；触发：重复或结构化数据操作、批量文章 JSON、固定检查脚本、高频包选型时 | 入口留核心行，细节外迁（落点已存在） | ~800 |
| I1 主干工作流步骤名 | 68-70,73-74 | 1005 | **必载 J2**：主干流程表 + 隔离决策路由 | 无 | 保留 | 0 |
| I2 新指令收口/Phase 锚面长表 | 71-72 | 1159 | **必载动作序列名 + Rule 号**（约 300B 自足核心） | 路径：`references/plan-workflow-part02.md` §inbound-instruction-screen、`references/worktree-isolation.md`、`references/analysis-delegation.md`（均存在）；简介：7 步收口细则、各 Phase 锚面 Rule 全文；触发：收到新指令需收口 / 进入 Phase 锚面（委派·变更·上下文·质检·漂移·Code Review·收尾）时 | 入口压成步骤名+Rule号+触发，长表外迁 | ~800 |
| J 卫星路由表 | 76-92 | 2150 | **必载 J2**：13 卫星路由（未载则规则归属全失效）；保留卫星名+域+路径 | 路径：表内各 `../<satellite>/references/critical-rules-*.md`；简介：Rule 全文；触发：定位规则归属卫星时 | 仅压缩单元格内穷举 Rule 编号（L81 302B 最典型），保留关键 Rule 号 | ~200 |
| K1 Critical Rules 索引主句 | 96 主句 | 355 | **必载 J2**：Rules 1-133 索引与「非核心域勿展开」 | 无 | 保留主句 | 0 |
| K2 纪元对齐注释 | 95,96 注释 | 782（70+712） | 无（纯变更痕迹，S88 N1/N2/N3/N4） | 若用户要求保留变更记录 → 迁 `CHANGELOG.md`（模板：版本/日期/变更摘要/影响面），正文不得留日期 | **删除**（或迁 CHANGELOG） | **782** |
| K3 核心 Rule 摘要 | 97-100 | 493 | **必载 J2**：核心 4 条摘要 | 无 | 保留（L100「禁回潮禁镜像」与 L64 重复，见 S88 N6 INFO） | 0 |
| L 门控摘要 | 102-103 | 258 | **必载 J2** | 无 | 保留 | 0 |
| M I/O 契约 | 105-106 | 236 | **必载 J2** | `reference.md` 仅补路径（S94），不外迁 | 保留 | 0 |
| N 结构化状态 SOP | 108-110 | 282 | **必载 J1/J2**：机器门 → PLANCTL CHECK | 无 | 保留（补 PLANCTL CHECK 锚见 S94） | 0 |
| O 强制对齐句 | 112 | 120 | 与 L118 完全同义（N6） | 路径：L118 已在同文件 | **删除 L112**，保留 L118 | **120** |
| P 交付前必要步骤 | 114-123 | 1510 | **必载 J1/J2**：P0 Rule 120 六步 + Rule 124 精简门 | 无（细则已外迁 `references/skill-step-baseline.md`） | 保留（补三联/补路径见 S89/S94） | 0 |
| Q1 References 表主体 | 125-129,131-137 | 1307 | **必载 J2**：目录/路由层 | 行内括号说明可小幅压缩，但整表不宜外迁（S93 J2） | 保留；补 `references/` 前缀（S94） | 0 |
| Q2 演进段注释 | 130 | 125 | 无（变更痕迹 S88 N1/N2） | 同 K2 → CHANGELOG.md | **删除** | **125** |

### 1.3 SPEC-INLINE 瘦身必须走渲染链（标注：**须改渲染链**，禁直接编辑）

证据：`SKILL.md` L13/L47 锚 `<!-- SPEC-INLINE:BEGIN v=3 sha=8d88ec generated=spec-contract.py -->` / `<!-- SPEC-INLINE:END -->`；L46 原文明写「本区块由其渲染（sync 写入），禁手工编辑本区段」；`scripts/spec-contract.py`：
- L70 `render_block(data, tier="hard")`，L75 `if tier != "all" and c["tier"] != tier: continue`；L77-78 每行拼 `scope/requirement/good/bad[:4]` 四列；
- L92-110 `sync(root, tier)` 把同一区块写入 **两处**：`SKILL.md` 与 `lib/install-stub.sh` 的 `SPEC_BLOCK`（L112-134，三处 heredoc 拼装 `${SPEC_BLOCK}`）；
- L87-88 sha 锚 = 区段正文 sha256 前 6 位；L180 `check` 比对 embed 与 render 一致性。
- 权威源 `spec/format-contracts.json`（19520B）：19 条契约，hard=15 / advisory=4；hard 15 条渲染 5132B，其中 good/bad 列 2294B。

**可执行修法（渲染链参数面，勿碰 SKILL.md 区段）**：
1. 在 `spec-contract.py` 增加**渲染专用**列裁剪参数（如 `--inline-cols scope,requirement` 或 `--compact`），只影响 `render_block()` 拼行，**不改 `check` 的强制语义**（避免把 hard 契约降为 advisory 而削弱门）；
2. 同步扩展 `sync()`，保证 SKILL.md 与 `lib/install-stub.sh` 的 `SPEC_BLOCK` 两处一致；重新计算 sha 锚并跑 `python3 scripts/spec-contract.py check`；
3. 明细落点：`render_block()` 把 good/bad 列写成 `references/format-contracts-detail.md`（新增，经 sync 生成），或在区块脚注保留 `python3 scripts/spec-contract.py list --tier hard` 触发行；
4. 改后 `sync` → `wc -c` 复测 → `verify.sh` 对账（部署位薄壳亦有该区块）。
5. **禁**方案：直接把某条 hard 契约的 `tier` 改成 advisory 来缩表——这会改变 `check` 的拒锁口径（语义变更，须用户授权），不是纯瘦身。

### 1.4 可瘦身字节估算与三场景预测体积

| 场景 | 动作集 | 可省字节 | 瘦身后体积 | S87 判定 |
|---|---|---|---|---|
| 最小 | 仅 K2(782) + Q2(125) 删日期注释 | **907** | **19711** | **PASS（余量 289B）** |
| 中（不动渲染链） | 最小 + F3(150) + H2(800) + I2(800) + J(200) + O(120) | **2977** | **17641** | PASS（余量 2359B） |
| 全（含渲染链） | 中 + C2 压缩渲染(2294) | **5271** | **15347** | PASS（余量 4653B） |

注：以上为基于实测行字节的估算，实际以修复后二次 `wc -c` 为准；S87 §3 要求外迁块入口保留自足简洁核心，本表「处置」列已逐一给出保留核心文案，禁止退化为纯指针/纯路由行。

---

## 2. S93 加载分层判定表

| 内容块 | 判级 | 判据编号 | 处置 | 存疑 |
|---|---|---|---|---|
| A frontmatter（description/allowed-tools/model） | 必载 | J2（S93 §1 B 类保护：仅核对必载，不参与外迁） | 保留 | — |
| B P0 全局禁令锚（L11） | 必载 | J1/J3 | 保留 | — |
| C1 SPEC 契约作用域/要求列 | 必载 | J1/J4（首错测试） | 保留，须改渲染链 | — |
| C2 SPEC 正反例明细列 | 可延后 | D1（写计划遇正反例不确定→Read 明细）/D2（示例判例，非裁决）/D3（路径+简介+触发齐）/D4（入口留 scope+requirement 自足核心，2838B） | 外迁，走渲染链 | — |
| D 完成总结 S58（L48） | 必载 | J2/J4 | 保留 | — |
| E TOP0 六原则（L50-51） | 必载 | J1/J3 | 保留 | — |
| F1 三条方法论原则（L54-56） | 必载 | J3 | 保留 | — |
| F2 反演/预演指针（L57） | 可延后（已是指针） | D1/D3；D4=方法名即核心 | 原位保留，补 `references/` 路径 | — |
| F3 Rule 132 落地闸（L58） | 必载（门控） | J1/J4 | 压缩表述留核，细节外迁 | 存疑：整块外迁会丢「动手前」首错门，默认必载 |
| G Goal 段（L60） | 必载 | J1/J2/J3 | 保留 | — |
| H1 定位+分流铁律（L62-65） | 必载 | J1/J2/J3 | 保留 | — |
| H2 JSON+Python 默认（L66） | 必载核心 + 可延后细节 | J1（禁 `python3 -c`）+ D1/D4（argparse/原子写/高频包细节外迁，入口留核心行） | 核心保留，细节外迁 | — |
| I1 主干工作流步骤名（L68-70,73-74） | 必载 | J2 | 保留 | — |
| I2 新指令收口/Phase 锚面长表（L71-72） | 可延后细节 | D1/D2/D3/D4（入口留步骤名+Rule号，详见上表） | 外迁长表 | — |
| J 卫星路由表（L76-92） | 必载 | J2（路由必需） | 保留，仅压缩 Rule 编号枚举 | — |
| K1 Critical Rules 索引主句（L96 主句） | 必载 | J2 | 保留 | — |
| K2 纪元对齐注释（L95/L96 注释） | 可延后→应删 | D2（纯变更痕迹非规则）；S88 G1 | 删除/迁 CHANGELOG | — |
| K3 核心 Rule 摘要（L97-100） | 必载 | J2 | 保留 | — |
| L/M/N 门控/I/O/SOP（L102-110） | 必载 | J1/J2 | 保留 | — |
| O 强制对齐句（L112） | 可延后→应删 | D2（与 L118 同义重复，S88 N6） | 删除 | — |
| P 交付前必要步骤（L114-123） | 必载 | J1/J2 | 保留 | — |
| Q1 References 表（L125-129,131-137） | 必载（目录/路由层） | J2 | 保留，补路径前缀 | 存疑：S87 §3 三层模型把目录层置 `references/standards-catalog.md`；但 S93 J2 路由表属必载，默认留入口，登记存疑 |
| Q2 演进段注释（L130） | 可延后→应删 | D2 + S88 G1 | 删除/迁 CHANGELOG | — |

统计：必载块 15 / 可延后块 5 / 存疑块 2。必载块均未外迁；可延后块 D1 触发谓词逐块列于 1.2 表；D4 自足核心逐块保留。**G34 判定：分层表已产出，必载未外迁； BUT 可延后块 C2 的落点文件尚未生成、触发谓词尚未写入 SKILL.md 正文 → 外迁动作未完成（须修复方补写）**。

---

## 3. S89 禁止项成对（三联：禁什么 / 为何错 / 正确替代）

### 3.1 合规面（已符合或近合规）

| 位置 | 禁止项 | 为何错 | 正确替代 | 判定 |
|---|---|---|---|---|
| L18-44 SPEC 反例列 | 每格反例（SU1/GU1/空列等） | 表头「写出即 attest 拒锁返工」 | 每格正例 | G3（三联齐，入口最完整禁令集） |
| L63 | 四视图禁手工 Edit/Write | render 覆盖 | 经 `planctl.py <subcommand>` + render | G3 |
| L66 | 禁 `python3 -c`/heredoc 手拼 JSON | 不可校验/不可 diff/非原子（同句含「固定字段、可校验、可 diff」「原子写」） | JSON 承载 + Python 脚本 + 原子写 | G2→近合规 |

### 3.2 缺三联高危面清单（按风险降序）

| # | 位置 | 操作/决策面 | 已有禁止项（原文摘录） | 缺项 | 判定 | 三联补全建议（可粘贴） |
|---|---|---|---|---|---|---|
| 1 | L11 | **P0 安全边界** | 「禁止跨项目污染 · 禁止虚构 · 修改前必须 Read 并展示 diff · 技能文件修改需逐项授权。发现缺失=STOP 报告，禁止补全。」 | 缺「为何错」列；禁止项与正替混排未成对 | G2 / **P1**（P0 级边界） | 补三联：禁跨项目写入→为何错=污染他项目且违 R5/§五→正替=只动当前项目，跨项目先授权；禁虚构→为何错=无证据违 R1→正替=Read/实跑取证；禁补全缺失→为何错=掩盖真实缺口→正替=STOP 报告 |
| 2 | L58,L71 | **授权门** | 「逐字引文+--confirm-user，缺引文不收」 | 缺「为何错」 | G2 / P2 | 禁无引文收录→为何错=伪造用户授权、污染 authority 真源→正替=逐字引文 + `--confirm-user`，缺引文拒写 |
| 3 | L119 | **验证门** | 「VC 逐条复验，失败即修禁 skip」 | 缺「为何错」 | G2 / P2 | 禁 skip→为何错=未验证即声称完成，违 Rule 51→正替=失败即修并重跑 `check-complete.sh` 至 rc=0 |
| 4 | L60 | **状态锚定** | 「锚不明先读 plan-state.json，禁凭摘要继续」 | 缺「为何错」 | G2 / P2 | 禁凭摘要继续→为何错=摘要非权威源，导致目标漂移→正替=Read `plan-state.json` 后复述 Goal/Requirements 首条原话 |
| 5 | L117,L123 | **收尾留痕** | 「登记 SKIP:<理由>，禁口头跳过」 | 缺「为何错」 | G2 / P2 | 禁口头跳过→为何错=无留痕，门无法判定是否遗漏→正替=progress 写 `SKIP:<理由>` 证据行 |
| 6 | L64,L100 | **决策面（回潮/镜像）** | 「Rule 82 禁回潮禁镜像」 | 缺「为何错」「正确替代」（入口仅 Rule 号） | G2 / P2 | 禁回潮禁镜像→为何错=旧口径复辟形成双源、执行口径分裂→正替=现行规则单文本 + 卫星域归口 |
| 7 | L54-56 | **方法论决策** | 「禁到处撒网改」「禁取舍式删除」 | 缺「为何错」（正替隐含于同句「只认一个主断点」「先找分离原理」） | G2 / P2 | 补：禁撒网→为何错=根因未定位、改动面失控→正替=连问 5 Whys 到不可再分，只改主断点 |
| 8 | L65 | **数据流边界** | 「结论禁只留会话记忆（Rule 19.1）」 | 缺「为何错」（正替隐含落盘） | G2 / P2 | 禁结论只留会话→为何错=跨会话丢失、不可追溯→正替=落盘 findings/progress |
| 9 | L48 | **交付总结** | 「禁用『应该没问题/已成功』等模糊语」 | 缺「为何错」 | G2 / P2 | 禁模糊语→为何错=无据声称完成（违 R1）→正替=四字段逐字 + 可执行验证证据 |
| 10 | L96 | **Scope 纪律** | 「非核心域勿展开（Rule 82）」 | 缺「为何错」「正确替代」 | G2 / P2 | 禁展开非核心域→为何错=上下文膨胀挤占核心门→正替=按卫星路由表 Read 对应域全文 |

**S89 总判定**：非豁免（文件含大量操作/决策指令，E1 不适用）；无 G1（禁止项非零）；**G2（P2 整改，其中 #1 因处 P0 边界上调 P1）**。审计表已产出，G30 满足；10 处缺列已给可粘贴三联。

---

## 4. S94 可理解性（D1 裸名 / D2 无锚）

### 4.1 D1 文件引用可解析（首现裸名清单）

| # | 位置 | 维度 | 证据锚（原文摘录） | 实际落点（已 grep 证实） | 误读风险 | 判定 | 整改（可粘贴改写） |
|---|---|---|---|---|---|---|---|
| 1 | L117 | D1 | 「方案切换残留扫描（`check-sync-cleanup.sh`）+ 垃圾盘点（`sweep-garbage.sh`，dry-run 默认）」 | `skills/sync-cleanup/scripts/{check-sync-cleanup.sh,sweep-garbage.sh}`（**跨技能**） | **高**（读者先搜本技能 `scripts/` 必扑空） | G2→近 G1 | 改 `` `../sync-cleanup/scripts/check-sync-cleanup.sh` ``、`` `../sync-cleanup/scripts/sweep-garbage.sh` `` |
| 2 | L106 | D1 | 「`chain_mode` 默认 `single`（`reference.md` §Chain Handoff Contract）」 | `skills/task-planner/reference.md`（**技能根，不在 references/**） | 中 | G2 | 改 `` `reference.md`（技能根）§Chain Handoff Contract `` |
| 3 | L57 | D1 | 「→ `methodology.md` §加载面引导」 | `skills/task-planner/references/methodology.md`（L70/L133 后文才给路径） | 低-中 | G2 | 改 `` `references/methodology.md` §加载面引导 `` |
| 4 | L58 | D1 | 「条款=`critical-rules-part05.md` Rule 132」 | `skills/task-planner/references/critical-rules-part05.md` | 低-中 | G2 | 改 `` `references/critical-rules-part05.md` Rule 132 `` |
| 5 | L74 | D1 | 「（`check-worktree-gate.sh`）… 用户终端 `allow-direct.sh` 令牌；终验 `check-complete.sh`」 | `skills/task-planner/scripts/` 下三脚本均存在 | 中 | G2 | 三处均补 `scripts/` 前缀（L119 已有 `scripts/check-complete.sh` 正例） |
| 6 | L132 | D1 | 「`completion-gate.md`、`goal-gate.md`、`todo-sync.md`、`worktree-isolation.md`、`spec-mode.md`」 | 均在 `skills/task-planner/references/` | 低 | G2 | 首项补 `references/`，同行后续裸名按 S94 §2 沿用豁免 |
| 7 | L133 | D1 | 「`methodology.md`、`review-prohibitions.md`、`review-report-template.md`、`skill-step-baseline.md`」 | 均在 `references/` | 低 | G2 | 首项补 `references/` |
| 8 | L134 | D1 | 「`longform-continuity-methodology.md`」 | `references/longform-continuity-methodology.md` | 低 | G2 | 补 `references/` |

合规/豁免：L135 `references/critical-rules-part01.md`…`part05` 与 L136 `plan-workflow-part01.md`…`part04` 属「同段近距沿用裸名」豁免（S94 §2）；L63 `plan-state.json`、L65 `user-session-log.md`/`findings.md` 为上下文锁定的运行时产物名；L43 `# 2026-12-05T10:00:00Z` 为机器渲染正例（S88 E 豁免）；均无 D1 命中。

### 4.2 D2 难懂词首现无锚清单

| # | 位置 | 术语 | 首现原文 | 定义核查 | 风险 | 判定 | 整改（可粘贴） |
|---|---|---|---|---|---|---|---|
| 1 | L112,L118 | **关联面四族** | 「核对关联面四族+部署位+引用面」 | `grep -rn '关联面四族' skills/task-planner` 仅见复用（L112/L118 + 10 个 review-library SKILL.md），**无一处定义** | 高（交付前必做项，执行者不知核对哪四面） | **G2→近 G1** | 首现加定义：「关联面四族（定义：`<四族具体名>`，Rule 103.6 同步核对清单）」；定义缺失须由规则 owner 补齐 |
| 2 | L62-63 | **四文件罗盘** | 「## 定位：planctl.py 驱动的四文件罗盘」「本技能 = 四文件罗盘的唯一管理域」 | 同段只说「四文件 = 主代理↔子代理唯一协议介质」，未枚举四个文件 | 中 | G2 | 加「（定义：`task_plan.md`/`verification.md`/`findings.md`/`progress.md` 四视图）」 |
| 3 | L109 | **PLANCTL CHECK** | 「机器门 … → `PLANCTL CHECK`（权威源与派生关系见 §定位）」 | 入口无定义；`check vc-nonvacuous\|rvc\|audit\|evidence` 为其子项 | 中 | G2 | 加「（定义：`planctl.py check` 系列机器门总称，含 vc-nonvacuous/rvc/audit/evidence）」 |
| 4 | L71 | **D/A/B/C/E 判定** | 「②D/A/B/C/E 判定 ③指令理解迭代（28.2.2）」 | 定义在 `references/plan-workflow-part02.md` §inbound-instruction-screen，入口首现无锚 | 中 | G2 | 加「（定义：按指令影响范围分档，见 `references/plan-workflow-details.md` §inbound-instruction-screen；触发：收到新指令判定归类时）」 |
| 5 | L70,L73 | **T1-T5** / **Poka-Yoke §R1/R2** | 「思维方法论解构（T1-T5；Poka-Yoke §R1/R2；`references/methodology.md`）」 | T 编号非 S88 §3 保留的 G/S/W 语义锚；定义在 `references/methodology.md` | 低-中 | G2 | 加「（定义：见 `references/methodology.md` §methodology-t1-t5）」 |
| 6 | L60 | **V-N** | 「产出结构化 `task_plan.md`（含 Phases/VC/V-N）」 | 定义在 `templates/task_plan.md:395`「V-N: VC-x, VC-y（本 Phase 验收映射的 VC 编号）」，入口首现无锚 | 低 | G2 | 加「（定义：每 Phase 的 VC 验收映射项，见 `templates/task_plan.md`）」 |
| 7 | L115-121 | **[M]** 标记 | 「1. [M] 读输入实物：…」 | 6 处使用，入口及 `references/skill-step-baseline.md` 均无定义 | 低 | G2 | 首次加「[M]=Mandatory 必做项，不可 SKIP（除明文 SKIP 分支）」 |
| 8 | L95-96 | **纪元 / 纪元锚** | 「纪元锚 1-133 宽容；Rule 133 落地后纪元字面同步」 | 仅在噪音注释内，无定义 | 低 | G2 | 随 S88 删除注释即消解；若保留须加定义或迁 CHANGELOG |

合规/豁免：S-unit（L18 定义「S 后紧跟纯数字」）、goal-id（L23 `^G([0-9]+)$`）、8 字段回执（L25-32 逐字列出）、G/S/W 编号体系（S88 §3 语义锚）、`chain_mode`（L106 给出取值 `single`）均已首现带锚，不命中 D2。

**S94 总判定**：D1 八处 + D2 八处，均已出审计表（G35 满足）；G1=0（无同名歧义裸名、门控语义位难懂词有 Rule 锚，但 #1「关联面四族」接近 G1）；整体 **G2/P2 整改**，其中 D1#1 与 D2#1 因处交付前必做面上调 **P1**。

---

## 5. S88 内容纯净度（N1-N6）

| # | 位置 | 类别 | 证据锚（原文摘录） | 字节 | 判定 | 豁免 | 整改要求 |
|---|---|---|---|---|---|---|---|
| 1 | L95 | N1/N3 | `<!-- 纪元锚 1-133 宽容；Rule 133 落地后纪元字面同步 -->` | 70 | G1 | 无 | 删整行；变更信息归 git commit / CHANGELOG |
| 2 | L96（注释1） | N1+N2+N3 | `<!-- 2026-12-06 task-solution-card-gate-20261206 对齐实态：纪元 131→132→133（Rule 132 落地…），卫星 101 不变 -->` | 220 | G1 | 无 | 删；主句已含「核心 32 条/其余 101 条」，无语义损失 |
| 3 | L96（注释2） | N1+N2+N3+N4 | `<!-- 历史：2026-12-05 task-research-budget-gate-20261205 … 原编号 130 并行冲突消解让位并重编号 130→131 … -->` | 364 | G1 | 无 | 删；「原编号/重编号」旧口径与新口径并存=N4 |
| 4 | L96（注释3） | N1+N2+N3 | `<!-- 历史：2026-12-05 task-gitbaseline-ledger-20261205 纪元 128→129（Rule 129 落地）… -->` | 128 | G1 | 无 | 删 |
| 5 | L130 | N1+N2+N3 | `<!-- 2026-12-05 task-research-first-20261205 演进段：纪元 129→130（Rule 130 调研先行与来源等价落地） -->` | 125 | G1 | 无 | 删；同表行 L129 已给现行口径 |
| 6 | L64 vs L100 | N6 | 「Rule 82 禁回潮禁镜像」在两处出现 | ~20 | G2 | 无 | 保留 L100（Rule 摘要内），L64 改为「非核心域归卫星（Rule 82）」 |
| 7 | L112 vs L118 | N6 | 「核对关联面四族+部署位+引用面，终验强制对齐留痕（对齐核查）」与 L118 同义 | 120 | G1（重复占预算） | 无 | 删 L112，保留 L118（含 Rule 103.6/114 锚） |
| 8 | L7 frontmatter | N3（弱） | `# hooks: TOOL-ADAPTED — per-tool stubs register hooks; see ~/.zcode/skills/task-planner/SKILL.md` | 99 | G2 | 建议 E1（解释 hooks 不在源码的原因，删后编辑者可能误加 hooks） | 建议保留；如判噪音则迁 `CONTRIBUTING_zh.md`，正文删该注释 |
| 9 | L43 | — | `# 2026-12-05T10:00:00Z`（SPEC 正例中的 ISO8601 时间戳） | 23 | G3 | **E1/E2**（机器渲染正例，`spec-contract.py` 生成，禁手工编辑） | 不动；随渲染链参数面处理 |

**N5 死引用核查**：入口提及的 `references/*.md`（19 个）与 `scripts/*.py` 均实测存在；`check-sync-cleanup.sh`/`sweep-garbage.sh` 位于 `../sync-cleanup/scripts/`（存在，但裸名写法见 S94 D1#1）；`reference.md` 位于技能根（存在，见 S94 D1#2）；**无 N5 死引用**。

**S88 总判定**：N1/N2/N3/N4 命中 5 处共 **907B**（#1-5）、N6 命中 2 处（#6-#7，其中 #7 120B）；G1 成立。审计表已产出（G29 满足）。若用户要求保留变更记录 → 按 S88 §9 迁 `CHANGELOG.md`（模板仅 版本/日期/变更摘要/影响面），正文零日期痕迹；行为性 Why（现行规则主句 L96 前半）留正文。

---

## 6. 分级意见清单（[标准号|级别] 位置 | 现象 | 违反细则 | 建议修法）

- `[S87|P0] L1-137（全文，20618B） | 超 20000B 硬门 618B | S87 §2 G1（字节硬门不可由软上限抵扣） | 按 §1.2 映射先删 S88 注释 907B 即 PASS；再按中/全场景外迁细节，二次 wc -c 复测`
- `[S87|P0] 全文 | 缺 20000 字节预算摘要行 + Standard 87 路由行；frontmatter 无 references: 键 | S87 §4 审计表第 2/3 行、§3「P0 不只留指针」 | 由 skill-fix owner 裁决适用性；若适用，瘦身后在入口补一行预算摘要 + 一行 S87 路由 + frontmatter references: 声明`
- `[S87|P1] L13-47 SPEC-INLINE | 5686B 占入口 27.6%，正反例列 2294B 可裁，但区块为 `spec-contract.py sync` 渲染产物（L46 明写禁手工编辑），手工改会被下次 sync 覆盖 | S87 §3「外迁块入口保留自足简洁核心」+ 区块自述禁编辑 | **须改渲染链**：在 `spec-contract.py render_block()` 增 `--compact/--inline-cols` 参数、`sync()` 同步 SKILL.md 与 `lib/install-stub.sh` 两处、重算 sha 锚并跑 `spec-contract.py check`；禁改契约 tier 削弱门`
- `[S93|P1] L71-72, L66 | 长表/细节滞留入口（1159B + 987B），可延后块无「若 X→Read Y」谓词写入正文 | S93 §2 D1/D4、§4 G34（外迁块无触发谓词不算完成） | 按 §2 表逐块补触发谓词到入口，再外迁细节；外迁后保留自足核心行`
- `[S88|P1] L95,L96(×3),L130 | 5 处日期/任务名变更痕迹共 907B，N1+N2+N3+N4 | S88 §1 纪律一、§2 噪音分类、§9 正文零日期痕迹 | 删除 5 处注释（最小动作即令入口 PASS）；如需留变更记录迁 `CHANGELOG.md`（版本/日期/变更摘要/影响面）`
- `[S88|P2] L112 | 与 L118 同义的对齐叙述 120B | S88 N6 空转叙述 | 删 L112`
- `[S94|P1] L117 | `check-sync-cleanup.sh`/`sweep-garbage.sh` 裸名且跨技能（实际在 ../sync-cleanup/scripts/） | S94 §2 D1（同名/跨目录裸名高误读风险） | 补 `../sync-cleanup/scripts/` 前缀`
- `[S94|P2] L57,L58,L74,L106,L132,L133,L134 | 7 处文件首现裸名 | S94 §2 D1 | 逐处补 `references/`/`scripts/`/技能根限定，见 §4.1 表`
- `[S94|P1] L112,L118 | 「关联面四族」全仓无定义 | S94 §3 D2（门控语义位难懂词无锚） | 首现补四族枚举定义（定义由规则 owner 确认）`
- `[S94|P2] L62-63,L109,L71,L70,L60,L115 | 6 处术语首现无锚（四文件罗盘/PLANCTL CHECK/D-A-B-C-E/T1-T5/V-N/[M]） | S94 §3 D2 | 逐处补一句定义或指向已定义锚，见 §4.2 表`
- `[S89|P1] L11 | P0 安全边界禁令未写成三联（缺「为何错」） | S89 §2 三联格式、§3 就近成对 | 补 3 条三联（跨项目/虚构/禁补全），见 §3.2 #1`
- `[S89|P2] L48,L58,L60,L64,L65,L71,L96,L100,L117,L119,L123 | 10 处操作/决策面缺「为何错/正确替代」 | S89 §2 三联（缺任一列不算禁令）、§3 高危面覆盖 | 按 §3.2 表逐处补可粘贴三联；SPEC 反例列与 L63 已合规不动`

### 总评（≤3 行）

入口 S87 硬门 FAIL（20618/20000），主因是 907B 变更痕迹注释 + 5686B 机器渲染契约区块 + 多处长表滞留；最小修复（删 S88 注释）即 PASS，但 S87「自足简洁核心」精神要求进一步按 S93 分层外迁细节并补触发谓词。S94 裸名/无锚与 S89 三联缺口为并行 P1/P2 整改项；SPEC-INLINE 瘦身**必须走渲染链参数面**（`spec-contract.py` + `spec/format-contracts.json` + `lib/install-stub.sh` 两处同步 + sha 锚重算 + check），严禁直接编辑区段。

---

## 7. 回执字段（派发 prompt §7 八字段）

| 字段 | 值 |
|---|---|
| status | `done`（只读审计完成，未修改被审查对象） |
| acceptance | `1/1 FAIL 判定成立`：S87 G1 FAIL（20618>20000，超 618B）；五维审计表全部产出 |
| files | `read_only`: `/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md`；`written_checkpoint`: `/mnt/data/dev/task-planner-skill/plans/task-skillfix-audit-20261206/subagent-state/1-reviewer-entry.md` |
| evidence | `stat`: size=20618, mtime=2026-12-06 08:12:14.977093491 +0800；`sha256`: 5321f3b003bfdcc8c89e018aadd43cb92c18bc4f620f6c45f423b1b97250cc2a（前12=5321f3b003bf）；`wc`: 137 行；辅助取证=逐行字节偏移表、grep 命中行号、references/scripts 存在性实测、`spec-contract.py` L70-134 渲染链源码、`spec/format-contracts.json` tier 统计（hard=15/advisory=4） |
| checkpoint | `/mnt/data/dev/task-planner-skill/plans/task-skillfix-audit-20261206/subagent-state/1-reviewer-entry.md` |
| findings_written | 11 条分级意见（P0×2 / P1×5 / P2×4），全部含 file:line 锚与原文摘录；五张必产审计表（S87 映射/S93 分层/S89 三联/S94 D1D2/S88 N1-N6）齐全 |
| blockers | `none`（审计通道无阻塞；`detect_drift` 当前报告未运行，按 N/A 登记，不作可用性声称） |
| confidence | `HIGH`（结论行与字节数基于 stat/wc/sha256 实测；映射估算基于逐行字节偏移与 JSON tier 统计；存疑项已显式登记：S87 §4 第2/3条适用性、S93 Q1 目录层归位、L7 hooks 注释是否判 N3） |
