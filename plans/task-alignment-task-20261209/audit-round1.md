# Plan Audit Round 1
verdict: REJECTED
status: ALIGNED
acceptance: R1→VC2/VC4（缺口：执行面"必须跑"无有效验收，B1）+ R2→VC1/VC3（VC1 与阶段不匹配、VC3 仅文本锚，B1/B3）+ R3→VC3（"通用不绑定单一内容类型"无对应断言，M2）；VC2 判别性回放未绑定真实数据与基线（B2）。
checkpoint: 计划期（锁定前，plan-state 验收=awaiting、.attest-cache 为空）
evidence: plans/task-alignment-task-20261209/task_plan.md:102-107（VC1-VC4）、:84-88（Phase↔VC 映射）、:190（S6 全角｜验收）、:112-141（OE1/OE2）、:359-381（残留输出示例块引用不存在 VC-2/VC-3）、:341-343（占位 S1 行）；docs/superpowers/specs/2026-12-09-alignment-task-design.md:15-16、:86、:92-94、:99；skills/task-planner/templates/task_plan.md:112；skills/task-planner/templates/json/task_plan.template.json 与 code-edit.template.json（"对齐审查" 0 命中）；skills/task-planner/templates/variant/writing-type.md:42,122（G1–G5 3 处）vs skills/task-planner/templates/json/writing.template.json（G[1-5] 0 命中，grep exit=1）；plans/task-content-quality-contract-20261209/（无 .git-baseline.json）
findings_written: audit-round1.md
blockers: B1 R1"必须执行"半边无有效验收（VC3 仅 grep 文本锚 + B17 仅验字符串 + 无 open==0 断言）；B2 判别性回放未绑定真实数据/基线（VC2=自写 selftest 的 case 名）；B3 VC↔Phase 不可满足（VC1@P1 依赖 S2 的 SKILL.md；VC4@P3 依赖 S6 的部署；P4 无 VC 且 S6 验收命令含全角｜）
confidence: high
结论: 方向与用户裁决一致（独立 Skill 实跑报告，未新增门/config/锚点/B 步骤），但验收链复刻了被诊断的"文本锚=假绿"病灶，且 VC↔Phase 结构不可执行，须修订后重审。

---

## 0. 审计方式与已执行取证

只读审计，唯一写入 = 本文件。以下命令实跑留证（worktree 绝对路径
`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-alignment-task-20261209`）：

| 取证动作 | 结果 |
|---|---|
| `stat -c '%s %n' templates/json/writing.template.json templates/variant/writing-type.md` | 12473 / 15812 字节（JSON 为单行压缩，非空文件） |
| `grep -c "G[1-5]" templates/json/writing.template.json` | `0`（exit=1，真实缺项成立） |
| `grep -c "G[1-5]" templates/variant/writing-type.md` | `3`（:42,:122 及表格行 :160） |
| `ls plans/task-content-quality-contract-20261209/` | 有 8 个计划文件，**无 `.git-baseline.json`** |
| `grep -c 对齐审查 templates/task_plan.md` / `templates/json/task_plan.template.json` / `templates/json/code-edit.template.json` | `1` / `0` / `0` |
| 渲染产物 `plans/.../task_plan.md` 中 `grep -c 对齐审查` | `0` |
| `grep -n "｜" plans/.../task_plan.md` | `:190` S6 验收列含全角 `｜`(U+FF5C) |
| `grep -n "for skill_dir in \"\$REPO_SKILLS\"\*/\"" lib/install-companion.sh` | 新 Skill 由 install-companion 自动枚举分发（部署链路无需登记） |
| `python3 -I` 读 plan-state.json | `root_causes` 缺失；vcs 4 条；output_examples 2 条（合法）；audits=[] |

---

## 1. R1（用户逐字原话）是否被 VC 真覆盖

用户原话（user-session-log.md:45）：「/task-planner 修改完成任务后需要执行对齐任务  因为我发现当前执行后总是会导致 一部分修改了一部分遗留缺陷 必须进行对齐」。

拆成两半：①**产物能力**（能推导"改一半"并出报告）②**执行强制**（每次修改完成后真的跑）。

