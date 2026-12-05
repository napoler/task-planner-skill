# CR Critic Report — task-authority-inversion-gate-20261206

> 审查体：critic（Rule 42.7 门槛载体）· 只读审查 · 2026-12-06
> 审查对象：git diff HEAD + 新增文件（part03 80.14 / check-authority-inversion.sh / selftest-authority-inversion.sh / cc-main-gates.sh 接线 / selftest-registry.tsv / examples/authority-inversion-gate/review.md / authority 登记与派生视图 / 设计稿 / 计划目录）
> 维度：①条款忠实性 ②门判定式忠实性 ③漏报面诚实性 ④通用性 ⑤接线安全 ⑥selftest 覆盖

---

## 0. 逐维度结论

| 维度 | 结论 | 依据摘要 |
|---|---|---|
| ① 条款忠实性 | **PASS** | part03.md:36 与 plan-state OE-1 **830 字符、byte-identical**（sha256 前 16 位均为 `0fe72619daee35b2`） |
| ② 门判定式忠实性 | **PASS（字面忠实，但有未登记偏离）** | spec §4 七步（uslog 缺失 SKIP / Face A 锚词 / Face B 短语 / 同行锚词 / 机制语境排除 / 审计对账 / 四档退出码）逐条落实；偏离见 W-4。**但「对账」这一步在本仓实际数据形态下不可达（见 C-1）** |
| ③ 漏报面诚实性 | **FAIL** | 仅登记「措辞变体」漏报；未登记「扫描面不含 task_plan.md」「排除词吞噬真阳性」「合法出口不可达」三面；条款/评审文档存在夸大与证据错配（I-3、I-4） |
| ④ 通用性 | **PASS** | gate 代码与条款正文 `novelization|小说|剧集|说到` **零命中**；域细节只在 selftest fixture（spec §7 明示允许） |
| ⑤ 接线安全 | **PASS（另见 I-2/W-3）** | diff 为 **+35 行 / 0 删除**；位置确在 SESSION-LOG GATE(:1504) 之后、CR-GATE(:1633) 之前；默认 warn 路径只打 stderr、不 exit，不改变既有终验行为 |
| ⑥ selftest 覆盖 | **PASS（另见 I-1）** | 13 断言全 PASS（AI-CLAUSE×6 + AI-BEHAV×7），负控制实跑 **rc=3**，四行报告齐全；但正控制 fixture 非权威写通道形态 |

**verdict：REJECTED**（阻断项 C-1；I-1/I-4 为证据真实性阻断外挂项）。

---

## 1. CRITICAL

### 🔴 [C-1] 审计对账是「不可达白名单」：合法出口 supersede/revoke 在任何形态下都无法放行
- 原文（门 141-142）：`if awk -v needle="#$n" '/supersede|revoke/ && index($0, needle) > 0 { found = 1; exit } ...'`
- 原文（门 56）：`[ -n "$authority_file" ] || authority_file="$REPO_ROOT/authority/.authority-log.jsonl"`
- 原文（authorityctl.py:680）：`auth.append_log({"ts": now_iso(), "action": "supersede", "old": args.old, "new": args.new, "confirm_user": True})`
- 原因：官方唯一写通道写出的审计行**不含 `#N`**（supersede 只有 old/new；revoke 只有 id/source；add 只有 source+line）。实测 `grep -c "#1" authority/.authority-log.jsonl` = **0**。用 canonical 形态 supersede 行回放 → 仍 `rc=3`（定性证据：`FAIL … 对账: … 无对应 supersede/revoke 审计`）。**第二条独立失效**：`REPO_ROOT="$(cd "$SELF_DIR/../../.." && pwd)"` 在部署位（全量副本，非符号链）解析为 `~/.zcode`，部署实测报 `对账: /home/terry/.zcode/authority/.authority-log.jsonl`（该路径不存在），而接线只传 `--plan-dir/--tier`，从不传 `--authority`。
- 后果：条款把「走 80.10/80.13 supersede/revoke --confirm-user」写为**唯一合法出口**，但该出口在源码态与部署态均无法清门；enforce 档一旦命中的唯一现实解是 `warn/off` 关掉保护，或手改审计文件（audit-forgery）。这直接击穿 80.14「封堵」语义与 §2.6 通用面三问②「与既有消费链互认」。
- 置信度：HIGH（源码规约 + 真实日志 + 部署位二进制实跑三重证据）

---

## 2. IMPORTANT

### 🟡 [I-1] selftest 正控制用「权威通道不产出」的 fixture，属于假绿
- 原文（selftest:60）：`printf '{"action":"supersede","id":"AUTH-20261206-001","source":"plans/x/user-session-log.md#1","confirm_user":true}\n'`
- 原因：该行同时具备 `action` + `id` + `source ...#1` 三个字段，是**手造混合物**；authorityctl 的 supersede 行无 `id/source`，revoke 行无 `#1`。AI-BEHAV-03 因此只证明了「伪造形态可放行」，不能证明「合法通道可放行」——恰好掩盖 C-1。
- 置信度：HIGH

