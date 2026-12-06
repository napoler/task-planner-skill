# S2 检查点 — general-coder（task-contract-writer-split-20261207）

- 时间: 2026-12-07
- 分支: wt/task-contract-writer-split-20261207（worktree: tmp/worktrees/task-contract-writer-split-20261207）
- S-unit: S2「planctl 入口校验下沉」——data 型格式契约经 entry_check 在 planctl add/set 入口校验，拒收报错内嵌 good 示例；通道通用不特判契约 id。

## 改动面（worktree 内 3 文件，+239/-5）
- skills/task-planner/scripts/lib/planctl_entry_check.py（新，210 行）：读 spec/format-contracts.json，过滤 writer=="data" 且有 entry_check 的契约；按 (section,field) 跑 pattern；OE-2 单行拒收文案（含契约 id、入口正则、值级 good 示例）。
- skills/task-planner/scripts/planctl.py（+21/-0）：① import 接线；② cmd_add 在 normalize_entry 后、任何 doc 改动前校验「本次显式供值字段」（payload 键 + FIELD_ALIASES 归一键）；③ cmd_set 条目字段路径在 hit[1][field] 赋值前校验单值。
- skills/task-planner/scripts/selftest-template-json.sh（+8/-5）：TJ-08 夹具 id SU-PASS/SU-RUN/SU-DEF → S1/S2/S3（旧 id 被新入口契约拒收，属 S2 行为变更导致的既有用例假红，非用例语义改动）。

## 边界遵守
- 只改 worktree；未改主仓受管路径/其他 worktree/部署位；无网络。
- 未改 spec-contract.py（S3 面，本工作树内另有并发修改）、format-contracts.json（S1 面）、SKILL.md / install-stub.sh。
- 形态正则只校形态不校上限：granularity=3f/60l/10min 实跑 rc=0（超限提示仍归既有门）。
- 无 entry_check 分节零行为：findings add rc=0（同夹具实测）。
- 模块错误面：契约源缺失=stderr 一行可见告警后放行（非静默）；JSON 损坏/entry_check 缺 pattern/非法正则=ValueError → planctl rc=1（fail-closed，不吞错）。
- 拒收文案直接 print stderr 后 return 1（不经 PlanctlError，避免 main 再拼 "planctl: " 成双前缀），与 OE-2 模板形态一致。

## 自测（VC2 实测协议 + 边界，全通过）
- py_compile planctl.py + lib/planctl_entry_check.py → OK；planctl --help → OK。
- 临时 plan-dir（planctl init, l0-lite/L0）实喂：
  - add s_units id=SU1 → rc=1；stderr 1 行，含 "S1" 与 "s-unit-row"；state 无 SU1 落盘。
  - add s_units id=S1（含 executor/granularity/duration 合法值）→ rc=0；state s_units=["S1"]。
  - add findings → rc=0（无契约分节行为不变）。
- set 路径同口径：id→SU1 rc=1 且 state 仍 S1；executor="-" rc=1；duration="2h" rc=1；granularity="3f/60l/10min" rc=0（只校形态）。
- 模块单测 tmp/entrycheck-test/unit_entry_check.py（A 缺失源告警/B 损坏源 raise/C 缺 pattern raise/D fields 过滤/E findings noop/F 单行性）→ 8/8 PASS。
- 既有回归（worktree 内实跑）：selftest-template-json 39/0、selftest-planctl-query 8/0、selftest-planctl-shim 15/0、selftest-render-output-example 12/0、selftest-state-consistency 5/0、selftest-verdict-tristate 4/0、selftest-four-file-dataflow 18/0、selftest-active-plan 29/0。
- 已知非本单元 FAIL：selftest-planctl-chokepoints T04（master 版与当前版同夹具 rc 均=1，期望 0；两侧一致=环境/既有问题，非本次改动）；selftest-format-contract FC-01/FC-02（JSON 已更新未 sync，SKILL.md/install-stub.sh 嵌入段 sha 失配——S3 待交付面）。

## 遗留风险
1. planctl update（整条替换）与顶层 set 不在 R2 范围，未接线入口校验——write 路径仍可绕过（须后续任务或 S 面确认）。
2. 契约源在旧部署位缺失时仅告警放行（可见但不阻断），部署同步依赖 install.sh 的整目录 rsync（spec/ 已被覆盖，VC5 对账面）。
3. 本工作树内 spec-contract.py 正被 S3 并发修改；本单元自测均只读/新建 tmp 夹具，未触碰 S3 面。
