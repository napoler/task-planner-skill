# Critic Report R2 — 批次3 CR 修复轮复审

- 对象：commit `75a6f72f`（分支 `wt/task-failopen-selftest-slim-20261207`，修复 R1 的 4393ce6e）
- 审批范围：本 commit 仅改 `skills/task-planner/scripts/run-selftests.sh`（+6/-5），`waiver-log.sh` 未动
- 审查维度：MAJOR 判例独立复测 / cc-* 映射命中 / 五件套回归 / 两路原行为 / 残留项追踪
- 总计：新增 0；R1 项处置——已解决 4（M-1/W-1/W-3/文档钉死），**残留未处置 1（W-2）**，R1 NIT 4 项仍存（非阻断）
- 最终裁决：**PASS（APPROVED）**——无未解决 BLOCKER/MAJOR；残留 W-2 为 WARNING 级，不阻断合入，建议登记处理或显式接受

---

## MAJOR 判例独立复测（M-1）：已解决 ✓

三路采集（`run-selftests.sh:67`，`diff BASE...HEAD` + `diff HEAD`=staged+unstaged + `ls-files --others --exclude-standard`=untracked）在 /tmp 最小 git 仓同法复现：

| 场景 | 构造 | 三路采集结果 | 判定 |
|---|---|---|---|
| A staged | 改 `cc-main-gates.sh` 后 `git add` | collected: `[cc-main-gates.sh]` | 命中 cc-main-gates -> YES ✓（R1 判例闭环） |
| B untracked 新文件 | 新建 `selftest-waiver-log.sh` 未 add | collected: `[selftest-waiver-log.sh]` | 命中 waiver-log -> YES ✓ |
| B-负控 gitignore | 新建 `*.tmp`（gitignore 内） | 未出现在 collected | gitignored 被 --exclude-standard 排除 -> OK ✓ |
| C unstaged 回归 | 改 tracked 文件不 add | collected: `[base.sh]` | 命中 ✓（旧路径未退化） |
| D 无改动 | 全干净 | collected: `[]` | 空 -> fast 集 ✓ |

R1 的「staged 后 rc0 假绿」判例已被正确覆盖；且 gitignore 尊重到位，无 untracked 噪声泄漏风险（即便泄漏也只over-select=安全侧）。**M-1 关闭。**

## W-1（注释矛盾）：已解决 ✓
- `run-selftests.sh:64` 现为「git 不可用或非仓 → 无法算受影响面，退化 fast 集（合并/发布前须 --fresh 全量兜底）」，与代码 fast 集分支（:69-71、:106-108）一致；「diff 为空」文案与 git 失败共用同一分支但注释已明示退化语义，不再有「全量」误导。**关闭。**

## W-3（cc-* 映射漏 waiver-log）：已解决 ✓
- `:98-100` 三行 check-complete / cc-main-gates / cc-final-gates 各补 `selftest-waiver-log`。隔离复测：喂 `_aff_files=skills/task-planner/scripts/lib/cc-main-gates.sh` → SELECTED=`selftest-gate-degraded|selftest-gate-schedule|selftest-softonly-gate|selftest-waiver-log`（gate 三件套+waiver-log 全中）。名单列空格分隔、`IFS='|'` 两列解析未被破坏（4 名单正确落 `_sel` 再 `tr ' ' '\n' | sort -u | paste`）。**关闭。**

## 文档钉死：已落实 ✓
- 使用区 `:31` 新增「合并/发布前仍以 --fresh 全量为完成判据（子集=开发内环）」。**关闭。**

---

## 残留未处置项（R2 未覆盖）

