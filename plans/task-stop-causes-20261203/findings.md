<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-stop-causes-20261203

- task_id: `task-stop-causes-20261203`
- 时间: created_at=2026-12-02T18:43:26Z / updated_at=2026-12-02T22:04:03Z

## Requirements
- 我发现最近经过更新后基于该项目推进任务期间 频繁在没有真正解决问题前就停止导致任务无法自主推进 总是停在没有完成时候
- 你是否理解反了我询问的是为什么会没有完成就停止 你这里却一直 要控制如何停止 不合理啊
- 你遇到的"没完成就停"，多数是哪种？=两种都有
- 你希望我接下来做什么？=按病因改造

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=30 must=2 ref=28 at=2026-12-02T19:08:16Z | spec-scan |  |
| RF-B14 | [rootcause-followup:PASS] 已定位两类停点根因（形态A=宣布下一步即收尾 / 形态B=门失败无下一步）；后续任务：①部署位薄壳与五位 verify 同步回归 ②Stop 控制链按用户裁决不在本任务范围，遗留独立议题 | plans/task-tpi-real-task-002-20261202/progress.md:65 |  |
| RF-B12 | [sp-os-receipt] brainstorming -> docs/superpowers/specs/2026-12-03-stop-causes-next-step-design.md（设计承接物；含两类停点病因与自愈方案） | docs/superpowers/specs/2026-12-03-stop-causes-next-step-design.md:1 |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 回归新增 2 FAIL 定性：todo-plan-integration T2b=真回归（render 新增 next_step 回写经写前 fail-closed 校验拒 schema v2 最小夹具，master 只读容忍→worktree rc=1）；rule-121-karpathy=纪元未顺延（Rule 125 落 part05 后 PLAN_EPOCH_MAX 仍 124）。修法=①render 回写 try/except PlanctlError+WARN 曝光+视图先行 ②plan-constants.sh+SKILL.md 3 处+R121-10/11+EN-06+LR-11 字面同步 125 — selftest-todo-plan-integration.sh T2b /tmp/tpi-diag.log；selftest-rule-121-karpathy.sh R121-12 FAIL 行
- 全量回归 22min 未结束非卡死：141 脚本已完成 123→126（20s 采样仍在推进），load 7.74 高负载+慢盘为常态（audit-rework-cap 判例：慢盘假卡死用逐步计时识别）；前两轮全量同机同量级时长 — ps etime + /tmp/task-planner-run-5nqWd8 .out 计数采样 + /proc/loadavg
- [spec-scan] n=30 must=2 ref=28 at=2026-12-02T19:08:16Z — spec-scan
- [rootcause-followup:PASS] 已定位两类停点根因（形态A=宣布下一步即收尾 / 形态B=门失败无下一步）；后续任务：①部署位薄壳与五位 verify 同步回归 ②Stop 控制链按用户裁决不在本任务范围，遗留独立议题 — plans/task-tpi-real-task-002-20261202/progress.md:65
- [sp-os-receipt] brainstorming -> docs/superpowers/specs/2026-12-03-stop-causes-next-step-design.md（设计承接物；含两类停点病因与自愈方案） — docs/superpowers/specs/2026-12-03-stop-causes-next-step-design.md:1

## Technical Decisions
| Decision | Rationale |
|---|---|
| 不新增 Stop 控制门，不改 ZCode Stop 注册与 check-stop-guard.sh | 用户 2026-12-02 裁决：要的是病因不是管制 |
| 复用现有 next_step/render/recover/planctl，不新增 todo 体系或 hook 家族 | 用户历次否决重型方案（no-heavy-gates 判例） |
| 存量计划迁移补齐而非恢复 SKIP；B6/B12 真实证据要求保留 | 不弱化质量门；用迁移使其可达 |
| 只有无 [next] 可执行命令的真 G1-G4 才输出 [ask-user] 并允许停 | 用户严格终态标准 |
| [sp-activate:brainstorming] artifact=docs/superpowers/specs/2026-12-03-stop-causes-next-step-design.md | 设计已获用户批准；承接物落盘作为 B6/B12 证据 |
| [template-select] general 兜底理由：本任务=技能机制改造，无同型 variant（plans/ 类型分布：skill 机制类任务历史均用 general 骨架）；依据 Rule 34.3② 评估后登记豁免 | Rule 34.3②/34.7 R3 登记 |
| 用户裁决（2026-12-03）：主仓 45 处其他任务未提交 plans 簿记代提交为带标签簿记 commit 后合并本任务；INDEX.md 冲突以 sync-todos --index 机械重生成统一；不 stash 不丢弃 |  |
| 用户裁决（2026-12-03）：授权合并后把 skills/task-planner 部署到五个部署位（~/.zcode ~/.claude ~/.config/opencode ~/.cursor ~/.agents），部署前备份，部署后逐位 verify.sh 对账（S27/VC7） |  |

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
