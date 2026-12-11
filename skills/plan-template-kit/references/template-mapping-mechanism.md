# 模板机制适用性矩阵与工具选择（template-mapping 分册）

> 本文件由 `references/template-mapping.md` §九/§十 拆出（S92 单文件 ≤30,000B，2026-11-29 task-skill-compliance-fix-20261129）。主文件保留决策树/分类/速查/红线，本册承载机制矩阵与工具选择映射。
> 触发：按 template_type 判定机制适用性（Rule 37）或选工具（Rule 40.1/40.2）时；关键词：机制矩阵 工具选择 template_type Rule37 Rule40

## 九、机制适用性矩阵（Rule 37 权威源 — 按 template_type 裁剪机制）

本矩阵是 Rule 37（本技能 `references/critical-rules-template.md`）引用的机制画像表单一权威源。表中「不适用」仅指该类型组的机制不触发；3-File 限制、委派率、漂移检测等通用守卫对所有类型不变。内容组「不适用」项集中出现于 writing / research / publish 三行（Code Review Gate 与代码类执行体路由不触发）。

| 类型 | 组别 | 默认适用机制 | 不适用机制 | 执行体路由组 |
|------|------|-------------|-----------|-------------|
| bugfix | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | code-assistant/debugger/code-reviewer |
| code-edit | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | code-assistant(haiku-1)/executor |
| deployment | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | executor/code-assistant |
| diagnostic | 代码组 | Code Review Gate（修复类）+修改后验证 | content_quality 门控 | code-assistant/debugger |
| migration | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | executor/code-assistant |
| performance-tuning | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | executor/code-reviewer |
| publish | 内容组 | content_quality 门控（Q3/Q4） | Code Review Gate；code-assistant/debugger/code-reviewer 路由 | code-runner-agent/article-batch-publisher |
| refactor | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | code-simplifier/executor；收尾精简 lean-refine（Rule 124） |
| research | 内容组 | content_quality 门控（Q3/Q4） | Code Review Gate；code-assistant/debugger/code-reviewer 路由 | research-assistant（Skill 调用）/web-search-agent（agent） |
| rule-enhancement | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | code-assistant/executor |
| schema-migration | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | code-assistant/database-optimizer |
| test-writing | 代码组 | Code Review Gate+修改后验证流程 | content_quality 门控 | code-assistant/test-engineer |
| writing | 内容组 | content_quality 门控（Q3/Q4） | Code Review Gate；code-assistant/debugger/code-reviewer 路由 | article-writer/article-writing-phase-agent |
| longform-continuity | 内容组 | content_quality 门控（Q3/Q4）+长篇跨章节一致性 | Code Review Gate；code-assistant/debugger/code-reviewer 路由 | article-writer/长篇一致性链（加载 longform-continuity 技能） |
| video | 内容组-视频 | content_quality 门控（Q3/Q4）+人工门 32.2 | Code Review Gate；code-assistant/debugger/code-reviewer 路由 | Agnes 视频链路（母图/分镜/镜头/成片 QC 8 类） |
| video-fix | 内容组-视频 | content_quality 门控（Q3/Q4）+disposition_ref 必填 | Code Review Gate；code-assistant/debugger/code-reviewer 路由 | videop1-video-fix SOP（full-regen 仅 d 级显式批准） |
| mini-lite | 轻量档豁免 | 轻量档豁免（Rule 38.3 区块白名单：跳 FMEA/知识储备表/委派统计/Batch 区块） | standard 全量仪式（VC≥5 五条） | code-assistant 或主进程白名单 |
| l0-lite | L0-T 极简豁免 | L0-T stub/零 attest/哨兵解除专用（中重任务禁用，不替代 mini-lite）[2026-11-25 task-skill-deploy-fix A9] | standard/mini 全量仪式（非 L0-T 禁用） | 主进程或 executor（仅 L0-T） |
| memory-hygiene | 通用组 | 记忆整理协议 M1-M5（M1 盘点表/M2 四维机械校验/M3 四态处置删除仅建议/M4 修正版抽验契约/M5 写入三要素） | content_quality 门控；仓内无代码功能变更 | executor(fresh) 盘点 / verifier 抽验 |
| project-cleanup | 通用组 | 清理协议 C1-C5（盘点/留存价值四问/四态处置/回滚登记/门复用；删除永不自动执行、禁 sweep --execute、不动 git） | Code Review Gate；content_quality 门控；代码类执行体路由 | executor(fresh) 盘点 / verifier 抽验；执行引擎=Skill(sync-cleanup) |
| image | 内容组 | 成图三检 QC 门控（合规/一致性/质量——本仓 videop1-review-image 族+tools/qc.py 机检+主进程亲检） | Code Review Gate；content_quality（Q3/Q4）；code-assistant/debugger/code-reviewer 路由 | 生成/写词/QC 子代理+tools/gen.py·qc.py |
| script-dev | 内容组 | 剧本判定层全集（script-craft P/V/E 维+八红线自检+M0 放行门） | Code Review Gate；content_quality；代码类路由 | 兜底路由=executor(sonnet-1)+script-dev variant 模板 SOP（同 :298 媒体族兜底范式；专用体缺位时） |
| character-design | 内容组 | 成图双硬 QC+审美基线+G1 门控+MCD 锁 | Code Review Gate；content_quality；代码类路由 | 生成/QC 子代理+主进程亲检 |
| multiview-ref | 内容组 | 成图双硬 QC+根锚溯源+合版护栏（全静默） | Code Review Gate；content_quality；代码类路由 | 生成/QC/合版子代理+主进程亲检 |
| storyboard | 内容组 | 线稿/关键帧准入门+走位铁律+geo lock+草稿人工门 | Code Review Gate；content_quality；代码类路由 | 线稿生成/QC 子代理 |
| prompt-struct | 内容组 | review-prompt 判定层（零生成） | Code Review Gate；content_quality；代码类路由 | 写词/审查子代理 |
| video-prompt | 内容组 | gen.py 机械门+语言音色子句核对（零视频调用） | Code Review Gate；content_quality；代码类路由 | 写词子代理+主进程机械 |
| motion-camera | 内容组 | POV 纪律+物理可行性判定（零生成） | Code Review Gate；content_quality；代码类路由 | 写词/审查子代理 |
| physics-compliance | 内容组 | physics/safety 判定层清单（判定工序） | Code Review Gate；content_quality；代码类路由 | 判定子代理 |
| qc-defect | 内容组 | 双硬 QC+亲检仲裁+最小范围四级处置 | Code Review Gate；content_quality；代码类路由 | QC 子代理+主进程亲检 |
| audio-voice | 内容组 | 语言锁三层+音色逐字核对（零生成） | Code Review Gate；content_quality；代码类路由 | 核对子代理 |
| final-assembly | 内容组 | seam 5 边界+成片判定层+NAS 对账+用户终审 | Code Review Gate；content_quality；代码类路由 | 剪辑/QC/备份子代理 |
| general | 通用组 | 未命中类型时按通用守卫全量执行（画像不裁剪，计划可显式声明个别机制 n/a 并登记理由） | （无预置不适用项） | 按 Phase Executor 字段逐案路由 |

