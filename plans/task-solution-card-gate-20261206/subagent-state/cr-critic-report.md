# Critic Report — task-solution-card-gate-20261206（Rule 132 最小改动面方案优选门）

审查日期：2026-12-06　|　审查方式：只读 + 独立复制夹具到 /tmp 做绕过探针（b1–b7），未修改任何交付产物
审查维度：逻辑正确性 / 绕过面 / 错误处理与降级 / 完备性 / 一致性互认 / 可测试性 / 文档一致性
规模：17 项（C 2 / I 8 / W 4 / Q 1 / NIT 2）

审查对象实位：
- 条款 `/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules-part05.md:261-269`
- 门 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-solution-card.sh`
- 守护 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-solution-card.sh`
- 接线 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/lib/cc-main-gates.sh:73-94`、`skills/task-planner/config/gate-schedule.tsv:13`
- 示例 `/mnt/data/dev/task-planner-skill/examples/solution-card/`

---

## Q1 判例缺陷是否被机制对症？

**结论：部分对症，但机器面对决定性场景无效。** 132.1-132.6 确实把「多候选 + 层面分化 + 跨层问用户」写成 P0 条款，文本层可以拦；但机器门只校验「字段在不在」，不校验「选优结论是否尊重最小改动面」。判例 sess_94d61a7d 的结论形态（全稿回炉 v5）**原样通过门**（探针 b7，rc=0）；且触发标记 `[correct:<id>]` 在技能家族内**无任何生产者**，实际默认走「零事件 PASS」。两者叠加＝判例行为可在不触碰任何 FAIL 的情况下重演。

### C-1 [🔴CRITICAL] `check-solution-card.sh:117-119` — 判例结论（选大改动面方案）可通过本门
- 原文: `verdict_line="$(printf '%s\n' "$card_block" | grep -E '^[[:space:]]*- verdict:' | head -n 1 || true)"` + 132.6 判据枚举「候选≥2、层面≥2、改动面度量在、verdict 行在」
- 原因: verdict 只判「行存在」，不判「所选候选 == 最小改动面候选」，也不校验 132.2③ 要求的「选非最小必须写明可证伪理由」；`改动面=1文件/2行` 与 `改动面=1文件/316行` 均为自由文本，无比较器。
- 复现（/tmp/sc-probe/b7，判例形态卡）：候选1@约束/真源层 改动面=1文件/2行；候选2@产物/实现层 改动面=1文件/316行；`verdict: 选候选2（全稿回炉）uslog:#8` → `[SOLUTION-CARD] OK ... RESULT PASS` rc=0。**门对判例的回归判别力 = 0**。
- 置信度: HIGH

### C-2 [🔴CRITICAL] `critical-rules-part05.md:263` / `templates/findings.md:32` — 触发事件无生产者，门默认空转
- 原文: 「必须先产出**方案对比卡**并以 findings 条目登记（`[correct:<id>]` 事件登记 + `[solution-card:<id>]` 卡片，id 对应）」
- 原因: 全仓 grep `\[correct:` 仅出现在本任务产物 + 门/自检/条款自身；`templates/findings.md` 无该标记骨架（仅 `| Issue | Resolution |` 表头）；上游三条被点名的协议用的是别的载体——Rule 31 写 progress `Error Log` 四维表（`critical-rules-discipline-part03.md:10`）、Rule 51.7 写 uslog「🎯 用户需求原文」R 行（`critical-rules-part02.md:16`）、Rule 65.4 用 `[corrected]`（`templates/task_plan.md:426`，语义不同）。即 132.1 声称「挂在 51.7/31/98 之后」，实际三者都不产出 `[correct:]`，门与上游零耦合。
- 复现: `plans/*/user-session-log.md` 含「用户纠正/纠正」的 13 个计划中，仅本任务 findings 有 `[correct:`；其余全部会走 `zero-correction PASS events=0`。
- 置信度: HIGH

