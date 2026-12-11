# 模板定制指南

> 指导其他 skill 如何正确使用 task-planner 的模板系统。

---

## 一、模板系统架构

task-planner 提供 **三层优先级** 的模板机制（按当前 Agent 对应目录解析；当前 ZCode 为默认语境）：

```
优先级 1（项目级）: <项目>/.zcode/plan-templates/{filename}（ZCode 优先；.claude/plan-templates 仅 compat fallback，不作默认优先路径）
优先级 2（用户级）: /<user-templates-root>/{filename}（当前 Agent 用户目录，env TASK_PLANNER_USER_TEMPLATES_DIR 可覆盖，默认 /<host-root>/plan-templates）
优先级 3（内置）  : ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/{filename}
```

- **扫描/匹配顺序**：先分析任务，再按 **项目→用户→内置** 扫描并匹配；同名/同类型按该顺序覆盖决议。
- **Agent 适配（R5/ZCode-first）**：目录以当前 Agent 为准，ZCode 场景优先 `.zcode`/`~/.zcode`；`.claude` 仅兼容探测回退，避免误用 `.claude` 默认路径导致脚本/语义错配。
- **初始化脚本** `init-session.sh` 自动按优先级查找并复制模板到 plan 目录；`check-template-type.sh`/`attest-plan.sh` 白名单与发现一致（含项目/用户自定义 `*-type.md` 与 `*.template.json`）。
- **config 说明**：`config.json` 的 `template_priority.default` 可声明 `["project-level","user-level","built-in"]`，但该键为**描述性配置，实际顺序以脚本为准**（init-session.sh/check-template-type.sh）。
- **生成/派生约束（R2/R4）**：新建或派生模板须先执行网络调研并记录依据（Rule 34.4），候选先落 `template-candidate/`；持久落盘（项目/用户/官方库）前必须向用户展示并获明确审核授权（Rule 34.7/34.8），禁 silent 自动保存。

### 1.1 JSON 模板路径优先级（task-json-template-20261125）

<!-- [2026-11-25 task-json-template-docs] What: 增量补写 JSON 模板的三级路径优先级；Why: 上文双层优先级只覆盖 MD，JSON 成为权威源后若不写路径优先级，项目级 JSON 与内置 JSON 的覆盖关系无文本依据。 -->

```
优先级 1（最高）: {project}/.claude/plan-templates/<type>.template.json / {project}/.zcode/plan-templates/<type>.template.json（项目级 JSON 权威源）
优先级 2（兜底）: ${TASK_PLANNER_ROOT}/templates/json/<type>.template.json（内置 35 个 JSON 权威源，python3 <skill>/scripts/planctl.py init --template-json 消费）
优先级 3（教学视图）: templates/variant/<type>-type.md（仅供人读/展示，不再作为「整份 MD 读入 Python」的数据源）
```

同名 `type` 的 JSON 与 MD 并存时，一切语义判定（勾选/状态/scenarios/features）以 JSON 为准；MD 仅作展示与审查视图。项目级 JSON 由 init-session.sh 原生发现并入白名单，零接线。

### 1.2 产出实物示例与审查清单（示例优先，2026-11-25）

<!-- [2026-11-25 task-json-template-recommend] What: 把用户认可的 JSON 原生模板示例落成可审查实物与固定审查命令；Why: 只写链路/规则而不展示产出模板长什么样，后期无法审查——用户明确判为不合规。 -->

任何「升级/转换/新增/适配模板」请求，先打开权威示例清单 `../../../examples/json-template-upgrade/review.md`（实物位于同目录）：

- `upgraded/<type>.template.json`：产出模板实物（pretty-print 可人读；与生产单行 JSON `json.load` 语义等价）。
- `upgraded/<type>-type.md`：同步后的 MD 教学视图；`original/` 为升级前 MD 骨架。
- `review.md`：逐字段对照表（meta/lineage/sections/anchors/blocks/checklist id）、原始 MD→JSON 差异、渲染视图片段，以及 8 条审查命令与 PASS/FAIL 判据。

