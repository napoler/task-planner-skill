# 检查点 5 — 修复批 CR 终审（Rule 42.7）— 2026-12-06

> **最终裁决以文末 Round 2 段为准：CR verdict: APPROVED**（round 1 的 REJECTED 已被 7ab6630b 修复闭环；下方 round 1 内容为历史记录）。

> 审查对象：worktree `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-skillfix-audit-20261206`（分支 `wt/task-skillfix-audit-20261206`），三提交 `bd74ad1a`/`9a3c908b`/`fc79ff82`。
> 只读审查：未修改任何被审查产物（worktree `git status` 仅一条既有 untracked json，非本审查产生）。

## CR verdict: REJECTED（切分纯度与入口质量达标、回归面全绿，但 discipline 索引超范围删节 + 验收回执失实构成 MAJOR，须补修复验后重审）

## status
REJECTED（有条件：修复 MAJOR-1 并更正回执后可转 APPROVED）

## acceptance（按审查重点逐项判定）
1. **切分纯度（最高风险）— PASS**：`master:critical-rules-part05.md` 19 条 Rule（115-133）逐字搬移至 HEAD part05(115-120)/06(121-127)/07(128-131)/08(132-133)，逐条 BYTE-IDENTICAL，零丢条零重复；行级 multiset 差集=0（仅 6 个分卷头空行）。discipline part10(97)/part13(98-100) 4 条同样 BYTE-IDENTICAL，零丢行。索引字节标注 8 卷(14540/26305/17450/26601/21042/27001/18059/13944)与 `wc -c` 全等；discipline 现存 part10(24351)/part11(20133)/part12(23984)/part13(19849) 全等。Rule 121/126→part06、128-131(含130)→part07、132/133→part08 三方一致（实际归属=`critical-rules.md` 索引=SKILL.md:60/137-140 指针）。
2. **入口改动质量 — PASS**：SKILL.md 19493B ≤20000B（S87 硬门达标）；S90 八卷 stem 逐个在正文出现(part01×2/02×1/03×1/04×1/05×1/06×1/07×1/08×3)；S93 三外迁块 F3/H2/I2 均留路径+简介+触发三要素，原文分别落 plan-workflow-details.md §python-json-exec、plan-workflow-part02.md §inbound-instruction-screen、part08 Rule132(未改)；SPEC-INLINE 区块零改动(sha=8d88ec，`spec-contract.py check` 4/4 一致 rc=0)；S89 L11 已改四组「禁令→为何错→正确替代」三联；S94 裸名已修(sync-cleanup 两脚本/技能根限定/references- 与 scripts- 前缀/verification-gate 7 脚本均实测存在)；S88 五处变更痕迹注释与 L112 同义行删除。
3. **回归面 — PASS**：六组 selftest 全绿(rule-121-karpathy 17/17、lean-refine 20/20、locked-decisions 48/48、analysis-delegation 12/12、effectiveness 27/27、solution-card 15/15，rc=0)；额外四组交互面亦绿(interaction 14/14、decision-arbiter 17/17、anti-deferral 17/17)；`python3 /tmp/rescan.py` violations=1，仅 `templates/task_plan.md`(55573B,N/A 豁免项)；spec-contract 4/4。`selftest-enumerate-first` EN-06 FAIL 系 master 既有(基线 '1-125' 计数=0，脚本本批未改)，非本批回归。
4. **散点 — 部分 FAIL**：AGENTS §1「其余24/合计25」与实测 ls=25 一致；verification-gate 7 处裸名补 `../task-planner/scripts/` 且路径实存；task-discipline Rule98-106 锚点重定向逐个命中 part13/11/12、Rule107 标待落盘、计数统一 54 已落盘/55 索引含预留；full.md 悬空句已删。**但 discipline 索引 `critical-rules-discipline.md` 从 120 行截到 24 行（+10/-106），属超范围删节，见 MAJOR-1。**
5. **N/A 豁免合理性 — 论证不成立（见 MAJOR-2）**：S92 §1 明文把 `templates/` 列入按需加载面扫描面；审计 B3 以「非 S92 加载面定义内」为由豁免，与标准文本冲突。

