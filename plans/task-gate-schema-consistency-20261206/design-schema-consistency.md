# 设计决策：F7×note 机械矛盾修复（门-schema 一致性）

> 任务：task-gate-schema-consistency-20261206 · 2026-12-06 · brainstorming 通道承接物
> [sp-activate:brainstorming] artifact=/mnt/data/dev/task-planner-skill/plans/task-gate-schema-consistency-20261206/design-schema-consistency.md

## 1. 问题定义（第一手实证）

attest 调用的 F7 门（check-research-footing.sh:796）读 `research[].note` 判 wheel-check；planctl 写前校验
（planctl_gates.py:680 research 分支 + plan-state.schema.json:1003 research_item additionalProperties:false
+ planctl.py:253 SECTION_DEFAULTS）拒收 note（rc=1「未知字段 note」）。门引导写、校验面拒同一字段
→ Agent 被迫直写 plan-state.json（台账直写通道）；存量后果含 check-complete 期间 FAILOPEN waiver
（R-COVERAGE/REPORT-LINT，authorized=False）。

## 2. 方案对比（2-3 方案 + 权衡）

### 方案 A（推荐，已选）：三面同步合法化 + 通用对账门
- schema research_item.properties 加 `note`（可选，required 不变 id/claim/source）；
  planctl_gates research 分支 known 加 note；SECTION_DEFAULTS research 加空串。
- 配套通用机制：check-gate-schema-consistency.sh 扫描 check-* 门读字段 ⊆ schema 声明面，缺口即 FAIL。
- 权衡：动 schema 三面（3 文件）；换任何项目/门成立（通用性三问 ①）；与既有 _validate_entry/jsonschema
  双面校验链互认（②）；部署位形态实测（③，S6）。存量兼容=无 note 条目继续合法。

### 方案 B（否决）：FIELD_ALIASES 加 note→claim 别名改写
- 技术不可行：F7 门直读 note 字段判定 wheel-check；别名只在「合法字段未出现」时搬运到 claim，
  note 值进不了 note 槽位 → F7 判定失败；且 note≠claim 语义扭曲。

### 方案 C（否决）：直写豁免通道
- 豁免直写破坏「planctl 唯一写入口」P0，台账双通道漂移（render 覆盖/校验面冲突）；
  research-first 任务判例即直写受害面。与 §2.6 通用性升级方向相逆。

## 3. 判定与后续

- 判定：方案 A。通用机制=对账门（门读字段 ⊆ schema 声明面成为持续约束）+三面同步范式（判例 Task 6）。
- 存量处置：全仓 plan-state.json schema 外字段清点；FAILOPEN waiver 对账登记（decisions 留痕披露）。
- 案例细节不写死进机制：对账门不特化 F7/note，口径=任意 check-* 门读字段。

[sp-os-receipt] brainstorming -> /mnt/data/dev/task-planner-skill/plans/task-gate-schema-consistency-20261206/design-schema-consistency.md
