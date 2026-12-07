# 历史裁决召回（DECISION-RECALL）门：产出实物与审查清单

> 本目录回答两个问题：**召回卡长什么样 / 门如何判定**、**后期如何审查**。
> 证据采集：2026-12-07，worktree `wt/task-decision-recall-gate-20261207`。
> 实物来源：`fixtures/positive/`（合法双锚卡）与 `fixtures/negative/`（否锚复发卡）为最小化通用 fixture；真实判例回放只读取 StoryLab uslog，不写业务文件。

## 1. 实物来源声明

| 项 | 值 |
|---|---|
| 条款真源 | `skills/task-discipline/references/critical-rules-discipline-part03.md` Rule 32.2/32.5（否定面强制扩源 + 行为门）<br>`skills/task-planner/references/critical-rules-part06.md` Rule 122.1/122.2（第四源 + 第五禁）<br>`skills/task-planner/references/critical-rules-part03.md` Rule 80.8/80.12（第五消费时点） |
| 召回助手 | `skills/task-planner/scripts/decision-recall.py --plan-dir <dir> [--topic <词>] [--format json|md]`（Python 标准库；只输出肯定/否定锚，不写盘） |
| 被测门 | `skills/task-planner/scripts/check-decision-recall.sh <plan-dir>`；0=PASS / 1=FAIL / 2=用法或环境错误 |
| 正负控制 | `skills/task-planner/scripts/selftest-decision-recall.sh`（T1–T17；含跨计划否定、候选↔否锚独立命中、短 quote 伪造、词表同源、末条 flush、真实判例定向） |
| fixture | `fixtures/positive/case/`、`fixtures/negative/case/`（各含 uslog + findings；项目根含第二份计划 uslog 与 active forbidden） |

## 2. 召回卡形态（通用结构，判例细节不写进机制）

```markdown
- [correct:c1] <纠正/缺陷事件>
- [decision-recall:c1] 历史裁决召回卡
  - scan_manifest: uslogs=<N> authority=checked
  - anchor@POSITIVE: source=<path>#<N> | quote=<逐字原话>
  - anchor@NEGATIVE: source=<path>#<N> | quote=<逐字原话> | terms=<逐字出自 quote 的命中词,逗号分隔>
  - candidate:<名称> | compatibility=<与锚的关系> | 改动面=<度量> | verdict=LEGAL|ILLEGAL
  - verdict: 选候选<编号>(<名称>)
```

门的断言：① `uslogs=` 不得少于项目实际 uslog 数且 ≥2（堵「只读当前计划」）；② **任一**项目 uslog 有否定裁决时必须含 NEGATIVE 锚（堵「只召回肯定面」）；③ 每个 quote 归一化 `> ` 前缀/换行后必须能在 source 文件逐字命中，且 source 必须在项目根内、不得指向派生视图（防转译/自引用/根外造假）；④ NEGATIVE 锚必须给 `terms=`，且每个 term 逐字出自 quote——**候选文本命中任一 term 即判否锚复发，自报 `verdict=LEGAL` 无效**（大小写不敏感）；⑤ 非法候选不得被 verdict 选中；⑥ active forbidden 必须声明已检；候选还必须有带数字的改动面度量（堵简单任务扩面）。

## 3. 审查命令与判据（C1–C8，全部实跑）

| # | 命令 | 预期 | 实测输出 |
|---|---|---|---|
| C1 | `grep -nF '否定面强制扩源' skills/task-discipline/references/critical-rules-discipline-part03.md` | Rule 32.2 扩源在位 | `25:32.2 ... **否定面强制扩源（2026-12-07 ...）**：禁令源另须含 ①当前计划 user-session-log.md 全量否决/纠正原话；②同项目 plans/*/user-session-log.md 同主题否定条目 ...` (rc=0) |
| C2 | `grep -nF '否锚复发' skills/task-planner/references/critical-rules-part06.md` | Rule 122.2 第五禁在位 | `24:122.2 ... ⑤ **否锚复发（2026-12-07 补）**：候选命中 Rule 32 已否决方案 / authority forbidden / 跨计划否定原话 ... 即非法 ...` (rc=0) |
| C3 | `grep -nF 'check-decision-recall.sh' skills/task-planner/config/gate-schedule.tsv` | 门位声明在位 | `14:check-decision-recall.sh	outcome=COMPLETE	enforce	方案/选项呈报与修复执行（纠正事件后）	缺召回卡/跨任务 uslog 漏扫/否定锚缺失/否锚复发/无改动面度量/forbidden 未检` (rc=0) |
| C4 | `grep -nF 'DECISION-RECALL GATE' skills/task-planner/scripts/check-complete.sh` | 终验接线在位 | `232:# [2026-12-07 task-decision-recall-gate-20261207] DECISION-RECALL GATE（Rule 32.2 / 122.2）` (rc=0) |
| C5 | `bash skills/task-planner/scripts/selftest-decision-recall.sh` | 21/21 PASS | `TOTAL=21 PASS=21 FAIL=0` (rc=0) |
| C6 | `python3 skills/task-planner/scripts/decision-recall.py --plan-dir /mnt/data/dev/StoryLab/plans/task-diaoyou-prose-rederive-001 --topic '发言人,说到,铆钉,机械标记,明确指认' --format md` | 肯定面与否定面同时召回、极性正确 | `- 扫描 uslog=95 authority=0`；`NEG-3@NEGATIVE | source=.../prose-rederive-001/user-session-log.md#4 | 完全错误 我要求的的是明确指明发言人 现在被恶意删除改为毫无意义的 "说到:" ... 是恶意引导`；`POS-2@POSITIVE | source=.../first-batch-entry-001/user-session-log.md#11 | ... 应该铆钉说话人 ... 需要在skill中定下来撰写小说的格式 ...` (rc=0) |
| C7 | `bash skills/task-planner/scripts/check-decision-recall.sh examples/decision-recall/fixtures/positive/case` | rc=0 | `[DECISION-RECALL] OK id=c1 uslogs=3 neg_anchors=1` / `[DECISION-RECALL] RESULT PASS events=1 paired=1` (rc=0) |
| C8 | `bash skills/task-planner/scripts/check-decision-recall.sh examples/decision-recall/fixtures/negative/case` | rc=1，否锚复发被点名 | `[DECISION-RECALL] FAIL id=c1 reasons=verdict-selects-illegal:机械标记` / `[DECISION-RECALL] RESULT FAIL events=1 paired=1 fails=1` (rc=1) |

**PASS 标准**：C1–C4 锚在位；C5/C6/C7 rc=0；C8 rc=1 且命中 `verdict-selects-illegal`。任一不符即不得声称门通过。

## 4. 后期固定流程（变更后必跑）

1. 变更 Rule 32/122/80.8/80.12 条款、`decision-recall.py` 或 `check-decision-recall.sh` 判定逻辑后，重跑本表 C1–C8，逐条比对输出与 rc。
2. 同步跑 `bash skills/task-planner/scripts/selftest-decision-recall.sh`、`bash skills/task-planner/scripts/selftest-veto.sh`（Rule 32 既有静态守护）与 `bash skills/task-planner/scripts/selftest-solution-card.sh`（相邻纠正门回归）。
3. C8 的「必须 FAIL」语义不可反转：已否方案被 verdict 选中必须拦截；C7 的合法双锚 PASS 不可误伤。
4. 召回助手分类面修正（否定关键词/镜像块排除）必须重新跑 C6 判例回放，确认肯定面不被误判为否定面。
