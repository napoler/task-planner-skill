<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-contract-writer-split-20261207

- task_id: `task-contract-writer-split-20261207`
- 时间: created_at=2026-12-06T18:01:32Z / updated_at=2026-12-06T20:03:58Z

## Goal (1 sentence)
- writer 分型+入口校验下沉+加载区块瘦身+防回归 selftest+部署对账全绿并合并清理

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | format-contracts.json 全部契约含 writer 枚举（render/data/agent-text）且 spec-contract.py load_contracts 对缺 writer 或非法枚举 fail（schema 同源扩展）；SPEC-1/SPEC-2 must 处置对齐（applies=S1,S2,S3,S4） | cd <worktree> 后：jq 全量断言 format-contracts.json 每条契约 has(writer) 且 writer 属于 render/data/agent-text 三枚举（jq -e 两个 all 表达式），再加 python3 skills/task-planner/scripts/spec-contract.py check --root skills/task-planner 退出 0 |  |  |
| VC2 | pass | planctl add s_units 喂 id=SU1 退出非 0 且报错含「S1」good 示例与契约 id；喂 id=S1 合法入库 rc=0（entry_check 通用通道，非 id 特判硬码） | python3 skills/task-planner/scripts/planctl.py add --plan-dir <tmp-plan-dir> --section s_units --json（SU1 拒收/S1 放行双对照回放：调用点双命中=planctl.py:917 cmd_add 接线+lib/planctl_entry_check.py:207 匹配出口，python3 实跑 SU1 rc=1 且报错含 s-unit-row+S1 示例、S1 rc=0；批回放=bash skills/task-planner/scripts/selftest-contract-writer-split.sh CW-01~13） | CW-09~13+tmp 实跑双对照+22/22 planctl 回归 |  |
| VC3 | pass | sync 后源仓 SKILL.md SPEC-INLINE 区块 ≤2000 字节、不含 render 型契约行级正反例（grep -F "｜ S1 ｜ 实施" 零命中，ASCII 竖线）、含禁令行且 lib/install-stub.sh 嵌入段 sha 一致（CR-r1 m-5 修正：全角竖线恒真不可判别，改 ASCII）；合并统一后 check 5/5 含瘦身面附闸 | cd <worktree> 后：awk 提取 SPEC-INLINE 区块 wc -c 断言 ≤2000；grep -cF "｜ S1 ｜ 实施" 结果为 0；grep 禁令词「禁手写」命中；python3 skills/task-planner/scripts/spec-contract.py check --root skills/task-planner 退出 0 |  |  |
| VC4 | pass | selftest-contract-writer-split.sh 退出 0：三断言（writer 缺失被 load_contracts 拒、SPEC-INLINE 瘦身面、SU1 入口拒收含示例）全 PASS | cd <worktree> 后：bash skills/task-planner/scripts/selftest-contract-writer-split.sh 退出 0 且输出无 FAIL 行 |  |  |
| VC5 | pass | 部署对账：install.sh 同步后 TASK_PLANNER_ROOT 指向仓内 lib/verify.sh summary 0 fail，且 selftest-format-contract.sh PASS | TASK_PLANNER_ROOT 指向仓内 skills/task-planner 后：bash lib/verify.sh 退出 0 且 bash scripts/selftest-format-contract.sh 退出 0 |  |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（spec/format-contracts.json 契约条目新形态（writer 分型+entry_check 入口校验声明） / JSON 对象片段（pretty-print） → VC1）, OE-2（planctl add/set 入口拒收报错样例（data 型契约，报错内嵌 good 示例） / stderr 单行文本 → VC2）, OE-3（瘦身后 SKILL.md 加载期格式契约区块（SPEC-INLINE 瘦身形态实物） / markdown 区块（render/sync 自 format-contracts.json writer 分型渲染） → VC3）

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
outcome: COMPLETE
verified: check-complete rc=0 @2026-12-06T20:03:58Z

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
| SPEC-1 | 本计划消费 AGENTS.md §2 源码位置铁律与 §2.6 通用性铁律（通用机制载体不特化单案例）；机判=worktree 内 grep -F 「writer」 skills/task-planner/spec/format-contracts.json → rc=0，且瘦身区块 grep -cF 「SU1」=0；反向面=直改部署位或仅点状补丁即 FAIL | grep writer rc=0 | 19 契约 writer=render9/data7/agent-text3 全合法；瘦身区块 SU1 零命中；spec-contract check 5/5 rc=0（worktree 与合并后主仓双跑） | /mnt/data/dev/task-planner-skill/AGENTS.md:2 | PASS |
| SPEC-2 | 本计划消费 CLAUDE.md 四文件 render 派生与 planctl 唯一写入口机制；机判=worktree 与主仓双跑 grep -F 「entry_check」 skills/task-planner/scripts/planctl.py → rc=0，且 spec-contract.py check → rc=0；反向面=绕过 planctl 手写派生视图即 FAIL | grep entry_check planctl.py rc=0 | add/set 双通道接线实证；SU1 入口拒收实测；spec-contract check rc=0 双跑；部署位 1957B 形态实测一致 | /mnt/data/dev/task-planner-skill/CLAUDE.md:2 | PASS |
