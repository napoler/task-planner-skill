<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-avail-claim-gate-20261130

- task_id: `task-avail-claim-gate-20261130`
- 时间: created_at=2026-11-29T23:14:58Z / updated_at=2026-11-30T06:22:20Z

## Requirements
- 根治「无接口/工具调用证据就断言不可用」：sess_9a35ee07 判例=本会话 IAB attach 失败(browser guest not attached / webview not ready)被表述为「浏览器不可用」，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」
- 通用机制非单点补丁：Rule 35(task-v076 能力否定三关)与 Rule 97(task-lazy-escalation 不可用判词证据门)已各做过一次纯文本治理且均复发，本次必须落机器消费面；机制零写死渠道/目录/域名
- 不新增 hook 事件（用户既往裁决）：只在现有 Stop/PostToolUse/UserPromptSubmit 脚本体内扩展
- config.json 键数不动（当前 55，含已授权的 align_anchor_enforce/step_baseline_enforce），门档位用环境变量
- 纠正消费：同一轴用户纠正≥2 次必须强制复述差异并登记修订（Rule 98/context-corrector 现自声明零机器守卫）
- 消除终验自扰：git-baseline 对「机器生成状态快照值抖动」（.spec-final.json 的 at 时间戳）无法处置，导致门把自己的产物判成未决项
- 把聊天回复面纳入覆盖：Stop 载荷含模型回复文本，可在既有 Stop 脚本体内扫「回复里的不可用断言」，不再只声明为能力边界

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- Rule 97 证据门文本在位且已部署，但判定面=LLM 行为+静态 selftest；selftest-anti-deferral.sh AD-03 仅 grep 词面 — skills/task-discipline/references/critical-rules-discipline-part10.md:12,17; skills/task-planner/scripts/selftest-anti-deferral.sh:24-52; ~/.zcode/skills/task-discipline/references/critical-rules-discipline-part10.md:12
- 同类治理已做过 2 次纯文本：Rule 35(task-v076 能力否定三关)、Rule 97(task-lazy-escalation) — plans/archive/task-v076-conclusion-discipline/verification.md:49; plans/task-lazy-escalation-20261102/verification.md:73-78
- 126 个 selftest 中 70 个含 mktemp 夹具，其余约 56 个为纯静态文本断言 — grep -l mktemp skills/task-planner/scripts/selftest-*.sh | wc -l = 70; ls selftest-*.sh | wc -l = 126
- 平台日志 zcode-YYYY-MM-DD.jsonl 含 tool.call.started + sessionId + toolName，可作会话级工具调用存在性证据源（不含命令正文） — ~/.zcode/cli/log/zcode-2026-11-30.jsonl 抽样 tool.call.started 行
- 词表门在规格面会产生大面积假阳性（本任务自测 15 处，均为需求/VC 描述），收窄到执行记录面后降为 0 — check-availability-claims.sh 对 plans/task-avail-claim-gate-20261130 的 FORCE 实跑；收窄后重跑 PASS(no-claim)
- 真实 Stop 事件首次探针结果 key=none len=0（文件 mtime 09:45:10，部署后首轮）——但当前 probe 格式无法区分「stdin 空」与「有 JSON 但候选键未命中」，需扩 probe（stdin 字节数+顶层键名+shape）后复测 — plans/task-avail-claim-gate-20261130/.stop-payload-probe; ls --time-style=full-iso
- Stop 载荷形态实测有两态：一例 stdin=0（平台未喂数据），一例 stdin=86 且 keys=cwd,last_assistant_message,session_id → 回复面可覆盖，且 cwd 在载荷里可直接用于计划解析（但两例来源为子代理/测试进程，需主会话 Stop 复核） — /tmp/task-planner-stop-probe/sess_subagent_agent_*.probe（stdin=0 与 stdin=86 两例）；平台 bundle zcode.cjs Stop 分支构造 last_assistant_message/stop_hook_active
- 主会话 Stop 实证（硬化版探针）：stdin=92 keys=cwd,last_assistant_message,session_id key=last_assistant_message len=33 → 回复面可达，且 cwd 在载荷里可直接解析计划（无需依赖进程 cwd） — /tmp/task-planner-stop-probe/sess_04443e8e-c017-4a53-810e-20a1a3b04963.probe（10:26 写入）
- 六轮审查后判定：散文作用域推断不可闭合（globally/全局/整体上/对所有通道/systemwide/all channels/换行断词 无限枚举）；结构化声明（[avail:<id>] / [avail:<id>|session]）把它收敛为一条可证明规则，同时删除 429 词族 — 第六次审查报告（14 种绕过写法清单）+ 重构后自验（a/b/c/d 四例 + grep 符号=0）

