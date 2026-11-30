# AUD-C · S4 部署位形态与存量对账审计（只读）

- 执行体：executor(C) / General Reviewer 兜底
- 执行日期：2026-11-27
- 任务：task-skill-audit-remaining-20261127 / P2-S4
- 审计对象：canonical 源 `/mnt/data/dev/task-planner-skill/skills/<name>/` vs 五部署位（zcode/claude/opencode/cursor/agents；`.continue` 不存在）
- 纪律：全程只读；未执行 deploy/install/restore/checkout/reset/clean；未覆盖/删除任何文件

## 0. 元信息与写入声明

- **必做第0步已执行**：`bash /home/terry/.zcode/skills/research-channels/scripts/project-inventory.sh --root /mnt/data/dev/task-planner-skill`
  - 原始输出：`[project-inventory] wrote 6783 entries -> /mnt/data/dev/task-planner-skill/.inventory.tsv`
  - 注意：该脚本**自身**写出 `.inventory.tsv`（6783 条），系派发 prompt 第0步要求之动作，非我主动修改被审查产物。
- **本 agent 主动写入仅本文件** `/mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/subagent-state/audit-C.md`。
- **SPEC 必保锚核验（零改动）**：
  - `git -C /mnt/data/dev/task-planner-skill diff --name-only -- AGENTS.md CLAUDE.md` → 输出为空，行数=0 → **成立，本轮零改动**。

## 1. 逐位对账表

