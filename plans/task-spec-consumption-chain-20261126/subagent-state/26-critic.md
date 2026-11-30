# 26-critic — P1-P6 交付与一致性挑刺审查（critic / 宿主降级 general-purpose 承载，只读）

- 时间：2026-11-26
- PLAN：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126`
- WT：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`（HEAD 86f805bd，38 modified + 2 untracked，1156 insertions / 54 deletions）
- 依据：原话锚 `user-session-log.md:42-68`；`plan-brief.md` §2/§3；`task_plan.md`、`findings.md`、`progress.md`、`plan-state.json`（T-MR/E1-E3）、`subagent-state/01-25`、`evidence/`；WT 全量 `git diff` + 关键文件抽查。
- 结论：**NOT APPROVED（4C / 4I / 2W）**。P1-P6 的机制主体已落地，但存在 1 处会让合规回执被机器门误杀的硬冲突、2 处可绕过面、1 组证据链缺口；P6/P7 在权威态仍 pending。

## 一、目标对齐与十条根因缺口覆盖

#1 要的是「技能层彻底解决规范不消费 → 直接给可用产出」。已批准链 init 注入→spec-scan→CLI 登记→attest 拒锁→B19→spec-brief 派发→终验核验表，十条缺口逐条对照：

| # | 缺口 | 交付 | 判定 |
|---|---|---|---|
| 1 | 基线不在 attest 硬门 | `attest-plan.sh` 四锚后 shell-out spec 门 | 有 |
| 2 | 创作模板无基线锚 | 5 个 JSON 模板 + init 锚 C 兜底 | 有 |
| 3 | mini 禁止规范区块 | C 锚 mini 不豁免、SPEC-GATE 全档 | 有 |
| 4 | init tier/模板错配 | 轻量档覆盖条件化 + JSON tier 同源 | 有 |
| 5 | 反向错配仅 warn | `check-tier-consistency.sh` 硬错 | 有 |
| 6 | 项目级 *-type.md 拒收 | `check-template-type.sh` 白名单 | 有 |
| 7 | 四环纯文本、dispatch/check-complete 零引用 | check-complete SPEC-GATE 有；dispatch 侧仍纯文本（红线禁改 check-dispatch.sh） | 部分（见 C1/I1） |
| 8 | B1-B18 无规范消费项 | B19 三侧车证据串 | 有 |
| 9 | 粒度未填 SKIPPED | JSON 原生计划改违规 | 有 |
| 10 | plan-writer/回执/验收无必检 | prompt 正文 + 模板 + 条款已补，但 8+1 回执与既有校验器冲突 | 部分（见 C1） |

## 二、红线复核

- `git diff` 全量（含两个未跟踪脚本）新增行中：`check-dispatch.sh`、`~/.zcode/cli/config.json`、`StoryLab` 路径、新 hook 注册 **零命中**；`check-dispatch.sh` 未在变更清单。
- `zcode-userpromptsubmit.sh` 仅改既有回放块内容，未新增/注册 hook。
- `plan-writer.md` 仅 prompt 正文两行；各 `SKILL.md`/agent 的 frontmatter（model/allowed-tools/description）**未动**；31 个 MD variant 未动。红线 **PASS**。

## 三、回归诚实性

- `/mnt/data/dev/task-planner-skill/tmp/spec-chain-final-regression.out`：mtime 04:51:21，111 条 `[run]` 行，末行 `Total: 111 PASS=111 FAIL=0 (run=111 reused=0)` + `exit=0`，无 `Failed:` 行；抽查正反面行内容自洽。
- `/mnt/data/dev/task-planner-skill/tmp/spec-chain-baseline-selftest.out`：`Total: 110 PASS=110 FAIL=0`。脚本集 diff 仅新增 `selftest-spec-baseline`，两侧 FAIL 集合均为空 → **「零新增 FAIL」口径实质成立**。
- 但 VC-5 判据命令要求的 `master-fail-set.txt` / `after-fail-set.txt` 不存在（见 C4），故证据形式不可执行。

