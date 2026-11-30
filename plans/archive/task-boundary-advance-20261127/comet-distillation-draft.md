# Comet 蒸馏清单（Phase 1）

> 调研方式：`curl -sS -L --max-time 30 -o <file> -w 'http=%{http_code} bytes=%{size_download}'` 实抓 Mintlify markdown 端点 + 本地技能文件只读。所有结论均带可复查来源锚；本文不修改技能源码、不跑 install/deploy/git 写操作。

## 抓取证据

| # | URL | HTTP | bytes | 备注 |
|---|---|---|---|---|
| 1 | https://docs.comet.rpamis.com/zh/native/continuation-and-checkpoints.md | 200 | 5325 | 任务推进与中断恢复；正文 55 行 |
| 2 | https://docs.comet.rpamis.com/zh/native/safety-and-recovery.md | 200 | 9137 | 运行时保护与故障恢复；正文 81 行 |
| 3 | https://docs.comet.rpamis.com/zh/native/decision-ownership.md | 200 | 6693 | 哪些决定需要你确认；正文 72 行 |
| 4 | https://docs.comet.rpamis.com/zh/native/artifacts-and-state.md | 200 | 5383 | 原指令写作 `docs.comer`，按用户括注正名为 `docs.comet` 实抓；未请求 typo 域名 |
| 5 | https://docs.comet.rpamis.com/llms.txt | 200 | 2831 | 官网索引入口（补漏用） |
| 6 | https://docs.comet.rpamis.com/_llms/zh/0-5-7.txt | 200 | 33288 | 中文 144 页索引（据其定位补抓页） |
| 7 | https://docs.comet.rpamis.com/zh/concepts/auto-transition.md | 200 | 11840 | 补抓：Classic 阶段推进 vs 自动衔接、`NEXT` 三态 |
| 8 | https://docs.comet.rpamis.com/zh/concepts/decision-points.md | 200 | 16871 | 补抓：五阶段 10 个停顿点与通用协议 |
| 9 | https://docs.comet.rpamis.com/zh/scripts/comet-guard.md | 200 | 1913 | 补抓：guard 检查 / `--apply` 推进 |
| 10 | https://docs.comet.rpamis.com/zh/cli/resume-probe.md | 200 | 9428 | 补抓：只读恢复探测与四态路由 |
| 11 | https://docs.comet.rpamis.com/zh/scripts/comet-state.md | 200 | 3101 | 补抓：`next` 输出与选择绑定 |

失败页：无。11 次请求全部 200；未发生 404，因此没有走 HTML 降级链。

本地补漏（全部存在，只读，`wc -l -c` 核对）：

| 文件 | 行数 | bytes |
|---|---|---|
| /home/terry/.zcode/skills/comet-classic/SKILL.md | 292 | 20974 |
| /home/terry/.zcode/skills/comet-open/SKILL.md | 290 | 20298 |
| /home/terry/.zcode/skills/comet-build/SKILL.md | 290 | 18247 |
| /home/terry/.zcode/skills/comet-verify/SKILL.md | 213 | 12982 |
| /home/terry/.zcode/skills/comet-classic/reference/classic-layout.md | 34 | 2432 |

> 原指令中两处乱码路径（`/home/taskPlanner 2>/dev/null ...`、`/home/terry/.zcode/sskills ...`）已按其自述正名为 `comet-build/SKILL.md` 与 `comet-verify/SKILL.md` 读取，未尝试乱码路径。

## 蒸馏清单表

