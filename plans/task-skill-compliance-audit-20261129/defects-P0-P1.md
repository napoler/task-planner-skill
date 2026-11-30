# 缺陷卡 · P0/P1（32 技能合规审计）

> 字段契约（skill-fix evidence + 十字段）：级别 / 状态 / 证据锚 / 取证命令 / 原始结果 / 根因 / 风险 / 改法 / 复验命令 / 回滚。
> 只读审计：以下"改法"均为方案，未实施。P0/P1 的替换草稿给出到可粘贴粒度。

---

### PKG-01

- 级别：P0
- 状态：仍存在
- 证据锚：`skills/task-planner/.backup`（138M、24 份）、`skills/task-planner/.git`（120K）、`skills/task-planner/install.log`（1.2M）、`skills/task-planner/scripts/__pycache__`（220K）、`skills/task-planner/.zcode`（24K）、`skills/task-planner/lib/install-stub.sh:347,349-350`
- 取证命令：`du -sh skills/task-planner/{.backup,.git,install.log,scripts/__pycache__,.zcode} /home/terry/.zcode/skills/task-planner/.backup; sed -n '346,350p' skills/task-planner/lib/install-stub.sh`
- 原始结果：canonical `.backup=138M`，`.zcode` 槽 `.backup=138M`（claude/agents 同）；`.git=120K/install.log=1.2M` 四槽同；rsync 排除表仅 `SKILL.md,/lib/,tests/,docs/,install.sh,uninstall.sh`，无 `.backup/.git/install.log/.zcode/__pycache__`
- 根因：备份/日志/运行时目录写在 canonical 技能树内（`lib/backup.sh:26` 目标 `.backup/<tool>-stub-<ts>`），而 `install-stub.sh` 以 `rsync -a --delete` 全量同步且未排除；历史 AUD-A-1/C-5 已报未修，规模由 86M 增至 138M
- 风险：五槽冗余约 700MB；`.backup` 内含 24 份旧版 `critical-rules.md`（如 102KB 版），任何 `grep -r` 审计/搜索会命中陈旧副本导致错误锚；`.git`/`install.log` 进发布包
- 改法：
  1. `lib/install-stub.sh` 的 dry-run 与实做 rsync（347/349 行）追加：`--exclude='/.backup/' --exclude='/.git/' --exclude='/install.log' --exclude='/.zcode/' --exclude='__pycache__/'`
  2. `lib/backup.sh` 备份根移出技能树（仿 `lib/install-companion.sh:75` 先例）：`BACKUP_ROOT="${HOME}/.task-planner-backups/task-planner"`，`dest="${BACKUP_ROOT}/${tool_name}-stub-${BACKUP_TIMESTAMP}"`
  3. 清理存量（**需用户单独授权，破坏性**）：`trash/` 或 `~/.task-planner-backups/` 归档后删除 canonical `.backup/.git/install.log/.zcode/scripts/__pycache__`
- 复验命令：`rsync -a --delete --dry-run --itemize-changes <新排除> skills/task-planner/ /tmp/chk/ | grep -E '\.backup|\.git/|install\.log|__pycache__|\.zcode/'` 应无输出；清理后 `du -sh skills/task-planner` ≤ 10M
- 回滚：`git restore skills/task-planner/lib/install-stub.sh skills/task-planner/lib/backup.sh`（第 3 步删除不可回滚，须先归档）

---

### STR-01

- 级别：P0
- 状态：仍存在
- 证据锚：`compliance-matrix.tsv` 列 S87；10 个技能见报告 §4.1
- 取证命令：`wc -c skills/*/SKILL.md skills/task-planner/review-library/*/SKILL.md | sort -n`
- 原始结果：>10,000B = task-planner 28,696 / alignment-review 14,302 / verification-gate 13,040 / plan-resume 11,874 / task-discipline 11,210 / plan-template-kit 10,737 / plan-template-advisor 10,646 / image-review 10,580 / test-quality-review 10,460 / progress-tracker 10,189
- 根因：入口承载可执行细则（Phase 循环、门清单、恢复触发点）而非「P0 摘要+路由+触发」三层加载；并发会话新增 Rule 120 块（+878B）未跑 S81 叠加预算，使 image-review/test-quality-review 由 9.7K/9.6K 越线
- 风险：单技能入口吃掉上下文预算；细则与 references 双写漂移；端点每次加载全量
- 改法：逐技能瘦身映射见 `sem-core.md` / `sem-discipline.md` / `sem-plan.md` / `sem-review.md` / `sem-tools.md` 对应条目；统一原则：
  - 入口保留：定位/域边界、P0 一句话摘要、路由表（路径+简介+触发：token）、交付前五步、VC 门引用
  - 细则迁入 references/（每个技能已给目标文件与预计字节）
  - 迁移后入口目标 ≤9,500B，且保留 S87 要求的「P0 可执行摘要，禁只留指针」
