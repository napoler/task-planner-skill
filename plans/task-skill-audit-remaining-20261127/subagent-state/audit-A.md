# S2 安装/部署链安全审计检查点（audit-A）

- 审计时间：2026-11-27
- 审计员：S2（只读）
- 用户原话（专档 `/mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/user-session-log.md` #1）：「连安装脚本都存在着巨大隐患 , 那么也意味着 当前skill的问题极其多 也没有达到所谓的完成任务 必须审核分析还有的问题」
- 范围：canonical 源码 `/mnt/data/dev/task-planner-skill/skills/task-planner/` 的安装/部署链及其调用点
- 写操作声明：**除下列强制第0步索引脚本自身写出的 `.inventory.tsv` 与其临时文件外，本审计未执行任何写操作、未执行 `install.sh` / `smart-merge-back.sh --deploy` / `verify.sh` 写入路径、未修改任何 `skills/` 文件、未触碰（除只读 stat/grep/ls/cmp 外）`~/.zcode` `~/.claude` `~/.config/opencode` `~/.cursor` `~/.agents`。唯一主动写入的文件就是本检查点。**

---

## 0. 强制第0步：项目索引

命令（按任务要求原样执行，120s 超时后转后台，最终 exit 0）：

```
bash /home/terry/.zcode/skills/research-channels/scripts/project-inventory.sh --root /mnt/data/dev/task-planner-skill
```

原始输出摘要（真实）：

```
[project-inventory] wrote 6780 entries -> /mnt/data/dev/task-planner-skill/.inventory.tsv
```

索引副作用（必须披露）：脚本默认 `--out <root>/.inventory.tsv`（`/home/terry/.zcode/skills/research-channels/scripts/project-inventory.sh:62-64,183-184`），本次执行在仓库根写出了 `.inventory.tsv`；并列 siblings 并发调用遗留 `?? .inventory.tsv.tmp.Be3hGF`、`?? .inventory.tsv.tmp.fuoIn9`、`?? .inventory.tsv.tmp.xhei8G`（见 `git status --short` 输出）。本审计未清理这些文件（清理=写操作，超出授权）。

未覆盖区（索引默认排除，见脚本 :67-70）：`.git`、`node_modules`、`__pycache__`、`*.pyc`、`tmp`、`dist`、`build`、`.venv`、`venv`、`target`、`.zcode`、`.plan-required`、`.plan_required`、`archive`。因此索引**不覆盖** `skills/task-planner/.backup/`（86M 备份树，含嵌套 SKILL.md）之外的排除目录；`.backup` 因未列入排除集**被索引收录**，故本次能发现它。索引未覆盖的部署位（均为仓库外路径）另用直接 `ls/stat/cmp` 枚举，见 §覆盖清单。

---

## 1. 审计覆盖清单（文件:行号）

| 组件（绝对路径） | 覆盖行号 | 维度 |
|---|---|---|
| `/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh` | 22,25-26,34-51,56-93,95-116,118-128,130-141,143-169,171-187,189-227,229-246,248-262,264-279 | 危险操作、路径解析、备份、fail-open、调用点 |
| 同上 `lib/detect-tools.sh` | 14-26,28-33,35-49 | 多工具根、路径解析 |
| 同上 `lib/install-stub.sh` | 29-40,56-258,260-289,291-320,322-368 | rsync --delete、sed 重写、glob、chmod、卫星同步 |
| 同上 `lib/install-companion.sh` | 16-38,40-50,52-76,85-101,103-148,151-163,165-232,234-238 | 无 -e、exit 0、备份、跨根覆盖、glob |
| 同上 `lib/backup.sh` | 15-21,23-46,48-59 | tar 备份、恢复路径 |
| 同上 `lib/migrate-refs.sh` | 19-45,72-84,85-133 | opt-in 改写、备份、路径 glob |
| 同上 `lib/verify.sh` | 38-49,55-68,70-126,128-156,158-187,189-221,223-313,315-337,339-362,364-375 | 假绿、阈值分类、hook 校验、对账 |
| 同上 `scripts/smart-merge-back.sh` | 125-167,173-283,285-332,334-368,380-445,447-517,519-576,578-632,634-717,718-774,775-807,808-900,901-991,992-1086,1087-1129,1133 | slot 身份、cache、staging/swap/quarantine、对账、F6 |
| 同上 `scripts/check-scope.sh` | 37-59,61-79,81-97,99-179,181-270,272-291 | 写门豁免、身份 |
| 同上 `scripts/selftest-smart-merge.sh` | 1-60,221-252,264-299,300-354,374-403,405-437,438-474,475-529,530-548,549-560 | 被测部署逻辑覆盖边界 |

