<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-skill-step-baseline-20261129

- task_id: `task-skill-step-baseline-20261129`
- 时间: created_at=2026-11-28T18:40:53Z / updated_at=2026-11-28T20:43:55Z

## Goal (1 sentence)
- 22 个技能 SKILL.md 全部含交付前必要步骤块（4 锚齐备）
- Rule 120 条款+共享 SOP+22 行注册表落地
- 机器门 step_baseline_gate + config 档位 + 判别性 selftest 落地
- 规则索引/区间级联对齐（1-120）与部署五位生效

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 注册表 22 条且每条指向真实技能目录（repo 侧 22/22） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-01" && echo PASS | SB-01 PASS: 注册表数据行=22，三列完整，22 技能目录均存在（部署位同脚本 6/0 PASS） |  |
| VC-2 | pass | 注册表中每个技能 SKILL.md 四锚齐备，输出 22/22 PASS | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-02" && echo PASS | SB-02 PASS: 四锚齐备，命中计数=22 |  |
| VC-3 | pass | 门判别性实跑：齐锚 enforce rc=0；删一技能锚 rc=1；off/warn rc=0（禁 grep 冒充） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh 2>&1 ｜ grep -E "^\[PASS\] SB-0[3-5]" ｜ wc -l ｜ grep -qx 3 && echo PASS | SB-03/04/05 PASS：齐锚 enforce rc=0、mutation 删锚 rc=1、off/warn rc=0（mktemp 夹具实跑） |  |
| VC-4 | pass | selftest-skill-step-baseline.sh 全 PASS 且 0 FAIL | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/selftest-skill-step-baseline.sh >/dev/null 2>&1 && echo PASS | selftest-skill-step-baseline.sh: Total 6 PASS=6 FAIL=0（repo 与 ~/.zcode 部署位各跑一次均 6/0） |  |
| VC-5 | pass | 规则区间级联对齐：宣言面（排除 # 注释迁移注记）无残留 1-117 声明；唯一白名单=selftest-context-pressure.sh 中「Rules 1-117｜Rules 1-120」兼容别名（正则备选，非纪元宣言）；SKILL.md 含 Rules 1-120 | cd /mnt/data/dev/task-planner-skill && test -z "$(grep -rn 1-117 skills/ AGENTS.md CLAUDE.md README_zh.md 2>/dev/null ｜ grep -vE ":[[:space:]]*#｜<!--" ｜ grep -v "Rules 1-117｜Rules 1-120")" && grep -q "Rules 1-120" skills/task-planner/SKILL.md && echo PASS | grep 1-117 宣言面零残留（唯一白名单=CP c2 兼容别名）+ SKILL.md Rules 1-120 命中 → PASS |  |
| VC-6 | pass | 五位部署各含四锚+STEP-BASELINE GATE+config 键，逐位 diff 判向零漂移 | cd /mnt/data/dev/task-planner-skill && for d in /home/terry/.zcode/skills /home/terry/.claude/skills /home/terry/.config/opencode/skills /home/terry/.cursor/skills /home/terry/.agents/skills; do grep -qF "交付前必要步骤" "$d/md-edit-ops/SKILL.md" ｜｜ exit 1; grep -qF "step_baseline_gate" "$d/task-planner/scripts/check-complete.sh" ｜｜ exit 1; grep -qF "step_baseline_enforce" "$d/task-planner/config.json" ｜｜ exit 1; done; echo PASS | 五位（zcode/claude/opencode/cursor/agents）：md-edit-ops 锚=1、task-planner 锚=1、gate=2、key=1；smart-merge-back 报 IDENTICAL |  |
| VC-7 | pass | 全量 selftest 回归 FAIL 数等于改动前基线（基线执行期记录于 progress） | cd /mnt/data/dev/task-planner-skill && bash skills/task-planner/scripts/run-selftests.sh --fresh 2>&1 ｜ grep -c "^\[FAIL\]" | run-selftests --fresh: Total 125 PASS=124 FAIL=1（唯一 FAIL=selftest-execution-stability，与改动前基线一致，零新增） |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（技能 SKILL.md「交付前必要步骤」块（22 个技能统一结构） / Markdown → VC-2）, OE-2（step-baseline-registry.tsv 注册表（22 行） / TSV → VC-1）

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
| SPEC-1 | grep -qF 部署位 AGENTS.md | grep -qF 派生物 AGENTS.md && grep -qF 部署位 AGENTS.md | AGENTS.md:18 部署位=派生物条文在位；本任务 5 位部署后 verify 29 pass/2 fail(预存 hooks 检查) 且五位锚/门/键齐备 | AGENTS.md:18 | PASS |
| SPEC-2 | grep -qE 1-[0-9]+ CLAUDE.md | grep -qE Rules.1-[0-9]+ CLAUDE.md | CLAUDE.md:35 已对齐 Rules 1-120；grep 1-120 CLAUDE.md=1 | CLAUDE.md:35 | PASS |
| SPEC-3 | grep -qF 103.6 skills/task-dispatch/references/critical-rules-dispatch.md | grep -qF 同步完整性审查 skills/task-dispatch/references/critical-rules-dispatch.md | Rule 103.6 四族清单已落 findings F3 并逐项核对（部署镜像位 P7 实测 IDENTICAL） | skills/task-dispatch/references/critical-rules-dispatch.md:249 | PASS |
| SPEC-4 | grep -qF 84.4 skills/verification-gate/references/critical-rules-verification.md | grep -qF 84.4 skills/verification-gate/references/critical-rules-verification.md | 子代理产出全部 Read 复核（P2/P3 A/B/C/P5 均抽查实文） | skills/verification-gate/references/critical-rules-verification.md:17 | PASS |
| SPEC-5 | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | grep -qF selftest-registry skills/task-planner/scripts/run-selftests.sh | selftest-registry.tsv 登记 selftest-skill-step-baseline.sh；registry 自检 126/126 PASS | skills/task-planner/scripts/run-selftests.sh:22 | PASS |
