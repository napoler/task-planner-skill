# Critical Rules — plan-template-kit 分卷 03（输出示例契约与加载面规范）

> 本文件由 S92 切分拆出（S92 单文件 ≤30,000B 硬门，2026-12-10 task-skillfix-p0-20261210）；条文逐字搬运，零删改；原路径保留索引/stub。
> 简介：Rule 113 输出示例契约（output_examples 可模仿产出形态）+ Rule 116 惰性文件引入规范 + Rule 128 格式契约权威源与加载面内联。
> 触发：设计 VC 预期产出形态、判定惰性文件指针触发、格式契约权威源加载面时；关键词：Rule113 Rule116 Rule128 输出示例 惰性加载 格式契约

---
<!-- ===================================================================
  迁移批次：task-satellite-migration-20261207（2026-12-07）
  来源：task-planner 规则语料（可解析锚 `bash ../../task-planner/scripts/rules-lookup.sh path critical-rules`；原核心规则分卷已按域迁出/删除）核心规则条文
  说明：以下 Rule 条文逐字搬迁，未改写；每块前注释标注来源分卷。
  =================================================================== -->

<!-- migrated from task-planner 规则语料（rules-lookup.sh path critical-rules）part04 卷 -->

### Rule 113 输出示例契约（Output Example Contract，P0，2026-11-25 task-output-example-contract-20261125；目标：根治「计划表面专业但执行产出完全相背」——格式已声明却无示例，执行体只能脑补）
> 适用：一切由 task-planner 产出的计划任务（含 standard / mini / L0-lite 全档，含主模板与 31 个 variant）。机制=规则文本 + 模板必选区块 + `plan-state.json.output_examples` 结构化承载 + `python3 <skill>/scripts/planctl.py render` 派生视图 + 既有守卫。Why：用户 2026-11-25 原话「表面看着很繁荣、很专业，但实际上是一塌糊涂……说输出 JSON 格式，JSON 的格式实例完全不提供……没有一个可以让用户直接看到的结果、示例」；根因=既有 VC 契约只覆盖「可验证」（criterion/command/evidence），不覆盖「可模仿」（预期产出形态），格式声明与示例缺失不违规。

113.1 **强制示例义务（P0）**：计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown / CSV / 表格 / API payload / 文件树 / 配置片段 / 代码签名等），必须在同一计划的 `output_examples` 段登记至少 1 条完整示例；禁止只写「输出为 JSON 格式」「按 Markdown 输出」等无样例声明。判定式：计划含格式声明词但无对应 `output_examples` 条目 = FAIL。

113.2 **示例双件套（完整示例 + 可复用模板）**：每条 `output_examples` 必须同时给出 `example`（完整、可直接查看的真实形态，fenced code block 或 Markdown 表格，禁「略/同上/TBD/示例略」）与 `template`（同结构占位符版，供执行期直接复制填写）；二者字段结构必须一致。mini / L0-lite 档不豁免，但允许极简版（1 示例 + 1 模板，各 ≥1 行）。

113.3 **结构化承载与派生（P0）**：示例一律经 `python3 <skill>/scripts/planctl.py add --section output_examples --json '...'` 写入 `plan-state.json`，由 `python3 <skill>/scripts/planctl.py render` 派生到 `task_plan.md`「## 🧩 输出示例与格式契约（Rule 113）」区块；禁止只写 MD（下次 render 全量覆盖）。字段：`id | deliverable | format | example | template | vc_refs | tags`。

113.4 **VC 对齐**：每条示例的 `vc_refs` 至少引用 1 个已存在的 VC id；VC 的 `criterion`/`command` 判据须能在 `example` 中找到对应形态（命令输出类示例须含真实可比对的输出片段）。引用不存在的 VC = FAIL。

