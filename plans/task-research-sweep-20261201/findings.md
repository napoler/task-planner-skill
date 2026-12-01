<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-research-sweep-20261201

- task_id: `task-research-sweep-20261201`
- 时间: created_at=2026-12-01T14:58:15Z / updated_at=2026-12-01T19:15:56Z

## Requirements
- 禁止以目标文件/产出物当前不存在为由中止调研或声称任务不可达；必须先做 Git 历史取证并留下结构化证据
- 网络允许时调研至少一半走网络（以 research[] 条目中 net/http 来源占比≥50% 为可判口径）；本地参考语料必须实际消费（台账+引用阈值）；Git/浏览器/find 等调研工具必须显式评估
- 为调研技能提供一键检索兜底工具：给关键词即自动跑本地/历史/网络三渠道并回收结构化结果；调研技能内必须再强调方法论，防上下文冲散

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 根因三处：research-channels L1-L5 无历史层；97.8.7 明文豁免裸文件不存在；A1-A8/F1-F2 无历史/配比/语料判据；另 history-miner.md:31 授权缺文档即降级 — skills/research-channels/SKILL.md:20-26; skills/task-discipline/references/critical-rules-discipline-part10.md:25; skills/task-planner/companion/agents/history-miner.md:31
- 独立审查发现 4 项 P1（probe 伪证据/emit 静默/A9 一证多放行/F4 空壳与 F5 小语料）并全部修复 — skills/task-planner/scripts/git-history-probe.sh:68; skills/task-planner/scripts/check-availability-claims.sh:860; skills/task-planner/scripts/check-research-footing.sh:432

## Technical Decisions
| Decision | Rationale |
|---|---|
| [tier-upgrade] 运行 30 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | 用户 2026-11-24/25 裁决：软阈值15min须联合步骤门(phase complete/findings/delegations) 或 硬阈值45min兜底，零主观判断 |
| 采纳独立审查全部 P1 与 P2：git 失败不得伪造 verified 证据；emit 失败可见并影响 rc；A9 逐 token 覆盖；F4 校验探针形状；F5 小语料阈值可满足；A9 窗口级+绝对路径；sweep 去重/控制符/信任提示 | 审查证据成立且均为可触发缺陷；选择实现对齐规则（拒收窄规则迁就实现） |
| F4 采用数据量(字节)硬门 + 时间占比一致性校验(>20pp WARN)；F5 改为语料文件去重覆盖率 | 时间自报可造假；字节由 sweep 机器实测。去重覆盖防同一语料重复引用凑数（用户 2026-12-02 裁决） |
| 不新增专用子代理定义，改为「调研技能强制子代理执行形态 + sweep --brief/--out」；子代理复用 Explore/general-researcher | 新增 agent 类型需新会话才可见且会触发 agent-coverage 行数/实体断言；模板+契约即时生效、零注册成本 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- skills/task-discipline/references/critical-rules-discipline-part10.md:18
- skills/task-planner/references/critical-rules-part05.md:5
- https://git-scm.com/docs/git-log

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
