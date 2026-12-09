# Plan Audit Round 2
verdict: REJECTED
status: ALIGNED
acceptance: R1→VC2/VC4/VC5（VC2、VC5 已实修并有可执行机制；VC3 第三面"本计划渲染产物"仍为自满足断言，执行面验收未真闭合，B1-残）+ R2→VC1/VC3（VC1 判据与命令仍不一致，MAJ-3；VC3 主体成立）+ R3→VC3/VC6（VC6 真源已修且脚本实测无内容型字面，但渲染面命令被 `|`→`｜` 破坏，MAJ-1）
checkpoint: 计划期/锁定后复核（`.plan-attestation` 存在 attested_at=2026-12-09T20:29:07+08:00；实现已启动，四 Phase 仍 pending）
evidence: task_plan.md:85-88（Phase↔VC 重排）、:104-109（VC1-VC6）、:80（G3 verify 旧 case）、:105（VC2 输出落 tmp/）、:202（S3 verify=wiring-dual-source）、:224（S6 渲染全角｜）；plan-state.json `s_units[S6].verify='git log -1 --format=%s | grep -q alignment-task'`（ASCII，真源已修）、`root_causes=[RC1]`、`phases=[P1(S1,S2)/VC1, P2(S3)/VC3,VC6, P3(S4)/VC2,VC5, P4(S5,S6)/VC4]`；skills/task-planner/scripts/lib/planctl_render.py:77-83（单元格 `|`→`｜`）与 :218-219（render 读 plan-state 内 `template_doc` 快照）；实测 `grep -cF alignment-report plans/.../task_plan.md`=4（:106,:114,:117,:156，S3 未执行即通过）；skills/alignment-task/scripts/alignment-task.py:61-105,161-186,255-260（PAIRED 通用推导 / `--check-open`）；check-plan-dispatch.sh 实跑 rc=0
findings_written: audit-round2.md
blockers: BLK-1 VC3 第四子句 `grep -qF alignment-report plans/task-alignment-task-20261209/task_plan.md` 为自满足断言（现 4 命中，来自 VC3 自身行与 OE1/OE2 示例），且 planctl render 读 template_doc 快照，S3 改模板后本计划渲染产物不会变化——该子句永远无法证明接线生效；同时未断言本计划实际使用的 `templates/json/code-edit.template.json`
confidence: high
结论: B2/B3 与 M1-M6 已实质闭合（M6 按模板固有示例豁免、经 check-plan-dispatch 实测 rc=0 无阻断），但 B1 的"接线真实生效"面仍是一条第 0 天就为真的自满足断言——恰是本任务要消灭的假绿形态，故不通过；改这一条即可重审。

---

## 0. 复核方法（只读 + 唯一写入本文件）

已执行取证（worktree `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-alignment-task-20261209`，未修改任何计划/源码/配置）：

| 取证 | 结果 |
|---|---|
| 读 task_plan.md 全文（1-270 行）与 plan-state.json（vcs/phases/root_causes/output_examples/s_units） | 见上 |
| `grep -cF alignment-report plans/.../task_plan.md` | **4**（:106 VC3 自身、:114/:117 OE1、:156 OE2 示例）→ 接线前即通过 |
| `grep -cF alignment-report skills/task-planner/templates/json/task_plan.template.json` / `templates/task_plan.md` | 0 / 0（S3 未执行，符合预期） |
| `grep -cF alignment-task skills/task-planner/SKILL.md` | 0（S3 未执行） |
| planctl_render.py:77-83 / :218-219 | 单元格半角 `|`→全角 `｜`（2026-11-26 设计）；render 从 plan-state `template_doc` 快照取段 |
| `bash check-plan-dispatch.sh plans/.../task_plan.md` | rc=0；提示 `Phase 2 S3 输入 4 个文件路径 > step_max_files(2)`（不阻断） |
| `python3 -I` 内存 compile `skills/alignment-task/scripts/alignment-task.py` | OK（299 行） |
| 脚本 CLI `--help` | `--plan-dir`(必填) / `--base` / `--output`(必填) / `--deploy-slots` / `--check-open` 均存在 |
| `grep -nE "writing|小说|文章|novel|article" alignment-task.py` | 无命中（VC6 真源通过） |
| `git cat-file -t 72b268e6` + `git show --stat` | commit 存在；该 commit 改 `variant/writing-type.md`，**未**改 `json/writing.template.json`（正是"改一半"判例） |
| `ls plans/task-content-quality-contract-20261209` | 存在（回放目标可解析） |
| `git status --short skills/alignment-task` | `?? skills/alignment-task/`（20:31 后新建，未入库） |

