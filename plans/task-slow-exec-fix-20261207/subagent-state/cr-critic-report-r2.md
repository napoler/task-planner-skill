# CR Critic Report R2 — worktree-gate 批次1 复审（commit 7ed938e8）

- 复审对象: `wt/task-slow-exec-fix-20261207` @ `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-slow-exec-fix-20261207`
- 复审 commit: `7ed938e8`（CR-r1 MAJOR-1 修复 + 守护断言补充），基线 `bb27154e`（R1）
- 复审方式: 只读 + 独立复跑锚（不采信声明，逐条实测）
- 范围: 复核 R1 MAJOR-1 是否真修、m-2 守护断言、m-4 VC1、m-1 DEFER 可接受性、其余 DEFER 取舍，并排查新引入缺陷
- **最终裁决: APPROVED**（R1 唯一 MAJOR 已解决并有双锚实测；无新增 BLOCKER/MAJOR；余 2 项 MINOR/NIT 收尾处理，不阻断）

---

## 一、逐条处置复核

### 1) MAJOR-1（缺 sha1sum → set -e 早退 → gate 静默 fail-open）— 已修复（独立双锚实测通过）
- 修复实现: `check-worktree-required.sh:185` 键行尾部补 `|| _rc_key=""`（diff 已核对）。空键 → 读判 `[[ -n "$_rc_key" && ... ]]` 假 → 跳过缓存；写判 `[[ -n "$_rc_key" ]] && mkdir ...` 假 → 不写缓存；正常 `_judge` 继续。语义正确。
- 健壮性: `|| _rc_key=""` 作用于整条赋值语句，故管道内任一工具（`sha1sum` **或** `cut`）失败都被兜住 → 空键走正常判定，不会早退。比仅兜 `sha1sum` 更稳。
- **锚-1 实测**（模拟 sha1sum rc=127 并 `export -f`）:
  `bash -c 'sha1sum(){ return 127; }; export -f sha1sum; bash <wt>/.../check-worktree-required.sh --paths /mnt/data/dev/fake-nodoc.md --lines 3 --cwd /mnt/data/dev --root /mnt/data/dev/task-planner-skill'`
  → 输出 `REQUIRED worktree: delivery doc path /mnt/data/dev/fake-nodoc.md`，**rc=0**（R1 时为 rc=127 空输出）。与正常 sha1sum 对照输出一致。
- **锚-2 实测**（gate 端到端，git 仓夹具 + 未注册 sid `sessdeadbeef0000` + PROTECTED 写 + sha1sum 失败）:
  → stderr `[worktree-gate] BLOCKED protected path ...`，**rc=2**（干净捕获）；全 sha1sum 对照同为 rc=2。拦截恢复。
- 结论: R1 MAJOR-1 = **CLOSED**。缓存未受牵连：正常路径仍命中（实测 90ms→50ms，`.out/.rc` 落盘）。

### 2) m-2（缺守护断言）— 已补，两 selftest 全绿；但引入测试 ID 重复（见 R2-1）
- `selftest-worktree-required.sh` 新增 `.planning/**→EXEMPT` 断言；`selftest-worktree-gate.sh` 新增 `G-N-05 未注册 sid→rc=2 且不建树`。
- **实测**: `bash -n` 两脚本 rc=0；`selftest-worktree-required.sh` → **Total 15 PASS=15 FAIL=0**；`selftest-worktree-gate.sh` → **Total 19 PASS=19 FAIL=0**。
- N-05 逻辑核查: `--cwd $FIX`（含 plans/）→ PROJECT_ROOT=$FIX；sid=nosuch-sess-00000000 无指针 → PLAN_DIR 空 → `_prompt_fallback` exit 2；`n05_before==n05_after` 确证不建树。断言有效。
- **但**: 新断言用例 ID 复用 `W-P2`，与既有 `AGENTS.md W-P2` 冲突（见发现 R2-1）。

### 3) m-4（VC1 判据自相矛盾）— 权威源已修，但渲染视图 task_plan.md 未同步（见 R2-2）
- **权威源 `plan-state.json`（AGENTS.md 定义的真源）已修正**（line 51）:
  `... 对照 --paths <非豁免不存在 md 路径如 /mnt/data/dev/fake-doc.md> 输出含 REQUIRED（注意 /tmp/* 本身是 LEDGER 豁免区，不可作 REQUIRED 对照；CR-r1 m-4 修正）`
- **但渲染派生视图 `task_plan.md:92` 仍为旧文案** `同法 --paths /tmp/fake-doc.md 输出含 REQUIRED`（commit 7ed938e8 只改 3 个脚本，未含 plans/；`planctl.py render` 未跑）。
- 判定: 实质修复在权威源成立；派生视图滞后属一致性瑕疵，需 `planctl.py render` 收尾同步（非代码阻塞）。

### 4) m-1（键不含 git 状态）DEFER — 可接受
- 论证成立: 键内跑 `git check-ignore` / worktree 判定会抵消缓存收益；TTL 300s 兜底；`.gitignore` 变更本身属 IMPL→REQUIRED（受门约束），实际翻转面窄；已在代码注释显式披露（CR-r1 m-1 披露段，diff 已见）。
- 结论: DEFER **可接受**（已披露的风险取舍，非隐藏）。残留为已知窗口，收尾报告登记即可。