### 🟡 [I-2] 门脚本缺失 fail-open 未留 FAILOPEN 留痕，回归同文件 2026-12-03 的 C-2 教训
- 原文（cc-main-gates.sh:1614-1615）：`elif [ ! -f "$ai_gate" ]; then printf '[auth-inversion] SKIPPED (check-authority-inversion.sh 缺失, fail-open 不阻断)\n' >&2`
- 原因：同文件既有惯例是 fail-open 必写 waiver（:52-53、:59-62、:381-382 `_CC_WAIVER_LIB … record --kind FAILOPEN`）；本块缺失脚本=静默跳过、零审计，与「静默放行须可审计」直接冲突（部署漏拷脚本时门整体消失且无人知晓）。
- 置信度：HIGH

### 🟡 [I-3] 覆盖边界未如实登记且对外宣称夸大（「机械封堵」+「无第二套口径 ✅」）
- 原文（part03.md:36）：`机器门 check-authority-inversion.sh 负责机械封堵`
- 原文（review.md:20）：`复用 80.10/80.13 supersede/revoke 通道与 .authority-log.jsonl 审计，无第二套口径 ✅`
- 原因：门只扫 findings/progress/verification/knowledge-brief（门:93），**不扫 task_plan.md**——而计划正文恰是宣告最自然的落点（本计划 task_plan.md:153 就有一行「它取代了旧简报的…现已满足」完整形态，门视而不见）；排除词 `条款|判例|封堵` 可吞噬真阳性（探针：`| F1 | 依据条款要求，现行 guide 取代了用户「必须保持」的硬性格式 |` 被 :112 排除，未报告）。FMEA-1 只登记「正当引文误报」、FMEA-2 只登记「措辞变体漏报」，**未登记上述三面，也未登记 C-1 的恒误报死锁**；review.md 的「无第二套口径 ✅」与 C-1 直接矛盾。
- 置信度：HIGH

### 🟡 [I-4] C7 的「实测输出」不在其所引证据文件中，且该计划全链根本到不了本门
- 原文（review.md:34）：``[auth-inversion] OK PASS (tier=warn)` 在案（evidence/VC-4-wiring.out）`
- 原文（VC-4-wiring.out 全文）：`[plan] AVAILABILITY-CLAIM GATE FAILED (Rule 97.8: 可用性断言缺探测证据，拒交付)`（共 4 行，无 auth-inversion 行）
- 原因：check-complete.sh:23 先 source cc-hook-gates.sh（AVAILABILITY 门为该文件顶层代码，cc-hook-gates.sh:451-464），:28 才 source cc-main-gates.sh；该证据时间点全链早退，本门未执行。同一措辞在 plan-state.json:1329、verification.md:63、0-drift-checker.md:45 三处重复（R1 三证据原则：执行证据缺失）。注：3-general-coder.md:15 显示接线行为是用「awk 抽出插入段 + 注入变量 source」的隔离实测得到的——行为可能没问题，但**证据锚是错的**。
- 置信度：HIGH

---

## 3. WARNING

### 🟢 [W-1] 排除词表过宽导致真阳性静默丢失（探针可复现）
- 原文（门:112）：`if (s ~ /80\.14|权威倒置|判例|封堵|check-authority-inversion|selftest-authority-inversion|条款/) next`
- 原因：真实计划文书大量出现「依据条款/按条款」，会把真的取代宣告一起排除；spec 未把此面登记为漏报，selftest 也无负向用例覆盖。
- 置信度：HIGH（探针实跑：该行未出现在报告中）

### 🟢 [W-2] 多铆钉时任一铆钉的 supersede 释放全部候选（over-release）
- 原文（门:141-147）：`for n in $rivet_list; do if awk ... index($0, needle) > 0 { found = 1; exit } ... break; done`
- 原因：候选不携带「对冲的是哪个铆钉」，对 #1 的宣告可被「#2 已 supersede」放行；本计划实测铆钉集为 `1 2`（真实计划可多铆钉），该口子是可触发状态。
- 置信度：HIGH

### 🟢 [W-3] 关键不变量缺静态锚：接线默认 warn、条款逐字
- 原文（selftest:30-31）：`chk_file_has "AI-CLAUSE-01 条款 80.14 在位" … '80.14 **权威倒置封堵'` / `'意图转译不豁免'`
- 原因：条款只锚两个子串，语义被改而保留子串仍绿（OE-1 逐字无 hash 锚）；R4/S5 要求的「接线默认 warn」无任何断言（AI-BEHAV-02 只锚门脚本自身默认 enforce），未来把 :1610 默认改成 enforce 会静默改变所有计划的终验行为且无门报警。
- 置信度：HIGH

