# task-planner-skill 技能缺陷审计报告（竞品对照驱动）2026-11-28

- 审计对象：/mnt/data/dev/task-planner-skill/skills/（22 技能包 5225 文件；task-planner 占 5141=98.4%）
- 证据链：竞品档案 7 份（competitor-*.md，来源均真实抓取）+ 三仓深读（competitor-deepdive.md）+ 本地 19 候选 38 锚（local-audit.md，锚经主进程 SPOTCHECK 实读复核）
- 竞品集：Superpowers / BMAD-METHOD / claude-task-master / GitHub Spec Kit / Agent OS / OpenSpec / Anthropic 官方 Agent Skills
- 总判断：**JSON 权威源+planctl+attest 门链+规则级 selftest 四件套为竞品所无（领先面）；核心缺陷=「文本声明强、运行时强制弱」+上下文工程落后官方标准**

## 对照矩阵（本项目 vs 竞品关键面）
| 维度 | 本项目 | 竞品最佳实践 | 差距 |
|---|---|---|---|
| 状态权威源 | plan-state.json+planctl（唯一写入口） | task-master tasks.json 同路线 | 持平（本项目更强门链） |
| 入口精简 | SKILL.md 328 行、上限被抬到 470 | Superpowers 20KB 字节硬门；官方 <500 行 ideal | 落后（无字节钉） |
| 上下文分级 | 无 token 分档 | task-master tool tier 5k/10k/21k；官方三级披露 | 落后 |
| 规则强制 | 20 核心规则 vs 30 门，散文条款多 | 官方 eval 双基线；Spec Kit checklist 门 | 落后（生效性不一） |
| 部署对账 | verify.sh 11 项三态 | BMAD installer 重灾区（反证方向正确） | 有盲区 |
| 分发 | 5 部署位手工闭环 | Superpowers marketplace 单点 | 维护成本高 |

### DEF-01（P0）散文条款多、运行时机器门少——规则「在位≠生效」
- 现象：核心 20 条规则中多条近期规则明写「判定面=LLM 行为+selftest 静态守护、零新脚本」，无运行时门；SOFT_ONLY 空壳计划（JSON 全空、MD 被手写）仅 WARN 不阻断，判例 sess_1d7e33d6 全程绿灯。
- 本地证据：skills/task-planner/references/critical-rules.md:180、:188（判定面=LLM 行为）、:236/:263（Rule 111/112 零新脚本）；scripts/attest-plan.sh:87-106（warn-only 空壳检测，SPOTCHECK-2 实读命中）
- 竞品对照：Superpowers 有真机器门——SKILL.md 20,000 字节硬门（tests/skill-size，因果=compaction 截断 #2481）+ skill-layout 静态门（github.com/obra/superpowers）；官方 skill-creator 把 eval 设为一等公民（https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills）
- 改进方向：P0 散文条款逐条升级 fail-closed 门或显式降级为「指引」并摘 P0 标；SOFT_ONLY warn→enforce 需用户重新裁决（原 warn 是用户裁决，推翻须授权）

### DEF-02（P0）子代理反作弊防线不在 enforcement 面
- 现象：verification-gate「验证反作弊规约」10 条严禁清单（写死期望值/口供式汇总/旧证据冒充等）全为散文，评审靠模型自觉；check-dispatch 只查三文件路径存在性，对契约语义盲区。
- 本地证据：skills/verification-gate/SKILL.md:77、:85、:101；critical-rules.md:111（守卫语义盲区自认）
- 竞品对照：task-master issue #1646=「.docx 二进制直传 API、鉴权失败仍报 11 tasks generated successfully」——结构化成功≠语义成功，须绑退出码+输出证据+语义校验三件套（github.com/eyaltoledano/claude-task-master，issues API 抓取）；BMAD story checklist 用 fresh-context 重读 epics/git history 专防谎报完成（docs.bmad-method.org）
- 改进方向：反作弊规约机器化（判据哈希锁+盲探针自动注入+口供词频检测），check-dispatch 增语义关键字校验

