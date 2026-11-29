# 审查报告模板（review 族共享，最小可复制骨架）

> 触发：执行审查类技能需要产出报告骨架，或核对输出格式时；关键词：review report 模板 审查报告

```md
# <对象> 审查报告

- 结论：APPROVED | CHANGES_REQUESTED | PARTIAL
- 审查者：<agent/skill> ｜ 被审版本：<path@sha/mtime>
- 覆盖维度：<逐项列出；未覆盖须写“未覆盖+原因”>

## 维度结果

| 维度 | 判定 | 证据（命令/输出摘要） | 失败处置 |
|---|---|---|---|
| <dim> | PASS/FAIL | `<cmd>` → <摘要> | — / CHANGES_REQUESTED 条目 |

## 问题清单（仅 CHANGES_REQUESTED 时）

`[P0|P1|P2] <file:line> — 问题 — 建议修法`

## 未验证项

- <项>：原因 + 补验命令
```

## 填写规则

- 每个维度必须给证据；无证据 = FAIL（禁止“看起来没问题”）。
- P0 必须阻断；APPROVED 不得含未关闭 P0。
- 结论与问题清单必须自洽：有 P0 → 不得 APPROVED。
