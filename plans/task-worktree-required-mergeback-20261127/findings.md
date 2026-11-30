<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-worktree-required-mergeback-20261127

- task_id: `task-worktree-required-mergeback-20261127`
- 时间: created_at=2026-11-26T16:50:34Z / updated_at=2026-11-26T18:47:42Z

## Requirements
- 用户原话：不能因纯 markdown 抛弃工作树；写作/小说等多行大任务强制 worktree，仅只修改一两行可豁免
- 用户原话：工作树结束后必须主动合并回主分支，禁止搁置；冲突时 STOP 报告而非静默保留
- 以规则+机器门+selftest 判别性负例+真实 worktree 端到端合并闭环交付；实现与验证全程走 worktree，不在主工作树改生产文件

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-26T16:56:12Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 缺陷①锚点：worktree-isolation.md:24-25 与 SKILL.md:211 把「只写 plans/、.md 的纯文档/调研类」默认 direct；critical-rules/SKILL 的 trivial/L0-T 豁免需补「不得绕过工作树隔离」边界。改法=按改动量/影响面判定，写作/小说大任务 must worktree，≤2 行 trivial 才豁免 — Explore 只读检索：grep -nE 命中 worktree-isolation.md:24-25,167,173；SKILL.md:31,45,211；critical-rules.md:25,106,163；check-delegation.sh:322,330,434
- 缺陷②锚点：smart-merge-back.sh:66,340,367,371-373 合并后只打印 [CLEANUP] 供主进程择机执行；selftest-smart-merge.sh:7,254-262 把 worktree保留=是 断言为 PASS；check-complete.sh 无 merge_back/smart-merge-back 强制门；planctl.py:200,2083-2084 仅有 isolation.merge_back 数据字段 — Explore 只读检索：grep -nE 命中 smart-merge-back.sh/selftest-smart-merge.sh/check-complete.sh/planctl.py 对应行号；SM-07 PASS 条件含 [ -d "$T7/task-test" ]
- A 路首轮自报 9/9 不成立：主进程在 worktree cwd 实跑 9 PASS=5 FAIL=4，根因 cwd 优先于输入形态；已打回修正，未修正前不得视为 VC1 通过 — 主进程 Bash 复跑输出：W-2 FAIL 期望 EXEMPT out=SATISFIED worktree；Total: 9 PASS=5 FAIL=4
- 主进程复跑：worktree 判定门 selftest 从主仓 cwd 与 worktree cwd 均 9 PASS=9 FAIL=0；smart-merge selftest 25 PASS=25 FAIL=0，含 SM-21 mutation 与 SM-22 cleanup-fail；A 首轮 cwd 依赖缺陷已修 — 主进程 Bash 复跑 agent-A/agent-B selftest 输出
- check-complete 新增 [worktree-close] 终验门：isolation.path 非空或 wt/<task> 存在即隔离任务；要求 merge SHA 为 base 祖先+worktree path 不存在+分支已删，缺任一 exit 1；但独立 harness 被前置 delegation gate 阻断，未能在主进程直接复现该门输出，仅完成代码复核+B 的烟雾声明 — worktree 内 check-complete.sh:2317-2418；主进程 harness 输出 DELEGATION GATE FAILED 在 gate 之前
- PLAN TAMPERED 真因定位：授权哈希一致但状态哈希不一致；需补簿记后 render+attest 重锁，不得改计划正文 — 2026-11-27 主进程命令：head -5 .plan-attestation；sha256sum task_plan.md plan-state.json；实测 plan_sha256=4b9fd4bb…=当前 task_plan.md，state_sha256=6e7365c1…≠当前 a1210e08…
- 合并前置条件成立：master=28533b45 与 wt 分支同基点；主仓仅两个与任务范围无关的 .compact-recovery.md 脏文件；工作树内 7 修改+2 新增脚本均在任务范围；Git 基线已 --late 补录且锚定隔离树 — 2026-11-27 主进程命令：git rev-parse --short master；git worktree list；git status --short（主仓/隔离树）；git-baseline.sh snapshot --late --repo <wt> rc=0
- check-scope.sh 弯引号缺陷已实证修复：原接线不可执行，修正后主仓 cwd 对 SKILL.md 写入被 [worktree-required] 阻断(rc=1)，worktree cwd 放行(rc=0)；6 个相关脚本 bash -n 全 OK — 2026-11-27 主进程 Read check-scope.sh:368-392；Edit 修复；bash -n 六脚本；bash check-scope.sh Write <target> 两次实测
- [worktree-close] 终验门已由主进程独立复现，不再仅有代码复核+B 烟雾声明：负例 FAIL(rc=1)，正例 OK(rc=0) — 2026-11-27 主进程夹具 /tmp/wtc-complete-harness/plan2 与 /tmp/wtc-close-fixture/plan；bash check-complete.sh ... 输出见 /tmp/wtc-negative.out 与 /tmp/wtc-positive.out
- 首轮全量回归对照发现新增 FAIL 并已修复：worktree=115/111/FAIL4，master 基线=114/112/FAIL2；新增 families=worktree-required(9 PASS)；新增失败=deploy-all-skills、rule23-conflict-scan，均非产品逻辑回归而是门边界/夹具状态问题 — 2026-11-27 主进程 /tmp/wtc-selftest-fresh.out 与 /tmp/wtc-selftest-master.out；单跑 /tmp/wtc-selftest-deploy-all-skills-final.out 与 /tmp/wtc-selftest-rule23-conflict-scan-final.out 全 PASS
- 用户两大诉求均已端到端闭环：大改动/纯 Markdown 交付物强制 worktree 的机器门与 selftest 在新回归中 9/9 PASS；任务完成主动合并回 master 并清理，真实合并在 699f4f99 完成且分支/worktree 均删除 — 2026-11-27 主进程 /tmp/wtc-selftest-final.out、/tmp/wtc-mergeback.out、git log/worktree list/branch list 与关键文件 grep 回读
- 终验门剩余 SPEC-GATE 失败已按真实合并证据回填：SPEC-1/SPEC-2 观测为 28533b45..699f4f99 对 AGENTS.md/CLAUDE.md 零改动，结论 PASS — 2026-11-27 主进程 git diff --name-only + check-complete.sh 报 F3/F4；经 planctl set spec_baseline observed/result/check 修正
- [spec-scan] n=27 must=2 ref=25 at=2026-11-26T16:56:12Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| 工作树判定依据=改动行数/影响面，不按文件扩展名；写作/小说等多行 Markdown 强制 worktree，仅≤2 行 trivial 可豁免 | 用户 2026-11-27 原话：写作任务不是一两行，隔离才安全；纯 markdown 不是豁免理由 |
| 任务完成必须主动 merge --no-ff 回 master 并 remove worktree + branch -d；主仓同范围脏文件时 STOP 报告，禁止静默搁置 | 用户原话：工作树结束却不合并导致搁置非常错误；正确是完成后主动合并 |
| [template-select] 本计划选 general JSON 权威模板 task_plan.template.json，standard/L1 体量 | 规则+门+脚本改造属通用机制任务，非创作类模板；对齐 tier-consistency 与项目级模板登记要求 |
| 合并回收改为强制终验门：隔离任务必须 merge_back=merged(<commit>) + worktree remove + branch -d；smart-merge-back.sh 默认执行清理，仅在显式 --no-cleanup 时保留现场 | 用户原话：工作树结束却不合并导致搁置非常错误；Explore 证据 B1/B2/B4 显示现有门把保留当 PASS 且 check-complete 无强制门 |
| PLAN TAMPERED 恢复方式=补录合法簿记与 Git 基线后 render+attest 重锁，不修改 D-1..D-4 裁决语义 | 实测 .plan-attestation 的 plan_sha256=4b9fd4bb 与 task_plan.md 当前哈希一致；state_sha256=6e7365c1 与 plan-state.json 当前 a1210e08 不一致，说明是上次锁定后通过 planctl 合法追加权威源，而非计划正文被篡改；按 Rule 51.7 登记决策再重锁，禁止改正文伪造一致 |
| 授权在隔离 worktree 内修复 check-scope.sh worktree-required 接线的 Unicode 弯引号：用等价 ASCII 双引号替换，门控语义不变；该删除行属收口复核缺陷修复而非范围删减 | drift-checker 实证原接线不可执行；用户原话要求大改动必须在 worktree 隔离，接线失效直接破坏该安全诉求；修复后主仓 cwd 阻断/worktree cwd 放行均已实测 |
| 终验委派统计簿记修正：Phase 1/4 主进程直做理由按白名单③登记，Phase 3 两名实际执行体统一登记为已注册 executor 并在 scope 区分 A/B | check-delegation 的 Handoff 交叉校验要求执行体中文别名精确命中登记表；executor(A)/executor(B) 是描述性别名而非可校验类型，导致终验门把已完成的两次委派误判为未登记。修正只登记口径，不改变实际执行事实与产物 |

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
