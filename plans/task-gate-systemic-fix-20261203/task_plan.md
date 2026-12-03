<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-gate-systemic-fix-20261203

- task_id: `task-gate-systemic-fix-20261203`
- 时间: created_at=2026-12-03T02:31:44Z / updated_at=2026-12-03T06:17:52Z
template_type: general
template_ref: skills/task-planner/templates/json/task_plan.template.json
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：完成 P4；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py phase-done --plan-dir /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203 --id P4


## 🎯 用户需求原文
- **R1（目标）** 一次性把门控体系的 15 条重大设计缺陷全部修复，不停留在表面；每条交付修复前失效证据、修复后拦截证据、部署位实测输出三样（用户 #2 逐字要求）
- **R2（目标）** 让每道检查挂在「不经过它就无法完成对应动作」的位置，并让跳过/降级/静默放行全部可见可审计（brief §1 根因）
- **R3（手段）** P1 建立 master 基线并落盘；改后全量自测失败集合不超过基线；单文件体量超标项放最后拆
- **R4（手段）** P2 三条轨道各自独立工作树并行，顺序执行各自 S 单元，全部合并回 master 后才做 P3 接线测试
- **R5（手段）** P5 深度阶段处理档位进锁、vc-pass 实跑、审计绑定、语义锁、权威账本与超大文件拆分；不做 Stop 阻断、不新增独立检查

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | SP/OS 实际激活（具体步骤） | [ ] | 必须实际调用 Superpowers 或 OpenSpec 具体步骤并记录 [sp-activate:<brainstorming｜writing-plans｜openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] artifact=<非空产物路径>（或 [os-activate:...]）；仅探测/N/A 不通过 |
| B8 | worktree核验或EXEMPT声明 | [ ] | 实现类需worktree；明确豁免写EXEMPT |
| B9 | Git基线快照（首次写入前） | [ ] | B9证据读.git-baseline.json |
| B12 | SP/OS 技能承接收据（技能->产物） | [ ] | 必须实际调用 SP/OS 具体步骤并记录 [sp-os-receipt] <skill> -> <artifact>（含 -> 或 →，产物非空）；裸探针可达/SP/OS:N/A 不通过 |
| B13 | Spec路由命中终判 | [ ] | 命中路由须有route-receipts.jsonl末行 |
| B14 | 根因/风险线索包或N/A | [ ] | 修复类PASS+后续任务；非修复类N/A+理由 |
| B19 | 规范基线扫描 | [ ] | spec-scan/.spec-baseline侧车 |

### 每个 Phase（开工→翻转）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| R1 | 开工前回顾本Phase服务哪条原话 | [ ] | 重读user-session-log最新条目；偏离先纠正再开工 |
| B1 | 修改后验证留痕 | [ ] | 无改动写[recheck:N/A] |
| B10 | Git修改后备份（S-unit/Phase） | [ ] | 侧车有checkpoint |
| B11 | Git差异分析与处置（unresolved=0） | [ ] | last_diff.unresolved=0 |

