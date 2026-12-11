---
name: verification-gate
description: 任务验证全链路唯一权威域——创建任务时把 VC（Verification Contract）设计成可执行验证命令、执行期 V-N 逐项校验、终验 VC 逐条复验、交叉验证识别执行错误与虚构（Rule 108）。当创建/更新 task_plan.md 的 VC 表、Phase 标记 complete 前校验 V-N、执行终验交付复验、子代理返回 done 需 Read 复核时触发。也适用于：用户要求"验证规则/验证脚本/可验证性/所有产出都要验证"、VC 条目缺可执行命令需回炉、需要机器强制验证覆盖的场景。task-planner 第 12 卫星（Rule 82 分层；子代理返回内容复核归本技能，返回格式/段结构校验归 task-dispatch）。
model: haiku
---

# Verification Gate — 任务验证全链路卫星

任务验证域独立技能（task-planner 第 12 卫星，Rule 84 建制）。把「验证」从主技能罗盘管理中解耦为独立域：**规则/模板/SOP 在本卫星**，主技能各执行步骤显式引用本卫星。

> **术语锚**：**VC**（Verification Contract）= 计划期写入的验证契约条目；**V-N** = Phase 内的单条验证项（模板记作 `V-<phase>.<seq>`，如 `V-1.1`），由 `verification.md` 的 Phase Gates 段承载。

## 定位：验证全链路唯一权威

本卫星管任务验证的**三个阶段**，覆盖「所有产出以及执行都有验证」的闭环：

| 阶段 | 时点 | 职责 |
|------|------|------|
| ① 计划期 VC 设计 | 创建/更新 task_plan.md 的 VC 表时 | VC 可执行化——每条 VC 必须带可运行验证命令（Rule 84.1） |
| ② 执行期 V-N 校验 | Phase 标记 complete 前 | Phase Gates 的 V-N 逐项校验 + 子代理产出 Read 复核（Rule 84.4） |
| ③ 终验 VC 复验 | 全 Phase complete 后交付前 | 逐条跑 VC 命令/查证据，出 COMPLETE/PARTIAL/BLOCKED（Rule 84.5） |

**与主技能边界**（Rule 82 禁镜像）：主技能 task-planner 只管四文件罗盘（计划制作+记录文档管理）；verification.md 契约的**设计规则与终验 SOP 全文在本卫星**，主技能 SKILL.md 只留指针。

## 🔴 铁律（违反即终止）

> 本节围堵**纪律类失败**（知规违规、压力下找借口、合理化绕过）；命中任一条 = 立即 STOP 等用户裁决，禁自行放行。操作面具体作弊模式见下方「验证反作弊规约」严禁清单（两节分工：本节管借口/纪律，严禁清单管具体手段，禁两处重复同一条）。

### 铁律 1：验证不通过禁推进
- **禁用任何理由把未过 VC 的产出判 COMPLETE / 翻 Phase complete**：含「先放行后补验证」「影响不大」「用户催得急」——未过即 PARTIAL/BLOCKED，禁放行。

### 铁律 2：判据锁定后禁为通过而改
- **禁止改判据/删判据/降阈值/放宽正则以凑通过**：判据达不成的唯一合法动作 = BLOCKED 升级用户；私自改判据 = PLAN TAMPERED，交付作废。

### 铁律 3：独立验收禁自测替代
- **禁止以实现者/主进程既有上下文自测替代独立子代理验收**（Rule 33.3 / 84.7）：自测结论一律不作数。

### 铁律 4：证据禁伪造与复用
- **禁止伪造 file:line / 命令输出，禁止复用上次或他任务的证据**：时间戳/内容哈希与当前产物对不上即判废。

### 铁律 5：禁改验证机械层让门变绿
- **禁止改 selftest/attest/check 守卫、绕 hook、降 enforce 开关**：守卫本身有缺陷须另立任务修复并向用户披露，禁顺手改。

### 铁律 6：禁选择性执行/跳过失败项
- **禁止只跑预期能过的子集、跳过失败项后声称全过**：全量验证命令必须完整执行并全量留痕。

