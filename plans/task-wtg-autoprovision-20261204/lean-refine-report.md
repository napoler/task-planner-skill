# 降复杂度精简报告（Rule 124，2026-12-04）

结论：无新增重复实现 / 死代码 / 双源真相；新增代码均有消费方，不做删减（KEEP 全部）。

## E1 行为输出
- `selftest-worktree-gate.sh`：18/18 PASS（G-01..13 旧判据保持 + N-01..04 新判别）。
- `selftest-worktree-required.sh`：14/14 PASS（零改动回归）。
- 真数据回放 VC-2/VC-3 PASS；`lib/verify.sh` 41 pass / 0 fail。

## E2 接口面
- `check-worktree-gate.sh` CLI 参数、`exit 0/1/2` 语义、令牌路径、白名单均未变；新增内部函数 `_wt_registered`/`_emit_provisioned`/`_prompt_fallback`/`_auto_provision` 仅由阻断段调用（单点消费，无双实现）。

## E3 引用完整性
- 条款三处同向：`worktree-isolation.md` §2 ⑥ / `critical-rules-part05.md` Rule 123.8 / `critical-rules.md` Rule 123 索引行。
- 五个部署位门文件均含新行为（grep 实测），canonical 与部署位一致。

范围说明：本报告仅记新增面；代码注释属保护对象（Rule 74.4），未清理。