113.5 **传播面全覆盖（模板族）**：`templates/task_plan.md` 主模板 + `templates/variant/*.md` 全部 31 个变体 + `templates/verification.md` + `templates/subagent_dispatch.md` 必须包含本区块的填写指引；新增 variant 时同步补区块（Rule 34.2 四点同步扩展）。原则注册表 `principle-template-registry.md` 纳入 enforce token `🧩 输出示例与格式契约`，由既有 `check-template-principles.sh` 守护，防「主模板改了变体漏了」。

113.6 **派发与验收消费**：S-unit 有格式要求时，dispatch 契约须携带示例路径或内联示例摘要（≤10 行）；执行体返回产物须与 `example` 形态一致方可判 VC pass。验收对照中「示例与实际产出不一致」视同 VC 未通过。

113.7 **与既有规则分工**：Rule 21.6.4 No-Placeholder 管「禁 TBD 占位」，本条管「格式声明必须有可模仿的完整样例」（占位模板合法但须配完整示例）；Rule 51 管 R→VC 覆盖，本条管 VC 判据的产出形态可执行化；Rule 111 管产出不倒退，本条管产出可预期。四者互补，禁以「已有 VC/已无占位符」为由绕过本条。

113.8 **机制（文本优先 + 必要承载）**：本条以规则文本 + 模板区块 + JSON/schema 承载位 + render 派生为落地载体；机器面=复用既有 `python3 <skill>/scripts/planctl.py validate`（schema `additionalProperties:false` + 条目必填校验）与既有 `check-template-principles` 守卫，零新增机器门脚本、零新 config 键、零新 hook（对齐宪法 §二文本优先铁律，新增 selftest/机器门属 opt-in 须用户显式授权）。

113.9 **脚本化产出（2026-11-25 用户追加显式授权）**：`output_examples` 条目 JSON 一律经 `scripts/render-output-example.py` 从 `templates/output-example.template.json`（`{{KEY}}` 占位符）以 CLI 参数生成，禁手写 JSON（防转义/结构错误）。可照抄：`python3 <skill>/scripts/render-output-example.py --set id=OE-1 --set deliverable=article.json --set format=JSON --example-file <完整示例文件> --template-file <占位符模板文件> --vc-ref VC-1 --out <oe-1.json> [--plan-dir <计划目录>] [--dry-run]`。生成器强制：必填字段/未知字段/`vc_refs` 非空/Rule 113.2 禁占位文本/占位符 fail-closed/VC 参照存在（有 `--plan-dir` 时）；产物可被 `python3 <skill>/scripts/planctl.py add --section output_examples --json` 消费并由 `python3 <skill>/scripts/planctl.py render` 派生到计划。本条是用户明确要求的脚本化增量，不推翻 113.8 口径——后者仅约束未授权场景的基建扩张。

113.10 **展示义务与项目级强制（2026-11-25 晚用户裁决；先实物后条款）**：本条把「必须展示示例」从「计划内有条目」升级为**项目级强制、所有计划的必选项**。①**顺序铁律**：计划创建/审核第一动作=向用户展示至少一个完整、可直接查看的**产出示例实物**（真实文件路径或 fenced 代码块/表格 + 同结构占位模板 + 审查命令与预期输出），再写条款/方案；禁止脑补、禁止只写「见 output_examples」或仅放标题 token。②**实物形态**：交付物为模板/配置/结构化数据时，`example` 必须是可读的 pretty-print 源 + MD 教学视图 + 逐字段对照 + 审查命令真实输出；权威示例=`examples/json-template-upgrade/review.md`（C1–C8，其中 C6 手改 MD 勾选必须 FAIL）。③**FAIL 判定**：`output_examples` 缺失/空、示例为空或含「略/TBD/...」占位、只有标题 token 无真实内容、未向用户展示实物——任一命中即不合格。④**机器门落点（复用既有、零新脚本）**：新计划在 `attest-plan.sh` 锁定时经 `[example-gate]` 校验（缺/空/占位拒锁）；模板侧由 `check-template-principles.sh` 校验示例段**内容**（极简档允许行内 code 真实实例，不误伤 mini/L0-lite）。⑤**存量兼容**：`planctl.py validate_state` 被 `commit_state` 在每次写入时调用，仓库 22/22 存量 plan-state 无本字段，故**不在此处加无条件 FAIL**（会瘫痪存量读写）；强制仅在「新计划锁定」时点生效，既有计划零改动。⑥与 113.8 关系：本次为用户显式要求的强制升级，复用既有门与既有 selftest，不新增脚本/hook/config 键。

