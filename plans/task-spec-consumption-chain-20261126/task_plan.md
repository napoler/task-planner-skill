<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-spec-consumption-chain-20261126

- task_id: `task-spec-consumption-chain-20261126`
- 时间: created_at=2026-11-25T17:15:08Z / updated_at=2026-11-25T21:32:19Z
template_type: rule-enhancement
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）

## 🎯 用户需求原文
- **R1（目标）** 【双锚 user-session-log.md #1｜逐字】整个任务执行混乱 比如 sess_8ef5b202-3ff3-4946-b97e-40236e36bbd7 会话中 是一个混乱无比 比如 执行了任务小说创作完全不符合规范  一直乱执行  命名混乱 句子节奏混乱 完全抛弃了短剧的节奏  还有就是  之前提供给的母图参考对应关系完全不使用 ,也就是完全是混乱 没有任何可用性  说明当前的skill 执行任务完全不考虑规范skill已经其他已有的资源基本判别为乱改一通产出内容基本处于垃圾,我需要的是从技能层面 彻底解决这点  记住我要的是一个可以直接给出可用产出 而不是垃圾
- **R2（手段）** 【双锚 user-session-log.md #2｜逐字】StoryLab 配套接线：「只做技能层，StoryLab 不动」；验收重放：「不用，只做机制级验证」
- **R3（目标）** 【双锚 user-session-log.md #3｜逐字】（ExitPlanMode 结果）User has approved your plan.——按已批准方案（规范消费驱动链）执行，不重新设计；验收只做机制级。

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 【双锚 user-session-log.md #1｜逐字】整个任务执行混乱 比如 sess_8ef5b202-3ff3-4946-b97e-40236e36bbd7 会话中 是一个混乱无比 比如 执行了任务小说创作完全不符合规范  一直乱执行  命名混乱 句子节奏混乱 完全抛弃了短剧的节奏  还有就是  之前提供给的母图参考对应关系完全不使用 ,也就是完全是混乱 没有任何可用性  说明当前的skill 执行任务完全不考虑规范skill已经其他已有的资源基本判别为乱改一通产出内容基本处于垃圾,我需要的是从技能层面 彻底解决这点  记住我要的是一个可以直接给出可用产出 而不是垃圾 | VC-1, VC-2, VC-3, VC-4, VC-5 |  |
| R2 | 手段 | 【双锚 user-session-log.md #2｜逐字】StoryLab 配套接线：「只做技能层，StoryLab 不动」；验收重放：「不用，只做机制级验证」 | VC-6, VC-7 |  |
| R3 | 目标 | 【双锚 user-session-log.md #3｜逐字】（ExitPlanMode 结果）User has approved your plan.——按已批准方案（规范消费驱动链）执行，不重新设计；验收只做机制级。 | VC-3, VC-4, VC-5 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 把规范基线做成与用户需求原文同级的一等公民，全链路（init→CLI→attest→todo→派发→终验）可机器核验 |  |  |
| G2 | 无规范基线或规范未逐条验真的计划不能锁定、不能判完成 |  |  |
| G3 | 全量 selftest 零新增 FAIL 且 5 部署位与源仓逐文件 diff=0，StoryLab 零改动 |  |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 规范基线一等公民化 | 把规范基线做成与用户需求原文同级的一等公民，全链路（init→CLI→attest→todo→派发→终验）可机器核验 | 按 VC-1 至 VC-7 的 Verify command 逐条执行并留原始输出；规范基线表/派发块/核验表形态与 output_examples 一致 | S2, S4, S11, S14 | pending |
| G2 | 事故形态拒锁与未完成判定 | 无规范基线或规范未逐条验真的计划不能锁定、不能判完成 | VC-3 拒锁夹具 + VC-4 删核验表夹具的原始输出逐条比对；计数型判据不得单独充当 SPEC 覆盖 | S4, S11, S22, S25 | pending |
| G3 | 零回归与部署同源 | 全量 selftest 零新增 FAIL 且 5 部署位与源仓逐文件 diff=0，StoryLab 零改动 | VC-5/VC-6/VC-7 的 Verify command 与 forensics 原始输出；合并回 master 后 worktree 清理 | S22, S27 | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1, VC-5 | 隔离与基线（主进程白名单①） | 2026-11-25T17:57:29Z |  |
| P2 | complete | S2, S3, S4 | VC-1, VC-2 | 组1 采集与登记（CLI 落盘） | 2026-11-25T18:19:13Z |  |
| P3 | complete | S5, S6, S7, S8, S9, S10 | VC-1, VC-3 | 组2 生成面与档位 | 2026-11-25T18:45:07Z |  |
| P4 | complete | S11, S12, S13 | VC-3, VC-4 | 组3 锁定验收接线 + 组4 驱动点 | 2026-11-25T19:10:52Z |  |
| P5 | complete | S14, S15, S16, S17, S18, S19, S20, S21 | VC-2, VC-4 | 组5 派发验收契约 + 组6 条款与撰写者契约 | 2026-11-25T19:20:42Z |  |
| P6 | complete | S22, S23, S24, S25, S26 | VC-2, VC-3, VC-4, VC-5 | 组7 测试 + 变异复演 + 独立复核 |  |  |
| P7 | complete | S27 | VC-5, VC-6, VC-7 | 合并回 master + 部署对账 + 簿记（主进程白名单①②） |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2, VC-3, VC-4, VC-5 |
| R2 | VC-6, VC-7 |
| R3 | VC-3, VC-4, VC-5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 语法门全过：组 1-7 全部新增/变更 .sh 通过 bash -n、.py 通过 py_compile，config.json 可解析 | bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/*.sh && python3 -m py_compile /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/*.py && python3 -m json.tool /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/config.json >/dev/null | evidence/vc1-syntax.out（worktree=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126；bash -n BASH_N_FAIL=0 + PYCOMPILE_OK + JSON_OK）；回归摘要锚 /mnt/data/dev/task-planner-skill/tmp/spec-chain-final-regression.out:Total: 111 PASS=111 FAIL=0 |
| VC-2 | 语法门全过：组 1-7 全部新增/变更 .sh 通过 bash -n、.py 通过 py_compile；规范基线 SPEC-1 SPEC-2 SPEC-3 SPEC-4 SPEC-5 SPEC-6 六条经 check-spec-baseline.sh 计划期门逐条可判 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-spec-baseline.sh && grep -q selftest-spec-baseline.sh /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-registry.tsv | evidence/vc2-selftest.out:Total: 28 PASS=28 FAIL=0（SB-23 F5 / SB-24 非内容 SKIP / SB-25 内容类 F6）+ evidence/vc2-pins.out（dispatch 31/31、dispatch-grain 10/10、subagent-return 17/17、plan-tier 32/32、plan-dispatch 12/12、git-baseline 53/53、template×5 全过）；selftest-registry.tsv:112 |
| VC-3 | 变异复演·拒锁：事故形态夹具（mini-lite+standard、无基线、VC 全计数、S3 粒度未填）被 check-spec-baseline.sh 与 attest 拒锁，原始输出留痕 | ! bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/fixture-accident && grep -q -F '[spec-baseline]' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/attest-reject.log | evidence/vc3-attest-reject.txt:mini-lite 无基线拒锁 rc=1（C1/C2 原文）+ standard+mini-lite 反向错配 rc=1 |
| VC-4 | 变异复演·放行与未完成判定：补齐四槽 SPEC+绑定 S-unit+核验表后放行；删核验表后 check-complete 判未完成（SPEC-GATE FAIL） | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/fixture-fixed && ! bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/fixture-no-final/task_plan.md && diff -u /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/spec-brief-block.txt /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/dispatch-receipt-block.txt | evidence/vc4-release-and-incomplete.txt（放行/未完成指针）+ evidence/vc4-spec-brief-dispatch.txt（spec-brief 原样携带块与模板第9行逐字一致）；subagent-state/14-wiring-s11b.md、20-selftest-s22.md |
| VC-5 | 全量回归 run-selftests.sh --fresh 的 FAIL 集合与 master 基线对照零新增 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/run-selftests.sh --fresh && diff -u /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/master-fail-set.txt /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/after-fail-set.txt | evidence/spec-chain-final-regression.out:Total: 111 PASS=111 FAIL=0 (run=111 reused=0) + evidence/vc5-fail-set-diff.txt:基线/工作树 FAIL 集合均空、diff rc=0（零新增 FAIL） |
| VC-6 | StoryLab 零改动（只读取证，交集断言口径）：本次变更路径集合 ∩ /mnt/data/dev/StoryLab = 0（既有 status 脏态 744 行照实记录，不要求为空）；planctl spec-scan --dry-run 命中 AGENTS.md/creation-rules.md/cards/collection-grid-map.md/bible.md，且 dry-run 前后 StoryLab status 指纹不变 | grep -qF 'INTERSECTION=0' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-intersection.txt && grep -qF 'SRC-2 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'SRC-3 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'SRC-4 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'SRC-10 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'BEFORE_AFTER_FINGERPRINT_EQUAL rc=0' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt | evidence/vc6-storylab-dryrun.txt（SRC-2/3/4/10 四目标命中 + dry-run 前后指纹一致）+ evidence/vc6-intersection.txt（INTERSECTION=0）；StoryLab status 既有脏态 744 行照实记录于 24-verifier.md:18 |
| VC-7 | 部署对账：5 部署位 + .agents 位 + plan-writer 同步完成，verify.sh 全过且变更文件各部署位 diff=0 | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/lib/verify.sh && diff -u /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/deploy-diff-before.txt /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/deploy-diff-after.txt | N/A 待部署：24-verifier.md:19 实测两部署位 check-spec-baseline.sh ABSENT；部署未执行，不虚报 verify/diff 通过 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | spec-baseline-table.md | Markdown | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | attest-reject-output.txt | Text | VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | B19-todo-line.txt | Text | VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-4 | spec-brief-dispatch-block.txt | Text | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-5 | verification-crosscheck-table.md | Markdown | VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · spec-baseline-table.md
- **格式**：Markdown
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| MK1 | 四锚硬门保留 | skills/task-planner/scripts/attest-plan.sh:311-331 | target=task_plan.md 和 fixed-string 与 retain 三段式 | 5dcf5c32aafce9e7 |
| SPEC-1 | 不加派发前拦截/不新增 hook/不改 cli/config.json | user-session-log.md:49 | grep -c check-dispatch.sh=0 且 新hook数=0 且 config sha 不变 | 1000e69e86536d27 |

**可复用模板（占位符版）**：

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <MK/SPEC/NA/SRC-id> | <约束原文或 NA 理由> | <path:line> | <可执行比较/存在性判据> | <sha256 或快照锚> |

### 示例 OE-2 · attest-reject-output.txt
- **格式**：Text
- **对应 VC**：VC-3

**完整示例（可直接查看）**：

[spec-baseline] ✗ SPEC-3 无适用 VC 行（事故形态：VC 全为计数）
[spec-baseline] ✗ 内容类四槽缺 rhythm/references
[attest] ✗ 规范基线门未通过,拒绝锁定(Rule 51.15)

**可复用模板（占位符版）**：

[spec-baseline] ✗ <spec_id> <失败原因>
[spec-baseline] ✗ <槽位/检查项> <失败原因>
[attest] ✗ 规范基线门未通过,拒绝锁定(Rule 51.15)

### 示例 OE-3 · B19-todo-line.txt
- **格式**：Text
- **对应 VC**：VC-4

**完整示例（可直接查看）**：

spec-scan=3(must:2/ref:1) baseline=PASS(spec:6) final=PASS(6/6)

**可复用模板（占位符版）**：

spec-scan=<k>(must:<a>/ref:<b>) baseline=PASS(spec:<m>) final=PASS(<p>/<m>)

### 示例 OE-4 · spec-brief-dispatch-block.txt
- **格式**：Text
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

【规范携带块｜Rule 22.4e｜CLI 生成，禁改写/转译】
SPEC-01 命名 ≤12 字 ｜源 AGENTS.md:12 sha:1a2b3c4d
回执必须含逐条核验表：`SPEC-01 | 观测:… | PASS`；缺表=本单元不成立。

**可复用模板（占位符版）**：

【规范携带块｜Rule 22.4e｜CLI 生成，禁改写/转译】
SPEC-<nn> <判定式> ｜源 <anchor> sha:<前8>
回执必须含逐条核验表：`SPEC-<nn> | 观测:… | PASS`；缺表=本单元不成立。

### 示例 OE-5 · verification-crosscheck-table.md
- **格式**：Markdown
- **对应 VC**：VC-4

**完整示例（可直接查看）**：

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-01 | 命名 ≤12 字 | bash scripts/check-naming.sh out.md | 11 字 | progress.md:42 | PASS |

**可复用模板（占位符版）**：

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| <SPEC-id> | <判定式> | <可执行命令> | <实测观测> | <path:line 或回执> | <PASS/FAIL> |

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 隔离与基线（主进程白名单①）
- **Status:** complete
- **Started:** 2026-11-25T17:57:29Z
- **Executor:** 主进程（白名单① git 编排）
- [x] V-1.1: VC-1（Phase 1 验证契约映射）
- [x] V-1.2: VC-5（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] worktree 与基线快照 | 主进程（白名单① git 编排） | skills/task-planner/scripts/run-selftests.sh（基线输出写 plan 目录 tmp/forensics） | check-conflicts.sh rc=1 判读留痕；目标 worktree clean，基点 86f805bd | 10min | 0f/20l/10min | 无 | - | pending |

### Phase 2: 组1 采集与登记（CLI 落盘）
- **Status:** complete
- **Started:** 2026-11-25T18:19:13Z
- **Executor:** general-coder、Code Assistant
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
- [x] V-2.2: VC-2（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] planctl spec-scan 扫描与 sidecar | general-coder | skills/task-planner/scripts/planctl.py | spec-scan --dry-run 不落盘；--write 写 .spec-scan.json 与 findings 回执 | 12min | 1f/90l/12min | /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md | - | pending |
| S3 | [P2] spec-baseline add/set 与 spec-brief | general-coder | skills/task-planner/scripts/planctl.py | SPEC-*/NA-* 可登记，MK* 原样保留；spec-brief 输出含 CLI 生成标记 | 12min | 1f/85l/12min | /mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md | - | pending |
| S4 | [P2] check-spec-baseline.sh 纯 bash 门 | Code Assistant | skills/task-planner/scripts/check-spec-baseline.sh（新增） | 九项计划期检查 + --final；纯 bash/grep/sed/awk，exit 0/1/2 | 13min | 1f/95l/13min | 无 | - | pending |