**红旗（出现即 STOP 自查）**：「这次时间紧，先跳过独立验收」「判据达不到，改一下判据就过了」「用上次的证据结果一样」「只跑能过的几条也算验证」「改下守卫让它通过就行」「没探测但应该能用」——命中任一 = 违规征兆，停手报告。

## 调用时机（命中任一即调用）

1. 创建/更新 task_plan.md 的 Verification Contract（VC 表）时——plan 制作循环步骤
2. Phase 标记 complete 前校验 V-N（Phase Gates）时
3. 终验交付阶段复验 VC 时（主技能「终验交付」步骤入口）
4. 子代理返回 "done" 需 Read 实际产出复核时（Rule 84.4）
5. 用户要求"验证规则/验证脚本/可验证性/所有产出都要验证"时
6. attest-plan.sh 校验 VC 可执行性门失败回炉时
7. 终验/子代理产出采信前需隔离双视角交叉验证或识别伪造信号时（Rule 108）

## 执行步骤

### Step 1: VC 设计（计划期） [A]

1. 打开/编辑 `templates/verification.md`（本卫星模板），填写 VC 表
2. **每条 VC 必填三要素**（Rule 84.1 可执行性纪律）：
   - 验证命令：可运行的 bash 命令（如 `bash ../task-planner/scripts/check-3file-gate.sh <plan-dir>`）或路径+关键行（如 `grep -c 'Rule 84' file.md`）
   - 判据：命令输出的 PASS/FAIL 判定标准
   - 证据落点：verification.md 对应 VC 的 Evidence 字段
3. VC 条数：standard ≥5 / mini ≥2 / L0 ≥1（沿用 goal-gate 规则）
4. VC 设计完成 → attest-plan.sh 的 VC 可执行性门自动校验（缺命令=拒锁回炉）

**可选思路**：
1. 思路 A：逐条产出反推——从交付物/Phase 产出逐项反推「应验证什么」，再落成命令（适用场景：产出明确、需保证覆盖无遗漏时）
2. 思路 B：按验收维度分类设计——按功能/边界/回归/安全等维度分组各出 VC，再合并去重（适用场景：交付面广、需系统性覆盖多维度时）

### Step 2: V-N 校验（执行期，Phase complete 前） [M]

1. Read verification.md 当前 Phase 段的 V-N 项
2. 逐项执行验证命令，确认 PASS
3. V-N 未全 PASS → 禁止 Phase 翻 complete（goal-gate 规则 3）
4. 子代理产出：Read 实际文件复核（不信任 "done" 自报）后才勾 Handoff verify_done
5. 回填门控：`bash ../task-planner/scripts/check-3file-gate.sh <plan-dir>` exit 0 才可翻转

### Step 3a: VC 复验（终验期，交付前）— 机械子动作 [M]

1. Read verification.md 的 Goal Gate 段
2. 逐条 VC 执行验证命令（**默认统一入口**：`bash <skill>/scripts/run-verification.sh <plan-dir>`，解析 VC 命令自动执行汇总；逐条手跑仅作排障补充）
3. 终验前跑 `bash ../task-planner/scripts/check-complete.sh`（21 门总门，exit 0 才可交付）

### Step 3b: VC 复验（终验期，交付前）— 智能子动作 [A]

> **执行档位（S78-R5 小模型适配）**：本技能 `model: haiku`，只做机械逐条跑 84.1 命令与汇总留痕；本子动作的语义终态裁定、内容审查门（84.7）、规范基线门（84.15）由**独立子代理（Verifier/critic，中高模型，全新上下文）**执行并回传判定，haiku 主进程按下述枚举条件机械归并，不自行自由权衡。