| 机制名 | 来源锚（URL#段落 或 本地文件:行号） | 机制要点 | 对 task-planner 的映射建议 | 采纳判定 |
|---|---|---|---|---|
| ①跨阶段写入拦截 / 阶段守卫推进 state 文件 | https://docs.comet.rpamis.com/zh/native/safety-and-recovery.md#阶段感知的文件变更拦截机制 （md 17-24）；https://docs.comet.rpamis.com/zh/scripts/comet-guard.md#基本形式 （md 11-18）；https://docs.comet.rpamis.com/zh/native/artifacts-and-state.md#查看由-comet-维护的状态与报告 （md 57-66）；/home/terry/.zcode/skills/comet-open/SKILL.md:264-276；/home/terry/.zcode/skills/comet-build/SKILL.md:250-278；/home/terry/.zcode/skills/comet-verify/SKILL.md:182-195 | Shape 未核准不放行 Build；Build 只在绑定沙盒/worktree 写；Verify 只读、缺陷必须回 Build；Archive 不得夹带无关文件。`comet guard <phase>` 只检查，加 `--apply` 才委托状态脚本推进 `phase`；直接改状态文件不会推进 Run。guard 失败必须补证据，禁止硬改状态绕过。 | 边界门沿用「检查无副作用 / 唯一写入口才推进」二分：`check-scope.sh` 只读判 BLOCK/WARN，`planctl scope-set/scope-extend` 才写 `scope_boundary`；阶段矩阵映射为 include/exclude 越界 BLOCK + 扩张登记通道；条款明写「guard 失败不得直改 plan-state.json 绕过」。 | **采纳**：职责分离、阶段矩阵、失败不得绕过三点直接对应 EX1 四件套。 |
| ②guard 推进与 next 衔接分离（`NEXT: auto\|manual\|done`） | https://docs.comet.rpamis.com/zh/concepts/auto-transition.md#阶段推进-vs-自动衔接 （md 11-22）；同页 #自动衔接-解析下一步指令 （md 91-111）；https://docs.comet.rpamis.com/zh/scripts/comet-state.md#next-输出 （md 49-62）；https://docs.comet.rpamis.com/zh/concepts/decision-points.md#停顿点全景速查 （md 31-35）；/home/terry/.zcode/skills/comet-classic/SKILL.md:198；/home/terry/.zcode/skills/comet-open/SKILL.md:278-288；/home/terry/.zcode/skills/comet-build/SKILL.md:280-290 | 两个动作正交：guard `--apply` 在阶段达标时**始终**更新 `phase`，`auto_transition` 只决定 `comet state next` 输出 `NEXT: auto`（自动唤起下一 Skill）/`manual`（打印 HINT 交还控制权）/`done`（归档完成），并可带 `SKILL:`/`HINT:` 行。`NEXT: manual` **不是**用户决策点，不得再问「是否继续」。Native 另有 `continuation.mode = execute\|ask\|wait\|reconcile\|done`（https://docs.comet.rpamis.com/zh/native/continuation-and-checkpoints.md#查看当前进度和下一步 md 17-23），是「下一步动作类型」，与 auto_transition 不同轴，勿混用。 | 推进门把 `merge_back` 落盘 + `stage2-pending` 登记视为 guard 推进（必须发生），把 SessionStart 注入/自动建 rc 计划视为 next 衔接（可关闭）；`STAGE-ADVANCE GATE` 只判前者，不受自动开关影响。输出可分级为 ready/hold/done（对应 auto/manual/done），但无 N/A 豁免且无 rc 计划仍保持 FAIL，不改 EX2 基线。 | **采纳**：正交分离与三态语义可直接落条款；不搬 Native 五态到本门。 |
| ③决策点清单 + 阻塞协议（哪些决定必须停） | https://docs.comet.rpamis.com/zh/native/decision-ownership.md#三类信息与其处理边界 （md 13-29）；同页 #最终全量确认与流转build门禁 （md 53-61）与 #build阶段之后需求发生变动时的应对原则 （md 63-68）；https://docs.comet.rpamis.com/zh/concepts/decision-points.md#停顿点全景速查 （md 27-35）、#停顿点的通用执行准则 （md 267-275）；https://docs.comet.rpamis.com/zh/native/artifacts-and-state.md#在shape中维护需求与目标specs （md 37-41，`[blocking]`）；/home/terry/.zcode/skills/comet-classic/SKILL.md:200-225；/home/terry/.zcode/skills/comet-open/SKILL.md:243-262；/home/terry/.zcode/skills/comet-build/SKILL.md:80-101、218；/home/terry/.zcode/skills/comet-verify/SKILL.md:64-80、213 | 仅当同时满足三门槛才停：≥2 个可行方案、选择实质改变可见行为/回退/风险/不可逆、既有提示词/Spec/工程规则未约定；可调查事实由 Agent 自查，内部实现选择自主裁决；唯一安全下一步自动执行，不得造伪决策。Classic 列出 10 个停顿点（路由、PRD 拆分、隔离、终审、设计、build 联合、Spec 拆分 50%、验证例外、归档交付、预设升级）；未决问题用 `[blocking]` 标记；遇执行错误/死锁触发 `blocked` 挂起。 | 边界门的 `scope-extend --reason` 只在命中三门槛时启用；路径澄清/笔误属事实性修正，用 `scope-set` 或在计划内修正，不制造确认点。把「唯一安全下一步自动执行」「CRITICAL/IMPORTANT 不可豁免」「归档前必须人工确认」写成门条款；把 comet-classic:216-224 的红旗清单改写成通用伪决策禁令。 | **部分采纳**：采纳三门槛、10 节点清单、`[blocking]` 与伪决策禁令；不采纳卡片交互/batch 澄清（平台相关，且 task-planner 已有文本选项规范）。 |
| ④resume-probe / 断点续推（恢复注入、环境消失处置） | https://docs.comet.rpamis.com/zh/native/safety-and-recovery.md#零副作用的只读恢复探测机制 （md 62-64）；https://docs.comet.rpamis.com/zh/cli/resume-probe.md#探测返回值的语义与后续调度 （md 77-86）、#哪些异常现场必然会触发主动挂起 （md 88-101）、#命令职责边界对照 （md 103-110）；https://docs.comet.rpamis.com/zh/native/continuation-and-checkpoints.md#恢复正在执行的任务 （md 33-44）、#恢复缺失的本机run （md 46-50）、#恢复中断的归档 （md 52-54）；https://docs.comet.rpamis.com/zh/native/artifacts-and-state.md#判断哪些内容需要随项目同步 （md 68-74）；/home/terry/.zcode/skills/comet-classic/SKILL.md:62-76、136-149；/home/terry/.zcode/skills/comet-open/SKILL.md:226-235；/home/terry/.zcode/skills/comet-verify/SKILL.md:197-199 | 探针只读仓库、不改 change、不切分支；四态 `auto_resume`/`ask_user`/`out_of_scope`/`none`，多候选、状态损坏、正处人工决策点一律 `ask_user`；`ambient_resume: false` 可关被动探测。恢复先核对原任务是否已领取，等待工具超时≠失败，禁止重复派发；结果不明先查实际文件/外部结果，缺失 Run 从检查点恢复，路径以 Runtime 现场绝对路径为准；换设备需同步代码+状态文件+产物+配置。 | 推进门的 SessionStart 段做只读探针：只读 `plan-state.json`、`merge_back`、rc 计划与 worktree 存在性，注入 GATE 提示，**不自动建阶段2计划、不切分支、不改状态**。多候选/字段损坏/正处用户门 → 文本报告并等选择，不猜。merge_back 结果未知或脚本中断时先核 `git log`/worktree/plan 落盘，再决定是否补登记，禁止重复写覆盖原 `merge_back`。 | **采纳**：只读探测 + 歧义 ask + 未知结果先核现场三条直接适用；Native 的后台任务领取/Doctor 自愈不照搬。 |
| ⑤产物与状态分层（状态文件唯一权威） | https://docs.comet.rpamis.com/zh/native/artifacts-and-state.md#native-产物与状态 （md 5-9）与 #查看由-comet-维护的状态与报告 （md 57-66）；/home/terry/.zcode/skills/comet-classic/reference/classic-layout.md:9、24-27 | change 目录保存需求、Specs、`comet-state.yaml`、`verification.md`；当前 phase/批准/结果由本机 Run 保存；直接改状态文件或报告无法推进 Run；恢复/压缩后必须重新解析逻辑根，不能依赖旧物理路径。 | 与既有 AGENTS.md 一致：`plan-state.json` 是权威，`task_plan.md` 等是派生视图，禁手改派生视图；两机器门全部只写 `plan-state.json`，恢复时先重解工作树路径。 | **采纳**：作为条款佐证，不新增机制。 |
| ⑥写入归属绑定（多候选不猜） | https://docs.comet.rpamis.com/zh/native/safety-and-recovery.md#写入操作的任务归属判定 （md 11-15）与 #面向可观察写入的前置安全防线 （md 26-30）；https://docs.comet.rpamis.com/zh/scripts/comet-state.md#选择当前change （md 15-25）；/home/terry/.zcode/skills/comet-classic/SKILL.md:46-56；/home/terry/.zcode/skills/comet-build/SKILL.md:29、178 | `.comet/current-change.json` 绑定免参调用归属；多候选/索引损坏/工作区脱节时主动抛选择题，不按默认猜测；Hook 仅捕获平台暴露的写入事件，**不是 OS 层硬隔离沙盒**。 | `scope_boundary` 必须绑定具体任务 id 与工作树路径；多任务并存且无法判向时 fail-closed 并报候选，不默认放行；条款禁止把机器门表述为文件系统级强隔离。 | **部分采纳**：采纳归属绑定与诚实边界；不采纳其 Hook 部署形态（本仓无该运行时）。 |

