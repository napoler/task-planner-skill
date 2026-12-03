# Lean-Refine 报告 — task-read-delegation-20261203

## 摘要（前/后指标）

| 指标 | 前 | 后 |
|---|---|---|
| 主进程读取阈值落点 | 4 处硬编码（`critical-rules-cost.md:16`、`cost-control.md:34`、`dispatch-part04.md:56`、`plan-resume/SKILL.md:47`） | 1 处单源（`task-dispatch/SKILL.md §子代理路由与模型分级`）+ 判定式 1 处（Rule 13.1） |
| 悬空指针 | 1 处（Rule 13 指向不存在的 SKILL 章节） | 0（章节已落地，8 处引用全部可解析） |
| 静态守护 | 无 | `selftest-read-delegation.sh`（23 断言） |
| 改动面 | — | 9 文件 / 130 行（含新增脚本 79 行） |

结论：**净复杂度下降**——删除 4 处重复阈值与 1 处悬空指针，新增 1 个单源章节与 1 个守护脚本。

## 候选清单（D1–D8）

| 类别 | 位置 | 处置 | 证据/理由 |
|---|---|---|---|
| D-双源真相（阈值） | 见上表 4 处 | **已在本次改动中消除** | 4 处旧阈值改为引用 Rule 13.1；负断言 RD-06/07/08 守护回潮 |
| D-悬空引用 | `critical-rules-dispatch-part01.md:9`（旧） | **已消除** | SKILL 章节落地；RD-02 断言标题存在 |
| D-重复断言 | `selftest-read-delegation.sh` 中 13.1 阈值字符串与 SKILL 复述 | **KEEP** | 属单一数值源的守卫，不是冗余；删除即失去防回潮能力 |
| D-孤儿文件 | 全仓扫描 | 无 | 无 ≤10 行新增文件 |

## 等价证据（E1/E2/E3）

- **E1 行为输出**：`selftest-read-delegation.sh` 23/23 PASS；`selftest-registry.sh` 5/5；`selftest-dispatch.sh` 31/31；全量 `--fresh` 最终态 139 用例 /135 PASS /4 FAIL，与 master 基线 138/134/同 4 FAIL 逐项一致 → **零新增 FAIL**（新增的第 139 个用例即本任务新脚本）。
- **E2 接口面**：未新增 config 键（`config.json` 与 schema 均未改）；无 CLI 参数变更；无导出接口变更。规则语义变化属本任务交付内容，不属精简副作用。
- **E3 引用完整性**：`§子代理路由与模型分级` 引用共 8 处，全部可解析（含本次新增章节）；`grep` 未发现指向不存在章节的指针；无孤儿文件。

## 保留项与理由

- 13.6 六条豁免：功能面（防与 Rule 19.6/20.5/14 冲突），不可删。
- 判例注释（`part01.md:10`）：Why 类注释，受保护。
- 变异探针结论（审查体实测）：负断言可捕获真实回潮且不误伤无关的「cost_log >500 行」条款。

## 回滚方式

`git revert -m 1 3de1db6a` 与 `git revert -m 1 9a8327d1`（按序回退 CR 修复与主改动）。

## DEFER 清单

无。非本任务引入的 master 红灯（`selftest-agent-coverage.sh` AC-05，由并发任务 `5b680350` 引入）不属精简范围，已单列上报。
