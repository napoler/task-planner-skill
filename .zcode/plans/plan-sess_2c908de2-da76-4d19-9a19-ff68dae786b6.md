# 计划：规范消费驱动链（把 Spec-Baseline 做成和「用户需求原文」同级的一等公民）

## Context

事故会话 `sess_8ef5b202`（StoryLab《钓友请就位》）用 `mini-lite` 极简骨架做规划，94 集小说约 29 分钟写完，验收只数文件数/字数/禁词/哈希，命名、句子、短剧节奏、母图对应全部失守。

取证结论：**项目规范并不缺，缺的是技能里“规范”的驱动点。** 「用户需求原文」之所以每次都在，是因为它有一条驱动链：init 注入 → attest 不过不锁 → R→VC 覆盖门。「规范基线」（Rule 51.15）没有这条链，所以每次都可以合法地不存在。

本计划把这条已验证有效的链完整复刻到规范上，并修掉 3 个把创作任务推下规范骨架的脚本缺陷。

**范围**：仅本仓库 `skills/`（你已裁决：StoryLab 不动、不做剧集重放）。
**约束**：不加派发前拦截、不新增 hook、不改 `cli/config.json`（遵守你 11-23 的裁决：“每次执行 Agent 前都做预检绝对不合理”；hook 是超时税）。

---

## 一、根因（全部有盘上证据）

| # | 缺口 | 证据 |
|---|---|---|
| 1 | 规范基线**不在锁定硬门里**：attest 只硬性要求 需求原文/R 行/R→VC 映射/根源覆盖表 四锚 | `attest-plan.sh:311-331` |
| 2 | 规范基线只存在于 `general` 模板；全部创作模板没有（派生模板缺该锚仅 warn） | `check-template-principles.sh:193` vs `:229` |
| 3 | 默认档位 `mini`，`mini-lite` 白名单禁止知识/规范区块 | `SKILL.md:52-53`；Rule 38.3/38.4 |
| 4 | **init 自身会产出错配计划**：轻量档把 JSON 模板强制改成 mini-lite，而档位未声明时取 standard | `init-session.sh:826-851`、`:1216-1221` |
| 5 | 档位/模板错配不拦：`plan_tier_enforce` 默认 warn，且只复核“降档声明”，不复核“轻量模板+standard 标签” | `check-tier-consistency.sh` 头注释；Rule 38.5 |
| 6 | 项目级 `*-type.md` 创作模板被白名单拒收（只认项目级 JSON） | `check-template-type.sh:20-40` |
| 7 | 规范基线“四环绑定”全为纯文本；`check-dispatch.sh`/`check-complete.sh` 对 `spec_baseline` 零引用；机制只认 `MK`（必保事实），新创作的规范无处登记 | grep 实测 0 命中；`planctl.py:1274` |
| 8 | 必选 todo 基线组 B1–B18 没有任何“规范消费”项 | `sync-todos.sh:373-430` |
| 9 | **粒度硬门可靠“不填”绕过**：粒度三值未填报/不可解析 → SKIPPED | `check-plan-dispatch.sh:301-303` |
| 10 | plan-writer 无硬条款要求读项目规范并写进计划；派发回执无“消费了哪些规范”；验收门无命名/节奏/句子/参考对应必检项 | `companion/agents/plan-writer.md`；`subagent_dispatch.md:106-117`；Rule 84.7 |

**事故现场对照**：`plans/task-diaoyou-novel-fullseason-001/plan-state.json` = `tier: standard` + `template_ref: mini-lite`，`spec_baseline/knowledge/knowledge_use` 全空；`task_plan.md:55-59` 五条 VC 全为计数；`:87,:96` 写小说的 S2/S3 输入栏只有产出路径、伴飞技能=无；`knowledge-brief.md:25` 占位符原样未填。

---

## 二、设计

**驱动链**：init 注入+脚本扫描 → CLI 登记 → attest 拒锁 → todo B19 每轮在场 → 派发块由 CLI 生成 → 终验逐条核验表。

