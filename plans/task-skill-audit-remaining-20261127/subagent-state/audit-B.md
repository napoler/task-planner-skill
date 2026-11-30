# audit-B.md — S3 门链/自测/技能体系误绿审计检查点（executor B，2026-11-27）

## 0. 范围与写入声明（先于发现）

- 用户原话锚：`user-session-log.md #1` —「连安装脚本都存在着巨大隐患 , 那么也意味着 当前skill的问题极其多 也没有达到所谓的完成任务 必须审核分析还有的问题」。
- 本轮角色：S3 只读审计。审计对象=`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-*.sh`、`selftest-*.sh`、`run-selftests.sh`、`attest-plan.sh`、`lib/verify.sh`、`references/critical-rules.md`（Rule 51/74/103/113/115/116）、`templates/`、`examples/json-template-upgrade/review.md` 及门间调用关系。
- **写入声明**：仓库内只写了本文件 `audit-B.md`；**未修改任何 `skills/` 文件、未执行任何部署、未触碰部署位内容、未执行真实 selftest 全量回归**。
  - 例外披露 1：必做第 0 步脚本 `project-inventory.sh` 自身产出 `/mnt/data/dev/task-planner-skill/.inventory.tsv`（6782 entries，untracked，非 gitignore）。这是强制索引命令的副作用，非本人编辑。
  - 例外披露 2：判别性反例 D1/D2/D3 的夹具全部建在 `/tmp/auditB-discriminator-20261127/`、`/tmp/auditB-verify-20261127/`，HOME 隔离到夹具内；**未写入仓库、未触碰真实工具位**。
- SPEC 锚零改动复验：`git -C /mnt/data/dev/task-planner-skill diff --name-only -- AGENTS.md CLAUDE.md | wc -l` → **0**；`git status --short --untracked-files=no -- skills/` → 空。
- 第 0 步索引输出摘要：`[project-inventory] wrote 6782 entries -> /mnt/data/dev/task-planner-skill/.inventory.tsv`（exit 0，耗时 >120s 后台完成）。

## 1. 发现表（七要素）

