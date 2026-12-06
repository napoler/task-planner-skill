# S3 gate 实现检查点（task-solution-card-gate-20261206）

- status: done
- scope: 仅在 worktree `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-solution-card-gate-20261206` 内实现 SOLUTION-CARD 机器门（S3）；未触碰主仓其它文件、未触碰其它 worktree。
- read-first（只读判据）:
  - `plans/task-solution-card-gate-20261206/design-solution-card.md` §3/§4（卡样例、门判据）
  - 参考风格：`skills/task-planner/scripts/check-spec-baseline.sh`、`skills/task-planner/scripts/check-research-footing.sh`（头注/退出码/输出格式）

## 改动（3 文件）

1. 新增 `skills/task-planner/scripts/check-solution-card.sh`（已 `chmod +x`）
   - `set -euo pipefail`；头注四要素（What/Why/Usage/退出码 0=PASS/1=FAIL/2=用法或环境错误）
   - Usage: `check-solution-card.sh <plan-dir>`；read-only
   - 逻辑（按 §4）：缺参/非目录→exit 2；`findings.md` 缺失→exit 2（fail-loud）；扫描 `[correct:<id>]` 事件；无事件→`[SOLUTION-CARD] zero-correction PASS events=0 paired=0` exit 0；每事件配对 `[solution-card:<id>]` 块（缺失→FAIL）；卡片校验：候选行 `- 候选N@<层面>` ≥2、@层面去重≥2、每候选 `改动面=` 值非空且非黑名单{小,简单,轻微}、`- verdict:` 行存在；候选跨「约束/真源层」与「产物/实现层」时 verdict 必须含 `uslog:#<数字>`；输出前缀 `[SOLUTION-CARD]`，含 events/paired/逐卡判定/最终 PASS|FAIL。
   - 未新增 config 键；未动 `spec/format-contracts.json`；未动 `templates/`。
2. 修改 `skills/task-planner/config/gate-schedule.tsv`（已先 Read 表头与邻行语义）
   - 追加 1 行：`check-solution-card.sh` | `outcome=COMPLETE` | `enforce` | `修复方案执行（纠正事件后改动产物/真源）` | `纠正事件缺方案对比卡或卡不合格（候选/层面/改动面度量/verdict/uslog锚）`
3. 修改 `skills/task-planner/scripts/lib/cc-main-gates.sh`（已先 Read 文件头注与邻段，照邻居段同通道取 `PLAN_DIR_GUESS`）
   - 在 LEAN-REFINE 段后追加 SOLUTION-CARD 段：门脚本缺失→fail-open + FAILOPEN 留痕（同邻居）；门 rc=1→打印失败并 `exit 1` 阻断终验；门 rc=2（用法/环境错误，如 findings 缺失）→fail-open 留痕（与缺脚本邻居一致降级口径）；`l0_gate_open` 守卫（L0 thin）。

## 语法检查

- `bash -n skills/task-planner/scripts/check-solution-card.sh` → rc=0 (SYNTAX_OK)
- `bash -n skills/task-planner/scripts/lib/cc-main-gates.sh` → rc=0
- `bash -n skills/task-planner/scripts/check-complete.sh` → rc=0

## Fixture 实测（worktree 内 `tmp/sc-fixtures/` 自建）

| fixture | 场景 | 期望 | 实测输出(摘要) | rc |
|---|---|---:|---|---:|
| pos | §3 判例回放正例（配对卡，跨层含 uslog:#8） | PASS | `[SOLUTION-CARD] OK id=c7 candidates=2 layers=产物/实现层,约束/真源层 cross_layer=1` + `RESULT PASS events=1 paired=1` | 0 |
| no-card | 有 `[correct:c9]` 无卡片 | FAIL | `[SOLUTION-CARD] FAIL id=c9 reason=missing-solution-card` + `RESULT FAIL events=1 paired=0 fails=1` | 1 |
| no-event | 无纠正事件 | PASS | `[SOLUTION-CARD] zero-correction PASS events=0 paired=0` | 0 |
| missing-findings | findings.md 缺失 | 环境错误 | `[SOLUTION-CARD] ERROR: findings.md not found (fail-loud): .../findings.md` | 2 |
| cross-missing-uslog | 跨层 verdict 无 uslog 锚 | FAIL | `FAIL id=c2 ... cross_layer=1 reasons=cross-layer-missing-uslog-anchor` + `RESULT FAIL ... fails=1` | 1 |
| bad-metric | 改动面=小（黑名单无度量） | FAIL | `FAIL id=c3 ... reasons=blacklist-metric:小` + `RESULT FAIL ... fails=1` | 1 |

## worktree git 状态（仅本任务 3 文件 + 既有他人改动并存）

`git diff --name-only` → `skills/task-planner/config/gate-schedule.tsv`, `skills/task-planner/scripts/lib/cc-main-gates.sh`
`git ls-files --others --exclude-standard`（本任务相关）→ `skills/task-planner/scripts/check-solution-card.sh`

（注：worktree 内另有既存 M/?? 文件属于他人并行改动，本次未触碰；本回执仅对上述 3 文件负责。）

## blockers / 风险

- 无阻塞。
- 备注：门对 rc=2（findings 缺失/用法错误）按 fail-open 留痕处理，与 LEAN-REFINE/STATE-CONSISTENCY 缺脚本邻居一致，避免误阻断；但 findings 缺失在门脚本单独运行时为 exit 2（fail-loud 可见），符合 §4 “fail-loud 不 fail-open（脚本自身）”与接线降级的分层。若要 rc=2 也阻断终验，可后续收紧一行。
