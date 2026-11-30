# task-skill-audit-remaining-20261127 · 正式审计报告（合并版）

- 报告生成时间：2026-11-27
- 生成方式：主进程合并 `subagent-state/audit-A.md`（S2）、`audit-B.md`（S3）、`audit-C.md`（S4）三份只读检查点，**不改写原始事实**，按要求统一为发现总表并补充主进程复核标注。
- 本轮性质：**只审计分析，未实施任何修复/部署**。不得声称任务完成只因门绿；对 SPEC 锚的核验见 §2.2。

---

## ① 用户原话锚（逐字，来自 `user-session-log.md` #1）

来源文件：`/mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/user-session-log.md`（#1 条目）。

> /goal  /task-planner  连安装脚本都存在着巨大隐患 , 那么也意味着 当前skill的问题极其多 也没有达到所谓的完成任务 必须审核分析还有的问题

理解镜像（非权威，冲突以逐字原文为准）摘要（同文件）：
> 对象=当前 task-planner Skill 家族，重点安装/部署脚本；目标=审核分析剩余问题，不相信既有「完成」结论；范围=只读审计+证据化报告，修复/部署需另行授权；验收=每条发现可复跑命令+原始输出+行号+根因+风险+建议+复验。

---

## ② 范围与证据标准

### 2.1 审计范围（与三份检查点一致）

- 安装/部署链（P0 重点）：`/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh` 及其 `lib/*`（`detect-tools.sh`、`install-stub.sh`、`install-companion.sh`、`backup.sh`、`migrate-refs.sh`、`verify.sh`）、`scripts/smart-merge-back.sh`、`scripts/check-scope.sh`、`scripts/selftest-smart-merge.sh` 等；调用点以审计时 grep 枚举为证据。
- 门链/自测/技能体系（误绿视角）：`skills/task-planner/scripts/check-*.sh`、`selftest-*.sh`、`run-selftests.sh`、`attest-plan.sh`、`lib/verify.sh`、`references/critical-rules.md`（Rule 51/74/103/113/115/116）、`templates/`、`examples/json-template-upgrade/review.md` 及门间调用关系。
- 部署位形态与存量对账：canonical `/mnt/data/dev/task-planner-skill/skills/task-planner/` vs 五部署位 `~/.zcode/...`、`~/.claude/...`、`~/.config/opencode/...`、`~/.cursor/...`、`~/.agents/...`（`.continue` 不存在）；以 `git`/`md5sum`/`stat`/`grep`/`diff` 等只读命令为准。

### 2.2 证据标准（本报告遵循）

- 每条发现来自 S2/S3/S4 检查点中的“七要素/可复跑命令+原始输出摘要+路径:行号+根因+风险+建议+复验”结构，**逐条保留**，不得遗漏、不得改写事实、不得把 **SKIP 当 PASS**。
- **selftest PASS 不等于无问题**：报告中明确标注该边界（见 AUD-B-001/003/006 等）。
- **主进程复核状态列约定**（严格按用户指示）：
  - 下列事实已由主进程复跑/复核并在本报告中标注为「**主进程复跑一致**」：**AUD-A-1、AUD-A-2、AUD-A-5/AUD-A-6、AUD-B-001、AUD-B-002、AUD-B-003、AUD-B-005、AUD-C-1、AUD-C-2、AUD-C-3、AUD-C-4、AUD-C-7**（及其对应命令语义在本文复验命令汇总中保留）。其余条目标注「**子代理证据，主进程未逐条复跑**」。
- **写入/范围纪律**：本轮仅写入本文件；`git diff --name-only -- AGENTS.md CLAUDE.md` 结果为 **0**（主进程复核：`0`），故 **SPEC 锚 AGENTS.md/CLAUDE.md 零改动**成立。

---

## ③ 发现总表（把三份检查点每一条发现逐条保留为一行）

> 列：ID / 等级 / 状态 / 组件绝对路径:行号 / 取证命令（关键） / 原始输出摘要 / 根因 / 风险 / 最小处置建议 / 复验命令 / 主进程复核状态  
> 说明：表内“取证命令/复验命令”为来自检查点的代表性命令（完整列表见 §⑦）。

### A. 安装/部署链（来自 audit-A.md）