### Phase 3: 组2 生成面与档位
- **Status:** complete
- **Started:** 2026-11-25T18:45:07Z
- **Executor:** general-coder、Code Assistant、executor
- [x] V-3.1: VC-1（Phase 3 验证契约映射）
- [x] V-3.2: VC-3（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] init 注入骨架与档位单一化 | general-coder | skills/task-planner/scripts/init-session.sh | 所有档位注入规范基线骨架；mini 不豁免；档位与 JSON 模板同源 | 13min | 1f/95l/13min | 无 | - | pending |
| S6 | [P3] 档位反向错配与项目级模板白名单 | Code Assistant | skills/task-planner/scripts/check-tier-consistency.sh, skills/task-planner/scripts/check-template-type.sh | 轻量模板+standard 标签硬错；项目级 *-type.md 被白名单接受 | 12min | 2f/80l/12min | 无 | - | pending |
| S7 | [P3] 粒度三值未填违规化 | Code Assistant | skills/task-planner/scripts/check-plan-dispatch.sh | JSON 原生计划粒度三值未填/不可解析不再 SKIPPED，改为违规 | 8min | 1f/45l/8min | 无 | - | pending |
| S8 | [P3] mini-lite 与 longform JSON 模板 | executor | skills/task-planner/templates/json/mini-lite.template.json, skills/task-planner/templates/json/longform-continuity.template.json | mini-lite 紧凑 sec-spec-baseline；longform 全量版并从 lineage.pruned 移除规范基线 | 10min | 2f/70l/10min | 无 | - | pending |
| S9 | [P3] writing 与 script-dev JSON 模板 | executor | skills/task-planner/templates/json/writing.template.json, skills/task-planner/templates/json/script-dev.template.json | 两模板加全量 sec-spec-baseline 并从 pruned 移除规范基线 | 10min | 2f/70l/10min | 无 | - | pending |
| S10 | [P3] storyboard JSON 模板 | executor | skills/task-planner/templates/json/storyboard.template.json | 全量 sec-spec-baseline、pruned 移除规范基线；31 个 MD variant 不动 | 8min | 1f/50l/8min | 无 | - | pending |

