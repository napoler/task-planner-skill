# Lean Refine 报告 — task-lean-refine-activation-20261202

> 本任务自身的收尾精简（Rule 124 dogfood）。范围：薄壳注入 + 运行期门 + 四处部署。

## 1. 摘要

| 指标 | before | after | 变化 |
|---|---|---|---|
| 运行时薄壳是否含交付前步骤 | 0/5 位 | 5/5 位 | +5 |
| 运行期门 | 无 | check-lean-refine.sh + check-complete 接线 | +1 |
| 门 selftest 断言 | 12 | 20 | +8 |
| 部署位 verify | — | 40 pass / 0 fail | 达标 |
| 全量 selftest | 137/137 | 137/137 | 持平（零回归） |

## 2. 候选清单

| ID | 类别 | 位置 | 证据 | 处置 | 理由 |
|---|---|---|---|---|---|
| C1 | D4 双源真相（规则只在 references） | 薄壳 SKILL.md vs 源码 SKILL.md | 部署位 `grep 'Rule 124'` = 0（修复前） | SAFE-MERGE | 关键交付步骤注入薄壳，运行时可见 |
| C2 | D8 冗余防御（规则无消费点） | check-complete | 全仓无 lean-refine 门 | SAFE-MERGE | 增加单一消费点，默认 warn |
| C3 | D1 重复实现（门判定代码面） | check-lean-refine.sh:54 | `$` 锚导致多路径清单漏判（本计划被误判纯文档） | SAFE-MERGE | 改词边界匹配，并加 LR-15 回归 |
| C4 | D4 双源真相（SKIP 判定） | check-lean-refine.sh SKIP 正则 | 测试结果文本「…/ SKIP」被误判为已登记 | SAFE-MERGE | 收紧为显式 `SKIP:` 形态，加 LR-19 负例 |
| C5 | D5 文档/测试形态 | selftest LR-07/10/14 | 部署位无 examples/lib，断言误报 3 项 | SAFE-MERGE | 按运行时效果断言 + 仓库专属校验按形态跳过 |
| C6 | D3 过度抽象（enforce 默认） | check-complete 接线 | 默认 enforce 会误伤存量计划 | KEEP（warn 默认） | 存量兼容；需要时 env 一行开启 |

## 3. 等价证据

- **等价证据 E1（行为输出）**：部署位 `selftest-lean-refine.sh` 20/20 PASS；仓库同脚本 20/20 PASS。
- **等价证据 E2（接口面）**：`check-complete.sh` CLI/参数零变化，仅新增一个 warn 默认门；`install.sh` 接口零变化；verify `40 pass / 0 fail`。
- **等价证据 E3（引用完整性）**：五工具位 SKILL.md 均含「交付前必要步骤 + Rule 124」；部署位 planctl render 输出含「精简」行；门四态实测（warn MISSING rc0 / enforce rc1 / 有报告 PASS / 纯文档 SKIP）。

## 4. 保留项（防「精简=删功能」）

| 保留项 | 原因 |
|---|---|
| 门默认 warn（非 enforce） | 避免存量计划被新门阻断；升级为 enforce 是显式决策 |
| `l0_gate_open` 跳过 L0 | 与既有 L0 thin 通道一致 |
| 门脚本缺失 fail-open | 与 check-complete 既有 fail-open 惯例一致 |

## 5. 回滚方式

`git revert <merge-commit>`；或 `TASK_PLANNER_LEAN_REFINE_ENFORCE` 不设置即保持 warn。部署位可重跑 `install.sh` 回到当前 canonical。

## 6. 未处置（DEFER）

| ID | 位置 | 原因 |
|---|---|---|
| DEF-1 | 存量计划批量 enforce | 需先观察 warn 期命中率，避免大面积阻断 |
| DEF-2 | 部署位 examples 目录 | 示例属仓库教学面，不随技能部署；selftest 已按形态跳过 |
