<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-master-red-suite-fix-20261129

- task_id: `task-master-red-suite-fix-20261129`
- 时间: created_at=2026-11-29T00:58:36Z / updated_at=2026-11-29T01:26:49Z

## Requirements
- master 上并发合规会话引入的 8 个红 selftest 全部转绿（execution-stability / proactive-research / media-dispatch / media-agents / mechanism-profile / tool-selection / summary-readability / batch-pilot），且本分支相对 master 零新增失败
- 修法保持断言语义等价：只做源搬迁跟随（Rule 75 子文件）、双文件口径（template-mapping + kit）、夹具时间新鲜化；禁下调阈值、禁删断言、禁改判据文案
- 用户授权（1-2全部执行）删除临时备份目录 ~/.task-planner-backups/review-copies-20261129T072959：软链验收已通过，无回滚需求
- worktree 隔离开发 → 合并 master → 五位部署 → verify 0 fail → check-complete rc=0 → 归档；不触碰保护区条款语义

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-29T00:59:04Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=27 must=2 ref=25 at=2026-11-29T00:59:04Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| execution-stability 夹具采用动态 created_at + 消费点置基线段之前，不关闭 tier 升级机制 | 根因是夹具时间陈旧触发真实升级链；关机制会掩盖真实行为，改夹具时间保持机制在线 |
| 5 个脚本的锚全部改为「源文件优先 + 随附子文件回退」双文件口径，不删任何断言 | 并发会话把 Rule 75/类别表迁到子文件与 kit；断言计数不变，仅扩展读取面 |
| 删除 review-copies 备份（用户 1-2全部执行 授权）；保留其他备份 | 软链验收已通过，临时备份无回滚需求 |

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