### Phase 4: 组3 锁定验收接线 + 组4 驱动点
- **Status:** complete
- **Started:** 2026-11-25T19:10:52Z
- **Executor:** Code Assistant、general-coder
- [x] V-4.1: VC-3（Phase 4 验证契约映射）
- [x] V-4.2: VC-4（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S11 | [P4] attest 与 check-complete 接线 | Code Assistant | skills/task-planner/scripts/attest-plan.sh, skills/task-planner/scripts/check-complete.sh | 四锚后 shell-out spec 门，不过不锁；VC-GATE 后 SPEC-GATE；--skip-spec-gate 须披露 | 12min | 2f/90l/12min | 无 | - | pending |
| S12 | [P4] B19 基线 todo 与裁剪例外 | general-coder | skills/task-planner/scripts/sync-todos.sh | B19 证据串与命令列；:579 裁剪表 mini 不裁；--help 文案同步 | 12min | 1f/85l/12min | 无 | - | pending |
| S13 | [P4] 恢复 mustkeep 与 hook 回放 | general-coder | skills/task-planner/scripts/lib/plan-recovery.sh, skills/task-planner/scripts/zcode-userpromptsubmit.sh | mustkeep 增 SPEC 行；回放块增规范基线行且 ≤8 行 | 10min | 2f/60l/10min | 无 | - | pending |

