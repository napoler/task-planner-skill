<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-deploy-slot-safety-20261126

- task_id: `task-deploy-slot-safety-20261126`
- 时间: created_at=2026-11-26T13:09:02Z / updated_at=2026-11-26T16:24:15Z
template_type: general
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted

## 🎯 用户需求原文
- **R1（目标）** 用户原话裁决：脚本根治——修复 smart-merge-back.sh 的 slot 身份校验+备份换位+正确对账基准，列最高优先级安全修复
- **R2（手段）** E-P0-DEPLOY 事故根因必须逐条封堵：validate_slot 无 basename 校验、--allow-home-slot 跳白名单、F5 无备份先删、post-verify 假绿

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话裁决：脚本根治——修复 smart-merge-back.sh 的 slot 身份校验+备份换位+正确对账基准，列最高优先级安全修复 | VC1, VC2, VC3 |  |
| R2 | 手段 | E-P0-DEPLOY 事故根因必须逐条封堵：validate_slot 无 basename 校验、--allow-home-slot 跳白名单、F5 无备份先删、post-verify 假绿 | VC1, VC2, VC3, VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | smart-merge-back.sh 四处安全缺陷修复：①slot 身份断言(basename=skill名+精确命中默认根,不受allow-home-slot影响)②F5 备份换位+失败自动回位 ③post-verify 路径身份断言 ④legacy 恢复失败中止 | VC1 VC2 |  |
| G2 | selftest 负例回放：父目录 slot 必须 REJECTED+事故流程不可绕过；既有 selftest 零新增 FAIL | VC3 VC4 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | smart-merge-back.sh 四处安全缺陷修复：①slot 身份断言(basename=skill名+精确命中默认根,不受allow-home-slot影响)②F5 备份换位+失败自动回位 ③post-verify 路径身份断言 ④legacy 恢复失败中止 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | selftest 负例回放：父目录 slot 必须 REJECTED+事故流程不可绕过；既有 selftest 零新增 FAIL | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  |  | 计划锁定+worktree 创建 | 2026-11-26T13:32:57Z |  |
| P2 | complete |  | VC1, VC2, VC3, VC4 | 四处安全缺陷修复+selftest 负例 | 2026-11-26T13:32:59Z |  |
| P3 | complete |  | VC1, VC2, VC3, VC4 | VC 实弹验证+merge back+归档 | 2026-11-26T14:07:08Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC2, VC3 |
| R2 | VC1, VC2, VC3, VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | SPEC-1（AGENTS.md 零改动）：slot 身份断言在位，父目录级 slot（basename≠task-planner）在 --allow-home-slot 下仍 REJECTED，且默认根祖先/后代不得放行 | grep -n "slot-identity\｜basename" skills/task-planner/scripts/smart-merge-back.sh；selftest 负例 parent_slot_rejected rc=6 | SM-17 PASS rc=6 [slot-identity]；SM-08/10/12/13 零改动；master 基线 SM-17 FAIL 判别成立 |
| VC2 | F5 swap 备份换位：旧 slot 先 mv 到 cache backup（skills 扫描根外），post-verify PASS 后才删；失败路径回位且物理保留备份 | grep -n "backup\｜quarantine" skills/task-planner/scripts/smart-merge-back.sh 检查 swap 段顺序；selftest backup_swap_reversible PASS 且 cache 物理 backup>=1 | SM-18 PASS rc=1 slot回位md5不变 scan残留0 cache物理backup=1；master 基线 FAIL |
| VC3 | post-verify 路径身份断言：篡改 slot basename 时输出 IDENTITY-MISMATCH 而非假绿 IDENTICAL | selftest postverify_identity PASS；grep -n "IDENTITY-MISMATCH\｜slot_identity_ok" 脚本 post-verify 段 | SM-19 PASS rc=6 identity-reject在 无假绿IDENTICAL；grep IDENTITY-MISMATCH/slot_identity_ok master 行 611/677 |
| VC4 | SPEC-2（CLAUDE.md 零改动）+ 回归零新增 FAIL：selftest-smart-merge.sh + selftest-deploy-all-skills.sh + bash -n 全绿/与基线一致 | bash skills/task-planner/scripts/selftest-smart-merge.sh；bash skills/task-planner/scripts/selftest-deploy-all-skills.sh；bash -n scripts/smart-merge-back.sh | SM Total 22 PASS=22 FAIL=0；DA TOTAL 7 PASS/0 FAIL；lazyref 172 pass/0 fail；git diff --name-only 仅 3 脚本 |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | slot-safety-验收形态 | Markdown | VC1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · slot-safety-验收形态
- **格式**：Markdown
- **对应 VC**：VC1

