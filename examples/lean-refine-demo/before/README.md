# Status Mapping（before）

| 输入 | 映射 |
|---|---|
| ok / OK / pass / PASS | PASS |
| warn / WARN / degraded | WARN |
| 其它 | FAIL |

> 兼容说明：`degraded` 也应视为 `FAIL`（早期版本口径）。

| 输入 | 映射 |
|---|---|
| ok / OK / pass / PASS | PASS |
| warn / WARN | WARN |
| degraded | FAIL |
| 其它 | FAIL |
