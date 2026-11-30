<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-compliance-fix-20261129

- task_id: `task-skill-compliance-fix-20261129`
- 时间: created_at=2026-11-28T22:58:31Z / updated_at=2026-11-29T03:10:32Z

## Requirements
- 按合规审计结果修复 skills（输入=plans/task-skill-compliance-audit-20261129/defects-*.md），本轮先执行 B1 止血批
- 不与并发会话的 wt/task-skill-deploy-path-fix-20261129 范围重叠（不碰 11 review 块/verify.sh/check-complete.sh/selftest-skill-step-baseline.sh）
- 破坏性操作（删除 .backup）本轮不做，单独授权
- 用户 2026-11-29 追加：执行下一步建议 1~4（部署生效/清理 .backup/B2 体积批/B3 首项 S90-01）

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- （本任务暂无调研发现）

## Technical Decisions
| Decision | Rationale |
|---|---|
| 用户 2026-11-29 授权：部署 B1、删除 .backup、执行 B2 小文件切分与 S90-01 | 用户原话：下面提到的 1~4 全部修改 |
| 三个规则单体（critical-rules.md 105K / dispatch 109K / discipline 286K）与 plan-workflow-details 53K、templates/task_plan.md 52K 的切分本轮不实施，另立 B4 迁移批 | 依赖面实测：68 个脚本 grep critical-rules.md、46 文件引用 discipline、24 文件引用 dispatch、27 文件引用 plan-workflow、31 脚本引用 templates/task_plan.md；直接切分会使百余 selftest 断锚，须先做引用迁移与兼容层 |
| S87(入口<10K) 与三个规则单体切分（item 1/2）不在本轮硬做：需先做引用迁移层（SKILL 锚点测试 + 68/46/24 脚本） | 入口大量内容被 30+ selftest 直接 grep；单体被 196 文件引用，直接切分=断锚风暴，须兼容聚合+分批迁移 |
| templates/task_plan.md 52.6K 登记 S92 机器渲染资产豁免 | init-session 将其整文件渲染为新计划骨架；改为索引会让所有新计划生成索引而非骨架；拆分为分卷同上破坏渲染 |
| S87 入口<10K 仍未做：需先迁移 99 脚本/885 处 SKILL.md 锚点至 SKILL.full.md 兼容层 | 直接瘦身会使锚点断言断链；本轮已完成规则/工作流兼容层范式，可照搬 |
| 用户裁决：彻底单源拆分（无副本）；已删除 4 个根级 *.full.md，新增 rules-lookup.sh 统一读取入口（分卷拼接→TMPDIR 缓存），67 个脚本改走入口 | 双源=同一规则存两遍，维护混乱（用户原话：越改越乱）；单源后权威=分卷+索引，缓存不入库 |
| S92 现状=references 全部≤30K（分卷+索引单源）；仅 templates/task_plan.md 52.6K 仍豁免（D4） | 验证命令 find references/templates -size +30000c 仅输出模板一条 |
| 模板分片装配本轮试做后回滚：init/模板消费链耦合 4 套测试，拆分需改渲染器与 31 脚本，另立专项 | 实测拆分后 check-template-principles/SOFTONLY/template-json/report-reviewability 共 8 断言断链；回滚后全绿 |
| 模板拆分阻塞点升级登记：plan-template-kit/references/principle-template-registry.md 的 BASE_TEMPLATE 指向单体并被 check-template-principles 直接校验，拆分须同步改注册表+校验器+3 套测试 | 二次尝试均断在 registry/校验器耦合，而非 init 装配本身 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- （本任务暂无资源引用）

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
