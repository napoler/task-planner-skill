#!/usr/bin/env bash
# lib/install-stub.sh — Install a full copy of task-planner (scripts/references/templates/config)
# into each host stub dir.
#
# [task-v131 M-1, 2026-10-05] 口径修正 (Rule 45): 原头注释「Install per-tool thin stub that
# delegates to canonical」与实盘不符——对齐审计 (memory/align-audit-2026-10-05.md M-1) 核实
# 实盘=全量副本同步: 安装源=本仓 skills/task-planner/, 四位宿主位
# (~/.zcode / ~/.claude / ~/.config/opencode / ~/.cursor 下 skills/task-planner/) 均为全量副本,
# 无指针引用薄壳形态。本次改描述文字; 「stub」保留为脚本/函数命名历史术语, 不改文件名与函数名。
#
# Usage:
#   install_stub_for_tool <tool_name> <stub_dir>
#
# Effect:
#   - mkdir -p stub_dir
#   - rsync scripts/ → stub_dir/scripts/ (with sed-rewritten hardcoded paths)
#   - rsync references/ + templates/ + config.json → stub_dir/
#   [task-v131 M-1, 2026-10-05] 口径注: 上述 rsync 即全量副本同步 (安装源=本仓
#   skills/task-planner/, 四位宿主位均为完整副本, 非指针引用薄壳);
#   「stub_dir」为脚本命名历史术语, 保留。
#   - rsync satellite skills (plan-research-router/plan-template-kit/plan-cost-guard/
#     plan-collab-router/task-dispatch/task-discipline/media-planner/plan-template-advisor 共 8 个) whole-dir → stub 位同级 skills/<sat>/
#     [task-v095 P7 扩展 4 个; 2026-10-12 task-v171 S39 追加 3 个新域卫星；随后补充 plan-template-advisor（共 8 个）——技能专业化拆分后随 task-planner 家族一并部署到各宿主位同级位置; 卫星无 scripts/config 无需 sed 重写; 源缺失则跳过]
#   - Write stub SKILL.md (template) with tool-specific frontmatter
#   - chmod +x scripts
#
# Idempotent: overwrites existing stub files. Caller is responsible for backup.

set -u

: "${TASK_PLANNER_ROOT:?TASK_PLANNER_ROOT must be set}"

# [task-v095 P7] 卫星技能: 仓库顶层 skills/ 下卫星目录(零 config 零 hook 零硬编码路径),
# 随 task-planner 安装到各工具位同级位置(<tool_root>/skills/<sat>/); 卫星无 scripts/config,
# sed 重写不适用, 整目录 rsync 全量复制即最小 diff 方案(找不到目录则跳过, 向后兼容不阻塞)
# [2026-10-12 task-v171 S39] 追加 task-dispatch/task-discipline/media-planner (4→7)，后续再加入 plan-template-advisor（合计 8）：
#   Why=技能专业化拆分(task-v171)后三新域卫星须随 task-planner 家族一并部署到 4 宿主位同级位置
#   (设计文档 §6「install-stub.sh 注册」相关); 另 3 个收编卫星(plan-resume/progress-tracker/task-drift-guard)不在本数组——经 lib/install-companion.sh
#   顶层 skills/*/ 自动发现机制分发(2026-09-04 布局统一口径), 本行只登记 install-stub 显式 rsync 的 8 个
SATELLITE_SKILLS=(plan-research-router plan-template-kit plan-cost-guard plan-collab-router task-dispatch task-discipline media-planner plan-template-advisor)

# [2026-11-25 task-planctl-trigger-20261125] What: 四薄壳模板统一注入「核心执行引擎（P0 — 四文件罗盘唯一写入口）」段（ENGINE_BLOCK）。
# Why: 2026-11-25 用户判例：薄壳 SKILL.md 缺 planctl 权重段时，端点加载技能后核心触发（planctl 唯一写通道）结构性缺失——
#   现网实证 ~/.claude、~/.config/opencode、~/.cursor 三薄壳 planctl 提及=0；~/.zcode 薄壳有段但属场外手加、生成器源缺段，
#   install 重跑会回退丢失（活位↔生成器漂移）。薄壳=端点激活链第一环，定位段权重修复须三面同改（母版定位段/薄壳生成器/收编现网段）。
# 原行为: 四模板均无引擎段。
# [2026-11-25 critic R1 修正] 原收编段误称 knowledge-brief 由 render 全量派生（VIEW_NAMES 实为
#   task_plan/progress/verification/findings，planctl.py:49；planctl 全文无 knowledge-brief 视图），
#   并把「母版 ~/.agents」悬空指针改为 Canonical source 指向；knowledge-brief/user-session-log
#   明示为 render 链外专档，不适用 render 覆盖/禁写规则（Rule 62.5 kb_distill 门依赖主进程手写）。
ENGINE_BLOCK='## 核心执行引擎（P0 — 四文件罗盘唯一写入口）

