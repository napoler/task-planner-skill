S5 实施回执 — EFFECTIVENESS GATE 接线 + selftest + 示例审查实物（2026-12-06）

status: DONE — 4 个授权文件全部落地；全部验收自检实跑通过；未 commit；未碰 worktree 内 plans/；未碰主仓工作树代码与部署位（仅按指令写本回执）。

acceptance:
- A1 接线段 EFFECTIVENESS GATE（Rule 133）：`check-complete.sh:197+` 新增 27 行，位于既有门段（CTX-AUDIT 之后）与 `cc-final-gates.sh` 汇合点之前；`git diff --numstat` = `27 0`，既有门段零删除/零改动。行为：门 rc=1 → 打印门输出 + `[effectiveness-gate] FAIL` 行 + `exit 1`（阻断 complete 声称）；rc=2 / 门脚本缺失 → 各一行 `[effectiveness-gate] SKIPPED ...` WARN 放行（照 RESEARCH-BUDGET 段 fail-open 口径）；warn/off 档由门自身 rc=0 → 只透传门输出不阻断；无活跃计划 → 一行 `[effectiveness-gate] SKIP: 无活跃计划目录`。调用一律 `"$SCRIPT_DIR/check-effectiveness.sh"`（SCRIPT_DIR 从 BASH_SOURCE 现算，无绝对路径硬编码，薄壳形态可用）。
- A2 `selftest-effectiveness.sh`：mktemp 夹具自建自清理，17 条断言全绿（判例形态 rc=1 且输出含 133.3；合规形态 rc=0；豁免双锚齐 rc=0、缺 findings N/A / 缺 .exempt 各 rc=1；mini 无声明 rc=0、mini 含声明 rc=1；legacy rc=0；warn/off/--warn 覆盖各 rc=0；--only E1/E2 输出选择性与被选子检查 verdict；接线静态锚 2 条）。输出 `Total: 17 PASS=17 FAIL=0`，rc=0。
- A3 registry：`selftest-registry.tsv` 追加 1 行（`selftest-effectiveness.sh` / effectiveness-gate / 触发场景 / 4 条 dep 锚），4 列无空字段；`selftest-registry.sh` 无需同步（其 T02/T03/T04/T05 按目录 ls 自动发现，新行 T03/T04/T05 PASS）。
- A4 `examples/effectiveness/review.md`：实物清单表 + 审查命令表 C1–C5（照设计稿 §0）+ C6/C7（接线/守护）+ 原始实测输出块；C1–C7 全部在 worktree/只读判例侧真实执行后回填，未虚构。
- A5 未跑全链终验：按要求未对主仓活跃计划跑接线后的 `check-complete.sh`（避免触发全链）；只单独调用门脚本验证 rc 形态（C3 rc=1 / C4 rc=0 + WARN 档）与 selftest 夹具四向 rc。

files:
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/check-complete.sh` +27/-0（新增接线段，注释含 What/Why/task id/插入点口径）
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/selftest-effectiveness.sh` +141/-0（新建，含 docstring 风格头注与已知边界说明）
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/skills/task-planner/scripts/selftest-registry.tsv` +1/-0（末行追加注册）
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206/examples/effectiveness/review.md` +91/-0（新建）
- worktree `git status --short` 仅上述 4 项（2 M + 2 ??）；无 commit、无 plans/ 写入。

evidence:
- `bash -n check-effectiveness.sh check-complete.sh selftest-effectiveness.sh selftest-registry.sh` → 4× `OK`（退出 0）。
- `grep -n 'EFFECTIVENESS GATE' check-complete.sh` → `197:# [2026-12-06 task-effectiveness-gate-20261206 S5] EFFECTIVENESS GATE（Rule 133）`。
- `bash skills/task-planner/scripts/selftest-effectiveness.sh` → 17× `[PASS]`，末行 `Total: 17 PASS=17 FAIL=0`，rc=0。
- `bash skills/task-planner/scripts/run-selftests.sh --fresh --only effectiveness` → `[run] selftest-effectiveness (rc=0 PASS=17 FAIL=0)`；`Total: 1 PASS=1 FAIL=0 (run=1 reused=0)`；rc=0（新 selftest 可被发现）。
- C3 `bash check-effectiveness.sh <主仓活跃计划> --only E1` → `[effectiveness-gate] FAIL E1: replay 标记存在（x1）但锚不可解析…133.3⑤`；rc=1。
- C4 `TASK_PLANNER_EFFECTIVENESS_ENFORCE=warn bash check-effectiveness.sh <主仓活跃计划>` → E1 FAIL + 4× `WARN 133.3 …` + E2 FAIL + `WARN 档：FAIL 未阻断`；rc=0。
- C1 `rg -nF 'scan_basic_logic' /mnt/data/dev/StoryLab/.../chain_integrity_check.py` → `:547` 定义 + `:628` 调用点；rc=0。C2 JSON → `['VC-1','VC-2','VC-3','VC-4','VC-5']`；rc=0。C5 `rg -nF '[effectiveness:N/A]' <计划>/findings.md` → 仅 `:9` 散文引用行；rc=0。C6/C7 见上。
- `git -C <worktree> diff --numstat -- skills/task-planner/scripts/check-complete.sh` → `27 0`（既有门段零改动证据）。

checkpoint:
- 位置：worktree `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-effectiveness-gate-20261206`，分支 `wt/task-effectiveness-gate-20261206`；4 文件已落盘、未 commit（按指令）。
- 后续（不在本 S5 授权范围）：父进程决定是否合并回 master 与清理 worktree；部署位薄壳/全量形态抽跑（设计 §6③）与 `verify.sh` 对账仍待；活跃计划补齐 `[effectiveness:replay]` 可解析锚后再复验 C3 rc=0。

findings_written:
- F1（S4 门缺陷，未修，越权范围）：`check-effectiveness.sh` 的 Usage 声称「--only E1|E2 另一子检查的 FAIL 不影响 rc」，实跑夹具（E1 FAIL/E2 PASS 与 E1 PASS/E2 FAIL）显示 rc 仍汇总另一子检查 FAIL。本 S5 selftest 按可实现语义断言「输出选择性 + 被选子检查 verdict」，并在 selftest 头注与 review.md §5 明示；修此需改门本体（不在 4 文件白名单，未动）。
- F2（存量漂移，未修）：`selftest-registry.sh` T02 报 `selftest-format-contract.sh`、`selftest-gitbaseline-ledger.sh` 未登记（S1/S2 遗留）；本任务新增行 T03/T04/T05 PASS，`--only effectiveness` 全绿不受影响。
- F3（主仓活跃计划是活体 FAIL 形态）：`findings.md:9` 含 `[effectiveness:replay]` / `[effectiveness:N/A]` 字面但无可解析 `path:line`、且非行首登记 → E1 FAIL 且不获豁免；全程只读引用，未写该目录。
- F4（接线点静态锚验证方式）：`SCRIPT_DIR` 在新增段内从 `BASH_SOURCE` 现算（check-complete.sh 原无该变量；lib 用 `_CC_SCRIPT_DIR`，无冲突），调用相对路径满足薄壳形态要求。

blockers: 无（本 S5 范围内）。范围外待办：F1 门本体修正、F2 存量 registry 补登、部署位实测与合并/清理，均需父进程另行授权。

confidence: HIGH（接线/A2/A3/A4 均有实跑输出与 git diff 证据）；对部署位形态与全链终验未作通过声称（未跑，按指令禁止）。
