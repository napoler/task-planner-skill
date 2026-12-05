<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-research-budget-gate-20261205

- task_id: `task-research-budget-gate-20261205`
- 时间: created_at=2026-12-05T01:58:07Z / updated_at=2026-12-05T02:44:28Z
template_type: standard
template_ref: skills/task-planner/templates/json/task_plan.template.json
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: awaiting
> ▶ 现在做（未执行不得结束回合）：补齐 P1/B1「修改后验证留痕」（按计划内 note 留痕）


## 🎯 用户需求原文
- **R1（目标）** 用户原话:大量使用主代理执行导大量资源浪费,简单调研都不使用子代理,导致上下文爆炸,必须进行封堵 → 交付四层封堵机制(hook事中硬阻断+计划侧门+登记对账+事后审计)
- **R2（目标）** 用户纠正:加强封堵力度——主进程=GLM-5.4大模型档,消耗是flash子代理几倍,必须当场拦不能只事后复盘;调研执行体必须低档模型子代理
- **R3（手段）** 双阈值口径(用户裁决):scan(Grep/Glob/WebSearch/WebFetch)≤3、非白名单Read≤10,同任务累计判,禁拆分规避;白名单=计划罗盘/plans//.zcode//subagent-state/
- **R4（手段）** 不做清单(计划批准):不动zcode-posttooluse.sh(context-pressure互认)/spec-format-contracts/StoryLab仓/agent frontmatter;不吞并research-footing-upgrade任务
- **R5（手段）** 根因:Rule 126在位但零机器门,N/A豁免无对账,轻量调研拆单点查询逃逸(判例sess_2dddfbb0:6.4MB/101次GLM-5.4请求);补Rule 130+机器门,判例只作判别载体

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

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户原话:大量使用主代理执行导大量资源浪费,简单调研都不使用子代理,导致上下文爆炸,必须进行封堵 → 交付四层封堵机制(hook事中硬阻断+计划侧门+登记对账+事后审计) | VC-1, VC-2, VC-6, VC-8 |  |
| R2 | 目标 | 用户纠正:加强封堵力度——主进程=GLM-5.4大模型档,消耗是flash子代理几倍,必须当场拦不能只事后复盘;调研执行体必须低档模型子代理 | VC-2, VC-4, VC-5 |  |
| R3 | 手段 | 双阈值口径(用户裁决):scan(Grep/Glob/WebSearch/WebFetch)≤3、非白名单Read≤10,同任务累计判,禁拆分规避;白名单=计划罗盘/plans//.zcode//subagent-state/ | VC-2, VC-3 |  |
| R4 | 手段 | 不做清单(计划批准):不动zcode-posttooluse.sh(context-pressure互认)/spec-format-contracts/StoryLab仓/agent frontmatter;不吞并research-footing-upgrade任务 | VC-7 |  |
| R5 | 手段 | 根因:Rule 126在位但零机器门,N/A豁免无对账,轻量调研拆单点查询逃逸(判例sess_2dddfbb0:6.4MB/101次GLM-5.4请求);补Rule 130+机器门,判例只作判别载体 | VC-6 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 四层封堵机制全链路交付且部署位实测生效:hook第4次scan当场拦/计划门拒调研类主进程执行体/登记对账假豁免终验FAIL/审计WARN;判例形态回放三层命中 | VC-1..VC-8 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 四层封堵机制全链路交付且部署位实测生效:hook第4次scan当场拦/计划门拒调研类主进程执行体/登记对账假豁免终验FAIL/审计WARN;判例形态回放三层命中 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | in_progress |  |  | 基线确认点(model-io字段采样/context-pressure口径/attest挂点/run-selftests发现机制/子代理sid形态) | 2026-12-05T02:39:36Z |  |
| P2 | in_progress |  |  | 条款与参考(Rule 130 索引+正文+analysis-delegation 增补) | 2026-12-05T02:39:38Z |  |
| P3 | in_progress |  |  | 门脚本实现(check-research-budget.sh pretool+plan+B2/B3 + audit-context-bloat.sh) | 2026-12-05T02:39:40Z |  |
| P4 | in_progress |  |  | 挂点与matcher(zcode-pretooluse挂门/attest+check-complete挂门/hooks.zcode.json扩5工具/模板注释行) | 2026-12-05T02:39:43Z |  |
| P5 | pending |  |  | selftest(TH01-05+TC01-10)+四门回归 |  |  |
| P6 | pending |  |  | 部署实测(install --register-hooks+verify+部署位抽跑+hook链路真实验证)+合并收尾 |  |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC-1, VC-2, VC-6, VC-8 |
| R2 | VC-2, VC-4, VC-5 |
| R3 | VC-2, VC-3 |
| R4 | VC-7 |
| R5 | VC-6 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC-1 | 语法:全部改动 sh 脚本 bash -n rc0;config.json jsonschema 校验过 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash -n skills/task-planner/scripts/check-research-budget.sh skills/task-planner/scripts/audit-context-bloat.sh skills/task-planner/scripts/zcode-pretooluse.sh skills/task-planner/scripts/attest-plan.sh skills/task-planner/scripts/check-complete.sh skills/task-planner/scripts/selftest-research-budget.sh && jq -e . skills/task-planner/config/hooks.zcode.json >/dev/null |  |
| VC-2 | selftest-research-budget.sh 全 PASS:TH01-05(hook阻断/白名单/子代理跳过/豁免/read阈)+TC01-10(计划门B1/豁免B2/对账B3/审计/legacy/判例回放TC09/边界TC10);SPEC-1 脚本规范与 SPEC-2 子代理优先基线在用例中生效 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash skills/task-planner/scripts/selftest-research-budget.sh |  |
| VC-3 | 回归四门 rc0:selftest-plan-dispatch + selftest-dispatch + selftest-context-pressure + selftest-spec-baseline(未破坏既有门/hook链/spec基线) | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash skills/task-planner/scripts/selftest-plan-dispatch.sh && bash skills/task-planner/scripts/selftest-dispatch.sh && bash skills/task-planner/scripts/selftest-context-pressure.sh && bash skills/task-planner/scripts/selftest-spec-baseline.sh |  |
| VC-4 | 部署位 verify.sh:N pass/0 fail 退出码0(含 PreToolUse matcher 扩5工具后 hooks 契约逐字对账) | TASK_PLANNER_ROOT=/home/terry/.zcode/skills/task-planner bash /home/terry/.zcode/skills/task-planner/lib/verify.sh |  |
| VC-5 | 部署位抽跑 TC01/TC07/TC09 rc0 + hook 链路真实验证:部署位会话发超阈 Grep 观察到 [research-budget] exit 2 阻断输出 | cd /tmp && TASK_PLANNER_MODEL_IO= bash /home/terry/.zcode/skills/task-planner/scripts/selftest-research-budget.sh && bash /home/terry/.zcode/skills/task-planner/scripts/check-research-budget.sh pretool 阻断探针 |  |
| VC-6 | 判例回放 TC09 命中:按 sess_2dddfbb0 形态(主进程连续 scan≥4)构造 fixture,hook 拦截+计划门 B1+审计 WARN 三层全部命中 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill/tmp/worktrees/task-research-budget-gate-20261205 && bash skills/task-planner/scripts/selftest-research-budget.sh 2>&1 ｜ grep -c PASS |  |
| VC-7 | 通用面三问登记 findings:①换项目/源类型机制成立(词表/白名单/阈值全开放声明)②与 Rule126+context-pressure 互认零双口径③部署位形态实测(全量部署位) | grep -c 通用面 $PWD/plans/task-research-budget-gate-20261205/findings.md |  |
| VC-8 | 合并收尾:主仓 merge --no-ff wt 分支后 git log 复验+关键文件 Read 复验+git worktree remove+git branch -d 清理完成 | cd /home/terry/.zcode/worktrees/3574/task-planner-skill && git log --oneline -3 && git worktree list |  |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| EX1 | Rule 130 主进程调研隔离与双阈值预算条款 | critical-rules.md 索引行 + critical-rules-part05.md 正文 | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX2 | 四层门输出样例(hook 阻断/计划门/审计) | stderr 文本行 | VC-2, VC-6 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX3 | 计划预算声明行+findings 豁免登记格式 | task_plan.md 行 + findings.md 行 | VC-2 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
| EX4 | selftest 用例集 | TH01-05 hook stdin mock + TC01-10 直接断言 | VC-2, VC-6 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 EX1 · Rule 130 主进程调研隔离与双阈值预算条款
- **格式**：critical-rules.md 索引行 + critical-rules-part05.md 正文
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