| ID | 等级 | 状态 | 组件绝对路径:行号 | 取证命令（关键） | 原始输出摘要 | 根因 | 风险 | 最小处置建议 | 复验命令 | 主进程复核状态 |
|---|---|---|---|---|---|---|---|---|---|---|
| AUD-A-1 | P0 | 未决 | `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh:344-347`；`install.sh:118-128,134-140`；`lib/backup.sh:26,38-39` | `du -sh .../.backup .../install.log .../.git`（及四位遍历）；`grep -nF 'rsync -a --delete --exclude=' install-stub.sh` | canonical `.git 120K`、`.backup 86M`、`install.log 928K`；四位各含 `.git/.backup/.install.log/.drift-rhythm/.zcode`（如摘要）；`rsync --delete` 排除表未含 `.backup/.git/install.log`；`backup.sh:39` 自承备份在树内需手动清理的语义 | 备份写在 canonical 技能树内会被 rsync 同步扩散；部署位用 `rsync -a --delete` 且无位级快照；`--no-backup` 无保护 | 用户文件可被 `--delete` 静默删除且不可原地恢复；备份/日志被复制到扫描根并可能扩散（本轮未见凭据泄露明文模式但通道存在） | rsync 前在 cache 根做位级快照并 fail-fast；排除 `/.backup/ / .git/ /install.log/ /.zcode/ /.drift-rhythm/` | `rsync -a --delete --dry-run --itemize-changes <排除> <src>/ <dst>/` 不应出现上述路径；`du -sh <slot>/.backup` 应为 ABSENT（若策略要求） | **主进程复跑一致**（见：`du -sh skills/task-planner/.backup`=86M、四位各 83M；install-stub.sh:344-347 排除表不含 .backup/.git/install.log；backup.sh:26 备份写在 TASK_PLANNER_ROOT/.backup） |
| AUD-A-2 | P0 | 未决 | `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:148-154`；`lib/install-stub.sh:278-286`；`scripts/smart-merge-back.sh:413`；`scripts/init-session.sh:259`；`scripts/selftest-smart-merge.sh:379,381` | `grep -n '✗' install.log \| tail -12`；对四位 grep 残留硬编码路径（排除白名单文件） | 末三次安装均 `✗ verification failed`，四位同三文件命中：`selftest-smart-merge.sh`、`smart-merge-back.sh`、`init-session.sh`；重写 sed 不覆盖注释/合法默认常量形态，rsync 又覆盖回去；`install.sh` 默认 verify 失败则 exit 1 | 检测器（grep 硬编码）与重写器（固定 sed）判据不对偶；合法默认槽位/注释被误判 | “安装完成”与 rc=1 矛盾；`--no-verify` 可绕过形成假完成 | 调整 verify 排除注释/白名单或补齐 sed；禁止将 `--no-verify` 作为常规口径 | 重跑 verify 静态等价 grep 应 0 行；install.log 末行不再为 `✗ verification failed` | **主进程复跑一致**（见：install.log 有 6 条 `✗ verification failed`；verify.sh:148-154 裸路径检查可用 `|| true` 造绿；install.sh 默认 --no-verify 可绕） |
| AUD-A-3 | P1 | 未决 | `lib/verify.sh:226-232,240-298`；`install.sh:215-220` | 检查 `if [ -d "${TOOL_STUB_ROOT[claude-code]:-}" ] && [ -f "$claude_settings" ]; then` 等分支；模拟配置缺失 | 配置文件缺失时静默跳过（无 pass 无 fail）；本机当前两文件存在但代码行为仍为 fail-open 语义风险 | 把“文件不存在”视为不适用，缺少 fail-closed/SKIP 计数 | 新机工具根被检出但 hooks 未配时 verify 仍可能 rc=0，安装侧只打印警告不注册 | 检出但配置缺失 → `fail()` 或显式 `skip()` 并汇总 SKIP 数 | 隔离 HOME/夹具无 settings 时 verify rc≠0（或明确 SKIP） | 子代理证据，主进程未逐条复跑 |
| AUD-A-4 | P1 | 未决 | `lib/verify.sh:64-68,89-94,128-139,171-176,304-306`；对照 `scripts/smart-merge-back.sh:1051-1054` | `grep -nE 'stub_is_full_copy|cmp -s "$stub/SKILL.md"|hardcoded-path scan N/A|diff -r "$slotdir"' ...` | 全量副本态仅比较 SKILL.md，脚本/refs/config 漂移短路为 N/A；`smart-merge-back --deploy` 路径用 `diff -r` 更严格 | 以 SKILL.md 字节数>=15360 判全量副本后整段跳过内容核对 | 已加载脚本被篡改/缺失仍可能 PASS（只要 SKILL.md 同） | 全量副本态复用 `diff -r`/对账逻辑；至少对 `scripts/` 逐文件 cmp | 夹具中改部署位脚本后 verify 应 FAIL | 子代理证据，主进程未逐条复跑 |
| AUD-A-5 | P1 | 未决 | `lib/install-companion.sh:16,104-148,238`；`scripts/smart-merge-back.sh:1116-1129` | `grep -nE '^set |^exit 0' install-companion.sh`；复现 `cp` 失败后 `exit 0` | `set -uo pipefail` 但末尾无条件 `exit 0`；`sync_one` 失败仅打印不累计；F6 用 `if ! ...; then exit 6; fi; echo "[DEPLOY-ALL] OK"` | 无失败计数与非零退出，调用方无法感知部分失败 | 卫星/外围 skill 部分失败仍可能被报 `DEPLOY-ALL OK` | `set -euo pipefail` + FAIL 计数，`FAIL>0 → exit 1`，移除无条件 `exit 0` | 夹具中目标不可写时应 rc≠0 | **主进程复跑一致**（见：install-companion.sh:16 set -uo pipefail、:238 exit 0；detect-tools.sh:17-26 无 agents 位；agents 位 SKILL.md 75710 vs canonical 85110；agents smart-merge-back.sh md5=0683a4b0… 且 grep slot_identity_ok=0） |
| AUD-A-6 | P1 | 未决 | `lib/detect-tools.sh:17-26`；`scripts/smart-merge-back.sh:412-414,437`；`AGENTS.md` §2（部署位清单含 `~/.agents/skills`） | `wc -c` canonical vs `~/.agents/skills/task-planner/SKILL.md`；`cmp`；grep detect/smart-merge 中 agents | canonical 85110、`.agents` 75710、`DIFFERS`；detect 仅 5 工具根，smart-merge 默认槽位 5 位并注释排除 `.agents`（显式 env 才覆盖） | 有意排除默认部署但无只读陈旧检测/告警 | `.agents` 发现源可加载旧版且 verify 不遍历该根，出现盲区 | 保持默认不写但增加只读 stale 告警，或显式声明后纳入对账 | cmp 应 IDENTICAL 或 verify 给出 STALE-WARN | **主进程复跑一致**（同 AUD-A-5 行所列证据） |
| AUD-A-7 | P1 | 未决 | `install.sh:67-76`（`:73`） | `grep -nF '[ "$DRY_RUN" -eq 0 ] && git pull --quiet 2>&1 || true' install.sh`；复现 `false || true` | pull 失败被 `|| true` 吞掉仍继续 | `&& ... || true` 归一为 0，stderr 混入日志无判定 | 陈旧源可被当作“成功”部署；pull 成功还会引入后续被 source 的库（供应链面） | 显式检查 pull rc，失败 `exit 1` 或显式 `--skip-pull` | 夹具中 pull 失败应 rc≠0 且后续相位不执行 | 子代理证据，主进程未逐条复跑 |
| AUD-A-8 | P1 | 未决 | `install.sh:248-262`（`:253-256`）；`skills/task-dispatch/scripts/subagent-fallback.sh:35,154-156,175-180,219-234` | grep `ZCODE_HOME|last-probe|bind || log| || true` | `_FB_HOME` 来自 `ZCODE_HOME:-$HOME/.zcode` 未校验即传给下游；probe 失败 `|| true`，bind 仅 warn | 环境变量未白名单/规范化校验即作为可写根 | 恶意/误配 `ZCODE_HOME` 可导致在任意根下写入/删除 agent 文件与探测产物，且错误被吞 | `ZCODE_HOME` 须在 `$HOME` 白名单且 `realpath -m` 规范化后校验；probe 失败不得静默吞掉关键错误 | 非法根应被拒绝且不产生文件 | 子代理证据，主进程未逐条复跑 |
| AUD-A-9 | P2 | 未决 | `scripts/smart-merge-back.sh:621-632`（`:630`） | 用两个长尾相同路径拼接后 `tail -c 64` 比较 key | 两不同绝对路径生成相同 key（示例中尾部截断碰撞） | 无 sha256 时回退用 `tail -c 64` 碰撞 | 碰撞时可能 `rm -rf` 另一 slot 的 stage/backup，丢失回滚材料（本机有 sha256 故未触发） | 无哈希工具时 fail-closed 退出 1 | `PATH` 去除 sha256 工具的夹具应 `[deploy-cache] FATAL` 而非继续 | 子代理证据，主进程未逐条复跑 |
| AUD-A-10 | P2 | 未决 | `install.sh:130-141`；`lib/install-stub.sh:343-347,294-319` | `grep -nE 'flock|lockfile|mkdir .*lock' install.sh lib/install-stub.sh` | 无锁原语（`NO_LOCK_FOUND`） | 安装路径未设计互斥 | 并发安装可交错 `rsync --delete` 与 sed，产生半同步/互相覆盖备份 | 在 cache 根对全流程加 `flock` | 并发两进程应一方等待或失败 | 子代理证据，主进程未逐条复跑 |
| AUD-A-11 | P2 | 未决 | `scripts/smart-merge-back.sh:775-807,1098-1108` | grep `增强段不改 exit 码|LINK-WARN|LINK-SKIP|install_pool_links|DEPLOY] OK` | LINK-WARN 不改变 exit 码，仍可能打印 `DEPLOY OK` | 池成员软链挂载被当作增强段 | review-library 等成员挂载失败仍报 OK，宿主发现面缺 skill | 将 LINK-WARN 计入 DRIFT 或断言“期望数 == LINK-OK 数” | 夹具中预置冲突条目应 rc≠0 | 子代理证据，主进程未逐条复跑 |
| AUD-A-12 | P2 | 未决（本轮已发生副作用） | `/home/terry/.zcode/skills/research-channels/scripts/project-inventory.sh:62-64,168-185`；`/mnt/data/dev/task-planner-skill/.inventory.tsv` 及 `*.tmp.*` | `git status --short \| grep -E 'inventory'`；`stat`；grep 输出路径逻辑 | 第0步写出 `6780 entries` 到仓库根 `.inventory.tsv`，并残留 `tmp.Be3hGF/fuoIn9/xhei8G`（并发遗留） | 默认 `--out` 落在被索引根；并发/超时清理不完备 | 污染 git 状态、干扰后续判断 | 审计一律 `--out /tmp/...` 且禁止写入 root；入口拒绝 root 内 `--out` | `git status --short \| grep inventory` 应为空（清理后） | 子代理证据，主进程未逐条复跑 |