### I-1 [🟡IMPORTANT] `gate-schedule.tsv:13` — 仅挂 `outcome=COMPLETE` 单时点，与 132.1「动手前」时序要求错位
- 原文: `check-solution-card.sh	outcome=COMPLETE	enforce	修复方案执行（纠正事件后改动产物/真源）	...`
- 原因: 132.1 要求「派发修复执行或改动任何产物/真源之前」有卡，但唯一执行点是终验；执行体可先全稿重写，结束前补一张结构合格的卡，门无法区分（无时点证据、无 attest 锚、无 PreToolUse）。对照 Rule 133.2③ 明确把「时点证据」列为要件、133.3⑥ 把「事后补挂」列为不充分证据——同批交付里两条门口径相反。
- 置信度: HIGH

### I-2 [🟡IMPORTANT] `check-solution-card.sh:98-114` — 132.4（自我约束降级禁令）零机器面
- 原文: 132.4「该层面候选仍必须入卡并标注「授权=需用户」」
- 原因: 脚本全文不出现 `授权`（grep 0 命中），只校验 `改动面=`；`根因=`/`终态=`/`授权=` 三个必填字段完全不判。因此「把最小改动面候选标 授权=需用户 后忽略」「两个候选都是大改动面」等 132.4 明令禁止的形态全 PASS。
- 置信度: HIGH

### Q-1 [🟢QUESTION] `check-solution-card.sh:125-126` vs 132.3 — 跨层门只覆盖一对层名，计划自身三张卡据此免锚
- 原文: `grep -Fxq '约束/真源层' ... grep -Fxq '产物/实现层'`
- 原因: 132.3 定义为「约束/真源层 vs 产物/实现层」，故 `流程/机制层 × 产物/实现层` 不触发 uslog 锚——本计划三张自举卡正是此组合（`findings.md:29-33` 均 `cross_layer=0`），即「贴流程/机制层标签」即可绕开 132.3 的「禁自主选层」。这是条款有意收窄还是遗漏？需确认；若有意，132.3 的「禁自主选层」在跨层语义上未覆盖多数真实组合。
- 置信度: HIGH（现象确定）/ 意图未知

---

## Q2 机器门判据是否可绕过/误伤？

**结论：可绕过面多且部分为真实误用形态（非恶意）**。已实测 4 类可绕：重复候选编号、自声明层名、黑名单变体词、卡块吞并；另 1 类误伤（表格双形态渲染）。

### I-3 [🟡IMPORTANT] `check-solution-card.sh:88-89` — 候选按行计数、不去重编号，单候选贴两层标签即 PASS
- 原文: `candidate_count="$(printf '%s\n' "$candidate_lines" | sed '/^$/d' | wc -l ...)"`
- 原因: `候选N` 的 N 不参与唯一性判定；同一方案写两行、分别标 `@流程/机制层` 与 `@产物/实现层` → candidates=2、layers=2、cross_layer=0 → PASS。
- 复现（/tmp/sc-probe/b6）：两行均为 `候选1@…`、内容同一方案 → `[SOLUTION-CARD] OK id=v candidates=2 layers=产物/实现层,流程/机制层` rc=0。
- 置信度: HIGH

### I-4 [🟡IMPORTANT] `check-solution-card.sh:107-113` — 黑名单 exact-match，仅 3 个整词
- 原文: `case "$metric_val" in 小|简单|轻微) bad_metric=1; ...`
- 原因: 132.2 写的是「禁『小/简单/轻微』**类**无度量词」，实现只拦三个完全相等值；`改动面=小(仅1行)`、`改动面=较小改动`、`改动面=-`、`改动面=0` 全通过（探针 b1 前两值均未被 metric 检查拦下，该卡最终因 uslog 缺失 FAIL，同层卡则直接 PASS）。
- 置信度: HIGH

