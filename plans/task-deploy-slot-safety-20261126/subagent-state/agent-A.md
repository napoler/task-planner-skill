# agent-A checkpoint — smart-merge-back.sh P0 安全修复

## 结论
- status: done（代码修复+语法检查+本地隔离自测通过；未执行任何 --deploy / 未触碰部署位）
- 是否执行过任何部署命令: **否**（仅 `bash -n` 语法检查与隔离函数自测 harness；未运行 smart-merge-back.sh --deploy，未触碰 ~/.zcode/ ~/.claude/ ~/.config/opencode/ ~/.cursor/）。

## 改动文件
- `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/smart-merge-back.sh`

## 改动清单（函数/位置/行为）

1. **头注释 --deploy / env 文档**（约 L14-L49）
   - 补充 2026-11-26 事故修复说明：slot 身份校验 `[slot-identity]`、cache 根 `TASK_PLANNER_DEPLOY_CACHE_ROOT`（默认 `${HOME}/.cache/task-planner-deploy`）、stage/backup 不落扫描根/git 仓、swap 顺序、post-verify 身份断言。
   - 新增 `TASK_PLANNER_DEPLOY_CACHE_ROOT` 参数文档。

2. **deploy 初始化（约 L389-L440）**
   - 新增 `EXPECTED_SKILL_NAME="$(basename "$DEPLOY_SRC")"` 作为身份校验真源。
   - 新增 `DEPLOY_CACHE_ROOT="${TASK_PLANNER_DEPLOY_CACHE_ROOT:-${HOME:-}/.cache/task-planner-deploy}"`。
   - 新增 `SCAN_ROOTS` 清单（默认 5 个扫描根；`TASK_PLANNER_DEPLOY_SLOTS` 显式注入时把其父目录加入隔离检查，不放宽身份白名单）。

3. **trap/状态数组（约 L447-L486，`cleanup_tmpdirs()`）**
   - 新增 `SLOTBACKUPS`、`SLOTNORMS` 并行数组。
   - `cleanup_tmpdirs`：异常中断时若 slot 缺席且 backup 存在则优先 `mv backup→slot` 恢复；恢复失败保留 backup 供人工核对并 stderr `WARN`；清理残留 stage；不静默删除需保留的 backup。

4. **`assert_cache_root_safe()`（约 L514-L569）**
   - fail-closed `[deploy-cache]`：cache 根无效/=/等于或位于扫描根内/是扫描根祖先→exit 1。
   - git 仓隔离：对 `MAIN_REPO/WT_PATH/SKILL_ROOT` 做路径前缀兜底，再做 `git rev-parse --show-toplevel` 检查；`mkdir -p` 后再 `git -C cache rev-parse --is-inside-work-tree` 拒绝。
   - 通过后规范化写回 `DEPLOY_CACHE_ROOT`。

5. **`slot_identity_ok()`（约 L574-L595）**
   - basename 必须等于 `EXPECTED_SKILL_NAME`，否则 `[slot-identity]` REJECTED。
   - 规范化路径必须精确等于任一 `SCAN_ROOTS/<EXPECTED_SKILL_NAME>`；否则 `[slot-identity]` REJECTED。
   - `--allow-home-slot` 不参与此函数（调用方也不绕过）。

6. **`assert_slot_identity_for_verify()`（约 L597-L612）**
   - post-verify 前断言 basename==期望名 且 actual norm == declared norm；不符输出 `IDENTITY-MISMATCH` 并 return 1。

7. **`slot_cache_key()`（约 L614-L624）**
   - sha256 前16位（sha256sum/shasum fallback；再 fallback 为安全字符转义）用于 cache 内 per-slot 隔离。

8. **`validate_slot()`（约 L654-L709）**
   - 保留原有空串/非绝对/空白glob/规范化/根/.git/guard 语义。
   - **身份校验前置**于 guard 比较：`slot_identity_ok "$norm" "$slot" || return 1`。保证父目录级 slot、祖先、后代、worktree/主仓根等统一报 `[slot-identity]` REJECTED；`--allow-home-slot` 不绕过。

