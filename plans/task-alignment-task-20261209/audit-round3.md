# Plan Audit Round 3
verdict: REJECTED
status: ALIGNED
acceptance: R1→VC2/VC4/VC5（VC2 真数据回放已实跑，报告 26 条 open、其中 4 条直指 writing.template.json；VC5 机制 --check-open 在脚本内可执行）+ R2→VC1/VC3（VC3 四子句全部落在源码面且无自引用，当前 rc=0；VC1 补齐 AGENTS.md 口径断言但 CLAUDE.md 面仍缺，MIN-2）+ R3→VC3/VC6（VC6 改无管道形态，实测对脚本 rc=0、对含 writing 的探针可判负，MAJ-1 闭合）
checkpoint: 计划期/锁定后第三轮复核（plan-state.json 20:46:20，task_plan.md 20:46:21，.plan-attestation 20:46:54，plan_sha256=14a0ea9f50cca1…，与用户所述一致）
evidence: planctl get --section vcs（六条命令原文）；plan-state output_examples[OE1].example == [OE1].template（两者均含 {{…}}，292 字符）；task_plan.md:121-140（"完整示例"块即占位模板）；plans/task-alignment-task-20261209/alignment-realcase.json（base=d395dba21429=72b268e6^，changed_count=4，open_count=26，issues O23-O26 指向 writing.template.json 缺 G1/G5/Q4/CHANGES_REQUESTED）；skills/task-planner/scripts/attest-plan.sh:347-386（示例门只拒空/占位词，不识别 {{…}}）；CLAUDE.md 含 "skills/" 7 处（SPEC-2 面存在）；git status（仅 4 个 skill 文件 M + 新 skill ?? + plans/docs ??，无 config/门文件改动）
findings_written: audit-round3.md
blockers: BLK-1 OE1「完整示例」退化为占位模板（example 字段与 template 字节等同，表格数据行为 {{file}}/{{literal}}… 非真实数据），违反 Rule 113.2「示例须自包含可查看、表格须有表头+≥1 行真实数据」与项目 AGENTS.md §2.5「产出示例实物」P0；attest 示例门对 {{…}} 盲视（attest-plan.sh:371-380）故未拦——属未见报的假绿
confidence: high
结论: 第二轮 4 条 BLOCKER/MAJOR 与 BLK-1 已真闭合（逐条 planctl 真源+实跑验证），M6 豁免沿用；但第三轮补 open_count 时把 OE1 的具体示例替换成了占位模板，示例实物缺失，故不通过；把 OE1.example 换回具体实跑片段即可重审。

---

## 0. 复核方法与真源口径

按要求**不读渲染 MD 作结论依据**，全部取自 `planctl get` / plan-state.json / 实跑产物：

| 动作 | 输出 |
|---|---|
| `planctl.py get --section vcs` | 六条 VC 命令原文（见 §1） |
| `planctl.py get --section goals --fields id,verify` | G3 = `... --case wiring-dual-source` |
| `planctl.py get --section s_units --fields id,files,verify` | S3 四文件双写 / verify=wiring-dual-source；S6 verify=ASCII `git log -1 --format=%s | grep -q alignment-task` |
| `planctl.py get --section output_examples` | OE1 example==template（占位）；OE2 example 具体、template 占位 |
| `planctl.py validate` | VALIDATE PASS |
| `planctl.py check vc-nonvacuous` | PASS「6 条 VC 命令均有判定力」 |
| `planctl.py check rvc` | PASS「R=3 VC=6 双向覆盖完整」 |
| `planctl.py check evidence` | PASS，0 合格 / 6 空证据 SKIP（VC 尚未执行，正常） |
| `planctl.py check audit` | FAIL「末轮 R1 verdict=REJECTED（须为通过态）」——系账本未含第 2 轮记录，见 MIN-3 |
| `bash check-plan-dispatch.sh task_plan.md` | rc=0（仅 SKIPPED 时长/输入提示） |
| `grep -cF` ALIGN 四锚于 SKILL.md | 修改完成后强制对齐=1、关联面四族+部署位+引用面=2、终验强制对齐=1、对齐核查=2 → 四锚齐备未删 |
| VC3 四子句实跑 | rc=0 PASS（四文件各含 alignment-report/alignment-task） |
| VC6 实跑 + 判别探针 | 脚本 rc=0；`/tmp` 探针含 writing 时 `! grep -cF` 判负 → 有判别力 |
| `git rev-parse 72b268e6^` | d395dba214299b1edb605df78d7830f3df03f84c（与 realcase base 一致） |