### I-5 [🟡IMPORTANT] `check-solution-card.sh:72` — 卡块终止条件只认 bullet，吞并后续无关行可翻计数/翻层
- 原文: `if (line ~ "^[[:space:]]*- \\[(correct|solution-card):" ) exit`
- 原因: 事件登记为非 bullet 行（本仓 `[correct:` 亦存在表格行形态）或卡后正文再出现一条 `  - 候选N@…` 时，块不终止，无关行被计入候选数与层数。
- 复现（/tmp/sc-probe/b4）：真实单候选卡 + 后续段落一行 `候选2@约束/真源层` → candidates=2、layers=2、cross_layer=1，且 verdict 带 `uslog:#9` → **rc=0 PASS（假绿）**。
- 置信度: HIGH

### I-6 [🟡IMPORTANT] `check-solution-card.sh:152` — uslog 裁决锚只做正则，不解析存在性
- 原文: `if ! printf '%s\n' "$verdict_line" | grep -qE 'uslog:#[0-9]+'; then`
- 原因: `uslog:#8` 是否为真实条目、编号是否越界全不校验（探针 b7 用凭空 `uslog:#8` 通过）。对照 133.2③「锚须可解析（文件存在且行号在界，复用 resolve_pathline）」——同批交付两条门对锚的严格度不一致，132 侧等于「可伪造锚」。
- 置信度: HIGH

### I-7 [🟡IMPORTANT] `check-solution-card.sh:125-126` — 跨层判定硬编码两个精确中文层名，与 132.2/132.7 自声明冲突
- 原文: `grep -Fxq '约束/真源层'` / `grep -Fxq '产物/实现层'`
- 原因: 132.2「项目可按域扩展自声明，机制零内容写死」、132.7「层面分类按项目自声明（数据驱动）」；实现只认这两个字面。项目自声明为 `约束层`/`实现层` 时 cross_layer=0，132.3 的拍板门静默失效。
- 复现（/tmp/sc-probe/b2）：`候选1@约束层` + `候选2@实现层`，verdict 无锚 → `[SOLUTION-CARD] OK ... cross_layer=0` rc=0。
- 置信度: HIGH

### W-1 [🟢WARNING] `check-solution-card.sh:65-67` — 表格行整体跳过造成合规卡误伤（已知且未消解）
- 原文: `if (line ~ /^[[:space:]]*\|/) next`
- 原因: findings 双形态渲染会把子弹卡折叠进表格（本计划 `findings.md:29-33` 即表格形态、`:55-68` 为子弹形态）；若某计划只有表格形态，合规卡被判 `missing-solution-card` FAIL。方向是 fail-loud 可接受，但这是渲染管道与门之间的结构性误伤面，未在条款/示例中写明「卡片必须以 bullet 形态保留」。
- 置信度: HIGH

---

## Q3 通用性：零内容域写死？互认还是双口径？

**结论：内容域确未写死（通过）；但「结构层通用」与「消费链互认」两条均未成立。** 脚本内无判例词/小说词/内容类型词；然而层名硬编码（I-7）使「换域自声明即生效」不成立；`[correct:]` 无上游生产者（C-2）使「与 51.7/31/98 互认」名不副实，属两套口径。

### I-8 [🟡IMPORTANT] `critical-rules-part05.md:269` + 设计 §7 — 「互认」声明与实现不符
- 原文: 132.7「层面分类与改动面度量按项目自声明（数据驱动），本条不绑定任何内容域」；`design-solution-card.md:111`「门只认结构字段」
- 原因: ①层名两个精确字面硬编码（见 I-7），「结构字段」实为「两个固定中文字面」；②互认对象（51.7/31/98）产出的是 uslog R 行 / Error Log / 上下文整理动作，不产出 `[correct:]`，无映射表、无桥接脚本，属双口径而非互认。
- 置信度: HIGH

### NIT-1 [💬NIT] `templates/task_plan.md:426` vs 132.1 — 标记术语撞车
- 原文: `纠偏（偏移记 \`[corrected]\`，Rule 65.4）`
- 原因: 既有 `[corrected]`（记忆回顾纠偏）与本门 `[correct:<id>]` 语义/形态邻近，易被误写；建议在 132.1 明确「非 Rule 65.4 的 `[corrected]`」。
- 置信度: MEDIUM

