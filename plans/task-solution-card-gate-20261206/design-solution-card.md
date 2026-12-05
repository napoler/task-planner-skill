# 设计稿：最小改动面方案优选门（Rule 132 + check-solution-card.sh）

> 任务: task-solution-card-gate-20261206 · 2026-12-06
> 判例载体: sess_94d61a7d-b540-427f-9eeb-613354982561（StoryLab「钓友请就位」第一组重写）
> 性质: 通用机制改造（AGENTS.md §2.6）——判例只作判别性验证载体，机制零内容写死

## 0 判例事实链与缺陷定性

事实链（第一手证据，会话实录逐条回放）：

1. 会话 #7（msg_mxaw2w4m）用户报合理性问题：「按照设定 不提供饮食基础物资的 为什么前几天都没有钓鱼 那么怎么饮食 也就是 存在bug」
2. 执行体核实 canon（bible.md：节目不发食物、须靠钓获交换）→ 确认 v4 稿 D4 凭空出现压缩饼干属真 bug
3. 处置路径：目标版本红线五步（v4→v5）→ 旧稿作废头标 → 派 script-writer **整稿回炉** + 新增重型规则「A15 每日口粮链三选一闭合」→ 禁词清单 + 四项实测 → 产出 v5 方案 = **D1–D3 嘉宾饿三天**
4. 会话 #8（msg_mxawn79t）用户否决并给出最优解：「你的这个方案不好 应该在初期 比如提供 一些基础的物资中包含3天的基础食物 压缩饼干 …你却绕路」——**一处设定修改（初期物资含 3 天基础食物）即可消除矛盾本身**
5. 执行体承认「我绕路了」→ 再走一轮五步（v5→v6）→ 才落地饼干方案

缺陷定性（机制缺环，非个案笔误）：

- 纠正协议只覆盖「理解纠正+归因」：Rule 51.7（回锚重译）、task-discipline Rule 31（四维归因）、Rule 98（context-corrector 整理）均止步于「是什么问题」，无「解法怎么选」的强制环节
- methodology.md T2 第 3 问「≥1 个候选方案+为什么不选别的」= advisory 文本，无机器门（判例中加载即生效仍被绕过——SKILL.md 方法论引导同样如此）
- Rule 126 brainstorming（2-3 方案+权衡+推荐+反例）只挂在「设计/方案选型类委派」场景，bug 修复/纠正路径不经过它
- 执行体把目标卡自我约束「不改 canon（bible/outline/continuity）」当铁律，**约束层候选从未入卡**，唯一候选=重写式大改动面方案，直接执行
- 流程机械（五步/版本 bump/作废头标/实测清单）运转正确且高强度，但**替代不了方案质量判断**——把「流程正确」当「方案最优」

## 1 方案对比（Rule 126.3 契约：≥2 方案+权衡+推荐+反例）

| 候选 | 层面 | 方案 | 改动面 | 根因命中 | 终态命中 | 需授权 |
|---|---|---|---|---|---|---|
| A（推荐） | 流程/机制层 | 核心域 Rule 132 条款 + check-solution-card.sh 机器门 + selftest 正负控制 + 权威示例 + check-complete/gate-schedule 接线 | 约 8 文件/约 400 行 | ✅ 消除「方案选择无强制环节」缺环本身 | ✅ 修复方案必须多候选对比+最小改动面优选，可机械验证 | 否（skills/ 源码，task 范围内） |
| B | 流程/机制层 | 仅把 methodology.md T2 从「≥1 候选」升为「≥2 候选+优选」advisory 措辞 | 1 文件/约 10 行 | ❌ 不消除缺环——advisory 无门，判例已证明 advisory 被绕过 | ❌ 无机械验证 | 否 |
| C | 流程/机制层 | 新建第 26 个卫星 skill（solution-gate） | 约 6 文件/约 300 行 + 加载/路由/部署新面 | ⚠️ 消除缺环但触发点远离纠正路径（卫星靠路由命中） | ⚠️ 机制可用但增加一套卫星维护成本 | 否 |

verdict: 选 A——根因命中最高 × 充分最小改动面（B 不充分=不达标，C 过度=净效果可疑且违反「禁为派而派」）；与 Rule 130 落地链同构（条款+门+gate-schedule+selftest+registry+示例），先例成熟、消费链互认。判例中的跨层歧义（改 canon vs 改稿件）已由用户在判例会话 #8 亲自裁决（初期物资方案），机制侧无待拍板项。

