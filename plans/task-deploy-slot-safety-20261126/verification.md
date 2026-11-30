<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-deploy-slot-safety-20261126

- task_id: `task-deploy-slot-safety-20261126`
- 时间: created_at=2026-11-26T13:09:02Z / updated_at=2026-11-26T16:24:15Z

## Goal (1 sentence)
- smart-merge-back.sh 四处安全缺陷修复：①slot 身份断言(basename=skill名+精确命中默认根,不受allow-home-slot影响)②F5 备份换位+失败自动回位 ③post-verify 路径身份断言 ④legacy 恢复失败中止
- selftest 负例回放：父目录 slot 必须 REJECTED+事故流程不可绕过；既有 selftest 零新增 FAIL

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | SPEC-1（AGENTS.md 零改动）：slot 身份断言在位，父目录级 slot（basename≠task-planner）在 --allow-home-slot 下仍 REJECTED，且默认根祖先/后代不得放行 | grep -n "slot-identity\｜basename" skills/task-planner/scripts/smart-merge-back.sh；selftest 负例 parent_slot_rejected rc=6 | SM-17 PASS rc=6 [slot-identity]；SM-08/10/12/13 零改动；master 基线 SM-17 FAIL 判别成立 |  |
| VC2 | pass | F5 swap 备份换位：旧 slot 先 mv 到 cache backup（skills 扫描根外），post-verify PASS 后才删；失败路径回位且物理保留备份 | grep -n "backup\｜quarantine" skills/task-planner/scripts/smart-merge-back.sh 检查 swap 段顺序；selftest backup_swap_reversible PASS 且 cache 物理 backup>=1 | SM-18 PASS rc=1 slot回位md5不变 scan残留0 cache物理backup=1；master 基线 FAIL |  |
| VC3 | pass | post-verify 路径身份断言：篡改 slot basename 时输出 IDENTITY-MISMATCH 而非假绿 IDENTICAL | selftest postverify_identity PASS；grep -n "IDENTITY-MISMATCH\｜slot_identity_ok" 脚本 post-verify 段 | SM-19 PASS rc=6 identity-reject在 无假绿IDENTICAL；grep IDENTITY-MISMATCH/slot_identity_ok master 行 611/677 |  |
| VC4 | pass | SPEC-2（CLAUDE.md 零改动）+ 回归零新增 FAIL：selftest-smart-merge.sh + selftest-deploy-all-skills.sh + bash -n 全绿/与基线一致 | bash skills/task-planner/scripts/selftest-smart-merge.sh；bash skills/task-planner/scripts/selftest-deploy-all-skills.sh；bash -n scripts/smart-merge-back.sh | SM Total 22 PASS=22 FAIL=0；DA TOTAL 7 PASS/0 FAIL；lazyref 172 pass/0 fail；git diff --name-only 仅 3 脚本 |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（slot-safety-验收形态 / Markdown → VC1）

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
| SPEC-1 | AGENTS.md 本任务零改动；终验 git diff 无 AGENTS.md 差异行 |  | 待终验 | AGENTS.md:29 | 待终验 |
| SPEC-2 | CLAUDE.md 本任务零改动；终验 git diff 无 CLAUDE.md 差异行 |  | 待终验 | CLAUDE.md:1 | 待终验 |