### 🟢 [W-4] 门实现与「唯一权威 spec §4」存在未登记偏离
- 原文（spec §4-3）：`被.{0,4}取代` ／ 原文（门:110）：`被[^。]{0,4}取代`
- 原因：实现收窄了跨句匹配（本身合理），但 spec 自称「唯一权威」且未见修订注记；另 gate CLI 默认 `enforce`（门:46）与接线默认 `warn` 不同源，spec §4 未定义默认档——三处口径需统一登记。头注「S3 派发修正…与派发指令不符」在 plan-state S3/设计稿中查无该派发指令锚（R1 边缘）。
- 置信度：HIGH（偏离）/ MEDIUM（派发指令无锚的判断基于 S3 全文与设计稿通读）

---

## 4. QUESTION

### 💬 [Q-1] enforce 档下「知情用户维持铆钉」是否也需要一条可机器验证的放行路径？
- 原文（门:166）：`唯一合法出口: 用户显式裁决（维持铆钉，派生载体让位 | 走 80.10/80.13 supersede/revoke --confirm-user 撤销铆钉）`
- 原因：条款把「维持铆钉」列为合法裁决，但门只认 supersede/revoke 审计；用户裁决「维持铆钉 + 删除该宣告行」后应由**内容修复**自然放行（可行），但若宣告留在历史交付面（append-only 的 progress 等），门将永久红。请确认是否需要「裁决后宣告行必须删除/标注撤销」的可机检契约。
- 置信度：MEDIUM

---

## 5. NIT

### 💬 [N-1] OK 行把 CLI 档位标成 env
- 原文（门:129）：`OK (无取代宣告候选; 铆钉条目=%s, env tier=%s)`（实跑输出 `env tier=enforce`，占位符替换正常）
- 原因：tier 可能来自 `--tier` 而非 env，标签措辞不准，会误导排障者去查环境变量。
- 置信度：HIGH

### 💬 [N-2] 铆钉列表尾随空格进入报告文本
- 原文（门:85）：`rivet_list="$(printf '%s\n' "$rivets" | awk 'NF {printf "%s ", $0}')"`
- 原因：报告行呈现 `条目 1 2 （锚词…` 双空格视觉噪声（实测输出已验证）。
- 置信度：HIGH

### 💬 [N-3] 新增脚本缺可执行位，与同族门不一致；S7 计数口径漂移
- 原文：`-rw-rw-r-- … check-authority-inversion.sh` vs `-rwxrwxr-x … check-state-consistency.sh`
- 原因：全部调用走 `bash <file>` 故无功能影响；S7 verify 写「8 条实测输出齐」而 review.md 实有 C1、C1b、C2-C8 共 9 行、evidence 仅 7 个 .out（另 `.diff-manifest.json` 只列 `.plan-attestation`，与 16+ 文件的实际 diff 不符）。
- 置信度：HIGH

---

## 6. 负结果与排除面（预期问题但未发现）

- part03 改动：`git diff` 仅 **+2 行 / 0 删除**（空行 + 80.14），既有条款零改动；80.14 位于 Rule 80 块内 80.13 之后。
- cc-main-gates 改动：**+35 / 0 删除**，插入段自成 if/else 块，未侵入 SESSION-LOG GATE 与 CR-GATE。
- 业务域写死：`grep -n "novelization|小说|剧集|说到"` 在 gate 代码、条款正文、接线块 **零命中**；仅 selftest fixture（:53、:57）与设计稿 §1 出现，属 spec §7 允许的判例数据面，不判 FAIL。
- `set -e` 风险：check-complete.sh 与 cc-main-gates.sh **均无 `set -e`**，故 :1617-1618 `ai_out="$(...)"` 后 `ai_rc=$?` 可稳定取值，不存在「被 set -e 提前 abort 致 rc 丢失」问题（已排除）。
- 零新 config 键：config.json 未新增键（AI-CLAUSE-06 实跑 PASS，且非空转——文件存在）。
- registry：新增行 4 列，与表头/其余行一致；run-selftests.sh:132-133 只解析 `PASS=/FAIL=` 大写 token，selftest:123 末行双形态汇总可被正确解析（实跑 `PASS=13 FAIL=0`）。
- authority 登记一致性：auth-forbidden.jsonl 条目引文与 uslog #1 中「这种行为是不可控的必须围堵…」逐字一致；`authorityctl check` → `CHECK PASS: 5 entries`；INDEX.md active 0→1、render-manifest sha 同步更新。
- 不判项：wiring 对 rc=2 的 fail-open 不判 R6 违规（已 `>&2` 留痕且在注释中声明）；selftest 使用 `set -u` 而非 `-e` 不判（fixture 断言即时判定，无静默风险）。

---

## 7. 验证协议摘要

