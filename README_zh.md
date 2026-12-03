# task-planner

> **面向 AI 代理的文件系统驱动任务规划工具。** 让计划跨上下文重置持久化，支持多子代理并行执行，并通过显式验证契约（VC）严格判定完成状态。

这是一个 Claude Code / OpenCode Skill，将易失的上下文窗口规划替换为磁盘上的 Markdown 文件。受 [Manus](https://manus.im) 的 Context Engineering 原则启发，并扩展了多任务并行、范围守护 Hook 和验证契约门控等能力，让"完成"变得可证伪。

---

## 项目定位

> **不依赖高档模型，用方法论工程保证质量：让稳定的流程、门控与数据工程，替代对更强模型的依赖。**（2026-11-15 用户定位锚定，四要点：）

- **方法论换模型档位** —— 通过规划持久化、验证契约（VC）、阶段门控与验证链等方法论方案，在**不使用高档模型**的前提下，产出更稳定、更准确的质量内容。
- **子代理优先、专业分工** —— 专业的事交给专业的执行体：主上下文只做编排、路由与结论回收，执行与调研下沉到专业化子代理。
- **任务执行稳定性** —— 防漂移（偏移检查）、防造假（完成声称门控）、防丢失（落盘留痕），让长任务可预测、可恢复、可审计。
- **长上下文数据工程（核心）** —— 长上下文场景下的数据流转、记录与压缩优化：计划/发现/进度文件化落盘、检查点断点续跑、大输出提炼压缩、上下文纠偏。

机制实现细节见 [CLAUDE.md](CLAUDE.md) 与 `skills/task-planner/`。

**定位原话锚（用户 2026-11-15 /goal，逐字）**：

> 对当前项目的定位进行明确，就是在利用各种方法论的方案来确保就是在可以不使用高档模型的前提下，产出更加稳定以及准确的准确的质量内容。多使用子代理，让专业的事情交给更加专业的人去做，以及优化优化以及优化任务执行的稳定性，核心就是在长上下文的情况下，数据的流转以及记录压缩等等的优化。

---

## 为什么需要它？

LLM 会遗忘。经过约 50 次工具调用后，原始目标会漂移，指令互相竞争，代理开始"解决"已经不存在的问题。本 Skill 让计划成为磁盘上的第一类实体——因此：

- **计划可跨 `/clear` 保存** —— 每个阶段、决策、错误和验证步骤都保存在 `plans/task-XXX/` 中
- **阶段有门控，非叙述** —— 每个阶段仅在验证契约（VC）通过时才会从 `pending` → `in_progress` → `complete`
- **范围由 Hook 强制** —— PreToolUse Hook 阻止写入计划目录外的文件；非交互 Shell 无法逃逸
- **子代理是真执行，非叙述** —— 子代理报告"完成"后，Skill 通过 Read 验证文件确实变更后才接受
- **多任务并行** —— 启动 N 个子代理，每个拥有自己的计划子目录，通过共享 `plans/INDEX.md` 协调

## 从"Plan with Files"升级

本 Skill 是 ["Plan with Files"](https://github.com/plan-with-files) 模式的直接演进版本。它保留了核心洞察——**磁盘上的 Markdown 文件是代理的工作记忆**——同时新增三项核心改进：多任务并行支持、范围守护强制、以及硬验证门控。

| | Plan with Files | task-planner（本 Skill） |
|---|---|---|
| 计划持久化 | ✅ Markdown 文件 | ✅ + VC 表 + 范围表 |
| 阶段追踪 | 基础 | `pending → in_progress → complete` 带门控 |
| 多任务并行 | ❌ 仅单任务 | ✅ N 个子代理，`plans/INDEX.md` 协调者 |
| 范围守护 | 手动 | PreToolUse Hook 阻止计划外写入 |
| 子代理验证 | 信任"完成" | Read 实际文件后才接受 |
| 跨会话恢复 | 手动恢复 | `session-catchup.ts`（bun/node）自动检测 |
| 配置阈值 | 硬编码 | `config.json`（max_vc、retry_count 等） |

---

## 功能特性

| 特性 | 说明 |
|------|------|
| **分阶段规划** | `task_plan.md` 追踪各阶段状态（pending/in_progress/complete） |
| **验证契约（VC）** | 客观、可证伪的成功标准；所有 VC 通过才算"完成" |
| **范围守护 Hook** | PreToolUse 阻止计划外写入；非交互 Shell 无法绕过 |
| **持久化工作记忆** | `findings.md`、`progress.md`、`notepad-learnings.md` 可跨上下文重置恢复 |
| **多任务并行** | 启动 N 个子代理，各拥有 `plans/task-XXX-*`；协调者通过 `plans/INDEX.md` 跟踪 |
| **子代理验证** | 子代理返回"完成"后，必须 Read 验证文件实际变更（completion-gate 规则） |
| **配置驱动阈值** | `config.json` 集中管理 `max_vc`、`retry_count`、`escalation_threshold` 等参数 |
| **中断恢复** | `session-catchup.ts`（bun/node）检测上一轮中断点，避免重复劳动 |
| **项目模板覆盖** | 在项目中放置 `.claude/plan-templates/` 可覆盖内置模板 |
| **跨平台** | 脚本支持 Linux/macOS/WSL；PowerShell 镜像用于原生 Windows |

---

## 快速开始

### 1. 安装（一条命令）

```bash
git clone https://github.com/napoler/task-planner-skill.git
cd task-planner-skill
bash skills/task-planner/install.sh
```

安装脚本自动检测已装的 AI 工具（claude-code / zcode / opencode 等多工具软壳模型），为每个检测到的工具安装对应位置的软壳并迁移外部引用；可用 `--tools <列表>` 指定目标工具、`--canonical <路径>` 指定规范源、`--no-verify` / `--no-backup` / `--dry-run` 控制行为。

### 2. 验证安装

```bash
TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh
# 预期输出：[verify] summary: N pass / 0 fail
```

### 3. 重启 Claude Code 并调用

让 Claude 规划一个多步骤任务，或直接使用 Skill 工具：

```
/skill task-planner
```

Claude 将：
1. 运行 `session-catchup.ts`（bun/node；检测残留计划）
2. 创建 `plans/task-001/` 并运行 `init-session.sh`
3. 展示计划并等待你确认"yes"
4. 逐阶段执行，在计划文件中标记进度
5. 最后逐条复验 VC，输出 COMPLETE / PARTIAL / BLOCKED

### 4. 让 AI 自动安装

让 LLM 阅读 `INSTALL_zh.md`，其中包含一段可直接执行的安装代码块——详见 **LLM 自动安装**章节。

---

## 项目结构

```
task-planner-skill/
├── README_zh.md                   ← 你在这里（中文主文档）
├── INSTALL_zh.md                  ← 中文安装说明（LLM 自动安装 + 手动安装）
├── CHANGELOG.md                   ← 版本历史
├── CONTRIBUTING.md                ← 开发流程与 PR 规范
├── CONTRIBUTING_zh.md             ← 中文贡献指南
├── LICENSE                        ← GPL-3.0 <!-- 2026-12-04 alignment-fix 对齐实体：LICENSE 文件为 GNU GPL v3 -->
├── CLAUDE.md                      ← Claude Code 仓库指南
│
├── examples/
│   └── full-workflow.md           ← 端到端演示
│
└── skills/task-planner/           ← Skill 包本体（镜像到 ~/.zcode/skills/）
    ├── SKILL.md                   ← 入口：frontmatter + 工作流
    ├── config.json                ← 所有阈值配置
    ├── reference.md               ← Manus 原则 + 决策矩阵
    ├── examples.md                ← 实战示例
    ├── INSTALL.md                 ← 安装说明（LLM 自动安装 + 手动安装）
    ├── install.sh                 ← 一键安装（同目录 uninstall.sh 安全卸载）
    ├── companion/agents/          ← 10 个伴生 agent（plan-writer / article-batch-publisher / article-field-fixer / complex-planner / image-generation-executor / video-generation-executor / drift-checker / decision-arbiter / history-miner / analysis-brainstormer） <!-- 2026-10-08 task-v149 对齐实态 --> <!-- 2026-10-19 task-v191 对齐实态（+decision-arbiter，共 8 个） --> <!-- 2026-12-04 alignment-fix 对齐实态：+history-miner、+analysis-brainstormer，共 10 个 -->
    ├── scripts/
    │   ├── init-session.sh        ← 初始化计划文件
    │   ├── check-scope.sh         ← PreToolUse Hook：范围守护
    │   ├── check-plan-dispatch.sh ← attest 门控：S-unit 数值校验（时长 NNmin≤step_max_minutes/输入≤step_max_files）
    │   ├── check-dispatch.sh      ← 派发门控：九字段契约 + 三项细粒度检查（长度/打包/brief 引用，挂 dispatch_contract_enforce 档位）
    │   ├── attest-plan.sh         ← 计划锁定（模板门控 + 派发门控 + FMEA 门控三档）
    │   ├── sync-todos.sh          ← 阶段状态 ↔ TodoWrite 同步
    │   ├── check-complete.sh      ← Stop Hook：汇总阶段完成情况
    │   ├── check-complete.ps1     ← Windows 镜像
    │   ├── init-session.ps1       ← Windows 镜像
    │   ├── session-catchup.ts     ← 跨会话恢复（bun/node）
    │   └── sync-ide-folders.ts    ← IDE 工作区同步
    ├── templates/
    │   ├── task_plan.md           ← 阶段 + VC 模板
    │   ├── knowledge-brief.md     ← 必要知识储备（6 个计划文件之一）
    │   ├── variant/               ← 31 类 template_type 变体（*-*-type.md，含 video/image/motion/storyboard/audio 等媒体家族 8 类） <!-- 2026-12-04 alignment-fix 对齐实态：29→31，媒体家族 12→8（audio-voice/image/motion-camera/multiview-ref/storyboard/video-fix/video-prompt/video） -->
    │   ├── verification.md        ← VC + 阶段门控模板
    │   ├── findings.md            ← 发现与决策记录
    │   ├── progress.md            ← 会话进度日志
    │   └── notepad-learnings.md
    └── references/
        ├── critical-rules.md      ← Rules 1-126 核心执行约束 <!-- 2026-10-09 task-v152 对齐实态 --> <!-- 2026-10-09 task-v153 对齐实态 --> <!-- 2026-10-10 task-v158 演进 1-69→1-71（Rule 71 落地） --> <!-- 2026-10-10 task-v163 级联 1-72→1-75（Rule 75 网络调研主动激活落地） --> <!-- 2026-10-14 对齐 1-75→1-83（Rule 81/82/83 落地，核心 14 条） --> <!-- 2026-10-19 task-v191 对齐 1-91→1-92（Rule 92 落地，核心 14 条，task-v190 后实态） --> <!-- 2026-10-21 task-v195 演进 1-92→1-93（Rule 93 规范再召回落地，核心 14 条不变） --> <!-- 2026-10-23 task-focus-plan-split-20261023: Rules 1-93→1-94 --> <!-- 2026-10-23 task-nopause-execfirst-20261023: Rules 1-94→1-95（Rule 95 非必要暂停禁令落地，核心 14 条不变） --> <!-- 2026-10-24 并集解: Rules 1-95→1-96（Rule 96 子代理激活默认落地，task-subagent-boost-20261023） --> <!-- 2026-11-02 task-lazy-escalation-20261102: Rules 1-96→1-97（Rule 97 惰性上抛禁令与不可用判词证据门落地，纪律域，核心 14 条不变） --> <!-- 历史：skill-fix 2026-11-25 曾对齐至 Rules 1-113；后续已演进至 1-126 -->
        ├── completion-gate.md     ← 子代理验证协议
        ├── goal-gate.md           ← COMPLETE / PARTIAL / BLOCKED 判定标准
        └── [billing.md → skills/plan-cost-guard/references/billing.md] ← 计费模式说明（已迁出至卫星 skill plan-cost-guard）
```

---

## 规划循环（快速心智模型）

```
用户任务
   │
   ▼
session-catchup.ts     ← 如有残留计划则恢复（bun/node）
   │
   ▼
init-session.sh        ← 创建 plans/task-XXX/ 及 6 个计划文件
   │
   ▼
填写 task_plan.md      ← 写入目标 + 阶段 + VC + 范围
   │
   ▼
展示计划，等待"yes"    ← 用户确认
   │
   ▼
逐阶段执行：
   ├─ 状态：pending → in_progress
   ├─ 执行
   ├─ 状态：in_progress → complete
   └─ sync-todos.sh --index（多任务时）
   │
   ▼
全部阶段完成后：
   ├─ 逐条复验 VC
   └─ 输出：COMPLETE / PARTIAL / BLOCKED
```

---

## 验证契约（VC）—— 为什么重要？

任务不是代理说"完成"就完成了。只有**客观检查**通过才算完成。VC 强制每个计划提前声明完成标准：

```markdown
| # | 判定标准 | 验证方式 | 证据路径 |
|---|----------|----------|----------|
| VC-1 | README ≥3000 字符 | wc -c README.md | README.md |
| VC-2 | install.sh 退出码 0 | bash skills/task-planner/install.sh --dry-run | stdout |
| VC-3 | lib/verify.sh 退出码 0 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh | 退出码 |
| ... | | | |
```

`max_vc`（默认 5，在 `config.json` 中）是最小 VC 数量。`min_verification_per_phase`（默认 2）确保每个阶段至少有 2 项子检查。

---

## 多任务并行

适用于包含多个独立子功能的项目（如"REST API 含鉴权 + CRUD + 测试"）：

```
plans/
├── INDEX.md                    ← 协调者跟踪所有任务
├── task-001-auth/
│   ├── task_plan.md           ← auth 子代理负责
│   ├── findings.md
│   └── ...
├── task-002-crud/
│   ├── task_plan.md           ← CRUD 子代理负责
│   └── ...
└── task-003-tests/
    └── ...
```

通过 Skill 工具为每个目录启动一个子代理；各子代理独立执行阶段；协调者读取 `INDEX.md` 跟踪整体进度。详见 `examples/full-workflow.md` 中的编排模式。

---

## 版本控制与恢复（Git）

本 Skill 把「改完必须提交」做成机制，而不是靠记忆：

- **任务开始**：`git-baseline.sh snapshot <plan-dir>` 建基线（影子 ref，含 sidecar 证据）。
- **每个 Phase / S-unit 收尾**：`plan-commit.sh <plan-dir> --label <phase-N>` —— 先 `render` 再产生**真实 git 提交**（`wip(<task-id>): <label>`）并打 tag `task/<task-id>/<NNN>-<label>`；`git log` 里直接可见。
- **Phase 翻转门**：scope 内仍有未提交改动时 `planctl.py phase-done` 会拒绝翻转（env `TASK_PLANNER_GIT_COMMIT_GATE` 可设 `enforce|warn|off`（默认 enforce））。
- **会话收尾兜底**：ZCode 无 Stop 事件，改由下一次 SessionStart 处理——先无条件把当前脏树快照到 `wip/carryover/<日期>-<会话>` 临时分支（活会话在途也不跳过），owner 已过期的计划再在主分支补真实提交。
- **回滚**：

```bash
# 看本任务提交与快照
bash skills/task-planner/scripts/git-baseline.sh recover plans/<task-id> --list

# 回到某个提交（只还原该提交涉及的文件，并自动先打 pre-restore 检查点）
bash skills/task-planner/scripts/git-baseline.sh recover plans/<task-id> --restore <sha|tag>
```

- 常规 Git 操作同样可用：`git log --oneline`、`git show`、`git restore --source=<sha> -- <file>`。
- 影子基线/检查点（`refs/task-baseline/*`、`refs/task-checkpoint/*`）仍然保留，用于差异审计；它们不出现在 `git log`，日常回滚优先用真实提交与 tag。
- 临时产物只写 `tmp/`（gitignore）；提交入口自动跳过 `*.tmp*/*~/*.swp` 等临时后缀与 `tmp/` 路径，并在 count>0 时打印 `SKIP-TEMP`。
- 「固化到文件」= 持久受管载体（源码/规则/模板/计划文档）；写入 `tmp/`/`$TMPDIR`/`trash/` 视为未完成（`check-temp-hygiene` 门）。

### 临时分支保管（不方便进主分支时）

原则：**记录不能丢**。若改动不宜/不能立刻进当前分支（并发会话在途、主线正在验证等），必须落到临时分支，而不是只留在工作树：

```bash
# 把当前整树（含未跟踪、含其他会话在途）快照成一个 wip 分支：零侵入，不改 HEAD/index/工作树
bash skills/task-planner/scripts/git-baseline.sh branch-snapshot --all \
  --branch wip/carryover/$(date +%Y%m%d)-manual --label "为什么要留档"

# 查看与取回
git log --oneline wip/carryover/<name>
git diff --stat HEAD..wip/carryover/<name>
git checkout wip/carryover/<name> -- <path>

# 该分支只是记录，不自动合并。来源会话正常收口后可删：
git branch -D wip/carryover/<name>
```

`recover --list` 会列出所有 `wip/carryover/*` 分支；SessionStart 每次发现有脏改动就自动做一次这样的快照。

---

## 英文文档

Skill 包内英文文档：`skills/task-planner/INSTALL.md`（英文安装说明）与 `skills/task-planner/README.md`（英文说明）。英文贡献流程见 `CONTRIBUTING.md`；安装与说明以 `INSTALL_zh.md` / 本文件为主（内含英文术语）。

---

## 文档索引

| 文档 | 阅读时机 |
|------|----------|
| `INSTALL_zh.md` | 安装 Skill —— LLM 自动安装块 + 手动安装（Linux/macOS/WSL/Windows） |
| `examples/full-workflow.md` | 端到端演示：从用户请求到 COMPLETE |
| `skills/task-planner/examples.md` | Skill 包内实战示例 |
| `skills/task-planner/reference.md` | Manus Context Engineering 原则 + 决策矩阵 |
| `skills/task-planner/references/critical-rules.md` | Rules 1-126 —— 自定义前必读 <!-- 2026-10-09 task-v152 对齐实态 --> <!-- 2026-10-09 task-v153 对齐实态 --> <!-- 2026-10-10 task-v158 演进 1-69→1-71（Rule 71 落地） --> <!-- 2026-10-10 task-v163 级联 1-72→1-75（Rule 75 网络调研主动激活落地） --> <!-- 2026-10-14 对齐 1-75→1-83（Rule 81/82/83 落地，核心 14 条） --> <!-- 2026-10-19 task-v191 对齐 1-91→1-92（Rule 92 落地，核心 14 条，task-v190 后实态） --> <!-- 2026-10-21 task-v195 演进 1-92→1-93（Rule 93 规范再召回落地，核心 14 条不变） --> <!-- 2026-10-23 task-focus-plan-split-20261023: Rules 1-93→1-94 --> <!-- 2026-10-23 task-nopause-execfirst-20261023: Rules 1-94→1-95（Rule 95 非必要暂停禁令落地，核心 14 条不变） --> <!-- 2026-10-24 并集解: Rules 1-95→1-96（Rule 96 子代理激活默认落地，task-subagent-boost-20261023） --> <!-- 2026-11-02 task-lazy-escalation-20261102: Rules 1-96→1-97（Rule 97 惰性上抛禁令与不可用判词证据门落地，纪律域，核心 14 条不变） --> <!-- 历史：skill-fix 2026-11-25 曾对齐至 Rules 1-113；后续已演进至 1-126 --> |
| `skills/task-planner/references/goal-gate.md` | VC 门控工作原理、COMPLETE/PARTIAL/BLOCKED 规则 |
| `skills/task-planner/references/completion-gate.md` | 子代理验证协议 |
| `CONTRIBUTING.md` / `CONTRIBUTING_zh.md` | 开发流程、脚本规范、PR 检查清单 |

---

## 配置

所有运行时阈值集中在 `skills/task-planner/config.json` 中。修改后重新安装：

```json
{
  "max_vc": 5,                          // 每个计划最少 VC 数量
  "min_verification_per_phase": 2,      // 每个阶段最少子检查数
  "retry_count": 3,                     // 最大重试次数后升级给用户
  "max_tool_calls_before_refresh": 5,   // 每 N 次工具调用后重读 task_plan.md
  "max_view_browser_before_save": 2,    // 每 2 次浏览操作后写 findings.md
  "escalation_threshold": 3,            // 连续失败次数 → AskUserQuestion
  "plan_dir_pattern": "plans/{task-id}/",
  "template_priority": ["project-level", "user-level", "built-in"], // 描述性配置：实际顺序以 init-session.sh/check-template-type.sh 脚本为准
  "fmea_enforce": "warn"                    // FMEA 门控档位（task-v075 起已兑现：attest FMEA 门控段 + check-complete 终验双点消费，warn/enforce/off 三档分化；逃生 --skip-fmea-check 须披露）
}
```

`$schema` 强制 `additionalProperties: false` —— 拼写错误会立刻报错。task-v075 起运行时消费的键：`fmea_enforce`（已兑现——attest FMEA 门控段 + check-complete 终验双点，warn/enforce/off 三档分化）与 `dispatch_contract_enforce`（三项细粒度检查：prompt 长度 / 多 S-unit 打包 / brief 引用提示；本仓默认值实测为 enforce，即部署后为硬阻断）；`step_max_*` / `prompt_max_chars` 四键由 check-plan-dispatch / check-dispatch 首次消费（见 CHANGELOG）。`template_priority` 为描述性配置（声明三层优先级 project-level > user-level > built-in，ZCode-first：`.zcode/plan-templates` 优先，`.claude/plan-templates` 仅 compat fallback），实际发现/路由顺序以 `init-session.sh`/`check-template-type.sh` 脚本为准，不由该配置驱动。

---

## 许可

MIT —— 见 [`LICENSE`](LICENSE)。

---

## 贡献

欢迎 PR。详见 [`CONTRIBUTING_zh.md`](CONTRIBUTING_zh.md)（中文版）或 [`CONTRIBUTING.md`](CONTRIBUTING.md)（英文版）。Skill 逻辑位于 `skills/task-planner/`；安装/验证/卸载脚本位于 `skills/task-planner/` 内（`install.sh` / `lib/verify.sh` / `uninstall.sh`）。修改前请先阅读相关参考文档。
