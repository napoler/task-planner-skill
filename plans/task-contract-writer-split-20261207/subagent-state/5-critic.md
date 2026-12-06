# Critic Report — task-contract-writer-split-20261207（worktree wt/task-contract-writer-split-20261207）
维度: 正确性(entry_check/render分流/check_slim) | 边界与向后兼容 | 范围纪律 | 机制通用性(§2.6三问) | 注释与规范
总计: 13 (BLOCKER 2 / MAJOR 2 / MINOR 5 / NIT 4)

审查基线: base=6be00ffa（本分支 merge-base）；master 实态=11122e06。
实测命令均在 worktree 内只读执行（运行 selftest 仅写 tmp/ 忽略区，git status 保持干净）。

## BLOCKER（必须修才能合并）

### BLOCKER: [B-1] 既有 planctl 回归夹具被新入口校验打破，selftest-planctl.py 由 22/22 变 21/22
- 位置: `skills/task-planner/scripts/selftest-planctl.py:416`（本任务未改动该文件）
- 原文: `"verify": "python3 selftest", "duration": "10m", "granularity": "file",`
- 原因: 新入口校验对 s_units.granularity/duration 硬拒；该夹具喂 `granularity="file"`（先触发拒绝，duration="10m" 亦不合 ^[0-9]+min$）。实测 worktree `TOTAL 22 PASS 21 FAIL 1`，同一脚本在 `git archive 6be00ffa` 基线副本上 `TOTAL 22 PASS 22 FAIL 0`，因果确证。`run-selftests.sh` 只 glob `selftest-*.sh`（第 150/225 行），不会自动暴露此红，但该脚本是既有 planctl 回归主夹具（references/plan-workflow-part04.md:136 列为 selftest 面），R5「相关 selftest 全绿」不成立。
- 修法: 按 selftest-template-json.sh 同口径迁移该夹具（granularity→`1f/30l/10min`、duration→`10min`）；若同时采纳 M-1（advisory 不阻断），则仅 granularity 需改。修后必须实跑 22/22 并在回执留证据。
- 置信度: HIGH（worktree 与 base 两侧实跑对照）

### BLOCKER: [B-2] 基于陈旧 base，master 已有同机制并行重设计；合并冲突且单向取舍会造成合并后红/机制丢失
- 位置: `skills/task-planner/scripts/spec-contract.py:137`（worktree 重写 render_block） vs master `skills/task-planner/scripts/spec-contract.py:73`（`DIGEST_IDS = ("s-unit-row", "goal-table-block-header", "verdict-outcome-line")`）
- 原文: worktree `def render_block(data, tier="hard"):`；master `def render_block(data, tier="hard", digest=False):` 且 `sync` 额外写 `references/format-contracts-full.md`、check 打印 `5/5 一致`
- 原因: master（task-inject-slim-20261207，提交 c0c8719e 01:54:54 / 21237ac6 02:30:59，均晚于 base 6be00ffa 01:44:39、进入 master 早于本分支末次提交 32e51a58 02:42:51）已用「digest 3 条 + 全表下沉 references」把加载块降到 1593B（实测 master render 输出），本任务「区块 5687B→≤2000B」的前提在 master 上已不成立；`git merge-tree --write-tree master HEAD` 实测冲突 3 文件：SKILL.md、lib/install-stub.sh、scripts/spec-contract.py。且 master 的 `selftest-format-contract.sh:41` 断言 `grep -q '5/5'`，本分支 `spec-contract.py:363` 仍打印 `4/4`——若冲突解决取本分支单侧，合入 master 后 FC-01 必红、references/format-contracts-full.md 变无主陈旧文件。
- 修法: 合并前先 rebase/合入 master，按「writer 分流 × digest/全表分层」设计统一 render_block，保留 references 全表生成与 5 项 check，重新 sync 后跑 check（5/5）、FC、全量 selftest 与部署对账，再重测 VC1-VC5；禁止直接 `git merge --no-ff` 或按单侧整文件取舍。
- 置信度: HIGH（merge-tree 输出 + 双方源码/selftest 断言对照 + 体积实测）

## MAJOR（应修）

