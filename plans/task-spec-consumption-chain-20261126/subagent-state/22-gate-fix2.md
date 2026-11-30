# 22-gate-fix2 检查点（check-spec-baseline.sh 两处修复）

- 时间：2026-11-26
- 工作树：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`（分支 `wt/task-spec-consumption-chain-20261126`）
- 唯一改动文件：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh`（该文件在 worktree 中为新增未跟踪文件；未触碰其他文件、未执行 git 写操作）

## 已完成的两处改动

1. `extract_baseline` / `extract_body` 的 awk 增加三反引号围栏状态跟踪：`/^[[:space:]]*```/` 切换 `fenced` 0/1，围栏行自身与 `fenced=1` 期间所有行跳过；围栏内字面「## 🔒 规范基线」既不触发段落进入也不作为表行/正文行。注释写明 What+Why（示例伪表误读导致 C3/C4/C6/C8 连锁误报）。
2. C3「无 pending」双查（权威源 `state.tsv` 与 MD `baseline.tsv`）均以 `$1 !~ /^SRC-/` 排除 SRC-* 候选行；非 SRC 的 pending 仍保留原失败语义，C3 文案改为「非 SRC-* 且判定式=pending」。注释说明 SRC 按设计 rule=pending、闭环由 C4 经权威源 src 关联核对。

## 验收证据

- `bash -n <F>` → PASS。
- `selftest-spec-baseline.sh` → `Total: 20  PASS=20  FAIL=0`，rc=0（负例语义未弱化）。
- 真计划 `$PLAN` 实跑：C3 不再出现 `SRC-1 pending`；其余失败见下（C4 SRC-2/4/5、C6 SPEC-1、C8 S2-S27、C9 SPEC-1）。
- 围栏逻辑有效性验证：在 `/tmp/spec-fence-proof.023Jnm` 复制真计划并仅在副本 OE-1 示例区注入围栏后实跑 → C3 全绿、C6 SPEC-1 sha 转绿（读真表 de611545fbf3）、C8 S2-S27 全绿；证明示例伪表隔离逻辑正确。

## 未达成项 / 阻断（均超出「仅两处」授权，未修改）

- 真计划 `task_plan.md` 当前零条三反引号围栏行（`grep -c '^[[:space:]]*```'` = 0，mtime 03:37:59），示例伪表与真实基线段在 MD 视图中无围栏分隔；仅改门脚本无法在真计划上消除 C6 SPEC-1 与 C8 S2-S27。需主进程重新渲染/补围栏后再复跑。
- 注入围栏后 C4 仍报 SRC-2/4/5：`extract_state` 列序是 `id, rule, src, verbatim`，而 C4 用 `$2`（rule；NA 行为空）判「NA 须理由非空」，应取 `$4`（verbatim，NA-1/2/3 均非空且 src 对应）。属第三处脚本改动，待授权。
- 注入围栏后 C6 另报 SPEC-2/3/4（规则列含字面 `|`，`extract_baseline` 按 `|` split 导致列错位，sha 取到规则片段）与 SPEC-5（锚 `critical-rules.md` 在 REPO_ROOT 不可解析）。属既有门/数据问题，未在本次范围。
- 综上，验收①（bash -n）与④（selftest 20/20）达成；③（C3 不报 SRC-1）达成；②（真计划连锁全消）与⑤（残留仅 C9）当前未达成，原因如上，非本次两处改动可覆盖。

## 后续建议

主进程优先处理：为 OE 示例区补围栏并重渲染 task_plan.md；授权修正 C4 理由字段（`$2`→`$4`）；评估 `extract_baseline` 对规则列内 `|` 的转义兼容与 SPEC-5 锚路径。完成后对真计划复跑本门确认残留仅 C9。
