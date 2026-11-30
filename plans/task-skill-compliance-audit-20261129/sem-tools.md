# sem-tools 合规审计（只读）

- 审计对象：`context-corrector` / `error-fix-prompt-forge` / `iterative-optimizer` / `longform-continuity` / `md-edit-ops` / `media-planner` / `research-channels` / `todo-skill` / `workflow-model-tiers` / `progress-tracker`（均位于 `/mnt/data/dev/task-planner-skill/skills/<name>/`）
- 审计范围：S87/S92/S90/S88/S89/S85/S86 + 跨技能 S79 冗余审查（只给建议，不合并）
- 标准来源（已 Read）：`/home/terry/.zcode/skills/skill-fix/SKILL.md`、`/home/terry/.zcode/skills/skill-fix/references/standard-87-92.md`、`/home/terry/.zcode/skills/skill-fix/references/standards-81-86.md`、`/home/terry/.zcode/skills/skill-fix/references/audit-workflow-details.md`
- 机器证据：`/mnt/data/dev/task-planner-skill/plans/task-skill-compliance-audit-20261129/drift/<name>.json`（10/10 已读）；文件尺寸/清单由 `wc -c` + `find` 实跑采集
- 约束：只报不改；未修改 `/mnt/data/dev/task-planner-skill/skills/**` 与任何部署位；候选≠FAIL；不确定标「未验证」

## 取证命令与关键原始结果

| # | 命令 | 关键输出（摘录） |
|---|---|---|
| C1 | `for d in ...; do wc -c skills/$d/SKILL.md; find ...; done` | SKILL.md 字节：context-corrector 8808、error-fix-prompt-forge 6517、iterative-optimizer 7879、longform-continuity 6296、md-edit-ops 6049、media-planner 2980、research-channels 4393、todo-skill 5791、workflow-model-tiers 8419、**progress-tracker 10189** |
| C2 | `for d in ...; do cat plans/task-skill-compliance-audit-20261129/drift/$d.json; done` | 10/10 `has_drift_risk=true`（均因 `config_not_externalized`）；`entry_budget.over_budget=true` 仅 progress-tracker；`subdoc_budget.over_budget=[]` 全部为空 |
| C3 | `wc -c .../media-planner/references/critical-rules-media.md .../research-channels/references/research-channels.md .../progress-tracker/references/*.md` | media-planner ref 17827B；research-channels ref 10345B；progress-tracker critical-rules-progress 3506B、ledger-format 7423B；total 39101B |
| C4 | `grep -rn "# 交付前必要步骤" <10 SKILL.md>` | 10/10 命中（各 1 处）——Rule 120 交付前步骤块普遍存在 |
| C5 | `grep -n "references/" skills/media-planner/SKILL.md ... research-channels ... progress-tracker` | media-planner L24/L30/L45/L49 有路径+简介+触发；research-channels L22-26/L28/L56 有路径+简介+触发；progress-tracker L52/L92/L156/L197/L203 有路径+简介+触发（L92 格式轻微瑕疵但含触发） |
| C6 | `grep -n "templates/" skills/error-fix-prompt-forge/SKILL.md` | L49 `按 \`templates/fix-prompt-template.md\` 产出...`；L72 `按 templates/fix-prompt-template.md 渲染`——路径有，简介/触发未显式成三要素 |
| C7 | `sed -n '20,30p' skills/progress-tracker/SKILL.md` | L23：`**平台配置目录选取规则（2026-09-14 多平台通用化）**...`（S88 N1 候选实证） |
| C8 | `sed -n '1,10p' skills/progress-tracker/references/critical-rules-progress.md` | L4：`从核心 task-planner ... 逐字迁移...`（S88 N3-migrate 候选实证） |
| C9 | `sed -n '75,85p' skills/workflow-model-tiers/SKILL.md` | L79：`> **计划质量门（2026-11-20 用户裁决）**...`（S88 N1 候选实证） |
| C10 | `sed -n '10,26p' skills/media-planner/references/critical-rules-media.md` | L12/L19/L23 含 `2026-10-21 task-v194`、`2026-10-15 task-v177`、`task-imgqc-basiccheck-20261105`（S88 N1/N2 候选实证） |
| C11 | `grep -n "lock|O_EXCL|flock|wx" skills/md-edit-ops/scripts/md-edit-ops.ts` | 无命中（S76 drift 报 `state_rmw_no_lock` P1 候选需结合语义判定） |
| C12 | `grep -n "store.json|writeFileSync|renameSync|lock|wx|O_EXCL" skills/todo-skill/tools/cli_todo-manager.ts` | 命中 L250-253 注释声明 O_EXCL lockfile 互斥、L263 取锁、L242 renameSync 原子写——有脚本化与锁证据 |
| C13 | drift S90 error-fix-prompt-forge | `lazy_pointers.direct[0]={file:templates/fix-prompt-template.md, has_trigger_marker:false}` |

