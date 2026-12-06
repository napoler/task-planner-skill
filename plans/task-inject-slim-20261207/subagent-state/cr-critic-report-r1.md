# Critic Report — task-inject-slim-20261207 3b 契约渲染分层（commit c0c8719e）
维度: 一致性 / 完备性 / 错误处理(门判定) / 回归面 / 兼容性 / 可维护性 | 总计: 8（C0 / I0 / W0 / MAJOR2 / MINOR3 / NIT3）

> 严重级别映射（任务口径）: BLOCKER=CRITICAL, MAJOR=IMPORTANT, MINOR=WARNING, NIT=NIT。
> 结论: REJECTED（存在 2 个未解决 MAJOR）。

---

## 复跑基线（均在工作树内实跑，TASK_PLANNER_ROOT=worktree 的 skills/task-planner）
- `python3 -m py_compile scripts/spec-contract.py` → OK
- `spec-contract.py sync` ×2 → 三文件 git hash 两次不变（幂等 PASS）
- `spec-contract.py check` → `5/5 一致` rc=0
- `selftest-format-contract.sh` → 6 PASS / 0 FAIL rc=0
- `check-spec-contract.sh` → 5/5 rc=0
- `selftest-spec-baseline.sh` → 36/36 rc=0（与本次无耦合）
- `selftest-doc-script-paths.sh` → 新增 references 文件通过；2 处失败为 pre-existing（见下）

---

## MAJOR

### [MAJOR-1] references 全表一致性判定用子串 `in`，追加/前置/标题漂移全部漏检
- 位置: `skills/task-planner/scripts/spec-contract.py:260`
- 原文: `if expect_full.strip() not in full_txt:`
- 推理: 第 5 项「防全表漂移」只校验 render 全表是否为文件**子串**；我在 worktree 实测：
  - 在 `references/format-contracts-full.md` 末尾**追加一行伪造契约** → `check` 仍 `5/5 一致` rc=0（漏检）；
  - 在标题后**前置恶意段落** → 仍 `5/5` rc=0（漏检）；
  - 仅“修改既有行内容”才 rc=3（能抓到）。
  该文件头部明写「禁手工编辑」，且是模型读取“其余契约”的加载面；追加型漂移（最常见的“手加一行不同步”失误）恰好绕过新门，使该项未达成其声明的「防全表漂移」保证。SKILL.md/install-stub 侧用的是精确 body 相等（strict），本项用子串，严格度不对称。
- 建议: 改为精确比对（如 `full_txt.rstrip() == full_doc.rstrip()`，或 `expect_full.strip() in full_txt and full_txt.strip().endswith(expect_full.strip())` + 标题/头校验）。1 行可修。
- 置信度: HIGH（已实跑复现）

### [MAJOR-2] 4/4→5/5 的“随实现演进”清扫不彻底：P0 Rule 128 及退出码注释/JSON 正例仍写 4/4、四项
- 位置: `skills/task-planner/references/critical-rules-part07.md:12`（另有 `:11` Rule 128.2、`scripts/check-spec-contract.sh:10`、`spec/format-contracts.json:137`）
- 原文: Rule 128.3「`scripts/spec-contract.py check` **四项**（…）…判据命令：`bash …/check-spec-contract.sh` rc=0 **输出 4/4** + selftest 全 PASS。」
- 推理: 本次 commit 已把 check 从 4 项升到 5 项、输出 4/4→5/5（声明#3、selftest FC-01、SKILL 注释均已改），但**治理该门的 P0 条款 Rule 128.3 仍写“四项/输出 4/4”**；Rule 128.2 仍写「sync 写入源 SKILL.md 与 lib/install-stub.sh」（未含新增的 references 全表 + digest/full 分层）；`check-spec-contract.sh:10` 退出码注释 `0=4/4 一致`；`format-contracts.json:137` 正例 `→ rc=0 且输出 4/4`（并被渲染进 references 全表可见）。结果：P0 规则自述与其守护的门直接矛盾，且其给出的“判据命令预期输出 4/4”现已永不成立（实际恒为 5/5），照做者会误判门失效。commit 改了机制语义却未同步其规则载体，属完备性缺口（仓库 AGENTS §5 要求改 references 与版本/条款对齐）。
- 建议: 同步更新 Rule 128.2（补 references 全表 + digest/full）、128.3（四项→五项、4/4→5/5）、check-spec-contract.sh:10、format-contracts.json:137 正例（如 `输出 5/5`）；改后重跑 `sync`+`check`+`selftest-format-contract`。
- 置信度: HIGH（grep 复现三处 stale 4/4 + Rule 128.2/128.3 原文）

