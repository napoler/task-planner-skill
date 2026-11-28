<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-step-baseline-20261129

- task_id: `task-skill-step-baseline-20261129`
- 时间: created_at=2026-11-28T18:40:53Z / updated_at=2026-11-28T20:43:55Z

## Requirements
- 把一致性检查/对齐等必要任务列为技能执行步骤，覆盖本仓全部 22 个顶层技能（用户裁决）
- 每技能必要步骤=5 步全链：读输入实物/产出回读/一致性对齐核查/验证实跑/收口登记（用户裁决）
- 机器门保证步骤不被后续修改静默删除（用户裁决：文本+门+selftest）
- selftest 判别性验证：删锚 FAIL / 齐锚 PASS / off-warn 不阻断 / 注册表未安装 WARN
- 部署五位（zcode/claude/opencode/cursor/agents）同步生效，端点实际加载新步骤
- 约束：单一事实源=共享 SOP+注册表，禁 22 份全文镜像（Rule 82）；注册表为数据源，新增技能零代码接入
- 约束：review-library 11 个审查技能本次不加块（已含审查清单/证据要求/输出合约等价载体），列入遗留待裁决

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-28T18:45:23Z | spec-scan |  |
| F1 | 既有 ALIGN-ANCHOR GATE 只校验 task-planner/SKILL.md 四锚（check-complete.sh:2012-2046），不覆盖其他 21 技能——本次缺口实证 | check-complete.sh | gap |
| F2 | CP-09 断言硬编码 config properties=54，P4 新增 step_baseline_enforce 后为 55——派生计数值须随真实变更同步（非放宽断言）；已改 55 并留日期注释，实跑 9/9 PASS | selftest-context-pressure.sh:137 | cascade |
| F3 | Rule 103.6 同步核对清单（四族）：①字面面=1-120 区间（SKILL.md:9/128/129、critical-rules.md:184、AGENTS.md:61/100、CLAUDE.md:35、README_zh.md:153/246）；②引用面=SKILL.md references 行/config.step_baseline_enforce/selftest-registry 登记/卫星路由表(无需改)；③部署镜像位=zcode/claude/opencode/cursor/agents 五位(P7 部署后对账)；④断言面=EN-06、CP-07/09(54→55)、P-05、新 selftest SB-01..06、verify.sh | P5 执行证据 | sync-checklist |
| F4 | 断言面级联远超预期：1-120 纪元 + 新 config 键使 28 个 selftest 失败（两类：①硬编码 epoch 窗 1-(8x｜9x｜10x｜11x) 不含 12x；②硬编码 config properties=54）。均属派生值同步，须逐脚本加 12[0-9] 窗/键数 55，禁放宽断言 | worktree run-selftests 首轮 64/124 进度点 + AD-09/AD-11 实测 | cascade, assertions |
| F5 | 根因归类（35 FAIL）：①硬编码纪元窗 1-(8x｜9x｜10x｜11x) 不接受 1-120（约 20 脚本）；②硬编码 config properties=54（约 12 脚本）；③新 selftest 仅 SUMMARY 无 Total → 断言守卫判零断言（已补 Total）；④execution-stability 为 master 预存缺陷不改。已派 A/B/C 三组 executor 逐脚本同步派生值，禁放宽断言 | 首轮回归 FAIL 清单 | cascade |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 22 技能中仅 3 个有 ## 执行步骤 段；全仓无「必要步骤/执行基线/step-baseline」机制；ALIGN-ANCHOR GATE 仅覆盖 task-planner 自身 SKILL.md — Explore 代理 + check-complete.sh:2007-2046
- 部署位 145 技能混装外部技能，机器门必须用注册表白名单（禁扫同级目录）；install-stub 用 rsync 全量同步 8 卫星技能，--deploy 默认 5 槽 — Explore 代理 + smart-merge-back.sh:36-52
- core critical-rules.md 实含 24 条规则（1..117,118,119,120），索引声明 20 条/1-117 为存量漂移；需同步 AGENTS.md(1-116)/CLAUDE.md(1-113)/README(1-113) — grep -oE 规则号实清单
- smart-merge-back --deploy 默认 5 槽=zcode/claude/opencode/cursor/continue；.agents 属全局保护区须 TASK_PLANNER_DEPLOY_SLOTS 显式覆盖且需 --allow-home-slot；slot 必须是 .../skills/task-planner 精确目录（禁父目录） — smart-merge-back.sh:614-628 + :105
- [spec-scan] n=27 must=2 ref=25 at=2026-11-28T18:45:23Z — spec-scan
- 既有 ALIGN-ANCHOR GATE 只校验 task-planner/SKILL.md 四锚（check-complete.sh:2012-2046），不覆盖其他 21 技能——本次缺口实证 — check-complete.sh
- CP-09 断言硬编码 config properties=54，P4 新增 step_baseline_enforce 后为 55——派生计数值须随真实变更同步（非放宽断言）；已改 55 并留日期注释，实跑 9/9 PASS — selftest-context-pressure.sh:137
- Rule 103.6 同步核对清单（四族）：①字面面=1-120 区间（SKILL.md:9/128/129、critical-rules.md:184、AGENTS.md:61/100、CLAUDE.md:35、README_zh.md:153/246）；②引用面=SKILL.md references 行/config.step_baseline_enforce/selftest-registry 登记/卫星路由表(无需改)；③部署镜像位=zcode/claude/opencode/cursor/agents 五位(P7 部署后对账)；④断言面=EN-06、CP-07/09(54→55)、P-05、新 selftest SB-01..06、verify.sh — P5 执行证据
- 断言面级联远超预期：1-120 纪元 + 新 config 键使 28 个 selftest 失败（两类：①硬编码 epoch 窗 1-(8x|9x|10x|11x) 不含 12x；②硬编码 config properties=54）。均属派生值同步，须逐脚本加 12[0-9] 窗/键数 55，禁放宽断言 — worktree run-selftests 首轮 64/124 进度点 + AD-09/AD-11 实测
- 根因归类（35 FAIL）：①硬编码纪元窗 1-(8x|9x|10x|11x) 不接受 1-120（约 20 脚本）；②硬编码 config properties=54（约 12 脚本）；③新 selftest 仅 SUMMARY 无 Total → 断言守卫判零断言（已补 Total）；④execution-stability 为 master 预存缺陷不改。已派 A/B/C 三组 executor 逐脚本同步派生值，禁放宽断言 — 首轮回归 FAIL 清单

