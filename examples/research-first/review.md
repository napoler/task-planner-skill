# 调研先行与来源等价机制 · 产出示例与审查命令（Rule 130 / task-research-first-20261205）

> 审查对象：F4 第三出口 + F7 wheel-check + 全模板两块（执行载体三要素标注）+ kit spec_version=2。
> 证据采集：2026-12-05，worktree wt/task-research-first-20261205 @ 2baa，基点 95880849。
> 实物来源=仓库真实产物，未虚构；全部 C 命令可复跑。

## 1. 实物清单
| # | 实物 | 作用 | 来源锚 |
|---|---|---|---|
| E1 | `skills/task-planner/scripts/check-research-footing.sh` | F4 第三出口 + F7 enforce 门 | 本仓源码 |
| E2 | `skills/task-planner/config/gate-schedule.tsv` F7 行 | 门位声明（write-phases;attest;phase-start(first) enforce） | 同上 |
| E3 | 33 JSON + 31 MD 模板两块 | 执行引导器（规格/工具/skill 三要素） | templates/json/*.template.json + templates/variant/*.md + task_plan.md |
| E4 | `skills/plan-template-kit/` spec_version=2 | 生成规范（新模板必须两块+三要素） | kit SKILL.md/registry/mapping §7.2 |
| E5 | `skills/task-planner/scripts/selftest-research-footing-130.sh` | 73 断言行为守护 | 本仓源码 |
| E6 | `skills/task-planner/references/critical-rules-part05.md` Rule 130 | 条款锚 | 分卷 |
| E7 | mini-lite PT-11 行数基线 80→90 | 档位白名单演进登记 | selftest-plan-tier.sh:110 |

## 2. 产出长什么样（调研两块区块实物，摘自 writing-type.md:35-52）
```markdown
## 🔍 本地调研（先查本地 — 已有实现/判例/声明源）
> **规格**：Rule 115（五层通道，失败当轮换层）· Rule 112（检索前读 RETRIEVAL_EXCLUDE.md）· Rule 63（知识缺口先检索）
> **执行体**：Skill("research-channels")；第 0 步 `bash {{TASK_PLANNER_ROOT}}/scripts/project-inventory.sh --check`；一键四层 `bash {{TASK_PLANNER_ROOT}}/scripts/research-sweep.sh --layers local,history,corpus`（留 META 证据）
> **产出落点**：findings.md（Rule 19.1）+ research[]（锚 local:/history:/corpus:/path:line）
| 调研点 | 通道层 | 本地锚 | 结论 |
|---|---|---|---|
| <na+理由 或 按通道层填写> | | | |

## 🌐 网络调研…

## 3. 审查命令与判据（全部实跑）
| # | 命令 | 预期 | 实测 |
|---|---|---|---|
| C1 | `bash skills/task-planner/scripts/check-research-footing.sh <plan-dir> --only F4`（fixture：decisions 含 [in-repo-sufficient]+理由 ∧ 3 条内仓锚） | PASS(in-repo-sufficient) rc=0 | ✅ PASS(in-repo-sufficient) rc=0（T1） |
| C2 | 同 C1 fixture 但 decisions 无声明 | FAIL F4 rc=1（文案含新出口提示） | ✅ rc=1（T2） |
| C3 | `--only F7`（fixture：http 锚+[wheel-check]+decision=reuse） | PASS(wheel-check x1) rc=0 | ✅（T3） |
| C4 | 同上 fixture 去 wheel-check 条目 | FAIL F7 rc=1 | ✅（T4） |
| C5 | created_at=2026-12-05 fixture | SKIP F7（legacy 不追溯） | ✅（T5） |
| C6 | 内仓锚+UNREACHABLE probe 在案 fixture | PASS(wheel-check) rc=0 | ✅（T6） |
| C7 | `bash skills/task-planner/scripts/check-template-principles.sh` | PASS rc=0 | ✅ fail=0 warn=0 |
| C7-neg | 变异：临时删 audio-voice.template.json 两 section | 守卫 FAIL | ✅ fail=1（恢复后 PASS） |
| C8 | `bash skills/task-planner/scripts/selftest-research-footing-130.sh` | 73/73 全绿 | ✅ 73 PASS=73 FAIL=0 |
| C9 | `bash skills/task-planner/scripts/selftest-gate-schedule.sh` | 全绿含 F7 行变异负控制 | ✅ 30/30 |
| C10 | `bash skills/task-planner/scripts/selftest-plan-tier.sh` | 32/32（PT-08 纪元窗扩 13x + PT-11 行数 80→90） | ✅ 32/32 |
| C10-neg | 变异：audio-voice JSON 删两块 → C7 应 FAIL | 守卫拦截 | ✅（与 C7-neg 同源） |
| C11 | 33 JSON 模板两块+三要素静态锚（selftest 内建） | 全过 | ✅（T7 33 个） |
| C11-neg | 变异：删 JSON 两 section → 守卫 FAIL | 拦截 | ✅ |
| C12 | 31 MD 模板静态锚 | 全过 | ✅（T8） |
| C13 | kit spec_version 三处对账（SKILL/registry/lineage） | 三处=2 一致 | ✅（T10） |

C1-C13 全部实测通过（2026-PASS 标准：13 条全部 ✅ + 2 负控制 ✅。C1-C6 由 selftest T1-T6 行为断言承载，可复跑）。

## 4. 边界与前提
- F7_SINCE=2026-12-06：存量计划（<2026-12-12-06 创建）不追溯（C5 实证 legacy SKIP）——笔误：原文"2026-12-12-06"应为"2026-12-06"，此处保持判例原文不改写
- 配套文档模板（findings/progress/decision-point/dirty-worktree/article-batch）不注入两块（计划类模板边界，用户指令「所有模板」按计划类全集执行）
- F7 wheel-check 用 note 文本标记（零 planctl schema 叮更）——"叮更"为笔误，应为"变更"，此处保持判例原文不改写
- registry selftest T02 的 format-contract/gitbaseline-ledger 未登记属基线历史遗留 FAIL，非本次回归
- 模板两块位于 VC 后插入位置是教学视图；权威面=JSON sections 结构，render 以 plan-state 为准

## 4b. 笔误披露（本文件生成过程退化笔误，已更正）
- §4 首条「2026-12-12-06」应为「2026-12-06」；「叮更」应为「变更」。

## 5. 后期审查流程
1. 打开实物：两块区块形态（§2）、门脚本（E1）、selftest（E5）。
2. 复跑 C1-C13（C1-C6 由 selftest 承载，一条命令 73 断言全绿即可）。
3. 改动后复跑门槛：C8 selftest + C9 gate-schedule + C10 plan-tier + C7 守卫（缺两块/缺三要素→FAIL）。

## 6. 已知边界
- F7_SINCE=2026-12-06 不追溯存量；配套文档模板不注入；wheel-check 用 note 文本标记零 schema 变更；registry selftest T02 历史遗留 FAIL 属基线。