**三条不变量**：
1. **无规范基线 = 计划无效**（全档位，l0-lite 零 attest 除外）。
2. **内容类计划四槽齐全**：命名 / 节奏 / 语言 / 参考对应——正对应用户本次的四项投诉；缺槽须显式 `NA` + 理由。
3. **规范未逐条验真 = 不得判完成**；计数型判据不能单独充当规范覆盖。

**复用而非新造**：复用既有 `spec_baseline` 字段与 Rule 51.15 条款、`R→VC 映射` 的覆盖检查范式、sync-todos 的 B12–B18 收据模式、attest 的 shell-out 门链模式、`.git-baseline.json` 式 sidecar。

---

## 三、产出示例实物（实现后以实跑输出替换；数据取自事故任务真实规范源）

**① 规范基线块（事故任务按新机制应有的样子）**
```
## 🔒 规范基线（Rule 51.15 — 全档位必填）
| spec_id | 槽 | 约束原文(verbatim) | 来源锚 | 双向判定式 | 适用S-unit | 结果 |
| SPEC-01 | 节奏 | 单集台词句数≥40；全集均值≥3.3句/10s；前30s≥4.0 | docs/standards/creation-rules.md:166 | 40≤句数 ∧ 3.3≤均值；越界=FAIL | S2,S3 | ☐ |
| SPEC-02 | 语言 | 平均句长8-16字；短句<6字占比≤30%；总字数≤720 | creation-rules.md:166 | 8≤句长≤16 ∧ 短句占比≤30%；越界=FAIL | S2,S3 | ☐ |
| SPEC-03 | 命名 | canon主名以角色卡为准；仅柯换↔柯盈、向导↔向晚两组别名 | cards/collection-grid-map.md:9,50-54 | 人名集合 ⊆ {14主名∪2别名}；越界=0 | S2,S3 | ☐ |
| SPEC-04 | 参考对应 | 母图:<图集ID> 第X行第Y格；引用R3C3缺口=FAIL | cards/collection-grid-map.md:10,40-48 | 坐标∈14有效 ∧ R3C3命中=0 ∧ 角色↔格位一致 | S3 | ☐ |
```

**② attest 拒锁输出（事故形态的计划）**
```
[attest] ✗ [spec-baseline] 拒绝锁定：规范基线区块缺失（mini-lite 骨架）
         · [spec-scan] 未执行 → python3 planctl.py spec-scan --plan-dir <dir>
         · 内容类计划四槽缺失：命名/节奏/语言/参考对应
         · 产出型 S-unit S2,S3 未绑定任何 SPEC
[tier-consistency] ✗ template_ref=mini-lite 但 plan_tier=standard
[plan-dispatch]   ✗ S3 粒度三值未填报（Rule 59.1）
```

**③ 必选 todo 行**
```
[ ] B19 规范基线闭环：扫描7候选→SPEC×4/NA×3 已登记→S2,S3 已绑定→核验表 4/4 PASS
    证据=[spec-baseline:PASS] [spec-final:PASS] ｜ 命令: bash check-spec-baseline.sh --final <plan-dir>
```

**④ 派发规范块（`planctl.py spec-brief --sunit S3` 的输出，原样粘入子代理 prompt）**
```
【规范携带块｜Rule 22.4e｜CLI 生成，禁改写/转译】
SPEC-01 40≤单集句数 ∧ 3.3≤均值(句/10s) ｜源 creation-rules.md:166 sha:a1b2c3d4
SPEC-03 人名 ⊆ {秦守拙,田埂,贺喜,罗一鸣,柯换,向导,常远帆,路平,林澈,邵一帧,米小景,岳山,章禾,温叙}+{柯盈,向晚}
回执必须含逐条核验表：`SPEC-01 | 观测:… | PASS`；缺表=本单元不成立。
```

---

## 四、改动清单（逐文件）

