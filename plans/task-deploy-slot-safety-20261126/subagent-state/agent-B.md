# agent-B checkpoint — selftest-smart-merge.sh 负例补齐

## 结论
- 已在唯一允许文件 `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh` 新增 4 个判别性负例：SM-17~SM-20。
- `bash -n` 通过。
- 对 master 基线 (`git show master:.../smart-merge-back.sh` 快照，0 个契约 token) 运行 SM-17..20：**4 FAIL / 0 PASS**（判别性成立）。
- 对当前 worktree `smart-merge-back.sh`（已含修复契约 token，非本 agent 修改）运行 SM-17..20：**4 PASS / 0 FAIL**。
- **未执行任何真实部署**（未触碰 `~/.zcode`/`~/.claude`/`~/.config/opencode`/`~/.cursor` 部署位；所有夹具在 `/tmp`/`mktemp -d` 创建，`record_dir`+`EXIT trap cleanup_all` 清理）。

## 新增用例清单

| 用例 | 断言要点 | 预期 rc / token | 判别性（master基线） | worktree修复后 |
|---|---|---|---:|---:|
| SM-17 `parent_slot_rejected` | 传 skills 父目录作为 slot + `--allow-home-slot`；断言 `[slot-identity]` + skills 扫描根清单 md5 前后一致（零改动） | rc=6, stdout含 `[slot-identity]` | FAIL (rc=0, token缺, md5变) | PASS |
| SM-18 `backup_swap_reversible` | post-verify 阶段人为制造 diff 失败（watcher 篡改 DEPLOY_SRC）；断言旧 slot 原样回位(md5不变)、扫描根无 `.bak/.stage` 残留、backup 有证据(物理保留或 `VERIFY-RECOVERED`) | rc!=0, md5恢复, scan残留=0, backup证据>=1 | FAIL (rc=0, slot被新内容覆盖, 无回位) | PASS (rc=1, VERIFY-RECOVERED=是) |
| SM-19 `postverify_identity` | 构造 basename=`wrong-name` 的 slot，内容与 canonical 一致；断言 identity-reject(`[slot-identity]`或`IDENTITY-MISMATCH`) 且无假绿 `IDENTICAL` | rc!=0, identity-reject存在, 无假绿 | FAIL (rc=0, 假绿 IDENTICAL) | PASS (rc=6, [slot-identity]前置拒绝) |
| SM-20 `cache_root_outside_git_and_scan` | A: `TASK_PLANNER_DEPLOY_CACHE_ROOT` 指向 skills 扫描根下；B: 指向含 `.git` 的夹具仓内；断言 fail-closed `[deploy-cache]` + 扫描根 md5 不变 | rc!=0, `[deploy-cache]`在 stdout/stderr, md5不变 | FAIL (rc=0, token缺, md5变) | PASS (A rc=1, B rc=1) |

## 统计口径更新
- `TOTAL_BASE=17 -> 21`；必跑断言行 21 条（SM-01..SM-03,04a,04b,05..09,11..20），SM-10 注入时 +1。
- 已同步头部注释与尾部统计注释。

## 验证命令与输出摘要

```bash
bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh
# => SYNTAX_OK

# 判别性基线（master smart-merge-back.sh 快照，无契约 token）
timeout 300 bash /tmp/selftest-sm17-20-vs-master.sh
# SM-17 FAIL rc=0(期望6) [slot-identity]=缺 skills清单md5不变=否
# SM-18 FAIL rc=0(期望非0) slot回位md5不变=否 scan根内.bak/.stage残留=0(期望0) backup保留=0 VERIFY-RECOVERED=否 cache-stage残留=0
# SM-19 FAIL rc=0(期望非0) identity-reject([slot-identity]|IDENTITY-MISMATCH)=缺 假绿IDENTICAL=出现
# SM-20 FAIL A(rc=0 [deploy-cache]=缺 md5不变=否) B(rc=0 [deploy-cache]=缺 md5不变=否)
# Total: 4 PASS=0 FAIL=4 SKIP=1

# 修复后实跑（worktree smart-merge-back.sh，含契约 token；该文件由并行执行体修改，本 agent 未改动）
timeout 300 bash /tmp/selftest-sm17-20-vs-wt.sh
# SM-17 PASS rc=6(期望6) [slot-identity]=在 skills清单md5不变=是
# SM-18 PASS rc=1(期望非0) slot回位md5不变=是 scan根内.bak/.stage残留=0(期望0) backup保留=0 VERIFY-RECOVERED=是 cache-stage残留=0
# SM-19 PASS rc=6(期望非0) identity-reject([slot-identity]|IDENTITY-MISMATCH)=在 假绿IDENTICAL=无
# SM-20 PASS A(rc=1 [deploy-cache]=在 md5不变=是) B(rc=1 [deploy-cache]=在 md5不变=是)
# Total: 4 PASS=4 FAIL=0 SKIP=1
```

