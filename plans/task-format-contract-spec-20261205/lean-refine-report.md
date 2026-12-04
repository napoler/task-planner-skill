# Lean Refine Report — format-contract (Rule 128)

- Date: 2026-12-05
- Scope (only): `skills/task-planner/scripts/spec-contract.py`, `skills/task-planner/scripts/check-spec-contract.sh`, `skills/task-planner/scripts/selftest-format-contract.sh`
- Out of scope: no semantic change to `spec/format-contracts.json`; no manual edit to SKILL.md/install-stub.sh embed sections (sync is the only writer).

## Baseline (before edits, captured)

- `python3 skills/task-planner/scripts/spec-contract.py sync` => `[spec-contract] sync 完成: SKILL.md + lib/install-stub.sh（v=2 sha=177d76）` (rc=0)
- `python3 skills/task-planner/scripts/spec-contract.py check` => `[spec-contract] check: 4/4 一致（JSON 自洽 / SKILL.md 嵌入段 / install-stub.sh SPEC_BLOCK+3 拼装 / enforced_by 门锚在位）` (rc=0)
- `bash skills/task-planner/scripts/selftest-format-contract.sh` => `Total: 6 PASS=6 FAIL=0` (rc=0)

## E1 — 行为/输出（改动前后对比）

| 命令 | 改动前 | 改动后 | 判定 |
|------|--------|--------|------|
| `python3 skills/task-planner/scripts/spec-contract.py sync` | rc=0, `[spec-contract] sync 完成: SKILL.md + lib/install-stub.sh（v=2 sha=177d76）` | rc=0, 同字面输出（v=2 sha=177d76） | 一致 |
| `python3 skills/task-planner/scripts/spec-contract.py check` | rc=0, `[spec-contract] check: 4/4 一致（JSON 自洽 / SKILL.md 嵌入段 / install-stub.sh SPEC_BLOCK+3 拼装 / enforced_by 门锚在位）` | rc=0, 同字面输出 | 一致 |
| `bash skills/task-planner/scripts/selftest-format-contract.sh` | `FC-01..FC-06 PASS`, `Total: 6 PASS=6 FAIL=0`, rc=0 | `FC-01..FC-06 PASS`, `Total: 6 PASS=6 FAIL=0`, rc=0 | 一致 |

结论：行为/输出字面量零变化（含 `[spec-contract]` 前缀、`4/4` 锚、PASS/FAIL 文案、6/6 总计）。

## E2 — 接口面（CLI 参数与输出锚零变化证明）

- `spec-contract.py` argparse 接口未改：位置参数 `cmd` choices=`[render, sync, check, list]`；`--root`（default=脚本上级目录）；`--tier` choices=`[hard, advisory, all]` default=`hard`。代码证据：`spec-contract.py:229-233`（未触碰）。
- 输出锚未改：`[spec-contract]` 前缀（err/fail/sync/check）、`4/4` 文案、`FAIL ...`/`PASS` 由 selftest 持有且未改文案。
- 嵌入段锚未改：`BEGIN_MARK`/`END_MARK`/`SKILL_ANCHOR`/`STUB_DEF_ANCHOR`/`STUB_ASSEMBLE_LINE` 常量原样（`spec-contract.py:22-33`）。
- `check-spec-contract.sh` 未改（diff 为空）；接口仍为 `exec python3 "$SCRIPT_DIR/spec-contract.py" check "$@"`。

## E3 — 引用完整性（被删代码无引用者证明）

执行的反查（在 3 个目标文件范围内）：

```bash
grep -nE '\$JSON\b|\$\{JSON\}|good_rc|\$CHECK_SH\b|\$\{CHECK_SH\}' \
  skills/task-planner/scripts/spec-contract.py \
  skills/task-planner/scripts/check-spec-contract.sh \
  skills/task-planner/scripts/selftest-format-contract.sh
# 结果：仅命中 selftest-format-contract.sh:45 注释中的“JSON”字样（自然语言，非变量引用）；无 $JSON/${JSON}/good_rc/$CHECK_SH/${CHECK_SH} 变量引用。
```

被删项性质：
- `JSON`（selftest）：赋值后无任何读取；删除不影响执行。
- `CHECK_SH`（selftest）：赋值后无任何读取；删除不影响执行。
- `good_rc`（selftest）：赋值后无任何读取；断言依据是 `grep -q '缺 S-unit 表或数据行'` 输出而非 rc；删除不影响断言语义。
- `mm` / `body2`（spec-contract.py check）：仅 block 内局部变量，被合并为复用 `expect_sha`（由已计算的 `expect_body` 派生）后不再需要；无外部引用。

