# LA-1 本地技能审计：缺陷候选清单（只读审计，证据锚均实读核对）

- 审计对象：`/mnt/data/dev/task-planner-skill/skills/`（22 个技能包，核心 `task-planner`）
- 量化基线：`skills/` 5225 文件 / 84.6 MB；`task-planner` 5141 文件（98.4%）/ scripts 196 文件 / selftest 122 脚本 / `check-*.sh` 30 门；`SKILL.md` 328 行；`references/` 9 文件 1407 行；`critical-rules.md` 396 行、核心全文 20 条（编号至 117）。
- 处置：每条候选的「竟品提示位」留空，由主进程竞品对照综合填写。

### CAND-01（体量与上下文成本）
- 现象：SKILL.md 328 行，早已突破 Rule 82 自设的「≤250+边距」瘦身目标，行数钉上限被逐次抬高到 470。
- 证据锚：`/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md:186`「SKILL.md 行数钉（≤250+边距，selftest-batch-pilot.sh BP-08）」；`/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-batch-pilot.sh:71`「lines ≤470」。
- 影响：入口随每次增量膨胀，常载上下文成本持续上升且行数回归钉失去约束力。

### CAND-02（体量与上下文成本）
- 现象：frontmatter 单条 references 索引即铺列 Rules 1-117 全集与 10+ 卫星路由，入口承载过重。
- 证据锚：`/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md:9`「Rules 1-117 全集索引（核心在位 ... 其余 96 条按域归 12 卫星）」。
- 影响：与「SKILL.md 应保持精简入口」原则偏离，模型每轮消耗大量 token 于索引与路由。

### CAND-03（体量与上下文成本）
- 现象：核心文件规则标题格式混用 `### 62`/`## Rule 80`/`### 111`，机器计数需 `grep -oE 'Rule #[0-9]+'` 宽松正则才得 52 个唯一编号，`grep -cE '^#{2,3} Rule'` 仅命中 1 行。
- 证据锚：`/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md:112`「### 62 四文件罗盘...」、`:144`「## Rule 80（用户会话逐字记录...」。
- 影响：规则条数无法被单一确定性命令统计，Rule 82 声称的「规则计数钉」口径脆弱。

### CAND-04（散文条款 vs 机器门覆盖率）
- 现象：核心在位 20 条规则 vs 30 个 check-*.sh + 122 个 selftest，多条近期规则明确「判定面=LLM 行为+selftest 静态守护」，运行时无对应脚本门。
- 证据锚：`critical-rules.md:180`「判定面=LLM 行为+selftest 静态守护、零新 config 键」；`:188` 同型 Rule 83。
- 影响：规则「在位」不等于「执行期生效」，静态断言只能证明文本存在。

### CAND-05（散文条款 vs 机器门覆盖率）
- 现象：抽样 Rule 111/112（编号≥110）为纯散文条款：111 声明「L0-T 文本锚+复用现有 attest/check 门，零新脚本」，112 声明「机器面=零新增，selftest 机器化属 opt-in，仅用户显式要求才建」。
- 证据锚：`critical-rules.md:236`「机制=L0-T 文本锚+复用现有 attest/check 门，零新脚本零新 config 键」；`:263`「机器面=零新增（无新脚本/无新 config 键/无 hook）」。
- 影响：抽样 5 条近期规则中至少 2 条无专用机器门，覆盖率依赖模型自觉。

### CAND-06（散文条款 vs 机器门覆盖率）
- 现象：Rule 112 的「检索前读排除清单」由用户反馈直接催生（「改几个提示词执行十几小时」），但机制仅文本锚，无任何 grep/Glob 参数注入检查。
- 证据锚：`critical-rules.md:251`「判定面=LLM 行为+本条款文本锚，零新脚本零新 config 键零 hook」。
- 影响：明确暴露的性能痛点未被机器门兜底，复发只能靠人工发现。