## 四、VC 证据与 VC-7

| VC | 在案情况 |
|---|---|
| VC-1/VC-2 | 24-verifier.md:13-14 机械复跑 PASS；后续 25-regression-fix 22/22，证据只在检查点 |
| VC-3 | `evidence/vc3-attest-reject.txt` 04:21 重建，覆盖 C1/C2 与反向错配；「VC 全计数」「S3 粒度未填」两腿仍无原始输出 |
| VC-4 | `evidence/vc4-release-and-incomplete.txt` 仅 3 行指针；spec-brief→dispatch 逐字一致腿无在案证据；SHA 记录过期（I4） |
| VC-5 | Verifier BLOCKER-1 已由 A 段修复并全量复跑，结果可信；判据命令仍引用不存在的 fail-set 文件 |
| VC-6 | dry-run 命中四文件在案；原 `test -z` 判据与原话裁决口径冲突（24-verifier.md:18-19,29） |
| VC-7 | 24-verifier.md:19,31 标 N/A 待部署，**如实**；`task_plan.md:47` P7 pending 一致；但计划批准含部署，端点尚未生效（W2） |
| 7 个 `subagent-state/evidence/VC-*.md:1` | 全部仍是 106 字节计划期占位「待执行期回填」 |

## 五、挑刺发现（≤10）

### C1 8+1 回执契约与既有返回校验器硬冲突（合规回执必被误杀）
- 路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/templates/subagent_dispatch.md:83,94`；`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-dispatch/references/critical-rules-dispatch.md:58,66,237`；`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-dispatch/scripts/check-subagent-return.sh:24,35-45`。
- 事实：模板与条款要求 `spec_receipt` 作为第 9 字段**写在 confidence 之后**且「8 字段之后不得有任何内容」；但校验器 `FIELDS` 只认 8 字段（:24）、判据二把 `spec_receipt` 列为契约外字段（:35-37）、判据三禁止 confidence 后任何非空非围栏行（:38-45）。同时满足新模板与通过 `check-subagent-return.sh` **不可能**；全量 111/111 未覆盖此交叉（脚本内零 `spec_receipt` 命中）。另 `templates/verification.md:38` 还写“8 字段之后不得附加”，自相矛盾。
- 影响：#10「派发回执逐条消费清单」机器面断裂；子代理按新模板返回即 VIOLATION，主进程会打回重报。
- 修法：同步升级 `check-subagent-return.sh` 白名单与块尾判据（条件字段合法位置需明确），并补 selftest；或把 spec_receipt 移到 8 字段之前并改「块尾」口径。

### C2 终验四项漏检「证据锚非空」
- 路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh:176-191,247-255`；`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/plan-brief.md:52,111-112`。
- 事实：批准规格 §4.4 明确终验需「每 SPEC 一行 / 观测非空 / **证据锚非空** / 结论 PASS」，§4.2 表格第 5 列为证据锚；`extract_final_rows()` 只抽 `id/obs/concl`（:184），把 c[6] 证据锚丢弃，F3 只查 obs（:247-250）、F4 只查 concl（:251-255）。
- 影响：任意 SPEC 行证据锚留空、观测填任意非空文本 + PASS 即过终验门并写 `.spec-final.json`；「规范未逐条验真不得完成」被架空。
- 修法：抽取 c[6] 并加 F3b（非空非占位），补负例 selftest。