<!-- migrated from task-planner 规则语料（rules-lookup.sh path critical-rules）part05 卷 -->

### Rule 116 惰性文件引入规范（Lazy Reference Loading Contract，P0，2026-11-26 task-lazyref-trigger-20261126；治理目标：根治「惰性文件该加载时没加载」——D1 有指针无触发/D2 常载面零指针不可达）

116.0 **公理（P0）**：触发判定信息必须可见于执行期必经面（常载面=各技能 SKILL.md 入口）；写在惰性文件内部的自述不作首载依据，仅作二级导航（用户裁决 2026-11-26）。

116.1 **定义与三要素**：惰性指针=任何「按需加载/按需 Read/语义词 详见/需要时读/需要时加载」语义的文件引用行；合格三要素=①一句话简介（是什么/解决什么）②触发条件（何时必须加载，场景条件句）③触发关键词（3-6 个可 grep 词）；机器判定锚=指针行内 `触发：` token（全角/半角冒号均认）。

116.2 **形态**：行内形态 `<原语义>（按需加载）→ 详见 <路径>；触发：<场景句>；关键词：w1 w2 w3`；表格形态加列 `| 路径 | 一句话简介 | 触发条件+关键词 |`。参考形态先例：本仓库文档已有「…（按需加载）→ 详见 …；触发：…」先例（115.1/115.2 先例形态）；本条款自身就是按规范形态书写的合规自例。

116.3 **机器门 check-lazy-refs.sh 四判定（fail-closed）**：L1 路径存在（多基解析：相对技能根/文件目录/门脚本所在仓根）；L2 常载面触发标记（SKILL 指针行含 `触发：` token，全角/半角冒号均认）；L3 简介存在（剥离路径与触发段后实质描述≥6 字符）；L4 可达性：每技能 `references/**/*.md` 须有来自同技能 SKILL.md 的带触发指针；无=不可达死文件 FAIL；判定面=`skills/*/references/**`；`templates/scripts/config` 为机器路由豁免；行内含 `lazyref-exempt` token 行豁免（附理由）。

116.4 **深层互引**：路径存在+简介强制，触发标记推荐不强制（二级导航）。

116.5 **存量修复**：census 66 指针（50 缺触发/36 缺简介）本次全部修复；discipline:711「core Rule 114」纠正为 core Rule 115。

116.6 **selftest**：`selftest-lazy-refs.sh`（正/负/死路径/不可达+mutation 判别：删触发标记→门转 FAIL）。

116.7 **卫星接线**：discipline 卫星在 101.5 旁新增接线条款（引用 core Rule 116 权威语义，对齐 101.5 形态先例）。

116.8 **通用面三问自查**：换技能成立（条款对任意技能文档面成立）／与既有门互认（独立 fail-closed 门，接统一收口序列）／部署位实测（VC5 部署位跑门）。each executor self-check.

<!-- migrated from task-planner 规则语料（rules-lookup.sh path critical-rules）part07 卷 -->
#### Rule 128 格式契约权威源与加载面内联（Format Contract Spec，P0, 2026-12-05 task-format-contract-spec-20261205；治理目标：根治「机器门强制格式契约只存在于门脚本正则与维护注记，模型加载技能时不可见→凭直觉写出变体（如 SU1）→被门拒锁返工一轮」）

