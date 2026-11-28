<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-step-followup-20261129

- task_id: `task-skill-step-followup-20261129`
- 时间: created_at=2026-11-28T21:43:09Z / updated_at=2026-11-28T22:27:21Z

## Requirements
- review-library 11 个审查技能纳入交付前必要步骤基线，注册表 22→33（用户裁决执行建议2）
- 注册表支持 rel_path 列：review 成员路径=task-planner/review-library/<name>/SKILL.md，repo 与部署位同一相对路径可解析
- selftest 计数动态化（读注册表行数，不再硬编码 22），mutation 判别保持
- 断言常量库落地（纪元上界+config 键数），退化点：未来纪元+1 或授权新键只改一处；约 30 个 selftest 改读常量（用户裁决执行建议3）
- 全量回归 FAIL 集==基线（仅 execution-stability），五位部署 IDENTICAL，verify 结果不劣于 29/2
- 约束：单一事实源，review 块只写指针禁镜像（Rule 82）；常量库为唯一数值源，禁脚本内再写死 120/55

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-28T21:46:40Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=27 must=2 ref=25 at=2026-11-28T21:46:40Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| 规范基线 4 条锁定：SPEC-1 部署位=派生物(AGENTS.md:18)；SPEC-2 规则区间声明须与实态一致(CLAUDE.md:35)；SPEC-3 五步单一事实源=共享 SOP；SPEC-4 新 selftest 必须登记 registry。执行期不降级、不放宽 | 这 4 条直接约束本任务改法：改源仓须部署对账、区间/措辞须一致、技能侧只留指针、新测试须登记 |
| 终验期三处生成型 sidecar（.plan-attestation/.spec-baseline.json/.spec-final.json）变更属授权：attest 重锁与 spec 门每次运行重写状态时间戳，语义 PASS 未变；git-baseline 以 authorized 登记放行 | 门自身写入契约，非内容漂移；不登记会被误判 PLAN TAMPERED |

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