- ① 有覆盖意图：R1→VC2（判别性回放）+ VC4（三态/回归），G1/G2 对应 S1/S4。但 VC2 的真实性存疑（见 B2）。
- ② **无有效覆盖**：
  - VC3 判定"入口接线到位"的命令是 `selftest-alignment-task.sh --case wiring-and-no-new-gate`，而 S3 自身的验收（task_plan.md:169、plan-state s_units[S3].verify）只有 `grep -Fq alignment-task skills/task-planner/SKILL.md`——**文本锚存在即通过**。
  - 这与 spec 自述的病灶同构：`docs/.../2026-12-09-alignment-task-design.md:15` 记录 ALIGN-ANCHOR GATE "只 grep SKILL.md 四个文本锚，不查本次改动是否全同步"，:19 记录实测执行率 6/56。第三次复发正是"条款很稳、执行是空的"。本计划把"必须执行"的验收继续落在文本锚上 = 第三次复发风险未闭合。
  - spec `:86` 写"存在 open 缺项 → 不得出 outcome（复用 B17 现有门，不改门本身）"，但 spec `:16` 自证 B17 "只验证据字符串存在（sync-todos.sh:490），不验内容覆盖度"。**B17 在语义上无法实现"open 缺项阻断"**；计划 B17 行（task_plan.md:50）照抄该断言，却没有任何 VC 断言"alignment-report.md 的 open 缺项数 == 0"。这是 spec 内部矛盾被原样带入计划。

→ **BLOCKER B1**：R1 的"执行强制"半边无验收；且"open==0 才可出 outcome"无任何可执行断言。

可执行修法（供修复方参考，不改本计划）：新增 VC「零 open 才放行」，命令须对实跑报告做机器判定，例如
`python3 skills/alignment-task/scripts/alignment-task.py --plan-dir <本计划> --base <sha> --check-open=0` 或在 selftest 中断言 `grep -c '^\| *open' report == 0`；并在 VC3 增加"真实计划渲染产物中出现调用句/报告路径"的判定（不新增门，仅验收）。

## 2. 是否范围蔓延（新增门/config 键/锚点/B 步骤；退化文本；单一任务特化）

**未越界（本条为正向确认）**：
- 交付物 = 新 Skill 包（SKILL.md + scripts/alignment-task.py）+ task-planner 一句接线 + 模板两行，与 spec `:50-53`、`:92-94` 一致；S4 的 `selftest-alignment-task.sh` 由 spec `:100` 明确要求（"新增 selftest"），不属于被禁"机器门"（不在 gate-schedule/cc-main-gates 链上）。
- 未改 `config.json` / `builtin-steps.tsv` / `gate-schedule.tsv` / `alignment-review`；R3 条款（task_plan.md:19,66）与 S3 actions（:169）一致。
- 部署链路无障碍：`lib/install-companion.sh` 以 `for skill_dir in "$REPO_SKILLS"/*/` 自动枚举含 SKILL.md 的目录，新 Skill 无需登记即会分发到各部署位。

**但存在"退化"倾向与特化缺口**：
- **M1（MAJOR，接线可能落空 → 正是"改一半"）**：spec `:93` 指定改 `templates/task_plan.md:112` 的「对齐审查」行与 `:513` 收尾表。实测该「对齐审查」行仅存在于 `skills/task-planner/templates/task_plan.md:112`，而 planctl 以 `--template-json` 的 `template_doc.sections` 渲染（planctl.py:568-614，standard 档映射 `templates/json/task_plan.template.json`，planctl.py:2207），该 JSON 与 `code-edit.template.json` 中「对齐审查」**0 命中**；本计划渲染产物 `task_plan.md` 中同样 **0 命中**。若 S3 只改 md 模板，接线进不了真实计划文档，改造只完成一半。
- **M2（MAJOR，单一内容类型特化无门）**：R3 明确"通用不绑定单一内容类型"，但唯一相关 VC3 只验 wiring + no-new-gate，没有任何断言"脚本零写死内容类型字面（writing/小说/文章）"；而 G2/VC2/S4 的证据全是内容型的 `--case writing-json-gap`。项目 AGENTS.md §2.6.3"通用面三问"未被验收承接（换项目是否成立、与既有消费链互认）。
- 把独立任务退化为文本条款：未发生（核心是脚本 + 报告），但 OE2"SKILL.md 完整示例"退化为一行描述（见 M3）。

## 3. VC1–VC4 非空、可执行、与 S-unit 对应

四条 VC 均非空、均给了命令（task_plan.md:104-107），但存在结构性缺陷：

