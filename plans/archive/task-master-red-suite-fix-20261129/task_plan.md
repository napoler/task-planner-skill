<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-master-red-suite-fix-20261129

- task_id: `task-master-red-suite-fix-20261129`
- 时间: created_at=2026-11-29T00:58:36Z / updated_at=2026-11-29T01:26:49Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** master 上并发合规会话引入的 8 个红 selftest 全部转绿（execution-stability / proactive-research / media-dispatch / media-agents / mechanism-profile / tool-selection / summary-readability / batch-pilot），且本分支相对 master 零新增失败
- **R2（目标）** 修法保持断言语义等价：只做源搬迁跟随（Rule 75 子文件）、双文件口径（template-mapping + kit）、夹具时间新鲜化；禁下调阈值、禁删断言、禁改判据文案
- **R3（手段）** 用户授权（1-2全部执行）删除临时备份目录 ~/.task-planner-backups/review-copies-20261129T072959：软链验收已通过，无回滚需求
- **R4（手段）** worktree 隔离开发 → 合并 master → 五位部署 → verify 0 fail → check-complete rc=0 → 归档；不触碰保护区条款语义

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | master 上并发合规会话引入的 8 个红 selftest 全部转绿（execution-stability / proactive-research / media-dispatch / media-agents / mechanism-profile / tool-selection / summary-readability / batch-pilot），且本分支相对 master 零新增失败 | VC-1, VC-2 | selftest, regression |
| R2 | 目标 | 修法保持断言语义等价：只做源搬迁跟随（Rule 75 子文件）、双文件口径（template-mapping + kit）、夹具时间新鲜化；禁下调阈值、禁删断言、禁改判据文案 | VC-3 | semantics |
| R3 | 手段 | 用户授权（1-2全部执行）删除临时备份目录 ~/.task-planner-backups/review-copies-20261129T072959：软链验收已通过，无回滚需求 | VC-4 | cleanup |
| R4 | 手段 | worktree 隔离开发 → 合并 master → 五位部署 → verify 0 fail → check-complete rc=0 → 归档；不触碰保护区条款语义 | VC-5 | process |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 红套件全绿且本分支零新增失败 | VC-1 逐脚本 PASS；VC-2 run-selftests --fresh FAIL 集==master 基线 | selftest |
| G2 | 修法零语义放宽 | VC-3 git diff --numstat + 删除行逐条审查（A3 留痕） | semantics |
| G3 | 收口：合并+五位部署+verify+归档+备份删除 | VC-4 test ! -e PASS；VC-5 verify 0 fail | process |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 红套件全绿且本分支零新增失败 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |
| G2 |  | 修法零语义放宽 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |
| G3 |  | 收口：合并+五位部署+verify+归档+备份删除 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1 | 初始化与隔离 |  |  |
| P2 | complete | S2, S3 | VC-1, VC-3 | 红套件根因修复 |  |  |
| P3 | complete | S4 | VC-1, VC-2, VC-3 | 全量回归对账 |  |  |
| P4 | complete | S5 | VC-4, VC-5 | 收口部署归档 | 2026-11-29T01:20:30Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2 |
| R2 | VC-3 |
| R3 | VC-4 |
| R4 | VC-5 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 8 个红套件逐脚本 PASS（SPEC-1 等价修法口径） | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-master-red-suite-fix-20261129 && for s in selftest-execution-stability selftest-proactive-research selftest-media-dispatch selftest-media-agents selftest-mechanism-profile selftest-tool-selection selftest-summary-readability selftest-batch-pilot; do bash skills/task-planner/scripts/$s.sh >/dev/null 2>&1 ｜｜ { echo FAIL $s; exit 1; }; done; echo PASS | 逐脚本实跑全 PASS：execution-stability 19/19、proactive-research 21/21、media-dispatch 11/11、media-agents 10/10、mechanism-profile 19/19、tool-selection 12/12、summary-readability 13/0、batch-pilot 11/11（worktree 版本） |
| VC-2 | 全量回归 FAIL 集 == master 基线（零新增） | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-master-red-suite-fix-20261129 && bash skills/task-planner/scripts/run-selftests.sh --fresh 2>&1 ｜ tail -5 | worktree(master 8f383a83+补丁) run-selftests --fresh: Total: 125 PASS=125 FAIL=0；master 对照 worktree 8 套件仅 execution-stability 红(17/19)，补丁后该套件 19/19 → 零新增失败 |
| VC-3 | 修法等价（SPEC-2）：diff 删除行逐条为旧锚/旧夹具行，无阈值下调/断言删除 | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-master-red-suite-fix-20261129 && git diff master --numstat -- skills/task-planner/scripts | 分支相对 master 仅 selftest-execution-stability.sh 一文件（+14/-3）；其余 5 个曾修改脚本已由 S92 在 master 上改绿，回退为基线版（备份 /tmp/red-suite-backup）；删除行=旧夹具/旧注释，无断言阈值下调 |
| VC-4 | 临时备份目录已删除（用户授权） | test ! -e /home/terry/.task-planner-backups/review-copies-20261129T072959 && echo PASS | rm -rf 后 test ! -e PASS；同级保留 companion/deploy-fix/relocated/task-planner/task-planner-20261129 五目录 |
| VC-5 | 合并后 verify 0 fail 且 check-complete rc=0 并归档（SPEC-1 部署派生口径） | cd /mnt/data/dev/task-planner-skill && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh 2>&1 ｜ tail -1 | install.sh --no-backup 部署后 verify summary: 40 pass / 0 fail；五位部署位 selftest-execution-stability.sh 均含补丁（now= 1）；~/.zcode 位实跑 Total: 19 PASS=19 FAIL=0 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 红套件修复前后 selftest Total 行（以 execution-stability 为例） | Text | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 红套件修复前后 selftest Total 行（以 execution-stability 为例）
- **格式**：Text
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