固定审查动作：按 `review.md` §4 跑 C1–C8——JSON 解析、MD/JSON `template_type` 同值、catalog `source=json/preferred=true`、init 消费 JSON、`python3 <skill>/scripts/planctl.py set checked` + `render` 往返（渲染行出现 `- [x] ...`）、**手改 MD 勾选必须被门 FAIL（C6 负控制）**、`render` 回正 PASS、`check-template-type.sh` exit 0。任一条不符即不得定稿。

边界：默认 mini 档会按 Rule 38 改选 `mini-lite.template.json`（勾选为空），审查勾选往返须显式 `TASK_PLAN_TIER=standard`；生产 JSON 保持单行压缩，pretty-print 仅为审查视图。

---

## 二、内置模板清单

### 2.1 主模板（5 个 — 必选）

| 文件名 | 用途 | 被解析脚本 |
|--------|------|-----------|
| `task_plan.md` | 主计划：Goal/VC/Phase/范围限制/Drift Log | check-complete.sh, sync-todos.sh, check-scope.sh |
| `findings.md` | 外部记忆：需求/调研/决策/2-Action Rule | reference.md 引用 |
| `verification.md` | VC 明细 + Phase Gates + Goal Gate + 5Q Reboot | completion-gate.md |
| `progress.md` | 会话日志：动作/测试/错误记录 | session-catchup.ts |
| `notepad-learnings.md` | 经验记录：New Requests/What Worked/Files Modified | 会话结束归档 |

### 2.2 Variant 模板（32 个 — 任务开启期选其一；2026-09-29 task-v095 由 13 修正，mini-lite d6a0f76 / video 51ca883 / video-fix task-v093 收编，memory-hygiene task-v109 收录；2026-10-01 task-videop1-planimage-001 +image；2026-10-01 task-videop1-videotpl-001 +视频工序 11 类；task-v115 videop1 回流收编 17→29；task-l0lite-exempt 20261103 +l0-lite 极简豁免档；后续 +longform-continuity 长篇一致性档，task-project-cleanup-20261211 +project-cleanup，实态 32 类）

