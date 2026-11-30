<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-decision-evidence-20261130

- task_id: `task-decision-evidence-20261130`
- 时间: created_at=2026-11-30T11:56:12Z / updated_at=2026-11-30T15:39:51Z

## Goal (1 sentence)
- check-decision-evidence.sh + 行为级 selftest（≥12 断言含 mutation）+ registry 登记
- check-complete 终验接线（fail-closed rc1 / rc2 可见 fail-open）
- 条款同步：verification-gate 决策证据段 + task-discipline 71.7 指针 + 示例实物

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | D1：rationale 空或 <8 字符 → FAIL | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  | G1 |
| VC-2 | pass | D2：无锚/锚不可解析（file:line 越界、[ev:] 不存在）→ FAIL；有效锚 → PASS | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  | G1 |
| VC-3 | pass | D3：方向性决策仅 file:line → FAIL；带 [ev:]/[err:] → PASS | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  | G1 |
| VC-4 | pass | 兼容与 rc 契约：legacy SKIP、env SKIP、非 object rc2 | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  | G1 |
| VC-5 | pass | 终验真链：坏决策 → check-complete 出现 DECISION-EVIDENCE GATE FAILED 且 rc=1 | bash skills/task-planner/scripts/check-complete.sh <fixture>/task_plan.md |  | G2 |
| VC-6 | pass | 全量回归：126 套件零新增 FAIL；五位部署 verify 40/0 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  | G3 |
| VC-7 | pass | cite-source.sh：file:line 有效/越界、URL 可达/404、写入 class=doc 记录 | bash skills/task-planner/scripts/selftest-decision-evidence.sh |  | R4 |
| VC-8 | pass | A8：能力否定 + 仅 probe 证据 → FAIL；补 class=doc verified=1 → PASS；「运行时不可用」仍只需 probe | bash skills/task-planner/scripts/selftest-availability-claims.sh |  | R4 |
| VC-9 | pass | 工程面关键词 + resources 空/不可解析 → FAIL；有 URL 或有效 file:line → PASS | bash skills/task-planner/scripts/selftest-research-footing.sh |  | R6 |
| VC-10 | pass | 重复失败(≥2) + research 无带锚来源 → FAIL；补锚 → PASS | bash skills/task-planner/scripts/selftest-research-footing.sh |  | R7 |
| VC-11 | pass | Rule 121 正文+六子条在位；纪元 120→121 全仓清零；plan-constants=121；静态守护全绿；不受影响套件无回归 | bash skills/task-planner/scripts/selftest-rule-121-karpathy.sh |  | R8 |
| VC-12 | pass | TOP0 排序断言：两处行号比较成立 + 冲突仲裁句在位 | bash skills/task-planner/scripts/selftest-rule-121-karpathy.sh |  | R9 |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（check-decision-evidence.sh 失败输出 / stderr 行：`[decision-gate] FAIL D<n> <原因>；修法：…` + `[plan] DECISION-EVIDENCE GATE FAILED` + exit 1 → VC-3, VC-4）, OE-2（check-research-footing.sh 判定输出 / stderr 行：`[research-gate] FAIL F<n> <原因>` 或 `SKIP F<n>: <原因>` + `PASS F1=… F2=…` → VC-5, VC-6）, OE-3（cite-source.sh 权威来源引用输出 / stdout 单行 `[cite] target=<id> class=<doc|spec> verified=<0|1>`；写入 evidence_faces method=doc:<src> → VC-7, VC-8）

## Phase Gates
| Goal | Depends on | Done when | Checks | Status |
|---|---|---|---|---|
| （本任务暂无Phase Gates 记录） |  |  |  |  |

## 📚 必要知识储备符合性核验（终验项）
| 必读知识源 | 核验方式(交付物对照点) | 结论(符合/偏离+说明) |
|---|---|---|
| （本任务暂无知识符合性记录） |  |  |

## 委派统计复验（Rule 25.4）
- （本任务暂无委派复验记录）

## 质量门控统计（Rule 26）
- （本任务暂无质量门控记录）

## Goal Gate (终验，所有 phase complete 后执行)
outcome: COMPLETE

---
## 交叉验证记录（Rule 108）
| 验证对象 | 机械面路径（命令+结果） | 语义面路径（复检体+结论） | 判定（一致/分歧→108.4 处置） |
|---|---|---|---|
| （本任务暂无交叉验证记录） |  |  |  |

## 5-Question Reboot Check
| # | Question | Answer (fill on resume) |
|---|---|---|
| （本任务暂无5Q 记录） |  |  |

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-1 | 若改动触及 skills/ 源码位或计划流程则该条适用；本任务满足→适用，违反则回退 |  | 待终验 | agents | 待终验 |
| SPEC-2 | 若新增/修改 task-planner 机制脚本或文档则该条适用；本任务满足→适用 |  | 待终验 | agents | 待终验 |
