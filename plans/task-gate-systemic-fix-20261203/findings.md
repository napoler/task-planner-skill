<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-gate-systemic-fix-20261203

- task_id: `task-gate-systemic-fix-20261203`
- 时间: created_at=2026-12-03T02:31:44Z / updated_at=2026-12-04T16:35:02Z

## Requirements
- 一次性把门控体系的 15 条重大设计缺陷全部修复，不停留在表面；每条交付修复前失效证据、修复后拦截证据、部署位实测输出三样（用户 #2 逐字要求）
- 让每道检查挂在「不经过它就无法完成对应动作」的位置，并让跳过/降级/静默放行全部可见可审计（brief §1 根因）
- P1 建立 master 基线并落盘；改后全量自测失败集合不超过基线；单文件体量超标项放最后拆
- P2 三条轨道各自独立工作树并行，顺序执行各自 S 单元，全部合并回 master 后才做 P3 接线测试
- P5 深度阶段处理档位进锁、vc-pass 实跑、审计绑定、语义锁、权威账本与超大文件拆分；不做 Stop 阻断、不新增独立检查

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=30 must=2 ref=28 at=2026-12-03T02:58:51Z | spec-scan |  |
| F-ROOTCAUSE | [rootcause-followup:PASS] 门控体系六类根因已定案（扳机缺失/自证/静默豁免/超时放行/部署漂移/接线无测试），修复方案=15 条清单已获批（详见 plan-state requirements/decisions） | audit |  |
| F-INTENT-CHECKPOINT | [checkpoint] 挂起时 P5 进行中；工作树未提交变更为其他在途计划所有，本任务不触碰。 | intent-switch |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 调研门唯一调用点是 check-complete.sh:515/522（收尾），planctl init 与 phase-start 无前置校验；门的激励是「先干后补来源」 — brief.md:47 / check-complete.sh:522 / user-session-log.md #1
- ZCode PreToolUse matcher 不含 Bash（config.json:53）；zcode-pretooluse.sh:38 的 Bash 分支永不执行；register-hooks-cj.ts:139 注释说明未交给 ZCode — brief.md:86-90
- 日志证据：hook.run.failed timed_out → 20ms 后 tool.call.started（sess_127fd1b4，UTC 2026-12-01T17:04–17:06）；减重前 p95 已触发超时放行 — /home/terry/.zcode/cli/log/zcode-2026-12-02.jsonl:1
- 自测只验证检查脚本自身逻辑，从不验证检查是否被接上；需要 gate-schedule + 变异负控制才能证伪（条 13） — brief.md:55 / brief.md:96
- [spec-scan] n=30 must=2 ref=28 at=2026-12-03T02:58:51Z — spec-scan
- [rootcause-followup:PASS] 门控体系六类根因已定案（扳机缺失/自证/静默豁免/超时放行/部署漂移/接线无测试），修复方案=15 条清单已获批（详见 plan-state requirements/decisions） — audit
- [checkpoint] 挂起时 P5 进行中；工作树未提交变更为其他在途计划所有，本任务不触碰。 — intent-switch

## Technical Decisions
| Decision | Rationale |
|---|---|
|  | plans/task-gate-systemic-fix-20261203/user-session-log.md:81 逐字选择：写方案前 + 开工前；#4 纠正要求说清在哪一步 |
|  | plans/task-gate-systemic-fix-20261203/user-session-log.md:85 #5 批准授权③ 加 Bash、不加 Stop；plans/task-gate-systemic-fix-20261203/brief.md:13 不做清单 |
|  | plans/INDEX.md:1 多任务协调者补充要求；避免三轨各自半套接线（track-a/b/c-brief 同目录在案） |
|  | skills/task-planner/scripts/check-tier-consistency.sh:1 项目级 .zcode/plan-templates/ 存在时要求登记模板选择理由 |
|  | plans/task-gate-systemic-fix-20261203/user-session-log.md:85 #5 权威账本写引文须逐次确认；authority/inbox.md:2 agent 禁写 |
|  | skills/task-planner/scripts/check-plan-dispatch.sh:588 settle_phase 判据：Executor 行含主进程豁免否则要求 S-unit 表 |
|  | plans/task-gate-systemic-fix-20261203/evidence/VC9-baseline-diff.md:1 S5 遗留风险裁决：不为本单元扩 schema 面，YAGNI |
|  | plans/task-gate-systemic-fix-20261203/user-session-log.md:1 用户新指令与门控15缺陷修复无目标交集，按 Rule 102 D 类切换登记 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| planctl update 为整条替换语义（未提供字段静默置空），批量 status:done 更新把 S1-S43 元数据清空；已从 git HEAD 备份恢复 43 条。修复方向：update 未提供字段应 merge 保留或至少 stderr WARN | open |
| s_units 全 done 后 render 不再渲染该 Phase 的 S-unit 表，而 check-plan-dispatch 门仍要求表→attest 重锁永久 FAIL。门与渲染对已完成 Phase 口径不一致 | open |
| 主进程簿记调用用 >/dev/null 2>&1 吞掉 schema 拒绝输出+管道 tail 掩盖 rc，导致 ISSUE/ACT-032 三条写入被拒而误判为已登记（R6 违例，自纠）。教训：planctl 调用禁吞输出，失败必须可见 | fixed |
| RESEARCH-FOOTING F4 网络来源占比判据（≥50%）对纯内仓机制修复任务误拒：本任务 15 条全部为本仓机制问题（调研对象=本仓源码/日志/既有 selftest，无外部 API/库/协议依赖），research[] 4 条本地来源是完备且恰当的，但 F4 仍拒收口。门文案仅提供 non-engineering 标注（不实）与离线 probe（网络实际可用）两出口，缺「内仓来源充分」声明通道。活体判例=本计划 P6 收口 | open |

## Resources
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh:522
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:2917
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:2939
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:2828
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:560
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh:884
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh:51
- /home/terry/.zcode/cli/config.json:53
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/register-hooks-cj.ts:139
- /mnt/data/dev/task-planner-skill/skills/task-planner/install.sh:193
- /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:301
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/zcode-pretooluse.sh:38
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/zcode-posttooluse.sh:36
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-research-footing.sh:41
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh:520
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh:2557
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-plan-audit-gate.sh:46
- /home/terry/.zcode/cli/log/zcode-2026-12-02.jsonl:1

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