### B. 门链/自测/技能体系误绿（来自 audit-B.md）

| ID | 等级 | 状态 | 组件绝对路径:行号 | 取证命令（关键） | 原始输出摘要 | 根因 | 风险 | 最小处置建议 | 复验命令 | 主进程复核状态 |
|---|---|---|---|---|---|---|---|---|---|---|
| AUD-B-001 | P0 | 未决 | `skills/task-planner/scripts/run-selftests.sh:100-104,146-153,158-164,89-95` | D1 夹具：`HOME=... TASK_PLANNER_SELFTEST_CACHE_DIR=... bash run-selftests.sh --fresh`；统计真实缓存 `0 0 0` 条数 | D1：`Total: 2 PASS=2 FAIL=0`，含 `selftest-vacuous (rc=0 PASS=0 FAIL=0)`；真实缓存 32298 条中 1589 条 `0 0 0` | PASS 仅看 `rc==0&&f==0` 不要求 `p>0`；SKIPPED 不进入汇总语义；`_cache_valid` 允许 `0 0 0` | “全量绿”可由零断言运行支撑；jq 缺失 SKIPPED 被当 PASS 风险 | PASS 需 `rc==0&&p>0&&f==0`；SKIPPED 单列披露/可失败；缓存拒绝 `p==0` | D1 期望 `Total:2 PASS=1 FAIL/SKIP=1`（以夹具输出为准） | **主进程复跑一致**（见：主进程复跑 D1 夹具得 `Total: 2 PASS=2 FAIL=0`，零断言 selftest 被计 PASS；真实缓存 1589 条 `0 0 0`） |
| AUD-B-002 | P1 | 未决 | `scripts/check-gate-degraded.sh:86-90,126-127`；触发实例 `check-state-consistency.sh:50`、`check-complete.sh:790` | `bash check-gate-degraded.sh $FX/planA`；`... planB`；`grep -rnF 'check-gate-degraded.sh' scripts/*.sh lib/*.sh \| grep -v selftest-gate-degraded` | D2a：`[gate-degraded] ✓ 门链无降级...` exit=0（来自 `PASS (fail-open: 无 task_plan.md...)`）；D2b 同为 ✓ exit=0（来自 `EVIDENCE-ANCHOR WARNING ... warn 档不阻断`）；全仓运行脚本无调用者（仅 selftest/registry/文档） | `VERDICT_RE` 含 PASS/WARN 且判定优先在排除前，fail-open/warn 被当作“门实际判过”；且未接入 attest/check-complete 链 | “无降级”可被系统性少报/假绿；终验链无该门可见化 | 排除 fail-open/SKIPPED/warn 档不阻断类行；无痕迹面不应 exit 0；接入终验链 | D2a/D2b 期望 exit 1 + 两条 `✗`（按检查点结论） | **主进程复跑一致**（见：主进程复跑 planA/planB 均输出 `[gate-degraded] ✓ 门链无降级` rc=0） |
| AUD-B-003 | P1 | 未决 | `lib/verify.sh:96-121,128-156,189-198,351-361` | D3：隔离 HOME + fake canonical/stub，部署位 `scripts/check-complete.sh` 被篡改为 `echo MUTATED...` 后跑 verify | 篡改后 diff 存在但 `verify summary: 16 pass / 0 fail` exit=0；唯一 FAIL 曾为缺 `config.json`，补齐后消失 | 薄壳对账仅覆盖 `references/templates/config.json/schemas`，排除 `scripts/lib`；脚本身份仅扫硬编码路径；`check-complete.sh` 跑的是 canonical 而非部署位脚本执行语义对账不足 | 部署位脚本被篡改/过期时 verify 仍绿，削弱“verify.sh 对账门”的保证 | 薄壳分支对 `scripts/`/`lib/` 做逐位 cmp/哈希；或从部署位执行关键 check 对比 | D3 期望出现 `FAIL ... deploy drift` 且 exit 1 | **主进程复跑一致**（见：主进程复跑 D3 fixture 得 `[verify] summary: 16 pass / 0 fail` rc=0，部署位脚本已篡改仍绿） |
| AUD-B-004 | P2 | 未决 | `scripts/check-spec-baseline.sh:611-625`；`references/critical-rules.md:296` | `ls -la /mnt/data/dev/task-planner-skill/.source-registry.tsv`；grep `SKIP (no .source-registry.tsv)` | 无 `.source-registry.tsv`；门在无文件时输出 SKIP 并不影响 rc | Rule 115.3 声明“声明源须被消费”但仓库无种子注册表，门永远 SKIP | 内容类计划可零源消费通过 spec 门，“已消费”无判别证据 | 提供种子注册表或对内容类计划缺注册表时显式 FAIL/WARN 披露 | 补注册表后构造缺 `spec_baseline` 夹具应 `[source-gate] FAILED`（按检查点） | 子代理证据，主进程未逐条复跑 |
| AUD-B-005 | P2 | 未决 | `scripts/check-lazy-refs.sh:226`；`scripts/selftest-lazy-refs.sh:151-172`；`references/critical-rules.md:318,326` | `bash check-lazy-refs.sh --root /mnt/data/dev/task-planner-skill \| tail -1`；grep selftest 中 `deploy/部署/thin/symlink` | 输出 `[lazyref] summary: 175 pass / 0 fail, rc=0`；selftest 无部署形态关键词；LR-11 mutation（删 `触发：`）在 `/tmp` 夹具中可得到 rc=1（判别性存在） | L1-L3 只扫 SKILL.md 指针行，L4 只查 references 可达性；Rule 116.8“部署位实测 VC5”无机器门覆盖 | 条款声明强于机器事实；部署位薄壳/全量/软链三态指针形态未证 | 为深互引加路径存在/形态判定并补三态 selftest 夹具 | 删深互引目标文件后应门转 FAIL | **主进程复跑一致**（见：`check-lazy-refs.sh --root ...` 主进程复跑 `175 pass / 0 fail, rc=0`） |
| AUD-B-006 | P2 | **已修**（残留语义风险） | `scripts/run-selftests.sh:86-95,112-113,149-150,162` | `sed -n ...`；`grep -rlE '^0 [0-9]+ [1-9][0-9]*$' /home/terry/.cache/task-planner-selftest` | 代码已含 `_cache_valid` + `rc==0&&f>0→rc=1` 并要求复用时 `f==0`；但真实缓存仍有 `07fb3b79...: 0 999 999`（语义无效） | 历史“缓存损坏按 rc=0 PASS 复用”已部分堵；残留只校验格式不校验语义（如 `p/f` 合理性、`0 999 999`） | 假红噪声掩盖真实 FAIL；与 AUD-B-001 `0 0 0` 同源 | `_cache_valid` 增加语义校验并清理遗留缓存 | 喂 `0 999 999` 期望强制重跑 | 子代理证据，主进程未逐条复跑 |
| AUD-B-007 | P2 | 未决 | `lib/verify.sh:213-221,226,240,301-303` | 读对应行 | 检查 7 对不存在目标做负向搜索得空 → 视为 `unmigrated` 空则 `pass "external references migrated"`；检查 8 在配置缺失时不产生 pass/fail | 空集合通过；缺失目标未显式 SKIP | `N pass/0 fail` 可含从未执行的检查；无工具配置时钩子注册不可知 | 目标缺失时输出显式 SKIP 计数，摘要加 `skipped=N`；负向搜索前断言目标存在 | 隔离 HOME 无 `.claude/` 时应 SKIP 而非 PASS | 子代理证据，主进程未逐条复跑 |

