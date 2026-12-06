# Critic Report — CR R2 复验（task-solution-card-gate-20261206 / Rule 132 最小改动面方案优选门）

审查日期：2026-12-06　|　审查方式：只读 + 独立 /tmp 夹具探针（p1–p18）+ 实跑 selftest + 端到端接线实测，未修改任何交付产物
审查维度：逻辑正确性 / 绕过面 / 错误处理与降级 / 完备性 / 一致性互认 / 可测试性 / 文档一致性
规模：13 项（C 0 / I 2 / W 7 / Q 2 / NIT 2）；R1 的 2 项 CRITICAL 已复核关闭

审查对象实位：
- 门 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-solution-card.sh`（v2，328 行）
- 守护 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-solution-card.sh`（T1–T15）
- 接线 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/lib/cc-main-gates.sh:73-94`
- 条款 `/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules-part05.md:261-269`
- 入口 `/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md:58`
- R1 对照 `/mnt/data/dev/task-planner-skill/plans/task-solution-card-gate-20261206/subagent-state/cr-critic-report.md`

---

## 一、R1 项逐项复验

### ✅ R1-C-1（门不校验 verdict 选优）— 已修复
- 证据①：`/tmp/sc-r2-probe/p1`（候选1 约束层 2 行·消除 vs 候选2 产物层 316 行·压制，verdict 选候选2 无锚）→ `rc=1`，`reasons=cross-layer-missing-uslog-anchor,verdict-not-minimal(expected=候选1)`。
- 证据②：同夹具加 `uslog:#8`（p2）→ `rc=0`，`RESULT PASS`。
- 佐证：T14（rc=1 verdict-not-minimal）、T15（rc=0 带锚）实跑 PASS。
- 实现面：`check-solution-card.sh:218-246` 计算最小候选（消除优先、同分取先出现），`check-solution-card.sh:279-311` 校验 verdict 点名；诚实度量下判例形态（v5 全稿回炉）不再原样过门。**结论：关闭。**

### ✅ R1-C-2（触发事件无生产者，门默认空转）— 条款级已落地（含残留，见 Q-1）
- 条款文本在位：`critical-rules-part05.md:263`「**生产者绑定**：Rule 51.7 纠正 R 行登记的同一轮次内必须同步登记 `[correct:<id>]`/`[solution-card:<id>]` findings 条目——纠正事件与卡片同源同批，禁只回锚 R 行不落卡（防门空转；CR R1 C-2）」。
- 入口指令在位：`SKILL.md:58`「修复方案动手前必须先登记方案对比卡（findings 登记 [correct:<id>] + [solution-card:<id>] 配对…）」。
- 门对零纠正计划行为如实：T8 实跑 `zero-correction PASS events=0` `rc=0`，属预期（无纠正事件无需卡）。
- 残留：无机器生产者（见 Q-1），但按本次验收口径「条款已绑定生产者」判定为**关闭（文本级）**。

### ✅ R1-b1（黑名单变体绕过）— 已修复，但无回归负例
- p3 `改动面=小(仅1行)` → `rc=1`，`blacklist-metric:小(仅1行)`；p4 `改动面=较小改动` → `rc=1`。
- 实现：`check-solution-card.sh:162` `*小*|*简单*|*轻微*)` 子串匹配。
- 覆盖缺口：selftest T5 仅用整词 `改动面=小`（`selftest-solution-card.sh:120`），未回归子串变体（见 I-1）。

### ✅ R1-b2（层名自声明变体绕过）— 已修复
- p5 `候选1@约束层` / `候选2@实现层` 无锚 → `rc=1`，`cross-layer-missing-uslog-anchor`；T12 正负双跑 PASS。
- 实现：`check-solution-card.sh:182-189` 族关键词包含匹配（`约束|真源` / `产物|实现`）。

