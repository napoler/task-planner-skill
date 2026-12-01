<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-authority-ledger-20261202

- task_id: `task-authority-ledger-20261202`
- 时间: created_at=2026-12-01T18:13:58Z / updated_at=2026-12-01T19:01:09Z

## Goal (1 sentence)
- authority/ 目录：权威源 JSONL（append-only）+ 派生 MD/INDEX；按主题分片，单文件 ≤64KB 自动滚动。
- authorityctl CLI：init/add/collect/search/brief/supersede/revoke/render/check；缺引文/缺用户确认 fail-closed。
- task-planner（四时点）+ task-drift-guard 接线；Rule 80.9-80.13；positioning 主题用于项目定位类权威。
- 可审查实物 + 判别性验证：正负例/滚动/篡改/幂等/回归；web3.0 定位判例回放。

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | 引文门槛 fail-closed：合法 add rc0；缺 --confirm-user rc1；伪造引文 rc3；非引用块引文 rc3 | bash skills/authority-ledger/tests/smoke.sh --case quote-gate |  |  |
| VC2 | pass | 滚动：写入超过 64KB 生成 partN；所有 jsonl/md ≤65536 字节 | bash skills/authority-ledger/tests/smoke.sh --case rotation |  |  |
| VC3 | pass | 篡改检测：手改 MD 后 check --strict rc3；render 后 rc0 | bash skills/authority-ledger/tests/smoke.sh --case tamper |  |  |
| VC4 | pass | 幂等/去重：连续 render 哈希不变；重复 add 同引文不新增条目 | bash skills/authority-ledger/tests/smoke.sh --case idempotent |  |  |
| VC5 | pass | 接线锚：task-planner SKILL 卫星路由表/收尾步骤、Rule 80.9-80.13、drift-guard 消费点、每轮锚定均含 authority 锚 | grep -rn "authority-ledger\｜authorityctl" skills/task-planner/SKILL.md skills/task-planner/references/critical-rules-part03.md skills/task-drift-guard/SKILL.md |  |  |
| VC6 | fail | 回归：run-selftests FAIL 集合与基线一致（零新增）；verify.sh 退出 0 | bash skills/task-planner/scripts/run-selftests.sh && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh |  |  |
| VC7 | pass | web3.0 判例：positioning 条目入库后 search 钱包/上链 命中该条目，brief 含该定位 | python3 -I skills/authority-ledger/scripts/authorityctl.py search --query 钱包 --status active |  |  |
| VC8 | pass | uslog 采集：collect --plan-dir 本计划输出 ≥4 候选且逐字匹配；--scan 只列不写 | python3 -I skills/authority-ledger/scripts/authorityctl.py collect --plan-dir plans/task-authority-ledger-20261202 |  |  |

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
