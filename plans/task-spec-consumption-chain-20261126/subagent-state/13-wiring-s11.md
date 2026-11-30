# S11 checkpoint — attest 规范基线门（spec-baseline）接线

## 2026-11-26T02:47:00+08:00 start
- 执行体: Code Assistant（宿主降级通道 = general-purpose 承载）
- WT: `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`
- 范围: 仅修改 F = `$WT/skills/task-planner/scripts/attest-plan.sh`；F2 `check-complete.sh` 只读 + bash -n，零改动（其接线属另一单元）。
- 规范携带 22.4e: SPEC-1 不加派发前拦截/不新增 hook/不改 cli/config.json；SPEC-2 既有退出码语义不变、逃生口 `--skip-spec-gate` 已在 usage/--help/WARN 披露；SPEC-3 worktree 隔离，仅只读 git 查询（`status`/`diff`），无 git 写操作。
- MK1 必保: 四锚 requirement-gate（需求原文/R 行/R→VC 映射/根源覆盖表）块逐字零改动、无 --skip；新门独立后置。
- 已读: F1 1-380（门链区）/740-816（参数解析与 verify 分支）；`check-spec-baseline.sh` 全文（用法 `<plan-dir>`、rc=0/1/2、九项 C1-C9、stdout+stderr 双写失败行）；既有 `[gate-degraded]`、`--skip-goal-check`、`--skip-audit-check` 先例；config 门档默认值。

## 2026-11-26T02:49:30+08:00 落盘改动（6 处，全部在 F1）
1. usage 增 `--skip-spec-gate`（Rule 51.15，须交付披露），`--help` 截取范围 2,16 → 2,17。
2. 新增 `skip_spec=""` 变量与参数分支 `--skip-spec-gate) skip_spec=1`。
3. 缓存键 `_attest_cksum` 追加第 11 个 `skip_spec` 分量（同 skip_goal 先例，防带/不带逃生口回放同一门结果）；缓存命中时同步 WARN 重放（文案与门链逐字一致）。
4. 四锚 `fi` 之后、Rule 84.1 VC 门之前插入规范基线门：shell-out 同目录 `check-spec-baseline.sh "$plan_dir"`；rc=0 透传判定器输出并打 `[attest] [spec-baseline] OK (Rule 51.15)`；rc=1 取首条 `[spec-baseline] ✗` 行打 `[attest] ✗ [spec-baseline] 拒绝锁定（Rule 51.15）: <原因>` 后 subshell `exit 1`（fail-closed，不写锁、不写缓存）；rc=2/异常 SKIPPED；判定器文件缺失走 `[gate-degraded] ... SKIPPED`。
5. 注释按 What/Why + 日期 + 任务号（task-spec-consumption-chain S11）写在门块与缓存键处，风格对齐文件既有注释。
6. F2 `check-complete.sh` 未触碰；`--verify` 分支零改动（只读 sha 校验，不跑门链）。

## 2026-11-26T02:52:00+08:00 evidence
- ① 语法: `bash -n skills/task-planner/scripts/attest-plan.sh` → `F1_SYNTAX_OK`；`bash -n skills/task-planner/scripts/check-complete.sh` → `F2_SYNTAX_OK`。`git diff --stat -- F1` → `1 file changed, 49 insertions(+), 2 deletions(-)`；diff 复核显示 MK1 四锚块无 hunk。`attest-plan.sh --help` 末尾可见新增 usage 行与「四锚无 --skip」原说明。
- ② 夹具（`/tmp/s11-wiring-fixtures-20261126/{A,B,C}`，均为临时目录，含基线表/来源锚 sha12/plan-state.json output_examples+spec_baseline/verification.md 核验表与 VC）：
  - 判定器直跑：A → `[spec-baseline] ✓ 计划期九项全过（spec=1 na=0 src=0）` rc=0；B → C1/C2/C8 失败 rc=1。
  - A `attest-plan.sh <A>/task_plan.md` → `A_RC=0`，输出依次含 `[requirement-gate] OK` → `[spec-baseline] ✓ ...` → `[attest] [spec-baseline] OK (Rule 51.15)` → 其余门照常 → `✅ 计划已锁定`；`.plan-attestation` 存在。
  - B（删掉基线段与 [spec-scan] 收据，其余同 A）→ `B_RC=1`，输出含 `[attest] ✗ [spec-baseline] 拒绝锁定（Rule 51.15）: [spec-baseline] ✗ C1(①) task_plan.md 缺「## 🔒 规范基线」标题行（render 产物）`；`.plan-attestation` 不存在（fail-closed 实证）。
  - C（与 B 同内容）+ `--skip-spec-gate` → `C_RC=0`，输出含 `WARN: --skip-spec-gate 跳过规范基线门(Rule 51.15, 须在交付报告披露)`，无 `[spec-baseline]` 门行，其余门输出与 A 逐行相同（`OTHER_GATES_IDENTICAL`），`.plan-attestation` 存在。
- ③ 既有门链回归: `attest-plan.sh --verify /mnt/data/dev/task-planner-skill/plans/task-planctl-exec-surface-20261122/task_plan.md` → `VERIFY_RC=0`、输出为空、`VERIFY_NO_SPEC_GATE_OUTPUT_OK`（只读模式不跑新门，退出码语义未变）。
- ④ 夹具清理: `rm -r /tmp/s11-wiring-fixtures-20261126` + 临时输出/缓存 `rm -f` → `FIXTURES_REMOVED`；worktree `git status --short -- F1 F2` 仅 F1 为 M。

## 2026-11-26T02:53:00+08:00 done
- status: success；验收 ①②③④ 全部通过；confidence: high（A/B/C 实跑 rc 与锁文件存在性、真计划 --verify rc=0、语法与 diff 均有原始输出）。
- 预期提示（非本单元 blocker）: 本计划自身当前无 `.spec-scan.json`，`task_plan.md`/`findings.md` 也均无 `[spec-scan]` 收据（只读 grep 计数均为 0），主进程接门后复锁本计划时新门会因 C2 拒锁——按任务书属预期行为，本单元未绕过、未代主进程复锁。
- findings_written: no — `task_plan.md`/`findings.md`/`progress.md` 均为 `plan-state.json` 的 render 派生视图（项目 AGENTS.md §5 禁手工 Edit）；本单元证据全部落本检查点，交主进程统一 render 回填。
- blockers: 无。临时夹具/调试脚本/门缓存已清理。
- 返回八字段: status=success / acceptance=①②③④全通过 / files=F1 attest-plan.sh（+49/-2，F2 仅 bash -n 零改动） / evidence=bash -n×2 + A_RC=0/B_RC=1/C_RC=0 + VERIFY_RC=0 + FIXTURES_REMOVED / checkpoint=本文件 / findings_written=no（派生视图禁手工改） / blockers=无 / confidence=high。
