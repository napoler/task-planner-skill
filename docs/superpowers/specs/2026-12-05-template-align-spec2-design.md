# 设计：模板对齐最新模板规范（task-template-align-spec2-20261205）

日期：2026-12-05 · 状态：已随 AskUserQuestion 向用户展示三方案（未获答复，按推荐项执行并登记假设）· 关联计划：`plans/task-template-align-spec2-20261205`

## 背景与问题（根因已定位）

用户指令：把当前项目的模板对齐到最新模板规范（kit spec_version=2 + format-contract v3）。

调查结论——受管 plan 模板面（base+31 variants+33 JSON）守卫绿（OUTDATED=0），实缺口三处：

1. **W1** `skills/task-planner/templates/json/article-batch.template.json`：文章数据字段样例（顶层键 `kind/articles/_field_contract`），非计划模板，误入受管目录 → TJ-01a 计数 36≠35 FAIL、TJ-02a 白名单 FAIL。无任何消费者按路径引用该文件。
2. **W2** `.zcode/plan-templates/rule-clause-cascade-type.md`（git 受管项目级模板沉淀位，Rule 34.9）缺 template-lineage 头、缺「🔍 本地调研 / 🌐 网络调研」两块，落后于其 JSON 权威源（meta.lineage spec_version=2 含两块）——kit v2 retrofit 漏覆盖项目级沉淀位。
3. **W3** `selftest-template-retrofit.sh:75` TR-06 硬编码 `--target-spec 2`（写于 current=1 时代做升级模拟）；spec 升到 2 后模拟不再触发（实测 rc=0/OUTDATED:0）→ 断言恒假失败。

## 方案与取舍（W1）

| 方案 | 做法 | 取舍 |
|---|---|---|
| **A（推荐，已选）** | `git mv` 到 `examples/article-batch-data/`，内容不动 | 受管目录恢复纯计划模板；TJ-01a/TJ-02a 自动回绿；零新机制；无消费者故零破坏 |
| B | 留原地+豁免注册表（scan/selftest 增非计划模板豁免名单） | 新增机制面，两脚本联动改+自测登记，为单文件加机制违背 YAGNI |
| C | 改造成 meta/sections 计划模板 | 数据字段契约样例无计划场景消费，为过门造壳 |

W2/W3 无方案分歧：W2 按 kit v2 规范补齐（lineage 头从 JSON `meta.lineage` 派生 + 调研两块按 `variant/rule-enhancement-type.md:34` 三要素形态）；W3 TR-06 目标改为动态 `CURRENT_SPEC+1`（从 kit SKILL.md 解析，与 scan-template-spec.sh:37 同口径），OUTDATED 期望改为动态自洽计数（模拟运行逐模板 OUTDATED 行数），spec 再升级不再过期。

## 范围与验收

- 改动面：`examples/article-batch-data/`（迁入）、`skills/task-planner/references/plan-workflow-part04.md:199`（引用面同步）、`.zcode/plan-templates/rule-clause-cascade-type.md`、`skills/task-planner/scripts/selftest-template-retrofit.sh`。
- 验收：scan-template-spec.sh rc=0 OUTDATED:0；selftest-template-json 39/39；selftest-template-retrofit 8/8；模板族 selftest（lifecycle/principles/sense）+ spec-baseline + format-contract + research-first 全绿；bash -n rc=0。
- 不做：不改部署位（未获授权）；不动其他 skills 的 templates 目录（error-fix-prompt-forge/verification-gate 非 kit 治理范围）；不新增豁免注册表机制。
