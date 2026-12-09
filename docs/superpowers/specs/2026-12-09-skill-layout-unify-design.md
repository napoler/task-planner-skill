# Skill 布局统一设计（消除 review-library 二级分类）

- 日期：2026-12-09
- 状态：设计已批准，待实施
- 触发：用户原话「`/mnt/data/dev/task-planner-skill/skills/task-planner/review-library` 目录下面skill混乱，这是skill后期安装应该采用 `/mnt/data/dev/task-planner-skill/skills/` 目录下面统一安装，同样是skill完全没有区分，区分只会引入错误，也对后期安装带来错误」
- 用户裁决（2026-12-09，AskUserQuestion）：改造范围 = **固化规则 + 复用门**。即在迁移同时落一条"skill 一律平铺 `skills/` 顶层、禁止二级 skill 分类目录"的规则，并复用现有 registry/selftest 门校验，不新造脚本。

## 1. 问题与根因

`skills/task-planner/review-library/` 把 11 个 review 类 skill 放在二级目录，形成"顶层普通 skill vs 二级兜底池 skill"的身份区分。这个区分不是免费的：

- **部署形态错位**：源码在二级，部署位在顶层。5 个宿主位（`~/.zcode/skills`、`~/.agents/skills`、`~/.claude/skills`、`~/.config/opencode/skills`、`~/.cursor/skills`）共 55 个软链全部回指 `task-planner/review-library/<name>`，根因就是源码的二级布局。
- **连串补丁**：为弥合"顶层软链 / 源码回退"的身份差，历史上打了 `4c722b53`（技能身份=运行时加载路径、顶层优先/源码回退告警、11 个 SKILL.md 各改 4 行）、`348c5c5f`（registry 33 行 + rel_path + 门解析 + selftest 动态化）、`c802d8a3`（`.agents` 纳入受管部署）。每次身份规则变动都要级联改 11 份 SKILL.md + registry + 门。
- **路径脆弱**：11 份 `SKILL.md` 正文的相对路径 `../../references/` 是按二级位置算的，一旦平铺即失效，须改 `../task-planner/references/`。

根因一句话：**同一类实体（skill）被人为分成两种存放层级，身份判定与路径计算都得为这层区分买单**。用户的裁决是取消区分本身，而不是继续给区分打补丁。

## 2. 证据（调研实证）

- review-library 下 11 个子目录，各仅 1 个 `SKILL.md`，无更深层子目录、无隐藏文件、无嵌套软链（软链数 0）。
- 11 个 skill 的 `name`：alignment-review、code-quality-review、content-quality-review、data-quality-review、documentation-review、general-review、image-review、release-review、security-review、test-quality-review、ui-quality-review。
- 与 `skills/` 根目录 25 个一级 skill **零重名**（按 frontmatter name 精确比对），平铺无名称冲突。
- 5 宿主位各 11 个软链，全部指向 `task-planner/review-library/<name>`，共 55 个回指软链。
- 11 份 SKILL.md 的 frontmatter 只有 `name` 与 `description` 两字段；正文均有"review-library 兜底池"自述与 `../../references/` 相对路径。
- registry：`skills/task-planner/config/step-baseline-registry.tsv` 第 24–34 行为 11 个 review skill，rel_path 列值为 `task-planner/review-library/<name>/SKILL.md`。

## 3. 终态（可审查实物）

```
改造前                                  改造后
skills/                                 skills/
├─ task-planner/                        ├─ task-planner/        （框架自身文件，不再含 skill 子目录）
│  ├─ SKILL.md                          │  ├─ SKILL.md
│  ├─ references/                       │  └─ references/
│  └─ review-library/     ← 二级分类    │
│     ├─ alignment-review/SKILL.md      ├─ alignment-review/SKILL.md   ← 平铺，共 36 个一级 skill
│     └─ …×11                           ├─ …
├─ context-corrector/                   ├─ context-corrector/
└─ …×25                                 └─ …

宿主位 ~/.zcode/skills/（×5 宿主）       宿主位（×5）
├─ task-planner/       ← 实体目录        ├─ task-planner/       ← 统一形态
├─ alignment-review →                   ├─ alignment-review    ← 直指顶层，不再回指二级
│  task-planner/review-library/…         └─ …
└─ …×55 回指软链                        （36 个 skill 同一安装规则，零分类分支）
```

