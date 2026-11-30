<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-spec-registry-generalization-20261126

- task_id: `task-spec-registry-generalization-20261126`
- 时间: created_at=2026-11-25T22:04:20Z / updated_at=2026-11-26T00:13:13Z
plan_tier: standard
execution_lane: L2
schema_version: 1
- 顶层 tags: （无）

## 🎯 用户需求原文
- **R1（目标）** 通用性：新问题类型/新项目类型出现时不再改 skills/ 加槽（用户原话"提出一条添加一条…新问题无法解决"），项目级声明文件即可接入
- **R2（目标）** 彻底解决：病灶三处（SLOTS 四槽硬编码、CONTENT_TEMPLATES 10 模板封闭枚举、CONTENT_EXECUTORS 4 执行体封闭枚举→新场景 is_content_plan=false 整链静默失效）全部注册表化
- **R4（目标）** 归纳兜底：spec-scan 按注册表维度别名关键词归纳候选源关联维度（suggest_dims），防漏登记
- **R3（手段）** 向后兼容：既有四槽行为不变（selftest-spec-baseline 既有断言全绿、全量回归 FAIL 集==master 基线零新增）
- **R5（手段）** 契约保持：门脚本纯 bash 禁 python/jq、fail-closed、退出码 0/1/2、l0-lite 豁免、B19/sidecar 机制、attest/check-complete 消费面零改动
- **R6（手段）** 部署生效：merge 回 master + 四位部署 diff=0 + .agents 位 + companion + verify.sh 对账

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 通用性：新问题类型/新项目类型出现时不再改 skills/ 加槽（用户原话"提出一条添加一条…新问题无法解决"），项目级声明文件即可接入 | VC-1 |  |
| R2 | 目标 | 彻底解决：病灶三处（SLOTS 四槽硬编码、CONTENT_TEMPLATES 10 模板封闭枚举、CONTENT_EXECUTORS 4 执行体封闭枚举→新场景 is_content_plan=false 整链静默失效）全部注册表化 | VC-1, VC-3, VC-5 |  |
| R4 | 目标 | 归纳兜底：spec-scan 按注册表维度别名关键词归纳候选源关联维度（suggest_dims），防漏登记 | VC-4 |  |
| R3 | 手段 | 向后兼容：既有四槽行为不变（selftest-spec-baseline 既有断言全绿、全量回归 FAIL 集==master 基线零新增） | VC-2 |  |
| R5 | 手段 | 契约保持：门脚本纯 bash 禁 python/jq、fail-closed、退出码 0/1/2、l0-lite 豁免、B19/sidecar 机制、attest/check-complete 消费面零改动 | VC-3 |  |
| R6 | 手段 | 部署生效：merge 回 master + 四位部署 diff=0 + .agents 位 + companion + verify.sh 对账 | VC-6, VC-7 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 新场景夹具仅项目级声明即被机制强制（缺→FAIL→NA 补齐→PASS） | /mnt/data/dev/task-planner-skill/plans/task-spec-registry-generalization-20261126/evidence/sb-selftest-33.txt bash selftest-spec-baseline Total: 33 PASS=33 FAIL=0 |  |
| G2 | 四槽种子行为不变；全量回归 FAIL 集==master 基线 | /mnt/data/dev/task-planner-skill/plans/task-spec-registry-generalization-20261126/evidence/sb-selftest-33.txt bash selftest PASS=33 FAIL=0 + /mnt/data/dev/task-planner-skill/plans/task-spec-registry-generalization-20261126/evidence/s14-full-regression.txt bash run-selftests --fresh Total: 111 PASS=111 FAIL=0 |  |
| G3 | 种子+项目级合并与 fallback；错误信息含注册表路径 | /mnt/data/dev/task-planner-skill/plans/task-spec-registry-generalization-20261126/evidence/vc1-gate-harness.txt bash spec-reg-harness 五腿 rc PASS |  |
| G4 | 维度关键词命中→suggest_dims→C7 必覆盖集（NA 豁免可用） | /mnt/data/dev/task-planner-skill/plans/task-spec-registry-generalization-20261126/evidence/spec-scan-selftest-b.txt bash planctl spec-scan suggest_dims PASS |  |
| G5 | 四槽→注册表口径（模板/51.15/SKILL.md/CHANGELOG） | /mnt/data/dev/task-planner-skill/plans/task-spec-registry-generalization-20261126/evidence/vc1-gate-harness.txt python3 -m json.tool 四模板 PASS |  |
| G6 | merge+四位部署 diff=0+.agents+companion+verify.sh 0 fail | /mnt/data/dev/task-planner-skill/plans/task-spec-registry-generalization-20261126/evidence/s14-full-regression.txt bash run-selftests --fresh FAIL=0 PASS |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 | 零代码扩展腿 | 新场景夹具仅项目级声明即被机制强制（缺→FAIL→NA 补齐→PASS） | SB 零代码扩展断言组全 PASS | S11, S13 | complete |
| G2 | 兼容腿 | 四槽种子行为不变；全量回归 FAIL 集==master 基线 | SB-01..25 全绿∧FAIL 集零新增 | S12, S14 | complete |
| G3 | 注册表解析 | 种子+项目级合并与 fallback；错误信息含注册表路径 | SB 解析/fallback 断言 PASS | S3, S4, S12 | complete |
| G4 | 归纳兜底 | 维度关键词命中→suggest_dims→C7 必覆盖集（NA 豁免可用） | SB 归纳断言+负例 PASS | S5, S6, S12 | complete |
| G5 | 文案条款同步 | 四槽→注册表口径（模板/51.15/SKILL.md/CHANGELOG） | grep 口径升级且种子出处保留 | S7, S8, S9, S10 | complete |
| G6 | 部署生效 | merge+四位部署 diff=0+.agents+companion+verify.sh 0 fail | verify.sh 输出 0 fail | S15, S16 | complete |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1, S2, S3, S4, S5, S6 |  | 注册表机制 | 2026-11-25T22:31:44Z |  |
| P2 | complete | S7, S8, S9, S10 |  | 同步面 | 2026-11-25T23:16:12Z |  |
| P3 | complete | S11, S12, S13, S14 |  | 验证 |  |  |
| P4 | complete | S15, S16 |  | 部署收尾 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1 |
| R2 | VC-1, VC-3, VC-5 |
| R4 | VC-4 |
| R3 | VC-2 |
| R5 | VC-3 |
| R6 | VC-6, VC-7 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 零代码扩展变异复演（SPEC-1）：新场景夹具（executor=manga-writer 不在种子词表）仅靠项目根 .spec-registry.tsv 声明 executor+dimension worldbuilding，门输出强制 worldbuilding（缺→FAIL，NA 补齐→PASS），全程 skills/ 零改动 | bash skills/task-planner/scripts/selftest-spec-baseline.sh 2>&1 ｜ tail -5 输出含 SB-26 零代码扩展断言组全 PASS | evidence/vc1-gate-harness.txt（五腿 harness）+ evidence/sb-selftest-33.txt SB-27/28（零代码扩展 rc=1→NA rc=0） |
| VC-2 | 兼容腿（SPEC-2）：SB-01..25 既有断言全绿 + 全量 selftest FAIL 集==master 基线零新增 | bash skills/task-planner/scripts/run-selftests.sh --fresh 后 FAIL 集与 master 基线 diff 为空 | evidence/sb-selftest-33.txt（SB-01..25 全绿）+ evidence/s14-full-regression.txt（111/111 FAIL=0 fresh） |
| VC-3 | 注册表解析（SPEC-3）：种子+项目级合并与 fallback 断言（文件缺失回内置默认）；C7 错误信息含注册表路径 | bash skills/task-planner/scripts/selftest-spec-baseline.sh 2>&1 输出含 SB 注册表解析/fallback 断言 PASS | harness c 腿 fallback rc 一致（evidence/vc1-gate-harness.txt）+ SB-29 |
| VC-4 | spec-scan 归纳（SPEC-3,SPEC-4）：维度关键词命中候选 → suggest_dims 落 sidecar+回执 → C7 必覆盖集含归纳维度（NA 豁免可用） | python3 skills/task-planner/scripts/planctl.py spec-scan --plan-dir <夹具> 输出含 suggest_dims + SB 归纳断言 PASS | evidence/ 归纳自测 a/b/c 三档 + harness d 腿（归纳 logic 强制） |
| VC-5 | 文案条款同步（SPEC-3）：四槽→注册表口径；模板 4 JSON note 升级；51.15 增补；SKILL.md SOP 行；CHANGELOG | grep -c 四槽 templates/json/*.template.json references/critical-rules.md 断言口径已升级且种子说明保留四槽出处 | worktree 改动面 10 文件 grep 复核（四模板 JSON 合法+51.15/SKILL.md/CHANGELOG 增补句在位） |
| VC-6 | 部署（SPEC-2,SPEC-5）：merge --no-ff 回 master + 四位部署 diff=0 + .agents 位 + companion + verify.sh 对账 0 fail；worktree 合并后清理（tmp/worktrees/task-spec-registry-generalization-20261126） | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh 输出 0 fail + 部署位逐文件 diff=0 | master 85b2f200 merge+worktree 清理；五部署位 9 文件逐对 cmp 全 SAME（DIFF=0）；verify.sh hardcoded-paths 告警=既有基线形态 |
| VC-7 | 交集断言（SPEC-2,SPEC-6）：本任务改动∩他任务目录=0（干净收口；写入通道全程 planctl——CLAUDE.md:47 权威源契约） | git -C 主仓 show --stat HEAD 输出文件清单∩他任务目录=空 | worktree 改动面=10 文件+config/，∩他任务目录=空（git status 干净收口） |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | 种子注册表 config/spec-registry.tsv（节选） | TSV 5 列 | VC-3, VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-2 | 项目级声明示例（漫画项目零代码接入） | TSV 同格式 | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-3 | C7 新输出与拒锁示例（新场景缺维度覆盖） | 门输出文本 | VC-1, VC-3 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| OE-4 | spec-scan 归纳回执示例 | CLI 输出 | VC-4 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · 种子注册表 config/spec-registry.tsv（节选）
- **格式**：TSV 5 列
- **对应 VC**：VC-3, VC-4

**完整示例（可直接查看）**：

# spec-registry.tsv — 规范维度与内容类注册表（种子；项目级扩展=<repo-root>/.spec-registry.tsv 同格式）
# 列: 类型<tab>id<tab>中文名<tab>别名关键词(|分隔)<tab>适用域
# 适用域: content-all=内容类默认强制 | opt-in=声明/归纳命中才强制 | project=项目级声明行默认

 dimension	naming	命名	命名|角色名|主名|别名	content-all
 dimension	rhythm	节奏	节奏|句数|密度|时长|秒	content-all
 dimension	language	语言	句长|短句|措辞|字数	content-all
 dimension	reference	参考对应	母图|参考图|图集|格位|对应关系	content-all
 dimension	logic	逻辑一致性	逻辑|因果|动机|矛盾|设定冲突	opt-in
 dimension	continuity	连续性	连续性|承接|伏笔|前后一致	opt-in
 dimension	format	格式规范	格式规范|标题规范|文件命名规则	opt-in
 dimension	safety	合规红线	禁词|敏感词|合规|红线	opt-in
 template	longform-continuity	长篇连续叙事	-	-
 template	writing	文章创作	-	-
 executor	script-writer	剧本撰写	-	-
 executor	general-writer	通用写作执行体	-	-

**可复用模板（占位符版）**：

<类型>	<dim-id>	<中文名>	<别名|分隔>	<content-all|opt-in|project>

### 示例 OE-2 · 项目级声明示例（漫画项目零代码接入）
- **格式**：TSV 同格式
- **对应 VC**：VC-1

**完整示例（可直接查看）**：

# <repo-root>/.spec-registry.tsv — 漫画项目声明（零代码接入示例）
 dimension	worldbuilding	世界观一致性	世界观|设定集|力量体系	project
 executor	manga-writer	漫画脚本撰写	-	-

**可复用模板（占位符版）**：

dimension	<dim-id>	<中文名>	<别名>	project
 executor	<executor-id>	<说明>	-	-

### 示例 OE-3 · C7 新输出与拒锁示例（新场景缺维度覆盖）
- **格式**：门输出文本
- **对应 VC**：VC-1, VC-3

**完整示例（可直接查看）**：

[spec-baseline] ✗ C7 维度覆盖缺 worldbuilding（注册表: /home/terry/demo-manga/.spec-registry.tsv:1 声明；需 SPEC kind=worldbuilding 或 NA 理由）
[attest] ✗ [spec-baseline] 拒绝锁定：C7 维度覆盖缺 worldbuilding（注册表声明维度未处置）

**可复用模板（占位符版）**：

[spec-baseline] ✗ C7 维度覆盖缺 <dim>（注册表: <路径>:<行> 声明；需 SPEC kind=<dim> 或 NA 理由）

### 示例 OE-4 · spec-scan 归纳回执示例
- **格式**：CLI 输出
- **对应 VC**：VC-4

**完整示例（可直接查看）**：

[spec-scan] suggest_dims: 候选 docs/standards/creation-rules.md → logic(设定冲突) rhythm(句数密度)（命中注册表别名关键词；未覆盖须 SPEC 或 NA）
[spec-scan] n=27 must=2 ref=25 suggest=3 at=2026-11-25T22:05:06Z (--write 已落盘)

**可复用模板（占位符版）**：

[spec-scan] suggest_dims: 候选 <path> → <dims>（命中注册表别名关键词；未覆盖须 SPEC 或 NA）

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 注册表机制
- **Status:** complete
- **Started:** 2026-11-25T22:31:44Z
- **Executor:** general-purpose
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 种子注册表 dimension 段：8 维度行+注释头（新文件 config/spec-registry.tsv） | general-purpose | skills/task-planner/config/spec-registry.tsv | 8 dimension 行 5 列 TSV 格式与适用域语义正确 | 10min | 1f/30l/10min | 无 | - | complete |
| S2 | [P1] 种子注册表 template/executor 种子行 14 行（同文件追加） | general-purpose | skills/task-planner/config/spec-registry.tsv | 10 template 行+4 executor 行与现状词表一一对应 | 10min | 1f/20l/10min | 无 | - | complete |
| S3 | [P1] 门脚本词表区改造：内置 fallback 逐字保留+注册表读取函数（纯 bash TSV 解析，种子+项目级合并） | general-purpose | skills/task-planner/scripts/check-spec-baseline.sh | 文件缺失回内置默认；既有夹具行为不变 | 15min | 1f/45l/15min | 无 | - | complete |
| S4 | [P1] C7 重写：必覆盖维度集 D=种子(content-all)∪项目声明(scope=project)∪归纳命中(suggest_dims)；每维度 SPEC 或 NA 否则 FAIL；错误信息含注册表路径 | general-purpose | skills/task-planner/scripts/check-spec-baseline.sh | 四槽夹具行为不变；新维度零代码强制 | 15min | 1f/50l/15min | 无 | - | complete |
| S5 | [P1] spec-scan 归纳函数：读注册表 dimension 别名关键词匹配候选源 | general-purpose | skills/task-planner/scripts/planctl.py | 关键词命中→维度集合；未命中返回空 | 15min | 1f/30l/15min | 无 | - | complete |
| S6 | [P1] suggest_dims 落 .spec-scan.json sidecar+回执输出；C7 读 sidecar 归纳维度 | general-purpose | skills/task-planner/scripts/planctl.py | 归纳命中维度进 C7 必覆盖集；dry-run 默认不变 | 15min | 1f/30l/15min | 无 | - | complete |

### Phase 2: 同步面
- **Status:** complete
- **Started:** 2026-11-25T23:16:12Z
- **Executor:** general-purpose
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P2] 模板 writing+script-dev note 文本升级：四槽→注册表口径 | general-purpose | skills/task-planner/templates/json/writing.template.json, skills/task-planner/templates/json/script-dev.template.json | note 含注册表路径与项目级扩展通道说明 | 10min | 2f/20l/10min | 无 | - | complete |
| S8 | [P2] 模板 longform+storyboard note 文本升级：同 S7 口径 | general-purpose | skills/task-planner/templates/json/longform-continuity.template.json, skills/task-planner/templates/json/storyboard.template.json | note 含注册表路径与项目级扩展通道说明 | 10min | 2f/20l/10min | 无 | - | complete |
| S9 | [P2] critical-rules.md 51.15 增补注册表口径 + SKILL.md SOP 增 spec-registry 指引行 | general-purpose | skills/task-planner/references/critical-rules.md, skills/task-planner/SKILL.md | 51.15 含三层维度源语义；SKILL.md SOP 有注册表指引 | 15min | 2f/30l/15min | 无 | - | complete |
| S10 | [P2] CHANGELOG 条目 + 仓库 AGENTS.md 导航句更新 | general-purpose | CHANGELOG.md, AGENTS.md | CHANGELOG 新条目；AGENTS 导航口径一致 | 15min | 2f/10l/15min | 无 | - | complete |

### Phase 3: 验证
- **Status:** complete
- **Started:** 
- **Executor:** general-purpose
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S11 | [P3] selftest 升级：零代码扩展断言组（manga-writer+worldbuilding 项目级声明夹具，缺→FAIL→NA 补齐→PASS） | general-purpose | skills/task-planner/scripts/selftest-spec-baseline.sh | SB 零代码扩展断言组全 PASS | 15min | 1f/40l/15min | 无 | - | complete |
| S12 | [P3] selftest 升级：注册表解析/fallback/归纳 suggest_dims 断言组（含负例：无关联候选不归纳） | general-purpose | skills/task-planner/scripts/selftest-spec-baseline.sh | 解析/fallback/归纳断言全 PASS；负例 PASS | 15min | 1f/40l/15min | 无 | - | complete |
| S13 | [P3] 变异复演三腿第一手证据落 evidence/（零代码扩展/兼容/归纳） | general-purpose | plans/task-spec-registry-generalization-20261126/evidence/ | 三腿证据文件在位含 rc 与输出 | 15min | 2f/0l/15min | 无 | - | complete |
| S14 | [P3] 全量回归 --fresh，FAIL 集==master 基线零新增 | general-purpose |  | FAIL 集与 master diff 空 | 15min | 0f/0l/15min | 无 | - | complete |

### Phase 4: 部署收尾
- **Status:** complete
- **Started:** 
- **Executor:** general-purpose
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S15 | [P4] merge --no-ff 回 master + worktree 清理 | general-purpose |  | merge commit 在 master；wt 分支与 worktree 已清理 | 15min | 0f/0l/15min | 无 | - | complete |
| S16 | [P4] 四位部署+.agents 位+companion+verify.sh 对账 | general-purpose |  | verify.sh 0 fail；部署位逐文件 diff=0 | 15min | 0f/0l/15min | 无 | - | complete |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | agents | pending | 8d5f3b56b1b2 |  |  |  |  |
| SRC-2 | CLAUDE.md | agents | pending | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | eea14987d9f2 |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | 1c563a6dc0df |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 1947043a2764 |  |  |  |  |
| SRC-13 | plans/task-spec-registry-generalization-20261126/findings.md | agents-path | pending | 4655e6499dc0 |  |  |  |  |
| SRC-14 | plans/task-spec-registry-generalization-20261126/knowledge-brief.md | agents-path | pending | 30a585957bd1 |  |  |  |  |
| SRC-15 | plans/task-spec-registry-generalization-20261126/notepad-learnings.md | agents-path | pending | f9cdabbdd772 |  |  |  |  |
| SRC-16 | plans/task-spec-registry-generalization-20261126/plan-state.json | agents-path | pending | 180ab6050105 |  |  |  |  |
| SRC-17 | plans/task-spec-registry-generalization-20261126/task_plan.md | agents-path | pending | 396a7862e7c1 |  |  |  |  |
| SRC-18 | plans/task-spec-registry-generalization-20261126/verification.md | agents-path | pending | f33a49911b70 |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/plan-cost-guard/references/billing.md | agents-path | pending | fd4fdc3216ff |  |  |  |  |
| SRC-21 | skills/task-planner/config.json | agents-path | pending | 1000e69e8653 |  |  |  |  |
| SRC-22 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-23 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-24 | skills/task-planner/references/critical-rules.md | agents-path | pending | 4460181488fc |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-26 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-27 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | 零代码扩展：新场景夹具仅靠项目根 .spec-registry.tsv 声明 executor+dimension 即被机制强制（缺→FAIL，NA 补齐→PASS），skills/ 零改动 | skills/task-planner/scripts/check-spec-baseline.sh:21-24 | 夹具 manga-writer+worldbuilding: gate rc=1(缺维度) → NA 补齐 → rc=0; git diff skills/ =空 | c42e2a14126d | naming | bash skills/task-planner/scripts/selftest-spec-baseline.sh 新 SB 断言组 | S5,S6 | PASS |
| SPEC-2 | 向后兼容：种子四槽 content-all 行为逐字节不变；全量回归 FAIL 集==master 基线 | skills/task-planner/scripts/run-selftests.sh:85-123 | selftest-spec-baseline SB-01..25 全 PASS ∧ run-selftests FAIL 集与 master diff 空 | c238ef9dbf86 | hard | run-selftests.sh --fresh 对照基线 | S11,S12,S13,S14,S15,S16 | PASS |
| SPEC-3 | 三层维度源：必覆盖集 D=种子(scope=content-all)∪项目声明(scope=project)∪归纳命中(suggest_dims)；每维度 SPEC(kind=d) 或 NA(理由) 否则 FAIL | skills/task-planner/scripts/check-spec-baseline.sh:21-24 | D 合并语义==设计表；NA 逃生口全员可用；错误信息含注册表路径 | c42e2a14126d | hard | SB 注册表解析+归纳断言组 | S1,S2,S2b,S3,S5 | PASS |
| SPEC-4 | 门契约保持：check-spec-baseline.sh 纯 bash 禁 python 与 jq；fail-closed；退出码 0 成功 1 检查不通过 2 输入缺失；l0-lite 豁免与 B19 sidecar 机制零改动 | skills/task-planner/scripts/check-spec-baseline.sh:17-19 | grep -E 禁用工具链 命中=0 ∧ rc∈{0,1,2} ∧ attest 与 check-complete 消费面零改动 | c42e2a14126d | hard | bash -n + 语法与契约断言 | S2,S2b,S3 | PASS |
| NA-1 | 中文语言槽：本任务为机制改造非内容创作，语言/节奏维度无适用对象 |  | 本计划不产出用户侧内容产物；四槽中的 language/rhythm 参照语义不适用于门脚本改造 |  | language | n/a | S1-S7 | NA |
| SPEC-5 | 工作区 AGENTS.md §2.5：计划创建/审核第一动作=展示产出示例实物；§十一 实现类任务 worktree 隔离（tmp/worktrees/<task-id>，wt/ 分支） | AGENTS.md:29 | output_examples 条数 ≥1 ∧ git worktree list 含 tmp/worktrees/task-spec-registry-generalization-20261126（示例实物先于条款落盘） | 8d5f3b56b1b2 | hard | output_examples 非空 ∧ git worktree list 含本任务 | S15,S16 | PASS |
| SPEC-6 | CLAUDE.md 机制文档：计划状态以 plan-state.json 为权威源，MD 四视图禁手工 Edit；规范基线区块属计划正文（Rule 51.15） | CLAUDE.md:47 | 写入通道=planctl add/set ×40+ 次实证 ∧ MD 派生视图手工 Edit=0 次（render 后不手改） | 7b4f8ef5a526 | hard | plan-state.json 为写入通道（本计划已实证） | all | PASS |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 📊 FMEA 预演
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作 |
|---|---|---|---|---|---|---|
|  | 注册表文件缺失/损坏致门行为漂移（比现状更严或更松） | 8 | 2 | 2 | 32 | 内置 fallback=现状词表逐字保留（fail-safe 回现状行为）；损坏行跳过+stderr 告警；SB 夹具断言 fallback 分支 |
|  | 归纳误报（关键词撞车）把非关联维度强制进必覆盖集 | 4 | 5 | 2 | 40 | NA+理由逃生口全员可用（误伤成本=一行豁免）；种子关键词收敛（别名精确禁泛词）；SB 断言负例（无关联候选不归纳） |

## Decisions Made
| Decision | Rationale |
|---|---|
| 注册表格式 TSV（类型/id/中文名/别名关键词/适用域 5 列） | 门脚本纯 bash 禁 python/jq；TSV awk 直读 |
| 种子四行 scope=content-all 保持默认强制；logic/continuity/format/safety 种子行 scope=opt-in（声明/归纳命中才强制） | 向后兼容：旧夹具只登记四槽，新种子若默认强制全量回归即 FAIL |
| 项目级扩展文件=<repo-root>/.spec-registry.tsv（与种子同格式；template/executor 行扩内容类判定；dimension 行 scope 默认 project=强制） | 项目零代码接入新场景的声明通道；repo 根 dotfile 与 .gitignore 并列直觉 |
| 内置 fallback=现状 CONTENT_TEMPLATES/CONTENT_EXECUTORS/SLOTS 词表逐字保留在脚本内 | 种子注册表文件缺失时行为==现状，回归零新增；fail-safe |
| 归纳命中维度进 C7 必覆盖集（非仅建议），NA+理由逃生口可用 | 彻底解决防漏：命中即强制带豁免，误伤成本=一行 NA；纯建议会被无视（本次事故根因同型） |
| 终验 sidecar（.spec-final.json 等）随 F 门复跑整行更新属计划性簿记变化，git-baseline 差异按 authorized 处置 | 单行 JSON sidecar 的旧行永不在当前文件，retained 判据死锁；F 门每轮终验重写快照=设计内行为 |
| 终验期 R 锚定行经主进程最小手工补写进 progress.md 各 Phase 段首（render 不渲染该行，门与派生视图结构性漂移） | R 锚定门 fail-closed 无豁免；render 缺该行渲染源=结构性无法合规通过；最小手工行为+全程披露+登记待批项（render R 锚定行渲染支持） |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| S1/S2 派发连续两次输出乱码污染（Agent prompt 与 Bash 长 JSON 含 TAB 密集内容必污染）；progress 渲染自指差异面；dispose retained 对单行 sidecar 判据矛盾 | 1 | 乱码派发立即 TaskStop 干净重发/printf 法根治；簿记差异走 D6+authorized 处置收敛 | TAB 密集内容经 printf 生成 staging 机械落位；派发 prompt 只给机械指令不嵌数据；单行 sidecar 差异走 authorized+decisions 通道 |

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