### 收尾期（outcome 前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| B3 | 终验VC全部通过 | [ ] | 全部VC pass |
| B4 | 收尾回读对账 | [ ] | 全量回读专档#1→最新 |
| B7 | 对齐核查 | [ ] | 复用ALIGN-ANCHOR门 |
| B17 | 口径对齐 | [ ] | [align-final:PASS] |
| B18 | 垃圾清理（仅Skill说明MD旁注） | [ ] | [cleanup-final:PASS];代码注释不清理 |
| B5 | Todo/索引终态 | [ ] | INDEX列出本计划 |
| B16 | 合并回主分支+回归核验 | [ ] | merge --no-ff+worktree清理+回归不增FAIL |
| B19F | 规范基线终验 | [ ] | .spec-final.json PASS |

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 一次性把门控体系的 15 条重大设计缺陷全部修复，不停留在表面；每条交付修复前失效证据、修复后拦截证据、部署位实测输出三样（用户 #2 逐字要求） | VC1, VC9, VC13, VC14 |  |
| R2 | 目标 | 让每道检查挂在「不经过它就无法完成对应动作」的位置，并让跳过/降级/静默放行全部可见可审计（brief §1 根因） | VC3, VC4, VC5, VC7, VC8, VC10 |  |
| R3 | 手段 | P1 建立 master 基线并落盘；改后全量自测失败集合不超过基线；单文件体量超标项放最后拆 | VC1, VC2, VC9, VC12 |  |
| R4 | 手段 | P2 三条轨道各自独立工作树并行，顺序执行各自 S 单元，全部合并回 master 后才做 P3 接线测试 | VC6 |  |
| R5 | 手段 | P5 深度阶段处理档位进锁、vc-pass 实跑、审计绑定、语义锁、权威账本与超大文件拆分；不做 Stop 阻断、不新增独立检查 | VC11, VC12 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | brief §2 的 15 条每条交三样证据：修复前怎样失效、修复后同样操作如何被拦住/记录/不超时、部署位实测输出 |  |  |
| G2 | 调研门在写阶段拆分（add/update/set 的 phases 段）、上锁前、开工首阶段各拦一次；outcome=COMPLETE 必须先过 check-complete.sh |  |  |
| G3 | 所有 SKIP/DOWNGRADE/FORCE/FAILOPEN/LEGACY 写 gate-waivers.jsonl；ZCode hook 配置入库、Bash 注册、五个部署位 verify 0 fail、24h 日志超时为 0 |  |  |
| G4 | 每道检查构造应被拒的例子真跑那一步断言被拒；再做去掉接线的变异副本并断言测试自身失败（含变异负控制） |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 15 条逐条闭环 | brief §2 的 15 条每条交三样证据：修复前怎样失效、修复后同样操作如何被拦住/记录/不超时、部署位实测输出 | bash skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203 && grep -c '3 样' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/fifteen-items-evidence.md | S46, S47 | pending |
| G2 | 检查挂在必经点 | 调研门在写阶段拆分（add/update/set 的 phases 段）、上锁前、开工首阶段各拦一次；outcome=COMPLETE 必须先过 check-complete.sh | bash skills/task-planner/scripts/selftest-planctl-chokepoints.sh && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC3-chokepoints.log | S1, S2, S3, S4 | pending |
| G3 | 留痕与部署位实测 | 所有 SKIP/DOWNGRADE/FORCE/FAILOPEN/LEGACY 写 gate-waivers.jsonl；ZCode hook 配置入库、Bash 注册、五个部署位 verify 0 fail、24h 日志超时为 0 | test -s /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/gate-waivers.jsonl && grep -q 'waiver' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC5-waiver.log | S20, S24, S25, S27, S28, S29 | pending |
| G4 | 接线行为可证伪 | 每道检查构造应被拒的例子真跑那一步断言被拒；再做去掉接线的变异副本并断言测试自身失败（含变异负控制） | bash skills/task-planner/scripts/selftest-gate-schedule.sh && grep -q '变异负控制' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC7-gate-schedule.log | S32, S33 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S48, S49 | VC1, VC2 | 准备：master 基线自测、建计划、规范扫描与上锁 | 2026-12-03T03:05:56Z |  |
| P2 | complete | S1, S2, S3, S4, S5, S6, S7, S8, S9, S10, S11, S12, S13, S14, S15, S16, S17, S18, S19, S20, S21, S22, S23, S24, S25, S26, S27, S28, S29, S30, S31 | VC3, VC4, VC5, VC6 | 止血·三轨并行 | 2026-12-03T06:17:29Z |  |
| P3 | complete | S32, S33 | VC7, VC8 | 接线测试（条 13） | 2026-12-03T06:17:44Z |  |
| P4 | in_progress | S46 | VC9, VC10 | 止血收口（主进程：合并、全量回归、部署五位、运行时口径复测） | 2026-12-03T06:17:51Z |  |
| P5 | pending | S34, S35, S36, S37, S38, S39, S40, S41, S42, S43, S44, S45 | VC11, VC12 | 深度阶段（条 7/8/9/10/15） |  |  |
| P6 | pending | S47 | VC13, VC14 | 终验（主进程：逐条三样证据、收尾检查、完成） |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC9, VC13, VC14 |
| R2 | VC3, VC4, VC5, VC7, VC8, VC10 |
| R3 | VC1, VC2, VC9, VC12 |
| R4 | VC6 |
| R5 | VC11, VC12 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | P1 基线落盘：master 全量自测失败集合已记录，plan-state 计划骨架字段齐备（规范基线 SPEC-1/SPEC-2 已绑定） | test -s /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/baseline-selftest.log && grep -qE 'FAIL｜pass' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/baseline-selftest.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC1.log |
| VC2 | P1 规范扫描与上锁：spec-scan 回执存在、门控选择理由在案、计划已上锁 | test -s /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/.spec-scan.json && grep -q 'template-select' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/task_plan.md | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC2.log |
| VC3 | 轨 A 调研门四调用点行为断言：无来源工程计划 add/update/set phases 与首次 phase-start 均 rc=3；--only F1 与 outcome 绑定断言通过 | bash skills/task-planner/scripts/selftest-planctl-chokepoints.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC3-chokepoints.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC3-chokepoints.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC3.log |
| VC4 | 轨 B hook 延迟与配置注册：四个 zcode hook 单次解析/快路径；p95≤300ms；hooks.zcode.json 含 Bash 且无 Stop | bash skills/task-planner/scripts/selftest-hook-latency.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC4-latency.log && grep -q 'p95' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC4-latency.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC4.log |
| VC5 | 轨 C 留痕：gate-waivers.jsonl 存在且覆盖 SKIP/FORCE/DOWNGRADE/FAILOPEN/LEGACY；收尾报告列出豁免汇总 | bash skills/task-planner/scripts/selftest-waiver-log.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC5-waiver.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC5-waiver.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC5.log |
| VC6 | 三轨全部合并回 master：三个分支的 S 单元状态均为 complete、worktree 已清理、回归无新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --only dispatch > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC6-merge.log && grep -q 'pass' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC6-merge.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC6.log |
| VC7 | gate-schedule.tsv 声明每道门的位置与模式，selftest-gate-schedule.sh 含去掉接线即失败的变异负控制 | bash skills/task-planner/scripts/selftest-gate-schedule.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC7-gate-schedule.log && grep -q '变异负控制' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC7-gate-schedule.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC7.log |
| VC8 | 部署位形态与 hook 契约：ZCode 薄壳补齐四锚字面串且删无效 hooks 块；五个部署位 verify.sh 0 fail | bash skills/task-planner/scripts/selftest-deployed-form.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC8-deployed.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC8-deployed.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC8.log |
| VC9 | 全量自测失败集合不超过 master 基线（run-selftests --fresh 对比 baseline-selftest.log） | bash skills/task-planner/scripts/run-selftests.sh --fresh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC9-regression.log && diff -u /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/baseline-selftest.log /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC9-regression.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC9.log |
| VC10 | 部署后 24 小时 ZCode 日志中 hook 检查超时次数为 0（基线 303 次/3 天） | grep -c 'hook.run.failed timed_out' /home/terry/.zcode/cli/log/zcode-2026-12-04.jsonl > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC10-timeout.log && grep -q '^0$' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC10-timeout.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC10.log |
| VC11 | 档位进锁/降档留痕、vc-pass --run 实跑并记输出哈希、audit-add 绑定审计输出、语义锁写 plan-drift.jsonl 均已接线 | bash skills/task-planner/scripts/selftest-planctl-chokepoints.sh > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC11-deep.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC11-deep.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC11.log |
| VC12 | 超大文件按功能拆分后命令行用法逐字不变，全量自测零新增 FAIL | python3 -m py_compile skills/task-planner/scripts/planctl.py && bash skills/task-planner/scripts/run-selftests.sh --only dispatch > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC12-split.log && grep -q 'pass' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC12-split.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC12.log |
| VC13 | 15 条逐条三样证据齐全：每条含修复前失效、修复后拦截/记录/不超时、部署位实测输出各一段 | test -s /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/fifteen-items-evidence.md && grep -c '### ' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/fifteen-items-evidence.md | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC13.log |
| VC14 | 收尾检查通过（check-complete.sh rc=0），主进程完成合并、部署五位对账与运行时口径复测 | bash skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203 > /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC14-final.log && grep -q 'PASS' /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC14-final.log | /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203/evidence/VC14.log |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE1 | skills/task-planner/config/gate-schedule.tsv（节选，TAB 分隔） | TSV（TAB 分隔，五列） | VC7 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE2 | gate-waivers.jsonl 一行样例（落位：计划目录下，与本 plan-state.json 同目录） | JSONL（每行一个 JSON 对象） | VC5 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE3 | skills/task-planner/config/hooks.zcode.json（节选） | JSON（单对象） | VC4, VC8 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE1 · skills/task-planner/config/gate-schedule.tsv（节选，TAB 分隔）
- **格式**：TSV（TAB 分隔，五列）
- **对应 VC**：VC7

**完整示例（可直接查看）**：

