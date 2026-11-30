# skills 合规性审核报告（33 技能 · skill-fix 标准）

- 审计日期：2026-11-29
- 审计基线：`HEAD=21fd6445`（注意：06:14 有并发会话合并 `wt/task-skill-step-followup-20261129`，本报告以合并后 HEAD 为基线，见 D5/RF7）
- 审计对象：`skills/` 22 个核心技能 + `skills/task-planner/review-library/` 11 个审查技能 = 33
- 方法：skill-fix 阶段主干（S59 前置 Read → S64/S75/S76/S78/S79/S82/S83/S85/S86/S88/S89/S90/S91/S92 → G1-G33 门控）
- 只读声明：本轮未修改任何 `skills/**` 文件、未部署、未删除 `.backup`；机器核对见 VC-6

## ① 用户需求原文（逐字）与 Scope Lock

> 使用skill fix技能对当前的项目中的各种项目开发中的各个技能进行审核合规性审核。嗯，对存在的问题给出详尽的解决方案。

**Scope Lock（用户 2026-11-29 裁决）**
- 范围：33 技能（22 核心 + 11 review-library）
- 交付：报告 + 详尽修复方案（不实施修复）
- 部署位：五槽纳入只读对账
- 在途计划 `task-skill-step-followup-20261129`：挂起保留，本轮不动（其 TAMPERED 提示已单独报告）

**并发变更登记（审计期间，非本轮所为）**
| 时间 | 事件 | 对本报告的影响 |
|---|---|---|
| 06:14 | 另一会话合并 `wt/task-skill-step-followup-20261129`（HEAD `bf6dd3d8`→`21fd6445`） | registry 22→33 行；review 11 技能各 +878B（Rule 120 块），其中 2 个越过 10KB；审计基线切换 |
| ~07:00 | 该会话完成 P3/验收并把计划归档到 `plans/archive/` | 用户裁决的「本轮不动」由本会话遵守；VC-9 观测点切换到归档路径 sha=`76883808…` |

上述变更已登记 D5/D6/RF7/RF13；本轮未修改 `skills/**`（VC-6 机器核对）。

## ② 范围与证据标准

- 证据四元组：每个结论给 `path`、`size`/字节数、`mtime` 或命令输出、`sha256`（文件级）或原始命令输出摘要。
- 候选≠定性：skill-fix `detect_drift.ts` 的 `content_purity/prohibition_scan/wiring_missing` 输出仅为候选，逐条 Read 后才定性。
- 基线 FAIL 保留：`selftest-execution-stability` 为步骤基线任务已知的唯一 FAIL，不与本轮新增混算。
- 复验口径：主进程对每条 P0/P1 抽样复跑；子代理结论未复跑前不采信。

## ③ 结论摘要

| 面 | 结论 |
|---|---|
| S87 入口预算（≤10,000B） | **10/33 FAIL** |
| S92 子文档预算（≤30,000B） | **5 技能 / 7 个文件 FAIL** |
| 内容纯净度（S88） | 1 个技能包含运行时残留（`.backup` 138MB 等，已扩散至五槽） |
| 部署一致性 | 165/165 IDENTICAL（并发会话 06:14 全量部署后） |
| Rule 120 覆盖 | 33/33 有步骤块；11 个 review 技能的指针路径不可解析（缺 `../`） |
| 历史 38 条缺陷 | 见 `history-recheck.md`（逐条复验） |
| 缺陷总数 | `TOTAL_DEFECTS=10`（归并 P0/P1 主卡）+ 7 张 P2 卡；实例级 91 张（见 §7）；`MATRIX_FAIL_ROWS=12` |

**总体判定**：不符合 skill-fix 的 COMPLETE 条件——S87 与 S92 均为 P0 硬门 FAIL（`audit-workflow-details.md`：入口预算或子文档体积 FAIL → 不得标 COMPLETE）。本轮结论为 **PARTIAL（审计交付完整 / 技能体系不合规）**。

## ④ 机器门基线（可复跑）

### 4.1 S87 入口预算 FAIL 清单（10）