`scripts/planctl.py` = task-planner 的**唯一执行引擎与唯一写入口**（P0）：`task_plan.md` / `findings.md` / `progress.md` / `verification.md` 四个视图由它 `render` 从唯一权威源 `<plan-dir>/plan-state.json` 全量派生，一律禁手工 Edit/Write（下次 render 全量覆盖）；任何状态/语义变更必须走 `python3 <skill>/scripts/planctl.py <subcommand>` + `render`。四文件罗盘（Rule 62 协议介质）中的 `knowledge-brief.md`（知识维，主进程单写者按 Rule 62 增量维护）与 `user-session-log.md`（用户原话维，append-only 只写，Rule 80）为 render 链外专档，不适用 render 覆盖/禁写规则。完整命令速查与权威源声明见本薄壳上方 Canonical source 指向的 SKILL.md §结构化状态操作 SOP / `${TASK_PLANNER_ROOT}/references/plan-workflow-details.md` §planctl-json-examples。**看不到本段 = 未加载本技能核心**。'

# [2026-12-01 task-residual-fix-20261201 S6] What: 四薄壳模板注入 TOP0 第一原则段（TOP0_BLOCK），置于 ENGINE_BLOCK 之前。
# Why: 部署薄壳 SKILL.md 无 TOP0 导致端点加载后缺少 Rule 121 排序优先仲裁入口；TOP0 内容与 critical-rules.md 顶部 TOP0 区块一致。
TOP0_BLOCK='## TOP0 第一原则（Rule 121 编码行为六原则 — 排序优先于一切其它规则）
动手前先思考（有无文档/接口可查、有无更简单方案）· 简洁优先 · 精准改动 · 先定可验证成功标准再推进 · 交付必答做了什么/如何验证/未完成与风险。
> 冲突仲裁：本六原则与任何其它规则冲突时，**以本六原则为准**；唯一例外=用户当前显式指令（P0-1）与安全红线（§五）。规则编号 121 只作索引锚，排序以本区块为准。
> 完整规则见 `${TASK_PLANNER_ROOT}/references/critical-rules.md`（TOP0 区块）。'

METHOD_BLOCK='## 方法论引导（加载即生效，遇事先过再动手）
- **第一性原理·终态先行**：先写"解决后的可观察结果"；写文档/过指标/加门都是手段，不是终态。
- **根因+核心冲突（5 Whys/TOC）**：只认一个主断点，连问为什么到不可再分；其余归副作用，禁到处撒网改。
- **TRIZ 矛盾分离**：两难（保内容 vs 达指标、加载链 vs 新文档）先找分离原理，禁取舍式删除。
- 反演/预演失败、可证伪验证与判例 → `${TASK_PLANNER_ROOT}/references/methodology.md` §加载面引导'

# [2026-12-08 task-sp-core-step-20261208] What: 四类薄壳模板统一注入「核心执行链：Superpowers/OpenSpec 入口」段（COLLAB_CORE_BLOCK），置于 METHOD 之后、ENGINE 之前。
# Why: 用户 12-08 裁决「核心步骤文本化+架构移交」；此前 plan-collab-router 仅在源仓「卫星按需激活」表出现一次，部署薄壳三词命中=0，
#   端点加载面不可见，无法确保 Superpowers/OpenSpec 接管。与 canonical SKILL.md 同段三面同改（源仓/生成器/部署位）。
COLLAB_CORE_BLOCK='## 核心执行链：Superpowers/OpenSpec 入口（P0 — 每任务必走）
<!-- 2026-12-08 task-sp-core-step：用户裁决「核心步骤文本化+架构移交」；Why=此前唯一路由行在「卫星按需激活」表，部署薄壳三词命中 0，端点加载面不可见；原话=两族作为推进引擎从未被有效激活，须深层修正。与 thin shell 生成器 COLLAB_CORE_BLOCK 三面同改。 -->
1. [M] **技能入口先行**：收到任务的第一个动作 = `Skill(skill="using-superpowers")`；扫描技能面，命中即经 `Skill()` 实际调用，禁只在文本中提及。
2. [M] **专业内容移交**：设计/头脑风暴/方案选型 → `Skill(skill="brainstorming")`，承接物=选项/设计文档；需求规格/变更/规格化管理 → 先 CLI 探针再 `Skill(skill="openspec-explore")` / `Skill(skill="openspec-propose")` 等，承接物=change 目录/spec 产物。task-planner 只做忠实记录者与调度者，禁把两族内容复制进本仓。
3. [M] **协同评估**：计划期经 `Skill(skill="plan-collab-router")` 按复杂度与三族判定矩阵择一或叠加；嵌入与移交互斥，CLI 缺失标「不可接管」并登记。
4. [M] **承接物登记**：上述调用产物经 `planctl add` 登记到 actions/findings（或链外专档 user-session-log.md），无承接物=未执行本步；禁手改 render 派生视图。
> 本段为强制核心步骤，不是「卫星按需激活」路由行；未激活任何卫星也必须执行。细则：`../plan-collab-router/references/skill-collaboration.md`。'

