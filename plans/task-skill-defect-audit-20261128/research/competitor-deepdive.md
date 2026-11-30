# 三竞品仓库深读

> 抓取方法：zread MCP（get_repo_structure / read_file / search_doc）为主。WebFetch GitHub issues 页 443 超时、zread.ai BMAD issues 页 504；issues 编号来自 zread search_doc 返回的 zread.ai「Issues and Feedbacks / Latest Updates」摘要中的 github.com/.../issues/NNNN 链接，未读原始 issue 正文。未抓到的内容逐条标注，未作补全。抓取日期 2026-11-28。

## obra/superpowers
- 目录结构要点（≤6 行）：
  - `skills/<name>/`：15 个技能，多数仅 `SKILL.md`；复杂的带 `scripts/`、`references/`、`prompts/`、`templates/`（brainstorming、subagent-driven-development、systematic-debugging、writing-skills 等）。
  - `hooks/`（hooks.json、session-start）、`tests/`（按 harness 分目录 + skill-size / skill-layout 门）、`docs/plans/`、`scripts/`（bump-version.sh、sync-to-codex-plugin.sh）。
  - 无 plans 状态目录：计划文档在 `docs/superpowers/plans/YYYY-MM-DD-<feature>.md`；运行态在 `<repo>/.superpowers/sdd/<plan>/`（git-ignored，含 progress.md ledger、brief、review package）。
- 规划/状态机制（文件格式+工具链）：纯 Markdown + git ledger，无 JSON 状态库。writing-plans 规定计划头（Goal/Architecture/Tech Stack/Spec/Global Constraints/Review Focus）与 Task N 的 Files/Interfaces/五个 TDD checkbox；spec 是 binding authority，plan 只是其论证。状态在 `progress.md`：首行 `# SDD ledger — plan: <path>`，每任务记 `Task N: complete (commits base..head, review clean)`，冲突记 `Ruling: ... — why — cost if wrong`；配套脚本 sdd-workspace / task-brief / task-start / task-done / review-package。取舍：抗 compaction、零 schema、可人工编辑，但无机器校验与并发隔离；已知噪声见 #2342、#2683。
- 上下文工程做法：`using-superpowers/SKILL.md` 用 `<EXTREMELY-IMPORTANT>` 的「1% 可能适用就必须调用」规则 + 12 行 Red Flags 表 + process skills 优先；SessionStart hook 注入 bootstrap，按 harness 读 `references/<harness>-tools.md`。SKILL.md 硬上限 20,000 字节（`tests/skill-size/test-skill-size.sh`，因 Claude Code compaction 截断 #2481），偶用内容放 references/ 按步 Read。派发只给 brief 文件路径 + 接口 + 全局约束，禁止粘贴历史（真实会话出现 42k chars、99% 为历史）；review 以 diff 文件交付。
- 验证/质量门：每步有 `Expected:`，须对比真实输出；`task-done` 仅在测试通过时写 ledger；completion contract 要求本任务内亲见测试与输出。SDD 每任务 reviewer 双判定（spec ✅ + quality），fix loop 有轮次上限与 breaker；最终 whole-branch review 明确要求最 capable 模型。reviewer 的 severity 由 controller 按用户影响重新定级，Minor 只 ledger 不修。仓库级 tests/ 为 harness/plugin 测试 + skill-size/skill-layout 静态门。
- 执行/委派机制：咬合链 brainstorming → using-git-worktrees → writing-plans →（subagent-driven-development | executing-plans）→ test-driven-development → requesting-code-review → finishing-a-development-branch，每步 SKILL.md 里写明「REQUIRED SUB-SKILL」。SDD 每任务 fresh implementer（不继承会话上下文）+ task reviewer，禁止 implementer 自派 reviewer；两种执行器共享同一 workspace/ledger，可中途换执行器。模型分档明确（机械任务最便宜、设计/终审最贵，显式指定 model）。停止条件仅四类：不可逆/破坏性、安全敏感、worktree 外副作用、计划完全不可行；其余冲突一律 rulings-not-stalls。
- issues 高频痛点（≥3 条，带 issue 标题或编号，禁止编造编号——抓不到就写「issues 抓取失败」）：
  - #2386 — test-driven-development is not invoked for a plain "add a function" request（Skill 调用 0 次）。
  - #2685 —（标题未抓到）26 human turns 只触发 brainstorming 与一次 systematic-debugging；opencode 对照跑完整链，状态 Open。
  - #2676 — no process skill invoked in a two-turn ...（标题截断，未抓到完整标题）；#2686 — Hermes bootstrap fallback 失效（"namespaced lookup not found" 后读 skill 文件的兜底）。
  - #2342 — ledgers recording noise；#2683 — review packages drowning reviewers。zread 归纳为「trigger problem is architectural, not incidental」。