## Technical Decisions
| Decision | Rationale |
|---|---|
| 覆盖范围=全部 22 个顶层技能统一加必要步骤（用户 2026-11-29 裁决） | 避免半套形态；执行型写完整块、规则型写最小块，共用一套 SOP |
| 强制方式=文本步骤+机器门+selftest（用户 2026-11-29 裁决） | 历史纯文本条款被静默丢弃（11-23 对齐门即为修复该缺陷而建），必须有判别性回归保护 |
| 步骤内容=5 步全链（用户 2026-11-29 裁决） | 直接对应产出可靠性全链：读输入→回读→对齐→实跑→登记 |
| 规范基线锁定 5 条：SPEC-1 部署位=派生物(AGENTS.md:18)；SPEC-2 规则区间声明须与实态一致(CLAUDE.md:35)；SPEC-3 同步完整性四族清单(Rule 103.6)；SPEC-4 子代理产出须 Read 复核(Rule 84.4)；SPEC-5 selftest 必须登记 registry。执行期不降级不放宽 | 这 5 条直接约束本任务改法：改源仓必须部署、计数/区间必须对齐、多文件改动必须出四族清单、子代理产出必须复读、新 selftest 必须登记 |
| 执行顺序调整为：先在 worktree 内完成 P5/P6 语法检查+全量回归，再 merge --no-ff 到 master，最后从 master 基线执行 --deploy 五位并 verify 对账 | 部署位只承接已合并基线，避免把未合并 worktree 内容推到 live；与既往「先 merge 后 deploy」判例一致（部署位为派生物，见 SPEC-1） |
| SPEC-1/SPEC-2 的来源文件（AGENTS.md/CLAUDE.md）在本计划 P5 内按任务要求完成 1-120 对齐，sha 随之刷新（68be033d5251→77ffd7f3db16 / 7b4f8ef5a526→f4137e93f463）；非外部篡改、未放宽任何约束 | 规范基线 sha 的本义是检出漂移；该两文件变更属本计划授权范围的区间对齐，故刷新 sha 并登记，执行链其余四门未改阈值 |
| 终验期三处生成型 sidecar（.plan-attestation / .spec-baseline.json / .spec-final.json）的变更为授权状态：attest 重锁与两道 spec 门每次运行重写状态时间戳，属门自身写入契约，非内容漂移；git-baseline 以 state=authorized 登记后放行 | 三文件由门脚本生成且语义 PASS 未变（spec=5/10 pass、attest SHA 已登记）；不登记则 git-baseline 把门自身的幂等写入误判为计划篡改 |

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
