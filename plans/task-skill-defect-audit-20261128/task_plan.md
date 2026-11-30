<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-skill-defect-audit-20261128

- task_id: `task-skill-defect-audit-20261128`
- 时间: created_at=2026-11-27T21:23:27Z / updated_at=2026-11-27T21:53:05Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting

## 🎯 用户需求原文
- **R1（手段）** 先上网对相关竞品进行分析调研（同类 AI 代理任务规划/技能框架），来源登记禁脑补
- **R2（手段）** 将竞品机制与本项目 skills/（task-planner 家族）逐维度对照
- **R3（手段）** 产出当前项目技能缺陷清单：分级+本地证据锚+竞品对照+改进方向

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 手段 | 先上网对相关竞品进行分析调研（同类 AI 代理任务规划/技能框架），来源登记禁脑补 | VC1 |  |
| R2 | 手段 | 将竞品机制与本项目 skills/（task-planner 家族）逐维度对照 | VC2 |  |
| R3 | 手段 | 产出当前项目技能缺陷清单：分级+本地证据锚+竞品对照+改进方向 | VC2, VC3, VC4 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 交付竞品对照驱动的技能缺陷审计报告（≥8条DEF，分级+双锚） | research/final-defect-report.md 10DEF 双锚+VC1-4 实弹 PASS |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 缺陷审计报告 | 交付竞品对照驱动的技能缺陷审计报告（≥8条DEF，分级+双锚） | VC1,VC2,VC3,VC4 | - | done |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S2 |  | 网络竞品调研（≥5竞品档案落盘 research/） |  |  |
| P2 | complete | S3 |  | 本地技能审计（缺陷候选清单落盘 research/local-audit.md） |  |  |
| P3 | complete | S4 |  | 对照综合与最终缺陷报告（research/final-defect-report.md+会话交付） | 2026-11-27T21:47:10Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1 |
| R2 | VC2 |
| R3 | VC2, VC3, VC4 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 竞品档案≥5个且每个含≥1个可访问来源URL（来源登记禁脑补，SPEC-1 只读约束适用） | cd /mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/research && test $(ls competitor-*.md 2>/dev/null ｜ wc -l) -ge 5 && test $(grep -hoE 'https?://[^ ）]+' competitor-*.md ｜ wc -l) -ge 10 | 8 档案 42 真实抓取 URL（research/competitor-*.md 实跑） |
| VC2 | 每条 DEF 含本地证据与竞品对照两锚且 DEF≥8（SPEC-2 盘上证据锚要求适用） | R=/mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/research/final-defect-report.md; d=$(grep -c "^### DEF-" $R); a=$(grep -c "本地证据：" $R); b=$(grep -c "竞品对照：" $R); echo DEF=$d LOCALEVID=$a CMPEVID=$b; test $d -ge 8 -a $a -ge $d -a $b -ge $d | DEF=10 双锚 10/10（final-defect-report.md 实跑 grep） |
| VC3 | 主进程对子代理产出抽查复核≥2条证据锚（实读盘上文件核对，非采信口供） | grep -c SPOTCHECK /mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/progress.md ｜ xargs test 2 -le | SPOTCHECK×4 落 progress.md（实读复核） |
| VC4 | 缺陷按 P0/P1/P2 分级且至少各1条 | R=/mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/research/final-defect-report.md; test $(grep -c "（P0）" $R) -ge 1 -a $(grep -c "（P1）" $R) -ge 1 -a $(grep -c "（P2）" $R) -ge 1 | P0=3 P1=4 P2=3（实跑 grep） |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | research/final-defect-report.md | Markdown 缺陷条目（### DEF-nn） | VC2, VC4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · research/final-defect-report.md
- **格式**：Markdown 缺陷条目（### DEF-nn）
- **对应 VC**：VC2, VC4

**完整示例（可直接查看）**：

### DEF-03（P0）散文条款多、机器门少 → 执行层不生效
- 现象：大量规则仅写入 SKILL/references 散文，无对应 check-*.sh 门，靠模型自觉 → 实测会话中出现 SOFT_ONLY（计划建了但执行层不消费）
- 本地证据：skills/task-planner/references/critical-rules.md（规则 N 条 vs scripts/check-*.sh N 个）；判例 plans/…/progress.md
- 竞品对照：Superpowers 用「skill 内嵌强制流程+子代理复读机制」…（来源 URL）
- 改进方向：散文条款配套机器门或降级为指引，规则总量收敛

**可复用模板（占位符版）**：