- 总发现 **13**（C1 / I4 / W4 / Q1 / N3），逐条以 Grep/实跑复现原文与行为，**已验证 13 / 通过率 100%**。
- 关键复现命令（均在 RT 下实跑，只读）：
  - `python3` 比对 OE-1 与 part03:36 → `byte-identical: True`，sha 前 16 位 `0fe72619daee35b2`
  - `bash skills/task-planner/scripts/selftest-authority-inversion.sh` → `13 pass / 0 fail`，EXIT=0
  - canonical 形态 supersede 审计回放 → `rc=3`；`bash ~/.zcode/skills/task-planner/scripts/check-authority-inversion.sh …` → `对账: /home/terry/.zcode/authority/.authority-log.jsonl`
  - `grep -c "#1" authority/.authority-log.jsonl` → `0`
  - `git diff HEAD --stat` → part03 `2 +`、cc-main-gates `35 +`（零删除）
  - `python3 skills/authority-ledger/scripts/authorityctl.py check` → CHECK PASS 5 entries

> 报告正文 sha256（Round 1 段写就时，不含本尾行；复算：`head -n -1 本文件 | sha256sum`）= 9a6151102d0854ea8e83a53f056cc5574e304f564805592da0977a5a86b36a1f
> ↑ 此行以下为 Round 2 追加，整份文件的最新哈希见文末尾行。

---

# Round 2 复审（CR 修复复核）— 2026-12-06

> 复审声明面：`git diff HEAD~1（commit 19b17d4f，11 文件）` + 重跑 selftest + 真实计划 warn 门
> 复审方式：commit/工作树事实核对 + 逐项探测复跑（只读）；唯一写入=本报告追加

## R2-0 复审面事实核对（先说结论：**所谓「已提交」不成立**）

| 声明 | 实测 | 结论 |
|---|---|---|
| 「已修复并提交（worktree HEAD 19b17d4f）」 | `git show --stat 19b17d4f` = **11 文件，全部在 `plans/task-authority-inversion-gate-20261206/` 下**（仅计划簿记 + 本报告），**零机制代码** | 声明不实（机制修复未入库） |
| 「git diff HEAD~1（11 文件）」 | `git diff HEAD~1 --stat` = 19 文件，其中 `M authority/* M part03 M cc-main-gates M registry` 是**未暂存工作树改动**，`?? check-authority-inversion.sh / selftest / spec / examples` 是**未跟踪**；`git ls-files` 对两个脚本返回空 | 该 diff 是「HEAD~1 vs 工作树」，不是该 commit 的内容 |
| 历史关系 | `check-authority-inversion.sh` 只存在于 `b08789e7`（"task-checkpoint … s2-s6", 02:25），`git merge-base --is-ancestor b08789e7 HEAD` = **NO**，`git branch -a --contains` = 空 | 代码在悬空 commit 里，当前分支无副本 |

→ 按 §11.3 合并合约（worktree `git status` 干净）当前**不可合并**；按 R1（三证据），「已提交」无产出证据。

## R2-1 逐项闭环核对

| Round 1 项 | 状态 | 证据 |
|---|---|---|
| **C-1** 合法出口可达 | **实质已修（放行可达）/ 但引入残余过度放行（见 R2-C3）** | 沙箱真实 authorityctl add×2+supersede → selftest AI-BEHAV-03 PASS；探针 CASE-A（仅 add，无 supersede/revoke）→ `rc=3`；CASE-B（追加他任务 revoke）→ `rc=0 对账放行` |
| **C-1** 部署态路径 | **已修** | 门:58 `authority_file="${authority_file:-$plan_dir/../../authority/.authority-log.jsonl}"`；从 `cwd=/tmp` 以绝对 `--plan-dir` 调用，默认对账路径正确解析（CASE-A 报 `…/plans/t1/../../authority/…`） |
| **I-1** 正控制假绿 | **已修** | selftest:71-81 沙箱 `python3 authorityctl add ×2 → supersede --old --new`，真 `action=supersede` 行 + 真分片 source；实跑 13 pass / 0 fail |
| **I-2** fail-open 留痕 | **未闭环** | 只剩 stderr 字符串（cc-main-gates.sh:1614-1616 `printf '[FAILOPEN] …' >&2`），**未调用 `_CC_WAIVER_LIB record`**；同文件 :52 / :62 / :382 的 C-2 惯例是机器写 waiver-log；`gate-waivers.jsonl` 现 4 条**无 auth-inversion 记录**。注释「回归 2026-12-03 C-2 惯例」与实态不符 |
| **I-3** 排除面收窄 | **已修** | 门:118 收窄为 `80\.14\|check-authority-inversion\|selftest-authority-inversion\|判例回放`；原被吞探针 `\| F1 \| 依据条款要求，现行 guide 取代了用户「必须保持」的硬性格式 \|` 现**正确 rc=3 报出** |
| **I-3** FMEA / review 诚实性 | **部分** | FMEA-2 fallback 已补扫描面边界+残余登记；review.md:20 已加限定。**但 v2 过度放行未登记**（见 R2-C3），证据仍陈旧（见 R2-C3） |
| **I-4** C7 证据锚 | **未处理**（不在四项内） | review.md:34 改为「实测在链上出现（cc15 轮）」，**仍无工件**；`evidence/VC-4-wiring.out` 仍是 02:21 的 4 行 availability 失败输出，未更新 |
| **Q-1 / N-1 / N-2 / +x** | **已修** | 门:136-137 `tier=%s`、`rivet_list="${rivet_list% }"`；两脚本 `-rwxrwxr-x`；实跑 `铆钉条目=1 2, tier=enforce` |