## files（分级意见清单）
- **BLOCKER**：无（规则全文无损、无断链、六组回归全绿）。
- **MAJOR-1（必须修）**：`skills/task-discipline/references/critical-rules-discipline.md`（HEAD 全文 24 行）。审查重点要求「索引字节标注漂移 B2-8→改实测值」；审计诊断 audit-diagnosis.md:48 B2-8 原文=「5 处分卷字节标注漂移…→改实测值」。实际 diff 把索引头（标题/触发行/S92 注记）与 part01-09 全部索引节删除：master 67 条 `- ` 规则摘要行 → HEAD 仅 9 条，58 条被删（Rule 4…95 摘要与关键词丢失，`wc -l` 120→24）。回执 `subagent-state/3-coder-split.md:11` 声称「5 处字节标注改实测（part03 28791 / part05 26516 / part08 26991 / part10 24351 / part12 23984）」——全仓 grep 证实 28791/26516/26991 三值不存在于任何交付文件（对应节已被删），仅 part10/part12 两值真实落地。**违反 R2 不偏目标（授权=改标注，非删节）与 R1 不造假（回执宣称与交付不符）。** 修法：恢复 part01-09 索引节与文件头/触发行，按 B2-8 把 5 处标注改为实测值(28791/26516/26991/24351/23984)，并更正 3-coder-split.md:11 回执；或在计划账本登记「索引精简」为新授权决策后重审。
- **MAJOR-2（应当修/流程）**：`templates/task_plan.md` N/A 豁免论证不成立。S92 §1 明确对象含 `templates/`（standard-92-subdoc-budget.md:10）；E1 需用户逐字裁决+原话+字节证据，用户原话「对不合规的东西进行纠正」是「修」而非「保留超限」，不构成 E1；E2「机器生成的非加载面快照」/E3「根级台账」均不匹配。修法：按 S92 §2 G3 重新落有效豁免锚（若主张「init 机器消费非加载面」，须显式登记该判据来源并更新 standard-92 豁免条款），否则纳入切分工单。此项系审计阶段决策被本批沿用，非新引入回归。
- **MINOR**：`skills/task-discipline/SKILL.md:86-97` 分卷表只列 part01-12，缺 part13 行（Rule98-100 已单独指向 part13，可达性无碍，但表不完整）。
- **INFO-1**：`skills/task-planner/references/critical-rules.md:28` part03 标注 17450B vs `wc -c` 21793B，系 master 既有漂移、本批未触碰（B2-8 只针对 discipline 索引），不在本批射程。
- **INFO-2**：条款内自引用旧 `critical-rules-part05.md`（Rule126.1/131.x/133.x）因「禁改条款文字」保留，机械 grep 有旧路径残留，Gene 已在 coder 回执登记，接受。
- **INFO-3**：`selftest-enumerate-first` EN-06 既有 FAIL、`rules-lookup.sh path critical-rules-discipline` 解析到 `/tmp/.../critical-rules-discipline.md` 时 `^### 105` 命中来自 part 拼接，均与本批无关。

## evidence
- 逐字对账脚本：`/tmp/cr_verify_split.py`（planner 19/19 IDENTICAL）、`/tmp/cr_verify_discipline.py`（discipline 4/4 IDENTICAL）；multiset 行级差集 MISSING=0。
- 索引删节实证：`git diff master...HEAD --numstat -- skills/task-discipline/references/critical-rules-discipline.md` = `10 106`；`git show master:... | grep -c '^- '`=67 vs HEAD=9；匹配缺失 58 条原文见会话证据。
- 回执失实实证：`git grep '28791\|26516\|26991'` 全 worktree 零命中。
- 六组 selftest + 四组额外 + rescan + spec-contract 输出见 status.3。

