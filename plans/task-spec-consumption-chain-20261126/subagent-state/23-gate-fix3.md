# 23-gate-fix3 检查点（规范基线消费链：门脚本 + 渲染三处修复）

- 时间：2026-11-26
- 工作树：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`（仅改 2 文件，未执行任何 git 命令）
- 改动文件：
  - `skills/task-planner/scripts/check-spec-baseline.sh`（line 73-116 抽取器；line 278-281 C4）
  - `skills/task-planner/scripts/planctl.py`（line 1636-1643 `_md_table.cell`，`_table` 经此统一生效）

## 三处改动

1. `extract_baseline`：候选段收集 + 择优。全部非围栏内 `## …规范基线` 段按出现顺序编号并缓存合法表行；`END` 选首个含 ≥9 格数据行（`n-2>=9`，canonical 9 列）的段，全不满足则回退最后匹配段；选择逻辑与 Why 已写入 What+Why 注释（line 73-76、85-87、101-116）。围栏跟踪保持原语义，非基线段不再 `exit`，只结束当前段。
2. C4：`$1 ~ /^NA-/ && $3 == c && length($4) > 0`（原 `$2`）；注释注明 `extract_state` 列序 `id, rule, src, verbatim`，NA 的 `$2(rule)` 恒空（line 278-281）。
3. `_md_table.cell`：单元格里的半角 `|` 替换为全角 `｜`（原 `\|`）；所有表格（含 `_table`/`_kv_table`/直接 `_md_table` 调用）统一生效；无管道符时 `replace` 无命中，输出逐字节不变（line 1636-1643）。

## 验收证据（第一手实跑）

- ① `bash -n` F1 → PASS；`PYTHONPYCACHEPREFIX=/tmp/... python3 -m py_compile` F2 → PASS。
- ② 真计划 `$PLAN` 跑 F1：修复前 29 项失败（C4 SRC-2/4/5、C6 SPEC-1、C8 S10-S27/S2-S9 共 25 条）；修复后 3 项：C4 SRC-2/4/5 全绿、C6 SPEC-1 全绿（读真表 `de611545fbf3`）、C8 S2-S27 全绿。残留仅数据侧预期项：C5 SPEC-3（判定式是散文无比较/存在性运算符）、C6 SPEC-3（sha 写「基线 commit 86f805bd」非文件哈希）、C6 SPEC-4（sha 写「实施前以 git status 快照」非哈希）。属权威源数据问题，超出本次三处脚本改动范围。
- ③ `selftest-spec-baseline.sh` → `Total: 20 PASS=20 FAIL=0` rc=0；`selftest-plan-tier.sh` → `32 PASS=32 FAIL=0` rc=0；`selftest-plan-dispatch.sh` → `12 PASS=12 FAIL=0` rc=0。
- ④ 渲染自证（夹具已删）：无管道符既有真计划 `plans/task-mini-tier-audit-20261125`，同目录层级分别用「仅回退本处 replace 的旧版」与新版 `render`，4 个 MD 视图 `diff=0`；含管道符真计划 `$PLAN` 副本 render 后，最后一段基线表 44 行数据全部 `cells=9`（bad_cells=0），MK1-MK5 判定式中的 `|` 已渲染为 `｜`（如 `attest-plan.sh｜fixed-string｜retain`）。
- ⑤ 本轮夹具/日志全部删除：`/tmp/spec-fix3-proof.nxSDsL`（含旧版脚本与 3 个计划副本）、`/tmp/spec-fix3-pycache`、`/tmp/gate-fix3-{before,after}.{out,err}`、`/tmp/fix3-selftest-*.log`；剩余计数 0。工作树近 15 分钟变更文件仅 F1/F2。

## 边界与说明

- 三份派生 MD（`task_plan.md`/`findings.md`/`progress.md`）未手工编辑；本检查点是唯一新增文件。
- 早前子代理遗留的 `/tmp/spec-fence-proof.023Jnm`、`/tmp/spec-fixture.F6oQkE`、`/tmp/taskwork/*` 非本轮夹具，未触碰。
- F1 失败时会按既有设计删除 `.spec-baseline.json` 陈旧 sidecar（fail-closed），本次实跑同样如此，非新增行为。
