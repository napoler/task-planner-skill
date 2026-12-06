# CR-r2 复核报告 — task-contract-writer-split-20261207（增量复核，worktree wt/task-contract-writer-split-20261207）
复核点: ①CR-r1 2B+2M 闭合（含 B-2 合并后 spec-contract 语义） ②M-1 advisory WARN ③M-2 fullmatch 新负例 ④合并统一质量（diff master 全景） ⑤新问题
基线: `git merge-base master HEAD == master 11122e06`（已合入 master）；HEAD=7dec00e3。全部在 worktree 内只读执行，selftest 仅写 tmp/ 忽略区。
总计: 0 (C 0 / I 0 / M 0)；附带 2 项 NIT（非阻塞）+ 1 项非发现性观察（m-5 残余根因已定位，未重复报）

---

## 复核点 1 — CR-r1 的 2 BLOCKER + 2 MAJOR 闭合（逐条对 5-critic.md）

### [B-1] CLOSED — 既有 planctl 回归夹具已迁移，22/22 复现
- 证据(代码): `skills/task-planner/scripts/selftest-planctl.py:414-419` 夹具改为 `duration "10min"`、`granularity "1f/30l/10min"`，并含 CR-r1 B-1 注释。
- 证据(实跑): `python3 skills/task-planner/scripts/selftest-planctl.py` → `TOTAL 22 PASS 22 FAIL 0`（rc=0）。CR-r1 记录的 21/22 已消除。
- 判定: 闭合。

### [B-2] CLOSED — 已合入 master 并统一为「writer 分型 × digest/全表分层」
- 证据(合并态): `git merge-base master HEAD` = `11122e06`（master tip），即 worktree 已包含 master，三冲突文件解决后无残留（`grep -rn '^(<<<<<<<|=======|>>>>>>>)'` 零命中；`git status` 干净）。
- 证据(双模 render 无交叉污染):
  - digest=True（加载面）：`spec-contract.py:155-183`，`render --root` 输出无任何 `^|` 表格行（实测 grep 计数 0），含「禁手写」禁令行，三型分区齐备。
  - digest=False（references 全表）：`spec-contract.py:184-199`，`render --full` 实测 17 行表格、`esc()` 保留（`\|` 转义计数 5 行无误伤）。
  - 两分支由 `digest` 单一参数互斥选择，无共享可污染状态。
- 证据(全表归位/未漂移): `git diff master -- references/format-contracts-full.md` 为空 → 该 `digest=False` 全表产物与 master 逐字节一致；`render_full_doc`（:266-279）+ `check` 第5项精确整文档比对（:399-408）保留，`references` 生成未丢。
- 证据(5/5 与瘦身面并闸): `check()`（:409-424）先 `problems.extend(slim_problems)` 再 `if problems: return 3` → 瘦身面为硬闸；成功时打印既有消费口 `5/5`（:421）+ 独立「瘦身面 PASS」行（:422）。`selftest-format-contract.sh` FC-01 断言 `5/5` 兼容（6/6 PASS）。
- 证据(fc selftest 兼容): `selftest-format-contract.sh` → `Total: 6 PASS=6 FAIL=0`（FC-01 5/5 / FC-02 sha 篡改 rc3 / …）。
- 证据(实跑): `spec-contract.py check` → rc=0「5/5 一致」+「瘦身面 PASS（区块 1957B ≤ 2000B）」；`render` 全块 1957B。
- 证据(负例闸有效, tmp 副本): ①追加伪造行到 references → rc=3「与 render 全表不一致」；②向 SKILL 嵌入段注入表格行（不改 sha）→ rc=3「sha 不匹配 + 正文不一致」；③JSON 加长要求致区块 3224B 后 sync → rc=3「瘦身面: 区块 3224B 超上限 2000B」。三闸均真闸。
- 证据(修饰项落实): `DIGEST_IDS` 仅剩注释引用（无代码依赖）；`check_slim` 硬编码 `| S1 | 实施` 已删除，改为通用 `ln.lstrip().startswith("|")`（:312-315）；`esc()` 回植于全表分支（:190-191）；`sync` 生成头注释改名「加载期格式契约」（:236）。SKILL 嵌入段正文 == install-stub SPEC_BLOCK 正文（均 1231 字符，sha=5b7f36，逐字节 True）。
- 证据(幂等): 连续 `sync` 两次后 `git status` 仍为空；区块 sha 仍 5b7f36。
- 判定: 闭合。master 侧功能（references 全表生成 / `--full` flag / 幂等）在 `git diff master` 中无删除，`main()` 与 master 一致（未出现在 diff）。

### [M-1] CLOSED — advisory 只 WARN 放行，hard 仍拒收，无 hard 误降级
见复核点 2。

### [M-2] CLOSED — fullmatch + 排纯空白，无新绕过
见复核点 3。

---

