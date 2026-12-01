<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-authority-ledger-20261202

- task_id: `task-authority-ledger-20261202`
- 时间: created_at=2026-12-01T18:13:58Z / updated_at=2026-12-01T18:59:01Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
- scope_boundary: enabled include=skills/task-planner/scripts/check-worktree-required.sh,skills/task-planner/scripts/selftest-authority-ledger.sh,skills/task-planner/scripts/selftest-skill-step-baseline.sh exclude=-

## 🎯 用户需求原文
- **R1（目标）** 建立仓库级权威母目录 authority/：写入修改须经用户严格授权；解决问题时可读取该目录纠正偏移。
- **R2（目标）** 每次任务结束后把本会话中用户明确授权的内容收集到该目录；用户可后期扫描读取，主动积累用户决策。
- **R3（目标）** 新增权威积累维护技能 authority-ledger：规范目录、存储、扫描使用；提供专业脚本实现初始化/检索/添加等操作。
- **R4（目标）** 把新技能加入 task-planner 流程；必须区分哪些是用户明确指令、哪些不是；只收用户一手指令以确保不偏移。
- **R5（目标）** 限制单个文件大小，避免单个文件过大缺陷（按主题分片 + 单文件 ≤64KB 自动滚动）。
- **R6（目标）** web3.0 判例：项目定位（web3.0 分布式区块链存储）等用户决策即权威；解决问题前必须检索用户是否已给出决策，防止「是否将钱包上链」式偏移。
- **R7（目标）** 采集主源=user-session-log.md（用户指令记录文件）；collect 默认解析该文件整理沉淀，并支持跨 plans/ 扫描回填候选。

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 建立仓库级权威母目录 authority/：写入修改须经用户严格授权；解决问题时可读取该目录纠正偏移。 | VC1, VC5 |  |
| R2 | 目标 | 每次任务结束后把本会话中用户明确授权的内容收集到该目录；用户可后期扫描读取，主动积累用户决策。 | VC5, VC8 |  |
| R3 | 目标 | 新增权威积累维护技能 authority-ledger：规范目录、存储、扫描使用；提供专业脚本实现初始化/检索/添加等操作。 | VC1, VC2 |  |
| R4 | 目标 | 把新技能加入 task-planner 流程；必须区分哪些是用户明确指令、哪些不是；只收用户一手指令以确保不偏移。 | VC1, VC5 |  |
| R5 | 目标 | 限制单个文件大小，避免单个文件过大缺陷（按主题分片 + 单文件 ≤64KB 自动滚动）。 | VC2 |  |
| R6 | 目标 | web3.0 判例：项目定位（web3.0 分布式区块链存储）等用户决策即权威；解决问题前必须检索用户是否已给出决策，防止「是否将钱包上链」式偏移。 | VC7 |  |
| R7 | 目标 | 采集主源=user-session-log.md（用户指令记录文件）；collect 默认解析该文件整理沉淀，并支持跨 plans/ 扫描回填候选。 | VC8 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | authority/ 目录：权威源 JSONL（append-only）+ 派生 MD/INDEX；按主题分片，单文件 ≤64KB 自动滚动。 | authority/INDEX.md + authorityctl check --strict |  |
| G2 | authorityctl CLI：init/add/collect/search/brief/supersede/revoke/render/check；缺引文/缺用户确认 fail-closed。 | skills/authority-ledger/scripts/authorityctl.py |  |
| G3 | task-planner（四时点）+ task-drift-guard 接线；Rule 80.9-80.13；positioning 主题用于项目定位类权威。 | skills/task-planner/SKILL.md + critical-rules-part03.md + task-drift-guard/SKILL.md |  |
| G4 | 可审查实物 + 判别性验证：正负例/滚动/篡改/幂等/回归；web3.0 定位判例回放。 | skills/authority-ledger/examples/ + tests/smoke.sh |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | authority/ 目录：权威源 JSONL（append-only）+ 派生 MD/INDEX；按主题分片，单文件 ≤64KB 自动滚动。 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | authorityctl CLI：init/add/collect/search/brief/supersede/revoke/render/check；缺引文/缺用户确认 fail-closed。 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | task-planner（四时点）+ task-drift-guard 接线；Rule 80.9-80.13；positioning 主题用于项目定位类权威。 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | 可审查实物 + 判别性验证：正负例/滚动/篡改/幂等/回归；web3.0 定位判例回放。 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P0 | in_progress |  | VC1 | 实物与协议先行（可审查示例 + 条目 schema） | 2026-12-01T18:58:33Z |  |
| P1 | in_progress |  | VC1, VC2, VC3, VC4 | authorityctl CLI 与 config 实现 | 2026-12-01T18:58:34Z |  |
| P2 | in_progress |  | VC7, VC8 | authority/ 目录初始化与本会话首批入库（含 web3.0 定位） | 2026-12-01T18:58:36Z |  |
| P3 | in_progress |  | VC5 | task-planner 四时点 + drift-guard + Rule 80.9-80.13 接线 | 2026-12-01T18:58:38Z |  |
| P4 | in_progress |  | VC5, VC6 | 登记面：安装分发/step-baseline/selftest registry/文档 | 2026-12-01T18:58:41Z |  |
| P5 | in_progress |  | VC1, VC2, VC3, VC4, VC6 | 验证与收口：smoke 全例 + 回归 + verify | 2026-12-01T18:58:42Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC5 |
| R2 | VC5, VC8 |
| R3 | VC1, VC2 |
| R4 | VC1, VC5 |
| R5 | VC2 |
| R6 | VC7 |
| R7 | VC8 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | 引文门槛 fail-closed：合法 add rc0；缺 --confirm-user rc1；伪造引文 rc3；非引用块引文 rc3 | bash skills/authority-ledger/tests/smoke.sh --case quote-gate |  |
| VC2 | 滚动：写入超过 64KB 生成 partN；所有 jsonl/md ≤65536 字节 | bash skills/authority-ledger/tests/smoke.sh --case rotation |  |
| VC3 | 篡改检测：手改 MD 后 check --strict rc3；render 后 rc0 | bash skills/authority-ledger/tests/smoke.sh --case tamper |  |
| VC4 | 幂等/去重：连续 render 哈希不变；重复 add 同引文不新增条目 | bash skills/authority-ledger/tests/smoke.sh --case idempotent |  |
| VC5 | 接线锚：task-planner SKILL 卫星路由表/收尾步骤、Rule 80.9-80.13、drift-guard 消费点、每轮锚定均含 authority 锚 | grep -rn "authority-ledger\｜authorityctl" skills/task-planner/SKILL.md skills/task-planner/references/critical-rules-part03.md skills/task-drift-guard/SKILL.md |  |
| VC6 | 回归：run-selftests FAIL 集合与基线一致（零新增）；verify.sh 退出 0 | bash skills/task-planner/scripts/run-selftests.sh && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |
| VC7 | web3.0 判例：positioning 条目入库后 search 钱包/上链 命中该条目，brief 含该定位 | python3 -I skills/authority-ledger/scripts/authorityctl.py search --query 钱包 --status active |  |
| VC8 | uslog 采集：collect --plan-dir 本计划输出 ≥4 候选且逐字匹配；--scan 只列不写 | python3 -I skills/authority-ledger/scripts/authorityctl.py collect --plan-dir plans/task-authority-ledger-20261202 |  |