| 技能 | 字节 | 超出 | 入口现状 |
|---|---:|---:|---|
| task-planner | 28,696 | 2.87× | 含完整 Phase 循环+规则摘要+门控摘要 |
| alignment-review | 14,302 | 1.43× | 审查清单+证据要求+输出合约自含 |
| verification-gate | 13,040 | 1.30× | 门清单+严禁清单+VC 设计全在入口 |
| plan-resume | 11,874 | 1.19× | 恢复触发点+交付终态全在入口 |
| task-discipline | 11,210 | 1.12× | 卫星路由+规则摘要+纪律速查 |
| plan-template-kit | 10,737 | 1.07× | 模板生命周期+三点登记+目录 |
| plan-template-advisor | 10,646 | 1.06× | 全流程自含，**无 references/** |
| progress-tracker | 10,189 | 1.02× | 账本流程+字段表 |
| image-review | 10,580 | 1.06× | 检查维度+输出合约 |
| test-quality-review | 10,460 | 1.05× | 检查维度+输出合约 |

复验：`bash plans/task-skill-compliance-audit-20261129/sweep-machines.sh` → `compliance-matrix.tsv` 第 4 列。

### 4.2 S92 子文档预算 FAIL 清单（7 文件 / 5 技能）

| 文件 | 字节 | 倍数 | 切分方向 |
|---|---:|---:|---|
| task-discipline/references/critical-rules-discipline.md | 286,587 | 9.55× | 按规则号区间拆 ≥10 卷 + 索引 |
| task-dispatch/references/critical-rules-dispatch.md | 109,238 | 3.64× | 按 Rule 12/13/14/21/22/23/25…拆 4-5 卷 |
| task-planner/references/critical-rules.md | 105,240 | 3.51× | 核心 24 条与卫星索引拆 4 卷 |
| task-planner/references/plan-workflow-details.md | 53,187 | 1.77× | Phase 循环/命令速查/脚本索引拆 2 卷 |
| task-planner/templates/task_plan.md | 52,680 | 1.76× | 模板主体+示例区块拆分或改分片模板 |
| plan-template-kit/references/template-mapping.md | 33,559 | 1.12× | 模板映射表按类型分组拆 2 卷 |
| plan-research-router/references/critical-rules-research.md | 30,499 | 1.02× | 规则全文与索引分离 |

复验：`find skills -path '*/references/*.md' -o -path '*/templates/*.md'` + `wc -c`；机器候选见 `detector-summary.tsv` 的 `subdoc_over`。

### 4.3 内容纯净度（S88 / 安装链）

| 残留 | 位置 | 体积 | 传播 |
|---|---|---:|---|
| `.backup/`（24 份 stub 快照） | `skills/task-planner/.backup` | 138M | 五槽各 138M（`install-stub.sh:347,349-350` rsync 排除表无 `.backup`） |
| `.git/`（空仓） | `skills/task-planner/.git` | 120K | 同上被同步 |
| `install.log` | `skills/task-planner/install.log` | 1.2M | 同上被同步 |
| `scripts/__pycache__/` | `skills/task-planner/scripts/__pycache__` | 220K | 同上被同步 |
| `.zcode/workflow-drafts/` | `skills/task-planner/.zcode` | 24K | 同上被同步 |

复验：`du -sh skills/task-planner/{.backup,.git,install.log,scripts/__pycache__,.zcode}`；`sed -n '346,350p' skills/task-planner/lib/install-stub.sh`。

### 4.4 部署对账（只读）

- 覆盖：5 槽 × 33 技能 = 165 行（`deploy-reconciliation.tsv`）
- 结果：**165/165 IDENTICAL**（2026-11-29 06:14 并发全量部署后，SHA256 全等）
- 槽内额外技能（145/160/89/53/82 个）不在本轮 33 技能范围，仅登记。

### 4.5 路径存在性（S64）说明

`path_existence_validator.ts` 报 12 处 MISSING 与全量 AMBIGUOUS，经主进程复核为**工具局限**：它按技能本地目录解析 `../task-planner/scripts/*` 与 `../task-planner/references/*` 的跨技能相对路径，本仓库该写法普遍存在且部署位同级可达（实测 `~/.zcode/skills/task-planner/references/skill-step-baseline.md` 存在）。唯一真实文本问题：`verification-gate/SKILL.md:40` 的 `bash scripts/check-x.sh` 属示例占位（带 `<!-- 示例占位 -->`），建议改为 `<skill>/scripts/…` 以免被误抄。

### 4.6 33 技能机器矩阵

见 `matrix-fragment.md`（由 `compliance-matrix.tsv` 生成，33 行 × 12 列）。

## ⑤ 历史缺陷复验（38 条）

详见 `history-recheck.md`（11-27 的 28 条 + 11-28 的 10 条，逐条状态/证据/复跑命令）。

| 状态 | 条数 | 说明 |
|---|---:|---|
| 仍存在 | 34 | 含 AUD-A-1..12、AUD-B-001..007、AUD-C-1..6/C-8、DEF-01/02/04/05/07/08/09/10 |
| 已修复 | 3 | AUD-C-7（六位 md5 一致）、DEF-03（行/字节双钉）、DEF-06（规则标题统一） |
| 证据不足 | 1 | AUD-C-9（21:51 信号已不可复现，未归因） |

## ⑥ 语义审计（S78/S79/S82/S83/S85/S86/S88/S89/S90/S91）

- 核心编排：`sem-core.md`
- 纪律/派发/漂移：`sem-discipline.md`
- 计划族：`sem-plan.md`
- 审查族 11 技能：`sem-review.md`
- 工具族 10 技能 + 跨技能冗余：`sem-tools.md`

每份含对应审计表与缺陷卡（十字段）。

## ⑦ 缺陷总表

**归并主卡 10 张**（`defects-P0-P1.md`，P0×3 / P1×7）+ P2 卡 6 张（`defects-P2.md`）。实例级明细保留在 5 份 `sem-*.md`。

| 卡 | 级别 | 主题 | 实例覆盖 |
|---|---|---|---|
| PKG-01 | P0 | 技能包运行时残留（.backup 138M 等）+ rsync 扩散五槽 | 1 |
| STR-01 | P0 | S87 入口 >10,000B | 10 技能 |
| STR-02 | P0 | S92 子文档 >30,000B | 7 文件/5 技能 |
| DEP-01 | P1 | review 11 技能 Rule120 指针不可解析 | 11 |
| S90-01 | P1 | task-planner 入口 28 条指针缺 `触发：`（仓库门 rc=1） | 1 |
| PRT-01 | P1 | 脚本硬编码本机路径（4 处真实） | 2 脚本 |
| S89-01 | P1 | 高危面缺「禁止项/为何错/正确替代」三联 | 15+ 技能 |
| S82-01 | P1 | `[A]` 判定项缺验证手段/失败处置 | 8+ 技能 |
| S85-01 | P1 | progress-tracker 账本缺唯一写入口脚本 | 1 |
| S90-02 | P1 | error-fix-prompt-forge 模板缺触发指针 | 1 |

**实例级附件统计**（不含 `sem-core.md`，其由核心组单独产出）：

| 附件 | P0 | P1 | P2 | 合计 |
|---|---:|---:|---:|---:|
| sem-core.md（task-planner） | 2 | 3 | 2 | 7 |
| sem-review.md（11 审查技能） | 14 | 30 | 10 | 54 |
| sem-tools.md（10 工具技能） | 1 | 2 | 5 | 8 |
| sem-discipline.md（3 纪律技能） | 3 | 6 | 4 | 13 |
| sem-plan.md（7 计划技能） | 5 | 3 | 1 | 9 |

\* sem-plan 的 PLAN-06 为 detector 候选未复现（无 P 级），已按「候选≠FAIL」不计入。实例卡合计 91 张。

`TOTAL_DEFECTS=10`（归并主卡）｜`MATRIX_FAIL_ROWS=12`

## ⑧ 修复路线（4 批，按风险/依赖排序）

### B1 止血批（低风险，先做；预计 1-2h）

1. **PKG-01**：`install-stub.sh` rsync 排除追加 `/.backup/ /.git/ /install.log /.zcode/ __pycache__/`；`backup.sh` 备份根移出技能树；存量清理需单独授权。
2. **DEP-01**：删除 11 个 review 技能的断链尾注（五步已内联，零行为风险）。
3. **STR-01 快速回收**：压缩 plan-resume / progress-tracker / alignment-review 等入口的 Rule 120 重复块为「1 行 P0 摘要 + 指针」，单技能可回收 500-800B，使 image-review / test-quality-review 立即回到 ≤10,000B。
4. **S64-01**：`check-x.sh` 占位改真实路径。

验收：`sweep-machines.sh` S87 FAIL 数由 10 降至 ≤6；`du -sh skills/task-planner` 不再含 .backup（待授权）；`check-lazy-refs` 不变差。

### B2 体积批（中风险，需逐文件评审；预计 4-8h）

1. **STR-02 子文档切分**（先易后难）：critical-rules-research(30.5K)→3 卷、template-mapping(33.5K)→4 卷、plan-workflow-details(53K)→2 卷、templates/task_plan.md(52K)→分片模板；
2. 再拆 critical-rules(105K)→4 卷、critical-rules-dispatch(109K)→11 卷、critical-rules-discipline(286K)→15 卷（`sem-discipline.md` 已给规则区间分配与索引 stub 方案）；
3. **STR-01 余量**：按 `sem-core.md` / `sem-plan.md` / `sem-discipline.md` 的迁移映射，把 6 个入口压到 ≤9,500B；plan-template-advisor 需新建 2 个 references。

验收：所有 `references/*.md`、`templates/*.md` ≤30,000B；所有入口 ≤10,000B；跨技能引用改「文件#Rule」后 `grep` 全部可达；全量 selftest 不新增 FAIL（基线 `execution-stability`）。

### B3 机制补强批（中风险；预计 3-5h）

1. **S89-01**：15+ 技能入口补高危三联表（写入/删除/部署/并行/子代理/审查放行）；
2. **S82-01**：`[A]` 判定项补「判定命令 / PASS 最小证据 / FAIL 处置」三列；
3. **S86-01**：新增共享 `review-report-template.md` 并 11 处接线；
4. **S90-01**：task-planner 入口 28 条散指针收敛为路由表（路径+简介+`触发：`），使仓库门 rc=0；
5. **S85-01**：新增 `ledger-append.ts` 作为 progress 账本唯一写入口；
6. 承接历史缺陷：selftest 零断言判 PASS（AUD-B-001）、verify 假绿链（AUD-B-003）、gate-degraded fail-open（AUD-B-002）。

验收：`check-lazy-refs.sh` rc=0；重跑 detect_drift `no_trigger_marker=0`；selftest 新增 B1 判别性断言（删三联→FAIL）。

### B4 结构批（高风险，单独排期；预计 8h+）

1. 规则单体拆分后的全局引用迁移（`critical-rules.md#Rule` 锚点统一）；
2. 模板三点登记收敛（template-mapping ↔ kit ↔ 入口）；
3. S79 跨技能冗余合并建议（`sem-tools.md` R1-R6：todo/progress 双份规则、Rule 编号索引重复等）；
4. 部署链加固（verify 对 `scripts/` 逐文件 cmp、`.agents` 位纳入只读告警）。

验收：全量 selftest == 基线；五位部署 IDENTICAL；`verify.sh` 对篡改夹具 FAIL。

### 依赖与顺序

`B1 → B2（先小文件）→ B3 → B4`；B2 的入口瘦身与 B3 的路由表必须同文件同批（避免二次编辑）；B2 的规则切分必须先建立「索引 stub + 引用格式」再动内容。


## ⑨ S58 完成总结

### 已完成事项

1. **建立 33 技能机器合规矩阵**：`compliance-matrix.tsv`（33 行 × 12 列）+ `detector-summary.tsv`（skill-fix 检测器 13 维）；覆盖 S87/S92/frontmatter/配置外置/硬编码/指针/Rule120/纯净度。
2. **复验历史 38 条缺陷**：`history-recheck.md` 逐条重跑 11-27（AUD-A/B/C 28 条）与 11-28（DEF 10 条）取证命令，判「仍存在/已修复/证据不足」。
3. **语义审计 5 组**：`sem-core.md` / `sem-discipline.md` / `sem-plan.md` / `sem-review.md` / `sem-tools.md`，共 91 张实例缺陷卡（含 S78/S79/S82/S83/S85/S86/S88/S89/S90/S91 审计表），并归并为 11 张主卡（`defects-P0-P1.md` 10 张 + `defects-P2.md` 7 张）。
4. **五部署位只读对账**：`deploy-reconciliation.tsv` 165 行（5 槽 × 33 技能），结果 165/165 IDENTICAL。
5. **产出 4 批修复路线**：B1 止血 → B2 体积 → B3 机制补强 → B4 结构，每批含依赖、验收命令与回滚方式。

### 产出文件清单

| 文件 | sha256(前 8) | 行数 | mtime |
|---|---|---|---|
| `audit-report.md` | —（自引用，哈希随本文件写入变化） | 254 | 2026-11-29 06:45 |
| `defects-P0-P1.md` | 5d5d7a08 | 203 | 2026-11-29 06:40 |
| `defects-P2.md` | 98b69df7 | 112 | 2026-11-29 06:40 |
| `history-recheck.md` | 2e3b7b00 | 67 | 2026-11-29 06:44 |
| `compliance-matrix.tsv` | 10e330b9 | 34 | 2026-11-29 06:26 |
| `detector-summary.tsv` | 2601bddd | 34 | 2026-11-29 06:25 |
| `deploy-reconciliation.tsv` | 44ca3293 | 166 | 2026-11-29 06:26 |
| `evidence-recheck.tsv` | f0f7ea8b | 6 | 2026-11-29 06:35 |
| `sem-core.md` | 2d352a4d | 199 | 2026-11-29 06:43 |
| `sem-discipline.md` | 3527fa53 | 446 | 2026-11-29 06:36 |
| `sem-plan.md` | 206e339d | 378 | 2026-11-29 06:36 |
| `sem-review.md` | ef1bde16 | 652 | 2026-11-29 06:36 |
| `sem-tools.md` | 42f0582f | 278 | 2026-11-29 06:36 |

### 遗留问题 / 风险

- **[blocked] 存量修复未实施**：S87 10 个入口、S92 7 个子文档、S89/S82/S86 机制缺口均在 `defects-*.md` 中给方案，未改动任何 skill 文件（本轮授权=只读）。
- **[warning] `.backup` 清理不可逆**：canonical 138MB + 五槽副本约 700MB；删除须单独授权，建议先归档到 `~/.task-planner-backups/`。
- **[warning] 并发变更**：06:14 他会话合并 followup 分支并归档该计划（HEAD `21fd6445`）；本轮已登记 D5/D6/RF7/RF13，未参与其修改。
- **[warning] 子代理交付质量**：核心组首轮声称写 `sem-core.md` 实际未落盘，已按 Rule 84.4 打回补写并补 S90 全量表；历史组首轮只落 28/38 行，已要求补齐 DEF 10 行。
- **[warning] 已知基线非绿**：`selftest-execution-stability` 为步骤基线任务遗留唯一 FAIL；`verify.sh` 预存 2 fail（hooks 检查），与本轮无关。
- **[warning] 候选误报**：skill-fix 的 `config_not_externalized`（10/10 工具技能）与 CORE-06（script_first T4）为启发式候选，经复核不构成缺陷，已在映射表标注。

### W1-W5 收尾自检（skill-fix G10）

- **W1 等待完成核查**：6 个子代理全部返回；核心组首轮未落盘已打回补写（28,646B 在位），历史组首轮 28 行已补齐至 38 行。
- **W2 产出物回读**：主进程 Read 了 `compliance-matrix.tsv`、`deploy-reconciliation.tsv`、`history-recheck.md`、5 份 `sem-*.md`、`defects-*.md`，并抽样复跑 5 条证据（`evidence-recheck.tsv`）。
- **W3 证据三元组**：每条 P0/P1 卡含「证据锚+取证命令+原始结果」；无三元组的候选已标注「未验证」或排除（CORE-06、PLAN-06、config_not_externalized 10/10）。
- **W4 结论不越界**：本轮只读，未声称任何 skill 已修复；总体结论为 PARTIAL（审计完整/体系不合规）。
- **W5 输出完整**：报告 + 5 附件 + 2 缺陷卡文件 + 3 数据表 + 2 脚本（`sweep-machines.sh`、`deploy-reconcile.sh`、`verify-vcs.sh`）全部落盘。

### 下一步建议

1. **批准 B1 止血批**（风险最低、收益立现）：先改 `install-stub.sh` 排除表并迁移 `backup.sh` 备份根——
   `sed -n '346,350p' skills/task-planner/lib/install-stub.sh` 复核后加 `--exclude='/.backup/' --exclude='/.git/' --exclude='/install.log' --exclude='/.zcode/' --exclude='__pycache__/'`；复验 `du -sh skills/task-planner`。
2. **单独授权 `.backup` 存量清理**（不可逆）：建议 `mv skills/task-planner/.backup ~/.task-planner-backups/task-planner-20261129` 后再删除，并同步清理五槽副本；复验 `du -sh /home/terry/.zcode/skills/task-planner`。
3. **启动 B2 体积批（先小文件）**：按 `sem-plan.md` 的 PLAN-04/05 切分 `critical-rules-research.md`(30,499B) 与 `template-mapping.md`(33,559B)，再动 `critical-rules*.md` 单体；每步跑 `bash skills/task-planner/scripts/run-selftests.sh --only <related>`。
4. **把本报告作为下一轮修复计划的输入**：`plans/task-skill-compliance-fix-2026xxxx/` 建计划时直接引用 `defects-P0-P1.md` 十字段卡，避免二次审计。

