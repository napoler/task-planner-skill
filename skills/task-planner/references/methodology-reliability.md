## §加载面引导（SKILL.md 顶部「方法论引导」的展开；不编号、不进 14 条计数）

> 加载面=SKILL.md 顶部五条（技能加载即生效）；本节只作展开与判例，不新增门、不新增 config 键。与 T1-T5 同法不同时：T1-T5 管计划期解构，本节管"动手前方向校准"。

### 第一性原理·终态先行
- **方法名**：第一性原理（First Principles）——回归基本事实，从终态反推而非类比/惯性
- **出处**：Aristotle《形而上学》；Elon Musk 实践访谈（待补链接）
- **一句话用法**：先写"解决后的可观察结果"，手段（写文档/过指标/加门）不是终态
- **触发场景与判例**：任何方案形成前。反例：把"新建一个规范文档"当交付；正例：终态=下次写/改集时设定被读到

### 根因与核心冲突（5 Whys + TOC）
- **方法名**：5 Whys + 约束理论（TOC）当前现实树/核心冲突
- **出处**：Toyota 生产系统（大野耐一）；Goldratt《目标》/TOC 思维过程
- **一句话用法**：只认一个主断点，连问为什么到不可再分；其余归副作用，禁到处撒网改
- **触发场景与判例**：问题复杂/多症状时。反例：同时改 6 处规范；正例：断点=技能未引用设定文件→只改技能条目

### TRIZ 矛盾分离
- **方法名**：TRIZ 技术矛盾与分离原理（时间/空间/条件/系统级）
- **出处**：Altshuller《创新算法》
- **一句话用法**：遇"保内容 vs 达指标"类两难，先找分离原理，禁取舍式删除
- **触发场景与判例**：指标与既有内容冲突。反例：为 3.5 字/s 删台词 760→472；正例：拆集（时间分离：一集→两集），台词零删除

### 反演 + 预演失败（Inversion / Pre-mortem）
- **方法名**：反演（Inversion）+ 事前验尸（Pre-mortem）
- **出处**：Carl Jacobi/Munger；Gary Klein（Pre-mortem）
- **一句话用法**：动手前问"这个改动怎样会不生效？"，先堵该失败模式
- **触发场景与判例**：交付前。反例：写了规范但无入口引用=没人加载；正例：先确认入口→文件可达再写

### 可证伪验证
- **方法名**：可证伪性（Falsifiability）
- **出处**：Karl Popper《科学发现的逻辑》
- **一句话用法**：只认下一次真实执行的可观察证据；"我写了/我改了"不算
- **触发场景与判例**：声称完成前。反例：零 git 变更却报"五处已改"；正例：`git diff --name-only` + 入口 grep + 复跑输出

## §可靠性

### R1 Poka-Yoke 防错前置条件（规划期前置门）

- **方法名**：Poka-Yoke（防错装置）——把"正确做法"变成执行前不可绕过的前置条件
- **出处**：Shingo Shigeo,《Zero Quality Control: Source Inspection and the Poka-Yoke System》(1989)；ISO 21434:2021 前置条件门控思想（待补：具体条款号）
- **触发场景**：任一 Phase 进入执行循环前
- **可操作动作**：开工前跑一次前置条件函数，返回 BLOCK 即禁止开工：

  ```text
  require_plan_preconditions(phase):
    assert phase.executor          is not empty   # Rule 25.1 Executor 字段
    assert phase.s_unit_table      is not empty   # Rule 22.6 S-unit 表（派发型 Phase）
    assert all(s.executor.strip() for s in phase.s_unit_table)  # S-unit 执行体列非空
    assert phase.scope_files       ⊆ allowed_scope              # Rule 10 scope 边界
    return BLOCK if any assert fails, else OK
  ```

- **与既有机制映射**：Rule 25.1（Executor 字段）+ Rule 22.6（S-unit 表/执行体列）+ Rule 10（Scope 变更）——三者由 `scripts/check-plan-dispatch.sh` 在计划批准时机械校验；R1 只做合并表述，**不新增检测点**。
- **失败惩罚映射**：前置条件未过仍开工 → 按 Rule 26.3「Q1 跳过 VC 复验」处置：首次单 Phase 强制回炉；会话内累计 ≥2 Phase → outcome 最高 PARTIAL。
- **开关键**：`fmea_enforce=enforce` 时 BLOCK 阻断；`warn` 时告警放行并计告警数；`off` 跳过。

### R2 FMEA 规划期预演（RPN 评分）

- **方法名**：FMEA（Failure Mode and Effects Analysis，失效模式与影响分析）——规划期预演失败模式并按风险排序
- **出处**：SAE J1739_202004（FMEA 标准，RPN = S×O×D 口径）
- **触发场景**：Phase 计划定稿、VC 表写完后（写入 task_plan.md「📊 FMEA 预演（规划期）」段）
- **可操作动作**：逐 Phase 填一行 RPN 评分表，S/O/D 各 1-10，RPN = S×O×D；**RPN>100 的行必须登记预设兜底动作**：

  | Phase | 失败模式 | S(严重度 1-10) | O(频度 1-10) | D(探测难度 1-10) | RPN=S×O×D | 预设兜底动作（RPN>100 必填） |
  |-------|---------|----------------|--------------|------------------|-----------|------------------------------|
  | Phase 2 | 子代理写偏文档结构 | 6 | 3 | 4 | 72 | —（≤100，不强制登记） |
  | Phase 6 | config 键写到 properties 外 | 8 | 2 | 7 | 112 | 回炉 jq 校验 properties + 重跑 selftest |

