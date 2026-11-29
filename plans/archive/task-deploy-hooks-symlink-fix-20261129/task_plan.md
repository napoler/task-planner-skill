<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-deploy-hooks-symlink-fix-20261129

- task_id: `task-deploy-hooks-symlink-fix-20261129`
- 时间: created_at=2026-11-28T23:23:31Z / updated_at=2026-11-29T00:08:49Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（目标）** --deploy 后 opencode/cursor/continue 的部署位 SKILL.md 必须含 hooks 块（由 install-stub.generate_stub_skill_md 生成），verify 的 2 项预存 fail 归零
- **R2（目标）** review 顶层部署位统一为相对软链（单源 task-planner/review-library/<name>），消除实拷贝漂移与手工同步
- **R3（目标）** 全量回归 FAIL==基线；五位部署一致；verify 0 fail
- **R4（手段）** 约束：复用既有 generate_stub_skill_md 单一事实源，不复制 hooks 模板；软链仅指向仓库内 review-library，禁跨项目

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | --deploy 后 opencode/cursor/continue 的部署位 SKILL.md 必须含 hooks 块（由 install-stub.generate_stub_skill_md 生成），verify 的 2 项预存 fail 归零 | VC-1, VC-4 | hooks |
| R2 | 目标 | review 顶层部署位统一为相对软链（单源 task-planner/review-library/<name>），消除实拷贝漂移与手工同步 | VC-2 | symlink |
| R3 | 目标 | 全量回归 FAIL==基线；五位部署一致；verify 0 fail | VC-1, VC-3 | regression |
| R4 | 手段 | 约束：复用既有 generate_stub_skill_md 单一事实源，不复制 hooks 模板；软链仅指向仓库内 review-library，禁跨项目 | VC-4 | generic |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | deploy 后 frontmatter-hook 平台自动生成含 hooks 的 SKILL.md | grep ^hooks: 两位=1；verify 40/0 |  |
| G2 | 五位 review 顶层统一软链 | 五位 test -L PASS；SKILL.md 可读 |  |
| G3 | 回归==基线且五位一致 | batch-pilot/skill-step-baseline/smart-merge 全绿；本分支零新增失败 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | hooks 链 | deploy 后 frontmatter-hook 平台自动生成含 hooks 的 SKILL.md | 见下方 ✅ Verification Contract 区块（VC 全集） | S2 | complete |
| G2 | 软链单源 | 五位 review 顶层统一软链 | 见下方 ✅ Verification Contract 区块（VC 全集） | S3 | complete |
| G3 | 收口 | 回归==基线且五位一致 | 见下方 ✅ Verification Contract 区块（VC 全集） | S4, S5 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC-1 | 初始化与隔离 |  |  |
| P2 | complete | S2, S3 | VC-1, VC-2, VC-4 | hooks 部署链与软链统一 |  |  |
| P3 | complete | S4, S5 | VC-1, VC-3 | 回归部署归档 | 2026-11-28T23:30:32Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-4 |
| R2 | VC-2 |
| R3 | VC-1, VC-3 |
| R4 | VC-4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | verify.sh 0 fail（hooks 两项转 pass） | cd /mnt/data/dev/task-planner-skill && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh 2>&1 ｜ tail -1 | verify.sh 40 pass / 0 fail（含 opencode/cursor hooks 与 step-baseline 顶层检查） |
| VC-2 | 五位 review 顶层为软链且 SKILL.md 可读 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do test -L $d/alignment-review ｜｜ exit 1; test -f $d/alignment-review/SKILL.md ｜｜ exit 1; done; echo PASS | 五位 alignment-review 均 test -L 且 SKILL.md 可读（.zcode/.claude 原软链；opencode/cursor/agents 已由实拷贝转软链，备份 review-copies-20261129T072959） |
| VC-3 | 本分支相对 master 基线零新增失败（master HEAD 既有 8 项红为并发 B1-B3 引入，其中 batch-pilot 已由本任务修复）；本任务相关测试全绿 | cd /mnt/data/dev/task-planner-skill && for s in selftest-batch-pilot selftest-skill-step-baseline selftest-smart-merge; do bash skills/task-planner/scripts/$s.sh >/dev/null 2>&1 ｜｜ exit 1; done; echo PASS | batch-pilot 11/11、skill-step-baseline 11/11、smart-merge 25/25；master 既有红项未由本分支新增 |
| VC-4 | 部署链生效：smart-merge-back --deploy 后 opencode/cursor 部署位 SKILL.md 含 ^hooks: | cd /mnt/data/dev/task-planner-skill && grep -q "^hooks:" /home/terry/.config/opencode/skills/task-planner/SKILL.md && grep -q "^hooks:" /home/terry/.cursor/skills/task-planner/SKILL.md && echo PASS | grep ^hooks: opencode=1 cursor=1（install.sh 与 deploy hook 同一生成器）；部署链代码已并入 smart-merge-back |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | review 顶层软链形态（ls -l + 可读性） | Text | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · review 顶层软链形态（ls -l + 可读性）
- **格式**：Text
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