## 🧩 输出示例与格式契约（Rule 113）
（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 0: 实物与协议先行（可审查示例 + 条目 schema）
- **Status:** in_progress
- **Started:** 2026-12-01T18:58:33Z
- **Executor:** -
- [x] V-0.1: VC1（Phase 0 验证契约映射）

### Phase 1: authorityctl CLI 与 config 实现
- **Status:** in_progress
- **Started:** 2026-12-01T18:58:34Z
- **Executor:** -
- [x] V-1.1: VC1（Phase 1 验证契约映射）
- [x] V-1.2: VC2（Phase 1 验证契约映射）
- [x] V-1.3: VC3（Phase 1 验证契约映射）
- [x] V-1.4: VC4（Phase 1 验证契约映射）

### Phase 2: authority/ 目录初始化与本会话首批入库（含 web3.0 定位）
- **Status:** in_progress
- **Started:** 2026-12-01T18:58:36Z
- **Executor:** -
- [x] V-2.1: VC7（Phase 2 验证契约映射）
- [x] V-2.2: VC8（Phase 2 验证契约映射）

### Phase 3: task-planner 四时点 + drift-guard + Rule 80.9-80.13 接线
- **Status:** in_progress
- **Started:** 2026-12-01T18:58:38Z
- **Executor:** -
- [x] V-3.1: VC5（Phase 3 验证契约映射）

