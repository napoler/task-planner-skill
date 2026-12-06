# S3 检查点 — general-coder（task-contract-writer-split-20261207）

- 时间: 2026-12-07
- 分支: wt/task-contract-writer-split-20261207（worktree: tmp/worktrees/task-contract-writer-split-20261207）
- S-unit: S3「分流渲染与加载瘦身」——spec-contract render/sync/check 按 writer 分型输出，SPEC-INLINE 瘦身落地两处嵌入段（源 SKILL.md + lib/install-stub.sh）。

## 改动面（仅 worktree 三文件）
- skills/task-planner/scripts/spec-contract.py（+156/-23）
  - render_block 重写：按 writer 分流（data→值级供值速查 / agent-text→正反例保留+scope 消费时机 / render→契约名摘要+聚合禁令，不出行级正反例），移除表格渲染与 esc()。
  - 新增 value_hint()：取 entry_check.message 作单一事实源，裁尾部反例枚举「，拒绝 …」与「（契约 …）」括注，正例值已在正文则去冗余。
  - 新增 agent_example()：多行正例（回执块 8 行）压成「字段清单（如 status: done）」，保留字段可学性、去掉行级块。
  - 新增 check_slim() 并入 check()：区块 ≤2000B / 无表格行（行级正反例）/ 无「| S1 | 实施」/ 三型分区齐备 / agent-text 正反例保留 / render 型 good·bad 不得回流出区块。
  - check 输出保持「4/4 一致」行（既有消费口 selftest-format-contract.sh FC-01 与 check-spec-contract.sh 头注），瘦身面独立成行「瘦身面 PASS（…）」。
  - sync 新增单引号 fail-closed 守卫（防新契约把 SPEC_BLOCK='…' 壳撑破，原行为=静默写坏 shell）。
- skills/task-planner/SKILL.md（+15/-34，sync 产物）
- skills/task-planner/lib/install-stub.sh（+15/-34，sync 产物；SPEC_BLOCK 段 + 3 处 ${SPEC_BLOCK} 拼装引用保持）

## 自测（全部实跑，rc 实录）
- `python3 -m py_compile skills/task-planner/scripts/spec-contract.py` → rc=0
- `python3 skills/task-planner/scripts/spec-contract.py sync --root skills/task-planner` → rc=0，输出 `v=3 sha=fc86d6`
- `awk '/SPEC-INLINE:BEGIN/,/SPEC-INLINE:END/' skills/task-planner/SKILL.md | wc -c` → 1992（≤2000）
- `grep -cF '| S1 | 实施' skills/task-planner/SKILL.md` → 0 命中（rc=1）；`grep -cF 'SU1'` → 0（rc=1）
- `grep -cF '禁手写' skills/task-planner/SKILL.md` → 1
- `python3 skills/task-planner/scripts/spec-contract.py check --root skills/task-planner` → rc=0，两行：`check: 4/4 一致…` + `瘦身面 PASS（区块 1992B ≤ 2000B / 无行级正反例 / 三型分区齐备 / agent-text 正反例保留）`
- `bash -n skills/task-planner/lib/install-stub.sh` → rc=0；stub 内 `SPEC-INLINE:BEGIN v=3 sha=fc86d6` 与 3 处拼装引用在位
- sync 二次运行 → SKILL.md/install-stub.sh `diff -q` 无差异（幂等）；stub 权限 775 保持
- `bash skills/task-planner/scripts/selftest-format-contract.sh` → 6 PASS / 0 FAIL，rc=0（FC-02 负例后已自恢复，恢复后 check rc=0）
- check_slim 负例回放（/tmp 内 import 模块调用，不改仓）：
  - tier=all 全量（19 条）→ 2087B 触发「超上限」FAIL
  - 注入表格行 `| S1 | 实施 | x |` → 触发「表格行」+「| S1 | 实施」FAIL
  - 抽掉 agent-text 正例 → 触发「subagent-return-block 正反例未保留」FAIL
  - 注入 render 型 good 行 → 触发「行级正反例仍出现在区块」FAIL（同时超限）
  - 断言打印 `ALL NEGATIVE TESTS PASS`
- SKILL.md 全文件 15919B（S87 入口 20000B 硬门下，原 19614B）

## 关键口径
- 分型统计（当前 v=3）：render=9 / data=7 / agent-text=3；hard tier 进区块 = data 6（不含 advisory s-unit-duration-format）+ agent-text 3 + render 6（advisory input-files/steps-count/mini-tier 不进 hard 面）。
- 体积预算 1992/2000（余 8B）：新增契约或加长 message 会令 check 失败——属设计意图（强制显式瘦身），非缺陷。
- 未改 format-contracts.json（S1 面）、未改 planctl.py / lib/planctl_entry_check.py（S2 面）；未动 templates/、门脚本正则、部署位；无网络操作。

## 工作树现状（非本单元）
`git status --short` 另见 S2/并行单元未提交改动：skills/task-planner/scripts/planctl.py、skills/task-planner/scripts/lib/planctl_entry_check.py、skills/task-planner/scripts/selftest-template-json.sh —— 本单元未触碰。

## 遗留风险
1. 余量 8B 偏薄：后续契约增补需同步做瘦身（check 会 fail-closed，不会静默回涨）。
2. check 输出仍打印「4/4」（既有消费口兼容），瘦身面为独立行——阅读者需按两行理解，已在代码注释说明。
3. render 型契约在区块只留 id 清单（hard 6 条），advisory 3 条仅 `--tier all` 渲染；模型按设计零教学，查 `python3 scripts/spec-contract.py list`。
