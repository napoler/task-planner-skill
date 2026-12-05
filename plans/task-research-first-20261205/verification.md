<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-research-first-20261205

- task_id: `task-research-first-20261205`
- 时间: created_at=2026-12-05T01:18:25Z / updated_at=2026-12-05T03:49:51Z

## Goal (1 sentence)
- 门层：F4 第三出口 PASS(in-repo-sufficient) + F7 wheel-check enforce 落地并接线 gate-schedule
- 规则层：Rule 130 调研先行与来源等价落地 + 索引/计数联动 + Rule 97.9 F4 出口描述更新
- 模板层：36 JSON + 31 MD 注入本地/网络调研两块（区块含规格/工具/skill 执行载体标注）+ kit spec_version=2 + Rule 34.2 三点登记
- kit 生成规范固化「区块须标注执行载体三要素」+ plan-writer 契约补两块必填
- 验证与交付：selftest 全绿+全量回归零新增 FAIL + 示例实物 + 部署 verify 对账

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | F4 内仓声明 fixture → PASS(in-repo-sufficient) rc=0；同 fixture 去 decisions 声明 → FAIL F4 rc=1 | bash skills/task-planner/scripts/selftest-research-footing-130.sh（含 T-F4 正/负例断言） |  |  |
| VC-2 | pass | F7：有 wheel-check 条目 PASS；工程面无 wheel-check FAIL rc=1；legacy(created_at<上线日) SKIP；网络不可用等价（本地锚+参考声明）PASS | bash skills/task-planner/scripts/selftest-research-footing-130.sh（T-F7 断言组） |  |  |
| VC-3 | pass | 36 JSON + 31 MD 模板两块在位且区块含规格/工具/skill 执行载体标注，守卫零缺失（SPEC-1 用户裁决绑定） | bash skills/task-planner/scripts/scan-template-spec.sh（新增检查项 rc=0 零缺失） |  |  |
| VC-4 | pass | kit spec_version=2 对账：SKILL.md 头部/principle-template-registry/lineage 头三处一致 | grep spec_version=2 三处锚 + selftest 模板守卫断言 |  |  |
| VC-5 | pass | 相关 selftest 全绿 + 全量回归与动工前基线对比零新增 FAIL | bash skills/task-planner/scripts/run-selftests.sh --fresh；对比基线 FAIL 集 |  |  |
| VC-6 | pass | 部署闭环：语法检查过 + install.sh + verify.sh N pass/0 fail + 部署位与源码逐位对账 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |  |
| VC-7 | pass | 示例实物 examples/research-first/review.md 在位：含 C1-Cn 审查命令+至少 1 负控制+实测输出 | bash examples/research-first/review.md 中 C 命令逐条复跑 |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（F4/F7 门判定输出 / text → VC-1, VC-2）, OE-2（调研两块模板区块 / markdown → VC-3）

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
verified: check-complete rc=0 @2026-12-05T03:49:51Z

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
| SPEC-1 | grep -c "🔍 本地调研" <每个模板> >= 1 且 grep -c "🌐 网络调研" >= 1（33 JSON+31 MD 全过=0 缺失） | grep -c "🔍 本地调研" <每个模板> >= 1（33 JSON+31 MD 全过） | 实测 JSON=33/33 MD=32/31 全含两块（selftest-research-footing-130 T7/T8 断言承载） | plans/task-research-first-20261205/user-session-log.md:50 | PASS |
