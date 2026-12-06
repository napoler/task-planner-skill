# General Reviewer 检查点 — task-gate-schema-consistency-20261206

- 审查对象：master 合并提交 e13d15ed（实现提交 274ddcb4，5 文件）
- 审查类型：CR（Rule 42.7），只读审查，未修改任何被审查产物
- 审查时间：2026-12-06
- 四维：正确性 / 完整性 / 风险 / 可维护性

## CR verdict: REJECTED（核心三面修复正确且存量零回归；但存在 2 项 I 级完整性缺口：新 selftest 未登记 registry 致全量回归 FAIL、对账门未接入任何必经检查点致机制不生效；另 2 项 W 级）

---

## C（阻断级）：无

---

## I-1（重要）：新 selftest 未登记 registry，标准全量回归实测 FAIL

- 位置：`skills/task-planner/scripts/selftest-registry.tsv`（未新增行）；`skills/task-planner/scripts/selftest-gate-schema-consistency.sh:1`（新文件）
- 证据（实测）：
  - `bash selftest-registry.sh` → `T02 FAIL 未登记: selftest-gate-schema-consistency.sh`；`Total: 5 PASS=4 FAIL=1 (registry rows=161, actual selftest=162)`；退出码 1
  - `bash run-selftests.sh --only registry` → `[FAIL] selftest-registry (rc=1 FAIL=1)`；`RUN_RC=1`
- 判定基准：`run-selftests.sh:22-23` 明载「selftest-registry.sh T02 要求每个 selftest-*.sh 登记 registry」。本提交新增 `selftest-*.sh` 却未登记，registry rows=161 vs actual=162，唯一差项即本文件 → 本提交引入回归。
- 影响：任何 `run-selftests.sh --fresh`（AGENTS.md §4 指定的发布前全量门）都会因 selftest-registry FAIL 而失败。
- 建议修法：在 `selftest-registry.tsv` 追加一行（脚本名 / 机制摘要 / 触发改动面 / 锚点列表），并复跑 `selftest-registry.sh` 至 T02 PASS。

## I-2（重要）：对账门未接入任何必经检查点，机制不自动生效，与提交宣称矛盾

- 位置：`skills/task-planner/scripts/check-gate-schema-consistency.sh:1-292`（脚本存在但无调用点）
- 证据（实测，穷尽 grep）：
  - `grep -rIn 'check-gate-schema-consistency' skills/task-planner/` 排除两个自身文件后，仅命中 3 处注释/schema 描述，**无任何调用点**
  - `config/gate-schedule.tsv` 共 9 个 `check-*` 行，无本门；`SKILL.md` / `verify.sh` / `check-complete.sh` / `attest-plan.sh` 均无引用
  - 手动运行门可 PASS（39 section/233 键），但没有任何流程会触发它
- 判定基准：
  - 提交信息宣称「今后任一面对字段单方面增删改，写前门即 FAIL，不再靠人眼同步」——无接线则不会写前触发，宣称不成立。
  - 仓库自身门位声明面 `gate-schedule.tsv` 表头明载「缺陷13=自测只测『检查脚本本身』不测『有没有接上』；管控点必须同时具备必经检查点、门位声明、去接线即失败的端到端测试，三者缺一不可」。本门只有自测（selftest 6/0），缺必经检查点与门位声明。
  - 用户 /goal 锚点（仓库 AGENTS.md §2.6）要求「通用机制非点状补丁」；未接线的门无法机械阻止未来单面漂移。
- 影响：门是惰性工具，须人工记得运行；无法防止再次出现「F7 引导字段被 schema 拒收」。
- 建议修法：在 `config/gate-schedule.tsv` 增行（checkpoint 建议 `write-phases;attest;phase-start(first)`，mode=enforce，fails_when=三面字段漂移），并在 `check-complete.sh` / `attest` 链或 `verify.sh` 接线；补一条「去接线即失败」端到端断言（参照 selftest-gate-schedule.sh 范式）。

---

## W-1（次要）：默认面为「子集单向」对账，「三面全等」宣称过强，且第 6 断言缺默认面反例

- 位置：`skills/task-planner/scripts/check-gate-schema-consistency.sh:274-278`（compare 四个方向）
- 证据：
  - 代码只检查 `gate-sch`、`default-sch`、`default-gate`、`sch-gate`；不检查 `sch-default` 与 `gate-default`。
  - 实测：仅从 `planctl.py` 的 `ENTRY_DEFAULTS["research"]` 删除 `note` 后，门仍 `PASS: 39 个 section ...（232 个字段键对齐）`，rc=0 → 默认面单面漂移不报。
  - `:244` 注释自承这是设计（默认面允许为合法子集，如 decisions.blocking 在 schema/gates 但不在 defaults）。
  - selftest 六断言（`selftest-gate-schema-consistency.sh:39-106`）反例只覆盖 schema 面（T2）与手写面（T3），无默认面反例。
