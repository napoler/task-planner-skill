# lean-refine 报告（Rule 124）

任务：task-gate-schema-consistency-20261206 · 2026-12-06

## 改动面（5 文件 +417/-3，合并 e13d15ed）

| 面 | 内容 | 精简评估 |
|---|---|---|
| E1 行为输出 | 对账门输出 `[gate-schema] PASS/FAIL/INFO` 三行式；planctl 错误消息含合法字段清单 | 简洁；错误可判定 |
| E2 接口面 | 门参数 `--warn`/`--dry-run`/文件覆盖参数+env；selftest 无参 | 最小接口面，无推测性 flag |
| E3 引用完整性 | 门被 SPEC-1/2+VC2 点名；selftest 命名入 run-selftests 可发现（实测 `--only gate-schema` 发现并全绿）；部署位在位（verify 41/0+门 PASS） | 引用链闭合 |

## 精简判定

- 无推测性设计：三面对账=用户曝光矛盾的最小通用机制（方案 B/C 已在设计文档否决）
- 对账门 292 行<300 行红线；selftest 111 行
- 无死代码/无占位；豁免注册表 4 处均带日期理由且复核真实（spec_baseline.target 经 schema 实证）
- 未做未要求的事：未动 render 面（note 为机器消费字段）、未动 F7 门判定逻辑（仅其引导的字段合法化）

**结论：无进一步精简空间，SKIP 项=0；E1/E2/E3 全过。**
