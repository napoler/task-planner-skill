# drift-checker 终验前检查（P5→收尾阶段切换）
对照 user-session-log.md 五条原话与当前 worktree 状态判定 ALIGNED/DRIFTED/PARTIAL：
- 改动全集 = git status/diff master 范围：P1-P4 机制 + P5 selftest 三件套 + 两轮回归修复（render 回写容错/纪元顺延 124→125/索引 Rule125 条目/三 selftest Total 格式）
- 判点：①全部改动是否仍在批准计划边界内（不碰 Stop 门/check-stop-guard.sh；不弱化质量门）②fix 轮是否引入超范围文件 ③纪元顺延是否属 Rule 125 落地的必要同步（lean-refine 判例同款）
检查点写 subagent-state/21-DR.md；返回 8 字段。