## 1. 逐项闭合确认

| 项 | 判定 | 证据 |
|---|---|---|
| **BLK-1**（VC3 自满足子句） | **已闭合** | 真源 VC3.command = `grep -qF alignment-task SKILL.md && grep -qF alignment-report json/task_plan.template.json && grep -qF alignment-report json/code-edit.template.json && grep -qF alignment-report templates/task_plan.md`；`plans/` 自引用已消失（程序校验 `has plans/ self-ref: False`）；四子句实跑 rc=0，且 S3 前四处均为 0 命中 → 非恒真 |
| **MAJ-1**（VC6 渲染面恒真） | **已闭合** | VC6.command = `! grep -cF -e writing -e 小说 -e 文章 -e novel -e article skills/alignment-task/scripts/alignment-task.py`，无半角/全角管道；脚本实测 0 命中 rc=0；含 writing 的探针实测可判负 |
| **MAJ-2**（G3 与 S3 脱节） | **已闭合** | goals[G3].verify = `bash skills/alignment-task/scripts/selftest-alignment-task.sh --case wiring-dual-source`，与 s_units[S3].verify 一致 |
| **MAJ-3**（VC1 判据无命令） | **部分闭合** | VC1.command 追加 `grep -qF skills/ AGENTS.md` → SPEC-1 有对应命令；但 SPEC-2 面 CLAUDE.md 亦含 "skills/" 7 处而命令未覆盖 → 见 MIN-2 |
| **MAJ-4**（VC2 证据落 tmp） | **已闭合且已实证** | VC2.output 改为 `plans/task-alignment-task-20261209/alignment-realcase.json`；实跑产物存在（7464 B，20:47），base=d395dba21429=72b268e6^，changed_count=4，open_count=26，issues O23-O26 = `writing.template.json / reference — 配对权威源缺锚 G1|G5|Q4|CHANGES_REQUESTED`；VC2 的 grep 在该产物上 rc=0 → 判别性被真实数据证明 |
| **MIN-2**（OE1 补 open_count） | **未正确闭合（新缺陷）** | open_count 行确实补上了，但 example 字段被整体替换为占位模板：`example == template`（字节等同，均含 {{…}}），task_plan.md:121-140「完整示例」块与「可复用模板」块一模一样 → 见 BLK-1 |
| **MIN-3**（S3 四输入例外） | **已闭合** | findings F-AUD2 已登记（round2 响应一并记录）；dispatch 门 rc=0 不阻断 |
| **M6**（模板固有残留） | **沿用豁免** | 第二轮已核实来源=code-edit.template.json 的 template_doc；check-plan-dispatch rc=0；按用户范围排除不改全局模板 |

## 2. 唯一阻塞：OE1 示例退化为占位模板

事实链：
1. 真源 `plan-state.json → output_examples[OE1]`：`example` 与 `template` **字节等同**，内容为 `# 对齐任务报告 · {{task_id}} … | {{file}} | {{literal}} | … | {{open|closed}} | … open_count: {{n}}`（292 字符）。
2. 渲染面 task_plan.md:117-136 同形：标题写「完整示例（可直接查看）」，正文却是占位符；紧随其后的「可复用模板（占位符版）」逐字相同。
3. 判据：Rule 113.2 要求「示例必须自包含可查看（表格须有表头 + ≥1 行数据）」；当前表格唯一数据行是 `{{file}} …`，不构成数据。项目 AGENTS.md §2.5 为 P0 级强制（"无实物 = 计划不合格"），OE1 正是本任务主交付物 alignment-report 的示例。
4. 为何未被门拦：attest 的示例门（attest-plan.sh:367-380）只判空字符串与 TBD/同上/略/待补充 等占位词，`{{…}}` 不在词表内 → 门放行。这是一处**门盲区**，与本任务要消灭的假绿同族；本轮不要求改门（超出用户排除项），但计划侧必须提供真实示例。

可执行修法（无需改门）：把 OE1.example 换回具体实例，现有真实产物即可直接取材——`plans/task-alignment-task-20261209/alignment-realcase.md` 的表头 + 前 3 行数据 + 缺项清单前 3 条 + `open_count: 26`，例如：