## 总览矩阵

| Skill | bytes | S87 | S92 refs max | S90 | S88 候选 | S89 候选 | S85 | S86 | 判定倾向 |
|---|---:|---|---:|---|---:|---:|---|---|---|
| context-corrector | 8808 | PASS | N/A(0) | PASS(无 refs/templates) | 0 | 0 | N/A | G3(豁免倾向：流程型+有输出形态) | 低风险 |
| error-fix-prompt-forge | 6517 | PASS | 2180 | **G2**(模板指针缺触发) | 0 | 1(模板，待核) | N/A | PASS(有模板) | 中低 |
| iterative-optimizer | 7879 | PASS | N/A(0) | PASS | 0 | 0 | N/A | G2(有输出合约表，缺可复制正反例) | 中低 |
| longform-continuity | 6296 | PASS | N/A(0) | PASS | 0 | 0 | N/A | G2(有资产包/流程，无最小可复制模板) | 中低 |
| md-edit-ops | 6049 | PASS | N/A(0) | PASS | 0 | 0 | PASS(强脚本优先) | PASS(有 schema+示例+报告) | 低风险；S76 候选待核 |
| media-planner | 2980 | PASS | 17827 | PASS(1 ref, 触发齐) | 4(需核) | 0 | N/A | G3/E1倾向(路由索引型) | 低风险 |
| research-channels | 4393 | PASS | 10345 | PASS(1 ref, 触发齐) | 0 | 0 | PASS(有 project-inventory.sh) | G2(有回执格式，缺端到端最小示例) | 低风险 |
| todo-skill | 5791 | PASS | N/A(0) | PASS | 0 | 0 | PASS(有 cli_todo-manager.ts) | G2(有流程，缺完整 plan/store 示例文件) | 低风险 |
| workflow-model-tiers | 8419 | PASS | N/A(0) | PASS | 1(需核) | 0 | N/A | PASS(有代码模板) | 中低 |
| progress-tracker | **10189** | **FAIL** | 7423 | PASS(2 refs, 触发齐) | 2(需核) | 1(ledger-format，待核) | **G2/G1边缘**(jq内联写，缺强制脚本入口) | G2(有条目示例，模板分散) | **高** |

> 判定倾向仅为审计优先级提示，不替代逐条缺陷卡。

## 缺陷卡

### TOOL-01（progress-tracker）
- 级别：P0
- 状态：确认缺陷（机器证据）
- 证据锚：`skills/progress-tracker/SKILL.md`（10189 bytes，209 lines）；`plans/task-skill-compliance-audit-20261129/drift/progress-tracker.json:entry_budget.over_budget=true, skill_md_bytes=10189, budget_bytes=10000, wiring_missing=[frontmatter references / routing: standard-87-entry-budget.md, entry routing: Standard 87, entry summary: 10000-byte hard budget]`
- 取证命令：`wc -c /mnt/data/dev/task-planner-skill/skills/progress-tracker/SKILL.md`
- 原始结果：`10189 skills/progress-tracker/SKILL.md`
- 根因：SKILL.md 超过 S87 10000 字节硬门（超 189B），且 entry_budget wiring 缺三项 S87 接线标记；内容包含可外置的命令模板、查询接口、闭环 Todo 长段说明。
- 风险：入口超预算导致按需加载纪律失效；后续追加规则易继续膨胀；S87 明确“超限判 FAIL，须出瘦身映射，不得标 COMPLETE”。
- 改法：
  - P0（瘦身映射，未授权不实施）：
    | 原内容 | 现位置 | 目标 | 预计释放 | 入口保留 |
    |---|---|---|---:|---|
    | Step 0-4 详细 bash/jq 命令块与写后复核细节 | SKILL.md:70-141 | `references/ledger-ops.md`（新建）或并入现有 `references/ledger-format.md` 的“写入流程”附录 | ~1800B | 入口保留 4 步名称+单行契约+“详见 references/...”指针 |
    | “查询接口”命令块 | SKILL.md:142-157 | `references/ledger-format.md`（已有查询场景，扩展命令表） | ~500B | 入口保留 3 条最常用查询一句话 |
    | “闭环保障：自动创建 Todo 防止遗忘” Step A/B/C | SKILL.md:158-187 | `references/ledger-ops.md` 或 `references/critical-rules-progress.md` 附录 | ~900B | 入口保留 P0 一行：`in_progress/blocked 必须创建收尾 Todo，done 后回写` |
    | 与其他 skill 边界表 | SKILL.md:188-196 | `references/critical-rules-progress.md` 或 references 新节 | ~350B | 入口保留一句“边界见 references/...” |
  - P0 接线补齐：frontmatter `references:` 加 `standard-87-entry-budget.md`（或按本仓 S87 实际接线模式）；入口正文加 S87 路由行与“10000-byte hard budget”摘要；P0 禁令摘要保留在入口。
  - P1：瘦身后复核 Rule 120 五步块是否仍满足本技能真实验证命令。
