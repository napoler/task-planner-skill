# 起效门（Rule 133）设计对比稿 — 可审查实物

> 产物性质：**设计对比稿（§2.5 可审查实物）**，只写设计不写实现；实现期在 worktree 做，禁改 `skills/`。
> 方法契约：伴飞技能 `/home/terry/.zcode/skills/brainstorming/SKILL.md:78`（"Propose 2-3 different approaches with trade-offs"）、`:80`（"Lead with your recommended option"）、`:112-120`（spec self-review 四扫）。headless 模式跳过逐问/逐段批准/写 spec 后复核/转 writing-plans（`:27`/`:29`/`:122-127`/`:131-132`），审批上移父进程。
> 目标源：本计划 `user-session-log.md:44-51` #1 原话（"生成了一堆所谓的文档 实际 不在真正的创作过程起效…这种 虚假实现的情况…必须纠正"）；机制零内容域写死，判例只作判别载体（AGENTS.md §2.6）。
> Rule 编号：Rule 132 已被并行任务保留（`plans/.rule-reservations.jsonl:124`；`plans/task-solution-card-gate-20261206/task_plan.md:18`），本任务保留 **Rule 133**（本仓 reservation 尚无 133 行，grep 实测空，`critical-rules.md:62-63` 末条=131）。

---

## 0. 可审查实物先行（§2.5 第一动作：先展示产出样例实物，再写条款）

**样例 A — 判例的失败形态（真实，只读引用，非虚构）**

| 项 | 实物锚 | 内容 |
|---|---|---|
| VC 表 | `.../task-basic-logic-gate-001/verification.md:17-22` | VC-1~6 全 `pass`，其中 VC-2="挂接链≥15 文件含 basic-logic-gate 指针"（`:18`）、VC-4="判例回放记录写入 verification.md"（`:20`）、VC-5="现有链路不破坏…exit 0"（`:21`） |
| 消费实况 | `/mnt/data/dev/StoryLab/.zcode/skills/creation-sop/scripts/chain_integrity_check.py:628` | 完成时点脚本 `main()` 无 `scan_basic_logic` 调用；该函数 `:547` 与调用点 `:628` 是**用户二次令后补挂**的（`git -C /mnt/data/dev/StoryLab log --oneline -6` → `be27ae5 feat(gate)…scan_basic_logic`、`c4d00fb merge…用户令主动起效`，在 `3a539bb 验收 accepted` 之后） |
| 放行痕迹 | `.../task-basic-logic-gate-001/gate-waivers.jsonl:1-30` | 30 条 `check-complete.sh` `FAILOPEN`，`authorized:false`，22:33→22:51 全程；"完成"由未授权 fail-open 托底 |

**样例 B — 目标规则条款形态（Rule 133 骨架，详见 §3）**

```
#### Rule 133 起效证明门（Effectiveness Gate，P0, 2026-12-06 task-effectiveness-gate-20261206；
治理目标：根治「交付文档/指针齐全、VC 全 pass 即称完成，但真实执行链零消费、零起效」的虚假实现）
- 133.1 适用判据（开放词表）
- 133.2 三要件（生效声明 / 可回放命令 / 时点证据）
- 133.3 不充分证据类（指针计数、纸面回放、exit 0 不破坏…）
- 133.4 机器门判据命令形态
- 133.5 判例锚与通用面三问
- 133.6 增补记录
```

**样例 C — 门输出形态（对齐 `[research-gate]` / `[wheel-check]` 体例，`check-research-footing.sh:28-30`、`:779-819`）**

```
[effectiveness-gate] FAIL E1: 目标含「生效声明」词（goals[].verify/vcs[].criterion），
  但 vcs[].command 全部为指针计数/纸面回放类（VC-2 rg -l 命中数；VC-4 写入 verification.md）；
  缺 [effectiveness:replay] 证据锚（应指向可执行面调用点 path:line 或 --fixture 回放命令）
[effectiveness-gate] PASS E1: [effectiveness:replay] 锚可解析（chain_integrity_check.py:628 调用点在位）
  且回放命令双向命中（判例形态 FAIL / 合规形态 PASS）
```

**审查命令（草案 C1–C5，实现期落地后填实测输出）**

