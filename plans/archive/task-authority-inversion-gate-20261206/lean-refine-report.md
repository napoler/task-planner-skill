# lean-refine 精简报告（Rule 124）

任务：task-authority-inversion-gate-20261206 · 2026-12-06

## E1 行为输出面（证据=plan evidence/VC-2..VC-7）

- 门 enforce 档负控制 rc=3 四行报告（VC-3.out）、正控制 rc=0（VC-4.out）、真实计划 warn 零误报；
- selftest 13 断言全绿（VC-2.out）；runner 子集 2/2（VC-7.out）。
- 判定：行为面无冗余输出，FAIL 四行=OE-2 契约形态，无再精简空间。

## E2 接口面

- 门 CLI=--plan-dir 必填 + --authority/--tier 可选（3 参）；selftest 零参；lib 接线 1 块 35 行（仅插入）。
- 判定：接口面最小；未引入新 config 键（DD-20 零键纪律）；未新增 hook。

## E3 引用完整性（锚对锚核验）

- part03:36（80.14）↔ 设计稿 §3/§4 ↔ 门头注释判定式引用 ↔ selftest AI-CLAUSE 锚 ↔ review.md C1：五面同源，grep 全命中。
- 泛化判例锚（review.md §3b）与机制代码零耦合（机制零业务域写死）。

## 精简结论与已否决项（YAGNI）

- v1 窄判定式保留（宁可漏报变体，不误伤判例讨论——FMEA-2 登记在案）。
- 已否决：内容侧全域扫描（误报面失控）、hook 注入层（check-complete 链已够）、新 config 键、第二套审计格式。
- 无 SKIP：非纯文档任务，三面核查全做。