- 复验命令：`wc -c skills/progress-tracker/SKILL.md && jq '.entry_budget' plans/task-skill-compliance-audit-20261129/drift/progress-tracker.json`（修复后重跑 drift）
- 回滚：`git restore -- skills/progress-tracker/SKILL.md skills/progress-tracker/references/*`（仅在授权修复后适用）

### TOOL-02（progress-tracker）
- 级别：P1
- 状态：待确认（结构性风险，非机械 FAIL）
- 证据锚：`skills/progress-tracker/SKILL.md:103-141`（Step 3 追加条目给出内联 `jq -cn ... >> $LEDGER_FILE` / `echo ... >>`）；`skills/progress-tracker/references/ledger-format.md:101-145`（同类内联写模板）；drift `script_first_stability.issue_count=0`
- 取证命令：`sed -n '103,145p' /mnt/data/dev/task-planner-skill/skills/progress-tracker/SKILL.md`
- 原始结果：Step 3 明确给出 `jq -cn ... >> "$LEDGER_FILE"` 与简单 `echo ... >>` 两条写路径；未见强制脚本入口（如 `tools/ledger-append.ts`/`.sh`）
- 根因：S85 面向“结构化状态写入 SOP”风险；progress-tracker 的 JSONL 账本是 append-only 结构化记录。当前以命令模板指导写入，机械层未命中 T1-T5 高信号，但存在“裸写法可绕过/格式漂移”治理弱点。
- 风险：不同执行体手拼 JSON 时字段遗漏、转义错误、时间格式漂移；审计难以证明“唯一写入口”。风险低于 in-place Markdown 状态翻转，但属于可收敛面。
- 改法：
  - P1：新增轻量脚本入口（Bun+TS 优先）如 `scripts/ledger-append.ts --topic --target --action --status --effect --changed-json`，内部统一 UTC ts、字段校验、原子追加；SKILL.md 将直接 `jq/echo >>` 降级为“应急只读示例/调试说明”，SOP 正文改为“必须调用脚本入口”。
  - P2（最低改动）：若不引入脚本，也应显式收紧为“仅允许 jq -cn 单行追加，禁止手拼 echo JSON；写后必须 Read 末行+jq 校验”，并补 S85 豁免/E3 式说明。
- 复验命令：`test -f skills/progress-tracker/scripts/ledger-append.ts && grep -n "必须调用" skills/progress-tracker/SKILL.md`
- 回滚：删除新增脚本并恢复 SKILL.md 对应段落。

### TOOL-03（progress-tracker / workflow-model-tiers / media-planner）
- 级别：P2
- 状态：候选，需人工定性（S88 候选≠FAIL）
- 证据锚：
  - progress-tracker `SKILL.md:23` `（2026-09-14 多平台通用化）`；`references/critical-rules-progress.md:4` `从核心 task-planner ... 逐字迁移...`（drift content_purity 2 条）
  - workflow-model-tiers `SKILL.md:79` `> **计划质量门（2026-11-20 用户裁决）**`（drift 1 条）
  - media-planner `references/critical-rules-media.md:12,19,23` 含 `2026-10-21 task-v194`/`2026-10-15 task-v177 文本落地`/`task-imgqc-basiccheck-20261105`（drift 4 条）