### CAND-07（执行层生效性）
- 现象：SOFT_ONLY 判例——plan-state.json 全空而 task_plan.md 被手工填写时，attest 仅 WARN 不阻断（用户裁决不加拦截门）。
- 证据锚：`scripts/attest-plan.sh:87`「warn-only 空壳检测（SOFT_ONLY 信号）」；`:106`「[attest] WARN: ... SOFT_ONLY 信号；正确流程=planctl 写入+render」。
- 影响：权威源被绕过的空壳计划可全程绿灯，判例 sess_1d7e33d6 即实例。

### CAND-08（执行层生效性）
- 现象：planctl 替换 MD 未起效判例——端点三薄壳 planctl 提及=0，入口权重区不携带引擎表述致「planctl 唯一写通道」结构性不激活，用户直接手写派生视图。
- 证据锚：`SKILL.md:35`「入口权重=激活链第一环 ... 下游门全部失效（本末倒置根治）」；`:36`「唯一执行引擎与唯一写入口 = scripts/planctl.py」。
- 影响：机制写在文末 SOP 而入口无 trigger，等于执行期不生效，需反复靠注释补丁修复。

### CAND-09（执行层生效性）
- 现象：对照 Rule 116 有 fail-closed 机器门（L1-L4 + mutation），Rule 82/83 等同类 P0 确仅有 selftest 静态守护，强制强度不一致。
- 证据锚：`critical-rules.md:316`「机器门 check-lazy-refs.sh 四判定（fail-closed）」vs `:180`「判定面=LLM 行为+selftest 静态守护」。
- 影响：同为 P0 条款生效性差异巨大，执行体难以判断哪条真有门。

### CAND-10（部署链）
- 现象：默认部署槽位 5 位（zcode/claude/opencode/cursor/continue），`.agents` 明确排除、走 env 显式覆盖，属保护区规避。
- 证据锚：`scripts/smart-merge-back.sh:617`「~/.zcode/skills/task-planner:.../.continue/skills/task-planner」；`:615`「不加入 .agents（全局保护区, 走 TASK_PLANNER_DEPLOY_SLOTS env 显式覆盖）」。
- 影响：统一定位「四平台」与实际 5 位不一致，.agents 生态无默认覆盖。

### CAND-11（部署链）
- 现象：verify.sh 三态对账 11 项检查，但全量实体副本模式下 hooks 注册检查走 N/A 分支。
- 证据锚：`lib/verify.sh:12-15`「软链/薄壳/全量实体副本 三态判定」；`:26`「全量副本模式下 frontmatter hooks: 块 N/A」。
- 影响：全量副本位 hook 缺失不被 verify 发现，部署对账存在盲区。

### CAND-12（部署链）
- 现象：源改未部署=零生效判例——zcode 段为场外手加，生成器源缺段，install 会回退丢失；另有 DRIFT 假绿回归（源缺失的 DRIFT=1 被无条件置 0 吞掉）。
- 证据锚：`SKILL.md:35`「~/.zcode 段为场外手加（生成器源缺段，install 会回退丢失）」；`scripts/smart-merge-back.sh:606`「无条件 DRIFT=0 会把此处置的 DRIFT=1 重置 → 假绿回归, 已实证修复」。
- 影响：部署链历史多次出现「源码修好但端点不生效/对账假绿」，需 verify + 逐位 diff 双保险。

### CAND-13（上手/维护成本）
- 现象：init→plan→render→attest→check-complete 全链至少 6 个脚本/命令（session-catchup.ts、init-session.sh、template-catalog.sh、planctl 多子命令、render-output-example.py、attest-plan.sh、check-complete.sh）。
- 证据锚：`SKILL.md:55`「bash scripts/init-session.sh ...」；`:57`「bash scripts/template-catalog.sh list --json --scope all」；`:284`「init ... --template-json ...」。
- 影响：新用户上手面广，任一命令误用（如手工 Edit 派生视图）即触发流程无效。

### CAND-14（上手/维护成本）
- 现象：模板维护面 = 33 个 JSON 模板 + 31 个 MD variant，新增类型须三点登记 + 31 变体逐个补区块。
- 证据锚：`SKILL.md:308`「templates/json/<type>.template.json（33 个）」；`critical-rules.md:276`「全部 31 个变体 ... 新增 variant 时同步补区块（Rule 34.2 四点同步扩展）」。
- 影响：模板族任一新增需多点同步，遗漏即「主模板改了变体漏了」，靠 check-template-principles.sh 事后守护。