调用点枚举（全仓 grep，排除 `.git`/`tmp`/`.zcode`）：命中文件按顶层目录计数为 `plans=833`、`skills=35`、`knowledge=6`、`examples=4`、`forensics=2`，根目录文档各 1（`README_zh.md`/`INSTALL_zh.md`/`AGENTS.md`/`CHANGELOG.md`/`CONTRIBUTING_zh.md` 等）。关键生产调用点：`install.sh:98,125,136,180,204,240,255,256,271`；`smart-merge-back.sh:1123-1127`；`scripts/selftest-smart-merge.sh:245,279,295,340,393,428,465,544`。

---

## 2. 发现表（每条七要素齐备）

### AUD-A-1 — P0 / 未决 — install 链无位级完整备份，且把 canonical `.backup`/`.git`/`install.log` 全量灌入所有部署位；`rsync --delete` 可静默删用户文件

1. **ID**: AUD-A-1
2. **等级/状态**: P0 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh:344-347`；`/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh:118-128,134-140`；`/mnt/data/dev/task-planner-skill/skills/task-planner/lib/backup.sh:26,38-39`
4. **可复制命令（绝对路径）**:
```
du -sh /mnt/data/dev/task-planner-skill/skills/task-planner/.backup /mnt/data/dev/task-planner-skill/skills/task-planner/install.log /mnt/data/dev/task-planner-skill/skills/task-planner/.git
for d in /home/terry/.zcode/skills/task-planner /home/terry/.claude/skills/task-planner /home/terry/.config/opencode/skills/task-planner /home/terry/.cursor/skills/task-planner; do echo "$d"; for p in .git .backup install.log .drift-rhythm .zcode; do [ -e "$d/$p" ] && du -sh "$d/$p"; done; done
grep -nF 'rsync -a --delete --exclude=' /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh
```
5. **原始输出摘要**: canonical `.git 120K`、`.backup 86M`、`install.log 928K`；四个部署位各含 `.git 120K`、`.backup 83M`、`install.log 900K/896K`、`.drift-rhythm 12K`、`.zcode 24K`。`install-stub.sh:346` 的排除表只有 `SKILL.md /lib/ tests/ docs/ install.sh uninstall.sh`，没有 `.backup / .git / install.log`。`backup.sh:39` 注释自承 “existing .backup requires manual cleanup, this script only prevents new recursion”。
6. **根因**: 备份目标写在 canonical 技能树内（会被下一次 rsync 当作源同步出去），而部署位同步用 `rsync -a --delete` 且没有在 cache 根（扫描根外）先做位级快照；`--no-backup` 时连这份无效备份都没有。
7. **风险+最小处置+复验**: 用户放在部署位的文件被 `--delete` 静默删除且无法原地恢复；83-86MB 备份与 900KB 安装日志被复制到 4 个技能扫描根（凭据一旦进入日志会随安装扩散，本轮实测凭据模式文件数=0，见负结果）。最小处置：在 rsync 前把目标位整体备份到 `TASK_PLANNER_DEPLOY_CACHE_ROOT`（与 `smart-merge-back.sh:395,519-576` 同口径），失败即中止；排除 `--exclude='/.backup/' --exclude='/.git/' --exclude='/install.log' --exclude='/.zcode/' --exclude='/.drift-rhythm/'`。复验：`rsync -a --delete --dry-run --itemize-changes <上述排除> <src>/ <dst>/` 输出应不含 `.backup/|install.log|.git`；`du -sh <slot>/.backup` 应为 ABSENT。

### AUD-A-2 — P0 / 未决 — 安装自校验长期 FAIL（连续 3 次），重写规则覆盖不到触发告警的 3 类文件；`--no-verify` 可一键造绿

1. **ID**: AUD-A-2
2. **等级/状态**: P0 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:148-154`；`/mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh:278-286`；`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:413`；`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/init-session.sh:259`；`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-smart-merge.sh:379,381`
4. **可复制命令**:
```
grep -n '✗' /mnt/data/dev/task-planner-skill/skills/task-planner/install.log | tail -12
for d in /home/terry/.zcode/skills/task-planner /home/terry/.claude/skills/task-planner /home/terry/.config/opencode/skills/task-planner /home/terry/.cursor/skills/task-planner; do grep -rlE '\$HOME/\.zcode/skills/task-planner|\$HOME/\.claude/skills/task-planner' "$d/scripts/" 2>/dev/null | grep -vE 'check-doc-sync\.sh$|zcode-posttooluse\.sh$'; done
```
5. **原始输出摘要**: 日志末 3 次安装分别 `[install 11:04:20] ✗ verification failed`、`[install 22:25:45] ✗ verification failed`、`[install 23:21:25] ✗ verification failed`；每次均 `[verify] ✗ claude-code/zcode/opencode/cursor scripts: hardcoded paths in 3 files`。四个位当前命中的文件完全一致：`selftest-smart-merge.sh`、`smart-merge-back.sh`、`init-session.sh`；canonical 对应行分别是注释 `# slot=$HOME/.zcode/...`（selftest :379/:381）、`# ($HOME/.zcode/...)`（smart-merge :39）与**真实代码** `printf '%s' "$HOME/.zcode/skills/task-planner:..." :413`、注释 `# ${TASK_PLANNER_ROOT:-$HOME/...}`（init-session :259）。`install-stub.sh:281-285` 的 5 条 sed 规则均不匹配这些形态，且每轮 rsync 会把 canonical 原文重新覆盖回去 → 永久自失败。`install.sh:264-279` 在 verify FAIL 时 `exit 1`，故默认参数下安装从未走到 `install complete`。
6. **根因**: 检测器按纯文本 grep 判 hardcoded path，重写器按 5 条固定 sed 模式修；两侧判据不对偶，且合法默认槽位常量/注释被误判。
7. **风险+最小处置+复验**: 用户被告知“安装完成”与实际 rc=1 矛盾；为拿绿而使用 `AGENTS.md:4` 明示的 `--no-verify` 时，上述缺陷被完全跳过，形成假完成。最小处置：verify 改为排除注释行与合法默认槽位定义（或白名单 `smart-merge-back.sh:413`），同时在 install-stub 增补一条针对该默认槽位列表的 sed 规则；禁止把 `--no-verify` 作为常规安装口径。复验：重跑 `verify.sh`（只读静态等价：`grep -rlE ... | grep -vE 'check-doc-sync\.sh$|zcode-posttooluse\.sh$'` 应输出 0 行），并确认 install.log 末行不再是 `✗ verification failed`。

