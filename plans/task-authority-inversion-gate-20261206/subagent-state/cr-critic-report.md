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

> 报告正文 sha256（不含本尾行；复算：`head -n -1 本文件 | sha256sum`）= 9a6151102d0854ea8e83a53f056cc5574e304f564805592da0977a5a86b36a1f
