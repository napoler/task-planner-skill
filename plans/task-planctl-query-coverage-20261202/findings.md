<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-planctl-query-coverage-20261202

- task_id: `task-planctl-query-coverage-20261202`
- 时间: created_at=2026-12-01T20:54:28Z / updated_at=2026-12-01T21:33:11Z

## Requirements
- （本任务暂无需求记录）

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- planctl get 缺字段投影导致手写 python 解析 plan-state；代理扫描135命中中 plan-state 查询12条可由通用 --fields/--format 覆盖，41条测试夹具内联python属例外，82条待人工抽样；运行时日志无命令文本 — subagent+rg:tmp/cli-gap-scan-20261202.md;planctl.py:1137-1167,4462-4465

## Technical Decisions
| Decision | Rationale |
|---|---|
| planctl get 增加通用 --fields/--format(json｜lines｜tsv) 投影，不加 s_units 专用子命令；保持无新参数时行为兼容 | 用户批准+通用性优于碎片命令 |
| [tier-upgrade] 半升级自愈：补登记 TU-1（上轮升级链中断续接） | task-tier-deadzone-fix-20261125: state-first repair |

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