### DEF-03（P0）SKILL.md 入口膨胀、行数钉逐次失守
- 现象：实测 SKILL.md=328 行（主进程 wc 实测）；自设「≤250+边距」目标后上限被逐次抬高：300→305→311→450→470（9 次注释链）；frontmatter 单条索引铺 Rules 1-117 全集+10+ 卫星路由。
- 本地证据：skills/task-planner/SKILL.md（328 行实测+SPOTCHECK）；scripts/selftest-batch-pilot.sh:66-71（上限抬升注释链+lines≤470）；SKILL.md:9
- 竞品对照：官方三级渐进披露=metadata ~100 词常驻/body 触发载入 ideal <500 行/resources 按需（同上 anthropic 博客，抓取原文）；Superpowers 用字节硬门防 compaction（github.com/obra/superpowers）
- 改进方向：行数+字节双钉改 enforce 且禁「抬高上限式修复」；索引收敛为路由指针（只留域名+编号段，不铺全集）

### DEF-04（P1）上下文工程无 token 预算分级
- 现象：references/ 9 文件 1407 行一次性结构、工具面无分档；任一会话载入整门链指令（本次会话实测 init 后规范基线 27 行 SRC 全表注入）。
- 本地证据：SKILL.md:9（全集索引）；references/ 1407 行（local-audit.md 量化基线）；本次会话 task_plan.md:117-148（27 行 SRC 表渲染注入）
- 竞品对照：task-master MCP 工具三档 core(7)~5k/standard(15)~10k/all(36)~21k tokens 按 token 预算裁剪（https://tryhamster.com/docs/taskmaster/capabilities/task-structure）；官方三级披露同构理念
- 改进方向：工具面/文档面按 L0/standard/heavy 档分级披露（懒加载已有雏形，缺的是「档位」显式契约）

### DEF-05（P1）部署对账存在盲区、漂移史多发
- 现象：verify.sh 三态对账 11 项，但全量实体副本位 hooks 检查走 N/A 分支=盲区；历史上「源改未部署=零生效」「DRIFT 假绿」（源缺失时 DRIFT=1 被置 0）均实证过；.agents 位无默认槽。
- 本地证据：skills/task-planner/lib/verify.sh:26（hooks N/A）；scripts/smart-merge-back.sh:606（DRIFT 假绿）、:615（.agents 排除）
- 竞品对照：BMAD installer 是 issue 重灾区（#1962 --yes 生成字面量目录、#2367 stale cache 静默部署、#2394 部分选项失效；github.com/bmadcode/BMAD-METHOD issues API 抓取）——印证部署链必须逐位 diff 判向+失效缓存+对账，本项目方向对但盲区未闭合
- 改进方向：全量副本位补 hook 存在性检查；install.sh 部署后自动逐位 sha256 对账输出（人工对账升级机器对账）

### DEF-06（P1）规则标题格式混用→计数口径脆弱
- 现象：核心文件规则标题混用 `### 62`/`## Rule 80`/`### 83` 三形态，`grep -cE '^#{2,3} Rule'` 仅命中 1 行，规则数无法被单一确定性命令统计。
- 本地证据：critical-rules.md:112（### 62）、:144（## Rule 80）、:188（### 83）（LA-1 CAND-03 实锚）
- 竞品对照：Spec Kit 规范文档全结构化（spec-driven.md 机器可读章节，github.com/github/spec-kit）；BMAD module.yaml 声明式清单（docs.bmad-method.org）
- 改进方向：统一 `## Rule N` 锚+计数 selftest 钉（一次机械归一+守护即可，改动面小）

