<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-authority-inversion-gate-20261206

- task_id: `task-authority-inversion-gate-20261206`
- 时间: created_at=2026-12-05T17:46:04Z / updated_at=2026-12-05T19:03:31Z

## Goal (1 sentence)
- 条款+门+selftest 就位且判例回放正负控制成立（无审计取代宣告被拒锁）
- 用户裁决入 auth-forbidden 且账本自洽
- 既有 selftest 无回归+部署位形态实测通过

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 条款 80.14 在位且含意图转译不豁免锚（SPEC-1 判定式） | grep -nF "80.14 **权威倒置封堵" skills/task-planner/references/critical-rules-part03.md && grep -c "意图转译不豁免" skills/task-planner/references/critical-rules-part03.md |  |  |
| VC-2 | pass | selftest-authority-inversion.sh 全 PASS（含静态锚） | bash skills/task-planner/scripts/selftest-authority-inversion.sh |  |  |
| VC-3 | pass | 事故形态判例回放负控制成立（fixture 无审计→门拒锁）+正控制（补 supersede 审计→PASS） | bash skills/task-planner/scripts/selftest-authority-inversion.sh（AI-BEHAV 断言组全 PASS） |  |  |
| VC-4 | pass | check-complete 链 GATE 接线在位（SPEC-2 判定式） | grep -n "AUTHORITY-INVERSION GATE" skills/task-planner/scripts/lib/cc-main-gates.sh |  |  |
| VC-5 | pass | authority 登记成功且账本自洽 | python3 skills/authority-ledger/scripts/authorityctl.py check |  |  |
| VC-6 | pass | C1-C8 实测留痕在位 | grep -n "C8" examples/authority-inversion-gate/review.md |  |  |
| VC-7 | pass | 既有 authority 相关 selftest 无回归 | bash skills/task-planner/scripts/run-selftests.sh --only authority |  |  |
| VC-8 | pass | 部署位形态实测通过 | TASK_PLANNER_ROOT=$HOME/.zcode/skills/task-planner bash skills/task-planner/lib/verify.sh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（Rule 80.14 条款（critical-rules-part03.md Rule 80 块内 80.13 之后） / markdown 条款段（单条 ### Rule 80 内子条 bullet） → VC-1）, OE-2（机器门拒锁输出（check-authority-inversion.sh enforce 档） / stdout 形态 → VC-3）, OE-3（selftest-authority-inversion.sh PASS 形态 / stdout → VC-2）, OE-4（authority 禁令条目（auth-forbidden 分片） / JSONL 条目 → VC-5）, OE-5（examples/authority-inversion-gate/review.md C1-C8 审查表 / markdown 表（命令+预期+实测输出） → VC-6）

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
- （本任务暂无Goal Gate 记录）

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
| SPEC-1 | SPEC-1 判定式：grep -nF 80.14 权威倒置封堵 part03 rc=0 且 grep -c 意图转译不豁免 输出>=1 →PASS；任一 grep rc!=0 →FAIL | bash skills/task-planner/scripts/check-authority-inversion.sh 语义锚 | C1 实测：双锚命中行 36+计数 1（evidence/VC-1.out）；selftest AI-CLAUSE 全 PASS | skills/task-planner/references/critical-rules-part03.md:36 | PASS |
| SPEC-2 | SPEC-2 判定式：grep 唯一写入口 CLAUDE.md rc=0 且 render rc=0 →PASS；任一 rc!=0 →FAIL | grep -n AUTHORITY-INVERSION GATE cc-main-gates.sh | C7 实测：wiring 命中 1598 行且链上 [auth-inversion] OK PASS tier=warn（evidence/VC-4-wiring.out） | skills/task-planner/scripts/lib/cc-main-gates.sh:1598 | PASS |