## R2-2 阻断项

### 🔴 [R2-C1] 机制修复未入库，「已提交（HEAD 19b17d4f）」声明不实
- 原文（声明）：`你的放行条件四项已修复并提交（worktree HEAD 19b17d4f，commit message tag 006-cr-fixes）`
- 原文（实测）：`git show --stat 19b17d4f` 仅列 `plans/task-authority-inversion-gate-20261206/{.compact-recovery.md, .spec-final.json, findings.md, gate-waivers.jsonl, plan-drift.jsonl, plan-state.json, progress.md, subagent-state/0-drift-checker.md, subagent-state/cr-critic-report.md, task_plan.md, verification.md}`；`git status --short` 仍有 `M skills/task-planner/scripts/lib/cc-main-gates.sh`、`?? skills/task-planner/scripts/check-authority-inversion.sh`
- 原因：CR 放行若绑定未入库内容，合并/重部署时四项修复会整体丢失，且违反 §11.3「worktree status 干净」合并前提。修复=把实际改动的机制文件 `git add` 后提交（含新脚本/spec/examples）。
- 置信度：HIGH

### 🔴 [R2-C2] 判定式「唯一权威 spec」仍是 v1，门已是 v2 → 维度② 忠实性断裂
- 原文（门:8）：`判定式唯一权威: docs/superpowers/specs/2026-12-06-authority-inversion-gate-design.md §4（v1）`
- 原文（spec:34）：`存在 supersede|revoke 字样且含铆钉条目号 #N 的审计行 → 放行`（spec mtime 02:01，本轮未改；§5 仍写 `supersede+#1`）
- 原因：门:152-153 已改 provenance 语义，与 spec §4-5 字面冲突；文档自称唯一权威而未同步，后续维护者按 spec 复核会把现行门判为「不合规」，或按 spec 回退。修复=spec 出 v2 段（含 over-release 取舍），门头改 §4（v2）。
- 置信度：HIGH

### 🔴 [R2-C3] 对账 v2 是「全局存在性」而非「本铆钉撤销链」：任何任务的 revoke 即放行本计划；且证据陈旧未更新
- 原文（门:152-153）：`grep -qE '"action"…"(supersede|revoke)"|"supersede"|"revoke"' "$authority_file" && grep -qF "$task_slug/user-session-log.md" "$auth_dir"/auth-*.jsonl`
- 原因（实证）：CASE-B — 计划 t1 的 authority 只有 `add`（source=plans/t1/user-session-log.md），另加一条**与 t1 无关**的 `{"action":"revoke","id":"AUTH-20261201-999","source":"plans/other-task/…"}` → 门输出 `OK 对账放行` **rc=0**。即：分片 provenance（本计划 add 即满足）∧ 任意一条全局 supersede/revoke = 放行，永不校验被 supersede 的 `old`/被 revoke 的 `id` 是否就是本计划 uslog 来源条目。audit log 全局只增，第一条 revoke 出现后，所有已登 authority 的计划永久放行，enforce 面近似空转。另 `grep -qF "$task_slug/user-session-log.md"` 无路径边界（slug=`t1` 可命中 `plans/task-t1/user-session-log.md`）。可修：supersede.old / revoke.id → 分片条目 source 必须 == 本计划 uslog；或至少登记 FMEA-4 由用户接受。
- 原因（证据陈旧）：`evidence/VC-4.out` 仍是 v1 文案 `[auth-inversion] OK 对账放行（铆钉 #1 的 supersede/revoke 审计在案…）`（02:20），review.md:31 C4 仍写「supersede+#1 审计」——**v2 代码没有对应实测证据**；C7 仍无工件（见 I-4 未闭环）。
- 置信度：HIGH（行为实证）/ MEDIUM（`task_slug` 子串交叉匹配为代码推理，未单独构造跨 slug 用例）

## R2-3 其余（非阻断）

### 🟡 [R2-I1] I-2 修法未对齐 C-2 惯例（stderr 字符串 ≠ 可审计 waiver 记录）
- 原文（cc-main-gates.sh:1615-1616）：`# [2026-12-06 CR I-2 修正] fail-open 补 FAILOPEN 留痕（回归同文件 2026-12-03 C-2 惯例）` / `printf '[FAILOPEN] auth-inversion: …' >&2`
- 原因：同文件 C-2 惯例为 `bash "$_CC_WAIVER_LIB" record --plan-dir … --kind FAILOPEN --via …`；仅 stderr 行既不入 `gate-waivers.jsonl`，也不进任何统计，注释所述「回归 C-2 惯例」不成立。
- 置信度：HIGH

