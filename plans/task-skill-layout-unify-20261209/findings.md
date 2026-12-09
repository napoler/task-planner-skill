<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-layout-unify-20261209

- task_id: `task-skill-layout-unify-20261209`
- 时间: created_at=2026-12-09T13:29:17Z / updated_at=2026-12-09T13:32:02Z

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
- 11 个 review skill 与顶层 25 个 skill 零重名；5 宿主位 55 个软链全部回指 task-planner/review-library/<name>
- 池特例仅在 install-companion.sh:195-216 与 smart-merge-back.sh:984-1009；install.sh 本身无池分支

## Technical Decisions
| Decision | Rationale |
|---|---|
| 改造范围=固化规则+复用门（用户 2026-12-09 裁决） | 用户原话：区分只会引入错误，也对后期安装带来错误；选 A 彻底统一并固化平铺规则，复用现有 registry/selftest 门，不新造脚本 |
| selftest-review-library.sh 复用同一门载体重写为平铺守护，不新建脚本 | 用户裁决复用门+不新造脚本；该文件本就是池守护门，改写其断言对象即可覆盖平铺规则，保留 selftest-registry 登记行避免孤儿门 FAIL |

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
