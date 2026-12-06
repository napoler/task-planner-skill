# 方案对比卡 — 契约写入主体分型通用机制（task-contract-writer-split-20261207）

> Rule 132 方案对比卡（brainstorming 承接物，2026-12-07）。
> 判例：用户 2026-12-07 原话（user-session-log.md #1）指认「加载期固定格式契约」区块与 planctl 唯一写入口架构矛盾。

## 1. 背景与根因（已实证）

- 架构口径：planctl 唯一写入口，四文件 render 派生，模型禁手写（SKILL.md 核心执行引擎段；plan-writer.md:152「MD 非直接写入面」）。
- 实测矛盾：19 条契约（spec/format-contracts.json）**无 writer 字段**，全部以 md 行级正反例在加载期教学模型；enforced_by 全部为 12 个事后门脚本，planctl 入口零校验（planctl.py/lib 全文 S[0-9] 零命中）。
- 区块成本：SPEC-INLINE 5,687 字节/每会话加载必付（compact-recovery 整文重内联）；12-05 判例（SU1 拒锁返工）证明返工环真实存在。

## 2. 候选方案与权衡

| 方案 | 内容 | 权衡 |
|---|---|---|
| A 全机制（推荐，已批准） | 契约加 writer 三型分型（render/data/agent-text）+ entry_check 通用通道下沉 planctl add/set 入口校验（拒收报错内嵌 good 示例）+ SPEC-INLINE 分流瘦身 ≤2000B + selftest 防回归 | 根治加载成本+返工环；格式学习发生在 CLI 报错点；工作量大（4 S-unit） |
| B 最小步 | 仅契约加 writer 字段+SPEC-INLINE 瘦身 | 加载成本立降；但入口零校验不变，SU1 类坏值仍到 attest 才爆，返工环保留 |
| C 暂不改造 | 只留诊断报告 | 零风险零收益；矛盾持续发酵（每会话 5.7KB+诱导手写+返工环） |

**推荐理由**：只有 A 同时消除「加载期教学错配」（writer 分型）与「入口零校验」（entry_check 下沉）两个主断点，且机制通用（任何新契约落入分型+入口通道，不特化单案例，对齐 AGENTS.md §2.6 通用性铁律）。

## 3. 用户裁决（2026-12-07）

AskUserQuestion 拍板：**「全机制立项（Recommended）」**（原话锚 user-session-log.md #2）。
本卡即 B6 设计通道激活的承接物（[sp-activate:brainstorming] artifact=本文件）。

## 4. 机制设计（A 方案定稿）

- **writer 三型语义**：render=四文件区块由 render 产出，模型零接触（区块不出行级正反例）；data=模型经 planctl add/set 供值，entry_check 入口校验（pattern+message 内嵌 good 示例）；agent-text=模型/子代理真手写文本（回执块 8 字段、evidence 痕迹头、sync-cleanup 处置行——SPEC-INLINE 保留正反例+消费时机指针）。
- **entry_check 通用通道**：format-contracts.json 契约条目声明 entry_check{section,field,pattern,message}；planctl add/set 时对命中分节/字段的值跑 pattern，rc≠0 输出 `[planctl] 入口校验拒绝写入: <section>.<field>=<value> 不匹配契约 <id> 入口正则 <pattern> —— 正确形态示例: <good>`；契约 JSON 是唯一事实源（与机器门同源原则延伸到入口）。
- **分流渲染**：spec-contract.py render_block 按 writer 分流——render 型→禁令行+供值速查聚合；agent-text→保留正反例表行+消费时机指针；check 同步校验瘦身面。
- **防回归**：selftest-contract-writer-split.sh 三断言（§R4）；run-selftests registry 登记。

## 5. 影响面与风险

- 影响文件：format-contracts.json、spec-contract.py、planctl.py（+lib/planctl_entry_check.py 新模块）、SKILL.md/install-stub.sh（sync 产物）、新 selftest+registry 行。
- 风险：分型误判（agent-text 误标 render → 契约教学消失）→ FMEA-1 已登记，fallback=S1 逐条消费链核验+selftest 断言 agent-text 契约仍在区块；存量部署位漂移 → VC5 install 对账。
- 不做清单：不改 templates/；不重构 check-* 门脚本正则；不做网络调研（内仓出口 RES-NET1）；不动部署位直写面。