$ bash skills/task-planner/scripts/selftest-execution-stability.sh | tail -1
Total: 19  PASS=17  FAIL=2   # 修复前（T11a/T11b）
$ bash skills/task-planner/scripts/selftest-execution-stability.sh | tail -1
Total: 19  PASS=19  FAIL=0   # 修复后

**可复用模板（占位符版）**：

$ bash skills/task-planner/scripts/<SELFTEST>.sh | tail -1
Total: <N>  PASS=<N>  FAIL=0

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 初始化与隔离
- **Status:** complete
- **Started:** 
- **Executor:** cli-executor-agent
- [x] V-1.1: VC-1（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 初始化+计划登记+worktree（init/登记/Todo 建立） | cli-executor-agent | plans/task-master-red-suite-fix-20261129,tmp/worktrees/task-master-red-suite-fix-20261129 | git worktree list | 15min | 2f/20l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: 红套件根因修复
- **Status:** complete
- **Started:** 
- **Executor:** executor
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
- [x] V-2.2: VC-3（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] execution-stability 夹具根因修复（夹具补 requirements/vcs + 消费点前移 + created_at 动态化） | executor | skills/task-planner/scripts/selftest-execution-stability.sh | bash selftest-execution-stability.sh | 15min | 1f/60l/15min | 无 | - [parallel-group:no] | pending |
| S3 | [P2] master 对照复核 8 套件红名单（master 8f383a83 跑同 8 套件，确认仅 execution-stability 红） | executor | tmp/worktrees/master-baseline-20261129 | 8 脚本 Total 行 | 15min | 0f/0l/15min | 无 | - [parallel-group:no] | pending |

