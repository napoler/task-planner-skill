# 计划材料包 — task-spec-consumption-chain-20261126（规范消费驱动链）

> 本文件=主进程交给 Plan Writer 的计划期材料包（路径 + 摘要）。用户已通过 ExitPlanMode 批准下方「已批准计划」，Plan Writer 的任务是把它落成合规的计划文件（plan-state.json 权威源 + render），不是重新设计。

## 0. 坐标

- 仓库根（主检出，只读参照）：`/mnt/data/dev/task-planner-skill`
- 隔离工作树（全部代码改动在此）：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`，分支 `wt/task-spec-consumption-chain-20261126`（自 master 86f805bd）
- 计划目录：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126`
- 技能源：`skills/task-planner/`（核心）+ 卫星 `skills/task-dispatch/`、`skills/verification-gate/`、`skills/task-discipline/`、`skills/plan-template-kit/`、`skills/plan-template-advisor/`
- 用户原话：`user-session-log.md` #1（原始指令）、#2（AskUserQuestion 两项裁决）、#3（计划批准）

## 1. 用户原话（逐字，权威面在 user-session-log.md）

- #1：整个任务执行混乱 比如 sess_8ef5b202-3ff3-4946-b97e-40236e36bbd7 会话中 是一个混乱无比 比如 执行了任务小说创作完全不符合规范  一直乱执行  命名混乱 句子节奏混乱 完全抛弃了短剧的节奏  还有就是  之前提供给的母图参考对应关系完全不使用 ,也就是完全是混乱 没有任何可用性  说明当前的skill 执行任务完全不考虑规范skill已经其他已有的资源基本判别为乱改一通产出内容基本处于垃圾,我需要的是从技能层面 彻底解决这点  记住我要的是一个可以直接给出可用产出 而不是垃圾
- #2：StoryLab 配套接线=「只做技能层，StoryLab 不动」；验收重放=「不用，只做机制级验证」
- #3：ExitPlanMode 结果=User has approved your plan.

## 2. 根因证据（十项缺口，均已盘上核实）

| # | 缺口 | 证据（主检出路径:行） |
|---|---|---|
| 1 | 规范基线不在锁定硬门里（attest 只硬性要求 需求原文/R 行/R→VC 映射/根源覆盖表 四锚） | `skills/task-planner/scripts/attest-plan.sh:311-331` |
| 2 | 规范基线只存在于 general 模板；全部创作模板没有（派生模板缺该锚仅 warn） | `scripts/check-template-principles.sh:193` vs `:229`；`templates/json/*.template.json`（mini-lite/longform-continuity 的 sec-spec-baseline=0） |
| 3 | 默认档位 mini，mini-lite 白名单禁止知识/规范区块 | `skills/task-planner/SKILL.md:52-53`；Rule 38.3/38.4（`skills/plan-template-kit/references/critical-rules-template.md`） |
| 4 | init 自身会产出错配计划：轻量档把 JSON 模板强制改成 mini-lite，而档位未声明时取 standard | `scripts/init-session.sh:826-851`、`:1216-1221` |
| 5 | 档位/模板错配不拦：plan_tier_enforce 默认 warn，且不复核“轻量模板+standard 标签” | `scripts/check-tier-consistency.sh` 头注释；Rule 38.5 |
| 6 | 项目级 `*-type.md` 创作模板被白名单拒收（只认项目级 JSON） | `scripts/check-template-type.sh:20-40` |
| 7 | 规范基线“四环绑定”全为纯文本；check-dispatch.sh/check-complete.sh 对 spec_baseline 零引用；机制只认 MK 前缀 | grep 实测 0 命中；`scripts/planctl.py:126,638-640,1274,1957` |
| 8 | 必选 todo 基线组 B1–B18 没有“规范消费”项 | `scripts/sync-todos.sh:373-430,579` |
| 9 | 粒度硬门可靠“不填”绕过：粒度三值未填报/不可解析 → SKIPPED | `scripts/check-plan-dispatch.sh:301-303` |
| 10 | plan-writer 无硬条款要求读项目规范并写进计划；派发回执无消费清单；验收门无命名/节奏/句子/参考对应必检项 | `skills/task-planner/companion/agents/plan-writer.md`；`templates/subagent_dispatch.md:106-117`；Rule 84.7 |

事故现场（他项目，只读取证，禁改）：`/mnt/data/dev/StoryLab/plans/task-diaoyou-novel-fullseason-001/plan-state.json` = `tier: standard` + `template_ref: mini-lite.template.json`，spec_baseline/knowledge/knowledge_use 全空；`task_plan.md:55-59` 五条 VC 全为计数；`:87,:96` 写小说的 S2/S3 输入栏只有产出路径。