# gate	checkpoint	mode	protected_action	fails_when
check-research-footing.sh--F1	write-phases;attest;phase-start(first)	enforce	写阶段拆分;上锁;开工	工程面计划无 resources 或 locator 不可解析
check-complete.sh	outcome=COMPLETE	enforce	声明完成	任一硬门 rc=1
check-tier-consistency.sh	attest;outcome=COMPLETE	enforce	上锁;声明完成	档位与体量错配
check-gate-degraded.sh	outcome=COMPLETE	enforce	声明完成	存在未留痕的降级

**可复用模板（占位符版）**：

# gate	checkpoint	mode	protected_action	fails_when
check-decision-evidence.sh	outcome=COMPLETE	enforce	声明完成	决策缺第一手证据锚
check-plan-audit-gate.sh	attest	enforce	上锁	必审计划无独立审计记录

### 示例 OE2 · gate-waivers.jsonl 一行样例（落位：计划目录下，与本 plan-state.json 同目录）
- **格式**：JSONL（每行一个 JSON 对象）
- **对应 VC**：VC5

**完整示例（可直接查看）**：

{"at":"2026-12-03T10:00:00+08:00","gate":"check-research-footing.sh","kind":"SKIP","via":"RESEARCH_FOOTING_SKIP=1","authorized":false,"sid":"cec009fa"}

**可复用模板（占位符版）**：

{"at":"2026-12-03T11:30:00+08:00","gate":"check-complete.sh","kind":"FAILOPEN","via":"check-state-consistency.sh missing (gate script absent)","authorized":true,"sid":"cec009fa"}

### 示例 OE3 · skills/task-planner/config/hooks.zcode.json（节选）
- **格式**：JSON（单对象）
- **对应 VC**：VC4, VC8

**完整示例（可直接查看）**：

{"events":{"PreToolUse":[{"matcher":"Write|Edit|Bash|Agent|CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet","hooks":[{"type":"command","command":"bash ${TASK_PLANNER_ROOT}/scripts/zcode-pretooluse.sh","timeout":8}]}]}}

**可复用模板（占位符版）**：

{"events":{"UserPromptSubmit":[{"hooks":[{"type":"command","command":"bash ${TASK_PLANNER_ROOT}/scripts/zcode-userpromptsubmit.sh","timeout":8}]}]}}

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 准备：master 基线自测、建计划、规范扫描与上锁
- **Status:** complete
- **Started:** 2026-12-03T03:05:56Z
- **Executor:** general-coder
- **R 锚定**：R1
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-1.1: VC1（Phase 1 验证契约映射）
- [ ] V-1.2: VC2（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S48 | [P1] P1 master 基线自测落盘 | general-coder | skills/task-planner/scripts/run-selftests.sh | baseline-selftest.log 落盘且失败集合记录完整 | 10min | 0f/0l/10min | 无 | - | pending |
| S49 | [P1] P1 计划骨架写入、spec-scan 与上锁 | general-coder | skills/task-planner/scripts/planctl.py,skills/task-planner/scripts/attest-plan.sh | .spec-scan.json 存在；template-select 理由在案；attest rc=0 | 10min | 2f/40l/10min | 无 | - | pending |

