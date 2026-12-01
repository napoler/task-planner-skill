# S2 规格 — authority-ledger 技能文档/配置/示例/烟雾测试

目标目录（worktree）：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-authority-ledger-20261202/skills/authority-ledger/`

执行体按下列文件逐字落盘（共 5 个）：

---

## 文件 1：`SKILL.md`

```markdown
---
name: authority-ledger
description: 用户一手指令权威账本维护。把用户明确指令/授权/禁令/裁决按逐字引文收录到仓库根 authority/，供计划启动、恢复、纠偏、收尾检索，防止定位漂移（判例：web3.0 分布式存储项目后期被问“是否将钱包上链”）。当用户说“记住这个决定/以后必须/禁止/项目定位/别再问”，或解决问题前需确认“用户是否已给出决策”时触发。
allowed-tools: "Read, Bash, Grep, Glob, Skill"
model: sonnet
user-invocable: true
---

# Authority Ledger — 用户一手权威账本

**定位**：跨会话、跨任务的「用户明确决策」权威库。只收用户一手原话；模型推断、agent 建议、网络结论一律不入库。

## P0 铁律（命中即 STOP）

1. **唯一写入口**：`python3 skills/authority-ledger/scripts/authorityctl.py <subcommand>`。禁止直接 Write/Edit `authority/**`；MD/INDEX 是派生视图，手改会被 `check` 判 FAIL。
2. **只收 explicit**：每条必须有用户逐字引文 + provenance；无引文/引文不命中来源文件 → CLI 拒写（exit 3），不得绕过。
3. **采集主源 = user-session-log.md**（Rule 80 逐字原话专档）；`authority/inbox.md` 为用户手写入口；不另造可改写原话副本。
4. **写前授权**：`add/collect --apply/supersede/revoke` 必须带 `--confirm-user`；该 flag 只代表“用户当次明确授权”，不是 agent 自签。
5. **解决问题前先检索**：命中权威条目即遵循；与当前方案冲突 → 停止并引用条目 ID 请用户裁决，禁把已定决策重新包装成选项上抛。

## 目录契约

```
authority/
├── INDEX.md                 # 派生：主题/分片/条目数/字节数
├── inbox.md                 # 用户手写/粘贴入口（agent 禁写）
├── auth-<topic>.jsonl       # 权威源（append-only）
├── auth-<topic>.md          # 派生视图
├── auth-<topic>-partN.*     # 单文件超 64KB 自动滚动
├── archive/                 # 审计日志滚动
└── .render-manifest.json    # 派生视图哈希（防手改）
```

主题由 `config.json#topics` 数据驱动（默认 explicit/forbidden/scope/decision/positioning）；新增主题改配置，不改代码。

## 工作流

| 场景 | 命令 |
|---|---|
| 首次初始化 | `authorityctl.py init --apply` |
| 任务收尾采集 | `authorityctl.py collect --plan-dir plans/<task>` → 用户勾选 → `--apply --select 1,3 --topic <T> --confirm-user` |
| 历史回填 | `authorityctl.py collect --scan plans/`（只列候选） |
| 用户手写 | 编辑 `authority/inbox.md` 的 `>` 引用块 → `collect --from-inbox` |
| 检索 | `authorityctl.py search --query <kw>` / `authorityctl.py brief` |
| 删除/替换 | `supersede --old ID --new ID --confirm-user` / `revoke --id ... --confirm-user` |
| 自检 | `authorityctl.py check --strict`（手改/悬空/超限/引文漂移） |

## 消费四时点（接入 task-planner）

1. **计划启动**：读 `authority/INDEX.md` + `authorityctl brief`，把相关 active 条目写入计划 R 锚。
2. **会话恢复**：先读 INDEX+brief，再读 user-session-log。
3. **纠偏/偏移检查**：drift-checker 判定前检索；与权威冲突 = BLOCKED + 条目 ID。
4. **任务收尾**：`collect` 列候选 → 用户确认 → 入库 → `check`。

## 判例（web3.0 定位）

用户已定义“数据是 web3.0 分布式区块链存储”。后续任何“是否将钱包上链”式方案，必须先 `search --query 钱包`；命中 positioning 条目则直接按定位执行，不得再上抛。

## 交付前必要步骤（P0，Rule 120）