- **与既有机制映射**：Rule 4（决策前重读计划）→ FMEA 段 = 规划期一次性重读；Rule 11（漂移检测）→ 高 RPN 项即漂移重点监控项；Rule 21.1b → RPN>100 的 Phase 优先再拆 S-unit 以降 S/O。
- **失败惩罚映射**：RPN>100 且 Decisions Made 无兜底登记 → 终验按 Rule 26.3「Q2 压缩验证步骤」处置：强制回炉补登记；会话内累计 ≥2 Phase → 最高 PARTIAL。
- **开关键**：`fmea_enforce=off` 时模板仍保留 FMEA 段（可读），但不阻塞、不计告警。

### R3 幂等 + checkpoint.jsonl 断点续做协议

- **方法名**：幂等操作 + 检查点（idempotent + checkpoint）——把长任务切成"可重放、可从断点续做"的确定步骤
- **出处**：Lamport,《Time, Clocks, and the Ordering of Events in a Distributed System》(1978) 检查点/快照思想；Google Cloud《Designing idempotent systems》幂等设计指南（待补：文档链接）
- **触发场景**：跨会话/跨派发的长任务；主进程交接、会话中断恢复
- **可操作动作**：计划级检查点文件 `<plan-dir>/checkpoint.jsonl`，每完成一个 S-unit 追加一行（append-only；幂等：同一 s_unit 重复写取最后一条）：

  ```json
  {"ts":"2026-09-12T09:30:00Z","task_id":"v063","phase":2,"s_unit":"S1","status":"done","artifact":"skills/task-planner/references/methodology.md","sha256":"<hex>","next":"S2"}
  ```

  恢复协议：会话恢复时 Read 末行 → 取 `next` 作为 `resume_from` → 只做 `next` 及其后；已完成行（status=done）**禁止重做**。
- **与既有机制映射**：Rule 22.8（subagent-state 子代理检查点）→ **命名区分**：`subagent-state/{seq}-{agent}.md` = 子代理级检查点；`checkpoint.jsonl` = 计划级断点，粒度不同、互不替代；Rule 19（3-File 落盘）+ session-kv → 跨会话持久化通道复用。
- **失败惩罚映射**：中断恢复后未 Read 检查点、从零重做已完成 S-unit → 记为流程违规，按 Rule 26.3「Q2 压缩验证步骤」反向适用：单 Phase 回炉；会话内累计 ≥2 Phase → 最高 PARTIAL。
- **开关键**：无新增键（复用既有 Rule 19/22.8 机制）。

### R4 小批量 chunk≤3 独立验收（含 5 Whys 根因链）

- **方法名**：小批量推进（chunk ≤3）+ 5 Whys 根因追溯
- **出处**：小批量 = Lean/Toyota 单件流（待补：原始文献号）；5 Whys = Toyota 生产系统根因分析法（大野耐一）
- **触发场景**：批量类任务（Rule 18）与任一含多 S-unit 的 Phase
- **可操作动作**：
  1. 每批 ≤3 个单元，批内每单元独立三证据验收（执行记录 / 产出 Read 复核 / 验证证据），通过才发下一批。
  2. 批量 chunk≤3 与 Rule 21.1b 步级上限的映射表：

     | 维度 | 小批量 chunk≤3 口径 | Rule 21.1b 步级上限 | 统一执行值 |
     |------|--------------------|--------------------|-----------|
     | 批量单元数 | ≤3 单元/批 | — | ≤3 |
     | 文件数 | — | ≤2 文件/步 | ≤2 |
     | 代码行 | — | ≤100 行/步 | ≤100 |
     | 时长 | ≥30min 必再拆批 | ≤15min/步 | 取严：≤15min |

  3. 失败时按 5 Whys 逐层追问（现象 → 直接原因 → … → 根因，≤5 层），根因写入 progress.md Error Log；禁止停在"再重试一次"。
- **与既有机制映射**：Rule 18（批量质量门控：八字段 Batch Report / failure_rate≤5%）+ Rule 21.1b（步级 ≤2 文件/≤100 行/≤15min）+ Rule 21.4（子代理调度铁律：独立性守门，声明组并行/未声明串行，10-02）+ Rule 7（永不重复失败，5 Whys 是其取证工具）。
- **失败惩罚映射**：chunk>3 或步级超限仍派发 → 计划无效，按 Rule 26.3「Q6 批量违规未处置」依 Rule 18.3 STOP/熔断；failure_rate>5% 未 STOP → outcome 最高 PARTIAL。
- **开关键**：无新增键（复用 Rule 18/21 既有阈值）。

