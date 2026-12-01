# S3 规格 — task-planner / drift-guard / Rule 80.9-80.13 接线

目标 worktree 根：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-authority-ledger-20261202/`

执行体按下列 5 处做**精准增量插入**（禁改既有字句、禁重排、禁格式化）。

---

## 编辑 1：`skills/task-planner/references/critical-rules-part03.md`

在 80.8 段末句之后插入（锚句：`机器面=selftest-session-log.sh SL 断言扩展；零新 hook 逻辑零新 config 键。`）：

```markdown

80.9 **权威母目录定位（authority-ledger，task-authority-ledger-20261202）**：仓库根 `authority/` = 跨会话、跨任务的用户一手权威库；只收用户明确指令/授权/禁令/裁决（kind 固定 explicit）。权威源=各主题 `auth-<topic>.jsonl`（append-only）；`*.md`/`INDEX.md` 为 `authorityctl render` 派生视图（禁手改，`check` 以哈希判 FAIL）。与 user-session-log 分工：uslog=会话内原话事实源（80.1-80.8 不变），authority=经用户确认的跨会话精选子集，只存引文+provenance 指向 uslog 行号，不复制可改写原话副本（避 80.4 双权威漂移）。

80.10 **收录门槛（fail-closed）**：唯一写入口 `python3 skills/authority-ledger/scripts/authorityctl.py`；写入三条件——① 引文逐字命中来源文件 `>` 引用块（来源白名单：`plans/*/user-session-log.md`、`authority/inbox.md`）；② 显式 `--confirm-user`（用户当次明确授权）；③ 引文去重。缺任一即 exit 3 拒写；无 inferred 通道，模型推断/网络结论/agent 建议一律不入库。新增/撤销/取代均需 `--confirm-user` 并写 `.authority-log.jsonl` 审计。

80.11 **分片与大小上限**：单文件 ≤ `max_file_bytes`（默认 64KB）；追加时按 JSONL 与 MD 双阈值判断，超限自动新建 `-partN`；`INDEX.md` 记录分片与字节数；`check` 复核所有文件不超限。主题表=技能 `config.json#topics`（默认 explicit/forbidden/scope/decision/positioning），数据驱动不写死业务域。

80.12 **消费四时点**：① 计划启动：读 `authority/INDEX.md` + `authorityctl brief`，相关 active 条目入计划 R 锚；② 会话恢复：先读 INDEX+brief 再读 uslog；③ 纠偏/偏移检查：drift-checker 判定前 `search` 相关决策，与 active 权威冲突=BLOCKED 并引条目 ID，禁把已定决策重新包装成选项上抛（Rule 122 四禁延伸）；④ 任务收尾：`collect --plan-dir` 列候选 → 用户勾选 → `--apply --confirm-user` → `check`。

80.13 **变更与冲突消解**：新旧授权矛盾用 `supersede --old --new --confirm-user` 追加取代链（旧条目保留原文，status=superseded）；撤销用 `revoke`（需用户原话）。采信序：用户当前原话 > authority active 条目 > 已锁 Decisions（122）> 计划文本；`check --strict` 校验引文仍在来源、supersede 链不悬空、派生视图未被手改。
```

---

## 编辑 2：`skills/task-planner/SKILL.md`（4 处）

2a. 锚句 `**每轮锚定**：每次回答前先复述当前任务 Goal 与 Requirements 首条用户原话（≤2 行）；锚不明先读 plan-state.json，禁凭摘要继续。`
→ 末尾追加：`恢复/纠偏/接手前先读 \`authority/INDEX.md\` + \`authorityctl brief\`；active 权威与当前方向冲突 → 按 Rule 80.12 停止并引条目 ID。`

