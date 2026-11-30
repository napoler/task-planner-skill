# 可恢复性盘点（Phase 0 / 2026-12-01）

> 目的：回答「改错了还能不能捞回来」。只盘点、不擅自还原。
> 生成方式：`git tag/branch/for-each-ref/log`、`find plans -type d -name .history`、`du`、`git fsck`（超时，见下）。

## 1. 安全锚（本任务建立）

| 类型 | 名称 | 指向 | 用途 |
|---|---|---|---|
| tag | `backup/pre-git-sync-20261201` | `8138ef9e` | 存量分批提交前的完整快照，随时可整树回退 |
| branch | `backup/pre-git-sync-20261201` | `8138ef9e` | 同上，分支形式便于 `git diff`/`git log` |

恢复整树（会覆盖工作树，执行前先另打 tag）：`git restore --source=backup/pre-git-sync-20261201 --worktree -- .`

## 2. 影子基线 `refs/task-baseline/*`（17 条，真实 commit 对象）

| ref | sha | 日期 |
|---|---|---|
| task-avail-claim-gate-20261130 | 8cef22eb | 2026-11-30 |
| task-deploy-hooks-symlink-fix-20261129 | 33816a9c | 2026-11-29 |
| task-master-red-suite-fix-20261129 | b068228d | 2026-11-29 |
| task-residual-fix-20261201 | c0b67405 | 2026-12-01 |
| task-session-regression-20261124 | d9f68655 | 2026-11-24 |
| task-session-regression-20261124-pre-worktree | 1bef5ea6 | 2026-11-24 |
| task-skill-compliance-audit-20261129 | 2b0921be | 2026-11-29 |
| task-skill-compliance-fix-20261129 | a945f7ff | 2026-11-29 |
| task-skill-deploy-path-fix-20261129 | 2200bfa0 | 2026-11-29 |
| task-skill-fix-defs-20261128 | 58802a0d | 2026-11-29 |
| task-skill-s87-20261129 | 407d953d | 2026-11-29 |
| task-skill-step-baseline-20261129 | f0311160 | 2026-11-29 |
| task-skill-step-followup-20261129 | ed39b25b | 2026-11-29 |
| task-spec-registry-generalization-20261126 | 28a3b953 | 2026-11-26 |
| task-tplsys-systematic-correction-20261127 | 70cbed13 | 2026-11-27 |
| task-two-stage-fix-20261124 | a8464c5e | 2026-11-24 |
| task-worktree-required-mergeback-20261127 | e26f7575 | 2026-11-27 |

恢复单个文件：`git show refs/task-baseline/<task-id>:<path> > <path>`
恢复整树到临时分支复核：`git worktree add /tmp/recover <refs/task-baseline/...>`

## 3. 影子检查点 `refs/task-checkpoint/*`（6 条）

| ref | sha |
|---|---|
| task-avail-claim-gate-20261130/001-final-r7 | bbc9d693 |
| task-avail-claim-gate-20261130/002-final-close | 91b9cad3 |
| task-avail-claim-gate-20261130/003-close2 | 9f05d47a |
| task-session-regression-20261124/001-P2-D-B-A | 8b9b44da |
| task-skill-fix-defs-20261128/001-FINAL-P6 | e4f1e8a3 |
| task-two-stage-fix-20261124/001-impl-phase-p1-to-p4 | 5cce7cf3 |

恢复方式同 §2。`git for-each-ref refs/task-baseline refs/task-checkpoint` 可随时重列。

## 4. planctl `.history` 自动备份（46 个目录）

- 分布：`plans/*/.history/`（46 处，plan_state.json 最近 20 版）。
- 体积最大三处：3.4M / 2.8M / 2.6M。
- 内容：每次 planctl 写入前的 plan-state.json 旧版，可逐版回看；但**没有 commit 就不会被 git 管理**，且与「每阶段真提交」后的 git 历史冗余。
- 单文件恢复：`python3 skills/task-planner/scripts/planctl.py history --plan-dir <dir>` 查看，`restore --version N` 还原。

## 5. 真实提交历史（唯一权威时间线）

- `master` reflog：1171 条；最近提交 `8138ef9e`（2026-12-01 02:58:34 +0800）。
- 工作树未提交条目：47（2026-12-01 初始快照，详见计划 B-01）。
- **边界（诚实声明）**：从未提交、又不在任何 `task-baseline/checkpoint`/`.history` 里的改动，git 无法恢复——这是本次机制要消除的常态，不是本次能倒流补救的部分。

## 6. 不可达对象扫描（未完成）

- `git fsck --unreachable` 在 90s 超时（仓库约 96MB、对象多），本次未取得完整清单。
- 后续可后台跑：`git fsck --unreachable --no-progress > /tmp/fsck-unreachable.txt`，再按需 `git show <sha>` 捞。
- 现有 17+6 条 ref 已覆盖 11-24 之后的主要任务基线，是当前最可靠的「历史找回」入口。

## 7. 结论

1. 可恢复面：安全 tag/branch（整树）+ 17 基线 + 6 检查点 + 46 组 .history + reflog。
2. 恢复代价：目前需要人工知道 ref 名与命令（无入口脚本、无文档）——Phase 2 的 `recover` 子命令与 README 章节就是补这个缺口。
3. 真正的损失面：无任何锚的未提交改动，只能靠 `.history` 碰运气；机制上线后该类损失应趋近于零。
