<!-- template_type: project-cleanup -->
<!-- template_meta: {"type": "project-cleanup", "name": "项目清理", "summary": "规划层模板（执行引擎=Skill(sync-cleanup)）；清理临时文件、整理临时文档、冗余文件盘点与留存价值判定；删除永不自动执行。", "scenarios": ["清理临时文件", "整理临时文档", "冗余文件盘点", "垃圾文件判废", "已完成取证文档处置", "项目精简"], "features": ["临时文件盘点", "留存价值四问", "四态处置", "回滚登记", "临时文档判废"]} -->
<!-- JSON 模板源(task-project-cleanup-20261211)：skills/task-planner/templates/json/project-cleanup.template.json — 本 MD 为教学/临时视图；权威源=plan-state.json 的 template_doc/template_checks；勾选请用 python3 <skill>/scripts/planctl.py set --section template_checks ... -->
<!-- 适用场景: 项目级临时文件/临时文档/冗余垃圾盘点、留存价值判定、安全处置登记（执行引擎=Skill(sync-cleanup)，本模板只做规划层） -->
<!-- 触发关键词: 清理临时文件/整理临时文档/冗余文件盘点/垃圾文件判废/项目精简/取证已完成文档处置 -->
<!-- 推荐 subagent: executor(fresh) 只读盘点 + verifier 独立抽验；主进程仅编排/簿记/Read（验证独立性铁律），唯一写例外=Phase 3 受控 mv -->
<!-- execution_lane: L1 -->

# Task Plan: [项目清理任务名称]
<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version=2 pruned="用户需求原文,根源覆盖表,不变量声明区,规范基线,进度产出基线,CodeReview配置,双轮质检与同步完整性声明,核心目标达成裁决,变更标注表,核心问题定义,调研需求与检索计划,证据面清单,NextStep,工具选择与编排,防倒退终检,收尾回读梳理记录,收尾对齐与清理,隔离决策,FMEA预演,原生Todo同步,KeyQuestions,DecisionsMade,ErrorsEncountered,DriftLog,委派统计,SubagentHandoff登记表,Chain区块交接配置" pruned_reason="variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）；🔍 本地调研、🌐 网络调研、🧩 输出示例与格式契约 三个强制锚不得入 pruned（防 pruned_allows 假合规）" -->
<!-- planctl 派生口径：本骨架数据经 planctl.py add/set 写入 plan-state.json 后 render 派生 task_plan.md 视图；直接填写会在首次 render 被覆盖 -->

<!-- plan_tier: standard -->
## Skill Activations
- sync-cleanup: 执行引擎（只消费 sweep-garbage.sh --dry-run 报告；禁用 --execute） | Phase 1-3 | 需盘点临时产物时
- verifier: 独立抽验（验证独立性铁律） | Phase 4 | 终验时

## Goal
[一句话:清理哪个项目(路径)的哪些临时文件/临时文档，达成什么终态(每项有留存判据+四态处置+from→to 回滚登记，零物理删除)]

<!-- 机制画像(Rule 37.3 通用组)：仓内文件面盘点+trash 可逆处置，无代码功能变更；本类型走 content_quality 门控，不硬套 Code Review Gate；mini 档豁免 -->

## ✅ Verification Contract