### Phase 2: 止血·三轨并行
- **Status:** complete
- **Started:** 2026-12-03T06:17:29Z
- **Executor:** general-coder
- **R 锚定**：R2
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-2.1: VC3（Phase 2 验证契约映射）
- [ ] V-2.2: VC4（Phase 2 验证契约映射）
- [ ] V-2.3: VC5（Phase 2 验证契约映射）
- [ ] V-2.4: VC6（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P2] 轨A A-1 check-research-footing 新增 --only | general-coder | skills/task-planner/scripts/check-research-footing.sh | 不带 --only 行为逐字一致；--only F1 rc 0/1/2 三态断言 | 15min | 1f/70l/15min | 无 | - | pending |
| S2 | [P2] 轨A A-2 planctl 调研门 helper + 四调用点 | general-coder | skills/task-planner/scripts/planctl.py | add/update/set phases 与首次 phase-start 无来源 rc=3 | 15min | 1f/70l/15min | 无 | - | pending |
| S3 | [P2] 轨A A-3 attest 锁前调研门 + 八 skip 留痕 | general-coder | skills/task-planner/scripts/attest-plan.sh | F1 FAIL 拒绝上锁；--skip-* 各记一行账本 | 10min | 1f/30l/10min | 无 | - | pending |
| S4 | [P2] 轨A A-4 outcome=COMPLETE 绑定收尾检查 | general-coder | skills/task-planner/scripts/planctl.py | check-complete rc!=0 时 rc=3；--force-unverified 记 FORCE 账本 | 15min | 1f/80l/15min | 无 | - | pending |
| S5 | [P2] 轨A A-6 I12 render 全量终验块 | general-coder | skills/task-planner/scripts/planctl.py | goal_verdict 非空时输出独立块，既有渲染行不变 | 10min | 1f/30l/10min | 无 | - | pending |
| S6 | [P2] 轨A A-8 新建 chokepoints 自测与 registry | general-coder | skills/task-planner/scripts/selftest-planctl-chokepoints.sh,skills/task-planner/scripts/selftest-registry.tsv | 七项断言 rc 与 outcome.verified 字段逐项核对 | 15min | 2f/90l/15min | 无 | - | pending |
| S7 | [P2] 轨A A-8 outcome 绑定与 attest 断言补全 | general-coder | skills/task-planner/scripts/selftest-planctl-chokepoints.sh | rc=1 桩拒绝写入；rc=0 桩 verified.rc==0；force 桩 forced==true | 15min | 1f/80l/15min | 无 | - | pending |
| S8 | [P2] 轨A 回归夹具修复（每次≤2 文件） | general-coder | skills/task-planner/scripts/selftest-research-sufficiency.sh,skills/task-discipline/references/critical-rules-discipline-part10.md | 工程面夹具补可解析 resource；Rule 97.9.3 接线说明一行 | 15min | 2f/60l/15min | 无 | - | pending |
| S9 | [P2] 轨B zcode-pretooluse 减重 | general-coder | skills/task-planner/scripts/zcode-pretooluse.sh | 单次解析、快路径退出、Bash 无写入早退；语义不变 | 15min | 1f/80l/15min | 无 | - | pending |
| S10 | [P2] 轨B zcode-posttooluse 减重 | general-coder | skills/task-planner/scripts/zcode-posttooluse.sh | plan-state 指针优先，去掉每次全目录扫描 | 10min | 1f/50l/10min | 无 | - | pending |
| S11 | [P2] 轨B sessionstart+userpromptsubmit 减重 | general-coder | skills/task-planner/scripts/zcode-sessionstart.sh,skills/task-planner/scripts/zcode-userpromptsubmit.sh | 两次 hook 快路径退出、无全目录扫描 | 15min | 2f/80l/15min | 无 | - | pending |
| S12 | [P2] 轨B 最慢两处被调子脚本性能 | general-coder | skills/task-planner/scripts/check-scope.sh,skills/task-planner/scripts/resolve-plan-dir.sh | 按量测取最慢两处优化，语义不变，延迟复测 | 15min | 2f/60l/15min | 无 | - | pending |
| S13 | [P2] 轨B 新建 hook-latency 自测与 registry | general-coder | skills/task-planner/scripts/selftest-hook-latency.sh,skills/task-planner/scripts/selftest-registry.tsv | p95 超 300ms 即 FAIL；registry 追加一行 | 15min | 2f/90l/15min | 无 | - | pending |
| S14 | [P2] 轨B 新建 hooks.zcode.json 配置 | general-coder | skills/task-planner/config/hooks.zcode.json | PreToolUse matcher 含 Bash、无 Stop；timeout=8 | 5min | 1f/40l/5min | 无 | - | pending |
| S15 | [P2] 轨B install.sh --register-hooks zcode | general-coder | skills/task-planner/install.sh | --dry-run 默认；按 command 去重、保留第三方、原子写 | 15min | 1f/100l/15min | 无 | - | pending |
| S16 | [P2] 轨B verify.sh 按契约对账 | general-coder | skills/task-planner/lib/verify.sh | hooks.zcode.json 不一致即 fail；删除 hint-only 段 | 15min | 1f/60l/15min | 无 | - | pending |
| S17 | [P2] 轨B 薄壳模板删 hooks 块并补四锚(I10) | general-coder | skills/task-planner/lib/install-stub.sh | 四锚字面串可 grep；无无效 hooks 声明 | 10min | 1f/30l/10min | 无 | - | pending |
| S18 | [P2] 轨B 新建 hook-contract 自测与 registry | general-coder | skills/task-planner/scripts/selftest-hook-contract.sh,skills/task-planner/scripts/selftest-registry.tsv | 配置/安装器/verify 三方契约逐项断言 | 15min | 2f/90l/15min | 无 | - | pending |
| S19 | [P2] 轨B 新建 deployed-form 自测与 registry | general-coder | skills/task-planner/scripts/selftest-deployed-form.sh,skills/task-planner/scripts/selftest-registry.tsv | 部署位夹具实跑一遍，四锚与薄壳形态通过 | 15min | 2f/80l/15min | 无 | - | pending |
| S20 | [P2] 轨C 新建 waiver-log.sh 账本库 | general-coder | skills/task-planner/scripts/lib/waiver-log.sh | record 子命令 rc 恒 0；gate-waivers.jsonl 逐行合法 JSON | 15min | 1f/90l/15min | 无 | - | pending |
| S21 | [P2] 轨C decision-evidence + availability-claims 留痕 | general-coder | skills/task-planner/scripts/check-decision-evidence.sh,skills/task-planner/scripts/check-availability-claims.sh | 两处放行分支各写一行账本；I6 扫描面复核 | 10min | 2f/40l/10min | 无 | - | pending |
| S22 | [P2] 轨C tier-consistency + plan-dispatch 放行留痕 | general-coder | skills/task-planner/scripts/check-tier-consistency.sh,skills/task-planner/scripts/check-plan-dispatch.sh | ENFORCE=off / rc=2 放行各写一行账本 | 10min | 2f/20l/10min | 无 | - | pending |
| S23 | [P2] 轨C plan-audit-gate rc=2 放行留痕 | general-coder | skills/task-planner/scripts/check-plan-audit-gate.sh | rc=2 分支写一行账本；档位声明语义不变 | 5min | 1f/10l/5min | 无 | - | pending |
| S24 | [P2] 轨C check-complete 十余处 fail-open 留痕 | general-coder | skills/task-planner/scripts/check-complete.sh | 每处放行分支调用账本；门脚本缺失不再静默 | 15min | 1f/60l/15min | 无 | - | pending |
| S25 | [P2] 轨C 豁免汇总 + 七处关键门缺失改失败 + 接 gate-degraded | general-coder | skills/task-planner/scripts/check-complete.sh | 收尾报告列出豁免；七处缺失 rc=1；gate-degraded 有调用方 | 15min | 1f/70l/15min | 无 | - | pending |
| S26 | [P2] 轨C check-verdict 接入合适位置 | general-coder | skills/task-planner/scripts/check-verdict.sh | 读懂判定对象并接入；接不上则只回报不改 | 10min | 1f/20l/10min | 无 | - | pending |
| S27 | [P2] 轨C 新建 waiver-log 自测与 registry | general-coder | skills/task-planner/scripts/selftest-waiver-log.sh,skills/task-planner/scripts/selftest-registry.tsv | 五类 kind 逐类断言；缺账本库时调用方不报错 | 15min | 2f/90l/15min | 无 | - | pending |
| S28 | [P2] 轨C I6 复现与修复 | general-coder | skills/task-planner/scripts/check-availability-claims.sh | 缺陷描述段不再被扫描面排除；复现不了则不改 | 15min | 1f/40l/15min | 无 | - | pending |
| S29 | [P2] 轨C I9 复现与修复 | general-coder | skills/task-planner/scripts/git-baseline.sh | 本计划目录簿记文件不再自动豁免；复现不了则不改 | 15min | 1f/40l/15min | 无 | - | pending |
| S30 | [P2] 轨C I2 复现与修复 | general-coder | skills/task-planner/scripts/init-session.sh,skills/task-planner/scripts/lane-detect.sh | lane fallback 收窄到本计划 scope；复现不了则不改 | 15min | 2f/30l/15min | 无 | - | pending |
| S31 | [P2] 轨C 两处悬空引用路径修正 | general-coder | skills/verification-gate/SKILL.md,skills/longform-continuity/SKILL.md | 两处引用路径在源码仓库可解析 | 5min | 2f/2l/5min | 无 | - | pending |

### Phase 3: 接线测试（条 13）
- **Status:** complete
- **Started:** 2026-12-03T06:17:44Z
- **Executor:** general-coder
- **R 锚定**：R2
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-3.1: VC7（Phase 3 验证契约映射）
- [ ] V-3.2: VC8（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S32 | [P3] 新建 gate-schedule.tsv 门位声明表 | general-coder | skills/task-planner/config/gate-schedule.tsv | 每道门一行：checkpoint/mode/protected_action/fails_when | 10min | 1f/20l/10min | 无 | - | pending |
| S33 | [P3] 新建 gate-schedule 自测（含变异负控制）与 registry | general-coder | skills/task-planner/scripts/selftest-gate-schedule.sh,skills/task-planner/scripts/selftest-registry.tsv | 应拒例真跑被拒；去掉接线副本令测试自身失败 | 15min | 2f/100l/15min | 无 | - | pending |