| 文件名 | 适用场景 | 关键 VC 字段 |
|--------|---------|--------------|
| `variant/research-type.md` | 关键词调研/SERP/竞品 | _channel_attempts[] / 数据源 ≥2 |
| `variant/diagnostic-type.md` | skill 审计/bug 排查 | S59 Read 门 / S64 路径验证 |
| `variant/writing-type.md` | 长文/文章/文档 | SEO 字段 / 配图 ≥3 |
| `variant/longform-continuity-type.md` | 长篇小说/连载/剧集长篇/长论文/跨章节一致性长文（须加载 longform-continuity 技能，项目级大纲/设定库/知识库先行） | 跨章节一致性 / 大纲·设定库对齐 / 长篇元数据 |
| `variant/publish-type.md` | API 发布/跨平台 | API 200 / 幂等性 |
| `variant/code-edit-type.md` | 单/多文件代码编辑 | diff / lint / 测试 |
| `variant/refactor-type.md` | 代码重构/瘦身 | 行为不变 / 复杂度下降 |
| `variant/bugfix-type.md` | bug 修复/根因定位 | 复现 / 根因证据 / 回归 |
| `variant/migration-type.md` (v2) | 跨语言/框架迁移 | 基线归档 / 双跑对照 |
| `variant/test-writing-type.md` (v2) | 单元/集成/E2E 测试 | 用例数 / 覆盖率 / 边界 |
| `variant/deployment-type.md` (v2) | 部署/CI-CD/Docker | staging 验证 / 健康检查 / 回滚预案 |
| `variant/performance-tuning-type.md` (v2) | 性能瓶颈定位 | 基线 benchmark / P95 降幅 / 资源 |
| `variant/schema-migration-type.md` (v2) | DB schema 变更 | 可逆 up/down / 数据零丢失 |
| `variant/rule-enhancement-type.md` (v2,沉淀) | 技能规则增强/新增 Rule/门控守护 | 条款锚 / 三档键 / selftest 守护 |
| `variant/mini-lite-type.md` | 轻量任务（≤2 文件 ∧ ≤15min ∧ 单模块，Rule 38.2） | 单 Phase / 仪式区块白名单 38.3 |
| `variant/l0-lite-type.md` | L0-T 极简 stub/零 attest/哨兵解除专用（中重任务禁用，不替代 mini-lite） | ≤12 行 stub / plan_tier: mini |
| `variant/video-type.md` | 视频创作（母图/分镜/镜头生产/成片质检） | 人工门 32.2 / QC 8 类 |
| `variant/video-fix-type.md` (v3, task-v093 收录) | 视频修正/局部重生成/QC FAIL 处置 | disposition_ref 必填 / full-regen 仅 d 级显式批准 |
| `variant/memory-hygiene-type.md` (v4, task-v109 收录) | 记忆体系盘点/整理/治理 | M1 盘点表 / M2 四维校验 / M3 四态处置 / M4 修正版抽验 / M5 写入三要素 |
| `variant/project-cleanup-type.md` (v1, task-project-cleanup-20261211 收录) | 项目临时文件/临时文档/冗余垃圾盘点与清理整理 | C1 盘点表 / C2 留存价值四问 / C3 四态处置 / C4 回滚登记 / C5 门复用；执行引擎=Skill(sync-cleanup) |
| `variant/image-type.md` (v1, task-videop1-planimage-001 收录) | 图像生成（母图/关键帧批/修词重抽；静默自动） | 三检闭环 / 预算账本 / 静默纪律 |
| `variant/script-dev-type.md` (videotpl) | 剧本工序 M0-M3+合规审查（零生成） | 原子六相 / 八红线 / M0 放行门 |
| `variant/character-design-type.md` (videotpl) | 角色设计+一致性锁定 | 根图先行 / G1 终审 / MCD 锁 |
| `variant/multiview-ref-type.md` (videotpl) | 多视角参考图补制（全静默） | i2i 派生 / 合版护栏 / 预算账本 |
| `variant/storyboard-type.md` (videotpl) | 分镜规划与镜头拆解 | walk_lock / geo lock / 四步准入 |
| `variant/prompt-struct-type.md` (videotpl) | 图像提示词结构化（零生成） | 四段式 / 判定层快审 |
| `variant/video-prompt-type.md` (videotpl) | 视频提示词转换（零视频调用） | 槽位配置 / 机械门 0.4-2.5 |
| `variant/motion-camera-type.md` (videotpl) | 运动与运镜控制（零生成） | 运动卡 / POV 纪律 / 可行性 |
| `variant/physics-compliance-type.md` (videotpl) | 物理事实与交通合规核验（零生成） | 风险状态卡 / 判定清单 / 多态声明 |
| `variant/qc-defect-type.md` (videotpl) | 质量审查与缺陷检测 | 机检+亲检 / 四级处置 / 判例固化 |
| `variant/audio-voice-type.md` (videotpl) | 音频配音对齐（零生成） | 声线表 / 语言锁三层 |
| `variant/final-assembly-type.md` (videotpl) | 终剪组装验证 | seam 5 边界 / 成片判定 / NAS |

**决策树**详见 `references/template-mapping.md`（模板类型决策树与映射规则）；触发：选择 plan 模板类型、查关键词匹配或机制画像时；关键词：template-mapping, 决策树, 模板选型, Rule37。`plan-writer` agent 按关键词自动匹配。各类型适用的机制画像见 template-mapping.md §九（Rule 37）。

### 2.3 辅助模板（v2.1 新增）

| 文件名 | 用途 |
|--------|------|
| `batch_report.md` | 批量处理质量门控八字段报告（Rule 18.6 配套） |
| `subagent_dispatch.md` | 子代理派发 prompt 九字段模板(含计划三文件必传 + 8 字段严格返回)(Rule 22.4 配套) |
| `decision-point.md` + `json/decision-point.template.json` | 辅助过程模板：决策四分类（用户决策/自动/停止/手动衔接），template_checks 驱动（DP-01..04）；非 plan-type variant |
| `dirty-worktree.md` + `json/dirty-worktree.template.json` | 辅助过程模板：dirty worktree 三分类归因闸门，template_checks 驱动（DW-01..04）；非 plan-type variant |