**建制（为什么有这条）**：用户 2026-12-05 判例（S-unit 行写 SU1 被门拒，改 S1 才过）指出三缺陷——①最基本的 ID 契约混乱不可见（只在 bash/awk 正则与 selftest 注记里）②契约数据未按 py+json 承载 ③核心规范未在 skill 加载初期引入（references 全惰性加载且此类内容无触发时机）。本条把「门强制的格式契约」制度化为：JSON 唯一权威源 + 加载面内联渲染 + 三方 sha 锚同源门 + selftest 四点同步。

- **128.1 权威源（P0）**：`spec/format-contracts.json` = 格式契约唯一权威源；条目字段 id / tier(hard|advisory) / scope / id_format / requirement / pattern / pattern_probe / good / bad / enforced_by（"path:line#probe" 形态，# 后=该锚行字面量证据）/ rule_anchor / lesson；新增格式契约 = JSON 登记+门消费+加载面内联+selftest 四点同步，缺一即未完成。判据命令：`python3 -m json.tool skills/task-planner/spec/format-contracts.json >/dev/null` + `python3 skills/task-planner/scripts/spec-contract.py list` 输出契约条目。
- **128.2 加载面内联（P0）**：源 `SKILL.md` 与 `lib/install-stub.sh` SPEC_BLOCK（薄壳生成模板，3 处 heredoc 拼装引用）由 `scripts/spec-contract.py sync` 从 JSON 渲染写入 `<!-- SPEC-INLINE:BEGIN/END -->` 区段，位于正文最前部（加载初期可见，SKILL.md 内 ≤60 行处）〔2026-12-07 task-inject-slim-20261207 渲染分层：加载面嵌 digest 三条+全表指针，全表另写 `references/format-contracts-full.md`，sync 共三处产物〕；禁手工编辑嵌入区段，改动只走「改 JSON → sync → check 全绿」链。判据命令：`grep -n 'SPEC-INLINE:BEGIN' skills/task-planner/SKILL.md`（行号 ≤60）+ `grep -c '^\${SPEC_BLOCK}$' skills/task-planner/lib/install-stub.sh` = 3。
- **128.3 一致性门（P0）**：`scripts/spec-contract.py check` 五项（JSON 自洽 / SKILL.md digest 嵌入段 sha 锚 / install-stub.sh SPEC_BLOCK digest sha 锚+3 拼装引用 / enforced_by 逐锚 probe 在位 / references 全表精确比对）〔2026-12-07 渲染分层〕；bash 薄封装 `scripts/check-spec-contract.sh` 挂 attest/check-complete 链；守护=`scripts/selftest-format-contract.sh`（含 SU1 负例回放与 tamper 自证）。判据命令：`bash skills/task-planner/scripts/check-spec-contract.sh` rc=0 输出 5/5 + selftest 全 PASS。
- **128.4 tier 分层（P1）**：tier=hard（拒锁级，渲染进加载面区块）/ advisory（提示级，`spec-contract.py list` 查看）；加载面只渲染 hard 档（保加载预算），advisory 契约同样须 JSON 登记与门锚。
- **128.5 通用性（P0）**：契约条目=开放清单，条目按项目侧门脚本与条款锚声明（机制零写死单一契约，换项目/换技能成立）；JSON 只登记既有门行为、不改任何门 fail-closed 语义；部署位形态实测（薄壳/全量三态中至少薄壳实测）。判据命令：`grep -c '"tier"' skills/task-planner/spec/format-contracts.json` ≥11 且 hard/advisory 两档齐。
- **128.6 增补记录**：2026-12-05 task-format-contract-spec-20261205（用户裁决三诉求：ID 统一 / py+json / 加载初期内联）；判别性验证=SU1 负例回放（`| SU1 |` 行不被门正则识别→违规、`| S1 |` 识别全部触发）+ tamper 嵌入段 check FAIL 自证 + sync 幂等回放。