新增任务类型时只需在本矩阵加行并在 `variant/` 落模板（Rule 34.4）；「不适用」的例外=计划显式 `code_review: required`（Rule 37.4②）。

> **行数与 decision-arbiter 说明（2026-12-08 task-kit-align-spec2 D2）**：本矩阵按 `template_type` 列行，与 `templates/variant/*-type.md`（实态 31 个）1:1 对应 + `general` = 32 行。原表误列 `decision-arbiter` 行已移出——证据：`ls skills/task-planner/templates/variant/*-type.md` 无 decision-arbiter 变体、`check-template-type.sh` 白名单（variant 目录动态派生 + general）不含该名、`decision-arbiter` 实为 Rule 69 执行体 agent（见 §十「判断/裁决」行），非 `template_type`；同时补入此前缺行的 `longform-continuity`，据以使矩阵与变体目录逐项对齐。
> 内容组「不适用」项（16 行，Code Review Gate 与代码类执行体路由不触发；含新增 longform-continuity）：
> - writing（不适用：Code Review Gate；code-assistant/debugger/code-reviewer 路由）
> - research（不适用：Code Review Gate；code-assistant/debugger/code-reviewer 路由）
> - publish（不适用：Code Review Gate；code-assistant/debugger/code-reviewer 路由）
> - longform-continuity（不适用：Code Review Gate；code-assistant/debugger/code-reviewer 路由；长篇跨章节一致性走 content_quality）
> - image（不适用：Code Review Gate；code-assistant/debugger/code-reviewer 路由；content_quality Q3/Q4——图像域按成图三检 QC 门控）
> - videotpl 工序 11 类（script-dev/character-design/multiview-ref/storyboard/prompt-struct/video-prompt/motion-camera/physics-compliance/qc-defect/audio-voice/final-assembly——不适用同 image 行，另按各自域 QC/判定层门控）
> 媒体族专用执行体 `image-generation-executor`/`video-generation-executor` 在位时优先（task-v124）；缺位时兜底路由 = 路由组列引用的项目专属资产（tools/gen.py·qc.py / script-writer / videop1 SOP 等）在当前环境缺位时，通用兜底路由 = executor(sonnet-1) + 对应工序 variant 模板 SOP + 生成技能（如 agnes-ai-generation-skill，派发 prompt 点名）；质检工序 = QC/审查类子代理；禁止 general-purpose 无登记默认兜底。
> **Rule 75 注记（task-v163）**：新 variant 模板生成时必须按 template-guide.md §2.6 判定调研需求（必需/可选/不需要）并写入模板；research/code-edit/script-dev/deployment 四类型已内置调研触点行（Rule 75.6）。