## 3. 已批准计划（ExitPlanMode 批准原文要点）

### 设计
驱动链：init 注入+脚本扫描 → CLI 登记 → attest 拒锁 → todo B19 每轮在场 → 派发块由 CLI 生成 → 终验逐条核验表。

三条不变量：
1. 无规范基线 = 计划无效（全档位，l0-lite 零 attest 除外）。
2. 内容类计划四槽齐全：命名 / 节奏 / 语言 / 参考对应；缺槽须显式 NA + 理由。
3. 规范未逐条验真 = 不得判完成；计数型判据不能单独充当规范覆盖。

约束（用户 2026-11-23 裁决）：不加派发前拦截、不新增 hook、不改 `cli/config.json`。范围：仅本仓库 `skills/`；StoryLab 不动；不做剧集重放。

### 改动清单（逐文件，全部在工作树内）

组 1 · 采集与登记（CLI 落盘）
- `skills/task-planner/scripts/planctl.py`：新子命令 `spec-scan`（`--dry-run` 为安全默认）扫描六类候选源写入 `spec_baseline` 的 `SRC-n` 待处置行并留回执；`add/set spec-baseline` 支持 `SPEC-*`/`NA-*`（`MK*` 原样保留）与新增可选字段；新子命令 `spec-brief --sunit S<n>`；`render` 基线表增列并在 verification.md 生成「基线-产物逐条核验表」。
- `skills/task-planner/scripts/check-spec-baseline.sh`（新增，纯 bash/awk，不依赖 python/jq）：计划期九项检查 ①基线表在位 ②扫描已执行 ③无 pending ④强制登记类候选逐条有 SPEC 或 NA+理由 ⑤SPEC 行 verbatim/来源锚/判定式非空且判定式非空话 ⑥来源锚文件存在且 sha 一致 ⑦内容类四槽齐全 ⑧每个产出型 S-unit 绑定 ≥1 SPEC ⑨每个 SPEC 被 ≥1 VC 行点名；终验期 `--final`：核验表每 SPEC 一行、观测非空、证据锚非空、结论 PASS；通过写 sidecar。

组 2 · 生成面与档位
- `scripts/init-session.sh`：所有档位注入「🔒 规范基线」骨架（复用 51.1/53.1 注入函数，mini 不豁免）；初始化末尾守卫式调用 `spec-scan`；档位判定单一化（`--tier` 与 JSON 模板同源，显式 template_type/项目级模板命中时不得被轻量档改写为 mini-lite）。
- `scripts/check-tier-consistency.sh`：反向错配硬错（轻量模板+standard 标签，不受 warn 默认影响）；项目有项目级模板而选 general/mini-lite 须有 `[template-select]` 理由。
- `scripts/check-template-type.sh`：白名单纳入项目级 `*-type.md`。
- `scripts/check-plan-dispatch.sh`：粒度三值未填报/不可解析，对 JSON 原生计划由 SKIPPED 改为违规。
- `templates/json/`：`mini-lite` 加紧凑版 `sec-spec-baseline`；`longform-continuity`/`writing`/`script-dev`/`storyboard` 加全量版并从 `lineage.pruned` 移除“规范基线”。其余模板由 render 自动出块；31 个 MD variant 不动。

组 3 · 锁定与验收接线
- `scripts/attest-plan.sh`：四道前置门之后 shell-out `check-spec-baseline.sh`，不过不锁；逃生口 `--skip-spec-gate` 须交付披露（同 `--skip-goal-check` 先例）。
- `scripts/check-complete.sh`：VC-GATE 之后加 `SPEC-GATE`（shell-out `--final`）。

组 4 · 驱动点
- `scripts/sync-todos.sh`：新增 B19「规范基线闭环」（证据读 sidecar；mini 档不裁剪，同步改 `:579` 裁剪表与 `--help` 文案）。
- `scripts/lib/plan-recovery.sh`：mustkeep 增 SPEC 行。
- `scripts/zcode-userpromptsubmit.sh`（或其 plan-data 回放生成处）：回放块增规范基线行（≤8 行）。

组 5 · 派发与验收契约
- `templates/subagent_dispatch.md`：`{spec_baseline}` 行改必填，注明“由 planctl spec-brief 输出原样粘贴，禁手写/转译”；回执增逐条核验表。
- `templates/verification.md`：核验表区块。
- `skills/task-dispatch/references/critical-rules-dispatch.md` 22.4e、`skills/verification-gate/references/critical-rules-verification.md` 84.15/84.7 与 `skills/verification-gate/SKILL.md`：同步机器面口径，写明“计数型判据不得单独充当 SPEC 覆盖”。