1. 读输入实物：Read `authority/INDEX.md` 与相关 MD，禁凭记忆。
2. 产出回读：Read 本次新增条目与 render 结果。
3. 一致性/对齐核查：JSONL↔MD↔INDEX 三面对齐；关联面（task-planner/drift-guard/文档）无漏改。
4. 验证实跑：`tests/smoke.sh` + `authorityctl check --strict`，失败即修禁 skip。
5. 收口登记：progress 证据行 + 索引/登记同步。

## References

| 文档 | 触发 |
|---|---|
| `references/protocol.md`（条目 schema/授权语义/滚动/消费/故障处置） | 收录、纠偏、排障时 |
| `examples/demo/`（可审查实物：INDEX/条目/CLI 回执） | 首次使用/评审时 |
```

---

## 文件 2：`config.json`

```json
{
  "$schema": "https://json-schema.org/draft-07/schema#",
  "description": "authority-ledger thresholds and topic registry — all mutable numbers live here",
  "type": "object",
  "properties": {
    "max_file_bytes": {
      "type": "integer",
      "default": 65536,
      "minimum": 1024,
      "description": "单个 jsonl/md 文件字节上限；超过则按主题滚动 -partN"
    },
    "quote_min_chars": {
      "type": "integer",
      "default": 6,
      "minimum": 2,
      "description": "引文最短字符数；过短拒收，避免“好/可以”这类无信息授权"
    },
    "brief_max_lines": {
      "type": "integer",
      "default": 60,
      "minimum": 1,
      "description": "authorityctl brief 默认输出行数上限（控制注入 token）"
    },
    "topics": {
      "type": "array",
      "items": { "type": "string" },
      "default": ["explicit", "forbidden", "scope", "decision", "positioning"],
      "description": "主题白名单（数据驱动，不写死业务域）；positioning=项目定位/边界定义"
    },
    "source_globs": {
      "type": "array",
      "items": { "type": "string" },
      "default": ["plans/*/user-session-log.md", "authority/inbox.md"],
      "description": "允许作为引文来源的文件 glob（相对仓库根）；其余来源拒写"
    },
    "require_quote_block": {
      "type": "boolean",
      "default": true,
      "description": "true=引文必须位于 > 引用块（用户原话形态）；false 仅用于迁移期，默认禁改"
    }
  },
  "additionalProperties": false
}
```

---

## 文件 3：`references/protocol.md`

```markdown
# Authority Ledger 协议

## 1 条目 schema（权威源 JSONL 每行一条）

| 字段 | 必填 | 说明 |
|---|---|---|
| id | 是 | `AUTH-YYYYMMDD-NNN`，当日单调递增 |
| kind | 是 | 固定 `explicit`；无 inferred 通道 |
| topic | 是 | config.topics 之一 |
| quote | 是 | 用户逐字引文（可多行） |
| quote_sha256 | 是 | 空白归一后的 SHA-256，用于去重与审计 |
| source.file | 是 | 仓库相对路径（plans/*/user-session-log.md 或 authority/inbox.md） |
| source.line / line_end | 是 | 引文所在引用块行号 |
| source.session / time / actor | 是 | 会话 ID / 时间 / 固定 user |
| scope | 是 | 适用范围（global 或 task-id/模块） |
| tags | 否 | 检索标签 |
| status | 是 | active / superseded / revoked |
| supersedes / superseded_by | 否 | 取代链（append 语义，旧原文不删） |
| created_at / created_by | 是 | 写入时间 / authorityctl |

## 2 授权语义

- 写入三条件：① 引文逐字命中来源文件 `>` 引用块；② 来源在白名单；③ `--confirm-user`。
- 引文校验对空白做归一后子串匹配，因此允许选取原话片段，但不允许改写措辞。
- `collect` 只从 user-session-log.md 的 `## #N` 正文（第一个 `###` 前）取引用块，理解镜像不计入。
- 撤销/取代也必须 `--confirm-user`；历史原文永不物理删除。

## 3 大小与滚动

- 单文件 ≤ `max_file_bytes`（默认 64KB）；追加时按 JSONL 与 MD 双阈值判断，超限新建 `-partN`。
- INDEX.md 记录分片清单与字节数；`check` 复核所有文件不超限。
- 审计日志 `.authority-log.jsonl` 超限滚到 `archive/authority-log-partN.jsonl`。

## 4 派生视图与防篡改

- 权威源=JSONL；MD/INDEX 由 `render` 生成，`.render-manifest.json` 记录哈希。
- 直接改 MD/INDEX → `check` 报 hash 失配（exit 3）；`check --fix` 重建。
- `check --strict` 额外校验引文仍存在于来源文件（防来源被改写后权威失真）。

## 5 故障处置

| 现象 | 处置 |
|---|---|
| QUOTE_NOT_FOUND | 引文不在 > 引用块：先把用户原话按 Rule 80 追加到 user-session-log，再 collect |
| 来源不在白名单 | 改用 plans/*/user-session-log.md 或 authority/inbox.md；禁扩白名单绕过 |
| CHECK hash 失配 | `render` 或 `check --fix` 重建；查 git diff 确认是否有人手改 |
| 文件超限 | 确认滚动是否生效；不要手工拆文件，重新 `render` |
| supersede 悬空 | 先 add 新条目，再 supersede；或修正 ID |

