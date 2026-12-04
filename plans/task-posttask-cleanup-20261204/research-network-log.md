# F4 网络调研抓取凭证（2026-12-05）

> 用途：为 `plan-state.json` 中 RES-N1~N5 五条网络来源提供可独立复核的执行凭证（drift-check 2026-12-05 指出的证据薄弱项）。
> 执行者：主进程内置 WebFetch；时间：2026-12-05；关键词：`post-task cleanup skill` / `markdown residue after scheme switch` / `skill sync cleanup`。
> 通道过程：`skills/research-channels/scripts/research-sweep.sh --network auto` 的历史层卡在慢盘 `git log --all -S`（D 状态 >5min），已 `TaskStop` 终止；改走内置 WebFetch 真实抓取。**未使用**离线 `UNREACHABLE` 探针豁免——网络部分可达。

## 成功抓取（计入 research[] 网络配额，5 条）

| ID | URL | 抓取观察（工具返回的真实标题/原文） |
|---|---|---|
| RES-N1 | https://code.claude.com/docs/en/skills | 标题 Getting started / Add supporting files / Frontmatter reference / Skill content lifecycle；原文要点：skill=含 SKILL.md 的目录，`SKILL.md should stay concise`，详细 references/examples/scripts 放支撑文件；重调用相同内容仅注记、变更内容重新追加 |
| RES-N2 | https://github.com/anthropics/skills | 标题 `# About This Repository` / `# Skill Sets` / `# Creating a Basic Skill`；原文：每 skill 自包含于独立目录含 SKILL.md；仓库分 `./skills`、`./spec`、`./template` |
| RES-N3 | https://raw.githubusercontent.com/anthropics/skills/main/README.md | 原文：`Skills are folders of instructions, scripts, and resources`；`The frontmatter requires only two fields:` `name` / `description`；`[./spec]` / `[./template]` |
| RES-N4 | https://code.claude.com/docs/en/overview | 标题 `Customize with instructions, skills, and hooks` / `Run agents in parallel and build custom agents`；原文：skills 打包可复用工作流（/review-pr、/deploy-staging），subagents 并行由 lead 汇总 |
| RES-N5 | https://github.com/anthropics/skills/tree/main/template | 页面显示 `# template` 目录含一个文件 `SKILL.md`，作为最小 skill 模板 |

## 失败尝试（如实留痕，不计入配额）

- https://agentskills.io/home → `Connect Timeout Error (443, timeout 10000ms)`。
- https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-skills → `HTTP 404 Not Found`。
- https://docs.anthropic.com/en/docs/agents-and-tools/agent-skills/overview → 301 到 `platform.claude.com/...`；跟进后 307 到 `www.anthropic.com/app-unavailable-in-region`（地域限制），无内容，未计数。
- https://raw.githubusercontent.com/anthropics/skills/main/spec/SKILL.md → `HTTP 404 Not Found`。

## 与任务的关联判据

五条成功来源均指向同一主题：**skill = 目录 + SKILL.md 最小契约 + references/scripts 外置 + 可复用工作流封装**。本任务 R1（垃圾清理流程）、R2（方案切换残留同步清理）、R3（既有对齐机制未起效）的机制形态选择（卫星 skill 四件套 + 双门脚本 + 核心接线 + 可审查实物）与上述官方形态一致；GPU/业务域特化零写死。证据落点：`plan-state.json` research[]（RES-N1~N5）、decisions DEC-8；门判定 `check-research-footing.sh` F4 PASS(entries 5/10)。