> 注：`cost_log.md`（原 v2.1 入清单第 3 辅助，Rule 17 配套）已随后续版本移除——templates/ 现存 `ls` 无此文件（2026-10-13 同步员核销），入清单辅助计数由 3 减为 2。2026-11-29 task-skill-templates-p4：新增 2 个 JSON 辅助过程模板（decision-point/dirty-worktree，template_checks 驱动，非 plan-type variant），辅助计数 2→4。

> 注（JSON-only 项目适配模板，2026-12-08 task-kit-align-spec2 S1 补录）：`json/rule-clause-cascade.template.json`（**template_type=`rule-clause-cascade`**，spec_version=2）——**简介**=规则/条款级联修订的计划模板（规则增款、条款修订时的级联同步）；**场景**=`规则增款` / `条款修订` / `纪律域级联同步` / `Rule 编号增补·子条插段` / `卫星路由与计数联动`。本仓项目适配、**仅 JSON 形态**（`templates/variant/` 无对应 `rule-clause-cascade-type.md`，故不计入 31 variant 与 40 入清单口径），选型经 `template-catalog.sh list --json --scope all`（source=json）取用。

**总文件数**:5 核心 + 4 辅助 + 31 variant = **40 个入清单模板**；另有 6 个现存顶层文件不入此口径——knowledge-brief.md（第 6 计划文件）/user-session-log.md（第 7 计划文件）/shared-tracker.md（Rule 30 区块模板）/delivery-summary.md（交付总结模板）/deprecated.md（Rule 73.5 废弃内容隔离区）/session-handoff.md（Rule 67.4 会话交接文档）。templates/ 实际 **46 个 .md**（2026-11-29 +decision-point.md/+dirty-worktree.md；2026-11-03 task-l0lite-exempt +l0-lite-type 极简豁免档；+longform-continuity-type；历史实测口径沿用并补登记）。

### 2.4 标准章节：「📚 必要知识储备」（35/46 个模板文件统一含 — 11 个例外：variant/mini-lite-type、variant/l0-lite-type、variant/longform-continuity-type、knowledge-brief、shared-tracker、delivery-summary、deprecated、session-handoff、user-session-log、decision-point、dirty-worktree；v2.3 新增，v093 +video-fix，planimage +image，videotpl +11，task-l0lite-exempt +l0-lite-type）

**目的**：任务知识库对齐——计划创建时列出本任务依赖的知识源（规范/标准、官方文档、项目内部文档/知识库、文献/论文、图书/教程），Phase 1 开工前逐项确认「必读」项可获取；缺失 → STOP 记入 Errors，禁止凭记忆硬写。

- **统一标题**：`## 📚 必要知识储备`（副标题按模板适配）——全库唯一 grep 锚，可用 `grep -rl --include='*.md' "## 📚 必要知识储备" templates/ | wc -l` 验收（应为 35；例外 11 个：knowledge-brief、shared-tracker、variant/mini-lite-type、variant/l0-lite-type、variant/longform-continuity-type、delivery-summary、deprecated、session-handoff、user-session-log、decision-point、dirty-worktree——deprecated/session-handoff 经 2026-10-13 审计修复已移除非统一形式锚、改独立编号标题不计入；task-v115 videop1 回流 12 类全含锚，task-l0lite-exempt +l0-lite-type；实测 35）
- **task_plan 系（主模板 + 31 variant，含锚 28——mini-lite/l0-lite/longform-continuity 除外）**：完整五类知识源表 + 填写规则，插入于「⚠️ 执行范围限制」之后；variant 另含 1 行类型示例行（如 bugfix=官方 Issue/changelog、schema-migration=DB 官方 DDL 文档）；Phase 1 追加确认 checkbox
- **辅助模板**：轻量适配版——findings=对齐记录、progress=使用记录、verification=符合性核验、batch_report=知识依据、notepad-learnings=储备备注、subagent_dispatch=知识上下文包（随 prompt 注入子代理）
- **契约安全**：该章节属可定制结构区（见 §四）。内容不含 `### Phase N:`、`- **Status:**`、行首 `---`，标题避开 `Batch Report` 字样（防误触 Rule 18.6 正则）；插入位置必须在「⚠️ 执行范围限制」区块**完整结束之后**——该区块被 check-conflicts.sh / check-drift.sh 经统一库 scripts/lib/plan-parse.sh 的 `plan_parse_scope` 提取（check-conflicts 默认形态、check-drift 列限形态，语义权威源见库头注），任何 `##` 级标题插入区块中间都会截断 scope 提取

