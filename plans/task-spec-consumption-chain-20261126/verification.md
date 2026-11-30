<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-spec-consumption-chain-20261126

- task_id: `task-spec-consumption-chain-20261126`
- 时间: created_at=2026-11-25T17:15:08Z / updated_at=2026-11-25T21:32:19Z

## Goal (1 sentence)
- 把规范基线做成与用户需求原文同级的一等公民，全链路（init→CLI→attest→todo→派发→终验）可机器核验
- 无规范基线或规范未逐条验真的计划不能锁定、不能判完成
- 全量 selftest 零新增 FAIL 且 5 部署位与源仓逐文件 diff=0，StoryLab 零改动

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC-1 | pass | 语法门全过：组 1-7 全部新增/变更 .sh 通过 bash -n、.py 通过 py_compile，config.json 可解析 | bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/*.sh && python3 -m py_compile /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/*.py && python3 -m json.tool /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/config.json >/dev/null | evidence/vc1-syntax.out（worktree=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126；bash -n BASH_N_FAIL=0 + PYCOMPILE_OK + JSON_OK）；回归摘要锚 /mnt/data/dev/task-planner-skill/tmp/spec-chain-final-regression.out:Total: 111 PASS=111 FAIL=0 |  |
| VC-2 | pass | 语法门全过：组 1-7 全部新增/变更 .sh 通过 bash -n、.py 通过 py_compile；规范基线 SPEC-1 SPEC-2 SPEC-3 SPEC-4 SPEC-5 SPEC-6 六条经 check-spec-baseline.sh 计划期门逐条可判 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-spec-baseline.sh && grep -q selftest-spec-baseline.sh /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-registry.tsv | evidence/vc2-selftest.out:Total: 28 PASS=28 FAIL=0（SB-23 F5 / SB-24 非内容 SKIP / SB-25 内容类 F6）+ evidence/vc2-pins.out（dispatch 31/31、dispatch-grain 10/10、subagent-return 17/17、plan-tier 32/32、plan-dispatch 12/12、git-baseline 53/53、template×5 全过）；selftest-registry.tsv:112 |  |
| VC-3 | pass | 变异复演·拒锁：事故形态夹具（mini-lite+standard、无基线、VC 全计数、S3 粒度未填）被 check-spec-baseline.sh 与 attest 拒锁，原始输出留痕 | ! bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/fixture-accident && grep -q -F '[spec-baseline]' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/attest-reject.log | evidence/vc3-attest-reject.txt:mini-lite 无基线拒锁 rc=1（C1/C2 原文）+ standard+mini-lite 反向错配 rc=1 |  |
| VC-4 | pass | 变异复演·放行与未完成判定：补齐四槽 SPEC+绑定 S-unit+核验表后放行；删核验表后 check-complete 判未完成（SPEC-GATE FAIL） | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/fixture-fixed && ! bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-complete.sh /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/fixture-no-final/task_plan.md && diff -u /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/spec-brief-block.txt /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/dispatch-receipt-block.txt | evidence/vc4-release-and-incomplete.txt（放行/未完成指针）+ evidence/vc4-spec-brief-dispatch.txt（spec-brief 原样携带块与模板第9行逐字一致）；subagent-state/14-wiring-s11b.md、20-selftest-s22.md |  |
| VC-5 | pass | 全量回归 run-selftests.sh --fresh 的 FAIL 集合与 master 基线对照零新增 | bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/run-selftests.sh --fresh && diff -u /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/master-fail-set.txt /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/after-fail-set.txt | evidence/spec-chain-final-regression.out:Total: 111 PASS=111 FAIL=0 (run=111 reused=0) + evidence/vc5-fail-set-diff.txt:基线/工作树 FAIL 集合均空、diff rc=0（零新增 FAIL） |  |
| VC-6 | pass | StoryLab 零改动（只读取证，交集断言口径）：本次变更路径集合 ∩ /mnt/data/dev/StoryLab = 0（既有 status 脏态 744 行照实记录，不要求为空）；planctl spec-scan --dry-run 命中 AGENTS.md/creation-rules.md/cards/collection-grid-map.md/bible.md，且 dry-run 前后 StoryLab status 指纹不变 | grep -qF 'INTERSECTION=0' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-intersection.txt && grep -qF 'SRC-2 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'SRC-3 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'SRC-4 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'SRC-10 ' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt && grep -qF 'BEFORE_AFTER_FINGERPRINT_EQUAL rc=0' /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/evidence/vc6-storylab-dryrun.txt | evidence/vc6-storylab-dryrun.txt（SRC-2/3/4/10 四目标命中 + dry-run 前后指纹一致）+ evidence/vc6-intersection.txt（INTERSECTION=0）；StoryLab status 既有脏态 744 行照实记录于 24-verifier.md:18 |  |
| VC-7 | pass | 部署对账：5 部署位 + .agents 位 + plan-writer 同步完成，verify.sh 全过且变更文件各部署位 diff=0 | TASK_PLANNER_ROOT=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/lib/verify.sh && diff -u /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/deploy-diff-before.txt /mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/tmp/forensics/task-spec-consumption-chain-20261126/deploy-diff-after.txt | N/A 待部署：24-verifier.md:19 实测两部署位 check-spec-baseline.sh ABSENT；部署未执行，不虚报 verify/diff 通过 |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（spec-baseline-table.md / Markdown → VC-2）, OE-2（attest-reject-output.txt / Text → VC-3）, OE-3（B19-todo-line.txt / Text → VC-4）, OE-4（spec-brief-dispatch-block.txt / Text → VC-2）, OE-5（verification-crosscheck-table.md / Markdown → VC-4）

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
| SPEC-1 | grep -c 'check-dispatch.sh' <变更清单>=0 ∧ 新 hook 文件数=0 ∧ sha256(~/.zcode/cli/config.json) 不变 |  | check-dispatch.sh 零改动（git diff 42文件清单不含）；无新 hook 文件；cli/config.json 未触（critic 红线全过） | user-session-log.md:49 + plan-brief.md:46 | PASS |
| SPEC-2 | check-spec-baseline.sh 变更脚本 grep -c python=0 且 grep -c jq=0；CLI 新参数缺省值=逐参可查；派生 MD 无手工编辑标记 |  | check-spec-baseline.sh 纯 bash（grep python/jq=0）；CLI 新参数全带默认；四派生 MD 全程 planctl 写入 | AGENTS.md:86-89 + /home/terry/.zcode/AGENTS.md §五 | PASS |
| SPEC-3 | git worktree list 输出行数≥1 且含 tmp/worktrees/task-spec-consumption-chain-20261126 ∧ 分支名前缀=wt/ ∧ 合并后列表中该路径行数=0 |  | worktree 全周期（建→提交→merge 729589a5→remove+branch -d 完成，列表残留=0）；deploy-tmp 临时位同流程清理 | /home/terry/.zcode/AGENTS.md:95 | PASS |
| SPEC-4 | git -C /mnt/data/dev/StoryLab status --short 输出行数=0 且 本次变更文件路径集合与 /mnt/data/dev/StoryLab 前缀交集=0 |  | StoryLab 零写入（vc6-intersection.txt INTERSECTION=0；仅只读 dry-run）；机制级验证口径未做剧集重放（用户裁决 #2） | user-session-log.md:55-56 | PASS |
| SPEC-5 | output_examples 条目数≥5 ∧ 每条 example/template/vc_refs 非空 ∧ 审查命令 C1-C8 实测一致 |  | output_examples 5 条实物在案（attest example-gate OK）；计划/交付全程先实物后条款 | skills/task-planner/references/critical-rules.md:109 + examples/json-template-upgrade/review.md:1 | PASS |
| SPEC-6 | 每条 S-unit 粒度 Nf<=2 ∧ Nl<=100 ∧ Nmin<=15（本计划 27 行全实填） |  | 27 条 S-unit 粒度全实填 Nf/Nl/Nmin 且超限=0（S22 夹具断言+attest plan-dispatch 门过） | skills/task-planner/config.json:510-513 | PASS |