## §十 工具选择映射（Rule 40.1/40.2 权威消费点 — task-v097）

> 消费方: plan-writer 计划撰写期（填写「🧰 工具选择与编排」区块的选型依据）。与 §九 机制画像互补——§九 裁剪"机制适用性",本节回答"用哪类工具执行"。mini 档豁免该区块（Rule 38.3）。

| 任务类型族（对齐 §九） | 默认执行体（对齐 SKILL 路由表） | 计划期工具面建议（Rule 40.1 六类） | 编排判定倾向（Rule 40.4） |
|----------------------|------------------------------|--------------------------------|------------------------|
| 代码组（code-edit/bugfix/refactor/performance/test-writing） | code-assistant / executor / build-error-resolver 子代理 | Agent 子代理为主;机械守卫脚本（selftest/编译/lint）为验证面 | 串行为主;≥3 个独立同构单元或独立模块并行可分析 → 命中 39.8 条件登记 CreateWorkflow 路由并执行期主动创建（39.8 三件套）并按 **Rule 91** 定 run 级 `subagent_model` + 脚本内分档 + **91.5 可执行生效验证留痕**（EvalSnippet 不含 model/agent→per-agent 用 CreateWorkflow 最小 smoke；失败显式退化 run 级、禁悄悄降档 91.7），未命中走 Rule 21.4 声明制调度 |
| 内容组（writing/research/publish/video/image+videotpl 工序 11 类） | 内容类执行体（article-writer 等）+plan-research-router 卫星 | 卫星技能+子代理;长任务建议用户 /goal 锚定会话目标（40.3 提示点） | 阶段链（研究→写作→审查）强串行;仅批量多文发布可 fan-out |
| 媒体制作族（video/video-fix/image+工序 11 类，自内容组行特化拆出 — task-v122 Rule 47.2） | 首选 image/video-generation-executor（task-v124 在位优先）；缺位回退 executor(sonnet-1) + 工序 variant 模板 SOP + 生成技能；QC=审查类子代理 | 子代理+生成技能；机械 QC/机检脚本为验证面 | 同参批量单元可声明组并行；跨工序阶段链（母图/分镜/剧本依赖）强串行 |
| 规则/模板组（rule-enhancement/schema-migration） | executor（worktree 隔离必须） | Agent 子代理+机械 selftest 面;主进程 git 编排（Rule 25.3 白名单①） | 串行;级联锚清单先行 |
| 迁移/部署组（migration/deployment） | 主进程 git 编排+executor | 机械守卫脚本+git 编排（白名单①③）;MCP 工具按需 | 串行;合并回走 smart-merge-back |
| 轻量档（mini-lite） | code-assistant 或主进程白名单 | 豁免「🧰」区块（Rule 38.3）;默认按 21.4 独立性守门（并行默认+声明组，未声明=串行，10-02） | 不判定 |
| L0-T 极简（l0-lite） | 主进程或 executor（仅 L0-T stub） | 豁免「🧰」区块；L0-T stub/零 attest/哨兵解除专用；中重任务禁用，不替代 mini-lite [2026-11-25 task-skill-deploy-fix A9] | 不判定（非 L0-T 禁用） |
| 调研/诊断组（research/diagnostic） | Explore/web-search/debugger 子代理 | 子代理+MCP（web_reader/node_repl）+research 卫星 | 串行;多主题可拆多 explore |
| 判断/裁决 | decision-arbiter（Rule 69 载体） | Agent 子代理（低频单次独立派发，Rule 69.5） | 未命中编排条件（单点裁决，无 fan-out 需求） |

**映射使用规则**: ① 本表是建议面非强制路由——Executor 字段仍是委派门控机器事实源（Rule 40.2,区块不替代）;② 编排判定倾向=命中 39.8 激活条件（独立并行可 fan-out / 长链接力可复用 / 用户点名）→ 在「🧰」区块登记"CreateWorkflow 路由（39.8 条件命中）"并执行期按 39.8 三件套主动创建;未命中走 Rule 21.4 声明制调度（并行默认+声明组，未声明=串行，10-02）;③ 类型不在表中 → 按最近似族套用并在区块理由列注明。

> **Rule 91 workflow 多模型分档接线（v183收编+本次对齐）**：凡登记 `CreateWorkflow` 路由，须同步登记 ① run 级 `subagent_model`（91.1/91.12）② 脚本 per-agent 分档策略（A 固定/B MODELS+分诊，91.3/91.4）③ 91.5 可执行验证留痕（`EvalWorkflowSnippet` **不能**验 `model()/agent()`；per-agent 用 **CreateWorkflow 最小 smoke**：编译/启动+运行/可观测产出；失败→显式退化 run 级 `subagent_model`+留痕，**禁悄悄降档 91.7**）④ `model()` compile-time literal（91.6）⑤ 跨机先 `ListModels`（91.10）。权威：`plan-collab-router` Rule 91；用法：`workflow-model-tiers` 技能。