| ID | 等级/状态 | 绝对路径:行号 | 可复制命令 | 原始输出摘要 | 根因 | 风险 + 建议 + 复验命令 | 置信度 |
|---|---|---|---|---|---|---|---|
| AUD-B-001 | **P0 / 未决** | `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/run-selftests.sh:100-104`、`146-153`、`158-164`、`89-95` | 见 §2 D1；`find /home/terry/.cache/task-planner-selftest -maxdepth 1 -type f -print0 \| xargs -0 cat \| awk '{t++;if($2==0&&$3==0)z++}END{printf "total=%d zero=%d\n",t,z}'` | D1：`Total: 2 PASS=2 FAIL=0`，其中 `selftest-vacuous (rc=0 PASS=0 FAIL=0)` 被计为 PASS；其缓存=`0 0 0`。真实缓存：32,298 条中 **1,589 条 `0 0 0`** | PASS 判定只看 `rc==0 && f==0`，从不检查 `p>0`；SKIP 计数完全不参与汇总；`_cache_valid` 正则 `^[0-9]+ [0-9]+ [0-9]+$` 接受 `0 0 0` 为有效缓存 | 风险：用户质疑的「全量 selftest 绿 / 完成任务」核心证据可被零断言运行支撑；jq 缺失导致的 SKIPPED 被当 PASS。建议：PASS 需 `rc==0 && p>0 && f==0`；SKIPPED>0 单列并要求披露/失败；缓存拒绝 `p==0`。复验：D1 期望 `Total: 2 PASS=1 FAIL/SKIP=1` | HIGH |
| AUD-B-002 | **P1 / 未决** | `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-gate-degraded.sh:86-90`、`126-127`；触发实例 `/.../check-state-consistency.sh:50`、`/.../check-complete.sh:790` | 见 §2 D2a/D2b；`grep -rnF 'check-gate-degraded.sh' .../scripts/*.sh .../lib/*.sh \| grep -v selftest-gate-degraded` | D2a/D2b 均输出 `[gate-degraded] ✓ 门链无降级（观察门 1 个均含实质判定; 机器落盘 0 项）`，`exit=0`；全仓运行脚本中**无调用者**（仅 selftest/registry/文档提及） | `VERDICT_RE` 含 `PASS`、`WARN`，且 126-127 行「判定优先」只要命中任一即 `continue`；于是 fail-open 的 `[state-consistency] PASS (fail-open: 无 task_plan.md, 无可判定面)` 与 warn 不阻断的 `EVIDENCE-ANCHOR WARNING` 均被当作「门实际判过」 | 风险：唯一用于暴露「门没跑/降级放行」的门系统性少报，且从未接入 attest/check-complete 运行链；`✓ 门链无降级` 本身即假绿。建议：判定优先前先排除 `fail-open/SKIPPED/warn 档不阻断` 行；无痕迹面不得 exit 0 放行；接入终验链。复验：D2a/D2b 期望 exit 1 + 2 条 `[gate-degraded] ✗` | HIGH |
| AUD-B-003 | **P1 / 未决** | `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:96-121`、`128-156`、`189-198`、`351-361` | 见 §2 D3 | D3：部署薄壳 `scripts/check-complete.sh` 与 canonical 明确 diff 不同（`echo MUTATED_DEPLOYED_SCRIPT`），verify 仍输出 `[verify] summary: 16 pass / 0 fail`，`exit=0` | 薄壳静态对账循环只遍历 `references/templates/config.json/schemas`（注释明写排除 `scripts`/`lib`）；脚本身份仅做「无裸硬编码路径」扫描；唯一内容对账是 `zcode-sp-inject.sh`；check 5/6 跑的是 canonical 而非部署位 | 风险：hook 实际指向部署位脚本，部署位脚本被篡改/过期时 verify 仍绿，直接推翻 AGENTS.md §4「verify.sh 对账门」保证。建议：薄壳分支对 `scripts/`/`lib/` 做逐位 cmp（或哈希清单），check 5/6 从部署位执行。复验：D3 期望 `FAIL ... deploy drift` 且 exit 1 | HIGH |
| AUD-B-004 | P2 / 未决 | `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-spec-baseline.sh:611-625`；`/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md:296` | `ls -la /mnt/data/dev/task-planner-skill/.source-registry.tsv`；`grep -nF '[source-gate] SKIP (no .source-registry.tsv)' .../check-spec-baseline.sh` | `ls: cannot access '.source-registry.tsv': No such file or directory`；门代码 `:623 printf '[source-gate] SKIP (no .source-registry.tsv)'`，rc 不受影响 | Rule 115.3 声明「声明源须被消费」，但 canonical 仓库无种子注册表 → 门在本仓零判定面，永远 SKIP | 风险：内容类计划可在零源消费情况下通过 spec 门；「声明源已消费」的完成声称无判别性证据。建议：提供种子 `.source-registry.tsv` 或令内容类计划缺注册表时显式 FAIL/WARN 披露。复验：补注册表后构造缺 `spec_baseline` 条目夹具，期望 `[source-gate] FAILED` | MEDIUM |
| AUD-B-005 | P2 / 未决 | `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-lazy-refs.sh:226`；`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-lazy-refs.sh:151-172`；`/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md:318`、`:326` | `bash .../check-lazy-refs.sh --root /mnt/data/dev/task-planner-skill \| tail -1`；`grep -nE 'deploy\|部署\|thin\|symlink' .../selftest-lazy-refs.sh` | 门输出 `[lazyref] summary: 175 pass / 0 fail, rc=0`；selftest 中部署形态关键词 grep **零命中**；但 LR-11 mutation 真实存在（删 `触发：` token → 期望 rc=1） | L1-L3 只扫 SKILL.md 指针行，L4 只查 references 可达性；Rule 116.4「深层互引路径存在」与 116.8「部署位实测 VC5」无机器门覆盖 | 风险：条款声明强于机器事实；部署位薄壳/全量/软链三态下指针形态未证。建议：为深互引加路径存在判定，并给 selftest 加三态夹具。复验：新夹具删深互引目标文件，期望门转 FAIL | MEDIUM |
| AUD-B-006 | P2 / **已修** | `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/run-selftests.sh:86-95`、`:112-113`、`:149-150`、`:162` | `sed -n '86,95p;112,113p' .../run-selftests.sh`；`grep -rlE '^0 [0-9]+ [1-9][0-9]*$' /home/terry/.cache/task-planner-selftest` | 代码含 `_cache_valid` 正则校验 + `rc=0 && f>0 → rc=1`，复用路径也要求 `f==0`（原「read 失败 `0 999 999` 假绿」已堵）；但真实缓存仍存 `07fb3b79...: 0 999 999`（语义无效格式，会被复用判 FAIL=假红） | 历史缺陷（缓存损坏按 rc=0 PASS 复用）已由格式校验+FAIL 强制修掉；残留缺陷是只校验格式不校验语义（`p/f` 合理性、`0 999 999`） | 风险：假红噪声掩盖真实 FAIL 统计；与 AUD-B-001 的 `0 0 0` 假绿同源。建议：`_cache_valid` 追加 `p>0` 且 `f<某上界` 语义校验并清理遗留缓存。复验：喂 `0 999 999` 期望强制重跑 | HIGH（已修部分）/ MEDIUM（残留） |
| AUD-B-007 | P2 / 未决 | `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:213-221`、`:226`、`:240`、`:301-303` | `sed -n '213,221p' .../lib/verify.sh` | 检查 7 对 `"$HOME/.claude/CLAUDE.md"`、`".../commands/"` 做 `grep 2>/dev/null`，不存在时 `unmigrated` 为空 → `pass "external references migrated"`；检查 8 的 claude/zcode 分支在配置文件缺失时不产生任何 pass/fail | 空集合通过：对不存在的目标做负向搜索得空结果，等同「已迁移/已注册」；条件分支未记录「未检查」状态 | 风险：`N pass/0 fail` 可包含从未执行的检查；无工具配置时钩子注册状态不可知。建议：目标缺失时输出显式 SKIP 计数，摘要加 `skipped=N`；负向搜索前先断言目标存在。复验：隔离 HOME 无 `.claude/` 时期望 SKIP 而非 PASS | MEDIUM |

