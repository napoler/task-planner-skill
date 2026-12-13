# 计划工作流细节 分卷 03（索引见 references/plan-workflow-details.md）

> 触发：查阅本卷工作流细节时；关键词：plan-workflow 细节

### 🔀 冲突分析与工作树隔离（默认首选）

**实现类任务一律首选 git worktree 隔离**——本仓多为运行中基础设施（skills/hooks/config 被所有会话实时使用），直接改动有半残风险。**隔离判定不以文件扩展名为准（2026-11-27 用户裁决）**：交付型 Markdown（小说/写作/长文档/多章节/手册类交付物）或预计改动 **> 2 行**或**多文件** → **REQUIRED worktree**；仅**非交付型过程文档且 ≤ 2 行** trivial 修改可豁免为 direct（须在计划/备注登记“非交付型 + ≤2 行 trivial”）。用户显式要求“直接改不用 worktree”仍按 AGENTS.md §11.5 处理，但**不因 .md 后缀自动生效**。初始化 `bash scripts/check-conflicts.sh`（五类冲突信号）→ 隔离决策写入 task_plan「🔀 隔离决策」并**默认按隔离执行，不就该安全默认向用户发起确认/询问**；仅当命中上述豁免且符合 §11.5 时才直改并登记理由。**创建前先 git 备份主仓未提交改动**（推荐 `git -C <project> stash push -u -m "pre-wt-backup:<task-id>" -- . ':(exclude)plans' ':(exclude)tmp'`，引用登记隔离决策；已干净则跳过）以稳定基线并利于合并回。隔离期间 CWD 不迁移、文件操作用 worktree 绝对路径、计划文档留主仓 plans/；**worktree 执行期不因并行冲突/Rule 23 `[conflict]` 注入而中断或询问，冲突仅记录、统一延后至合并回阶段**（`smart-merge-back.sh` V3/V5/V6 + Rule 101.2）解决。完成合并：全 VC 复验→`bash <skill>/scripts/smart-merge-back.sh <worktree-path> [--deploy]`（M 合并前预演分析门默认 enforce：退出码 9-14 与 `--analyze-only`/`--rationale-file`/`--accept-risk`/`--test-cmd` 见脚本头注释）→清理 worktree/分支→主仓 Read 复验（按需恢复备份前先重跑同落点盘点）。合约详见 `references/worktree-isolation.md`；触发：创建/使用/合并 worktree 隔离区或判定隔离豁免时；关键词：worktree 隔离 合并回 check-conflicts 豁免

