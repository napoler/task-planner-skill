# 方案对比卡（SOLUTION-CARD）门：产出实物与审查清单

> 本目录回答两个问题：**方案对比卡长什么样 / 门如何判定**、**后期如何审查**。
> 证据采集：2026-12-06，worktree `wt/task-solution-card-gate-20261206`（task-solution-card-gate-20261206 S5）。
> 实物来源：本目录 `fixtures/` 为最小化判例 fixture（构造自 Rule 132 判定式，正例回放 sess_94d61a7d c7 形态；非生产计划数据）；未虚构实测输出。

## 1. 实物来源声明

| 项 | 值 |
|---|---|
| 条款真源 | `skills/task-planner/references/critical-rules-part05.md` · Rule 132（§132.1-132.7） |
| 卡片形态判据 | `plans/task-solution-card-gate-20261206/design-solution-card.md` §3（样例）/ §4（门判据）/ §5（selftest 设计） |
| 被测门 | `skills/task-planner/scripts/check-solution-card.sh`（`Usage: check-solution-card.sh <plan-dir>`；0=PASS/1=FAIL/2=用法或环境错误） |
| fixture 目录 | `examples/solution-card/fixtures/`（8 个迷你 plan-dir，每个仅含 `findings.md`） |

## 2. Fixture 清单

| fixture | 覆盖点 | 期望 |
|---|---|---|
| `positive/` | 判例回放：`[correct:c7]` + 配对 `[solution-card:c7]`（2 候选/2 层面/带度量/跨层+uslog:#8） | PASS (rc=0) |
| `no-card/` | 有 `[correct:c9]` 无配对卡 | FAIL (rc=1, missing-solution-card) |
| `single-candidate/` | 卡仅 1 候选 | FAIL (rc=1, candidate-count) |
| `same-layer/` | 两候选同层面（均 @产物/实现层） | FAIL (rc=1, layer-count) |
| `bad-metric/` | 改动面=小（黑名单无度量词） | FAIL (rc=1, blacklist-metric) |
| `cross-missing-uslog/` | 跨层（约束/真源层+产物/实现层）但 verdict 无 uslog 锚 | FAIL (rc=1, cross-layer-missing-uslog-anchor) |
| `no-verdict/` | 候选齐但缺 verdict 行 | FAIL (rc=1, missing-verdict) |
| `zero-correction/` | 无任何 `[correct:]` 事件 | PASS (rc=0, 不误伤) |

## 3. 审查命令与判据（C1–C8，全部实跑；证据为本次真实输出）

| # | 命令 | 预期 | 实测输出 |
|---|---|---|---|
| C1 | `grep -nF '#### Rule 132' skills/task-planner/references/critical-rules-part05.md` | 标题行在位 | `261:#### Rule 132 最小改动面方案优选门（方案对比卡，task-solution-card-gate-20261206）` (rc=0) |
| C2 | `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/positive` | rc=0，判例回放 PASS | `[SOLUTION-CARD] OK id=c7 candidates=2 layers=产物/实现层,约束/真源层 cross_layer=1` / `[SOLUTION-CARD] RESULT PASS events=1 paired=1` (rc=0) |
| C3 | `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/no-card` | rc=1，含 missing-solution-card | `[SOLUTION-CARD] FAIL id=c9 reason=missing-solution-card` / `[SOLUTION-CARD] RESULT FAIL events=1 paired=0 fails=1` (rc=1) |
| C4 | `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/single-candidate` | rc=1，含 candidate-count | `[SOLUTION-CARD] FAIL id=c1 candidates=1 layers=产物/实现层 cross_layer=0 reasons=candidate-count=1(need>=2),layer-count=1(need>=2)` / `[SOLUTION-CARD] RESULT FAIL events=1 paired=1 fails=1` (rc=1) |
| C5 | `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/same-layer` | rc=1，含 layer-count | `[SOLUTION-CARD] FAIL id=c2 candidates=2 layers=产物/实现层 cross_layer=0 reasons=layer-count=1(need>=2)` / `[SOLUTION-CARD] RESULT FAIL events=1 paired=1 fails=1` (rc=1) |
| C6 | `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/bad-metric` | rc=1，含 blacklist-metric | `[SOLUTION-CARD] FAIL id=c3 candidates=2 layers=产物/实现层,约束/真源层 cross_layer=1 reasons=blacklist-metric:小` / `[SOLUTION-CARD] RESULT FAIL events=1 paired=1 fails=1` (rc=1) |
| C7 | `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/cross-missing-uslog` | rc=1，含 cross-layer-missing-uslog-anchor | `[SOLUTION-CARD] FAIL id=c4 candidates=2 layers=产物/实现层,约束/真源层 cross_layer=1 reasons=cross-layer-missing-uslog-anchor` / `[SOLUTION-CARD] RESULT FAIL events=1 paired=1 fails=1` (rc=1) |
| C8 | `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/zero-correction` | rc=0，零纠正不误伤 | `[SOLUTION-CARD] zero-correction PASS events=0 paired=0` (rc=0) |

**PASS 标准**：C1 标题行在位；C2/C8 rc=0；C3-C7 rc=1 且各命中对应 reason（missing-solution-card / candidate-count / layer-count / blacklist-metric / cross-layer-missing-uslog-anchor）。任一不符即不得声称门通过。

## 4. 后期固定流程（变更后必跑）

1. 变更 Rule 132 条款（`critical-rules-part05.md`）或 `check-solution-card.sh` 判定逻辑后，重跑本表 C1–C8，逐条比对输出与 rc。
2. 同步跑 `bash skills/task-planner/scripts/selftest-solution-card.sh`（正负控制 + 判例 fixture 回放）；若门接线变更，再跑 `selftest-gate-schedule.sh` / `selftest-completion-gate.sh`（按实际接线面选择）。
3. C6 的“必须 FAIL（负控制）”语义不可反转：黑名单无度量词（小/简单/轻微）必须被拒绝；C8 的零纠正 PASS 语义不可反转。
4. 示例实物（本目录 fixtures）与条款锚不一致即视为回归；更新条款时同步更新 fixture 与本 review.md 的实测输出列。