---

## 1. 首轮 BLOCKER 复核

### B1（R1「必须执行」半边无有效验收）— **未真闭合（BLK-1）**

已做的：VC5 新增（`--check-open` 机制在脚本 :255-260 真实存在，:288-296 `OPEN_COUNT_MISMATCH: got %d expected %s` → 非空断言，非文字声明）；VC3 改为四子句链；S3.verify 改 `wiring-dual-source`。

未闭合点（实测）：
- VC3 第四子句 `grep -qF alignment-report plans/task-alignment-task-20261209/task_plan.md`（task_plan.md:106）**当前就通过**——4 处命中全部来自 VC3 自己的判据行（:106）、OE1 表项（:114）、OE1 标题（:117）、OE2 示例正文（:156），与 S3 接线无关。
- 该子句**在设计上不可能由 S3 满足**：planctl render 追加段取自 plan-state 内存的 `template_doc` 快照（planctl_render.py:218-219），S3 改模板文件只影响**未来 init 的计划**，不会回写本计划 task_plan.md。因此它要么恒真（现在），要么恒假，二者都不是有效验收。
- 另：本计划 `template_ref=skills/task-planner/templates/json/code-edit.template.json`（task_plan.md:7），而 VC3 只 grep `task_plan.template.json`；本计划类型实际使用的 code-edit JSON 无断言（S3.files 已含，靠 selftest 兜，但 VC 面缺）。

判定：这就是 B1 原病灶（文本存在性/自满足断言冒充执行验证）的**同构复发**，虽只剩一条冗余子句，但"三面均出现"这一判据中有一面从未被验证。

**可执行修法（二选一）**：
1. 删第四子句，改为 `grep -qF alignment-report skills/task-planner/templates/json/code-edit.template.json`（本计划同型模板）；
2. 改为探针渲染：`python3 skills/task-planner/scripts/planctl.py init --plan-dir tmp/probe-align --template-json skills/task-planner/templates/json/code-edit.template.json ... && grep -qF alignment-report tmp/probe-align/task_plan.md`（不加门，仅验收）。

### B2（判别性回放未绑定真实数据）— **已闭合**

- VC2 现为 `python3 skills/alignment-task/scripts/alignment-task.py --plan-dir plans/task-content-quality-contract-20261209 --base 72b268e6^ --output tmp/alignment-realcase.json && grep -qF writing.template.json tmp/alignment-realcase.json`（task_plan.md:105）。
- 接口真实存在（`--plan-dir/--base/--output` 均在 `--help`）；`resolve_base` 支持显式 base（:56-79），目标 plan 无 `.git-baseline.json` 也不阻塞。
- 判别力可证：`paired()`（:114-129）把 `templates/variant/<type>-type.md` 通用映射到 JSON 权威源；`check_reference`（:161-186）把配对源缺失的锚字面写为 `{"file": <peer>, "family": "reference", "status": "open"}`（JSON 输出内含 `writing.template.json` 路径）→ grep 只在真实缺项时命中，非恒真。
- 判例成立：72b268e6 改了 `variant/writing-type.md`（新增 G1–G5 等 token）却未改 `json/writing.template.json`，脚本按引用面推导必报。
- 残留（MINOR-1）：未断言该缺项的 family/status 与 G1–G5 具体锚，只断言文件名；镜像面若对同名文件产生无关 issue 亦可命中。建议 `grep -qF '"family": "reference"'` 同时断言。

### B3（VC↔Phase 不可满足 / P4 无 VC / S6 全角｜）— **已闭合（结构性）**

- Phase 重排：P1={S1,S2}/VC1（VC1 要求的 SKILL.md 由 P1 内 S2 产出，可满足）；P3={S4}/VC2,VC5；P4={S5,S6}/VC4（部署与三态同阶段，不再倒置）；P2={S3}/VC3,VC6。
- 真源命令已修：plan-state `s_units[S6].verify='git log -1 --format=%s | grep -q alignment-task'`（ASCII）。
- 渲染面仍显示 `｜`（task_plan.md:224）——这是 `planctl_render._md_table` 的既有设计（planctl_render.py:77-83，为防表格列错位把半角 `|` 替换为全角），非本计划笔误。但执行体通常读渲染表，属可规避的真实风险 → 见 MAJ-1。

## 2. 首轮 MAJOR 复核

