<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-tplsys-systematic-correction-20261127

- task_id: `task-tplsys-systematic-correction-20261127`
- 时间: created_at=2026-11-26T16:13:24Z / updated_at=2026-11-26T19:29:02Z

## Requirements
- 用户 2026-11-27 原话：/task-planner 基于以上审计结果 创建计划进行系统性的纠正
- 用户 2026-11-27 裁决：全面纠正（Recommended）——采纳 R2/R4，Rule 16/34.1/34.2/34.4/34.5/34.7/34.8/34.9 改为研究前置/审后落盘/用户授权并保留既有 35/39 验收句，同步 kit/advisor、check-complete、selftest；连同 R3/R5 与 INDEX 漂移一起纠正
- 禁止直接 merge/cherry-pick 3b8a0219（落后 244 提交且会回退 master JSON 模板体系）；在 master 现状上等价移植 R3/R5；修正 plans/INDEX.md 状态漂移；保留历史分支指针
- 每条纠正给出可复跑命令+真实输出+负控制；实施阶段 worktree 隔离；全量 selftest FAIL 集合不增、verify 无新增 FAIL、部署位逐文件 diff=0、合并回 master 后清理 worktree
- 机制零写死：用户级模板目录走开放路径/环境变量，不枚举项目名；换项目成立、与既有门互认、部署位形态实测（Rule 115/112.1 通用面三问）

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=25 must=3 ref=22 at=2026-11-26T18:03:31Z | spec-scan |  |
| FW-01 | deploy-waiver ~/.agents Only in skills/task-planner: .backup | VC6/evidence-vc6-agents.diff |  |
| FW-02 | deploy-waiver ~/.agents Files skills/task-planner/companion/agents/plan-writer.md and /home/terry/.agents/skills/task-planner/companion/agents/plan-writer.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-03 | deploy-waiver ~/.agents Files skills/task-planner/config.json and /home/terry/.agents/skills/task-planner/config.json differ | VC6/evidence-vc6-agents.diff |  |
| FW-04 | deploy-waiver ~/.agents Files skills/task-planner/docs/ARCHITECTURE.md and /home/terry/.agents/skills/task-planner/docs/ARCHITECTURE.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-05 | deploy-waiver ~/.agents Files skills/task-planner/install.log and /home/terry/.agents/skills/task-planner/install.log differ | VC6/evidence-vc6-agents.diff |  |
| FW-06 | deploy-waiver ~/.agents Files skills/task-planner/lib/install-companion.sh and /home/terry/.agents/skills/task-planner/lib/install-companion.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-07 | deploy-waiver ~/.agents Files skills/task-planner/README.md and /home/terry/.agents/skills/task-planner/README.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-08 | deploy-waiver ~/.agents Files skills/task-planner/references/critical-rules.md and /home/terry/.agents/skills/task-planner/references/critical-rules.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-09 | deploy-waiver ~/.agents Files skills/task-planner/references/plan-workflow-details.md and /home/terry/.agents/skills/task-planner/references/plan-workflow-details.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-10 | deploy-waiver ~/.agents Files skills/task-planner/references/worktree-isolation.md and /home/terry/.agents/skills/task-planner/references/worktree-isolation.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-11 | deploy-waiver ~/.agents Files skills/task-planner/scripts/check-complete.sh and /home/terry/.agents/skills/task-planner/scripts/check-complete.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-12 | deploy-waiver ~/.agents Only in skills/task-planner/scripts: check-lazy-refs.sh | VC6/evidence-vc6-agents.diff |  |
| FW-13 | deploy-waiver ~/.agents Files skills/task-planner/scripts/check-scope.sh and /home/terry/.agents/skills/task-planner/scripts/check-scope.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-14 | deploy-waiver ~/.agents Files skills/task-planner/scripts/check-template-type.sh and /home/terry/.agents/skills/task-planner/scripts/check-template-type.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-15 | deploy-waiver ~/.agents Only in skills/task-planner/scripts: check-worktree-required.sh | VC6/evidence-vc6-agents.diff |  |
| FW-16 | deploy-waiver ~/.agents Files skills/task-planner/scripts/init-session.sh and /home/terry/.agents/skills/task-planner/scripts/init-session.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-17 | deploy-waiver ~/.agents Only in /home/terry/.agents/skills/task-planner/scripts: plan-state.schema.json | VC6/evidence-vc6-agents.diff |  |
| FW-18 | deploy-waiver ~/.agents Files skills/task-planner/scripts/__pycache__/planctl.cpython-312.pyc and /home/terry/.agents/skills/task-planner/scripts/__pycache__/planctl.cpython-312.pyc differ | VC6/evidence-vc6-agents.diff |  |
| FW-19 | deploy-waiver ~/.agents Only in /home/terry/.agents/skills/task-planner/scripts/__pycache__: selftest-planctl.cpython-312.pyc | VC6/evidence-vc6-agents.diff |  |
| FW-20 | deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-deploy-all-skills.sh | VC6/evidence-vc6-agents.diff |  |
| FW-21 | deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-lazy-refs.sh | VC6/evidence-vc6-agents.diff |  |
| FW-22 | deploy-waiver ~/.agents Files skills/task-planner/scripts/selftest-registry.tsv and /home/terry/.agents/skills/task-planner/scripts/selftest-registry.tsv differ | VC6/evidence-vc6-agents.diff |  |
| FW-23 | deploy-waiver ~/.agents Files skills/task-planner/scripts/selftest-smart-merge.sh and /home/terry/.agents/skills/task-planner/scripts/selftest-smart-merge.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-24 | deploy-waiver ~/.agents Files skills/task-planner/scripts/selftest-template-sense.sh and /home/terry/.agents/skills/task-planner/scripts/selftest-template-sense.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-25 | deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-todoctl.sh | VC6/evidence-vc6-agents.diff |  |
| FW-26 | deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-worktree-required.sh | VC6/evidence-vc6-agents.diff |  |
| FW-27 | deploy-waiver ~/.agents Files skills/task-planner/scripts/smart-merge-back.sh and /home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh differ | VC6/evidence-vc6-agents.diff |  |
| FW-28 | deploy-waiver ~/.agents Only in skills/task-planner/scripts: todoctl.py | VC6/evidence-vc6-agents.diff |  |
| FW-29 | deploy-waiver ~/.agents Files skills/task-planner/SKILL.md and /home/terry/.agents/skills/task-planner/SKILL.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-30 | deploy-waiver ~/.agents Files skills/task-planner/templates/batch_report.md and /home/terry/.agents/skills/task-planner/templates/batch_report.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-31 | deploy-waiver ~/.agents Files skills/task-planner/templates/subagent_dispatch.md and /home/terry/.agents/skills/task-planner/templates/subagent_dispatch.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-32 | deploy-waiver ~/.agents Files skills/task-planner/templates/task_plan.md and /home/terry/.agents/skills/task-planner/templates/task_plan.md differ | VC6/evidence-vc6-agents.diff |  |
| FW-33 | deploy-waiver ~/.continue slot-missing：swap 阶段失败并已尝试回退，backup 保留；该位不在本计划部署范围 | smart-merge-back --deploy DEPLOY_DRIFT |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=25 must=3 ref=22 at=2026-11-26T18:03:31Z — spec-scan
- deploy-waiver ~/.agents Only in skills/task-planner: .backup — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/companion/agents/plan-writer.md and /home/terry/.agents/skills/task-planner/companion/agents/plan-writer.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/config.json and /home/terry/.agents/skills/task-planner/config.json differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/docs/ARCHITECTURE.md and /home/terry/.agents/skills/task-planner/docs/ARCHITECTURE.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/install.log and /home/terry/.agents/skills/task-planner/install.log differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/lib/install-companion.sh and /home/terry/.agents/skills/task-planner/lib/install-companion.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/README.md and /home/terry/.agents/skills/task-planner/README.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/references/critical-rules.md and /home/terry/.agents/skills/task-planner/references/critical-rules.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/references/plan-workflow-details.md and /home/terry/.agents/skills/task-planner/references/plan-workflow-details.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/references/worktree-isolation.md and /home/terry/.agents/skills/task-planner/references/worktree-isolation.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/check-complete.sh and /home/terry/.agents/skills/task-planner/scripts/check-complete.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in skills/task-planner/scripts: check-lazy-refs.sh — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/check-scope.sh and /home/terry/.agents/skills/task-planner/scripts/check-scope.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/check-template-type.sh and /home/terry/.agents/skills/task-planner/scripts/check-template-type.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in skills/task-planner/scripts: check-worktree-required.sh — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/init-session.sh and /home/terry/.agents/skills/task-planner/scripts/init-session.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in /home/terry/.agents/skills/task-planner/scripts: plan-state.schema.json — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/__pycache__/planctl.cpython-312.pyc and /home/terry/.agents/skills/task-planner/scripts/__pycache__/planctl.cpython-312.pyc differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in /home/terry/.agents/skills/task-planner/scripts/__pycache__: selftest-planctl.cpython-312.pyc — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-deploy-all-skills.sh — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-lazy-refs.sh — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/selftest-registry.tsv and /home/terry/.agents/skills/task-planner/scripts/selftest-registry.tsv differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/selftest-smart-merge.sh and /home/terry/.agents/skills/task-planner/scripts/selftest-smart-merge.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/selftest-template-sense.sh and /home/terry/.agents/skills/task-planner/scripts/selftest-template-sense.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-todoctl.sh — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in skills/task-planner/scripts: selftest-worktree-required.sh — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/scripts/smart-merge-back.sh and /home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Only in skills/task-planner/scripts: todoctl.py — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/SKILL.md and /home/terry/.agents/skills/task-planner/SKILL.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/templates/batch_report.md and /home/terry/.agents/skills/task-planner/templates/batch_report.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/templates/subagent_dispatch.md and /home/terry/.agents/skills/task-planner/templates/subagent_dispatch.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.agents Files skills/task-planner/templates/task_plan.md and /home/terry/.agents/skills/task-planner/templates/task_plan.md differ — VC6/evidence-vc6-agents.diff
- deploy-waiver ~/.continue slot-missing：swap 阶段失败并已尝试回退，backup 保留；该位不在本计划部署范围 — smart-merge-back --deploy DEPLOY_DRIFT

