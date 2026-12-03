# 轨道 C 任务书 — 跳过/降级/放行留痕与收尾汇总（条 6）+ I6/I9/I2 + 两处悬空引用

## 工作边界
- 工作树：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-gate-fix-20261203-c`（分支 `wt/task-gate-fix-20261203-c`，自 master `1ae39c59` 分叉）。只在此目录内读写。
- 禁止：任何 git 写操作；触碰主仓本体或其它工作树；改白名单外文件。
- **不得改动**（另一轨道独占）：`planctl.py`、`check-research-footing.sh`、`attest-plan.sh`、四个 `zcode-*.sh`、`install.sh`、`lib/verify.sh`、`lib/install-stub.sh`。
- 可改文件（白名单，相对工作树根）：
  - `skills/task-planner/scripts/lib/waiver-log.sh`（新建）
  - `skills/task-planner/scripts/check-complete.sh`
  - `skills/task-planner/scripts/check-decision-evidence.sh`、`check-availability-claims.sh`
  - `skills/task-planner/scripts/check-gate-degraded.sh`、`check-verdict.sh`（仅为可被调用而调整接口/入参时）
  - `skills/task-planner/scripts/check-tier-consistency.sh`、`check-plan-dispatch.sh`、`check-plan-audit-gate.sh`（仅在 ENFORCE=off / rc=2 放行分支加留痕）
  - `skills/task-planner/scripts/git-baseline.sh`、`lane-detect.sh`、`init-session.sh`（后者仅 lane 回退分支）
  - `skills/verification-gate/SKILL.md`（仅 :71 一处路径）、`skills/longform-continuity/SKILL.md`（仅 :68 一处路径）
  - `skills/task-planner/scripts/selftest-waiver-log.sh`（新建）、`selftest-registry.tsv`（只在末尾追加登记行）
  - 其它 `skills/task-planner/scripts/selftest-*.sh`：仅当你的改动使其失败时修其夹具/断言，并在回报里列出

## 已坐实的事实（主进程亲自读过）
- `check-research-footing.sh:41`：`RESEARCH_FOOTING_SKIP=1` 直接 rc=0，注释自认"须在 decisions 登记理由（未被机器校验）"；同类 `*_SKIP=1` / `*_FORCE_PLANS=1` / `*_ENFORCE=off` 开关共二十余个，均无持久留痕。
- `check-complete.sh:520-534`：门脚本缺失、门自身异常（rc≠0/1）一律放行；同类分支十余处（:465-479、:497-511、:649-662、:1129-1134、:1228-1238、:1277-1303、:1344-1351、:1388-1395、:1690-1713、:2188-2214、:2278-2291）。
- `check-gate-degraded.sh`（"降级可见化"判定器）有自己的 selftest，但在 `skills/` 内没有任何运行时调用方；`check-verdict.sh` 同样零调用方。
- `check-tier-consistency.sh` 被 `attest-plan.sh:343-374` 调用，但 `check-complete.sh` 全文不引用它（收尾不复核档位）。

## 任务

### C-1 豁免账本库 `scripts/lib/waiver-log.sh`（新建）
对外契约（轨道 A 的代码按同一契约调用，字段名不得改）：
```
# CLI
bash <scripts>/lib/waiver-log.sh record --plan-dir <计划目录> --gate <门脚本名> \
     --kind <SKIP|FORCE|DOWNGRADE|FAILOPEN|LEGACY> --via <触发方式> [--note <说明>]   # rc 恒为 0
