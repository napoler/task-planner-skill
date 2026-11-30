# 27-cfix — 26-critic C1-C4 修复与逐项实测（Test Engineer / 宿主降级 general-purpose 承载）

- 时间：2026-11-26
- WT：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126`
- PLAN：`/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126`
- 依据：`subagent-state/26-critic.md:52-73`（C1-C4 全文）、`SKILL.md` / `check-spec-baseline.sh` / `selftest-spec-baseline.sh` / `check-subagent-return.sh` / `selftest-subagent-return.sh` / `templates/subagent_dispatch.md` 现状全文。
- 护栏遵守：SPEC-2 方向=收紧（F5 新增门禁、F6 阻断绕过、回执第 9 行位置/空值/重复/必填模式均收紧，前 8 字段逻辑不变）；未执行任何 git 写操作（无 add/commit/switch/merge/reset），StoryLab 零写入；`check-dispatch.sh` 零改动（受 SPEC-1 保护）。

## 一、C1 回执冲突（critic 指位 26-critic.md:52-56）

- 原冲突锚：`WT/skills/task-planner/templates/subagent_dispatch.md:83,94`；`WT/skills/task-dispatch/references/critical-rules-dispatch.md:58,66,237`（只读未改）；`WT/skills/task-dispatch/scripts/check-subagent-return.sh:24,35-45`。
- 修法（增量，旧夹具零替换）：
  - `check-subagent-return.sh`：`FIELDS` 前 8 字段判据原样不变（:34 附近）；判据二白名单追加 `spec_receipt`（:51 附近）；判据三重写为「confidence 后最多一行非空 spec_receipt，可夹 ``` 围栏/空白，重复/空值/位置错误 rc=1」（:54 附近）；新增 CLI `--require-spec-receipt`（基线计划模式，缺行 rc=1 并点名字段；默认关闭，旧调用方零影响）。
  - `templates/subagent_dispatch.md`：头部填写指引③、§7 标题行、`dispatch-examples` 引用段/`**返回前必做**` 措辞统一为「8 字段之后仅允许可选第 9 行非空 spec_receipt，其后除围栏外不得有任何内容」，与脚本口径一致；第 9 行仍写在 confidence 之后。
  - `selftest-subagent-return.sh`：追加 A13-A17（8+1 合规 rc=0 / 块尾附加 rc=1 / 模板+脚本三面一致 / 基线模式缺行 rc=1 / 基线模式含行 rc=0）；内置夹具由 5 增至 12（6-7 为 9 行正例，8-10 为位置/块尾/空值负例，11-12 为必填模式）。
- 实测：`check-subagent-return.sh --selftest` 12/12 rc=0；`selftest-subagent-return.sh` `Total: 17 PASS=17 FAIL=0`；`selftest-dispatch.sh` 31/31、`selftest-dispatch-grain.sh` 10/10。
- 边界说明：脚本只校验回执形态，不读计划；「存在 SPEC 行的计划必填 / 无基线填 none」由派发侧文本契约 + 主进程传 `--require-spec-receipt` 承担（已在 A16/A17 机器化）。

## 二、C2 终验证据锚漏检（critic 指位 26-critic.md:58-62）

- 原缺口锚：`WT/.../check-spec-baseline.sh:176-191,247-255`（`extract_final_rows()` 丢 c[6]；F3 只查 obs、F4 只查 concl）。
- 修法：`extract_final_rows()` 输出四列 `id/obs/concl/anchor`（新增 c[6]）；终验循环读取 anchor 并新增 F5「空/占位/TBD/none/N-A/尖括号未替换 → `[spec-baseline] ✗ F5(⑤) <sid> 证据锚列为空或占位(…)`」，与观测列同用 `PLACEHOLDER_OBS` 口径；头部注释「终验四项」更新为五项。
- 实测：`selftest-spec-baseline.sh` SB-23（`fixture-final-no-anchor`：观测 0 hit + 结论 PASS 不动，仅清空 SPEC-3 证据锚）→ rc=1 且 stderr 含 F5；正例 SB-01..04 仍 rc=0。