9. **deploy 循环前（约 L711）**
   - 调用 `assert_cache_root_safe`，任何 staging/swap 前完成 cache 根 fail-closed 校验。

10. **legacy 路径（约 L817-L898）**
    - stage/backup 改为 `$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.legacy-{stage,backup}.${slotkey}.$$`，不落扫描根。
    - 注册 `SLOTDIRS/STAGEDIRS/SLOTBACKUPS/SLOTNORMS` 供 trap 恢复。
    - `mv tmp->slot` 失败：恢复 backup；若恢复失败则 stderr 报错并保留 backup，不 `rm -rf`、不 `|| true` 吞错。
    - 部署成功后才删 backup；删失败记 DRIFT 并保留 backup。
    - post-verify 前调用 `assert_slot_identity_for_verify`；两级 `deploy_reconcile` 基准仍为 `DEPLOY_SRC` vs 已校验 slotdir。

11. **F5 staging（约 L900-L938）**
    - stage/backup 落 cache 根：`$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.{stage,backup}.${slotkey}.$$`。
    - stage 失败清理本批 cache stage 残留并整体 exit 1，不进入 swap。

12. **F5 swap（约 L939-L980）**
    - 顺序强制：旧 slot `mv -> backup`（旧技能立即退出扫描根）→ `mv stage -> slot`。
    - 任一步失败尝试恢复 backup；恢复失败保留 backup 供人工核对，不静默删除；禁止无备份 `rm -rf slot`。
    - swap 失败整体 exit 1。

13. **F5 post-verify（约 L981-L1055）**
    - 身份断言先于存在性/diff：`assert_slot_identity_for_verify` 失败输出 `IDENTITY-MISMATCH`，尝试恢复 backup，VERIFY_FAIL。
    - diff 基准明确为 canonical `DEPLOY_SRC` vs 已校验身份后的 slotdir；`diff -r` 失败打印详情并尝试恢复 backup，保留 backup。
    - 全部 PASS 后才删除 backup；删除失败仅 `VERIFY-WARN`，不回滚已验证 slot。
    - 末尾空数组循环加 `[ ${#SLOTDIRS[@]} -gt 0 ] && seq ...` 防护。

## 关键 diff 片段

```diff
+    EXPECTED_SKILL_NAME="$(basename "$DEPLOY_SRC")"
+    DEPLOY_CACHE_ROOT="${TASK_PLANNER_DEPLOY_CACHE_ROOT:-${HOME:-}/.cache/task-planner-deploy}"
+    SCAN_ROOTS=(...5 defaults...)  # + TASK_PLANNER_DEPLOY_SLOTS parents for isolation check only
```

```diff
+    assert_cache_root_safe() {
+      ... reject scan root inside/ancestor/equal ...
+      ... reject MAIN_REPO/WT_PATH/SKILL_ROOT prefix and git toplevel ...
+      mkdir -p "$cache_norm" || exit 1
+      git -C "$cache_norm" rev-parse --is-inside-work-tree && exit 1
+      DEPLOY_CACHE_ROOT="$cache_norm"
+    }
```

```diff
+    slot_identity_ok() {
+      bn=="$EXPECTED_SKILL_NAME" || REJECTED [slot-identity]
+      norm == "<scan_root>/$EXPECTED_SKILL_NAME" for some scan root || REJECTED [slot-identity]
+    }
+    assert_slot_identity_for_verify() { basename+declared norm match || IDENTITY-MISMATCH; }
```

```diff
     validate_slot() {
       ... existing shape/guard checks ...
-      return 0
+      slot_identity_ok "$norm" "$slot" || return 1   # --allow-home-slot 不绕过
+      return 0
     }
+    assert_cache_root_safe
```