**计数**：P0=1（AUD-B-001）、P1=2（AUD-B-002/003）、P2=4（AUD-B-004/005/006/007）；状态：已修=1、未决=6、误报=0。

## 2. 判别性反例（P0/P1 每条均给负例，非仅 PASS 佐证）

### D1 — 零断言 selftest 被计为 PASS（对应 AUD-B-001，证据化复现）
夹具：`/tmp/auditB-discriminator-20261127`，HOME 隔离到该目录，缓存隔离到 `$FX/cache`，复制真实 `run-selftests.sh` 后新增两个假 selftest（一个 `PASS=0 FAIL=0 SKIPPED=7` 且 `exit 0`，一个正常 `PASS=1 FAIL=0`）。
```
$ HOME="$FX/home" TASK_PLANNER_SELFTEST_CACHE_DIR="$FX/cache" bash "$FX/scripts/run-selftests.sh" --fresh
[run]    selftest-real (rc=0 PASS=1 FAIL=0)
[run]    selftest-vacuous (rc=0 PASS=0 FAIL=0)
Total: 2 PASS=2 FAIL=0 (run=2 reused=0)
D1 runner exit=0
$ find "$FX/cache" -type f ...   # 缓存内容
...: 0 1 0
...: 0 0 0        ← 零断言运行被写成合法缓存，后续 --fresh 关闭即被 reused 为 PASS
```
真实缓存佐证（非夹具）：`total=32298 zero_assertion=1589 with_FAIL=1 nonzero_rc=0`。

