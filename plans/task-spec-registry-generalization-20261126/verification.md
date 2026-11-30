<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-spec-registry-generalization-20261126

- task_id: `task-spec-registry-generalization-20261126`
- 时间: created_at=2026-11-25T22:04:20Z / updated_at=2026-11-26T00:13:13Z

## Goal (1 sentence)
- 新场景夹具仅项目级声明即被机制强制（缺→FAIL→NA 补齐→PASS）
- 四槽种子行为不变；全量回归 FAIL 集==master 基线
- 种子+项目级合并与 fallback；错误信息含注册表路径
- 维度关键词命中→suggest_dims→C7 必覆盖集（NA 豁免可用）
- 四槽→注册表口径（模板/51.15/SKILL.md/CHANGELOG）
- merge+四位部署 diff=0+.agents+companion+verify.sh 0 fail

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pending | 零代码扩展变异复演（SPEC-1）：新场景夹具（executor=manga-writer 不在种子词表）仅靠项目根 .spec-registry.tsv 声明 executor+dimension worldbuilding，门输出强制 worldbuilding（缺→FAIL，NA 补齐→PASS），全程 skills/ 零改动 | bash skills/task-planner/scripts/selftest-spec-baseline.sh 2>&1 ｜ tail -5 输出含 SB-26 零代码扩展断言组全 PASS | evidence/vc1-gate-harness.txt（五腿 harness）+ evidence/sb-selftest-33.txt SB-27/28（零代码扩展 rc=1→NA rc=0） |  |
| VC-2 | pending | 兼容腿（SPEC-2）：SB-01..25 既有断言全绿 + 全量 selftest FAIL 集==master 基线零新增 | bash skills/task-planner/scripts/run-selftests.sh --fresh 后 FAIL 集与 master 基线 diff 为空 | evidence/sb-selftest-33.txt（SB-01..25 全绿）+ evidence/s14-full-regression.txt（111/111 FAIL=0 fresh） |  |
| VC-3 | pending | 注册表解析（SPEC-3）：种子+项目级合并与 fallback 断言（文件缺失回内置默认）；C7 错误信息含注册表路径 | bash skills/task-planner/scripts/selftest-spec-baseline.sh 2>&1 输出含 SB 注册表解析/fallback 断言 PASS | harness c 腿 fallback rc 一致（evidence/vc1-gate-harness.txt）+ SB-29 |  |
| VC-4 | pending | spec-scan 归纳（SPEC-3,SPEC-4）：维度关键词命中候选 → suggest_dims 落 sidecar+回执 → C7 必覆盖集含归纳维度（NA 豁免可用） | python3 skills/task-planner/scripts/planctl.py spec-scan --plan-dir <夹具> 输出含 suggest_dims + SB 归纳断言 PASS | evidence/ 归纳自测 a/b/c 三档 + harness d 腿（归纳 logic 强制） |  |
| VC-5 | pending | 文案条款同步（SPEC-3）：四槽→注册表口径；模板 4 JSON note 升级；51.15 增补；SKILL.md SOP 行；CHANGELOG | grep -c 四槽 templates/json/*.template.json references/critical-rules.md 断言口径已升级且种子说明保留四槽出处 | worktree 改动面 10 文件 grep 复核（四模板 JSON 合法+51.15/SKILL.md/CHANGELOG 增补句在位） |  |
| VC-6 | pending | 部署（SPEC-2,SPEC-5）：merge --no-ff 回 master + 四位部署 diff=0 + .agents 位 + companion + verify.sh 对账 0 fail；worktree 合并后清理（tmp/worktrees/task-spec-registry-generalization-20261126） | TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh 输出 0 fail + 部署位逐文件 diff=0 | master 85b2f200 merge+worktree 清理；五部署位 9 文件逐对 cmp 全 SAME（DIFF=0）；verify.sh hardcoded-paths 告警=既有基线形态 |  |
| VC-7 | pending | 交集断言（SPEC-2,SPEC-6）：本任务改动∩他任务目录=0（干净收口；写入通道全程 planctl——CLAUDE.md:47 权威源契约） | git -C 主仓 show --stat HEAD 输出文件清单∩他任务目录=空 | worktree 改动面=10 文件+config/，∩他任务目录=空（git status 干净收口） |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（种子注册表 config/spec-registry.tsv（节选） / TSV 5 列 → VC-3, VC-4）, OE-2（项目级声明示例（漫画项目零代码接入） / TSV 同格式 → VC-1）, OE-3（C7 新输出与拒锁示例（新场景缺维度覆盖） / 门输出文本 → VC-1, VC-3）, OE-4（spec-scan 归纳回执示例 / CLI 输出 → VC-4）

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
| SPEC-1 | 夹具 manga-writer+worldbuilding: gate rc=1(缺维度) → NA 补齐 → rc=0; git diff skills/ =空 | bash skills/task-planner/scripts/selftest-spec-baseline.sh 新 SB 断言组 | SB-27/28 实证：项目级声明 worldbuilding+manga-writer → C7 rc=1 含注册表路径 → NA 补齐 rc=0；skills/ 零改动（evidence/sb-selftest-33.txt） | skills/task-planner/scripts/check-spec-baseline.sh:21-24 | PASS |
| SPEC-2 | selftest-spec-baseline SB-01..25 全 PASS ∧ run-selftests FAIL 集与 master diff 空 | run-selftests.sh --fresh 对照基线 | SB-01..25 全绿（evidence/sb-selftest-33.txt）∧ 全量 111/111 FAIL=0 fresh（evidence/s14-full-regression.txt） | skills/task-planner/scripts/run-selftests.sh:85-123 | PASS |
| SPEC-3 | D 合并语义==设计表；NA 逃生口全员可用；错误信息含注册表路径 | SB 注册表解析+归纳断言组 | 五腿 harness：种子 content-all 四槽/项目级 project/opt-in 声明/归纳 .spec-scan.tsv 三源合并强制（evidence/vc1-gate-harness.txt b/d 腿）；fallback 腿 rc 一致（c 腿） | skills/task-planner/scripts/check-spec-baseline.sh:21-24 | PASS |
| SPEC-4 | grep -E 禁用工具链 命中=0 ∧ rc∈{0,1,2} ∧ attest 与 check-complete 消费面零改动 | bash -n + 语法与契约断言 | bash -n PASS；rc 0/1/2 契约实测（harness 五腿）；门脚本无 python/jq 调用（grep=0）；l0-lite/F6 零改动 | skills/task-planner/scripts/check-spec-baseline.sh:17-19 | PASS |
| SPEC-5 | output_examples 条数 ≥1 ∧ git worktree list 含 tmp/worktrees/task-spec-registry-generalization-20261126（示例实物先于条款落盘） | output_examples 非空 ∧ git worktree list 含本任务 | output_examples OE-1..4 已登记产出示例实物；worktree tmp/worktrees/...已 merge 清理（git worktree list 命中=0） | AGENTS.md:29 | PASS |
| SPEC-6 | 写入通道=planctl add/set ×40+ 次实证 ∧ MD 派生视图手工 Edit=0 次（render 后不手改） | plan-state.json 为写入通道（本计划已实证） | 全程写入通道=planctl（40+ 次 add/set 实证）；MD 派生视图手工 Edit=0；render 刷新 12+ 次 | CLAUDE.md:47 | PASS |