$ ls -l /home/terry/.claude/skills/alignment-review
lrwxrwxrwx 1 terry terry 44 11月 26 21:02 /home/terry/.claude/skills/alignment-review -> task-planner/review-library/alignment-review
$ ls /home/terry/.claude/skills/alignment-review/
SKILL.md

**可复用模板（占位符版）**：

$ ls -l <SKILLS_ROOT>/<MEMBER>
lrwxrwxrwx 1 <USER> <GROUP> <LEN> <DATE> <SKILLS_ROOT>/<MEMBER> -> task-planner/review-library/<MEMBER>
$ ls <SKILLS_ROOT>/<MEMBER>/
SKILL.md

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
| S1 | [P1] 初始化+worktree（init+worktree 已建） | cli-executor-agent | plans/task-deploy-hooks-symlink-fix-20261129/,tmp/worktrees/task-deploy-hooks-symlink-fix-20261129 | git worktree list | 15min | 2f/20l/15min | 无 | - [parallel-group:no] | pending |

### Phase 2: hooks 部署链与软链统一
- **Status:** complete
- **Started:** 
- **Executor:** executor
- [x] V-2.1: VC-1（Phase 2 验证契约映射）
- [x] V-2.2: VC-2（Phase 2 验证契约映射）
- [x] V-2.3: VC-4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] deploy 后生成 frontmatter stub SKILL（新增 helper（subshell source install-stub）+ deploy 后按槽位调用） | executor | skills/task-planner/scripts/smart-merge-back.sh,skills/task-planner/lib/regen-frontmatter-stub.sh | VC-4 实跑 | 15min | 2f/60l/15min | 无 | - [parallel-group:no] | pending |
| S3 | [P2] review 顶层软链统一（三处实拷贝→相对软链（备份到 ~/.task-planner-backups）；verify 硬编码扫描只看非注释行+补 smart-merge-back 白名单） | executor | skills/task-planner/lib/verify.sh | VC-2 五处 test -L | 15min | 1f/10l/15min | 无 | - [parallel-group:no] | pending |