组 6 · 文本条款与撰写者契约
- `skills/task-planner/references/critical-rules.md` 51.15 就地增补（全档位/四槽/SRC-NA/扫描回执/锁门）+ 51.1a 锚清单。
- `skills/plan-template-kit/references/critical-rules-template.md` 38.3（mini 白名单加规范基线）、38.6（内容类不自动降档）；`skills/plan-template-kit/references/template-mapping.md`（项目级模板优先）；`skills/plan-template-advisor/SKILL.md`。
- `skills/task-discipline/references/critical-rules-discipline.md` 106.7；Rule 85 输入素材归入 reference 槽。
- `skills/task-planner/SKILL.md`：SOP 增 `spec-scan`/`spec-brief` 两行调用 + 索引/摘要行。
- `skills/task-planner/companion/agents/plan-writer.md`（仅 prompt 正文，不动 model/frontmatter）：新增必填产出“逐条处置扫描候选、内容类四槽齐全”。
- 仓库 `AGENTS.md` 规则区间、`CHANGELOG.md`。

组 7 · 测试
- 新增 `scripts/selftest-spec-baseline.sh`（正例/负例 + 事故形态夹具），登记 `scripts/selftest-registry.tsv`。
- 更新受影响 pin：`selftest-plan-tier.sh`、`selftest-template-*.sh`、`selftest-dispatch.sh`。

### 验证（机制级）
1. 语法：`bash -n` / `python3 -m py_compile` 全过。
2. 新 selftest ± 用例全过。
3. 变异复演：事故形态夹具（mini-lite+standard、无基线、VC 全计数、S3 粒度未填）→ attest 必须拒锁；补齐四槽 SPEC+绑定 S-unit+核验表 → 放行；删核验表 → check-complete 必须 FAIL；逐步留原始输出。
4. 全量回归：`run-selftests.sh --fresh`，FAIL 集合与 master 基线对照零新增。
5. 只读干跑：`spec-scan --dry-run` 对 StoryLab 跑一次（不写盘），能扫出 AGENTS.md、creation-rules.md、cards/collection-grid-map.md、bible.md。
6. 新会话冒烟：临时夹具项目 init → spec-scan → attest 的拒锁与放行两种结局。

### 部署（计划批准即授权）
`smart-merge-back.sh --deploy`（5 个部署位）→ `.agents` 位文件级同步 → `install-companion.sh` 同步 plan-writer → `TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh` → 逐文件 diff 确认变更文件在各部署位 diff=0。

### 不在本次范围
StoryLab 任何文件；剧集重做；派发前拦截/新 hook/cli/config.json；knowledge-brief 与 user-session-log 空模板问题（另案）；事故会话 sess_8ef5b202 仍在运行，不触碰。

## 4. 实现规格（各执行体共同遵循，保证三处实现口径一致）

### 4.1 数据模型（plan-state.json → `spec_baseline[]`）
- 既有字段保留：`id`（键）、`verbatim`、`anchor`、`rule`、`sha`。
- 新增可选字段：`kind`（naming|rhythm|language|reference|hard）、`check`（可执行命令）、`applies`（逗号分隔 S-unit id 或 `*`）、`src`（对应 SRC id）、`result`（pending|PASS|FAIL）、`observed`、`cls`（must|ref，仅 SRC 行）、`origin`（agents|agents-path|convention|template|skill|requirement|asset）。
- id 前缀约定：`SRC-<n>` 待处置候选（rule 固定 `pending`）；`SPEC-<nn>` 规范约束；`NA-<n>` 候选不适用（verbatim=理由，src=对应 SRC；或 kind=被豁免的槽）；`MK<n>` 既有必保事实，行为不变；哨兵行 `none-justified`（无任何基线候选时的显式声明，verbatim=理由）。
- 槽位中文标签（render 用）：naming=命名、rhythm=节奏、language=语言、reference=参考对应、hard=硬约束。

### 4.2 MD 视图（render 产物，门读它）
- 规范基线表：保留既有 5 列顺序，右侧追加 `槽/类别 | 校验命令 | 适用S-unit | 结果`。**改表头前先 grep 全部 MD 表消费方**（attest/check-complete/git-baseline/plan-recovery 等），不得破坏既有解析。
- verification.md 核验表标题：`## 基线-产物逐条核验表（Rule 84.15）`；每行 `| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |`。
- spec-scan 回执行：`[spec-scan] n=<k> must=<a> ref=<b> at=<ISO8601>`（经 planctl 写入 findings，render 进 findings.md）。