## 复核点 2 — M-1 advisory WARN 语义
- 代码: `planctl_entry_check.py:241-243` 仅 `tier=="advisory"` 命中不匹配时 `print(build_warn_line(...), file=sys.stderr)` 后 `continue`（放行）；其余走 `build_reject_line` 返回（rc1）。`WARN_PREFIX`(:49)=`[planctl] WARN 入口校验提示（不阻断）: `。
- 实跑(add 通道): `add s_units {"id":"S2","duration":"2h"}` → rc=0，stderr 含 `WARN 入口校验提示（不阻断）: s_units.duration=2h 不匹配契约 s-unit-duration-format…`；S5(`duration="10min\n"`) 同 rc=0 并落盘。
- 实跑(set 通道): `set duration=2h` → rc=0 + stderr WARN（与 add 同口径）。
- hard 未降级(实跑全 rc=1): `id=SU1`、`executor=" "/" - "/"\t"/"\n"/"-"`、`granularity="1f/60l/10min\n"/"bad"`、`goals.verify="检查没问题"/"　"(全角空格)` 全部 rc=1 硬拒。
- hard 优先于 advisory(实跑): 同 add 内 hard 坏值先于 advisory 命中 → `{"id":"S20","executor":"-","duration":"2h"}` rc=1 拒在 executor；`s_units` 段未被创建（拒收发生在写入前，无半成品）。
- 判定: 闭合；无 hard 误降级。

## 复核点 3 — M-2 fullmatch 加固与新负例
- 代码: `planctl_entry_check.py:238` `re.fullmatch(ec["pattern"], _as_text(value))`；executor pattern（`format-contracts.json:59`）=`^(?!\s*$)(?!\s*-\s*$).+`。
- 抽测新负例（均 rc=1，越出 CW-10/11 既有两例）:
  - `executor="\t"`（纯 tab）、`" - "`（空-空）、`"\n"`、`" \n "` → 拒；
  - `id=" S1"`（前导空格）、`"S1 "`（尾随空格）、`"S1\t"`（tab）→ 拒；
  - `granularity="1f/60l/10min\n"`（JSON `\n` 真换行）→ 拒；
  - `goals.verify="　"`（U+3000 全角空格，`\s` 覆盖）→ 拒。
- 反向(无误伤，均 rc=0): `executor="code-assistant(haiku-1)"`、`granularity="1f/60l/10min"`、`goals.verify="bash scripts/check-x.sh 且 rc=0"`（多词）、`vcs.command` 长管道。
- 判定: 闭合；未发现新绕过，未发现需求过度拒绝。

## 复核点 4 — 合并统一质量（`git diff master` 全景）
- 改动面 11 文件：SKILL.md / lib/install-stub.sh / scripts/lib/planctl_entry_check.py(新) / planctl.py / selftest-contract-writer-split.sh(新) / selftest-planctl.py / selftest-registry.tsv / selftest-template-json.sh / spec-contract.py / spec/format-contracts.json + `plans/.../.research-budget-side/sess….json`。全部落在本任务声明范围；sidecar 属仓库既有约定（`git ls-files 'plans/*/.research-budget-side/*'` 共 17 个同类，非新增违规）。
- 无冲突残留 / 无语义漂移 / 无误删 master 功能：references 全表未 diff；`--full` 与 `render/sync/check/list` `main()` 未出现在 diff；`esc/render_full_doc` 保留；`DIGEST_IDS` 无代码残留。
- 语法/自洽：`py_compile`(spec-contract/planctl_entry_check/planctl/selftest-planctl) OK；`bash -n`(selftest-contract-writer-split/install-stub/selftest-template-json) OK；JSON 可解析；无 `except: pass`（planctl_entry_check 仅两类异常均转 ValueError/可见）。
- 部署对账(VC5 旁证): `TASK_PLANNER_ROOT=$PWD/skills/task-planner bash lib/verify.sh` → `summary: 41 pass / 0 fail`。
- 回归: `run-selftests --only contract-writer-split` → PASS（13/13）；`selftest-template-json` 39/0；`selftest-planctl` 22/22；`selftest-format-contract` 6/6。
- 判定: 合并质量合格。

## 复核点 5 — 新问题
无新增 CRITICAL/IMPORTANT/MAJOR。仅 2 项 NIT（非阻塞，可随手）：

**[💬NIT]** `skills/task-planner/scripts/spec-contract.py:421` — 「5/5」计数把瘦身面并入第 2 项表述
- 原文: "check: 5/5 一致（JSON 自洽 / SKILL.md 嵌入段（含瘦身面附闸） / …）"
- 原因: 瘦身面实为独立硬闸（:409-412），字面仍并入第 2 项；已有注释（:418-420）与 FC-01 依赖「5/5」字面，属可接受权衡。
- 置信度: HIGH（非缺陷，仅表达）

**[💬NIT]** `skills/task-planner/scripts/lib/planctl_entry_check.py:49,170` — advisory WARN 复用「修值请重发 planctl add/set」尾注
- 原文: "修值请重发 planctl add/set"
- 原因: advisory 未阻断、值已落盘，提示「请重发」措辞与「不阻断」语义略有不协；不影响功能。
- 置信度: HIGH