| 项 | 结论 | 证据 |
|---|---|---|
| M1 接线只改 MD 模板 | **已修**（S3.files 含 `templates/json/task_plan.template.json` + `code-edit.template.json`，actions 明写"JSON 权威源 + MD 教学视图双写"，task_plan.md:202）；残留见 BLK-1 末句（VC3 未断言 code-edit JSON） | task_plan.md:202 |
| M2 通用性零写死无门 | **真源已修**：VC6 存在且 plan-state 命令为 ASCII ERE `! grep -rE "writing\|小说\|文章\|novel\|article" ...`，脚本实测 0 命中；替换为 `{{...}}` 不影响。渲染面风险见 MAJ-1 | task_plan.md:109；脚本 grep 无命中 |
| M3 产出示例退化为描述 | **已修**：OE1/OE2 `template` 字段均含 `{{...}}` 占位符（plan-state output_examples 实测 `'{{' in template` 均 True），OE2 example 为多行 frontmatter+流水线（357 字符）。残留 MINOR-2（OE1 示例缺 open_count 行） | plan-state output_examples |
| M4 根源覆盖表未登记 | **已修**：plan-state `root_causes=[RC1]`（process/defect/fix/vc 四字段齐全），渲染 :96-99/:226-229 呈现 | plan-state root_causes |
| M5 计划期门未翻转 | **已修**：B6/B8/B9/B12/B13/B14/B19/A1 均 `[x]`（task_plan.md:28-34,:55），侧车证据齐（.git-baseline.json / .spec-baseline.json PASS / route-receipts.jsonl / findings F-RCP F-DRIFT RF） | task_plan.md:28-34 |
| M6 模板残留 | **接受豁免**（见 §4） | 见下 |

## 3. M6 豁免裁定（按请求逐项核）

- 来源核实：重复的输出示例块（引用 `VC-2, VC-3`）与占位 `S1 / （A6） / 继承` 行，均出自 `skills/task-planner/templates/json/code-edit.template.json` 的 `sections`（`sec-s21` / `sec-s19`），planctl init 时整段复制进 `template_doc`；本计划未手写这些内容。**归属成立**。
- 机器影响实测：`bash check-plan-dispatch.sh plans/.../task_plan.md` → rc=0，仅输出 `SKIPPED` 提示（时长不可解析 / S3 输入 4 文件），未因占位 S1 行或重复块判违规；占位行位于 `## Phases 派发表骨架`（二级标题）下，不进入 `### Phase` 块扫描。**无门阻断**。
- 用户排除项核实：用户 R3 明确"不新增门/config 键/锚点/B 步骤"；改全局模板会波及全部 code-edit 计划，超出本任务范围。F-M6 已登记（findings.md:19，且入 plan-state findings）。
- 结论：**豁免成立**（记为已知模板债，后续单独立项处理，不计入本计划阻塞）。唯一保留：`VC-2/VC-3` 在教学示例块中出现，会误导读者以为是本计划 VC；建议未来模板清理时处理，不阻断本次。

## 4. 其余复核发现

