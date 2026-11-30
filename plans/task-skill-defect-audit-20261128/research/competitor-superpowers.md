# Superpowers 竞品档案

- 定位/适用面：面向编码代理的"完整软件开发方法论"，由可组合技能集 + 启动引导指令构成；覆盖从头脑风暴到分支收尾全流程。[来源1] 原文："a complete software development methodology for your coding agents, built on top of a set of composable skills and some initial instructions"。
- 规划与任务状态机制：无 JSON 状态文件；靠"技能即流程"驱动——brainstorming 产出设计文档 → writing-plans 把工作拆成 2-5 分钟任务（含精确路径/完整代码/验证步骤）→ 执行。[来源1] 原文："Breaks work into bite-sized tasks (2-5 minutes each)"。状态主要靠对话与 git 工作树，而非持久化状态机。
- 上下文工程（如何保持 prompt/skill 精简）：技能按 description 触发、按需加载（"The agent checks for relevant skills before any task"），设计文档"分块展示给人读"；引导技能 `using-superpowers` 要求任何响应前先查技能。[来源1][来源3]
- 验证/质量门：内建 test-driven-development（RED-GREEN-REFACTOR，先删掉测试前写的代码）、verification-before-completion、requesting-code-review（按严重度报告，Critical 阻断）；存在 diagnosing-superpowers 用会话逐行证据自诊断。[来源1]
- 执行与委派（子代理/编排）：subagent-driven-development（每任务新子代理+两阶段复核：规格合规→代码质量）或 executing-planes 内联执行；dispatching-parallel-agents 并行；using-git-worktrees 隔离。[来源1] 原文："launches a subagent-driven-development process"。
- 安装/分发/多平台：插件市场分发，覆盖 Claude Code、Codex、Cursor、Gemini CLI、OpenCode、Copilot CLI、Antigravity 等 16+ harness；每平台需单独安装，OpenCode 走专用 INSTALL.md。[来源1]
- 已知短板（社区反馈/issues，带 URL）：① 技能不能自动触发（issue #54，官方已 close，用户抱怨插件市场安装后技能沉默）；② 跨模型/跨版本文档不清（issue #465）；③ 技能评分仅 82/100（issue #209/#210）。[来源2][来源4][来源5]
- 对本项目启示（task-planner 家族）：Superpowers 强在"强制流程链+自动触发+子代理双阶段复核+跨 16 平台分发"，弱在状态不持久化、触发不稳定。本项目 JSON 权威源+planctl 的确定性显著优于其对话式状态；可借鉴其"技能前置检查任意响应"的引导钩子、diagnosing-superpowers 式会话自诊断、以及两阶段复核（规格+质量）充实 VC 门，并补强多平台一致性验收。
- 来源：1. https://github.com/obra/superpowers （README.md，raw: https://raw.githubusercontent.com/obra/superpowers/main/README.md，curl 抓取 2026-11-28）；2. https://github.com/obra/superpowers/issues/54 （GitHub API 抓取，标题 Skills don't auto trigger）；3. https://raw.githubusercontent.com/obra/superpowers/main/skills/using-superpowers/SKILL.md （curl 抓取）；4. https://github.com/obra/superpowers/issues/465 ；5. https://github.com/obra/superpowers/issues/209 。WebFetch 通道两次超时，已按降级链改用 WebSearch+curl 直抓，以上 URL 均为真实抓取。
