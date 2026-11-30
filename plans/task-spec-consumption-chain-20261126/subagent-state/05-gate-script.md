2026-11-26T02:11:00+08:00 start Code Assistant S4 check-spec-baseline.sh 开工：已读 plan-brief §4.4、planctl.py spec_baseline 数据模型/render/spec-brief、check-evidence-anchor.sh 先例、当前计划样例表格式。
2026-11-26T02:11:00+08:00 进度：确认 MD 基线表 9 列（spec_id/verbatim/anchor/rule/sha/kind/check/applies/result）、核验表 6 列（spec_id/rule/check/观测/证据锚/结论）；输出示例区含同名伪表，需只取首个真实基线段；S-unit 表执行体在第 3 数据列。
2026-11-26T02:11:00+08:00 遇阻：无。
2026-11-26T02:13:10+08:00 进度：脚本落盘并 chmod +x（364 行/17KB）；bash -n 通过。修复两处自测暴露缺陷：①内容类判定读 sunits.tsv 早于抽取 ②applies 正则误把 * 粘到 S-id。
2026-11-26T02:14:20+08:00 验证：正例四槽+applies+VC 点名+核验表 PASS，plan/final 双模 exit 0，两个 sidecar 均写出；负例矩阵 13 项（C1-C9/F2-F4）+ F1 + l0-lite SKIP + exit2 边界共 16/16 通过；失败清旧 sidecar 已验证。
2026-11-26T02:14:35+08:00 遇阻：无；未改 planctl.py/schema（前序执行体产物）、未碰 git/部署位/StoryLab/派生 MD。夹具已全部删除。
