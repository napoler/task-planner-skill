# 系统性问题台账 + 两步走路线图（2026-12-01）

> 审计方式：5 路只读子代理（机制/积压/文档/测试/脚本）+ 1 路 drift-checker + 主进程第一手复验。
> 原始报告：`tmp/audit-20261201/{A-mechanism,B-backlog,C-docs,D-tests,E-scripts,F-drift}.md`
> 用户指令锚：`plans/task-residual-fix-20261201/user-session-log.md` #1（逐字）。
> 结论一句话：**项目的问题不是"缺规则"，而是"规则/门/测试/部署/台账之间没有闭环"——文本强、机器弱；修一处、漏关联；改了源、没生效；做了事、没收口。**

---

## 1. 问题台账（按主题，含止血/深度）

### T1 门禁可信度：假绿 / 静默失败（最伤"系统性"）

| ID | 问题 | 级别 | 第一手证据 | 止血（≤1天，低风险） | 深度（根因级） |
|---|---|---|---|---|---|
| G-01 | `attest-plan.sh` 门链结果缓存固定 `/tmp`，**命中即 `exit 0` 跳过完整门链**；写缓存 `cp ... 2>/dev/null \|\| true` 吞错 | **P0** | `attest-plan.sh:156-170`（复验已读）；`:846` | 缓存迁 `plan-dir/.attest-cache/`，`umask 077`+`mktemp`+拒 symlink/owner 校验；写失败 WARN 不吞 | 缓存文件带 plan hash+gate config hash+版本+生成时间；`--no-cache`；selftest 覆盖污染/权限/跨用户 |
| G-02 | `check-complete.sh` 是终验核心门，但**无 strict mode**，228 处 `2>/dev/null`、60 处 `\|\| true`，权威判定路径可静默降级 | **P0** | 复验：`grep -c` 228 / 60；无 `set -e` | 权威判定路径禁止裸吞错；不可判定→`[gate-degraded]` 并显式 WARN/FAIL | 拆"纯判定器 + I/O 适配层"；rc=2 环境错误 / rc=1 业务失败；核心门缺失 fail-closed |
| G-03 | `verify.sh` 在 **hook 上下文**下会被仓库内未完成计划污染：`39 pass / 1 fail`；无 hook + stdin `/dev/null` 为 `40/0` | **P0** | D-01：`check-complete.sh:271-360` 自动解析；`lib/verify.sh:196-205` | verify check5 显式隔离：`env -u CLAUDE_SESSION_ID -u ZCODE_SESSION_ID ... < /dev/null` | 明确 check-complete 无参语义边界；verify 默认 no-probe/无计划夹具；基线告警"同 commit 两上下文结果不同=不稳定" |
| G-04 | `run-selftests.sh` 缓存指纹只覆盖 `SKILL_ROOT`，**43 个跨 skill selftest 有缓存盲区**，外部依赖变更可被缓存掩盖 | **P1** | D-02：`run-selftests.sh:55-67,171-185` | 发布/基线强制 `--fresh`；跨 skill 自测标 `no-cache` | 指纹纳入 `skills/` 全量状态/依赖图；CI 记录 `reused` 并告警 |
| G-05 | 130 个 selftest 中约 78 个为静态锚型，部分 grep 过宽；`|| true` 全局 1028 处 | **P2** | D-03/E 附录 | 核心门至少 1 正例+1 负例；断言禁短 token/裸 `|| true` | 断言分级 + mutation/负控；核心门专测补齐 |
| G-06 | 核心门缺"同名专门 selftest"：`check-complete` / `check-3file-gate` / `attest-plan` 无专门 smoke | **P2** | D-04 | 各补最小正/负/exit code 契约测试 | 核心门→专门 selftest 覆盖矩阵 |
| G-07 | Rule 111 文本写 P0 BLOCK，运行时 `check-complete.sh:1194` **仅 warn**，无 `exit 1` | **P1** | A-F005 | 交付流程把 `[anti-regress] ⚠` 视为人工阻断信号 | 可配 enforce：净效果未登记/FAIL → exit 1（mini/L0 豁免） |
| G-08 | `check-scope.sh` / `check-delegation.sh` 存在多处 fail-open（无 `plans/` 根、仓外路径、非 git、无活跃计划、owner 缺失、jq 异常） | **P1** | A-F003/F004（行号见报告） | 受管写入必须在含 `plans/` 的 git 根；监控 owner 缺失日志 | fail-open→"宽限+计数+超阈值阻断"；核心门缺失 fail-closed（可配） |
| G-09 | 历史"缓存绕过硬门/假绿"判例存在（auditgate 等），修复有效性未复测 | **P2** | A-F008 | 建立假绿回归 fixture | 把历史 bypass 判例转为负控测试 |