- 可借鉴点（对照本项目 task-planner：JSON 权威源+planctl+attest 门链+selftest+多平台部署）：① skill-size 20KB 机器门直接对应本项目 SKILL.md 精简度治理，且有明确因果（compaction 截断）；② 触发契约显式化（1% 规则 + Red Flags 反合理化表）比纯条款更适合防「技能存在但不触发」；③ Ruling 三元组（决定/理由/错了代价）与「双执行器共享 ledger 可断点换手」可补强本项目决策台账与恢复机制；④ 反面：ledger/review-package 噪声说明「记录越多越好」不成立，本项目 plan-state.json 的 schema 化恰好可裁掉噪声，但需保留其抗 compaction 的恢复能力。未抓到：Superpowers 无 attest 门链、无规则级 selftest 套件、无 install.sh 式多平台对账（其更新靠各 harness marketplace）。

## bmadcode/BMAD-METHOD
- 目录结构要点（≤6 行）：
  - `src/core-skills/`（bmad-help、brainstorming、advanced-elicitation、party-mode、shard-doc、review-adversarial-general 等）+ `src/bmm-skills/` 按 `1-analysis/`、`2-plan-workflows/`、`3-solutioning/`、`4-implementation/` 分阶段；每 skill 常含 `SKILL.md + steps/ + checklist.md/template.md + customize.toml`。
  - `tools/installer/`（bmad-cli.js、core/、modules/、ide/、yaml-format.js）+ validate-skills.js / validate-file-refs.js / build-docs.mjs；`test/`、`evals/`、`website/`、多语言 `docs/`。
  - 声明式源 `bmad-modules.yaml` + module.yaml / module-help.csv；安装入口 `npx bmad-method install`；产物落项目 `_bmad-output/`（prd.md、architecture.md、epics/stories、sprint-status.yaml、project-context.md），配置 `_bmad/config.toml` 系列。