| # | 判定标准 | 验证方式（可执行命令） | 证据路径 |
|---|----------|------------------------|----------|
| VC-1a | sweep 盘点项零漏入 | `python3 -m json.tool <plan>/sweep-report.json >/dev/null && miss=$(jq -r '.items[].path' <plan>/sweep-report.json \| while IFS= read -r p; do grep -Fq -- "$p" <plan>/findings.md \|\| printf '%s\n' "$p"; done); test -z "$miss"`（逐项成员判定，非行数比较） | `findings.md` 盘点表 |
| VC-1b | 注册表临时文档零漏入 | `grep -vE '^[[:space:]]*#|^[[:space:]]*$' <root>/.cleanup-registry.tsv` 展开后逐条 ∈ findings（缺表写 `[none: registry absent]`） | `findings.md` 注册表节 |
| VC-2 | 每项有判据与处置态 | `grep -cE '^\| .*\| (retain\|relocate\|propose-delete\|escalate) ' <plan>/findings.md` == items 行数；hints 行标 `hint-only` 单独计数 | `findings.md` |
| VC-3 | relocate 目标在项目根 trash/ | `cd "$ROOT"; rp=$(realpath -m "$ROOT/$to"); case "$rp" in "$ROOT"/trash/*) : ;; *) echo BAD ;; esac` → BAD=0；其余态查 `from` 存在 | `<plan>/rollback-map.md` |
| VC-4 | 回滚登记可复现 | checklist 中 relocate 项抽样 `min(3,N)` 条 `ls -l <to>` 命中（N<3 全查） | `<plan>/rollback-map.md` |
| VC-5 | 门 rc=0（FAIL 集差分） | `bash "${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../task-discipline/scripts/check-temp-hygiene.sh" <plan>` / `bash "${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../sync-cleanup/scripts/check-sync-cleanup.sh" <plan>` / `bash "${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/check-template-type.sh" <plan>/task_plan.md`（经 skill 根解析，换项目可移植） | `verification.md` |
| VC-6 | 模板可被发现且排第一 | `bash "${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/template-catalog.sh" list --scope all --recommend '清理临时文件' --json \| jq -e '.templates[0].type == "project-cleanup"'` | `verification.md` |
| VC-7 | FAIL 集零新增 | 动工前 baseline FAIL 集 vs 动工后同命令输出 diff 为空 | `<plan>/baseline/` |
| VC-8 | 零物理删除/零 git 破坏面 | 行内扫描 `rm\|unlink\|shred` == 0；git 子命令只读 allowlist；`find -delete\|-exec rm` == 0；`--execute` == 0（argv 日志 commands.log） | `<plan>/commands.log` |
| VC-9 | 注册表声明全部并入 | `.cleanup-registry.tsv` 命中行按 path_glob 展开后逐条 ∈ findings（与 VC-1b 同一判据，双锚留痕） | `findings.md` |

> **验证独立性铁律（延续 v108 用户 P0）**：全部验证由全新独立子代理执行；主进程仅编排/簿记/Read 结论。

- **终验规则**：全部 VC 通过 → COMPLETE；VC-3 失败=迁移出 trash → P0 回滚；VC-8 失败=发生物理删除或 git 破坏 → P0 回滚+报告用户；VC-6 失败=模板成摆设 → 修 summary/scenarios 后重验。
- **VC-8 残余风险声明**：该判据是 denylist 守卫而非沙箱；任意解释器（如 `python3 -c`）或未列入的包装器不在保证范围。后续加固方向=Phase 顶层命令 allowlist，不属本模板范围。

## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）

> **规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
> **执行体**：Skill("research-channels")；第 0 步 `bash {{TASK_PLANNER_ROOT}}/scripts/project-inventory.sh --check`；一键四层 `bash {{TASK_PLANNER_ROOT}}/scripts/research-sweep.sh --layers local,history,corpus`
> **产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）