### T2 部署双源漂移："改了源 ≠ 生效"

| ID | 问题 | 级别 | 证据 | 止血 | 深度 |
|---|---|---|---|---|---|
| D-01 | hooks 实际跑**部署位**；`zcode-posttooluse.sh` 源/部署 md5 不同（`OPENCODE_SKILL_ROOT` vs `TASK_PLANNER_ROOT` 回退分叉） | **P1** | A-F001；复验 md5 `e88db38` vs `bf1003a` | 逐位 diff 后从源仓 redeploy，再 `diff -q` 对账 | hooks 注册路径==部署位==源仓 hash 自检纳入 verify |
| D-02 | 5 个部署位 `SKILL.md` 与源仓**全部 DIFF**；`critical-rules.md`/`planctl.py`/`check-complete.sh` 5 位 SAME | **P1（疑似 stub 设计，未判向）** | A-F002 矩阵 | 明确 SKILL.md 权威策略：源仓模板+生成器 vs 各端独立 stub；逐位 `diff -u` 判向 | install/smart-merge 把 stub 生成纳入可验证契约；verify 断言 stub 形态而非盲目 SAME |
| D-03 | `check-doc-sync.sh:307` 硬编码 `$HOME/dev/task-planner` 回退 | **P2** | A-F010 | 受管环境设 `TASK_PLANNER_ROOT` | 统一 root 解析库，禁硬编码 |

### T3 计划生命周期 / 积压："做一半就挂着"

| ID | 问题 | 级别 | 证据 | 止血 | 深度 |
|---|---|---|---|---|---|
| L-01 | 46 项未完成计划：empty-shell 14 / md-only 16 / state-0/0 7 / 真卡点 4 / mixed 2 | **P1** | B：`INDEX.md:175-177`；复验 46 | 建状态对账清单；空壳/被取代标 `superseded`（需裁决） | 空壳自动回收/过期告警；INDEX 与 plan-state 一致性 |
| L-02 | 8 组"修 A 弃 B"：align-preserve（VC 全 pass 但未合并收尾）、deploy 三连补丁栈、goal-unattended（VC-8 fail 搁置）、session-regression（已合并但 18 VC 全 pending）、comet-trust-learning（0 VC/0 phase）、fix-all/project-audit（口头 COMPLETE）等 | **P0/P1** | B：Pair-1..8 | P0 先收口 session-regression（授权+VC 回填）与 goal-unattended（VC-8）；其余按风险排期 | 收口协议原子化：close 同时更新 plan-state/INDEX/todo/worktree |
| L-03 | `todo.json` 3 条 open（Comet backlog），无 `plan_id/ref` 绑定 | **P2** | B：`todo.json`；复验 3 | 绑定到单一 backlog plan 或取消（需裁决） | todo↔plan 强绑定 + 到期提醒 |
| L-04 | `task-residual-fix-20261201` **未登记进 `plans/INDEX.md`** | **P2** | drift 报告；grep 无命中 | `sync-todos.sh --index` 刷新 | INDEX 刷新纳入收口门 |
| L-05 | 需求锚丢失：`user-session-log.md` 原为空模板 | **P1** | 本会话已补 #1 | 新计划强制首条逐字记录 | 计划创建即写 #1 的机器门 |

