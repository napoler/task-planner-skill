## Context（为什么要升级）

现有 Rule 113 已经是 P0「输出示例契约」，34 份模板也都有 `## 🧩 输出示例与格式契约` 段；但实测缺口是：
- `principle-template-registry.md:19` 明写判定仅「**标题 token 在位即合规**」，`check-template-principles.sh:171-186` 只做 `check_enforce_token`；
- `planctl.py:728` 的 `validate_state` 不要求 `output_examples` 存在，`planctl add` 只校验字段非空（`:706-714`），不校验示例是否真实可审查；
- 规则只要求「计划里有示例」，**没有「必须先向用户展示产出实物」的义务**。

结果就是上次的情况：规范齐全、计划也有token，但产出模板没被展示、无法审查。你要的是把「必须展示示例」从一次性修复**强制升级为项目级要求、所有计划的必选项**，并写进 skill 规范以便后期复现。

可审查实物起点（已在仓库）：`examples/json-template-upgrade/review.md`（产出 JSON pretty-print + MD 教学视图 + 逐字段对照 + C1–C8 审查命令真实输出）；主模板 `templates/task_plan.md:139-160` 的 `🧩` 段落现有形态已在对话中展出。

## 实施方案

### Phase 0：项目级强制要求（源码仓项目指令）
仓库根 `AGENTS.md` 在 §2 后插入 **§2.5 🔴 项目级强制：所有计划必须先展示产出示例实物**（不重编号既有章节），逐字写：
- 用户原话依据（2026-11-25 两轮纠正）；
- 判定式：计划未展示至少一个完整产出示例实物（真实文件路径/可读代码块 + 同结构占位模板 + 审查命令与预期输出）= 不合格，禁止进入执行；
- 顺序铁律：**先展示实物，再写条款/方案**；
- 权威示例锚=`examples/json-template-upgrade/review.md`。

### Phase 1：Skill 规范升级（文本）
- `skills/task-planner/references/critical-rules.md` Rule 113 增 `113.10 展示义务与项目级强制`：①计划创建/审核第一动作=展示实物；②`output_examples[].example` 必须含完整 fenced 代码块/表格、禁占位/省略；③模板类交付物须同时给出可读 JSON 源 + MD 视图 + 审查命令；④FAIL 判定四种情形；⑤链接权威示例；⑥与 113.8 文本优先口径的关系（本次用户显式要求强制，故复用既有守卫，不新增脚本）。
- `skills/plan-template-kit/references/principle-template-registry.md:19`：把「标题 token 在位即合规」升级为「标题 token + 示例段含可审查内容（fenced 示例或极简档 ≥1 行真实实例）」，保留 mini/l0-lite 极简版不误伤。
- `skills/task-planner/SKILL.md:88,177`（SOP 与合规表 G12）：补「展示实物路径 + 审查命令」核对动作。
- 模板教学面：在主模板 `templates/task_plan.md` 的 `🧩` 段补一行展示义务与示例锚；其余 33 份含该段的模板按同一锚逐文件追加一行（显式文件清单从 `grep -rl` 派生、插入前断言锚唯一、先展示 diff 再执行，禁盲目全局替换）；mini/l0-lite 用极简行。

### Phase 2：强制落地（只改既有脚本/门）
- `check-template-principles.sh`：在 `check_enforce_token` 对 `OUTPUT_EXAMPLE_TOKEN` 的调用处（`:171-186`）加 companion 内容检查——截取 `🧩` 段，要求含 fenced code block（极简档允许 `≥1 行真实实例`），禁 `略/TBD/...` 占位；复用既有 `FAIL_COUNT/FAIL_ITEMS` 计数，不新增脚本。
- `planctl.py validate_state`：新增 output_examples 必选/内容校验——`output_examples` 缺失或空数组 → `VALIDATE FAIL`（Rule 113.10）；每条 `example` 必含代码块或表格、无占位 token，`template` 同结构。先跑存量扫描量化影响并在提交报告如实说明；不改 schema 顶层必填键（存量兼容红线保留）。
- 复用既有 selftest（`selftest-template-principles.sh` / `selftest-planctl*.sh`）升级断言，锁定上述两条判据；不新增 selftest 脚本。

### Phase 3：验证、部署、收口
- 在独立 worktree `tmp/worktrees/task-example-mandatory-20261125`（分支 `wt/task-example-mandatory-20261125`，基点 master）实施；`bash -n`/`py_compile`；相关 selftest + `run-selftests.sh --fresh`（与 master 基线 FAIL 集零新增）；`verify.sh` 与基线同集。
- 端到端复现验证：用一个临时计划实跑「无 output_examples → `planctl validate` FAIL；补入真实示例 → PASS；模板段只有 token 无代码块 → `check-template-principles.sh` FAIL」三元负/正控制。
- 5 位部署（`~/.zcode`、`~/.agents`、`~/.claude`、`~/.cursor`、`~/.config/opencode`）逐位 diff 判向 + 备份 + 只覆盖差异文件 + cmp 对账；薄壳 `task-planner/SKILL.md` 保留各主机 frontmatter。
- 合并 `--no-ff` 回 master、Read/log 复验、清理 worktree/分支；更新记忆文件 `plans-must-include-complete-examples.md` 与 MEMORY.md 索引。

## 复用点
- `examples/json-template-upgrade/review.md` 作为权威可审查实物（不另造示例）。
- `check-template-principles.sh` 的 `check_enforce_token`/`FAIL_COUNT` 与 `principle-template-registry.md` 的 registry-assertions 块。
- `planctl.py` 的 `validate_state`、`output_examples` 条目校验、`cmd_validate`。
- 既有 `selftest-template-json.sh` 的 TJ-09（实物/条款锚）模式。

## 验收标准
1. 仓库根 `AGENTS.md` 有项目级强制条款；Rule 113.10 与 registry/SKILL/34 份模板教学面均指向同一可审查实物。
2. 缺示例或空壳示例的计划 `planctl validate` FAIL；只有标题 token 的模板 `check-template-principles.sh` FAIL；补真实示例后两者 PASS（三控制留实际输出）。
3. 全量 selftest FAIL 集零新增、verify 与基线同集；5 位部署对齐；记忆索引更新；worktree/分支清理。