```
# 对齐任务报告 · task-content-quality-contract-20261209
- 基线: `d395dba21429`
- 变更集: 4 文件
- open_count: **26**
| 文件 | 字面面 | 引用面 | 部署镜像面 | 断言面 | 状态 |
| skills/task-planner/templates/variant/writing-type.md | ✓ | ✓ | ✗ 部署位内容漂移 | ✓ | open |
缺项清单:
- [O24] skills/task-planner/templates/json/writing.template.json / reference — 配对权威源缺锚 G1（源=…/writing-type.md） → open
```

（注意模板里 `{{open|closed}}` 落在表格单元格内，若 `|` 被替换为字面 or 分支再做表格解析会撑列；建议占位改为 `{{status}}`，避免表内竖线。）

## 3. 次生问题（不单独阻塞，建议同轮修）

- **MIN-1｜VC3 判据文字仍过时**：criterion 仍写「JSON 权威源+MD 教学视图+**本计划渲染产物**三面」，而命令已改为四个源码面、不含本计划渲染产物（truth 源原文可见）。判据与命令不一致，属上一轮 MAJ-3 同型（文字承诺未兑现），建议改为「SKILL.md 调用句 + 三个模板权威源」。
- **MIN-2｜VC1 漏 SPEC-2**：CLAUDE.md 含 `skills/` 7 处，SPEC-2 判据要求"声明则须同步"，VC1.command 仅 `grep -qF skills/ AGENTS.md`。建议补 `&& grep -qF skills/ CLAUDE.md` 或在 VC1 判据中显式写"SPEC-2 仅留证"。
- **MIN-3｜审计账本缺第 2 轮**：plan-state `audits` 仅 round 1（artifact_sha256=6df9713b…），progress.md 审计轮次表也只有第 1 行；第 2 轮 REJECTED 只见于 audit-round2.md 与 findings F-AUD2。`planctl check audit` 因此报「末轮 verdict=REJECTED」——即使本轮通过也需先 `planctl audit-add` 补记第 2 轮与本轮，否则终验该门不会翻绿。
- **MIN-4｜OE1 模板竖线占位**：`{{open|closed}}` / `{{open|fixed|waived}}` 内的 `|` 在表格行中会撑列（模板作为表内单元格时），建议改 `{{status}}`。
- **MIN-5｜VC 证据尚未落盘**：6 条 VC 全 pending、evidence 空（check evidence SKIP 6），属执行期正常，但进入 Phase 1 后须按 B1/B10/B11 留痕，否则终验 B3 无法对账。

## 4. 范围与用户原话（drift 判定）

- **ALIGNED**：本轮改动只触及 `skills/task-planner/SKILL.md` 一句调用句、三个模板各一行、新增 `skills/alignment-task/`；`git status` 无 `config.json` / `builtin-steps.tsv` / `gate-schedule.tsv` / `cc-main-gates.sh` 改动 → R3「不新增机器门/config 键/锚点/B 步骤」保持；ALIGN 四锚计数全部 ≥1，未被新句顶掉。
- 用户原话（user-session-log.md:45）「必须进行对齐」→ 执行面已有 `Skill("alignment-task")` 调用句（SKILL.md 第 3 条）+ 脚本 `--check-open` 机制 + 真数据回放证据，方向未漂移。
- M6 豁免沿用第二轮结论（模板固有、非本计划手写、无门阻断）。

## 5. 总评

第二轮 4 条 MAJOR 与唯一 BLOCKER 已**真闭合**，且本轮首次拿到可审计的实跑证据：真实回放抓到 `writing.template.json` 缺 G1/G5/Q4，open_count=26，证明"能抓改一半"不再是声明而是产物。唯一未过的是 MIN-2 的连带回归——补 `open_count` 时把 OE1 的具体示例整体替换为占位模板，使主交付物的"完整示例"变成与模板逐字相同的空壳；attest 示例门对 `{{…}}` 盲视，所以机器全绿而实物缺失，正是本项目最忌讳的假绿形态。

按"不迎合、不自报通过"：本轮判 **REJECTED**。只需把 OE1.example 换成具体实跑片段（素材现成：alignment-realcase.md），并顺手修 MIN-1/MIN-2/MIN-3 三条文字与账本项，即可进入第四轮。
