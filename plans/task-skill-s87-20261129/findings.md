<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-s87-20261129

- task_id: `task-skill-s87-20261129`
- 时间: created_at=2026-11-29T03:35:38Z / updated_at=2026-11-29T16:49:32Z

## Requirements
- S87 入口瘦身：skills/task-planner/SKILL.md 压到 ≤9500B，被断言正文迁 plan-workflow-part*.md（禁全文副本），断言目标改 rules-lookup，全量 selftest FAIL ⊆ 基线，--no-ff 合回 master，不部署不 push
- 必须 worktree 隔离 wt/task-skill-s87-20261129，编辑前 cd 进 worktree
- 禁止 SKILL.full.md / *.full.md；内容只入 references/plan-workflow-part*.md
- 不动 templates/**、lib/init-session.sh、其他技能 SKILL.md
- 入口保留：frontmatter / P0 摘要 / 定位 P0 入口派生视图纪律 / 卫星路由表 / 交付前五步 / References 带触发
- 断言迁移：被迁出的断言目标改 rules-lookup.sh path plan-workflow-details，逐批跑相关测试

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 基线 run-selftests --fresh：125/125 全 PASS（per-script rc=0），FAIL 集为空；summary 行因 TMPDIR 未建致 guard 误计，已用逐脚本 rc 复核 — /tmp/s87/baseline.log
- 入口断言面：从 selftest grep 行提取 123 条命中 pattern；结构锚=四对齐锚+四步基线锚+纪元 1-120 计数+12 卫星行+Rule 62 唯一 — /tmp/s87/patterns-hit.txt
- b23b8ac4^ 的历史 plan-workflow-details.md(41KB) 含 7 个丢段：complaint-a/b、critical-rules-summary-a、planctl-json-examples、planctl-four-piece、script-index、references-table；当前 SKILL 指针全部悬空 — git show b23b8ac4^:skills/task-planner/references/plan-workflow-details.md
- 入口终稿 9488B；fixture 上 check-lazy-refs 29 pass/0 fail rc=0；part04 21215B 含全部回迁段 — /tmp/s87/skill-final.md,/tmp/s87/part04.md
- 部署位 SKILL.md 是平台薄壳（3-4.6KB），install.sh 经 rsync -a --delete 同步 references/scripts/templates/config 后按平台生成薄壳；S87 的 part04 与索引更新需随此链落到各位 — Read install.sh:130-141 + lib/install-stub.sh:325-383 + 五位实测 SKILL.md 体积（3096/3388/4507/4634B）与 part04 均缺失
- smart-merge-back.sh --deploy 绑定 worktree 在册检查（V1），本次 worktree 已删除不可复用；改走 install.sh 默认链（含备份 + verify） — Read smart-merge-back.sh:186-214 + git worktree list 仅主仓

## Technical Decisions
| Decision | Rationale |
|---|---|
| 入口只留必须面；定位/投诉/CR 摘要/planctl 细节迁入新 plan-workflow-part04.md | 用户硬约束 ≤9500B + 禁全文副本；part04 是既有分卷装配链的合法落点 |
| 恢复 2026-11-28 拆分时丢失的 7 个正文段（complaint/critical-rules-summary/planctl-four-piece/script-index/references-table/planctl-json-examples）入 part04 | SKILL.md 指针当前全部悬空；git 历史 b23b8ac4^ 可取证；回迁不产生副本 |
| 计划循环锚面保留于入口（含被断言 token），细节与命令移 part；被迁出的断言改 rules-lookup 装配入口 | 用户 R5/R6；减少断链面 |
| 按 install.sh 默认链部署 S87 成果到全部探测位（含 .agents），带备份；不 push | 用户 2026-11-30 新指令「部署」覆盖原任务书「不部署」；detect-tools.sh 六位探测含 agents，属显式授权范围 |
| 提交范围=本任务簿记（S87 计划目录 6 文件 + plans/INDEX.md）；其他任务在途变更与新 .history/ 运行态不提交、不删除 | 用户 /git-commit-push 授权提交本次修改；宪法写入最小化 + 不捎带他任务（历史 git add plans/ 盲扫教训） |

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