### 组 1 · 采集与登记（CLI 落盘）
- **`skills/task-planner/scripts/planctl.py`**
  - 新子命令 `spec-scan`（`--dry-run` 为安全默认）：确定性扫描六类候选源，写入 `spec_baseline` 的 `SRC-n` 待处置行并留 `[spec-scan]` 回执。来源：项目指令文件（`AGENTS.md`/`CLAUDE.md`）及其中的现存路径 / 约定规范目录（`docs/standards/` 等，存在才扫）/ 项目级计划模板 / 项目级技能 `SKILL.md` / 需求行里的路径 / **产出路径祖先目录里的设定资产**（`bible*`、`cards/`、`*-map.*`、`canon*`、`continuity*`）。
  - `add/set spec-baseline`：id 前缀扩为 `SPEC-*` / `NA-*`（`MK*` 原样保留）；新增可选字段 `kind`（naming|rhythm|language|reference|hard）、`check`（可执行命令）、`applies`（S-unit）、`src`（对应 SRC）、`result`/`observed`。
  - 新子命令 `spec-brief --sunit S<n>`：输出该单元的规范携带块。
  - `render`：基线表增列；`verification.md` 自动生成「基线-产物逐条核验表」。
- **`scripts/check-spec-baseline.sh`**（新增，纯 bash/awk，读派生 MD 视图与 sidecar，不依赖 python）
  - 计划期：①基线表在位 ②扫描已执行 ③无 pending ④强制登记类候选逐条有 SPEC 或 NA+理由 ⑤SPEC 行 verbatim/来源锚/判定式非空，且判定式非空话（须含比较符或存在性判据，拒“遵守规范/人工确认”）⑥来源锚文件存在且 sha 一致 ⑦内容类四槽齐全 ⑧每个产出型 S-unit 绑定 ≥1 SPEC ⑨每个 SPEC 被 ≥1 VC 行点名。
  - 终验期 `--final`：核验表每 SPEC 一行、观测非空、证据锚非空、结论 PASS。
  - 通过即写 sidecar `.spec-baseline.json` / `.spec-final.json`。

### 组 2 · 生成面与档位（修 3 个脚本缺陷）
- **`init-session.sh`**：所有档位注入「🔒 规范基线」骨架（复用 51.1/53.1 的“缺哪个补哪个”注入函数，mini 不豁免）；初始化末尾守卫式调用 `spec-scan` 并回显候选数与下一步命令；**档位判定单一化**——`--tier` 与 JSON 模板同源，显式 `template_type`/项目级模板命中时不得被轻量档改写为 mini-lite。
- **`check-tier-consistency.sh`**：新增反向错配硬错（轻量模板 + standard 标签，不受 warn 默认影响）；项目有项目级模板而选 `general`/`mini-lite` 时须有 `[template-select]` 理由。
- **`check-template-type.sh`**：白名单纳入项目级 `*-type.md`（与 JSON 对等）。
- **`check-plan-dispatch.sh`**：粒度三值未填报/不可解析，对 JSON 原生计划由 SKIPPED 改为违规。
- **`templates/json/`**：`mini-lite` 加紧凑版 `sec-spec-baseline`；`longform-continuity`/`writing`/`script-dev`/`storyboard` 加全量版并从 `lineage.pruned` 移除“规范基线”。其余模板由 render 自动出块，31 个 MD variant 不动。

### 组 3 · 锁定与验收接线
- **`attest-plan.sh`**：四道前置门之后 shell-out `check-spec-baseline.sh`，不过不锁；逃生口 `--skip-spec-gate` 须在交付报告披露（同 `--skip-goal-check` 先例）。
- **`check-complete.sh`**：VC-GATE 之后加 `SPEC-GATE`（shell-out `--final`）。

### 组 4 · 驱动点
- **`sync-todos.sh`**：新增 **B19「规范基线闭环」**（证据读两个 sidecar；mini 档不裁剪，需同步改 `:579` 的裁剪表）；`--help` 文案同步。
- **`scripts/lib/plan-recovery.sh`**：mustkeep 增 SPEC 行，压缩后重注入。
- **`zcode-userpromptsubmit.sh`** 的 plan-data 回放块：增规范基线行（≤8 行），每轮把规范摆在眼前。

### 组 5 · 派发与验收契约
- **`templates/subagent_dispatch.md`**：`{spec_baseline}` 行改为必填，注明“由 `planctl spec-brief` 输出原样粘贴，禁手写/转译”；回执增逐条核验表。
- **`templates/verification.md`**：核验表区块。
- **`task-dispatch/references/critical-rules-dispatch.md`** 22.4e、**`verification-gate/references/critical-rules-verification.md`** 84.15/84.7 + `verification-gate/SKILL.md`：同步为机器面口径，写明“计数型判据不得单独充当 SPEC 覆盖”。