| # | 命令 | 预期 |
|---|---|---|
| C1 | `rg -nF 'scan_basic_logic' <StoryLab>/chain_integrity_check.py` | 命中 `:547` 定义 **且** `:628` 调用点（仅定义=正面反例） |
| C2 | `python3 -m json.tool .../plan-state.json >/dev/null && python3 -c "import json;d=json.load(open(...));print([v['id'] for v in d['vcs']])"` | 扫描面 `vcs[].criterion/command`、`goals[].verify`、`requirements[].text` 可读（实测字段见 §4 扫描面） |
| C3 | `bash check-effectiveness.sh <plan-dir> --only E1` | 判例形态 rc=1；补齐 replay 锚后 rc=0（对齐 `--only F` 形态 `check-research-footing.sh:38-74`） |
| C4 | `TASK_PLANNER_EFFECTIVENESS_ENFORCE=warn bash check-effectiveness.sh <plan-dir>` | FAIL 不阻断只 WARN（对齐 Rule 131.4 env 档位 `critical-rules-part05.md:256`） |
| C5 | `rg -nF '[effectiveness:N/A]' <plan-dir>/findings.md` | 豁免登记与 `.exempt` 标志双锚（对齐 `[research-budget:N/A]` `critical-rules-part05.md:255`） |

---

## 1. 判例根因链（5 Whys → 一条主断点）

| 层 | 问 | 答（带锚） |
|---|---|---|
| Why1 | 为何 VC 全 pass 却称完成？ | VC-1~6 全 pass（`verification.md:17-22`），终验三态由"全 VC PASS → COMPLETE"判定（`skills/verification-gate/references/critical-rules-verification.md:40` 84.5⑤）。 |
| Why2 | 为何 VC pass 而机制不起效？ | 判据对象错配：VC-2 数指针（`verification.md:18`）、VC-4 写回放记录到文档（`:20`）、VC-5 只验 exit 0 不破坏（`:21`）——三者都验"文档/指针/无副作用"，无一验"可执行面消费"。 |
| Why3 | 为何"无副作用/指针计数"能冒充验收？ | 既有门只挡真空命令：`check-vc-nonvacuous.sh:14-22` 拦 `true`/`echo ok`/`cat /dev/null` 字面集，但 `rg -l` 是**真命令**——有判定力却判错对象（计数≠消费）；`check-vc-nonvacuous.sh:136-154` 字面集判定，判不了"命令测的是不是起效面"。 |
| Why4 | 为何 `check-complete.sh` 没兜住？ | 判例全程 30 次 `FAILOPEN`、`authorized:false`（`gate-waivers.jsonl:1-30`）；放行靠未授权豁免，非靠起效证据。 |
| Why5 | 为何二次下令才补挂？ | 用户原话 #1/#2/#3 只批"判据真源+挂接"（`.../user-session-log.md:44-52`），挂接=文档指针；`chain_integrity_check.py:628` 的函数调用点当时不存在，是 `c4d00fb`（`git log -6`）"用户令主动起效"后才补。 |

**主断点（唯一）**：**完成判定链缺"交付物被真实执行链消费"的判据维度**——VC 设计层只有"可执行性"（84.3 `critical-rules-verification.md:19-25`）无"消费性"，机器门层只有真空检测（`check-vc-nonvacuous.sh:14-22`）与来源权重（`check-research-footing.sh:11-19`）无起效检测，二者叠加使"指针计数+不破坏 exit 0"可通过 COMPLETE 门（`critical-rules-verification.md:40`）。
**放大器（非主断点）**：未授权 FAILOPEN 30 次（`gate-waivers.jsonl:1-30`）暴露了放行链无对账，但即便全绿也仍会因判据对象错配放过——故主断点在判据面，不在豁免面。

---

## 2. 方案对比卡（三个不同层面）

### 方案 A（门形态层 · 推荐）：新增独立 `check-effectiveness.sh` 机器门