### 🟡 R1-b4（卡块吞并）— 部分修复（缺字段变体已封，全字段变体仍计数）
- 已封：T13 / p7 的后续伪候选缺 `改动面=/根因=/终态=` → 被 F1 过滤，`candidate-count=1` → `rc=1`。
- 未封：`/tmp/sc-r2-probe/p7b`（真实单候选 + verdict 之后的一段正文里出现**全字段**伪候选）→ `rc=0`，`candidates=2 layers=产物/实现层,约束/真源层`。见 W-4。

### ✅ R1-b6（重复候选编号）— 已修复
- p6 两行均为 `候选1`（分别贴流程层/产物层）→ `rc=1`，`dup-candidate-number:1`；T11 PASS。
- 实现：`check-solution-card.sh:122,144-148` `seen_nums` 唯一性。

### ✅ R1-b7（判例形态穿门）— 已修复
- 同 C-1 p1：判例形态 `rc=1`；带用户裁决锚 `rc=0`。判例回归判别力由 0 提升为负/正双控。

### ✅ R1-rc2 口径（接线段 rc=2 fail-open）— 已修复并端到端实测
- 静态：`cc-main-gates.sh:89-93`「`elif [ "$scard_rc" -ne 0 ]` → `exit 1`（门执行环境错误 rc=%s…）」，仅「门脚本缺失」保留 fail-open 留痕（`:80-82`）。
- 动态：`/tmp/sc-r2-cc`（plan 全 complete、无 findings.md）实跑 `check-complete.sh` → `rc=1`，输出 `[SOLUTION-CARD] ERROR: findings.md not found` + `[plan] SOLUTION-CARD GATE FAILED (Rule 132: 门执行环境错误 rc=2…)`。
- 反向：`/tmp/sc-r2-cc2`（单候选卡）→ `rc=1`，`SOLUTION-CARD GATE FAILED`。rc=1/rc=2 均阻断，口径与 LEAN-REFINE/STATE-CONSISTENCY 对齐。

### ✅ R1-T11–T15 边界负例 — 真实覆盖，非假断言
- 逐条读断言：T11 `rc=1 && grep dup-candidate-number`；T12 双跑分别 `rc=1 && grep cross-layer-missing-uslog-anchor` / `rc=0 && grep 'RESULT PASS'`；T13 `rc=1 && (grep candidate-count || grep layer-count)`；T14 `rc=1 && grep verdict-not-minimal`；T15 `rc=0 && grep 'RESULT PASS'`。每条均引用真实 rc 与真实输出文件（`$out`/`$out2`），无恒真断言。
- 实跑：`selftest-solution-card.sh` 15/15 PASS，退出码 0。
- 缺口：b1 子串变体、接线去负控制未纳入（见 I-1）。

### 🟡 Q3（132.2/132.7 自声明 vs 族匹配）— 132.2 自洽，132.7 存在超出实现的表述
- 自洽面：`critical-rules-part05.md:264` 已显式写明「跨层判定按族关键词包含匹配（层名含「约束/真源」=约束族、含「产物/实现」=产物族，不依赖精确层名字面——自声明兼容）」，与 `check-solution-card.sh:182-189` 一致。
- 超出面：`critical-rules-part05.md:269`「层面分类与改动面度量按项目自声明（数据驱动）」——实现只识别两个固定族关键词；`流程/机制层 × 产物/实现层`（p15）与本计划自身 4 张自举卡实跑均 `cross_layer=0`，不触发 132.3 拍板门。见 W-6。
- 桥接句：132.1 仅对 Rule 51.7 写同批登记义务，Rule 31/98 只作触发源无绑定句；上游 51.7 正文未改（part02 无 `[correct:` 命中）。见 Q-1。

---

## 二、复验中新发现问题

### 🟡 IMPORTANT

**I-1 [IMPORTANT] `critical-rules-part05.md:268` — 132.6 两处声明强于实现（全字段齐备 / 全部探针负例）**
- 原文: "有效候选≥2（编号互异+全字段齐备）……selftest-solution-card.sh 正负控制守护（T1-T15 含判例回放与 CR R1 全部探针负例）"
- 原因: 门只校验 `改动面=/根因=/终态=` 三字段（`check-solution-card.sh:130-132`），不校验 `方案`/`授权`，而 132.2② 定义必填六字段（`:264`）；p12（缺 `授权=`）实跑 `rc=0`。T5 仅整词 `改动面=小`（`:120`），无 b1 子串回归；`selftest-gate-schedule.sh` 对 `solution-card` **零命中**（无接线负控制）。「全字段」「全部探针」均名不副实。
- 置信度: HIGH

