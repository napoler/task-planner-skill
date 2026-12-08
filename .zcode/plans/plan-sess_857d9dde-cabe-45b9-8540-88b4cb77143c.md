# 方案：Superpowers/OpenSpec 从「可选路由」升格为「强制核心步骤 + 架构移交」

## Context
你的原话（11-15 `plans/archive/task-specmode-integration-20261115/user-session-log.md:42`）：把任务计划等更专业的内容交给 Superpowers/OpenSpec，本仓只做忠实的记录者与调度者。11-23（`plans/task-todo-default-engine-20261123/user-session-log.md:46,56`）再次纠正：两族作为推进引擎从未被有效利用，需深层修正。现状核查结论：① `skills/task-planner/SKILL.md:75` 的唯一路由行位于 §65「卫星激活目录（按需激活）」，`:83` 规定未声明 `activations` 即零注入；② 部署位 `~/.zcode/skills/task-planner/SKILL.md`（61 行）三词命中数=0，因为薄壳由 `lib/install-stub.sh` 生成，源仓条款从未进端点加载面；③ `skill_collab_enforce` 默认 warn 且 `enforce` 档原文标注「语义预留、无 hook 校验」；④ `plan-collab-router` 自称纯知识层无 config/hook/scripts。故单行路由不可能确保接管。你选择了「核心步骤文本化 + 架构移交」：不加新机器门，把调用写成加载即生效的强制前置步骤，两端加载面同步。

## 产出示例实物（先审实物，再落条款 —— 项目 §2.5）
拟新增段落（源仓 SKILL.md 与四类薄壳共用同一文本，约 1.2KB，置于 TOP0/方法论之后、ENGINE 之前）：

```markdown
## 核心执行链：Superpowers/OpenSpec 入口（P0 — 每任务必走）

1. [M] **技能入口先行**：收到任务的第一个动作 = `Skill(skill="using-superpowers")`；扫描技能面，命中即经 `Skill()` 实际调用，禁只在文本中提及。
2. [M] **专业内容移交**：设计/头脑风暴/方案选型 → `Skill(skill="brainstorming")`，承接物=选项/设计文档；需求规格/变更/规格化管理 → 先 CLI 探针再 `Skill(skill="openspec-explore")` / `Skill(skill="openspec-propose")` 等，承接物=change 目录/spec 产物。task-planner 只做忠实记录者与调度者，禁把两族内容复制进本仓。
3. [M] **协同评估**：计划期经 `Skill(skill="plan-collab-router")` 按复杂度与三族判定矩阵择一或叠加；嵌入与移交互斥，CLI 缺失标「不可接管」并登记。
4. [M] **承接物登记**：上述调用产物经 `planctl add` 登记到 actions/findings（或链外专档 user-session-log.md），无承接物=未执行本步；禁手改 render 派生视图。
> 本段为强制核心步骤，不是「卫星按需激活」路由行；未激活任何卫星也必须执行。细则：`../plan-collab-router/references/skill-collaboration.md`。
```

## 实施步骤（唯一推荐方案）
1. **隔离与记账**：从 master 建 worktree `tmp/worktrees/task-sp-core-step-20261208`（分支 `wt/task-sp-core-step-20261208`）；把用户本次选择（verbatim 选项文本）经 `skills/authority-ledger/scripts/authorityctl.py` 入库（`--confirm-user`，你在 AskUserQuestion 已明确选定）；计划账本登记决策行后再动手。
2. **canonical 源**：`skills/task-planner/SKILL.md` 加入上述段落（§方法论引导之后、§定位之前）；§新指令收口（:62-63）追加第 ⓪ 步「技能入口先行」；§I/O 契约与协同路由（:89-90）把协同指针指向新段；卫星表 :75 保留但标注「完整强制流程见核心执行链，非按需」。保持 S87 入口预算 ≤20000B。
3. **薄壳生成器三面同改**：`skills/task-planner/lib/install-stub.sh` 定义 `COLLAB_CORE_BLOCK`（与上述文本一致，带 What/Why/日期注释，沿用 TOP0_BLOCK/DELIVERY_BLOCK 惯例），在 claude-settings、zcode-frontmatter、opencode/cursor/continue/agents-frontmatter 四个模板分支注入 `${COLLAB_CORE_BLOCK}`（TOP0/METHOD 之后、ENGINE 之前）。
4. **部署位同步**（你已明确选择同步）：从 worktree 运行 `install.sh --no-backup` / `smart-merge-back.sh --deploy`（禁直接编辑 `~/.zcode/skills/**` 等部署位文件），覆盖 ~/.zcode、~/.agents 等宿主位。
5. **验证（无新增门）**：`bash -n skills/task-planner/lib/install-stub.sh`；grep 三面锚（源仓、生成器、四个部署薄壳各含核心段）；`TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh` 期望 N pass/0 fail；`bash skills/task-planner/scripts/run-selftests.sh --fresh` 全量回归；逐项复验并记录证据行。
6. **合并收尾**：worktree status 干净且主仓无任务范围重叠变更（已核查两个目标文件当前 clean），`git merge --no-ff wt/task-sp-core-step-20261208`，`git worktree remove` + `git branch -d`；交付四字段总结并明确披露剩余风险。

## 不做清单（防漂移）
- 不加任何新脚本/hook/守护断言/selftest 断言/机器门（你已选文本方案；全局 §二 文本优先）。
- 不改 `skill_collab_enforce` 默认值与 `enforce` 语义、不改 todo 引擎、不改 `using-superpowers`/`plan-collab-router`/`openspec-*` 技能定义。
- 不把 Superpowers/OpenSpec 内容复制进本仓（你 11-15 的 R6 禁令）。
- 不直接编辑部署位文件；不碰主工作树（R7 worktree 隔离）。

## 验收标准
- 源仓 SKILL.md 与四类部署薄壳均可见「## 核心执行链：Superpowers/OpenSpec 入口（P0 — 每任务必走）」全文，grep 三面一致；
- verify.sh 0 fail；全量 selftest 无新增 FAIL；
- 你复查实物段落：调用即承接物登记，task-planner 定位=记录者+调度者；
- 诚实披露：文本强制不等于机器保证——本方案消除「端点不可见」与「按需可选」两个结构性缺口，但仍依赖执行体遵守文本（这是你选定形态的固有边界，未隐藏）。

## 验证命令
```bash
bash -n skills/task-planner/lib/install-stub.sh
grep -n '核心执行链：Superpowers' skills/task-planner/SKILL.md skills/task-planner/lib/install-stub.sh
grep -l '核心执行链：Superpowers' ~/.zcode/skills/task-planner/SKILL.md ~/.agents/skills/task-planner/SKILL.md ~/.claude/skills/task-planner/SKILL.md ~/.config/opencode/skills/task-planner/SKILL.md 2>/dev/null
TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh
bash skills/task-planner/scripts/run-selftests.sh --fresh
```