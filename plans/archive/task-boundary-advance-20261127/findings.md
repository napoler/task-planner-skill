<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-boundary-advance-20261127

- task_id: `task-boundary-advance-20261127`
- 时间: created_at=2026-11-26T19:54:14Z / updated_at=2026-11-26T21:05:32Z

## Requirements
- 范围边界机器门：plan-state.json 新增 scope_boundary 结构化字段（enabled/include/exclude），planctl scope-set/scope-extend 唯一写入口，extend 须 --reason 且登记用户批准（来源：用户指令①任务A被无限拓展须明确划定边界确保可控）
- check-scope.sh PreToolUse 追加范围比对段：活跃计划 enabled 且写目标不匹配 include/命中 exclude 时拦截（[scope-boundary] BLOCKED），plans/ 簿记与计划文件豁免，存量计划无字段仅 WARN 放行（来源：用户指令①+调研缺口②无写路径比对门）
- 两段式推进链闭环：smart-merge-back.sh 合并成功后自动写 isolation.merge_back=merged(sha) 并对两段式声明计划登记 stage-2 pending（plan-state tag + .tags-index.json followup-of）+ stdout [stage2-pending] 指令行（来源：用户指令②+调研断点A4）
- check-complete.sh 新增 STAGE-ADVANCE GATE（fail-closed）：声明两段式 && merged && 无 -rc 计划 && 无 N/A/waiver 豁免 → exit 1 阻断会话完成（来源：用户指令②真正的自动两段而非流于表面）
- SessionStart 扫描未消费 followup-of:* 注入 [stage2-pending] 续推提示块（跨会话兜底），不引入 CronCreate（来源：裁决推进载体=门禁+扫描）
- Comet 蒸馏：真实抓取官网4页（continuation-and-checkpoints/safety-and-recovery/decision-ownership/artifacts-and-state）+本地 comet 技能族补漏，蒸馏清单带来源锚落盘 findings 禁脑补；Eval/Supervisor/自进化仅登记 backlog（来源：用户指令借鉴Comet蒸馏）
- 新条款两条（范围边界契约/两段式推进机器门，编号按盘上最大号顺延）+selftest-scope-boundary.sh+selftest-stage-advance.sh（TC正负例+mutation）+selftest-registry.tsv 登记+examples/scope-boundary 与 examples/stage-advance 两份 review.md 实物（来源：落地范式=Rule117样板）
- 回归 FAIL 集合==既有基线（11-26 记录 112/114 FAIL=2）零新增 + lib/verify.sh 0 fail + 变异复演（删新门段→对应 selftest 必 FAIL）+ 部署四位 diff=0（~/.agents 第五位逐文件 waiver）+ 合并回 master + worktree 清理（来源：项目闭环SOP+宪法§11）
- task-planner 获得两台机器门：①范围边界门使任务A不被无限拓展（越界写入被拦截、扩张须授权登记）②两段式自动推进链使阶段1合并后自动进入阶段2深挖（事件→登记→消费→门禁四环咬合），并以 Comet 阶段守卫/断点续推为对标蒸馏落地

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=3 ref=24 at=2026-11-26T19:57:03Z | spec-scan |  |
| DC-1 | 偏移判定=ALIGNED：执行与用户三原话（边界门/两段自动推进/Comet蒸馏）一致；worktree 仅 M skills/task-planner/scripts/planctl.py(+47,-4,scope_boundary)在 scope 内，comet-distillation-draft.md 含4官网URL锚无脑补，未触碰部署位/其他技能/todo.json/tplsys | user-session-log.md #1-#3; task_plan.md R1-R9/VC1-VC8; git status main=dirty-untracked-only; worktree M planctl.py diff-stat 47+/4-; comet-distillation-draft.md:9-12,39-44 | drift, aligned |
| FIN-DEPLOY | 部署对账收口：四位（.zcode/.claude/opencode/.cursor）脚本/条款/schema 全 diff=0（SKILL.md 薄壳差异为设计使然）；第五位 .agents 12 文件同步后复账 diff=0；verify 27/4==11-25/26 连续基线零新增（hardcoded 标记面=存量文件既有宿主路径引用，本次触及文件零新增） | cmp 12 文件×5 位实测; verify.sh 输出; grep /home/ 逐文件 | deploy |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 边界四缺口坐实：①创建时无强制范围边界字段 ②执行中无写路径比对机器门 ③行为级拓展无机器判据 ④越界后无回滚闭环；既有 scope 类字段均为派发/扫描语义且无 hook 消费 — critical-rules.md Rule94/88/74.7 散文层；check-scope.sh:1-240；planctl.py OBJECT_FIELD_SPECS
- 两段式契约已存在（SKILL.md:43/190 D5 四要素）但全链零消费者：merge-back 不写 isolation.merge_back（B16 悬空）、check-complete 只校验不推进、SessionStart 不扫 pending、无会话外拉起 — smart-merge-back.sh 头注；check-complete.sh:1199-1225,2324-2488；SKILL.md:43/190
- 落地范式样板=Rule117+todoctl+selftest-todoctl(TC正负例+mutation)+registry+examples 实物+install→verify→--deploy 部署链；config.json additionalProperties:false 加字段须 properties 声明 — critical-rules.md:330-356；selftest-todoctl.sh TC-01..19；todoctl.py:1-120
- Comet=Agent Skill Harness v0.5.4：跨阶段写入自动拦截/关键确认点绝不跳过/状态随时可恢复；guard 推进 .comet.yaml 与 next 衔接(auto|manual|done)分离；决策点清单+阻塞协议；resume-probe 断点续推 — https://docs.comet.rpamis.com/zh/home（web_reader 实抓）；本地 comet-classic/open/build/verify SKILL 精读
- tplsys 哈希告警取证=良性：.plan-attestation 02:09 锁定后 02:46 render（P4→in_progress）刷新派生视图致哈希漂移，无 task_plan 备份可逐块 diff，后续校验已按新哈希通过 — plans/task-tplsys.../..plan-attestation 与 .history/ 快照链 02:07-02:46
- Comet 蒸馏清单已落盘 comet-distillation-draft.md（16118B/73 行/17 处官网锚）：4 页主目标全 200（continuation-and-checkpoints 5325B、safety-and-recovery 9137B、decision-ownership 6693B、artifacts-and-state 5383B）+补抓 auto-transition/decision-points/comet-guard/resume-probe/comet-state 均 200；四类机制锚齐：①safety-and-recovery.md#阶段感知的文件变更拦截机制+comet-guard.md#基本形式 ②auto-transition.md#阶段推进-vs-自动衔接（NEXT auto|manual|done）③decision-ownership.md#三类信息与其处理边界+decision-points.md#停顿点全景速查 ④resume-probe.md#探测返回值的语义与后续调度（四态 auto_resume|ask_user|out_of_scope|none）；边界门采纳 check/apply 分离+阶段矩阵+失败不得绕过；推进门采纳只读探针注入+歧义 ask_user+未知结果先核现场，不自动建计划不切分支 — plans/task-boundary-advance-20261127/comet-distillation-draft.md（主进程 Read 复核通过）
- [spec-scan] n=27 must=3 ref=24 at=2026-11-26T19:57:03Z — spec-scan
- 偏移判定=ALIGNED：执行与用户三原话（边界门/两段自动推进/Comet蒸馏）一致；worktree 仅 M skills/task-planner/scripts/planctl.py(+47,-4,scope_boundary)在 scope 内，comet-distillation-draft.md 含4官网URL锚无脑补，未触碰部署位/其他技能/todo.json/tplsys — user-session-log.md #1-#3; task_plan.md R1-R9/VC1-VC8; git status main=dirty-untracked-only; worktree M planctl.py diff-stat 47+/4-; comet-distillation-draft.md:9-12,39-44
- 部署对账收口：四位（.zcode/.claude/opencode/.cursor）脚本/条款/schema 全 diff=0（SKILL.md 薄壳差异为设计使然）；第五位 .agents 12 文件同步后复账 diff=0；verify 27/4==11-25/26 连续基线零新增（hardcoded 标记面=存量文件既有宿主路径引用，本次触及文件零新增） — cmp 12 文件×5 位实测; verify.sh 输出; grep /home/ 逐文件

## Technical Decisions
| Decision | Rationale |
|---|---|
| [template-select] 选 general 标准模板：本任务为技能源码机器门实现（范围边界门+两段式推进门），以 Comet 阶段守卫/断点续推为对标，非媒体/小说/调研类场景，模板族不适用；新子命令 scope-set/scope-extend 不改既有子命令行为 | Rule 34 选型登记+档位一致性门豁免 |
| 推进载体=门禁+SessionStart 扫描（无 CronCreate 主动拉起）；D5 同轮推进由 STAGE-ADVANCE GATE fail-closed 强制 | 链路最短无外部依赖；cron 属宪法§十二兜底通道，真实需求出现再启用 |
| 边界门档位=fail-closed 新计划强制+存量 WARN 兼容（无字段→WARN 放行） | 对齐 Rule113.10 存量兼容判例不瘫痪存量；fail-closed 防重蹈 SOFT_ONLY 判例 |
| 单任务单计划+核心对标蒸馏（Eval/Supervisor/自进化仅登记 backlog） | 文件面重叠单 worktree 避互踩；backlog 登记满足借鉴诉求不扩范围 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- （本任务暂无资源引用）

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
