<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-compliance-audit-20261129

- task_id: `task-skill-compliance-audit-20261129`
- 时间: created_at=2026-11-28T22:18:33Z / updated_at=2026-11-28T22:47:55Z

## Requirements
- 使用 skill-fix 技能对当前项目 skills/ 下各技能做合规性审核（用户确认范围=22 核心 + 11 review-library，共 33 技能）
- 对存在的问题给出详尽解决方案（逐缺陷：证据/根因/风险/改法/复验命令/回滚）
- 只读审计：本轮不修改任何 skill 文件、不部署、不删除 .backup
- 五个部署位（~/.zcode ~/.claude ~/.config/opencode ~/.cursor ~/.agents）纳入只读一致性对账
- 在途计划 task-skill-step-followup-20261129 挂起保留，本轮不动（用户裁决）
- 历史审计 38 条缺陷（11-27 的 28 条 + 11-28 的 10 条）逐条复验状态，不许以旧结论代替现状

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- S87 入口超 10000B 共 8 个：task-planner 28696 / alignment-review 13424 / verification-gate 13040 / plan-resume 11874 / task-discipline 11210 / plan-template-kit 10737 / plan-template-advisor 10646 / progress-tracker 10189 — wc -c skills/*/SKILL.md skills/task-planner/review-library/*/SKILL.md
- S92 子文档超 30000B 共 6 个：task-discipline/critical-rules-discipline 286587（67 条规则）/ task-dispatch/critical-rules-dispatch 109238 / task-planner/critical-rules 104891 / plan-workflow-details 53187 / plan-template-kit/template-mapping 33559 / plan-research-router/critical-rules-research 30499 — find skills -path */references/*.md -size +29k -printf %s\\t%p
- skills/task-planner/.backup=138MB/24 份，四部署位同 138MB；install-stub.sh:347,349-350 rsync 排除表无 .backup/.git/install.log — du -sh .backup x5; sed -n 346-350p lib/install-stub.sh
- Rule 120 注册表 22 行；11 个 review 技能已有四锚块但未入注册表，门不覆盖（followup 计划 R1-R2 未执行） — wc -l config/step-baseline-registry.tsv; grep -l 交付前必要步骤 双组 22/11
- 历史缺陷存量：11-27 28 条（P0x3/P1x12/P2x13）、11-28 10 条（P0x3/P1x4/P2x3），绝大多数未决；已知基线 FAIL=execution-stability，verify 预存 29 pass/2 fail(hooks) — plans/task-skill-audit-remaining-20261127/audit-report.md; plans/task-skill-defect-audit-20261128/research/final-defect-report.md
- skill-fix 标准阈值来自其 config.json：entry_budget_bytes=10000、subdoc_budget_bytes=30000；硬门 G18/G20/G21/G24-G33 要求专项审计表，未产出=报告不完整 — /home/terry/.zcode/skills/skill-fix/config.json:30-31; references/audit-workflow-details.md
- 并发变更：06:14 他会话合并 wt/task-skill-step-followup-20261129（21fd6445），registry 22->33 行、review 11 技能各 +11 行、critical-rules +349B；RF4 的 review 注册表缺口已被关闭，本轮以 21fd6445 为基线 — git log --oneline -3; git show --stat HEAD; grep -vc ^# config/step-baseline-registry.tsv = 33
- 仓库自带 check-lazy-refs.sh 当前 rc=1：106 pass / 28 fail，28 条全部集中在 skills/task-planner/SKILL.md（L2/L4 指针缺 触发： token） — bash skills/task-planner/scripts/check-lazy-refs.sh --root /mnt/data/dev/task-planner-skill
- review 族 11 技能 50 卡（14P0/25P1/11P2）：P0=S87 3 例+Rule120 断链 11 例；P1=无 S89 三联/无 S86 模板/S82 判定项缺处置 — sem-review.md
- tools 族 10 技能 8 卡：TOOL-01 progress-tracker S87=10189B P0；TOOL-02 ledger 缺脚本入口 P1；TOOL-04 模板缺触发 P1；其余 P2 — sem-tools.md
- discipline 族 9 卡：DISC-02/03、DISP-01 P0（S92 286KB/109KB + S87 11210B）；P1=S90 wiring/S88 45 候选/S89 三联/S82 颗粒度 — sem-discipline.md
- plan 族 8 卡：PLAN-01..05 P0（3 入口+2 子文档超限）；P1=S88/S89 抽样、S86 模板缺、S91/S82 门弱 — sem-plan.md
- followup 计划已归档至 plans/archive/task-skill-step-followup-20261129（task_plan sha=76883808…）；工作树已清理；registry 33 行与常量库已进 master — ls plans/archive/task-skill-step-followup-20261129; sha256sum
- core 组 7 卡（2P0/3P1/2P2）：CORE-01 S87 28696B+CORE-02 三文件 S92；CORE-06 为 detector T4 误报（正文强调禁手工 Edit）；CORE-07 含 register-hooks-cj.ts RMW 无锁（P1→主进程复核降 P2） — sem-core 子代理回复（文件首轮未落盘，已要求补写）

## Technical Decisions
| Decision | Rationale |
|---|---|
| 审计范围=33 技能（22 核心+11 review-library） | 用户 2026-11-29 选择 |
| 交付形态=报告+详尽修复方案，本轮不改 skill 文件 | 用户选择；skill 属保护区 |
| 五部署位纳入只读对账 | 用户选择；已验证 .backup 138MB 被复制 |
| 在途计划 task-skill-step-followup-20261129 挂起不动 | 用户选择；其 TAMPERED 提示已报告 |
| 基线随并发合并切换：HEAD bf6dd3d8 -> 21fd6445（06:14 他会话合并 wt/task-skill-step-followup-20261129），审计以新 HEAD 为基线；VC-9 改为冻结本轮观测点 sha | 并发会话落地 followup P2/P3，registry 已 33 行；不修改用户既有裁决，只更新观测基线 |
| followup 计划被并发会话完成并归档（plans/archive/），本轮未参与；VC-9 观测点切换到归档路径 sha=76883808 | 并发会话在 06:14-07:00 完成 P2/P3/归档；用户裁决的本轮不动已由我遵守 |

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