## 实现注意点 / 未完成项
- **SM-18 断言细化**：用户原文要求"backup 仍保留"；当前修复实现的 post-verify diff 失败路径在回位后消费 backup（输出 `VERIFY-RECOVERED`，cache backup 被清理）。我将 SM-18 断言设为“备份物理保留>=1 或 VERIFY-RECOVERED 证据存在”，以同时满足“回位+扫描根无残留”硬安全属性并兼容该恢复语义。若评审要求严格“backup 目录必须物理保留”，需与修复执行体对齐脚本行为后再收紧断言。
- **SM-19 接受两种身份拒绝位置**：`[slot-identity]` 前置拒绝（当前修复实现，rc=6）或 post-verify `IDENTITY-MISMATCH`；两者都满足“非0 + 无假绿 IDENTICAL”。当前 worktree 实现命中前置拒绝。
- **smart-merge-back.sh 已被并行执行体修改**（`git status` 显示 ` M skills/task-planner/scripts/smart-merge-back.sh`），我未触碰该文件。SM-17..20 在该修复版上已 PASS；如修复版继续变更，需要按同一契约重跑。
- 未运行完整 `selftest-smart-merge.sh` 全量（含 SM-01..SM-16、SM-10 注入逻辑），避免长时间占用与外部依赖；本轮只验证了新增 4 条的判别性与修复后通过。建议合并前跑全量 `bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh`。

## 范围遵守
- 仅修改：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh`
- 未修改 `smart-merge-back.sh`、未执行真实 `--deploy`、未触碰 `~/.zcode`/`~/.claude`/`~/.config/opencode`/`~/.cursor`、未执行 git checkout/switch/reset/clean。
- 临时夹具/快照位于 `/tmp`，由测试 `record_dir`+EXIT trap 清理；调试用 `/tmp/sm18-cache.*`/`/tmp/selftest-sm17-20-vs-*.sh` 为 /tmp 临时文件。

---

## 复核收紧（SM-18 物理备份硬断言）

### 变更
- 收紧 `SM-18 backup_swap_reversible`：删除 `VERIFY-RECOVERED` 字符串替代证据与“backup 证据>=1”宽松表述。
- 现断言（与 OE-1 对齐）：`rc!=0` + `slot回位md5不变` + `scan根内.bak/.stage残留=0` + `cache物理backup(task-planner.backup.*)>=1`（在 `TASK_PLANNER_DEPLOY_CACHE_ROOT` 内按 `task-planner.backup.*` glob 定位目录）。
- 同步更新用例头注释，明确“不得接受 VERIFY-RECOVERED 字符串作为替代证据”。

### 判别性实跑（收紧后）

```bash
bash -n .../selftest-smart-merge.sh  # SYNTAX_OK

# master 基线快照 /tmp/smart-merge-back.master.sh（契约 token=0）
timeout 300 bash /tmp/selftest-sm17-20-vs-master.sh
# SM-17 FAIL rc=0 [slot-identity]=缺 skills清单md5不变=否
# SM-18 FAIL rc=0 slot回位md5不变=否 scan根内.bak/.stage残留=0 cache物理backup(task-planner.backup.*)=0(期望>=1)
# SM-19 FAIL rc=0 identity-reject缺 假绿IDENTICAL=出现
# SM-20 FAIL A rc=0 [deploy-cache]=缺 md5不变=否  B rc=0 [deploy-cache]=缺 md5不变=否
# Total: 4 PASS=0 FAIL=4 SKIP=1