```diff
-            stagedir="${slotdir}.stage.$$"
-            rm -rf "$slotdir" ...
-            mv "$stagedir" "$slotdir" ...
+            stagedir="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.stage.${slotkey}.$$"
+            backupdir="$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.backup.${slotkey}.$$"
+            mv "$slotdir" "$backupdir"   # 旧技能立即退出扫描根
+            mv "$stagedir" "$slotdir"    # 失败则恢复 backup, 保留 backup
+            assert_slot_identity_for_verify ... diff -r "$slotdir" "$DEPLOY_SRC" ...
+            # PASS 后才 rm -rf backupdir
```

```diff
-        mv "$slotbak" "$slotdir" 2>/dev/null || true
-        rm -rf "$slotbak" 2>/dev/null
+        if ! mv "$slotbak" "$slotdir" 2>/dev/null; then
+          echo "... backup 保留供人工核对: $slotbak" >&2; DRIFT=1; continue
+        fi
+        rm -rf "$slotbak" 2>/dev/null || true
```

## 验证

| 命令 | 结果 |
|---|---|
| `bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/smart-merge-back.sh` | PASS (exit 0) |
| 隔离函数自测 harness（提取 norm_path..validate_slot + cache/identity 逻辑） | `PASS parent-dir-rejected, PASS correct-slot-accepted, PASS home-zcode-rejected, PASS allow-home-not-bypass-identity, PASS cache-under-scan-root-rejected, PASS cache-under-repo-rejected, PASS cache-ok, ALL_OK` |

隔离自测覆盖的关键断言：
- `validate_slot $HOME/.zcode/skills` → REJECTED 且含 `slot-identity`（父目录级 slot）
- `validate_slot $HOME/.zcode/skills/task-planner` → ACCEPTED
- `validate_slot $HOME/.zcode` → REJECTED
- `ALLOW_HOME_SLOT=1 validate_slot $HOME/.zcode/skills` → 仍 REJECTED 且含 `slot-identity`（不绕过身份校验）
- `TASK_PLANNER_DEPLOY_CACHE_ROOT=$HOME/.zcode/skills/.cache-deploy assert_cache_root_safe` → exit!=0 且 stderr 含 `deploy-cache`
- `TASK_PLANNER_DEPLOY_CACHE_ROOT=/tmp/fake-main/.cache-deploy assert_cache_root_safe` → exit!=0 且 stderr 含 `deploy-cache`
- `TASK_PLANNER_DEPLOY_CACHE_ROOT=/tmp/tp-cache-ok assert_cache_root_safe` → exit 0

## 未完成项 / 风险
- 未运行仓库现有 selftest（用户指令说明 selftest 由另一执行体并行修改；本 agent 只改 smart-merge-back.sh）。
- 未执行 `--deploy` 实机演练（指令禁止）；建议后续由集成测试在临时 HOME/临时 scan roots 下覆盖 F5 staging/swap/post-verify/legacy 四路径。
- `SCAN_ROOTS` 默认含 5 个常见根；`TASK_PLANNER_DEPLOY_SLOTS` 注入的父目录仅用于 cache 隔离检查，不自动成为身份白名单（身份白名单仍要求 `<scan_root>/<EXPECTED_SKILL_NAME>` 精确匹配）。如需支持非默认 scan root 的合法 slot，应显式扩展 SCAN_ROOTS 策略（本次未扩 scope）。
- post-verify diff 失败后恢复 backup 使用 `rm -rf slotdir` 再 `mv backup slotdir`；这是在已确认身份异常/内容异常后的恢复路径，受 backup 存在性保护。若 mv 失败会保留 backup 并报 VERIFY-FAIL。

