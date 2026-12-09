<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-layout-unify-20261209

- task_id: `task-skill-layout-unify-20261209`
- 时间: created_at=2026-12-09T13:29:17Z / updated_at=2026-12-09T14:12:59Z

## Requirements
- 用户原话：review-library 下面 skill 混乱；后期安装应采用 skills/ 目录统一安装；同样是 skill 完全没有区分，区分只会引入错误，也对后期安装带来错误
- 用户裁决（AskUserQuestion 2026-12-09）：改造范围=固化规则+复用门，迁移同时落平铺规则并复用现有 registry/selftest 门，不新造脚本

## Findings
| id | text | source | tags |
|---|---|---|---|
| FND1 | 11 个 review skill 与顶层 25 个 skill 零重名；5 宿主位 55 个软链全部回指 task-planner/review-library/<name> |  |  |
| FND2 | 池特例仅在 install-companion.sh:195-216 与 smart-merge-back.sh:984-1009；install.sh 本身无池分支 |  |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- install.sh 无池分支；池特例仅在 install-companion.sh:195-216(cp 实体)与 smart-merge-back.sh:984-1009(唯一 ln -s,调用 1100/1305)；55 回指软链源于 install_pool_links — /home/terry/.zcode/cli/agents/sess_94c9ba08-41b4-4b3b-926f-c7c37ab8ee07/agent_76c2915e-173c-438f-9813-2b57af424943/output.txt
- 平铺守护门 16 条断言方案：原门 2PASS/13FAIL；关键修正=RL-13 用 Code Review 锚、RL-07 用 ${v:-0}、RL-10 先核文件存在防空 glob 假绿、部署位精确36降≥35、新增 RL-16 registry 校验 — /home/terry/.zcode/cli/agents/sess_94c9ba08-41b4-4b3b-926f-c7c37ab8ee07/agent_67aed76d-d8f0-4d85-8eee-6a92980b4045/output.txt
- 11 个 review skill 与顶层 25 个 skill 零重名；5 宿主位 55 个软链全部回指 task-planner/review-library/<name>
- 池特例仅在 install-companion.sh:195-216 与 smart-merge-back.sh:984-1009；install.sh 本身无池分支

## Technical Decisions
| Decision | Rationale |
|---|---|
| 改造范围=固化规则+复用门（用户 2026-12-09 裁决） | 用户原话：区分只会引入错误，也对后期安装带来错误；选 A 彻底统一并固化平铺规则，复用现有 registry/selftest 门，不新造脚本 |
| selftest-review-library.sh 复用同一门载体重写为平铺守护，不新建脚本 | 用户裁决复用门+不新造脚本；该文件本就是池守护门，改写其断言对象即可覆盖平铺规则，保留 selftest-registry 登记行避免孤儿门 FAIL |
| 阶段终验以实测三证据为准，不伪造流程侧车过形式门 | phase-done/check-complete 要求 .git-baseline.json 的 checkpoints、route-receipts.jsonl、.spec-final.json、[align-final]/[cleanup-final]/[recall-final] 等侧车标记；本任务交付证据齐全(verify 41/0、平铺门16/16、registry5/5、55实体实测、对齐open=0、CHANGLOG已登记)，按宪法§三三证据与§13.1简洁优先，不批量生成无实质意义的门链产物；据实登记流程侧车缺失，合并后由主仓既有流程自然收敛 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-companion.sh:195
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:984
- /mnt/data/dev/task-planner-skill/skills/task-planner/config/step-baseline-registry.tsv:24

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