## WARNING: [W-2-RESIDUAL] ≥3 升级线对新账本仍不可达（waiver-log.sh 本轮未改）`waiver-log.sh:158`
- 原文: `# 边界:  历史存量（≥3 条同因）首次再触发即见升级提示；新账本首条照记（保留首因审计）。`
- 原因: R2 处置清单只列 M-1/W-1/W-3/文档，未触及 `waiver-log.sh`（`git diff 4393ce6e 75a6f72f -- lib/waiver-log.sh` 为空）。去重封顶 1 条，新账本 `_dup` 恒为 1，`-ge 3` 分支仅历史存量（实测 12-15 条同因账本）可达；用户侧 WARN 文案「≥3 升级线」仍读作常态阈值。行为无错、已内联注释，属语义清晰度问题。
- 影响: 无功能/门控影响；仅为提示语义可能被误读为持续探测器。
- 建议: 在本轮或后续把 WARN 文案改为「legacy 存量迁移提示」措辞，或显式裁决接受现状（登记即可，不必阻塞本批次）。
- 置信度: HIGH（文件级未改证明 + 逻辑必然）

## NIT（R1 遗留，非阻断，本轮未改，接受）
- N-1 快集字符串仍重复两次（grep -c=2，:71/:108）——建议抽变量，可留待后续。
- N-2 `selftest-assertion-guard` 映射条目仍在（:91），两处循环均 skip，恒 no-op，无害。
- N-3 `--affected` 与 `--only` 同给仍静默忽略前者（:66 条件），无提示。
- N-4 grep -qE 对含 ERE 元字符旧 `--only` 模式语义变化——现存调用全字面名，不影响。

---

## 回归五件套 + 两路原行为（worktree 实跑）

| 项 | 结果 |
|---|---|
| `selftest-waiver-log` | Total: PASS=6 FAIL=0，rc=0 ✓ |
| `selftest-hook-latency` | PASS: 9/9，rc=0 ✓ |
| `selftest-gate-schedule` | Total: 30 PASS=30 FAIL=0，rc=0 ✓ |
| `selftest-gate-degraded` | Total: PASS=16 FAIL=0，rc=0 ✓ |
| `selftest-softonly-gate` | SOFTONLY_TOTAL: 3 PASS=3 FAIL=0，rc=0 ✓ |
| `--affected`（隔离缓存实跑） | 子集 registry(5)/todo-plan-integration(52)/waiver-log(6) 全 PASS，Total: 3 PASS=3 ✓ |
| `--only waiver-log`（字面量，原行为） | reused rc=0 PASS=6，Total 1/1 ✓ |
| `--affected --status` / 裸 `--status` | 均正常打印 fingerprint 后退出 rc=0 ✓ |
| `bash -n` run-selftests.sh | OK ✓ |

---

## 负结果（检查未发现新问题）
- 三路采集路径基准一致（均相对 REPO_ROOT），域 grep 不受影响；sort -u 消除跨命令重复。
- `BASE_REF` 无效时第一路报错被抑制、后两路仍给当前脏状态，退化为「未提交面」，属可接受 user-error 边界。
- `ls-files --others` 尊重 gitignore（负控实证），无 untracked 噪声泄漏为错误匹配的实证。
- 追加 waiver-log 到 check-complete/cc-* 后，子集运行不引入递归（waiver-log selftest 只跑 check-complete，不跑 run-selftests）。

## 验证摘要
- 总复测判例 5（staged/untracked/gitignore负控/unstaged/clean）+ 映射隔离 1 + 回归五件套 + 两路原行为（affected/only/status）+ bash -n。
- R1 项：已解决 4 / 残留 1（W-2，WARNING，非阻断）/ R1 NIT 4 仍存（非阻断）。
- 未解决 BLOCKER=0、MAJOR=0 → **PASS**。

## 最终裁决
**PASS（APPROVED）**：M-1 已修复并经 /tmp 判例与 worktree 双实证闭环；W-1/W-3/文档已落实；无未解决 BLOCKER/MAJOR。唯一残留 W-2 为 WARNING 级语义清晰度项（waiver-log.sh 本轮未动），不阻断合入——建议登记后续处理或在账本显式裁决接受。
