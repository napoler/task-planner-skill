<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-canon-lock-option-legality-20261201

- task_id: `task-canon-lock-option-legality-20261201`
- 时间: created_at=2026-11-30T18:13:45Z / updated_at=2026-12-01T15:20:33Z

## Requirements
- 用户既定设定必须被遵守：已裁决的『大本营+分队营地』不得被重新包装成互斥选项（判例 sess_7e45e660 D1 假二选一）
- 通用机制化：新增『既定项识别→选项合法性校验→冲突消解』条款，覆盖任意项目/域（机制不含案例细节，案例仅作判例锚）
- 消费面落地：user-session-log 消费点表新增『选项生成前』触发行 + selftest 断言 + 计数/索引级联一致
- 边界：不改用户既有设定/bible 事实；不跨项目修改（StoryLab 侧只取证不改）；部署位改动需另行授权
- 全生命周期防篡改：既定项在建议/计划/执行/派发/汇总/交付任一环节被增删改拆省，均须被检测并按 PLAN TAMPERED 级处置
- 唯一变更通道：既定项变更只能由用户逐字原话触发（[locked-override] + uslog #N 引用），代理不得自行优化/统一表述

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-30T19:12:00Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 既有 Rule 80.8 只覆盖本计划专档、53.3 只禁推诿、115 只管内容保真、106.7 只管产物基线；无『既定项身份+选项合法性+全链对账』机制 — critical-rules-part03.md:80.8;discipline-part05.md:53.3;part05.md:115;discipline-part12.md:106.7
- 绕过审计(已实测)：篡改台账后直接 locked-seal 会重封存并通过 locked-check（B1） — planctl.py cmd_locked_seal 现状；/tmp/lockbypass 实测 LOCKED CHECK PASS
- 绕过审计(已实测)：清空 invariants 但保留 .locked-ledger 记录时 locked-check 返回 SKIP（B2） — planctl.py cmd_locked_check 现状；实测 rc=0 SKIP
- 绕过审计(已实测)：override 引用任意存在的 uslog 条目并伪造 quote 可通过（B3） — planctl.py cmd_locked_override 仅校验条目存在+语义词，未校验 quote 属于该条目
- 用户已裁决按推荐方案执行：新会话派 executor 修 C-1，主会话不再自行编辑代码 — 用户原话：好的按照推进的方案执行
- AUDIT_CAP_2 hook 实为『拦一切 subagent_type != decision-arbiter 的派发』，不区分 executor；与其文案『禁第 3 轮审计体』不一致（技能缺陷，已登记不修） — 新会话 sess_ae39ff25 实读 hook 判定逻辑；resolve-plan-dir.sh 按 cwd 解析活跃计划→audits 3 REJECTED/无 APPROVED/无 audit-converge→全拦
- 用户在新会话裁决『先修 audit-cap hook 再继续』：把审计预算守卫收窄到审计体清单、放行执行体；该 hook 修复走独立通用任务+独立 worktree，本任务 C-1 修复待 hook 合并部署后继续 — 新会话 sess_ae39ff25 收到裁决并拟开独立计划；记录以待本计划收口判定
- C-1 已按 N1-N7 修复并通过判别性验证：登记+check 双端 item 出处绑定（uslog/file/decision 正文）、override new-item 须在 user-ref 条目、全 free 只数 locked、add complete 拒绝、日志哈希链；selftest 40/40，全量 fresh 130/130 — executor 实跑 + /tmp/r2-fresh-final.log EXIT:0；planctl.py _locked_item_provenance/_locked_verify_log_chain
- arbiter 复核发现 uslog 解析污染（镜像/尾追加被当用户原话）；这是 C-1 的更深分支，修正后需重新验证全部出处门 — arbiter 报告 R1；_uslog_entry_text 现边界只到下一个 ## #N
- 残留边界（已在 Rule 122.8 明写）：①台账+封存行+日志链全量协同重写仍可过（无密钥）；②逐字子串不懂语义（否定句可被正向摘取）；③file/decision 来源为可写文本，代理自建文件/自写 decisions 可当出处；④建议门/派发门仍文本条款；⑤审计 4 轮 REJECTED 未收敛（R1-R6 已修并机器验证） — arbiter 复核 + 实现自证；详见 critical-rules-part05.md 122.8 诚实边界
- [spec-scan] n=27 must=2 ref=25 at=2026-11-30T19:12:00Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| Rule 122 落 core part05（与 118-121 同实践；选项合法性跨域，由核心条款承载，卫星只做路由索引） | 避免新增卫星产生双源；Rule 82 核心域边界按近期实践以 core part05 承载跨域 P0 |
| 不新增 selftest 脚本/hook/config 键；扩展现有 selftest-session-log.sh | 文本优先铁律；消费点表与 80.8 同载体，扩展断言即可防回潮 |
| StoryLab 侧技能/bible 不修改（跨项目隔离）；该会话已自行纠正 D1 选项并登记 decision.md | 宪法 §五 跨项目隔离；本仓只交付通用机制 |
| 实现只在 tmp/worktrees/task-canon-lock-option-legality-20261201 内；合并 master 与部署位同步待用户显式授权 | 宪法 §十一 worktree 隔离 + AGENTS.md §2 部署分离 |
| 复用 plan-state 现有 invariants/evidence_binding/decisions 三段承载台账/封存哈希/override，不新增 top-level 段与 schema 字段 | schema additionalProperties=false；复用现有段零迁移风险，render 已支持 invariants 渲染 |
| 五门接线：计划门(attest 前 seal)、建议门(122.2 四禁)、执行门(phase-done stamp 哈希)、派发门(清单+复核)、交付门(check-complete final) | 用户裁决『执行全程都可能出现投毒』；仅建议门不足，必须有阶段闸与终验对账 |
| 诚实边界：不宣称密码学防篡改；目标是默认拒绝+改写留痕+须用户逐字原话授权，任何绕过必留审计轨迹 | 避免过度承诺（宪法 §三）；本地代理拥有全写权限时无法绝对阻止，但可让静默篡改变成可见失败 |
| 废弃 r1 worktree，按当前 master 重建 r2 并重放改动；合并只从 r2 进行 | r1 基于 76112d11，落后 master 3 提交，diff 含越界删除（Verifier VC7 FAIL）；r2 diff vs master 仅本任务 15 M + 2 ?? |
| 不追加 attest 计划期 WARN（尝试编辑被 delegation-block 拦截，且非 C 级） | check-complete 已有同语义 WARN；避免为 W-2 触发额外通道风险；列入遗留风险 ISS-2 |
| 用户 2026-12-01 裁决『按照推进的方案执行』=按推荐方案开新隔离会话修 C-1；主会话只等结果并派 decision-arbiter 终裁 | 主会话受 delegation-block + AUDIT_CAP_2 自锁；新会话可合规派 executor 修 C-1 并跑回归 |
| free: 锚点登记门只要求 item 非空；『全部 free 判 FAIL』保留在 locked-check 且只数 state=locked 项（overridden 不参与掩护） | T13/T17 夹具须能登记孤 free 项以验证终验门；若登记期直接拒绝，孤 free 计划会退化为无台账 SKIP（终验门反被绕过），比 FAIL 更弱；用户第 2 条已把全 free 规则定位在 cmd_locked_check |
| selftest 夹具 T02 的 LK1 item『大本营+分队营地』原本不在 uslog#3 正文=C-1 判定的伪造形态；改为 uslog#1 承载初始设定并把 anchor 改引 #1，28 条原断言 ID/意图不变 | 出处门落地后该夹具必然被拒（这正是 C-1 要拦的形态）；只调夹具数据不调断言；T04 整文件移走仍覆盖条目缺失 |
| I-6 哈希链链头内嵌封存行 version（locked-v1:chain=<h>），沿 stamp version 内嵌 root= 的既有先例；evidence_binding 为 additionalProperties:false 不新增字段；legacy 无链日志+无链封存行=存量兼容只做末行 sha 比对 | 零 schema 扩张；链头锚使『重算日志链但未改封存行』与『整日志降级回 legacy 格式』均 FAIL；不宣称抗全量协同重写（无密钥，诚实边界沿 Decisions 既有声明） |
| 负例全部并入 selftest-locked-decisions.sh（用户指定文件；预期 ≥32/32），该文件将超 300 行 | 用户指令 P0 优先于 §九 300 行拆分建议；全量脚本数保持 130 以便回归对账 |
| 用户 2026-12-01 裁决『先修 hook 再继续』：另开通用任务 task-audit-cap-scope-20261201 把 [audit-cap] 收窄到审计体清单（critic/Verifier/auditor/reviewer 等）、执行体放行；本计划 P10（C-1/I-5/I-1/I-6）顺延至 hook 修复合并+部署后再派 executor | 主进程直改被 delegation-block 拦、executor 被 audit-cap 拦、arbiter 名额须留给修后终裁；治本符合本项目通用性升级定位（ISS-5）。部署位由用户合并部署后生效（源仓 hook 与部署位当前 IDENTICAL） |
| [audit-converge] 2026-12-01 decision-arbiter 终裁=REJECT-REWORK（审计循环收敛，P10 仍开放）：C-1 BLOCKER（locked-add/--new-item 不绑定 item 出处，已 /tmp 复现全门 PASS）；I-5/I-1(add)/I-6 残留；122.8 文本过度承诺。返工=P10 按 arbiter 收紧判据 N1-N7/P1-P3，执行体=主会话派 executor（cap 经本行合法释放，非依赖 Errors 行字面误命中）。修后验收=机器门 fresh 全绿 + 主进程 Read diff + 新证据重派 decision-arbiter 确认（不派第 3 轮 critic/Verifier，除非用户明示授权）。 | AUDIT_CAP_2 唯一出口；本行=真实收口登记，语义是审计循环收敛而非通过 |
| 用户 2026-12-01 裁决（原话）：『停止当前排查，不要尝试绕过 AUDIT_CAP_2（它是计划级审计预算守卫，按 cwd 解析到本计划 audits=3 轮 REJECTED；非审计体 executor 也被拦是同一守卫的保守行为）。本会话不要继续派发任何 Agent，也不要改代码。』主会话将按 AUDIT_CAP 唯一出口派 decision-arbiter 终裁后再决定修复通道。D15『先修 hook 再继续』作废 | 用户最新原话覆盖此前选项裁决；sess_ae39ff25 已执行：召回 executor、r2 零改动、hook worktree 零改动、部署位未动 |
| 按用户原话『直接帮我运行完成』执行 allow-direct → R2-R6 直改 → rebase master → merge aaba402c → install 部署五位；审计 REJECTED 轮次保留为已知记录 | 用户显式指令优先；交付以 fresh 133/133 + 部署位 48/48 + verify 40/0 为证据 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| AUDIT_CAP_2：critic/Verifier 各一轮 REJECTED 后，hook 禁止再派第 3 轮审计体；需 decision-arbiter 终裁收口 | 待派 decision-arbiter 一次终裁 + 登记 [audit-converge] |
| W-2 残留：建议门/派发门仍为文本条款，无机器校验；attest 计划期 WARN 因 delegation-block 未能落盘 | check-complete 已有 must-but-no-ledger WARN；建议/派发门依赖 Rule 122 文本 + 消费点 ⑦/⑧，列入遗留风险 |
| I-6 极端残留：拥有全写权限者可同时删除台账+封存行+append-only 日志，仍回落 SKIP | git 历史/attest 复核兜底；机制目标为默认拒绝+留痕，不宣称密码学防入侵 |
| 主进程代码编辑被 delegation-block 拦截 + 审计已 3 轮 REJECTED 触发 AUDIT_CAP_2；自动修复与再审计通道均关闭 | arbiter 终裁更正：cap 拦截并非不可解——hook 第158行用子串 grep，Errors 行提及即误释放；正确做法=planctl 登记真实 [audit-converge] 决策行（AC-1）后由主会话派 executor；不依赖 Errors 字面误命中，也不开新会话 |
| [audit-cap] hook 过宽（通用缺陷）：文案称『禁第 3 轮审计体』，实现对 subagent_type!=decision-arbiter 一律拦截（executor/code-assistant 同拦）且按 cwd/活跃计划解析不按会话，使『开新会话派 executor』与『主进程直修（delegation-block）』同时不可用=修复通道全关，只能用户 allow-direct | 用户 2026-12-01 裁决：executor 同拦=同一守卫的保守行为（非缺陷），不在本任务修 hook；唯一出口=主会话派 decision-arbiter 终裁后再定修复通道 |

## Resources
- （本任务暂无资源引用）

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
