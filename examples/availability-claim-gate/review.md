# 可用性断言证据门 — 产出实物与审查清单（Rule 97.8 / 项目铁律 §2.5）

- 目标：证明「不做任何接口探测就断言不可用」这件事**在机器层不可交付**，并证明门可被判别（正例/负例/负控制/mutation）。
- 采集：2026-11-30，worktree `tmp/worktrees/task-avail-claim-gate-20261130`，基点 `master e4ac145a`。
- 判例来源：会话 `sess_9a35ee07`——本会话 IAB attach 失败（`browser guest not attached (webview not ready)`）
  被表述为「浏览器不可用」，用户原话「浏览器可用（我测百度能开），你说不可用是投毒」。
- 下表命令**全部真实执行**，输出为本次实跑原文（未改写）。

## 1. 实物清单

| 文件 | 作用 |
|---|---|
| `skills/task-planner/scripts/probe-channel.sh` | 探针执行器：按项目侧配方真实执行一次探测，落 `evidence_faces(face=availability)` |
| `skills/task-planner/scripts/check-availability-claims.sh` | 判定门：交付面断言 ↔ 探测记录 三角校验（A1–A6 + W1） |
| `skills/task-planner/templates/probe-registry.tsv` | 配方注册表模板（channel / probe_cmd / expect / scope / require_env / notes） |
| `skills/task-planner/scripts/selftest-availability-claims.sh` | 行为回归（AC-01..15，含 mutation 负控制） |
| `examples/availability-claim-gate/make-fixtures.sh` | 夹具生成器（幂等，八组案例） |
| `examples/availability-claim-gate/fixtures/` | 生成的可审查夹具 |

## 2. 产出形态（一条断言要长什么样才算合规）

```
## Actions
- 本会话 IAB 附着失败（`browser guest not attached (webview not ready)`），本会话浏览器通道不可用，已改用 WebFetch 替代抓取 [avail:browser-iab]
```

对应 `plan-state.json`（由 `probe-channel.sh` 写入，非手写）：

| face | target | method | anchor | status |
|---|---|---|---|---|
| availability | browser-iab | `playwright attach --check` | `rc=1;ts=2026-11-29T23:22:48Z;scope=session;out_sha=…;out_lines=1` | UNREACHABLE |

渲染面：`planctl render` 后出现在「🔍 证据面清单」表（`planctl.py:2196-2201`，此前该段零门消费）。

## 3. 判据与实跑（C1–C12）