### MAJOR: [M-1] advisory 型契约被入口硬拒，违反契约自身「提示不阻断」语义
- 位置: `skills/task-planner/scripts/lib/planctl_entry_check.py:83`；契约 `skills/task-planner/spec/format-contracts.json:164-170`
- 原文: `if c.get("writer") != "data":`（仅按 writer 过滤，无 tier 判定）；契约 `"tier": "advisory"` + requirement `不可解析/超 step_max_minutes 打 SKIPPED 提示不阻断` + `"entry_check": {... "field": "duration", "pattern": "^[0-9]+min$" ...}`
- 原因: 实测 `planctl add --section s_units --json '{"id":"S1","duration":"10m"}'` → rc=1 拒收；同一契约在加载区块又因 tier=hard 过滤完全不出现（spec-contract.py render_block 的 tier 过滤），形成「加载期不可见、入口硬拦截」。advisory 语义被降级为 hard，且进度记录把 `duration=2h rc=1` 当作预期通过，说明口径未对齐。
- 修法: `load_entry_contracts`/`check_entry` 读取 tier：advisory 命中时 stderr 提示但放行（或直接移除 advisory 的 entry_check），hard 保持拒收；同步更新 S 单元证据与 selftest（可新增 advisory 放行断言）。
- 置信度: HIGH（实跑 + 契约原文）

### MAJOR: [M-2] 入口正则存在可绕过缺口：纯空白 executor 过入口却在门爆、换行 id 过入口
- 位置: 契约 `skills/task-planner/spec/format-contracts.json:56`（executor pattern）与 `:12`（s-unit-row pattern）；匹配调用 `skills/task-planner/scripts/lib/planctl_entry_check.py:207`
- 原文: `"entry_check": {"section": "s_units", "field": "executor", "pattern": "^(?!\\s*-\\s*$).+", ...}` 与 `if re.search(ec["pattern"], _as_text(value)):`
- 原因: (a) executor 只排除「纯 -」，未排除纯空白：实测 `executor=" "` add rc=0，随后 render 出的行被 `check-plan-dispatch.sh:275` 判「行 S1 执行体为空」——坏值仍走完「入口放行→事后门爆」的返工环，正是 R2 要消除的形态；(b) `re.search` + `$` 允许尾部换行：实测 `id="S3\n"` add rc=0（render 后为 `| S3  |`），与 `^S[0-9]+$` 契约不符。同类风险存在于 goals.verify/vcs.command 的多行值（`(?!.*检查没问题)` 只看首行）。
- 修法: 用 `re.fullmatch`（或 `pattern = r"\A(?:...)\Z"`）替换 `re.search`；executor 改 `^(?!\s*$)(?!\s*-\s*$).+`（或统一 `\S` 语义）；为 M-2 补负例断言（空白 executor、尾部换行 id）进 selftest。
- 置信度: HIGH（两个实跑复现 + 门脚本实跑违规行）

## MINOR（可 backlog）

### MINOR: [m-1] good 示例靠解析自由文本提取，7 条 data 契约均未声明 entry_check.good
- 位置: `skills/task-planner/scripts/lib/planctl_entry_check.py:126-147`；`skills/task-planner/spec/format-contracts.json:14`（s-unit-row 无 entry_check.good）
- 原文: `m = re.search(r"示例[:：]\s*([^，；]+)", msg)` / `return _one_line(contract.get("good", ""))`
- 原因: 报错质量依赖 message 文案形状；一旦改写为「例如：」等，s-unit-row 会回退成整条 9 列表格行作为「正确形态示例」，与 OE-2 单行值级样例偏离。属可维护性隐患，非当前功能错误。
- 修法: 为 7 条 data 契约补 `entry_check.good` 值级样例，`_field_sample` 优先取结构化字段，文本解析仅作兜底。
- 置信度: HIGH（代码路径确定）

### MINOR: [m-2] 「契约源缺失告警放行」的理由与部署事实不符，且收尾门不覆盖
- 位置: `skills/task-planner/scripts/lib/planctl_entry_check.py:19,48`；部署面 `skills/task-planner/lib/install-stub.sh:403-406`
- 原文: `部署形态可能未带 spec/`；rsync 排除表 `--exclude='/SKILL.md' --exclude='tests/' --exclude='docs/' ...`（未排除 spec/）
- 原因: install-stub 全量 rsync 会部署 spec/（实测部署位 `~/.claude/skills/task-planner/spec/format-contracts.json` 在位），故端点缺 spec/ 属安装损坏而非合法形态；此时 R2 静默失效（仅一行 stderr、rc=0），而 `lib/verify.sh`/`check-complete.sh` 均未调用 spec-contract 检查，收尾门也不兜。R6 口径下建议 fail-closed 或至少修正注释并把 spec-contract check 纳入 verify。
- 修法: 缺失即 rc=1（或在 verify.sh 增加 check-spec-contract 一步）；如保留放行，注释改为「存量旧部署兼容」并给出升级提示。
- 置信度: MEDIUM（部署行为已实测，是否应 fail-closed 属取舍）