## 与本任务两机器门的对接建议

### 边界门（EX1 / scope_boundary + check-scope.sh）

1. **形态照搬「check 无副作用 / apply 才推进」**：`check-scope.sh` 只输出 BLOCK/WARN 不改 JSON；`planctl scope-set/scope-extend` 是唯一写入口，对应 `comet guard --apply`。EX1 现状已符合，条款需把职责分离写明（锚：comet-guard.md md 11-18）。
2. **阶段矩阵映射为 include/exclude 判定**：Build 类比「仅绑定沙盒可写」→ include 内放行；Verify 类比「只读审查不得改业务代码」→ 越界 BLOCK；扩张必须登记通道而非默认放宽（锚：safety 17-24）。
3. **扩张授权用三门槛截断伪决策**：命中「≥2 方案 + 改变边界/风险/不可逆 + 无既有约定」才走 `scope-extend --reason` 并登记用户批准；事实性路径修正走 `scope-set`，不得插入确认点（锚：decision-ownership 23-29、decision-points 267-275）。
4. **保留 comet 的「guard 失败不得硬改状态绕过」**：新计划 fail-closed、存量无字段仅 WARN 兼容；mutation 删除 `scope_boundary` 段必须让 `selftest-scope-boundary.sh` FAIL（EX1 C-B4），不让兼容口变成绕过口（锚：comet-guard.md md 34-36）。
5. **文本优先，别承诺硬隔离**：条款只声明流程级拦截；按 safety 26-30 的诚实边界，明确「机器门不替代文件系统/权限层防护」，避免夸大验收口径。
6. **写法建议**：条款同时给「BLOCK 输出示例 + 扩张命令 + 伪决策反例」三件套，与 EX1 的审查命令 C-B1..C-B4 一一对应，便于 selftest 直接回放。