## 2 Rule 132 条款实物（OE-1 —— 落地文字以本节为准）

```markdown
#### Rule 132 最小改动面方案优选门（方案对比卡，task-solution-card-gate-20261206）

- 132.1 **触发条件（P0）**：出现需要产出修复方案的决策点——用户纠正/缺陷报告/合理性质疑/
  逻辑漏洞等「存在问题」类事件登记（Rule 51.7 纠正回锚、task-discipline Rule 31 错误学习闭环、
  Rule 98 context-corrector 整理完成）之后、派发修复执行或改动任何产物/真源之前，必须先产出
  **方案对比卡**并以 findings 条目登记（`[correct:<id>]` 事件登记 + `[solution-card:<id>]` 卡片，
  id 对应）。无卡片禁动手修复。
- 132.2 **卡片必填字段**：①≥2 个候选方案且至少分属两个不同层面（层面分类基准：约束/真源层=
  设定·规则·契约·配置；产物/实现层=稿件·代码·派生视图；流程/机制层=门·脚本·流程步骤；
  项目可按域扩展自声明，机制零内容写死）；②每候选一行 `- 候选N@<层面> | <方案> | 改动面=<度量> |
  根因=<消除|压制> | 终态=<直达|偏离|持平> | 授权=<需用户|否>`，改动面必须带度量（文件数/行数/
  重写范围，禁「小/简单/轻微」类无度量词）；③`- verdict:` 选优裁决行——默认选「根因=消除 ×
  改动面最小」候选，选非最小必须写明可证伪理由。
- 132.3 **跨层歧义门**：候选跨「约束/真源层 vs 产物/实现层」且方向互斥、最优层候选涉用户裁决域
  （真源/设定/规范/保护区）时，必须呈报用户拍板并在 verdict 落 uslog 裁决锚（uslog:#N）后执行；
  用户已在原话给出方向裁决的，按裁决执行并在 verdict 标注裁决锚。禁自主选层。
- 132.4 **自我约束降级禁令**：目标卡「不做清单」或执行体自加的约束（如「不改 canon」「不改规范」）
  非用户一手裁决时，不得作为静默放弃某层面候选的理由——该层面候选仍必须入卡并标注
  「授权=需用户」。自我约束导致唯一候选=重写式大改动面方案而排除小改动面候选=本条违规
  （判例锚：sess_94d61a7d v5 全稿回炉 vs 初期物资一处修改）。
- 132.5 **流程机械不替代方案质量**：纠正协议机械步骤（偏差报告/版本 bump/旧产物作废头标/实测
  清单）照常执行，但不得视为方案对比的替代物；先走 132.1-132.4 定方案，再走流程机械。
- 132.6 **机器门**：`bash skills/task-planner/scripts/check-solution-card.sh <plan-dir>`——
  扫描 findings 中 `[correct:*]` 纠正/缺陷事件登记；存在事件时每个 id 必须有配套 `[solution-card:<id>]`
  卡片：候选≥2、层面≥2、改动面度量在、verdict 行在；跨层候选的 verdict 必须含 uslog:#N 裁决锚。
  违反=exit 1（FAIL）。接线 check-complete 主门（SOLUTION-CARD）+ config/gate-schedule.tsv 声明；
  selftest-solution-card.sh 正负控制守护（含判例 fixture 回放）。
- 132.7 **通用性**：层面分类与改动面度量按项目自声明（数据驱动），本条不绑定任何内容域；
  sess_94d61a7d 判例仅作判别性验证载体（selftest fixture），禁把案例细节写进机制。
```

## 3 方案对比卡样例（OE-2 —— 判例回放形态）

```markdown
- [correct:c7] 用户纠正：口粮链合理性问题（前期无钓鱼无食物，D4 凭空压缩饼干）
- [solution-card:c7] 纠正 c7 口粮链 bug
  - 候选1@约束/真源层 | 初期物资含3天基础食物(压缩饼干),吃完不追加 | 改动面=1文件/2行 | 根因=消除 | 终态=直达 | 授权=需用户
  - 候选2@产物/实现层 | 全稿回炉+A15每日口粮链三选一闭合 | 改动面=全稿重写(1文件/316行)+新增规则 | 根因=压制 | 终态=偏离(D1-D3饿三天) | 授权=否
  - verdict: 选候选1(最小改动面x根因消除)；跨层歧义→用户裁决锚 uslog:#8(用户原话已裁决初期物资方案)
```