- 取证命令：`jq '.content_purity.candidates' plans/task-skill-compliance-audit-20261129/drift/{progress-tracker,workflow-model-tiers,media-planner}.json`
- 原始结果：drift 共报告 7 条 N1/N2/N3 候选；逐条 Read 核实均为“日期/任务ID/迁移说明”类痕迹。
- 根因：S88 N1/N2/N3 将变更痕迹/迁移脚手架视为候选噪音；但部分内容同时承载用户裁决/规则溯源语义。
- 风险：盲删可能丢失裁决语义或审计溯源；盲留会让运行时规则面堆积历史注释，增加 token 噪音。
- 改法：
  - P2（建议分级处理）：
    - `workflow-model-tiers SKILL.md:79`：保留裁决语义，去掉括号日期与任务化表述，改为“**计划质量门（用户裁决）**”；裁决日期移入 commit/memory。
    - `progress-tracker SKILL.md:23`：保留“多平台通用化”行为规则，删除日期后缀。
    - `progress-tracker references/critical-rules-progress.md:4`：若该迁移说明对运行时无贡献，可删；若需保留溯源，迁移到 `plans/`/commit message，不放运行时 references。
    - `media-planner references/critical-rules-media.md:12,19,23`：保留规则行为，只清理 task-id/落地日期括注；必要溯源留在 git blame / plans。
  - 执行前需人工确认“裁决溯源是否必须在运行时可见”。
- 复验命令：修复后 `jq '.content_purity.candidate_count' plans/task-skill-compliance-audit-20261129/drift/{progress-tracker,workflow-model-tiers,media-planner}.json`
- 回滚：`git restore -- <对应文件>`。

### TOOL-04（error-fix-prompt-forge）
- 级别：P1
- 状态：确认缺陷（S90 三要素缺触发）
- 证据锚：`skills/error-fix-prompt-forge/SKILL.md:49` 引用 `templates/fix-prompt-template.md`；`SKILL.md:72` 再次引用；`plans/task-skill-compliance-audit-20261129/drift/error-fix-prompt-forge.json:lazy_pointers.direct[0]={file:"templates/fix-prompt-template.md","has_trigger_marker":false}, summary.no_trigger_marker=1`
- 取证命令：`jq '.lazy_pointers' plans/task-skill-compliance-audit-20261129/drift/error-fix-prompt-forge.json && grep -n "fix-prompt-template.md" skills/error-fix-prompt-forge/SKILL.md`
- 原始结果：模板文件被识别为 direct lazy file，但 `has_trigger_marker=false`；SKILL 正文有路径与使用动作，但未形成 S90 要求的“路径 + 简介 + 触发条件”稳定指针行。
- 根因：模板被纳入 S92/S90 扫描面，但入口只在流程步骤中顺带引用，缺少独立路由指针。
- 风险：模型在非 Step 3 场景可能不读模板直接脑补格式；审计门 G31 将“非豁免场景缺 S90 表/弱指针未处理”视为不完整风险。
- 改法：
  - P1：在 SKILL.md 增加按需加载路由表或在 Step 3 附近补一行明确指针。
  - 替换草稿：
    ```md
    | 简介 | 何时读 | 文件 |
    |---|---|---|
    | 修正任务书渲染模板（9 槽位+DoD） | Step 3 渲染 fix-prompt.md 或需复核槽位/验收格式时 | `templates/fix-prompt-template.md` |
    ```
- 复验命令：`jq '.lazy_pointers.summary.no_trigger_marker' plans/task-skill-compliance-audit-20261129/drift/error-fix-prompt-forge.json`（修复后重跑 drift 应为 0）
- 回滚：`git restore -- skills/error-fix-prompt-forge/SKILL.md`

### TOOL-05（error-fix-prompt-forge）
- 级别：P2
- 状态：候选，倾向误报/豁免（S89 候选≠FAIL）
- 证据锚：`skills/error-fix-prompt-forge/templates/fix-prompt-template.md:1-50`；drift `prohibition_scan.candidates=[{file:"templates/fix-prompt-template.md", action_hits:14}]`
- 取证命令：`jq '.prohibition_scan' plans/task-skill-compliance-audit-20261129/drift/error-fix-prompt-forge.json && sed -n '1,120p' skills/error-fix-prompt-forge/templates/fix-prompt-template.md`
- 原始结果：模板包含“填写槽位/禁花括号缩写/禁出稿”等指令性文本，action_hits=14，但文件是输出模板而非高危操作 SOP。
- 根因：S89 机械层按“动作动词密度高且无禁止信号”粗筛，模板易被命中。
- 风险：若误判为 G1，可能在模板里堆砌禁止项三联，污染模板可复制性；真实风险较低。
- 改法：
  - P2：审计结论登记为“候选误报/E1 类豁免倾向”，不改模板。仅当该模板未来演化为执行 SOP（含写文件/批量替换/自动执行指令）时再补 S89 三联。
- 复验命令：`jq '.prohibition_scan.candidate_count' plans/task-skill-compliance-audit-20261129/drift/error-fix-prompt-forge.json`
- 回滚：不适用（建议不改）。

