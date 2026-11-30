<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-residual-fix-20261201

- task_id: `task-residual-fix-20261201`
- 时间: created_at=2026-11-30T16:21:46Z / updated_at=2026-11-30T18:57:20Z

## Requirements
- 继续以上发现的遗留风险 必须进行纠正
- 遗留①4 条文档/注释 MINOR（97.10.3 未枚举结构化正则、A8 名词表少 端点/SDK/协议、check-complete 全角括号、既有注释措辞）
- 遗留②三门 *_SKIP=1 开关无机器审计
- 遗留③legacy cutoff 前计划无法强制扫描（决策门/调研门缺 FORCE_PLANS）
- 遗留④TOP0 区块与 121.6 冲突仲裁口径宽窄不一
- 遗留⑤仓库根 AGENTS.md 仍写 Rules 1-120 滞后
- 遗留⑥部署薄壳 SKILL.md 由 install-stub.sh 硬编码模板生成，不含 TOP0 段

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-30T16:25:33Z | spec-scan |  |
| F-1 | 审查 R1 REJECTED（0B/1M/1m）：M1 FORCE_PLANS/SKIP WARN 未写入 97.8.5/97.9.3/97.10.4 消费面（含 SKIP 优先于 FORCE 的优先级未文档化）；m1 薄壳模板 TOP0 注入后多一空行。其余 6 类纠正经其实跑确认（SKIP 两态区分、FORCE 仅作用 legacy、新计划行为不变、121.6↔TOP0 同口径、AGENTS 1-121、5 薄壳 TOP0<引擎、文档-实现一致）。 |  |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=27 must=2 ref=25 at=2026-11-30T16:25:33Z — spec-scan
- 审查 R1 REJECTED（0B/1M/1m）：M1 FORCE_PLANS/SKIP WARN 未写入 97.8.5/97.9.3/97.10.4 消费面（含 SKIP 优先于 FORCE 的优先级未文档化）；m1 薄壳模板 TOP0 注入后多一空行。其余 6 类纠正经其实跑确认（SKIP 两态区分、FORCE 仅作用 legacy、新计划行为不变、121.6↔TOP0 同口径、AGENTS 1-121、5 薄壳 TOP0<引擎、文档-实现一致）。

## Technical Decisions
| Decision | Rationale |
|---|---|
| [tier-upgrade] 运行 18 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | 用户 2026-11-24/25 裁决：软阈值15min须联合步骤门(phase complete/findings/delegations) 或 硬阈值45min兜底，零主观判断 |
| 2026-12-01 系统性审计+两步走：Stage-1 止血仅在 worktree wt/task-stage1-stopgap-20261201 执行（不合并/不部署）；授权依据=用户 #1 原话『解决当前项目中的问题…依旧坚持两步解决…先止血 后进行深度解决…主动使用拆分会话』 | 用户要求系统性解决且先止血；保护区修改以隔离 worktree 降低风险，合并/部署待显式确认 |
| Stage-1 三路 executor 在同一 worktree 并行时，S3 的 install/uninstall 改动被并行代理 git reset 回滚；已令其仅重做两文件并禁止 git reset/checkout/stash/clean | 复现了『拆东墙补西墙』的并发版本：同工作区并行未隔离 git 状态；后续深度轨道须独立 worktree |
| Stage-1 worktree 完成并通过定向验收：doc-paths 3/3、registry 5/5、rule121 17/17、plan-audit-gate 24/24、verify-io 6/6；check-complete 隔离 rc=0；verify 35/5 仅 HOME 部署 stub drift（T2，待部署对账）；全量 run-selftests --fresh 后台运行中 | 先止血子集已可复核；合并/部署待用户显式授权，避免源仓已改而部署位未生效 |
| 全量 run-selftests --fresh 在 Stage-1 worktree 结果 129/129 PASS、0 FAIL、run=129 reused=0；与 master 基线一致，零新增 FAIL | 合并前证据：残留下 R2-R7 + Stage-1 止血未引入回归 |
| 他会话并行写入 plans/task-canon-lock-option-legality-20261201/plan-state.json 与 .history 属本任务范围外的外部变更，按 authorized 登记不处置 | 该目录属另一会话在途计划（02:15 持续写入），非本任务改动；本任务 diff 仅含 skills/ 与 AGENTS.md（见 merge 76112d11） |
| 用户 2026-12-01 指令『合并』：已将 wt/task-stage1-stopgap-20261201（含 residual R2-R7 + Stage-1 止血）merge --no-ff 到 master，merge commit 0c30d960；未部署，VC-7（部署位 TOP0/verify 40/0）仍 pending | 用户显式授权合并；按字面只合并不部署，运行环境仍为旧版直到部署 |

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