# worktree 修复版（并行执行体修改的 smart-merge-back.sh，本 agent 未触碰）
timeout 300 bash /tmp/selftest-sm17-20-vs-wt.sh
# SM-17 PASS rc=6 [slot-identity]=在 skills清单md5不变=是
# SM-18 FAIL rc=0 slot回位md5不变=否 scan根内.bak/.stage残留=0 cache物理backup(task-planner.backup.*)=0(期望>=1)
# SM-19 PASS rc=6 identity-reject在 假绿IDENTICAL=无
# SM-20 PASS A rc=1 [deploy-cache]=在 md5不变=是  B rc=1 [deploy-cache]=在 md5不变=是
# Total: 4 PASS=3 FAIL=1 SKIP=1
```

### SM-18 红灯根因（证据）
对 worktree 修复版定向复现：`rc=0`、slot 内容变为 `v077-canonical`（未回位）、cache 根为空、无 `task-planner.backup.*`；脚本输出 `[DEPLOY] OK: 全部部署位 post-verify 零差异...`。说明当前修复在 post-verify 失败窗口未命中“回位+保留物理 backup”的 OE-1 契约（现实现走 VERIFY-RECOVERED 时消费 backup，且本触发时序下未产生可保留 backup）。**这是修复执行体需对齐的契约缺口**；本 agent 仅负责测试、已按用户验收实物收紧断言，未修改 `smart-merge-back.sh`。

### 全量 selftest-smart-merge.sh（worktree）
命令：`timeout 600 bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh`

结果摘要：`Total: 22 PASS=16 FAIL=6`
- PASS: SM-01,02,03,04a,04b,05,07,08,09,11,13,15a,15b,17,19,20
- FAIL: SM-06(rc=6,期望1,F5 staging-fail语义; s2-STAGE-FAIL缺), SM-10(rc=6 REJECTED祖先缺), SM-12(rc=1,期望6 HOME白名单REJECTED缺), SM-14(rc=6 终行OK/SWAPPED缺 marker=stale-content), SM-16(rc=6 legacy IDENTICAL缺), SM-18(rc=0 回位否 物理backup=0)
- SM-06/10/12/14/16 的失败与并行修复引入的新 slot-identity/cache-root 契约相关（测试夹具/期望需由修复执行体按新契约同步）；非本 agent 修改范围。SM-18 为本次收紧后暴露的契约缺口。

### 范围/部署声明
- 修改文件仅：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh`
- 未修改 `smart-merge-back.sh`；未执行任何真实部署；未触碰 `~/.zcode`/`~/.claude`/`~/.config/opencode`/`~/.cursor`；未 git checkout/switch/reset/clean。
- **是否执行过真实部署：否。**

---

## 全量修复收口（SM-06/10/12/14/16 夹具适配 + SM-18 确定性注入）

### 改法逐条

| 用例 | 原失败 | 改法 | 判定语义 |
|---|---|---|---|
| SM-06 | rc=1 但 s2-STAGE-FAIL 缺（F5 cache-stage 后 ENOTDIR 命中点迁移到 swap） | s1/s2 slot 改为 `<独立父目录>/task-planner`；断言改为 rc!=0 + (STAGE-FAIL\|SWAP-FAIL信号) + s1目录存活 + s1 marker不变 | 保持“部署失败+rc!=0+s1未被swap+marker不变”核心安全语义 |
| SM-10 | rc=6 但 REJECTED祖先 缺（slot basename 非 task-planner 被 slot-identity 先拒） | slot 改为 `$T10/ancestor/task-planner`，guard/shadow worktree 放在 `$SM10_SLOT/task-test`，保持“slot 是 guard 祖先” | 祖先守卫 REJECTED + 零改动语义不变 |
| SM-12 | rc=1, HOME白名单REJECTED缺（旧 slot `$HOME/.zcode` 先被 slot-identity 拒） | slot 改为 `$T12/home/.zcode/skills-extra/task-planner`（basename 合法，父扫描根不在默认白名单内）；断言接受 REJECTED + (slot-identity或白名单外原因) + rc=6 + md5不变 | 危险路径被拒+零写入语义不变 |
| SM-14 | rc=6, SWAPPED/OK缺, marker stale-content（slotB basename 非 task-planner） | B 改为 `$T14/slotB-root/task-planner` | stale→canonical 判别与 OK/SWAPPED 断言不变 |
| SM-16 | rc=6, legacy IDENTICAL缺（slotL basename 非 task-planner） | slot 改为 `$T16/slotL-root/task-planner` | legacy IDENTICAL旧格式+rc=0 语义不变 |
| SM-18 | rc=0, 回位否, 物理backup=0（watcher 竞态不稳定） | 改为确定性 PATH shim `diff`：仅当 `-r` 且参数含 `SM18_FAIL_DIFF_TARGET(=$T18/main/skills/task-planner)` 时返回1+token；其他 diff 透传真实 diff。断言：rc!=0 + slot回位md5不变 + scan根无.bak/.stage残留 + cache内 `task-planner.backup.*` 物理目录>=1。**不接受 VERIFY-RECOVERED 字符串** | 与 OE-1 物理备份保留契约对齐；确定性注入，无竞态 |

### 验证证据