### Phase 5: 组5 派发验收契约 + 组6 条款与撰写者契约
- **Status:** complete
- **Started:** 2026-11-25T19:20:42Z
- **Executor:** executor
- [x] V-5.1: VC-2（Phase 5 验证契约映射）
- [x] V-5.2: VC-4（Phase 5 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S14 | [P5] 派发块与核验表模板 | executor | skills/task-planner/templates/subagent_dispatch.md, skills/task-planner/templates/verification.md | {spec_baseline} 必填且注明来自 spec-brief；回执增逐条核验表区块 | 10min | 2f/85l/10min | 无 | - | pending |
| S15 | [P5] 核心条款 51.15 与模板映射 | executor | skills/task-planner/references/critical-rules.md, skills/plan-template-kit/references/template-mapping.md | 51.15 就地增补全档位/四槽/SRC-NA/扫描回执/锁门；51.1a 锚清单；项目级模板优先 | 12min | 2f/95l/12min | 无 | - | pending |
| S16 | [P5] 模板 kit 与 advisor 同步 | executor | skills/plan-template-kit/references/critical-rules-template.md, skills/plan-template-advisor/SKILL.md | 38.3 mini 白名单加规范基线；38.6 内容类不自动降档；advisor 口径同步 | 12min | 2f/80l/12min | 无 | - | pending |
| S17 | [P5] 纪律条款与 SKILL 联动 | executor | skills/task-discipline/references/critical-rules-discipline.md, skills/task-planner/SKILL.md | 106.7 与 Rule 85 输入素材入 reference 槽；SKILL 增 spec-scan/spec-brief 两行调用 | 10min | 2f/75l/10min | 无 | - | pending |
| S18 | [P5] plan-writer prompt 正文与 CHANGELOG | executor | skills/task-planner/companion/agents/plan-writer.md, CHANGELOG.md | 仅改 plan-writer prompt 正文（不动 model/frontmatter）；新增必填逐条处置与四槽 | 8min | 2f/65l/8min | 无 | - | pending |
| S19 | [P5] 仓库 AGENTS 规则区间 | executor | AGENTS.md | Rules 1-113 区间与规范基线导航对齐，不改其他条款 | 5min | 1f/15l/5min | 无 | - | pending |
| S20 | [P5] 卫星技能机器面口径 | executor | skills/task-dispatch/references/critical-rules-dispatch.md, skills/verification-gate/references/critical-rules-verification.md | 22.4e/84.15/84.7 写明计数型判据不得单独充当 SPEC 覆盖 | 10min | 2f/80l/10min | 无 | - | pending |
| S21 | [P5] verification-gate SKILL 同步 | executor | skills/verification-gate/SKILL.md | 核验表消费口径与规则条款一致 | 6min | 1f/35l/6min | 无 | - | pending |