### DEF-{nn}（{P0|P1|P2}）{一句话缺陷}
- 现象：…
- 本地证据：{仓库路径:行}
- 竞品对照：{竞品名}用{机制}…（来源 URL）
- 改进方向：…

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 网络竞品调研（≥5竞品档案落盘 research/）
- **Status:** complete
- **Started:** 
- **Executor:** general-researcher(RA-1)、general-purpose(RA-2)
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 竞品全景调研7项+落盘档案（检索→7份竞品档案→来源URL登记） | general-researcher(RA-1) | research/competitor-*.md | VC1 | 30min | 2f/100l/15min | research-assistant | - [parallel-group:RA-1‖RA-2‖LA-1] | pending |
| S2 | [P1] 三竞品仓库深读(结构/门/状态/issues)（zread 三仓结构+README+issues 摘要） | general-purpose(RA-2) | research/competitor-deepdive.md | VC1 | 30min | 2f/100l/15min | 无 | - [parallel-group:RA-1‖RA-2‖LA-1] | pending |

### Phase 2: 本地技能审计（缺陷候选清单落盘 research/local-audit.md）
- **Status:** complete
- **Started:** 
- **Executor:** agent-quality-auditor(LA-1)
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] 本地skills审计缺陷候选清单（盘点skills体量/机制/规则数/门覆盖/判例复核） | agent-quality-auditor(LA-1) | research/local-audit.md | VC3 | 30min | 2f/100l/15min | 无 | - [parallel-group:RA-1‖RA-2‖LA-1] | pending |