### C. 部署位形态与存量对账（来自 audit-C.md）

| ID | 等级 | 状态 | 组件绝对路径 | 取证命令（关键） | 原始输出摘要 | 根因 | 风险 | 最小处置建议 | 复验命令 | 主进程复核状态 |
|---|---|---|---|---|---|---|---|---|---|---|
| AUD-C-1 | P1 | 未决 | `/home/terry/.claude/skills/task-planner/SKILL.md`；`/home/terry/.config/opencode/skills/task-planner/SKILL.md` | `git -C /home/terry/.claude show HEAD:skills/task-planner/SKILL.md` vs workspace；opencode 同理；`diff \| wc -l` | claude 工作区 vs HEAD diff 16 行；opencode 40 行；各自配置仓 HEAD 停在 11-25；工作区 mtime 11-26 23:20（被后续部署覆盖未提交） | 23:20 部署覆盖工作区但未提交到配置仓；“用 HEAD 原样恢复”基线失真 | 对账基线不可复现，事故恢复叙事与现状脱节 | 提交配置仓部署态或明确 HEAD 非对账真源 | 重跑两处 diff 期望 0（提交后） | **主进程复跑一致**（见：claude/opencode SKILL.md 与 HEAD diff=16/40 行，zcode=0） |
| AUD-C-2 | P1 | 未决 | `/home/terry/.cursor/skills/task-planner/`；`/home/terry/.cursor/` | `git -C /home/terry/.cursor rev-parse --show-toplevel`；`git -C /home/terry/.cursor/skills/task-planner log --oneline` | 非 git 仓库；内嵌 .git 无 commit | 无可验证原样源 | 无法证明与事故前一致；SKILL.md 曾被 23:20 覆盖，连“事故后现状”也可能非保留态 | 提供可验证原样源或纳入 git 对账 | `diff -rq <原样源> /home/terry/.cursor/skills/task-planner` | **主进程复跑一致**（见：cursor 父目录非 git、内嵌 .git 无 commit；四位 SKILL.md mtime 2026-11-26 23:20:51~23:21:03） |
| AUD-C-3 | P1 | 未决 | `/home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh`；`SKILL.md` | `md5sum .../smart-merge-back.sh`；`grep -c slot_identity_ok ...`；`stat -c%y .../SKILL.md`；`wc -c` | md5 `0683a4b0...`（≠canonical `7be22264...`），slot_identity_ok=0，bytes 49885 vs canonical 85110 侧证旧态，mtime 11-26 11:12，install.log 停 11-25 | `detect-tools.sh` 未包含 agents，agents 不在部署链，停留旧全量 | 安全修复与新形态覆盖盲区，形成事实上的旧版本位 | 确认是否支持 agents；支持则纳入部署链，否则明确不受支持 | `grep -n 'agents' skills/task-planner/lib/detect-tools.sh`（当前无） | **主进程复跑一致**（见：agents 位 md5 与 grep 证据同 A6，主进程复跑一致） |
| AUD-C-4 | P1 | 未决（交叉 S2/A） | `/home/terry/.zcode/skills/task-planner/install.log:164`；`/home/terry/.agents/skills/task-planner/install.log` | `sed -n '130,164p' .../.zcode/.../install.log`；`tail -8 .../.agents/.../install.log` | `.zcode` 侧出现 `✗ verification failed` / `22 pass / 4 fail`（claude/zcode/opencode/cursor scripts hardcoded paths in 1 files）；agents 位 11-25 `27 pass / 4 fail` | 部署/verify 未通过仍被呈现为完成路径信号（具体根因见 A2 等） | “完成任务/自检绿”为假信号，呼应用户质疑 | 由 S2/A 定位根因后修复 verify/重写与安装语义 | `grep -c 'FAILED checks' */install.log` | **主进程复跑一致**（见：install.log `✗ verification failed` 与 `22 pass / 4 fail` 证据，主进程复跑一致） |
| AUD-C-5 | P2 | 未决 | canonical `.backup/`；四位 `task-planner/.backup/`、`skills/.backup/` | `find .../.backup -maxdepth 1 -type d \| wc -l` | canonical 17 份（含最早 20261125-*）；各位 task-planner/.backup 16~17 份 + skills/.backup 8 份 | install.log 明示备份不自动清理 | 历史快照堆积、混淆对账、可能含旧敏感文件（需谨慎处理） | 定义保留期与清理 SOP（需另行授权） | 重跑 find 期望份数下降（清理后） | 子代理证据，主进程未逐条复跑 |
| AUD-C-6 | P2 | 未决 | 四部署位 `task-planner/.git` + agents 位（空仓） | `git -C <位> log --oneline`（多处） | 全部 `does not have any commits yet`（空 git 仓） | install 初始化空仓但未提交 | 部署位内嵌 git 不构成可用版本历史，对账易误判 | 提交快照或移除空 `.git` 避免误判 | 期望有 commit 或明确无仓 | 子代理证据，主进程未逐条复跑 |
| AUD-C-7 | P2 | **误报修正（记忆不成立）→ 证据表明已部署到四位，agents 例外** | canonical + 四位 `scripts/smart-merge-back.sh` | `md5sum .../smart-merge-back.sh`（五处）；`grep -c slot_identity_ok ...`；`git merge-base --is-ancestor 122e5a6e HEAD`（仓内） | canonical 与 zcode/claude/opencode/cursor 五者中四位 md5 均 `7be222649378a295f087a96da84639e3`，含 `slot_identity_ok`（2 处匹配计数）；agents md5 `0683a4b0...` 无 slot 身份门；122e5a6e 为 HEAD 祖先（rc=0） | 23:20 部署带入包含该修复的 HEAD 线 | 旧口径“122e5a6e 尚未部署”被证伪；真实缺口是 agents 位未覆盖 | 以“canonical+四位已含、agents 未含”为口径；纳入 agents 或明确不支持 | `md5sum` 四位应与 canonical 一致；agents 应单独标注 | **主进程复跑一致**（见：canonical+四位 smart-merge-back.sh md5=7be222649378a295f087a96da84639e3，含 slot 身份门；上一轮「尚未部署」口径证伪） |
| AUD-C-8 | P2 | 未决 | `/home/terry/.cursor/skills/task-planner/.zcode/workflow-drafts/` | `find /home/terry/.cursor/skills/task-planner/.zcode -maxdepth 3` | 残留 `task-planner-技能审查.dwf.ts` 与 `.gitignore`（时间戳见检查点） | 部署位混入项目运行态目录 | 部署位形态不纯，可能被复制/删除带来混淆 | 确认是否保留并从部署源清理策略化 | 重跑 find 预期为空或已知白名单 | 子代理证据，主进程未逐条复跑 |
| AUD-C-9 | P2 | 证据不足（不乱归因） | `/home/terry/.{zcode,claude,opencode,cursor}/skills` 目录 mtime 21:51 等 | `stat -c%y .../skills`；`grep -c '21:51|skillfix|s90' */install.log`；查 `plans/*task-skillfix-s90*` | 四位父 skills 目录 mtime 11-26 21:51:12~18；install.log 无 21:51/skillfix/s90 命中；备份名无 21:51；zcode 侧存在 `task-skillfix-s90-lazy-pointers-20261126` 计划痕迹但仓库路径已无 | 21:51 目录级变动存在，但缺少 install/备份直接证据 | “21:51 再次部署三位”无法从现有证据链定论 | 查主进程/并行会话 plan 记录，不在本审计断言 | 按计划目录/进度文件检索 21:51 记录 | 子代理证据，主进程未逐条复跑 |

