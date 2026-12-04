---
name: sync-cleanup
agent: executor
description: 收尾清理|同步清理|垃圾清理|残留扫描|sync-cleanup。任务收尾/方案切换后扫描旧方案残留与任务垃圾，输出可审查盘点报告；当用户说"清理垃圾/同步对齐/残留没清掉/旧方案还在被用"，或执行期发生方案切换（新方案已落盘、旧方案条款仍散落 Skill 说明与文档）时触发。只盘点与判废登记，不物理删除受管文件、不动 git、不清空 trash。
allowed-tools: "Read, Write, Edit, Bash, Grep, Glob, Skill, TodoWrite"
user-invocable: true
model: sonnet
---

执行收尾同步清理：按 `references/protocol.md` 依次运行门① `scripts/check-sync-cleanup.sh --plan-dir <计划目录>` 与门② `scripts/sweep-garbage.sh --plan-dir <计划目录>`（dry-run 默认）；触发时机、字段映射、扫描面、判废与 SKIP 登记一律以该协议为准。