### TOOL-06（progress-tracker）
- 级别：P2
- 状态：候选，需人工定性（S89 候选≠FAIL）
- 证据锚：`skills/progress-tracker/references/ledger-format.md`（drift `prohibition_scan.candidates=[{file:"references/ledger-format.md", action_hits:5}]`）；内容为格式/查询/追加示例。
- 取证命令：`jq '.prohibition_scan' plans/task-skill-compliance-audit-20261129/drift/progress-tracker.json && sed -n '1,160p' skills/progress-tracker/references/ledger-format.md`
- 原始结果：ledger-format.md 提供命令示例与字段说明；action_hits=5 触发候选，但未见高危“批量替换/自动优化/推断”操作面。
- 根因：参考文档包含可执行命令示例，机械层可能把示例动作视为操作指令。
- 风险：若补禁止项过度，会把参考格式文档变成规则文档；但缺少“禁止手拼 changed JSON/禁止覆盖历史”等短禁令也可能放大误用。
- 改法：
  - P2：不作为 S89 G1。可在 ledger-format.md 顶部加 1 行轻量提醒：“示例命令仅用于账本追加；禁止覆盖历史、禁止手拼含 changed 的 shell JSON（改用 jq -n）”。这是增强，不是必须 P0。
- 复验命令：修复后重跑 drift 并复核 `prohibition_scan`。
- 回滚：`git restore -- skills/progress-tracker/references/ledger-format.md`

### TOOL-07（md-edit-ops）
- 级别：P2
- 状态：候选，需人工定性（S76 候选≠FAIL）
- 证据锚：`plans/task-skill-compliance-audit-20261129/drift/md-edit-ops.json:parallel_safety.issue_count=1, issues[0]={type:"state_rmw_no_lock", file:"scripts/md-edit-ops.ts", severity:"P1", message:"State read-modify-write without lockfile/wx/O_EXCL"}`；`skills/md-edit-ops/SKILL.md` 声明原子写盘/备份回滚。
- 取证命令：`jq '.parallel_safety' plans/task-skill-compliance-audit-20261129/drift/md-edit-ops.json && grep -n "lock|O_EXCL|flock|wx" skills/md-edit-ops/scripts/md-edit-ops.ts`
- 原始结果：drift 报 state_rmw_no_lock；脚本 grep 未见 lock/O_EXCL/flock/wx。未做完整代码语义审计确认是否存在跨进程并发写同一目标文件场景。
- 根因：脚本执行“预校验→模拟→备份→temp写→rename”，属于文件写路径；机械层可能将备份/写入序列视为 RMW 无锁。
- 风险：若多个 agent 并发对同一 markdown 目标应用 edit-ops，可能出现覆盖/备份竞争；若使用场景是单写者 CLI，则风险可接受。
- 改法：
  - P2：人工复核 md-edit-ops 的目标文件锁策略。若预期单写者，登记 S76 豁免理由（单进程单文件原子写、调用方负责串行）；若可能并发，增加 per-target lockfile（O_EXCL/wx）或 flock 包装。
- 复验命令：`jq '.parallel_safety' plans/task-skill-compliance-audit-20261129/drift/md-edit-ops.json`；并发场景 smoke（未实跑，标未验证）。
- 回滚：`git restore -- skills/md-edit-ops/scripts/md-edit-ops.ts`

### TOOL-08（10/10 skills）
- 级别：P2
- 状态：观察项（非本次 7 项硬缺陷，但影响审计完整性）
- 证据锚：10 个 drift JSON 均含 `drift_issues[0].type=config_not_externalized`；`entry_budget.wiring_missing` 普遍包含 `frontmatter references / routing: standard-87-entry-budget.md`、`entry routing: Standard 87`、`entry summary: 10000-byte hard budget`。
- 取证命令：`jq '.drift_issues,.entry_budget.wiring_missing' plans/task-skill-compliance-audit-20261129/drift/<name>.json`
- 原始结果：10/10 缺 `@config.json` 引用；10/10 缺 S87 wiring 标记（progress-tracker 同时超预算）。
- 根因：这些技能多为轻量工具/流程型，未接入 skill-fix S87/S10 的 config/wiring 模式；drift 检测器按通用规则报告。
- 风险：统一审计口径下报告噪音高；未来做自动合规门禁时会被反复标红。config_not_externalized 对无阈值/无路径配置的小技能不一定是真实缺陷。
- 改法：
  - P2：先人工裁决这些技能是否纳入 S87 wiring 强制范围；纳入则补最小 frontmatter references + 入口 S87 路由摘要；不纳入则在 drift/selftest 侧登记豁免策略（需用户授权，且避免放宽过度）。
- 复验命令：重跑 drift 后检查 `wiring_missing` 与 `drift_issues`。
- 回滚：对应恢复 SKILL.md/frontmatter。

