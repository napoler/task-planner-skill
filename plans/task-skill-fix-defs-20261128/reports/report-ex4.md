# report-ex4: 委派率 floor 裸圈号口径对齐（task-skill-templates-p4）

## 改动
- `skills/task-planner/scripts/check-complete.sh:563-575`：白名单豁免 regex 扩展 `白名单[①②③④⑤⑥]|[①②③④⑤⑥]|...`；承认裸圈号①-⑥与 check-delegation(:456-464) 同口径。新增注释记录根因/原行为/现行为。未改 floor 数值、未改 verdict 判定、未改输出文案。
- `skills/task-planner/scripts/selftest-delegation.sh:518-626`：新增 `T_BARE_CIRCLE_OK` 正例与 `T_BARE_CIRCLE_NEG` 负例 mutation；未改现有 T01-T22/T_MEM/T_RATE_* 断言。

## 根因
- `check-delegation.sh:456-464`：主进程 reason 含裸圈号 `①|②|③|④|⑤|⑥|白名单[1-6]` → `self_declared=0`（不计 violation）。
- `check-complete.sh:567-569`（原）：rate<floor 豁免 regex 仅认 `白名单[①②③④⑤⑥]`+关键词，裸 `⑥综合裁决类...` 不命中 → `verdict=ok/violations=0/rate=0.667` 仍 hard FAIL。

## 正例实测（T_BARE_CIRCLE_OK）
- fixture：3 phase，2 delegated(executor)+1 main_direct `主进程（⑥综合裁决类：汇总子代理产出并裁决）`，rate=0.667<floor。
- `check-delegation.sh stats`：rc=0, verdict=ok, violations=[], self_declared=0, delegation_rate=0.667。
- `check-complete.sh`：rc=1（其他门环境因素），输出含 `DELEGATION RATE WHITELIST-EXEMPT ... rate=0.667 < floor=0.7 ...`，**不含** `DELEGATION GATE FAILED`。

## 负例实测（T_BARE_CIRCLE_NEG）
- mutation：同 plan，仅 reason 改为 `主进程（我自己汇总一下）`（无圈号/白名单关键词）。
- `check-delegation.sh stats`：rc=1, 含 `"type":"self_declared_reason"`。
- `check-complete.sh`：rc=1，输出含 `DELEGATION GATE FAILED (Rule 25.4 / task-v055)`；证明未 blanket 放行。

## 验证
- `bash -n skills/task-planner/scripts/check-complete.sh`：PASS
- `bash -n skills/task-planner/scripts/selftest-delegation.sh`：PASS
- `bash skills/task-planner/scripts/selftest-delegation.sh`：Total 49, PASS=49, FAIL=0
- 旧锚点保持：`DELEGATION GATE FAILED (Rule 25.4 / task-v055)` @check-complete.sh:590；`DELEGATION RATE WHITELIST-EXEMPT ...` @:575；`exit (r+0 < f+0)` 计数=1 @:556。