- 复验命令：`for f in skills/*/SKILL.md skills/task-planner/review-library/*/SKILL.md; do wc -c "$f"; done | awk '$1>10000'` 应无输出；`bash skills/task-planner/scripts/check-lazy-refs.sh --root .` rc=0
- 回滚：`git restore <skill>/SKILL.md <新增 references 文件>`

---

### STR-02

- 级别：P0
- 状态：仍存在
- 证据锚：7 个文件（见报告 §4.2），机器候选 `detector-summary.tsv` 的 `subdoc_over`
- 取证命令：`find skills -path '*/references/*.md' -o -path '*/templates/*.md' | xargs wc -c | sort -n | tail -8`
- 原始结果：critical-rules-discipline 286,587 / critical-rules-dispatch 109,238 / critical-rules 105,240 / plan-workflow-details 53,187 / templates/task_plan.md 52,680 / template-mapping 33,559 / critical-rules-research 30,499
- 根因：规则单体化（1-120 全量单文件）+ 模板单文件承载教学面；无切分预算门
- 风险：单次按需加载即超 3×预算；规则单体导致跨技能引用锚点脆弱（Rule 编号变动影响全部命中）；模板单文件编辑冲突
- 改法：四列切分映射见 `sem-discipline.md`（286KB/109KB 具体规则区间）与 `sem-plan.md`/`sem-core.md`（其余 5 个）；统一要求：保留原文件为索引（≤10KB）+ 分卷 `*-01.md…`，所有跨技能引用按「文件#Rule」定位
- 复验命令：切分后 `wc -c` 每卷 ≤30,000；`grep -rn 'critical-rules-discipline.md#'` 锚点可达；`bash skills/task-planner/scripts/run-selftests.sh --only spec-baseline` 不新增 FAIL
- 回滚：`git restore` 原文件 + 删除新分卷

---

### DEP-01

- 级别：P1
- 状态：仍存在
- 证据锚：`skills/task-planner/review-library/alignment-review/SKILL.md:124`（11 个 review 技能同款）
- 取证命令：`grep -n 'skill-step-baseline' skills/task-planner/review-library/*/SKILL.md`
- 原始结果：全部 11 个 review 技能写作 `细则见 task-planner/references/skill-step-baseline.md`；从技能目录出发缺 `../`，源仓与部署位（`~/.zcode/skills/alignment-review/`）均不可解析；同仓核心技能正确写法为 `../task-planner/references/...`
- 根因：并发合并（348c5c5f）批量追加 Rule 120 块时未做部署位路径形态实测（Rule 116.8）
- 风险：审查技能执行时按指针找不到共享 SOP，退化为凭记忆执行五步
- 改法（11 文件同改，二选一，推荐 A）：
  - **A（推荐，零风险）**：删除尾注指针行（五步已在本文件内联，细则非执行必需）。替换为空行并保留上一行步骤文本。
  - **B（保留指针）**：改为双形态说明，源仓/部署位都可解析：
    `<!-- 细则见 task-planner 技能的 references/skill-step-baseline.md（源仓 ../../references/；部署位 ../task-planner/references/） -->`
- 复验命令：`grep -n 'task-planner/references/skill-step-baseline.md' skills/task-planner/review-library/*/SKILL.md` 应无单形态残留；`grep -c '交付前必要步骤' skills/task-planner/review-library/*/SKILL.md` 仍 11/11
- 回滚：`git restore skills/task-planner/review-library/*/SKILL.md`

---

### PRT-01

- 级别：P1
- 状态：仍存在
- 证据锚：`skills/task-planner/scripts/selftest-stage-advance.sh:287`、`scripts/selftest-scope-boundary.sh:174`、`scripts/check-spec-route.sh:86-87`
- 取证命令：`grep -n "/mnt/data/dev/task-planner-skill\|/home/terry/.npm-global" skills/task-planner/scripts/*.sh`
- 原始结果：`_p3='/mnt/data/dev/task-planner-skill'`（2 处 selftest 默认根）；`/home/terry/.npm-global/bin/openspec` 硬编码二进制路径（2 行）；其余 11 处 detector 命中为注释/grep 模式（如 `selftest-research-channels.sh:75-79` 自身检查写死路径），属自指检测，不改
- 根因：脚本默认真实盘路径而非 `git rev-parse --show-toplevel`/`$HOME` 推导；openspec 二进制未走 PATH
- 风险：跨机/跨用户运行 selftest 失败或误判；openspec 未装在该路径时路由门静默失效
- 改法：
  - `selftest-stage-advance.sh:287` / `selftest-scope-boundary.sh:174`：`_p3="$(git -C "$(dirname "$0")" rev-parse --show-toplevel 2>/dev/null || pwd)"`
  - `check-spec-route.sh:86-87`：`candidate="$(command -v openspec 2>/dev/null || true)"`，并保留 `$HOME/.npm-global/bin/openspec` 作为次选