2b. 锚句 `新指令统一收口序列：①逐字落盘 user-session-log.md+理解镜像 ②D/A/B/C/E 判定 ③指令理解迭代（28.2.2） ④文档同步 ⑤Todo S5 ⑥Rule 103.6 衔接`
→ 末尾追加：` ⑦用户明确授权/禁令/裁决 → authority-ledger 收录（Rule 80.9-80.13，逐字引文+--confirm-user，缺引文不收）`

2c. 锚句 `## 卫星路由表（12 卫星；触发：定位规则归属卫星时）`
→ 改成 `## 卫星路由表（13 卫星；触发：定位规则归属卫星时）`
并在表格末行（verification-gate 行）之后追加：
`| authority-ledger | 用户一手授权/禁令/裁决收录与检索（Rule 80.9-80.13） | \`../authority-ledger/SKILL.md\` |`

2d. 锚句 `5. [M] 收口登记：progress 证据行 + 遗留项 + \`sync-todos.sh --index\`（S4）。`
→ 其后追加：
`6. [M] 权威收录：收尾跑 \`python3 ../authority-ledger/scripts/authorityctl.py collect --plan-dir <plan-dir>\`，用户确认后 \`--apply --select ... --confirm-user\` 入库并 \`check\`；无新增用户授权登记 \`SKIP:无新增用户授权\`。`

---

## 编辑 3：`skills/task-planner/references/plan-workflow-part02.md`

锚句（行 73 末）：`→ ⑥ 触发修改轮时衔接 Rule 103.6 同步完整性审查。`
→ 改为：`→ ⑥ 触发修改轮时衔接 Rule 103.6 同步完整性审查 → ⑦ 用户明确授权/禁令/裁决 → authority-ledger 收录（Rule 80.9-80.13，逐字引文+--confirm-user，缺引文不收）。`

---

## 编辑 4：`skills/task-drift-guard/SKILL.md`（3 处）

4a. 锚句 `只读。提取：目标（Goal）、VC 条目、执行范围限制、当前 Phase。`
→ 其后追加：
`**权威检索（Rule 80.12）**：执行 \`python3 ../authority-ledger/scripts/authorityctl.py brief\`（或 \`search --query <关键词>\`）；若有 active 条目覆盖当前方向，Step 4 判定必须以条目为基准。`

4b. 锚行 `| 🔴 BLOCKED | 严重偏离，关键路径被跳过 | STOP 等决策 |`
→ 其后追加：
`| 🔴 BLOCKED | 与 authority active 条目冲突（如项目定位被改变） | STOP，引用条目 ID，等用户裁决 |`

4c. 锚行 `- 范围最小化：只检查当前任务的 VC 条目，不扫描全项目`
→ 其后追加：
`- 权威优先：与 authority active 条目冲突即 BLOCKED，禁自行改定位`

---

## 编辑 5：`AGENTS.md`（仓库根）

在 `## 2.7 临时产物与固化载体纪律（P0）` 之前插入：

