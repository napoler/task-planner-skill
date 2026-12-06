# delivery-summary — task-gate-schema-consistency-20261206

## 1. 任务说明
按最新版 skill-fix 流程，修复已曝光的 task-planner 机械矛盾：attest 的 F7 门（check-research-footing.sh:796）读 `research[].note`，但 planctl 写前校验三面（schemas/plan-state.schema.json research_item additionalProperties:false、planctl_gates.py research 分支、planctl.py SECTION_DEFAULTS）均无 note，导致正规通道 rc=1 拒写、Agent 被迫直写 plan-state.json 台账（含 check-complete 期间 4 个轮次的存量 FAILOPEN waiver）。

## 2. 产出清单
| 产出 | 证据 |
|---|---|
| schemas/plan-state.schema.json research_item 加可选 note | VC1 夹具 rc=0+落库复验 |
| planctl_gates.py research 分支 known 加 note | py_compile+validate 全仓 66/66 过 |
| planctl.py SECTION_DEFAULTS research 加空串 | 主仓 master e13d15ed+部署位 schema note×3 |
| scripts/check-gate-schema-consistency.sh（新，三面对账门） | PASS 39 section/233 键；--warn/--dry-run 档 |
| scripts/selftest-gate-schema-consistency.sh（新，六断言） | PASS=6 FAIL=0 |
| design-schema-consistency.md（方案对比承接物） | brainstorming 通道收据在案 |

## 3. 审查信息
| 审查轮 | 结论 | 证据锚 |
|---|---|---|
| drift-checker | on_track（无 A+B 蔓延/worktree 合规） | subagent-state/2-drift-checker.md |
| general-coder S2/S4 回执 | done+主进程实跑复验全绿 | subagent-state 回执（8 字段契约） |
| general-reviewer CR round 1 | REJECTED（I-1 registry/I-2 接线/W-1 口径/W-2 变量名） | subagent-state/3-general-reviewer.md |
| general-reviewer CR round 2 | **APPROVED**（NC1-NC5 负控制全真） | subagent-state/3-general-reviewer.md round 2 段 |
| 门链实测 | attest 十轮锁定循环（F7/示例门/spec-baseline C4-C9/F4/delegation/decision 锚/B1 误报逐项真实拦截） | .plan-attestation+缓存 result |
| selftest 回归 | research 8/8+gate-schema 8/0+registry 5/0(162=162)+gate-schedule 30/30；chokepoints T04 两断言=master 存量失败（主仓对照同败） | run-selftests 输出 |
| 存量清账 | 66/66 validate+灵敏度抽查+246 条 waiver 对账（228 FAILOPEN=门兜底体例，D3 不追溯） | findings F3/F4/F5 |

## 3.1 需求覆盖核对（R-COVERAGE）

## 3.1 需求覆盖核对（R-COVERAGE）
| 需求 | 证据 | 状态 |
|---|---|---|
| R1 三面合法化 | VC1 pass（rc=0+落库+存量兼容） | 已覆盖 |
| R2 对账门 | VC2 pass（39 section/233 键+六断言） | 已覆盖 |
| R3 存量处置 | VC4 pass（清点+对账+verify 41/0） | 已覆盖 |

## 4. 风险点
- chokepoints T04 两断言为 master 存量失败（非本任务回归，主仓对照同败）
- 部署位 hook 缓存：install.sh 提示 restart agent tools 才加载新 hook 面（本任务未改 hook 配置，零影响）
- 对账门为新增面：未来 section 字段演进须三面同步（门会拦单面漂移——这正是目的）

## 5. 下一步建议
- **看 1**：观测期回归入口=stage2 观测计划 plans/task-gate-schema-consistency-20261206-rc 的 VC1 命令组（对账门+selftest+verify 三连），闲时定期重跑；判据见该计划 R1
- **动作 1**：未来新增 section 字段时三面同步（schema definitions/planctl_gates known/ENTRY_DEFAULTS），单面漂移会被 attest 锁定链新门 `[gate-schema]` 拦截（rc=1 拒锁），届时按门输出补齐缺面即可
- **动作 2**：对账门豁免注册表（ALLOWED_ASYMMETRY）新增条目须带日期理由，防止把真实漂移洗白为合法单边
- 全量 selftest 回归可在闲时复跑（本任务只跑相关面：research 8/8+gate-schema 8/0+registry 5/0+gate-schedule 30/30+planctl 系）