# [2026-12-08 task-template-core-step-20261208] What: 四类薄壳模板统一注入「模板执行链」段（TEMPLATE_CORE_BLOCK），紧随 COLLAB_CORE_BLOCK。
# Why: 用户 12-08 原话「模板调用步骤基本没出现、看不到模板使用、搁置风险」；核查=源仓仅卫星表 2 行+引用表，
#   部署薄壳仅路径行，init-session/template-catalog/check-template-type 调用=0。历史原话 11-22 要求脚本用法+示例写入 SKILL.md。
#   与 canonical SKILL.md 同段三面同改；无新 hook/门（沿用用户文本方案裁决）。
TEMPLATE_CORE_BLOCK='## 模板执行链（P0 — 计划初始化必走）
<!-- 2026-12-08 task-template-core-step：用户原话「模板调用步骤基本没出现、看不到模板使用、搁置风险」；历史锚 task-template-catalog-20261122:27 + task-tplsys-upgrade-20261117:12。Why=机械入口从未进端点加载面。与 thin shell 生成器 TEMPLATE_CORE_BLOCK 三面同改。 -->
1. [M] **模板清单发现**：动笔前先跑 `bash ${TASK_PLANNER_ROOT}/scripts/template-catalog.sh list --json --scope all --include-installs`（轻量清单可用 `bash ${TASK_PLANNER_ROOT}/scripts/init-session.sh --list`），拿到项目级→用户级→内置模板的名称/简介/适配场景/功能；禁凭记忆或目录直觉选类型。
2. [M] **选型调用**：`Skill(skill="plan-template-kit")`，按 `${TASK_PLANNER_ROOT}/../plan-template-kit/references/template-mapping.md` §一决策树匹配 template_type；同名 JSON（source=json、preferred=true）优先于 legacy MD，项目级覆盖内置。
3. [M] **落计划**：在 `plans/<task-id>/` 内执行 `bash ${TASK_PLANNER_ROOT}/scripts/init-session.sh <project> <template_type> <tier>`；有 JSON 权威模板时用 `python3 ${TASK_PLANNER_ROOT}/scripts/planctl.py init --plan-dir <plan-dir> --task-id <id> --tier <tier> --template-json <path>` 写 template_ref/template_doc/template_checks（勾选唯一权威源，禁手改派生 MD）。
4. [M] **门控与承接物**：`bash ${TASK_PLANNER_ROOT}/scripts/check-template-type.sh <plan-dir>/task_plan.md` 必须 rc=0；`plan-state.json` 的 template_type/template_ref/template_checks 即承接物，缺失=未执行本步；禁手改 render 派生视图。
5. [M] **沉淀按需**：仅当清单无适配类型时才 `Skill(skill="plan-template-advisor")` 产出候选，用户审核授权后才落盘；禁 silent 新建造成双源漂移。
> 本段为强制调用步骤，不是「卫星按需激活」路径表；未激活任何卫星也必须执行。细则：${TASK_PLANNER_ROOT}/../plan-template-kit/references/template-guide.md。'

AUDIT_CORE_BLOCK='## 方案隔离审查链（P0 — 方案/计划呈用户前必走）
<!-- 2026-12-10 task-plan-isolated-review：用户原话「放在子代理中做一个审查」「所有方案都不是跳过审核的缘由 必须要求走审核」。与生成器 AUDIT_CORE_BLOCK 三面同改。 -->
1. [M] **初稿不直呈**：任何方案/计划稿（含 plan mode 稿）未经独立审查，禁呈用户或请求批准（含 ExitPlanMode）。
2. [M] **派发独立审查**：`Agent(subagent_type="critic")`（降级链 109.2）独立上下文只读；prompt 带 Rule 109（`${TASK_PLANNER_ROOT}/../verification-gate/references/critical-rules-verification.md`，首动作 Read，含透镜 109.9）+ 初稿全文 + 用户逐字原话。
3. [M] **零跳过、改必复审**：全 tier 必审，无任何跳过理由；修改后必复审达 0C/0I，再呈用户。
> 强制核心步骤，非按需路由行。细则：Rule 109 与 `${TASK_PLANNER_ROOT}/references/plan-workflow-part01.md`。'

# [2026-12-10 task-drift-recall-20261210] What: 四薄壳模板统一注入「迭代对齐回顾」段（RECALL_CORE_BLOCK），紧随 AUDIT_CORE_BLOCK。
# Why: 用户 12-10 裁决「指令A经迭代无限延伸=偏移」「每隔几轮对齐回顾能拉回」；判例 sess_10436342 R1–R14 十二轮零回顾。
#   与 canonical SKILL.md 同段三面同改；细则载体=critical-rules-drift.md §64.8。
RECALL_CORE_BLOCK='## 迭代对齐回顾（P0）
<!-- 2026-12-10 task-drift-recall -->
1. [M] 每轮首行记「做什么+服务原话哪句」，答不出=不做
2. [M] 满2轮调task-drift-guard:锚=user-session-log逐字原话（未建补建；plan mode引原文回填），结论呈用户
3. [M] ⚠️/🔴或字面外新项=暂停逐条请示；完成=原话逐字对照，0C/0I/门绿仅准入。细则=task-drift-guard §64.8'

# [2026-12-02 task-lean-refine-activation-20261202] What: 四薄壳模板统一注入「交付前必要步骤（Rule 120 + Rule 124）」段（DELIVERY_BLOCK）。
# Why: 端点加载的是薄壳 SKILL.md，原薄壳只含 TOP0/方法论/引擎段，不含交付前步骤——Rule 124 只存在于
#   references 与源码 SKILL.md，端点不会主动执行（用户判例：规则写了但没激活）。薄壳=激活链第一环。
DELIVERY_BLOCK='## 交付前必要步骤（Rule 120 + Rule 124）

