# Lean Refine 报告 — task-stop-causes-20261203

> 本任务自身的收尾精简（Rule 124 dogfood）。执行时点：P5 收尾、合并回 master 前。
> 范围：本任务在 worktree `wt/task-stop-causes-20261203` 的改动（next_step 派生 + 门失败 [next] + 自愈 + 运行时规则 + selftest 三件套）。

## 1. 摘要

| 指标 | before | after | 变化 |
|---|---|---|---|
| 规则数（part05 最大编号） | 124 | 125 | +1（Rule 125 回合收尾纪律） |
| 新增文件 | — | 4（selftest 3 + registry +3 行） | +3 脚本 |
| 删除既有文件 | — | 0 | 0 |
| 既有条款语义改写 | — | 1 处（sessionstart 恢复提示句去"勿自动执行"，P2 批准的行为修复） | 其余零改写 |
| 测试断言强度削弱 | — | 0（[next] 出口 fail-open 不改 rc；门 fail-closed 语义保留） | 0 |

## 2. 候选清单

| ID | 类别 | 位置 | 证据 | 处置 | 理由 |
|---|---|---|---|---|---|
| C1 | D1 重复实现 | [next] 提取块在 attest-plan.sh / check-tier-consistency.sh / sync-todos.sh / check-complete.sh 四处各 3-5 行 | 四处均为 `recover --fields next_step | sed` 同款提取 | KEEP | 抽共享 helper 需新增跨脚本依赖面（违背既有脚本自治约定）；四处均为 fail-open 短块，与各脚本既有错误出口结构一致 |
| C2 | D4 双源真相 | Rule 125 条款（critical-rules-part05.md）与薄壳 DELIVERY_BLOCK 第 5 条（install-stub.sh）同句式 | 两载体文本刻意同句式 | KEEP | 判例 rule-must-reach-runtime-load-surface：薄壳=运行时加载面必须自带文本；critical-rules=条款真源。分层面各司其职，非双源漂移 |
| C3 | D5 文档重复 | derive_next_step 三前缀常量在 planctl.py 内被 commit_state/render/recover 三处消费 | 同一函数三个消费点 | KEEP | 单一实现多点消费，非重复实现 |
| C4 | D2 死代码 | 新增 migrate-builtin/repair-tier/--auto-sidecar 均有 selftest 与 [next] 出口引用 | selftest-selfheal 39 断言全覆盖 | 无候选 | — |
| C5 | D6 依赖 | 零新第三方依赖、config.json 零新键 | `git diff master -- skills/task-planner/config.json` 为空 | 无候选 | — |

## 3. 等价证据

- **等价证据 E1（行为输出）**：三新 selftest 直跑 22/39/13 全 pass；四门 FAIL→[next] 实弹（P3 记录 TR-S1718）；本任务自身全程用新机制推进（门拒绝→[next]→同回合执行→过门），无一次"接下来就停"收尾——即用户原始现象的行为级反证。
- **等价证据 E2（接口面）**：planctl 新增子命令 2（migrate-builtin / repair-tier）+ phase-done 新增 --auto-sidecar flag，新参数全带默认值向后兼容；既有子命令行为不变（A7 刷新判别、B1/B3 幂等二遍断言）；Rule 1-124 零改写，仅追加 Rule 125。
- **等价证据 E3（引用完整性）**：bash -n 全部 .sh rc=0；py_compile planctl.py rc=0；selftest-registry 142/142 对账；全量回归定案：master 基线 138 脚本 FAIL=4 {evidence-anchor,git-commit,locked-decisions,template-json}，worktree 最终干净跑批 141 脚本（138+3 新）PASS=137 **FAIL=4 与基线集合完全一致零新增**；回归期发现并修复 2 个真缺陷（render 回写容错、纪元顺延 124→125）+1 个格式对齐（Total PASS= 契约），修复后同批 selftest 17/20/7/48 全绿。

## 4. 保留项（防「精简=删功能」）

| 保留项 | 原因 |
|---|---|
| 24 个内置步骤 fail-closed 语义 | 用户裁决保留（19f5207a），迁移补齐而非降标准 |
| 四门 [next] 出口 fail-open（不改原 rc） | R6 错误曝光：[next] 是提示不是降级，失败仍失败 |
| check-stop-guard.sh / ZCode Stop 注册 | 用户明确边界：不新增 Stop 控制门 |
| derive 终态/等用户分支的优先序 | ❓ 优先于 ▶、✅ 覆盖 ❓ 是判别性验收面（A2/A3 反向断言） |

## 5. 回滚方式

`git revert <merge-commit>` 整体回滚；部署位由下次部署覆盖。无数据/配置副作用（planctl schema 零字段变更）。

## 6. 未处置（DEFER）

| ID | 位置 | 原因 |
|---|---|---|
| DEF-1 | run-selftests.sh 运行循环与 guard 循环各 glob 一次，中途新增 selftest 文件 → guard 报 no-captured-output 伪 FAIL（本会话实测复现） | runner 级改动，超出本计划 S-unit 范围；单独任务评估（建议：guard 循环复用运行循环枚举清单） |
| DEF-2 | 真实多阶段任务部署后 finishReason=stop 行为审计（VC1 真行为面） | 机制生效依赖部署位；selftest 已守护静态锚，真行为审计待部署授权后另任务 dogfood（对照 hello-world 判例任务） |