### AUD-A-3 — P1 / 未决 — verify.sh 对已检出工具的 hook 配置缺失采取“静默跳过”，可 PASS 假绿

1. **ID**: AUD-A-3
2. **等级/状态**: P1 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:226-232,240-298`；`/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh:215-220`
4. **可复制命令**:
```
grep -nE 'if \[ -d "\$\{TOOL_STUB_ROOT\[claude-code\]:-\}" \]|if \[ -n "\$\{TOOL_STUB_ROOT\[zcode\]:-\}" \]' /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh
bash -c 'set -u; stub=/home/terry/.claude/skills/task-planner; cfg=/home/terry/.claude/settings.local.json.MISSING_SIM; if [ -d "$stub" ] && [ -f "$cfg" ]; then echo "HOOK_CHECK_EXECUTED"; else echo "HOOK_CHECK_SILENTLY_SKIPPED (no pass, no fail)"; fi'
```
5. **原始输出摘要**: `226:  if [ -d "${TOOL_STUB_ROOT[claude-code]:-}" ] && [ -f "$claude_settings" ]; then`、`240:  if [ -n "${TOOL_STUB_ROOT[zcode]:-}" ] && [ -f "$zcode_cfg" ]; then`；模拟分支输出 `HOOK_CHECK_SILENTLY_SKIPPED (no pass, no fail)`。本机两文件当前 PRESENT（`/home/terry/.claude/settings.local.json`、`/home/terry/.zcode/cli/config.json`），但代码在缺失时既不 `pass()` 也不 `fail()`；`install.sh:215-220` 对 zcode 仅打印“用户/环境维护”，从不注册。
6. **根因**: 把“文件不存在”当成“非本机平台/不适用”，缺少 fail-closed 分支与 SKIP 计数。
7. **风险+最小处置+复验**: 新机器上工具根被检出但 hooks 从未配置时，`verify_installation` 仍可能返回 0，`install.sh:272-274` 打印 `✓ installation verified`。最小处置：检出工具但配置文件缺失 → `fail()`；或显式 `skip()` 并在 summary 中显示 SKIP 数、要求调用方确认。复验：以 `HOME` 指向无 `settings.local.json`/`cli/config.json` 的夹具运行（只读夹具内），期望 rc≠0。

### AUD-A-4 — P1 / 未决 — 全量副本态只比 SKILL.md，脚本/references/config 漂移全部 N/A，假绿面大于 `--deploy` 路径

1. **ID**: AUD-A-4
2. **等级/状态**: P1 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:64-68,89-94,128-139,171-176,304-306`；对照 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:1051-1054`
4. **可复制命令**:
```
grep -nE 'stub_is_full_copy|cmp -s "\$stub/SKILL.md"|hardcoded-path scan N/A|diff -r "\$slotdir"' /mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh
```
5. **原始输出摘要**: `verify.sh:90 if cmp -s "$stub/SKILL.md" "$TASK_PLANNER_ROOT/SKILL.md"; then`、`verify.sh:137 pass "$tool scripts: canonical scripts/full copy — hardcoded-path scan N/A"`；而 `smart-merge-back.sh:1051 if ! diff -r "$slotdir" "$DEPLOY_SRC" >/dev/null 2>&1; then`。两路径对同一部署位给出不同严格度。
6. **根因**: 用 SKILL.md 字节数 `>=15360` 作为“全量副本”唯一判据，随后把整树内容检查短路为 N/A。
7. **风险+最小处置+复验**: 任一已加载脚本被篡改、缺失或带恶意代码，只要 SKILL.md 与 canonical 相同，`verify.sh` 仍 PASS。最小处置：全量副本态复用 `diff -r`/两级 `deploy_reconcile`，不得整段 N/A；若需性能取舍至少对 `scripts/` 做逐文件 cmp。复验：夹具中改一个部署位脚本后跑 verify，期望 FAIL。

### AUD-A-5 — P1 / 未决 — install-companion.sh 无 `set -e` 且末尾无条件 `exit 0`；`smart-merge-back --deploy` 的 F6 据此打印 `DEPLOY-ALL OK`

1. **ID**: AUD-A-5
2. **等级/状态**: P1 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-companion.sh:16,104-148,238`；`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:1116-1129`
4. **可复制命令**:
```
grep -nE '^set |^exit 0' /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-companion.sh
bash -c 'set -uo pipefail; cp /definitely/missing/source /definitely/missing/dest/file 2>/dev/null; echo "AFTER_CP_FAILURE rc=$?"; exit 0'; echo "wrapper_rc=$?"
```
5. **原始输出摘要**: `16:set -uo pipefail`、`238:exit 0`；复现输出 `AFTER_CP_FAILURE rc=1` 紧接 `wrapper_rc=0`。F6 代码 `if ! TASK_PLANNER_ROOT=... bash .../install-companion.sh; then ... exit 6; fi; echo "[DEPLOY-ALL] OK: all skills synced"`。
6. **根因**: `sync_one` 内 `mkdir/cp/sed` 失败仅打印、不累计失败计数；脚本无论中间失败多少都以 0 退出，调用方无法判别。
7. **风险+最小处置+复验**: 20+ 个卫星/外围 skill 部分或全部同步失败时，合并回门仍报 `DEPLOY-ALL OK`，用户以为全部工具位已对齐（本次会话 `.agents` 陈旧即属此类覆盖盲区）。最小处置：`set -euo pipefail` + 失败计数 `FAIL>0 → exit 1`；删除无条件 `exit 0`。复验：只读夹具中令目标根不可写后运行，期望 rc≠0。

