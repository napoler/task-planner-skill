# Lean-Refine 核查报告（Rule 124）

任务：task-template-align-spec2-20261205（模板对齐最新模板规范，三缺口 W1/W2/W3）

## E1 行为输出
- scan-template-spec.sh（worktree）：rc=0，OUTDATED: 0（受管模板面治理绿）
- selftest-template-json：PASS=39 FAIL=0（TJ-01a 35 份 / TJ-02a 白名单回绿）
- selftest-template-retrofit：PASS=8 FAIL=0（TR-06 动态 target=3=current2+1，OUTDATED 汇总与逐模板行数自洽）

## E2 接口面
- 无新增对外接口/参数。selftest-template-retrofit.sh 仅内部断言改写，输出契约不变（TR-06 ok 行 + Total 行保留）；TR-06 消息含动态 target 值，属诊断信息非解析面。
- rule-clause-cascade-type.md 新增区块为教学视图内容，不改变 init 白名单发现机制（`*-type.md` 文件名发现）与 JSON 权威源结构。

## E3 引用完整性
- 旧路径 `templates/json/article-batch` 功能面（skills/ + .zcode/）零残留；唯一命中=设计文档问题描述（历史语境，非功能引用）。
- part04:199 引用已指新路径 `examples/article-batch-data/`（1 处）。
- MD lineage 头与 JSON meta.lineage（spec_version=2 / pruned 空）逐字段一致。

## 简化机会核查
三改动均为最小增量（迁移/补齐/动态化），无推测性设计、无新增机制面；无进一步可精简项。

## SKIP 登记
none（非纯文档/非单行修复，已执行 E1-E3 三核查）。
