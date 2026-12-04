<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-gate-systemic-fix-20261203

- task_id: `task-gate-systemic-fix-20261203`
- 时间: created_at=2026-12-03T02:31:44Z / updated_at=2026-12-04T16:30:13Z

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
| 调研检查位置 = 写方案前 + 开工前（写阶段拆分时拦一次、上锁时一次、phase-start 首个阶段一次；⑥ 保留作复核） | user-session-log.md #5 逐字选择：写方案前 + 开工前；#4 纠正要求说清在哪一步 |
| 不注册 Stop、不做 Stop 阻断；只把既有检查接到该在的步骤，不新增独立检查 | user-session-log.md #5 批准授权③ 加 Bash、不加 Stop；brief.md §1 不做清单 |
| P2 三轨各在独立 worktree 顺序执行、轨间并行；A/B/C 全部合并后才做 P3 接线测试 | coordinator 补充要求；避免三轨各自半套接线 |
| [template-select] general 兜底理由：本任务是技能门控机制修复（shell/python CLI），无同型 variant；按 Rule 34.3② 评估后登记豁免 | 项目级 .zcode/plan-templates 存在，check-tier-consistency 要求登记选择理由 |
| 第 14 条权威账本入账由主进程执行、不设 S 单元；写前须用户确认逐字引文 | user-session-log.md #5 仍需逐次确认权威账本写引文 |
| P4/P6 由主进程执行、只设 VC；Plan Writer 保留两个非派发标记 S 单元仅为满足 check-plan-dispatch 的「派发型 Phase 必附 S-unit 表」机械门 | check-plan-dispatch.sh settle_phase：有 **Executor:** 行且无 主进程 即要求 S-unit 表 |
| goal_verdict 的 OBJECT_FIELD_SPECS 暂不扩字段（result/summary 写入仍被 schema 拒）；渲染块已可读全部键，收口全量回归若有真实拦截再扩 | S5 遗留风险3 裁决：避免为本单元扩 schema 面，YAGNI |
| [intent-switch] 2026-12-03 本会话目标切换至 task-analysis-delegation-20261203（思考型工作委派通用机制）；旧计划 task-gate-systemic-fix-20261203 挂起于 P5，断点=最近 wip 187aed58；未完成任务保留不改。 | 用户新指令与门控15缺陷修复无目标交集，按 Rule 102 D 类切换登记。 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| planctl update 为整条替换语义（未提供字段静默置空），批量 status:done 更新把 S1-S43 元数据清空；已从 git HEAD 备份恢复 43 条。修复方向：update 未提供字段应 merge 保留或至少 stderr WARN | open |
| s_units 全 done 后 render 不再渲染该 Phase 的 S-unit 表，而 check-plan-dispatch 门仍要求表→attest 重锁永久 FAIL。门与渲染对已完成 Phase 口径不一致 | open |
| 主进程簿记调用用 >/dev/null 2>&1 吞掉 schema 拒绝输出+管道 tail 掩盖 rc，导致 ISSUE/ACT-032 三条写入被拒而误判为已登记（R6 违例，自纠）。教训：planctl 调用禁吞输出，失败必须可见 | fixed |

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