**完整示例（可直接查看）**：

# 修复后判定式与负例输出（用户裁决修正版：暂存/备份在 ~/.cache）

```
slot   = ~/.zcode/skills/task-planner                    → OK
slot   = ~/.zcode/skills                                 → REJECTED [slot-identity]: basename≠task-planner
stage  = ~/.cache/task-planner-deploy/stage.<pid>        （skills 扫描根外）
backup = ~/.cache/task-planner-deploy/backup.<pid>       （skills 扫描根外）
swap前: mv <slot> → <backup>   # 旧技能立即退出扫描根
swap后: mv <stage> → <slot> → post-verify PASS → rm <backup>
失败: mv <backup> → <slot>    # 回位，备份保留
TEST-ACC-01 parent_slot_rejected → rc=1 REJECTED
TEST-ACC-02 backup_swap_reversible → PASS（旧目录回位，且回位期间不在 skills 扫描根）
TEST-ACC-03 postverify_identity → IDENTITY-MISMATCH（非假绿）
TEST-ACC-04 cache_root_outside_git_and_scan → PASS（~/.cache 非 git 仓且非 skills 子路径）
```

**可复用模板（占位符版）**：

# 同结构占位模板

```
slot   = <skill 部署根>/<skill-name>  → OK / REJECTED [slot-identity]: <原因>
stage  = ~/.cache/task-planner-deploy/stage.<pid>   （扫描根外）
backup = ~/.cache/task-planner-deploy/backup.<pid>  （扫描根外）
swap前: mv <slot> → <backup>；swap后: mv <stage> → <slot>；PASS → rm <backup>；FAIL → 回位
TEST-ACC-<N> <case>: rc=<N> (<判定>)
```

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 计划锁定+worktree 创建
- **Status:** complete
- **Started:** 2026-11-26T13:32:57Z
- **Executor:** 主进程
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 计划锁定+worktree（填充计划+OE 双件套+attest+worktree add） | 主进程 | plans/ + tmp/worktrees/ | attest SHA+git worktree list | 10min | 1f/40l/10min | 无 | - [parallel-group:否] | pending |

### Phase 2: 四处安全缺陷修复+selftest 负例
- **Status:** complete
- **Started:** 2026-11-26T13:32:59Z
- **Executor:** executor(A)、executor(B)
- [x] V-2.1: VC1（Phase 2 验证契约映射）
- [x] V-2.2: VC2（Phase 2 验证契约映射）
- [x] V-2.3: VC3（Phase 2 验证契约映射）
- [x] V-2.4: VC4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 四处安全缺陷修复（validate_slot 身份断言+F5 备份换位+post-verify 身份断言+legacy 恢复失败中止） | executor(A) | smart-merge-back.sh | VC1/VC2/VC3 grep+selftest 负例 | 15min | 1f/90l/15min | 无 | - [parallel-group:与 S3 并行] | pending |
| S3 | [P2] selftest 三负例（parent_slot_rejected/backup_swap_reversible/postverify_identity 三负例+事故形态回放） | executor(B) | selftest-smart-merge.sh（+selftest-deploy-all-skills 若需） | VC4 selftest 零新增 FAIL+三负例 PASS | 15min | 1f/90l/15min | 无 | - [parallel-group:与 S2 并行（文件不同）] | pending |