### Phase 6: 组7 测试 + 变异复演 + 独立复核
- **Status:** complete
- **Started:** 
- **Executor:** Test Engineer、Verifier、critic
- [x] V-6.1: VC-2（Phase 6 验证契约映射）
- [x] V-6.2: VC-3（Phase 6 验证契约映射）
- [x] V-6.3: VC-4（Phase 6 验证契约映射）
- [x] V-6.4: VC-5（Phase 6 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S22 | [P6] 新 selftest 与注册表 | Test Engineer | skills/task-planner/scripts/selftest-spec-baseline.sh, skills/task-planner/scripts/selftest-registry.tsv | 正例/负例 + 事故形态夹具；≤6 用例/步，登记注册表 | 14min | 2f/95l/14min | 无 | - | pending |
| S23 | [P6] 既有 tier/template pin 更新 | Test Engineer | skills/task-planner/scripts/selftest-plan-tier.sh, skills/task-planner/scripts/selftest-template-json.sh | 受影响 pin 与新增 spec 区块对齐，零新增 FAIL | 10min | 2f/60l/10min | 无 | - | pending |
| S24 | [P6] dispatch pin 更新 | Test Engineer | skills/task-planner/scripts/selftest-dispatch.sh | 派发块 CLI 生成与回执核验表断言同步 | 8min | 1f/40l/8min | 无 | - | pending |
| S25 | [P6] 独立复核（验证独立性） | Verifier | verification.md（只读复核） | VC-1..VC-7 逐条机械面+语义面复核，交叉验证记录落 findings | 8min | 0f/30l/8min | 无 | - | pending |
| S26 | [P6] 计划审计 | critic | subagent-state/01-plan-writer.md（只读审计） | 计划完整性与已批准方案一致性审计，0C/0I 才 APPROVED | 8min | 0f/35l/8min | 无 | - | pending |