### 🟢 [R2-W1] selftest 未覆盖 C-1 的「默认对账路径」半
- 原文（selftest:87）：`[ -f "$d/authority-log.jsonl" ] && set -- "$@" --authority "$d/authority-log.jsonl"`
- 原因：正控制总传 `--authority`，`$plan_dir/../../authority/` 默认推导若被改回 `REPO_ROOT` 或写错，13 断言仍全绿（本轮该路径仅由人工探针验证）。
- 置信度：HIGH

### 💬 [R2-N1] 残留小项
- 门:17 `REPO_ROOT=` 已成死变量（仅注释提及），可删；门:8/9/96 注释仍描述 v1（「条款/判例/门名等」排除面），与 :118 实态不符。
- FAIL 报告路径未规范化（输出 `…/plans/t1/../../authority/…`），仅观感。
- 置信度：HIGH

## R2-4 负结果（预期问题但未发现）

- 条款未被本轮触碰：part03 仍 **byte-identical** 于 OE-1（sha `0fe72619daee35b2`），无回归。
- 业务域写死：gate 与条款正文 `novelization|小说|剧集|说到` **零命中**（④ 维持 PASS）。
- 接线仍为纯插入：`git diff HEAD~1 --numstat` = part03 `2/0`、cc-main-gates `37/0`、registry `1/0`；默认 warn 路径仍只打 stderr。
- 门未写盘：门路径无文件写入（只读），探测过程不影响仓内状态。
- 真实计划 warn/enforce 门：`--plan-dir plans/task-authority-inversion-gate-20261206` → `OK (无取代宣告候选; 铆钉条目=1 2, tier=enforce)`（本条计划自身无回归）。
- 排除项不判：deployed 副本仍是 v1（02:15，未重部署）属 S9/S10 流程内动作，不判修复失败；真实 authority log 目前 5×add+1×init、零 supersede/revoke，故 over-release 现为**潜在**而非现行故障。

## R2-5 最终结论

| 维度 | Round 2 结论 |
|---|---|
| ① 条款忠实性 | PASS（byte-identical 复验） |
| ② 门判定式忠实性 | **FAIL**（spec v1 ↔ 门 v2，自称唯一权威未同步：R2-C2） |
| ③ 漏报面诚实性 | **FAIL**（over-release 未登记 + C4/C7 证据陈旧：R2-C3） |
| ④ 通用性 | PASS（零业务域写死） |
| ⑤ 接线安全 | PASS（行为）/ I-2 修法未对齐（R2-I1，非阻断） |
| ⑥ selftest 覆盖 | PASS（13/13，正控制已换真通道）/ 默认路径半未覆盖（R2-W1，非阻断） |

**verdict：REJECTED**

理由：Round 1 四个目标项中，C-1（可达性+部署态路径）、I-1、I-3（排除面）实质完成并已实跑验证，方向正确；但 (a) 修复内容**未入库**（R2-C1），(b) 判定式权威 spec **未随 v2 同步**（R2-C2），(c) v2 对账退化为**全局存在性放行**且未登记、证据未刷新（R2-C3）——三项均落在「交付可信度」与「封堵语义」正面，不满足「六维全 PASS 或 FAIL 有明确非阻断理由」。

最小闭环（3 项小改）：① `git add` 全部机制文件并提交（连同本报告改动）；② spec 增 §4 v2（provenance 语义 + over-release 取舍），门头改 `§4（v2）`；③ 对账加「old/id → 分片 source == 本计划 uslog」链式校验（或登记 FMEA-4 经用户接受），并重跑刷新 `evidence/VC-4.out` / review.md C4-C7 实测输出；顺手把 I-2 改为 `_CC_WAIVER_LIB record`。

> 报告正文 sha256（Round 1 + Round 2，不含本尾行；复算：`head -n -1 本文件 | sha256sum`）= 706730ed4da7ea76d4ce7b96a1401adc1fc965e6dc01d6915a65621295fedd17
> ↑ 此行以下为 Round 3 追加，整份文件的最新哈希见文末尾行。

---

# Round 3 复审（CR 终验）— 2026-12-06

> 复审面：`git show HEAD --stat`（eccedffc）+ `git status` 干净性 + selftest 13 断言 + spec §4 v3 ↔ 门实现一致性 + 独立探针 P1-P5
> 方式：只读；唯一写入=本报告追加

## R3-0 复审面事实核对