### 5) m-3（`.planning` 豁免不分扩展名）保持 — 可接受
- `.planning/` 为目录专属计划载体（含 .md/.json/.nonce 等），与既有 `plans/` 不分扩展名约定同构；设计已在代码注释说明。**接受**。

### 6) m-5（chore 台账归属）保持 — 可接受（附披露）
- append-only 真实事件留痕口径成立；已承诺收尾披露。R1 关注点（旧逻辑误归属产物入无关任务台账）保留为观察项，不阻断。

### 7) n-2（pretooluse:451 scope 近似回退）DEFER — 可接受
- 用途=Rule 23 并发冲突提示（:470 遍历全 plan 为 by-design），非 gate 归属；同病不同面，登记遗留合理。**接受**。

### 8) n-3/n-4 DEFER — 可接受
- n-3（LEDGER 兜底文案误导）、n-4（缓存目录可预测低险）均为既有/低危，**接受** DEFER。

---

## 二、R2 新发现

### MINOR
**[R2-2] MINOR — m-4 仅改权威源，渲染视图 task_plan.md 未同步，仍自相矛盾**
- 位置: `plans/task-slow-exec-fix-20261207/task_plan.md:92`
- 原文: `同法 --paths /tmp/fake-doc.md 输出含 REQUIRED`
- 原因: `task_plan.md` 是 `plan-state.json` 的派生视图（AGENTS.md 明定「禁止手工 Edit，改后须 planctl.py render 刷新」）。权威源已改为 `/mnt/data/dev/fake-doc.md` 并注 CR-r1 修正，但派生视图仍含 `/tmp/fake-doc.md`（`/tmp/*` 属 LEDGER→EXEMPT，按原文无法通过）。复审请求称「可在 task_plan.md 复核」不成立。
- 修法: `python3 skills/task-planner/scripts/planctl.py render --plan-dir plans/task-slow-exec-fix-20261207`（或等价 render 入口）同步派生视图。
- 置信度: HIGH（grep line 92 与 plan-state line 51 对照）

### NIT
**[R2-1] NIT — selftest 新断言用例 ID 复用 W-P2，与既有 W-P2（AGENTS.md）冲突**
- 位置: `skills/task-planner/scripts/selftest-worktree-required.sh:171`（新）；冲突对象 `:113`（既有 AGENTS.md W-P2）
- 原文: `ok "P2" ".planning/** 计划工作记忆 → EXEMPT（不判 DOCDELIVERY）"`
- 原因: 同一 selftest 内出现两条 `W-P2 PASS`（实测输出两行同为 W-P2），失败归因歧义、违背唯一用例 ID 约定。功能不坏（均 PASS），但测试可读性/可定位性下降。
- 修法: 新用例改用未占用 ID（如 `W-P6` / `W-PL`）。
- 置信度: HIGH（实测输出两行 `W-P2`）

---

## 三、R1 遗留项最终状态
| R1 编号 | R1 级别 | R2 状态 |
|---|---|---|
| MAJOR-1 sha1sum fail-open | MAJOR | **CLOSED**（双锚实测） |
| m-1 缓存键不含 git 状态 | MINOR | DEFER 可接受（已披露） |
| m-2 缺守护断言 | MINOR | **CLOSED**（已补；附 R2-1 ID 重复 NIT） |
| m-3 .planning 不分扩展名 | MINOR | 保持，可接受 |
| m-4 VC1 判据矛盾 | MINOR | 权威源 FIXED / 派生视图待 render（R2-2） |
| m-5 chore 台账归属 | MINOR | 保持+披露，可接受 |
| n-1 rc 捕获脆弱 | NIT | 保持（无害） |
| n-2 pretooluse ls -t | NIT | DEFER 可接受 |
| n-3 EXEMPT 文案 | NIT | DEFER 可接受 |
| n-4 缓存目录可预测 | NIT | DEFER 可接受 |

## 四、负结果（已查未见）
- 未发现 MAJOR-1 修复引入新语义漂移：修复只增加 `|| _rc_key=""` 兜底，正常路径键计算与缓存命中行为不变（实测 90ms→50ms、`.out/.rc` 落盘）。
- 未发现 `|| _rc_key=""` 在 `set -u` 下报错或产生副作用（`_rc_key=` 空赋值合法；读/写判均以 `-n` 守卫）。
- 未发现 N-05 测试假阳性：以 `n05_before==n05_after` + refusal 文案双重断言，确证未建树。
- 未发现 selftest 其它断言因新增用例而受污染（两 selftest 全绿）。

## 五、验证摘要
- 报级发现: MINOR 1（R2-2）+ NIT 1（R2-1）= 2 项，均非阻断。
- 已复跑锚: 锚-1（required）rc=0 正常 REQUIRED；锚-2（gate）rc=2 拦截恢复；selftest required 15/0、gate 19/0；bash -n 0/0；缓存命中 90→50ms。
- **裁决: APPROVED** — R1 唯一 MAJOR 已 CLOSED 且有独立实测；无 BLOCKER/MAJOR 未决。收尾前建议补 `planctl.py render`（R2-2）并改新测试 ID（R2-1），二者不阻断合并。