### Phase 3: 全量回归对账
- **Status:** complete
- **Started:** 
- **Executor:** cli-executor-agent
- [x] V-3.1: VC-1（Phase 3 验证契约映射）
- [x] V-3.2: VC-2（Phase 3 验证契约映射）
- [x] V-3.3: VC-3（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] 全量回归 fresh 对账（--fresh 全量跑，确认 125/125 零失败） | cli-executor-agent | skills/task-planner/scripts/run-selftests.sh | Total: 125 PASS=125 FAIL=0 | 15min | 0f/0l/15min | 无 | - [parallel-group:no] | pending |

### Phase 4: 收口部署归档
- **Status:** complete
- **Started:** 2026-11-29T01:20:30Z
- **Executor:** cli-executor-agent
- [x] V-4.1: VC-4（Phase 4 验证契约映射）
- [x] V-4.2: VC-5（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P4] 合并/部署/verify/归档（merge --no-ff + install.sh --no-backup + verify + archive） | cli-executor-agent | skills/task-planner/install.sh | verify 40/0 | 15min | 1f/10l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 77ffd7f3db16 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | f4137e93f463 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | ec2d6a9e925e |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 36cad4846141 |  |  |  |  |
| SRC-13 | plans/task-master-red-suite-fix-20261129/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-master-red-suite-fix-20261129/knowledge-brief.md | agents-path | pending | f9e64bc8a663 |  |  |  |  |
| SRC-15 | plans/task-master-red-suite-fix-20261129/notepad-learnings.md | agents-path | pending | c2603a70ac12 |  |  |  |  |
| SRC-16 | plans/task-master-red-suite-fix-20261129/plan-state.json | agents-path | pending | f5ac39f079f8 |  |  |  |  |
| SRC-17 | plans/task-master-red-suite-fix-20261129/task_plan.md | agents-path | pending | 548967d5fbf2 |  |  |  |  |
| SRC-18 | plans/task-master-red-suite-fix-20261129/verification.md | agents-path | pending | 13839329adc8 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | da8789368c21 |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | db998d26b8da |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | 部署位/下游产物=派生物，下次部署会被覆盖；改源仓 skills/ → 部署 → verify 对账 | AGENTS.md:18 | grep -qF 派生物 AGENTS.md | 77ffd7f3db16 | process | grep -qF 派生物 AGENTS.md | * | PASS |
| SPEC-2 | 仓库根 CLAUDE.md 为机制说明文档；用户可见行为/机制改动须与文档一致 | CLAUDE.md:1 | grep -c task-planner CLAUDE.md >= 1 | f4137e93f463 | process | grep -c task-planner CLAUDE.md | * | PASS |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 夹具时间新鲜化失败（created_at 仍旧）→ tier 升级 render 覆盖正文，假红复现 | 6 | 3 | 2 | 36 | fixture 内动态 date -u 生成 created_at；回归逐脚本 Total 行核验 |

## Decisions Made
| Decision | Rationale |
|---|---|
| execution-stability 夹具采用动态 created_at + 消费点置基线段之前，不关闭 tier 升级机制 | 根因是夹具时间陈旧触发真实升级链；关机制会掩盖真实行为，改夹具时间保持机制在线 |
| 5 个脚本的锚全部改为「源文件优先 + 随附子文件回退」双文件口径，不删任何断言 | 并发会话把 Rule 75/类别表迁到子文件与 kit；断言计数不变，仅扩展读取面 |
| 删除 review-copies 备份（用户 1-2全部执行 授权）；保留其他备份 | 软链验收已通过，临时备份无回滚需求 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| selftest-execution-stability T11a/T11b 持续 FAIL：attest 报 C9(⑨) SPEC-1 未在正文被点名，而夹具正文已含点名句 | 3 | 定位为 posttooluse tier-upgrade 按夹具 created_at(2026-11-26) 判 elapsed>45min → planctl set/add/render 全量重建 task_plan.md，正文点名句被 render 覆盖；夹具时间改当前 UTC 后 19/19 | 夹具时间字段必须动态生成（禁止历史日期）；凡断言依赖 render 前的正文内容，须先排除自动 render 触发面 |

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