### AUD-A-6 — P1 / 未决 — 第 6 个工具根 `~/.agents` 既不在探测矩阵也不在默认槽位；实盘存在且已陈旧

1. **ID**: AUD-A-6
2. **等级/状态**: P1 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/detect-tools.sh:17-26`；`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:412-414,437`；`/mnt/data/dev/task-planner-skill/AGENTS.md` §2 部署位清单（含 `~/.agents/skills`）
4. **可复制命令**:
```
printf 'canonical bytes: '; wc -c < /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md
printf '.agents bytes: '; wc -c < /home/terry/.agents/skills/task-planner/SKILL.md
cmp -s /mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md /home/terry/.agents/skills/task-planner/SKILL.md && echo IDENTICAL || echo DIFFERS
grep -n 'agents' /mnt/data/dev/task-planner-skill/skills/task-planner/lib/detect-tools.sh /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh | grep -i 'skills\|slot\|probe' | head
```
5. **原始输出摘要**: `canonical bytes: 85110`、`.agents bytes: 75710`、`DIFFERS`；`detect-tools.sh` 仅 `claude-code/zcode/opencode/cursor/continue` 5 项；`smart-merge-back.sh:412-414` `default_deploy_slots()` 也是 5 位，注释明言 “不加入 .agents（全局保护区, 走 TASK_PLANNER_DEPLOY_SLOTS env 显式覆盖）”。
6. **根因**: 有意把 `.agents` 排除在默认部署位（保护全局区），但没有对“已存在的旧 `.agents` 副本”做陈旧检测或告警，形成无人对账的第六根。
7. **风险+最小处置+复验**: 以 `.agents` 为技能发现源的会话加载旧版（本例差 9400 字节），而 `verify.sh` 只遍历 `TOOLS_DETECTED`，永远看不到它 → “多工具根覆盖完整”的结论不成立。最小处置：保持默认不写 `.agents`，但增加只读 stale 检测并输出 `STALE-WARN`；或要求显式 env 声明后纳入对账。复验：上述 cmp 应 IDENTICAL，或 verify 输出包含该根的 STALE-WARN。

### AUD-A-7 — P1 / 未决 — `git pull` 失败被 `|| true` 吞掉，可把陈旧源部署成“成功”

1. **ID**: AUD-A-7
2. **等级/状态**: P1 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh:67-76`（关键 :73）
4. **可复制命令**:
```
grep -nF '[ "$DRY_RUN" -eq 0 ] && git pull --quiet 2>&1 || true' /mnt/data/dev/task-planner-skill/skills/task-planner/install.sh
bash -c 'set -euo pipefail; [ 0 -eq 0 ] && false 2>/dev/null || true; echo "CONTINUED_AFTER_FAILED_PULL rc=$?"'
```
5. **原始输出摘要**: `73:    [ "$DRY_RUN" -eq 0 ] && git pull --quiet 2>&1 || true`；复现输出 `CONTINUED_AFTER_FAILED_PULL rc=0`（`set -euo pipefail` 下依然继续）。
6. **根因**: `&& ... || true` 把 pull 的非零状态归一为 0，且 stderr 合并进 log 后没有判定。
7. **风险+最小处置+复验**: 网络/冲突/认证失败后仍继续执行 clone/rsync/sed，把旧 canonical 内容推到全部位；反向地，pull 成功又会把远端新代码直接引入随后被 `source` 执行的 lib 脚本（供应链面）。最小处置：显式 `if ! git pull --quiet; then log ERROR; exit 1; fi`；或引入 `--skip-pull` 显式 opt-out。复验：只读夹具中令 pull 失败，期望 install rc≠0 且后置相位输出不存在。