| 维度 | 内容 |
|---|---|
| 改动面（文件级） | 新 `skills/task-planner/scripts/check-effectiveness.sh`；新 `scripts/selftest-effectiveness.sh`；`config/gate-schedule.tsv` 加 E 行；`check-complete.sh` 接线段；`critical-rules-part05.md` Rule 133 正文；`critical-rules.md` 索引行；`plans/.rule-reservations.jsonl` 133 reserved→landed；`examples/effectiveness/review.md` 样例+C1–C8。≈8 文件。 |
| 根因命中 | 直接补主断点：机器门判"消费/起效"而非指针/无副作用；判例形态 `rg -l` 计数被判 FAIL（§0 样例 C）。 |
| 终态命中 | 用户 "实际完全没有做到就提交结束任务必须纠正"（`user-session-log.md:45`）：完成时点无 `[effectiveness:replay]` 可解析锚 → 门拒 COMPLETE。 |
| 风险 | ①与 check-complete 门链耦合，误伤存量（缓解：`created_at` legacy 截止，对齐 `check-research-footing.sh:24` F7_SINCE）；②"回放"难机器判语义（缓解：只判锚可解析+双向命令结果，语义陪 `84.7` 内容审查 `critical-rules-verification.md:49-53`）。 |
| 工作量档 | 中（≈8 文件 / 1 selftest / 1 示例），对齐 Rule 131 四层体例 `critical-rules-part05.md:256`。 |

### 方案 B（VC 判据规范层）：只改 `goal-gate` / `verification-gate` VC 设计规则

| 维度 | 内容 |
|---|---|
| 改动面（文件级） | `skills/verification-gate/references/critical-rules-verification.md` 84.3 增"消费性"第六规则；`task-planner/references/goal-gate.md` 指针注记；模板 `templates/**` VC 行加"消费判据"列；`attest-plan.sh` VC 可执行性门扩为"可消费性"；`selftest-verification-gate.sh`。≈5 文件。 |
| 根因命中 | 从源头（计划期 VC 设计）拦，比门形态更早；命中 Why3 判据对象错配。 |
| 终态命中 | 新计划 VC 必须含"起效判据列"，判例 VC-2/4/5 形态在新规下写不出。 |
| 风险 | ①**规范无机器门=R1 空转**（AGENTS.md §八/text-first 边界）：只写条款不改 check-complete，存量/新计划仍可用旧模板绕；②跨卫星改 verification-gate 属保护区多文件，worktree+授权成本；③模板加列改所有 variant，回归面大（Rule 128 四点同步 `critical-rules-part05.md:221`）。 |
| 工作量档 | 中偏大（跨卫星 + 模板全变体），且**单独用不足**。 |

### 方案 C（复用改造层）：复用 `check-research-footing.sh` 的 `--only F` 通道加 F8

| 维度 | 内容 |
|---|---|
| 改动面（文件级） | `check-research-footing.sh` 加 F8 分支（复用 `:38-74` --only 预扫描、`:160-175` waiver_record、`:223-227` fail()）；`selftest-research-footing-130.sh` 加 F8 正负例；Rule 133 条款（轻量）。≈3 文件。 |
| 根因命中 | 复用成熟门骨架，工作量最小；F8 只判"起效证据在案"。 |
| 终态命中 | 命中，但门名/前缀是 `[research-gate]`（`check-research-footing.sh:126`），语义混进"调研权重门"，与 Rule 130/131 的 F1–F7 口径纠缠。 |
| 风险 | ①**语义错配/双口径**：起效门不是调研门，挂 F8 会让 `[research-gate] PASS: F1…F8` 汇总语义失真；②复用门的 legacy 截止/工程面分类（`:212-214`）与本门适用面（所有含机制交付的计划，含非工程创作任务）不一致；③未来解耦成本高。 |
| 工作量档 | 小（≈3 文件），但**架构债高**。 |

### 选优裁决行

**推荐：方案 A 为主（门形态层独立门），B 的规范增量作为配套条款（Rule 133 正文明确"VC 须含消费判据"），不采纳 C。**

- 理由：判例的直接死因是"完成时点可执行面零消费"（`chain_integrity_check.py:628` + `git log c4d00fb`），只有独立机器门能在 COMPLETE 前硬拦（`critical-rules-verification.md:41` ⑥ check-complete exit 0 方可交付）；B 从源头防但单独用无机器门=R1 空转，作为条款配套不做实现主干；C 省 ≈5 文件但把起效语义塞进调研门造成双口径（与 Rule 115/130/131 互认冲突，见 §5）。
- **反例（明确否决）**：①"只写 Rule 133 条款 + 27 处指针、不加机器门" = 判例原样重演（`verification.md:17-22` + `gate-waivers.jsonl:1-30`），FAIL；②"把起效判据塞进 check-vc-nonvacuous 的字面集" = 该门设计边界是真空命令字面判定（`check-vc-nonvacuous.sh:32-42`），强行扩为语义消费判定违反其 fail-open 边界；③方案 C 的 F8 复用 = 语义错配，否决。

