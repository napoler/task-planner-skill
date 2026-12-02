status: done

## S20/S21 PTU 修改结果

### 改动
- `skills/task-planner/scripts/zcode-posttooluse.sh:314-327` — 新增 `_tp_ptu_suppress_repeat()` 同态节流函数（定义）；使用 `SID` 作为会话键（材料包示例写 `_sid`，脚本实际会话变量为 `SID`，为保证接线生效采用 `SID`）。
- `skills/task-planner/scripts/zcode-posttooluse.sh:329-344` — 优先级1 plan-sync 提醒接入节流：同 plan-state hash 时跳过 emit。
- `skills/task-planner/scripts/zcode-posttooluse.sh:370-376` — findings compass 正常提醒接入节流。
- `skills/task-planner/scripts/zcode-posttooluse.sh:402-408` — progress compass 正常提醒接入节流。
- 文案①：`再继续。"` → `再继续（Rule 125：未达终态不收尾）。"` 仅替换 plan-compass findings/progress 两处正常提醒（replace_all 后回退两处升级警告，净改 2 处）。
- 文案②：优先级1 回写分流块整体替换为“下一步（先执行再做别的；未达终态不收尾，Rule 125）”三步导向。

### 验收
1. PASS — `bash -n skills/task-planner/scripts/zcode-posttooluse.sh` rc=0
2. PASS — `grep -c '未达终态不收尾' skills/task-planner/scripts/zcode-posttooluse.sh` = 3（>=3）
3. PASS — `grep -c '_tp_ptu_suppress_repeat' skills/task-planner/scripts/zcode-posttooluse.sh` = 4（定义+3处接线，>=2）
4. PASS — 实弹（隔离 tmp plan，plan mtime 30min 前，SID=ptufix$$）：FIRST 输出 priority1 “下一步…” 块；SECOND 同 plan-state 无输出；MUTATE（plan-state.json 内容变更 + 重置 state）恢复输出 “下一步…” 块。证据：/tmp/ptu-test.hder2y 运行日志。

### T5 最终结论
status: done
acceptance: 4/4 - [1:PASS 2:PASS 3:PASS 4:PASS]
files: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/zcode-posttooluse.sh(+38/-10)
evidence: bash -n skills/task-planner/scripts/zcode-posttooluse.sh → EXIT:0; grep -c '未达终态不收尾' ... → 3; grep -c '_tp_ptu_suppress_repeat' ... → 4; smoke /tmp/ptu-test.hder2y → FIRST emits 下一步块, SECOND empty, MUTATE emits 下一步块
checkpoint: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/subagent-state/10-PTU.md (status: done)
findings_written: #### [sub:10-PTU]
blockers: none
confidence: HIGH
spec_receipt: none
