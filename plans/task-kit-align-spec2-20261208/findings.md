<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-kit-align-spec2-20261208

- task_id: `task-kit-align-spec2-20261208`
- 时间: created_at=2026-12-07T20:20:27Z / updated_at=2026-12-08T00:13:33Z

## Requirements
- 先确保 plan-template-kit 对齐 task-planner 规范，复验可信后再升级模板；目标 spec_version=2，改完部署 5 宿主位
- 补齐 decision-point/dirty-worktree 两个 JSON-only 模板到 spec_version=2（含调研两块与三要素标注），封堵扫描盲区
- 改完源码并复验后部署全部 5 宿主位，先备份逐位 diff 判向，部署后 verify.sh 对账

## Findings
| id | text | source | tags |
|---|---|---|---|
| RB-EXEMPT-1 | [research-budget:N/A] 单点已知路径编辑 verify.sh:86-95（full-copy 判定），需 Read 后 Edit；豁免已落 .research-budget-side/...exempt | 本会话 2026-12-08 部署收口 |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- kit 未对齐 task-planner：BLOCK-3/DRIFT-6/提示-2；目标版本保持 spec_version=2；部署位与仓库 diff -rq rc=0 无漂移 — skills/plan-template-kit/SKILL.md:8; skills/plan-template-kit/references/principle-template-registry.md:40
- Task 1 脚本面修复已提交 c537ff9b+80741e92；selftest-principles 与 retrofit 均 8/8；scan 正确暴露 OUTDATED:2/RESEARCH-MISSING:2 属预期缺口，待模板升级转绿 — tmp/sdd/task1-report.md; git log c537ff9b..80741e92
- 整分支审查 REQUEST_CHANGES：Critical=inject-template-lineage.sh:199 仍会把 kit SKILL 回写 v1（根因未闭环）；Important=scan 命中 section id 后不校验 anchor 可假绿；另有 8 项 Minor（注释/help 行/grep 命令/溯源/措辞/弱断言） — tmp/sdd/final-fix-report.md; agent f18ea4e1-fa0b-48e2-af2a-8dcd4a79d9c7 回执
- 分支全量 selftest 内部 rc=1：119 PASS=91 FAIL=28（多数为与模板无关的既有失败）；需与 fe798840 基线同命令对账后才可判定零新增 FAIL — tmp/sdd/full-selftest-20261208.out:1,25-26
- 全量 selftest 对账：基线 fe798840 为 119 PASS=93 FAIL=26；分支首轮 119 PASS=91 FAIL=28，新增 template-sense（硬编码 35/39 与旧 Rule16 锚）与 hook-latency（并发时序） — tmp/sdd/full-selftest-baseline.out; tmp/sdd/full-selftest-20261208.out; git log 363e62fe
- 终验 HEAD 全量：119 PASS=92 FAIL=27，与基线 26 唯一差异为 hook-latency（时序敏感：单独 9/0、前一全量轮 PASS）；template-sense 已修复回落；静默复跑在途 — tmp/sdd/full-selftest-HEAD.out:2-4; tmp/sdd/full-selftest-20261208.out
- 静默终验全量 119 PASS=93 FAIL=26，失败集合与 fe798840 基线逐项一致（零新增 FAIL）；上一轮 27 FAIL 的唯一差异 hook-latency 为时序敏感，单独 9/0，静默轮回落 — tmp/sdd/full-selftest-HEAD2.out:3-4; tmp/sdd/full-selftest-baseline.out:5-6
- 合并 3c3009f 完成；4 个存在槽位与 canonical 逐位 IDENTICAL；~/.continue 不存在记 N/A；verify 3 FAIL 为既有形态问题（agents 薄壳模板漂移未触碰；opencode/cursor hooks 块与 canonical 逐字节互斥，基线同样如此） — git log 3c3009f; diff -rq 四位; TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh
- [research-budget:N/A] 单点已知路径编辑 verify.sh:86-95（full-copy 判定），需 Read 后 Edit；豁免已落 .research-budget-side/...exempt — 本会话 2026-12-08 部署收口

## Technical Decisions
| Decision | Rationale |
|---|---|
| 保持 spec_version=2 不递增；B1/B2 修好后 scan 正确暴露 2 个 v1 缺口，模板补齐在门控暴露后进行，门控不作为完成判据 | 用户裁决保持 v2；纠正要求先 kit 后模板；门控用于暴露缺口而非刷绿 |
| 部署按 smart-merge-back.sh 默认 5 位：~/.zcode、~/.claude、~/.config/opencode、~/.cursor、~/.continue；不写 ~/.agents | 用户 2026-12-08 逐字裁决「按脚本默认 5 位（含 ~/.continue）」；~/.agents 属全局保护区需显式覆盖，本任务未获该覆盖授权 |
| 部署 4/5：~/.zcode、~/.claude、~/.config/opencode、~/.cursor 成功；~/.continue 因工具未安装记 N/A | 用户 2026-12-08 逐字裁决「接受 4/5，第5位记 N/A」；脚本 fail-closed 且无数据丢失；不创建不存在的工具目录 |
| 追认 install.sh 对 ~/.agents 的同步写入；部署覆盖 5 个实际安装槽位，~/.continue 记 N/A | 用户 2026-12-08 逐字裁决「追认保留」；备份已留；verify 41 pass / 0 fail |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/SKILL.md:8
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/skills/plan-template-kit/references/principle-template-registry.md:40
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-kit-align-spec2-20261208/docs/superpowers/specs/2026-12-08-plan-template-kit-align-spec2-design.md:1

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