---

## 3. Rule 133 条款骨架草案（待父转呈用户批准）

**建制（Why）**：用户 2026-12-06 #1 原话（`user-session-log.md:45`）——"生成了一堆所谓的文档 实际 不在真正的创作过程起效…虚假实现…必须纠正"；判例 sess_3f28ea3b 完成时点 VC 全 pass 而 `chain_integrity_check.py:628` 调用点不存在（`git log -6` c4d00fb/be27ae5 在 3a539bb 之后）。本条把"交付物被真实执行链消费/起效"制度化为计划期判据 + 终验门，判例只作判别载体，机制零内容域写死（对齐 Rule 128–131 体例 `critical-rules-part05.md:217-259`：建制/分条/判据命令/通用面三问/增补记录）。

- **133.1 适用判据（开放词表，项目侧可扩展）**：命中即适用——「机制/判据/门/技能/规范/门禁/门禁真源/挂接/判据文档」+「生效/起效/消费/加载/调用点/主动面/被动面」组合词；词表项目侧声明（对齐 Rule 131.1 开放词表 `critical-rules-part05.md:253`），机制零写死"basic-logic-gate/钓鱼/资源"等内容词；非机制交付（纯一次性文档/数据）不适用，登记 `[effectiveness:N/A]`（§4）。判据命令：`grep -nF '§10' ...` 式锚（本条以 `references/analysis-delegation.md` 开放词表节或本仓等效清单为实参）。
- **133.2 三要件（P0）**：凡 133.1 命中的交付，完成声称前须同时满足——①**生效声明**：`requirements[].text` / `goals[].verify` / `vcs[].criterion` 中声明"交付由哪条执行链消费"（行为动词+消费面路径，禁"挂接 15 处"式纯指针）；②**可回放命令**：`vcs[].command` 含指向消费面的可执行命令（函数定义 + 调用点双命中，或 `--fixture` 回放），非仅 rg 计数/文档写入；③**时点证据**：`[effectiveness:replay]` 锚在 COMPLETE 前落盘（findings/progress），锚含消费面 `path:line` 与双向结果（判例形态 FAIL/合规形态 PASS）。任一缺 = 不得翻 COMPLETE（对齐 `check-vc-nonvacuous.sh:14-22` 的"真空"升级为"消费"）。
- **133.3 不充分证据类（P0）**：以下**不构成**起效证据——①指针计数（VC-2 式 `rg -l` 命中 N 文件，`verification.md:18`）；②纸面回放写入文档（VC-4 式"回放记录写入 verification.md"，`:20`）；③"不破坏现有链路 exit 0"（VC-5，`:21`）；④未授权 FAILOPEN（`gate-waivers.jsonl:1-30` authorized:false）；⑤函数定义存在但无调用点（仅 `chain_integrity_check.py:547` 无 `:628`）；⑥事后补挂（git 时序显示调用点晚于完成声称，`git log -6`）。命中任一类且无 133.2 三要件 = FAIL。
- **133.4 机器门判据命令形态（P0）**：`bash skills/task-planner/scripts/check-effectiveness.sh <plan-dir> [--only E1|E2] [--warn|--enforce]`；扫描面/词表/证据锚/豁免/档位见 §4；rc 0=PASS/SKIP、1=FAIL、2=输入错误（对齐 `check-research-footing.sh:28-30`）；接线 `check-complete.sh` + `config/gate-schedule.tsv`（对齐 Rule 131.4 四层 `critical-rules-part05.md:256`）。守护 `scripts/selftest-effectiveness.sh`（正负控制+判例回放），判据命令：`bash skills/task-planner/scripts/run-selftests.sh --only effectiveness` FAIL=0。
- **133.5 判例锚 + 通用面三问（P0）**：判例锚 sess_3f28ea3b（StoryLab：27 处 md 挂接 + VC 全 pass + 30×FAILOPEN，完成时点 `chain_integrity_check.py:628` 零消费，二次令 `c4d00fb` 才补挂）——只作判别载体。通用面三问见 §6。判据命令：`grep -c '通用面' critical-rules-part05.md` ≥1（对齐 Rule 131.6 `critical-rules-part05.md:258`）。
- **133.6 增补记录**：2026-12-06 task-effectiveness-gate-20261206（用户 #1 原话 `user-session-log.md:45`）；判别性验证=判例形态回放（VC-2 计数 + 30×FAILOPEN + 无调用点 → 门 FAIL）+ 合规形态（`:628` 调用点在位 + replay 锚 → PASS）+ 三要件缺一负例 + deploy 位薄壳实测。配套=B 层 VC"消费判据"文本增量（不作为实现主干）。

