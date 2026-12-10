# task-dispatch 规则 分卷 06（索引见 references/critical-rules-dispatch.md）

> 本文件由 S92 切分拆出（S92 单文件 ≤30,000B 硬门，2026-12-10 task-skillfix-p0-20261210）；条文逐字搬运，零删改；原路径保留索引/stub。
> 简介：Rule 110 任务分级×模型档位强制匹配、Rule 123 工作树隔离强制门、Rule 126 思考型工作委派与子代理技能调用。
> 触发：判定任务类别→模型档位匹配、工作树隔离门、思考型工作委派或子代理技能调用时；关键词：dispatch part06 Rule110 Rule123 Rule126 模型档位 工作树隔离

### 110 任务分级×模型档位强制匹配（P0, 2026-11-19 task-model-tier-dispatch-20261119，目标：把「任务类别→模型档位」从模型临场自判改为强制匹配契约——机械类禁用重档/创作契约模型禁出创作域/混合任务强制拆分/继承档位传染禁止/临场派发同约束，根治「纯机械操作整体丢大模型子代理」的资源滥用；判定面=LLM 行为（零新机器面，文本优先铁律 2026-10-15），机器面候选待授权；衔接 Rule 21.3/22.6/59.1/59.4/68.3/96.2/104，既有条款原文零改动）

> **Why（判例锚 sess_a7eb0603-cbcc-4be1-9072-03d1692b7073，2026-11-19 用户裁决）**：agent_4224ef20（2026-11-18T23:25Z）以 article-content-editor + `deepseekv4anthropic/deepseek-v4-pro` 执行「删 1 句重复句 + 8 步机械操作」（定位备份 .pre-recheck-886d / 写替换脚本 / sha256 双写 / 双文件同步替换 / gate --strict / push posts update / API 回读校验 / 报告+探针复验）——实际文字变化仅 -7 词（-0.60%，1173→1166），其余 8/9 步骤为纯机械操作却整体占用创作契约级大模型；agent_4f8cfac1（2026-11-14T22:12Z）同模型执行「data 块卫生比对」同病。既有分档条款未防住的三环：① Rule 96.2 触发面仅计划期 S-unit 表，判例为**执行期临场派发**绕过（article-generation plans/task-coffee-gate-repair-20261113/task_plan.md 无对应 S-unit）；② 无可操作任务分类判据，「删 1 句」按表面动作名被判作编辑类；③ 契约模型边界（agent-model-tiering 2026-08-27 用户裁决：deepseek-v4-pro=article-writer **内容创作契约专用**）仅存记忆文件，未进规则体系，跨项目无约束力。用户原话：「有哪一步是真正的内容创作 完全是被滥用 必须纠正 这种方案导致模型被大量浪费」。

110.1 **任务三分类与产出物判定基准（classification by deliverable）**：每个 S-unit / 临场派发任务在选档前必须先分类，**判定基准=产出物（deliverable），禁止按表面动作名判定**：
- **机械类（mechanical）**：产出物不新增、不修改任何自然语言文字语义——定位/备份/校验和（sha256）/字符串或 JSON 字段替换/文件搬运/格式转换/批量 IO/跑门（gate/lint/test 执行）/API 推送（push/update）/回读比对/探针复验/对账/词面统计/机械报告汇总/按既定 SOP 的簿记。判例：「删 1 句重复句」表面为编辑动作，但其 S-unit 产出物 = -7 词删除 + 8 项机械产物，机械步骤占比 8/9 → 判机械类（且按 110.3 应拆分）。
- **判断类（judgment）**：需要理解/取舍/推理但产出物非自然语言创作——调试归因/方案审查/选型/拆分设计/代码逻辑修改/风险判定/裁决辅助。
- **创作类（creative）**：产出物为新增或修改自然语言文字语义——撰写正文/改写重构表达/润色/翻译/AI 痕迹净化/按审查意见逐条改写既有文字（用户口径 2026-11-19：「只有撰写文章或者修正文章文字部分使用」大模型）。