### Phase 4: 止血收口（主进程：合并、全量回归、部署五位、运行时口径复测）
- **Status:** in_progress
- **Started:** 2026-12-03T06:17:51Z
- **Executor:** executor
- **R 锚定**：R3
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-4.1: VC9（Phase 4 验证契约映射）
- [ ] V-4.2: VC10（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S46 | [P4] 主进程执行：三轨合并、全量回归、部署五位、运行时口径复测（非派发） | executor | - | 三轨 worktree 已合并清理；VC9/VC10 逐条复验 | 0min | 0f/0l/0min | 无 | - | pending |

### Phase 5: 深度阶段（条 7/8/9/10/15）
- **Status:** pending
- **Started:** 
- **Executor:** general-coder
- **R 锚定**：R5
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-5.1: VC11（Phase 5 验证契约映射）
- [ ] V-5.2: VC12（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S34 | [P5] 条7 档位进锁 + 降档 --downgrade --reason 留痕 | general-coder | skills/task-planner/scripts/planctl.py | 降档须带理由并写账本；check-complete 复核 tier | 15min | 1f/95l/15min | 无 | - | pending |
| S35 | [P5] 条8 vc-pass --run 实跑验证命令 | general-coder | skills/task-planner/scripts/planctl.py | rc=0 才写 pass 并记输出哈希；收尾重跑已通过项 | 15min | 1f/95l/15min | 无 | - | pending |
| S36 | [P5] 条9 audit-add 绑定审计输出文件 | general-coder | skills/task-planner/scripts/planctl.py | 无子代理输出路径或结论词即拒绝 | 15min | 1f/60l/15min | 无 | - | pending |
| S37 | [P5] 条10 计划锁语义投影 + plan-drift.jsonl | general-coder | skills/task-planner/scripts/attest-plan.sh,skills/task-planner/scripts/planctl.py | 锁后语义变更自动写漂移日志；重锁须附变更清单 | 15min | 2f/95l/15min | 无 | - | pending |
| S38 | [P5] 条15 check-complete.sh 拆分 1/3 | general-coder | skills/task-planner/scripts/check-complete.sh | 抽出第一段功能到 lib；命令行用法不变 | 15min | 1f/95l/15min | 无 | - | pending |
| S39 | [P5] 条15 check-complete.sh 拆分 2/3 | general-coder | skills/task-planner/scripts/check-complete.sh | 抽出第二段功能；bash -n 通过 | 15min | 1f/95l/15min | 无 | - | pending |
| S40 | [P5] 条15 check-complete.sh 拆分 3/3 | general-coder | skills/task-planner/scripts/check-complete.sh | 主文件瘦身后全部门链通过 | 15min | 1f/95l/15min | 无 | - | pending |
| S41 | [P5] 条15 planctl.py 拆分 1/3 | general-coder | skills/task-planner/scripts/planctl.py | 抽出第一段功能到 lib；CLI 子命令不变 | 15min | 1f/95l/15min | 无 | - | pending |
| S42 | [P5] 条15 planctl.py 拆分 2/3 | general-coder | skills/task-planner/scripts/planctl.py | 抽出第二段功能；py_compile 通过 | 15min | 1f/95l/15min | 无 | - | pending |
| S43 | [P5] 条15 planctl.py 拆分 3/3 | general-coder | skills/task-planner/scripts/planctl.py | 主文件瘦身后 planctl check/validate 全过 | 15min | 1f/95l/15min | 无 | - | pending |
| S44 | [P5] 条15 init-session.sh 拆分 1/2 | general-coder | skills/task-planner/scripts/init-session.sh | 抽出模板渲染段；bash -n 通过 | 15min | 1f/95l/15min | 无 | - | pending |
| S45 | [P5] 条15 init-session.sh 拆分 2/2 | general-coder | skills/task-planner/scripts/init-session.sh | 抽出会话恢复段；全量自测零新增 FAIL | 15min | 1f/95l/15min | 无 | - | pending |

### Phase 6: 终验（主进程：逐条三样证据、收尾检查、完成）
- **Status:** pending
- **Started:** 
- **Executor:** executor
- **R 锚定**：R1
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [ ] V-6.1: VC13（Phase 6 验证契约映射）
- [ ] V-6.2: VC14（Phase 6 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S47 | [P6] 主进程执行：逐条三样证据、收尾检查、完成（非派发） | executor | - | VC13/VC14 逐条复验；15 条三样证据齐全 | 0min | 0f/0l/0min | 无 | - | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 23db5f523c97 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 98fa7516b74c |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 6551520472a6 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 599db169aeeb |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 24f30031e19d |  |  |  |  |
| SRC-13 | plans/task-gate-systemic-fix-20261203/findings.md | agents-path | pending | 0210b75cc3a0 |  |  |  |  |
| SRC-14 | plans/task-gate-systemic-fix-20261203/knowledge-brief.md | agents-path | pending | 78b199ba035e |  |  |  |  |
| SRC-15 | plans/task-gate-systemic-fix-20261203/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-gate-systemic-fix-20261203/plan-state.json | agents-path | pending | f3da7537626d |  |  |  |  |
| SRC-17 | plans/task-gate-systemic-fix-20261203/task_plan.md | agents-path | pending | 18a8c946f08a |  |  |  |  |
| SRC-18 | plans/task-gate-systemic-fix-20261203/verification.md | agents-path | pending | 3d4d63f95c2b |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 887507e65c9f |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | e35ac779d743 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 1cf2056e15d0 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | bf662f3ac660 |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 5da330bdbbed |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:1 | grep -q '^# ZCode 用户级宪法' AGENTS.md = 红线 R1-R7 与保护区条款在位 | 23db5f523c97 |  |  | all |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | grep -q 'AGENTS.md' CLAUDE.md = 工作区指南锚点一致 | 98fa7516b74c |  |  | all |  |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 轨道B工作树 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-gate-fix-20261203-b, branch:wt/task-gate-fix-20261203-b | 主仓 /mnt/data/dev/task-planner-skill, 其它工作树 |
| 轨道C工作树 | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-gate-fix-20261203-c, branch:wt/task-gate-fix-20261203-c | 主仓 /mnt/data/dev/task-planner-skill, 其它工作树 |

## Current Phase
Phase 4

## Next Step
▶ 现在做（未执行不得结束回合）：完成 P4；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py phase-done --plan-dir /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203 --id P4

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| conflict_scan | risk |
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-gate-fix-20261203-a |
| branch | wt/task-gate-fix-20261203-a |
| merge_back | pending（三轨合并回 master 后更新） |