| 位 | 绝对路径 | 目录形态 | SKILL.md(bytes/mtime) | git 根 | HEAD / 提交时间 | 与 HEAD 差异 | install.log(mtime) | 残留 .backup |
|---|---|---|---|---|---|---|---|---|
| canonical | `/mnt/data/dev/task-planner-skill/skills/task-planner` | 全量源 28533b45 | 85110 / 11-26 23:20:33 | master | `28533b45` / 11-26 23:20:33 | status 仅 2 处无关 plans 改动 | — | 根目录 17 份（16 子目录）|
| zcode | `/home/terry/.zcode/skills/task-planner` | 全量目录 stub（薄壳frontmatter，非symlink）| 2964 / 11-26 23:20:55 | `/home/terry/.zcode`(main) | `86a1c3c` / 11-26 22:28:53 安全快照 | **SKILL.md diff=0（=HEAD）**；仓内多处 skills 未提交 M | 11-26 23:20:53 | 本目录 16 份 + skills/.backup 8 份 |
| claude | `/home/terry/.claude/skills/task-planner` | 全量目录 stub | 3256 / 11-26 23:20:51 | `/home/terry/.claude`(master) | `6ace7a2` / 11-25 03:22:38 | **SKILL.md diff=16 行**（工作区≠HEAD）；agents/*.md 大量 M | 11-26 23:20:50 | 本目录 16 份 + skills/.backup 8 份 |
| opencode | `/home/terry/.config/opencode/skills/task-planner` | 全量目录 stub | 4502 / 11-26 23:20:59 | `/home/terry/.config/opencode`(main) | `ef068c3` / 11-25 03:22:38 | **SKILL.md diff=40 行**（工作区≠HEAD）；agents/ 大量 D | 11-26 23:20:57 | 本目录 16 份 + skills/.backup 8 份 |
| cursor | `/home/terry/.cursor/skills/task-planner` | 全量目录 stub；**父非 git 仓、内嵌 .git 空仓无 commit** | 4375 / 11-26 23:21:03 | 无 | 无（git 不可用） | 无可验证 git 原样源 | 11-26 23:21:01 | 本目录 17 份 + skills/.backup 8 份 + 残留 `.zcode/workflow-drafts/` |
| agents | `/home/terry/.agents/skills/task-planner` | 全量**旧版**目录（非薄壳）；父非 git 仓 | **75710 / 11-26 11:12:36** | 无（内嵌 .git 空仓）| 无 | 停留旧态，未被 install 管理 | **11-25 03:01:22**（verify 27pass/4fail）| 无 .backup（旧 install 版本）|
| .continue | `/home/terry/.continue/skills` | **不存在** | — | — | — | — | — | — |

**形态判定**：五位均非 symlink（顶层 realdir）；canonical SKILL.md=85110 字节全量，四位部署=2964~4502 字节薄壳（预期 stub 形态，verify 明示 "SKILL.md is thin shell"）；agents 位=75710 字节旧全量，生成链外遗留。

## 2. 重点事实待核——逐条判定（禁止采信记忆，已用命令验证）

### F1「P0 事故后 zcode/claude/opencode 用各自配置仓 git HEAD 原样恢复」→ **部分成立**
- 命令：`for spec in "/home/terry/.zcode|skills/task-planner/SKILL.md" ...; md5sum <workspace> vs git show HEAD:<path>`
- 输出：zcode workspace md5=`66fb1a6b...` == HEAD md5=`66fb1a6b...`，diff=0 → **成立**
- 输出：claude workspace md5=`9ef200fd...` ≠ HEAD md5=`58e6fd24...`，diff=16 行 → 当前不一致
- 输出：opencode workspace md5=`9d74373d...` ≠ HEAD md5=`b839310e...`，diff=40 行 → 当前不一致
- 归因：claude/opencode HEAD 停留 11-25 03:22，工作区 SKILL.md 被 **11-26 23:20:49 二次部署**覆盖未提交；差异源于后续部署，非事故恢复失败。事故当时是否用 HEAD 恢复，git 仅能证明 HEAD 提交存在，无法回溯证明"恢复动作"本身 → **部分成立**。

### F2「cursor 无可验证原样源、保留事故后现状未替代」→ **部分成立（后半不成立）**
- 命令：`git -C /home/terry/.cursor rev-parse --show-toplevel` → `fatal: not a git repository`
- 命令：`git -C /home/terry/.cursor/skills/task-planner log --oneline` → `fatal: your current branch 'master' does not have any commits yet`
- 结论前半**成立**：无 git 原样源、内嵌空仓无 commit 无 remote，无可验证事故前快照。
- 结论后半**不成立**：cursor SKILL.md mtime=11-26 23:21:03、smart-merge-back.sh md5==canonical，说明 cursor **也被 23:20 二次部署覆盖**，并非"保留事故后现状未替代"。

### F3「2026-11-26 21:51 另一并行任务（skill-fix Standard 90）曾再次部署三位」→ **部分成立 / 关键动作证据不足**
- 命令：`stat -c%y /home/terry/.{zcode,claude,...}/skills` → zcode=21:51:13、claude=21:51:12、opencode=21:51:16、cursor=21:51:18（+0800）→ **目录 21:51 变动成立**（四位父 skills 目录）。
- 命令：`grep -c '21:51' install.log` → `0`；`grep -ci 'skillfix\|s90\|lazy' install.log` → `0` → install.log **无 21:51 安装记录、无 skillfix 字样**。
- 命令：`ls /mnt/data/dev/task-planner-skill/plans/task-skillfix-s90-lazy-pointers-20261126/` → `No such file or directory`（源仓已无）；`/home/terry/.zcode/plans/task-skillfix-s90-lazy-pointers-20261126/task_plan.md` mtime=11-26 22:29:45 → zcode 侧存在该并行任务痕迹。
- 备份目录名仅 `*-20261126-222504` 与 `*-20261126-232049`，**无 21:51 备份**。
- 结论：21:51 目录变动与 skillfix-s90 任务存在成立；但"21:51 再次部署三位"缺 install.log/备份直接证据 → **证据不足，不乱归因**。

### F4「安全修复源码 122e5a6e 尚未部署」→ **不成立（已部署到四位）；agents 为例外**
- 命令：`md5sum */task-planner/scripts/smart-merge-back.sh` + `grep -c slot_identity_ok`
- 输出：canonical md5=`7be222649378a295f087a96da84639e3`（slot_identity_ok=2）；zcode/claude/opencode/cursor 四位 md5 **全部相同** `7be22264...`（slot_identity_ok=2，mtime 11-26 23:20:52~23:21:04）→ **四个受管位已部署安全修复**。
- 输出：agents 位 md5=`0683a4b04756b2894b2e382de23241dc`（slot_identity_ok=0，bytes=49885，mtime 11-25 18:07）→ **agents 位无安全修复**。
- 部署来源：`install.log` 行 9525 起 `[install 22:25:04]`、行末 `[install 23:20:49]`（canonical dirty、`skipping git pull`、四点全量 stub install）。122e5a6e commit 时间 11-26 22:04:44，`is-ancestor` rc=0（当前 HEAD 28533b45 已含）→ 23:20 部署带上了安全修复。
- 备注：`detect-tools.sh:18-24` 仅声明 claude-code/zcode/opencode/cursor 四工具，**agents 位从不在部署目标内**。

## 3. 发现表（七要素）

| ID | 等级/状态 | 绝对路径 | 可复制命令 | 原始输出摘要 | 根因 | 风险 + 建议 + 复验命令 |
|---|---|---|---|---|---|---|
| AUD-C-1 | **P1·未决** | `/home/terry/.claude/skills/task-planner/SKILL.md`、`/home/terry/.config/opencode/skills/task-planner/SKILL.md` | `for r in /home/terry/.claude /home/terry/.config/opencode; do diff <(git -C $r show HEAD:skills/task-planner/SKILL.md) $r/skills/task-planner/SKILL.md \| wc -l; done` | claude=16、opencode=40；HEAD 均停 11-25 03:22，工作区 mtime 11-26 23:20 | 23:20 全量部署覆盖工作区但未提交到各自配置仓；恢复基线 HEAD 与现态脱节 | 风险：事故后"用 HEAD 原样恢复"只能回到 11-25 旧态，对账基线失真。建议：提交配置仓部署态或明确 HEAD 非对账真源。复验：重跑上述 diff，预期=0（提交后）|
| AUD-C-2 | **P1·未决** | `/home/terry/.cursor/skills/task-planner/`、`/home/terry/.cursor/` | `git -C /home/terry/.cursor rev-parse --show-toplevel; git -C /home/terry/.cursor/skills/task-planner log --oneline` | `not a git repository` / `does not have any commits yet` | cursor 无配置仓 git、内嵌 .git 空仓，事故覆盖后无原样快照 | 风险：无法证明 cursor 与事故前一致；SKILL.md 已被 23:20 覆盖，连"事故后现状"也不再保留。建议：为 cursor 提供可验证原样源或纳入 git 对账。复验：`diff -rq <原样源> /home/terry/.cursor/skills/task-planner` |
| AUD-C-3 | **P1·未决** | `/home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh`、`SKILL.md` | `md5sum /home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh; grep -c slot_identity_ok ...; stat -c%y .../SKILL.md` | md5=`0683a4b0...`（≠canonical `7be22264...`）、slot_identity_ok=0、SKILL.md=75710 字节 mtime 11-26 11:12、install.log 停 11-25 03:01 | `detect-tools.sh:18-24` 四工具列表不含 agents，agents 位从未进入部署链，停留旧全量形态 | 风险：agents 位（宪法保护区之一）无 slot 身份门安全修复，且形态与其他四位不一致，形成事实上的第五套旧版本。建议：确认 agents 位是否在支持矩阵；若是，纳入部署链；若否，明确标注不受支持。复验：`grep -n 'agents' skills/task-planner/lib/detect-tools.sh`（当前无命中）|
| AUD-C-4 | **P1·未决（交叉引用 S2/A）** | `/home/terry/.zcode/skills/task-planner/install.log:164`、`/home/terry/.agents/skills/task-planner/install.log` | `sed -n '130,164p' /home/terry/.zcode/skills/task-planner/install.log; tail -8 /home/terry/.agents/skills/task-planner/install.log` | 22:29:19 `✗ verification failed` / `22 pass / 4 fail`：claude/zcode/opencode/cursor scripts `hardcoded paths in 1 files`；agents 位 11-25 `27 pass / 4 fail` | 部署脚本 verify 未通过仍标记完成（工具特定脚本含硬编码路径） | 风险：部署位存在假绿完成信号——"完成任务"不可作为无问题证据（呼应 R2）。建议：由 S2/A 定位 install.sh/verify.sh 根因；部署位证据在此留档。复验：`grep -c 'FAILED checks' */install.log` |
| AUD-C-5 | **P2·未决** | canonical `.backup/`、四部署位 `task-planner/.backup/` 与 `skills/.backup/` | `find /mnt/data/dev/task-planner-skill/skills/task-planner/.backup -maxdepth 1 -type d \| wc -l; find /home/terry/.{zcode,claude,.config/opencode,cursor}/skills/task-planner/.backup -maxdepth 1 -type d 2>/dev/null \| wc -l` | canonical 17 份（16 子目录，最早 `*-20261125-075226`）；每位 task-planner/.backup 16~17 份 + skills/.backup 8 份 | install.log 明示 `existing .backup requires manual cleanup, this script only prevents new recursion` —— 已知但无人清理 | 风险：历史快照堆积、可能含旧敏感文件、混淆对账真源。建议：定义保留期与清理 SOP（需另行授权执行）。复验：重跑 find，预期份数下降 |
| AUD-C-6 | **P2·未决** | 四部署位 `task-planner/.git` + agents 位 | `for d in /home/terry/.{zcode,claude,...}/skills/task-planner; do git -C $d log --oneline; done` | 全部 `fatal: your current branch 'master' does not have any commits yet` | install 初始化空 git 仓（install.log 行 4 `initializing new git repo`）但从未 commit | 风险：部署位内嵌 git 不构成版本控制，无法逐位 diff 对账。建议：要么提交部署态快照，要么移除空 .git 避免误判。复验：`git -C <位> log --oneline` 预期有 commit |
| AUD-C-7 | **P2·误报修正（记忆不成立）** | canonical + 四位 `scripts/smart-merge-back.sh` | `md5sum /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh /home/terry/.{zcode,claude,...}/skills/task-planner/scripts/smart-merge-back.sh` | 五者（canonical+四位）md5 全 =`7be22264...`，slot_identity_ok=2 | 23:20:49 部署带上了 122e5a6e（commit 11-26 22:04，为 HEAD 祖先） | "尚未部署"记忆说法被证伪。建议：报告更正口径为"四位已部署、agents 未部署"。复验：`git -C /mnt/data/dev/task-planner-skill merge-base --is-ancestor 122e5a6e HEAD` → rc=0 |
| AUD-C-8 | **P2·未决** | `/home/terry/.cursor/skills/task-planner/.zcode/workflow-drafts/` | `find /home/terry/.cursor/skills/task-planner/.zcode -maxdepth 3` | 残留 `task-planner-技能审查.dwf.ts` + `.gitignore`（9月23日） | cursor 部署位内嵌项目运行态目录，非 skill 包内容 | 风险：部署位混入项目草稿，随 stub install 被复制/删除，形态不纯。建议：确认是否应保留。复验：`find ... -maxdepth 3` |
| AUD-C-9 | **P2·证据不足（不乱归因）** | `/home/terry/.{zcode,claude,opencode,cursor}/skills`（mtime 21:51） | `stat -c%y .../skills; grep -c '21:51\|skillfix\|s90' */install.log` | 目录 mtime 均 11-26 21:51:12~18；install.log 命中=0；备份目录名无 21:51 | 存在 21:51 目录级变动（并行任务痕迹），但无 install 日志/备份佐证"部署三位" | 结论：21:51 变动成立、"再次部署三位"证据不足。建议：查主进程/并行会话 plan 记录确认，不在本审计断言。复验：`grep -rn '21:51' plans/*/progress.md` |

## 4. 未发现问题的位——已查记录（命令 + 输出）

- **canonical 源**：`git -C /mnt/data/dev/task-planner-skill status --short --untracked-files=no` → 仅 2 处 `M plans/task-*/ .compact-recovery.md`（与本审计无关）；`bash -n` / selftest 属 S2/S3 范围，本 agent 未执行。
- **skills/references 与 zcode 一致**：`diff -rq --exclude='.backup' --exclude='.git' canonical/references zcode/references` → 输出为空（diff 行数=0）。
- **scripts 与 zcode 基本一致**：`diff -rq ... canonical/scripts zcode/scripts` → 仅 1 处差异 `zcode-posttooluse.sh`（工具特化预期）。
- **cursor smart-merge-back.sh**：md5==canonical（已在 F4 记录，无漂移）。
- **SPEC 锚**：AGENTS.md/CLAUDE.md diff=0（见 §0）。

## 5. 关键结论与计数

- **P0：0 条**（本 S4 范围未发现阻断级部署位问题；AUD-000 已修 P0 事故由主进程统一登记）
- **P1：4 条**（AUD-C-1 对账基线失真、AUD-C-2 cursor 无原样源、AUD-C-3 agents 位无安全修复、AUD-C-4 部署假绿）
- **P2：5 条**（AUD-C-5 备份残留、AUD-C-6 空 git 仓、AUD-C-7 记忆误报修正、AUD-C-8 cursor 残留草稿、AUD-C-9 证据不足）

**最关键 3 条**：
1. **AUD-C-3（P1）**：`~/.agents/skills/task-planner` 完全在部署链外（detect-tools 四工具不含 agents），smart-merge-back.sh 无 slot 身份门、SKILL.md 停留 11-26 11:12 旧全量版——安全修复存在覆盖盲区。
2. **AUD-C-1（P1）**：claude/opencode 工作区 SKILL.md 与各自配置仓 HEAD 相差 16/40 行且 HEAD 停 11-25，事故恢复基线不可复现、对账口径失真。
3. **AUD-C-4（P1）**：部署位 install.log 明确记录 `22 pass / 4 fail` 且 `✗ verification failed` 仍完成部署——"任务完成/自检绿"是假信号，正印证用户"没达到所谓完成任务"的质疑。

**写入/部署声明**：本 agent 全程只读查询（git status/diff/log、find、stat、readlink、md5、cat 等），**未执行任何写入或部署**；主动写入仅本检查点文件；第0步索引脚本自身写出 `.inventory.tsv`（已声明）。未执行任何 install/deploy/restore/checkout/reset/clean/覆盖/删除。