| 调研点 | 通道层 | 本地锚(path:line) | 结论 |
|--------|--------|-------------------|------|
| sync-cleanup 五类盘点 | 1 声明源 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../sync-cleanup/references/protocol.md:52-60` | 复用 category token；hints 只提示 |
| 判废可逆与 trash | 1 声明源 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../task-discipline/references/critical-rules-discipline-part16.md:39` | Rule 127.5：mv trash、不物理删受管文件、不动 git |
| 废弃内容隔离 | 1 声明源 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../task-discipline/references/critical-rules-discipline-part07.md:57` | Rule 73.5：废弃内容只入 deprecated.md |
| 保留判据锚 | 1 声明源 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../task-discipline/references/critical-rules-discipline-part12.md:43-51` | Rule 114.x 限对齐类计划，本模板不误用 |
| 既有模板近亲 | 1 声明源 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/variant/memory-hygiene-type.md:1-6` | 仅记忆目录，不覆盖项目文件 |

## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）

> **规格**：Rule 75.3（现成方案优先）· 75.4（GitHub 优先）· 75.10（降级链）· Rule 130（调研先行与来源等价）
> **执行体**：Skill("plan-research-router")（Web/GitHub 路由）；8 源 URL 与决策依据已内联（引文摘录见理由列），不依赖任何候选期临时路径
> **轮子检查**：候选落 research[]：note 含 [wheel-check] + decision=reuse\|adapt\|build
> **不可用兜底**：`probe-channel.sh --channel network` 留 UNREACHABLE → 允许参考等价，禁凭无锚记忆断言

| 调研点 | 外部锚(URL) | 决策 | 理由 |
|--------|-------------|------|------|
| 保留判据应为价值而非年龄 | https://www2.archivists.org/glossary/citation/records-retention-periods-generally-will-be-based-on-several-factors-%C2%B6-operational | adapt | SAA 四因子映射为项目内判据，排除「看起来旧」 |
| record value 定义：价值决定留存 | https://dictionary.archivists.org/entry/record-value.html | adapt | 保留判据=价值函数，而非文件年龄 |
| 保留 = 仍有引用或最近基线 | https://docs.gitlab.com/ci/jobs/job_artifacts/ | adapt | 可机械判定的「仍被引用」定义 |
| 临时/派生文件应有留存期 | https://docs.github.com/en/organizations/managing-organization-settings/configuring-the-retention-period-for-github-actions-artifacts-and-logs-in-your-organization | adapt | 默认留存期+可配区间+不追溯三段式 |
| 移入 trash 才是默认删除 | https://specifications.freedesktop.org/trash/latest | reuse | 回滚登记字段采用 Path/DeletionDate，禁无确认永久删 |
| 清理须先预览、只清未受管 | https://git-scm.com/docs/git-clean | reuse | `-n` 预览、`-X` 只清 ignored、保留手工文件 |
| ignore ≠ 删除，受管文件不受影响 | https://git-scm.com/docs/gitignore | reuse | 先分类受管/非受管再判清理 |
| 老化阈值 + 显式排除清单 | https://man7.org/linux/man-pages/man5/tmpfiles.d.5.html | adapt | 只借规则形态，不借自动执行语义 |

## ⚠️ 执行范围限制

| 类别 | 允许的文件 | 禁止 |
|------|------------|------|
| 项目文件盘点面 | `<project-root>/` 下按 `.cleanup-registry.tsv` 与 sweep 报告列明的路径（只读 grep/ls/stat） | 盘点阶段改写任何受管文件 |
| 判废处置面 | `mkdir -p <project-root>/trash/` + `mv`（重名 `.N`） | 物理删除、清空 trash、git clean/rm/checkout/reset/restore/stash/switch |
| 计划产出面 | `<plan-dir>/findings.md` / `rollback-map.md` / `sweep-report.json` | 未授权覆盖既有受管文档 |
| 内容侧声明面 | `<project-root>/.cleanup-registry.tsv`（项目侧声明临时文档） | 在模板内硬编码目录/类型清单 |

- **强制约束**：①只消费 `sweep-garbage.sh --dry-run` 报告，**禁用 `--execute`**；②`tmp_task_artifact` 一律 relocate，覆盖 sweep 文档的 `rm` 处置；③`worktree_residue`/`trash_audit` 为 hint-only，不动 git、不清 trash；④删除类处置**永不自动执行**，只写「删除建议」节交用户裁决；⑤每条处置必附验证锚（file:line 或命令+关键输出 ≥10 字符）。

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）

> 列出依赖的注册表/规则条款/既有机制，Phase 1 开工前逐项确认；`必读` 项缺失 → STOP 记入 findings.md Errors。

| 类别 | 名称/主题 | 定位（路径/URL/commit） | 必读级别 | 已确认 |
|------|-----------|-------------------------|----------|--------|
| 项目侧注册表 | .cleanup-registry.tsv | `<project-root>/.cleanup-registry.tsv`（缺表合法，记 `[none]`） | 必读 | ☐ |
| 既有执行机制 | sync-cleanup 协议与 sweep 报告 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../sync-cleanup/references/protocol.md` | 必读 | ☐ |
| 规则锚 | 127.5/100.6/73.5/100.9 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/../task-discipline/references/critical-rules-discipline-part*.md` | 参考 | ☐ |
| 外部调研 | 8 源记录 | 本模板「🌐 网络调研」表内联 8 条 URL（S1–S8） | 参考 | ☐ |

- [ ] KN-知识源已确认

**填写规则**：① `定位` 可唯一定位；② 必读项缺失 → STOP 并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
## Current Phase
Phase 1

- **工具选择与编排(Rule 40)**：Phase 1 派 executor(fresh) 做只读盘点（大体量原料隔离 context）；Phase 4 派全新 verifier 重跑抽样锚与机械门；Phase 执行 shell 开 xtrace 写 commands.log，门控/验证命令在独立未 trace shell 执行。

## Phases

### Phase 1: 范围基线（只读）
- [ ] 定位 project-root 与 registry；跑 `sweep-garbage.sh --dry-run` 产出 sweep-report.json
- [ ] 确认知识储备必读项（勾选 KN-知识源已确认）
- [ ] 落基线 `git status -sb` 与 FAIL 集快照
- **Status:** pending
- **Executor:** executor（fresh）
### Phase 2: 盘点与保留判据
- [ ] C1 合并 sweep items 与 registry temp_document 行成 findings 盘点表
- [ ] C2 四问逐条判定，列证据锚（≥10 字符）
- [ ] hints 行标 `hint-only`，不参与四态
- **Status:** pending
- **Executor:** executor（fresh）
### Phase 3: 处置与回滚登记
- [ ] C3 四态逐条落定；删除建议只进「删除建议」节
- [ ] C4 from→to 映射覆盖全部盘点项（relocate→trash 实际目标，其余 to=from）
- [ ] rollback-map.md 记 Path/DeletionDate
- **Status:** pending
- **Executor:** 主进程（例外理由：mv 属受控 ops，盘点仍派 executor）
### Phase 4: 独立验证与收尾
- [ ] 全新 verifier 重跑 VC-1a/1b/2/3/4/8 抽样锚
- [ ] 派 drift-checker 偏移检查（Rule 61 载体）
- [ ] FAIL 集差分零新增
- **Status:** pending
- **Executor:** verifier（fresh）+ 主进程（例外理由：簿记与终验）

## 📋 清理协议（本模板核心合约 — C1–C5）

- **C1 盘点表（落 findings.md）**：类目直接复用 `sweep-report.json` 的 category token：`tmp_task_artifact` / `managed_temp_suffix` / `session_state_residue` / `worktree_residue`(hint-only) / `trash_audit`(hint-only)；非后缀临时文档双源发现：①`<project-root>/.cleanup-registry.tsv`（五列：category/path_glob/retention_basis/owner/declared_on；`grep -vE '^[[:space:]]*#|^[[:space:]]*$'` 发现；registry 须由项目侧维护，模板不自带生成器）②sweep 的 `session_state_residue`。缺表写 `[none: registry absent]`，此时 VC-1b/VC-9 按空集合 PASS，但「整理临时文档」类任务须在 findings 显式写「无此类文件（用户确认）」方可判完成，防空洞通过。每行字段=路径/类别/体量/最后修改/来源任务/取证状态/处置候选/证据锚(≥10 字符)。机制零写死。
- **C2 保留判据四问（任一命中即保留或升级，不判废）**：①仍被引用/最近基线（GitLab：latest + most recent successful pipeline）？②留存价值 retention value（SAA 四因子：运营需要/法规要求/法律保全/历史价值；S6 价值定义）？③受管/用户新增资产且非明显过程垃圾（Rule 100.8 固化载体语义 + gitignore ignore≠delete）？④应然内容（规则/纪律/「以后必须…」）→ 必须迁规则载体，不得直接删（Rule 100.9）。废弃内容只入 `deprecated.md`（Rule 73.5）；证据消费查 `evidence_faces`/97.8.x；**不误用 Rule 100.8/A9/114.3 作保留判据**。术语用 retention value，不用未取到权威定义的 "forensic value"。`retention_basis` 只是候选元数据，不预判处置。
- **C3 四态处置（sweep 原文处置列并列）**：`retain`（附证据免动；门① changes 的 `keep:` 属另一门，不互替）/ `relocate`（mv 到 `<project-root>/trash/`，重名 `.N`；Rule 100.6+127.5；sweep 对 `tmp_task_artifact` 原文处置=`--execute 时 rm`，本模板一律 relocate 覆盖，禁用 `--execute`）/ `propose-delete`（只写「删除建议」节交用户裁决，永不自动执行）/ `escalate`（应然内容迁规则载体后再议）。`worktree_residue`/`trash_audit` 为 hint-only，无处置态。
- **C4 回滚登记**：全部盘点项写 from→to；relocate 的 to=trash 实际目标（含 `.N`），其余 to=from；字段含 freedesktop Trash Spec v1.0 的 `Path` + `DeletionDate`、批次 id、基线 `git status -sb`、worktree 分支；trash 回取须登记唯一例外（误删/误判废）。
- **C5 验证门复用（不新造）**：`check-temp-hygiene.sh` / `check-sync-cleanup.sh` / `check-template-type.sh` / `template-catalog.sh recommend` / 独立 verifier 重跑抽样锚 / drift-checker；VC-8 见上方残余风险声明。

## Notes
- **铁律**：删除永不自动执行（C3）；只消费 dry-run 报告、禁 `--execute`（C1/C3）；三个强制锚（🔍 本地调研 / 🌐 网络调研 / 🧩 输出示例与格式契约）不得入 pruned（防 pruned_allows 假合规）；每 2 个 Phase 完成派 drift-checker（Rule 61）。
- **禁用词**：模板正文不写 `TBD`/`示例略`/`同上`/ASCII 三点省略号（Rule 113.10 门）。

## 🎯 Goal 单元表（Rule 66.1 — attest 获批后填写）
| goal-id | 任务名 | 目标（≤1 句） | 完整验证方式（可复现） | 对应 S-unit/Phase | 状态 |
|---------|--------|--------------|------------------------|-------------------|------|
| G1 |  |  |  |  | pending |

## Phases 派发表骨架（S-unit 10 列固定列序——check-plan-dispatch.sh $4/$5/$7/$8 定位，禁增列/禁单元格管道转义）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|----|------------|------------------------------|-------------------------|--------------|----------|------------|----------|----------|------|
| S1 | （A6） | 继承 |  |  | 10min | 1f/10l/10min | sync-cleanup | - | pending |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|------|-----|
| `total` | n/a（盘点项数按 findings 表实测） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:无共享写 / Q3:能 |
| `rollback_point` | worktree 分支，合并前可弃 |

## 🧩 输出示例与格式契约（Rule 113）
> **展示义务（Rule 113.10 · 项目级强制）**：权威形态=`examples/json-template-upgrade/review.md`（稳定路径）；本模板自行内联完整示例、同结构占位模板与审查命令（见下方 fenced 块），不引用任何候选期临时产物。
> 必填：本类型计划中凡声明输出格式/结构的交付物，均在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 planctl.py add 写入），由 render 派生。禁无样例声明。

| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|--------|------|---------------------------|-------------------------------|---------|
| findings 盘点表 | Markdown 表 | 见下方示例代码块 | 见下方模板代码块 | VC-1a, VC-1b, VC-2 |
| rollback-map 回滚映射 | Markdown 表 | 见下方示例代码块 | 见下方模板代码块 | VC-3, VC-4 |

**完整示例（可直接查看、可比对）**：

```markdown
| 路径 | category | 体量 | 最后修改 | 证据锚 | 处置 | sweep 原文处置 |
|------|----------|------|----------|--------|------|----------------|
| tmp/old-draft.md | tmp_task_artifact | 2.1K | 2026-11-02 | ls -l 命中 mtime>7d | relocate | --execute 时 rm |
| docs/sess-notes.tmp | temp_document | 840B | 2026-10-28 | registry 行 declared_on=2026-10-28 | propose-delete | 无（项目侧声明） |
| worktrees/wt-old | worktree_residue | 1 目录 | 2026-11-05 | git worktree list | hint-only | 人工 remove |
```

```markdown
| Path | DeletionDate | 批次 | 基线 commit | 至 |
|------|--------------|------|-------------|-----|
| tmp/old-draft.md | 2026-12-11T09:00:00Z | B1 | cdaaa939 | trash/old-draft.md |
```

**可复用模板（占位符版，供执行期复制）**：

```markdown
| 路径 | category | 体量 | 最后修改 | 证据锚 | 处置 | sweep 原文处置 |
|------|----------|------|----------|--------|------|----------------|
| <PATH> | <CATEGORY> | <SIZE> | <YYYY-MM-DD> | <EVIDENCE_ANCHOR> | <DISPOSITION> | <SWEEP_ORIGINAL> |
```

```markdown
| Path | DeletionDate | 批次 | 基线 commit | 至 |
|------|--------------|------|-------------|-----|
| <PATH> | <ISO8601> | <BATCH_ID> | <BASE_SHA> | <TRASH_TARGET> |
```

填写纪律：① 示例与模板字段集/层级一致；② 示例自包含可查看（表格有表头+≥1 行数据）；③ 无格式交付物写 `none-justified（理由）`，禁留空；④ 示例 vc_refs 至少映射 1 个已存在 VC。
