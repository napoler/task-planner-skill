# S3 planctl.py 单元检查点

- 2026-11-26T02:00:00+08:00 start — 开工；目标 planctl.py（4 件事），先读 600-700/1240-1310/1900-2005/2540-2630 及 plan-brief §4。
- 2026-11-26T02:06:00+08:00 item1 — spec_baseline known/required 扩展完成：新增 12 个 STR_FIELD，required 不变，id 前缀 MK*/SPEC-*/NA-*/SRC-*（兼容 SB*/none-justified）。
- 2026-11-26T02:08:00+08:00 item2 — render 基线表追加 4 列（槽/校验命令/适用S-unit/结果），前 5 列原序不动。
- 2026-11-26T02:10:00+08:00 item3 — verification.md 尾部 Rule 84.15 逐条核验表完成：仅 SPEC-* 行生成，观测=observed/结论=result，空值=待终验。
- 2026-11-26T02:12:00+08:00 item4 — 新子命令 spec-brief 完成：固定头/逐行 SPEC/无适用 none/固定回执尾；--sunit 缺省 all。
- 2026-11-26T02:14:00+08:00 schema — 实测 jsonschema 叠加校验拒绝新字段，按 2 文件上限同步 schemas/plan-state.schema.json 的 spec_baseline_item.properties（12 个可选 string）；存量 SB* 计划 validate 复验 PASS。
- 2026-11-26T02:16:00+08:00 verify — py_compile PASS；mktemp 夹具 add SPEC/NA/SRC/MK9 + validate PASS + 9 列表头 + 核验表 + spec-brief 三种分支 + MK 过滤回归 PASS；夹具已删除。
- 2026-11-26T02:16:30+08:00 status: done