## Technical Decisions
| Decision | Rationale |
|---|---|
| [用户裁决 2026-11-27] 全面纠正：采纳 R2/R4，Rule 34.7 改为研究前置/审后落盘/用户授权，并同步门链与 selftest | 用户原话选择全面纠正（Recommended）；只做机制移植会继续留下策略缺口 |
| 禁止直接 merge/cherry-pick 3b8a0219；在 master 现状上等价移植 R3/R5 | 分支落后 master 244 提交；旧 init/check-template 会覆盖 master 的 JSON-first 路由与项目 JSON/MD 双形态白名单 |
| 实施阶段在 tmp/worktrees/task-tplsys-systematic-correction-20261127（分支 wt/...）基于 master 开发；计划创建阶段为纯文档，不开 worktree | 项目 §十一 实现类任务强制 worktree 隔离；避免并行会话互相污染 |
| 历史分支 wt/tplsys-upgrade-20261117 @ 3b8a0219 保留不删；plans/INDEX.md 由 sync-todos.sh --index 重生成，旧计划 Status 改 pending 并带 parked：未入 master 注记（禁手改 INDEX） | §八/既往裁决：未合并分支不得丢弃；INDEX 当前 complete ✓ 与计划正文「合并暂缓」漂移 |
| [template-select] 选 general 模板：本任务为技能源码/门链/计划元数据系统性纠正，非媒体或小说创作类；模板族不适用 | Rule 34 选型登记；避免被场景模板误路由 |
| legacy 计划 task-tplsys-upgrade-20261117 无 plan-state.json，以 task_plan.md 的 Status 源行为权威，显式豁免派生视图禁手改口径；INDEX 由 sync-todos.sh --index 生成，禁直接 Edit | critic C-3：INDEX 头部声明自动生成且 parse_status 不认 parked，手改必被覆盖 |
| R2/R4 本轮以文本规则+advisor/kit SOP+check-complete warn+selftest 断言承载；不新增机器门/hook（文本优先铁律），无调研回执落盘按 SOP 违规处理，机器门留后续独立任务 | critic I-1：全仓无调研回执机器门；用户本轮只授权纠正计划，新增门属范围扩张 |
| 部署对账范围=installer 管理四位 + ~/.agents/skills/task-planner 第五份实体位；第五份 diff 非零时须由 planctl add --section findings 逐文件登记 deploy-waiver（登记格式见 S10），未逐文件登记视为漂移未处置 | critic I-3：AGENTS.md §2 列五位，install.sh 只管四位，漏检会造成端点旧版 |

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