## 4 机器门判据（check-solution-card.sh）

- 输入: `<plan-dir>`（或绝对 task_plan.md 同目录）；退出码 0=PASS / 1=FAIL / 2=用法或环境错误
- 事件检测: findings.md（派生视图）中 `\[correct:[A-Za-z0-9_-]+\]` 行 = 纠正/缺陷事件
- 配对检测: 每个事件 id 须存在 `\[solution-card:<id>\]` 卡片块
- 卡片校验: ①`- 候选N@` 行 ≥2 ②`@层面` 去重 ≥2 ③每候选 `改动面=` 非度量词拒绝（黑名单: 小/简单/轻微）④`- verdict:` 行存在 ⑤候选跨「约束/真源层+产物/实现层」时 verdict 须含 `uslog:#<数字>`
- 无事件=PASS（零纠正计划不误伤）；findings 文件缺失=exit 2（环境错误，fail-loud 不 fail-open）
- 接线: check-complete 主门（lib/cc-main-gates.sh SOLUTION-CARD 段）+ config/gate-schedule.tsv 行 + selftest-registry.tsv 登记

## 5 selftest 设计（selftest-solution-card.sh）

fixture=mktemp 沙箱构造迷你 plan-dir（findings.md + user-session-log.md）：

- T1 正例: 判例回放卡（§3 形态）→ PASS
- T2 负例: 有 [correct:] 无卡片 → FAIL
- T3 负例: 卡片仅 1 候选 → FAIL
- T4 负例: 候选同层面 → FAIL
- T5 负例: 改动面=小（无度量） → FAIL
- T6 负例: 跨层 verdict 无 uslog 锚 → FAIL
- T7 负例: 缺 verdict 行 → FAIL
- T8 正例: 零纠正事件计划 → PASS（不误伤）
- T9 负例: findings 缺失 → exit 2
- T10 回归: `check-solution-card.sh --help` 与退出码契约

## 6 权威示例（examples/solution-card/review.md，C1–C8 审查命令）

仿 examples/json-template-upgrade/review.md 结构：实物（§2/§3）+ 8 条审查命令表
（# | 命令 | 预期 | 实测输出）——C1 条款三锚 grep 在位；C2 门正例 rc=0；C3-C7 负例 rc=1 各断言；
C8 零纠正计划不误伤 rc=0。PASS 标准=C2/C8 rc=0 且 C3-C7 rc=1。

## 7 通用面三问自检（AGENTS.md §2.6）

1. 换项目/换源类型成立吗？——成立：层面分类与改动面度量按项目自声明（132.2/132.7），门只认结构字段
2. 与既有消费链互认吗？——触发挂在 Rule 51.7/31/98 既有纠正协议之后，登记走 planctl findings 既有链；不新增 config 键、不另起卫星
3. 部署位形态实测过吗？——合并后走 install.sh 同步 + verify.sh 对账（goal 预授权护栏：逐位 diff 判向、部署前备份、verify rc=0）

## 8 改动面清单（本任务自身亦守 Rule 132）

| 文件 | 动作 | 度量 |
|---|---|---|
| skills/task-planner/references/critical-rules-part05.md | 追加 Rule 132 | +约 45 行 |
| skills/task-planner/references/critical-rules.md | 索引行 +1 | +1 行 |
| plans/.rule-reservations.jsonl | reserved→landed | +1 行 |
| skills/task-planner/scripts/check-solution-card.sh | 新增 | 约 120 行 |
| skills/task-planner/config/gate-schedule.tsv | +1 行 | +1 行 |
| skills/task-planner/scripts/check-complete.sh 或 lib/cc-main-gates.sh | 接线段 | +约 15 行 |
| skills/task-planner/scripts/selftest-solution-card.sh | 新增 | 约 160 行 |
| skills/task-planner/scripts/selftest-registry.tsv | +1 行 | +1 行 |
| skills/task-planner/references/methodology.md | T2 指针升级 | +约 6 行 |
| skills/task-planner/SKILL.md | 方法论引导指针 | +1 行 |
| examples/solution-card/review.md | 新增 | 约 80 行 |
| AGENTS.md / CLAUDE.md | 对齐注记（Rules 1-131→1-132） | 各约 1 行 |