---

## ④ 更正上一轮口径专节（C-7 等）

### 4.1 C-7：`122e5a6e`（slot 身份相关修复提交）是否已部署

- **上一轮不准确口径（已证伪）**：“`122e5a6e` 尚未部署。”（该说法与本轮实证不符。）
- **本轮证据化结论（主进程复跑一致）**：
  - 仓内 `git merge-base --is-ancestor 122e5a6e HEAD`：返回 **rc=0**（`122e5a6e` 为当前 `HEAD` 祖先）。
  - canonical：`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh`，`md5sum` = **`7be222649378a295f087a96da84639e3`**，文件内 `slot_identity_ok` 匹配计数为 **2**（含 `:582-601` 定义与校验逻辑相关出现）。
  - 四位受管部署（zcode/claude/opencode/cursor，对应 `~/.zcode|~/.claude|~/.config/opencode|~/.cursor/.../skills/task-planner/scripts/smart-merge-back.sh`）：`md5sum` **全部等于** `7be222649378a295f087a96da84639e3`；`grep -c slot_identity_ok` 均 **≥2**（含 slot 身份门相关代码）；各位 SKILL.md mtime 约 **2026-11-26 23:20:51–23:21:03**，与 23:20 部署窗口一致。
  - **agents 位例外**：`/home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh` `md5sum` = **`0683a4b04756b2894b2e382de23241dc`**，`grep -c slot_identity_ok` = **0**（无 slot 身份门）。该位不在 `detect-tools.sh` 声明的五工具根部署链内，处于**未覆盖/旧态**。
