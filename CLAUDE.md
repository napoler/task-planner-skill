# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概览

这是一个 **Claude Code Skill 仓库**，核心是 `task-planner` skill——一套基于文件系统驱动的 AI 代理任务规划与执行框架。灵感来自 Manus 的 Context Engineering 原则，用 Markdown 文件替代 volatile context window 作为持久化工作记忆。

仓库不运行可执行程序，不提供 API——它是一个 skill 包，被 Claude Code / OpenCode 加载后作为子流程工具使用。

**项目定位（2026-11-15 锚定）**：用方法论方案，在不使用高档模型的前提下产出更稳定、更准确的质量内容；子代理优先、专业的事交给专业执行体；持续优化任务执行稳定性，核心是长上下文下的数据流转、记录与压缩优化。完整定位（含用户原话锚）见 [README_zh.md](README_zh.md)「项目定位」。

## 目录结构

```
skills/task-planner/
├── SKILL.md              ← skill 入口：frontmatter + workflow 定义
├── config.json           ← 所有可调阈值（max_vc, retry_count, escalation_threshold 等）
├── reference.md          ← Manus 6 原则 + 3 策略 + 决策矩阵 + 三击协议
├── examples.md           ← 实际使用示例（调研/bugfix/功能开发）
├── scripts/
│   ├── init-session.sh   ← 初始化 task_plan.md + findings.md + progress.md 等
│   ├── check-scope.sh    ← PreToolUse hook：Write/Edit 前验证文件是否在 scope 内
│   ├── sync-todos.sh     ← Phase 状态 → Todo 同步 + plans/INDEX.md 生成（--index 模式）
│   ├── check-complete.sh ← Stop hook：汇总 phase 完成情况
│   └── session-catchup.ts ← 跨会话恢复：扫描历史 session，检测未同步规划更新
├── templates/
│   ├── task_plan.md      ← 主计划模板（含 VC 表、scope 表、phase 追踪）
│   ├── verification.md   ← 验证契约模板（phase gate + 5 问重启检查）
│   ├── findings.md       ← 调研发现记录
│   ├── progress.md       ← 会话进度日志
│   ├── notepad-learnings.md
│   └── knowledge-brief.md ← 任务知识简略要点（第 6 文件，v067 起 init-session 生成，六段结构） <!-- 2026-12-04 alignment-fix 对齐实态：模板 §1-§6 共 6 段，原「五段」过期 -->
└── references/
    ├── critical-rules.md ← Rules 1-131 核心执行约束 <!-- 2026-12-05 task-research-budget-gate-20261205 对齐实态：1-129→1-130（Rule 130 主进程调研隔离与双阈值预算落地） --> <!-- 2026-12-05 task-gitbaseline-ledger-20261205 对齐实态：Rule 129 git-baseline 簿记出口落地（ledger 态+monotonic 判定） --> <!-- 历史：skill-fix 2026-11-25 曾对齐至 Rules 1-113；后续已演进至 1-129；128 于 2026-12-05 落地（spec/ JSON 权威源+加载面内联） --> <!-- 2026-10-09 task-v152 对齐实态 --> <!-- 2026-10-09 task-v153 对齐实态（Rule 66/68 已落地） --> <!-- 2026-10-10 task-v158 演进 1-69→1-71（Rule 71 落地，67/70 已并集） --> <!-- 2026-10-10 task-v163 级联 1-72→1-75（Rule 75 网络调研主动激活落地） --> <!-- 2026-10-14 对齐 1-75→1-83（Rule 81/82/83 落地，核心 14 条） --> <!-- 2026-10-19 task-v191 对齐 1-91→1-92（Rule 92 落地，核心 14 条，task-v190 后实态） --> <!-- 2026-10-21 task-v195 演进 1-92→1-93（Rule 93 规范再召回落地，核心 14 条不变） --> <!-- 2026-10-23 task-focus-plan-split-20261023: Rules 1-93→1-94 --> <!-- 2026-10-23 task-nopause-execfirst-20261023: Rules 1-94→1-95（Rule 95 非必要暂停禁令落地，核心 14 条不变） --> <!-- 2026-10-24 并集解: Rules 1-95→1-96（Rule 96 子代理激活默认落地，task-subagent-boost-20261023） --> <!-- 2026-11-02 task-lazy-escalation-20261102: Rules 1-96→1-97（Rule 97 惰性上抛禁令与不可用判词证据门落地，纪律域，核心 14 条不变） --> <!-- 历史：skill-fix 2026-11-25 曾对齐至 Rules 1-113；后续已演进至 1-126 -->
    <!-- 2026-12-06 task-solution-card-gate-20261206 对齐实态：1-131→1-132（Rule 132 最小改动面方案优选门落地；判例=sess_94d61a7d 口粮链bug） -->
    ├── completion-gate.md← 子代理验证 + 串行同步协议
    ├── goal-gate.md      ← VC 规则 + COMPLETE/PARTIAL/BLOCKED 退出标准
    └── [billing.md → skills/plan-cost-guard/references/billing.md] ← 计费模式说明（已迁出至卫星 skill plan-cost-guard；2026-10-19 task-v191 修正：仓根相对路径应为 skills/ 前缀，原 `../plan-cost-guard/...` 在仓根不解析）
```