## S87 重点：progress-tracker 瘦身映射（专项）

| 块 | 当前证据 | 建议去向 | 预计释放 | 入口保留（S87 P0 禁令/可执行摘要） |
|---|---|---|---:|---|
| 平台目录选取细则 + bash 探测 | `SKILL.md:21-46,70-89` | `references/ledger-ops.md` 新节“路径解析与平台目录” | ~900B | 保留“项目级优先、跟随既有 .zcode/.claude、皆无默认 .zcode/ledger”两行 |
| Step 2-4 写入/复核命令 | `SKILL.md:95-141` | `references/ledger-ops.md` 或扩展 `references/ledger-format.md` | ~1400B | 保留“先查后写→追加→更新 INDEX→Read 复核”四步名+P0 约束 |
| 查询接口命令集 | `SKILL.md:142-157` | `references/ledger-format.md`（已有命令示例，可合并去重） | ~500B | 保留一句“查询见 ledger-format.md”+最常用 grep 一条可选 |
| 闭环保障 Step A/B/C | `SKILL.md:158-187` | `references/ledger-ops.md`“in_progress 闭环” | ~900B | 保留 P0：`in_progress/blocked 必建收尾 Todo；done 回写后关闭 Todo` |
| 边界表 | `SKILL.md:188-196` | `references/critical-rules-progress.md` 或 ledger-ops 附录 | ~350B | 保留一句边界摘要 |
| S87 wiring | drift `entry_budget.wiring_missing` | SKILL frontmatter/references 路由 | +少量字节 | 必须补 wiring，但可通过外移正文净降 >=189B |

最小达标策略：优先外移“查询接口+闭环保障+边界表”三块（预计 ~1750B）即可覆盖 189B 缺口并留缓冲；同时补 S87 wiring。禁止只加 wiring 不瘦身。

## S92 子文档体积

| Skill | ref/template .md | 最大字节 | 阈值 | 结果 |
|---|---|---:|---:|---|
| context-corrector | 0 | - | 30000 | PASS |
| error-fix-prompt-forge | 1 (`templates/fix-prompt-template.md`) | 2180 | 30000 | PASS |
| iterative-optimizer | 0 | - | 30000 | PASS |
| longform-continuity | 0 | - | 30000 | PASS |
| md-edit-ops | 0 | - | 30000 | PASS |
| media-planner | 1 (`references/critical-rules-media.md`) | 17827 | 30000 | PASS |
| research-channels | 1 (`references/research-channels.md`) | 10345 | 30000 | PASS |
| todo-skill | 0 | - | 30000 | PASS |
| workflow-model-tiers | 0 | - | 30000 | PASS |
| progress-tracker | 2 (`critical-rules-progress.md`,`ledger-format.md`) | 7423 | 30000 | PASS |

证据：C3 + 各 drift `subdoc_budget.files_scanned/files/over_budget`。

## S90 惰性引入指针（三要素）

| Skill | 目标文件 | 路径 | 简介 | 触发 | 证据 | 判定 |
|---|---|---:|---:|---:|---|---|
| media-planner | `references/critical-rules-media.md` | 是 | 是（规则全文/域说明） | 是（“触发：...”） | `SKILL.md:24,30,45` | PASS |
| research-channels | `references/research-channels.md` | 是 | 是（五层方法论与通道细节速查与判定口径） | 是（L28/L56 明确触发+关键词） | `SKILL.md:22-28,56` | PASS |
| progress-tracker | `references/ledger-format.md` | 是 | 是（完整字段说明与示例） | 是（多处“触发：...”） | `SKILL.md:52,92,156` | PASS（L92 markdown 格式轻瑕疵，不构成缺触发） |
| progress-tracker | `references/critical-rules-progress.md` | 是 | 是（Rule 30 规则全文） | 是（“触发：...”） | `SKILL.md:197` | PASS |
| error-fix-prompt-forge | `templates/fix-prompt-template.md` | 是 | 弱（仅“产出 fix-prompt.md”动作） | 否（无“触发/何时读”显式字段；drift `has_trigger_marker=false`） | `SKILL.md:49,72`; drift S90 | **G2** |

## S88/S89 候选逐条 Read 核实

