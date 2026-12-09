# 调查记录：Rule 109 审计门的 25 处缺口（未实施）

> 状态：**仅作调查记录，未实施。** 2026-12-10 用户否决了基于本清单的机器封口方案（原话「我只是让完成对产出计划的子代理审核你你做这么多有必要吗 是否已经完全偏移了工作」），批准的是只改文档与入口文本的最小计划（见 approved-plan.md）。
> 行号为 2026-12-09 调研时的位置，之后可能有偏移。本清单可用于日后决定是否收紧机器门，不构成待办承诺。

## 当时设想封掉的 16 项（均未实施）

| # | 位置 | 口子 |
|---|---|---|
| 1 | skills/verification-gate/scripts/check-plan-audit-gate.sh:94-97 | mini/L0 档直接跳过 |
| 2 | 同上 :84-91 | [plan-audit-skip] 令牌放行 |
| 3 | 同上 :75-78 | 无档位声明放行 |
| 4 | 同上 :114-121、:146-240 | 无 JSON 权威源时，手写 MD 留痕也算审计通过 |
| 5 | skills/task-planner/scripts/attest-plan.sh:955/:967/:971 | 审计门默认 warn，不通过也锁 |
| 6 | 同上 :951-954 | --skip-audit-check 逃生参数 |
| 7 | 同上 :955-959 | 环境变量 TASK_PLANNER_AUDIT_GATE_ENFORCE 设 off 即跳过 |
| 8 | 同上 :979-981 | 判定器缺失时放行 |
| 9 | 同上 :962-970 | 输入异常（rc2）时放行 |
| 10 | skills/task-planner/scripts/check-scope.sh:290-299、:349-373 | 写入门：计划文件一存在就放行写入 |
| 11 | 同上 :304-334 | 写入门：有 attestation 就放行 |
| 12 | skills/task-planner/scripts/plan-created.cjs:223-255 | 清哨兵只查 git 基线 |
| 13 | skills/task-planner/scripts/check-complete.sh | 终验没有审计门 |
| 14 | skills/task-planner/scripts/zcode-pretooluse.sh:389-396 | 登记后无 APPROVED 仍可推进 |
| 15 | skills/task-planner/scripts/lib/planctl_gates.py check_audit（:1259-1323） | 审计通过后改计划，机器发现不了（无内容指纹） |
| 16 | skills/task-planner/config/hooks.zcode.json:26 | ExitPlanMode 不在 PreToolUse matcher 里 |

## 当时判定为平台边界、只能披露的 9 项

| # | 位置 | 边界 |
|---|---|---|
| 17 | check-scope.sh:85 | 无 plans/ 祖先的项目目录完全不拦 |
| 18 | check-scope.sh 节⑤⑥、:42-45、:188-196 | 未注册 hook 的宿主无哨兵；Bash 写入与 gitignore 区不经写入门 |
| 19 | planctl.py audit-add、planctl_gates.py artifact 校验 | 回执内容已做哈希绑定，但写入方可由主进程冒充 |
| 20 | check-scope.sh:243-256 | 子代理会话没有自己的哨兵，写入门对子代理写盘不生效 |
| 21 | config/hooks.zcode.json:26 | matcher 是工具名白名单，未列入的可写工具不经写入门 |
| 22 | 呈报面 | 设计批准经聊天或 AskUserQuestion 呈报，无守卫 |
| 23 | 独立审查体本身 | 主进程可诱导审查体放行；机器判不了审查质量 |
| 24 | 宿主子代理记录目录（$HOME/.zcode/cli/agents/） | 记录是与代理同用户可写的普通文件，plan mode 之前或并行会话可植入伪造 |
| 25 | 宿主完成态回填时序 | 子代理记录从 running 变为 completed 与完成通知的先后未实测 |

## 调查中查到的相关事实

- 既有语义投影 `semantic_projection_hash`（planctl_gates.py:200-205）把 goals/vcs/phases 整个子文档算进去，状态翻转也会改变它；真实计划里漂移记录因此累积到 48–76 行（plans/*/plan-drift.jsonl）。
- schema 顶层键实为 66 个（含 reboot5q）；`reboot5q` 是恢复自检的进度快照（templates/progress.md:60-69）。
- 宿主子代理记录的键集随生命周期变化：运行态 18 键，完成态 21 键；`metadata.json` 的 `prompt` 与 `output.txt` 只保留末轮。
- ExitPlanMode 的 `plan` 参数上限为 20000 字符（工具定义 maxLength）。