- 规划/状态机制（文件格式+工具链）：文档流 Phase 1 Analysis（brainstorming-report.md / product-brief.md / prfaq-*.md）→ Phase 2 Planning（prd.md + addendum.md + decision-log.md、ux-spec.md）→ Phase 3 Solutioning（architecture.md 含 ADR、epics/stories、implementation-readiness 决策）→ Phase 4 Implementation（sprint-status.yaml、story-[slug].md、code review、retrospective）；Quick Flow 旁路 `bmad-quick-dev` 产出 spec-*.md。状态载体是 Markdown + YAML 清单，非 JSON DB；每份文档即下一阶段上下文。配置覆盖链 `_bmad/config.toml` → `config.user.toml` → `_bmad/custom/config.toml` 等（zread architecture 摘要）。工具链为 installer 从 module.yaml / module-help.csv 生成 skill 与 help catalog，支持 `--yes --modules --tools --set` 非交互安装。
- 上下文工程做法：自我定位即 context engineering——文档逐级喂给下游 agent；`project-context.md` 充当项目宪法（手写或由架构/代码库生成），`bmad-shard-doc` 拆大文档，`bmad-help` 扫描已有产物决定下一步并在装新模块后重生 catalog。`bmad-create-story/checklist.md` 是 fresh-context 质量评审 prompt：重读 epics/architecture/上一 story/git history，专防重复造轮子、错库、错路径、破坏回归、模糊实现、谎报完成，同时要求 token 效率与可扫读结构。Party Mode 允许多 persona 同会话协作；agent 以 skill ID（bmad-pm、bmad-architect、bmad-agent-dev 等）+ 菜单码（CP/CA/DS）调用。
- 验证/质量门：Phase 3 硬门 `bmad-check-implementation-readiness` → PASS/CONCERNS/FAIL；PRD Validate intent 产出 validation-report.html/.md；Phase 4 每 story 走 checklist + bmad-code-review。仓库级有 validate-skills.js、validate-file-refs.js、validate-doc-links.js、workflow-path-regex 与 installer channels 测试。未抓到：验收清单的可执行通过阈值（抓到的是 checklist prompt 文本，非机器门实现）。
- 执行/委派机制：角色即 installer 生成的 agent skill——Analyst(Mary)、PM(John)、Architect(Winston)、Developer(Amelia)、UX(Sally)、Tech Writer(Paige)，菜单触发码映射到工作流；QA 测试生成是 Developer 下的 `bmad-qa-generate-e2e-tests`，完整 TEA 属独立模块。每个 workflow = SKILL.md + 编号 step 文件 + checklist/template，执行粒度为「one story at a time」；checklist 明示可用 subagent/并行处理，但未抓到专用 orchestrator 实现。
- issues 高频痛点（≥3 条，带 issue 标题或编号，禁止编造编号——抓不到就写「issues 抓取失败」）：
  - #1962 — Non-interactive install (--yes) prompts for directory and creates literal {output_folder}（2026-03 报告，称 v6.4.0 修复但 v6.7.1 复现）。
  - #2394 — `--yes` 传部分 CLI 选项（如只传 --user-name）仍生成字面量目录。
  - #2367 — Stale custom module cache：quick-update 不写 `.bmad-channel.json`，静默从过期缓存部署，Open。
  - #2330 — Inconsistent file naming；#2327 — File classification numbers（自动生成文件命名/排序不可预测）。
  - #2199 — Deferred work items: write-only, never read back（review 延期项无下游消费）；#2374 — bmad-help not found confusion；#2208 / #2167 标题未抓到完整。
- 可借鉴点（对照本项目 task-planner：JSON 权威源+planctl+attest 门链+selftest+多平台部署）：① 阶段编号目录 + module.yaml + module-help.csv 驱动安装与帮助目录，新增模块不改 installer——对照本项目模板三点登记，可用声明式登记减少手工同步漂移；② 文档级契约更强调「下游 agent 只读一个 story 文件即可实现」，story checklist 作为 fresh-context 独立验货，可借鉴其跨文档缺口扫描思路补强本项目渲染视图；③ 反面教训最鲜明：installer 缓存与配置覆盖链是 issue 重灾区（#1962/#2367/#2394），印证本项目多平台部署必须坚持逐位 diff 判向、失效缓存、verify.sh 对账，否则「装上了但不是这版」；④ `bmad-help` 依据已有产物动态给出下一步，优于静态 PLAN 导航，可作为本项目进度账本的交互入口参考。

## eyaltoledano/claude-task-master
- 目录结构要点（≤6 行）：
  - `apps/cli`（command-registry.ts + commands/ + tests）、`apps/mcp`（src/tools/ + shared/）、`apps/docs`、`apps/extension`；根 `mcp-server/server.js`、`src/`（ai-providers、schemas、progress、telemetry）、`packages/tm-core|tm-bridge|tm-profiles|claude-code-plugin`。
  - 项目侧 `.taskmaster/`：tasks/tasks.json（权威）、tasks/task-N.md（派生）、docs/prd.md、reports/task-complexity-report.json、config.json、state.json；`.env` 存密钥；`CLAUDE.md` 与 `.claude/commands/` 注入 agent。
  - `tests/`（unit/integration/e2e/manual）、`docs/`（task-structure、cross-tag-task-movement、configuration、mcp-provider）、`scripts/`（init.js、create-worktree.sh）。