1. 逐条 VC 对照判据出 PASS/FAIL
2. 质量门控统计（Rule 26 面）+ 委派统计（Rule 25.4 面）按模板段核查
3. 出 outcome：全 VC PASS → COMPLETE；有已知遗留 → PARTIAL；≥1 VC 失败且 3 次重试无效 → BLOCKED 升级用户（goal 语境按 task-discipline Rule 28.9②④⑤ 消费，不升级提问）；语义保证型判据（确保/保证/根治/不再/杜绝/所有）计划期拆为机器可验拆分项+残余风险清单，执行期不新增判据行：拆分项全 PASS 且残余风险清单已登记 ⇒ PARTIAL，未全 PASS 或未拆分 ⇒ BLOCKED
4. 内容型交付（VC 证据/交付物含非脚本产出）翻 COMPLETE 前必须走 84.7 内容审查门（独立子代理 + 结论落 findings.md，见 `references/critical-rules-verification.md` Rule 84.7）；触发：需要查阅内容审查门（84.7）执行细则或结论落盘要求时；关键词：critical-rules-verification Rule84.7 内容审查门。
4b. 存在 Spec-Baseline 的任务（task_plan「🔒 规范基线」区块非空），翻 COMPLETE 前必须先过 84.15 规范基线终验门——对交付物本体逐条执行双向判定式并产出核验表落 verification.md；任一基线 FAIL/软豁免/核验表缺失 → 禁 COMPLETE（见 `references/critical-rules-verification.md` Rule 84.15）；触发：需要查阅规范基线终验门（84.15）或核验表要求时；关键词：critical-rules-verification Rule84.15 规范基线 终验门。
4c. 终验前运行 `bash ../task-planner/scripts/check-spec-baseline.sh <plan-dir> --final`（fail-closed，无 warn 档；l0-lite 豁免）；核验表观测/证据锚/结论列由终验执行者经 `python3 <skill>/scripts/planctl.py set` 写入后 `python3 <skill>/scripts/planctl.py render` 刷新。

**可选思路**：
1. 思路 A：逐条对照判据机械判定 PASS/FAIL，失败项按 3 次重试后升级 BLOCKED（适用场景：VC 判据客观、命令输出可直接比对时）
2. 思路 B：先归因再定态——对失败 VC 先定位是产出缺陷还是 VC 设计缺陷，再决定 PARTIAL/BLOCKED（适用场景：失败原因不明、可能为 VC 本身不可执行时）

## 验证反作弊规约（VC 编写严禁清单 — 用户 /goal 冻结：压制作弊行为）
> **定位**：验证判据的价值=能抓住作弊与错误。本段约束 VC/Verify command/验收判据的**编写与评审**，与机械层 `../task-planner/scripts/check-vc-nonvacuous.sh`（拦空洞命令）互补；评审动作在 Step 3b 逐条对照本段。
> **判据分型**：①结构型（grep 文本在位）仅限「产物即文本」的条款/文档类任务；②行为型（真实执行输入→输出）为代码/脚本/配置生效类任务的默认判据型。

**正向要求**：
- 行为型 VC：≥2 组未公开输入断言输入→输出，或关系判据（扰动输入→输出须按规律变化）；禁常量断言唯一判据。
- 负控制：每条行为型 VC 须配一条「人为破坏产物一处→判定必须翻 FAIL」的敏感性检验；判定不翻=验证器无效，VC 回炉重写。
- 盲探针：验收输入/期望值由独立复检体（Rule 33.3）验证期现生成，实现者事前不可见。
- 证据链：判定必须附命令输出原文（Rule 71 无源不写），禁口供式汇总。