### 推进门（EX2 / merge_back + stage2-pending + STAGE-ADVANCE GATE）

1. **先分离两层**：`merge_back` 落盘 + `stage2-pending` 登记 = guard 推进（必做，不受开关影响）；SessionStart 注入/自动建 rc 计划 = next 衔接（可关）。`STAGE-ADVANCE GATE` 只验前者（锚：auto-transition md 11-22、comet-state md 49-62）。
2. **输出分级借用 NEXT 三态语义**：ready=已有 rc 计划；hold=已登记 N/A 豁免或显式 manual 且带 HINT，不再追问「是否继续」；done=已归档。无豁免且无 rc 计划继续 FAIL，保持 EX2 C-A1/C-A2/C-A3 基线不变（锚：decision-points md 31-35）。
3. **SessionStart 按只读探针实现**：只读扫描 pending/merge_back/工作树存在性并注入提示；不自动创建阶段2计划、不切分支、不写状态；多候选或字段损坏时报告并等用户选择（锚：resume-probe md 77-101）。
4. **未知结果先核现场**：merge_back 中断/返回不明时先查 `git log`、worktree 与 plan 是否落盘，确认失败后才补登记；禁止以重试覆盖既有 `merge_back`（锚：continuation md 33-44、safety md 56-60）。
5. **manual 不等于用户门，但用户门不因推进豁免**：`NEXT: manual`/hold 只交还控制权；若阶段2触及跨项目或基础设施，仍按既有 G1-G4 用户门阻塞等待（锚：decision-points md 250-252、comet-verify:213）。
6. **环境消失处置**：原 worktree/分支不在时保留 pending 与 `merge_back` 原值，提示用户重新绑定或声明 N/A；不得按「无目录=未合并」自动清空登记（锚：artifacts md 68-74、safety md 42-48）。

## 诚实边界

- 4 个指定页面全部实抓成功（200），无失败页、无 HTML 降级；补抓 5 页与 2 个索引亦全部 200。表中「md 行号」指抓取到的 markdown 文件行号，非 HTML 渲染行号。
- **未做机制实机验证**：受只读约束，未运行 `comet` CLI、未跑 task-planner selftest、未改任何技能源码或机器门脚本；本文是条款写作输入，不是门有效性证明。
- **两套运行时不可直接等同**：Native 的 `continuation.mode`、本机 Run/`comet-state.yaml` 与 Classic 的 `auto_transition`/`.comet.yaml` 是不同实现；task-planner 只借鉴形态，不能写成「等价接口」。
- **未覆盖面**：`comet-classic/reference/auto-transition.md`、`decision-point.md`、`context-recovery.md`、`dirty-worktree.md` 等本地参考文档不在指定补漏清单，未读；官网 SDK/Eval/Supervisor/自进化章节未纳入本次四类机制深读（主任务另派）。
- **钩子能力边界**：官网明确 Hook 只捕获平台暴露的文件写入事件，不是 OS 硬隔离；本清单不得被引申为「边界门可拦截所有磁盘写入」。
- **平台交互不迁移**：决策点卡片 UI、批处理澄清、Native 后台任务领取/Doctor 自愈均未纳入映射，避免引入 task-planner 不存在的运行时概念。