- 影响：门能保证 schema↔手写面双向一致 + 默认面⊆另两面，但不保证三面完全相等；提交/selftest 的「三面字段集对齐」表述需限定。
- 建议修法：要么把宣称改为「schema↔gates 全等 + defaults 子集」，要么增加 sch-default/gate-default 的带登记豁免检查；并补一条默认面单面漂移反例断言（正反双锚覆盖第三面）。

## W-2（次要）：文档/描述引用不存在的 `SECTION_DEFAULTS` 变量名

- 位置：`skills/task-planner/schemas/plan-state.schema.json:1005`（description）、`scripts/check-gate-schema-consistency.sh:4,203-205,276-277`、`scripts/selftest-gate-schema-consistency.sh` 头注
- 证据：`grep -n 'ENTRY_DEFAULTS\|SECTION_DEFAULTS' skills/task-planner/scripts/planctl.py` 仅命中 `ENTRY_DEFAULTS`（:227/:408/:412/:781/:783/:793），无 `SECTION_DEFAULTS` 定义；门脚本 `assigned_name ... in ("ENTRY_DEFAULTS","SECTION_DEFAULTS")` 是兼容写法，实际解析到 ENTRY_DEFAULTS。
- 影响：人类可读描述指向不存在的变量，误导后续维护者；不影响功能。
- 建议修法：统一改称 `ENTRY_DEFAULTS`，或在首次出现处注明别名。

---

## 实测证据汇总（全部只读 / 临时夹具，trap 与 rm 清理，未改受管文件）

| 验证项 | 命令 | 结果 |
|---|---|---|
| 门 enforce | `bash check-gate-schema-consistency.sh` | PASS 39 section/233 键，rc=0 |
| 门 warn | `bash check-gate-schema-consistency.sh --warn` | PASS，rc=0 |
| selftest 六断言 | `bash selftest-gate-schema-consistency.sh` | PASS=6 FAIL=0，rc=0 |
| registry（回归） | `bash selftest-registry.sh` | T02 FAIL，rc=1 |
| 全量门 registry 子集 | `bash run-selftests.sh --only registry` | FAIL，rc=1 |
| 存量 plan validate ×5 | `planctl.py validate --plan-dir <无 note 计划>` | 全部 VALIDATE PASS，rc=0 |
| 内存 _validate_entry | 带 note/无 note/空 note | 均零错误；note=123 被拒 |
| 内存 jsonschema | 带 note/无 note | 均 OK |
| add note 端到端 | `planctl.py add --section research --json '{"...","note":...}'` | 写入成功，validate PASS |
| 豁免三面核对 | vcs.verified / audits.artifact* / spec_baseline.target | 4 处均真实单边字段（vcs.verified 由 planctl.py:912-919 运行时补 schema，静态豁免合理） |
| 默认面漂移漏报 | 仅删 ENTRY_DEFAULTS.note 后跑门 | 仍 PASS（232 键），rc=0 |
| 部署位形态 | 在 ~/.zcode / ~/.claude / ~/.agents / ~/.config/opencode / ~/.cursor 跑门与 selftest | 全 PASS，路径解析健壮（全量副本形态；未发现 symlink scripts/） |

## 结论（round 1）
核心缺陷（F7 读 note 被 schema 拒收）已真实修复，三面口径一致、required 未变、存量零回归、门与 selftest 正反锚真实有效、部署位路径健壮。但因 I-1（新 selftest 未登记致标准全量回归 FAIL）与 I-2（门未接线致机制不自动生效、与宣称及 §2.6 通用机制要求不符），本轮 CR 判 REJECTED，补齐两项后复验即可通过。

---

# CR round 2 复审（2026-12-06）

- 复审对象：合并提交 b3cf62ae（实现提交 3998a3e1，6 文件 +74/-8）；`git diff 3998a3e1 b3cf62ae` 为空=合并无额外夹带
- 复审类型：只读，变异负控制在 `tmp/rev2-attest.*` 临时树内进行，已清理；未改任何受管文件

## CR verdict: APPROVED（round 1 四项意见逐条复验通过，含真负控制；无新增 C/I）

## 逐条复验

