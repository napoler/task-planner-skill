# S2 检查点 — Rule 132 条款面落地

- 任务: task-solution-card-gate-20261206 / S2（general-coder）
- 时间: 2026-12-06 06:47 +0800
- 写区: worktree `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-solution-card-gate-20261206`（分支 `wt/task-solution-card-gate-20261206`）

## 做了什么（按序 7 步）

1. `skills/task-planner/references/critical-rules-part05.md`：末尾追加 `#### Rule 132 最小改动面方案优选门（方案对比卡，task-solution-card-gate-20261206）`，OE-1 `.example` 的 132.1–132.7 逐字作为 `- ` 前缀 bullet 追加（+10 行，纯追加）。
2. `skills/task-planner/references/critical-rules.md`：part05 索引块 Rule 131 行后追加 Rule 132 索引行（+1 行）。
3. `plans/.rule-reservations.jsonl`：Rule 132 记录落为 `status=landed`（+1 行）。
4. `skills/task-planner/SKILL.md`：「方法论引导」bullet 列表末尾追加第一性原理落地闸指针，条款路径按指令写为 `critical-rules-part05.md`（+1 行）；SPEC-INLINE 区段未碰。
5. `skills/task-planner/references/methodology.md`：T2 第 3 问追加 Rule 132 指针句，门名按指令写为 `check-solution-card.sh`（+1/-1 行，原句保留）。
6. `AGENTS.md`：§3 references 条目最后一个对齐注记后追加 2026-12-06 对齐注记（+1/-1 行）。
7. `CLAUDE.md`：critical-rules 范围表述后追加同款对齐注记（+1 行）。

## 假设与偏差登记（R1 不造假）

- worktree 内 `plans/.rule-reservations.jsonl` 起初**无** rule 132 行：该行只存在于主仓工作树的未提交改动（P1 残留），worktree 分支创建早于它。为同时满足「只在 worktree 编辑」与验收 `grep -c '"rule":132.*landed' =1`，把主仓那一条记录**逐字段照搬**进 worktree 文件并将 status 写为 `landed`；其余 123 行零改动。未写主仓该文件。
- 验收 A5 严格失败：worktree `git status --short` 除上述 7 文件外还有 `?? skills/task-planner/scripts/check-solution-card.sh`（mtime 06:46:05，检查时刚出现约 1 分钟；内容为 Rule 132 机器门，判属并行 S3 子代理产出）。本执行体未创建/未修改/未删除该文件，按孤儿代码规则只报告不处置。
- 指令中两处笔误已按明示修正写入：SKILL.md 用 `critical-rules-part05.md`（非 `critical-rules-methodology-part05`），methodology.md 用 `check-solution-card.sh`（非 `check-solution-advisor`）；`grep` 反向校验两串均不存在。

## 验证证据（全部在 worktree 实跑）

```
grep -nF '#### Rule 132' skills/task-planner/references/critical-rules-part05.md
  → 261:#### Rule 132 最小改动面方案优选门（方案对比卡，task-solution-card-gate-20261206）  rc=0
grep -nF 'Rule 132 最小改动面方案优选门' skills/task-planner/references/critical-rules.md
  → 64:- Rule 132 最小改动面方案优选门（方案对比卡）...  rc=0
grep -c '"rule":132.*landed' plans/.rule-reservations.jsonl
  → 1  rc=0
grep -nF 'Rule 132' skills/task-planner/SKILL.md                       → 58:...  rc=0
grep -nF 'Rule 132' skills/task-planner/references/methodology.md     → 146:...  rc=0
grep -nF 'Rule 132' AGENTS.md                                         → 75:...  rc=0
grep -nF 'Rule 132' CLAUDE.md                                         → 36:...  rc=0
grep -rn 'critical-rules-methodology-part05\|check-solution-advisor' SKILL.md methodology.md
  → 无输出  rc=1（笔误零残留）
python3 -I 校验：verbatim_132_lines: 7 / 7 exact=True；reservations_lines: 124 invalid=[]；
  rule132 records=[{'rule':132,'status':'landed',...}]；SPEC-INLINE_unchanged: True
git diff --numstat：part05 +10/-0；critical-rules.md +1/-0；.rule-reservations.jsonl +1/-0；
  SKILL.md +1/-0；methodology.md +1/-1；AGENTS.md +1/-1；CLAUDE.md +1/-0
```

验收计数：7/8 通过（A1–A4 全通过；A5 因并行 S3 的未跟踪门脚本文件失败，非本执行体产出）。