### C3 零 SPEC SKIP 与计划期 C1 不自洽，留有整链绕过面
- 路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh:222-228,265-267,305-310,347-375`；`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/attest-plan.sh:350-355`；`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/plan-brief.md:42`。
- 事实：C1 只查「## …规范基线」标题在位（:265-267），C5 只校验 `SPEC-*` 行的判定式（:305-310），`none-justified` 哨兵行的理由从不被校验；C7 四槽仅内容类模板/指定执行体命中时才查（:347-375），C8 对全主进程 S-unit 空转。于是「有标题+有扫描回执+零 SPEC+none-justified 空理由」可过计划门；`--final` 见 `n_spec=0` 直接写 `status=PASS,spec=0` 并 rc=0（:222-228），B19 随之输出 `final=PASS(0/0)`（`sync-todos.sh:403-407`）。叠加 `--skip-spec-gate`（attest-plan.sh:350-355，仅 WARN）可锁定→终验全程零基线通过，违反不变量「无规范基线 = 计划无效（l0-lite 除外）」。`selftest-spec-baseline.sh:290-323` 已把该 SKIP 固化为 PASS 正例，当前测试无法发现。
- 修法：C1 要求至少 1 条 SPEC 或 `none-justified`+非空理由+SCAN n=0 的双重证据；final SKIP 需绑定计划期 sidecar 且禁止 skip_spec 锁定的计划走 SKIP；补「none-justified 空理由」负例。

### C4 VC 证据链未闭环，多个 Verify command 按字面不可执行
- 路径：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/task_plan.md:63-69`；`.../subagent-state/evidence/VC-1.md:1` 至 `VC-7.md:1`；`.../subagent-state/24-verifier.md:15-19,25-29`；`.../plan-state.json:1859`（T-MR PASS）。
- 事实：7 个 VC 证据文件仍是「待执行期回填」占位；VC-3/4/5/6/7 命令引用的 `$PLAN/tmp/forensics/task-spec-consumption-chain-20261126/{fixture-accident,attest-reject.log,fixture-fixed,fixture-no-final,spec-brief-block.txt,dispatch-receipt-block.txt,master-fail-set.txt,after-fail-set.txt,storylab-dryrun.txt,deploy-diff-before.txt,deploy-diff-after.txt}` 所在目录**整体不存在**（`$PLAN/tmp` 未创建）；VC-6 的 `test -z "$(git -C /mnt/data/dev/StoryLab status --short)"` 在 744 行既有脏态下必 FAIL（24-verifier.md:18-19）。T-MR 仍标 PASS，但 Verifier BLOCKER-2 的三腿（VC 全计数/S3 粒度未填/spec-brief→回执逐字一致）无在案证据，属部分假绿。
- 影响：即便 P6 代码全绿，VC 门无法按契约复验，不能进入 COMPLETE。
- 修法：把复演原始输出落到 `$PLAN/evidence/`（现已有 vc3 一份），把 VC 命令改为指向实际证据；VC-6 改为「本次变更路径∩StoryLab=0 + dry-run 前后指纹不变」口径并回填 plan-state；T-MR 改 partial 或补齐后再 PASS。

### I1 派发环机器绑定仍缺（缺口 #7 只做了一半）
- 路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/templates/subagent_dispatch.md:48,94`；`.../skills/task-dispatch/references/critical-rules-dispatch.md:66`；`.../skills/task-planner/scripts/check-dispatch.sh`（零 spec 命中，红线禁改）。
- 「由 spec-brief 原样粘贴」只是文本契约；check-dispatch.sh 与派发期机器门不校验携带块存在/完整。理解红线约束下不可改该文件，但应在交付报告明确 #7 为部分交付，不得写成全链机器可核验。

### I2 内容类判定词表偏窄，小说创作可绕过四槽 C7
- 路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh:19-21,347-357`。
- `CONTENT_EXECUTORS='script-writer|script-auditor|storyboard-reviewer|general-writer'`；事故计划确实用 `script-writer`（可命中），但创作任务常见 `general-purpose`/`executor`/`Code Assistant` 不命中；若同时用 rule-enhancement 等非内容模板，四槽（命名/节奏/语言/参考对应）整段不检查，恰是 #1 原话的核心痛点。