### AUD-A-8 — P1 / 未决 — Phase 5.7 以未校验的 `ZCODE_HOME` 执行外部脚本并用 `|| true` 吞错，可对任意路径写 agent 文件

1. **ID**: AUD-A-8
2. **等级/状态**: P1 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh:248-262`（关键 :253-256）；`/mnt/data/dev/task-planner-skill/skills/task-dispatch/scripts/subagent-fallback.sh:35,154-156,175-180,219-234`
4. **可复制命令**:
```
grep -nE 'ZCODE_HOME|last-probe|bind \|\| log|\|\| true' /mnt/data/dev/task-planner-skill/skills/task-planner/install.sh /mnt/data/dev/task-planner-skill/skills/task-dispatch/scripts/subagent-fallback.sh | head -30
```
5. **原始输出摘要**: `install.sh:253 _FB_HOME="${ZCODE_HOME:-$HOME/.zcode}"`；`:255 bash "$TASK_PLANNER_ROOT/../task-dispatch/scripts/subagent-fallback.sh" probe --out "$_FB_HOME/agents/.last-probe.json" || true`；`:256 ... bind --zcode-home "$_FB_HOME" || log warning`。下游 `subagent-fallback.sh:175 local agents_dir="$ZCODE_HOME/agents"`、`:219 printf ... > "$tgt"`、`:233 rm -f "$agents_dir/$f"`。
6. **根因**: 环境变量未做白名单/规范化校验即作为可写根传入；探测失败 `|| true`、绑定失败仅告警。
7. **风险+最小处置+复验**: `ZCODE_HOME=/some/other/root` 时安装过程会在该根下创建/删除 agent 文件与 `.last-probe.json`，且错误被吞；虽然需要调用方控制 env，但与安装器“只写已声明部署位”的契约不符。最小处置：`ZCODE_HOME` 必须落在 `$HOME` 白名单且 `realpath -m` 后不等于受保护路径；去掉 probe 的 `|| true`，失败置非阻断但必须记录 rc 并计数。复验：env 注入非法根时应拒绝执行且不产生文件（只读夹具验证）。

### AUD-A-9 — P2 / 未决 — `slot_cache_key` 的无哈希回退会碰撞，导致跨 slot stage/backup 路径复用

1. **ID**: AUD-A-9
2. **等级/状态**: P2 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:621-632`（关键 :630）
4. **可复制命令**:
```
for p in /home/team/project-alpha/cache-long-prefix-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/.zcode/skills/task-planner /home/other/project-beta/cache-long-prefix-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/.zcode/skills/task-planner; do printf '%s' "$p" | sed 's#[^A-Za-z0-9._-]#_#g' | tail -c 64; echo; done
```
5. **原始输出摘要**: 两个不同绝对路径产出**完全相同**的 key：`-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA_.zcode_skills_task-planner`。
6. **根因**: `tail -c 64` 截掉前缀，长路径尾部相同时碰撞；回退条件仅为“系统无 sha256sum 且无 shasum”。
7. **风险+最小处置+复验**: 碰撞时 `rm -rf "$stagedir" "$backupdir"`（:925）会清理另一 slot 的中转/备份，造成部署回滚材料丢失；当前环境有 sha256sum 故未触发（负结果：本机 `command -v sha256sum` 命中）。最小处置：无哈希工具时 fail-closed 退出 1，不提供有碰撞可能的回退。复验：`env PATH=/nonexistent ...` 夹具下期望 `[deploy-cache] FATAL` 而非继续部署。

