<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-residual-fix-20261201

- task_id: `task-residual-fix-20261201`
- 时间: created_at=2026-11-30T16:21:46Z / updated_at=2026-11-30T18:57:20Z

## Goal (1 sentence)
- 6 类遗留全部有机器可验证纠正（每条 VC 可复跑）
- 不削弱既有门判定力：全量回归 129/129 零新增 FAIL
- 部署位形态实测：五位 SKILL.md 可见 TOP0 + verify 40/0

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 97.10.3 含结构化方向正则；A8 名词表含 端点/SDK/协议（part10 与 vg#11） | grep -c 结构化方向正则 skills/task-discipline/references/critical-rules-discipline-part10.md; grep -c 端点/SDK/协议 skills/task-discipline/references/critical-rules-discipline-part10.md; grep -c 端点/SDK/协议 skills/verification-gate/SKILL.md |  |  |
| VC-2 | pass | check-complete 纠正提醒恢复全角括号；可用性门块注释改为活动计划确认后 | grep -n 规则 98/97.8 skills/task-planner/scripts/check-complete.sh; grep -n 活动计划确认后 skills/task-planner/scripts/check-complete.sh |  |  |
| VC-3 | pass | 三门 SKIP 时输出 WARN 审计行并写明须在 decisions 登记理由 | env AVAIL_GATE_SKIP=1 bash skills/task-planner/scripts/check-availability-claims.sh /tmp/noexist 2>&1 ｜ grep WARN; env DECISION_GATE_SKIP=1 bash skills/task-planner/scripts/check-decision-evidence.sh /tmp/noexist 2>&1 ｜ grep WARN; env RESEARCH_FOOTING_SKIP=1 bash skills/task-planner/scripts/check-research-footing.sh /tmp/noexist 2>&1 ｜ grep WARN |  |  |
| VC-4 | pending | 旧计划 created_at<2026-12-01 在 FORCE_PLANS=1 下实际判定而非 SKIP（DE-22/RF-27/AC-88 三态断言） | bash skills/task-planner/scripts/selftest-decision-evidence.sh 2>&1 ｜ tail -1 ｜ grep -q PASS=22 && bash skills/task-planner/scripts/selftest-research-footing.sh 2>&1 ｜ tail -1 ｜ grep -q PASS=27 && bash skills/task-planner/scripts/selftest-availability-claims.sh 2>&1 ｜ tail -1 ｜ grep -q PASS=88 |  |  |
| VC-5 | pass | TOP0 与 121.6 仲裁口径一致且 selftest 断言 | bash skills/task-planner/scripts/selftest-rule-121-karpathy.sh 2>&1 ｜ tail -2 |  |  |
| VC-6 | pass | 仓库根 AGENTS.md 纪元 1-121 且无 1-120 残留 | grep -c 1-120 AGENTS.md; grep -c 1-121 AGENTS.md |  |  |
| VC-7 | pass | install-stub.sh 含 TOP0；五位部署位 SKILL.md grep TOP0 均≥1；verify 40/0 | grep -c TOP0 skills/task-planner/lib/install-stub.sh; grep -c TOP0 ~/.zcode/skills/task-planner/SKILL.md ~/.claude/skills/task-planner/SKILL.md ~/.config/opencode/skills/task-planner/SKILL.md ~/.cursor/skills/task-planner/SKILL.md ~/.agents/skills/task-planner/SKILL.md |  |  |
| VC-8 | pass | 全量回归 129 套件零新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --fresh ｜ tail -1 |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（三门 SKIP 审计行 / stderr 行 `[<prefix>] WARN SKIP <ENV>=1 绕过本门；本次 SKIP 须在 decisions 登记理由（未被机器校验）`，rc 仍 0 → VC-3）, OE-2（FORCE_PLANS 解除 legacy 截止输出 / `[<prefix>] WARN FORCE_PLANS=1 已解除 legacy 截止（created_at=<日期>），判定照常执行` + 正常判据行 → VC-4）, OE-3（部署薄壳 SKILL.md TOP0 段 / 薄壳 body 首段区块：`## TOP0 第一原则（Rule 121 编码行为六原则 — 排序优先于一切其它规则）` 位于 `## 核心执行引擎` 之前 → VC-7）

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