### I3 verification.md 模板给出不存在的 CLI 用法
- 路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/templates/verification.md:38`；`.../scripts/check-complete.sh:16`。
- 模板写「终验 `check-complete.sh --final` 的 SPEC-GATE」；该脚本 `PLAN_FILE="${1:-task_plan.md}"`，把 `--final` 当文件路径会 exit 2。正确写法是 `check-complete.sh <plan-dir>/task_plan.md`（内部已 shell-out `--final`），或对 check-spec-baseline.sh 直接传 `--final`。

### I4 放行 SHA 与簿记滞后
- 路径：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/plan-state.json:1859`；`.../evidence/vc4-release-and-incomplete.txt:2`；`.../.plan-attestation:1`；`.../task_plan.md:46-47`；`.../progress.md:92-102`。
- 现锁 `plan_sha256=dc7e999f…`（04:52，与当前 task_plan.md 实测一致，E3 的哈希失配已修复），但 T-MR 仍写 `SHA ef86e453`，vc4 指针承诺「最终重锁后追加新 SHA」未兑现；P6/P7 与 VC-1..7 在权威态仍 pending、progress.md Phase 6 空，与 25-regression-fix 04:52 的实际完成度不一致，易被误读为已完成或未完成两种相反结论。

### W1 B19 文案与零 SPEC 语义冲突
- 路径：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/sync-todos.sh:41,402-407,607`。
- --help 与 subject 仍写「计数非零」，实现已改 `>=0` 以兼容 `final=PASS(0/0)`；语义合法但文案误导，且与 C3 的绕过面叠加。

### W2 VC-7 N/A 如实，但部署未发生＝对 #1 的端点交付尚未生效
- 路径：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/subagent-state/24-verifier.md:19,31`；`.../plan-brief.md:95-96`；`.../task_plan.md:47`。
- Verifier 实测两部署位 `check-spec-baseline.sh` ABSENT，标 N/A 待部署，**无虚报**；但计划批准含部署，P7 未执行，StoryLab/其他会话仍加载旧版技能，用户 #1 的「技能层彻底解决」在端点尚未兑现。此项不计 C（部署属 P7 白名单主进程动作）。

## 六、正面结论（不作为发现）

- `attest-plan.sh:350-377` 的 `--skip-spec-gate` 只是逃生口；`check-complete.sh:1124-1170` 的 SPEC-GATE **不读该 flag、无 skip 参数**，`--final` 在跳过计划门后仍生效——此路径本身无绕过（绕过来自 C3 的零 SPEC 语义）。
- 全量 111/111 与 master 110/110 的输出文件 mtime/内容/脚本集合抽查一致，零新增 FAIL 口径实质成立。
- 红线（check-dispatch / cli-config / hook 注册 / StoryLab 路径 / frontmatter）全量 diff 零命中。

## 七、八字段返回

- **status**：reviewed-not-approved（4C / 4I / 2W）
- **acceptance**：P1-P5 实质落地且红线 PASS；P6 代码回归 111/111 可信，但 C1-C4 未修前不得判 VC PASS/COMPLETE
- **files**：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/subagent-state/26-critic.md`（唯一写入）
- **evidence**：PLAN 的 task_plan/findings/progress/plan-state、evidence/、subagent-state/01-25；WT 全量 git diff；`/mnt/data/dev/task-planner-skill/tmp/spec-chain-{baseline-selftest,final-regression}.out`
- **checkpoint**：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/subagent-state/26-critic.md`
- **findings_written**：yes — 本检查点（派生视图禁手工 Edit，未改 task_plan/findings/progress/verification/plan-state）
- **blockers**：C1 8+1 回执与返回校验器冲突；C2 证据锚漏检；C3 零 SPEC 绕过面；C4 VC 证据链/命令不可执行
- **confidence**：high（结论均来自 diff/文件存在性/实测哈希与原始输出逐条核对；未执行任何写操作）
