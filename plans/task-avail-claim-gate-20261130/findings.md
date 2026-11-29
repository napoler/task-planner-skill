<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-avail-claim-gate-20261130

- task_id: `task-avail-claim-gate-20261130`
- 时间: created_at=2026-11-29T23:14:58Z / updated_at=2026-11-29T23:51:51Z

## Requirements
- 根治「无接口/工具调用证据就断言不可用」：sess_9a35ee07 判例=本会话 IAB attach 失败(browser guest not attached / webview not ready)被表述为「浏览器不可用」，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」
- 通用机制非单点补丁：Rule 35(task-v076 能力否定三关)与 Rule 97(task-lazy-escalation 不可用判词证据门)已各做过一次纯文本治理且均复发，本次必须落机器消费面；机制零写死渠道/目录/域名
- 不新增 hook 事件（用户既往裁决）：只在现有 Stop/PostToolUse/UserPromptSubmit 脚本体内扩展
- config.json 键数不动（当前 55，含已授权的 align_anchor_enforce/step_baseline_enforce），门档位用环境变量
- 纠正消费：同一轴用户纠正≥2 次必须强制复述差异并登记修订（Rule 98/context-corrector 现自声明零机器守卫）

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

## Technical Decisions
| Decision | Rationale |
|---|---|
| 复用 evidence_faces 段承载探测记录（face=availability），不新增 plan-state section | 该段已有 render 面(planctl.py:2196-2201)但零门消费=死段；复用即把死段激活，零 schema 迁移、零存量兼容成本 |
| 不新增 hook 事件，只在 check-complete(Stop)/PostToolUse 既有脚本体内扩展 | 用户既往裁决不新增 hook；hook 注册在 register-hooks-cj.ts 与 install-stub.sh 双源，新增事件=四面同改漂移风险 |
| 断言证据必须带 scope=session｜global；session 级失败不得写全局不可用判词 | 事故真实形态=本会话 IAB attach 失败被表述成浏览器不可用，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」 |
| 门默认只扫执行记录面（progress/delivery-summary/reports），不扫 task_plan/findings/verification 规格面；AVAIL_GATE_SCAN_SPEC=1 可扩 | 实测假阳性 15 处：R/Goal/VC 文本本身在描述「无证据断言不可用」这一问题，被当成现实断言。规格面≠对现实的陈述 |
| 终验门链接受 1 项已知残余（git-baseline 自写快照），不降 enforce 档位换绿 | verification-gate 反作弊 #10 禁降级 enforce 开关凑通过；dispose 三类 state 对该形态均不可满足，属框架缺陷而非本任务产物缺陷 |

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