### D2 — fail-open PASS / warn WARNING 被判「无降级」（对应 AUD-B-002）
夹具：`/tmp/auditB-discriminator-20261127/planA|planB`，只放一行 progress.md，运行真实只读门。
```
# planA 内容（逐字取自 check-state-consistency.sh:50）
- [state-consistency] PASS (fail-open: 无 task_plan.md, 无可判定面)
$ bash .../check-gate-degraded.sh $FX/planA
[gate-degraded] ✓ 门链无降级（观察门 1 个均含实质判定; 机器落盘 0 项）
exit=0

# planB 内容（逐字取自 check-complete.sh:790）
- [evidence-anchor] ⚠ EVIDENCE-ANCHOR WARNING (P-01, warn 档不阻断: ...)
$ bash .../check-gate-degraded.sh $FX/planB
[gate-degraded] ✓ 门链无降级（观察门 1 个均含实质判定; 机器落盘 0 项）
exit=0
```
对照负控制：小写 `warn` 行（无大写 WARN token）确实被报为 `✗ ... 降级/未跑`、exit=1 —— 证明误判由 `VERDICT_RE` 词族大小写/语义过宽导致，而非门完全失灵。
运行链接入核查：`grep -rnF 'check-gate-degraded.sh' scripts/*.sh lib/*.sh | grep -v selftest-gate-degraded` → 只剩脚本自身注释/usage；无 attest-plan.sh、check-complete.sh 或 hook 调用者。

### D3 — verify.sh 对部署位脚本篡改失明（对应 AUD-B-003）
夹具：`/tmp/auditB-verify-20261127`，隔离 HOME 造 `opencode` 探测根 + 薄壳 stub；canonical 为最小 fake（含真实 `lib/verify.sh` 与 `lib/detect-tools.sh`），部署位 `scripts/check-complete.sh` 被替换为 `echo MUTATED_DEPLOYED_SCRIPT`。
```
$ diff canonical/scripts/check-complete.sh stub/scripts/check-complete.sh
2c2
< exit 0
---
> echo MUTATED_DEPLOYED_SCRIPT
$ HOME="$FX/home" TASK_PLANNER_ROOT="$FX/canonical" bash "$FX/canonical/lib/verify.sh"
[verify] ✓ opencode stub thin-shell static content matches canonical (...)
[verify] ✓ opencode scripts: no hardcoded paths (env-fallback chains whitelisted)
[verify] ✓ check-complete.sh runs OK          ← 跑的是 canonical，不是被篡改的部署位
[verify] ✓ opencode deploy: zcode-sp-inject.sh in sync with canonical
[verify] summary: 16 pass / 0 fail
verify_exit=0
```
唯一 FAIL 只在夹具缺 `config.json` 时出现（补齐后消失），与脚本篡改无关。

## 3. 覆盖清单（含未发现问题的维度：已查 + 命令 + 输出）

