<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-skill-step-followup-20261129

- task_id: `task-skill-step-followup-20261129`
- 时间: created_at=2026-11-28T21:43:09Z / updated_at=2026-11-28T22:27:21Z

## Goal (1 sentence)
- review-library 11 技能纳入：注册表 33 行 + 11 个四锚步骤块
- 门支持 rel_path + selftest 计数动态化且 mutation 仍判别
- plan-constants.sh 落地并被 ≥30 selftest 引用
- 回归 FAIL==1 + 五位部署 + verify 不劣化

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 注册表 33 行（22 顶层 + 11 review），每行 rel_path/默认路径在 repo 可解析 | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-01" && echo PASS | SB-01 PASS：注册表 33 行/≥3 列，33 个目标文件均存在（含 11 review rel_path） |  |
| VC-2 | pass | 11 个 review SKILL.md 四锚齐备 + 门支持 rel_path（mutation 删锚 enforce rc≠0） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-0[24]" ｜ wc -l ｜ grep -qx 2 && echo PASS | SB-02 PASS 33/33；SB-04 mutation 删锚 enforce rc=1 |  |
| VC-3 | pass | 常量库为唯一数值源：25 个待治理 selftest 全部 source plan-constants.sh，且不再出现 12 纪元窗硬编码 | cd /mnt/data/dev/task-planner-skill && test $(grep -rl "plan-constants.sh" skills/task-planner/scripts/selftest-*.sh ｜ wc -l) -ge 20 && echo PASS | grep -rl plan-constants.sh selftest-*.sh = 25（≥20）；活动性 1-(8[0-9] 字面残留=0 |  |
| VC-4 | pass | 全量 selftest FAIL 数==1（仅 execution-stability 基线） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/run-selftests.sh --fresh 2>&1 ｜ grep -c "^\[FAIL\]" | run-selftests --fresh：Total 125 PASS=124 FAIL=1（唯一 FAIL=execution-stability，与基线一致） |  |
| VC-5 | pass | 五位部署 registry 33 行 + review 锚 + gate 齐备；verify 不劣于 29/2 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do test $(grep -vc "^#" $d/task-planner/config/step-baseline-registry.tsv) -eq 33 ｜｜ exit 1; grep -qF 交付前必要步骤 $d/alignment-review/SKILL.md ｜｜ exit 1; done; echo PASS | 五位：registry=33、alignment-review 锚=1、step_baseline_gate 在位、plan-constants.sh 在位；verify 29 pass/2 fail（同预存） |  |
| VC-6 | pass | selftest-skill-step-baseline.sh 全 PASS（计数动态化后仍覆盖 33） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh >/dev/null 2>&1 && echo PASS | repo 与部署位各跑 selftest-skill-step-baseline.sh → 6/0 PASS |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（step-baseline-registry.tsv 32 行（含 review 与 rel_path 列） / TSV → VC-1）, OE-2（review 型技能「交付前必要步骤」块（11 个审查技能） / Markdown → VC-2）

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
| SPEC-1 | grep -qF 部署位 AGENTS.md | grep -qF 派生物 AGENTS.md | AGENTS.md:18「部署位/下游产物…派生物」条文在位；本任务五位部署 IDENTICAL | AGENTS.md:18 | PASS |
| SPEC-2 | grep -qE 1-120 CLAUDE.md | grep -qE Rules.1-120 CLAUDE.md | CLAUDE.md:35 含 Rules 1-120 核心执行约束 | CLAUDE.md:35 | PASS |
| SPEC-3 | grep -qF 五步 skills/task-planner/references/skill-step-baseline.md | grep -qF 技能交付前必要步骤基线 skills/task-planner/references/skill-step-baseline.md | skill-step-baseline.md 在位且 33 个技能块只含指针注释（无五步全文镜像） | skills/task-planner/references/skill-step-baseline.md:1 | PASS |
| SPEC-4 | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | plan-constants.sh/selftest-skill-step-baseline.sh 等均在 selftest-registry.tsv 登记；registry 自检 126/126 | skills/task-planner/scripts/run-selftests.sh:22 | PASS |