110.2 **档位强制匹配与契约模型边界（tier matching & contract-model boundary）**：分类后按 96.2 三档表强制匹配，**禁跨类选档**：机械类→轻档（haiku-1/mini，agent-model-tiering 既有约定）；判断类→中档（sonnet-1）；创作类→重档合法。**契约模型边界条款（升格记忆约定为规则）**：内容创作管线契约模型（如 article-writer 的 deepseek-v4-pro）**仅限产出物=自然语言文字语义新增/修改的 S-unit**；机械类与判断类步骤禁用契约模型——即使该 agent（如 article-content-editor）绑定该模型，其任务面内混入的机械步骤必须按 110.3 拆出改派低档执行体，禁止"顺带用同一个重档 agent 把机械活也干了"（本条直接堵判例滥用形态）。

110.3 **混合任务强制拆分（mixed-task split mandate）**：单个 S-unit 或临场派发 prompt 内步骤枚举混合 ≥2 个类别（如「删 1 句+sha256+替换+push+回读」= 创作/机械混合）→ **必须拆成类别纯一的多个 S-unit**，各自按 110.2 匹配档位派发，禁止混合单元整体派出。与 Rule 59.1 三值门互补：59.1 量体量（Nf/Nl/Nmin），本条量**类别**——体量达标但类别混合同样回炉。拆分判定锚=逐步骤产出物词面（哪些步骤产出文字语义变化、哪些只产出机械产物）；**任一步骤属创作类即触发本条拆分义务**（未拆分而整体按单一类别派出=违规），占比口径仅用于审计叙述。

110.4 **继承档位传染禁止（inheritance contagion ban）**：机械类 S-unit **禁止以"继承"（Rule 22.6 继承=Phase Executor）获得重档执行体**——Phase Executor 为重档（含创作契约模型）时，其 S-unit 表内的机械类行必须逐行写具体低档执行体（如 `cli-executor-agent(mini)`/`code-assistant(haiku-1)`），"继承"仅对与 Phase Executor 同类别的行合法。判断类同理禁继承重档创作契约模型。

110.5 **临场派发同约束（ad-hoc dispatch parity）**：执行期未预排 S-unit 的临场 `Agent()` 派发（96.2 触发面之外）与本规则同等受约束：派发前主进程必须先按 110.1 分类并在 prompt 首行留痕 token `[tier-class:mechanical|judgment|creative]`（零机器面下的最小可审计形态：token 进 prompt 文本可 grep 可审计，未来机器拦截的挂载点）；机械/判断类禁传重档 model 参数与创作契约模型 agent。本条堵 96.2 计划期触发面漏洞（判例 886 修复即临场派发绕过）。

110.6 **例外与争议判定（edge adjudication）**：类别争议按「产出物的自然语言文字语义是否变化」单一判据裁决——语义变化=创作类；仅删除/搬运/校验/格式重排（语义不变）=机械类；修改代码逻辑/配置语义=判断类。拿不准时从低档起派，失败走 22.3 兜底链升档（拆细先于升档），禁止"预防性升档"。例外（如单条 S-unit 确需跨类原子完成，例如文字修改与替换必须同事务）须在 task_plan Decisions 登记理由+类别占比。**判定对象=任务目标物**（文章正文/代码/配置等交付物）；过程性报告/日志/checkpoint 文本不属本判据「产出物」，防机械报告被误判创作类而预防性升档。

110.7 **管辖边界与机器面声明（jurisdiction & mechanism）**：本条为 Rule 21.3（执行一律低档）/96.2（计划期正向档判）/59.4（超档拆细）/68.3（组内异构）/104.2（使用点显式标注）的**任务类别匹配强化层**——只加「分类判据+档位匹配+拆分/继承/临场三堵点」，不改写被引条款判定语义，冲突时以被引条款为准。零新 config 键/零新脚本/零新 selftest 断言（文本优先铁律）；机器面候选（check-dispatch.sh 对 `[tier-class:` token 与 model 参数的冲突校验）登记为**待授权项**，未经用户显式授权不实施。


