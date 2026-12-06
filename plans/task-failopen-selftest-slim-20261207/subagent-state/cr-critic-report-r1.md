# Critic Report — 批次3 豁免记账去重 + selftest 受影响面分层

- 对象：commit `4393ce6e`（分支 `wt/task-failopen-selftest-slim-20261207`）
- 改动文件：`skills/task-planner/scripts/lib/waiver-log.sh`、`skills/task-planner/scripts/run-selftests.sh`
- 审查维度：去重正确性(a) / 升级阈值语义(b) / --affected 映射(c) / grep→-qE(d) / 回归面(e) / 通用性(f)
- 总计：10 项（C=0 / MAJOR=1 / WARNING=3 / QUESTION=2 / NIT=4）
- 结论：**REJECTED**（存在 1 条未解决 MAJOR + 3 条 WARNING）

---

## MAJOR

## MAJOR: [M-1] `--affected` 漏检 staged 与 untracked 变更，违反自述「未提交」契约 `run-selftests.sh:66`
- 原文: `_aff_diff="$(git -C "$REPO_ROOT" diff --name-only "${BASE_REF}...HEAD" 2>/dev/null; git -C "$REPO_ROOT" diff --name-only 2>/dev/null)" || _aff_diff=""`
- 原因: 第二条 `git diff --name-only`（无参）只覆盖「工作区 vs 索引」的 unstaged 改动；`BASE...HEAD` 只覆盖已提交。二者都不含 (a) `git add` 后未提交的 staged 改动、(b) 未 `git add` 的 untracked 新文件。实测：staged 改动时 `git diff --name-only` 输出空，`git diff HEAD --name-only` 才命中；untracked 新文件时两条 `git diff` 均输出空，仅 `git ls-files --others` 可见。而 commit message 自称「git diff（BASE...HEAD+未提交）文件列表」——「未提交」并未真正覆盖 staged/untracked。
- 影响: 开发期最常见的两种状态（刚 `git add`、刚新建脚本尚未 add）会让 `_aff_files` 落空 → 走 fast 集或漏选真实改动域，`--affected` 给出错误子集且 rc=0 呈「绿」，正是本特性要避免的假信心。例如改了 `planctl.py` 并 staged 后跑 `--affected`，fast 集不含 plan-audit-gate/vc-gate，planctl 相关回归不会被跑。
- 建议: 用 `git diff --name-only HEAD`（覆盖 staged+unstaged tracked）叠加 `git ls-files --others --exclude-standard`（覆盖 untracked）。
- 置信度: HIGH（git 行为已用 /tmp 最小仓实证）

---

## WARNING

## WARNING: [W-1] 注释称「非仓/ git 不可用 → 退化为全量」，代码实际退化为 fast 集 `run-selftests.sh:63`
- 原文: `# 边界:  映射未覆盖的域不猜（宁漏勿错）；git 不可用或非仓 → 退化为全量（原行为）。`
- 原因: 代码在 `_aff_files` 为空时（git 失败亦落此）走 `echo "[affected] diff 为空（vs ${BASE_REF}）→ 跑 fast 集"` 并设 fast 子集（:68-70、:106-107），并非「全量」。注释与实现不一致；且 git 报错被 `2>/dev/null` 吞掉后仍打印「diff 为空」，把「git 不可用」误报成「无改动」。
- 建议: 二选一——按注释改为 git 失败时回退全量；或修注释与文案，区分「diff 真空」与「git 不可用」。
- 置信度: HIGH（注释与代码分支直接对照）

## WARNING: [W-2] ≥3 升级线对新账本不可达（去重封顶 1 条），仅历史存量能触发 `waiver-log.sh:158`
- 原文: `# 边界:  历史存量（≥3 条同因）首次再触发即见升级提示；新账本首条照记（保留首因审计）。`
- 原因: 去重生效后同一三元组第二次起即 return 0 不再追加，故新账本 `_dup` 恒为 1，永远进不了 `-ge 3` 分支。该升级提示实质只是「历史噪声账本的一次性迁移提醒」（实测存量 `task-posttask-cleanup` 12-15 条同因、`skillfix-audit` 8 条，确实会触发），并非持续的「门判定脱节」探测器。注释虽点了「历史存量」，但「≥3 升级线」的措辞易被理解为常态阈值。
- 建议: 明确该分支为 legacy 迁移信号；若想要持续脱节探测，阈值应基于「去重后仍然重复出现」以外的信号（如交付物长期缺失）。
- 置信度: HIGH（去重回读逻辑与实测阈值路径）