## Technical Decisions
| Decision | Rationale |
|---|---|
| 复用 evidence_faces 段承载探测记录（face=availability），不新增 plan-state section | 该段已有 render 面(planctl.py:2196-2201)但零门消费=死段；复用即把死段激活，零 schema 迁移、零存量兼容成本 |
| 不新增 hook 事件，只在 check-complete(Stop)/PostToolUse 既有脚本体内扩展 | 用户既往裁决不新增 hook；hook 注册在 register-hooks-cj.ts 与 install-stub.sh 双源，新增事件=四面同改漂移风险 |
| 断言证据必须带 scope=session｜global；session 级失败不得写全局不可用判词 | 事故真实形态=本会话 IAB attach 失败被表述成浏览器不可用，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」 |
| 门默认只扫执行记录面（progress/delivery-summary/reports），不扫 task_plan/findings/verification 规格面；AVAIL_GATE_SCAN_SPEC=1 可扩 | 实测假阳性 15 处：R/Goal/VC 文本本身在描述「无证据断言不可用」这一问题，被当成现实断言。规格面≠对现实的陈述 |
| 终验门链接受 1 项已知残余（git-baseline 自写快照），不降 enforce 档位换绿 | verification-gate 反作弊 #10 禁降级 enforce 开关凑通过；dispose 三类 state 对该形态均不可满足，属框架缺陷而非本任务产物缺陷 |
| 用户 2026-11-30 答复「1 2」= 两件残余都处理；R6 用新增 volatile 处置状态（键集相同才放行），R7 用 Stop 回复面扫描（warn 不阻断 + payload 字段探针） | R6 不新增状态就等于允许永久未决；R7 若只声明边界，正是本次要根治的「声明了但没执行」 |
| git-baseline 排除面扩展为「框架生成物」：.history/**（planctl 裁旧）、.spec-final.json/.spec-baseline.json（门自写）、plans/INDEX.md（索引重生成）；禁止整目录排除 | 实测 unresolved=9 全部是框架自产物（历史裁旧=删除属设计行为、索引全量重生成、基线门写时间戳）；与脚本 :193 既有自我排除注释同一原则。粒度控制=仅这几类，真产物改动仍拦（负控制证明） |
| 终验基线采用 checkpoint 再锚（documented 机制），不靠 snapshot --force 抹差异；.spec-final/.history/INDEX 已入排除面 | B9 流程=snapshot→work→diff→dispose/checkpoint；checkpoint 只把后续改动纳入 diff，前段改动以 checkpoint 锚记录，不掩盖 |
| 回复面覆盖在字段名实证前只按 warn 使用，不写进「已覆盖」结论；若实测 stdin 为空则改为 transcript 路线并如实降级 R7 | Stop 载荷字段名不可假设——本次「1 2」正是不接受「声明了但没证据」；先用探针实证再定案 |
| CR REJECTED 后不写 CR APPROVED、不交付；按审查清单修复并通过二次审查后才收口 | verification-gate 反作弊 #10 与 Rule 42.7 语义：门自身缺陷必须另立修复并披露；带 BLOCKER 交付=证据不实 |
| 第三轮修复后再送第三次审查；不设「审查通过」以外的收口路径 | 前两轮都以「子代理自报 + 我抽查」为验收，仍被审查员用可复现反例打回；本轮改为按反例族逐条自证并接受第三轮审查 |
| 作用域判定从「散文推断」改为「结构化声明」：锚语法 [avail:<id>]（全局，默认）/ [avail:<id>｜session]（会话级）；删除 SESSION_SCOPED_WORDS、EXPLICIT_GLOBAL_WORDS、散文继承逻辑；并从 AUTH_WORDS 移除 429/限流 | 六轮审查证明自然语言作用域推断不可闭合（globally/全局/整体上/对所有通道/systemwide/all channels/换行拆词…无限枚举）；结构化后判据收敛为一条可证明规则：全局断言必须持 global 记录。代价是写作者需给会话级断言加 ｜session |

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
