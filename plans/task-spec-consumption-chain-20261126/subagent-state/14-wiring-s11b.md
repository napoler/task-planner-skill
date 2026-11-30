# S11b checkpoint — check-complete.sh SPEC-GATE 接线

## 2026-11-26T03:05:00+08:00 start
- 执行体: Code Assistant（宿主降级通道 = general-purpose 承载）
- WT: `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`
- 范围: 仅修改 F = `$WT/skills/task-planner/scripts/check-complete.sh`（插入前 2280 行，零改动）。
- 规范携带 22.4e: SPEC-2 既有退出码与门链顺序不破坏；SPEC-3 worktree 隔离，仅只读 git 查询（diff --stat），无 git 写操作。
- 已读: F 1050-1189（插入点/VC-GATE 段尾/R-COVERAGE 起点）、1-135（参数/PLAN_DIR_GUESS/LANE_L0）、713-747（VC 档位解析）、798-883（run_vc_nonvacuous / run_rvc_coverage 输出范式）、440-450 与 2214/2280（主门链 `if [ "$python_rc" -eq 0 ]` 边界与出口）；`check-spec-baseline.sh` 1-60/60-121/120-215/345-368（rc 语义、抽取器、--final 四项、`.spec-final.json` 的 spec/pass 字段）。

## 2026-11-26T03:09:00+08:00 落盘改动（1 处，46 行新增）
- 插入点 = `run_rvc_coverage` 后、VC-GATE 块闭合 `fi` 之后（原 L1125 后、R-COVERAGE 注释前），仍在主门链块内。
- 新增 SPEC-GATE：shell-out 同目录 `check-spec-baseline.sh "$PLAN_DIR_GUESS" --final`；rc=0 → `[spec-gate] OK (规范基线终验 N 条全 PASS)`（N 从 `.spec-final.json` 的 spec/pass 字段 grep，缺字段省略括号注）；rc=1 → `[spec-gate] FAILED (Rule 84.15: 基线-产物核验表缺行/观测空/结论非 PASS)` 后 exit 1（fail-closed，无 warn 档）；rc=2/异常 → SKIPPED；判定器缺失 → `[spec-gate] SKIPPED (判定器缺失, gate-degraded 先例)`；l0-lite（`plan_tier: l0-lite` 或 `template_ref` 含 l0-lite）→ SKIPPED（lane-L0 薄化先例）。
- 注释 What/Why + 2026-11-26 + task-spec-consumption-chain S11b，对齐文件既有注释风格；不新增 config 键、不改既有门顺序/输出形态。

## 2026-11-26T03:13:00+08:00 evidence
- ① 语法: `bash -n F` → `SYNTAX_OK`；`git diff --stat -- F` → `1 file changed, 46 insertions(+)`（零删除=既有行逐字保留）。
- ② 夹具 `/tmp/s11b-fixtures-20261126/{A,B,B2,C}`（1 Phase complete + 基线表 1 条 SPEC-1 + 核验表）：
  - A（全 PASS）: 判定器直跑 rc=0，`[spec-baseline] ✓ 终验四项全过（spec=1 pass=1）`；`check-complete A/task_plan.md` → `A_RC=0`，第 15 行 `[spec-gate] OK (规范基线终验 1 条全 PASS)`；其余门（VC warn/ALIGN PASS 等）照常。
  - B（删核验表）: `B_RC=1`，输出 `[spec-gate] FAILED (Rule 84.15: ...)`；判定器直跑 rc=1（F1/F2）。
  - B2（结论改 FAIL）: `B2_RC=1`，输出 `[spec-gate] FAILED (Rule 84.15: ...)`；判定器直跑 rc=1（F4）。
  - C（plan_tier: l0-lite）: `C_RC=0`，输出 `[spec-gate] SKIPPED (l0-lite 档豁免, 零 attest 无逐条核验表面; 沿 lane-L0 薄化先例)`。
  - 判定器缺失（另建 `/tmp/s11b-no-checker` 隔离 skills 副本，删 checker）: 输出 `[spec-gate] SKIPPED (判定器缺失, gate-degraded 先例)`；该副本 rc=1 来自 ALIGN-ANCHOR GATE 缺 SKILL.md，与 SPEC-GATE 无关（SPEC-GATE 自身不阻断）。
- ③ 真计划回归: 改动前 `check-complete.sh <plan>/task_plan.md` → `rc=1`（3/7 phases pending + ARCHIVE-GATE WARN）；改动后 → `rc=1`，输出无新增 `[spec-gate]` 行（pending 计划不进入 `python_rc=0` 主门链块，等价 SKIPPED、退出码零扰动）。判定器对真计划直跑 `--final` 仍 rc=1（F1/F2 缺核验表）——按任务书属预期，未绕过。
- ④ 清理: `rm -r /tmp/s11b-fixtures-20261126 /tmp/s11b-no-checker` + `rm -f /tmp/s11b-*.out /tmp/s11b-*.err` → 夹具与临时输出全部移除。
- 注意: 真计划回归未出现字面 `[spec-gate] SKIPPED` 输出行——主门链对未完成计划整体不执行（既有结构），若验收要求字面行，需另下指令在门链外补 SKIPPED 提示；本单元按「既有输出形态零改动」约束未加。

## 2026-11-26T03:14:00+08:00 done
- status: success（验收 ①②③④ 全通过；④按「门不执行=SKIPPED、rc 零扰动」口径判定）。
- findings_written: no — `task_plan.md`/`findings.md`/`progress.md` 均为 `plan-state.json` 派生视图（项目 AGENTS.md §5 禁手工 Edit）；证据全部落本检查点，交主进程 render 回填。
- blockers: 无（上述字面 SKIPPED 行属口径提示，非阻断）。
- 返回八字段: status=success / acceptance=①②③④通过（A_RC=0 + OK / B,B2_RC=1 + FAILED / C_RC=0 + SKIPPED / 真计划 rc=1→1） / files=F check-complete.sh（+46/-0） / evidence=bash -n + 4 夹具实跑 + 判定器缺失降级 + 真计划前后 rc + git diff --stat / checkpoint=本文件 / findings_written=no / blockers=无 / confidence=high。