### W-2 [🟢WARNING] `examples/solution-card/review.md` §2 vs §3 — fixture 8 例与 C 表 7 例不对齐
- 原文: §2 表列 8 个 fixture；§3「C1–C8」表内实际只有 7 个 fixture 命令（`no-verdict/` 缺席，由 selftest T7 兜底）
- 原因: 数字「8 例」与「C1–C8 八条命令」重合，读者会误以为 8 例全被审查命令覆盖；文档一致性小瑕。
- 置信度: HIGH

---

## Q4 交付质量：条款一致性 / 负例覆盖 / 接线口径

**结论：条款文本质量最好（OE-1 与落地逐字一致，实测通过）；负例覆盖缺关键类别；接线守护未覆盖新门，降级口径与邻居不一致。**

### 验证通过项（负面结果，记录在案）
- OE-1 逐字一致性：设计稿 §2 与 part05 落地段做「去空白归一化」比较，`1439 == 1439` 完全相同（脚本抽出比对）。
- `selftest-solution-card.sh` 实跑 10/10 PASS；8 个 fixture 实跑 rc 与 review.md C2–C8 记录逐条一致；对自家计划实跑 `RESULT PASS events=3 paired=3`。
- `selftest-gate-schedule.sh` 实跑 30/30 PASS；`TASK_PLANNER_ROOT=… verify.sh` 41 pass / 0 fail；部署位 `~/.zcode/skills/task-planner/scripts/{check,selftest}-solution-card.sh` 与源**逐字节相同**（SAME）。
- 脚本纯净度：纯 bash/awk/sed/grep + `set -euo pipefail`，零 Python/Node 依赖，零写盘副作用（只读 findings），零新增 config 键。

### I-9 [🟡IMPORTANT] `selftest-solution-card.sh:4-13` — 负例缺 5 类关键绕过（I-3/I-4/I-5/I-7/C-1 全无守护）
- 原文: `#   SC-05 T5 负例：改动面=小（黑名单无度量）→ rc=1 且含 blacklist-metric`
- 原因: T1-T10 覆盖「缺卡/少候选/同层/黑名单整词/无锚/无 verdict/零事件/缺文件/help」，但缺：①黑名单变体（`小(1行)`/`较小`）②自声明层名跨层 ③重复候选编号 ④卡块吞并 ⑤verdict 选非最小改动面。上述 5 类我全部实探为「不该 PASS 却 PASS」。守护测的是自己已实现的判据，未测判据边界。
- 置信度: HIGH

### I-10 [🟡IMPORTANT] `selftest-gate-schedule.sh:38-40` — 接线守护只断言 6 道旧门，SOLUTION-CARD 行无去接线负控制
- 原文: `for k in 'check-research-footing.sh--F1' 'check-complete.sh' 'check-gate-degraded.sh' 'check-verdict.sh' 'check-plan-audit-gate.sh' 'waiver-log.sh'; do`
- 原因: 该 selftest 的设计目标正是「脚本写了但没接上」；新增门既未进该列表，也无「删 SOLUTION-CARD 段→check-complete 由拦截变放行」变异用例。VC-2 的证明仅为 `grep -c solution-card gate-schedule.tsv`（文本来在），属 133.3① 式指针计数，不能证明接线生效。
- 置信度: HIGH

### I-11 [🟡IMPORTANT] `cc-main-gates.sh:89-93` — rc=2 降级为 fail-open，与相邻门口径相反
- 原文: `# rc=2 用法/环境错误（如 findings 缺失）按 fail-open 留痕，不阻断终验（与缺脚本邻居一致的降级口径）`
- 原因: 注释自称「与邻居一致」，实际邻居更严——LEAN-REFINE 用 `if ! bash "$lr_gate" ...; then ... exit 1`（任何非零即 FAIL，`:67-70`）；STATE-CONSISTENCY 缺脚本直接 FAIL（`:44-53`）。本门把「findings.md 缺失」这类主输入不可读降级为 SKIPPED + 留痕，等于当输入不存在时默认合规；fail-open 只对「门脚本缺失」与邻居一致，对「门跑不起来」不一致。
- 置信度: HIGH