| 维度 | 命令 | 输出摘要 | 结论 |
|---|---|---|---|
| 第 0 步索引 | `bash .../project-inventory.sh --root /mnt/data/dev/task-planner-skill` | `wrote 6782 entries -> .inventory.tsv`，exit 0 | 已执行；副作用披露见 §0 |
| SPEC 零改动 | `git diff --name-only -- AGENTS.md CLAUDE.md \| wc -l` | `0` | 通过 |
| 门 env 跳过/warn 降级 | `grep -nE 'SKIP\|WARN\|off\|exit 0' scripts/check-*.sh` | 命中 3file-gate/plan-audit-gate/tier-consistency/plan-dispatch 等多处 off/warn 档；D2a/D2b 证明可见化门误判 | 发现 AUD-B-002；其余档位属设计内 fail-open，未逐条判缺陷 |
| selftest SKIP/空集/自指 | `grep -nE 'SKIP\|PASS' scripts/run-selftests.sh`；`for f in selftest-*.sh; grep -q PASS=` | 42 个脚本含 SKIP；3 个脚本输出无 `PASS=` token（`selftest-absorption-discipline.sh`、`selftest-source-anchor-discipline.sh`、`selftest-user-instruction-priority.sh`）；D1 证明空集合通过 | 发现 AUD-B-001 |
| selftest 缓存完整性 | `sed -n '86,95p'`；真实缓存 histogram | `_cache_valid` 已修格式假绿；`0 999 999` 实例仍在；1,589 `0 0 0` | 发现 AUD-B-006；`0 0 0` 归入 AUD-B-001 |
| registry 注册一致性 | `awk -F'\t' ... \| sort -u` + `comm` 双向；`cat -n scripts/selftest-registry.sh` | `registry_count=114 actual_count=114`；双向差集均空；T01-T05（在位/表头/无缺失/无孤儿/无重复/字段完整）代码逻辑正确 | **未发现未注册/失效条目**（负结果）。注：首次按字面路径校验 dep_anchors 报 108 条缺失，复核为把跨技能路径与描述文本误当本技能路径（例：`batch-quality-gate.md` 实存于 `skills/task-discipline/references/`，`template-mapping.md` 实存于 `skills/plan-template-kit/references/`），**该 108 条已撤回，列为误报** |
| 全量基线是否含既有 FAIL 误当零新增 | `run-selftests.sh --status`；真实缓存 histogram | `fingerprint=bdc01f21...`；当前指纹缓存命中 0/114（全量将被实跑）；历史缓存 `with_FAIL=1`（`0 999 999`，会被复用判 FAIL，不会误当零新增） | **未发现「存量 FAIL 被当零新增」**；但见 AUD-B-001/006 |
| verify.sh 部署位身份 | `grep -nE 'cmp -s\|diff -rq' lib/verify.sh`；D3 | 仅 4 处内容对账：SKILL.md 全量副本、薄壳静态四类、zcode-sp-inject.sh；薄壳 scripts 无对账 | 发现 AUD-B-003、AUD-B-007 |
| Rule 115 声明源消费 | `grep -n 'source-gate' check-spec-baseline.sh`；`ls .source-registry.tsv` | 门在 `:623` 无条件 SKIP；仓库无注册表 | 发现 AUD-B-004 |
| Rule 116 惰性指针/部署位形态 | `bash check-lazy-refs.sh --root ... \| tail -1`；`grep deploy selftest-lazy-refs.sh` | `175 pass / 0 fail, rc=0`；LR-11 mutation 夹具在 /tmp 且删 `触发：` 后期望 rc=1（判别性存在）；部署形态关键词零命中 | 发现 AUD-B-005；**mutation 判别为正例，未发现自指恒真** |
| gate 与模板/references 漂移 | `ls templates/variant/`（31 个）与 `ls references/`（9 个）；`bash -n` 全审计脚本 | `syntax_fail_count=0`；`check-template-type.sh:4` 白名单由 `templates/json/*` + `templates/variant/*-type.md` 动态派生；canonical lazy-ref 门 175/0 | 未发现语法错或模板白名单漂移 |
| examples 实物 | `grep -nE '^### C[1-8]' examples/json-template-upgrade/review.md` | C1-C8 命令+判据+真实输出齐备；C6 为负控制（手改 MD → state-consistency FAIL） | 未发现自指恒真；C4/C5 会写计划目录，**本轮只读未重跑**（披露） |
| 常见危险模式 | `grep -rn 'except: pass'`（Python 脚本未纳入本次对象） | 未覆盖，不在 S3 对象范围 | 负结果声明：本轮未审 `planctl.py` 主体（属其他 S-unit），不做结论 |

## 4. 复验命令汇总（主进程可直接重跑）

```bash
# D1 零断言 PASS
FX=/tmp/auditB-discriminator-20261127
HOME="$FX/home" TASK_PLANNER_SELFTEST_CACHE_DIR="$FX/cache" bash "$FX/scripts/run-selftests.sh" --fresh
# D2 fail-open/WARN 误判
bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-gate-degraded.sh "$FX/planA"; echo $?
bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-gate-degraded.sh "$FX/planB"; echo $?
# D3 部署位脚本篡改失明
FX2=/tmp/auditB-verify-20261127
HOME="$FX2/home" TASK_PLANNER_ROOT="$FX2/canonical" bash "$FX2/canonical/lib/verify.sh"; echo $?
# 不变式
git -C /mnt/data/dev/task-planner-skill diff --name-only -- AGENTS.md CLAUDE.md | wc -l   # 期望 0
git -C /mnt/data/dev/task-planner-skill status --short --untracked-files=no -- skills/      # 期望空
```

## 5. 结论边界

- 以上 P0/P1 均有判别性负例（D1/D2/D3），不依赖单个 PASS 输出。
- P2 项为机制覆盖/口径风险，未给负例者已标置信度 MEDIUM 并注明依据为代码+文件存在性。
- 本轮**未执行**真实 `run-selftests.sh` 全量/任何会写生产或部署位的脚本；**未修改** skills/；唯一仓库内写操作为本检查点文件。