## 三、C3 零 SPEC 绕过面（critic 指位 26-critic.md:64-67）

- 原缺口锚：`WT/.../check-spec-baseline.sh:222-228,265-267,305-310,347-375`；`attest-plan.sh:350-355`（只读未改）；`selftest-spec-baseline.sh:290-323`（旧 SKIP 正例保留）。
- 修法：抽出 `is_content_plan()` 单一词表判定（template_type/template_ref 命中 CONTENT_TEMPLATES ∨ state.scenarios 命中创作词 ∨ S-unit 执行体命中 CONTENT_EXECUTORS），计划期 C7 与终验期共用；`--final` 先 `extract_sunits`，`n_spec=0` 时仅非内容类保留 SKIP（旧提示字面不变，legacy 不误伤），内容类直接 `fail 'F6' '⑥' '内容类计划零 SPEC（四槽 NA-only 不放行终验跳过）'` 并走统一失败出口（删旧 `.spec-final.json`、rc=1）。
- 实测：SB-24 非内容零 SPEC rc=0 + 指定跳过提示；SB-25 内容类零 SPEC rc=1 + stderr F6 + 未落 sidecar；SB-21/22 旧正例仍过；`selftest-spec-baseline.sh` `Total: 28 PASS=28 FAIL=0`。

## 四、C4 证据链闭环（critic 指位 26-critic.md:69-73）

- 用工作树 `planctl.py set --section vcs` 逐条填实 7 条 `evidence`（VC-1..7），并把 VC-6 `criterion`/`command` 改为交集断言口径（StoryLab 既有 744 行脏态照实记录，不再用 `test -z git status` 必 FAIL 判据），PB1 进度占位一并实填；`planctl validate` PASS、`planctl render` 已重渲染三派生视图（未手工 Edit 派生视图）。
- 持久化缺失证据：`evidence/vc1-syntax.out`（worktree 路径 + BASH_N_FAIL=0/PYCOMPILE_OK/JSON_OK；摘要锚 `tmp/spec-chain-final-regression.out`）、`evidence/vc2-selftest.out`（28/28）、`evidence/vc2-pins.out`（受影响 pin 逐条）、`evidence/vc4-spec-brief-dispatch.txt`（spec-brief CLI 逐字携带块 + 模板第 9 行）、`evidence/spec-chain-final-regression.out`（fresh 111/111）、`evidence/vc5-fail-set-diff.txt`（基线与 worktree FAIL 集合均空、diff rc=0）、`evidence/vc6-storylab-dryrun.txt`（SRC-2/3/4/10 四目标 + 前后指纹 diff=0）、`evidence/vc6-intersection.txt`（INTERSECTION=0）；原有 `vc3-attest-reject.txt` / `vc4-release-and-incomplete.txt` 保留并在 VC 证据面引用。
- `subagent-state/evidence/VC-1.md`..`VC-7.md` 七份计划期占位全部改写为执行期实填指针；`grep -rn '待执行期回填' plan-state.json/task_plan.md/findings.md/progress.md/verification.md/subagent-state/evidence` 零命中；VC-7 如实写 N/A 待部署，不虚报。
- 实测：VC-6 新 command 按字面 bash 复跑 rc=0；全量 fresh `Total: 111 PASS=111 FAIL=0 (run=111 reused=0)`；受影响 pin 逐条 rc=0（dispatch 31/31、dispatch-grain 10/10、subagent-return 17/17、plan-tier 32/32、plan-dispatch 12/12、git-baseline 53/53、template 五支 24/8/8/8/8）；`/tmp/spec-baseline-selftest.*` 无残留、`.dispatch-inflight` 无残留。

## 五、未纳入本轮范围（如实交接，不冒充已修）