### Phase 3: 对照综合与最终缺陷报告（research/final-defect-report.md+会话交付）
- **Status:** complete
- **Started:** 2026-11-27T21:47:10Z
- **Executor:** 主进程(⑥综合裁决类：轻档综合+SPOTCHECK 抽查复核)
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] 对照矩阵+最终缺陷报告+抽查复核（竞品×本地对照→DEF≥8分级→SPOTCHECK抽查≥2锚→会话交付） | 主进程(⑥综合裁决类：轻档综合+SPOTCHECK 抽查复核) | research/final-defect-report.md | VC2,VC3,VC4 | 20min | 1f/100l/15min | 无 | - [parallel-group:串行(依赖S1-3)] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 68be033d5251 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 80ccc11551bd |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 4f31bcd7d8eb |  |  |  |  |
| SRC-13 | plans/task-skill-defect-audit-20261128/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-skill-defect-audit-20261128/knowledge-brief.md | agents-path | pending | d84e814bf0d2 |  |  |  |  |
| SRC-15 | plans/task-skill-defect-audit-20261128/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-skill-defect-audit-20261128/plan-state.json | agents-path | pending | 2bad25066bdd |  |  |  |  |
| SRC-17 | plans/task-skill-defect-audit-20261128/task_plan.md | agents-path | pending | a17834b5977e |  |  |  |  |
| SRC-18 | plans/task-skill-defect-audit-20261128/verification.md | agents-path | pending | d6e7d92a0609 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 838fc9590f4e |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | 292ee0d487db |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:11 | 正向：只读审计不写入 skills 与部署位，改动判定先读 AGENTS.md §2 源码vs部署位铁律；反向：任何对 skills 目录或 ~/.zcode、~/.claude、~/.agents 部署位的直接写入=违规 | 68be033d5251 |  |  | S1-S4 |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:61 | 正向：缺陷结论须带盘上证据锚（仓库路径:行）并经主进程实读复核；反向：无盘上证据锚的缺陷条目=违规，禁采信子代理口供当证据 | 7b4f8ef5a526 |  |  | * |  |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 只读任务 | plans/task-skill-defect-audit-20261128/** | skills/**, ~/.zcode/**, ~/.agents/**, 旧计划目录未提交簿记 |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| 竞品集选型：Superpowers(obra)、BMAD-METHOD、claude-task-master、GitHub spec-kit、AgentOS(BuilderMethods)、OpenSpec、Anthropic 官方 skill 最佳实践基线；前3深读其余轮廓级 | 同类 AI 代理规划/技能框架且社区活跃可取证据；执行细节按宪法自主决策登记 |
| 三路并行子代理：RA-1 竞品全景调研(general-researcher)、RA-2 竞品深读(general-purpose 用 zread/MCP)、LA-1 本地审计(agent-quality-auditor)；产出落盘 plan/research/ 检查点 | §一 大体量原料禁入主上下文；委派纪律 prompt 自包含+落盘检查点 |
| 纯调研/只读任务豁免 worktree（宪法 §十一.5②），簿记仅限新计划目录 | 无实现类改动 |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
| 领域权威文献 | 综述/白皮书/竞品公开资料 | URL/书目 | 参考 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- **调研需求三态（Rule 75.1）**：本模板任务默认 NET-RESEARCH——调研策略制定 Phase 必须登记检索关键词+渠道（63.2 四步链）+预期产出形态到计划「🔍 调研需求与检索计划」区块
- **现成方案/资料优先（Rule 75.3）**：调研动手前必须先检索现成资料/类似研究（官方文档/GitHub/竞品公开资料）——评估借鉴/适配后落地，禁重复造轮子，未检索就自研=违规
- [ ] 规范/标准 · 已确认
- [ ] 官方文档 · 已确认
- [ ] 项目内部文档/知识库 · 已确认
- [ ] 文献/论文 · 已确认
- [ ] 图书/教程 · 已确认
- [ ] 领域权威文献 · 已确认

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
逐 Phase 登记工具面与理由;Executor 字段仍是委派门控机器事实源;mini 豁免
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |

## 🚨 Drift Log
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
|  |  |  |  |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理执行 Phase 数 / 总 Phase 数 | 2/3（P1 双子代理、P2 单子代理） |
| 主进程直做 Phase 清单 | Phase 3（Rule 25.3 ⑥ 综合裁决类：主进程轻档综合+SPOTCHECK 抽查复核） |
| 委派率 | 0.67（<0.7 floor，按 Rule 25.4 口径终验结果上限 PARTIAL，如实登记） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
每次 Agent() 派发前填一行;子代理返回后 Read 产出+findings 回填双条件才勾 verify_done(Rule 22.5)
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 |
|---|---|---|---|---|---|---|---|---|
| 1 | 2026-11-28 | general-researcher | RA-1 竞品全景调研 7 档案落盘 | done | 7 档案 42 真实抓取 URL，降级链留痕（WebFetch 超时→WebSearch+curl） | research/competitor-claude-skills.md:3-11 | findings F1 | research/ |
| 2 | 2026-11-28 | general-purpose | RA-2 三竞品仓库深读 | done | 三仓机制+21 条 issues 痛点（编号取自 zread 摘要，边界已标注） | research/competitor-deepdive.md:5-54 | findings F1 | research/ |
| 3 | 2026-11-28 | agent-quality-auditor | LA-1 本地 skills 审计 | done | 19 缺陷候选 38 证据锚全实读，负结果 3 项已记录 | research/local-audit.md:7-104 | findings F2 | research/ |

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
> 必填：本类型计划中凡声明输出格式/结构的交付物，均须在 `plan-state.json.output_examples` 登记至少 1 条完整示例 + 1 个同结构可复用模板（经 `planctl add --section output_examples` 写入），由 `planctl render` 派生到 task_plan.md 同名区块。禁止只写「输出为 JSON」等无样例声明；禁「略/同上/TBD」。
| 交付物 | 格式 | 完整示例（fenced，见下方） | 可复用模板（占位符版，见下方） | 对应 VC |
|---|---|---|---|---|
| research_data.json | JSON | 见下方示例代码块 | 见下方模板代码块 | VC-2, VC-3, VC-4 |
**完整示例（可直接查看、可比对）**：
```json
{
  "topic": "示例主题",
  "data": [
    {"keyword": "示例关键词A", "volume": 1200, "source": "官方文档"},
    {"keyword": "示例关键词B", "volume": 800, "source": "竞品公开资料"}
  ],
  "coverage": 0.86
}
```
**可复用模板（占位符版，供执行期复制）**：
```json
{
  "topic": "<TOPIC>",
  "data": [
    {"keyword": "<KEYWORD_1>", "volume": "<VOLUME_INT_1>", "source": "<SOURCE_1>"},
    {"keyword": "<KEYWORD_2>", "volume": "<VOLUME_INT_2>", "source": "<SOURCE_2>"}
  ],
  "coverage": "<COVERAGE_FLOAT_0_TO_1>"
}
```
填写纪律：① 示例与模板的字段集/层级必须一致；② 示例必须自包含可查看（JSON 须合法可解析、表格须有表头+≥1 行数据）；③ 无格式交付物时显式写 `none-justified（理由）`，禁留空；④ 示例的 `vc_refs` 至少映射 1 个已存在 VC（Rule 113.4）。
