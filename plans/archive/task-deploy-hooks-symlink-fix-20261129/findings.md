<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-deploy-hooks-symlink-fix-20261129

- task_id: `task-deploy-hooks-symlink-fix-20261129`
- 时间: created_at=2026-11-28T23:23:31Z / updated_at=2026-11-29T00:08:49Z

## Requirements
- --deploy 后 opencode/cursor/continue 的部署位 SKILL.md 必须含 hooks 块（由 install-stub.generate_stub_skill_md 生成），verify 的 2 项预存 fail 归零
- review 顶层部署位统一为相对软链（单源 task-planner/review-library/<name>），消除实拷贝漂移与手工同步
- 全量回归 FAIL==基线；五位部署一致；verify 0 fail
- 约束：复用既有 generate_stub_skill_md 单一事实源，不复制 hooks 模板；软链仅指向仓库内 review-library，禁跨项目

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-28T23:25:06Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=27 must=2 ref=25 at=2026-11-28T23:25:06Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| SPEC-1 部署位=派生物；SPEC-2 技能侧只留指针且脚本可移植；本任务不降级 | 约束 hooks 生成与软链改造不得引入新镜像/不可移植路径 |
| SPEC-3 规则区间声明与实态一致（CLAUDE.md Rules 1-120）；三者执行期不降级 | spec-scan must 候选 SRC-2 需显式处置；本任务不改区间语义 |
| verify 硬编码白名单合并两侧：init-session/smart-merge-back/selftest-smart-merge（并发方）+ 非注释行过滤与去重（本方）；不改判据（仍抓无 env 逃生的裸硬编码） | 两处改动都在同一断言面，合并后既不误伤注释/默认槽位，也不放宽真实硬编码检出 |
| BP-08 SKILL.md 双钉上调：行 185→200、字节 30734→34000（保留双钉不停用）。触发=并发任务按 Rule 116 给指针行补「触发/关键词」注记后实测 188 行/31497 字节，原钉按 27940*110% 计已不含合法增量 | 该改动非本任务引入但阻塞共享门；上调按「实测+边距」既有判例执行，并在断言注释留日期与理由，防无据放宽 |
| 终验期生成型 sidecar 变更授权（attest/spec 门时间戳），git-baseline authorized 放行 | 门自身写入契约 |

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