| Skill | 标准 | 候选 | Read 证据 | 核实结论 | 建议 |
|---|---|---|---|---|---|
| media-planner | S88 | `critical-rules-media.md:12,19,23` (N1/N2) | C10 显示 task-v194/task-v177/task-imgqc-basiccheck-20261105 日期任务ID嵌入规则句 | 候选属实；语义上部分是规则演进锚点 | G3/G2 边缘：保留规则语义，清理日期/任务ID括注或迁移到 plans/commit |
| workflow-model-tiers | S88 | `SKILL.md:79` (N1) | C9 显示“计划质量门（2026-11-20 用户裁决）” | 候选属实；但含用户裁决语义 | G3：保留裁决语义，移除日期后缀 |
| progress-tracker | S88 | `SKILL.md:23` (N1) | C7 显示“（2026-09-14 多平台通用化）” | 候选属实；语义仍有效 | G3：去日期保留规则 |
| progress-tracker | S88 | `references/critical-rules-progress.md:4` (N3-migrate) | C8 显示“从核心 task-planner ... 逐字迁移...” | 候选属实；纯迁移说明 | G1 倾向：可移出运行时参考，溯源放 git/plans |
| error-fix-prompt-forge | S89 | `templates/fix-prompt-template.md` action_hits=14 | 已 Read 模板全文；为槽位模板/DoD，非高危执行 SOP | 候选属实但高概率误报 | G3/豁免倾向：不补三联，避免污染模板 |
| progress-tracker | S89 | `references/ledger-format.md` action_hits=5 | 已 Read；命令示例参考文档 | 候选属实但非高危面 | G3：可选加一行轻提醒，不构成 P0/P1 |

## S85 脚本优先（重点对象）

| Skill | 证据 | 判定 | 说明 |
|---|---|---|---|
| md-edit-ops | `SKILL.md` 明确 CLI、JSON 指令单、预校验/原子写/报告/exit code；`scripts/md-edit-ops.ts` 存在 | **PASS** | 强脚本优先，Markdown 不是状态真值写路径 |
| todo-skill | `SKILL.md:38,53,104` 绑定 `tools/cli_todo-manager.ts`；CLI 有原子写+O_EXCL lock（C12） | **PASS** | 结构化任务状态有脚本入口；仍保留 TaskCreate/TaskUpdate 为执行面同步，合理 |
| progress-tracker | `SKILL.md:103-141` 给 jq/echo 追加模板；无专用 ledger append 脚本；drift S85 0 命中 | **G2 边缘** | 非 Markdown in-place 状态机，但结构化 JSONL 写入缺强制脚本入口；建议 P1 收敛 |
| context-corrector | 无 scripts/tools；操作对象是文档整理/SOP | **N/A（E1/E2倾向）** | 非结构化机器状态写入主路径 |
| error-fix-prompt-forge | 无 scripts；产出 markdown 任务书 | **N/A（E2）** | Markdown 为交付物 |
| iterative-optimizer | 状态文件 `plans/loop-<task-id>-state.md` 由流程维护，drift 0 | **G3/观察** | 有状态文件但未见强制脚本；本次未见 T1-T5 机械命中，建议后续关注 |
| longform-continuity | 文档/资产沉淀流程，drift 0 | **N/A** | 主要是内容创作流程 |
| media-planner | 路由索引型，无状态写脚本 | **N/A** | - |
| research-channels | 有 `scripts/project-inventory.sh`（非状态机写入，但脚本优先证据） | **PASS（局部）** | 枚举/索引层有脚本 |
| workflow-model-tiers | 规则/模板型，无状态文件写入 | **N/A** | - |

## S86 模板/示例

| Skill | 现有模板/示例 | 判定 | 缺口/建议 |
|---|---|---|---|
| context-corrector | 产出形态四行（SKILL.md:94-100） | G2 | 缺“整理收口”最小可复制记录示例（含污染面/①②③计数/grep 证据） |
| error-fix-prompt-forge | `templates/fix-prompt-template.md` 完整槽位 | PASS | 模板已给出；可补一份填充示例（E2 非必须） |
| iterative-optimizer | 输出合约表 + 状态文件字段说明 | G2 | 缺一个最小 `plans/loop-<task-id>-state.md` 示例片段 |
| longform-continuity | 项目资产包表、流程 | G2 | 缺 continuity ledger / outline 最小骨架示例 |
| md-edit-ops | 指令单 schema、示例、apply-report 字段、examples/ | PASS | 示例充分 |
| media-planner | 路由索引+规则引用 | G3/E1倾向 | 作为路由型技能可豁免重模板；若要增强可给“单元线 Lane 状态表最小示例”链接 |
| research-channels | 回执格式表、命令模板 | G2 | 缺一份完整 L4 回执最小示例文件 |
| todo-skill | JSON steps 示例（SKILL.md:62-70） | G2 | 缺 `store.json`/session-kv 最小示例与失败 blocked 记录示例 |
| workflow-model-tiers | TS 代码模板 A/B | PASS | 已有可复制模板 |
| progress-tracker | JSONL 条目示例、INDEX 结构、命令模板 | G2 | 示例分散；S87 瘦身时应保留一个最小“追加+查重+收尾”示例锚点 |