## Decisions Made
| Decision | Rationale |
|---|---|
| 调研检查位置 = 写方案前 + 开工前（写阶段拆分时拦一次、上锁时一次、phase-start 首个阶段一次；⑥ 保留作复核） | user-session-log.md #5 逐字选择：写方案前 + 开工前；#4 纠正要求说清在哪一步 |
| 不注册 Stop、不做 Stop 阻断；只把既有检查接到该在的步骤，不新增独立检查 | user-session-log.md #5 批准授权③ 加 Bash、不加 Stop；brief.md §1 不做清单 |
| P2 三轨各在独立 worktree 顺序执行、轨间并行；A/B/C 全部合并后才做 P3 接线测试 | coordinator 补充要求；避免三轨各自半套接线 |
| [template-select] general 兜底理由：本任务是技能门控机制修复（shell/python CLI），无同型 variant；按 Rule 34.3② 评估后登记豁免 | 项目级 .zcode/plan-templates 存在，check-tier-consistency 要求登记选择理由 |
| 第 14 条权威账本入账由主进程执行、不设 S 单元；写前须用户确认逐字引文 | user-session-log.md #5 仍需逐次确认权威账本写引文 |
| P4/P6 由主进程执行、只设 VC；Plan Writer 保留两个非派发标记 S 单元仅为满足 check-plan-dispatch 的「派发型 Phase 必附 S-unit 表」机械门 | check-plan-dispatch.sh settle_phase：有 **Executor:** 行且无 主进程 即要求 S-unit 表 |
| goal_verdict 的 OBJECT_FIELD_SPECS 暂不扩字段（result/summary 写入仍被 schema 拒）；渲染块已可读全部键，收口全量回归若有真实拦截再扩 | S5 遗留风险3 裁决：避免为本单元扩 schema 面，YAGNI |

## 🧭 指令理解迭代草稿（Rule 28.2.2 — 执行前方向对齐｜粗稿非定稿）
- **① 原始指令复述（锚）**：<逐字/等价复述，冲突以 user-session-log 原话为准>
- **② 模型理解（理解1）**：目标/对象/范围/约束/验收期望；**不做什么**：<排除项>
- **③ 思路与候选（思路2）**：推导与可选路径；**歧义门控**：`明确-按默认路径` / `歧义-待确认`（列 2-4 选项+推荐+理由）
- **④ 大体执行方向（思路3/4）**：阶段/步骤预判与验收口径（草稿，非计划外承诺；后续以计划/VC 为准）

## 🔒 不变量声明区（Rule 73.3 — 声明后改动须走 73.2 对齐三问）
| 三态 | 条目 | 来源锚 |
|---|---|---|
| 🔒 不变量 | <Goal/VC 表/用户需求原文 R 条目/风格与质量约束，逐条列> | <task_plan.md 对应章节锚> |
| 🔀 可变量 | <执行细节/工序排期/工具选型/S-unit 拆分> | - |
| 📈 学得量 | <执行期新事实/教训/锚点→findings.md/notepad-learnings.md；禁反向改写不变量> | findings.md |

## 🔒 规范基线（Spec-Baseline，Rule 51.15 — 含已确立硬约束时必填）
> 维度=开放标签，经 `.source-registry.tsv` 声明，机制零枚举（Rule 114.0）。
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <如 SPEC-DUR-01> | <如 单镜头时长 4-12s> | <弧规格:5 / skill:53> | <4s≤单镜≤12s；越界即FAIL，禁NOTE豁免> | <sha256 或 n/a(文本片段)> |
2026-11-24 task-session-regression-20261124：修改既有文件的任务，把必保事实以 `MK<n>` 登记在本表——四列对应：目标文件（`spec_id` 列写 `MK<n>` + 目标文件路径）/ 字面片段（`约束原文(verbatim)` 列写必保事实词原文）/ 真源锚（`来源锚(path:line)` 列写派发材料包或事实源出处）/ sha（`来源 sha256` 列写片段摘要或 n/a）；`双向判定式` 列写固定串查证式（如 `grep -cF` ≥1）。
确无可保事实时登记 `MK-NA` 并写明理由，格式：`MK-NA | 无既有事实需保（理由…） | n/a | none(固定串查证不适用) | n/a`；禁止留空。
MK 与 `MK-NA` 均在计划期登记并随 attest 锁定（Rule 51.15 基线锁定口径）。

## 📦 进度产出基线（Rule 111 进度产出防倒退）
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| <如 B-01 模板数量与结构> | <动工前可复核快照/证据锚> | <关键产出与指标> | <禁止删除/降级/替换项；净效果<0 禁止> | <已登记/已回填/none-justified> |
> 无候选时：在上表填一行 `none-justified | <理由> | n/a | n/a | 已登记`（禁止留空/静默省略）。

## 🧩 输出示例与格式契约（Rule 113 — 凡声明输出格式必给可直接查看的完整示例）
> **强制**：本计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown 表格 / CSV / 文件树 / API payload 等），必须在此给出至少 1 个完整可读示例 + 1 个同结构可复用模板，并映射至少 1 个已存在 VC。无格式交付物写 `none-justified（理由）`，禁留空。
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | article.json | JSON | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
### 示例 OE-1 · article.json
- **格式**：JSON
- **对应 VC**：VC-1
**完整示例（可直接查看；字段/层级/类型必须是真实交付物形态，禁省略号与 TBD）**：
```json
{
  "title": "示例标题",
  "count": 3,
  "tags": ["示例标签"]
}
```
**可复用模板（与示例同字段集、同层级，值用占位符；供执行期直接复制填写）**：
```json
{
  "title": "<TITLE>",
  "count": <INT>,
  "tags": ["<TAG_1>", "<TAG_2>"]
}
```
**示例模板（新任务从这里复制）**：上方 `json` 围栏可替换为 `yaml` / `markdown` / `text`；表格类交付物用 Markdown 表格并保留表头 + ≥1 行数据；文件树类用 `text` 围栏给出完整目录层级。填写纪律见 Rule 113.2 / 113.4。

## 🛡 双轮质检与同步完整性声明（Rule 103 — 计划期设计位，standard/full 必填，mini 豁免）
| 登记项 | 值 |
|---|---|
| 双轮质检适用面 | （派发型实质产出 S-unit 清单或「默认全适用」） |
| 豁免登记 | （逐 S-unit+豁免理由；无则写 none） |
| 多文件变更集预判 | （预判触发 103.6 核对清单的 Phase/S-unit；无则写 none） |

