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
- `step-baseline-registry.tsv` 第 24–34 行 rel_path：`task-planner/review-library/<name>/SKILL.md` → `<name>/SKILL.md`。kind=review 列保持不变。

### 4.3 安装 / 门（复用现有，不新造脚本）
- `install.sh` / `smart-merge-back.sh`：移除"池成员"专属软链挂载分支（`install_pool_links` 一类），统一走 `skills/*/` 顶层遍历。
- `verify.sh` / `check-complete.sh` / `selftest-skill-step-baseline.sh`：把"池 vs 顶层"的双口径分支改为统一断言（源仓 rel_path 指向顶层、部署位软链目标为顶层 `<name>/SKILL.md`）。
- 复用 registry 门加一条机械校验：`skills/*/` 顶层之外不得出现 `SKILL.md`（允许 task-planner 自身的 `references/`、`scripts/` 等非 skill 子目录）。具体落点由安装链路调研结果定，禁止新建独立脚本。

### 4.4 规则（用户裁决"固化规则"）
- 项目 `AGENTS.md`：在"主要目录"或"编辑约束"处落一条"所有 skill 一律平铺 `skills/` 顶层，禁止二级 skill 分类目录；新增 skill 直接建 `skills/<name>/`"。
- `critical-rules.md`：新增或扩充一条对应规则（编号顺延，含 Why + 判定式），与机器门形成"文本 + 门"双锚。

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