---

## 4. 机器门形态草案（`check-effectiveness.sh`）

**扫描面（实测 plan-state 字段，非脑补）**：对判例 `plan-state.json` 实读——`vcs[0]` 键=`id/criterion/command/status/evidence/tags`；`goals[0]` 键=`id/name/text/verify/s_units/status/tags/evidence`；`requirements[0]` 键=`id/text/type/vc/tags`（命令输出见证据 E7）。故扫描：`goals[].verify`、`requirements[].text`、`vcs[].criterion`、`vcs[].command`、`vcs[].evidence` 五列，跨字段拼装为"判据文本"。**不扫描纯计数列**（防把 VC-2 的 `rg -l` 当起效证据）。

**生效声明词表（开放，项目侧声明）**：`起效|生效|消费|调用点|主动面|加载链|被.*消费|[eE]ffectiveness|replay`；项目侧可扩展（对齐 Rule 131.1 `critical-rules-part05.md:253` 与 Rule 130.5 `:247` 开放标签）。机制零写死内容域。

**`[effectiveness:replay]` 证据锚形态**：`findings.md` / `progress.md` 行内标记 + 可解析锚 `path:line`（文件存在且行号在界，复用 `check-research-footing.sh:300-339` resolve_pathline 判据）+ 双向命令结果：`[effectiveness:replay] <消费面 path:line>; 判例形态 FAIL / 合规形态 PASS; <命令>`。对齐 `[wheel-check]` 的 note 前缀 + decision + 锚三要素（`check-research-footing.sh:795-809`）；缺锚 = 不构成证据（133.3⑤）。

**豁免通道（对齐 Rule 131.3 先例 `critical-rules-part05.md:255`）**：唯一豁免=纯文档/一次性数据交付（无机制消费面）；须双锚——①标志文件 `<plan-dir>/.research-budget-side/<sid>.exempt`（复用目录，理由 ≥10 字）②findings 登记 `[effectiveness:N/A] <理由>`；缺一即不豁免，禁口述冒领。禁大交付拆小规避（对齐 131.3 累计判）。

**档位 env**：`TASK_PLANNER_EFFECTIVENESS_ENFORCE=enforce|warn|off`，默认 **enforce**（对齐 Rule 131.4 `critical-rules-part05.md:256` 的 `TASK_PLANNER_RESEARCH_BUDGET_ENFORCE` 先例）；enforce=FAIL 阻断 COMPLETE，warn=FAIL 只告警不阻断，off=整门 SKIP 且须 decisions 登记理由（对齐 `check-research-footing.sh:85-97` SKIP 留痕）。

**mini/l0 SKIP 政策**：`plan_tier ∈ {mini, l0-lite}` 或 `created_at < 2026-12-06`（上线日，存量不追溯）→ 整门 SKIP 并打印一行 + waiver-log 留痕（对齐 `check-research-footing.sh:24` F7_SINCE 与 `:85-97`）；**但** mini/l0 含"机制交付声明"的（vcs[].criterion 命中 133.1 词表）不 SKIP——防降档绕过（用户 #1 原话针对的正是"提交结束"动作，与档位无关）。零新 config.json 键（env-only，对齐 131.4）。

---

## 5. 互认边界（零双口径）

