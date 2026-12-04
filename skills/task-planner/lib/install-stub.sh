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

# [2026-12-05 task-format-contract-spec-20261205] What: 四薄壳模板注入「加载期固定格式契约」段（SPEC_BLOCK）。
# Why: 格式契约（S-unit 行首 | S<纯数字> | 等）此前只在门正则里，薄壳加载面不可见——SU1 拒锁判例（task-v076，2026-12-05 用户裁决）。
#   契约文本=spec/format-contracts.json 渲染产物（spec-contract.py sync 写入），sha 锚防漂移；置于 TOP0 之前=加载最靠前。
SPEC_BLOCK='<!-- SPEC-INLINE:BEGIN v=3 sha=8d88ec generated=spec-contract.py -->
### 加载期固定格式契约（P0 — 与机器门同源；写计划前必读）

| 契约 | 格式要求 | 正例 | 反例（写出即 attest 拒锁返工） |
|---|---|---|---|
| task_plan.md 派发型 Phase S-unit 表数据行 | 行首必须为 \| S<纯数字> \|（S 后紧跟纯数字，禁字母前缀/后缀/连字符） | `\| S1 \| 实施 \| code-assistant(haiku-1) \| a.py \| PASS \| 10min \| 1f/60l/10min \| 9列含粒度三值 \| pending \|` | `\| SU1 \|` `\| S-1 \|` `\| S1a \|` |
| S-unit 表头行 | 表头行以 \| ID \| 开头且整行含「执行体」字样，缺任一不计为有效表头 | `\| ID \| 目标 \| 输入 \| 执行体 \| 验收 \| 时长 \| 粒度 \| 风险 \| 状态 \|` | `\| ID \| 目标 \| 输入 \| （整行无执行体字样） \|` |
| S-unit 数据行执行体列（第 4 列） | 执行体列非空且不能写 -（继承或具体类型） | `code-assistant(haiku-1)` | `（空）` `-` |
| S-unit 数据行粒度三值列（第 8 列） | JSON 原生计划必填实值 Nf/Nl/Nmin，且 ≤2f/≤100l/≤15min；超限须行内「例外登记」放行 | `1f/60l/10min` | `（空，JSON 原生计划=拒锁）` `2h（格式不可解析）` `3f/60l/10min（超 2f 上限无例外登记）` |
| task_plan.md 🎯 Goal 单元表区块 | standard/full 档必须有 🎯 Goal 单元表区块；表头行含 goal-id 且六列关键词齐（goal-id/任务名/目标/完整验证方式/对应 S-unit/状态） | `## 🎯 Goal 单元表\n\| goal-id \| 任务名 \| 目标 \| 完整验证方式 \| 对应 S-unit \| 状态 \|` | `（standard 档缺整个区块）` `表头缺「完整验证方式」列关键词` |
| Goal 单元表数据行 goal-id 列 | goal-id 匹配 ^G([0-9]+)$ 且从 G1 起连续，禁 GU1/G-1/G1a | `G1` | `GU1` `G-1` `G2（跳号）` |
| Goal 单元表「完整验证方式」列（第 5 列） | 非空/非 - / 非 <占位符> / 禁含「检查没问题」类无据表述 | `bash scripts/check-spec-contract.sh → rc=0 且输出 4/4` | `（空）` `<TBD>` `检查没问题` |
| 子代理回执块（subagent-state 回执） | 回执块必须包含 8 字段（status/acceptance/files/evidence/checkpoint/findings_written/blockers/confidence），行首锚定 ^[[:space:]]*<field>:；缺字段/契约外字段/块尾附加/值域越界均违规 | `status: done
acceptance: 1/1 pass
files: none
evidence: bash -n ok
checkpoint: /p/subagent-state/1.md
findings_written: none
blockers: none
confidence: HIGH` | `缺 status 行（8 字段不全）` `status 与 acceptance 之间插入 summary: 契约外字段` |
| Subagent Handoff 登记表 failed/timeout 行（task_plan.md） | Handoff 登记表中状态含 failed 或 timeout 的行必须回填 checkpoint 路径且对应检查点文件存在，并填写 rescue 挽救档位留痕；enforce 档违规 exit 1 | `\| 1 \| executor \| failed \| /abs/subagent-state/1-executor.md \| ①改派:done \|` | `failed 行 checkpoint 列为空或 -（无检查点续跑证据）` `failed 行 rescue 列空（无挽救档位留痕）` |
| sync-cleanup changes 处置登记（action 字段） | 命中已声明旧方案关键词后，changes 段必须登记处置：resolved: 后证据剥空格非空，或 keep: 清单与命中路径有前缀/子串交集；enforce 档未处置 exit 1 | `resolved: 已删除旧符号引用并通过 grep 复核` | `unresolved:...（仅子串含 resolved: 但非段首标记，不算处置）` `resolved:   （证据为空壳）` |
| plan-template-kit 模板谱系头（template-lineage spec_version） | 模板文件必须携带 template-lineage: 头且 spec_version=N 与当前 kit spec_version 一致；OUTDATED/MISSING 判为失败（exit 1） | `<!-- template-lineage: plan-template-kit@x.y.z spec_version=3 ... -->` | `缺 template-lineage: 头（MISSING）` `spec_version=1 但当前 spec_version=3（OUTDATED）` |
| verification.md 终验结论行（outcome） | verification 文本必须包含真实 outcome 行（跳过含 ` / ` 的模板示例行）；取最后一个真实 outcome；BLOCKED 必须紧邻 confirmed:true，否则 rc1 | `outcome: COMPLETE` | `缺 outcome 行（无真实结论）` `outcome: BLOCKED 但无 confirmed:true（未获用户确认）` |
| verification.md VC 条目与 Verify command 成对绑定 | 每个 VC-N 条目必须存在成对的 **Verify command**: 行且命令文本非真空（可判定）；缺命令/真空命令为违规 | `- [x] VC-1 ...
  - **Verify command**: `bash scripts/check-x.sh`` | `VC-1 条目存在但无 **Verify command**: 行` `**Verify command**: （空/真空命令）` |
| task_plan.md R/VC 映射表与 VC 段解析行格式 | R/VC 覆盖核对依赖可解析的 R 行、映射表行、VC 行；行格式须匹配解析正则，否则 R→VC 双向覆盖无法机械判定 | `- **R1**: ...
\| R1 \| VC-1, VC-2 \|
- [ ] VC-1 ...` | `R 行不符合 - **R<n>**: 格式（解析漏检）` `映射表行 R 列不可解析或 VC 列为空` |
| evidence/*.out 机器落盘痕迹头（VC 编号 + ISO8601 时间戳） | evidence/*.out 机器落盘痕迹必须在头 3 行内包含 VC 编号与 ISO8601 时间戳；缺任一则判定不可辨识（degraded） | `# VC-1
# 2026-12-05T10:00:00Z
<command output>` | `头部缺 VC-N（无法绑定到具体 VC）` `头部缺 ISO8601 时间戳（无法判定新鲜度/时序）` |

反例即门拒锁判例（如 SU1 不被门正则识别→数据行 0→拒锁）；提示级（不阻断）契约用 `python3 scripts/spec-contract.py list` 查看。权威源 `spec/format-contracts.json`，本区块由其渲染（sync 写入），禁手工编辑本区段。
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
  # Why: 实测五部署位 17 文件陈旧——无锚点的 --exclude='SKILL.md' 连带排掉 review-library/*/SKILL.md
  #       （11 个评审技能经顶层软链加载旧版）；/lib/ 与 install.sh 被排除使部署位 lib/verify.sh 停在 11-29 版，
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