### DEF-07（P1）模板/规则多点登记维护面大
- 现象：33 个 JSON 模板+31 个 MD variant，新增类型须三点登记（template-mapping/plan-writer 映射/模板节），任一遗漏=「主模板改了变体漏了」（efd03cc3 判例即此类半成品）。
- 本地证据：SKILL.md:308（33 模板）；critical-rules.md:276（31 变体同步）；plans/task-cleanup-alignment-efd03cc3 判例（MEMORY 索引可溯）
- 竞品对照：BMAD 声明式源 bmad-modules.yaml+module.yaml/module-help.csv 驱动 installer 生成 skill 与 help catalog，新增模块零改 installer（docs.bmad-method.org/start/how-bmad-works/）
- 改进方向：模板注册表数据驱动派生（与 Rule 115 声明源通用消费同构），把「多点登记」收敛为「单源+派生」

### DEF-08（P2）selftest 回归成本高且缓存自身成缺陷面
- 现象：77 脚本×5-12s≈6-15min/轮全量；缓存机制曾出「'0 999 999' 被当 rc=0 假绿」「非标准 Total 被误判零断言幻影 FAIL」两型缺陷（已修但缓存仍是维护对象）。
- 本地证据：scripts/run-selftests.sh:13、:89、:100（LA-1 CAND-15 实锚）
- 竞品对照：官方 skill-creator 评测范式=每 case 并发双基线（带/不带 skill）+客观 assertions，小而准（github.com/anthropics/skills skill-creator SKILL.md）；OpenSpec 刻意无阶段门轻量化（github.com/Fission-AI/OpenSpec）
- 改进方向：分层 selftest（P0 热集 ≤3min 供日常/全量供发布），关键门补双基线 eval

### DEF-09（P2）跨平台 hook 注册三套机制不对等
- 现象：zcode 位 hooks 由全局 config.json 维护且 install.sh 明确不自动改写；opencode/cursor/continue 靠 SKILL.md frontmatter 自注册；claude 用 register-hooks-cj.ts——三套机制 enforcement 不对等，zcode 位需用户手工确认。
- 本地证据：skills/task-planner/install.sh:218、:221（LA-1 CAND-18 实锚）
- 竞品对照：Superpowers 经官方 marketplace/plugin 单点分发，hook 随包安装一致（github.com/obra/superpowers）；BMAD installer channels 测试覆盖（github.com/bmadcode/BMAD-METHOD）
- 改进方向：hook 注册状态机纳入 verify.sh 三态对账（每位输出注册机制+生效性判定）

### DEF-10（P2）上手链长+隐性契约多（本次会话活判例）
- 现象：init→plan→render→attest→check-complete 链 ≥6 脚本；planctl 各节 schema 字段互异且未文档化（本次会话实测 7 类字段试错：requirements text/vc、goals name、phases name、scope_limits allow/deny、decisions decision、delegations status 枚举、s_units 须 S<n> 否则 check-plan-dispatch.sh 不识别）；render 将 VC 命令中 `|` 转义为 `｜`，视图层判据命令不可直接复跑。
- 本地证据：本会话 planctl 拒写报错序列（可复现：add --section goals --json 含 vc 字段即报「未知字段 vc」）；plans/task-skill-defect-audit-20261128/task_plan.md:55、:57（VC 命令内 ｜ 实例）；SKILL.md:284（init 多参）
- 竞品对照：task-master CLI/MCP 双接口帮助自文档化+Zod schema 校验错误信息（RA-2 深读）；OpenSpec 两命令极简流程（github.com/Fission-AI/OpenSpec）
- 改进方向：planctl --help 输出每节字段表；S-unit 命名约束写入模板与 init 提示；render 表格转义豁免判据列（保命令可复跑）

## 结论与优先级
- P0 三条（DEF-01/02/03）共同根因：**机制声明层强、执行强制层弱**——与竞品差距集中在「门的真实性」而非「条款的数量」。
- P1 四条（DEF-04/05/06/07）= 上下文工程与维护面，对照官方三级披露与 BMAD 声明式可收敛。
- P2 三条（DEF-08/09/10）= 成本与体验，多为可独立小任务。
- 证据边界声明：竞品 issues 编号取自 GitHub API/zread 摘要（原始正文未逐条读取，档案内已标注）；官方 docs.claude.com 地区受限改抓官方博客（降级链留痕）。