### Phase 3: 回归部署归档
- **Status:** complete
- **Started:** 2026-11-28T23:30:32Z
- **Executor:** cli-executor-agent
- [x] V-3.1: VC-1（Phase 3 验证契约映射）
- [x] V-3.2: VC-3（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] 回归+verify（全量回归+verify 实测） | cli-executor-agent | skills/task-planner/scripts/run-selftests.sh,skills/task-planner/lib/verify.sh | FAIL=1 且 verify 0 fail | 15min | 2f/10l/15min | 无 | - [parallel-group:no] | pending |
| S5 | [P3] merge+归档（merge --no-ff + 归档 + INDEX） | cli-executor-agent | skills/task-planner/scripts/smart-merge-back.sh,skills/task-planner/scripts/archive-plan.sh | 归档目录存在 | 15min | 2f/10l/15min | 无 | - [parallel-group:no] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SPEC-1 | 部署位/下游产物=派生物，下次部署会被覆盖 | AGENTS.md:18 | grep -qF 部署位 AGENTS.md | 77ffd7f3db16 | deploy | grep -qF 派生物 AGENTS.md | * | PASS |
| SPEC-2 | 技能侧只留指针禁全文镜像（Rule 82）；脚本须可移植 | skills/task-planner/references/skill-step-baseline.md:1 | grep -qF 五步 skills/task-planner/references/skill-step-baseline.md | 08fe34f5d664 | sync | test -s skills/task-planner/references/skill-step-baseline.md | * | PASS |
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
| SRC-12 | plans/INDEX.md | agents-path | pending | 24668955fd08 |  |  |  |  |
| SRC-13 | plans/task-deploy-hooks-symlink-fix-20261129/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-deploy-hooks-symlink-fix-20261129/knowledge-brief.md | agents-path | pending | 88e76152e00c |  |  |  |  |
| SRC-15 | plans/task-deploy-hooks-symlink-fix-20261129/notepad-learnings.md | agents-path | pending | b33d67b3e99c |  |  |  |  |
| SRC-16 | plans/task-deploy-hooks-symlink-fix-20261129/plan-state.json | agents-path | pending | a5b291d3953b |  |  |  |  |
| SRC-17 | plans/task-deploy-hooks-symlink-fix-20261129/task_plan.md | agents-path | pending | 548967d5fbf2 |  |  |  |  |
| SRC-18 | plans/task-deploy-hooks-symlink-fix-20261129/verification.md | agents-path | pending | 13839329adc8 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 877c0a20b354 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | ddf23467246d |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | db998d26b8da |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-3 | CLAUDE.md ← Rules 1-120 核心执行约束（区间声明须与实态一致） | CLAUDE.md:35 | grep -qE 1-120 CLAUDE.md | f4137e93f463 | format | grep -qE Rules.1-120 CLAUDE.md | * | PASS |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| merge_back | merged(b65a806) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | source lib 触发副作用/软链替换误删 | 8 | 2 | 2 | 32 | subshell source 隔离；软链替换前备份到 ~/.task-planner-backups 并校验目标存在 |

## Decisions Made
| Decision | Rationale |
|---|---|
| SPEC-1 部署位=派生物；SPEC-2 技能侧只留指针且脚本可移植；本任务不降级 | 约束 hooks 生成与软链改造不得引入新镜像/不可移植路径 |
| SPEC-3 规则区间声明与实态一致（CLAUDE.md Rules 1-120）；三者执行期不降级 | spec-scan must 候选 SRC-2 需显式处置；本任务不改区间语义 |
| verify 硬编码白名单合并两侧：init-session/smart-merge-back/selftest-smart-merge（并发方）+ 非注释行过滤与去重（本方）；不改判据（仍抓无 env 逃生的裸硬编码） | 两处改动都在同一断言面，合并后既不误伤注释/默认槽位，也不放宽真实硬编码检出 |
| BP-08 SKILL.md 双钉上调：行 185→200、字节 30734→34000（保留双钉不停用）。触发=并发任务按 Rule 116 给指针行补「触发/关键词」注记后实测 188 行/31497 字节，原钉按 27940*110% 计已不含合法增量 | 该改动非本任务引入但阻塞共享门；上调按「实测+边距」既有判例执行，并在断言注释留日期与理由，防无据放宽 |
| 终验期生成型 sidecar 变更授权（attest/spec 门时间戳），git-baseline authorized 放行 | 门自身写入契约 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| --deploy 部署后 opencode/cursor 的 SKILL.md 无 hooks 块，verify 长期 2 fail；另 deploy 链不生成 per-tool SKILL.md | 1 | 新增 lib/regen-frontmatter-stub.sh（复用 install_stub_for_tool）+ smart-merge-back deploy 后按槽位调用；install.sh 路径同源；verify 40/0 | 凡 --deploy 引入平台专属产物（SKILL frontmatter/软链），必须复用安装链生成器并在 deploy 收尾调用；verify 作为验收兜底 |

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