---

## MINOR

### [MINOR-1] `render` 子命令输出全表(sha=8d88ec)，与加载面实际嵌入的 digest(sha=09fba0) 不一致
- 位置: `skills/task-planner/scripts/spec-contract.py:287`
- 原文: `sys.stdout.write(render_block(load_contracts(args.root), args.tier))`
- 推理: `render` 未传 digest（默认 False）→ 打印全表 sha=8d88ec；而 `sync`/`check` 对加载面用 digest=True（sha=09fba0）。全仓 grep 确认 `render` 无机械消费者，仅人读预览；但语义上 `render` 历来是“预览将被嵌入的内容”，如今它既不对应 SKILL.md（digest）也不便于核对，人工 `render | diff SKILL.md 区段` 会误报差异。
- 建议: 给 `render` 增加 `--digest` 开关或默认输出 digest，与 `check` 预览面一致。
- 置信度: HIGH（`render` 实跑 sha=8d88ec vs SKILL.md sha=09fba0）

### [MINOR-2] sync 三处写入非原子，半程失败留下可检出但非事务态
- 位置: `skills/task-planner/scripts/spec-contract.py:156-167`（依次写 SKILL.md → install-stub → references）
- 原文: `# 3) [task-inject-slim-20261207 3b] references 全表（渲染分层另一半；sync 幂等生成）`
- 推理: 逐文件 `atomic_write`，三文件非整体事务；若 references 写失败而前两处已更新，出现「加载面新/全表旧」半态。所幸 `check` 第 5 项会报 rc=3 暴露，属“可检出、需重跑 sync”的弱点，不静默。
- 建议: 维持现状可接受；若要求更强，可先渲染到临时目录再整体 rename。
- 置信度: MEDIUM（逻辑推演，未人为制造失败复现）

### [MINOR-3] digest 三条丢弃同门 S-unit 兄弟契约（表头/执行体/粒度），仅经 references 指针可达
- 位置: `skills/task-planner/scripts/spec-contract.py:73`
- 原文: `DIGEST_IDS = ("s-unit-row", "goal-table-block-header", "verdict-outcome-line")`
- 推理: `s-unit-table-header/s-unit-executor-column/s-unit-granularity-triple` 与 `s-unit-row` 同由 `check-plan-dispatch.sh` 硬门拒锁（enforced_by 指向同一门），现只剩 `s-unit-row` 在保证可见的加载面。缓解：`s-unit-row` 的正例是一整行 9 列样本（含执行体与 `1f/60l/10min`），照抄即含其余列要求；且 digest 尾行明写「其余契约…见 references/format-contracts-full.md」。故非致命、指针可达，但“最高频拒锁面覆盖”是按用户裁决的取舍，建议在计划/规则里显式登记该取舍与指针可达性，避免后续被当漏配。
- 建议: 保持裁决，但登记“digest=3 且余项经 references 可达”的决策依据；若 attest 复盘显示执行体/粒度仍高发，再把 `s-unit-granularity-triple` 纳入 digest。
- 置信度: MEDIUM

---

## NIT

### [NIT-1] 任务 ID 硬编码进生成器，烘焙进部署产物 heading
- 位置: `skills/task-planner/scripts/spec-contract.py:162`
- 原文: `加载面 digest 版嵌入 SKILL.md 与 lib/install-stub.sh（task-inject-slim-20261207 渲染分层） -->`
- 推理: 任务号写进 spec-contract.py 并随 sync 落入每个部署位 references 文件头；属一次性判例注记污染通用产物。建议改为中性描述或去掉任务号。
- 置信度: HIGH