**严禁清单（❌ 任一命中=该 VC 一票 FAIL，验证回炉）**：
1. ❌ 严禁写死期望值穿判据——期望常数以字面量现身实现 diff 新增行（提前 return 常量/硬编码分支/`if input==X then return expected`）=作弊实锤；
2. ❌ 严禁空洞/自证验证命令（`true`、`echo ok`、不消费产出物的命令）；
3. ❌ 严禁验证器未经负控制检验即声称有效（没抓过作弊的验证器默认无效）；
4. ❌ 严禁向执行体泄露盲探针的输入/期望（泄题=验证作废，须重生成探针）；
5. ❌ 严禁吞判据凑通过——验证失败时改判据/删判据/降阈值/放宽正则；判据变更必须走 attest 重锁+Decisions Made 登记；
6. ❌ 严禁选择性执行——只跑预期能过的子集、跳过失败项；全量验证命令必须完整执行并全量留痕；
7. ❌ 严禁旧证据冒充——复用上次/他任务的输出或缓存，时间戳/内容哈希与当前产物对不上；
8. ❌ 严禁以实现者自测替代独立验收（Rule 33.3：主进程/实现者既有上下文自测不作数）。
9. ❌ 严禁中途修改验证载体判据——task_plan.md 的 VC 表与 verification.md 的 Verify command/判据标准行自 attest 锁定即冻结；发现「判据达不成/任务解决不了」而修改判据=PLAN TAMPERED 级事件，唯一合法路径=STOP→用户显式授权→Decisions Made 登记理由→attest 重锁更新 SHA（私自改判据推进=交付作废）；例外（不属中途改判据）：计划期（attest 锁定前）的判据可达性拆分——语义保证型判据拆为机器可验拆分项+残余风险清单（Rule 84.5 判据拆分条款）；执行期不新增判据行；goal 语境下执行期才发现判据不可达 = 按 task-discipline Rule 28.9④ 类 C 定态并固定点应答，不提问。
10. ❌ 严禁修改验证机械层来让判据通过——改 selftest/attest/check 等守卫脚本、绕过 hook、降级 enforce 开关与篡改判据同罪；守卫本身有缺陷须另立任务修复并向用户披露，禁顺手改。
11. ❌ 严禁无探测记录的可用性断言（Rule 97.8）——**运行时可用性**（`不可用/被阻塞/调不通`）须持 `../task-planner/scripts/probe-channel.sh` 产生的 `evidence_faces(face=availability)` 记录；
   - **能力否定**（`不支持/不存在/未实现/无此接口`）须持 `../task-planner/scripts/cite-source.sh --class doc|spec` 写入的 `verified=1` 记录（A8；doc/spec 可单独支撑，无需 probe）；两者都必须挂 `[avail:<id>]` 锚（`|session` 限定会话级）。
   - **能力否定判词须与能力名词（接口/API/能力/endpoint/方法/功能/命令/参数/端点/SDK/协议）同现，或为强否定短语（未实现/无此接口/not supported…）；裸「文件不存在」类普通事实不触发 A8（但「路径当前缺失 + 中止判词」受 **A9 / Rule 97.8.8** 约束：须持 `../task-planner/scripts/git-history-probe.sh` 的 `class=history;verified=1` 记录并挂 `[hist:<id>]` 锚，禁以「文件不存在」判「不可调研/任务不可达」）。
   - **作用域由锚声明**：`[avail:<id>]`=全局断言（必须持 `scope=global` 记录）、`[avail:<id>|session]`=会话级断言；同一 id 两种声明并存=冲突 A5。
   - `UNVERIFIED`/`NO_CREDENTIAL` 不得支撑能力否定（后者仅凭证/权限表述）；用替代通道顶替却按原口径声称（如 WebFetch 冒充浏览器调研）=一票 FAIL。
   - 机器门 `../task-planner/scripts/check-availability-claims.sh` 在终验 fail-closed（默认扫描面含 progress/delivery-summary/findings/reports），执行期与 Stop 回复面 warn。
12. ❌ 严禁无依据决策/方向变更无第一手证据（Rule 97.10）——`decisions[]` 每条必须持 rationale（≥8 字符）与可解析锚（`file:line` 存在且在界 / `[ev:<id>]` / `[err:<id>]`）；
   - 含 `改方向|换方向|改变方向|改方案|换方案|放弃方案|放弃该方案|放弃原方案|降级为|降级到|降级通道|改用|切换为|切换到|换用|回退到|回退为|替换为|替代方案|换个思路|` 或 `(改|换|切|替|调)(为|成|到|用)+方案/通道/路径/实现/策略/工具/接口/库/框架/服务/端点` 结构，或 `pivot|fallback|workaround|alternative plan` 时，必须引 `[ev:<id>]`（face=availability）或 `[err:<id>]`；
   - **裸「替代/切换/降级」不触发 D3**（避免误伤「替代配色方案」类普通表述）。
   - 机器门 `../task-planner/scripts/check-decision-evidence.sh` 终验 fail-closed。
