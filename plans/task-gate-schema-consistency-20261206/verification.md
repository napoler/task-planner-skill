<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-gate-schema-consistency-20261206

- task_id: `task-gate-schema-consistency-20261206`
- 时间: created_at=2026-12-06T04:17:58Z / updated_at=2026-12-06T05:14:48Z

## Goal (1 sentence)
- 机械矛盾闭环：F7 门引导的 research[].note 可经 planctl 正规通道写入，台账不再被迫直写
- 通用机制落地：门-schema 一致性对账门 + selftest，防同型矛盾复发（通用性升级改造，非点状补丁）
- 存量清账+收口：schema 外字段清点、FAILOPEN waiver 对账登记、部署+verify 对账

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | planctl 正规通道写 research[].note 成功 | SPEC-1/SPEC-2 点名；tmp 夹具 planctl init 后 add --section research 带 note 条目 rc=0 且落库（写前基线 rc=1 已实证） | 2026-12-06 实跑：worktree 版 add 带 note rc=0，落库 note=[wheel-check] decision=build 复验一致；显式空 note/无 note 存量 rc=0 兼容 |  |
| VC2 | pass | 对账门正反双锚 | SPEC-1/SPEC-2 点名；bash skills/task-planner/scripts/check-gate-schema-consistency.sh 现仓 PASS rc0+夹具注入 FAIL rc1+selftest 全绿 | 主进程复验实跑：门 PASS 39 section/233 字段键（4 处注册表豁免已复核真实）；selftest PASS=6 FAIL=0（T2/T3 反例夹具 FAIL 定位正确）；worktree planctl 系 selftest 回归仅 chokepoints T04 两断言败=master 基线存量失败（主仓对照同败），非 S1/S2 回归 |  |
| VC3 | pass | F7 门端到端 | SPEC-1/SPEC-2 点名；夹具含 wheel-check note 条目（经 planctl 写入）: bash check-research-footing.sh <夹具> --only F7 → PASS F7 | S3 三态实测：网络锚 PASS/无条目 FAIL rc=1 引导语含 note 引导/本地锚+声明 PASS；attest 链真实拦截后 PASS（.plan-attestation SHA 26a49664） |  |
| VC4 | pass | 存量清账回执 | SPEC-1/SPEC-2 点名；清点脚本对全仓 plans/*/plan-state.json 出回执+decisions FAILOPEN 对账登记+verify.sh N pass/0 fail rc=0 | 66/66 存量 validate 全过+灵敏度抽查（ghost_field 副本 rc=1 被拦）；246 条 waiver 对账+D3 处置裁决+4 条数量锚 F5；部署后 verify.sh 41 pass/0 fail rc=0（部署位门 PASS+schema note 在位） |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE1（修复后正规写入口正例 / bash 会话记录（写前 rc=1 vs 写后 rc=0） → VC1）, OE2（通用对账门输出形态 / bash 门输出（正例 PASS/反例 FAIL） → VC2）, OE3（F7 门端到端 / bash 门输出 → VC3）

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
- （本任务暂无Goal Gate 记录）

---
## 交叉验证记录（Rule 108）
| 验证对象 | 机械面路径（命令+结果） | 语义面路径（复检体+结论） | 判定（一致/分歧→108.4 处置） |
|---|---|---|---|
| （本任务暂无交叉验证记录） |  |  |  |

## 5-Question Reboot Check
| # | Question | Answer (fill on resume) |
|---|---|---|
| （本任务暂无5Q 记录） |  |  |

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-1 | AGENTS.md §2.5 output_examples≥3 条OE ⇄ example/template/vc_refs 齐备 | attest example-gate OK 3 条可审查示例（attest rc=0 锁定在案） | .plan-attestation SHA-256 06a66b86+example-gate OK（attest 输出 2026-12-06） | /mnt/data/dev/task-planner-skill/AGENTS.md:1 | PASS |
| SPEC-2 | CLAUDE.md 唯一写入口 ⇄ 状态写入 100% 经 planctl 且 rc=0 ≥1 次实跑 | 全程 planctl add/update/set/render/vc-pass/phase-done 实跑（40+ 次调用全 rc=0 或门控拒绝如实披露） | plan-state.json 簿记+3 plan-commit（f33b977c/5f298dcc/f8edab52）在案 | /mnt/data/dev/task-planner-skill/CLAUDE.md:1 | PASS |
