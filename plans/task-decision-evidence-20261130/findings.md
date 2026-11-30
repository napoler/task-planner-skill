<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-decision-evidence-20261130

- task_id: `task-decision-evidence-20261130`
- 时间: created_at=2026-11-30T11:56:12Z / updated_at=2026-11-30T15:39:51Z

## Requirements
- 决策可追溯：decisions[] 每个选择必须有 rationale 且含可解析锚（file:line / [ev:id] / [err:id]），空依据或假锚终验拒交付
- 方向变更前置门：命中改方向/放弃/降级/替代/改用等关键词的决策必须引用第一手证据（[ev:] 探测记录 或 [err:] 错误记录），仅文档 file:line 不足
- 存量兼容与逃生口：created_at<2026-12-01 SKIP；DECISION_GATE_SKIP=1 SKIP；rc 0/1/2 契约；非 object/非 list → rc2
- 证据分级：能力否定（不存在/不支持/无此接口）必须持权威来源证据（官方文档/接口规范，class=doc|spec 且 verified=1）；运行时探测（class=probe）只能支撑「本次调用失败」，不能支撑「能力不存在」
- 新增 cite-source.sh 登记权威来源证据（file:line 校验存在与行界；URL 做可达性探测并记 verified），写入 evidence_faces(class=doc|spec)
- 调研权重前置：工程/工具面任务（接口/API/SDK/依赖/服务/协议）在计划期必须有可解析的权威来源清单（resources[] locator=URL 或 file:line）；没有=不得进入执行
- 重复失败先查资料：同一 trigger/root_cause 出现 ≥2 次而 research[] 无任何带锚来源 → FAIL（禁「继续乱试」）
- Karpathy 六原则升格为本仓 P0 强制规则（Rule 121）：编码前先思考/简洁优先/精准改动/目标驱动/完成输出 + 与既有条款消费边界
- TOP0 排序位：critical-rules.md 顶部 TOP0 区块行号早于首条 - Rule；SKILL.md 中 TOP0 段早于核心执行引擎段；两处均含冲突仲裁句

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-30T13:08:25Z | spec-scan |  |
| F-R1 | 独立审查 R1 REJECTED（4 BLOCKER / 5 MAJOR / 1 MINOR）：B1 F1 工程面判定双向失效(capital→api/社区养老服务→服务/部署脚本漏判)；B2 CORR-* 前缀可绕过整门；B3 findings.md 未被默认扫描面覆盖；B4 97.8.3 与 vg#11 仍写 probe-only 与 A8 矛盾；M1 D3 裸词误伤；M2 F2 root_cause 仅兜底；M3 文档称早退前与实现不符；M4 R121 自测假绿+漏 121.7；M5 A8 接受 verified=true；MINOR 纪元 sed 误改 cut -c1-120。修复三路已派发。 |  |  |
| F-R2 | 独立审查 R2 REJECTED（5B/2M/1m）：B1 词边界导致 APIs/Dockerfile/OAuth2/HTTP2/gitignore 漏判；B2 D3 漏 改为/切换成；B3 A8 裸「不存在」误伤「文件不存在」；B4 vg#12 关键词表仍写裸词与实现相反；B5 vg#11 称必须 probe 但实现允许 doc-only；M1 non-engineering 覆盖无审计；M2 F2 标点变体不归组；m1 97.9.3/97.10.4 未写 rc=2 fail-open。R1 十条经其复核均确认真修。 |  |  |
| F-R3 | 独立审查 R3 APPROVED（0B/0M/4m）：R2 五条 BLOCKER 逐条实跑关闭；新误判面实测 clearance（capitalize/rapid/scenario/dashboard/therapy/apiary/palette/bridge 均 SKIP；微服务/部署脚本/数据库迁移/接口鉴权 均 FAIL F1；把标题改为更短 不误伤；两门互锁实测无循环）。剩余 4 条 MINOR 均为文档/注释级。AUDIT_CAP_2 已触发，转 decision-arbiter 终裁。 |  |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 现状实测：正文「发布接口不存在，该 API 不支持发布」+ 仅一条 probe(rc=7) → RC=0 PASS。证明现有门只强制运行时探测，未强制查阅权威来源——用户指出的策略错误（先下结论再找证据，而非先查文档）在机器层无门 — bash check-availability-claims.sh <tmp> --enforce → PASS; plans/../.git-baseline 无关
- [spec-scan] n=27 must=2 ref=25 at=2026-11-30T13:08:25Z — spec-scan
- 独立审查 R1 REJECTED（4 BLOCKER / 5 MAJOR / 1 MINOR）：B1 F1 工程面判定双向失效(capital→api/社区养老服务→服务/部署脚本漏判)；B2 CORR-* 前缀可绕过整门；B3 findings.md 未被默认扫描面覆盖；B4 97.8.3 与 vg#11 仍写 probe-only 与 A8 矛盾；M1 D3 裸词误伤；M2 F2 root_cause 仅兜底；M3 文档称早退前与实现不符；M4 R121 自测假绿+漏 121.7；M5 A8 接受 verified=true；MINOR 纪元 sed 误改 cut -c1-120。修复三路已派发。
- 独立审查 R2 REJECTED（5B/2M/1m）：B1 词边界导致 APIs/Dockerfile/OAuth2/HTTP2/gitignore 漏判；B2 D3 漏 改为/切换成；B3 A8 裸「不存在」误伤「文件不存在」；B4 vg#12 关键词表仍写裸词与实现相反；B5 vg#11 称必须 probe 但实现允许 doc-only；M1 non-engineering 覆盖无审计；M2 F2 标点变体不归组；m1 97.9.3/97.10.4 未写 rc=2 fail-open。R1 十条经其复核均确认真修。
- 独立审查 R3 APPROVED（0B/0M/4m）：R2 五条 BLOCKER 逐条实跑关闭；新误判面实测 clearance（capitalize/rapid/scenario/dashboard/therapy/apiary/palette/bridge 均 SKIP；微服务/部署脚本/数据库迁移/接口鉴权 均 FAIL F1；把标题改为更短 不误伤；两门互锁实测无循环）。剩余 4 条 MINOR 均为文档/注释级。AUDIT_CAP_2 已触发，转 decision-arbiter 终裁。

