<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-skill-audit-remaining-20261127

- task_id: `task-skill-audit-remaining-20261127`
- 时间: created_at=2026-11-26T16:02:29Z / updated_at=2026-11-26T16:49:58Z
template_type: general
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted

## 🎯 用户需求原文
- **R1（目标）** 用户 2026-11-27 原话：连安装脚本都存在着巨大隐患，那么也意味着当前 skill 的问题极其多，也没有达到所谓的完成任务，必须审核分析还有的问题
- **R2（手段）** 审计须逐条给出可复跑命令+原始输出摘要+路径行号+根因+风险+处置建议+复验命令；禁止把 selftest 绿/已完成任务/子代理自报当作无问题证据；本轮只读审计，不改生产代码、不部署

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户 2026-11-27 原话：连安装脚本都存在着巨大隐患，那么也意味着当前 skill 的问题极其多，也没有达到所谓的完成任务，必须审核分析还有的问题 | VC1, VC2, VC3 |  |
| R2 | 手段 | 审计须逐条给出可复跑命令+原始输出摘要+路径行号+根因+风险+处置建议+复验命令；禁止把 selftest 绿/已完成任务/子代理自报当作无问题证据；本轮只读审计，不改生产代码、不部署 | VC1, VC2, VC3, VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 安装/部署链剩余隐患审计：install.sh、lib/install*.sh、detect-tools.sh、verify.sh、smart-merge-back.sh、install-stub.sh 及调用点 | VC1 VC2 |  |
| G2 | 技能体系与门链审计：selftest 覆盖盲区、Rule 115/116 消费、模板/示例/门链互认、部署位形态三态 | VC2 VC3 |  |
| G3 | 产出证据化审计报告：P0/P1/P2 分级、已修/未决/误报三态、逐条复验命令，落盘到本计划目录 | VC3 VC4 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 安装/部署链剩余隐患审计：install.sh、lib/install*.sh、detect-tools.sh、verify.sh、smart-merge-back.sh、install-stub.sh 及调用点 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 技能体系与门链审计：selftest 覆盖盲区、Rule 115/116 消费、模板/示例/门链互认、部署位形态三态 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 产出证据化审计报告：P0/P1/P2 分级、已修/未决/误报三态、逐条复验命令，落盘到本计划目录 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC1, VC2, VC3, VC4 | 范围锁定+示例实物+计划初始化 | 2026-11-26T16:16:24Z |  |
| P2 | complete | S2, S3, S4 | VC1, VC2, VC3, VC4 | 三路并行只读审计 | 2026-11-26T16:16:42Z |  |
| P3 | complete | S5 | VC1, VC2, VC3, VC4 | 主进程证据复核+报告落盘+收口 | 2026-11-26T16:43:14Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC2, VC3 |
| R2 | VC1, VC2, VC3, VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 审计任务非结果级 | 不适用（本任务交付=证据化审计报告，不修改生产代码） | 已修 P0 事故作为判例 AUD-000，未决项逐条登记 | VC2 |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | SPEC-1（AGENTS.md 零改动）+ 范围覆盖：安装/部署链全部入口与关键脚本逐文件有审计记录（28 条发现，A12+B7+C9），含已修 P0 回归与未决项 | grep -cE "^\｜ AUD-" plans/task-skill-audit-remaining-20261127/audit-report.md；期望 28 | audit-report.md 发现总表 28 行：A 12 + B 7 + C 9；各条含绝对路径与命令 |
| VC2 | SPEC-2（CLAUDE.md 零改动）+ 每条发现七要素齐全（命令/输出/锚点/根因/风险/建议/复验），主进程对 P0 与关键 P1 重跑证据一致 | grep -nF "主进程复跑一致" plans/task-skill-audit-remaining-20261127/audit-report.md；逐条重跑命令 | 主进程复跑 D1/D2/D3 与 du/md5/git diff/install.log 证据一致；其余按子代理证据标注未逐条复跑 |
| VC3 | 判别性：AUD-C-7 更正「尚未部署」、AUD-C-2 cursor 无原样源、AUD-B-001 零断言 PASS 反例；PASS 门不得替代问题发现 | grep -nE "AUD-C-7｜AUD-C-2｜AUD-B-001" plans/task-skill-audit-remaining-20261127/audit-report.md；主进程复跑 D1/D2/D3 与 md5 | 报告 §④ 更正「尚未部署」；AUD-C-2 cursor 无原样源；AUD-B-001 判别夹具复现零断言被计 PASS |
| VC4 | 零写入边界：本轮无生产代码改动/无 deploy；SPEC 零改动；审计报告落盘且计划 attest 通过 | git status --short --untracked-files=no -- skills/；git diff --name-only -- AGENTS.md CLAUDE.md ｜ wc -l；bash skills/task-planner/scripts/attest-plan.sh plans/task-skill-audit-remaining-20261127/task_plan.md | git status -- skills/ 空；AGENTS/CLAUDE diff=0；auditreport 287 行；attest SHA 待最终重锁 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 审计报告 audit-report.md | Markdown 表格+审查命令 | VC2, VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 审计报告 audit-report.md
- **格式**：Markdown 表格+审查命令
- **对应 VC**：VC2, VC3

