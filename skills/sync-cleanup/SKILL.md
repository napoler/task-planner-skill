---
name: sync-cleanup
agent: executor
description: 收尾清理|同步清理|垃圾清理|残留扫描|sync-cleanup。任务收尾/方案切换后扫描旧方案残留与任务垃圾，输出可审查盘点报告；当用户说"清理垃圾/同步对齐/残留没清掉/旧方案还在被用"，或执行期发生方案切换（新方案已落盘、旧方案条款仍散落 Skill 说明与文档）时触发。只盘点与判废登记，不物理删除受管文件、不动 git、不清空 trash。
user-invocable: true
model: sonnet
---

执行收尾同步清理：按 `references/protocol.md` 依次运行门① `scripts/check-sync-cleanup.sh --plan-dir <计划目录>` 与门② `scripts/sweep-garbage.sh --plan-dir <计划目录>`（dry-run 默认）；触发时机、字段映射、扫描面、判废与 SKIP 登记一律以该协议为准。

> 操作面通用禁令（三联：禁止项/为何错/正确替代）→ 详见 `../task-planner/references/review-prohibitions.md`；触发：执行门控、写文件、判废、放行或生成审查结论时 Read 该文件。

| 禁止项（本技能域内） | 为何错 | 正确替代 |
|---|---|---|
| 对判废清单里的受管文件执行物理删除或 git 清理 | 不可逆且绕过判废登记，现场丢失后无法定位 | 只输出盘点与判废登记；需删除时先取得用户显式授权并 dry-run |

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