## Technical Decisions
| Decision | Rationale |
|---|---|
| 证据分层：权威来源(class=doc｜spec，须 verified=1) 支撑「能力否定」；运行时探测(class=probe) 只支撑「本次调用失败/不可用」；两者不互相替代。方向变更须持第一手观察（probe 或错误记录） | curl 失败≠接口不存在（可能是网络/凭证/路径错误）。能力是设计属性，只能由权威来源判定；运行时是状态属性，只能由探测判定。这正是用户指出的「没查官方 API 文档就下结论」问题的可判定化 |
| Karpathy 六原则以 Rule 121 形式升格为本仓 P0（121.4 由宪法 P1 uplift 为 P0）；上游宪法 §十三 不复制全文，只做升格与消费接线 | 用户原话要求「融入核心理念/设为强制规则 P0」；宪法属保护区不可改，改本仓规则域并指向上游权威是唯一合规路径 |
| Rule 121 排序置顶为 TOP0 第一原则（索引首区块 + SKILL 入口段），冲突仲裁=六原则优先，唯一例外=用户当前显式指令与安全红线 | 用户原话「列为第一原则，排序上放在 TOP0」。仅编号 121 + P0 标记不足以表达优先级；需在入口与索引两处可断言的排序位（行号早于首条规则）+ 冲突仲裁句 |
| 跨门隔离采用按实际耦合注入官方逃生口（仅 selftest-git-baseline.sh T5 五处 DECISION_GATE_SKIP/RESEARCH_FOOTING_SKIP）而非盲改全部套件；注释声明该套件只验 git-baseline 语义 | 三门各由自身 selftest 覆盖，跨门耦合只在 T5 夹具真实出现（实测 4 FAIL）；盲改会掩盖真实耦合且违反最小改动；锚 skills/task-planner/scripts/selftest-git-baseline.sh:176-183 |
| [audit-converge] AUDIT_CAP_2 触发后由 decision-arbiter 终裁 RULING A：允许带 4 条文档/注释级 MINOR 合入；遗留风险随交付报告披露（legacy cutoff 2026-12-01 前计划不受门约束、*_SKIP 开关无机器审计、TOP0 宽窄表述差异、AGENTS.md 1-120 滞后、部署薄壳 SKILL.md 不含 TOP0 段） | R3 APPROVED（0B/0M）；4 MINOR 经 arbiter 逐条亲验均不改变判定行为；返工风险（R1→R2 又出新 BLOCKER 的实证）高于收益；锚 plans/task-decision-evidence-20261130/plan-state.json |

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