### 4.3 sidecar（计划目录，仿 `.git-baseline.json` 先例）
- `.spec-scan.json`（spec-scan 写）：`{"at","project_root","must","ref","candidates":[{"id","path","cls","origin","sha"}]}`。
- `.spec-baseline.json`（计划期门通过写）：`{"status":"PASS","spec":n,"na":n,"src":n,"at"}`。
- `.spec-final.json`（终验门通过写）：`{"status":"PASS","spec":n,"pass":n,"at"}`。

### 4.4 `check-spec-baseline.sh <plan-dir> [--final]`
- 纯 bash + grep/sed/awk/wc；exit 0=通过 / 1=不通过 / 2=输入缺失；stdout 前缀 `[spec-baseline]`，每条失败原因一行。
- 内容类判定=模板类型 ∈ 内容组（longform-continuity、writing、script-dev、storyboard、character-design、prompt-struct、video-prompt、image、video、video-fix）∨ 存在执行体 ∈ 内容执行体组的 S-unit；两组清单置于脚本顶部单一位置。项目级模板 meta 声明 content 同样计入。
- 判定式“非空话”：须含比较/存在性判据（`≤ ≥ < > = := ⊆ ∈ grep wc diff sha` 等任一），拒纯散文（“遵守规范/符合要求/人工确认/reviewer 通过”）。
- l0-lite（零 attest）自然豁免；其余档位一律检查。

### 4.5 `planctl.py spec-scan --plan-dir <dir> [--project-root <root>] [--scope <p1,p2…>] [--dry-run]`
- 候选六源：①项目指令文件 `AGENTS.md`/`CLAUDE.md`（must）及其文本中存在的路径（ref）②约定规范目录 `docs/standards/`、`.zcode/specs/`、`openspec/specs/`、`standards/`（存在才扫，must）③项目级计划模板目录（ref）④项目级技能 `.zcode/skills/*/SKILL.md`、`.claude/skills/*/SKILL.md`（ref）⑤需求行文本中存在的路径（must）⑥产出路径（scope 或 scope_limits）祖先目录 ≤3 层内的设定资产：`bible*`、`canon*`、`continuity*`、`cards/`、`*-map.*`、`*registry*`（must）。
- `--dry-run` 只打印不落盘（安全默认语义：未显式 `--write` 时一律 dry-run）。

### 4.6 `planctl.py spec-brief --plan-dir <dir> --sunit S<n>`
- 输出「规范携带块」：首行 `【规范携带块｜Rule 22.4e｜CLI 生成，禁改写/转译】`；其后每条适用 SPEC 一行 `SPEC-nn <判定式> ｜源 <anchor> sha:<前8>`；末行回执要求 `回执必须含逐条核验表：\`SPEC-nn | 观测:… | PASS\`；缺表=本单元不成立。`；无适用行时输出 `spec_baseline:none(经 spec-scan 确认 n=<k>)`。

### 4.7 B19 证据串
`spec-scan=<k>(must:<a>/ref:<b>) baseline=PASS(spec:<m>) final=PASS(<p>/<m>)`；任一 sidecar 缺失=空串（fail-closed，同 B12–B18 先例）。命令列：`bash <scripts>/check-spec-baseline.sh --final <plan-dir>`。

### 4.8 工程约束
- 新 shell 脚本顶部 `set -euo pipefail`；既有脚本沿用其原有 `set` 口径与注释风格。shell 脚本不得依赖 python/jq（check-spec-baseline.sh 纯 bash）。
- Python 3.8+，仅标准库；CLI 新参数一律带默认值，不改既有行为。
- 注释=What+Why 双层，注明日期与任务号；禁删既有注释。
- 不新增 hook、不改 `~/.zcode/cli/config.json`、不加派发前拦截（check-dispatch.sh 不动）。
- 新规则编号：无（51.15 就地增补），计划不声明 `new_rule`。

## 5. 计划文件落盘要求（Plan Writer 产出契约）

