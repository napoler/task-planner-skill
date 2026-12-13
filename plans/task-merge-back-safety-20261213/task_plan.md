<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-merge-back-safety-20261213

- task_id: `task-merge-back-safety-20261213`
- 时间: created_at=2026-12-13T00:05:11Z / updated_at=2026-12-13T05:26:13Z
template_type: bugfix
template_ref: skills/task-planner/templates/json/bugfix.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-planner/scripts/**,skills/task-planner/references/worktree-isolation.md,skills/task-discipline/references/critical-rules-discipline-part16.md,plans/task-merge-back-safety-20261213/**,plans/INDEX.md,authority/** exclude=tmp/**
> ▶ 现在做（未执行不得结束回合）：完成 P4；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py phase-done --plan-dir /mnt/data/dev/task-planner-skill/plans/task-merge-back-safety-20261213 --id P4


## 🎯 用户需求原文
- **R1（目标）** 我发现当前项目 的工作树产出合并时候不是很谨慎  没有做好有缺陷点分析 也就是没有做是否合并给出合理分析 这是严重的风险 会导致合并会倒退 所以必须进行纠正skill中关于合并工作树的操作
- **R2（目标）** 分级拦截：硬风险拒绝合并；软风险须具体失败模式、验证命令和输出摘要；脚本定硬风险与骨架，模型补语义缺陷与 go/no-go 理由；合并前实跑受影响 selftest 并与基线对比

## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）
> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。

### 计划期（写计划→锁定前）
| 步骤 | 内容 | 状态 | 证据/说明 |
|---|---|---|---|
| S0 | 开工前回顾用户原话 | [x] | 逐字回读用户需求原文与user-session-log全部条目；判断例子/点名对象是判例还是目标；写一句用户目的 |
| B6 | 设计通道实际激活（SP/OS/plan-mode） | [ ] | 必须实际走任一已登记设计通道并记录激活标记 + 非空 artifact：[sp-activate:<brainstorming｜writing-plans>] / [os-activate:<openspec-propose｜openspec-explore｜openspec-new-change｜openspec-ff-change>] / [plan-mode] 或 [plan-mode:<步骤>]（含 approved/ExitPlanMode）/ [plan-activate:plan-mode]；唯一事实源=scripts/lib/design_channels.py；仅探测/N/A 不通过 |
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
| A1 | 分析/调研/提案委派登记或N/A | [ ] | 须有子代理回执路径；无分析类工作写 N/A+理由；脑补的自思考不算 |

## Skill Activations
- (none): 无额外卫星激活

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 我发现当前项目 的工作树产出合并时候不是很谨慎  没有做好有缺陷点分析 也就是没有做是否合并给出合理分析 这是严重的风险 会导致合并会倒退 所以必须进行纠正skill中关于合并工作树的操作 | VC-1 |  |
| R2 | 目标 | 分级拦截：硬风险拒绝合并；软风险须具体失败模式、验证命令和输出摘要；脚本定硬风险与骨架，模型补语义缺陷与 go/no-go 理由；合并前实跑受影响 selftest 并与基线对比 | VC-2 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | smart-merge-back.sh 在实际合并前审查预演合并树，产生结构化缺陷分析与 go/no-go 依据，硬风险默认拒绝且不得由报告自填结论绕过 | selftest-smart-merge-analysis.sh 全绿 |  |
| G2 | 修正合并顺序为分析→合并→stage-advance→deploy→清理，失败保留现场并提供 git revert -m 1 回滚锚 | SM 用例断言 deploy 失败时 worktree/分支仍存在且输出回滚命令 |  |
| G3 | PROTECTED 正则由 scripts/lib/protected-paths.sh 单一提供并校验 SHA-256，解析失败或正则不一致硬失败，禁止静默 SKIPPED | 损坏 plan-state/不一致哈希 selftest 断言 exit 非零且固定 token |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | smart-merge-back.sh 在实际合并前审查预演合并树，产生结构化缺陷分析与 go/no-go 依据，硬风险默认拒绝且不得由报告自填结论绕过 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 修正合并顺序为分析→合并→stage-advance→deploy→清理，失败保留现场并提供 git revert -m 1 回滚锚 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | PROTECTED 正则由 scripts/lib/protected-paths.sh 单一提供并校验 SHA-256，解析失败或正则不一致硬失败，禁止静默 SKIPPED | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete |  | VC-6, VC-8 | PROTECTED 单源与 cc fail-closed | 2026-12-13T01:48:40Z |  |
| P2 | complete |  | VC-7, VC-9 | smart-merge-back M 分析门与顺序修正 | 2026-12-13T01:57:34Z |  |
| P3 | complete |  | VC-1, VC-2, VC-3 | selftest 覆盖与回归 | 2026-12-13T02:12:37Z |  |
| P4 | in_progress |  | VC-4, VC-5 | 终验、合并回 master 与部署对账 | 2026-12-13T03:47:36Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1 |
| R2 | VC-2 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 新合并分析 selftest 覆盖 HR1-HR4、HR-harness、exit 9-14（含 12 外来报告路径冲突）、报告原子覆盖、过期分析、fail-closed、ALREADY_MERGED 不跑 M 且保留原 token，并全部通过 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "/mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213" && bash skills/task-planner/scripts/selftest-smart-merge-analysis.sh |  |
| VC-2 | 既有合并回归套件在文件级 ENFORCE=off 隔离下原断言不变且通过；新增与改动脚本语法检查通过 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash skills/task-planner/scripts/selftest-smart-merge.sh && bash skills/task-planner/scripts/selftest-deploy-all-skills.sh && bash skills/task-planner/scripts/selftest-stage-advance.sh && bash -n skills/task-planner/scripts/smart-merge-back.sh && bash -n skills/task-planner/scripts/lib/cc-main-gates.sh && bash -n skills/task-planner/scripts/lib/protected-paths.sh |  |
| VC-3 | selftest 注册表与受影响选集一致：新增 selftest 已登记，registry 自守护通过，smart-merge-back 选集包含 registry 五套件、卫星两套件与新增套件 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash skills/task-planner/scripts/selftest-registry.sh && grep -q selftest-smart-merge-analysis skills/task-planner/scripts/selftest-registry.tsv && grep -qE "^smart-merge-back.(.* )?selftest-smart-merge([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-smart-merge-analysis([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-review-library([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-pointer-lifecycle([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-deploy-all-skills([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-stage-advance([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-worktree-required([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh && grep -qE "^smart-merge-back.(.* )?selftest-worktree-gate([^a-z-].*)?$" skills/task-planner/scripts/run-selftests.sh |  |
| VC-4 | 时序一（合并前）：worktree 内跑受影响集，FAIL 清单须包含于先行落盘的 master 基线 FAIL 清单（零新增失败，runner rc 非零不等于 FAIL）；须在 S6 合并前实跑留证，事后补跑无效；时序二（合并部署后）：主仓对 --deploy 默认全部槽位（现 5 位）加 ~/.agents 位 cmp 三个改动脚本一致，再跑 verify rc=0 后置 pass [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | set -euo pipefail; REPO="$(git rev-parse --show-toplevel)"; cd "$REPO"; PLAN="plans/task-merge-back-safety-20261213"; REPORT="$PLAN/merge-analysis.json"; test -s "$REPORT"; jq -e '.base_head=="ff089a65efc886e17775440b4b7951f149087ac3" and .branch_tip=="815ddfcf3faab26a8a38d64677d7e96502e9cee3" and .tree_oid=="4abcba96ec7e9040c355ac429ab0c8f3f1822396" and .tests.new_fails==[] and .tests.increased_fails==[] and .env_mode=="warn" and ([.hard_risks[].id] ｜ index("HR-harness") != null and index("HR3") != null)' "$REPORT" >/dev/null; [ "$(git rev-parse 'HEAD^{tree}')" = "4abcba96ec7e9040c355ac429ab0c8f3f1822396" ]; for slot in "$HOME/.zcode/skills/task-planner" "$HOME/.claude/skills/task-planner" "$HOME/.config/opencode/skills/task-planner" "$HOME/.cursor/skills/task-planner" "$HOME/.continue/skills/task-planner" "$HOME/.agents/skills/task-planner"; do test -d "$slot"; for rel in scripts/smart-merge-back.sh scripts/lib/cc-main-gates.sh scripts/lib/protected-paths.sh; do cmp -s "$REPO/skills/task-planner/$rel" "$slot/$rel" ｜｜ { echo "CMP_FAIL $slot $rel" >&2; exit 1; }; done; done; echo 'VC4 post-merge evidence OK: report anchors + merge tree + six-slot cmp'; TASK_PLANNER_ROOT="$REPO/skills/task-planner" bash "$REPO/skills/task-planner/lib/verify.sh" |  |
| VC-5 | PROTECTED 专属用例：protected-paths.sh 导出值与 SHA-256 与 cc-main-gates 消费值一致；损坏 plan-state 与哈希不一致均硬失败并输出固定 token；须在 S6 合并前（worktree 仍在）置 pass [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "/mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213" && bash skills/task-planner/scripts/selftest-smart-merge-analysis.sh |  |
| VC-6 | P1 阶段内静态验收：protected-paths.sh 与 cc-main-gates.sh 语法通过，PROTECTED 正则与 SHA256 导出存在，cc 含 PLAN_STATE_UNPARSEABLE 硬失败分支 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "/mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213" && bash -n skills/task-planner/scripts/lib/protected-paths.sh && bash -n skills/task-planner/scripts/lib/cc-main-gates.sh && grep -q TASK_PLANNER_PROTECTED_REGEX_SHA256 skills/task-planner/scripts/lib/protected-paths.sh && grep -q PLAN_STATE_UNPARSEABLE skills/task-planner/scripts/lib/cc-main-gates.sh |  |
| VC-7 | P2 阶段内静态验收：smart-merge-back.sh 语法通过且含 exit 9-14 与 M 分析入口，清理段晚于 deploy 段 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash -n skills/task-planner/scripts/smart-merge-back.sh && grep -q merge-analysis skills/task-planner/scripts/smart-merge-back.sh && grep -q MERGE_ANALYSIS skills/task-planner/scripts/smart-merge-back.sh && { d=0; c=0; n=0; while IFS= read -r l; do n=$((n+1)); case "$l" in *"---------- --deploy"*) d=$n;; *"worktree remove"*) c=$n;; esac; done < skills/task-planner/scripts/smart-merge-back.sh; } && test "$d" -gt 0 && test "$c" -gt "$d" |  |
| VC-8 | P1 阶段内可实跑：worktree 两卫星套件通过；protected-paths 导出值 sha256 自校验一致 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && bash skills/task-discipline/scripts/selftest-worktree-gate.sh && bash skills/task-discipline/scripts/selftest-worktree-required.sh && bash skills/task-planner/scripts/lib/protected-paths.sh --selfcheck |  |
| VC-9 | P2 阶段内可实跑：ENFORCE=off 下既有 smart-merge 套件原断言通过 [SPEC-1][SPEC-2][SPEC-3][SPEC-4] | cd "$(git rev-parse --show-toplevel)" && TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off bash skills/task-planner/scripts/selftest-smart-merge.sh |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| EX-1 | merge-analysis.json | JSON | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 EX-1 · merge-analysis.json
- **格式**：JSON
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

{"task_id":"task-example-20261213","base":"master","base_head":"abc1234","branch_tip":"def5678","tree_oid":"987fedc","analysis_generated_at":"2026-12-13T00:00:00Z","tests":{"mode":"AFFECTED","new_fails":[],"increased_fails":[]},"hard_risks":[],"soft_risks":[{"id":"SR-protected","evidence":"skills/task-planner/scripts/smart-merge-back.sh:371","rationale":"保护区修改；失败模式=既有合并回归；验证命令 bash skills/task-planner/scripts/selftest-smart-merge.sh 输出 Total: 24 FAIL=0"}],"semantic":{"defects":[],"verdict":"pending"},"rollback":{"base_head":"abc1234","revert_cmd":"git revert -m 1 <merge-sha>"}}

**可复用模板（占位符版）**：

{"task_id":"<task-id>","base":"<base>","base_head":"<sha>","branch_tip":"<sha>","tree_oid":"<sha>","analysis_generated_at":"<iso8601>","tests":{"mode":"<FULL|AFFECTED|FAST_FALLBACK|SKIP_NO_RUNNER>","new_fails":[],"increased_fails":[]},"hard_risks":[],"soft_risks":[],"semantic":{"defects":[],"verdict":"pending"},"rollback":{"base_head":"<sha>","revert_cmd":"git revert -m 1 <merge-sha>"}}

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: PROTECTED 单源与 cc fail-closed
- **Status:** complete
- **Started:** 2026-12-13T01:48:40Z
- **Executor:** code-assistant(haiku-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-1.1: VC-6（Phase 1 验证契约映射）
- [x] V-1.2: VC-8（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 新建 protected-paths.sh 并导出正则与 SHA256（导出 TASK_PLANNER_PROTECTED_REGEX 与 TASK_PLANNER_PROTECTED_REGEX_SHA256；--selfcheck 对正则现算 sha256 并与独立写死期望哈希比对（禁两常量互比），不一致非零退出） | code-assistant(haiku-1) | skills/task-planner/scripts/lib/protected-paths.sh | bash -n skills/task-planner/scripts/lib/protected-paths.sh | 15min | 1f/60l/15min | verification-gate | - [parallel-group:serial] | pending |
| S2 | [P1] cc-main-gates 改为消费 lib 并删除静默 fail-open（heredoc 补 import os；JSON 损坏写 PLAN_STATE_UNPARSEABLE 并 exit 3；shell 捕获 rc 后 exit 1；合法无 scope 仍 SKIPPED） | code-assistant(haiku-1) | skills/task-planner/scripts/lib/cc-main-gates.sh | grep -n PLAN_STATE_UNPARSEABLE skills/task-planner/scripts/lib/cc-main-gates.sh | 15min | 1f/80l/15min | 无 | - [parallel-group:serial] | pending |

### Phase 2: smart-merge-back M 分析门与顺序修正
- **Status:** complete
- **Started:** 2026-12-13T01:57:34Z
- **Executor:** general-coder(sonnet-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-2.1: VC-7（Phase 2 验证契约映射）
- [x] V-2.2: VC-9（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] smart-merge-back 插入 M 阶段与顺序修正（V4 后 V6 前执行预演树分析；顺序改为分析→merge→stage-advance→deploy→cleanup；新增 exit 9/10/11/12/13/14；实现 TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off 路径（VC-9 依赖）；保持清理段头注释与 [CLEANUP-DONE] 字面量不变（SM-21 mutation 锚）） | general-coder(sonnet-1) | skills/task-planner/scripts/smart-merge-back.sh | bash -n skills/task-planner/scripts/smart-merge-back.sh | 15min | 1f/100l/15min | task-dispatch | - [parallel-group:serial] | pending |

### Phase 3: selftest 覆盖与回归
- **Status:** complete
- **Started:** 2026-12-13T02:12:37Z
- **Executor:** Test Engineer(sonnet-1)、code-assistant(haiku-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-3.1: VC-1（Phase 3 验证契约映射）
- [x] V-3.2: VC-2（Phase 3 验证契约映射）
- [x] V-3.3: VC-3（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] 新增合并分析 selftest 与登记（覆盖 HR1-HR4/HR-harness（含自指口径：两次测量共用同一 runner/guard 时不触发）、exit 9-14、原子覆盖、过期、fail-closed、ALREADY_MERGED 不跑 M；处置基线 registry 孤儿行（删 selftest-registry.tsv 中已迁出脚本行，使 selftest-registry.sh rc=0 且 T03 PASS）；AFFECTED_MAP 对齐 5+2+1 并登记 registry） | Test Engineer(sonnet-1) | skills/task-planner/scripts/selftest-smart-merge-analysis.sh;skills/task-planner/scripts/selftest-registry.tsv;skills/task-planner/scripts/run-selftests.sh | bash skills/task-planner/scripts/selftest-smart-merge-analysis.sh && bash skills/task-planner/scripts/selftest-registry.sh | 15min | 2f/100l/15min | 无 | - [parallel-group:serial] | pending |
| S5 | [P3] 旧三夹具文件级 ENFORCE=off 并登记（各文件顶部新增 export TASK_PLANNER_MERGE_ANALYSIS_ENFORCE=off，原断言不变） | code-assistant(haiku-1) | skills/task-planner/scripts/selftest-smart-merge.sh;skills/task-planner/scripts/selftest-deploy-all-skills.sh;skills/task-planner/scripts/selftest-stage-advance.sh | bash skills/task-planner/scripts/selftest-smart-merge.sh | 15min | 2f/20l/15min | 无 | - [parallel-group:serial] | pending |

### Phase 4: 终验、合并回 master 与部署对账
- **Status:** in_progress
- **Started:** 2026-12-13T03:47:36Z
- **Executor:** executor(sonnet-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
- [x] V-4.1: VC-4（Phase 4 验证契约映射）
- [x] V-4.2: VC-5（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P4] 基线对账、合并回 master、部署与 sync-cleanup（VC-5 已 pass 且 VC-4 时序一（worktree 内受影响集零新增失败）实跑留证后方可合并，VC-4 待时序二证据齐备后置 pass；合并前把 worktree 根 gate-waivers.jsonl 迁入计划目录留痕并确认 status --porcelain 为空（迁移后在合并前最后复核一次），scope 外产物逐项迁移或还原登记，禁 git clean；仅提交 scope include 内改动并确认 tip≠base；先落基线 FAIL 清单再 diff，基线既有红以 selftest-registry.sh T03 FAIL 与 selftest-waiver-log 实际输出为准（零新增口径，不预设编号）；主仓 INDEX.md 脏面处置后用 smart-merge-back 合并并 --deploy 默认全部槽位（现 5 位）加 ~/.agents 位，对六个部署位 cmp 三个改动脚本一致并跑 verify rc=0；登记 [sync-cleanup] 证据行；报告落主仓 plans/task-merge-back-safety-20261213/merge-analysis.json；HR-harness 命中即 STOP 上报，禁用 ENFORCE=off 绕过） | executor(sonnet-1) | skills/task-planner/scripts/smart-merge-back.sh | bash skills/task-planner/scripts/run-selftests.sh --fresh --only smart-merge | 15min | 1f/40l/15min | verification-gate | - [parallel-group:serial] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | a0678f3a59c7 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 97c282c9cf4b |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | 7d10939ce8a3 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | c62c3a3b140c |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | f8058650689c |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 425547aaf1ab |  |  |  |  |
| SRC-13 | plans/task-merge-back-safety-20261213/findings.md | agents-path | pending | 6212a0b68029 |  |  |  |  |
| SRC-14 | plans/task-merge-back-safety-20261213/knowledge-brief.md | agents-path | pending | 7eb64e52fe68 |  |  |  |  |
| SRC-15 | plans/task-merge-back-safety-20261213/notepad-learnings.md | agents-path | pending | 4f49d355aa34 |  |  |  |  |
| SRC-16 | plans/task-merge-back-safety-20261213/plan-state.json | agents-path | pending | 2a92227d5708 |  |  |  |  |
| SRC-17 | plans/task-merge-back-safety-20261213/task_plan.md | agents-path | pending | 936c540d4ba3 |  |  |  |  |
| SRC-18 | plans/task-merge-back-safety-20261213/verification.md | agents-path | pending | 0e7b20a14de0 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 77f19685e1b9 |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | ca1a0e3ef844 |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 52c92eca738a |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 84ffa817856e |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | faf3fb18b947 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 1d0fc2a167f5 |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | bd9473ac911a |  |  |  |  |
| SPEC-1 | 改 skills/ 源码 → 语法检查 → 重新安装 → verify.sh 对账；部署位是派生物，编辑目标永远是仓库内 skills/ | AGENTS.md:1 | cmp 部署位脚本 == 源码脚本 且 verify rc=0 | a0678f3a59c7 |  |  | S0,S6 |  |
| SPEC-2 | 实现类改动在 tmp/worktrees/<task-id> 隔离，合并合约须满足 Phase/VC/干净/无重叠/复验/清理 | skills/task-planner/references/worktree-isolation.md:105 | git worktree list 中 wt/task-merge-back-safety-20261213 存在数 =1 且 merge 后 HEAD tree == tree_oid，否则 exit 9-14 | 8194f6f9d86d |  |  | S0,S1,S2,S3,S4,S5,S6 |  |
| SPEC-3 | 标准档要求至少 5 条 VC 且每 Phase 至少 2 条 V-N，V-N 未全 PASS 不进下一 Phase | skills/verification-gate/references/critical-rules-verification.md:27 | VC 数 ≥5 且每 Phase V-N 数 ≥2 且全部 PASS | 57fc5e3398f5 |  |  | S0,S1,S2,S3,S4,S5,S6 |  |
| SPEC-4 | 禁止点状补丁；第一交付物为通用机制（条款+机器门+selftest+部署位实测），案例只作判例 | AGENTS.md:1 | grep HR1/HR2/HR3/HR4 在 smart-merge-back.sh 均有判定式且 selftest 覆盖 ≥1 正例+1 负例 | a0678f3a59c7 |  |  | S0,S3,S4 |  |
| NA-1 | CLAUDE.md 为 must 候选但本任务不修改其机制条款；处置为引用核对，理由非空：仅 AGENTS/worktree-isolation 为实施锚，CLAUDE 内容类维度不适用 | CLAUDE.md:1 | grep CLAUDE 引用 ≥0 且无机制改动 | 97c282c9cf4b |  |  | S0,S1,S2,S3,S4,S5,S6 |  |
| NA-2 | SRC-1 must 候选处置：AGENTS.md 已由 SPEC-1 以 src=SRC-1 关联，理由为部署闭环由 P4 cmp 与 verify 判定 | AGENTS.md:1 | cmp rc=0 且 verify rc=0 | a0678f3a59c7 |  |  | S0,S6 |  |
| NA-3 | SRC-2 must 候选处置：CLAUDE.md 已由 NA-1 以 src=SRC-2 关联，理由为背景引用不修改 | CLAUDE.md:1 | grep CLAUDE 引用 ≥0 | 97c282c9cf4b |  |  | S0,S1,S2,S3,S4,S5,S6 |  |

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/scripts/**, skills/task-planner/references/worktree-isolation.md, skills/task-discipline/references/critical-rules-discipline-part16.md, plans/task-merge-back-safety-20261213/**, plans/INDEX.md, authority/** | tmp/** | plan+user | 2026-12-13T00:24:34Z |

## 📚 必要知识储备（任务知识库对齐）
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| workflow | worktree-isolation 合并合约 | skills/task-planner/references/worktree-isolation.md:105 | must | true |
| workflow | smart-merge-back 既有 V1-V6 与清理顺序 | skills/task-planner/scripts/smart-merge-back.sh:185 | must | true |

## Current Phase
Phase 4

## Next Step
▶ 现在做（未执行不得结束回合）：完成 P4；命令：python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py phase-done --plan-dir /mnt/data/dev/task-planner-skill/plans/task-merge-back-safety-20261213 --id P4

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
| isolation/worktree_path | /mnt/data/dev/task-planner-skill/tmp/worktrees/task-merge-back-safety-20261213 |
| branch | wt/task-merge-back-safety-20261213 |
| merge_back | merged(815ddfc) |

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
| P2 | 预演树与实际合入树不一致；原因=分析窗口内 refs 前进；后果=未经审查内容进入基线 | 9 | 3 | 8 | 216 | exit 13 要求重跑分析；exit 14 输出 git revert -m 1 回滚锚 |
| P2 | 报告被修改或过期仍被采信；原因=执行体自填结论且分支继续提交；后果=伪造 go 或旧分析合并新内容 | 8 | 4 | 8 | 256 | 合并趟重算全部硬风险并比对三锚，不一致 exit 13 |

## Decisions Made
| Decision | Rationale |
|---|---|
| 方案 A：M 阶段内聚 smart-merge-back.sh，审查预演合并树，默认 enforce，硬风险 exit 9，软风险缺理由 exit 10 | 十一轮审查收敛并获用户批准；复用既有判定链；证据 plans/task-merge-back-safety-20261213/user-session-log.md:50 与 authority/auth-decision.jsonl:3 |
| P4 合并前先处置主仓 plans/INDEX.md 未提交改写：确认其归属后提交或暂存，不与本任务合并提交混合；INDEX 更新在本任务合并后于主树单独处理并登记 | 主仓 plans/INDEX.md 脏面以 S6 合并前 git status 复核为准并处置；证据锚为 S6 actions 与 plans/task-merge-back-safety-20261213/findings.md FND-1 |
| 80.12 authority 检索：已登记批准实施条目并 check 通过 | authorityctl check PASS 7 entries，条目 AUTH-20261213-001；证据 authority/auth-decision.jsonl:3 与 plans/task-merge-back-safety-20261213/user-session-log.md:50 |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
| 官方 Issue/changelog | 上游已知 issue 与版本差异 | URL + issue 号 | 必读 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- [ ] 规范/标准 · 已确认
- [ ] 官方文档 · 已确认
- [ ] 项目内部文档/知识库 · 已确认
- [ ] 文献/论文 · 已确认
- [ ] 图书/教程 · 已确认
- [ ] 官方 Issue/changelog · 已确认

## Current Phase
Phase 1

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
逐 Phase 登记工具面与理由;Executor 字段仍是委派门控机器事实源;mini 豁免
| Phase | 命中工具面 | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## 🔀 隔离决策
| 字段 | 值 |
|---|---|
| `conflict_scan` | `safe` / `risk` |
| `isolation` | `worktree`(默认) |
| `worktree_path` | `<project-root>/tmp/worktrees/<task-id>`(Rule 100:临时产物统一当前项目 tmp/,tmp/ 入 .gitignore) |
| `branch` | `wt/<task-id>` |
| `merge_back` | `pending` → `merged(<commit>)` |

## 🔁 原生 Todo 同步
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|---|---|---|---|
| Phase 1 | ☐ |  | 复现 |
| Phase 2 | ☐ |  | 根因 |
| Phase 3 | ☐ |  | 方案 |
| Phase 4 | ☐ |  | 修复 |
| Phase 5 | ☐ |  | 验证 |
- [ ] Phase 1 · Todo 已建
- [ ] Phase 2 · Todo 已建
- [ ] Phase 3 · Todo 已建
- [ ] Phase 4 · Todo 已建
- [ ] Phase 5 · Todo 已建

## Key Questions
1. bug 是稳定复现还是偶发?
2. 影响范围多大(单用户/全量/特定条件)?
3. 是否有相关最近改动引入(`git log` + `git blame`)?
4. 根因是数据问题/逻辑问题/环境问题?

## Decisions Made
| Decision | Rationale |
|---|---|
| 根因: ... | 证据: ... |
| 修复方案: ... | 备选: ... |

## Errors Encountered
| Error | Attempt | Resolution |
|---|---|---|
|  | 1 |  |

## Notes
- **铁律**:根因未明禁止进入修复(VC-2 门控)
- 修复必须新增回归测试(VC-5 强制)
- 修代码必须派 `code-assistant`,主进程不直接 Edit
- 每 2-3 个 Phase 完成 → 派发 `drift-checker` 偏移检查（Rule 61 载体）
- 📦/🛡 进度产出基线与防倒退终检：按主模板 Rule 111 区块执行（本 variant 不重复区块本体）

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
|  |  |  |  |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理执行 Phase 数 / 总 Phase 数 | / |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
每次 Agent() 派发前填一行;子代理返回后 Read 产出+findings 回填双条件才勾 verify_done(Rule 22.5)
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  |

## Phases 派发表骨架（S-unit 10 列固定列序——check-plan-dispatch.sh $4/$5/$7/$8 定位，禁增列/禁单元格管道转义；类别=目标列内（An）前缀）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | （A6） | 继承 |  |  | 10min | 1f/10l/10min | 无 | - | pending |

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
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `python3 <skill>/scripts/planctl.py add --section output_examples` 写入），由 `python3 <skill>/scripts/planctl.py render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| bugfix-report.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-1, VC-2, VC-3, VC-5 |
**完整示例（可直接查看、可比对）**：
```json
{
  "symptom": "空输入触发 TypeError",
  "repro_command": "bun run tmp/repro.ts",
  "root_cause": "parseConfig 未处理 null，直接访问 .mode 属性",
  "evidence": "tmp/repro-output.txt:12 TypeError: Cannot read properties of null",
  "fix": "在 src/parser.ts 入口增加 null 守卫并返回默认配置",
  "regression_test": "tests/parser.test.ts::parseConfig(null) 返回默认配置",
  "vc_refs": ["VC-1", "VC-2", "VC-3", "VC-5"]
}
```
**可复用模板（占位符版，供执行期复制）**：
```json
{
  "symptom": "<PLACEHOLDER>",
  "repro_command": "<PLACEHOLDER>",
  "root_cause": "<PLACEHOLDER>",
  "evidence": "<PLACEHOLDER>",
  "fix": "<PLACEHOLDER>",
  "regression_test": "<PLACEHOLDER>",
  "vc_refs": ["<PLACEHOLDER>"]
}
```
填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。

## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）
> **规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
> **执行体**：Skill("research-channels")；第 0 步 `bash {{TASK_PLANNER_ROOT}}/scripts/project-inventory.sh --check`；一键四层 `bash {{TASK_PLANNER_ROOT}}/scripts/research-sweep.sh --layers local,history,corpus`（留 META 证据）
> **产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）
| 调研点 | 通道层(0索引/1声明源/2历史/3corpus) | 本地锚(path:line/corpus:/history:) | 结论 |
|---|---|---|---|
| <na+理由 或 按通道层填写> |  |  |  |
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）

## 🌐 网络调研（先查网上现成方案 — 避免造轮子；不可用时参考等价）
> **规格**：Rule 75.3（现成方案优先）· 75.4（GitHub 优先）· 75.10（降级链）· Rule 130（调研先行与来源等价）
> **执行体**：Skill("plan-research-router")（Web/GitHub 路由）（降级链以 SOP 为准，禁双源复制）
> **轮子检查**：候选落 research[]：note 含 [wheel-check] + decision=reuse|adapt|build + source 可解析锚（F7 门校验 enforce）
> **不可用兜底**：`probe-channel.sh --channel network` 留 UNREACHABLE → 允许参考等价（内仓判例锚 / [unverified-reference] 标注），禁凭无锚记忆断言
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）
| 调研点(现成方案候选) | 外部锚(URL/库名/issue) 或 参考声明 | 决策(reuse/adapt/build) | 理由 |
|---|---|---|---|
| <na+理由 或 填写> |  |  |  |
> 档位适配：区块必须存在；行可填 na+理由（l0-lite/mini-lite 极简档）
