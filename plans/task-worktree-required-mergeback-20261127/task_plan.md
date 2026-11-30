<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-worktree-required-mergeback-20261127

- task_id: `task-worktree-required-mergeback-20261127`
- 时间: created_at=2026-11-26T16:50:34Z / updated_at=2026-11-26T18:47:42Z
template_type: general
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted

## 🎯 用户需求原文
- **R1（目标）** 用户原话：不能因纯 markdown 抛弃工作树；写作/小说等多行大任务强制 worktree，仅只修改一两行可豁免
- **R2（目标）** 用户原话：工作树结束后必须主动合并回主分支，禁止搁置；冲突时 STOP 报告而非静默保留
- **R3（手段）** 以规则+机器门+selftest 判别性负例+真实 worktree 端到端合并闭环交付；实现与验证全程走 worktree，不在主工作树改生产文件

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话：不能因纯 markdown 抛弃工作树；写作/小说等多行大任务强制 worktree，仅只修改一两行可豁免 | VC1, VC3 |  |
| R2 | 目标 | 用户原话：工作树结束后必须主动合并回主分支，禁止搁置；冲突时 STOP 报告而非静默保留 | VC2, VC4 |  |
| R3 | 手段 | 以规则+机器门+selftest 判别性负例+真实 worktree 端到端合并闭环交付；实现与验证全程走 worktree，不在主工作树改生产文件 | VC1, VC2, VC3, VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 工作树判定改按改动量/影响面：纯 MD 大任务 REQUIRED，≤2 行 trivial EXEMPT | bash skills/task-planner/scripts/selftest-worktree-required.sh --fresh 实测 Total: 9 PASS=9 FAIL=0；产物 skills/task-planner/scripts/check-worktree-required.sh |  |
| G2 | 收尾强制合并回 master + worktree remove + branch -d；SM-07 不再把 worktree 保留当 PASS | bash skills/task-planner/scripts/selftest-smart-merge.sh --fresh 实测 Total: 25 PASS=25 FAIL=0；产物 skills/task-planner/scripts/smart-merge-back.sh |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 工作树判定改按改动量/影响面：纯 MD 大任务 REQUIRED，≤2 行 trivial EXEMPT | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |
| G2 |  | 收尾强制合并回 master + worktree remove + branch -d；SM-07 不再把 worktree 保留当 PASS | 见下方 ✅ Verification Contract 区块（VC 全集） | - | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC1, VC2, VC3, VC4 | 示例实物+计划锁定 | 2026-11-26T17:01:48Z |  |
| P2 | complete | S2 | VC1, VC2, VC3, VC4 | 只读定位缺陷锚点 | 2026-11-26T17:02:18Z |  |
| P3 | complete | S3, S4 | VC1, VC2, VC3, VC4 | worktree 内实施规则与门 | 2026-11-26T17:02:37Z |  |
| P4 | complete | S5 | VC1, VC2, VC3, VC4 | 验证+合并回 master+清理 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC3 |
| R2 | VC2, VC4 |
| R3 | VC1, VC2, VC3, VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 实现整改 | 两缺陷：纯 MD 按文件类型豁免；收尾只提示保留不合并 | 判据改改动量+合并回收强制门+selftest 判别+真实闭环 | VC1 VC2 |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | SPEC-1（AGENTS.md 零改动）+ 判定门按改动量：纯 MD >2 行 REQUIRED worktree，≤2 行 EXEMPT；mutation 删判定后门必须 FAIL | bash skills/task-planner/scripts/selftest-worktree-required.sh --fresh；grep -n "REQUIRED worktree" skills/task-planner/scripts/check-worktree-required.sh |  |
| VC2 | 合并回收：worktree clean 且主仓无同范围脏文件时自动 merge --no-ff 回 master + remove + branch -d；SM-07 不再把 worktree保留=是 当 PASS | grep -n "worktree保留=是" skills/task-planner/scripts/selftest-smart-merge.sh；git worktree list；git branch --list "wt/<id>" |  |
| VC3 | SPEC-2（CLAUDE.md 零改动）+ 规则文本同步：critical-rules/worktree-isolation/SKILL/scripts 中纯 Markdown 豁免与只保留工作树锚点按新判据改写，无残留旧口径 | grep -nE "纯[ ]*[Mm]arkdown｜markdown.*豁免｜worktree保留｜CLEANUP" skills/task-planner/references/critical-rules.md skills/task-planner/references/worktree-isolation.md skills/task-planner/SKILL.md skills/task-planner/scripts/*.sh |  |
| VC4 | 回归零新增 FAIL + 本任务自身真实 worktree 端到端合并闭环（提交+merge commit+清理），AGENTS.md/CLAUDE.md 零改动 | bash skills/task-planner/scripts/run-selftests.sh --fresh；git log --oneline -3；git worktree list；git diff --name-only -- AGENTS.md CLAUDE.md ｜ wc -l |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 工作树判定与合并回收产出形态 | Markdown 表+审查命令 | VC1, VC2, VC3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 工作树判定与合并回收产出形态
- **格式**：Markdown 表+审查命令
- **对应 VC**：VC1, VC2, VC3

**完整示例（可直接查看）**：

# 工作树判定与合并回主分支 — 产出形态（真实判例 + 同结构占位模板）

| 场景 | 输入形态 | 现行证据/目标判定 | 机器门命令 | 预期输出 |
|---|---|---|---|---|
| W-1 | 写 20 章小说，全部 .md，改动 >2 行 | 必须 worktree（文件类型无关，看改动量/影响面） | check-worktree-required.sh --files <changed.md> --lines <N> | REQUIRED worktree: lines=N>2 rc=0 |
| W-2 | README 修 1 行 typo | 可豁免（≤2 行 trivial） | 同命令，lines=1 | EXEMPT trivial: lines=1<=2 rc=0 |
| W-3 | 任务完成，worktree clean，主仓无同范围脏文件 | 主动合并 master + remove + branch -d | git log --oneline -2 + git worktree list | 出现 merge(wt/<id>): 且列表无该 wt，分支为空 |
| W-4 | 主仓有同范围未提交改动 | STOP 报告，不覆盖、不搁置 | git status --short -- <scope> | 输出冲突文件清单 + MERGE_BLOCKED_SCOPE_DIRTY |
| W-0（真实判例） | selftest-smart-merge.sh SM-07 现状 | CLEANUP行=在 worktree保留=是 = 缺陷证据 | grep -n "worktree保留=是" skills/task-planner/scripts/selftest-smart-merge.sh | 命中该断言，证明提示后保留被当成通过 |

审查命令与预期：
C1 grep -nE "纯[ ]*[Mm]arkdown|markdown.*豁免|worktree保留" skills/task-planner/references/critical-rules.md skills/task-planner/references/worktree-isolation.md skills/task-planner/scripts/*.sh → 列出需修订锚点
C2 bash skills/task-planner/scripts/selftest-worktree-required.sh --fresh → 删判定后必须 FAIL
C3 bash skills/task-planner/scripts/run-selftests.sh --only worktree → FAIL 与基线同集，零新增
C4 git -C <repo> worktree list + git -C <repo> branch --list "wt/<task-id>" → 完成后无残留
C5 git -C <repo> log --oneline -2 → 存在 merge(wt/<task-id>) 提交

**可复用模板（占位符版）**：

# 工作树判定与合并回主分支 — 同结构占位模板

| 场景 | 输入形态 | 判定 | 机器门命令 | 预期输出 |
|---|---|---|---|---|
| <场景ID> | <改动形态+行数> | <REQUIRED/EXEMPT/MERGE_BLOCKED> | <可复跑命令> | <预期输出含 rc> |

审查命令与预期：
C1 grep -nE "<关键词>" <规则路径> → <预期锚点清单>
C2 bash <selftest> --fresh → <预期 mutation 结果>
C3 bash <runner> --only <族> → <预期 FAIL 同集>
C4 git -C <repo> worktree list + git -C <repo> branch --list <pattern> → <预期空>
C5 git -C <repo> log --oneline -2 → <预期 merge 提交>

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 示例实物+计划锁定
- **Status:** complete
- **Started:** 2026-11-26T17:01:48Z
- **Executor:** 主进程（③：git 编排/计划簿记/机械验证）
- [x] V-1.1: VC1（Phase 1 验证契约映射）
- [x] V-1.2: VC2（Phase 1 验证契约映射）
- [x] V-1.3: VC3（Phase 1 验证契约映射）
- [x] V-1.4: VC4（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 示例实物先行+计划初始化+D 类切换登记（展示 W-0..W-4 示例+init+planctl 写范围/验收/OE/spec/user-log） | 主进程（③：git 编排/计划簿记/机械验证） | plans/task-worktree-required-mergeback-20261127/ | attest-plan 锁定 | 12min | 1f/45l/12min | 无 | - [parallel-group:否] | pending |

### Phase 2: 只读定位缺陷锚点
- **Status:** complete
- **Started:** 2026-11-26T17:02:18Z
- **Executor:** Explore
- [x] V-2.1: VC1（Phase 2 验证契约映射）
- [x] V-2.2: VC2（Phase 2 验证契约映射）
- [x] V-2.3: VC3（Phase 2 验证契约映射）
- [x] V-2.4: VC4（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] 只读定位缺陷锚点（grep 纯 markdown 豁免/worktree保留/合并回主分支锚点，给路径行号与现行文本） | Explore | skills/task-planner/references/*｜scripts/*｜AGENTS.md | 命令+原始输出摘要，结论落 research | 15min | 1f/40l/15min | 无 | - [parallel-group:否] | pending |

### Phase 3: worktree 内实施规则与门
- **Status:** complete
- **Started:** 2026-11-26T17:02:37Z
- **Executor:** executor
- [x] V-3.1: VC1（Phase 3 验证契约映射）
- [x] V-3.2: VC2（Phase 3 验证契约映射）
- [x] V-3.3: VC3（Phase 3 验证契约映射）
- [x] V-3.4: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P3] 规则与判定门实施（按改动量重写 worktree 判定条款与机器门，补 selftest mutation） | executor | skills/task-planner/references/critical-rules.md｜worktree-isolation.md｜SKILL.md｜scripts/check-worktree-required.sh | bash -n + selftest 判别性 FAIL/PASS | 40min | 例外登记（跨规则与门连续改造） | 无 | - [parallel-group:是] | pending |
| S4 | [P3] 合并回主分支链实施（把 worktree保留=是 断言改为 merge+remove+branch -d 断言，冲突 STOP；补负例） | executor | skills/task-planner/scripts/selftest-smart-merge.sh｜smart-merge-back.sh｜收尾 SOP | 判别夹具：删合并动作后门 FAIL | 40min | 例外登记（跨脚本与 SOP 连续改造） | 无 | - [parallel-group:是] | pending |

### Phase 4: 验证+合并回 master+清理
- **Status:** complete
- **Started:** 
- **Executor:** 主进程（③：git 编排/计划簿记/机械验证）
- [x] V-4.1: VC1（Phase 4 验证契约映射）
- [x] V-4.2: VC2（Phase 4 验证契约映射）
- [x] V-4.3: VC3（Phase 4 验证契约映射）
- [x] V-4.4: VC4（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S5 | [P4] 主进程验证+合并回 master+清理（重跑门与 selftest、真实 worktree 合并闭环、计划簿记与重锁） | 主进程（③：git 编排/计划簿记/机械验证） | plans/task-worktree-required-mergeback-20261127/｜master | VC1-VC4 pass + git log/worktree list/branch 空 | 30min | 例外登记（收尾合并不可拆） | 无 | - [parallel-group:否] | pending |

## 🧮 根源覆盖表
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| 实现整改 | 两缺陷：纯 MD 按文件类型豁免；收尾只提示保留不合并 | 判据改改动量+合并回收强制门+selftest 判别+真实闭环 | VC1 VC2 |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:29 | git diff --name-only AGENTS.md ｜ wc -l = 0（本轮不改仓库指令文件） | 68be033d5251 |  |  |  |  |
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
| SRC-13 | plans/task-worktree-required-mergeback-20261127/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-worktree-required-mergeback-20261127/knowledge-brief.md | agents-path | pending | b0efe6bbb958 |  |  |  |  |
| SRC-15 | plans/task-worktree-required-mergeback-20261127/notepad-learnings.md | agents-path | pending | 49cea7fcb369 |  |  |  |  |
| SRC-16 | plans/task-worktree-required-mergeback-20261127/plan-state.json | agents-path | pending | 972e7a34712c |  |  |  |  |
| SRC-17 | plans/task-worktree-required-mergeback-20261127/task_plan.md | agents-path | pending | 1460cfa16b29 |  |  |  |  |
| SRC-18 | plans/task-worktree-required-mergeback-20261127/verification.md | agents-path | pending | f33a49911b70 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 1000e69e8653 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | a70450c93142 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:29 | git diff --name-only AGENTS.md ｜ wc -l = 0 | 68be033d5251 |  | git diff --name-only 28533b45 699f4f99 -- AGENTS.md ｜ wc -l = 0 | S2,S3,S4,S5 | PASS |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | git diff --name-only CLAUDE.md ｜ wc -l = 0 | 7b4f8ef5a526 |  | git diff --name-only 28533b45 699f4f99 -- CLAUDE.md ｜ wc -l = 0 | S2,S3,S4,S5 | PASS |

## ⚠️ 执行范围限制
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 实施边界 | 在 tmp/worktrees/task-worktree-required-mergeback-20261127 改 canonical skills/ 规则与脚本, 合并回 master 后清理该 worktree/分支, 在计划目录写报告/检查点 | 在主工作树直接改生产文件, 执行任何 --deploy 或触碰部署位, 把改动扩大到无关技能 |
| 证据锚产物路径 | skills/task-planner/scripts/check-worktree-required.sh, skills/task-planner/scripts/selftest-worktree-required.sh, skills/task-planner/scripts/smart-merge-back.sh, skills/task-planner/scripts/selftest-smart-merge.sh, skills/task-planner/scripts/check-scope.sh, skills/task-planner/scripts/check-complete.sh, skills/task-planner/scripts/selftest-deploy-all-skills.sh, skills/task-planner/references/worktree-isolation.md, skills/task-planner/SKILL.md |  |

## Next Step
无：已合并回 master 并清理 worktree/分支；未部署（本任务未授权部署）

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-worktree-required-mergeback-20261127 |
| branch | wt/task-worktree-required-mergeback-20261127 |
| merge_back | merged(699f4f9963b166b21be62f4684e17b663d940906) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P3 | 规则改了但门/自检仍按文件类型豁免，或合并回动作被 SM-07 旧断言掩盖 | 9 | 4 | 4 | 144 | mutation 判别：删新判定/合并动作后门必须 FAIL；真实 worktree 端到端合并闭环复验 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 工作树判定依据=改动行数/影响面，不按文件扩展名；写作/小说等多行 Markdown 强制 worktree，仅≤2 行 trivial 可豁免 | 用户 2026-11-27 原话：写作任务不是一两行，隔离才安全；纯 markdown 不是豁免理由 |
| 任务完成必须主动 merge --no-ff 回 master 并 remove worktree + branch -d；主仓同范围脏文件时 STOP 报告，禁止静默搁置 | 用户原话：工作树结束却不合并导致搁置非常错误；正确是完成后主动合并 |
| [template-select] 本计划选 general JSON 权威模板 task_plan.template.json，standard/L1 体量 | 规则+门+脚本改造属通用机制任务，非创作类模板；对齐 tier-consistency 与项目级模板登记要求 |
| 合并回收改为强制终验门：隔离任务必须 merge_back=merged(<commit>) + worktree remove + branch -d；smart-merge-back.sh 默认执行清理，仅在显式 --no-cleanup 时保留现场 | 用户原话：工作树结束却不合并导致搁置非常错误；Explore 证据 B1/B2/B4 显示现有门把保留当 PASS 且 check-complete 无强制门 |
| PLAN TAMPERED 恢复方式=补录合法簿记与 Git 基线后 render+attest 重锁，不修改 D-1..D-4 裁决语义 | 实测 .plan-attestation 的 plan_sha256=4b9fd4bb 与 task_plan.md 当前哈希一致；state_sha256=6e7365c1 与 plan-state.json 当前 a1210e08 不一致，说明是上次锁定后通过 planctl 合法追加权威源，而非计划正文被篡改；按 Rule 51.7 登记决策再重锁，禁止改正文伪造一致 |
| 授权在隔离 worktree 内修复 check-scope.sh worktree-required 接线的 Unicode 弯引号：用等价 ASCII 双引号替换，门控语义不变；该删除行属收口复核缺陷修复而非范围删减 | drift-checker 实证原接线不可执行；用户原话要求大改动必须在 worktree 隔离，接线失效直接破坏该安全诉求；修复后主仓 cwd 阻断/worktree cwd 放行均已实测 |
| 终验委派统计簿记修正：Phase 1/4 主进程直做理由按白名单③登记，Phase 3 两名实际执行体统一登记为已注册 executor 并在 scope 区分 A/B | check-delegation 的 Handoff 交叉校验要求执行体中文别名精确命中登记表；executor(A)/executor(B) 是描述性别名而非可校验类型，导致终验门把已完成的两次委派误判为未登记。修正只登记口径，不改变实际执行事实与产物 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| selftest-worktree-required.sh 在 worktree cwd 下 9 PASS=5 FAIL=4（W-1/W-2 等被一律判 SATISFIED worktree） | 1 | 已打回 A：新增 --cwd/TASK_WORKTREE_CHECK_CWD 覆盖，selftest 用隔离普通目录测 REQUIRED/EXEMPT，仅 SATISFIED 用例用 worktree cwd；待重验 | 所有判定类 selftest 必须显式控制 cwd 上下文；主进程从主仓 cwd 与 worktree cwd 双向复跑 |
| findings.md 连续提醒未回填（Rule 19.7） | 2 | 本轮补登 R-4/R-5，后续每 2 次工具调用回写一次 | 关键复核结果立即 planctl add --section research |
| 收尾期发现 Git 基线缺失且 findings/progress 连续提醒未回填 | 1 | 已用 git-baseline.sh snapshot --late --repo <隔离worktree> 补录基线；本次用 planctl add research/actions/test_results/decisions + render + attest 回填并重锁 | 每次关键工具结论立即 planctl add，至少每 2 次工具调用回填一次 |
| drift-checker 发现 check-scope.sh 新增 worktree-required 接线使用 Unicode 弯引号，POSIX shell 视为普通字符，接线门实际不可执行 | 1 | 2026-11-27 在隔离 worktree 改为 ASCII 双引号并加 What/Why 注释；主进程实跑：主仓 cwd 写 SKILL.md → rc=1 输出 [worktree-required]，worktree cwd → rc=0 | 新增 shell 接线必须跑 bash -n + 弯引号 grep + 端到端 gate 行为验证；已纳入收口复核 |
| 首轮全量回归新增 2 个 FAIL：selftest-deploy-all-skills DA-06 rc=2、selftest-rule23-conflict-scan R23-01/R23-03 被 [worktree-required] 误拦 | 1 | worktree 门加项目根内 + git 仓双重边界；部署夹具两次调用显式 --no-cleanup 保留现场；单跑两族均 rc=0，已提交 5647451c | 门控接线须跑全量回归而非只跑本族 selftest；夹具连续调用须声明 --no-cleanup 保持测试意图 |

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
