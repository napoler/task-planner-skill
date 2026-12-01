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