---
<!-- ===================================================================
  迁移批次：task-satellite-migration-20261207（2026-12-07）
  来源：task-planner/references/critical-rules-part01..08.md 核心规则条文
  说明：以下 Rule 条文逐字搬迁，未改写；每块前注释标注来源分卷。
  =================================================================== -->

<!-- migrated from task-planner/references/critical-rules-part06.md -->

#### Rule 123 工作树隔离强制门（P0, 2026-12-01 task-worktree-gate-hardening-20261201；治理目标：根治「判定按自报体积、shell 换通道绕过、仓外部署位零门禁」三缺陷）

**建制（为什么有这条）**：判例 `sess_c451b1bb-479c-4e3a-b745-31a90daf72a9`（/mnt/data/dev/StoryLab）：Write/Edit 被 hook 拦下后改用 shell 落盘，在 `main` 主工作树直改 `AGENTS.md` 与 `.zcode/skills/**`（8 改 2 新），全程未建 worktree；原判定只看文件数/行数/delivery 且三者自报，门又埋在 `check-scope.sh` 早退链末端，有计划的新会话天然绕过。

- **123.1 路径类别优先**：`PROTECTED`（任一路径含 `skills/` 段；`AGENTS.md`/`CLAUDE.md`；`$HOME` 下 `.zcode|.agents|.claude|.cursor|.config/opencode` 的 `skills/|agents/|commands/`；`settings*.json`、`cli/config.json`、`.mcp.json`）与 `IMPL`（`.sh/.py/.ts/.cjs/.js/.json/.yaml/.yml/.toml/.ini/.conf`）**无条件 REQUIRED**，与行数、文件数、后缀无关；`LEDGER`（`plans/` 段、`.planning/` 段〔计划工作记忆载体，2026-12-07 task-slow-exec-fix-20261207 增：sess_89046d41 判例 ≥3 行 .md 被误判 DOCDELIVERY 每写必拦〕、`tmp/`、`output/`、`.cache/`、gitignore）与 ≤2 行非交付 `DOC` 为 EXEMPT；`UNKNOWN` → REQUIRED（fail-closed）。
- **123.2 输入不得自报**：判定取自真实目标路径；调用方传入的 `--lines/--delivery/--files` 只作加重信号，永不作为豁免依据；分类不明一律按需隔离。
- **123.3 通道全覆盖**：`Write/Edit/ApplyPatch` 与 `Bash` 写操作（重定向、`tee`、`sed -i`、`cp/mv/install` 目的位、`dd of=`、`truncate`、`ln`、`git apply`、`patch`）同等受 `check-worktree-gate.sh` 门控；**换工具不改变判定**。
- **123.4 豁免唯一通道**：① 目标路径位于其所属仓的 linked worktree 内；② 用户终端执行 `allow-direct.sh on --confirm-user-requested` 生成的 30 分钟令牌（`<plan>/.allow-direct`，ledger 留痕）。agent 不得自助生成令牌；项目自有写入通道（`install.sh`/`smart-merge-back.sh`/`planctl.py`/`todoctl.py` 等）由门白名单放行。
- **123.5 绕过即投毒事件**：以 shell/cp/sed 等通道规避本门完成的写入，按投毒事件处置——`progress.md` 登记 `[worktree-violation]`，`check-complete.sh` 的 WORKTREE-CLOSE 门阻断 `COMPLETE`，直至补建 worktree 并合并，或 `isolation.merge_back=EXEMPT:<理由>` / ledger 留 `allow_direct` 记录。
- **123.6 门链脚本不可豁免**：`check-worktree-required.sh`、`check-worktree-gate.sh`、`zcode-pretooluse.sh`、`check-scope.sh`、`check-complete.sh` 自身的修改同样 REQUIRED，禁止列入 `check-scope.sh` 的 basename 豁免表。
- **123.7 机制与判别性验证**：判定器 `scripts/check-worktree-required.sh --paths`；执行门 `scripts/check-worktree-gate.sh`（独立 PreToolUse 执行点，不进 check-scope 早退链）；终验 `check-complete.sh` WORKTREE-CLOSE 扩展；selftest `selftest-worktree-required.sh`（含 PROTECTED/UNKNOWN/mutation）+ `selftest-worktree-gate.sh`（Write/Edit、`sed -i`、heredoc、白名单、令牌、worktree 六通道判别）。零新 config 键；部署位生效须部署 + `lib/verify.sh` 对账（Rule 120.7）。判定器含 mtime/size 键判定缓存（2026-12-07 task-slow-exec-fix-20261207：可选性能层、fail-open、TTL 300s，键含脚本自身 mtime 升级即失效；实测命中省 ~18ms/次；语义零变化由 selftest-worktree-required 全量断言+W-M1 mutation 判别兜底）。
- **123.8 响应形态=主动补全（2026-12-04 task-wtg-autoprovision-20261204；2026-12-07 task-slow-exec-fix-20261207 修订 task-id 解析）**：命中 REQUIRED 时门主动 `git worktree add <主仓根>/tmp/worktrees/<task-id> -b wt/<task-id> HEAD`（task-id=活跃计划目录名，**2026-12-07 修订：删除「无计划回退 `auto-wt-<时间戳>`」与 `_resolve_plan_dir` 的 `ls -t` mtime 回退——mtime 最新≠当前 session 任务，sess_89046d41 判例曾把自动建树建到不相干旧任务名下；PLAN_DIR 缺失时拒绝建树，走提示词降级并指引先 init 计划或显式 `--plan-dir`，拦截语义（rc=2）不变**；已注册同名树直接复用；冲突加 `-2` 后缀重试一次；全程零删除/零清理动作，失败 fail-open 降级），文案=「已自动补全+切树指引」，ledger 记 `auto_provisioned`；非 git 目标或建树失败 → 提示词降级（解析好真实路径的完整命令，allow-direct 兜底保留），ledger 记 `provision_failed`。判定面 123.1-123.4 语义零改动；判别面=selftest-worktree-gate N-01..N-04（建树/复用/降级/mutation 四态）。