## WARNING: [W-3] 映射表对核心脚本的依赖面覆盖不全，`--affected` 日常可能漏相关回归 `run-selftests.sh:97`
- 原文: `check-complete|selftest-gate-schedule selftest-gate-degraded selftest-softonly-gate`
- 原因: 改 `check-complete.sh` 时仅选上述 3 个 selftest；但 `selftest-waiver-log.sh` 的 T05/T06 正是真跑 `check-complete.sh`（`selftest-waiver-log.sh:138`），改 check-complete 极可能破坏该接线却不在子集内。同类：`planctl` 仅映射 3 个，漏 `selftest-todo-plan-integration`/`registry` 等大量依赖。属「宁漏勿错」取舍，但日常 `--affected` 得绿不代表相关回归真跑过。
- 建议: 至少把 `selftest-waiver-log` 补入 `check-complete`/`cc-hook-gates` 域；并在文档中显式声明 `--affected` 为「快检/建议级」，完成判据仍以 `--fresh` 全量为准（当前仅 commit 正文提及）。
- 置信度: HIGH（映射行与 T05/T06 真实调用点对照）

---

## QUESTION

## QUESTION: [Q-1] `--affected` 仅在技能源码仓有意义，消费项目/部署位语义无效 `run-selftests.sh:38`
- 原文: `SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)" ; REPO_ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"`
- 原因: 部署位（薄壳/软链/全量副本）下 `REPO_ROOT` 指向部署树（如 `~/.zcode` 或消费项目的 skill 目录），既非本技能源码仓也非消费项目业务代码；此时 `--affected` 或对错误树做 diff、或 git 失败退 fast 集，与「受影响面」无关。该 flag 目前只对「在本仓 `tmp/worktrees/*` 内开发技能」成立。
- 待确认: 是否需要在消费项目场景显式禁用/告警，或文档限定使用范围。
- 置信度: HIGH（路径推导与部署形态）

## QUESTION: [Q-2] 并发 record 竞态可导致同因双写，去重非原子 `waiver-log.sh:162`
- 原文: `_dup=$(grep -cF -- "$_pat" "$log" 2>/dev/null) || _dup=0`
- 原因: dedup 是「先 grep 后 append」的检查-写（TOCTOU）：两进程同时通过 dup 检查再各自 `>>` 追加 → 同三元组双写。记账属 fail-open，双写只多一条噪声、不改判定；且同一次 check-complete 内的顺序两次 record 已被正确去重（第二次见 `_dup=1` 即跳过）。
- 待确认: 在 `--fresh` 并行 top-5 / 多 hook 并发下该竞态是否可接受（建议在注释标注「非严格原子，极端并发至多多 1 条」）。
- 置信度: MEDIUM（逻辑必然，实际触发频率低）

---

## NIT

## NIT: [N-1] fast 集字符串在文件内重复两次，易分叉 `run-selftests.sh:70`
- 原文: `worktree-required|worktree-gate|format-contract|waiver-log|hook-latency|todo-plan-integration`
- 原因: 同一字面量在 :70 与 :107 各出现一次（grep -c 计数=2），未来只改一处会造成两分支行为不一致。
- 建议: 抽成变量（如 `_FAST_SET`）。
- 置信度: HIGH

## NIT: [N-2] 映射表内 `selftest-assertion-guard` 条目恒为 no-op（两处循环均被 skip）`run-selftests.sh:90`
- 原文: `selftest-assertion-guard|selftest-registry selftest-assertion-guard selftest-todo-plan-integration`
- 原因: `selftest-assertion-guard.sh` 在执行循环（:213）与 guard 循环（:286）都被显式 `continue`，把 `selftest-assertion-guard` 放进 ONLY 子集只增噪声、不会被跑，属死项。
- 置信度: HIGH