### MINOR: [m-3] writer 分型语义错配：3 条模型供值型 advisory 契约标为 render
- 位置: `skills/task-planner/spec/format-contracts.json:185,204,223`
- 原文: `"id": "s-unit-input-files", "tier": "advisory", "writer": "render",`（另有 s-unit-steps-count / mini-tier-conditions 同形）
- 原因: 设计卡 §4 定义 render=四文件由 render 产出、模型零接触；这三条约束的是模型写入的 S-unit 输入列/目标列/档位声明，非 render 产物。当前因 tier=advisory 本就不进 hard 区块，用户可见面无回归，但与分型语义冲突，且正是 FMEA-1「分型误判致教学消失」同族隐患；未来若去掉 tier 过滤会直接漏教。
- 修法: 改 `writer:"data"`（不带 entry_check 时 render_block 会回落到 requirement），或在设计卡明确「advisory 计数类统一归档 render」的口径并登记。
- 置信度: HIGH（JSON 原文 + 设计定义）

### MINOR: [m-4] 新 selftest 未覆盖 set 通道与「无契约分节零变化」两个核心声明
- 位置: `skills/task-planner/scripts/selftest-contract-writer-split.sh:96-119`（组3 仅 add）
- 原文: `python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section s_units --json '{"id":"SU1"}'`
- 原因: R2 字面含 add/set 双通道（planctl.py:893 已接线 set），但三断言组只测 add；docstring 声称「findings/decisions 等分节零行为变化」也无断言，仅靠执行期 ad-hoc 复核。若后续回退 set 接线不会被捕获。
- 修法: 补 CW-09 `set --field executor --value ' '` 拒收、CW-10 `add findings` rc=0 零变化；并登记 registry 依赖。
- 置信度: HIGH（脚本原文）

### MINOR: [m-5] 计划 VC3 的「行级正反例零命中」判据使用全角竖线，恒真不可判别（计划面，非实现）
- 位置: `/mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/task_plan.md:103`、`verification.md:16`
- 原文: `grep -F 「｜ S1 ｜ 实施」零命中`
- 原因: 区块中该样例历来是 ASCII `| S1 | 实施`，全角「｜」永不命中，该子句对旧 5.7KB 区块也返回 0，无法判别回归。实现侧 selftest 用 ASCII（selftest-contract-writer-split.sh:89）已正确补位，故仅计划判据需要订正。
- 修法: VC3 文案改为 ASCII `| S1 | 实施`（或直接引用 selftest CW-04 断言）。
- 置信度: HIGH（原文对照 + 实跑）

## NIT（随手改）

### NIT: [n-1] check_slim 硬编码单契约反例字面量
- 位置: `skills/task-planner/scripts/spec-contract.py:267`
- 原文: `if "| S1 | 实施" in block:`
- 原因: 通用「行首 |」检查（第 259-262 行）已覆盖同类，硬编码字面量把通用门绑到单契约文案（§2.6 通用性）。
- 修法: 删除该硬编码，或改为从 render 型契约 good/bad 派生（现有第 279-286 行已做）。
- 置信度: HIGH

### NIT: [n-2] install-stub.sh 注释仍用旧区块标题
- 位置: `skills/task-planner/lib/install-stub.sh:80`
- 原文: `What: 四薄壳模板注入「加载期固定格式契约」段（SPEC_BLOCK）。`
- 原因: 区块标题已改「加载期格式契约」，注释未同步，属命名漂移。
- 修法: 注释同步新标题。
- 置信度: HIGH

### NIT: [n-3] 新 selftest 断言吞 stderr，失败无诊断
- 位置: `skills/task-planner/scripts/selftest-contract-writer-split.sh:33`
- 原文: `if eval "$1" 2>/dev/null; then`
- 原因: 失败只输出 PASS/FAIL 描述，命令自身报错被丢弃，排查成本高（不违 R6，因仍有 FAIL 行）。
- 修法: 失败分支回放 `$1` 与捕获的 stderr。
- 置信度: HIGH