1. [M] 读输入实物 / 产出回读 / 一致性对齐核查（Rule 19.1 / 84.4 / 103.6）。
2. [M] **降复杂度精简（Rule 124 / lean-refine）**：任务大体完成后、`check-complete.sh` 前执行；产出 `<plan-dir>/lean-refine-report.md` + E1 行为输出 / E2 接口面 / E3 引用完整性；纯文档/单行修复登记 `SKIP:<理由>`，禁口头跳过。
3. [M] 验证实跑：`bash scripts/check-complete.sh` + VC 逐条复验；失败即修禁 skip。
4. [M] 收口登记：progress 证据行 + 遗留项 + `sync-todos.sh --index`。
5. [M] **回合收尾纪律（Rule 125）**：回合不得以“接下来/下一步/我将……”文字收尾；任务未达终态时必须在本回合执行 task_plan.md 顶部 `▶ 现在做` 的命令后再收尾；计划模式完成计划必须调用 ExitPlanMode。
> 细则：`${TASK_PLANNER_ROOT}/references/skill-step-baseline.md`；精简技能：`${TASK_PLANNER_ROOT}/../lean-refine/SKILL.md`。'

# [2026-12-05 task-format-contract-spec-20261205] What: 四薄壳模板注入「加载期格式契约」段（SPEC_BLOCK）。
# Why: 格式契约（S-unit 行首 | S<纯数字> | 等）此前只在门正则里，薄壳加载面不可见——SU1 拒锁判例（task-v076，2026-12-05 用户裁决）。
#   契约文本=spec/format-contracts.json 渲染产物（spec-contract.py sync 写入），sha 锚防漂移；置于 TOP0 之前=加载最靠前。
SPEC_BLOCK='<!-- SPEC-INLINE:BEGIN v=3 sha=29b843 generated=spec-contract.py -->
### 加载期格式契约（P0 — 与机器门同源；格式=CLI 产出，模型零手写）
- **禁令**：四文件格式全由 python3 scripts/planctl.py render 产出，**禁手写** md；值违规在同入口 add/set 即拒收（报错内嵌正例），按示例修值重发，禁手改派生视图。
- **供值速查（data 型值级；同入口 entry_check 校验）**：
  - s_units.id 须形如 S1（S 后紧跟纯数字）
  - s_units.executor 非空且不能写 -（禁 - 或空），例 code-assistant(haiku-1)
  - s_units.granularity 须为 Nf/Nl/Nmin 三值且 ≤2f/≤100l/≤15min，例 1f/60l/10min
  - goals.id 须为 G<纯数字> 从 G1 连续
  - goals.verify 非空、禁 <占位符>、禁「检查没问题」类无据表述，示例: bash scripts/check-x.sh 且 rc=0
  - vcs.command 必须非空可执行命令，示例: bash scripts/check-x.sh