### 2.5 knowledge-brief.md（第 6 计划文件 — task-v067 新增）

- 定位：五段结构（任务速览/已验证事实/关键文件锚点表/易错点清单/S-unit 材料包索引）；计划期由 plan-writer 产出，执行期各 S-unit 完成后回填 §2/§3
- 差异：本模板不含 2.4 所述「📚 必要知识储备」章节（头部注释已声明），故 §2.4「统一标题」条的 grep 锚计数 `grep -rl --include='*.md' "## 📚 必要知识储备" templates/ | wc -l` 现为 35（31 variant 中 28 含锚+顶层 7 含锚=35；= 46 总 − 11 无锚例外：knowledge-brief/shared-tracker/variant/mini-lite-type/variant/l0-lite-type/variant/longform-continuity-type/delivery-summary/deprecated/session-handoff/user-session-log/decision-point/dirty-worktree）；由 init-session.sh 建档并计入白名单（模板白名单 5→6，见 template-mapping.md §七）

### 2.6 新模板调研需求判定条目（Rule 75.6 — task-v163）

新 variant 模板生成时必须判定是否需调研触点（三态：必需/可选/不需要），判定依据=该模板类型的任务是否典型需要网络调研：

| 模板类型 | 调研触点判定 | 理由 |
|----------|-------------|------|
| research-type | 必需（NET-RESEARCH） | 调研类任务默认需网络调研 |
| code-edit/script-dev-type | 必需（现成方案+GitHub 检索） | 实现类任务必须先检索现成实现 |
| deployment-type | 必需（官方文档+社区方案） | 配置类任务必须先查官方文档 |
| 其他类型 | 可选（视具体任务而定） | 按 Rule 75.1 三态分析逐个判定 |

判定结果必须写入模板（调研触点行或"不需要调研"声明），无判定=模板不完整。

### 2.7 JSON 模板结构与 checklist/block 约定（task-json-template-20261125）

<!-- [2026-11-25 task-json-template-docs] What: 增量补写 JSON 权威源的结构、block 与勾选约定；Why: §2.1-2.6 全以 MD 为对象，JSON 落地后勾选/表格的表达位置与「手改 MD 无效」的判定口径缺文本承载。 -->

**权威源**：`templates/json/<type>.template.json`（35 个）；variant MD 为教学视图。**结构**：`{schema_version:1, meta:{template_type,name,summary,scenarios,features,lineage{level,parent,base,spec_version,pruned,pruned_reason}}, sections:[{id,anchor,level,kind:ref|blocks,required,ref?:{path,renderer},blocks?:[]}]}`；`kind=ref` 由 planctl 核心渲染器填值，`kind=blocks` 按 `anchor` 在核心段之后按序追加。

**block 约定**：`markdown{text}` / `table{header,rows}` / `checklist{items:[{id,text,checked:false,note,tags?}]}` / `raw`。checklist item 的 `id` 全模板唯一（init 扁平化遇重复即拒绝），`checked` 严格 bool，`text` 即渲染文案；init 落 `template_checks`，渲染的 `- [x]/[ ]` 只读该数组——**手改 MD 勾态会被下一次 render 覆盖**；`check-state-consistency.sh` 按 JSON 做负控制（JSON 不可读/解析异常=FAIL，禁回退 MD）。

**转换工具**：`bash ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/template-catalog.sh to-json --dry-run` 先看 33 条源→目标与字段计数，`--write` 才落盘；旧 `--template-body-from` 仅供无 JSON 的存量计划兼容（deprecated）。

---

## 三、引用方式（推荐）

### 方式 A：项目级覆盖（推荐，全项目生效）