<!-- migrated from task-planner/references/critical-rules-part06.md -->

#### Rule 126 思考型工作委派与子代理技能调用（P0, 2026-12-03 task-analysis-delegation-20261203）

**建制（为什么有这条）**：用户裁决「把分析/调研/提案派入子代理，并用 brainstorming 做结构化分析」，批准方案 B=Rule 126 + A1 内置步骤 + 可部署伴生体。实测证据：子代理内 `Skill("brainstorming")` 返回 `Skill name is ambiguous for subagent`（名称解析失败）；父进程在任务书给 SKILL.md **绝对路径** + 子代理**首动作 Read** 该路径可行（Rule 59.2 伴飞先例）；`~/.zcode/skills/brainstorming/SKILL.md:11/14/29` 要求逐问用户、逐段等批准、写完 spec 再复核，交互式流程在隔离子代理内会挂起。本条把五类思考型工作默认派发、Read-escort 默认注入、headless 契约与反作弊判据制度化：避免主进程亲自展开分析链挤占上下文（宪法 §一），也避免「假委派」冒领 PASS。

- **126.1 类别默认派发（P0）**：根因/方案/调研/提案/审查五类思考型工作默认派子代理；主进程只收 ≤10 行摘要 + ≥1 证据锚（`file:line`／命令→关键输出／探针原文），禁主进程亲自展开分析链。What=五类默认派发 + 回执上限；Why=主上下文稀缺（宪法 §一），长链分析挤占规划与门控带宽。判据命令：`grep -nF '126.1' skills/task-planner/references/critical-rules-part05.md` 命中；抽查回执摘要 ≤10 行且含 ≥1 锚。
- **126.2 Read-escort 为默认（P0）**：派发任务书必须给技能 SKILL.md **绝对路径**并规定子代理**首动作 Read** 该路径（沿用 Rule 59.2 伴飞注入、21.6.5 映射表）；`Skill()` 调用仅在本会话**实测确认可用**时允许，禁把单点成功泛化为通用特例。What=路径+首动作 Read 的伴飞注入；Why=子代理 Skill 名称解析实测失败（`Skill name is ambiguous for subagent`），Read 是唯一全 agent 可泛化通道。判据命令：`grep -nF 'skill_read_path' skills/task-planner/references/analysis-delegation.md` 命中；任务书 §2 含绝对路径与「首动作 Read」字面。
- **126.3 brainstorming headless 契约（P0）**：方法论生效（探索上下文 → 2-3 方案+权衡 → 推荐+反例 → 可证伪验证），跳过该技能「逐问用户/逐段等批准/写 spec 后等复核/自动转 writing-plans」四个交互动作；回执 ≤10 行含方案/权衡/推荐/反例，**审批上移父进程**，未由父进程转呈用户获批前禁落实现。What=headless 结构化分析 + 审批上移；Why=交互式技能在隔离子代理内无法等待用户输入，实现动作须由父进程按 Rule 25/59 门控。判据命令：`grep -nF 'headless' skills/task-planner/references/analysis-delegation.md` 命中，回执四要素齐且无 `writing-plans` 调用。
- **126.4 A1 登记（P0）**：分析委派完成须写 `[analysis-delegation:PASS]` 或 `[analysis-delegation:N/A]`（附理由）到 findings/tags，并落 `analysis-delegation.json`（JSON 数组，每条字段以计划 `output_examples` 的 EX-A 为单一事实源：`class`/`executor`/`skill`/`skill_read_path`/`first_action`/`mode`/`result_ref`/`status`；`skill_read_path` = 任务书给出的 SKILL.md 绝对路径，`first_action` = `Read(skill_read_path)`）；存量计划无该锚 fail-open 放行，不追溯判违规。What=EX-A 字段 JSON 登记 + 双态标签 + 存量兼容；Why=「派没派、读了哪个技能、产出在哪」须可机器对账，禁靠口述；**与计划 output_examples EX-A 单一事实源对齐（2026-12-03 task-analysis-delegation-20261203）**，消除第二套字段口径。判据命令：`grep -nF '[analysis-delegation:' findings.md` + `python3 -m json.tool analysis-delegation.json >/dev/null` + `python3 -c 'import json;d=json.load(open("analysis-delegation.json"));assert all(all(x.get(k) for k in ("skill_read_path","first_action","result_ref")) for x in d)'`（三字段非空）。
- **126.5 通用性与互认（P0）**：类别→技能注册表放 `references/analysis-delegation.md`（开放表，机制零写死类别/技能名，项目侧只声明清单）；与 Rule 59.2 伴飞注入、59.3 执行前技能扫描、21.6.5 伴飞映射表互认——复用既有派发/伴飞消费链，零新机器门、零新 config 键。What=注册表外置 + 既有链复用；Why=禁把 brainstorming 写死为唯一技能，禁形成第二套口径。判据命令：`test -f skills/task-planner/references/analysis-delegation.md && grep -nE '59\.2|59\.3|21\.6\.5' skills/task-planner/references/analysis-delegation.md` + 通用面三问自检表在位。
- **126.6 反作弊（P0）**：无回执路径（`<plan-dir>/subagent-state/<seq>-<agent>.md` 或等价回执锚缺失）、无「首动作 Read」证据（任务书与回执均无 `skill_read_path` 与 Read 输出引用）→ 记 `[analysis-delegation:FAIL]`，等同未委派；禁主进程代写回执/补路径，禁以子代理自报为证据（Rule 25.4/103.6）。What=双锚缺失即 FAIL；Why=防「假委派」冒领 PASS。判据命令：`grep -nF '[analysis-delegation:FAIL]' findings.md` 命中即拒收；`test -f <回执路径>` + `grep -nF 'skill_read_path' <回执路径>` 双验。
