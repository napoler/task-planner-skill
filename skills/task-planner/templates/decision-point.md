<!-- template_meta: {"template_type":"decision-point","name":"决策点四分类协议","summary":"辅助过程模板：决策点四分类判定，未确认不写状态不推进。","scenarios":["决策门阻塞","用户确认","自动处理判定"],"features":["四分类判定","阻塞暂停","不伪造确认"]} -->
# 决策点四分类协议（辅助模板）

> 来源锚：`comet-classic/reference/decision-point.md:9-44`。辅助过程模板，不是 plan-type variant。

## 决策四分类判定

- [ ] **DP-01 决策点识别**：区分用户决策点/自动处理/停止条件/手动衔接；相邻可合并选择合并，已持久化有效选择不重复询问。
- [ ] **DP-02 四分类处置**：用户决策=阻塞等待；自动处理=唯一安全下一步直接执行并报告，不制造确认；停止条件=报阻塞原因与恢复条件，不伪造选项；手动衔接(NEXT:manual)=输出 HINT 后结束，不问“是否继续”。
- [ ] **DP-03 用户门约束**：仅 ≥2 个均合法且会改变范围/行为/风险承担/不可逆结果的选项才建用户门；推荐值仅说明，不替代确认。
- [ ] **DP-04 未确认禁推进**：用户明确选择前，不写对应状态字段、不执行对应分支操作、不自动继续下一阶段。

### 使用说明

1. `python3 <skill>/scripts/planctl.py init --template-json .../decision-point.template.json` 建计划。
2. 用 `python3 <skill>/scripts/planctl.py set --section template_checks --id DP-01 --field checked --value true` 记录进度。
3. `python3 <skill>/scripts/planctl.py render` 后在 task_plan.md 查看勾选态。
