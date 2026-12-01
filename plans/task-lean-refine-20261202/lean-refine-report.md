# Lean Refine 报告 — task-lean-refine-20261202

> 本任务自身的收尾精简（Rule 124 dogfood）。执行时点：P3 收尾、合并回 master 前。
> 范围：本任务在 worktree `wt/task-lean-refine-20261202` 的改动（新技能 + 接线 + 示例 + 守护）。

## 1. 摘要

| 指标 | before | after | 变化 |
|---|---|---|---|
| 技能数（`ls skills/*/SKILL.md`） | 22 | 23 | +1（lean-refine） |
| 规则数（part05 最大编号） | 123 | 124 | +1（Rule 124） |
| 新增文件 | — | 9（技能 4 + 示例 6 + selftest 1，含 demo before/after） | +9 |
| 删除既有文件 | — | 0 | 0 |
| 既有规则/条款语义改写 | — | 0（part05 仅追加 Rule 124） | 0 |
| 测试断言强度削弱 | — | 0（仅纪元字面 123→124 同步） | 0 |

## 2. 候选清单

| ID | 类别 | 位置 | 证据 | 处置 | 理由 |
|---|---|---|---|---|---|
| C1 | D4 双源真相 | 收尾清理表同时存在于 `planctl.py:3087`（render 权威）与 `templates/task_plan.md:477`（init 骨架） | 两处同表；render 从代码生成，模板仅 init 用 | KEEP | 合成单一源需改渲染器从模板读取，超出「不降低已有实现」范围；已用同一行文本保持口径一致 |
| C2 | D5 文档重复 | `SKILL.md` 纪元字面 3 处（:56/:57/:86） | `selftest-enumerate-first.sh` EN-06 要求 ≥3 处 | KEEP | 字面是机器断言锚点，合并会破坏守护 |
| C3 | D5 文档分层 | `lean-refine/SKILL.md` 工作流表 与 `references/protocol.md` 细则表 | 前者速查、后者操作细则，非同一事实两次声明 | KEEP | 分层文档（入口/细则）符合 Rule 116 惰性加载；不算冗余实现 |
| C4 | D1 重复实现 | — | 新增代码无重复逻辑；demo 中 D1 已示范合并 | 无候选 | — |
| C5 | D2 死代码 | — | 新增文件均被 SKILL.md/selftest 引用；demo before 中的死函数已删除 | 无候选 | — |
| C6 | D6 依赖 | — | 未新增第三方依赖/配置键 | 无候选 | 零新 config 键 |

## 3. 等价证据

- **等价证据 E1（行为输出）**：`planctl render` 输出仅新增收尾表一行（`git diff a7e8b605 -- skills/task-planner/scripts/planctl.py` 显示单行新增，无既有行改动）；demo `before/run.sh` 与 `after/run.sh` 输出 diff 为空。
- **等价证据 E2（接口面）**：`planctl.py` 子命令/参数零变化（未新增子命令）；既有 Rule 1-123 文本零改动（`critical-rules-part05.md` 仅文件尾追加 Rule 124）；技能接口为新增，未删除/改名任何既有技能。
- **等价证据 E3（引用完整性）**：`selftest-lean-refine.sh` 12/12 PASS（含引用/路由/模板/纪元一致性）；`bash -n skills/task-planner/scripts/*.sh` 与 `python3 -m py_compile planctl.py` 通过；`grep -rn '1-123' skills/` 无残留；合并 master 后全量 selftest `Total: 136 PASS=136 FAIL=0`。

## 4. 保留项（防「精简=删功能」）

| 保留项 | 原因 |
|---|---|
| 既有 Rule 1-123 全文 | 规则语义是契约面，禁止以「统一表述」改写（Rule 122.7） |
| `selftest-enumerate-first.sh` EN-06 的「≥3 处」断言 | 断言强度属验收面，不因精简降低 |
| 模板与 renderer 的两处收尾表 | 见 C1，合成属架构改动，登记 KEEP |
| demo 的 `set -euo pipefail` 与 FAIL 兜底分支 | 错误曝光与保守失败语义 |

## 5. 回滚方式

`git revert <merge-commit>` 整体回滚；worktree 内可 `git checkout a7e8b605 -- .` 回到基线。无数据/配置副作用。

## 6. 未处置（DEFER）

| ID | 位置 | 原因 |
|---|---|---|
| DEF-1 | 收尾表单一源化（planctl 从模板读表） | 架构改动，需单独任务评估，避免本次扩大范围 |
| DEF-2 | 全量 selftest 基线对比 | 已闭环：合并 master 后 `Total: 136 PASS=136 FAIL=0`（首轮 3 个 registry 级联失败已修，见 E1） |