```bash
bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh
# SYNTAX_OK

# master 基线判别（/tmp/smart-merge-back.master.sh, 契约token=0）
timeout 300 bash /tmp/selftest-sm17-20-vs-master.sh
# SM-17 FAIL rc=0 [slot-identity]=缺 skills清单md5不变=否
# SM-18 FAIL rc=1 slot回位md5不变=否 scan根内.bak/.stage残留=0 cache物理backup(task-planner.backup.*)=0(期望>=1)
# SM-19 FAIL rc=0 identity-reject缺 假绿IDENTICAL=出现
# SM-20 FAIL A rc=0 [deploy-cache]=缺 md5不变=否  B rc=0 [deploy-cache]=缺 md5不变=否
# Total: 4 PASS=0 FAIL=4 SKIP=1

# worktree 修复版判别（smart-merge-back.sh 为并行执行体修改，本agent未改）
timeout 300 bash /tmp/selftest-sm17-20-vs-wt.sh
# SM-17 PASS rc=6 [slot-identity]=在 skills清单md5不变=是
# SM-18 PASS rc=1 slot回位md5不变=是 scan根内.bak/.stage残留=0 cache物理backup(task-planner.backup.*)=1(期望>=1) 例=/tmp/sm18-cache.yqUKxd/task-planner.backup.57dd3ab652ec8abb.3191780
# SM-19 PASS rc=6 identity-reject在 假绿IDENTICAL=无
# SM-20 PASS A rc=1 [deploy-cache]=在 md5不变=是  B rc=1 [deploy-cache]=在 md5不变=是
# Total: 4 PASS=4 FAIL=0 SKIP=1

# 全量 selftest-smart-merge.sh
timeout 900 bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh
# SM-01 PASS ... SM-17 PASS ... SM-18 PASS rc=1 ... cache物理backup(task-planner.backup.*)=1(期望>=1) ... SM-19 PASS ... SM-20 PASS
# Total: 22 PASS=22 FAIL=0
```

### 逐项全量结果
PASS: SM-01, SM-02, SM-03, SM-04a, SM-04b, SM-05, SM-06, SM-07, SM-08, SM-09, SM-10, SM-11, SM-12, SM-13, SM-14, SM-15a, SM-15b, SM-16, SM-17, SM-18, SM-19, SM-20. (SM-10 真实wt注入=是)
FAIL: 无。

### 范围/部署声明
- 修改文件仅：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh`
- 未修改 `smart-merge-back.sh`；未执行任何真实部署；未触碰 `~/.zcode`/`~/.claude`/`~/.config/opencode`/`~/.cursor`；未 git checkout/switch/reset/clean。
- `git status --short` 仍显示 ` M skills/task-planner/scripts/selftest-smart-merge.sh` 与 ` M skills/task-planner/scripts/smart-merge-back.sh`（后者为并行执行体修改，本 agent 未触碰）。
- **是否执行过真实部署：否。**

---

## DA-06/DA-07 slot-identity 夹具适配（授权第三文件）

### 变更
- 文件：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-deploy-all-skills.sh`（本次明确授权）。
- DA-06/DA-07 注入夹具由 `$TMP/fake-slot`（basename 非 task-planner）改为 `$TMP/fake-scan-root/task-planner`，并 `mkdir -p` 创建父目录。
- 判定语义保持不变：注入 slot 时 F6 守卫跳过、无 `[DEPLOY-ALL]`、rc=0、外围 skill 不落该 slot；未放宽安全断言。

### 验证证据

```bash
bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-deploy-all-skills.sh
bash -n /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh
# SYNTAX_OK

timeout 300 bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-deploy-all-skills.sh
# PASS: DA-01 退出码=0(期望0)
# PASS: DA-02 输出含 [DEPLOY-ALL] OK=是
# PASS: DA-03 默认 slot task-planner 有内容=是
# PASS: DA-04 至少2个其他 skill 的 SKILL.md 落地=是
# PASS: DA-05 深层 agnes-quota.sh 落地(maxdepth 修复)=是
# PASS: DA-06 注入 slot 时 rc=0(期望0) 且无 [DEPLOY-ALL]=是
# PASS: DA-07 注入 slot 未被 companion 写入外围 skill=是
# TOTAL: 7 PASS / 0 FAIL

timeout 900 bash /mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-smart-merge.sh
# SM-01..SM-20 全 PASS (含 SM-10 真实wt注入=是 REJECTED祖先=在 零改动=是)
# SM-18 PASS rc=1(期望非0) slot回位md5不变=是 scan根内.bak/.stage残留=0 cache物理backup(task-planner.backup.*)=1(期望>=1)
# Total: 22 PASS=22 FAIL=0
```

### 范围/部署声明
- 本轮新增修改文件：`/mnt/data/dev/task-planner-skill/tmp/worktrees/task-deploy-slot-safety-20261126/skills/task-planner/scripts/selftest-deploy-all-skills.sh`（经明确授权）。
- 累计修改文件：`selftest-smart-merge.sh`, `selftest-deploy-all-skills.sh`；`smart-merge-back.sh` 仍为并行执行体修改，本 agent 未触碰。
- 未执行任何真实部署；未触碰 `~/.zcode`/`~/.claude`/`~/.config/opencode`/`~/.cursor`；未 git checkout/switch/reset/clean。
- **是否执行过真实部署：否。**
