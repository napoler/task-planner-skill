# S13 checkpoint — 恢复包 mustkeep 区与 hook 回放块接规范基线

## 2026-11-26 执行记录
- 执行体: general-coder（宿主降级通道 = general-purpose 承载）
- WT: `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`
- 范围: 仅 F1 `$WT/skills/task-planner/scripts/lib/plan-recovery.sh`（209 → 236 行）与 F2 `$WT/skills/task-planner/scripts/zcode-userpromptsubmit.sh`（320 → 348 行）；零删除零改写既有行，纯追加。
- 规范携带: SPEC-2 既有行为不破坏、回放注入总量克制；SPEC-3 worktree 隔离，全程未执行任何 git 命令、未触碰主仓 / 其它 worktree。
- 关键约束发现: `mustkeep()` 输出是 TSV，被 `git-baseline.sh:330 mk_collect` 与 `selftest-compact-recovery.sh:159 T14a`（`NONMK14==0`）消费——**不可**把 SPEC 行塞进 `mustkeep()` 自身 stdout。故在 `recover()` 的必保清单 printf 区追加独立「规范基线（SPEC 行）」段，MK TSV 逐字节不动。

## 落盘改动
1. F1 `recover()`（原 L179 后追加）: 打印 `规范基线（SPEC 行）:`；jq 读 `plan-state.json spec_baseline` 中 `SPEC-` 前缀行，逐条 `SPEC-<nn> | <verbatim前60> | 适用于:<applies> | 状态:<result或pending>`；verbatim/applies/result 经 `gsub` 压平 CR/LF/TAB（防撑破行预算）；无 SPEC 行给 `规范基线=未登记（运行 python3 <skill>/scripts/planctl.py spec-scan --write --plan-dir <dir>）`；jq 解析失败给 `规范基线=缺失（...非阻断提示）`；jq 缺失由 `recover()` 既有 `DEGRADED=no-jq` 守卫覆盖。
   - 位置取舍: 放在 `Git基线:` 行**之后**而非之前——selftest T15b 断言 70 条 MK 时 Git基线行必须落在 80 行截断点之前；前置新段会把它挤出限幅（实测 T15b FAIL line=missing）。后置后 T15b 恢复 PASS，且 MK/Git基线/Goal 既有行逐字节不动。
2. F2 `plan-data` 回放块（`tmpf` 组装区，`Decisions(末3)` / `progress 尾5` 输出之后）: 追加 `Spec 基线(前8):` 段，取 SPEC-* 前 8 条，逐条 `SPEC-<nn> <verbatim前40> | <applies>`；>8 条截断并补 `…另 N 条 Spec 基线见 plan-state.json spec_baseline`；无 SPEC 行给 `规范基线=未登记（spec-scan --write 后处置）`；整块 ≤10 行。jq 缺失时整块跳过（`command -v jq` 守卫，对齐文件既有静默降级先例）。既有 Decisions/progress 尾输出逐字节不变。

## 验收证据
- ① 语法: `bash -n F1` + `bash -n F2` → PASS both。
- ② 夹具 `/tmp/s13fix/{with,none,many,toy}/root/plans/case`（6 条 SPEC / 无 SPEC / 10 条 SPEC / 解析失败）:
  - F1 `recover` with → 段头 + `SPEC-1..6 | ... | 适用于:... | 状态:PASS|pending` 六行齐全；none → `规范基线=未登记（运行 python3 .../scripts/planctl.py ...）`；toy（非法 JSON）→ `规范基线=缺失（plan-state.json 解析失败，非阻断提示）`。
  - F2 hook with → `Spec 基线(前8):` + 6 行（共 7 行）；none → 段头 + 未登记提示（共 2 行）；many（10 SPEC）→ 段头 + 8 行 + 省略行（共 **10 行**，恰好上限）；无 jq PATH → Spec 段整块不出现。
- ③ 逐字节 cmp: F1 `mustkeep` with/none 改前后 `cmp` 一致；F1 `recover` 改后剔除追加段后与 baseline 逐字节一致；F2 改后剔除 Spec 段后 `additionalContext` 与 baseline 逐字节一致（with/none 双夹具）。
- 回归: `bash skills/task-planner/scripts/selftest-compact-recovery.sh` → `Total: 40 PASS=40 FAIL=0`（首轮因新段前置导致 T15b FAIL，已按上记位置取舍修复后全过）。
- ④ 清理: `/tmp/s13fix/` 夹具、dump、无 jq shim 目录全部删除；`/tmp/task-planner-ups-*` 会话状态文件按夹具 sid 清理。

## done
- status: success（验收 ①②③④ 全通过）。
- findings_written: no — `task_plan.md` / `findings.md` / `progress.md` 为 `plan-state.json` 派生视图（项目 AGENTS.md §5 禁手工 Edit）；证据全部落本检查点，交主进程 render 回填。
- blockers: 无。
- 返回八字段: status=success / acceptance=①bash -n 双过；②6 SPEC / 无 SPEC / 10 SPEC / 非法 JSON 四夹具均正确，F2 追加块 ≤10 行；③MK 与既有 Decisions/progress 输出逐字节一致，compact-recovery selftest 40/40；④夹具已删 / files=F1 plan-recovery.sh、F2 zcode-userpromptsubmit.sh / evidence=见上 / checkpoint=本文件 / findings_written=no / blockers=无 / confidence=high。