- 复验命令：`bash skills/task-planner/scripts/selftest-stage-advance.sh`、`bash skills/task-planner/scripts/selftest-scope-boundary.sh` PASS；`grep -rn "='/mnt/data/dev/task-planner-skill'" skills/task-planner/scripts/*.sh` 空
- 回滚：`git restore` 三文件

---

### S90-01

- 级别：P1
- 状态：仍存在
- 证据锚：`skills/task-planner/SKILL.md`（28 处 L2/L4 指针缺 `触发：` token）
- 取证命令：`bash skills/task-planner/scripts/check-lazy-refs.sh --root /mnt/data/dev/task-planner-skill; echo rc=$?`
- 原始结果：`[lazyref] summary: 106 pass / 28 fail, rc=1`，28 条全部为 `skills/task-planner/SKILL.md` 指向 references/*.md 的「→ 详见 references/…」缺同行 `触发：` 标记（如 92/97 行）
- 根因：入口指针以「详见」代替三要素（路径+简介+触发），与 S90 及仓库自身 L4 门冲突；S87 膨胀使指针零散分布，难以逐条补触发
- 风险：惰性加载面不可判定何时读哪个文件，模型倾向跳过 references 或全读
- 改法：与 STR-01 合并处理——把 28 条散落指针收敛为入口底部一张「references 路由表」：
  `| 文件 | 简介 | 触发（命中即读） |`
  每行补 `触发：` token；同时删除正文重复的「→ 详见」句（预计回收 3-4KB）
- 复验命令：`bash skills/task-planner/scripts/check-lazy-refs.sh --root . >/dev/null; echo $?` = 0；`grep -c '触发：' skills/task-planner/SKILL.md` ≥ references 文件数
- 回滚：`git restore skills/task-planner/SKILL.md`

---

### S89-01

- 级别：P1
- 状态：仍存在（11 review + 3 纪律族 + 工具族实例）
- 证据锚：`sem-review.md` REV-COM-02（11/11 `triad_table=False`）；`sem-discipline.md` DISC-06（task-discipline 入口 action_hits=37、禁词极少）、DISP-04；`sem-tools.md` TOOL-03
- 取证命令：`grep -rnE "为何错|正确替代" skills/task-planner/review-library/*/SKILL.md skills/task-discipline/SKILL.md skills/task-dispatch/SKILL.md`
- 原始结果：0 命中；各技能仅有散落「禁止/不得/不受理」单句，无「禁止项+为何错+正确替代」三联表
- 根因：禁令以散文散落在规则正文，入口未显式化；S89 高危面（写入/删除/部署/并行/子代理/审查放行）未成对
- 风险：执行者知道该做什么但边界不清，容易越权写部署位、误删、误派发、无证据放行
- 改法：各入口补「高危禁令」三联表（示例，可直接粘贴并按域改写）：
  ```md
  | 禁止项 | 为何错 | 正确替代 |
  |---|---|---|
  | 无证据给 APPROVED | 结论不可复核，下游按假绿放行 | 每维度贴命令输出摘要；无输出=CHANGES_REQUESTED |
  | 直接改部署位 | 下次部署被覆盖且属保护区越权 | 改仓库 skills/ 源码 → 部署 → verify 对账 |
  | 删除文件/目录（含 .backup） | 不可恢复 | 移入 trash/ 或先归档并获授权 |
  | 主进程绕过派发直接写 | 破坏隔离与审计链 | 按 white-list 派发 executor |
  ```
  纪律族在 S92 切分时同步补正文三联（需授权）
- 复验命令：`grep -rnE "禁止项|为何错|正确替代" <各入口>` 每组 ≥1 表
- 回滚：删除新增表格段

---

### S82-01

- 级别：P1
- 状态：仍存在
- 证据锚：`sem-review.md` REV-AR-04/REV-IR-04/REV-TR-04/REV-CQ-03（[A] 判定项缺失败处置/证据形态）；`sem-discipline.md` DISC-07；`sem-plan.md` PLAN-09
- 取证命令：`sed -n '46,86p' skills/task-planner/review-library/alignment-review/SKILL.md`
- 原始结果：多个 `[A]` 审查项只有判定要求，无「判定命令/证据最小形态/失败处置」；S82 要求每步产出配验证手段+可靠性判据
- 根因：SOP 以「判定类」描述代替可执行验证；审查技能依赖主观判断
- 风险：审查结果不可复验，易出现「看起来没问题」式通过
- 改法：为每个 `[A]` 项补三列：`判定命令/可视证据`、`PASS 最小证据形态`、`FAIL 处置（CHANGES_REQUESTED + 问题行格式）`；与 S89 三联同批改
- 复验命令：`grep -c 'PASS 最小证据' <skill>/SKILL.md` ≥ 判定项数；S91 三表见 sem 文件
- 回滚：逐文件 `git restore`

---

### S85-01

- 级别：P1
- 状态：仍存在（结构性风险）
- 证据锚：`skills/progress-tracker/SKILL.md:103-141`（内联 `jq -cn ... >> $LEDGER_FILE` 与 `echo ... >>`）；`references/ledger-format.md:101-145`
- 取证命令：`sed -n '103,145p' skills/progress-tracker/SKILL.md`
- 原始结果：账本写入以命令模板指导手拼 JSON，无统一脚本入口；drift `script_first_stability.issue_count=0`（未命中机械高信号）
- 根因：结构化 append-only 账本缺「唯一写入口」，靠执行体自觉
- 风险：字段遗漏/转义错误/时间格式漂移，审计难证唯一写入口
- 改法：新增 `scripts/ledger-append.ts`（Bun+TS，参数 `--topic --target --action --status --effect --changed-json`），统一 UTC 时间戳、字段校验、原子追加；SKILL.md 改为「必须调用脚本入口」，内联命令降级为只读示例
- 复验命令：`test -f skills/progress-tracker/scripts/ledger-append.ts && grep -n '必须调用' skills/progress-tracker/SKILL.md`
- 回滚：删除脚本 + `git restore skills/progress-tracker/SKILL.md`

---

### S90-02

- 级别：P1
- 状态：仍存在
- 证据锚：`skills/error-fix-prompt-forge/SKILL.md:49,72` 引用 `templates/fix-prompt-template.md`；drift `lazy_pointers.summary.no_trigger_marker=1`
- 取证命令：`/home/terry/.bun/bin/bun /home/terry/.zcode/skills/skill-fix/scripts/detect_drift.ts skills/error-fix-prompt-forge | python3 -c "import json,sys;print(json.load(sys.stdin)['lazy_pointers'])"`
- 原始结果：`direct[0]={file:"templates/fix-prompt-template.md", has_trigger_marker:false}, no_trigger_marker=1`
- 根因：模板仅在流程步骤中顺带引用，无独立「路径+简介+触发」指针
- 风险：非 Step 3 场景模型不读模板，脑补槽位格式
- 改法：入口加一行路由：
  ```md
  | 简介 | 何时读 | 文件 |
  |---|---|---|
  | 修正任务书模板（9 槽位+DoD） | Step 3 渲染 fix-prompt.md 或需复核槽位/验收格式时 | `templates/fix-prompt-template.md` |
  ```
- 复验命令：重跑 drift，`no_trigger_marker=0`
- 回滚：`git restore skills/error-fix-prompt-forge/SKILL.md`

---

## 实例覆盖映射（sem-*.md 全量卡 → 本文件归并卡）

| 归并卡 | 覆盖的实例卡 |
|---|---|
| STR-01（S87） | CORE-01、PLAN-01/02/03、DISC-03/04、DISP-02、TOOL-01、REV-AR-01、REV-IR-01、REV-TR-01 |
| STR-02（S92） | CORE-02、DISC-02、DISP-01、PLAN-04/05 |
| DEP-01（Rule120 指针） | REV-COM-01、REV-IR-02、REV-TR-02、REV-CQ-01 等 11 例 |
| S89-01 | CORE-05、REV-COM-02、DISC-06、DISP-04、TOOL-03 |
| S82-01 | REV-AR-04、REV-IR-04、REV-TR-04、REV-CQ-03、DISC-07、PLAN-09；CORE-07（Q2/Q3 缺失） |
| S90-01 | CORE-03 |
| S86-01（见 P2 文件） | REV-COM-03、REV-AR-05、REV-IR-05、REV-TR-05、PLAN-08 |
| S88-01（见 P2 文件） | CORE-04、REV-AR-02、DISC-05、PLAN-07、ANN-01 |
| S90-02 | TOOL-04、DRIFT-02 |
| S85-01 | TOOL-02 |
| S76-01（见 P2 文件） | CORE-07（parallel_safety） |
| 候选误报（不改） | CORE-06（script_first T4 误报：正文强调「禁手工 Edit」被判为应脚本化，属规范表述） |
| 各 sem 文件 P2 卡 | 未逐条归并，保留在 `sem-core.md` / `sem-discipline.md` / `sem-plan.md` / `sem-review.md` / `sem-tools.md` |