**I-2 [IMPORTANT] `check-solution-card.sh:126-196` — 132.4（自我约束降级禁令）仍零机器面（R1-I2 残留）**
- 原文: 132.2② "`| 授权=<需用户|否>`"（`:264`）
- 原因: 全文不解析 `授权=` 值；「把最小改动面候选标 `授权=需用户` 后忽略」「两候选均大改动面」等 132.4 点名的形态仍可过门（p12 缺该字段即 PASS）。132.4 目前只有文本约束。
- 置信度: HIGH

### 🟢 WARNING

**W-1 [WARNING] `check-solution-card.sh:162` — F4 子串黑名单误伤合法度量**
- 原文: `*小*|*简单*|*轻微*)`
- 原因: 子串匹配把「缩小至1文件/2行」「1文件/2行（最小改动）」这类**带真实度量**的合法写法判 FAIL（p8 实跑 `rc=1`，`blacklist-metric:缩小至1文件/2行`）；规则只禁「类无度量词」，实现比规则更严。
- 置信度: HIGH

**W-2 [WARNING] `check-solution-card.sh:229-238` — 并列最小候选误判 verdict-not-minimal**
- 原文: `if [ -z "$best_elim_metric" ] || [ "$cm" -lt "$best_elim_metric" ]`
- 原因: 严格 `<` 使同分时永远取「先出现」候选；p17（两候选均消除、均 2 行，verdict 选候选2）→ `rc=1`，`expected=候选1`。132.2③ 只要求选「根因消除 × 改动面最小」，同分候选皆合法，属误伤。
- 置信度: HIGH

**W-3 [WARNING] `check-solution-card.sh:287-294` — verdict 中「排除性提及」非最小候选即被要求 uslog**
- 原文: `if printf '%s\n' "$verdict_line" | grep -qE "候选${cn}([^0-9]|$)"`
- 原因: p11「verdict: 选候选1（候选2 因用户禁止大改）」正确选中最小候选，却因文本提及候选2 被判 `verdict-not-minimal(non-minimal-mentioned-without-uslog)`。条款「点名非最小候选」可解释为「选」，实现按「提及」执行，误伤合理解释性 verdict。
- 置信度: MEDIUM（条款字面支持实现，但语义过宽）

**W-4 [WARNING] `check-solution-card.sh:90` — 卡块终止仍不认 verdict/空行/缩进，全字段伪候选可被吞并计数（R1-I5 残留变体）**
- 原文: `if (line ~ "^[[:space:]]*- \\[(correct|solution-card):" ) exit`
- 原因: 终止仅认下一条事件/卡片 bullet 或 1–3 级标题；p7b 在 verdict 后的正文追加全字段 `候选2@约束/真源层 ...` → `candidates=2 layers=2 cross_layer=1` → 加锚后 `rc=0`。建议终止条件增加「verdict 行之后」或「空行/缩进层级」。
- 置信度: HIGH

**W-5 [WARNING] `check-solution-card.sh:153-173` — 改动面完全自报，门无法校验真实改动量**
- 原文: `mnum="$(metric_number "$metric_val")"`
- 原因: p18 把「全稿回炉（实为 316 行）」申报为 `改动面=1文件/1行` + `uslog:#8` → `rc=0`。C-1 已从「诚实填卡即可穿门」提升为「需低报度量或伪造锚」，但静止卡片门无法识别低报；建议后续以 `git diff --stat` 对账（新增机制，不属本轮回归）。
- 置信度: HIGH