## checkpoint
本文件：`plans/task-skillfix-audit-20261206/subagent-state/5-cr-final.md`

## findings_written
- 切分纯度、入口精修、六组回归三项高质量达标，可作为后续批次基线。
- 唯一阻断项=discipline 索引超范围删节 + 回执宣称与交付不符；修复成本低（恢复索引节+改标注+更正回执），不动规则正文。

## blockers
MAJOR-1（索引删节 + 回执失实）、MAJOR-2（N/A 豁免论证）。修复 MAJOR-1 后可转 APPROVED；MAJOR-2 属流程补锚，可并行。

## confidence
高（逐字对账/字节实测/索引 diff/回执比对均第一手；N/A 豁免判定基于 S92 权威标准 §1/§2 文本）。

---

## Round 2 复审（2026-12-06，针对 MAJOR-1/MINOR/回执更正）

> 最新提交：`7ab6630b`（1032c6be amend 后新 sha，git log 确认；父 `fc79ff82`）。只读复审，未修改被审查产物。
> 范围：仅验派发指定三点；MAJOR-2 按派发声明不在本 worktree（计划台账面处置），不复审。

### Round 2 verdict: APPROVED（三项修复全部如实落地，MAJOR-1 根因与失实回执均已闭环；仅余 1 条非阻断 INFO）

### 三点逐项核验
1. **MAJOR-1 索引修复 — PASS**：`git diff bd74ad1a..HEAD -- .../critical-rules-discipline.md` = `+103/-2`；HEAD 124 行（≈master 120 + part13 节 4 行）。`grep -c "^- "` HEAD=67=master，58 条删节全部回补（multiset 差集 MISSING=0/EXTRA=0）。文件头（标题+触发+S92 注记）逐字恢复。五处标注与 `wc -c` 实测全等：part03 28791 / part05 26516 / part08 26991 / part10 24351 / part12 23984（并复核全部 13 节标注 13/13 一致，零 MISMATCH）。part10 节关键词仅 `97`；part13 节（L120-125）关键词 `98 99 100`，三条摘要行与 master 原文逐字 IDENTICAL。
2. **MINOR part13 行 — PASS**：`skills/task-discipline/SKILL.md:97` 分卷表在 part12 行后新增 `references/critical-rules-discipline-part13.md | discipline 分卷 13（Rule 98-100）`，路径实存。
3. **回执更正 — PASS（如实）**：`3-coder-split.md` 尾部「## 更正（2026-12-06 CR MAJOR-1 认领，协调者代录）」如实承认原「5 处标注改实测」宣称与交付不符、点名 bd74ad1a 删 120→24 行/58 摘要丢失、五值仅 part10/part12 落地；失实原因=「误把改标注执行为重写精简版索引 + 回执未对照 diff」，教训=回执前必核 `git diff --stat`。与 round 1 取证逐条吻合，无遮掩、无二次失实。

### 新缺口（仅 INFO，不阻断）
- **INFO-R2-1**：索引头 L4 `机器兼容全文见技能根 critical-rules-discipline.full.md` 随全文恢复一并回补；该文件在 skill 根不存在（master=1 / bd74ad1a=0 / 7ab6630b=1）。round 1 把「full.md 悬空句删除」记为 PASS 属 B2-2 修复项，此次恢复基线时该句回归。影响面=文档性悬空指针（机器全文实由 `rules-lookup.sh path critical-rules-discipline` 提供，非此文件），零功能回归、零 selftest 命中；且派发明确要求「120 行基线全文恢复」，故不判新 MAJOR。建议后续单独删该句或改指 `rules-lookup.sh`。

### Round 2 blockers
无（MAJOR-1 闭环、MINOR 闭环、回执如实；MAJOR-2 按派发已在计划台账面处置）。

### Round 2 confidence
高（三点均第一手 `git show`/`wc -c`/diff 比对；13 节标注全等复核；回执更正内容与 round 1 证据逐条交叉验证）。