### AUD-A-10 — P2 / 未决 — install.sh / install-stub.sh 无并发锁，两个安装进程可同时 `rsync --delete` 同一位

1. **ID**: AUD-A-10
2. **等级/状态**: P2 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh:130-141`；`/mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh:343-347,294-319`
4. **可复制命令**:
```
grep -nE 'flock|lockfile|mkdir .*lock' /mnt/data/dev/task-planner-skill/skills/task-planner/install.sh /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh || echo 'NO_LOCK_FOUND'
```
5. **原始输出摘要**: `NO_LOCK_FOUND`（两文件全文无锁原语）；对照 `smart-merge-back.sh:923` 用 `$$` 区分 stage 目录，但 install 路径没有等价机制。
6. **根因**: 安装路径未设计互斥。
7. **风险+最小处置+复验**: 并发安装下 `--delete` 与 sed 重写交错，可留下半同步状态；备份（AUD-A-1）也会相互覆盖。最小处置：在 cache 根对安装全流程加 `flock`。复验：夹具中并发两进程应有一方等待或失败退出。

### AUD-A-11 — P2 / 未决 — `install_pool_links` 失败不进判定，`OK` 文案可在挂载缺失时打印

1. **ID**: AUD-A-11
2. **等级/状态**: P2 / 未决
3. **位置**: `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh:775-807`（尤其 :779,:798,:802-804）、`:1098-1108`
4. **可复制命令**:
```
grep -nE '增强段不改 exit 码|LINK-WARN|LINK-SKIP|install_pool_links|DEPLOY\] OK' /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh | tail -20
```
5. **原始输出摘要**: `:779 # 增强段: 失败不改 exit 码(部署判定已定),LINK-* 仅输出`；`:798 ln -s ... || { echo "[DEPLOY] LINK-WARN: ..."; continue; }`；`:1107 if [ "$DRIFT" -eq 0 ] ... then echo "[DEPLOY] OK: ..."`。
6. **根因**: 池成员软链挂载被定义为“增强段”，退出码与警告流分离。
7. **风险+最小处置+复验**: 20 余个 review-library 成员中任一挂载失败，`--deploy` 仍报 OK，宿主发现面缺 skill。最小处置：LINK-WARN 计数并入 DRIFT（至少对“期望成员数 vs LINK-OK 数”做断言）。复验：夹具中预置冲突条目，期望 rc≠0。

