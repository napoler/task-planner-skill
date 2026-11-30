## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| MK1 | 四锚硬门保留 | skills/task-planner/scripts/attest-plan.sh:311-331 | target=...|fixed-string|retain | 5dcf5c32aafce9e7bc... |
| SPEC-1 | 不加派发前拦截/不新增 hook/不改 cli/config.json | user-session-log.md:49 | grep -c check-dispatch.sh=0 ∧ 新 hook 数=0 ∧ sha 不变 | 1000e69e86536... |