- `git log -1` = `eccedffc feat(task-authority-inversion-gate-20261206): Rule 80.14 …门 v3 id→source 链式对账…`
- `git status --short` = **空（干净）**，符合 §11.3 合并合约前提。
- `git show HEAD --stat` = 18 文件，机制面全量入库：`critical-rules-part03.md`、`check-authority-inversion.sh`(188)、`selftest-authority-inversion.sh`(146)、`lib/cc-main-gates.sh`(+38)、`selftest-registry.tsv`、`spec`、`examples/review.md`、`authority/*`、`evidence/V{3,4,4-wiring}.out`。
- `git show HEAD --numstat` 机制面均为 `N 0`（part03 2/0、门 188/0、selftest 146/0、cc-main 38/0、registry 1/0）→ **纯插入零删除**。
- 脚本 +x 位在位（`-rwxrwxr-x`）。

## R3-1 逐项闭环核对（含独立复跑）

| 项 | 状态 | 独立证据 |
|---|---|---|
| **R2-C1** 修复未入库 | **已闭环** | `git status` 干净；`git show HEAD --stat` 含全部机制文件；`git ls-files` 两脚本均在库 |
| **R2-C2** spec↔门断裂 | **已闭环（主判定式）** | spec:35 步骤 5 = v3 id→source 链式；门:8 引用 `§4（v3，CR R2 后 id→source 链式对账）`；残留 doc 漂移见 R3-W1 |
| **R2-C3** 全局存在性放行 | **已闭环** | 独立探针（default 对账路径，cwd=/tmp）：P1 仅 add → **rc=3**；P2 他任务 revoke → **rc=3**；P3 revoke 本计划条目 → rc=0；P4 supersede 本计划 old → rc=0；P5 边界 slug `t1` vs 分片 `plans/task-t1/…` → **rc=3**（路径全字边界成立） |
| **I-2** fail-open 留痕 | **已闭环** | cc-main-gates.sh:1617 `bash "$_CC_WAIVER_LIB" record --plan-dir … --kind FAILOPEN --via "AUTHORITY-INVERSION GATE 门脚本缺失"`，对齐 :52/:62/:382 惯例 |
| **R2-W1** 默认对账路径未覆盖 | **已闭环** | selftest:104-107 正控制 `run_gate pos --tier enforce` 不传 `--authority`；selftest:48/66 fixture 改为 `$ROOT_TMP/plans/<case>` + `$ROOT_TMP/authority` 两层布局 |
| **I-4** C7 证据 | **已闭环** | `evidence/VC-4-wiring.out` 为全链快照，含 `[auth-inversion] OK (…铆钉条目=1 2, tier=warn)` 与 `[auth-inversion] OK PASS (tier=warn)`；review.md:34 引用一致 |
| 条款/通用性 | **无回归** | part03 仍 byte-identical 于 OE-1（sha `0fe72619daee35b2`）；gate/条款零 `novelization|小说|剧集|说到` |
| selftest | **13 pass / 0 fail** | 实跑 EXIT=0（含真 authorityctl 正控制） |

## R3-2 非阻断发现

### 🟡 [R3-I1] C4 所引证据与声称不符（VC-4.out 实为 SKIP，非「真链放行」）
- 原文（review.md:31）：`| C4 | 正控制：沙箱真 authorityctl（add×2→supersede）+门走默认对账路径 | PASS | [auth-inversion] OK 对账放行（…） rc=0（evidence/VC-4.out，v3 判定式）|`
- 原文（evidence/VC-4.out 全文）：`# v3 正控制：真 authorityctl supersede 链+默认对账路径` / `[auth-inversion] SKIP (交付面四文件均缺失, 无宣告扫描面)` / `rc=0`
- 原因：该证据是 SKIP（无扫描面），不含「对账放行」行；C4 声称的 rc=0 放行未由该文件证明。机制正确性已由 selftest AI-BEHAV-03（同语义、真通道、默认路径）与本次 P1-P4 探针独立证实，故**不阻断合入**；但 evidence 文件须替换为重采的真链输出（与 VC-3 同 fixture 的 PASS 版本），否则计划归档时该行证据不实（R1）。
- 置信度：HIGH

### 🟢 [R3-W1] spec §4 仅步骤 5 升 v3，标题与步骤 3/4 仍是 v1 文本
- 原文（spec:26）：`## 4. 机器门判定式（S3 唯一权威 spec，v1）`
- 原文（spec:32-33）：步骤 4 排除面仍写 `80\.14|权威倒置|判例|封堵|…|条款`，与门:118 实态 `80\.14|check-authority-inversion|selftest-authority-inversion|判例回放` 不一致；步骤 3 仍 `被.{0,4}取代` vs 门:114 `被[^。]{0,4}取代`。
- 原因：文档自称唯一权威却留着两版口径，后续按 spec 复核会把现行门判为不合规。非阻断（代码方向更严），建议一次文档同步：标题改（v3）、步骤 3/4 对齐实态。
- 置信度：HIGH

