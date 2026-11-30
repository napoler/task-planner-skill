# 可用性断言证据门 — 产出实物与审查清单（Rule 97.8 / 项目铁律 §2.5）

- 目标：证明「不做任何接口探测就断言不可用」这件事**在机器层不可交付**，并证明门可被判别（正例/负例/负控制/mutation）。
- 采集：2026-11-30，worktree `tmp/worktrees/task-avail-hardening-20261130`，基点 `master`。
- 判例来源：会话 `sess_9a35ee07`——本会话 IAB attach 失败（`browser guest not attached (webview not ready)`）
  被表述为「浏览器不可用」，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」。
- 2026-11-30 结构化重构：澄清式散文作用域推断被六轮审查证明不可闭合（`globally/全局/整体上/对所有通道/systemwide/all channels` 无限枚举）。改为**锚声明作用域**，判定只看结构，不读散文。

## 1. 实物清单

| 文件 | 作用 |
|---|---|
| `skills/task-planner/scripts/probe-channel.sh` | 探针执行器：按项目侧配方真实执行一次探测，落 `evidence_faces(face=availability)` |
| `skills/task-planner/scripts/check-availability-claims.sh` | 判定门：交付面断言 ↔ 探测记录 三角校验（A1–A7 + W1），作用域由锚声明 |
| `skills/task-planner/templates/probe-registry.tsv` | 配方注册表模板（channel / probe_cmd / expect / scope / require_env / notes） |
| `skills/task-planner/scripts/selftest-availability-claims.sh` | 行为回归（含 mutation 负控制、负断言） |
| `examples/availability-claim-gate/make-fixtures.sh` | 夹具生成器（幂等，八组案例） |
| `examples/availability-claim-gate/fixtures/` | 生成的可审查夹具 |

## 2. 产出形态（一条断言要长什么样才算合规）

锚语法（作用域由锚自身声明，**不再从散文推断**）：

- `[avail:<record-id>]` / `[avail:<channel-target>]` → **全局断言**（默认）
- `[avail:<id>|session]` → **会话级断言**（显式限定）

```
## Actions
- IAB 附着失败（`browser guest not attached (webview not ready)`），浏览器通道不可用，已改用 WebFetch 替代抓取 [avail:browser-iab|session]
```

对应 `plan-state.json`（由 `probe-channel.sh` 写入，非手写）：

| face | target | method | anchor | status |
|---|---|---|---|---|
| availability | browser-iab | `playwright attach --check` | `rc=1;ts=2026-11-29T23:22:48Z;scope=session;out_sha=…;out_lines=1` | UNREACHABLE |

渲染面：`planctl render` 后出现在「🔍 证据面清单」表（`planctl.py:2196-2201`，此前该段零门消费）。

## 2.1 判定口径（唯一规则）

| 断言锚 | 记录 scope | 结果 | 说明 |
|---|---|---|---|
| `[avail:x]`（全局，默认） | `session` | **A5 FAIL** | 本会话失败 ≠ 通道不可用；修法：改 `[avail:x|session]` 或补 global 探针 |
| `[avail:x]`（全局，默认） | `global` | PASS | 全局探针支撑全局断言 |
| `[avail:x|session]`（会话级） | `session` | PASS | 会话探针支撑会话断言 |
| `[avail:x|session]`（会话级） | `global` | PASS | 全局探针可支撑会话级陈述 |

A5 不再扫描 `globally/全局/整体上/对所有通道/systemwide/all channels` 等散文词，也不做子句/段落继承。作用域完全由锚声明。

## 3. 判据与实跑（C1–C14，以下为本轮实跑原文）

| # | 命令 | 预期 | 实测 |
|---|---|---|---|
| C1 | `bash -n check-availability-claims.sh selftest-availability-claims.sh examples/availability-claim-gate/make-fixtures.sh` | rc=0，无输出 | rc=0（无输出） |
| C2 | `全局锚+session记录` / `全局锚+global记录` | A5 / PASS | `A5 … 全局断言 [avail:api] 绑定 session 证据（scope=session）` rc=1；`PASS: 1 条可用性断言均有探测证据（mode=enforce）` rc=0 |
| C3 | `[avail:x|session]+session记录` / `[avail:x|session]+global记录` | PASS / PASS | 两者均 `PASS: 1 条可用性断言均有探测证据（mode=enforce）` rc=0 |
| C4 | 旧散文作用域写法（`整体上/对所有通道/systemwide/all channels/globally`、换行断词）未加 `|session` | 全部 A5 | 5 条样本全部 rc=1 且命中 A5 |
| C5 | 同上样本加 `|session` | 全部 PASS | 5 条样本全部 rc=0 PASS（证明作用域不再依赖词表） |
| C6 | `processed 429 records` / `status table: 429 rows` / `received 429 due to rate-limit` | 全部 no-claim | 三者均 `PASS(no-claim): 交付面无可用性断言，无需证据` rc=0 |
| C7 | `接口不可用`（429 移出词表后仍属能力否定） | 仍 A5（全局锚+session记录） | `FAIL … A5 scope 越级：全局断言 [avail:api] 绑定 session 证据…(hit=不可用)` rc=1 |
| C8 | `bash skills/task-planner/scripts/selftest-availability-claims.sh` 连跑 2 次 | 全绿 | Run1: `Total: PASS=73 FAIL=0`；Run2: `Total: PASS=73 FAIL=0` |
| C9 | `bash examples/availability-claim-gate/make-fixtures.sh` 后 8 组夹具 rc 矩阵 | pass=0,noanchor=1(A1),norecord=1(A2),incident=1(A5),unverified=1(A6),false-positive=0,legacy=0,bad=1 | 实测一致（见 §4） |