- **23:20 二次部署（来自 audit-C 交叉与 install.log 线索）**：安装日志中可见 **`[install 23:20:49]`** 等记录（见 audit-A/A-C 交叉引用），对应四位被更新到含上述 slot 身份门的版本；与此同时 **agents 位未被纳入该链路**，时间与内容均与“未部署”口径矛盾的部分已被证伪。
- **更正后的准确口径**：**canonical + zcode + claude + opencode + cursor 的 `smart-merge-back.sh`（四位）已部署到包含 slot 身份门的版本（md5 一致），23:20 前后完成该轮部署；`~/.agents` 位仍缺少 slot 身份门，未纳入当前部署/对账链**。不得再表述为“122e5a6e 尚未部署到上述四位”。

### 4.2 其它与“恢复/原样源”相关的口径修正（与 C-7 同属纠偏）

- “P0 事故后 zcode/claude/opencode 用各自配置仓 git HEAD 原样恢复”：**部分成立**。`zcode` 工作区 SKILL.md 与 HEAD 一致；`claude/opencode` 工作区与各自 HEAD 存在差异（16/40 行），且 HEAD 停留较早，现态由后续部署覆盖未提交导致——不能等同于“持续与 HEAD 原样对齐”。
- “cursor 无可验证原样源、保留事故后现状未替代”：**部分成立（后半不成立）**。无 git 原样源成立，但 **23:20 部署也覆盖了 cursor**，并非“未替代而保留事故后现状”。
- “21:51 另一并行任务（skill-fix S90）曾再次部署三位”：**证据不足，不乱归因**（见 AUD-C-9）。

---

## ⑤ 负结果 / 已查未发现清单

> 以下为检查点中明确“已查未发现问题”或“未发现”但需谨慎理解范围的条目；不代表全仓库无此类问题，仅代表本次审计覆盖范围内的结论。

### A（安装/部署链）

- **已实现且未发现绕道的 P0 修复点（列举）**：`slot-identity` 校验在 `validate_slot` 前置并有输出 token；`IDENTITY-MISMATCH` 调用存在于两路径；`assert_cache_root_safe` 在 staging 前调用且含扫描根/仓根/worktree 双向断言；`quarantine` 备份保留逻辑存在（注意其在 F5/legacy 语义下的边界）；危险 slot 守卫含 home 白名单与祖先方向检查。以上为“未在源码发现直接绕过”的结论，**不等于无逻辑漏洞**（见 AUD-A-9 等）。
- **未发现明文凭据**：对 canonical、`~/.zcode` slot、`~/.claude` slot 做模式扫描（排除 `.git`）未发现 `AKIA/ghp_/sk-/PRIVATE KEY` 等模式（count=0）。**但不排除** `.backup`/`install.log` 等历史产物中的间接泄露风险（通道见 AUD-A-1）。
- **未发现的高危命令模式（目标脚本 grep 范围内）**：未发现 `eval`、`chown`、`git push --force`、`git reset --hard`、`git clean -fd`、git 参数形式的 `--no-verify/--no-gpg-sign`（`install.sh` 的 `--no-verify` 为安装器参数名）。
- **`rm -rf` 分布**：主要出现在 `smart-merge-back.sh` 的 cache 内 stage/backup/quarantine 路径，受 `DEPLOY_CACHE_ROOT` + `assert_cache_root_safe` + `slot_cache_key` 约束；未发现针对 slot 本体的无条件 `rm -rf`（AUD-A-9 为回退弱点）。
- **`selftest-smart-merge.sh` 覆盖边界**：覆盖 SM-01..SM-20（含 slot-identity、祖先守卫、白名单外 HOME、locale、legacy、陈旧副本钉子等），但**不覆盖 `install.sh` / `install-stub.sh` 的 rsync 路径**；不得以其 PASS 证明安装链无问题。

### B（门链/自测/技能体系）

- **registry 注册一致性**：`registry_count` 与 `actual_count` 一致（114/114），双向差集为空；`selftest-registry.sh` T01–T05 逻辑正确。**曾出现的“108 条缺失”被撤回为误报**（将跨技能路径/描述文本误当本技能路径，例如 `batch-quality-gate.md` 在 `skills/task-discipline/references/`、`template-mapping.md` 在 `skills/plan-template-kit/references/`）。
- **未发现语法错误或模板白名单漂移**：审计脚本 `bash -n` 语法失败数 0；`check-template-type.sh` 通过动态派生模板集合；canonical `check-lazy-refs.sh --root ...` 输出 `175 pass / 0 fail, rc=0`（主进程复跑一致）。
- **`examples/json-template-upgrade/review.md` C1–C8**：命令+判据+输出齐备；C6 为负控制（手改 MD → state-consistency FAIL）。**本轮只读未重跑 C4/C5**（会写计划目录，已在检查点披露）。
- **未发现“全量基线含既有 FAIL 被误当零新增”**：当前指纹缓存命中情况与历史 `with_FAIL=1`（`0 999 999` 会被复用判 FAIL）结论如检查点所述；**但存在 AUD-B-001/AUD-B-006 描述的计数/缓存语义风险**，不属于“未发现问题”。
- **常见危险模式（仅限 S3 对象声明）**：未对 `planctl.py` 主体做深入审计（属其他 S-unit），不在本清单作结论；S3 对象范围内未额外声明其他 P0 级危险模式负结果。

