# 设计：消除两类"没完成就停"（next_step 自动派生 + 自愈式门失败输出）

- 日期：2026-12-03
- 任务：task-stop-causes-20261203
- 用户裁决锚：R1（频繁停止）、R2（要病因不是管制）、#3（两种停点形态）、#4（按病因改造）
- 设计已获用户批准（2026-12-02 ExitPlanMode APPROVED）；本文档是该设计的承接物（B6/B12 证据）。

## 1. 病因（两类停点，均有实证）

**形态 A：宣布下一步即结束**
- 实证：sess_9c5898ff 回合最后一条消息为「我已经定位到落点……接下来我在 worktree 里直接实现……」，
  无工具调用、无报错、无提问；用户下一句「为什么没有完成任务就停止了呢？」。
- 机制：回合边界 = 一条不带工具调用的助手消息；`planctl render` 输出 `## Next Step`（散文），
  24 个内置步骤每步要求"留痕→汇报→下一步"，模型把"写出下一步"当成回合交付物。

**形态 B：门/报错后结束**
- 实证：task-tpi-real-task-002（attest 拒锁→phase-done 两次被拒→check-complete 两次 rc=1，
  停在"attest 未锁定"）；task-canon-lock（AUDIT_CAP_2 + delegation-block 挡住后停）。
- 机制：失败输出只有"为什么不行"，没有"下一步执行什么"；规则把出口写成 BLOCKED/升级用户。

**加重因素**：19f5207a（12-03 00:50）把 24 个内置步骤 fail-closed 种进每个计划，汇报点变多；
ZCode 端无 Stop 继续机制，模型一旦收尾就真停。

## 2. 方案取舍（为什么不是 Stop 门）

- 被否决：Stop hook 强制阻断/严格终态标准（用户明确"要病因不是管制"）。
- 采纳：**让"继续"成为最省力路径** ——
  1) `next_step` 从手工散文改为 plan-state 自动派生的可执行命令，render 置顶、recover 带出；
  2) 所有门失败输出统一追加 `[next] <cmd>`，代理同回合执行；只有无命令的真 G1-G4 才 `[ask-user]`；
  3) 存量计划缺 builtin_steps、tier 反向错配、缺侧车证据三类死路给幂等自愈命令；
  4) 恢复面去掉"未经用户确认勿自动执行"，改为直接播报 ▶ 现在做。

## 3. 机制设计

- `derive_next_step(doc, plan_dir)`（planctl.py）：顺序 = 终态 → 等用户决策 → lock 步骤 → attest
  → 当前 Phase（R1/B1/B10/B11）→ phase-done → 下一 Phase → 终验步骤 → check-complete。
  展示前缀三态：`▶ 现在做（未执行不得结束回合）` / `✅ 终态` / `❓ 等待用户决策（[ask-user]）`。
- 派生时机：所有变更型子命令经 `commit_state` 重算；`render` 在视图落盘后重算并回写权威源
  （progress.md 里的标记刚可见，避免滞后一轮）。
- 内置步骤命令模板：读 `config/builtin-steps.tsv` id→command_tmpl，替换 `<skill>/<plan-dir>/<P>`。
- 运行时规则一句（进薄壳 SKILL.md）：回合不得以"接下来/下一步/我将……"文字收尾；未达终态必须执行
  `▶ 现在做`；计划模式完成计划必须调用 ExitPlanMode。
- 薄壳 allowed-tools 补 AskUserQuestion（真 G1-G4 能问，不干停）。
- 恢复提示（task-plan-init.cjs）：有活跃计划 → "活跃计划 + ▶ 现在做: <cmd>"；删"勿自动执行"。

## 4. 自愈命令（幂等）

- `planctl migrate-builtin --plan-dir <dir>`：为缺 builtin_steps/template_checks 的存量计划补种
  S0/各档位步骤，登记 `[builtin-migrate]`；不恢复 SKIP、不降标准。
- `planctl repair-tier --plan-dir <dir>`：迁移 template_ref/template_doc/execution_lane、
  清旧 attestation、打印重签命令。
- `planctl phase-done --auto-sidecar`：幂等跑本地 git 快照/差异（B10/B11），不推远端。

## 5. 验证

- `selftest-next-step.sh`：四态派生 + 自动刷新 + render 睦顶 + recover 带出 + 计划模式给 ExitPlanMode。
- `selftest-selfheal.sh`：三自愈幂等且修复后过门。
- 行为验收：真实任务 `finishReason=stop` 审计——每个 stop 必须是终态或 [ask-user]。
- 回归：run-selftests --fresh FAIL 集不增；verify.sh 0 fail。