## 🎯 核心目标达成裁决（Rule 58.5 — 含目标型需求([目标]标注)的任务终验必填）
| 字段 | 值 |
|---|---|
| **目标型需求** | （R 行编号，如 R1/R3） |
| **裁决** | `solved` / `partial` / `not-solved`（三选一必填） |
| **解决证据锚** | （file#锚点/取证记录行；solved 必填） |
| **未解决面+原因** | （partial/not-solved 必填） |
| **已排除路径** | （not-solved 必填：试过什么+为何不行） |
| **下一步建议** | （not-solved 必填：可执行的下一步）（按 Rule 70：对象路径+看点+动作） |
> 纯手段型任务（用户只要动作/产物，无问题待解）可填 `n/a（纯手段型任务）`——须与需求区标注一致，禁裸豁免。

## 📋 变更标注表（Rule 74.3 — 修订方案必填，无表=无效方案）
任何对既有文件/条目的变更，制定方案时在此逐条登记；本表兼任验收清单（执行后逐行勾核，新增而产物缺失/增量而旧内容被改=FAIL）。用户新指令到达时先转标注行再动任何文件——先标注后执行。
| 编号 | 对象（文件+锚点） | 类型（新增·修改·删除·更新） | 吸收判定（增量·替代·删除） | 用户原话（逐字） | 依据（证据） | 执行动作 |
|---|---|---|---|---|---|---|
| CA-1 | <示例: 文件:锚点> | 新增 | 增量 | <用户原话> | <证据> | <执行动作> |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- [ ] 规范/标准 · 已确认
- [ ] 官方文档 · 已确认
- [ ] 项目内部文档/知识库 · 已确认
- [ ] 文献/论文 · 已确认
- [ ] 图书/教程 · 已确认

## ⚠️ 核心问题定义（强制 - 任务开始前必须回答）
**核心问题**: [解决这个问题后，结果能交付吗？]
**核心问题判断**:
**如果无法回答核心问题，禁止开始任务！**
- [ ] 核心问题解决后，产品/结果能交付吗？
- [ ] 核心问题不解决，其他工作都白费吗？
- [ ] 核心问题的解决方法是清晰的、可执行的？

## 🔍 调研需求与检索计划（Rule 75.1 — 计划期调研需求三态分析）
| S-unit/子目标 | 三态 | 检索关键词（≥2） | 检索渠道（63.2 四步链） | 预期产出形态 | 网络解难评估（R5） |
|---|---|---|---|---|---|
| <S-unit id> | LOCAL-ONLY / NET-RESEARCH / NET-DATA-DEPENDENT | <关键词1>、<关键词2> | WebSearch / Doc Search Agent / research-assistant / GitHub CLI / Forum Search Agent | <findings 小节 / 现成实现 / 媒体参考> | <是/否/不适用> |
> 三态判定：LOCAL-ONLY=本地数据可完全解决（纯机械/簿记/既定步骤）；NET-RESEARCH=需网络调研补充知识/方案/报错解法；NET-DATA-DEPENDENT=必须接入网络数据（实时信息/外部 API/媒体参考/现成实现）。无 NET-* 条目且无豁免声明=计划不完整（check-plan-dispatch 机器校验）。
| 通道层 | 入口/命令 | 失败纪律 | 证据锚 |
|---|---|---|---|
| 0 索引 | `bash <skill>/scripts/project-inventory.sh --root <root> [--check]` | 索引缺失/失败→记录后进声明源扫描 | `[inventory]` |
| 1 声明源扫描 | spec-scan / `.source-registry.tsv` 命中源 | 未命中/失败→进历史层 | `[source-scan]` |
| 2 历史 | plans 历史 / history-miner | 未命中/失败→进知识库层 | `[history]` |
| 3 知识库/corpus | 项目知识库/corpus 检索 | 未命中/失败→进外部层 | `[corpus]` |
| 4 外部 | plan-research-router / WebSearch 降级链 | 失败→换下一外部通道；五层穷尽才可声明受限 | `[external]` |
> Rule 115 通道接线（2026-11-26 task-research-channels-20261126）：调研第 0 步=project-inventory 索引；五层通道失败纪律=当轮换层+留证据，五层穷尽才可声明受限。

## 🔍 证据面清单（Rule 58.1 — 调研/分析/评估/归因类任务计划期必填）
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚（54.5 格式） | 状态 |
|---|---|---|---|---|
| ① 自身样本 | （自身内容/产品/数据） |  |  | ☐ |
| ② 对标样本（58.2 强制） | （竞品/同类成功案例/历史基线，≥1 个可指名） |  |  | ☐ |
| ③ 外部约束 | （平台规则/市场环境/算法机制） |  |  | ☐ |
> 归因类结论（为什么没流量/为什么不如人）在 ② 未完成第一手取证前禁止产出（58.2 无对标取证=无据结论）。
- [ ] ① 自身样本 · 状态
- [ ] ② 对标样本（58.2 强制） · 状态
- [ ] ③ 外部约束 · 状态

## Current Phase
Phase 1

## Next Step
[一句话下一步动作]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
| Phase | 命中工具面（40.1 六类） | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |
**workflow 编排判定（Rule 40.4）**: [命中 39.8 激活条件（独立并行 ≥3 S-unit 可 fan-out / 长链编排型 / 用户点名）→ 登记『CreateWorkflow 路由（39.8 条件命中）』并执行期按 39.8 三件套主动创建；未命中 → Rule 21.4 独立性守门调度（并行默认+声明制）]
**/goal 对齐（Rule 40.3）**: [本计划 Goal+VC 即 session goal 的证据源;如用户已用 /goal 锚定本任务,在执行范围或 Goal 段注明映射;/goal 为用户侧 harness 命令,技能层不可代调]

## 🛡 防倒退终检（交付/合并前强制）
| 检查项 | 判定方法（机器/可复核） | 证据锚 | 结果 |
|---|---|---|---|
| 既有能力未削弱 | 对照 📦 基线逐项：无未登记删除/降级/替换 | <grep/diff/路径锚> | <PASS/FAIL> |
| 模板解析兼容 | 模板/守卫解析与既有触点兼容（按任务触点验证） | <命令/输出锚> | <PASS/FAIL> |
| 净效果≥0 逐项对照 | 变更涉及既有产出时：消费方影响已登记且净效果≥0（对照 Rule 111.3） | <登记/证据锚> | <PASS/FAIL/不适用> |
| selftest 同集零增量 | 与动工前基线 FAIL 集对比无新增 FAIL | <baseline/final diff> | <PASS/FAIL> |
| 部署位无漂移 | 部署位与产物逐位对照无漂移（按任务部署机制实测） | <diff=0 清单/锚> | <PASS/FAIL/不适用> |
> 净效果判据（Rule 111）：既有产出的删除/降级/替换须登记消费方影响评估且**净效果≥0**，否则 `BLOCK`（禁止拆东墙补西墙，`[PROGRESS-REGRESSION]`）。