Rule 130 主进程调研隔离与双阈值预算(P0,2026-12-05 task-research-budget-gate-20261205;调研/盘点/扫描默认派低档模型子代理(general-researcher/web-search-agent),简单不豁免——主进程=大模型档,直做调研=数倍成本浪费;主进程直做唯一豁免=单点查询:路径已知≤3文件单轮,须写豁免标志+findings 登记 [research-budget:N/A]+理由;双阈值 scan(Grep/Glob/WebSearch/WebFetch)≤3、非白名单 Read≤10,同任务累计判,禁拆分规避;机制=PreToolUse 阻断门+check-research-budget.sh(B1/B2/B3)+audit-context-bloat.sh(事后);判例锚 sess_2dddfbb0;零新 config 键)

**可复用模板（占位符版）**：

邻接 Rule 129 索引行体例

### 示例 EX2 · 四层门输出样例(hook 阻断/计划门/审计)
- **格式**：stderr 文本行
- **对应 VC**：VC-2, VC-6

**完整示例（可直接查看）**：

[research-budget] ✗ 主进程调研超预算: scan 4/3(第4次 Grep 被拦);[research-budget] 必须改派: Agent(subagent_type=general-researcher, 低档模型) 只回收 ≤10 行结论;[ctx-audit] scan 5次(≥3)/非白名单Read 2/子代理派发 2/大输出直灌 7 → WARN(判例形态)

