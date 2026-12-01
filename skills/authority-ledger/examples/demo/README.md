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