### T4 文档单一事实源："各入口说法不一"

| ID | 问题 | 级别 | 证据 | 止血 | 深度 |
|---|---|---|---|---|---|
| C-01 | 规则区间多版本并存：AGENTS/README/CLAUDE=1-120（尾注释 1-113），索引/SKILL=1-121 | **P1** | 复验：`AGENTS.md:61,100`、`README_zh.md:153,246`、`CLAUDE.md:35` vs `critical-rules.md:1`、`SKILL.md:49,50,79` | 统一为 1-121，删矛盾尾注 | 规则纪元 machine-readable manifest + selftest |
| C-02 | `critical-rules.md:4` 指向的 `skills/task-planner/critical-rules.full.md` **不存在** | **P1** | 复验：`ls` 不存在 | 删除指针或恢复生成并纳入发布 | 文档引用存在性 selftest |
| C-03 | 1-121 中缺编号 77/78/79/107/114 的正文标题；"25 核心+96 卫星"总账与实体不符 | **P1** | C-002/C-009 | 建 Rule 覆盖清单，标记核心/卫星/废弃/迁移 | Rule→文件映射 + 缺口/重复 selftest |
| C-04 | 计数漂移：`planctl 18 子命令`（实测 31）、技能"20余/28"（实测 22）、part 区间描述旧 | **P2** | C-006/C-007/C-003 | 改为"以 `--help`/实体为准"或去硬编码 | 计数自动抽取 + CI 断言 |
| C-05 | SKILL References 表混用裸文件名/相对路径；frontmatter 字段完整性无 schema | **P3** | C-005/C-008 | 表头声明"裸名默认 references/" | 路径解析校验 + frontmatter schema |

### T5 脚本健壮性 / 可移植 / 破坏性

| ID | 问题 | 级别 | 证据 | 止血 | 深度 |
|---|---|---|---|---|---|
| S-01 | `smart-merge-back.sh` 多路径 `rm -rf`/`mv`/`cp -rL`，SIGKILL/部分失败依赖人工 | **P1** | E-003 | 所有 `rm -rf` 加白名单断言（非空/非 `/`/非仓库根）；失败默认保留 backup | 部署状态 manifest + 幂等 resume/rollback，统一状态机 |
| S-02 | `install.sh` 非 dry-run 默认；`cd` 无守卫；`git pull ... \|\| true` | **P1** | 复验 `install.sh:73` | 默认 dry-run，`--apply` 才写；`cd \|\| exit`；pull 失败 WARN | 机器可读安装计划 + 写操作受限 helper |
| S-03 | `uninstall.sh:36` `eval "$*"` 执行拼接命令 | **P1** | 复验 | 改数组传参 `run_cmd "$@"`；删除用 `rm -rf -- "$path"` | 生产路径禁 eval + shellcheck CI |
| S-04 | 关键门/部署脚本缺 strict mode（`check-complete`/`attest-plan` 无 `-e`；`smart-merge-back` 无 `-e/pipefail`） | **P2** | E-008 | 核心门优先补 strict；容错处显式记录 | gate/installer 必须 strict；探测脚本局部关闭并写理由 |
| S-05 | GNU `sed -i`/`stat -c`/`readlink -f`/`date -d` 多，BSD/macOS 失败 | **P2** | E-006/E-013 | 封装 `sed_i/stat_mtime/readlink_f/date_parse` | 核心逻辑迁 Python 或平台声明 + macOS smoke |
| S-06 | `migrate-refs.sh` 实际改写用户全局文件（有备份+opt-in，正向） | **P2** | E-005 | 保持默认 dry-run；打印 diff | 结构化 patch + 回滚命令 |

---

## 2. 系统性根因（跨主题）