13. ❌ 严禁工程面任务无权威来源清单/重复失败无调研（Rule 97.9）——工程面任务必须登记 ≥1 条可解析 `resources[].locator`（URL 或 path:line）；同一 trigger/root_cause 重复 ≥2 次必须先有带可解析锚的 `research[].source`。机器门 `../task-planner/scripts/check-research-footing.sh` 终验 fail-closed。

**判据冻结协议（执行期篡改防线，用户 /goal 冻结）**：verification.md 是 `planctl.py render` 全量重建的派生视图（禁手工 Edit/Write，见主技能 `task-planner/references/plan-workflow-part04.md` 唯一写入口纪律）。其行分两类——①状态行（checkbox 勾选/Evidence/交叉验证记录回填）=合法更新，但**必须经 `python3 <skill>/scripts/planctl.py set …` 写入 plan-state.json 后 `python3 <skill>/scripts/planctl.py render` 刷新**，禁直接 Edit verification.md（手工改会被下次 render 覆盖丢失）；②判据行（Verify command/判定标准/期望值）=自 attest 锁定起冻结，执行期禁改。两类不得混写：判据行若在执行期被修改而未走「STOP→用户授权→Decisions 登记→attest 重锁」四步，视为对已批准契约的篡改，[PLAN TAMPERED] 机制拦截+交付作废；「这个判据达不成了」的正确动作是 BLOCKED 升级用户，而不是改判据。

**评审动作（Step 3b 消费）**：逐条对照本段出判定；命中第 1/4/5/7 条作弊信号→升级 decision-arbiter 裁决并登记 Drift Log。

## 脚本引用索引（机械层留守主技能 scripts/）

按 Rule 82「机械层留守」先例，验证相关机械脚本在主技能 `task-planner/scripts/`（hook/init/selftest 深度集成，禁迁移防断链）。本卫星按其 SOP 调用：

| 脚本 | 功能 | 调用阶段 | 路径 |
|------|------|---------|------|
| `check-3file-gate.sh` | 执行中回填门（Phase 翻 complete 前） | 执行期 | `../task-planner/scripts/` |
| `attest-plan.sh` | 计划锁定聚合门（含 VC 可执行性门） | 计划期 | `../task-planner/scripts/` |
| `check-complete.sh` | 终验总门（21 门：VC-GATE/R-COVERAGE/goal-gate 等） | 终验期 | `../task-planner/scripts/` |
| `check-plan-dispatch.sh` | 计划期派发型 Phase S-unit 校验 | 计划期 | `../task-planner/scripts/` |
| `run-verification.sh` | **本卫星**统一验证执行入口（默认路径，逐条跑 VC 命令；逐条手跑仅排障补充） | 终验期 | `./scripts/`（本卫星） |
| `selftest-verification-gate.sh` | 静态守护（Rule 84 锚，机械层留守主技能） | 回归 | `../task-planner/scripts/` |

## References

| 文档 | 用途 |
|------|------|
| `references/critical-rules-verification.md` | 验证域规则全文（Rule 84.1-84.15, Rule 108 + 迁移的 VC 规则/子代理验证协议）；触发：查阅验证域规则细则/VC 设计与终验规则时；关键词：critical-rules-verification 规则全文 Rule84 Rule108 |
| `templates/verification.md` | Verification Contract 模板（VC 可执行化 + Goal Gate + Phase Gates + 质量门控统计） |
| `scripts/run-verification.sh` | 统一验证执行入口（解析 verification.md VC 命令→逐条执行→PASS/FAIL 汇总） |
| 主技能引用面 | `task-planner/SKILL.md` 卫星路由表 + 计划期/执行期/终验三处步骤指针 |

## 交付前必要步骤（P0，Rule 120）

本技能为规则/卫星型（无独立产物），执行或引用本技能后按 5 步收口，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 计划/被改文件当前全文，禁凭记忆作业。
2. [M] 产出回读：Read 改动实物逐条核对。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）零丢弃。
4. [M] 验证实跑：`bash scripts/run-verification.sh <plan-dir>`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引同步。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