- **agent-text 契约（真手写，正反例保留）**：
  - `subagent-return-block`（子代理回执块）：正例 `字段 status/acceptance/files/evidence/checkpoint/findings_written/blockers/confidence（如 status: done）`；反例 `缺 status 行（8 字段不全）`
  - `sync-cleanup-action`（sync-cleanup changes 处置登记）：正例 `resolved: 已删除旧符号引用并通过 grep 复核`；反例 `unresolved:...（仅子串含 resolved: 但非段首标记，不算处置）`
  - `evidence-head-format`（evidence/*.out 机器落盘痕迹头）：正例 `# VC-1 / # 2026-12-05T10:00:00Z / <command output>`；反例 `头部缺 VC-N（无法绑定到具体 VC）`
- **render 型契约**（s-unit-table-header、goal-table-block-header、rescue-chain-handoff、template-lineage-version、verdict-outcome-line、rvc-mapping-lines）：格式由 render/门保证，不陈列行级正反例；完整契约见 `references/format-contracts-full.md`。
<!-- SPEC-INLINE:END -->'

# Per-tool SKILL.md frontmatter template generator
generate_stub_skill_md() {
  local tool_name="$1"
  local hook_style="$2"
  local out_path="$3"
  # [2026-11-25 task-skill-deploy-fix] What: 增加第 4 参数 stub_dir。Why: A2 要求 FALLBACK 指向部署位自身；
  #   生成器需知道 stub_dir 才能写入正确 fallback。兼容旧调用：未传则回退 TASK_PLANNER_ROOT。
  local stub_dir="${4:-${TASK_PLANNER_ROOT}}"

  case "$hook_style" in
    claude-settings)
      # Claude Code uses settings.json hooks
      # [2026-11-25 task-skill-deploy-fix] What: FALLBACK 从 canonical TASK_PLANNER_ROOT 改为部署位 stub_dir。
      # Why: 未设 TASK_PLANNER_ROOT 时应 fallback 到部署位自身，不回落 canonical 源码（避免跨部署位漂移/源缺失误指）。
      local FALLBACK="$stub_dir"
      cat > "$out_path" <<STUB_SKILL_EOF
---
name: task-planner
description: 任务规划与进度追踪 | 计划文档 ↔ 原生 Todo 双向同步 | 漂移检测 | 冲突分析
model: opus
allowed-tools: "Read, Write, Edit, Bash, Glob, Grep, Agent, Skill, AskUserQuestion, TaskCreate, TaskUpdate, TaskList, TaskGet"
user-invocable: true
---

# task-planner — Claude Code 适配薄壳

> Canonical source: \`\${TASK_PLANNER_ROOT:-${FALLBACK}}\`。
> 本薄壳只声明 Claude Code 平台特定的 hook 配置 + 路径解析契约。

${SPEC_BLOCK}
${TOP0_BLOCK}
${METHOD_BLOCK}
${COLLAB_CORE_BLOCK}
${TEMPLATE_CORE_BLOCK}
${AUDIT_CORE_BLOCK}
${RECALL_CORE_BLOCK}
${ENGINE_BLOCK}
${DELIVERY_BLOCK}

## Hooks（Claude Code settings.json 风格）

复制到 \`~/.claude/settings.local.json\` 的 \`hooks\` 字段，或运行：
\`\`\`bash
node --experimental-strip-types \$TASK_PLANNER_ROOT/scripts/register-hooks-cj.ts
\`\`\`

<!-- [task-tier-deadzone-fix-20261125] 三位 PostToolUse 追加 tier 检查，死角#1 -->
\`\`\`json
{
  "hooks": {
    "SessionStart":     [{ "command": "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/task-plan-init.cjs" }],
    "PreToolUse":       [{ "matcher": "Write|Edit", "command": "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/check-scope.sh \"\${CLAUDE_TOOL_NAME:-Write}\" \"\${FILE_PATH:-}\"" }],
    "PostToolUse":      [{ "matcher": "Write|Edit", "command": "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/check-doc-sync.sh" }, { "matcher": "*", "command": "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/tier-upgrade-check.sh" }],
    "UserPromptSubmit": [{ "command": "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/zcode-userpromptsubmit.sh" }],
    "Stop":             [{ "command": "SD=\"\${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts\"; powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"\$SD/check-complete.ps1\" 2>/dev/null || sh \"\$SD/check-complete.sh\"" }]
  }
}
\`\`\`

## 内容引用
修改完成后强制对齐：逐项核对关联面四族+部署位+引用面，终验强制对齐核查留痕（对齐核查）。

| 资源 | 路径 |
|------|------|
| 核心规则 | \`\${TASK_PLANNER_ROOT}/references/critical-rules.md\` |
| Todo 同步 | \`\${TASK_PLANNER_ROOT}/references/todo-sync.md\` |
| 工作树隔离 | \`\${TASK_PLANNER_ROOT}/references/worktree-isolation.md\` |
| 模板 | \`\${TASK_PLANNER_ROOT}/templates/\` |

完整流程见 canonical 的 \`README.md\` + \`examples.md\`。
STUB_SKILL_EOF
      ;;

    zcode-frontmatter)
      # [2026-11-25 task-skill-deploy-fix] What: FALLBACK 改为部署位 stub_dir（同 claude-settings 分支）。
      # Why: 未设 TASK_PLANNER_ROOT 时 fallback 到部署位绝对路径，不回落 canonical 源码。
      # [2026-12-03 task-gate-fix-b B-7] What: 删除 ZCode 薄壳 frontmatter 的 hooks 块，正文声明
      #   config/hooks.zcode.json 为 hook 唯一事实源，并把「一致性对齐核查」改为带斜杠锚。
      # Why: ZCode 平台只从 cli/config.json（由 install.sh --register-hooks zcode 写入）读取 hook，
      #   SKILL frontmatter 的 Stop 从未生效；且 check-complete.sh:2570 STEP-BASELINE GATE 精确 grep
      #   「一致性/对齐核查」，旧薄壳无斜杠导致部署形态必失败。其它工具位模板不动。
      # [2026-12-03 S19 纠偏] What: 内容引用行改为「终验强制对齐核查留痕（一致性/对齐核查）」。
      # Why: 原句「终验一致性/对齐核查留痕」丢了 ALIGN-ANCHOR A3 字面锚「终验强制对齐」（:2509）；
      #   只补斜杠锚会让部署形态在 ALIGN-ANCHOR 必失败。新句一句含三锚（A3 + STEP-BASELINE + A4）两门同过。
      local FALLBACK="$stub_dir"
      cat > "$out_path" <<STUB_SKILL_EOF
---
name: task-planner
agent: executor
description: Use when planning, decomposing, or organizing multi-step projects or research tasks expected to require more than 5 tool calls. Also use when resuming work after /clear.
allowed-tools: "Read, Write, Edit, Bash, Glob, Grep, Agent, Skill, AskUserQuestion, TodoWrite, TaskCreate, TaskUpdate, TaskList, TaskGet"
user-invocable: true
model: opus
---

# task-planner — ZCode 适配薄壳

> ZCode 的 hook 注册以 config/hooks.zcode.json 为唯一事实源（install.sh --register-hooks zcode 写入；SKILL frontmatter 不是 ZCode 的 hook 来源）。
> Canonical source: \`\${TASK_PLANNER_ROOT:-${FALLBACK}}\`。
> 本薄壳只声明路径解析契约与交付前必要步骤基线；hook 注册见上方事实源说明。

${SPEC_BLOCK}
${TOP0_BLOCK}
${METHOD_BLOCK}
${COLLAB_CORE_BLOCK}
${TEMPLATE_CORE_BLOCK}
${AUDIT_CORE_BLOCK}
${RECALL_CORE_BLOCK}
${ENGINE_BLOCK}
${DELIVERY_BLOCK}

## 内容引用
修改完成后强制对齐：逐项核对关联面四族+部署位+引用面，终验强制对齐核查留痕（一致性/对齐核查）。

| 资源 | 路径 |
|------|------|
| 核心规则 | \`\${TASK_PLANNER_ROOT}/references/critical-rules.md\` |
| Todo 同步 | \`\${TASK_PLANNER_ROOT}/references/todo-sync.md\` |
| 工作树隔离 | \`\${TASK_PLANNER_ROOT}/references/worktree-isolation.md\` |
| 模板 | \`\${TASK_PLANNER_ROOT}/templates/\` |
STUB_SKILL_EOF
      ;;

    opencode-frontmatter|cursor-frontmatter|continue-frontmatter|agents-frontmatter)
      # Generic frontmatter-stub for platforms with similar hook-via-SKILL mechanism
      # [2026-11-25 task-skill-deploy-fix] What: FALLBACK 改为部署位 stub_dir（同其他分支）。
      # Why: 未设 TASK_PLANNER_ROOT 时 fallback 到部署位绝对路径，不回落 canonical 源码。
      local FALLBACK="$stub_dir"
      cat > "$out_path" <<STUB_SKILL_EOF
---
name: task-planner
agent: executor
description: Use when planning, decomposing, or organizing multi-step projects or research tasks expected to require more than 5 tool calls. Also use when resuming work after /clear.
allowed-tools: "Read, Write, Edit, Bash, Glob, Grep, Agent, Skill, AskUserQuestion, TodoWrite, TaskCreate, TaskUpdate, TaskList, TaskGet"
user-invocable: true
hooks:
- type: command
  name: SessionStart
  command: "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/task-plan-init.cjs"
  statusMessage: "Checking task plan status..."
- type: command
  name: PreToolUse
  matcher: "Write|Edit"
  command: "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/check-scope.sh"
  block_on_nonzero: true
- type: command
  name: PostToolUse
  command: "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/check-doc-sync.sh"
  statusMessage: "[task-planner] 计划/Todo 同步检查..."
# [task-tier-deadzone-fix-20261125] 死角#1：三位 PostToolUse 追加 tier 升档检查（共享 lib 单一事实源）
- type: command
  name: PostToolUse
  matcher: "*"
  command: "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/tier-upgrade-check.sh"
  statusMessage: "[task-planner] tier 升档检查..."
- type: command
  name: UserPromptSubmit
  command: "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/zcode-userpromptsubmit.sh"
  statusMessage: "[task-planner] 新指令计划影响提示..."
- type: command
  name: Stop
  command: "SD=\\"\${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts\\"; powershell.exe -NoProfile -ExecutionPolicy Bypass -File \\"\$SD\\"/check-complete.ps1 2>/dev/null || sh \\"\$SD\\"/check-complete.sh"
model: opus
---

# task-planner — ${tool_name} 适配薄壳

> Canonical source: \`\${TASK_PLANNER_ROOT:-${FALLBACK}}\`。
> 本薄壳通过 SKILL.md frontmatter hooks 块声明 ${tool_name} 平台特定的 hook 配置。

${SPEC_BLOCK}
${TOP0_BLOCK}
${METHOD_BLOCK}
${COLLAB_CORE_BLOCK}
${TEMPLATE_CORE_BLOCK}
${AUDIT_CORE_BLOCK}
${RECALL_CORE_BLOCK}
${ENGINE_BLOCK}
${DELIVERY_BLOCK}

## 内容引用
修改完成后强制对齐：逐项核对关联面四族+部署位+引用面，终验强制对齐核查留痕（对齐核查）。

| 资源 | 路径 |
|------|------|
| 核心规则 | \`\${TASK_PLANNER_ROOT}/references/critical-rules.md\` |
| Todo 同步 | \`\${TASK_PLANNER_ROOT}/references/todo-sync.md\` |
| 工作树隔离 | \`\${TASK_PLANNER_ROOT}/references/worktree-isolation.md\` |
| 模板 | \`\${TASK_PLANNER_ROOT}/templates/\` |

> 完整流程见 canonical 的 \`README.md\` + \`examples.md\`。

## 平台兼容性

若 ${tool_name} 不识别 SKILL.md frontmatter 的 \`hooks:\` 字段（与 zcode/opencode 不同的 hook 注册机制），需手动配置：

\`\`\`json
// ${tool_name} 配置示例（路径因平台而异）
{
  "hooks": {
    "SessionStart":    "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/task-plan-init.cjs",
    "PreToolUse":      "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/check-scope.sh",
    "PostToolUse":     "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/check-doc-sync.sh; bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/tier-upgrade-check.sh",
    "UserPromptSubmit": "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/zcode-userpromptsubmit.sh",
    "Stop":            "bash \${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/check-complete.sh"
  }
}
\`\`\`

> 请参考 ${tool_name} 官方文档适配实际配置语法。
STUB_SKILL_EOF
      ;;

    *)
      echo "[install-stub] unknown hook style '$hook_style' for $tool_name" >&2
      return 1
      ;;
  esac
}

# sed-rewrite hardcoded paths in scripts (idempotent: only acts on unrewritten files)
rewrite_paths_in_scripts() {
  local stub_dir="$1"
  # [2026-11-25 task-skill-deploy-fix] What: FALLBACK 从 canonical TASK_PLANNER_ROOT 改为部署位 stub_dir。
  # Why: 未设 TASK_PLANNER_ROOT 时 fallback 到部署位绝对路径，不回落 canonical 源码；与 SKILL.md 生成语义一致。
  #   install-time expand to "${TASK_PLANNER_ROOT:-<concrete-deploy-dir>}" so runtime has a hard fallback.
  local FALLBACK="$stub_dir"

  # [2026-11-25 task-skill-deploy-fix] What: 一次性迁移识别旧 canonical fallback 形态。Why: 原幂等条件只认
  #   $HOME/.zcode/skills/task-planner 硬编码，旧 canonical fallback（${TASK_PLANNER_ROOT:-<canonical>}/scripts）
  #   不命中会导致已部署副本永不重写；加入对 scripts/planctl.py 等 canonical 形态的识别。
  local canonical_pat
  canonical_pat="$(printf '%s' "$TASK_PLANNER_ROOT" | sed 's/[.[\*^$()+?{}|]/\\&/g')"

  # Order matters: replace .zcode first (more specific), then .claude
  find "$stub_dir/scripts" -type f \( -name "*.sh" -o -name "*.cjs" -o -name "*.ps1" -o -name "*.ts" \) -print0 2>/dev/null | \
    while IFS= read -r -d '' file; do
      # Only rewrite if the file still has hardcoded zcode path (idempotency) OR old canonical fallback form
      if grep -q '\$HOME/\.zcode/skills/task-planner\|/home/.*/\.zcode/skills/task-planner' "$file" 2>/dev/null \
         || grep -qE "\\\$\{TASK_PLANNER_ROOT:-${canonical_pat}\}" "$file" 2>/dev/null; then
        sed -i \
          -e "s|\"\${OPENCODE_SKILL_ROOT:-\$HOME/\.zcode/skills/task-planner}\"|\"\${TASK_PLANNER_ROOT:-${FALLBACK}}\"|g" \
          -e "s|node /home/.*/\.zcode/skills/task-planner/scripts/\([^ \"']*\)|node \"\${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/\1\"|g" \
          -e "s|bash \"/home/.*/\.zcode/skills/task-planner/scripts/|bash \"\${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/|g" \
          -e "s|bash ~/\.zcode/skills/task-planner/scripts/\([^ \"']*\)|bash \"\${TASK_PLANNER_ROOT:-${FALLBACK}}/scripts/\1\"|g" \
          -e "s|\${TASK_PLANNER_ROOT:-${canonical_pat}}|\${TASK_PLANNER_ROOT:-${FALLBACK}}|g" \
          "$file"
      fi
    done
}

