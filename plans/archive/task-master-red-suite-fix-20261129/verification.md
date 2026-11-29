<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-master-red-suite-fix-20261129

- task_id: `task-master-red-suite-fix-20261129`
- 时间: created_at=2026-11-29T00:58:36Z / updated_at=2026-11-29T01:26:49Z

## Goal (1 sentence)
- 红套件全绿且本分支零新增失败
- 修法零语义放宽
- 收口：合并+五位部署+verify+归档+备份删除

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 8 个红套件逐脚本 PASS（SPEC-1 等价修法口径） | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-master-red-suite-fix-20261129 && for s in selftest-execution-stability selftest-proactive-research selftest-media-dispatch selftest-media-agents selftest-mechanism-profile selftest-tool-selection selftest-summary-readability selftest-batch-pilot; do bash skills/task-planner/scripts/$s.sh >/dev/null 2>&1 ｜｜ { echo FAIL $s; exit 1; }; done; echo PASS | 逐脚本实跑全 PASS：execution-stability 19/19、proactive-research 21/21、media-dispatch 11/11、media-agents 10/10、mechanism-profile 19/19、tool-selection 12/12、summary-readability 13/0、batch-pilot 11/11（worktree 版本） | selftest |
| VC-2 | pass | 全量回归 FAIL 集 == master 基线（零新增） | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-master-red-suite-fix-20261129 && bash skills/task-planner/scripts/run-selftests.sh --fresh 2>&1 ｜ tail -5 | worktree(master 8f383a83+补丁) run-selftests --fresh: Total: 125 PASS=125 FAIL=0；master 对照 worktree 8 套件仅 execution-stability 红(17/19)，补丁后该套件 19/19 → 零新增失败 | regression |
| VC-3 | pass | 修法等价（SPEC-2）：diff 删除行逐条为旧锚/旧夹具行，无阈值下调/断言删除 | cd /mnt/data/dev/task-planner-skill/tmp/worktrees/task-master-red-suite-fix-20261129 && git diff master --numstat -- skills/task-planner/scripts | 分支相对 master 仅 selftest-execution-stability.sh 一文件（+14/-3）；其余 5 个曾修改脚本已由 S92 在 master 上改绿，回退为基线版（备份 /tmp/red-suite-backup）；删除行=旧夹具/旧注释，无断言阈值下调 | semantics |
| VC-4 | pass | 临时备份目录已删除（用户授权） | test ! -e /home/terry/.task-planner-backups/review-copies-20261129T072959 && echo PASS | rm -rf 后 test ! -e PASS；同级保留 companion/deploy-fix/relocated/task-planner/task-planner-20261129 五目录 | cleanup |
| VC-5 | pass | 合并后 verify 0 fail 且 check-complete rc=0 并归档（SPEC-1 部署派生口径） | cd /mnt/data/dev/task-planner-skill && TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh 2>&1 ｜ tail -1 | install.sh --no-backup 部署后 verify summary: 40 pass / 0 fail；五位部署位 selftest-execution-stability.sh 均含补丁（now= 1）；~/.zcode 位实跑 Total: 19 PASS=19 FAIL=0 | process |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（红套件修复前后 selftest Total 行（以 execution-stability 为例） / Text → VC-1）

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
| SPEC-1 | grep -qF 派生物 AGENTS.md | grep -qF 派生物 AGENTS.md | AGENTS.md:18 条文在位；merge→deploy→verify 40/0（A 记录） | AGENTS.md:18 | PASS |
| SPEC-2 | grep -c task-planner CLAUDE.md >= 1 | grep -c task-planner CLAUDE.md | CLAUDE.md 在位且含 task-planner 机制段；本任务不改其语义 | CLAUDE.md:1 | PASS |