### I-1 registry 登记 — PASS
- patch：`selftest-registry.tsv` +1 行（`:163`），4 列 TAB 实测 `tabs=3 cols=4`。
- 实测 `bash selftest-registry.sh` → T01-T05 全 PASS，`Total: 5 PASS=5 FAIL=0 (registry rows=162, actual selftest=162)`，rc=0；`run-selftests.sh --only registry` 原 FAIL 项已消除（round 2 全量未复跑，registry 单项 rc=0）。

### I-2 门接线 — PASS（双锚 + 端到端 + 负控制）
- 门位声明：`config/gate-schedule.tsv` +1 行（`:15`），5 列 TAB 实测 `tabs=4 cols=5`，checkpoint=`write-phases;attest;phase-start(first)`，mode=enforce。
- 锁定链：`attest-plan.sh:1028-1054` 位于 F7 之后、B1 之前；`SCRIPT_DIR` 定义于 `:30`。rc=1 拒锁 `exit 1`；rc=2/脚本缺失 fail-open WARN。
- 端到端（临时树+任务自身计划副本）：`attest-plan.sh` → rc=0 锁定，stdout 含 `[gate-schema] PASS: 39 个 section 对账一致（...233 个字段键对齐）`。
- 负控制 NC1：临时树删 schema 的 research_item.note → 门 rc=1，attest rc=1，输出含「[gate-schema] FAIL: research: note 在 planctl_gates 有但 schema 缺」+「[attest] ✗ [gate-schema] 三面对账漂移，拒绝锁定」→ 真拒锁，非假绿。
- 负控制 NC2：临时树删 gate-schedule 声明行 → selftest `[FAIL] T8 ... gate-schedule 声明=0`，summary PASS=7 FAIL=1，rc=1。
- 负控制 NC3：临时树删 attest 接线调用 → selftest `[FAIL] T8 ... attest 接线=0`，summary PASS=7 FAIL=1，rc=1。→ T8 双锚均为真负控制。
- 负控制 NC4/NC5：门脚本缺失 / 门 rc=2（损坏 schema）→ attest WARN fail-open、rc=0，文案与 F1/F7 同模式。

### W-1 口径限定 — PASS
- 门头注 `:7-9` 明确「schema ↔ planctl_gates 双向全等；ENTRY_DEFAULTS ⊆ 另两面（子集语义）；默认面单边缺不算漂移」。
- PASS 输出改为「39 个 section 对账一致（schema↔planctl_gates 双向全等 + ENTRY_DEFAULTS 子集语义；233 个字段键对齐）」——宣称与实际检查方向一致，消除 round 1 过强表述。
- T7（`:109-127`）默认面副本删 research note → 门仍 rc0/PASS，把子集语义契约化为断言；实测 `[PASS] T7`，非假绿。
- 注意：T7 是「允许缺」契约正断言，不是漂移检测；与门口径自洽，无新缺口。

### W-2 变量名 — PASS
- schema description `:1005`、门脚本头注/compare 消息、selftest 注释均统一为 ENTRY_DEFAULTS；残留 `SECTION_DEFAULTS` 仅 3 处、均为显式兼容别名声明（门 `:8/:206/:208` 的 `assigned_name in (...)` 与 env_die 文案），符合修复说明，非漂移。

## round 2 实测矩阵

| 验证项 | 结果 |
|---|---|
| 门 enforce | PASS 39 section/233 键（新措辞），rc=0 |
| selftest（含 T7/T8） | PASS=8 FAIL=0，rc=0 |
| registry | 5 PASS=5 FAIL=0，rows=162=actual |
| gate-schedule / registry 新行 TAB 列数 | 5 列 / 4 列，符合格式 |
| attest 端到端（临时树） | rc=0，stdout 含 [gate-schema] PASS |
| NC1 强制漂移 → attest | rc=1 拒锁 + FAIL 定位 research/note |
| NC2/NC3 去双锚 → T8 | 各 FAIL，summary 7/1，rc=1 |
| NC4/NC5 门缺失/rc=2 → attest | WARN fail-open，rc=0 |
| verify.sh（canonical） | 41 pass / 0 fail，rc=0 |
| 部署位 5 处内容 + zcode selftest/registry | 全含新措辞；8/0、5/0 |
| 临时夹具 | 已清理，无 rev2-* 残留 |

## 总评（round 2）
round 1 的 2 项 I 级缺口均以「声明行 + 接线 + 负控制」三要素闭合，2 项 W 级表述问题已限定并契约化。穷尽复验未发现新增 C/I；T8 双锚、NC1 拒锁均为真负控制而非假绿。判 APPROVED。
