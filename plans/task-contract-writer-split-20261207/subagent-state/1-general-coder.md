# S1 检查点 — general-coder（task-contract-writer-split-20261207）

- 时间: 2026-12-07
- 分支: wt/task-contract-writer-split-20261207（worktree: tmp/worktrees/task-contract-writer-split-20261207）
- S-unit: S1「契约分型落库」——format-contracts.json 19 条加 writer 分型 + data 型 entry_check；spec-contract.py load_contracts 扩展 writer 必填+枚举校验。

## 改动面（仅 worktree 两文件，+34/-0）
- skills/task-planner/spec/format-contracts.json (+26): 19 条 writer + 7 条 data entry_check。
- skills/task-planner/scripts/spec-contract.py (+8): load_contracts 追加 writer 必填+三枚举校验（fail 风格对齐 tier 校验）。

## 分型结果（依据设计卡 §4 三型语义 + OE-3 明确清单 + planctl_render.py 字段面核验）
- render=9: s-unit-table-header, goal-table-block-header, s-unit-input-files, s-unit-steps-count, mini-tier-conditions, rescue-chain-handoff, template-lineage-version, verdict-outcome-line, rvc-mapping-lines
- data=7: s-unit-row(s_units.id), s-unit-executor-column(s_units.executor), s-unit-granularity-triple(s_units.granularity), s-unit-duration-format(s_units.duration), goal-unit-id(goals.id), goal-verify-column(goals.verify), vc-verify-command-pair(vcs.command)
- agent-text=3: subagent-return-block, sync-cleanup-action, evidence-head-format

## 自测（全通过）
- py_compile spec-contract.py → OK
- jq: count=19 / all has(writer)=true / enum valid=true
- spec-contract.py list --root skills/task-planner → rc=0
- spec-contract.py check --root skills/task-planner → rc=0（4/4 一致，render 输出未变故 sha 仍匹配）
- NEG-1 剥离 contracts[0].writer → list rc=3 "契约 s-unit-row 缺 writer"
- NEG-2 writer=bogus → list rc=3 "契约 s-unit-table-header writer 非法: bogus"
- POS 全量副本 list rc=0
- 入口正则自测（脚本内）：7 条 data pattern 对 good 必过、对 bad(SU1/S-1/空/-/检查没问题 等)必拒

## 偏离提示与决策（dispatch 内联分型表曾提 render=4/data=12，与计划 OE-3 冲突）
以计划 OE-3（attest 权威）为准：OE-3 供值速查明确 6 条 data + duration=7；agent-text 明确 3 条；
OE-3 render 明确列 outcome 行/R-VC 映射/Handoff 表/template-lineage 头 → 归 render。input-files/steps-count 两条 advisory 计数契约因无单值入口正则（计数非正则可表达），归 render（render/门聚合提示，模型零供值）。

## 边界遵守
禁改 SKILL.md/install-stub.sh（S3 面，未动）；禁改 planctl.py（S2 面，未动）；未 bump version（bump 会改 render 头 sha 使 check 失配，属 S3 面）；未做网络调研。