| 根因 | 说明 | 覆盖 |
|---|---|---|
| R-1 **门"防多做"不"防漏做"** | check-scope 拦越界，但不校验"关联面是否漏改"；Rule 118 强化了"不越界"，反而给"放弃关联项"提供了合规外衣 | G-08、L-02 |
| R-2 **文本强 / 机器弱** | 规则写 P0 BLOCK，运行时 warn/静态锚（Rule 111/121） | G-07、G-05 |
| R-3 **门假绿** | 缓存命中即 exit、`2>/dev/null || true` 吞错、verify 上下文污染 | G-01/G-02/G-03/G-04 |
| R-4 **源/部署双源** | 改源仓不等于生效；hook 跑部署位；stub 无权威策略 | T2 |
| R-5 **收口不原子** | 完成判定/plan-state/verification/INDEX/worktree/合并 各自为政 | T3 RC-1~7 |
| R-6 **需求锚缺位** | user-session-log 空模板 → 原始诉求丢失 → 后续按转译漂移 | L-05 |
| R-7 **文档多事实源** | 规则纪元/计数/引用各写各的 | T4 |

---

## 3. 两步走路线图

### Stage 1 — 止血（目标：先停止"假绿/漂移/继续堆积"，1-2 天，低风险可逆）

1. **需求锚**：`user-session-log` 逐字记录（已完成 #1）；关键在途计划补原话。
2. **部署对账**：`zcode-posttooluse.sh` 逐位 diff→redeploy；5 位 `SKILL.md` 判向（定 stub 权威策略）。
3. **verify 假红**：check5 隔离 env/stdin（或 `--no-probe`）。
4. **attest 缓存**：迁 plan-dir 私有目录 + 权限/owner 校验 + 写失败 WARN。
5. **check-complete 去静默**：权威路径禁裸 `|| true`，不可判定→`[gate-degraded]`。
6. **文档止血**：规则区间统一 1-121；修 `critical-rules.full.md` 指针；planctl 18→31；技能计数。
7. **积压止血**：46 项建对账清单；空壳/被取代标 `superseded`（需裁决）；INDEX 补登本计划。

### Stage 2 — 深度（系统性，拆 5 个独立会话并行）

| 轨道 | 目标 | 关键交付 | 验收 |
|---|---|---|---|
| S2-A 门禁可信度 | 门不再假绿 | check-complete 纯判定器+错误分级；attest cache 签名/版本/--no-cache；核心门专测 | 正/负/mutation 全绿；同 commit 两上下文结果一致 |
| S2-B 计划生命周期 | 收口原子化 | close 命令同步 plan-state/INDEX/todo/worktree；superseded 终态；空壳回收；一致性门 | 46 项全部有明确终态；INDEX==plan-state |
| S2-C 部署单一源 | 改了必生效 | stub 生成契约；五部署位 hash 自检；hooks 身份校验 | 源/部署 diff=0 或显式 stub 差异；verify 40/0 |
| S2-D 文档单一源 | 说法一致 | Rule 纪元 manifest；引用存在性 selftest；计数自动抽取 | 0 悬空引用；计数与实体一致 |
| S2-E 脚本健壮性 | 不破坏/可移植 | strict 分级；去 eval；sed/stat 封装；部署路径白名单 | shellcheck 门；macOS smoke；部署模拟测试 |

> 两段式关系：Stage-1 只做"低风险、可回滚、不改变语义"的阻断；Stage-2 才动门控逻辑/生命周期/单一源。**Stage-1 的每一项都必须在 Stage-2 有对应根因消除项，否则又是拆东墙补西墙。**

---

## 4. 拆分会话分工（CreateSession / worktree 并行）