**可复用模板（占位符版）**：

照 check-dispatch [dispatch-guard] 行体例

### 示例 EX3 · 计划预算声明行+findings 豁免登记格式
- **格式**：task_plan.md 行 + findings.md 行
- **对应 VC**：VC-2

**完整示例（可直接查看）**：

- **Research budget:** scan<=3 read<=10;[research-budget:N/A] 单点查询:路径已知3文件单轮,scan 0 次

**可复用模板（占位符版）**：

照计划 R 行体例

### 示例 EX4 · selftest 用例集
- **格式**：TH01-05 hook stdin mock + TC01-10 直接断言
- **对应 VC**：VC-2, VC-6

**完整示例（可直接查看）**：

TH01 hook scan 第4次→rc2;TH02 白名单 Read→放行;TH03 子代理 sid→跳过;TH04 豁免标志→放行计数照记;TH05 read 第11次→rc2;TC01 词命中+主进程+无豁免→rc1;TC02 子代理执行体→rc0;TC03 预算声明→rc0;TC04 N/A 有理由→rc0/无→rc1;TC05 词未命中→rc0;TC06 PASS登记无检查点→FAIL;TC07 审计 WARN/SKIPPED;TC08 legacy fail-open;TC09 判例回放三层命中;TC10 边界 scan=3 放行/4 拦

**可复用模板（占位符版）**：