### NIT: [n-4] 拒收报错出现嵌套括号与重复示例值
- 位置: 实测 stderr（`planctl_entry_check.py:161-171` 组装）
- 原文: `—— 正确形态示例: S1（s_units.id 须形如 S1（S 后紧跟纯数字）；修值请重发 planctl add/set）`
- 原因: message 里已含示例值，`_field_sample` 再拼一次；尾部注记含嵌套中文括号。与 OE-2 模板「（人读说明）」的单层形态略有偏差，可读性差。
- 修法: note 内去掉重复示例值，或改「说明；修值…」单层括注。
- 置信度: HIGH

## 负结果报告（检查了但未发现问题）
- 范围纪律: `git diff 6be00ffa --stat` = 9 文件，全部落在计划/设计卡声明的文件集内，无越界改动；selftest-template-json.sh 夹具迁移仅 3 个 id + expected 字典，属最小改动。
- 无契约分节零变化: 实测 findings/requirements add rc=0 且无新 stderr；s_units 合法全字段 add 与 set rc=0。
- 拒收发生在写入前: SU1 拒收后 plan-state.json 无 SU1（CW-07 PASS），无半成品。
- check_slim 抗手工绕过: SKILL.md 段同时校验锚 sha 与「正文==render 输出」两侧（spec-contract.py:303-312），手改含同步改 sha 仍被正文比对拦下；体积按 render 产物度量与嵌入段等价。
- 既有消费链（本 base 内）: spec-contract check rc=0（4/4+瘦身面 1992B）；selftest-format-contract 6/6、selftest-contract-writer-split 8/8、planctl-query 8/8、next-step 22/22、planctl-shim 15/15、template-json PASS=39 FAIL=0；run-selftests --only contract-writer-split 命中且 PASS。
- 部署代码路径: install-stub rsync 未排除 spec/，planctl_entry_check 位于 scripts/lib/（随 scripts/ 同步），端点具备权威源与模块；--deploy 三态实测留待主进程。
- 数据完整性: 19 契约全部有合法 writer（render9/data7/agent-text3），7 条 data 全带 entry_check；JSON 可解析；py_compile 与 bash -n 通过。
- 未发现: 裸 except 掩错、set -euo pipefail 缺失、改写派生视图绕过 planctl 本任务新增路径（update 通道绕过已由 F4 披露，未重复计）。

验证摘要: 总发现 13 / 已验证 13 / 通过率 100%（每条均经 grep/sed 复现原文或实跑复现行为）。

结论: **REJECTED**

---
status: done
acceptance: 13 条分级问题全部带 file:line 与实测/原文证据；BLOCKER 2 条均有可复现命令与因果对照（base 22/22 vs worktree 21/22；merge-tree 三文件冲突）
files: skills/task-planner/spec/format-contracts.json, skills/task-planner/scripts/spec-contract.py, skills/task-planner/scripts/planctl.py, skills/task-planner/scripts/lib/planctl_entry_check.py, skills/task-planner/scripts/selftest-contract-writer-split.sh, skills/task-planner/scripts/selftest-registry.tsv, skills/task-planner/scripts/selftest-template-json.sh, skills/task-planner/SKILL.md, skills/task-planner/lib/install-stub.sh（另核对 selftest-planctl.py、selftest-format-contract.sh、run-selftests.sh、install.sh、check-plan-dispatch.sh、planctl_common.py、planctl_gates.py、planctl_render.py 等只读消费面）
evidence: B-1=worktree 实跑 "TOTAL 22 PASS 21 FAIL 1" + base(6be00ffa 归档副本) "TOTAL 22 PASS 22 FAIL 0"；B-2=git merge-tree 冲突三文件 + master 1593B digest/5/5 实测；M-1=duration=10m rc=1 实跑；M-2=executor=" " add rc=0 且 check-plan-dispatch 报「执行体为空」、id="S3\n" add rc=0；其余=grep 原文复现
checkpoint: /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/5-critic.md
findings_written: /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/5-critic.md
blockers: 2（B-1 既有 selftest-planctl.py 回归未修；B-2 陈旧 base 与 master 同机制重设计冲突未整合，且单侧合并会导致 5/5 断言红与 references 全表失主）
confidence: HIGH