```bash
# 创建项目级模板目录（ZCode 优先；Claude Code 兼容位为 .claude/plan-templates/，仅 compat fallback）
mkdir -p /path/to/project/.zcode/plan-templates/
# 可选：用户级模板目录（跨项目复用，保存前须用户授权）
mkdir -p /<user-templates-root>/

# 复制并修改需要的模板（项目级示例）
cp ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/task_plan.md /path/to/project/.zcode/plan-templates/

# 编辑内容，适配本项目的 phase 结构
vi /path/to/project/.zcode/plan-templates/task_plan.md
# Claude Code 兼容对应：将 .zcode/ 替换为 .claude/（仅 compat fallback 场景）
```

**优势**：无需修改 skill 文件，所有后续任务自动使用新模板。

### 方式 B：skill 内绝对路径引用（单 skill 定制）

```markdown
<!-- 在 SKILL.md 中引用 -->
执行前读取模板：`Read ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/task_plan.md`
```

**优势**：skill 自有模板定义，不依赖项目配置。

### 方式 C：场景化变体（深度定制）

```bash
# 项目级放变体文件（ZCode 平台目录为 .zcode/plan-templates/，Claude Code 为 .claude/plan-templates/，以下以 .claude 为例）
cp ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/task_plan.md \
   .claude/plan-templates/task_plan.md

# skill 内 cp 后改名使用
cp ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/task_plan.md \
   plans/{task-id}/task_plan.md
```

---

## 四、脚本契约标记（禁止改动格式）

以下标记被 3 个下游脚本硬解析，**定制时禁止改动格式**：

| 固定标记 | 被谁解析 | 位置 |
|---------|---------|------|
| `### Phase N: {标题}` | check-complete.sh:14 / sync-todos.sh:54-56 | task_plan.md |
| `- **Status:** complete\|in_progress\|pending` | check-complete.sh:17-19 / sync-todos.sh:63-66 | task_plan.md |
| 5 个文件名白名单 | init-session.sh:62 / check-scope.sh:59 | init 逻辑 |
| fallback `[complete]` inline | check-complete.sh:23-25 | 无 **Status:** 时启用 |

**可自由定制区域**：
- Phase 数量（3-7 个）
- VC 条目内容与验证方式
- Goal 措辞
- 范围限制表内容（根据 skill 实际操作文件定制）
- 注释段（`<!-- ... -->`）
- Key Questions / Decisions / Notes 等结构区
- 模板契约补充指针（task-tpl-verify-fix-20261113 落地）：验证区块契约（VC 必含行首 `**Verify command**:`，判据源 attest-plan.sh:244-285）与 S-unit 10 列序契约（ID/目标/执行体/输入/验收/预估时长/粒度/伴飞/前置/状态，check-plan-dispatch.sh:246-278）详见 `references/template-mapping.md` §7.1（模板契约与字段映射）；触发：编写/校验计划模板 VC 或 S-unit 字段契约时；关键词：template-mapping, VC契约, S-unit, attest-plan。

---

## 五、常见场景定制示例

### 场景 1：调研任务

基于 `task_plan.md`，Phase 1 增加调研策略 check：

```markdown
### Phase 1: Research & Discovery
- [ ] 确认 ≥3 种搜索策略（关键词/Bing/文档）
- [ ] 记录 _channel_attempts[] 字段
- [ ] 输出 findings.md
- **Status:** pending
```

### 场景 2：Bug 修复

增加根因定位 Gate：

```markdown
### Phase 1: Root Cause Analysis
- [ ] 复现步骤已记录
- [ ] 证据链完整（日志/堆栈/最小复现）
- [ ] 根因已定位（非症状修复）
- **Status:** pending

⚠️ 禁止在 Phase 1 complete 前进入修复
```

### 场景 3：链式任务（多 skill 接力）

适用：调研→创作→发布等跨 skill 任务。`task_plan.md` 允许多个 Block，用 `---` 分隔。

```markdown
## 🔗 Chain 区块交接配置

| 字段 | 值 |
|------|-----|
| **chain_mode** | linked |
| **current_block** | Block 1 |
| **handoff_on_complete** | ✅ |

### Block 1: 调研阶段
| 字段 | 值 |
|------|-----|
| **goal** | 完成 keyword research |
| **passes_to** | Block 2: `data/{site}/{id}/research/research_data.json` |
| **status** | in_progress |

### Block 2: 创作阶段
| 字段 | 值 |
|------|-----|
| **goal** | 创作 article.json |
| **depends_on** | Block 1 → `data/{site}/{id}/research/research_data.json` |
| **passes_to** | Block 3: `data/{site}/{id}/article/article.json` |
| **status** | pending |

---
## Goal
[Block 2 独立目标]
## Phases
### Phase 1: [创作相关阶段]
...
（每个 block 保持完整 task_plan 结构）
```