- I1（check-dispatch.sh 机器绑定缺，红线禁改）仍属部分交付；I2 内容类词表窄（general-purpose/executor 未纳入 CONTENT_EXECUTORS）；I3 `templates/verification.md:38` 的 `--final` 用法错误；I4 放行 SHA/T-MR 簿记滞后；W1 B19 文案与零 SPEC 语义冲突；W2 VC-7 部署未发生。均未在本次四项修复范围内，未写入。
- 本轮只改 WT 内 5 个文件 + PLAN 的 plan-state/派生视图/evidence/subagent-state/evidence 与本检查点；未改 StoryLab、未改 check-dispatch.sh、未改任何 agent 定义或 frontmatter。

## 六、返回结论（8+1 字段契约，基线计划含 SPEC 行故带第 9 行）

status: done
acceptance: 5/5 pass — [1:C1 8+1 回执校验 12/12 + 17/17 + 基线必填模式 rc=1/0:PASS 2:C2 F5 负例 SB-23 rc=1 含 F5:PASS 3:C3 SB-24 SKIP rc=0 / SB-25 内容类 rc=1 含 F6:PASS 4:全量 111/111 + pin 逐条 rc=0:PASS 5:evidence_faces 占位清零 + VC-6 命令 rc=0:PASS]
files: `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-dispatch/scripts/check-subagent-return.sh` (+C1 白名单/块尾/必填模式/12 夹具); `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/templates/subagent_dispatch.md` (+措辞一致); `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-subagent-return.sh` (+A13-A17); `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/check-spec-baseline.sh` (+F5/F6/is_content_plan); `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126/skills/task-planner/scripts/selftest-spec-baseline.sh` (+SB-23/24/25); `/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/plan-state.json` (planctl 写)；同目录 `task_plan.md`/`progress.md`/`verification.md` (planctl render)；`evidence/` 8 份证据文件；`subagent-state/evidence/VC-1.md`..`VC-7.md`；本检查点
evidence: `evidence/vc1-syntax.out`; `evidence/vc2-selftest.out:Total: 28 PASS=28 FAIL=0`; `evidence/vc2-pins.out`; `evidence/spec-chain-final-regression.out:Total: 111 PASS=111 FAIL=0 (run=111 reused=0)`; `evidence/vc5-fail-set-diff.txt:FAILSET_DIFF_EMPTY rc=0`; `evidence/vc6-intersection.txt:INTERSECTION=0`; `evidence/vc6-storylab-dryrun.txt:BEFORE_AFTER_FINGERPRINT_EQUAL rc=0`; `evidence/vc3-attest-reject.txt`; `evidence/vc4-spec-brief-dispatch.txt`
checkpoint: `/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/subagent-state/27-cfix.md` (status: done)
findings_written: yes — 本检查点（派生视图禁手工 Edit，均经 planctl 写入/渲染）
blockers: VC-7 N/A（部署未执行，两部署位仍 ABSENT）；I1/I2/I3/I4/W1/W2 属批评报告其他发现，未在本轮四项范围
confidence: HIGH
spec_receipt: SPEC-1 | 观测: 未执行 git 操作；CLI 配置与 hook 未改，见 evidence/vc1-syntax.out | PASS；SPEC-2 | 观测: check-spec-baseline.sh 纯 bash（grep/sed/awk/sha256sum），新增 CLI 仅 check-subagent-return.sh --require-spec-receipt（显式必填开关，缺省行为不变），派生 MD 仅 planctl render | PASS；SPEC-3 | 观测: 全程在 WT 绝对路径写入，未执行 git 写操作（合并/清理由主进程白名单动作负责） | PASS；SPEC-4 | 观测: StoryLab 零写入；INTERSECTION=0；744 行既有脏态照实记录 | PASS；SPEC-5 | 观测: output_examples 5 条原样保留，C1-C8 审查命令未改 | PASS；SPEC-6 | 观测: 本次新增/修改文件均按规则实填，无 SKIPPED 粒度占位 | PASS
