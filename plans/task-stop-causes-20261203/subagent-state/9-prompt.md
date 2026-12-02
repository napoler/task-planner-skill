# S20/S21 派发材料包：PostToolUse 提醒改下一步 + 同态节流（逐字采用）

## 1. 目标与需求锚
提醒文案从"回写"导向改为"下一步命令"导向，并对同一状态重复提醒做节流。关联 VC6/VC3。
R1:「我发现最近经过更新后…频繁在没有真正解决问题前就停止…总是停在没有完成时候」；双锚=专档 #1。

## 2. 计划四文件契约
- task_plan: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/task_plan.md — 只读
- findings: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/findings.md — 可写=仅追加 `#### [sub:10-PTU] <标题>` 到 `## Research Findings` 段末,禁改既有内容
- progress: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/progress.md — 可写=仅当前 Phase 段「Actions What 行为留痕」段,禁改 Status/Started
- knowledge-brief: 同目录 knowledge-brief.md — 只读
- 唯一可改文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/zcode-posttooluse.sh

## 3. 编辑规格（逐字采用）
**① 文案（2 处，同串替换全部）**
old: `再继续。"`
new: `再继续（Rule 125：未达终态不收尾）。"`
（该串出现于 plan-compass findings/progress 两处 emit 文本末尾；只改这两处，其余不动。）

**② 回写分流块改下一步导向（1 处整块替换）**
old（整块，从 emit 起始行到末行）:
```
回写分流（Rule 19.6/19.7；JSON 权威源，4 个 MD=render 派生视图禁手工 Edit）:
1. 状态走 planctl：python3 <skill>/scripts/planctl.py phase-start|phase-done --id P<n>（Errors 一行摘要走 add --section errors）
2. 调研与结论 → planctl add --section research|decisions；动作与测试 → add --section actions|test_results（细节禁塞 task_plan 视图）
3. 变更后 python3 <skill>/scripts/planctl.py render 刷新派生视图 + TodoWrite / TaskUpdate 同步原生 Todo + bash <skill>/scripts/sync-todos.sh --index
```
new:
```
下一步（先执行再做别的；未达终态不收尾，Rule 125）:
1. 读 task_plan.md 顶部「▶ 现在做」并执行其命令（planctl add/set/phase-start/phase-done 后记得 render）
2. 调研与动作留痕 → planctl add --section research|decisions|actions|test_results（findings/progress 为派生视图，随 render 刷新）
3. 门/校验失败时：失败输出自带 [next] 命令，执行后重跑同一门即可
```

**③ 同态节流（新增函数 + 接线）**
在文件中合适位置（emit 回写分流/compass 提醒之前的公共路径）新增：
```bash
# [2026-12-03 task-stop-causes-20261203] 同态节流：同一 plan-state hash 的提醒只发一次，
# 减少每次工具调用后的收尾点噪音（12-02 实测 PostToolUse 8s 超时 42 次/天）。
_tp_ptu_suppress_repeat() {
  local _hash _flag
  _hash="$(sha256sum "$1" 2>/dev/null | awk '{print $1}')"; [ -n "$_hash" ] || return 1
  _flag="/tmp/task-planner-ptu-${_sid:-nosid}.hash"
  if [ -f "$_flag" ] && [ "$(cat "$_flag" 2>/dev/null)" = "$_hash" ] && [ "$(stat -c %Y "$1" 2>/dev/null)" = "$(stat -c %Y "$1" 2>/dev/null)" ]; then
    return 0
  else
    printf '%s' "$_hash" > "$_flag" 2>/dev/null || true
    return 1
  }
}
```
接线：在 emit「回写分流/下一步」块与两处 plan-compass 提醒之前，若 `_tp_ptu_suppress_repeat "<plan-state.json 绝对路径>"` rc=0 则跳过该次提醒 emit（升级警告不受节流影响）。

## 4. 验收标准
- [ ] `bash -n zcode-posttooluse.sh` rc=0
- [ ] `grep -c '未达终态不收尾' <文件>` ≥3（文案①×2 + ②块内 1）
- [ ] `grep -c '_tp_ptu_suppress_repeat' <文件>` ≥2（定义+接线）
- [ ] 实弹：连续两次触发同一提醒路径（同 plan-state），第二次不再输出"下一步（先执行再做别的…"块；plan-state 变更后恢复提醒
## 5. Scope
- 范围=仅本文件三处编辑；禁改既有其他行；禁 git add/commit/checkout/reset
## 6. 工作路径 / 时长
- worktree: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203；20 分钟
## 7. 返回格式(严格 8+1 字段)
```
status: done | partial | failed | timeout
acceptance: <n>/<total> - [1:PASS 2:PASS 3:PASS 4:PASS]
files: <绝对路径>(+N/-M); ...
evidence: <命令→关键输出行>; ...
checkpoint: <绝对路径> (status: done|failed)
findings_written: #### [sub:10-PTU] | none
blockers: none | <一句话>
confidence: HIGH | MED | LOW
spec_receipt: none
```
## 8. checkpoint 落盘路径(强制)
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/subagent-state/10-PTU.md（头部 status: 行；T5 最终结论=同一 8 字段块）