## NIT: [N-3] `--affected` 与 `--only` 同给时静默忽略前者，无提示 `run-selftests.sh:65`
- 原文: `if [ "$AFFECTED" -eq 1 ] && [ -z "$ONLY" ]; then`
- 原因: 二者同给时直接进不了 --affected 块、也无任何输出说明，用户可能误以为两者叠加生效。
- 置信度: HIGH

## NIT: [N-4] grep -qE 对含 ERE 元字符的旧 `--only` 模式语义会变（现存调用不受影响）
- 原文: `if [ -n "$ONLY" ] && ! printf '%s' "$base" | grep -qE -- "$ONLY"; then continue; fi`
- 原因: BRE→ERE 后 `+ ? ( ) { }` 由字面量变为元字符；现状全部 `--only` 调用均为纯字面名（`discipline`/`dispatch`/`selftest-verdict-tristate`/`F1`/`F4`/`F7`），不受影响；仅作前瞻提示，未来若有人用含这些字符的名字需注意。
- 置信度: LOW（现存无受影响调用）

---

## 负结果报告（检查了但未发现问题）

- **转义/前缀边界（a）**: `_waiver_json_quote` 在 `_pat` 与写入行两侧同源转义，`grep -cF` 固定串；实测 via 含 `"hi"`/`C:\path\to\file` 时首记写入合法 JSON、二次精确去重；via `abc` vs `abcdef` 因模式含收尾引号 `"via":"abc"` 不产生前缀串味（实测 lines=2 不误并）。转义正确。
- **同 via 不同 gate/kind 不误伤**: 实测 kind 由 FAILOPEN→SKIP、gate 换名，均正常追加（lines 1→2→3），三元组隔离正确。
- **authorized 判定不被去重污染**: T02/T04/T05/T06 全绿；authorized 由 plan-state decisions 对 via 确定性推导，同 via+同 plan 重复计算值恒定，去重丢弃后续行不会漂移授权判定（累计未授权计数口径在去重前后一致，均只做 WARN 不阻断——`cc-final-gates.sh:162`）。
- **--affected 缓存交互（c）**: 缓存 key = 全局指纹 `FP`（含全部 selftest 内容 + skill 源 git 状态）+ base。子集跑只为子集脚本写 `key(FP,base)` 缓存；后续全量若 FP 未变则子集复用、其余照跑；FP 一改全部失效。**未发现**「子集跑污染全量缓存」或「全量缓存让子集假绿」——单脚本缓存键与子集选择正交。
- **快集/映射命中文件存在性**: fast 集与映射表列出的 selftest 均真实存在；`--affected` 实跑命中 `selftest-registry`(5)/`selftest-todo-plan-integration`(52)/`selftest-waiver-log`(6) 全 PASS。
- **回归面（e）**: `selftest-waiver-log` 6/0、`selftest-gate-schedule` 30/0、`selftest-gate-degraded` 16/0、`selftest-softonly-gate` 3/0、`selftest-hook-latency` 9/9 全绿；`selftest-gate-schedule` T06 单次 record→1 行→「未授权 1 项」仍成立（去重不破坏单次记账）。
- **现存 --only 调用兼容（d）**: 仓库内 `--only` 调用（discipline / dispatch / selftest-verdict-tristate / F1/F4/F7）全为字面名，grep -qE 下行为不变。

## 验证摘要
- 语法：`bash -n` 两脚本均 OK。
- 运行实证：去重重放（含转义、前缀碰撞、跨 gate/kind 隔离）、`--affected --status` / `--affected --base master --status` / `--base HEAD --status`（空 diff→fast 集）/ `--affected` 隔离缓存实跑、5 个相关 selftest 抽样。
- 总发现 10 / 已 grep 或运行复现验证 10 / 通过率 100%（N-4 为前瞻项，现存调用实证无命中也算已核实）。

## 总结（Top 3 风险）
1. **M-1** `--affected` 漏算 staged/untracked 变更，与自述「未提交」不符，可能给出错误子集+假绿——须修 diff 采集后重审。
2. **W-1** 注释「非仓→全量」与实际「→fast 集」直接矛盾，且 git 失败被误报为「diff 为空」——文档/行为二选一。
3. **W-3** 映射表对 check-complete/planctl 等依赖面覆盖不足，日常 `--affected` 得绿≠相关回归真跑过，须补映射并在文档把 `--fresh` 全量钉为完成判据。
