<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-avail-claim-gate-20261130

- task_id: `task-avail-claim-gate-20261130`
- 时间: created_at=2026-11-29T23:14:58Z / updated_at=2026-11-30T06:56:37Z

## Goal (1 sentence)
- 探针能力：probe-channel.sh + 项目侧 .probes.tsv 注册表（机制零写死渠道），探测结果可落 evidence_faces
- 三态断言 + scope 维度：REACHABLE/UNREACHABLE/NO_CREDENTIAL/UNVERIFIED × session|global，会话级失败不得升级为全局不可用
- 终验机器门 check-availability-claims.sh：断言无证据即拒交付；执行期 warn
- 条款落盘：Rule 97.8 + 97.7 机制段修订 + research-channels 探测步骤 + verification-gate 反作弊第 11 条
- 纠正消费：UserPromptSubmit 计数 + ≥2 次强制复述块 + 终验校验修订登记
- 回归与部署：selftest 零新增 FAIL、五位 verify 全 0、事故形态回放被拦

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | selftest-availability-claims.sh 全绿且含负控制翻转 | bash skills/task-planner/scripts/selftest-availability-claims.sh |  | P6 |
| VC-2 | pass | 门在五组夹具上判别正确（正例 PASS / 无锚 FAIL / 仅 session 证据却称全局不可用 FAIL / 假阳性不误报 / 存量兼容 SKIP） | bash skills/task-planner/scripts/check-availability-claims.sh examples/availability-claim-gate/fixtures/<case> |  | P1 |
| VC-3 | pass | 事故形态回放被拦：attach 失败→称浏览器不可用→WebFetch 顶替，门 rc=1 并指出 scope 越级 | bash skills/task-planner/scripts/check-availability-claims.sh examples/availability-claim-gate/fixtures/case-incident |  | P1 |
| VC-4 | pass | check-complete.sh 在含无效断言的夹具计划上 exit 1，清干净后 exit 0 | bash skills/task-planner/scripts/check-complete.sh examples/availability-claim-gate/fixtures/case-bad/task_plan.md; echo rc=$? |  | P3 |
| VC-5 | pass | 全量 selftest FAIL 数等于当前基线（零新增）；config.json 键数仍 53 | bash skills/task-planner/scripts/run-selftests.sh --fresh |  | P6 |
| VC-6 | pass | 部署位对账：install.sh 后五位 verify 全 0 fail 且新脚本逐位 diff 无漂移 | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  | P6 |
| VC-7 | pass | 纠正消费：同一计划第 2 次纠正注入 CORRECTION-GATE 强制复述块并落 CORR-2 决策（终验仅 warn，不阻断） | bash skills/task-planner/scripts/selftest-availability-claims.sh |  | P5 |
| VC-8 | pass | R6：git-baseline 排除面+volatile 生效且真产物仍拦 | bash skills/task-planner/scripts/selftest-git-baseline.sh |  | R6 |
| VC-9 | pass | R7：回复面无锚告警/带锚不告警/早退路径写 probe | bash skills/task-planner/scripts/selftest-availability-claims.sh |  | R7 |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：（无 —— 若无格式交付物请写 none-justified 理由）

## Phase Gates
| Goal | Depends on | Done when | Checks | Status |
|---|---|---|---|---|
| （本任务暂无Phase Gates 记录） |  |  |  |  |

## 📚 必要知识储备符合性核验（终验项）
| 必读知识源 | 核验方式(交付物对照点) | 结论(符合/偏离+说明) |
|---|---|---|
| （本任务暂无知识符合性记录） |  |  |

## 委派统计复验（Rule 25.4）
- （本任务暂无委派复验记录）

## 质量门控统计（Rule 26）
- （本任务暂无质量门控记录）

## Goal Gate (终验，所有 phase complete 后执行)
outcome: PARTIAL
blocked_reason: 交付本体 COMPLETE（7 轮审查 APPROVED、126/0、五位部署一致）；唯一残余=终验 git-baseline 无法处置本任务簿记文件（E6，框架缺陷，未降档）

---
## 交叉验证记录（Rule 108）
| 验证对象 | 机械面路径（命令+结果） | 语义面路径（复检体+结论） | 判定（一致/分歧→108.4 处置） |
|---|---|---|---|
| （本任务暂无交叉验证记录） |  |  |  |

## 5-Question Reboot Check
| # | Question | Answer (fill on resume) |
|---|---|---|
| （本任务暂无5Q 记录） |  |  |