**完整示例（可直接查看）**：

# 审计报告示例（真实行 + 同结构占位模板）

| ID | 等级 | 组件/路径 | 取证命令 | 实际输出摘要 | 根因 | 风险 | 处置建议 | 验证方式 |
|---|---|---|---|---|---|---|---|---|
| AUD-000 | P0·已修 | deploy 槽位 | `grep -n slot_identity_ok skills/task-planner/scripts/smart-merge-back.sh` | `582: slot_identity_ok()` | 父目录 slot 被 --allow-home-slot 放行 | 已修复合并 122e5a6e；SM-17 rc=6 | 保留回归门，不重复修 | selftest-smart-merge.sh → 22 PASS |
| AUD-001 | P1·未决 | cursor 部署位 | `ls ~/.cursor/skills` | 目录为 task-planner 包形态，无 git 原样源 | 事故覆盖后无原样快照 | 无法证明与事故前一致，未做替代 | 提供原样源后逐位 diff；未授权不动 | diff -rq <原样源> ~/.cursor/skills |
| AUD-N | P0/P1/P2 | <绝对路径:行号> | <可复制命令> | <原始输出摘要> | <可验证根因> | <可观察风险> | <最小处置建议> | <可复跑门命令+预期> |

审查命令与预期：
C1 `git -C /mnt/data/dev/task-planner-skill status --short --untracked-files=no` → 仅既有无关改动，审计本轮零写入
C2 `git -C /mnt/data/dev/task-planner-skill log -1 --format=%h %s` → 审计基线提交可见
C3 `bash -n skills/task-planner/scripts/*.sh` → 全部 exit 0
C4 `bash skills/task-planner/scripts/run-selftests.sh --fresh` → 输出总数，FAIL 与基线同集（绿不等于无问题）
C5 `diff <(git -C ~/.zcode show HEAD:skills/task-planner/<file>) ~/.zcode/skills/task-planner/<file>` → 有输出即记录漂移，不擅自覆盖

**可复用模板（占位符版）**：

# 审计报告同结构占位模板

| ID | 等级 | 组件/路径 | 取证命令 | 实际输出摘要 | 根因 | 风险 | 处置建议 | 验证方式 |
|---|---|---|---|---|---|---|---|---|
| AUD-<N> | <P0/P1/P2>·<已修/未决/误报> | <绝对路径:行号> | <可复制命令> | <原始输出摘要，必须真实具体> | <可验证根因> | <可观察风险> | <最小处置建议> | <可复跑门命令+预期> |