### 场景 4：fan-out 派发（一对多）

Phase 对齐管线 Phase 0→6，范围限制表列 `data/{site}/{id}/`：

```markdown
## ⚠️ 执行范围限制
| 类别 | 允许的文件 | 禁止 |
|-------|------------|------|
| 文章数据 | data/{site}/{id}/article/* | data/ 其他站点 |
| 研究数据 | data/{site}/{id}/research/* | 其他路径 |
| 计划文件 | plans/task-{id}/* | 其他 plan 目录 |
```

### 场景 5: 「🧰 工具选择与编排」区块定制（Rule 40 — task-v097）

**何时填**: plan-writer 撰写 standard/full 档计划时随计划产出;执行期工具变更时回填。mini 档豁免（Rule 38.3,mini-lite-type.md 头部有豁免声明行）。

**字段说明**:
- 工具面表 3 列: Phase / 命中工具面（Rule 40.1 六类之一或组合: /workflow 动态工作流、/goal 会话目标、Agent 子代理、卫星技能、MCP/平台工具、机械守卫脚本）/ 选择理由（一句话,选型依据=template-mapping.md §工具选择映射）
- workflow 编排判定行（Rule 40.4）: 命中 39.8 激活条件（独立并行子任务可 fan-out / 长链多 skill 接力可复用 / 用户点名）→ 登记“CreateWorkflow 路由（39.8 条件命中）”并执行期按 39.8 三件套主动创建；未命中 → 写“按 Rule 21.4 声明制调度（并行默认+声明组，未声明=串行，10-02）”
- /goal 对齐行（Rule 40.3）: 注明 Goal+VC 与 session goal 的映射关系;如实披露 /goal 为用户侧 harness 命令,技能层不可代调

**定制红线**: ① 定位声明（"上游分析记录,不替代 Executor 委派门控机器事实源"）禁删;② 区块内禁出现 `### Phase N:` / `**Status:**` / `**Executor:**` 三形态伪行（防 check-delegation 状态机误读）;③ mini 档禁加本区块;④ 工具面命名须对齐 Rule 40.1 六类措辞;⑤ 路径引用遵守本文档 §七 规范。

---

## 六、定制后验证 Checklist

```bash
# 1. 格式完整性
bash ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/check-complete.sh
# 应返回 exit 0

# 2. Phase 解析数
grep -c "### Phase" task_plan.md
# 应 ≥ 3

# 3. Status 标记解析
grep -c "\*\*Status:\*\*" task_plan.md
# 应 = Phase 数

# 4. 文件名白名单
ls *.md | sort
# 应包含: findings.md, notepad-learnings.md, progress.md, task_plan.md, verification.md
```

---

## 七、路径引用规范

**禁止使用相对路径**（从不同 skill 目录执行会落空）：

```markdown
❌ 错误：Read templates/task_plan.md
❌ 错误：Read ./templates/task_plan.md
```

**必须使用绝对路径**：

```markdown
✅ 正确：Read ${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/task_plan.md
✅ 正确：Read "${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/task_plan.md"
```

**配置层外置**（`config.json`）：

```json
{
  "template_priority": ["project-level", "user-level", "built-in"]
}
```

> 说明：`template_priority` 为描述性配置，实际模板发现/路由顺序以 `init-session.sh` / `check-template-type.sh` 脚本为准（ZCode-first：`.zcode/plan-templates` 优先，`.claude/plan-templates` 仅 compat fallback）。

---

## 八、参考文件

| 文件 | 路径 |
|------|------|
| 主模板 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/templates/task_plan.md` |
| 初始化脚本 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/init-session.sh` |
| 完成检测 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/check-complete.sh` |
| 范围检查 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/check-scope.sh` |
| Todo 同步 | `${TASK_PLANNER_ROOT:-<skills-root>/task-planner}/scripts/sync-todos.sh` |