# [task-v095 P7] 卫星技能整目录安装: 仓库顶层 skills/ 下 8 个卫星(含 plan-template-advisor；阶段历史见头注释),
# 零 scripts/config/hook, 无硬编码路径)随 task-planner 同步到各工具位同级 skills/<sat>/; 全量 rsync 即最小 diff 方案
# (无需 sed 重写); 源目录缺失(如非 canonical 运行)则跳过, 不阻塞主安装
install_satellite_skills() {
  local stub_dir="$1"
  local repo_skills target_skills_dir
  repo_skills="$(cd "$(dirname "$(dirname "$TASK_PLANNER_ROOT")")" 2>/dev/null && pwd)/skills"
  target_skills_dir="$(dirname "$stub_dir")"
  [ -d "$repo_skills" ] || return 0
  for sat in "${SATELLITE_SKILLS[@]}"; do
    local src="$repo_skills/$sat" dst="$target_skills_dir/$sat"
    if [ ! -d "$src" ]; then
      echo "[install-stub] satellite $sat not found under $repo_skills — skip"
      continue
    fi
    [ "$src" -ef "$dst" ] && continue   # 源与目标同目录(部署副本重跑)幂等跳过
    # [task-perf-opt Change #12] 同步改为 rsync -a --delete（确保安装位与源仓完全一致，删除源仓已移除的文件，
    # 消除安装副本与源仓漂移——链路诊断 finding 13 diff -rq 实测 SKILL.md differ + 5 个仅安装位存在的脚本）；
    # 缓解：同步前先 dry-run（--itemize-changes）记录差异范围，再实做；记录同步时间戳+文件数便于审计（install.log）。
    if command -v rsync >/dev/null 2>&1; then
      _rsync_dry="$(rsync -a --delete --itemize-changes --dry-run "$src/" "$dst/" 2>/dev/null || true)"
      [ -n "$_rsync_dry" ] && echo "[install-stub] satellite $sat dry-run 差异: $(printf '%s\n' "$_rsync_dry" | grep -c .) 项（删除/更新）"
      rsync -a --delete "$src/" "$dst/" 2>/dev/null
      _ds_n="$(find "$dst" -type f 2>/dev/null | wc -l | tr -d ' ')"
      echo "[install-stub] satellite $sat → $dst (rsync -a --delete @ $(date +%s), ${_ds_n:-?} 文件)"
    else
      echo "[install-stub] rsync 缺失 — satellite $sat 同步跳过"
    fi
  done
}