审查命令与预期：
C1 `git -C <repo> status --short --untracked-files=no` → <预期输出>
C2 `git -C <repo> log -1 --format=<格式>` → <预期输出>
C3 `bash -n <scripts-glob>` → <预期输出>
C4 `bash <selftest-runner> --fresh` → <预期输出>
C5 `diff <(git -C <pos> show HEAD:<path>) <pos>/<path>` → <预期输出>

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 范围锁定+示例实物+计划初始化
- **Status:** complete
- **Started:** 2026-11-26T16:16:24Z
- **Executor:** 主进程
- [x] V-1.1: VC1（Phase 1 验证契约映射）
- [x] V-1.2: VC2（Phase 1 验证契约映射）
- [x] V-1.3: VC3（Phase 1 验证契约映射）
- [x] V-1.4: VC4（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 范围锁定与新计划初始化（示例实物先行+D 类切换登记）（init-session + planctl 写范围/验收/OE 双件套 + user-session-log 原话 + spec-scan） | 主进程 | plans/task-skill-audit-remaining-20261127/ | attest-plan 锁定 + TodoWrite | 12min | 1f/45l/12min | 无 | - [parallel-group:否] | pending |

### Phase 2: 三路并行只读审计
- **Status:** complete
- **Started:** 2026-11-26T16:16:42Z
- **Executor:** executor(A)、executor(B)、executor(C)
- [x] V-2.1: VC1（Phase 2 验证契约映射）
- [x] V-2.2: VC2（Phase 2 验证契约映射）
- [x] V-2.3: VC3（Phase 2 验证契约映射）
- [x] V-2.4: VC4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 安装/部署链只读审计（枚举入口与调用链，逐脚本查权限/备份/回滚/路径解析/多工具根/幂等，写证据化发现） | executor(A) | skills/task-planner/install.sh｜skills/task-planner/lib/*｜scripts/smart-merge-back.sh | 每条发现附可复跑命令+原始输出+行号；零写入零部署 | 45min | 例外登记（审计大面枚举，按脚本族分组） | 无 | - [parallel-group:是] | pending |
| S3 | [P2] 技能体系门链与 selftest 盲区审计（审计门链覆盖/误绿/存量兼容/Rule 115-116 消费与惰性指针，识别假完成信号） | executor(B) | skills/task-planner/references/*｜scripts/check-*.sh｜scripts/selftest-*.sh｜templates/* | 证据含门命令+输出；判别性负例或反例，零写入 | 45min | 例外登记（门链大面枚举，按族分组） | 无 | - [parallel-group:是] | pending |
| S4 | [P2] 部署位形态与存量对账审计（只读对账 canonical vs 部署位、git 状态、残留 .backup/.stage、cursor 无原样源现状） | executor(C) | ~/.zcode｜~/.claude｜~/.config/opencode｜~/.cursor｜~/.agents/skills | 逐位 diff 命令+输出+时间戳；禁写禁覆盖 | 35min | 例外登记（五位部署逐位枚举） | 无 | - [parallel-group:是] | pending |

### Phase 3: 主进程证据复核+报告落盘+收口
- **Status:** complete
- **Started:** 2026-11-26T16:43:14Z
- **Executor:** 主进程
- [x] V-3.1: VC1（Phase 3 验证契约映射）
- [x] V-3.2: VC2（Phase 3 验证契约映射）
- [x] V-3.3: VC3（Phase 3 验证契约映射）
- [x] V-3.4: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P3] 主进程复核与审计报告落盘（逐条重跑 P0/抽样 P1 证据，合并三路发现，分级排序，写报告+复验命令） | 主进程 | plans/task-skill-audit-remaining-20261127/audit-report.md | VC1-VC4 pass + attest + git status 零生产改动 | 30min | 例外登记（主进程复核+报告，单线连续不可拆） | 无 | - [parallel-group:否] | pending |

## 🧮 根源覆盖表
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 审计任务非结果级 | 不适用（本任务交付=证据化审计报告，不修改生产代码） | 已修 P0 事故作为判例 AUD-000，未决项逐条登记 | VC2 |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:29 | git diff --name-only AGENTS.md ｜ wc -l = 0（本轮零改动） | 68be033d5251 |  |  |  |  |
| SRC-2 | CLAUDE.md | CLAUDE.md:1 | git diff --name-only CLAUDE.md ｜ wc -l = 0（本轮零改动） | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 1c563a6dc0df |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 1947043a2764 |  |  |  |  |
| SRC-13 | plans/task-skill-audit-remaining-20261127/findings.md | agents-path | pending | b482d9d200e3 |  |  |  |  |
| SRC-14 | plans/task-skill-audit-remaining-20261127/knowledge-brief.md | agents-path | pending | 1ccb9c6e5ad2 |  |  |  |  |
| SRC-15 | plans/task-skill-audit-remaining-20261127/notepad-learnings.md | agents-path | pending | 961a701cfaec |  |  |  |  |
| SRC-16 | plans/task-skill-audit-remaining-20261127/plan-state.json | agents-path | pending | 77730d8bef43 |  |  |  |  |
| SRC-17 | plans/task-skill-audit-remaining-20261127/task_plan.md | agents-path | pending | ae67191b551b |  |  |  |  |
| SRC-18 | plans/task-skill-audit-remaining-20261127/verification.md | agents-path | pending | 6118e972b2c3 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 1000e69e8653 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | a70450c93142 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:29 | git diff --name-only AGENTS.md ｜ wc -l = 0（本轮零改动） | 68be033d5251 |  |  | S2,S3,S4 |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | git diff --name-only CLAUDE.md ｜ wc -l = 0（本轮零改动） | 7b4f8ef5a526 |  |  | S2,S3,S4 |  |

## ⚠️ 执行范围限制
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 审计边界 | 读取 /mnt/data/dev/task-planner-skill 源码与计划, 只读检查各工具部署位, 在 plans/task-skill-audit-remaining-20261127/ 写审计报告与检查点 | 修改 skills/ 生产代码, 执行 install.sh/--deploy/verify 写入, 覆盖或替换任何部署位内容, 把本轮审计扩大为修复实施 |

## Next Step
已按 D 类切换到 task-worktree-required-mergeback-20261127；审计报告与结论保持原样

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 审计结论基于未复跑的子代理自报，遗漏真实隐患 | 9 | 4 | 4 | 144 | 主进程对全部 P0 与抽样 P1 逐条重跑命令；报告每条留命令与原始输出 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 本轮只做审核分析，产出证据化审计报告；不实施修复、不执行任何 --deploy、不覆盖部署位 | 用户原话要求「必须审核分析还有的问题」；上轮已授权范围仅限 slot 安全脚本根治，审计后的修复需另行授权 |
| 证据标准=命令+原始输出摘要+绝对路径行号+根因+风险+建议+复验；子代理自报状态不采信，主进程逐条复核 | 用户质疑既有「完成」结论；P0 事故暴露 selftest 绿与假完成不可作为无问题证据 |
| 审计计划按 standard/L1 选 general JSON 权威模板 task_plan.template.json | 计划体量达 standard（3 Phase/5 S-unit/4 VC），init 未迁移模板三件套，按 tier-consistency 门要求对齐 |
| [template-select] 审计计划选 general JSON 权威模板 task_plan.template.json：脚本/门链审计属通用机制任务，创作类项目模板不适用 | tier-consistency 门要求项目级模板存在时登记 [template-select] 理由；D-3 已说明 standard/L1 对齐 |
| D 类意图切换：审计计划已完成交付，新目标为修复工作树判定与合并回主分支缺陷；新建 task-worktree-required-mergeback-20261127，旧计划挂起保持报告与锁定不变 | 用户新指令与审计目标无交集，且明确指出纯 Markdown 大任务豁免 worktree、完成后不合并回主分支均为严重缺陷；按 Rule 94/102 先落盘再执行 |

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