**W-6 [WARNING] `critical-rules-part05.md:269` + `check-solution-card.sh:182-189` — 「项目自声明/数据驱动」超过实现，跨层仅覆盖一对族**
- 原文: "层面分类与改动面度量按项目自声明（数据驱动），本条不绑定任何内容域"
- 原因: 族关键词固定为 `约束|真源` × `产物|实现` 两族；`流程/机制层 × 产物/实现层` 实跑 `cross_layer=0`（p15），本计划 4 张自举卡亦全 `cross_layer=0`（实跑 `RESULT PASS events=4 paired=4`），132.3「禁自主选层」在该组合静默失效。R1-Q1 未消解，现升级为条款-实现不一致证据。
- 置信度: HIGH

**W-7 [WARNING] `check-solution-card.sh:160-170` — 「改动面必须带度量」未落实：`-`/`0` 通过**
- 原文: `if [ -n "$metric_val" ]; then case "$metric_val" in`
- 原因: `改动面=-`（p9）`rc=0`；`改动面=0`（p16）`rc=0` 且被当作最小候选。132.2②「改动面必须带度量（文件数/行数/重写范围）」无对应判据，仅黑名单三词。
- 置信度: HIGH

### 🟢 QUESTION

**Q-1 [QUESTION] `critical-rules-part05.md:263` / `templates/findings.md:32` — 生产者桥接只覆盖 Rule 51.7，无机器生产者**
- 原文: "生产者绑定：Rule 51.7 纠正 R 行登记的同一轮次内必须同步登记 `[correct:<id>]`/`[solution-card:<id>]` findings 条目"
- 原因: Rule 31/98 仅作触发源列举，无同批登记义务；`templates/findings.md:32` 仍是 `| Issue | Resolution |` 表，无 `[correct:]` 骨架；上游 `critical-rules-part02.md`（51.7）无 `[correct:` 命中。合规性完全依赖 agent 读 132.1/SKILL.md:58 后自律。是否需 planctl 在纠正登记时落标记（R1 原建议）或补模板骨架，需裁决。
- 置信度: HIGH

**Q-2 [QUESTION] `check-solution-card.sh:85` — findings 表格形态卡片被整体跳过（R1-W1 残留，fail-loud）**
- 原文: `if (line ~ /^[[:space:]]*\|/) next`
- 原因: 事件收集用全文件 grep（表格行也命中），卡解析却跳过所有 `|` 行；若事件与卡都用表格形态登记 → `events>0 paired=0 FAIL`。方向 fail-loud 可接受，但本仓 findings 模板以表格为主（`templates/findings.md:26-34`），需在条款/示例写明「卡片必须 bullet 形态」或支持表格形态。
- 置信度: HIGH（现象确定）/ 意图未知

### 💬 NIT

**NIT-1 [NIT] `check-solution-card.sh:126-135` — 根因/终态枚举不校验**
- 原文: `printf '%s\n' "$cline" | grep -q '根因=' && has_root=1`
- 原因: `根因=瞎写`/`终态=随便`（p13b）随 verdict 命中 expected 即 `rc=0`；132.2② 枚举 `消除|压制`、`直达|偏离|持平` 未落实（当前靠「非消除即降级」间接受益）。
- 置信度: HIGH

**NIT-2 [NIT] `check-solution-card.sh:138-141` — 方案字段可空**
- 原文: `cnum="$(printf '%s\n' "$cline" | sed -nE 's/^[[:space:]]*- 候选([0-9]+)@.*/\1/p' | head -n 1)"`
- 原因: `候选1@约束/真源层 |  | 改动面=…`（p14）`rc=0`；132.2② 的 `<方案>` 无判据。
- 置信度: HIGH

---

## 三、负结果报告（检查了但未发现问题的面）

