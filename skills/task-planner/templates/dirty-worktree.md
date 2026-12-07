<!-- template_meta: {"template_type":"dirty-worktree","name":"Dirty Worktree 归因闸门","summary":"辅助过程模板：dirty worktree 三分类归因，不确定即停，dirty 不自动推进 phase。","scenarios":["会话恢复","dirty worktree","归因不确定"],"features":["diff枚举","三分类归因","不确定即停","不推进phase"]} -->
# Dirty Worktree 归因闸门（辅助模板）

> 来源锚：`comet-classic/reference/dirty-worktree.md:19-45`。辅助过程模板，不是 plan-type variant。

## Dirty Worktree 归因闸门

- [ ] **DW-01 dirty diff 枚举**：运行 `git status --short` / `git diff --stat` / `git diff --cached --stat` / `git ls-files --others --exclude-standard`；必要时查 diff/新建文件；`??` 构建产物按 .gitignore 跳过。
- [ ] **DW-02 三分类归因**：分“属于当前/不属于当前/不确定”；属于当前纳入并验证；不属于当前暂停询问并入/拆分/保留/明确授权丢弃。
- [ ] **DW-03 不确定即停**：来源不确定时暂停，汇报文件列表与判断依据，记录归因证据，不推进阶段。
- [ ] **DW-04 dirty 不自动推进 phase**：归因、验证、同步必要文档并通过阶段 guard 前，禁止推进 phase/勾选完成态；禁止未理解来源即覆盖/回滚/格式化重写/忽略改动。

### 使用说明

1. `python3 <skill>/scripts/planctl.py init --template-json .../dirty-worktree.template.json` 建计划。
2. 用 `python3 <skill>/scripts/planctl.py set --section template_checks --id DW-01 --field checked --value true` 记录进度。
3. `python3 <skill>/scripts/planctl.py render` 后在 task_plan.md 查看勾选态。
