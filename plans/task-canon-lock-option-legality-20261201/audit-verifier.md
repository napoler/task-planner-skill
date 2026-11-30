# 独立证据复核 — Verifier（Rule 122 实现）

> 对象：`tmp/worktrees/task-canon-lock-option-legality-20261201`（旧 r1，基线 76112d11）
> 时间：2026-12-01；结论：**FAIL（有条件阻断）**

## 实跑核对

- VC1/2/3/4/5/6/9/10/11/12/13：PASS（命令与关键输出见 Verifier 回执）。
- **VC7 FAIL**：`git diff --stat master` = 72 files（含越界 `CLAUDE.md`/`README_zh.md` 与删除 `plans/task-residual-fix-20261201/**`）——根因=worktree 基于 76112d11，落后 master 3 提交。
- **VC8 未满足**：`locked-list` 可运行但台账为空；render 未产生「🔒 既定项台账」块（判据措辞与实际设计不一致）。
- **VC14/VC15 虚报**：审计回执文件缺失（后续补）。
- 关键交付物未入 git：`check-locked-decisions.sh`、`selftest-locked-decisions.sh` 为 `??`。

## 处置（r2 重建后）

- 按当前 master（8138ef9e）重建 worktree `…-r2`，重放改动；`git diff --stat master` 仅 15 M + 2 ??，全部在 AGENTS.md / skills/task-planner/**，越界与跨计划删除消除。
- VC7 判据/证据改为 r2 口径；VC8 判据改为「fixture locked-add+seal → 渲染/校验」并由 selftest T02/T08a 承载。
- VC10 判据扩为 phase-done + attest 计划门 + check-complete 三处接线。
- VC14/VC15 回执文件：`audit-critic.md` / `audit-verifier.md`（本文件）。
- 待复验：r2 上重跑 VC1-VC15 + 全量 selftest。

## 复验（r2，2026-12-01 第二轮）

- 范围：`git -C r2 diff --stat master` = **15 files changed, 625 insertions(+), 34 deletions(-)** + 2 个同域 `??`；全部 `AGENTS.md` / `skills/task-planner/**`，无越界/跨计划删除 → **干净**。
- VC1-VC13：**全部 PASS**（逐条实跑；VC7 r2 口径通过；VC8 按 selftest T02/T08a 通过）。
- `selftest-locked-decisions.sh`：**28/28 PASS**（含 T13-T19 绕过负例）。
- `bash -n attest-plan.sh check-complete.sh` + `py_compile planctl.py`：PASS。
- **VC14 FAIL（语义）**：`audit-critic.md` 仍为旧 r1 的 REJECTED，未反映 r2 修复；须 critic 复评后更新。
- **VC15 FAIL（语义）**：本文件旧 r1 段为 FAIL；本复验段为 r2 实况，但 VC15 依赖 VC14 收敛。
- 交付前动作：`check-locked-decisions.sh` / `selftest-locked-decisions.sh` 仍为 `??`，合并前须 `git add`。
- **复验 Verdict：条件 PASS（实现与证据面无阻断；唯一阻断=VC14/VC15 审计回执未收敛，待 critic 复评 + decision-arbiter 终裁）**。