## 🔁 收尾回读梳理记录（Rule 84.14 — 迭代环留痕，交付前必填）
| 轮次 | 发现（偏移/遗漏/未利用知识） | 处置（修复动作+证据） |
|---|---|---|
| 1 |  |  |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown（SKILL.md/references/templates）中的历史旁注 / 过期注 / 残留物；**代码文件注释不在清理范围、受保护** | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释不进 Agent 上下文、便于后期理解，属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策（冲突分析 — 实现类默认首选 worktree）
| 字段 | 值 |
|---|---|
| `conflict_scan` | `safe` / `risk`（信号①-⑤ 摘要） |
| `isolation` | `worktree`（实现类默认首选） / `direct`（纯文档/调研或用户否决） |
| `worktree_path` | `<project-root>/tmp/worktrees/{{TASK_ID}}` 或 n/a(Rule 100:tmp/ 入 .gitignore) |
| `branch` | `wt/{{TASK_ID}}` 或 n/a |
| `merge_back` | `pending` / `merged(<commit>)` / n/a |
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/worktree-isolation.md`（决策矩阵/生命周期/合并回合约/反模式）。

## 📊 FMEA 预演（规划期 — v063 方法论引入，指针 {{TASK_PLANNER_ROOT}}/references/methodology.md §R2）
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作（RPN>100 必填，对齐 22.3 ①-⑤） |
|---|---|---|---|---|---|---|
| Phase 1 | （示例）依赖配置缺失 |  |  |  |  |  |
**填写规则**：RPN>100 的 Phase → 兜底动作列必填（写清走 22.3 哪一档：改派/拆细/降档/主进程接管/AskUserQuestion）；RPN≤100 可留空。本表是规划期预演，执行期实际失败仍走 Rule 22.3 完整兜底链，两者不互相替代。（AskUser/呈报按 Rule 70 四要素）

## 🔁 原生 Todo 同步（S1–S5 强制）
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|---|---|---|---|
| Phase 1 | ☐ |  |  |
| Phase 2 | ☐ |  |  |
| Phase 3 | ☐ |  |  |
| Phase 4 | ☐ |  |  |
| Phase 5 | ☐ |  |  |
**基线组 B1-B11（S1 建组必含，B1-B5 逐字保留；B6-B8 不动；2026-11-24 task-session-regression-20261124）**：
B1 修改后验证 / B2 Phase翻转校验 / B3 终验VC复验 / B4 收尾回读 / B5 Todo终态 / B6 引擎检测（OpenSpec/Superpowers）/ B7 对齐核查 / B8 worktree核验 / B9 任务开始前备份 / B10 修改后备份 / B11 Git差异分析与处置。
B9 基线快照：`bash <skill>/scripts/git-baseline.sh snapshot <plan-dir>`；B10 检查点：`bash <skill>/scripts/git-baseline.sh checkpoint <plan-dir> --label <id>`；B11 差异分析：`bash <skill>/scripts/git-baseline.sh diff <plan-dir>`。B9-B11 完成判据=sidecar 证据 `<plan-dir>/.git-baseline.json`，非 todo 勾选。
门禁：B6 未留痕不得声称按引擎推进；B8 未勾实现类不得直接改主树；B9 无基线证据=受管写入未完成；B10 无检查点=Phase 禁 complete；B11 unresolved>0=Phase 禁 complete 且禁出 outcome；缺失（含 B9-B11）=S3 当次重建。
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/todo-sync.md`（映射规则/工具选择/hook 响应协议/反模式）。
- [ ] Phase 1 · Todo 已建
- [ ] Phase 2 · Todo 已建
- [ ] Phase 3 · Todo 已建
- [ ] Phase 4 · Todo 已建
- [ ] Phase 5 · Todo 已建

## Key Questions
1. [Question to answer]
2. [Question to answer]

## Decisions Made
| Decision | Rationale |
|---|---|
|  |  |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
|  | 1 |  | → progress.md Error Log |

## Notes
- Update phase status as you progress: pending → in_progress → complete
- Re-read this plan before major decisions (attention manipulation)
- Log ALL errors - they help avoid repetition

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
|  |  |  |  |

## 📦 Batch Report（批量处理质量门控 — Rule 18.6,批量任务必填）
| 字段 | 值 |
|---|---|
| `total` | n/a（非批量任务或填写实际数量） |
| `success` | n/a（非批量任务或填写实际数量） |
| `failed` | n/a（非批量任务或填写实际数量） |
| `failure_rate` | n/a（非批量任务；批量时填实际比率，>5% → STOP;>20% → 熔断回滚） |
| `sampled_pass` | n/a（非批量任务；批量时填运行后抽 10% 结果） |
| `sampled_fail` | n/a（非批量任务；批量时填运行前抽 2 结果，>0 → 整批熔断） |
| `pre_check` | n/a（非批量任务；批量时填 Q1:否/Q2:有/Q3:能） |
| `rollback_point` | n/a（非批量任务；批量时填回滚点，为空 → 禁止批量） |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理执行 Phase 数 / 总 Phase 数 | / |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |
| 激活子代理数（Rule 96.5） | （Agent() 派发总次数） |
| 最大并行宽度（Rule 96.5） | （并行组数 / 最宽组宽,如 2 组 / 最宽 3） |
| 串行化例外理由（Rule 96.4） | （逐组一句话;无则写 none） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  | - / 0 / ☐ |
| 2 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
| 3 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
- [ ] 1 · 备注(rescue/retry/verify_done)
- [ ] 2 · 备注(rescue/retry/verify_done)
- [ ] 3 · 备注(rescue/retry/verify_done)

## 🔗 Chain 区块交接配置（可选）
### Chain 模式
| 字段 | 值 |
|---|---|
| **chain_mode** | `single` / `linked`（串行接力）/ `fan-out`（一对多派发） |
| **current_block** | Block 1 |
| **handoff_on_complete** | ✅ 是 / ❌ 否 |
### Block 1: [本块名称]（当前块）
| 字段 | 值 |
|---|---|
| **goal** | [本 block 独立目标] |
| **depends_on** | none |
| **passes_to** | Block 2: `[交接产物路径]` |
| **status** | in_progress / pending / complete |
### Block 2: [下游块名称]
| 字段 | 值 |
|---|---|
| **goal** | [下游 block 目标] |
| **depends_on** | Block 1 → `[交接产物路径]` |
| **passes_to** | Block 3: `[...]` |
| **status** | pending |
### 🔗 Handoff 追踪表
| Block | 状态 | 交接产物路径 | 验证命令 | 实际完成时间 |
|---|---|---|---|---|
| Block 1 | - | - | - | - |
| Block 2 | - | - | - | - |
---