## 核心架构

**规划循环（每轮任务执行）：**

```
用户请求 → session-catchup.ts(中断恢复?) → init-session.sh(新建)
→ planctl 填写 plan-state.json(含 VC 表 + Scope 表)+render → 展示计划等待 "yes"
→ 逐 Phase 执行（每 phase 完 planctl phase-done+render + sync-todos.sh --index）
→ 全部 phase complete → 逐条复验 VC → 输出 COMPLETE/PARTIAL/BLOCKED
```

**关键设计决策：**

- `check-scope.sh` 通过 PreToolUse hook 拦截，防止计划外文件写入（exit 1 = blocked；exit 码全表以脚本 `--help` 为准） <!-- 2026-12-04 alignment-fix 对齐实态：check-scope.sh 现仅 exit 0/1，原「exit 2 = 需初始化 plan」已不存在，删除防误导 -->
- `config.json` 是运行时唯一配置入口，所有阈值中心化管理（`max_vc`, `retry_count`, `escalation_threshold` 等）
- 子代理完成"done"后必须 Read 实际文件验证，禁止信任子代理自述——见 `completion-gate.md`
- `session-catchup.ts` 在 workflow 第一步运行，检测上一轮中断点，避免重复劳动

**模板优先级：** `init-session.sh` 先搜 `{project}/.claude/plan-templates/`（项目级），未找到则 fallback 到内置模板。项目可通过此机制覆盖默认行为。

## 开发规范

### 修改 skill 逻辑

所有可执行逻辑（≥10 行或含循环/条件/IO）必须外置到 `scripts/`，SKILL.md 内仅保留单行调用指令。

- 修改 shell 脚本 → 先用 `bash -n` 检查语法，再跑最小可运行测试
- 修改 Python 脚本 → 用 `python3 -c "import ast; ast.parse(open('...').read())"` 检查语法
- `config.json` 修改后需保持 JSON Schema 兼容（`additionalProperties: false`）

### 添加新模板

新增变体模板：在 `templates/variant/` 下新建 `<type>-type.md`，并按 critical-rules.md Rule 34.2 完成三点登记（template-mapping 清单 / plan-writer 映射表 / 本文件模板节）——init-session.sh 白名单自 variant/ 目录动态派生，无需改脚本。

### 新增脚本参数

所有脚本的 CLI 接口必须向后兼容，新参数加默认值，不改现有行为。

## 常用命令

```bash
# 语法检查所有脚本（含新增 check-drift.sh；session-catchup.ts 为 TS，须 bun 运行，v117 R-10 清账）
bash -n skills/task-planner/scripts/*.sh && bash -n skills/task-planner/scripts/check-drift.sh
bun skills/task-planner/scripts/session-catchup.ts

# 验证 config.json schema
python3 -c "import jsonschema, json; jsonschema.validate({}, json.load(open('skills/task-planner/config.json')))"

# 测试 init-session（dry-run，不修改实际文件）
cd /tmp && mkdir -p test-plan && cd $_ && bash <repo>/skills/task-planner/scripts/init-session.sh test-project && cat task_plan.md | head -30 && cd -

# 测试 check-scope
cd /tmp/test-plan && bash <repo>/skills/task-planner/scripts/check-scope.sh Write "task_plan.md" "task_plan.md"; echo "exit: $?"
```

## 版本与许可

- 许可：GPL-3.0（见 `LICENSE`） <!-- 2026-12-04 alignment-fix 对齐实体：LICENSE 文件为 GNU GPL v3（29 June 2007），原「MIT」与实体不符 -->
- 初始提交：2026-08-29 <!-- 2026-12-04 alignment-fix 对齐 git 实态：仓史首提交 feat: initial task-planner canonical source -->
- 当前分支：`master`；`main` 与 `master` 无共同祖先，分支管理约定见 `AGENTS.md` §6 <!-- 2026-12-04 alignment-fix 对齐 git 实态，原「main，无其他分支」过期 -->