### W-3 [🟢WARNING] `plans/task-solution-card-gate-20261206/task_plan.md:205` — C1 期望行号与实际不符
- 原文: `| C1 | grep -nF '#### Rule 132' ... | 标题行在位 | :259 |`
- 原因: 实际落点为 `part05.md:261`（review.md C1 也写 261）；计划与示例文档互相不一致，属文档漂移痕迹。
- 置信度: HIGH

### NIT-2 [💬NIT] `check-solution-card.sh:44-47` — 事件 id 去重 O(n²)；`[correct:]` 出现在代码块/引文即触发
- 原文: `for _e in "${EVENT_IDS[@]+"${EVENT_IDS[@]}"}"; do`
- 原因: 事件数极小，性能无实质影响；但 grep 全文件（含代码围栏）意味着计划中引用条款样例 `[correct:c7]` 会被当作真实事件要求配对卡，132.1 未声明排除规则。
- 置信度: MEDIUM

---

## 负结果报告（检查了但未发现问题的面）

- **内容域/单一域特化**：`check-solution-card.sh`、`selftest-solution-card.sh` 全文不含小说/钓鱼/口粮/StoryLab 等判例细节词；判例细节仅存在于示例/fixture（`examples/solution-card/`）与条款判定锚，符合 §2.6 分工。未发现点状补丁形态。
- **脚本规范**：`bash -n` 语法（实跑通过）；无第三方依赖；退出码 0/1/2 语义与 help 契约一致（T9/T10 实测）；无写盘副作用。
- **配置面**：未新增 `config.json` 键（符合 132.6 隐含约定）；`gate-schedule.tsv:13` 五列 TAB 结构正确，与既有行同构。
- **部署漂移**：`~/.zcode` 部署位两份脚本与源逐字节相同；`verify.sh` 41/0。
- **条款漂移**：OE-1 与 landed 段归一化后完全一致（1439 字符）。
- **误伤零纠正计划**：T8/fixture `zero-correction` 实跑 PASS，未把普通 findings 误判为纠正事件。
- **未做/无法验证**：PreToolUse 时点阻断是否存在（查无接线，作为 I-1 报告而非「缺失未声明」）；真实会话中的 `[correct:]` 生成率无法验证（历史计划均早于本条，仅能以「无生产者」推断，见 C-2 证据链）。

---

## 总结：Top 3 风险

1. **门的判别力与判例结论相同向**：判例形态（选全稿回炉）实测 PASS（C-1），穿门无需造假，只需正常填卡。
2. **触发面空转**：`[correct:]` 无上游生产者、模板无骨架（C-2），现实计划默认 `events=0` 通过——机制在真实执行链上很可能从未起效（恰是 Rule 133 所批「纸面实现」的形态，只是发生在机制自身）。
3. **判据边界与自声明冲突**：层名硬编码（I-7/I-8）使「换域自声明」失效，候选编号去重缺失（I-3）与卡块吞并（I-5）提供第二、第三条假绿路径；selftest 恰好不覆盖这五类边界（I-9）。

---

verdict: REJECTED

（放行所需最小修订集建议：①触发与上游桥接——消费 uslog R 行或 progress Error Log 作为事件源，或由 planctl 在纠正登记时落 `[correct:]`，消除自报空转；②verdict 增加「所选候选编号 + 与最小改动面候选一致性/理由锚」判定；③候选编号唯一化 + 层名数据驱动/开放词表；④黑名单改类匹配（含「小」子串或要求含数字/单位度量）；⑤卡块终止改为「缩进层级或空行」稳定边界；⑥把上述五类绕过写成 selftest 负例并纳入 gate-schedule 去接线负控制。）