## S79 跨技能冗余审查表（只建议，不合并）

| # | 类型 | 涉及对象 | 证据 | 风险 | 建议（未授权不执行） |
|---|---|---|---|---|---|
| R1 | 规则镜像/双份维护 | `progress-tracker` Rule 30 ↔ `task-planner` 规则体系 | `progress-tracker/SKILL.md:195-200` 指向 `references/critical-rules-progress.md`；`critical-rules-progress.md:4` 自述“从核心 task-planner ... 逐字迁移”；task-planner SKILL L65/L123 仍引用 progress-tracker | 核心规则演进后卫星镜像易漂移 | 维持“核心权威+卫星引用”单一权威源；卫星文件只保留摘要+权威链接，或由生成脚本同步并加 hash 检查 |
| R2 | 职责边界重叠 | `todo-skill` ↔ task-planner 执行追踪/plan 纪律 | todo-skill 管单任务步骤拆解+TaskCreate 推进；task-planner 也管理 Phase/任务推进。两者都出现“交付前必要步骤（P0, Rule 120）”块 | 用户可能混淆“何时用 todo-skill vs task-planner” | 在两侧 SKILL 增加互斥触发边界一句：复杂多阶段/需 plan-state 用 task-planner；轻量一次性拆解用 todo-skill |
| R3 | 模板/流程重复 | `error-fix-prompt-forge` fix-prompt 模板 ↔ task-planner/subagent 派发契约 | error-fix-prompt-forge 定义单 S-unit、绝对路径、验收、回滚；这些约束与 task-planner 派发契约高度同构 | 两处契约更新不同步 | 保留 error-fix-prompt-forge 作为“排查后修复任务书”专用模板，但显式声明“字段对齐 task-planner 派发契约，冲突以 task-planner 为准” |
| R4 | 长文连续性重复 | `longform-continuity` ↔ task-planner Rule 107 / 媒体/写作模板 | longform-continuity SKILL 与 media-planner 47.7 均指向 Rule 107/资产包/回写 | 规则散落在技能与规则文件中，易出现口径漂移 | 将 Rule 107 作为权威；技能只保留执行 SOP，媒体侧只保留指针 |
| R5 | 通用交付块重复 | 10/10 skills 均含“交付前必要步骤（P0，Rule 120）” | C4：10/10 命中 | 统一维护成本高；规则更新需改多处 | 可接受的受控重复（入口可执行摘要）。建议建立统一片段源+同步检查，不建议手工漂移 |
| R6 | S87 wiring 缺口模式 | 10/10 skills 缺 S87 wiring 标记；10/10 `config_not_externalized` | drift entry_budget.wiring_missing + drift_issues | 合规扫描噪音，后续自动门禁误伤 | 先定义“轻量技能豁免条件”；符合则加豁免登记，不符合再补 wiring |

## 结论

- **P0 确认**：`progress-tracker` S87 入口超预算（10189B > 10000B）且缺 S87 wiring；必须先出瘦身映射后才能进入修复实施。见 TOOL-01。
- **P1 确认**：`error-fix-prompt-forge` 模板指针缺 S90 触发三要素（TOOL-04）。`progress-tracker` 存在 S85 结构化写入脚本化不足的治理缺口（TOOL-02）。
- **P2 候选/观察**：S88 7 条候选需人工定性（TOOL-03）；S89 两条候选倾向误报/轻提醒（TOOL-05/06）；md-edit-ops S76 RMW 无锁为候选（TOOL-07）；10/10 config_not_externalized + S87 wiring 缺失为审计口径观察项（TOOL-08）。
- **S92**：10 个技能全部 PASS，无超 30000B 子文档。
- **S90**：media-planner/research-channels/progress-tracker 指针三要素齐备；error-fix-prompt-forge 模板指针缺触发。
- **S79**：主要冗余风险集中在 progress-tracker 与 task-planner Rule 30 镜像、todo-skill/task-planner 职责边界、Rule 120 通用块多处重复。只建议，不合并。

## 未验证项

- 未运行 `run-selftests.sh` / skill-fix 全量审计器，仅消费现有 drift JSON + 只读 grep/sed/wc。
- 未对 md-edit-ops 进行并发写实测；TOOL-07 保持候选。
- 未逐条核验全部 S88 候选是否被下游审计/溯源消费；TOOL-03 给出分级建议但不直接定 FAIL。