### CAND-15（上手/维护成本）
- 现象：selftest 122 脚本，单任务两轮全量回归 77 脚本 × 5-12s ≈ 6-15min/轮，引入指纹缓存；缓存实现曾两次出假绿/幻影 FAIL（`'0 999 999'` 被当 rc=0、3 个非标准 Total 脚本被误判零断言）。
- 证据锚：`scripts/run-selftests.sh:13`「77 脚本 × 5-12s ≈ 6-15min/轮」；`:89`「缓存文件损坏/被篡改 ... 按 rc=0 PASS 复用 → 假绿」；`:100`「assertion-guard 把零断言误判为失败」。
- 影响：回归成本高且缓存机制自身成为需要维护的缺陷面。

### CAND-16（子代理产出核查）
- 现象：verification-gate 的「验证反作弊规约」10 条严禁清单（写死期望值、空洞命令、泄露盲探针、旧证据冒充、口供式汇总等）全部是散文条款，评审动作靠 Step 3b 人工/模型自觉。
- 证据锚：`skills/verification-gate/SKILL.md:77`「验证反作弊规约（VC 编写严禁清单 ...）」；`:85`「判定必须附命令输出原文 ... 禁口供式汇总」；`:101`「评审动作（Step 3b 消费）：逐条对照本段出判定」。
- 影响：针对「子代理口供造假」的核心防线不在 enforcement 面，机械层 check-vc-nonvacuous.sh 只拦空洞命令。

### CAND-17（子代理产出核查）
- 现象：check-dispatch.sh 只查三文件路径存在性，对派发契约措辞语义盲区（子代理被明示禁写 findings.md 即实例）。
- 证据锚：`critical-rules.md:111`「守卫 check-dispatch.sh 只查三文件路径存在性，对契约措辞语义盲区」；`skills/verification-gate/SKILL.md:114`「selftest-verification-gate.sh 静态守护」。
- 影响：子代理产出造假/收窄契约的防线以静态断言+人工为主，无运行时语义门。

### CAND-18（多平台一致性）
- 现象：install.sh 标注 4 平台但实际覆盖 5 位（含 continue）；opencode/cursor/continue 靠 SKILL.md frontmatter 自注册，claude 用 register-hooks-cj.ts，zcode 明确「install.sh 不自动改写全局 config」。
- 证据锚：`install.sh:5`「--tools claude,zcode,opencode,...」；`:221`「opencode|cursor|continue）... Hooks are declared in SKILL.md frontmatter」；`:218`「zcode: hooks 由 ~/.zcode/cli/config.json hooks.events 维护 ... 不自动改写全局 config」。
- 影响：四平台 hook 注册三套机制、zcode 位需用户手工确认，跨位 enforcement 不对等。

### CAND-19（多平台一致性）
- 现象：部署位形态三态（软链/薄壳/全量副本）可机器对账，但 .agents 位无默认槽位、全量副本位 hook 项 N/A，三态并非等价可验。
- 证据锚：`lib/verify.sh:11`「三态部署模型 ... 软链/薄壳/全量实体副本」；`smart-merge-back.sh:615`「不加入 .agents」。
- 影响：跨平台一致性靠「检测到的工具」决定覆盖面，未检测位不验、.agents 位默认不部署。

---

负结果报告：已检查体量/门覆盖/执行生效/部署链/维护成本/子代理核查/多平台 7 维度；未发现模板 JSON 数量与声明漂移（SKILL.md:308 称 33 个，`templates/json/` 实测 33 个，一致）；未发现 check-*.sh 命名与注册门明显不一致；排除了「规则编号 77/78/79 缺失为跳号错误」（`critical-rules.md:145` 明示为预留未落地）；排除「.agents 位遗漏为疏漏」（`smart-merge-back.sh:615` 明示保护区主动排除）。证据锚共 38 处，均来自实际 Read/带行号 grep 定位；未核行号已按要求标注或不引用。
