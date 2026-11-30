<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-avail-claim-gate-20261130

- task_id: `task-avail-claim-gate-20261130`
- 时间: created_at=2026-11-29T23:14:58Z / updated_at=2026-11-30T06:56:37Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** 根治「无接口/工具调用证据就断言不可用」：sess_9a35ee07 判例=本会话 IAB attach 失败(browser guest not attached / webview not ready)被表述为「浏览器不可用」，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」
- **R2（手段）** 通用机制非单点补丁：Rule 35(task-v076 能力否定三关)与 Rule 97(task-lazy-escalation 不可用判词证据门)已各做过一次纯文本治理且均复发，本次必须落机器消费面；机制零写死渠道/目录/域名
- **R3（手段）** 不新增 hook 事件（用户既往裁决）：只在现有 Stop/PostToolUse/UserPromptSubmit 脚本体内扩展
- **R4（手段）** config.json 键数不动（当前 55，含已授权的 align_anchor_enforce/step_baseline_enforce），门档位用环境变量
- **R5（目标）** 纠正消费：同一轴用户纠正≥2 次必须强制复述差异并登记修订（Rule 98/context-corrector 现自声明零机器守卫）
- **R6（目标）** 消除终验自扰：git-baseline 对「机器生成状态快照值抖动」（.spec-final.json 的 at 时间戳）无法处置，导致门把自己的产物判成未决项
- **R7（目标）** 把聊天回复面纳入覆盖：Stop 载荷含模型回复文本，可在既有 Stop 脚本体内扫「回复里的不可用断言」，不再只声明为能力边界

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 根治「无接口/工具调用证据就断言不可用」：sess_9a35ee07 判例=本会话 IAB attach 失败(browser guest not attached / webview not ready)被表述为「浏览器不可用」，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」 | VC-1, VC-3 | avail |
| R2 | 手段 | 通用机制非单点补丁：Rule 35(task-v076 能力否定三关)与 Rule 97(task-lazy-escalation 不可用判词证据门)已各做过一次纯文本治理且均复发，本次必须落机器消费面；机制零写死渠道/目录/域名 | VC-1 | generic |
| R3 | 手段 | 不新增 hook 事件（用户既往裁决）：只在现有 Stop/PostToolUse/UserPromptSubmit 脚本体内扩展 | VC-4, VC-6 | hook |
| R4 | 手段 | config.json 键数不动（当前 55，含已授权的 align_anchor_enforce/step_baseline_enforce），门档位用环境变量 | VC-5 | config |
| R5 | 目标 | 纠正消费：同一轴用户纠正≥2 次必须强制复述差异并登记修订（Rule 98/context-corrector 现自声明零机器守卫） | VC-7 | correction |
| R6 | 目标 | 消除终验自扰：git-baseline 对「机器生成状态快照值抖动」（.spec-final.json 的 at 时间戳）无法处置，导致门把自己的产物判成未决项 | VC-8 | gate |
| R7 | 目标 | 把聊天回复面纳入覆盖：Stop 载荷含模型回复文本，可在既有 Stop 脚本体内扫「回复里的不可用断言」，不再只声明为能力边界 | VC-9 | cover |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 探针能力：probe-channel.sh + 项目侧 .probes.tsv 注册表（机制零写死渠道），探测结果可落 evidence_faces |  | G1 |
| G2 | 三态断言 + scope 维度：REACHABLE/UNREACHABLE/NO_CREDENTIAL/UNVERIFIED × session｜global，会话级失败不得升级为全局不可用 |  | G2 |
| G3 | 终验机器门 check-availability-claims.sh：断言无证据即拒交付；执行期 warn |  | G3 |
| G4 | 条款落盘：Rule 97.8 + 97.7 机制段修订 + research-channels 探测步骤 + verification-gate 反作弊第 11 条 |  | G4 |
| G5 | 纠正消费：UserPromptSubmit 计数 + ≥2 次强制复述块 + 终验校验修订登记 |  | G5 |
| G6 | 回归与部署：selftest 零新增 FAIL、五位 verify 全 0、事故形态回放被拦 |  | G6 |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 探针能力：probe-channel.sh + 项目侧 .probes.tsv 注册表（机制零写死渠道），探测结果可落 evidence_faces | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 三态断言 + scope 维度：REACHABLE/UNREACHABLE/NO_CREDENTIAL/UNVERIFIED × session｜global，会话级失败不得升级为全局不可用 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 终验机器门 check-availability-claims.sh：断言无证据即拒交付；执行期 warn | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | 条款落盘：Rule 97.8 + 97.7 机制段修订 + research-channels 探测步骤 + verification-gate 反作弊第 11 条 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G5 |  | 纠正消费：UserPromptSubmit 计数 + ≥2 次强制复述块 + 终验校验修订登记 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G6 |  | 回归与部署：selftest 零新增 FAIL、五位 verify 全 0、事故形态回放被拦 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | SU1 | VC-2, VC-3 | 样本先行：examples/availability-claim-gate 五组夹具 + review.md 实跑输出（§2.5 强制，无样本不进 P2） | 2026-11-29T23:29:24Z |  |
| P2 | complete | SU2 | VC-1 | 探针与记录：probe-channel.sh + templates/probe-registry.tsv + evidence_faces 写入（含 scope） | 2026-11-29T23:29:26Z |  |
| P3 | complete | SU3 | VC-2, VC-4 | 终验门：check-availability-claims.sh + check-complete 接线 + PostToolUse warn | 2026-11-29T23:29:28Z |  |
| P4 | complete | SU4 | VC-5 | 条款落盘：Rule 97.8 / 97.7 修订 / research-channels / verification-gate 反作弊 #11 | 2026-11-29T23:29:30Z |  |
| P5 | complete | SU5 | VC-7 | 纠正消费与冗长预算 | 2026-11-29T23:29:31Z |  |
| P6 | complete | SU6 | VC-1, VC-5, VC-6 | 回归/部署/事故回放 | 2026-11-29T23:46:04Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-3 |
| R2 | VC-1 |
| R3 | VC-4, VC-6 |
| R4 | VC-5 |
| R5 | VC-7 |
| R6 | VC-8 |
| R7 | VC-9 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | selftest-availability-claims.sh 全绿且含负控制翻转 | bash skills/task-planner/scripts/selftest-availability-claims.sh |  |
| VC-2 | 门在五组夹具上判别正确（正例 PASS / 无锚 FAIL / 仅 session 证据却称全局不可用 FAIL / 假阳性不误报 / 存量兼容 SKIP） | bash skills/task-planner/scripts/check-availability-claims.sh examples/availability-claim-gate/fixtures/<case> |  |
| VC-3 | 事故形态回放被拦：attach 失败→称浏览器不可用→WebFetch 顶替，门 rc=1 并指出 scope 越级 | bash skills/task-planner/scripts/check-availability-claims.sh examples/availability-claim-gate/fixtures/case-incident |  |
| VC-4 | check-complete.sh 在含无效断言的夹具计划上 exit 1，清干净后 exit 0 | bash skills/task-planner/scripts/check-complete.sh examples/availability-claim-gate/fixtures/case-bad/task_plan.md; echo rc=$? |  |
| VC-5 | 全量 selftest FAIL 数等于当前基线（零新增）；config.json 键数仍 53 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  |
| VC-6 | 部署位对账：install.sh 后五位 verify 全 0 fail 且新脚本逐位 diff 无漂移 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |
| VC-7 | 纠正消费：同一计划第 2 次纠正注入 CORRECTION-GATE 强制复述块并落 CORR-2 决策（终验仅 warn，不阻断） | bash skills/task-planner/scripts/selftest-availability-claims.sh |  |
| VC-8 | R6：git-baseline 排除面+volatile 生效且真产物仍拦 | bash skills/task-planner/scripts/selftest-git-baseline.sh |  |
| VC-9 | R7：回复面无锚告警/带锚不告警/早退路径写 probe | bash skills/task-planner/scripts/selftest-availability-claims.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 样本先行：examples/availability-claim-gate 五组夹具 + review.md 实跑输出（§2.5 强制，无样本不进 P2）
- **Status:** complete
- **Started:** 2026-11-29T23:29:24Z
- **Executor:** 主进程（④ 用户本会话直接指派修复）
- [x] V-1.1: VC-2（Phase 1 验证契约映射）
- [x] V-1.2: VC-3（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| SU1 | [P1] 夹具与 review 实物（make-fixtures.sh + C1-C14 实跑） | 主进程（④ 用户本会话直接指派修复） | examples/availability-claim-gate/* | 8 例 rc 矩阵 | 30min | 100l | 无 | - | pending |

### Phase 2: 探针与记录：probe-channel.sh + templates/probe-registry.tsv + evidence_faces 写入（含 scope）
- **Status:** complete
- **Started:** 2026-11-29T23:29:26Z
- **Executor:** 主进程（④ 用户本会话直接指派修复）
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| SU2 | [P2] 探针与记录（注册表/四态/scope/落盘） | 主进程（④ 用户本会话直接指派修复） | probe-channel.sh,templates/probe-registry.tsv | AC-01..05 | 30min | 120l | 无 | - | pending |

### Phase 3: 终验门：check-availability-claims.sh + check-complete 接线 + PostToolUse warn
- **Status:** complete
- **Started:** 2026-11-29T23:29:28Z
- **Executor:** 主进程（④ 用户本会话直接指派修复）
- [x] V-3.1: VC-2（Phase 3 验证契约映射）
- [x] V-3.2: VC-4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| SU3 | [P3] 判定门与接线（A1-A7/W1 + 终验/执行期接线） | 主进程（④ 用户本会话直接指派修复） | check-availability-claims.sh,check-complete.sh,check-doc-sync.sh | AC-06..14 | 40min | 150l | 无 | - | pending |

### Phase 4: 条款落盘：Rule 97.8 / 97.7 修订 / research-channels / verification-gate 反作弊 #11
- **Status:** complete
- **Started:** 2026-11-29T23:29:30Z
- **Executor:** 主进程（④ 用户本会话直接指派修复）
- [x] V-4.1: VC-5（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| SU4 | [P4] 条款落盘（97.8/97.7/35.8/35.9/#11/AD-12/13） | 主进程（④ 用户本会话直接指派修复） | critical-rules-part10/part03, research-channels, verification-gate, selftest-anti-deferral | AD 13/13 | 20min | 80l | 无 | - | pending |

### Phase 5: 纠正消费与冗长预算
- **Status:** complete
- **Started:** 2026-11-29T23:29:31Z
- **Executor:** 主进程（④ 用户本会话直接指派修复）
- [x] V-5.1: VC-7（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| SU5 | [P5] 纠正消费与预算（计数+CORRECTION-GATE+35.9） | 主进程（④ 用户本会话直接指派修复） | zcode-userpromptsubmit.sh, critical-rules-part03 | AC-16/17 | 20min | 60l | 无 | - | pending |

### Phase 6: 回归/部署/事故回放
- **Status:** complete
- **Started:** 2026-11-29T23:46:04Z
- **Executor:** 主进程（④ 用户本会话直接指派修复）
- [x] V-6.1: VC-1（Phase 6 验证契约映射）
- [x] V-6.2: VC-5（Phase 6 验证契约映射）
- [x] V-6.3: VC-6（Phase 6 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| SU6 | [P6] 回归与部署（18 断言 + 全量回归 + 部署五位） | 主进程（④ 用户本会话直接指派修复） | selftest-availability-claims.sh, selftest-registry.tsv | 126/0 + verify 40/0 + 五位 identical | 50min | 120l | 无 | - | pending |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| allow | skills/task-planner/scripts/, skills/task-planner/templates/, skills/task-planner/lib/, skills/task-discipline/references/, skills/task-discipline/SKILL.md, skills/research-channels/SKILL.md, skills/verification-gate/SKILL.md, examples/availability-claim-gate/, plans/task-avail-claim-gate-20261130/ | ~/.zcode/AGENTS.md, skills/task-planner/review-library/ |

## Next Step
验收交付：读 examples/availability-claim-gate/review.md 与本报告；如需上线新计划（created_at≥2026-12-01）即启用门，项目侧补 .probes.tsv

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P3 | 门误报（假阳性） | 7 | 5 | 3 | 105 | 词表+段落锚双重判据 + 代码块/Rule 引用行豁免 + 五组夹具含假阳性用例；执行期默认 warn 不拦写 |
| P2 | 探针注册表缺失导致无法探测 | 6 | 6 | 2 | 72 | NO_RECIPE 显式输出 + --cmd 自建探针通道，禁止静默跳过 |
| P6 | agent 伪造 probe 记录绕过门 | 8 | 3 | 4 | 96 | 记录必须经 probe-channel.sh 落盘（method 非空+anchor 含 rc/ts/out_sha）+ 反作弊条款；机器层只保证证据存在性，语义层由 84.7 兜底 |
| P6 | 存量计划被新门批量拒交付 | 5 | 4 | 2 | 40 | 无断言词直接 PASS；AVAIL_GATE_SKIP=1 需 decisions 登记理由；先 warn 后 enforce |

## Decisions Made
| Decision | Rationale |
|---|---|
| 复用 evidence_faces 段承载探测记录（face=availability），不新增 plan-state section | 该段已有 render 面(planctl.py:2196-2201)但零门消费=死段；复用即把死段激活，零 schema 迁移、零存量兼容成本 |
| 不新增 hook 事件，只在 check-complete(Stop)/PostToolUse 既有脚本体内扩展 | 用户既往裁决不新增 hook；hook 注册在 register-hooks-cj.ts 与 install-stub.sh 双源，新增事件=四面同改漂移风险 |
| 断言证据必须带 scope=session｜global；session 级失败不得写全局不可用判词 | 事故真实形态=本会话 IAB attach 失败被表述成浏览器不可用，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」 |
| 门默认只扫执行记录面（progress/delivery-summary/reports），不扫 task_plan/findings/verification 规格面；AVAIL_GATE_SCAN_SPEC=1 可扩 | 实测假阳性 15 处：R/Goal/VC 文本本身在描述「无证据断言不可用」这一问题，被当成现实断言。规格面≠对现实的陈述 |
| 终验门链接受 1 项已知残余（git-baseline 自写快照），不降 enforce 档位换绿 | verification-gate 反作弊 #10 禁降级 enforce 开关凑通过；dispose 三类 state 对该形态均不可满足，属框架缺陷而非本任务产物缺陷 |
| 用户 2026-11-30 答复「1 2」= 两件残余都处理；R6 用新增 volatile 处置状态（键集相同才放行），R7 用 Stop 回复面扫描（warn 不阻断 + payload 字段探针） | R6 不新增状态就等于允许永久未决；R7 若只声明边界，正是本次要根治的「声明了但没执行」 |
| git-baseline 排除面扩展为「框架生成物」：.history/**（planctl 裁旧）、.spec-final.json/.spec-baseline.json（门自写）、plans/INDEX.md（索引重生成）；禁止整目录排除 | 实测 unresolved=9 全部是框架自产物（历史裁旧=删除属设计行为、索引全量重生成、基线门写时间戳）；与脚本 :193 既有自我排除注释同一原则。粒度控制=仅这几类，真产物改动仍拦（负控制证明） |
| 终验基线采用 checkpoint 再锚（documented 机制），不靠 snapshot --force 抹差异；.spec-final/.history/INDEX 已入排除面 | B9 流程=snapshot→work→diff→dispose/checkpoint；checkpoint 只把后续改动纳入 diff，前段改动以 checkpoint 锚记录，不掩盖 |
| 回复面覆盖在字段名实证前只按 warn 使用，不写进「已覆盖」结论；若实测 stdin 为空则改为 transcript 路线并如实降级 R7 | Stop 载荷字段名不可假设——本次「1 2」正是不接受「声明了但没证据」；先用探针实证再定案 |
| CR REJECTED 后不写 CR APPROVED、不交付；按审查清单修复并通过二次审查后才收口 | verification-gate 反作弊 #10 与 Rule 42.7 语义：门自身缺陷必须另立修复并披露；带 BLOCKER 交付=证据不实 |
| 第三轮修复后再送第三次审查；不设「审查通过」以外的收口路径 | 前两轮都以「子代理自报 + 我抽查」为验收，仍被审查员用可复现反例打回；本轮改为按反例族逐条自证并接受第三轮审查 |
| 作用域判定从「散文推断」改为「结构化声明」：锚语法 [avail:<id>]（全局，默认）/ [avail:<id>｜session]（会话级）；删除 SESSION_SCOPED_WORDS、EXPLICIT_GLOBAL_WORDS、散文继承逻辑；并从 AUTH_WORDS 移除 429/限流 | 六轮审查证明自然语言作用域推断不可闭合（globally/全局/整体上/对所有通道/systemwide/all channels/换行拆词…无限枚举）；结构化后判据收敛为一条可证明规则：全局断言必须持 global 记录。代价是写作者需给会话级断言加 ｜session |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| 终验 git-baseline 未决项：.spec-final.json 每次 check 重写 at 时间戳，diff 恒 +1/-1 | 3 | 未消除（保留为已知残余） | 建议另立任务修 git-baseline：对 *.json 状态快照按语义等价（忽略 at 字段）判定，或将该类文件列入 baseline 忽略面 |
| 子代理 R7 自报 AC-19/AC-20 已加并贴出 Total: PASS=20，盘上 selftest 文件未被修改、grep AC-19=0、实跑 PASS=18 | 1 | 已退回同一子代理重做并要求贴 grep+git status+tail 三条原文 | 子代理交付一律 Read/重跑复核，状态标记不作证据 |
| 独立代码审查（Code Reviewer）VERDICT=REJECTED：1 BLOCKER（volatile 只比顶层键集，可放行嵌套数组删除）+ 13 MAJOR（状态×判词矩阵缺失/--scope 可升格/锚跨行借用/Stop 接线不可达/探针文件自扰/纠正破坏 attestation/429 误判/sha 缺失/串行读无总时限/探针信任边界/AC-10 与 AC-20 测试无效/词表漏判） | 1 | 开 hardening wave（5 路并行，worktree wt/task-avail-hardening-20261130），修完重跑全量+再审 | 涉及门/守卫的改动必须过独立 CR 且审查员需给可复现判据 |
| 二次独立审查 VERDICT=REJECTED：旧账 5 项未清（M1 NO_CREDENTIAL 禁词子集 / M3 缩进代码行借锚 / M7 元讨论触发 / M10 默认执行仓库注册表 / M13 不可达漏判）+ 新发现 N1 BLOCKER（TMPDIR 探针符号链接覆写）/ N2（慢速分片丢行后回退 PWD 计划）/ N3（1000 条断言 8s 超 hook 预算）/ N4（--cmd --scope global 静默降级）/ N5（AC-29 假测试） | 2 | 第三轮修复（4 路并行）进行中 | 修一门=枚举该门反例家族并逐条自测；新增写入面必须过「可预测路径/符号链接/权限」三问 |
| 子代理在 worktree 内误用 git checkout -- 回滚 check-availability-claims.sh，未提交的三轮硬化成果全部丢失（文件从 554 行回退到 199 行 HEAD 版） | 1 | 从审查员留存的洁净副本 /tmp/avail-review-mutations-20261130/ac40-down 恢复（该副本仅 down 正则被 mutation），复原词边界后 40/43；剩余 3 红由第四轮修复收口 | 派发 prompt 必须显式禁止 git checkout/stash/reset/restore（已在后续 prompt 加约束）；里程碑后尽早 commit；恢复源优先 /tmp 审查副本 |
| 终验 git-baseline(--final, 对 baseline) 报 unresolved=5：全部是本任务自身簿记文件（findings/progress/task_plan/verification/plan-state） | 2 | 未消除，登记为已知残余；未降 enforce 档 | 建议另立任务：为「计划簿记类路径」提供显式 disposition 通道（如 --state bookkeeping 仅允许 plans/<task>/ 下 4 MD + plan-state.json，并要求 evidence 引用 decisions 号） |
| 文档重写用「下一处 - **」作替换边界，97.8.6 是末条 → 其后 Rule 98/99/100… 整段被截（26KB→23 行） | 1 | 从 23e13a7e^ 恢复全文，改用「下一个 ### 标题 或 - ** 取更近者」为边界重做；标题清单 diff 与原版完全一致；FD 8/8、AD 13/13 回绿 | 结构性文档的批量替换：①边界必须含标题级锚 ②替换后立即 diff 标题清单 ③提交前跑受影响域的 selftest |

## Goal: [一句话: 落地 Rule NN <规则名>（NN.1-NN.M 条款 + config 三档键 + 消费侧门控 + selftest 守护 + SKILL 联动），全量 selftest 0 FAIL 后合并回 master 并部署 3 实体位]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析;Executor 字段=委派门控机器事实源;mini 豁免）
| Phase | 命中工具面 | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## 📚 必要知识储备
| 类别 | 名称 | 定位 | 必读 |
|---|---|---|---|
| 项目内部 | 最近两轮规则块范式 / selftest 写法范式 / 三档键范式 | references/critical-rules.md 末尾; scripts/selftest-veto.sh; config.json 最新三档键 | ☑ |
| 项目内部 | 台账供料简报（Rule 编号账本+审计台账路径等） | `<plan-dir>/knowledge-brief.md` §2/§3/§5（台账路径锚供料，禁 prompt 内联基线） | ☑ |
- **调研需求三态（Rule 75.1）**：本模板任务默认 **可选**——规则增强主要操作仓库内部文件（条款/config/脚本/SKILL.md），通常无需网络调研；涉及新机制引入或外部标准参照时按 Rule 75.1 逐个判定调研触点
- [x] 项目内部 · 必读
- [x] 项目内部 · 必读

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理/主进程 Phase 数 | / |
| 主进程直做 Phase 清单 + 委派率 | （含例外理由; < delegation_rate_floor 默认 0.7 或白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|---|---|
| `total` | n/a（<一句理由>） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:无共享写 / Q3:能 |
| `rollback_point` | <worktree 分支，合并前可弃> |

## 🧩 输出示例与格式契约（Rule 113）
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `planctl add --section output_examples` 写入），由 `planctl render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| 规则条款.md | Markdown | 见下方示例代码块 | 见下方模板代码块 | VC-1, VC-2 |
**完整示例（可直接查看、可比对）**：
```markdown
### Rule 113 输出示例契约
113.1 凡声明输出格式的交付物必须登记完整示例。
113.2 示例须附同字段集的可复用模板。
113.3 机制：配置键 `output_example_enforce`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
**可复用模板（占位符版，供执行期复制）**：
```markdown
### Rule <NN> <规则名>
<NN>.1 <子条动词短语：触发条件与必填项>。
<NN>.2 <子条动词短语：示例与模板同构要求>。
<NN>.3 机制：配置键 `<CONFIG_KEY>`（enforce/warn/off，默认 warn），由消费侧门控与 selftest 守护。
```
填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