## 已执行精简（本次实际执行）

> 注：工作树 `git diff` 中还包含 `spec-contract.py` 的 `atomic_write` chmod/docstring hunk（保留原执行位修复）。该 hunk 在本次读取前已存在于工作树（非本次 lean-refine 所做），本次未修改/未回滚；下表与“本次精简”仅计入我实际执行的 2 项。

| # | 文件 | 位置 | 类型 | 改动 | 风险/行为 |
|---|------|------|------|------|-----------|
| L1 | `selftest-format-contract.sh` | L16-22 / L118-125 | 死代码（赋值未读） | 删除未使用变量 `JSON`、`CHECK_SH`、`good_rc`；`good_rc` 捕获改为 `|| true`（保留非零不致误伤的语义，且原断言本就不看 rc） | 无行为变化；断言仍以 grep 输出判定 |
| L2 | `spec-contract.py` | `check()` L156-190 | 重复计算/冗余局部变量 | 将 stub sha 校验复用已计算的 `expect_body` 派生 `expect_sha`；删除一次性 `body2`/`mm` 与重复 regex | 无行为变化；同一正文 sha 比较，输出字面量不变 |

Diff 统计（本次精简相关，3 目标文件合计）：
- `skills/task-planner/scripts/spec-contract.py`：+2 / -4（L2；另有预存 atomic_write hunk +9/-1 未计入本次精简决策）
- `skills/task-planner/scripts/selftest-format-contract.sh`：+1 / -4（L1）
- `skills/task-planner/scripts/check-spec-contract.sh`：0（无改动）
- 本次精简净变更（L1+L2）：2 files changed, 3 insertions(+), 8 deletions(-)

## 登记不执行建议（未改动）

| # | 文件 | 建议 | 原因（不执行） |
|---|------|------|----------------|
| S1 | `spec-contract.py` | `check()` 中 SKILL 与 stub 的“提取 body→算 sha→比对→报错”结构重复，可抽小 helper | 超出 ≤5 行小步范畴，属于结构重构；当前重复度可接受且可读性清楚 |
| S2 | `spec-contract.py` | `sync()` 的 SKILL/stub 两段替换也有相似切片模式 | 同 S1，抽象会引入间接层，收益小于风险 |
| S3 | `spec-contract.py` | `--tier advisory` 与 `all` 在 `render_block` 过滤上实际等价（advisory 分支不会过滤掉 hard） | 语义/行为边界可能被外部依赖，改动非“无行为变化”；仅记录 |
| S4 | `selftest-format-contract.sh` | FC-03/FC-04 临时 plan fixture 样板重复，可提取 helper | >5 行且会改变测试结构/可读性；当前 2 处重复可接受 |
| S5 | `selftest-format-contract.sh` | `check()` 使用 `eval "$1"` | 本仓 selftest 既有惯例；替换会扩大改动面且非本次目标 |
| S6 | `spec-contract.py` | `load_contracts()` 每次从磁盘读 JSON；check/sync 内可复用 | 已是当前最清晰路径；缓存引入状态/顺序心智负担，收益极小 |

## 验证链（最终）

按要求顺序全部通过：

1. `python3 -m py_compile skills/task-planner/scripts/spec-contract.py` => `PY_COMPILE=OK` (rc=0)
2. `python3 skills/task-planner/scripts/spec-contract.py sync` => `[spec-contract] sync 完成: SKILL.md + lib/install-stub.sh（v=2 sha=177d76）` (rc=0)
3. `python3 skills/task-planner/scripts/spec-contract.py check` => `[spec-contract] check: 4/4 一致（JSON 自洽 / SKILL.md 嵌入段 / install-stub.sh SPEC_BLOCK+3 拼装 / enforced_by 门锚在位）` (rc=0)
4. `bash skills/task-planner/scripts/selftest-format-contract.sh` => `Total: 6 PASS=6 FAIL=0` (rc=0)

最终输出末 5 行（selftest）：

```
FC-05 PASS SKILL.md 含 SPEC-INLINE:BEGIN 且位于前 60 行内(实际第 13 行)
FC-06 PASS install-stub.sh 含 SPEC_BLOCK 定义(1) 且恰 3 处拼装引用(3)
Total: 6 PASS=6 FAIL=0
===
EXIT:0
```
