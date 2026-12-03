# worktree-gate 响应形态设计稿（2026-12-04，回溯落盘）

## 背景与用户原话
- 「遇到没有使用工作树直接粗暴拦截，而不是主动补全工作树」
- 「如果脚本执行复杂，直接搞一个提示词要求使用工作树」
- 旧行为：`check-worktree-gate.sh` 命中 REQUIRED 一律 `exit 2`，只给手工命令模板 + 让用户跑 allow-direct 令牌，零建树动作。

## 两方案与权衡
| 方案 | 机制 | 优点 | 代价 | 反例（为何不选/保留条件） |
|---|---|---|---|---|
| A 自动补全型（已选） | REQUIRED 时门主动 `git worktree add` 建树；文案改「已自动补全+切树指引」；非 git/失败降级提示词型 | 任务零人工推进；判定面零改动，不重开 sess_c451b1bb 绕过面 | 门内约 130 行 bash+git；已注册同名树复用、冲突 `-2` 后缀重试；非 git 目标只能提示 | 若建树必须依赖用户交互（凭证/远端）则不适用——本场景为本地 `worktree add`，无此依赖 |
| B 纯提示词型（备选） | 不改建树逻辑，只把拦截文案改成解析好真实路径的可执行命令 | 实现最简 | 「主动推进」只到指引层，不做到位；用户仍需自己执行建树 | 用户明确说「脚本执行复杂就直接搞提示词」——脚本复杂度实测可控，故仅作为 A 的失败降级分支 |

## 裁决与不变式
- 已选 A + 失败降级 B（用户 AskUserQuestion 裁决；ExitPlanMode 批准）。
- 判定分类器 `check-worktree-required.sh` 零改动：PROTECTED/IMPL/UNKNOWN→REQUIRED 无条件；LEDGER/≤2 行非交付 DOC→EXEMPT；防绕过契约（判例 sess_c451b1bb）保留。
- 不变：exit 码语义（0 放行 / 2 阻断 / 1 参数错误）、令牌兜底、豁免仅两条、门链脚本自身受门。

## 验收判据
- VC-1 selftest-worktree-gate 18/18（含 N-01 建树 / N-02 复用 / N-03 降级 / N-04 mutation）。
- VC-2 真数据回放：主树 PROTECTED 目标 → `rc=2` + 「已自动补全」+ 真实 worktree 路径 + `git worktree list` 已注册。
- VC-3 非 git 目标 → `rc=2` + 提示词降级（解析好的完整命令 + 源码仓指引）。
- VC-5 判定器 diff 为空；部署五位对账 + `lib/verify.sh` 0 fail。

## 真数据回放判例（执行期新增）
- 嵌套仓 `skills/task-planner/.git` 使 `--show-toplevel` 停内层、建树失败 → repo 解析改「最外层仓向上遍历（上界 $HOME）」后修复。
- `$HOME/.cache/*` 在 `PROJECT_ROOT=$HOME` 时命中 LEDGER 豁免 → 回放/夹具选址须避开（既有语义，门行为正确）。