## 变更边界确认
- 只修改了 `skills/task-planner/scripts/smart-merge-back.sh`。
- 未修改 selftest/AGENTS/CLAUDE/计划 JSON/部署位。
- 未执行任何 `--deploy`。
- 未触碰 `~/.zcode`、`~/.claude`、`~/.config/opencode`、`~/.cursor`。
- 未执行 git checkout/switch/reset/clean。
- 未删除任何备份。

## OE-1 复核修复（2026-11-26 用户裁决对齐）

### 结论
- status: done（仅修改 smart-merge-back.sh；未触碰 selftest/部署位；未执行任何 --deploy）
- 是否执行过任何部署命令: **否**（仅 `bash -n` + grep/python3 模式检查）

### 修复点（行号以当前文件为准）

1. **trap cleanup 回位+备份保留**（`cleanup_tmpdirs()` 约 L455-L493）
   - slot 缺席且 backup 存在时 `mv backup→slot` 成功后，执行 `cp -a "$_sl" "$_sb"` 重建物理备份副本；cp 失败仅 stderr `WARN`，不删除 backup。
   - legacy 单槽位兼容分支同样 `cp -a "$slotdir" "$slotbak"`。
   - 注释注明 2026-11-26 用户裁决“回位+备份保留”“不希望得到任何伤害”。

2. **legacy 恢复路径**（约 L852-L872）
   - `tmp→slot` 失败后 `backup→slot` 恢复成功时，不再 `rm -rf slotbak`；改为 `cp -a "$slotdir" "$slotbak"` 保留物理备份副本，cp 失败仅 WARN。

3. **F5 swap 恢复路径**（约 L964-L983）
   - `stage→slot` 失败后 `backup→slot` 恢复成功时，`cp -a "$slotdir" "$backupdir"` 保留物理备份副本，cp 失败仅 WARN；日志含 `backup 已保留`。

4. **post-verify 身份不符路径**（约 L1001-L1033）
   - 不再先 `rm -rf "$slotdir"`。改为先 `mv slotdir -> quarantine`（`$DEPLOY_CACHE_ROOT/${EXPECTED_SKILL_NAME}.quarantine.${slotkey}.$$.$i`）；quarantine 失败则保持 slot 原位并保留 backup。
   - restore backup 成功后 `cp -a "$slotdir" "$backupdir"` 保留物理备份副本；清理 quarantine。
   - restore 失败则尝试将 quarantine 移回 slot；quarantine 回滚也失败则 stderr 报人工介入路径。全程不静默删 backup。

5. **post-verify diff 失败路径**（约 L1050-L1083）
   - 同上 quarantine+restore+cp -a 保留备份+quarantine 回滚保护；不先 `rm -rf slotdir`。

6. **post-verify slot 缺失路径**（约 L1035-L1049）
   - `backup→slot` 恢复成功后 `cp -a "$slotdir" "$backupdir"` 保留物理备份副本，cp 失败仅 WARN；不清空 `SLOTBACKUPS[i]`（由最终 PASS 清理逻辑处理；该 slot 已 VERIFY_FAIL 不会进入 PASS 删除分支）。

### 验证证据

| 命令 | 结果 |
|---|---|
| `bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/smart-merge-back.sh` | PASS (SYNTAX_OK, exit 0) |
| `python3` 模式检查（quarantine/cp -a preserve/user ruling comment/no rm-rf-before-restore/WARN on cp fail/SYNTAX） | PASS quarantine; PASS cp -a preserve; PASS user ruling comment; PASS no rm -rf slotdir before quarantine in verify; PASS WARN on cp fail; SYNTAX PASS |

关键定位：
- `cp -a` 备份保留: L467,L479,L866,L975,L1020,L1040,L1069
- quarantine: L1009-L1028,L1058-L1077
- 用户裁决注释: L455-L457,L852-L858,L973-L977,L1003-L1007,L1052-L1056

### 边界确认
- 只修改 `skills/task-planner/scripts/smart-merge-back.sh`。
- 未触碰 selftest 文件、未执行任何 `--deploy`、未触碰部署位。