TH 照 selftest-dispatch INPUT 型;TC 照 selftest-research-footing

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 基线确认点(model-io字段采样/context-pressure口径/attest挂点/run-selftests发现机制/子代理sid形态)
- **Status:** in_progress
- **Started:** 2026-12-05T02:39:36Z
- **Executor:** explore(haiku-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 确认点探查:model-io toolCalls字段/子代理sid形态/context-pressure口径/attest挂点/run-selftests发现机制（探查5项实现期事实并回执结构化清单） | explore(haiku-1) | 只读探查无改动 | 回执含5项各带路径:行号 | 10min | 0f/0l/10min | 无 | - | pending |

### Phase 2: 条款与参考(Rule 130 索引+正文+analysis-delegation 增补)
- **Status:** in_progress
- **Started:** 2026-12-05T02:39:38Z
- **Executor:** general-coder(sonnet-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S2 | [P2] Rule 130 索引行+part05 正文(含成本维度:主进程大模型档禁直做调研)（索引行邻接 Rule 129 后插入;正文按 part05 条款体例写 Rule 130 全文） | general-coder(sonnet-1) | references/critical-rules.md; references/critical-rules-part05.md | grep Rule 130 两文件命中且与批准计划条款示例一致 | 10min | 1f/70l/10min | 无 | - [parallel-group:可与 S3-S5 并行] | pending |
| S3 | [P2] analysis-delegation.md 增补(轻量调研归类/双阈值/白名单/豁免格式/开放词表/判例锚/context-pressure 互认)（§2 表备注扩展+新节 §10 主进程调研预算） | general-coder(sonnet-1) | references/analysis-delegation.md | grep 双阈值/豁免登记/判例锚命中 | 10min | 1f/80l/10min | 无 | - [parallel-group:可与 S2 并行] | pending |

### Phase 3: 门脚本实现(check-research-budget.sh pretool+plan+B2/B3 + audit-context-bloat.sh)
- **Status:** in_progress
- **Started:** 2026-12-05T02:39:40Z
- **Executor:** general-coder(sonnet-1)、general-coder(输入用 S1 回执的 toolCalls 字段事实)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S4 | [P3] check-research-budget.sh(L0 pretool 计数阻断+B1 计划侧+B2/B3 登记对账)（get_mode 档位范式+计数状态文件+双阈值判定+B1/B2/B3 判据） | general-coder(sonnet-1) | scripts/check-research-budget.sh(新建) | bash -n rc0;TH/TC fixture 抽测 | 15min | 1f/300l/15min(例外登记:新门脚本原子交付物无从拆分) | 无 | - [parallel-group:可与 S2/S3/S5 并行] | pending |
| S5 | [P3] audit-context-bloat.sh(model-io 审计统计,恒 warn 不阻断,fail-open)（jq 逐行统计 scan/Read/Agent/大输出+双阈值 WARN） | general-coder(输入用 S1 回执的 toolCalls 字段事实) | scripts/audit-context-bloat.sh(新建) | bash -n rc0;TC07 fixture 实测 WARN/SKIPPED | 15min | 1f/150l/15min(例外登记:新审计脚本原子交付物) | 无 | - [parallel-group:可与 S2/S3/S4 并行] | pending |

### Phase 4: 挂点与matcher(zcode-pretooluse挂门/attest+check-complete挂门/hooks.zcode.json扩5工具/模板注释行)
- **Status:** in_progress
- **Started:** 2026-12-05T02:39:43Z
- **Executor:** general-coder(sonnet-1)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S6 | [P4] 挂点四件:zcode-pretooluse 挂 L0 子门+attest-plan 挂 B1+check-complete 挂 B2/B3+audit+hooks.zcode.json matcher 扩5工具+task_plan.md 模板注释行（均为 ≤20l 精准插入,matcher 字符串单行扩项） | general-coder(sonnet-1) | scripts/zcode-pretooluse.sh; scripts/attest-plan.sh; scripts/check-complete.sh; config/hooks.zcode.json; templates/task_plan.md | bash -n 全过;jq -e . hooks.zcode.json;grep 挂点行命中 | 15min | 5f/60l/15min(例外登记:五处挂点均为精准小插,单文件改动极小) | 无 | - [parallel-group:依赖 S4/S5 交付] | pending |

### Phase 5: selftest(TH01-05+TC01-10)+四门回归
- **Status:** pending
- **Started:** 
- **Executor:** general-coder(sonnet-1)、主进程(回归执行与结论回收)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S7 | [P5] selftest-research-budget.sh(TH01-05 hook stdin mock+TC01-10 直接断言)（TH mock 范式照 selftest-dispatch INPUT 型;TC 范式照 selftest-research-footing） | general-coder(sonnet-1) | scripts/selftest-research-budget.sh(新建) | selftest 自跑全 PASS | 15min | 1f/280l/15min(例外登记:15 用例原子交付) | 无 | - [parallel-group:依赖 S4-S6] | pending |
| S8 | [P5] 四门回归(selftest-plan-dispatch/dispatch/context-pressure/spec-baseline 全 rc0)（跑四 selftest 记录 rc） | 主进程(回归执行与结论回收) | 无改动只跑验证 | 四 rc=0 | 10min | 0f/0l/10min | 无 | - [parallel-group:依赖 S7] | pending |

### Phase 6: 部署实测(install --register-hooks+verify+部署位抽跑+hook链路真实验证)+合并收尾
- **Status:** pending
- **Started:** 
- **Executor:** 主进程(部署合并编排,§十一合并合约)
- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S9 | [P6] 部署实测+hook 链路验证+合并收尾(install --register-hooks/verify/部署位抽跑/真实阻断探针/merge --no-ff/worktree 清理)（install→verify→抽跑→探针→merge→复验→清理） | 主进程(部署合并编排,§十一合并合约) | 部署位+主仓 git 操作 | VC-4/VC-5/VC-8 证据 | 15min | 0f/0l/15min | 无 | - [parallel-group:依赖 S1-S8 全完成] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | Shell 顶部 set -euo pipefail; --dry-run 为安全默认; 退出码 0 成功/1 用户错误/2 环境错误/3 验证失败; shell 脚本不得依赖 Python/Node | /home/terry/.zcode/worktrees/3574/task-planner-skill/AGENTS.md:110 | 新门脚本 bash -n rc0 且顶部含 set -euo pipefail 且退出码语义合规(阻断=2/验证失败=1) | f521adfdaeac |  |  |  |  |
| SRC-2 | 子代理优先、专业的事交给专业执行体;持续优化长上下文下的数据流转、记录与压缩优化 | /home/terry/.zcode/worktrees/3574/task-planner-skill/CLAUDE.md:11 | 调研类 S-unit 执行体=子代理(非主进程) 且 主进程 Phase 调研有预算声明或豁免登记 | aa75c12ec0d5 |  |  |  |  |
| SRC-3 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-6 | CHANGELOG.md | agents-path | pending | 8bdf58a0adea |  |  |  |  |
| SRC-7 | CONTRIBUTING_zh.md | agents-path | pending | 6d2686cbc0e9 |  |  |  |  |
| SRC-8 | INSTALL_zh.md | agents-path | pending | ea44710eaf95 |  |  |  |  |
| SRC-9 | README_zh.md | agents-path | pending | b3aea93ca01b |  |  |  |  |
| SRC-10 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-11 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-12 | plans/INDEX.md | agents-path | pending | 083f5f5adf54 |  |  |  |  |
| SRC-13 | plans/task-research-budget-gate-20261205/findings.md | agents-path | pending | b231db99811d |  |  |  |  |
| SRC-14 | plans/task-research-budget-gate-20261205/knowledge-brief.md | agents-path | pending | c7589d1db52b |  |  |  |  |
| SRC-15 | plans/task-research-budget-gate-20261205/notepad-learnings.md | agents-path | pending | 539a29c6f9ae |  |  |  |  |
| SRC-16 | plans/task-research-budget-gate-20261205/plan-state.json | agents-path | pending | 69aed04b5185 |  |  |  |  |
| SRC-17 | plans/task-research-budget-gate-20261205/task_plan.md | agents-path | pending | ed2b3ae6d26b |  |  |  |  |
| SRC-18 | plans/task-research-budget-gate-20261205/verification.md | agents-path | pending | 8efcf5a4f28a |  |  |  |  |
| SRC-19 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-20 | skills/authority-ledger/scripts/authorityctl.py | agents-path | pending | 091ceca33e7c |  |  |  |  |
| SRC-21 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-22 | skills/task-discipline/references/critical-rules-discipline-part10.md | agents-path | pending | 887507e65c9f |  |  |  |  |
| SRC-23 | skills/task-planner/config.json | agents-path | pending | 0b21d7255335 |  |  |  |  |
| SRC-24 | skills/task-planner/install.sh | agents-path | pending | 47d417c72d79 |  |  |  |  |
| SRC-25 | skills/task-planner/lib/verify.sh | agents-path | pending | 7fd4db776511 |  |  |  |  |
| SRC-26 | skills/task-planner/references/critical-rules-part03.md | agents-path | pending | 76a3b663c6da |  |  |  |  |
| SRC-27 | skills/task-planner/references/critical-rules.md | agents-path | pending | 931d2968dd0b |  |  |  |  |
| SRC-28 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-29 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | 884fa0a2c9d4 |  |  |  |  |
| SRC-30 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | Shell 顶部 set -euo pipefail; --dry-run 为安全默认; 退出码 0 成功/1 用户错误/2 环境错误/3 验证失败 | /home/terry/.zcode/worktrees/3574/task-planner-skill/AGENTS.md:110 | bash -n rc=0 且 grep set.*-euo.*pipefail 命中≥1 且阻断 exit=2 且验证失败 exit=1 | f521adfdaeac | script-convention | bash -n <script> && grep -c set.*-euo.*pipefail <script> | all |  |
| SPEC-2 | 子代理优先、专业的事交给专业执行体;持续优化长上下文下的数据流转 | /home/terry/.zcode/worktrees/3574/task-planner-skill/CLAUDE.md:11 | 调研类 S-unit 执行体=子代理 且 主进程调研有预算声明或豁免登记(双阈值 scan≤3/read≤10) | aa75c12ec0d5 | delegation | bash scripts/check-research-budget.sh plan <task_plan.md> → rc0 | all |  |
| NA-3 | ref 类参考源,本任务不作为规范消费 | template | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-4 | ref 类参考源,本任务不作为规范消费 | template | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-5 | ref 类参考源,本任务不作为规范消费 | template | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-6 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-7 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-8 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-9 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-10 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-11 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-12 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-13 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-14 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-15 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-16 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-17 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-18 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-19 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-20 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-21 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-22 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-23 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-24 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-25 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-26 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-27 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-28 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-29 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |
| NA-30 | ref 类参考源,本任务不作为规范消费 | agents-path | ref 类参考源,本任务不作为规范消费 |  |  | n/a | S1-S9 | NA |

## Current Phase
Phase 1

## Next Step
▶ 现在做（未执行不得结束回合）：补齐 P1/B1「修改后验证留痕」（按计划内 note 留痕）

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
| isolation/worktree_path | tmp/worktrees/task-research-budget-gate-20261205 |
| branch | wt/task-research-budget-gate-20261205 |
| merge_back | merge --no-ff wt/task-research-budget-gate-20261205 后 remove+branch -d |

## 🔒 规范基线（Rule 51.15 — 全档位必填）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <SPEC-ID> | <约束原文> | <来源锚 path:line> | <上下界齐全的判定式，如 4s≤单镜≤12s> | <sha256 或 n/a(文本片段)> |
填写规则（全档位必填）：无候选写 `none-justified（理由）`，禁留空；区间型硬约束的双向判定式必须同时写上下界（如 `4s≤单镜≤12s`），禁单边；登记后任何放宽/删除须按 Rule 51.15 STOP→用户授权→Decisions Made 登记→重锁 attest。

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