### Phase 4: 登记面：安装分发/step-baseline/selftest registry/文档
- **Status:** in_progress
- **Started:** 2026-12-01T18:58:41Z
- **Executor:** -
- [x] V-4.1: VC5（Phase 4 验证契约映射）
- [ ] V-4.2: VC6（Phase 4 验证契约映射）

### Phase 5: 验证与收口：smoke 全例 + 回归 + verify
- **Status:** in_progress
- **Started:** 2026-12-01T18:58:42Z
- **Executor:** -
- [x] V-5.1: VC1（Phase 5 验证契约映射）
- [x] V-5.2: VC2（Phase 5 验证契约映射）
- [x] V-5.3: VC3（Phase 5 验证契约映射）
- [x] V-5.4: VC4（Phase 5 验证契约映射）
- [ ] V-5.5: VC6（Phase 5 验证契约映射）

## ⚠️ 执行范围限制
| enabled | include | exclude | declared_by | updated_at |
|---|---|---|---|---|
| true | skills/task-planner/scripts/check-worktree-required.sh, skills/task-planner/scripts/selftest-authority-ledger.sh, skills/task-planner/scripts/selftest-skill-step-baseline.sh |  |  | 2026-12-01T18:53:04Z |

## scope_limits 明细（兼容旧表）
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| allow | authority/**, skills/authority-ledger/**, skills/task-planner/SKILL.md, skills/task-planner/references/**, skills/task-planner/config/**, skills/task-planner/scripts/selftest-registry.tsv, skills/task-drift-guard/**, plans/task-authority-ledger-20261202/**, AGENTS.md, README_zh.md, CHANGELOG.md, CLAUDE.md | 其他任务计划目录, 无关 skills/**, 部署位 ~/.zcode/** ~/.agents/** |

## Current Phase
Phase 0

## Next Step
S3：Rule 80.9-80.13 + task-planner/drift-guard/AGENTS 接线 + worktree LEDGER + registry

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
| 精简 | 新增重复/死代码/双源真相（D1-D8，Rule 124） | 零新增或已登记 KEEP/DEFER；报告含 E1-E3 | `lean-refine-report.md` + progress `[lean-refine]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| 权威目录=仓库根 authority/，权威源为各主题 JSONL，MD/INDEX 为 render 派生视图 | 用户裁决；与 plan-state.json→MD 同范式，避免双源漂移 |
| 单文件 ≤64KB 自动滚动 -partN；主题表来自 config.json topics（含 positioning） | 用户裁决；数据驱动不写死领域（AGENTS §2.6） |
| 写入强制=CLI 唯一写入口，不加 hook 拦截；引文须逐字命中 user-session-log/inbox 的 > 引用块且 --confirm-user | 用户裁决（仅纪律不拦）；用来源真实性+审计链替代 hook，残余风险已声明 |
| 采集主源=user-session-log.md；collect 默认解析，--scan plans/ 只列候选不自动写 | 用户 2026-12-02 补充；uslog 是 Rule 80 原话事实源，authority 只存引文+provenance 不复制权威 |
| 不新增 Rule 编号，在 Rule 80 下增补 80.9-80.13；卫星路由表加第 13 行 | 用户要求接入 task-planner；80 即用户原话域，避免 1-124 纪元全链改动 |
| authority/** 登记为 worktree 门 LEDGER 类（EXEMPT）；新增 selftest-authority-ledger.sh 并登记 registry | Rule 123 对 UNKNOWN 路径 fail-closed，不登记则 authorityctl 的 Bash 写入被拦；selftest 保证接线锚不被静默删除 |
| 本次不部署（install/smart-merge-back --deploy 需用户显式授权）；VC6 因 verify 部署漂移记 fail，outcome 记 PARTIAL | AGENTS §2 仅用户明确要求安装/部署时才动部署位；5 位缺 authority-ledger 与薄壳 drift 均为部署前预期，部署后复跑 verify 可收敛 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| collect --apply 抛 AttributeError: Namespace 缺 session | 1 | collect 构造 ns 补 session/time；cmd_add 用 getattr 防御 | smoke 增加 collect --apply 回归断言 |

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
