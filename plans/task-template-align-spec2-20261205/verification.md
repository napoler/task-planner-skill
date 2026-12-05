<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-template-align-spec2-20261205

- task_id: `task-template-align-spec2-20261205`
- 时间: created_at=2026-12-05T15:33:13Z / updated_at=2026-12-05T17:30:31Z

## Goal (1 sentence)
- 模板规范三缺口清零：W1 article-batch 数据样例迁出受管 templates/json（TJ-01a/TJ-02a 回绿）；W2 .zcode/plan-templates/rule-clause-cascade-type.md 补 spec_version=2 lineage 头+调研两块（对齐 kit spec v2）；W3 selftest-template-retrofit TR-06 target 动态化（current+1）；守卫+selftest 全绿

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | SPEC-2（SOP 守卫复验口径）：scan-template-spec.sh 无参 rc=0 且 OUTDATED: 0；selftest-template-json TJ-01a=35 份 PASS、TJ-02a 顶层键白名单 PASS（article-batch 迁出后） | bash skills/plan-template-kit/scripts/scan-template-spec.sh && bash skills/task-planner/scripts/selftest-template-json.sh |  |  |
| VC-2 | pass | selftest-template-retrofit Total:8 PASS=8 FAIL=0（TR-06 以 target=current+1 动态模拟 PASS） | bash skills/task-planner/scripts/selftest-template-retrofit.sh |  |  |
| VC-3 | pass | SPEC-1+SPEC-3（kit v2 生成规范+lineage 契约）：.zcode/plan-templates/rule-clause-cascade-type.md 含 template-lineage 头且 spec_version=2；含「🔍 本地调研」「🌐 网络调研」两块且带执行载体三要素标注 | grep -c template-lineage .zcode/plan-templates/rule-clause-cascade-type.md && grep -c 本地调研 .zcode/plan-templates/rule-clause-cascade-type.md && grep -c 网络调研 .zcode/plan-templates/rule-clause-cascade-type.md |  |  |
| VC-4 | pass | SPEC-4（AGENTS.md 源码位置/worktree/示例实物条款）：引用面更新 plan-workflow-part04.md 指向 examples/ 新路径且旧路径零残留；6 模板 selftest+research-first 全绿；bash -n rc=0 | bash skills/task-planner/scripts/selftest-template-retrofit.sh && for t in template-json template-lifecycle template-principles template-sense spec-baseline format-contract; do bash skills/task-planner/scripts/selftest-$t.sh >/dev/null ｜｜ exit 1; done && bash skills/task-planner/scripts/selftest-research-first.sh >/dev/null && bash -n skills/task-planner/scripts/selftest-template-retrofit.sh |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：EX-1（W1 迁移后治理面自检输出 / selftest 文本 → VC-1）, EX-2（W2 rule-clause-cascade-type.md 头部+调研两块 / markdown 片段 → VC-3）, EX-3（W3 TR-06 动态化后断言输出 / selftest 文本 → VC-2）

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
verified: check-complete rc=0 @2026-12-05T17:30:31Z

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
| SPEC-1 | grep 本地调研/网络调研 命中且含三要素标注 |  | worktree+主仓 grep:本地调研/网络调研 各1命中,三要素标注齐(证据 evidence/VC-3.out) | skills/plan-template-kit/SKILL.md:31 | PASS |
| SPEC-2 | scan-template-spec.sh rc=0 且 OUTDATED: 0 |  | scan rc=0 OUTDATED:0;retrofit TR-06 动态 target=3 8/8(证据 evidence/VC-1.out VC-2.out) | skills/plan-template-kit/references/retrofit-sop.md:3,9,11 | PASS |
| SPEC-3 | grep template-lineage 命中且 spec_version=2 |  | rule-clause-cascade-type.md lineage 头 spec_version=2 与 JSON meta 一致(证据 evidence/VC-3.out) | skills/task-planner/spec/format-contracts.json:281 | PASS |
| SPEC-4 | grep -cF 'templates/json/article-batch' ==0 且 grep -cF 'examples/article-batch-data' ≥1 且 git worktree list 无 wt/task-template-align-spec2 残留 |  | 旧路径功能面零残留+part04 新路径引用+merge 661ba789+worktree/分支已清(证据 evidence/VC-4.out) | AGENTS.md:2,4,6 | PASS |