- 规划/状态机制（文件格式+工具链）：JSON 权威源 `.taskmaster/tasks/tasks.json`，形状为 tag → tasks[]；任务字段 id/title/description/status(pending|in-progress|done|review|deferred|cancelled)/dependencies/priority/details/testStrategy/subtasks，子任务有自己的 id 与依赖。tag 隔离：`master` 与 `feature-branch` 各自独立编号；legacy `{"tasks":[...]}` 首次使用自动迁移为 `master` 并建 state.json（currentTag/lastSwitched/migrationNoticeShown）；`--from-branch` 手动建 tag，不自动切分支。CLI 与 MCP 共用后端：`parse-prd → analyze-complexity（1-10 分 + 推荐子任务数）→ expand → next → set-status`；MCP 工具按 `TASK_MASTER_TOOLS=core(7)/standard(15)/all(36)` 分层。禁止手改 tasks.json/config.json，md 由 `generate` 重建，一致性靠 validate-dependencies / fix-dependencies。
- 上下文工程做法：`.taskmaster/docs/prd.md` 是唯一需求源，`details` 存实现指令、`testStrategy` 存验证方案；`show <id>` / `next` 按需拉取单任务上下文，`update-subtask` 把计划与复盘写回任务库形成跨会话记忆。复杂度报告固化「每任务定制扩展 prompt + 可直接执行命令」，把 AI 分析变成可复用上下文。MCP tool tier 按 token 预算裁剪（core ~5k / standard ~10k / all ~21k tokens），与本项目渐进式披露同构，但作用在工具面而非文档面。
- 验证/质量门：数据校验含唯一 ID、合法 status、依赖引用存在、子任务 ID 唯一；可选环检测、优先级与类型校验。`testStrategy` 是每任务验证契约，`validate-dependencies` 是显式门；tests/ 分 unit/integration/e2e（vitest/jest）；MCP provider 用 Zod schema 校验 + JSON 提取回退。反面证据：#1646 报 .docx 二进制直传 API、鉴权失败仍输出 "11 tasks generated successfully"，#1644 报复杂度报告覆盖已得分——「结构化输出成功」不等于语义成功。
- 执行/委派机制：单任务循环 `next`（依赖满足 + 优先级/依赖数/id 排序）→ `show` → `update-subtask` 记计划 → 实现 → 记复盘 → `set-status done`，建议频繁 `/clear` 聚焦。`loop.sh` 与 MCP `autopilot` 类工具存在但具体行为未抓到；多会话并行靠手动 git worktree + tag 隔离，未抓到集中编排器实现。CLI/MCP 同一 provider registry + AI services 后端；CLI 可用 Claude Code CLI provider / codex-cli OAuth 做到零 API key，MCP 可用 sampling 免 key。
- issues 高频痛点（≥3 条，带 issue 标题或编号，禁止编造编号——抓不到就写「issues 抓取失败」）：
  - #1497 — parse-prd Timeout on Large PRDs（约 301 秒超时、HTTP 499，跨模型复现）。
  - #1644 — analyze-complexity 报告覆盖：区间运行丢弃先前分数（尽管声称合并）。
  - #1646 — .docx 解析 bug：原始二进制送 API、鉴权错误仍报 "11 tasks generated successfully"。
  - #1642 — 提议 auto-slim completed tasks，缓解 tasks.json 膨胀；#1647 — cross-tag task moving collisions（目标 ID 冲突）。
  - #1588 — Help command shows outdated tag/list syntax（v0.43.0 修复）；「0 tools enabled」（key 缺失/失效）与 60s 默认超时是配置文档列出的高频故障。
  - WebFetch GitHub issues 页未直接抓到；以上编号均来自 zread.ai「Latest Updates」摘要中的 github issue 链接。
- 可借鉴点（对照本项目 task-planner：JSON 权威源+planctl+attest 门链+selftest+多平台部署）：① 同为 JSON 权威源路线，其 tag 命名空间 + 自动迁移 + state.json 为「多分支任务库隔离」提供范式，本项目 plan-state.json 单计划态可借鉴以支持并行 worktree；② 复杂度评分 → 子任务数 → 定制扩展 prompt 的数据驱动分解，比纯规则拆分更可度量，可转化为任务粒度机器门；③ MCP tool tier 按 token 裁剪是渐进式披露在工具面的实现，可与本项目 SKILL.md 分级披露互补；④ 最值得内化的反面教训是 #1646/#1497：AI 调用失败或超时仍被报告为成功，故 attest/VC 必须绑定退出码 + 输出证据 + 语义校验三件套，禁止仅凭工具返回文案判完成。未抓到：其依赖闭环验证的具体实现（仅见文档描述）。
