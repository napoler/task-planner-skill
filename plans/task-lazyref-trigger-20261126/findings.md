<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-lazyref-trigger-20261126

- task_id: `task-lazyref-trigger-20261126`
- 时间: created_at=2026-11-26T10:29:08Z / updated_at=2026-11-26T13:07:17Z

## Requirements
- 用户原话：惰性引入的文件没有能够在有效执行任务期间被引入；希望制定规范要求所有技能对惰性文件引入做优化，提供更有效的简介或触发关键词
- 用户裁决（D1 评审批评）：触发条件写在惰性文件内部无意义——文件自身不被加载就永远不可见；触发判定信息必须挂常载面（SKILL.md 入口）
- 项目铁律 AGENTS.md §2.6：第一交付物=通用机制（条款+机器门+selftest+部署位实测+通用面三问），禁单一任务特化
- 用户已批准形态（AskUserQuestion D1）：修正版全量 enforce（常载面判定原则+四判定门 fail-closed）+存量修复+部署闭环

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-1 | 调研确认问题存在：①初版判定式实测 skills/**.md 惰性指针行（按需加载/按需 Read/详见/需要时读/需要时加载）缺触发标记者 85 条；②早期口径 43 条指针行同行含触发条件者为 0；③活判例=discipline critical-rules-discipline.md:711 交叉引用仍写 core Rule 114（核心已改号 115），指针过时致惰性加载找不到权威语义；④目标形态先例=用户宪法 AGENTS.md 惰性指针均带「；触发：」标记，skills 源内 0 处遵循；⑤新条款编号定 Rule 116（114=discipline 卫星已占、115=core 声明源消费已占、116 实测未占用） | 主进程判定式实测+grep 普查 | lazyref, census |
| F-2 | census 明细落盘 research/lazyref-inventory.md（119 行，已 Read 验证存在）：指针总数 66｜有简介 30｜有触发 16｜三要素齐备 13｜死路径 0｜无触发 50（76%）。缺口 top3：task-planner 39/49、plan-cost-guard 3/3、task-dispatch 3/3。主进程复核新增 D2 类实锤：task-planner/references/longform-continuity-methodology.md 在 SKILL.md 常载面提及 0 次=不可达死文件。缺陷两分类：D1 有指针无触发（85 行形态）、D2 常载面零指针（结构性不可达）。 | census 子代理普查+主进程复核 | lazyref, census |
| F-3 | 用户批评成立：触发条件写在惰性文件内部=无意义——该文件自身不被加载，内部触发描述永远不可见（「这个文件根本都不知道什么时候需要加载，如果这个文件都不加载，如何确保里面的事例会被加载」）。设计修正：触发判定信息必须挂常载面（技能 SKILL.md 入口=执行期必经判定点）；惰性文件内部描述降级为二级导航；机器门必须含 L4 可达性判定（每个惰性文件须有来自 SKILL.md 的带触发指针，否则=不可达 FAIL）。 | 用户裁决 2026-11-26（AskUserQuestion 答复原话意涵） | lazyref, user-ruling, architecture |
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-26T10:45:13Z | spec-scan |  |
| F-4 | 门首跑 52 FAIL 更正后分桶：21 处门 L1 误报（已由 B 续单校准清零，selftest 17/17）；31 处=既有指针行缺同行 触发： 标记（arbiter 逐条 grep 证实 31/31 在自家 SKILL.md 已有指针行、文件全存在；门文案把零指针与缺触发两态合并为一句——门文案二分列 B 续单 C3 条件）；此前「常载面零指针死文件」表述不成立，予以更正。修复口径=既有行内补标记（Rule 116.2 形态），禁新增重复指针行、禁 lazyref-exempt 清账 | check-lazy-refs.sh 真树首跑+decision-arbiter 更正 2026-11-26 | lazyref, gate-first-run, arbiter-corrected |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 调研确认问题存在：①初版判定式实测 skills/**.md 惰性指针行（按需加载/按需 Read/详见/需要时读/需要时加载）缺触发标记者 85 条；②早期口径 43 条指针行同行含触发条件者为 0；③活判例=discipline critical-rules-discipline.md:711 交叉引用仍写 core Rule 114（核心已改号 115），指针过时致惰性加载找不到权威语义；④目标形态先例=用户宪法 AGENTS.md 惰性指针均带「；触发：」标记，skills 源内 0 处遵循；⑤新条款编号定 Rule 116（114=discipline 卫星已占、115=core 声明源消费已占、116 实测未占用） — 主进程判定式实测+grep 普查
- census 明细落盘 research/lazyref-inventory.md（119 行，已 Read 验证存在）：指针总数 66｜有简介 30｜有触发 16｜三要素齐备 13｜死路径 0｜无触发 50（76%）。缺口 top3：task-planner 39/49、plan-cost-guard 3/3、task-dispatch 3/3。主进程复核新增 D2 类实锤：task-planner/references/longform-continuity-methodology.md 在 SKILL.md 常载面提及 0 次=不可达死文件。缺陷两分类：D1 有指针无触发（85 行形态）、D2 常载面零指针（结构性不可达）。 — census 子代理普查+主进程复核
- 用户批评成立：触发条件写在惰性文件内部=无意义——该文件自身不被加载，内部触发描述永远不可见（「这个文件根本都不知道什么时候需要加载，如果这个文件都不加载，如何确保里面的事例会被加载」）。设计修正：触发判定信息必须挂常载面（技能 SKILL.md 入口=执行期必经判定点）；惰性文件内部描述降级为二级导航；机器门必须含 L4 可达性判定（每个惰性文件须有来自 SKILL.md 的带触发指针，否则=不可达 FAIL）。 — 用户裁决 2026-11-26（AskUserQuestion 答复原话意涵）
- [spec-scan] n=27 must=2 ref=25 at=2026-11-26T10:45:13Z — spec-scan
- 门首跑 52 FAIL 更正后分桶：21 处门 L1 误报（已由 B 续单校准清零，selftest 17/17）；31 处=既有指针行缺同行 触发： 标记（arbiter 逐条 grep 证实 31/31 在自家 SKILL.md 已有指针行、文件全存在；门文案把零指针与缺触发两态合并为一句——门文案二分列 B 续单 C3 条件）；此前「常载面零指针死文件」表述不成立，予以更正。修复口径=既有行内补标记（Rule 116.2 形态），禁新增重复指针行、禁 lazyref-exempt 清账 — check-lazy-refs.sh 真树首跑+decision-arbiter 更正 2026-11-26

## Technical Decisions
| Decision | Rationale |
|---|---|
| 计划档位保持 init auto-tier=mini（6 Phase 用 phases 承载，S-unit 粒度由派发契约携带；超时由 hook 自动升级 standard） | 规避 standard 档 attest S-unit 硬门；检查面由 hook 按超时自动恢复 |
| L4 可达性判定面=各技能 references/**/*.md；templates/scripts/config 豁免（机器路由消费非 agent 惰性 Read），豁免以 116.3 条款文本声明 | 避免误伤模板族与脚本调用面；与 census 口径一致 |
| [tier-upgrade] 运行 16 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | 用户 2026-11-24/25 裁决：软阈值15min须联合步骤门(phase complete/findings/delegations) 或 硬阈值45min兜底，零主观判断 |
| tier-consistency 修复口径：planctl set 切 template_ref=task_plan.template.json+type=general+lane L1；template_doc 内嵌对象保留 mini-lite 结构（render 语义视图已由 phases/VC/s_units 数据驱动，嵌入对象仅影响骨架段注释，不影响门判定面；直写 state 违反 planctl 唯一写入口故不走） | hook 升档不迁移 template 三件套=平台缝隙；P0 写入口纪律优先，登记分歧面 |
| [template-select] 选 general 模板理由：本任务为通用机制改造（规则条款+门脚本+存量行级修复），非创作类任务；项目模板族（创作模板）不适用 | check-tier-consistency 项目模板存在性提示的豁免锚（Rule 34.1/38.1） |
| [audit-converge] decision-arbiter 终裁 2026-11-26=APPROVE 附放行条件：①audit-cap 拦截真根因=主会话 cwd 迁入 worktree 致 resolve-plan-dir.sh 解析到 worktree 携带的无关历史计划 task-two-stage-fix-20261124（其 2 REJECTED 触发 cap），非守卫计数缺陷、守卫归因修正已登记 F-4；cwd 已恢复主仓根并验证解析归位 ②D 批次按纠偏契约派发（31 处=既有指针行内补触发标记，禁新增行/禁 exempt）③P5 入场条件=VC4/VC7 worktree 实证+门文案二分落地。遗留清单：①hook 计划解析根跟随 cwd=通用缝隙（另立任务）②Rule 116.5 案例细节入条款正文与 AGENTS §2.6 张力（终验 critic 过）③DEL-1 残留（116.0/116.1 尾部重复短语+AGENTS skill-fix 注释归属）待微修批次 | 裁决全文见 subagent 会话消息；按条件逐项执行中 |
| [重锁前置登记] 本次计划哈希变化=主进程在事故后经 planctl 追加 E-P0-DEPLOY 错误条目、A-1/T-1 回填、VC1 pass 证据、D-5 裁决结论等簿记写入（均经 planctl+render 正常路径，非篡改）；D-7 登记后重跑 attest 重新锁定 | Rule 51.7：无登记的重锁视为篡改信号；本条登记方为重锁前置条件 |
| [重锁前置登记2] SPEC-1/SRC-1 声明 sha 从 4c664ee58c74 更新为 68be033d5251：本任务 Rule 116 落地合法修改 AGENTS.md 两处规则区间行（61/100），git diff 可追溯；非绕过规范，按 Rule 51.15 同步声明锚 | spec-baseline C6 sha 校验拒绝旧声明，合法性来自任务 scope 内文本修改 |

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