## 4. 改动清单

### 4.1 源码（11 个 SKILL.md）
- 物理移动：`skills/task-planner/review-library/<name>/SKILL.md` → `skills/<name>/SKILL.md`（11 个目录），删除空的 `review-library/`。
- 路径修正：每份正文 `../../references/` → `../task-planner/references/`（源仓视角）；部署位视角 `../task-planner/references/` 保持不变（平铺后部署位 11 个 skill 与 task-planner 同级，该相对路径天然成立）。
- 措辞：把"review-library 兜底池"改为"领域审查 skill / 兜底审查"表述；注释"兜底池成员 N/10"改为"领域 + Rule 42.2 第④层消费"。
- **保留**：Rule 42.2 四级检测链第④层审查门的功能语义（这是质量机制，不是目录区分）；11 个 skill 的审查维度、清单、输出合约一字不改。
- alignment-review 的 `skill_read_path:/home/terry/.zcode/skills/alignment-review/SKILL.md` 在平铺后路径仍成立（部署位顶层同名），保留。

### 4.2 配置
- `step-baseline-registry.tsv` 第 24–34 行：`src_path` 列 `task-planner/review-library/<name>/SKILL.md` → `-`（平铺后默认 `<name>/SKILL.md` 即正确；`cc-main-gates.sh:2103-2140` 的源码回退逻辑随该列清空自动收敛，无需改代码）。kind=review 列保持不变。

### 4.3 安装 / 门（复用现有，不新造脚本）
安装链路实证（子代理调研）：
- `install.sh` 本身**无** review-library 分支（它是编排器）。真正的池特例在两处：
  - `lib/install-companion.sh:195-216`：遇 `task-planner` 走池特例 `pool_dir="$REPO_SKILLS/task-planner/review-library"`（199 行）、单层 glob、目标 `<tool-root>/skills/<member>/SKILL.md`（206 行），用 `cp` **复制实体**（非软链），顶层冲突则 WARN skip。删除该特例分支后，192 行 `for skill_dir in "$REPO_SKILLS"/*/` + 218–229 行 `find maxdepth 5` 已覆盖平铺后的 11 个 skill。
  - `scripts/smart-merge-back.sh:984-1009`：`install_pool_links()` 是**唯一** `ln -s` 处（1002 行）；调用点 1100（legacy）、1305（staging/F5）。删除函数 + 两处调用 + header 第 34 行说明，平铺后顶层 skill 由 `install-companion.sh` 复制，不再需要回指软链。
  - `lib/install-stub.sh:421-425`、`lib/verify.sh:406-410`：仅注释含 review-library（说明 rsync 排除锚与嵌套路径告警），逻辑正确，只改注释。
- 门改写（复用同一门载体，不新建脚本）：
  - `scripts/selftest-review-library.sh`：整个脚本围绕 `$RLIB` 池目录（RL-01 目录数=11、RL-09 四级锚、RL-14/15 池分发锚）。**保留文件名与 selftest-registry.tsv:33 登记行**（避免 T03 孤儿门 FAIL），把断言对象改为平铺守护：顶层 36 个 SKILL.md、无二级 skill 目录、registry src 列零嵌套、install-companion/smart-merge-back 无池特例源码命中。
  - `scripts/selftest-registry.tsv:57`：3 个 `review-library/...` dep_anchors 改顶层路径。
  - `scripts/selftest-report-reviewability.sh:67-69,199-202`：3 个池路径改 `$SKILL_ROOT/../<name>/SKILL.md`。
  - `scripts/selftest-skill-step-baseline.sh:224,226,233,246`：fixture 由 `task-planner/review-library/bar/...` 改 `bar/...`（保留"源码回退"用例）。
  - `scripts/selftest-deploy-sync.sh:4,25-26,32,37,57-59`：DS-04 fixture 改名，语义保留为"嵌套目录 SKILL.md 同步"回归。