```markdown
**2.6.1 用户权威母目录（`authority/`，2026-12-02）**：跨会话用户一手决策存于仓库根 `authority/`，写入唯一经 `skills/authority-ledger/scripts/authorityctl.py`（逐字引文+`--confirm-user`，缺引文拒写）。计划启动/恢复/纠偏/收尾按 Rule 80.12 检索；与 active 权威冲突=BLOCKED。详见 `skills/task-planner/references/critical-rules-part03.md` Rule 80.9-80.13。

## 编辑 6：`skills/task-planner/scripts/check-worktree-required.sh`

锚行（唯一）：
`    */plans/*) printf 'LEDGER %s\n' "$abs"; return 0 ;;`
→ 改为：
`    */plans/*|*/authority/*) printf 'LEDGER %s\n' "$abs"; return 0 ;;`

Why：Rule 123 对 UNKNOWN fail-closed；authority 是跨任务账本数据，归 LEDGER（EXEMPT），否则 CLI 经 Bash 写 authority 会被门拦。

---

## 编辑 7：`skills/task-planner/config/step-baseline-registry.tsv`

文件末尾追加一行（TAB 分隔）：
`authority-ledger	exec	-	-`

---

## 编辑 8：`skills/task-planner/scripts/selftest-registry.tsv`

文件末尾追加一行（TAB 分隔）：
`selftest-authority-ledger.sh	Rule 80.9-80.13 权威账本接线与契约	authority-ledger SKILL/Rule 80/接线改动	skills/authority-ledger/SKILL.md;references/critical-rules-part03.md;SKILL.md`

---

## 新建文件 9：`skills/task-planner/scripts/selftest-authority-ledger.sh`

```bash
#!/bin/bash
# selftest-authority-ledger.sh — Rule 80.9-80.13 权威账本接线静态守护
# What: 断言 authority-ledger 技能文件、Rule 80.9-80.13 条款、task-planner/drift-guard/AGENTS 接线与 worktree LEDGER 分类齐备。
# Why: 纯文本条款会被后续修改静默删除；本守护提供零依赖判别性断言（缺任一锚=FAIL）。
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
SK="$ROOT/skills/authority-ledger"
TP="$ROOT/skills/task-planner"
DG="$ROOT/skills/task-drift-guard"
pass=0
fail=0

ok() { pass=$((pass + 1)); echo "PASS $1"; }
no() { fail=$((fail + 1)); echo "FAIL $1"; }
chk() {
  local name="$1" file="$2" pat="$3"
  if [ -f "$file" ] && grep -qF -- "$pat" "$file"; then ok "$name"; else no "$name ($file 缺: $pat)"; fi
}

chk "SK-01 技能入口存在" "$SK/SKILL.md" "name: authority-ledger"
chk "SK-02 唯一写入口" "$SK/SKILL.md" "authorityctl.py"
chk "SK-03 单一写入口铁律" "$SK/SKILL.md" "唯一写入口"
chk "CF-01 配置主题" "$SK/config.json" "positioning"
chk "PR-01 协议存在" "$SK/references/protocol.md" "quote_sha256"
chk "TS-01 烟雾测试存在" "$SK/tests/smoke.sh" "--case"
chk "RULE-09" "$TP/references/critical-rules-part03.md" "80.9 **权威母目录定位"
chk "RULE-10" "$TP/references/critical-rules-part03.md" "80.10 **收录门槛"
chk "RULE-11" "$TP/references/critical-rules-part03.md" "80.11 **分片与大小上限"
chk "RULE-12" "$TP/references/critical-rules-part03.md" "80.12 **消费四时点"
chk "RULE-13" "$TP/references/critical-rules-part03.md" "80.13 **变更与冲突消解"
chk "TP-01 卫星路由行" "$TP/SKILL.md" "authority-ledger"
chk "TP-02 收尾收录步骤" "$TP/SKILL.md" "authorityctl.py collect --plan-dir"
chk "TP-03 每轮锚定检索" "$TP/SKILL.md" "authority/INDEX.md"
chk "DG-01 drift 检索" "$DG/SKILL.md" "authorityctl.py brief"
chk "DG-02 drift BLOCKED" "$DG/SKILL.md" "与 authority active 条目冲突"
chk "AG-01 AGENTS 指针" "$ROOT/AGENTS.md" "2.6.1 用户权威母目录"
chk "WT-01 worktree LEDGER" "$TP/scripts/check-worktree-required.sh" "*/authority/*"

if python3 -m py_compile "$SK/scripts/authorityctl.py" 2>/dev/null; then ok "PY-01 py_compile"; else no "PY-01 py_compile"; fi
if [ -f "$SK/tests/smoke.sh" ] && bash "$SK/tests/smoke.sh" --case quote-gate >/dev/null 2>&1; then
  ok "SM-01 quote-gate smoke"
else
  no "SM-01 quote-gate smoke"
fi

echo "PASS=$pass FAIL=$fail"
[ "$fail" -eq 0 ]
```