### [NIT-2] 薄壳内 SPEC_BLOCK 指针用裸相对路径，与同薄壳其余块 `${TASK_PLANNER_ROOT}/references/…` 风格不一
- 位置: `skills/task-planner/lib/install-stub.sh:92`（digest tail 内 `references/format-contracts-full.md`）
- 原文: `其余契约（含全部反例判例）见 \`references/format-contracts-full.md\`（sync 同步生成）`
- 推理: 源 SKILL.md 用相对路径合理；但同一段文本被原样嵌入四薄壳，而薄壳其它引用统一用 `${TASK_PLANNER_ROOT}/references/...`。端点模型对裸相对路径的基址解析可能不如显式根清晰。非阻断。
- 置信度: MEDIUM

### [NIT-3/pre-existing·out-of-scope] s-unit-row 正例列序疑与表头错位；JSON:137 正例 stale 4/4
- 位置: `skills/task-planner/spec/format-contracts.json`（s-unit-row good 与 :137）
- 原文: 表头 `| ID | 目标 | 输入 | 执行体 | … |` 对应行 `| S1 | 实施 | code-assistant(haiku-1) | a.py | … |`（第 3 列“输入”填执行体、第 4 列“执行体”填输入文件 a.py）
- 推理: 系 JSON 既有数据（本次未改 JSON），非 c0c8719e 引入；但 digest 现把该行抬为加载面首屏唯一 S-unit 正例，放大误导面。仅登记，不计入本次 verdict。
- 置信度: MEDIUM

---

## 维度覆盖与未发现项（负结果）
- a) digest 选择: 三条均为 hard 且写计划高频面；SELECT 合理性有瑕疵(MINOR-3)，非致命（指针可达 + good 行含全列）。
- b) check 五项: digest 比对与 sha 链（SKILL 锚=实算、stub 锚=实算=expect_sha 双向）正确；references 项不够严(MAJOR-1)。
- c) sync 幂等: 实跑 ×2 三文件 hash 稳定，PASS；锚替换/SPEC_BLOCK/全表重写均幂等；半态可检出(MINOR-2)。
- d) 部署薄壳回归: 生成 zcode=6037B/line16、claude=7063B/line14、opencode=8157B/line42；全部 < 15360(薄壳三态判定正确)，BEGIN 行均 ≤60(若对薄壳跑 FC-05 亦过)；install-stub 含 SPEC_BLOCK 定义 + 恰 3 处 `${SPEC_BLOCK}`(selftest FC-06 实测 PASS)。
- e) 兼容性: 新薄壳均远小于 15360 阈值；升级旧端点需重跑 install.sh（rsync 会补 `references/format-contracts-full.md` 并重生成新薄壳），升级路径平滑；未重装前旧端点仍是自洽旧版（旧 4/4 语义），无强制崩溃。
- f) 其他: 新增 references 文件通过 selftest-doc-script-paths（未引入 doc-path 失败）；`sha1sum` 跨平台问题仅存在于批次1的 check-worktree-required.sh（已就地修复），本 diff 无新增 sha*sum 依赖；python3 实算 sha256 可移植。
- pre-existing（非本次引入，仅报告不判）：`selftest-doc-script-paths` 有 2 处 missing 引用——`critical-rules-part07.md:31 task-planner/scripts/scan-template-spec.sh`、`SKILL.md:11 skill-fix/references/standard-87-entry-budget.md`；父提交 6be00ffa 的 SKILL.md:11 同一行已存在，确认 pre-existing。

---

## 验证摘要
- 总发现 8 / 已实跑或 grep 复现 8 / 通过率 100%
  - MAJOR-1: 实跑篡改三态复现（append→pass / prepend→pass / 改行→fail）
  - MAJOR-2: grep 命中 Rule 128.3:12 / 128.2:11 / check-spec-contract.sh:10 / JSON:137 四处 stale
  - MINOR-1: render 实跑 sha=8d88ec vs SKILL.md sha=09fba0
  - MINOR-2/3: 代码路径 + JSON enforced_by 读取复现
  - NIT-1/2/3: 代码行 + JSON good 读取复现
- 未运行: 完整 install→verify.sh 到真实端点（本环境无四宿主部署前提；仅以生成薄壳尺寸/行号 + rsync 逻辑推演覆盖 d/e）
