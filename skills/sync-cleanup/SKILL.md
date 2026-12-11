---
name: sync-cleanup
agent: executor
description: 收尾清理|同步清理|垃圾清理|残留扫描|sync-cleanup。任务收尾/方案切换后扫描旧方案残留与任务垃圾，输出可审查盘点报告；当用户说"清理垃圾/同步对齐/残留没清掉/旧方案还在被用"，或执行期发生方案切换（新方案已落盘、旧方案条款仍散落 Skill 说明与文档）时触发。只盘点与判废登记，不物理删除受管文件、不动 git、不清空 trash。
user-invocable: true
model: sonnet
---

执行收尾同步清理：按 `references/protocol.md` 依次运行门① `<skill>/scripts/check-sync-cleanup.sh --plan-dir <计划目录>` 与门② `<skill>/scripts/sweep-garbage.sh --plan-dir <计划目录>`（dry-run 默认）；触发时机、字段映射、扫描面、判废与 SKIP 登记一律以该协议为准。

`<skill>` = 本技能目录（仓库 `skills/sync-cleanup/`；部署位 `~/.zcode/skills/sync-cleanup/`）。

> **门①前置（P0）**：`plan-state.json` 无 `changes` 段且 progress 无 `[sync-cleanup] SKIP:<理由>` = **未登记**，门①判 `FAIL (cause=no-declaration)`（enforce 档阻断终验）——"没登记"不等于"无残留"，禁把无声明当干净。发生过方案切换先 `planctl.py add changes --type switch`；确无切换则 progress 写 `[sync-cleanup] SKIP:<理由>`。详见 protocol ④ 双态口径。

> 操作面通用禁令（三联：禁止项/为何错/正确替代）→ 详见 `../task-planner/references/review-prohibitions.md`；触发：执行门控、写文件、判废、放行或生成审查结论时 Read 该文件。

| 禁止项（本技能域内） | 为何错 | 正确替代 |
|---|---|---|
| 对判废清单里的受管文件执行物理删除或 git 清理 | 不可逆且绕过判废登记，现场丢失后无法定位 | 只输出盘点与判废登记；需删除时先取得用户显式授权并 dry-run |

## 🔴 铁律（违反即终止）

### 铁律 1：禁物理删除受管文件
- **禁对判废清单内任何受管文件执行 `rm`/`mv` 出仓/`git clean`/`git worktree remove`/`git branch -D`**：判废只登记，需删除须用户显式授权 + 先 `--dry-run`。
- **禁清空 `trash/`**——清空需用户显式指令，非本技能动作。

**红旗（出现即 STOP 自查）**：「反正已判废了，直接删省事」「trash 里迟早也要清」「顺手把残留 worktree prune 掉」——命中任一=违规征兆，停手报告。

### 铁律 2：禁隐式 --execute
- **禁在 hook/门链/自动流程中替用户执行门② `--execute`**：门②默认 dry-run，`--execute` 只能由收尾步骤或用户显式指令触发（protocol ②）。
- **禁把 `SYNC_CLEANUP_ENFORCE=off` 当默认档**：off 是显式豁免并留痕，不用于"跑不动就关掉"。

**红旗**：「先 execute 完再看报告」「这次先关掉门，后面补」——命中即停手。

### 铁律 3：禁把无声明当干净
- **禁以 `PASS（无声明）` 或"门没报错"宣称无残留**：未登记（无 `changes` 段且无 progress SKIP 行）= `FAIL (cause=no-declaration)`；只有已声明且扫描零命中才可写 `[sync-cleanup] PASS`。
- **禁跳过门①直接写 PASS/OK 结论**（含"文档没改，不用扫"的自我豁免，除协议 ⑦ 的 SKIP 登记路径外）。

**红旗**：「这次没改文档，跳过门①」「门报 FAIL 是误报，手动写 PASS」——命中即停手，按 protocol ④/⑦ 处理。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