### 组 6 · 文本条款与撰写者契约
- `references/critical-rules.md` 51.15 就地增补（全档位/四槽/SRC-NA/扫描回执/锁门）+ 51.1a 锚清单。
- `plan-template-kit/references/critical-rules-template.md` 38.3（mini 白名单加规范基线）、38.6（内容类不自动降档）；`template-mapping.md`（项目级模板优先于内置）；`plan-template-advisor/SKILL.md`。
- `task-discipline/.../critical-rules-discipline.md` 106.7；Rule 85 输入素材 → 归入 `reference` 槽。
- `skills/task-planner/SKILL.md`：SOP 增 `spec-scan`/`spec-brief` 两行调用 + 索引/摘要行。
- **`companion/agents/plan-writer.md`**（仅 prompt 正文，不动 model/frontmatter）：新增必填产出“逐条处置扫描候选、内容类四槽齐全”。⚠️ 属 agent 定义，列出请你一并确认。
- 仓库 `AGENTS.md` 规则区间、`CHANGELOG.md`。

### 组 7 · 测试
- 新增 **`selftest-spec-baseline.sh`**：正例/负例 + 事故形态夹具；登记 `selftest-registry.tsv`。
- 更新受影响的 pin：`selftest-plan-tier.sh`、`selftest-template-*.sh`、`selftest-dispatch.sh`。

---

## 五、不在本次范围（明确声明）
- StoryLab 任何文件；剧集重做。
- 派发前拦截、新 hook、`cli/config.json`。
- `knowledge-brief.md` 与 `user-session-log.md` 在事故计划里也是空模板——观察到但不处理（另案）。
- 事故会话 `sess_8ef5b202` 仍在运行，本任务不触碰它。它用的是旧机制，建议技能部署后再开新会话重做。

---

## 六、验证（机制级）
1. **语法**：`bash -n` / `python3 -m py_compile` 全过。
2. **新 selftest** ± 用例全过。
3. **变异复演（核心验收）**：以事故计划真实形态做夹具（mini-lite + standard、无基线、VC 全计数、S3 粒度未填）→ attest **必须拒锁**；补齐四槽 SPEC + 绑定 S-unit + 核验表 → **放行**；删掉核验表 → check-complete **必须 FAIL**；三步逐项留原始输出。
4. **全量回归**：`run-selftests.sh --fresh`，FAIL 集合与 master 基线对照**零新增**。
5. **只读干跑**：`spec-scan --dry-run` 对 StoryLab 跑一次（不写盘），确认能扫出 `AGENTS.md`、`creation-rules.md`、`cards/collection-grid-map.md`、`bible.md`。
6. **新会话冒烟**：在临时夹具项目跑 init → spec-scan → attest，确认拒锁与放行两种结局。

## 七、部署与生效
改源仓不等于生效（hook 与技能跑的都是部署位）。计划批准即视为授权以下部署动作：
`smart-merge-back.sh --deploy`（5 个部署位）→ `.agents` 位文件级同步 → `install-companion.sh` 同步 plan-writer → `TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh` → 逐文件 diff 确认变更文件在各位 diff=0。新会话生效。

## 八、执行顺序
- **步骤 0**：D 类意图切换登记——在途计划 `task-tier-deadzone-fix-20261125` 写断点检查点后挂起，init 新计划 `task-spec-consumption-chain-20261126`，登记 `[intent-switch]`。
- **隔离**：worktree `tmp/worktrees/task-spec-consumption-chain-20261126`，分支 `wt/task-spec-consumption-chain-20261126`；完成后 `--no-ff` 合并回 `master` 并清理 worktree 与分支。
- **Phase**：组 1 → 组 2 → 组 3 → 组 4+5 → 组 6 → 组 7+验证 → 部署。每个 Phase 完成即做变异复演，不留到最后。
- 全程中文汇报；失败原样报告，不粉饰。