### 🟢 [R3-W2] v3 修复本身没有回归断言：v2 逻辑同样能过现 13 断言
- 原文（selftest:91-98）：负控制只用「空审计文件」`touch "$ROOT_TMP/neg-audit.jsonl"`；正控制用本计划 add+supersede。
- 原因：若对账退回 v2「全局存在性」（任意 revoke 放行），BEHAV-01（无 supersede）与 BEHAV-03（本计划 supersede）**仍然全绿**——即 R2-C3 的缺陷复发不会被断言拦住。建议补 AI-BEHAV-08：他任务 revoke + 本计划 add → 期望 rc=3（可直接用本次 P2 探针固化）。
- 置信度：HIGH

### 🟢 [R3-W3] 审计日志轮转后合法出口会再次失联
- 原文（authorityctl.py:205-214）：`if self.log.exists() and self.log.stat().st_size >= int(self.cfg["max_file_bytes"]): … os.replace(self.log, archive / f"authority-log-part{n}.jsonl")`
- 原因：门只读当前 `.authority-log.jsonl`（门:146-161），轮转后历史 supersede/revoke 行移入 `authority/archive/`，已将铆钉撤销过的计划会重新被拒（罕见的假锁）。建议门顺带扫 `authority/archive/authority-log-part*.jsonl` 或登记为 FMEA 残余。
- 置信度：MEDIUM（取决于轮转触发时机）

### 💬 [R3-N1] 小项
- selftest:68 `cp "$d/user-session-log.md" "$sb/plans/$1/user-session-log.md"` 因 `sb=$ROOT_TMP` 与 `d` 同一路径，每次运行 stderr 报 `cp: … are the same file`（cp 失败但 set -u 不中断），属可清理噪声（测试仍 PASS）。
- 门:17 `REPO_ROOT=` 仍为死变量；门:12「S3 派发修正…与派发指令不符」仍无派发锚。
- FAIL 报告路径保留 `../..` 未规范化（观感）。
- 部署位 `~/.zcode/skills/task-planner/scripts/check-authority-inversion.sh` 仍是 v1（`对账 v3` 计数 0），属 S10 重部署范围，不判本轮失败。

## R3-3 负结果（预期问题但未发现）

- 条款未被篡改：part03 byte-identical（sha `0fe72619daee35b2`），无回归。
- 机制零业务域写死：gate/条款 `novelization|小说|剧集|说到` 零命中。
- 接线纯插入：cc-main-gates `38/0`、part03 `2/0`、registry `1/0`；默认 warn 路径不 exit，既有终验行为不变。
- 门只读：全部探测未产生仓内写入；`--plan-dir plans/<本计划>` 跑门 = `OK (无取代宣告候选; 铆钉条目=1 2, tier=enforce)`，计划自身无回归。
- 未验证项（声明边界）：C8 `install.sh + verify.sh 41/0` 不在本轮复审面内，且部署位仍 v1，本轮不作 C8 通过背书。

## R3-4 最终结论

| 维度 | Round 3 结论 |
|---|---|
| ① 条款忠实性 | PASS（byte-identical 复验） |
| ② 门判定式忠实性 | PASS（v3 步骤 5 与门一致，P1-P5 行为符合；残留 doc 漂移 R3-W1 非阻断） |
| ③ 漏报面诚实性 | PASS（FMEA-2 登记扫描面边界；over-release 已消除而非仅登记；C4 证据错引 R3-I1 非阻断，属文档待修） |
| ④ 通用性 | PASS（零业务域写死） |
| ⑤ 接线安全 | PASS（纯插入 38/0、默认 warn、I-2 waiver 记录在位） |
| ⑥ selftest 覆盖 | PASS（13/13，正控制走默认路径）+ 建议补跨任务 revoke 回归断言（R3-W2） |

**verdict：APPROVED**

理由：Round 2 三项阻断（未入库 / spec 断裂 / 全局存在性放行）全部闭环且经独立探针复验——P2「他任务 revoke → rc=3」直接证伪 v2 缺陷，P5 证伪 slug 子串误配；I-2 与 R2-W1、I-4 亦闭环；`git status` 干净、纯插入零删除、条款逐字未变、机制零域写死。所有残留项为**文档/守卫增强类**（R3-I1 证据替换、R3-W1 spec 文档同步、R3-W2 补回归断言、R3-W3 轮转残余），不改变机制正确性，故不构成合入阻断。

合入后、计划归档前须完成（不回溯代码）：D1 用真链 PASS 输出替换 `evidence/VC-4.out` 并复核 review.md C4；D2 spec 标题与步骤 3/4 同步到 v3 实态；D3（建议）补 AI-BEHAV-08 跨任务 revoke 负控制；D4（建议）门扫 archive 分卷或登记 FMEA 残余。

> 报告正文 sha256（Round 1 + Round 2 + Round 3，不含本尾行；复算：`head -n -1 本文件 | sha256sum`）= ad0bbdc09dfeeea71e8dcf5c4ca45395dfb8d8be667cb0c68b43f190667b71c5