### MAJOR
- **MAJ-1 渲染面命令损坏（可规避，建议修）**：VC6（:109）与 S6（:224）命令含半角 `|`，经 `_md_table` 变全角 `｜`（planctl_render.py:77-83）。若执行体照渲染表复制：VC6 变成单个字面量 `writing｜小说｜文章｜novel｜article`，`! grep -rE` 恒真（我在 /tmp 探针实测：全角版 rc=1 恒无命中，ASCII 版 rc=0 正常命中）——即**渲染面 VC6 是恒真断言**。真源（plan-state）为 ASCII 仍正确，故不升 BLOCKER；建议改用无管道形态：`! grep -cF -e writing -e 小说 -e 文章 -e novel -e article <file>`（grep -F 多 -e，不经 `|`）。
- **MAJ-2 Goal 单元表与 VC 脱节**：G3 verify 仍为 `selftest --case wiring-and-no-new-gate`（task_plan.md:80），而 S3.verify 已改 `wiring-dual-source`（:202）；G3 是终验证据锚，指向旧 case 会与实现不一致。G2（`writing-json-gap`）与 S4 一致，无问题。建议同步 G3。
- **MAJ-3 VC1 判据—命令不一致**：判据写"（SPEC-1/SPEC-2 口径对齐）"（:104），命令只 `test -f` + `py_compile`，不验 SPEC 基线；属虚假保证，建议判据去掉 SPEC 措辞或补 `grep -q skills/ AGENTS.md` 口径核对。
- **MAJ-4 VC2 证据落 tmp/**：`:105` 输出到 `tmp/alignment-realcase.json`，tmp 为易失区（项目 AGENTS.md §2.7 / Rule 100.8 精神：固化产物不落 tmp），审计复验时可能已消失；建议输出到 plan 目录（如 `plans/task-content-quality-contract-20261209/alignment-realcase.json`）或把关键行摘进本计划 findings。

### MINOR
- **MIN-1** VC5 单一 case `zero-open-assert`（:108），判据同时要求"零缺项放行"与"有缺项必须列出"两个方向；建议两个 case 或明确 case 内部双断言（脚本 `--check-open` 已支持双向，缺的是 selftest 覆盖声明）。
- **MIN-2** OE1 示例无 `open_count:` 行而其模板有（Rule 113.2 示例与模板字段集一致）。
- **MIN-3** S3 输入 4 文件超 `step_max_files(2)`（dispatch 门实测提示，不阻断）；建议拆 S3a（JSON 双源）/ S3b（MD+SKILL.md）或登记例外。
- **MIN-4** 执行已启动但簿记未跟上：`skills/alignment-task/` 于 20:31 后新建（`?? skills/alignment-task/`，SKILL.md + 299 行脚本 + `__pycache__`），而 plan-state 四 Phase 仍 `pending`、无 `[recheck]`/B10/B11 留痕。属执行侧纪律（Rule 19.7），不影响本计划文本判定，但进入 P1 前须补 phase 启动与验证留痕。
- **MIN-5** VC6 只约束 `alignment-task.py`，selftest 内 fixture 可合法包含 writing 字面（可接受，记录边界）。
- **MIN-6** 渲染产物大段模板占位（`工具选择`、`隔离决策`、`知识储备`、`调研` 表）仍为模板默认文本——同 M6 归属模板，随豁免一并处理。

## 5. 立场与总评

本轮实质修复是真实的：B2 从"case 名"变成可执行真数据回放且判别力经代码路径核实；B3 的阶段倒置、P4 空 VC、S6 真源命令均已纠正；M1-M5 逐项落地（含 root_causes、双写文件清单、{{}} 模板、计划期门）。M6 的来源与无门阻断均已实测，豁免请求成立，本审计不以 M6 阻塞。

仍未通过的唯一原因是 B1 的残留：VC3 把"本计划渲染产物"写成判据，但该子句在 S3 执行前即为真（4 处自引用命中），且因 render 读 template_doc 快照而在设计上无法由 S3 满足——这是本任务三次复发同型的"自满足/文本存在性"假绿。一条子句的修复成本极低（改 grep 目标或加探针渲染），但在它存在时不能声称"接线真生效"已被验证。

按要求"不迎合、不自报通过"：判定 **REJECTED**，只需闭合 BLK-1（并建议一并处理 MAJ-1/MAJ-2）即可进入第三轮。

## 6. 时效声明（审计期间并发执行的快照，供第三轮对齐）

本审计执行期间（约 20:31-20:36）另一执行体正在并发推进 S1/S2/S3，working tree 出现：`?? skills/alignment-task/`（SKILL.md + 299 行脚本）、`M skills/task-planner/SKILL.md`、`M templates/json/{task_plan,code-edit}.template.json`、`M templates/task_plan.md`。实测四处均已含 `alignment-report` 与 `alignment-task`（各 1 处），即 VC3 子句 1-3 在 working tree 层面即将可过。

对本判定的影响（逐条说明，避免误读）：
- 上文表格中"S3 未执行 → grep 0"是审计读取时点的事实（当时确为 0），非最终态；不改变任何结论。
- **BLK-1 不受影响**：子句 4 的自满足来自本计划渲染产物内的 VC3 行/OE1/OE2 文本，与模板是否已接线无关；且 render 读 `template_doc` 快照，S3 的模板改动不会回写本计划 `task_plan.md`。即使 S3 全部完成，子句 4 仍恒真而非验证。
- BLK-1 末句"code-edit.template.json 无断言"：S3 已实际接线该文件（working tree 命中 1），该缺口的性质是**断言缺失**而非**实现缺失**，仍建议 VC3 增一条针对性 grep。
- MIN-4（phase 未启动/留痕缺失）在并发执行下更需确认：进入 P1 后应补 `planctl` phase 启动与 `[recheck]`/B10/B11 证据，否则终验 B3 无从对账。