1. 一律 `planctl.py add/set … ` + `render` 写入，禁手工 Edit/Write 四个派生 MD（task_plan/findings/progress/verification）。
2. `requirements`：R 行逐字锚 user-session-log #1/#2/#3（双锚 #N）。建议拆分：R1 原始指令（技能层彻底解决规范不消费）、R2 范围裁决（只做技能层/StoryLab 不动）、R3 验收裁决（机制级验证）。
3. `goals` + `vcs`：standard 档 VC≥5，每条 VC 必须带可执行 Verify command（纯命令，无反引号包裹），并与 R 行构成双向 R→VC 覆盖。建议 7 条：VC-1 语法；VC-2 新 selftest；VC-3 变异复演·拒锁；VC-4 变异复演·放行与未完成判定；VC-5 全量回归零新增 FAIL；VC-6 StoryLab 只读干跑命中四文件且其 `git status --short` 零变化；VC-7 部署对账（verify.sh + 各部署位 diff=0）。
4. `phases` + `s_units`：按组 1→组 2→组 3→组 4+5→组 6→组 7 列 Phase；S-unit 表 10 列齐全，Executor 字段只写执行体名（如 general-coder / Code Assistant / executor / Verifier / critic），粒度三值按 `Nf/Nl/Nmin` 实填、时长写 `NNmin`，不得留空（本次正是要堵“留空绕过”）。执行体路由建议：planctl.py=general-coder；check-spec-baseline.sh=Code Assistant；init-session.sh=general-coder；三个 check 脚本=Code Assistant；attest/check-complete=Code Assistant；sync-todos/recovery/userpromptsubmit=general-coder；模板与条款批量同步=executor；selftest=Test Engineer 或 general-coder；独立复核=Verifier；计划审计=critic。每个 S-unit 文件数/行数/时长不得超过 `skills/task-planner/config.json` 的 step_max_* 上限（先读配置再拆）。
5. `spec_baseline`：本计划自身按 Rule 51.15 登记——MK 行登记被修改既有文件的必保事实（例：attest 四锚硬门逻辑保留、sync-todos B1–B18 行为不变、check-template-type 的 general 恒合法、init 非 mini 档既有行为逐字节不变、check-dispatch.sh 不改）；SPEC 行登记约束本任务的规范（例：用户 2026-11-23 裁决=不加派发前拦截/不新增 hook/不改 cli/config.json；仓库 AGENTS.md 编辑约束=shell 不依赖 Python、CLI 向后兼容、plan-state.json 权威；宪法 §十一=worktree 隔离+合并回 master）。
6. `scope_limits`：allow=组 1–7 列出的文件（工作树内）+ 本计划目录；deny=StoryLab 全部路径、`~/.zcode/cli/config.json`、check-dispatch.sh、31 个 MD variant、其他 worktree、事故会话产物。
7. `fmea`：至少 4 条（门过严误伤存量计划 / selftest pin 大面积漂移 / 部署位与源仓不一致 / hook 回放块超长），RPN>100 者须有预设兜底动作。
8. `progress_baseline`（Rule 111）：登记交付物清单（新脚本、新 selftest、变更文件数），禁倒退。
9. `decisions`：含一行 `[intent-switch] 旧=task-tier-deadzone-fix-20261125（他会话所有，4/4 Phase complete）新=task-spec-consumption-chain-20261126 触发=原话#1 判定=D 确认=ExitPlanMode批准 时间=<ISO8601>`；另登记：enforce 为默认（`--skip-spec-gate` 须披露）、plan-writer 仅改 prompt 正文、模板只改 5 个 JSON、不做派发前拦截。
10. `output_examples`（Rule 113/113.10，项目级强制）：先读 `skills/task-planner/references/critical-rules.md` Rule 113.10 与权威示例 `examples/json-template-upgrade/review.md`，按其形态登记本任务产出示例（规范基线表、attest 拒锁输出、B19 todo 行、spec-brief 派发块、核验表），含同结构占位模板与审查命令。
11. `knowledge-brief.md`：五段必须来自实际 Read 过的源（上述证据文件），§5 材料包索引指向本文件与证据路径。
12. 隔离决策：worktree 路径与分支如 §0；`bash <skill>/scripts/check-conflicts.sh` 结果由你起草判读（主进程复核）。

## 6. Plan Writer 边界

- 只写本计划目录内的文件；不修改仓库任何其他文件（含工作树）；不运行 `init-session.sh`/`attest-plan.sh`/`set-active-plan.sh`/`plan-created.cjs`（会话绑定脚本归主进程）。
- 不调子代理；不重新设计已批准方案；发现方案与盘上事实冲突时列入 `open_questions` 交回主进程，不自行改方案。
- 返回八字段：`status / acceptance / files / evidence / checkpoint / findings_written / blockers / confidence`，字段后禁附加内容；checkpoint 落 `subagent-state/01-plan-writer.md`。
