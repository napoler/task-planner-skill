# Lean Refine 报告 — demo（before → after）

> 本文件是「降复杂度精简」技能的可审查产出示例（Reality-check 实物）。
> 验证命令：`bash before/run.sh > /tmp/b.txt; bash after/run.sh > /tmp/a.txt; diff /tmp/b.txt /tmp/a.txt`

## 1. 摘要

| 指标 | before | after | 变化 |
|---|---|---|---|
| 文件数 | 5 | 5 | 持平 |
| 总行数（码+文档） | 66 | 42 | -24（-36%） |
| 状态映射实现副本 | 2 处 | 1 处（`common.sh`） | -1 |
| 无引用死函数 | 1（`format_legacy_row`） | 0 | -1 |
| 单调用点包装 | 1（`get_status`） | 0（就地内联） | -1 |
| README 映射表副本 | 2（口径漂移） | 1（与代码一致） | -1 |
| 行为输出差异 | — | — | 0（diff 为空） |

## 2. 候选清单

| ID | 类别 | 位置 | 证据 | 处置 | 理由 |
|---|---|---|---|---|---|
| C1 | D1 重复实现 | `before/report_status.sh` 的 `status_of` 与 `common.sh` 的 `normalize_status` | 两处 case 分支逐字相同；`grep -c 'case "$1" in'`=2 | SAFE-MERGE | 合并到唯一实现，两个入口共用 |
| C2 | D2 死代码 | `before/common.sh:format_legacy_row` | 全 demo 内引用数=1（仅定义） | SAFE-DELETE | 非公开、零调用方 |
| C3 | D3 过度抽象 | `before/common.sh:get_status` | 函数体仅转发 `normalize_status "$1"`，调用点 1 处 | SAFE-MERGE（内联） | 删一层无附加逻辑的包装 |
| C4 | D5 文档重复 | `before/README.md` 两张映射表 | 第二张与代码口径不一致（`degraded` 标 FAIL，代码为 WARN） | SAFE-MERGE | 保留与代码一致的一张，删除漂移副本 |
| C5 | D4 双源真相（评估后保留） | `run.sh` 的输入清单 | 输入清单同时出现在 `run.sh` 与 `run-demo` 命令中 | KEEP | 这是测试夹具而非生产双源，合并会降低可读性 |

## 3. 等价证据

- **等价证据 E1（行为输出）**：`before/run.sh` 与 `after/run.sh` 输出逐字节相同，`diff` 退出码 0。
- **等价证据 E2（接口面）**：两个入口脚本的文件名、参数形态（位置参数列表）、stdout 行格式（`name=STATUS` / `status[name]=STATUS`）未变；无公开函数导出面变化。
- **等价证据 E3（引用完整性）**：`after/` 内 `format_legacy_row`、`get_status` 引用数均为 0（无悬空引用）；`bash -n` 语法检查通过；README 映射表与 `common.sh` 分支一致。

## 4. 保留项（防「精简=删功能」）

| 保留项 | 原因 |
|---|---|
| `set -euo pipefail` | 错误必须曝光（禁静默降级），不属冗余 |
| 未知输入落 `FAIL` 的兜底分支 | 保守失败行为，删除会改变语义 |
| 两个入口脚本的分工 | 用户可见行为面，合并入口=改接口，超出精简边界 |
| `run.sh` 的固定输入清单 | 行为基线夹具，非冗余 |

## 5. 回滚方式

改动是纯文件级重组：`git checkout -- examples/lean-refine-demo/` 即可整体回滚；无数据/配置副作用。

## 6. 未处置（DEFER）

无。
