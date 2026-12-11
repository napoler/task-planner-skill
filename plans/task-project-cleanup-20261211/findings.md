<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-project-cleanup-20261211

- task_id: `task-project-cleanup-20261211`
- 时间: created_at=2026-12-10T23:29:23Z / updated_at=2026-12-11T01:37:56Z

## Requirements
- 新增一个规划模板，用于处理项目冗余/垃圾/临时文件/临时文档的清理整理（用户原话逐字见 user-session-log.md #1）

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-1 | 候选实物已产出并通过 C1/C2：JSON 合法、template_type 双端同值、scenarios=6、features=5、sections=14、三锚与规格/执行体齐备；C3 实测 source=json preferred=true。 | candidate-review.md |  |
| F-2 | 动工前基线已落盘：check-template-principles fail=1（存量 base 缺示例段）；selftest-skill-split 7 FAIL；全量 run-selftests 120 PASS=91 FAIL=29（存量红）。 | baseline/*.out |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 网络调研 8 源真实抓取：SAA 留存四因子/record value、freedesktop Trash Spec Path+DeletionDate、git-clean -n/-X、GitHub 90 天、GitLab 最近成功基线、tmpfiles.d age+xX — template-candidate/project-cleanup/research-record.md
- 候选实物已产出并通过 C1/C2：JSON 合法、template_type 双端同值、scenarios=6、features=5、sections=14、三锚与规格/执行体齐备；C3 实测 source=json preferred=true。 — candidate-review.md
- 动工前基线已落盘：check-template-principles fail=1（存量 base 缺示例段）；selftest-skill-split 7 FAIL；全量 run-selftests 120 PASS=91 FAIL=29（存量红）。 — baseline/*.out

## Technical Decisions
| Decision | Rationale |
|---|---|
| 用户未回答设计批准问题；按推荐项执行并登记假设，以方案 A（canonical 新增 project-cleanup 规划模板）推进 | 全局宪法歧义门：猜错代价低时按推荐项执行并登记假设；设计门仅为方向门，条款定稿以候选 G3 与后续保存授权为准 |
| 保存位置按推荐项 canonical 官方库推进（用户未回答 AskUser） | 用户原始指令明确「添加一个模板文件」进本项目产品；canonical 使其他项目可复用；worktree 未合并、未部署端点，完全可回退；全局宪法歧义门允许低猜错代价按推荐项执行并登记假设 |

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