- **诚实度量下的判例形态**：p1 `rc=1`、p2 `rc=0`，C-1 回归判别力已建立；未发现「诚实填卡选大改动面仍 PASS」的路径。
- **重复编号 / 层名变体 / 缺字段吞并**：p5/p6/p7 全部 `rc=1`，原 R1 证据形态均封堵。
- **退出码契约（F5）**：T9 `rc=2`、T10 `rc=0`、p1 `rc=1`；门对零事件 `rc=0`。语义未变。
- **脚本规范**：`bash -n` 两脚本通过；全文无 python/node/jq 依赖；只读 findings，无写盘副作用；未新增 `config.json` 键。
- **内容域通用性**：门/守护全文无小说/钓鱼/口粮/StoryLab 等判例词（判例仅存在于 fixture 与 T1/T14/T15 注释），符合 §2.6 机制/案例分工。
- **接线实位**：`gate-schedule.tsv:13` 行在位（五列 TAB）；`cc-main-gates.sh:79-94` 调用在位；端到端 rc=1/rc=2 均阻断（`/tmp/sc-r2-cc`、`/tmp/sc-r2-cc2`）。
- **自身计划回归**：`check-solution-card.sh plans/task-solution-card-gate-20261206` → `RESULT PASS events=4 paired=4` `rc=0`，未自伤。
- **未验证/无法验证**：低报改动的真实对账（需 diff 机制）；真实会话中 `[correct:]` 生成率（历史计划早于本条，仅能以「无机器生产者」推断，见 Q-1）。

---

## 四、验证摘要

- 总发现：13（C 0 / I 2 / W 7 / Q 2 / NIT 2）
- 已用 Grep 复现原文：13 / 13（`check-solution-card.sh:90,126-135,138-141,144-148,153-173,182-189,229-238,287-294`；`critical-rules-part05.md:263,264,268,269`；`templates/findings.md:32`；`selftest-solution-card.sh:120`）
- 已用运行时探针复现：13 / 13（p1–p18 + selftest 15/15 + check-complete 端到端 2 例）
- 通过率：13/13 = 100%
- 探针索引（/tmp/sc-r2-probe）：p1 C-1 负例 rc=1；p2 带锚 rc=0；p3/p4 b1 rc=1；p5 b2 rc=1；p6 b6 rc=1；p7 b4 缺字段 rc=1；p7b b4 全字段 rc=0（W-4）；p8 F4 误伤 rc=1（W-1）；p9 `-` rc=0（W-7）；p10/p10b/p17 并列（W-2）；p11 排除性提及 rc=1（W-3）；p12 缺授权 rc=0（I-2）；p13b 非法枚举 rc=0（NIT-1）；p14 空方案 rc=0（NIT-2）；p15 非跨族 rc=0（W-6）；p16 `0` rc=0（W-7）；p18 低报度量 rc=0（W-5）。

---

## 五、总结：Top 3 风险

1. **度量自报不可验证**（W-5）：门能防「诚实填卡的全稿重炉」，防不了「把 316 行申报成 1 行」。C-1 的修复把穿门成本从「无需造假」提高到「需低报度量或伪造锚」，但这是静止卡片门的能力边界，后续应以 `git diff --stat` 对账补足。
2. **条款声明强于实现**（I-1、I-2、W-6）：132.6「全字段齐备/全部探针负例」、132.7「数据驱动」、132.4 的机器面均名不副实，属本仓 Rule 133 所批「纸面实现」的同型风险；建议措辞对齐实现或补判据，避免下一轮复审再次以此为由退回。
3. **误伤面**（W-1/W-2/W-3）：F4 子串、并列最小、排除性提及三类合法写法被判 FAIL，可能诱导执行体「改写措辞」而非「改选方案」，与门的目标背离；优先把 F4 改为「无数字度量才判黑名单」、并列最小改为「集合任一即可」。

---

verdict: APPROVED-WITH-NOTES

（依据：R1 两项 CRITICAL 均独立复验关闭——C-1 判例形态 p1 `rc=1`/p2 `rc=0`，C-2 生产者绑定句落 132.1+SKILL.md:58；b1/b2/b6/b7 全部封堵，b4 缺字段变体已封、全字段变体残留；rc=2 接线端到端实测阻断；T11–T15 真实无假断言。剩余 2 项 IMPORTANT 为条款-实现一致性（I-1/I-2）、7 项 WARNING 为误伤与信任边界，均不重新开启判例失败形态，建议下一轮随 Rule 132 措辞修正与 selftest 补例处理，故不做 REJECTED。）
