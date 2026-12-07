# Lean Refine Report — task-f4-m3-fix-20261207

## 摘要（前/后指标）
- 规模面：源码改动 3 文件，净 +89 行（planctl.py +13 / selftest +60 / format-contracts.json +16−14）。精简前后一致，无净增长。
- 复杂度面：F4 接线复用既有 `check_entry` 出口（零新校验器）；m-3 复用既有 writer=data + entry_check 结构（零新机制）。无重复实现、无死代码、无双源真相可清。

## 候选清单（D 类别 / 处置 / 证据 / 理由）
| 候选 | 处置 | 证据 | 理由 |
|---|---|---|---|
| F4 接线抽公共 helper（add/set/update 三处 check_entry 归一） | DEFER | planctl.py:893/921/1014 三处同构 | 跨 3 处重构超本任务范围（R2 精准改动），且会扩大 diff 面；保留现状 |
| 组4b/4c 断言合并参数化 | DEFER | selftest:170-229 | 六条断言各自可证伪、失败诊断独立，参数化会降低可读性；测试断言强度属功能面禁删 |
| 散文 pattern 字段保留兼容 | KEEP | format-contracts.json:206/224 | 顶层 pattern 与 entry_check.pattern 同形但消费面不同（门 grep vs 入口 re），非双源 |

## 等价证据（E1/E2/E3）
- **E1 行为输出**：`bash skills/task-planner/scripts/selftest-contract-writer-split.sh` 精简前后均 19/19 PASS（rc=0），含 CW-14/15/16/17/18/19；`python3 skills/task-planner/scripts/spec-contract.py check` 前后均 5/5 PASS，区块 1957B 不变。diff=0。
- **E2 接口面**：`planctl.py --help` 子命令集合不变；`format-contracts.json` 契约 id 集合不变（19→21 条中仅两条 writer/tier/pattern/entry_check 字段变，tier 仍 advisory）；无配置键/CLI 参数新增。diff=0。
- **E3 引用完整性**：`grep -r s-unit-input-files|s-unit-steps-count` 引用点与改前一致（enforced_by 锚 check-plan-dispatch.sh:295/341 未动）；selftest 组1/2/3/4 断言未删；无悬空引用。

## 保留项与理由
- 代码注释 Why 双层（S1/F4 接线理由、组4b/4c 守护说明）按 §九 保护，未精简。
- `output_examples` 三条实物（Rule 113.10 硬门）保留。

## 回滚方式
- `git revert` 本任务 3 个源码提交（planctl.py / selftest / format-contracts.json），或 `git restore --source=master~0 -- <3文件>`（worktree 内）。

## DEFER 清单
- 见候选清单两条 DEFER（跨处 helper 抽取、断言参数化）——均因超范围或属功能面，交后续任务裁决。