- **B3-a｜VC1 与其 Phase 不可满足**：VC1 = `test -f skills/alignment-task/SKILL.md && ... py_compile ...`，但 VC1 挂在 P1（:85），P1 只有 S1（:158 只产 `alignment-task.py`），`SKILL.md` 由 S2（P2，:168）创建。Phase 1 翻转时 VC1 必然 FAIL。
- **B3-b｜VC4 与其 Phase 不可满足**：VC4 = `... --case deployed-form && run-selftests --fresh && verify.sh`，挂在 P3（:87）；"三态实测"需要五部署位部署，而部署在 S6（P4，:190 "合并回 master + 部署五工具位"）。顺序倒置。
- **B3-c｜P4 无 VC 且 S6 验收命令不可执行**：plan-state phases[P4].v_checks=[]；S6 验收列写 `git log -1 --format=%s ｜ grep -q alignment-task`（task_plan.md:190），`｜` 为全角 U+FF5C，shell 不会当管道解析，该"验收"实际不成立。
- VC1 判据文字声称"对齐 AGENTS.md/CLAUDE.md 口径 SPEC-1/SPEC-2"（:104），但命令只做 `test -f` + `py_compile`，与判据不符（判据—命令不一致，虚假保证）。
- VC4 把三条独立断言用 `&&` 串成单命令（全或无，失败难定位）；"零新增 FAIL"无可比基线（`--fresh` 只重跑，不提供 prior 基线计数）；`TASK_PLANNER_ROOT=$PWD/...` 依赖 cwd。
- 对应关系（S-unit↔VC）：S1→VC1、S2→(VC1/VC3)、S3→VC3、S4→VC2、S5→VC4、S6→无。S2 未映射任何 VC 的独立判据（VC1 只查文件存在，VC3 归 P2 名下属 S3 验收）。可接受但不精确。

## 4. 是否仍服务用户原话（drift 三态判定）

**status = ALIGNED**。理由（证据）：
- 用户裁决（user-session-log.md:50）①独立对齐任务 ②方案 A ③四节设计批准，均在计划 Decisions（task_plan.md:244-250）与 R2 体现；交付物是可执行脚本 + 报告，不是条款堆。
- 未把被用户否定的选项重新提出；未新增门/键/锚/B 步骤（§2 正向确认）。
- 三次历史复发归因（findings.md:17 RF 行）与 spec `:8-19` 一致，根因定位落在"执行覆盖度"而非"条款缺失"。

**但 drift 风险点必须记录**：验收层（VC3 文本锚）与"open 阻断"依赖 B17 字符串门，是向"文本条款冒充执行"退化的唯一通道；若照此锁定，第三次复发同构风险仍在。这属于"方向对齐但验收不成立"，不判 DRIFT。

## 5. 意见清单（按级别）

### BLOCKER（必须修，否则不得锁定）
| ID | 位置 | 证据 | 缺口 | 建议修法 |
|---|---|---|---|---|
| B1 | task_plan.md:106,169,50；spec:16,86 | VC3 判定=S3 验收仅 `grep -Fq alignment-task SKILL.md`；B17 只验 `[align-final]` 字符串；spec 自证该门"不验内容覆盖度" | R1"必须执行"半边无有效验收；"open==0 才可出 outcome"无断言 | 新增 VC：实跑报告 open 缺项计数==0 的机器判定；接线验收改为"真实渲染计划中出现报告路径/调用句"而非纯 grep（不加门，仅增强 VC） |
| B2 | task_plan.md:105,79；spec:99 | VC2/G2 命令=`selftest --case writing-json-gap`；spec 要求回放 `plans/task-content-quality-contract-20261209` 真实缺陷；实测真实缺陷仍在（writing-type.md 3 处 G1–G5 / writing.template.json 0 命中），且该 plan 目录无 `.git-baseline.json`（需显式 `--base`） | "真数据回放"可退化为自写 fixture 自证；未绑定真实 commit/文件对，未处置缺基线 | VC2 增补显式真跑：`python3 skills/alignment-task/scripts/alignment-task.py --plan-dir plans/task-content-quality-contract-20261209 --base 72b268e6^` 并断言报告命中 `writing.template.json` 缺 G1–G5 |
| B3 | task_plan.md:85,87,88,190；plan-state phases | VC1@P1 依赖 S2 产物；VC4@P3 依赖 S6 部署；P4 v_checks=[]；S6 验收含全角｜ | 两个 VC 在其阶段不可通过；收尾阶段无验收；验收命令语法失效 | 重排：SKILL.md 并入 P1 或 VC1 拆成 VC1a(脚本)/VC1b(Skill 包)；deployed-form 移入 P4；P4 补 VC（五部署位 md5 对账 + 合并后回归）；S6 验收改 ASCII `\|` |

