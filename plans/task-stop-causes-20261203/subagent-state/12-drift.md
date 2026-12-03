# drift-checker 派发材料（2026-12-03 P5 执行期偏移检查）

## 背景
- 计划: plans/task-stop-causes-20261203（worktree: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203，分支 wt/task-stop-causes-20261203）
- 当前: P5 in_progress（S22-S25 已完成并复核；S26 双回归进行中；S27 部署待用户授权）
- 已批准计划边界（.zcode/plans/plan-sess_206eeb6c....md）: 不新增 Stop 门/不改 ZCode Stop 注册/不改 check-stop-guard.sh；不弱化质量门；复用 next_step/render/recover/planctl

## 待判内容
对照 user-session-log.md 五条原话（R1-R4 关键词：病因实证/两形态停点/按病因改造/严格标准已否决 Stop 门）：
1. P1-P4 落地物（planctl derive/四门 [next]/薄壳 Rule125/sessionstart 去诱导/posttooluse 节流/Rule125 条款）是否仍在目标卡范围内
2. P5 当前动作（selftest 三件套+双回归+部署待授权）是否仍在计划 S-unit 与 VC1-VC7 框架内
3. 有无范围扩大（改了计划外文件）或漂移（做的≠批准方案）
- git 参照: worktree git status/log --oneline -8；计划外新增文件需点名

## 判定
ALIGNED / DRIFTED(+哪条) / PARTIAL(+说明)；写检查点 subagent-state/13-DR.md；返回契约 8 字段。
