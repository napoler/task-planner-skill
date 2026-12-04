<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-format-contract-spec-20261205

- task_id: `task-format-contract-spec-20261205`
- 时间: created_at=2026-12-04T17:48:10Z / updated_at=2026-12-04T19:07:03Z

## Goal (1 sentence)
- 通用机制：格式契约 JSON 权威源+SKILL.md 加载初期内联(源+薄壳)+三方 sha 锚同源门+selftest+条款+部署实测；禁 SU1 点状补丁/单一域特化/改既有门 fail-closed 语义

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| V1 | pass | python3 scripts/spec-contract.py check 四项全绿：JSON 自洽+源 SKILL.md 嵌入段 sha+install-stub.sh 嵌入段 sha+enforced_by 门正则在位 | python3 skills/task-planner/scripts/spec-contract.py check | check 4/4 rc=0 实跑×3轮 |  |
| V2 | pass | 负例回放：含 ｜ SU1 ｜ 行计划被 check-plan-dispatch.sh 判违规、｜ S1 ｜ 行计划通过（task-v076 判例复现） | bash skills/task-planner/scripts/selftest-format-contract.sh | selftest FC-03 SU1负例+FC-04 S1正例（6/6） |  |
| V3 | pass | install.sh 部署后 zcode 部署位薄壳 SKILL.md 含内联区块且 sha 锚匹配；TASK_PLANNER_ROOT=源仓 verify.sh 0 fail | grep -c SPEC-INLINE:BEGIN ~/.zcode/skills/task-planner/SKILL.md | 五部署位薄壳区块在位（zcode L16）；verify 40/1（fail=旧任务mtime陈旧非本任务） |  |
| V4 | pass | selftest-format-contract.sh 全绿且 run-selftests.sh 相关既有子集回归不破 | bash skills/task-planner/scripts/run-selftests.sh --only format-contract | format-contract 6/6+plan-dispatch 12/12+conclusion 24/24 |  |
| V5 | pass | 终验强制对齐零丢弃：skill 四族关联面+根文档纪元×7处+五部署位+引用面核对（align-final F7 留痕） | grep -c 'Rule 128' skills/task-planner/references/critical-rules.md | F7 align-final 清单+五部署位 grep 验证+主仓复验 |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：（无 —— 若无格式交付物请写 none-justified 理由）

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