install_stub_for_tool() {
  local tool_name="$1"
  local stub_dir="$2"
  local hook_style="$3"

  echo "[install-stub] $tool_name → $stub_dir"

  mkdir -p "$stub_dir/scripts"

  # Rsync content dirs (exclude SKILL.md, we'll generate it)
  # [task-v131 M-1, 2026-10-05] 口径修正 (Rule 45): 原口径把宿主位描述为「thin stub」,
  # 实盘=全量副本同步: 安装源=${TASK_PLANNER_ROOT}(本仓 skills/task-planner/) 全量 rsync 到
  # 四位宿主位 (~/.zcode / ~/.claude / ~/.config/opencode / ~/.cursor 的 skills/task-planner/),
  # 宿主位是完整副本而非指向 canonical 的指针薄壳; 下方 sed 重写只是副本内的路径本地化。
  # [task-perf-opt Change #12] 主副本同步改为 rsync -a --delete（确保安装位与源仓完全一致，删除源仓已移除的文件）；
  # dry-run 先行记录差异范围，实做后记录同步时间戳+文件数（install.log 审计面）
  # [2026-11-25 task-compact-recover-inline] What: rsync 的 lib 排除项加前导 `/`，只锚定同步根目录下的顶层 lib/。
  # Why: 原 `--exclude='lib/'` 无锚点，rsync 按任意层级匹配，把 `scripts/lib/` 也排除了——压缩恢复 hook 的
  #       在途判定依赖 scripts/lib/plan-recovery.sh，该文件永远同步不到部署位，恢复包整体失效；且 --delete
  #       不删除被排除目录内的既有文件，部署位长期只剩旧 plan-parse.sh，缺陷被掩盖。
  # 边界: 顶层 lib/ 与 install.sh 自 2026-12-04 起纳入同步（见下 deploy-sync-fix）；其余排除项语义不变。
  # [2026-12-04 deploy-sync-fix] What: 根 SKILL.md 排除项加前导 `/` 锚定，去掉 /lib/ 与 install.sh 排除。
  # Why: 实测五部署位 17 文件陈旧——无锚点的 --exclude='SKILL.md' 连带排掉嵌套 skill 的 SKILL.md
  #       （11 个评审 skill 曾经池软链加载旧版;2026-12-09 起已平铺顶层,此锚点修复仍防未来嵌套漏发）；
  #       /lib/ 与 install.sh 被排除使部署位 lib/verify.sh 停在 11-29 版，
  #       部署位实跑 verify 39/1 而源码 41/0，hook 契约对账等新机制永远不到端点。
  # 边界: 根 SKILL.md 仍排除（随后由 generate_stub_skill_md 按工具生成）；tests/docs/uninstall.sh 等排除不变。
  if command -v rsync >/dev/null 2>&1; then
    # [2026-11-29 task-skill-compliance-fix-20261129 PKG-01] What: 排除表追加运行时残留目录/文件
    #   /.backup/（stub 快照，单份 138MB 级）、/.git/、/install.log、/.zcode/、__pycache__/。
    # Why: 原排除表仅 SKILL.md//lib//tests//docs//install.sh/uninstall.sh，导致备份与日志被 rsync
    #   --delete 全量复制进四个部署位（audit AUD-A-1/C-5，实测五槽各 138MB），且旧版 critical-rules
    #   副本可被审计 grep 误命中。备份根已同步迁至 ~/.task-planner-backups（见 lib/backup.sh）。
    # 边界: 仅排除这些运行时产物；技能正文/脚本/references/templates 语义不变。
    _rsync_excludes=(
      --exclude='/SKILL.md' --exclude='tests/' --exclude='docs/'
      --exclude='uninstall.sh'
      --exclude='/.backup/' --exclude='/.git/' --exclude='/install.log'
      --exclude='/.zcode/' --exclude='__pycache__/'
    )
    _rsync_dry="$(rsync -a --delete --itemize-changes --dry-run "${_rsync_excludes[@]}" "${TASK_PLANNER_ROOT}/" "${stub_dir}/" 2>/dev/null || true)"
    [ -n "$_rsync_dry" ] && echo "[install-stub] $tool_name dry-run 差异: $(printf '%s\n' "$_rsync_dry" | grep -c .) 项（删除/更新）"
    rsync -a --delete "${_rsync_excludes[@]}" \
      "${TASK_PLANNER_ROOT}/" "${stub_dir}/" 2>/dev/null
    _ds_n="$(find "$stub_dir" -type f 2>/dev/null | wc -l | tr -d ' ')"
    echo "[install-stub] $tool_name synced (rsync -a --delete @ $(date +%s), ${_ds_n:-?} 文件)"
  else
    echo "[install-stub] rsync 缺失 — $tool_name 同步跳过"
  fi

  # [task-v095 P7] 8 个卫星技能（task-v171 S39 起 4→7→8，含 plan-template-advisor）整目录安装到工具位同级 skills/ 目录
  install_satellite_skills "$stub_dir"

  # Generate tool-specific SKILL.md (overwrites canonical's stripped version)
  # [2026-11-25 task-skill-deploy-fix] What: 传入 stub_dir 作为第 4 参数。Why: FALLBACK 改为部署位自身。
  generate_stub_skill_md "$tool_name" "$hook_style" "${stub_dir}/SKILL.md" "$stub_dir"

  # Rewrite hardcoded paths in scripts
  rewrite_paths_in_scripts "$stub_dir"

  # chmod +x scripts
  chmod +x "${stub_dir}/scripts/"*.sh "${stub_dir}/scripts/"*.cjs "${stub_dir}/scripts/"*.ts 2>/dev/null

  echo "[install-stub] $tool_name stub installed"
}