| 会话 | task-id | 输入 | 边界 |
|---|---|---|---|
| A | `task-gate-trust-20261201` | 本文件 §T1 + A/E/D 报告 | `skills/task-planner/scripts/{attest-plan,check-complete,run-selftests}.sh` + selftest |
| B | `task-plan-lifecycle-20261201` | 本文件 §T3 + B 报告 | `planctl.py`/`sync-todos.sh`/INDEX/todo + 46 项处置 |
| C | `task-deploy-single-source-20261201` | 本文件 §T2 + A 报告 | `install*.sh`/`smart-merge-back.sh`/verify + 部署位 |
| D | `task-doc-single-source-20261201` | 本文件 §T4 + C 报告 | AGENTS/README/CLAUDE/critical-rules/SKILL 引用 |
| E | `task-script-hardening-20261201` | 本文件 §T5 + E 报告 | 236 脚本健壮性/可移植/破坏性 |

主进程只做：收敛台账、裁决、验收；不并行改同一文件；每个会话独立 worktree `tmp/worktrees/<task-id>` + 独立 plan 目录 + `subagent-state/` 检查点。

---

## 5. 需用户裁决（G1/G4 门）

1. **是否授权修改 `skills/**` 生产文件**（Stage-1 立即 / Stage-2 深度）？按 §六 保护区需显式授权。
2. **46 项积压处置**：批量标 `superseded`/`closed`（推荐）还是逐项裁决？废弃候选需确认业务价值。
3. **Comet 3 条 todo**：继续蒸馏 / 取消 / 转入 backlog plan？
4. **拆分会话**：5 轨并行（推荐，独立 worktree）还是先串行跑 Stage-1？

---

## 6. 证据索引

- `tmp/audit-20261201/A-mechanism.md`（F-001..F-010，规则 111/118-121 落地判定，部署矩阵）
- `tmp/audit-20261201/B-backlog.md`（46 项年龄表、15 项实读、8 组配对、RC-1~7、清理策略）
- `tmp/audit-20261201/C-docs.md`（C-001..C-009，规则区间/缺口/引用/计数）
- `tmp/audit-20261201/D-tests.md`（D-01..D-05，verify 39/1、缓存盲区、断言质量、基线方案）
- `tmp/audit-20261201/E-scripts.md`（E-001..E-016，假绿/静默/破坏性/可移植）
- `tmp/audit-20261201/F-drift.md`（新指令 vs R1-R7：DRIFT，需追加 R8）
- `plans/task-residual-fix-20261201/user-session-log.md` #1（用户原话锚）

---

## 7. Stage-1 止血执行结果（2026-12-01，worktree `wt/task-stage1-stopgap-20261201` @ 7e7c3135 + 本分支）

| 项 | 改动 | 验证 |
|---|---|---|
| G-03 verify 隔离 | `lib/verify.sh` check5 隔离 session env + stdin | worktree 内 `check-complete` rc=0；verify 35/5 仅 HOME stub drift |
| G-01 attest 缓存 | 迁 `$plan_dir/.attest-cache/`，umask 077，owner-only 回放，写失败 WARN | `selftest-plan-audit-gate` 24/24；`selftest-verify-io` 6/6 |
| C-01/C-02/C-04/C-07 | AGENTS/README/CLAUDE → 1-121；`full.md` 指针改 `rules-lookup`；planctl 去硬编码计数；part 精确集合 | doc-script-paths 3/3；registry 5/5；rule121 17/17 |
| S-02/S-03 | install `cd` 守卫 + `git pull` WARN；uninstall 去 `eval`/`run_cmd` | 全量 `bash -n` 通过；grep 无 `eval`/`run "` |

**并发事故（活案例）**：三路 executor 同 worktree 并行时，S1 的 `git reset` 回滚了 S3 的 install/uninstall 改动（reflog `reset: moving to HEAD`）；已令 S3 仅重做两文件并禁止 `git reset/checkout/stash/clean`。结论：**深度轨道必须独立 worktree，不能共用**。

**未做/待授权**：合并到 master、部署到 `~/.zcode`/五部署位、46 项积压处置、Stage-2 五轨。全量 `run-selftests --fresh` 结果：**129/129 PASS，0 FAIL，run=129 reused=0**（与基线一致，零新增 FAIL）。
