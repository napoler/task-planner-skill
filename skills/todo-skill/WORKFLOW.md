# todo-skill — Workflow Map

> **非权威文档：权威执行契约 = `SKILL.md`；本文件与其冲突时以 SKILL.md 为准。**
> **This file is NOT part of the skill execution. It is a reference document for understanding the skill's workflow structure.**
> 由 workflow-gen.ts 生成；内容与 SKILL.md 六步工作流对齐（人工校正后不再自动同步）。

---

## 1. Skill Overview

| Field | Value |
|-------|-------|
| **Name** | todo-skill |
| **Description** | 将用户大目标拆解为结构化步骤，通过混合模式（Agent 拆解 + 原生 Task 执行 + 持久化同步）逐项推进完成。 |
| **Model** | haiku |
| **SKILL.md** | `/<skills-root>/todo-skill/SKILL.md` |

## 2. Tool Inventory

### `tools/` (2 files)
- `cli_todo-manager.ts`
- `store.json`

## 3. Execution Architecture

| Component | Present |
|-----------|---------|
| Agent() sub-agents | ✅ Yes |
| Skill() internal calls | ❌ No |
| Sub-agent type declarations | ✅ 0 types |
| Multi-phase structure | ❌ No |
| Step checklist items | ✅ Yes (Step 1-6) |

## 4. Workflow Flow

6 步工作流（详见 SKILL.md「工作流」段：todo-skill 六步执行流程与状态翻转规则）；触发：执行 todo-skill 工作流、确认步骤顺序或状态持久化要求时；关键词：todo工作流, 六步流程, 状态翻转, 持久化。Step 1 创建计划骨架 [M] → Step 2 任务拆解（Agent）[A] → Step 3 存储计划 [M] → Step 4 创建 Todo 列表 [M] → Step 5a 逐个执行（状态翻转与持久化）[M] + Step 5b 逐个执行（执行步骤操作）[A] → Step 6 清理 [M]。

> 本文件由 workflow-gen.ts 于 2026-08-21 生成，2026-10-20 手动校正以匹配 SKILL.md 6 步工作流（S77 P2-4 修复）。

## 5. Data Flow

```
Input  →  [skill logic]  →  Output
  ↳ tools/: cli_todo-manager.ts, store.json
  ↳ Agent() dispatch → sub-agent execution → Read verify
```

## 6. Key Execution Points

- ⚠️ **Agent() dispatch**: Sub-agents have NO `Skill()` tool. Verify subagent_type is explicitly set.

## 8. Sibling Skills

- **[requesting-code-review]** — Use when completing tasks, implementing major features, or before merging to ver...
- **[large-doc-reader]** — 大文档分块读+理解 — 自动切分长文/大文档/超 context 配置文件并维持跨段上下文。触发:"分段读取"|"chunked"|"split doc"|"l...
- **[brainstorming]** — You MUST use this before any creative work - creating features, building compone...
- **[sub-agents]** — Create and configure Claude Code sub-agents with custom prompts, tools, and mode...
- **[web-search]** — 已 deprecated — 改用 bing-intl-search。触发:"web-search"|deprecated|"网络搜索弃用
- **[graphify]** — any input (code, docs, papers, images, videos) to knowledge graph. Use
- **[electron]** — 用 agent-browser via CDP 自动化 Electron 桌面 app (VS Code/Slack/Discord/Figma/Notion/...
- **[searxng-search]** — Enhanced web and package repository search using local SearXNG instance
- **[comet-any]** — 仅在用户明确调用 /comet-any，或明确要求定制 Comet 五阶段流程、创建或升级由 Comet Creator 管理的 workflow Skill ...
- **[cli-tool-builder]** — TypeScript CLI 工具设计构建维护(Bun runtime default)|管理生命周期|CLI-first 原则。触发:"cli-tool-bu...