### Phase 7: 合并回 master + 部署对账 + 簿记（主进程白名单①②）
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（白名单①② git/部署编排）
- [x] V-7.1: VC-5（Phase 7 验证契约映射）
- [x] V-7.2: VC-6（Phase 7 验证契约映射）
- [x] V-7.3: VC-7（Phase 7 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S27 | [P7] 合并回 master + 部署对账 + worktree 清理 | 主进程（白名单①② git/部署编排） | skills/task-planner/scripts/smart-merge-back.sh | merge --no-ff wt/分支 → verify.sh → 5 位 diff=0 → worktree remove + branch -d；plan merge_back 回填 | 12min | 1f/45l/12min | 无 | - | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| MK1 | 四锚硬门：需求原文/R 行/R→VC 映射/根源覆盖表，缺失拒锁且无 --skip 逃生口 | skills/task-planner/scripts/attest-plan.sh:311-331 | target=skills/task-planner/scripts/attest-plan.sh｜fixed-string｜retain（四锚逻辑保留，SPEC 门后置） | 5dcf5c32aafce9e7bc02193d0b184febbc65d065acdc0d62eae93f13b4464c74 |  |  |  |  |
| MK2 | 固定 todo 基线组 B1-B18 与 --help 文案、同步逻辑 | skills/task-planner/scripts/sync-todos.sh:373-430,579 | target=skills/task-planner/scripts/sync-todos.sh｜fixed-string｜retain（B1-B18 逐字保留，仅增量 B19） | 2a1aa52cf7e336c09cea580627fedb440b31ab89f2599fe70d8d84e484913568 |  |  |  |  |
| MK3 | general 模板恒合法，项目级模板白名单判定口径 | skills/task-planner/scripts/check-template-type.sh:20-40 | target=skills/task-planner/scripts/check-template-type.sh｜fixed-string｜retain（general 恒合法不改） | b14096d5d33509d622c9f233e39b650d8156c3a2628b3e23da4c2cbb66ea8f97 |  |  |  |  |
| MK4 | 非 mini 档 init 既有行为（模板选择/文件创建/渲染）逐字节不变 | skills/task-planner/scripts/init-session.sh:826-851,1216-1221 | target=skills/task-planner/scripts/init-session.sh｜fixed-string｜retain（仅新增规范基线注入与守卫调用） | 0d40b764fa9ff9ef5747e70f28f5f9701540956b7868283f304de9515d23e76c |  |  |  |  |
| MK5 | 派发前拦截门不纳入本次改动：check-dispatch.sh 零改动 | skills/task-planner/scripts/check-dispatch.sh（全文件） | target=skills/task-planner/scripts/check-dispatch.sh｜sha256｜retain（sha 不变=合规） | 2438c4906fccdd7b077d6fed5fa53920783d9b05a48b84b2044568507bfda5fc |  |  |  |  |
| SPEC-1 | 不加派发前拦截、不新增 hook、不改 ~/.zcode/cli/config.json（用户 2026-11-23 裁决，material §3） | user-session-log.md:49 + plan-brief.md:46 | grep -c 'check-dispatch.sh' <变更清单>=0 ∧ 新 hook 文件数=0 ∧ sha256(~/.zcode/cli/config.json) 不变 | de611545fbf3 |  |  | * | PASS |
| SPEC-2 | shell 不依赖 Python/Node；--dry-run 安全默认；CLI 新参数带默认值不改既有行为；plan-state.json 权威、禁手工 Edit 四个派生 MD | AGENTS.md:86-89 + /home/terry/.zcode/AGENTS.md §五 | check-spec-baseline.sh 变更脚本 grep -c python=0 且 grep -c jq=0；CLI 新参数缺省值=逐参可查；派生 MD 无手工编辑标记 | 8d5f3b56b1b2 |  |  | * | PASS |
| SPEC-3 | 实现类任务必须 worktree 隔离（tmp/worktrees/<task-id>，分支 wt/<task-id>），完成后合并回 master 并清理 | /home/terry/.zcode/AGENTS.md:95 | git worktree list 输出行数≥1 且含 tmp/worktrees/task-spec-consumption-chain-20261126 ∧ 分支名前缀=wt/ ∧ 合并后列表中该路径行数=0 | 750743b441c8 |  |  | * | PASS |
| SPEC-4 | 只做技能层，StoryLab 不动；不用重放，只做机制级验证（用户原话 #2） | user-session-log.md:55-56 | git -C /mnt/data/dev/StoryLab status --short 输出行数=0 且 本次变更文件路径集合与 /mnt/data/dev/StoryLab 前缀交集=0 | de611545fbf3 |  |  | * | PASS |
| SPEC-5 | 计划创建/审核第一动作=展示完整产出示例实物（真实路径 + 同结构占位模板 + 审查命令），再写条款（Rule 113.10） | skills/task-planner/references/critical-rules.md:109 + examples/json-template-upgrade/review.md:1 | output_examples 条目数≥5 ∧ 每条 example/template/vc_refs 非空 ∧ 审查命令 C1-C8 实测一致 | 4460181488fc |  |  | * | PASS |
| SPEC-6 | S-unit 粒度三值上限：step_max_files=2 / step_max_lines=100 / step_max_minutes=15 | skills/task-planner/config.json:510-513 | 每条 S-unit 粒度 Nf<=2 ∧ Nl<=100 ∧ Nmin<=15（本计划 27 行全实填） | 1000e69e865363d2f3004c93dd6d9858ac379b0fac0b5ffa9d13996524a2874b |  |  | * | PASS |
| SRC-1 | AGENTS.md | agents | pending | 0211b997e4d0 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | plans/task-spec-consumption-chain-20261126/user-session-log.md | requirement | pending | de611545fbf3 |  |  |  |  |
| SRC-4 | skills/task-planner/scripts/selftest-registry.sh | asset | pending | 7dfd08ff8776 |  |  |  |  |
| SRC-5 | skills/task-planner/scripts/selftest-registry.tsv | asset | pending | 6943fb581f96 |  |  |  |  |
| SRC-6 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-7 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-8 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-9 | CHANGELOG.md | agents-path | pending | 3fdc652b057b |  |  |  |  |
| SRC-10 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-11 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-12 | README_zh.md | agents-path | pending | 1c563a6dc0df |  |  |  |  |
| SRC-13 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-14 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-15 | plans/INDEX.md | agents-path | pending | 1947043a2764 |  |  |  |  |
| SRC-16 | plans/task-spec-consumption-chain-20261126/findings.md | agents-path | pending | 8061531c7a4c |  |  |  |  |
| SRC-17 | plans/task-spec-consumption-chain-20261126/knowledge-brief.md | agents-path | pending | 08af6e2632b5 |  |  |  |  |
| SRC-18 | plans/task-spec-consumption-chain-20261126/notepad-learnings.md | agents-path | pending | cbe7ec7d2855 |  |  |  |  |
| SRC-19 | plans/task-spec-consumption-chain-20261126/plan-state.json | agents-path | pending | 6191adda6f09 |  |  |  |  |
| SRC-20 | plans/task-spec-consumption-chain-20261126/task_plan.md | agents-path | pending | fc468f98ec6e |  |  |  |  |
| SRC-21 | plans/task-spec-consumption-chain-20261126/verification.md | agents-path | pending | 4e511bcf5f91 |  |  |  |  |
| SRC-22 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-23 | skills/plan-cost-guard/references/billing.md | agents-path | pending | fd4fdc3216ff |  |  |  |  |
| SRC-24 | skills/task-planner/config.json | agents-path | pending | 1000e69e8653 |  |  |  |  |
| SRC-25 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-26 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 9e357d1807c3 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| NA-1 | SRC-4 selftest-registry.sh=本任务交付物自身，登记动作由 VC-2 的 registry 校验覆盖，无额外行为约束 | n/a |  |  |  |  |  |  |
| NA-2 | SRC-2 CLAUDE.md=项目机制文档，对本任务的增量约束已由 SRC-1(AGENTS.md) 承载的 SPEC-2 覆盖 | n/a |  |  |  |  |  |  |
| NA-3 | SRC-5 selftest-registry.tsv=本任务交付物自身（S 单元已含登记断言），无额外行为约束 | n/a |  |  |  |  |  |  |