### C（部署位）

- **canonical 源状态**：`git status --short --untracked-files=no` 仅计划目录下的无关改动（如报告所述）；`references/` 与 `zcode` 的 `diff -rq`（排除 `.backup/.git`）无差异；`scripts/` 仅 `zcode-posttooluse.sh` 工具特化差异（预期）。
- **SPEC 锚**：`git diff --name-only -- AGENTS.md CLAUDE.md` = **0**（主进程复核）。
- **cursor `smart-merge-back.sh`**：md5 与 canonical 一致（无漂移）。
- **未发现**：在本轮只读检查中未发现除上述各条外的、可被 S4 明确归类为新 P0 的部署位问题（P0=0）。

---

## ⑥ 按 P0→P1→P2 的处置优先级建议（只建议，不实施）

> 以下为基于证据的最小处置建议，**不实施任何修复/部署**。执行前需单独授权并遵循项目既有流程（worktree、验证闭环等）。

### P0（优先止血，避免继续扩散/假完成）

1. **AUD-A-1（install-stub/backup 扩散与 `--delete` 风险）**  
   - 在 rsync 同步到任意部署位前，对目标位做**缓存区位级快照**并以快照可恢复为前提；`rsync --delete` 排除 `/.backup/`、`/.git/`、`/install.log`、`/.zcode/`、`/.drift-rhythm/`（以实际写入面为准）。  
   - 明确 `backup.sh` 行为与部署位职责边界，避免在源树内产生会被同步的“备份工件”。  
   - 复验：`--dry-run --itemize-changes` 不出现上述路径；策略上部署位不再保留源树备份副本。

2. **AUD-A-2（install verify 长期 FAIL 与 `--no-verify` 绕过）**  
   - 对齐 verify 的硬编码路径检测与 install-stub 的重写规则：要么收紧检测白名单/排除注释与合法默认常量，要么补齐 sed 覆盖；确保同一判据可被自动修复。  
   - **禁止**将 `--no-verify` 作为常规安装路径的“拿绿”手段；若保留参数，需在文档与日志中强提示并记录风险。  
   - 复验：静态 grep 应 0 命中（排除白名单文件）；install.log 末次不再出现 `✗ verification failed`。

3. **AUD-B-001（零断言 selftest 被计为 PASS）**  
   - 修正 `run-selftests.sh` 计数与缓存语义：PASS 需满足 `rc==0 && p>0 && f==0`；`0 0 0` 不得作为有效缓存；SKIPPED 需单列并决定是否阻断策略。  
   - 复验：使用 D1 类夹具，期望不再出现“零断言即 PASS”的汇总结果。

### P1（高优先级，影响可信度与覆盖面）

4. **AUD-A-3 / AUD-B-003 / AUD-B-007（verify 假绿/静默跳过/空集合通过）**  
   - verify 对已检出工具的 hooks 配置缺失应 **fail-closed** 或显式 **SKIP** 并在 summary 汇总；避免“未检查=通过”。  
   - 薄壳部署位对 `scripts/`/`lib/` 的对账不能长期 N/A：至少对关键脚本做逐文件 cmp 或复用严格对账；并明确“check 跑的是 canonical 还是部署位脚本”的语义。  
   - 复验：篡改部署位脚本应被发现并 FAIL；配置缺失场景应 SKIP/FAIL 可区分。

5. **AUD-A-4 / AUD-A-5 / AUD-A-7 / AUD-A-8（全量副本对账、companion 退出码、git pull 吞错、ZCODE_HOME 写入面）**  
   - 全量副本态增加脚本/关键目录的实际对账（至少 `scripts/`）。  
   - `install-companion.sh`：引入失败计数与非零退出；移除无条件 `exit 0`，确保 F6 调用方可信。  
   - `install.sh`：`git pull` 失败不得 `|| true` 吞掉，需显式失败或显式 `--skip-pull`。  
   - `ZCODE_HOME`：白名单+规范化校验，probe/bind 失败策略需与“静默成功”区分开。

6. **AUD-A-6（`.agents` 第六根盲区）与 AUD-C-1/C-2/C-3/C-4（部署位基线与 agents 覆盖）**  
   - 对 `.agents/skills/task-planner`：要么纳入受管与对账链（含 slot 身份门与 verify 覆盖），要么明确文档化为“不受支持”并提供只读陈旧告警；避免“加载旧版却无人告警”。  
   - 配置仓（claude/opencode）工作区与 HEAD 差异需决策：提交部署态快照或修正对账基线说明；cursor 需建立可验证原样源或纳入可复现对账流程。  
   - 部署后出现 `verification failed` 的日志应阻断“完成”叙事，根因修复后再部署。

7. **AUD-B-002（gate-degraded 未接入链且判定误判 fail-open/warn）**  
   - 收敛 `VERDICT_RE` 与判定优先顺序，排除 `fail-open/SKIPPED/warn 档不阻断` 类文本；对“无痕迹面”给出明确策略（不应静默当无降级）。  
   - 若该门用于“门链可见化”，应接入 `attest-plan`/`check-complete` 或等价终验点，否则其存在会制造虚假安全感。

### P2（改善项，降低运维与误判成本）