bash <scripts>/lib/waiver-log.sh summary --plan-dir <计划目录>   # 输出汇总行 + 逐条清单，rc 恒为 0
# bash API（source 后可用）
waiver_record --plan-dir <dir> --gate <name> --kind <KIND> --via <via> [--note <note>]
```
- 记录追加到 `<计划目录>/gate-waivers.jsonl`，每行一个 JSON 对象，字段固定为：`at`（ISO8601 带时区）、`gate`、`kind`、`via`、`authorized`（布尔）、`sid`（取环境变量 `ZCODE_SESSION_ID` / `CLAUDE_SESSION_ID`，没有则空串）、`task_id`（计划目录名）。
- `authorized` 的判定：计划目录下有 `plan-state.json` 且其 `decisions[]` 任一条的 `decision` 或 `rationale` 文本包含 `via` 里的变量名/参数名（如 `RESEARCH_FOOTING_SKIP`）时为 true，否则 false。判定用 `jq`；没有 jq 时记为 false 并在 stderr 打一行 WARN。
- 语义：永不阻断调用方（任何失败 rc=0）；计划目录不存在或不可写时静默放弃并在 stderr 打一行 WARN；同一 `gate+kind+via` 在同一计划内重复出现时仍逐次追加（保留次数信息）。
- `summary` 输出：首行 `[waiver] 豁免/降级/放行 共 N 项（未授权 M 项）`，随后每条一行 `[waiver] <at> <gate> <kind> via=<via> authorized=<true|false>`；无记录时首行为 `共 0 项`。
- 依赖：bash + jq（可选）。`set -euo pipefail`；不得依赖 Python/Node。

### C-2 留痕调用点（机械替换，口径一致）
- `check-decision-evidence.sh`：`DECISION_GATE_SKIP=1`、`DECISION_GATE_FORCE_PLANS=1`、legacy 截止 SKIP。
- `check-availability-claims.sh`：`AVAIL_GATE_SKIP=1`、`AVAIL_GATE_FORCE_PLANS=1`、legacy 截止 SKIP。
- `check-tier-consistency.sh`、`check-plan-dispatch.sh`、`check-plan-audit-gate.sh`：`TASK_PLANNER_*_ENFORCE=off` 生效分支、rc=2 放行分支（kind=FAILOPEN）。
- 以上各脚本拿不到计划目录时（例如从环境变量推不出 plan-dir）跳过留痕，不报错。
- `check-complete.sh`：每个"门脚本缺失 / rc=2 / 未知 rc → 放行"分支记一行 kind=FAILOPEN（via 写明是哪个门、哪种情形）。上列十余处逐一处理，不得漏；处理完用 `grep -n "fail-open" skills/task-planner/scripts/check-complete.sh` 自查，每个命中行附近要么有 `waiver_record` 调用，要么在回报里说明为何不需要。

### C-3 `check-complete.sh`：收尾汇总 + 关键门缺失改为失败
- 在脚本最终判定（最终 PASS / COMPLETE 输出）之前，调用 `waiver-log.sh summary`，把汇总行与逐条清单原样输出到 stderr；未授权项数 > 0 时追加一行 `[waiver] WARN 存在未授权豁免`。
- 关键门脚本缺失改为失败（exit 1，文案写明缺哪个脚本、提示重新部署）：AVAILABILITY-CLAIM、DECISION-EVIDENCE、RESEARCH-FOOTING、STATE-CONSISTENCY、VC-NONVACUOUS、RVC-COVERAGE、SPEC-GATE 七处的"脚本缺失"分支。rc=2（输入异常）仍放行，但必须留痕（C-2）。
- 既有 selftest 若依赖"脚本缺失 → 放行"（例如只把 `check-complete.sh` 单个文件拷进临时目录跑），修其夹具为同时拷贝所需门脚本，不得回退语义。

### C-4 接上两个无人调用的脚本
- 先读懂 `check-gate-degraded.sh` 与 `check-verdict.sh` 各自判定什么（读头注与主体）。
- `check-gate-degraded.sh`：接入 `check-complete.sh`（在 C-3 的豁免汇总之前调用；rc=1 → 终验 FAIL）。
- `check-verdict.sh`：若它校验的是审计/裁决记录格式，接入 `check-complete.sh` 对应的审计段；若读完仍判断不出它该接在哪，**不要删除、不要硬接**，在回报里写明它的判定对象与你的判断依据，交主进程决定。

### C-5 已知缺陷 I6 / I9 / I2 —— 先复现，复现不了就不改
- I6：`check-availability-claims.sh:124-156` 用词表扫描 progress/findings/delivery-summary，疑似把缺陷描述文字误判为"能力不可用"断言。复现方法：拿 `plans/task-tpi-real-task-002-20261202/`（主仓路径 `/mnt/data/dev/task-planner-skill/plans/task-tpi-real-task-002-20261202`，只读）作输入运行该门，看是否因缺陷描述行而 FAIL。复现后修法：扫描面排除缺陷登记段（如 `[issue`/`I\d+`/Error Log 段的行），并在回报里贴出修复前后的判定差异。
- I9：`git-baseline.sh` 把本计划目录下簿记文件的 render 变动当成需要处置的代码变动。复现方法：临时计划目录 + 临时 git 仓，`git-baseline.sh checkpoint` → `planctl render` → `git-baseline.sh diff`。复现后修法：diff 把本计划自身目录（且不在 scope 内）的文件归类为簿记、自动豁免并在报告里列出。
- I2：`init-session.sh:1253-1317` / `lane-detect.sh` 的回退按全仓脏状态判 lane。复现后修法：计划 scope 已声明时，回退只看 scope 路径的脏状态。
- 三项各自的复现结果（能/不能）必须如实写进回报；不能复现的保持代码不动。

### C-6 两处入口悬空引用
- `skills/verification-gate/SKILL.md:71`：`<skill>/scripts/check-spec-baseline.sh` 实际在 `skills/task-planner/scripts/`，改成正确路径（`../task-planner/scripts/check-spec-baseline.sh`，与本文件其它跨技能引用的写法保持一致）。
- `skills/longform-continuity/SKILL.md:68`：`templates/variant/longform-continuity-type.md` 实际在 `skills/task-planner/templates/variant/`，改成完整路径。
- 两处都只改路径，不动其它文字。

### C-7 自测 `selftest-waiver-log.sh`
行为级断言：① record 后文件追加一行且字段齐全；② `authorized` 在 decisions 含/不含变量名时分别为 true/false；③ plan-dir 不存在时 rc=0 且不产生文件；④ summary 输出计数正确；⑤ `check-complete.sh` 在豁免账本有未授权项时输出 `[waiver] WARN 存在未授权豁免`；⑥ 七处关键门脚本缺失时 `check-complete.sh` rc=1（至少对 RESEARCH-FOOTING 一处做实弹断言）。

### 回归
- 动手前先跑与改动相关的自测取基线：`grep -l "check-complete.sh\|check-decision-evidence\|check-availability-claims\|check-gate-degraded\|check-verdict\|check-tier-consistency\|check-plan-dispatch\|check-plan-audit-gate\|git-baseline" skills/task-planner/scripts/selftest-*.sh` 列出的全部脚本。
- 改完后再跑，新增失败必须修到与基线一致。
- `bash -n` 所有改过的 .sh。

## 回报格式
- 每个任务（C-1…C-7）：改了哪些文件的哪些函数/分支，一行说明；C-2 逐处列出留痕调用点的行号。
- I6/I9/I2：各自"能复现/不能复现"的原始输出，修了什么。
- `check-verdict.sh` 的判定对象与接线结论。
- 新自测各断言的实际结果；相关自测基线与改后对比（逐脚本）。
- 未能完成或发现规格有误的项：停下并写明原文依据（path:line + 原文），不要自行变通。
- `git -C <工作树> status --short` 与 `git -C <工作树> diff --stat` 的输出。
