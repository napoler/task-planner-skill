<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Progress: task-skill-compliance-fix-20261129

- task_id: `task-skill-compliance-fix-20261129`
- 时间: created_at=2026-11-28T22:58:31Z / updated_at=2026-11-29T03:10:32Z

## Phase 状态
| id | status | tags |
|---|---|---|
| P1 | complete |  |
| P2 | complete |  |
| P3 | complete |  |
| P4 | complete |  |
| P5 | complete |  |
| P6 | complete |  |
| P7 | complete |  |

## Goals（证据锚）
- [goal:G1] VC-1/VC-2 命令输出
- [goal:G2] VC-3/VC-4

## 审计轮次
| round | verdict | by | C | I | W | at | tags |
|---|---|---|---|---|---|---|---|

## Delegations（派发登记）
| id | agent | scope | status | tags |
|---|---|---|---|---|

## Phase 执行明细
### Phase 1: 隔离与基线
- **Status:** complete
- **Started:** 2026-11-28T23:06:46Z
- Actions taken:
  - （本任务暂无动作记录）
- Files created/modified:
  - （本任务暂无文件记录）
- Test Results:
| Test | Input | Expected | Actual | Status |
|---|---|---|---|---|
| （本任务暂无测试结果） |  |  |  |  |

### Phase 2: B1 止血实施
- **Status:** complete
- **Started:** 2026-11-28T23:06:48Z
- Actions taken:
  - （本任务暂无动作记录）
- Files created/modified:
  - （本任务暂无文件记录）
- Test Results:
| Test | Input | Expected | Actual | Status |
|---|---|---|---|---|
| rsync exclude fixture | tmp 目录含 .backup/.git/install.log/.zcode/__pycache__ | 仅 refs/a.md 被复制 | 仅 rsync_dst/refs/a.md | PASS |
| backup root + settings lock | 临时 HOME/stub/settings | 备份落 TASK_PLANNER_BACKUP_ROOT；无 .lock 残留 | bk/foo-stub-* + 仅 settings.local.json | PASS |

### Phase 3: 回归与合并
- **Status:** complete
- **Started:** 2026-11-28T23:06:51Z
- Actions taken:
  - （本任务暂无动作记录）
- Files created/modified:
  - （本任务暂无文件记录）
- Test Results:
| Test | Input | Expected | Actual | Status |
|---|---|---|---|---|
| affected selftests | stage-advance/scope-boundary/verify-hooks/spec-baseline/verify-io/step-baseline | 全 PASS | 8/0,9/0,6/0,36/0,6/0,6/0 全 PASS | PASS |

### Phase 4: 清理 .backup 存量（已授权）
- **Status:** complete
- **Started:** 2026-11-28T23:34:22Z
- Actions taken:
  - （本任务暂无动作记录）
- Files created/modified:
  - （本任务暂无文件记录）
- Test Results:
| Test | Input | Expected | Actual | Status |
|---|---|---|---|---|
| .backup 清理 | source+4 槽 | 树内/槽内消失，归档在位 | 138M→0；归档 ~/.task-planner-backups/task-planner-20261129=138M；槽 7.0M | PASS |

### Phase 5: B2 小文件切分
- **Status:** complete
- **Started:** 2026-11-28T23:34:24Z
- Actions taken:
  - （本任务暂无动作记录）
- Files created/modified:
  - （本任务暂无文件记录）
- Test Results:
| Test | Input | Expected | Actual | Status |
|---|---|---|---|---|
| 拆分相关 selftest | lazy-refs/template-lifecycle/step-baseline/verify-hooks/research-channels | 全 PASS | 20/0,24/0,11/0,6/0,16/0 | PASS |

### Phase 6: B3 S90-01 路由表
- **Status:** complete
- **Started:** 2026-11-28T23:34:25Z
- Actions taken:
  - （本任务暂无动作记录）
- Files created/modified:
  - （本任务暂无文件记录）
- Test Results:
| Test | Input | Expected | Actual | Status |
|---|---|---|---|---|
| （本任务暂无测试结果） |  |  |  |  |

### Phase 7: 部署与终验
- **Status:** complete
- **Started:** 2026-11-28T23:34:27Z
- Actions taken:
  - 迁移批批次A：core critical-rules 拆 5 卷(≤26.6K)+索引5.4K+根兼容聚合105.5K；57 个脚本锚点改指 full；全量 selftest 运行中
  - 迁移批：core/dispatch/discipline 三单体已拆(5/5/12卷)+根 full 聚合+脚本锚点迁移，全量回归 124/125(仅基线 FAIL)；继续 plan-workflow 拆 3 卷+索引；模板 52.6K 登记机器消费豁免
  - 单源化：删除 4 full；新增 scripts/rules-lookup.sh（含 plan-workflow 前缀特例）；67 脚本改写；12 个 shim 消费测试修复；全量回归运行中
  - B3 完成（S82 11 技能折叠表+S86 共享模板）；模板分片装配试做后因 4 套测试断链回滚（check-template-principles/softonly/template-json/report-reviewability），模板保持 D4 豁免；已 push master 03cfb62b
  - S87 专项已委派独立会话 sess_6a9964e3-271f-41bb-b0ed-b0480859b675（worktree wt/task-skill-s87-20261129，只 merge 不部署）；模板装配二次评估：阻塞点=plan-template-kit registry BASE_TEMPLATE 校验与 4 套测试耦合，未再动
- Files created/modified:
  - （本任务暂无文件记录）
- Test Results:
| Test | Input | Expected | Actual | Status |
|---|---|---|---|---|
| verify.sh after batch2 | canonical + 4 slots | 不劣于 29/2 | 35 pass / 0 fail | PASS |
| five-slot deploy + verify | canonical + 5 slots | verify 不劣化 | 五槽 deployed（含 agents）；verify 40 pass / 0 fail | PASS |
| residue cleanup | source+5 slots | 无 .git/install.log/__pycache__/.zcode | 源 5.5M；五槽同步清理 | PASS |
| S92 after monolith migration | find references/templates >30KB | 仅机器模板例外 | 仅 templates/task_plan.md 52680（机器渲染资产，登记豁免） | PASS |
| full selftest x2 | 三个规则单体+plan-workflow 拆分 | FAIL 集==基线 | 124 PASS / 1 FAIL(execution-stability) x2 | PASS |
| single-source final | 全量 selftest --fresh | FAIL 集≤基线 | 125 PASS / 0 FAIL；lazyref 162/0；verify 40/0；五槽 full=0 | PASS |
| final state | full selftest + verify + push | 全绿并同步远端 | 125/125 PASS；verify 40/0；lazyref 163/0；full 副本=0；push e04ebb54 | PASS |

## 📚 必要知识储备使用记录
| Phase | 引用知识源 | 用途(决策/实现/验证) |
|---|---|---|
| （本任务暂无知识使用记录） |  |  |

## Error Log
| Timestamp | Error | Attempt | Resolution | Root Cause | Prevention | 触发命令/工具 |
|---|---|---|---|---|---|---|
| （本任务暂无错误记录） |  |  |  |  |  |  |

## 5-Question Reboot Check
| Question | Answer |
|---|---|
| （本任务暂无5Q 记录） |  |

---
## plan-resume 报告检查点
| plan-resume 报告路径 | 上次更新 |
|---|---|
| （本任务暂无plan-resume 检查点） |  |