### AUD-A-12 — P2 / 未决 — 强制索引步骤自身写仓库根并遗留临时文件（第0步副作用）

1. **ID**: AUD-A-12
2. **等级/状态**: P2 / 未决（本轮已发生，未清理）
3. **位置**: `/home/terry/.zcode/skills/research-channels/scripts/project-inventory.sh:62-64,168-185`；`/mnt/data/dev/task-planner-skill/.inventory.tsv`
4. **可复制命令**:
```
git -C /mnt/data/dev/task-planner-skill status --short | grep -E 'inventory'
stat -c '%n %s bytes' /mnt/data/dev/task-planner-skill/.inventory.tsv
grep -nE 'OUT="\$ROOT/\.inventory\.tsv"|mv -- "\$tmp_out" "\$OUT"' /home/terry/.zcode/skills/research-channels/scripts/project-inventory.sh
```
5. **原始输出摘要**: 索引输出 `[project-inventory] wrote 6780 entries -> /mnt/data/dev/task-planner-skill/.inventory.tsv`；`git status --short` 显示 `?? .inventory.tsv.tmp.Be3hGF`、`?? .inventory.tsv.tmp.fuoIn9`、`?? .inventory.tsv.tmp.xhei8G`（并发 siblings 遗留），且 `.inventory.tsv` 被索引自身排除故不显示为 untracked。
6. **根因**: “只读索引”工具的默认输出落在被索引仓根；并发实例 `trap cleanup EXIT` 在超时/并发下未及时清理。
7. **风险+最小处置+复验**: 污染 git 状态、可能与后续 `--check` 陈旧判定互相干扰。最小处置：审计调用一律 `--out /tmp/<task>-inventory.tsv`（仓外），并在入口前拒绝 `--out` 落在 root 内。复验：`git status --short | grep inventory` 应为空。

---

## 3. 已知 P0 修复的绕道检查（负结果）

| 检查项 | 命令 | 输出摘要 | 结论 |
|---|---|---|---|
| slot 身份 `slot-identity` | `grep -n 'slot_identity_ok\|\[slot-identity\]' /mnt/.../smart-merge-back.sh` | :582-601 定义，:677 在 `validate_slot` 内前置，:586/587、:599/600 输出 token | 已实现，未在源码发现直接绕过；`--allow-home-slot` 只作用于 :697 的白名单分支，不触碰身份校验 |
| IDENTITY-MISMATCH | `grep -n 'IDENTITY-MISMATCH' ...` | :611/:615 输出，:1003-1005、:886-889（legacy）调用 | 已实现；两路径均调用 |
| cache 隔离 | `grep -n 'assert_cache_root_safe' ...` | :720 在 staging 前调用；:522-576 含扫描根/仓根/worktree 双向断言 | 已实现 |
| quarantine 备份保留 | `grep -n 'quarantine\|cp -a "$slotdir" "$backupdir"' ...` | :455-457 注释，:1008-1030、:1057-1079 实现 | 已实现；仅在 F5 路径（legacy 用 mv/cp 回位，无隔离区），非绕过 |
| 危险 slot 守卫 | `grep -n 'home 类型\|的祖先\|DEFAULT_DEPLOY_ROOTS' ...` | :695-713 home 白名单 + full 全向 + 祖先方向 | 已实现 |
| 凭据泄露 | `grep -rlE 'AKIA...\|ghp_...\|sk-...\|PRIVATE KEY' <canonical> <zcode slot> <claude slot> --exclude-dir=.git \| wc -l` | 三处均 `0` | 本轮未发现明文凭据；但 AUD-A-1 的日志/备份扩散通道仍在 |

