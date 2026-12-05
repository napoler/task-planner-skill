# 交付报告（delivery-summary）— task-template-align-spec2-20261205

日期：2026-12-06 · 分支：master（合并 661ba789 + CR 修复 696c1946）· 部署位：未动（未获授权，属后续独立动作）

## 做了什么（对齐最新模板规范三缺口 W1/W2/W3）

1. **W1 归位**：`skills/task-planner/templates/json/article-batch.template.json`（文章数据字段样例，非计划模板）`git mv` 迁出受管目录 → `examples/article-batch-data/`；引用面 `plan-workflow-part04.md:199` 同步新路径。TJ-01a 计数 36→35、TJ-02a schema 白名单回绿。
2. **W2 补齐**：`.zcode/plan-templates/rule-clause-cascade-type.md` 补 `template-lineage: spec_version=2` 头（置于 JSON 源注释后第 4 行，保住 README 第 3 行约定；与 JSON 权威源 meta.lineage 逐字段一致）+「🔍 本地调研 / 🌐 网络调研」两块（规格/执行体/产出落点三要素，与 sibling 模板逐行同构）；README manifest 审查日期/对齐记录同步。
3. **W3 动态化**：`selftest-template-retrofit.sh` TR-06 由硬编码 `--target-spec 2`（current=1 时代锚，spec 升 2 后恒假失败）改为动态 `CURRENT_SPEC+1`，期望计数三方自洽（汇总=逐模板行数=templates 下 MD 文件数独立对照），spec 再升级不再过期。

## 如何验证（证据链）

- 守卫：`scan-template-spec.sh` rc=0 OUTDATED:0；`selftest-template-json` 39/39；`selftest-template-retrofit` 8/8（TR-06 target=3 独立对照 md=46）；模板族 lifecycle 24/24、principles 8/8、sense 9/9；`spec-baseline` 36/36 + 规范基线九项 + 终验四项；`format-contract` 6/6；`research-first` 全绿；`research-footing-130` 73/73；`bash -n` rc=0。全量证据：`evidence/VC-1..VC-4.out`、`evidence/FINAL-CHECK.out`。
- 流程门：plan B 链（S0/B6/B8/B9/B12/B13/B14/B19）锁定通过；phase 门（R1/B1/B10/B11）通过；final 门 B19F spec-final PASS；CR-GATE PASS（critic 真实审查 APPROVED，0 blocker/major，6 findings 已修复 4 项/免修 2 项，修复批 merge 696c1946）。
- 合并与清理：两轮 worktree 隔离实现，`merge --no-ff` 回 master（661ba789/696c1946），worktree 与 wt 分支均已删除。

## 未完成与风险

- **部署位未同步**：`install.sh` 未执行（部署位属保护区，未获授权）；部署位仍是迁移前形态（含旧 article-batch.template.json、旧版 selftest）。后续执行 `install.sh + verify.sh` 即收口。
- **交付面小瑕疵（登记不修）**：VC 表=4（warn 档提示需≥5，本任务三缺口规模下 4 条已覆盖全部 S-unit 与 R→VC 映射）；task_plan.md 517 行>500（Rule 19.6 提示，research/决策细节已在 findings/spec_baseline 承载）。
- **遗留观察（超出本任务范围，未改）**：kit retrofit SOP 版本历史表缺 spec_version=2 升级行（research-first 任务的 step-6 簿记欠账）；scan 未覆盖 `.zcode/plan-templates/` 沉淀位（本次 W2 类漂移仍无机器门，CR 已确认属已知范围外）。

## 用户原话锚

「对当前项目的就是模板，嗯，对齐到最新的模板规范上，因为最新的模板规范做了更新逻辑升级。」→ R1/G1 全覆盖；AskUserQuestion 两问未获答复，按推荐项执行并登记假设（W1=迁出 examples/、W2/W3=通用机制修复、不含部署）。