| 既有机制 | 管辖面（锚） | 与 Rule 133 分工 |
|---|---|---|
| Rule 113 输出示例对照 | **格式面**：完整示例+同结构模板+vc_refs（`examples/json-template-upgrade/review.md:48-59` C1–C8；`verification.md:24` 注） | 113 验"产出形态与示例一致"，133 验"产出被执行链消费"；文档指针可 113 PASS 而 133 FAIL（判例正是），互不替代。 |
| Rule 115 声明源通用消费 | 声明源/语料"被通用消费"（开放标签消费面） | 115 管"声明源→消费链"的通用性登记；133 管"交付物→真实执行链"的起效证据；同构不同对象，词表互认不重造。 |
| Rule 132 方案对比卡（并行任务） | 纠正路径多候选+最小改动面优选（`task-solution-card-gate-20261206/task_plan.md:17-19`；reservation `:124`） | 132 管"怎么改"（纠正前的方案选择），133 管"改完是否真起效"（完成前证明）；本稿 §2 方案卡按 132 体例自证，但不改 132 文件、不重复其门。 |
| `check-vc-nonvacuous.sh` | **真空命令字面集**（`true`/`echo`/`cat /dev/null`，`:14-22`、`:136-154`），静态判定、fail-open 边界（`:32-42`） | 该门拦"无检查力的命令"，133 拦"有检查力但判错对象（计数/纸面/不破坏）"；判例 VC-2 的 `rg -l` 过 nonvacuous 但过不了 133——互补不互吞，两门都须过才可 COMPLETE。 |
| Rule 84.3 VC 可执行性 / 84.5 COMPLETE | VC ≥5+可执行（`critical-rules-verification.md:19-25`）、全 VC PASS→COMPLETE（`:40`）、check-complete exit 0（`:41`） | 133 是 84.5⑤ 之外的**附加判据维度**（不改 84.3/84.5 正文，避免双份正文漂移 `critical-rules-verification.md:17`）；133 FAIL 时即使 84.5 全绿也不得翻 COMPLETE。 |
| Rule 131 调研预算门 | 主进程调研隔离+双阈值+env 档位（`critical-rules-part05.md:249-259`） | 133 复用其四层结构（事中门+计划门+登记+审计）、豁免双锚、env 档位体例，但**不挂 F 通道**（否决 §2-C），零语义混用。 |

---

## 6. 通用面三问自检（AGENTS.md §2.6 完成度判据）

1. **换项目/源类型成立吗？** 成立——适用靠开放词表（133.1）、扫描靠通用 plan-state 五列（§4，判例/本仓同构）、证据靠 `path:line` 可解析锚（`:300-339`），机制零写死"创作/钓鱼/剧本"词；判例是 StoryLab（创作），门落在 task-planner（Skill），跨项目即证明。反向检验：代码项目把"消费面"换成函数调用点、数据项目换成 pipeline step，三要件形态不变。
2. **与既有消费链互认吗？** 互认——接 check-complete（`critical-rules-verification.md:41`）+ gate-schedule，与 113/115/132/nonvacuous/84.x 分工见 §5，复用 131 的四层/豁免/env/--only 体例（`check-research-footing.sh:38-74`、`:160-175`），零新 config 键、零双口径；不重复造轮子（方案 C 的复用动机已吸收为形态复用而非通道复用）。
3. **部署位形态实测过吗？** **未实测（本稿只设计，禁声称完成）**——实现期 worktree 内落门后须跑：薄壳 `install.sh --no-backup` → `verify.sh`（`TASK_PLANNER_ROOT=$PWD/skills/task-planner`），薄壳/全量三态至少薄壳抽跑（对齐 Rule 128.5 `critical-rules-part05.md:225`、Rule 130.5 `:247`）；此为待父审批后的实现期 VC，当前 confidence 不含此项。

---

## 7. 待父进程转呈用户审批项（headless 审批上移）

1. 采纳方案 A（独立门）为主 + B 文本配套、否决 C —— §2 裁决行。
2. Rule 编号占 **133**（132 已归并行任务，`plans/.rule-reservations.jsonl:124`）；实现期补 reservation 行。
3. 默认档 `enforce`（判例形态应硬拦 COMPLETE）——用户 #1 原话"必须纠正"（`user-session-log.md:45`）支持硬拦，但档位默认值属策略取舍，请裁决。
4. mini/l0 含机制交付声明不 SKIP（§4）——防降档绕过的取舍，请裁决。
5. 实现期 worktree 边界：本稿禁改 `skills/`，判例项目只读、禁碰其他 worktree；落地后按 §0 C1–C5 + §6③ 实测回填。