- 新增机械校验（落在现有门内）：复用 registry 门加一条断言 `skills/*/` 顶层之外不得出现 `SKILL.md`（允许 task-planner 自身 `references/`、`scripts/` 等非 skill 子目录），落在改写后的 selftest-review-library.sh 内，禁止新建独立脚本。

### 4.4 规则（用户裁决"固化规则"）
- 项目 `AGENTS.md:61`：删除 review-library 条目，改为"所有 skill 一律平铺 `skills/` 顶层，禁止二级 skill 分类目录；新增 skill 直接建 `skills/<name>/`"。
- `critical-rules.md`：新增或扩充一条对应规则（编号顺延，含 Why + 判定式），与机器门形成"文本 + 门"双锚。规则域实际落点（调研实证）：`skills/task-discipline/references/critical-rules-discipline-part04.md:10,18`（Rule 42.2 第④层主体锚 + 42.6.4 门指针）与 `part13.md:262-263`（Rule 120.1/120.2 的 alignment-review 与 11 技能载体契约），需同步去掉 `review-library` 路径指向、保留审查语义。

### 4.5 部署
- 按既有 `install.sh` → `verify.sh` 流程重装 5 宿主位，逐位 diff 对账；55 个软链目标实测指向顶层 `<name>/SKILL.md`。

## 5. 明确不做（范围护栏）

- 不改 11 个 skill 的审查维度、清单、证据要求、输出合约、变更记录等实质内容；只改路径与身份措辞。
- 不删除"Rule 42.2 第④层 / 兜底审查"这个功能语义。
- 不新建脚本 / hook / 守护断言；门校验复用现有 registry/selftest 载体。
- 不改部署位源码（部署位是 install.sh 的产物，只通过重装 + 对账改动）。
- 不碰其他未完成任务（45 个 pending 计划）与主仓 4 个 untracked 计划文件。

## 6. 验证方案

1. 静态：`bash -n skills/task-planner/scripts/*.sh`、`python3 -m py_compile skills/task-planner/scripts/*.py`。
2. `install.sh --dry-run` 确认无异常，再执行安装。
3. `TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh`，预期 41 pass / 0 fail（或新增断言后的相应数字，零 fail）。
4. 相关 selftest（至少含 skill-step-baseline、新增平铺断言）零新增 FAIL。
5. 5 宿主位软链目标实测：`ls -l ~/.zcode/skills/<name>` 等，11×5 全部指向顶层 `<name>/SKILL.md`，无 `review-library` 残留。
6. 全仓 `grep -rn review-library` 剩余命中仅限历史计划台账/CHANGELOG，源码与部署链路零命中。
7. worktree 内 `git status` 干净后合并回 master，Read 关键文件 + git log 复验。

## 7. 风险与回滚

- **风险**：11 份 SKILL.md 批量移动+改路径属机械改动，若某份正文含未枚举的特殊相对路径可能漏改。缓解：移动后对 11 份逐份 grep 相对路径与兜底池措辞，抽查 2 份全文。
- **风险**：5 宿主位软链重建若 install.sh 的池分支未清干净会残留回指软链。缓解：步骤 6 的全仓 grep + 逐位软链实测双重校验。
- **回滚**：改动在 `wt/<task-id>` worktree 内，合并前可整支丢弃；部署位重装前由 install.sh 自带备份机制兜底。

## 8. 实施入口

- worktree：`<project-root>/tmp/worktrees/task-skill-layout-unify-20261209`，分支 `wt/task-skill-layout-unify-20261209`。
- 规划：走 task-planner（SessionStart 哨兵已写入），planctl 记录本设计决策（用户裁决"固化规则+复用门"）与验收。
- 本 spec 经用户审核后转实施计划（writing-plans / task-planner init-session）。
