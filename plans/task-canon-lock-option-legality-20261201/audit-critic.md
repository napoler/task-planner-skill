# 独立对抗审查 — critic（Rule 122 实现）

> 对象：`tmp/worktrees/task-canon-lock-option-legality-20261201`（旧 r1，基线 76112d11）
> 时间：2026-12-01；审查快照：planctl.py sha256 cf6872…；结论：**REJECTED**（C2 / I5 / W6 / NIT1）
> 复述说明：本文件为审查回执摘要；原文由 critic 子代理返回，主进程未改判定。

## Critical（未解=REJECTED）

- **C-1**：首封存无门槛 + 计划/阶段门不校验 seal → 「登记→全程篡改→最后才 seal」可整链洗白；122.1「计划门拒锁」无实现。
- **C-2**：工作树哈希不含未跟踪文件内容 → stamp 后新建交付物被改不被检测，122.3「任何改动」不成立。

## Important

- **I-1**：`update`/`set` 可直改 `phases[].status=complete`，绕过 phase-done 阶段闸。
- **I-3**：`locked-stamp --root X` 与 phase-done 复算根不一致，显式 --root 后必假 FAIL。
- **I-4**：`overridden` 项仍参与锚点核验 → 合法清理后假 FAIL。
- **I-5**：`free:` 锚点恒真 → 可注入无可核验/虚构既定项。
- **I-6**：同时删除台账与封存行即回落 SKIP；全删演练可洗白。

## Warning / NIT

- W-1 `--final` 空操作；W-2 建议/派发门仅文本（opt-in 缺口）；W-3 判别覆盖不全；W-4 registry domain 列语义漂移；W-5 spec_baseline 与 invariants 双源无一致性校验；W-6 `_locked_root` 固定上两级在 `.zcode/plans` 下错位；N-1 SKILL「全文见 critical-rules.md」措辞不准。

## 处置（r2 重建后）

- C-1：planctl phase-done 未封存拒锁 + attest-plan.sh 计划门 locked-check。
- C-2：`_git_worktree_hash` 并入未跟踪文件内容 sha256；排除计划簿记目录避免 stamp 自写回。
- I-1：set/update 直改 complete 拒绝。
- I-3：stamp version 内嵌 root，phase-done/check 复用。
- I-4：overridden 仅留哈希审计，不校验锚点。
- I-5：全部 free: 锚点判 FAIL。
- I-6：append-only `locked-ledger.log` 交叉校验。
- W-1：`--final` 校验已完成 Phase 的 stamp + 最新 stamp 后脏树。
- W-3：selftest 扩至 28 断言（T13-T19 覆盖上述绕过）。
- W-4/W-6/N-1：registry domain、git 根解析、SKILL 措辞已修。
- 遗留（诚实边界）：台账+封存行+日志全删的极端演练仍可能回落 SKIP，靠 git 历史/attest 兜底。