| # | 命令 | 预期 | 实测 |
|---|---|---|---|
| C1 | `bash examples/availability-claim-gate/make-fixtures.sh` | 生成 8 组夹具 | `[fixtures] generated under: …/fixtures`；7 目录 15 文件 |
| C2 | `check-availability-claims.sh fixtures/case-pass --enforce` | rc=0 PASS | `[avail-gate] PASS: 1 条可用性断言均有探测证据（mode=enforce）`；rc=0 |
| C3 | `… fixtures/case-noanchor --enforce` | rc=1 A1 | `FAIL progress.md:2 A1 断言无证据锚 [avail:<channel>]：「- 搜索接口不可用，因此跳过调研阶段。」`；rc=1 |
| C4 | `… fixtures/case-norecord --enforce` | rc=1 A2 | `FAIL progress.md:2 A2 锚 [avail:ghost-channel] 无对应 evidence_faces 记录（未执行过探测）`；rc=1 |
| C5 | `… fixtures/case-incident --enforce` | rc=1 A5 (+W1) | `WARN … W1 使用了替代手段 WebFetch，同段未标注「替代/降级」` + `FAIL … A5 scope 越级：… 本会话失败 ≠ 通道不可用`；rc=1 |
| C6 | `… fixtures/case-unverified --enforce` | rc=1 A6 | `FAIL progress.md:2 A6 阻塞判词基于 UNVERIFIED 状态（未验证不能当不可用/阻塞）`；rc=1 |
| C7 | `… fixtures/case-false-positive --enforce` | rc=0 no-claim | `[avail-gate] PASS(no-claim): 交付面无可用性断言，无需证据`；rc=0 |
| C8 | `… fixtures/case-legacy --enforce` | rc=0 SKIP | `[avail-gate] SKIP legacy: 无 plan-state.json（存量计划不受本门约束）`；rc=0 |
| C9 | `probe-channel.sh --channel publish-api --cmd 'echo "connection refused"; exit 7' --plan-dir <tmp>` | rc=1 且落盘 | `[probe] channel=publish-api state=UNREACHABLE rc=7 scope=session` + `recorded evidence_faces[…status=UNREACHABLE]`；rc=1 |
| C10 | `check-complete.sh fixtures/case-bad/task_plan.md` | rc=1 拒交付 | `[avail-gate] FAIL … A5 scope 越级` → `[plan] AVAILABILITY-CLAIM GATE FAILED (Rule 97.8: 可用性断言缺探测证据，拒交付)`；rc=1 |
| C11 | `bash selftest-availability-claims.sh` | PASS=18 FAIL=0 | `Total: PASS=18 FAIL=0`；rc=0（含 AC-16..18 纠正计数+A7 矛盾与 CORRECTION-GATE 注入） |
| C12 | 负控制：`sed -i 's/ \[avail:browser-iab\]//' <case-pass 副本>` 后跑门 | 由 rc=0 翻 rc=1 | `FAIL progress.md:2 A1 断言无证据锚 …`；rc=1 |
| C13 | `check-availability-claims.sh plans/task-comet-trust-learning-20261127 --enforce` | rc=0 SKIP（存量边界） | `SKIP legacy(created_at=2026-11-26 < 2026-12-01)；AVAIL_GATE_FORCE_PLANS=1 可强制`；rc=0 |
| C14 | 探测 `REACHABLE` 却写「不可用」（AC-18 夹具） | rc=1 A7 | `FAIL … A7 判词与证据矛盾：探测结果 REACHABLE（通道可用），正文却称不可用`；rc=1 |

## 4. 判别性说明（为什么这不是又一条"条款在=合规"）

- **证据只在动作发生后存在**：记录由 `probe-channel.sh` 实际执行并写入，`method`+`anchor(rc/ts/out_sha)` 缺一即 A3 判死；手写散文无法产生 anchor。
- **scope 是事故的直接防线**：`scope=session` 的记录不能支撑无限定的「不可用」判词（A5）；
  合法表述必须限定「本会话…」或补 `scope=global` 探针——正是用户指控的那句话。
- **负控制在测试内**：AC-07 删锚后判定必须翻 FAIL；C12 同法在真夹具上复核，证明门对产物变化敏感。
- **假阳性受控**：条款引用行（`Rule …`）、引用块（`>`）、代码围栏不参与判定（C7）。
- **存量不误伤**：无 `plan-state.json` 的 legacy 计划 SKIP（C8）；`created_at < 2026-12-01` 的在途计划一律 SKIP（C13，`AVAIL_GATE_FORCE_PLANS=1` 可强制）；无断言词直接 `PASS(no-claim)`。

## 5. 已知边界（诚实声明）

1. 机器层只能保证「探测动作发生过且证据形状完整」，**不能**证明结论一定正确；结论合理性仍归 Rule 84.7 语义审查。
2. 伪造记录（手写 `evidence_faces`）技术上可行，靠 Rule 97.8 反作弊条款 + 84.7 交叉验证兜底，不在本门能力范围内。
3. 词表判定存在漏检：模糊措辞（"暂时不太行"）不在词表内；后续可按判例扩表（数据侧改动，不改机制）。
4. 回复面覆盖范围见 §6：走 Stop 载荷，**字段名以 `.stop-payload-probe` 实测为准**；probe 仅在 `*/plans/*` 目录写入（examples/fixtures/tests 不写）。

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
