<!-- Rule 80 用户原话维：append-only。本文件由主进程单写，不参与 planctl render 覆盖。 -->
# 用户原话（task-tplsys-systematic-correction-20261127）

## #1 | 2026-11-27 | 新计划指令
> /task-planner 基于以上审计结果  创建计划进行系统性的纠正

### #1 理解镜像
> 对象=上一轮 tplsys 审计结论（分支 3b8a0219 落后 master 244 提交、R3/R5 缺口、R2/R4 策略冲突、INDEX 状态漂移）；目标=创建系统性纠正计划；范围=先出计划，不直接改生产代码/不部署；验收=计划含示例实物、逐项纠正单元、可执行 VC、worktree 实施路径与回归/部署/收口判据。

## #2 | 2026-11-27 | 策略裁决
> AskUserQuestion：对 tplsys 分支的 R2（生成前强制调研）和 R4（保存前用户授权、禁 silent 落盘）策略，纠正计划采用哪种口径？
> 用户选择：**全面纠正 (Recommended)** —— 采纳 R2/R4，改 Rule 34.7 为「研究前置/审后落盘/用户授权」，同步 kit/advisor、check-complete、selftest 与 registry；连同 R3/R5 与 INDEX 漂移一起系统纠正。

### #2 约束镜像
> 禁止直接 merge/cherry-pick 3b8a0219（会回退 master 的 JSON 模板体系）；必须在 master 现状上等价移植；实施阶段按项目铁律用 worktree 隔离，完成后回归+部署对账+合并回 master；未合并历史分支保留不丢弃。