### MAJOR（应当修）
| ID | 位置 | 证据 | 缺口 |
|---|---|---|---|
| M1 | spec:93；task_plan.md:169 | `templates/task_plan.md:112` 独有「对齐审查」，`templates/json/*.template.json` 0 命中；本计划渲染产物 0 命中 | S3 只改 md 模板可能不进真实计划文档（改一半） |
| M2 | task_plan.md:66,106 | R3"通用不绑定单一内容类型"仅映射 VC3；VC3 无零写死断言；G2 证据为内容型 case 名 | 通用性无验收（AGENTS.md §2.6.3 三问未承接） |
| M3 | task_plan.md:112-141；plan-state output_examples | OE2"完整示例"=`触发契约 + 4步流水线：...` 单行描述；OE1/OE2"可复用模板"=`逐文件×四族核对表 + open缺项清单`/`frontmatter + 单行调用 + 四步段落`（文字说明非占位符模板） | 违反 AGENTS.md §2.5"必须先展示产出示例实物"与 Rule 113（示例+同结构占位模板） |
| M4 | task_plan.md:96-99 | 「（root_causes 未登记）」；findings.md:17 已有 RF 根因 | R1 属结果级需求，缺陷面→修复点→VC 链未登记（Rule 53.1） |
| M5 | task_plan.md:12,28-34 | 验收=awaiting；B6/B8/B9/B12/B13/B14/B19 全 `[ ]`，而 findings.md:15 F-RCP、route-receipts.jsonl、.spec-baseline.json(PASS)、.git-baseline.json 均已存在 | 计划期门未翻转，计划不可 attest/锁定 |
| M6 | task_plan.md:244-250 与 :308-311；:109-113 与 :357-381；:341-343；:274-278；:280-287 | 重复 Decisions；重复输出示例块（后块引用**不存在**的 `VC-2/VC-3`，违反 Rule 113.4）；派发表骨架占位行 `S1 / （A6） / 继承` 与真 S1 并存；工具选择/隔离决策仍为 `[如: ...]`/`safe / risk` 占位 | 计划自身内含"改一半"式残留与自相矛盾，且占位 S1 行有 S-unit 解析歧义风险 |

### MINOR（建议修）
| ID | 位置 | 证据 | 缺口 |
|---|---|---|---|
| m1 | task_plan.md:158,S1 | S1 验收仅 `py_compile`，无功能断言（功能验证推后两阶段到 S4） | 失败定位变晚 |
| m2 | task_plan.md:181,S5 | S5 files 列为 `lib/verify.sh`/`run-selftests.sh`（验证工具，不是改动文件） | 派发输入误导 |
| m3 | task_plan.md:239-242 | FMEA 仅 P1/P3 两行 | P2/P4 无失败模式 |
| m4 | task_plan.md:109-113 | OE1 示例表格只有 1 行数据且"状态"为"缺项" | 示例信息量偏薄，可审查性弱 |
| m5 | task_plan.md:55 与 .spec-baseline.json | 计划表 B19 `[ ]`，侧车 `status:PASS` | 状态不一致（随 M5 一并修） |
| m6 | task_plan.md:143-146,384-402 | 调研表保留 `<na+理由 ...>` 占位；网络调研区块未填 na+理由 | 形式未收敛（已有 research[] 实体） |

## 6. 总评

方向正确、边界克制（未新增门/config/锚点/B 步骤，新 Skill 部署链路自动可达），真实缺项数据也确认存在可回放；但本计划的验收层几乎完全依赖"文本存在性"（grep 锚、B17 字符串），与被诊断并三次复发的病灶同构，同时 VC↔Phase 存在两处顺序不可能与一处失效验收命令，产出示例不合 Rule 113/项目 §2.5 实物要求。按"有任何缺口写 REJECTED"的口径，判定不通过；上述 B1-B3 与 M1-M6 修订后可进入第 2 轮审计。