## 6 与 task-planner 的边界

- `user-session-log.md` 仍是会话内原话事实源（Rule 80）；authority 是跨会话**经用户确认的精选子集**，不复制权威。
- Rule 122 既定项（计划内不可篡改）与 authority 互补：计划内锁定用 locked-*；跨任务长期权威用 authority。
- 冲突采信序：用户当前原话 > authority 条目（active）> 已锁 Decisions > 计划文本。
```

---

## 文件 4：`examples/demo/README.md`

```markdown
# 可审查实物示例

## authority/INDEX.md（渲染结果）

```markdown
| Topic | Shard | Active | Superseded | Revoked |
|---|---|---|---|---|
| explicit | auth-explicit.jsonl | 4 | 0 | 0 |
| positioning | auth-positioning.jsonl | 1 | 0 | 0 |
```

## 条目（auth-positioning.md 片段）

```markdown
## AUTH-20261202-009 · explicit · active
> 数据是web3.0分布式区块链存储

- 范围: web3-project/global
- 来源: plans/task-web3-20261202/user-session-log.md:12
- 会话: sess_demo · 2026-12-02T10:00:00+08:00
```

## CLI 回执

```text
$ authorityctl search --query 钱包
[AUTH-20261202-009] (positioning/active) 数据是web3.0分布式区块链存储
[authorityctl] 1 hit(s)

$ authorityctl add --topic explicit --quote "随便编的" --source-file plans/x/user-session-log.md --confirm-user
[authorityctl] ERROR QUOTE_NOT_FOUND: 引文未在来源文件的 > 引用块中逐字命中；拒绝写入（禁止推断入库）
```

> 第二例即 fail-closed 证据：模型推断无法入库。
```
```

---

## 文件 5：`tests/smoke.sh`

要求：bash，`set -euo pipefail`，全部在 `mktemp -d` 夹具内跑，不污染仓库；支持 `--case all|quote-gate|rotation|tamper|idempotent`；输出 `PASS/FAIL` 计数并以 rc 0/1 结束。

用例：
1. **quote-gate**：建 `<tmp>/plans/p1/user-session-log.md`，内容含 `## #1 | 2026-12-02 | 来源：用户新需求` 与 `> 测试引文AB` 与 `### #1 理解镜像` 与 `> 镜像不应入库`；`init --apply` rc0；`add --quote "测试引文AB" --confirm-user` rc0；`add --quote "编造的引文" --confirm-user` rc3；`add` 缺 confirm rc3；`collect --plan-dir` 输出不得含“镜像不应入库”。
2. **rotation**：循环 add 200 条长引文（每条来源块都不同，可动态追加到 uslog），断言出现 `auth-explicit-part2.jsonl` 且所有 `authority/*.jsonl`/`*.md` ≤65536。
3. **tamper**：向 `authority/auth-explicit.md` 追加一行 → `check --strict` rc3；`check --fix` 后 rc0。
4. **idempotent**：连续两次 `render`，`sha256sum` 结果一致；重复 add 同一引文返回 DUPLICATE 且条目数不变。

脚本用 `python3 -I` 调用 CLI；失败时打印命令与 rc。结束时打印 `SMOKE PASS n/n` 或 `SMOKE FAIL`。