## 4. 判别性说明（为什么这不是又一条"条款在=合规"）

- **证据只在动作发生后存在**：记录由 `probe-channel.sh` 实际执行并写入，`method`+`anchor(rc/ts/scope/out_sha)` 缺一即 A3 判死；手写散文无法产生 anchor。
- **scope 由锚结构声明，不读散文**：`[avail:x]` 默认全局，`[avail:x|session]` 显式会话级。A5 只做结构比对（锚声明 × 记录 scope），彻底关闭“换个说法绕过”的词表军备竞赛。
- **负控制在测试内**：AC-07 删锚后判定必须翻 FAIL；AC-72 负断言确保 `SESSION_SCOPED_WORDS/EXPLICIT_GLOBAL_WORDS/_429_*` 不复活。
- **假阳性受控**：条款引用行（`Rule …`）、引用块（`>`）、代码围栏、缩进代码块不参与判定；429 状态码文本（非能力否定）不再触发。
- **存量不误伤**：无 `plan-state.json` 的 legacy 计划 SKIP；`created_at < 2026-12-01` 的在途计划 SKIP（`AVAIL_GATE_FORCE_PLANS=1` 可强制）；无断言词直接 `PASS(no-claim)`。

## 5. 已知边界（诚实声明）

1. 机器层只能保证「探测动作发生过且证据形状完整」，**不能**证明结论一定正确；结论合理性仍归 Rule 84.7 语义审查。
2. 伪造记录（手写 `evidence_faces`）技术上可行，靠 Rule 97.8 反作弊条款 + 84.7 交叉验证兜底，不在本门能力范围内。
3. 词表判定存在漏检：模糊措辞（"暂时不太行"）不在能力否定词表内；后续可按判例扩表（数据侧改动，不改机制）。
4. 429/限流已从能力词表移除：单独写“收到 429/限流”不再算可用性断言；若同时写“接口不可用”等能力否定，仍由 GLOBAL/BLOCK/NEGATION 命中。
5. 回复面覆盖范围见 §6：走 Stop 载荷，**字段名以 `.stop-payload-probe` 实测为准**；probe 仅在 `*/plans/*` 目录写入（examples/fixtures/tests 不写）。

## 6. v2 增补（2026-11-30，task-avail-fix2）：回复面覆盖 + 终验自扰消除

### 6.1 回复面（聊天里的一句话断言）

`check-complete.sh`（现有 Stop hook 体）在**所有门之前**捕获 stdin 载荷里的回复文本，按同一词表/锚语义扫描；**只告警不阻断**（`[avail-response] WARN`，rc 不变），并在计划目录写 `.stop-payload-probe`（`key=<字段名> len=<n>`）。字段候选：`response` / `last_assistant_message` / `message` / `response_preview`。

| # | 命令（worktree 内实跑） | 预期 | 实测 |
|---|---|---|---|
| C15 | `printf '{"response":"浏览器不可用，跳过"}' \| check-complete.sh <mktemp plans/t1>/task_plan.md` | 出现 WARN 且 probe 写入 | `[avail-response] WARN [avail-gate] FAIL progress.md:2 A1 断言无证据锚…`；`probe: key=response len=27` |
| C16 | 同夹具，回复改为 `…attach 失败 [avail:browser-iab]` | 无 WARN，probe 仍写 | selftest AC-20 PASS（`probe key=response len=52`，无 WARN） |
| C17 | 对 `examples/availability-claim-gate/fixtures/case-bad` 跑（非 plans 路径） | 零副作用 | `git status --short examples/` 空；无 probe 文件 |
| C18 | 手动无管道调用 | 不阻塞、rc 不变 | rc=1（与改动前一致），无 `[avail-response]` |

### 6.2 终验自扰消除（git-baseline）

两类改动，均有负控制：

| # | 改动 | 实测 |
|---|---|---|
| C19 | `dispose --state volatile`：仅 `*.json` + evidence 逐字等于被删原文 + 新旧**顶层键集相同**才放行 | `selftest-git-baseline.sh` T15a-d PASS；增键结构变化 → `DISPOSE REJECT … 顶层键集不同` |
| C20 | 排除面扩展为框架自产物：`.history/**`（planctl 裁旧）、`.spec-final.json`/`.spec-baseline.json`（门自写）、`plans/INDEX.md`（索引重生成）；且 diff 层真正带 pathspec | 框架自产物抖动 → `PASS unresolved=0`；改业务文件 → `FAIL unresolved=1` 且总表含该文件；同目录 `task_plan.md` 改动仍被计入 |

> 终验基线仍按 B9 流程走 `snapshot → checkpoint → diff`：checkpoint 只重锚「此后」的改动，不抹除前段记录。