## 📦 进度产出基线
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| 新增可执行文件数 | 0（组 1/7：check-spec-baseline.sh + selftest-spec-baseline.sh） | 交付时 =2 | 禁止删既有门控或用 stub 顶替 | 执行期实填：2（check-spec-baseline.sh + selftest-spec-baseline.sh，2026-11-26 在案） |
| 变更文件数（组 1-7） | 约 34（plan-brief.md §3 逐文件清单；实施前以 worktree git status --short 定数） | 交付清单逐文件对账，无清单外改动 | 禁止扩大到 StoryLab / 31 个 MD variant / cli/config.json | 待执行期定数 |
| master selftest FAIL 集合 | 待 P1 由 run-selftests.sh --fresh 采集到 tmp/forensics/master-fail-set.txt | 改后 FAIL 集合与基线 diff=0 | 禁止以跳过/缓存复用冒充零新增 | 待执行期采集 |
| 冲突扫描信号与 worktree 洁净度 | check-conflicts.sh rc=1：11 未提交文件（均为他计划）、3 额外 worktree、4 遗留 wt/*、36 未完成任务；目标 worktree clean 于 86f805bd | 目标 worktree 内改动全部属于组 1-7 清单 | 禁止在主仓或其他 worktree 写受管文件 | 已核（2026-11-25T17:25Z） |

## ⚠️ 执行范围限制
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| allow | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/（组 1-6 逐文件清单）, /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/（本计划目录）, /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/tmp/worktrees/task-spec-consumption-chain-20261126（隔离开发） |  |
| deny |  | /mnt/data/dev/StoryLab/**, /home/terry/.zcode/cli/config.json, skills/task-planner/scripts/check-dispatch.sh, skills/task-planner/templates/variant/*.md（31 个 MD variant）, 其他 worktree 与主仓受管文件, 事故会话 sess_8ef5b202 产物, 新增 hook / 派发前拦截 |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P4 | 门过严误伤存量计划 | 7 | 4 | 5 | 140 | 先以存量 22 个 plan-state 抽样回归；误伤则收紧检查面为「新计划且声明 spec 块」，并记 open_questions 交主进程，禁直接关闭门 |
| P6 | selftest pin 大面积漂移 | 6 | 4 | 4 | 96 | 按 selftest-registry.tsv 分组定位，先恢复 master 基线 FAIL 集合，再逐 pin 增量修复 |
| P7 | 部署位与源仓不一致 | 8 | 3 | 5 | 120 | 部署前逐位备份 + 逐文件 diff 判向；发现漂移立即 git restore 部署位并停止对账，交主进程裁决 |
| P4 | hook 回放块超长（>8 行） | 5 | 3 | 4 | 60 | 回放块只放一行摘要 + 路径；采用 sed 行数断言守护，超限回退为路径引用 |

## Key Questions
- open_questions: 验收口径写的是 planctl check --plan-dir <dir>（无检查项），但盘上 planctl.py:2761 将 name 设为必填 choices，裸调用报 usage/rc2（无 FAIL 行）。 — 计划期已按四个具名门实跑：vc-nonvacuous/rvc/audit/evidence 全 PASS，validate PASS；请主进程裁定是否视为等价满足，或把验收口径改为具名门全 PASS。不修改已批准方案。

## Decisions Made
| Decision | Rationale |
|---|---|
| [intent-switch] 旧=task-tier-deadzone-fix-20261125（他会话所有，4/4 Phase complete）新=task-spec-consumption-chain-20261126 触发=原话#1 判定=D 确认=ExitPlanMode批准 时间=2026-11-25T17:25:37Z | user-session-log.md #1/#3；旧任务已完成且属另一会话，本任务按新意图独立立项，不继承其执行态 |
| enforce 为默认；--skip-spec-gate 须交付披露 | 对齐 --skip-goal-check/--skip-template-check 先例；逃生口不得静默使用（plan-brief.md §3 组3） |
| plan-writer 仅改 prompt 正文，不动 model/frontmatter | frontmatter 为模型路由 truth source；宪法 §六保护区要求显式授权（plan-brief.md §3 组6） |
| 模板只改 5 个 JSON（mini-lite/longform-continuity/writing/script-dev/storyboard），31 个 MD variant 不动 | render 自动出块；MD variant 为教学视图，避免双源漂移（plan-brief.md §3 组2） |
| 不做派发前拦截、不新增 hook、不改 cli/config.json | 用户 2026-11-23 裁决（user-session-log.md:49 + plan-brief.md §3 约束） |
| 验收只做机制级验证，不做 StoryLab 剧集重放 | user-session-log.md:56 原话裁决；StoryLab 仅只读 dry-run 取证（plan-brief.md §3 验证 5） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| plan-compass 升级警告×2 指向 worktree 内陈旧已提交计划(task-sp-os-invocation-audit-20261124)——会话 cwd 曾进入 worktree 致 hook 活跃计划解析歧义；活跃计划 findings/progress 实际持续经 planctl 回填。已按 Rule 26.3 登记 | 0 | 后续工具调用统一主检出收尾+绝对路径；回填节奏保持 | worktree 操作一律绝对路径子命令，命令不在 worktree 目录收尾 |
| 全量 fresh 回归 111 脚本 FAIL=14（基线 0）：active-plan/doc-script-paths/evidence-anchor/evidence-goal-gate/execution-stability/final-gate-hash/gate-injection/git-baseline/mechanism-profile/plan-audit-gate/requirement-coverage/session-log/summary-readability/vc-gate；根因=新 fail-closed 门拦 legacy 夹具+pin 断言旧门链文本 | 0 | 已派综合修复单元（zero-SPEC --final SKIP 语义+夹具/断言升级，禁弱化门本体） | fail-closed 新门上线必须先跑全量回归分类而非仅子集 |
| Verifier 三项 blocker：①VC-5 git-baseline 4 FAIL ②VC-3/VC-4 复演证据只留 /tmp 已删+evidence 占位 ③attest SHA ef86e453 vs 当前产物 2047742b 失配（锁后合法 render 未重锁） | 0 | ①并入 E2 修复 ②复演 R1 重建并把原始输出持久化 evidence/ ③终验前用工作树 attest 最终重锁 | 证据一律落计划目录 evidence/；最终 render 后必须重锁 |
| plan-compass 升级警告×2 复发（cwd=worktree 期间 hook 解析到 worktree 内陈旧已提交计划 task-sp-os-invocation-audit-20261124）；活跃计划 findings/progress 实际全程 planctl 回填正常 | 0 | 会话 cwd 已锚回主检出；E1 同族，属 hook 活跃计划解析对 cwd 的敏感性，非回填缺失 | worktree 内作业时 hook 活跃计划解析建议锚定主仓 plans（机制面改进另行登记） |

## Goal: 规范基线成为与用户需求原文同级的一等公民，规范消费驱动链（init→CLI→attest→B19→spec-brief→终验）全链路机器可核验，VC-1..VC-7 全过后合并回 master 并完成部署对账

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析;Executor 字段=委派门控机器事实源;mini 豁免）
| Phase | 命中工具面 | 选择理由 |
|---|---|---|
| P1 | git worktree + check-conflicts.sh + run-selftests.sh | 宪法 §十一要求隔离；先取 master FAIL 基线 |
| P2 | planctl.py + Bash/awk（check-spec-baseline.sh） | CLI 权威写入 + 纯 bash 门，避免引入 Python 依赖 |
| P3 | Bash 门控 + JSON 模板编辑 | 档位错配与粒度绕过由既有门扩展 |
| P4 | attest/check-complete/sync-todos 接线 | 复用既有锁门/终验/todo 驱动点，不加 hook |
| P5 | Markdown 条款与派发模板同步 | 文本条款与机器面口径同源；plan-writer 仅改 prompt 正文 |
| P6 | selftest + Verifier/critic 独立复核 | 机制级验证；事故夹具正反例与回归零新增 |
| P7 | smart-merge-back.sh + verify.sh | 合并回 master 与 5 部署位对账（计划批准即授权） |

## 📚 必要知识储备
| 类别 | 名称 | 定位 | 必读 |
|---|---|---|---|
| 项目内部 | 计划材料包（唯一口径） | plans/task-spec-consumption-chain-20261126/plan-brief.md §3/§4/§5 | ☑ |
| 项目内部 | 产出示例权威实物 | examples/json-template-upgrade/review.md §1-§4（C1–C8 审查命令） | ☑ |
| 项目内部 | 粒度上限与 CLI 写入面 | skills/task-planner/config.json:510-513 + scripts/planctl.py:2679-2762 | ☑ |
| 项目内部 | 台账供料简报 | plans/task-spec-consumption-chain-20261126/knowledge-brief.md §2/§3/§5 | ☑ |
- **调研需求三态（Rule 75.1）**：LOCAL-ONLY——十项根因缺口均有盘上证据，StoryLab 只读取证；NET-* 不适用（不依赖外部事实）。
- [x] 项目内部 · 必读
- [x] 项目内部 · 必读

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
| 2026-11-25T17:25Z | 与原意图 task-tier-deadzone-fix 不同；已登记 [intent-switch] D1 | 全部 | 按批准方案执行，无漂移 |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理/主进程 Phase 数 | 5/2（P1/P7 主进程白名单① git 编排与②部署；其余 5 Phase 派发） |
| 主进程直做 Phase 清单 + 委派率 | P1/P7（Rule 25.3 白名单①②）；委派率 5/7≈0.71 ≥ 0.7 |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 | 2026-11-25T17:25Z | plan-writer（降级链单写者） | 把已批准方案落成合规计划文件 | done | planctl add/set + render 写入；R 行双锚、VC-1..VC-7、7 Phase/27 S-unit、spec/decision/fmea/output_examples 齐备 | plan-state.json:全文件 | findings.md F-01..F-05 | /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/subagent-state/01-plan-writer.md |

## 📦 Batch Report（Rule 18.6 — 留空会被 check-complete 拦）
| 字段 | 值 |
|---|---|
| `total` | n/a（本任务为机制改造，非每单元独立判断的批量生成） |
| `success` | n/a |
| `failed` | n/a |
| `failure_rate` | n/a |
| `sampled_pass` | n/a |
| `sampled_fail` | 任务 <5 单元不触发抽样 |
| `pre_check` | Q1:否 / Q2:有客观验收（VC 命令） / Q3:能（worktree 可弃） |
| `rollback_point` | wt/task-spec-consumption-chain-20261126 @ 86f805bd（合并前可弃） |

## 🧩 输出示例与格式契约（Rule 113）
> 展示义务（Rule 113.10）已履行：权威实物 `examples/json-template-upgrade/review.md` 先行展示；5 条 output_examples 已由 `render-output-example.py` 生成并登记。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| 规范基线表 | Markdown | 见 output_examples OE-1 | 同字段占位模板 OE-1 | VC-2 |
| attest 拒锁输出 | Text | 见 output_examples OE-2 | 同字段占位模板 OE-2 | VC-3 |
| B19 todo 行 | Text | 见 output_examples OE-3 | 同字段占位模板 OE-3 | VC-4 |
| spec-brief 派发块 | Text | 见 output_examples OE-4 | 同字段占位模板 OE-4 | VC-2 |
| 基线-产物核验表 | Markdown | 见 output_examples OE-5 | 同字段占位模板 OE-5 | VC-4 |
填写纪律：① 示例与模板字段集/层级一致；② 示例自包含可查看；③ 无格式交付物写 `none-justified（理由）`；④ 每条 vc_refs 至少映射 1 个已存在 VC。