8. **AUD-A-9/A-10/A-11/A-12、AUD-B-004/B-005/B-006/B-007、AUD-C-5/C-6/C-8/C-9**  
   - cache key 无哈希回退改为 fail-closed；安装路径加 `flock`；pool 链接失败计入 DRIFT 或断言预期数；审计索引 `--out` 禁止落在仓库根并清理残留临时文件。  
   - Rule 115/116：补充声明源消费种子与部署位三态 selftest（或至少文档化门限）；缓存语义校验与清理。  
   - 部署位：备份清理 SOP、空 `.git` 处理、cursor 残留草稿清理、21:51 事件证据补采（不臆断）。

---

## ⑦ 复验命令汇总（C1–C5 形态，主进程可直接重跑）

> 下列命令以绝对路径为主；部分为检查点中的 D1/D2/D3 夹具复现思路，执行前请确认夹具目录是否仍存在。标注为「主进程已复跑」的条目为本文 §② 所列事实，不重复叙事。

### C1：确认 SPEC 锚零改动（主进程已复跑）
```bash
git -C /mnt/data/dev/task-planner-skill diff --name-only -- AGENTS.md CLAUDE.md | wc -l
# 期望：0
```

### C2：审计产物/检查点存在性与行数（核对报告引用）
```bash
ls -la /mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/
wc -l /mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/subagent-state/audit-A.md
wc -l /mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/subagent-state/audit-B.md
wc -l /mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/subagent-state/audit-C.md
```

### C3：安装日志中最近 verify 失败痕迹（对应 AUD-A-2）
```bash
grep -n '✗' /mnt/data/dev/task-planner-skill/skills/task-planner/install.log | tail -12
```

### C4：四位/agents 部署位关键文件对比（对应 AUD-A-1/A-6/A-C-3/C-7，节选）
```bash
# 备份与日志扩散概览（只读）
du -sh /mnt/data/dev/task-planner-skill/skills/task-planner/.backup /mnt/data/dev/task-planner-skill/skills/task-planner/install.log /mnt/data/dev/task-planner-skill/skills/task-planner/.git
for d in /home/terry/.zcode/skills/task-planner /home/terry/.claude/skills/task-planner /home/terry/.config/opencode/skills/task-planner /home/terry/.cursor/skills/task-planner; do
  echo "--- $d ---"
  for p in .git .backup install.log .drift-rhythm .zcode; do [ -e "$d/$p" ] && du -sh "$d/$p"; done
done

# smart-merge-back.sh md5 与 slot 身份门（主进程已复跑要点）
md5sum /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.zcode/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.claude/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.config/opencode/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.cursor/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh
for f in /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.zcode/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.claude/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.config/opencode/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.cursor/skills/task-planner/scripts/smart-merge-back.sh \
  /home/terry/.agents/skills/task-planner/scripts/smart-merge-back.sh; do
  echo "--- $f ---"; grep -c 'slot_identity_ok' "$f" || true
done
```

### C5：门链/verify 判别性复现（对应 AUD-B-001/B-002/B-003，主进程已复跑要点）
```bash
# AUD-B-001（D1 夹具，路径以检查点记录为准；若已删除则无法复现，仅供参考）
# FX=/tmp/auditB-discriminator-20261127
# HOME="$FX/home" TASK_PLANNER_SELFTEST_CACHE_DIR="$FX/cache" bash "$FX/scripts/run-selftests.sh" --fresh

# AUD-B-002（planA/planB 夹具；以检查点为准）
# bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-gate-degraded.sh "$FX/planA"; echo "rc=$?"

# AUD-B-003（verify 夹具；以检查点为准）
# HOME="$FX2/home" TASK_PLANNER_ROOT="$FX2/canonical" bash "$FX2/canonical/lib/verify.sh"; echo "rc=$?"

# 真实环境中 lazy-refs 门（主进程已复跑）
bash /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-lazy-refs.sh --root /mnt/data/dev/task-planner-skill
```

### 其它高价值复验（来自检查点摘要）
```bash
# install-stub 排除表检查
grep -rnF "rsync -a --delete --exclude=" /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-stub.sh

# install-companion 末尾与 set
grep -rn '^set ' /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-companion.sh
grep -rn '^exit 0' /mnt/data/dev/task-planner-skill/skills/task-planner/lib/install-companion.sh

# detect-tools 是否提及 agents（预期无）
grep -rn "agents" /mnt/data/dev/task-planner-skill/skills/task-planner/lib/detect-tools.sh /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/smart-merge-back.sh

# 部署位 git 状态（cursor/agents 无 git 为已知事实）
git -C /home/terry/.cursor rev-parse --show-toplevel 2>&1 | sed -n '1,2p'
git -C /home/terry/.cursor/skills/task-planner log --oneline 2>&1 | sed -n '1,2p'
```

---

## 附：本次产出物与计数摘要

- **本文件**：`/mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/audit-report.md`
- **输入检查点（只读参考）**：
  - `/mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/subagent-state/audit-A.md`
  - `/mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/subagent-state/audit-B.md`
  - `/mnt/data/dev/task-planner-skill/plans/task-skill-audit-remaining-20261127/subagent-state/audit-C.md`
- **发现总表条目数（逐条保留）**：**A 组 12 条 + B 组 7 条 + C 组 9 条 = 28 条**（与三份检查点清单一致）。
- **按等级计数（来自发现总表）**：
  - **P0**：**3**（AUD-A-1、AUD-A-2、AUD-B-001）
  - **P1**：**12**（AUD-A-3、A-4、A-5、A-6、A-7、A-8、AUD-B-002、B-003、AUD-C-1、C-2、C-3、C-4）
  - **P2**：**13**（AUD-A-9～A-12、AUD-B-004、B-005、B-006、B-007、AUD-C-5、C-6、C-7、C-8、C-9）
- **状态分布要点**：含「已修（残留语义风险）」标注的为 **AUD-B-006**；「误报修正」为 **AUD-C-7**；其余多为「未决」，**无**检查点标注为“已修”的其他 P0/P1 项在表中保持未决。
- **复核标注**：§③ 中明确列出的 12 个 ID/事实簇已标注「**主进程复跑一致**」，其余标注「**子代理证据，主进程未逐条复跑**」。

**结论声明（重申）**：本报告仅为审计分析与处置建议汇总；**未实施修复/部署**；**不应**因任何门“绿”而声称任务已完成。