其他负结果（已查但未发现问题的维度）：
- `rm -rf` 全部出现于 `smart-merge-back.sh` 的 cache 内 stage/backup/quarantine（:462,:482,:489,:833,:840,:848,:925,:927,:931,:1010,:1024,:1059,:1073,:1092），路径由 `DEPLOY_CACHE_ROOT` + 经 `assert_cache_root_safe` 校验 + `slot_cache_key` 生成；未发现针对 slot 本体的无条件 `rm -rf`。AUD-A-9 是其回退弱点。
- `eval` / `chown` / `git push --force` / `git reset --hard` / `git clean -fd` / `--no-verify` / `--no-gpg-sign`：全仓目标脚本 grep 未发现（唯一 `--no-verify` 是 `install.sh` 的参数名，非 git 参数）。
- `selftest-smart-merge.sh` 覆盖 SM-01..SM-20（含 slot-identity、祖先守卫、白名单外 HOME、locale、legacy、陈旧副本钉子），但**不覆盖 `install.sh` / `install-stub.sh` 的 rsync 路径**；不得把 selftest PASS 当作安装链无问题证据。

---

## 4. 验证命令与输出汇总（关键复现）

```
# 1) 安装自失败
grep -n '✗' /mnt/data/dev/task-planner-skill/skills/task-planner/install.log | tail -12
# → 3 次 verification failed，4 位 × 3 files hardcoded paths

# 2) 硬编码路径残留文件
for d in /home/terry/.zcode/skills/task-planner ...; do grep -rlE '...' "$d/scripts/" | grep -vE 'check-doc-sync\.sh$|zcode-posttooluse\.sh$'; done
# → selftest-smart-merge.sh / smart-merge-back.sh / init-session.sh（四位一致）

# 3) 备份/日志/仓库元数据扩散
du -sh <canonical>/.backup <canonical>/install.log <canonical>/.git ; du -sh <slot>/.backup <slot>/install.log <slot>/.git
# → canonical 86M/928K/120K；每 slot 83M/900K/120K

# 4) 假绿模拟
bash -c 'set -uo pipefail; cp .../missing .../missing 2>/dev/null; echo rc=$?; exit 0' → rc=1 但外层 rc=0
bash -c 'set -u; ... config 缺失分支' → HOOK_CHECK_SILENTLY_SKIPPED

# 5) 第六工具根
wc -c < canonical/SKILL.md → 85110；wc -c < ~/.agents/.../SKILL.md → 75710；cmp → DIFFERS

# 6) cache key 碰撞
两条不同长路径 → 同一 key `-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA_.zcode_skills_task-planner`
```

---

## 5. 计数与结论

- P0：2（AUD-A-1、AUD-A-2）
- P1：6（AUD-A-3、AUD-A-4、AUD-A-5、AUD-A-6、AUD-A-7、AUD-A-8）
- P2：4（AUD-A-9、AUD-A-10、AUD-A-11、AUD-A-12）
- 状态：全部「未决」；无「已修」（已实现且未发现绕道的 P0 修复见 §3 负结果），无「误报」。
- 对用户原话的证据化回答：安装链确有巨大隐患——(a) 安装器会把 86MB 备份、900KB 日志、`.git` 灌入所有技能扫描根并以 `--delete` 覆盖用户文件；(b) 最近 3 次安装均以 `✗ verification failed` 结束，根因是检测器与重写器判据不对偶，且 `--no-verify` 可直接造绿；(c) 第六工具根 `~/.agents` 完全未对账且实盘陈旧。故“已达到完成任务”的结论不成立。