## 非发现性观察（不计入分级，避免重复 m-5）
- task_plan.md:103 / verification.md:16 的 VC3 判据串显示为全角「｜ S1 ｜」，但 plan-state.json `vcs[2].criterion`/`command` 均为 ASCII `| S1 | 实施`。经实渲染复核：用当前 plan-state 重跑 `planctl render` 到 tmp 副本，VC3 行**仍**为全角 → 根因是 `skills/task-planner/scripts/lib/planctl_render.py:77-83` 表格单元格「半角 | → 全角 ｜」转义（防破列），**非派生视图陈旧**。故权威源已 ASCII、真机制闸 `selftest-contract-writer-split.sh:100-102` CW-04 用 ASCII grep 正确判别；此项即 m-5 残余，按主进程裁决不重复报、不阻塞。

---

## 负结果报告（检查了但未发现问题 / 已排除可能）
- 已读/核对文件：`spec-contract.py`（全量）、`lib/planctl_entry_check.py`（全量）、`planctl.py`（cmd_set/cmd_add 与 FIELD_ALIASES）、`spec/format-contracts.json`（19 契约）、`SKILL.md`、`lib/install-stub.sh`、`selftest-contract-writer-split.sh`、`selftest-planctl.py`、`selftest-template-json.sh`、`selftest-registry.tsv`、`references/format-contracts-full.md`、`lib/planctl_render.py`（转义逻辑）。
- 预期可能但未发现：①digest/full 交叉污染（无共享状态，实测互斥）；②全表 esc 丢失（`esc` 在位，`\|` 计数正常）；③advisory 掩盖 hard（hard 优先实测）；④fullmatch 过度拒绝合法多词值（正例均过）；⑤set 走别名绕过入口（FIELD_ALIASES 无 s_units/goals/vcs 条目，且 set 用原字段名，无绕过）；⑥合并冲突残留（零命中）。
- 已排除可能：task_plan/verification 派生视图陈旧假设 → 由 planctl_render.py 全角转义解释，非陈旧；research-budget sidecar 越界假设 → 仓库 17 个同类既有约定。
- 明确不评（按主进程裁决）：m-3（三 advisory render 契约 D3 登记口径）、m-5（计划面 VC3 全角，已定位为渲染转义残余）；`update/delete` 通道不受入口校验属 R2 声明范围外（CR-r1 F4 已披露）。

## 验证摘要
CR-r2 复核项 5/5 全部给出实跑或原文证据；闭合判定 4/4（B-1/B-2/M-1/M-2）；新发现 0 C/I/M，2 NIT（非阻塞）；每条结论均可复现（命令见各点）。

结论: **APPROVED**

---
status: done
acceptance: CR-r1 的 2 BLOCKER（B-1 夹具 22/22、B-2 master 合并统一）+ 2 MAJOR（M-1 advisory WARN/ M-2 fullmatch）逐条实测闭合；`git diff master` 全景无冲突残留/语义漂移/误删 master 功能；新发现 0 C/I/M（仅 2 NIT 非阻塞）
files: skills/task-planner/scripts/spec-contract.py, skills/task-planner/scripts/lib/planctl_entry_check.py, skills/task-planner/scripts/planctl.py, skills/task-planner/spec/format-contracts.json, skills/task-planner/SKILL.md, skills/task-planner/lib/install-stub.sh, skills/task-planner/scripts/selftest-contract-writer-split.sh, skills/task-planner/scripts/selftest-planctl.py, skills/task-planner/scripts/selftest-template-json.sh, skills/task-planner/scripts/selftest-registry.tsv, skills/task-planner/references/format-contracts-full.md, skills/task-planner/scripts/lib/planctl_render.py
evidence: check=rc0「5/5 一致」+「瘦身面 PASS 1957B≤2000B」；selftest-contract-writer-split 13/13；selftest-format-contract 6/6；selftest-planctl 22/22；selftest-template-json 39/0；verify.sh 41 pass/0 fail；render --full 17 表格行/esc 保留、digest 0 表格行；2x sync 幂等(git clean)+sha 5b7f36；SKILL 正文==stub 正文(1231 字符, byte-True)；tmp 负例闸(改 references→rc3 / 注入表格行→rc3 / 超限 3224B→rc3)；M-2 新增负例(tab/" - "/"\n"/" S1"/"S1 "/tab-id/granularity\n/全角空格)全 rc1、正例多词全 rc0；M-1 add/set advisory rc0+WARN、hard 全 rc1、hard 优先不落盘；merge-base==master 11122e06 无冲突残留
checkpoint: /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/7-critic.md
findings_written: /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/7-critic.md
blockers: none（0 C/I/M 未闭合；2 NIT 非阻塞；m-5 残余根因=planctl_render.py:77-83 全角转义，非陈旧、不重复报）
confidence: HIGH
