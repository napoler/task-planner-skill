# VC9 全量回归终态对账（第四次，2026-12-04，run-selftests --fresh，150 用例）

## 结果
- 终态：PASS=144 FAIL=6（完整日志：VC9-regression-final.log）

## 与 P4 基线（baseline-fails.txt=5 项）集合对比
- 基线 5 项中本任务修复 3 项（FAIL→PASS）：evidence-anchor / git-commit / locked-decisions
- 当前 6 项失败全数有归因，零本任务回归：
  1. enumerate-first EN-06：SKILL.md '1-125' 编号范围 vs 并行任务 Rule 126（task-analysis-delegation 连带，留置对方）
  2. template-json TJ-01a/02a：article-batch.template.json 异构模板（63f7a1a2 引入，留置对方）
  3. agent-coverage AC-05：C 表 40 vs 41（analysis-brainstormer 新增未同步文档表，并行连带）
  4. dual-qc DQ-08：纪元窗锚（critical-rules part05 Rule 126 插入连带）
  5. media-agents MA-08：README/INSTALL 伴生计数 8→9（analysis-brainstormer 连带）
  6. deploy-sync：全量并发下 guard 无捕获输出（单跑 5/5 全绿=并发超时敏感，非回归）

## 回归轨迹
初跑 129/21（部署位未同步）→ 重部署后 129/21（归因：锚迁移 15+性能 1+连带 3）→ R1+R2 后 142/8 → R3 后 144/6（终态）
性能修复：attest verify 缓存，ups-planned p95 413→279ms，hook-latency 9/9