### Phase 3: VC 实弹验证+merge back+归档
- **Status:** complete
- **Started:** 2026-11-26T14:07:08Z
- **Executor:** 主进程
- [x] V-3.1: VC1（Phase 3 验证契约映射）
- [x] V-3.2: VC2（Phase 3 验证契约映射）
- [x] V-3.3: VC3（Phase 3 验证契约映射）
- [x] V-3.4: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] VC 实弹+merge+归档（VC1-4 实弹复核+--no-ff 合并+worktree 清理+归档） | 主进程 | master+worktree+plans/ | git log+worktree 遗留=0 | 20min | 0f/20l/20min 例外登记（git 收尾工序） | 无 | - [parallel-group:S2/S3 完成后] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:29 | AGENTS.md 本任务零改动；本计划选 general 模板与 fix 脚本不触碰仓库指令文件 | 68be033d5251 |  |  |  |  |
| SRC-2 | CLAUDE.md | CLAUDE.md:1 | CLAUDE.md 本任务零改动；终验 diff 对账无差异行 | 7b4f8ef5a526 |  |  |  |  |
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
| SRC-13 | plans/task-deploy-slot-safety-20261126/findings.md | agents-path | pending | 669af49940d1 |  |  |  |  |
| SRC-14 | plans/task-deploy-slot-safety-20261126/knowledge-brief.md | agents-path | pending | 12ac9979072b |  |  |  |  |
| SRC-15 | plans/task-deploy-slot-safety-20261126/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-deploy-slot-safety-20261126/plan-state.json | agents-path | pending | 7801ff6fd9d2 |  |  |  |  |
| SRC-17 | plans/task-deploy-slot-safety-20261126/task_plan.md | agents-path | pending | 6d8bb6ec2c6c |  |  |  |  |
| SRC-18 | plans/task-deploy-slot-safety-20261126/verification.md | agents-path | pending | e897b0c51b8e |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 1000e69e8653 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | 44575ae14469 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:29 | AGENTS.md 本任务零改动；终验 git diff 无 AGENTS.md 差异行 | 68be033d5251 |  |  | S2,S3 |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | CLAUDE.md 本任务零改动；终验 git diff 无 CLAUDE.md 差异行 | 7b4f8ef5a526 |  |  | S2,S3 |  |

## Next Step
已按 D 类切换到 task-skill-audit-remaining-20261127；本计划源码已合并 master 122e5a6e，仍未部署，保持现状不动

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| [用户裁决] 备份/暂存根固定在 ~/.cache/task-planner-deploy/（配置仓 git 外+skills 扫描根外+同文件系统保证 mv 原子）；禁止在 ~/.zcode（git 仓）下新建任何 .deploy-staging/.deploy-backups 目录；stage.<pid>/backup.<pid> 用完即删，不递增目录污染版本库 | 用户指出 .bak/.stage 留在 skills 扫描根会导致旧技能仍生效（方案漏洞）；且 ~/.zcode 是 git 仓，新增备份目录会造成项目混乱；实测 /tmp/~/.cache/~/.zcode 同一 ext4 LV，mv 原子性成立 |
| [重锁前置] 计划哈希变化来自本轮 R/G/VC/Phase/S-unit 正常 planctl 写入（新计划 init 后首次填充），非篡改；D-2 登记后重跑 attest 锁定 | Rule 51.7 无登记的重锁视为篡改信号 |
| [template-select] 安全修复任务选 general 模板理由：脚本缺陷修复+负例 selftest，非创作类任务；项目模板族不适用 | check-tier-consistency 项目模板存在性提示豁免锚 |
| 失败回位后在 cache 根保留物理备份；post-verify 失败先把当前 slot 移到 cache quarantine 再恢复备份，恢复失败回滚 quarantine，禁止 rm -rf slot 先删后恢复 | 用户 OE-1 明确「回位，备份保留」且「我不希望得到任何伤害」；A/B 首轮实现消费备份且存在 slot 缺席窗口 |
| D 类意图切换：用户新指令要求审核分析当前 skill 剩余问题（含安装脚本隐患），旧计划 task-deploy-slot-safety-20261126 已完成源码合并但尚未部署，挂起并保留现状；新建 task-skill-audit-remaining-20261127 只做审计分析，不擅自实施修复或部署 | 用户 2026-11-27 原话「连安装脚本都存在着巨大隐患…必须审核分析还有的问题」；与旧计划目标无交集，按 Rule 94/102 切换，先落盘后执行 |

## 🔗 Subagent Handoff 登记表（Rule 22.5）
| # | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要 | checkpoint 路径 |
|---|---|---|---|---|---|
| 1 | （派发时填写；全程主进程填「无」） |  | pending |  |  |

## 🧩 输出示例与格式契约（Rule 113 · 极简档）
> 本档至少 1 条：完整示例 + 同结构模板（字段可最小化，但结构必须真实可模仿）。
- 交付物 / 格式：article.json / JSON
- 完整示例：`{"title":"示例标题","count":3}`
- 可复用模板：`{"title":"<TITLE>","count":<INT>}`
- 对应 VC：VC-1
